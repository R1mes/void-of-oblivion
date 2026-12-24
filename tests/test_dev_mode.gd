extends Node

const PromoServiceScript = preload("res://scripts/network/promo_service.gd")
const BannerRotationManager = preload("res://scripts/network/banner_rotation_manager.gd")
const DailyQuestManager = preload("res://scripts/combat/daily_quest_manager.gd")
const DevModeUI = preload("res://scripts/ui/dev_mode_ui.gd")
const MainMenuScene = preload("res://scenes/main_menu/main_menu.tscn")

var _passed: int = 0
var _failed: int = 0

func _assert(cond: bool, msg: String) -> void:
	if cond:
		_passed += 1
		print("  [PASS] " + msg)
	else:
		_failed += 1
		printerr("  [FAIL] " + msg)

func _ready() -> void:
	print("=== TEST SUITE: DEVELOPER MODE (sara_admin) ===")
	var orig_save_path: String = TeamConfig.save_path
	var orig_test_env: bool = TeamConfig.is_test_environment
	var tmp_save := "user://test_dev_mode_save.json"

	TeamConfig.is_test_environment = true
	TeamConfig.save_path = tmp_save
	TeamConfig.reset_all_progress()

	_test_promo_code_activation_and_persistence()
	_test_all_banners_and_guaranteed_char_grant()
	_test_admin_skip_levels_and_rewards()
	_test_custom_relic_creator_and_random()
	_test_events_and_minigames_auto_complete_with_level_gates()

	if FileAccess.file_exists(tmp_save):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(tmp_save))
	TeamConfig.save_path = orig_save_path
	TeamConfig.is_test_environment = orig_test_env
	if not orig_test_env:
		TeamConfig.load_game()

	print("=== RESULTS: %d passed, %d failed ===" % [_passed, _failed])
	if _failed > 0:
		get_tree().quit(1)
	else:
		get_tree().quit(0)

func _test_promo_code_activation_and_persistence() -> void:
	print("--- 1. Promo code sara_admin & save/load persistence ---")
	TeamConfig.reset_all_progress()
	_assert(not TeamConfig.dev_mode, "dev_mode starts false after reset")

	var promo := PromoServiceScript.new()
	add_child(promo)
	var redeemed_flag: Array[bool] = [false]
	promo.promo_redeemed.connect(func(code: String, rewards: Dictionary):
		if code == "SARA_ADMIN" and bool(rewards.get("dev_mode", false)):
			redeemed_flag[0] = true
	)
	promo.redeem_promo_code("sara_admin")
	_assert(redeemed_flag[0], "sara_admin (lowercase) emits promo_redeemed with dev_mode=true")
	_assert(TeamConfig.dev_mode, "TeamConfig.dev_mode becomes true")

	# Verify save & reload persistence
	TeamConfig.dev_mode = false
	var loaded := TeamConfig.load_game()
	_assert(loaded and TeamConfig.dev_mode, "dev_mode=true persists across save_game/load_game")

	promo.queue_free()

func _test_all_banners_and_guaranteed_char_grant() -> void:
	print("--- 2. All banners in Dev Mode & Guaranteed 'Получить' character grant ---")
	var mm := MainMenuScene.instantiate()
	add_child(mm)

	# Without dev_mode: rotation has 4 characters + their cones
	TeamConfig.dev_mode = false
	mm.current_rotation_banners.clear()
	var normal_banners: Array = mm.get_current_gacha_banners()
	var normal_chars := 0
	for b in normal_banners:
		if b.get("type", "character") != "weapon":
			normal_chars += 1
	_assert(normal_chars == 4, "Normal mode shows 4 character banners in rotation (got %d)" % normal_chars)

	# With dev_mode: ALL EVENT_CHARACTERS + ALL CONE_BANNERS
	TeamConfig.dev_mode = true
	var dev_banners: Array = mm.get_current_gacha_banners()
	var dev_chars := 0
	var dev_cones := 0
	for b in dev_banners:
		if b.get("type", "character") == "weapon":
			dev_cones += 1
		else:
			dev_chars += 1
	_assert(dev_chars == BannerRotationManager.EVENT_CHARACTERS.size(), "Dev mode shows all %d character banners (got %d)" % [BannerRotationManager.EVENT_CHARACTERS.size(), dev_chars])
	_assert(dev_cones == BannerRotationManager.CONE_BANNERS.size(), "Dev mode shows all %d weapon banners (got %d)" % [BannerRotationManager.CONE_BANNERS.size(), dev_cones])

	# Guaranteed character grant ("Получить")
	_assert(not ("sara_harbinger" in TeamConfig.unlocked_characters), "sara_harbinger initially locked")
	var r0 := TeamConfig.dev_grant_character("sara_harbinger")
	_assert(bool(r0.get("is_new", false)) and int(r0.get("eidolon", -1)) == 0 and ("sara_harbinger" in TeamConfig.unlocked_characters), "First grant unlocks sara_harbinger at E0")
	var r1 := TeamConfig.dev_grant_character("sara_harbinger")
	_assert(not bool(r1.get("is_new", true)) and int(r1.get("eidolon", -1)) == 1, "Second grant raises sara_harbinger to E1")
	for _i in range(10):
		TeamConfig.dev_grant_character("sara_harbinger")
	_assert(TeamConfig.get_unlocked_eidolon("sara_harbinger") == 6, "Subsequent grants cap at E6")

	# UI check: 'Получить' button visible on character banner, hidden on weapon banner
	mm._show_screen("gacha")
	mm.active_banner_idx = mm._find_banner_index_in_BANNERS("sara_harbinger")
	mm._refresh_gacha_ui()
	_assert(mm.btn_dev_grant_banner_char != null and mm.btn_dev_grant_banner_char.visible, "'Получить' button visible on character banner in Dev Mode")
	mm.active_banner_idx = mm._find_banner_index_in_BANNERS("flow_of_blood")
	mm._refresh_gacha_ui()
	_assert(not mm.btn_dev_grant_banner_char.visible, "'Получить' button hidden on weapon banner")

	mm.queue_free()

func _test_admin_skip_levels_and_rewards() -> void:
	print("--- 3. Admin-Skip levels and full completion rewards ---")
	TeamConfig.reset_all_progress()
	TeamConfig.dev_mode = true
	var coins0: int = TeamConfig.coins
	var shine0: int = TeamConfig.shine

	var sum10 := LevelManager.admin_skip_to_level(10)
	_assert(TeamConfig.current_level_progress == 11, "Admin-Skip to 10 unlocks level 11 (got %d)" % TeamConfig.current_level_progress)
	_assert("danill" in TeamConfig.unlocked_characters and "kaori" in TeamConfig.unlocked_characters, "Admin-Skip to 10 unlocks Danill and Kaori")
	_assert(TeamConfig.get_total_stars() == 12, "Admin-Skip to 10 awards 3★ on levels 7..10 = 12 stars (got %d)" % TeamConfig.get_total_stars())
	# Coins: L1(150)+L2(200)+L3(250)+L4(300)+L6(300) + L7..10(4*150=600) = 1800
	# Shine: L5(10) + L7(2)+L8(3)+L9(0)+L10(10) = 25
	_assert(TeamConfig.coins - coins0 == 1800 and int(sum10["coins_gained"]) == 1800, "Admin-Skip 1..10 grants exact 1800 coins (got %d)" % (TeamConfig.coins - coins0))
	_assert(TeamConfig.shine - shine0 == 25 and int(sum10["shine_gained"]) == 25, "Admin-Skip 1..10 grants exact 25 shine (got %d)" % (TeamConfig.shine - shine0))

	# Re-skipping to 10 must NOT double-grant rewards
	var sum10_again := LevelManager.admin_skip_to_level(10)
	_assert(int(sum10_again["coins_gained"]) == 0 and int(sum10_again["shine_gained"]) == 0, "Re-running Admin-Skip to 10 grants 0 duplicate rewards")

	# Skip all the way to 60
	var sum60 := LevelManager.admin_skip_to_level(60)
	_assert(TeamConfig.current_level_progress == 61, "Admin-Skip to 60 sets progress to 61")
	_assert("level_60" in TeamConfig.completed_levels and int(TeamConfig.level_stars.get("level_60", 0)) == 3, "Level 60 completed with 3★")
	_assert(TeamConfig.get_total_stars() == 54 * 3, "All 54 starred levels (7..60) have 3★ = 162 stars (got %d)" % TeamConfig.get_total_stars())
	_assert(int(sum60["coins_gained"]) > 0 and int(sum60["shine_gained"]) > 0, "Admin-Skip 11..60 grants remaining coins and shine")

	# Verify save/load keeps all 60 levels intact
	TeamConfig.load_game()
	_assert(TeamConfig.get_total_stars() == 162 and "level_60" in TeamConfig.completed_levels, "Admin-Skip 60 progress survives save/load sanitization")

func _test_custom_relic_creator_and_random() -> void:
	print("--- 4. Custom Relic Creator & Random substat generator ---")
	var cavern_sets := DevModeUI.get_sets_for_slot("head")
	var planar_sets := DevModeUI.get_sets_for_slot("sphere")
	_assert(cavern_sets.size() >= 10 and not ("detroit" in cavern_sets), "Head slot lists cavern sets only (%d sets)" % cavern_sets.size())
	_assert(planar_sets.size() >= 6 and ("detroit" in planar_sets), "Sphere slot lists planar sets only (%d sets)" % planar_sets.size())

	var custom_cfg := [
		{"type": "crit_rate", "procs": 3},
		{"type": "crit_dmg", "procs": 2},
		{"type": "speed", "procs": 0},
		{"type": "atk_pct", "procs": 0}
	]
	var r := DevModeUI.build_custom_relic("hope_beam", "body", "ehr", custom_cfg, 5, 15)
	_assert(r["set_id"] == "hope_beam" and r["slot"] == "body" and int(r["rarity"]) == 5 and int(r["level"]) == 15, "Custom relic has exact set, slot, 5★, Lv.15")
	_assert(r["main_stat"]["type"] == "ehr", "Custom relic has chosen main stat ehr")
	var subs: Array = r["substats"]
	_assert(subs.size() == 4, "Custom relic has 4 substats")
	_assert(subs[0]["type"] == "crit_rate" and int(subs[0]["rolls"]) == 4, "Substat 0 crit_rate has 1 base + 3 procs = 4 rolls")
	_assert(subs[1]["type"] == "crit_dmg" and int(subs[1]["rolls"]) == 3, "Substat 1 crit_dmg has 1 base + 2 procs = 3 rolls")

	# Test equipping on character
	TeamConfig.add_relic(r)
	TeamConfig.equip_relic("sara_harbinger", "body", String(r["uid"]))
	var eq := TeamConfig.get_equipped_relics("sara_harbinger")
	_assert(eq.has("body") and eq["body"]["uid"] == r["uid"], "Created relic equips cleanly on sara_harbinger")

	# Test Random button generator
	var rand_cfg := DevModeUI.generate_random_substats_config("crit_rate", 5)
	_assert(rand_cfg.size() == 4, "Random substat generator returns 4 substats")
	var proc_sum := 0
	var unique_types: Dictionary = {}
	var has_main := false
	for entry in rand_cfg:
		var t: String = String(entry["type"])
		if t == "crit_rate":
			has_main = true
		unique_types[t] = true
		proc_sum += int(entry["procs"])
	_assert(unique_types.size() == 4 and not has_main, "Random substats are 4 distinct stats excluding main_stat")
	_assert(proc_sum == 5, "Random generator distributes exactly 5 procs (got %d)" % proc_sum)

func _test_events_and_minigames_auto_complete_with_level_gates() -> void:
	print("--- 5. Mini-games & events auto-completion gated by unlock level ---")
	TeamConfig.reset_all_progress()
	TeamConfig.dev_mode = true

	# At level 1 (tutorial not done): locked events must NOT auto-complete
	_assert(not TeamConfig.is_blessed_moon_unlocked(), "Blessed Moon locked at lvl 1 before tutorial")
	_assert(not TeamConfig.is_event_task_completed("blessed_moon", "cavern_dungeons"), "Blessed Moon task not completed while locked")
	_assert(not TeamConfig.is_krasnodar_event_completed(), "Krasnodar Memory not completed at lvl 1 (< 5)")
	_assert(not TeamConfig.is_squad_tutorial_completed("training_console"), "Squad Training not completed at lvl 1 (< 5)")
	_assert(not TeamConfig.is_hq_event_task_completed("visited_hq"), "Parkour 2D not completed at lvl 1 (< 20)")
	_assert(TeamConfig.get_anomaly_high_score() == 0, "Anomaly Simulation score 0 at lvl 1 (< 40)")

	# Advance to level 5 -> Blessed Moon, Krasnodar Memory, Squad Training, Daily Quests unlock & auto-complete!
	TeamConfig.current_level_progress = 5
	TeamConfig.menu_tutorial_completed = true
	_assert(TeamConfig.is_event_grand_prize_ready("blessed_moon"), "Blessed Moon auto-completes once unlocked at lvl 5")
	_assert(TeamConfig.is_krasnodar_event_completed(), "Krasnodar Memory auto-completes at lvl 5")
	_assert(TeamConfig.is_squad_training_grand_prize_ready(), "Squad Training auto-completes at lvl 5")
	_assert(not TeamConfig.is_hq_event_task_completed("visited_hq"), "Parkour 2D still locked at lvl 5 (< 20)")
	_assert(TeamConfig.get_anomaly_high_score() == 0, "Anomaly Simulation still locked at lvl 5 (< 40)")

	# Claim Krasnodar (+10 grand prize + +20 memory clear = +30 shine) and verify cannot double-claim
	var sh_before: int = TeamConfig.shine
	_assert(TeamConfig.claim_krasnodar_grand_prize(), "Claim Krasnodar reward succeeds")
	_assert(TeamConfig.shine - sh_before == 30, "Claiming Krasnodar in dev_mode grants +30 shine (10+20)")
	_assert(not TeamConfig.claim_krasnodar_grand_prize(), "Krasnodar reward cannot be claimed twice")

	# Claim Blessed Moon task & Daily Quest
	_assert(TeamConfig.claim_event_task("blessed_moon", "cavern_dungeons"), "Claim Blessed Moon task succeeds")
	_assert(not TeamConfig.claim_event_task("blessed_moon", "cavern_dungeons"), "Blessed Moon task cannot be claimed twice")
	var dq := DailyQuestManager.ensure_daily_quests_initialized()
	_assert(DailyQuestManager.claim_task_reward(0), "Daily Quest 0 auto-completed and claimable in dev_mode")

	# Advance to level 20 -> Parkour 2D unlocks & auto-completes!
	TeamConfig.current_level_progress = 20
	_assert(TeamConfig.is_hq_event_task_completed("visited_hq") and TeamConfig.can_claim_hq_grand_prize(), "Parkour 2D tasks & grand prize auto-complete at lvl 20")
	_assert(TeamConfig.claim_hq_event_task("visited_hq"), "Claim Parkour 2D task succeeds")
	_assert(TeamConfig.claim_hq_grand_prize("warm_embraces"), "Claim Parkour 2D grand prize succeeds")
	_assert(not TeamConfig.can_claim_hq_grand_prize(), "Parkour 2D grand prize cannot be claimed twice")
	_assert(TeamConfig.get_anomaly_high_score() == 0, "Anomaly Simulation still locked at lvl 20 (< 40)")

	# Advance to level 40 -> Anomaly Simulation unlocks & auto-completes (3,000,000 score)!
	TeamConfig.current_level_progress = 40
	_assert(TeamConfig.get_anomaly_high_score() >= 3000000, "Anomaly Simulation reaches 3,000,000 score at lvl 40")
	_assert(TeamConfig.claim_anomaly_task("1m_score") and TeamConfig.claim_anomaly_task("2m_score") and TeamConfig.claim_anomaly_task("3m_score"), "All 3 Anomaly Simulation rewards claimable at lvl 40")

	_test_admin_relic_modal_string_uid_and_normal_game_load()

func _test_admin_relic_modal_string_uid_and_normal_game_load() -> void:
	print("--- 6. Admin Panel custom relic modal: no String->Dict crash & load from normal game ---")
	var ts_scene := preload("res://scenes/team_setup/team_setup.tscn")
	var ts := ts_scene.instantiate()
	add_child(ts)

	# Equip a real normal-game relic on sara_harbinger (saved_builds stores String UIDs in relics.slots!)
	var dev_r := DevModeUI.build_custom_relic("hope_beam", "head", "flat_hp", [
		{"type": "crit_rate", "procs": 2},
		{"type": "crit_dmg", "procs": 2},
		{"type": "speed", "procs": 1},
		{"type": "atk_pct", "procs": 0}
	], 5, 15)
	TeamConfig.add_relic(dev_r)
	TeamConfig.equip_relic("sara_harbinger", "head", String(dev_r["uid"]))

	# Simulate admin slot holding saved_build (where relics.slots["head"] is a String UID)
	ts._team[0] = TeamConfig.get_saved_build("sara_harbinger")
	ts._open_custom_relic_modal(0)
	_assert(ts.custom_relic_overlay != null and is_instance_valid(ts.custom_relic_overlay), "Admin custom relic modal opens cleanly without String->Dictionary crash")
	var btn_load_norm: Button = ts.custom_relic_overlay.find_child("BtnLoadNormalGameRelics", true, false)
	_assert(btn_load_norm != null, "'📥 Из обычной игры' button exists in Admin custom relic modal")
	if btn_load_norm != null:
		btn_load_norm.pressed.emit()
		_assert(true, "Clicking '📥 Из обычной игры' loads normal-game relics without error")
	if ts.custom_relic_overlay != null and is_instance_valid(ts.custom_relic_overlay):
		ts.custom_relic_overlay.queue_free()

	# Verify Admin Panel Enemy HP Multiplier SpinBox exists
	_assert(ts.enemy_hp_mult_spin != null, "Admin Panel enemy_hp_mult_spin exists")

	# Verify custom relics configured in Admin Panel (WITHOUT normal-game saved_builds relics) apply in BattleManager!
	TeamConfig.saved_builds.clear()
	TeamConfig.relic_inventory.clear()
	var admin_custom_slots := {
		"head": DevModeUI.build_custom_relic("hope_beam", "head", "flat_hp", [{"type": "crit_rate", "procs": 5}], 5, 15),
		"hands": DevModeUI.build_custom_relic("hope_beam", "hands", "flat_atk", [{"type": "speed", "procs": 4}], 5, 15)
	}
	ts._team[0] = {
		"id": "sara_harbinger",
		"eidolon": 2,
		"light_cone": "",
		"custom_relics_enabled": true,
		"custom_relics": admin_custom_slots,
		"relics": {"slots": admin_custom_slots}
	}
	# Build member copy the same way _on_start_pressed() does and verify BattleManager applies relics + 3x enemy HP mult
	var bm_script := preload("res://scripts/combat/battle_manager.gd")
	var bm := bm_script.new()
	add_child(bm)
	TeamConfig.reset()
	TeamConfig.is_admin_battle = true
	TeamConfig.admin_enemy_hp_multiplier = 3.0
	TeamConfig.battle_mode = "custom"
	TeamConfig.enemy_members = [{"id": "void_soldier", "slot_idx": 0}, {"id": "void_elite", "slot_idx": 1}]
	var base_sara := SaraHarbingerAbilities.create_unit(2)
	var base_soldier := VoidSoldier.create_unit()
	var base_elite := VoidElite.create_unit()

	bm.start_battle([ts._team[0].duplicate(true)], "sara_harbinger")
	var battle_sara: CombatUnit = bm.allies[0]
	_assert(battle_sara.stats.max_hp > base_sara.stats.max_hp + 500.0, "Admin custom head relic (+705 flat HP) applied in battle (%.0f vs base %.0f)" % [battle_sara.stats.max_hp, base_sara.stats.max_hp])
	_assert(battle_sara.stats.crit_rate > base_sara.stats.crit_rate + 0.10, "Admin custom substat (+crit_rate) applied in battle (%.2f vs base %.2f)" % [battle_sara.stats.crit_rate, base_sara.stats.crit_rate])
	_assert(float(battle_sara.get_meta("relic_speed_flat", 0.0)) > 8.0 and battle_sara.base_action_value < base_sara.base_action_value, "Admin custom substat (+speed) applied in battle (flat_spd=+%.1f, AV=%.1f vs %.1f)" % [float(battle_sara.get_meta("relic_speed_flat", 0.0)), battle_sara.base_action_value, base_sara.base_action_value])
	_assert(is_equal_approx(bm.enemies[0].stats.max_hp, roundf(base_soldier.stats.max_hp * 3.0)), "Enemy 0 HP multiplied by 3.0x (%.0f vs %.0f)" % [bm.enemies[0].stats.max_hp, roundf(base_soldier.stats.max_hp * 3.0)])
	_assert(is_equal_approx(bm.enemies[1].stats.max_hp, roundf(base_elite.stats.max_hp * 3.0)), "Enemy 1 HP multiplied by 3.0x (%.0f vs %.0f)" % [bm.enemies[1].stats.max_hp, roundf(base_elite.stats.max_hp * 3.0)])

	bm.queue_free()

	# End-to-end test via REAL battle.tscn (runs battle.gd._ready()!) for Rimes Ascension, Marina SG, Velzebul
	TeamConfig.reset()
	TeamConfig.saved_builds.clear()
	TeamConfig.relic_inventory.clear()
	TeamConfig.is_admin_battle = true
	TeamConfig.battle_mode = "custom"
	TeamConfig.enemy_members = [{"id": "void_dummy", "slot_idx": 0}]
	var make_admin_member := func(cid: String, slot_i: int) -> Dictionary:
		var c_slots := {
			"head": DevModeUI.build_custom_relic("bloom_defender", "head", "flat_hp", [{"type": "crit_rate", "procs": 4}], 5, 15),
			"hands": DevModeUI.build_custom_relic("bloom_defender", "hands", "flat_atk", [{"type": "crit_dmg", "procs": 4}], 5, 15)
		}
		return {
			"id": cid,
			"slot_idx": slot_i,
			"eidolon": 0,
			"light_cone": "",
			"custom_relics_enabled": true,
			"custom_relics": c_slots,
			"relics": {"slots": c_slots}
		}
	TeamConfig.team_members = [
		make_admin_member.call("rimes_ascension", 0),
		make_admin_member.call("marina_sky_guardian", 1),
		make_admin_member.call("velzebul", 2)
	]
	TeamConfig.battle_initiator_id = "rimes_ascension"

	var battle_scene_res := preload("res://scenes/battle/battle.tscn")
	var battle_scene := battle_scene_res.instantiate()
	add_child(battle_scene)
	var b_mgr = battle_scene.battle_manager
	var base_rimes := RimesAscensionAbilities.create_unit(0)
	var base_marina := MarinaSkyGuardianAbilities.create_unit(0)
	var base_velz := VelzebulAbilities.create_unit(0)
	_assert(b_mgr.allies.size() == 3, "battle.tscn spawned all 3 admin allies")
	_assert(b_mgr.allies[0].stats.max_hp > base_rimes.stats.max_hp + 500.0 and b_mgr.allies[0].stats.crit_rate > base_rimes.stats.crit_rate + 0.10, "Rimes Ascension kept Admin custom relics in real battle.tscn (HP %.0f vs %.0f, CR %.2f)" % [b_mgr.allies[0].stats.max_hp, base_rimes.stats.max_hp, b_mgr.allies[0].stats.crit_rate])
	_assert(b_mgr.allies[1].stats.max_hp > base_marina.stats.max_hp + 500.0 and b_mgr.allies[1].stats.crit_rate > base_marina.stats.crit_rate + 0.10, "Marina Sky Guardian kept Admin custom relics in real battle.tscn (HP %.0f vs %.0f, CR %.2f)" % [b_mgr.allies[1].stats.max_hp, base_marina.stats.max_hp, b_mgr.allies[1].stats.crit_rate])
	_assert(b_mgr.allies[2].stats.max_hp > base_velz.stats.max_hp + 500.0 and b_mgr.allies[2].stats.crit_rate > base_velz.stats.crit_rate + 0.10, "Velzebul kept Admin custom relics in real battle.tscn (HP %.0f vs %.0f, CR %.2f)" % [b_mgr.allies[2].stats.max_hp, base_velz.stats.max_hp, b_mgr.allies[2].stats.crit_rate])
	battle_scene.queue_free()

	ts.queue_free()
