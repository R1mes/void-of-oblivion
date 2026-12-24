class_name TestParkour
extends Node

const ParkourGameScript = preload("res://scenes/parkour_event/parkour_game.gd")

var _passed_count: int = 0
var _failed_count: int = 0

func _assert_true(cond: bool, msg: String) -> void:
	if cond:
		_passed_count += 1
		print("  [PASS] %s" % msg)
	else:
		_failed_count += 1
		print("  [FAIL] %s" % msg)

func _ready() -> void:
	print("\n========================================================")
	print("  ЗАПУСК ТЕСТОВ: 2D ПАРКУР ПАМЯТИ И МЕХАНИКИ ПРЫЖКОВ")
	print("========================================================\n")
	
	test_1_jump_clearance_physics_math()
	test_2_parkour_scene_initialization()
	test_3_double_jump_crystal_and_bounce_mechanics()
	test_4_checkpoints_and_abyss_respawn()
	test_5_finish_altar_and_event_rewards()
	
	print("\n--------------------------------------------------------")
	print("  РЕЗУЛЬТАТ: Пройдено: %d / %d  (Ошибок: %d)" % [_passed_count, _passed_count + _failed_count, _failed_count])
	print("========================================================\n")
	
	if _failed_count == 0:
		get_tree().quit(0)
	else:
		get_tree().quit(1)

func test_1_jump_clearance_physics_math() -> void:
	var g: float = ParkourGameScript.GRAVITY
	var vx: float = ParkourGameScript.BASE_SPEED
	var vy: float = ParkourGameScript.JUMP_VELOCITY
	var dvy: float = ParkourGameScript.DOUBLE_JUMP_VELOCITY
	var bvy: float = ParkourGameScript.BOUNCE_VELOCITY
	
	# Одиночный прыжок
	var h1: float = (vy * vy) / (2.0 * g)
	var t1: float = 2.0 * (-vy / g)
	var dist1: float = vx * t1
	
	_assert_true(h1 >= 98.0 and h1 <= 100.0, "Single jump peak height is ~98.8 px (got %.2f px)" % h1)
	_assert_true(dist1 >= 230.0 and dist1 <= 240.0, "Single jump reach is ~233.5 px (got %.2f px)" % dist1)
	
	# Сектор 1: зазоры между платформами 110-120 px, подъем +30 px
	var max_gap_sector_1: float = 120.0
	_assert_true(dist1 >= max_gap_sector_1 * 1.8, "Single jump easily clears Sector 1 gap with >80%% safety margin")
	
	# Двойной прыжок
	var h2: float = (dvy * dvy) / (2.0 * g)
	var total_h: float = h1 + h2
	var total_dist: float = dist1 + vx * (-dvy / g)
	
	_assert_true(total_h >= 185.0, "Double jump total height exceeds 185 px (got %.2f px)" % total_h)
	_assert_true(total_dist >= 340.0, "Double jump horizontal reach exceeds 340 px (got %.2f px)" % total_dist)
	
	# Батут
	var h_bounce: float = (bvy * bvy) / (2.0 * g)
	_assert_true(h_bounce >= 235.0, "Bounce pad launch height is ~236 px (got %.2f px)" % h_bounce)
	_assert_true(h_bounce > 170.0, "Bounce pad easily clears Sector 2 upper ledge elevation of 170 px")

func test_2_parkour_scene_initialization() -> void:
	var scene = load("res://scenes/parkour_event/parkour_game.tscn")
	_assert_true(scene != null, "parkour_game.tscn exists and loads successfully")
	
	var game = scene.instantiate()
	add_child(game)
	await get_tree().process_frame
	
	_assert_true(game.player != null, "ParkourPlayer CharacterBody2D instantiated")
	_assert_true(game.camera != null, "Camera2D configured and attached to player")
	_assert_true(game.hud_layer != null, "ParkourHUD CanvasLayer created")
	_assert_true(game.platforms_container != null, "Platforms container created")
	_assert_true(game.bounce_pads.size() >= 2, "At least 2 bounce pads created in course (got %d)" % game.bounce_pads.size())
	_assert_true(game.crumbling_platforms.size() >= 3, "At least 3 crumbling platforms created in course (got %d)" % game.crumbling_platforms.size())
	_assert_true(game.speed_gates.size() >= 1, "Speed gate created in course")
	_assert_true(game.checkpoints.size() >= 3, "At least 3 checkpoints created in course")
	_assert_true(game.star_pickups.size() == 10, "10 Starlight Shards placed across course")
	_assert_true(game.double_jump_crystal != null, "Double Jump Crystal placed in Sector 1")
	_assert_true(game.finish_altar != null, "Finish Altar placed at Summit")
	
	game.queue_free()
	await get_tree().process_frame

func test_3_double_jump_crystal_and_bounce_mechanics() -> void:
	var scene = load("res://scenes/parkour_event/parkour_game.tscn")
	var game = scene.instantiate()
	add_child(game)
	await get_tree().process_frame
	
	# 1. Сбор кристалла Двойного прыжка
	_assert_true(not game.has_double_jump or TeamConfig.is_hq_event_task_completed("parkour_unlock_double_jump"), "Initial double jump state valid")
	game.double_jump_crystal.body_entered.emit(game.player)
	_assert_true(game.has_double_jump, "Touching crystal unlocks has_double_jump")
	_assert_true(TeamConfig.is_hq_event_task_completed("parkour_unlock_double_jump"), "Crystal records parkour_unlock_double_jump task")
	_assert_true(TeamConfig.is_hq_event_task_completed("drank_coffee"), "Alias drank_coffee marked completed")

	# 2. Тест батута
	var pad: Area2D = game.bounce_pads[0]
	game.player.velocity.y = 10.0
	game._on_player_bounce(pad)
	_assert_true(game.player.velocity.y == ParkourGameScript.BOUNCE_VELOCITY, "Bounce pad launches player at BOUNCE_VELOCITY (-680)")
	_assert_true(game.can_double_jump, "Bounce pad refreshes can_double_jump")

	# 3. Тест ворот скорости
	var gate: Area2D = game.speed_gates[0]
	gate.body_entered.emit(game.player)
	_assert_true(game.speed_buff_timer >= 3.0, "Speed gate applies speed buff timer")

	game.queue_free()
	await get_tree().process_frame

func test_4_checkpoints_and_abyss_respawn() -> void:
	var scene = load("res://scenes/parkour_event/parkour_game.tscn")
	var game = scene.instantiate()
	add_child(game)
	await get_tree().process_frame
	
	var initial_cp_pos: Vector2 = game.current_checkpoint_pos
	
	# Касание чекпоинта 1
	var cp1: Area2D = game.checkpoints[0]
	cp1.body_entered.emit(game.player)
	_assert_true(game.current_checkpoint_id == 1, "Checkpoint 1 activates")
	_assert_true(game.current_checkpoint_pos != initial_cp_pos, "Respawn position updated to Checkpoint 1")
	_assert_true(TeamConfig.is_hq_event_task_completed("parkour_checkpoint_1"), "Checkpoint 1 completes parkour_checkpoint_1 task")
	_assert_true(TeamConfig.is_hq_event_task_completed("visited_hq"), "Alias visited_hq completed")

	# Касание чекпоинта 2
	var cp2: Area2D = game.checkpoints[1]
	cp2.body_entered.emit(game.player)
	_assert_true(game.current_checkpoint_id == 2, "Checkpoint 2 activates")
	_assert_true(TeamConfig.is_hq_event_task_completed("parkour_bounce_master"), "Checkpoint 2 completes parkour_bounce_master task")

	# Тест падения в бездну
	var target_respawn_pos: Vector2 = game.current_checkpoint_pos
	game.player.global_position = Vector2(1500, 700) # ниже ABYSS_Y_THRESHOLD
	game.player.velocity = Vector2(200, 800)
	game._respawn_player_at_checkpoint()
	
	_assert_true(game.player.global_position == target_respawn_pos, "Abyss fall resets position to active checkpoint")
	_assert_true(game.player.velocity == Vector2.ZERO, "Abyss fall zeroes player velocity")

	game.queue_free()
	await get_tree().process_frame

func test_5_finish_altar_and_event_rewards() -> void:
	TeamConfig.reset()
	TeamConfig.event_data.clear()
	
	var scene = load("res://scenes/parkour_event/parkour_game.tscn")
	var game = scene.instantiate()
	add_child(game)
	await get_tree().process_frame
	
	# Прохождение Уровня 1: Неоновые крыши
	game._on_finish_reached()
	_assert_true(game.is_game_finished, "Reaching level 1 altar sets is_game_finished to true")
	_assert_true(game.max_unlocked_level >= 2, "Level 2 unlocked after level 1")

	# Прохождение Уровня 2: Антигравитационный шпиль
	game.load_level(2)
	game._on_finish_reached()
	_assert_true(game.max_unlocked_level >= 3, "Level 3 unlocked after level 2")

	# Прохождение Уровня 3: Цитадель Памяти • Вершина
	game.load_level(3)
	game._on_finish_reached()
	_assert_true(game.is_game_finished, "Reaching summit altar sets is_game_finished to true")
	_assert_true(TeamConfig.is_hq_event_task_completed("parkour_finish"), "Summit completes parkour_finish task")
	_assert_true(TeamConfig.is_hq_event_task_completed("used_telescope"), "Alias used_telescope completed")

	# Проверка доступности всех 4 заданий события
	_assert_true(TeamConfig.is_hq_event_task_completed("parkour_checkpoint_1"), "Task 1 completed")
	_assert_true(TeamConfig.is_hq_event_task_completed("parkour_unlock_double_jump"), "Task 2 completed")
	_assert_true(TeamConfig.is_hq_event_task_completed("parkour_bounce_master"), "Task 3 completed")
	_assert_true(TeamConfig.is_hq_event_task_completed("parkour_finish"), "Task 4 completed")

	# Забираем 4 задания (4 x 4 Shine, 4 x 100 Coins = 16 Shine, 400 Coins)
	var prev_shine := TeamConfig.shine
	var prev_coins := TeamConfig.coins
	
	TeamConfig.claim_hq_event_task("parkour_checkpoint_1")
	TeamConfig.claim_hq_event_task("parkour_unlock_double_jump")
	TeamConfig.claim_hq_event_task("parkour_bounce_master")
	TeamConfig.claim_hq_event_task("parkour_finish")
	
	_assert_true(TeamConfig.shine == prev_shine + 16, "Claiming 4 tasks grants 16 Shine (got %d)" % (TeamConfig.shine - prev_shine))
	_assert_true(TeamConfig.coins == prev_coins + 400, "Claiming 4 tasks grants 400 Coins (got %d)" % (TeamConfig.coins - prev_coins))

	# Проверка Главной Награды (4 Shine + 1 4★ Cone на выбор)
	_assert_true(TeamConfig.can_claim_hq_grand_prize(), "Grand Prize is claimable when all 4 tasks are done")
	
	var res_gp := TeamConfig.claim_hq_grand_prize("amber")
	_assert_true(res_gp, "Grand Prize successfully claimed")
	_assert_true(TeamConfig.shine == prev_shine + 16 + 4, "Grand Prize adds 4 Shine (total 20 Shine earned from event!)")
	_assert_true("amber" in TeamConfig.unlocked_light_cones, "Chosen 4★ Light Cone unlocked in player inventory")
	_assert_true(TeamConfig.is_hq_grand_prize_claimed(), "Grand prize marked as claimed")

	game.queue_free()
	await get_tree().process_frame
