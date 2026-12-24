extends Node

const MusienkoLD = preload("res://scripts/characters/musienko_light_devourer.gd")
const SatomiAbilities = preload("res://scripts/characters/satomi.gd")
const JeffLD = preload("res://scripts/characters/jeff_light_devourer.gd")
const BattleManagerScript = preload("res://scripts/combat/battle_manager.gd")
const ToughnessSystemScript = preload("res://scripts/combat/toughness_system.gd")
const DamageCalculatorScript = preload("res://scripts/combat/damage_calculator.gd")
const BattleInfoProviderScript = preload("res://scripts/ui/battle_info_provider.gd")
const BannerRotationScript = preload("res://scripts/network/banner_rotation_manager.gd")

var _passed: int = 0
var _failed: int = 0

func _assert_true(cond: bool, msg: String) -> void:
	if cond:
		_passed += 1
		print("  [PASS] ", msg)
	else:
		_failed += 1
		printerr("  [FAIL] ", msg)

func _assert_near(a: float, b: float, eps: float, msg: String) -> void:
	_assert_true(absf(a - b) <= eps, "%s (got %.4f, expected %.4f)" % [msg, a, b])

func _make_dummy_enemy(eid: String, hp: float = 50000.0, tgh: float = 100.0, weaknesses: Array = [CombatConstants.Element.WIND]) -> CombatUnit:
	var e := CombatUnit.new()
	e.setup_from_template({
		"id": eid,
		"name": eid,
		"element": CombatConstants.Element.PHYSICAL,
		"is_ally": false,
		"max_toughness": tgh,
		"weaknesses": weaknesses,
		"stats": {
			"hp": hp,
			"atk": 800,
			"def": 800,
			"spd": 95,
			"crit_rate": 0.05,
			"crit_dmg": 0.50,
		},
	})
	e.max_toughness = tgh
	e.toughness = tgh
	return e

func _setup_bm(eidolon: int = 0, with_ld_allies: bool = false) -> Dictionary:
	var bm: BattleManager = BattleManagerScript.new()
	add_child(bm)
	var mus := MusienkoLD.create_unit(eidolon)
	bm.allies = [mus]
	if with_ld_allies:
		bm.allies.append(SatomiAbilities.create_unit(0))
		bm.allies.append(JeffLD.create_unit(0))
	var e1 := _make_dummy_enemy("dummy_left", 50000.0, 100.0, [CombatConstants.Element.WIND])
	var e2 := _make_dummy_enemy("dummy_mid", 50000.0, 100.0, [CombatConstants.Element.FIRE]) # No Wind weakness!
	var e3 := _make_dummy_enemy("dummy_right", 50000.0, 100.0, [CombatConstants.Element.WIND])
	bm.enemies = [e1, e2, e3]
	bm.set_xaeroh(0)
	bm.phase = BattleManager.Phase.RUNNING
	MusienkoLD.apply_battle_start(mus, bm)
	return {"bm": bm, "mus": mus, "enemies": [e1, e2, e3]}

func _ready() -> void:
	print("=== TEST: Мусиенко • Пожиратель света ===")
	_test_registration()
	_test_talent_cd_conversion_and_trace3()
	_test_basic_skill_q_skill_e_and_talent_stacks()
	_test_ultimate_zone_enhanced_basic_and_expiry()
	_test_trace2_exo_break_and_zone_final_break()
	_test_eidolons_e1_e2_e4_e6()
	_test_technique_and_info_provider()
	_test_exo_toughness_lifecycle()
	_benchmark_six_teams()

	print("=== RESULT: %d passed, %d failed ===" % [_passed, _failed])
	if _failed > 0:
		get_tree().quit(1)
	else:
		get_tree().quit(0)

func _test_registration() -> void:
	print("[1] Registration & Factions")
	var data := CharacterRegistry.get_character("musienko_light_devourer")
	_assert_true(not data.is_empty(), "Registered in CharacterRegistry")
	_assert_true(int(data.get("rarity", 0)) == 5 and bool(data.get("is_five_star_plus", false)), "5★+ Limited rarity")
	_assert_true(int(data.get("element", -1)) == CombatConstants.Element.WIND, "Element is Wind")
	_assert_true(int(data.get("path", -1)) == CombatConstants.Path.DESTRUCTION, "Path is Destruction")
	_assert_true(CharacterRegistry.get_base_character_splash_path("musienko_light_devourer") == "res://assets/characters/musienko_light_devourer.jpg", "Splash path registered")

	var factions := FactionSystem.get_unit_factions("musienko_light_devourer")
	_assert_true("antimatter" in factions and "light_devourers" in factions, "In Antimatter and Light Devourers factions")

	var in_rot := false
	for c in BannerRotationScript.EVENT_CHARACTERS:
		if c.get("id", "") == "musienko_light_devourer":
			in_rot = true
			break
	_assert_true(in_rot, "Registered in BannerRotationManager.EVENT_CHARACTERS")

func _test_talent_cd_conversion_and_trace3() -> void:
	print("[2] Talent CD -> BE conversion & Trace 3 ATK")
	var ctx := _setup_bm(0, true)
	var bm: BattleManager = ctx.bm
	var mus: CombatUnit = ctx.mus

	# Base BE = 0.50, base CD = 0.50 -> +1/6 BE (~0.1667) => 0.6667 BE
	_assert_near(mus.get_effective_be(), 0.50 + 0.50 / 3.0, 0.002, "Base 50% CD converts 1/3 to BE (~66.7%)")

	# Add a temporary +60% CD buff -> should add +20% BE (~86.7%)
	mus.statuses.crit_dmg_buff = 0.60
	mus.statuses.crit_dmg_buff_turns = 2
	_assert_near(mus.get_effective_be(), 0.50 + 1.10 / 3.0, 0.002, "Buff +60% CD converts 1/3 (+20% BE, total ~86.7%)")

	# Remove CD buff -> converted BE must immediately be removed!
	mus.statuses.crit_dmg_buff = 0.0
	mus.statuses.crit_dmg_buff_turns = 0
	_assert_near(mus.get_effective_be(), 0.50 + 0.50 / 3.0, 0.002, "Removing CD buff removes converted BE")

	# Trace 3: 2 other Light Devourers (Satomi + Jeff LD) => +40% ATK
	_assert_near(float(mus.get_meta("musienko_ld_trace3_atk_pct", 0.0)), 0.40, 0.001, "Trace 3 grants +40% ATK for 2 other Light Devourers")
	var eff_atk := bm.get_effective_atk_complete(mus)
	_assert_true(eff_atk >= mus.stats.atk * 1.39, "Effective ATK reflects Trace 3 +40% bonus")
	bm.queue_free()

func _test_basic_skill_q_skill_e_and_talent_stacks() -> void:
	print("[3] Basic, Skill Q (30 Zero), Skill E (50 Zero + 70% non-weak), Talent stacks")
	var ctx := _setup_bm(0, false)
	var bm: BattleManager = ctx.bm
	var mus: CombatUnit = ctx.mus
	var enemies: Array = ctx.enemies

	# Basic Attack: 15 toughness on Wind-weak e0
	var t0_before: float = enemies[0].toughness
	MusienkoLD.execute_basic_attack(mus, enemies[0], bm)
	_assert_near(t0_before - enemies[0].toughness, 15.0, 0.1, "Basic Attack deals 15 toughness damage")

	# Skill Q fails with < 30 Zero
	bm.set_xaeroh(20)
	_assert_true(not MusienkoLD.execute_skill_q(mus, null, bm), "Skill Q blocked below 30 Zero")

	# Skill Q succeeds with 30 Zero -> AoE 20 toughness on Wind-weak enemies, +2 Talent stacks (30/15=2)
	bm.set_xaeroh(30)
	var e0_tgh: float = enemies[0].toughness
	var e2_tgh: float = enemies[2].toughness
	_assert_true(MusienkoLD.execute_skill_q(mus, null, bm), "Skill Q executes with 30 Zero")
	_assert_true(bm.get_xaeroh() == 0, "Skill Q spends 30 Zero")
	_assert_near(e0_tgh - enemies[0].toughness, 20.0, 0.1, "Skill Q deals 20 toughness to Wind-weak enemy 0")
	_assert_near(e2_tgh - enemies[2].toughness, 20.0, 0.1, "Skill Q deals 20 toughness to Wind-weak enemy 2")
	_assert_true(int(mus.get_meta("musienko_ld_talent_stacks", 0)) == 2, "Talent gained 2 stacks from 30 Zero spent")

	# Skill E: 45 Zero, Blast on non-Wind-weak middle enemy (enemies[1]) -> 70% of 30 = 21 toughness; Wind-weak neighbors -> 10 toughness
	bm.set_xaeroh(45)
	var mid_before: float = enemies[1].toughness
	var left_before: float = enemies[0].toughness
	var right_before: float = enemies[2].toughness
	_assert_true(MusienkoLD.execute_skill_e(mus, enemies[1], bm), "Skill E executes with 45 Zero")
	_assert_true(bm.get_xaeroh() == 0, "Skill E spends 45 Zero")
	_assert_near(mid_before - enemies[1].toughness, 21.0, 0.1, "Skill E deals 70% toughness (21) to non-Wind-weak main target")
	_assert_near(left_before - enemies[0].toughness, 10.0, 0.1, "Skill E deals 10 toughness to Wind-weak left neighbor")
	_assert_near(right_before - enemies[2].toughness, 10.0, 0.1, "Skill E deals 10 toughness to Wind-weak right neighbor")
	# Total Zero spent = 30 + 45 = 75 -> floor(75/15) = 5 stacks -> 5 * 3% = 15%
	_assert_true(int(mus.get_meta("musienko_ld_talent_stacks", 0)) == 5, "Talent accumulated 5 stacks from 75 Zero spent")
	_assert_near(MusienkoLD.get_talent_break_bonus(mus), 0.15, 0.001, "Talent Break DMG bonus is +15% at 5 stacks (3% per stack)")

	# Skill E deals +50% more damage to broken enemies
	bm.set_xaeroh(90)
	var e_unbroken := _make_dummy_enemy("e_unbrk", 50000.0, 100.0, [CombatConstants.Element.WIND])
	var e_broken := _make_dummy_enemy("e_brk", 50000.0, 100.0, [CombatConstants.Element.WIND])
	e_broken.toughness = 0.0
	e_broken.statuses.toughness_broken = true
	bm.enemies = [e_unbroken]
	MusienkoLD.execute_skill_e(mus, e_unbroken, bm)
	var dmg_unbrk: float = 50000.0 - e_unbroken.stats.hp
	bm.enemies = [e_broken]
	MusienkoLD.execute_skill_e(mus, e_broken, bm)
	var dmg_brk: float = 50000.0 - e_broken.stats.hp
	_assert_true(dmg_brk > dmg_unbrk * 1.35, "Skill E deals +50% more damage to broken enemies")
	bm.queue_free()

func _test_ultimate_zone_enhanced_basic_and_expiry() -> void:
	print("[4] Ultimate, Zone 'Молчание Бытия', Enhanced Basic, and Expiry")
	var ctx := _setup_bm(0, true)
	var bm: BattleManager = ctx.bm
	var mus: CombatUnit = ctx.mus
	var ally: CombatUnit = bm.allies[1]
	var enemies: Array = ctx.enemies

	var mus_we_before: float = mus.stats.weakness_efficiency
	var ally_we_before: float = ally.stats.weakness_efficiency
	var mus_be_before: float = mus.get_effective_be()

	MusienkoLD.execute_ultimate(mus, null, bm)
	_assert_true(bm.get_xaeroh() == 50, "Ultimate restores 50 Zero")
	_assert_true(MusienkoLD.is_zone_active(mus) and int(mus.get_meta("musienko_ld_zone_turns", 0)) == 3, "Zone active for 3 turns")
	_assert_near(mus.stats.weakness_efficiency - mus_we_before, 0.20, 0.001, "Zone gives Musienko +20% Weakness Break Efficiency")
	_assert_near(ally.stats.weakness_efficiency - ally_we_before, 0.10, 0.001, "Zone gives allies +10% Weakness Break Efficiency")
	_assert_near(mus.get_effective_be() - mus_be_before, 1.00, 0.001, "Zone gives Musienko +100% Break Effect")
	_assert_true(MusienkoLD.is_enhanced_basic_active(mus), "Trace 1: Basic Attack enhanced in Zone")

	# Enhanced Basic Attack: +10 Zero (50 -> 60), in Zone ignores weakness and deals 30 * 1.2 (WE) * 1.2 (Zone) * 1.5 (Trace 3: 2 other LD) = 64.8 toughness EVEN on non-Wind-weak enemy[1]!
	var e1_before: float = enemies[1].toughness
	MusienkoLD.execute_basic_attack(mus, enemies[1], bm)
	_assert_true(bm.get_xaeroh() == 60, "Enhanced Basic Attack restores 10 Zero")
	_assert_near(e1_before - enemies[1].toughness, 64.8, 0.1, "Enhanced Basic in Zone ignores weakness & deals 30 * 1.2 * 1.2 * 1.5 (Trace 3) = 64.8 toughness")

	# Verify action types & Zero-only Q cast with 0 SP
	_assert_true(bm.get_action_type(mus, "skill_q") == "group", "Skill Q action type is group (2-step AoE)")
	_assert_true(bm.get_action_type(mus, "skill_e") == "blast", "Skill E action type is blast")
	_assert_true(bm.get_action_type(mus, "enhanced_basic") == "blast", "Enhanced Basic action type is blast")
	bm.skill_points = 0
	bm.current_unit = mus
	bm._waiting_for_player = true
	bm.set_xaeroh(30)
	bm.player_skill(null)
	_assert_true(bm.get_xaeroh() == 0, "player_skill(null) works with 0 SP and 30 Zero")

	# Tick 3 turns -> Zone expires cleanly and buffs are removed
	MusienkoLD.tick_turn_start(mus, bm)
	MusienkoLD.tick_turn_start(mus, bm)
	_assert_true(MusienkoLD.is_zone_active(mus), "Zone still active on turn 1 remaining")
	MusienkoLD.tick_turn_start(mus, bm)
	_assert_true(not MusienkoLD.is_zone_active(mus), "Zone expired after 3 turn starts")
	_assert_near(mus.stats.weakness_efficiency, mus_we_before, 0.001, "Musienko WE restored after Zone expiry")
	_assert_near(ally.stats.weakness_efficiency, ally_we_before, 0.001, "Ally WE restored after Zone expiry")
	bm.queue_free()

func _test_trace2_exo_break_and_zone_final_break() -> void:
	print("[5] Trace 2 (+50% Exo-Toughness Break) & Zone (+30% Final Break DMG)")
	var ctx := _setup_bm(0, true)
	var bm: BattleManager = ctx.bm
	var mus: CombatUnit = ctx.mus
	var e0: CombatUnit = ctx.enemies[0]

	# Break outside zone
	bm.start_attack_action()
	e0.toughness = 5.0
	var hp_before_no_zone: float = e0.stats.hp
	ToughnessSystemScript.apply_weakness_hit(mus, e0, bm, 1.0)
	bm.finish_attack_action()
	var dmg_no_zone: float = hp_before_no_zone - e0.stats.hp

	# Break exo-toughness inside zone (gets +300% Trace 2 [4x] and +30% Zone final mult, plus +40% BE)
	MusienkoLD.execute_ultimate(mus, null, bm)
	bm.start_attack_action()
	e0.toughness = 0.0
	e0.set_meta("exo_toughness", 5.0)
	e0.set_meta("exo_max_toughness", 40.0)
	var hp_before_exo: float = e0.stats.hp
	ToughnessSystemScript.apply_weakness_hit(mus, e0, bm, 1.0)
	bm.finish_attack_action()
	var dmg_exo_zone: float = hp_before_exo - e0.stats.hp
	_assert_true(dmg_exo_zone > dmg_no_zone * 2.5, "Exo-toughness break in Zone deals boosted damage (+100% Trace 2, +10% final, +100% BE)")

	# Zone +30% also applies to Superbreak
	var sb_in_zone: float = DamageCalculatorScript.calc_super_break_damage(mus, e0, 30.0)
	mus.set_meta("musienko_ld_zone_turns", 0)
	var sb_no_zone: float = DamageCalculatorScript.calc_super_break_damage(mus, e0, 30.0)
	_assert_true(sb_in_zone > sb_no_zone * 1.4, "Zone +30% final bonus and +40% BE apply to Superbreak")
	bm.queue_free()

func _test_eidolons_e1_e2_e4_e6() -> void:
	print("[6] Eidolons E1, E2, E4, E6")
	var ctx := _setup_bm(6, false)
	var bm: BattleManager = ctx.bm
	var mus: CombatUnit = ctx.mus
	var e0: CombatUnit = ctx.enemies[0]

	var spd_before: float = mus.stats.get_effective_spd()
	var def_mult_before: float = DamageCalculatorScript.get_def_multiplier(mus, e0)

	MusienkoLD.execute_ultimate(mus, null, bm)
	# E1: +30% SPD & -20% DMG taken
	_assert_near(mus.stats.get_effective_spd(), spd_before * 1.30, 0.5, "E1: +30% SPD in Zone")
	_assert_near(DamageCalculatorScript.get_dmg_reduction_multiplier(mus), 0.80, 0.001, "E1: -20% DMG taken in Zone")

	# E2: Crit Rate += 20% of BE; E2 preserves Crit DMG while still granting 1/3 BE; E6: Break Crit DMG = 100%
	var expected_cr_bonus: float = mus.get_effective_be() * 0.20
	_assert_near(MusienkoLD.get_e2_crit_rate_bonus(mus), expected_cr_bonus, 0.001, "E2: Crit Rate bonus equals 20% of BE")
	_assert_near(MusienkoLD.get_break_crit_dmg_bonus(mus), 1.00, 0.001, "E6: Break/Superbreak Crit DMG is +100%")
	var e2_stats_txt := BattleInfoProviderScript.get_stats_text(mus, bm.allies)
	_assert_true(e2_stats_txt.contains("/ +50%"), "E2+: Stats UI preserves Crit DMG (+50%) instead of zeroing")
	var dmg_e2_crit: float = bm.calc_dmg(mus, e0, 1.0, 0.0, true).damage
	var dmg_e2_nocrit: float = bm.calc_dmg(mus, e0, 1.0, 0.0, false, 0.0, 0.0, false, false).damage
	_assert_near(dmg_e2_crit, dmg_e2_nocrit * 1.50, 1.0, "E2+: Regular attacks deal full Crit DMG (+50%) while BE still gets 1/3 CD")
	var ctx_e0 := _setup_bm(0, false)
	var bm0: BattleManager = ctx_e0.bm
	var mus0: CombatUnit = ctx_e0.mus
	var e0_0: CombatUnit = ctx_e0.enemies[0]
	var dmg_e0_crit: float = bm0.calc_dmg(mus0, e0_0, 1.0, 0.0, true).damage
	var dmg_e0_nocrit: float = bm0.calc_dmg(mus0, e0_0, 1.0, 0.0, false, 0.0, 0.0, false, false).damage
	_assert_near(dmg_e0_crit, dmg_e0_nocrit, 1.0, "E0: Talent still zeroes Crit DMG on regular attacks")
	_assert_true(BattleInfoProviderScript.get_stats_text(mus0, bm0.allies).contains("/ +0%"), "E0: Stats UI shows +0% Crit DMG")
	bm0.queue_free()

	# E4: -30% enemy DEF in Zone
	var def_mult_in_zone: float = DamageCalculatorScript.get_def_multiplier(mus, e0)
	_assert_true(def_mult_in_zone > def_mult_before, "E4: Enemy DEF reduced by 30% in Zone")

	# E6: +10 Zero on enemy weakness break
	bm.set_xaeroh(0)
	e0.toughness = 5.0
	ToughnessSystemScript.apply_weakness_hit(mus, e0, bm, 1.0)
	_assert_true(bm.get_xaeroh() == 10, "E6: Breaking enemy weakness restores 10 Zero")

	# E6: Enemy recovering toughness takes 150% Break DMG
	var hp_before_rec: float = e0.stats.hp
	MusienkoLD.on_enemy_toughness_recovered(e0, bm)
	_assert_true(e0.stats.hp < hp_before_rec, "E6: Enemy takes 150% Break DMG upon recovering Toughness")
	bm.queue_free()

func _test_technique_and_info_provider() -> void:
	print("[7] Technique & BattleInfoProvider")
	var ctx := _setup_bm(2, true)
	var bm: BattleManager = ctx.bm
	var mus: CombatUnit = ctx.mus
	var e0: CombatUnit = ctx.enemies[0]

	var t_before: float = e0.toughness
	MusienkoLD.apply_technique(mus, bm)
	_assert_true(bm.get_xaeroh() == 15, "Technique restores 15 Zero")
	_assert_near(t_before - e0.toughness, 45.0, 0.1, "Technique deals 30 * 1.5 (Trace 3: 2 other LD) = 45 toughness to Wind-weak enemy")

	MusienkoLD.execute_ultimate(mus, null, bm)
	var stats_txt := BattleInfoProviderScript.get_stats_text(mus, bm.allies)
	var buffs_txt := BattleInfoProviderScript.get_statuses_text(mus, bm.allies)
	var skills_txt := BattleInfoProviderScript.get_skills_text(mus)
	_assert_true(stats_txt.contains("ЭП:") and buffs_txt.contains("Молчание Бытия") and skills_txt.contains("Молчание Бытия"), "BattleInfoProvider displays stats, buffs, and skills cleanly")

	var ZoneVFX = preload("res://scripts/ui/musienko_ld_zone_vfx.gd")
	var vfx: Control = ZoneVFX.new()
	add_child(vfx)
	vfx.set_zone_active(true)
	_assert_true(vfx.visible and vfx.z_index == 5 and vfx.top_level, "MusienkoLDZoneVFX (top_level Control, z=5 below ult cutscenes) activates cleanly")
	vfx.queue_free()
	bm.queue_free()

func _test_exo_toughness_lifecycle() -> void:
	print("[8] Exo-Toughness (Псевдостойкость) Full Lifecycle")
	var ctx := _setup_bm(0, true) # 3 Light Devourers: Musienko LD + Satomi + Jeff LD
	var bm: BattleManager = ctx.bm
	var mus: CombatUnit = ctx.mus
	var e0: CombatUnit = ctx.enemies[0]
	_assert_true(bm.get_light_devourers_count() == 3, "Light Devourers count is 3")

	# Break main toughness -> grants 40% exo_toughness (40/100)
	e0.toughness = 10.0
	ToughnessSystemScript.apply_weakness_hit(mus, e0, bm, 1.0)
	_assert_near(float(e0.get_meta("exo_toughness", 0.0)), 40.0, 0.1, "Breaking main toughness grants 40% Exo-Toughness (40)")
	_assert_near(float(e0.get_meta("exo_max_toughness", 0.0)), 40.0, 0.1, "exo_max_toughness equals 40 (displays 100% bar)")

	# Hit exo_toughness with NON-MATCHING element (Jeff LD Physical vs Wind-only enemy!) -> MUST still damage exo_toughness!
	var jeff: CombatUnit = bm.allies[2]
	ToughnessSystemScript.apply_weakness_hit(jeff, e0, bm, 1.0)
	_assert_near(float(e0.get_meta("exo_toughness", 0.0)), 10.0, 0.1, "Exo-Toughness takes damage ALWAYS regardless of enemy weakness (Physical hit on Wind-only enemy)")
	var hp_before_exo_break: float = e0.stats.hp
	var av_before_exo_break: float = e0.action_value
	ToughnessSystemScript.apply_weakness_hit(mus, e0, bm, 1.0)
	_assert_near(float(e0.get_meta("exo_toughness", 0.0)), 0.0, 0.01, "Exo-Toughness broken to 0")
	_assert_true(e0.stats.hp < hp_before_exo_break, "Breaking Exo-Toughness deals Break DMG again")
	_assert_near(e0.action_value, av_before_exo_break, 0.01, "Breaking Exo-Toughness does NOT delay enemy action")

	# Simulate boss phase transition (pending_phase_transition = true): breaking MUST NOT grant Exo-Toughness!
	e0.statuses.toughness_broken = false
	e0.toughness = 10.0
	e0.set_meta("pending_phase_transition", true)
	ToughnessSystemScript._trigger_break(mus, e0, bm, CombatConstants.Element.WIND, false)
	_assert_near(float(e0.get_meta("exo_toughness", 0.0)), 0.0, 0.01, "Invariant: pending_phase_transition / toughness > 0 NEVER grants Exo-Toughness")
	e0.remove_meta("pending_phase_transition")

	# Normal recovery/phase reset -> next break grants Exo-Toughness again
	e0.stats.hp = e0.stats.max_hp
	e0.statuses.toughness_broken = false
	e0.toughness = 10.0
	ToughnessSystemScript.apply_weakness_hit(mus, e0, bm, 1.0)
	_assert_near(float(e0.get_meta("exo_toughness", 0.0)), 40.0, 0.1, "After toughness recovery/phase reset, breaking grants Exo-Toughness again")
	bm.queue_free()

func _benchmark_six_teams() -> void:
	print("[9] Benchmark: 6 Requested Musienko LD Teams (vs 2x 120k HP Elites + 1x 220k HP Boss, 30 turns max)")
	var teams := [
		{"name": "1) Мусиенко ПС + Сатоми + Вельзевул + Джефф ПС", "ids": ["musienko_light_devourer", "satomi", "velzebul", "jeff_light_devourer"]},
		{"name": "2) Мусиенко ПС + Сатоми + Ленская ХН + Джефф ПС", "ids": ["musienko_light_devourer", "satomi", "lenskaya_sky_guardian", "jeff_light_devourer"]},
		{"name": "3) Мусиенко ПС + Ленская ХН + Вельзевул + Джефф ПС", "ids": ["musienko_light_devourer", "lenskaya_sky_guardian", "velzebul", "jeff_light_devourer"]},
		{"name": "4) Мусиенко ПС + Ленская ХН + Милена + Джефф ПС", "ids": ["musienko_light_devourer", "lenskaya_sky_guardian", "milena", "jeff_light_devourer"]},
		{"name": "5) Мусиенко ПС + Ленская ХН + Марина + Джефф ПС", "ids": ["musienko_light_devourer", "lenskaya_sky_guardian", "marina", "jeff_light_devourer"]},
		{"name": "6) Мусиенко ПС + Сатоми + Вельзевул + Диада", "ids": ["musienko_light_devourer", "satomi", "velzebul", "dyad"]},
	]
	var AutoAI = preload("res://scripts/combat/auto_battle/auto_battle_ai.gd")
	for t in teams:
		var bm: BattleManager = BattleManagerScript.new()
		add_child(bm)
		var team_cfg: Array = []
		for cid in t.ids:
			team_cfg.append({"id": cid, "eidolon": 0, "light_cone": ""})
		bm.battle_mode = "test_env"
		bm.start_battle(team_cfg, "musienko_light_devourer")
		var e_left := _make_dummy_enemy("bench_elite_1", 120000.0, 120.0, [CombatConstants.Element.WIND, CombatConstants.Element.LIGHTNING])
		e_left.is_elite = true
		var e_boss := _make_dummy_enemy("bench_boss", 220000.0, 180.0, [CombatConstants.Element.WIND, CombatConstants.Element.FIRE, CombatConstants.Element.QUANTUM])
		e_boss.is_elite = true
		e_boss.set_meta("is_boss", true)
		var e_right := _make_dummy_enemy("bench_elite_2", 120000.0, 120.0, [CombatConstants.Element.PHYSICAL, CombatConstants.Element.ICE])
		e_right.is_elite = true
		bm.enemies = [e_left, e_boss, e_right]
		bm.phase = BattleManager.Phase.RUNNING
		bm._waiting_for_player = false
		bm.current_unit = null
		for e in bm.enemies:
			e.action_value = 10000.0 / maxf(e.stats.get_effective_spd(), 1.0)
			if bm.get_light_devourers_count() >= 4:
				e.set_meta("light_devourers_t4_active", true)
		bm._advance_to_next_turn()

		var ally_actions := 0
		var steps := 0
		while bm.phase == BattleManager.Phase.RUNNING and steps < 250 and ally_actions < 32:
			steps += 1
			if bm.can_player_act() and bm.current_unit != null and bm.current_unit.is_ally:
				ally_actions += 1
				var cur_u := bm.current_unit
				if cur_u.energy >= cur_u.max_energy and cur_u.max_energy > 0.0 and not (cur_u.id == "satomi" and not SatomiAbilities.can_use_ultimate(cur_u)):
					var u_tgt: CombatUnit = bm.get_living_enemies()[0] if not bm.get_living_enemies().is_empty() else null
					bm.player_ultimate(u_tgt)
				if bm.phase != BattleManager.Phase.RUNNING:
					break
				if not bm.can_player_act():
					continue
				var decision: Dictionary = AutoAI.decide_turn_action(bm.current_unit, bm)
				var act: String = String(decision.get("action", "basic"))
				var tgt: CombatUnit = decision.get("target", null)
				match act:
					"skill": bm.player_skill(tgt)
					"skill_e": bm.player_skill_e(tgt)
					"enhanced_basic": bm.player_enhanced_basic(tgt)
					_: bm.player_basic_attack(tgt)
			else:
				bm._advance_to_next_turn()

		var total_hp: float = 460000.0
		var rem_hp: float = 0.0
		for e in bm.enemies:
			if e != null and e.is_alive():
				rem_hp += e.stats.hp
		var dmg_dealt: float = total_hp - rem_hp
		var alive_allies := 0
		for a in bm.allies:
			if a != null and a.is_alive():
				alive_allies += 1
		var status := "WIN (%d acts)" % ally_actions if bm.phase == BattleManager.Phase.VICTORY else ("LOSS" if bm.phase == BattleManager.Phase.DEFEAT else "DMG %.0f / 460k (%.0f%%)" % [dmg_dealt, dmg_dealt / total_hp * 100.0])
		var mus_dmg := int(bm.unit_total_damage.get("musienko_light_devourer", 0.0)) if bm.get("unit_total_damage") != null else 0
		var sat_dmg := int(bm.unit_total_damage.get("satomi", 0.0)) if bm.get("unit_total_damage") != null else 0
		print("  [BENCH] %s -> %s | Musienko: %d | Satomi: %d | Alive: %d/4 | LD: %d" % [t.name, status, mus_dmg, sat_dmg, alive_allies, bm.get_light_devourers_count()])
		_assert_true(dmg_dealt > 10000.0 and alive_allies >= 1, "Team %s functions cleanly without errors" % t.name)
		bm.queue_free()
