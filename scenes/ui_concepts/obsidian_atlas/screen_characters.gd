extends Control

## Экран ПЕРСОНАЖИ / СБОРКИ в стиле «Обсидиановый Атлас» — СТРОГО как в игре:
## Слева список открытых персонажей (TeamConfig.unlocked_characters),
## по центру витрина героя (чистый сплеш-арт или значок элемента + имя),
## справа 6 вкладок сборки из main_menu.gd: Характеристики, Световой Конус, Реликвии, Умения и Следы, Эйдолоны, Скины.

const UIStyle = preload("res://scenes/ui_concepts/obsidian_atlas/ui_style.gd")

signal toast_requested(msg: String)

const CHAR_TABS: Array[Dictionary] = [
	{"id": "stats", "lbl": "Характеристики"},
	{"id": "cone", "lbl": "Световой Конус"},
	{"id": "relics", "lbl": "Реликвии"},
	{"id": "skills", "lbl": "Умения и Следы"},
	{"id": "eidolons", "lbl": "Эйдолоны"},
	{"id": "skins", "lbl": "Скины"},
]

var _selected_id: String = ""
var _active_subtab: String = "stats"
var _roster_vb: VBoxContainer = null
var _hero_card_slot: Control = null
var _subtab_btns: Dictionary = {}
var _body_vb: VBoxContainer = null
var _hdr_name: Label = null
var _hdr_meta: Label = null
var _hdr_accent: ColorRect = null


func select_character(char_id: String) -> void:
	if char_id != "" and char_id in TeamConfig.unlocked_characters:
		_selected_id = char_id
		_refresh_hero()


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	if not TeamConfig.unlocked_characters.is_empty():
		_selected_id = TeamConfig.unlocked_characters[0]
	_build()
	_refresh_hero()


func _build() -> void:
	var fb := UIStyle.get_font(true)
	var fr := UIStyle.get_font(false)

	# 1. Левый список открытых персонажей
	var left_panel := PanelContainer.new()
	left_panel.position = Vector2(54, 114)
	left_panel.size = Vector2(286, 738)
	left_panel.add_theme_stylebox_override("panel", UIStyle.make_panel_style(UIStyle.PANEL_DARK, Color(1, 1, 1, 0.10), 14, 1, 12, 14))
	add_child(left_panel)

	var lv := VBoxContainer.new()
	lv.add_theme_constant_override("separation", 8)
	left_panel.add_child(lv)

	var lh := Label.new()
	lh.text = "РОСТЕР (%d)" % TeamConfig.unlocked_characters.size()
	lh.add_theme_font_override("font", fb)
	lh.add_theme_font_size_override("font_size", 11)
	lh.add_theme_color_override("font_color", UIStyle.GOLD)
	lv.add_child(lh)

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	lv.add_child(scroll)

	_roster_vb = VBoxContainer.new()
	_roster_vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_roster_vb.add_theme_constant_override("separation", 6)
	scroll.add_child(_roster_vb)

	for cid in TeamConfig.unlocked_characters:
		var cdata := CharacterRegistry.get_character(cid)
		if cdata.is_empty():
			continue
		var elem := int(cdata.get("element", 0))
		var col := CombatConstants.get_element_color(elem)
		var sym := CombatConstants.get_element_symbol(elem)
		var eid := int(TeamConfig.unlocked_eidolons.get(cid, 0))
		var nb := UIStyle.make_editorial_nav_row({
			"title": String(cdata.get("name", cid)),
			"sub": "%s %s" % [sym, CharacterRegistry.get_path_name(int(cdata.get("path", 0)))],
			"badge": "E%d" % eid,
			"col": col,
		}, fb, fr, 250.0, 52.0)
		var id_copy := cid
		nb.pressed.connect(func():
			_selected_id = id_copy
			_refresh_hero()
		)
		_roster_vb.add_child(nb)

	# 2. Центр: портрет выбранного персонажа (чистый арт или элемент + имя)
	_hero_card_slot = Control.new()
	_hero_card_slot.position = Vector2(362, 114)
	_hero_card_slot.size = Vector2(350, 738)
	add_child(_hero_card_slot)

	# 3. Справа: редактор сборки с 6 вкладками игры
	var right_panel := PanelContainer.new()
	right_panel.position = Vector2(734, 114)
	right_panel.size = Vector2(816, 738)
	right_panel.add_theme_stylebox_override("panel", UIStyle.make_panel_style(Color(0.055, 0.062, 0.090, 0.94), UIStyle.GOLD_SOFT, 14, 1, 24, 20))
	add_child(right_panel)

	var rv := VBoxContainer.new()
	rv.add_theme_constant_override("separation", 12)
	right_panel.add_child(rv)

	_hdr_accent = ColorRect.new()
	_hdr_accent.custom_minimum_size = Vector2(68, 4)
	_hdr_accent.color = UIStyle.GOLD
	rv.add_child(_hdr_accent)

	var top_r := HBoxContainer.new()
	rv.add_child(top_r)
	var name_vb := VBoxContainer.new()
	name_vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top_r.add_child(name_vb)

	_hdr_name = Label.new()
	_hdr_name.add_theme_font_override("font", fb)
	_hdr_name.add_theme_font_size_override("font_size", 28)
	_hdr_name.add_theme_color_override("font_color", UIStyle.TEXT_LIGHT)
	name_vb.add_child(_hdr_name)

	_hdr_meta = Label.new()
	_hdr_meta.add_theme_font_override("font", fr)
	_hdr_meta.add_theme_font_size_override("font_size", 12)
	_hdr_meta.add_theme_color_override("font_color", UIStyle.GOLD)
	name_vb.add_child(_hdr_meta)

	var save_btn := UIStyle.make_ghost_button("Сохранить сборку", fb, UIStyle.GOLD)
	save_btn.pressed.connect(func(): toast_requested.emit("Демо: сборка %s (сейв не изменён)" % _hdr_name.text))
	top_r.add_child(save_btn)

	# 6 вкладок сборки (точно как в main_menu.gd)
	var tabs_row := HBoxContainer.new()
	tabs_row.add_theme_constant_override("separation", 6)
	rv.add_child(tabs_row)

	for t in CHAR_TABS:
		var tb := UIStyle.make_ghost_button(String(t["lbl"]), fr, UIStyle.GOLD, String(t["id"]) == _active_subtab)
		tb.add_theme_font_size_override("font_size", 12)
		var tid := String(t["id"])
		tb.pressed.connect(func():
			_active_subtab = tid
			_refresh_subtab()
		)
		tabs_row.add_child(tb)
		_subtab_btns[tid] = tb

	var line := ColorRect.new()
	line.custom_minimum_size = Vector2(0, 1)
	line.color = Color(1, 1, 1, 0.12)
	rv.add_child(line)

	var b_scroll := ScrollContainer.new()
	b_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	b_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	rv.add_child(b_scroll)

	_body_vb = VBoxContainer.new()
	_body_vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_body_vb.add_theme_constant_override("separation", 10)
	b_scroll.add_child(_body_vb)


func _refresh_hero() -> void:
	for ch in _hero_card_slot.get_children():
		ch.queue_free()
	var cdata := CharacterRegistry.get_character(_selected_id)
	if cdata.is_empty():
		return
	var fb := UIStyle.get_font(true)
	var fr := UIStyle.get_font(false)
	var elem := int(cdata.get("element", 0))
	var col := CombatConstants.get_element_color(elem)
	var path_name := CharacterRegistry.get_path_name(int(cdata.get("path", 0)))
	var rar := int(cdata.get("rarity", 4))
	var eid := int(TeamConfig.unlocked_eidolons.get(_selected_id, 0))

	var hero_dict := {
		"id": _selected_id,
		"name": String(cdata.get("name", _selected_id)),
		"element": elem,
		"path_name": path_name,
	}
	var card := UIStyle.make_floating_hero_card(hero_dict, 0, fb, fr, Vector2(350, 738))
	_hero_card_slot.add_child(card)

	_hdr_accent.color = col
	_hdr_name.text = String(cdata.get("name", _selected_id))
	_hdr_meta.text = "%s %s  •  %s  •  %d★  •  Эйдолон E%d" % [
		CombatConstants.get_element_symbol(elem),
		CombatConstants.get_element_name(elem),
		path_name,
		rar,
		eid,
	]
	_hdr_meta.add_theme_color_override("font_color", col)
	_refresh_subtab()


func _refresh_subtab() -> void:
	var fb := UIStyle.get_font(true)
	var fr := UIStyle.get_font(false)
	for k in _subtab_btns.keys():
		var b: Button = _subtab_btns[k]
		var act: bool = (k == _active_subtab)
		b.add_theme_color_override("font_color", Color(0.06, 0.05, 0.04) if act else UIStyle.GOLD)
		b.add_theme_stylebox_override("normal", UIStyle.make_panel_style(UIStyle.GOLD if act else Color(1, 1, 1, 0.04), UIStyle.GOLD if act else Color(1, 1, 1, 0.16), 6, 1, 10, 6))

	for ch in _body_vb.get_children():
		ch.queue_free()

	var cdata := CharacterRegistry.get_character(_selected_id)
	var build: Dictionary = TeamConfig.saved_builds.get(_selected_id, {})

	match _active_subtab:
		"stats":
			_add_info_card("ОБЗОР ПЕРСОНАЖА", String(cdata.get("description", "Описание отсутствует.")), UIStyle.GOLD, fb, fr)
			_add_info_card("ТЕКУЩАЯ СБОРКА", "Уровень: 80  •  Эйдолон: E%d\nКонус: %s" % [
				int(TeamConfig.unlocked_eidolons.get(_selected_id, 0)),
				String(build.get("light_cone", "не выбран")),
			], UIStyle.ICE, fb, fr)

		"cone":
			var eq_id := String(build.get("light_cone", ""))
			var eq_cone := LightConeRegistry.get_cone(eq_id) if eq_id != "" else {}
			if eq_cone.is_empty():
				_add_info_card("СВЕТОВОЙ КОНУС НЕ ЭКИПИРОВАН", "Выберите подходящий конус из списка открытых в профиле (%d шт.)." % TeamConfig.unlocked_light_cones.size(), UIStyle.GOLD, fb, fr)
			else:
				_add_info_card(String(eq_cone.get("name", eq_id)), "%s • %d★\n\n%s" % [
					CharacterRegistry.get_path_name(int(eq_cone.get("path", 0))),
					int(eq_cone.get("rarity", 3)),
					String(eq_cone.get("desc", "")),
				], UIStyle.rarity_color(int(eq_cone.get("rarity", 3))), fb, fr)

		"relics":
			var eq_relics: Dictionary = build.get("relics", {})
			for slot_key in ["head", "hands", "body", "feet", "sphere", "rope"]:
				var s_name := String(RelicSystem.SLOTS.get(slot_key, slot_key))
				var r_uid := String(eq_relics.get(slot_key, ""))
				var txt := "Пустой слот — нажмите, чтобы подобрать реликвию из инвентаря."
				if r_uid != "":
					for inv_r in TeamConfig.relic_inventory:
						if inv_r is Dictionary and String(inv_r.get("uid", "")) == r_uid:
							var set_nm := String(RelicSystem.SET_NAMES.get(String(inv_r.get("set_id", "")), ""))
							txt = "%s  (+%d, %d★)  •  %s: %s" % [set_nm, int(inv_r.get("level", 0)), int(inv_r.get("rarity", 5)), String(inv_r.get("main_stat", "")), str(inv_r.get("main_value", ""))]
							break
				_add_info_card(s_name.to_upper(), txt, UIStyle.GOLD if r_uid != "" else Color(0.55, 0.60, 0.70), fb, fr)

		"skills":
			_add_info_card("УМЕНИЯ И СЛЕДЫ", "Здесь в боевой интеграции размещается текущая интерактивная сетка узлов (Базовая, Навыки Q/E, Сверхспособность, Талант, Следы 1–3, Техника).", UIStyle.ICE, fb, fr)

		"eidolons":
			var unlocked_e: int = int(TeamConfig.unlocked_eidolons.get(_selected_id, 0))
			for e_raw in [1, 2, 4, 6]:
				var e_i: int = int(e_raw)
				var is_on: bool = unlocked_e >= e_i
				_add_info_card("ЭЙДОЛОН E%d  •  %s" % [e_i, "АКТИВИРОВАН" if is_on else "ЗАКРЫТ"], "Эффект эйдолона E%d выбранного персонажа." % e_i, UIStyle.GOLD if is_on else Color(0.45, 0.48, 0.56), fb, fr)

		"skins":
			_add_info_card("СТАНДАРТНЫЙ ОБРАЗ", "Доступные скины персонажа отображаются здесь, если они открыты в профиле.", UIStyle.VIOLET, fb, fr)


func _add_info_card(title: String, body: String, col: Color, fb: Font, fr: Font) -> void:
	var pc := PanelContainer.new()
	pc.add_theme_stylebox_override("panel", UIStyle.make_panel_style(Color(0.08, 0.09, 0.13, 0.88), Color(col.r, col.g, col.b, 0.40), 10, 1, 18, 14))
	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 5)
	pc.add_child(vb)

	var tl := Label.new()
	tl.text = title
	tl.add_theme_font_override("font", fb)
	tl.add_theme_font_size_override("font_size", 13)
	tl.add_theme_color_override("font_color", col)
	vb.add_child(tl)

	var bl := Label.new()
	bl.text = body
	bl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	bl.add_theme_font_override("font", fr)
	bl.add_theme_font_size_override("font_size", 13)
	bl.add_theme_color_override("font_color", UIStyle.TEXT_LIGHT)
	vb.add_child(bl)
	_body_vb.add_child(pc)
