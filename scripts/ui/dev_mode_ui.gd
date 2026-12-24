class_name DevModeUI
extends RefCounted

## Модульные диалоги и генераторы для режима разработчика (промокод sara_admin):
## 1) Админ-скип уровней кампании (1..60) с полными наградами
## 2) Конструктор кастомных 5★ реликвий (выбор сета, мейн-стата, саб-статов, проков и кнопка «Рандом»)

static func get_sets_for_slot(slot: String) -> Array[String]:
	var result: Array[String] = []
	var is_planar: bool = slot in RelicSystem.PLANAR_SLOTS
	var dungeons: Array = RelicSystem.PLANAR_DUNGEONS if is_planar else RelicSystem.CAVERN_DUNGEONS
	for d in dungeons:
		if d is Dictionary:
			var sets_list: Array = d.get("sets", [])
			for s_id in sets_list:
				var sid_str := String(s_id)
				if not sid_str.is_empty() and not (sid_str in result):
					result.append(sid_str)
	return result

static func generate_random_substats_config(main_stat_id: String, total_procs: int = 5) -> Array[Dictionary]:
	var avail: Array[String] = RelicSystem.get_available_substats(main_stat_id, [])
	var chosen: Array[String] = []
	for _i in range(4):
		if avail.is_empty():
			break
		var picked: String = RelicSystem.pick_weighted_substat(avail)
		var idx: int = avail.find(picked)
		if idx >= 0:
			avail.remove_at(idx)
		chosen.append(picked)

	var procs: Array[int] = []
	for _i in range(chosen.size()):
		procs.append(0)

	var rem_procs: int = maxi(0, total_procs)
	if not procs.is_empty():
		for _p in range(rem_procs):
			var target_idx: int = randi() % procs.size()
			procs[target_idx] += 1

	var result: Array[Dictionary] = []
	for i in range(chosen.size()):
		result.append({
			"type": chosen[i],
			"procs": procs[i]
		})
	return result

static func build_custom_relic(set_id: String, slot: String, main_stat_id: String, substats_cfg: Array, rarity: int = 5, level: int = 15) -> Dictionary:
	rarity = clampi(rarity, 3, 5)
	var max_lvl: int = int(RelicSystem.MAX_LEVELS.get(rarity, 15))
	level = clampi(level, 0, max_lvl)
	var uid := "dev_relic_%d_%d" % [int(Time.get_unix_time_from_system() * 1000.0), randi() % 1000000]
	var main_val: float = RelicSystem.calculate_main_stat_value(main_stat_id, rarity, level)

	var used_types: Array[String] = [main_stat_id]
	var substats: Array[Dictionary] = []
	for item in substats_cfg:
		if substats.size() >= 4:
			break
		if not (item is Dictionary):
			continue
		var sub_id: String = String(item.get("type", ""))
		if sub_id.is_empty() or (sub_id in used_types):
			continue
		if not (sub_id in RelicSystem.ALL_SUBSTATS):
			continue
		used_types.append(sub_id)
		var extra_procs: int = clampi(int(item.get("procs", 0)), 0, 5)
		var total_rolls: int = 1 + extra_procs
		var step_val: float = RelicSystem.get_substat_step(sub_id, rarity)
		substats.append({
			"type": sub_id,
			"value": step_val * float(total_rolls),
			"rolls": total_rolls
		})

	return {
		"uid": uid,
		"set_id": set_id,
		"slot": slot,
		"rarity": rarity,
		"level": level,
		"exp": 0,
		"invested_exp": 0,
		"main_stat": {
			"type": main_stat_id,
			"value": main_val
		},
		"substats": substats,
		"equipped_to": ""
	}

# ==============================================================================
# МОДАЛЬНОЕ ОКНО: АДМИН-СКИП УРОВНЕЙ
# ==============================================================================

static func show_admin_skip_dialog(parent: Node, on_completed: Callable) -> void:
	if parent == null:
		return

	var canvas := CanvasLayer.new()
	canvas.layer = 140
	parent.add_child(canvas)

	var overlay := ColorRect.new()
	overlay.color = Color(0, 0, 0, 0.80)
	overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	canvas.add_child(overlay)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay.add_child(center)

	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(540, 340)
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.07, 0.09, 0.15, 0.98)
	sb.border_color = Color(1.0, 0.78, 0.25, 1.0)
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(14)
	sb.set_content_margin_all(22)
	panel.add_theme_stylebox_override("panel", sb)
	center.add_child(panel)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 14)
	panel.add_child(vbox)

	var title := Label.new()
	title.text = "⚡ АДМИН-СКИП УРОВНЕЙ"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 22)
	title.add_theme_color_override("font_color", Color(1.0, 0.88, 0.35))
	vbox.add_child(title)

	var desc := Label.new()
	desc.text = "Выберите целевой уровень (1–70). Все уровни от 1 до выбранного включительно будут автоматически пройдены на 3★ с начислением полных наград (монеты, Блеск Свечения, звёзды и персонажи)."
	desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	desc.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	desc.add_theme_font_size_override("font_size", 13)
	desc.add_theme_color_override("font_color", Color(0.80, 0.86, 0.96))
	vbox.add_child(desc)

	var picker_hbox := HBoxContainer.new()
	picker_hbox.alignment = BoxContainer.ALIGNMENT_CENTER
	picker_hbox.add_theme_constant_override("separation", 12)
	vbox.add_child(picker_hbox)

	var lbl_lvl := Label.new()
	lbl_lvl.text = "Пройти до уровня:"
	lbl_lvl.add_theme_font_size_override("font_size", 15)
	picker_hbox.add_child(lbl_lvl)

	var spin := SpinBox.new()
	spin.min_value = 1
	spin.max_value = 100
	spin.step = 1
	spin.value = float(clampi(TeamConfig.current_level_progress, 1, 100))
	spin.custom_minimum_size = Vector2(110, 38)
	picker_hbox.add_child(spin)

	# Быстрые пресеты уровней
	var preset_hbox := HBoxContainer.new()
	preset_hbox.alignment = BoxContainer.ALIGNMENT_CENTER
	preset_hbox.add_theme_constant_override("separation", 8)
	vbox.add_child(preset_hbox)

	for p_lvl in [5, 15, 30, 40, 50, 60, 70, 80, 90, 100]:
		var p_btn := Button.new()
		p_btn.text = str(p_lvl)
		p_btn.custom_minimum_size = Vector2(52, 32)
		p_btn.add_theme_font_size_override("font_size", 13)
		var captured_lvl: int = p_lvl
		p_btn.pressed.connect(func(): spin.value = float(captured_lvl))
		preset_hbox.add_child(p_btn)

	var preview_lbl := Label.new()
	preview_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	preview_lbl.add_theme_font_size_override("font_size", 13)
	preview_lbl.add_theme_color_override("font_color", Color(0.50, 0.92, 0.65))
	vbox.add_child(preview_lbl)

	var update_preview := func(val: float):
		var target_i: int = int(val)
		if target_i >= 100:
			preview_lbl.text = "✦ Будут пройдены все 100 уровней на 3★ и открыты все режимы!"
		else:
			preview_lbl.text = "✦ Будут пройдены уровни 1–%d на 3★ (откроется уровень %d)" % [target_i, target_i + 1]

	update_preview.call(spin.value)
	spin.value_changed.connect(update_preview)

	var btn_hbox := HBoxContainer.new()
	btn_hbox.alignment = BoxContainer.ALIGNMENT_CENTER
	btn_hbox.add_theme_constant_override("separation", 14)
	vbox.add_child(btn_hbox)

	var btn_apply := Button.new()
	btn_apply.text = "⚡ Пройти уровни"
	btn_apply.custom_minimum_size = Vector2(200, 44)
	btn_apply.add_theme_font_size_override("font_size", 15)
	var b_ok_sb := StyleBoxFlat.new()
	b_ok_sb.bg_color = Color(0.85, 0.65, 0.15, 1.0)
	b_ok_sb.border_color = Color(1.0, 0.90, 0.45, 1.0)
	b_ok_sb.set_border_width_all(2)
	b_ok_sb.set_corner_radius_all(8)
	btn_apply.add_theme_stylebox_override("normal", b_ok_sb)
	btn_apply.add_theme_color_override("font_color", Color(0.10, 0.10, 0.15))
	btn_apply.pressed.connect(func():
		var target_i: int = int(spin.value)
		var summary: Dictionary = LevelManager.admin_skip_to_level(target_i)
		canvas.queue_free()
		if on_completed.is_valid():
			on_completed.call(summary)
	)
	btn_hbox.add_child(btn_apply)

	var btn_cancel := Button.new()
	btn_cancel.text = "Отмена"
	btn_cancel.custom_minimum_size = Vector2(120, 44)
	btn_cancel.add_theme_font_size_override("font_size", 15)
	btn_cancel.pressed.connect(func(): canvas.queue_free())
	btn_hbox.add_child(btn_cancel)

# ==============================================================================
# МОДАЛЬНОЕ ОКНО: КОНСТРУКТОР РЕЛИКВИЙ (РЕЖИМ РАЗРАБОТЧИКА)
# ==============================================================================

static func show_create_relic_dialog(parent: Node, char_id: String, slot: String, on_created: Callable) -> void:
	if parent == null:
		return

	var canvas := CanvasLayer.new()
	canvas.layer = 145
	parent.add_child(canvas)

	var overlay := ColorRect.new()
	overlay.color = Color(0, 0, 0, 0.84)
	overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	canvas.add_child(overlay)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay.add_child(center)

	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(720, 560)
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.06, 0.08, 0.14, 0.98)
	sb.border_color = Color(1.0, 0.78, 0.25, 1.0)
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(14)
	sb.set_content_margin_all(22)
	panel.add_theme_stylebox_override("panel", sb)
	center.add_child(panel)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 12)
	panel.add_child(vbox)

	var title := Label.new()
	title.text = "🛠 СОЗДАТЬ РЕЛИКВИЮ (5★ Ур. 15) • %s %s" % [RelicSystem.get_slot_icon(slot), RelicSystem.get_slot_name(slot)]
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 20)
	title.add_theme_color_override("font_color", Color(1.0, 0.88, 0.35))
	vbox.add_child(title)

	# 1. Выбор сета
	var set_hbox := HBoxContainer.new()
	set_hbox.add_theme_constant_override("separation", 10)
	vbox.add_child(set_hbox)

	var set_lbl := Label.new()
	set_lbl.text = "Сет реликвии:"
	set_lbl.custom_minimum_size = Vector2(160, 0)
	set_lbl.add_theme_font_size_override("font_size", 14)
	set_hbox.add_child(set_lbl)

	var opt_set := OptionButton.new()
	opt_set.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	opt_set.custom_minimum_size = Vector2(0, 36)
	var valid_sets := get_sets_for_slot(slot)
	for i in range(valid_sets.size()):
		var s_id: String = valid_sets[i]
		opt_set.add_item(RelicSystem.get_set_name(s_id), i)
		opt_set.set_item_metadata(i, s_id)
	set_hbox.add_child(opt_set)

	var set_desc_lbl := Label.new()
	set_desc_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	set_desc_lbl.add_theme_font_size_override("font_size", 12)
	set_desc_lbl.add_theme_color_override("font_color", Color(0.70, 0.80, 0.95))
	vbox.add_child(set_desc_lbl)

	var update_set_desc := func():
		if opt_set.selected >= 0:
			var sid: String = String(opt_set.get_item_metadata(opt_set.selected))
			set_desc_lbl.text = RelicSystem.get_set_desc(sid)
	update_set_desc.call()
	opt_set.item_selected.connect(func(_idx: int): update_set_desc.call())

	# 2. Выбор основного стата
	var main_hbox := HBoxContainer.new()
	main_hbox.add_theme_constant_override("separation", 10)
	vbox.add_child(main_hbox)

	var main_lbl := Label.new()
	main_lbl.text = "Основной стат:"
	main_lbl.custom_minimum_size = Vector2(160, 0)
	main_lbl.add_theme_font_size_override("font_size", 14)
	main_hbox.add_child(main_lbl)

	var opt_main := OptionButton.new()
	opt_main.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	opt_main.custom_minimum_size = Vector2(0, 36)
	var allowed_mains: Array = RelicSystem.MAIN_STATS_BY_SLOT.get(slot, ["hp_pct"])
	for i in range(allowed_mains.size()):
		var m_id: String = String(allowed_mains[i])
		var m_val: float = RelicSystem.calculate_main_stat_value(m_id, 5, 15)
		opt_main.add_item("%s (%s)" % [RelicSystem.format_stat_name(m_id), RelicSystem.format_stat_value(m_id, m_val)], i)
		opt_main.set_item_metadata(i, m_id)
	main_hbox.add_child(opt_main)

	vbox.add_child(HSeparator.new())

	# 3. Заголовок саб-статов и счётчик проков
	var sub_header := HBoxContainer.new()
	vbox.add_child(sub_header)

	var sub_title := Label.new()
	sub_title.text = "Дополнительные характеристики и количество проков (доп. улучшений 0–5):"
	sub_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sub_title.add_theme_font_size_override("font_size", 14)
	sub_title.add_theme_color_override("font_color", Color(0.95, 0.85, 0.50))
	sub_header.add_child(sub_title)

	var total_procs_lbl := Label.new()
	total_procs_lbl.add_theme_font_size_override("font_size", 13)
	sub_header.add_child(total_procs_lbl)

	# 4 строки саб-статов
	var sub_opts: Array[OptionButton] = []
	var sub_spins: Array[SpinBox] = []
	var sub_val_lbls: Array[Label] = []

	var get_selected_main := func() -> String:
		if opt_main.selected >= 0:
			return String(opt_main.get_item_metadata(opt_main.selected))
		return String(allowed_mains[0])

	var refresh_sub_previews := func():
		var total_p: int = 0
		var seen: Dictionary = {}
		var has_dup: bool = false
		var main_id: String = get_selected_main.call()
		var has_main_collision: bool = false
		for i in range(4):
			var ob: OptionButton = sub_opts[i]
			var sp: SpinBox = sub_spins[i]
			var vl: Label = sub_val_lbls[i]
			var sid: String = String(ob.get_item_metadata(ob.selected)) if ob.selected >= 0 else ""
			var procs: int = int(sp.value)
			total_p += procs
			if sid == main_id:
				has_main_collision = true
			if seen.has(sid):
				has_dup = true
			seen[sid] = true
			var step_v: float = RelicSystem.get_substat_step(sid, 5)
			var total_v: float = step_v * float(1 + procs)
			vl.text = "+%s (%d ролл.)" % [RelicSystem.format_stat_value(sid, total_v), 1 + procs]

		if has_main_collision:
			total_procs_lbl.text = "⚠ Саб-стат совпадает с основным!"
			total_procs_lbl.add_theme_color_override("font_color", Color(1.0, 0.40, 0.40))
		elif has_dup:
			total_procs_lbl.text = "⚠ Есть повторяющиеся саб-статы!"
			total_procs_lbl.add_theme_color_override("font_color", Color(1.0, 0.55, 0.35))
		else:
			total_procs_lbl.text = "Всего проков: %d (стандарт 5★: 5)" % total_p
			total_procs_lbl.add_theme_color_override("font_color", Color(0.45, 0.95, 0.55) if total_p == 5 else Color(0.85, 0.88, 0.95))

	var repopulate_sub_options := func(keep_current: bool):
		var main_id: String = get_selected_main.call()
		var valid_subs: Array[String] = RelicSystem.get_available_substats(main_id, [])
		var chosen_so_far: Array[String] = []
		for i in range(4):
			var ob: OptionButton = sub_opts[i]
			var prev_id: String = String(ob.get_item_metadata(ob.selected)) if (keep_current and ob.selected >= 0) else ""
			ob.clear()
			for j in range(valid_subs.size()):
				var s_id: String = valid_subs[j]
				ob.add_item(RelicSystem.format_stat_name(s_id), j)
				ob.set_item_metadata(j, s_id)
			var target_idx: int = -1
			if not prev_id.is_empty() and prev_id != main_id and not (prev_id in chosen_so_far):
				target_idx = valid_subs.find(prev_id)
			if target_idx < 0:
				for j in range(valid_subs.size()):
					if not (valid_subs[j] in chosen_so_far):
						target_idx = j
						break
			if target_idx < 0:
				target_idx = 0
			ob.select(target_idx)
			chosen_so_far.append(valid_subs[target_idx])
		refresh_sub_previews.call()

	for i in range(4):
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 10)
		vbox.add_child(row)

		var idx_lbl := Label.new()
		idx_lbl.text = "Саб-стат %d:" % (i + 1)
		idx_lbl.custom_minimum_size = Vector2(95, 0)
		idx_lbl.add_theme_font_size_override("font_size", 14)
		row.add_child(idx_lbl)

		var ob := OptionButton.new()
		ob.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		ob.custom_minimum_size = Vector2(220, 34)
		row.add_child(ob)
		sub_opts.append(ob)

		var p_lbl := Label.new()
		p_lbl.text = "Проки:"
		p_lbl.add_theme_font_size_override("font_size", 13)
		row.add_child(p_lbl)

		var sp := SpinBox.new()
		sp.min_value = 0
		sp.max_value = 5
		sp.step = 1
		sp.value = 1 if i == 0 else (2 if i == 1 else (1 if i == 2 else 1))
		sp.custom_minimum_size = Vector2(78, 34)
		row.add_child(sp)
		sub_spins.append(sp)

		var val_lbl := Label.new()
		val_lbl.custom_minimum_size = Vector2(160, 0)
		val_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		val_lbl.add_theme_font_size_override("font_size", 13)
		val_lbl.add_theme_color_override("font_color", Color(0.65, 0.90, 1.0))
		row.add_child(val_lbl)
		sub_val_lbls.append(val_lbl)

		ob.item_selected.connect(func(_sel: int): refresh_sub_previews.call())
		sp.value_changed.connect(func(_v: float): refresh_sub_previews.call())

	repopulate_sub_options.call(false)
	opt_main.item_selected.connect(func(_sel: int): repopulate_sub_options.call(true))

	var err_lbl := Label.new()
	err_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	err_lbl.add_theme_font_size_override("font_size", 13)
	err_lbl.add_theme_color_override("font_color", Color(1.0, 0.40, 0.40))
	vbox.add_child(err_lbl)

	# Кнопки действий
	var btn_hbox := HBoxContainer.new()
	btn_hbox.alignment = BoxContainer.ALIGNMENT_CENTER
	btn_hbox.add_theme_constant_override("separation", 14)
	vbox.add_child(btn_hbox)

	var btn_random := Button.new()
	btn_random.text = "🎲 Рандом"
	btn_random.custom_minimum_size = Vector2(150, 44)
	btn_random.add_theme_font_size_override("font_size", 15)
	var br_sb := StyleBoxFlat.new()
	br_sb.bg_color = Color(0.16, 0.24, 0.40, 0.95)
	br_sb.border_color = Color(0.45, 0.80, 1.0, 0.9)
	br_sb.set_border_width_all(1)
	br_sb.set_corner_radius_all(8)
	btn_random.add_theme_stylebox_override("normal", br_sb)
	btn_random.pressed.connect(func():
		var main_id: String = get_selected_main.call()
		var rand_cfg := generate_random_substats_config(main_id, 5)
		for i in range(mini(4, rand_cfg.size())):
			var target_sub: String = String(rand_cfg[i]["type"])
			var ob: OptionButton = sub_opts[i]
			for j in range(ob.item_count):
				if String(ob.get_item_metadata(j)) == target_sub:
					ob.select(j)
					break
			sub_spins[i].value = float(int(rand_cfg[i]["procs"]))
		err_lbl.text = ""
		refresh_sub_previews.call()
	)
	btn_hbox.add_child(btn_random)

	var btn_create := Button.new()
	btn_create.text = "✨ Создать и надеть"
	btn_create.custom_minimum_size = Vector2(220, 44)
	btn_create.add_theme_font_size_override("font_size", 15)
	var bc_sb := StyleBoxFlat.new()
	bc_sb.bg_color = Color(0.85, 0.65, 0.15, 1.0)
	bc_sb.border_color = Color(1.0, 0.90, 0.45, 1.0)
	bc_sb.set_border_width_all(2)
	bc_sb.set_corner_radius_all(8)
	btn_create.add_theme_stylebox_override("normal", bc_sb)
	btn_create.add_theme_color_override("font_color", Color(0.10, 0.10, 0.15))
	btn_create.pressed.connect(func():
		var set_id: String = String(opt_set.get_item_metadata(opt_set.selected)) if opt_set.selected >= 0 else valid_sets[0]
		var main_id: String = get_selected_main.call()
		var subs_cfg: Array[Dictionary] = []
		var seen: Dictionary = {}
		for i in range(4):
			var sid: String = String(sub_opts[i].get_item_metadata(sub_opts[i].selected))
			if sid == main_id:
				err_lbl.text = "❌ Саб-стат не может совпадать с основным статом!"
				return
			if seen.has(sid):
				err_lbl.text = "❌ Выберите 4 разных дополнительных характеристики!"
				return
			seen[sid] = true
			subs_cfg.append({"type": sid, "procs": int(sub_spins[i].value)})

		var relic := build_custom_relic(set_id, slot, main_id, subs_cfg, 5, 15)
		TeamConfig.add_relic(relic)
		if not char_id.is_empty():
			TeamConfig.equip_relic(char_id, slot, String(relic["uid"]))
		TeamConfig.save_game()
		canvas.queue_free()
		if on_created.is_valid():
			on_created.call(relic)
	)
	btn_hbox.add_child(btn_create)

	var btn_cancel := Button.new()
	btn_cancel.text = "Отмена"
	btn_cancel.custom_minimum_size = Vector2(120, 44)
	btn_cancel.add_theme_font_size_override("font_size", 15)
	btn_cancel.pressed.connect(func(): canvas.queue_free())
	btn_hbox.add_child(btn_cancel)

# ==============================================================================
# МОДАЛЬНОЕ ОКНО: АДМИН-ВЫДАЧА ВАЛЮТЫ (НИТИ МНЕМЫ И БЛЕСК СВЕЧЕНИЯ)
# ==============================================================================

static func show_admin_currency_dialog(parent: Node, on_changed: Callable = Callable()) -> void:
	if parent == null:
		return

	var canvas := CanvasLayer.new()
	canvas.layer = 148
	parent.add_child(canvas)

	var overlay := ColorRect.new()
	overlay.color = Color(0, 0, 0, 0.80)
	overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	canvas.add_child(overlay)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay.add_child(center)

	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(540, 390)
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.07, 0.09, 0.15, 0.98)
	sb.border_color = Color(0.45, 0.88, 1.0, 1.0)
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(14)
	sb.set_content_margin_all(22)
	panel.add_theme_stylebox_override("panel", sb)
	center.add_child(panel)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 14)
	panel.add_child(vbox)

	var title := Label.new()
	title.text = "🛠 АДМИН-ВЫДАЧА ВАЛЮТЫ"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 21)
	title.add_theme_color_override("font_color", Color(0.45, 0.90, 1.0))
	vbox.add_child(title)

	var balance_lbl := Label.new()
	balance_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	balance_lbl.add_theme_font_size_override("font_size", 15)
	balance_lbl.add_theme_color_override("font_color", Color(0.95, 0.92, 0.60))
	vbox.add_child(balance_lbl)

	var update_balance := func():
		balance_lbl.text = "Баланс: 🧶 %d Нитей мнемы   |   ✨ %d Блеска Свечения" % [TeamConfig.mnema_threads, TeamConfig.shine]
	update_balance.call()

	var apply_currency := func(add_mnema: int, add_shine: int):
		if add_mnema != 0:
			TeamConfig.mnema_threads = maxi(0, TeamConfig.mnema_threads + add_mnema)
		if add_shine != 0:
			TeamConfig.shine = maxi(0, TeamConfig.shine + add_shine)
		TeamConfig.save_game()
		update_balance.call()
		if on_changed.is_valid():
			on_changed.call()

	# --- Секция: Нити мнемы ---
	var mnema_title := Label.new()
	mnema_title.text = "🧶 Нити мнемы"
	mnema_title.add_theme_font_size_override("font_size", 15)
	mnema_title.add_theme_color_override("font_color", Color(0.40, 0.92, 0.96))
	vbox.add_child(mnema_title)

	var mnema_presets := HBoxContainer.new()
	mnema_presets.add_theme_constant_override("separation", 8)
	vbox.add_child(mnema_presets)
	for amt in [60, 120, 360, 1000]:
		var b := Button.new()
		b.text = "+%d 🧶" % amt
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.custom_minimum_size = Vector2(0, 34)
		var c_amt: int = amt
		b.pressed.connect(func(): apply_currency.call(c_amt, 0))
		mnema_presets.add_child(b)

	var mnema_custom := HBoxContainer.new()
	mnema_custom.add_theme_constant_override("separation", 10)
	vbox.add_child(mnema_custom)
	var mnema_spin := SpinBox.new()
	mnema_spin.min_value = 1
	mnema_spin.max_value = 100000
	mnema_spin.value = 120
	mnema_spin.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	mnema_custom.add_child(mnema_spin)
	var btn_add_mnema := Button.new()
	btn_add_mnema.text = "Добавить Нити мнемы"
	btn_add_mnema.custom_minimum_size = Vector2(190, 34)
	btn_add_mnema.pressed.connect(func(): apply_currency.call(int(mnema_spin.value), 0))
	mnema_custom.add_child(btn_add_mnema)

	# --- Секция: Блеск Свечения ---
	var shine_title := Label.new()
	shine_title.text = "✨ Блеск Свечения"
	shine_title.add_theme_font_size_override("font_size", 15)
	shine_title.add_theme_color_override("font_color", Color(1.0, 0.86, 0.35))
	vbox.add_child(shine_title)

	var shine_presets := HBoxContainer.new()
	shine_presets.add_theme_constant_override("separation", 8)
	vbox.add_child(shine_presets)
	for amt in [10, 50, 100, 500]:
		var b := Button.new()
		b.text = "+%d ✨" % amt
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.custom_minimum_size = Vector2(0, 34)
		var c_amt: int = amt
		b.pressed.connect(func(): apply_currency.call(0, c_amt))
		shine_presets.add_child(b)

	var shine_custom := HBoxContainer.new()
	shine_custom.add_theme_constant_override("separation", 10)
	vbox.add_child(shine_custom)
	var shine_spin := SpinBox.new()
	shine_spin.min_value = 1
	shine_spin.max_value = 100000
	shine_spin.value = 100
	shine_spin.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	shine_custom.add_child(shine_spin)
	var btn_add_shine := Button.new()
	btn_add_shine.text = "Добавить Блеск Свечения"
	btn_add_shine.custom_minimum_size = Vector2(190, 34)
	btn_add_shine.pressed.connect(func(): apply_currency.call(0, int(shine_spin.value)))
	shine_custom.add_child(btn_add_shine)

	var btn_close := Button.new()
	btn_close.text = "✖ Закрыть"
	btn_close.custom_minimum_size = Vector2(160, 40)
	btn_close.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	btn_close.pressed.connect(func(): canvas.queue_free())
	vbox.add_child(btn_close)
