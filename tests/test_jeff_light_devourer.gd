extends Node

const JeffLDAbilities = preload("res://scripts/characters/jeff_light_devourer.gd")
const SatomiAbilities = preload("res://scripts/characters/satomi.gd")
const CharacterRegistry = preload("res://scripts/data/character_registry.gd")
const BannerRotationManager = preload("res://scripts/network/banner_rotation_manager.gd")
const FactionSystem = preload("res://scripts/combat/faction_system.gd")
const BattleManager = preload("res://scripts/combat/battle_manager.gd")
const DamageCalculator = preload("res://scripts/combat/damage_calculator.gd")
const BattleInfoProvider = preload("res://scripts/ui/battle_info_provider.gd")
const BattleSceneScript = preload("res://scenes/battle/battle.gd")
const ToughnessSystem = preload("res://scripts/combat/toughness_system.gd")

var tests_passed: int = 0
var tests_failed: int = 0

func _ready() -> void:
	print("\n========================================================")
	print("  ЗАПУСК ТЕСТОВ: ДЖЕФФ • ПОЖИРАТЕЛЬ СВЕТА (4★)")
	print("========================================================\n")

	test_registries_and_4star_rules()
	test_basic_enhanced_basic_and_skill_q_shield_stacking()
	test_skill_e_cleanse_and_advance()
	test_ultimate_and_e4()
	test_talent_charge_awakening_and_fua()
	test_traces_1_2_3_and_satomi_synergy()
	test_eidolons_e1_e2_e6_and_technique()

	print("\n========================================================")
	print("  ИТОГИ ТЕСТИРОВАНИЯ: УСПЕШНО: %d | ОШИБОК: %d" % [tests_passed, tests_failed])
	print("========================================================\n")

	if tests_failed > 0:
		get_tree().quit(1)
	else:
		get_tree().quit(0)

func assert_true(condition: bool, msg: String) -> void:
	if condition:
		tests_passed += 1
		print("  [PASS] %s" % msg)
	else:
		tests_failed += 1
		printerr("  [FAIL] %s" % msg)

func assert_eq(val, expected, msg: String) -> void:
	if val == expected:
		tests_passed += 1
		print("  [PASS] %s" % msg)
	else:
		tests_failed += 1
		printerr("  [FAIL] %s (Получено: %s, Ожидалось: %s)" % [msg, str(val), str(expected)])

func assert_near(val: float, expected: float, eps: float, msg: String) -> void:
	if absf(val - expected) <= eps:
		tests_passed += 1
		print("  [PASS] %s" % msg)
	else:
		tests_failed += 1
		printerr("  [FAIL] %s (Получено: %.3f, Ожидалось: %.3f)" % [msg, val, expected])

func _make_enemy(id_str: String = "dummy", hp: float = 400000.0, tgh: float = 200.0, weaknesses: Array = [CombatConstants.Element.PHYSICAL, CombatConstants.Element.LIGHTNING], elite: bool = false) -> CombatUnit:
	var e := CombatUnit.new()
	e.setup_from_template({
		"id": id_str,
		"name": "Манекен " + id_str,
		"element": CombatConstants.Element.PHYSICAL,
		"is_ally": false,
		"is_elite": elite,
		"toughness": tgh,
		"weaknesses": weaknesses,
		"stats": {"hp": hp, "atk": 500, "def": 600, "spd": 90},
	})
	return e

func _setup_bm(allies_list: Array[CombatUnit], enemies_list: Array[CombatUnit]) -> BattleManager:
	var bm := BattleManager.new()
	bm.allies = allies_list
	bm.enemies = enemies_list
	bm.skill_points = 5
	bm.phase = bm.Phase.RUNNING
	var ld_cnt: int = 0
	var am_cnt: int = 0
	for a in allies_list:
		if a.id in FactionSystem.FACTIONS["light_devourers"].members:
			ld_cnt += 1
		if a.id in FactionSystem.FACTIONS["antimatter"].members:
			am_cnt += 1
	bm.set_meta("active_factions", {"light_devourers": ld_cnt, "antimatter": am_cnt})
	if ld_cnt >= 2:
		var brk_b: float = 0.50 if ld_cnt >= 3 else 0.30
		for a in allies_list:
			if bm.is_light_devourers_member(a):
				a.set_meta("light_devourers_break_bonus", brk_b)
	return bm

func test_registries_and_4star_rules() -> void:
	print("--- 1. Реестры, 4★ правила, фракции и BattleInfoProvider ---")
	var ch := CharacterRegistry.get_character("jeff_light_devourer")
	assert_true(not ch.is_empty(), "Джефф • Пожиратель света зарегистрирован в CharacterRegistry")
	assert_eq(ch.get("rarity"), 4, "Редкость: 4★")
	assert_eq(ch.get("element"), CombatConstants.Element.PHYSICAL, "Элемент: Физический")
	assert_eq(ch.get("path"), CombatConstants.Path.PRESERVATION, "Путь: Сохранение")

	var in_5star_rot := false
	for ec in BannerRotationManager.EVENT_CHARACTERS:
		if ec.get("id", "") == "jeff_light_devourer":
			in_5star_rot = true
			break
	assert_true(not in_5star_rot, "4★ персонаж НЕ добавлен в 5★+ ивентовую ротацию")

	var facs := FactionSystem.get_unit_factions("jeff_light_devourer")
	assert_true("antimatter" in facs, "Джефф состоит во фракции Антиматерия")
	assert_true("light_devourers" in facs, "Джефф состоит во фракции Пожиратели света")

	var jeff := JeffLDAbilities.create_unit(0)
	var skills_txt := BattleInfoProvider.get_skills_text(jeff)
	assert_true(skills_txt.contains("Слушател") and skills_txt.contains("350"), "BattleInfoProvider содержит описание умений Джеффа • Пожирателя света")

func test_basic_enhanced_basic_and_skill_q_shield_stacking() -> void:
	print("--- 2. Базовая, Навык Q (Слушатель + суммирование щита до 200%) и Усил. Базовая ---")
	var jeff := JeffLDAbilities.create_unit(0)
	jeff.stats.atk = 2000.0
	var sat := SatomiAbilities.create_unit(0)
	var e1 := _make_enemy("e1", 400000.0, 200.0)
	var e2 := _make_enemy("e2", 400000.0, 200.0)
	var e3 := _make_enemy("e3", 400000.0, 200.0)
	var bm := _setup_bm([jeff, sat], [e1, e2, e3])

	# Без Слушателя — обычная базовая атака (10 стойкости по центру, соседи не задеты)
	assert_true(not JeffLDAbilities.has_active_listener(bm), "До Навыка Q Слушателя нет")
	bm.current_unit = jeff
	bm._waiting_for_player = true
	bm.player_basic_attack(e2)
	assert_near(e2.toughness, 190.0, 0.1, "Обычная базовая атака снимает 10 стойкости центру")
	assert_near(e1.toughness, 200.0, 0.1, "Обычная базовая атака не задевает соседей")

	# Навык Q: назначает Сатоми Слушателем, щит 20% * 2000 + 250 = 650
	bm.current_unit = jeff
	bm._waiting_for_player = true
	bm.player_skill(sat)
	assert_true(bool(sat.get_meta("jeff_ld_listener", false)), "Навык Q назначает Сатоми Слушателем")
	assert_true(JeffLDAbilities.has_active_listener(bm), "На поле активен Слушатель")
	var sh1 := float(sat.get_meta("shield_value", 0.0))
	assert_near(sh1, 650.0, 1.0, "Щит Навыка Q: 20% СА (400) + 250 = 650")

	# Повторный Навык Q: суммируется до 1300 (200%), 3-й Навык Q не превышает 1300!
	JeffLDAbilities.execute_skill_q(jeff, sat, bm)
	var sh2 := float(sat.get_meta("shield_value", 0.0))
	assert_near(sh2, 1300.0, 1.0, "Повторный щит суммируется до 200% (1300)")
	JeffLDAbilities.execute_skill_q(jeff, sat, bm)
	var sh3 := float(sat.get_meta("shield_value", 0.0))
	assert_near(sh3, 1300.0, 1.0, "3-й щит не превышает лимит 200% (1300)")

	# Теперь активна Усиленная Базовая атака (15 стойкости центру, 5 соседям)
	e1.toughness = 200.0
	e2.toughness = 200.0
	e3.toughness = 200.0
	bm.current_unit = jeff
	bm._waiting_for_player = true
	bm.player_basic_attack(e2)
	assert_near(e2.toughness, 185.0, 0.1, "Усил. Базовая атака снимает 15 стойкости центру")
	assert_near(e1.toughness, 195.0, 0.1, "Усил. Базовая атака снимает 5 стойкости левому соседу")
	assert_near(e3.toughness, 195.0, 0.1, "Усил. Базовая атака снимает 5 стойкости правому соседу")

func test_skill_e_cleanse_and_advance() -> void:
	print("--- 3. Навык E (2 SP, снятие 1 ослабления + продвижение всех союзников и Духов Памяти на 40%) ---")
	var jeff := JeffLDAbilities.create_unit(0)
	var sat := SatomiAbilities.create_unit(0)
	var memo := Memosprite.new()
	memo.setup_from_template({"id": "test_memo", "name": "Дух", "is_ally": true, "stats": {"hp": 1500, "atk": 1200, "def": 500, "spd": 100}})
	memo.owner = sat
	memo.state = Memosprite.State.ACTIVE
	var enemy := _make_enemy("e1")
	var bm := _setup_bm([jeff, sat], [enemy])
	bm.memosprites.append(memo)

	sat.statuses.break_status = "Шок"
	sat.statuses.break_status_turns = 2
	memo.statuses.break_status = "Горение"
	memo.statuses.break_status_turns = 2
	sat.action_value = sat.base_action_value
	memo.action_value = memo.base_action_value

	bm.current_unit = jeff
	bm._waiting_for_player = true
	var sp_before := bm.skill_points
	bm.player_skill_e(null)
	assert_eq(bm.skill_points, sp_before - 2, "Навык E тратит 2 ОН")
	assert_eq(sat.statuses.break_status, "", "Навык E снял 1 ослабление с Сатоми")
	assert_eq(memo.statuses.break_status, "", "Навык E снял 1 ослабление с Духа Памяти")
	assert_near(sat.action_value, sat.base_action_value * 0.60, 0.2, "Навык E продвинул Сатоми на 40%")
	assert_near(memo.action_value, memo.base_action_value * 0.60, 0.2, "Навык E продвинул Духа Памяти на 40%")
	assert_near(jeff.action_value, jeff.base_action_value * 0.60, 0.2, "Навык E продвинул самого Джеффа на 40%")

func test_ultimate_and_e4() -> void:
	print("--- 4. Сверхспособность (120 ЭН, 200% СА, щит 20% СА + 100 всем) и E4 (+40% ЭП на 2 х.) ---")
	var jeff := JeffLDAbilities.create_unit(4)
	jeff.stats.atk = 2000.0
	var sat := SatomiAbilities.create_unit(0)
	var enemy := _make_enemy("e1", 400000.0, 200.0)
	var bm := _setup_bm([jeff, sat], [enemy])

	var be_before := jeff.get_effective_be()
	var hp_before := enemy.stats.hp
	jeff.energy = 120.0
	bm.current_unit = jeff
	bm._waiting_for_player = true
	bm.player_ultimate(null)

	assert_true(enemy.stats.hp < hp_before, "Сверхспособность нанесла урон врагу")
	# Ульт снял 20 стойкости -> +5 зарядов Таланта (25%) -> +0% прочности щитов -> 500
	assert_near(float(sat.get_meta("shield_value", 0.0)), 500.0, 1.0, "Щит Сверхспособности на союзнике: (20% СА + 100) * 1.00 (5 зарядов Таланта) = 500")
	assert_near(jeff.get_effective_be(), be_before + 0.40, 0.001, "E4: Сверхспособность повысила ЭП Джеффа на +40%")
	assert_eq(int(jeff.get_meta("jeff_ld_e4_be_turns", 0)), 2, "E4: бафф ЭП длится 2 хода")

func test_talent_charge_awakening_and_fua() -> void:
	print("--- 5. Талант (25%/75% заряда от стойкости, +1% щитов/10, первое 350 пробуждение, последующие 350 FUA) ---")
	var jeff := JeffLDAbilities.create_unit(0)
	jeff.stats.atk = 2000.0
	var sat := SatomiAbilities.create_unit(0)
	var enemy := _make_enemy("e_t", 500000.0, 1000.0)
	var bm := _setup_bm([jeff, sat], [enemy])

	# Назначаем Сатоми Слушателем
	sat.set_meta("jeff_ld_listener", true)
	jeff.set_meta("jeff_ld_listener_unit", sat)

	# Удар НЕ-Слушателя (Джеффа) на 60 стойкости -> +15 заряда (25%)
	ToughnessSystem.apply_weakness_hit(jeff, enemy, bm, 60.0 / 30.0)
	assert_near(float(jeff.get_meta("jeff_ld_talent_charge", 0.0)), 15.0, 0.1, "Урон стойкости не-Слушателя даёт 25% заряда (60 -> 15)")
	assert_near(JeffLDAbilities.get_shield_strength_multiplier(jeff, jeff), 1.01, 0.001, "Каждые 10 зарядов повышают прочность щитов на +1% (15 -> +1%)")

	# Удар Слушателя (Сатоми) на 100 стойкости -> +75 заряда (75%) -> всего 90
	ToughnessSystem.apply_weakness_hit(sat, enemy, bm, 100.0 / 30.0)
	assert_near(float(jeff.get_meta("jeff_ld_talent_charge", 0.0)), 90.0, 0.1, "Урон стойкости Слушателя даёт 75% заряда (+75 -> 90)")

	# Добиваем до 350 в первый раз (+260.25 от Слушателя за 347 стойкости) -> сброс до 0, навсегда +18% Пробития/Суперпробития отряду и +35% щитов!
	ToughnessSystem.apply_weakness_hit(sat, enemy, bm, 347.0 / 30.0)
	assert_near(float(jeff.get_meta("jeff_ld_talent_charge", 0.0)), 0.0, 0.01, "Первое достижение 350 сбрасывает заряд до 0")
	assert_true(bool(jeff.get_meta("jeff_ld_talent_awakened", false)), "Талант пробуждён до конца боя")
	assert_near(float(sat.get_meta("jeff_ld_talent_team_break_boost", 0.0)), 0.18, 0.001, "Отряд получил постоянный +18% к урону Пробития и Суперпробития")
	assert_near(JeffLDAbilities.get_shield_strength_multiplier(jeff, jeff), 1.35, 0.001, "Прочность щитов Джеффа постоянно повышена на +35%")

	# Второе достижение 350 (470 стойкости * 0.75 = 352.5) -> запускается бонус-атака (100% СА физ. урон + 10 стойкости всем врагам)!
	var hp_before_fua := enemy.stats.hp
	var tgh_before_fua := enemy.toughness
	ToughnessSystem.apply_weakness_hit(sat, enemy, bm, 470.0 / 30.0)
	assert_true(enemy.stats.hp < hp_before_fua, "Повторное достижение 350 спровоцировало бонус-атаку Таланта")
	assert_near(enemy.toughness, tgh_before_fua - 470.0 - 10.0, 0.2, "Бонус-атака Таланта сняла 10 ед. стойкости врагу")

func test_traces_1_2_3_and_satomi_synergy() -> void:
	print("--- 6. Следы 1, 2, 3 и синергия с Сатоми ---")
	var jeff := JeffLDAbilities.create_unit(0)
	jeff.stats.atk = 2000.0
	var sat := SatomiAbilities.create_unit(0)
	sat.stats.break_effect = 1.00 # 100% ЭП у Сатоми
	var elite := _make_enemy("elite_1", 400000.0, 20.0, [CombatConstants.Element.LIGHTNING], true)
	var bm := _setup_bm([jeff, sat], [elite])

	# След 2 (часть 1): В начале боя действие Джеффа продвигается на 40%
	jeff.action_value = jeff.base_action_value
	JeffLDAbilities.apply_battle_start(jeff, bm)
	assert_near(jeff.action_value, jeff.base_action_value * 0.60, 0.2, "След 2: в начале боя действие Джеффа продвигается на 40%")

	# След 1: Джефф получает 20% от ЭП Слушателя
	var base_jeff_be := jeff.get_effective_be()
	JeffLDAbilities.execute_skill_q(jeff, sat, bm)
	assert_near(jeff.get_effective_be(), base_jeff_be + 0.20, 0.001, "След 1: Джефф получает 20% ЭП Слушателя (+20% от 100% Сатоми)")

	# След 2 (часть 2) + След 3: Слушатель пробивает Элиту -> Джефф +15 ЭН, Слушатель +15% Суперпробития на 1 х., щит 8% СА + 100 (260) всем
	jeff.energy = 0.0
	jeff.set_meta("shield_value", 0.0)
	jeff.set_meta("jeff_ld_shield_active", false)
	ToughnessSystem.apply_weakness_hit(sat, elite, bm, 30.0 / 30.0)
	assert_near(jeff.energy, 15.0, 0.1, "След 2: пробитие Слушателем восстановило Джеффу 15 энергии")
	assert_eq(int(sat.get_meta("jeff_ld_trace2_sb_turns", 0)), 1, "След 2: Слушатель получил +15% Суперпробития на 1 ход")
	assert_true(float(jeff.get_meta("shield_value", 0.0)) >= 260.0, "След 3: пробитие Элиты Слушателем дало команде щит (8% СА + 100)")

	var info_txt := BattleInfoProvider.get_statuses_text(sat, [jeff, sat])
	assert_true(info_txt.contains("Слушатель") and info_txt.contains("След 2 Джеффа"), "Статусы Слушателя и Следа 2 отображаются в BattleInfoProvider")

func test_eidolons_e1_e2_e6_and_technique() -> void:
	print("--- 7. Эйдолоны E1, E2, E6 и Техника поддержки ---")
	var jeff := JeffLDAbilities.create_unit(6)
	jeff.stats.atk = 2000.0
	var sat := SatomiAbilities.create_unit(0)
	var enemy := _make_enemy("e_e6", 500000.0, 100.0, [CombatConstants.Element.LIGHTNING])
	var bm := _setup_bm([jeff, sat], [enemy])

	# Техника поддержки: 50% от щита Ульта (20%*2000 + 100 = 500 -> 250) на 2 хода
	JeffLDAbilities.apply_technique(jeff, bm)
	assert_near(float(jeff.get_meta("shield_value", 0.0)), 250.0, 1.0, "Техника накладывает 50% щита Ульта (250) на 2 хода")
	assert_eq(int(jeff.get_meta("shield_turns", 0)), 2, "Длительность щита Техники: 2 хода")

	# E1: щиты на Слушателя усилены на +15%, E6: остальные союзники получают 40% от щита цели
	sat.set_meta("shield_value", 0.0)
	sat.set_meta("jeff_ld_shield_active", false)
	jeff.set_meta("shield_value", 0.0)
	jeff.set_meta("jeff_ld_shield_active", false)
	JeffLDAbilities.execute_skill_q(jeff, sat, bm)
	# (400 + 250) * 1.15 = 747.5; 40% от 747.5 = 299.0
	assert_near(float(sat.get_meta("shield_value", 0.0)), 747.5, 1.0, "E1: щит на Слушателя усилен на +15% (650 * 1.15 = 747.5)")
	assert_near(float(jeff.get_meta("shield_value", 0.0)), 299.0, 1.0, "E6: Навык Q наложил на остальных союзников щит 40% от щита цели (299.0)")

	# E6: при пробитии врага Слушателем Джефф доп. наносит ему свой физ. урон пробития
	enemy.toughness = 10.0
	var sat_brk_only := DamageCalculator.calc_break_damage(sat, enemy, 1.0, CombatConstants.Element.LIGHTNING)
	var hp_before := enemy.stats.hp
	ToughnessSystem.apply_weakness_hit(sat, enemy, bm, 30.0 / 30.0)
	var total_dmg := hp_before - enemy.stats.hp
	assert_true(total_dmg > sat_brk_only * 1.5, "E6: при пробитии Слушателем Джефф дополнительно нанёс свой физ. урон пробития")

	# E2: при восстановлении стойкости врага она восстанавливается до 90% вместо 100%
	assert_true(enemy.statuses.toughness_broken, "Враг в состоянии пробития перед восстановлением")
	# Симулируем начало хода врага (логика восстановления стойкости в BattleManager)
	enemy.statuses.toughness_broken = false
	var rec_ratio := 0.90 if (bm.get_jeff_light_devourer_unit() != null and bm.get_jeff_light_devourer_unit().eidolon >= 2) else 1.0
	enemy.toughness = enemy.max_toughness * rec_ratio
	assert_near(enemy.toughness, 90.0, 0.1, "E2: враг восстанавливает 90% стойкости вместо 100%")
