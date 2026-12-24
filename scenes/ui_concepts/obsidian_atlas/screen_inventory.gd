extends Control

## Экран ИНВЕНТАРЯ в стиле «Обсидиановый Атлас» — СТРОГО как в игре:
## Ровно 3 вкладки: «Персонажи», «Световые конусы», «Реликвии» (никаких материалов/расходников!).
## Реальные данные читаются из TeamConfig.unlocked_characters, unlocked_light_cones, relic_inventory.

const UIStyle = preload("res://scenes/ui_concepts/obsidian_atlas/ui_style.gd")

signal toast_requested(msg: String)

var _active_tab: String = "characters" # "characters" | "cones" | "relics"
var _slot_filter: String = ""
var _grid: GridContainer = null
var _filter_row: HBoxContainer = null
var _det_accent: ColorRect = null
var _det_tag: Label = null
var _det_title: Label = null
var _det_sub: Label = null
var _det_desc: Label = null
var _tab_btns: Dictionary = {}


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_build()
	_switch_tab("characters")


func _build() -> void:
	var fb := UIStyle.get_font(true)
	var fr := UIStyle.get_font(false)

	# Левая колонка: ровно 3 категории инвентаря игры
	var left := VBoxContainer.new()
	left.position = Vector2(54, 114)
	left.custom_minimum_size = Vector2(316, 0)
	left.add_theme_constant_override("separation", 10)
	add_child(left)

	var h := Label.new()
	h.text = "РАЗДЕЛЫ ИНВЕНТАРЯ"
	h.add_theme_font_override("font", fb)
	h.add_theme_font_size_override("font_size", 11)
	h.add_theme_color_override("font_color", UIStyle.GOLD)
	left.add_child(h)

	var tabs := [
		{"id": "characters", "title": "ПЕРСОНАЖИ", "sub": "Открыто: %d" % TeamConfig.unlocked_characters.size(), "col": UIStyle.GOLD},
		{"id": "cones", "title": "СВЕТОВЫЕ КОНУСЫ", "sub": "Открыто: %d" % TeamConfig.unlocked_light_cones.size(), "col": UIStyle.ICE},
		{"id": "relics", "title": "РЕЛИКВИИ", "sub": "На складе: %d" % TeamConfig.relic_inventory.size(), "col": UIStyle.VIOLET},
	]
	for t in tabs:
		var nb := UIStyle.make_editorial_nav_row(t, fb, fr, 316.0, 62.0)
		var tid := String(t["id"])
		nb.pressed.connect(func(): _switch_tab(tid))
		left.add_child(nb)
		_tab_btns[tid] = nb

	# Центральная сетка
	var center := PanelContainer.new()
	center.position = Vector2(394, 114)
	center.size = Vector2(746, 738)
	center.add_theme_stylebox_override("panel", UIStyle.make_panel_style(UIStyle.PANEL_DARK, Color(1, 1, 1, 0.10), 14, 1, 20, 18))
	add_child(center)

	var cv := VBoxContainer.new()
	cv.add_theme_constant_override("separation", 12)
	center.add_child(cv)

	_filter_row = HBoxContainer.new()
	_filter_row.add_theme_constant_override("separation", 8)
	cv.add_child(_filter_row)

	var slot_filters := [
		{"id": "", "lbl": "Все"},
		{"id": "head", "lbl": "Голова"},
		{"id": "hands", "lbl": "Руки"},
		{"id": "body", "lbl": "Тело"},
		{"id": "feet", "lbl": "Ноги"},
		{"id": "sphere", "lbl": "Сфера"},
		{"id": "rope", "lbl": "Вязь"},
	]
	for sf in slot_filters:
		var sb := UIStyle.make_ghost_button(String(sf["lbl"]), fr, UIStyle.GOLD, false)
		var sid := String(sf["id"])
		sb.pressed.connect(func():
			_slot_filter = sid
			_render_grid()
		)
		_filter_row.add_child(sb)

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	cv.add_child(scroll)

	_grid = GridContainer.new()
	_grid.columns = 4
	_grid.add_theme_constant_override("h_separation", 12)
	_grid.add_theme_constant_override("v_separation", 12)
	scroll.add_child(_grid)

	# Правая панель деталей
	var det := PanelContainer.new()
	det.position = Vector2(1162, 114)
	det.size = Vector2(388, 738)
	det.add_theme_stylebox_override("panel", UIStyle.make_panel_style(Color(0.055, 0.062, 0.088, 0.94), UIStyle.GOLD_SOFT, 14, 1, 24, 22))
	add_child(det)

	var dv := VBoxContainer.new()
	dv.add_theme_constant_override("separation", 12)
	det.add_child(dv)

	_det_accent = ColorRect.new()
	_det_accent.custom_minimum_size = Vector2(56, 4)
	_det_accent.color = UIStyle.GOLD
	dv.add_child(_det_accent)

	_det_tag = Label.new()
	_det_tag.add_theme_font_override("font", fb)
	_det_tag.add_theme_font_size_override("font_size", 11)
	_det_tag.add_theme_color_override("font_color", UIStyle.GOLD)
	dv.add_child(_det_tag)

	_det_title = Label.new()
	_det_title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_det_title.add_theme_font_override("font", fb)
	_det_title.add_theme_font_size_override("font_size", 24)
	_det_title.add_theme_color_override("font_color", UIStyle.TEXT_LIGHT)
	dv.add_child(_det_title)

	_det_sub = Label.new()
	_det_sub.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_det_sub.add_theme_font_override("font", fb)
	_det_sub.add_theme_font_size_override("font_size", 13)
	_det_sub.add_theme_color_override("font_color", UIStyle.ICE)
	dv.add_child(_det_sub)

	var line := ColorRect.new()
	line.custom_minimum_size = Vector2(0, 1)
	line.color = Color(1, 1, 1, 0.12)
	dv.add_child(line)

	_det_desc = Label.new()
	_det_desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_det_desc.add_theme_font_override("font", fr)
	_det_desc.add_theme_font_size_override("font_size", 13)
	_det_desc.add_theme_color_override("font_color", UIStyle.TEXT_MUTED)
	dv.add_child(_det_desc)


func _switch_tab(tab_id: String) -> void:
	_active_tab = tab_id
	_filter_row.visible = (tab_id == "relics")
	_render_grid()


func _render_grid() -> void:
	for ch in _grid.get_children():
		ch.queue_free()
	var fb := UIStyle.get_font(true)
	var fr := UIStyle.get_font(false)
	var first_shown := false

	if _active_tab == "characters":
		for cid in TeamConfig.unlocked_characters:
			var cdata := CharacterRegistry.get_character(cid)
			if cdata.is_empty():
				continue
			var elem := int(cdata.get("element", 0))
			var col := CombatConstants.get_element_color(elem)
			var sym := CombatConstants.get_element_symbol(elem)
			var eid := int(TeamConfig.unlocked_eidolons.get(cid, 0))
			var cname := String(cdata.get("name", cid))
			var sub := "%s %s • E%d" % [sym, CombatConstants.get_element_name(elem), eid]
			var desc := String(cdata.get("description", ""))
			var card := _make_inv_card(cname, "%s  •  E%d" % [sym, eid], CharacterRegistry.get_path_name(int(cdata.get("path", 0))), col, fb, fr)
			card.pressed.connect(func(): _show_detail("ПЕРСОНАЖ", cname, sub, desc, col))
			_grid.add_child(card)
			if not first_shown:
				_show_detail("ПЕРСОНАЖ", cname, sub, desc, col)
				first_shown = true

	elif _active_tab == "cones":
		for cone_id in TeamConfig.unlocked_light_cones:
			var cone := LightConeRegistry.get_cone(cone_id)
			if cone.is_empty():
				continue
			var rar := int(cone.get("rarity", 3))
			var col := UIStyle.rarity_color(rar)
			var cname := String(cone.get("name", cone_id))
			var p_name := CharacterRegistry.get_path_name(int(cone.get("path", 0)))
			var desc := String(cone.get("desc", ""))
			var card := _make_inv_card(cname, "★".repeat(mini(rar, 5)), p_name, col, fb, fr)
			card.pressed.connect(func(): _show_detail("СВЕТОВОЙ КОНУС", cname, "%s • %d★" % [p_name, rar], desc, col))
			_grid.add_child(card)
			if not first_shown:
				_show_detail("СВЕТОВОЙ КОНУС", cname, "%s • %d★" % [p_name, rar], desc, col)
				first_shown = true

	elif _active_tab == "relics":
		var shown := 0
		for r in TeamConfig.relic_inventory:
			if not (r is Dictionary):
				continue
			var slot := str(r.get("slot", ""))
			if _slot_filter != "" and slot != _slot_filter:
				continue
			shown += 1
			if shown > 40:
				break
			var rar := int(r.get("rarity", 5))
			var col := UIStyle.rarity_color(rar)
			var set_id := str(r.get("set_id", ""))
			var set_name := str(RelicSystem.SET_NAMES.get(set_id, set_id))
			var slot_name := str(RelicSystem.SLOTS.get(slot, slot))
			var lvl := int(r.get("level", 0))
			var main_s := "%s: %s" % [str(r.get("main_stat", "")), str(r.get("main_value", ""))]
			var desc := str(RelicSystem.SET_DESCRIPTIONS.get(set_id, ""))
			var card := _make_inv_card(set_name, "+%d • %s" % [lvl, slot_name], main_s, col, fb, fr)
			card.pressed.connect(func(): _show_detail(slot_name.to_upper(), set_name, "Ур. +%d • %d★ • %s" % [lvl, rar, main_s], desc, col))
			_grid.add_child(card)
			if not first_shown:
				_show_detail(slot_name.to_upper(), set_name, "Ур. +%d • %d★ • %s" % [lvl, rar, main_s], desc, col)
				first_shown = true
		if not first_shown:
			_show_detail("РЕЛИКВИИ", "Пусто", "В выбранном слоте нет реликвий", "Добудьте реликвии в разделе «Добыча реликвий» → Пещеры коррозии или Планарные украшения.", UIStyle.GOLD)


func _make_inv_card(title: String, top_tag: String, bot_tag: String, col: Color, fb: Font, fr: Font) -> Button:
	var btn := Button.new()
	btn.custom_minimum_size = Vector2(166, 138)
	btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	var sb_n := UIStyle.make_panel_style(Color(0.08, 0.09, 0.125, 0.90), Color(col.r, col.g, col.b, 0.45), 10, 1, 12, 10)
	var sb_h := UIStyle.make_panel_style(Color(col.r * 0.16 + 0.06, col.g * 0.15 + 0.06, col.b * 0.15 + 0.08, 0.96), col, 10, 2, 12, 10)
	btn.add_theme_stylebox_override("normal", sb_n)
	btn.add_theme_stylebox_override("hover", sb_h)
	btn.add_theme_stylebox_override("pressed", sb_h)
	btn.add_theme_stylebox_override("focus", sb_n)

	var mc := MarginContainer.new()
	mc.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mc.add_theme_constant_override("margin_left", 10)
	mc.add_theme_constant_override("margin_right", 10)
	mc.add_theme_constant_override("margin_top", 10)
	mc.add_theme_constant_override("margin_bottom", 10)
	mc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	btn.add_child(mc)

	var vb := VBoxContainer.new()
	vb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vb.add_theme_constant_override("separation", 4)
	mc.add_child(vb)

	var tl := Label.new()
	tl.text = top_tag
	tl.add_theme_font_override("font", fb)
	tl.add_theme_font_size_override("font_size", 10)
	tl.add_theme_color_override("font_color", col)
	vb.add_child(tl)

	var nm := Label.new()
	nm.text = title
	nm.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	nm.add_theme_font_override("font", fb)
	nm.add_theme_font_size_override("font_size", 13)
	nm.add_theme_color_override("font_color", UIStyle.TEXT_LIGHT)
	vb.add_child(nm)

	var sp := Control.new()
	sp.size_flags_vertical = Control.SIZE_EXPAND_FILL
	sp.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vb.add_child(sp)

	var bl := Label.new()
	bl.text = bot_tag
	bl.clip_text = true
	bl.add_theme_font_override("font", fr)
	bl.add_theme_font_size_override("font_size", 10)
	bl.add_theme_color_override("font_color", UIStyle.TEXT_MUTED)
	vb.add_child(bl)
	return btn


func _show_detail(tag: String, title: String, sub: String, desc: String, col: Color) -> void:
	_det_accent.color = col
	_det_tag.text = tag
	_det_tag.add_theme_color_override("font_color", col)
	_det_title.text = title
	_det_sub.text = sub
	_det_desc.text = desc
