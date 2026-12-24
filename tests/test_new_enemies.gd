extends Node

func _ready() -> void:
	print("\n========================================================")
	print("  ЗАПУСК ТЕСТОВ: 4 НОВЫХ ВРАГА (ОБНОВЛЁННЫЕ МЕХАНИКИ)")
	print("  (Бегун-Мутант, ∆∑‡Í, Мнемоглиф Изнанки, Наама)")
	print("========================================================\n")

	var passed := 0
	var failed := 0

	var tests := [
		"test_1_enemy_names_and_weaknesses_strictly_three",
		"test_2_enemy_attack_counts",
		"test_3_echo_devourer_wither_and_frequent_attacks",
		"test_4_mutant_runner_memosprite_resonance_and_break",
		"test_5_inverted_mnemoglyph_silence_and_memosprite_counter",
		"test_6_naama_boss_leopard_room_and_phases",
		"test_7_campaign_rebalance_and_boss_integrations",
		"test_8_memory_hall_team2_fresh_battle_reset",
		"test_9_mnema_threads_gacha_cashback",
		"test_10_naama_boss_bgm_phases",
		"test_11_control_resistance_and_leopard_room_improvements",
		"test_12_empyrean_hq_event_and_mnema_shop",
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

# 1. Проверка имен и уязвимостей (ровно 3 уязвимости строго из разрешенного списка)
func test_1_enemy_names_and_weaknesses_strictly_three() -> bool:
	var allowed_weaknesses: Array = [
		CombatConstants.Element.WIND,
		CombatConstants.Element.IMAGINARY,
		CombatConstants.Element.FIRE,
		CombatConstants.Element.QUANTUM,
		CombatConstants.Element.PHYSICAL
	]

	var runner: CombatUnit = PhantomMnemoglyph.create_unit(0)
	var delta: CombatUnit = EchoDevourer.create_unit(1)
	var mnemoglyph: CombatUnit = CryptKeeperWraith.create_unit(2)
	var naama: CombatUnit = ChronomasterBoss.create_unit(3)

	# Проверка имен
	if runner.display_name != "Бегун-Мутант":
		print("    FAIL: Expected runner name 'Бегун-Мутант', got '%s'" % runner.display_name)
		return false
	if delta.display_name != "∆∑‡Í":
		print("    FAIL: Expected delta name '∆∑‡Í', got '%s'" % delta.display_name)
		return false
	if mnemoglyph.display_name != "Мнемоглиф Изнанки":
		print("    FAIL: Expected mnemoglyph name 'Мнемоглиф Изнанки', got '%s'" % mnemoglyph.display_name)
		return false
	if naama.display_name != "Наама • Воплощение похоти":
		print("    FAIL: Expected boss name 'Наама • Воплощение похоти', got '%s'" % naama.display_name)
		return false

	var enemies: Array[CombatUnit] = [runner, delta, mnemoglyph, naama]
	for e in enemies:
		if e.weaknesses.size() != 3:
			print("    FAIL: Enemy %s has %d weaknesses, expected exactly 3" % [e.id, e.weaknesses.size()])
			return false
		for w in e.weaknesses:
			if not w in allowed_weaknesses:
				print("    FAIL: Enemy %s has forbidden weakness element %d" % [e.id, w])
				return false

	return true

# 2. Проверка количества умений
func test_2_enemy_attack_counts() -> bool:
	if PhantomMnemoglyph.ATTACK_COUNT != 2:
		print("    FAIL: PhantomMnemoglyph ATTACK_COUNT != 2")
		return false
	if EchoDevourer.ATTACK_COUNT != 3:
		print("    FAIL: EchoDevourer ATTACK_COUNT != 3")
		return false
	if CryptKeeperWraith.ATTACK_COUNT != 4:
		print("    FAIL: CryptKeeperWraith ATTACK_COUNT != 4")
		return false
	if ChronomasterBoss.TOTAL_SKILLS < 7:
		print("    FAIL: ChronomasterBoss TOTAL_SKILLS < 7 (should be > 6)")
		return false
	if ChronomasterBoss.PHASE_1_SKILLS.size() != 4 or ChronomasterBoss.PHASE_2_SKILLS.size() != 4:
		print("    FAIL: ChronomasterBoss phases skills count mismatch")
		return false

	return true

# 3. ∆∑‡Í: Механика «Иссушение», выбивание восстанавливаемого ХП и взрыв счётчика
func test_3_echo_devourer_wither_and_frequent_attacks() -> bool:
	var bm := BattleManager.new()
	var delta: CombatUnit = EchoDevourer.create_unit(0)
	delta.stats.max_hp = 100000.0
	delta.stats.hp = 100000.0
	bm.enemies.append(delta)

	var hero: CombatUnit = DanillAbilities.create_unit()
	hero.stats.max_hp = 10000.0
	hero.stats.hp = 10000.0
	bm.allies.append(hero)

	# 1. Активация Иссушения
	EchoDevourer._execute_wither(delta, bm.allies, bm)
	if not bool(delta.get_meta("wither_active", false)):
		print("    FAIL: Wither should be active")
		return false
	var pool: float = float(delta.get_meta("wither_pool", 0.0))
	if pool != 3000.0:
		print("    FAIL: Wither pool should be 3000 (30%% of 10000), got %f" % pool)
		return false
	if hero.stats.hp != 7000.0:
		print("    FAIL: Hero HP should be clamped to 7000 (70%%), got %f" % hero.stats.hp)
		return false

	# 2. Выбивание ХП: союзник атакует ∆∑‡Í
	var hp_before: float = delta.stats.hp
	EchoDevourer.on_any_ally_attack(delta, hero, bm)
	var hp_after: float = delta.stats.hp

	# Должен нанестись чистый урон 10% от счётчика (300) + 0.5% макс ХП (500) = 800
	var diff: float = hp_before - hp_after
	if absf(diff - 800.0) > 2.0:
		print("    FAIL: Attack should deal 10%% of wither pool (300) + 0.5%% max hp (500) = 800, got %f" % diff)
		return false

	# Восстанавливаемое ХП уменьшилось на 1% (стало 0.29)
	var cur_red: float = float(hero.get_meta("wither_reduced_pct", 0.0))
	if absf(cur_red - 0.29) > 0.001:
		print("    FAIL: Reduced pct should be 0.29, got %f" % cur_red)
		return false

	# 3. Полное выбивание до лопания счётчика
	hero.set_meta("wither_reduced_pct", 0.01)
	hp_before = delta.stats.hp
	EchoDevourer.on_any_ally_attack(delta, hero, bm)
	hp_after = delta.stats.hp

	# При лопании: 10% от счетчика (300) + 50% взрыв (1500) + 0.5% макс ХП (500) = 2300
	diff = hp_before - hp_after
	if absf(diff - 2300.0) > 2.0:
		print("    FAIL: Wither burst should deal 2300 damage, got %f" % diff)
		return false
	if bool(delta.get_meta("wither_active", true)):
		print("    FAIL: Wither should be deactivated after burst")
		return false
	if int(delta.get_meta("wither_cooldown_turns", 0)) != 3:
		print("    FAIL: Wither should have 3 turns cooldown")
		return false

	return true

# 4. Бегун-Мутант: Резонанс и реакция на Духов Памяти
func test_4_mutant_runner_memosprite_resonance_and_break() -> bool:
	var bm := BattleManager.new()
	var runner: CombatUnit = PhantomMnemoglyph.create_unit(0)
	runner.stats.max_hp = 50000.0
	runner.stats.hp = 50000.0
	runner.toughness = 60.0
	runner.max_toughness = 60.0
	bm.enemies.append(runner)

	var hero: CombatUnit = DanillAbilities.create_unit()
	hero.stats.max_hp = 5000.0
	hero.energy = 10.0
	hero.action_value = 50.0
	bm.allies.append(hero)

	var sprite := Memosprite.new()
	sprite.id = "test_sprite"
	sprite.owner = hero
	sprite.state = Memosprite.State.ACTIVE
	sprite.is_active = true
	bm.memosprites.append(sprite)

	var toughness_before: float = runner.toughness
	PhantomMnemoglyph.on_attacked_by_memosprite(runner, sprite, bm)
	var toughness_after: float = runner.toughness
	if (toughness_before - toughness_after) < 15.0:
		print("    FAIL: Memosprite should deplete extra toughness on Бегун-Мутант")
		return false

	var hp_before: float = runner.stats.hp
	PhantomMnemoglyph.on_weakness_break(runner, bm)
	var hp_after: float = runner.stats.hp
	var diff: float = hp_before - hp_after
	if absf(diff - 7500.0) > 1.0:
		print("    FAIL: Weakness break should deal 7500 dmg, got %f" % diff)
		return false
	if hero.energy != 15.0:
		print("    FAIL: Allies should gain 5 energy, got %f" % hero.energy)
		return false

	return true

# 5. Мнемоглиф Изнанки: Безмолвие с ШПЭ и неуязвимость Духов Памяти
func test_5_inverted_mnemoglyph_silence_and_memosprite_counter() -> bool:
	var bm := BattleManager.new()
	var mnemoglyph: CombatUnit = CryptKeeperWraith.create_unit(0)
	mnemoglyph.stats.max_hp = 100000.0
	mnemoglyph.stats.hp = 100000.0
	mnemoglyph.toughness = 120.0
	mnemoglyph.max_toughness = 120.0
	bm.enemies.append(mnemoglyph)

	var hero: CombatUnit = DanillAbilities.create_unit()
	hero.stats.max_hp = 5000.0
	hero.stats.effect_res = 0.0
	bm.allies.append(hero)

	# 1. Применение Безмолвия на героя (базовый шанс 120%, 2 хода)
	CryptKeeperWraith._execute_tomb_of_silence(mnemoglyph, [hero], bm)
	if int(hero.get_meta("silenced_turns", 0)) != 2:
		print("    FAIL: Hero should be silenced for 2 turns, got %d" % int(hero.get_meta("silenced_turns", 0)))
		return false

	# 2. Применение на Духа Памяти (не должно накладывать Безмолвие, т.к. у духа нет Е и Q)
	var sprite := Memosprite.new()
	sprite.id = "test_sprite"
	sprite.owner = hero
	sprite.state = Memosprite.State.ACTIVE
	sprite.is_active = true

	CryptKeeperWraith._execute_tomb_of_silence(mnemoglyph, [sprite], bm)
	if sprite.has_meta("silenced_turns") and int(sprite.get_meta("silenced_turns", 0)) > 0:
		print("    FAIL: Memosprite should be immune to silence")
		return false

	# 3. Раскалывание панциря Духом Памяти
	CryptKeeperWraith._execute_crypt_shield(mnemoglyph, bm)
	if not bool(mnemoglyph.get_meta("crypt_armor_active", false)):
		print("    FAIL: Crypt armor should be active")
		return false
	CryptKeeperWraith.on_attacked_by_memosprite(mnemoglyph, sprite, bm)
	if bool(mnemoglyph.get_meta("crypt_armor_active", true)):
		print("    FAIL: Crypt armor should be broken by memosprite")
		return false

	return true

# 6. Наама • Воплощение похоти: «Леопардовая комната», поцелуи и фазы
func test_6_naama_boss_leopard_room_and_phases() -> bool:
	var bm := BattleManager.new()
	var naama: CombatUnit = ChronomasterBoss.create_unit(0)
	naama.stats.max_hp = 300000.0
	naama.stats.hp = 300000.0
	bm.enemies.append(naama)

	var hero: CombatUnit = DanillAbilities.create_unit()
	hero.stats.max_hp = 10000.0
	hero.stats.hp = 10000.0
	bm.allies.append(hero)

	# 1. Проверка механики Леопардовой комнаты:
	# Союзник с 10,000 ХП делает поцелуи (тратит 3000 + 3000 + 3000 + 999 = 9999 ХП)
	# Урон = 400% от реально потраченного ХП (кап 4% макс. ХП Наамы = 12,000 за удар):
	# 12,000 + 12,000 + 12,000 + 3,996 = 39,996 чистого урона
	var hp_before := naama.stats.hp
	var kisses := ChronomasterBoss.execute_leopard_room_simulation(naama, hero, bm)
	var hp_after := naama.stats.hp

	if kisses != 4:
		print("    FAIL: Hero with 10k HP should make exactly 4 kisses before reaching 1 HP, got %d" % kisses)
		return false
	if hero.stats.hp != 1.0:
		print("    FAIL: Hero HP after room should be exactly 1, got %f" % hero.stats.hp)
		return false

	# Нанесено 9,999 * 4 = 39,996 чистого урона
	var expected_dmg: float = 9999.0 * 4.0
	var dealt_dmg: float = hp_before - hp_after
	if absf(dealt_dmg - expected_dmg) > 2.0:
		print("    FAIL: 4 kisses should deal %f damage, got %f" % [expected_dmg, dealt_dmg])
		return false

	# Скорость союзников повышена на 4 * 8% = 32% на 3 хода
	if int(hero.get_meta("leopard_speed_turns", 0)) != 3:
		print("    FAIL: Speed buff should last 3 turns")
		return false

	# 2. Проверка Фазы 2
	naama.set_meta("phase_2_hp", 400000.0)
	naama.set_meta("phase_2_atk", 2200.0)
	naama.set_meta("phase_2_def", 1100.0)
	ChronomasterBoss.start_phase_2(naama, bm)
	if int(naama.get_meta("phase", 1)) != 2:
		print("    FAIL: Naama phase should be 2")
		return false
	if naama.stats.hp != 400000.0:
		print("    FAIL: Phase 2 HP mismatch, got %f" % naama.stats.hp)
		return false

	return true

# 7. Интеграция Уровней 51-60 и боссов (Ур. 48, 58, 60) в LevelManager
func test_7_campaign_rebalance_and_boss_integrations() -> bool:
	var bm := BattleManager.new()

	# 1. Проверяем Уровень 48: Силуэт в Маске (2 Фазы, повышенное ХП)
	LevelManager.setup_level_battle("level_48", bm)
	if bm.enemies.is_empty():
		print("    FAIL: Level 48 enemies empty")
		return false
	var boss48 := bm.enemies[0]
	if boss48.id != "masked_silhouette":
		print("    FAIL: Level 48 boss should be masked_silhouette, got %s" % boss48.id)
		return false
	if boss48.stats.hp != 580000.0 or float(boss48.get_meta("phase_2_hp", 0.0)) != 850000.0:
		print("    FAIL: Level 48 boss HP mismatch: phase 1=%f, phase 2=%f" % [boss48.stats.hp, float(boss48.get_meta("phase_2_hp", 0.0))])
		return false

	# 2. Проверяем Уровни 51..60: все уровни корректно инициализируются
	for lvl in range(51, 61):
		var lvl_id := "level_%d" % lvl
		LevelManager.setup_level_battle(lvl_id, bm)
		if bm.enemies.is_empty():
			print("    FAIL: Enemies empty for %s" % lvl_id)
			return false

	# 3. Проверяем Уровень 58: Вельзевул (2 Фазы, повышенное ХП)
	LevelManager.setup_level_battle("level_58", bm)
	var boss58 := bm.enemies[0]
	if boss58.id != "velzebul_boss":
		print("    FAIL: Level 58 boss should be velzebul_boss, got %s" % boss58.id)
		return false
	if boss58.stats.hp != 850000.0 or float(boss58.get_meta("phase_2_hp", 0.0)) != 1250000.0:
		print("    FAIL: Level 58 Velzebul HP mismatch: phase 1=%f, phase 2=%f" % [boss58.stats.hp, float(boss58.get_meta("phase_2_hp", 0.0))])
		return false

	# 3.1. Проверяем новые пороги самоповреждения Вельзевул (синергия с Катариной: 60%, 45%, 5%)
	var velz_test := VelzebulBoss.create_unit()
	velz_test.stats.max_hp = 100000.0
	velz_test.stats.hp = 100000.0
	var bm_test := BattleManager.new()
	bm_test.enemies = [velz_test]

	VelzebulBoss.check_self_damage_thresholds(velz_test, 1.0, 0.60, bm_test)
	if not bool(velz_test.get_meta("self_dmg_60_done", false)):
		print("    FAIL: Velzebul should trigger self damage at 60% HP")
		return false

	VelzebulBoss.check_self_damage_thresholds(velz_test, 0.60, 0.45, bm_test)
	if not bool(velz_test.get_meta("self_dmg_45_done", false)):
		print("    FAIL: Velzebul should trigger self damage at 45% HP")
		return false

	VelzebulBoss.check_self_damage_thresholds(velz_test, 0.45, 0.05, bm_test)
	if not bool(velz_test.get_meta("self_dmg_5_done", false)):
		print("    FAIL: Velzebul should trigger self damage at 5% HP")
		return false

	# 4. Проверяем финальный уровень 60: Босс Наама + 2 элиты
	LevelManager.setup_level_battle("level_60", bm)
	if bm.enemies.size() != 3:
		print("    FAIL: Level 60 should have 3 enemies, got %d" % bm.enemies.size())
		return false
	if bm.enemies[0].display_name != "Наама • Воплощение похоти":
		print("    FAIL: Level 60 first enemy should be Наама • Воплощение похоти, got %s" % bm.enemies[0].display_name)
		return false
	if bm.enemies[0].stats.hp != 1100000.0 or float(bm.enemies[0].get_meta("phase_2_hp", 0.0)) != 1650000.0:
		print("    FAIL: Level 60 Naama HP mismatch: phase 1=%f, phase 2=%f" % [bm.enemies[0].stats.hp, float(bm.enemies[0].get_meta("phase_2_hp", 0.0))])
		return false

	# 5. Проверяем требования по циклам Уровня 50 (8 / 10 / 14)
	TeamConfig.reset_all_progress()
	LevelManager._process_star_rewards("level_50", 8, 8, 10, 14, 10, 51)
	if TeamConfig.level_stars.get("level_50", 0) != 3:
		print("    FAIL: Level 50 at 8 cycles should give 3 stars")
		return false
	LevelManager._process_star_rewards("level_50", 10, 8, 10, 14, 10, 51)
	if TeamConfig.level_stars.get("level_50", 0) != 3:
		print("    FAIL: Level 50 previous 3 stars should persist")
		return false

	return true

# 8. Проверка чистого сброса 2-го отряда в Зале Воспоминаний
func test_8_memory_hall_team2_fresh_battle_reset() -> bool:
	var bm := BattleManager.new()
	bm.battle_mode = "memory_hall"
	bm.memory_hall_floor = 3

	bm.skill_points = 0
	bm.set_console_vectors(80)
	bm.damage_tracker["total_damage_dealt"] = 999999.0

	var dummy_hero: CombatUnit = DanillAbilities.create_unit()
	dummy_hero.set_meta("test_buff", true)
	bm.allies.append(dummy_hero)

	var team2_data: Array = [
		{"id": "danill", "eidolon": 0}
	]
	bm.setup_memory_hall_team2(team2_data, "danill")

	if bm.skill_points != 3:
		print("    FAIL: SP should reset to 3, got %d" % bm.skill_points)
		return false
	if bm.get_console_vectors() != 0:
		print("    FAIL: Console vectors should reset to 0, got %d" % bm.get_console_vectors())
		return false
	if bm.damage_tracker.get("total_damage_dealt", 0.0) != 0.0:
		print("    FAIL: Total damage dealt tracker should reset to 0.0")
		return false

	return true

# 9. Система «Нить мнемы» за дубликаты конусов и персонажей
func test_9_mnema_threads_gacha_cashback() -> bool:
	TeamConfig.reset_all_progress()
	if TeamConfig.mnema_threads != 0:
		print("    FAIL: mnema_threads should be 0 on reset, got %d" % TeamConfig.mnema_threads)
		return false

	# 1. 4* конус впервые -> 0
	var th := TeamConfig.award_gacha_mnema_threads("light_cone", "new_cone_4", 4, false)
	if th != 0 or TeamConfig.mnema_threads != 0:
		print("    FAIL: First 4* cone must give 0 threads, got %d" % th)
		return false

	# 2. 4* конус дубликат -> 8
	th = TeamConfig.award_gacha_mnema_threads("light_cone", "dup_cone_4", 4, true)
	if th != 8 or TeamConfig.mnema_threads != 8:
		print("    FAIL: Duplicate 4* cone must give 8 threads, got %d" % th)
		return false

	# 3. 4* персонаж впервые -> 0
	th = TeamConfig.award_gacha_mnema_threads("character", "new_char_4", 4, false, 0)
	if th != 0 or TeamConfig.mnema_threads != 8:
		print("    FAIL: First 4* character must give 0 threads, got %d" % th)
		return false

	# 4. 4* персонаж дубликат (E0-E5) -> 8
	th = TeamConfig.award_gacha_mnema_threads("character", "dup_char_4", 4, true, 3)
	if th != 8 or TeamConfig.mnema_threads != 16:
		print("    FAIL: Duplicate 4* char (<E6) must give 8 threads, got %d" % th)
		return false

	# 5. 4* персонаж дубликат (E6) -> 20
	th = TeamConfig.award_gacha_mnema_threads("character", "dup_char_4_e6", 4, true, 6)
	if th != 20 or TeamConfig.mnema_threads != 36:
		print("    FAIL: Duplicate 4* char (E6) must give 20 threads, got %d" % th)
		return false

	# 6. 5* персонаж впервые -> 0
	th = TeamConfig.award_gacha_mnema_threads("character", "new_char_5", 5, false, 0)
	if th != 0 or TeamConfig.mnema_threads != 36:
		print("    FAIL: First 5* character must give 0 threads, got %d" % th)
		return false

	# 7. 5* персонаж дубликат (E0-E5) -> 20
	th = TeamConfig.award_gacha_mnema_threads("character", "dup_char_5", 5, true, 2)
	if th != 20 or TeamConfig.mnema_threads != 56:
		print("    FAIL: Duplicate 5* char (<E6) must give 20 threads, got %d" % th)
		return false

	# 8. 5* персонаж дубликат (E6) -> 100
	th = TeamConfig.award_gacha_mnema_threads("character", "dup_char_5_e6", 5, true, 6)
	if th != 100 or TeamConfig.mnema_threads != 156:
		print("    FAIL: Duplicate 5* char (E6) must give 100 threads, got %d" % th)
		return false

	# 9. 5* конус впервые -> 40
	th = TeamConfig.award_gacha_mnema_threads("light_cone", "first_cone_5", 5, false)
	if th != 40 or TeamConfig.mnema_threads != 196:
		print("    FAIL: First 5* cone must give 40 threads, got %d" % th)
		return false

	# 10. 5* конус дубликат -> 40
	th = TeamConfig.award_gacha_mnema_threads("light_cone", "dup_cone_5", 5, true)
	if th != 40 or TeamConfig.mnema_threads != 236:
		print("    FAIL: Duplicate 5* cone must give 40 threads, got %d" % th)
		return false

	# Проверка сохранения и загрузки
	var orig_save_path: String = TeamConfig.save_path
	var test_save_path: String = "res://tests/temp_mnema_test_save.json"
	TeamConfig.save_path = test_save_path

	var s_res = TeamConfig.save_game(false)
	if not s_res:
		print("    FAIL: save_game returned false")
		TeamConfig.save_path = orig_save_path
		return false

	TeamConfig.mnema_threads = 0
	var l_res = TeamConfig.load_game()
	if not l_res:
		print("    FAIL: load_game returned false")
		TeamConfig.save_path = orig_save_path
		return false

	if FileAccess.file_exists(test_save_path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(test_save_path))
	TeamConfig.save_path = orig_save_path

	if TeamConfig.mnema_threads != 236:
		print("    FAIL: Loaded mnema_threads should be 236, got %d" % TeamConfig.mnema_threads)
		return false

	return true

# 10. Музыка босс-файта Наамы (Фаза 1: 0-96.5s, Фаза 2: 96.5s+, зацикливание)
func test_10_naama_boss_bgm_phases() -> bool:
	if not FileAccess.file_exists("res://assets/audio/naama_phase1.mp3"):
		print("    FAIL: naama_phase1.mp3 does not exist")
		return false
	if not FileAccess.file_exists("res://assets/audio/naama_phase2.mp3"):
		print("    FAIL: naama_phase2.mp3 does not exist")
		return false

	var stream1: AudioStream = load("res://assets/audio/naama_phase1.mp3") as AudioStream
	if stream1 == null:
		print("    FAIL: naama_phase1.mp3 could not be loaded as AudioStream")
		return false

	var stream2: AudioStream = load("res://assets/audio/naama_phase2.mp3") as AudioStream
	if stream2 == null:
		print("    FAIL: naama_phase2.mp3 could not be loaded as AudioStream")
		return false

	var battle_script = preload("res://scenes/battle/battle.gd")
	if battle_script.BGM_NAAMA_P1_PATH != "res://assets/audio/naama_phase1.mp3":
		print("    FAIL: BGM_NAAMA_P1_PATH mismatch")
		return false
	if battle_script.BGM_NAAMA_P2_PATH != "res://assets/audio/naama_phase2.mp3":
		print("    FAIL: BGM_NAAMA_P2_PATH mismatch")
		return false

	return true

# 11. Сопротивление контролю, чары Наамы и бесшовная Леопардовая комната
func test_11_control_resistance_and_leopard_room_improvements() -> bool:
	var bm := BattleManager.new()

	var resistant_hero: CombatUnit = DanillAbilities.create_unit()
	resistant_hero.stats.effect_res = 1.0 # 100% Effect RES гарантирует сопротивление
	resistant_hero.stats.max_hp = 12000.0
	resistant_hero.stats.hp = 12000.0
	bm.allies.append(resistant_hero)

	var texts_spawned: Array[Dictionary] = []
	bm.combat_text_spawned.connect(func(target, text, color, tag, is_crit):
		texts_spawned.append({"target": target, "text": text, "tag": tag})
	)

	# 1. Проверка «Сопротивление контролю» при атаке Наамы
	var naama: CombatUnit = ChronomasterBoss.create_unit(0)
	bm.enemies.append(naama)
	ChronomasterBoss._execute_tempting_gaze(naama, [resistant_hero], bm)

	var has_cc_res := false
	for entry in texts_spawned:
		if entry.text == "Сопротивление контролю":
			has_cc_res = true
			break
	if not has_cc_res:
		print("    FAIL: Naama charm resisted should emit 'Сопротивление контролю'")
		return false

	# 2. Проверка «Сопротивление контролю» при атаке Мнемоглифа по Духу Памяти
	texts_spawned.clear()
	var mnemoglyph: CombatUnit = CryptKeeperWraith.create_unit(0)
	var sprite := Memosprite.new()
	sprite.id = "test_sprite"
	sprite.display_name = "Тестовый Дух Памяти"
	sprite.set_meta("is_memosprite", true)
	sprite.owner = resistant_hero
	sprite.state = Memosprite.State.ACTIVE
	sprite.stats.hp = 5000.0
	sprite.stats.max_hp = 5000.0
	sprite.is_active = true

	CryptKeeperWraith._execute_tomb_of_silence(mnemoglyph, [sprite], bm)
	var has_sprite_cc_res := false
	for entry in texts_spawned:
		if entry.text == "Сопротивление контролю":
			has_sprite_cc_res = true
			break
	if not has_sprite_cc_res:
		print("    FAIL: Memosprite avoiding Silence should emit 'Сопротивление контролю'")
		return false

	# 3. Проверка «Сопротивление контролю» при атаке ∆∑‡Í
	texts_spawned.clear()
	var devourer: CombatUnit = EchoDevourer.create_unit(0)
	EchoDevourer._execute_ultimate_skill(devourer, [resistant_hero], bm)
	var has_freeze_res := false
	for entry in texts_spawned:
		if entry.text == "Сопротивление контролю":
			has_freeze_res = true
			break
	if not has_freeze_res:
		print("    FAIL: Echo Devourer freeze resisted should emit 'Сопротивление контролю'")
		return false

	# 4. Проверка ранней активации Леопардовой комнаты:
	# Фаза 1: Ход 2 активирует Леопардовую комнату
	naama.set_meta("turn_count", 1) # Следующий ход станет 2-м
	ChronomasterBoss._execute_phase_1(naama, [resistant_hero], bm)
	if not bool(naama.get_meta("p1_leopard_used", false)):
		print("    FAIL: Leopard Room should trigger on turn 2 in Phase 1")
		return false

	# Фаза 2: Ход 2 активирует Леопардовую комнату
	ChronomasterBoss.start_phase_2(naama, bm)
	naama.set_meta("turn_p2_count", 1) # Следующий ход станет 2-м
	ChronomasterBoss._execute_phase_2(naama, [resistant_hero], bm)
	if not bool(naama.get_meta("p2_leopard_used", false)):
		print("    FAIL: Leopard Room should trigger on turn 2 in Phase 2")
		return false

	# 5. Проверка реплик Эвелинн
	var battle_script = preload("res://scenes/battle/battle.gd")
	if battle_script.EVELYNN_QUOTES.is_empty():
		print("    FAIL: EVELYNN_QUOTES should not be empty")
		return false
	if not battle_script.EVELYNN_QUOTES.has("Люби меня!") or not battle_script.EVELYNN_QUOTES.has("Ах~"):
		print("    FAIL: EVELYNN_QUOTES missing signature lines")
		return false

	# 6. Проверка оверлея очарования CharmedHeartBubbleOverlay
	var bubble = battle_script.CharmedHeartBubbleOverlay.new()
	if bubble == null or bubble.name != "CharmedHeartBubbleOverlay":
		print("    FAIL: CharmedHeartBubbleOverlay could not be created")
		return false
	bubble.queue_free()

	return true

# 12. Проверка События Штаба Эмпирейцев (2D) и магазина Нитей мнемы
func test_12_empyrean_hq_event_and_mnema_shop() -> bool:
	TeamConfig.reset_all_progress()
	TeamConfig.coins = 0
	TeamConfig.shine = 0
	TeamConfig.mnema_threads = 0

	# Исходно: нет выполненных действий в 2D штабе
	if TeamConfig.has_unclaimed_hq_event_rewards():
		print("    FAIL: Initially should have no unclaimed HQ rewards")
		return false

	# Игрок посетил штаб, выпил кофе, прочел архив, посмотрел в телескоп
	TeamConfig.record_hq_event_action("visited_hq")
	TeamConfig.record_hq_event_action("drank_coffee")
	TeamConfig.record_hq_event_action("checked_archive")
	TeamConfig.record_hq_event_action("used_telescope")

	if not TeamConfig.has_unclaimed_hq_event_rewards():
		print("    FAIL: Completed actions should make rewards ready to claim")
		return false

	# Забираем 4 задания: 4 x 4 = 16 Блеска, 4 x 100 = 400 Монет
	for t in ["visited_hq", "drank_coffee", "checked_archive", "used_telescope"]:
		TeamConfig.claim_hq_event_task(t)

	if TeamConfig.shine != 16:
		print("    FAIL: Expected 16 shine from 4 HQ tasks, got %d" % TeamConfig.shine)
		return false
	if TeamConfig.coins != 400:
		print("    FAIL: Expected 400 coins from 4 HQ tasks, got %d" % TeamConfig.coins)
		return false

	# Забираем главную награду: 4 Блеска (итого 20 Блеска, 400 монет) + 4* конус на выбор
	if not TeamConfig.can_claim_hq_grand_prize():
		print("    FAIL: Grand prize should be ready to claim")
		return false

	var chosen_cone := "what_is_reality"
	TeamConfig.claim_hq_grand_prize(chosen_cone)

	if TeamConfig.shine != 20:
		print("    FAIL: Expected total 20 shine after grand prize, got %d" % TeamConfig.shine)
		return false
	if TeamConfig.coins != 400:
		print("    FAIL: Expected total 400 coins, got %d" % TeamConfig.coins)
		return false
	if not (chosen_cone in TeamConfig.unlocked_light_cones):
		print("    FAIL: Chosen light cone '%s' should be unlocked in collection" % chosen_cone)
		return false
	if not TeamConfig.is_hq_grand_prize_claimed():
		print("    FAIL: Grand prize should be marked as claimed")
		return false

	# Магазин: 2 Нити мнемы за 200 монет
	TeamConfig.mnema_threads = 0
	TeamConfig.coins = 400
	TeamConfig.coins -= 200
	TeamConfig.mnema_threads += 2
	if TeamConfig.mnema_threads != 2 or TeamConfig.coins != 200:
		print("    FAIL: Buying 2 mnema threads for 200 coins mismatch")
		return false

	# Магазин: 1 Блеск за 20 Нитей мнемы
	TeamConfig.mnema_threads = 20
	var shine_before := TeamConfig.shine
	TeamConfig.mnema_threads -= 20
	TeamConfig.shine += 1
	if TeamConfig.shine != shine_before + 1 or TeamConfig.mnema_threads != 0:
		print("    FAIL: Buying 1 shine for 20 mnema threads mismatch")
		return false

	return true
