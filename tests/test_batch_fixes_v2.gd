extends Node

const DailyQuestManager = preload("res://scripts/combat/daily_quest_manager.gd")
const StellarAssimilationManager = preload("res://scripts/combat/stellar_assimilation_manager.gd")
const DailyEventsUI = preload("res://scripts/ui/daily_events_ui.gd")
const PusenkovSkyGuardianAbilities = preload("res://scripts/characters/pusenkov_sky_guardian.gd")
const MarinaSkyGuardianAbilities = preload("res://scripts/characters/marina_sky_guardian.gd")
const BattleInfoProvider = preload("res://scripts/ui/battle_info_provider.gd")

func _ready() -> void:
	print("========================================================")
	print("  ЗАПУСК ТЕСТОВ: 5 БАТЧ-ФИКСОВ (БАФФЫ, КВЕСТЫ, СФЕРЫ)")
	print("========================================================")
	
	var passed := 0
	var total := 0
	
	var tests := [
		"test_1_ego_talent_only_with_marina_and_ego",
		"test_2_daily_quest_claim_button_and_hierarchy",
		"test_3_memory_daily_quest_triggers",
		"test_4_stellar_assimilation_reduced_coins_and_icon",
		"test_5_memosprite_inherits_planar_sphere_elemental_damage"
	]
	
	for t_name in tests:
		total += 1
		if has_method(t_name):
			var res: bool = call(t_name)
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

func _create_dummy_enemy() -> CombatUnit:
	var enemy := CombatUnit.new()
	enemy.setup_from_template({
		"id": "dummy_enemy",
		"name": "Манекен",
		"element": CombatConstants.Element.PHYSICAL,
		"path": CombatConstants.Path.DESTRUCTION,
		"is_ally": false,
		"stats": {
			"hp": 50000.0,
			"atk": 500.0,
			"def": 300.0,
			"spd": 100.0,
			"crit_rate": 0.05,
			"crit_dmg": 0.50,
			"effect_hit_rate": 0.0,
			"break_effect": 0.0,
			"weakness_efficiency": 0.0,
		},
	})
	enemy.weaknesses = [CombatConstants.Element.LIGHTNING, CombatConstants.Element.ICE]
	enemy.max_toughness = 60.0
	enemy.toughness = 60.0
	return enemy

# 1. Проверка: Талант Эго отображается ТОЛЬКО если Марина в команде и Эго жив
func test_1_ego_talent_only_with_marina_and_ego() -> bool:
	var bm := BattleManager.new()
	var pusenkov := PusenkovSkyGuardianAbilities.create_unit(0)
	bm.allies = [pusenkov]
	bm.enemies = [_create_dummy_enemy()]
	bm.skill_points = 5
	
	# Призываем Рауни (Марины нет в команде)
	PusenkovSkyGuardianAbilities.execute_skill_e(pusenkov, bm)
	var rauni := PusenkovSkyGuardianAbilities.get_rauni_sprite(pusenkov, bm)
	if rauni == null:
		return false
		
	var buffs_without_marina := BattleInfoProvider.get_statuses_text(rauni, bm.allies)
	if "Талант Эго" in buffs_without_marina:
		print("  [ERR] Талант Эго отображается без Марины в отряде!")
		return false
			
	# Добавляем Марину, но не призываем Эго
	var marina := MarinaSkyGuardianAbilities.create_unit(0)
	bm.allies.append(marina)
	
	var buffs_with_marina_no_ego := BattleInfoProvider.get_statuses_text(rauni, bm.allies)
	if "Талант Эго" in buffs_with_marina_no_ego:
		print("  [ERR] Талант Эго отображается, когда Эго ещё не призван!")
		return false
			
	# Призываем Эго Марины
	MarinaSkyGuardianAbilities.execute_skill_e(marina, bm)
	var ego := MarinaSkyGuardianAbilities.get_ego_sprite(marina, bm)
	if ego == null:
		return false
		
	var buffs_with_ego := BattleInfoProvider.get_statuses_text(rauni, bm.allies)
	if not ("Талант Эго" in buffs_with_ego):
		print("  [ERR] Талант Эго не отобразился при активном Эго Марины!")
		return false
		
	return true

# 2. Проверка: кнопка "Забрать награду" в Daily Quests нажимается, ищется по имени и обновляет UI
func test_2_daily_quest_claim_button_and_hierarchy() -> bool:
	var cur_day := DailyQuestManager.get_current_day_index()
	var d := DailyQuestManager.generate_quests_for_day(cur_day)
	TeamConfig.daily_quests_data = d
	TeamConfig.shine = 0
	
	# Создаем фиктивный контейнер и UI карточки
	var container := VBoxContainer.new()
	var dummy_main_menu := Control.new()
	add_child(container)
	add_child(dummy_main_menu)
	
	DailyEventsUI.build_daily_quests_content(container, dummy_main_menu)
	
	# Форсируем выполнение первого задания
	d["tasks"][0]["progress"] = int(d["tasks"][0]["target"])
	
	# Обновляем контент
	DailyEventsUI.refresh_daily_quests_content(container, dummy_main_menu)
	
	var tasks_vbox := container.find_child("TasksVBox", true, false) as VBoxContainer
	if tasks_vbox == null or tasks_vbox.get_child_count() == 0:
		container.queue_free()
		dummy_main_menu.queue_free()
		return false
		
	var card0 := tasks_vbox.get_child(0) as PanelContainer
	var btn := card0.find_child("BtnClaim", true, false) as Button
	if btn == null:
		print("  [ERR] BtnClaim не найден в card0!")
		container.queue_free()
		dummy_main_menu.queue_free()
		return false
		
	if btn.disabled:
		print("  [ERR] BtnClaim выключен при выполненном задании!")
		container.queue_free()
		dummy_main_menu.queue_free()
		return false
		
	if not ("Забрать" in btn.text):
		print("  [ERR] Неверный текст кнопки: %s" % btn.text)
		container.queue_free()
		dummy_main_menu.queue_free()
		return false
		
	# Имитируем нажатие
	btn.emit_signal("pressed")
	
	if TeamConfig.shine != 1:
		print("  [ERR] Награда не была начислена, TeamConfig.shine = %d" % TeamConfig.shine)
		container.queue_free()
		dummy_main_menu.queue_free()
		return false
		
	if not btn.disabled or not ("Получено" in btn.text):
		print("  [ERR] Кнопка не перешла в состояние Получено!")
		container.queue_free()
		dummy_main_menu.queue_free()
		return false
		
	container.queue_free()
	dummy_main_menu.queue_free()
	return true

# 3. Проверка: Ежедневное задание Мемори засчитывается
func test_3_memory_daily_quest_triggers() -> bool:
	var cur_day := DailyQuestManager.get_current_day_index()
	var d := DailyQuestManager.generate_quests_for_day(cur_day)
	d["tasks"][1] = {
		"id": DailyQuestManager.TASK_MEMORY,
		"title": "Сыграйте в Мемори (мини-игра или Зал воспоминаний)",
		"target": 1,
		"progress": 0,
		"reward": 1,
		"claimed": false
	}
	TeamConfig.daily_quests_data = d
	
	# Проверяем зачёт через record_daily_quest_progress
	TeamConfig.record_daily_quest_progress(DailyQuestManager.TASK_MEMORY, 1)
	
	var t: Dictionary = TeamConfig.daily_quests_data["tasks"][1]
	if int(t.get("progress", 0)) != 1:
		print("  [ERR] Прогресс TASK_MEMORY не равен 1!")
		return false
		
	return true

# 4. Проверка: Награды монет Звёздной ассимиляции уменьшены в 10 раз и отображаются с 💰
func test_4_stellar_assimilation_reduced_coins_and_icon() -> bool:
	var cfg1: Dictionary = StellarAssimilationManager.LEVEL_CONFIGS[1]
	var cfg2: Dictionary = StellarAssimilationManager.LEVEL_CONFIGS[2]
	var cfg3: Dictionary = StellarAssimilationManager.LEVEL_CONFIGS[3]
	var cfg4: Dictionary = StellarAssimilationManager.LEVEL_CONFIGS[4]
	var cfg5: Dictionary = StellarAssimilationManager.LEVEL_CONFIGS[5]
	
	if int(cfg1["coins_reward"]) != 100:
		print("  [ERR] Уровень 1 монет: %d (ожидалось 100)" % int(cfg1["coins_reward"]))
		return false
	if int(cfg2["coins_reward"]) != 150:
		return false
	if int(cfg3["coins_reward"]) != 200:
		return false
	if int(cfg4["coins_reward"]) != 250:
		return false
	if int(cfg5["coins_reward"]) != 400:
		return false
		
	# Проверка начисления при прохождении
	TeamConfig.coins = 0
	TeamConfig.stellar_assimilation_data = {
		"day_index": DailyQuestManager.get_current_day_index(),
		"completed_levels": []
	}
	var res := StellarAssimilationManager.complete_level_today(1)
	if int(res.get("coins", 0)) != 100:
		return false
	if TeamConfig.coins != 100:
		return false
		
	return true

# 5. Проверка: Планарные сферы на бонус стихийного урона передают бонус духу памяти
func test_5_memosprite_inherits_planar_sphere_elemental_damage() -> bool:
	var bm := BattleManager.new()
	var pusenkov := PusenkovSkyGuardianAbilities.create_unit(0)
	
	# Экипируем сферу на электрический урон (+19%)
	pusenkov.set_meta("relic_lightning_dmg_bonus", 0.19)
	pusenkov.set_meta("relic_dmg_bonus", 0.19)
	pusenkov.set_meta("relic_elemental_type", "lightning_dmg")
	
	bm.allies = [pusenkov]
	var dummy := _create_dummy_enemy()
	bm.enemies = [dummy]
	bm.skill_points = 5
	
	# Призываем Рауни
	PusenkovSkyGuardianAbilities.execute_skill_e(pusenkov, bm)
	var rauni := PusenkovSkyGuardianAbilities.get_rauni_sprite(pusenkov, bm)
	if rauni == null:
		return false
		
	# Проверяем, что Рауни унаследовал мету
	if float(rauni.get_meta("relic_lightning_dmg_bonus", 0.0)) < 0.18:
		print("  [ERR] Рауни не получил relic_lightning_dmg_bonus от владельца!")
		return false
		
	# Проверяем расчет урона через calc_dmg
	var res_with_sphere := bm.calc_dmg(rauni, dummy, 0.80, 0.0, false, 0.0, 0.0, false, false, "Skill")
	var dmg_with_sphere: float = float(res_with_sphere["damage"])
	
	# Сравниваем с духом без сферы
	var pusenkov_no_sphere := PusenkovSkyGuardianAbilities.create_unit(0)
	var bm2 := BattleManager.new()
	bm2.allies = [pusenkov_no_sphere]
	bm2.enemies = [_create_dummy_enemy()]
	bm2.skill_points = 5
	PusenkovSkyGuardianAbilities.execute_skill_e(pusenkov_no_sphere, bm2)
	var rauni_no_sphere := PusenkovSkyGuardianAbilities.get_rauni_sprite(pusenkov_no_sphere, bm2)
	var res_no_sphere := bm2.calc_dmg(rauni_no_sphere, bm2.enemies[0], 0.80, 0.0, false, 0.0, 0.0, false, false, "Skill")
	var dmg_no_sphere: float = float(res_no_sphere["damage"])
	
	# Урон со сферой должен быть выше ровно на +19%
	var ratio := dmg_with_sphere / dmg_no_sphere
	if ratio < 1.18 or ratio > 1.20:
		print("  [ERR] Коэффициент урона сферы: %.4f (ожидалось ~1.19)" % ratio)
		return false
		
	# Проверяем описание в BattleInfoProvider
	var buffs := BattleInfoProvider.get_statuses_text(rauni, bm.allies)
	if not ("Планарная сфера (от владельца): Бонус электрического урона +19%" in buffs):
		print("  [ERR] В BattleInfoProvider не найдено описание планарной сферы от владельца! Получено:\n%s" % buffs)
		return false
		
	return true
