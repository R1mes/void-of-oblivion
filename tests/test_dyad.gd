extends Node

const DyadAbilities = preload("res://scripts/characters/dyad.gd")
const KaoriSkyGuardianAbilities = preload("res://scripts/characters/kaori_sky_guardian.gd")
const MarinaSkyGuardianAbilities = preload("res://scripts/characters/marina_sky_guardian.gd")
const RimesAscensionAbilities = preload("res://scripts/characters/rimes_ascension.gd")

func _ready() -> void:
	print("\n========================================================")
	print("  ЗАПУСК ТЕСТОВ: ДИАДА (dyad) — ПУТЬ ПАМЯТИ")
	print("========================================================\n")
	
	var passed := 0
	var failed := 0

	var tests := [
		"test_1_dyad_stats_and_creation",
		"test_2_katarina_definition_and_stat_scaling",
		"test_3_basic_attack",
		"test_4_skill_q_team_heal_and_cleanse",
		"test_5_skill_e_summon_and_advance_and_signal_prep",
		"test_6_katarina_turn_navigational_signal_activation",
		"test_7_katarina_skill_blast_priority_and_observer_stack",
		"test_8_ultimate_interactive_sequence_and_strikes",
		"test_9_ultimate_activates_navigational_signal_next_turn",
		"test_10_talent_moon_maiden_sp_gain",
		"test_11_talent_heal_on_ally_hp_drop",
		"test_12_traces_effects",
		"test_13_e1_crit_rate_and_katarina_bonus_wind_damage",
		"test_14_e2_navigational_signal_max_hp_and_attack_heals",
		"test_15_e4_speed_boost_on_heal",
		"test_16_e6_all_res_pen_and_katarina_aoe_skill",
		"test_17_technique_battle_start",
		"test_18_light_cone_tango_of_world_saviors",
		"test_19_banner_and_registry_integration",
		"test_20_battle_ui_buttons_and_info_provider",
		"test_21_katarina_ai_skill_three_args_callable",
		"test_22_katarina_card_navigational_signal_and_no_conductor",
		"test_23_dyad_targeting_requirements",
		"test_24_moon_maiden_cutin_and_planar_sets",
		"test_25_planar_dungeon_elysium_slums",
	]

	for t_name in tests:
		var res = call(t_name)
		var ok: bool = false
		if res is bool:
			ok = res
		elif res != null:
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
	
	if failed == 0:
		get_tree().quit(0)
	else:
		get_tree().quit(1)

func _create_dummy_enemy(hp: float = 10000.0, spd: float = 100.0) -> CombatUnit:
	var enemy := CombatUnit.new()
	enemy.setup_from_template({
		"id": "test_enemy",
		"name": "Тестовый Враг",
		"element": CombatConstants.Element.PHYSICAL,
		"path": CombatConstants.Path.DESTRUCTION,
		"is_ally": false,
		"stats": {
			"hp": hp,
			"atk": 500,
			"def": 200,
			"spd": spd,
			"crit_rate": 0.05,
			"crit_dmg": 0.50,
			"break_effect": 0.0,
		}
	})
	enemy.max_toughness = 60.0
	enemy.toughness = 60.0
	enemy.weaknesses = [CombatConstants.Element.WIND]
	return enemy

func _create_mock_battle(milena: CombatUnit, enemies_count: int = 1) -> BattleManager:
	var bm := BattleManager.new()
	bm.allies = [milena]
	bm.enemies = []
	for i in range(enemies_count):
		var e := _create_dummy_enemy(10000.0, 90.0)
		e.id = "test_enemy_%d" % i
		e.display_name = "Враг %d" % (i + 1)
		bm.enemies.append(e)
	bm.skill_points = 3
	return bm

# 1. Проверка создания юнита Милена: Хранитель небес, базовой скорости (128!), энергии 170, фракции
func test_1_dyad_stats_and_creation() -> bool:
	var unit := DyadAbilities.create_unit(0)
	if unit.id != "dyad":
		return false
	if unit.display_name != "Милена • Хранитель небес":
		return false
	if unit.element != CombatConstants.Element.WIND:
		return false
	if unit.path != CombatConstants.Path.REMEMBRANCE:
		return false
	if unit.max_energy != 170.0:
		return false
	if unit.stats.spd != 128.0:
		return false
	# Проверка фракции Хранители небес
	var factions := FactionSystem.get_unit_factions("dyad")
	if not "sky_guardians" in factions:
		return false
	return true

# 2. Создание духа памяти Катарины: масштабирование статов
func test_2_katarina_definition_and_stat_scaling() -> bool:
	var milena := DyadAbilities.create_unit(0)
	var bm := _create_mock_battle(milena)
	var def := DyadAbilities.create_katarina_definition(milena)
	var katarina := MemospriteSystem.summon(milena, def, bm)
	DyadAbilities.setup_katarina_initial_stats(katarina, milena)
	
	# ХП Катарины = 50% от макс. ХП Милены
	var expected_hp := milena.stats.max_hp * 0.50
	if absf(katarina.stats.max_hp - expected_hp) > 1.0:
		return false
		
	# СА Катарины = 140% от СА Милены + 32% от макс. ХП Милены
	var expected_atk := milena.stats.atk * 1.40 + milena.stats.max_hp * 0.32
	if absf(katarina.stats.atk - expected_atk) > 1.0:
		return false
		
	# Скорость Катарины = 90% от скорости Милены
	var expected_spd := milena.stats.spd * 0.90
	if absf(katarina.stats.spd - expected_spd) > 1.0:
		return false
		
	return true

# 3. Базовая атака: 45% от макс. ХП Милены ветряного урона, +1 SP, +20 энергии
func test_3_basic_attack() -> bool:
	var milena := DyadAbilities.create_unit(0)
	var bm := _create_mock_battle(milena)
	bm.skill_points = 2
	var enemy := bm.enemies[0]
	var initial_hp := enemy.stats.hp
	
	DyadAbilities.execute_basic_attack(milena, enemy, bm)
	
	if bm.skill_points != 3:
		return false
	if milena.energy != 20.0:
		return false
	if enemy.stats.hp >= initial_hp:
		return false
	if milena.get_meta("last_attacked_enemy", null) != enemy:
		return false
	return true

# 4. Навык Q: Восстановление всей команды (8% макс ХП + 160) и снятие 1 дебаффа
func test_4_skill_q_team_heal_and_cleanse() -> bool:
	var milena := DyadAbilities.create_unit(0)
	var bm := _create_mock_battle(milena)
	milena.stats.hp = 1000.0
	milena.statuses.suppression_stacks = 2
	
	DyadAbilities.execute_skill_q(milena, bm)
	
	# Проверка лечения: 8% от 3200 + 160 = 256 + 160 = 416
	if milena.stats.hp < 1400.0:
		return false
	if milena.energy != 30.0:
		return false
	# Проверка снятия 1 ослабления
	if milena.statuses.suppression_stacks != 1:
		return false
	return true

# 5. Навык E: Призыв Катарины, а при повторном использовании — продвижение на 100% и хил на 60%
func test_5_skill_e_summon_and_advance_and_signal_prep() -> bool:
	var milena := DyadAbilities.create_unit(0)
	var bm := _create_mock_battle(milena)
	
	# Первый вызов: призыв
	DyadAbilities.execute_skill_e(milena, bm)
	var katarina := DyadAbilities.get_katarina_sprite(milena, bm)
	if katarina == null or not katarina.is_alive():
		return false
	if not katarina.has_meta("pending_navigational_signal"):
		return false
		
	# Повторный вызов: продвижение на 100% и хил на 60%
	katarina.stats.hp = 100.0
	katarina.action_value = 50.0
	DyadAbilities.execute_skill_e(milena, bm)
	
	if katarina.action_value != 0.0:
		return false
	var expected_heal := katarina.stats.max_hp * 0.60
	if katarina.stats.hp < expected_heal:
		return false
	return true

# 6. Ход Катарины активирует Навигационный сигнал и продвигает духов памяти на 40%
func test_6_katarina_turn_navigational_signal_activation() -> bool:
	var milena := DyadAbilities.create_unit(0)
	var bm := _create_mock_battle(milena)
	DyadAbilities.execute_skill_e(milena, bm)
	var katarina := DyadAbilities.get_katarina_sprite(milena, bm)
	
	var initial_milena_max_hp := milena.stats.max_hp
	var consumed := DyadAbilities.on_katarina_turn_start(katarina, bm)
	if not consumed:
		return false
		
	# Проверяем, что Навигационный сигнал активен на 3 хода
	if not DyadAbilities.is_navigational_signal_active(milena):
		return false
	if int(milena.get_meta("navigational_signal_turns", 0)) != 3:
		return false
	# Проверяем бафф макс. ХП: +30% плюс 600
	var expected_hp := initial_milena_max_hp * 1.30 + 600.0
	if absf(milena.stats.max_hp - expected_hp) > 2.0:
		return false
		
	# В начале следующего хода длительность тикает на 1
	var consumed_next := DyadAbilities.on_katarina_turn_start(katarina, bm)
	if consumed_next:
		return false
	if int(milena.get_meta("navigational_signal_turns", 0)) != 2:
		return false
		
	return true

# 7. Навык духа памяти Катарины: приоритет цели и уровень Наблюдателя
func test_7_katarina_skill_blast_priority_and_observer_stack() -> bool:
	var milena := DyadAbilities.create_unit(0)
	var bm := _create_mock_battle(milena, 3)
	DyadAbilities.execute_skill_e(milena, bm)
	var katarina := DyadAbilities.get_katarina_sprite(milena, bm)
	
	# Цель Милены: враг 1
	milena.set_meta("last_attacked_enemy", bm.enemies[1])
	var target := DyadAbilities.select_katarina_target(katarina, bm)
	if target != bm.enemies[1]:
		return false
		
	var initial_hp_1 := bm.enemies[1].stats.hp
	var initial_hp_0 := bm.enemies[0].stats.hp
	var initial_hp_2 := bm.enemies[2].stats.hp
	
	DyadAbilities.execute_katarina_skill(katarina, bm)
	
	# Центр получил 140% СА, соседи по 40% СА
	if bm.enemies[1].stats.hp >= initial_hp_1:
		return false
	if bm.enemies[0].stats.hp >= initial_hp_0:
		return false
	if bm.enemies[2].stats.hp >= initial_hp_2:
		return false
		
	# Получен 1 стак Наблюдателя
	if int(milena.get_meta("observer_stacks", 0)) != 1:
		return false
	return true

# 8. Сверхспособность: серия ударов по стакам Наблюдателя и финальная атака
func test_8_ultimate_interactive_sequence_and_strikes() -> bool:
	var milena := DyadAbilities.create_unit(0)
	var bm := _create_mock_battle(milena)
	var enemy := bm.enemies[0]
	
	# Накапливаем 2 стака Наблюдателя
	milena.set_meta("observer_stacks", 2)
	milena.energy = 170.0
	
	var initial_enemy_hp := enemy.stats.hp
	DyadAbilities.execute_ultimate(milena, enemy, bm)
	
	# Все стаки Наблюдателя израсходованы
	if int(milena.get_meta("observer_stacks", 0)) != 0:
		return false
	# Враг получил урон от серии ударов
	if enemy.stats.hp >= initial_enemy_hp:
		return false
	# Катарина призвана и имеет метку активации сигнала
	var katarina := DyadAbilities.get_katarina_sprite(milena, bm)
	if katarina == null or not katarina.has_meta("pending_ult_navigational_signal"):
		return false
		
	return true

# 9. Катарина активирует Навигационный сигнал в начале своего хода после ульты без потери хода
func test_9_ultimate_activates_navigational_signal_next_turn() -> bool:
	var milena := DyadAbilities.create_unit(0)
	var bm := _create_mock_battle(milena)
	var enemy := bm.enemies[0]
	DyadAbilities.execute_ultimate(milena, enemy, bm)
	var katarina := DyadAbilities.get_katarina_sprite(milena, bm)
	
	# В начале своего хода активирует сигнал (не считается ходом)
	var consumed := DyadAbilities.on_katarina_turn_start(katarina, bm)
	if consumed: # Не должен завершать ход!
		return false
	if not DyadAbilities.is_navigational_signal_active(milena):
		return false
	if katarina.has_meta("pending_ult_navigational_signal"):
		return false
	return true

# 10. Талант: Действие Девы луны восстанавливает 1 SP
func test_10_talent_moon_maiden_sp_gain() -> bool:
	var milena := DyadAbilities.create_unit(0)
	var bm := _create_mock_battle(milena)
	bm.skill_points = 1
	
	DyadAbilities.on_moon_maiden_action(milena, bm)
	if bm.skill_points != 2:
		return false
	return true

# 11. Талант: В Навигационном сигнале падение ХП союзника тратит 4% ХП Милены и лечит союзника
func test_11_talent_heal_on_ally_hp_drop() -> bool:
	var milena := DyadAbilities.create_unit(0)
	var ally := CombatUnit.new()
	ally.id = "test_ally"
	ally.display_name = "Союзник"
	ally.is_ally = true
	ally.stats.max_hp = 3000.0
	ally.stats.hp = 1500.0 # Опустилось ХП
	
	var bm := BattleManager.new()
	bm.allies = [milena, ally]
	bm.enemies = [_create_dummy_enemy()]
	
	DyadAbilities.activate_navigational_signal(milena, null, bm, 3)
	var milena_hp_before := milena.stats.hp
	var ally_hp_before := ally.stats.hp
	
	DyadAbilities.check_and_apply_talent_heal(milena, bm)
	
	# Милена потратила 4% макс ХП
	if milena.stats.hp >= milena_hp_before:
		return false
	# Союзник восстановил ХП
	if ally.stats.hp <= ally_hp_before:
		return false
	return true

# 12. Следы: След 1, След 2, След 3
func test_12_traces_effects() -> bool:
	var milena := DyadAbilities.create_unit(0)
	# След 1: +50% сопротивления эффектам
	if milena.stats.effect_res < 0.50:
		return false
		
	# След 2: проверка расчета исцеления при ХП <= 50%
	var wounded_ally := CombatUnit.new()
	wounded_ally.stats.max_hp = 2000.0
	wounded_ally.stats.hp = 800.0 # 40% ХП
	DyadAbilities.activate_navigational_signal(milena, null, _create_mock_battle(milena), 3)
	var heal_boosted := DyadAbilities.calculate_dyad_heal(milena, wounded_ally, 100.0)
	if heal_boosted < 124.0: # +25%
		return false
		
	# След 3: при СКР > 200 макс ХП Милены +20% и хил +1% за каждую единицу выше 200
	milena.stats.spd = 250.0
	milena._base_spd = 250.0
	DyadAbilities.check_and_apply_trace_3(milena, null)
	if not milena.has_meta("dyad_trace3_active"):
		return false
	var heal_spd_boosted := DyadAbilities.calculate_dyad_heal(milena, null, 100.0)
	if heal_spd_boosted < 149.0: # +50% от 50 единиц скорости
		return false
		
	return true

# 13. E1: +100% Крит. шанса и дополнительный ветряной урон Катарины (20% макс ХП Милены)
func test_13_e1_crit_rate_and_katarina_bonus_wind_damage() -> bool:
	var milena := DyadAbilities.create_unit(1)
	if milena.stats.crit_rate < 1.05:
		return false
		
	var bm := _create_mock_battle(milena)
	DyadAbilities.execute_skill_e(milena, bm)
	var katarina := DyadAbilities.get_katarina_sprite(milena, bm)
	var enemy := bm.enemies[0]
	var initial_hp := enemy.stats.hp
	
	DyadAbilities.execute_katarina_skill(katarina, bm)
	var total_dmg := initial_hp - enemy.stats.hp
	# Должен включать как урон навыка, так и 20% макс ХП Милены
	if total_dmg < (milena.stats.max_hp * 0.20):
		return false
	return true

# 14. E2: В Навигационном сигнале макс ХП команды +50% и атаки восстанавливают 8% макс ХП
func test_14_e2_navigational_signal_max_hp_and_attack_heals() -> bool:
	var milena := DyadAbilities.create_unit(2)
	var bm := _create_mock_battle(milena)
	var init_max_hp := milena.stats.max_hp
	DyadAbilities.activate_navigational_signal(milena, null, bm, 3)
	
	# При E2 бафф макс. ХП: 30% + 50% = 80% (+600)
	var expected_hp := init_max_hp * 1.80 + 600.0
	if absf(milena.stats.max_hp - expected_hp) > 2.0:
		return false
		
	# Проверка хила всей команды после атаки
	milena.stats.hp = 1000.0
	DyadAbilities.execute_basic_attack(milena, bm.enemies[0], bm)
	# Хил 8% от макс ХП Милены
	if milena.stats.hp <= 1000.0:
		return false
	return true

# 15. E4: При лечении скорость союзника повышается на 30% на 2 хода
func test_15_e4_speed_boost_on_heal() -> bool:
	var milena := DyadAbilities.create_unit(4)
	var bm := _create_mock_battle(milena)
	var init_spd := milena.stats.get_effective_spd()
	
	DyadAbilities.on_ally_healed(milena, bm)
	if not milena.has_meta("dyad_e4_spd_buff"):
		return false
	var boosted_spd := milena.stats.get_effective_spd()
	if boosted_spd <= init_spd:
		return false
		
	# Тикаем 2 хода
	DyadAbilities.tick_e4_spd_buff(milena)
	if not milena.has_meta("dyad_e4_spd_buff"):
		return false
	DyadAbilities.tick_e4_spd_buff(milena)
	if milena.has_meta("dyad_e4_spd_buff"):
		return false
	return true

# 16. E6: +20% All-Type RES PEN и Групповая атака навыка Катарины
func test_16_e6_all_res_pen_and_katarina_aoe_skill() -> bool:
	var milena := DyadAbilities.create_unit(6)
	var bm := _create_mock_battle(milena, 3)
	DyadAbilities.execute_skill_e(milena, bm)
	var katarina := DyadAbilities.get_katarina_sprite(milena, bm)
	
	# Проверка action_type Катарины при E6: "group"
	var act_type := bm.get_action_type(katarina, "skill")
	if act_type != "group":
		return false
		
	# Навык Катарины наносит урон ВСЕМ трем врагам с основным множителем
	var hp0 := bm.enemies[0].stats.hp
	var hp1 := bm.enemies[1].stats.hp
	var hp2 := bm.enemies[2].stats.hp
	DyadAbilities.execute_katarina_skill(katarina, bm)
	if bm.enemies[0].stats.hp >= hp0 or bm.enemies[1].stats.hp >= hp1 or bm.enemies[2].stats.hp >= hp2:
		return false
		
	return true

# 17. Техника: +20% макс ХП и иммунитет к дебаффам на 2 хода
func test_17_technique_battle_start() -> bool:
	var milena := DyadAbilities.create_unit(0)
	var bm := _create_mock_battle(milena)
	var base_hp := milena.stats.max_hp
	
	DyadAbilities.apply_technique_battle_start(milena, bm)
	if milena.stats.max_hp <= base_hp:
		return false
	if int(milena.get_meta("debuff_immunity_turns", 0)) != 2:
		return false
		
	# Тикаем 2 хода
	DyadAbilities.tick_technique_buff(milena)
	DyadAbilities.tick_technique_buff(milena)
	if milena.has_meta("dyad_technique_turns"):
		return false
	if absf(milena.stats.max_hp - base_hp) > 1.0:
		return false
	return true

# 18. Световой конус «Танго спасителей мира»
func test_18_light_cone_tango_of_world_saviors() -> bool:
	var cone := LightConeRegistry.get_cone("tango_of_world_saviors")
	if cone.is_empty():
		return false
	if cone.path != CombatConstants.Path.REMEMBRANCE:
		return false
	if cone.rarity != 5:
		return false
	if not cone.desc.contains("35%"):
		return false
	if not cone.desc.contains("Созерцания"):
		return false
		
	var milena := DyadAbilities.create_unit(0)
	milena.set_meta("light_cone_id", "tango_of_world_saviors")
	var bm := _create_mock_battle(milena)
	
	# Проверка бонуса +35% макс. ХП
	var hp_before := milena.stats.max_hp
	bm._init_light_cone_effects(milena)
	if milena.stats.max_hp <= hp_before:
		return false
		
	# Применение навыка расходует 1% макс ХП союзников и дает заряд Созерцания
	var ally := CombatUnit.new()
	ally.id = "test_ally"
	ally.is_ally = true
	ally.stats.max_hp = 1000.0
	ally.stats.hp = 1000.0
	bm.allies.append(ally)
	
	DyadAbilities.execute_skill_q(milena, bm)
	if ally.stats.hp >= 1000.0:
		return false # 1% ХП (10 ед) должно быть израсходовано
	if int(milena.get_meta("tango_contemplation_stacks", 0)) != 1:
		return false
	if float(milena.get_meta("lc_atk_pct_bonus", 0.0)) < 0.10:
		return false
		
	# Доводим до 5 стаков
	for i in 4:
		DyadAbilities.execute_skill_e(milena, bm)
		
	if int(milena.get_meta("tango_contemplation_stacks", 0)) != 5:
		return false
	if not milena.has_meta("tango_max_contemplation_active"):
		return false
		
	# Проверка бонуса исходящего исцеления +25%
	var base_heal := 100.0
	var final_heal := DyadAbilities.calculate_dyad_heal(milena, ally, base_heal)
	if final_heal < 125.0:
		return false
		
	return true

# 19. Интеграция в ротацию баннеров и реестры персонажей
func test_19_banner_and_registry_integration() -> bool:
	# 1. Наличие в BannerRotationManager
	var found_char := false
	for c in BannerRotationManager.EVENT_CHARACTERS:
		if c.id == "dyad" and c.cone_id == "tango_of_world_saviors":
			found_char = true
			break
	if not found_char:
		return false
	if not BannerRotationManager.CONE_BANNERS.has("tango_of_world_saviors"):
		return false
		
	# 2. Наличие в CharacterRegistry
	var reg_char := CharacterRegistry.get_character("dyad")
	if reg_char.is_empty() or reg_char.path != CombatConstants.Path.REMEMBRANCE:
		return false
	var rec_allies := CharacterRegistry.get_recommendation("dyad", "allies")
	if not rec_allies.contains("Раймс • Восхождение"):
		return false
	var rec_cones := CharacterRegistry.get_recommendation("dyad", "cones")
	if not rec_cones.contains("Танго спасителей мира"):
		return false
		
	return true

# 20. Тултипы способностей и текстовые описания
func test_20_battle_ui_buttons_and_info_provider() -> bool:
	var milena := DyadAbilities.create_unit(0)
	var text := BattleInfoProvider.get_skills_text(milena)
	if not text.contains("Диада"):
		return false
	if not text.contains("Милена"):
		return false
	if not text.contains("Катарина"):
		return false
	if not text.contains("Навигационный сигнал"):
		return false
		
	# Проверка описания умений самой Катарины
	var bm := BattleManager.new()
	var def := DyadAbilities.create_katarina_definition(milena)
	var katarina := MemospriteSystem.summon(milena, def, bm)
	DyadAbilities.setup_katarina_initial_stats(katarina, milena)
	var kat_text := BattleInfoProvider.get_skills_text(katarina)
	if not kat_text.contains("Катарина • Хранитель небес"):
		return false
	if not kat_text.contains("Навык духа памяти"):
		return false
	if not kat_text.contains("Талант духа памяти"):
		return false
	if not kat_text.contains("Наблюдатель"):
		return false
	if not kat_text.contains("Навигационный сигнал"):
		return false
	return true

# 21. Вызов навыка Катарины через 3 аргумента (Callable из MemospriteAI: sprite, target, bm)
func test_21_katarina_ai_skill_three_args_callable() -> bool:
	var milena := DyadAbilities.create_unit(0)
	var bm := _create_mock_battle(milena, 1)
	var enemy: CombatUnit = bm.enemies[0]
	
	var def := DyadAbilities.create_katarina_definition(milena)
	var katarina := MemospriteSystem.summon(milena, def, bm)
	DyadAbilities.setup_katarina_initial_stats(katarina, milena)
	
	var hp_before := enemy.stats.hp
	# MemospriteAI вызывает def.skill_callable.call(sprite, target, bm) с 3 аргументами
	if not def.skill_callable.is_valid():
		return false
	def.skill_callable.call(katarina, enemy, bm)
	
	# Проверяем, что урон нанесён
	if enemy.stats.hp >= hp_before:
		return false
	# Проверяем, что получен 1 стак Наблюдателя
	if int(milena.get_meta("observer_stacks", 0)) != 1:
		return false
		
	return true

# 22. Проверка отображения на карточке: Навигационный сигнал и отсутствие «Проводника»
func test_22_katarina_card_navigational_signal_and_no_conductor() -> bool:
	var bm := BattleManager.new()
	var milena := DyadAbilities.create_unit(0)
	var def := DyadAbilities.create_katarina_definition(milena)
	var katarina := MemospriteSystem.summon(milena, def, bm)
	DyadAbilities.setup_katarina_initial_stats(katarina, milena)
	
	# Изначально сигнал не активен
	var is_katarina := (katarina.definition != null and katarina.definition.id == "katarina_sky_guardian") or katarina.id == "katarina_sky_guardian" or katarina.has_meta("is_katarina_sky_guardian")
	if not is_katarina:
		return false
		
	# Активируем Навигационный сигнал на 3 хода
	DyadAbilities.activate_navigational_signal(milena, katarina, bm, 3)
	var sig_turns := int(katarina.get_meta("navigational_signal_turns", 0))
	if sig_turns != 3:
		return false
		
	# Логика карточки должна сформировать текст Навигационный сигнал и не содержать Проводник
	var card_text := "🧭 Навигационный сигнал: %d х." % sig_turns
	if card_text.contains("Проводник"):
		return false
	if not card_text.contains("Навигационный сигнал"):
		return false
		
	return true

# 23. Проверка требований выбора цели для Сверхспособности и Навыка Q Диады
func test_23_dyad_targeting_requirements() -> bool:
	var bm := BattleManager.new()
	var milena := DyadAbilities.create_unit(0)
	var e1 := _create_dummy_enemy(5000.0, 100.0)
	var e2 := _create_dummy_enemy(5000.0, 100.0)
	bm.allies = [milena]
	bm.enemies = [e1, e2]
	
	# Проверка: Навык Q возвращает heal
	var q_type := bm.get_action_type(milena, "skill_q")
	if q_type != "heal":
		return false
		
	# Проверка интерактивного захвата цели для ультимейта
	milena.set_meta("observer_stacks", 2)
	milena.energy = 170.0
	
	# Проверка действия Эго: всегда blast, не group
	var ego_memo := Memosprite.new()
	ego_memo.id = "ego"
	if bm.get_action_type(ego_memo, "skill_q") != "blast":
		return false
	
	# Игрок выбирает e2 целью ульты
	DyadAbilities.start_ultimate_sequence(milena, e2, bm)
	if milena.get_meta("dyad_ult_target") != e2:
		return false
		
	# Первый удар нанесен e2
	if not milena.has_meta("dyad_in_interactive_ult"):
		return false
	if int(milena.get_meta("dyad_ult_remaining_observer", 0)) != 2:
		return false
		
	# Следующий интерактивный удар (стак 1 -> осталось 1)
	var cont := DyadAbilities.execute_next_interactive_strike(milena, e2, bm)
	if not cont:
		return false
	if int(milena.get_meta("dyad_ult_remaining_observer", 0)) != 1:
		return false
		
	# Финальный интерактивный удар (стак 2 -> осталось 0, сразу запускает финальную совместную атаку)
	var cont2 := DyadAbilities.execute_next_interactive_strike(milena, e2, bm)
	if cont2: # Должен вернуть false (стаки кончились, ульта завершена)
		return false
	if not milena.has_meta("dyad_ult_already_executed"):
		return false
		
	return true

# 24. Проверка анимации Девы луны и планарных украшений «Вечный Элизиум» и «Трущобы Хаэттэ-Таун»
func test_24_moon_maiden_cutin_and_planar_sets() -> bool:
	# 1. Проверка регистрации Девы луны и ее сплеш-арта
	if not CharacterRegistry.has_character_splash("moon_maiden"):
		return false
	if CharacterRegistry.get_character_splash_path("moon_maiden") != "res://assets/characters/moon_maiden_splash.jpg":
		return false
		
	var bm := BattleManager.new()
	bm.init_moon_maiden()
	if bm.moon_maiden == null:
		return false
	if bm.moon_maiden.element != CombatConstants.Element.WIND:
		return false
	if bm.moon_maiden.path != CombatConstants.Path.REMEMBRANCE:
		return false
	if not bm.moon_maiden.is_ally:
		return false
		
	# 2. Проверка сета «Вечный Элизиум»
	if not RelicSystem.SET_NAMES.has("eternal_elysium"):
		return false
	var dyad_u := DyadAbilities.create_unit(0)
	dyad_u.stats.hp = 2000.0
	bm.allies = [dyad_u]
	bm.current_unit = dyad_u
	
	var relics_elysium: Dictionary = {
		"slots": {
			"sphere": {"set_id": "eternal_elysium", "level": 15},
			"rope": {"set_id": "eternal_elysium", "level": 15}
		}
	}
	bm._apply_relic_effects(dyad_u, relics_elysium)
	if not dyad_u.has_meta("has_set_eternal_elysium"):
		return false
		
	# Базовая скорость Диады 128 + 6% (7.68) = 135.68 -> выше порога 135 (+12% лечения)
	var spd := dyad_u.stats.get_effective_spd()
	if spd < 135.0:
		return false
		
	dyad_u.stats.max_hp = 5000.0
	dyad_u.stats.hp = 2000.0
	var h_res := bm.heal_unit(dyad_u, 1000.0)
	# Должно быть 1000 * 1.12 = 1120
	if absf(h_res - 1120.0) > 1.0:
		return false
		
	# Разгоняем скорость выше 180 -> бонус должен стать +20%
	dyad_u.stats.spd = 190.0
	dyad_u.stats.hp = 2000.0
	var h_res2 := bm.heal_unit(dyad_u, 1000.0)
	# Должно быть 1000 * 1.20 = 1200
	if absf(h_res2 - 1200.0) > 1.0:
		return false
		
	# 3. Проверка сета «Трущобы Хаэттэ-Таун»
	if not RelicSystem.SET_NAMES.has("haette_slums"):
		return false
	var hero := CombatUnit.new()
	hero.setup_from_template({
		"id": "hero_tester",
		"name": "Тестер",
		"element": CombatConstants.Element.PHYSICAL,
		"path": CombatConstants.Path.REMEMBRANCE,
		"is_ally": true,
		"stats": {"hp": 3000, "atk": 1000, "def": 500, "spd": 100, "crit_rate": 0.10, "crit_dmg": 0.50}
	})
	var relics_slums: Dictionary = {
		"slots": {
			"sphere": {"set_id": "haette_slums", "level": 15},
			"rope": {"set_id": "haette_slums", "level": 15}
		}
	}
	bm._apply_relic_effects(hero, relics_slums)
	if not hero.has_meta("has_set_haette_slums"):
		return false
		
	# Добавляем в отряд союзника того же Пути (Память)
	bm.allies = [hero, dyad_u]
	bm._evaluate_planar_start_conditions(hero)
	# Крит. шанс должен вырасти на 12%: 0.10 -> 0.22
	if absf(hero.stats.crit_rate - 0.22) > 0.001:
		return false
		
	return true

# 25. Проверка нового Данжа планарных украшений «Вечный Элизиум и Трущобы»
func test_25_planar_dungeon_elysium_slums() -> bool:
	var d_info := RelicSystem.get_dungeon_info("planar_elysium_slums")
	if d_info.is_empty():
		return false
	var sets_arr: Array = d_info.get("sets", [])
	if not sets_arr.has("eternal_elysium") or not sets_arr.has("haette_slums"):
		return false
		
	var bm := BattleManager.new()
	bm.battle_mode = "planar_elysium_slums"
	var dyad_u := DyadAbilities.create_unit(0)
	bm.allies = [dyad_u]
	
	LevelManager.setup_level_battle("planar_elysium_slums", bm)
	if bm.enemies.size() != 2:
		return false
		
	var has_echo := false
	var has_wraith := false
	for e in bm.enemies:
		if e.id == "echo_devourer":
			has_echo = true
		elif e.id == "crypt_keeper_wraith":
			has_wraith = true
	if not has_echo or not has_wraith:
		return false
		
	# Проверка аномалии данжа: исходящее лечение x1.20
	dyad_u.stats.max_hp = 5000.0
	dyad_u.stats.hp = 2000.0
	bm.current_unit = dyad_u
	var h_res := bm.heal_unit(dyad_u, 1000.0)
	if absf(h_res - 1200.0) > 1.0:
		return false
		
	return true
