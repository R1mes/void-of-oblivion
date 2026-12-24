extends Node

const SaraHarbingerAbilities = preload("res://scripts/characters/sara_harbinger.gd")
const SicirAbilities = preload("res://scripts/characters/sicir.gd")
const MikhailAbilities = preload("res://scripts/characters/mikhail.gd")
const BannerRotationManager = preload("res://scripts/network/banner_rotation_manager.gd")
const CharacterRegistry = preload("res://scripts/data/character_registry.gd")
const FactionSystem = preload("res://scripts/combat/faction_system.gd")
const BattleManager = preload("res://scripts/combat/battle_manager.gd")
const BannerService = preload("res://scripts/network/banner_service.gd")
const DamageCalculator = preload("res://scripts/combat/damage_calculator.gd")
const BattleInfoProvider = preload("res://scripts/ui/battle_info_provider.gd")
const MainMenu = preload("res://scenes/main_menu/main_menu.gd")
const ToughnessSystem = preload("res://scripts/combat/toughness_system.gd")

var tests_passed: int = 0
var tests_failed: int = 0

func _ready() -> void:
	print("\n========================================================")
	print("  ЗАПУСК ТЕСТОВ: САРА • ПРЕДВЕСТНИЦА ВОЙНЫ (sara_harbinger) — 5★+")
	print("========================================================\n")

	test_sara_stats_and_registries()
	test_harbingers_faction_rebellion_and_true_damage()
	test_sara_basic_attack_and_vulnerability()
	test_sara_enhanced_basic_and_traces()
	test_sara_skill_q_heart_in_mouth_and_turn_skip()
	test_sara_skill_e_bounce_and_sicir_debt()
	test_sara_ultimate_and_dot_detonation()
	test_sara_talent_immersion_and_e1_e2()
	test_sara_e4_and_e6()
	test_sara_technique()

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

func _create_dummy_enemy(hp: float = 50000.0, def_val: float = 600.0) -> CombatUnit:
	var enemy := CombatUnit.new()
	enemy.id = "dummy_enemy"
	enemy.display_name = "Манекен"
	enemy.is_ally = false
	enemy.element = CombatConstants.Element.PHYSICAL
	enemy.stats.max_hp = hp
	enemy.stats.hp = hp
	enemy.stats.atk = 300.0
	enemy.stats.def = def_val
	enemy.stats.spd = 90.0
	enemy.stats.effect_res = 0.0
	enemy.action_value = 100.0
	enemy.max_toughness = 60.0
	enemy.toughness = 60.0
	enemy.weaknesses = [CombatConstants.Element.IMAGINARY]
	return enemy

func _create_bm(allies_list: Array[CombatUnit], enemies_list: Array[CombatUnit]) -> BattleManager:
	var bm := BattleManager.new()
	bm.allies = allies_list
	bm.enemies = enemies_list
	bm.skill_points = 3
	return bm

# --- ТЕСТ 1: Базовые статы и регистрация в реестрах ---
func test_sara_stats_and_registries() -> void:
	print("--- Тест 1: Базовые характеристики и реестры ---")
	var sara := SaraHarbingerAbilities.create_unit(0)
	assert_eq(sara.id, "sara_harbinger", "ID Сары корректен")
	assert_eq(sara.element, CombatConstants.Element.IMAGINARY, "Элемент Сары — Мнимый")
	assert_eq(sara.path, CombatConstants.Path.NIHILITY, "Путь Сары — Небытие")
	assert_eq(sara.stats.max_hp, 2850.0, "Базовое ХП 2850")
	assert_eq(sara.stats.atk, 2150.0, "Базовая СА 2150")
	assert_eq(sara.stats.def, 820.0, "Базовая Защита 820")
	assert_eq(sara.stats.spd, 106.0, "Базовая Скорость 106")
	assert_eq(sara.max_energy, 240.0, "Максимальная Энергия 240")

	# Реестр персонажей
	var reg_char = CharacterRegistry.get_character("sara_harbinger")
	assert_true(reg_char != null, "Сара зарегистрирована в CharacterRegistry")
	if reg_char != null:
		assert_eq(reg_char.rarity, 5, "Редкость в реестре 5★+")
		assert_true(FileAccess.file_exists(reg_char.get("splash", "")), "Файл сплеш-арта существует")

	# Фракция
	var members = FactionSystem.FACTIONS.get("harbingers_of_war", {}).get("members", [])
	assert_true("sara_harbinger" in members, "Сара включена в фракцию Предвестники войны")

	# Баннеры (5★+ персонаж)
	var in_event_banners: bool = false
	for entry in BannerRotationManager.EVENT_CHARACTERS:
		if entry.get("id") == "sara_harbinger":
			in_event_banners = true
			assert_eq(entry.get("cone_id", "none"), "", "Сигнатурный конус отсутствует (cone_id пустой)")
			break
	assert_true(in_event_banners, "Сара зарегистрирована в ротации EVENT_CHARACTERS")

	# Главное меню (Эйдолоны)
	var eidolons: Dictionary = MainMenu.EIDOLON_DESCRIPTIONS.get("sara_harbinger", {})
	assert_true(eidolons.has("E1") and eidolons.has("E6"), "Эйдолоны Сары описаны в MainMenu")

# --- ТЕСТ 2: Синергия фракции «Предвестники войны» [2] и [3] ---
func test_harbingers_faction_rebellion_and_true_damage() -> void:
	print("--- Тест 2: Синергия фракции Предвестников войны [2] и [3] ---")
	var sara := SaraHarbingerAbilities.create_unit(0)
	var sicir := SicirAbilities.create_unit(0)
	var mikhail := MikhailAbilities.create_unit(0)
	var enemy := _create_dummy_enemy(20000.0, 500.0)

	var bm := _create_bm([sara, sicir, mikhail], [enemy])
	bm._apply_faction_synergies()

	# Фракция [3] «Восстание»: действие врагов отложено на 100%, срез защиты 60%
	assert_true(enemy.action_value >= 200.0, "Действие врага отложено на 100% (Восстание)")
	var def_reds = enemy.get_meta("def_reductions", {})
	assert_true(def_reds.has("Восстание (Предвестники войны)"), "На врага наложен срез защиты 60% от Восстания")
	assert_eq(float(def_reds.get("Восстание (Предвестники войны)", {}).get("percent", 0.0)), 0.60, "Срез защиты равен 60%")

	# Фракция [2] Чистый урон: 5% * количество ослаблений от нанесённого урона
	# Наложим 3 ослабления
	enemy.set_meta("sara_vuln_stacks", 3)
	enemy.set_meta("sara_vuln_turns", 2)
	var hp_before := enemy.stats.hp
	bm.deal_damage(enemy, 1000.0, sara, CombatConstants.Element.IMAGINARY, false)
	# Должен быть урон 1000 + Чистый урон (5% * debuffs * 1000)
	var debuff_cnt := bm.get_unit_debuff_count(enemy)
	assert_true(debuff_cnt >= 1, "Ослабления корректно распознаны менеджером боя")
	assert_true(enemy.stats.hp < hp_before - 1000.0, "Противник получил дополнительный чистый урон от синергии [2]")

# --- ТЕСТ 3: Базовая атака и стаки уязвимости/таланта ---
func test_sara_basic_attack_and_vulnerability() -> void:
	print("--- Тест 3: Базовая атака и стаки уязвимости ---")
	var sara := SaraHarbingerAbilities.create_unit(0)
	var enemy := _create_dummy_enemy(20000.0, 400.0)
	var bm := _create_bm([sara], [enemy])
	bm.current_unit = sara

	var init_sp := bm.skill_points
	var init_energy: float = sara.energy
	SaraHarbingerAbilities.execute_basic_attack(sara, enemy, bm)

	assert_eq(bm.skill_points, init_sp + 1, "Базовая атака восстанавливает +1 ОН")
	assert_true(sara.energy > init_energy, "Базовая атака накапливает энергию (+20)")
	assert_eq(int(enemy.get_meta("sara_vuln_stacks", 0)), 1, "На врага наложен 1 стак уязвимости (+2%)")
	assert_eq(int(sara.get_meta("sara_basic_talent_stacks", 0)), 1, "Сара получила 1 стак Таланта (+10% урон базовой)")
	assert_eq(int(sara.get_meta("sara_basic_counter", 0)), 1, "Счетчик базовых атак увеличен до 1")

	# Наложим базовую атаку еще раз
	SaraHarbingerAbilities.execute_basic_attack(sara, enemy, bm)
	assert_eq(int(enemy.get_meta("sara_vuln_stacks", 0)), 2, "Уязвимость сложилась до 2 стаков (+4%)")
	assert_eq(int(sara.get_meta("sara_basic_counter", 0)), 2, "Счетчик базовых атак равен 2 (следующая готова стать усиленной)")

# --- ТЕСТ 4: Усиленная базовая атака и Следы 1 и 2 ---
func test_sara_enhanced_basic_and_traces() -> void:
	print("--- Тест 4: Усиленная базовая атака, След 1 и След 2 ---")
	var sara := SaraHarbingerAbilities.create_unit(0)
	var sicir := SicirAbilities.create_unit(0)
	var enemy1 := _create_dummy_enemy(20000.0, 400.0)
	var enemy2 := _create_dummy_enemy(20000.0, 400.0)
	var enemy3 := _create_dummy_enemy(20000.0, 400.0)
	var bm := _create_bm([sara, sicir], [enemy1, enemy2, enemy3])
	bm.current_unit = sara

	sara.set_meta("sara_basic_counter", 2)
	var sp_before := bm.skill_points
	var init_col := int(sicir.get_meta("sicir_collector_stacks", 0))

	SaraHarbingerAbilities.execute_enhanced_basic(sara, enemy2, bm)

	assert_eq(bm.skill_points, sp_before + 1, "След 2: Усиленная базовая атака восстанавливает 1 ОН")
	assert_eq(int(sicir.get_meta("sicir_collector_stacks", 0)), init_col + 1, "След 1: Сицир получает +1 Коллектор")
	assert_eq(int(sara.get_meta("sara_basic_counter", 0)), 0, "Счетчик базовых атак сбросился в 0")

	# Проверяем срез сопротивления эффектам на 30% на задетых целях
	assert_true(enemy1.has_meta("sara_eff_res_debuff_turns"), "Враг 1 получил срез сопротивления эффектам")
	assert_true(enemy2.has_meta("sara_eff_res_debuff_turns"), "Враг 2 (цель) получил срез сопротивления эффектам")
	assert_true(enemy3.has_meta("sara_eff_res_debuff_turns"), "Враг 3 получил срез сопротивления эффектам")

# --- ТЕСТ 5: Навык Q («Душа в пятки») и пропуск хода врага ---
func test_sara_skill_q_heart_in_mouth_and_turn_skip() -> void:
	print("--- Тест 5: Навык Q, продвижение и пропуск хода врага ---")
	var sara := SaraHarbingerAbilities.create_unit(0)
	var enemy := _create_dummy_enemy(20000.0, 400.0)
	var bm := _create_bm([sara], [enemy])
	bm.current_unit = sara

	SaraHarbingerAbilities.execute_skill_q(sara, bm)
	assert_true(enemy.has_meta("sara_heart_in_mouth"), "На врага наложен статус «Душа в пятки»")

	# Навешиваем статус с длительностью 2 хода
	enemy.set_meta("test_debuff_turns", 2)

	# Симулируем ход врага
	bm._execute_enemy_turn(enemy)
	assert_true(not enemy.has_meta("sara_heart_in_mouth"), "Статус «Душа в пятки» снят после пропуска хода")
	assert_eq(int(enemy.get_meta("test_debuff_turns", 0)), 2, "Длительность других дебаффов НЕ уменьшилась при пропуске хода")

# --- ТЕСТ 6: Навык E (Отскок) и начисление Долга Сицир ---
func test_sara_skill_e_bounce_and_sicir_debt() -> void:
	print("--- Тест 6: Навык E (Отскоки) и передача +6 Долга Сицир ---")
	var sara := SaraHarbingerAbilities.create_unit(0)
	var sicir := SicirAbilities.create_unit(0)
	var enemy1 := _create_dummy_enemy(20000.0, 400.0)
	var enemy2 := _create_dummy_enemy(20000.0, 400.0)
	var bm := _create_bm([sara, sicir], [enemy1, enemy2])
	bm.current_unit = sara

	var debt_before := int(sicir.get_meta("sicir_debt_stacks", 0))
	SaraHarbingerAbilities.execute_skill_e(sara, bm)

	assert_eq(int(sicir.get_meta("sicir_debt_stacks", 0)), debt_before + 6, "Сицир получает ровно +6 Долга напрямую в обход лимита 2 за действие")
	var total_vuln := int(enemy1.get_meta("sara_vuln_stacks", 0)) + int(enemy2.get_meta("sara_vuln_stacks", 0))
	assert_eq(total_vuln, 6, "Все 6 выстрелов наложили по стаку уязвимости")
	assert_eq(int(sara.get_meta("sara_basic_counter", 0)), 2, "После Навыка E След 1 сразу заряжен (готова Усиленная базовая атака)")

# --- ТЕСТ 7: Сверхспособность «Отбросить прошлое», DoT и детонация ---
func test_sara_ultimate_and_dot_detonation() -> void:
	print("--- Тест 7: Сверхспособность, статус «Отбросить прошлое» и детонация ---")
	var sara := SaraHarbingerAbilities.create_unit(0)
	var enemy := _create_dummy_enemy(20000.0, 400.0)
	var bm := _create_bm([sara], [enemy])
	bm.current_unit = sara

	SaraHarbingerAbilities.execute_ultimate(sara, bm)
	assert_true(enemy.has_meta("sara_cast_aside_past_turns"), "На врага наложен статус «Отбросить прошлое» на 2 хода")
	assert_true("Отбросить прошлое" in BattleManager.get_unit_active_dots(enemy), "Статус распознан как DoT в едином реестре")

	# Базовая атака Сары по врагу с «Отбросить прошлое» активирует цепочку (100% детонация + Бонус-атака + 50% детонация)
	var hp_before := enemy.stats.hp
	SaraHarbingerAbilities.execute_basic_attack(sara, enemy, bm)
	assert_true(enemy.stats.hp < hp_before - 1200.0, "Цепочка детонаций и бонус-атаки нанесла высокий суммарный урон")

# --- ТЕСТ 8: Талант «Погружение», Следы и Эйдолоны 1 и 2 ---
func test_sara_talent_immersion_and_e1_e2() -> void:
	print("--- Тест 8: Талант Погружение, Эйдолон 1 и 2 ---")
	var sara := SaraHarbingerAbilities.create_unit(0)
	var ally := SicirAbilities.create_unit(0)
	var enemy := _create_dummy_enemy(20000.0, 400.0)
	var bm := _create_bm([sara, ally], [enemy])

	# Когда другой союзник накладывает ослабление, Сара получает стак Погружения
	bm.notify_debuff_applied(enemy, ally)
	assert_eq(int(sara.get_meta("sara_immersion_stacks", 0)), 1, "Сара получила 1 уровень Погружения от ослабления союзника")

	# Наберем 30 уровней
	SaraHarbingerAbilities.add_immersion_stack(sara, bm, 29)
	assert_eq(int(sara.get_meta("sara_immersion_stacks", 0)), 30, "Погружение достигло 30 уровней")
	assert_true(sara.stats.crit_rate >= 0.25, "При 30 уровнях Сара получила +20% КШ")

	# Проверяем Э1: при 30 уровнях другие союзники получают +20% КШ и отряд +60% КУ
	sara.eidolon = 1
	var ally_dmg_res := bm.calc_dmg(ally, enemy, 1.0)
	# Менеджер боя динамически добавляет баффы в calc_dmg
	assert_true(float(ally_dmg_res.get("damage", 0.0)) > 0, "Расчет урона союзника с баффами Э1 Сары успешен")

	# Э2: Старт боя с 30 Погружения и 75% энергии (180 ЭН)
	var sara_e2 := SaraHarbingerAbilities.create_unit(2)
	var bm2 := _create_bm([sara_e2], [enemy])
	bm2._apply_faction_synergies()
	assert_eq(int(sara_e2.get_meta("sara_immersion_stacks", 0)), 30, "Э2: Сара начинает бой с 30 уровнями Погружения")
	assert_eq(sara_e2.energy, 180.0, "Э2: Сара восстанавливает 75% макс. энергии (180) на старте")

# --- ТЕСТ 9: Эйдолоны 4 и 6 ---
func test_sara_e4_and_e6() -> void:
	print("--- Тест 9: Эйдолоны 4 и 6 ---")
	var sara_e6 := SaraHarbingerAbilities.create_unit(6)
	var enemy := _create_dummy_enemy(20000.0, 400.0)
	var bm := _create_bm([sara_e6], [enemy])

	# Э4: враги со статусом «Душа в пятки» наносят на 40% меньше урона
	sara_e6.eidolon = 4
	enemy.set_meta("sara_heart_in_mouth", true)
	var dealt_dmg := bm.deal_damage(sara_e6, 1000.0, enemy, CombatConstants.Element.PHYSICAL, false)
	assert_true(dealt_dmg <= 600.0, "Э4: Входящий урон от врага с «Душа в пятки» снижен на 40%")

	# Э6: По «Отбросить прошлое» весь урон становится критическим и получает +60% уязвимости (+40% базовые)
	sara_e6.eidolon = 6
	enemy.set_meta("sara_cast_aside_past_turns", 2)
	var calc_res := bm.calc_dmg(sara_e6, enemy, 1.10, 0.0, false, 0.0, 0.0, false, true, "Basic")
	assert_true(bool(calc_res.get("crit", false)), "Э6: Урон по цели с «Отбросить прошлое» гарантированно критический")

# --- ТЕСТ 10: Техника ---
func test_sara_technique() -> void:
	print("--- Тест 10: Техника Сары • Предвестницы войны ---")
	var sara := SaraHarbingerAbilities.create_unit(0)
	var sicir := SicirAbilities.create_unit(0)
	var dummy_ally := CombatUnit.new()
	dummy_ally.id = "marina"
	dummy_ally.display_name = "Марина"
	dummy_ally.is_ally = true
	var enemy := _create_dummy_enemy(20000.0, 400.0)

	var bm := _create_bm([sara, sicir, dummy_ally], [enemy])
	var init_sp := bm.skill_points

	sara.set_meta("technique_sara_harbinger", true)
	bm._apply_all_techniques("sara_harbinger")

	assert_eq(bm.skill_points, init_sp + 1, "Техника восстанавливает +1 ОН на старте боя")
	assert_true(sara.has_meta("sara_harbinger_tech_atk_turns"), "Сара (Предвестник) получила бафф СА +35%")
	assert_true(sicir.has_meta("sara_harbinger_tech_atk_turns"), "Сицир (Предвестник) получил бафф СА +35%")
	assert_true(not dummy_ally.has_meta("sara_harbinger_tech_atk_turns"), "Марина (не Предвестник) не получила бафф техники")
