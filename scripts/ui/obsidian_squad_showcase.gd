extends Control

## Виджет 4 высоких карточек текущего активного отряда для главного хаба («Звёздный Атлас»).
## - Чистые сплеш-арты через Panel(CLIP_CHILDREN_ONLY) — никакого цветового перекрытия!
## - Карточки НЕ шатаются: при наведении плавно поднимаются вверх на 16px.
## - Если сплеш-арта нет — крупный значок элемента, цвет элемента и имя.

const ThemeOA = preload("res://scripts/ui/obsidian_atlas_theme.gd")

signal hero_clicked(char_id: String)

var _cards_root: Control = null
var _progress_lbl: Label = null


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_build_shell()
	refresh()


func _build_shell() -> void:
	var fb := ThemeOA.get_font(true)
	var fr := ThemeOA.get_font(false)

	var hdr_hb := HBoxContainer.new()
	hdr_hb.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	hdr_hb.offset_bottom = 36
	hdr_hb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(hdr_hb)

	var title_vb := VBoxContainer.new()
	title_vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title_vb.add_theme_constant_override("separation", 1)
	title_vb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hdr_hb.add_child(title_vb)

	var top_lbl := Label.new()
	top_lbl.text = "АКТИВНЫЙ ОТРЯД  •  04"
	top_lbl.add_theme_font_override("font", fb)
	top_lbl.add_theme_font_size_override("font_size", 12)
	top_lbl.add_theme_color_override("font_color", ThemeOA.GOLD)
	title_vb.add_child(top_lbl)

	_progress_lbl = Label.new()
	_progress_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_progress_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_progress_lbl.add_theme_font_override("font", fb)
	_progress_lbl.add_theme_font_size_override("font_size", 12)
	_progress_lbl.add_theme_color_override("font_color", ThemeOA.TEXT_LIGHT)
	hdr_hb.add_child(_progress_lbl)

	_cards_root = Control.new()
	_cards_root.position = Vector2(0, 50)
	_cards_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_cards_root.offset_top = 50
	_cards_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_cards_root)


func set_progress_text(txt: String) -> void:
	if _progress_lbl and is_instance_valid(_progress_lbl):
		_progress_lbl.text = txt


func refresh() -> void:
	if _cards_root == null or not is_instance_valid(_cards_root):
		return
	for ch in _cards_root.get_children():
		_cards_root.remove_child(ch)
		ch.queue_free()

	var fb := ThemeOA.get_font(true)
	var fr := ThemeOA.get_font(false)

	var avail_w := maxf(size.x, 860.0)
	var avail_h := maxf(size.y - 50.0, 440.0)
	var gap := 18.0
	var card_w := clampf((avail_w - gap * 3.0) / 4.0, 185.0, 248.0)
	var card_h := clampf(avail_h - 38.0, 380.0, 540.0)
	var total_w := card_w * 4.0 + gap * 3.0
	var start_x := maxf((avail_w - total_w) * 0.5, 0.0)

	for i in range(4):
		var char_id := ""
		if i < TeamConfig.team_members.size():
			var m = TeamConfig.team_members[i]
			if m is Dictionary:
				char_id = str(m.get("id", ""))
		var bx := start_x + float(i) * (card_w + gap)
		var by := float((i % 2) * 20)
		var card := _make_card(char_id, i, Vector2(card_w, card_h), fb, fr)
		card.position = Vector2(bx, by)
		_cards_root.add_child(card)

		if char_id != "":
			var border := card.get_meta("border_panel") as Panel
			var sb_n := card.get_meta("sb_normal") as StyleBoxFlat
			var sb_h := card.get_meta("sb_hover") as StyleBoxFlat
			var base_y := by
			card.mouse_entered.connect(func():
				if is_instance_valid(border):
					border.add_theme_stylebox_override("panel", sb_h)
				create_tween().tween_property(card, "position:y", base_y - 16.0, 0.18).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
			)
			card.mouse_exited.connect(func():
				if is_instance_valid(border):
					border.add_theme_stylebox_override("panel", sb_n)
				create_tween().tween_property(card, "position:y", base_y, 0.18).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
			)
			var cid_copy := char_id
			card.gui_input.connect(func(ev: InputEvent):
				if ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT:
					hero_clicked.emit(cid_copy)
			)


func _make_card(char_id: String, idx: int, card_size: Vector2, fb: Font, fr: Font) -> Control:
	var root := Control.new()
	root.custom_minimum_size = card_size
	root.size = card_size
	root.set_meta("obsidian_skip", true)

	if char_id == "":
		var empty_p := Panel.new()
		empty_p.size = card_size
		empty_p.mouse_filter = Control.MOUSE_FILTER_IGNORE
		empty_p.add_theme_stylebox_override("panel", ThemeOA.make_panel_style(Color(0.05, 0.058, 0.085, 0.50), Color(1, 1, 1, 0.12), 14, 1, 0, 0))
		root.add_child(empty_p)

		var num_lbl := Label.new()
		num_lbl.text = "0%d\nПУСТОЙ СЛОТ" % (idx + 1)
		num_lbl.position = Vector2(0, card_size.y * 0.42)
		num_lbl.size = Vector2(card_size.x, 60)
		num_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		num_lbl.add_theme_font_override("font", fr)
		num_lbl.add_theme_font_size_override("font_size", 12)
		num_lbl.add_theme_color_override("font_color", Color(0.55, 0.60, 0.70, 0.75))
		root.add_child(num_lbl)
		return root

	root.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	var cdata := CharacterRegistry.get_character(char_id)
	var elem: int = int(cdata.get("element", 0))
	var elem_col: Color = CombatConstants.get_element_color(elem)
	var elem_sym: String = CombatConstants.get_element_symbol(elem)
	var elem_name: String = CombatConstants.get_element_name(elem)
	var path_name: String = CharacterRegistry.get_path_name(int(cdata.get("path", 0))) if not cdata.is_empty() else ""
	var char_name: String = str(cdata.get("name", char_id))
	var saved_b := TeamConfig.get_saved_build(char_id)
	var eid: int = int(saved_b.get("eidolon", 0))

	var splash_path := CharacterRegistry.get_character_splash_path(char_id)
	var has_splash: bool = (splash_path != "" and ResourceLoader.exists(splash_path))

	var mask := Panel.new()
	mask.size = card_size
	mask.mouse_filter = Control.MOUSE_FILTER_IGNORE
	mask.clip_children = CanvasItem.CLIP_CHILDREN_ONLY
	var mask_sb := StyleBoxFlat.new()
	mask_sb.bg_color = Color(1, 1, 1, 1)
	mask_sb.set_corner_radius_all(14)
	mask.add_theme_stylebox_override("panel", mask_sb)
	root.add_child(mask)

	var base_bg := ColorRect.new()
	base_bg.size = card_size
	base_bg.color = Color(0.055, 0.068, 0.11, 1.0) if has_splash else Color(elem_col.r * 0.16 + 0.04, elem_col.g * 0.16 + 0.04, elem_col.b * 0.18 + 0.05, 1.0)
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
		var sym_lbl := Label.new()
		sym_lbl.text = elem_sym
		sym_lbl.position = Vector2(0, card_size.y * 0.24)
		sym_lbl.size = Vector2(card_size.x, 120)
		sym_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		sym_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		sym_lbl.add_theme_font_override("font", fb)
		sym_lbl.add_theme_font_size_override("font_size", 74)
		sym_lbl.add_theme_color_override("font_color", elem_col)
		sym_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		mask.add_child(sym_lbl)

		var mid_name := Label.new()
		mid_name.text = char_name
		mid_name.anchor_left = 0.0
		mid_name.anchor_right = 1.0
		mid_name.anchor_top = 0.48
		mid_name.anchor_bottom = 0.72
		mid_name.offset_left = 10.0
		mid_name.offset_right = -10.0
		mid_name.offset_top = 0.0
		mid_name.offset_bottom = 0.0
		mid_name.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		mid_name.vertical_alignment = VERTICAL_ALIGNMENT_TOP
		mid_name.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		mid_name.add_theme_font_override("font", fb)
		mid_name.add_theme_font_size_override("font_size", 15)
		mid_name.add_theme_color_override("font_color", ThemeOA.TEXT_LIGHT)
		mid_name.mouse_filter = Control.MOUSE_FILTER_IGNORE
		mask.add_child(mid_name)

	# Затемнение только в нижней части (сплеш-арт остаётся чистым и ярким)
	var grad := Gradient.new()
	grad.offsets = PackedFloat32Array([0.0, 0.62, 0.84, 1.0])
	grad.colors = PackedColorArray([
		Color(0.02, 0.025, 0.04, 0.0),
		Color(0.02, 0.025, 0.04, 0.0),
		Color(0.02, 0.025, 0.04, 0.64),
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

	var top_bar := ColorRect.new()
	top_bar.size = Vector2(card_size.x, 3)
	top_bar.color = Color(elem_col.r, elem_col.g, elem_col.b, 0.95)
	top_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	mask.add_child(top_bar)

	var border := Panel.new()
	border.size = card_size
	border.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var sb_n := ThemeOA.make_panel_style(Color(0, 0, 0, 0), Color(elem_col.r, elem_col.g, elem_col.b, 0.50), 14, 1, 0, 0)
	var sb_h := ThemeOA.make_panel_style(Color(0, 0, 0, 0), elem_col, 14, 2, 0, 0)
	border.add_theme_stylebox_override("panel", sb_n)
	root.add_child(border)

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

	var e_badge := Label.new()
	e_badge.text = "E%d" % eid
	e_badge.position = Vector2(card_size.x - 42, 12)
	e_badge.add_theme_font_override("font", fb)
	e_badge.add_theme_font_size_override("font_size", 12)
	e_badge.add_theme_color_override("font_color", ThemeOA.GOLD if eid > 0 else Color(0.85, 0.88, 0.95, 0.85))
	e_badge.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.85))
	e_badge.add_theme_constant_override("shadow_offset_x", 1)
	e_badge.add_theme_constant_override("shadow_offset_y", 1)
	e_badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(e_badge)

	var bot_vb := VBoxContainer.new()
	bot_vb.position = Vector2(14, card_size.y - 80)
	bot_vb.size = Vector2(card_size.x - 28, 66)
	bot_vb.alignment = BoxContainer.ALIGNMENT_END
	bot_vb.add_theme_constant_override("separation", 2)
	bot_vb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(bot_vb)

	var elem_lbl := Label.new()
	elem_lbl.text = "%s • %s" % [elem_name.to_upper(), path_name.to_upper()]
	elem_lbl.add_theme_font_override("font", fb)
	elem_lbl.add_theme_font_size_override("font_size", 10)
	elem_lbl.add_theme_color_override("font_color", elem_col)
	bot_vb.add_child(elem_lbl)

	var name_lbl := Label.new()
	name_lbl.text = char_name
	name_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	name_lbl.add_theme_font_override("font", fb)
	name_lbl.add_theme_font_size_override("font_size", 16)
	name_lbl.add_theme_color_override("font_color", ThemeOA.TEXT_LIGHT)
	bot_vb.add_child(name_lbl)

	root.set_meta("border_panel", border)
	root.set_meta("sb_normal", sb_n)
	root.set_meta("sb_hover", sb_h)
	return root
