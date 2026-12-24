class_name DistortionBossVFX
extends Control

## Глитч-визуал Босса «Искажение» (баг / сбой реальности / повреждённый буфер кадра):
## - Без навязчивых летающих полосок: короткие дискретные глитч-импульсы (битые пиксельные блоки,
##   хроматические разрывы, системные артефакты ERR_0x1F / NaN / ▓▒░)
## - При активном щите «Неправильного синтеза» — искажённая глитч-рамка прямо на карточке босса
## - Мощные глитч-вспышки при активации синтеза, разрушении щита (-20% ХП) и переходе в Фазу 2

const GLITCH_TOKENS: Array[String] = [
	"ERR_0x1F", "NaN", "NULL_REF", "▓▒░", "0xDEAD", "SYN_ERR", "MEM_CORRUPT", "???"
]

var _phase: int = 1
var _shield_active: bool = false
var _synthesis_ratio: float = 0.0
var _burst_timer: float = 0.0
var _next_glitch_cd: float = 1.6
var _glitch_blocks: Array[Dictionary] = []
var _card_overlay: Control = null

func _ready() -> void:
	name = "DistortionBossVFX"
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	z_index = 180

func sync_from_boss(boss: CombatUnit, boss_panel: Control = null) -> void:
	if boss == null or not boss.is_alive():
		visible = false
		if _card_overlay != null and is_instance_valid(_card_overlay):
			_card_overlay.visible = false
		return

	visible = true
	_phase = int(boss.get_meta("phase", 1))
	var sh_val: float = float(boss.get_meta("shield_value", 0.0))
	var syn_stk: int = int(boss.get_meta("distortion_synthesis_stacks", 0))
	_shield_active = (sh_val > 0.0) or (syn_stk > 0)
	_synthesis_ratio = clampf(float(syn_stk) / 30.0, 0.0, 1.0)

	# Привязываем/обновляем глитч-рамку на самой карточке Босса
	if boss_panel != null and is_instance_valid(boss_panel):
		if _card_overlay == null or not is_instance_valid(_card_overlay) or _card_overlay.get_parent() != boss_panel:
			if _card_overlay != null and is_instance_valid(_card_overlay):
				_card_overlay.queue_free()
			_card_overlay = _CardGlitchFrame.new()
			boss_panel.add_child(_card_overlay)
		_card_overlay.visible = _shield_active or (_phase >= 2)
		_card_overlay.set_meta("shield_active", _shield_active)
		_card_overlay.set_meta("phase", _phase)
		_card_overlay.set_meta("syn_ratio", _synthesis_ratio)

	if boss.has_meta("distortion_vfx_event"):
		var ev := String(boss.get_meta("distortion_vfx_event", ""))
		boss.remove_meta("distortion_vfx_event")
		match ev:
			"synthesis":
				play_synthesis_activated()
			"shatter":
				play_synthesis_shatter()
			"phase2":
				play_phase_2_transition()

func _spawn_glitch_blocks(count: int, strong: bool = false) -> void:
	_glitch_blocks.clear()
	for _i in range(count):
		var is_edge: bool = randf() < 0.72 and not strong
		var rx: float = randf_range(0.0, 0.14) if (is_edge and randf() < 0.5) else (randf_range(0.84, 0.98) if is_edge else randf_range(0.05, 0.92))
		var ry: float = randf_range(0.04, 0.94)
		_glitch_blocks.append({
			"x": rx,
			"y": ry,
			"w": randf_range(22.0, 120.0 if strong else 64.0),
			"h": randf_range(4.0, 22.0 if strong else 12.0),
			"dx": randf_range(-8.0, 8.0),
			"token": GLITCH_TOKENS[randi() % GLITCH_TOKENS.size()] if randf() < 0.35 else "",
			"dark": randf() < 0.30,
		})

func _process(delta: float) -> void:
	if not visible:
		return
	if _burst_timer > 0.0:
		_burst_timer = maxf(0.0, _burst_timer - delta)
		if randf() < 0.35:
			_spawn_glitch_blocks(10 if _burst_timer > 0.25 else 5, _burst_timer > 0.25)
		queue_redraw()
		return

	_next_glitch_cd -= delta
	if _next_glitch_cd <= 0.0:
		# Короткий резкий сбой (0.08–0.15 сек), затем тишина
		_burst_timer = randf_range(0.08, 0.16)
		_spawn_glitch_blocks(4 if _phase == 1 else 7, false)
		_next_glitch_cd = randf_range(1.1, 2.2) if _phase >= 2 else randf_range(1.9, 3.6)
		queue_redraw()
	elif not _glitch_blocks.is_empty():
		_glitch_blocks.clear()
		queue_redraw()

func _draw() -> void:
	if _glitch_blocks.is_empty():
		return
	var sz := size
	if sz.x < 10.0 or sz.y < 10.0:
		return
	var font := ThemeDB.fallback_font
	var strong: bool = _burst_timer > 0.22
	var alpha: float = 0.52 if strong else 0.28

	for blk in _glitch_blocks:
		var px: float = float(blk["x"]) * sz.x
		var py: float = float(blk["y"]) * sz.y
		var w: float = float(blk["w"])
		var h: float = float(blk["h"])
		var dx: float = float(blk["dx"])
		if bool(blk["dark"]):
			draw_rect(Rect2(px, py, w, h), Color(0.02, 0.01, 0.04, alpha + 0.25))
			draw_rect(Rect2(px + dx, py, w, 2.0), Color(0.15, 0.98, 1.0, alpha + 0.15))
		else:
			# Хроматический сдвиг RGB (циан + маджента) как при битом GPU-кадре
			draw_rect(Rect2(px - 4.0, py, w, h), Color(0.12, 0.96, 1.0, alpha * 0.75))
			draw_rect(Rect2(px + 4.0, py + 1.0, w, h), Color(1.0, 0.14, 0.62, alpha * 0.75))
			draw_rect(Rect2(px, py, w * 0.6, h * 0.5), Color(0.95, 0.98, 1.0, alpha * 0.35))
		var tok: String = String(blk["token"])
		if not tok.is_empty() and font != null:
			draw_string(font, Vector2(px + 2.0, py + h + 11.0), tok, HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Color(0.25, 0.98, 1.0, alpha + 0.25))

func play_synthesis_activated() -> void:
	_burst_timer = 0.55
	_spawn_glitch_blocks(12, true)
	_show_floating_banner("ERR::0x30  НЕПРАВИЛЬНЫЙ СИНТЕЗ • ЩИТ АКТИВЕН (-75% УРОНА)", Color(0.22, 0.96, 1.0))

func play_synthesis_shatter() -> void:
	_burst_timer = 0.75
	_spawn_glitch_blocks(16, true)
	_show_floating_banner("FATAL::SHATTER  ЩИТ СИНТЕЗА РАЗРУШЕН (-20% МАКС. ХП)", Color(1.0, 0.26, 0.68))

func play_phase_2_transition() -> void:
	_phase = 2
	_burst_timer = 0.85
	_spawn_glitch_blocks(18, true)
	_show_floating_banner("CRITICAL_BUG::PHASE_II  ИСКАЖЕНИЕ — СИНГУЛЯРНЫЙ РАЗЛОМ", Color(0.96, 0.28, 1.0))

func _show_floating_banner(text: String, accent: Color) -> void:
	var old := get_node_or_null("DistortionEventBanner")
	if old != null and is_instance_valid(old):
		old.queue_free()

	var panel := PanelContainer.new()
	panel.name = "DistortionEventBanner"
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.set_anchors_preset(Control.PRESET_CENTER_TOP)
	panel.offset_top = 86
	panel.offset_left = -340
	panel.offset_right = 340
	panel.offset_bottom = 136

	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.04, 0.02, 0.08, 0.94)
	sb.border_color = accent
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(4)
	sb.content_margin_left = 18
	sb.content_margin_right = 18
	sb.content_margin_top = 8
	sb.content_margin_bottom = 8
	panel.add_theme_stylebox_override("panel", sb)

	var lbl := Label.new()
	lbl.text = text
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	lbl.add_theme_font_size_override("font_size", 17)
	lbl.add_theme_color_override("font_color", accent)
	panel.add_child(lbl)
	add_child(panel)

	panel.modulate.a = 0.0
	var tw := create_tween()
	tw.tween_property(panel, "modulate:a", 1.0, 0.12)
	tw.tween_interval(1.6)
	tw.tween_property(panel, "modulate:a", 0.0, 0.40)
	tw.tween_callback(func():
		if is_instance_valid(panel):
			panel.queue_free()
	)


class _CardGlitchFrame extends Control:
	var _tick_cd: float = 0.0
	var _jitter_x: float = 0.0
	var _jitter_y: float = 0.0
	var _edge_blocks: Array[Dictionary] = []
	var _corner_err: String = "ERR_0x1F"

	func _ready() -> void:
		name = "DistortionCardGlitchFrame"
		set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		z_index = 25

	func _process(delta: float) -> void:
		if not visible:
			return
		_tick_cd -= delta
		if _tick_cd <= 0.0:
			var shield_on: bool = bool(get_meta("shield_active", false))
			var ph: int = int(get_meta("phase", 1))
			# Дискретные «дёрганые» тики, как у реального бага/глитча
			_tick_cd = randf_range(0.09, 0.24) if shield_on else randf_range(0.25, 0.65)
			var amp: float = 3.5 if shield_on else 1.8
			_jitter_x = randf_range(-amp, amp) if randf() < 0.65 else 0.0
			_jitter_y = randf_range(-2.0, 2.0) if randf() < 0.45 else 0.0
			_corner_err = GLITCH_TOKENS[randi() % GLITCH_TOKENS.size()]
			_edge_blocks.clear()
			var cnt: int = (8 if shield_on else 3) + (3 if ph >= 2 else 0)
			for _i in range(cnt):
				var side: int = randi() % 4
				_edge_blocks.append({
					"side": side,
					"t": randf_range(0.04, 0.90),
					"len": randf_range(10.0, 34.0),
					"thick": randf_range(3.0, 7.0),
					"cyan": randf() < 0.5,
				})
			queue_redraw()

	func _draw() -> void:
		var sz := size
		if sz.x < 10.0 or sz.y < 10.0:
			return
		var shield_on: bool = bool(get_meta("shield_active", false))
		var ph: int = int(get_meta("phase", 1))

		# Двойная хроматическая глитч-рамка вокруг карточки Босса
		var c_cyan: Color = Color(0.15, 0.96, 1.0, 0.90 if shield_on else 0.45)
		var c_mag: Color = Color(1.0, 0.16, 0.68, 0.88 if shield_on else 0.45)
		var border_w: float = 2.5 if shield_on else 1.5
		draw_rect(Rect2(-2.0 + _jitter_x, -2.0 + _jitter_y, sz.x + 4.0, sz.y + 4.0), c_cyan, false, border_w)
		draw_rect(Rect2(2.0 - _jitter_x, 1.0 - _jitter_y, sz.x - 2.0, sz.y - 2.0), c_mag, false, border_w)

		# Битые пиксельные блоки вдоль рамки карточки
		for b in _edge_blocks:
			var side: int = int(b["side"])
			var t: float = float(b["t"])
			var blen: float = float(b["len"])
			var th: float = float(b["thick"])
			var col: Color = c_cyan if bool(b["cyan"]) else c_mag
			match side:
				0: draw_rect(Rect2(t * sz.x, -3.0 + _jitter_y, blen, th), col)
				1: draw_rect(Rect2(t * sz.x, sz.y - th + 3.0 - _jitter_y, blen, th), col)
				2: draw_rect(Rect2(-3.0 + _jitter_x, t * sz.y, th, blen), col)
				3: draw_rect(Rect2(sz.x - th + 3.0 - _jitter_x, t * sz.y, th, blen), col)

		# Текстовый артефакт бага в углу карточки пока активен щит
		if shield_on:
			var font := ThemeDB.fallback_font
			if font != null:
				var tag_col := Color(0.25, 0.98, 1.0, 0.92) if ph == 1 else Color(1.0, 0.30, 0.78, 0.92)
				draw_string(font, Vector2(6.0 + _jitter_x, 13.0), _corner_err, HORIZONTAL_ALIGNMENT_LEFT, -1, 10, tag_col)
