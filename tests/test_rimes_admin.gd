extends Node

const RimesAdminAbilities = preload("res://scripts/characters/rimes_admin.gd")
const MatveyAdminAbilities = preload("res://scripts/characters/matvey_admin.gd")
const BattleInfoProvider = preload("res://scripts/ui/battle_info_provider.gd")

var _failed: int = 0

func _ready() -> void:
	TeamConfig.save_path = "user://_tmp_test_rimes_admin.json"
	print("=== TEST RIMES ADMIN START ===")
	_test_creation_factions_and_trace2()
	_test_basic_skill_q_and_technique()
	_test_backup_copy_summon_and_stats()
	_test_talent_reserve_and_trace1_trace3()
	_test_original_revive_e4_e6()
	_test_ultimate_and_sara_ult()
	_cleanup_save()
	if _failed == 0:
		print("[PASS] All Rimes Admin tests passed!")
		get_tree().quit(0)
	else:
		printerr("[FAIL] %d Rimes Admin assertions failed!" % _failed)
		get_tree().quit(1)

func _cleanup_save() -> void:
	if FileAccess.file_exists(TeamConfig.save_path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(TeamConfig.save_path))

func _assert_true(cond: bool, msg: String) -> void:
	if not cond:
		_failed += 1
		printerr("FAIL: " + msg)
	else:
		print("OK: " + msg)

func _make_bm(eidolon: int = 0, include_sara: bool = false) -> BattleManager:
	var bm := BattleManager.new()
	add_child(bm)
	var r := RimesAdminAbilities.create_unit(eidolon)
	var m := MatveyAdminAbilities.create_unit(0)
	bm.allies = [r, m]
	if include_sara:
		bm.allies.append(SaraAdminAbilities.create_unit(0))
	bm.enemies = []
	for i in range(2):
		var e := CombatUnit.new()
		e.setup_from_template({
			"id": "dummy_%d" % i,
			"name": "Манекен %d" % i,
			"element": CombatConstants.Element.PHYSICAL,
			"is_ally": false,
			"max_toughness": 100.0,
			"weaknesses": [CombatConstants.Element.IMAGINARY],
			"stats": {"hp": 500000.0, "atk": 500.0, "def": 500.0, "spd": 100.0, "crit_rate": 0.0, "crit_dmg": 0.5}
		})
		bm.enemies.append(e)
	bm.skill_points = 3
	RimesAdminAbilities.apply_traces(r, bm)
	MatveyAdminAbilities.apply_traces(m, bm)
	return bm

func _test_creation_factions_and_trace2() -> void:
	var bm := _make_bm(0)
	var r: CombatUnit = bm.allies[0]
	_assert_true(r.id == "rimes_admin", "ID is rimes_admin")
	_assert_true(r.element == CombatConstants.Element.IMAGINARY, "Element is IMAGINARY")
	_assert_true(r.path == CombatConstants.Path.REMEMBRANCE, "Path is REMEMBRANCE")
	_assert_true(is_equal_approx(r.max_energy, 140.0), "Max energy is 140")
	_assert_true(not bool(r.get_meta("rimes_admin_e_unlocked", true)), "Skill E locked at start")
	_assert_true("rimes_admin" in FactionSystem.FACTIONS["console"].members, "In console faction")
	_assert_true(bm.get_console_vectors() == 5, "Trace 2 grants +5 Vectors at start with 2+ Console members")
	bm.queue_free()

func _test_basic_skill_q_and_technique() -> void:
	var bm := _make_bm(2)
	var r: CombatUnit = bm.allies[0]
	var m: CombatUnit = bm.allies[1]
	RimesAdminAbilities.execute_technique(r, bm)
	_assert_true(int(m.get_meta("rimes_admin_tech_turns", 0)) == 2, "Technique grants 2-turn SPD/Binary buff")
	_assert_true(is_equal_approx(RimesAdminAbilities.get_team_binary_dmg_bonus(m), 0.12), "Technique gives +12% Binary DMG")
	var v0 := bm.get_console_vectors()
	RimesAdminAbilities.execute_basic_attack(r, bm.enemies[0], bm)
	_assert_true(bm.get_console_vectors() == v0 + 2, "Basic attack gives +2 Vectors")
	var r_hp_before := r.stats.hp
	RimesAdminAbilities.execute_skill_q(r, bm.enemies[0], bm)
	_assert_true(r.stats.hp < r_hp_before, "Skill Q spends 20% max HP")
	_assert_true(int(bm.enemies[0].get_meta("rimes_block_fault_turns", 0)) == 2, "Skill Q applies Block Fault for 2 turns")
	_assert_true(bm.get_console_vectors() == v0 + 7, "Skill Q gives +5 Vectors")
	bm.queue_free()

func _test_backup_copy_summon_and_stats() -> void:
	var bm := _make_bm(1) # E1: 90% max HP copy
	var r: CombatUnit = bm.allies[0]
	var m: CombatUnit = bm.allies[1]
	bm.add_console_vectors(49) # 5 + 49 = 54
	_assert_true(not RimesAdminAbilities.is_e_unlocked(r, bm), "Skill E still locked at 54 Vectors")
	bm.add_console_vectors(1) # 55
	_assert_true(RimesAdminAbilities.is_e_unlocked(r, bm), "Skill E unlocked at 55 Vectors")
	RimesAdminAbilities.execute_skill_e(r, m, bm)
	var copy := RimesAdminAbilities.get_backup_copy(bm, r)
	_assert_true(copy != null and copy.is_alive(), "Backup Copy summoned")
	_assert_true(is_equal_approx(copy.stats.max_hp, m.stats.max_hp * 0.90), "E1 Backup Copy has 90% of original max HP")
	_assert_true(is_equal_approx(copy.stats.atk, 0.0) and is_equal_approx(copy.stats.def, 0.0) and is_equal_approx(copy.stats.spd, 0.0), "Copy ATK/DEF/SPD are strictly 0")
	_assert_true(not (copy in bm.get_action_preview()), "Backup Copy is hidden from action order bar")
	# Recast heals copy 35% and adds +5 Vectors
	copy.stats.hp = 100.0
	var v_before := bm.get_console_vectors()
	RimesAdminAbilities.execute_skill_e(r, m, bm)
	_assert_true(copy.stats.hp > 100.0, "Recast Skill E heals Backup Copy")
	_assert_true(bm.get_console_vectors() >= v_before + 5, "Recast Skill E gives +5 Vectors")
	bm.queue_free()

func _test_talent_reserve_and_trace1_trace3() -> void:
	var bm := _make_bm(0)
	var r: CombatUnit = bm.allies[0]
	var m: CombatUnit = bm.allies[1]
	bm.add_console_vectors(55)
	RimesAdminAbilities.execute_skill_e(r, m, bm)
	var copy := RimesAdminAbilities.get_backup_copy(bm, r)
	RimesAdminAbilities.on_backup_copy_hp_lost(copy, 1000.0, bm)
	_assert_true(is_equal_approx(float(r.get_meta("rimes_backup_reserve", 0.0)), 400.0), "Talent records 40% of copy HP loss into Reserve")
	_assert_true(is_equal_approx(RimesAdminAbilities.get_incoming_heal_multiplier(m, bm), 1.15), "Trace 3 grants +15% incoming heal to copy owner")
	RimesAdminAbilities.execute_skill_q(r, bm.enemies[0], bm)
	_assert_true(is_equal_approx(float(r.get_meta("rimes_backup_reserve", 0.0)), 0.0), "Skill Q consumes and resets Reserve")
	var info: String = BattleInfoProvider.get_statuses_text(bm.enemies[0], bm.allies)
	_assert_true("Блок-сбой" in info, "BattleInfoProvider shows Block Fault status")
	bm.queue_free()

func _test_original_revive_e4_e6() -> void:
	var bm := _make_bm(6)
	var r: CombatUnit = bm.allies[0]
	var m: CombatUnit = bm.allies[1]
	bm.add_console_vectors(55)
	RimesAdminAbilities.execute_skill_e(r, m, bm)
	var copy := RimesAdminAbilities.get_backup_copy(bm, r)
	m.stats.hp = 0.0
	r.stats.hp = 1000.0
	var v_before := bm.get_console_vectors()
	_assert_true(RimesAdminAbilities.try_save_original(m, bm), "Backup Copy saves dying original")
	_assert_true(not copy.is_alive(), "Backup Copy dies after saving original")
	_assert_true(m.stats.hp >= m.stats.max_hp * 0.40, "Original revives with >=40% max HP (40% + E6 heal)")
	_assert_true(bm.get_console_vectors() >= v_before + 5, "E4 restores +5 Vectors on revive (+ Matvey talent from E6 heal)")
	_assert_true(r.stats.hp > 1000.0, "E6 heals all allies on Backup Copy death")
	_assert_true(int(m.get_meta("rimes_admin_e6_binary_turns", 0)) == 2, "E6 grants +10% Binary DMG for 2 turns")
	bm.queue_free()

func _test_ultimate_and_sara_ult() -> void:
	var bm := _make_bm(0, true)
	var r: CombatUnit = bm.allies[0]
	var m: CombatUnit = bm.allies[1]
	var sara: CombatUnit = bm.allies[2]
	bm.add_console_vectors(55)
	RimesAdminAbilities.execute_skill_e(r, m, bm)
	var copy := RimesAdminAbilities.get_backup_copy(bm, r)
	copy.stats.hp = 100.0
	var m_max_before := m.stats.max_hp
	var v_before := bm.get_console_vectors()
	RimesAdminAbilities.execute_ultimate(r, m, bm)
	_assert_true(is_equal_approx(m.stats.max_hp, m_max_before * 1.15), "Ultimate buffs target max HP by +15%")
	_assert_true(int(m.get_meta("rimes_admin_ult_binary_turns", 0)) == 2, "Ultimate buffs target Binary DMG by +40% for 2 turns")
	_assert_true(copy.stats.hp > 100.0, "Ultimate heals alive Backup Copy by 30%")
	_assert_true(bm.get_console_vectors() >= v_before + 8, "Ultimate restores +8 Vectors (+ Matvey talent from copy heal)")
	# Sara Admin ult triggers Rimes Skill E (heals copy + 5 Vectors)
	copy.stats.hp = 200.0
	SaraAdminAbilities.execute_ultimate(sara, bm)
	_assert_true(copy.stats.hp > 200.0, "Sara Admin ult triggers Rimes Skill E and heals Backup Copy")
	bm.queue_free()
