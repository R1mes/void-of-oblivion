extends Node

const NaamaLD = preload("res://scripts/characters/naama_light_devourer.gd")
const MusienkoLD = preload("res://scripts/characters/musienko_light_devourer.gd")
const SatomiAbilities = preload("res://scripts/characters/satomi.gd")
const JeffLD = preload("res://scripts/characters/jeff_light_devourer.gd")
const MarinaAbilities = preload("res://scripts/characters/marina.gd")
const BattleManagerScript = preload("res://scripts/combat/battle_manager.gd")
const DamageCalculatorScript = preload("res://scripts/combat/damage_calculator.gd")
const ToughnessSystemScript = preload("res://scripts/combat/toughness_system.gd")
const BattleInfoProviderScript = preload("res://scripts/ui/battle_info_provider.gd")
const NaamaLDLordVFXScript = preload("res://scripts/ui/naama_ld_lord_vfx.gd")
const BannerRotationManagerScript = preload("res://scripts/network/banner_rotation_manager.gd")
const AutoAI = preload("res://scripts/combat/auto_battle/auto_battle_ai.gd")
const EmpyreanDotseva = preload("res://scripts/enemies/empyrean_spirit_dotseva.gd")
const JeffGreedBoss = preload("res://scripts/enemies/jeff_greed_boss.gd")
const BeelBoss = preload("res://scripts/enemies/beelzebub_devourer.gd")
const MaskedSilhouetteBoss = preload("res://scripts/enemies/masked_silhouette.gd")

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

func _make_dummy_enemy(id_name: String, hp: float = 50000.0, tgh: float = 100.0, weaknesses: Array = []) -> CombatUnit:
	var e := CombatUnit.new()
	e.setup_from_template({
		"id": id_name,
		"name": id_name,
		"element": CombatConstants.Element.ICE,
		"path": CombatConstants.Path.DESTRUCTION,
		"is_ally": false,
		"weaknesses": weaknesses,
		"stats": {"hp": hp, "atk": 800, "def": 800, "spd": 95, "crit_rate": 0.05, "crit_dmg": 0.50},
	})
	e.max_toughness = tgh
	e.toughness = tgh
	return e

func _setup_bm(eidolon: int = 0, full_ld_team: bool = true) -> Dictionary:
	var bm: BattleManager = BattleManagerScript.new()
	add_child(bm)
	var naama := NaamaLD.create_unit(eidolon)
	var mus := MusienkoLD.create_unit(0)
	var sat := SatomiAbilities.create_unit(0)
	var mar := MarinaAbilities.create_unit(0)
	if full_ld_team:
		bm.allies = [mus, sat, naama, JeffLD.create_unit(0)]
	else:
		bm.allies = [mus, naama, mar]
	var e0 := _make_dummy_enemy("dummy_0", 80000.0, 90.0, [CombatConstants.Element.WIND, CombatConstants.Element.ICE])
	var e1 := _make_dummy_enemy("dummy_1", 80000.0, 90.0, [CombatConstants.Element.ICE])
	bm.enemies = [e0, e1]
	bm.skill_points = 5
	bm.set_xaeroh(0)
	return {"bm": bm, "naama": naama, "mus": mus, "sat": sat, "mar": mar, "enemies": bm.enemies}

func _ready() -> void:
	print("=== TEST: Наама • Пожирательница света ===")
	_test_registration()
	_test_basic_skill_q_skill_e_and_talent_3ld()
	_test_ultimate_lord_and_non_ld()
	_test_talent_zero_and_break_and_traces()
	_test_eidolons_e1_e2_e4_e6()
	_test_technique_ui_and_vfx()
	_test_new_light_cones()
	_test_start_battle_spawn_and_velzebul_comparison()
	print("=== RESULT: %d passed, %d failed ===" % [_passed, _failed])
	get_tree().quit(0 if _failed == 0 else 1)

func _test_registration() -> void:
	print("[1] Registration & Factions")
	var data := CharacterRegistry.get_character("naama_light_devourer")
	_assert_true(not data.is_empty(), "Registered in CharacterRegistry")
	_assert_true(bool(data.get("is_five_star_plus", false)), "5★+ Limited rarity")
	_assert_true(int(data.get("element", -1)) == CombatConstants.Element.ICE, "Element is Ice")
	_assert_true(int(data.get("path", -1)) == CombatConstants.Path.HARMONY, "Path is Harmony")
	var factions := FactionSystem.get_unit_factions("naama_light_devourer")
	_assert_true("antimatter" in factions and "light_devourers" in factions, "In Antimatter and Light Devourers factions")
	var in_banner := false
	for c in BannerRotationManagerScript.EVENT_CHARACTERS:
		if c.get("id", "") == "naama_light_devourer":
			in_banner = true
			break
	_assert_true(in_banner, "Registered in BannerRotationManager.EVENT_CHARACTERS")

func _test_basic_skill_q_skill_e_and_talent_3ld() -> void:
	print("[2] Basic, Skill Q, Skill E, and 3+ Light Devourers Talent")
	var ctx := _setup_bm(0, true)
	var bm: BattleManager = ctx.bm
	var naama: CombatUnit = ctx.naama
	var mus: CombatUnit = ctx.mus
	var e0: CombatUnit = ctx.enemies[0]

	# Basic Attack: 15 toughness
	var t_before: float = e0.toughness
	NaamaLD.execute_basic_attack(naama, e0, bm)
	_assert_near(t_before - e0.toughness, 15.0, 0.1, "Basic Attack deals 15 toughness damage")

	# Skill Q: +20 Zero + 5 Zero (3+ LD Talent) = 25 Zero; +20% Naama BE (0.60*0.20=0.12) & +20% WE to all allies; +10% advance LD; +5 Energy to Musienko (180 max)
	bm.set_xaeroh(0)
	mus.energy = 0.0
	var mus_be_before: float = mus.get_effective_be()
	var mus_we_before: float = mus.stats.weakness_efficiency
	var mus_av_before: float = mus.action_value
	NaamaLD.execute_skill_q(naama, null, bm)
	_assert_true(bm.get_xaeroh() == 25, "Skill Q restores 20 Zero + 5 Zero (3+ LD Talent) = 25 Zero")
	_assert_near(mus.get_effective_be() - mus_be_before, 0.12, 0.002, "Skill Q grants +20% of Naama BE (+12% BE) to allies")
	_assert_near(mus.stats.weakness_efficiency - mus_we_before, 0.20, 0.001, "Skill Q grants +20% Weakness Break Efficiency")
	_assert_true(mus.action_value < mus_av_before, "Skill Q advances Light Devourers by 10%")
	_assert_near(mus.energy, 5.0, 0.1, "3+ LD Talent restores +5 Energy to highest max-energy ally (Musienko)")

	# Проверка нескладывания баффов Наамы при повторном применении Q
	var mus_be_after_q1: float = mus.get_effective_be()
	var mus_we_after_q1: float = mus.stats.weakness_efficiency
	NaamaLD.execute_skill_q(naama, null, bm)
	_assert_near(mus.get_effective_be(), mus_be_after_q1, 0.002, "Skill Q BE buff does NOT stack on recast")
	_assert_near(mus.stats.weakness_efficiency, mus_we_after_q1, 0.001, "Skill Q WE buff does NOT stack on recast")

	# Skill E: +10 Zero + 5 Zero (3+ LD) = 15 Zero; Libido on all enemies (+20% break vuln, -10% All-Type RES)
	bm.set_xaeroh(0)
	var res_before: float = DamageCalculatorScript.get_res_multiplier(mus, e0)
	var bvuln_before: float = DamageCalculatorScript.get_break_vuln_bonus(e0)
	NaamaLD.execute_skill_e(naama, null, bm)
	_assert_true(bm.get_xaeroh() == 15, "Skill E restores 10 Zero + 5 Zero (3+ LD) = 15 Zero")
	_assert_true(NaamaLD.has_libido(e0) and NaamaLD.has_libido(ctx.enemies[1]), "Skill E applies 'Неутолимое либидо' to all enemies")
	_assert_near(DamageCalculatorScript.get_break_vuln_bonus(e0) - bvuln_before, 0.20, 0.001, "Libido increases enemy Break/Superbreak DMG taken by +20%")
	_assert_near(DamageCalculatorScript.get_res_multiplier(mus, e0) - res_before, 0.10, 0.001, "Libido reduces enemy All-Type RES by 10%")
	# Проверка нескладывания Libido при повторном применении E
	NaamaLD.execute_skill_e(naama, null, bm)
	_assert_near(DamageCalculatorScript.get_break_vuln_bonus(e0) - bvuln_before, 0.20, 0.001, "Libido break vuln does NOT stack on recast")
	bm.queue_free()

func _test_ultimate_lord_and_non_ld() -> void:
	print("[3] Ultimate: 'Лорд Опустошения' (LD) & Non-LD Buff")
	var ctx := _setup_bm(0, false) # 2 LD (Musienko + Naama) + Marina (non-LD)
	var bm: BattleManager = ctx.bm
	var naama: CombatUnit = ctx.naama
	var mus: CombatUnit = ctx.mus
	var mar: CombatUnit = ctx.mar
	var e0: CombatUnit = ctx.enemies[0]

	bm.skill_points = 2
	bm.set_xaeroh(0)
	mus.action_value = 80.0
	var mus_be_before: float = mus.get_effective_be()
	NaamaLD.execute_ultimate(naama, mus, bm)
	_assert_true(bm.get_xaeroh() == 40, "Ultimate restores 40 Zero")
	_assert_true(bm.skill_points == 3, "Ultimate restores 1 SP at E0")
	_assert_near(mus.action_value, 0.0, 0.01, "Ultimate advances Light Devourer by 100%")
	_assert_true(int(mus.get_meta("naama_ld_lord_turns", 0)) == 2, "Ultimate applies 'Лорд Опустошения' for 2 turns")
	# Проверка: баффы Наамы (Q 1 х., Лорд 2 х.) НЕ сгорают в начале хода цели, а тикают строго в конце хода!
	bm.current_unit = naama
	NaamaLD.execute_skill_q(naama, null, bm)
	NaamaLD.tick_unit_turn_start(mus, bm)
	_assert_true(int(mus.get_meta("naama_ld_q_turns", 0)) == 1 and int(mus.get_meta("naama_ld_lord_turns", 0)) == 2, "Naama Q (1t) & Lord (2t) stay FULL at start of ally turn")
	NaamaLD.tick_unit_turn_end(mus, bm)
	_assert_true(int(mus.get_meta("naama_ld_q_turns", 0)) == 0 and int(mus.get_meta("naama_ld_lord_turns", 0)) == 1, "Naama Q (1->0) & Lord (2->1) tick down only at END of ally turn")
	mus.set_meta("naama_ld_lord_turns", 2)
	_assert_near(mus.get_effective_be() - mus_be_before, 0.12, 0.002, "'Лорд Опустошения' grants +20% of Naama BE (+12% BE)")

	# Verify extra 50% Superbreak triggers when Lord attacks a broken enemy
	e0.toughness = 0.0
	e0.statuses.toughness_broken = true
	var hp_before: float = e0.stats.hp
	bm.start_attack_action()
	mus.set_meta("current_hit_toughness", 30.0)
	bm.deal_damage(e0, 1000.0, mus, CombatConstants.Element.WIND, false, "Basic")
	bm.finish_attack_action()
	_assert_true(hp_before - e0.stats.hp > 1500.0, "'Лорд Опустошения' triggers additional 50% Superbreak DMG on broken target")

	# Non-LD target (Marina): +30% DMG for 2 turns, no Lord
	var mar_dmg_before: float = bm.calc_dmg(mar, e0, 1.0, 0.0, false, 0.0, 0.0, false, false).damage
	NaamaLD.execute_ultimate(naama, mar, bm)
	_assert_true(int(mar.get_meta("naama_ld_non_ld_dmg_turns", 0)) == 2, "Non-LD Ultimate target gets +30% DMG buff for 2 turns")
	_assert_true(int(mar.get_meta("naama_ld_lord_turns", 0)) == 0, "Non-LD target does not receive 'Лорд Опустошения'")
	var mar_dmg_after: float = bm.calc_dmg(mar, e0, 1.0, 0.0, false, 0.0, 0.0, false, false).damage
	_assert_true(mar_dmg_after > mar_dmg_before * 1.25, "Non-LD +30% DMG buff increases outgoing damage")
	bm.queue_free()

func _test_talent_zero_and_break_and_traces() -> void:
	print("[4] Talent (Zero spent / Break SPD) & Traces 1, 2, 3")
	var ctx := _setup_bm(0, true)
	var bm: BattleManager = ctx.bm
	var naama: CombatUnit = ctx.naama
	var mus: CombatUnit = ctx.mus
	var e0: CombatUnit = ctx.enemies[0]
	var e1: CombatUnit = ctx.enemies[1]

	# Trace 2: Battle start -> +25 Energy per other Light Devourer (3 others = 75 Energy)
	naama.energy = 0.0
	NaamaLD.apply_battle_start(naama, bm)
	_assert_near(naama.energy, 75.0, 0.1, "Trace 2: Battle start restores 75 Energy for 3 other Light Devourers")

	# Talent on Zero spent: +5 Energy to spender & Naama, +3 Zero to team
	bm.set_xaeroh(50)
	mus.energy = 10.0
	naama.energy = 10.0
	bm.spend_xaeroh(30, mus)
	_assert_true(bm.get_xaeroh() == 23, "Talent on Zero spent: 50 - 30 + 3 = 23 Zero")
	_assert_near(mus.energy, 15.0, 0.1, "Talent on Zero spent: +5 Energy to spender")
	_assert_near(naama.energy, 15.0, 0.1, "Talent on Zero spent: +5 Energy to Naama")

	# Trace 1 (attack part): AoE hitting 2 enemies with Libido restores max 5 Zero per attack
	NaamaLD.execute_skill_e(naama, null, bm)
	bm.set_xaeroh(0)
	bm.start_attack_action()
	bm.deal_damage(e0, 500.0, mus, CombatConstants.Element.WIND, false, "Skill")
	bm.deal_damage(e1, 500.0, mus, CombatConstants.Element.WIND, false, "Skill")
	bm.finish_attack_action()
	_assert_true(bm.get_xaeroh() == 5, "Trace 1: AoE attack on 2 Libido enemies restores max 5 Zero per attack")

	# Break enemy with Libido: Talent (+3 Zero, +5 En, NO SPD buff) + Trace 1 (+20 Zero once) + Trace 3 (40% Ice Break + 30% DMG)
	bm.set_xaeroh(0)
	mus.energy = 0.0
	naama.energy = 0.0
	var spd_before: float = mus.stats.get_effective_spd()
	e0.toughness = 5.0
	ToughnessSystemScript.apply_weakness_hit(mus, e0, bm, 1.0)
	_assert_true(bm.get_xaeroh() == 23, "Break on Libido enemy grants +3 (Talent) + 20 (Trace 1) = 23 Zero")
	_assert_near(mus.stats.get_effective_spd(), spd_before, 0.1, "Talent SPD buff removed (no +30% SPD on break)")
	_assert_true(int(mus.get_meta("naama_ld_trace3_dmg_turns", 0)) == 2, "Trace 3 grants +30% DMG for 2 turns to LD breaker")

	# Second break without recasting Skill E at E0: Trace 1 (+20) should NOT trigger again, only Talent (+3)
	bm.set_xaeroh(0)
	e1.toughness = 5.0
	ToughnessSystemScript.apply_weakness_hit(naama, e1, bm, 1.0)
	_assert_true(bm.get_xaeroh() == 3, "Trace 1 (+20 Zero) triggers only once per Skill E cast at E0")
	bm.queue_free()

func _test_eidolons_e1_e2_e4_e6() -> void:
	print("[5] Eidolons E1, E2, E4, E6")
	var ctx := _setup_bm(6, true)
	var bm: BattleManager = ctx.bm
	var naama: CombatUnit = ctx.naama
	var mus: CombatUnit = ctx.mus
	var e0: CombatUnit = ctx.enemies[0]

	# E4 + E6 at battle start
	NaamaLD.apply_battle_start(naama, bm)
	_assert_true(NaamaLD.has_libido(e0) and bool(e0.get_meta("naama_ld_libido_permanent", false)), "E4 + E2: Auto Skill E at battle start applies permanent Libido")
	_assert_near(naama.energy, naama.max_energy, 0.1, "E6: Battle start restores 100% Energy to Naama")
	_assert_near(mus.energy, mus.max_energy, 0.1, "E6: Battle start restores 100% Energy to all Light Devourers")
	_assert_near(mus.action_value, 0.0, 0.01, "E6: Battle start advances all Light Devourers by 100%")

	# E1 + E6 Ultimate
	bm.skill_points = 1
	NaamaLD.execute_ultimate(naama, mus, bm)
	_assert_true(bm.skill_points == 3, "E1: Ultimate restores 2 SP total")
	_assert_true(int(mus.get_meta("naama_ld_e1_turns", 0)) == 3, "E1: Grants +50% DMG & +30% Break DMG for 3 turns")
	_assert_near(float(mus.get_meta("naama_ld_lord_sb_mult", 0.0)), 1.00, 0.001, "E6: 'Лорд Опустошения' Superbreak multiplier upgraded to 100%")

	# E2: Skill Q restores +30% Energy (39 instead of 30) & Trace 1 refreshes on Naama turn start
	naama.energy = 0.0
	NaamaLD.execute_skill_q(naama, null, bm)
	_assert_near(naama.energy, 39.0, 0.1, "E2: Skill Q restores +30% more Energy (39)")
	naama.set_meta("naama_ld_trace1_break_ready", false)
	NaamaLD.tick_unit_turn_start(naama, bm)
	_assert_true(bool(naama.get_meta("naama_ld_trace1_break_ready", false)), "E2: Trace 1 break-Zero refreshes each Naama turn")
	bm.queue_free()

func _test_technique_ui_and_vfx() -> void:
	print("[6] Technique, BattleInfoProvider & Lord Fire VFX")
	var ctx := _setup_bm(2, true)
	var bm: BattleManager = ctx.bm
	var naama: CombatUnit = ctx.naama
	var mus: CombatUnit = ctx.mus
	var e0: CombatUnit = ctx.enemies[0]

	bm.set_xaeroh(0)
	mus.energy = 0.0
	var av_before: float = mus.action_value
	NaamaLD.apply_technique(naama, bm)
	_assert_true(bm.get_xaeroh() == 20, "Technique restores 20 Zero")
	_assert_true(mus.action_value < av_before, "Technique advances highest max-energy ally (Musienko) by 60%")
	_assert_near(mus.energy, 60.0, 0.1, "Technique restores 60 Energy to Light Devourer highest max-energy ally")

	NaamaLD.execute_skill_e(naama, null, bm)
	NaamaLD.execute_ultimate(naama, mus, bm)
	var skills_txt := BattleInfoProviderScript.get_skills_text(naama)
	var buffs_txt := BattleInfoProviderScript.get_statuses_text(mus, bm.allies)
	var debuffs_txt := BattleInfoProviderScript.get_statuses_text(e0, bm.allies)
	_assert_true(skills_txt.contains("Лорд Опустошения") and skills_txt.contains("Неутолимое либидо"), "BattleInfoProvider renders Naama LD skills")
	_assert_true(buffs_txt.contains("Лорд Опустошения"), "BattleInfoProvider renders 'Лорд Опустошения' on ally")
	_assert_true(debuffs_txt.contains("Неутолимое либидо"), "BattleInfoProvider renders 'Неутолимое либидо' on enemy")

	var vfx := NaamaLDLordVFXScript.new()
	add_child(vfx)
	vfx.set_active(true)
	_assert_true(vfx.visible, "NaamaLDLordVFX activates cleanly for 'Лорд Опустошения' card aura")
	vfx.queue_free()

	# Сет Исследователя отнятого будущего (4ч): [Поддержка] работает, [Усиление] — нет
	_assert_true(bm.get_action_type(naama, "ultimate") == "support", "Naama LD ultimate type is 'support'")
	_assert_true(bm.get_action_type(mus, "ultimate") == "self_buff", "Musienko LD ultimate type is 'self_buff' (not 'support')")
	_assert_true(bm.get_action_type(ctx.sat, "ultimate") == "self_buff", "Satomi ultimate type is 'self_buff' (not 'support')")
	naama.set_meta("set_bereft_future_4", true)
	naama.energy = naama.max_energy
	bm.current_unit = naama
	bm._execute_ultimate(naama, mus)
	_assert_true(int(mus.get_meta("relic_bereft_spd_turns", 0)) == 1, "Bereft Future 4pc triggers +12% SPD on Naama LD [Поддержка] ultimate")
	mus.remove_meta("relic_bereft_spd_turns")
	mus.remove_speed_modifier(0.12, 0.0)
	mus.set_meta("set_bereft_future_4", true)
	mus.energy = mus.max_energy
	bm.current_unit = mus
	bm._execute_ultimate(mus, null)
	_assert_true(int(mus.get_meta("relic_bereft_spd_turns", 0)) == 0, "Bereft Future 4pc does NOT trigger on Musienko LD [Усиление] ultimate")
	bm.queue_free()

func _test_new_light_cones() -> void:
	print("[6.5] New Light Cones: world_destroyers_gathering, synthesis_of_sins, she_who_loves_love")
	var LightConeRegistryScript = preload("res://scripts/data/light_cone_registry.gd")
	_assert_true(not LightConeRegistryScript.get_cone("world_destroyers_gathering").is_empty(), "LC 'Собрание уничтожителей мира' registered")
	_assert_true(not LightConeRegistryScript.get_cone("synthesis_of_sins").is_empty(), "LC 'Синтез грехов' registered")
	_assert_true(not LightConeRegistryScript.get_cone("she_who_loves_love").is_empty(), "LC 'Та, кто любит любовь' registered")
	_assert_true(BannerRotationManagerScript.CONE_BANNERS.has("synthesis_of_sins"), "'Синтез грехов' in BannerRotationManager.CONE_BANNERS")
	_assert_true(BannerRotationManagerScript.CONE_BANNERS.has("she_who_loves_love"), "'Та, кто любит любовь' in BannerRotationManager.CONE_BANNERS")

	# 1. Собрание уничтожителей мира (4*): +24% CD, break -> +24% BE for 2 turns
	var bm1: BattleManager = BattleManagerScript.new()
	add_child(bm1)
	bm1.battle_mode = "test_env"
	bm1.start_battle([{"id": "musienko_light_devourer", "eidolon": 0, "light_cone": "world_destroyers_gathering"}], "musienko_light_devourer")
	var m1: CombatUnit = bm1.allies[0]
	_assert_near(m1.stats.crit_dmg, 0.74, 0.001, "WDG grants +24% Crit DMG (0.50 -> 0.74)")
	var be_pre_brk: float = m1.get_effective_be()
	var d1 := _make_dummy_enemy("wdg_dummy", 50000.0, 5.0, [CombatConstants.Element.WIND])
	bm1.enemies = [d1]
	ToughnessSystemScript.apply_weakness_hit(m1, d1, bm1, 1.0)
	_assert_near(m1.get_effective_be() - be_pre_brk, 0.24, 0.002, "WDG grants +24% BE for 2 turns on break")
	bm1.queue_free()

	# 2. Синтез грехов (5*+): +60% BE, +10 Zero on turn start, extra Wind Break DMG (20% unbroken / 50% broken, x1.25 if spent Zero)
	var bm2: BattleManager = BattleManagerScript.new()
	add_child(bm2)
	bm2.battle_mode = "test_env"
	bm2.start_battle([{"id": "musienko_light_devourer", "eidolon": 0, "light_cone": "synthesis_of_sins"}], "musienko_light_devourer")
	var m2: CombatUnit = bm2.allies[0]
	_assert_near(m2.stats.break_effect, 1.10, 0.001, "Synthesis of Sins grants +60% BE (0.50 -> 1.10)")
	var d2 := _make_dummy_enemy("sos_dummy", 100000.0, 100.0, [CombatConstants.Element.WIND])
	bm2.enemies = [d2]
	bm2.set_xaeroh(50)
	bm2.start_attack_action()
	var hp_u0: float = d2.stats.hp
	bm2.deal_damage(d2, 1000.0, m2, CombatConstants.Element.WIND, false, "Basic")
	var dmg_unbroken_nozero: float = hp_u0 - d2.stats.hp - 1000.0
	bm2.finish_attack_action()
	_assert_true(dmg_unbroken_nozero > 500.0, "Synthesis of Sins deals 20% extra Wind Break DMG on unbroken target")
	d2.toughness = 0.0
	d2.statuses.toughness_broken = true
	bm2.start_attack_action()
	bm2.spend_xaeroh(30, m2)
	var hp_b0: float = d2.stats.hp
	bm2.deal_damage(d2, 1000.0, m2, CombatConstants.Element.WIND, false, "Skill")
	var dmg_broken_zero: float = hp_b0 - d2.stats.hp - 1000.0
	bm2.finish_attack_action()
	_assert_true(dmg_broken_zero > dmg_unbroken_nozero * 2.5, "Synthesis of Sins deals 50% x 1.25 Wind Break DMG on broken target when spending Zero")
	bm2.queue_free()

	# 3. Та, кто любит любовь (5*+): +48% BE, at >=240% BE -> +10% ERR and +14% team Superbreak DMG
	var bm3: BattleManager = BattleManagerScript.new()
	add_child(bm3)
	bm3.battle_mode = "test_env"
	bm3.start_battle([
		{"id": "naama_light_devourer", "eidolon": 0, "light_cone": "she_who_loves_love"},
		{"id": "musienko_light_devourer", "eidolon": 0, "light_cone": ""},
	], "naama_light_devourer")
	var n3: CombatUnit = bm3.allies[0]
	var m3: CombatUnit = bm3.allies[1]
	_assert_near(n3.stats.break_effect, 1.08, 0.001, "She Who Loves Love grants +48% BE (0.60 -> 1.08)")
	bm3.sync_she_who_loves_love_aura()
	_assert_near(float(m3.get_meta("she_who_loves_love_sb_bonus", 0.0)), 0.0, 0.001, "SWLL aura inactive below 240% BE")
	n3.stats.break_effect += 1.40 # total 2.48 >= 2.40
	bm3.sync_she_who_loves_love_aura()
	_assert_near(float(m3.get_meta("she_who_loves_love_sb_bonus", 0.0)), 0.14, 0.001, "SWLL aura grants +14% Superbreak DMG to all allies at >=240% BE")
	n3.energy = 0.0
	bm3.gain_energy_with_err(n3, 100.0)
	_assert_near(n3.energy, 110.0, 0.1, "SWLL grants +10% ERR at >=240% BE (100 -> 110 Energy)")
	bm3.queue_free()

func _test_start_battle_spawn_and_velzebul_comparison() -> void:
	print("[7] Spawn Verification (start_battle) & Velzebul vs Naama LD 3-Boss Full Rotation Benchmark")
	var bm_chk: BattleManager = BattleManagerScript.new()
	add_child(bm_chk)
	bm_chk.battle_mode = "test_env"
	bm_chk.start_battle([
		{"id": "musienko_light_devourer", "eidolon": 0, "light_cone": ""},
		{"id": "satomi", "eidolon": 0, "light_cone": ""},
		{"id": "naama_light_devourer", "eidolon": 0, "light_cone": ""},
		{"id": "jeff_light_devourer", "eidolon": 0, "light_cone": ""},
	], "naama_light_devourer")
	_assert_true(bm_chk.allies.size() == 4 and bm_chk.allies[2].id == "naama_light_devourer", "start_battle spawns naama_light_devourer (NOT dotseva_sky_guardian)")
	_assert_true(bm_chk.get_light_devourers_count() == 4, "4/4 Light Devourers faction active with Naama LD")
	bm_chk.queue_free()

	var teams := [
		{"name": "1) Сатоми + Ленская ХН + Наама ПС + Джефф ПС", "ids": ["satomi", "lenskaya_sky_guardian", "naama_light_devourer", "jeff_light_devourer"], "tech": "naama_light_devourer", "guide": ""},
		{"name": "2) Мусиенко ПС + Сатоми + Наама ПС + Джефф ПС", "ids": ["musienko_light_devourer", "satomi", "naama_light_devourer", "jeff_light_devourer"], "tech": "naama_light_devourer", "guide": ""},
		{"name": "3) Матвей ХН + Доцева ХН + Марина ХН + Диада", "ids": ["matvey_sky_guardian", "dotseva_sky_guardian", "marina_sky_guardian", "dyad"], "tech": "matvey_sky_guardian", "guide": "matvey_sky_guardian"},
	]
	var bosses := [
		{"id": "empyrean_spirit_dotseva", "name": "Дух Эмпирейцев • Доцева"},
		{"id": "jeff_greed_boss", "name": "Джефф • Воплощение Алчности + Банда Джеффа"},
		{"id": "beelzebub_devourer", "name": "Вельзевул • Пожиратель Света"},
		{"id": "masked_silhouette_5m", "name": "Силуэт в маске (5 000 000 ХП)"},
	]
	var prev_test_mode := TeamConfig.is_test_mode_battle
	TeamConfig.is_test_mode_battle = true
	for b in bosses:
		print("  --- Босс: %s (E0, 60 действий союзников, полная ротация) ---" % b.name)
		for t in teams:
			var bm: BattleManager = BattleManagerScript.new()
			add_child(bm)
			var team_cfg: Array = []
			for cid in t.ids:
				team_cfg.append({"id": cid, "eidolon": 0, "light_cone": ""})
			bm.battle_mode = "test_env"
			bm.start_battle(team_cfg, t.tech)
			if t.guide != "" and bm.has_method("set_chosen_star_guide"):
				bm.set_chosen_star_guide(t.guide)

			var boss_u: CombatUnit
			if b.id == "empyrean_spirit_dotseva":
				boss_u = EmpyreanDotseva.create_unit(1)
				bm.enemies = [boss_u]
			elif b.id == "jeff_greed_boss":
				boss_u = JeffGreedBoss.create_unit(2)
				bm.enemies = JeffGreedBoss.build_full_gang_formation(boss_u)
			elif b.id == "masked_silhouette_5m":
				boss_u = MaskedSilhouetteBoss.create_unit()
				boss_u.stats.max_hp = 5000000.0
				boss_u.stats.hp = 5000000.0
				boss_u.set_meta("phase", 1)
				bm.enemies = [boss_u]
			else:
				boss_u = BeelBoss.create_unit(1)
				bm.enemies = [boss_u]
			bm.phase = BattleManager.Phase.RUNNING
			bm._waiting_for_player = false
			bm.current_unit = null
			if b.id == "empyrean_spirit_dotseva":
				EmpyreanDotseva.on_battle_start(boss_u, bm)
			for e in bm.enemies:
				e.action_value = 10000.0 / maxf(e.stats.get_effective_spd(), 1.0)
			bm._advance_to_next_turn()

			var total_dmg := 0.0
			var total_ults := 0
			var prev_hp := {}
			for e in bm.enemies:
				if e != null:
					prev_hp[e] = e.stats.hp

			var ally_acts := 0
			var steps := 0
			while bm.phase == BattleManager.Phase.RUNNING and steps < 1400 and ally_acts < 60:
				steps += 1
				for a in bm.allies:
					if bm.phase != BattleManager.Phase.RUNNING:
						break
					if a != null and a.is_alive() and a.max_energy > 0.0 and a.energy >= a.max_energy:
						if a.id == "satomi" and not SatomiAbilities.can_use_ultimate(a):
							continue
						if a.id == "velzebul" and int(a.get_meta("sinful_hearts", 0)) < 4:
							continue
						var u_tgt := AutoAI.pick_ultimate_target(a, bm)
						total_ults += 1
						a.spend_energy(a.max_energy)
						bm._execute_ultimate(a, u_tgt)

				if bm.phase != BattleManager.Phase.RUNNING:
					break

				if bm.can_player_act() and bm.current_unit != null and bm.current_unit.is_ally:
					ally_acts += 1
					var dec: Dictionary = AutoAI.decide_turn_action(bm.current_unit, bm)
					var act: String = String(dec.get("action", "basic"))
					var tgt: CombatUnit = dec.get("target", null)
					match act:
						"skill": bm.player_skill(tgt)
						"skill_e": bm.player_skill_e(tgt)
						"enhanced_basic": bm.player_enhanced_basic(tgt)
						_: bm.player_basic_attack(tgt)
				else:
					bm._advance_to_next_turn()

				if b.id == "jeff_greed_boss":
					# Общая шкала ХП: считаем урон только по главному боссу чтобы не умножать на 5
					var old_h: float = float(prev_hp.get(boss_u, boss_u.stats.max_hp))
					if boss_u.stats.hp < old_h:
						total_dmg += (old_h - boss_u.stats.hp)
					prev_hp[boss_u] = boss_u.stats.hp
				else:
					for e in bm.enemies:
						if e == null:
							continue
						var old_h: float = float(prev_hp.get(e, e.stats.max_hp))
						if e.stats.hp < old_h:
							total_dmg += (old_h - e.stats.hp)
						prev_hp[e] = e.stats.hp

			var alive_a := 0
			for a in bm.allies:
				if a != null and a.is_alive():
					alive_a += 1
			var res_str := "WIN (%d acts)" % ally_acts if bm.phase == BattleManager.Phase.VICTORY else ("DEFEAT (%d acts)" % ally_acts if bm.phase == BattleManager.Phase.DEFEAT else "P%d (%d acts, HP %.0f/%.0f)" % [int(boss_u.get_meta("phase", 1)), ally_acts, boss_u.stats.hp, boss_u.stats.max_hp])
			print("    %s -> %s | TotalDMG: %d | Ults: %d | Alive: %d/4" % [t.name, res_str, int(total_dmg), total_ults, alive_a])
			bm.queue_free()
	TeamConfig.is_test_mode_battle = prev_test_mode
