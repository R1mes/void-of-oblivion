class_name CandyPartyVFX
extends Control

## Визуальный HUD и спецэффекты для 5 уровней боевого события «Конфетная вечеринка Сары»:
## - Уровень 1: Шкала «Волны пробития» + огненная ударная волна
## - Уровень 2: Индикатор «Орбитальной пушки» (0/50) + орбитальный лазерный залп
## - Уровень 3: Табло «Бей крота!» + вспышка и удар Механической руки
## - Уровень 4: Кибер-шкала «Движка» (0/200) + изумрудная перегрузка Движка
## - Уровень 5: Шкала «Вечеринки» (0/1 000 000) + таймер 100 ИД + падающее конфетти!

const CandyPartyManager = preload("res://scripts/combat/candy_party_manager.gd")

var _level: int = 1
var _hud_panel: PanelContainer = null
var _title_lbl: Label = null
var _value_lbl: Label = null
var _sub_lbl: Label = null
var _progress_bar: ProgressBar = null
var _flash_lbl: Label = null

# Анимация спецэффектов (_draw)
var _wave_flash_t: float = 0.0
var _orbital_beam_t: float = 0.0
var _mech_hand_t: float = 0.0
var _engine_burst_t: float = 0.0
var _banner_t: float = 0.0
var _party_active: bool = false
var _confetti: Array[Dictionary] = []
var _sfx_player: AudioStreamPlayer = null

const PARTYBLOWER_SFX_PATH: String = "res://assets/audio/partyblower.mp3"

func _ready() -> void:
	name = "CandyPartyVFX"
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	z_index = 45

func setup(lvl: int, initial_state: Dictionary) -> void:
	_level = lvl
	_build_hud()
	update_state(initial_state)

func _build_hud() -> void:
	if _hud_panel != null:
		_hud_panel.queue_free()

	var cfg: Dictionary = CandyPartyManager.LEVEL_CONFIGS.get(_level, CandyPartyManager.LEVEL_CONFIGS[1])
	var accent: Color = cfg["accent"]

	_hud_panel = PanelContainer.new()
	_hud_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hud_panel.anchor_left = 1.0
	_hud_panel.anchor_right = 1.0
	_hud_panel.anchor_top = 0.0
	_hud_panel.anchor_bottom = 0.0
	_hud_panel.offset_left = -330
	_hud_panel.offset_right = -18
	_hud_panel.offset_top = 66
	_hud_panel.offset_bottom = 158
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.07, 0.06, 0.12, 0.88)
	sb.border_color = accent
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(12)
	sb.content_margin_left = 12
	sb.content_margin_right = 12
	sb.content_margin_top = 8
	sb.content_margin_bottom = 8
	_hud_panel.add_theme_stylebox_override("panel", sb)
	add_child(_hud_panel)

	var vbox := VBoxContainer.new()
	vbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vbox.add_theme_constant_override("separation", 4)
	_hud_panel.add_child(vbox)

	var h := HBoxContainer.new()
	h.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vbox.add_child(h)

	_title_lbl = Label.new()
	_title_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_title_lbl.add_theme_font_size_override("font_size", 13)
	_title_lbl.add_theme_color_override("font_color", accent.lightened(0.28))
	_title_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	h.add_child(_title_lbl)

	_value_lbl = Label.new()
	_value_lbl.add_theme_font_size_override("font_size", 13)
	_value_lbl.add_theme_color_override("font_color", Color(1.0, 0.96, 0.88))
	_value_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	h.add_child(_value_lbl)

	_progress_bar = ProgressBar.new()
	_progress_bar.custom_minimum_size = Vector2(0, 14)
	_progress_bar.show_percentage = false
	_progress_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var bg_s := StyleBoxFlat.new()
	bg_s.bg_color = Color(0.14, 0.14, 0.22, 0.95)
	bg_s.set_corner_radius_all(6)
	var fg_s := StyleBoxFlat.new()
	fg_s.bg_color = accent
	fg_s.set_corner_radius_all(6)
	_progress_bar.add_theme_stylebox_override("background", bg_s)
	_progress_bar.add_theme_stylebox_override("fill", fg_s)
	vbox.add_child(_progress_bar)

	_sub_lbl = Label.new()
	_sub_lbl.add_theme_font_size_override("font_size", 11)
	_sub_lbl.add_theme_color_override("font_color", Color(0.78, 0.84, 0.94))
	_sub_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vbox.add_child(_sub_lbl)

	# Центральный баннер вспышек механик
	_flash_lbl = Label.new()
	_flash_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_flash_lbl.anchor_left = 0.2
	_flash_lbl.anchor_right = 0.8
	_flash_lbl.anchor_top = 0.16
	_flash_lbl.anchor_bottom = 0.26
	_flash_lbl.add_theme_font_size_override("font_size", 26)
	_flash_lbl.add_theme_color_override("font_color", Color(1.0, 0.95, 0.85))
	_flash_lbl.add_theme_color_override("font_outline_color", Color(0.05, 0.02, 0.08, 0.95))
	_flash_lbl.add_theme_constant_override("outline_size", 6)
	_flash_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_flash_lbl.visible = false
	add_child(_flash_lbl)

func update_state(state: Dictionary) -> void:
	if _hud_panel == null:
		return
	var wave: int = int(state.get("wave", 1))
	var total_waves: int = int(state.get("total_waves", 1))
	match _level:
		1:
			var chg: float = float(state.get("wave_charge", 0.0))
			var mx: float = float(state.get("wave_max", 100000.0))
			_title_lbl.text = "🌊 ВОЛНА ПРОБИТИЯ"
			_value_lbl.text = "%d / %d" % [int(chg), int(mx)]
			_progress_bar.max_value = mx
			_progress_bar.value = minf(chg, mx)
			_sub_lbl.text = "Волна %d/%d • Пробитие/Суперпробитие +50%%" % [wave, total_waves]
		2:
			var orb: int = int(state.get("orbital_charges", 0))
			var omx: int = int(state.get("orbital_max", 50))
			_title_lbl.text = "🛰️ ОРБИТАЛЬНАЯ ПУШКА"
			_value_lbl.text = "%d / %d" % [orb, omx]
			_progress_bar.max_value = float(omx)
			_progress_bar.value = float(mini(orb, omx))
			_sub_lbl.text = "Волна %d/%d • DoT +50%% • Каскад по соседям" % [wave, total_waves]
		3:
			_title_lbl.text = "🔨 БЕЙ КРОТА!"
			_value_lbl.text = "Волна %d/%d" % [wave, total_waves]
			_progress_bar.max_value = 4.0
			_progress_bar.value = 4.0
			_sub_lbl.text = "Бонус-атаки +50%% • Повтор 50%% (×3) • Рука: 10 000"
		4:
			var eng: int = int(state.get("engine_vectors", 0))
			var emx: int = int(state.get("engine_max", 200))
			_title_lbl.text = "⚙️ ДВИЖОК КОНСОЛИ"
			_value_lbl.text = "%d / %d" % [eng, emx]
			_progress_bar.max_value = float(emx)
			_progress_bar.value = float(mini(eng, emx))
			_sub_lbl.text = "Волна %d/%d • Бинарн. +40%% (Крит 100%%)" % [wave, total_waves]
		5:
			var active: bool = bool(state.get("party_active", false))
			_party_active = active
			if active:
				var av: float = float(state.get("party_av", 0.0))
				var mav: float = float(state.get("party_max_av", 100.0))
				_title_lbl.text = "🎉 ВЕЧЕРИНКА АКТИВНА!"
				_value_lbl.text = "%.1f ИД" % av
				_progress_bar.max_value = mav
				_progress_bar.value = clampf(av, 0.0, mav)
				_sub_lbl.text = "СКР +100%% • Конфетти-отскоки 80%% (×3)!"
				if _confetti.is_empty():
					_spawn_confetti_burst(90)
			else:
				var dmg: float = float(state.get("party_dmg", 0.0))
				var dmx: float = float(state.get("party_max", 1000000.0))
				_title_lbl.text = "🎊 ЗАПИСЬ ВЕЧЕРИНКИ"
				_value_lbl.text = "%dк / 1000к" % int(dmg / 1000.0)
				_progress_bar.max_value = dmx
				_progress_bar.value = minf(dmg, dmx)
				_sub_lbl.text = "Волна %d/%d • Урон +200%% • Бинарн. +200%%" % [wave, total_waves]

func trigger_effect(effect_id: String, payload: Dictionary) -> void:
	match effect_id:
		"candy_wave":
			_wave_flash_t = 1.1
			_show_banner("🌊🔥 ОГНЕННАЯ ВОЛНА ПРОБИТИЯ!", Color(1.0, 0.50, 0.20))
		"orbital_cannon":
			_orbital_beam_t = 1.2
			_show_banner("🛰️⚡ ЗАЛП ОРБИТАЛЬНОЙ ПУШКИ! (5 ур. всех DoT)", Color(0.75, 0.45, 1.0))
		"whack_mole_applied":
			_mech_hand_t = 0.75
			_show_banner("🔨 БЕЙ КРОТА! (%s)" % String(payload.get("target", "")), Color(1.0, 0.78, 0.22))
		"mech_hand":
			_mech_hand_t = 0.55
			_show_banner("🦾 МЕХАНИЧЕСКАЯ РУКА — 10 000!", Color(1.0, 0.85, 0.35))
		"console_engine":
			_engine_burst_t = 1.2
			_show_banner("⚙️💻 ДВИЖОК 200/200 — ВСЕ НАВЫКИ Е +50%!", Color(0.22, 0.98, 0.68))
		"party_start":
			_party_active = true
			_spawn_confetti_burst(110)
			_play_partyblower_sfx()
			_show_banner("🎉🎊 ВЕЧЕРИНКА! СКР +100% И КОНФЕТТИ!", Color(1.0, 0.38, 0.78))
		"party_end":
			_party_active = false
	queue_redraw()

func _show_banner(text: String, col: Color) -> void:
	if _flash_lbl == null:
		return
	_flash_lbl.text = text
	_flash_lbl.add_theme_color_override("font_color", col)
	_flash_lbl.visible = true
	_banner_t = 1.8

func _play_partyblower_sfx() -> void:
	if _sfx_player == null:
		_sfx_player = AudioStreamPlayer.new()
		_sfx_player.volume_db = -9.0
		add_child(_sfx_player)
	var stream: AudioStream = null
	if ResourceLoader.exists(PARTYBLOWER_SFX_PATH):
		stream = load(PARTYBLOWER_SFX_PATH) as AudioStream
	if stream == null:
		var abs_p := ProjectSettings.globalize_path(PARTYBLOWER_SFX_PATH)
		if FileAccess.file_exists(abs_p):
			var mp3 := AudioStreamMP3.new()
			mp3.data = FileAccess.get_file_as_bytes(abs_p)
			stream = mp3
	if stream != null:
		_sfx_player.stream = stream
		_sfx_player.volume_db = -9.0
		_sfx_player.play()

func _spawn_confetti_burst(count: int) -> void:
	var vp := get_viewport_rect().size
	if vp.x <= 10.0:
		vp = Vector2(1600, 900)
	var palette: Array[Color] = [
		Color(1.0, 0.35, 0.72), Color(1.0, 0.85, 0.25), Color(0.30, 0.90, 1.0),
		Color(0.45, 1.0, 0.55), Color(0.85, 0.45, 1.0), Color(1.0, 0.52, 0.25)
	]
	for _i in range(count):
		_confetti.append({
			"x": randf_range(0.0, vp.x),
			"y": randf_range(-180.0, vp.y * 0.45),
			"vx": randf_range(-55.0, 55.0),
			"vy": randf_range(120.0, 290.0),
			"size": randf_range(6.0, 13.0),
			"rot": randf_range(0.0, TAU),
			"vrot": randf_range(-6.0, 6.0),
			"col": palette[randi() % palette.size()]
		})

func _process(delta: float) -> void:
	# Компенсируем ускорение 2x, чтобы надписи и спецэффекты читались в нормальном темпе
	var real_delta: float = delta / maxf(Engine.time_scale, 0.01)
	var needs_redraw := false
	if _wave_flash_t > 0.0:
		_wave_flash_t = maxf(0.0, _wave_flash_t - real_delta)
		needs_redraw = true
	if _orbital_beam_t > 0.0:
		_orbital_beam_t = maxf(0.0, _orbital_beam_t - real_delta)
		needs_redraw = true
	if _mech_hand_t > 0.0:
		_mech_hand_t = maxf(0.0, _mech_hand_t - real_delta)
		needs_redraw = true
	if _engine_burst_t > 0.0:
		_engine_burst_t = maxf(0.0, _engine_burst_t - real_delta)
		needs_redraw = true
	if _banner_t > 0.0:
		_banner_t = maxf(0.0, _banner_t - real_delta)
		if _flash_lbl != null:
			_flash_lbl.modulate.a = clampf(_banner_t / 0.45, 0.0, 1.0)
			if _banner_t <= 0.0:
				_flash_lbl.visible = false

	if not _confetti.is_empty():
		var vp := get_viewport_rect().size
		if vp.x <= 10.0:
			vp = Vector2(1600, 900)
		var alive: Array[Dictionary] = []
		for p in _confetti:
			p["x"] = float(p["x"]) + float(p["vx"]) * real_delta
			p["y"] = float(p["y"]) + float(p["vy"]) * real_delta
			p["rot"] = float(p["rot"]) + float(p["vrot"]) * real_delta
			if float(p["y"]) > vp.y + 30.0:
				if _party_active:
					p["y"] = randf_range(-60.0, -10.0)
					p["x"] = randf_range(0.0, vp.x)
					alive.append(p)
			else:
				alive.append(p)
		_confetti = alive
		needs_redraw = true

	if needs_redraw:
		queue_redraw()

func _draw() -> void:
	var vp := get_viewport_rect().size
	if vp.x <= 10.0:
		return

	# 1. Огненная Волна пробития
	if _wave_flash_t > 0.0:
		var prog := 1.0 - (_wave_flash_t / 1.1)
		var y_pos := lerpf(vp.y * 0.10, vp.y * 0.65, prog)
		var alpha := clampf(_wave_flash_t / 1.1, 0.0, 1.0)
		draw_rect(Rect2(0, y_pos - 45, vp.x, 90), Color(1.0, 0.42, 0.12, 0.35 * alpha))
		draw_line(Vector2(0, y_pos), Vector2(vp.x, y_pos), Color(1.0, 0.88, 0.45, 0.85 * alpha), 6.0)

	# 2. Луч Орбитальной пушки
	if _orbital_beam_t > 0.0:
		var a := clampf(_orbital_beam_t / 1.2, 0.0, 1.0)
		var cx := vp.x * 0.5
		var w := 180.0 * a
		draw_rect(Rect2(cx - w * 0.5, 0, w, vp.y * 0.58), Color(0.62, 0.30, 1.0, 0.38 * a))
		draw_rect(Rect2(cx - w * 0.22, 0, w * 0.44, vp.y * 0.58), Color(0.85, 0.95, 1.0, 0.72 * a))
		draw_arc(Vector2(cx, vp.y * 0.36), 60.0 + (1.0 - a) * 260.0, 0, TAU, 48, Color(0.75, 0.48, 1.0, 0.75 * a), 5.0)

	# 3. Вспышка Механической руки / Бей крота
	if _mech_hand_t > 0.0:
		var a := clampf(_mech_hand_t / 0.75, 0.0, 1.0)
		var center := Vector2(vp.x * 0.5, vp.y * 0.34)
		draw_arc(center, 40.0 + (1.0 - a) * 190.0, 0, TAU, 36, Color(1.0, 0.78, 0.20, 0.80 * a), 6.0)

	# 4. Перегрузка Движка Консоли
	if _engine_burst_t > 0.0:
		var a := clampf(_engine_burst_t / 1.2, 0.0, 1.0)
		draw_rect(Rect2(0, 0, vp.x, vp.y), Color(0.10, 0.85, 0.58, 0.16 * a))
		var grid_step := 90.0
		var gx := 0.0
		while gx < vp.x:
			draw_line(Vector2(gx, 0), Vector2(gx, vp.y), Color(0.20, 1.0, 0.70, 0.20 * a), 1.0)
			gx += grid_step

	# 5. Конфетти Вечеринки!
	for p in _confetti:
		var px := float(p["x"])
		var py := float(p["y"])
		var sz := float(p["size"])
		var col: Color = p["col"]
		var r := float(p["rot"])
		var dx := cos(r) * sz * 0.6
		var dy := sin(r) * sz * 0.35
		var pts := PackedVector2Array([
			Vector2(px - dx, py - dy),
			Vector2(px + dy, py - dx),
			Vector2(px + dx, py + dy),
			Vector2(px - dy, py + dx)
		])
		draw_colored_polygon(pts, col)
