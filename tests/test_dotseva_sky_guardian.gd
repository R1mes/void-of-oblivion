extends Node

const DotsevaSkyGuardianAbilities = preload("res://scripts/characters/dotseva_sky_guardian.gd")
const PusenkovSkyGuardianAbilities = preload("res://scripts/characters/pusenkov_sky_guardian.gd")
const MarinaSkyGuardianAbilities = preload("res://scripts/characters/marina_sky_guardian.gd")
const FactionSystem = preload("res://scripts/combat/faction_system.gd")
const BattleManager = preload("res://scripts/combat/battle_manager.gd")
const DamageCalculator = preload("res://scripts/combat/damage_calculator.gd")
const CharacterRegistry = preload("res://scripts/data/character_registry.gd")
const MainMenu = preload("res://scenes/main_menu/main_menu.gd")

func _ready() -> void:
	print("\n========================================================")
	print("  ЗАПУСК ТЕСТОВ: ДОЦЕВА • ХРАНИТЕЛЬ НЕБЕС (4★)")
	print("========================================================\n")

	var passed := 0
	var failed := 0

	var tests := [
		"test_stats_and_creation",
		"test_talent_err_scaling_and_energy_restore",
		"test_basic_attack_and_e2",
		"test_skill_q_advance_dmg_buff_and_trace2",
		"test_skill_e_empyrean_blessing_and_trace1_and_e1",
		"test_ultimate_and_e4_e6",
		"test_trace3_and_technique",
		"test_registries_and_shop"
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

func test_stats_and_creation() -> bool:
	var unit := DotsevaSkyGuardianAbilities.create_unit(0)
	if unit.id != "dotseva_sky_guardian": return false
	if unit.element != CombatConstants.Element.FIRE: return false
	if unit.path != CombatConstants.Path.HARMONY: return false
	if unit.stats.max_hp != 2200: return false
	if unit.stats.atk != 1550: return false
	if unit.stats.def != 900: return false
	if unit.stats.spd != 104: return false
	if unit.max_energy != 140.0: return false
	if not DotsevaSkyGuardianAbilities.is_sky_guardian(unit): return false
	if not ("dotseva_sky_guardian" in FactionSystem.FACTIONS["sky_guardians"].members): return false
	return true

func test_talent_err_scaling_and_energy_restore() -> bool:
	var unit := DotsevaSkyGuardianAbilities.create_unit(0)
	# Базовая скорость 104 -> 0% бонуса ВЭ
	if absf(DotsevaSkyGuardianAbilities.get_talent_err_bonus(unit) - 0.0) > 0.001: return false
	
	# Скорость 144 -> 40 выше базы -> 4 шага по 10 -> +8% ВЭ
	unit.stats.spd = 144
	unit._base_spd = 144
	if absf(DotsevaSkyGuardianAbilities.get_talent_err_bonus(unit) - 0.08) > 0.001: return false

	# Скорость 184 -> 80 выше базы -> 8 шагов по 10 -> +16% ВЭ (максимум)
	unit.stats.spd = 184
	unit._base_spd = 184
	if absf(DotsevaSkyGuardianAbilities.get_talent_err_bonus(unit) - 0.16) > 0.001: return false

	# Скорость 220 -> ограничение капом 16%
	unit.stats.spd = 220
	unit._base_spd = 220
	if absf(DotsevaSkyGuardianAbilities.get_talent_err_bonus(unit) - 0.16) > 0.001: return false

	# Проверка заливки 20 энергии союзнику с наименьшей энергией
	var bm := BattleManager.new()
	var dotseva := DotsevaSkyGuardianAbilities.create_unit(0)
	var ally1 := DotsevaSkyGuardianAbilities.create_unit(0)
	ally1.id = "ally1"
	ally1.energy = 80.0
	var ally2 := DotsevaSkyGuardianAbilities.create_unit(0)
	ally2.id = "ally2"
	ally2.energy = 30.0 # Наименьшая энергия
	bm.allies = [dotseva, ally1, ally2]
	bm.phase = BattleManager.Phase.RUNNING

	DotsevaSkyGuardianAbilities.execute_ultimate(dotseva, ally1, bm)
	if absf(ally2.energy - 50.0) > 0.001:
		print("FAIL: Expected ally2 energy 50.0, got: ", ally2.energy)
		return false

	return true

func test_basic_attack_and_e2() -> bool:
	var bm := BattleManager.new()
	var dotseva := DotsevaSkyGuardianAbilities.create_unit(0)
	var enemy := _create_dummy_enemy(10000.0)
	bm.allies = [dotseva]
	bm.enemies = [enemy]
	bm.phase = BattleManager.Phase.RUNNING
	bm.skill_points = 3

	var prev_hp := enemy.stats.hp
	DotsevaSkyGuardianAbilities.execute_basic_attack(dotseva, enemy, bm)

	if enemy.stats.hp >= prev_hp: return false
	if bm.skill_points != 4: return false
	if dotseva.energy < 20.0: return false

	# E2: бонус урона равен (Скорость * 0.25)%
	var dotseva_e2 := DotsevaSkyGuardianAbilities.create_unit(2)
	dotseva_e2.stats.spd = 120
	dotseva_e2.stats.atk = 1550
	var enemy2 := _create_dummy_enemy(10000.0)
	bm.allies = [dotseva_e2]
	bm.enemies = [enemy2]
	DotsevaSkyGuardianAbilities.execute_basic_attack(dotseva_e2, enemy2, bm)
	var dmg_e2: float = 10000.0 - enemy2.stats.hp

	# Урон с E2 должен быть выше базового урона
	var dmg_base: float = 10000.0 - enemy.stats.hp
	if dmg_e2 <= dmg_base: return false

	return true

func test_skill_q_advance_dmg_buff_and_trace2() -> bool:
	var bm := BattleManager.new()
	var dotseva := DotsevaSkyGuardianAbilities.create_unit(0)
	var pusenkov := PusenkovSkyGuardianAbilities.create_unit(0)
	var def := PusenkovSkyGuardianAbilities.create_rauni_definition()
	var rauni := MemospriteSystem.summon(pusenkov, def, bm)
	var non_sg := _create_dummy_enemy(1000.0)
	non_sg.is_ally = true
	non_sg.id = "non_sg_hero"

	bm.allies = [dotseva, pusenkov, rauni, non_sg]
	bm.phase = BattleManager.Phase.RUNNING
	bm.skill_points = 3

	# 1. Попытка использовать Навык Q на не-Хранителя небес -> отказ
	DotsevaSkyGuardianAbilities.execute_skill_q(dotseva, non_sg, bm)
	if bm.skill_points != 3: return false

	# 2. Использование Навыка Q на Пусенкова (Хранитель небес)
	pusenkov.action_value = 100.0
	rauni.action_value = 100.0
	DotsevaSkyGuardianAbilities.execute_skill_q(dotseva, pusenkov, bm)

	# Потрачено 1 ОН
	if bm.skill_points != 2: return false
	# Продвижение действия Пусенкова на 50%
	if pusenkov.action_value >= 100.0: return false
	# Бафф урона +50%
	if pusenkov.stats.damage_bonus < 0.50: return false
	if int(pusenkov.get_meta("dotseva_q_dmg_buff_turns", 0)) != 1: return false
	# След 2: Дух Памяти Рауни также продвинут на 50%
	if rauni.action_value >= 100.0: return false

	return true

func test_skill_e_empyrean_blessing_and_trace1_and_e1() -> bool:
	var bm := BattleManager.new()
	var dotseva := DotsevaSkyGuardianAbilities.create_unit(1) # E1
	var pusenkov := PusenkovSkyGuardianAbilities.create_unit(0)
	var non_sg := _create_dummy_enemy(1000.0)
	non_sg.is_ally = true
	non_sg.id = "non_sg"
	bm.allies = [dotseva, pusenkov, non_sg]
	bm.phase = BattleManager.Phase.RUNNING
	bm.skill_points = 3

	# 1. Навык E: тратит 2 SP, входит в состояние на 3 хода
	DotsevaSkyGuardianAbilities.execute_skill_e(dotseva, bm)
	if bm.skill_points != 1: return false
	if int(dotseva.get_meta("dotseva_empyrean_blessing_turns", 0)) != 3: return false

	# 2. Проверка баффа СА для Хранителя небес: +30% СА Доцевой (1550 * 0.3 = 465) + 100 = 565 ед.
	var pusenkov_eff_atk := bm.get_effective_atk_complete(pusenkov)
	if pusenkov_eff_atk < pusenkov.stats.atk + 560.0:
		print("FAIL: Expected pusenkov buffed atk >= ", pusenkov.stats.atk + 560.0, " got: ", pusenkov_eff_atk)
		return false

	# Не-Хранитель небес не получает этот бафф
	var non_sg_eff_atk := bm.get_effective_atk_complete(non_sg)
	if non_sg_eff_atk > non_sg.stats.atk + 10.0: return false

	# 3. След 1: при действии союзника действие Доцевой продвигается на 5%
	dotseva.action_value = 100.0
	DotsevaSkyGuardianAbilities.on_ally_action_executed(pusenkov, bm)
	if dotseva.action_value >= 100.0: return false

	# 4. E1: входящий урон уменьшается на 15%
	var red := DamageCalculator.get_dmg_reduction_multiplier(dotseva)
	if absf(red - 0.85) > 0.001: return false

	# 5. Уменьшение длительности в начале хода Доцевой
	DotsevaSkyGuardianAbilities.on_turn_started(dotseva, bm)
	if int(dotseva.get_meta("dotseva_empyrean_blessing_turns", 0)) != 2: return false

	return true

func test_ultimate_and_e4_e6() -> bool:
	var bm := BattleManager.new()
	var dotseva := DotsevaSkyGuardianAbilities.create_unit(6) # E6
	var pusenkov := PusenkovSkyGuardianAbilities.create_unit(0)
	var def := PusenkovSkyGuardianAbilities.create_rauni_definition()
	var rauni := MemospriteSystem.summon(pusenkov, def, bm)
	bm.allies = [dotseva, pusenkov, rauni]
	bm.phase = BattleManager.Phase.RUNNING
	bm.skill_points = 2

	var prev_spd: float = float(pusenkov.stats.get_effective_spd())
	DotsevaSkyGuardianAbilities.execute_ultimate(dotseva, pusenkov, bm)

	# Статус «Вознесись, павшая звезда» на 2 хода
	if int(pusenkov.get_meta("dotseva_fallen_star_turns", 0)) != 2: return false
	# Скорость +12%
	if pusenkov.stats.get_effective_spd() <= prev_spd: return false
	# Восстановлено 1 ОН за Хранителя небес
	if bm.skill_points != 3: return false
	# E4: Сопротивление эффектам +30%
	if pusenkov.stats.effect_res < 0.30: return false
	# Бафф СА: 40% СА Доцевой (1550*0.4 = 620) + 180 = 800 ед.
	var eff_atk := bm.get_effective_atk_complete(pusenkov)
	if eff_atk < pusenkov.stats.atk + 790.0: return false

	# E6: Рауни (дух памяти) также получил статус
	if int(rauni.get_meta("dotseva_fallen_star_turns", 0)) != 2: return false
	if rauni.stats.effect_res < 0.30: return false

	# Снятие статуса снимает баффы и с духа памяти
	DotsevaSkyGuardianAbilities.remove_fallen_star(pusenkov, bm)
	if pusenkov.has_meta("dotseva_fallen_star_turns"): return false
	if rauni.has_meta("dotseva_fallen_star_turns"): return false

	return true

func test_trace3_and_technique() -> bool:
	var bm := BattleManager.new()
	var dotseva := DotsevaSkyGuardianAbilities.create_unit(0)
	var marina := MarinaSkyGuardianAbilities.create_unit(0)
	var pusenkov := PusenkovSkyGuardianAbilities.create_unit(0)
	bm.allies = [dotseva, marina, pusenkov]
	bm.phase = BattleManager.Phase.RUNNING

	# След 3: 2 других Хранителя небес -> +10% скорости
	var base_spd: float = float(dotseva.stats.get_effective_spd())
	DotsevaSkyGuardianAbilities.apply_traces(dotseva, bm)
	var new_spd: float = float(dotseva.stats.get_effective_spd())
	if new_spd <= base_spd: return false

	# Техника: +15% урона Хранителям небес на 2 хода
	DotsevaSkyGuardianAbilities.apply_technique(dotseva, bm)
	if marina.stats.damage_bonus < 0.15: return false
	if pusenkov.stats.damage_bonus < 0.15: return false

	return true

func test_registries_and_shop() -> bool:
	var char_data := CharacterRegistry.get_character("dotseva_sky_guardian")
	if char_data.is_empty(): return false
	if char_data["name"] != "Доцева • Хранитель небес": return false
	if char_data["rarity"] != 4: return false
	if char_data["element"] != CombatConstants.Element.FIRE: return false
	if char_data["path"] != CombatConstants.Path.HARMONY: return false

	if not MainMenu.SHOP_PRICES.has("dotseva_sky_guardian"): return false
	if MainMenu.SHOP_PRICES["dotseva_sky_guardian"] != 480: return false

	return true
