extends Control

## КОНЦЕПТ 1: «Обсидиановое Затмение» (Тёмный редакционный премиум в духе HSR / WuWa)
## Полностью интерактивный прототип (не затрагивает текущий main_menu.gd и сейв).

const BannerRot = preload("res://scripts/network/banner_rotation_manager.gd")

const SHOWCASE_HEROES: Array[Dictionary] = [
	{"id": "dyad", "name": "ДИАДА", "title": "Хранители небес • Память • Ветряной", "art": "res://assets/characters/dyad.jpg", "accent": Color(0.92, 0.75, 0.36)},
	{"id": "musienko_light_devourer", "name": "МУСИЕНКО • ПС", "title": "Пожиратели света • Разрушение • Ветряной", "art": "res://assets/characters/musienko_light_devourer.jpg", "accent": Color(0.95, 0.42, 0.34)},
	{"id": "naama_light_devourer", "name": "НААМА • ПС", "title": "Пожиратели света • Гармония • Ледяной", "art": "res://assets/characters/naama_light_devourer.jpg", "accent": Color(0.45, 0.80, 1.0)},
	{"id": "rimes_ascension", "name": "РАЙМС • ВОСХОЖДЕНИЕ", "title": "Эмпирейцы • Память • Квантовый", "art": "res://assets/characters/rimes_ascension.jpg", "accent": Color(0.76, 0.56, 1.0)},
	{"id": "katarina", "name": "КАТАРИНА", "title": "Эмпирейцы • Небытие • Физический", "art": "res://assets/characters/katarina.jpg", "accent": Color(0.90, 0.32, 0.40)},
]

var _showcase_idx: int = 0
var _hero_art: TextureRect = null
var _hero_name_lbl: Label = null
var _hero_sub_lbl: Label = null
var _hero_accent_bar: ColorRect = null
var _hero_dots: Array[Button] = []
var _toast_lbl: Label = null
var _active_accent: Color = Color(0.92, 0.75, 0.36)
var _nav_buttons: Array[Button] = []
var _time_acc: float = 0.0
var _base_art_pos: Vector2 = Vector2.ZERO
var _bg_decor: Control = null


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_build_ui()
	_apply_showcase(0, false)


func _process(delta: float) -> void:
	_time_acc += delta
	if _hero_art != null:
		var m := get_viewport().get_mouse_position() / maxf(get_viewport_rect().size.x, 1.0)
		var drift := Vector2(sin(_time_acc * 0.45) * 6.0, cos(_time_acc * 0.35) * 4.0)
		var parallax := (Vector2(0.5, 0.5) - m) * 14.0
		_hero_art.position = _hero_art.position.lerp(_base_art_pos + drift + parallax, delta * 3.0)
	if _bg_decor != null:
		_bg_decor.queue_redraw()


func _make_font(bold: bool = false) -> Font:
	var p := "res://assets/fonts/NotoSans-Bold.ttf" if bold else "res://assets/fonts/NotoSans-Regular.ttf"
	return load(p) as Font


func _build_ui() -> void:
	var font_bold := _make_font(true)
	var font_reg := _make_font(false)

	# 1. Глубокий обсидиановый фон
	var bg := ColorRect.new()
	bg.color = Color(0.035, 0.038, 0.052, 1.0)
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(bg)

	# 2. Полноэкранный арт персонажа справа (живая витрина)
	_hero_art = TextureRect.new()
	_hero_art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_hero_art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	_hero_art.position = Vector2(380, -20)
	_hero_art.size = Vector2(1260, 940)
	_hero_art.modulate = Color(0.95, 0.94, 0.92, 0.92)
	_base_art_pos = _hero_art.position
	add_child(_hero_art)

	# 3. Градиентная виньетка (чтобы текст слева был идеально читаемым)
	var grad := Gradient.new()
	grad.offsets = PackedFloat32Array([0.0, 0.30, 0.58, 1.0])
	grad.colors = PackedColorArray([
		Color(0.035, 0.038, 0.052, 0.99),
		Color(0.035, 0.038, 0.052, 0.92),
		Color(0.035, 0.038, 0.052, 0.35),
		Color(0.035, 0.038, 0.052, 0.12),
	])
	var gtex := GradientTexture2D.new()
	gtex.gradient = grad
	gtex.fill_from = Vector2(0.0, 0.5)
	gtex.fill_to = Vector2(1.0, 0.5)
	var vig_left := TextureRect.new()
	vig_left.texture = gtex
	vig_left.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	vig_left.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(vig_left)

	# Нижний мягкий градиент под док-панель
	var bgrad := Gradient.new()
	bgrad.offsets = PackedFloat32Array([0.0, 0.72, 1.0])
	bgrad.colors = PackedColorArray([
		Color(0.025, 0.028, 0.04, 0.0),
		Color(0.025, 0.028, 0.04, 0.35),
		Color(0.025, 0.028, 0.04, 0.94),
	])
	var bgtex := GradientTexture2D.new()
	bgtex.gradient = bgrad
	bgtex.fill_from = Vector2(0.5, 0.0)
	bgtex.fill_to = Vector2(0.5, 1.0)
	var vig_bot := TextureRect.new()
	vig_bot.texture = bgtex
	vig_bot.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	vig_bot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(vig_bot)

	# 4. Архитектурные диагональные линии и акценты (_draw)
	_bg_decor = Control.new()
	_bg_decor.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_bg_decor.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_bg_decor.draw.connect(_draw_editorial_lines)
	add_child(_bg_decor)

	# 5. ВЕРХНЯЯ ПАНЕЛЬ (Парящая, без коробки)
	var top_bar := HBoxContainer.new()
	top_bar.position = Vector2(48, 28)
	top_bar.size = Vector2(1504, 52)
	top_bar.add_theme_constant_override("separation", 14)
	add_child(top_bar)

	var brand_box := VBoxContainer.new()
	brand_box.add_theme_constant_override("separation", -2)
	top_bar.add_child(brand_box)

	var logo := Label.new()
	logo.text = "VOID OF OBLIVION"
	logo.add_theme_font_override("font", font_bold)
	logo.add_theme_font_size_override("font_size", 24)
	logo.add_theme_color_override("font_color", Color(0.97, 0.94, 0.88))
	brand_box.add_child(logo)

	var tagline := Label.new()
	tagline.text = "КОНЦЕПТ I  •  ОБСИДИАНОВОЕ ЗАТМЕНИЕ"
	tagline.add_theme_font_override("font", font_reg)
	tagline.add_theme_font_size_override("font_size", 11)
	tagline.add_theme_color_override("font_color", Color(0.88, 0.72, 0.36, 0.9))
	brand_box.add_child(tagline)

	var sp := Control.new()
	sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top_bar.add_child(sp)

	# Капсулы валют из реального TeamConfig
	top_bar.add_child(_make_currency_pill("Монеты", "%d" % TeamConfig.coins, Color(0.95, 0.78, 0.36), font_bold, font_reg))
	top_bar.add_child(_make_currency_pill("Нити мнемы", "%d" % TeamConfig.mnema_threads, Color(0.45, 0.84, 1.0), font_bold, font_reg))
	top_bar.add_child(_make_currency_pill("Блеск", "%d" % TeamConfig.shine, Color(0.96, 0.62, 0.92), font_bold, font_reg))

	# Кнопка переключения на Концепт 2
	var btn_swap := _make_ghost_button("⇄ Концепт II", font_bold, Color(0.55, 0.88, 1.0))
	btn_swap.pressed.connect(func():
		get_tree().change_scene_to_file("res://scenes/ui_concepts/concept_celestial_atlas.tscn")
	)
	top_bar.add_child(btn_swap)

	var btn_back := _make_ghost_button("↩ В игру", font_bold, Color(0.92, 0.90, 0.85))
	btn_back.pressed.connect(func():
		get_tree().change_scene_to_file("res://scenes/main_menu/main_menu.tscn")
	)
	top_bar.add_child(btn_back)

	# 6. ЛЕВАЯ КОЛОНКА НАВИГАЦИИ (Асимметричный editorial-список)
	var left_col := VBoxContainer.new()
	left_col.position = Vector2(56, 138)
	left_col.custom_minimum_size = Vector2(390, 0)
	left_col.add_theme_constant_override("separation", 10)
	add_child(left_col)

	# Главная CTA-плитка: ЭКСПЕДИЦИЯ / КАМПАНИЯ
	var play_card := _make_primary_cta(
		"ЭКСПЕДИЦИЯ",
		"Глава X • Уровень %d / 100" % clampi(TeamConfig.current_level_progress, 1, 100),
		float(clampi(TeamConfig.current_level_progress, 1, 100)) / 100.0,
		font_bold, font_reg
	)
	left_col.add_child(play_card)

	var sep_gap := Control.new()
	sep_gap.custom_minimum_size = Vector2(0, 10)
	left_col.add_child(sep_gap)

	var nav_items := [
		{"title": "БАННЕРЫ", "sub": "Активна ротация • ДИАДА", "badge": "NEW", "col": Color(0.95, 0.76, 0.34)},
		{"title": "ПЕРСОНАЖИ", "sub": "Ростер • 47 бойцов", "badge": "", "col": Color(0.88, 0.90, 0.95)},
		{"title": "ОТРЯД", "sub": "Сборка, конусы, эйдолоны", "badge": "", "col": Color(0.88, 0.90, 0.95)},
		{"title": "РЕЛИКВИИ", "sub": "Инвентарь • %d шт." % TeamConfig.relic_inventory.size(), "badge": "", "col": Color(0.88, 0.90, 0.95)},
		{"title": "ИСПЫТАНИЯ", "sub": "Зал воспоминаний и Вымысел", "badge": "", "col": Color(0.75, 0.65, 1.0)},
		{"title": "СОБЫТИЯ", "sub": "Звёздная ассимиляция • Ивенты", "badge": "!", "col": Color(1.0, 0.50, 0.45)},
		{"title": "МАГАЗИН", "sub": "Обмен Нитей и Блеска", "badge": "", "col": Color(0.55, 0.85, 0.98)},
	]
	for item in nav_items:
		var nb := _make_editorial_nav_row(item, font_bold, font_reg)
		left_col.add_child(nb)
		_nav_buttons.append(nb)

	# 7. ПРАВЫЙ НИЖНИЙ ПОДПИСЬ-БЛОК ПЕРСОНАЖА ВИТРИНЫ + ПЕРЕКЛЮЧАТЕЛЬ ГЕРОЕВ
	var hero_info := VBoxContainer.new()
	hero_info.position = Vector2(980, 628)
	hero_info.custom_minimum_size = Vector2(560, 0)
	hero_info.add_theme_constant_override("separation", 6)
	add_child(hero_info)

	_hero_accent_bar = ColorRect.new()
	_hero_accent_bar.custom_minimum_size = Vector2(68, 3)
	_hero_accent_bar.size_flags_horizontal = Control.SIZE_SHRINK_END
	_hero_accent_bar.color = _active_accent
	hero_info.add_child(_hero_accent_bar)

	_hero_name_lbl = Label.new()
	_hero_name_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_hero_name_lbl.add_theme_font_override("font", font_bold)
	_hero_name_lbl.add_theme_font_size_override("font_size", 42)
	_hero_name_lbl.add_theme_color_override("font_color", Color(0.98, 0.96, 0.92))
	hero_info.add_child(_hero_name_lbl)

	_hero_sub_lbl = Label.new()
	_hero_sub_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_hero_sub_lbl.add_theme_font_override("font", font_reg)
	_hero_sub_lbl.add_theme_font_size_override("font_size", 14)
	_hero_sub_lbl.add_theme_color_override("font_color", Color(0.84, 0.84, 0.88, 0.9))
	hero_info.add_child(_hero_sub_lbl)

	var dots_row := HBoxContainer.new()
	dots_row.alignment = BoxContainer.ALIGNMENT_END
	dots_row.add_theme_constant_override("separation", 8)
	hero_info.add_child(dots_row)

	for i in range(SHOWCASE_HEROES.size()):
		var db := Button.new()
		db.custom_minimum_size = Vector2(30, 8)
		db.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		var idx := i
		db.pressed.connect(func(): _apply_showcase(idx, true))
		dots_row.add_child(db)
		_hero_dots.append(db)

	# 8. НИЖНЯЯ ДОК-ПАНЕЛЬ (Отряд + утилиты)
	var bottom_bar := HBoxContainer.new()
	bottom_bar.position = Vector2(56, 788)
	bottom_bar.size = Vector2(1488, 84)
	bottom_bar.add_theme_constant_override("separation", 18)
	add_child(bottom_bar)

	var squad_lbl := Label.new()
	squad_lbl.text = "ТЕКУЩИЙ\nОТРЯД"
	squad_lbl.add_theme_font_override("font", font_bold)
	squad_lbl.add_theme_font_size_override("font_size", 11)
	squad_lbl.add_theme_color_override("font_color", Color(0.85, 0.72, 0.42))
	squad_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	bottom_bar.add_child(squad_lbl)

	var squad_row := HBoxContainer.new()
	squad_row.add_theme_constant_override("separation", 10)
	bottom_bar.add_child(squad_row)

	var preview_ids := ["musienko_light_devourer", "satomi", "naama_light_devourer", "dyad"]
	if not TeamConfig.team_members.is_empty():
		var tmp_ids: Array[String] = []
		for m in TeamConfig.team_members:
			if m is Dictionary and m.has("id") and String(m["id"]) != "":
				tmp_ids.append(String(m["id"]))
		if tmp_ids.size() >= 1:
			preview_ids = tmp_ids
	for i in range(4):
		var cid: String = String(preview_ids[i]) if i < preview_ids.size() else ""
		squad_row.add_child(_make_squad_chip(cid, i, font_bold))

	var bsp := Control.new()
	bsp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bottom_bar.add_child(bsp)

	for u_txt in ["Промокод", "Помощь", "Настройки", "Админ-панель", "Сохранить"]:
		var ub := _make_ghost_button(u_txt, font_reg, Color(0.84, 0.84, 0.88))
		var t_copy: String = String(u_txt)
		ub.pressed.connect(func(): _show_toast("Открыт раздел: %s (интерактивный макет)" % t_copy))
		bottom_bar.add_child(ub)

	# 9. Уведомление-тост для кликов
	_toast_lbl = Label.new()
	_toast_lbl.position = Vector2(56, 742)
	_toast_lbl.add_theme_font_override("font", font_reg)
	_toast_lbl.add_theme_font_size_override("font_size", 14)
	_toast_lbl.add_theme_color_override("font_color", Color(0.95, 0.82, 0.45))
	_toast_lbl.modulate.a = 0.0
	add_child(_toast_lbl)


func _draw_editorial_lines() -> void:
	# Тонкая золотая вертикальная ось слева
	_bg_decor.draw_line(Vector2(36, 30), Vector2(36, 868), Color(_active_accent.r, _active_accent.g, _active_accent.b, 0.35), 1.5)
	# Горизонтальная линия под верхним баром
	_bg_decor.draw_line(Vector2(48, 96), Vector2(1552, 96), Color(1.0, 1.0, 1.0, 0.09), 1.0)
	# Тонкое декоративное кольцо-прицел справа за портретом
	_bg_decor.draw_arc(Vector2(1180, 420), 340.0 + sin(_time_acc * 0.5) * 4.0, -0.4, 2.2, 64, Color(_active_accent.r, _active_accent.g, _active_accent.b, 0.16), 1.2)
	_bg_decor.draw_arc(Vector2(1180, 420), 356.0, 1.8, 3.6, 48, Color(1.0, 1.0, 1.0, 0.06), 1.0)
	# Диагональный росчерк в углу
	_bg_decor.draw_line(Vector2(48, 772), Vector2(1552, 772), Color(1.0, 1.0, 1.0, 0.09), 1.0)


func _apply_showcase(idx: int, animate: bool) -> void:
	_showcase_idx = clampi(idx, 0, SHOWCASE_HEROES.size() - 1)
	var data: Dictionary = SHOWCASE_HEROES[_showcase_idx]
	_active_accent = data["accent"]

	var tex := load(String(data["art"])) as Texture2D
	if animate:
		var tw := create_tween().set_parallel(true)
		tw.tween_property(_hero_art, "modulate:a", 0.0, 0.16)
		tw.tween_property(_hero_name_lbl, "modulate:a", 0.0, 0.14)
		tw.chain().tween_callback(func():
			_hero_art.texture = tex
			_hero_name_lbl.text = String(data["name"])
			_hero_sub_lbl.text = String(data["title"])
			_hero_accent_bar.color = _active_accent
		)
		var tw2 := tw.chain().set_parallel(true)
		tw2.tween_property(_hero_art, "modulate:a", 0.92, 0.30)
		tw2.tween_property(_hero_name_lbl, "modulate:a", 1.0, 0.28)
	else:
		_hero_art.texture = tex
		_hero_name_lbl.text = String(data["name"])
		_hero_sub_lbl.text = String(data["title"])
		_hero_accent_bar.color = _active_accent

	for i in range(_hero_dots.size()):
		var sb := StyleBoxFlat.new()
		sb.set_corner_radius_all(3)
		if i == _showcase_idx:
			sb.bg_color = _active_accent
			_hero_dots[i].custom_minimum_size = Vector2(44, 6)
		else:
			sb.bg_color = Color(1.0, 1.0, 1.0, 0.25)
			_hero_dots[i].custom_minimum_size = Vector2(22, 6)
		_hero_dots[i].add_theme_stylebox_override("normal", sb)
		_hero_dots[i].add_theme_stylebox_override("hover", sb)
		_hero_dots[i].add_theme_stylebox_override("pressed", sb)


func _make_currency_pill(lbl_name: String, val: String, col: Color, fb: Font, fr: Font) -> PanelContainer:
	var pc := PanelContainer.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.08, 0.085, 0.11, 0.72)
	sb.border_color = Color(col.r, col.g, col.b, 0.38)
	sb.set_border_width_all(1)
	sb.set_corner_radius_all(18)
	sb.content_margin_left = 14
	sb.content_margin_right = 14
	sb.content_margin_top = 6
	sb.content_margin_bottom = 6
	pc.add_theme_stylebox_override("panel", sb)

	var hb := HBoxContainer.new()
	hb.add_theme_constant_override("separation", 8)
	pc.add_child(hb)

	var dot := ColorRect.new()
	dot.custom_minimum_size = Vector2(8, 8)
	dot.color = col
	dot.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	hb.add_child(dot)

	var n_l := Label.new()
	n_l.text = lbl_name
	n_l.add_theme_font_override("font", fr)
	n_l.add_theme_font_size_override("font_size", 11)
	n_l.add_theme_color_override("font_color", Color(0.76, 0.76, 0.80))
	hb.add_child(n_l)

	var v_l := Label.new()
	v_l.text = val
	v_l.add_theme_font_override("font", fb)
	v_l.add_theme_font_size_override("font_size", 14)
	v_l.add_theme_color_override("font_color", Color(0.98, 0.96, 0.92))
	hb.add_child(v_l)
	return pc


func _make_ghost_button(text: String, font: Font, col: Color) -> Button:
	var b := Button.new()
	b.text = text
	b.add_theme_font_override("font", font)
	b.add_theme_font_size_override("font_size", 13)
	b.add_theme_color_override("font_color", col)
	b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	var sb_n := StyleBoxFlat.new()
	sb_n.bg_color = Color(1.0, 1.0, 1.0, 0.04)
	sb_n.border_color = Color(1.0, 1.0, 1.0, 0.16)
	sb_n.set_border_width_all(1)
	sb_n.set_corner_radius_all(6)
	sb_n.content_margin_left = 14
	sb_n.content_margin_right = 14
	sb_n.content_margin_top = 8
	sb_n.content_margin_bottom = 8
	var sb_h := sb_n.duplicate() as StyleBoxFlat
	sb_h.bg_color = Color(col.r, col.g, col.b, 0.14)
	sb_h.border_color = Color(col.r, col.g, col.b, 0.75)
	b.add_theme_stylebox_override("normal", sb_n)
	b.add_theme_stylebox_override("hover", sb_h)
	b.add_theme_stylebox_override("pressed", sb_h)
	return b


func _make_primary_cta(title: String, sub: String, progress: float, fb: Font, fr: Font) -> Button:
	var b := Button.new()
	b.custom_minimum_size = Vector2(390, 108)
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

	var vb := VBoxContainer.new()
	vb.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	vb.add_theme_constant_override("separation", 4)
	vb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vb.alignment = BoxContainer.ALIGNMENT_CENTER
	var mc := MarginContainer.new()
	mc.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mc.add_theme_constant_override("margin_left", 28)
	mc.add_theme_constant_override("margin_right", 28)
	mc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	mc.add_child(vb)
	b.add_child(mc)

	var tl := Label.new()
	tl.text = title
	tl.add_theme_font_override("font", fb)
	tl.add_theme_font_size_override("font_size", 28)
	tl.add_theme_color_override("font_color", Color(0.06, 0.05, 0.04))
	vb.add_child(tl)

	var sl := Label.new()
	sl.text = sub
	sl.add_theme_font_override("font", fr)
	sl.add_theme_font_size_override("font_size", 13)
	sl.add_theme_color_override("font_color", Color(0.18, 0.14, 0.06))
	vb.add_child(sl)

	var bar_bg := ColorRect.new()
	bar_bg.custom_minimum_size = Vector2(300, 4)
	bar_bg.color = Color(0.06, 0.05, 0.04, 0.25)
	vb.add_child(bar_bg)
	var bar_fg := ColorRect.new()
	bar_fg.size = Vector2(300.0 * clampf(progress, 0.05, 1.0), 4)
	bar_fg.color = Color(0.08, 0.06, 0.04, 0.90)
	bar_bg.add_child(bar_fg)

	b.mouse_entered.connect(func():
		create_tween().tween_property(b, "position:x", 10.0, 0.14)
	)
	b.mouse_exited.connect(func():
		create_tween().tween_property(b, "position:x", 0.0, 0.14)
	)
	b.pressed.connect(func(): _show_toast("Запуск: %s (%s)" % [title, sub]))
	return b


func _make_editorial_nav_row(item: Dictionary, fb: Font, fr: Font) -> Button:
	var b := Button.new()
	b.custom_minimum_size = Vector2(390, 62)
	b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	var sb_n := StyleBoxFlat.new()
	sb_n.bg_color = Color(0.08, 0.09, 0.12, 0.50)
	sb_n.border_color = Color(1.0, 1.0, 1.0, 0.08)
	sb_n.border_width_left = 3
	sb_n.border_width_bottom = 1
	sb_n.set_corner_radius_all(3)
	var col: Color = item["col"]
	var sb_h := sb_n.duplicate() as StyleBoxFlat
	sb_h.bg_color = Color(col.r, col.g, col.b, 0.13)
	sb_h.border_color = col
	b.add_theme_stylebox_override("normal", sb_n)
	b.add_theme_stylebox_override("hover", sb_h)
	b.add_theme_stylebox_override("pressed", sb_h)

	var hb := HBoxContainer.new()
	hb.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	hb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hb.alignment = BoxContainer.ALIGNMENT_CENTER
	var mc := MarginContainer.new()
	mc.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mc.add_theme_constant_override("margin_left", 20)
	mc.add_theme_constant_override("margin_right", 18)
	mc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	mc.add_child(hb)
	b.add_child(mc)

	var vb := VBoxContainer.new()
	vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vb.add_theme_constant_override("separation", 1)
	vb.alignment = BoxContainer.ALIGNMENT_CENTER
	hb.add_child(vb)

	var tl := Label.new()
	tl.text = String(item["title"])
	tl.add_theme_font_override("font", fb)
	tl.add_theme_font_size_override("font_size", 17)
	tl.add_theme_color_override("font_color", Color(0.96, 0.95, 0.92))
	vb.add_child(tl)

	var sl := Label.new()
	sl.text = String(item["sub"])
	sl.add_theme_font_override("font", fr)
	sl.add_theme_font_size_override("font_size", 11)
	sl.add_theme_color_override("font_color", Color(0.70, 0.72, 0.78))
	vb.add_child(sl)

	var badge_str := String(item["badge"])
	if badge_str != "":
		var bl := Label.new()
		bl.text = badge_str
		bl.add_theme_font_override("font", fb)
		bl.add_theme_font_size_override("font_size", 11)
		bl.add_theme_color_override("font_color", col)
		hb.add_child(bl)

	b.mouse_entered.connect(func():
		create_tween().tween_property(b, "position:x", 12.0, 0.14)
	)
	b.mouse_exited.connect(func():
		create_tween().tween_property(b, "position:x", 0.0, 0.14)
	)
	var t_name := String(item["title"])
	b.pressed.connect(func(): _show_toast("Переход в раздел: %s" % t_name))
	return b


func _make_squad_chip(char_id: String, idx: int, fb: Font) -> PanelContainer:
	var pc := PanelContainer.new()
	pc.custom_minimum_size = Vector2(72, 72)
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.10, 0.11, 0.15, 0.85)
	sb.border_color = Color(_active_accent.r, _active_accent.g, _active_accent.b, 0.45)
	sb.set_border_width_all(1)
	sb.set_corner_radius_all(8)
	pc.clip_children = CanvasItem.CLIP_CHILDREN_AND_DRAW
	pc.add_theme_stylebox_override("panel", sb)

	var art_path := "res://assets/characters/%s.jpg" % char_id
	if char_id != "" and ResourceLoader.exists(art_path):
		var tr := TextureRect.new()
		tr.texture = load(art_path) as Texture2D
		tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		tr.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		pc.add_child(tr)
	else:
		var l := Label.new()
		l.text = str(idx + 1)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		l.add_theme_font_override("font", fb)
		l.add_theme_color_override("font_color", Color(0.55, 0.58, 0.65))
		pc.add_child(l)
	return pc


func _show_toast(msg: String) -> void:
	if _toast_lbl == null:
		return
	_toast_lbl.text = "✦ " + msg
	var tw := create_tween()
	tw.tween_property(_toast_lbl, "modulate:a", 1.0, 0.12)
	tw.tween_interval(2.0)
	tw.tween_property(_toast_lbl, "modulate:a", 0.0, 0.35)
