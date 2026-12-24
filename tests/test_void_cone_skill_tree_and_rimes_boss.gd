extends Node

func _ready() -> void:
	print("\n========================================================")
	print("  ЗАПУСК ТЕСТОВ: КОНУС ПУСТОТА, ДЕРЕВО НАВЫКОВ И БОСС РАЙМС")
	print("========================================================\n")

	var passed := 0
	var total := 15

	if test_void_cone_unlocked_and_saved():
		print("  [PASS] test_1_void_cone_unlocked_and_saved")
		passed += 1
	else:
		printerr("  [FAIL] test_1_void_cone_unlocked_and_saved")

	if test_shoji_swan_skill_tree_parsing():
		print("  [PASS] test_2_shoji_swan_skill_tree_parsing")
		passed += 1
	else:
		printerr("  [FAIL] test_2_shoji_swan_skill_tree_parsing")

	if test_rimes_final_boss_resistances():
		print("  [PASS] test_3_rimes_final_boss_resistances")
		passed += 1
	else:
		printerr("  [FAIL] test_3_rimes_final_boss_resistances")

	if test_anomaly_cycle_buff_and_summon_inheritance():
		print("  [PASS] test_4_anomaly_cycle_buff_and_summon_inheritance")
		passed += 1
	else:
		printerr("  [FAIL] test_4_anomaly_cycle_buff_and_summon_inheritance")

	if test_cloud_promo_codes_disabled():
		print("  [PASS] test_5_cloud_promo_codes_disabled")
		passed += 1
	else:
		printerr("  [FAIL] test_5_cloud_promo_codes_disabled")

	if test_rimes_anomaly_toughness_900_and_cycle_reduction():
		print("  [PASS] test_6_rimes_anomaly_toughness_900_and_cycle_reduction")
		passed += 1
	else:
		printerr("  [FAIL] test_6_rimes_anomaly_toughness_900_and_cycle_reduction")

	if test_marina_talent_delay_50():
		print("  [PASS] test_7_marina_talent_delay_50")
		passed += 1
	else:
		printerr("  [FAIL] test_7_marina_talent_delay_50")

	if test_lenskaya_e2_delay_and_def_ignore():
		print("  [PASS] test_8_lenskaya_e2_delay_and_def_ignore")
		passed += 1
	else:
		printerr("  [FAIL] test_8_lenskaya_e2_delay_and_def_ignore")

	if test_suitable_characters_for_light_cones():
		print("  [PASS] test_9_suitable_characters_for_light_cones")
		passed += 1
	else:
		printerr("  [FAIL] test_9_suitable_characters_for_light_cones")

	if test_masked_silhouette_bgm_phases():
		print("  [PASS] test_10_masked_silhouette_bgm_phases")
		passed += 1
	else:
		printerr("  [FAIL] test_10_masked_silhouette_bgm_phases")

	if test_masked_silhouette_level_20_hp():
		print("  [PASS] test_11_masked_silhouette_level_20_hp")
		passed += 1
	else:
		printerr("  [FAIL] test_11_masked_silhouette_level_20_hp")

	if test_marina_skill_e_group_targeting():
		print("  [PASS] test_12_marina_skill_e_group_targeting")
		passed += 1
	else:
		printerr("  [FAIL] test_12_marina_skill_e_group_targeting")

	if test_remembrance_memosprite_skill_tree():
		print("  [PASS] test_13_remembrance_memosprite_skill_tree")
		passed += 1
	else:
		printerr("  [FAIL] test_13_remembrance_memosprite_skill_tree")

	if test_console_vectors_no_console_allies():
		print("  [PASS] test_14_console_vectors_no_console_allies")
		passed += 1
	else:
		printerr("  [FAIL] test_14_console_vectors_no_console_allies")

	if test_suitable_characters_for_relics_and_db_tabs():
		print("  [PASS] test_15_suitable_characters_for_relics_and_db_tabs")
		passed += 1
	else:
		printerr("  [FAIL] test_15_suitable_characters_for_relics_and_db_tabs")

	print("\n--------------------------------------------------------")
	print("  РЕЗУЛЬТАТ: Пройдено: %d / %d  (Ошибок: %d)" % [passed, total, total - passed])
	print("========================================================\n")

	if passed == total:
		get_tree().quit(0)
	else:
		get_tree().quit(1)

func test_void_cone_unlocked_and_saved() -> bool:
	TeamConfig.reset_all_progress()
	if not ("void_dot" in TeamConfig.unlocked_light_cones):
		printerr("Конус void_dot должен быть в unlocked_light_cones по умолчанию!")
		return false

	TeamConfig.set_saved_build("vika", {"light_cone": "void_dot"})
	var saved := TeamConfig.get_saved_build("vika")
	if saved.get("light_cone", "") != "void_dot":
		printerr("Билд с конусом void_dot должен корректно сохраняться!")
		return false
	return true

func test_shoji_swan_skill_tree_parsing() -> bool:
	var scene = load("res://scenes/main_menu/main_menu.tscn").instantiate()
	add_child(scene)

	var nodes: Array[Dictionary] = scene._parse_character_skill_tree_nodes("shoji_swan")
	var ult_node: Dictionary = {}
	var trace1_node: Dictionary = {}
	var trace2_node: Dictionary = {}
	var trace3_node: Dictionary = {}

	for n in nodes:
		if n.get("id") == "ult":
			ult_node = n
		elif n.get("id") == "trace_1":
			trace1_node = n
		elif n.get("id") == "trace_2":
			trace2_node = n
		elif n.get("id") == "trace_3":
			trace3_node = n

	var ult_desc: String = ult_node.get("desc", "")
	# Ульта не должна содержать таланты, следы или эйдолоны
	if ult_desc.contains("💡 Талант") or ult_desc.contains("⚡ [b]Следы") or ult_desc.contains("Эйдолоны"):
		printerr("Описание Сверхспособности Сёдзи перегружено чужими секциями: %s" % ult_desc)
		scene.queue_free()
		return false

	if not ult_desc.contains("145% СА"):
		printerr("Описание Сверхспособности Сёдзи не содержит правильный текст ульты: %s" % ult_desc)
		scene.queue_free()
		return false

	var t1_desc: String = trace1_node.get("desc", "")
	var t2_desc: String = trace2_node.get("desc", "")
	var t3_desc: String = trace3_node.get("desc", "")

	if not t1_desc.contains("Вектор"):
		printerr("След 1 Сёдзи должен содержать восстановление Векторов, получено: %s" % t1_desc)
		scene.queue_free()
		return false

	if not t2_desc.contains("20% скорости"):
		printerr("След 2 Сёдзи должен содержать скорость ульты, получено: %s" % t2_desc)
		scene.queue_free()
		return false

	if not t3_desc.contains("пробития всех сопротивлений"):
		printerr("След 3 Сёдзи должен содержать пробитие сопротивлений от скорости, получено: %s" % t3_desc)
		scene.queue_free()
		return false

	# Проверка Даши: отсутствие фаз возвышения, След A6 и наличие «Информация недоступна»
	var dasha_nodes: Array[Dictionary] = scene._parse_character_skill_tree_nodes("dasha")
	for dn in dasha_nodes:
		var d_id: String = String(dn.get("id", ""))
		var d_name: String = String(dn.get("name", ""))
		var d_sname: String = String(dn.get("short_name", ""))
		var d_desc: String = String(dn.get("desc", ""))
		if d_name.contains("A6") or d_sname.contains("A6") or d_name.contains("Возвышение"):
			printerr("След Даши не должен содержать A6 или Возвышение: %s" % d_name)
			scene.queue_free()
			return false
		if d_desc.contains("возвышении") or d_desc.contains("фазу"):
			printerr("След Даши содержит упоминание фаз возвышения: %s" % d_desc)
			scene.queue_free()
			return false
		if d_id == "trace_3":
			if d_desc != "Информация недоступна":
				printerr("У Даши нет Следа 3, должно быть 'Информация недоступна', получено: %s" % d_desc)
				scene.queue_free()
				return false

	# Проверка настройки отряда перед Симуляцией Аномалий
	scene._start_anomaly_simulation_battle()
	if not scene.is_anomaly_simulation_setup:
		printerr("is_anomaly_simulation_setup должен быть true!")
		scene.queue_free()
		return false
	if not scene.level_team_setup_screen.visible:
		printerr("level_team_setup_screen должен быть виден для настройки отряда перед Симуляцией Аномалий!")
		scene.queue_free()
		return false

	scene.queue_free()
	return true

func test_rimes_final_boss_resistances() -> bool:
	var boss := RimesFinalBoss.create_unit()
	var stats_text := BattleInfoProvider.get_stats_text(boss)
	# Проверяем, что отображается 20%
	if not stats_text.contains("20%"):
		printerr("Характеристики босса Раймса должны указывать 20% сопротивлений, получено:\n%s" % stats_text)
		return false

	# В Симуляции Аномалий все уязвимости открыты, но all_res_20 гарантирует 20%
	boss.weaknesses = [
		CombatConstants.Element.QUANTUM,
		CombatConstants.Element.ICE,
		CombatConstants.Element.PHYSICAL,
		CombatConstants.Element.FIRE,
		CombatConstants.Element.WIND,
		CombatConstants.Element.LIGHTNING,
		CombatConstants.Element.IMAGINARY
	]
	var stats_text_weak := BattleInfoProvider.get_stats_text(boss)
	if stats_text_weak.contains(">0%<"):
		printerr("Даже при открытых уязвимостях босс с all_res_20 не должен показывать 0% сопротивлений!")
		return false
	return true

func test_anomaly_cycle_buff_and_summon_inheritance() -> bool:
	var bm := BattleManager.new()
	var boss := RimesFinalBoss.create_unit()
	boss.slot_index = 2
	boss.set_meta("anomaly_cycle_dmg_buff", 0.50) # +50% урона
	bm.enemies = [boss]

	var statuses_text := BattleInfoProvider.get_statuses_text(boss)
	if not statuses_text.contains("+50%"):
		printerr("Статус аномального усиления должен отображаться в инфо: %s" % statuses_text)
		return false

	# Призываем лапы
	RimesFinalBoss._summon_void_paws(boss, bm)
	var found_paw := false
	for e in bm.enemies:
		if e.id == "void_paws":
			found_paw = true
			if float(e.get_meta("anomaly_cycle_dmg_buff", 0.0)) != 0.50:
				printerr("Призванная лапа не унаследовала anomaly_cycle_dmg_buff от босса!")
				return false
	if not found_paw:
		printerr("Лапы не были призваны на поле боя!")
		return false
	return true

func test_cloud_promo_codes_disabled() -> bool:
	if PromoService.CLOUD_PROMO_CODES_ENABLED:
		printerr("CLOUD_PROMO_CODES_ENABLED должен быть false для отключения облачных промокодов!")
		return false
	return true

func test_rimes_anomaly_toughness_900_and_cycle_reduction() -> bool:
	var bm := BattleManager.new()
	LevelManager.setup_anomaly_simulation_battle(bm)
	if bm.enemies.is_empty():
		printerr("Босс не был инициализирован в Симуляции Аномалий!")
		return false
	var boss: CombatUnit = bm.enemies[0]
	if boss.toughness != 900.0 or boss.max_toughness != 900.0:
		printerr("Стойкость босса Раймса в Симуляции Аномалий должна быть 900, получено: %f / %f" % [boss.toughness, boss.max_toughness])
		return false
	
	# Проверяем формулу мультипликатора хила и щитов
	var mult_1 := LevelManager.get_anomaly_cycle_heal_shield_mult(1)
	var mult_9 := LevelManager.get_anomaly_cycle_heal_shield_mult(9)
	var mult_10 := LevelManager.get_anomaly_cycle_heal_shield_mult(10)
	var mult_11 := LevelManager.get_anomaly_cycle_heal_shield_mult(11)
	var mult_20 := LevelManager.get_anomaly_cycle_heal_shield_mult(20)

	if mult_1 != 1.0 or mult_9 != 1.0:
		printerr("До 10 цикла мультипликатор должен быть 1.0, получено: c1=%f, c9=%f" % [mult_1, mult_9])
		return false
	if abs(mult_10 - 0.95) > 0.0001:
		printerr("На 10 цикле мультипликатор должен быть 0.95, получено: %f" % mult_10)
		return false
	if abs(mult_11 - (0.95 * 0.95)) > 0.0001:
		printerr("На 11 цикле мультипликатор должен быть 0.9025, получено: %f" % mult_11)
		return false
	if mult_20 >= mult_10 or mult_20 <= 0.0:
		printerr("На 20 цикле мультипликатор должен прогрессивно уменьшаться, но быть > 0, получено: %f" % mult_20)
		return false

	# Проверяем реальное ослабление щита и хила через боевой юнит / battle_manager
	var ally := CombatUnit.new()
	ally.id = "test_ally"
	ally.stats.max_hp = 1000.0
	ally.stats.hp = 500.0
	ally.set_meta("anomaly_heal_shield_mult", 0.5)

	# Щит: базовый 100, при mult 0.5 должен стать 50
	ally.add_shield(100.0, 2, "test_sh")
	if float(ally.get_meta("shield_value", 0.0)) != 50.0:
		printerr("add_shield должен учитывать anomaly_heal_shield_mult, ожидалось 50, получено: %f" % float(ally.get_meta("shield_value", 0.0)))
		return false

	# Хил: лечим на 200, при mult 0.5 должно вылечить на 100
	bm.allies = [ally]
	bm.heal_unit(ally, 200.0)
	if ally.stats.hp != 600.0:
		printerr("heal_unit должен учитывать anomaly_heal_shield_mult, ожидалось 600 ХП, получено: %f" % ally.stats.hp)
		return false

	return true

func test_marina_talent_delay_50() -> bool:
	if CombatConstants.SUPPRESSION_BREAK_EXTRA_DELAY != 0.50:
		printerr("SUPPRESSION_BREAK_EXTRA_DELAY должен быть равен 0.50, получено: %f" % CombatConstants.SUPPRESSION_BREAK_EXTRA_DELAY)
		return false
	var marina_desc := BattleInfoProvider._marina_skills(0)
	if not marina_desc.contains("50%"):
		printerr("Описание таланта Марины должно содержать 50%% отложения действия, получено:\n%s" % marina_desc)
		return false
	if marina_desc.contains("75%"):
		printerr("Описание таланта Марины не должно больше содержать 75%%!")
		return false
	return true

func test_lenskaya_e2_delay_and_def_ignore() -> bool:
	# 1. Проверяем описание E2 в CHARACTER_EIDOLONS
	var MainMenuScene = load("res://scenes/main_menu/main_menu.tscn")
	var mm = MainMenuScene.instantiate()
	var e2_text: String = mm.EIDOLON_DESCRIPTIONS.get("lenskaya", {}).get("E2", "")
	mm.queue_free()
	if not e2_text.contains("2%"):
		printerr("Описание E2 Ленской должно содержать 2%% отложения действия, получено: %s" % e2_text)
		return false
	if e2_text.contains("7%"):
		printerr("Описание E2 Ленской не должно содержать 7%%, получено: %s" % e2_text)
		return false

	# 2. Проверяем игнорирование 40% защиты при FUA всех союзников
	var bm := BattleManager.new()
	var lenskaya := LenskayaAbilities.create_unit(2)
	var ally := CombatUnit.new()
	ally.id = "ally_attacker"
	ally.display_name = "Союзник"
	ally.is_ally = true
	
	var enemy := CombatUnit.new()
	enemy.id = "dummy_enemy"
	enemy.display_name = "Враг"
	enemy.is_ally = false
	enemy.stats.hp = 10000.0
	enemy.stats.max_hp = 10000.0
	enemy.stats.def = 1000.0
	
	bm.allies = [lenskaya, ally]
	bm.enemies = [enemy]
	
	var res_normal: Dictionary = bm.calc_dmg(ally, enemy, 1.0, 0.0, false, 0.0, 0.0, false, true, "Basic")
	var res_fua: Dictionary = bm.calc_dmg(ally, enemy, 1.0, 0.0, false, 0.0, 0.0, false, true, "Бонус-атака")
	if float(res_fua.damage) <= float(res_normal.damage):
		printerr("FUA союзника при E2 Ленской должно наносить больше урона за счет игнорирования 40%% защиты (fua: %f, basic: %f)" % [float(res_fua.damage), float(res_normal.damage)])
		return false
		
	# 3. Проверяем отложение действия цели при FUA союзника (2%)
	var initial_av: float = enemy.action_value
	LenskayaAbilities.on_ally_fua(ally, enemy, bm)
	var delay_amt: float = enemy.action_value - initial_av
	# delay_action(2.0) добавляет 2% от base_action_value: (2.0 / 100.0) * base_av
	var expected_delay: float = enemy.base_action_value * 0.02
	if absf(delay_amt - expected_delay) > 0.01:
		printerr("FUA союзника при E2 Ленской должно откладывать действие на 2%% (задержка: %f, ожидали: %f)" % [delay_amt, expected_delay])
		return false
		
	return true

func test_suitable_characters_for_light_cones() -> bool:
	# 1. Проверяем "План по спасению мира" (Разрушение, бонус-атаки) -> только Ленская
	var chars_save_world: Array[String] = CharacterRegistry.get_suitable_characters_for_cone("save_the_world_plan")
	if not chars_save_world.has("Ленская"):
		printerr("save_the_world_plan должен подходить Ленской!")
		return false
	if chars_save_world.has("Вика") or chars_save_world.has("Мусиенко"):
		printerr("save_the_world_plan НЕ должен подходить Вике или Мусиенко (они играют от HP, а не FUA)!")
		return false

	# 2. Проверяем "Падение мира неизбежно" (Разрушение, HP) -> Вика, Мусиенко
	var chars_fall: Array[String] = CharacterRegistry.get_suitable_characters_for_cone("inevitable_fall")
	if not chars_fall.has("Вика") or not chars_fall.has("Мусиенко"):
		printerr("inevitable_fall должен подходить Вике и Мусиенко!")
		return false
	if chars_fall.has("Ленская") or chars_fall.has("Даша"):
		printerr("inevitable_fall НЕ должен подходить Ленской или Даше!")
		return false

	# 3. Проверяем "И вновь я один" (Память) -> Раймс • Восхождение, Марина • Хранитель небес
	var chars_alone: Array[String] = CharacterRegistry.get_suitable_characters_for_cone("alone_again")
	if not chars_alone.has("Раймс • Восхождение") or not chars_alone.has("Марина • Хранитель небес"):
		printerr("alone_again должен подходить Раймсу • Восхождение и Марине • Хранитель небес!")
		return false

	# 4. Проверяем отображение в модалке инвентаря
	var MainMenuScene = load("res://scenes/main_menu/main_menu.tscn")
	var mm = MainMenuScene.instantiate()
	mm._show_light_cone_details_modal("save_the_world_plan")
	var modal = mm.find_child("LightConeDetailsModal", true, false)
	if modal == null:
		mm.queue_free()
		printerr("Модальное окно конуса не открылось!")
		return false
	var comp_lbl = modal.find_child("ConeCompatibleText", true, false) as RichTextLabel
	if comp_lbl == null:
		mm.queue_free()
		printerr("ConeCompatibleText не найден в модальном окне конуса!")
		return false
	var text: String = comp_lbl.text
	mm.queue_free()

	if not text.contains("Ленская"):
		printerr("Текст модалки должен содержать Ленскую: %s" % text)
		return false
	if text.contains("Вика") or text.contains("Мусиенко") or text.contains("Даша"):
		printerr("Текст модалки НЕ должен содержать всех персонажей Разрушения: %s" % text)
		return false

	return true

func test_masked_silhouette_bgm_phases() -> bool:
	var BattleScene = load("res://scenes/battle/battle.tscn")
	var battle = BattleScene.instantiate()
	var bm = BattleManager.new()
	battle.battle_manager = bm
	
	var boss := MaskedSilhouette.create_unit()
	boss.slot_index = 2
	var enemy_arr: Array[CombatUnit] = [boss]
	bm.enemies = enemy_arr
	
	# 1. Проверяем инициализацию BGM для Фазы 1
	battle._setup_battle_bgm()
	if battle._current_bgm_path != battle.BGM_SILHOUETTE_P1_PATH:
		battle.queue_free()
		printerr("Для 1 фазы Силуэта в маске должен играть BGM_SILHOUETTE_P1_PATH (%s), но играет: %s" % [battle.BGM_SILHOUETTE_P1_PATH, battle._current_bgm_path])
		return false
	
	# Проверяем, что плеер инициализирован и установлен зацикленный трек
	if battle._bgm_player == null or battle._bgm_player.stream == null:
		battle.queue_free()
		printerr("BGMPlayer или stream не инициализированы!")
		return false
		
	if battle._bgm_player.stream is AudioStreamMP3 and not (battle._bgm_player.stream as AudioStreamMP3).loop:
		battle.queue_free()
		printerr("BGM трек для Силуэта в маске должен быть зациклен (loop == true)!")
		return false

	# 2. Переход на фазу 2
	boss.set_meta("phase", 2)
	battle._on_boss_phase_changed(boss, 2)
	
	if battle._current_bgm_path != battle.BGM_SILHOUETTE_P2_PATH:
		battle.queue_free()
		printerr("Для 2 фазы Силуэта в маске должен играть BGM_SILHOUETTE_P2_PATH (%s), но играет: %s" % [battle.BGM_SILHOUETTE_P2_PATH, battle._current_bgm_path])
		return false

	var is_looping: bool = false
	if battle._bgm_player.stream is AudioStreamMP3:
		is_looping = (battle._bgm_player.stream as AudioStreamMP3).loop
	elif battle._bgm_player.stream is AudioStreamWAV:
		is_looping = ((battle._bgm_player.stream as AudioStreamWAV).loop_mode == AudioStreamWAV.LOOP_FORWARD)
	if not is_looping:
		battle.queue_free()
		printerr("BGM трек фазы 2 для Силуэта в маске должен быть зациклен!")
		return false

	battle.queue_free()
	return true

func test_masked_silhouette_level_20_hp() -> bool:
	var bm := BattleManager.new()
	LevelManager.setup_level_battle("level_20", bm)
	var boss: CombatUnit = null
	for enemy in bm.enemies:
		if enemy != null and enemy.id == "masked_silhouette":
			boss = enemy
			break
	if boss == null:
		printerr("Силуэт в маске не найден на уровне 20!")
		return false
	if boss.stats.max_hp != 180000.0 or boss.stats.hp != 180000.0:
		printerr("ХП Силуэта в маске на уровне 20 (Фаза 1) должно быть 180000, получено: %f / %f" % [boss.stats.hp, boss.stats.max_hp])
		return false
	var desc: String = BattleInfoProvider.get_skills_text(boss)
	if not desc.contains("180000"):
		printerr("Описание Силуэта в маске должно содержать 180000 ХП!")
		return false
	return true

func test_marina_skill_e_group_targeting() -> bool:
	var bm := BattleManager.new()
	var marina := MarinaAbilities.create_unit(0)
	var target_type: String = bm.get_action_type(marina, "skill_e")
	if target_type != "group":
		printerr("Навык E Марины должен иметь target_type == 'group', получено: %s" % target_type)
		return false
	return true

func test_remembrance_memosprite_skill_tree() -> bool:
	var MainMenuScene = load("res://scenes/main_menu/main_menu.tscn")
	var mm = MainMenuScene.instantiate()
	var marina_nodes: Array[Dictionary] = mm._parse_character_skill_tree_nodes("marina_sky_guardian")
	var rimes_nodes: Array[Dictionary] = mm._parse_character_skill_tree_nodes("rimes_ascension")
	mm.queue_free()

	var marina_has_memo_skill := false
	var marina_has_memo_talent := false
	for n in marina_nodes:
		if n.id == "memo_skill":
			marina_has_memo_skill = true
		elif n.id == "memo_talent":
			marina_has_memo_talent = true
	if not marina_has_memo_skill or not marina_has_memo_talent:
		printerr("У Марины в древе талантов должны быть memo_skill и memo_talent!")
		return false

	var rimes_has_memo_skill := false
	var rimes_has_memo_talent := false
	for n in rimes_nodes:
		if n.id == "memo_skill":
			rimes_has_memo_skill = true
		elif n.id == "memo_talent":
			rimes_has_memo_talent = true
	if not rimes_has_memo_skill or not rimes_has_memo_talent:
		printerr("У Раймса в древе талантов должны быть memo_skill и memo_talent!")
		return false
	return true

func test_console_vectors_no_console_allies() -> bool:
	var bm := BattleManager.new()
	var vika := VikaAbilities.create_unit(0)
	var enemy := CombatUnit.new()
	enemy.id = "dummy_enemy"
	enemy.stats.hp = 10000.0
	enemy.stats.max_hp = 10000.0
	enemy.stats.def = 1000.0
	bm.allies = [vika]
	bm.enemies = [enemy]

	if bm.has_console_allies():
		printerr("В отряде только Вика, has_console_allies должен вернуть false!")
		return false

	# Пытаемся добавить 44 вектора
	bm.add_console_vectors(44)
	if bm.get_console_vectors() != 0:
		printerr("Векторы не должны начисляться без союзников Консоли, получено: %d" % bm.get_console_vectors())
		return false

	var dmg_res: Dictionary = bm.calc_dmg(vika, enemy, 1.0, 0.0, false, 0.0, 0.0, false, true, "Бинарный урон")
	if float(dmg_res.damage) <= 0.0:
		printerr("Расчет урона не должен падать с ошибкой!")
		return false
	return true

func test_suitable_characters_for_relics_and_db_tabs() -> bool:
	var symbiosis_chars: Array[String] = CharacterRegistry.get_suitable_characters_for_relic_set("symbiosis")
	if not symbiosis_chars.has("Марина") or not symbiosis_chars.has("Ленская"):
		printerr("Для сета symbiosis должны подходить Марина и Ленская, получено: %s" % str(symbiosis_chars))
		return false

	var bloom_chars: Array[String] = CharacterRegistry.get_suitable_characters_for_relic_set("bloom_defender")
	if not bloom_chars.has("Марина • Хранитель небес") or not bloom_chars.has("Раймс • Восхождение"):
		printerr("Для сета bloom_defender должны подходить Марина • Хранитель небес и Раймс • Восхождение, получено: %s" % str(bloom_chars))
		return false

	# 1. Сияющий детройт
	var detroit_chars := CharacterRegistry.get_suitable_characters_for_relic_set("detroit")
	for req_name in ["Марина", "Кирилл", "Сёдзи", "Доцева", "Все ДД от силы атаки"]:
		if not detroit_chars.has(req_name):
			printerr("В сете detroit должен быть '%s', получено: %s" % [req_name, str(detroit_chars)])
			return false
	if detroit_chars.has("Арсений • Права администратора") or detroit_chars.has("Сёдзи • Лебединое озеро") or detroit_chars.has("Ленская • Явление антиматерии"):
		printerr("Из сета detroit должны быть удалены старые герои, получено: %s" % str(detroit_chars))
		return false

	# 2. Лаборатория края и Сервер в глубинах
	var lost_edge_chars := CharacterRegistry.get_suitable_characters_for_relic_set("lost_edge")
	for req_name in ["Айзек", "Арсений", "Джефф", "Сара", "Все саппорты"]:
		if not lost_edge_chars.has(req_name):
			printerr("В сете lost_edge должен быть '%s', получено: %s" % [req_name, str(lost_edge_chars)])
			return false
	var server_depths_chars := CharacterRegistry.get_suitable_characters_for_relic_set("server_depths")
	if not server_depths_chars.has("Сара • Права администратора"):
		printerr("В сет server_depths должна быть добавлена Сара Права, получено: %s" % str(server_depths_chars))
		return false

	# 3. Другая сторона вселенной
	var other_side_chars := CharacterRegistry.get_suitable_characters_for_relic_set("other_side_universe")
	for req_name in ["Раймс", "Мусиенко", "Катарина"]:
		if not other_side_chars.has(req_name):
			printerr("В сет other_side_universe должен быть '%s', получено: %s" % [req_name, str(other_side_chars)])
			return false

	# 4. Потайные глубины Изнанки
	var inverted_chars := CharacterRegistry.get_suitable_characters_for_relic_set("inverted_depths")
	if not inverted_chars.has("Валраморс") or inverted_chars.has("Ленская • Явление антиматерии"):
		printerr("В inverted_depths должен быть Валраморс и не должно быть Ленской Явление, получено: %s" % str(inverted_chars))
		return false

	# 5. Восставший Краснодар
	var risen_chars := CharacterRegistry.get_suitable_characters_for_relic_set("risen_krasnodar")
	if risen_chars.has("Ленская • Хранитель небес"):
		printerr("Из risen_krasnodar должна быть убрана Ленская Хранитель, получено: %s" % str(risen_chars))
		return false

	# 6. Замурованный штаб
	var ruins_hq_chars := CharacterRegistry.get_suitable_characters_for_relic_set("ruins_hq")
	if not ruins_hq_chars.has("Даша"):
		printerr("В ruins_hq должна быть добавлена Даша, получено: %s" % str(ruins_hq_chars))
		return false

	var MainMenuScene = load("res://scenes/main_menu/main_menu.tscn")
	var mm = MainMenuScene.instantiate()
	add_child(mm)
	if mm.db_tab_btn_chars == null or mm.db_tab_btn_cones == null or mm.db_tab_btn_relics == null:
		remove_child(mm)
		mm.queue_free()
		printerr("Вкладки базы данных db_tab_btn_chars / cones / relics должны быть инициализированы!")
		return false
	if mm.db_cones_view == null or mm.db_relics_view == null or mm.db_chars_view == null:
		remove_child(mm)
		mm.queue_free()
		printerr("Контейнеры вкладок базы данных должны быть инициализированы!")
		return false
	if mm.btn_banner_learn_more == null:
		remove_child(mm)
		mm.queue_free()
		printerr("Кнопка btn_banner_learn_more должна быть создана в баннере!")
		return false

	# Проверка описания планарных украшений без дублирования "2 части:"
	mm._select_relic_for_database("detroit")
	var detroit_bonus_text: String = mm.db_relic_bonus_text.text
	var parts_count := detroit_bonus_text.count("2 части:")
	if parts_count != 1:
		remove_child(mm)
		mm.queue_free()
		printerr("Строка '2 части:' для планарных украшений должна встречаться ровно 1 раз, получено: %d" % parts_count)
		return false

	# Проверка модалки конуса при 0 копиях — не должно быть слова 'Свободен'
	var test_unowned_cone := "scorching_gaze"
	var prev_cones := TeamConfig.unlocked_light_cones.duplicate()
	TeamConfig.unlocked_light_cones.erase(test_unowned_cone)
	mm._show_light_cone_details_modal(test_unowned_cone)
	var cone_modal = mm.get_node_or_null("LightConeDetailsModal")
	if cone_modal:
		var carrier_lbl = cone_modal.find_child("ConeCarrierText", true, false) as RichTextLabel
		if carrier_lbl != null and carrier_lbl.text.contains("Свободен"):
			cone_modal.queue_free()
			remove_child(mm)
			mm.queue_free()
			TeamConfig.unlocked_light_cones = prev_cones
			printerr("При 0 копиях конуса надписи 'Свободен' быть не должно!")
			return false
		cone_modal.queue_free()
	TeamConfig.unlocked_light_cones = prev_cones

	remove_child(mm)
	mm.queue_free()
	return true


