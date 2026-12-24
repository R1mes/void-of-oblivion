extends Node

const BattleManagerScript = preload("res://scripts/combat/battle_manager.gd")
const EmpyreanSoldierEnemy = preload("res://scripts/enemies/empyrean_soldier.gd")
const MarcoEmpyreanBerserker = preload("res://scripts/enemies/marco_empyrean_berserker.gd")
const BattleInfoProviderScript = preload("res://scripts/ui/battle_info_provider.gd")
const BannerRotationManagerScript = preload("res://scripts/network/banner_rotation_manager.gd")

var passed := 0
var failed := 0

func _check(cond: bool, msg: String) -> void:
	if cond:
		passed += 1
		print("  [PASS] " + msg)
	else:
		failed += 1
		print("  [FAIL] " + msg)

func _ready() -> void:
	var prev_save := TeamConfig.save_path
	var tmp_save := "user://_tmp_test_lvl91_100.json"
	TeamConfig.save_path = tmp_save
	var prev_test := TeamConfig.is_test_mode_battle
	TeamConfig.is_test_mode_battle = true

	print("=== TEST: Empyrean Soldier, Marco Berserker, Overkill DMG, Levels 91-100, Banners ===")

	# 1. Empyrean Soldier: 1/3 break splash to adjacent enemies
	var bm1: BattleManager = BattleManagerScript.new()
	add_child(bm1)
	bm1.battle_mode = "test_env"
	bm1.start_battle([{"id": "musienko_light_devourer", "eidolon": 0, "light_cone": ""}], "musienko_light_devourer")
	var es0 := EmpyreanSoldierEnemy.create_unit(0)
	var es1 := EmpyreanSoldierEnemy.create_unit(1)
	var es2 := EmpyreanSoldierEnemy.create_unit(2)
	es1.toughness = 10.0
	bm1.enemies = [es0, es1, es2]
	bm1.phase = BattleManager.Phase.RUNNING
	var hp0_before := es0.stats.hp
	var hp2_before := es2.stats.hp
	_check(not es1.is_elite and CombatConstants.Element.WIND in es1.weaknesses and CombatConstants.Element.LIGHTNING in es1.weaknesses, "Empyrean Soldier: Normal, Wind+Lightning weaknesses")
	ToughnessSystem.apply_weakness_hit(bm1.allies[0], es1, bm1, 1.0)
	_check(es0.stats.hp < hp0_before and es2.stats.hp < hp2_before, "Empyrean Soldier break splashes 1/3 break dmg to both adjacent enemies")
	_check("Осколочный резонанс" in BattleInfoProviderScript.get_skills_text(es1), "BattleInfoProvider renders Empyrean Soldier skills")
	bm1.queue_free()

	# 2. Marco Berserker: multiple debuffs + ATK down + break vuln
	var bm2: BattleManager = BattleManagerScript.new()
	add_child(bm2)
	bm2.battle_mode = "test_env"
	bm2.start_battle([
		{"id": "musienko_light_devourer", "eidolon": 0, "light_cone": ""},
		{"id": "naama_light_devourer", "eidolon": 0, "light_cone": ""},
	], "musienko_light_devourer")
	var marco := MarcoEmpyreanBerserker.create_unit(1)
	marco.stats.effect_hit_rate = 5.0 # ensure debuffs land deterministically
	bm2.enemies = [marco]
	bm2.phase = BattleManager.Phase.RUNNING
	_check(marco.is_elite and CombatConstants.Element.WIND in marco.weaknesses and CombatConstants.Element.QUANTUM in marco.weaknesses and CombatConstants.Element.LIGHTNING in marco.weaknesses, "Marco Berserker: Elite, Wind+Quantum+Lightning weaknesses")
	var atk_before := bm2.get_effective_atk_complete(bm2.allies[0])
	marco.set_meta("turn_count", 1)
	MarcoEmpyreanBerserker.execute_turn(marco, bm2.allies, bm2)
	marco.set_meta("turn_count", 2)
	MarcoEmpyreanBerserker.execute_turn(marco, bm2.allies, bm2)
	var total_marco_debuffs := MarcoEmpyreanBerserker.count_marco_debuffs(bm2.allies[0]) + MarcoEmpyreanBerserker.count_marco_debuffs(bm2.allies[1])
	_check(total_marco_debuffs >= 4, "Marco applies multiple debuffs across attacks (got %d)" % total_marco_debuffs)
	var atk_after := bm2.get_effective_atk_complete(bm2.allies[0])
	_check(atk_after < atk_before, "Marco ATK-down debuff reduces ally effective ATK")
	var deb_txt := BattleInfoProviderScript.get_statuses_text(bm2.allies[0], bm2.allies)
	_check("Марко" in deb_txt, "BattleInfoProvider displays Marco debuffs on ally")
	_check("Шквал проклятий" in BattleInfoProviderScript.get_skills_text(marco), "BattleInfoProvider renders Marco skills")
	marco.toughness = 10.0
	ToughnessSystem.apply_weakness_hit(bm2.allies[0], marco, bm2, 1.0)
	_check(int(marco.get_meta("marco_broken_vuln_turns", 0)) == 2, "Breaking Marco applies 'Раскол Берсерка' (2 turns)")
	bm2.queue_free()

	# 3. Overkill Damage Display & Graph
	var bm3: BattleManager = BattleManagerScript.new()
	add_child(bm3)
	bm3.battle_mode = "test_env"
	bm3.start_battle([{"id": "musienko_light_devourer", "eidolon": 0, "light_cone": ""}], "musienko_light_devourer")
	var low_e := EmpyreanSoldierEnemy.create_unit(0)
	low_e.stats.max_hp = 5000.0
	low_e.stats.hp = 100.0
	bm3.enemies = [low_e]
	bm3.phase = BattleManager.Phase.RUNNING
	var popped_texts: Array[String] = []
	bm3.combat_text_spawned.connect(func(_u, txt, _c, _tag, _cr): popped_texts.append(txt))
	bm3.damage_tracker.clear()
	bm3.deal_damage(low_e, 1000.0, bm3.allies[0], CombatConstants.Element.WIND, false, "True Damage")
	_check(not low_e.is_alive() and low_e.stats.hp <= 0.0, "Overkill kills enemy cleanly (HP=0)")
	_check("1000" in popped_texts, "Overkill floating text displays full 1000 (got %s)" % str(popped_texts))
	_check(is_equal_approx(float(bm3.damage_tracker.get("musienko_light_devourer", 0.0)), 1000.0), "Overkill damage_tracker records full 1000 (got %.1f)" % float(bm3.damage_tracker.get("musienko_light_devourer", 0.0)))
	bm3.queue_free()

	# 4. Levels 91-100
	for lvl in range(91, 101):
		var bml: BattleManager = BattleManagerScript.new()
		add_child(bml)
		var lid := "level_%d" % lvl
		bml.battle_mode = lid
		bml.start_battle([{"id": "musienko_light_devourer", "eidolon": 0, "light_cone": ""}], "musienko_light_devourer")
		LevelManager.setup_level_battle(lid, bml)
		_check(bml.enemies.size() >= 1, "%s spawns enemies (%d)" % [lid, bml.enemies.size()])
		if lvl == 91:
			_check(bml.enemies[1].id == "marco_empyrean_berserker", "Level 91 centers Marco Berserker at index 1")
		elif lvl == 95:
			_check(bml.enemies[0].id == "empyrean_spirit_dotseva", "Level 95 spawns weakened Empyrean Spirit Dotseva")
		elif lvl == 98:
			_check(bml.enemies[1].id == "velzebul_boss", "Level 98 centers Velzebul Boss at index 1")
		elif lvl == 100:
			_check(bml.enemies[0].id == "empyrean_spirit_dotseva", "Level 100 spawns full Empyrean Spirit Dotseva")
		bml.queue_free()

	var skip_res := LevelManager.admin_skip_to_level(100)
	_check(TeamConfig.current_level_progress >= 100, "admin_skip_to_level(100) unlocks up to 100 (got %d)" % TeamConfig.current_level_progress)

	# 5. Banner Rotation with Dyad active
	var cur_rot := BannerRotationManagerScript.get_current_rotation()
	var char_ids: Array[String] = []
	for c in cur_rot.get("characters", []):
		char_ids.append(String(c.get("id", "")))
	var w_ids: Array[String] = []
	for w in cur_rot.get("weapons", []):
		w_ids.append(String(w.get("id", "")))
	print("  Current banner rotation #%d: chars=%s | weapons=%s" % [int(cur_rot.get("rotation_index", 0)), str(char_ids), str(w_ids)])
	_check("dyad" in char_ids, "Current banner rotation contains Dyad ('dyad')")
	_check("tango_of_world_saviors" in w_ids, "Current weapon banners contain Dyad's signature ('tango_of_world_saviors')")
	_check(char_ids.size() == 4, "Current banner rotation has 4 characters")

	# Cleanup temp save
	if FileAccess.file_exists(tmp_save):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(tmp_save))
	TeamConfig.save_path = prev_save
	TeamConfig.is_test_mode_battle = prev_test

	print("=== RESULT: %d passed, %d failed ===" % [passed, failed])
	get_tree().quit(0 if failed == 0 else 1)
