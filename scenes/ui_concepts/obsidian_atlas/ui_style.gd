extends RefCounted

## Общая дизайн-система гибридного концепта «Обсидиановый Атлас»
## Сочетает editorial-элементы «Обсидианового Затмения» и карточки отряда «Звёздного Атласа».

const BG_OBSIDIAN := Color(0.032, 0.036, 0.052, 1.0)
const PANEL_DARK := Color(0.062, 0.068, 0.095, 0.86)
const GOLD := Color(0.92, 0.74, 0.34, 1.0)
const GOLD_SOFT := Color(0.92, 0.74, 0.34, 0.40)
const ICE := Color(0.46, 0.84, 1.0, 1.0)
const CRIMSON := Color(0.94, 0.36, 0.42, 1.0)
const VIOLET := Color(0.74, 0.56, 1.0, 1.0)
const TEXT_LIGHT := Color(0.97, 0.95, 0.90, 1.0)
const TEXT_MUTED := Color(0.74, 0.76, 0.82, 0.92)


static func get_font(bold: bool = false) -> Font:
	var p := "res://assets/fonts/NotoSans-Bold.ttf" if bold else "res://assets/fonts/NotoSans-Regular.ttf"
	return load(p) as Font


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


static func rarity_color(rarity: int) -> Color:
	match rarity:
		6: return Color(0.98, 0.56, 0.32, 1.0)
		5: return GOLD
		4: return VIOLET
		3: return ICE
		_: return Color(0.65, 0.70, 0.76, 1.0)


static func get_char_splash_path(char_id: String) -> String:
	if char_id == "":
		return ""
	var p := CharacterRegistry.get_character_splash_path(char_id)
	if p != "" and ResourceLoader.exists(p):
		return p
	var direct := "res://assets/characters/%s.jpg" % char_id
	if ResourceLoader.exists(direct):
		return direct
	return ""


static func make_currency_pill(lbl_name: String, val: String, col: Color, fb: Font, fr: Font) -> PanelContainer:
	var pc := PanelContainer.new()
	pc.add_theme_stylebox_override("panel", make_panel_style(Color(0.075, 0.082, 0.11, 0.80), Color(col.r, col.g, col.b, 0.42), 18, 1, 13, 6))

	var hb := HBoxContainer.new()
	hb.add_theme_constant_override("separation", 7)
	pc.add_child(hb)

	var dot := ColorRect.new()
	dot.custom_minimum_size = Vector2(7, 7)
	dot.color = col
	dot.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	hb.add_child(dot)

	var n_l := Label.new()
	n_l.text = lbl_name
	n_l.add_theme_font_override("font", fr)
	n_l.add_theme_font_size_override("font_size", 11)
	n_l.add_theme_color_override("font_color", TEXT_MUTED)
	hb.add_child(n_l)

	var v_l := Label.new()
	v_l.text = val
	v_l.add_theme_font_override("font", fb)
	v_l.add_theme_font_size_override("font_size", 13)
	v_l.add_theme_color_override("font_color", TEXT_LIGHT)
	hb.add_child(v_l)
	return pc


static func make_ghost_button(text: String, font: Font, col: Color = TEXT_LIGHT, active: bool = false) -> Button:
	var b := Button.new()
	b.text = text
	b.add_theme_font_override("font", font)
	b.add_theme_font_size_override("font_size", 13)
	b.add_theme_color_override("font_color", Color(0.06, 0.05, 0.04) if active else col)
	b.add_theme_color_override("font_hover_color", Color(0.06, 0.05, 0.04) if active else col)
	b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND

	var sb_n := make_panel_style(
		col if active else Color(1.0, 1.0, 1.0, 0.04),
		Color(col.r, col.g, col.b, 0.92) if active else Color(1.0, 1.0, 1.0, 0.16),
		6, 1, 13, 7
	)
	var sb_h := make_panel_style(
		col if active else Color(col.r, col.g, col.b, 0.16),
		Color(col.r, col.g, col.b, 0.88),
		6, 1, 13, 7
	)
	b.add_theme_stylebox_override("normal", sb_n)
	b.add_theme_stylebox_override("hover", sb_h)
	b.add_theme_stylebox_override("pressed", sb_h)
	b.add_theme_stylebox_override("focus", sb_n)
	return b


static func make_primary_cta(title: String, sub: String, progress: float, fb: Font, fr: Font, width: float = 370.0, height: float = 96.0) -> Button:
	var b := Button.new()
	b.custom_minimum_size = Vector2(width, height)
	b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	var sb_n := StyleBoxFlat.new()
	sb_n.bg_color = Color(0.92, 0.74, 0.34, 0.96)
	sb_n.set_corner_radius_all(4)
	sb_n.skew = Vector2(0.08, 0.0)
	var sb_h := sb_n.duplicate() as StyleBoxFlat
	sb_h.bg_color = Color(1.0, 0.84, 0.45, 1.0)
	b.add_theme_stylebox_override("normal", sb_n)
	b.add_theme_stylebox_override("hover", sb_h)
	b.add_theme_stylebox_override("pressed", sb_h)
	b.add_theme_stylebox_override("focus", sb_n)

	var mc := MarginContainer.new()
	mc.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mc.add_theme_constant_override("margin_left", 24)
	mc.add_theme_constant_override("margin_right", 24)
	mc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(mc)

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 3)
	vb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vb.alignment = BoxContainer.ALIGNMENT_CENTER
	mc.add_child(vb)

	var tl := Label.new()
	tl.text = title
	tl.add_theme_font_override("font", fb)
	tl.add_theme_font_size_override("font_size", 24)
	tl.add_theme_color_override("font_color", Color(0.06, 0.05, 0.04))
	vb.add_child(tl)

	var sl := Label.new()
	sl.text = sub
	sl.add_theme_font_override("font", fr)
	sl.add_theme_font_size_override("font_size", 11)
	sl.add_theme_color_override("font_color", Color(0.18, 0.14, 0.06))
	vb.add_child(sl)

	if progress >= 0.0:
		var bar_bg := ColorRect.new()
		bar_bg.custom_minimum_size = Vector2(width - 80.0, 4)
		bar_bg.color = Color(0.06, 0.05, 0.04, 0.24)
		vb.add_child(bar_bg)
		var bar_fg := ColorRect.new()
		bar_fg.size = Vector2((width - 80.0) * clampf(progress, 0.04, 1.0), 4)
		bar_fg.color = Color(0.08, 0.06, 0.04, 0.90)
		bar_bg.add_child(bar_fg)

	return b


static func make_editorial_nav_row(item: Dictionary, fb: Font, fr: Font, width: float = 370.0, height: float = 54.0) -> Button:
	var b := Button.new()
	b.custom_minimum_size = Vector2(width, height)
	b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	var accent: Color = item.get("col", GOLD)

	var sb_n := StyleBoxFlat.new()
	sb_n.bg_color = Color(0.065, 0.072, 0.10, 0.68)
	sb_n.border_color = Color(1.0, 1.0, 1.0, 0.09)
	sb_n.border_width_left = 3
	sb_n.border_width_bottom = 1
	sb_n.skew = Vector2(0.06, 0.0)
	var sb_h := sb_n.duplicate() as StyleBoxFlat
	sb_h.bg_color = Color(accent.r * 0.22 + 0.06, accent.g * 0.20 + 0.06, accent.b * 0.20 + 0.08, 0.90)
	sb_h.border_color = accent
	b.add_theme_stylebox_override("normal", sb_n)
	b.add_theme_stylebox_override("hover", sb_h)
	b.add_theme_stylebox_override("pressed", sb_h)
	b.add_theme_stylebox_override("focus", sb_n)

	var mc := MarginContainer.new()
	mc.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mc.add_theme_constant_override("margin_left", 18)
	mc.add_theme_constant_override("margin_right", 16)
	mc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(mc)

	var hb := HBoxContainer.new()
	hb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	mc.add_child(hb)

	var vb := VBoxContainer.new()
	vb.alignment = BoxContainer.ALIGNMENT_CENTER
	vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vb.add_theme_constant_override("separation", 1)
	vb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hb.add_child(vb)

	var tl := Label.new()
	tl.text = String(item.get("title", ""))
	tl.add_theme_font_override("font", fb)
	tl.add_theme_font_size_override("font_size", 15)
	tl.add_theme_color_override("font_color", TEXT_LIGHT)
	vb.add_child(tl)

	var sl := Label.new()
	sl.text = String(item.get("sub", ""))
	sl.add_theme_font_override("font", fr)
	sl.add_theme_font_size_override("font_size", 10)
	sl.add_theme_color_override("font_color", TEXT_MUTED)
	vb.add_child(sl)

	var badge: String = String(item.get("badge", ""))
	if badge != "":
		var pill := PanelContainer.new()
		pill.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		pill.add_theme_stylebox_override("panel", make_panel_style(Color(accent.r, accent.g, accent.b, 0.22), accent, 4, 1, 7, 2))
		pill.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var bl := Label.new()
		bl.text = badge
		bl.add_theme_font_override("font", fb)
		bl.add_theme_font_size_override("font_size", 10)
		bl.add_theme_color_override("font_color", accent)
		pill.add_child(bl)
		hb.add_child(pill)

	return b


## Карточка персонажа из «Звёздного Атласа» БЕЗ бага перекрытия сплеш-арта:
## - Используем обычный Control + маску Panel(CLIP_CHILDREN_ONLY) со скруглением,
##   поэтому TextureRect рисуется НА ВСЮ КАРТОЧКУ в чистом цвете (без подмешивания bg_color!).
## - Если сплеш-арта нет: показываем тёмный фон с цветом элемента, крупным символом элемента и именем.
static func make_floating_hero_card(hero: Dictionary, idx: int, fb: Font, fr: Font, card_size: Vector2 = Vector2(236, 540)) -> Control:
	var root := Control.new()
	root.custom_minimum_size = card_size
	root.size = card_size
	root.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND

	var char_id := String(hero.get("id", ""))
	var elem: int = int(hero.get("element", 0))
	var elem_col: Color = CombatConstants.get_element_color(elem)
	var elem_sym: String = CombatConstants.get_element_symbol(elem)
	var splash_path := get_char_splash_path(char_id)
	var has_splash := splash_path != ""

	# Маска скруглений (CLIP_CHILDREN_ONLY — белый фон маски не виден, а содержимое идеально обрезано)
	var mask := Panel.new()
	mask.size = card_size
	mask.mouse_filter = Control.MOUSE_FILTER_IGNORE
	mask.clip_children = CanvasItem.CLIP_CHILDREN_ONLY
	var mask_sb := StyleBoxFlat.new()
	mask_sb.bg_color = Color(1, 1, 1, 1)
	mask_sb.set_corner_radius_all(14)
	mask.add_theme_stylebox_override("panel", mask_sb)
	root.add_child(mask)

	# Подложка под арт / фоллбек без арта
	var base_bg := ColorRect.new()
	base_bg.size = card_size
	base_bg.color = Color(0.055, 0.068, 0.11, 1.0) if has_splash else Color(elem_col.r * 0.14 + 0.04, elem_col.g * 0.14 + 0.04, elem_col.b * 0.16 + 0.06, 1.0)
	base_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	mask.add_child(base_bg)

	if has_splash:
		var tr := TextureRect.new()
		tr.texture = load(splash_path) as Texture2D
		tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		tr.size = card_size
		tr.modulate = Color(1, 1, 1, 1)
		tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
		mask.add_child(tr)
	else:
		# Фоллбек строго по просьбе пользователя: крупный значок элемента + имя
		var sym_lbl := Label.new()
		sym_lbl.text = elem_sym
		sym_lbl.position = Vector2(0, card_size.y * 0.24)
		sym_lbl.size = Vector2(card_size.x, 120)
		sym_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		sym_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		sym_lbl.add_theme_font_override("font", fb)
		sym_lbl.add_theme_font_size_override("font_size", 76)
		sym_lbl.add_theme_color_override("font_color", elem_col)
		sym_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		mask.add_child(sym_lbl)

		var no_art_name := Label.new()
		no_art_name.text = String(hero.get("name", char_id))
		no_art_name.position = Vector2(12, card_size.y * 0.50)
		no_art_name.size = Vector2(card_size.x - 24, 60)
		no_art_name.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		no_art_name.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		no_art_name.add_theme_font_override("font", fb)
		no_art_name.add_theme_font_size_override("font_size", 18)
		no_art_name.add_theme_color_override("font_color", TEXT_LIGHT)
		no_art_name.mouse_filter = Control.MOUSE_FILTER_IGNORE
		mask.add_child(no_art_name)

	# Лёгкое затемнение ТОЛЬКО снизу, чтобы сплеш-арт оставался чистым и ярким
	var grad := Gradient.new()
	grad.offsets = PackedFloat32Array([0.0, 0.62, 0.84, 1.0])
	grad.colors = PackedColorArray([
		Color(0.02, 0.025, 0.04, 0.0),
		Color(0.02, 0.025, 0.04, 0.0),
		Color(0.02, 0.025, 0.04, 0.62),
		Color(0.02, 0.025, 0.04, 0.94),
	])
	var gt := GradientTexture2D.new()
	gt.gradient = grad
	gt.fill_from = Vector2(0.5, 0.0)
	gt.fill_to = Vector2(0.5, 1.0)
	var shade := TextureRect.new()
	shade.texture = gt
	shade.size = card_size
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	mask.add_child(shade)

	# Верхняя цветная полоска элемента
	var top_bar := ColorRect.new()
	top_bar.size = Vector2(card_size.x, 3)
	top_bar.color = Color(elem_col.r, elem_col.g, elem_col.b, 0.95)
	top_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	mask.add_child(top_bar)

	# Рамка поверх (не перекрывает содержимое)
	var border := Panel.new()
	border.size = card_size
	border.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var sb_n := make_panel_style(Color(0, 0, 0, 0), Color(elem_col.r, elem_col.g, elem_col.b, 0.48), 14, 1, 0, 0)
	var sb_h := make_panel_style(Color(0, 0, 0, 0), elem_col, 14, 2, 0, 0)
	border.add_theme_stylebox_override("panel", sb_n)
	root.add_child(border)

	# Текстовые подписи поверх карточки
	var slot_badge := Label.new()
	slot_badge.text = "0%d  %s" % [idx + 1, elem_sym]
	slot_badge.position = Vector2(14, 12)
	slot_badge.add_theme_font_override("font", fb)
	slot_badge.add_theme_font_size_override("font_size", 13)
	slot_badge.add_theme_color_override("font_color", Color(1, 1, 1, 0.96))
	slot_badge.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.85))
	slot_badge.add_theme_constant_override("shadow_offset_x", 1)
	slot_badge.add_theme_constant_override("shadow_offset_y", 1)
	slot_badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(slot_badge)

	var bot_vb := VBoxContainer.new()
	bot_vb.position = Vector2(14, card_size.y - 86)
	bot_vb.size = Vector2(card_size.x - 28, 72)
	bot_vb.alignment = BoxContainer.ALIGNMENT_END
	bot_vb.add_theme_constant_override("separation", 2)
	bot_vb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(bot_vb)

	var elem_lbl := Label.new()
	elem_lbl.text = "%s • %s" % [CombatConstants.get_element_name(elem).to_upper(), String(hero.get("path_name", "")).to_upper()]
	elem_lbl.add_theme_font_override("font", fb)
	elem_lbl.add_theme_font_size_override("font_size", 10)
	elem_lbl.add_theme_color_override("font_color", elem_col)
	bot_vb.add_child(elem_lbl)

	var name_lbl := Label.new()
	name_lbl.text = String(hero.get("name", char_id))
	name_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	name_lbl.add_theme_font_override("font", fb)
	name_lbl.add_theme_font_size_override("font_size", 17)
	name_lbl.add_theme_color_override("font_color", TEXT_LIGHT)
	bot_vb.add_child(name_lbl)

	root.set_meta("border_panel", border)
	root.set_meta("sb_normal", sb_n)
	root.set_meta("sb_hover", sb_h)
	return root
