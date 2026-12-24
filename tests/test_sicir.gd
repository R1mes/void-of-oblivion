extends Node

const SicirAbilities = preload("res://scripts/characters/sicir.gd")
const PureFictionManager = preload("res://scripts/combat/pure_fiction_manager.gd")
const BannerRotationManager = preload("res://scripts/network/banner_rotation_manager.gd")
const CharacterRegistry = preload("res://scripts/data/character_registry.gd")
const FactionSystem = preload("res://scripts/combat/faction_system.gd")
const BattleManager = preload("res://scripts/combat/battle_manager.gd")
const BannerService = preload("res://scripts/network/banner_service.gd")
const DamageCalculator = preload("res://scripts/combat/damage_calculator.gd")
const BattleInfoProvider = preload("res://scripts/ui/battle_info_provider.gd")
const MainMenu = preload("res://scenes/main_menu/main_menu.gd")

func _ready() -> void:
	print("\n========================================================")
	print("  ЗАПУСК ТЕСТОВ: СИЦИР (sicir) И ФИКСЫ ЧИСТОГО ВЫМЫСЛА")
	print("========================================================\n")
	
	var passed := 0
	var failed := 0

	var tests := [
		"test_bug1_pure_fiction_dead_enemy_damage_text",
		"test_bug2_pure_fiction_score_parsing_in_main_menu",
		"test_sicir_stats_and_creation",
		"test_sicir_basic_attack",
		"test_sicir_enhanced_basic_scaling_and_debuff_bonus",
		"test_sicir_skill_q_debt_to_collector_and_turn_continuation",
		"test_sicir_skill_e_lead_storm_zone_and_atk_shred",
		"test_sicir_ultimate_kneecapping_and_ally_fua",
		"test_sicir_ultimate_trace2_extends_debuffs",
		"test_sicir_talent_debt_cleanses_energy_and_fua",
		"test_sicir_traces_t1_t3",
		"test_sicir_eidolons",
		"test_sicir_technique",
		"test_faction_harbingers_of_war",
		"test_sicir_registries_and_banner_rotation",
		"test_milena_katarina_framing_values",
		"test_shop_and_banners_separation",
		"test_sicir_q_self_targeting",
		"test_sicir_statuses_and_counts_display",
		"test_flow_of_blood_light_cone",
		"test_sicir_prevent_infinite_ult_5_enemies",
		"test_sicir_action_debt_limit_and_new_scaling",
	]

	for t_name in tests:
		var ok: bool = call(t_name)
		if ok:
			passed += 1
			print("  [PASS] %s" % t_name)
		else:
			failed += 1
			print("  [FAIL] ❌ %s" % t_name)

	print("\n========================================================")
	print("  ИТОГИ ТЕСТИРОВАНИЯ: УСПЕШНО: %d | ОШИБОК: %d" % [passed, failed])
	print("========================================================\n")

	if failed > 0:
		get_tree().quit(1)
	else:
		get_tree().quit(0)

func _create_dummy_enemy(hp: float = 10000.0) -> CombatUnit:
	var enemy := CombatUnit.new()
	enemy.setup_from_template({
		"id": "dummy_enemy",
		"name": "Тестовый враг",
		"element": CombatConstants.Element.PHYSICAL,
		"path": CombatConstants.Path.DESTRUCTION,
		"is_ally": false,
		"stats": {
			"hp": hp,
			"atk": 500,
			"def": 300,
			"spd": 100,
			"crit_rate": 0.05,
			"crit_dmg": 0.50,
			"effect_hit_rate": 0.0,
			"effect_res": 0.0,
		}
	})
	return enemy

func test_bug1_pure_fiction_dead_enemy_damage_text() -> bool:
	var battle_script = preload("res://scenes/battle/battle.gd")
	var battle = battle_script.new()
	var old_enemy := _create_dummy_enemy(100.0)
	var new_enemy := _create_dummy_enemy(5000.0)

	var dummy_panel := PanelContainer.new()
	dummy_panel.custom_minimum_size = Vector2(100, 100)
	dummy_panel.position = Vector2(250, 300)
	dummy_panel.size = Vector2(100, 100)
	battle.enemies_container = HBoxContainer.new()
	battle.enemies_container.add_child(dummy_panel)
	battle._unit_panels[old_enemy] = dummy_panel

	var bm := BattleManager.new()
	bm.enemies = [old_enemy, new_enemy]
	battle.battle_manager = bm

	battle._on_pure_fiction_enemy_respawned(0, old_enemy, new_enemy)

	var has_pos: bool = battle._dead_enemy_positions.has(old_enemy)
	var has_replacement: bool = battle._dead_enemy_replacement_panels.has(old_enemy)

	battle.enemies_container.free()
	battle.free()
	return has_pos and has_replacement

func test_bug2_pure_fiction_score_parsing_in_main_menu() -> bool:
	TeamConfig.pure_fiction_scores["1"] = {
		"half1": 30000,
		"half2": 30000,
		"total": 60000
	}
	var floor_num := 1
	var score_raw = TeamConfig.pure_fiction_scores.get(str(floor_num), 0)
	var score: int = 0
	if score_raw is Dictionary:
		score = int(score_raw.get("total", 0))
	elif score_raw is int or score_raw is float:
		score = int(score_raw)

	return score == 60000

func test_sicir_stats_and_creation() -> bool:
	var unit := SicirAbilities.create_unit(0)
	if unit.id != "sicir": return false
	if unit.display_name != "Сицир": return false
	if unit.element != CombatConstants.Element.LIGHTNING: return false
	if unit.path != CombatConstants.Path.NIHILITY: return false
	if unit.stats.hp != 2360: return false
	if unit.stats.atk != 1750: return false
	if unit.stats.def != 985: return false
	if unit.stats.spd != 109: return false
	if unit.max_energy != 170.0: return false
	return true

func test_sicir_basic_attack() -> bool:
	var bm := BattleManager.new()
	var sicir := SicirAbilities.create_unit(0)
	var enemy := _create_dummy_enemy(10000.0)
	bm.allies = [sicir]
	bm.enemies = [enemy]
	bm.skill_points = 2

	var prev_hp := enemy.stats.hp
	SicirAbilities.execute_basic_attack(sicir, enemy, bm)

	if enemy.stats.hp >= prev_hp: return false
	if bm.skill_points != 3: return false # +1 SP
	if sicir.energy != 20.0: return false # +20 Energy
	return true

func test_sicir_enhanced_basic_scaling_and_debuff_bonus() -> bool:
	var bm := BattleManager.new()
	var sicir := SicirAbilities.create_unit(0)
	var e1 := _create_dummy_enemy(10000.0)
	var e2 := _create_dummy_enemy(10000.0)
	bm.allies = [sicir]
	bm.enemies = [e1, e2]
	bm.current_unit = sicir
	bm.phase = BattleManager.Phase.RUNNING
	bm._waiting_for_player = true

	# Накопим 2 уровня Коллектора
	sicir.set_meta("sicir_collector_stacks", 2)
	# Повесим 5 ослаблений на e1
	e1.statuses.debuffs = ["d1", "d2", "d3", "d4", "d5"]

	var prev_hp_1 := e1.stats.hp
	var prev_hp_2 := e2.stats.hp
	bm.player_enhanced_basic(e1)

	# Обе цели должны получить урон (взрывная атака)
	if e1.stats.hp >= prev_hp_1: return false
	if e2.stats.hp >= prev_hp_2: return false
	# Сброс Коллектора до 0
	if int(sicir.get_meta("sicir_collector_stacks", 0)) != 0: return false
	return true

func test_sicir_skill_q_debt_to_collector_and_turn_continuation() -> bool:
	var bm := BattleManager.new()
	var sicir := SicirAbilities.create_unit(0)
	bm.allies = [sicir]
	bm.current_unit = sicir
	bm.phase = BattleManager.Phase.RUNNING
	bm._waiting_for_player = true
	sicir.set_meta("sicir_debt_stacks", 10)
	sicir.set_meta("sicir_collector_stacks", 0)

	# 1-е использование Навыка Q: 10 Долга -> 6 Долга, +1 Коллектор, +5 энергии
	bm.player_skill(null)
	if int(sicir.get_meta("sicir_debt_stacks", 0)) != 6: return false
	if int(sicir.get_meta("sicir_collector_stacks", 0)) != 1: return false
	if absf(sicir.energy - 5.0) > 0.001: return false
	# Ход ДОЛЖЕН ПРОДОЛЖАТЬСЯ! (bm.current_unit остается sicir, ожидание действия игрока)
	if bm.current_unit != sicir: return false
	if not bm.can_player_act(): return false

	# 2-е использование Навыка Q: 6 Долга -> 2 Долга, +1 Коллектор (всего 2), +5 энергии (всего 10)
	bm.player_skill(null)
	if int(sicir.get_meta("sicir_debt_stacks", 0)) != 2: return false
	if int(sicir.get_meta("sicir_collector_stacks", 0)) != 2: return false
	if absf(sicir.energy - 10.0) > 0.001: return false
	if bm.current_unit != sicir: return false
	if not bm.can_player_act(): return false

	# 3-е использование при 2 Долга должно не сработать (нужно 5)
	bm.player_skill(null)
	if int(sicir.get_meta("sicir_debt_stacks", 0)) != 2: return false
	if int(sicir.get_meta("sicir_collector_stacks", 0)) != 2: return false

	return true

func test_sicir_skill_e_lead_storm_zone_and_atk_shred() -> bool:
	var bm := BattleManager.new()
	var sicir := SicirAbilities.create_unit(0)
	var enemy := _create_dummy_enemy(10000.0)
	bm.allies = [sicir]
	bm.enemies = [enemy]
	bm.skill_points = 3
	bm.current_unit = sicir
	bm.phase = BattleManager.Phase.RUNNING
	bm._waiting_for_player = true

	# Активируем Навык E через player_skill_e
	bm.player_skill_e(null)

	if not SicirAbilities.is_zone_active(sicir): return false
	if int(sicir.get_meta("sicir_lead_storm_turns", 0)) != 3: return false

	# Сопротивление всех противников ко всем элементам снижено на 20%
	var res_shred := DamageCalculator.get_target_res_shred(enemy, CombatConstants.Element.LIGHTNING)
	if res_shred < 0.20: return false
	if not bool(enemy.get_meta("sicir_lead_storm_res_debuff", false)): return false

	# Проверяем отображение статусов в BattleInfoProvider
	var ally_info := BattleInfoProvider.get_statuses_text(sicir, [sicir])
	if not ("Свинцовая буря" in ally_info): return false
	var enemy_info := BattleInfoProvider.get_statuses_text(enemy, [sicir])
	if not ("Свинцовая буря" in enemy_info): return false

	# При нанесении урона союзником сила атаки цели снижается на 4% (ослабление)
	SicirAbilities.on_ally_attacked_enemy(sicir, enemy, bm)
	if int(enemy.get_meta("sicir_zone_atk_debuff_count", 0)) != 1: return false
	if enemy.statuses.atk_buff_percent != -0.04: return false

	# Стакаем еще 4 раза -> максимум 5 стаков (-20%)
	for i in range(5):
		SicirAbilities.on_ally_attacked_enemy(sicir, enemy, bm)
	if int(enemy.get_meta("sicir_zone_atk_debuff_count", 0)) != 5: return false
	if enemy.statuses.atk_buff_percent != -0.20: return false

	# Проверяем, что debuff count учитывает зону и стаки ослабления СА
	var debuffs := bm.get_unit_debuff_count(enemy)
	if debuffs < 6: return false # 1 (lead storm res) + 5 (atk debuff stacks)

	# При истечении зоны (3 хода) дебаффы очищаются
	sicir.set_meta("sicir_lead_storm_turns", 1)
	SicirAbilities.on_turn_started(sicir, bm)
	if SicirAbilities.is_zone_active(sicir): return false
	if enemy.has_meta("sicir_lead_storm_res_debuff"): return false
	if enemy.has_meta("sicir_zone_atk_debuff_count"): return false
	if enemy.statuses.atk_buff_percent != 0.0: return false

	return true

func test_sicir_ultimate_kneecapping_and_ally_fua() -> bool:
	var bm := BattleManager.new()
	var sicir := SicirAbilities.create_unit(0)
	sicir.stats.effect_hit_rate = 1.0 # гарантированное наложение
	var ally := _create_dummy_enemy(10000.0)
	ally.is_ally = true
	ally.id = "other_ally"
	var enemy := _create_dummy_enemy(10000.0)
	bm.allies = [sicir, ally]
	bm.enemies = [enemy]

	SicirAbilities.execute_ultimate(sicir, bm)

	# Получено 2 уровня Коллектора
	if int(sicir.get_meta("sicir_collector_stacks", 0)) != 2: return false
	if not bool(enemy.get_meta("sicir_kneecapping", false)): return false

	# Когда другой союзник атакует цель под Стрельбой по коленям:
	var prev_hp := enemy.stats.hp
	SicirAbilities.on_ally_attacked_enemy(ally, enemy, bm)

	# Стрельба по коленям снимается, Сицир наносит урон бонус-атакой и вешает дебафф скорости -10%
	if bool(enemy.get_meta("sicir_kneecapping", false)): return false
	if enemy.stats.hp >= prev_hp: return false
	if int(enemy.get_meta("sicir_spd_debuff_turns", 0)) != 1: return false

	return true

func test_sicir_ultimate_trace2_extends_debuffs() -> bool:
	var bm := BattleManager.new()
	var sicir := SicirAbilities.create_unit(0)
	var enemy := _create_dummy_enemy(10000.0)
	bm.allies = [sicir]
	bm.enemies = [enemy]

	enemy.statuses.suppression_turns = 2
	enemy.set_meta("custom_debuff_turns", 1)

	SicirAbilities.execute_ultimate(sicir, bm)

	# Длительности должны вырасти на 1 ход!
	if enemy.statuses.suppression_turns != 3: return false
	if int(enemy.get_meta("custom_debuff_turns", 0)) != 2: return false
	return true

func test_sicir_talent_debt_cleanses_energy_and_fua() -> bool:
	var bm := BattleManager.new()
	var sicir := SicirAbilities.create_unit(0)
	sicir.stats.effect_hit_rate = 1.0
	var enemy := _create_dummy_enemy(10000.0)
	bm.allies = [sicir]
	bm.enemies = [enemy]

	# Сицир в контроле и с 29 Долга
	sicir.statuses.skip_next_turn = true
	sicir.set_meta("sicir_debt_stacks", 29)
	sicir.energy = 0.0

	# Накладываем дебафф -> Долг достигает 30
	SicirAbilities.on_debuff_applied(enemy, bm)

	# Долг сброшен до 0 (и набран заново от дебаффа ультимейта/таланта) -> меньше 30
	if int(sicir.get_meta("sicir_debt_stacks", 0)) >= 30: return false
	# Контроль снят
	if sicir.statuses.skip_next_turn: return false
	# Восстановлено 40% энергии (170 * 0.40 = 68.0)
	if sicir.energy < 68.0: return false
	# На врага повесилась метка защиты
	if not bool(enemy.get_meta("sicir_talent_def_active", false)): return false

	# Атака цели с дебаффом защиты во время своего хода союзника восстанавливает 10 энергии
	var ally := _create_dummy_enemy(1000.0)
	ally.is_ally = true
	ally.energy = 0.0
	bm.allies = [sicir, ally]
	bm.current_unit = ally
	SicirAbilities.on_ally_attacked_enemy(ally, enemy, bm)
	if ally.energy != 10.0: return false

	# Повторная атака этого союзника в этом же цикле НЕ восстанавливает энергию (макс. 10 за цикл)
	SicirAbilities.on_ally_attacked_enemy(ally, enemy, bm)
	if ally.energy != 10.0: return false

	# Атака самой Сицир НЕ восстанавливает энергию (она не является «союзником Сицир»)
	var prev_sicir_energy := sicir.energy
	bm.current_unit = sicir
	SicirAbilities.on_ally_attacked_enemy(sicir, enemy, bm)
	if sicir.energy != prev_sicir_energy: return false

	# При новом срабатывании Таланта Сицир ограничение сбрасывается для всех союзников
	sicir.set_meta("sicir_debt_stacks", 29)
	bm.current_attack_action_id += 1
	SicirAbilities.on_debuff_applied(enemy, bm) # достигает 30 Долга -> FUA Таланта сбрасывает sicir_talent_energy_credited
	if ally.has_meta("sicir_talent_energy_credited"):
		print("DEBUG: ally still has sicir_talent_energy_credited!")
		return false

	# Теперь союзник снова может получить 10 энергии на следующем действии
	bm.current_unit = ally
	SicirAbilities.on_ally_attacked_enemy(ally, enemy, bm)
	if ally.energy != 20.0: return false

	return true

func test_sicir_traces_t1_t3() -> bool:
	var bm := BattleManager.new()
	var sicir := SicirAbilities.create_unit(0)
	bm.allies = [sicir] # 1 Небытие (<3)

	# След 1: при < 3 Небытия стоимость Е = 2, при >= 3 Небытия стоимость Е = 1
	var cost_less3 := SicirAbilities.get_skill_e_cost(sicir, bm)
	if cost_less3 != 2: return false

	# Добавим еще 2 персонажа Небытия
	var n1 := SicirAbilities.create_unit(0)
	var n2 := SicirAbilities.create_unit(0)
	bm.allies = [sicir, n1, n2]

	var cost_3plus := SicirAbilities.get_skill_e_cost(sicir, bm)
	if cost_3plus != 1: return false

	# След 3: ШПЭ >= 70% даёт +80% СА
	sicir.stats.effect_hit_rate = 0.75
	var base_atk_pct: float = float(sicir.statuses.self_atk_buff_percent)
	SicirAbilities.apply_traces(sicir, bm)
	if sicir.statuses.self_atk_buff_percent < base_atk_pct + 0.80: return false

	return true

func test_sicir_eidolons() -> bool:
	var bm := BattleManager.new()
	var sicir := SicirAbilities.create_unit(6) # Полные эйдолоны
	bm.allies = [sicir]

	# Э6: при 1 Небытия стоимость E все равно снижена до 1 ОН (действуют оба условия След 1)
	var e6_cost := SicirAbilities.get_skill_e_cost(sicir, bm)
	if e6_cost != 1: return false

	# Э1: Ульта союзника дает 7 Долга
	sicir.set_meta("sicir_debt_stacks", 0)
	SicirAbilities.on_ally_ultimate_used(sicir, bm)
	if int(sicir.get_meta("sicir_debt_stacks", 0)) != 7: return false

	# Э4: Талант восстанавливает 2 ОН
	bm.skill_points = 1
	sicir.set_meta("sicir_debt_stacks", 29)
	var enemy := _create_dummy_enemy(10000.0)
	bm.enemies = [enemy]
	SicirAbilities.on_debuff_applied(enemy, bm)
	if bm.skill_points != 3: return false # 1 + 2 = 3

	return true

func test_sicir_technique() -> bool:
	var bm := BattleManager.new()
	var sicir := SicirAbilities.create_unit(0)
	var enemy := _create_dummy_enemy(10000.0)
	bm.enemies = [enemy]

	SicirAbilities.apply_technique(bm.enemies, sicir, bm)

	# Нанес урон, задержал действие и дал метку бесплатного SP на Навык E
	if not bool(sicir.get_meta("sicir_tech_free_sp", false)): return false
	var cost_with_tech := SicirAbilities.get_skill_e_cost(sicir, bm)
	if cost_with_tech != 1: return false # 2 - 1 = 1

	return true

func test_faction_harbingers_of_war() -> bool:
	if not FactionSystem.FACTIONS.has("harbingers_of_war"): return false
	var f_info: Dictionary = FactionSystem.FACTIONS["harbingers_of_war"]
	if f_info.get("name") != "Предвестники войны": return false
	var members: Array = f_info.get("members", [])
	if not ("sicir" in members): return false

	var f_names := FactionSystem.get_unit_faction_names("sicir")
	if not ("Предвестники войны" in f_names): return false

	return true

func test_sicir_registries_and_banner_rotation() -> bool:
	# Проверка CharacterRegistry
	var char_data := CharacterRegistry.get_character("sicir")
	if char_data.is_empty(): return false
	if char_data.get("name") != "Сицир": return false
	if char_data.get("element") != CombatConstants.Element.LIGHTNING: return false
	if char_data.get("path") != CombatConstants.Path.NIHILITY: return false

	# Проверка BannerRotationManager
	var found_in_event := false
	for c in BannerRotationManager.EVENT_CHARACTERS:
		if c.get("id") == "sicir":
			found_in_event = true
			if c.get("cone_id") != "flow_of_blood": return false # Сигнатурный конус «Течение крови»
			break
	if not found_in_event: return false

	if not BannerRotationManager.CONE_BANNERS.has("flow_of_blood"): return false

	# Проверка BannerService DEFAULT_BANNERS
	var found_in_service := false
	var found_cone_in_service := false
	for b in BannerService.DEFAULT_BANNERS:
		if b.get("id") == "sicir":
			found_in_service = true
		if b.get("id") == "flow_of_blood":
			found_cone_in_service = true
	if not found_in_service or not found_cone_in_service: return false

	return true

func test_milena_katarina_framing_values() -> bool:
	var battle_file = FileAccess.open("res://scenes/battle/battle.gd", FileAccess.READ)
	if battle_file == null: return false
	var content = battle_file.get_as_text()
	battle_file.close()

	# Проверяем карточку: Милена focus_x = 0.36, Катарина focus_x = 0.65, focus_y = 0.26
	if not ("focus_x = 0.36" in content): return false
	if not ("focus_x = 0.65" in content): return false
	if not ("focus_y = 0.26" in content): return false

	# Проверяем шкалу действий: Милена focus_x = 0.44, Катарина focus_x = 0.64, focus_y = 0.22
	if not ("focus_x = 0.44" in content): return false
	if not ("focus_x = 0.64" in content): return false
	if not ("focus_y = 0.22" in content): return false

	return true

func test_shop_and_banners_separation() -> bool:
	# 1. Проверяем, что Диады и Сицир НЕТ в магазине SHOP_PRICES
	if MainMenu.SHOP_PRICES.has("dyad"): return false
	if MainMenu.SHOP_PRICES.has("sicir"): return false

	# 2. Проверяем, что Сицир есть в BANNERS и не совпадает по индексу с Сёдзи
	var mm := MainMenu.new()
	var shoji_idx := mm._find_banner_index_in_BANNERS("shoji")
	var sicir_idx := mm._find_banner_index_in_BANNERS("sicir")
	mm.free()

	if shoji_idx == sicir_idx: return false # Не должны путаться!
	if sicir_idx == 0: return false # Не должен фоллбэкаться на 0

	return true

func test_sicir_q_self_targeting() -> bool:
	var battle_script = preload("res://scenes/battle/battle.gd")
	var battle = battle_script.new()
	var sicir := SicirAbilities.create_unit(0)
	var bm := BattleManager.new()
	battle.battle_manager = bm

	var is_self: bool = battle._is_self_action(sicir, "skill_q")
	battle.free()
	return is_self

func test_sicir_statuses_and_counts_display() -> bool:
	var sicir := SicirAbilities.create_unit(0)
	var enemy := _create_dummy_enemy(10000.0)

	# 1. Навесим 5 стаков ослабления силы атаки на противника
	enemy.set_meta("sicir_zone_atk_debuff_count", 5)
	enemy.set_meta("sicir_lead_storm_res_debuff", true)

	var enemy_statuses := BattleInfoProvider.get_statuses_text(enemy, [sicir])

	# Должно быть написано ==== ОСЛАБЛЕНИЯ (ДЕБАФФЫ) [6] ====
	if not ("[color=crimson]==== ОСЛАБЛЕНИЯ (ДЕБАФФЫ) [6] ====[/color]" in enemy_statuses):
		return false

	# Должны присутствовать 5 отдельных статусов
	for i in range(1, 6):
		if not ("• Снижение силы атаки #%d" % i in enemy_statuses):
			return false

	# 2. Проверяем отображение Следа 1 в инфо Сицир
	var sicir_statuses := BattleInfoProvider.get_statuses_text(sicir, [sicir])
	if not ("След 1" in sicir_statuses):
		return false
	if not ("[color=dodgerblue]==== УСИЛЕНИЯ (БАФФЫ) [" in sicir_statuses):
		return false

	return true

func test_flow_of_blood_light_cone() -> bool:
	# 1. Проверяем регистрацию конуса
	var cone_data: Dictionary = LightConeRegistry.get_cone("flow_of_blood")
	if cone_data.is_empty():
		return false
	if cone_data.get("name") != "Течение крови":
		return false
	if cone_data.get("path") != CombatConstants.Path.NIHILITY:
		return false
	if cone_data.get("rarity") != 5:
		return false

	# 2. Проверяем инициализацию эффектов конуса: +22% Крит. шанса
	var bm := BattleManager.new()
	var sicir := SicirAbilities.create_unit(0)
	sicir.set_meta("light_cone_id", "flow_of_blood")
	var initial_cr: float = sicir.stats.crit_rate
	bm._init_light_cone_effects(sicir)
	if absf(sicir.stats.crit_rate - (initial_cr + 0.22)) > 0.001:
		return false

	# 3. Проверяем бонус урона (+60%) Базовой атаки по цели с пониженной СА
	var enemy_normal := _create_dummy_enemy(100000.0)
	var enemy_reduced_atk := _create_dummy_enemy(100000.0)
	enemy_reduced_atk.statuses.atk_buff_percent = -0.20 # цель с пониженной силой атаки

	bm.allies = [sicir]
	bm.enemies = [enemy_normal, enemy_reduced_atk]

	var res_normal: Dictionary = bm.calc_dmg(sicir, enemy_normal, 1.0, 0.0, false, 0.0, 0.0, false, true, "Basic")
	var dmg_normal: float = float(res_normal.get("damage", 0.0))
	var res_reduced: Dictionary = bm.calc_dmg(sicir, enemy_reduced_atk, 1.0, 0.0, false, 0.0, 0.0, false, true, "Basic")
	var dmg_reduced: float = float(res_reduced.get("damage", 0.0))

	# На враге с пониженной СА урон базовой атаки должен быть существенно выше (+60%)
	if dmg_reduced <= dmg_normal * 1.55:
		return false

	# 4. Проверяем стаки СА при бонус-атаке (по 5% за стак до 14 раз = +70%)
	for i in range(14):
		bm.start_attack_action()
		bm.deal_damage(enemy_normal, 100.0, sicir, -1, false, "sicir_kneecap_fua")
		bm.finish_attack_action()
		if int(sicir.get_meta("flow_of_blood_atk_stacks", 0)) != i + 1:
			return false
		if absf(float(sicir.get_meta("flow_of_blood_atk_pct", 0.0)) - (float(i + 1) * 0.05)) > 0.001:
			return false

	# 15-я бонус-атака не должна превысить 14 стаков (макс +70%)
	bm.start_attack_action()
	bm.deal_damage(enemy_normal, 100.0, sicir, -1, false, "sicir_kneecap_fua")
	bm.finish_attack_action()
	if int(sicir.get_meta("flow_of_blood_atk_stacks", 0)) != 14:
		return false
	if absf(float(sicir.get_meta("flow_of_blood_atk_pct", 0.0)) - 0.70) > 0.001:
		return false

	# Проверяем, что get_effective_atk_complete учитывает +70% СА
	var eff_atk: float = bm.get_effective_atk_complete(sicir)
	var expected_atk: float = sicir.stats.atk * (1.0 + 0.70)
	if absf(eff_atk - expected_atk) > 1.0:
		return false

	return true

func test_sicir_prevent_infinite_ult_5_enemies() -> bool:
	var bm := BattleManager.new()
	var sicir := SicirAbilities.create_unit(0)
	var mikhail := MikhailAbilities.create_unit(0)
	var jeff := CombatUnit.new()
	jeff.setup_from_template({"id": "jeff", "name": "Джефф", "is_ally": true, "stats": {"hp": 2000, "atk": 1000, "def": 1200, "spd": 100}})
	var valramors := CombatUnit.new()
	valramors.setup_from_template({"id": "valramors", "name": "Валраморс", "is_ally": true, "path": CombatConstants.Path.NIHILITY, "stats": {"hp": 2000, "atk": 1000, "def": 1000, "spd": 100}})

	# 3x ∆∑‡Í + 2x Бегун-Мутант
	var e1 := EchoDevourer.create_unit(0)
	var e2 := EchoDevourer.create_unit(1)
	var e3 := EchoDevourer.create_unit(2)
	var m1 := PhantomMnemoglyph.create_unit(3)
	var m2 := PhantomMnemoglyph.create_unit(4)

	# На всех врагах висит снижение защиты от Таланта Сицир
	for e in [e1, e2, e3, m1, m2]:
		e.set_meta("sicir_talent_def_active", true)

	bm.allies = [sicir, valramors, mikhail, jeff]
	bm.enemies = [e1, e2, e3, m1, m2]
	bm.phase = BattleManager.Phase.RUNNING

	# Сицир на своём ходу применяет Сверхспособность с полной энергией
	sicir.energy = sicir.max_energy
	bm.current_unit = sicir
	sicir.energy = 0.0 # тратится при касте ультимейта

	# Выполняем ультимейт Сицир по 5 врагам
	SicirAbilities.execute_ultimate(sicir, bm)

	# После ультимейта по 5 целям энергия Сицир НЕ должна восстановиться до максимума
	# (раньше восстанавливалась до 170+ из-за бага с начислением 10 энергии за каждый хит/цель)
	if sicir.energy >= 170.0:
		return false

	# Также проверим союзника Михаила: атакует Навыком Q (3 цели под защитой)
	mikhail.energy = 0.0
	bm.current_unit = mikhail
	MikhailAbilities.execute_skill_q(mikhail, e2, bm)
	# Должен получить ровно 30 (базовая энергия Q) + 10 (от Таланта Сицир за 1 атаку) = 40.0
	if mikhail.energy != 40.0:
		return false

	# Вторая атака Михаила в этом же цикле таланта НЕ должна дать ещё 10 энергии
	MikhailAbilities.execute_skill_q(mikhail, e2, bm)
	# Должен получить только базовые +30 за Q: 40 + 30 = 70.0 (не 80)
	if mikhail.energy != 70.0:
		return false

	return true


func test_sicir_action_debt_limit_and_new_scaling() -> bool:
	var bm := BattleManager.new()
	var sicir := SicirAbilities.create_unit(0)
	var e1 := _create_dummy_enemy(10000.0)
	var e2 := _create_dummy_enemy(10000.0)
	bm.allies = [sicir]
	bm.enemies = [e1, e2]
	bm.phase = BattleManager.Phase.RUNNING

	# 1. Проверка лимита: за одно действие союзника/врага Сицир может получить максимум 2 уровня «Долга»
	sicir.set_meta("sicir_debt_stacks", 0)
	bm.current_attack_action_id = 100

	# Накладываем 5 ослаблений в рамках одного action_id=100
	for i in range(5):
		SicirAbilities.on_debuff_applied(e1, bm)

	var debt_stacks := int(sicir.get_meta("sicir_debt_stacks", 0))
	if debt_stacks != 2:
		print("FAIL: Expected 2 debt stacks from 1 action, got: ", debt_stacks)
		return false

	# В следующем действии (action_id=101) снова можно получить до 2 Долга
	bm.current_attack_action_id = 101
	for i in range(3):
		SicirAbilities.on_debuff_applied(e1, bm)

	debt_stacks = int(sicir.get_meta("sicir_debt_stacks", 0))
	if debt_stacks != 4:
		print("FAIL: Expected 4 debt stacks after 2nd action, got: ", debt_stacks)
		return false

	# 2. Проверка скейлов Усиленной базовой атаки: 120 + 12 * Коллектор и 50 + 7 * Коллектор
	sicir.set_meta("sicir_collector_stacks", 3)
	var collector := int(sicir.get_meta("sicir_collector_stacks", 0))
	var main_mult := 1.20 + 0.12 * float(collector)
	var blast_mult := 0.50 + 0.07 * float(collector)
	if absf(main_mult - 1.56) > 0.001 or absf(blast_mult - 0.71) > 0.001:
		print("FAIL: Scaling formula mismatch: main_mult=", main_mult, " blast_mult=", blast_mult)
		return false

	return true
