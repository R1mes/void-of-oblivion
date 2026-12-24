extends Control

## Экран БАННЕРОВ в стиле «Обсидиановый Атлас» — СТРОГО по механике игры:
## - НЕТ стандартного баннера.
## - 2 вкладки: «ПЕРСОНАЖИ» (4 текущих ивентовых героя) и «СВЕТОВЫЕ КОНУСЫ» (их сигнатурные конусы).
## - Данные берутся напрямую из BannerRotationManager.get_current_rotation().
## - Цена круток: ×1 = 1 Блеск Свечения, ×10 = 10 Блеска Свечения.

const UIStyle = preload("res://scenes/ui_concepts/obsidian_atlas/ui_style.gd")

signal toast_requested(msg: String)

var _current_tab: String = "characters" # "characters" | "weapons"
var _selected_idx: int = 0
var _char_banners: Array[Dictionary] = []
var _weapon_banners: Array[Dictionary] = []

var _tab_chars_btn: Button = null
var _tab_weapons_btn: Button = null
var _list_vb: VBoxContainer = null
var _art_container: Panel = null
var _art_rect: TextureRect = null
var _art_fallback: VBoxContainer = null
var _art_fb_sym: Label = null
var _art_fb_name: Label = null
var _tag_lbl: Label = null
var _title_lbl: Label = null
var _sub_lbl: Label = null
var _desc_lbl: Label = null
var _timer_lbl: Label = null
var _pity_lbl: Label = null
var _pity_fill: ColorRect = null
var _guar_lbl: Label = null
var _accent_bar: ColorRect = null
var _result_overlay: PanelContainer = null
var _result_grid: GridContainer = null
var _result_title: Label = null


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_load_rotation_banners()
	_build()
	_rebuild_list()
	_select_banner(0, false)


func _load_rotation_banners() -> void:
	var rot := BannerRotationManager.get_current_rotation()
	_char_banners.clear()
	_weapon_banners.clear()
	var all_b: Array = rot.get("all_banners", [])
	for b in all_b:
		if b is Dictionary:
			if String(b.get("type", "")) == "weapon":
				_weapon_banners.append(b)
			else:
				_char_banners.append(b)


func _active_list() -> Array[Dictionary]:
	return _char_banners if _current_tab == "characters" else _weapon_banners


func _build() -> void:
	var fb := UIStyle.get_font(true)
	var fr := UIStyle.get_font(false)

	# Правая витрина баннера (чистый арт без цветового перекрытия)
	var art_bg := Panel.new()
	art_bg.position = Vector2(416, 108)
	art_bg.size = Vector2(1134, 744)
	art_bg.clip_children = CanvasItem.CLIP_CHILDREN_ONLY
	var am := StyleBoxFlat.new()
	am.bg_color = Color(1, 1, 1, 1)
	am.set_corner_radius_all(14)
	art_bg.add_theme_stylebox_override("panel", am)
	add_child(art_bg)
	_art_container = art_bg

	var base := ColorRect.new()
	base.size = art_bg.size
	base.color = Color(0.048, 0.056, 0.082, 1.0)
	art_bg.add_child(base)

	_art_rect = TextureRect.new()
	_art_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_art_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	_art_rect.size = art_bg.size
	art_bg.add_child(_art_rect)

	_art_fallback = VBoxContainer.new()
	_art_fallback.position = Vector2(480, 180)
	_art_fallback.size = Vector2(540, 320)
	_art_fallback.alignment = BoxContainer.ALIGNMENT_CENTER
	_art_fallback.visible = false
	art_bg.add_child(_art_fallback)
	_art_fb_sym = Label.new()
	_art_fb_sym.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_art_fb_sym.add_theme_font_override("font", fb)
	_art_fb_sym.add_theme_font_size_override("font_size", 110)
	_art_fallback.add_child(_art_fb_sym)
	_art_fb_name = Label.new()
	_art_fb_name.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_art_fb_name.add_theme_font_override("font", fb)
	_art_fb_name.add_theme_font_size_override("font_size", 32)
	_art_fb_name.add_theme_color_override("font_color", UIStyle.TEXT_LIGHT)
	_art_fallback.add_child(_art_fb_name)

	# Градиент только слева и снизу (правая часть с артом яркая и чёткая)
	var grad := Gradient.new()
	grad.offsets = PackedFloat32Array([0.0, 0.36, 0.62, 1.0])
	grad.colors = PackedColorArray([
		Color(0.030, 0.034, 0.050, 0.94),
		Color(0.030, 0.034, 0.050, 0.60),
		Color(0.030, 0.034, 0.050, 0.06),
		Color(0.030, 0.034, 0.050, 0.25),
	])
	var gt := GradientTexture2D.new()
	gt.gradient = grad
	gt.fill_from = Vector2(0.0, 0.5)
	gt.fill_to = Vector2(1.0, 0.5)
	var shade := TextureRect.new()
	shade.texture = gt
	shade.size = art_bg.size
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	art_bg.add_child(shade)

	var border := Panel.new()
	border.position = art_bg.position
	border.size = art_bg.size
	border.mouse_filter = Control.MOUSE_FILTER_IGNORE
	border.add_theme_stylebox_override("panel", UIStyle.make_panel_style(Color(0, 0, 0, 0), UIStyle.GOLD_SOFT, 14, 1, 0, 0))
	add_child(border)

	# Левая колонка: вкладки Персонажи / Световые конусы + 4 текущих баннера + гарант
	var left := VBoxContainer.new()
	left.position = Vector2(54, 108)
	left.custom_minimum_size = Vector2(342, 0)
	left.add_theme_constant_override("separation", 10)
	add_child(left)

	var tab_row := HBoxContainer.new()
	tab_row.add_theme_constant_override("separation", 8)
	left.add_child(tab_row)

	_tab_chars_btn = UIStyle.make_ghost_button("ПЕРСОНАЖИ (%d)" % _char_banners.size(), fb, UIStyle.GOLD, true)
	_tab_chars_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_tab_chars_btn.pressed.connect(func(): _switch_gacha_tab("characters"))
	tab_row.add_child(_tab_chars_btn)

	_tab_weapons_btn = UIStyle.make_ghost_button("КОНУСЫ (%d)" % _weapon_banners.size(), fb, UIStyle.ICE, false)
	_tab_weapons_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_tab_weapons_btn.pressed.connect(func(): _switch_gacha_tab("weapons"))
	tab_row.add_child(_tab_weapons_btn)

	_timer_lbl = Label.new()
	_timer_lbl.text = "Смена ротации через: %s" % BannerRotationManager.get_time_until_next_rotation_str()
	_timer_lbl.add_theme_font_override("font", fr)
	_timer_lbl.add_theme_font_size_override("font_size", 11)
	_timer_lbl.add_theme_color_override("font_color", UIStyle.GOLD)
	left.add_child(_timer_lbl)

	_list_vb = VBoxContainer.new()
	_list_vb.add_theme_constant_override("separation", 9)
	left.add_child(_list_vb)

	var sp := Control.new()
	sp.custom_minimum_size = Vector2(0, 14)
	left.add_child(sp)

	# Блок гаранта (реальные данные TeamConfig)
	var pity_panel := PanelContainer.new()
	pity_panel.add_theme_stylebox_override("panel", UIStyle.make_panel_style(UIStyle.PANEL_DARK, UIStyle.GOLD_SOFT, 10, 1, 18, 16))
	left.add_child(pity_panel)
	var pv := VBoxContainer.new()
	pv.add_theme_constant_override("separation", 7)
	pity_panel.add_child(pv)

	var pt := Label.new()
	pt.text = "ВАШ ГАРАНТ (ИЗ ПРОФИЛЯ)"
	pt.add_theme_font_override("font", fb)
	pt.add_theme_font_size_override("font_size", 11)
	pt.add_theme_color_override("font_color", UIStyle.GOLD)
	pv.add_child(pt)

	_pity_lbl = Label.new()
	_pity_lbl.add_theme_font_override("font", fb)
	_pity_lbl.add_theme_font_size_override("font_size", 26)
	_pity_lbl.add_theme_color_override("font_color", UIStyle.TEXT_LIGHT)
	pv.add_child(_pity_lbl)

	var bar_bg := ColorRect.new()
	bar_bg.custom_minimum_size = Vector2(296, 6)
	bar_bg.color = Color(1, 1, 1, 0.12)
	pv.add_child(bar_bg)
	_pity_fill = ColorRect.new()
	_pity_fill.size = Vector2(80, 6)
	_pity_fill.color = UIStyle.GOLD
	bar_bg.add_child(_pity_fill)

	_guar_lbl = Label.new()
	_guar_lbl.add_theme_font_override("font", fr)
	_guar_lbl.add_theme_font_size_override("font_size", 12)
	_guar_lbl.add_theme_color_override("font_color", UIStyle.TEXT_MUTED)
	pv.add_child(_guar_lbl)

	var cost_note := Label.new()
	cost_note.text = "Стоимость: 1 Блеск Свечения / крутка\nВ наличии: %d Блеска Свечения" % TeamConfig.shine
	cost_note.add_theme_font_override("font", fr)
	cost_note.add_theme_font_size_override("font_size", 11)
	cost_note.add_theme_color_override("font_color", UIStyle.ICE)
	pv.add_child(cost_note)

	var sch_btn := UIStyle.make_ghost_button("Расписание ротаций", fr, UIStyle.TEXT_LIGHT)
	sch_btn.pressed.connect(func(): toast_requested.emit("Каждые 3 ч. сменяются 4 ивентовых персонажа и их конусы"))
	left.add_child(sch_btn)

	# Информация поверх левой части витрины
	var info := VBoxContainer.new()
	info.position = Vector2(458, 224)
	info.custom_minimum_size = Vector2(460, 0)
	info.add_theme_constant_override("separation", 10)
	add_child(info)

	_accent_bar = ColorRect.new()
	_accent_bar.custom_minimum_size = Vector2(72, 4)
	_accent_bar.color = UIStyle.GOLD
	info.add_child(_accent_bar)

	_tag_lbl = Label.new()
	_tag_lbl.add_theme_font_override("font", fb)
	_tag_lbl.add_theme_font_size_override("font_size", 12)
	_tag_lbl.add_theme_color_override("font_color", UIStyle.GOLD)
	info.add_child(_tag_lbl)

	_title_lbl = Label.new()
	_title_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_title_lbl.add_theme_font_override("font", fb)
	_title_lbl.add_theme_font_size_override("font_size", 40)
	_title_lbl.add_theme_color_override("font_color", UIStyle.TEXT_LIGHT)
	info.add_child(_title_lbl)

	_sub_lbl = Label.new()
	_sub_lbl.add_theme_font_override("font", fr)
	_sub_lbl.add_theme_font_size_override("font_size", 15)
	_sub_lbl.add_theme_color_override("font_color", Color(0.92, 0.90, 0.86))
	info.add_child(_sub_lbl)

	_desc_lbl = Label.new()
	_desc_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_desc_lbl.custom_minimum_size = Vector2(430, 0)
	_desc_lbl.add_theme_font_override("font", fr)
	_desc_lbl.add_theme_font_size_override("font_size", 13)
	_desc_lbl.add_theme_color_override("font_color", UIStyle.TEXT_MUTED)
	info.add_child(_desc_lbl)

	# Кнопки призыва СТРОГО за 1 и 10 Блеска Свечения
	var pulls := HBoxContainer.new()
	pulls.position = Vector2(886, 748)
	pulls.add_theme_constant_override("separation", 16)
	add_child(pulls)

	var b1 := UIStyle.make_ghost_button("ПРИЗЫВ ×1  •  1 Блеск", fb, UIStyle.TEXT_LIGHT)
	b1.custom_minimum_size = Vector2(270, 68)
	b1.pressed.connect(func(): _simulate_pull(1))
	pulls.add_child(b1)

	var b10 := UIStyle.make_primary_cta("ПРИЗЫВ ×10", "10 Блеска Свечения • Гарант 4★+", -1.0, fb, fr, 310.0, 68.0)
	b10.pressed.connect(func(): _simulate_pull(10))
	pulls.add_child(b10)

	_build_result_overlay(fb, fr)


func _build_result_overlay(fb: Font, fr: Font) -> void:
	_result_overlay = PanelContainer.new()
	_result_overlay.position = Vector2(220, 150)
	_result_overlay.size = Vector2(1160, 600)
	_result_overlay.visible = false
	_result_overlay.z_index = 25
	_result_overlay.add_theme_stylebox_override("panel", UIStyle.make_panel_style(Color(0.035, 0.04, 0.062, 0.97), UIStyle.GOLD, 16, 2, 28, 24))
	add_child(_result_overlay)

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 16)
	_result_overlay.add_child(vb)

	var top := HBoxContainer.new()
	vb.add_child(top)
	_result_title = Label.new()
	_result_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_result_title.add_theme_font_override("font", fb)
	_result_title.add_theme_font_size_override("font_size", 22)
	_result_title.add_theme_color_override("font_color", UIStyle.GOLD)
	top.add_child(_result_title)

	var close_b := UIStyle.make_ghost_button("✕ Закрыть", fb, UIStyle.TEXT_LIGHT)
	close_b.pressed.connect(func(): _result_overlay.visible = false)
	top.add_child(close_b)

	_result_grid = GridContainer.new()
	_result_grid.columns = 5
	_result_grid.add_theme_constant_override("h_separation", 14)
	_result_grid.add_theme_constant_override("v_separation", 14)
	_result_grid.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vb.add_child(_result_grid)

	var note := Label.new()
	note.text = "Демо-режим: Блеск Свечения и сохранение игрока не изменяются."
	note.add_theme_font_override("font", fr)
	note.add_theme_font_size_override("font_size", 12)
	note.add_theme_color_override("font_color", UIStyle.TEXT_MUTED)
	vb.add_child(note)


func _switch_gacha_tab(tab: String) -> void:
	_current_tab = tab
	var is_c := tab == "characters"
	_tab_chars_btn.add_theme_color_override("font_color", Color(0.06, 0.05, 0.04) if is_c else UIStyle.GOLD)
	_tab_chars_btn.add_theme_stylebox_override("normal", UIStyle.make_panel_style(UIStyle.GOLD if is_c else Color(1, 1, 1, 0.04), UIStyle.GOLD if is_c else Color(1, 1, 1, 0.16), 6, 1, 13, 7))
	_tab_weapons_btn.add_theme_color_override("font_color", Color(0.06, 0.05, 0.04) if not is_c else UIStyle.ICE)
	_tab_weapons_btn.add_theme_stylebox_override("normal", UIStyle.make_panel_style(UIStyle.ICE if not is_c else Color(1, 1, 1, 0.04), UIStyle.ICE if not is_c else Color(1, 1, 1, 0.16), 6, 1, 13, 7))
	_rebuild_list()
	_select_banner(0, true)


func _rebuild_list() -> void:
	for ch in _list_vb.get_children():
		ch.queue_free()
	var fb := UIStyle.get_font(true)
	var fr := UIStyle.get_font(false)
	var list := _active_list()
	for i in range(list.size()):
		var b: Dictionary = list[i]
		var bid := String(b.get("id", ""))
		var title := String(b.get("name", b.get("title", bid)))
		var accent := UIStyle.GOLD if _current_tab == "characters" else UIStyle.ICE
		var sub := "Ивентовый персонаж 5★+"
		if _current_tab == "characters":
			var cdata := CharacterRegistry.get_character(bid)
			if not cdata.is_empty():
				title = String(cdata.get("name", title))
				var elem := int(cdata.get("element", 0))
				accent = CombatConstants.get_element_color(elem)
				sub = "%s %s • %s" % [CombatConstants.get_element_symbol(elem), CombatConstants.get_element_name(elem), CharacterRegistry.get_path_name(int(cdata.get("path", 0)))]
		else:
			var cone := LightConeRegistry.get_cone(bid)
			if not cone.is_empty():
				title = String(cone.get("name", title))
				sub = "Конус • %s" % CharacterRegistry.get_path_name(int(cone.get("path", 0)))
		var nb := UIStyle.make_editorial_nav_row({
			"title": title,
			"sub": sub,
			"badge": "5★+",
			"col": accent,
		}, fb, fr, 342.0, 62.0)
		var idx := i
		nb.pressed.connect(func(): _select_banner(idx, true))
		_list_vb.add_child(nb)


func _select_banner(idx: int, animate: bool) -> void:
	var list := _active_list()
	if list.is_empty():
		return
	_selected_idx = clampi(idx, 0, list.size() - 1)
	var b: Dictionary = list[_selected_idx]
	var bid := String(b.get("id", ""))

	var title := String(b.get("title", bid))
	var sub := ""
	var desc := ""
	var accent := UIStyle.GOLD if _current_tab == "characters" else UIStyle.ICE
	var splash_path := ""
	var fb_sym := "✦"

	if _current_tab == "characters":
		var cdata := CharacterRegistry.get_character(bid)
		title = String(cdata.get("name", title))
		var elem := int(cdata.get("element", 0))
		accent = CombatConstants.get_element_color(elem)
		fb_sym = CombatConstants.get_element_symbol(elem)
		sub = "%s %s  •  %s" % [fb_sym, CombatConstants.get_element_name(elem), CharacterRegistry.get_path_name(int(cdata.get("path", 0)))]
		desc = String(cdata.get("description", "Ограниченный ивентовый персонаж текущей 3-часовой ротации."))
		splash_path = UIStyle.get_char_splash_path(bid)
	else:
		var cone := LightConeRegistry.get_cone(bid)
		title = String(cone.get("name", title))
		sub = "Световой конус  •  %s" % CharacterRegistry.get_path_name(int(cone.get("path", 0)))
		desc = String(cone.get("desc", "Сигнатурный световой конус текущей ротации."))
		fb_sym = "⚔"

	var apply := func():
		_accent_bar.color = accent
		_tag_lbl.text = "ИВЕНТОВЫЙ БАННЕР ПЕРСОНАЖА • 5★+" if _current_tab == "characters" else "ИВЕНТОВЫЙ БАННЕР КОНУСА • 5★+"
		_tag_lbl.add_theme_color_override("font_color", accent)
		_title_lbl.text = title
		_sub_lbl.text = sub
		_desc_lbl.text = desc

		if splash_path != "":
			_art_rect.texture = load(splash_path) as Texture2D
			_art_rect.visible = true
			_art_fallback.visible = false
		else:
			_art_rect.visible = false
			_art_fallback.visible = true
			_art_fb_sym.text = fb_sym
			_art_fb_sym.add_theme_color_override("font_color", accent)
			_art_fb_name.text = title

		var pity: int = TeamConfig.gacha_5star_pity if _current_tab == "characters" else TeamConfig.gacha_weapon_5star_pity
		var pmax: int = 90 if _current_tab == "characters" else 80
		var guar: bool = TeamConfig.gacha_guaranteed_featured if _current_tab == "characters" else TeamConfig.gacha_weapon_guaranteed_featured
		_pity_lbl.text = "%d / %d" % [pity, pmax]
		_pity_fill.size.x = 296.0 * clampf(float(pity) / float(pmax), 0.02, 1.0)
		_pity_fill.color = accent
		_guar_lbl.text = "Следующий 5★: %s" % ("100% ГАРАНТ" if guar else "50/50")

	if animate:
		var tw := create_tween()
		tw.tween_property(_art_container, "modulate:a", 0.35, 0.10)
		tw.tween_callback(apply)
		tw.tween_property(_art_container, "modulate:a", 1.0, 0.20)
	else:
		apply.call()


func _simulate_pull(count: int) -> void:
	var list := _active_list()
	if list.is_empty():
		return
	var b: Dictionary = list[_selected_idx]
	for ch in _result_grid.get_children():
		ch.queue_free()

	var fb := UIStyle.get_font(true)
	var fr := UIStyle.get_font(false)
	_result_title.text = "РЕЗУЛЬТАТ ×%d  (%d Блеска)  •  %s" % [count, count, _title_lbl.text]

	var rng := RandomNumberGenerator.new()
	rng.randomize()
	for i in range(count):
		var rarity := 5 if (count == 10 and i == 4) else (4 if (i == count - 1 or rng.randf() < 0.25) else 3)
		var col := UIStyle.rarity_color(rarity)
		var card := PanelContainer.new()
		card.custom_minimum_size = Vector2(204, 200)
		card.add_theme_stylebox_override("panel", UIStyle.make_panel_style(Color(0.06, 0.07, 0.11, 0.96), col, 10, 2 if rarity >= 5 else 1, 14, 14))
		var vb := VBoxContainer.new()
		vb.alignment = BoxContainer.ALIGNMENT_CENTER
		vb.add_theme_constant_override("separation", 6)
		card.add_child(vb)

		var stars := Label.new()
		stars.text = "★★★★★" if rarity == 5 else "★".repeat(rarity)
		stars.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		stars.add_theme_font_override("font", fb)
		stars.add_theme_font_size_override("font_size", 16)
		stars.add_theme_color_override("font_color", col)
		vb.add_child(stars)

		var nm := Label.new()
		nm.text = _title_lbl.text if rarity == 5 else ("4★ дроп" if rarity == 4 else "3★ Световой конус")
		nm.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		nm.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		nm.add_theme_font_override("font", fb)
		nm.add_theme_font_size_override("font_size", 14)
		nm.add_theme_color_override("font_color", UIStyle.TEXT_LIGHT)
		vb.add_child(nm)

		var tp := Label.new()
		tp.text = "ИВЕНТОВЫЙ" if rarity == 5 else "СТАНДАРТНЫЙ ПУЛ"
		tp.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		tp.add_theme_font_override("font", fr)
		tp.add_theme_font_size_override("font_size", 10)
		tp.add_theme_color_override("font_color", UIStyle.TEXT_MUTED)
		vb.add_child(tp)
		_result_grid.add_child(card)

	_result_overlay.visible = true
	_result_overlay.modulate.a = 0.0
	create_tween().tween_property(_result_overlay, "modulate:a", 1.0, 0.20)
	toast_requested.emit("Демо-призыв ×%d (цена: %d Блеска Свечения)" % [count, count])
