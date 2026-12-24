extends Node

const MikhailAbilities = preload("res://scripts/characters/mikhail.gd")
const SicirAbilities = preload("res://scripts/characters/sicir.gd")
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
	print("  ЗАПУСК ТЕСТОВ: МИХАИЛ (mikhail) — 4★ ПРЕДВЕСТНИК ВОЙНЫ")
	print("========================================================\n")

	test_mikhail_stats_and_creation()
	test_mikhail_registries_and_factions()
	test_mikhail_basic_attack_and_e1()
	test_mikhail_skill_q_and_vulnerabilities()
	test_mikhail_skill_q_e4_and_trace3()
	test_mikhail_skill_e_availability_and_mechanics()
	test_mikhail_skill_e_six_attacks_and_trace2()
	test_mikhail_ultimate_zone_and_daze_fua()
	test_mikhail_talent_leadership_and_e6()
	test_mikhail_trace1_ehr_failure()
	test_mikhail_technique_and_e2()
	test_mikhail_info_provider_and_badges()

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
	enemy.setup_from_template({
		"id": "test_enemy",
		"name": "Тестовый враг",
		"is_ally": false,
		"element": CombatConstants.Element.PHYSICAL,
		"stats": {
			"hp": hp,
			"atk": 500,
			"def": def_val,
			"spd": 100,
			"effect_res": 0.0,
		},
		"toughness": 90.0,
		"weaknesses": [CombatConstants.Element.IMAGINARY, CombatConstants.Element.LIGHTNING],
	})
	enemy.set_meta("level", 80.0)
	return enemy

func test_mikhail_stats_and_creation() -> void:
	var u := MikhailAbilities.create_unit(0)
	assert_eq(u.id, "mikhail", "ID Михаила корректен")
	assert_eq(u.element, CombatConstants.Element.IMAGINARY, "Элемент Михаила — Мнимый")
	assert_eq(u.path, CombatConstants.Path.NIHILITY, "Путь Михаила — Небытие")
	assert_eq(u.max_energy, 130.0, "Макс. энергия Михаила — 130")
	assert_true(u.stats.atk > 0, "СА инициализирована")

func test_mikhail_registries_and_factions() -> void:
	var char_data := CharacterRegistry.get_character("mikhail")
	assert_true(not char_data.is_empty(), "Михаил зарегистрирован в CharacterRegistry")
	assert_eq(char_data.get("rarity", 0), 4, "Редкость Михаила — 4★")
	assert_eq(char_data.get("path"), CombatConstants.Path.NIHILITY, "Путь в реестре — Небытие")
	
	var factions := FactionSystem.get_unit_factions("mikhail")
	assert_true("harbingers_of_war" in factions, "Михаил во фракции «Предвестники войны»")

	var in_event_banners := false
	for b in BannerRotationManager.EVENT_CHARACTERS:
		if b.get("id") == "mikhail":
			in_event_banners = true
			break
	assert_true(not in_event_banners, "Михаил удален из 5*+ баннеров BannerRotationManager")

	var in_default_banners := false
	for b in BannerService.DEFAULT_BANNERS:
		if b.get("id") == "mikhail":
			in_default_banners = true
			break
	assert_true(not in_default_banners, "Михаил удален из DEFAULT_BANNERS BannerService")

	assert_true(MainMenu.SHOP_PRICES.has("mikhail"), "Михаил добавлен в магазин")
	assert_eq(MainMenu.SHOP_PRICES.get("mikhail", 0), 480, "Цена Михаила в магазине — 480 монет")
	assert_true(MainMenu.EIDOLON_DESCRIPTIONS.has("mikhail"), "Описания эйдолонов Михаила есть в MainMenu")

func test_mikhail_basic_attack_and_e1() -> void:
	var bm := BattleManager.new()
	var mikhail := MikhailAbilities.create_unit(0)
	var enemy := _create_dummy_enemy()
	bm.allies = [mikhail]
	bm.enemies = [enemy]
	bm.skill_points = 1
	bm.phase = BattleManager.Phase.RUNNING

	var init_hp := enemy.stats.hp
	MikhailAbilities.execute_basic_attack(mikhail, enemy, bm)
	assert_true(enemy.stats.hp < init_hp, "Базовая атака нанесла урон")
	assert_eq(bm.skill_points, 2, "Базовая атака добавила 1 ОН")
	assert_eq(mikhail.energy, 20.0, "Базовая атака дала 20 энергии")

	# Тест E1: дополнительный удар по случайной цели
	var mikhail_e1 := MikhailAbilities.create_unit(1)
	var enemy2 := _create_dummy_enemy()
	bm.allies = [mikhail_e1]
	bm.enemies = [enemy, enemy2]
	var hp1 := enemy.stats.hp
	var hp2 := enemy2.stats.hp
	MikhailAbilities.execute_basic_attack(mikhail_e1, enemy, bm)
	assert_true(enemy.stats.hp < hp1, "Основная цель получила урон")
	assert_true(enemy.stats.hp < hp1 and (enemy.stats.hp < hp1 - 100 or enemy2.stats.hp < hp2), "E1 нанёс доп. урон случайной цели")

func test_mikhail_skill_q_and_vulnerabilities() -> void:
	var bm := BattleManager.new()
	var mikhail := MikhailAbilities.create_unit(0)
	var e_main := _create_dummy_enemy()
	var e_adj := _create_dummy_enemy()
	bm.allies = [mikhail]
	bm.enemies = [e_main, e_adj]
	bm.skill_points = 2
	bm.phase = BattleManager.Phase.RUNNING

	MikhailAbilities.execute_skill_q(mikhail, e_main, bm)
	assert_true(e_main.has_meta("mikhail_vision_of_end_turns"), "На главную цель наложен статус «Видение конца»")
	assert_eq(int(e_main.get_meta("mikhail_vision_of_end_turns")), 2, "Длительность статуса — 2 хода")
	assert_eq(mikhail.energy, 30.0, "Навык Q дал 30 энергии")

	# Проверка уязвимости: +15% от Небытия, +25% от Предвестников войны (итого +40% для Небытия + Предвестника)
	var res_normal := bm.calc_dmg(mikhail, _create_dummy_enemy(), 1.0, 0.0, false, 0.0, 0.0, false, false)
	var res_vuln := bm.calc_dmg(mikhail, e_main, 1.0, 0.0, false, 0.0, 0.0, false, false)
	assert_true(res_vuln.damage > res_normal.damage * 1.35, "«Видение конца» увеличивает урон от Небытия + Предвестников войны на 40%%")

func test_mikhail_skill_q_e4_and_trace3() -> void:
	var bm := BattleManager.new()
	var mikhail_e4 := MikhailAbilities.create_unit(4)
	var enemy := _create_dummy_enemy()
	bm.allies = [mikhail_e4]
	bm.enemies = [enemy]
	bm.phase = BattleManager.Phase.RUNNING

	enemy.set_meta("mikhail_vision_of_end_turns", 2)
	enemy.set_meta("mikhail_e4_res_shred", true)
	
	# E4: срез 10% сопр. Мнимому и Электрическому
	var shred_img := DamageCalculator.get_target_res_shred(enemy, CombatConstants.Element.IMAGINARY)
	var shred_phys := DamageCalculator.get_target_res_shred(enemy, CombatConstants.Element.PHYSICAL)
	assert_true(shred_img >= 0.10, "E4 даёт 10% среза Мнимого сопротивления")
	assert_eq(shred_phys, 0.0, "Физическое сопротивление не срезается")

	# След 3: задержка действия на 20% при пробитии уязвимости цели с «Видением конца»
	enemy.toughness = 10.0
	var old_av := enemy.action_value
	ToughnessSystem.apply_weakness_hit(mikhail_e4, enemy, bm, 2.0)
	assert_true(enemy.statuses.toughness_broken, "Стойкость пробита")
	assert_true(enemy.action_value > old_av, "Действие врага задержано после пробоя со статусом «Видение конца»")

func test_mikhail_skill_e_availability_and_mechanics() -> void:
	var bm := BattleManager.new()
	var mikhail := MikhailAbilities.create_unit(0)
	var sicir := SicirAbilities.create_unit(0)
	var enemy1 := _create_dummy_enemy()
	var enemy2 := _create_dummy_enemy()

	# Только Михаил в отряде (Предвестники войны = 1) -> Навык E недоступен
	bm.allies = [mikhail]
	assert_true(not MikhailAbilities.can_use_skill_e(bm), "Навык E недоступен при 1 Предвестнике войны")

	# Михаил + Сицир (Предвестники войны = 2) -> Навык E доступен
	bm.allies = [mikhail, sicir]
	assert_true(MikhailAbilities.can_use_skill_e(bm), "Навык E доступен при 2 Предвестниках войны")

	bm.enemies = [enemy1, enemy2]
	bm.skill_points = 3
	bm.phase = BattleManager.Phase.RUNNING

	MikhailAbilities.execute_skill_e(mikhail, enemy1, bm)
	assert_true(enemy1.has_meta("mikhail_life_drain"), "На врага 1 наложен статус «Вытягивание жизни»")

	# Наложение на врага 2 должно снять статус с врага 1 (одновременно только 1 цель)
	MikhailAbilities.execute_skill_e(mikhail, enemy2, bm)
	assert_true(not enemy1.has_meta("mikhail_life_drain"), "Статус снят с врага 1")
	assert_true(enemy2.has_meta("mikhail_life_drain"), "Статус наложен на врага 2")

func test_mikhail_skill_e_six_attacks_and_trace2() -> void:
	var bm := BattleManager.new()
	var mikhail := MikhailAbilities.create_unit(0)
	var enemy := _create_dummy_enemy()
	bm.allies = [mikhail]
	bm.enemies = [enemy]
	bm.skill_points = 1
	bm.phase = BattleManager.Phase.RUNNING
	enemy.set_meta("mikhail_life_drain", true)
	enemy.set_meta("mikhail_life_drain_hits", 0)

	mikhail.stats.hp = 1000.0 # Неполное ХП

	# Проводим 6 отдельных атак
	for i in range(5):
		bm.current_attack_action_id += 1
		bm.deal_damage(enemy, 2000.0, mikhail, CombatConstants.Element.IMAGINARY, false, "test")
		assert_eq(int(enemy.get_meta("mikhail_life_drain_hits")), i + 1, "Счётчик атак увеличен до %d" % (i + 1))
		assert_true(mikhail.stats.hp > 1000.0, "Атакующий исцелился на 0.5%% урона")

	# 6-я атака должна триггернуть комплишн и След 2 (+3 ОН суммарно)
	var hp_before := mikhail.stats.hp
	bm.current_attack_action_id += 1
	bm.deal_damage(enemy, 2000.0, mikhail, CombatConstants.Element.IMAGINARY, false, "test")

	assert_true(not enemy.has_meta("mikhail_life_drain"), "Статус «Вытягивание жизни» снят после 6 атак")
	assert_true(mikhail.stats.hp > hp_before, "Все союзники исцелены на 10%% СА Михаила")
	assert_true(bm.skill_points >= 4, "Восстановлено 3 ОН (2 базовых + 1 от Следа 2)")

func test_mikhail_ultimate_zone_and_daze_fua() -> void:
	var bm := BattleManager.new()
	var mikhail := MikhailAbilities.create_unit(0)
	var enemy1 := _create_dummy_enemy()
	var enemy2 := _create_dummy_enemy()
	bm.allies = [mikhail]
	bm.enemies = [enemy1, enemy2]
	bm.phase = BattleManager.Phase.RUNNING

	MikhailAbilities.execute_ultimate(mikhail, bm)
	assert_true(MikhailAbilities.is_zone_active(mikhail), "Зона «Течение времени неостановимо» активна")
	assert_eq(int(mikhail.get_meta("mikhail_zone_time_stream_turns")), 3, "Длительность зоны — 3 хода")

	# Действие врага 1: накладывает «Ошеломление»
	MikhailAbilities.on_enemy_action(enemy1, bm)
	assert_true(bool(enemy1.get_meta("mikhail_daze")), "Враг 1 получил статус «Ошеломление»")
	assert_true(not bool(enemy2.get_meta("mikhail_daze", false)), "Враг 2 ещё не ошеломлён")

	# Действие врага 2: все враги ошеломлены -> мгновенная бонус-атака Михаила
	var hp1_before := enemy1.stats.hp
	var hp2_before := enemy2.stats.hp
	MikhailAbilities.on_enemy_action(enemy2, bm)

	assert_true(not enemy1.has_meta("mikhail_daze"), "Ошеломление снято после бонус-атаки")
	assert_true(not enemy2.has_meta("mikhail_daze"), "Ошеломление снято с врага 2")
	assert_true(enemy1.stats.hp < hp1_before, "Враг 1 получил урон от бонус-атаки 130%% СА")
	assert_true(enemy2.stats.hp < hp2_before, "Враг 2 получил урон от бонус-атаки 130%% СА")
	assert_true(enemy1.has_meta("mikhail_def_down_turns") or enemy2.has_meta("mikhail_def_down_turns"), "Наложен срез защиты на 20%%")

func test_mikhail_talent_leadership_and_e6() -> void:
	var bm := BattleManager.new()
	var mikhail_e6 := MikhailAbilities.create_unit(6)
	var enemy := _create_dummy_enemy()
	bm.allies = [mikhail_e6]
	bm.enemies = [enemy]
	bm.phase = BattleManager.Phase.RUNNING

	var init_ehr := mikhail_e6.stats.effect_hit_rate
	var init_crit := mikhail_e6.stats.crit_rate

	# Союзник накладывает ослабления (14 раз)
	for i in range(14):
		MikhailAbilities.on_debuff_applied(enemy, mikhail_e6, bm)
		assert_eq(int(mikhail_e6.get_meta("mikhail_leadership_stacks")), i + 1, "Стаки Лидерства: %d" % (i + 1))
		assert_true(not bool(mikhail_e6.get_meta("mikhail_leadership_locked", false)), "Лидерство пока не заблокировано")

	# 15-й стак блокирует статус и даёт +30% ШПЭ и +15% КШ навсегда
	MikhailAbilities.on_debuff_applied(enemy, mikhail_e6, bm)
	assert_eq(int(mikhail_e6.get_meta("mikhail_leadership_stacks")), 15, "Достигнуто 15 стаков Лидерства")
	assert_true(bool(mikhail_e6.get_meta("mikhail_leadership_locked")), "Лидерство заблокировано")
	assert_true(mikhail_e6.stats.effect_hit_rate >= init_ehr + 0.30 - 0.001, "+30%% ШПЭ получено")
	assert_true(mikhail_e6.stats.crit_rate >= init_crit + 0.15 - 0.001, "+15%% Крит. шанса получено")

	# Проверка E6: игнор 20% защиты
	assert_true(bool(mikhail_e6.get_meta("mikhail_e6_def_ignore", false)), "E6 автоматически выставляет mikhail_e6_def_ignore при 15 стаках")
	var def_mult_e6 := DamageCalculator.get_def_multiplier(mikhail_e6, enemy)
	var mikhail_no_e6 := MikhailAbilities.create_unit(0)
	mikhail_no_e6.set_meta("mikhail_leadership_locked", true)
	var def_mult := DamageCalculator.get_def_multiplier(mikhail_no_e6, enemy)
	assert_true(def_mult_e6 > def_mult, "E6 даёт 20%% игнорирования защиты для зафиксированного Лидерства")

func test_mikhail_trace1_ehr_failure() -> void:
	var bm := BattleManager.new()
	var mikhail := MikhailAbilities.create_unit(0)
	var ally := _create_dummy_enemy()
	ally.is_ally = true
	ally.stats.effect_hit_rate = 0.0
	var enemy := _create_dummy_enemy()
	enemy.stats.effect_res = 1.0 # 100% сопротивление эффектам -> гарантированный промах
	bm.allies = [mikhail, ally]
	bm.enemies = [enemy]
	bm.phase = BattleManager.Phase.RUNNING

	var success := MikhailAbilities.roll_debuff(0.50, ally, enemy, bm)
	assert_true(not success, "ШПЭ проверка не прошла")
	assert_true(ally.has_meta("mikhail_t1_ehr_applied"), "След 1 Михаила сработал")
	assert_true(ally.stats.effect_hit_rate >= 0.60, "ШПЭ союзника повышена на +60%% на 1 ход")

func test_mikhail_technique_and_e2() -> void:
	var bm := BattleManager.new()
	var mikhail_e2 := MikhailAbilities.create_unit(2)
	var ally := _create_dummy_enemy()
	ally.is_ally = true
	var enemy := _create_dummy_enemy()
	bm.allies = [mikhail_e2, ally]
	bm.enemies = [enemy]
	bm.phase = BattleManager.Phase.RUNNING

	# Техника
	MikhailAbilities.apply_technique(bm)
	assert_true(mikhail_e2.has_meta("mikhail_tech_ehr_turns"), "Техника дала бафф ШПЭ Михаилу")
	assert_true(ally.has_meta("mikhail_tech_ehr_turns"), "Техника дала бафф ШПЭ союзнику")

	# E2: +3 энергии при нанесении урона врагу с дебаффами
	enemy.set_meta("mikhail_daze", true) # 1 дебафф
	mikhail_e2.energy = 0.0
	bm.deal_damage(enemy, 1000.0, mikhail_e2, CombatConstants.Element.IMAGINARY, false, "attack")
	assert_true(mikhail_e2.energy >= 3.0, "E2 восстановил 3 энергии при атаке врага с ослаблением")

func test_mikhail_info_provider_and_badges() -> void:
	var bm := BattleManager.new()
	var mikhail: CombatUnit = MikhailAbilities.create_unit(0)
	var enemy: CombatUnit = _create_dummy_enemy()
	mikhail.set_meta("mikhail_leadership_stacks", 15)
	mikhail.set_meta("mikhail_leadership_locked", true)
	mikhail.set_meta("mikhail_zone_time_stream_turns", 3)
	
	enemy.set_meta("mikhail_vision_of_end_turns", 2)
	enemy.set_meta("mikhail_life_drain", true)
	enemy.set_meta("mikhail_life_drain_hits", 4)
	enemy.set_meta("mikhail_daze", true)
	enemy.set_meta("mikhail_def_down_turns", 1)

	var ally_info: String = BattleInfoProvider.get_statuses_text(mikhail, [mikhail])
	assert_true(ally_info.contains("Лидерство x15"), "Инфо союзника содержит Лидерство x15")
	assert_true(ally_info.contains("Течение времени неостановимо"), "Инфо союзника содержит Зону Сверхспособности")

	var enemy_info: String = BattleInfoProvider.get_statuses_text(enemy, [mikhail])
	assert_true(enemy_info.contains("Видение конца"), "Инфо врага содержит «Видение конца»")
	assert_true(enemy_info.contains("Вытягивание жизни"), "Инфо врага содержит «Вытягивание жизни»")
	assert_true(enemy_info.contains("Ошеломление"), "Инфо врага содержит «Ошеломление»")
	assert_true(enemy_info.contains("Снижение защиты"), "Инфо врага содержит «Снижение защиты»")

	var debuff_count: int = bm.get_unit_debuff_count(enemy)
	assert_true(debuff_count >= 4, "Все 4 дебаффа Михаила учитываются в get_unit_debuff_count (получено: %d)" % debuff_count)

	# Проверка разделения описаний способностей
	var q_text := BattleInfoProvider.get_single_skill_text(mikhail, "skill_q")
	assert_true(q_text.contains("Навык Q"), "Текст тултипа Q содержит «Навык Q»")
	assert_true(not q_text.contains("Навык E"), "Текст тултипа Q НЕ содержит «Навык E» (нет смешивания!)")
	assert_true(not q_text.contains("Сверхспособность"), "Текст тултипа Q НЕ содержит «Сверхспособность»")
	assert_true(not q_text.contains("Талант"), "Текст тултипа Q НЕ содержит «Талант»")

	var e_text := BattleInfoProvider.get_single_skill_text(mikhail, "skill_e")
	assert_true(e_text.contains("Навык E"), "Текст тултипа E содержит «Навык E»")
	assert_true(not e_text.contains("Навык Q"), "Текст тултипа E НЕ содержит «Навык Q»")
	assert_true(not e_text.contains("Сверхспособность"), "Текст тултипа E НЕ содержит «Сверхспособность»")

	# Безопасность при target == null (проверка отсутствия краша)
	bm.enemies = [enemy]
	MikhailAbilities.execute_skill_q(mikhail, null, bm)
	MikhailAbilities.execute_skill_e(mikhail, null, bm)
	MikhailAbilities.execute_basic_attack(mikhail, null, bm)
	assert_true(true, "Умения Михаила безопасно отрабатывают при target == null")

	# Проверка автоматического наложения E4
	var mikhail_e4 := MikhailAbilities.create_unit(4)
	enemy.remove_meta("mikhail_e4_res_shred")
	MikhailAbilities.execute_skill_q(mikhail_e4, enemy, bm)
	assert_true(bool(enemy.get_meta("mikhail_e4_res_shred", false)), "E4 автоматически накладывает mikhail_e4_res_shred на цель")
