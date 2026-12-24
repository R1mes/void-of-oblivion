extends Control

## ПОЛНОЦЕННЫЙ БОЕВОЙ ИНТЕРФЕЙС «ОБСИДИАНОВЫЙ ТАКТИЧЕСКИЙ HUD»
## Точное живое воплощение концепта concept_battle_obsidian.gd,
## напрямую подключённое к реальному BattleManager и методам battle.gd.
## Включается ТОЛЬКО при TeamConfig.experimental_battle_ui == true.

const ThemeOA = preload("res://scripts/ui/obsidian_atlas_theme.gd")

var _battle: Control = null
var _bm: Node = null

var _turn_lbl: Label = null
var _cycle_lbl: Label = null
var _pf_pill: PanelContainer = null
var _pf_lbl: Label = null
var _btn_auto: Button = null
var _btn_speed: Button = null
var _action_bar_vb: VBoxContainer = null
var _enemies_row: HBoxContainer = null
var _allies_row: HBoxContainer = null
var _sp_lbl: Label = null
var _zero_pill: PanelContainer = null
var _zero_lbl: Label = null
var _vec_pill: PanelContainer = null
var _vec_lbl: Label = null
var _hint_lbl: Label = null
var _btn_basic: Button = null
var _btn_enh_basic: Button = null
var _btn_skill_q: Button = null
var _btn_skill_e: Button = null
var _btn_ult: Button = null
var _log_panel: PanelContainer = null
var _log_vb: VBoxContainer = null
var _log_lines: Array[String] = []
var _refresh_queued: bool = false
var _last_speed_2x: bool = false


func setup(battle: Control, bm: Node) -> void:
	_battle = battle
	_bm = bm
	name = "ObsidianBattleView"
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	z_index = 10

	# Скрываем старую визуальную сетку (логика/модалки/VFX/тултипы battle.gd продолжают работать!)
	for old_name in ["TopBar", "ActionBarPanel", "Battlefield", "ActionPanel", "SkillPointsPanel", "LogPanel", "Background"]:
		var n := _battle.get_node_or_null(old_name) as CanvasItem
		if n != null:
			n.visible = false

	# Живой обсидиановый фон строго позади фонов боссов / Жоана / Мусиенко / Доцевой
	if _battle.get_node_or_null("ObsidianAtlasBackdrop") == null:
		var backdrop := ThemeOA.build_backdrop(_battle)
		backdrop.z_index = -50

	_build_top_bar()
	_build_action_bar_left()
	_build_battlefield()
	_build_bottom_dock()
	_build_log_drawer()

	# Подписка на реальные сигналы BattleManager
	if _bm != null:
		_safe_connect(_bm, "action_order_changed", _queue_refresh)
		_safe_connect(_bm, "unit_updated", func(_u): _queue_refresh())
		_safe_connect(_bm, "skill_points_changed", func(_p): _update_resources())
		_safe_connect(_bm, "xaeroh_changed", func(_x): _update_resources())
		_safe_connect(_bm, "log_added", _on_log_added)
		_safe_connect(_bm, "pure_fiction_score_changed", func(_s, _m): _update_top_bar())
		_safe_connect(_bm, "pure_fiction_grit_changed", func(_g, _surge): _update_top_bar())

	refresh_all()


func _safe_connect(obj: Object, sig: String, cb: Callable) -> void:
	if obj.has_signal(sig) and not obj.is_connected(sig, cb):
		obj.connect(sig, cb)


func _queue_refresh() -> void:
	if _refresh_queued:
		return
	_refresh_queued = true
	call_deferred("_flush_refresh")


func _flush_refresh() -> void:
	_refresh_queued = false
	if is_instance_valid(self) and is_instance_valid(_bm):
		refresh_all()


func _process(_delta: float) -> void:
	# Мягко синхронизируем текст доступности кнопок и подсказки цели с состоянием battle.gd
	if _battle == null or _bm == null or not is_instance_valid(_bm):
		return
	_sync_action_buttons_state()


func refresh_all() -> void:
	_update_top_bar()
	_update_action_bar()
	_update_enemies()
	_update_allies()
	_update_resources()
	_sync_action_buttons_state()


func _build_top_bar() -> void:
	var fb := ThemeOA.get_font(true)
	var fr := ThemeOA.get_font(false)

	var top := PanelContainer.new()
	top.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	top.offset_left = 16
	top.offset_right = -16
	top.offset_top = 10
	top.offset_bottom = 60
	top.add_theme_stylebox_override("panel", ThemeOA.make_panel_style(Color(0.042, 0.048, 0.080, 0.92), Color(0.92, 0.74, 0.34, 0.32), 10, 1, 16, 6))
	add_child(top)

	var hb := HBoxContainer.new()
	hb.add_theme_constant_override("separation", 14)
	top.add_child(hb)

	_turn_lbl = Label.new()
	_turn_lbl.text = "ХОД: —"
	_turn_lbl.add_theme_font_override("font", fb)
	_turn_lbl.add_theme_font_size_override("font_size", 14)
	_turn_lbl.add_theme_color_override("font_color", ThemeOA.TEXT_LIGHT)
	hb.add_child(_turn_lbl)

	_cycle_lbl = Label.new()
	_cycle_lbl.text = "ЦИКЛ 0"
	_cycle_lbl.add_theme_font_override("font", fb)
	_cycle_lbl.add_theme_font_size_override("font_size", 12)
	_cycle_lbl.add_theme_color_override("font_color", ThemeOA.GOLD)
	hb.add_child(_cycle_lbl)

	_pf_pill = PanelContainer.new()
	_pf_pill.visible = false
	_pf_pill.add_theme_stylebox_override("panel", ThemeOA.make_panel_style(Color(0.085, 0.072, 0.050, 0.92), ThemeOA.GOLD, 8, 1, 12, 3))
	_pf_lbl = Label.new()
	_pf_lbl.add_theme_font_override("font", fb)
	_pf_lbl.add_theme_font_size_override("font_size", 11)
	_pf_lbl.add_theme_color_override("font_color", ThemeOA.GOLD_BRIGHT)
	_pf_pill.add_child(_pf_lbl)
	hb.add_child(_pf_pill)

	var sp := Control.new()
	sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hb.add_child(sp)

	var btn_help := _make_top_pill("Способности", fr, ThemeOA.TEXT_LIGHT)
	btn_help.custom_minimum_size = Vector2(114, 34)
	btn_help.pressed.connect(func():
		var old_btn := _battle.get_node_or_null("%BtnSkillsHelp") as Button
		if old_btn: old_btn.pressed.emit()
	)
	hb.add_child(btn_help)

	_btn_auto = _make_top_pill("Авто", fb, ThemeOA.ICE)
	_btn_auto.pressed.connect(func():
		var auto_ctrl = _battle.get("_auto_battle_controller")
		if auto_ctrl != null and auto_ctrl.has_method("toggle"):
			auto_ctrl.call("toggle")
		elif auto_ctrl != null and auto_ctrl.has_method("set_enabled"):
			var cur := bool(auto_ctrl.get("is_enabled"))
			auto_ctrl.call("set_enabled", not cur)
		_sync_auto_style()
	)
	hb.add_child(_btn_auto)

	_btn_speed = _make_top_pill("×1", fb, ThemeOA.GOLD)
	_btn_speed.pressed.connect(func():
		if _battle.has_method("_on_speed_toggle_pressed"):
			_battle.call("_on_speed_toggle_pressed")
		_last_speed_2x = not _last_speed_2x
		_btn_speed.text = "×2" if _last_speed_2x else "×1"
		ThemeOA.style_tab_button(_btn_speed, _last_speed_2x, ThemeOA.GOLD)
	)
	hb.add_child(_btn_speed)

	var btn_log := _make_top_pill("Журнал", fr, ThemeOA.TEXT_LIGHT)
	btn_log.pressed.connect(func(): _log_panel.visible = not _log_panel.visible)
	hb.add_child(btn_log)

	var btn_menu := _make_top_pill("Меню", fr, ThemeOA.CRIMSON)
	btn_menu.pressed.connect(func():
		var g_btn := _battle.get_node_or_null("TopBar/BtnGiveUp") as Button
		if g_btn == null:
			for ch in _battle.get_node("TopBar").get_children():
				if ch is Button and ("Сдаться" in ch.text or "Меню" in ch.text or "⚙" in ch.text):
					g_btn = ch as Button
					break
		if g_btn != null:
			g_btn.pressed.emit()
		elif _battle.has_method("_on_give_up_pressed"):
			_battle.call("_on_give_up_pressed")
	)
	hb.add_child(btn_menu)


func _build_action_bar_left() -> void:
	var fb := ThemeOA.get_font(true)
	var strip := VBoxContainer.new()
	strip.position = Vector2(16, 70)
	strip.custom_minimum_size = Vector2(126, 0)
	strip.add_theme_constant_override("separation", 5)
	strip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(strip)

	var hdr := Label.new()
	hdr.text = "ХОДЫ  ↓"
	hdr.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hdr.add_theme_font_override("font", fb)
	hdr.add_theme_font_size_override("font_size", 11)
	hdr.add_theme_color_override("font_color", ThemeOA.GOLD)
	strip.add_child(hdr)

	_action_bar_vb = VBoxContainer.new()
	_action_bar_vb.add_theme_constant_override("separation", 5)
	_action_bar_vb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	strip.add_child(_action_bar_vb)


func _build_battlefield() -> void:
	_enemies_row = HBoxContainer.new()
	_enemies_row.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	_enemies_row.offset_left = 158
	_enemies_row.offset_right = -20
	_enemies_row.offset_top = 86
	_enemies_row.offset_bottom = 390
	_enemies_row.alignment = BoxContainer.ALIGNMENT_CENTER
	_enemies_row.add_theme_constant_override("separation", 18)
	_enemies_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_enemies_row)

	_allies_row = HBoxContainer.new()
	_allies_row.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	_allies_row.offset_left = 158
	_allies_row.offset_right = -20
	_allies_row.offset_top = -430
	_allies_row.offset_bottom = -112
	_allies_row.alignment = BoxContainer.ALIGNMENT_CENTER
	_allies_row.add_theme_constant_override("separation", 12)
	_allies_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_allies_row)


func _build_bottom_dock() -> void:
	var fb := ThemeOA.get_font(true)
	var fr := ThemeOA.get_font(false)

	var dock := PanelContainer.new()
	dock.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	dock.offset_left = 16
	dock.offset_right = -16
	dock.offset_top = -102
	dock.offset_bottom = -6
	dock.add_theme_stylebox_override("panel", ThemeOA.make_panel_style(Color(0.040, 0.046, 0.078, 0.96), Color(0.92, 0.74, 0.34, 0.42), 14, 1, 18, 10))
	add_child(dock)

	var hb := HBoxContainer.new()
	hb.add_theme_constant_override("separation", 16)
	dock.add_child(hb)

	# Слева: Ресурсы (ОН / Зеро / Векторы)
	var res_vb := VBoxContainer.new()
	res_vb.alignment = BoxContainer.ALIGNMENT_CENTER
	res_vb.add_theme_constant_override("separation", 5)
	hb.add_child(res_vb)

	var sp_pill := PanelContainer.new()
	sp_pill.add_theme_stylebox_override("panel", ThemeOA.make_panel_style(Color(0.062, 0.068, 0.104, 0.92), ThemeOA.GOLD, 12, 1, 14, 4))
	_sp_lbl = Label.new()
	_sp_lbl.text = "ОН  ◆ ◆ ◆ ◇ ◇  3/5"
	_sp_lbl.add_theme_font_override("font", fb)
	_sp_lbl.add_theme_font_size_override("font_size", 12)
	_sp_lbl.add_theme_color_override("font_color", ThemeOA.GOLD_BRIGHT)
	sp_pill.add_child(_sp_lbl)
	res_vb.add_child(sp_pill)

	var res2 := HBoxContainer.new()
	res2.add_theme_constant_override("separation", 8)
	res_vb.add_child(res2)

	_zero_pill = PanelContainer.new()
	_zero_pill.add_theme_stylebox_override("panel", ThemeOA.make_panel_style(Color(0.095, 0.052, 0.062, 0.92), ThemeOA.CRIMSON, 12, 1, 12, 3))
	_zero_lbl = Label.new()
	_zero_lbl.add_theme_font_override("font", fb)
	_zero_lbl.add_theme_font_size_override("font_size", 11)
	_zero_lbl.add_theme_color_override("font_color", Color(1.0, 0.62, 0.56))
	_zero_pill.add_child(_zero_lbl)
	res2.add_child(_zero_pill)

	_vec_pill = PanelContainer.new()
	_vec_pill.add_theme_stylebox_override("panel", ThemeOA.make_panel_style(Color(0.048, 0.088, 0.118, 0.92), ThemeOA.ICE, 12, 1, 12, 3))
	_vec_lbl = Label.new()
	_vec_lbl.add_theme_font_override("font", fb)
	_vec_lbl.add_theme_font_size_override("font_size", 11)
	_vec_lbl.add_theme_color_override("font_color", ThemeOA.ICE)
	_vec_pill.add_child(_vec_lbl)
	res2.add_child(_vec_pill)

	# Центр: крупные чистые плитки способностей в одну линию в самом низу!
	var sk_hb := HBoxContainer.new()
	sk_hb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sk_hb.alignment = BoxContainer.ALIGNMENT_CENTER
	sk_hb.add_theme_constant_override("separation", 12)
	hb.add_child(sk_hb)

	_btn_basic = _make_skill_btn("БАЗОВАЯ [1]", Color(0.32, 0.88, 0.62), fb)
	_btn_basic.pressed.connect(func(): _battle.call("_on_basic_pressed"))
	sk_hb.add_child(_btn_basic)

	_btn_enh_basic = _make_skill_btn("УСИЛ. БА", Color(0.38, 0.96, 0.72), fb)
	_btn_enh_basic.visible = false
	_btn_enh_basic.pressed.connect(func(): _battle.call("_on_enhanced_basic_pressed"))
	sk_hb.add_child(_btn_enh_basic)

	_btn_skill_q = _make_skill_btn("НАВЫК Q [2]", ThemeOA.ICE, fb)
	_btn_skill_q.pressed.connect(func(): _battle.call("_on_skill_pressed"))
	sk_hb.add_child(_btn_skill_q)

	_btn_skill_e = _make_skill_btn("НАВЫК E [3]", ThemeOA.GOLD, fb)
	_btn_skill_e.pressed.connect(func(): _battle.call("_on_skill_e_pressed"))
	sk_hb.add_child(_btn_skill_e)

	_btn_ult = _make_skill_btn("★ УЛЬТА", ThemeOA.GOLD_BRIGHT, fb)
	_btn_ult.pressed.connect(func(): _battle.call("_on_ult_pressed"))
	sk_hb.add_child(_btn_ult)

	# Справа: короткая подсказка управления
	_hint_lbl = Label.new()
	_hint_lbl.custom_minimum_size = Vector2(215, 0)
	_hint_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_hint_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_hint_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_hint_lbl.add_theme_font_override("font", fr)
	_hint_lbl.add_theme_font_size_override("font_size", 11)
	_hint_lbl.add_theme_color_override("font_color", ThemeOA.TEXT_MUTED)
	_hint_lbl.text = "Клик по врагу — цель\nПКМ по карточке — детали"
	hb.add_child(_hint_lbl)


func _build_log_drawer() -> void:
	var fb := ThemeOA.get_font(true)
	_log_panel = PanelContainer.new()
	_log_panel.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	_log_panel.offset_left = -410
	_log_panel.offset_right = -18
	_log_panel.offset_top = 72
	_log_panel.offset_bottom = 440
	_log_panel.visible = false
	_log_panel.add_theme_stylebox_override("panel", ThemeOA.make_panel_style(Color(0.042, 0.048, 0.078, 0.96), ThemeOA.GOLD_SOFT, 14, 1, 16, 14))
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

	var sc := ScrollContainer.new()
	sc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	vb.add_child(sc)

	_log_vb = VBoxContainer.new()
	_log_vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_log_vb.add_theme_constant_override("separation", 4)
	sc.add_child(_log_vb)


func _on_log_added(msg: String) -> void:
	_log_lines.append(msg)
	if _log_lines.size() > 35:
		_log_lines.pop_front()
	if _log_vb == null:
		return
	var l := Label.new()
	l.text = "• " + msg
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.add_theme_font_override("font", ThemeOA.get_font(false))
	l.add_theme_font_size_override("font_size", 11)
	l.add_theme_color_override("font_color", ThemeOA.TEXT_LIGHT)
	_log_vb.add_child(l)
	while _log_vb.get_child_count() > 35:
		var old := _log_vb.get_child(0)
		_log_vb.remove_child(old)
		old.queue_free()


func _update_top_bar() -> void:
	var cur = _bm.current_unit
	if cur != null and is_instance_valid(cur):
		_turn_lbl.text = "ХОД: %s" % str(cur.display_name).to_upper()
	else:
		_turn_lbl.text = "ХОД: —"

	var cyc: int = _bm.get_current_cycles() if _bm.has_method("get_current_cycles") else 0
	var av: int = int(round(float(_bm.accumulated_av))) if _bm.get("accumulated_av") != null else 0
	_cycle_lbl.text = "ЦИКЛ %d  •  ИД %d" % [cyc, av]

	var is_pf: bool = str(_bm.battle_mode).begins_with("pure_fiction_") or str(TeamConfig.battle_mode).begins_with("pure_fiction_")
	_pf_pill.visible = is_pf
	if is_pf:
		var score := int(_bm.get("pure_fiction_score_half1")) + int(_bm.get("pure_fiction_score_half2"))
		var grit := int(_bm.get("pure_fiction_grit"))
		_pf_lbl.text = "ЧИСТЫЙ ВЫМЫСЕЛ  •  %d  •  GRIT %d" % [score, grit]
	_sync_auto_style()


func _sync_auto_style() -> void:
	var auto_ctrl = _battle.get("_auto_battle_controller")
	var on := false
	if auto_ctrl != null and auto_ctrl.get("is_enabled") != null:
		on = bool(auto_ctrl.get("is_enabled"))
	ThemeOA.style_tab_button(_btn_auto, on, ThemeOA.ICE)


func _update_resources() -> void:
	var sp: int = clampi(int(_bm.skill_points), 0, 5)
	var pips := ""
	for i in range(5):
		pips += "◆ " if i < sp else "◇ "
	_sp_lbl.text = "ОН   %s  %d / 5" % [pips.strip_edges(), sp]

	var zero_val: int = int(_bm.call("get_xaeroh")) if _bm.has_method("get_xaeroh") else 0
	var show_zero := zero_val > 0
	if not show_zero:
		for a in _bm.allies:
			if a != null and is_instance_valid(a) and ("light_devourer" in str(a.id) or str(a.id) in ["lenskaya_antimatter", "velzebul", "satomi"]):
				show_zero = true
				break
	_zero_pill.visible = show_zero
	_zero_lbl.text = "ЗЕРО  %d" % zero_val

	var vec_val: int = int(_bm.call("get_console_vectors")) if _bm.has_method("get_console_vectors") else 0
	_vec_pill.visible = vec_val > 0
	_vec_lbl.text = "ВЕКТОРЫ  %d" % vec_val


func _update_action_bar() -> void:
	for ch in _action_bar_vb.get_children():
		_action_bar_vb.remove_child(ch)
		ch.queue_free()

	var fb := ThemeOA.get_font(true)
	var active_u = _bm.current_unit
	var order: Array = _bm.get_action_preview() if _bm.has_method("get_action_preview") else []
	var shown := 0

	if active_u != null and is_instance_valid(active_u) and active_u.is_alive():
		_action_bar_vb.add_child(_make_action_portrait(active_u, 0.0, true, fb))
		shown += 1

	for u in order:
		if shown >= 8:
			break
		if u == null or not is_instance_valid(u) or not u.is_alive():
			continue
		if u == active_u and shown == 1:
			continue
		_action_bar_vb.add_child(_make_action_portrait(u, float(u.action_value), false, fb))
		shown += 1


func _make_action_portrait(unit: CombatUnit, av: float, is_active: bool, fb: Font) -> Control:
	var is_memo := unit is Memosprite
	var is_enemy := not unit.is_ally
	var col: Color = ThemeOA.CRIMSON if is_enemy else CombatConstants.get_element_color(unit.element)
	var sz := Vector2(124, 78) if is_active else Vector2(110, 64)

	var card := Control.new()
	card.custom_minimum_size = sz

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
	bg.color = Color(col.r * 0.20 + 0.04, col.g * 0.18 + 0.04, col.b * 0.18 + 0.07, 1.0)
	mask.add_child(bg)

	var splash_id: String = String(unit.get_meta("copied_ally_id", unit.id)) if unit.id == "dotseva_reflection" else String(unit.id)
	var sp_path := CharacterRegistry.get_character_splash_path(splash_id)
	if sp_path != "" and ResourceLoader.exists(sp_path):
		var tr := TextureRect.new()
		tr.texture = load(sp_path) as Texture2D
		tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		tr.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		mask.add_child(tr)

	var grad := Gradient.new()
	grad.offsets = PackedFloat32Array([0.0, 0.50, 1.0])
	grad.colors = PackedColorArray([Color(0, 0, 0, 0.05), Color(0.02, 0.025, 0.04, 0.35), Color(0.02, 0.025, 0.04, 0.94)])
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
	frame.add_theme_stylebox_override("panel", ThemeOA.make_panel_style(Color(0, 0, 0, 0), ThemeOA.GOLD if is_active else col, 8, 2 if is_active else 1, 0, 0))
	card.add_child(frame)

	var av_l := Label.new()
	av_l.text = "СЕЙЧАС" if is_active else ("ИД %d" % int(round(av)))
	av_l.position = Vector2(6, 3)
	av_l.add_theme_font_override("font", fb)
	av_l.add_theme_font_size_override("font_size", 9)
	av_l.add_theme_color_override("font_color", ThemeOA.GOLD_BRIGHT if is_active else ThemeOA.TEXT_LIGHT)
	av_l.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.9))
	av_l.add_theme_constant_override("shadow_offset_x", 1)
	av_l.add_theme_constant_override("shadow_offset_y", 1)
	card.add_child(av_l)

	if is_memo:
		var mb := Label.new()
		mb.text = "ДУХ"
		mb.position = Vector2(sz.x - 30, 3)
		mb.add_theme_font_override("font", fb)
		mb.add_theme_font_size_override("font_size", 8)
		mb.add_theme_color_override("font_color", ThemeOA.ICE)
		card.add_child(mb)

	var nm := Label.new()
	nm.text = str(unit.display_name)
	nm.position = Vector2(6, sz.y - 18)
	nm.size = Vector2(sz.x - 12, 16)
	nm.clip_text = true
	nm.add_theme_font_override("font", fb)
	nm.add_theme_font_size_override("font_size", 9)
	nm.add_theme_color_override("font_color", ThemeOA.TEXT_LIGHT)
	card.add_child(nm)
	return card


func _update_enemies() -> void:
	for ch in _enemies_row.get_children():
		_enemies_row.remove_child(ch)
		ch.queue_free()

	var fb := ThemeOA.get_font(true)
	var fr := ThemeOA.get_font(false)
	for u in _bm.enemies:
		if u == null or not is_instance_valid(u) or not u.is_alive():
			continue
		var rank: int = int(_battle.call("_get_enemy_priority_rank", u)) if _battle.has_method("_get_enemy_priority_rank") else 1
		var is_boss: bool = rank >= 3
		var w: float = 380.0 if is_boss else (310.0 if rank == 2 else 276.0)
		var h: float = 266.0 if is_boss else (246.0 if rank == 2 else 232.0)

		var card := PanelContainer.new()
		card.custom_minimum_size = Vector2(w, h)
		card.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		card.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		var border_col := ThemeOA.CRIMSON if is_boss else Color(1, 1, 1, 0.22)
		card.add_theme_stylebox_override("panel", ThemeOA.make_panel_style(Color(0.056, 0.048, 0.088, 0.90), border_col, 14, 2 if is_boss else 1, 12, 10))
		_enemies_row.add_child(card)

		var vb := VBoxContainer.new()
		vb.add_theme_constant_override("separation", 4)
		vb.mouse_filter = Control.MOUSE_FILTER_IGNORE
		card.add_child(vb)

		var top_r := HBoxContainer.new()
		vb.add_child(top_r)
		var tag := Label.new()
		tag.text = "БОСС" if is_boss else "ВРАГ"
		tag.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		tag.add_theme_font_override("font", fb)
		tag.add_theme_font_size_override("font_size", 9)
		tag.add_theme_color_override("font_color", ThemeOA.CRIMSON if is_boss else ThemeOA.TEXT_MUTED)
		top_r.add_child(tag)

		var wk_txt := ""
		if u.get("weaknesses") != null:
			for w_el in u.weaknesses:
				wk_txt += CombatConstants.get_element_symbol(int(w_el)) + " "
		var wk := Label.new()
		wk.text = wk_txt.strip_edges()
		wk.add_theme_font_override("font", fb)
		wk.add_theme_font_size_override("font_size", 11)
		top_r.add_child(wk)

		var art_wrap := Control.new()
		art_wrap.size_flags_vertical = Control.SIZE_EXPAND_FILL
		art_wrap.mouse_filter = Control.MOUSE_FILTER_IGNORE
		vb.add_child(art_wrap)
		var enemy_splash_id: String = String(u.get_meta("copied_ally_id", u.id)) if u.id == "dotseva_reflection" else String(u.id)
		_fill_portrait(art_wrap, enemy_splash_id, Color(0.88, 0.34, 0.42), "⚔", fb)

		var nm := Label.new()
		nm.text = str(u.display_name)
		nm.clip_text = true
		nm.add_theme_font_override("font", fb)
		nm.add_theme_font_size_override("font_size", 13 if is_boss else 11)
		nm.add_theme_color_override("font_color", ThemeOA.TEXT_LIGHT)
		vb.add_child(nm)

		# Стойкость + Псевдостойкость
		if float(u.max_toughness) > 0.0:
			var t_bg := ColorRect.new()
			t_bg.custom_minimum_size = Vector2(0, 6)
			t_bg.color = Color(1, 1, 1, 0.14)
			vb.add_child(t_bg)
			var exo := float(u.get_meta("exo_toughness", 0.0))
			var t_fg := ColorRect.new()
			if exo > 0.0 and float(u.toughness) <= 0.0:
				var emax := maxf(1.0, float(u.get_meta("exo_max_toughness", u.max_toughness * 0.4)))
				t_fg.anchor_right = clampf(exo / emax, 0.0, 1.0)
				t_fg.color = Color(0.98, 0.42, 0.22)
			else:
				t_fg.anchor_right = clampf(float(u.toughness) / maxf(1.0, float(u.max_toughness)), 0.0, 1.0)
				t_fg.color = Color(0.96, 0.96, 0.98)
			t_fg.anchor_bottom = 1.0
			t_bg.add_child(t_fg)

		# ХП + Щит
		var hp_bg := ColorRect.new()
		hp_bg.custom_minimum_size = Vector2(0, 9)
		hp_bg.color = Color(0.18, 0.06, 0.08, 0.92)
		vb.add_child(hp_bg)
		var hp_fg := ColorRect.new()
		hp_fg.anchor_right = clampf(float(u.stats.hp) / maxf(1.0, float(u.stats.max_hp)), 0.0, 1.0)
		hp_fg.anchor_bottom = 1.0
		hp_fg.color = Color(0.94, 0.30, 0.36)
		hp_bg.add_child(hp_fg)

		var sh := float(u.get_meta("shield_value", 0.0))
		if sh > 0.0:
			var sh_fg := ColorRect.new()
			sh_fg.anchor_right = clampf(sh / maxf(1.0, float(u.stats.max_hp)), 0.0, 1.0)
			sh_fg.anchor_bottom = 1.0
			sh_fg.color = Color(0.96, 0.97, 1.0, 0.72)
			hp_bg.add_child(sh_fg)

		var hp_l := Label.new()
		hp_l.text = "%d / %d (%d%%)" % [int(u.stats.hp), int(u.stats.max_hp), int(round(100.0 * float(u.stats.hp) / maxf(1.0, float(u.stats.max_hp))))]
		hp_l.add_theme_font_override("font", fr)
		hp_l.add_theme_font_size_override("font_size", 10)
		hp_l.add_theme_color_override("font_color", ThemeOA.TEXT_MUTED)
		vb.add_child(hp_l)

		var u_ref: CombatUnit = u
		card.gui_input.connect(func(ev: InputEvent):
			if ev is InputEventMouseButton and ev.pressed:
				if ev.button_index == MOUSE_BUTTON_RIGHT:
					_battle.call("_open_inspect", u_ref)
				elif ev.button_index == MOUSE_BUTTON_LEFT:
					_battle.call("_on_target_pressed", u_ref, false)
		)


func _update_allies() -> void:
	for ch in _allies_row.get_children():
		_allies_row.remove_child(ch)
		ch.queue_free()

	var all_units: Array = _bm.get_all_allies_and_memosprites(true) if _bm.has_method("get_all_allies_and_memosprites") else _bm.allies
	var cnt := maxi(all_units.size(), 1)
	var card_w := clampf((1400.0 - float(cnt - 1) * 12.0) / float(cnt), 166.0, 232.0)
	var fb := ThemeOA.get_font(true)
	var fr := ThemeOA.get_font(false)
	var cur = _bm.current_unit

	for u in all_units:
		if u == null or not is_instance_valid(u) or not u.is_alive():
			continue
		var is_memo := u is Memosprite
		var is_turn: bool = (u == cur)
		var col := CombatConstants.get_element_color(u.element)
		var has_ult := (not is_memo and float(u.max_energy) > 0.0 and float(u.energy) >= float(u.max_energy))

		var card := PanelContainer.new()
		card.custom_minimum_size = Vector2(card_w, 294 if is_turn else 274)
		card.size_flags_vertical = Control.SIZE_SHRINK_END
		card.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		card.add_theme_stylebox_override("panel", ThemeOA.make_panel_style(
			Color(0.052, 0.060, 0.096, 0.94),
			ThemeOA.GOLD if is_turn else (ThemeOA.ICE if is_memo else Color(col.r, col.g, col.b, 0.48)),
			12, 2 if (is_turn or is_memo) else 1, 9, 8
		))
		_allies_row.add_child(card)

		var vb := VBoxContainer.new()
		vb.add_theme_constant_override("separation", 4)
		vb.mouse_filter = Control.MOUSE_FILTER_IGNORE
		card.add_child(vb)

		var hdr := HBoxContainer.new()
		vb.add_child(hdr)
		var nm := Label.new()
		nm.text = "%s %s" % [CombatConstants.get_element_symbol(u.element), str(u.display_name)]
		nm.clip_text = true
		nm.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		nm.add_theme_font_override("font", fb)
		nm.add_theme_font_size_override("font_size", 11)
		nm.add_theme_color_override("font_color", ThemeOA.TEXT_LIGHT)
		hdr.add_child(nm)
		if is_memo:
			var ml := Label.new()
			ml.text = "ДУХ"
			ml.add_theme_font_override("font", fb)
			ml.add_theme_font_size_override("font_size", 8)
			ml.add_theme_color_override("font_color", ThemeOA.ICE)
			hdr.add_child(ml)

		var p_wrap := Control.new()
		p_wrap.custom_minimum_size = Vector2(0, 108)
		p_wrap.mouse_filter = Control.MOUSE_FILTER_IGNORE
		vb.add_child(p_wrap)
		_fill_portrait(p_wrap, u.id, col, CombatConstants.get_element_symbol(u.element), fb)

		# ХП + Щит
		var hp_bg := ColorRect.new()
		hp_bg.custom_minimum_size = Vector2(0, 8)
		hp_bg.color = Color(1, 1, 1, 0.12)
		vb.add_child(hp_bg)
		var hp_fg := ColorRect.new()
		hp_fg.anchor_right = clampf(float(u.stats.hp) / maxf(1.0, float(u.stats.max_hp)), 0.0, 1.0)
		hp_fg.anchor_bottom = 1.0
		hp_fg.color = Color(0.30, 0.90, 0.62)
		hp_bg.add_child(hp_fg)
		var sh := float(u.get_meta("shield_value", 0.0))
		if sh > 0.0:
			var sh_fg := ColorRect.new()
			sh_fg.anchor_right = clampf(sh / maxf(1.0, float(u.stats.max_hp)), 0.0, 0.5)
			sh_fg.anchor_bottom = 1.0
			sh_fg.color = Color(0.95, 0.96, 1.0, 0.72)
			hp_bg.add_child(sh_fg)

		var hp_l := Label.new()
		hp_l.text = "HP %d/%d%s" % [int(u.stats.hp), int(u.stats.max_hp), (" • Щит %d" % int(sh)) if sh > 0.0 else ""]
		hp_l.clip_text = true
		hp_l.add_theme_font_override("font", fr)
		hp_l.add_theme_font_size_override("font_size", 9)
		hp_l.add_theme_color_override("font_color", ThemeOA.TEXT_MUTED)
		vb.add_child(hp_l)

		# Блок статусов (живой, компактный)
		var st_box := PanelContainer.new()
		st_box.size_flags_vertical = Control.SIZE_EXPAND_FILL
		st_box.add_theme_stylebox_override("panel", ThemeOA.make_panel_style(Color(0.036, 0.042, 0.068, 0.76), Color(col.r, col.g, col.b, 0.24), 6, 1, 6, 4))
		var st_l := Label.new()
		st_l.text = _compact_status_text(u)
		st_l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		st_l.add_theme_font_override("font", fr)
		st_l.add_theme_font_size_override("font_size", 9)
		st_l.add_theme_color_override("font_color", Color(0.90, 0.92, 0.97))
		st_box.add_child(st_l)
		vb.add_child(st_box)

		# Энергия + кнопка ★ СВЕРХСП.
		if not is_memo:
			var en_row := HBoxContainer.new()
			vb.add_child(en_row)
			var en_l := Label.new()
			en_l.text = "ЭН %d/%d" % [int(u.energy), int(u.max_energy)]
			en_l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			en_l.add_theme_font_override("font", fb)
			en_l.add_theme_font_size_override("font_size", 9)
			en_l.add_theme_color_override("font_color", ThemeOA.GOLD if has_ult else ThemeOA.TEXT_MUTED)
			en_row.add_child(en_l)
			if has_ult:
				var u_btn := Button.new()
				u_btn.text = "★ УЛЬТА"
				u_btn.custom_minimum_size = Vector2(78, 24)
				u_btn.add_theme_font_override("font", fb)
				u_btn.add_theme_font_size_override("font_size", 9)
				u_btn.add_theme_color_override("font_color", Color(0.06, 0.05, 0.04))
				ThemeOA.style_primary_cta(u_btn, 0.05)
				var u_ref_b: CombatUnit = u
				u_btn.pressed.connect(func(): _battle.call("_on_card_ult_pressed", u_ref_b))
				en_row.add_child(u_btn)

		var u_ref: CombatUnit = u
		card.gui_input.connect(func(ev: InputEvent):
			if ev is InputEventMouseButton and ev.pressed:
				if ev.button_index == MOUSE_BUTTON_RIGHT:
					_battle.call("_open_inspect", u_ref)
				elif ev.button_index == MOUSE_BUTTON_LEFT:
					_battle.call("_on_target_pressed", u_ref, true)
		)


func _compact_status_text(unit: CombatUnit) -> String:
	var tags: Array[String] = []
	var zt := int(unit.get_meta("musienko_ld_zone_turns", 0))
	if zt > 0:
		tags.append("• Молчание (%d х.)" % zt)
	if unit.has_meta("naama_ld_lord_turns") and int(unit.get_meta("naama_ld_lord_turns", 0)) > 0:
		tags.append("• Лорд Опуст. (%d х.)" % int(unit.get_meta("naama_ld_lord_turns", 0)))
	if float(unit.get_meta("shield_value", 0.0)) > 0.0:
		tags.append("• Щит: %d" % int(float(unit.get_meta("shield_value", 0.0))))
	if unit is Memosprite:
		var ms := unit as Memosprite
		if ms.charge_comp != null:
			tags.append("• Заряд: %d%%" % int(ms.charge_comp.charge))
	if tags.is_empty():
		return "— ПКМ для подробностей"
	return "\n".join(tags)


func _sync_action_buttons_state() -> void:
	var ob := _battle.get_node_or_null("%BtnBasic") as Button
	var oe := _battle.get_node_or_null("%BtnEnhancedBasic") as Button
	var oq := _battle.get_node_or_null("%BtnSkill") as Button
	var os := _battle.get_node_or_null("%BtnSkillE") as Button
	var ou := _battle.get_node_or_null("%BtnUlt") as Button
	if ob:
		_btn_basic.visible = ob.visible
		_btn_basic.disabled = ob.disabled
		_btn_basic.text = ob.text
	if oe:
		_btn_enh_basic.visible = oe.visible
		_btn_enh_basic.disabled = oe.disabled
		_btn_enh_basic.text = oe.text
	if oq:
		_btn_skill_q.visible = oq.visible
		_btn_skill_q.disabled = oq.disabled
		_btn_skill_q.text = oq.text
	if os:
		_btn_skill_e.visible = os.visible
		_btn_skill_e.disabled = os.disabled
		_btn_skill_e.text = os.text
	if ou:
		_btn_ult.visible = ou.visible
		_btn_ult.disabled = ou.disabled
		_btn_ult.text = ou.text


func _fill_portrait(wrap: Control, char_id: String, col: Color, sym: String, fb: Font) -> void:
	var mask := Panel.new()
	mask.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mask.clip_children = CanvasItem.CLIP_CHILDREN_ONLY
	mask.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var msb := StyleBoxFlat.new()
	msb.bg_color = Color(1, 1, 1, 1)
	msb.set_corner_radius_all(8)
	mask.add_theme_stylebox_override("panel", msb)
	wrap.add_child(mask)

	var bg := ColorRect.new()
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg.color = Color(col.r * 0.16 + 0.04, col.g * 0.16 + 0.04, col.b * 0.18 + 0.06, 1.0)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	mask.add_child(bg)

	var sp := CharacterRegistry.get_character_splash_path(char_id)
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
		sl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		sl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		sl.add_theme_font_override("font", fb)
		sl.add_theme_font_size_override("font_size", 36)
		sl.add_theme_color_override("font_color", col)
		sl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		mask.add_child(sl)


func _make_top_pill(txt: String, font: Font, col: Color) -> Button:
	var b := Button.new()
	b.text = txt
	b.custom_minimum_size = Vector2(84, 34)
	b.add_theme_font_override("font", font)
	b.add_theme_font_size_override("font_size", 11)
	ThemeOA.style_tab_button(b, false, col)
	return b


func _make_skill_btn(txt: String, col: Color, fb: Font) -> Button:
	var b := Button.new()
	b.text = txt
	b.custom_minimum_size = Vector2(184, 62)
	b.add_theme_font_override("font", fb)
	b.add_theme_font_size_override("font_size", 13)
	b.add_theme_color_override("font_color", ThemeOA.TEXT_LIGHT)
	var sb_n := StyleBoxFlat.new()
	sb_n.bg_color = Color(0.062, 0.070, 0.110, 0.96)
	sb_n.border_color = Color(col.r, col.g, col.b, 0.65)
	sb_n.border_width_bottom = 3
	sb_n.border_width_left = 1
	sb_n.border_width_right = 1
	sb_n.border_width_top = 1
	sb_n.set_corner_radius_all(8)
	var sb_h := sb_n.duplicate() as StyleBoxFlat
	sb_h.bg_color = Color(col.r * 0.24 + 0.07, col.g * 0.22 + 0.07, col.b * 0.20 + 0.09, 0.98)
	sb_h.border_color = col
	sb_h.shadow_color = Color(col.r, col.g, col.b, 0.30)
	sb_h.shadow_size = 10
	b.add_theme_stylebox_override("normal", sb_n)
	b.add_theme_stylebox_override("hover", sb_h)
	b.add_theme_stylebox_override("pressed", sb_h)
	b.add_theme_stylebox_override("focus", sb_h)
	b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	return b
