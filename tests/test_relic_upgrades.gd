extends Node

const MainMenuScene = preload("res://scenes/main_menu/main_menu.tscn")

func _ready() -> void:
	print("\n========================================================")
	print("  ЗАПУСК ТЕСТОВ: УЛУЧШЕНИЯ РЕЛИКВИЙ (СНАЧАЛА УСИЛЕННЫЕ И ДО МАКСИМУМА)")
	print("========================================================\n")

	var passed := 0
	var failed := 0

	var tests := [
		"test_1_inventory_sort_enhanced_first",
		"test_2_upgrade_fodder_sort_enhanced_first",
		"test_3_upgrade_to_max_button_unlock_after_level_40",
		"test_4_upgrade_to_max_consumes_only_3star_relics_up_to_max",
		"test_5_upgrade_to_max_partial_when_limited_3star",
	]

	for t_name in tests:
		var ok: bool = call(t_name)
		if ok:
			passed += 1
			print("  [PASS] %s" % t_name)
		else:
			failed += 1
			print("  [FAIL] %s" % t_name)

	print("\n--------------------------------------------------------")
	print("  РЕЗУЛЬТАТ: Пройдено: %d / %d  (Ошибок: %d)" % [passed, tests.size(), failed])
	print("========================================================\n")

	get_tree().quit(0 if failed == 0 else 1)

# Создание тестовой реликвии
func _create_dummy_relic(uid: String, rarity: int, level: int, slot: String = "head", set_id: String = "symbiosis") -> Dictionary:
	return {
		"uid": uid,
		"rarity": rarity,
		"level": level,
		"exp": 0,
		"invested_exp": 0,
		"slot": slot,
		"set_id": set_id,
		"main_stat": {"type": "hp", "value": 700.0},
		"substats": [],
		"equipped_to": ""
	}

# 1. Проверка сортировки в инвентаре: «Сначала усиленные»
func test_1_inventory_sort_enhanced_first() -> bool:
	var mm = MainMenuScene.instantiate()
	add_child(mm)

	TeamConfig.relic_inventory.clear()
	var r0 := _create_dummy_relic("r_0", 5, 0)
	var r9 := _create_dummy_relic("r_9", 5, 9)
	var r3 := _create_dummy_relic("r_3", 5, 3)
	var r15 := _create_dummy_relic("r_15", 5, 15)

	TeamConfig.relic_inventory = [r0, r9, r3, r15]

	# По умолчанию сортировка выключена
	mm._inv_relic_enhanced_first = false
	mm._refresh_inventory_relics()

	# Включаем "Сначала усиленные"
	mm._toggle_inv_relic_enhanced_first()
	if not mm._inv_relic_enhanced_first:
		printerr("_inv_relic_enhanced_first должен быть true после toggle!")
		mm.queue_free()
		return false

	var cards: Array[Node] = mm.inv_relics_grid.get_children()
	if cards.size() != 4:
		printerr("Ожидалось 4 карточки в инвентаре, получено: %d" % cards.size())
		mm.queue_free()
		return false

	# Проверяем порядок: +15, +9, +3, +0
	var lvls: Array[int] = []
	for c in cards:
		var u_dict: Dictionary = c.get_meta("relic_data", {})
		lvls.append(int(u_dict.get("level", -1)))

	if lvls != [15, 9, 3, 0]:
		printerr("Неверный порядок уровней при «Сначала усиленные»! Получено: %s, ожидалось: [15, 9, 3, 0]" % str(lvls))
		mm.queue_free()
		return false

	# Выключаем и проверяем возврат
	mm._toggle_inv_relic_enhanced_first()
	if mm._inv_relic_enhanced_first:
		printerr("_inv_relic_enhanced_first должен стать false!")
		mm.queue_free()
		return false

	mm.queue_free()
	return true

# 2. Проверка сортировки корма в модальном окне слияния реликвий
func test_2_upgrade_fodder_sort_enhanced_first() -> bool:
	var mm = MainMenuScene.instantiate()
	add_child(mm)

	TeamConfig.relic_inventory.clear()
	var target_r := _create_dummy_relic("target_1", 5, 0)
	var f_0 := _create_dummy_relic("f_0", 4, 0)
	var f_6 := _create_dummy_relic("f_6", 4, 6)
	var f_12 := _create_dummy_relic("f_12", 4, 12)

	TeamConfig.relic_inventory = [target_r, f_0, f_6, f_12]

	mm._show_relic_upgrade_modal(target_r)

	# Включаем «Сначала усиленные» для корма
	mm._toggle_upgrade_enhanced_first()
	if not mm._upgrade_enhanced_first:
		printerr("_upgrade_enhanced_first должен быть true!")
		mm._close_relic_upgrade_modal()
		mm.queue_free()
		return false

	var fodder_btns: Array[Node] = mm._upgrade_fodder_grid.get_children()
	if fodder_btns.size() != 3:
		printerr("Ожидалось 3 кнопки корма, получено: %d" % fodder_btns.size())
		mm._close_relic_upgrade_modal()
		mm.queue_free()
		return false

	# Проверяем, что первый f_12, второй f_6, третий f_0
	var uids: Array[String] = []
	for b in fodder_btns:
		uids.append(String(b.get_meta("r_uid", "")))

	if uids != ["f_12", "f_6", "f_0"]:
		printerr("Неверный порядок корма при «Сначала усиленные»! Получено: %s, ожидалось: ['f_12', 'f_6', 'f_0']" % str(uids))
		mm._close_relic_upgrade_modal()
		mm.queue_free()
		return false

	mm._close_relic_upgrade_modal()
	mm.queue_free()
	return true

# 3. Доступность кнопки «Прокачать до макс.» после 40 уровня
func test_3_upgrade_to_max_button_unlock_after_level_40() -> bool:
	var mm = MainMenuScene.instantiate()
	add_child(mm)

	TeamConfig.relic_inventory.clear()
	var target_r := _create_dummy_relic("target_1", 5, 0)
	TeamConfig.relic_inventory = [target_r]

	# На 40 уровне кнопка заблокирована
	TeamConfig.current_level_progress = 40
	TeamConfig.completed_levels.erase("level_40")
	mm._show_relic_upgrade_modal(target_r)

	if mm._upgrade_btn_max == null or not is_instance_valid(mm._upgrade_btn_max):
		printerr("Кнопка _upgrade_btn_max должна быть создана!")
		mm._close_relic_upgrade_modal()
		mm.queue_free()
		return false

	if not mm._upgrade_btn_max.disabled:
		printerr("На уровне <= 40 кнопка «Прокачать до макс.» должна быть заблокирована!")
		mm._close_relic_upgrade_modal()
		mm.queue_free()
		return false

	mm._close_relic_upgrade_modal()

	# После 40 уровня (например, 41) кнопка разблокирована
	TeamConfig.current_level_progress = 41
	mm._show_relic_upgrade_modal(target_r)

	if mm._upgrade_btn_max.disabled:
		printerr("После 40 уровня (41+) кнопка «Прокачать до макс.» должна быть доступна!")
		mm._close_relic_upgrade_modal()
		mm.queue_free()
		return false

	mm._close_relic_upgrade_modal()
	mm.queue_free()
	return true

# 4. Прокачка до макс. расходует ТОЛЬКО 3★ реликвии в точном количестве
func test_4_upgrade_to_max_consumes_only_3star_relics_up_to_max() -> bool:
	var mm = MainMenuScene.instantiate()
	add_child(mm)

	TeamConfig.current_level_progress = 45
	TeamConfig.relic_inventory.clear()
	TeamConfig.relic_shards = 0

	# Создаем 4★ реликвию (макс. уровень 12)
	# Опыт 0 -> 12: 24,000 XP
	# Каждая 3★ реликвия дает 500 XP -> требуется ровно 48 шт.
	var target_r := _create_dummy_relic("target_4star", 4, 0)
	TeamConfig.relic_inventory.append(target_r)

	# Добавляем 60 шт. 3★ реликвий
	for i in range(60):
		TeamConfig.relic_inventory.append(_create_dummy_relic("feed_3s_%d" % i, 3, 0))

	# Добавляем ценные 4★ и 5★ реликвии, которые НЕ должны быть затронуты
	for i in range(10):
		TeamConfig.relic_inventory.append(_create_dummy_relic("precious_4s_%d" % i, 4, 0))
	for i in range(5):
		TeamConfig.relic_inventory.append(_create_dummy_relic("precious_5s_%d" % i, 5, 0))

	mm._show_relic_upgrade_modal(target_r)

	# Нажимаем прокачать до макс.
	mm._on_upgrade_to_max_pressed()

	# Ищем модалку подтверждения и подтверждаем
	var overlay = mm.get_child(mm.get_child_count() - 1)
	if not overlay is ColorRect:
		printerr("Ожидалось модальное окно подтверждения!")
		mm._close_relic_upgrade_modal()
		mm.queue_free()
		return false

	# Подтверждаем прокачку
	var confirm_btn: Button = null
	for node in overlay.find_children("*", "Button", true, false):
		if "Разобрать и прокачать" in (node as Button).text:
			confirm_btn = node as Button
			break

	if confirm_btn == null:
		printerr("Кнопка подтверждения не найдена в модалке!")
		overlay.queue_free()
		mm._close_relic_upgrade_modal()
		mm.queue_free()
		return false

	confirm_btn.pressed.emit()

	# Проверяем результат
	if target_r.level != 12:
		printerr("Реликвия должна была достигнуть максимального 12 уровня! Текущий: %d" % target_r.level)
		mm._close_relic_upgrade_modal()
		mm.queue_free()
		return false

	# Проверяем инвентарь:
	var count_3s := 0
	var count_4s := 0
	var count_5s := 0
	for r in TeamConfig.relic_inventory:
		if r.uid == target_r.uid:
			continue
		var rar: int = int(r.get("rarity", 0))
		if rar == 3: count_3s += 1
		elif rar == 4: count_4s += 1
		elif rar == 5: count_5s += 1

	# Из 60 трехзвездочных реликвий должно было уйти ровно 48, осталось 12
	if count_3s != 12:
		printerr("Должно было остаться ровно 12 шт. 3★ реликвий! Осталось: %d" % count_3s)
		mm._close_relic_upgrade_modal()
		mm.queue_free()
		return false

	# Все 4★ (10 шт.) и 5★ (5 шт.) должны остаться невредимыми
	if count_4s != 10:
		printerr("4★ реликвии были ошибочно затронуты! Осталось: %d из 10" % count_4s)
		mm._close_relic_upgrade_modal()
		mm.queue_free()
		return false

	if count_5s != 5:
		printerr("5★ реликвии были ошибочно затронуты! Осталось: %d из 5" % count_5s)
		mm._close_relic_upgrade_modal()
		mm.queue_free()
		return false

	mm._close_relic_upgrade_modal()
	mm.queue_free()
	return true

# 5. Прокачка до макс. при ограниченном числе 3★ реликвий
func test_5_upgrade_to_max_partial_when_limited_3star() -> bool:
	var mm = MainMenuScene.instantiate()
	add_child(mm)

	TeamConfig.current_level_progress = 42
	TeamConfig.relic_inventory.clear()

	# 5★ реликвия (ур. 0). До ур. 4 нужно 300+400+550+750 = 2000 XP
	var target_r := _create_dummy_relic("target_5star", 5, 0)
	TeamConfig.relic_inventory.append(target_r)

	# Добавляем всего 5 шт. 3★ реликвий = 2,500 XP
	for i in range(5):
		TeamConfig.relic_inventory.append(_create_dummy_relic("feed_3s_%d" % i, 3, 0))

	mm._show_relic_upgrade_modal(target_r)
	mm._on_upgrade_to_max_pressed()

	var overlay = mm.get_child(mm.get_child_count() - 1)
	var confirm_btn: Button = null
	for node in overlay.find_children("*", "Button", true, false):
		if "Разобрать и прокачать" in (node as Button).text:
			confirm_btn = node as Button
			break

	confirm_btn.pressed.emit()

	# Опыт: 2,500 XP. Ур. 4 (2000 XP) + 500 XP на ур. 5
	if target_r.level != 4:
		printerr("Ожидался 4 уровень реликвии при частичной прокачке! Текущий: %d" % target_r.level)
		mm._close_relic_upgrade_modal()
		mm.queue_free()
		return false

	if target_r.exp != 500:
		printerr("Ожидался остаток опыта 500 XP! Текущий: %d" % target_r.exp)
		mm._close_relic_upgrade_modal()
		mm.queue_free()
		return false

	# Все 5 шт. 3★ были израсходованы
	var remaining_3s := 0
	for r in TeamConfig.relic_inventory:
		if r.uid != target_r.uid and int(r.get("rarity", 0)) == 3:
			remaining_3s += 1

	if remaining_3s != 0:
		printerr("Все 3★ реликвии должны быть израсходованы! Осталось: %d" % remaining_3s)
		mm._close_relic_upgrade_modal()
		mm.queue_free()
		return false

	mm._close_relic_upgrade_modal()
	mm.queue_free()
	return true
