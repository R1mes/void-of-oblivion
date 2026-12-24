extends Control

## КОНЦЕПТ НОВОГО ИНТЕРФЕЙСА БОЯ: «ОБСИДИАНОВЫЙ ТАКТИЧЕСКИЙ HUD» v2
## Строго ориентирован на реальную геометрию scenes/battle/battle.tscn:
##   - Тонкий верхний бар (Ход, режим «Чистый Вымысел», Авто, ×1/×2, Способности, Журнал, В игру)
##   - Узкая вертикальная шкала действий слева СО СПЛЕШ-АРТАМИ персонажей и Духов Памяти
##   - Просторная центральная арена:
##       • Верхний ряд — Враги (Доцева босс + 2 солдата, уязвимости, стойкость / псевдостойкость, ХП)
##       • Нижний ряд — ПОЛНОРАЗМЕРНЫЕ карточки 4 союзников + Духи Памяти (помещаются все статусы!)
##   - Компактная нижняя панель управления (ОН, Зеро, Векторы + кнопки Базовая / Q / E в самом низу!)
##   - Переключатель живых UI-эффектов: Зона Мусиенко ПС, Дуги Доцевой БС, Фон Жоана ДР, Чистый Вымысел, Векторы, Псевдостойкость.

const ThemeOA = preload("res://scripts/ui/obsidian_atlas_theme.gd")
const MusienkoZoneVFX = preload("res://scripts/ui/musienko_ld_zone_vfx.gd")

const DEMO_ALLIES: Array[Dictionary] = [
	{"id": "musienko_light_devourer", "name": "Мусиенко • ПС", "sym": "🌪", "col": Color(0.32, 0.88, 0.62), "hp": 3180, "max_hp": 3420, "shield": 680, "en": 180, "max_en": 180, "memo": false,
		"statuses": ["• Молчание Бытия (2 х.)", "• Эффект пробития +60%", "• Талант: 4/10 стаков"]},
	{"id": "naama_light_devourer", "name": "Наама • ПС", "sym": "❄", "col": Color(0.46, 0.84, 1.0), "hp": 3850, "max_hp": 3850, "shield": 680, "en": 112, "max_en": 140, "memo": false,
		"statuses": ["• ЭП команды +20% (1 х.)", "• След 1: готов (20 Зеро)", "• Щит: 680 ед."]},
	{"id": "satomi", "name": "Сатоми", "sym": "⚡", "col": Color(0.84, 0.54, 1.0), "hp": 2940, "max_hp": 3100, "shield": 420, "en": 140, "max_en": 140, "memo": false,
		"statuses": ["• Лорд Опустошения (1 х.)", "• Суперпробитие +50%", "• Усиленная БА готова"]},
	{"id": "dyad", "name": "Диада", "sym": "🌪", "col": Color(0.92, 0.74, 0.34), "hp": 3510, "max_hp": 3600, "shield": 680, "en": 92, "max_en": 130, "memo": false,
		"statuses": ["• Наблюдатель: 4/8", "• Аура отряда +15%"]},
	{"id": "katarina", "name": "Катарина • ХН", "sym": "🕊", "col": Color(0.92, 0.74, 0.34), "hp": 1800, "max_hp": 1800, "shield": 680, "en": 0, "max_en": 0, "memo": true,
		"statuses": ["• Дух Памяти (Диада)", "• Заряд: 65%"]},
	{"id": "marina_sky_guardian", "name": "Эго (Дух)", "sym": "❄", "col": Color(0.46, 0.84, 1.0), "hp": 2200, "max_hp": 2200, "shield": 420, "en": 0, "max_en": 0, "memo": true,
		"statuses": ["• Дух Памяти (Марина)", "• Крит. урон +30%"]},
]

const DEMO_ENEMIES: Array[Dictionary] = [
	{"id": "soldier_l", "name": "Солдат Эмпирейцев", "hp": 42000, "max_hp": 85000, "tough": 60, "max_tough": 60, "weak": ["🌪", "⚡"], "boss": false, "status": "• Трещина (2 х.) • Сплэш 1/3"},
	{"id": "dotseva_sg_boss", "name": "Дух Эмпирейцев • Доцева", "hp": 1185000, "max_hp": 1800000, "tough": 0, "max_tough": 180, "weak": ["🌪", "❄", "⚡"], "boss": true, "phase": "II / II", "status": "• Либидо (3 х.) • ЗАЩ -30% • Псевдостойкость 72"},
	{"id": "soldier_r", "name": "Солдат Эмпирейцев", "hp": 68000, "max_hp": 85000, "tough": 30, "max_tough": 60, "weak": ["🌪", "⚡"], "boss": false, "status": "• Либидо (3 х.)"},
]

const ACTION_ORDER: Array[Dictionary] = [
	{"id": "musienko_light_devourer", "name": "Мусиенко", "av": 0, "col": Color(0.32, 0.88, 0.62), "active": true, "memo": false},
	{"id": "naama_light_devourer", "name": "Наама", "av": 14, "col": Color(0.46, 0.84, 1.0), "active": false, "memo": false},
	{"id": "katarina", "name": "Катарина", "av": 22, "col": Color(0.92, 0.74, 0.34), "active": false, "memo": true},
	{"id": "dotseva_sg_boss", "name": "Доцева", "av": 29, "col": Color(0.94, 0.36, 0.42), "active": false, "memo": false},
	{"id": "satomi", "name": "Сатоми", "av": 41, "col": Color(0.84, 0.54, 1.0), "active": false, "memo": false},
	{"id": "marina_sky_guardian", "name": "Эго", "av": 52, "col": Color(0.46, 0.84, 1.0), "active": false, "memo": true},
	{"id": "dyad", "name": "Диада", "av": 74, "col": Color(0.92, 0.74, 0.34), "active": false, "memo": false},
]

var _selected_skill: String = "skill_e"
var _selected_enemy: int = 1
var _auto_on: bool = false
var _speed_2x: bool = false

var _show_musienko_zone: bool = false
var _show_doceva_arcs: bool = false
var _show_joan_bg: bool = false
var _show_pure_fiction: bool = true
var _show_vectors: bool = true
var _show_pseudo: bool = true
var _show_memos: bool = true

var _musienko_vfx: Control = null
var _doceva_layer: Control = null
var _joan_bg_tint: ColorRect = null
var _pf_hud: PanelContainer = null
var _vectors_pill: PanelContainer = null
var _enemy_cards: Array[Control] = []
var _ally_memo_cards: Array[Control] = []
var _skill_btns: Dictionary = {}
var _target_hint_lbl: Label = null
var _toast_lbl: Label = null
var _log_panel: PanelContainer = null
var _toggle_btns: Dictionary = {}
var _boss_pseudo_bar: ColorRect = null


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_build_backdrop()
	_build_character_vfx_layers()
	_build_top_bar()
	_build_fx_bar()
	_build_action_bar_left()
	_build_battlefield()
	_build_bottom_action_dock()
	_build_log_drawer()
	_refresh_selection_visuals()


func _process(delta: float) -> void:
	if _joan_bg_tint != null:
		_joan_bg_tint.color.a = lerpf(_joan_bg_tint.color.a, 0.34 if _show_joan_bg else 0.0, delta * 3.5)


func _build_backdrop() -> void:
	ThemeOA.build_backdrop(self)
	_joan_bg_tint = ColorRect.new()
	_joan_bg_tint.color = Color(0.95, 0.72, 0.22, 0.0)
	_joan_bg_tint.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_joan_bg_tint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_joan_bg_tint)


func _build_character_vfx_layers() -> void:
	_musienko_vfx = MusienkoZoneVFX.new()
	add_child(_musienko_vfx)

	_doceva_layer = Control.new()
	_doceva_layer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_doceva_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_doceva_layer.visible = false
	add_child(_doceva_layer)

	if ResourceLoader.exists("res://scenes/battle/doceva_top_arc_wide.png"):
		var arc := TextureRect.new()
		arc.texture = load("res://scenes/battle/doceva_top_arc_wide.png") as Texture2D
		arc.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		arc.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		arc.position = Vector2(220, 0)
		arc.size = Vector2(1160, 150)
		arc.modulate = Color(1.0, 0.65, 0.65, 0.68)
		arc.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_doceva_layer.add_child(arc)

	if ResourceLoader.exists("res://scenes/battle/doceva_talisman_scroll.png"):
		for sx in [148.0, 1476.0]:
			var sc := TextureRect.new()
			sc.texture = load("res://scenes/battle/doceva_talisman_scroll.png") as Texture2D
			sc.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			sc.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			sc.position = Vector2(sx, 180)
			sc.size = Vector2(104, 420)
			sc.modulate = Color(1.0, 0.55, 0.58, 0.62)
			sc.mouse_filter = Control.MOUSE_FILTER_IGNORE
			_doceva_layer.add_child(sc)


func _build_top_bar() -> void:
	var fb := ThemeOA.get_font(true)
	var fr := ThemeOA.get_font(false)

	var top := PanelContainer.new()
	top.position = Vector2(16, 10)
	top.size = Vector2(1568, 52)
	top.add_theme_stylebox_override("panel", ThemeOA.make_panel_style(Color(0.044, 0.050, 0.080, 0.90), Color(0.92, 0.74, 0.34, 0.24), 10, 1, 16, 6))
	add_child(top)

	var hb := HBoxContainer.new()
	hb.add_theme_constant_override("separation", 14)
	top.add_child(hb)

	var turn_lbl := Label.new()
	turn_lbl.text = "ХОД: МУСИЕНКО • ПС"
	turn_lbl.add_theme_font_override("font", fb)
	turn_lbl.add_theme_font_size_override("font_size", 15)
	turn_lbl.add_theme_color_override("font_color", ThemeOA.TEXT_LIGHT)
	hb.add_child(turn_lbl)

	var cyc_lbl := Label.new()
	cyc_lbl.text = "ЦИКЛ 2  •  ИД 34"
	cyc_lbl.add_theme_font_override("font", fb)
	cyc_lbl.add_theme_font_size_override("font_size", 12)
	cyc_lbl.add_theme_color_override("font_color", ThemeOA.GOLD)
	hb.add_child(cyc_lbl)

	# Компактный виджет режима «Чистый Вымысел» прямо в верхней полосе (не закрывает врагов!)
	_pf_hud = PanelContainer.new()
	_pf_hud.add_theme_stylebox_override("panel", ThemeOA.make_panel_style(Color(0.085, 0.072, 0.050, 0.90), ThemeOA.GOLD, 8, 1, 12, 3))
	var pf_lbl := Label.new()
	pf_lbl.text = "ЧИСТЫЙ ВЫМЫСЕЛ  •  48 200 / 60 000  •  GRIT 72/100  •  ВОЛНА 2/3"
	pf_lbl.add_theme_font_override("font", fb)
	pf_lbl.add_theme_font_size_override("font_size", 11)
	pf_lbl.add_theme_color_override("font_color", ThemeOA.GOLD_BRIGHT)
	_pf_hud.add_child(pf_lbl)
	hb.add_child(_pf_hud)

	var sp := Control.new()
	sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hb.add_child(sp)

	var btn_auto := _make_top_pill("Авто", fb, ThemeOA.ICE)
	btn_auto.pressed.connect(func():
		_auto_on = not _auto_on
		ThemeOA.style_tab_button(btn_auto, _auto_on, ThemeOA.ICE)
	)
	hb.add_child(btn_auto)

	var btn_spd := _make_top_pill("×1", fb, ThemeOA.GOLD)
	btn_spd.pressed.connect(func():
		_speed_2x = not _speed_2x
		btn_spd.text = "×2" if _speed_2x else "×1"
		ThemeOA.style_tab_button(btn_spd, _speed_2x, ThemeOA.GOLD)
	)
	hb.add_child(btn_spd)

	var btn_log := _make_top_pill("Журнал", fr, ThemeOA.TEXT_LIGHT)
	btn_log.pressed.connect(func(): _log_panel.visible = not _log_panel.visible)
	hb.add_child(btn_log)

	var btn_back := _make_top_pill("↩ В игру", fb, ThemeOA.GOLD)
	btn_back.pressed.connect(func(): get_tree().change_scene_to_file("res://scenes/main_menu/main_menu.tscn"))
	hb.add_child(btn_back)


func _build_fx_bar() -> void:
	var fr := ThemeOA.get_font(false)
	var bar := HBoxContainer.new()
	bar.position = Vector2(160, 68)
	bar.add_theme_constant_override("separation", 6)
	add_child(bar)

	var lbl := Label.new()
	lbl.text = "ПРЕВЬЮ:"
	lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	lbl.add_theme_font_override("font", fr)
	lbl.add_theme_font_size_override("font_size", 10)
	lbl.add_theme_color_override("font_color", ThemeOA.TEXT_MUTED)
	bar.add_child(lbl)

	for t in [
		{"id": "zone", "lbl": "Зона Мусиенко ПС"},
		{"id": "doceva", "lbl": "Дуги Доцевой БС"},
		{"id": "joan", "lbl": "Фон Жоана ДР"},
		{"id": "pf", "lbl": "Чистый Вымысел"},
		{"id": "vec", "lbl": "Векторы"},
		{"id": "pseudo", "lbl": "Псевдостойкость"},
		{"id": "memo", "lbl": "+2 Духа Памяти"},
	]:
		var tid := str(t["id"])
		var b := Button.new()
		b.text = str(t["lbl"])
		b.add_theme_font_size_override("font_size", 10)
		b.pressed.connect(func(): _toggle_fx(tid))
		bar.add_child(b)
		_toggle_btns[tid] = b
	_sync_fx_buttons()


func _build_action_bar_left() -> void:
	# Узкая вертикальная шкала действий слева СО СПЛЕШ-АРТАМИ (как в реальной игре!)
	var fb := ThemeOA.get_font(true)
	var strip := VBoxContainer.new()
	strip.position = Vector2(16, 72)
	strip.custom_minimum_size = Vector2(126, 0)
	strip.add_theme_constant_override("separation", 6)
	add_child(strip)

	var hdr := Label.new()
	hdr.text = "ХОДЫ  ↓"
	hdr.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hdr.add_theme_font_override("font", fb)
	hdr.add_theme_font_size_override("font_size", 11)
	hdr.add_theme_color_override("font_color", ThemeOA.GOLD)
	strip.add_child(hdr)

	for it in ACTION_ORDER:
		var is_act: bool = bool(it["active"])
		var col: Color = it["col"]
		var cid := str(it["id"])
		var card := Control.new()
		card.custom_minimum_size = Vector2(126 if is_act else 112, 82 if is_act else 70)
		strip.add_child(card)

		var mask := Panel.new()
		mask.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		mask.clip_children = CanvasItem.CLIP_CHILDREN_ONLY
		var msb := StyleBoxFlat.new()
		msb.bg_color = Color(1, 1, 1, 1)
		msb.set_corner_radius_all(8)
		mask.add_theme_stylebox_override("panel", msb)
		card.add_child(mask)

		var bg := ColorRect.new()
		bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		bg.color = Color(col.r * 0.18 + 0.05, col.g * 0.16 + 0.05, col.b * 0.16 + 0.08, 1.0)
		mask.add_child(bg)

		var ap := "res://assets/characters/%s.jpg" % cid
		if ResourceLoader.exists(ap):
			var tr := TextureRect.new()
			tr.texture = load(ap) as Texture2D
			tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
			tr.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
			mask.add_child(tr)

		# Затемнение только внизу под текст AV/имя
		var grad := Gradient.new()
		grad.offsets = PackedFloat32Array([0.0, 0.50, 1.0])
		grad.colors = PackedColorArray([Color(0, 0, 0, 0.0), Color(0.02, 0.025, 0.04, 0.35), Color(0.02, 0.025, 0.04, 0.92)])
		var gt := GradientTexture2D.new()
		gt.gradient = grad
		gt.fill_from = Vector2(0.5, 0.0)
		gt.fill_to = Vector2(0.5, 1.0)
		var sh := TextureRect.new()
		sh.texture = gt
		sh.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		mask.add_child(sh)

		var frame := Panel.new()
		frame.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		frame.add_theme_stylebox_override("panel", ThemeOA.make_panel_style(Color(0, 0, 0, 0), col if is_act else Color(col.r, col.g, col.b, 0.65), 8, 2 if is_act else 1, 0, 0))
		card.add_child(frame)

		var av_lbl := Label.new()
		av_lbl.text = "СЕЙЧАС" if is_act else ("ИД %d" % int(it["av"]))
		av_lbl.position = Vector2(6, 3)
		av_lbl.add_theme_font_override("font", fb)
		av_lbl.add_theme_font_size_override("font_size", 9)
		av_lbl.add_theme_color_override("font_color", col if is_act else ThemeOA.TEXT_LIGHT)
		av_lbl.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.9))
		av_lbl.add_theme_constant_override("shadow_offset_x", 1)
		av_lbl.add_theme_constant_override("shadow_offset_y", 1)
		card.add_child(av_lbl)

		if bool(it["memo"]):
			var mb := Label.new()
			mb.text = "ДУХ"
			mb.position = Vector2(card.custom_minimum_size.x - 32, 3)
			mb.add_theme_font_override("font", fb)
			mb.add_theme_font_size_override("font_size", 8)
			mb.add_theme_color_override("font_color", ThemeOA.ICE)
			card.add_child(mb)

		var nm_lbl := Label.new()
		nm_lbl.text = str(it["name"])
		nm_lbl.position = Vector2(6, card.custom_minimum_size.y - 18)
		nm_lbl.add_theme_font_override("font", fb)
		nm_lbl.add_theme_font_size_override("font_size", 10)
		nm_lbl.add_theme_color_override("font_color", ThemeOA.TEXT_LIGHT)
		card.add_child(nm_lbl)


func _build_battlefield() -> void:
	var fb := ThemeOA.get_font(true)
	var fr := ThemeOA.get_font(false)

	# 1. ВЕРХНИЙ РЯД — ПРОТИВНИКИ (просторные карточки, y: 112..376)
	var e_row := HBoxContainer.new()
	e_row.position = Vector2(162, 112)
	e_row.size = Vector2(1418, 260)
	e_row.alignment = BoxContainer.ALIGNMENT_CENTER
	e_row.add_theme_constant_override("separation", 22)
	add_child(e_row)

	for i in range(DEMO_ENEMIES.size()):
		var e: Dictionary = DEMO_ENEMIES[i]
		var is_boss: bool = bool(e["boss"])
		var holder := Control.new()
		holder.custom_minimum_size = Vector2(440 if is_boss else 340, 248 if is_boss else 224)
		holder.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		holder.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		e_row.add_child(holder)

		var card := PanelContainer.new()
		card.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		card.mouse_filter = Control.MOUSE_FILTER_IGNORE
		card.add_theme_stylebox_override("panel", ThemeOA.make_panel_style(Color(0.056, 0.050, 0.088, 0.90), ThemeOA.CRIMSON if is_boss else Color(1, 1, 1, 0.16), 14, 2 if is_boss else 1, 14, 10))
		holder.add_child(card)
		holder.set_meta("card_panel", card)

		var vb := VBoxContainer.new()
		vb.add_theme_constant_override("separation", 5)
		vb.mouse_filter = Control.MOUSE_FILTER_IGNORE
		card.add_child(vb)

		var tr_top := HBoxContainer.new()
		vb.add_child(tr_top)
		var tag := Label.new()
		tag.text = ("БОСС  •  ФАЗА " + str(e["phase"])) if is_boss else "ОБЫЧНЫЙ"
		tag.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		tag.add_theme_font_override("font", fb)
		tag.add_theme_font_size_override("font_size", 10)
		tag.add_theme_color_override("font_color", ThemeOA.CRIMSON if is_boss else ThemeOA.TEXT_MUTED)
		tr_top.add_child(tag)
		var wk := Label.new()
		wk.text = "УЯЗВ: " + " ".join(e["weak"])
		wk.add_theme_font_override("font", fb)
		wk.add_theme_font_size_override("font_size", 11)
		wk.add_theme_color_override("font_color", ThemeOA.TEXT_LIGHT)
		tr_top.add_child(wk)

		var art_wrap := Control.new()
		art_wrap.size_flags_vertical = Control.SIZE_EXPAND_FILL
		vb.add_child(art_wrap)
		var mask := Panel.new()
		mask.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		mask.clip_children = CanvasItem.CLIP_CHILDREN_ONLY
		var msb := StyleBoxFlat.new()
		msb.bg_color = Color(1, 1, 1, 1)
		msb.set_corner_radius_all(8)
		mask.add_theme_stylebox_override("panel", msb)
		art_wrap.add_child(mask)
		var bg := ColorRect.new()
		bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		bg.color = Color(0.14, 0.08, 0.14, 1.0) if is_boss else Color(0.08, 0.09, 0.14, 1.0)
		mask.add_child(bg)
		var art_p := "res://assets/characters/%s.jpg" % str(e["id"])
		if ResourceLoader.exists(art_p):
			var tr := TextureRect.new()
			tr.texture = load(art_p) as Texture2D
			tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
			tr.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
			mask.add_child(tr)

		var nm := Label.new()
		nm.text = str(e["name"])
		nm.add_theme_font_override("font", fb)
		nm.add_theme_font_size_override("font_size", 14 if is_boss else 12)
		nm.add_theme_color_override("font_color", ThemeOA.TEXT_LIGHT)
		vb.add_child(nm)

		var t_bg := ColorRect.new()
		t_bg.custom_minimum_size = Vector2(0, 6)
		t_bg.color = Color(1, 1, 1, 0.12)
		vb.add_child(t_bg)
		var t_fg := ColorRect.new()
		t_fg.anchor_right = float(e["tough"]) / float(max(int(e["max_tough"]), 1))
		t_fg.anchor_bottom = 1.0
		t_fg.color = Color(0.96, 0.96, 0.98)
		t_bg.add_child(t_fg)
		if is_boss:
			_boss_pseudo_bar = ColorRect.new()
			_boss_pseudo_bar.anchor_right = 0.40
			_boss_pseudo_bar.anchor_bottom = 1.0
			_boss_pseudo_bar.color = Color(0.98, 0.42, 0.22)
			t_bg.add_child(_boss_pseudo_bar)

		var hp_bg := ColorRect.new()
		hp_bg.custom_minimum_size = Vector2(0, 9)
		hp_bg.color = Color(0.18, 0.06, 0.08, 0.90)
		vb.add_child(hp_bg)
		var hp_fg := ColorRect.new()
		hp_fg.anchor_right = float(e["hp"]) / float(max(int(e["max_hp"]), 1))
		hp_fg.anchor_bottom = 1.0
		hp_fg.color = Color(0.94, 0.30, 0.36)
		hp_bg.add_child(hp_fg)

		var st_l := Label.new()
		st_l.text = str(e["status"])
		st_l.clip_text = true
		st_l.add_theme_font_override("font", fr)
		st_l.add_theme_font_size_override("font_size", 10)
		st_l.add_theme_color_override("font_color", Color(1.0, 0.74, 0.52))
		vb.add_child(st_l)

		var idx := i
		holder.gui_input.connect(func(ev: InputEvent):
			if ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT:
				_selected_enemy = idx
				_refresh_selection_visuals()
		)
		_enemy_cards.append(holder)

	# 2. НИЖНИЙ РЯД — СОЮЗНИКИ + ДУХИ ПАМЯТИ (полноразмерные карточки со ВСЕМИ СТАТУСАМИ, y: 406..732!)
	var a_row := HBoxContainer.new()
	a_row.position = Vector2(158, 408)
	a_row.size = Vector2(1426, 316)
	a_row.alignment = BoxContainer.ALIGNMENT_CENTER
	a_row.add_theme_constant_override("separation", 12)
	add_child(a_row)

	for i in range(DEMO_ALLIES.size()):
		var a: Dictionary = DEMO_ALLIES[i]
		var is_memo: bool = bool(a["memo"])
		var is_turn := (i == 0)
		var col: Color = a["col"]
		var has_ult: bool = int(a["max_en"]) > 0 and int(a["en"]) >= int(a["max_en"])

		var card := PanelContainer.new()
		card.custom_minimum_size = Vector2(216 if not is_memo else 188, 294 if not is_memo else 270)
		card.size_flags_vertical = Control.SIZE_SHRINK_END
		card.add_theme_stylebox_override("panel", ThemeOA.make_panel_style(
			Color(0.056, 0.064, 0.098, 0.94),
			ThemeOA.GOLD if is_turn else (ThemeOA.ICE if is_memo else Color(col.r, col.g, col.b, 0.45)),
			12, 2 if (is_turn or is_memo) else 1, 10, 10
		))
		a_row.add_child(card)
		if is_memo:
			_ally_memo_cards.append(card)

		var vb := VBoxContainer.new()
		vb.add_theme_constant_override("separation", 5)
		card.add_child(vb)

		var hdr := HBoxContainer.new()
		vb.add_child(hdr)
		var nm := Label.new()
		nm.text = "%s %s" % [str(a["sym"]), str(a["name"])]
		nm.clip_text = true
		nm.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		nm.add_theme_font_override("font", fb)
		nm.add_theme_font_size_override("font_size", 12)
		nm.add_theme_color_override("font_color", ThemeOA.TEXT_LIGHT)
		hdr.add_child(nm)

		if is_memo:
			var ml := Label.new()
			ml.text = "ДУХ"
			ml.add_theme_font_override("font", fb)
			ml.add_theme_font_size_override("font_size", 9)
			ml.add_theme_color_override("font_color", ThemeOA.ICE)
			hdr.add_child(ml)

		# Чистый сплеш-портрет
		var p_wrap := Control.new()
		p_wrap.custom_minimum_size = Vector2(0, 106)
		vb.add_child(p_wrap)
		var mask := Panel.new()
		mask.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		mask.clip_children = CanvasItem.CLIP_CHILDREN_ONLY
		var msb := StyleBoxFlat.new()
		msb.bg_color = Color(1, 1, 1, 1)
		msb.set_corner_radius_all(8)
		mask.add_theme_stylebox_override("panel", msb)
		p_wrap.add_child(mask)
		var ap := "res://assets/characters/%s.jpg" % str(a["id"])
		if ResourceLoader.exists(ap):
			var tr := TextureRect.new()
			tr.texture = load(ap) as Texture2D
			tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
			tr.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
			mask.add_child(tr)

		# ХП + Щит
		var hp_bg := ColorRect.new()
		hp_bg.custom_minimum_size = Vector2(0, 8)
		hp_bg.color = Color(1, 1, 1, 0.12)
		vb.add_child(hp_bg)
		var hp_fg := ColorRect.new()
		hp_fg.anchor_right = float(a["hp"]) / float(a["max_hp"])
		hp_fg.anchor_bottom = 1.0
		hp_fg.color = Color(0.32, 0.90, 0.62)
		hp_bg.add_child(hp_fg)
		var sh_fg := ColorRect.new()
		sh_fg.anchor_right = clampf(float(a["shield"]) / float(a["max_hp"]), 0.0, 0.5)
		sh_fg.anchor_bottom = 1.0
		sh_fg.color = Color(0.95, 0.96, 1.0, 0.72)
		hp_bg.add_child(sh_fg)

		var hp_lbl := Label.new()
		hp_lbl.text = "HP %d/%d  •  Щит %d" % [int(a["hp"]), int(a["max_hp"]), int(a["shield"])]
		hp_lbl.add_theme_font_override("font", fr)
		hp_lbl.add_theme_font_size_override("font_size", 9)
		hp_lbl.add_theme_color_override("font_color", ThemeOA.TEXT_MUTED)
		vb.add_child(hp_lbl)

		# Полноценный блок СТАТУСОВ на карточке (как в реальной игре!)
		var st_box := PanelContainer.new()
		st_box.size_flags_vertical = Control.SIZE_EXPAND_FILL
		st_box.add_theme_stylebox_override("panel", ThemeOA.make_panel_style(Color(0.040, 0.045, 0.072, 0.72), Color(col.r, col.g, col.b, 0.24), 6, 1, 7, 5))
		var st_lbl := Label.new()
		st_lbl.text = "\n".join(a["statuses"])
		st_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		st_lbl.add_theme_font_override("font", fr)
		st_lbl.add_theme_font_size_override("font_size", 10)
		st_lbl.add_theme_color_override("font_color", Color(0.90, 0.92, 0.97))
		st_box.add_child(st_lbl)
		vb.add_child(st_box)

		# Нижняя строка: Энергия + Ульта (для основных союзников)
		if int(a["max_en"]) > 0:
			var en_row := HBoxContainer.new()
			vb.add_child(en_row)
			var en_l := Label.new()
			en_l.text = "ЭН %d/%d" % [int(a["en"]), int(a["max_en"])]
			en_l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			en_l.add_theme_font_override("font", fb)
			en_l.add_theme_font_size_override("font_size", 10)
			en_l.add_theme_color_override("font_color", ThemeOA.GOLD if has_ult else ThemeOA.TEXT_MUTED)
			en_row.add_child(en_l)
			if has_ult:
				var u_btn := Button.new()
				u_btn.text = "★ СВЕРХСП."
				u_btn.custom_minimum_size = Vector2(96, 26)
				u_btn.add_theme_font_override("font", fb)
				u_btn.add_theme_font_size_override("font_size", 10)
				u_btn.add_theme_color_override("font_color", Color(0.06, 0.05, 0.04))
				ThemeOA.style_primary_cta(u_btn, 0.05)
				var aname := str(a["name"])
				u_btn.pressed.connect(func(): _show_toast("★ Сверхспособность: %s" % aname))
				en_row.add_child(u_btn)


func _build_bottom_action_dock() -> void:
	# КОМПАКТНАЯ НИЖНЯЯ ПАНЕЛЬ (не занимает пол-экрана! Всего ~114px в самом низу!)
	var fb := ThemeOA.get_font(true)
	var fr := ThemeOA.get_font(false)

	var dock := PanelContainer.new()
	dock.position = Vector2(16, 792)
	dock.size = Vector2(1568, 98)
	dock.add_theme_stylebox_override("panel", ThemeOA.make_panel_style(Color(0.042, 0.048, 0.078, 0.94), ThemeOA.GOLD_SOFT, 14, 1, 20, 12))
	add_child(dock)

	var hb := HBoxContainer.new()
	hb.add_theme_constant_override("separation", 18)
	dock.add_child(hb)

	# Слева: Ресурсы (ОН / Зеро / Векторы)
	var res_vb := VBoxContainer.new()
	res_vb.alignment = BoxContainer.ALIGNMENT_CENTER
	res_vb.add_theme_constant_override("separation", 6)
	hb.add_child(res_vb)

	var sp_pill := PanelContainer.new()
	sp_pill.add_theme_stylebox_override("panel", ThemeOA.make_panel_style(Color(0.062, 0.068, 0.104, 0.92), ThemeOA.GOLD, 12, 1, 14, 4))
	var sp_l := Label.new()
	sp_l.text = "ОН   ◆ ◆ ◆ ◆ ◇   4 / 5"
	sp_l.add_theme_font_override("font", fb)
	sp_l.add_theme_font_size_override("font_size", 12)
	sp_l.add_theme_color_override("font_color", ThemeOA.GOLD_BRIGHT)
	sp_pill.add_child(sp_l)
	res_vb.add_child(sp_pill)

	var res2_hb := HBoxContainer.new()
	res2_hb.add_theme_constant_override("separation", 8)
	res_vb.add_child(res2_hb)

	var zero_pill := PanelContainer.new()
	zero_pill.add_theme_stylebox_override("panel", ThemeOA.make_panel_style(Color(0.095, 0.052, 0.062, 0.92), ThemeOA.CRIMSON, 12, 1, 12, 4))
	var z_l := Label.new()
	z_l.text = "ЗЕРО  65/120"
	z_l.add_theme_font_override("font", fb)
	z_l.add_theme_font_size_override("font_size", 11)
	z_l.add_theme_color_override("font_color", Color(1.0, 0.62, 0.56))
	zero_pill.add_child(z_l)
	res2_hb.add_child(zero_pill)

	_vectors_pill = PanelContainer.new()
	_vectors_pill.add_theme_stylebox_override("panel", ThemeOA.make_panel_style(Color(0.048, 0.088, 0.118, 0.92), ThemeOA.ICE, 12, 1, 12, 4))
	var v_l := Label.new()
	v_l.text = "ВЕКТОРЫ  3/5"
	v_l.add_theme_font_override("font", fb)
	v_l.add_theme_font_size_override("font_size", 11)
	v_l.add_theme_color_override("font_color", ThemeOA.ICE)
	_vectors_pill.add_child(v_l)
	res2_hb.add_child(_vectors_pill)

	# Центр: компактные кнопки способностей в одну линию
	var sk_hb := HBoxContainer.new()
	sk_hb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sk_hb.alignment = BoxContainer.ALIGNMENT_CENTER
	sk_hb.add_theme_constant_override("separation", 14)
	hb.add_child(sk_hb)

	for sk in [
		{"id": "basic", "title": "БАЗОВАЯ [1]", "sub": "Усилена • +10 Зеро • СТ 30/10", "col": Color(0.32, 0.88, 0.62)},
		{"id": "skill_q", "title": "НАВЫК Q [2]", "sub": "Групповая • 30 Зеро • СТ 20", "col": ThemeOA.ICE},
		{"id": "skill_e", "title": "НАВЫК E [3]", "sub": "Взрывная • 45 Зеро • СТ 30/10", "col": ThemeOA.GOLD},
	]:
		var sid := str(sk["id"])
		var btn := Button.new()
		btn.custom_minimum_size = Vector2(246, 78)
		btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		var vb := VBoxContainer.new()
		vb.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		vb.alignment = BoxContainer.ALIGNMENT_CENTER
		vb.add_theme_constant_override("separation", 3)
		vb.mouse_filter = Control.MOUSE_FILTER_IGNORE
		btn.add_child(vb)

		var tl := Label.new()
		tl.text = str(sk["title"])
		tl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		tl.add_theme_font_override("font", fb)
		tl.add_theme_font_size_override("font_size", 15)
		tl.add_theme_color_override("font_color", ThemeOA.TEXT_LIGHT)
		vb.add_child(tl)

		var sl := Label.new()
		sl.text = str(sk["sub"])
		sl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		sl.add_theme_font_override("font", fr)
		sl.add_theme_font_size_override("font_size", 11)
		sl.add_theme_color_override("font_color", sk["col"])
		vb.add_child(sl)

		btn.pressed.connect(func():
			if _selected_skill == sid:
				_show_toast("АТАКА: %s → %s" % [str(sk["title"]), str(DEMO_ENEMIES[_selected_enemy]["name"])])
			else:
				_selected_skill = sid
				_refresh_selection_visuals()
		)
		sk_hb.add_child(btn)
		_skill_btns[sid] = {"btn": btn, "col": sk["col"], "tl": tl}

	# Справа: предпросмотр целей
	_target_hint_lbl = Label.new()
	_target_hint_lbl.custom_minimum_size = Vector2(270, 0)
	_target_hint_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_target_hint_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_target_hint_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_target_hint_lbl.add_theme_font_override("font", fb)
	_target_hint_lbl.add_theme_font_size_override("font_size", 12)
	_target_hint_lbl.add_theme_color_override("font_color", ThemeOA.GOLD)
	hb.add_child(_target_hint_lbl)

	_toast_lbl = Label.new()
	_toast_lbl.position = Vector2(162, 760)
	_toast_lbl.add_theme_font_override("font", fb)
	_toast_lbl.add_theme_font_size_override("font_size", 13)
	_toast_lbl.add_theme_color_override("font_color", ThemeOA.GOLD_BRIGHT)
	_toast_lbl.modulate.a = 0.0
	add_child(_toast_lbl)


func _build_log_drawer() -> void:
	var fb := ThemeOA.get_font(true)
	var fr := ThemeOA.get_font(false)
	_log_panel = PanelContainer.new()
	_log_panel.position = Vector2(1188, 108)
	_log_panel.size = Vector2(392, 340)
	_log_panel.visible = false
	_log_panel.add_theme_stylebox_override("panel", ThemeOA.make_panel_style(Color(0.042, 0.048, 0.076, 0.96), ThemeOA.GOLD_SOFT, 14, 1, 18, 16))
	add_child(_log_panel)
	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 8)
	_log_panel.add_child(vb)
	var hdr := Label.new()
	hdr.text = "ЖУРНАЛ БОЯ"
	hdr.add_theme_font_override("font", fb)
	hdr.add_theme_font_size_override("font_size", 12)
	hdr.add_theme_color_override("font_color", ThemeOA.GOLD)
	vb.add_child(hdr)
	for line in [
		"• Мусиенко • ПС активирует «Молчание Бытия» (3 х.)",
		"• Наама • ПС накладывает «Неутолимое либидо» на всех",
		"• Уязвимость Доцевой пробита! Наложена Псевдостойкость",
		"• Диада призвала Духа Памяти «Катарина • ХН»",
	]:
		var l := Label.new()
		l.text = line
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.add_theme_font_override("font", fr)
		l.add_theme_font_size_override("font_size", 12)
		l.add_theme_color_override("font_color", ThemeOA.TEXT_LIGHT)
		vb.add_child(l)


func _toggle_fx(id: String) -> void:
	match id:
		"zone":
			_show_musienko_zone = not _show_musienko_zone
			if _musienko_vfx != null:
				_musienko_vfx.call("set_active", _show_musienko_zone)
		"doceva":
			_show_doceva_arcs = not _show_doceva_arcs
			if _doceva_layer != null:
				_doceva_layer.visible = _show_doceva_arcs
		"joan":
			_show_joan_bg = not _show_joan_bg
		"pf":
			_show_pure_fiction = not _show_pure_fiction
			_pf_hud.visible = _show_pure_fiction
		"vec":
			_show_vectors = not _show_vectors
			_vectors_pill.visible = _show_vectors
		"pseudo":
			_show_pseudo = not _show_pseudo
			if _boss_pseudo_bar:
				_boss_pseudo_bar.visible = _show_pseudo
		"memo":
			_show_memos = not _show_memos
			for mc in _ally_memo_cards:
				mc.visible = _show_memos
	_sync_fx_buttons()


func _sync_fx_buttons() -> void:
	var map := {
		"zone": [_show_musienko_zone, ThemeOA.CRIMSON],
		"doceva": [_show_doceva_arcs, ThemeOA.CRIMSON],
		"joan": [_show_joan_bg, ThemeOA.GOLD],
		"pf": [_show_pure_fiction, ThemeOA.GOLD],
		"vec": [_show_vectors, ThemeOA.ICE],
		"pseudo": [_show_pseudo, Color(0.98, 0.42, 0.22)],
		"memo": [_show_memos, ThemeOA.ICE],
	}
	for k in map.keys():
		if _toggle_btns.has(k):
			ThemeOA.style_tab_button(_toggle_btns[k], bool(map[k][0]), map[k][1])


func _refresh_selection_visuals() -> void:
	var targets: Array[int] = []
	if _selected_skill == "skill_q":
		targets = [0, 1, 2]
		_target_hint_lbl.text = "ЦЕЛИ: ВСЕ 3 ПРОТИВНИКА\nНажмите повторно для атаки"
	else:
		targets = [_selected_enemy]
		if _selected_enemy - 1 >= 0: targets.append(_selected_enemy - 1)
		if _selected_enemy + 1 < _enemy_cards.size(): targets.append(_selected_enemy + 1)
		_target_hint_lbl.text = "ЦЕЛЬ: %s\n+ соседние цели (повторный клик — удар)" % str(DEMO_ENEMIES[_selected_enemy]["name"])

	for i in range(_enemy_cards.size()):
		var card := _enemy_cards[i].get_meta("card_panel") as PanelContainer
		var is_main := (i == _selected_enemy and _selected_skill != "skill_q")
		var is_hit := (i in targets)
		var col := ThemeOA.GOLD if is_main else (Color(0.98, 0.56, 0.30) if is_hit else Color(1, 1, 1, 0.14))
		card.add_theme_stylebox_override("panel", ThemeOA.make_panel_style(
			Color(0.056, 0.050, 0.088, 0.90),
			col, 14, 3 if is_main else (2 if is_hit else 1), 14, 10
		))

	for sid in _skill_btns.keys():
		var entry: Dictionary = _skill_btns[sid]
		var btn: Button = entry["btn"]
		var col: Color = entry["col"]
		var tl: Label = entry["tl"]
		var active: bool = (str(sid) == _selected_skill)
		if active:
			ThemeOA.style_editorial_row(btn, col, 0.06)
			var sb := btn.get_theme_stylebox("normal").duplicate() as StyleBoxFlat
			sb.bg_color = Color(col.r * 0.28 + 0.07, col.g * 0.24 + 0.07, col.b * 0.22 + 0.09, 0.98)
			sb.border_color = col
			sb.set_border_width_all(2)
			btn.add_theme_stylebox_override("normal", sb)
			tl.add_theme_color_override("font_color", col)
		else:
			ThemeOA.style_editorial_row(btn, Color(1, 1, 1, 0.24), 0.06)
			tl.add_theme_color_override("font_color", ThemeOA.TEXT_LIGHT)


func _make_top_pill(txt: String, font: Font, col: Color) -> Button:
	var b := Button.new()
	b.text = txt
	b.custom_minimum_size = Vector2(82, 34)
	b.add_theme_font_override("font", font)
	b.add_theme_font_size_override("font_size", 11)
	ThemeOA.style_tab_button(b, false, col)
	return b


func _show_toast(msg: String) -> void:
	_toast_lbl.text = "●  " + msg
	_toast_lbl.modulate.a = 1.0
	var tw := create_tween()
	tw.tween_interval(1.9)
	tw.tween_property(_toast_lbl, "modulate:a", 0.0, 0.40)
