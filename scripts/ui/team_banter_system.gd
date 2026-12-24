extends Node

## СИСТЕМА РЕПЛИК ПРИ ДОБАВЛЕНИИ ПЕРСОНАЖА В ОТРЯД
## Все реплики загружаются из внешнего файла res://assets/data/team_banter.json.
## При добавлении персонажа в конкретный отряд случайный из остальных участников
## ЭТОГО ЖЕ отряда произносит реплику (или двойную реплику, как у Диады).
## Субтитры показываются внизу экрана с переносом строк и безопасными полями.

const BANTER_PATH := "res://assets/data/team_banter.json"
const ThemeOA = preload("res://scripts/ui/obsidian_atlas_theme.gd")

static var _cache: Dictionary = {}
static var _loaded: bool = false
static var _active_overlay: Control = null
static var _active_tween: Tween = null


static func _ensure_loaded() -> void:
	if _loaded:
		return
	_loaded = true
	if not FileAccess.file_exists(BANTER_PATH):
		return
	var f := FileAccess.open(BANTER_PATH, FileAccess.READ)
	if f == null:
		return
	var parsed = JSON.parse_string(f.get_as_text())
	f.close()
	if parsed is Dictionary:
		_cache = parsed


static func trigger_for_team(host: Node, added_id: String, team_slots: Array) -> void:
	_ensure_loaded()
	if host == null or added_id == "" or _cache.is_empty():
		return

	# Собираем всех остальных участников ТОЛЬКО этого же отряда
	var candidates: Array = []
	for slot in team_slots:
		if slot == null:
			continue
		var speaker_id: String = str(slot.get("id", "")) if slot is Dictionary else str(slot)
		if speaker_id == "" or speaker_id == added_id:
			continue
		if not _cache.has(speaker_id):
			continue
		var lines = _find_lines_for_target(_cache[speaker_id], added_id)
		if not lines.is_empty():
			candidates.append({"speaker_id": speaker_id, "lines": lines})

	if candidates.is_empty():
		return

	var pick: Dictionary = candidates[randi() % candidates.size()]
	var chosen_lines: Array = pick["lines"]
	show_subtitles(host, chosen_lines)


static func _find_lines_for_target(speaker_dict: Dictionary, target_id: String) -> Array:
	# 1. Сначала точное совпадение по ID персонажа
	if speaker_dict.has(target_id) and speaker_dict[target_id] is Array:
		return speaker_dict[target_id]
	# 2. Затем проверка по фракциям (например, "faction:harbingers_of_war")
	for key in speaker_dict.keys():
		var k: String = str(key)
		if k.begins_with("faction:"):
			var f_key: String = k.substr(8)
			if FactionSystem.FACTIONS.has(f_key) and target_id in FactionSystem.FACTIONS[f_key].members:
				if speaker_dict[key] is Array:
					return speaker_dict[key]
	return []


static func show_subtitles(host: Node, lines: Array) -> void:
	if host == null or lines.is_empty():
		return

	if _active_tween != null and is_instance_valid(_active_tween):
		_active_tween.kill()
		_active_tween = null
	if _active_overlay != null and is_instance_valid(_active_overlay):
		_active_overlay.queue_free()
		_active_overlay = null

	var root := Control.new()
	root.name = "TeamBanterSubtitleOverlay"
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.z_index = 260
	host.add_child(root)
	_active_overlay = root

	# Контейнер строго внизу экрана с безопасными полями, чтобы не вылезал за края
	var panel := PanelContainer.new()
	panel.anchor_left = 0.5
	panel.anchor_right = 0.5
	panel.anchor_top = 1.0
	panel.anchor_bottom = 1.0
	panel.offset_left = -460.0
	panel.offset_right = 460.0
	panel.offset_bottom = -28.0
	panel.offset_top = -140.0
	panel.grow_vertical = Control.GROW_DIRECTION_BEGIN
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.032, 0.036, 0.062, 0.90)
	sb.border_color = Color(0.92, 0.74, 0.34, 0.62)
	sb.set_border_width_all(1)
	sb.border_width_bottom = 2
	sb.set_corner_radius_all(12)
	sb.content_margin_left = 22
	sb.content_margin_right = 22
	sb.content_margin_top = 12
	sb.content_margin_bottom = 12
	sb.shadow_color = Color(0, 0, 0, 0.55)
	sb.shadow_size = 12
	panel.add_theme_stylebox_override("panel", sb)
	root.add_child(panel)

	# Адаптивное ограничение ширины под узкие окна
	var vp_w: float = host.get_viewport().get_visible_rect().size.x if host.get_viewport() != null else 1280.0
	var half_w: float = minf(460.0, maxf(240.0, vp_w * 0.5 - 32.0))
	panel.offset_left = -half_w
	panel.offset_right = half_w

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 6)
	vb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_child(vb)

	var fb := ThemeOA.get_font(true)
	var fr := ThemeOA.get_font(false)

	var speaker_lbl := Label.new()
	speaker_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	speaker_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	speaker_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	speaker_lbl.add_theme_font_override("font", fb)
	speaker_lbl.add_theme_font_size_override("font_size", 14)
	speaker_lbl.add_theme_color_override("font_color", ThemeOA.GOLD_BRIGHT)
	speaker_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vb.add_child(speaker_lbl)

	var text_lbl := Label.new()
	text_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	text_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	text_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	text_lbl.add_theme_font_override("font", fr)
	text_lbl.add_theme_font_size_override("font_size", 15)
	text_lbl.add_theme_color_override("font_color", Color(0.96, 0.96, 0.98))
	text_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vb.add_child(text_lbl)

	var first: Dictionary = lines[0]
	speaker_lbl.text = str(first.get("speaker", ""))
	text_lbl.text = str(first.get("text", ""))

	root.modulate.a = 0.0
	var tw := host.create_tween()
	_active_tween = tw
	tw.tween_property(root, "modulate:a", 1.0, 0.22)
	tw.tween_interval(3.0 if lines.size() > 1 else 4.2)

	for i in range(1, lines.size()):
		var entry: Dictionary = lines[i]
		tw.tween_property(vb, "modulate:a", 0.0, 0.14)
		tw.tween_callback(func():
			if is_instance_valid(speaker_lbl) and is_instance_valid(text_lbl):
				speaker_lbl.text = str(entry.get("speaker", ""))
				text_lbl.text = str(entry.get("text", ""))
		)
		tw.tween_property(vb, "modulate:a", 1.0, 0.18)
		tw.tween_interval(3.6)

	tw.tween_property(root, "modulate:a", 0.0, 0.35)
	tw.tween_callback(func():
		if is_instance_valid(root):
			root.queue_free()
		if _active_overlay == root:
			_active_overlay = null
		_active_tween = null
	)
