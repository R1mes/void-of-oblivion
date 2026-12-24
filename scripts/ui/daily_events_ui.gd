class_name DailyEventsUI
extends RefCounted

## UI-компонент для Ежедневных Заданий и Звёздной Ассимиляции в Журнале Событий.

# ==============================================================================
# 1. ЕЖЕДНЕВНЫЕ ЗАДАНИЯ (DAILY QUESTS)
# ==============================================================================

static func build_daily_quests_content(container: VBoxContainer, main_menu_ref: Control) -> void:
	if container == null:
		return
	for c in container.get_children():
		c.queue_free()

	# Шапка
	var header_hbox := HBoxContainer.new()
	header_hbox.add_theme_constant_override("separation", 14)
	container.add_child(header_hbox)

	var title_vbox := VBoxContainer.new()
	title_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header_hbox.add_child(title_vbox)

	var title_lbl := Label.new()
	title_lbl.text = "📅 ЕЖЕДНЕВНЫЕ ЗАДАНИЯ"
	title_lbl.add_theme_font_size_override("font_size", 22)
	title_lbl.add_theme_color_override("font_color", Color(1.0, 0.88, 0.45))
	title_vbox.add_child(title_lbl)

	var desc_lbl := Label.new()
	desc_lbl.text = "Выполняйте ежедневные поручения для получения круток. За каждое задание: +1 ✨. При выполнении всех трёх: дополнительный бонус +3 ✨ (всего 6 круток в день)!"
	desc_lbl.add_theme_font_size_override("font_size", 12)
	desc_lbl.add_theme_color_override("font_color", Color(0.70, 0.80, 0.95))
	desc_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	title_vbox.add_child(desc_lbl)

	# Плашка таймера сброса в 06:00 GMT+3
	var timer_pill := PanelContainer.new()
	var tp_sb := StyleBoxFlat.new()
	tp_sb.bg_color = Color(0.08, 0.12, 0.20, 0.90)
	tp_sb.border_color = Color(0.35, 0.75, 1.0, 0.70)
	tp_sb.set_border_width_all(1)
	tp_sb.set_corner_radius_all(10)
	tp_sb.content_margin_left = 14
	tp_sb.content_margin_right = 14
	tp_sb.content_margin_top = 6
	tp_sb.content_margin_bottom = 6
	timer_pill.add_theme_stylebox_override("panel", tp_sb)
	header_hbox.add_child(timer_pill)

	var timer_lbl := Label.new()
	timer_lbl.name = "DailyQuestsTimerLabel"
	timer_lbl.text = "⏳ До 06:00 (GMT+3): %s" % DailyQuestManager.get_time_until_reset_str()
	timer_lbl.add_theme_font_size_override("font_size", 13)
	timer_lbl.add_theme_color_override("font_color", Color(0.40, 0.90, 1.0))
	timer_pill.add_child(timer_lbl)

	# Контейнер для 3 заданий
	var tasks_vbox := VBoxContainer.new()
	tasks_vbox.name = "TasksVBox"
	tasks_vbox.add_theme_constant_override("separation", 10)
	tasks_vbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
	container.add_child(tasks_vbox)

	var d := DailyQuestManager.ensure_daily_quests_initialized()
	var tasks: Array = d.get("tasks", [])
	for i in range(tasks.size()):
		var task: Dictionary = tasks[i]
		var card := _create_task_card(i, task, main_menu_ref)
		tasks_vbox.add_child(card)

	# Нижняя панель: Бонус за все 3 задания (+3 ✨)
	var bonus_card := PanelContainer.new()
	bonus_card.name = "DailyQuestsBonusCard"
	var bc_sb := StyleBoxFlat.new()
	bc_sb.bg_color = Color(0.12, 0.10, 0.22, 0.95)
	bc_sb.border_color = Color(0.85, 0.70, 0.35, 0.85)
	bc_sb.set_border_width_all(2)
	bc_sb.set_corner_radius_all(12)
	bc_sb.content_margin_left = 18
	bc_sb.content_margin_right = 18
	bc_sb.content_margin_top = 12
	bc_sb.content_margin_bottom = 12
	bonus_card.add_theme_stylebox_override("panel", bc_sb)
	container.add_child(bonus_card)

	var bonus_hbox := HBoxContainer.new()
	bonus_hbox.add_theme_constant_override("separation", 16)
	bonus_card.add_child(bonus_hbox)

	var b_icon := Label.new()
	b_icon.text = "🏆"
	b_icon.add_theme_font_size_override("font_size", 30)
	bonus_hbox.add_child(b_icon)

	var b_info_vbox := VBoxContainer.new()
	b_info_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bonus_hbox.add_child(b_info_vbox)

	var b_title := Label.new()
	b_title.text = "СУПЕР-БОНУС ДНЯ: ВСЕ 3 ЗАДАНИЯ ВЫПОЛНЕНЫ"
	b_title.add_theme_font_size_override("font_size", 15)
	b_title.add_theme_color_override("font_color", Color(1.0, 0.88, 0.45))
	b_info_vbox.add_child(b_title)

	var b_sub := Label.new()
	b_sub.text = "Заберите дополнительную награду: +3 ✨ Звёздного блеска (крутки)!"
	b_sub.add_theme_font_size_override("font_size", 12)
	b_sub.add_theme_color_override("font_color", Color(0.80, 0.85, 0.95))
	b_info_vbox.add_child(b_sub)

	var btn_claim_all := Button.new()
	btn_claim_all.name = "BtnClaimAllBonus"
	btn_claim_all.custom_minimum_size = Vector2(200, 44)
	btn_claim_all.add_theme_font_size_override("font_size", 14)
	var all_claimed := bool(d.get("all_bonus_claimed", false))
	var can_claim := DailyQuestManager.can_claim_all_bonus()

	if all_claimed:
		btn_claim_all.text = "✅ Получено (+3 ✨)"
		btn_claim_all.disabled = true
	elif can_claim:
		btn_claim_all.text = "🎁 Забрать бонус (+3 ✨)"
		btn_claim_all.disabled = false
	else:
		btn_claim_all.text = "🔒 Завершите все 3 задания"
		btn_claim_all.disabled = true

	btn_claim_all.pressed.connect(func():
		if DailyQuestManager.claim_all_bonus():
			if main_menu_ref != null:
				if main_menu_ref.has_method("_refresh_events_screen"):
					main_menu_ref._refresh_events_screen()
				if main_menu_ref.has_method("_refresh_currency_labels"):
					main_menu_ref._refresh_currency_labels()
				if main_menu_ref.has_method("_update_coins_display"):
					main_menu_ref._update_coins_display()
				if main_menu_ref.has_method("_play_sfx"):
					main_menu_ref._play_sfx("claim")
			refresh_daily_quests_content(container, main_menu_ref)
	)
	bonus_hbox.add_child(btn_claim_all)

static func _create_task_card(idx: int, task: Dictionary, main_menu_ref: Control) -> PanelContainer:
	var card := PanelContainer.new()
	card.name = "TaskCard_%d" % idx
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.08, 0.11, 0.17, 0.90)
	sb.border_color = Color(0.25, 0.35, 0.50, 0.60)
	sb.set_border_width_all(1)
	sb.set_corner_radius_all(10)
	sb.content_margin_left = 16
	sb.content_margin_right = 16
	sb.content_margin_top = 10
	sb.content_margin_bottom = 10
	card.add_theme_stylebox_override("panel", sb)

	var hbox := HBoxContainer.new()
	hbox.add_theme_constant_override("separation", 14)
	card.add_child(hbox)

	var t_id := String(task.get("id", ""))
	var icon_sym := "📜"
	match t_id:
		DailyQuestManager.TASK_DUNGEONS: icon_sym = "🏛"
		DailyQuestManager.TASK_ENEMIES: icon_sym = "⚔"
		DailyQuestManager.TASK_MEMORY: icon_sym = "🌆"
		DailyQuestManager.TASK_PARKOUR: icon_sym = "🏃"
		DailyQuestManager.TASK_CAMPAIGN_OR_ASSIMILATION: icon_sym = "🌌"

	var icon_lbl := Label.new()
	icon_lbl.text = icon_sym
	icon_lbl.add_theme_font_size_override("font_size", 24)
	hbox.add_child(icon_lbl)

	var info_vbox := VBoxContainer.new()
	info_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	info_vbox.add_theme_constant_override("separation", 4)
	hbox.add_child(info_vbox)

	var t_title := Label.new()
	t_title.text = String(task.get("title", ""))
	t_title.add_theme_font_size_override("font_size", 14)
	t_title.add_theme_color_override("font_color", Color(0.95, 0.95, 1.0))
	info_vbox.add_child(t_title)

	var prog: int = int(task.get("progress", 0))
	var tgt: int = int(task.get("target", 1))
	var claimed: bool = bool(task.get("claimed", false))

	var bar_hbox := HBoxContainer.new()
	bar_hbox.add_theme_constant_override("separation", 10)
	info_vbox.add_child(bar_hbox)

	var pbar := ProgressBar.new()
	pbar.name = "ProgressBar"
	pbar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	pbar.custom_minimum_size = Vector2(0, 14)
	pbar.max_value = tgt
	pbar.value = prog
	pbar.show_percentage = false
	bar_hbox.add_child(pbar)

	var p_lbl := Label.new()
	p_lbl.name = "ProgressLabel"
	p_lbl.text = "%d / %d" % [prog, tgt]
	p_lbl.add_theme_font_size_override("font_size", 12)
	p_lbl.add_theme_color_override("font_color", Color(0.70, 0.85, 1.0))
	bar_hbox.add_child(p_lbl)

	# Плашка награды (+1 ✨)
	var rew_pill := PanelContainer.new()
	var r_sb := StyleBoxFlat.new()
	r_sb.bg_color = Color(0.12, 0.16, 0.25, 0.90)
	r_sb.border_color = Color(0.40, 0.80, 1.0, 0.70)
	r_sb.set_border_width_all(1)
	r_sb.set_corner_radius_all(6)
	r_sb.content_margin_left = 10
	r_sb.content_margin_right = 10
	r_sb.content_margin_top = 4
	r_sb.content_margin_bottom = 4
	rew_pill.add_theme_stylebox_override("panel", r_sb)
	hbox.add_child(rew_pill)

	var rew_lbl := Label.new()
	rew_lbl.text = "+1 ✨"
	rew_lbl.add_theme_font_size_override("font_size", 14)
	rew_lbl.add_theme_color_override("font_color", Color(0.40, 0.85, 1.0))
	rew_pill.add_child(rew_lbl)

	# Кнопка сбора
	var btn_claim := Button.new()
	btn_claim.name = "BtnClaim"
	btn_claim.custom_minimum_size = Vector2(140, 36)
	btn_claim.add_theme_font_size_override("font_size", 13)

	if claimed:
		btn_claim.text = "✅ Получено"
		btn_claim.disabled = true
	elif prog >= tgt:
		btn_claim.text = "Забрать (+1 ✨)"
		btn_claim.disabled = false
	else:
		btn_claim.text = "В процессе"
		btn_claim.disabled = true

	btn_claim.pressed.connect(func():
		if DailyQuestManager.claim_task_reward(idx):
			if main_menu_ref != null:
				if main_menu_ref.has_method("_refresh_events_screen"):
					main_menu_ref._refresh_events_screen()
				if main_menu_ref.has_method("_refresh_currency_labels"):
					main_menu_ref._refresh_currency_labels()
				if main_menu_ref.has_method("_update_coins_display"):
					main_menu_ref._update_coins_display()
				if main_menu_ref.has_method("_play_sfx"):
					main_menu_ref._play_sfx("claim")
			var parent_container: VBoxContainer = null
			if card.get_parent() != null and card.get_parent().get_parent() is VBoxContainer:
				parent_container = card.get_parent().get_parent() as VBoxContainer
			if parent_container != null:
				refresh_daily_quests_content(parent_container, main_menu_ref)
	)
	hbox.add_child(btn_claim)

	return card

static func refresh_daily_quests_content(container: VBoxContainer, main_menu_ref: Control) -> void:
	if container == null or not is_instance_valid(container):
		return
	var timer_lbl := container.find_child("DailyQuestsTimerLabel", true, false) as Label
	if timer_lbl != null:
		timer_lbl.text = "⏳ До 06:00 (GMT+3): %s" % DailyQuestManager.get_time_until_reset_str()

	var d := DailyQuestManager.ensure_daily_quests_initialized()
	var tasks: Array = d.get("tasks", [])
	var tasks_vbox := container.find_child("TasksVBox", true, false) as VBoxContainer
	if tasks_vbox != null:
		for i in range(mini(tasks.size(), tasks_vbox.get_child_count())):
			var card := tasks_vbox.get_child(i) as PanelContainer
			var task: Dictionary = tasks[i]
			var prog: int = int(task.get("progress", 0))
			var tgt: int = int(task.get("target", 1))
			var claimed: bool = bool(task.get("claimed", false))
			var pbar := card.find_child("ProgressBar", true, false) as ProgressBar
			if pbar != null:
				pbar.value = prog
				pbar.max_value = tgt
			var p_lbl := card.find_child("ProgressLabel", true, false) as Label
			if p_lbl != null:
				p_lbl.text = "%d / %d" % [prog, tgt]
			var btn := card.find_child("BtnClaim", true, false) as Button
			if btn == null:
				btn = card.find_child("*Button*", true, false) as Button
			if btn != null:
				if claimed:
					btn.text = "✅ Получено"
					btn.disabled = true
				elif prog >= tgt:
					btn.text = "Забрать (+1 ✨)"
					btn.disabled = false
				else:
					btn.text = "В процессе"
					btn.disabled = true

	var btn_all := container.find_child("BtnClaimAllBonus", true, false) as Button
	if btn_all != null:
		var all_claimed := bool(d.get("all_bonus_claimed", false))
		var can_claim := DailyQuestManager.can_claim_all_bonus()
		if all_claimed:
			btn_all.text = "✅ Получено (+3 ✨)"
			btn_all.disabled = true
		elif can_claim:
			btn_all.text = "🎁 Забрать бонус (+3 ✨)"
			btn_all.disabled = false
		else:
			btn_all.text = "🔒 Завершите все 3 задания"
			btn_all.disabled = true


# ==============================================================================
# 2. ЗВЁЗДНАЯ АССИМИЛЯЦИЯ (STELLAR ASSIMILATION)
# ==============================================================================

static func build_stellar_assimilation_content(container: VBoxContainer, main_menu_ref: Control) -> void:
	if container == null:
		return
	for c in container.get_children():
		c.queue_free()

	# Шапка
	var header_hbox := HBoxContainer.new()
	header_hbox.add_theme_constant_override("separation", 14)
	container.add_child(header_hbox)

	var title_vbox := VBoxContainer.new()
	title_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header_hbox.add_child(title_vbox)

	var title_lbl := Label.new()
	title_lbl.text = "🌌 ЗВЁЗДНАЯ АССИМИЛЯЦИЯ"
	title_lbl.add_theme_font_size_override("font_size", 22)
	title_lbl.add_theme_color_override("font_color", Color(0.60, 0.90, 1.0))
	title_vbox.add_child(title_lbl)

	var desc_lbl := Label.new()
	desc_lbl.text = "Постоянное ежедневное событие. 5 уровней с фиксированной сложностью и случайными волнами противников. Обновляется каждый день в 06:00 (GMT+3)!"
	desc_lbl.add_theme_font_size_override("font_size", 12)
	desc_lbl.add_theme_color_override("font_color", Color(0.70, 0.80, 0.95))
	desc_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	title_vbox.add_child(desc_lbl)

	# Таймер сброса
	var timer_pill := PanelContainer.new()
	var tp_sb := StyleBoxFlat.new()
	tp_sb.bg_color = Color(0.08, 0.12, 0.20, 0.90)
	tp_sb.border_color = Color(0.35, 0.75, 1.0, 0.70)
	tp_sb.set_border_width_all(1)
	tp_sb.set_corner_radius_all(10)
	tp_sb.content_margin_left = 14
	tp_sb.content_margin_right = 14
	tp_sb.content_margin_top = 6
	tp_sb.content_margin_bottom = 6
	timer_pill.add_theme_stylebox_override("panel", tp_sb)
	header_hbox.add_child(timer_pill)

	var timer_lbl := Label.new()
	timer_lbl.name = "AssimilationTimerLabel"
	timer_lbl.text = "⏳ До 06:00 (GMT+3): %s" % DailyQuestManager.get_time_until_reset_str()
	timer_lbl.add_theme_font_size_override("font_size", 13)
	timer_lbl.add_theme_color_override("font_color", Color(0.40, 0.90, 1.0))
	timer_pill.add_child(timer_lbl)

	# Скролл уровней
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	container.add_child(scroll)

	var levels_vbox := VBoxContainer.new()
	levels_vbox.name = "AssimilationLevelsVBox"
	levels_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	levels_vbox.add_theme_constant_override("separation", 10)
	scroll.add_child(levels_vbox)

	for lvl in range(1, 6):
		var card := _create_level_card(lvl, main_menu_ref)
		levels_vbox.add_child(card)

static func _create_level_card(lvl: int, main_menu_ref: Control) -> PanelContainer:
	var cfg: Dictionary = StellarAssimilationManager.LEVEL_CONFIGS.get(lvl, StellarAssimilationManager.LEVEL_CONFIGS[1])
	var is_completed := StellarAssimilationManager.is_level_completed_today(lvl)

	var card := PanelContainer.new()
	card.name = "AssimilationCard_%d" % lvl
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.08, 0.10, 0.18, 0.92)
	sb.border_color = Color(0.30, 0.50, 0.75, 0.60) if not is_completed else Color(0.30, 0.70, 0.40, 0.70)
	sb.set_border_width_all(1)
	sb.set_corner_radius_all(10)
	sb.content_margin_left = 16
	sb.content_margin_right = 16
	sb.content_margin_top = 10
	sb.content_margin_bottom = 10
	card.add_theme_stylebox_override("panel", sb)

	var hbox := HBoxContainer.new()
	hbox.add_theme_constant_override("separation", 14)
	card.add_child(hbox)

	var num_lbl := Label.new()
	num_lbl.text = "%d" % lvl
	num_lbl.add_theme_font_size_override("font_size", 28)
	num_lbl.add_theme_color_override("font_color", Color(0.50, 0.85, 1.0))
	hbox.add_child(num_lbl)

	var info_vbox := VBoxContainer.new()
	info_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	info_vbox.add_theme_constant_override("separation", 4)
	hbox.add_child(info_vbox)

	var t_row := HBoxContainer.new()
	t_row.add_theme_constant_override("separation", 10)
	info_vbox.add_child(t_row)

	var t_title := Label.new()
	t_title.text = String(cfg["title"])
	t_title.add_theme_font_size_override("font_size", 15)
	t_title.add_theme_color_override("font_color", Color(0.95, 0.95, 1.0))
	t_row.add_child(t_title)

	var diff_lbl := Label.new()
	diff_lbl.text = "[%s]" % String(cfg["difficulty_label"])
	diff_lbl.add_theme_font_size_override("font_size", 12)
	diff_lbl.add_theme_color_override("font_color", Color(1.0, 0.80, 0.40))
	t_row.add_child(diff_lbl)

	var t_desc := Label.new()
	t_desc.text = String(cfg["desc"])
	t_desc.add_theme_font_size_override("font_size", 12)
	t_desc.add_theme_color_override("font_color", Color(0.70, 0.78, 0.90))
	info_vbox.add_child(t_desc)

	# Награда
	var rew_pill := PanelContainer.new()
	var r_sb := StyleBoxFlat.new()
	r_sb.bg_color = Color(0.10, 0.14, 0.22, 0.90)
	r_sb.border_color = Color(0.35, 0.75, 1.0, 0.60)
	r_sb.set_border_width_all(1)
	r_sb.set_corner_radius_all(6)
	r_sb.content_margin_left = 10
	r_sb.content_margin_right = 10
	r_sb.content_margin_top = 4
	r_sb.content_margin_bottom = 4
	rew_pill.add_theme_stylebox_override("panel", r_sb)
	hbox.add_child(rew_pill)

	var rew_lbl := Label.new()
	rew_lbl.text = "+%d ✨  +%d 💰" % [int(cfg["shine_reward"]), int(cfg["coins_reward"])]
	rew_lbl.add_theme_font_size_override("font_size", 13)
	rew_lbl.add_theme_color_override("font_color", Color(0.40, 0.85, 1.0))
	rew_pill.add_child(rew_lbl)

	# Кнопка в бой
	var btn_fight := Button.new()
	btn_fight.name = "BtnFight"
	btn_fight.custom_minimum_size = Vector2(160, 38)
	btn_fight.add_theme_font_size_override("font_size", 13)
	btn_fight.text = "✅ Пройдено" if is_completed else "⚔ В бой!"
	if is_completed:
		btn_fight.add_theme_color_override("font_color", Color(0.40, 0.90, 0.50))

	btn_fight.pressed.connect(func():
		_launch_stellar_assimilation(lvl, main_menu_ref)
	)
	hbox.add_child(btn_fight)

	return card

static func _launch_stellar_assimilation(lvl: int, main_menu_ref: Control) -> void:
	if main_menu_ref.has_method("_open_stellar_assimilation_team_setup"):
		main_menu_ref._open_stellar_assimilation_team_setup(lvl)
	else:
		TeamConfig.reset()
		TeamConfig.battle_mode = "stellar_assimilation_%d" % lvl
		TeamConfig.save_game()
		main_menu_ref.get_tree().change_scene_to_file("res://scenes/battle/battle.tscn")

static func refresh_stellar_assimilation_content(container: VBoxContainer, main_menu_ref: Control) -> void:
	if container == null or not is_instance_valid(container):
		return
	var timer_lbl := container.find_child("AssimilationTimerLabel", true, false) as Label
	if timer_lbl != null:
		timer_lbl.text = "⏳ До 06:00 (GMT+3): %s" % DailyQuestManager.get_time_until_reset_str()

	var levels_vbox := container.find_child("AssimilationLevelsVBox", true, false) as VBoxContainer
	if levels_vbox != null:
		for lvl in range(1, 6):
			var idx := lvl - 1
			if idx < levels_vbox.get_child_count():
				var card := levels_vbox.get_child(idx) as PanelContainer
				var is_completed := StellarAssimilationManager.is_level_completed_today(lvl)
				var btn := card.find_child("BtnFight", true, false) as Button
				if btn == null:
					btn = card.find_child("*Button*", true, false) as Button
				if btn != null:
					btn.text = "✅ Пройдено" if is_completed else "⚔ В бой!"
					if is_completed:
						btn.add_theme_color_override("font_color", Color(0.40, 0.90, 0.50))
					else:
						btn.remove_theme_color_override("font_color")
