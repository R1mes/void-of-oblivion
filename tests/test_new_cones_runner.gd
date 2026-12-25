extends Node

const LightConeRegistryScript = preload("res://scripts/data/light_cone_registry.gd")
const BannerRotationScript = preload("res://scripts/network/banner_rotation_manager.gd")

var _passed := 0
var _failed := 0

func _assert(cond: bool, msg: String) -> void:
	if cond:
		_passed += 1
		print("  [PASS] " + msg)
	else:
		_failed += 1
		printerr("  [FAIL] " + msg)

func _ready() -> void:
	print("\n=== TEST NEW LIGHT CONES ===")
	_test_registry_and_rotation()
	_test_combat_mechanics()
	print("РЕЗУЛЬТАТ: %d PASS / %d FAIL" % [_passed, _failed])
	get_tree().quit(0 if _failed == 0 else 1)

func _test_registry_and_rotation() -> void:
	var c1: Dictionary = LightConeRegistryScript.get_cone("written_on_godot")
	var c2: Dictionary = LightConeRegistryScript.get_cone("world_where_happy")
	var c3: Dictionary = LightConeRegistryScript.get_cone("thus_fell_past_me")
	_assert(not c1.is_empty() and int(c1.rarity) == 4 and c1.path == CombatConstants.Path.ABUNDANCE, "written_on_godot registered (4* Abundance)")
	_assert(not c2.is_empty() and int(c2.rarity) == 5 and bool(c2.get("is_five_star_plus", false)) and c2.path == CombatConstants.Path.REMEMBRANCE, "world_where_happy registered (5*+ Remembrance)")
	_assert(not c3.is_empty() and int(c3.rarity) == 5 and bool(c3.get("is_five_star_plus", false)) and c3.path == CombatConstants.Path.ABUNDANCE, "thus_fell_past_me registered (5*+ Abundance)")
	_assert(BannerRotationScript.CONE_BANNERS.has("world_where_happy"), "world_where_happy in CONE_BANNERS")
	_assert(BannerRotationScript.CONE_BANNERS.has("thus_fell_past_me"), "thus_fell_past_me in CONE_BANNERS")
	var m_link := false
	var l_link := false
	for ch in BannerRotationScript.EVENT_CHARACTERS:
		if ch.id == "matvey_admin" and ch.cone_id == "world_where_happy":
			m_link = true
		if ch.id == "lenskaya_admin" and ch.cone_id == "thus_fell_past_me":
			l_link = true
	_assert(m_link, "matvey_admin linked to world_where_happy")
	_assert(l_link, "lenskaya_admin linked to thus_fell_past_me")

func _make_unit(id: String, name_str: String, is_ally: bool, max_hp: float, lc_id: String = "") -> CombatUnit:
	var s := CombatStats.new()
	s.max_hp = max_hp
	s.hp = max_hp
	s.atk = 500.0
	s.def = 500.0
	s.spd = 120.0
	var u := CombatUnit.new()
	u.id = id
	u.display_name = name_str
	u.is_ally = is_ally
	u.stats = s
	u.max_energy = 200.0
	u.energy = 0.0
	u.set_meta("base_hp_original", max_hp)
	if not lc_id.is_empty():
		u.set_meta("light_cone_id", lc_id)
	return u

func _test_combat_mechanics() -> void:
	var bm := BattleManager.new()
	add_child(bm)
	bm.allies.clear()
	bm.enemies.clear()

	# 1. Написано на Godot!
	var healer := _make_unit("healer", "Healer", true, 5000.0, "written_on_godot")
	healer.energy = 0.0
	bm.allies.append(healer)
	bm._init_light_cone_effects(healer)
	_assert(is_equal_approx(healer.stats.max_hp, 6000.0), "written_on_godot gives +20% max HP")
	bm.trigger_accepted_sin_hp_loss(healer, 500.0)
	_assert(is_equal_approx(healer.energy, 5.0), "written_on_godot grants +5 energy on first HP loss")
	bm.trigger_accepted_sin_hp_loss(healer, 500.0)
	_assert(is_equal_approx(healer.energy, 5.0), "written_on_godot limited to once per turn")

	# 2. Мир, в котором ты счастлива + И так пала прошлая "Я"
	var matvey := _make_unit("matvey_admin", "Matvey", true, 5000.0, "world_where_happy")
	matvey.energy = 10.0
	matvey.set_meta("err", 1.0) # check fixed energy ignores ERR
	var lenskaya := _make_unit("lenskaya_admin", "Lenskaya", true, 5000.0, "thus_fell_past_me")
	lenskaya.energy = 0.0
	var enemy := _make_unit("dummy", "Dummy", false, 50000.0)
	bm.allies.append(matvey)
	bm.allies.append(lenskaya)
	bm.enemies.append(enemy)
	bm._init_light_cone_effects(matvey)
	bm._init_light_cone_effects(lenskaya)
	_assert(is_equal_approx(matvey.stats.max_hp, 6800.0), "world_where_happy gives +36% max HP")
	_assert(is_equal_approx(lenskaya.stats.max_hp, 6800.0), "thus_fell_past_me gives +36% max HP")

	# Simulate ally losing >80% max HP and dropping below 2%
	lenskaya.stats.hp = 50.0 # < 2% of 6800 (136)
	bm.trigger_accepted_sin_hp_loss(lenskaya, 6000.0)
	_assert(int(matvey.get_meta("sql_injection_turns", 0)) == 1, "world_where_happy grants SQL-injection (1 turn)")
	_assert(is_equal_approx(matvey.energy, 30.0), "world_where_happy grants fixed +20 energy ignoring ERR")
	_assert(lenskaya.stats.hp >= 50.0 + 6800.0 * 0.40 - 0.5, "thus_fell_past_me emergency heals >=40%% max HP below 2%% (actual: %d)" % int(lenskaya.stats.hp))
	_assert(is_equal_approx(lenskaya.energy, 15.0), "thus_fell_past_me emergency restores 15 energy")
	_assert(int(lenskaya.get_meta("past_me_emergency_cd", 0)) == 3, "thus_fell_past_me emergency CD set to 3 turns")

	# Simulate attack applying SQL-injection debuff
	bm.deal_damage(enemy, 100.0, matvey, CombatConstants.Element.ICE, false, "Basic")
	_assert(int(enemy.get_meta("sql_injection_vuln_turns", 0)) == 2, "SQL-injection applies +42% binary vuln debuff (2 turns)")
	if bm.has_meta("sql_injection_pending_clear_unit"):
		var u: CombatUnit = bm.get_meta("sql_injection_pending_clear_unit")
		u.remove_meta("sql_injection_turns")
		bm.remove_meta("sql_injection_pending_clear_unit")
	_assert(int(matvey.get_meta("sql_injection_turns", 0)) == 0, "SQL-injection clears after attack")

	# Simulate Lenskaya consuming ally HP via on_owner_consumed_ally_hp
	matvey.stats.hp = 3000.0
	bm.on_owner_consumed_ally_hp(lenskaya, matvey, 1000.0)
	_assert(matvey.stats.hp >= 3199.5, "thus_fell_past_me heals >=20%% of consumed HP back (actual: %d)" % int(matvey.stats.hp))
	_assert(int(matvey.get_meta("past_me_binary_dmg_turns", 0)) == 2, "thus_fell_past_me grants +35% binary dmg buff (2 turns)")
