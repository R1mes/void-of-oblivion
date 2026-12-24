extends Node

var tests_passed: int = 0
var tests_failed: int = 0

const AntimatterSlave = preload("res://scripts/enemies/antimatter_slave.gd")
const Insurgent = preload("res://scripts/enemies/insurgent.gd")
const KyleRebelLeader = preload("res://scripts/enemies/kyle_rebel_leader.gd")
const MemospriteSystem = preload("res://scripts/combat/memosprite/memosprite_system.gd")

func _ready() -> void:
	print("\n========================================================")
	print("  ЗАПУСК ТЕСТОВ: УРОВНИ 51-60 И НОВЫЙ КОНТЕНТ БЕЗДНЫ")
	print("========================================================\n")
	
	test_1_level_spawns_and_kyle_rules()
	test_2_cycle_limits()
	test_3_star_rewards_and_progression()
	test_4_anomalies_and_super_break_buffs()
	test_5_memosprite_speed_and_toughness_rules()
	test_6_level_break_reactions()
	test_7_main_menu_map_and_milestones()
	
	print("\n--------------------------------------------------------")
	print("  РЕЗУЛЬТАТ: Пройдено: %d / %d  (Ошибок: %d)" % [tests_passed, tests_passed + tests_failed, tests_failed])
	print("========================================================\n")
	
	if tests_failed > 0:
		get_tree().quit(1)
	else:
		get_tree().quit(0)

func _assert_true(cond: bool, msg: String) -> void:
	if cond:
		print("  [PASS] %s" % msg)
		tests_passed += 1
	else:
		print("  [FAIL] %s" % msg)
		tests_failed += 1

func _create_dummy_hero(id: String = "hero1") -> CombatUnit:
	var hero := CombatUnit.new()
	hero.setup_from_template({
		"id": id,
		"name": "Тестовый Герой",
		"element": CombatConstants.Element.QUANTUM,
		"path": CombatConstants.Path.DESTRUCTION,
		"is_ally": true,
		"stats": {
			"hp": 10000.0,
			"atk": 2000.0,
			"def": 800.0,
			"spd": 100.0,
			"crit_rate": 0.05,
			"crit_dmg": 0.50,
			"effect_res": 0.10,
		},
		"toughness": 100.0,
		"weaknesses": []
	})
	return hero

func test_1_level_spawns_and_kyle_rules() -> void:
	for lvl in range(51, 61):
		var lvl_id := "level_%d" % lvl
		var bm := BattleManager.new()
		LevelManager.setup_level_battle(lvl_id, bm)
		
		_assert_true(bm.enemies.size() >= 3, "%s spawned at least 3 enemies" % lvl_id)
		_assert_true(bm.skill_points == 3, "%s started with 3 skill points" % lvl_id)
		
		if lvl == 55:
			_assert_true(bm.enemies[0].id == "chronomaster_boss", "Level 55 contains ChronomasterBoss (Naama Mini-Boss)")
		elif lvl == 58:
			_assert_true(bm.enemies[0].id == "velzebul_boss", "Level 58 contains VelzebulBoss (Boss)")
			_assert_true(bm.enemies[0].has_meta("phase_2_hp"), "Level 58 Velzebul has Phase 2 metadata")
		elif lvl == 60:
			_assert_true(bm.enemies[0].id == "chronomaster_boss", "Level 60 contains ChronomasterBoss (Naama Final Boss)")
			_assert_true(bm.enemies[0].has_meta("phase_2_hp"), "Level 60 Naama has Phase 2 metadata")
			_assert_true(float(bm.enemies[0].get_meta("phase_2_hp")) >= 1600000.0, "Level 60 Naama has scaled final boss HP")

func test_2_cycle_limits() -> void:
	var bm := BattleManager.new()
	bm.battle_mode = "level_51"
	_assert_true(bm.get_cycle_limit() == 18, "level_51 cycle limit is 18")
	bm.battle_mode = "level_52"
	_assert_true(bm.get_cycle_limit() == 18, "level_52 cycle limit is 18")
	bm.battle_mode = "level_53"
	_assert_true(bm.get_cycle_limit() == 18, "level_53 cycle limit is 18")
	bm.battle_mode = "level_54"
	_assert_true(bm.get_cycle_limit() == 19, "level_54 cycle limit is 19")
	bm.battle_mode = "level_55"
	_assert_true(bm.get_cycle_limit() == 19, "level_55 cycle limit is 19 (Mini-Boss)")
	bm.battle_mode = "level_56"
	_assert_true(bm.get_cycle_limit() == 18, "level_56 cycle limit is 18")
	bm.battle_mode = "level_57"
	_assert_true(bm.get_cycle_limit() == 19, "level_57 cycle limit is 19")
	bm.battle_mode = "level_58"
	_assert_true(bm.get_cycle_limit() == 20, "level_58 cycle limit is 20")
	bm.battle_mode = "level_59"
	_assert_true(bm.get_cycle_limit() == 19, "level_59 cycle limit is 19")
	bm.battle_mode = "level_60"
	_assert_true(bm.get_cycle_limit() == 22, "level_60 cycle limit is 22 (Final Boss)")

func test_3_star_rewards_and_progression() -> void:
	TeamConfig.reset()
	TeamConfig.current_level_progress = 51
	TeamConfig.coins = 0
	TeamConfig.shine = 0
	
	# Прохождение 51 уровня на 3 звезды за 8 циклов
	var bm51 := BattleManager.new()
	bm51.accumulated_av = 150.0 + 7 * 100.0 # 8 циклов
	LevelManager.current_level_id = "level_51"
	LevelManager.on_battle_ended(true, bm51)
	_assert_true(TeamConfig.level_stars.get("level_51", 0) == 3, "level_51 3 stars awarded")
	_assert_true(TeamConfig.shine == 3, "level_51 awarded 3 shine")
	_assert_true(TeamConfig.coins == 150, "level_51 awarded 150 coins (50 per star)")
	_assert_true(TeamConfig.current_level_progress == 52, "progress advanced to 52")
	
	# Прохождение 55 уровня (Мини-босс) на 3 звезды за 9 циклов
	TeamConfig.coins = 0
	TeamConfig.shine = 0
	var bm55 := BattleManager.new()
	bm55.accumulated_av = 150.0 + 8 * 100.0 # 9 циклов
	LevelManager.current_level_id = "level_55"
	LevelManager.on_battle_ended(true, bm55)
	_assert_true(TeamConfig.level_stars.get("level_55", 0) == 3, "level_55 3 stars awarded")
	_assert_true(TeamConfig.shine == 7, "level_55 awarded 7 shine")
	_assert_true(TeamConfig.coins == 150 + 1000, "level_55 awarded 150 + 1000 bonus coins")
	_assert_true(TeamConfig.current_level_progress == 56, "progress advanced to 56")
	
	# Прохождение 60 уровня (Финальный босс) на 3 звезды за 11 циклов
	TeamConfig.coins = 0
	TeamConfig.shine = 0
	var bm60 := BattleManager.new()
	bm60.accumulated_av = 150.0 + 10 * 100.0 # 11 циклов
	LevelManager.current_level_id = "level_60"
	LevelManager.on_battle_ended(true, bm60)
	_assert_true(TeamConfig.level_stars.get("level_60", 0) == 3, "level_60 3 stars awarded")
	_assert_true(TeamConfig.shine == 15, "level_60 awarded 15 shine")
	_assert_true(TeamConfig.coins == 150 + 3000, "level_60 awarded 150 + 3000 bonus coins")
	_assert_true(TeamConfig.current_level_progress == 61, "progress advanced to 61 (campaign finished)")

func test_4_anomalies_and_super_break_buffs() -> void:
	var bm := BattleManager.new()
	TeamConfig.reset()
	TeamConfig.battle_mode = "level_51"
	var hero_build := TeamConfig.get_saved_build("vika")
	bm.start_battle([hero_build], "vika")
	
	var hero: CombatUnit = bm.allies[0]
	_assert_true(hero.has_meta("level51_sb_boost"), "level_51 sets level51_sb_boost meta on battle start")
	_assert_true(hero.stats.break_effect >= 1.00, "level_51 increases break effect by +100%")
	
	var enemy := Insurgent.create_unit(0)
	enemy.statuses.toughness_broken = true
	var sb_dmg_l51: float = DamageCalculator.calc_super_break_damage(hero, enemy, 30.0)
	
	hero.remove_meta("level51_sb_boost")
	var sb_dmg_base: float = DamageCalculator.calc_super_break_damage(hero, enemy, 30.0)
	_assert_true(sb_dmg_l51 > sb_dmg_base, "level51_sb_boost gives higher Super Break damage")
	
	# Проверка других уровней в DamageCalculator
	hero.set_meta("level54_sb_boost", true)
	var sb_dmg_l54: float = DamageCalculator.calc_super_break_damage(hero, enemy, 30.0)
	hero.remove_meta("level54_sb_boost")
	
	hero.set_meta("level60_sb_boost", true)
	var sb_dmg_l60: float = DamageCalculator.calc_super_break_damage(hero, enemy, 30.0)
	hero.remove_meta("level60_sb_boost")
	_assert_true(sb_dmg_l60 > sb_dmg_l54 and sb_dmg_l54 > sb_dmg_base, "Super Break scaling holds: L60 > L54 > Base")
	
	# Проверка 57 уровня: игнорирование защиты
	hero.set_meta("level57_broken_buff", true)
	var def_mult_l57: float = DamageCalculator.get_def_multiplier(hero, enemy, 0.45)
	var def_mult_base: float = DamageCalculator.get_def_multiplier(hero, enemy, 0.0)
	_assert_true(def_mult_l57 > def_mult_base, "Level 57 45% DEF ignore significantly increases def multiplier")

func test_5_memosprite_speed_and_toughness_rules() -> void:
	var bm := BattleManager.new()
	var hero := _create_dummy_hero("rimes_owner")
	bm.allies.append(hero)
	
	# 1. Тест скорости Духа Памяти на 52 уровне
	bm.battle_mode = "level_52"
	var def_paws := MemospriteDefinition.new()
	def_paws.id = "antimatter_paws"
	def_paws.display_name = "Лапы Ничто"
	def_paws.base_speed = 100.0
	
	var sprite: Memosprite = MemospriteSystem.summon(hero, def_paws, bm)
	_assert_true(sprite != null, "memosprite summoned successfully")
	_assert_true(sprite.stats.spd >= 150.0, "memosprite speed on level 52 boosted by 50%% (expected >= 150, got %.1f)" % sprite.stats.spd)
	
	# 2. Тест игнорирования уязвимости на 60 уровне
	bm.battle_mode = "level_60"
	var target_enemy := CombatUnit.new()
	target_enemy.setup_from_template({
		"id": "target_ice_only",
		"name": "Враг только с ледяной уязвимостью",
		"element": CombatConstants.Element.ICE,
		"path": CombatConstants.Path.DESTRUCTION,
		"is_ally": false,
		"stats": { "hp": 100000.0, "atk": 1000.0, "def": 500.0, "spd": 100.0, "crit_rate": 0.0, "crit_dmg": 0.0, "effect_res": 0.0 },
		"toughness": 100.0,
		"weaknesses": [CombatConstants.Element.ICE] # Нет Кванта
	})
	bm.enemies.append(target_enemy)
	
	# Атака квантового духа памяти по цели без квантовой уязвимости на level_60
	sprite.element = CombatConstants.Element.QUANTUM
	var initial_tgh: float = target_enemy.toughness
	ToughnessSystem.apply_weakness_hit(sprite, target_enemy, bm)
	_assert_true(target_enemy.toughness < initial_tgh, "Level 60 anomaly allows Memosprite to reduce toughness regardless of weakness")
	
	# 3. Тест снятия 2 стаков Завесы Кайла на 55 уровне
	bm.battle_mode = "level_55"
	var kyle: CombatUnit = KyleRebelLeader.create_unit(0)
	bm.enemies.clear()
	bm.enemies.append(kyle)
	_assert_true(int(kyle.get_meta("rebellion_veil_stacks", 0)) == 3, "Kyle starts with 3 veil stacks")
	
	bm.deal_damage(kyle, 1000.0, sprite, CombatConstants.Element.QUANTUM, false)
	# Должно списать 1 стандартно + 1 за аномалию 55 = 2 стака снято, остался 1
	var remaining_veil: int = int(kyle.get_meta("rebellion_veil_stacks", 0))
	_assert_true(remaining_veil == 1, "Level 55 Memosprite attack stripped 2 veil stacks (expected 1, got %d)" % remaining_veil)

func test_6_level_break_reactions() -> void:
	# 1. Level 51: Пробитие продвигает на 25% и даёт 1 ОН
	var bm51 := BattleManager.new()
	var hero := _create_dummy_hero("hero51")
	bm51.allies.append(hero)
	bm51.battle_mode = "level_51"
	bm51.skill_points = 2
	var enemy51 := AntimatterSlave.create_unit(0)
	bm51.enemies.append(enemy51)
	
	bm51.break_enemy_toughness(enemy51, hero)
	_assert_true(bm51.skill_points == 3, "Level 51 break gave +1 Skill Point")
	
	# 2. Level 58: Пробитие Вельзевул задерживает ход на 60%
	var bm58 := BattleManager.new()
	bm58.allies.append(hero)
	bm58.battle_mode = "level_58"
	var velz := VelzebulBoss.create_unit()
	bm58.enemies.append(velz)
	bm58.break_enemy_toughness(velz, hero)
	_assert_true(velz.action_value > 0.0, "Level 58 break delayed Velzebul")

	# 3. Level 60: Пробитие Наамы задерживает её на 80 AV, дает 3 ОН и 50 энергии всему отряду
	var bm60 := BattleManager.new()
	hero.energy = 0.0
	bm60.allies.append(hero)
	bm60.battle_mode = "level_60"
	bm60.skill_points = 1
	var naama60 := ChronomasterBoss.create_unit(0)
	bm60.enemies.append(naama60)
	
	bm60.break_enemy_toughness(naama60, hero)
	_assert_true(bm60.skill_points == 4, "Level 60 break gave 3 Skill Points (1 -> 4)")
	_assert_true(hero.energy >= 50.0, "Level 60 break restored 50 energy to hero")

func test_7_main_menu_map_and_milestones() -> void:
	var scene = load("res://scenes/main_menu/main_menu.tscn")
	_assert_true(scene != null, "main_menu.tscn loads")
	var menu = scene.instantiate()
	add_child(menu)
	
	# 1. Проверка карты уровней
	var map = menu.LevelMapControl.new()
	map._ready()
	_assert_true(map.points.size() >= 60, "LevelMapControl generated at least 60 points for campaign levels")
	map.queue_free()
	
	# 2. Проверка модалки наград за звёзды
	TeamConfig.reset()
	TeamConfig.level_stars.clear()
	for i in range(1, 61):
		TeamConfig.level_stars["level_%d" % i] = 3
	_assert_true(TeamConfig.get_total_stars() == 180, "Total stars can reach 180 (60 * 3)")
	
	# 3. Проверка превью информации для уровней 51-60
	for lvl in range(51, 61):
		menu._update_level_preview_info(lvl)
		_assert_true(menu.level_task_label.text.contains("Задание:"), "Level %d task label configured" % lvl)
		_assert_true(menu.level_enemies_label.text.length() > 0, "Level %d enemies label configured" % lvl)
		_assert_true(menu.level_rewards_label.text.contains("Награда:"), "Level %d rewards label configured" % lvl)
		
	menu.queue_free()
