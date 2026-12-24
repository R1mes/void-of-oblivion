extends Node

const DailyQuestManager = preload("res://scripts/combat/daily_quest_manager.gd")
const StellarAssimilationManager = preload("res://scripts/combat/stellar_assimilation_manager.gd")

func _ready() -> void:
	print("========================================================")
	print("  ЗАПУСК ТЕСТОВ: ЕЖЕДНЕВНЫЕ ЗАДАНИЯ И ЗВЁЗДНАЯ АССИМИЛЯЦИЯ")
	print("========================================================")
	
	var passed := 0
	var total := 0
	
	var tests := [
		"test_1_daily_reset_time_calculation",
		"test_2_daily_quests_structure_and_mandatory_dungeon_task",
		"test_3_daily_quests_deterministic_daily_pool_selection",
		"test_4_daily_quest_progress_and_claim_reward",
		"test_5_daily_quest_all_three_bonus_reward",
		"test_6_stellar_assimilation_configs_and_difficulties",
		"test_7_stellar_assimilation_wave_enemies_generation",
		"test_8_stellar_assimilation_level_5_weekly_boss_wave_3",
		"test_9_stellar_assimilation_completion_rewards_and_quest_progress",
		"test_10_katarina_memosprite_splash_and_dyad_card_framing"
	]
	
	for t_name in tests:
		total += 1
		if has_method(t_name):
			var res = call(t_name)
			if res:
				passed += 1
				print("  [PASS] %s" % t_name)
			else:
				print("  [FAIL] %s" % t_name)
		else:
			print("  [ERR] Метод %s не найден!" % t_name)
			
	print("--------------------------------------------------------")
	print("  РЕЗУЛЬТАТ: Пройдено: %d / %d  (Ошибок: %d)" % [passed, total, total - passed])
	print("========================================================")
	
	if passed == total:
		get_tree().quit(0)
	else:
		get_tree().quit(1)

# 1. Расчёт времени сброса в 06:00 GMT+3 (03:00 UTC)
func test_1_daily_reset_time_calculation() -> bool:
	# 2026-11-19 02:59:59 UTC (05:59:59 GMT+3) -> до сброса остаётся 1 секунда
	var t_before: int = 1795057199
	var day_before := DailyQuestManager.get_current_day_index(t_before)
	var rem_before := DailyQuestManager.get_seconds_until_next_reset(t_before)
	if rem_before != 1:
		return false
		
	# 2026-11-19 03:00:00 UTC (06:00:00 GMT+3) -> ровно момент сброса, новый день
	var t_reset: int = 1795057200
	var day_reset := DailyQuestManager.get_current_day_index(t_reset)
	var rem_reset := DailyQuestManager.get_seconds_until_next_reset(t_reset)
	if day_reset != day_before + 1:
		return false
	if rem_reset != 86400:
		return false
		
	return true

# 2. Структура ежедневных заданий: обязательный данж 3 раза
func test_2_daily_quests_structure_and_mandatory_dungeon_task() -> bool:
	var q := DailyQuestManager.generate_quests_for_day(20775)
	var tasks: Array = q.get("tasks", [])
	if tasks.size() != 3:
		return false
		
	var mandatory: Dictionary = tasks[0]
	if String(mandatory.get("id", "")) != "dungeons":
		return false
	if int(mandatory.get("target", 0)) != 3:
		return false
	if int(mandatory.get("reward", 0)) != 1:
		return false
	if bool(mandatory.get("claimed", false)):
		return false
		
	return true

# 3. Детерминированный выбор 2 заданий для одного дня
func test_3_daily_quests_deterministic_daily_pool_selection() -> bool:
	var q1 := DailyQuestManager.generate_quests_for_day(20775)
	var q2 := DailyQuestManager.generate_quests_for_day(20775)
	var tasks1: Array = q1.get("tasks", [])
	var tasks2: Array = q2.get("tasks", [])
	
	if tasks1[1].get("id") != tasks2[1].get("id"):
		return false
	if tasks1[2].get("id") != tasks2[2].get("id"):
		return false
	# Задания 2 и 3 не должны совпадать друг с другом
	if tasks1[1].get("id") == tasks1[2].get("id"):
		return false
	# И не должны быть 'dungeons'
	if tasks1[1].get("id") == "dungeons" or tasks1[2].get("id") == "dungeons":
		return false
		
	return true

# 4. Прогресс задания и сбор награды (+1 ✨)
func test_4_daily_quest_progress_and_claim_reward() -> bool:
	TeamConfig.shine = 0
	var cur_day := DailyQuestManager.get_current_day_index()
	TeamConfig.daily_quests_data = DailyQuestManager.generate_quests_for_day(cur_day)
	
	# Прогресс данжей
	DailyQuestManager.record_progress("dungeons", 2)
	var t0: Dictionary = TeamConfig.daily_quests_data["tasks"][0]
	if int(t0.get("progress", 0)) != 2:
		return false
		
	# Нельзя забрать пока не 3
	if DailyQuestManager.claim_task_reward(0):
		return false
		
	DailyQuestManager.record_progress("dungeons", 1)
	t0 = TeamConfig.daily_quests_data["tasks"][0]
	if int(t0.get("progress", 0)) != 3:
		return false
		
	# Забираем награду (+1 ✨)
	if not DailyQuestManager.claim_task_reward(0):
		return false
	if TeamConfig.shine != 1:
		return false
	if not bool(TeamConfig.daily_quests_data["tasks"][0].get("claimed", false)):
		return false
		
	# Повторно забрать нельзя
	if DailyQuestManager.claim_task_reward(0):
		return false
		
	return true

# 5. Бонус за все 3 задания (+3 ✨)
func test_5_daily_quest_all_three_bonus_reward() -> bool:
	TeamConfig.shine = 0
	var cur_day := DailyQuestManager.get_current_day_index()
	TeamConfig.daily_quests_data = DailyQuestManager.generate_quests_for_day(cur_day)
	
	# Завершаем и клеймим все 3 задания
	for i in range(3):
		var t: Dictionary = TeamConfig.daily_quests_data["tasks"][i]
		t["progress"] = int(t.get("target", 1))
		DailyQuestManager.claim_task_reward(i)
		
	if TeamConfig.shine != 3:
		return false
	if not DailyQuestManager.can_claim_all_bonus():
		return false
		
	# Забираем бонус (+3 ✨)
	if not DailyQuestManager.claim_all_bonus():
		return false
	if TeamConfig.shine != 6:
		return false
	if not bool(TeamConfig.daily_quests_data.get("all_bonus_claimed", false)):
		return false
		
	# Повторно забрать нельзя
	if DailyQuestManager.can_claim_all_bonus():
		return false
	if DailyQuestManager.claim_all_bonus():
		return false
		
	return true

# 6. Конфигурации и сложность 5 уровней Звёздной ассимиляции
func test_6_stellar_assimilation_configs_and_difficulties() -> bool:
	for lvl in range(1, 6):
		if not StellarAssimilationManager.LEVEL_CONFIGS.has(lvl):
			return false
		var cfg: Dictionary = StellarAssimilationManager.LEVEL_CONFIGS[lvl]
		if not cfg.has("waves_count"):
			return false
		if lvl < 5 and int(cfg["waves_count"]) != 2:
			return false
		if lvl == 5 and int(cfg["waves_count"]) != 3:
			return false
			
	# Проверка прогрессии HP
	var hp1: float = float(StellarAssimilationManager.LEVEL_CONFIGS[1]["regular_hp"])
	var hp2: float = float(StellarAssimilationManager.LEVEL_CONFIGS[2]["regular_hp"])
	var hp3: float = float(StellarAssimilationManager.LEVEL_CONFIGS[3]["regular_hp"])
	var hp4: float = float(StellarAssimilationManager.LEVEL_CONFIGS[4]["regular_hp"])
	var hp5: float = float(StellarAssimilationManager.LEVEL_CONFIGS[5]["regular_hp"])
	if not (hp1 < hp2 and hp2 < hp3 and hp3 < hp4 and hp4 < hp5):
		return false
		
	return true

# 7. Генерация волн противников
func test_7_stellar_assimilation_wave_enemies_generation() -> bool:
	# Уровень 1, Волна 1: 5 обычных противников
	var l1_w1 := StellarAssimilationManager.get_wave_enemies(1, 1)
	if l1_w1.size() != 5:
		return false
	for e in l1_w1:
		if e.stats.max_hp != 4000.0:
			return false
			
	# Уровень 1, Волна 2: 2 элитных стража
	var l1_w2 := StellarAssimilationManager.get_wave_enemies(1, 2)
	if l1_w2.size() != 2:
		return false
	for e in l1_w2:
		if e.stats.max_hp != 16000.0:
			return false
			
	# Уровень 3, Волна 2: 1 Босс + 2 Элиты
	var l3_w2 := StellarAssimilationManager.get_wave_enemies(3, 2)
	if l3_w2.size() != 3:
		return false
	var has_boss := false
	var elite_count := 0
	for e in l3_w2:
		if e.stats.max_hp == 260000.0:
			has_boss = true
		elif e.stats.max_hp == 110000.0:
			elite_count += 1
	if not has_boss or elite_count != 2:
		return false
		
	return true

# 8. Уровень 5, Волна 3: Недельный босс со сниженным HP
func test_8_stellar_assimilation_level_5_weekly_boss_wave_3() -> bool:
	var l5_w3 := StellarAssimilationManager.get_wave_enemies(5, 3)
	if l5_w3.size() != 1:
		return false
	var boss := l5_w3[0]
	if boss.stats.max_hp != 600000.0:
		return false
	if int(boss.get_meta("phase", 1)) != 1:
		return false
	if int(boss.get_meta("max_phases", 1)) != 1:
		return false
	return true

# 9. Награды Звёздной ассимиляции и зачёт в ежедневные задания
func test_9_stellar_assimilation_completion_rewards_and_quest_progress() -> bool:
	TeamConfig.shine = 0
	TeamConfig.coins = 0
	var cur_day := DailyQuestManager.get_current_day_index()
	TeamConfig.daily_quests_data = DailyQuestManager.generate_quests_for_day(cur_day)
	# Форсируем задание на уровень
	TeamConfig.daily_quests_data["tasks"][1] = {
		"id": "campaign_or_assimilation",
		"title": "Пройдите 1 уровень",
		"target": 1,
		"progress": 0,
		"reward": 1,
		"claimed": false
	}
	TeamConfig.stellar_assimilation_data = {
		"day_index": DailyQuestManager.get_current_day_index(),
		"completed_levels": []
	}
	
	var res := StellarAssimilationManager.complete_level_today(1)
	if not bool(res.get("is_first_time", false)):
		return false
	if TeamConfig.shine != 1:
		return false
	if not StellarAssimilationManager.is_level_completed_today(1):
		return false
		
	# Зачлось в ежедневное задание
	var t1: Dictionary = TeamConfig.daily_quests_data["tasks"][1]
	if int(t1.get("progress", 0)) != 1:
		return false
		
	return true

# 10. Проверка сплеш-арта для katarina_sky_guardian_memosprite
func test_10_katarina_memosprite_splash_and_dyad_card_framing() -> bool:
	var splash_path := CharacterRegistry.get_character_splash_path("katarina_sky_guardian_memosprite")
	if splash_path != "res://assets/characters/dyad.jpg":
		return false
		
	var milena_splash := CharacterRegistry.get_character_splash_path("dyad")
	if milena_splash != "res://assets/characters/dyad.jpg":
		return false
		
	return true
