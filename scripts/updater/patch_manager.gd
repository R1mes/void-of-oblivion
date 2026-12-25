extends Node

## Менеджер обновления и динамической загрузки PCK-патчей.
## 1. Проверяет наличие обновлений по манифесту (GitHub Releases / CDN).
## 2. Скачивает patch PCK во временный буфер.
## 3. Проводит криптографическую валидацию (SHA-256 + RSA-2048 подпись).
## 4. Монтирует одобренный пакет через ProjectSettings.load_resource_pack().

signal update_check_finished(has_update: bool, update_info: Dictionary)
signal download_progress(downloaded_bytes: int, total_bytes: int, percent: float)
signal update_installed(version: String)
signal update_failed(error_message: String)

const BASE_BUILD_VERSION: String = "1.8.6"

var CURRENT_VERSION: String = BASE_BUILD_VERSION
var current_version: String = BASE_BUILD_VERSION
var patches_dir: String = "user://patches/"
var temp_patch_path: String = "user://patch_temp.pck"
var installed_manifest_path: String = "user://installed_patches.json"

var is_downloading: bool = false
var _patches_mounted: bool = false
var _active_http: HTTPRequest = null
var _last_reported_bytes: int = -1
var latest_patch_info: Dictionary = {}

static func compare_versions(v1: String, v2: String) -> int:
	var clean_v1 := v1.trim_prefix("v").strip_edges()
	var clean_v2 := v2.trim_prefix("v").strip_edges()
	var p1 := clean_v1.split(".")
	var p2 := clean_v2.split(".")
	var count := maxi(p1.size(), p2.size())
	for i in count:
		var n1 := int(p1[i]) if i < p1.size() and p1[i].is_valid_int() else 0
		var n2 := int(p2[i]) if i < p2.size() and p2[i].is_valid_int() else 0
		if n1 > n2:
			return 1
		elif n1 < n2:
			return -1
	return 0

func _init() -> void:
	# Монтируем патч как можно раньше — до загрузки TeamConfig, NetworkManager и main_menu.tscn
	_ensure_patch_paths()
	load_existing_patches()

func _ready() -> void:
	_ensure_patch_paths()
	if not _patches_mounted:
		load_existing_patches()

func _ensure_patch_paths() -> void:
	var test_dir := DirAccess.open("user://")
	if test_dir == null or (test_dir.make_dir("patches") != OK and not test_dir.dir_exists("patches")):
		patches_dir = "res://user_data/patches/"
		temp_patch_path = "res://user_data/patch_temp.pck"
		installed_manifest_path = "res://user_data/installed_patches.json"
	_ensure_patches_directory()

func _ensure_patches_directory() -> void:
	if not DirAccess.dir_exists_absolute(patches_dir):
		DirAccess.make_dir_recursive_absolute(patches_dir)

## Монтирование ранее скачанных и проверенных патчей при запуске игры
func load_existing_patches(force: bool = false) -> void:
	if not FileAccess.file_exists(installed_manifest_path):
		return

	var f := FileAccess.open(installed_manifest_path, FileAccess.READ)
	if f == null:
		return
	var text := f.get_as_text()
	f.close()

	var parsed = JSON.parse_string(text)
	if parsed is Dictionary:
		var patch_ver: String = str(parsed.get("installed_version", ""))
		# Защита: если патч старее или равен базовой версии билда игры,
		# он устарел и его монтирование уничтожит новые файлы билда!
		if compare_versions(patch_ver, BASE_BUILD_VERSION) <= 0:
			print("[PatchManager] Installed patch v%s is obsolete compared to base build v%s. Removing obsolete patch manifest." % [patch_ver, BASE_BUILD_VERSION])
			if parsed.has("installed_pck"):
				var old_pck: String = patches_dir + str(parsed["installed_pck"])
				if FileAccess.file_exists(old_pck):
					DirAccess.remove_absolute(old_pck)
			DirAccess.remove_absolute(installed_manifest_path)
			current_version = BASE_BUILD_VERSION
			CURRENT_VERSION = BASE_BUILD_VERSION
			return

		if not force and OS.has_feature("editor") and OS.get_environment("FORCE_MOUNT_PATCH") != "1":
			print("[PatchManager] Skipping patch PCK mounting in editor/development mode.")
			return

		if parsed.has("installed_pck"):
			var pck_file: String = str(parsed["installed_pck"])
			var full_path := patches_dir + pck_file
			if FileAccess.file_exists(full_path):
				var global_path := ProjectSettings.globalize_path(full_path)
				var success := ProjectSettings.load_resource_pack(global_path, true)
				if not success:
					success = ProjectSettings.load_resource_pack(full_path, true)
				if success:
					_patches_mounted = true
					current_version = patch_ver
					CURRENT_VERSION = patch_ver
					print("[PatchManager] Mounted existing patch PCK: %s (Success: true, CurrentVersion: %s)" % [global_path, current_version])
				else:
					printerr("[PatchManager] Failed to mount patch PCK: %s" % global_path)

func is_version_already_installed(ver: String) -> bool:
	if ver.is_empty():
		return false
	if compare_versions(ver, BASE_BUILD_VERSION) <= 0:
		return true
	if compare_versions(ver, current_version) <= 0:
		return true
	if _patches_mounted and FileAccess.file_exists(installed_manifest_path):
		var f := FileAccess.open(installed_manifest_path, FileAccess.READ)
		if f:
			var parsed = JSON.parse_string(f.get_as_text())
			f.close()
			if parsed is Dictionary:
				var inst_v: String = str(parsed.get("installed_version", ""))
				if compare_versions(ver, inst_v) <= 0:
					return true
	return false

## Проверка наличия новой версии по URL манифеста
func check_for_updates(manifest_url: String = FirebaseConfig.DEFAULT_MANIFEST_URL) -> void:
	# В редакторе Godot / дебаге не предлагаем скачивать обновления поверх исходников
	if OS.has_feature("editor"):
		update_check_finished.emit(false, {})
		return
	var http := HTTPRequest.new()
	add_child(http)

	http.request_completed.connect(func(result: int, response_code: int, headers: PackedStringArray, body: PackedByteArray):
		http.queue_free()
		if response_code != 200:
			update_check_finished.emit(false, {})
			return

		var json_str := body.get_string_from_utf8()
		var parsed = JSON.parse_string(json_str)
		if parsed is Dictionary and parsed.has("patch"):
			var patch_dict: Dictionary = parsed["patch"]
			var remote_version: String = str(parsed.get("latest_version", ""))
			
			if remote_version != "" and not is_version_already_installed(remote_version):
				latest_patch_info = parsed
				var is_mandatory: bool = bool(parsed.get("mandatory", false))
				if is_mandatory and not is_downloading:
					print("[PatchManager] Mandatory update v%s detected! Starting auto-download..." % remote_version)
					download_and_install_patch(parsed)
				update_check_finished.emit(true, parsed)
				return

		update_check_finished.emit(false, {})
	)

	http.request(manifest_url)

## Скачивание и криптографическая верификация патча
func download_and_install_patch(patch_info: Dictionary) -> void:
	if is_downloading:
		return

	var patch_data: Dictionary = patch_info.get("patch", {})
	var download_url: String = str(patch_data.get("download_url", ""))
	var expected_sha256: String = str(patch_data.get("sha256", ""))
	var sig_b64: String = str(patch_data.get("signature_base64", ""))
	var target_version: String = str(patch_info.get("latest_version", "1.4.0"))
	var filename: String = str(patch_data.get("filename", "patch_v" + target_version + ".pck"))

	if download_url.is_empty() or expected_sha256.is_empty() or sig_b64.is_empty():
		update_failed.emit("Неполные данные манифеста обновления (отсутствует SHA256 или подпись).")
		return

	var signature_bytes := Marshalls.base64_to_raw(sig_b64)
	is_downloading = true

	var http := HTTPRequest.new()
	http.download_file = temp_patch_path
	http.use_threads = true
	http.download_chunk_size = 1024 * 1024 # 1 MB chunks for fast downloads
	http.max_redirects = 8
	add_child(http)
	_active_http = http
	_last_reported_bytes = -1

	http.request_completed.connect(func(result: int, response_code: int, headers: PackedStringArray, body: PackedByteArray):
		_active_http = null
		http.queue_free()
		is_downloading = false

		if response_code != 200 or not FileAccess.file_exists(temp_patch_path):
			if FileAccess.file_exists(temp_patch_path):
				DirAccess.remove_absolute(temp_patch_path)
			update_failed.emit("Ошибка загрузки файла патча с сервера (Код HTTP: %d)" % response_code)
			return

		print("[PatchManager] Download completed. Verifying cryptographic signature...")

		# КРИПТОГРАФИЧЕСКАЯ ПРОВЕРКА ПОДПИСИ И ХЭША
		var verify_code := PatchVerifier.verify_patch_file(temp_patch_path, expected_sha256, signature_bytes)
		if verify_code != PatchVerifier.VerificationResult.SUCCESS:
			# НЕМЕДЛЕННО УДАЛЯЕМ НЕПОДПИСАННЫЙ / СКОМПРОМЕТИРОВАННЫЙ ФАЙЛ
			DirAccess.remove_absolute(temp_patch_path)
			var err_desc := "Ошибка проверки безопасности патча (код: %d). Файл отклонён движком!" % verify_code
			printerr("[PatchManager] " + err_desc)
			update_failed.emit(err_desc)
			return

		# Если подпись верна -> перемещаем в постоянное хранилище патчей
		var final_pck_path := patches_dir + filename
		if FileAccess.file_exists(final_pck_path):
			DirAccess.remove_absolute(final_pck_path)

		var move_err := DirAccess.rename_absolute(temp_patch_path, final_pck_path)
		if move_err != OK:
			# Fallback через копирование
			DirAccess.copy_absolute(temp_patch_path, final_pck_path)
			DirAccess.remove_absolute(temp_patch_path)

		# Сохраняем информацию об установленном патче
		var installed_record := {
			"installed_version": target_version,
			"installed_pck": filename,
			"sha256": expected_sha256,
			"installed_at": int(Time.get_unix_time_from_system())
		}
		var f := FileAccess.open(installed_manifest_path, FileAccess.WRITE)
		if f != null:
			f.store_string(JSON.stringify(installed_record, "\t"))
			f.close()

		# ДИНАМИЧЕСКОЕ МОНТИРОВАНИЕ В СИСТЕМУ RES:// (полное применение всех скриптов произойдёт при перезапуске EXE)
		var global_final := ProjectSettings.globalize_path(final_pck_path)
		var mount_ok := ProjectSettings.load_resource_pack(global_final, true)
		if not mount_ok:
			mount_ok = ProjectSettings.load_resource_pack(final_pck_path, true)
		print("[PatchManager] Patch %s mounted successfully: %s" % [global_final, mount_ok])
		if not mount_ok:
			update_failed.emit("Не удалось смонтировать файл патча %s." % filename)
			return

		_patches_mounted = true
		current_version = target_version
		CURRENT_VERSION = target_version
		update_installed.emit(target_version)
	)

	http.request(download_url)

func _process(_delta: float) -> void:
	if not is_downloading or _active_http == null:
		return
	var got: int = _active_http.get_downloaded_bytes()
	var total: int = _active_http.get_body_size()
	if got != _last_reported_bytes:
		_last_reported_bytes = got
		var pct: float = (float(got) / float(total) * 100.0) if total > 0 else 0.0
		download_progress.emit(got, total, pct)
