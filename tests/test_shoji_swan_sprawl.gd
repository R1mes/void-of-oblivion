extends Node

func _ready() -> void:
	print("\n========================================================")
	print("  ЗАПУСК ТЕСТОВ: СЁДЗИ • ЛЕБЕДИНОЕ ОЗЕРО (ВИРУС, РАЗРАСТАНИЕ И КРИТ ВЕКТОРОВ)")
	print("========================================================\n")
	
	var passed := 0
	var failed := 0

	var tests := [
		"test_1_shoji_swan_creation_and_stance_assignment",
		"test_2_enemy_binary_vulnerability_in_virus_stance",
		"test_3_sprawl_initial_damage_penalty",
		"test_4_sprawl_turn_progression",
		"test_5_sprawl_boost_at_cap",
		"test_6_ui_battle_info_provider_tooltips",
		"test_7_binary_damage_crit_penalty",
		"test_8_vector_and_binary_crit_descriptions",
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

func _create_dummy_enemy() -> CombatUnit:
	var unit := CombatUnit.new()
	unit.setup_from_template({
		"id": "dummy_enemy",
		"name": "Тестовый манекен",
		"element": CombatConstants.Element.PHYSICAL,
		"path": CombatConstants.Path.DESTRUCTION,
		"is_ally": false,
		"eidolon": 0,
		"max_energy": 100.0,
		"stats": {
			"hp": 50000,
			"atk": 500,
			"def": 0,
			"spd": 100,
			"crit_rate": 0.05,
			"crit_dmg": 0.50,
			"effect_hit_rate": 0.00,
			"break_effect": 0.00,
			"weakness_efficiency": 0.00,
		},
	})
	return unit

func _create_dummy_ally() -> CombatUnit:
	var unit := CombatUnit.new()
	unit.setup_from_template({
		"id": "dummy_ally",
		"name": "Тестовый союзник",
		"element": CombatConstants.Element.WIND,
		"path": CombatConstants.Path.HARMONY,
		"is_ally": true,
		"eidolon": 0,
		"max_energy": 100.0,
		"stats": {
			"hp": 3000,
			"atk": 1000,
			"def": 500,
			"spd": 100,
			"crit_rate": 0.05,
			"crit_dmg": 0.50,
			"effect_hit_rate": 0.00,
			"break_effect": 0.00,
			"weakness_efficiency": 0.00,
		},
	})
	return unit

func test_1_shoji_swan_creation_and_stance_assignment() -> bool:
	var bm := _setup_test_bm()
	var shoji := ShojiSwanAbilities.create_unit(0)
	var dummy := _create_dummy_ally()

	# Слот 1 -> Стойка «Вирус» и статус «Разрастание» (-50%)
	bm.allies = [shoji, dummy]
	ShojiSwanAbilities.apply_traces(shoji, bm)
	if shoji.get_meta("shoji_swan_stance", "") != "virus":
		printerr("Expected virus stance in slot 1")
		return false
	if not shoji.has_meta("shoji_swan_sprawl"):
		printerr("Expected shoji_swan_sprawl meta in slot 1")
		return false
	if not is_equal_approx(float(shoji.get_meta("shoji_swan_sprawl", 0.0)), -0.50):
		printerr("Expected shoji_swan_sprawl == -0.50, got: ", shoji.get_meta("shoji_swan_sprawl"))
		return false

	# Слот 2 -> Стойка «Танец» и отсутствие «Разрастания»
	bm.allies = [dummy, shoji]
	ShojiSwanAbilities.apply_traces(shoji, bm)
	if shoji.get_meta("shoji_swan_stance", "") != "dance":
		printerr("Expected dance stance in slot 2")
		return false
	if shoji.has_meta("shoji_swan_sprawl"):
		printerr("Expected no shoji_swan_sprawl meta in dance stance")
		return false

	return true

func test_2_enemy_binary_vulnerability_in_virus_stance() -> bool:
	var bm := _setup_test_bm()
	var shoji := ShojiSwanAbilities.create_unit(0)
	var dummy := _create_dummy_ally()
	var enemy := _create_dummy_enemy()
	bm.allies = [shoji, dummy]
	bm.enemies = [enemy]
	ShojiSwanAbilities.apply_traces(shoji, bm)

	# Союзник наносит Бинарный урон: при живой Сёдзи в Вирусе враг имеет +40% уязвимости
	dummy.set_meta("is_binary_attack", true)
	var res_with_shoji := bm.calc_dmg(dummy, enemy, 1.0, 0.0, false, 0.0, 0.0, false, false, "Binary")
	var dmg_with_shoji := float(res_with_shoji.get("damage", 0.0))

	# Без присутствия Сёдзи в Вирусе (Сёдзи повержена)
	shoji.stats.hp = 0.0
	var res_no_shoji := bm.calc_dmg(dummy, enemy, 1.0, 0.0, false, 0.0, 0.0, false, false, "Binary")
	var dmg_no_shoji := float(res_no_shoji.get("damage", 0.0))

	# Уязвимость без Сёдзи = 1.0; с Сёдзи в Вирусе = 1.40 (+40%)
	var ratio := dmg_with_shoji / dmg_no_shoji
	if not is_equal_approx(ratio, 1.40):
		printerr("Expected 1.40 vulnerability ratio, got: ", ratio)
		return false

	return true

func test_3_sprawl_initial_damage_penalty() -> bool:
	var bm := _setup_test_bm()
	var shoji := ShojiSwanAbilities.create_unit(0)
	var enemy := _create_dummy_enemy()
	bm.allies = [shoji]
	bm.enemies = [enemy]
	ShojiSwanAbilities.apply_traces(shoji, bm)

	# При старте sprawl = -0.50
	var res_sprawl := bm.calc_dmg(shoji, enemy, 1.0, 0.0, false, 0.0, 0.0, false, false, "Binary")
	var dmg_with_penalty := float(res_sprawl.get("damage", 0.0))

	# Без Разрастания (sprawl = 0.0)
	shoji.set_meta("shoji_swan_sprawl", 0.0)
	var res_neutral := bm.calc_dmg(shoji, enemy, 1.0, 0.0, false, 0.0, 0.0, false, false, "Binary")
	var dmg_neutral := float(res_neutral.get("damage", 0.0))

	var ratio := dmg_with_penalty / dmg_neutral
	if not is_equal_approx(ratio, 0.50):
		printerr("Expected 0.50 damage ratio (50% penalty), got: ", ratio)
		return false

	return true

func test_4_sprawl_turn_progression() -> bool:
	var bm := _setup_test_bm()
	var shoji := ShojiSwanAbilities.create_unit(0)
	var dummy := _create_dummy_ally()
	bm.allies = [shoji, dummy]
	ShojiSwanAbilities.apply_traces(shoji, bm)

	# Старт: -0.50
	if not is_equal_approx(float(shoji.get_meta("shoji_swan_sprawl")), -0.50):
		printerr("Step 0 failed: expected -0.50")
		return false

	# Ход 1 завершён -> -0.35
	bm._end_turn(shoji)
	var s1 := float(shoji.get_meta("shoji_swan_sprawl"))
	if not is_equal_approx(s1, -0.35):
		printerr("Step 1 failed: expected -0.35, got: ", s1)
		return false

	# Ход 2 завершён -> -0.20
	bm._end_turn(shoji)
	var s2 := float(shoji.get_meta("shoji_swan_sprawl"))
	if not is_equal_approx(s2, -0.20):
		printerr("Step 2 failed: expected -0.20, got: ", s2)
		return false

	# Ход 3 завершён -> -0.05
	bm._end_turn(shoji)
	var s3 := float(shoji.get_meta("shoji_swan_sprawl"))
	if not is_equal_approx(s3, -0.05):
		printerr("Step 3 failed: expected -0.05, got: ", s3)
		return false

	# Ход 4 завершён -> +0.10 (cap)
	bm._end_turn(shoji)
	var s4 := float(shoji.get_meta("shoji_swan_sprawl"))
	if not is_equal_approx(s4, 0.10):
		printerr("Step 4 failed: expected 0.10, got: ", s4)
		return false

	# Ход 5 завершён -> остаётся +0.10
	bm._end_turn(shoji)
	var s5 := float(shoji.get_meta("shoji_swan_sprawl"))
	if not is_equal_approx(s5, 0.10):
		printerr("Step 5 failed: expected cap 0.10, got: ", s5)
		return false

	# Ход другого персонажа не должен влиять на Разрастание Сёдзи
	bm._end_turn(dummy)
	var s_dummy := float(shoji.get_meta("shoji_swan_sprawl"))
	if not is_equal_approx(s_dummy, 0.10):
		printerr("Dummy turn affected Shoji sprawl")
		return false

	return true

func test_5_sprawl_boost_at_cap() -> bool:
	var bm := _setup_test_bm()
	var shoji := ShojiSwanAbilities.create_unit(0)
	var enemy := _create_dummy_enemy()
	bm.allies = [shoji]
	bm.enemies = [enemy]
	ShojiSwanAbilities.apply_traces(shoji, bm)

	# Ставим Разрастание на +0.10
	shoji.set_meta("shoji_swan_sprawl", 0.10)
	var res_boosted := bm.calc_dmg(shoji, enemy, 1.0, 0.0, false, 0.0, 0.0, false, false, "Binary")
	var dmg_boosted := float(res_boosted.get("damage", 0.0))

	# Сравниваем с 0.0
	shoji.set_meta("shoji_swan_sprawl", 0.0)
	var res_neutral := bm.calc_dmg(shoji, enemy, 1.0, 0.0, false, 0.0, 0.0, false, false, "Binary")
	var dmg_neutral := float(res_neutral.get("damage", 0.0))

	var ratio := dmg_boosted / dmg_neutral
	if not is_equal_approx(ratio, 1.10):
		printerr("Expected 1.10 damage ratio (+10% boost), got: ", ratio)
		return false

	return true

func test_6_ui_battle_info_provider_tooltips() -> bool:
	var bm := _setup_test_bm()
	var shoji := ShojiSwanAbilities.create_unit(0)
	bm.allies = [shoji]
	ShojiSwanAbilities.apply_traces(shoji, bm)

	var statuses_text := BattleInfoProvider.get_statuses_text(shoji, bm.allies)
	if not ("Разрастание" in statuses_text and "50%" in statuses_text):
		printerr("UI: Sprawl penalty tooltip not found in statuses: ", statuses_text)
		return false
	if not ("Вирус" in statuses_text and "+40%" in statuses_text):
		printerr("UI: Virus 40% vulnerability tooltip not found in statuses: ", statuses_text)
		return false

	# Проверяем тултип при макс. усилении +10%
	shoji.set_meta("shoji_swan_sprawl", 0.10)
	var statuses_boost := BattleInfoProvider.get_statuses_text(shoji, bm.allies)
	if not ("Разрастание" in statuses_boost and "+10%" in statuses_boost):
		printerr("UI: Sprawl +10% boost tooltip not found in statuses: ", statuses_boost)
		return false

	# Проверяем описание умений в _shoji_swan_skills
	var skills_desc := BattleInfoProvider._shoji_swan_skills(0)
	if not ("Разрастание" in skills_desc):
		printerr("UI: Skills desc does not mention Разрастание")
		return false
	if not ("+40%" in skills_desc):
		printerr("UI: Skills desc does not mention +40%")
		return false

	return true

func test_7_binary_damage_crit_penalty() -> bool:
	var bm := _setup_test_bm()
	var attacker := _create_dummy_ally()
	var enemy := _create_dummy_enemy()
	bm.allies = [attacker]
	bm.enemies = [enemy]

	# 1. Базовый КУ 50% (0.50)
	attacker.stats.crit_dmg = 0.50

	# Не-критический Бинарный урон
	var res_bin_non_crit := bm.calc_dmg(attacker, enemy, 1.0, 0.0, false, 0.0, 0.0, false, false, "Binary")
	var dmg_bin_base := float(res_bin_non_crit.get("damage", 0.0))

	# Критический Бинарный урон: должен дать +25% урона (множитель 1.25), т.к. 50% от 50% = 25%
	var res_bin_crit := bm.calc_dmg(attacker, enemy, 1.0, 0.0, true, 0.0, 0.0, false, true, "Binary")
	var dmg_bin_crit := float(res_bin_crit.get("damage", 0.0))

	var ratio_50 := dmg_bin_crit / dmg_bin_base
	if not is_equal_approx(ratio_50, 1.25):
		printerr("Expected 1.25 binary crit multiplier with 50% CD, got: ", ratio_50)
		return false

	# 2. Повышенный КУ 100% (1.00)
	attacker.stats.crit_dmg = 1.00
	var res_bin_crit_100 := bm.calc_dmg(attacker, enemy, 1.0, 0.0, true, 0.0, 0.0, false, true, "Binary")
	var dmg_bin_crit_100 := float(res_bin_crit_100.get("damage", 0.0))

	# При 100% КУ бонус должен быть +50% (множитель 1.50)
	var ratio_100 := dmg_bin_crit_100 / dmg_bin_base
	if not is_equal_approx(ratio_100, 1.50):
		printerr("Expected 1.50 binary crit multiplier with 100% CD, got: ", ratio_100)
		return false

	# 3. Обычная не-бинарная атака: Крит не должен резаться на 50%
	attacker.stats.crit_dmg = 0.50
	var res_norm_non_crit := bm.calc_dmg(attacker, enemy, 1.0, 0.0, false, 0.0, 0.0, false, false, "Basic")
	var res_norm_crit := bm.calc_dmg(attacker, enemy, 1.0, 0.0, true, 0.0, 0.0, false, true, "Basic")
	var norm_ratio := float(res_norm_crit.get("damage", 0.0)) / float(res_norm_non_crit.get("damage", 1.0))
	if not is_equal_approx(norm_ratio, 1.50):
		printerr("Expected 1.50 normal crit multiplier with 50% CD, got: ", norm_ratio)
		return false

	return true

func test_8_vector_and_binary_crit_descriptions() -> bool:
	var desc_isaac := BattleInfoProvider._isaac_admin_skills(0)
	if not ("критический урон снижен на 50%" in desc_isaac):
		printerr("Isaac skills desc missing crit reduction note")
		return false

	var desc_sara := BattleInfoProvider._sara_admin_skills(0)
	if not ("критический урон снижен на 50%" in desc_sara):
		printerr("Sara skills desc missing crit reduction note")
		return false

	var desc_arseniy := BattleInfoProvider._arseniy_admin_skills(0)
	if not ("критический урон снижен на 50%" in desc_arseniy):
		printerr("Arseniy skills desc missing crit reduction note")
		return false

	var desc_dasha := BattleInfoProvider._dasha_admin_skills(0)
	if not ("критический урон снижен на 50%" in desc_dasha):
		printerr("Dasha skills desc missing crit reduction note")
		return false

	return true
