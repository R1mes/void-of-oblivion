extends Control

## Премиальный экран «Добыча реликвий» в стиле «Обсидиановый Атлас».
## Использует реальные данжи RelicSystem.CAVERN_DUNGEONS / PLANAR_DUNGEONS,
## отображает живой дроп в зависимости от текущего уровня игрока и сохраняет
## поддержку обучения после 4-го уровня (academy_instant_btn).

const ThemeOA = preload("res://scripts/ui/obsidian_atlas_theme.gd")

signal back_requested
signal battle_requested(dungeon_id: String)
signal instant_clear_requested(dungeon_id: String, category: String)

var _category: String = "cavern"
var _selected_id: String = ""
var _btn_cavern: Button = null
var _btn_planar: Button = null
var _tier_lbl: Label = null
var _list_vb: VBoxContainer = null
var _det_accent: ColorRect = null
var _det_tag: Label = null
var _det_title: Label = null
var _det_desc: Label = null
var _det_slots: Label = null
var _sets_vb: VBoxContainer = null
var _btn_fight: Button = null
var _btn_instant: Button = null
var _built: bool = false
var btn_back: Button = null
var academy_instant_btn: Button = null


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_build()
	_built = true
	refresh(_category)


func refresh(cat: String = "") -> void:
	if cat != "":
		_category = cat
	if not _built:
		return
	var lvl: int = TeamConfig.current_level_progress
	if lvl < 15:
		_tier_lbl.text = "Ур. %d  •  Дроп (x2): 6× 4★ и 10× 3★ реликвий" % lvl
	elif lvl < 25:
		_tier_lbl.text = "Ур. %d  •  Дроп (x2): Гарант 8× 4★ и 8× 3★ реликвий" % lvl
	elif lvl < 40:
		_tier_lbl.text = "Ур. %d  •  Дроп (x2): Гарант 2× 5★, 6× 4★, 8× 3★" % lvl
	else:
		_tier_lbl.text = "Ур. %d  •  Макс. награды (x2): Гарант 4× 5★ и 8× 4★" % lvl

	var is_cav := (_category == "cavern")
	_btn_cavern.text = "ПЕЩЕРЫ КОРРОЗИИ (%d)" % RelicSystem.CAVERN_DUNGEONS.size()
	_btn_planar.text = "ПЛАНАРНЫЕ УКРАШЕНИЯ (%d)" % RelicSystem.PLANAR_DUNGEONS.size()
	ThemeOA.style_tab_button(_btn_cavern, is_cav, ThemeOA.GOLD)
	ThemeOA.style_tab_button(_btn_planar, not is_cav, ThemeOA.VIOLET)

	var dungeons: Array = RelicSystem.CAVERN_DUNGEONS if is_cav else RelicSystem.PLANAR_DUNGEONS
	var exists := false
	for d in dungeons:
		if str(d.get("id", "")) == _selected_id:
			exists = true
			break
	if not exists and not dungeons.is_empty():
		_selected_id = str(dungeons[0].get("id", ""))

	_rebuild_list(dungeons)
	_refresh_detail(dungeons)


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

	var tvb := VBoxContainer.new()
	tvb.add_theme_constant_override("separation", -2)
	top.add_child(tvb)
	var h_lbl := Label.new()
	h_lbl.text = "ДОБЫЧА РЕЛИКВИЙ"
	h_lbl.add_theme_font_override("font", fb)
	h_lbl.add_theme_font_size_override("font_size", 24)
	h_lbl.add_theme_color_override("font_color", ThemeOA.TEXT_LIGHT)
	tvb.add_child(h_lbl)
	_tier_lbl = Label.new()
	_tier_lbl.add_theme_font_override("font", fr)
	_tier_lbl.add_theme_font_size_override("font_size", 11)
	_tier_lbl.add_theme_color_override("font_color", ThemeOA.ICE)
	tvb.add_child(_tier_lbl)

	var sp := Control.new()
	sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(sp)

	_btn_cavern = Button.new()
	_btn_cavern.custom_minimum_size = Vector2(236, 40)
	_btn_cavern.pressed.connect(func(): refresh("cavern"))
	top.add_child(_btn_cavern)

	_btn_planar = Button.new()
	_btn_planar.custom_minimum_size = Vector2(266, 40)
	_btn_planar.pressed.connect(func(): refresh("planar"))
	top.add_child(_btn_planar)

	var div := ColorRect.new()
	div.custom_minimum_size = Vector2(0, 1)
	div.color = Color(0.92, 0.74, 0.34, 0.32)
	main_vb.add_child(div)

	# Двухколоночное тело
	var body := HBoxContainer.new()
	body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body.add_theme_constant_override("separation", 24)
	main_vb.add_child(body)

	var l_scroll := ScrollContainer.new()
	l_scroll.custom_minimum_size = Vector2(400, 0)
	l_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	body.add_child(l_scroll)

	_list_vb = VBoxContainer.new()
	_list_vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_list_vb.add_theme_constant_override("separation", 8)
	l_scroll.add_child(_list_vb)

	# Правая витрина данжа
	var det := PanelContainer.new()
	det.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	det.size_flags_vertical = Control.SIZE_EXPAND_FILL
	det.add_theme_stylebox_override("panel", ThemeOA.make_panel_style(Color(0.052, 0.058, 0.090, 0.92), ThemeOA.GOLD_SOFT, 16, 1, 34, 28))
	body.add_child(det)

	var dv := VBoxContainer.new()
	dv.add_theme_constant_override("separation", 14)
	det.add_child(dv)

	_det_accent = ColorRect.new()
	_det_accent.custom_minimum_size = Vector2(84, 4)
	_det_accent.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	dv.add_child(_det_accent)

	_det_tag = Label.new()
	_det_tag.add_theme_font_override("font", fb)
	_det_tag.add_theme_font_size_override("font_size", 11)
	dv.add_child(_det_tag)

	_det_title = Label.new()
	_det_title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_det_title.add_theme_font_override("font", fb)
	_det_title.add_theme_font_size_override("font_size", 34)
	_det_title.add_theme_color_override("font_color", ThemeOA.TEXT_LIGHT)
	dv.add_child(_det_title)

	_det_desc = Label.new()
	_det_desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_det_desc.add_theme_font_override("font", fr)
	_det_desc.add_theme_font_size_override("font_size", 14)
	_det_desc.add_theme_color_override("font_color", ThemeOA.TEXT_MUTED)
	dv.add_child(_det_desc)

	_det_slots = Label.new()
	_det_slots.add_theme_font_override("font", fb)
	_det_slots.add_theme_font_size_override("font_size", 12)
	_det_slots.add_theme_color_override("font_color", ThemeOA.ICE)
	dv.add_child(_det_slots)

	var sets_scroll := ScrollContainer.new()
	sets_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	sets_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	dv.add_child(sets_scroll)

	_sets_vb = VBoxContainer.new()
	_sets_vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_sets_vb.add_theme_constant_override("separation", 12)
	sets_scroll.add_child(_sets_vb)

	var btns := HBoxContainer.new()
	btns.alignment = BoxContainer.ALIGNMENT_END
	btns.add_theme_constant_override("separation", 16)
	dv.add_child(btns)

	_btn_fight = Button.new()
	_btn_fight.text = "⚔  В БОЙ (НАСТРОЙКА ОТРЯДА)"
	_btn_fight.custom_minimum_size = Vector2(290, 60)
	_btn_fight.add_theme_font_override("font", fb)
	_btn_fight.add_theme_font_size_override("font_size", 14)
	_btn_fight.add_theme_color_override("font_color", ThemeOA.TEXT_LIGHT)
	ThemeOA.style_editorial_row(_btn_fight, ThemeOA.ICE, 0.06)
	_btn_fight.pressed.connect(func():
		if _selected_id != "":
			battle_requested.emit(_selected_id)
	)
	btns.add_child(_btn_fight)

	_btn_instant = Button.new()
	_btn_instant.text = "⚡  БЫСТРАЯ ЗАЧИСТКА"
	_btn_instant.custom_minimum_size = Vector2(270, 60)
	_btn_instant.add_theme_font_override("font", fb)
	_btn_instant.add_theme_font_size_override("font_size", 15)
	_btn_instant.add_theme_color_override("font_color", Color(0.06, 0.05, 0.04))
	_btn_instant.add_theme_color_override("font_hover_color", Color(0.06, 0.05, 0.04))
	ThemeOA.style_primary_cta(_btn_instant, 0.07)
	_btn_instant.pressed.connect(func():
		if _selected_id != "":
			instant_clear_requested.emit(_selected_id, _category)
	)
	btns.add_child(_btn_instant)


func _rebuild_list(dungeons: Array) -> void:
	for ch in _list_vb.get_children():
		_list_vb.remove_child(ch)
		ch.queue_free()
	var fb := ThemeOA.get_font(true)
	var fr := ThemeOA.get_font(false)
	var accent := ThemeOA.GOLD if _category == "cavern" else ThemeOA.VIOLET

	for i in range(dungeons.size()):
		var d: Dictionary = dungeons[i]
		var did := str(d.get("id", ""))
		var is_sel := (did == _selected_id)
		var btn := Button.new()
		btn.custom_minimum_size = Vector2(0, 76)
		btn.clip_contents = true
		btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		var sb := StyleBoxFlat.new()
		sb.skew = Vector2(0.05, 0.0)
		sb.set_corner_radius_all(5)
		sb.border_width_left = 4 if is_sel else 2
		sb.border_width_bottom = 1
		sb.bg_color = Color(accent.r * 0.22 + 0.06, accent.g * 0.20 + 0.06, accent.b * 0.20 + 0.09, 0.96) if is_sel else Color(0.060, 0.068, 0.102, 0.78)
		sb.border_color = accent if is_sel else Color(1, 1, 1, 0.11)
		btn.add_theme_stylebox_override("normal", sb)
		btn.add_theme_stylebox_override("hover", sb)
		btn.add_theme_stylebox_override("pressed", sb)
		btn.add_theme_stylebox_override("focus", sb)

		var mc := MarginContainer.new()
		mc.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		mc.add_theme_constant_override("margin_left", 14)
		mc.add_theme_constant_override("margin_right", 12)
		mc.add_theme_constant_override("margin_top", 6)
		mc.add_theme_constant_override("margin_bottom", 6)
		mc.mouse_filter = Control.MOUSE_FILTER_IGNORE
		btn.add_child(mc)

		var hb := HBoxContainer.new()
		hb.add_theme_constant_override("separation", 12)
		hb.mouse_filter = Control.MOUSE_FILTER_IGNORE
		mc.add_child(hb)

		var ic := Label.new()
		ic.text = str(d.get("icon", "◆"))
		ic.add_theme_font_size_override("font_size", 22)
		ic.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		hb.add_child(ic)

		var tvb := VBoxContainer.new()
		tvb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		tvb.alignment = BoxContainer.ALIGNMENT_CENTER
		tvb.add_theme_constant_override("separation", 1)
		hb.add_child(tvb)

		var tl := Label.new()
		tl.text = str(d.get("name", did))
		tl.add_theme_font_override("font", fr)
		tl.add_theme_font_size_override("font_size", 11)
		tl.add_theme_color_override("font_color", ThemeOA.TEXT_MUTED)
		tvb.add_child(tl)

		var set_names: Array[String] = []
		for sid_raw in d.get("sets", []):
			var sid := str(sid_raw)
			set_names.append(str(RelicSystem.SET_NAMES.get(sid, sid)))
		if set_names.is_empty():
			set_names.append(str(d.get("desc", "")))
		for s_name in set_names:
			var sl := Label.new()
			sl.text = "• " + s_name
			sl.clip_text = true
			sl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
			sl.add_theme_font_override("font", fb)
			sl.add_theme_font_size_override("font_size", 12)
			sl.add_theme_color_override("font_color", accent if is_sel else Color(0.95, 0.96, 1.0))
			tvb.add_child(sl)

		var id_copy := did
		btn.pressed.connect(func():
			_selected_id = id_copy
			_rebuild_list(dungeons)
			_refresh_detail(dungeons)
		)
		_list_vb.add_child(btn)


func _refresh_detail(dungeons: Array) -> void:
	var sel: Dictionary = {}
	for d in dungeons:
		if str(d.get("id", "")) == _selected_id:
			sel = d
			break
	if sel.is_empty():
		return
	var is_cav := (_category == "cavern")
	var accent := ThemeOA.GOLD if is_cav else ThemeOA.VIOLET
	_det_accent.color = accent
	_det_tag.text = "ПЕЩЕРА КОРРОЗИИ" if is_cav else "ПЛАНАРНЫЕ УКРАШЕНИЯ"
	_det_tag.add_theme_color_override("font_color", accent)
	_det_title.text = "%s  %s" % [str(sel.get("icon", "")), str(sel.get("name", ""))]
	_det_desc.text = str(sel.get("desc", ""))
	_det_slots.text = "ВЫПАДАЮЩИЕ СЛОТЫ:  Голова • Руки • Тело • Ноги" if is_cav else "ВЫПАДАЮЩИЕ СЛОТЫ:  Планарная сфера • Соединительная вязь"

	for ch in _sets_vb.get_children():
		_sets_vb.remove_child(ch)
		ch.queue_free()
	var fb := ThemeOA.get_font(true)
	var fr := ThemeOA.get_font(false)
	for sid_raw in sel.get("sets", []):
		var sid := str(sid_raw)
		var card := PanelContainer.new()
		card.add_theme_stylebox_override("panel", ThemeOA.make_panel_style(Color(accent.r * 0.14 + 0.06, accent.g * 0.14 + 0.07, accent.b * 0.14 + 0.10, 0.94), Color(accent.r, accent.g, accent.b, 0.72), 12, 2, 22, 16))
		var vb := VBoxContainer.new()
		vb.add_theme_constant_override("separation", 6)
		card.add_child(vb)

		var title_hb := HBoxContainer.new()
		title_hb.add_theme_constant_override("separation", 10)
		vb.add_child(title_hb)
		var bar := ColorRect.new()
		bar.custom_minimum_size = Vector2(4, 24)
		bar.color = accent
		title_hb.add_child(bar)

		var tl := Label.new()
		tl.text = str(RelicSystem.SET_NAMES.get(sid, sid))
		tl.add_theme_font_override("font", fb)
		tl.add_theme_font_size_override("font_size", 22)
		tl.add_theme_color_override("font_color", accent)
		title_hb.add_child(tl)

		var dl := Label.new()
		dl.text = str(RelicSystem.SET_DESCRIPTIONS.get(sid, ""))
		dl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		dl.add_theme_font_override("font", fr)
		dl.add_theme_font_size_override("font_size", 13)
		dl.add_theme_color_override("font_color", ThemeOA.TEXT_LIGHT)
		vb.add_child(dl)

		_sets_vb.add_child(card)

	var locked: bool = (TeamConfig.current_level_progress < 5 and not TeamConfig.menu_tutorial_completed)
	_btn_fight.disabled = locked
	_btn_instant.disabled = locked
	_btn_instant.text = "🔒 ЗАБЛОКИРОВАНО" if locked else "⚡  БЫСТРАЯ ЗАЧИСТКА"
	if _selected_id == "dungeon_academy" or _selected_id == "academy":
		academy_instant_btn = _btn_instant
