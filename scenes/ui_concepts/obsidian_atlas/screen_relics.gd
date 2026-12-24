extends Control

## Экран ДОБЫЧИ РЕЛИКВИЙ в стиле «Обсидиановый Атлас» — СТРОГО как в игре:
## - 2 вкладки: «Пещеры коррозии» (RelicSystem.CAVERN_DUNGEONS) и «Планарные украшения» (RelicSystem.PLANAR_DUNGEONS).
## - Для каждого данжа показываются оба выпадающих сета с их реальными названиями и бонусами 2/4 частей.

const UIStyle = preload("res://scenes/ui_concepts/obsidian_atlas/ui_style.gd")

signal toast_requested(msg: String)

var _category: String = "cavern" # "cavern" | "planar"
var _btn_cavern: Button = null
var _btn_planar: Button = null
var _list_vb: VBoxContainer = null
var _det_accent: ColorRect = null
var _det_tag: Label = null
var _det_title: Label = null
var _det_desc: Label = null
var _sets_vb: VBoxContainer = null
var _selected_dungeon: Dictionary = {}


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_build()
	_switch_category("cavern")


func _build() -> void:
	var fb := UIStyle.get_font(true)
	var fr := UIStyle.get_font(false)

	# Левая колонка: вкладки + прокручиваемый список реальных данжей
	var left := VBoxContainer.new()
	left.position = Vector2(54, 114)
	left.size = Vector2(430, 738)
	left.add_theme_constant_override("separation", 10)
	add_child(left)

	var h := Label.new()
	h.text = "ДОБЫЧА РЕЛИКВИЙ  •  ДАНЖИ"
	h.add_theme_font_override("font", fb)
	h.add_theme_font_size_override("font_size", 11)
	h.add_theme_color_override("font_color", UIStyle.GOLD)
	left.add_child(h)

	var tab_row := HBoxContainer.new()
	tab_row.add_theme_constant_override("separation", 8)
	left.add_child(tab_row)

	_btn_cavern = UIStyle.make_ghost_button("Пещеры (%d)" % RelicSystem.CAVERN_DUNGEONS.size(), fb, UIStyle.GOLD, true)
	_btn_cavern.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_btn_cavern.pressed.connect(func(): _switch_category("cavern"))
	tab_row.add_child(_btn_cavern)

	_btn_planar = UIStyle.make_ghost_button("Планарки (%d)" % RelicSystem.PLANAR_DUNGEONS.size(), fb, UIStyle.VIOLET, false)
	_btn_planar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_btn_planar.pressed.connect(func(): _switch_category("planar"))
	tab_row.add_child(_btn_planar)

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	left.add_child(scroll)

	_list_vb = VBoxContainer.new()
	_list_vb.add_theme_constant_override("separation", 8)
	_list_vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(_list_vb)

	# Правая витрина выбранной пещеры / планарного данжа
	var det := PanelContainer.new()
	det.position = Vector2(512, 114)
	det.size = Vector2(1038, 738)
	det.add_theme_stylebox_override("panel", UIStyle.make_panel_style(UIStyle.PANEL_DARK, UIStyle.GOLD_SOFT, 14, 1, 34, 30))
	add_child(det)

	var dv := VBoxContainer.new()
	dv.add_theme_constant_override("separation", 14)
	det.add_child(dv)

	_det_accent = ColorRect.new()
	_det_accent.custom_minimum_size = Vector2(82, 4)
	_det_accent.color = UIStyle.GOLD
	dv.add_child(_det_accent)

	_det_tag = Label.new()
	_det_tag.add_theme_font_override("font", fb)
	_det_tag.add_theme_font_size_override("font_size", 12)
	_det_tag.add_theme_color_override("font_color", UIStyle.GOLD)
	dv.add_child(_det_tag)

	_det_title = Label.new()
	_det_title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_det_title.add_theme_font_override("font", fb)
	_det_title.add_theme_font_size_override("font_size", 36)
	_det_title.add_theme_color_override("font_color", UIStyle.TEXT_LIGHT)
	dv.add_child(_det_title)

	_det_desc = Label.new()
	_det_desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_det_desc.add_theme_font_override("font", fr)
	_det_desc.add_theme_font_size_override("font_size", 15)
	_det_desc.add_theme_color_override("font_color", UIStyle.TEXT_MUTED)
	dv.add_child(_det_desc)

	var sets_hdr := Label.new()
	sets_hdr.text = "ВОЗМОЖНЫЕ НАГРАДЫ — НАБОРЫ РЕЛИКВИЙ"
	sets_hdr.add_theme_font_override("font", fb)
	sets_hdr.add_theme_font_size_override("font_size", 11)
	sets_hdr.add_theme_color_override("font_color", UIStyle.GOLD)
	dv.add_child(sets_hdr)

	_sets_vb = VBoxContainer.new()
	_sets_vb.add_theme_constant_override("separation", 12)
	dv.add_child(_sets_vb)

	var sp := Control.new()
	sp.size_flags_vertical = Control.SIZE_EXPAND_FILL
	dv.add_child(sp)

	var bot_row := HBoxContainer.new()
	bot_row.add_theme_constant_override("separation", 16)
	dv.add_child(bot_row)

	var note := Label.new()
	note.text = "В Пещерах выпадают слоты: Голова, Руки, Тело, Ноги.\nВ Планарных украшениях: Планарная сфера и Соединительная вязь."
	note.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	note.add_theme_font_override("font", fr)
	note.add_theme_font_size_override("font_size", 12)
	note.add_theme_color_override("font_color", UIStyle.TEXT_MUTED)
	bot_row.add_child(note)

	var enter_btn := UIStyle.make_primary_cta("В БОЙ ЗА РЕЛИКВИЯМИ", "Войти в выбранное испытание", -1.0, fb, fr, 340.0, 68.0)
	enter_btn.pressed.connect(func():
		if not _selected_dungeon.is_empty():
			toast_requested.emit("Демо: вход в «%s»" % String(_selected_dungeon.get("name", "")))
	)
	bot_row.add_child(enter_btn)


func _switch_category(cat: String) -> void:
	_category = cat
	var is_cav := cat == "cavern"
	_btn_cavern.add_theme_color_override("font_color", Color(0.06, 0.05, 0.04) if is_cav else UIStyle.GOLD)
	_btn_cavern.add_theme_stylebox_override("normal", UIStyle.make_panel_style(UIStyle.GOLD if is_cav else Color(1, 1, 1, 0.04), UIStyle.GOLD if is_cav else Color(1, 1, 1, 0.16), 6, 1, 13, 7))
	_btn_planar.add_theme_color_override("font_color", Color(0.06, 0.05, 0.04) if not is_cav else UIStyle.VIOLET)
	_btn_planar.add_theme_stylebox_override("normal", UIStyle.make_panel_style(UIStyle.VIOLET if not is_cav else Color(1, 1, 1, 0.04), UIStyle.VIOLET if not is_cav else Color(1, 1, 1, 0.16), 6, 1, 13, 7))

	for ch in _list_vb.get_children():
		ch.queue_free()

	var fb := UIStyle.get_font(true)
	var fr := UIStyle.get_font(false)
	var accent := UIStyle.GOLD if is_cav else UIStyle.VIOLET
	var dungeons: Array = RelicSystem.CAVERN_DUNGEONS if is_cav else RelicSystem.PLANAR_DUNGEONS

	for i in range(dungeons.size()):
		var d: Dictionary = dungeons[i]
		var nb := UIStyle.make_editorial_nav_row({
			"title": "%s  %s" % [String(d.get("icon", "◆")), String(d.get("name", ""))],
			"sub": String(d.get("desc", "")),
			"badge": "0%d" % (i + 1) if i < 9 else str(i + 1),
			"col": accent,
		}, fb, fr, 404.0, 62.0)
		var d_copy: Dictionary = d
		nb.pressed.connect(func(): _select_dungeon(d_copy))
		_list_vb.add_child(nb)

	if not dungeons.is_empty():
		_select_dungeon(dungeons[0])


func _select_dungeon(d: Dictionary) -> void:
	_selected_dungeon = d
	var is_cav := _category == "cavern"
	var accent := UIStyle.GOLD if is_cav else UIStyle.VIOLET
	_det_accent.color = accent
	_det_tag.text = "ПЕЩЕРА КОРРОЗИИ" if is_cav else "ПЛАНАРНЫЕ УКРАШЕНИЯ"
	_det_tag.add_theme_color_override("font_color", accent)
	_det_title.text = "%s  %s" % [String(d.get("icon", "")), String(d.get("name", ""))]
	_det_desc.text = String(d.get("desc", ""))

	for ch in _sets_vb.get_children():
		ch.queue_free()
	var fb := UIStyle.get_font(true)
	var fr := UIStyle.get_font(false)
	var sets: Array = d.get("sets", [])
	for sid_raw in sets:
		var sid := String(sid_raw)
		var s_name := String(RelicSystem.SET_NAMES.get(sid, sid))
		var s_desc := String(RelicSystem.SET_DESCRIPTIONS.get(sid, "Описание бонуса набора."))
		var card := PanelContainer.new()
		card.add_theme_stylebox_override("panel", UIStyle.make_panel_style(Color(0.08, 0.09, 0.13, 0.88), Color(accent.r, accent.g, accent.b, 0.42), 10, 1, 20, 16))
		var vb := VBoxContainer.new()
		vb.add_theme_constant_override("separation", 6)
		card.add_child(vb)

		var tl := Label.new()
		tl.text = s_name
		tl.add_theme_font_override("font", fb)
		tl.add_theme_font_size_override("font_size", 18)
		tl.add_theme_color_override("font_color", accent)
		vb.add_child(tl)

		var dl := Label.new()
		dl.text = s_desc
		dl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		dl.add_theme_font_override("font", fr)
		dl.add_theme_font_size_override("font_size", 13)
		dl.add_theme_color_override("font_color", UIStyle.TEXT_LIGHT)
		vb.add_child(dl)

		_sets_vb.add_child(card)
