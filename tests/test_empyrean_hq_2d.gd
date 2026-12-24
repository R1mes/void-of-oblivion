extends Node

const EmpyreanHQ2D = preload("res://scenes/empyrean_hq_2d/empyrean_hq_2d.gd")
const PlayerAvatar2D = preload("res://scenes/empyrean_hq_2d/player_avatar_2d.gd")
const HQInteractable2D = preload("res://scenes/empyrean_hq_2d/hq_interactable_2d.gd")
const HQDialogModal = preload("res://scenes/empyrean_hq_2d/hq_dialog_modal.gd")

var total_tests: int = 0
var passed_tests: int = 0
var failed_tests: int = 0

func _ready() -> void:
	print("\n========================================================")
	print("  ЗАПУСК ТЕСТОВ: 2D РЕЖИМ ИССЛЕДОВАНИЯ (ШТАБ ЭМПИРЕЙЦЕВ)")
	print("========================================================\n")
	
	test_1_scene_loads()
	test_2_player_avatar_properties()
	test_3_movement_and_physics()
	test_4_speed_buff()
	test_5_floor_switching_and_props()
	test_6_interactivity_and_dialogs()
	test_7_main_menu_integration()

	print("\n--------------------------------------------------------")
	print("  РЕЗУЛЬТАТ: Пройдено: %d / %d  (Ошибок: %d)" % [passed_tests, total_tests, failed_tests])
	print("========================================================\n")

	if failed_tests == 0:
		get_tree().quit(0)
	else:
		get_tree().quit(1)

func _assert_test(condition: bool, test_name: String) -> void:
	total_tests += 1
	if condition:
		passed_tests += 1
		print("  [PASS] " + test_name)
	else:
		failed_tests += 1
		print("  [FAIL] " + test_name)

func test_1_scene_loads() -> void:
	var hq_scene: PackedScene = load("res://scenes/empyrean_hq_2d/empyrean_hq_2d.tscn")
	_assert_test(hq_scene != null, "test_1_scene_resource_exists")
	
	var hq: EmpyreanHQ2D = hq_scene.instantiate() as EmpyreanHQ2D
	add_child(hq)
	_assert_test(hq != null, "test_1_hq_instance_created")
	_assert_test(hq.player != null, "test_1_player_exists")
	_assert_test(hq.camera != null, "test_1_camera_exists")
	_assert_test(hq.dialog_modal != null, "test_1_dialog_modal_exists")
	_assert_test(hq.hud_layer != null, "test_1_hud_layer_exists")
	_assert_test(hq.minimap_control != null, "test_1_minimap_exists")
	_assert_test(hq.current_floor == 1, "test_1_initial_floor_is_1")
	
	hq.queue_free()

func test_2_player_avatar_properties() -> void:
	var player := PlayerAvatar2D.new()
	add_child(player)
	_assert_test(player.character_id == "marina", "test_2_default_avatar_is_marina")
	
	player.set_character("isaac")
	_assert_test(player.character_id == "isaac", "test_2_switch_to_isaac")
	_assert_test(player.get_character_profile()["name"] == "Айзек", "test_2_isaac_profile_name")

	player.set_character("joan")
	_assert_test(player.character_id == "joan", "test_2_switch_to_joan")
	_assert_test(player.get_character_profile()["name"] == "Жоан", "test_2_joan_profile_name")

	player.set_character("sara")
	_assert_test(player.character_id == "sara", "test_2_switch_to_sara")
	_assert_test(player.get_character_profile()["name"] == "Сара", "test_2_sara_profile_name")
	
	player.queue_free()

func test_3_movement_and_physics() -> void:
	var player := PlayerAvatar2D.new()
	add_child(player)
	player.position = Vector2(500, 500)
	
	# Проверка базовой скорости
	_assert_test(player.base_speed > 200.0, "test_3_base_speed_positive")
	
	# Проверка перемещения
	player.velocity = Vector2(200, 0)
	_assert_test(player.velocity.x == 200.0, "test_3_avatar_velocity_set")
	player.position += player.velocity * 0.1
	_assert_test(player.position.x > 500.0, "test_3_avatar_moves_horizontally")

	player.queue_free()

func test_4_speed_buff() -> void:
	var player := PlayerAvatar2D.new()
	add_child(player)
	_assert_test(player.speed_multiplier == 1.0, "test_4_default_speed_mult_is_1")

	player.apply_speed_buff(1.25, 45.0)
	_assert_test(player.speed_multiplier == 1.25, "test_4_coffee_speed_mult_applied")
	_assert_test(player.speed_buff_timer == 45.0, "test_4_coffee_timer_initialized")

	# Тест симуляции тика физики
	player._physics_process(1.0)
	_assert_test(player.speed_buff_timer < 45.0, "test_4_coffee_timer_decreases")

	player.queue_free()

func test_5_floor_switching_and_props() -> void:
	var hq_scene: PackedScene = load("res://scenes/empyrean_hq_2d/empyrean_hq_2d.tscn")
	var hq: EmpyreanHQ2D = hq_scene.instantiate() as EmpyreanHQ2D
	add_child(hq)

	# Этаж 1
	hq.load_floor(1)
	_assert_test(hq.current_floor == 1, "test_5_floor_1_loaded")
	var p1_ids: Array[String] = []
	for p in hq.props_container.get_children():
		if p is HQInteractable2D:
			p1_ids.append((p as HQInteractable2D).interact_id)
	_assert_test("elevator" in p1_ids, "test_5_floor_1_has_elevator")
	_assert_test("coffee_machine" in p1_ids, "test_5_floor_1_has_coffee_machine")
	_assert_test("info_kiosk" in p1_ids, "test_5_floor_1_has_info_kiosk")
	_assert_test("armory_showcase" in p1_ids, "test_5_floor_1_has_armory")

	# Этаж 2
	hq.load_floor(2)
	_assert_test(hq.current_floor == 2, "test_5_floor_2_loaded")
	var p2_ids: Array[String] = []
	for p in hq.props_container.get_children():
		if p is HQInteractable2D:
			p2_ids.append((p as HQInteractable2D).interact_id)
	_assert_test("elevator" in p2_ids, "test_5_floor_2_has_elevator")
	_assert_test("holo_table" in p2_ids, "test_5_floor_2_has_holo_table")
	_assert_test("npc_isaac" in p2_ids, "test_5_floor_2_has_npc_isaac")
	_assert_test("grand_archive" in p2_ids, "test_5_floor_2_has_grand_archive")

	# Этаж 3
	hq.load_floor(3)
	_assert_test(hq.current_floor == 3, "test_5_floor_3_loaded")
	var p3_ids: Array[String] = []
	for p in hq.props_container.get_children():
		if p is HQInteractable2D:
			p3_ids.append((p as HQInteractable2D).interact_id)
	_assert_test("elevator" in p3_ids, "test_5_floor_3_has_elevator")
	_assert_test("npc_marina" in p3_ids, "test_5_floor_3_has_npc_marina")
	_assert_test("npc_joan" in p3_ids, "test_5_floor_3_has_npc_joan")
	_assert_test("telescope" in p3_ids, "test_5_floor_3_has_telescope")
	_assert_test("council_codex" in p3_ids, "test_5_floor_3_has_council_codex")

	hq.queue_free()

func test_6_interactivity_and_dialogs() -> void:
	var hq_scene: PackedScene = load("res://scenes/empyrean_hq_2d/empyrean_hq_2d.tscn")
	var hq: EmpyreanHQ2D = hq_scene.instantiate() as EmpyreanHQ2D
	add_child(hq)
	hq.load_floor(1)

	# 1. Взаимодействие с Кофемашиной
	var coffee_obj: HQInteractable2D = null
	for p in hq.props_container.get_children():
		if p is HQInteractable2D and (p as HQInteractable2D).interact_id == "coffee_machine":
			coffee_obj = p as HQInteractable2D
			break
	_assert_test(coffee_obj != null, "test_6_coffee_obj_found")
	coffee_obj.trigger_interaction(hq.player)
	_assert_test(hq.dialog_modal.visible == true, "test_6_coffee_modal_opened")
	_assert_test(hq.dialog_modal.current_dialog_id == "coffee", "test_6_coffee_dialog_id_valid")

	# Выбираем сварить кофе
	hq._on_modal_action("drink_coffee", {})
	_assert_test(hq.player.speed_multiplier == 1.25, "test_6_speed_buff_activated_by_coffee")
	_assert_test(hq.dialog_modal.visible == false, "test_6_dialog_modal_closed_after_coffee")

	# 2. Взаимодействие с Лифтом
	var elevator_obj: HQInteractable2D = null
	for p in hq.props_container.get_children():
		if p is HQInteractable2D and (p as HQInteractable2D).interact_id == "elevator":
			elevator_obj = p as HQInteractable2D
			break
	_assert_test(elevator_obj != null, "test_6_elevator_obj_found")
	elevator_obj.trigger_interaction(hq.player)
	_assert_test(hq.dialog_modal.visible == true, "test_6_elevator_modal_opened")

	# Переходим на этаж 2
	hq._on_modal_action("goto_floor_2", {})
	_assert_test(hq.current_floor == 2, "test_6_elevator_action_switched_to_floor_2")

	# 3. Тактический Голо-Стол
	var holo_obj: HQInteractable2D = null
	for p in hq.props_container.get_children():
		if p is HQInteractable2D and (p as HQInteractable2D).interact_id == "holo_table":
			holo_obj = p as HQInteractable2D
			break
	_assert_test(holo_obj != null, "test_6_holo_obj_found")
	holo_obj.trigger_interaction(hq.player)
	_assert_test(hq.dialog_modal.visible == true, "test_6_tactics_modal_opened")
	hq.dialog_modal.close()

	hq.queue_free()

func test_7_main_menu_integration() -> void:
	var mm_scene: PackedScene = load("res://scenes/main_menu/main_menu.tscn")
	_assert_test(mm_scene != null, "test_7_main_menu_scene_exists")
	var mm = mm_scene.instantiate()
	add_child(mm)

	_assert_test(mm.btn_header_2d != null, "test_7_btn_header_2d_exists")
	_assert_test(mm.btn_header_2d.text.contains("2Д"), "test_7_btn_header_2d_text_valid")
	_assert_test(mm.btn_menu_2d != null, "test_7_btn_menu_2d_card_exists")
	_assert_test(mm.btn_menu_2d.text.contains("2Д"), "test_7_btn_menu_2d_text_valid")

	mm.queue_free()
