extends Node

const LenskayaAdminAbilities = preload("res://scripts/characters/lenskaya_admin.gd")
const MatveyAdminAbilities = preload("res://scripts/characters/matvey_admin.gd")
const BattleInfoProvider = preload("res://scripts/ui/battle_info_provider.gd")

var _failed: int = 0

func _ready() -> void:
	TeamConfig.save_path = "user://_tmp_test_lenskaya_admin.json"
	print("=== TEST LENSKAYA ADMIN START ===")
	_test_creation_and_factions()
	_test_technique_and_basic()
	_test_skill_q_and_talent_energy_cap()
	_test_skill_e_unlock_and_buff()
	_test_ultimate_white_hacker_and_e1()
	_test_traces_and_revive_e4()
	_test_e2_e6_and_sara_ult()
	_cleanup_save()
	if _failed == 0:
		print("[PASS] All Lenskaya Admin tests passed!")
		get_tree().quit(0)
	else:
		printerr("[FAIL] %d Lenskaya Admin assertions failed!" % _failed)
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

func _make_bm(eidolon: int = 0, include_matvey: bool = false) -> BattleManager:
	var bm := BattleManager.new()
	add_child(bm)
	var l := LenskayaAdminAbilities.create_unit(eidolon)
	var a2 := CombatUnit.new()
	a2.setup_from_template({
		"id": "test_ally",
		"name": "Союзник",
		"element": CombatConstants.Element.ICE,
		"path": CombatConstants.Path.HARMONY,
		"is_ally": true,
		"stats": {"hp": 4000.0, "atk": 1000.0, "def": 600.0, "spd": 100.0, "crit_rate": 0.0, "crit_dmg": 0.5}
	})
	bm.allies = [l, a2]
	if include_matvey:
		var m := MatveyAdminAbilities.create_unit(0)
		bm.allies.append(m)
		MatveyAdminAbilities.apply_traces(m, bm)
	bm.enemies = []
	for i in range(2):
		var e := CombatUnit.new()
		e.setup_from_template({
			"id": "dummy_%d" % i,
			"name": "Манекен %d" % i,
			"element": CombatConstants.Element.PHYSICAL,
			"is_ally": false,
			"max_toughness": 100.0,
			"weaknesses": [CombatConstants.Element.FIRE],
			"stats": {"hp": 500000.0, "atk": 500.0, "def": 500.0, "spd": 100.0, "crit_rate": 0.0, "crit_dmg": 0.5}
		})
		bm.enemies.append(e)
	bm.skill_points = 3
	LenskayaAdminAbilities.apply_traces(l, bm)
	return bm

func _test_creation_and_factions() -> void:
	var l := LenskayaAdminAbilities.create_unit(0)
	_assert_true(l.id == "lenskaya_admin", "ID is lenskaya_admin")
	_assert_true(l.element == CombatConstants.Element.FIRE, "Element is FIRE")
	_assert_true(l.path == CombatConstants.Path.ABUNDANCE, "Path is ABUNDANCE")
	_assert_true(is_equal_approx(l.stats.spd, 112.0), "Base SPD is 112")
	_assert_true(is_equal_approx(l.max_energy, 240.0), "Max energy is 240")
	_assert_true(not bool(l.get_meta("lenskaya_admin_e_unlocked", true)), "Skill E locked at start")
	_assert_true("lenskaya_admin" in FactionSystem.FACTIONS["console"].members, "In console faction")
	_assert_true("lenskaya_admin" in FactionSystem.FACTIONS["sky_guardians"].members, "In sky_guardians faction")

func _test_technique_and_basic() -> void:
	var bm := _make_bm(0)
	var l: CombatUnit = bm.allies[0]
	var a2: CombatUnit = bm.allies[1]
	LenskayaAdminAbilities.execute_technique(l, bm)
	_assert_true(bool(l.get_meta("antivirus_active", false)) and bool(a2.get_meta("antivirus_active", false)), "Technique applies Antivirus to all allies")
	_assert_true(a2.stats.effect_res >= 0.40, "Antivirus grants +40% effect RES")
	a2.stats.hp = 2000.0
	LenskayaAdminAbilities.on_ally_turn_start(a2, bm)
	_assert_true(a2.stats.hp > 2000.0, "Antivirus regenerates HP at turn start")
	var e0_hp := bm.enemies[0].stats.hp
	LenskayaAdminAbilities.execute_basic_attack(l, bm.enemies[0], bm)
	_assert_true(bm.enemies[0].stats.hp < e0_hp, "Basic attack deals Fire damage")
	_assert_true(is_equal_approx(l.energy, 20.0), "Basic attack restores 20 EN")
	bm.queue_free()

func _test_skill_q_and_talent_energy_cap() -> void:
	var bm := _make_bm(0)
	var l: CombatUnit = bm.allies[0]
	var a2: CombatUnit = bm.allies[1]
	a2.stats.hp = 1000.0
	l.energy = 0.0
	LenskayaAdminAbilities.execute_skill_q(l, bm)
	_assert_true(a2.stats.hp > 1000.0, "Skill Q heals lowest HP ally strongly")
	# 2 allies consumed HP -> +4 talent EN + 30 skill EN = 34 EN
	_assert_true(is_equal_approx(l.energy, 34.0), "Skill Q + Talent restores 34 EN")
	# Cap at +10 EN per action
	l.energy = 0.0
	l.set_meta("lenskaya_talent_energy_this_action", 0.0)
	for _i in range(8):
		LenskayaAdminAbilities.on_ally_hp_consumed(a2, 100.0, bm)
	_assert_true(is_equal_approx(l.energy, 10.0), "Talent energy capped at +10 per action")
	bm.queue_free()

func _test_skill_e_unlock_and_buff() -> void:
	var bm := _make_bm(0)
	var l: CombatUnit = bm.allies[0]
	var a2: CombatUnit = bm.allies[1]
	bm.add_console_vectors(139)
	_assert_true(not LenskayaAdminAbilities.is_e_unlocked(l, bm), "Skill E still locked at 139 Vectors")
	bm.add_console_vectors(1)
	_assert_true(LenskayaAdminAbilities.is_e_unlocked(l, bm), "Skill E unlocked at 140 Vectors")
	a2.set_meta("frozen_turns", 2)
	var old_max := a2.stats.max_hp
	LenskayaAdminAbilities.execute_skill_e(l, bm)
	_assert_true(not a2.has_meta("frozen_turns"), "Skill E prioritizes cleansing CC debuff")
	_assert_true(is_equal_approx(a2.stats.max_hp, old_max * 1.20), "Skill E buffs max HP by +20%")
	LenskayaAdminAbilities.execute_skill_e(l, bm)
	_assert_true(is_equal_approx(a2.stats.max_hp, old_max * 1.20), "Skill E max HP buff does not stack")
	bm.queue_free()

func _test_ultimate_white_hacker_and_e1() -> void:
	var bm := _make_bm(1)
	var l: CombatUnit = bm.allies[0]
	var a2: CombatUnit = bm.allies[1]
	l.energy = 0.0
	LenskayaAdminAbilities.execute_ultimate(l, bm)
	_assert_true(int(l.get_meta("white_hacker_turns", 0)) == 3, "Ultimate activates White Hacker for 3 turns")
	_assert_true(l.energy >= 15.0, "E1 restores +15 EN (+ talent energy)")
	var info: String = BattleInfoProvider.get_statuses_text(l, bm.allies)
	_assert_true("Белый хакер" in info, "BattleInfoProvider shows White Hacker status")
	a2.stats.hp = 2000.0
	var l_hp_before := l.stats.hp
	LenskayaAdminAbilities.on_other_ally_hp_lost(a2, 1000.0, bm)
	_assert_true(l.stats.hp < l_hp_before, "White Hacker consumes 2.5% of Lenskaya max HP")
	_assert_true(a2.stats.hp > 2400.0, "White Hacker heals 40% of lost HP (+10% incoming heal bonus)")
	bm.queue_free()

func _test_traces_and_revive_e4() -> void:
	var bm := _make_bm(4)
	var l: CombatUnit = bm.allies[0]
	var a2: CombatUnit = bm.allies[1]
	# Trace 2: +60 SPD -> 3 blocks * 14% = +42% max HP
	l.add_speed_modifier(0.0, 60.0)
	LenskayaAdminAbilities.sync_trace2_max_hp(l, bm)
	_assert_true(is_equal_approx(float(l.get_meta("lenskaya_trace2_hp_pct", 0.0)), 0.42), "Trace 2 caps at +42% max HP")
	# Trace 1: <=25% HP auto-cleanse at turn start
	a2.stats.hp = a2.stats.max_hp * 0.20
	a2.set_meta("stunned_turns", 1)
	LenskayaAdminAbilities.on_ally_turn_start(a2, bm)
	_assert_true(not a2.has_meta("stunned_turns"), "Trace 1 cleanses CC when HP <= 25%")
	# Trace 3: <=50 Vectors -> overrides vector bonus with +50% team Binary dmg
	bm.set_console_vectors(30)
	_assert_true(LenskayaAdminAbilities.is_trace3_override_active(bm), "Trace 3 active at 30 Vectors")
	_assert_true(is_equal_approx(LenskayaAdminAbilities.get_team_binary_dmg_bonus(bm), 0.50), "Trace 3 grants +50% team Binary dmg")
	bm.set_console_vectors(60)
	_assert_true(not LenskayaAdminAbilities.is_trace3_override_active(bm), "Trace 3 inactive at 60 Vectors")
	# E4 Revive cooldown 5 turns
	a2.stats.hp = 0.0
	_assert_true(LenskayaAdminAbilities.try_revive_ally(a2, bm), "Revive saves fallen ally")
	_assert_true(is_equal_approx(a2.stats.hp, a2.stats.max_hp * 0.60), "Revived ally has 60% max HP")
	a2.stats.hp = 0.0
	_assert_true(not LenskayaAdminAbilities.try_revive_ally(a2, bm), "E4 revive on 5-turn cooldown")
	for _i in range(5):
		LenskayaAdminAbilities.on_ally_turn_start(l, bm)
	_assert_true(LenskayaAdminAbilities.try_revive_ally(a2, bm), "E4 revive available again after 5 turns")
	bm.queue_free()

func _test_e2_e6_and_sara_ult() -> void:
	var bm := _make_bm(6, true)
	var l: CombatUnit = bm.allies[0]
	var a2: CombatUnit = bm.allies[1]
	var sara := SaraAdminAbilities.create_unit(0)
	bm.allies.append(sara)
	bm.set_console_vectors(100)
	# E2 buff triggered on HP consumption
	LenskayaAdminAbilities.on_ally_hp_consumed(a2, 200.0, bm)
	_assert_true(int(l.get_meta("lenskaya_e2_buff_turns", 0)) == 1, "E2 activates 1-turn Binary/ResPen buff")
	# E6 deals Fire Binary dmg on heal even when target is full HP (nominal amount!)
	var e_hp_before: float = bm.enemies[0].stats.hp + bm.enemies[1].stats.hp
	a2.stats.hp = a2.stats.max_hp
	LenskayaAdminAbilities.heal_by_lenskaya(l, a2, 1000.0, bm)
	var e_hp_after: float = bm.enemies[0].stats.hp + bm.enemies[1].stats.hp
	_assert_true(e_hp_after < e_hp_before, "E6 deals Fire Binary dmg from nominal heal amount")
	# Sara Admin ult triggers Lenskaya Skill E
	a2.set_meta("lenskaya_e_hp_buff_active", false)
	var max_before := a2.stats.max_hp
	SaraAdminAbilities.execute_ultimate(sara, bm)
	_assert_true(is_equal_approx(a2.stats.max_hp, max_before * 1.20), "Sara Admin ult triggers Lenskaya Skill E (+20% max HP)")
	bm.queue_free()
