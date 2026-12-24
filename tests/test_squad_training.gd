extends Node

var tests_passed: int = 0
var tests_failed: int = 0

func _ready() -> void:
	print("\n========================================================")
	print("  ЗАПУСК ТЕСТОВ: РАЗДЕЛ «ОБУЧЕНИЕ» И ЗНАКОМСТВО С ОТРЯДАМИ")
	print("========================================================\n")
	
	test_1_squad_training_event_data_structure()
	test_2_squad_training_rewards_flow()
	test_3_unclaimed_rewards_integration()
	test_4_level_manager_training_console_setup()
	test_5_level_manager_training_dot_setup()
	test_6_level_manager_training_followup_setup()
	test_7_main_menu_training_ui_elements()
	test_8_battle_manager_training_spawn()
	test_9_training_battle_scene_instantiation()
	test_10_console_tutorial_flow_waits_for_action_use_and_turn_starts()
	test_11_kaori_ult_not_aoe()
	test_12_group_and_support_ult_targeting()
	await test_13_followup_step_1_flow()
	test_14_followup_combo_mechanics()
	await test_15_followup_step_6_advances_when_lenskaya_active()
	
	print("\n--------------------------------------------------------")
	print("  РЕЗУЛЬТАТ: Пройдено: %d / %d  (Ошибок: %d)" % [tests_passed, tests_passed + tests_failed, tests_failed])
	print("========================================================\n")
	
	if tests_failed > 0:
		get_tree().quit(1)
	else:
		get_tree().quit(0)

func _assert_true(cond: bool, test_name: String, msg: String = "") -> void:
	if cond:
		tests_passed += 1
		print("  [PASS] %s" % test_name)
	else:
		tests_failed += 1
		print("  [FAIL] %s: %s" % [test_name, msg])

func test_1_squad_training_event_data_structure() -> void:
	TeamConfig.reset_all_progress()
	var ev_data = TeamConfig.event_data.get("squad_training", {})
	_assert_true(not ev_data.is_empty(), "test_1_squad_training_event_data_structure", "event_data.squad_training missing")
	_assert_true(ev_data.has("completed_tutorials"), "test_1_squad_training_has_completed_list")
	_assert_true(ev_data.has("claimed_tutorials"), "test_1_squad_training_has_claimed_list")
	_assert_true(ev_data.has("grand_prize_claimed"), "test_1_squad_training_has_grand_prize_claimed")

func test_2_squad_training_rewards_flow() -> void:
	TeamConfig.reset_all_progress()
	var initial_shine = TeamConfig.shine
	
	_assert_true(not TeamConfig.is_squad_tutorial_completed("training_console"), "test_2_initial_not_completed")
	_assert_true(not TeamConfig.is_squad_tutorial_claimed("training_console"), "test_2_initial_not_claimed")
	
	# Прохождение 1 курса (Консоль)
	TeamConfig.complete_squad_tutorial("training_console")
	_assert_true(TeamConfig.is_squad_tutorial_completed("training_console"), "test_2_console_completed")
	_assert_true(not TeamConfig.is_squad_tutorial_claimed("training_console"), "test_2_console_unclaimed")
	
	# Получение награды за 1 курс
	var res1 = TeamConfig.claim_squad_tutorial_reward("training_console")
	_assert_true(res1, "test_2_claim_console_success")
	_assert_true(TeamConfig.shine == initial_shine + 5, "test_2_shine_plus_5_after_console")
	_assert_true(TeamConfig.is_squad_tutorial_claimed("training_console"), "test_2_console_marked_claimed")
	
	# Прохождение и получение наград за 2 и 3 курсы
	TeamConfig.complete_squad_tutorial("training_dot")
	TeamConfig.claim_squad_tutorial_reward("training_dot")
	_assert_true(TeamConfig.shine == initial_shine + 10, "test_2_shine_plus_10_after_dot")
	
	_assert_true(not TeamConfig.is_squad_training_grand_prize_ready(), "test_2_gp_not_ready_at_2_of_3")
	
	TeamConfig.complete_squad_tutorial("training_followup")
	TeamConfig.claim_squad_tutorial_reward("training_followup")
	_assert_true(TeamConfig.shine == initial_shine + 15, "test_2_shine_plus_15_after_followup")
	
	# Проверка Главной награды (Grand Prize)
	_assert_true(TeamConfig.is_squad_training_grand_prize_ready(), "test_2_gp_ready_at_3_of_3")
	_assert_true(not TeamConfig.is_squad_training_grand_prize_claimed(), "test_2_gp_not_claimed_yet")
	
	var gp_res = TeamConfig.claim_squad_training_grand_prize()
	_assert_true(gp_res, "test_2_gp_claimed_success")
	_assert_true(TeamConfig.shine == initial_shine + 20, "test_2_total_shine_plus_20")
	_assert_true(TeamConfig.is_squad_training_grand_prize_claimed(), "test_2_gp_marked_claimed")

func test_3_unclaimed_rewards_integration() -> void:
	TeamConfig.reset_all_progress()
	_assert_true(not TeamConfig.has_unclaimed_squad_training_rewards(), "test_3_initial_no_unclaimed")
	
	TeamConfig.complete_squad_tutorial("training_console")
	_assert_true(TeamConfig.has_unclaimed_squad_training_rewards(), "test_3_unclaimed_after_completion")
	_assert_true(TeamConfig.has_unclaimed_event_rewards(), "test_3_event_unclaimed_includes_squad_training")
	
	TeamConfig.claim_squad_tutorial_reward("training_console")
	_assert_true(not TeamConfig.has_unclaimed_squad_training_rewards(), "test_3_no_unclaimed_after_claim")

func test_4_level_manager_training_console_setup() -> void:
	var bm = BattleManager.new()
	add_child(bm)
	
	LevelManager.setup_level_battle("training_console", bm)
	_assert_true(LevelManager.is_tutorial, "test_4_is_tutorial_true")
	_assert_true(bm.skill_points == 3, "test_4_sp_is_3")
	_assert_true(bm.enemies.size() == 1, "test_4_console_one_elite")
	_assert_true(bm.enemies[0].has_meta("min_hp_clamp"), "test_4_elite_has_min_hp_clamp")
	
	bm.queue_free()

func test_5_level_manager_training_dot_setup() -> void:
	var bm = BattleManager.new()
	add_child(bm)
	
	LevelManager.setup_level_battle("training_dot", bm)
	_assert_true(bm.enemies.size() == 3, "test_5_dot_three_enemies")
	for e in bm.enemies:
		_assert_true(e.has_meta("min_hp_clamp"), "test_5_enemies_have_clamp")
		_assert_true(e.has_meta("shoji_burn_turns"), "test_5_enemy_shoji_burn")
		_assert_true(int(e.get_meta("naama_intox_stacks", 0)) > 0, "test_5_enemy_naama_intox")
	
	bm.queue_free()

func test_6_level_manager_training_followup_setup() -> void:
	var bm = BattleManager.new()
	add_child(bm)
	
	LevelManager.setup_level_battle("training_followup", bm)
	_assert_true(bm.enemies.size() == 3, "test_6_followup_three_enemies")
	for e in bm.enemies:
		_assert_true(e.has_meta("min_hp_clamp"), "test_6_followup_has_clamp")
	
	bm.queue_free()

func test_7_main_menu_training_ui_elements() -> void:
	var scene = load("res://scenes/main_menu/main_menu.tscn")
	_assert_true(scene != null, "test_7_main_menu_scene_loads")
	var menu = scene.instantiate()
	add_child(menu)
	
	_assert_true(menu.btn_menu_training != null, "test_7_btn_menu_training_exists")
	_assert_true(menu.btn_header_training != null, "test_7_btn_header_training_exists")
	_assert_true(menu.training_screen != null, "test_7_training_screen_exists")
	_assert_true(menu.btn_tab_training != null, "test_7_btn_tab_training_exists")
	_assert_true(menu.events_training_container != null, "test_7_events_training_container_exists")
	_assert_true(menu.events_training_goto_btn != null, "test_7_events_training_goto_btn_exists")
	_assert_true(menu.training_card_console_btn != null, "test_7_training_card_console_btn_exists")
	_assert_true(menu.training_card_dot_btn != null, "test_7_training_card_dot_btn_exists")
	_assert_true(menu.training_card_followup_btn != null, "test_7_training_card_followup_btn_exists")
	_assert_true(menu.training_gp_btn != null, "test_7_training_gp_btn_exists")
	
	menu.queue_free()

func test_8_battle_manager_training_spawn() -> void:
	TeamConfig.reset()
	TeamConfig.battle_mode = "training_console"
	TeamConfig.selected_level_id = "training_console"
	_assert_true(TeamConfig.selected_level_id == "training_console", "test_8_selected_level_id_valid")
	
	var bm = BattleManager.new()
	add_child(bm)
	
	var team = [
		TeamConfig.get_saved_build("sara_admin"),
		TeamConfig.get_saved_build("arseniy_admin"),
		TeamConfig.get_saved_build("isaac_admin"),
		TeamConfig.get_saved_build("dasha_admin")
	]
	bm.start_battle(team, "sara_admin")
	_assert_true(bm.enemies.size() == 1, "test_8_start_battle_spawns_enemies_for_training")
	_assert_true(bm.allies.size() == 4, "test_8_start_battle_has_4_allies")
	
	bm.queue_free()

func test_9_training_battle_scene_instantiation() -> void:
	# 1. training_console
	TeamConfig.reset()
	TeamConfig.battle_mode = "training_console"
	TeamConfig.selected_level_id = "training_console"
	TeamConfig.team_members = [
		TeamConfig.get_saved_build("sara_admin"),
		TeamConfig.get_saved_build("arseniy_admin"),
		TeamConfig.get_saved_build("isaac_admin"),
		TeamConfig.get_saved_build("dasha_admin")
	]
	TeamConfig.battle_initiator_id = "sara_admin"
	
	var battle_scene = load("res://scenes/battle/battle.tscn").instantiate()
	add_child(battle_scene)
	
	_assert_true(battle_scene != null, "test_9_console_battle_scene_instantiated")
	_assert_true(battle_scene.battle_manager != null, "test_9_console_battle_manager_exists")
	_assert_true(battle_scene.battle_manager.allies.size() == 4, "test_9_console_allies_count_is_4")
	_assert_true(battle_scene.battle_manager.enemies.size() == 1, "test_9_console_enemies_count_is_1")
	_assert_true(LevelManager.is_tutorial, "test_9_console_is_tutorial_active")
	_assert_true(LevelManager.tut_step == 1, "test_9_console_tut_step_is_1")
	battle_scene.queue_free()

	# 2. training_dot
	TeamConfig.reset()
	TeamConfig.battle_mode = "training_dot"
	TeamConfig.selected_level_id = "training_dot"
	TeamConfig.team_members = [
		TeamConfig.get_saved_build("naama"),
		TeamConfig.get_saved_build("shoji"),
		TeamConfig.get_saved_build("jeff"),
		TeamConfig.get_saved_build("milena")
	]
	TeamConfig.battle_initiator_id = "naama"
	var battle_scene_dot = load("res://scenes/battle/battle.tscn").instantiate()
	add_child(battle_scene_dot)
	_assert_true(battle_scene_dot.battle_manager.enemies.size() == 3, "test_9_dot_enemies_count_is_3")
	_assert_true(LevelManager.is_tutorial, "test_9_dot_is_tutorial_active")
	battle_scene_dot.queue_free()

	# 3. training_followup
	TeamConfig.reset()
	TeamConfig.battle_mode = "training_followup"
	TeamConfig.selected_level_id = "training_followup"
	TeamConfig.team_members = [
		TeamConfig.get_saved_build("lenskaya"),
		TeamConfig.get_saved_build("sanguinia"),
		TeamConfig.get_saved_build("jeff"),
		TeamConfig.get_saved_build("joan")
	]
	TeamConfig.battle_initiator_id = "lenskaya"
	var battle_scene_fu = load("res://scenes/battle/battle.tscn").instantiate()
	add_child(battle_scene_fu)
	_assert_true(battle_scene_fu.battle_manager.enemies.size() == 3, "test_9_fu_enemies_count_is_3")
	_assert_true(LevelManager.is_tutorial, "test_9_fu_is_tutorial_active")
	battle_scene_fu.queue_free()

func test_10_console_tutorial_flow_waits_for_action_use_and_turn_starts() -> void:
	TeamConfig.reset()
	TeamConfig.battle_mode = "training_console"
	TeamConfig.selected_level_id = "training_console"
	TeamConfig.team_members = [
		TeamConfig.get_saved_build("sara_admin"),
		TeamConfig.get_saved_build("arseniy_admin"),
		TeamConfig.get_saved_build("isaac_admin"),
		TeamConfig.get_saved_build("dasha_admin")
	]
	TeamConfig.battle_initiator_id = "sara_admin"
	
	var battle_scene = load("res://scenes/battle/battle.tscn").instantiate()
	add_child(battle_scene)
	
	LevelManager.tut_step = 2
	LevelManager.on_action_pressed("skill_q", battle_scene)
	# Нажатие на кнопку Q не должно преждевременно переключать шаг на Арсения!
	_assert_true(LevelManager.tut_step == 2, "test_10_step_remains_2_on_skill_q_press")
	_assert_true(not battle_scene.btn_skill.disabled, "test_10_btn_skill_enabled_for_confirmation")
	
	# Шаг переключается на 3 только когда начинается ход Арсения:
	var arseniy_unit = battle_scene.battle_manager.allies[1]
	LevelManager.on_turn_started(arseniy_unit, battle_scene)
	_assert_true(LevelManager.tut_step == 3, "test_10_step_advances_to_3_on_arseniy_turn_started")
	
	# Нажатие на Q Арсения в шаге 3 не переключает шаг на 4:
	LevelManager.on_action_pressed("skill_q", battle_scene)
	_assert_true(LevelManager.tut_step == 3, "test_10_step_remains_3_on_arseniy_q_press")
	
	# Шаг переключается на 4 только когда начинается ход Айзека:
	var isaac_unit = battle_scene.battle_manager.allies[2]
	LevelManager.on_turn_started(isaac_unit, battle_scene)
	_assert_true(LevelManager.tut_step == 4, "test_10_step_advances_to_4_on_isaac_turn_started")
	
	# Нажатие на E Айзека не переключает на ульту Сары:
	LevelManager.on_action_pressed("skill_e", battle_scene)
	_assert_true(LevelManager.tut_step == 4, "test_10_step_remains_4_on_isaac_e_press")
	
	# Использование E Айзека через on_action_used переключает на 5 шаг (после анимации):
	LevelManager.on_action_used("skill_e", isaac_unit, battle_scene)
	# Шаг переключится по таймеру, проверяем логику
	_assert_true(LevelManager.tut_step == 4, "test_10_step_waits_for_action_finish")
	
	battle_scene.queue_free()

func test_11_kaori_ult_not_aoe() -> void:
	TeamConfig.reset()
	TeamConfig.battle_mode = "level_3"
	TeamConfig.selected_level_id = "level_3"
	TeamConfig.team_members = [
		TeamConfig.get_saved_build("kaori"),
		TeamConfig.get_saved_build("vika"),
		TeamConfig.get_saved_build("dotseva"),
		TeamConfig.get_saved_build("sara")
	]
	TeamConfig.battle_initiator_id = "kaori"
	
	var battle_scene = load("res://scenes/battle/battle.tscn").instantiate()
	add_child(battle_scene)
	
	var kaori = battle_scene.battle_manager.allies[0]
	battle_scene.battle_manager.current_unit = kaori
	battle_scene._target_mode = "ult"
	
	var primary_target = battle_scene.battle_manager.enemies[0]
	var secondaries = battle_scene._get_affected_secondary_targets(primary_target)
	# Каори — персонаж Пути Охоты, вторичные цели должны быть пустыми!
	_assert_true(secondaries.is_empty(), "test_11_kaori_ult_secondaries_empty")
	
	battle_scene.queue_free()

func test_12_group_and_support_ult_targeting() -> void:
	TeamConfig.reset()
	TeamConfig.battle_mode = "training_console"
	TeamConfig.selected_level_id = "training_console"
	TeamConfig.team_members = [
		TeamConfig.get_saved_build("sara_admin"),
		TeamConfig.get_saved_build("arseniy_admin"),
		TeamConfig.get_saved_build("isaac_admin"),
		TeamConfig.get_saved_build("dasha_admin")
	]
	TeamConfig.battle_initiator_id = "sara_admin"
	
	var battle_scene = load("res://scenes/battle/battle.tscn").instantiate()
	add_child(battle_scene)
	
	var sara_admin = battle_scene.battle_manager.allies[0]
	battle_scene.battle_manager.current_unit = sara_admin
	battle_scene._target_mode = "ult"
	
	# Ультимейт Сары: Права подсвечивает союзников Консоли:
	var secondaries = battle_scene._get_affected_secondary_targets(sara_admin)
	_assert_true(secondaries.size() == 3, "test_12_sara_admin_highlights_3_console_allies")
	
	# Проверка союзного таргетинга:
	_assert_true(battle_scene._is_ally_targeting_ult(sara_admin), "test_12_sara_admin_is_ally_targeting_ult")
	
	battle_scene.queue_free()

func test_13_followup_step_1_flow() -> void:
	TeamConfig.reset()
	TeamConfig.battle_mode = "training_followup"
	TeamConfig.selected_level_id = "training_followup"
	TeamConfig.team_members = [
		TeamConfig.get_saved_build("lenskaya"),
		TeamConfig.get_saved_build("sanguinia"),
		TeamConfig.get_saved_build("jeff"),
		TeamConfig.get_saved_build("joan")
	]
	TeamConfig.battle_initiator_id = "lenskaya"
	
	var battle_scene = load("res://scenes/battle/battle.tscn").instantiate()
	add_child(battle_scene)
	
	_assert_true(LevelManager.tut_step == 1, "test_13_step_1_initially")
	_assert_true(not LevelManager.is_ult_allowed_in_tutorial("sanguinia"), "test_13_sanguinia_ult_blocked_step_1")
	_assert_true(not LevelManager.is_ult_allowed_in_tutorial("lenskaya"), "test_13_lenskaya_ult_blocked_step_1")
	
	# Simulate clicking "В атаку ➔" callback
	battle_scene.battle_manager.remove_meta("tutorial_paused")
	battle_scene.btn_skill.disabled = false
	
	# Click Q
	battle_scene._on_skill_pressed()
	_assert_true(battle_scene._target_mode == "group_skill", "test_13_target_mode_is_group_skill")
	
	# Confirm Q
	battle_scene._confirm_group_action()
	
	# Await timeout for step 2 progression
	await get_tree().create_timer(1.5).timeout
	_assert_true(LevelManager.tut_step == 2, "test_13_step_advances_to_2_after_lenskaya_q")
	_assert_true(not battle_scene.btn_skill_e.disabled, "test_13_sanguinia_skill_e_enabled_step_2")
	
	battle_scene.queue_free()

func test_14_followup_combo_mechanics() -> void:
	LevelManager.current_level_id = "training_followup"
	LevelManager.tut_step = 4
	_assert_true(LevelManager.is_ult_allowed_in_tutorial("lenskaya"), "test_14_step_4_lenskaya_ult_allowed")
	_assert_true(not LevelManager.is_ult_allowed_in_tutorial("sanguinia"), "test_14_step_4_sanguinia_ult_blocked")
	
	LevelManager.tut_step = 5
	_assert_true(LevelManager.is_ult_allowed_in_tutorial("sanguinia"), "test_14_step_5_sanguinia_ult_allowed")
	_assert_true(not LevelManager.is_ult_allowed_in_tutorial("lenskaya"), "test_14_step_5_lenskaya_ult_blocked")
	
	LevelManager.tut_step = 7
	_assert_true(not LevelManager.is_ult_allowed_in_tutorial("sanguinia"), "test_14_step_7_ult_blocked")
	
	TeamConfig.reset()
	TeamConfig.battle_mode = "training_followup"
	TeamConfig.selected_level_id = "training_followup"
	TeamConfig.team_members = [
		TeamConfig.get_saved_build("lenskaya"),
		TeamConfig.get_saved_build("sanguinia"),
		TeamConfig.get_saved_build("jeff"),
		TeamConfig.get_saved_build("joan")
	]
	TeamConfig.battle_initiator_id = "lenskaya"
	
	var battle_scene = load("res://scenes/battle/battle.tscn").instantiate()
	add_child(battle_scene)
	var bm: BattleManager = battle_scene.battle_manager
	var lenskaya: CombatUnit = bm.allies[0]
	var sanguinia: CombatUnit = bm.allies[1]
	var jeff: CombatUnit = bm.allies[2]
	var boss: CombatUnit = bm.enemies[1]
	
	# Проверка механики Особого гостя и срабатывания бонус-атаки при достижении 9 стаков
	SanguiniaAbilities.execute_skill_e(sanguinia, boss, bm)
	_assert_true(boss.has_meta("sanguinia_special_guest_charges"), "test_14_boss_has_special_guest")
	boss.set_meta("sanguinia_special_guest_charges", 10)
	
	# Джефф атакует Особого гостя -> заряды падают до 9, вызывая бонус-атаку Сангинии
	var prev_fua_count = bm.current_fua_sequence_id
	SanguiniaAbilities.on_ally_attack_action_performed(jeff, bm, boss)
	_assert_true(boss.get_meta("sanguinia_special_guest_charges", 0) == 9, "test_14_charges_drop_to_9")
	_assert_true(bm.current_fua_sequence_id > prev_fua_count, "test_14_sanguinia_fua_triggered_at_9")
	
	# Проверка ультимейта Ленской («Жало»)
	LenskayaAbilities.execute_ultimate(lenskaya, boss, bm)
	_assert_true(lenskaya.get_meta("lenskaya_stinger_turns", 0) == 3, "test_14_lenskaya_enters_stinger")
	
	# Проверка ультимейта Сангинии (призыв «Готовьтесь...» и «Заселение!»)
	SanguiniaAbilities.execute_ultimate(sanguinia, bm)
	var prep_found: bool = false
	var settlement_count: int = 0
	for summon in bm.sanguinia_summons:
		if summon.id == "sanguinia_prep":
			prep_found = true
			_assert_true(summon.action_value == 19.0, "test_14_prep_av_is_19")
		elif summon.id == "sanguinia_settlement":
			settlement_count += 1
	_assert_true(prep_found, "test_14_sanguinia_prep_summoned")
	_assert_true(settlement_count == 3, "test_14_settlement_count_is_3")
	
	# Проверка текстур иконок шкалы действий для сущностей Сангинии
	_assert_true(CharacterRegistry.get_character_splash("sanguinia_prep") != null, "test_14_prep_has_splash_texture")
	_assert_true(CharacterRegistry.get_character_splash("sanguinia_settlement") != null, "test_14_settlement_has_splash_texture")
	
	# Проверка кнопки 2х ускорения
	_assert_true(is_instance_valid(battle_scene.btn_speed), "test_14_btn_speed_exists")
	_assert_true(Engine.time_scale == 1.0, "test_14_time_scale_initial_1x")
	battle_scene._on_speed_toggle_pressed()
	_assert_true(Engine.time_scale == 2.0, "test_14_time_scale_2x")
	_assert_true(battle_scene.btn_speed.text.begins_with("2x"), "test_14_btn_speed_shows_2x")
	battle_scene._on_speed_toggle_pressed()
	_assert_true(Engine.time_scale == 1.0, "test_14_time_scale_back_to_1x")
	
	# Проверка снятия min_hp_clamp на шаге 7
	LevelManager.tut_step = 7
	_assert_true(boss.has_meta("min_hp_clamp"), "test_14_boss_has_clamp_before_step_7")
	LevelManager.on_action_used("skill_q", lenskaya, battle_scene)
	_assert_true(not boss.has_meta("min_hp_clamp"), "test_14_clamp_removed_on_step_7_skill_q")
	
	battle_scene.queue_free()

func test_15_followup_step_6_advances_when_lenskaya_active() -> void:
	TeamConfig.reset()
	TeamConfig.battle_mode = "training_followup"
	TeamConfig.selected_level_id = "training_followup"
	TeamConfig.team_members = [
		TeamConfig.get_saved_build("lenskaya"),
		TeamConfig.get_saved_build("sanguinia"),
		TeamConfig.get_saved_build("jeff"),
		TeamConfig.get_saved_build("joan")
	]
	TeamConfig.battle_initiator_id = "lenskaya"

	var battle_scene = load("res://scenes/battle/battle.tscn").instantiate()
	add_child(battle_scene)
	await get_tree().create_timer(0.5).timeout

	var bm: BattleManager = battle_scene.battle_manager
	var lenskaya: CombatUnit = bm.allies[0]
	var sanguinia: CombatUnit = bm.allies[1]

	# Симулируем состояние шага 5: призваны сущности Сангинии («Готовьтесь...» AV 19)
	LevelManager.tut_step = 5
	bm.set_meta("tutorial_paused", true)
	SanguiniaAbilities.execute_ultimate(sanguinia, bm)

	# Симулируем ситуацию, когда активным юнитом является Ленская
	bm.current_unit = lenskaya
	bm._waiting_for_player = true
	lenskaya.action_value = lenskaya.base_action_value

	# Инициализируем шаг 6
	LevelManager._run_step_tf(6, battle_scene)
	_assert_true(LevelManager.tut_step == 6, "test_15_step_is_6")

	# Нажимаем "В бой ➔"
	LevelManager._on_next_pressed(battle_scene)

	# Ждем продвижения Ленской сущностью «Готовьтесь...» и перехода на шаг 7
	await get_tree().create_timer(1.2).timeout
	_assert_true(LevelManager.tut_step == 7, "test_15_step_advances_to_7_after_next_pressed", "Шаг 6 не переключился на 7 при активной Ленской!")
	_assert_true(not battle_scene.btn_skill.disabled, "test_15_skill_q_unlocked_on_step_7")
	_assert_true(bm.current_unit == lenskaya, "test_15_current_unit_is_lenskaya_on_step_7")

	battle_scene.queue_free()

