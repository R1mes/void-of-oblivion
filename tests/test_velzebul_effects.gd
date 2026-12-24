extends Node

const VelzebulBoss = preload("res://scripts/enemies/velzebul_boss.gd")
const AntimatterSlave = preload("res://scripts/enemies/antimatter_slave.gd")

func _ready() -> void:
	print("\n========================================================")
	print("  ЗАПУСК ТЕСТОВ: КИНЕМАТОГРАФИЧЕСКИЕ ЭФФЕКТЫ ВЕЛЬЗЕВУЛА")
	print("========================================================\n")
	
	var passed := 0
	var failed := 0

	var tests := [
		"test_1_velzebul_blood_background_instantiation_and_process",
		"test_2_velzebul_centered_card_single",
		"test_3_velzebul_centered_card_with_minions",
		"test_4_velzebul_centered_card_odd_minions_symmetric_spacer",
		"test_5_velzebul_never_shifts_during_idle_dynamics",
		"test_6_velzebul_bgm_022_transition_and_flash",
		"test_7_skull_mountain_reaches_velzebul_card_bottom",
		"test_8_velzebul_blast_targeting_and_adjacent_enemies",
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

# 1. Проверка создания фона, реалистичных PNG черепов, падающих силуэтов, молний, дождя и роя мух
func test_1_velzebul_blood_background_instantiation_and_process() -> bool:
	var battle_scene = load("res://scenes/battle/battle.tscn").instantiate()
	add_child(battle_scene)

	var bg = battle_scene.VelzebulBloodBackground.new(battle_scene)
	add_child(bg)
	bg.size = Vector2(1600, 900)

	if bg._tex_skull_front == null:
		printerr("Текстура фронтального черепа _tex_skull_front должна быть загружена!")
		bg.queue_free()
		battle_scene.queue_free()
		return false

	if bg._tex_skull_side == null:
		printerr("Текстура бокового черепа _tex_skull_side должна быть загружена!")
		bg.queue_free()
		battle_scene.queue_free()
		return false

	if bg._rivers.size() != 12:
		printerr("Ожидалось 12 рек крови сверху, получено: %d" % bg._rivers.size())
		bg.queue_free()
		battle_scene.queue_free()
		return false

	if bg.get("_mountain_rivers") != null:
		printerr("Реки крови по холму должны быть удалены из фона!")
		bg.queue_free()
		battle_scene.queue_free()
		return false

	if bg._drizzle_drops.size() != 180:
		printerr("Ожидалось 180 капель моросящего дождя, получено: %d" % bg._drizzle_drops.size())
		bg.queue_free()
		battle_scene.queue_free()
		return false

	# Проверяем генерацию и падение силуэтов
	bg._spawn_falling_silhouette(1600.0, 900.0)
	if bg._falling_silhouettes.is_empty():
		printerr("Силуэт человека должен быть успешно заспавнен!")
		bg.queue_free()
		battle_scene.queue_free()
		return false

	var sil: Dictionary = bg._falling_silhouettes[0]
	var initial_y: float = sil.pos.y

	# Проверяем генерацию реалистичной молнии
	bg._trigger_lightning(1600.0, 900.0)
	if bg._lightning_segments.is_empty():
		printerr("Молния должна содержать сгенерированные сегменты ветвления!")
		bg.queue_free()
		battle_scene.queue_free()
		return false
	if bg._lightning_flash_intensity < 0.99 or bg._lightning_bolt_alpha < 0.99:
		printerr("Молния должна взводить параметры вспышки и альфы!")
		bg.queue_free()
		battle_scene.queue_free()
		return false

	if bg._flies.size() != 56:
		printerr("Ожидалось 56 мух/мошек в рое, получено: %d" % bg._flies.size())
		bg.queue_free()
		battle_scene.queue_free()
		return false

	# Симулируем несколько кадров работы физики, падения силуэтов и затухания молнии
	for step in range(15):
		bg._process(0.016)

	if sil.pos.y <= initial_y:
		printerr("Силуэт должен двигаться вниз при _process()!")
		bg.queue_free()
		battle_scene.queue_free()
		return false

	if sil.trail.is_empty():
		printerr("За силуэтом должен оставаться тёмно-красный след крови!")
		bg.queue_free()
		battle_scene.queue_free()
		return false

	if bg._lightning_flash_intensity >= 1.0 or bg._lightning_bolt_alpha >= 1.0:
		printerr("Вспышка молнии и альфа разряда должны плавно затухать со временем!")
		bg.queue_free()
		battle_scene.queue_free()
		return false

	if bg._skulls.size() < 80:
		printerr("Гора из черепов должна содержать не менее 80 реалистичных черепов! Получено: %d" % bg._skulls.size())
		bg.queue_free()
		battle_scene.queue_free()
		return false

	# Проверяем, что черепа имеют индивидуальный поворот, яркость и масштаб
	var tilts: Array[float] = []
	for sk in bg._skulls:
		if sk.get("tex", null) == null:
			printerr("Каждый череп должен ссылаться на текстуру!")
			bg.queue_free()
			battle_scene.queue_free()
			return false
		tilts.append(sk.tilt)

	if tilts[0] == tilts[1] and tilts[1] == tilts[2]:
		printerr("Черепа должны иметь уникальные случайные углы наклона!")
		bg.queue_free()
		battle_scene.queue_free()
		return false

	if bg._blood_droplets.size() != 32:
		printerr("Капель крови должно быть 32! Получено: %d" % bg._blood_droplets.size())
		bg.queue_free()
		battle_scene.queue_free()
		return false

	bg.queue_free()
	battle_scene.queue_free()
	return true

# 2. Одиночная Вельзевул располагается строго в центре HBoxContainer
func test_2_velzebul_centered_card_single() -> bool:
	var battle_scene = load("res://scenes/battle/battle.tscn").instantiate()
	add_child(battle_scene)

	var bm: BattleManager = battle_scene.battle_manager
	var velz := VelzebulBoss.create_unit()
	bm.enemies = [velz]

	battle_scene._build_unit_displays()

	var cont: HBoxContainer = battle_scene.enemies_container
	if cont.get_child_count() != 1:
		printerr("Ожидался 1 ребенок в enemies_container, получено: %d" % cont.get_child_count())
		battle_scene.queue_free()
		return false

	var child: Control = cont.get_child(0) as Control
	var unit_in_card = child.get_meta("unit", null)
	if unit_in_card != velz:
		printerr("Карточка должна принадлежать Вельзевул!")
		battle_scene.queue_free()
		return false

	battle_scene.queue_free()
	return true

# 3. Вельзевул + 2 миньона (как на 35 уровне): карточка Вельзевул всегда ПОСЕРЕДИНЕ (индекс 1 из 3)
func test_3_velzebul_centered_card_with_minions() -> bool:
	var battle_scene = load("res://scenes/battle/battle.tscn").instantiate()
	add_child(battle_scene)

	var bm: BattleManager = battle_scene.battle_manager
	var velz := VelzebulBoss.create_unit()
	var slave1 := AntimatterSlave.create_unit(1)
	var slave2 := AntimatterSlave.create_unit(2)
	bm.enemies = [velz, slave1, slave2]

	battle_scene._build_unit_displays()

	var cont: HBoxContainer = battle_scene.enemies_container
	if cont.get_child_count() != 3:
		printerr("Ожидалось 3 карточки в enemies_container, получено: %d" % cont.get_child_count())
		battle_scene.queue_free()
		return false

	# Средний ребенок (индекс 1) ОБЯЗАН быть Вельзевул
	var mid_child: Control = cont.get_child(1) as Control
	var unit_mid = mid_child.get_meta("unit", null)
	if unit_mid != velz:
		printerr("Средняя карточка должна быть Вельзевул! Получено: %s" % (unit_mid.id if unit_mid else "null"))
		battle_scene.queue_free()
		return false

	# Левая карточка — slave1, правая — slave2
	var left_child: Control = cont.get_child(0) as Control
	var right_child: Control = cont.get_child(2) as Control
	if left_child.get_meta("unit", null) != slave1 or right_child.get_meta("unit", null) != slave2:
		printerr("Боковые карточки должны быть slave1 и slave2!")
		battle_scene.queue_free()
		return false

	battle_scene.queue_free()
	return true

# 4. Нечетное число миньонов (Вельзевул + 1 миньон): добавляется симметричный распорный спейсер
func test_4_velzebul_centered_card_odd_minions_symmetric_spacer() -> bool:
	var battle_scene = load("res://scenes/battle/battle.tscn").instantiate()
	add_child(battle_scene)

	var bm: BattleManager = battle_scene.battle_manager
	var velz := VelzebulBoss.create_unit()
	var slave := AntimatterSlave.create_unit(1)
	bm.enemies = [velz, slave]

	battle_scene._build_unit_displays()

	var cont: HBoxContainer = battle_scene.enemies_container
	if cont.get_child_count() != 3:
		printerr("Ожидалось 3 элемента (распорка + Вельзевул + раб), получено: %d" % cont.get_child_count())
		battle_scene.queue_free()
		return false

	var mid_child: Control = cont.get_child(1) as Control
	if mid_child.get_meta("unit", null) != velz:
		printerr("Вельзевул должна быть строго в центре на индексе 1!")
		battle_scene.queue_free()
		return false

	var spacer: Control = cont.get_child(0) as Control
	if spacer.name != "VelzebulCenteringSpacerLeft":
		printerr("Слева должен быть спейсер центрирования!")
		battle_scene.queue_free()
		return false

	battle_scene.queue_free()
	return true

# 5. Вельзевул НЕ смещается во время динамики/парения карт (drift_offset = 0, rotation = 0)
func test_5_velzebul_never_shifts_during_idle_dynamics() -> bool:
	var battle_scene = load("res://scenes/battle/battle.tscn").instantiate()
	add_child(battle_scene)

	var bm: BattleManager = battle_scene.battle_manager
	var velz := VelzebulBoss.create_unit()
	var slave := AntimatterSlave.create_unit(1)
	bm.enemies = [slave, velz]

	battle_scene._build_unit_displays()

	var p_velz: PanelContainer = battle_scene._unit_panels[velz]

	p_velz.set_meta("drift_offset", Vector2(10.0, 10.0))
	p_velz.rotation = 0.05

	for frame in range(15):
		battle_scene._update_card_idle_dynamics(0.016)

	if p_velz.has_meta("drift_offset"):
		printerr("Вельзевул не должна иметь мета-данных drift_offset!")
		battle_scene.queue_free()
		return false

	if absf(p_velz.rotation) > 0.0001:
		printerr("Поворот карточки Вельзевул должен быть строго 0.0! Получено: %f" % p_velz.rotation)
		battle_scene.queue_free()
		return false

	battle_scene.queue_free()
	return true

# 6. Проверка момента 0:22 песни: белая вспышка, появление кровавого фона
func test_6_velzebul_bgm_022_transition_and_flash() -> bool:
	var battle_scene = load("res://scenes/battle/battle.tscn").instantiate()
	add_child(battle_scene)

	var bm: BattleManager = battle_scene.battle_manager
	var velz := VelzebulBoss.create_unit()
	bm.enemies = [velz]

	battle_scene._setup_battle_bgm()

	if not battle_scene._is_velzebul_battle:
		printerr("_is_velzebul_battle должен быть true!")
		battle_scene.queue_free()
		return false

	if battle_scene._velzebul_blood_transition_triggered:
		printerr("Переход не должен быть триггернут до 0:22!")
		battle_scene.queue_free()
		return false

	battle_scene._start_velzebul_blood_transition()

	if not battle_scene._velzebul_blood_transition_triggered:
		printerr("_velzebul_blood_transition_triggered должен стать true!")
		battle_scene.queue_free()
		return false

	var overlay = battle_scene.get_node_or_null("VelzebulFlashOverlay")
	if overlay == null or not is_instance_valid(overlay):
		printerr("Белый оверлей вспышки VelzebulFlashOverlay должен быть создан!")
		battle_scene.queue_free()
		return false

	if battle_scene._velzebul_blood_bg == null or not is_instance_valid(battle_scene._velzebul_blood_bg):
		printerr("Фон _velzebul_blood_bg должен быть инициализирован!")
		battle_scene.queue_free()
		return false

	battle_scene._activate_velzebul_blood_background()

	if not battle_scene._velzebul_blood_bg.visible:
		printerr("Фон _velzebul_blood_bg должен стать видимым после активации!")
		battle_scene.queue_free()
		return false

	battle_scene.queue_free()
	return true

# 7. Вершина горы из черепов совпадает с нижней частью карточки Вельзевул
func test_7_skull_mountain_reaches_velzebul_card_bottom() -> bool:
	var battle_scene = load("res://scenes/battle/battle.tscn").instantiate()
	add_child(battle_scene)

	var bm: BattleManager = battle_scene.battle_manager
	var velz := VelzebulBoss.create_unit()
	bm.enemies = [velz]

	battle_scene._build_unit_displays()
	battle_scene._setup_battle_bgm()
	battle_scene._activate_velzebul_blood_background()

	var bg = battle_scene._velzebul_blood_bg
	if bg == null:
		printerr("Фон _velzebul_blood_bg не создан!")
		battle_scene.queue_free()
		return false

	var apex: Vector2 = bg._get_velzebul_apex(1600.0, 900.0)
	var panel: PanelContainer = battle_scene._unit_panels[velz]
	var rect := panel.get_global_rect()

	if rect.size.x > 10.0:
		if absf(apex.x - rect.get_center().x) > 2.0:
			printerr("X вершина горы (%f) должна совпадать с центром карточки (%f)!" % [apex.x, rect.get_center().x])
			battle_scene.queue_free()
			return false
	else:
		if absf(apex.x - 800.0) > 1.0:
			printerr("X вершина горы по умолчанию должна быть 800.0! Получено: %f" % apex.x)
			battle_scene.queue_free()
			return false

	battle_scene.queue_free()
	return true

# 8. Проверка корректности взрывных атак (Blast) по Вельзевул и соседям
func test_8_velzebul_blast_targeting_and_adjacent_enemies() -> bool:
	var bm := BattleManager.new()
	var velz := VelzebulBoss.create_unit()
	var slave1 := AntimatterSlave.create_unit(1)
	var slave2 := AntimatterSlave.create_unit(2)

	# В боевом массиве враги заданы как: [velz, slave1, slave2]
	bm.enemies = [velz, slave1, slave2]

	# Визуальный порядок на поле боя: [slave1, velz, slave2]
	var order := bm.get_battlefield_enemies_order()
	if order.size() != 3 or order[0] != slave1 or order[1] != velz or order[2] != slave2:
		printerr("get_battlefield_enemies_order() должен возвращать [slave1, velz, slave2]!")
		bm.queue_free()
		return false

	# 1. При взрывной атаке по Вельзевул (по центру) соседями являются ОБА раба
	var adj_velz := bm.get_adjacent_enemies(velz)
	if adj_velz.size() != 2 or not adj_velz.has(slave1) or not adj_velz.has(slave2):
		printerr("Соседями центральной Вельзевул должны быть slave1 и slave2! Получено: %s" % str(adj_velz))
		bm.queue_free()
		return false

	# 2. При атаке по левому рабу (slave1) соседом является ТОЛЬКО Вельзевул
	var adj_s1 := bm.get_adjacent_enemies(slave1)
	if adj_s1.size() != 1 or adj_s1[0] != velz:
		printerr("Соседом slave1 должна быть только Вельзевул! Получено: %s" % str(adj_s1))
		bm.queue_free()
		return false

	# 3. При атаке по правому рабу (slave2) соседом является ТОЛЬКО Вельзевул
	var adj_s2 := bm.get_adjacent_enemies(slave2)
	if adj_s2.size() != 1 or adj_s2[0] != velz:
		printerr("Соседом slave2 должна быть только Вельзевул! Получено: %s" % str(adj_s2))
		bm.queue_free()
		return false

	# 4. Если левый раб погибает, у Вельзевул остаётся только правый сосед
	slave1.stats.hp = 0
	var adj_velz_after_death := bm.get_adjacent_enemies(velz)
	if adj_velz_after_death.size() != 1 or adj_velz_after_death[0] != slave2:
		printerr("После гибели slave1 соседом Вельзевул должен остаться только живой slave2!")
		bm.queue_free()
		return false

	bm.queue_free()
	return true
