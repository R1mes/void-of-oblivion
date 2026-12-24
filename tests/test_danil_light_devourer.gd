extends Node

const DanilLD = preload("res://scripts/characters/danil_light_devourer.gd")
const MusienkoLD = preload("res://scripts/characters/musienko_light_devourer.gd")
const NaamaLD = preload("res://scripts/characters/naama_light_devourer.gd")
const JeffLD = preload("res://scripts/characters/jeff_light_devourer.gd")
const BattleManagerScript = preload("res://scripts/combat/battle_manager.gd")
const DamageCalculatorScript = preload("res://scripts/combat/damage_calculator.gd")
const ToughnessSystemScript = preload("res://scripts/combat/toughness_system.gd")
const BattleInfoProviderScript = preload("res://scripts/ui/battle_info_provider.gd")
const BannerRotationManagerScript = preload("res://scripts/network/banner_rotation_manager.gd")

var _passed: int = 0
var _failed: int = 0

func _assert_true(cond: bool, msg: String) -> void:
	if cond:
		_passed += 1
		print("  [PASS] " + msg)
	else:
		_failed += 1
		print("  [FAIL] " + msg)

func _assert_near(actual: float, expected: float, tol: float, msg: String) -> void:
	if absf(actual - expected) <= tol:
		_passed += 1
		print("  [PASS] %s (got %.4f, expected %.4f)" % [msg, actual, expected])
	else:
		_failed += 1
		print("  [FAIL] %s (got %.4f, expected %.4f)" % [msg, actual, expected])

func _make_dummy_enemy(id_name: String, hp: float = 80000.0, tgh: float = 90.0, weaknesses: Array = []) -> CombatUnit:
	var e := CombatUnit.new()
	e.setup_from_template({
		"id": id_name,
		"name": id_name,
		"element": CombatConstants.Element.QUANTUM,
		"path": CombatConstants.Path.DESTRUCTION,
		"is_ally": false,
		"weaknesses": weaknesses,
		"stats": {"hp": hp, "atk": 800, "def": 800, "spd": 95, "crit_rate": 0.05, "crit_dmg": 0.50},
	})
	e.max_toughness = tgh
	e.toughness = tgh
	return e

func _setup_bm(eidolon: int = 0) -> Dictionary:
	var bm: BattleManager = BattleManagerScript.new()
	add_child(bm)
	var mus := MusienkoLD.create_unit(0)
	var danil := DanilLD.create_unit(eidolon)
	var naama := NaamaLD.create_unit(0)
	var jeff := JeffLD.create_unit(0)
	bm.allies = [mus, danil, naama, jeff]
	var e0 := _make_dummy_enemy("dummy_0", 120000.0, 90.0, [CombatConstants.Element.QUANTUM, CombatConstants.Element.WIND])
	var e1 := _make_dummy_enemy("dummy_1", 120000.0, 90.0, [CombatConstants.Element.QUANTUM, CombatConstants.Element.WIND])
	bm.enemies = [e0, e1]
	bm.skill_points = 5
	bm.set_xaeroh(0)
	bm.phase = BattleManager.Phase.RUNNING
	return {"bm": bm, "mus": mus, "danil": danil, "naama": naama, "jeff": jeff, "enemies": bm.enemies}

func _ready() -> void:
	print("=== TEST: Данил • Пожиратель света (4★) ===")
	_test_registration()
	_test_basic_q_e_ult_and_talent()
	_test_marshal_traces_and_turn_end()
	_test_eidolons_e1_e2_e4_e6()
	_test_technique_and_info_provider()
	print("=== RESULT: %d passed, %d failed ===" % [_passed, _failed])
	get_tree().quit(0 if _failed == 0 else 1)

func _test_registration() -> void:
	print("[1] 4★ Registration & Factions")
	var data := CharacterRegistry.get_character("danil_light_devourer")
	_assert_true(not data.is_empty(), "Registered in CharacterRegistry")
	_assert_true(int(data.get("rarity", 0)) == 4, "Rarity is 4★")
	_assert_true(int(data.get("element", -1)) == CombatConstants.Element.QUANTUM, "Element is Quantum")
	_assert_true(int(data.get("path", -1)) == CombatConstants.Path.DESTRUCTION, "Path is Destruction")
	var factions := FactionSystem.get_unit_factions("danil_light_devourer")
	_assert_true("antimatter" in factions and "light_devourers" in factions, "In Antimatter and Light Devourers factions")
	var in_event_banner := false
	for c in BannerRotationManagerScript.EVENT_CHARACTERS:
		if c.get("id", "") == "danil_light_devourer":
			in_event_banner = true
	_assert_true(not in_event_banner, "4★ character is NOT in 5★+ EVENT_CHARACTERS")

func _test_basic_q_e_ult_and_talent() -> void:
	print("[2] Basic, Skill Q (30 Zero, 0 SP), Ultimate, and Talent")
	var ctx := _setup_bm(0)
	var bm: BattleManager = ctx.bm
	var danil: CombatUnit = ctx.danil
	var mus: CombatUnit = ctx.mus
	var e0: CombatUnit = ctx.enemies[0]

	# Basic Attack: 10 toughness
	var t0: float = e0.toughness
	DanilLD.execute_basic_attack(danil, e0, bm)
	_assert_near(t0 - e0.toughness, 10.0, 0.1, "Basic Attack deals 10 toughness")

	# Talent (Zero gained -> +35% BE for 1 turn, non-stacking)
	var be_base: float = danil.get_effective_be()
	bm.add_xaeroh(40)
	_assert_near(danil.get_effective_be() - be_base, 0.35, 0.002, "Talent: Zero gained grants +35% BE for 1 turn")
	bm.add_xaeroh(20)
	_assert_near(danil.get_effective_be() - be_base, 0.35, 0.002, "Talent: +35% BE does NOT stack")

	# Skill Q: 30 Zero (0 SP), 25 toughness, -20% DEF for 1 turn; Talent (Zero spent -> 15% Energy = 4.5)
	bm.skill_points = 0
	danil.energy = 0.0
	var t_q0: float = e0.toughness
	bm.current_unit = danil
	bm._waiting_for_player = true
	bm.player_skill(e0)
	_assert_near(t_q0 - e0.toughness, 25.0, 0.1, "Skill Q works with 0 SP & 30 Zero and deals 25 toughness")
	_assert_true(e0.has_meta("def_reductions") and e0.get_meta("def_reductions").has("Навык Q Данила • ПС"), "Skill Q reduces target DEF by 20% for 1 turn")
	_assert_true(danil.energy >= 34.4, "Talent restores 15% of 30 Zero (4.5) + 30 Skill Q = 34.5+ Energy")

	# Ultimate: 20 toughness AoE, +20% Break vuln on enemies (2t), +10% WE on allies (2t)
	var mus_we0: float = mus.stats.weakness_efficiency
	var bvuln0: float = DamageCalculatorScript.get_break_vuln_bonus(e0)
	DanilLD.execute_ultimate(danil, null, bm)
	_assert_near(mus.stats.weakness_efficiency - mus_we0, 0.10, 0.001, "Ultimate grants +10% Weakness Break Efficiency to allies")
	_assert_near(DamageCalculatorScript.get_break_vuln_bonus(e0) - bvuln0, 0.20, 0.001, "Ultimate increases enemy Break DMG taken by +20% for 2 turns")
	bm.queue_free()

func _test_marshal_traces_and_turn_end() -> void:
	print("[3] Skill E 'Маршал уничтожения', Traces 1-3 & Turn-End Ticking")
	var ctx := _setup_bm(0)
	var bm: BattleManager = ctx.bm
	var danil: CombatUnit = ctx.danil
	var mus: CombatUnit = ctx.mus
	var e0: CombatUnit = ctx.enemies[0]
	var e1: CombatUnit = ctx.enemies[1]

	var mus_be0: float = mus.get_effective_be()
	DanilLD.execute_skill_e(danil, mus, bm)
	_assert_true(int(mus.get_meta("danil_ld_marshal_turns", 0)) == 3, "Skill E applies 'Маршал уничтожения' for 3 turns")
	# Trace 3: +15% of Danil BE (0.45 * 0.15 = 0.0675)
	_assert_near(mus.get_effective_be() - mus_be0, 0.45 * 0.15, 0.002, "Trace 3 grants Marshal +15% of Danil BE")

	# Marshal breaks enemy -> Danil deals Quantum Break DMG + Trace 1 extends Marshal to 4 turns (capped at 5)
	e0.toughness = 5.0
	var hp_pre: float = e0.stats.hp
	ToughnessSystemScript.apply_weakness_hit(mus, e0, bm, 1.0)
	_assert_true(int(mus.get_meta("danil_ld_marshal_turns", 0)) == 4, "Trace 1 extends Marshal duration +1 turn (3 -> 4)")
	_assert_true(hp_pre - e0.stats.hp > 3000.0, "Marshal break triggers Danil Quantum Break DMG")

	# Trace 2: Non-Marshal (Danil) breaks enemy -> Marshal deals 25% of Marshal Break DMG
	e1.toughness = 5.0
	var hp1_pre: float = e1.stats.hp
	ToughnessSystemScript.apply_weakness_hit(danil, e1, bm, 1.0)
	_assert_true(hp1_pre - e1.stats.hp > 2000.0, "Trace 2 triggers Marshal 25% Break DMG when Danil breaks enemy")

	# Turn-end ticking: Marshal ticks down at END of Marshal's turn (4 -> 3)
	DanilLD.tick_unit_turn_end(mus, bm)
	_assert_true(int(mus.get_meta("danil_ld_marshal_turns", 0)) == 3, "Marshal ticks down at END of Marshal's turn (4 -> 3)")
	bm.queue_free()

func _test_eidolons_e1_e2_e4_e6() -> void:
	print("[4] Eidolons E1, E2, E4, E6")
	var ctx := _setup_bm(6)
	var bm: BattleManager = ctx.bm
	var danil: CombatUnit = ctx.danil
	var mus: CombatUnit = ctx.mus
	var e0: CombatUnit = ctx.enemies[0]

	var def_pre: float = mus.stats.def
	var danil_atk_pre: float = bm.get_effective_atk_complete(danil)
	DanilLD.execute_skill_e(danil, mus, bm)
	_assert_near(mus.stats.def, def_pre * 1.15, 1.0, "E1: Marshal DEF increased by +15%")
	_assert_near(bm.get_effective_atk_complete(danil) - danil_atk_pre, mus.stats.atk * 0.20, 2.0, "E2: Danil ATK increased by +20% of Marshal ATK")

	# E4: Marshal heals 5% of Danil max HP (2500 * 0.05 = 125) on break
	mus.stats.hp = mus.stats.max_hp * 0.50
	var hp_m0: float = mus.stats.hp
	e0.toughness = 5.0
	ToughnessSystemScript.apply_weakness_hit(mus, e0, bm, 1.0)
	_assert_near(mus.stats.hp - hp_m0, danil.stats.max_hp * 0.05, 1.0, "E4: Marshal heals 5% of Danil max HP on break")

	# E6: Cancel LD ally death once per battle -> restores 20% max HP + 2-turn debt
	bm.deal_damage(mus, 999999.0, e0, CombatConstants.Element.QUANTUM, false, "Basic")
	_assert_true(mus.is_alive(), "E6: Cancels fatal hit on Light Devourer ally")
	_assert_near(mus.stats.hp, mus.stats.max_hp * 0.20, 2.0, "E6: Restores 20% of revived ally max HP")
	_assert_true(int(mus.get_meta("danil_ld_e6_debt_turns", 0)) == 2, "E6: Applies 2-turn break-or-die debt")

	# If 2 turns pass without any break -> revived ally immediately dies!
	DanilLD.tick_unit_turn_end(mus, bm)
	_assert_true(mus.is_alive() and int(mus.get_meta("danil_ld_e6_debt_turns", 0)) == 1, "E6: Still alive after 1 turn without break")
	DanilLD.tick_unit_turn_end(mus, bm)
	_assert_true(not mus.is_alive(), "E6: Revived ally dies immediately if no break occurs within 2 turns")

	# Test E6 save condition: breaking any toughness clears debt!
	var ctx2 := _setup_bm(6)
	var bm2: BattleManager = ctx2.bm
	var mus2: CombatUnit = ctx2.mus
	var e2_0: CombatUnit = ctx2.enemies[0]
	bm2.deal_damage(mus2, 999999.0, e2_0, CombatConstants.Element.QUANTUM, false, "Basic")
	_assert_true(int(mus2.get_meta("danil_ld_e6_debt_turns", 0)) == 2, "E6 (save test): Debt applied")
	e2_0.toughness = 5.0
	ToughnessSystemScript.apply_weakness_hit(ctx2.danil, e2_0, bm2, 1.0)
	_assert_true(int(mus2.get_meta("danil_ld_e6_debt_turns", 0)) == 0 and mus2.is_alive(), "E6: Breaking toughness clears death debt and saves ally")
	bm.queue_free()
	bm2.queue_free()

func _test_technique_and_info_provider() -> void:
	print("[5] Technique & BattleInfoProvider")
	var ctx := _setup_bm(2)
	var bm: BattleManager = ctx.bm
	var danil: CombatUnit = ctx.danil
	var mus: CombatUnit = ctx.mus
	var e0: CombatUnit = ctx.enemies[0]

	var t_pre: float = e0.toughness
	DanilLD.apply_technique(danil, bm)
	_assert_near(t_pre - e0.toughness, 10.0, 0.1, "Technique deals 10 toughness to all enemies")
	_assert_true(int(danil.get_meta("danil_ld_tech_brk_turns", 0)) == 2, "Technique grants +25% Break DMG for 2 turns")

	DanilLD.execute_skill_e(danil, mus, bm)
	DanilLD.execute_ultimate(danil, null, bm)
	var skills_txt := BattleInfoProviderScript.get_skills_text(danil)
	var buffs_txt := BattleInfoProviderScript.get_statuses_text(mus, bm.allies)
	var debuffs_txt := BattleInfoProviderScript.get_statuses_text(e0, bm.allies)
	_assert_true(skills_txt.contains("Маршалом уничтожения"), "BattleInfoProvider renders Danil LD skills")
	_assert_true(buffs_txt.contains("Маршал уничтожения"), "BattleInfoProvider renders Marshal buff on ally")
	_assert_true(debuffs_txt.contains("Ульт Данила"), "BattleInfoProvider renders Ult debuff on enemy")
	# Verify Jeff LD Ultimate deals 20 toughness damage to Physical-weak enemy
	var jeff_u: CombatUnit = ctx.jeff
	var phys_e := _make_dummy_enemy("phys_dummy", 100000.0, 90.0, [CombatConstants.Element.PHYSICAL])
	bm.enemies.append(phys_e)
	var pt0: float = phys_e.toughness
	preload("res://scripts/characters/jeff_light_devourer.gd").execute_ultimate(jeff_u, bm)
	_assert_near(pt0 - phys_e.toughness, 22.0, 0.1, "Jeff LD Ultimate deals 20 * 1.10 (Danil ult WE) = 22 toughness damage to Physical-weak enemy")

	# Verify 2 new 5*+ signature cones: communication_i_believed_in & doomed_recipient
	var LCReg = preload("res://scripts/data/light_cone_registry.gd")
	_assert_true(not LCReg.get_cone("communication_i_believed_in").is_empty(), "LC 'Общение, в которое я верила' registered")
	_assert_true(not LCReg.get_cone("doomed_recipient").is_empty(), "LC 'Обречённый реципиент' registered")
	_assert_true(BannerRotationManagerScript.CONE_BANNERS.has("communication_i_believed_in"), "'Общение, в которое я верила' in CONE_BANNERS")
	_assert_true(BannerRotationManagerScript.CONE_BANNERS.has("doomed_recipient"), "'Обречённый реципиент' in CONE_BANNERS")

	var bm_lc: BattleManager = BattleManagerScript.new()
	add_child(bm_lc)
	bm_lc.battle_mode = "test_env"
	bm_lc.start_battle([
		{"id": "satomi", "eidolon": 0, "light_cone": "communication_i_believed_in"},
		{"id": "sara_harbinger", "eidolon": 0, "light_cone": "doomed_recipient"},
	], "satomi")
	var sat_lc: CombatUnit = bm_lc.allies[0]
	var sar_lc: CombatUnit = bm_lc.allies[1]
	_assert_near(sat_lc.stats.break_effect, 1.10, 0.01, "Satomi LC grants +60% BE (0.50 -> 1.10)")
	_assert_true(sat_lc.energy >= 30.0, "Satomi LC restores 30 Energy at battle start")
	sat_lc.energy = sat_lc.max_energy
	bm_lc._execute_ultimate(sat_lc, null)
	_assert_true(bool(sat_lc.get_meta("new_life_active", false)), "Satomi LC activates 'Новая жизнь' after Ultimate")
	sat_lc.action_value = 100.0
	bm_lc.current_unit = null
	bm_lc._on_basic_attack_completed(sat_lc)
	_assert_true(int(sat_lc.get_meta("new_life_basic_count", 0)) == 1 and bool(sat_lc.get_meta("new_life_active", false)), "'Новая жизнь' tracks 1/2 basic attacks")
	bm_lc._on_basic_attack_completed(sat_lc)
	_assert_true(not bool(sat_lc.get_meta("new_life_active", false)) and sat_lc.action_value < 90.0, "'Новая жизнь' advances action by 50% on 2nd basic and clears status")

	# Doomed Recipient: 6 basic hits -> reset sepsis, cleanse CC, 100% advance
	var d_e := _make_dummy_enemy("sepsis_dummy", 100000.0, 90.0, [CombatConstants.Element.LIGHTNING])
	bm_lc.enemies = [d_e]
	sar_lc.statuses.skip_next_turn = true
	sar_lc.statuses.skip_next_turn_source = "Заморозка"
	sar_lc.action_value = 90.0
	for _i in range(5):
		bm_lc.deal_damage(d_e, 500.0, sar_lc, CombatConstants.Element.LIGHTNING, false, "Basic")
	_assert_true(int(sar_lc.get_meta("sepsis_stacks", 0)) == 5, "'Сепсис' accumulates 5/6 stacks on basic hits")
	bm_lc.deal_damage(d_e, 500.0, sar_lc, CombatConstants.Element.LIGHTNING, false, "Basic")
	_assert_true(int(sar_lc.get_meta("sepsis_stacks", 0)) == 0, "'Сепсис' resets to 0 at 6 stacks")
	_assert_true(not sar_lc.statuses.skip_next_turn, "'Обречённый реципиент' cleanses all CC at 6 stacks")
	_assert_near(sar_lc.action_value, 0.0, 0.01, "'Обречённый реципиент' advances action by 100% at 6 stacks")
	bm_lc.queue_free()
	bm.queue_free()
