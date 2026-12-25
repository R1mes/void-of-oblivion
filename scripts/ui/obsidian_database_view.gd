extends Control

## Полностью переработанная «База данных» в стиле «Обсидиановый Атлас».
## Восстановлена ВСЯ реальная информация из старой реализации:
##   - Персонажи: биография, вкладка «Навыки и умения» (BattleInfoProvider.get_skills_text),
##     вкладка «Рекомендации по сборке» (союзники, конусы, реликвии, советы через коллбек main_menu).
##   - Световые конусы: путь, редкость, описание, кому подходит.
##   - Реликвии: бонусы 2/4 частей, где добыть, кому подходит.

const ThemeOA = preload("res://scripts/ui/obsidian_atlas_theme.gd")

signal back_requested
signal character_card_clicked(char_id: String)

var _skills_provider: Callable = Callable()
var _rec_provider: Callable = Callable()

var _tab: String = "characters"
var _char_subtab: String = "rec" # "rec" | "skills"
var _query: String = ""
var _selected_id: String = ""
var _tab_btns: Dictionary = {}
var _subtab_rec: Button = null
var _subtab_skills: Button = null
var _subtab_row: HBoxContainer = null
var _search_edit: LineEdit = null
var _list_vb: VBoxContainer = null
var _art_wrap: Control = null
var _det_accent: ColorRect = null
var _det_tag: Label = null
var _det_title: Label = null
var _det_sub: Label = null
var _det_blocks: VBoxContainer = null
var btn_back: Button = null
var _built: bool = false


func setup_providers(skills_provider: Callable, rec_provider: Callable) -> void:
	_skills_provider = skills_provider
	_rec_provider = rec_provider


func open_entry(tab_id: String, entry_id: String) -> void:
	_tab = tab_id
	_selected_id = entry_id
	_query = ""
	if _search_edit != null:
		_search_edit.text = ""
	if tab_id == "characters":
		_char_subtab = "rec"
	refresh()


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_build()
	_built = true
	refresh()


func refresh() -> void:
	if not _built:
		return
	ThemeOA.style_tab_button(_tab_btns["characters"], _tab == "characters", ThemeOA.GOLD)
	ThemeOA.style_tab_button(_tab_btns["cones"], _tab == "cones", ThemeOA.ICE)
	ThemeOA.style_tab_button(_tab_btns["relics"], _tab == "relics", ThemeOA.VIOLET)
	_subtab_row.visible = (_tab == "characters")
	ThemeOA.style_tab_button(_subtab_rec, _char_subtab == "rec", ThemeOA.GOLD)
	ThemeOA.style_tab_button(_subtab_skills, _char_subtab == "skills", ThemeOA.ICE)
	_rebuild_list()


func _build() -> void:
	var fb := ThemeOA.get_font(true)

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

	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation", 12)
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
	h_lbl.text = "БАЗА ДАННЫХ"
	h_lbl.add_theme_font_override("font", fb)
	h_lbl.add_theme_font_size_override("font_size", 24)
	h_lbl.add_theme_color_override("font_color", ThemeOA.TEXT_LIGHT)
	top.add_child(h_lbl)

	_search_edit = LineEdit.new()
	_search_edit.placeholder_text = "🔎  Поиск по названию..."
	_search_edit.custom_minimum_size = Vector2(280, 40)
	_search_edit.text_changed.connect(func(nt: String):
		_query = nt.strip_edges().to_lower()
		_rebuild_list()
	)
	top.add_child(_search_edit)

	var sp := Control.new()
	sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(sp)

	for t in [
		{"id": "characters", "lbl": "ПЕРСОНАЖИ"},
		{"id": "cones", "lbl": "КОНУСЫ"},
		{"id": "relics", "lbl": "РЕЛИКВИИ"},
	]:
		var tb := Button.new()
		tb.text = str(t["lbl"])
		tb.custom_minimum_size = Vector2(160, 40)
		var tid := str(t["id"])
		tb.pressed.connect(func():
			_tab = tid
			_selected_id = ""
			refresh()
		)
		top.add_child(tb)
		_tab_btns[tid] = tb

	var div := ColorRect.new()
	div.custom_minimum_size = Vector2(0, 1)
	div.color = Color(0.92, 0.74, 0.34, 0.32)
	main_vb.add_child(div)

	var body := HBoxContainer.new()
	body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body.add_theme_constant_override("separation", 22)
	main_vb.add_child(body)

	var l_scroll := ScrollContainer.new()
	l_scroll.custom_minimum_size = Vector2(340, 0)
	l_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	body.add_child(l_scroll)

	_list_vb = VBoxContainer.new()
	_list_vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_list_vb.add_theme_constant_override("separation", 6)
	l_scroll.add_child(_list_vb)

	var det := PanelContainer.new()
	det.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	det.add_theme_stylebox_override("panel", ThemeOA.make_panel_style(Color(0.052, 0.058, 0.092, 0.94), ThemeOA.GOLD_SOFT, 16, 1, 26, 22))
	body.add_child(det)

	var d_hb := HBoxContainer.new()
	d_hb.add_theme_constant_override("separation", 22)
	det.add_child(d_hb)

	_art_wrap = Control.new()
	_art_wrap.custom_minimum_size = Vector2(246, 0)
	d_hb.add_child(_art_wrap)

	var dv := VBoxContainer.new()
	dv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	dv.add_theme_constant_override("separation", 10)
	d_hb.add_child(dv)

	_det_accent = ColorRect.new()
	_det_accent.custom_minimum_size = Vector2(72, 4)
	_det_accent.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	dv.add_child(_det_accent)

	_det_tag = Label.new()
	_det_tag.add_theme_font_override("font", fb)
	_det_tag.add_theme_font_size_override("font_size", 11)
	dv.add_child(_det_tag)

	_det_title = Label.new()
	_det_title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_det_title.add_theme_font_override("font", fb)
	_det_title.add_theme_font_size_override("font_size", 30)
	_det_title.add_theme_color_override("font_color", ThemeOA.TEXT_LIGHT)
	dv.add_child(_det_title)

	_det_sub = Label.new()
	_det_sub.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_det_sub.add_theme_font_override("font", fb)
	_det_sub.add_theme_font_size_override("font_size", 13)
	dv.add_child(_det_sub)

	_subtab_row = HBoxContainer.new()
	_subtab_row.add_theme_constant_override("separation", 10)
	dv.add_child(_subtab_row)

	_subtab_rec = Button.new()
	_subtab_rec.text = "РЕКОМЕНДАЦИИ И СБОРКА"
	_subtab_rec.custom_minimum_size = Vector2(226, 36)
	_subtab_rec.pressed.connect(func():
		_char_subtab = "rec"
		ThemeOA.style_tab_button(_subtab_rec, true, ThemeOA.GOLD)
		ThemeOA.style_tab_button(_subtab_skills, false, ThemeOA.ICE)
		_show_detail()
	)
	_subtab_row.add_child(_subtab_rec)

	_subtab_skills = Button.new()
	_subtab_skills.text = "НАВЫКИ, СЛЕДЫ И ТАЛАНТ"
	_subtab_skills.custom_minimum_size = Vector2(226, 36)
	_subtab_skills.pressed.connect(func():
		_char_subtab = "skills"
		ThemeOA.style_tab_button(_subtab_rec, false, ThemeOA.GOLD)
		ThemeOA.style_tab_button(_subtab_skills, true, ThemeOA.ICE)
		_show_detail()
	)
	_subtab_row.add_child(_subtab_skills)

	var b_scroll := ScrollContainer.new()
	b_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	b_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	dv.add_child(b_scroll)

	_det_blocks = VBoxContainer.new()
	_det_blocks.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_det_blocks.add_theme_constant_override("separation", 10)
	b_scroll.add_child(_det_blocks)


func _rebuild_list() -> void:
	for ch in _list_vb.get_children():
		_list_vb.remove_child(ch)
		ch.queue_free()

	var items: Array[Dictionary] = []
	if _tab == "characters":
		for c in CharacterRegistry.get_available_characters():
			var cname := str(c.get("name", ""))
			if _query != "" and not (_query in cname.to_lower()):
				continue
			var elem := int(c.get("element", 0))
			items.append({
				"id": str(c.get("id", "")),
				"title": cname,
				"sub": "%s %s • %s" % [CombatConstants.get_element_symbol(elem), CombatConstants.get_element_name(elem), CharacterRegistry.get_path_name(int(c.get("path", 0)))],
				"badge": "%d★" % int(c.get("rarity", 4)),
				"col": CombatConstants.get_element_color(elem),
			})
	elif _tab == "cones":
		for lc in LightConeRegistry.LIST:
			var lname := str(lc.get("name", ""))
			if _query != "" and not (_query in lname.to_lower()):
				continue
			var rar := int(lc.get("rarity", 3))
			items.append({
				"id": str(lc.get("id", "")),
				"title": lname,
				"sub": CharacterRegistry.get_path_name(int(lc.get("path", 0))),
				"badge": "%d★" % rar,
				"col": ThemeOA.GOLD if rar >= 5 else (ThemeOA.VIOLET if rar == 4 else ThemeOA.ICE),
			})
	else:
		for sid in RelicSystem.SET_NAMES.keys():
			var sname := str(RelicSystem.SET_NAMES[sid])
			if _query != "" and not (_query in sname.to_lower()):
				continue
			var is_planar := false
			for d in RelicSystem.PLANAR_DUNGEONS:
				if sid in d.get("sets", []):
					is_planar = true
					break
			items.append({
				"id": str(sid),
				"title": sname,
				"sub": "Планарное украшение" if is_planar else "Пещерный сет",
				"badge": "2Ч" if is_planar else "2/4Ч",
				"col": ThemeOA.VIOLET if is_planar else ThemeOA.GOLD,
			})

	if _selected_id == "" and not items.is_empty():
		_selected_id = str(items[0]["id"])

	var fb := ThemeOA.get_font(true)
	var fr := ThemeOA.get_font(false)
	for it in items:
		var iid := str(it["id"])
		var is_sel := (iid == _selected_id)
		var col: Color = it["col"]
		var btn := Button.new()
		btn.custom_minimum_size = Vector2(0, 50)
		btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		var sb := StyleBoxFlat.new()
		sb.set_corner_radius_all(5)
		sb.border_width_left = 4 if is_sel else 2
		sb.bg_color = Color(col.r * 0.22 + 0.06, col.g * 0.20 + 0.06, col.b * 0.20 + 0.09, 0.94) if is_sel else Color(0.062, 0.070, 0.104, 0.78)
		sb.border_color = col if is_sel else Color(1, 1, 1, 0.10)
		btn.add_theme_stylebox_override("normal", sb)
		btn.add_theme_stylebox_override("hover", sb)
		btn.add_theme_stylebox_override("pressed", sb)
		btn.add_theme_stylebox_override("focus", sb)

		var mc := MarginContainer.new()
		mc.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		mc.add_theme_constant_override("margin_left", 14)
		mc.add_theme_constant_override("margin_right", 12)
		mc.mouse_filter = Control.MOUSE_FILTER_IGNORE
		btn.add_child(mc)

		var hb := HBoxContainer.new()
		hb.mouse_filter = Control.MOUSE_FILTER_IGNORE
		mc.add_child(hb)

		var tvb := VBoxContainer.new()
		tvb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		tvb.alignment = BoxContainer.ALIGNMENT_CENTER
		tvb.add_theme_constant_override("separation", 0)
		hb.add_child(tvb)

		var tl := Label.new()
		tl.text = str(it["title"])
		tl.clip_text = true
		tl.add_theme_font_override("font", fb)
		tl.add_theme_font_size_override("font_size", 13)
		tl.add_theme_color_override("font_color", ThemeOA.TEXT_LIGHT)
		tvb.add_child(tl)

		var sl := Label.new()
		sl.text = str(it["sub"])
		sl.clip_text = true
		sl.add_theme_font_override("font", fr)
		sl.add_theme_font_size_override("font_size", 10)
		sl.add_theme_color_override("font_color", col if is_sel else ThemeOA.TEXT_MUTED)
		tvb.add_child(sl)

		var bl := Label.new()
		bl.text = str(it["badge"])
		bl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		bl.add_theme_font_override("font", fb)
		bl.add_theme_font_size_override("font_size", 10)
		bl.add_theme_color_override("font_color", col)
		hb.add_child(bl)

		var id_copy := iid
		btn.pressed.connect(func():
			_selected_id = id_copy
			_rebuild_list()
		)
		_list_vb.add_child(btn)

	_show_detail()


func _show_detail() -> void:
	for ch in _det_blocks.get_children():
		_det_blocks.remove_child(ch)
		ch.queue_free()
	for ch in _art_wrap.get_children():
		_art_wrap.remove_child(ch)
		ch.queue_free()

	if _selected_id == "":
		_det_title.text = "Ничего не найдено"
		_det_sub.text = ""
		_art_wrap.visible = false
		return

	var fb := ThemeOA.get_font(true)
	var fr := ThemeOA.get_font(false)

	if _tab == "characters":
		var c := CharacterRegistry.get_character(_selected_id)
		var elem := int(c.get("element", 0))
		var col := CombatConstants.get_element_color(elem)
		var sym := CombatConstants.get_element_symbol(elem)
		_det_accent.color = col
		_det_tag.text = "ПЕРСОНАЖ  •  ЭНЦИКЛОПЕДИЯ"
		_det_tag.add_theme_color_override("font_color", col)
		_det_title.text = str(c.get("name", _selected_id))
		_det_sub.text = "%s %s  •  %s  •  %d★" % [sym, CombatConstants.get_element_name(elem), CharacterRegistry.get_path_name(int(c.get("path", 0))), int(c.get("rarity", 4))]
		_det_sub.add_theme_color_override("font_color", col)
		_art_wrap.visible = true
		_fill_art(CharacterRegistry.get_character_splash_path(_selected_id), sym, col)

		if _char_subtab == "skills":
			var skills_bb := ""
			if _skills_provider.is_valid():
				skills_bb = str(_skills_provider.call(_selected_id))
			if skills_bb == "":
				skills_bb = "[color=gray]Информация об умениях формируется...[/color]"
			_add_rich_block("НАВЫКИ, СВЕРХСПОСОБНОСТЬ, ТАЛАНТ, СЛЕДЫ И ЭЙДОЛОНЫ", skills_bb, ThemeOA.ICE, fb, fr)
		else:
			_add_rich_block("РОЛЬ И ОПИСАНИЕ", str(c.get("description", "")), col, fb, fr)
			if _rec_provider.is_valid():
				var allies := str(_rec_provider.call(_selected_id, "allies"))
				var cones := str(_rec_provider.call(_selected_id, "cones"))
				var relics := str(_rec_provider.call(_selected_id, "relics"))
				var tip := str(_rec_provider.call(_selected_id, "tip"))
				if allies != "":
					_add_rich_block("👥 РЕКОМЕНДУЕМЫЕ СОЮЗНИКИ", allies, ThemeOA.GOLD, fb, fr)
				if cones != "":
					_add_rich_block("⚔ РЕКОМЕНДУЕМЫЕ СВЕТОВЫЕ КОНУСЫ", cones, ThemeOA.ICE, fb, fr)
				if relics != "":
					_add_rich_block("🛡 РЕКОМЕНДУЕМЫЕ РЕЛИКВИИ И СТАТЫ", relics, ThemeOA.VIOLET, fb, fr)
				if tip != "":
					_add_rich_block("💡 СОВЕТЫ ПО ИГРЕ", tip, Color(0.45, 0.92, 0.68), fb, fr)

	elif _tab == "cones":
		var lc := LightConeRegistry.get_cone(_selected_id)
		var rar := int(lc.get("rarity", 3))
		var col := ThemeOA.GOLD if rar >= 5 else (ThemeOA.VIOLET if rar == 4 else ThemeOA.ICE)
		_det_accent.color = col
		_det_tag.text = "СВЕТОВОЙ КОНУС"
		_det_tag.add_theme_color_override("font_color", col)
		_det_title.text = str(lc.get("name", _selected_id))
		_det_sub.text = "%s  •  %d★" % [CharacterRegistry.get_path_name(int(lc.get("path", 0))), rar]
		_det_sub.add_theme_color_override("font_color", col)
		_art_wrap.visible = false
		_add_rich_block("ЭФФЕКТ КОНУСА", str(lc.get("desc", "")), col, fb, fr)
		var suitable := CharacterRegistry.get_suitable_characters_for_cone(_selected_id)
		if not suitable.is_empty():
			_add_suitable_characters_block(suitable, fb, fr)

	else:
		var sname := str(RelicSystem.SET_NAMES.get(_selected_id, _selected_id))
		var desc := str(RelicSystem.SET_DESCRIPTIONS.get(_selected_id, ""))
		var dungeon_name := "—"
		var is_planar := false
		for d in RelicSystem.CAVERN_DUNGEONS:
			if _selected_id in d.get("sets", []):
				dungeon_name = "Пещера коррозии: " + str(d.get("name", ""))
				break
		for d in RelicSystem.PLANAR_DUNGEONS:
			if _selected_id in d.get("sets", []):
				dungeon_name = "Планарные украшения: " + str(d.get("name", ""))
				is_planar = true
				break
		var col := ThemeOA.VIOLET if is_planar else ThemeOA.GOLD
		_det_accent.color = col
		_det_tag.text = "ПЛАНАРНЫЙ НАБОР" if is_planar else "ПЕЩЕРНЫЙ НАБОР"
		_det_tag.add_theme_color_override("font_color", col)
		_det_title.text = sname
		_det_sub.text = "Где добыть: " + dungeon_name
		_det_sub.add_theme_color_override("font_color", col)
		_art_wrap.visible = false
		_add_rich_block("БОНУСЫ НАБОРА", desc, col, fb, fr)
		var suitable := CharacterRegistry.get_suitable_characters_for_relic_set(_selected_id)
		if not suitable.is_empty():
			_add_suitable_characters_block(suitable, fb, fr)


func _fill_art(splash_path: String, sym: String, col: Color) -> void:
	var mask := Panel.new()
	mask.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mask.clip_children = CanvasItem.CLIP_CHILDREN_ONLY
	var msb := StyleBoxFlat.new()
	msb.bg_color = Color(1, 1, 1, 1)
	msb.set_corner_radius_all(12)
	mask.add_theme_stylebox_override("panel", msb)
	_art_wrap.add_child(mask)

	var bg := ColorRect.new()
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg.color = Color(col.r * 0.14 + 0.04, col.g * 0.14 + 0.04, col.b * 0.16 + 0.06, 1.0)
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
		sl.add_theme_font_size_override("font_size", 76)
		sl.add_theme_color_override("font_color", col)
		mask.add_child(sl)

	var frame := Panel.new()
	frame.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	frame.add_theme_stylebox_override("panel", ThemeOA.make_panel_style(Color(0, 0, 0, 0), Color(col.r, col.g, col.b, 0.55), 12, 1, 0, 0))
	_art_wrap.add_child(frame)


func _add_rich_block(title: String, bbcode_body: String, col: Color, fb: Font, fr: Font) -> void:
	var pc := PanelContainer.new()
	pc.add_theme_stylebox_override("panel", ThemeOA.make_panel_style(Color(0.080, 0.090, 0.132, 0.88), Color(col.r, col.g, col.b, 0.40), 10, 1, 18, 14))
	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 6)
	pc.add_child(vb)

	var tl := Label.new()
	tl.text = title
	tl.add_theme_font_override("font", fb)
	tl.add_theme_font_size_override("font_size", 11)
	tl.add_theme_color_override("font_color", col)
	vb.add_child(tl)

	var rtl := RichTextLabel.new()
	rtl.bbcode_enabled = true
	rtl.fit_content = true
	rtl.scroll_active = false
	rtl.text = bbcode_body
	rtl.add_theme_font_override("normal_font", fr)
	rtl.add_theme_font_override("bold_font", fb)
	rtl.add_theme_font_size_override("normal_font_size", 13)
	rtl.add_theme_color_override("default_color", ThemeOA.TEXT_LIGHT)
	vb.add_child(rtl)
	_det_blocks.add_child(pc)


func _resolve_character_id(id_or_name: String) -> String:
	var raw := id_or_name.strip_edges()
	if raw.is_empty():
		return ""
	if not CharacterRegistry.get_character(raw).is_empty():
		return raw
	var needle := raw.to_lower()
	var chars := CharacterRegistry.get_available_characters()
	for info in chars:
		var cid := str(info.get("id", ""))
		var nm := str(info.get("name", "")).to_lower().strip_edges()
		if nm == needle:
			return cid
	# Нормализованное сравнение (на случай отличий точек/пробелов/скобок)
	var norm_needle := needle.replace("•", " ").replace("·", " ").replace("-", " ").replace("—", " ").replace("–", " ").replace("  ", " ").strip_edges()
	for info in chars:
		var cid := str(info.get("id", ""))
		var nm := str(info.get("name", "")).to_lower().replace("•", " ").replace("·", " ").replace("-", " ").replace("—", " ").replace("–", " ").replace("  ", " ").strip_edges()
		if nm == norm_needle:
			return cid
	# Частые алиасы из старых таблиц рекомендаций
	if needle.begins_with("жоан"):
		return "joan_spirit"
	if needle == "доцева":
		return "dotseva"
	return ""


func _add_suitable_characters_block(char_ids: Array, fb: Font, fr: Font) -> void:
	var pc := PanelContainer.new()
	pc.add_theme_stylebox_override("panel", ThemeOA.make_panel_style(Color(0.080, 0.090, 0.132, 0.88), Color(ThemeOA.ICE.r, ThemeOA.ICE.g, ThemeOA.ICE.b, 0.40), 10, 1, 18, 14))
	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 10)
	pc.add_child(vb)

	var tl := Label.new()
	tl.text = "КОМУ ПОДХОДИТ"
	tl.add_theme_font_override("font", fb)
	tl.add_theme_font_size_override("font_size", 11)
	tl.add_theme_color_override("font_color", ThemeOA.ICE)
	vb.add_child(tl)

	var flow := HFlowContainer.new()
	flow.add_theme_constant_override("h_separation", 12)
	flow.add_theme_constant_override("v_separation", 12)
	vb.add_child(flow)

	var seen: Dictionary = {}
	for cid_raw in char_ids:
		var cid := _resolve_character_id(str(cid_raw))
		if cid.is_empty() or seen.has(cid):
			continue
		seen[cid] = true
		var c := CharacterRegistry.get_character(cid)
		if c.is_empty():
			continue
		var elem := int(c.get("element", 0))
		var col := CombatConstants.get_element_color(elem)
		var sym := CombatConstants.get_element_symbol(elem)
		var rar := int(c.get("rarity", 4))
		var is_plus := bool(c.get("is_five_star_plus", false))
		var rar_txt := "5★+" if is_plus else ("%d★" % rar)
		var rar_col := ThemeOA.GOLD if rar >= 5 else ThemeOA.VIOLET
		var sp := CharacterRegistry.get_character_splash_path(cid)

		# Прямоугольная карточка строго 1:2 (96x192)
		var btn := Button.new()
		btn.custom_minimum_size = Vector2(96, 192)
		btn.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
		btn.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
		btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		btn.clip_contents = true
		var sb_n := ThemeOA.make_panel_style(Color(0.05, 0.06, 0.09, 0.95), Color(col.r, col.g, col.b, 0.55), 10, 1, 0, 0)
		var sb_h := ThemeOA.make_panel_style(Color(0.08, 0.09, 0.14, 0.98), ThemeOA.GOLD, 10, 2, 0, 0)
		btn.add_theme_stylebox_override("normal", sb_n)
		btn.add_theme_stylebox_override("hover", sb_h)
		btn.add_theme_stylebox_override("pressed", sb_h)
		btn.add_theme_stylebox_override("focus", sb_n)

		var mask := Panel.new()
		mask.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		mask.clip_children = CanvasItem.CLIP_CHILDREN_ONLY
		mask.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var msb := StyleBoxFlat.new()
		msb.bg_color = Color(1, 1, 1, 1)
		msb.set_corner_radius_all(9)
		mask.add_theme_stylebox_override("panel", msb)
		btn.add_child(mask)

		var bg := ColorRect.new()
		bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		bg.color = Color(col.r * 0.18 + 0.04, col.g * 0.18 + 0.04, col.b * 0.20 + 0.06, 1.0)
		bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
		mask.add_child(bg)

		if sp != "" and ResourceLoader.exists(sp):
			var tr := TextureRect.new()
			tr.texture = load(sp) as Texture2D
			tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
			tr.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
			tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
			mask.add_child(tr)
		else:
			var sl := Label.new()
			sl.text = sym
			sl.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
			sl.offset_bottom = -46
			sl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			sl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
			sl.add_theme_font_override("font", fb)
			sl.add_theme_font_size_override("font_size", 38)
			sl.add_theme_color_override("font_color", col)
			sl.mouse_filter = Control.MOUSE_FILTER_IGNORE
			mask.add_child(sl)

		# Бейдж редкости сверху
		var r_lbl := Label.new()
		r_lbl.text = rar_txt
		r_lbl.position = Vector2(6, 4)
		r_lbl.add_theme_font_override("font", fb)
		r_lbl.add_theme_font_size_override("font_size", 10)
		r_lbl.add_theme_color_override("font_color", rar_col)
		r_lbl.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.9))
		r_lbl.add_theme_constant_override("outline_size", 3)
		r_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		mask.add_child(r_lbl)

		# Нижняя плашка с именем
		var scrim := ColorRect.new()
		scrim.anchor_left = 0.0
		scrim.anchor_right = 1.0
		scrim.anchor_top = 1.0
		scrim.anchor_bottom = 1.0
		scrim.offset_top = -48
		scrim.offset_bottom = 0
		scrim.color = Color(0.03, 0.04, 0.07, 0.86)
		scrim.mouse_filter = Control.MOUSE_FILTER_IGNORE
		mask.add_child(scrim)

		var nm := Label.new()
		nm.text = str(c.get("name", cid))
		nm.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		nm.offset_left = 4
		nm.offset_right = -4
		nm.offset_top = 2
		nm.offset_bottom = -2
		nm.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		nm.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		nm.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		nm.clip_text = true
		nm.add_theme_constant_override("line_spacing", -3)
		nm.add_theme_font_override("font", fb)
		nm.add_theme_font_size_override("font_size", 10)
		nm.add_theme_color_override("font_color", ThemeOA.TEXT_LIGHT)
		nm.mouse_filter = Control.MOUSE_FILTER_IGNORE
		scrim.add_child(nm)

		var cid_copy := cid
		btn.pressed.connect(func(): character_card_clicked.emit(cid_copy))
		flow.add_child(btn)

	_det_blocks.add_child(pc)
