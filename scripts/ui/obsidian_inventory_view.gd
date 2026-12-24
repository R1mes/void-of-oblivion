extends Control

## Премиальный экран «Инвентарь» в стиле «Обсидиановый Атлас».
## - Персонажи: клик открывает родное окно Эйдолонов (_show_eidolon_details_modal).
## - Световые конусы: клик открывает родное окно конуса и кому он подходит.
## - Реликвии: кнопки «Улучшить», «Разобрать» и режим «Выбрать реликвии» для массового разбора.

const ThemeOA = preload("res://scripts/ui/obsidian_atlas_theme.gd")

signal back_requested
signal tab_changed(tab_id: String)
signal open_character_build(char_id: String)
signal eidolon_modal_requested(char_id: String)
signal cone_modal_requested(cone_id: String)
signal upgrade_relic_requested(relic: Dictionary)
signal relics_salvaged(count: int, shards_gained: int)

var _tab: String = "characters"
var _slot_filter: String = ""
var _multi_select: bool = false
var _selected_uids: Dictionary = {}
var _selected_relic: Dictionary = {}
var _selected_char_id: String = ""

var _tab_btns: Dictionary = {}
var _filter_row: HBoxContainer = null
var _btn_multi_toggle: Button = null
var _btn_salvage_multi: Button = null
var _grid: GridContainer = null
var _det_accent: ColorRect = null
var _det_tag: Label = null
var _det_title: Label = null
var _det_sub: Label = null
var _det_desc: Label = null
var _det_extra: Label = null
var _det_art_wrap: Control = null
var _det_action_btn: Button = null
var _relic_actions_row: HBoxContainer = null
var _btn_upgrade_relic: Button = null
var _btn_salvage_one: Button = null
var btn_tab_relics: Button = null
var tut_salvage_btn: Button = null
var btn_back: Button = null
var _built: bool = false


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_build()
	_built = true
	refresh()


func refresh() -> void:
	if not _built:
		return
	for k in _tab_btns.keys():
		var b: Button = _tab_btns[k]
		var col := ThemeOA.GOLD if k == "characters" else (ThemeOA.ICE if k == "cones" else ThemeOA.VIOLET)
		ThemeOA.style_tab_button(b, k == _tab, col)
	if _tab_btns.has("characters"):
		(_tab_btns["characters"] as Button).text = "ПЕРСОНАЖИ (%d)" % TeamConfig.unlocked_characters.size()
	if _tab_btns.has("cones"):
		(_tab_btns["cones"] as Button).text = "СВЕТОВЫЕ КОНУСЫ (%d)" % TeamConfig.unlocked_light_cones.size()
	if _tab_btns.has("relics"):
		(_tab_btns["relics"] as Button).text = "РЕЛИКВИИ (%d)" % TeamConfig.relic_inventory.size()

	_filter_row.visible = (_tab == "relics")
	if _tab != "relics":
		_multi_select = false
		_selected_uids.clear()
	_update_multi_buttons()
	_render_grid()


func _update_multi_buttons() -> void:
	if _btn_multi_toggle:
		_btn_multi_toggle.text = "✓  ГОТОВО" if _multi_select else "☑  ВЫБРАТЬ РЕЛИКВИИ"
		ThemeOA.style_tab_button(_btn_multi_toggle, _multi_select, ThemeOA.GOLD)
	if _btn_salvage_multi:
		var cnt := _selected_uids.size()
		_btn_salvage_multi.visible = _multi_select
		_btn_salvage_multi.text = "🗑  РАЗОБРАТЬ (%d)" % cnt
		_btn_salvage_multi.disabled = (cnt == 0)


func _shards_for_relic(r: Dictionary) -> int:
	var rar := int(r.get("rarity", 3))
	if rar >= 5:
		return 15
	elif rar == 4:
		return 10
	return 5


func _salvage_uids(uids: Array[String]) -> void:
	var removed := 0
	var gained := 0
	for uid in uids:
		var found: Dictionary = {}
		for inv_r in TeamConfig.relic_inventory:
			if inv_r is Dictionary and str(inv_r.get("uid", "")) == uid:
				found = inv_r
				break
		if found.is_empty():
			continue
		if str(found.get("equipped_to", "")) != "":
			continue
		gained += _shards_for_relic(found)
		if TeamConfig.remove_relic(uid):
			removed += 1
	if removed > 0:
		TeamConfig.add_relic_shards(gained)
		TeamConfig.save_game(false)
		relics_salvaged.emit(removed, gained)
	_selected_uids.clear()
	_selected_relic = {}
	refresh()


func _build() -> void:
	var fb := ThemeOA.get_font(true)
	var fr := ThemeOA.get_font(false)

	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 42)
	margin.add_theme_constant_override("margin_right", 42)
	margin.add_theme_constant_override("margin_top", 20)
	margin.add_theme_constant_override("margin_bottom", 22)
	add_child(margin)

	var main_vb := VBoxContainer.new()
	main_vb.add_theme_constant_override("separation", 14)
	margin.add_child(main_vb)

	# Шапка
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

	var h_lbl := Label.new()
	h_lbl.text = "ИНВЕНТАРЬ"
	h_lbl.add_theme_font_override("font", fb)
	h_lbl.add_theme_font_size_override("font_size", 24)
	h_lbl.add_theme_color_override("font_color", ThemeOA.TEXT_LIGHT)
	top.add_child(h_lbl)

	var sp := Control.new()
	sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(sp)

	for t in [
		{"id": "characters", "lbl": "ПЕРСОНАЖИ"},
		{"id": "cones", "lbl": "СВЕТОВЫЕ КОНУСЫ"},
		{"id": "relics", "lbl": "РЕЛИКВИИ"},
	]:
		var tb := Button.new()
		tb.text = str(t["lbl"])
		tb.custom_minimum_size = Vector2(196, 40)
		var tid := str(t["id"])
		tb.pressed.connect(func():
			_tab = tid
			refresh()
			tab_changed.emit(tid)
		)
		top.add_child(tb)
		_tab_btns[tid] = tb
		if tid == "relics":
			btn_tab_relics = tb

	var div := ColorRect.new()
	div.custom_minimum_size = Vector2(0, 1)
	div.color = Color(0.92, 0.74, 0.34, 0.32)
	main_vb.add_child(div)

	# Тело
	var body := HBoxContainer.new()
	body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body.add_theme_constant_override("separation", 20)
	main_vb.add_child(body)

	var left_panel := PanelContainer.new()
	left_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	left_panel.add_theme_stylebox_override("panel", ThemeOA.make_panel_style(Color(0.050, 0.056, 0.088, 0.88), Color(1, 1, 1, 0.10), 14, 1, 20, 18))
	body.add_child(left_panel)

	var lv := VBoxContainer.new()
	lv.add_theme_constant_override("separation", 12)
	left_panel.add_child(lv)

	# Строка фильтров и мультивыбора для реликвий
	_filter_row = HBoxContainer.new()
	_filter_row.add_theme_constant_override("separation", 6)
	lv.add_child(_filter_row)

	for sf in [
		{"id": "", "lbl": "Все"},
		{"id": "head", "lbl": "Голова"},
		{"id": "hands", "lbl": "Руки"},
		{"id": "body", "lbl": "Тело"},
		{"id": "feet", "lbl": "Ноги"},
		{"id": "sphere", "lbl": "Сфера"},
		{"id": "rope", "lbl": "Вязь"},
	]:
		var b := Button.new()
		b.text = str(sf["lbl"])
		b.add_theme_font_override("font", fr)
		b.add_theme_font_size_override("font_size", 11)
		b.add_theme_stylebox_override("normal", ThemeOA.make_panel_style(Color(0.075, 0.084, 0.124, 0.86), ThemeOA.GOLD_SOFT, 6, 1, 9, 4))
		var sid := str(sf["id"])
		b.pressed.connect(func():
			_slot_filter = sid
			_render_grid()
		)
		_filter_row.add_child(b)

	var fsp := Control.new()
	fsp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_filter_row.add_child(fsp)

	_btn_multi_toggle = Button.new()
	_btn_multi_toggle.custom_minimum_size = Vector2(180, 34)
	_btn_multi_toggle.add_theme_font_size_override("font_size", 11)
	_btn_multi_toggle.pressed.connect(func():
		_multi_select = not _multi_select
		if not _multi_select:
			_selected_uids.clear()
		_update_multi_buttons()
		_render_grid()
	)
	_filter_row.add_child(_btn_multi_toggle)

	_btn_salvage_multi = Button.new()
	_btn_salvage_multi.custom_minimum_size = Vector2(160, 34)
	_btn_salvage_multi.visible = false
	_btn_salvage_multi.add_theme_font_override("font", fb)
	_btn_salvage_multi.add_theme_font_size_override("font_size", 11)
	ThemeOA.style_editorial_row(_btn_salvage_multi, ThemeOA.CRIMSON, 0.05)
	_btn_salvage_multi.add_theme_color_override("font_color", Color(1.0, 0.56, 0.58))
	_btn_salvage_multi.pressed.connect(func():
		var list: Array[String] = []
		for k in _selected_uids.keys():
			list.append(str(k))
		_salvage_uids(list)
	)
	_filter_row.add_child(_btn_salvage_multi)

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	lv.add_child(scroll)

	_grid = GridContainer.new()
	_grid.columns = 5
	_grid.add_theme_constant_override("h_separation", 12)
	_grid.add_theme_constant_override("v_separation", 12)
	scroll.add_child(_grid)

	# Правое досье
	var det := PanelContainer.new()
	det.custom_minimum_size = Vector2(390, 0)
	det.add_theme_stylebox_override("panel", ThemeOA.make_panel_style(Color(0.052, 0.060, 0.092, 0.94), ThemeOA.GOLD_SOFT, 16, 1, 24, 22))
	body.add_child(det)

	var dv := VBoxContainer.new()
	dv.add_theme_constant_override("separation", 10)
	det.add_child(dv)

	_det_accent = ColorRect.new()
	_det_accent.custom_minimum_size = Vector2(64, 4)
	_det_accent.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	dv.add_child(_det_accent)

	_det_art_wrap = Control.new()
	_det_art_wrap.custom_minimum_size = Vector2(342, 200)
	dv.add_child(_det_art_wrap)

	_det_tag = Label.new()
	_det_tag.add_theme_font_override("font", fb)
	_det_tag.add_theme_font_size_override("font_size", 11)
	dv.add_child(_det_tag)

	_det_title = Label.new()
	_det_title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_det_title.add_theme_font_override("font", fb)
	_det_title.add_theme_font_size_override("font_size", 22)
	_det_title.add_theme_color_override("font_color", ThemeOA.TEXT_LIGHT)
	dv.add_child(_det_title)

	_det_sub = Label.new()
	_det_sub.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_det_sub.add_theme_font_override("font", fb)
	_det_sub.add_theme_font_size_override("font_size", 12)
	_det_sub.add_theme_color_override("font_color", ThemeOA.ICE)
	dv.add_child(_det_sub)

	var line := ColorRect.new()
	line.custom_minimum_size = Vector2(0, 1)
	line.color = Color(1, 1, 1, 0.10)
	dv.add_child(line)

	var d_scroll := ScrollContainer.new()
	d_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	d_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	dv.add_child(d_scroll)
	var dvb := VBoxContainer.new()
	dvb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	dvb.add_theme_constant_override("separation", 8)
	d_scroll.add_child(dvb)

	_det_desc = Label.new()
	_det_desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_det_desc.add_theme_font_override("font", fr)
	_det_desc.add_theme_font_size_override("font_size", 13)
	_det_desc.add_theme_color_override("font_color", ThemeOA.TEXT_LIGHT)
	dvb.add_child(_det_desc)

	_det_extra = Label.new()
	_det_extra.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_det_extra.add_theme_font_override("font", fr)
	_det_extra.add_theme_font_size_override("font_size", 12)
	_det_extra.add_theme_color_override("font_color", ThemeOA.TEXT_MUTED)
	dvb.add_child(_det_extra)

	_det_action_btn = Button.new()
	_det_action_btn.text = "ОТКРЫТЬ СБОРКУ"
	_det_action_btn.custom_minimum_size = Vector2(0, 48)
	_det_action_btn.add_theme_font_override("font", fb)
	_det_action_btn.add_theme_color_override("font_color", Color(0.06, 0.05, 0.04))
	_det_action_btn.add_theme_color_override("font_hover_color", Color(0.06, 0.05, 0.04))
	ThemeOA.style_primary_cta(_det_action_btn, 0.06)
	_det_action_btn.visible = false
	_det_action_btn.pressed.connect(func():
		if _selected_char_id != "":
			open_character_build.emit(_selected_char_id)
	)
	dv.add_child(_det_action_btn)

	# Кнопки «Улучшить» и «Разобрать» под реликвиями
	_relic_actions_row = HBoxContainer.new()
	_relic_actions_row.add_theme_constant_override("separation", 10)
	_relic_actions_row.visible = false
	dv.add_child(_relic_actions_row)

	_btn_upgrade_relic = Button.new()
	_btn_upgrade_relic.text = "⬆  УЛУЧШИТЬ"
	_btn_upgrade_relic.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_btn_upgrade_relic.custom_minimum_size = Vector2(0, 48)
	_btn_upgrade_relic.add_theme_font_override("font", fb)
	_btn_upgrade_relic.add_theme_color_override("font_color", Color(0.06, 0.05, 0.04))
	_btn_upgrade_relic.add_theme_color_override("font_hover_color", Color(0.06, 0.05, 0.04))
	ThemeOA.style_primary_cta(_btn_upgrade_relic, 0.05)
	_btn_upgrade_relic.pressed.connect(func():
		if not _selected_relic.is_empty():
			upgrade_relic_requested.emit(_selected_relic)
	)
	_relic_actions_row.add_child(_btn_upgrade_relic)

	_btn_salvage_one = Button.new()
	_btn_salvage_one.text = "🗑  РАЗОБРАТЬ"
	_btn_salvage_one.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_btn_salvage_one.custom_minimum_size = Vector2(0, 48)
	_btn_salvage_one.add_theme_font_override("font", fb)
	_btn_salvage_one.add_theme_color_override("font_color", Color(1.0, 0.56, 0.58))
	ThemeOA.style_editorial_row(_btn_salvage_one, ThemeOA.CRIMSON, 0.05)
	_btn_salvage_one.pressed.connect(func():
		if not _selected_relic.is_empty():
			var uid := str(_selected_relic.get("uid", ""))
			if uid != "":
				_salvage_uids([uid])
	)
	_relic_actions_row.add_child(_btn_salvage_one)


func _render_grid() -> void:
	for ch in _grid.get_children():
		_grid.remove_child(ch)
		ch.queue_free()
	var fb := ThemeOA.get_font(true)
	var fr := ThemeOA.get_font(false)
	var first_done := false

	if _tab == "characters":
		for cid in TeamConfig.unlocked_characters:
			var cdata := CharacterRegistry.get_character(cid)
			if cdata.is_empty():
				continue
			var elem := int(cdata.get("element", 0))
			var col := CombatConstants.get_element_color(elem)
			var sym := CombatConstants.get_element_symbol(elem)
			var ename := CombatConstants.get_element_name(elem)
			var pname := CharacterRegistry.get_path_name(int(cdata.get("path", 0)))
			var cname := str(cdata.get("name", cid))
			var eid := int(TeamConfig.get_saved_build(cid).get("eidolon", 0))
			var rar := int(cdata.get("rarity", 4))
			var sp := CharacterRegistry.get_character_splash_path(cid)
			var card := _make_card(cname, "%s • E%d" % [sym, eid], pname, col, sp, sym, false, fb, fr)
			# По требованию: нажатие на Персонажа сразу открывает окно его Эйдолонов!
			card.pressed.connect(func():
				_show_char_detail(cid, cname, "%s %s • %s • %d★ • E%d" % [sym, ename, pname, rar, eid], str(cdata.get("description", "")), col, sp, sym)
				eidolon_modal_requested.emit(cid)
			)
			_grid.add_child(card)
			if not first_done:
				_show_char_detail(cid, cname, "%s %s • %s • %d★ • E%d" % [sym, ename, pname, rar, eid], str(cdata.get("description", "")), col, sp, sym)
				first_done = true

	elif _tab == "cones":
		for cone_id in TeamConfig.unlocked_light_cones:
			var cone := LightConeRegistry.get_cone(cone_id)
			if cone.is_empty():
				continue
			var rar := int(cone.get("rarity", 3))
			var col := ThemeOA.GOLD if rar >= 5 else (ThemeOA.VIOLET if rar == 4 else ThemeOA.ICE)
			var cname := str(cone.get("name", cone_id))
			var pname := CharacterRegistry.get_path_name(int(cone.get("path", 0)))
			var desc := str(cone.get("desc", ""))
			var card := _make_card(cname, "★".repeat(mini(rar, 5)), pname, col, "", "⚔", false, fb, fr)
			# По требованию: нажатие на конус сразу открывает окно конуса и кому он подходит!
			card.pressed.connect(func():
				_show_plain_detail("СВЕТОВОЙ КОНУС", cname, "%s • %d★" % [pname, rar], desc, "", col, "⚔")
				cone_modal_requested.emit(cone_id)
			)
			_grid.add_child(card)
			if not first_done:
				_show_plain_detail("СВЕТОВОЙ КОНУС", cname, "%s • %d★" % [pname, rar], desc, "", col, "⚔")
				first_done = true

	elif _tab == "relics":
		var shown := 0
		for r in TeamConfig.relic_inventory:
			if not (r is Dictionary):
				continue
			var slot := str(r.get("slot", ""))
			if _slot_filter != "" and slot != _slot_filter:
				continue
			shown += 1
			if shown > 120:
				break
			var uid := str(r.get("uid", ""))
			var eq := str(r.get("equipped_to", ""))
			var is_sel := _selected_uids.has(uid)
			var is_viewing := (not _multi_select and uid != "" and str(_selected_relic.get("uid", "")) == uid)
			var rar := int(r.get("rarity", 5))
			var col := ThemeOA.GOLD if (is_sel or is_viewing) else (ThemeOA.GOLD if rar >= 5 else (ThemeOA.VIOLET if rar == 4 else ThemeOA.ICE))
			var set_id := str(r.get("set_id", ""))
			var set_name := str(RelicSystem.SET_NAMES.get(set_id, set_id))
			var slot_name := str(RelicSystem.SLOTS.get(slot, slot))
			var lvl := int(r.get("level", 0))
			var main_obj = r.get("main_stat", {})
			var main_s := ""
			if main_obj is Dictionary:
				var mt := str(main_obj.get("type", ""))
				var mv := float(main_obj.get("value", 0.0))
				main_s = "%s +%s" % [RelicSystem.format_stat_name(mt), RelicSystem.format_stat_value(mt, mv)]
			var subs_txt := ""
			for s_item in r.get("substats", []):
				if s_item is Dictionary:
					var st := str(s_item.get("type", s_item.get("stat", "")))
					var sv := float(s_item.get("value", 0.0))
					subs_txt += "• %s  +%s\n" % [RelicSystem.format_stat_name(st), RelicSystem.format_stat_value(st, sv)]
			var bonus := str(RelicSystem.SET_DESCRIPTIONS.get(set_id, ""))
			var tag_top := ("✓ " if is_sel else "") + "+%d • %s" % [lvl, slot_name]
			if eq != "":
				tag_top += " • НАДЕТО"
			var card := _make_card(set_name, tag_top, main_s, col, "", "🛡", is_sel or is_viewing, fb, fr)
			var r_copy: Dictionary = r
			card.pressed.connect(func():
				if _multi_select:
					if eq != "":
						return # Надетые реликвии не выбираются для разбора
					if _selected_uids.has(uid):
						_selected_uids.erase(uid)
					else:
						_selected_uids[uid] = true
					_update_multi_buttons()
					_render_grid()
				else:
					_show_relic_detail(r_copy, slot_name, set_name, lvl, rar, main_s, subs_txt.strip_edges(), bonus, col)
					_render_grid()
			)
			_grid.add_child(card)
			if not first_done and _selected_relic.is_empty():
				_show_relic_detail(r_copy, slot_name, set_name, lvl, rar, main_s, subs_txt.strip_edges(), bonus, col)
				first_done = true
			elif str(_selected_relic.get("uid", "")) == uid:
				_show_relic_detail(r_copy, slot_name, set_name, lvl, rar, main_s, subs_txt.strip_edges(), bonus, col)
				first_done = true
		if not first_done:
			_selected_relic = {}
			_show_plain_detail("РЕЛИКВИИ", "Пусто", "В выбранном слоте нет реликвий", "Добудьте их в разделе «Добыча реликвий».", "", ThemeOA.GOLD, "🛡")


func _make_card(title: String, top_tag: String, bot_tag: String, col: Color, splash_path: String, sym: String, highlight: bool, fb: Font, fr: Font) -> Button:
	var btn := Button.new()
	btn.custom_minimum_size = Vector2(180, 152)
	btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	btn.clip_children = CanvasItem.CLIP_CHILDREN_ONLY
	var mask_sb := StyleBoxFlat.new()
	mask_sb.bg_color = Color(1, 1, 1, 1)
	mask_sb.set_corner_radius_all(10)
	btn.add_theme_stylebox_override("normal", mask_sb)
	btn.add_theme_stylebox_override("hover", mask_sb)
	btn.add_theme_stylebox_override("pressed", mask_sb)
	btn.add_theme_stylebox_override("focus", mask_sb)

	var bg := ColorRect.new()
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg.color = Color(col.r * 0.28 + 0.08, col.g * 0.24 + 0.06, col.b * 0.16 + 0.05, 1.0) if highlight else Color(col.r * 0.14 + 0.05, col.g * 0.14 + 0.05, col.b * 0.16 + 0.08, 1.0)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	btn.add_child(bg)

	if splash_path != "" and ResourceLoader.exists(splash_path):
		var tr := TextureRect.new()
		tr.texture = load(splash_path) as Texture2D
		tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		tr.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
		btn.add_child(tr)
	else:
		var sl := Label.new()
		sl.text = sym
		sl.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
		sl.offset_left = -30
		sl.offset_right = 30
		sl.offset_top = -36
		sl.offset_bottom = 12
		sl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		sl.add_theme_font_override("font", fb)
		sl.add_theme_font_size_override("font_size", 32)
		sl.add_theme_color_override("font_color", Color(col.r, col.g, col.b, 0.78))
		sl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		btn.add_child(sl)

	var grad := Gradient.new()
	grad.offsets = PackedFloat32Array([0.0, 0.45, 1.0])
	grad.colors = PackedColorArray([Color(0.02, 0.025, 0.04, 0.25), Color(0.02, 0.025, 0.04, 0.20), Color(0.02, 0.025, 0.04, 0.94)])
	var gt := GradientTexture2D.new()
	gt.gradient = grad
	gt.fill_from = Vector2(0.5, 0.0)
	gt.fill_to = Vector2(0.5, 1.0)
	var shade := TextureRect.new()
	shade.texture = gt
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	btn.add_child(shade)

	var frame := Panel.new()
	frame.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	frame.add_theme_stylebox_override("panel", ThemeOA.make_panel_style(Color(0, 0, 0, 0), col if highlight else Color(col.r, col.g, col.b, 0.55), 10, 3 if highlight else 1, 0, 0))
	btn.add_child(frame)

	var t_lbl := Label.new()
	t_lbl.text = top_tag
	t_lbl.position = Vector2(10, 7)
	t_lbl.add_theme_font_override("font", fb)
	t_lbl.add_theme_font_size_override("font_size", 10)
	t_lbl.add_theme_color_override("font_color", col)
	t_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	btn.add_child(t_lbl)

	var b_vb := VBoxContainer.new()
	b_vb.position = Vector2(10, 96)
	b_vb.size = Vector2(160, 48)
	b_vb.alignment = BoxContainer.ALIGNMENT_END
	b_vb.add_theme_constant_override("separation", 1)
	b_vb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	btn.add_child(b_vb)

	var nm := Label.new()
	nm.text = title
	nm.clip_text = true
	nm.add_theme_font_override("font", fb)
	nm.add_theme_font_size_override("font_size", 12)
	nm.add_theme_color_override("font_color", ThemeOA.TEXT_LIGHT)
	b_vb.add_child(nm)

	var bl := Label.new()
	bl.text = bot_tag
	bl.clip_text = true
	bl.add_theme_font_override("font", fr)
	bl.add_theme_font_size_override("font_size", 10)
	bl.add_theme_color_override("font_color", ThemeOA.TEXT_MUTED)
	b_vb.add_child(bl)
	return btn


func _set_det_art(splash_path: String, sym: String, col: Color) -> void:
	for ch in _det_art_wrap.get_children():
		ch.queue_free()
	var mask := Panel.new()
	mask.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mask.clip_children = CanvasItem.CLIP_CHILDREN_ONLY
	var msb := StyleBoxFlat.new()
	msb.bg_color = Color(1, 1, 1, 1)
	msb.set_corner_radius_all(12)
	mask.add_theme_stylebox_override("panel", msb)
	_det_art_wrap.add_child(mask)

	var bg := ColorRect.new()
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg.color = Color(col.r * 0.14 + 0.05, col.g * 0.14 + 0.05, col.b * 0.16 + 0.08, 1.0)
	mask.add_child(bg)

	if splash_path != "" and ResourceLoader.exists(splash_path):
		var tr := TextureRect.new()
		tr.texture = load(splash_path) as Texture2D
		tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		tr.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		mask.add_child(tr)
	else:
		var sl := Label.new()
		sl.text = sym
		sl.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		sl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		sl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		sl.add_theme_font_override("font", ThemeOA.get_font(true))
		sl.add_theme_font_size_override("font_size", 64)
		sl.add_theme_color_override("font_color", col)
		mask.add_child(sl)

	var fr_p := Panel.new()
	fr_p.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	fr_p.add_theme_stylebox_override("panel", ThemeOA.make_panel_style(Color(0, 0, 0, 0), Color(col.r, col.g, col.b, 0.55), 12, 1, 0, 0))
	_det_art_wrap.add_child(fr_p)


func _show_char_detail(cid: String, title: String, sub: String, desc: String, col: Color, splash_path: String, sym: String) -> void:
	_selected_char_id = cid
	_selected_relic = {}
	_det_accent.color = col
	_det_tag.text = "ПЕРСОНАЖ"
	_det_tag.add_theme_color_override("font_color", col)
	_det_title.text = title
	_det_sub.text = sub
	_det_desc.text = desc
	_det_extra.text = "Нажмите на карточку персонажа, чтобы открыть его Эйдолоны."
	_set_det_art(splash_path, sym, col)
	_det_action_btn.visible = true
	_relic_actions_row.visible = false


func _show_relic_detail(r: Dictionary, slot_name: String, set_name: String, lvl: int, rar: int, main_s: String, subs: String, bonus: String, col: Color) -> void:
	_selected_char_id = ""
	_selected_relic = r
	_det_accent.color = col
	_det_tag.text = slot_name.to_upper()
	_det_tag.add_theme_color_override("font_color", col)
	_det_title.text = set_name
	_det_sub.text = "Ур. +%d • %d★ • %s" % [lvl, rar, main_s]
	_det_desc.text = subs
	_det_extra.text = bonus
	_set_det_art("", "🛡", col)
	_det_action_btn.visible = false
	_relic_actions_row.visible = true
	var is_eq := str(r.get("equipped_to", "")) != ""
	_btn_salvage_one.disabled = is_eq
	_btn_salvage_one.text = "НАДЕТО" if is_eq else "🗑  РАЗОБРАТЬ"
	if not is_eq:
		tut_salvage_btn = _btn_salvage_one


func _show_plain_detail(tag: String, title: String, sub: String, desc: String, extra: String, col: Color, sym: String) -> void:
	_selected_char_id = ""
	_selected_relic = {}
	_det_accent.color = col
	_det_tag.text = tag
	_det_tag.add_theme_color_override("font_color", col)
	_det_title.text = title
	_det_sub.text = sub
	_det_desc.text = desc
	_det_extra.text = extra
	_set_det_art("", sym, col)
	_det_action_btn.visible = false
	_relic_actions_row.visible = false
