extends Control

## Премиальный экран «Магазин» в стиле «Обсидиановый Атлас».
## - Персонажи: покупка новых И покупка Эйдолонов (E1–E6) для уже приобретённых!
## - Нити Мнемы: оба обмена — «20 🪡 → 1 ✨ Блеск Свечения» И «200 💰 Монет → 2 🧶 Нити Мнемы»!
## - Вселенский гламур: встроенный SkinShopUI.

const ThemeOA = preload("res://scripts/ui/obsidian_atlas_theme.gd")
const SkinShopUI = preload("res://scripts/ui/skin_shop_ui.gd")

signal back_requested
signal buy_character_requested(char_id: String, price: int)
signal currency_changed
signal mnema_save_scheduled

var _prices: Dictionary = {}
var _tab: String = "characters"
var _tab_btns: Dictionary = {}
var _lbl_coins: Label = null
var _lbl_mnema: Label = null
var _lbl_shine: Label = null
var _chars_grid: GridContainer = null
var _mnema_grid: GridContainer = null
var _glamour_grid: GridContainer = null
var _chars_scroll: ScrollContainer = null
var _mnema_scroll: ScrollContainer = null
var _glamour_scroll: ScrollContainer = null
var _char_cards: Dictionary = {}
var btn_back: Button = null
var buy_buttons: Dictionary = {}
var _built: bool = false


func setup_prices(prices: Dictionary) -> void:
	_prices = prices


func focus_character_card(char_id: String) -> void:
	_tab = "characters"
	refresh()
	if not _char_cards.has(char_id):
		return
	var card: Control = _char_cards[char_id]
	if card == null or not is_instance_valid(card):
		return
	# Прокручиваем ScrollContainer к карточке после пересчёта layout
	call_deferred("_scroll_and_highlight_char_card", card)


func _scroll_and_highlight_char_card(card: Control) -> void:
	if card == null or not is_instance_valid(card):
		return
	if _chars_scroll != null and is_instance_valid(_chars_scroll):
		_chars_scroll.scroll_vertical = int(maxf(0.0, card.position.y - 24.0))
	var old_hl := card.get_node_or_null("ShopHighlightOverlay")
	if old_hl != null:
		old_hl.queue_free()
	var hl := Panel.new()
	hl.name = "ShopHighlightOverlay"
	hl.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	hl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(1.0, 0.85, 0.28, 0.14)
	sb.border_color = Color(1.0, 0.85, 0.28, 1.0)
	sb.set_border_width_all(4)
	sb.set_corner_radius_all(14)
	hl.add_theme_stylebox_override("panel", sb)
	card.add_child(hl)
	var tw := create_tween()
	tw.set_loops(3)
	tw.tween_property(hl, "modulate:a", 0.25, 0.38)
	tw.tween_property(hl, "modulate:a", 1.0, 0.38)
	get_tree().create_timer(2.4).timeout.connect(func():
		if is_instance_valid(hl):
			hl.queue_free()
	)


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_build()
	_built = true
	refresh()


func refresh() -> void:
	if not _built:
		return
	_lbl_coins.text = str(TeamConfig.coins)
	_lbl_mnema.text = str(TeamConfig.mnema_threads)
	_lbl_shine.text = str(TeamConfig.shine)

	ThemeOA.style_tab_button(_tab_btns["characters"], _tab == "characters", ThemeOA.GOLD)
	ThemeOA.style_tab_button(_tab_btns["mnema"], _tab == "mnema", ThemeOA.ICE)
	ThemeOA.style_tab_button(_tab_btns["glamour"], _tab == "glamour", ThemeOA.VIOLET)

	_chars_scroll.visible = (_tab == "characters")
	_mnema_scroll.visible = (_tab == "mnema")
	_glamour_scroll.visible = (_tab == "glamour")

	if _tab == "characters":
		_refresh_chars()
	elif _tab == "mnema":
		_refresh_mnema()
	else:
		_refresh_glamour()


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
	h_lbl.text = "МАГАЗИН"
	h_lbl.add_theme_font_override("font", fb)
	h_lbl.add_theme_font_size_override("font_size", 24)
	h_lbl.add_theme_color_override("font_color", ThemeOA.TEXT_LIGHT)
	top.add_child(h_lbl)

	var sp := Control.new()
	sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(sp)

	_lbl_coins = _make_pill("💰", str(TeamConfig.coins), ThemeOA.GOLD, top, fb)
	_lbl_mnema = _make_pill("🪡", str(TeamConfig.mnema_threads), ThemeOA.ICE, top, fb)
	_lbl_shine = _make_pill("✨", str(TeamConfig.shine), Color(0.96, 0.62, 0.92), top, fb)

	var div := ColorRect.new()
	div.custom_minimum_size = Vector2(0, 1)
	div.color = Color(0.92, 0.74, 0.34, 0.32)
	main_vb.add_child(div)

	var body := HBoxContainer.new()
	body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body.add_theme_constant_override("separation", 22)
	main_vb.add_child(body)

	var left := VBoxContainer.new()
	left.custom_minimum_size = Vector2(276, 0)
	left.add_theme_constant_override("separation", 10)
	body.add_child(left)

	var lh := Label.new()
	lh.text = "ВИТРИНЫ"
	lh.add_theme_font_override("font", fb)
	lh.add_theme_font_size_override("font_size", 11)
	lh.add_theme_color_override("font_color", ThemeOA.GOLD)
	left.add_child(lh)

	for t in [
		{"id": "characters", "lbl": "ПЕРСОНАЖИ И ЭЙДОЛОНЫ"},
		{"id": "mnema", "lbl": "НИТИ МНЕМЫ"},
		{"id": "glamour", "lbl": "ВСЕЛЕНСКИЙ ГЛАМУР"},
	]:
		var tb := Button.new()
		tb.text = str(t["lbl"])
		tb.custom_minimum_size = Vector2(0, 54)
		var tid := str(t["id"])
		tb.pressed.connect(func():
			_tab = tid
			refresh()
		)
		left.add_child(tb)
		_tab_btns[tid] = tb

	var holder := Control.new()
	holder.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	holder.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body.add_child(holder)

	_chars_scroll = ScrollContainer.new()
	_chars_scroll.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_chars_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	holder.add_child(_chars_scroll)
	_chars_grid = GridContainer.new()
	_chars_grid.columns = 4
	_chars_grid.add_theme_constant_override("h_separation", 16)
	_chars_grid.add_theme_constant_override("v_separation", 16)
	_chars_scroll.add_child(_chars_grid)

	_mnema_scroll = ScrollContainer.new()
	_mnema_scroll.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_mnema_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	holder.add_child(_mnema_scroll)
	_mnema_grid = GridContainer.new()
	_mnema_grid.columns = 2
	_mnema_grid.add_theme_constant_override("h_separation", 24)
	_mnema_grid.add_theme_constant_override("v_separation", 24)
	_mnema_scroll.add_child(_mnema_grid)

	_glamour_scroll = ScrollContainer.new()
	_glamour_scroll.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_glamour_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	holder.add_child(_glamour_scroll)
	_glamour_grid = GridContainer.new()
	_glamour_grid.columns = 3
	_glamour_grid.add_theme_constant_override("h_separation", 18)
	_glamour_grid.add_theme_constant_override("v_separation", 18)
	_glamour_scroll.add_child(_glamour_grid)


func _make_pill(icon: String, val: String, col: Color, parent: Control, fb: Font) -> Label:
	var pc := PanelContainer.new()
	pc.add_theme_stylebox_override("panel", ThemeOA.make_panel_style(Color(0.062, 0.068, 0.100, 0.90), Color(col.r, col.g, col.b, 0.48), 16, 1, 14, 5))
	var hb := HBoxContainer.new()
	hb.add_theme_constant_override("separation", 6)
	pc.add_child(hb)
	var il := Label.new()
	il.text = icon
	hb.add_child(il)
	var vl := Label.new()
	vl.text = val
	vl.add_theme_font_override("font", fb)
	vl.add_theme_font_size_override("font_size", 14)
	vl.add_theme_color_override("font_color", col)
	hb.add_child(vl)
	parent.add_child(pc)
	return vl


func _refresh_chars() -> void:
	buy_buttons.clear()
	_char_cards.clear()
	for ch in _chars_grid.get_children():
		_chars_grid.remove_child(ch)
		ch.queue_free()
	var fb := ThemeOA.get_font(true)
	var fr := ThemeOA.get_font(false)

	for char_id in _prices.keys():
		var cdata := CharacterRegistry.get_character(str(char_id))
		if cdata.is_empty():
			continue
		var price := int(_prices[char_id])
		var owned: bool = (str(char_id) in TeamConfig.unlocked_characters)
		var current_e: int = TeamConfig.get_unlocked_eidolon(str(char_id))
		var elem := int(cdata.get("element", 0))
		var col := CombatConstants.get_element_color(elem)
		var sym := CombatConstants.get_element_symbol(elem)
		var rar := int(cdata.get("rarity", 4))
		var sp := CharacterRegistry.get_character_splash_path(str(char_id))

		var card := PanelContainer.new()
		card.custom_minimum_size = Vector2(276, 336)
		_char_cards[str(char_id)] = card
		card.add_theme_stylebox_override("panel", ThemeOA.make_panel_style(Color(0.056, 0.064, 0.096, 0.92), Color(col.r, col.g, col.b, 0.45), 14, 1, 12, 12))
		var vb := VBoxContainer.new()
		vb.add_theme_constant_override("separation", 8)
		card.add_child(vb)

		var art_wrap := Control.new()
		art_wrap.custom_minimum_size = Vector2(0, 176)
		vb.add_child(art_wrap)
		var mask := Panel.new()
		mask.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		mask.clip_children = CanvasItem.CLIP_CHILDREN_ONLY
		var msb := StyleBoxFlat.new()
		msb.bg_color = Color(1, 1, 1, 1)
		msb.set_corner_radius_all(10)
		mask.add_theme_stylebox_override("panel", msb)
		art_wrap.add_child(mask)
		var bg := ColorRect.new()
		bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		bg.color = Color(col.r * 0.16 + 0.04, col.g * 0.16 + 0.04, col.b * 0.18 + 0.06, 1.0)
		mask.add_child(bg)
		if sp != "" and ResourceLoader.exists(sp):
			var tr := TextureRect.new()
			tr.texture = load(sp) as Texture2D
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
			sl.add_theme_font_override("font", fb)
			sl.add_theme_font_size_override("font_size", 56)
			sl.add_theme_color_override("font_color", col)
			mask.add_child(sl)

		var nm := Label.new()
		nm.text = str(cdata.get("name", char_id))
		nm.clip_text = true
		nm.add_theme_font_override("font", fb)
		nm.add_theme_font_size_override("font_size", 15)
		nm.add_theme_color_override("font_color", ThemeOA.TEXT_LIGHT)
		vb.add_child(nm)

		var sub := Label.new()
		sub.text = "%s %s • %s • %d★%s" % [sym, CombatConstants.get_element_name(elem), CharacterRegistry.get_path_name(int(cdata.get("path", 0))), rar, (" • E%d" % current_e) if owned else ""]
		sub.add_theme_font_override("font", fr)
		sub.add_theme_font_size_override("font_size", 11)
		sub.add_theme_color_override("font_color", col)
		vb.add_child(sub)

		var btn := Button.new()
		btn.custom_minimum_size = Vector2(0, 44)
		btn.add_theme_font_override("font", fb)
		btn.add_theme_font_size_override("font_size", 13)
		if owned and current_e >= 6:
			btn.text = "✓  МАКС. E6"
			btn.disabled = true
		else:
			btn.text = ("УЛУЧШИТЬ E%d  •  💰 %d" % [current_e + 1, price]) if owned else ("КУПИТЬ  •  💰 %d" % price)
			btn.disabled = (TeamConfig.coins < price)
			if not btn.disabled:
				if owned:
					ThemeOA.style_editorial_row(btn, ThemeOA.VIOLET if rar < 5 else ThemeOA.GOLD, 0.05)
					btn.add_theme_color_override("font_color", ThemeOA.GOLD_BRIGHT if rar >= 5 else Color(0.92, 0.80, 1.0))
				else:
					btn.add_theme_color_override("font_color", Color(0.06, 0.05, 0.04))
					ThemeOA.style_primary_cta(btn, 0.05)
			var cid_copy := str(char_id)
			btn.pressed.connect(func():
				buy_character_requested.emit(cid_copy, price)
			)
		buy_buttons[str(char_id)] = btn
		vb.add_child(btn)
		_chars_grid.add_child(card)


func _refresh_mnema() -> void:
	for ch in _mnema_grid.get_children():
		_mnema_grid.remove_child(ch)
		ch.queue_free()
	var fb := ThemeOA.get_font(true)
	var fr := ThemeOA.get_font(false)

	# Карточка 1: Нити мнемы → Блеск Свечения (20 🪡 → 1 ✨)
	_mnema_grid.add_child(_make_exchange_card(
		"✨",
		"БЛЕСК СВЕЧЕНИЯ",
		"Особая валюта для призыва в эксклюзивных баннерах.\nКурс обмена: 20 Нитей мнемы = 1 Блеск Свечения.",
		ThemeOA.GOLD,
		"ОБМЕН ×1  (20 🪡)", TeamConfig.mnema_threads >= 20,
		func():
			if TeamConfig.mnema_threads >= 20:
				TeamConfig.mnema_threads -= 20
				TeamConfig.shine += 1
				_sync_mnema_currencies(),
		"ОБМЕН ×10  (200 🪡)", TeamConfig.mnema_threads >= 200,
		func():
			if TeamConfig.mnema_threads >= 200:
				TeamConfig.mnema_threads -= 200
				TeamConfig.shine += 10
				_sync_mnema_currencies(),
		fb, fr
	))

	# Карточка 2: Монеты → Нити Мнемы (200 💰 → 2 🧶)
	_mnema_grid.add_child(_make_exchange_card(
		"🧶",
		"НИТЬ МНЕМЫ (×2)",
		"Ценная нить воспоминаний для обмена на Блеск Свечения и ресурсы.\nКурс обмена: 200 Монет = 2 Нити Мнемы.",
		ThemeOA.ICE,
		"КУПИТЬ ×2  (200 💰)", TeamConfig.coins >= 200,
		func():
			if TeamConfig.coins >= 200:
				TeamConfig.coins -= 200
				TeamConfig.mnema_threads += 2
				_sync_mnema_currencies(),
		"КУПИТЬ ×20  (2000 💰)", TeamConfig.coins >= 2000,
		func():
			if TeamConfig.coins >= 2000:
				TeamConfig.coins -= 2000
				TeamConfig.mnema_threads += 20
				_sync_mnema_currencies(),
		fb, fr
	))


func _sync_mnema_currencies() -> void:
	_lbl_coins.text = str(TeamConfig.coins)
	_lbl_mnema.text = str(TeamConfig.mnema_threads)
	_lbl_shine.text = str(TeamConfig.shine)
	currency_changed.emit()
	mnema_save_scheduled.emit()
	_refresh_mnema()


func _make_exchange_card(icon: String, title: String, desc: String, accent: Color, btn1_txt: String, can1: bool, cb1: Callable, btn2_txt: String, can2: bool, cb2: Callable, fb: Font, fr: Font) -> PanelContainer:
	var card := PanelContainer.new()
	card.custom_minimum_size = Vector2(540, 290)
	card.add_theme_stylebox_override("panel", ThemeOA.make_panel_style(Color(0.060, 0.068, 0.104, 0.94), Color(accent.r, accent.g, accent.b, 0.48), 16, 1, 28, 24))
	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 12)
	card.add_child(vb)

	var t := Label.new()
	t.text = "%s  %s" % [icon, title]
	t.add_theme_font_override("font", fb)
	t.add_theme_font_size_override("font_size", 24)
	t.add_theme_color_override("font_color", accent)
	vb.add_child(t)

	var d := Label.new()
	d.text = desc
	d.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	d.add_theme_font_override("font", fr)
	d.add_theme_font_size_override("font_size", 13)
	d.add_theme_color_override("font_color", ThemeOA.TEXT_MUTED)
	vb.add_child(d)

	var sp := Control.new()
	sp.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vb.add_child(sp)

	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 14)
	vb.add_child(row)

	var b1 := Button.new()
	b1.text = btn1_txt
	b1.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b1.custom_minimum_size = Vector2(0, 52)
	b1.disabled = not can1
	b1.add_theme_font_override("font", fb)
	if can1:
		b1.add_theme_color_override("font_color", Color(0.06, 0.05, 0.04))
		ThemeOA.style_primary_cta(b1, 0.05)
	b1.pressed.connect(cb1)
	row.add_child(b1)

	var b2 := Button.new()
	b2.text = btn2_txt
	b2.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b2.custom_minimum_size = Vector2(0, 52)
	b2.disabled = not can2
	b2.add_theme_font_override("font", fb)
	ThemeOA.style_editorial_row(b2, accent, 0.05)
	b2.pressed.connect(cb2)
	row.add_child(b2)
	return card


func _refresh_glamour() -> void:
	for ch in _glamour_grid.get_children():
		_glamour_grid.remove_child(ch)
		ch.queue_free()
	SkinShopUI.populate_glamour_shop(_glamour_grid, func():
		currency_changed.emit()
		refresh()
	)
	ThemeOA.harmonize_subtree(_glamour_grid)
