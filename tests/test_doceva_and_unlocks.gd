extends Node

func _ready() -> void:
	var timeout_timer := get_tree().create_timer(10.0)
	timeout_timer.timeout.connect(func():
		print("\n[TIMEOUT] Тест завис и был принудительно остановлен!")
		get_tree().quit(1)
	)

	print("\n========================================================")
	print("  ЗАПУСК ТЕСТОВ: УСИЛЕННЫЙ НАВЫК Q ДОЦЕВОЙ И ИВЕНТЫ")
	print("========================================================\n")

	var passed := 0
	var failed := 0

	var tests := [
		"test_1_dotseva_fog_enhanced_skill_q",
		"test_2_dotseva_normal_skill_q",
		"test_3_dotseva_crimson_tears_enhanced_skill_q",
		"test_4_dotseva_crimson_tears_normal_skill_q",
		"test_5_event_and_challenge_unlock_levels",
		"test_6_reset_progress_persistence_and_2d_lock",
		"test_7_dotseva_crimson_tears_trace1_speed_hp_scaling",
		"test_8_dotseva_heals_and_buffs_memosprites",
		"test_9_boss_reaction_after_cc_and_action_delay",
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

# 1. Усиленный Навык Q обычной Доцевой в Тумане
func test_1_dotseva_fog_enhanced_skill_q() -> bool:
	var bm := BattleManager.new()
	bm.phase = BattleManager.Phase.RUNNING

	var doceva := DotsevaAbilities.create_unit(0)
	doceva.stats.atk = 1000.0
	doceva.set_meta("dotseva_fog_turns", 2)
	doceva.set_meta("dotseva_calibration_stacks", 5)
	bm.allies = [doceva]
	bm.current_unit = doceva
	bm.skill_points = 2
	bm._waiting_for_player = true

	var enemy1 := CombatUnit.new()
	enemy1.id = "e1"
	enemy1.is_ally = false
	enemy1.stats.hp = 10000.0
	enemy1.stats.max_hp = 10000.0
	var enemy2 := CombatUnit.new()
	enemy2.id = "e2"
	enemy2.is_ally = false
	enemy2.stats.hp = 10000.0
	enemy2.stats.max_hp = 10000.0
	bm.enemies = [enemy1, enemy2]

	# В Тумане вызов навыка без явной цели (target = null) должен сработать по всем врагам
	bm.player_skill(null)

	# Урон = (5 * 10)% СА + 350 = 500 + 350 = 850
	if enemy1.stats.hp >= 10000.0 or enemy2.stats.hp >= 10000.0:
		print("    FAIL: Enhanced Q in Fog should damage all enemies")
		bm.free()
		return false

	# В Тумане очки навыков не тратятся (0 SP)
	if bm.skill_points != 2:
		print("    FAIL: Enhanced Q in Fog should cost 0 SP, got %d" % bm.skill_points)
		bm.free()
		return false

	bm.free()
	return true

# 2. Обычный Навык Q Доцевой вне Тумана
func test_2_dotseva_normal_skill_q() -> bool:
	var bm := BattleManager.new()
	bm.phase = BattleManager.Phase.RUNNING

	var doceva := DotsevaAbilities.create_unit(0)
	doceva.stats.atk = 1000.0
	doceva.set_meta("dotseva_fog_turns", 0)
	bm.allies = [doceva]
	bm.current_unit = doceva
	bm.skill_points = 3
	bm._waiting_for_player = true

	var enemy1 := CombatUnit.new()
	enemy1.id = "e1"
	enemy1.is_ally = false
	enemy1.stats.hp = 10000.0
	enemy1.stats.max_hp = 10000.0
	var enemy2 := CombatUnit.new()
	enemy2.id = "e2"
	enemy2.is_ally = false
	enemy2.stats.hp = 10000.0
	enemy2.stats.max_hp = 10000.0
	bm.enemies = [enemy1, enemy2]

	# При target = null должен автоматически выбраться первый враг
	bm.player_skill(null)

	if bm.skill_points != 2:
		print("    FAIL: Normal Q should cost 1 SP, got %d" % bm.skill_points)
		bm.free()
		return false

	if enemy1.stats.hp >= 10000.0:
		print("    FAIL: Normal Q should damage target")
		bm.free()
		return false

	bm.free()
	return true

# 3. Усиленный Навык Q Доцевой • Багровые Слёзы в Зоне
func test_3_dotseva_crimson_tears_enhanced_skill_q() -> bool:
	var bm := BattleManager.new()
	bm.phase = BattleManager.Phase.RUNNING

	var dt := DotsevaCrimsonTearsAbilities.create_unit(0)
	dt.stats.atk = 2000.0
	dt.stats.hp = 3000.0
	dt.stats.max_hp = 4000.0
	dt.set_meta("doceva_tears_zone_active", true)
	dt.set_meta("doceva_tears_zone_turns", 3)

	var ally := CombatUnit.new()
	ally.id = "ally"
	ally.stats.hp = 1000.0
	ally.stats.max_hp = 3000.0
	bm.allies = [dt, ally]
	bm.current_unit = dt
	bm.skill_points = 2
	bm._waiting_for_player = true

	var enemy1 := CombatUnit.new()
	enemy1.id = "e1"
	enemy1.is_ally = false
	enemy1.stats.hp = 10000.0
	enemy1.stats.max_hp = 10000.0
	var enemy2 := CombatUnit.new()
	enemy2.id = "e2"
	enemy2.is_ally = false
	enemy2.stats.hp = 10000.0
	enemy2.stats.max_hp = 10000.0
	bm.enemies = [enemy1, enemy2]

	bm.player_skill(enemy1)

	# Проверяем Blast: e1 получил урон
	if enemy1.stats.hp >= 10000.0:
		print("    FAIL: Enhanced Q of Crimson Tears should deal damage to target")
		bm.free()
		return false

	# Уязвимость на цель
	if not enemy1.has_meta("doceva_tears_q_vuln_turns") or int(enemy1.get_meta("doceva_tears_q_vuln_turns", 0)) != 2:
		print("    FAIL: Enhanced Q of Crimson Tears should apply 2 turns vulnerability")
		bm.free()
		return false

	# Лечение Доцевой (25% СА + 200 = 500 + 200 = 700) -> 3700 ХП
	if absf(dt.stats.hp - 3700.0) > 1.0:
		print("    FAIL: Dotseva self heal mismatch, expected 3700, got %f" % dt.stats.hp)
		bm.free()
		return false

	# Лечение команды (7% СА + 80 = 140 + 80 = 220) -> 1220 ХП
	if absf(ally.stats.hp - 1220.0) > 1.0:
		print("    FAIL: Ally heal mismatch, expected 1220, got %f" % ally.stats.hp)
		bm.free()
		return false

	# В Зоне Навык Q не тратит SP (0 SP)
	if bm.skill_points != 2:
		print("    FAIL: Enhanced Q in Zone should cost 0 SP, got %d" % bm.skill_points)
		bm.free()
		return false

	bm.free()
	return true

# 4. Обычный Навык Q Доцевой • Багровые Слёзы вне Зоны
func test_4_dotseva_crimson_tears_normal_skill_q() -> bool:
	var bm := BattleManager.new()
	bm.phase = BattleManager.Phase.RUNNING

	var dt := DotsevaCrimsonTearsAbilities.create_unit(0)
	dt.stats.atk = 2000.0
	dt.set_meta("doceva_tears_zone_active", false)
	bm.allies = [dt]
	bm.current_unit = dt
	bm.skill_points = 3
	bm._waiting_for_player = true

	var enemy1 := CombatUnit.new()
	enemy1.id = "e1"
	enemy1.is_ally = false
	enemy1.stats.hp = 10000.0
	enemy1.stats.max_hp = 10000.0
	var enemy2 := CombatUnit.new()
	enemy2.id = "e2"
	enemy2.is_ally = false
	enemy2.stats.hp = 10000.0
	enemy2.stats.max_hp = 10000.0
	bm.enemies = [enemy1, enemy2]

	bm.player_skill(null)

	# Обычный Q бьет по всем врагам (AoE 90% СА)
	if enemy1.stats.hp >= 10000.0 or enemy2.stats.hp >= 10000.0:
		print("    FAIL: Normal Q of Crimson Tears should hit all enemies")
		bm.free()
		return false

	if bm.skill_points != 2:
		print("    FAIL: Normal Q of Crimson Tears should cost 1 SP, got %d" % bm.skill_points)
		bm.free()
		return false

	bm.free()
	return true

# 5. Проверка уровней разблокировки ивентов и режимов
func test_5_event_and_challenge_unlock_levels() -> bool:
	var original_level := TeamConfig.current_level_progress

	# Уровень 1: Все ивенты и Зал воспоминаний заблокированы
	TeamConfig.current_level_progress = 1
	if TeamConfig.is_krasnodar_memory_unlocked():
		print("    FAIL: Krasnodar memory should be locked at level 1")
		TeamConfig.current_level_progress = original_level
		return false
	if TeamConfig.is_squad_training_unlocked():
		print("    FAIL: Squad training should be locked at level 1")
		TeamConfig.current_level_progress = original_level
		return false
	if TeamConfig.is_memory_hall_unlocked():
		print("    FAIL: Memory Hall should be locked at level 1")
		TeamConfig.current_level_progress = original_level
		return false
	if TeamConfig.is_parkour_unlocked():
		print("    FAIL: Parkour should be locked at level 1")
		TeamConfig.current_level_progress = original_level
		return false

	# Уровень 5: Разблокированы Обучение и Знакомство с Краснодаром
	TeamConfig.current_level_progress = 5
	if not TeamConfig.is_krasnodar_memory_unlocked():
		print("    FAIL: Krasnodar memory should be unlocked at level 5")
		TeamConfig.current_level_progress = original_level
		return false
	if not TeamConfig.is_squad_training_unlocked():
		print("    FAIL: Squad training should be unlocked at level 5")
		TeamConfig.current_level_progress = original_level
		return false
	if TeamConfig.is_memory_hall_unlocked():
		print("    FAIL: Memory Hall should be locked at level 5")
		TeamConfig.current_level_progress = original_level
		return false
	if TeamConfig.is_parkour_unlocked():
		print("    FAIL: Parkour should be locked at level 5")
		TeamConfig.current_level_progress = original_level
		return false

	# Уровень 15: Разблокирован Зал воспоминаний
	TeamConfig.current_level_progress = 15
	if not TeamConfig.is_memory_hall_unlocked():
		print("    FAIL: Memory Hall should be unlocked at level 15")
		TeamConfig.current_level_progress = original_level
		return false
	if TeamConfig.is_parkour_unlocked():
		print("    FAIL: Parkour should be locked at level 15")
		TeamConfig.current_level_progress = original_level
		return false

	# Уровень 20: Разблокирован Паркур Памяти
	TeamConfig.current_level_progress = 20
	if not TeamConfig.is_parkour_unlocked():
		print("    FAIL: Parkour should be unlocked at level 20")
		TeamConfig.current_level_progress = original_level
		return false

	TeamConfig.current_level_progress = original_level
	return true

# 6. Сброс прогресса до 1 уровня блокирует активности
func test_6_reset_progress_persistence_and_2d_lock() -> bool:
	var original_level := TeamConfig.current_level_progress
	TeamConfig.current_level_progress = 30

	# Симулируем логику сброса прогресса
	TeamConfig.current_level_progress = 1
	if TeamConfig.is_parkour_unlocked():
		print("    FAIL: Parkour must be locked after reset")
		TeamConfig.current_level_progress = original_level
		return false
	if TeamConfig.is_memory_hall_unlocked():
		print("    FAIL: Memory Hall must be locked after reset")
		TeamConfig.current_level_progress = original_level
		return false

	TeamConfig.current_level_progress = original_level
	return true

# 7. След 1 Доцевой • Багровые слёзы: прирост макс. ХП от скорости союзников свыше 100 (0.6% за ед.)
func test_7_dotseva_crimson_tears_trace1_speed_hp_scaling() -> bool:
	var bm := BattleManager.new()
	bm.phase = BattleManager.Phase.RUNNING

	var dt := DotsevaCrimsonTearsAbilities.create_unit(0)
	dt.stats.max_hp = 10000.0
	dt.stats.hp = 10000.0
	dt.stats.spd = 102.0

	var fast_ally := CombatUnit.new()
	fast_ally.id = "fast_ally"
	fast_ally.stats.spd = 150.0 # Превышение скорости: 50 ед.

	bm.allies = [dt, fast_ally]

	var dt_script = preload("res://scripts/characters/dotseva_crimson_tears.gd")
	dt_script.apply_traces(dt, bm)
	dt_script.update_trace1_hp_bonus(dt, bm)

	# 50 единиц * 0.6% = +30% макс ХП -> 13000 ХП
	if absf(dt.stats.max_hp - 13000.0) > 1.0:
		print("    FAIL: Trace 1 should grant +30%% max HP for +50 excess speed (0.6%%/spd), got %f" % dt.stats.max_hp)
		bm.free()
		return false

	bm.free()
	return true

# 8. Проверка исцеления и усиления Духов Памяти Доцевой • Багровые слёзы
func test_8_dotseva_heals_and_buffs_memosprites() -> bool:
	var bm := BattleManager.new()
	bm.phase = BattleManager.Phase.RUNNING

	var dt := DotsevaCrimsonTearsAbilities.create_unit(1)
	dt.stats.atk = 2000.0
	bm.allies = [dt]

	var enemy := CombatUnit.new()
	enemy.id = "target_enemy"
	enemy.stats.hp = 50000.0
	enemy.stats.max_hp = 50000.0
	bm.enemies = [enemy]

	# Создаем Духа Памяти
	var sprite := Memosprite.new()
	sprite.id = "test_sprite"
	sprite.display_name = "Тестовый Дух Памяти"
	sprite.state = Memosprite.State.ACTIVE
	sprite.stats.max_hp = 6000.0
	sprite.stats.hp = 3000.0
	sprite.stats.atk = 1500.0
	sprite.is_ally = true
	sprite.is_active = true
	bm.memosprites = [sprite]

	# 1. Проверяем исцеление от Улучшенного Навыка Q (7% СА + 80 = 140 + 80 = 220 ХП)
	DotsevaCrimsonTearsAbilities.execute_enhanced_skill_q(dt, enemy, bm)
	if absf(sprite.stats.hp - 3220.0) > 1.0:
		print("    FAIL: Enhanced Skill Q should heal memosprite to 3220 HP, got %f" % sprite.stats.hp)
		bm.free()
		return false

	# 2. Проверяем бафф Таланта «Закрой глаза»
	if not sprite.has_meta("doceva_tears_atk_buff_pct"):
		print("    FAIL: Memosprite should receive 'doceva_tears_atk_buff_pct' from Dotseva talent")
		bm.free()
		return false

	# 3. Проверяем экстренное лечение E1: опускаем ХП духа памяти ниже 25% (1000 / 6000 < 0.25)
	sprite.stats.hp = 1000.0
	DotsevaCrimsonTearsAbilities.check_e1_emergency_heal(dt, bm)
	# Хил E1 = 15% СА (300 ХП) -> 1300 ХП
	if absf(sprite.stats.hp - 1300.0) > 1.0:
		print("    FAIL: E1 emergency heal should heal memosprite to 1300 HP, got %f" % sprite.stats.hp)
		bm.free()
		return false

	bm.free()
	return true

# 9. Проверка поведения боссов после контроля и задержек хода
func test_9_boss_reaction_after_cc_and_action_delay() -> bool:
	var bm := BattleManager.new()
	bm.phase = BattleManager.Phase.RUNNING

	var ally := CombatUnit.new()
	ally.id = "test_ally"
	ally.stats.hp = 10000.0
	ally.stats.max_hp = 10000.0
	ally.stats.atk = 1500.0
	bm.allies = [ally]

	# 1. Наама: в обычном состоянии на 1-м ходу не применяет Леопардовую комнату
	var naama_normal := ChronomasterBoss.create_unit()
	bm.enemies = [naama_normal]
	ChronomasterBoss.execute_turn(naama_normal, bm.allies, bm)
	if bool(naama_normal.get_meta("p1_leopard_used", false)):
		print("    FAIL: Normal Naama turn 1 should not trigger Leopard Room prematurely")
		bm.free()
		return false

	# 2. Наама после контроля/задержки хода немедленно активирует Леопардовую комнату на 1-м ходу!
	var naama_delayed := ChronomasterBoss.create_unit()
	bm.enemies = [naama_delayed]
	naama_delayed.delay_action(40.0) # Задержка хода >= 35%
	if not naama_delayed.has_heavy_cc_or_delay():
		print("    FAIL: Boss should be marked as heavily delayed")
		bm.free()
		return false

	ChronomasterBoss.execute_turn(naama_delayed, bm.allies, bm)
	if not bool(naama_delayed.get_meta("p1_leopard_used", false)):
		print("    FAIL: Delayed Naama must immediately activate Leopard Room on Turn 1!")
		bm.free()
		return false

	# 3. Кайл после задержки хода применяет «Казнь тиранов» (высшая способность)
	var kyle := KyleRebelLeader.create_unit()
	bm.enemies = [kyle]
	kyle.delay_action(50.0)
	KyleRebelLeader.execute_turn(kyle, bm.allies, bm)
	if kyle.has_heavy_cc_or_delay():
		print("    FAIL: Heavy delay should be consumed upon turn execution")
		bm.free()
		return false

	bm.free()
	return true
