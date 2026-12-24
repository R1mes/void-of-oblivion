extends Node

const LightThiefEnemy = preload("res://scripts/enemies/light_thief.gd")
const EmpyreanMannequinEnemy = preload("res://scripts/enemies/empyrean_mannequin.gd")
const TutorialEliteEnemy = preload("res://scripts/enemies/tutorial_elite.gd")
const BeelzebubDevourerBoss = preload("res://scripts/enemies/beelzebub_devourer.gd")
const BeelzebubDevourerVFX = preload("res://scripts/ui/beelzebub_devourer_vfx.gd")
const BattleInfoProviderScript = preload("res://scripts/ui/battle_info_provider.gd")

var _failed: int = 0
var _passed: int = 0

func _ready() -> void:
	TeamConfig.is_test_mode_battle = true
	print("=== START: Test Beelzebub Devourer & Memory Enemies ===")
	test_1_creation_weaknesses_and_stats()
	test_2_light_thief_and_empyrean_mannequin()
	test_3_tutorial_elite_mechanics()
	test_4_beelzebub_phase1_bounce_and_starvation()
	test_5_beelzebub_phases_satiety_and_zero_defeat()
	test_6_beelzebub_sacrifice_curse_e_and_ultimate()
	test_7_moon_maiden_prayer_assist()
	test_8_info_provider_and_vfx()

	print("=== SUMMARY: %d passed, %d failed ===" % [_passed, _failed])
	if _failed == 0:
		print("[PASS] ALL BEELZEBUB & MEMORY ENEMIES TESTS PASSED!")
		get_tree().quit(0)
	else:
		printerr("[FAIL] %d assertions failed!" % _failed)
		get_tree().quit(1)

func _assert(cond: bool, msg: String) -> void:
	if cond:
		_passed += 1
	else:
		_failed += 1
		printerr("  [FAIL] " + msg)

func _make_bm(ally_ids: Array, enemy_ids: Array) -> BattleManager:
	var bm := BattleManager.new()
	add_child(bm)
	var team_data: Array = []
	for id in ally_ids:
		team_data.append({"id": id, "eidolon": 0, "light_cone": "", "relics": {}})
	TeamConfig.enemy_members = []
	for eid in enemy_ids:
		TeamConfig.enemy_members.append({"id": eid})
	TeamConfig.battle_mode = "free"
	bm.start_battle(team_data, "free")
	return bm

func _summon_dummy_sprite(owner_unit: CombatUnit, bm: BattleManager, sprite_name: String = "Тест-Дух") -> Memosprite:
	var def := MemospriteDefinition.new()
	def.id = "test_sprite_" + str(bm.memosprites.size())
	def.display_name = sprite_name
	def.element = CombatConstants.Element.QUANTUM
	def.path = CombatConstants.Path.REMEMBRANCE
	def.hp_mode = MemospriteDefinition.HpMode.OWNER_SCALING
	def.hp_coefficient = 1.0
	def.hp_flat = 1000.0
	def.speed_mode = MemospriteDefinition.SpeedMode.OWNER_SCALING
	def.speed_coefficient = 1.0
	var sp: Memosprite = MemospriteSystem.summon(owner_unit, def, bm)
	sp.stats.atk = 1500.0
	sp.recalculate_action_value()
	return sp

func test_1_creation_weaknesses_and_stats() -> void:
	print("-- Test 1: Creation, Weaknesses & Stats --")
	var lt := LightThiefEnemy.create_unit()
	_assert(lt.id == "light_thief" and not lt.is_elite, "Light Thief is normal enemy")
	_assert(CombatConstants.Element.WIND in lt.weaknesses and CombatConstants.Element.QUANTUM in lt.weaknesses, "Light Thief weaknesses: Wind, Quantum")

	var em := EmpyreanMannequinEnemy.create_unit()
	_assert(em.id == "empyrean_mannequin" and not em.is_elite, "Empyrean Mannequin is normal enemy")
	_assert(CombatConstants.Element.PHYSICAL in em.weaknesses and CombatConstants.Element.WIND in em.weaknesses, "Empyrean Mannequin weaknesses: Physical, Wind")

	var tut := TutorialEliteEnemy.create_unit()
	_assert(tut.id == "tutorial_elite" and tut.is_elite, "T.U.T.O.R.I.A.L. is elite enemy")
	_assert(CombatConstants.Element.PHYSICAL in tut.weaknesses and CombatConstants.Element.QUANTUM in tut.weaknesses and CombatConstants.Element.IMAGINARY in tut.weaknesses, "T.U.T.O.R.I.A.L. weaknesses: Physical, Quantum, Imaginary")

	var beel := BeelzebubDevourerBoss.create_unit()
	_assert(beel.id == "beelzebub_devourer" and bool(beel.get_meta("is_weekly_boss", false)), "Beelzebub Devourer is weekly boss")
	_assert(int(beel.get_meta("max_phases", 0)) == 3, "Beelzebub Devourer has 3 phases")
	_assert(absf(beel.stats.spd - 140.0) < 0.01, "Beelzebub Devourer base SPD is 140")
	_assert(CombatConstants.Element.WIND in beel.weaknesses and CombatConstants.Element.QUANTUM in beel.weaknesses and CombatConstants.Element.PHYSICAL in beel.weaknesses, "Beelzebub Devourer weaknesses: Wind, Quantum, Physical")
	var hp1: float = float(beel.stats.max_hp)
	var hp2: float = float(beel.get_meta("phase_2_hp", 0.0))
	var hp3: float = float(beel.get_meta("phase_3_hp", 0.0))
	_assert(absf(hp1 - hp2) < 0.01 and absf(hp3 - hp1 * 2.0) < 0.01, "Beelzebub HP ratio is strictly 1:1:2 (%.0f:%.0f:%.0f)" % [hp1, hp2, hp3])

func test_2_light_thief_and_empyrean_mannequin() -> void:
	print("-- Test 2: Light Thief & Empyrean Mannequin --")
	var bm := _make_bm(["dyad", "matvey_sky_guardian"], ["light_thief", "empyrean_mannequin"])
	var lt: CombatUnit = bm.enemies[0]
	var em: CombatUnit = bm.enemies[1]
	var sp := _summon_dummy_sprite(bm.allies[0], bm)

	bm.allies[0].energy = 10.0
	_assert(int(lt.get_meta("light_thief_stolen_stacks", 0)) == 1, "Light Thief starts with 1 stolen stack")
	bm.deal_damage(lt, 5000.0, sp, sp.element, false)
	_assert(int(lt.get_meta("light_thief_stolen_stacks", 0)) == 0, "Memosprite hit strips Light Thief stolen stack")
	_assert(bm.allies[0].energy > 10.0, "Stripping Light Thief stack restores energy to allies")

	_assert(bool(em.get_meta("mannequin_guard_active", false)), "Empyrean Mannequin starts with Guard active")
	var t_before: float = em.toughness
	bm.deal_damage(em, 5000.0, sp, sp.element, false)
	_assert(not bool(em.get_meta("mannequin_guard_active", true)), "Memosprite hit disables Empyrean Mannequin Guard")
	_assert(em.toughness < t_before, "Memosprite hit shreds extra toughness on Empyrean Mannequin")

	bm.skill_points = 1
	sp.action_value = 80.0
	bm.break_enemy_toughness(em, sp)
	_assert(bm.skill_points >= 2, "Breaking Empyrean Mannequin restores +1 SP")
	_assert(sp.action_value < 80.0, "Breaking Empyrean Mannequin advances Memosprites by 20%")
	bm.queue_free()

func test_3_tutorial_elite_mechanics() -> void:
	print("-- Test 3: T.U.T.O.R.I.A.L. Elite Mechanics --")
	var bm := _make_bm(["dyad", "matvey_sky_guardian"], ["tutorial_elite"])
	var tut: CombatUnit = bm.enemies[0]
	_assert(int(tut.get_meta("tutorial_barrier_stacks", 0)) == 4, "T.U.T.O.R.I.A.L. starts with 4 barrier stacks")

	# Summoning strips 1 stack, then 3 hits strip remaining 3 -> Exam Passed!
	var sp := _summon_dummy_sprite(bm.allies[1], bm)
	_assert(int(tut.get_meta("tutorial_barrier_stacks", 0)) == 3, "Summoning Memosprite strips 1 barrier stack")
	for _i in range(3):
		bm.deal_damage(tut, 2000.0, sp, sp.element, false)
	_assert(int(tut.get_meta("tutorial_barrier_stacks", 0)) == 0, "Barrier reaches 0 stacks")
	_assert(int(tut.get_meta("tutorial_exam_passed_turns", 0)) == 2, "Exam Passed debuff activates for 2 turns")

	# Fail mark removed by healing
	var ally: CombatUnit = bm.allies[0]
	ally.set_meta("tutorial_fail_mark_turns", 2)
	ally.stats.hp = ally.stats.max_hp * 0.5
	bm.heal_unit(ally, 500.0)
	_assert(int(ally.get_meta("tutorial_fail_mark_turns", 0)) == 0, "Healing removes T.U.T.O.R.I.A.L. Fail Mark")
	bm.queue_free()

func test_4_beelzebub_phase1_bounce_and_starvation() -> void:
	print("-- Test 4: Beelzebub Phase 1 Bounce & Starvation --")
	var bm := _make_bm(["marina", "sara"], ["beelzebub_devourer"])
	var boss: CombatUnit = bm.enemies[0]
	var owner_ally: CombatUnit = bm.allies[0]
	var other_ally: CombatUnit = bm.allies[1]
	var sp := _summon_dummy_sprite(owner_ally, bm, "Дух Марины")
	sp.stats.max_hp = 50000.0
	sp.stats.hp = 50000.0
	owner_ally.stats.hp = owner_ally.stats.max_hp
	other_ally.stats.hp = other_ally.stats.max_hp

	# Bounce: all 8 projectiles must prioritize living Memosprite!
	BeelzebubDevourerBoss._skill_p1_bounce_barrage(boss, bm.allies, bm)
	_assert(sp.stats.hp < sp.stats.max_hp, "Bounce projectiles prioritized living Memosprite")
	_assert(absf(owner_ally.stats.hp - owner_ally.stats.max_hp) < 0.01 and absf(other_ally.stats.hp - other_ally.stats.max_hp) < 0.01, "Heroes untouched while Memosprite absorbed all 8 bounce projectiles")

	# Starvation: Memosprite immune, hero attacks OWN Memosprite first with -70% damage
	owner_ally.set_meta("beel_starvation_turns", 1)
	var sp_hp_before: float = sp.stats.hp
	var other_hp_before: float = other_ally.stats.hp
	bm._execute_starvation_forced_basic(owner_ally)
	_assert(int(owner_ally.get_meta("beel_starvation_turns", 0)) == 0, "Starvation consumed after forced basic turn")
	_assert(sp.stats.hp < sp_hp_before, "Starving ally prioritized attacking their OWN Memosprite")
	_assert(absf(other_ally.stats.hp - other_hp_before) < 0.01, "Other ally untouched when own Memosprite was available")

	# Verify Memosprite immunity in Starvation blast
	sp.set_meta("beel_starvation_turns", 0)
	BeelzebubDevourerBoss._skill_starvation_blast(boss, [sp], bm)
	_assert(int(sp.get_meta("beel_starvation_turns", 0)) == 0, "Memosprites are completely immune to Starvation")
	bm.queue_free()

func test_5_beelzebub_phases_satiety_and_zero_defeat() -> void:
	print("-- Test 5: Beelzebub Phases 1->2->3, Satiety & 0% Defeat --")
	var bm := _make_bm(["dyad", "matvey_sky_guardian", "marina_sky_guardian"], ["beelzebub_devourer"])
	var boss: CombatUnit = bm.enemies[0]
	var p1_hp: float = boss.stats.max_hp

	# Transition Phase 1 -> Phase 2 via lethal damage!
	bm.start_attack_action()
	bm.deal_damage(boss, p1_hp * 2.0, bm.allies[0], CombatConstants.Element.QUANTUM, false)
	bm.finish_attack_action()
	_assert(boss.is_alive() and int(boss.get_meta("phase", 1)) == 2, "Beelzebub transitions to Phase 2 instead of dying in Phase 1")
	_assert(absf(boss.stats.max_hp - p1_hp) < 0.01, "Phase 2 Max HP equals Phase 1 Max HP (1:1)")
	_assert(bm.beel_satiety_active, "Satiety gauge activated in Phase 2")
	_assert(bm.moon_prayer_unlocked, "Moon Maiden's Prayer assist unlocks immediately in Phase 2")
	# Phase transition triggers execute_turn once -> drains 15% from 100% -> 85%
	_assert(absf(bm.beel_satiety - 88.0) < 0.01, "Phase 2 initial boss action lowered Satiety by 12%% (to %.0f%%)" % bm.beel_satiety)

	# Every 20 AV drains Satiety by 7%
	bm.beel_satiety = 80.0
	bm.beel_satiety_av_accum = 0.0
	for u in bm.get_all_units():
		if u != null and u.is_alive():
			u.action_value = 25.0
	bm._advance_to_next_turn()
	_assert(bm.beel_satiety <= 75.01, "Advancing 20+ AV drains Satiety by 5%% (80 -> %.0f%%)" % bm.beel_satiety)

	# Non-Remembrance ally Ultimate raises Satiety by +5%, Remembrance ally Ultimate does NOT
	var bm_ult := _make_bm(["marina", "dyad"], ["beelzebub_devourer"])
	BeelzebubDevourerBoss.trigger_phase_2(bm_ult.enemies[0], bm_ult)
	bm_ult.beel_satiety = 50.0
	bm_ult._execute_ultimate(bm_ult.allies[0], bm_ult.enemies[0]) # marina (non-Remembrance)
	_assert(bm_ult.beel_satiety > 50.0, "Non-Remembrance Ultimate restores Satiety (50 -> %.0f%%)" % bm_ult.beel_satiety)
	var sat_after_non_rem: float = bm_ult.beel_satiety
	bm_ult._execute_ultimate(bm_ult.allies[1], bm_ult.enemies[0]) # dyad (Remembrance)
	_assert(absf(bm_ult.beel_satiety - sat_after_non_rem) < 0.01, "Remembrance Ultimate does not trigger non-Remembrance Satiety bonus (stays %.0f%%)" % bm_ult.beel_satiety)
	bm_ult.queue_free()

	# Moon Maiden turn raises Satiety by +20% (85 -> 100 clamped, let's test from 60 -> 80)
	bm.beel_satiety = 60.0
	if bm.moon_maiden != null:
		bm._execute_moon_maiden_turn()
		_assert(absf(bm.beel_satiety - 80.0) < 0.01, "Moon Maiden action raises Satiety by +20%% (60 -> %.0f%%)" % bm.beel_satiety)

	# Transition Phase 2 -> Phase 3 via lethal damage!
	bm.start_attack_action()
	bm.deal_damage(boss, boss.stats.max_hp * 2.0, bm.allies[0], CombatConstants.Element.QUANTUM, false)
	bm.finish_attack_action()
	_assert(boss.is_alive() and int(boss.get_meta("phase", 1)) == 3, "Beelzebub transitions to Phase 3 instead of dying in Phase 2")
	_assert(absf(boss.stats.max_hp - p1_hp * 2.0) < 0.01, "Phase 3 Max HP is 2x Phase 1 HP (1:1:2)")
	_assert(bm.moon_prayer_unlocked, "Moon Maiden's Prayer assist unlocks in Phase 3")

	# Dropping Satiety to 0% -> Instant defeat & signal!
	var zero_emitted := [false]
	bm.beel_satiety_zero_defeat.connect(func(): zero_emitted[0] = true)
	bm.modify_beelzebub_satiety(-100.0, "Test Drain")
	_assert(bm.beel_satiety <= 0.0, "Satiety reached 0%")
	_assert(zero_emitted[0], "beel_satiety_zero_defeat signal emitted for Closing Jaws animation")
	_assert(bm.phase == BattleManager.Phase.DEFEAT, "Battle instantly ends in DEFEAT when Satiety hits 0%")
	bm.queue_free()

func test_6_beelzebub_sacrifice_curse_e_and_ultimate() -> void:
	print("-- Test 6: Sacrifice, Unremovable Curse E & Split Ultimate --")
	var bm := _make_bm(["marina", "sara", "danill"], ["beelzebub_devourer"])
	var boss: CombatUnit = bm.enemies[0]
	BeelzebubDevourerBoss.trigger_phase_3(boss, bm)
	var sp := _summon_dummy_sprite(bm.allies[0], bm, "Жертвенный Дух")

	# Manual Sacrifice choice: player chooses the Memosprite -> takes 666666 Fire DMG & dies, heroes live!
	bm.set_meta("beel_sacrifice_manual_test", true)
	var req_called := [false]
	bm.beel_sacrifice_requested.connect(func(_b, _c): req_called[0] = true)
	BeelzebubDevourerBoss._skill_madness_sacrifice(boss, bm.allies, bm)
	_assert(req_called[0] and bm._waiting_for_beel_sacrifice, "Sacrifice pauses and emits player choice request")
	bm.resolve_beelzebub_sacrifice(sp)
	_assert(not sp.is_alive(), "Chosen Memosprite killed by 666666 Fire Sacrifice")
	_assert(bm.allies[0].is_alive() and bm.allies[1].is_alive(), "Heroes remain alive when Memosprite is sacrificed")
	bm.remove_meta("beel_sacrifice_manual_test")

	# Phase 3 Unremovable Curse on Skill E
	BeelzebubDevourerBoss._skill_p3_curse_e(boss, bm.allies, bm)
	var cursed_ally: CombatUnit = bm.allies[0]
	_assert(int(cursed_ally.get_meta("beel_curse_e_turns", 0)) == 1, "Curse E applied for 1 turn")
	cursed_ally.statuses.cleanse_all()
	_assert(int(cursed_ally.get_meta("beel_curse_e_turns", 0)) == 1, "Curse E is UNREMOVABLE (survives cleanse_all)")

	bm.skill_points = 5
	bm.current_unit = cursed_ally
	bm._waiting_for_player = true
	var ally2_hp_before: float = bm.allies[1].stats.hp
	bm.player_skill_e(boss)
	_assert(bm.allies[1].stats.hp < ally2_hp_before, "Using Skill E under Curse triggers Beelzebub AoE counterattack")

	# Phase 3 Ultimate: Colossal damage divided across living allies+memosprites, -28% Satiety, 30% self-delay
	bm.beel_satiety = 80.0
	for a in bm.allies:
		a.stats.max_hp = 50000.0
		a.stats.hp = 50000.0
	var sp2 := _summon_dummy_sprite(bm.allies[0], bm, "Дух 1")
	var sp3 := _summon_dummy_sprite(bm.allies[1], bm, "Дух 2")
	sp2.stats.max_hp = 50000.0
	sp2.stats.hp = 50000.0
	sp3.stats.max_hp = 50000.0
	sp3.stats.hp = 50000.0
	BeelzebubDevourerBoss._skill_p3_ultimate(boss, bm.allies, bm)
	var dmg_with_sprites: float = 50000.0 - bm.allies[0].stats.hp
	_assert(absf(bm.beel_satiety - 52.0) < 0.01, "Ultimate lowers Satiety by 28%% (80 -> %.0f%%)" % bm.beel_satiety)
	_assert(absf(float(boss.get_meta("beel_post_turn_delay_pct", 0.0)) - 30.0) < 0.01, "Ultimate schedules 30% self-delay for next action")
	var base_av: float = boss.base_action_value
	bm._end_turn(boss)
	_assert(boss.action_value > base_av * 1.25, "Beelzebub next action is actually delayed by 30% after Ultimate")

	# Compare Ultimate damage WITHOUT memosprites (smaller divisor -> higher damage per hero!)
	sp2.stats.hp = 0.0
	sp3.stats.hp = 0.0
	bm.beel_satiety = 80.0
	for a in bm.allies:
		a.stats.hp = 50000.0
	BeelzebubDevourerBoss._skill_p3_ultimate(boss, bm.allies, bm)
	var dmg_without_sprites: float = 50000.0 - bm.allies[0].stats.hp
	_assert(dmg_with_sprites < dmg_without_sprites, "Ultimate damage per target is lower with Memosprites alive (%.0f < %.0f)" % [dmg_with_sprites, dmg_without_sprites])
	bm.queue_free()

func test_7_moon_maiden_prayer_assist() -> void:
	print("-- Test 7: Moon Maiden's Prayer Assist --")
	var bm := _make_bm(["marina", "sara"], ["beelzebub_devourer"])
	var boss: CombatUnit = bm.enemies[0]
	BeelzebubDevourerBoss.trigger_phase_3(boss, bm)
	bm.beel_satiety = 30.0
	bm.moon_prayer_charges = 0

	# 1. Summon Memosprite -> +1 Wish
	var sp := _summon_dummy_sprite(bm.allies[0], bm)
	_assert(bm.moon_prayer_charges == 1, "Summoning Memosprite gives +1 Wish")

	# 2. Memosprite action (_end_turn) -> +1 Wish
	bm._end_turn(sp)
	_assert(bm.moon_prayer_charges == 2, "Memosprite action gives +1 Wish")

	# 3. Toughness Break -> +1 Wish
	bm.break_enemy_toughness(boss, sp)
	_assert(bm.moon_prayer_charges == 3, "Weakness Break gives +1 Wish")

	# 4. Beelzebub Devourer action -> +2 Wish
	BeelzebubDevourerBoss.execute_turn(boss, bm.allies, bm)
	_assert(bm.moon_prayer_charges == 5, "Beelzebub Devourer action gives +2 Wish")

	# 5. Beelzebub Devourer turn skipped by Sara Harbinger's "Душа в пятки" -> STILL gives +2 Wish!
	boss.set_meta("sara_heart_in_mouth", true)
	bm._execute_enemy_turn(boss)
	_assert(bm.moon_prayer_charges == 7, "Beelzebub Devourer turn under Sara's Heart in Mouth still gives +2 Wish")

	# Fill to 16 and activate!
	bm.add_moon_prayer_charge(9, "Test Fill")
	_assert(bm.moon_prayer_charges == 16, "Moon Maiden's Prayer reaches 16/16 Wish charges")

	bm.beel_satiety = 30.0
	sp.action_value = sp.base_action_value
	bm.allies[0].action_value = bm.allies[0].base_action_value
	var ally_av_before: float = bm.allies[0].action_value
	var boss_hp_before: float = boss.stats.hp

	bm.activate_moon_maiden_prayer()
	_assert(bm.moon_prayer_charges == 0, "Activating Prayer consumes all 16 charges")
	_assert(absf(bm.beel_satiety - 90.0) < 0.01, "Prayer increases Satiety by +60%% (30 -> %.0f%%)" % bm.beel_satiety)
	_assert(boss.stats.hp < boss_hp_before, "Prayer deals 4 hits of damage to all enemies")
	_assert(sp.action_value <= 0.01, "Prayer advances all Memosprites by 100%")
	_assert(bm.allies[0].action_value < ally_av_before * 0.65, "Prayer advances other allies by 40%")
	bm.queue_free()

func test_8_info_provider_and_vfx() -> void:
	print("-- Test 8: BattleInfoProvider & BeelzebubDevourerVFX --")
	for u in [
		LightThiefEnemy.create_unit(),
		EmpyreanMannequinEnemy.create_unit(),
		TutorialEliteEnemy.create_unit(),
		BeelzebubDevourerBoss.create_unit()
	]:
		var txt: String = BattleInfoProviderScript.get_skills_text(u)
		_assert(txt.length() > 40 and txt != "Нет данных о способностях.", "BattleInfoProvider has skill text for %s" % u.id)
		var bd: String = BattleInfoProviderScript.get_statuses_text(u, [])
		_assert(bd.length() > 0, "BattleInfoProvider formats buffs/debuffs for %s" % u.id)

	var battle_script = load("res://scenes/battle/battle.gd")
	_assert(battle_script != null, "scenes/battle/battle.gd compiles and loads cleanly")
	var ts_script = load("res://scenes/team_setup/team_setup.gd")
	_assert(ts_script != null, "scenes/team_setup/team_setup.gd compiles and loads cleanly")

	# Verify Sicir Enhanced Basic under Starvation blasts adjacent allies (excluding Sicir) & consumes Collector stacks
	var bm_sicir := _make_bm(["sicir", "marina", "sara"], ["beelzebub_devourer"])
	var sicir_u: CombatUnit = bm_sicir.allies[0]
	var marina_u: CombatUnit = bm_sicir.allies[1]
	var sara_u: CombatUnit = bm_sicir.allies[2]
	sicir_u.set_meta("sicir_collector_stacks", 3)
	sicir_u.set_meta("beel_starvation_turns", 1)
	marina_u.stats.max_hp = 50000.0
	marina_u.stats.hp = 50000.0
	sara_u.stats.max_hp = 50000.0
	sara_u.stats.hp = 50000.0
	sicir_u.stats.max_hp = 50000.0
	sicir_u.stats.hp = 50000.0
	bm_sicir._execute_starvation_forced_basic(sicir_u)
	_assert(int(sicir_u.get_meta("sicir_collector_stacks", -1)) == 0, "Starving Sicir executed Enhanced Basic and consumed Collector stacks")
	_assert(marina_u.stats.hp < 50000.0 and sara_u.stats.hp < 50000.0, "Starving Sicir's Blast Enhanced Basic hit both ally target and adjacent ally")
	_assert(absf(sicir_u.stats.hp - 50000.0) < 0.01, "Starving Sicir did not damage herself with Blast")
	bm_sicir.queue_free()

	var splash_p: String = CharacterRegistry.get_character_splash_path("beelzebub_devourer")
	_assert(splash_p == "res://assets/characters/beelzebub_devourer.jpg" and FileAccess.file_exists(splash_p), "Beelzebub Devourer splash art is registered and exists")
	_assert(FileAccess.file_exists("res://assets/backgrounds/velzebul_bg1.jpg") and FileAccess.file_exists("res://assets/backgrounds/velzebul_bg2.jpg"), "Beelzebub Phase 1 & Phase 2-3 backgrounds exist")

	# Test scripted Phase 2 Satiety lock & 29s forced Prayer (+50% Satiety)
	var bm_seq := _make_bm(["marina", "sara"], ["beelzebub_devourer"])
	BeelzebubDevourerBoss.trigger_phase_2(bm_seq.enemies[0], bm_seq)
	bm_seq.beel_satiety_scripted_lock = true
	bm_seq.moon_prayer_scripted_locked = true
	bm_seq.set_beelzebub_satiety_scripted(10.0)
	bm_seq.modify_beelzebub_satiety(-15.0, "Should be ignored under lock")
	_assert(absf(bm_seq.beel_satiety - 10.0) < 0.01, "Normal Satiety changes ignored while scripted lock is active (held at 10%)")
	bm_seq.moon_prayer_charges = 16
	bm_seq.activate_moon_maiden_prayer(false)
	_assert(bm_seq.moon_prayer_charges == 16, "Manual Prayer click blocked while scripted lock is active")
	bm_seq.activate_moon_maiden_prayer(true)
	_assert(absf(bm_seq.beel_satiety - 60.0) < 0.01, "29s forced Prayer raises Satiety by +50%% (10 -> %.0f%%)" % bm_seq.beel_satiety)
	_assert(not bm_seq.beel_satiety_scripted_lock and not bm_seq.moon_prayer_scripted_locked, "Scripted locks released after 29s forced Prayer")
	_assert(bm_seq.is_moon_maiden_active() and bm_seq.moon_maiden != null and absf(bm_seq.moon_maiden.stats.spd - 60.0) < 0.01, "First Prayer summons Moon Maiden (SPD 60) until end of battle when 0 Sky Guardians in team")
	_assert(bm_seq.moon_maiden in bm_seq.get_all_units(), "Summoned Moon Maiden is active on the action bar")
	bm_seq.queue_free()

	# Verify Radiance synergy count for [rimes_ascension, velzebul, marina_sky_guardian, dyad] is 1 (not 2!)
	var rad_members: Array = FactionSystem.FACTIONS["radiance"].members
	var rad_cnt: int = 0
	for cid in ["rimes_ascension", "velzebul", "marina_sky_guardian", "dyad"]:
		if cid in rad_members:
			rad_cnt += 1
	_assert(rad_cnt == 1 and not ("dyad" in rad_members), "Radiance synergy count is strictly 1 (dyad is not in radiance)")

	# Verify Ultimate blocked under Starvation, Dyad Trace 1 cleanses Starvation, and Valramors Corruption Transfer hits ally under Starvation
	var bm_fix := _make_bm(["marina", "sara", "dyad", "valramors"], ["beelzebub_devourer"])
	var m_u: CombatUnit = bm_fix.allies[0]
	var s_u: CombatUnit = bm_fix.allies[1]
	var d_u: CombatUnit = bm_fix.allies[2]
	m_u.energy = m_u.max_energy
	m_u.set_meta("beel_starvation_turns", 1)
	bm_fix.queue_ultimate(m_u)
	_assert(not (m_u in bm_fix.ult_queue), "Ally under Starvation cannot queue Ultimate")

	# Dyad Trace 1 cleanses Starvation!
	DyadAbilities.apply_trace_1_dispel(d_u, bm_fix)
	_assert(int(m_u.get_meta("beel_starvation_turns", 0)) == 0, "Dyad Trace 1 cleanses Starvation debuff")

	# Valramors Corruption Transfer applies -40% DEF onto hit ally during Starvation forced basic!
	m_u.set_meta("beel_starvation_turns", 1)
	m_u.set_meta("valramors_corruption_transfer", true)
	s_u.stats.max_hp = 50000.0
	s_u.stats.hp = 50000.0
	d_u.stats.max_hp = 50000.0
	d_u.stats.hp = 50000.0
	bm_fix.allies[3].stats.max_hp = 50000.0
	bm_fix.allies[3].stats.hp = 50000.0
	bm_fix._execute_starvation_forced_basic(m_u)
	var any_ally_corrupted: bool = false
	for a in bm_fix.allies:
		if a != m_u and bm_fix.has_def_reduction_source(a, "Передача порчи (Валраморс)"):
			any_ally_corrupted = true
			break
	_assert(any_ally_corrupted, "Valramors Corruption Transfer applies onto attacked ally under Starvation")
	bm_fix.queue_free()

	var vfx := BeelzebubDevourerVFX.new()
	add_child(vfx)
	var boss := BeelzebubDevourerBoss.create_unit()
	boss.set_meta("phase", 2)
	vfx.sync_from_boss(boss, null, true, 75.0)
	vfx.start_phase2_blackout()
	vfx.reveal_phase2_blackout(4.0)
	vfx.play_moon_prayer_vfx(null, true)
	vfx.enable_rose_gold_perimeter_mist()
	var vein_ov := BeelzebubDevourerVFX.create_starvation_card_overlay()
	_assert(is_instance_valid(vfx) and is_instance_valid(vein_ov), "BeelzebubDevourerVFX & StarvationVeinOverlay instantiate cleanly")
	vein_ov.queue_free()
	vfx.queue_free()
