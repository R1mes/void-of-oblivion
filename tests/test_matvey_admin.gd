extends Node

const MatveyAdminAbilities = preload("res://scripts/characters/matvey_admin.gd")
const BattleInfoProvider = preload("res://scripts/ui/battle_info_provider.gd")

var _failed: int = 0

func _ready() -> void:
	TeamConfig.save_path = "user://_tmp_test_matvey_admin.json"
	print("=== TEST MATVEY ADMIN START ===")
	_test_creation_and_factions()
	_test_technique_and_basic()
	_test_skill_e_unlock_and_hiki_summon()
	_test_skill_q_and_e4()
	_test_talent_and_e1_and_traces()
	_test_ultimate_server_landlord_and_expiry()
	_test_hiki_skills_and_ddos_e2()
	_test_e6_immortal_landlord()
	_test_sara_ult_triggers_matvey_e()
	_cleanup_save()
	if _failed == 0:
		print("[PASS] All Matvey Admin tests passed!")
		get_tree().quit(0)
	else:
		printerr("[FAIL] %d Matvey Admin assertions failed!" % _failed)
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

func _make_bm(eidolon: int = 0, enemy_count: int = 3) -> BattleManager:
	var bm := BattleManager.new()
	add_child(bm)
	var matvey := MatveyAdminAbilities.create_unit(eidolon)
	var ally2 := CombatUnit.new()
	ally2.setup_from_template({
		"id": "test_ally",
		"name": "Тестовый союзник",
		"element": CombatConstants.Element.ICE,
		"path": CombatConstants.Path.HARMONY,
		"is_ally": true,
		"stats": {"hp": 4000.0, "atk": 1000.0, "def": 600.0, "spd": 100.0, "crit_rate": 0.0, "crit_dmg": 0.5}
	})
	bm.allies = [matvey, ally2]
	bm.enemies = []
	for i in range(enemy_count):
		var e := CombatUnit.new()
		e.setup_from_template({
			"id": "dummy_enemy_%d" % i,
			"name": "Манекен %d" % i,
			"element": CombatConstants.Element.PHYSICAL,
			"is_ally": false,
			"max_toughness": 100.0,
			"weaknesses": [CombatConstants.Element.ICE],
			"stats": {"hp": 500000.0, "atk": 500.0, "def": 500.0, "spd": 100.0, "crit_rate": 0.0, "crit_dmg": 0.5}
		})
		bm.enemies.append(e)
	bm.skill_points = 3
	MatveyAdminAbilities.apply_traces(matvey, bm)
	return bm

func _test_creation_and_factions() -> void:
	var m := MatveyAdminAbilities.create_unit(0)
	_assert_true(m.id == "matvey_admin", "ID is matvey_admin")
	_assert_true(m.element == CombatConstants.Element.ICE, "Element is ICE")
	_assert_true(m.path == CombatConstants.Path.REMEMBRANCE, "Path is REMEMBRANCE")
	_assert_true(is_equal_approx(m.max_energy, 200.0), "Max energy is 200")
	_assert_true(not bool(m.get_meta("matvey_admin_e_unlocked", true)), "Skill E locked at start")
	_assert_true("matvey_admin" in FactionSystem.FACTIONS["console"].members, "In console faction")
	_assert_true("matvey_admin" in FactionSystem.FACTIONS["sky_guardians"].members, "In sky_guardians faction")

func _test_technique_and_basic() -> void:
	var bm := _make_bm(0, 2)
	var m: CombatUnit = bm.allies[0]
	var a2: CombatUnit = bm.allies[1]
	var e0: CombatUnit = bm.enemies[0]
	var e1: CombatUnit = bm.enemies[1]
	MatveyAdminAbilities.execute_technique(m, bm)
	_assert_true(e0.stats.hp < 500000.0 and e1.stats.hp < 500000.0, "Technique deals AoE damage")
	_assert_true(is_equal_approx(m.energy, 40.0), "Technique gives +40 EN to self")
	_assert_true(is_equal_approx(a2.energy, 10.0), "Technique gives +10 EN to other ally")

	var sp_before := bm.skill_points
	var e0_hp_before := e0.stats.hp
	MatveyAdminAbilities.execute_basic_attack(m, e0, bm)
	_assert_true(e0.stats.hp < e0_hp_before, "Basic attack deals Ice damage")
	_assert_true(bm.skill_points == sp_before + 1, "Basic attack restores +1 SP")
	_assert_true(is_equal_approx(m.energy, 60.0), "Basic attack restores +20 EN")
	bm.queue_free()

func _test_skill_e_unlock_and_hiki_summon() -> void:
	var bm := _make_bm(0, 2)
	var m: CombatUnit = bm.allies[0]
	bm.add_console_vectors(49)
	_assert_true(not MatveyAdminAbilities.is_e_unlocked(m, bm), "Skill E still locked at 49 Vectors")
	bm.add_console_vectors(1)
	_assert_true(MatveyAdminAbilities.is_e_unlocked(m, bm), "Skill E unlocked at 50 Vectors")
	MatveyAdminAbilities.execute_skill_e(m, bm)
	var hiki := MatveyAdminAbilities.get_hiki_unit(bm, m)
	_assert_true(hiki != null and hiki.is_alive(), "Skill E summons Hiki")
	# Damage Hiki then recast Skill E -> heals 40% + 300 and gives +10 Vectors
	hiki.stats.hp = 100.0
	var vec_before := bm.get_console_vectors()
	MatveyAdminAbilities.execute_skill_e(m, bm)
	_assert_true(hiki.stats.hp > 100.0, "Recast Skill E heals Hiki")
	_assert_true(bm.get_console_vectors() >= vec_before + 10, "Recast Skill E adds +10 Vectors (+ heal talent)")
	bm.queue_free()

func _test_skill_q_and_e4() -> void:
	var bm := _make_bm(4, 3)
	var m: CombatUnit = bm.allies[0]
	var a2: CombatUnit = bm.allies[1]
	bm.add_console_vectors(50)
	MatveyAdminAbilities.execute_skill_e(m, bm)
	var hiki := MatveyAdminAbilities.get_hiki_unit(bm, m)
	var m_hp_before := m.stats.hp
	var a2_hp_before := a2.stats.hp
	var h_hp_before := hiki.stats.hp
	MatveyAdminAbilities.execute_skill_q(m, bm.enemies[0], bm)
	_assert_true(m.stats.hp < m_hp_before and a2.stats.hp < a2_hp_before and hiki.stats.hp < h_hp_before, "Skill Q consumes 20% HP from all allies and memosprites")
	_assert_true(int(m.get_meta("matvey_e4_spd_turns", 0)) == 1 and int(a2.get_meta("matvey_e4_spd_turns", 0)) == 1, "E4 applies +20% SPD buff for 1 turn")
	_assert_true(MatveyAdminAbilities.get_recorded_damage(bm) > 0.0, "Hiki records Skill Q consumed HP")
	bm.queue_free()

func _test_talent_and_e1_and_traces() -> void:
	var bm := _make_bm(1, 2)
	var m: CombatUnit = bm.allies[0]
	m.stats.max_hp = 7200.0
	bm.add_console_vectors(50)
	MatveyAdminAbilities.execute_skill_e(m, bm)
	var hiki := MatveyAdminAbilities.get_hiki_unit(bm, m)
	MatveyAdminAbilities.sync_trace3_speed(m, bm)
	_assert_true(is_equal_approx(float(m.get_meta("matvey_admin_trace3_spd_pct", 0.0)), 0.0) and is_equal_approx(float(hiki.get_meta("matvey_admin_trace3_spd_pct", 0.0)), 0.10), "Trace 3 grants +10% SPD to Hiki only (not Matvey)")

	m.stats.hp = 1000.0
	var vec_before := bm.get_console_vectors()
	var dl_before := MatveyAdminAbilities.get_deep_learning_stacks(bm)
	bm.heal_unit(m, 500.0)
	_assert_true(bm.get_console_vectors() == vec_before + 7, "Heal on Matvey E1 grants +2 (talent) +5 (E1) = +7 Vectors")
	_assert_true(MatveyAdminAbilities.get_deep_learning_stacks(bm) == dl_before + 1, "Heal increments Deep Learning stack")
	_assert_true(int(m.get_meta("matvey_e1_cd_turns", 0)) == 0, "E1 no longer grants +80% CRIT DMG")
	bm.queue_free()

func _test_ultimate_server_landlord_and_expiry() -> void:
	var bm := _make_bm(0, 2)
	var m: CombatUnit = bm.allies[0]
	var a2: CombatUnit = bm.allies[1]
	bm.add_console_vectors(50)
	MatveyAdminAbilities.execute_skill_e(m, bm)
	var hiki := MatveyAdminAbilities.get_hiki_unit(bm, m)
	var vec_before := bm.get_console_vectors()
	MatveyAdminAbilities.execute_ultimate(m, a2, bm)
	_assert_true(bool(a2.get_meta("server_landlord_active", false)), "Ally becomes Server Landlord")
	_assert_true(a2.stats.hp < 0.0 and a2.is_alive(), "Server Landlord survives negative HP")
	_assert_true(bm.get_console_vectors() == vec_before + 10, "Ultimate restores +10 Vectors")
	_assert_true(MatveyAdminAbilities.get_incoming_heal_multiplier(a2, bm) > 1.15, "Trace 1 boosts incoming heal from negative HP")
	_assert_true(MatveyAdminAbilities.get_binary_dmg_bonus(hiki, bm) >= 0.20, "Trace 2 boosts Hiki binary dmg while Landlord active")

	# Verify info provider renders without error
	var info: String = BattleInfoProvider.get_statuses_text(a2, bm.allies)
	_assert_true("Арендодатель Серверов" in info, "BattleInfoProvider shows Server Landlord status")

	# Tick 3 turns (+ 1 skip tick) -> ally should die because HP < 0
	for _i in range(4):
		MatveyAdminAbilities.on_ally_turn_end(a2, bm)
	_assert_true(not a2.is_alive(), "Server Landlord dies when duration expires with negative HP")
	bm.queue_free()

func _test_hiki_skills_and_ddos_e2() -> void:
	var bm := _make_bm(2, 3)
	var m: CombatUnit = bm.allies[0]
	bm.add_console_vectors(50)
	MatveyAdminAbilities.execute_skill_e(m, bm)
	var hiki := MatveyAdminAbilities.get_hiki_unit(bm, m)
	MatveyAdminAbilities.execute_hiki_terminate_process(hiki, bm)
	_assert_true(MatveyAdminAbilities.get_recorded_damage(bm) > 0.0, "Terminate Process records 30% HP cost")
	bm.add_console_vectors(70) # reaches 120
	_assert_true(bool(m.get_meta("hiki_next_ddos", false)), "120 Vectors queues DDoS attack")
	_assert_true(is_equal_approx(hiki.action_value, 0.0), "120 Vectors advances Hiki to AV 0")
	var e2_hp_before: float = bm.enemies[2].stats.hp
	MatveyAdminAbilities.execute_hiki_turn(hiki, bm.enemies[0], bm)
	_assert_true(bm.enemies[2].stats.hp < e2_hp_before, "E2 DDoS hits all enemies on field")
	_assert_true(bm.get_console_vectors() == 0, "DDoS resets Vectors to 0")
	_assert_true(is_equal_approx(MatveyAdminAbilities.get_recorded_damage(bm), 0.0), "DDoS resets recorded damage to 0")
	bm.queue_free()

func _test_e6_immortal_landlord() -> void:
	var bm := _make_bm(6, 2)
	var m: CombatUnit = bm.allies[0]
	var a2: CombatUnit = bm.allies[1]
	MatveyAdminAbilities.execute_ultimate(m, a2, bm)
	# E6: 200% * 1.5 = 300% consumed -> HP goes from 4000 to -8000
	_assert_true(is_equal_approx(a2.stats.hp, -8000.0), "E6 increases Server Landlord HP consumption by +50%")
	var rec_before := MatveyAdminAbilities.get_recorded_damage(bm)
	MatveyAdminAbilities.on_ally_turn_start(a2, bm)
	_assert_true(is_equal_approx(MatveyAdminAbilities.get_recorded_damage(bm), rec_before * 1.20), "E6 Landlord turn increases recorded damage by +20%")
	for _i in range(5):
		MatveyAdminAbilities.on_ally_turn_end(a2, bm)
	_assert_true(a2.is_alive(), "E6 Server Landlord survives indefinitely")
	m.stats.hp = 0.0
	MatveyAdminAbilities.on_matvey_death(bm)
	_assert_true(not a2.is_alive(), "E6 Server Landlord dies when Matvey dies")
	bm.queue_free()

func _test_sara_ult_triggers_matvey_e() -> void:
	var bm := _make_bm(0, 2)
	var m: CombatUnit = bm.allies[0]
	var sara := SaraAdminAbilities.create_unit(0)
	bm.allies.append(sara)
	bm.add_console_vectors(50)
	MatveyAdminAbilities.execute_skill_e(m, bm)
	var hiki := MatveyAdminAbilities.get_hiki_unit(bm, m)
	hiki.stats.hp = 200.0
	SaraAdminAbilities.execute_ultimate(sara, bm)
	_assert_true(hiki.stats.hp > 200.0, "Sara Admin ult triggers Matvey Skill E and heals summoned Hiki")
	# Check Trace 1 exact 6% per 1200 negative HP
	var a2: CombatUnit = bm.allies[1]
	a2.set_meta("server_landlord_active", true)
	a2.stats.hp = -2400.0 # 2 blocks * 6% = +12%
	m.set_meta("deep_learning_stacks", 0)
	_assert_true(is_equal_approx(MatveyAdminAbilities.get_incoming_heal_multiplier(a2, bm), 1.12), "Trace 1 gives exactly +6% per 1200 negative HP")
	# Check no double energy on Basic / Skill Q via BattleManager dispatch
	m.energy = 0.0
	bm.current_unit = m
	bm._execute_basic_attack(m, bm.enemies[0])
	_assert_true(is_equal_approx(m.energy, 20.0), "Basic attack via BattleManager grants exactly 20 EN (no double gain)")
	bm.queue_free()
