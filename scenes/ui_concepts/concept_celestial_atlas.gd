extends Control

## КОНЦЕПТ 2: «Звёздный Атлас» (Кинематографичный glassmorphism / космическая обсерватория)
## Полностью интерактивный прототип (не затрагивает текущий main_menu.gd и сейв).

var _sky_layer: Control = null
var _stars: Array[Dictionary] = []
var _time_acc: float = 0.0
var _toast_lbl: Label = null
var _dock_buttons: Array[Button] = []
var _active_dock_idx: int = 0
var _section_preview_title: Label = null
var _section_preview_desc: Label = null


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_init_stars()
	_build_ui()


func _init_stars() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 20261221
	for i in range(95):
		_stars.append({
			"pos": Vector2(rng.randf_range(0.0, 1600.0), rng.randf_range(0.0, 900.0)),
			"r": rng.randf_range(0.8, 2.5),
			"phase": rng.randf_range(0.0, TAU),
			"speed": rng.randf_range(0.5, 1.8),
		})


func _process(delta: float) -> void:
	_time_acc += delta
	if _sky_layer != null:
		_sky_layer.queue_redraw()


func _make_font(bold: bool = false) -> Font:
	var p := "res://assets/fonts/NotoSans-Bold.ttf" if bold else "res://assets/fonts/NotoSans-Regular.ttf"
	return load(p) as Font


func _build_ui() -> void:
	var fb := _make_font(true)
	var fr := _make_font(false)

	# 1. Глубокий космический фон + мягкая туманность из velzebul_bg1.jpg
	var bg_base := ColorRect.new()
	bg_base.color = Color(0.03, 0.05, 0.10, 1.0)
	bg_base.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(bg_base)

	if ResourceLoader.exists("res://assets/backgrounds/velzebul_bg1.jpg"):
		var neb := TextureRect.new()
		neb.texture = load("res://assets/backgrounds/velzebul_bg1.jpg") as Texture2D
		neb.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		neb.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		neb.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		neb.modulate = Color(0.45, 0.65, 1.0, 0.24)
		add_child(neb)

	# 2. Живой слой звёзд и вращающейся астролябии
	_sky_layer = Control.new()
	_sky_layer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_sky_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_sky_layer.draw.connect(_draw_astrolabe_sky)
	add_child(_sky_layer)

	# 3. ВЕРХНЯЯ СТЕКЛЯННАЯ ПОЛОСА
	var top_glass := _make_glass_panel(Color(0.06, 0.10, 0.18, 0.66), Color(0.40, 0.86, 0.98, 0.26), 18)
	top_glass.position = Vector2(40, 22)
	top_glass.size = Vector2(1520, 62)
	add_child(top_glass)

	var top_hb := HBoxContainer.new()
	top_hb.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	top_hb.add_theme_constant_override("separation", 16)
	top_glass.add_child(top_hb)

	var title_vb := VBoxContainer.new()
	title_vb.alignment = BoxContainer.ALIGNMENT_CENTER
	title_vb.add_theme_constant_override("separation", -2)
	top_hb.add_child(title_vb)

	var t_lbl := Label.new()
	t_lbl.text = "✦ VOID OF OBLIVION"
	t_lbl.add_theme_font_override("font", fb)
	t_lbl.add_theme_font_size_override("font_size", 21)
	t_lbl.add_theme_color_override("font_color", Color(0.92, 0.97, 1.0))
	title_vb.add_child(t_lbl)

	var sub_lbl := Label.new()
	sub_lbl.text = "КОНЦЕПТ II  •  ЗВЁЗДНЫЙ АТЛАС"
	sub_lbl.add_theme_font_override("font", fr)
	sub_lbl.add_theme_font_size_override("font_size", 10)
	sub_lbl.add_theme_color_override("font_color", Color(0.48, 0.88, 0.98, 0.9))
	title_vb.add_child(sub_lbl)

	var tsp := Control.new()
	tsp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top_hb.add_child(tsp)

	top_hb.add_child(_make_stat_chip("УР. ОСВОЕНИЯ", "%d / 100" % clampi(TeamConfig.current_level_progress, 1, 100), Color(0.48, 0.88, 0.98), fb, fr))
	top_hb.add_child(_make_stat_chip("МОНЕТЫ", "%d" % TeamConfig.coins, Color(0.98, 0.84, 0.42), fb, fr))
	top_hb.add_child(_make_stat_chip("НИТИ", "%d" % TeamConfig.mnema_threads, Color(0.48, 0.88, 0.98), fb, fr))
	top_hb.add_child(_make_stat_chip("БЛЕСК", "%d" % TeamConfig.shine, Color(0.95, 0.65, 1.0), fb, fr))

	var b_swap := _make_pill_btn("⇄ Концепт I", fb, Color(0.95, 0.78, 0.36))
	b_swap.pressed.connect(func():
		get_tree().change_scene_to_file("res://scenes/ui_concepts/concept_obsidian_eclipse.tscn")
	)
	top_hb.add_child(b_swap)

	var b_exit := _make_pill_btn("↩ В игру", fb, Color(0.82, 0.92, 1.0))
	b_exit.pressed.connect(func():
		get_tree().change_scene_to_file("res://scenes/main_menu/main_menu.tscn")
	)
	top_hb.add_child(b_exit)

	# 4. ЦЕНТРАЛЬНАЯ ЗОНА: Слева — карточка Экспедиции, по центру — 4 живые карты отряда, справа — карточка Баннера
	# 4a) Карточка Экспедиции (Левый акцент)
	var exp_card := _make_glass_panel(Color(0.05, 0.09, 0.16, 0.68), Color(0.45, 0.88, 0.98, 0.42), 20)
	exp_card.position = Vector2(44, 152)
	exp_card.size = Vector2(360, 560)
	add_child(exp_card)

	var exp_vb := VBoxContainer.new()
	exp_vb.add_theme_constant_override("separation", 14)
	exp_card.add_child(exp_vb)

	var ch_tag := Label.new()
	ch_tag.text = "ГЛАВА X  •  АКТИВНО"
	ch_tag.add_theme_font_override("font", fb)
	ch_tag.add_theme_font_size_override("font_size", 11)
	ch_tag.add_theme_color_override("font_color", Color(0.45, 0.90, 0.98))
	exp_vb.add_child(ch_tag)

	_section_preview_title = Label.new()
	_section_preview_title.text = "Эмпирейский\nРассвет"
	_section_preview_title.add_theme_font_override("font", fb)
	_section_preview_title.add_theme_font_size_override("font_size", 32)
	_section_preview_title.add_theme_color_override("font_color", Color(0.95, 0.98, 1.0))
	exp_vb.add_child(_section_preview_title)

	_section_preview_desc = Label.new()
	_section_preview_desc.text = "Доступный уровень: %d из 100\nПройдено испытаний: %d\nРеликвий в инвентаре: %d шт.\n\nПотяните за нити судьбы и выберите раздел в доке снизу." % [
		clampi(TeamConfig.current_level_progress, 1, 100),
		TeamConfig.completed_levels.size(),
		TeamConfig.relic_inventory.size(),
	]
	_section_preview_desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_section_preview_desc.add_theme_font_override("font", fr)
	_section_preview_desc.add_theme_font_size_override("font_size", 13)
	_section_preview_desc.add_theme_color_override("font_color", Color(0.75, 0.84, 0.94))
	exp_vb.add_child(_section_preview_desc)

	var exp_sp := Control.new()
	exp_sp.size_flags_vertical = Control.SIZE_EXPAND_FILL
	exp_vb.add_child(exp_sp)

	var btn_play := Button.new()
	btn_play.text = "▶  НАЧАТЬ ЭКСПЕДИЦИЮ"
	btn_play.custom_minimum_size = Vector2(0, 62)
	btn_play.add_theme_font_override("font", fb)
	btn_play.add_theme_font_size_override("font_size", 16)
	btn_play.add_theme_color_override("font_color", Color(0.03, 0.08, 0.14))
	btn_play.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	var sb_p := StyleBoxFlat.new()
	sb_p.bg_color = Color(0.42, 0.88, 0.98, 0.96)
	sb_p.set_corner_radius_all(12)
	var sb_ph := sb_p.duplicate() as StyleBoxFlat
	sb_ph.bg_color = Color(0.62, 0.95, 1.0, 1.0)
	btn_play.add_theme_stylebox_override("normal", sb_p)
	btn_play.add_theme_stylebox_override("hover", sb_ph)
	btn_play.add_theme_stylebox_override("pressed", sb_ph)
	btn_play.pressed.connect(func(): _show_toast("Запуск уровня %d!" % clampi(TeamConfig.current_level_progress, 1, 100)))
	exp_vb.add_child(btn_play)

	# 4b) Витрина 4 карт отряда в центре
	var squad_hdr := Label.new()
	squad_hdr.text = "АКТИВНЫЙ ОТРЯД  •  ВИТРИНА"
	squad_hdr.position = Vector2(442, 162)
	squad_hdr.add_theme_font_override("font", fb)
	squad_hdr.add_theme_font_size_override("font_size", 12)
	squad_hdr.add_theme_color_override("font_color", Color(0.68, 0.86, 0.98, 0.85))
	add_child(squad_hdr)

	var squad_ids := ["musienko_light_devourer", "satomi", "naama_light_devourer", "dyad"]
	var squad_names := ["Мусиенко • ПС", "Сатоми", "Наама • ПС", "Диада"]
	for i in range(4):
		var card := _make_floating_hero_card(squad_ids[i], squad_names[i], i, fb, fr)
		card.position = Vector2(440 + i * 196, 198 + (i % 2) * 18)
		add_child(card)

	# 4c) Парящая карточка активного баннера справа
	var b_card := _make_glass_panel(Color(0.08, 0.07, 0.16, 0.72), Color(0.95, 0.78, 0.36, 0.55), 20)
	b_card.position = Vector2(1248, 152)
	b_card.size = Vector2(308, 560)
	add_child(b_card)

	var b_vb := VBoxContainer.new()
	b_vb.add_theme_constant_override("separation", 10)
	b_card.add_child(b_vb)

	var b_tag := Label.new()
	b_tag.text = "★ ИВЕНТОВЫЙ БАННЕР"
	b_tag.add_theme_font_override("font", fb)
	b_tag.add_theme_font_size_override("font_size", 11)
	b_tag.add_theme_color_override("font_color", Color(0.98, 0.82, 0.38))
	b_vb.add_child(b_tag)

	var b_img_box := PanelContainer.new()
	b_img_box.custom_minimum_size = Vector2(0, 340)
	var b_img_sb := StyleBoxFlat.new()
	b_img_sb.set_corner_radius_all(12)
	b_img_box.clip_children = CanvasItem.CLIP_CHILDREN_AND_DRAW
	b_img_box.add_theme_stylebox_override("panel", b_img_sb)
	b_vb.add_child(b_img_box)

	if ResourceLoader.exists("res://assets/characters/dyad.jpg"):
		var b_tr := TextureRect.new()
		b_tr.texture = load("res://assets/characters/dyad.jpg") as Texture2D
		b_tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		b_tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		b_tr.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		b_img_box.add_child(b_tr)

	var b_name := Label.new()
	b_name.text = "ДИАДА  ★★★★★+"
	b_name.add_theme_font_override("font", fb)
	b_name.add_theme_font_size_override("font_size", 18)
	b_name.add_theme_color_override("font_color", Color(0.98, 0.94, 0.84))
	b_vb.add_child(b_name)

	var b_sub := Label.new()
	b_sub.text = "Ветряной • Память\nСигна: «Танго спасителей мира»"
	b_sub.add_theme_font_override("font", fr)
	b_sub.add_theme_font_size_override("font_size", 12)
	b_sub.add_theme_color_override("font_color", Color(0.76, 0.80, 0.90))
	b_vb.add_child(b_sub)

	var b_go := _make_pill_btn("Перейти к круткам →", fb, Color(0.98, 0.82, 0.38))
	b_go.custom_minimum_size = Vector2(0, 42)
	b_go.pressed.connect(func(): _show_toast("Открыт ивентовый баннер: Диада"))
	b_vb.add_child(b_go)

	# 5. НИЖНИЙ ГОРИЗОНТАЛЬНЫЙ ДОК-БАР
	var dock := _make_glass_panel(Color(0.05, 0.08, 0.15, 0.78), Color(0.45, 0.86, 0.98, 0.25), 22)
	dock.position = Vector2(180, 778)
	dock.size = Vector2(1240, 86)
	add_child(dock)

	var dock_hb := HBoxContainer.new()
	dock_hb.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dock_hb.alignment = BoxContainer.ALIGNMENT_CENTER
	dock_hb.add_theme_constant_override("separation", 12)
	dock.add_child(dock_hb)

	var tabs := [
		{"name": "КАМПАНИЯ", "desc": "Глава X • Уровни 1–100\nДух Эмпирейцев • Доцева и Марко."},
		{"name": "ПЕРСОНАЖИ", "desc": "Полный ростер: 47 бойцов.\nПрокачка, следы, эйдолоны и реликвии."},
		{"name": "БАННЕРЫ", "desc": "Активная ротация: Диада, Айзек ПА,\nЮлия Доцева, Сицир + их конусы."},
		{"name": "ИСПЫТАНИЯ", "desc": "Зал воспоминаний, Чистый вымысел\nи Симуляция аномалий."},
		{"name": "СОБЫТИЯ", "desc": "Звёздная ассимиляция,\nКонфетная вечеринка и ежедневные награды."},
		{"name": "МАГАЗИН", "desc": "Обмен Нитей мнемы на Блеск Свечения\nи покупка персонажей / скинов."},
		{"name": "НАСТРОЙКИ", "desc": "Громкость, промокоды, сохранения\nи Админ-панель."},
	]
	for i in range(tabs.size()):
		var tb := _make_dock_tab(tabs[i]["name"], i == 0, fb)
		var idx := i
		var t_data: Dictionary = tabs[i]
		tb.pressed.connect(func():
			_set_active_dock(idx)
			_section_preview_title.text = String(t_data["name"])
			_section_preview_desc.text = String(t_data["desc"])
			_show_toast("Вкладка: %s" % String(t_data["name"]))
		)
		dock_hb.add_child(tb)
		_dock_buttons.append(tb)

	_toast_lbl = Label.new()
	_toast_lbl.position = Vector2(440, 728)
	_toast_lbl.custom_minimum_size = Vector2(760, 28)
	_toast_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_toast_lbl.add_theme_font_override("font", fr)
	_toast_lbl.add_theme_font_size_override("font_size", 14)
	_toast_lbl.add_theme_color_override("font_color", Color(0.55, 0.92, 1.0))
	_toast_lbl.modulate.a = 0.0
	add_child(_toast_lbl)


func _draw_astrolabe_sky() -> void:
	# Мерцающие звёзды
	for s in _stars:
		var alpha := 0.25 + 0.55 * (0.5 + 0.5 * sin(_time_acc * float(s["speed"]) + float(s["phase"])))
		_sky_layer.draw_circle(s["pos"], float(s["r"]), Color(0.80, 0.92, 1.0, alpha))

	# Медленно вращающаяся астролябия за карточками отряда
	var center := Vector2(820, 440)
	var a1 := _time_acc * 0.08
	var a2 := -_time_acc * 0.05
	_sky_layer.draw_arc(center, 270.0, 0.0, TAU, 96, Color(0.42, 0.86, 0.98, 0.14), 1.4)
	_sky_layer.draw_arc(center, 315.0, a1, a1 + 2.6, 64, Color(0.95, 0.80, 0.42, 0.18), 1.6)
	_sky_layer.draw_arc(center, 315.0, a1 + PI, a1 + PI + 2.2, 64, Color(0.95, 0.80, 0.42, 0.14), 1.2)
	_sky_layer.draw_arc(center, 370.0, a2, a2 + 4.4, 96, Color(0.45, 0.78, 1.0, 0.09), 1.0)
	# Орбитальная точка-планета
	var p1 := center + Vector2(cos(a1), sin(a1)) * 315.0
	_sky_layer.draw_circle(p1, 4.5, Color(0.98, 0.85, 0.48, 0.85))
	var p2 := center + Vector2(cos(a2), sin(a2)) * 270.0
	_sky_layer.draw_circle(p2, 3.5, Color(0.50, 0.92, 1.0, 0.85))


func _make_glass_panel(bg_col: Color, border_col: Color, radius: int) -> PanelContainer:
	var pc := PanelContainer.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg_col
	sb.border_color = border_col
	sb.set_border_width_all(1)
	sb.set_corner_radius_all(radius)
	sb.content_margin_left = 20
	sb.content_margin_right = 20
	sb.content_margin_top = 14
	sb.content_margin_bottom = 14
	pc.add_theme_stylebox_override("panel", sb)
	return pc


func _make_stat_chip(lbl: String, val: String, col: Color, fb: Font, fr: Font) -> VBoxContainer:
	var vb := VBoxContainer.new()
	vb.alignment = BoxContainer.ALIGNMENT_CENTER
	vb.add_theme_constant_override("separation", -2)
	var l1 := Label.new()
	l1.text = lbl
	l1.add_theme_font_override("font", fr)
	l1.add_theme_font_size_override("font_size", 9)
	l1.add_theme_color_override("font_color", Color(0.65, 0.76, 0.88))
	vb.add_child(l1)
	var l2 := Label.new()
	l2.text = val
	l2.add_theme_font_override("font", fb)
	l2.add_theme_font_size_override("font_size", 14)
	l2.add_theme_color_override("font_color", col)
	vb.add_child(l2)
	return vb


func _make_pill_btn(text: String, fb: Font, col: Color) -> Button:
	var b := Button.new()
	b.text = text
	b.add_theme_font_override("font", fb)
	b.add_theme_font_size_override("font_size", 12)
	b.add_theme_color_override("font_color", col)
	b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	var sb_n := StyleBoxFlat.new()
	sb_n.bg_color = Color(col.r, col.g, col.b, 0.10)
	sb_n.border_color = Color(col.r, col.g, col.b, 0.45)
	sb_n.set_border_width_all(1)
	sb_n.set_corner_radius_all(12)
	sb_n.content_margin_left = 14
	sb_n.content_margin_right = 14
	sb_n.content_margin_top = 6
	sb_n.content_margin_bottom = 6
	var sb_h := sb_n.duplicate() as StyleBoxFlat
	sb_h.bg_color = Color(col.r, col.g, col.b, 0.24)
	sb_h.border_color = col
	b.add_theme_stylebox_override("normal", sb_n)
	b.add_theme_stylebox_override("hover", sb_h)
	b.add_theme_stylebox_override("pressed", sb_h)
	return b


func _make_floating_hero_card(char_id: String, display_name: String, idx: int, fb: Font, fr: Font) -> PanelContainer:
	var pc := PanelContainer.new()
	pc.custom_minimum_size = Vector2(182, 470)
	var base_y := 198.0 + float((idx % 2) * 18)
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.06, 0.10, 0.18, 0.78)
	sb.border_color = Color(0.50, 0.88, 1.0, 0.30)
	sb.set_border_width_all(1)
	sb.set_corner_radius_all(16)
	pc.clip_children = CanvasItem.CLIP_CHILDREN_AND_DRAW
	pc.add_theme_stylebox_override("panel", sb)

	var path := "res://assets/characters/%s.jpg" % char_id
	if ResourceLoader.exists(path):
		var tr := TextureRect.new()
		tr.texture = load(path) as Texture2D
		tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		tr.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
		pc.add_child(tr)

	var grad := Gradient.new()
	grad.offsets = PackedFloat32Array([0.0, 0.55, 1.0])
	grad.colors = PackedColorArray([Color(0, 0, 0, 0.0), Color(0.03, 0.06, 0.12, 0.25), Color(0.03, 0.06, 0.12, 0.92)])
	var gt := GradientTexture2D.new()
	gt.gradient = grad
	gt.fill_from = Vector2(0.5, 0.0)
	gt.fill_to = Vector2(0.5, 1.0)
	var shade := TextureRect.new()
	shade.texture = gt
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pc.add_child(shade)

	var mc := MarginContainer.new()
	mc.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mc.add_theme_constant_override("margin_left", 14)
	mc.add_theme_constant_override("margin_bottom", 14)
	mc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pc.add_child(mc)

	var vb := VBoxContainer.new()
	vb.alignment = BoxContainer.ALIGNMENT_END
	vb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	mc.add_child(vb)

	var s_lbl := Label.new()
	s_lbl.text = "СЛОТ 0%d" % (idx + 1)
	s_lbl.add_theme_font_override("font", fr)
	s_lbl.add_theme_font_size_override("font_size", 10)
	s_lbl.add_theme_color_override("font_color", Color(0.48, 0.90, 0.98))
	vb.add_child(s_lbl)

	var n_lbl := Label.new()
	n_lbl.text = display_name
	n_lbl.add_theme_font_override("font", fb)
	n_lbl.add_theme_font_size_override("font_size", 15)
	n_lbl.add_theme_color_override("font_color", Color(0.96, 0.98, 1.0))
	vb.add_child(n_lbl)

	pc.mouse_entered.connect(func():
		create_tween().tween_property(pc, "position:y", base_y - 16.0, 0.18).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	)
	pc.mouse_exited.connect(func():
		create_tween().tween_property(pc, "position:y", base_y, 0.18).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	)
	return pc


func _make_dock_tab(text: String, active: bool, fb: Font) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(152, 54)
	b.add_theme_font_override("font", fb)
	b.add_theme_font_size_override("font_size", 13)
	b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_style_dock_tab(b, active)
	return b


func _style_dock_tab(b: Button, active: bool) -> void:
	var sb := StyleBoxFlat.new()
	sb.set_corner_radius_all(12)
	if active:
		sb.bg_color = Color(0.42, 0.88, 0.98, 0.22)
		sb.border_color = Color(0.48, 0.92, 1.0, 0.95)
		sb.border_width_bottom = 3
		b.add_theme_color_override("font_color", Color(0.94, 0.99, 1.0))
	else:
		sb.bg_color = Color(1.0, 1.0, 1.0, 0.03)
		sb.border_color = Color(1.0, 1.0, 1.0, 0.0)
		b.add_theme_color_override("font_color", Color(0.68, 0.78, 0.88))
	b.add_theme_stylebox_override("normal", sb)
	b.add_theme_stylebox_override("hover", sb)
	b.add_theme_stylebox_override("pressed", sb)


func _set_active_dock(idx: int) -> void:
	_active_dock_idx = idx
	for i in range(_dock_buttons.size()):
		_style_dock_tab(_dock_buttons[i], i == idx)


func _show_toast(msg: String) -> void:
	if _toast_lbl == null:
		return
	_toast_lbl.text = "✦ " + msg
	var tw := create_tween()
	tw.tween_property(_toast_lbl, "modulate:a", 1.0, 0.12)
	tw.tween_interval(1.9)
	tw.tween_property(_toast_lbl, "modulate:a", 0.0, 0.35)
