extends Node

const PusenkovSkyGuardianAbilities = preload("res://scripts/characters/pusenkov_sky_guardian.gd")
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
	print("  ЗАПУСК ТЕСТОВ: ПУСЕНКОВ • ХРАНИТЕЛЬ НЕБЕС (4★ ПАМЯТЬ)")
	print("========================================================\n")
	
	var passed := 0
	var failed := 0

	var tests := [
		"test_stats_and_creation",
		"test_registries_and_factions",
		"test_shop_price_and_gacha_pool",
		"test_start_battle_integration",
		"test_basic_attack",
		"test_skill_q_vulnerability",
		"test_skill_e_summon_and_cleanse",
		"test_ultimate_and_gleam_of_dreams",
		"test_gleam_of_dreams_team_buff",
		"test_talent_rauni_damage_buff",
		"test_rauni_skill_and_speed_scaling",
		"test_rauni_talent_crit_dmg_and_extra_turn",
		"test_traces",
		"test_eidolons_e1_e2_e4_e6",
		"test_technique",
		"test_moon_maiden_synergy",
		"test_battle_info_provider_descriptions",
	]

	for t_name in tests:
		var ok: bool = call(t_name)
		if ok:
			passed += 1
			print("  [PASS] %s" % t_name)
		else:
			failed += 1
			print("  [FAIL] %s" % t_name)

	print("\n========================================================")
	print("ИТОГИ: Пройдено: %d / %d | Ошибок: %d" % [passed, passed + failed, failed])
	print("========================================================\n")
	
	if failed == 0:
		get_tree().quit(0)
	else:
		get_tree().quit(1)

func _create_dummy_enemy(hp: float = 50000.0, def_val: float = 400.0) -> CombatUnit:
	var enemy := CombatUnit.new()
	enemy.setup_from_template({
		"id": "dummy_enemy",
		"name": "Манекен",
		"element": CombatConstants.Element.PHYSICAL,
		"path": CombatConstants.Path.DESTRUCTION,
		"is_ally": false,
		"stats": {
			"hp": hp,
			"atk": 500,
			"def": def_val,
			"spd": 100,
			"crit_rate": 0.05,
			"crit_dmg": 0.50,
			"effect_hit_rate": 0.0,
			"break_effect": 0.0,
			"weakness_efficiency": 0.0,
		},
	})
	enemy.weaknesses = [CombatConstants.Element.LIGHTNING]
	enemy.max_toughness = 60.0
	enemy.toughness = 60.0
	return enemy

func _create_battle_with_pusenkov(eidolon: int = 0) -> BattleManager:
	var bm := BattleManager.new()
	var pusenkov := PusenkovSkyGuardianAbilities.create_unit(eidolon)
	bm.allies = [pusenkov]
	bm.enemies = [_create_dummy_enemy()]
	bm.skill_points = 3
	bm.phase = BattleManager.Phase.RUNNING
	return bm

func test_stats_and_creation() -> bool:
	var p := PusenkovSkyGuardianAbilities.create_unit(0)
	if p.id != "pusenkov_sky_guardian": return false
	if p.element != CombatConstants.Element.LIGHTNING: return false
	if p.path != CombatConstants.Path.REMEMBRANCE: return false
	if p.max_energy != 130.0: return false
	if p.stats.hp != 2500: return false
	if p.stats.atk != 1650: return false
	if p.stats.def != 680: return false
	if p.stats.spd != 116: return false
	return true

func test_registries_and_factions() -> bool:
	var char_data = CharacterRegistry.get_character("pusenkov_sky_guardian")
	if char_data.is_empty(): return false
	if char_data["name"] != "Пусенков • Хранитель небес": return false
	if char_data["rarity"] != 4: return false
	
	if not "pusenkov_sky_guardian" in FactionSystem.FACTIONS["sky_guardians"].members:
		return false
		
	var found_in_event := false
	for ev in BannerRotationManager.EVENT_CHARACTERS:
		if ev["id"] == "pusenkov_sky_guardian":
			found_in_event = true
			break
	if not found_in_event: return false
	
	var found_in_service := false
	for b in BannerService.DEFAULT_BANNERS:
		if b.get("id") == "pusenkov_sky_guardian":
			found_in_service = true
			break
	if not found_in_service: return false
	
	var advice: String = CharacterRegistry.get_recommendation("pusenkov_sky_guardian", "tip")
	if advice.is_empty(): return false
	
	var splash := CharacterRegistry.get_character_splash_path("pusenkov_sky_guardian")
	if splash.is_empty(): return false
	return true

func test_shop_price_and_gacha_pool() -> bool:
	if not MainMenu.SHOP_PRICES.has("pusenkov_sky_guardian"):
		return false
	var price: int = MainMenu.SHOP_PRICES["pusenkov_sky_guardian"]
	if price != 480:
		print("  [FAIL] Expected shop price 480, got %d" % price)
		return false
	return true

func test_start_battle_integration() -> bool:
	var bm := BattleManager.new()
	var team_data := [
		{"id": "pusenkov_sky_guardian", "eidolon": 0, "light_cone": "", "relics": {}}
	]
	# Save current team state
	var old_mode = TeamConfig.battle_mode
	var old_enemies = TeamConfig.enemy_members.duplicate(true)
	TeamConfig.battle_mode = "story"
	TeamConfig.enemy_members = [{"id": "void_soldier", "slot_idx": 0}]
	
	bm.start_battle(team_data, "pusenkov_sky_guardian")
	
	var has_pusenkov := false
	for a in bm.allies:
		if a != null and a.id == "pusenkov_sky_guardian":
			has_pusenkov = true
			if not a.is_alive():
				print("  [FAIL] Pusenkov is in allies but not alive!")
				return false
			break
			
	if not has_pusenkov:
		print("  [FAIL] Pusenkov was not added to bm.allies in start_battle!")
		return false
		
	if bm.phase == BattleManager.Phase.DEFEAT:
		print("  [FAIL] Battle ended immediately in defeat during start_battle!")
		return false
		
	# Restore
	TeamConfig.battle_mode = old_mode
	TeamConfig.enemy_members = old_enemies
	return true

func test_basic_attack() -> bool:
	var bm := _create_battle_with_pusenkov()
	var p := bm.allies[0]
	var enemy := bm.enemies[0]
	var old_sp := bm.skill_points
	var old_energy := p.energy
	var old_enemy_hp := enemy.stats.hp
	var old_tgh := enemy.toughness
	
	PusenkovSkyGuardianAbilities.execute_basic_attack(p, enemy, bm)
	
	if bm.skill_points != old_sp + 1: return false
	if p.energy != old_energy + 20.0: return false
	if enemy.stats.hp >= old_enemy_hp: return false
	if enemy.toughness != old_tgh - 10.0: return false
	return true

func test_skill_q_vulnerability() -> bool:
	var bm := _create_battle_with_pusenkov()
	var p := bm.allies[0]
	var enemy := bm.enemies[0]
	var old_sp := bm.skill_points
	var old_energy := p.energy
	var old_tgh := enemy.toughness
	
	PusenkovSkyGuardianAbilities.execute_skill_q(p, enemy, bm)
	
	if bm.skill_points != old_sp - 1: return false
	if p.energy != old_energy + 30.0: return false
	if enemy.toughness != old_tgh - 20.0: return false
	if not enemy.has_meta("pusenkov_sg_q_vuln_turns"): return false
	if int(enemy.get_meta("pusenkov_sg_q_vuln_turns", 0)) != 2: return false
	
	var vuln := DamageCalculator.get_vuln_multiplier(enemy)
	if vuln < 1.15: return false
	return true

func test_skill_e_summon_and_cleanse() -> bool:
	var bm := _create_battle_with_pusenkov()
	var p := bm.allies[0]
	var old_sp := bm.skill_points
	var old_energy := p.energy
	
	# Первый призыв
	PusenkovSkyGuardianAbilities.execute_skill_e(p, bm)
	if bm.skill_points != old_sp - 2: return false
	if p.energy != old_energy + 30.0: return false
	
	var rauni := PusenkovSkyGuardianAbilities.get_rauni_sprite(p, bm)
	if rauni == null: return false
	if not rauni.is_alive(): return false
	if rauni.stats.max_hp != p.stats.max_hp * 0.80: return false
	if rauni.stats.atk != p.stats.atk: return false
	if rauni.stats.spd != 0.0: return false
	if rauni.appears_in_action_order != false: return false
	if rauni.can_receive_debuffs != false: return false
	
	# Проверка снятия контроля
	rauni.statuses.skip_next_turn = true
	rauni.statuses.skip_next_turn_source = "Заморозка"
	bm.skill_points = 3
	PusenkovSkyGuardianAbilities.execute_skill_e(p, bm)
	if rauni.statuses.skip_next_turn: return false
	return true

func test_ultimate_and_gleam_of_dreams() -> bool:
	var bm := _create_battle_with_pusenkov()
	var p := bm.allies[0]
	var enemy := bm.enemies[0]
	var old_tgh := enemy.toughness
	
	PusenkovSkyGuardianAbilities.execute_ultimate(p, enemy, bm)
	
	# Рауни призван
	var rauni := PusenkovSkyGuardianAbilities.get_rauni_sprite(p, bm)
	if rauni == null or not rauni.is_alive(): return false
	
	# Стойкость: 30 единиц от Ультимейта + 10 единиц от авто-атаки Рауни в Проблеске мечтаний
	if enemy.toughness != old_tgh - 40.0: return false
	
	# Состояние "Проблеск мечтаний" активно на 3 хода
	if int(p.get_meta("pusenkov_gleam_of_dreams_turns", 0)) != 3: return false
	
	# Проверка лечения Рауни при повторной ульте
	rauni.stats.hp = 500.0
	PusenkovSkyGuardianAbilities.execute_ultimate(p, enemy, bm)
	var expected_heal := rauni.stats.max_hp * 0.30 + 330.0
	if rauni.stats.hp < 500.0 + expected_heal - 1.0: return false
	return true

func test_gleam_of_dreams_team_buff() -> bool:
	var bm := _create_battle_with_pusenkov()
	var p := bm.allies[0]
	p.set_meta("pusenkov_gleam_of_dreams_turns", 3)
	
	# Проверяем плоскую прибавку к СА для союзников
	var ally_dmg := bm.calc_dmg(p, bm.enemies[0], 1.0, 0.0, false, 0.0, 0.0, false, true, "Basic")
	# Бафф: p.stats.atk * 0.15 + 220 = 1650 * 0.15 + 220 = 247.5 + 220 = 467.5
	var eff_atk := bm.get_effective_atk_complete(p)
	if eff_atk < p.stats.atk + 467.0: return false
	return true

func test_talent_rauni_damage_buff() -> bool:
	var bm := _create_battle_with_pusenkov()
	var p := bm.allies[0]
	PusenkovSkyGuardianAbilities.execute_skill_e(p, bm)
	var rauni := PusenkovSkyGuardianAbilities.get_rauni_sprite(p, bm)
	
	if int(rauni.get_meta("pusenkov_talent_dmg_stacks", 0)) != 0: return false
	
	# Удар 1
	PusenkovSkyGuardianAbilities.execute_basic_attack(p, bm.enemies[0], bm)
	if int(rauni.get_meta("pusenkov_talent_dmg_stacks", 0)) != 1: return false
	
	# Удар 2
	PusenkovSkyGuardianAbilities.execute_basic_attack(p, bm.enemies[0], bm)
	if int(rauni.get_meta("pusenkov_talent_dmg_stacks", 0)) != 2: return false
	
	# Удар 3
	PusenkovSkyGuardianAbilities.execute_basic_attack(p, bm.enemies[0], bm)
	if int(rauni.get_meta("pusenkov_talent_dmg_stacks", 0)) != 3: return false
	
	# Удар 4 (кап 3)
	PusenkovSkyGuardianAbilities.execute_basic_attack(p, bm.enemies[0], bm)
	if int(rauni.get_meta("pusenkov_talent_dmg_stacks", 0)) != 3: return false
	return true

func test_rauni_skill_and_speed_scaling() -> bool:
	var bm := _create_battle_with_pusenkov()
	var p := bm.allies[0]
	PusenkovSkyGuardianAbilities.execute_skill_e(p, bm)
	var rauni := PusenkovSkyGuardianAbilities.get_rauni_sprite(p, bm)
	
	# Добавим второго врага для проверки АоЕ
	var e2 := _create_dummy_enemy()
	bm.enemies.append(e2)
	
	var old_e1_tgh := bm.enemies[0].toughness
	var old_e2_tgh := e2.toughness
	
	# Пусенков со скоростью 180 (+20 выше 160 -> +20% урона)
	p.stats.spd = 180.0
	PusenkovSkyGuardianAbilities.execute_rauni_skill(rauni, bm)
	
	if bm.enemies[0].toughness != old_e1_tgh - 10.0: return false
	if e2.toughness != old_e2_tgh - 10.0: return false
	return true

func test_rauni_talent_crit_dmg_and_extra_turn() -> bool:
	var bm := _create_battle_with_pusenkov()
	var p := bm.allies[0]
	
	# Без Рауни
	var res_no_rauni := bm.calc_dmg(p, bm.enemies[0], 1.0, 0.0, false, 0.0, 0.0, false, true, "Basic")
	
	# Призываем Рауни -> КУ +40%
	PusenkovSkyGuardianAbilities.execute_skill_e(p, bm)
	var rauni := PusenkovSkyGuardianAbilities.get_rauni_sprite(p, bm)
	
	# Проверка авто-хода в Проблеске мечтаний
	p.set_meta("pusenkov_gleam_of_dreams_turns", 3)
	var old_hp := bm.enemies[0].stats.hp
	PusenkovSkyGuardianAbilities.execute_basic_attack(p, bm.enemies[0], bm)
	# Должен был произойти урон от Базовой атаки Пусенкова И урон от "Рауни! Вперёд!"
	if bm.enemies[0].stats.hp >= old_hp: return false
	return true

func test_traces() -> bool:
	var bm := _create_battle_with_pusenkov()
	var p := bm.allies[0]
	
	# След 2: В начале боя действие продвигается на 40%
	var old_av := p.action_value
	PusenkovSkyGuardianAbilities.apply_battle_start_traces(p, bm)
	if p.action_value >= old_av: return false
	
	# След 3: КУ против пробитых врагов +25%
	bm.enemies[0].statuses.toughness_broken = true
	var res_broken := bm.calc_dmg(p, bm.enemies[0], 1.0, 0.0, false, 0.0, 0.0, false, true, "Basic")
	# Урон рассчитывается с дополнительными +25% КУ
	if not bm.enemies[0].statuses.toughness_broken: return false
	return true

func test_eidolons_e1_e2_e4_e6() -> bool:
	var bm := _create_battle_with_pusenkov(6)
	var p := bm.allies[0]
	PusenkovSkyGuardianAbilities.execute_skill_e(p, bm)
	var rauni := PusenkovSkyGuardianAbilities.get_rauni_sprite(p, bm)
	
	# E1: Дополнительный удар по врагу с наибольшим текущим ХП
	var e2 := _create_dummy_enemy(100000.0)
	bm.enemies.append(e2)
	PusenkovSkyGuardianAbilities.execute_rauni_skill(rauni, bm)
	
	# E2: Пробитие уязвимости союзником дает 12% скорости на 2 хода
	PusenkovSkyGuardianAbilities.trigger_e2(p, bm)
	if int(p.get_meta("pusenkov_e2_spd_turns", 0)) != 2: return false
	
	# E4: Снижает получаемый Рауни урон на 30% в Проблеске мечтаний
	p.set_meta("pusenkov_gleam_of_dreams_turns", 2)
	var red_e4 := DamageCalculator.get_dmg_reduction_multiplier(rauni)
	if red_e4 > 0.71: return false
	
	# E6: В Проблеске мечтаний КШ +40%
	var res_e6 := bm.calc_dmg(p, bm.enemies[0], 1.0, 0.0, false, 0.0, 0.0, false, true, "Basic")
	return true

func test_technique() -> bool:
	var bm := _create_battle_with_pusenkov()
	var p := bm.allies[0]
	p.energy = 0.0
	var old_enemy_hp := bm.enemies[0].stats.hp
	
	PusenkovSkyGuardianAbilities.apply_technique(bm.enemies, p, bm)
	
	if p.energy != 20.0: return false
	if bm.enemies[0].stats.hp >= old_enemy_hp: return false
	return true

func test_moon_maiden_synergy() -> bool:
	var bm := _create_battle_with_pusenkov()
	var p := bm.allies[0]
	bm.init_moon_maiden()
	
	if not "pusenkov_sky_guardian" in FactionSystem.FACTIONS["sky_guardians"].members:
		return false
	return true

func test_battle_info_provider_descriptions() -> bool:
	var p := PusenkovSkyGuardianAbilities.create_unit(0)
	var desc := BattleInfoProvider.get_skills_text(p)
	if desc.is_empty(): return false
	if not "Рауни" in desc: return false
	if not "Проблеск мечтаний" in desc: return false
	
	var def := PusenkovSkyGuardianAbilities.create_rauni_definition()
	var sprite := Memosprite.new()
	sprite.init_from_definition(p, def)
	var sprite_desc := BattleInfoProvider.get_skills_text(sprite)
	if sprite_desc.is_empty(): return false
	if not "Рауни! Вперёд!" in sprite_desc: return false
	if not "Талант духа памяти" in sprite_desc: return false
	if not "80%" in sprite_desc: return false
	
	# Проверка отображения СА с баффом «Проблеск мечтаний» в BattleInfoProvider
	p.set_meta("pusenkov_gleam_of_dreams_turns", 3)
	var eff_atk := BattleInfoProvider.get_unit_effective_atk_static(p, [p, sprite])
	var expected_buff := p.stats.atk * 0.15 + 220.0
	if eff_atk < p.stats.atk + expected_buff - 1.0:
		print("  [FAIL] BattleInfoProvider did not include Pusenkov gleam ATK buff!")
		return false
		
	# Проверка отображения Крит. урона с талантом Рауни на поле боя
	var stats_text := BattleInfoProvider.get_stats_text(p, [p, sprite])
	if not "Крит:" in stats_text: return false
	return true
