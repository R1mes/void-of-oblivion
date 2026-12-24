extends Node

func _ready() -> void:
	print("\n========================================================")
	print("  ЗАПУСК ТЕСТОВ: ОБУЧЕНИЕ, МАГАЗИН И СОБЫТИЯ")
	print("========================================================\n")
	
	var passed := 0
	var total := 6
	
	if test_event_tasks_on_reset():
		print("  [PASS] test_1_event_tasks_on_reset")
		passed += 1
	else:
		printerr("  [FAIL] test_1_event_tasks_on_reset")
		
	if test_events_locked_before_tutorial():
		print("  [PASS] test_2_events_locked_before_tutorial")
		passed += 1
	else:
		printerr("  [FAIL] test_2_events_locked_before_tutorial")

	if test_char_back_button_locked_during_tutorial():
		print("  [PASS] test_3_char_back_button_locked_during_tutorial")
		passed += 1
	else:
		printerr("  [FAIL] test_3_char_back_button_locked_during_tutorial")

	if test_shop_arseniy_highlight_and_lock():
		print("  [PASS] test_4_shop_arseniy_highlight_and_lock")
		passed += 1
	else:
		printerr("  [FAIL] test_4_shop_arseniy_highlight_and_lock")

	if test_event_unlock_banner():
		print("  [PASS] test_5_event_unlock_banner")
		passed += 1
	else:
		printerr("  [FAIL] test_5_event_unlock_banner")

	if test_level_1_tutorial_button_lock():
		print("  [PASS] test_6_level_1_tutorial_button_lock")
		passed += 1
	else:
		printerr("  [FAIL] test_6_level_1_tutorial_button_lock")

	print("\n--------------------------------------------------------")
	print("  РЕЗУЛЬТАТ: Пройдено: %d / %d  (Ошибок: %d)" % [passed, total, total - passed])
	print("========================================================\n")
	
	if passed == total:
		get_tree().quit(0)
	else:
		get_tree().quit(1)

func test_event_tasks_on_reset() -> bool:
	TeamConfig.reset_all_progress()
	
	# 1. Сразу после сброса прогресса:
	# На Каори ничего не надето, и она даже не разблокирована
	var p_cone := TeamConfig.get_event_task_progress("blessed_moon", "kaori_arrows_cone")
	if bool(p_cone.get("is_done", false)) or int(p_cone.get("current", 0)) != 0:
		printerr("kaori_arrows_cone не должен быть выполнен после сброса!")
		return false

	var p_set := TeamConfig.get_event_task_progress("blessed_moon", "kaori_mortal_world_set")
	if bool(p_set.get("is_done", false)) or int(p_set.get("current", 0)) != 0:
		printerr("kaori_mortal_world_set не должен быть выполнен после сброса!")
		return false

	var p_shop := TeamConfig.get_event_task_progress("blessed_moon", "buy_shop_characters")
	if bool(p_shop.get("is_done", false)) or int(p_shop.get("current", 0)) != 0:
		printerr("buy_shop_characters не должен быть выполнен после сброса!")
		return false

	# 2. Игроку выдаются Каори и Данилл по сюжету (бесплатно)
	TeamConfig.unlocked_characters.append("danill")
	TeamConfig.unlocked_characters.append("kaori")
	
	p_shop = TeamConfig.get_event_task_progress("blessed_moon", "buy_shop_characters")
	if bool(p_shop.get("is_done", false)) or int(p_shop.get("current", 0)) != 0:
		printerr("Получение сюжетных персонажей не должно засчитываться за покупку в магазине!")
		return false

	# 3. Реальная покупка в магазине
	TeamConfig.record_event_progress("shop_chars_bought", 1)
	p_shop = TeamConfig.get_event_task_progress("blessed_moon", "buy_shop_characters")
	if int(p_shop.get("current", 0)) != 1 or bool(p_shop.get("is_done", false)):
		printerr("После 1 покупки прогресс должен быть 1/2!")
		return false

	TeamConfig.record_event_progress("shop_chars_bought", 1)
	p_shop = TeamConfig.get_event_task_progress("blessed_moon", "buy_shop_characters")
	if int(p_shop.get("current", 0)) != 2 or not bool(p_shop.get("is_done", false)):
		printerr("После 2 покупок задание должно быть выполнено!")
		return false

	# 4. Проверка экипировки конуса Стрелы на Каори
	TeamConfig.set_saved_build("kaori", {"light_cone": "arrows"})
	p_cone = TeamConfig.get_event_task_progress("blessed_moon", "kaori_arrows_cone")
	if not bool(p_cone.get("is_done", false)):
		printerr("После надевания стрел на Каори задание должно быть выполнено!")
		return false

	return true

func test_events_locked_before_tutorial() -> bool:
	TeamConfig.reset_all_progress()
	TeamConfig.unlocked_characters = ["vika"]
	TeamConfig.menu_tutorial_completed = false
	TeamConfig.save_game(false)
	
	var scene = load("res://scenes/main_menu/main_menu.tscn").instantiate()
	add_child(scene)
	TeamConfig.menu_tutorial_completed = false
	
	# Проверяем кнопку событий в хабе
	scene._show_screen("hub")
	if not scene.btn_menu_events.disabled:
		printerr("btn_menu_events должна быть заблокирована до завершения обучения!")
		scene.queue_free()
		return false

	if scene.btn_header_events.visible:
		printerr("btn_header_events должна быть скрыта до завершения обучения!")
		scene.queue_free()
		return false

	# Завершаем обучение
	TeamConfig.menu_tutorial_completed = true
	scene._show_screen("hub")
	
	if scene.btn_menu_events.disabled:
		printerr("btn_menu_events должна быть разблокирована после обучения!")
		scene.queue_free()
		return false

	if not scene.btn_header_events.visible or scene.btn_header_events.disabled:
		printerr("btn_header_events должна быть видима и активна после обучения!")
		scene.queue_free()
		return false

	scene.queue_free()
	return true

func test_char_back_button_locked_during_tutorial() -> bool:
	TeamConfig.reset_all_progress()
	TeamConfig.menu_tutorial_completed = false
	
	var scene = load("res://scenes/main_menu/main_menu.tscn").instantiate()
	add_child(scene)
	
	scene.is_menu_tutorial = true
	scene._run_menu_tut_step(3)
	if not scene.btn_char_back.disabled:
		printerr("btn_char_back должна быть заблокирована на шаге 3!")
		scene.queue_free()
		return false

	scene._run_menu_tut_step(8)
	if not scene.btn_char_back.disabled:
		printerr("btn_char_back должна быть заблокирована на шаге 8!")
		scene.queue_free()
		return false

	# Игрок сохраняет сборку -> переход к шагу 102
	scene._run_menu_tut_step(102)
	if scene.btn_char_back.disabled:
		printerr("btn_char_back должна быть разблокирована на шаге 102!")
		scene.queue_free()
		return false

	scene.queue_free()
	return true

func test_shop_arseniy_highlight_and_lock() -> bool:
	TeamConfig.reset_all_progress()
	TeamConfig.coins = 1000
	TeamConfig.menu_tutorial_completed = false
	
	var scene = load("res://scenes/main_menu/main_menu.tscn").instantiate()
	add_child(scene)
	
	scene.is_menu_tutorial = true
	scene._run_menu_tut_step(16)
	scene._refresh_shop_ui()
	
	var arseniy_btn: Button = null
	var other_btns: Array[Button] = []
	for child in scene.shop_grid.get_children():
		var btn: Button = child.find_child("BtnBuy", true, false)
		if not btn:
			btn = child.find_child("Button", true, false)
		if btn:
			if child.name == "shop_char_arseniy":
				arseniy_btn = btn
			else:
				other_btns.append(btn)
				
	if arseniy_btn == null or arseniy_btn.disabled:
		printerr("Кнопка Арсения должна быть доступна!")
		scene.queue_free()
		return false

	for ob in other_btns:
		if not ob.disabled:
			printerr("Все остальные кнопки в магазине должны быть заблокированы!")
			scene.queue_free()
			return false

	if scene._shop_arseniy_glow_tween == null or not scene._shop_arseniy_glow_tween.is_valid():
		printerr("На кнопке Арсения должен быть запущен твин анимации обводки!")
		scene.queue_free()
		return false

	scene._stop_arseniy_buy_glow()
	scene.queue_free()
	return true

func test_event_unlock_banner() -> bool:
	var scene = load("res://scenes/main_menu/main_menu.tscn").instantiate()
	add_child(scene)
	
	scene._show_event_unlock_banner()
	var banner = scene.get_node_or_null("EventUnlockAnnouncement")
	if banner == null:
		printerr("Баннер EventUnlockAnnouncement должен быть добавлен на сцену!")
		scene.queue_free()
		return false

	var main_lbl = banner.find_child("MainLabel", true, false) as Label
	if main_lbl == null or main_lbl.text != "Открыт Журнал событий!":
		printerr("Текст баннера должен быть 'Открыт Журнал событий!'")
		scene.queue_free()
		return false

	scene.queue_free()
	return true

func test_level_1_tutorial_button_lock() -> bool:
	var battle_scene = load("res://scenes/battle/battle.tscn").instantiate()
	add_child(battle_scene)
	
	LevelManager.is_tutorial = true
	LevelManager.current_level_id = "level_1"
	
	var vika := VikaAbilities.create_unit(0)
	vika.slot_index = 0
	battle_scene.battle_manager.allies.clear()
	battle_scene.battle_manager.allies.append(vika)
	battle_scene.battle_manager.current_unit = vika
	battle_scene.battle_manager.phase = battle_scene.battle_manager.Phase.RUNNING
	
	# Шаг 8: Навык Е
	LevelManager.tut_step = 8
	battle_scene._update_action_buttons(vika)
	if not battle_scene.btn_basic.disabled or not battle_scene.btn_skill.disabled or battle_scene.btn_skill_e.disabled:
		printerr("На шаге 8 Навык Е должен быть включен, а Базовая и Навык Q выключены!")
		battle_scene.queue_free()
		return false

	# Шаг 2: Базовая атака
	LevelManager.tut_step = 2
	battle_scene._update_action_buttons(vika)
	if battle_scene.btn_basic.disabled or not battle_scene.btn_skill.disabled or not battle_scene.btn_skill_e.disabled:
		printerr("На шаге 2 Базовая должна быть включена, а Навык Q и E выключены!")
		battle_scene.queue_free()
		return false

	# Шаг 6: Навык Q
	LevelManager.tut_step = 6
	battle_scene._update_action_buttons(vika)
	if not battle_scene.btn_basic.disabled or battle_scene.btn_skill.disabled or not battle_scene.btn_skill_e.disabled:
		printerr("На шаге 6 Навык Q должен быть включен, а Базовая и Навык E выключены!")
		battle_scene.queue_free()
		return false

	LevelManager.is_tutorial = false
	battle_scene.queue_free()
	return true
