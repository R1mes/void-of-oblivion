extends Node

var tests_passed: int = 0
var tests_failed: int = 0

func _ready() -> void:
	print("\n========================================================")
	print("  ЗАПУСК ТЕСТОВ: МЕНЮ «ПОМОЩЬ» И РАЗДЕЛ «ОТРЯДЫ»")
	print("========================================================\n")
	
	test_1_main_menu_help_hub_and_header_buttons()
	test_2_help_screen_structure_and_tabs()
	test_3_events_journal_goto_training_tab()
	test_4_squads_tab_content_and_cards()
	test_5_shop_navigation_from_squads()
	test_6_gacha_navigation_from_squads()
	test_7_battle_mode_training_return_opens_help_training()
	
	print("\n--------------------------------------------------------")
	print("  РЕЗУЛЬТАТ: Пройдено: %d / %d  (Ошибок: %d)" % [tests_passed, tests_passed + tests_failed, tests_failed])
	print("========================================================\n")
	
	if tests_failed > 0:
		get_tree().quit(1)
	else:
		get_tree().quit(0)

func _assert_true(cond: bool, msg: String) -> void:
	if cond:
		print("  [PASS] %s" % msg)
		tests_passed += 1
	else:
		print("  [FAIL] %s" % msg)
		tests_failed += 1

func test_1_main_menu_help_hub_and_header_buttons() -> void:
	TeamConfig.reset()
	TeamConfig.menu_tutorial_completed = true
	var scene = load("res://scenes/main_menu/main_menu.tscn")
	_assert_true(scene != null, "test_1_scene_loads")
	var menu = scene.instantiate()
	add_child(menu)

	# 1. Кнопка хаба
	_assert_true(menu.btn_menu_training != null, "test_1_hub_help_card_exists")
	var title_lbl: Label = menu.btn_menu_training.get_meta("card_title_lbl", null)
	var icon_lbl: Label = menu.btn_menu_training.get_meta("card_icon_lbl", null)
	var sub_lbl: Label = menu.btn_menu_training.get_meta("card_sub_lbl", null)
	_assert_true(title_lbl != null and title_lbl.text == "ПОМОЩЬ", "test_1_hub_card_title_is_help")
	_assert_true(icon_lbl != null and icon_lbl.text == "💡", "test_1_hub_card_icon_is_bulb")
	_assert_true(sub_lbl != null and sub_lbl.text.contains("Отряды"), "test_1_hub_card_sub_mentions_squads")

	# 2. Кнопка хедера
	_assert_true(menu.btn_header_training != null, "test_1_header_help_btn_exists")
	_assert_true(menu.btn_header_training.text.contains("Помощь"), "test_1_header_btn_text_contains_help")

	menu.queue_free()

func test_2_help_screen_structure_and_tabs() -> void:
	TeamConfig.reset()
	TeamConfig.menu_tutorial_completed = true
	var scene = load("res://scenes/main_menu/main_menu.tscn")
	var menu = scene.instantiate()
	add_child(menu)

	_assert_true(menu.help_screen != null, "test_2_help_screen_exists")
	_assert_true(menu.training_screen == menu.help_screen, "test_2_training_screen_alias_valid")
	_assert_true(menu.help_tab_btn_training != null, "test_2_tab_training_btn_exists")
	_assert_true(menu.help_tab_btn_squads != null, "test_2_tab_squads_btn_exists")
	_assert_true(menu.help_training_container != null, "test_2_training_container_exists")
	_assert_true(menu.help_squads_container != null, "test_2_squads_container_exists")

	# Переключение вкладок
	menu._open_help_screen("training")
	_assert_true(menu.help_screen.visible, "test_2_help_screen_visible")
	_assert_true(menu.help_training_container.visible, "test_2_training_container_visible_on_training_tab")
	_assert_true(not menu.help_squads_container.visible, "test_2_squads_container_hidden_on_training_tab")

	menu._switch_help_tab("squads")
	_assert_true(not menu.help_training_container.visible, "test_2_training_container_hidden_on_squads_tab")
	_assert_true(menu.help_squads_container.visible, "test_2_squads_container_visible_on_squads_tab")

	menu.queue_free()

func test_3_events_journal_goto_training_tab() -> void:
	TeamConfig.reset()
	TeamConfig.menu_tutorial_completed = true
	var scene = load("res://scenes/main_menu/main_menu.tscn")
	var menu = scene.instantiate()
	add_child(menu)

	# Открываем события
	menu._show_screen("events")
	menu._switch_events_tab("squad_training")
	_assert_true(menu.events_training_goto_btn != null, "test_3_goto_btn_exists")

	# Нажимаем кнопку перехода
	menu.events_training_goto_btn.emit_signal("pressed")
	_assert_true(menu.help_screen.visible, "test_3_help_screen_opened_from_journal")
	_assert_true(menu.help_current_tab == "training", "test_3_help_tab_is_training")
	_assert_true(menu.help_training_container.visible, "test_3_training_container_visible")

	menu.queue_free()

func test_4_squads_tab_content_and_cards() -> void:
	TeamConfig.reset()
	TeamConfig.menu_tutorial_completed = true
	var scene = load("res://scenes/main_menu/main_menu.tscn")
	var menu = scene.instantiate()
	add_child(menu)

	menu._open_help_screen("squads")
	var squads_box = menu.help_squads_container.get_child(0)
	_assert_true(squads_box != null, "test_4_squads_vbox_exists")

	# Проверяем наличие карточек в контейнере
	var panel_count: int = 0
	for child in squads_box.get_children():
		if child is PanelContainer:
			panel_count += 1
	# 1 инфо-баннер + 2 дешевых отряда + 4 отряда с крутками + 1 золотой совет = 8 PanelContainer
	_assert_true(panel_count >= 8, "test_4_squads_cards_count_is_at_least_8")

	menu.queue_free()

func test_5_shop_navigation_from_squads() -> void:
	TeamConfig.reset()
	TeamConfig.menu_tutorial_completed = true
	var scene = load("res://scenes/main_menu/main_menu.tscn")
	var menu = scene.instantiate()
	add_child(menu)

	menu._open_shop_character("dasha")
	_assert_true(menu.shop_screen.visible, "test_5_shop_screen_visible")
	_assert_true(menu.shop_scroll != null, "test_5_shop_scroll_valid")
	var dasha_panel = menu.shop_grid.find_child("shop_char_dasha", true, false)
	_assert_true(dasha_panel != null, "test_5_dasha_panel_found_in_shop")

	menu.queue_free()

func test_6_gacha_navigation_from_squads() -> void:
	TeamConfig.reset()
	TeamConfig.menu_tutorial_completed = true
	var scene = load("res://scenes/main_menu/main_menu.tscn")
	var menu = scene.instantiate()
	add_child(menu)

	menu._open_gacha_banner("valramors")
	_assert_true(menu.gacha_screen.visible, "test_6_gacha_screen_visible")
	var active_b = menu.BANNERS[menu.active_banner_idx]
	_assert_true(active_b.get("id") == "valramors", "test_6_active_banner_is_valramors")

	menu._open_gacha_banner("shoji_swan")
	var swan_b = menu.BANNERS[menu.active_banner_idx]
	_assert_true(swan_b.get("id") == "shoji_swan", "test_6_active_banner_is_shoji_swan")

	menu.queue_free()

func test_7_battle_mode_training_return_opens_help_training() -> void:
	TeamConfig.reset()
	TeamConfig.menu_tutorial_completed = true
	TeamConfig.battle_mode = "training_console"

	var scene = load("res://scenes/main_menu/main_menu.tscn")
	var menu = scene.instantiate()
	add_child(menu)

	_assert_true(menu.help_screen.visible, "test_7_help_screen_visible_on_training_battle_mode")
	_assert_true(menu.help_current_tab == "training", "test_7_help_tab_is_training_on_battle_return")

	menu.queue_free()
