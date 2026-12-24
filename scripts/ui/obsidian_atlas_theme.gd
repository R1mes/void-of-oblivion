extends RefCounted

## Единая дизайн-система «Обсидиановый Атлас» для Void of Oblivion.
## Включает живой интерактивный фон (параллакс, частицы звёздной пыли, лучи света, астролябию).

const BG_OBSIDIAN := Color(0.032, 0.038, 0.060, 1.0)
const PANEL_DARK := Color(0.056, 0.064, 0.096, 0.88)
const PANEL_CARD := Color(0.074, 0.084, 0.124, 0.90)
const GOLD := Color(0.92, 0.74, 0.34, 1.0)
const GOLD_BRIGHT := Color(1.0, 0.86, 0.48, 1.0)
const GOLD_SOFT := Color(0.92, 0.74, 0.34, 0.38)
const ICE := Color(0.46, 0.84, 1.0, 1.0)
const VIOLET := Color(0.76, 0.56, 1.0, 1.0)
const CRIMSON := Color(0.94, 0.38, 0.44, 1.0)
const TEXT_LIGHT := Color(0.97, 0.95, 0.90, 1.0)
const TEXT_MUTED := Color(0.74, 0.78, 0.86, 0.92)


static var _cached_regular_font: Font = null
static var _cached_bold_font: Font = null


static func get_font(bold: bool = false) -> Font:
	if bold and _cached_bold_font != null:
		return _cached_bold_font
	if not bold and _cached_regular_font != null:
		return _cached_regular_font
	# Используем шрифты из game_theme.tres, чтобы сохранить все fallbacks
	# (NotoColorEmoji, NotoSansSymbols, NotoSansSymbols2, NotoSansMath-Regular).
	var theme_res: Theme = load("res://assets/fonts/game_theme.tres") as Theme
	if theme_res != null:
		if bold:
			var bf: Font = theme_res.get_font("bold_font", "RichTextLabel")
			if bf != null:
				_cached_bold_font = bf
				return _cached_bold_font
		var rf: Font = theme_res.default_font
		if rf != null:
			_cached_regular_font = rf
			return _cached_regular_font
	var p := "res://assets/fonts/NotoSans-Bold.ttf" if bold else "res://assets/fonts/NotoSans-Regular.ttf"
	if ResourceLoader.exists(p):
		return load(p) as Font
	return ThemeDB.fallback_font


static func make_panel_style(bg: Color, border: Color, radius: int = 10, border_w: int = 1, pad_h: int = 14, pad_v: int = 12) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(border_w)
	sb.set_corner_radius_all(radius)
	sb.content_margin_left = pad_h
	sb.content_margin_right = pad_h
	sb.content_margin_top = pad_v
	sb.content_margin_bottom = pad_v
	return sb


static func build_backdrop(parent: Control) -> Control:
	var root := Control.new()
	root.name = "ObsidianAtlasBackdrop"
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.z_index = -50
	parent.add_child(root)
	parent.move_child(root, 0)

	# Глубокий космически-обсидиановый базовый градиент (не просто чёрный!)
	var grad_bg := Gradient.new()
	grad_bg.offsets = PackedFloat32Array([0.0, 0.48, 1.0])
	grad_bg.colors = PackedColorArray([
		Color(0.036, 0.044, 0.082, 1.0),
		Color(0.048, 0.042, 0.078, 1.0),
		Color(0.024, 0.028, 0.048, 1.0),
	])
	var gbt := GradientTexture2D.new()
	gbt.gradient = grad_bg
	gbt.fill_from = Vector2(0.0, 0.0)
	gbt.fill_to = Vector2(1.0, 1.0)
	var bg_tex := TextureRect.new()
	bg_tex.texture = gbt
	bg_tex.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg_tex.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(bg_tex)

	# Живой атмосферный арт с параллаксом за курсором
	var parallax := _ParallaxArtLayer.new()
	parallax.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	parallax.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(parallax)

	# Мягкая боковая виньетка (левая колонка идеально читается, правая часть сияет!)
	var grad := Gradient.new()
	grad.offsets = PackedFloat32Array([0.0, 0.30, 0.68, 1.0])
	grad.colors = PackedColorArray([
		Color(0.026, 0.030, 0.052, 0.90),
		Color(0.026, 0.030, 0.052, 0.62),
		Color(0.026, 0.030, 0.052, 0.28),
		Color(0.026, 0.030, 0.052, 0.60),
	])
	var gt := GradientTexture2D.new()
	gt.gradient = grad
	gt.fill_from = Vector2(0.0, 0.5)
	gt.fill_to = Vector2(1.0, 0.5)
	var vig := TextureRect.new()
	vig.texture = gt
	vig.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	vig.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(vig)

	# Интерактивный слой: золотая астролябия, лучи света, звёздная пыль, оси
	var decor := _AstrolabeDecor.new()
	decor.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	decor.mouse_filter = Control.MOUSE_FILTER_IGNORE
	decor.show_particles = true
	root.add_child(decor)
	return root


static func build_astrolabe_node(center_ratio: Vector2 = Vector2(0.5, 0.42), radius: float = 128.0, speed: float = 1.0) -> Control:
	var n := _AstrolabeDecor.new()
	n.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	n.mouse_filter = Control.MOUSE_FILTER_IGNORE
	n.center_ratio = center_ratio
	n.base_radius = radius
	n.rot_speed = speed
	n.draw_axes = false
	n.bright = true
	n.show_particles = true
	return n


static func style_editorial_row(btn: Button, accent: Color = GOLD, skew_x: float = 0.06) -> void:
	var sb_n := StyleBoxFlat.new()
	sb_n.bg_color = Color(0.062, 0.070, 0.106, 0.78)
	sb_n.border_color = Color(1.0, 1.0, 1.0, 0.11)
	sb_n.border_width_left = 3
	sb_n.border_width_bottom = 1
	sb_n.skew = Vector2(skew_x, 0.0)
	sb_n.set_corner_radius_all(3)

	var sb_h := sb_n.duplicate() as StyleBoxFlat
	sb_h.bg_color = Color(accent.r * 0.24 + 0.07, accent.g * 0.22 + 0.07, accent.b * 0.22 + 0.09, 0.94)
	sb_h.border_color = accent
	sb_h.shadow_color = Color(accent.r, accent.g, accent.b, 0.28)
	sb_h.shadow_size = 12

	var sb_p := sb_h.duplicate() as StyleBoxFlat
	sb_p.bg_color = Color(accent.r * 0.32 + 0.08, accent.g * 0.28 + 0.08, accent.b * 0.24 + 0.09, 0.98)

	var sb_d := StyleBoxFlat.new()
	sb_d.bg_color = Color(0.032, 0.036, 0.056, 0.72)
	sb_d.border_color = Color(1.0, 1.0, 1.0, 0.05)
	sb_d.border_width_left = 2
	sb_d.skew = Vector2(skew_x, 0.0)
	sb_d.set_corner_radius_all(3)

	btn.add_theme_stylebox_override("normal", sb_n)
	btn.add_theme_stylebox_override("hover", sb_h)
	btn.add_theme_stylebox_override("pressed", sb_p)
	btn.add_theme_stylebox_override("focus", sb_h)
	btn.add_theme_stylebox_override("disabled", sb_d)
	btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND


static func style_primary_cta(btn: Button, skew_x: float = 0.07) -> void:
	var sb_n := StyleBoxFlat.new()
	sb_n.bg_color = Color(0.92, 0.74, 0.34, 0.96)
	sb_n.border_color = Color(1.0, 0.92, 0.62, 0.98)
	sb_n.border_width_left = 4
	sb_n.set_corner_radius_all(4)
	sb_n.skew = Vector2(skew_x, 0.0)
	sb_n.shadow_color = Color(0.92, 0.74, 0.34, 0.32)
	sb_n.shadow_size = 16

	var sb_h := sb_n.duplicate() as StyleBoxFlat
	sb_h.bg_color = GOLD_BRIGHT
	sb_h.shadow_size = 24

	var sb_p := sb_n.duplicate() as StyleBoxFlat
	sb_p.bg_color = Color(0.84, 0.66, 0.28, 1.0)

	var sb_d := StyleBoxFlat.new()
	sb_d.bg_color = Color(0.14, 0.13, 0.10, 0.75)
	sb_d.set_corner_radius_all(4)
	sb_d.skew = Vector2(skew_x, 0.0)

	btn.add_theme_stylebox_override("normal", sb_n)
	btn.add_theme_stylebox_override("hover", sb_h)
	btn.add_theme_stylebox_override("pressed", sb_p)
	btn.add_theme_stylebox_override("focus", sb_h)
	btn.add_theme_stylebox_override("disabled", sb_d)
	btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND


static func style_tab_button(btn: Button, is_active: bool, accent: Color = GOLD) -> void:
	if btn == null or not is_instance_valid(btn):
		return
	var fb := get_font(true)
	var fr := get_font(false)
	btn.add_theme_font_override("font", fb if is_active else fr)
	btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND

	var sb := StyleBoxFlat.new()
	sb.skew = Vector2(0.06, 0.0)
	sb.set_corner_radius_all(5)
	sb.content_margin_left = 18
	sb.content_margin_right = 18
	sb.content_margin_top = 8
	sb.content_margin_bottom = 8
	if is_active:
		sb.bg_color = accent
		sb.border_color = Color(minf(accent.r + 0.14, 1.0), minf(accent.g + 0.14, 1.0), minf(accent.b + 0.14, 1.0), 1.0)
		sb.set_border_width_all(1)
		sb.shadow_color = Color(accent.r, accent.g, accent.b, 0.30)
		sb.shadow_size = 10
		btn.add_theme_color_override("font_color", Color(0.06, 0.05, 0.04))
		btn.add_theme_color_override("font_hover_color", Color(0.06, 0.05, 0.04))
		btn.add_theme_color_override("font_pressed_color", Color(0.06, 0.05, 0.04))
		btn.add_theme_stylebox_override("normal", sb)
		btn.add_theme_stylebox_override("hover", sb)
		btn.add_theme_stylebox_override("pressed", sb)
		btn.add_theme_stylebox_override("focus", sb)
	else:
		sb.bg_color = Color(0.065, 0.074, 0.110, 0.78)
		sb.border_color = Color(accent.r, accent.g, accent.b, 0.28)
		sb.border_width_bottom = 2
		sb.border_width_left = 1
		sb.border_width_right = 1
		sb.border_width_top = 1
		var sb_h := sb.duplicate() as StyleBoxFlat
		sb_h.bg_color = Color(accent.r * 0.20 + 0.06, accent.g * 0.18 + 0.06, accent.b * 0.18 + 0.09, 0.92)
		sb_h.border_color = accent
		btn.add_theme_color_override("font_color", TEXT_MUTED)
		btn.add_theme_color_override("font_hover_color", TEXT_LIGHT)
		btn.add_theme_color_override("font_pressed_color", accent)
		btn.add_theme_stylebox_override("normal", sb)
		btn.add_theme_stylebox_override("hover", sb_h)
		btn.add_theme_stylebox_override("pressed", sb_h)
		btn.add_theme_stylebox_override("focus", sb)


static func build_global_theme() -> Theme:
	var t := Theme.new()
	var fr := get_font(false)
	var fb := get_font(true)
	t.default_font = fr

	var b_n := make_panel_style(Color(0.072, 0.082, 0.122, 0.88), Color(0.92, 0.74, 0.34, 0.26), 8, 1, 12, 6)
	var b_h := make_panel_style(Color(0.155, 0.136, 0.106, 0.96), GOLD, 8, 1, 12, 6)
	var b_p := make_panel_style(Color(0.190, 0.156, 0.102, 0.98), GOLD_BRIGHT, 8, 1, 12, 6)
	var b_d := make_panel_style(Color(0.042, 0.046, 0.068, 0.65), Color(1, 1, 1, 0.06), 8, 1, 12, 6)
	t.set_stylebox("normal", "Button", b_n)
	t.set_stylebox("hover", "Button", b_h)
	t.set_stylebox("pressed", "Button", b_p)
	t.set_stylebox("focus", "Button", b_h)
	t.set_stylebox("disabled", "Button", b_d)
	t.set_color("font_color", "Button", TEXT_LIGHT)
	t.set_color("font_hover_color", "Button", GOLD_BRIGHT)
	t.set_color("font_pressed_color", "Button", GOLD_BRIGHT)
	t.set_color("font_disabled_color", "Button", Color(0.45, 0.48, 0.54, 0.65))

	var p_sb := make_panel_style(PANEL_DARK, Color(0.92, 0.74, 0.34, 0.24), 12, 1, 12, 10)
	t.set_stylebox("panel", "PanelContainer", p_sb)
	t.set_stylebox("panel", "Panel", p_sb)

	var le_sb := make_panel_style(Color(0.045, 0.052, 0.080, 0.94), Color(0.92, 0.74, 0.34, 0.38), 8, 1, 10, 6)
	t.set_stylebox("normal", "LineEdit", le_sb)
	t.set_stylebox("focus", "LineEdit", make_panel_style(Color(0.060, 0.068, 0.102, 0.96), GOLD, 8, 1, 10, 6))
	t.set_color("font_color", "LineEdit", TEXT_LIGHT)

	var sep_sb := StyleBoxLine.new()
	sep_sb.color = Color(0.92, 0.74, 0.34, 0.28)
	sep_sb.thickness = 1
	t.set_stylebox("separator", "HSeparator", sep_sb)
	t.set_stylebox("separator", "VSeparator", sep_sb)

	var sb_bg := StyleBoxFlat.new()
	sb_bg.bg_color = Color(0.04, 0.046, 0.072, 0.48)
	sb_bg.set_corner_radius_all(4)
	sb_bg.content_margin_left = 3
	sb_bg.content_margin_right = 3
	var sb_grab := StyleBoxFlat.new()
	sb_grab.bg_color = Color(0.92, 0.74, 0.34, 0.42)
	sb_grab.set_corner_radius_all(4)
	var sb_grab_h := StyleBoxFlat.new()
	sb_grab_h.bg_color = Color(0.92, 0.74, 0.34, 0.82)
	sb_grab_h.set_corner_radius_all(4)
	t.set_stylebox("scroll", "VScrollBar", sb_bg)
	t.set_stylebox("grabber", "VScrollBar", sb_grab)
	t.set_stylebox("grabber_highlight", "VScrollBar", sb_grab_h)
	t.set_stylebox("grabber_pressed", "VScrollBar", sb_grab_h)

	var pr_bg := StyleBoxFlat.new()
	pr_bg.bg_color = Color(1.0, 1.0, 1.0, 0.10)
	pr_bg.set_corner_radius_all(4)
	var pr_fg := StyleBoxFlat.new()
	pr_fg.bg_color = GOLD
	pr_fg.set_corner_radius_all(4)
	t.set_stylebox("background", "ProgressBar", pr_bg)
	t.set_stylebox("fill", "ProgressBar", pr_fg)
	t.set_font("font", "TabBar", fb)
	return t


static func harmonize_subtree(node: Node) -> void:
	if node == null or not is_instance_valid(node):
		return
	if node.get_meta("obsidian_skip", false):
		return

	if node is PanelContainer or node is Panel:
		var c := node as Control
		var sb := c.get_theme_stylebox("panel")
		if sb is StyleBoxFlat and c.has_theme_stylebox_override("panel"):
			var f := (sb as StyleBoxFlat).duplicate() as StyleBoxFlat
			if _is_legacy_slate_bg(f.bg_color):
				f.bg_color = Color(0.058, 0.066, 0.100, f.bg_color.a)
			if _is_legacy_slate_border(f.border_color):
				f.border_color = Color(0.92, 0.74, 0.34, clampf(f.border_color.a * 0.62, 0.22, 0.56))
			c.add_theme_stylebox_override("panel", f)
	elif node is Button and not node.has_meta("card_content_node"):
		var b := node as Button
		for state in ["normal", "hover", "pressed"]:
			if b.has_theme_stylebox_override(state):
				var sb := b.get_theme_stylebox(state)
				if sb is StyleBoxFlat:
					var f := (sb as StyleBoxFlat).duplicate() as StyleBoxFlat
					if _is_legacy_slate_bg(f.bg_color):
						f.bg_color = Color(0.072, 0.080, 0.118, f.bg_color.a) if state == "normal" else Color(0.155, 0.138, 0.108, f.bg_color.a)
					if _is_legacy_slate_border(f.border_color):
						f.border_color = Color(0.92, 0.74, 0.34, 0.34) if state == "normal" else Color(0.92, 0.74, 0.34, 0.90)
					b.add_theme_stylebox_override(state, f)

	for ch in node.get_children():
		harmonize_subtree(ch)


static func _is_legacy_slate_bg(col: Color) -> bool:
	return col.a > 0.30 and col.b > col.r + 0.015 and col.r < 0.24 and col.g < 0.28 and col.b < 0.42


static func _is_legacy_slate_border(col: Color) -> bool:
	return col.a > 0.14 and col.b > col.r + 0.05 and col.r < 0.48 and col.g < 0.58 and col.b < 0.80


class _ParallaxArtLayer extends Control:
	var _art: TextureRect = null
	var _offset: Vector2 = Vector2.ZERO

	func _ready() -> void:
		if ResourceLoader.exists("res://assets/backgrounds/velzebul_bg1.jpg"):
			_art = TextureRect.new()
			_art.texture = load("res://assets/backgrounds/velzebul_bg1.jpg") as Texture2D
			_art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			_art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
			_art.modulate = Color(0.48, 0.50, 0.68, 0.62)
			_art.mouse_filter = Control.MOUSE_FILTER_IGNORE
			add_child(_art)
			_sync_rect()

	func _notification(what: int) -> void:
		if what == NOTIFICATION_RESIZED:
			_sync_rect()

	func _sync_rect() -> void:
		if _art == null:
			return
		var pad := 28.0
		_art.size = size + Vector2(pad * 2.0, pad * 2.0)
		_art.position = Vector2(-pad, -pad) + _offset

	func _process(delta: float) -> void:
		if _art == null or not is_visible_in_tree():
			return
		var vp := get_viewport_rect().size
		if vp.x <= 1.0 or vp.y <= 1.0:
			return
		var m := get_viewport().get_mouse_position() / vp - Vector2(0.5, 0.5)
		var target := -m * 26.0
		_offset = _offset.lerp(target, minf(delta * 3.2, 1.0))
		_art.position = Vector2(-28.0, -28.0) + _offset


class _AstrolabeDecor extends Control:
	var _t: float = 0.0
	var center_ratio: Vector2 = Vector2(0.72, 0.50)
	var base_radius: float = 310.0
	var rot_speed: float = 0.16
	var draw_axes: bool = true
	var bright: bool = false
	var show_particles: bool = false
	var _particles: Array[Dictionary] = []

	func _ready() -> void:
		var rng := RandomNumberGenerator.new()
		rng.seed = 4219
		for _i in range(44):
			_particles.append({
				"x": rng.randf(),
				"y": rng.randf(),
				"r": rng.randf_range(1.1, 2.8),
				"sp": rng.randf_range(0.006, 0.022),
				"ph": rng.randf_range(0.0, TAU),
				"gold": rng.randf() < 0.62,
			})

	func _process(delta: float) -> void:
		if not is_visible_in_tree():
			return
		_t += delta
		queue_redraw()

	func _draw() -> void:
		var sz := size
		if sz.x <= 10.0 or sz.y <= 10.0:
			return

		var m := get_viewport().get_mouse_position() / Vector2(maxf(sz.x, 1.0), maxf(sz.y, 1.0)) - Vector2(0.5, 0.5)
		var shift := -m * 14.0

		# Диагональные лучи света из верхнего правого угла
		if draw_axes:
			draw_colored_polygon(
				PackedVector2Array([Vector2(sz.x * 0.58, 0), Vector2(sz.x * 0.72, 0), Vector2(sz.x * 0.34, sz.y), Vector2(sz.x * 0.22, sz.y)]),
				Color(0.92, 0.74, 0.34, 0.032)
			)
			draw_colored_polygon(
				PackedVector2Array([Vector2(sz.x * 0.80, 0), Vector2(sz.x * 0.90, 0), Vector2(sz.x * 0.62, sz.y), Vector2(sz.x * 0.54, sz.y)]),
				Color(0.46, 0.84, 1.0, 0.028)
			)
			# Тонкие золотые editorial-оси
			draw_line(Vector2(28, 22), Vector2(28, sz.y - 22), Color(0.92, 0.74, 0.34, 0.34), 1.4)
			draw_line(Vector2(44, 78), Vector2(sz.x - 44, 78), Color(1.0, 1.0, 1.0, 0.09), 1.0)
			draw_line(Vector2(44, sz.y - 68), Vector2(sz.x - 44, sz.y - 68), Color(1.0, 1.0, 1.0, 0.09), 1.0)

		# Дрейфующие звёздные частицы (интерактивный живой фон)
		if show_particles:
			for pt in _particles:
				var py := fposmod(float(pt["y"]) - _t * float(pt["sp"]), 1.0)
				var px := fposmod(float(pt["x"]) + sin(_t * 0.4 + float(pt["ph"])) * 0.012, 1.0)
				var pos := Vector2(px * sz.x, py * sz.y) + shift * 0.8
				var tw := 0.28 + 0.52 * (0.5 + 0.5 * sin(_t * 2.1 + float(pt["ph"])))
				var c := Color(0.98, 0.82, 0.42, tw) if bool(pt["gold"]) else Color(0.54, 0.86, 1.0, tw * 0.85)
				draw_circle(pos, float(pt["r"]), c)

		var c := Vector2(sz.x * center_ratio.x, sz.y * center_ratio.y) + shift
		var pulse := 0.85 + 0.15 * sin(_t * 1.4)
		# Мягкое радиальное свечение за астролябией
		draw_circle(c, base_radius * 0.92, Color(0.92, 0.74, 0.34, (0.045 if bright else 0.028) * pulse))
		draw_circle(c, base_radius * 0.52, Color(0.46, 0.84, 1.0, (0.040 if bright else 0.024) * pulse))

		var a := _t * rot_speed
		var alpha_g := 0.82 if bright else 0.20
		var alpha_b := 0.62 if bright else 0.14
		draw_arc(c, base_radius, 0.0, TAU, 96, Color(0.92, 0.74, 0.34, alpha_g * 0.30), 1.1)
		draw_arc(c, base_radius * 0.86, a, a + 2.35, 64, Color(0.92, 0.74, 0.34, alpha_g), 2.4 if bright else 1.4)
		draw_arc(c, base_radius * 0.70, -a * 1.25, -a * 1.25 + 2.1, 64, Color(0.46, 0.84, 1.0, alpha_b), 2.0 if bright else 1.2)
		if bright:
			draw_circle(c, 6.0, Color(0.92, 0.74, 0.34, 0.96))
			var p1 := c + Vector2(cos(a), sin(a)) * (base_radius * 0.86)
			var p2 := c + Vector2(cos(-a * 1.25), sin(-a * 1.25)) * (base_radius * 0.70)
			draw_circle(p1, 4.0, Color(1.0, 0.88, 0.52, 0.98))
			draw_circle(p2, 3.2, Color(0.46, 0.84, 1.0, 0.98))
