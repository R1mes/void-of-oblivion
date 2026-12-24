class_name SkinShopUI
extends RefCounted

const SkinRegistry = preload("res://scripts/data/skin_registry.gd")

static func populate_glamour_shop(grid: GridContainer, on_changed: Callable) -> void:
	if grid == null:
		return
	for c in grid.get_children():
		grid.remove_child(c)
		c.queue_free()

	for skin in SkinRegistry.get_all_skins():
		var skin_id: String = String(skin.get("id", ""))
		var skin_name: String = String(skin.get("name", ""))
		var char_name: String = String(skin.get("character_name", ""))
		var desc: String = String(skin.get("description", ""))
		var price: int = int(skin.get("price", 120))
		var accent: Color = skin.get("accent_color", Color(0.95, 0.70, 0.90))
		var is_owned: bool = TeamConfig.is_skin_unlocked(skin_id)

		var card := PanelContainer.new()
		card.name = "glamour_skin_" + skin_id
		card.custom_minimum_size = Vector2(336, 430)
		card.clip_contents = true

		var sb := StyleBoxFlat.new()
		sb.bg_color = Color(0.10, 0.08, 0.16, 0.94)
		sb.border_color = Color(0.40, 0.92, 0.55, 0.95) if is_owned else accent
		sb.set_border_width_all(2)
		sb.set_corner_radius_all(14)
		sb.content_margin_left = 14
		sb.content_margin_right = 14
		sb.content_margin_top = 14
		sb.content_margin_bottom = 14
		card.add_theme_stylebox_override("panel", sb)

		var vbox := VBoxContainer.new()
		vbox.add_theme_constant_override("separation", 8)
		card.add_child(vbox)

		var img_frame := Panel.new()
		img_frame.custom_minimum_size = Vector2(304, 171)
		img_frame.clip_children = CanvasItem.CLIP_CHILDREN_AND_DRAW
		var img_sb := StyleBoxFlat.new()
		img_sb.bg_color = Color(0.05, 0.06, 0.10, 1.0)
		img_sb.set_corner_radius_all(10)
		img_frame.add_theme_stylebox_override("panel", img_sb)
		vbox.add_child(img_frame)

		var tex := SkinRegistry.load_skin_texture(skin_id)
		if tex != null:
			var rect := TextureRect.new()
			rect.texture = tex
			rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
			rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
			rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
			img_frame.add_child(rect)

		var captured_skin: Dictionary = skin
		var preview_click_btn := Button.new()
		preview_click_btn.flat = true
		preview_click_btn.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		preview_click_btn.tooltip_text = "Нажмите, чтобы открыть полный арт и описание"
		preview_click_btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		preview_click_btn.pressed.connect(func():
			show_skin_details_modal(grid.get_tree().root, captured_skin, on_changed)
		)
		img_frame.add_child(preview_click_btn)

		var title_lbl := Label.new()
		title_lbl.text = "✨ " + skin_name
		title_lbl.add_theme_font_size_override("font_size", 16)
		title_lbl.add_theme_color_override("font_color", accent)
		title_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		title_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		vbox.add_child(title_lbl)

		var char_lbl := Label.new()
		char_lbl.text = "Персонаж: %s" % char_name
		char_lbl.add_theme_font_size_override("font_size", 12)
		char_lbl.add_theme_color_override("font_color", Color(0.82, 0.86, 0.95))
		char_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		char_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		vbox.add_child(char_lbl)

		var desc_lbl := Label.new()
		desc_lbl.text = desc
		desc_lbl.add_theme_font_size_override("font_size", 11)
		desc_lbl.add_theme_color_override("font_color", Color(0.68, 0.72, 0.82))
		desc_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		desc_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		desc_lbl.size_flags_vertical = Control.SIZE_EXPAND_FILL
		vbox.add_child(desc_lbl)

		var price_lbl := Label.new()
		price_lbl.text = "🧶 %d Нитей мнемы" % price
		price_lbl.add_theme_font_size_override("font_size", 14)
		price_lbl.add_theme_color_override("font_color", Color(0.40, 0.90, 0.95))
		price_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		vbox.add_child(price_lbl)

		var details_btn := Button.new()
		details_btn.text = "🔍 Подробнее"
		details_btn.custom_minimum_size = Vector2(0, 34)
		details_btn.add_theme_font_size_override("font_size", 13)
		details_btn.pressed.connect(func():
			show_skin_details_modal(grid.get_tree().root, captured_skin, on_changed)
		)
		vbox.add_child(details_btn)

		var buy_btn := Button.new()
		buy_btn.custom_minimum_size = Vector2(0, 38)
		buy_btn.add_theme_font_size_override("font_size", 14)
		if is_owned:
			buy_btn.text = "✅ Куплено"
			buy_btn.disabled = true
		else:
			var can_afford: bool = TeamConfig.mnema_threads >= price
			buy_btn.text = "🛍 Купить за %d 🧶" % price
			buy_btn.disabled = not can_afford
			buy_btn.pressed.connect(func():
				if TeamConfig.mnema_threads >= price and not TeamConfig.is_skin_unlocked(skin_id):
					TeamConfig.mnema_threads -= price
					TeamConfig.unlock_skin(skin_id)
					TeamConfig.save_game()
					show_skin_unlock_animation(grid.get_tree().root, captured_skin)
					if on_changed.is_valid():
						on_changed.call()
			)
		vbox.add_child(buy_btn)
		grid.add_child(card)

static func show_skin_details_modal(parent: Node, skin: Dictionary, on_changed: Callable = Callable()) -> void:
	if parent == null or skin.is_empty():
		return

	var skin_id: String = String(skin.get("id", ""))
	var skin_name: String = String(skin.get("name", ""))
	var char_name: String = String(skin.get("character_name", ""))
	var lore_text: String = String(skin.get("lore", skin.get("description", "")))
	var price: int = int(skin.get("price", 120))
	var accent: Color = skin.get("accent_color", Color(0.95, 0.70, 0.90))
	var is_owned: bool = TeamConfig.is_skin_unlocked(skin_id)

	var canvas := CanvasLayer.new()
	canvas.layer = 150
	parent.add_child(canvas)

	var overlay := ColorRect.new()
	overlay.color = Color(0.02, 0.02, 0.05, 0.88)
	overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	canvas.add_child(overlay)

	var bg_close_btn := Button.new()
	bg_close_btn.flat = true
	bg_close_btn.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg_close_btn.pressed.connect(func(): canvas.queue_free())
	overlay.add_child(bg_close_btn)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	overlay.add_child(center)

	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(1560, 720)
	panel.mouse_filter = Control.MOUSE_FILTER_STOP
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.08, 0.08, 0.14, 0.98)
	sb.border_color = accent
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(16)
	sb.set_content_margin_all(18)
	panel.add_theme_stylebox_override("panel", sb)
	center.add_child(panel)

	var root_hbox := HBoxContainer.new()
	root_hbox.add_theme_constant_override("separation", 18)
	panel.add_child(root_hbox)

	# Левая часть: максимально широкий и крупный сплеш-арт строго 16:9 (1216x684) на всю высоту окна без чёрных полос
	var art_frame := Panel.new()
	art_frame.custom_minimum_size = Vector2(1216, 684)
	art_frame.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	art_frame.size_flags_vertical = Control.SIZE_EXPAND_FILL
	art_frame.clip_children = CanvasItem.CLIP_CHILDREN_AND_DRAW
	var art_sb := StyleBoxFlat.new()
	art_sb.bg_color = Color(0.07, 0.07, 0.12, 1.0)
	art_sb.border_color = Color(accent.r, accent.g, accent.b, 0.65)
	art_sb.set_border_width_all(2)
	art_sb.set_corner_radius_all(14)
	art_frame.add_theme_stylebox_override("panel", art_sb)
	root_hbox.add_child(art_frame)

	var tex := SkinRegistry.load_skin_texture(skin_id)
	if tex != null:
		var art_rect := TextureRect.new()
		art_rect.texture = tex
		art_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		art_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		art_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		art_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
		art_frame.add_child(art_rect)

		var open_fullscreen_fn := func():
			show_skin_fullscreen_splash(canvas, tex, skin_name, accent)

		var art_zoom_area := Button.new()
		art_zoom_area.flat = true
		art_zoom_area.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		art_zoom_area.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		art_zoom_area.tooltip_text = "Нажмите, чтобы развернуть сплеш-арт на весь экран"
		art_zoom_area.pressed.connect(open_fullscreen_fn)
		art_frame.add_child(art_zoom_area)

		var zoom_pill := Button.new()
		zoom_pill.text = "🖼 На весь экран"
		zoom_pill.custom_minimum_size = Vector2(154, 34)
		zoom_pill.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
		zoom_pill.offset_left = -168
		zoom_pill.offset_right = -14
		zoom_pill.offset_top = -48
		zoom_pill.offset_bottom = -14
		zoom_pill.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		zoom_pill.add_theme_font_size_override("font_size", 13)
		var zp_sb := StyleBoxFlat.new()
		zp_sb.bg_color = Color(0.05, 0.06, 0.11, 0.84)
		zp_sb.border_color = accent
		zp_sb.set_border_width_all(1)
		zp_sb.set_corner_radius_all(8)
		zoom_pill.add_theme_stylebox_override("normal", zp_sb)
		zoom_pill.add_theme_color_override("font_color", Color(0.96, 0.96, 1.0))
		zoom_pill.pressed.connect(open_fullscreen_fn)
		art_frame.add_child(zoom_pill)

	# Правая часть: компактная инфо-колонка строго той же высоты (684), чтобы сплеш-арт занимал максимум ширины
	var info_vbox := VBoxContainer.new()
	info_vbox.custom_minimum_size = Vector2(290, 684)
	info_vbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
	info_vbox.add_theme_constant_override("separation", 10)
	root_hbox.add_child(info_vbox)

	var badge := Label.new()
	badge.text = "✨ ЭКСКЛЮЗИВНЫЙ ОБЛИК" if skin_id == "marina_sg_carefree" else "✨ ВСЕЛЕНСКИЙ ГЛАМУР"
	badge.add_theme_font_size_override("font_size", 12)
	badge.add_theme_color_override("font_color", Color(0.95, 0.72, 0.92))
	info_vbox.add_child(badge)

	var title_lbl := Label.new()
	title_lbl.text = skin_name
	title_lbl.add_theme_font_size_override("font_size", 22)
	title_lbl.add_theme_color_override("font_color", accent)
	title_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	info_vbox.add_child(title_lbl)

	var char_lbl := Label.new()
	char_lbl.text = "Облик для: %s" % char_name
	char_lbl.add_theme_font_size_override("font_size", 14)
	char_lbl.add_theme_color_override("font_color", Color(0.84, 0.88, 0.96))
	char_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	info_vbox.add_child(char_lbl)

	var sep := HSeparator.new()
	info_vbox.add_child(sep)

	var lore_scroll := ScrollContainer.new()
	lore_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	info_vbox.add_child(lore_scroll)

	var lore_lbl := Label.new()
	lore_lbl.text = lore_text
	lore_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lore_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	lore_lbl.add_theme_font_size_override("font_size", 14)
	lore_lbl.add_theme_color_override("font_color", Color(0.90, 0.92, 0.97))
	lore_scroll.add_child(lore_lbl)

	var price_lbl := Label.new()
	price_lbl.text = "Цена: 🧶 %d Нитей мнемы  (У вас: %d 🧶)" % [price, TeamConfig.mnema_threads]
	price_lbl.add_theme_font_size_override("font_size", 14)
	price_lbl.add_theme_color_override("font_color", Color(0.42, 0.92, 0.96))
	price_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	info_vbox.add_child(price_lbl)

	var btn_buy := Button.new()
	btn_buy.custom_minimum_size = Vector2(0, 42)
	btn_buy.add_theme_font_size_override("font_size", 15)
	if is_owned:
		btn_buy.text = "✅ Облик уже куплен"
		btn_buy.disabled = true
	else:
		btn_buy.text = "🛍 Купить за %d 🧶" % price
		btn_buy.disabled = (TeamConfig.mnema_threads < price)
		btn_buy.pressed.connect(func():
			if TeamConfig.mnema_threads >= price and not TeamConfig.is_skin_unlocked(skin_id):
				TeamConfig.mnema_threads -= price
				TeamConfig.unlock_skin(skin_id)
				TeamConfig.save_game()
				var root_node := canvas.get_tree().root
				canvas.queue_free()
				show_skin_unlock_animation(root_node, skin)
				if on_changed.is_valid():
					on_changed.call()
		)
	info_vbox.add_child(btn_buy)

	var btn_close := Button.new()
	btn_close.text = "✖ Закрыть"
	btn_close.custom_minimum_size = Vector2(0, 38)
	btn_close.add_theme_font_size_override("font_size", 14)
	btn_close.pressed.connect(func(): canvas.queue_free())
	info_vbox.add_child(btn_close)

static func show_skin_fullscreen_splash(parent: Node, tex: Texture2D, skin_name: String, accent: Color) -> void:
	if parent == null or tex == null:
		return
	var full_overlay := ColorRect.new()
	full_overlay.color = Color(0.02, 0.02, 0.04, 0.98)
	full_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	full_overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	parent.add_child(full_overlay)

	var full_art := TextureRect.new()
	full_art.texture = tex
	full_art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	full_art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	full_art.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	full_art.mouse_filter = Control.MOUSE_FILTER_IGNORE
	full_overlay.add_child(full_art)

	var click_anywhere_close := Button.new()
	click_anywhere_close.flat = true
	click_anywhere_close.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	click_anywhere_close.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	click_anywhere_close.pressed.connect(func(): full_overlay.queue_free())
	full_overlay.add_child(click_anywhere_close)

	var caption_pill := PanelContainer.new()
	caption_pill.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	caption_pill.offset_left = 24
	caption_pill.offset_right = 520
	caption_pill.offset_top = -64
	caption_pill.offset_bottom = -20
	caption_pill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var cap_sb := StyleBoxFlat.new()
	cap_sb.bg_color = Color(0.04, 0.05, 0.09, 0.80)
	cap_sb.border_color = Color(accent.r, accent.g, accent.b, 0.75)
	cap_sb.set_border_width_all(1)
	cap_sb.set_corner_radius_all(10)
	cap_sb.set_content_margin_all(10)
	caption_pill.add_theme_stylebox_override("panel", cap_sb)
	full_overlay.add_child(caption_pill)

	var cap_lbl := Label.new()
	cap_lbl.text = "✨ %s  •  Нажмите в любое место, чтобы свернуть" % skin_name
	cap_lbl.add_theme_font_size_override("font_size", 14)
	cap_lbl.add_theme_color_override("font_color", Color(0.96, 0.96, 1.0))
	caption_pill.add_child(cap_lbl)

	var exit_btn := Button.new()
	exit_btn.text = "✖ Свернуть"
	exit_btn.custom_minimum_size = Vector2(130, 40)
	exit_btn.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	exit_btn.offset_left = -154
	exit_btn.offset_right = -24
	exit_btn.offset_top = 20
	exit_btn.offset_bottom = 60
	exit_btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	exit_btn.add_theme_font_size_override("font_size", 14)
	var ex_sb := StyleBoxFlat.new()
	ex_sb.bg_color = Color(0.06, 0.07, 0.12, 0.88)
	ex_sb.border_color = accent
	ex_sb.set_border_width_all(2)
	ex_sb.set_corner_radius_all(10)
	exit_btn.add_theme_stylebox_override("normal", ex_sb)
	exit_btn.add_theme_color_override("font_color", Color(1.0, 0.95, 0.98))
	exit_btn.pressed.connect(func(): full_overlay.queue_free())
	full_overlay.add_child(exit_btn)

class _SkinSparkleStar extends Control:
	var fill_color: Color
	var outer_r: float = 42.0
	var inner_r: float = 9.0

	func _init(star_color: Color = Color(1.0, 0.85, 0.2), size_scale: float = 1.0) -> void:
		fill_color = star_color
		outer_r *= size_scale
		inner_r *= size_scale
		custom_minimum_size = Vector2(outer_r * 2.5, outer_r * 2.5)
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _draw() -> void:
		_draw_diamond_star(Vector2.ZERO, outer_r, inner_r, fill_color)
		_draw_diamond_star(Vector2(outer_r * 0.55, -outer_r * 0.55), outer_r * 0.42, inner_r * 0.42, fill_color)

	func _draw_diamond_star(center: Vector2, out_r: float, in_r: float, col: Color) -> void:
		var pts := PackedVector2Array()
		for i in 8:
			var angle := float(i) * (TAU / 8.0) - (PI / 2.0)
			var r := out_r if (i % 2 == 0) else in_r
			pts.append(center + Vector2(cos(angle), sin(angle)) * r)
		draw_colored_polygon(pts, col)

static func show_skin_unlock_animation(parent: Node, skin: Dictionary) -> void:
	if parent == null or skin.is_empty():
		return
	var skin_id: String = String(skin.get("id", ""))
	var skin_name: String = String(skin.get("name", ""))
	var char_name: String = String(skin.get("character_name", ""))
	var rarity_color := Color(1.0, 0.85, 0.2)

	var canvas := CanvasLayer.new()
	canvas.layer = 150
	parent.add_child(canvas)

	var overlay := ColorRect.new()
	overlay.color = Color(0, 0, 0, 0.0)
	overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	canvas.add_child(overlay)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay.add_child(center)

	var card_panel := PanelContainer.new()
	card_panel.custom_minimum_size = Vector2(960, 660)
	card_panel.pivot_offset = Vector2(480, 330)
	card_panel.clip_contents = true
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.06, 0.08, 0.12, 0.98)
	sb.border_color = rarity_color
	sb.set_border_width_all(3)
	sb.set_corner_radius_all(16)
	sb.set_content_margin_all(14)
	card_panel.add_theme_stylebox_override("panel", sb)
	center.add_child(card_panel)

	var tex := SkinRegistry.load_skin_texture(skin_id)
	if tex != null:
		var bg_splash := TextureRect.new()
		bg_splash.texture = tex
		bg_splash.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		bg_splash.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		bg_splash.mouse_filter = Control.MOUSE_FILTER_IGNORE
		bg_splash.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		bg_splash.modulate = Color(0.20, 0.20, 0.25, 0.25)
		card_panel.add_child(bg_splash)

	var vbox := VBoxContainer.new()
	vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	vbox.add_theme_constant_override("separation", 6)
	card_panel.add_child(vbox)

	var status_lbl := Label.new()
	status_lbl.text = "✨ Открыт новый скин: %s" % skin_name
	status_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	status_lbl.add_theme_font_size_override("font_size", 24)
	status_lbl.add_theme_color_override("font_color", rarity_color)
	vbox.add_child(status_lbl)

	var stars_lbl := Label.new()
	stars_lbl.text = "★ ★ ★ ★ ★"
	stars_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	stars_lbl.add_theme_font_size_override("font_size", 22)
	stars_lbl.add_theme_color_override("font_color", rarity_color)
	vbox.add_child(stars_lbl)

	if tex != null:
		var frame_container := CenterContainer.new()
		frame_container.custom_minimum_size = Vector2(0, 495)
		vbox.add_child(frame_container)

		var frame := PanelContainer.new()
		frame.custom_minimum_size = Vector2(880, 495)
		frame.clip_contents = true
		var frame_sb := StyleBoxFlat.new()
		frame_sb.bg_color = Color(0.04, 0.05, 0.08, 0.90)
		frame_sb.border_color = rarity_color
		frame_sb.set_border_width_all(2)
		frame_sb.set_corner_radius_all(12)
		frame.add_theme_stylebox_override("panel", frame_sb)
		frame_container.add_child(frame)

		var portrait_rect := TextureRect.new()
		portrait_rect.texture = tex
		portrait_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		portrait_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		portrait_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
		portrait_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		frame.add_child(portrait_rect)

	var sub_lbl := Label.new()
	sub_lbl.text = "Персонаж: %s  •  Надевается во вкладке «Скины»" % char_name
	sub_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sub_lbl.add_theme_font_size_override("font_size", 15)
	sub_lbl.add_theme_color_override("font_color", Color(0.82, 0.88, 0.96))
	vbox.add_child(sub_lbl)

	var btn_cont := Button.new()
	btn_cont.text = "Продолжить"
	btn_cont.custom_minimum_size = Vector2(220, 48)
	btn_cont.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	btn_cont.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	btn_cont.add_theme_font_size_override("font_size", 18)
	var btn_sb := StyleBoxFlat.new()
	btn_sb.bg_color = rarity_color
	btn_sb.set_corner_radius_all(10)
	btn_cont.add_theme_stylebox_override("normal", btn_sb)
	btn_cont.add_theme_color_override("font_color", Color.BLACK)
	btn_cont.pressed.connect(func(): canvas.queue_free())
	vbox.add_child(btn_cont)

	# Белая вспышка + салют из 28 разлетающихся золотых звёздочек из центра экрана (как при 5★ персонаже)
	var card_flash := ColorRect.new()
	card_flash.color = Color(1.0, 1.0, 1.0, 1.0)
	card_flash.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	card_flash.mouse_filter = Control.MOUSE_FILTER_IGNORE
	overlay.add_child(card_flash)

	var f_tween := overlay.create_tween()
	f_tween.tween_property(card_flash, "color:a", 0.0, 0.6)
	f_tween.chain().tween_callback(card_flash.queue_free)

	var vp_size := overlay.get_viewport_rect().size
	if vp_size.x <= 10.0:
		vp_size = Vector2(1600, 900)
	var screen_center := vp_size * 0.5
	var gold_shades := [
		Color(1.0, 0.84, 0.0, 0.95),
		Color(1.0, 0.92, 0.25, 1.0),
		Color(0.98, 0.72, 0.05, 0.9)
	]

	for i in 28:
		var gold_col: Color = gold_shades[i % gold_shades.size()]
		var card_sparkle := _SkinSparkleStar.new(gold_col, randf_range(0.35, 0.7))
		card_sparkle.position = screen_center
		overlay.add_child(card_sparkle)
		overlay.move_child(card_sparkle, card_flash.get_index())

		var random_angle := randf_range(0.0, TAU)
		var random_dist := randf_range(180.0, 500.0)
		var dir := Vector2.RIGHT.rotated(random_angle) * random_dist

		var sp_tween := overlay.create_tween().set_parallel(true)
		sp_tween.tween_property(card_sparkle, "position", screen_center + dir, 0.95)\
			.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		sp_tween.tween_property(card_sparkle, "modulate:a", 0.0, 0.95)
		sp_tween.tween_property(card_sparkle, "scale", Vector2(1.6, 1.6), 0.95)
		sp_tween.tween_property(card_sparkle, "rotation_degrees", randf_range(-270.0, 270.0), 0.95)
		sp_tween.chain().tween_callback(card_sparkle.queue_free)

	# Плавное появление затемнения и вылет карточки из центра (как при выпадении 5★)
	card_panel.scale = Vector2(0.2, 0.2)
	card_panel.modulate.a = 0.0
	var tw := overlay.create_tween().set_parallel(true)
	tw.tween_property(overlay, "color:a", 0.88, 0.28)
	tw.tween_property(card_panel, "scale", Vector2.ONE, 0.42).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(card_panel, "modulate:a", 1.0, 0.25)

static func populate_character_skins_tab(container: VBoxContainer, char_id: String, on_skin_changed: Callable) -> void:
	if container == null:
		return
	for c in container.get_children():
		container.remove_child(c)
		c.queue_free()

	var norm_id := SkinRegistry.normalize_character_id(char_id)
	var char_data := CharacterRegistry.get_character(norm_id)
	var base_name: String = String(char_data.get("name", norm_id))
	var skins := SkinRegistry.get_skins_for_character(norm_id)
	var equipped_id: String = TeamConfig.get_equipped_skin(norm_id)

	var header := Label.new()
	header.text = "👗 Облики персонажа — %s" % base_name
	header.add_theme_font_size_override("font_size", 18)
	header.add_theme_color_override("font_color", Color(0.98, 0.85, 0.45))
	container.add_child(header)

	var sub := Label.new()
	if skins.is_empty():
		sub.text = "Для этого персонажа пока нет дополнительных скинов. Загляните в магазин «Вселенский гламур»!"
	else:
		sub.text = "Выберите облик персонажа. Активный скин изменяет сплеш-арт, а также имя персонажа в настройке отряда и в бою."
	sub.add_theme_font_size_override("font_size", 13)
	sub.add_theme_color_override("font_color", Color(0.75, 0.80, 0.90))
	sub.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	container.add_child(sub)

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	container.add_child(scroll)

	var hbox := HBoxContainer.new()
	hbox.add_theme_constant_override("separation", 18)
	scroll.add_child(hbox)

	# Карточка 1: Стандартный облик
	var default_is_equipped: bool = equipped_id.is_empty()
	var base_tex: Texture2D = CharacterRegistry.get_base_character_splash(norm_id)
	hbox.add_child(_create_skin_option_card(
		base_tex,
		"Стандартный облик",
		base_name,
		true,
		default_is_equipped,
		Color(0.55, 0.72, 0.95),
		func():
			TeamConfig.set_equipped_skin(norm_id, "")
			TeamConfig.save_game()
			if on_skin_changed.is_valid():
				on_skin_changed.call()
	))

	# Карточки доступных скинов персонажа
	for skin in skins:
		var skin_id: String = String(skin.get("id", ""))
		var skin_name: String = String(skin.get("name", ""))
		var accent: Color = skin.get("accent_color", Color(0.95, 0.65, 0.85))
		var is_owned: bool = TeamConfig.is_skin_unlocked(skin_id)
		var is_eq: bool = (equipped_id == skin_id)
		var skin_tex: Texture2D = SkinRegistry.load_skin_texture(skin_id)
		var captured_skin: Dictionary = skin
		hbox.add_child(_create_skin_option_card(
			skin_tex,
			skin_name,
			"Вселенский гламур",
			is_owned,
			is_eq,
			accent,
			func():
				if TeamConfig.is_skin_unlocked(skin_id):
					TeamConfig.set_equipped_skin(norm_id, skin_id)
					TeamConfig.save_game()
					if on_skin_changed.is_valid():
						on_skin_changed.call(),
			func():
				show_skin_details_modal(container.get_tree().root, captured_skin, on_skin_changed)
		))

static func _create_skin_option_card(
	tex: Texture2D,
	title: String,
	subtitle: String,
	is_owned: bool,
	is_equipped: bool,
	accent: Color,
	on_select: Callable,
	on_details: Callable = Callable()
) -> PanelContainer:
	var card := PanelContainer.new()
	card.custom_minimum_size = Vector2(235, 345)
	card.clip_contents = true

	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.11, 0.13, 0.20, 0.94) if is_equipped else Color(0.08, 0.09, 0.14, 0.90)
	sb.border_color = Color(1.0, 0.86, 0.30, 1.0) if is_equipped else (accent if is_owned else Color(0.32, 0.34, 0.42, 0.75))
	sb.set_border_width_all(3 if is_equipped else 2)
	sb.set_corner_radius_all(12)
	sb.content_margin_left = 12
	sb.content_margin_right = 12
	sb.content_margin_top = 12
	sb.content_margin_bottom = 12
	card.add_theme_stylebox_override("panel", sb)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 8)
	card.add_child(vbox)

	var img_box := PanelContainer.new()
	img_box.custom_minimum_size = Vector2(205, 175)
	img_box.clip_contents = true
	var isb := StyleBoxFlat.new()
	isb.bg_color = Color(0.05, 0.06, 0.09, 1.0)
	isb.set_corner_radius_all(8)
	img_box.add_theme_stylebox_override("panel", isb)
	vbox.add_child(img_box)

	if tex != null:
		var rect := TextureRect.new()
		rect.texture = tex
		rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		if not is_owned:
			rect.modulate = Color(0.55, 0.55, 0.62, 0.85)
		img_box.add_child(rect)
	else:
		var ph := Label.new()
		ph.text = "Нет арта"
		ph.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		ph.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		ph.add_theme_color_override("font_color", Color(0.5, 0.55, 0.65))
		img_box.add_child(ph)

	var name_lbl := Label.new()
	name_lbl.text = title
	name_lbl.add_theme_font_size_override("font_size", 14)
	name_lbl.add_theme_color_override("font_color", Color(1.0, 0.90, 0.45) if is_equipped else Color(0.95, 0.95, 0.98))
	name_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	name_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	vbox.add_child(name_lbl)

	var sub_lbl := Label.new()
	sub_lbl.text = subtitle
	sub_lbl.add_theme_font_size_override("font_size", 11)
	sub_lbl.add_theme_color_override("font_color", Color(0.68, 0.74, 0.84))
	sub_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sub_lbl.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vbox.add_child(sub_lbl)

	if on_details.is_valid():
		var det_btn := Button.new()
		det_btn.text = "🔍 Подробнее"
		det_btn.custom_minimum_size = Vector2(0, 30)
		det_btn.add_theme_font_size_override("font_size", 12)
		det_btn.pressed.connect(on_details)
		vbox.add_child(det_btn)

	var btn := Button.new()
	btn.custom_minimum_size = Vector2(0, 36)
	btn.add_theme_font_size_override("font_size", 13)
	if is_equipped:
		btn.text = "✨ Надето"
		btn.disabled = true
	elif is_owned:
		btn.text = "👗 Выбрать скин"
		btn.pressed.connect(on_select)
	else:
		btn.text = "🔒 Купить в «Вселенский гламур»"
		btn.disabled = true
	vbox.add_child(btn)

	return card
