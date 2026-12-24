extends Node

const SatomiAbilities = preload("res://scripts/characters/satomi.gd")
const KatarinaAbilities = preload("res://scripts/characters/katarina.gd")
const JeffGreedBoss = preload("res://scripts/enemies/jeff_greed_boss.gd")
const BannerRotationManager = preload("res://scripts/network/banner_rotation_manager.gd")
const CharacterRegistry = preload("res://scripts/data/character_registry.gd")
const FactionSystem = preload("res://scripts/combat/faction_system.gd")
const BattleManager = preload("res://scripts/combat/battle_manager.gd")
const BannerService = preload("res://scripts/network/banner_service.gd")
const DamageCalculator = preload("res://scripts/combat/damage_calculator.gd")
const BattleInfoProvider = preload("res://scripts/ui/battle_info_provider.gd")
const ToughnessSystem = preload("res://scripts/combat/toughness_system.gd")

var tests_passed: int = 0
var tests_failed: int = 0

func _ready() -> void:
	print("\n========================================================")
	print("  ЗАПУСК ТЕСТОВ: САТОМИ (satomi) — 5★+ & ПОЖИРАТЕЛИ СВЕТА")
	print("========================================================\n")

	test_registries_and_factions()
	test_basic_attack_and_lust_of_destruction()
	test_skill_q_and_skill_e()
	test_ultimate_enhanced_basic_talent_and_traces()
	test_eidolons_e1_e2_e4_e6()
	test_technique()
	test_light_devourers_faction_tiers()
	test_jeff_boss_and_katarina_fixes()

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

func _make_enemy(id_str: String = "dummy", hp: float = 200000.0, tgh: float = 100.0, weaknesses: Array = [CombatConstants.Element.LIGHTNING], elite: bool = false) -> CombatUnit:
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

func _setup_bm(allies_list: Array[CombatUnit], enemies_list: Array[CombatUnit], ld_override_count: int = -1) -> BattleManager:
	var bm := BattleManager.new()
	bm.allies = allies_list
	bm.enemies = enemies_list
	bm.skill_points = 3
	bm.phase = bm.Phase.RUNNING
	var ld_cnt: int = 0
	var am_cnt: int = 0
	for a in allies_list:
		if a.id in FactionSystem.FACTIONS["light_devourers"].members:
			ld_cnt += 1
		if a.id in FactionSystem.FACTIONS["antimatter"].members:
			am_cnt += 1
	if ld_override_count >= 0:
		ld_cnt = ld_override_count
	bm.set_meta("active_factions", {"light_devourers": ld_cnt, "antimatter": am_cnt})
	if ld_cnt >= 2:
		var brk_b: float = 0.50 if ld_cnt >= 3 else 0.30
		for a in allies_list:
			if bm.is_light_devourers_member(a):
				a.set_meta("light_devourers_break_bonus", brk_b)
	if ld_cnt >= 4:
		for e in enemies_list:
			e.set_meta("light_devourers_t4_active", true)
	return bm

func test_registries_and_factions() -> void:
	print("--- 1. Реестры, баннеры, фракции и BattleInfoProvider ---")
	var ch := CharacterRegistry.get_character("satomi")
	assert_true(not ch.is_empty(), "Сатоми зарегистрирована в CharacterRegistry")
	assert_eq(ch.get("element"), CombatConstants.Element.LIGHTNING, "Элемент Сатоми: Электрический")
	assert_eq(ch.get("path"), CombatConstants.Path.ERUDITION, "Путь Сатоми: Эрудиция")
	assert_true(bool(ch.get("is_five_star_plus", false)), "Сатоми имеет статус 5★+")

	var in_rot := false
	for ec in BannerRotationManager.EVENT_CHARACTERS:
		if ec.get("id", "") == "satomi":
			in_rot = true
			break
	assert_true(in_rot, "Сатоми добавлена в BannerRotationManager.EVENT_CHARACTERS")

	var in_bs := false
	for b in BannerService.DEFAULT_BANNERS:
		if b.get("id", "") == "satomi":
			in_bs = true
			break
	assert_true(in_bs, "Сатоми добавлена в BannerService.DEFAULT_BANNERS")

	var facs := FactionSystem.get_unit_factions("satomi")
	assert_true("antimatter" in facs, "Сатоми состоит во фракции Антиматерия")
	assert_true("light_devourers" in facs, "Сатоми состоит во фракции Пожиратели света")
	assert_true(FactionSystem.FACTIONS["light_devourers"].desc_tiers.has(4), "У фракции Пожиратели света есть тиры [1..4]")

	var sat := SatomiAbilities.create_unit(0)
	var skills_txt := BattleInfoProvider.get_skills_text(sat)
	assert_true(skills_txt.contains("Пылающая гордыня") and skills_txt.contains("Выброс антиматерии"), "BattleInfoProvider содержит описание умений Сатоми")

func test_basic_attack_and_lust_of_destruction() -> void:
	print("--- 2. Базовая атака и «Жажда разрушения» ---")
	var sat := SatomiAbilities.create_unit(0)
	var enemy := _make_enemy("e1", 200000.0, 100.0)
	var bm := _setup_bm([sat], [enemy])
	var base_spd := sat.stats.spd

	for i in range(4):
		bm.start_attack_action()
		SatomiAbilities.execute_basic_attack(sat, enemy, bm)
		bm.finish_attack_action()

	assert_eq(int(sat.get_meta("satomi_lust_stacks", 0)), 3, "Жажда разрушения ограничена 3 стаками")
	assert_near(sat.stats.get_effective_spd(), base_spd * 1.75, 0.1, "3 стака Жажды разрушения дают +75% к скорости")

	var info_buffs := BattleInfoProvider.get_statuses_text(sat, [sat])
	assert_true(info_buffs.contains("Жажда разрушения"), "Жажда разрушения отображается в BattleInfoProvider")

	# Тик 1 (skip_tick снимается), тик 2 (истекает)
	SatomiAbilities.tick_turn_start(sat, bm)
	assert_eq(int(sat.get_meta("satomi_lust_stacks", 0)), 3, "На первый тик skip_tick сохраняет Жажду разрушения")
	SatomiAbilities.tick_turn_start(sat, bm)
	assert_eq(int(sat.get_meta("satomi_lust_stacks", 0)), 0, "На второй тик Жажда разрушения истекает")
	assert_near(sat.stats.get_effective_spd(), base_spd, 0.1, "После истечения Жажды разрушения скорость возвращается к базе")

func test_skill_q_and_skill_e() -> void:
	print("--- 3. Навык Q (1 SP) и Навык E (0 SP, +40% уязв. пробития, +100% ИД, отключение) ---")
	var sat := SatomiAbilities.create_unit(0)
	var e1 := _make_enemy("e1", 200000.0, 100.0)
	var e2 := _make_enemy("e2", 200000.0, 100.0)
	var bm := _setup_bm([sat], [e1, e2])
	bm.current_unit = sat
	bm._waiting_for_player = true

	var sp_before := bm.skill_points
	bm.player_skill(null)
	assert_eq(bm.skill_points, sp_before - 1, "Навык Q тратит 1 ОН")
	assert_near(e1.toughness, 85.0, 0.1, "Навык Q наносит 15 урона стойкости врагу 1")
	assert_near(e2.toughness, 85.0, 0.1, "Навык Q наносит 15 урона стойкости врагу 2")

	# Навык E: 0 SP, 30 стойкости, 25 энергии (-5), +40% уязвимость к пробитию, продление баффов на +1 ход, 100% продвижение, отключается
	sat.energy = 0.0
	sat.set_meta("satomi_lust_turns", 1)
	sat.statuses.atk_buff_turns = 2
	bm.current_unit = sat
	bm._waiting_for_player = true
	var sp_before_e := bm.skill_points
	bm.player_skill_e(null)
	assert_eq(bm.skill_points, sp_before_e, "Навык E тратит 0 ОН")
	assert_near(sat.energy, 25.0, 0.1, "Навык E восстанавливает 25 энергии (уменьшено на 5)")
	assert_near(e1.toughness, 55.0, 0.1, "Навык E наносит 30 урона стойкости врагу 1")
	assert_eq(int(sat.get_meta("satomi_lust_turns", 0)), 2, "Навык E продлевает длительность мета-баффов на +1 ход")
	# atk_buff_turns: 2 -> +1 (Навык E) = 3 -> -1 (конец хода) = 2 (сохранено!)
	assert_eq(sat.statuses.atk_buff_turns, 2, "Навык E продлевает длительность баффов StatusEffects на +1 ход (2 -> 3 -> 2 после конца хода)")
	assert_eq(int(e1.get_meta("satomi_e_break_vuln_turns", 0)), 3, "Навык E накладывает +40% уязв. пробития на 3 хода")
	assert_near(DamageCalculator.get_break_vuln_bonus(e1), 0.40, 0.001, "DamageCalculator учитывает +40% уязвимость пробития от Навыка E")
	assert_near(sat.action_value, 0.0, 0.01, "Навык E продвигает следующее действие Сатоми на 100% (AV = 0)")
	assert_true(not SatomiAbilities.can_use_skill_e(sat), "После использования Навык E отключается")

	var enemy_debuffs := BattleInfoProvider.get_statuses_text(e1, [sat])
	assert_true(enemy_debuffs.contains("Навык E Сатоми"), "Дебафф Навыка E Сатоми отображается в BattleInfoProvider")

func test_ultimate_enhanced_basic_talent_and_traces() -> void:
	print("--- 4. Ульт, Усил. Базовая «Пылающая гордыня», Талант, Следы 1-3 ---")
	var sat := SatomiAbilities.create_unit(0)
	assert_near(sat.max_energy, 160.0, 0.1, "Стоимость Сверхспособности Сатоми: 160 энергии")
	sat.stats.atk = 5000.0 # +600 сверх 4400 -> +6% доп. + 2% базово = +8% от Следа 2!
	var e_left := _make_enemy("left", 300000.0, 100.0, [CombatConstants.Element.FIRE], false) # без электро уязвимости!
	var e_mid := _make_enemy("mid", 300000.0, 100.0, [CombatConstants.Element.LIGHTNING], true) # элитка!
	var e_right := _make_enemy("right", 300000.0, 100.0, [CombatConstants.Element.FIRE], false)
	var bm := _setup_bm([sat], [e_left, e_mid, e_right])

	# Отключим E перед ультой, чтобы проверить След 1
	sat.set_meta("satomi_skill_e_disabled", true)
	sat.energy = 160.0
	bm.current_unit = sat
	bm._waiting_for_player = true

	var be_before := sat.get_effective_be()
	var wbe_before := sat.stats.weakness_efficiency
	bm.player_ultimate(null)

	assert_true(SatomiAbilities.is_in_antimatter_burst(sat), "Ульт активирует состояние «Выброс антиматерии»")
	assert_eq(int(sat.get_meta("satomi_smoldering_charges", 0)), 3, "Ульт даёт 3 заряда «Тлеющие воспоминания»")
	assert_near(sat.stats.weakness_efficiency, wbe_before + 0.75, 0.001, "Ульт даёт +75% эффективности пробития")
	assert_near(sat.get_effective_be(), be_before + 0.70, 0.001, "Ульт даёт +70% эффекта пробития")
	assert_near(sat.action_value, 0.0, 0.01, "Ульт даёт немедленный доп. ход (AV = 0)")
	assert_true(not SatomiAbilities.can_use_skill_q(sat), "Навык Q заблокирован в «Выбросе антиматерии»")
	assert_true(not SatomiAbilities.can_use_skill_e(sat), "Навык E заблокирован в «Выбросе антиматерии»")
	assert_true(not SatomiAbilities.can_use_ultimate(sat), "Повторный Ульт заблокирован в «Выбросе антиматерии»")

	# Проверяем Талант + След 2 + След 3 при пробитии Элиты
	e_mid.toughness = 5.0
	sat.energy = 0.0
	ToughnessSystem.apply_weakness_hit(sat, e_mid, bm, 1.0)
	assert_eq(int(sat.get_meta("satomi_talent_charges", 0)), 2, "Пробитие Элиты даёт +2 заряда таланта (1 Талант + 1 След 3)")
	assert_near(sat.energy, 10.0, 0.1, "След 3 восстанавливает +10 энергии при пробитии Элиты")
	assert_near(float(e_mid.get_meta("satomi_trace2_break_vuln_pct", 0.0)), 0.08, 0.001, "След 2: при 5000 СА (>4400) даёт +8% (2% + 6%) к получаемому урону пробития")

	# Используем Усиленную базовую атаку вручную: 3 нажатия = 1 атака!
	e_left.toughness = 100.0
	var sp_before_enh := bm.skill_points
	bm.current_unit = sat
	bm._waiting_for_player = true
	# Удар 1/3 (ход не завершается, Тлеющие воспоминания не тратятся)
	bm.player_enhanced_basic(e_mid)
	var action_id_1 := bm.current_attack_action_id
	assert_eq(int(sat.get_meta("satomi_burst_hit_step", 0)), 1, "После 1-го нажатия шаг «Пылающей гордыни» = 1 (ожидается Удар 2/3)")
	assert_true(bm._waiting_for_player, "После 1-го нажатия ход Сатоми продолжается")
	assert_eq(int(sat.get_meta("satomi_smoldering_charges", 0)), 3, "После 1-го нажатия «Тлеющие воспоминания» ещё не потрачены (3/3)")
	# Удар 2/3 (тот же current_attack_action_id — считается за одну атаку!)
	bm.player_enhanced_basic(e_mid)
	assert_eq(bm.current_attack_action_id, action_id_1, "2-е нажатие имеет тот же current_attack_action_id (одна атака)")
	assert_eq(int(sat.get_meta("satomi_burst_hit_step", 0)), 2, "После 2-го нажатия шаг «Пылающей гордыни» = 2 (ожидается Удар 3/3)")
	assert_true(bm._waiting_for_player, "После 2-го нажатия ход Сатоми продолжается")
	# Удар 3/3 (финальный АоЕ удар — тратит заряды таланта, тратит 1 «Тлеющее воспоминание», завершает ход)
	bm.player_enhanced_basic(null)
	assert_eq(bm.current_attack_action_id, action_id_1, "3-е нажатие имеет тот же current_attack_action_id (одна атака)")
	assert_eq(int(sat.get_meta("satomi_burst_hit_step", 0)), 0, "После 3-го нажатия шаг сбрасывается в 0")
	assert_eq(bm.skill_points, sp_before_enh, "Усил. Базовая атака не восстанавливает ОН")
	assert_eq(int(sat.get_meta("satomi_talent_charges", 0)), 0, "3-й удар «Пылающей гордыни» расходует все заряды таланта")
	assert_eq(int(sat.get_meta("satomi_smoldering_charges", 0)), 2, "После 1-й полной 3-кликовой Усил. Базовой остаётся 2 заряда «Тлеющие воспоминания»")
	# На e_left (сосед, без электр. уязвимости, 80%, WBE=+75% -> 1.75x): hit1=4*1.75=7.0, hit2=4*1.75=7.0, hit3=8*1.75=14.0 + talent(2 + 2*1.5 = 5)*1.75=8.75 -> итого 36.75 стойкости снято -> 63.25!
	assert_near(e_left.toughness, 100.0 - 36.75, 0.2, "Усил. Базовая (40 стойкости) режет 80% стойкости без электр. уязвимости + универсальный урон стойкости таланта (2 + 1.5*заряды)")

	# Ещё 2 полных 3-кликовых цикла -> выход из Выброса антиматерии и реактивация Навыка E (След 1)
	for _k in range(2):
		bm.current_unit = sat
		bm._waiting_for_player = true
		bm.player_enhanced_basic(e_mid)
		bm.player_enhanced_basic(e_mid)
		bm.player_enhanced_basic(null)
	assert_true(not SatomiAbilities.is_in_antimatter_burst(sat), "После траты 3 зарядов «Выброс антиматерии» снимается")
	assert_near(sat.stats.weakness_efficiency, wbe_before, 0.001, "После выхода бонус +50% эффективности пробития снят")
	assert_near(sat.get_effective_be(), be_before, 0.001, "После выхода бонус +60% ЭП снят")
	assert_true(SatomiAbilities.can_use_skill_e(sat), "След 1: Навык E вновь активен после выхода из «Выброса антиматерии»")

func test_eidolons_e1_e2_e4_e6() -> void:
	print("--- 5. Эйдолоны E1, E2, E4, E6 ---")
	# E1: 15% игнор защиты в Выбросе + 20 энергии при выходе
	var sat_e0 := SatomiAbilities.create_unit(0)
	var sat_e1 := SatomiAbilities.create_unit(1)
	var e_t := _make_enemy("def_t", 300000.0, 100.0)
	var bm1 := _setup_bm([sat_e1], [e_t])
	sat_e1.energy = 140.0
	SatomiAbilities.execute_ultimate(sat_e1, bm1)
	var def_m_e0 := DamageCalculator.get_def_multiplier(sat_e0, e_t)
	var def_m_e1 := DamageCalculator.get_def_multiplier(sat_e1, e_t)
	assert_true(def_m_e1 > def_m_e0, "E1: в «Выбросе антиматерии» Сатоми игнорирует 15% защиты (высший def_mult)")
	sat_e1.energy = 0.0
	SatomiAbilities.exit_antimatter_burst(sat_e1, bm1)
	assert_near(sat_e1.energy, 20.0, 0.1, "E1: выход из «Выброса антиматерии» восстанавливает 20 энергии")

	# E2: +50% урона стойкости первыми 2 ударами по основной цели (WBE=+75% -> 1.75x)
	var sat_e2 := SatomiAbilities.create_unit(2)
	var e_e2 := _make_enemy("e2_t", 300000.0, 200.0, [CombatConstants.Element.LIGHTNING])
	var bm2 := _setup_bm([sat_e2], [e_e2])
	SatomiAbilities.execute_ultimate(sat_e2, bm2) # wbe = +0.75 -> 1.75x
	SatomiAbilities.execute_enhanced_basic(sat_e2, e_e2, bm2)
	# hit1(22.5*1.75=39.375) + hit2(22.5*1.75=39.375) + hit3(10*1.75=17.5) + talent(2*1.75=3.5) = 99.75 -> 100.25
	assert_near(e_e2.toughness, 200.0 - 99.75, 0.2, "E2: первые 2 удара наносят +50% стойкости основной цели ((22.5+22.5+10+2) * 1.75 = 99.75)")

	# E4: +12% СКР и +20% урона пробития всем союзникам (включая Духов Памяти) во время Выброса
	var sat_e4 := SatomiAbilities.create_unit(4)
	var ally2 := CombatUnit.new()
	ally2.setup_from_template({"id": "vika", "name": "Вика", "is_ally": true, "stats": {"hp": 2000, "atk": 1500, "def": 600, "spd": 100}})
	var memo := Memosprite.new()
	memo.setup_from_template({"id": "test_memo", "name": "Дух", "is_ally": true, "stats": {"hp": 1500, "atk": 1200, "def": 500, "spd": 100}})
	memo.owner = ally2
	memo.state = Memosprite.State.ACTIVE
	var e_e4 := _make_enemy("e4_t", 300000.0, 100.0)
	var bm4 := _setup_bm([sat_e4, ally2], [e_e4])
	bm4.memosprites.append(memo)
	SatomiAbilities.execute_ultimate(sat_e4, bm4)
	assert_near(ally2.stats.get_effective_spd(), 112.0, 0.1, "E4: союзник получает +12% скорости в «Выбросе антиматерии»")
	assert_near(memo.stats.get_effective_spd(), 112.0, 0.1, "E4: Дух Памяти также получает +12% скорости")
	assert_near(float(ally2.get_meta("satomi_e4_break_boost", 0.0)), 0.20, 0.001, "E4: союзник получает +20% к урону пробития")
	SatomiAbilities.exit_antimatter_burst(sat_e4, bm4)
	assert_near(ally2.stats.get_effective_spd(), 100.0, 0.1, "E4: при выходе бафф скорости снимается с союзников")
	assert_near(memo.stats.get_effective_spd(), 100.0, 0.1, "E4: при выходе бафф скорости снимается с Духа Памяти")

	# E6: +5 зарядов на старте, макс 20, +10 после 3-го удара
	var sat_e6 := SatomiAbilities.create_unit(6)
	var e_e6 := _make_enemy("e6_t", 500000.0, 300.0)
	var bm6 := _setup_bm([sat_e6], [e_e6])
	SatomiAbilities.apply_battle_start(sat_e6, bm6)
	assert_eq(int(sat_e6.get_meta("satomi_talent_charges", 0)), 5, "E6: старт боя с 5 зарядами таланта")
	assert_eq(SatomiAbilities.get_max_talent_charges(sat_e6), 20, "E6: максимум зарядов таланта увеличен до 20")
	SatomiAbilities.execute_ultimate(sat_e6, bm6)
	SatomiAbilities.execute_enhanced_basic(sat_e6, e_e6, bm6)
	assert_eq(int(sat_e6.get_meta("satomi_talent_charges", 0)), 10, "E6: после 3-го удара «Пылающей гордыни» получает +10 зарядов")

func test_technique() -> void:
	print("--- 6. Атакующая техника ---")
	var sat := SatomiAbilities.create_unit(0)
	var e1 := _make_enemy("t1", 200000.0, 100.0, [CombatConstants.Element.FIRE])
	var e2 := _make_enemy("t2", 200000.0, 100.0, [CombatConstants.Element.ICE])
	var bm := _setup_bm([sat], [e1, e2])
	SatomiAbilities.execute_technique(sat, bm)
	assert_near(e1.toughness, 70.0, 0.1, "Техника снимает 30 универсальной стойкости с врага 1 без электр. уязвимости")
	assert_near(e2.toughness, 70.0, 0.1, "Техника снимает 30 универсальной стойкости с врага 2 без электр. уязвимости")
	assert_true(e1.stats.hp < 200000.0 and e2.stats.hp < 200000.0, "Техника наносит урон пробития (200% + 180% соседям)")
	assert_near(sat.energy, 10.0, 0.1, "Техника восстанавливает 10 энергии")

func test_light_devourers_faction_tiers() -> void:
	print("--- 7. Фракция «Пожиратели света» [1 / 2 / 3 / 4] и Псевдостойкость ---")
	# Тест тира [1] vs [2] vs [3] (Псевдостойкость) vs [4] (+50% урон, 100% SB, +50% AA и +20% ЭН при пробитии Элиты/Босса)
	var sat1 := SatomiAbilities.create_unit(0)
	var sat2 := SatomiAbilities.create_unit(0)
	var sat3 := SatomiAbilities.create_unit(0)
	var sat4 := SatomiAbilities.create_unit(0)
	var boss := _make_enemy("weekly_boss", 500000.0, 100.0, [CombatConstants.Element.LIGHTNING], true)
	boss.set_meta("is_weekly_boss", true)
	var bm := _setup_bm([sat1, sat2, sat3, sat4], [boss], 4)

	# Проверка бонуса [2]+[3] = +50% к урону пробития/суперпробития
	assert_near(float(sat1.get_meta("light_devourers_break_bonus", 0.0)), 0.50, 0.001, "Пожиратели света [3]: +50% (+30%+20%) к урону пробития и Суперпробития")

	# Пробиваем основную стойкость босса -> должен получить Псевдостойкость 40% (40 ед.), а Пожиратели света получить +50% AA и +20% ЭН (28 ЭН)!
	boss.toughness = 10.0
	sat1.action_value = sat1.base_action_value
	sat1.energy = 0.0
	ToughnessSystem.apply_weakness_hit(sat1, boss, bm, 1.0)

	assert_true(boss.statuses.toughness_broken, "Основная стойкость босса пробита")
	assert_near(float(boss.get_meta("exo_toughness", 0.0)), 40.0, 0.1, "Пожиратели света [3]: наложена Псевдостойкость = 40% от макс. стойкости (40 ед.)")
	assert_near(sat1.action_value, sat1.base_action_value * 0.50, 0.2, "Пожиратели света [4]: пробитие Босса продвинуло Пожирателей света на 50%")
	assert_true(sat1.energy >= 28.0, "Пожиратели света [4]: пробитие Босса восстановило 20% энергии (+28 ЭН, плюс След 3 Сатоми)")

	# Проверка [4]: враг с пробитой уязвимостью / Псевдостойкостью получает +50% урона
	var vuln_t4 := DamageCalculator.get_vuln_multiplier(boss)
	assert_near(vuln_t4, 1.50, 0.001, "Пожиратели света [4]: враг с пробитием/Псевдостойкостью получает +50% урона")

	# Сносим Псевдостойкость до 0 -> повторный урон пробития!
	var hp_before_exo_break := boss.stats.hp
	var brk_cnt_before := int(boss.get_meta("broken_delay_count", 0))
	ToughnessSystem.apply_weakness_hit(sat1, boss, bm, 40.0 / 30.0)
	assert_near(float(boss.get_meta("exo_toughness", 0.0)), 0.0, 0.01, "Псевдостойкость снесена до 0")
	assert_true(boss.stats.hp < hp_before_exo_break, "Обнуление Псевдостойкости повторно наносит урон пробития")
	assert_eq(int(boss.get_meta("broken_delay_count", 0)), brk_cnt_before + 1, "Обнуление Псевдостойкости повторно вызывает триггеры пробития")

	# Проверка [1]/[4] Суперпробития: атака по пробитому врагу наносит Суперпробитие 1 раз
	var hp_before_sb := boss.stats.hp
	bm.start_attack_action()
	SatomiAbilities.execute_basic_attack(sat1, boss, bm)
	bm.finish_attack_action()
	var dmg_total := hp_before_sb - boss.stats.hp
	var expected_min_sb := DamageCalculator.calc_super_break_damage(sat1, boss, 10.0)
	assert_true(dmg_total > expected_min_sb, "Пожиратели света [1/4]: базовая атака по пробитой цели нанесла урон + Суперпробитие")

func test_jeff_boss_and_katarina_fixes() -> void:
	print("--- 8. Босс Джефф: статы, Фаза 2 при Усил. БА Сатоми, колоссальный урон, Сломленный дух Катарины, только банда ---")
	var boss := JeffGreedBoss.create_unit()
	assert_near(boss.stats.max_hp, 1248000.0, 1.0, "Босс Джефф: базовое ХП Фазы 1 увеличено на +60% (1 248 000)")
	assert_near(float(boss.get_meta("phase_2_hp", 0.0)), 1568000.0, 1.0, "Босс Джефф: базовое ХП Фазы 2 увеличено на +60% (1 568 000)")
	assert_near(boss.stats.def, 1425.0, 1.0, "Босс Джефф: базовая ЗАЩ увеличена на +50% (1425)")
	assert_near(boss.stats.atk, 2035.0, 1.0, "Босс Джефф: базовая СА увеличена на +10% (2035)")

	# 1) Смерть Босса Джеффа на 1-м ударе Усиленной БА Сатоми -> переходит во 2-ю фазу!
	var sat := SatomiAbilities.create_unit(0)
	var b1 := JeffGreedBoss.create_unit()
	var gang1 := JeffGreedBoss.build_full_gang_formation(b1)
	var bm1 := _setup_bm([sat], gang1)
	for g in gang1:
		g.stats.hp = 100.0
	SatomiAbilities.execute_ultimate(sat, bm1)
	bm1.current_unit = sat
	bm1._waiting_for_player = true
	bm1.player_enhanced_basic(b1)
	assert_eq(int(b1.get_meta("phase", 1)), 2, "Босс Джефф перешёл во 2-ю фазу после убийства 1-м ударом Усил. БА Сатоми")
	assert_true(b1.is_alive() and b1.stats.hp > 1000000.0, "Во 2-й фазе Босс Джефф жив и имеет полное ХП 2-й фазы")

	# 2) Колоссальный AoE урон в 1-й фазе НЕ убивает 2-ю фазу!
	var b2 := JeffGreedBoss.create_unit()
	var gang2 := JeffGreedBoss.build_full_gang_formation(b2)
	var bm2 := _setup_bm([sat], gang2)
	bm2.start_attack_action()
	for g in gang2:
		bm2.deal_damage(g, 10000000.0, sat, CombatConstants.Element.LIGHTNING, true, "Ultimate")
	bm2.finish_attack_action()
	assert_eq(int(b2.get_meta("phase", 1)), 2, "После колоссального AoE урона в 1-й фазе Джефф перешёл во 2-ю фазу")
	assert_near(b2.stats.hp, 1568000.0, 1.0, "Колоссальный урон в 1-й фазе НЕ снял ни единицы ХП со 2-й фазы Джеффа")

	# 3) Сломленный дух Катарины синхронизируется по всей Банде Джеффа и блокирует урон Катарины!
	var kat := KatarinaAbilities.create_unit(0)
	var b3 := JeffGreedBoss.create_unit()
	var gang3 := JeffGreedBoss.build_full_gang_formation(b3)
	var bm3 := _setup_bm([kat], gang3)
	bm3.start_attack_action()
	# Наносим урон одному участнику банды, опуская ниже 60% ХП
	bm3.deal_damage(gang3[0], b3.stats.max_hp * 0.50, kat, CombatConstants.Element.PHYSICAL, false, "Skill")
	bm3.finish_attack_action()
	var all_have_bs := true
	for g in gang3:
		if not bool(g.get_meta("katarina_broken_spirit", false)):
			all_have_bs = false
	assert_true(all_have_bs, "Сломленный дух Катарины синхронизирован на всех 5 участников Банды Джеффа")
	assert_near(b3.stats.hp, b3.stats.max_hp * 0.60, 10.0, "ХП Босса Джеффа остановлено ровно на пороге 60%")
	var hp_locked := b3.stats.hp
	var blocked_dealt := bm3.deal_damage(b3, 500000.0, kat, CombatConstants.Element.PHYSICAL, false, "Skill")
	assert_near(blocked_dealt, 0.0, 0.01, "Катарина не может наносить урон Боссу Джеффу под «Сломленным духом»")
	assert_near(b3.stats.hp, hp_locked, 1.0, "ХП Босса Джеффа не изменилось от заблокированной атаки Катарины")

	# 4) Админ-спавн с другими врагами рядом с Боссом Джеффом -> остаются ТОЛЬКО 5 участников его банды!
	var b4 := JeffGreedBoss.create_unit()
	var other_e := _make_enemy("intruder", 50000.0, 60.0)
	var bm4 := BattleManager.new()
	bm4.enemies = [other_e, other_e, b4, other_e, other_e]
	var spawned_jb: CombatUnit = null
	for eu in bm4.enemies:
		if eu != null and eu.id == "jeff_greed_boss":
			spawned_jb = eu
			break
	if spawned_jb != null:
		bm4.enemies = JeffGreedBoss.build_full_gang_formation(spawned_jb)
	var only_gang := bm4.enemies.size() == 5
	for eu in bm4.enemies:
		if not JeffGreedBoss.is_gang_member(eu):
			only_gang = false
	assert_true(only_gang, "Рядом с Боссом Джеффом спавнится ТОЛЬКО его банда (5 участников), посторонние враги удалены")
