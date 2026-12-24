extends Node

func _ready() -> void:
	print("\n========================================================")
	print("  ЗАПУСК ТЕСТОВ: ИСПРАВЛЕНИЕ АНОМАЛИЙ УРОВНЕЙ 24 И 36")
	print("========================================================\n")
	
	var passed := 0
	var failed := 0

	var tests := [
		"test_1_level_24_debuff_multiple_applications_no_infinite_stacking",
		"test_2_level_36_weakness_break_no_infinite_stacking",
		"test_3_kyle_rebel_leader_buff_refresh_safe",
		"test_4_ui_battle_info_provider_shows_level24_and_level36_statuses",
	]

	for t_name in tests:
		var ok: bool = call(t_name)
		if ok:
			passed += 1
			print("  [PASS] %s" % t_name)
		else:
			failed += 1
			print("  [FAIL] %s" % t_name)

	print("\n--------------------------------------------------------")
	print("  РЕЗУЛЬТАТ: Пройдено: %d / %d  (Ошибок: %d)" % [passed, tests.size(), failed])
	print("========================================================\n")
	
	get_tree().quit(0 if failed == 0 else 1)

func _setup_test_bm() -> BattleManager:
	var bm := BattleManager.new()
	bm.skill_points = 5
	return bm

func test_1_level_24_debuff_multiple_applications_no_infinite_stacking() -> bool:
	var bm := _setup_test_bm()
	bm.battle_mode = "level_24"

	var shoji := ShojiSwanAbilities.create_unit(0)
	var arseniy := ArseniyAdminAbilities.create_unit(0)
	var sara := SaraAdminAbilities.create_unit(0)
	var dasha := DashaAdminAbilities.create_unit(0)
	var memories := YourMemories.create_unit()

	bm.allies = [shoji, arseniy, sara, dasha]
	bm.enemies = [memories]

	var initial_shoji_cd: float = shoji.stats.crit_dmg
	var initial_arseniy_cd: float = arseniy.stats.crit_dmg

	# Симулируем 20 наложений дебаффов подряд на Твои воспоминания (как при игре отрядом Консоли)
	for i in range(20):
		bm.on_debuff_applied_to_enemy(memories, arseniy)

	# 1. Базовые статы союзников НЕ должны мутироваться до 500%+ КУ
	if not is_equal_approx(shoji.stats.crit_dmg, initial_shoji_cd):
		printerr("FAIL: Shoji base stats.crit_dmg corrupted: ", shoji.stats.crit_dmg)
		return false
	if not is_equal_approx(arseniy.stats.crit_dmg, initial_arseniy_cd):
		printerr("FAIL: Arseniy base stats.crit_dmg corrupted: ", arseniy.stats.crit_dmg)
		return false

	# 2. В расчёте урона бонус должен быть ровно +35% КУ (один стак на 2 хода), а не 20 * 35% = +700%
	var res_crit := bm.calc_dmg(arseniy, memories, 1.0, 0.0, true, 0.0, 0.0, false, true, "Basic")
	var res_non_crit := bm.calc_dmg(arseniy, memories, 1.0, 0.0, false, 0.0, 0.0, false, false, "Basic")

	# Для базовой физической атаки Арсения: КУ = initial (0.30) + 0.35 (резонанс) = 0.65
	# Множитель крита должен быть 1.0 + 0.65 = 1.65
	var ratio := float(res_crit.get("damage", 0.0)) / float(res_non_crit.get("damage", 1.0))
	if not is_equal_approx(ratio, 1.65):
		printerr("Expected 1.65 crit multiplier (+35% CD on 30% base CD), got: ", ratio)
		return false

	# 3. Проверяем списание через 2 хода
	shoji.set_meta("level24_crit_skip_tick", false)
	bm._end_turn(shoji)
	if int(shoji.get_meta("level24_crit_turns", 0)) != 1:
		printerr("Expected 1 turn remaining for Shoji")
		return false

	bm._end_turn(shoji)
	if int(shoji.get_meta("level24_crit_turns", 0)) != 0:
		printerr("Expected 0 turns remaining for Shoji")
		return false

	return true

func test_2_level_36_weakness_break_no_infinite_stacking() -> bool:
	var bm := _setup_test_bm()
	bm.battle_mode = "level_36"

	var ally := ShojiSwanAbilities.create_unit(0)
	var enemy := YourMemories.create_unit()
	bm.allies = [ally]
	bm.enemies = [enemy]

	var initial_cd: float = ally.stats.crit_dmg

	# Пробиваем врага 10 раз
	for i in range(10):
		bm.break_enemy_toughness(enemy, ally)

	# 1. Базовый КУ не должен увеличиться
	if not is_equal_approx(ally.stats.crit_dmg, initial_cd):
		printerr("FAIL: Ally base stats.crit_dmg corrupted on level 36: ", ally.stats.crit_dmg)
		return false

	# 2. В расчёте урона бонус должен быть ровно +30% КУ (множитель 1.0 + 0.50 + 0.30 = 1.80)
	var res_crit := bm.calc_dmg(ally, enemy, 1.0, 0.0, true, 0.0, 0.0, false, true, "Basic")
	var res_non_crit := bm.calc_dmg(ally, enemy, 1.0, 0.0, false, 0.0, 0.0, false, false, "Basic")
	var ratio := float(res_crit.get("damage", 0.0)) / float(res_non_crit.get("damage", 1.0))
	if not is_equal_approx(ratio, 1.80):
		printerr("Expected 1.80 crit multiplier (+30% CD), got: ", ratio)
		return false

	# 3. Списание через 2 хода
	ally.set_meta("level36_crit_skip_tick", false)
	bm._end_turn(ally)
	bm._end_turn(ally)
	if int(ally.get_meta("level36_crit_turns", 0)) != 0:
		printerr("Expected 0 turns remaining for level 36 buff")
		return false

	return true

func test_3_kyle_rebel_leader_buff_refresh_safe() -> bool:
	var bm := _setup_test_bm()
	var ally := ShojiSwanAbilities.create_unit(0)
	var kyle := CombatUnit.new()
	kyle.setup_from_template({
		"id": "kyle_rebel_leader",
		"name": "Кайл",
		"element": CombatConstants.Element.QUANTUM,
		"path": CombatConstants.Path.NIHILITY,
		"is_ally": false,
		"stats": {"hp": 100000, "atk": 1000, "def": 500, "spd": 100, "crit_rate": 0.05, "crit_dmg": 0.50},
	})
	bm.allies = [ally]
	bm.enemies = [kyle]

	var initial_cd: float = ally.stats.crit_dmg

	# Вызов дважды подряд не должен складывать +25% дважды
	if not ally.has_meta("kyle_crit_buff_turns") or int(ally.get_meta("kyle_crit_buff_turns", 0)) <= 0:
		ally.stats.crit_dmg += 0.25
	ally.set_meta("kyle_crit_buff_turns", 2)

	# Второй вызов (обновление)
	if not ally.has_meta("kyle_crit_buff_turns") or int(ally.get_meta("kyle_crit_buff_turns", 0)) <= 0:
		ally.stats.crit_dmg += 0.25
	ally.set_meta("kyle_crit_buff_turns", 2)

	if not is_equal_approx(ally.stats.crit_dmg, initial_cd + 0.25):
		printerr("Kyle buff stacked unexpectedly: ", ally.stats.crit_dmg)
		return false

	# Списание через _end_turn
	bm._end_turn(ally)
	bm._end_turn(ally)
	if not is_equal_approx(ally.stats.crit_dmg, initial_cd):
		printerr("Kyle buff not reverted to initial: ", ally.stats.crit_dmg)
		return false

	return true

func test_4_ui_battle_info_provider_shows_level24_and_level36_statuses() -> bool:
	var bm := _setup_test_bm()
	var ally := ShojiSwanAbilities.create_unit(0)
	bm.allies = [ally]

	# Проверяем отображение статуса 24 уровня
	ally.set_meta("level24_crit_turns", 2)
	var statuses24 := BattleInfoProvider.get_statuses_text(ally, bm.allies)
	if not ("Зеркальный резонанс" in statuses24 and "+35%" in statuses24):
		printerr("UI: Level 24 status not found in statuses: ", statuses24)
		return false

	# Проверяем отображение статуса 36 уровня
	ally.set_meta("level36_crit_turns", 2)
	var statuses36 := BattleInfoProvider.get_statuses_text(ally, bm.allies)
	if not ("Кристаллический щит" in statuses36 and "+30%" in statuses36):
		printerr("UI: Level 36 status not found in statuses: ", statuses36)
		return false

	return true
