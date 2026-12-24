extends Control

## Премиальный экран Гачи в стиле «Обсидиановый Атлас».
## Работает с реальными данными BannerRotationManager / TeamConfig и вызывает родной
## коллбек on_pull (прежняя анимация круток остаётся 100% без изменений).

const ThemeOA = preload("res://scripts/ui/obsidian_atlas_theme.gd")

signal back_requested
signal pull_requested(count: int, banner_id: String)
signal schedule_requested
signal info_requested(banner_id: String, is_weapon: bool)
signal dev_grant_requested(banner_id: String)

var _current_tab: String = "characters" # "characters" | "weapons"
var _selected_id: String = ""
var _char_banners: Array[Dictionary] = []
var _weapon_banners: Array[Dictionary] = []
var _all_banners_source: Array = []

var _tab_chars: Button = null
var _tab_weapons: Button = null
var _timer_lbl: Label = null
var _shine_lbl: Label = null
var _list_vb: VBoxContainer = null
var _showcase_card: Panel = null
var _art_rect: TextureRect = null
var _art_base_pos: Vector2 = Vector2.ZERO
var _fallback_box: VBoxContainer = null
var _fb_sym: Label = null
var _fb_name: Label = null
var _accent_bar: ColorRect = null
var _tag_lbl: Label = null
var _title_lbl: Label = null
var _sub_lbl: Label = null
var _desc_lbl: Label = null
var _pity_lbl: Label = null
var _pity_fill: ColorRect = null
var _guar_badge: Label = null
var _guar_pill: PanelContainer = null
var _btn_pull_1: Button = null
var _btn_pull_10: Button = null
var _btn_info: Button = null
var _btn_dev_grant: Button = null
var btn_back: Button = null
var _time_acc: float = 0.0
var _halo_decor: Control = null
var _accent_now: Color = ThemeOA.GOLD
var _built: bool = false


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_build()
	_built = true
	refresh_from_game(_all_banners_source)


func _process(delta: float) -> void:
	if not is_visible_in_tree():
		return
	_time_acc += delta
	if _art_rect != null and _art_rect.visible:
		var vp := get_viewport_rect().size
		if vp.x > 1.0 and vp.y > 1.0:
			var m := get_viewport().get_mouse_position() / vp - Vector2(0.5, 0.5)
			var target := _art_base_pos - m * 18.0
			_art_rect.position = _art_rect.position.lerp(target, minf(delta * 4.0, 1.0))
	if _halo_decor != null:
		_halo_decor.queue_redraw()
	if _timer_lbl != null:
		if TeamConfig.dev_mode:
			_timer_lbl.text = "🛠 РЕЖИМ РАЗРАБОТЧИКА • Все баннеры"
		else:
			_timer_lbl.text = "⏳ Смена ротации через: %s" % BannerRotationManager.get_time_until_next_rotation_str()


func refresh_from_game(source_banners: Array, preferred_id: String = "") -> void:
	_all_banners_source = source_banners
	_char_banners.clear()
	_weapon_banners.clear()
	for b in source_banners:
		if b is Dictionary:
			if str(b.get("type", "character")) == "weapon":
				_weapon_banners.append(b)
			else:
				_char_banners.append(b)
	if _char_banners.is_empty() and _weapon_banners.is_empty():
		var rot := BannerRotationManager.get_current_rotation()
		for b in rot.get("all_banners", []):
			if b is Dictionary:
				if str(b.get("type", "")) == "weapon":
					_weapon_banners.append(b)
				else:
					_char_banners.append(b)

	if not _built:
		return

	if _shine_lbl:
		_shine_lbl.text = str(TeamConfig.shine)
	_tab_chars.text = "ПЕРСОНАЖИ (%d)" % _char_banners.size()
	_tab_weapons.text = "СВЕТОВЫЕ КОНУСЫ (%d)" % _weapon_banners.size()

	if preferred_id != "":
		for b in _weapon_banners:
			if str(b.get("id", "")) == preferred_id:
				_current_tab = "weapons"
				_selected_id = preferred_id
				break
		for b in _char_banners:
			if str(b.get("id", "")) == preferred_id:
				_current_tab = "characters"
				_selected_id = preferred_id
				break

	var active := _active_list()
	var found := false
	for b in active:
		if str(b.get("id", "")) == _selected_id:
			found = true
			break
	if not found and not active.is_empty():
		_selected_id = str(active[0].get("id", ""))

	ThemeOA.style_tab_button(_tab_chars, _current_tab == "characters", ThemeOA.GOLD)
	ThemeOA.style_tab_button(_tab_weapons, _current_tab == "weapons", ThemeOA.ICE)
	_rebuild_list()
	_update_showcase(false)


func get_selected_banner_id() -> String:
	return _selected_id


func _active_list() -> Array[Dictionary]:
	return _char_banners if _current_tab == "characters" else _weapon_banners


func _build() -> void:
	var fb := ThemeOA.get_font(true)
	var fr := ThemeOA.get_font(false)

	var root_margin := MarginContainer.new()
	root_margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root_margin.add_theme_constant_override("margin_left", 42)
	root_margin.add_theme_constant_override("margin_right", 42)
	root_margin.add_theme_constant_override("margin_top", 20)
	root_margin.add_theme_constant_override("margin_bottom", 22)
	add_child(root_margin)

	var main_vb := VBoxContainer.new()
	main_vb.add_theme_constant_override("separation", 14)
	root_margin.add_child(main_vb)

	# 1. Премиальная верхняя полоса
	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation", 14)
	main_vb.add_child(top)

	btn_back = Button.new()
	btn_back.text = "‹  НАЗАД"
	btn_back.custom_minimum_size = Vector2(126, 40)
	btn_back.add_theme_font_override("font", fb)
	btn_back.add_theme_font_size_override("font_size", 13)
	ThemeOA.style_editorial_row(btn_back, ThemeOA.GOLD, 0.06)
	btn_back.pressed.connect(func(): back_requested.emit())
	top.add_child(btn_back)

	var title_vb := VBoxContainer.new()
	title_vb.add_theme_constant_override("separation", -2)
	top.add_child(title_vb)
	var h_title := Label.new()
	h_title.text = "ПРИЗЫВ ЗВЁЗД"
	h_title.add_theme_font_override("font", fb)
	h_title.add_theme_font_size_override("font_size", 24)
	h_title.add_theme_color_override("font_color", ThemeOA.TEXT_LIGHT)
	title_vb.add_child(h_title)
	_timer_lbl = Label.new()
	_timer_lbl.add_theme_font_override("font", fr)
	_timer_lbl.add_theme_font_size_override("font_size", 11)
	_timer_lbl.add_theme_color_override("font_color", ThemeOA.GOLD)
	title_vb.add_child(_timer_lbl)

	var sp1 := Control.new()
	sp1.custom_minimum_size = Vector2(18, 0)
	top.add_child(sp1)

	_tab_chars = Button.new()
	_tab_chars.text = "ПЕРСОНАЖИ"
	_tab_chars.custom_minimum_size = Vector2(188, 40)
	_tab_chars.pressed.connect(func(): _switch_tab("characters"))
	top.add_child(_tab_chars)

	_tab_weapons = Button.new()
	_tab_weapons.text = "СВЕТОВЫЕ КОНУСЫ"
	_tab_weapons.custom_minimum_size = Vector2(210, 40)
	_tab_weapons.pressed.connect(func(): _switch_tab("weapons"))
	top.add_child(_tab_weapons)

	var sp2 := Control.new()
	sp2.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(sp2)

	var btn_sched := Button.new()
	btn_sched.text = "📅 Расписание"
	btn_sched.custom_minimum_size = Vector2(146, 38)
	btn_sched.add_theme_font_override("font", fr)
	btn_sched.add_theme_font_size_override("font_size", 12)
	btn_sched.add_theme_stylebox_override("normal", ThemeOA.make_panel_style(Color(0.068, 0.076, 0.114, 0.85), Color(0.46, 0.84, 1.0, 0.45), 8, 1, 12, 6))
	btn_sched.pressed.connect(func(): schedule_requested.emit())
	top.add_child(btn_sched)

	# Капсула Блеска Свечения
	var shine_pill := PanelContainer.new()
	shine_pill.add_theme_stylebox_override("panel", ThemeOA.make_panel_style(Color(0.065, 0.072, 0.106, 0.90), ThemeOA.GOLD, 18, 1, 16, 6))
	var sh_hb := HBoxContainer.new()
	sh_hb.add_theme_constant_override("separation", 8)
	shine_pill.add_child(sh_hb)
	var sh_i := Label.new()
	sh_i.text = "✨"
	sh_i.add_theme_font_size_override("font_size", 15)
	sh_hb.add_child(sh_i)
	_shine_lbl = Label.new()
	_shine_lbl.text = str(TeamConfig.shine)
	_shine_lbl.add_theme_font_override("font", fb)
	_shine_lbl.add_theme_font_size_override("font_size", 16)
	_shine_lbl.add_theme_color_override("font_color", ThemeOA.GOLD_BRIGHT)
	sh_hb.add_child(_shine_lbl)
	top.add_child(shine_pill)

	# Золотая линия под шапкой
	var div := ColorRect.new()
	div.custom_minimum_size = Vector2(0, 1)
	div.color = Color(0.92, 0.74, 0.34, 0.32)
	main_vb.add_child(div)

	# 2. Основное тело: левая колонка (баннеры + гарант) и правая огромная витрина
	var body := HBoxContainer.new()
	body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body.add_theme_constant_override("separation", 22)
	main_vb.add_child(body)

	var left := VBoxContainer.new()
	left.custom_minimum_size = Vector2(348, 0)
	left.add_theme_constant_override("separation", 12)
	body.add_child(left)

	var l_hdr := Label.new()
	l_hdr.text = "АКТУАЛЬНАЯ РОТАЦИЯ"
	l_hdr.add_theme_font_override("font", fb)
	l_hdr.add_theme_font_size_override("font_size", 11)
	l_hdr.add_theme_color_override("font_color", ThemeOA.GOLD)
	left.add_child(l_hdr)

	var l_scroll := ScrollContainer.new()
	l_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	l_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	left.add_child(l_scroll)

	_list_vb = VBoxContainer.new()
	_list_vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_list_vb.add_theme_constant_override("separation", 9)
	l_scroll.add_child(_list_vb)

	# Карточка гаранта внизу левой колонки
	var pity_panel := PanelContainer.new()
	pity_panel.add_theme_stylebox_override("panel", ThemeOA.make_panel_style(Color(0.056, 0.064, 0.098, 0.92), ThemeOA.GOLD_SOFT, 12, 1, 20, 16))
	left.add_child(pity_panel)

	var pv := VBoxContainer.new()
	pv.add_theme_constant_override("separation", 8)
	pity_panel.add_child(pv)

	var pt_row := HBoxContainer.new()
	pv.add_child(pt_row)
	var pt := Label.new()
	pt.text = "СЧЁТЧИК ГАРАНТА"
	pt.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	pt.add_theme_font_override("font", fb)
	pt.add_theme_font_size_override("font_size", 11)
	pt.add_theme_color_override("font_color", ThemeOA.GOLD)
	pt_row.add_child(pt)

	_guar_pill = PanelContainer.new()
	_guar_pill.add_theme_stylebox_override("panel", ThemeOA.make_panel_style(Color(0.92, 0.74, 0.34, 0.18), ThemeOA.GOLD, 6, 1, 8, 2))
	_guar_badge = Label.new()
	_guar_badge.add_theme_font_override("font", fb)
	_guar_badge.add_theme_font_size_override("font_size", 10)
	_guar_badge.add_theme_color_override("font_color", ThemeOA.GOLD)
	_guar_pill.add_child(_guar_badge)
	pt_row.add_child(_guar_pill)

	_pity_lbl = Label.new()
	_pity_lbl.add_theme_font_override("font", fb)
	_pity_lbl.add_theme_font_size_override("font_size", 30)
	_pity_lbl.add_theme_color_override("font_color", ThemeOA.TEXT_LIGHT)
	pv.add_child(_pity_lbl)

	var bar_bg := ColorRect.new()
	bar_bg.custom_minimum_size = Vector2(300, 6)
	bar_bg.color = Color(1, 1, 1, 0.12)
	pv.add_child(bar_bg)
	_pity_fill = ColorRect.new()
	_pity_fill.size = Vector2(60, 6)
	_pity_fill.color = ThemeOA.GOLD
	bar_bg.add_child(_pity_fill)

	var cost_lbl := Label.new()
	cost_lbl.text = "1 крутка = 1 Блеск Свечения  •  Гарант 4★ каждые 10"
	cost_lbl.add_theme_font_override("font", fr)
	cost_lbl.add_theme_font_size_override("font_size", 11)
	cost_lbl.add_theme_color_override("font_color", ThemeOA.TEXT_MUTED)
	pv.add_child(cost_lbl)

	# 3. ОГРОМНАЯ ПРАВАЯ ВИТРИНА БАННЕРА
	var right_holder := Control.new()
	right_holder.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right_holder.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body.add_child(right_holder)

	_showcase_card = Panel.new()
	_showcase_card.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_showcase_card.clip_children = CanvasItem.CLIP_CHILDREN_ONLY
	var mask_sb := StyleBoxFlat.new()
	mask_sb.bg_color = Color(1, 1, 1, 1)
	mask_sb.set_corner_radius_all(18)
	_showcase_card.add_theme_stylebox_override("panel", mask_sb)
	right_holder.add_child(_showcase_card)

	var sc_bg := ColorRect.new()
	sc_bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	sc_bg.color = Color(0.042, 0.048, 0.078, 1.0)
	_showcase_card.add_child(sc_bg)

	_art_rect = TextureRect.new()
	_art_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_art_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	_art_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_art_rect.offset_left = -16
	_art_rect.offset_right = 16
	_art_rect.offset_top = -16
	_art_rect.offset_bottom = 16
	_art_base_pos = Vector2(-16, -16)
	_showcase_card.add_child(_art_rect)

	_halo_decor = Control.new()
	_halo_decor.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_halo_decor.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_halo_decor.draw.connect(_draw_halo)
	_showcase_card.add_child(_halo_decor)

	_fallback_box = VBoxContainer.new()
	_fallback_box.set_anchors_and_offsets_preset(Control.PRESET_CENTER_RIGHT)
	_fallback_box.offset_left = -520
	_fallback_box.offset_right = -90
	_fallback_box.offset_top = -150
	_fallback_box.offset_bottom = 130
	_fallback_box.alignment = BoxContainer.ALIGNMENT_CENTER
	_fallback_box.visible = false
	_showcase_card.add_child(_fallback_box)
	_fb_sym = Label.new()
	_fb_sym.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_fb_sym.add_theme_font_override("font", fb)
	_fb_sym.add_theme_font_size_override("font_size", 118)
	_fallback_box.add_child(_fb_sym)
	_fb_name = Label.new()
	_fb_name.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_fb_name.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_fb_name.add_theme_font_override("font", fb)
	_fb_name.add_theme_font_size_override("font_size", 26)
	_fb_name.add_theme_color_override("font_color", ThemeOA.TEXT_LIGHT)
	_fallback_box.add_child(_fb_name)

	# Кинематографичный градиент слева (чтобы текст был идеален, а арт справа сиял!)
	var grad := Gradient.new()
	grad.offsets = PackedFloat32Array([0.0, 0.34, 0.62, 1.0])
	grad.colors = PackedColorArray([
		Color(0.025, 0.030, 0.052, 0.96),
		Color(0.025, 0.030, 0.052, 0.72),
		Color(0.025, 0.030, 0.052, 0.10),
		Color(0.025, 0.030, 0.052, 0.22),
	])
	var gt := GradientTexture2D.new()
	gt.gradient = grad
	gt.fill_from = Vector2(0.0, 0.5)
	gt.fill_to = Vector2(1.0, 0.5)
	var shade := TextureRect.new()
	shade.texture = gt
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_showcase_card.add_child(shade)

	var b_grad := Gradient.new()
	b_grad.offsets = PackedFloat32Array([0.0, 0.68, 1.0])
	b_grad.colors = PackedColorArray([
		Color(0.02, 0.025, 0.045, 0.0),
		Color(0.02, 0.025, 0.045, 0.32),
		Color(0.02, 0.025, 0.045, 0.88),
	])
	var bgt := GradientTexture2D.new()
	bgt.gradient = b_grad
	bgt.fill_from = Vector2(0.5, 0.0)
	bgt.fill_to = Vector2(0.5, 1.0)
	var bshade := TextureRect.new()
	bshade.texture = bgt
	bshade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bshade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_showcase_card.add_child(bshade)

	# Золотая/элементная рамка поверх витрины
	var frame := Panel.new()
	frame.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	frame.add_theme_stylebox_override("panel", ThemeOA.make_panel_style(Color(0, 0, 0, 0), ThemeOA.GOLD_SOFT, 18, 1, 0, 0))
	right_holder.add_child(frame)

	# Текстовое досье поверх левой части витрины
	var info := VBoxContainer.new()
	info.set_anchors_and_offsets_preset(Control.PRESET_LEFT_WIDE)
	info.offset_left = 48
	info.offset_right = 540
	info.offset_top = 80
	info.offset_bottom = -140
	info.alignment = BoxContainer.ALIGNMENT_CENTER
	info.add_theme_constant_override("separation", 10)
	info.mouse_filter = Control.MOUSE_FILTER_IGNORE
	right_holder.add_child(info)

	_accent_bar = ColorRect.new()
	_accent_bar.custom_minimum_size = Vector2(76, 4)
	_accent_bar.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	_accent_bar.color = ThemeOA.GOLD
	info.add_child(_accent_bar)

	_tag_lbl = Label.new()
	_tag_lbl.add_theme_font_override("font", fb)
	_tag_lbl.add_theme_font_size_override("font_size", 12)
	info.add_child(_tag_lbl)

	_title_lbl = Label.new()
	_title_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_title_lbl.add_theme_font_override("font", fb)
	_title_lbl.add_theme_font_size_override("font_size", 42)
	_title_lbl.add_theme_color_override("font_color", ThemeOA.TEXT_LIGHT)
	info.add_child(_title_lbl)

	_sub_lbl = Label.new()
	_sub_lbl.add_theme_font_override("font", fr)
	_sub_lbl.add_theme_font_size_override("font_size", 15)
	_sub_lbl.add_theme_color_override("font_color", Color(0.92, 0.90, 0.86))
	info.add_child(_sub_lbl)

	_desc_lbl = Label.new()
	_desc_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_desc_lbl.add_theme_font_override("font", fr)
	_desc_lbl.add_theme_font_size_override("font_size", 13)
	_desc_lbl.add_theme_color_override("font_color", ThemeOA.TEXT_MUTED)
	info.add_child(_desc_lbl)

	# Кнопки «Информация» (открывает Базу данных) и «Получить» (только в dev_mode)
	var action_row := HBoxContainer.new()
	action_row.add_theme_constant_override("separation", 12)
	action_row.mouse_filter = Control.MOUSE_FILTER_PASS
	info.add_child(action_row)

	_btn_info = Button.new()
	_btn_info.text = "ℹ  ИНФОРМАЦИЯ"
	_btn_info.custom_minimum_size = Vector2(180, 40)
	_btn_info.add_theme_font_override("font", fb)
	_btn_info.add_theme_font_size_override("font_size", 12)
	ThemeOA.style_editorial_row(_btn_info, ThemeOA.ICE, 0.06)
	_btn_info.add_theme_color_override("font_color", ThemeOA.ICE)
	_btn_info.pressed.connect(func():
		info_requested.emit(_selected_id, _current_tab == "weapons")
	)
	action_row.add_child(_btn_info)

	_btn_dev_grant = Button.new()
	_btn_dev_grant.text = "🎁  ПОЛУЧИТЬ ПЕРСОНАЖА"
	_btn_dev_grant.custom_minimum_size = Vector2(215, 40)
	_btn_dev_grant.add_theme_font_override("font", fb)
	_btn_dev_grant.add_theme_font_size_override("font_size", 12)
	ThemeOA.style_editorial_row(_btn_dev_grant, Color(0.35, 1.0, 0.58), 0.06)
	_btn_dev_grant.add_theme_color_override("font_color", Color(0.65, 1.0, 0.78))
	_btn_dev_grant.visible = TeamConfig.dev_mode
	_btn_dev_grant.pressed.connect(func():
		dev_grant_requested.emit(_selected_id)
	)
	action_row.add_child(_btn_dev_grant)

	# Кнопки призыва внизу справа витрины
	var pulls := HBoxContainer.new()
	pulls.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
	pulls.offset_left = -590
	pulls.offset_right = -36
	pulls.offset_top = -104
	pulls.offset_bottom = -32
	pulls.alignment = BoxContainer.ALIGNMENT_END
	pulls.add_theme_constant_override("separation", 16)
	right_holder.add_child(pulls)

	_btn_pull_1 = Button.new()
	_btn_pull_1.text = "ПРИЗВАТЬ ×1   •   1 ✨"
	_btn_pull_1.custom_minimum_size = Vector2(236, 68)
	_btn_pull_1.add_theme_font_override("font", fb)
	_btn_pull_1.add_theme_font_size_override("font_size", 15)
	_btn_pull_1.add_theme_color_override("font_color", ThemeOA.TEXT_LIGHT)
	ThemeOA.style_editorial_row(_btn_pull_1, ThemeOA.ICE, 0.06)
	_btn_pull_1.pressed.connect(func(): pull_requested.emit(1, _selected_id))
	pulls.add_child(_btn_pull_1)

	_btn_pull_10 = Button.new()
	_btn_pull_10.text = "ПРИЗВАТЬ ×10   •   10 ✨"
	_btn_pull_10.custom_minimum_size = Vector2(276, 68)
	_btn_pull_10.add_theme_font_override("font", fb)
	_btn_pull_10.add_theme_font_size_override("font_size", 16)
	_btn_pull_10.add_theme_color_override("font_color", Color(0.06, 0.05, 0.04))
	_btn_pull_10.add_theme_color_override("font_hover_color", Color(0.06, 0.05, 0.04))
	_btn_pull_10.add_theme_color_override("font_pressed_color", Color(0.06, 0.05, 0.04))
	ThemeOA.style_primary_cta(_btn_pull_10, 0.07)
	_btn_pull_10.pressed.connect(func(): pull_requested.emit(10, _selected_id))
	pulls.add_child(_btn_pull_10)


func _switch_tab(tab: String) -> void:
	if _current_tab == tab:
		return
	_current_tab = tab
	var list := _active_list()
	_selected_id = str(list[0].get("id", "")) if not list.is_empty() else ""
	ThemeOA.style_tab_button(_tab_chars, _current_tab == "characters", ThemeOA.GOLD)
	ThemeOA.style_tab_button(_tab_weapons, _current_tab == "weapons", ThemeOA.ICE)
	_rebuild_list()
	_update_showcase(true)


func _rebuild_list() -> void:
	for ch in _list_vb.get_children():
		_list_vb.remove_child(ch)
		ch.queue_free()

	var fb := ThemeOA.get_font(true)
	var fr := ThemeOA.get_font(false)
	for b in _active_list():
		var bid := str(b.get("id", ""))
		var is_sel := (bid == _selected_id)
		var title := str(b.get("name", b.get("title", bid)))
		var sub := ""
		var accent := ThemeOA.GOLD if _current_tab == "characters" else ThemeOA.ICE
		if _current_tab == "characters":
			var cdata := CharacterRegistry.get_character(bid)
			if not cdata.is_empty():
				title = str(cdata.get("name", title))
				var elem := int(cdata.get("element", 0))
				accent = CombatConstants.get_element_color(elem)
				sub = "%s %s • %s" % [CombatConstants.get_element_symbol(elem), CombatConstants.get_element_name(elem), CharacterRegistry.get_path_name(int(cdata.get("path", 0)))]
		else:
			var cone := LightConeRegistry.get_cone(bid)
			if not cone.is_empty():
				title = str(cone.get("name", title))
				sub = "Световой конус • %s" % CharacterRegistry.get_path_name(int(cone.get("path", 0)))

		var btn := Button.new()
		btn.custom_minimum_size = Vector2(0, 62)
		btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		var sb := StyleBoxFlat.new()
		sb.skew = Vector2(0.05, 0.0)
		sb.set_corner_radius_all(5)
		sb.border_width_left = 4 if is_sel else 2
		sb.border_width_bottom = 1
		sb.bg_color = Color(accent.r * 0.24 + 0.06, accent.g * 0.22 + 0.06, accent.b * 0.22 + 0.09, 0.96) if is_sel else Color(0.060, 0.068, 0.102, 0.78)
		sb.border_color = accent if is_sel else Color(1, 1, 1, 0.12)
		var sb_h := sb.duplicate() as StyleBoxFlat
		sb_h.border_color = accent
		btn.add_theme_stylebox_override("normal", sb)
		btn.add_theme_stylebox_override("hover", sb_h)
		btn.add_theme_stylebox_override("pressed", sb_h)
		btn.add_theme_stylebox_override("focus", sb)

		var mc := MarginContainer.new()
		mc.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		mc.add_theme_constant_override("margin_left", 16)
		mc.add_theme_constant_override("margin_right", 14)
		mc.mouse_filter = Control.MOUSE_FILTER_IGNORE
		btn.add_child(mc)

		var hb := HBoxContainer.new()
		hb.mouse_filter = Control.MOUSE_FILTER_IGNORE
		mc.add_child(hb)

		var tvb := VBoxContainer.new()
		tvb.alignment = BoxContainer.ALIGNMENT_CENTER
		tvb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		tvb.add_theme_constant_override("separation", 1)
		tvb.mouse_filter = Control.MOUSE_FILTER_IGNORE
		hb.add_child(tvb)

		var tl := Label.new()
		tl.text = title
		tl.clip_text = true
		tl.add_theme_font_override("font", fb)
		tl.add_theme_font_size_override("font_size", 14)
		tl.add_theme_color_override("font_color", ThemeOA.TEXT_LIGHT if is_sel else Color(0.86, 0.88, 0.94))
		tvb.add_child(tl)

		var sl := Label.new()
		sl.text = sub
		sl.add_theme_font_override("font", fr)
		sl.add_theme_font_size_override("font_size", 10)
		sl.add_theme_color_override("font_color", accent if is_sel else ThemeOA.TEXT_MUTED)
		tvb.add_child(sl)

		var badge := Label.new()
		badge.text = "5★+"
		badge.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		badge.add_theme_font_override("font", fb)
		badge.add_theme_font_size_override("font_size", 11)
		badge.add_theme_color_override("font_color", accent)
		hb.add_child(badge)

		var id_copy := bid
		btn.pressed.connect(func():
			if _selected_id != id_copy:
				_selected_id = id_copy
				_rebuild_list()
				_update_showcase(true)
		)
		_list_vb.add_child(btn)


func _update_showcase(animate: bool) -> void:
	var title := _selected_id
	var sub := ""
	var desc := ""
	var accent := ThemeOA.GOLD if _current_tab == "characters" else ThemeOA.ICE
	var splash_path := ""
	var sym := "✦"

	if _current_tab == "characters":
		var cdata := CharacterRegistry.get_character(_selected_id)
		title = str(cdata.get("name", title))
		var elem := int(cdata.get("element", 0))
		accent = CombatConstants.get_element_color(elem)
		sym = CombatConstants.get_element_symbol(elem)
		sub = "%s %s  •  %s  •  5★+" % [sym, CombatConstants.get_element_name(elem), CharacterRegistry.get_path_name(int(cdata.get("path", 0)))]
		desc = str(cdata.get("description", ""))
		var sp := CharacterRegistry.get_character_splash_path(_selected_id)
		if sp != "" and ResourceLoader.exists(sp):
			splash_path = sp
	else:
		var cone := LightConeRegistry.get_cone(_selected_id)
		title = str(cone.get("name", title))
		sub = "Сигнатурный световой конус  •  %s  •  5★+" % CharacterRegistry.get_path_name(int(cone.get("path", 0)))
		desc = str(cone.get("desc", ""))
		sym = "⚔"

	_accent_now = accent

	var apply := func():
		_accent_bar.color = accent
		_tag_lbl.text = "ОГРАНИЧЕННЫЙ ИВЕНТОВЫЙ ПЕРСОНАЖ" if _current_tab == "characters" else "ОГРАНИЧЕННЫЙ СВЕТОВОЙ КОНУС"
		_tag_lbl.add_theme_color_override("font_color", accent)
		_title_lbl.text = title
		_sub_lbl.text = sub
		_desc_lbl.text = desc

		if splash_path != "":
			_art_rect.texture = load(splash_path) as Texture2D
			_art_rect.visible = true
			_fallback_box.visible = false
		else:
			_art_rect.visible = false
			_fallback_box.visible = true
			_fb_sym.text = sym
			_fb_sym.add_theme_color_override("font_color", accent)
			_fb_name.text = title

		var pity: int = TeamConfig.gacha_5star_pity if _current_tab == "characters" else TeamConfig.gacha_weapon_5star_pity
		var pmax: int = 90 if _current_tab == "characters" else 80
		var guar: bool = TeamConfig.gacha_guaranteed_featured if _current_tab == "characters" else TeamConfig.gacha_weapon_guaranteed_featured
		_pity_lbl.text = "%d / %d" % [pity, pmax]
		_pity_fill.size.x = 300.0 * clampf(float(pity) / float(pmax), 0.02, 1.0)
		_pity_fill.color = accent
		_guar_badge.text = "100% ГАРАНТ" if guar else "50 / 50"
		_guar_badge.add_theme_color_override("font_color", Color(0.42, 0.96, 0.62) if guar else ThemeOA.GOLD)
		if _btn_dev_grant:
			_btn_dev_grant.visible = TeamConfig.dev_mode
			_btn_dev_grant.text = "🎁  ПОЛУЧИТЬ КОНУС" if _current_tab == "weapons" else "🎁  ПОЛУЧИТЬ ПЕРСОНАЖА"

	if animate:
		var tw := create_tween()
		tw.tween_property(_showcase_card, "modulate:a", 0.25, 0.11)
		tw.tween_callback(apply)
		tw.tween_property(_showcase_card, "modulate:a", 1.0, 0.24).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	else:
		apply.call()


func _draw_halo() -> void:
	if _fallback_box != null and not _fallback_box.visible:
		return
	var sz := _halo_decor.size
	var c := Vector2(sz.x - 305.0, sz.y * 0.46)
	var a := _time_acc * 0.32
	_halo_decor.draw_circle(c, 200.0, Color(_accent_now.r, _accent_now.g, _accent_now.b, 0.08))
	_halo_decor.draw_arc(c, 185.0, a, a + 2.4, 64, Color(_accent_now.r, _accent_now.g, _accent_now.b, 0.48), 2.0)
	_halo_decor.draw_arc(c, 150.0, -a * 1.2, -a * 1.2 + 2.1, 64, Color(1.0, 1.0, 1.0, 0.20), 1.2)
