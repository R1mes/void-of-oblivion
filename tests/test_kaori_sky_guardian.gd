extends Node

const KaoriSkyGuardianAbilities = preload("res://scripts/characters/kaori_sky_guardian.gd")

func _ready() -> void:
	print("\n========================================================")
	print("  ЗАПУСК ТЕСТОВ: КАОРИ • ХРАНИТЕЛЬ НЕБЕС (kaori_sky_guardian)")
	print("========================================================\n")
	
	var passed := 0
	var failed := 0

	var tests := [
		"test_1_kaori_stats_and_creation",
		"test_2_kiki_summon_and_inheritance",
		"test_3_basic_attack",
		"test_4_skill_q_prism_and_fire_weakness",
		"test_5_prism_extra_damage_and_toughness",
		"test_6_skill_e_light_conduit_requirement_and_summon_or_heal",
		"test_7_ultimate_summon_or_joint_attack",
		"test_8_talent_weakness_break",
		"test_9_kiki_skill_blast_and_talent_speed",
		"test_10_kiki_talent_break_light_conduit",
		"test_11_traces",
		"test_12_e1_def_ignore_and_free_skill_q",
		"test_13_e2_kiki_extra_turn",
		"test_14_e4_kiki_cc_immunity_and_advance",
		"test_15_e6_fire_res_pen_and_speed_thresholds",
		"test_16_technique",
		"test_17_battle_info_provider_and_kiki_ai",
		"test_18_skill_q_null_target_safe_and_relics_and_banner_and_splash",
		"test_19_prism_crystal_mark_overlay_and_ultimate_advance",
		"test_20_fixes_weakness_ult_freeze_and_light_conduit",
		"test_21_memosprite_shield_and_kiki_card",
	]

	for t_name in tests:
		var res = call(t_name)
		var ok: bool = false
		if res is bool:
			ok = res
		else:
			ok = await res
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

func _create_dummy_enemy(hp: float = 50000.0, toughness: float = 60.0) -> CombatUnit:
	var enemy := CombatUnit.new()
	enemy.setup_from_template({
		"id": "dummy_target",
		"name": "Тестовый манекен",
		"element": CombatConstants.Element.PHYSICAL,
		"path": CombatConstants.Path.DESTRUCTION,
		"is_ally": false,
		"eidolon": 0,
		"stats": {
			"hp": hp,
			"atk": 500,
			"def": 300,
			"spd": 80,
			"crit_rate": 0.05,
			"crit_dmg": 0.50,
			"effect_hit_rate": 0.0,
			"effect_res": 0.0,
			"break_effect": 0.0,
			"weakness_efficiency": 0.0,
		},
	})
	enemy.max_toughness = toughness
	enemy.toughness = toughness
	enemy.weaknesses = [CombatConstants.Element.FIRE, CombatConstants.Element.PHYSICAL]
	return enemy

func test_1_kaori_stats_and_creation() -> bool:
	var kaori := KaoriSkyGuardianAbilities.create_unit(0)
	if kaori.id != "kaori_sky_guardian": return false
	if kaori.element != CombatConstants.Element.FIRE: return false
	if kaori.path != CombatConstants.Path.REMEMBRANCE: return false
	if kaori.stats.hp != 2600.0 or kaori.stats.max_hp != 2600.0: return false
	if kaori.stats.atk != 1850.0: return false
	if kaori.stats.def != 700.0: return false
	if kaori.stats.spd != 108.0: return false
	if kaori.stats.crit_rate != 0.05: return false
	if kaori.stats.crit_dmg != 0.50: return false
	if kaori.stats.break_effect != 0.80: return false
	if kaori.max_energy != 180.0: return false

	# Проверка фракций
	var factions := FactionSystem.get_unit_factions("kaori_sky_guardian")
	if not "sky_guardians" in factions or not "radiance" in factions:
		return false
	return true

func test_2_kiki_summon_and_inheritance() -> bool:
	var bm := _setup_test_bm()
	var kaori := KaoriSkyGuardianAbilities.create_unit(0)
	bm.allies.append(kaori)

	var def := KaoriSkyGuardianAbilities.create_kiki_definition()
	var kiki := MemospriteSystem.summon(kaori, def, bm)
	if kiki == null: return false
	if kiki.id != "kiki_memosprite": return false
	if kiki.element != CombatConstants.Element.FIRE: return false
	if kiki.path != CombatConstants.Path.REMEMBRANCE: return false

	# Скорость: 35% от скорости Каори (108 * 0.35 = 37.8)
	var expected_spd := 108.0 * 0.35
	if absf(kiki.stats.spd - expected_spd) > 0.1: return false

	# Макс ХП: 66% от макс. ХП Каори + 720 (2600 * 0.66 + 720 = 2436)
	var expected_hp := 2600.0 * 0.66 + 720.0
	if absf(kiki.stats.max_hp - expected_hp) > 0.1: return false

	# Остальные характеристики идентичны
	if kiki.stats.atk != kaori.stats.atk: return false
	if kiki.stats.def != kaori.stats.def: return false
	if kiki.stats.crit_rate != kaori.stats.crit_rate: return false
	if kiki.stats.crit_dmg != kaori.stats.crit_dmg: return false
	return true

func test_3_basic_attack() -> bool:
	var bm := _setup_test_bm()
	var kaori := KaoriSkyGuardianAbilities.create_unit(0)
	kaori.energy = 0.0
	var enemy := _create_dummy_enemy(50000.0, 60.0)
	bm.allies.append(kaori)
	bm.enemies.append(enemy)

	bm.skill_points = 2
	KaoriSkyGuardianAbilities.execute_basic_attack(kaori, enemy, bm)

	# +1 SP (2 -> 3)
	if bm.skill_points != 3: return false
	# +20 Energy
	if kaori.energy != 20.0: return false
	# 10 Toughness reduction (60 -> 50)
	if absf(enemy.toughness - 50.0) > 0.01: return false
	return true

func test_4_skill_q_prism_and_fire_weakness() -> bool:
	var bm := _setup_test_bm()
	var kaori := KaoriSkyGuardianAbilities.create_unit(0)
	var enemy1 := _create_dummy_enemy(50000.0, 90.0)
	enemy1.weaknesses = [CombatConstants.Element.PHYSICAL] # без огня изначально
	var enemy2 := _create_dummy_enemy(50000.0, 90.0)
	bm.allies.append(kaori)
	bm.enemies.append(enemy1)
	bm.enemies.append(enemy2)

	bm.skill_points = 3
	KaoriSkyGuardianAbilities.execute_skill_q(kaori, enemy1, bm)

	# Тратит 1 SP (3 -> 2)
	if bm.skill_points != 2: return false
	# Добавляет огненную уязвимость на 2 хода
	if not CombatConstants.Element.FIRE in enemy1.weaknesses: return false
	if int(enemy1.get_meta("kaori_sg_fire_weakness_turns", 0)) != 2: return false

	# Наложен статус «Тысячегранная призма»
	if not enemy1.has_meta("kaori_prism"): return false

	# Проверяем уникальность: переналожение на enemy2 снимает статус с enemy1
	KaoriSkyGuardianAbilities.execute_skill_q(kaori, enemy2, bm)
	if enemy1.has_meta("kaori_prism"): return false
	if not enemy2.has_meta("kaori_prism"): return false
	return true

func test_5_prism_extra_damage_and_toughness() -> bool:
	var bm := _setup_test_bm()
	var kaori := KaoriSkyGuardianAbilities.create_unit(0)
	var enemy := _create_dummy_enemy(50000.0, 60.0)
	enemy.set_meta("kaori_prism", true)
	enemy.weaknesses = [CombatConstants.Element.ICE] # Нет огненной уязвимости!
	bm.allies.append(kaori)
	bm.enemies.append(enemy)

	var init_hp := enemy.stats.hp
	var init_tgh := enemy.toughness
	KaoriSkyGuardianAbilities.trigger_prism_extra_hit(kaori, enemy, bm)

	# Наносит урон 30% СА Каори
	var dmg_taken := init_hp - enemy.stats.hp
	if dmg_taken <= 0.0: return false

	# Снижает 10 единиц стойкости вне зависимости от типа уязвимости (60 -> 50)
	if absf(enemy.toughness - (init_tgh - 10.0)) > 0.01: return false
	return true

func test_6_skill_e_light_conduit_requirement_and_summon_or_heal() -> bool:
	var bm := _setup_test_bm()
	var kaori := KaoriSkyGuardianAbilities.create_unit(0)
	bm.allies.append(kaori)

	# 1. 0 зарядов Проводника света: Навык E не срабатывает
	kaori.set_meta("light_conduit_stacks", 0)
	KaoriSkyGuardianAbilities.execute_skill_e(kaori, bm)
	var kiki := KaoriSkyGuardianAbilities.get_kiki_sprite(kaori, bm)
	if kiki != null: return false # Кики не должна быть призвана

	# 2. Даем 1 заряд: призывает Кики и тратит заряд
	kaori.set_meta("light_conduit_stacks", 1)
	KaoriSkyGuardianAbilities.execute_skill_e(kaori, bm)
	kiki = KaoriSkyGuardianAbilities.get_kiki_sprite(kaori, bm)
	if kiki == null or not kiki.is_alive(): return false
	if int(kaori.get_meta("light_conduit_stacks", 0)) != 0: return false

	# 3. Кики ранена: даем 1 заряд и используем Навык E -> лечит Кики (40% макс ХП + 300)
	kiki.stats.hp = 500.0
	kaori.set_meta("light_conduit_stacks", 1)
	KaoriSkyGuardianAbilities.execute_skill_e(kaori, bm)
	var expected_heal := kiki.stats.max_hp * 0.40 + 300.0
	if absf(kiki.stats.hp - (500.0 + expected_heal)) > 1.0: return false
	return true

func test_7_ultimate_summon_or_joint_attack() -> bool:
	var bm := _setup_test_bm()
	var kaori := KaoriSkyGuardianAbilities.create_unit(0)
	var enemy1 := _create_dummy_enemy(50000.0, 90.0)
	enemy1.weaknesses = [CombatConstants.Element.ICE] # нет огня
	var enemy2 := _create_dummy_enemy(50000.0, 90.0)
	enemy2.weaknesses = [CombatConstants.Element.ICE] # нет огня
	bm.allies.append(kaori)
	bm.enemies.append(enemy1)
	bm.enemies.append(enemy2)

	# 1. Без Кики: Ульт призывает Кики и продвигает её действие на 40%
	KaoriSkyGuardianAbilities.execute_ultimate(kaori, bm)
	var kiki := KaoriSkyGuardianAbilities.get_kiki_sprite(kaori, bm)
	if kiki == null or not kiki.is_alive(): return false
	var full_av: float = 10000.0 / kiki.stats.get_effective_spd()
	if absf(kiki.action_value - (full_av * 0.60)) > 0.5: return false

	# 2. С призванной Кики: Совместная атака!
	# Каори: 100% СА и 10 стойкости. Кики: (0.5 * ЭП + 100)% СА и 40 стойкости.
	# Суммарно по стойкости: 10 + 40 = 50 единиц стойкости (игнорируя уязвимости!)
	var tgh_before := enemy1.toughness
	KaoriSkyGuardianAbilities.execute_ultimate(kaori, bm)
	if absf(enemy1.toughness - (tgh_before - 50.0)) > 0.1: return false
	if absf(enemy2.toughness - (tgh_before - 50.0)) > 0.1: return false
	return true

func test_8_talent_weakness_break() -> bool:
	var bm := _setup_test_bm()
	var kaori := KaoriSkyGuardianAbilities.create_unit(0)
	kaori.energy = 50.0
	kaori.stats.hp = 1000.0
	var enemy := _create_dummy_enemy(50000.0, 30.0)
	bm.allies.append(kaori)
	bm.enemies.append(enemy)

	# 1. Каори пробивает уязвимость: +5 энергии и +5% макс ХП + 120
	ToughnessSystem.apply_weakness_hit(kaori, enemy, bm, 1.0)
	if kaori.energy != 55.0: return false
	var expected_hp := 1000.0 + (kaori.stats.max_hp * 0.05 + 120.0)
	if absf(kaori.stats.hp - expected_hp) > 1.0: return false

	# 2. Союзник пробивает, пока Кики на поле боя
	var def := KaoriSkyGuardianAbilities.create_kiki_definition()
	var kiki := MemospriteSystem.summon(kaori, def, bm)
	var ally := CombatUnit.new()
	ally.setup_from_template({
		"id": "other_ally", "name": "Союзник", "element": CombatConstants.Element.PHYSICAL,
		"path": CombatConstants.Path.HUNT, "is_ally": true, "eidolon": 0,
		"stats": {"hp": 2000, "atk": 1000, "def": 500, "spd": 100, "crit_rate": 0.0, "crit_dmg": 0.0, "effect_hit_rate": 0.0, "effect_res": 0.0, "break_effect": 0.0, "weakness_efficiency": 0.0}
	})
	bm.allies.append(ally)

	var enemy2 := _create_dummy_enemy(50000.0, 30.0)
	bm.enemies.append(enemy2)
	var hp_before := enemy2.stats.hp
	ToughnessSystem.apply_weakness_hit(ally, enemy2, bm, 1.0)

	# Кики нанесла доп. урон (0.2 * ЭП)% от СА Кики
	if enemy2.stats.hp >= hp_before: return false
	return true

func test_9_kiki_skill_blast_and_talent_speed() -> bool:
	var bm := _setup_test_bm()
	var kaori := KaoriSkyGuardianAbilities.create_unit(0)
	var def := KaoriSkyGuardianAbilities.create_kiki_definition()
	var kiki := MemospriteSystem.summon(kaori, def, bm)
	bm.allies.append(kaori)

	var e1 := _create_dummy_enemy(50000.0, 90.0)
	var e2 := _create_dummy_enemy(50000.0, 90.0) # центральный
	var e3 := _create_dummy_enemy(50000.0, 90.0)
	bm.enemies = [e1, e2, e3]

	# Центральный враг имеет Тысячегранную призму
	e2.set_meta("kaori_prism", true)

	var init_kiki_spd := kiki.stats.get_effective_spd()
	KaoriSkyGuardianAbilities.execute_kiki_skill(kiki, e2, bm)

	# Главная цель: -30 стойкости от навыка + 10 стойкости от призмы = 50 стойкости (90 -> 50)
	if absf(e2.toughness - 50.0) > 0.1: return false
	# Соседние враги: по -10 стойкости (90 -> 80)
	if absf(e1.toughness - 80.0) > 0.1: return false
	if absf(e3.toughness - 80.0) > 0.1: return false

	# Талант Кики: при атаке цели с Тысячегранной призмой скорость Кики повышается на 55
	if absf(kiki.stats.get_effective_spd() - (init_kiki_spd + 55.0)) > 0.1: return false
	if int(kiki.get_meta("kiki_prism_spd_stacks", 0)) != 1: return false

	# 2. Проверка перенаправления ударов по одиночной цели:
	var e_solo := _create_dummy_enemy(50000.0, 90.0)
	bm.enemies = [e_solo]
	KaoriSkyGuardianAbilities.execute_kiki_skill(kiki, e_solo, bm)
	# Основной удар: -30 стойкости. Два перенаправленных соседних удара: по -10 стойкости.
	# Суммарно: -30 - 10 - 10 = -50 стойкости (90 -> 40).
	if absf(e_solo.toughness - 40.0) > 0.1: return false

	return true

func test_10_kiki_talent_break_light_conduit() -> bool:
	var bm := _setup_test_bm()
	var kaori := KaoriSkyGuardianAbilities.create_unit(0)
	var def := KaoriSkyGuardianAbilities.create_kiki_definition()
	var kiki := MemospriteSystem.summon(kaori, def, bm)
	bm.allies.append(kaori)

	var enemy := _create_dummy_enemy(50000.0, 30.0)
	bm.enemies.append(enemy)

	bm.current_unit = kiki
	var be_before := kiki.get_effective_be()
	ToughnessSystem.apply_weakness_hit(kiki, enemy, bm, 1.0)

	# Кики получает 1 уровень «Проводник света» (макс 3)
	if int(kiki.get_meta("light_conduit_stacks", 0)) != 1: return false
	if int(kaori.get_meta("light_conduit_stacks", 0)) != 1: return false

	# Каждый уровень повышает ЭП Кики на 20% (+0.20)
	var be_after := kiki.get_effective_be()
	if absf(be_after - (be_before + 0.20)) > 0.01: return false
	return true

func test_11_traces() -> bool:
	var bm := _setup_test_bm()
	var kaori := KaoriSkyGuardianAbilities.create_unit(0)
	var def := KaoriSkyGuardianAbilities.create_kiki_definition()
	var kiki := MemospriteSystem.summon(kaori, def, bm)
	bm.allies.append(kaori)

	# 1. След 1: Цель со статусом Тысячегранная призма получает +45% урона Пробития и Суперпробития
	var enemy := _create_dummy_enemy(50000.0, 60.0)
	enemy.statuses.toughness_broken = true
	var sb_normal := DamageCalculator.calc_super_break_damage(kiki, enemy, 30.0)
	enemy.set_meta("kaori_prism", true)
	var sb_prism := DamageCalculator.calc_super_break_damage(kiki, enemy, 30.0)
	if absf(sb_prism - sb_normal * 1.45) > 1.0: return false

	# 2. След 2: Если ЭП Кики >= 150%/300%, урон стойкости преобразуется в 100%/150% Суперпробития
	var enemy2 := _create_dummy_enemy(50000.0, 60.0)
	enemy2.statuses.toughness_broken = true
	var hp_before := enemy2.stats.hp
	# Устанавливаем ЭП Кики = 1.60 (160%)
	kiki.stats.break_effect = 1.60
	KaoriSkyGuardianAbilities.apply_kiki_trace2_super_break(kiki, enemy2, 30.0, bm)
	if enemy2.stats.hp >= hp_before: return false

	# 3. След 3: За каждые 10 ед. СА Кики выше 1800 ее ЭП повышается на 0.8%
	kiki.stats.break_effect = 0.80
	kiki.stats.atk = 1900.0 # 100 выше 1800 -> 10 шагов -> +8% (+0.08)
	var eff_be := kiki.get_effective_be()
	# 0.80 base + 0.08 trace 3 = 0.88
	if absf(eff_be - 0.88) > 0.005: return false
	return true

func test_12_e1_def_ignore_and_free_skill_q() -> bool:
	var bm := _setup_test_bm()
	var kaori := KaoriSkyGuardianAbilities.create_unit(1) # E1
	var enemy := _create_dummy_enemy(50000.0, 90.0)
	bm.allies.append(kaori)
	bm.enemies.append(enemy)

	# 1. 0 SP для Навыка Q
	bm.skill_points = 0
	KaoriSkyGuardianAbilities.execute_skill_q(kaori, enemy, bm)
	if bm.skill_points != 0: return false

	# 2. Игнорирование 15% защиты
	var def_mult_e0 := DamageCalculator.get_def_multiplier(KaoriSkyGuardianAbilities.create_unit(0), enemy)
	var def_mult_e1 := DamageCalculator.get_def_multiplier(kaori, enemy)
	if def_mult_e1 <= def_mult_e0: return false
	return true

func test_13_e2_kiki_extra_turn() -> bool:
	var bm := _setup_test_bm()
	var kaori := KaoriSkyGuardianAbilities.create_unit(2) # E2
	var def := KaoriSkyGuardianAbilities.create_kiki_definition()
	var kiki := MemospriteSystem.summon(kaori, def, bm)
	bm.allies.append(kaori)

	var enemy := _create_dummy_enemy(100.0, 30.0)
	bm.enemies.append(enemy)

	# Включаем контекст навыка Кики
	bm.set_meta("in_kiki_skill_action", true)
	KaoriSkyGuardianAbilities.check_and_grant_e2_extra_turn(kiki, bm, "тестовая победа")
	bm.remove_meta("in_kiki_skill_action")

	# Должен быть получен флаг дополнительного хода
	if not bool(kiki.get_meta("e2_extra_turn_used_this_turn", false)): return false
	if not bool(kiki.get_meta("is_extra_turn", false)): return false
	return true

func test_14_e4_kiki_cc_immunity_and_advance() -> bool:
	var bm := _setup_test_bm()
	var kaori := KaoriSkyGuardianAbilities.create_unit(4) # E4
	var def := KaoriSkyGuardianAbilities.create_kiki_definition()
	var kiki := MemospriteSystem.summon(kaori, def, bm)
	kiki.set_meta("e4_cc_immune", true)
	bm.allies.append(kaori)

	var av_before := kiki.action_value
	var intercepted := KaoriSkyGuardianAbilities.check_kiki_cc_attempt(kiki, bm)
	if not intercepted: return false
	# Действие продвинуто на 50%
	if kiki.action_value >= av_before: return false
	return true

func test_15_e6_fire_res_pen_and_speed_thresholds() -> bool:
	var bm := _setup_test_bm()
	var kaori := KaoriSkyGuardianAbilities.create_unit(6) # E6
	var def := KaoriSkyGuardianAbilities.create_kiki_definition()
	var kiki := MemospriteSystem.summon(kaori, def, bm)
	bm.allies.append(kaori)

	var enemy := _create_dummy_enemy(50000.0, 90.0)
	enemy.weaknesses = [CombatConstants.Element.PHYSICAL] # нет огня (базовый RES = 20%)

	# Пробитие огненного RES на 20%
	var res_mult_e0 := DamageCalculator.get_res_multiplier(KaoriSkyGuardianAbilities.create_unit(0), enemy)
	var res_mult_e6 := DamageCalculator.get_res_multiplier(kaori, enemy)
	# e0 = 1 - 0.20 = 0.80; e6 = 1 - (0.20 - 0.20) = 1.00
	if absf(res_mult_e6 - (res_mult_e0 + 0.20)) > 0.01: return false

	# Бонусы скорости: > 160 -> +10% DMG, > 240 -> +30% DMG, > 320 -> +60% DMG
	kiki.stats.spd = 350.0
	var res_dmg := DamageCalculator.calc_damage(kiki, enemy, 1.0)
	if float(res_dmg.get("damage", 0.0)) <= 0.0: return false
	return true

func test_16_technique() -> bool:
	var bm := _setup_test_bm()
	var kaori := KaoriSkyGuardianAbilities.create_unit(0)
	var e1 := _create_dummy_enemy(50000.0, 90.0)
	e1.weaknesses = [CombatConstants.Element.PHYSICAL]
	var e2 := _create_dummy_enemy(50000.0, 90.0)
	e2.weaknesses = [CombatConstants.Element.PHYSICAL]
	bm.allies.append(kaori)
	bm.enemies = [e1, e2]

	KaoriSkyGuardianAbilities.apply_technique(bm.enemies, kaori, bm)

	# Наложена огненная уязвимость на 2 хода
	if not CombatConstants.Element.FIRE in e1.weaknesses: return false
	if not CombatConstants.Element.FIRE in e2.weaknesses: return false
	# Снижено 20 стойкости (90 -> 70)
	if absf(e1.toughness - 70.0) > 0.1: return false
	if absf(e2.toughness - 70.0) > 0.1: return false
	return true

func test_17_battle_info_provider_and_kiki_ai() -> bool:
	var kaori := KaoriSkyGuardianAbilities.create_unit(0)
	var text := BattleInfoProvider.get_skills_text(kaori)
	if text.is_empty(): return false
	if not "Каори • Хранитель небес" in text: return false
	if not "Тысячегранная призма" in text: return false
	if not "Кики бежит на помощь!" in text: return false

	# Проверка таргетинга Кики
	var bm := _setup_test_bm()
	var def := KaoriSkyGuardianAbilities.create_kiki_definition()
	var kiki := MemospriteSystem.summon(kaori, def, bm)
	var e1 := _create_dummy_enemy(1000.0, 60.0) # меньше ХП
	var e2 := _create_dummy_enemy(99999.0, 60.0) # больше ХП, но с призмой
	e2.set_meta("kaori_prism", true)
	bm.enemies = [e1, e2]

	var target := KaoriSkyGuardianAbilities.select_kiki_target(kiki, bm)
	if target != e2: return false # должен выбрать e2 с призмой!
	return true

func test_18_skill_q_null_target_safe_and_relics_and_banner_and_splash() -> bool:
	var bm := _setup_test_bm()
	var kaori := KaoriSkyGuardianAbilities.create_unit(0)
	var e1 := _create_dummy_enemy(50000.0, 90.0)
	bm.allies = [kaori]
	bm.enemies = [e1]

	# 1. Проверка безопасности вызова Skill Q при target == null (раньше вызывало crash set_meta on null)
	KaoriSkyGuardianAbilities.execute_skill_q(kaori, null, bm)
	if not e1.has_meta("kaori_prism"): return false

	# 2. Проверка баннеров
	var banner_found_service := false
	for b in BannerService.DEFAULT_BANNERS:
		if b.get("id") == "kaori_sky_guardian":
			banner_found_service = true
			break
	if not banner_found_service: return false

	var mm_scene = load("res://scenes/main_menu/main_menu.gd")
	var banner_found_mm := false
	for b in mm_scene.BANNERS:
		if b.get("id") == "kaori_sky_guardian":
			banner_found_mm = true
			break
	if not banner_found_mm: return false

	# 3. Проверка подходящих персонажей для реликвий
	var defector_chars := CharacterRegistry.get_suitable_characters_for_relic_set("dark_side_defector")
	if not "Каори • Хранитель небес" in defector_chars: return false

	var ruins_chars := CharacterRegistry.get_suitable_characters_for_relic_set("ruins_hq")
	if not "Каори • Хранитель небес" in ruins_chars: return false

	# 4. Проверка рекомендаций для Ленской • Хранитель небес
	var lenskaya_allies := CharacterRegistry.get_recommendation("lenskaya_sky_guardian", "allies")
	if not "Каори • Хранитель небес" in lenskaya_allies or not "Лучший" in lenskaya_allies: return false

	# 5. Проверка сплеш-арта Каори и Кики
	if not CharacterRegistry.has_character_splash("kaori_sky_guardian"): return false
	var splash_kaori := CharacterRegistry.get_character_splash("kaori_sky_guardian")
	if splash_kaori == null or splash_kaori.get_width() <= 0: return false

	var splash_kiki := CharacterRegistry.get_character_splash("kiki_memosprite")
	if splash_kiki == null or splash_kiki.get_width() <= 0: return false

	return true

func test_19_prism_crystal_mark_overlay_and_ultimate_advance() -> bool:
	var bm := _setup_test_bm()
	var kaori := KaoriSkyGuardianAbilities.create_unit(0)
	var e1 := _create_dummy_enemy(50000.0, 90.0)
	var dummy_ally := _create_dummy_enemy(10000.0, 60.0)
	dummy_ally.id = "sara"
	dummy_ally.is_ally = true

	bm.allies = [kaori, dummy_ally]
	bm.enemies = [e1]

	# 1. Проверка описания ультимейта в BattleInfoProvider
	var skills_text := BattleInfoProvider.get_skills_text(kaori)
	if not "продвигает его действие на 40% (только если Кики не призвана)" in skills_text:
		return false

	# 2. Проверка логики метки «Тысячегранная призма» (KaoriPrismMarkOverlay)
	var battle_script = load("res://scenes/battle/battle.gd")
	var panel := PanelContainer.new()
	add_child(panel)

	var prism_mark = battle_script.KaoriPrismMarkOverlay.new(panel, e1, bm)
	panel.add_child(prism_mark)

	# 2a. Враг без призмы, ход Каори -> метка неактивна
	bm.current_unit = kaori
	if prism_mark.is_mark_active():
		panel.queue_free()
		return false

	# 2b. Враг с призмой, но ход другого персонажа -> метка неактивна
	e1.set_meta("kaori_prism", true)
	bm.current_unit = dummy_ally
	if prism_mark.is_mark_active():
		panel.queue_free()
		return false

	# 2c. Враг с призмой, ход Каори -> метка активна!
	bm.current_unit = kaori
	if not prism_mark.is_mark_active():
		panel.queue_free()
		return false

	# 2d. Враг с призмой, ход Кики -> метка активна!
	var def := KaoriSkyGuardianAbilities.create_kiki_definition()
	var kiki := MemospriteSystem.summon(kaori, def, bm)
	bm.current_unit = kiki
	if not prism_mark.is_mark_active():
		panel.queue_free()
		return false

	# 2e. Проверка прозрачности: полупрозрачная без наведения, проявляется при наведении
	prism_mark.set_hover_for_test(false)
	for i in range(10):
		prism_mark._process(0.1)
	var faint_alpha: float = prism_mark.get_current_alpha()
	if faint_alpha < 0.20 or faint_alpha > 0.35:
		panel.queue_free()
		return false

	prism_mark.set_hover_for_test(true)
	for i in range(15):
		prism_mark._process(0.1)
	var hover_alpha: float = prism_mark.get_current_alpha()
	if hover_alpha < 0.85:
		panel.queue_free()
		return false

	# 2f. Проверка фокуса переключения цели (A / D)
	prism_mark.set_focus_for_test(false)
	for i in range(10):
		prism_mark._process(0.1)
	if prism_mark.get_current_alpha() > 0.35:
		panel.queue_free()
		return false

	prism_mark.set_focus_for_test(true)
	for i in range(15):
		prism_mark._process(0.1)
	if prism_mark.get_current_alpha() < 0.85:
		panel.queue_free()
		return false

	panel.queue_free()
	return true

func test_20_fixes_weakness_ult_freeze_and_light_conduit() -> bool:
	var bm := _setup_test_bm()
	add_child(bm)
	bm.phase = bm.Phase.RUNNING
	
	# Создаем команду: Марина ХН, Ленская ХН, Каори ХН
	var marina := MarinaSkyGuardianAbilities.create_unit(0)
	var lenskaya := LenskayaSkyGuardianAbilities.create_unit(0)
	var kaori := KaoriSkyGuardianAbilities.create_unit(0)
	bm.allies = [marina, lenskaya, kaori]
	
	# Призываем духов памяти
	var def_ego := MarinaSkyGuardianAbilities.create_ego_definition()
	var ego := MemospriteSystem.summon(marina, def_ego, bm)
	var def_kiki := KaoriSkyGuardianAbilities.create_kiki_definition()
	var kiki := MemospriteSystem.summon(kaori, def_kiki, bm)
	
	# 1. Проверка слабости (Issue 1): Враг БЕЗ уязвимости к ветру (Quantum, Imaginary, Fire)
	var enemy := _create_dummy_enemy(100000.0, 100.0)
	enemy.weaknesses = [CombatConstants.Element.QUANTUM, CombatConstants.Element.IMAGINARY, CombatConstants.Element.FIRE]
	bm.enemies.append(enemy)
	
	# Накладываем Призму и Врага Свечения
	enemy.set_meta("kaori_prism", true)
	enemy.set_meta("lenskaya_radiance_enemy_turns", 3)
	
	var initial_tgh: float = enemy.toughness
	bm._execute_basic_attack(marina, enemy)
	print("DEBUG: after bm._execute_basic_attack(marina, enemy), tgh: ", enemy.toughness, " initial: ", initial_tgh)
	
	var tgh_before_ego := enemy.toughness
	MarinaSkyGuardianAbilities.execute_ego_dejavu(ego, enemy, bm)
	print("DEBUG: after execute_ego_dejavu, tgh: ", enemy.toughness, " initial: ", tgh_before_ego)
	
	var hit_marina := ToughnessSystem.apply_weakness_hit(marina, enemy, bm, 1.0)
	if hit_marina or enemy.toughness < initial_tgh:
		print("DEBUG: hit_marina failed, tgh: ", enemy.toughness, " initial: ", initial_tgh)
		return false
		
	var hit_ego := ToughnessSystem.apply_weakness_hit(ego, enemy, bm, 2.0)
	if hit_ego or enemy.toughness < initial_tgh:
		print("DEBUG: hit_ego failed, tgh: ", enemy.toughness, " initial: ", initial_tgh)
		return false
		
	# 2. Проверка зависания ульты во время хода Эго (Issue 2)
	ego.set_meta("ego_ready_for_reality", true)
	bm.current_unit = ego
	bm._waiting_for_player = true
	
	var signal_tracker := {"emitted": false}
	bm.ult_queue_finished.connect(func(): signal_tracker["emitted"] = true)
	
	# Каори применяет ультимейт во время ожидания хода Эго
	kaori.energy = kaori.max_energy
	bm.queue_ultimate(kaori)
	
	for i in range(25):
		if signal_tracker["emitted"]:
			break
		await get_tree().create_timer(0.05).timeout
	
	if not signal_tracker["emitted"]:
		return false
	if bm._waiting_for_player != true:
		return false
	if bm.current_unit != ego:
		return false
		
	# 3. Проверка шкалы и статусов (Issue 3)
	if def_kiki.charge_enabled != false:
		print("DEBUG: def_kiki.charge_enabled failed")
		return false
		
	# Проверка отображения в get_stats_text
	kiki.set_meta("light_conduit_stacks", 2)
	kaori.set_meta("light_conduit_stacks", 2)
	var stats_txt := BattleInfoProvider.get_stats_text(kiki, bm.allies)
	if not "Проводник света: 2 / 3" in stats_txt:
		print("DEBUG: stats_txt failed: ", stats_txt)
		return false
	if "Заряд (Charge)" in stats_txt:
		print("DEBUG: Заряд in stats_txt failed")
		return false
		
	# Проверка статусов усиления в get_statuses_text
	var statuses_txt := BattleInfoProvider.get_statuses_text(kiki, bm.allies)
	if not "• Проводник света (2/3)" in statuses_txt:
		print("DEBUG: statuses_txt failed: ", statuses_txt)
		return false
		
	# Проверка статуса Звёздного проводника Ленской
	bm.set_chosen_star_guide("lenskaya_sky_guardian")
	var ally_status_txt := BattleInfoProvider.get_statuses_text(kaori, bm.allies)
	if not "Звёздный проводник: Ленская" in ally_status_txt:
		print("DEBUG: ally_status_txt failed: ", ally_status_txt)
		return false

	# 4. Проверка раздельного учета урона духов памяти для графиков
	bm.record_damage(ego, 15000.0)
	bm.record_damage(marina, 5000.0)
	bm.record_damage(kiki, 8000.0)
	if bm.damage_tracker.get(marina.id, 0.0) < 20000.0:
		return false
	if bm.memosprite_damage_tracker.get(marina.id, 0.0) < 15000.0:
		return false
	if bm.memosprite_damage_tracker.get(kaori.id, 0.0) < 8000.0:
		return false
		
	return true

func test_21_memosprite_shield_and_kiki_card() -> bool:
	var bm := _setup_test_bm()
	add_child(bm)
	bm.phase = bm.Phase.RUNNING
	
	var kaori := KaoriSkyGuardianAbilities.create_unit(0)
	bm.allies = [kaori]
	
	var def_kiki := KaoriSkyGuardianAbilities.create_kiki_definition()
	var kiki := MemospriteSystem.summon(kaori, def_kiki, bm)
	
	# 1. Наложение щита на владельца синхронизируется с духом памяти
	bm.apply_shield(kaori, 1200.0, 3, "Тестовый Щит")
	if float(kiki.get_meta("shield_value", 0.0)) < 1200.0:
		print("DEBUG: kiki shield sync failed: ", kiki.get_meta("shield_value", 0.0))
		return false
	if int(kiki.get_meta("shield_turns", 0)) != 3:
		print("DEBUG: kiki shield turns failed")
		return false
		
	# 2. Поглощение урона щитом духа памяти
	var enemy := _create_dummy_enemy()
	bm.enemies = [enemy]
	var init_hp := kiki.stats.hp
	bm.deal_damage(kiki, 500.0, enemy, CombatConstants.Element.PHYSICAL)
	if absf(kiki.stats.hp - init_hp) > 0.01:
		print("DEBUG: kiki took HP damage despite having shield!")
		return false
	if absf(float(kiki.get_meta("shield_value", 0.0)) - 700.0) > 0.01:
		print("DEBUG: kiki shield value after absorb failed: ", kiki.get_meta("shield_value", 0.0))
		return false
		
	# 3. Наследование щита при повторном призыве (когда у владельца есть активный щит)
	kiki.stats.hp = 0.0
	kiki.set_state(Memosprite.State.DEFEATED)
	bm.apply_shield(kaori, 1500.0, 2, "Щит Каори")
	var new_kiki := MemospriteSystem.summon(kaori, def_kiki, bm)
	if absf(float(new_kiki.get_meta("shield_value", 0.0)) - 1500.0) > 0.01:
		print("DEBUG: newly summoned kiki shield inherit failed: ", new_kiki.get_meta("shield_value", 0.0))
		return false
		
	# 4. Проверка карточки Кики: наличие фона и фокус на Кики
	var battle_scene = load("res://scenes/battle/battle.tscn").instantiate()
	add_child(battle_scene)
	battle_scene.battle_manager = bm
	var panel: PanelContainer = battle_scene._create_unit_panel(kiki, true)
	var bg_tex = panel.get_node_or_null("CharacterSplashBG")
	if bg_tex == null:
		print("DEBUG: kiki CharacterSplashBG missing!")
		battle_scene.queue_free()
		return false
	if bg_tex.stretch_mode != TextureRect.STRETCH_SCALE:
		print("DEBUG: kiki bg_tex stretch_mode not STRETCH_SCALE")
		battle_scene.queue_free()
		return false
	if bg_tex.size.x <= 0:
		print("DEBUG: kiki bg_tex size <= 0")
		battle_scene.queue_free()
		return false
		
	panel.queue_free()
	battle_scene.queue_free()
	bm.queue_free()
	return true
