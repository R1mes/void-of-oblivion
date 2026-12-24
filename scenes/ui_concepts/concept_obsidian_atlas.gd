extends Control

## ГИБРИДНЫЙ ДИНАМИЧЕСКИЙ КОНЦЕПТ: «ОБСИДИАНОВЫЙ АТЛАС»
## Точно соответствует реальной структуре игры (main_menu.gd):
##   - Хаб: editorial-элементы «Обсидианового Затмения» + 4 чистые карточки активного отряда
##     (без шатания, плавно поднимаются при наведении как в «Звёздном Атласе»; без сплеш-арта — имя + значок элемента).
##   - Персонажи (сборки): список открытых + 6 вкладок сборки.
##   - Баннеры (Гача): 2 окна (4 ивентовых перса / 4 сигнатурных конуса), без стандарта, 1 Блеск Свечения / крутка.
##   - Инвентарь: строго 3 вкладки (Персонажи, Световые конусы, Реликвии).
##   - Добыча реликвий: реальные Пещеры коррозии (9) и Планарные украшения (5) из RelicSystem.
##   - Экран загрузки: анимированная астролябия и прогресс 0→100%.

const UIStyle = preload("res://scenes/ui_concepts/obsidian_atlas/ui_style.gd")
const ScreenCharacters = preload("res://scenes/ui_concepts/obsidian_atlas/screen_characters.gd")
const ScreenBanners = preload("res://scenes/ui_concepts/obsidian_atlas/screen_banners.gd")
const ScreenInventory = preload("res://scenes/ui_concepts/obsidian_atlas/screen_inventory.gd")
const ScreenRelics = preload("res://scenes/ui_concepts/obsidian_atlas/screen_relics.gd")

const LOADING_TIPS: Array[String] = [
	"Совет: Псевдостойкость накладывается при пробитии врага и принимает урон любого элемента.",
	"Факт: Духи Памяти получают командные баффы, щиты и лечение наравне с основными бойцами.",
	"Тактика: Против Берсерков Эмпирейцев выгоднее пробивать уязвимость, чем снимать дебаффы по одному.",
]

var _time_acc: float = 0.0
var _bg_decor: Control = null
var _hub_screen: Control = null
var _characters_screen: Control = null
var _banners_screen: Control = null
var _inventory_screen: Control = null
var _relics_screen: Control = null
var _loading_overlay: Control = null
var _loading_decor: Control = null
var _loading_fill: ColorRect = null
var _loading_pct: Label = null
var _loading_tip: Label = null
var _loading_active: bool = false
var _loading_progress: float = 0.0
var _tab_buttons: Dictionary = {}
var _squad_heroes: Array[Dictionary] = []
var _toast_lbl: Label = null
var _active_tab: String = "hub"


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_squad_heroes = _resolve_active_squad()
	_build_shell()
	_build_hub()
	_build_subscreens()
	_build_loading_overlay()
	_switch_tab("hub")


func _resolve_active_squad() -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	var source: Array = TeamConfig.team_members if not TeamConfig.team_members.is_empty() else TeamConfig.last_used_team
	for m in source:
		if result.size() >= 4:
			break
		if m is Dictionary and String(m.get("id", "")) != "":
			var cid := String(m["id"])
			var cdata := CharacterRegistry.get_character(cid)
			result.append({
				"id": cid,
				"name": String(cdata.get("name", m.get("name", cid))),
				"element": int(cdata.get("element", 0)),
				"path_name": CharacterRegistry.get_path_name(int(cdata.get("path", 0))) if not cdata.is_empty() else "",
			})

	if result.is_empty():
		var fallback_ids: Array[String] = ["vika", "marina", "sara", "arseniy"]
		for cid in fallback_ids:
			var cdata := CharacterRegistry.get_character(cid)
			result.append({
				"id": cid,
				"name": String(cdata.get("name", cid)),
				"element": int(cdata.get("element", 0)),
				"path_name": CharacterRegistry.get_path_name(int(cdata.get("path", 0))) if not cdata.is_empty() else "",
			})
	return result


func _process(delta: float) -> void:
	_time_acc += delta
	if _bg_decor != null:
		_bg_decor.queue_redraw()
	if _loading_active:
		_loading_progress = minf(_loading_progress + delta * 0.44, 1.0)
		_loading_fill.size.x = 680.0 * _loading_progress
		_loading_pct.text = "%d%%" % int(round(_loading_progress * 100.0))
		if _loading_decor != null:
			_loading_decor.queue_redraw()
		if _loading_progress >= 1.0:
			_finish_loading()


func _build_shell() -> void:
	var fb := UIStyle.get_font(true)
	var fr := UIStyle.get_font(false)

	var bg := ColorRect.new()
	bg.color = UIStyle.BG_OBSIDIAN
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(bg)

	var bg_art := TextureRect.new()
	if ResourceLoader.exists("res://assets/backgrounds/velzebul_bg1.jpg"):
		bg_art.texture = load("res://assets/backgrounds/velzebul_bg1.jpg") as Texture2D
	bg_art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg_art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	bg_art.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg_art.modulate = Color(0.28, 0.30, 0.40, 0.42)
	add_child(bg_art)

	var grad := Gradient.new()
	grad.offsets = PackedFloat32Array([0.0, 0.34, 0.72, 1.0])
	grad.colors = PackedColorArray([
		Color(0.030, 0.034, 0.050, 0.96),
		Color(0.030, 0.034, 0.050, 0.74),
		Color(0.030, 0.034, 0.050, 0.38),
		Color(0.030, 0.034, 0.050, 0.68),
	])
	var gt := GradientTexture2D.new()
	gt.gradient = grad
	gt.fill_from = Vector2(0.0, 0.5)
	gt.fill_to = Vector2(1.0, 0.5)
	var vig := TextureRect.new()
	vig.texture = gt
	vig.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	vig.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(vig)

	_bg_decor = Control.new()
	_bg_decor.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_bg_decor.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_bg_decor.draw.connect(_draw_backdrop_decor)
	add_child(_bg_decor)

	# Верхняя парящая панель
	var top := HBoxContainer.new()
	top.position = Vector2(54, 24)
	top.size = Vector2(1492, 54)
	top.add_theme_constant_override("separation", 8)
	add_child(top)

	var brand := VBoxContainer.new()
	brand.add_theme_constant_override("separation", -3)
	top.add_child(brand)

	var logo := Label.new()
	logo.text = "VOID OF OBLIVION"
	logo.add_theme_font_override("font", fb)
	logo.add_theme_font_size_override("font_size", 21)
	logo.add_theme_color_override("font_color", UIStyle.TEXT_LIGHT)
	brand.add_child(logo)

	var tag := Label.new()
	tag.text = "КОНЦЕПТ  •  ОБСИДИАНОВЫЙ АТЛАС"
	tag.add_theme_font_override("font", fr)
	tag.add_theme_font_size_override("font_size", 10)
	tag.add_theme_color_override("font_color", UIStyle.GOLD)
	brand.add_child(tag)

	var gap1 := Control.new()
	gap1.custom_minimum_size = Vector2(12, 0)
	top.add_child(gap1)

	var tabs := [
		{"id": "hub", "label": "Хаб"},
		{"id": "characters", "label": "Персонажи"},
		{"id": "banners", "label": "Гача"},
		{"id": "inventory", "label": "Инвентарь"},
		{"id": "relics", "label": "Добыча реликвий"},
	]
	for t in tabs:
		var tb := UIStyle.make_ghost_button(String(t["label"]), fb, UIStyle.GOLD, false)
		var tid := String(t["id"])
		tb.pressed.connect(func(): _switch_tab(tid))
		top.add_child(tb)
		_tab_buttons[tid] = tb

	var btn_load := UIStyle.make_ghost_button("▶ Загрузка", fb, UIStyle.ICE, false)
	btn_load.pressed.connect(func(): _play_loading())
	top.add_child(btn_load)

	var sp := Control.new()
	sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(sp)

	top.add_child(UIStyle.make_currency_pill("Монеты", "%d" % TeamConfig.coins, UIStyle.GOLD, fb, fr))
	top.add_child(UIStyle.make_currency_pill("Нити", "%d" % TeamConfig.mnema_threads, UIStyle.ICE, fb, fr))
	top.add_child(UIStyle.make_currency_pill("Блеск", "%d" % TeamConfig.shine, Color(0.96, 0.62, 0.92), fb, fr))

	var btn_back := UIStyle.make_ghost_button("↩ В игру", fb, UIStyle.TEXT_LIGHT, false)
	btn_back.pressed.connect(func():
		get_tree().change_scene_to_file("res://scenes/main_menu/main_menu.tscn")
	)
	top.add_child(btn_back)

	_toast_lbl = Label.new()
	_toast_lbl.position = Vector2(54, 864)
	_toast_lbl.z_index = 40
	_toast_lbl.add_theme_font_override("font", fr)
	_toast_lbl.add_theme_font_size_override("font_size", 13)
	_toast_lbl.add_theme_color_override("font_color", UIStyle.GOLD)
	_toast_lbl.modulate.a = 0.0
	add_child(_toast_lbl)


func _build_hub() -> void:
	var fb := UIStyle.get_font(true)
	var fr := UIStyle.get_font(false)

	_hub_screen = Control.new()
	_hub_screen.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_hub_screen.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_hub_screen)

	# Левая колонка Обсидиана с РЕАЛЬНЫМИ разделами main_menu.gd
	var left := VBoxContainer.new()
	left.position = Vector2(54, 120)
	left.custom_minimum_size = Vector2(390, 0)
	left.add_theme_constant_override("separation", 8)
	_hub_screen.add_child(left)

	var lvl := clampi(TeamConfig.current_level_progress, 1, 100)
	var play_btn := UIStyle.make_primary_cta("УРОВНИ", "Глава X • Уровень %d / 100" % lvl, float(lvl) / 100.0, fb, fr, 390.0, 96.0)
	play_btn.pressed.connect(func(): _show_toast("Экспедиции • Уровень %d (концепт)" % lvl))
	play_btn.mouse_entered.connect(func(): create_tween().tween_property(play_btn, "position:x", 8.0, 0.14))
	play_btn.mouse_exited.connect(func(): create_tween().tween_property(play_btn, "position:x", 0.0, 0.14))
	left.add_child(play_btn)

	var nav := [
		{"title": "ПЕРСОНАЖИ", "sub": "Сборки, конусы, реликвии и эйдолоны", "badge": "", "col": UIStyle.GOLD, "tab": "characters"},
		{"title": "ДОБЫЧА РЕЛИКВИЙ", "sub": "Пещеры коррозии (%d) и Планарки (%d)" % [RelicSystem.CAVERN_DUNGEONS.size(), RelicSystem.PLANAR_DUNGEONS.size()], "badge": "", "col": UIStyle.VIOLET, "tab": "relics"},
		{"title": "ГАЧА", "sub": "4 персонажа / 4 конуса • 1 Блеск", "badge": "ROT", "col": UIStyle.GOLD, "tab": "banners"},
		{"title": "ИНВЕНТАРЬ", "sub": "Персонажи, Световые конусы, Реликвии", "badge": "", "col": UIStyle.ICE, "tab": "inventory"},
		{"title": "МАГАЗИН", "sub": "Рынок персонажей и Блеск Свечения", "badge": "", "col": UIStyle.ICE, "tab": ""},
		{"title": "БАЗА ДАННЫХ", "sub": "Энциклопедия и рекомендации", "badge": "", "col": UIStyle.TEXT_LIGHT, "tab": ""},
		{"title": "ЗАЛ ВОСПОМИНАНИЙ", "sub": "Испытания отрядов и Вымысел", "badge": "", "col": UIStyle.VIOLET, "tab": ""},
		{"title": "ЖУРНАЛ СОБЫТИЙ", "sub": "Ивенты и ежедневные задания", "badge": "!", "col": UIStyle.CRIMSON, "tab": ""},
	]
	for item in nav:
		var nb := UIStyle.make_editorial_nav_row(item, fb, fr, 390.0, 56.0)
		var target_tab := String(item["tab"])
		var title_s := String(item["title"])
		nb.pressed.connect(func():
			if target_tab != "":
				_switch_tab(target_tab)
			else:
				_show_toast("Раздел «%s» — макет в текущем стиле" % title_s)
		)
		left.add_child(nb)

	# Правая зона: 4 СТАТИЧНЫЕ карточки активного отряда (плавный подъём при наведении как в Звёздном Атласе)
	var squad_hdr := VBoxContainer.new()
	squad_hdr.position = Vector2(510, 124)
	squad_hdr.add_theme_constant_override("separation", 2)
	_hub_screen.add_child(squad_hdr)

	var sh_top := Label.new()
	sh_top.text = "АКТИВНЫЙ ОТРЯД  •  0%d / 04" % _squad_heroes.size()
	sh_top.add_theme_font_override("font", fb)
	sh_top.add_theme_font_size_override("font_size", 12)
	sh_top.add_theme_color_override("font_color", UIStyle.GOLD)
	squad_hdr.add_child(sh_top)

	var sh_sub := Label.new()
	sh_sub.text = "Нажмите на карточку бойца, чтобы открыть его сборку"
	sh_sub.add_theme_font_override("font", fr)
	sh_sub.add_theme_font_size_override("font_size", 12)
	sh_sub.add_theme_color_override("font_color", UIStyle.TEXT_MUTED)
	squad_hdr.add_child(sh_sub)

	for i in range(_squad_heroes.size()):
		var hero: Dictionary = _squad_heroes[i]
		var card := UIStyle.make_floating_hero_card(hero, i, fb, fr, Vector2(236, 540))
		var bx := 510.0 + float(i) * 260.0
		var by := 196.0 + float((i % 2) * 20)
		card.position = Vector2(bx, by)
		_hub_screen.add_child(card)

		var border := card.get_meta("border_panel") as Panel
		var sb_n := card.get_meta("sb_normal") as StyleBoxFlat
		var sb_h := card.get_meta("sb_hover") as StyleBoxFlat
		var base_y := by
		card.mouse_entered.connect(func():
			border.add_theme_stylebox_override("panel", sb_h)
			create_tween().tween_property(card, "position:y", base_y - 16.0, 0.18).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
		)
		card.mouse_exited.connect(func():
			border.add_theme_stylebox_override("panel", sb_n)
			create_tween().tween_property(card, "position:y", base_y, 0.18).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
		)
		var hid := String(hero.get("id", ""))
		card.gui_input.connect(func(ev: InputEvent):
			if ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT:
				(_characters_screen as Control).call("select_character", hid)
				_switch_tab("characters")
		)

	# Нижняя строка утилит
	var bot := HBoxContainer.new()
	bot.position = Vector2(54, 796)
	bot.size = Vector2(1492, 44)
	bot.add_theme_constant_override("separation", 10)
	_hub_screen.add_child(bot)

	var hint := Label.new()
	hint.text = "Интерактивный концепт: структура и данные строго соответствуют текущему main_menu.gd"
	hint.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hint.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	hint.add_theme_font_override("font", fr)
	hint.add_theme_font_size_override("font_size", 12)
	hint.add_theme_color_override("font_color", UIStyle.TEXT_MUTED)
	bot.add_child(hint)

	for u in ["Помощь", "2Д Режим", "Промокод", "Настройки", "Обновления", "Сохранить"]:
		var ub := UIStyle.make_ghost_button(u, fr, UIStyle.TEXT_MUTED)
		var u_copy := String(u)
		ub.pressed.connect(func(): _show_toast("Кнопка: %s (концепт)" % u_copy))
		bot.add_child(ub)


func _build_subscreens() -> void:
	_characters_screen = ScreenCharacters.new()
	_characters_screen.toast_requested.connect(_show_toast)
	add_child(_characters_screen)

	_banners_screen = ScreenBanners.new()
	_banners_screen.toast_requested.connect(_show_toast)
	add_child(_banners_screen)

	_inventory_screen = ScreenInventory.new()
	_inventory_screen.toast_requested.connect(_show_toast)
	add_child(_inventory_screen)

	_relics_screen = ScreenRelics.new()
	_relics_screen.toast_requested.connect(_show_toast)
	add_child(_relics_screen)


func _build_loading_overlay() -> void:
	var fb := UIStyle.get_font(true)
	var fr := UIStyle.get_font(false)

	_loading_overlay = Control.new()
	_loading_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_loading_overlay.visible = false
	_loading_overlay.z_index = 50
	add_child(_loading_overlay)

	var bg := ColorRect.new()
	bg.color = Color(0.024, 0.028, 0.042, 0.98)
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_loading_overlay.add_child(bg)

	_loading_decor = Control.new()
	_loading_decor.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_loading_decor.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_loading_decor.draw.connect(_draw_loading_astrolabe)
	_loading_overlay.add_child(_loading_decor)

	var center_vb := VBoxContainer.new()
	center_vb.position = Vector2(460, 560)
	center_vb.custom_minimum_size = Vector2(680, 0)
	center_vb.add_theme_constant_override("separation", 12)
	_loading_overlay.add_child(center_vb)

	var loc_lbl := Label.new()
	loc_lbl.text = "ЭМПИРЕЙСКИЙ РАССВЕТ  •  ГЛАВА X"
	loc_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	loc_lbl.add_theme_font_override("font", fb)
	loc_lbl.add_theme_font_size_override("font_size", 22)
	loc_lbl.add_theme_color_override("font_color", UIStyle.TEXT_LIGHT)
	center_vb.add_child(loc_lbl)

	var bar_bg := ColorRect.new()
	bar_bg.custom_minimum_size = Vector2(680, 4)
	bar_bg.color = Color(1, 1, 1, 0.14)
	center_vb.add_child(bar_bg)
	_loading_fill = ColorRect.new()
	_loading_fill.size = Vector2(0, 4)
	_loading_fill.color = UIStyle.GOLD
	bar_bg.add_child(_loading_fill)

	_loading_pct = Label.new()
	_loading_pct.text = "0%"
	_loading_pct.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_loading_pct.add_theme_font_override("font", fb)
	_loading_pct.add_theme_font_size_override("font_size", 14)
	_loading_pct.add_theme_color_override("font_color", UIStyle.GOLD)
	center_vb.add_child(_loading_pct)

	_loading_tip = Label.new()
	_loading_tip.text = LOADING_TIPS[0]
	_loading_tip.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_loading_tip.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_loading_tip.add_theme_font_override("font", fr)
	_loading_tip.add_theme_font_size_override("font_size", 13)
	_loading_tip.add_theme_color_override("font_color", UIStyle.TEXT_MUTED)
	center_vb.add_child(_loading_tip)

	var skip_btn := UIStyle.make_ghost_button("Пропустить загрузку", fr, UIStyle.TEXT_LIGHT)
	skip_btn.position = Vector2(1340, 816)
	skip_btn.pressed.connect(_finish_loading)
	_loading_overlay.add_child(skip_btn)


func _draw_backdrop_decor() -> void:
	_bg_decor.draw_line(Vector2(34, 24), Vector2(34, 876), Color(0.92, 0.74, 0.34, 0.34), 1.5)
	_bg_decor.draw_line(Vector2(54, 90), Vector2(1546, 90), Color(1.0, 1.0, 1.0, 0.09), 1.0)
	var c := Vector2(1060, 460)
	var a := _time_acc * 0.14
	_bg_decor.draw_arc(c, 330.0, a, a + 2.4, 64, Color(0.92, 0.74, 0.34, 0.12), 1.2)
	_bg_decor.draw_arc(c, 370.0, -a * 0.7, -a * 0.7 + 1.9, 64, Color(0.46, 0.84, 1.0, 0.09), 1.0)


func _draw_loading_astrolabe() -> void:
	var c := Vector2(800, 360)
	var a := _time_acc * 1.1
	_loading_decor.draw_arc(c, 128.0, 0.0, TAU, 96, Color(0.92, 0.74, 0.34, 0.18), 1.2)
	_loading_decor.draw_arc(c, 108.0, a, a + 1.9, 64, Color(0.92, 0.74, 0.34, 0.82), 2.5)
	_loading_decor.draw_arc(c, 82.0, -a * 1.4, -a * 1.4 + 2.2, 64, Color(0.46, 0.84, 1.0, 0.65), 2.0)
	_loading_decor.draw_circle(c, 6.0, UIStyle.GOLD)


func _switch_tab(tab_id: String) -> void:
	_active_tab = tab_id
	_hub_screen.visible = tab_id == "hub"
	_characters_screen.visible = tab_id == "characters"
	_banners_screen.visible = tab_id == "banners"
	_inventory_screen.visible = tab_id == "inventory"
	_relics_screen.visible = tab_id == "relics"

	for k in _tab_buttons.keys():
		var b: Button = _tab_buttons[k]
		var is_act: bool = (k == tab_id)
		b.add_theme_color_override("font_color", Color(0.06, 0.05, 0.04) if is_act else UIStyle.GOLD)
		var sb := UIStyle.make_panel_style(
			UIStyle.GOLD if is_act else Color(1.0, 1.0, 1.0, 0.04),
			UIStyle.GOLD if is_act else Color(1.0, 1.0, 1.0, 0.16),
			6, 1, 13, 7
		)
		b.add_theme_stylebox_override("normal", sb)
		b.add_theme_stylebox_override("hover", sb)


func _play_loading() -> void:
	_loading_progress = 0.0
	_loading_active = true
	_loading_fill.size.x = 0.0
	_loading_tip.text = LOADING_TIPS[randi() % LOADING_TIPS.size()]
	_loading_overlay.visible = true
	_loading_overlay.modulate.a = 0.0
	create_tween().tween_property(_loading_overlay, "modulate:a", 1.0, 0.22)


func _finish_loading() -> void:
	_loading_active = false
	var tw := create_tween()
	tw.tween_property(_loading_overlay, "modulate:a", 0.0, 0.24)
	tw.tween_callback(func(): _loading_overlay.visible = false)


func _show_toast(msg: String) -> void:
	_toast_lbl.text = "●  " + msg
	_toast_lbl.modulate.a = 1.0
	var tw := create_tween()
	tw.tween_interval(2.0)
	tw.tween_property(_toast_lbl, "modulate:a", 0.0, 0.45)
