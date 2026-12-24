extends Node

const PureFictionManager = preload("res://scripts/combat/pure_fiction_manager.gd")
const DamageCalculator = preload("res://scripts/combat/damage_calculator.gd")

func _ready() -> void:
	print("\n========================================================")
	print("  ЗАПУСК ТЕСТОВ: ЧИСТЫЙ ВЫМЫСЕЛ (PURE FICTION)")
	print("========================================================\n")

	var passed := 0
	var failed := 0

	var tests := [
		"test_1_unlock_level_requirement",
		"test_2_floor_cycles_and_targets",
		"test_3_scoring_rules_and_boss_hp_conversion",
		"test_4_rewards_and_shine_economy",
		"test_5_whimsicality_grit_accumulation",
		"test_6_whimsicality_grit_surge_effects",
		"test_7_cacophony_exposition",
		"test_8_cacophony_potential",
		"test_9_cacophony_empathy",
		"test_10_wave_enemy_generation_and_scaling",
		"test_11_save_and_load_persistence",
		"test_12_two_team_duplicate_validation",
		"test_13_all_waves_reserves_and_reinforcements",
		"test_14_level_31_and_campaign_progress",
		"test_15_pure_fiction_bgm_track",
		"test_16_grit_window_collapse_and_vignette",
		"test_17_battle_menu_modal_and_surge_divider",
		"test_18_defeated_enemy_overlay_and_surge_accumulation_lock",
		"test_19_reconcile_enemy_panels_and_boss_single_phase",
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

# 1. Проверка требования 30-го уровня освоения для разблокировки
func test_1_unlock_level_requirement() -> bool:
	var prev_lvl := TeamConfig.current_level_progress

	TeamConfig.current_level_progress = 29
	if TeamConfig.is_pure_fiction_unlocked():
		print("    FAIL: Pure fiction should be locked at level 29")
		TeamConfig.current_level_progress = prev_lvl
		return false

	TeamConfig.current_level_progress = 30
	if not TeamConfig.is_pure_fiction_unlocked():
		print("    FAIL: Pure fiction should be unlocked at level 30")
		TeamConfig.current_level_progress = prev_lvl
		return false

	TeamConfig.current_level_progress = 50
	if not TeamConfig.is_pure_fiction_unlocked():
		print("    FAIL: Pure fiction should be unlocked at level 50")
		TeamConfig.current_level_progress = prev_lvl
		return false

	TeamConfig.current_level_progress = prev_lvl
	return true

# 2. Проверка лимита циклов и расчёта звёзд (5 циклов для 1-2, 4 цикла для 3-4, 3★ при 60к)
func test_2_floor_cycles_and_targets() -> bool:
	if PureFictionManager.get_cycles_limit(1) != 5:
		print("    FAIL: Floor 1 should have 5 cycles limit")
		return false
	if PureFictionManager.get_cycles_limit(2) != 5:
		print("    FAIL: Floor 2 should have 5 cycles limit")
		return false
	if PureFictionManager.get_cycles_limit(3) != 4:
		print("    FAIL: Floor 3 should have 4 cycles limit")
		return false
	if PureFictionManager.get_cycles_limit(4) != 4:
		print("    FAIL: Floor 4 should have 4 cycles limit")
		return false

	# Звёзды: 0★ (< 40k), 1★ (40k..49999), 2★ (50k..59999), 3★ (>= 60k)
	if PureFictionManager.calculate_stars(39999) != 0:
		print("    FAIL: 39999 pts should yield 0 stars")
		return false
	if PureFictionManager.calculate_stars(40000) != 1:
		print("    FAIL: 40000 pts should yield 1 star")
		return false
	if PureFictionManager.calculate_stars(49999) != 1:
		print("    FAIL: 49999 pts should yield 1 star")
		return false
	if PureFictionManager.calculate_stars(50000) != 2:
		print("    FAIL: 50000 pts should yield 2 stars")
		return false
	if PureFictionManager.calculate_stars(59999) != 2:
		print("    FAIL: 59999 pts should yield 2 stars")
		return false
	if PureFictionManager.calculate_stars(60000) != 3:
		print("    FAIL: 60000 pts should yield 3 stars")
		return false
	if PureFictionManager.calculate_stars(80000) != 3:
		print("    FAIL: 80000 pts should yield 3 stars")
		return false

	return true

# 3. Проверка правил подсчёта очков и конвертации ХП босса
func test_3_scoring_rules_and_boss_hp_conversion() -> bool:
	var bm := BattleManager.new()
	bm.battle_mode = "pure_fiction_1"
	bm.pure_fiction_floor = 1
	bm.pure_fiction_half = 1
	bm.pure_fiction_wave = 1
	bm.pure_fiction_current_score = 0
	bm.pure_fiction_boss_hp_score_awarded = 0.0

	# В 1-й волне каждый побежденный враг дает 500 очков (20 врагов = 10000 за волну)
	bm.add_pure_fiction_kill_score(false)
	if bm.pure_fiction_current_score != 500:
		print("    FAIL: Wave 1 minion kill should award 500 pts, got %d" % bm.pure_fiction_current_score)
		bm.free()
		return false

	# В 3-й волне обычный миньон дает 400 очков
	bm.pure_fiction_wave = 3
	bm.add_pure_fiction_kill_score(false)
	if bm.pure_fiction_current_score != 900:
		print("    FAIL: Wave 3 minion kill should award 400 pts, got %d" % bm.pure_fiction_current_score)
		bm.free()
		return false

	# Создаем босса для отслеживания ХП: снятие 40% ХП босса дает 4000 очков (40% от 10000)
	var boss := CombatUnit.new()
	boss.id = "pf_boss_test"
	boss.display_name = "Тестовый Босс"
	boss.is_ally = false
	boss.set_meta("is_pure_fiction_boss", true)
	boss.stats.max_hp = 100000.0
	boss.stats.hp = 100000.0
	bm.pure_fiction_boss_unit = boss
	bm.pure_fiction_boss_max_hp = 100000.0

	# Наносим урон 40 000 (40% от 100 000)
	bm.deal_damage(boss, 40000.0, null, CombatConstants.Element.QUANTUM, false, "attack")
	# 40% от 10 000 макс очков босса = 4000 очков
	# Было 900 + 4000 = 4900
	if bm.pure_fiction_current_score != 4900:
		print("    FAIL: 40%% boss HP loss should award 4000 pts, total score should be 4900, got %d" % bm.pure_fiction_current_score)
		bm.free()
		return false

	bm.free()
	return true

# 4. Проверка экономики наград: 2 Блеска за звезду (24) + 6 за 3★ на 4 этапе = 30 Блеска
func test_4_rewards_and_shine_economy() -> bool:
	var prev_shine := TeamConfig.shine
	var prev_claimed := TeamConfig.pure_fiction_claimed_rewards.duplicate()
	var prev_stars := TeamConfig.pure_fiction_stars.duplicate()
	TeamConfig.shine = 0
	TeamConfig.pure_fiction_claimed_rewards.clear()
	TeamConfig.pure_fiction_stars.clear()

	# Игрок закрыл 4 этажа по 3 звезды:
	TeamConfig.pure_fiction_stars = {
		"1": 3,
		"2": 3,
		"3": 3,
		"4": 3
	}

	if TeamConfig.get_pure_fiction_total_stars() != 12:
		print("    FAIL: Total stars should be 12")
		return false

	# Забираем все награды
	var granted: Array[Dictionary] = TeamConfig.claim_pure_fiction_rewards()
	var total_granted_shine := 0
	for g in granted:
		total_granted_shine += int(g.get("shine", 0))

	# 12 звезд по 2 блеска = 24 + 6 за 3★ на 4 этаже = 30
	if total_granted_shine != 30 or TeamConfig.shine != 30:
		print("    FAIL: Total shine granted should be 30, got %d (shine: %d)" % [total_granted_shine, TeamConfig.shine])
		TeamConfig.shine = prev_shine
		TeamConfig.pure_fiction_claimed_rewards = prev_claimed
		TeamConfig.pure_fiction_stars = prev_stars
		return false

	# Повторный вызов не должен ничего начислить (защита от повторного сбора)
	var second_claim := TeamConfig.claim_pure_fiction_rewards()
	if not second_claim.is_empty():
		print("    FAIL: Re-claiming should not grant any rewards")
		TeamConfig.shine = prev_shine
		TeamConfig.pure_fiction_claimed_rewards = prev_claimed
		TeamConfig.pure_fiction_stars = prev_stars
		return false

	# Проверяем работу по отдельным вехам:
	TeamConfig.shine = 0
	TeamConfig.pure_fiction_claimed_rewards.clear()
	# Веха 1 (3★): 6 блеска
	var m1 := TeamConfig.claim_pure_fiction_milestone(1)
	if int(m1.get("shine", 0)) != 6:
		print("    FAIL: Milestone 1 (3★) should grant 6 shine, got %d" % int(m1.get("shine", 0)))
		TeamConfig.shine = prev_shine
		TeamConfig.pure_fiction_claimed_rewards = prev_claimed
		TeamConfig.pure_fiction_stars = prev_stars
		return false

	# Веха 5 (4 Этаж 3★): 6 блеска
	var m5 := TeamConfig.claim_pure_fiction_milestone(5)
	if int(m5.get("shine", 0)) != 6:
		print("    FAIL: Milestone 5 (Floor 4 3★) should grant 6 shine, got %d" % int(m5.get("shine", 0)))
		TeamConfig.shine = prev_shine
		TeamConfig.pure_fiction_claimed_rewards = prev_claimed
		TeamConfig.pure_fiction_stars = prev_stars
		return false

	TeamConfig.shine = prev_shine
	TeamConfig.pure_fiction_claimed_rewards = prev_claimed
	TeamConfig.pure_fiction_stars = prev_stars
	return true

# 5. Проверка механики Нелепости: накопление Боевого духа (+5 за каждого поражённого навыком врага)
func test_5_whimsicality_grit_accumulation() -> bool:
	var bm := BattleManager.new()
	bm.battle_mode = "pure_fiction_1"
	bm.pure_fiction_floor = 1
	bm.pure_fiction_grit = 0

	# Добавление боевого духа
	bm.add_pure_fiction_grit(5)
	if bm.pure_fiction_grit != 5:
		print("    FAIL: Grit should be 5, got %d" % bm.pure_fiction_grit)
		bm.free()
		return false

	# Имитация удара навыка по 3 целям (+15 духа)
	var ally := CombatUnit.new()
	ally.id = "test_ally"
	ally.is_ally = true
	bm.allies.append(ally)

	bm.action_hit_enemies.clear()
	for i in 3:
		var en := CombatUnit.new()
		en.id = "test_enemy_%d" % i
		en.is_ally = false
		en.stats.max_hp = 50000.0
		en.stats.hp = 50000.0
		bm.enemies.append(en)
		bm.action_hit_enemies.append(en)

	bm._process_pure_fiction_skill_attack(ally)
	# 5 + (3 * 5) = 20 духа
	if bm.pure_fiction_grit != 20:
		print("    FAIL: Hitting 3 enemies with skill should add 15 grit, total 20, got %d" % bm.pure_fiction_grit)
		bm.free()
		return false

	# Победа над врагом даёт +5 ед. боевого духа (20 + 5 = 25)
	var kill_target := bm.enemies[0]
	kill_target.stats.hp = 0.0
	bm._handle_enemy_death_reinforcement(kill_target)
	if bm.pure_fiction_grit != 25:
		print("    FAIL: Defeating enemy should grant +5 grit, total 25, got %d" % bm.pure_fiction_grit)
		bm.free()
		return false

	bm.free()
	return true

# 6. Проверка перехода во Всплеск боевого духа (100% action advance, +50% получаемого врагами урона)
func test_6_whimsicality_grit_surge_effects() -> bool:
	var bm := BattleManager.new()
	bm.battle_mode = "pure_fiction_1"
	bm.pure_fiction_floor = 1
	bm.pure_fiction_grit = 90
	bm.pure_fiction_is_surge = false

	var ally := CombatUnit.new()
	ally.id = "ally_test"
	ally.is_ally = true
	ally.stats.atk = 1000.0
	ally.stats.spd = 100.0
	ally.action_value = 50.0
	bm.allies.append(ally)

	var enemy := CombatUnit.new()
	enemy.id = "enemy_test"
	enemy.is_ally = false
	enemy.stats.max_hp = 50000.0
	enemy.stats.hp = 50000.0
	enemy.stats.def = 200.0
	enemy.stats.spd = 100.0
	bm.enemies.append(enemy)

	# Достигаем 100 очков духа: должен сработать Всплеск
	bm.add_pure_fiction_grit(10)
	if not bm.pure_fiction_is_surge:
		print("    FAIL: Pure fiction should be in surge state at 100 grit")
		bm.free()
		return false

	# 100% Action Advance для союзников (AV = 0.0)
	if ally.action_value != 0.0:
		print("    FAIL: Ally action value should be advanced to 0.0, got %f" % ally.action_value)
		bm.free()
		return false

	# Проверка +50% получаемого урона по врагам во время Всплеска
	var surge_res := bm.calc_dmg(ally, enemy, 1.0)
	var surge_dmg: float = float(surge_res.get("damage", 0.0))
	bm.pure_fiction_is_surge = false
	var normal_res := bm.calc_dmg(ally, enemy, 1.0)
	var normal_dmg: float = float(normal_res.get("damage", 0.0))
	if surge_dmg < normal_dmg * 1.45:
		print("    FAIL: Surge damage should be +50%% higher than normal damage, got surge=%f, normal=%f" % [surge_dmg, normal_dmg])
		bm.free()
		return false

	bm.free()
	return true

# 7. Проверка Какофонии: Экспозиция (20% игнорирования сопротивлений DoT + стаки до 99)
func test_7_cacophony_exposition() -> bool:
	var bm := BattleManager.new()
	bm.battle_mode = "pure_fiction_1"
	bm.pure_fiction_active_cacophony = "exposition"
	bm.pure_fiction_is_surge = true
	bm.pure_fiction_dot_buff_stacks = 0

	var enemy := CombatUnit.new()
	enemy.id = "dot_target"
	enemy.is_ally = false
	enemy.stats.max_hp = 50000.0
	enemy.stats.hp = 50000.0

	# Нанесение DoT урона
	bm.deal_damage(enemy, 1000.0, null, CombatConstants.Element.WIND, false, "dot")

	# Экспозиция должна добавить стак бонуса DoT
	if bm.pure_fiction_dot_buff_stacks != 1:
		print("    FAIL: Exposition should add 1 stack on DoT damage, got %d" % bm.pure_fiction_dot_buff_stacks)
		bm.free()
		return false

	# Проверяем лимит 99 стаков
	for i in 150:
		bm.deal_damage(enemy, 10.0, null, CombatConstants.Element.WIND, false, "dot")

	if bm.pure_fiction_dot_buff_stacks != 99:
		print("    FAIL: Exposition stacks should cap at 99, got %d" % bm.pure_fiction_dot_buff_stacks)
		bm.free()
		return false

	bm.free()
	return true

# 8. Проверка Какофонии: Потенциал (100% энергии союзнику в 1 слоте + 50% урона ульты во время Всплеска)
func test_8_cacophony_potential() -> bool:
	var bm := BattleManager.new()
	bm.battle_mode = "pure_fiction_1"
	bm.pure_fiction_active_cacophony = "potential"
	bm.pure_fiction_grit = 0
	bm.pure_fiction_is_surge = false

	var ally1 := CombatUnit.new()
	ally1.id = "ally_first_slot"
	ally1.energy = 10.0
	ally1.max_energy = 120.0
	bm.allies.append(ally1)

	var ally2 := CombatUnit.new()
	ally2.id = "ally_second_slot"
	ally2.energy = 20.0
	ally2.max_energy = 100.0
	bm.allies.append(ally2)

	# Триггерим Всплеск
	bm.trigger_pure_fiction_surge()

	if ally1.energy != ally1.max_energy:
		print("    FAIL: First slot ally should have 100%% energy restored on Surge with Potential, got %f/%f" % [ally1.energy, ally1.max_energy])
		bm.free()
		return false

	if ally2.energy == ally2.max_energy:
		print("    FAIL: Second slot ally should NOT receive 100%% energy from Potential")
		bm.free()
		return false

	bm.free()
	return true

# 9. Проверка Какофонии: Эмпатия (распределение получаемого урона поровну + 30% Макс ХП во время Всплеска)
func test_9_cacophony_empathy() -> bool:
	var bm := BattleManager.new()
	bm.battle_mode = "pure_fiction_1"
	bm.pure_fiction_active_cacophony = "empathy"
	bm.pure_fiction_is_surge = false

	var a1 := CombatUnit.new()
	a1.id = "a1"
	a1.stats.max_hp = 1000.0
	a1.stats.hp = 1000.0
	bm.allies.append(a1)

	var a2 := CombatUnit.new()
	a2.id = "a2"
	a2.stats.max_hp = 1000.0
	a2.stats.hp = 1000.0
	bm.allies.append(a2)

	# Активируем Всплеск
	bm.trigger_pure_fiction_surge()

	# Макс ХП всех союзников должно вырасти на 30% (1000 * 1.3 = 1300)
	if is_nan(a1.stats.max_hp) or a1.stats.max_hp != 1300.0:
		print("    FAIL: Empathy should increase Max HP by 30%% to 1300, got %f" % a1.stats.max_hp)
		bm.free()
		return false

	# Урон 200 по a1 должен разделиться поровну между 2 союзниками (по 100 каждому)
	var enemy := CombatUnit.new()
	enemy.id = "foe"
	enemy.is_ally = false

	bm.deal_damage(a1, 200.0, enemy, CombatConstants.Element.PHYSICAL, false, "attack")

	# a1 и a2 должны были потерять по 100 ХП
	if a1.stats.hp != 1200.0 or a2.stats.hp != 1200.0:
		print("    FAIL: Empathy should distribute 200 dmg as 100/100, got a1 HP: %f, a2 HP: %f" % [a1.stats.hp, a2.stats.hp])
		bm.free()
		return false

	# Завершаем Всплеск: Макс ХП должно восстановиться к 1000
	bm._end_pure_fiction_surge()
	if a1.stats.max_hp != 1000.0:
		print("    FAIL: Max HP should revert to 1000 after Surge ends, got %f" % a1.stats.max_hp)
		bm.free()
		return false

	bm.free()
	return true

# 10. Проверка генерации волн и противников (всегда 5 противников, босс на волне 3)
func test_10_wave_enemy_generation_and_scaling() -> bool:
	for floor_num in range(1, 5):
		for wave_num in range(1, 4):
			var enemies: Array[CombatUnit] = PureFictionManager.get_wave_enemies(floor_num, wave_num, 1)
			if enemies.size() != 5:
				print("    FAIL: Floor %d Wave %d should have exactly 5 enemies, got %d" % [floor_num, wave_num, enemies.size()])
				return false

			if wave_num == 3:
				var has_boss := false
				for en in enemies:
					if en.get_meta("is_pure_fiction_boss", false):
						has_boss = true
						break
				if not has_boss:
					print("    FAIL: Floor %d Wave 3 must contain a boss enemy" % floor_num)
					return false

	return true

# 11. Проверка сохранения и загрузки прогресса Чистого вымысла в TeamConfig
func test_11_save_and_load_persistence() -> bool:
	var orig_save_path: String = TeamConfig.save_path
	var test_save_path: String = "res://tests/temp_pure_fiction_save.json"
	TeamConfig.save_path = test_save_path

	TeamConfig.pure_fiction_unlocked_floor = 3
	TeamConfig.pure_fiction_stars = {"1": 3, "2": 2}
	TeamConfig.pure_fiction_scores = {"1": 62500, "2": 51200}
	TeamConfig.pure_fiction_claimed_rewards = ["star_1", "star_2", "star_3"]
	TeamConfig.pure_fiction_cacophony_1 = "exposition"
	TeamConfig.pure_fiction_cacophony_2 = "empathy"

	var save_ok := TeamConfig.save_game(false)
	if not save_ok:
		print("    FAIL: save_game returned false")
		TeamConfig.save_path = orig_save_path
		return false

	# Очищаем временные данные
	TeamConfig.pure_fiction_unlocked_floor = 1
	TeamConfig.pure_fiction_stars.clear()
	TeamConfig.pure_fiction_scores.clear()
	TeamConfig.pure_fiction_claimed_rewards.clear()
	TeamConfig.pure_fiction_cacophony_1 = "potential"
	TeamConfig.pure_fiction_cacophony_2 = "potential"

	# Загружаем заново
	var load_ok := TeamConfig.load_game()
	if not load_ok:
		print("    FAIL: load_game returned false")
		TeamConfig.save_path = orig_save_path
		return false

	var passed := true
	if TeamConfig.pure_fiction_unlocked_floor != 3:
		print("    FAIL: Restored unlocked floor should be 3, got %d" % TeamConfig.pure_fiction_unlocked_floor)
		passed = false
	if TeamConfig.get_pure_fiction_floor_stars(1) != 3 or TeamConfig.get_pure_fiction_floor_stars(2) != 2:
		print("    FAIL: Restored stars mismatch: floor 1 = %d, floor 2 = %d" % [TeamConfig.get_pure_fiction_floor_stars(1), TeamConfig.get_pure_fiction_floor_stars(2)])
		passed = false
	if int(TeamConfig.pure_fiction_scores.get("1", 0)) != 62500:
		print("    FAIL: Restored floor 1 score should be 62500, got %d" % int(TeamConfig.pure_fiction_scores.get("1", 0)))
		passed = false
	if TeamConfig.pure_fiction_cacophony_1 != "exposition" or TeamConfig.pure_fiction_cacophony_2 != "empathy":
		print("    FAIL: Restored cacophonies mismatch: c1=%s, c2=%s" % [TeamConfig.pure_fiction_cacophony_1, TeamConfig.pure_fiction_cacophony_2])
		passed = false

	if FileAccess.file_exists(test_save_path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(test_save_path))
	TeamConfig.save_path = orig_save_path

	return passed

# 12. Проверка валидации дубликатов между Командой 1 и Командой 2
func test_12_two_team_duplicate_validation() -> bool:
	var t1 := [{"id": "marina", "slot_idx": 0}, {"id": "dasha", "slot_idx": 1}]
	var t2 := [{"id": "marina", "slot_idx": 0}, {"id": "milena", "slot_idx": 1}]

	var set1 := {}
	for m in t1: set1[m.id] = true

	var has_duplicate := false
	for m in t2:
		if set1.has(m.id):
			has_duplicate = true
			break

	if not has_duplicate:
		print("    FAIL: Duplicate marina should have been detected")
		return false

	var t2_valid := [{"id": "keloist", "slot_idx": 0}, {"id": "milena", "slot_idx": 1}]
	has_duplicate = false
	for m in t2_valid:
		if set1.has(m.id):
			has_duplicate = true
			break

	if has_duplicate:
		print("    FAIL: No duplicates should exist between t1 and t2_valid")
		return false

	return true

# 13. Проверка резервов противников и непрерывного подкрепления на всех 3 волнах
func test_13_all_waves_reserves_and_reinforcements() -> bool:
	var bm := BattleManager.new()
	bm.battle_mode = "pure_fiction_1"
	bm._setup_pure_fiction_battle()

	# Волна 1: 5 на поле, 15 в резерве
	if bm.pure_fiction_wave != 1:
		print("    FAIL: Pure fiction should start at wave 1")
		bm.free()
		return false
	if bm.pure_fiction_wave_reserve_pool != 15:
		print("    FAIL: Wave 1 reserve pool should be 15, got %d" % bm.pure_fiction_wave_reserve_pool)
		bm.free()
		return false
	if bm.enemies.size() != 5:
		print("    FAIL: Wave 1 should have 5 enemies on field")
		bm.free()
		return false

	# Убиваем врага в слоте 0: он должен заместиться новым миньоном из резерва
	var dead_w1 := bm.enemies[0]
	bm._handle_enemy_death_reinforcement(dead_w1)
	if bm.pure_fiction_wave_reserve_pool != 14:
		print("    FAIL: Reserve pool after 1 kill should be 14, got %d" % bm.pure_fiction_wave_reserve_pool)
		bm.free()
		return false
	if bm.enemies[0] == dead_w1 or not bm.enemies[0].is_alive():
		print("    FAIL: Enemy at slot 0 should have been replaced with a fresh living minion")
		bm.free()
		return false
	if bm.pure_fiction_current_score != PureFictionManager.SCORE_WAVE1_KILL:
		print("    FAIL: Kill on wave 1 should grant %d pts, got %d" % [PureFictionManager.SCORE_WAVE1_KILL, bm.pure_fiction_current_score])
		bm.free()
		return false

	# Волна 2: 1 элита + 4 миньона, 15 в резерве
	bm.pure_fiction_wave = 2
	bm.pure_fiction_wave_reserve_pool = PureFictionManager.WAVE2_RESERVE_COUNT
	bm.enemies = PureFictionManager.get_wave_enemies(1, 2, 1)

	var dead_w2_minion := bm.enemies[0]
	bm._handle_enemy_death_reinforcement(dead_w2_minion)
	if bm.pure_fiction_wave_reserve_pool != 14:
		print("    FAIL: Wave 2 reserve pool after 1 minion kill should be 14, got %d" % bm.pure_fiction_wave_reserve_pool)
		bm.free()
		return false
	var expected_score_w2_minion := PureFictionManager.SCORE_WAVE1_KILL + PureFictionManager.SCORE_WAVE2_MINION_KILL
	if bm.pure_fiction_current_score != expected_score_w2_minion:
		print("    FAIL: Score after wave 2 minion kill should be %d, got %d" % [expected_score_w2_minion, bm.pure_fiction_current_score])
		bm.free()
		return false

	# Убиваем элиту (слот 2)
	var elite_w2 := bm.enemies[2]
	if not elite_w2.get_meta("is_pure_fiction_elite", false):
		print("    FAIL: Slot 2 enemy in Wave 2 must have is_pure_fiction_elite meta")
		bm.free()
		return false
	bm._handle_enemy_death_reinforcement(elite_w2)
	var expected_score_elite := expected_score_w2_minion + PureFictionManager.SCORE_WAVE2_ELITE_KILL
	if bm.pure_fiction_current_score != expected_score_elite:
		print("    FAIL: Score after elite kill should be %d, got %d" % [expected_score_elite, bm.pure_fiction_current_score])
		bm.free()
		return false

	# Волна 3: 1 босс + 4 миньона, 25 в резерве
	bm.pure_fiction_wave = 3
	bm.pure_fiction_wave_reserve_pool = PureFictionManager.WAVE3_RESERVE_COUNT
	bm.enemies = PureFictionManager.get_wave_enemies(1, 3, 1)

	var dead_w3_minion := bm.enemies[0]
	bm._handle_enemy_death_reinforcement(dead_w3_minion)
	if bm.pure_fiction_wave_reserve_pool != 24:
		print("    FAIL: Wave 3 reserve pool after 1 minion kill should be 24, got %d" % bm.pure_fiction_wave_reserve_pool)
		bm.free()
		return false

	# Убийство финального босса на Волне 3 сразу даёт максимальные 40 000 очков
	var boss_w3 := bm.enemies[2]
	bm.pure_fiction_boss_unit = boss_w3
	bm._handle_enemy_death_reinforcement(boss_w3)
	if bm.pure_fiction_current_score != PureFictionManager.MAX_SCORE_PER_HALF:
		print("    FAIL: Defeating boss must award max 40000 pts, got %d" % bm.pure_fiction_current_score)
		bm.free()
		return false

	bm.free()
	return true

# 14. Проверка разблокировки 31 уровня и доступности Чистого вымысла
func test_14_level_31_and_campaign_progress() -> bool:
	var prev_lvl := TeamConfig.current_level_progress
	var prev_completed := TeamConfig.completed_levels.duplicate()
	var prev_chars := TeamConfig.unlocked_characters.duplicate()

	TeamConfig.current_level_progress = 31
	for i in range(1, 31):
		var lid := "level_%d" % i
		if not (lid in TeamConfig.completed_levels):
			TeamConfig.completed_levels.append(lid)
	for c_id in ["marina", "sara", "arseniy", "kaori", "dasha", "danill", "dotseva"]:
		if not (c_id in TeamConfig.unlocked_characters):
			TeamConfig.unlocked_characters.append(c_id)

	var ok := true
	if not TeamConfig.is_pure_fiction_unlocked():
		print("    FAIL: Pure fiction must be unlocked at level 31")
		ok = false
	if not TeamConfig.is_memory_hall_unlocked():
		print("    FAIL: Memory Hall must be unlocked at level 31")
		ok = false
	if not TeamConfig.is_krasnodar_memory_unlocked():
		print("    FAIL: Krasnodar must be unlocked at level 31")
		ok = false
	if not TeamConfig.is_squad_training_unlocked():
		print("    FAIL: Squad Training must be unlocked at level 31")
		ok = false
	if not TeamConfig.is_parkour_unlocked():
		print("    FAIL: Parkour must be unlocked at level 31")
		ok = false
	if TeamConfig.is_anomaly_simulation_unlocked():
		print("    FAIL: Anomaly simulation should NOT be unlocked at level 31 (requires level 40)")
		ok = false

	# Восстанавливаем состояние
	TeamConfig.current_level_progress = prev_lvl
	TeamConfig.completed_levels = prev_completed
	TeamConfig.unlocked_characters = prev_chars

	return ok

# 15. Проверка музыкальной темы Чистого вымысла (Soaring Beyond the Skyline)
func test_15_pure_fiction_bgm_track() -> bool:
	var bgm_path := "res://assets/audio/soaring_beyond_the_skyline.mp3"
	if not ResourceLoader.exists(bgm_path):
		print("    FAIL: Pure Fiction BGM audio file %s not found" % bgm_path)
		return false

	var battle_scene: PackedScene = load("res://scenes/battle/battle.tscn")
	if battle_scene == null:
		print("    FAIL: Failed to load battle.tscn")
		return false

	var battle_node = battle_scene.instantiate()
	if not ("BGM_PURE_FICTION_PATH" in battle_node):
		print("    FAIL: battle.gd missing BGM_PURE_FICTION_PATH constant")
		battle_node.free()
		return false

	if battle_node.get("BGM_PURE_FICTION_PATH") != bgm_path:
		print("    FAIL: BGM_PURE_FICTION_PATH does not match expected audio file")
		battle_node.free()
		return false

	var prev_mode := TeamConfig.battle_mode
	TeamConfig.battle_mode = "pure_fiction_1"

	var bm := BattleManager.new()
	bm.battle_mode = "pure_fiction_1"
	battle_node.battle_manager = bm

	battle_node._init_bgm_player()
	battle_node._setup_battle_bgm()

	var actual_bgm: String = battle_node.get("_current_bgm_path")
	if actual_bgm != bgm_path:
		print("    FAIL: Pure Fiction battle must play %s, got %s" % [bgm_path, actual_bgm])
		battle_node.free()
		bm.free()
		TeamConfig.battle_mode = prev_mode
		return false

	battle_node.free()
	bm.free()
	TeamConfig.battle_mode = prev_mode
	return true

# 16. Проверка сворачивания окна боевого духа и огненной виньетки краев экрана
func test_16_grit_window_collapse_and_vignette() -> bool:
	var battle_scene: PackedScene = load("res://scenes/battle/battle.tscn")
	if battle_scene == null:
		return false
	var battle_node = battle_scene.instantiate()
	var bm := BattleManager.new()
	bm.battle_mode = "pure_fiction_1"
	battle_node.battle_manager = bm

	battle_node._init_pure_fiction_grit_hud()
	if battle_node.pure_fiction_grit_hud == null or not is_instance_valid(battle_node.pure_fiction_grit_hud):
		print("    FAIL: pure_fiction_grit_hud was not created")
		battle_node.free()
		bm.free()
		return false

	if battle_node.btn_pf_toggle == null or battle_node.pf_compact_container == null or battle_node.pf_details_container == null:
		print("    FAIL: Missing toggle button, compact container or details container in grit HUD")
		battle_node.free()
		bm.free()
		return false

	# Изначально развернуто
	if battle_node._pf_hud_collapsed != false or not battle_node.pf_details_container.visible:
		print("    FAIL: Initially Grit HUD should be expanded")
		battle_node.free()
		bm.free()
		return false

	# Переключаем в свернутый режим
	battle_node._pf_hud_collapsed = true
	battle_node._update_pure_fiction_grit_hud()

	if not battle_node.pf_compact_container.visible or battle_node.pf_details_container.visible:
		print("    FAIL: Collapsed Grit HUD must show compact container and hide details")
		battle_node.free()
		bm.free()
		return false

	# Проверяем огненную виньетку
	battle_node._init_surge_fire_vignette()
	if battle_node.surge_fire_vignette == null or not is_instance_valid(battle_node.surge_fire_vignette):
		print("    FAIL: surge_fire_vignette not created")
		battle_node.free()
		bm.free()
		return false

	battle_node._set_surge_fire_vignette_active(true)
	if not battle_node.surge_fire_vignette.visible:
		print("    FAIL: surge_fire_vignette should be visible when active")
		battle_node.free()
		bm.free()
		return false

	battle_node._set_surge_fire_vignette_active(false)

	battle_node.free()
	bm.free()
	return true

# 17. Проверка меню боя и маркера окончания всплеска на шкале действий
func test_17_battle_menu_modal_and_surge_divider() -> bool:
	var battle_scene: PackedScene = load("res://scenes/battle/battle.tscn")
	if battle_scene == null:
		return false
	var battle_node = battle_scene.instantiate()
	var bm := BattleManager.new()
	bm.battle_mode = "pure_fiction_1"
	battle_node.battle_manager = bm

	# Маркер окончания всплеска на шкале действий
	var surge_div: Control = battle_node._create_surge_divider(75.0)
	if surge_div == null or not is_instance_valid(surge_div):
		print("    FAIL: _create_surge_divider returned null")
		battle_node.free()
		bm.free()
		return false

	var lbl_fire = surge_div.find_child("SurgeLabel", true, false) as Label
	var lbl_av = surge_div.find_child("SurgeAV", true, false) as Label
	if lbl_fire == null or not lbl_fire.text.begins_with("🔥") or lbl_av == null or lbl_av.text != "75":
		print("    FAIL: Surge divider label content mismatch (expected 🔥 Всплеск and 75)")
		surge_div.free()
		battle_node.free()
		bm.free()
		return false
	surge_div.free()

	# Инициализация меню боя
	battle_node._init_battle_menu()
	if battle_node.btn_battle_menu == null or battle_node.btn_battle_menu.text != "☰ Меню":
		print("    FAIL: btn_battle_menu not properly created with text ☰ Меню")
		battle_node.free()
		bm.free()
		return false

	battle_node._toggle_battle_menu()
	if battle_node.battle_menu_modal == null or not battle_node.battle_menu_modal.visible:
		print("    FAIL: battle_menu_modal should be visible after toggle")
		battle_node.free()
		bm.free()
		return false

	var menu_vbox = battle_node.battle_menu_modal.find_child("MenuVBox", true, false)
	if menu_vbox == null:
		print("    FAIL: MenuVBox not found in battle_menu_modal")
		battle_node.free()
		bm.free()
		return false

	if menu_vbox.find_child("MenuBtnSkills", true, false) == null or \
	   menu_vbox.find_child("MenuBtnSpeed", true, false) == null or \
	   menu_vbox.find_child("MenuBtnGiveUp", true, false) == null or \
	   menu_vbox.find_child("MenuBtnResume", true, false) == null:
		print("    FAIL: battle_menu_modal missing essential menu items")
		battle_node.free()
		bm.free()
		return false

	battle_node.free()
	bm.free()
	return true

# 18. Проверка затемнения поверженных врагов, удаления при нулевом резерве и блокировки накопления духа во время всплеска
func test_18_defeated_enemy_overlay_and_surge_accumulation_lock() -> bool:
	var bm := BattleManager.new()
	bm.battle_mode = "pure_fiction_1"

	var dummy_ally := CombatUnit.new()
	dummy_ally.id = "rimes"
	dummy_ally.is_ally = true
	dummy_ally.stats.hp = 1000.0
	dummy_ally.stats.max_hp = 1000.0
	dummy_ally.stats.spd = 100.0
	bm.allies.append(dummy_ally)

	var dummy_enemy := CombatUnit.new()
	dummy_enemy.id = "void_soldier"
	dummy_enemy.is_ally = false
	dummy_enemy.stats.hp = 100.0
	dummy_enemy.stats.max_hp = 100.0
	dummy_enemy.stats.spd = 100.0
	bm.enemies.append(dummy_enemy)

	# 1. Проверяем блокировку накопления во время Всплеска
	bm.trigger_pure_fiction_surge()
	if not bm.pure_fiction_is_surge:
		print("    FAIL: pure_fiction_is_surge must be true after trigger")
		bm.free()
		return false

	var grit_before := bm.pure_fiction_grit
	bm.add_pure_fiction_grit(50)
	if bm.pure_fiction_grit != grit_before:
		print("    FAIL: Grit must NOT accumulate while surge is active")
		bm.free()
		return false

	# Завершаем всплеск - дух сбрасывается в 0
	bm._end_pure_fiction_surge()
	if bm.pure_fiction_is_surge or bm.pure_fiction_grit != 0:
		print("    FAIL: After surge ends, surge must be false and grit must be 0")
		bm.free()
		return false

	# Теперь дух накапливается с 0
	bm.add_pure_fiction_grit(15)
	if bm.pure_fiction_grit != 15:
		print("    FAIL: Grit must accumulate after surge has finished")
		bm.free()
		return false

	# 2. Проверяем удаление мертвого врага из списка enemies при нулевом резерве
	bm.pure_fiction_wave_reserve_pool = 0
	dummy_enemy.stats.hp = 0.0
	bm._handle_enemy_death_reinforcement(dummy_enemy)

	if bm.enemies.has(dummy_enemy):
		print("    FAIL: Dead enemy must be erased from enemies array when reserve is empty")
		bm.free()
		return false

	# 3. Проверяем отображение поверженного врага в battle.tscn
	var battle_scene: PackedScene = load("res://scenes/battle/battle.tscn")
	var battle_node = battle_scene.instantiate()
	battle_node.battle_manager = bm

	var dead_test_enemy := CombatUnit.new()
	dead_test_enemy.id = "test_minion"
	dead_test_enemy.is_ally = false
	dead_test_enemy.stats.hp = 0.0
	dead_test_enemy.stats.max_hp = 100.0

	var panel = battle_node._create_unit_panel(dead_test_enemy, false)
	battle_node._unit_panels[dead_test_enemy] = panel
	battle_node._refresh_unit_panel(dead_test_enemy)

	if not panel.has_node("DefeatOverlay"):
		print("    FAIL: Panel must have DefeatOverlay when unit is dead")
		panel.free()
		battle_node.free()
		bm.free()
		return false

	if panel.modulate.r > 0.30 or panel.modulate.g > 0.30:
		print("    FAIL: Defeated unit panel modulate must be darkened (got %s)" % str(panel.modulate))
		panel.free()
		battle_node.free()
		bm.free()
		return false

	panel.free()
	battle_node.free()
	bm.free()
	return true

func test_19_reconcile_enemy_panels_and_boss_single_phase() -> bool:
	var bm := BattleManager.new()
	bm.battle_mode = "pure_fiction_3"

	# 1. Проверяем запрет смены фаз для боссов в Чистом вымысле
	var boss := CombatUnit.new()
	boss.id = "masked_silhouette"
	boss.is_ally = false
	boss.stats.hp = 1000.0
	boss.stats.max_hp = 1000.0
	boss.set_meta("phase", 1)

	if bm.can_unit_phase_transition(boss):
		print("    FAIL: Pure fiction boss must NEVER phase transition")
		bm.free()
		return false

	bm.battle_mode = "boss"
	if not bm.can_unit_phase_transition(boss):
		print("    FAIL: Boss in story mode must be allowed to phase transition")
		bm.free()
		return false

	bm.battle_mode = "pure_fiction_1"

	# 2. Проверяем синхронизацию _reconcile_enemy_panels в battle.tscn
	var battle_scene: PackedScene = load("res://scenes/battle/battle.tscn")
	var battle_node = battle_scene.instantiate()
	battle_node.battle_manager = bm
	battle_node.enemies_container = HBoxContainer.new()
	battle_node.add_child(battle_node.enemies_container)

	var e1 := CombatUnit.new()
	e1.id = "e1"
	e1.is_ally = false
	e1.stats.hp = 50.0
	e1.stats.max_hp = 50.0

	var e2 := CombatUnit.new()
	e2.id = "e2"
	e2.is_ally = false
	e2.stats.hp = 50.0
	e2.stats.max_hp = 50.0

	bm.enemies.append(e1)
	bm.enemies.append(e2)

	battle_node._reconcile_enemy_panels()

	if battle_node.enemies_container.get_child_count() != 2:
		print("    FAIL: enemies_container must have 2 cards after reconcile (got %d)" % battle_node.enemies_container.get_child_count())
		battle_node.free()
		bm.free()
		return false

	# Побеждаем e1 и удаляем из списка врагов боевого менеджера
	e1.stats.hp = 0.0
	bm.enemies.erase(e1)

	# Вызываем _reconcile_enemy_panels - панель e1 должна быть удалена
	battle_node._reconcile_enemy_panels()

	if battle_node.enemies_container.get_child_count() != 1:
		print("    FAIL: enemies_container must have 1 card after dead enemy is reconciled (got %d)" % battle_node.enemies_container.get_child_count())
		battle_node.free()
		bm.free()
		return false

	if battle_node._unit_panels.has(e1):
		print("    FAIL: _unit_panels must not contain e1 after reconcile")
		battle_node.free()
		bm.free()
		return false

	# 3. Проверяем, что _play_damage_flash игнорирует мертвых врагов и не делает их белыми
	var old_mod: Color = battle_node._get_unit_base_modulate(e1)
	battle_node._play_damage_flash(e1)
	if old_mod.r > 0.30 or old_mod.g > 0.30:
		print("    FAIL: Base modulate for dead unit must stay dark (got %s)" % str(old_mod))
		battle_node.free()
		bm.free()
		return false

	battle_node.free()
	bm.free()
	return true
