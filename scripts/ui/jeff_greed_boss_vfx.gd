extends Control

## Полноценный UI и VFX-модуль босса «Джефф • Носитель Алчности» и «Банды Джеффа»:
## 1. Информативная панель сцены «🎭 ШОУ АЛЧНОСТИ» (справа сверху, не перекрывает ультимейты и шкалу ходов):
##    - Крупная единая полоса «ОБЩЕЕ ЗДОРОВЬЕ БАНДЫ (5 ВРАГОВ)» с плавным шлейфом урона и всплывающими дельтами.
##    - Живая схема 5 участников в порядке слотов с мгновенной цветовой индикацией (🔥 Возбуждение vs 💝 Ласки).
##    - Понятная тактическая подсказка для игрока в 1 строку.
##    - Во 2-й фазе — отдельный блок таймера «🎵 ПРИПЕВ (Рваные ноты)» с обратным отсчётом ИД и вспышкой «⏳ -25%!» при пробитии.
## 2. Индивидуальные визуальные оверлеи на карточках всех 5 членов Банды Джеффа (_JeffGangCardOverlay):
##    - Неоновая алая рамка с кружками ударов (○/●) и предупреждением об угрозе в состоянии «🔥 ВОЗБУЖДЕНИЕ».
##    - Розово-золотое сияние с парящими искрами и зелёно-золотым превью подарка для команды в состоянии «💝 ЛАСКИ».
##    - Яркая локальная вспышка и всплывающий бейдж при каждом переключении состояния карточки!
## 3. Сценические прожекторы, золотая пыльца и ударная волна с разлетающимися нотами при «Рваных нотах».

var _time: float = 0.0
var _phase: int = 1
var _excite_count: int = 5
var _caress_count: int = 0

var _shared_hp_cur: float = 780000.0
var _shared_hp_max: float = 780000.0
var _shared_hp_ghost: float = 780000.0
var _last_recorded_hp: float = -1.0

var _flash_alpha: float = 0.0
var _flash_color: Color = Color(1.0, 0.35, 0.20, 1.0)

# Полноэкранные волны и ноты для «Рваных нот»
var _shockwave_progress: float = -1.0
var _flying_notes: Array[Dictionary] = []
var _stage_motes: Array[Dictionary] = []

# Панель HUD сцены
var _hud_panel: PanelContainer = null
var _hud_phase_lbl: Label = null
var _hud_hp_val_lbl: Label = null
var _hud_hp_bar_bg: Control = null
var _hud_hp_ghost_rect: ColorRect = null
var _hud_hp_fill_rect: ColorRect = null
var _hud_slots_hbox: HBoxContainer = null
var _hud_slot_pills: Array[PanelContainer] = []
var _hud_slot_labels: Array[Label] = []
var _hud_hint_lbl: Label = null

# Блок 2-й фазы «Припев»
var _chorus_box: VBoxContainer = null
var _chorus_val_lbl: Label = null
var _chorus_bar: ProgressBar = null
var _chorus_sub_lbl: Label = null
var _chorus_flash_timer: float = 0.0

# Оверлеи карточек (instance_id -> _JeffGangCardOverlay)
var _card_overlays: Dictionary = {}


func _ready() -> void:
	name = "JeffGreedBossVFX"
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	z_index = 28
	_init_stage_motes()
	_ensure_stage_hud()


func _init_stage_motes() -> void:
	_stage_motes.clear()
	for _i in range(26):
		_stage_motes.append({
			"x": randf_range(0.03, 0.97),
			"y": randf_range(0.04, 0.92),
			"vy": randf_range(0.012, 0.032),
			"phase": randf_range(0.0, TAU),
			"size": randf_range(1.6, 3.6),
			"pink": randf() < 0.45,
		})


func _ensure_stage_hud() -> void:
	if _hud_panel != null and is_instance_valid(_hud_panel):
		return

	var panel := PanelContainer.new()
	panel.name = "JeffGreedStageHUD"
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	panel.offset_left = -418
	panel.offset_right = -16
	panel.offset_top = 104
	panel.offset_bottom = 258
	panel.z_index = 8

	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.07, 0.03, 0.09, 0.93)
	sb.border_color = Color(1.0, 0.78, 0.28, 0.95)
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(12)
	sb.content_margin_left = 12
	sb.content_margin_right = 12
	sb.content_margin_top = 8
	sb.content_margin_bottom = 8
	panel.add_theme_stylebox_override("panel", sb)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 5)
	panel.add_child(vbox)

	# Строка 1: Заголовок + Фаза
	var top_hbox := HBoxContainer.new()
	vbox.add_child(top_hbox)

	var title_lbl := Label.new()
	title_lbl.text = "🎭 БАНДА ДЖЕФФА • ОБЩАЯ ШКАЛА HP"
	title_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title_lbl.add_theme_font_size_override("font_size", 13)
	title_lbl.add_theme_color_override("font_color", Color(1.0, 0.86, 0.38))
	top_hbox.add_child(title_lbl)

	_hud_phase_lbl = Label.new()
	_hud_phase_lbl.text = "◆◇ ФАЗА 1/2"
	_hud_phase_lbl.add_theme_font_size_override("font_size", 12)
	_hud_phase_lbl.add_theme_color_override("font_color", Color(1.0, 0.65, 0.78))
	top_hbox.add_child(_hud_phase_lbl)

	# Строка 2: Полоса общего HP с шлейфом урона и цифрами поверх
	var bar_holder := Control.new()
	bar_holder.custom_minimum_size = Vector2(376, 20)
	bar_holder.clip_contents = true
	bar_holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vbox.add_child(bar_holder)
	_hud_hp_bar_bg = bar_holder

	var bg_rect := ColorRect.new()
	bg_rect.color = Color(0.16, 0.05, 0.09, 0.96)
	bg_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bar_holder.add_child(bg_rect)

	_hud_hp_ghost_rect = ColorRect.new()
	_hud_hp_ghost_rect.color = Color(1.0, 0.88, 0.52, 0.80)
	_hud_hp_ghost_rect.position = Vector2.ZERO
	_hud_hp_ghost_rect.size = Vector2(376, 20)
	_hud_hp_ghost_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bar_holder.add_child(_hud_hp_ghost_rect)

	_hud_hp_fill_rect = ColorRect.new()
	_hud_hp_fill_rect.color = Color(0.94, 0.24, 0.34, 1.0)
	_hud_hp_fill_rect.position = Vector2.ZERO
	_hud_hp_fill_rect.size = Vector2(376, 20)
	_hud_hp_fill_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bar_holder.add_child(_hud_hp_fill_rect)

	_hud_hp_val_lbl = Label.new()
	_hud_hp_val_lbl.text = "100%  •  Урон любому бьёт всех пятерых"
	_hud_hp_val_lbl.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_hud_hp_val_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_hud_hp_val_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_hud_hp_val_lbl.add_theme_font_size_override("font_size", 11)
	_hud_hp_val_lbl.add_theme_color_override("font_color", Color(1.0, 0.98, 0.94))
	_hud_hp_val_lbl.add_theme_color_override("font_outline_color", Color(0.05, 0.01, 0.04, 0.95))
	_hud_hp_val_lbl.add_theme_constant_override("outline_size", 3)
	bar_holder.add_child(_hud_hp_val_lbl)

	# Строка 3: 5 слотов участников Банды Джеффа
	_hud_slots_hbox = HBoxContainer.new()
	_hud_slots_hbox.add_theme_constant_override("separation", 4)
	vbox.add_child(_hud_slots_hbox)

	_hud_slot_pills.clear()
	_hud_slot_labels.clear()
	for i in range(5):
		var pill := PanelContainer.new()
		pill.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		pill.custom_minimum_size = Vector2(70, 24)
		pill.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var psb := StyleBoxFlat.new()
		psb.bg_color = Color(0.32, 0.07, 0.10, 0.92)
		psb.border_color = Color(1.0, 0.34, 0.24, 0.95)
		psb.set_border_width_all(1)
		psb.set_corner_radius_all(6)
		psb.content_margin_left = 3
		psb.content_margin_right = 3
		psb.content_margin_top = 2
		psb.content_margin_bottom = 2
		pill.add_theme_stylebox_override("panel", psb)

		var plbl := Label.new()
		plbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		plbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		plbl.add_theme_font_size_override("font_size", 10)
		plbl.text = "🔥"
		pill.add_child(plbl)

		_hud_slots_hbox.add_child(pill)
		_hud_slot_pills.append(pill)
		_hud_slot_labels.append(plbl)

	# Строка 4: Понятная подсказка тактики
	_hud_hint_lbl = Label.new()
	_hud_hint_lbl.text = "💡 Атакуйте 🔥Возбуждение → в 💝Ласках враги дают вам +ОН, +ЭН, +СА и +50% хода!"
	_hud_hint_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_hud_hint_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_hud_hint_lbl.add_theme_font_size_override("font_size", 10)
	_hud_hint_lbl.add_theme_color_override("font_color", Color(0.92, 0.86, 0.96))
	vbox.add_child(_hud_hint_lbl)

	# Строка 5 (только Фаза 2): Таймер «🎵 Припев: Рваные ноты»
	_chorus_box = VBoxContainer.new()
	_chorus_box.add_theme_constant_override("separation", 3)
	_chorus_box.visible = false
	vbox.add_child(_chorus_box)

	var sep := HSeparator.new()
	_chorus_box.add_child(sep)

	var ch_top := HBoxContainer.new()
	_chorus_box.add_child(ch_top)

	var ch_title := Label.new()
	ch_title.text = "🎵 ПРИПЕВ • «РВАНЫЕ НОТЫ»"
	ch_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ch_title.add_theme_font_size_override("font_size", 12)
	ch_title.add_theme_color_override("font_color", Color(1.0, 0.48, 0.66))
	ch_top.add_child(ch_title)

	_chorus_val_lbl = Label.new()
	_chorus_val_lbl.text = "Через 125 ИД"
	_chorus_val_lbl.add_theme_font_size_override("font_size", 12)
	_chorus_val_lbl.add_theme_color_override("font_color", Color(1.0, 0.92, 0.65))
	ch_top.add_child(_chorus_val_lbl)

	_chorus_bar = ProgressBar.new()
	_chorus_bar.min_value = 0.0
	_chorus_bar.max_value = 100.0
	_chorus_bar.value = 0.0
	_chorus_bar.show_percentage = false
	_chorus_bar.custom_minimum_size = Vector2(376, 10)
	var ch_bg := StyleBoxFlat.new()
	ch_bg.bg_color = Color(0.14, 0.05, 0.16, 0.95)
	ch_bg.set_corner_radius_all(5)
	_chorus_bar.add_theme_stylebox_override("background", ch_bg)
	var ch_fill := StyleBoxFlat.new()
	ch_fill.bg_color = Color(0.98, 0.28, 0.52, 1.0)
	ch_fill.set_corner_radius_all(5)
	_chorus_bar.add_theme_stylebox_override("fill", ch_fill)
	_chorus_box.add_child(_chorus_bar)

	_chorus_sub_lbl = Label.new()
	_chorus_sub_lbl.text = "⚡ Снимает пробитие и бьёт всех! Пробитие любого врага: задержка Припева -25%"
	_chorus_sub_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_chorus_sub_lbl.add_theme_font_size_override("font_size", 10)
	_chorus_sub_lbl.add_theme_color_override("font_color", Color(0.65, 0.94, 1.0))
	_chorus_box.add_child(_chorus_sub_lbl)

	add_child(panel)
	_hud_panel = panel


func sync_from_battle(bm: Node, unit_panels: Dictionary = {}) -> void:
	if bm == null or not ("enemies" in bm):
		visible = false
		return

	var jeff_boss: CombatUnit = null
	var gang_units: Array[CombatUnit] = []
	for e in bm.enemies:
		if e == null:
			continue
		if e.id == "jeff_greed_boss":
			jeff_boss = e
		if bool(e.get_meta("jeff_shared_hp_member", false)):
			gang_units.append(e)

	if jeff_boss == null:
		visible = false
		if _hud_panel != null and is_instance_valid(_hud_panel):
			_hud_panel.visible = false
		return

	visible = true
	_ensure_stage_hud()
	_hud_panel.visible = true

	_phase = int(jeff_boss.get_meta("phase", 1))
	_shared_hp_max = maxf(1.0, jeff_boss.stats.max_hp)
	_shared_hp_cur = clampf(jeff_boss.stats.hp, 0.0, _shared_hp_max)
	if _last_recorded_hp < 0.0 or _shared_hp_cur > _last_recorded_hp + 100.0:
		_shared_hp_ghost = _shared_hp_cur
	elif _last_recorded_hp - _shared_hp_cur >= 500.0:
		_spawn_shared_hp_delta(_shared_hp_cur - _last_recorded_hp)
	_last_recorded_hp = _shared_hp_cur

	if bm.has_meta("jeff_vfx_banner"):
		var b_txt := String(bm.get_meta("jeff_vfx_banner", ""))
		bm.remove_meta("jeff_vfx_banner")
		if not b_txt.is_empty():
			show_stage_banner(b_txt, Color(1.0, 0.84, 0.42))

	if bm.has_meta("jeff_vfx_chorus_delayed"):
		bm.remove_meta("jeff_vfx_chorus_delayed")
		_trigger_chorus_delay_popup()

	# Обновляем заголовок фазы и шкалу HP
	_hud_phase_lbl.text = ("◆◆ ФАЗА 2/2" if _phase >= 2 else "◆◇ ФАЗА 1/2")
	var pct: float = (_shared_hp_cur / _shared_hp_max) * 100.0
	_hud_hp_val_lbl.text = "%s / %s  (%.0f%%)" % [
		_format_num(int(round(_shared_hp_cur))),
		_format_num(int(round(_shared_hp_max))),
		pct,
	]

	# Обновляем 5 пилюль участников
	var exc := 0
	var car := 0
	for i in range(_hud_slot_pills.size()):
		var pill := _hud_slot_pills[i]
		var lbl := _hud_slot_labels[i]
		if i >= gang_units.size():
			pill.visible = false
			continue
		pill.visible = true
		var u := gang_units[i]
		var in_car: bool = (String(u.get_meta("jeff_state", "excitement")) == "caress")
		if u.is_alive():
			if in_car:
				car += 1
			else:
				exc += 1
		var short_role := _short_slot_name(u)
		var psb := pill.get_theme_stylebox("panel") as StyleBoxFlat
		if in_car:
			psb.bg_color = Color(0.28, 0.14, 0.24, 0.96)
			psb.border_color = Color(1.0, 0.78, 0.42, 1.0)
			lbl.text = "💝 %s" % short_role
			lbl.add_theme_color_override("font_color", Color(0.62, 1.0, 0.80))
		else:
			var req_h: int = maxi(1, int(u.get_meta("jeff_hits_to_flip", 1))) + (1 if int(u.get_meta("jeff_backstage_fun_turns", 0)) > 0 else 0)
			var cur_h: int = int(u.get_meta("jeff_cur_hits", 0))
			psb.bg_color = Color(0.36, 0.06, 0.10, 0.95)
			psb.border_color = Color(1.0, 0.32, 0.24, 0.98)
			lbl.text = ("🔥%s %d/%d" % [short_role, cur_h, req_h]) if req_h > 1 else ("🔥 %s" % short_role)
			lbl.add_theme_color_override("font_color", Color(1.0, 0.80, 0.76))

	_excite_count = exc
	_caress_count = car

	if car == 5:
		_hud_hint_lbl.text = "✨ ВСЯ БАНДА В «ЛАСКАХ»! На их ходах ваш отряд получит максимум бонусов!"
		_hud_hint_lbl.add_theme_color_override("font_color", Color(0.58, 1.0, 0.78))
	elif car > 0:
		_hud_hint_lbl.text = "💝 В Ласках: %d (дадут бонусы!) • 🔥 В Возбуждении: %d (атакуйте их для перевода в Ласки)" % [car, exc]
		_hud_hint_lbl.add_theme_color_override("font_color", Color(1.0, 0.90, 0.72))
	else:
		_hud_hint_lbl.text = "🔥 Все 5 в Возбуждении! Атакуйте их → в 💝Ласках они дадут +ОН, +ЭН, +СА и +50% хода!"
		_hud_hint_lbl.add_theme_color_override("font_color", Color(1.0, 0.76, 0.74))

	# Блок 2-й фазы «Припев»
	var chorus_u: CombatUnit = bm.get("jeff_chorus_unit") if "jeff_chorus_unit" in bm else null
	if _phase >= 2 and chorus_u != null:
		_chorus_box.visible = true
		_hud_panel.offset_bottom = 324
		var base_av: float = maxf(1.0, chorus_u.base_action_value if chorus_u.base_action_value > 0.0 else (10000.0 / 80.0))
		var cur_av: float = maxf(0.0, chorus_u.action_value)
		var fill_pct: float = clampf((1.0 - (cur_av / maxf(base_av, cur_av))) * 100.0, 4.0, 100.0)
		_chorus_bar.value = fill_pct
		_chorus_val_lbl.text = "До удара: %d ИД" % int(round(cur_av))
	else:
		_chorus_box.visible = false
		_hud_panel.offset_bottom = 248

	# Синхронизируем индивидуальные визуальные рамки/бейджи на всех 5 карточках врагов!
	if not unit_panels.is_empty():
		_sync_gang_card_overlays(gang_units, unit_panels)

	queue_redraw()


func _sync_gang_card_overlays(gang_units: Array[CombatUnit], unit_panels: Dictionary) -> void:
	for u in gang_units:
		if u == null:
			continue
		var card: Control = unit_panels.get(u, null) as Control
		if card == null or not is_instance_valid(card):
			continue
		var ov := card.get_node_or_null("JeffGangCardOverlay") as _JeffGangCardOverlay
		if ov == null:
			ov = _JeffGangCardOverlay.new()
			ov.name = "JeffGangCardOverlay"
			card.add_child(ov)
		ov.sync_unit(u)


func _short_slot_name(u: CombatUnit) -> String:
	match u.id:
		"jeff_greed_boss":
			return "Джефф"
		"jeff_gang_beauty":
			return "Крас."
		"jeff_gang_bruiser":
			return "Гром."
		"jeff_gang_soloist":
			return "Сол."
	return "Банда"


func _format_num(n: int) -> String:
	var s := str(maxi(0, n))
	var out := ""
	var cnt := 0
	for i in range(s.length() - 1, -1, -1):
		if cnt > 0 and cnt % 3 == 0:
			out = " " + out
		out = s[i] + out
		cnt += 1
	return out


func _spawn_shared_hp_delta(delta_hp: float) -> void:
	if _hud_panel == null or not is_instance_valid(_hud_panel):
		return
	var pop := Label.new()
	pop.text = "-%s" % _format_num(int(round(absf(delta_hp))))
	pop.add_theme_font_size_override("font_size", 14)
	pop.add_theme_color_override("font_color", Color(1.0, 0.42, 0.42))
	pop.add_theme_color_override("font_outline_color", Color(0.05, 0.01, 0.03, 0.95))
	pop.add_theme_constant_override("outline_size", 3)
	pop.position = Vector2(270.0, 26.0)
	pop.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hud_panel.add_child(pop)
	var tw := create_tween()
	tw.set_parallel(true)
	tw.tween_property(pop, "position:y", 4.0, 0.75)
	tw.tween_property(pop, "modulate:a", 0.0, 0.75)
	tw.chain().tween_callback(func():
		if is_instance_valid(pop):
			pop.queue_free()
	)


func _trigger_chorus_delay_popup() -> void:
	_chorus_flash_timer = 0.85
	if _hud_panel == null or not is_instance_valid(_hud_panel):
		return
	var pop := Label.new()
	pop.text = "⏳ ПРИПЕВ ЗАДЕРЖАН -25%!"
	pop.add_theme_font_size_override("font_size", 14)
	pop.add_theme_color_override("font_color", Color(0.42, 0.98, 1.0))
	pop.add_theme_color_override("font_outline_color", Color(0.02, 0.05, 0.10, 0.96))
	pop.add_theme_constant_override("outline_size", 4)
	pop.position = Vector2(96.0, _hud_panel.size.y - 36.0)
	pop.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hud_panel.add_child(pop)
	var tw := create_tween()
	tw.set_parallel(true)
	tw.tween_property(pop, "position:y", pop.position.y - 24.0, 1.0)
	tw.tween_property(pop, "modulate:a", 0.0, 1.0)
	tw.chain().tween_callback(func():
		if is_instance_valid(pop):
			pop.queue_free()
	)


func show_stage_banner(text: String, accent: Color = Color(1.0, 0.84, 0.36)) -> void:
	var old := get_node_or_null("JeffStageEventBanner")
	if old != null and is_instance_valid(old):
		old.queue_free()

	var banner := PanelContainer.new()
	banner.name = "JeffStageEventBanner"
	banner.mouse_filter = Control.MOUSE_FILTER_IGNORE
	banner.set_anchors_preset(Control.PRESET_CENTER_TOP)
	banner.offset_top = 56
	banner.offset_left = -380
	banner.offset_right = 380
	banner.offset_bottom = 100
	banner.z_index = 25

	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.08, 0.02, 0.10, 0.95)
	sb.border_color = accent
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(10)
	sb.content_margin_left = 18
	sb.content_margin_right = 18
	sb.content_margin_top = 6
	sb.content_margin_bottom = 6
	banner.add_theme_stylebox_override("panel", sb)

	var lbl := Label.new()
	lbl.text = text
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	lbl.add_theme_font_size_override("font_size", 15)
	lbl.add_theme_color_override("font_color", accent)
	banner.add_child(lbl)
	add_child(banner)

	banner.modulate.a = 0.0
	var tw := create_tween()
	tw.tween_property(banner, "modulate:a", 1.0, 0.15)
	tw.tween_interval(2.3)
	tw.tween_property(banner, "modulate:a", 0.0, 0.45)
	tw.tween_callback(func():
		if is_instance_valid(banner):
			banner.queue_free()
	)


func trigger_phase_2_spotlight() -> void:
	_phase = 2
	_flash_color = Color(1.0, 0.78, 0.24, 1.0)
	_flash_alpha = 0.46
	_shockwave_progress = 0.0
	show_stage_banner("🎭 ФАЗА II: ВЫПУСКНОЙ УЖИН • НА ШКАЛЕ ПОЯВИЛСЯ «🎵 ПРИПЕВ» (ПРОБИВАЙТЕ ВРАГОВ ДЛЯ ЗАДЕРЖКИ)!", Color(1.0, 0.86, 0.38))
	queue_redraw()


func trigger_ragged_notes_flash() -> void:
	_flash_color = Color(0.98, 0.20, 0.46, 1.0)
	_flash_alpha = 0.54
	_shockwave_progress = 0.0
	_flying_notes.clear()
	var glyphs := ["♪", "♫", "♬", "♩"]
	for i in range(18):
		var ang: float = (TAU / 18.0) * float(i) + randf_range(-0.12, 0.12)
		_flying_notes.append({
			"angle": ang,
			"dist": 28.0,
			"speed": randf_range(340.0, 580.0),
			"glyph": glyphs[i % glyphs.size()],
			"life": 1.0,
			"gold": (i % 2 == 0),
		})
	show_stage_banner("🎵💥 ПРИПЕВ: «РВАНЫЕ НОТЫ»! СНЯТЫ ПРОБИТИЕ И КОНТРОЛЬ, ВСЯ БАНДА В ВОЗБУЖДЕНИИ!", Color(1.0, 0.42, 0.62))
	queue_redraw()


func _process(delta: float) -> void:
	if not visible:
		return
	var dt: float = delta / maxf(0.1, Engine.time_scale)
	_time += dt

	if _flash_alpha > 0.0:
		_flash_alpha = maxf(0.0, _flash_alpha - dt * 0.85)
	if _chorus_flash_timer > 0.0:
		_chorus_flash_timer = maxf(0.0, _chorus_flash_timer - dt)

	if _shared_hp_ghost > _shared_hp_cur:
		_shared_hp_ghost = move_toward(_shared_hp_ghost, _shared_hp_cur, _shared_hp_max * 0.42 * dt)
	else:
		_shared_hp_ghost = _shared_hp_cur

	if _hud_hp_bar_bg != null and is_instance_valid(_hud_hp_bar_bg):
		var bw: float = _hud_hp_bar_bg.size.x if _hud_hp_bar_bg.size.x > 10.0 else 376.0
		var bh: float = _hud_hp_bar_bg.size.y if _hud_hp_bar_bg.size.y > 4.0 else 20.0
		var cur_ratio: float = clampf(_shared_hp_cur / maxf(1.0, _shared_hp_max), 0.0, 1.0)
		var gh_ratio: float = clampf(_shared_hp_ghost / maxf(1.0, _shared_hp_max), 0.0, 1.0)
		_hud_hp_fill_rect.size = Vector2(bw * cur_ratio, bh)
		_hud_hp_ghost_rect.size = Vector2(bw * gh_ratio, bh)
		_hud_hp_fill_rect.color = Color(0.95, 0.24, 0.36, 1.0) if _phase == 1 else Color(0.98, 0.34, 0.20, 1.0)

	if _chorus_bar != null and is_instance_valid(_chorus_bar) and _chorus_box.visible:
		var ch_fill := _chorus_bar.get_theme_stylebox("fill") as StyleBoxFlat
		if ch_fill != null:
			if _chorus_flash_timer > 0.0:
				ch_fill.bg_color = Color(0.35, 0.96, 1.0, 1.0)
			else:
				var p_glow: float = 0.5 + 0.5 * sin(_time * 4.0)
				ch_fill.bg_color = Color(0.95, 0.24 + 0.16 * p_glow, 0.54, 1.0)

	if _shockwave_progress >= 0.0:
		_shockwave_progress += dt * 1.15
		if _shockwave_progress >= 1.0:
			_shockwave_progress = -1.0

	for i in range(_flying_notes.size() - 1, -1, -1):
		var nd: Dictionary = _flying_notes[i]
		nd["dist"] = float(nd["dist"]) + float(nd["speed"]) * dt
		nd["life"] = float(nd["life"]) - dt * 0.85
		if float(nd["life"]) <= 0.0:
			_flying_notes.remove_at(i)
		else:
			_flying_notes[i] = nd

	for i in range(_stage_motes.size()):
		var m: Dictionary = _stage_motes[i]
		var ny: float = float(m["y"]) - float(m["vy"]) * dt
		if ny < 0.02:
			ny = 0.96
		m["y"] = ny
		_stage_motes[i] = m

	queue_redraw()


func _draw() -> void:
	if not visible:
		return
	var sz: Vector2 = get_viewport_rect().size
	if sz.x <= 10.0:
		sz = Vector2(1600.0, 900.0)

	var total_u: int = maxi(1, _excite_count + _caress_count)
	var caress_ratio: float = float(_caress_count) / float(total_u)
	var pulse: float = 0.5 + 0.5 * sin(_time * (2.6 if _phase >= 2 else 1.8))

	var col_excite := Color(0.96, 0.24, 0.18, 0.14 + 0.05 * pulse)
	var col_caress := Color(1.0, 0.72, 0.86, 0.15 + 0.05 * pulse)
	var rim_col: Color = col_excite.lerp(col_caress, caress_ratio)
	var gold_col := Color(1.0, 0.82, 0.28, (0.32 if _phase >= 2 else 0.22) + 0.06 * pulse)

	# Бархатно-золотая сценическая рамка по краям арены
	var border_w: float = 6.0 if _phase >= 2 else 4.0
	draw_rect(Rect2(0.0, 0.0, sz.x, border_w), gold_col)
	draw_rect(Rect2(0.0, sz.y - border_w, sz.x, border_w), gold_col)
	draw_rect(Rect2(0.0, 0.0, border_w, sz.y), rim_col)
	draw_rect(Rect2(sz.x - border_w, 0.0, border_w, sz.y), rim_col)

	# Покачивающиеся лучи театральных прожекторов сверху
	var sway: float = sin(_time * 0.9) * 55.0
	var spot_l := PackedVector2Array([
		Vector2(80.0, 0.0),
		Vector2(310.0 + sway, 0.0),
		Vector2(520.0 + sway * 1.4, 340.0),
		Vector2(210.0 + sway * 0.6, 340.0),
	])
	var spot_r := PackedVector2Array([
		Vector2(sz.x - 80.0, 0.0),
		Vector2(sz.x - 310.0 - sway, 0.0),
		Vector2(sz.x - 520.0 - sway * 1.4, 340.0),
		Vector2(sz.x - 210.0 - sway * 0.6, 340.0),
	])
	var beam_col := Color(1.0, 0.84, 0.38, 0.045 + 0.025 * pulse).lerp(Color(1.0, 0.68, 0.86, 0.06), caress_ratio)
	draw_colored_polygon(spot_l, beam_col)
	draw_colored_polygon(spot_r, beam_col)

	# Мягкие золотые и розовые искры софитов по периметру
	for m in _stage_motes:
		var mx: float = float(m["x"]) * sz.x + sin(_time * 1.4 + float(m["phase"])) * 10.0
		var my: float = float(m["y"]) * sz.y
		var ma: float = 0.22 + 0.22 * sin(_time * 2.5 + float(m["phase"]))
		var mc := Color(1.0, 0.72, 0.90, ma) if bool(m["pink"]) else Color(1.0, 0.86, 0.35, ma)
		draw_circle(Vector2(mx, my), float(m["size"]), mc)

	# Звуковые кольца ударной волны при Фазе 2 и «Рваных нотах»
	var center := sz * 0.5
	if _shockwave_progress >= 0.0:
		var r1: float = _shockwave_progress * sz.x * 0.62
		var a1: float = (1.0 - _shockwave_progress) * 0.75
		draw_arc(center, r1, 0.0, TAU, 72, Color(1.0, 0.36, 0.56, a1), 5.0)
		draw_arc(center, r1 * 0.76, 0.0, TAU, 72, Color(1.0, 0.84, 0.34, a1 * 0.85), 3.0)

	# Разлетающиеся музыкальные ноты при «Рваных нотах»
	var font: Font = ThemeDB.fallback_font
	if font != null and not _flying_notes.is_empty():
		for nd in _flying_notes:
			var ang := float(nd["angle"])
			var dst := float(nd["dist"])
			var lf := clampf(float(nd["life"]), 0.0, 1.0)
			var np := center + Vector2(cos(ang), sin(ang)) * dst
			var ncol := Color(1.0, 0.86, 0.34, lf) if bool(nd["gold"]) else Color(1.0, 0.34, 0.58, lf)
			draw_string(font, np, String(nd["glyph"]), HORIZONTAL_ALIGNMENT_CENTER, -1, 28, ncol)

	if _flash_alpha > 0.005:
		draw_rect(Rect2(Vector2.ZERO, sz), Color(_flash_color.r, _flash_color.g, _flash_color.b, _flash_alpha))


# ==============================================================================
# ИНДИВИДУАЛЬНЫЙ ОВЕРЛЕЙ НА КАЖДОЙ ИЗ 5 КАРТОЧЕК БАНДЫ ДЖЕФФА
# ==============================================================================
class _JeffGangCardOverlay extends Control:
	var _unit_id: String = ""
	var _in_caress: bool = false
	var _cur_hits: int = 0
	var _req_hits: int = 1
	var _backstage_fun: int = 0
	var _last_state: String = ""
	var _flip_burst: float = 0.0
	var _t: float = 0.0

	var _top_badge: PanelContainer = null
	var _top_lbl: Label = null
	var _bot_badge: PanelContainer = null
	var _bot_lbl: Label = null

	func _ready() -> void:
		set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		z_index = 9
		_build_badges()

	func _build_badges() -> void:
		_top_badge = PanelContainer.new()
		_top_badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_top_badge.set_anchors_preset(Control.PRESET_TOP_WIDE)
		_top_badge.offset_left = 4
		_top_badge.offset_right = -4
		_top_badge.offset_top = 3
		_top_badge.offset_bottom = 23
		var tsb := StyleBoxFlat.new()
		tsb.bg_color = Color(0.38, 0.05, 0.09, 0.92)
		tsb.border_color = Color(1.0, 0.36, 0.24, 0.98)
		tsb.set_border_width_all(1)
		tsb.set_corner_radius_all(6)
		tsb.content_margin_left = 4
		tsb.content_margin_right = 4
		tsb.content_margin_top = 1
		tsb.content_margin_bottom = 1
		_top_badge.add_theme_stylebox_override("panel", tsb)

		_top_lbl = Label.new()
		_top_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_top_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		_top_lbl.add_theme_font_size_override("font_size", 10)
		_top_badge.add_child(_top_lbl)
		add_child(_top_badge)

		_bot_badge = PanelContainer.new()
		_bot_badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_bot_badge.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
		_bot_badge.offset_left = 4
		_bot_badge.offset_right = -4
		_bot_badge.offset_top = -23
		_bot_badge.offset_bottom = -3
		var bsb := StyleBoxFlat.new()
		bsb.bg_color = Color(0.12, 0.03, 0.07, 0.90)
		bsb.border_color = Color(1.0, 0.42, 0.30, 0.85)
		bsb.set_border_width_all(1)
		bsb.set_corner_radius_all(6)
		bsb.content_margin_left = 4
		bsb.content_margin_right = 4
		bsb.content_margin_top = 1
		bsb.content_margin_bottom = 1
		_bot_badge.add_theme_stylebox_override("panel", bsb)

		_bot_lbl = Label.new()
		_bot_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_bot_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		_bot_lbl.clip_text = true
		_bot_lbl.add_theme_font_size_override("font_size", 10)
		_bot_badge.add_child(_bot_lbl)
		add_child(_bot_badge)

	func sync_unit(u: CombatUnit) -> void:
		if u == null or not u.is_alive():
			visible = false
			return
		visible = true
		if _top_badge == null:
			_build_badges()

		_unit_id = u.id
		var cur_state := String(u.get_meta("jeff_state", "excitement"))
		_in_caress = (cur_state == "caress")
		_backstage_fun = int(u.get_meta("jeff_backstage_fun_turns", 0))
		_req_hits = maxi(1, int(u.get_meta("jeff_hits_to_flip", 1))) + (1 if _backstage_fun > 0 else 0)
		_cur_hits = clampi(int(u.get_meta("jeff_cur_hits", 0)), 0, _req_hits)

		if not _last_state.is_empty() and _last_state != cur_state:
			_flip_burst = 1.0
			_spawn_card_popup("💝 В ЛАСКАХ!" if _in_caress else "🔥 ВОЗБУЖДЕНИЕ!", Color(0.55, 1.0, 0.78) if _in_caress else Color(1.0, 0.40, 0.32))
		_last_state = cur_state

		if u.has_meta("jeff_card_popup"):
			var ptxt := String(u.get_meta("jeff_card_popup", ""))
			u.remove_meta("jeff_card_popup")
			if not ptxt.is_empty():
				_spawn_card_popup(ptxt, Color(1.0, 0.88, 0.35))

		var tsb := _top_badge.get_theme_stylebox("panel") as StyleBoxFlat
		var bsb := _bot_badge.get_theme_stylebox("panel") as StyleBoxFlat

		if _in_caress:
			tsb.bg_color = Color(0.24, 0.12, 0.22, 0.94)
			tsb.border_color = Color(1.0, 0.80, 0.42, 1.0)
			_top_lbl.text = "💝 ЛАСКИ • ПОМОЩЬ ВАМ"
			_top_lbl.add_theme_color_override("font_color", Color(1.0, 0.92, 0.75))

			bsb.bg_color = Color(0.06, 0.24, 0.16, 0.94)
			bsb.border_color = Color(0.45, 0.98, 0.72, 0.95)
			_bot_lbl.text = _get_caress_gift_label(_unit_id)
			_bot_lbl.add_theme_color_override("font_color", Color(0.62, 1.0, 0.82))
		else:
			var pips := ""
			for i in range(_req_hits):
				pips += "●" if i < _cur_hits else "○"
			tsb.bg_color = Color(0.42, 0.06, 0.10, 0.94)
			tsb.border_color = Color(1.0, 0.34, 0.24, 1.0)
			_top_lbl.text = "🔥 ВОЗБУЖДЕНИЕ  [%s]" % pips
			_top_lbl.add_theme_color_override("font_color", Color(1.0, 0.88, 0.82))

			bsb.bg_color = Color(0.24, 0.04, 0.07, 0.92)
			bsb.border_color = Color(1.0, 0.38, 0.28, 0.88)
			_bot_lbl.text = _get_excitement_threat_label(_unit_id)
			_bot_lbl.add_theme_color_override("font_color", Color(1.0, 0.72, 0.68))

		queue_redraw()

	func _get_caress_gift_label(uid: String) -> String:
		match uid:
			"jeff_greed_boss":
				return "🎁 Ход: +20% СА / +ЭН отряду!"
			"jeff_gang_beauty":
				return "🎁 Ход: +50% ХОД отряду!"
			"jeff_gang_bruiser":
				return "🎁 Ход: +2 ОЧКА НАВЫКОВ!"
			"jeff_gang_soloist":
				return "🎁 Ход: +60 ЭНЕРГИИ!"
		return "🎁 Бонус вашему отряду!"

	func _get_excitement_threat_label(uid: String) -> String:
		match uid:
			"jeff_greed_boss":
				return "⚠ Огонь AoE + Горение (бей!)"
			"jeff_gang_beauty":
				return "⚠ Ускорит Банду +50% (бей!)"
			"jeff_gang_bruiser":
				return "⚠ Отнимет -2 ОН (бей 2х!)"
			"jeff_gang_soloist":
				return "⚠ AoE -40 ЭН (бей!)"
		return "⚠ Атакуйте для Ласок!"

	func _spawn_card_popup(txt: String, col: Color) -> void:
		var lbl := Label.new()
		lbl.text = txt
		lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		lbl.add_theme_font_size_override("font_size", 13)
		lbl.add_theme_color_override("font_color", col)
		lbl.add_theme_color_override("font_outline_color", Color(0.04, 0.01, 0.05, 0.98))
		lbl.add_theme_constant_override("outline_size", 4)
		lbl.position = Vector2(6.0, maxf(40.0, size.y * 0.45))
		lbl.custom_minimum_size = Vector2(maxf(150.0, size.x - 12.0), 22.0)
		lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(lbl)
		var tw := create_tween()
		tw.set_parallel(true)
		tw.tween_property(lbl, "position:y", lbl.position.y - 28.0, 0.9)
		tw.tween_property(lbl, "modulate:a", 0.0, 0.9)
		tw.chain().tween_callback(func():
			if is_instance_valid(lbl):
				lbl.queue_free()
		)

	func _process(delta: float) -> void:
		if not visible:
			return
		var dt: float = delta / maxf(0.1, Engine.time_scale)
		_t += dt
		if _flip_burst > 0.0:
			_flip_burst = maxf(0.0, _flip_burst - dt * 1.7)
		queue_redraw()

	func _draw() -> void:
		if not visible or size.x < 10.0 or size.y < 10.0:
			return
		var pulse: float = 0.5 + 0.5 * sin(_t * 3.2)
		if _in_caress:
			var gold_pink := Color(1.0, 0.74, 0.88, 0.55 + 0.25 * pulse)
			var inner_mint := Color(0.52, 1.0, 0.80, 0.24 + 0.12 * pulse)
			draw_rect(Rect2(1.0, 1.0, size.x - 2.0, size.y - 2.0), gold_pink, false, 2.5)
			draw_rect(Rect2(4.0, 4.0, size.x - 8.0, size.y - 8.0), inner_mint, false, 1.0)
			# Мягкие парящие искры по бокам карточки Ласок
			for i in range(4):
				var py: float = fmod(size.y - fmod(_t * 28.0 + float(i) * 58.0, size.y - 44.0), size.y - 26.0) + 22.0
				var px: float = 10.0 if (i % 2 == 0) else (size.x - 10.0)
				draw_circle(Vector2(px, py), 2.3, Color(1.0, 0.88, 0.48, 0.65))
		else:
			var fiery := Color(1.0, 0.26 + 0.12 * pulse, 0.18, 0.62 + 0.26 * pulse)
			draw_rect(Rect2(1.0, 1.0, size.x - 2.0, size.y - 2.0), fiery, false, 2.5)
			if _backstage_fun > 0:
				draw_rect(Rect2(4.0, 4.0, size.x - 8.0, size.y - 8.0), Color(1.0, 0.82, 0.28, 0.55), false, 1.5)

		if _flip_burst > 0.01:
			var bcol := Color(0.60, 1.0, 0.82, _flip_burst * 0.35) if _in_caress else Color(1.0, 0.28, 0.22, _flip_burst * 0.35)
			draw_rect(Rect2(Vector2.ZERO, size), bcol)
