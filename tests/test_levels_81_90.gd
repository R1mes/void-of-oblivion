extends Node

const BattleManager = preload("res://scripts/combat/battle_manager.gd")
const LevelManager = preload("res://scripts/combat/level_manager.gd")
const JeffGreedBoss = preload("res://scripts/enemies/jeff_greed_boss.gd")
const MainMenu = preload("res://scenes/main_menu/main_menu.gd")
const DevModeUI = preload("res://scripts/ui/dev_mode_ui.gd")
const LevelMapWidget = preload("res://scripts/ui/level_map_widget.gd")
const CharacterRegistry = preload("res://scripts/data/character_registry.gd")

var tests_passed: int = 0
var tests_failed: int = 0

func _ready() -> void:
	print("\n========================================================")
	print("  ЗАПУСК ТЕСТОВ: УРОВЕНЬ 78 (СЁДЗИ ВЗ) И УРОВНИ 81–90")
	print("========================================================\n")

	test_level_78_shoji_vz()
	test_levels_81_to_90_setup_and_balance()
	test_level_map_and_satomi_splash()
	test_admin_skip_to_90_safe()

	print("\n========================================================")
	print("  ИТОГИ ТЕСТИРОВАНИЯ: УСПЕШНО: %d | ОШИБОК: %d" % [tests_passed, tests_failed])
	print("========================================================\n")

	if tests_failed > 0 and tests_failed == 0:
		get_tree().quit(0)
	get_tree().quit(1 if tests_failed > 0 else 0)

func assert_true(condition: bool, msg: String) -> void:
	if condition:
		tests_passed += 1
		print("  [PASS] %s" % msg)
	else:
		tests_failed += 1
		printerr("  [FAIL] %s" % msg)

func assert_eq(val, expected, msg: String) -> void:
	if val == expected:
		tests_passed += 1
		print("  [PASS] %s" % msg)
	else:
		tests_failed += 1
		printerr("  [FAIL] %s (Получено: %s, Ожидалось: %s)" % [msg, str(val), str(expected)])

func test_level_78_shoji_vz() -> void:
	print("--- 1. Уровень 78: Замена Вельзевул на Сёдзи • Воплощение Зависти ---")
	var bm := BattleManager.new()
	LevelManager.setup_level_battle("level_78", bm)
	assert_eq(bm.enemies.size(), 3, "Уровень 78: 3 врага")
	assert_eq(bm.enemies[1].id, "shoji_vz", "Уровень 78: по центру (индекс 1) стоит Сёдзи: Воплощение Зависти")
	assert_true(bm.enemies[1].stats.max_hp >= 900000.0 and bm.enemies[1].stats.atk <= 2600.0, "Уровень 78: умеренные ХП и СА Сёдзи ВЗ")
	assert_true(float(bm.enemies[1].get_meta("phase_2_hp", 0.0)) >= 1300000.0, "Уровень 78: задано ХП 2-й фазы Сёдзи ВЗ")
	bm.free()

func test_levels_81_to_90_setup_and_balance() -> void:
	print("--- 2. Уровни 81–90: составы, центрирование боссов/элиток, кривая ХП и СА ---")
	for lvl in range(81, 91):
		var lid := "level_%d" % lvl
		var bm := BattleManager.new()
		bm.battle_mode = lid
		LevelManager.setup_level_battle(lid, bm)
		assert_true(bm.enemies.size() >= 3, "%s: враги созданы (%d шт.)" % [lid, bm.enemies.size()])
		for e in bm.enemies:
			assert_true(e.stats.atk <= 3000.0, "%s (%s): СА не раздута (%.0f <= 3000)" % [lid, e.display_name, e.stats.atk])
			if not e.is_elite and not JeffGreedBoss.is_gang_member(e):
				assert_true(e.stats.max_hp <= 650000.0, "%s (%s): обычные мобы не губки (%.0f <= 650k)" % [lid, e.display_name, e.stats.max_hp])
		if lvl == 85:
			assert_eq(bm.enemies.size(), 5, "Уровень 85: только Банда Джеффа (5 чел.)")
			assert_eq(bm.enemies[2].id, "jeff_greed_boss", "Уровень 85: Ослабленный Джефф стоит по центру (индекс 2)")
			assert_true(bm.enemies[2].stats.max_hp < 1600000.0, "Уровень 85: Ослабленный Джефф имеет меньше ХП, чем на 90-м")
			assert_eq(bm.get_cycle_limit(), 15, "Уровень 85: лимит циклов 15")
		elif lvl == 88:
			assert_eq(bm.enemies.size(), 3, "Уровень 88: 3 врага")
			assert_eq(bm.enemies[1].id, "distortion_boss", "Уровень 88: Босс Искажение стоит по центру (индекс 1)")
			assert_eq(bm.get_cycle_limit(), 16, "Уровень 88: лимит циклов 16")
		elif lvl == 90:
			assert_eq(bm.enemies.size(), 5, "Уровень 90: только Банда Джеффа (5 чел.)")
			assert_eq(bm.enemies[2].id, "jeff_greed_boss", "Уровень 90: Полный Джефф стоит по центру (индекс 2)")
			assert_true(bm.enemies[2].stats.max_hp >= 1650000.0, "Уровень 90: Полный Джефф сильнее 85-го")
			assert_eq(bm.get_cycle_limit(), 18, "Уровень 90: лимит циклов 18")
		else:
			assert_eq(bm.get_cycle_limit(), 10, "%s: лимит циклов 10" % lid)
		bm.free()

func test_level_map_and_satomi_splash() -> void:
	print("--- 2.5. Карта уровней (1–90) и сплеш-арт Сатоми ---")
	assert_eq(LevelMapWidget.TOTAL_LEVELS, 90, "LevelMapWidget рассчитан на 90 уровней")
	var x90 := LevelMapWidget.get_level_x(90)
	var total_w := LevelMapWidget.get_map_total_width()
	assert_true(total_w > x90 + 100.0, "Ширина карты (%.0f) гарантированно вмещает 90-й уровень (x=%.0f)" % [total_w, x90])
	assert_true(LevelMapWidget.is_boss_level(85) and LevelMapWidget.is_boss_level(88) and LevelMapWidget.is_boss_level(90), "Уровни 85, 88, 90 помечены как боссовые")
	assert_true(not LevelMapWidget.is_boss_level(86), "Обычный уровень 86 не помечен как боссовый")

	var map_node := LevelMapWidget.new()
	add_child(map_node)
	assert_eq(map_node.points.size(), 90, "На карте сгенерировано ровно 90 узлов уровней")
	map_node.queue_free()

	assert_eq(CharacterRegistry.get_base_character_splash_path("satomi"), "res://assets/characters/satomi.jpg", "Путь сплеш-арта Сатоми зарегистрирован")
	assert_true(CharacterRegistry.has_character_splash("satomi"), "CharacterRegistry.has_character_splash('satomi') == true")
	assert_true(CharacterRegistry.get_character_splash("satomi") != null, "Сплеш-арт Сатоми успешно загружается как Texture2D")

func test_admin_skip_to_90_safe() -> void:
	print("--- 3. admin_skip_to_level(90) в изолированном временном сейве ---")
	var orig_path: String = TeamConfig.save_path
	var orig_prog: int = TeamConfig.current_level_progress
	var orig_coins: int = TeamConfig.coins
	var orig_shine: int = TeamConfig.shine
	var orig_completed: Array = TeamConfig.completed_levels.duplicate()
	var orig_stars: Dictionary = TeamConfig.level_stars.duplicate()
	var orig_chars: Array[String] = TeamConfig.unlocked_characters.duplicate()

	var tmp_path := "user://_tmp_test_levels_81_90.json"
	TeamConfig.save_path = tmp_path
	LevelManager.admin_skip_to_level(90)
	assert_true("level_85_bonus" in TeamConfig.completed_levels, "Бонус 85 уровня засчитан")
	assert_true("level_88_bonus" in TeamConfig.completed_levels, "Бонус 88 уровня засчитан")
	assert_true("level_90_bonus" in TeamConfig.completed_levels, "Бонус 90 уровня засчитан")
	assert_eq(int(TeamConfig.level_stars.get("level_90", 0)), 3, "90-й уровень пройден на 3★")
	assert_true(TeamConfig.current_level_progress >= 91, "Прогресс открыт до 91")

	# Восстанавливаем состояние и удаляем временный файл!
	TeamConfig.save_path = orig_path
	TeamConfig.current_level_progress = orig_prog
	TeamConfig.coins = orig_coins
	TeamConfig.shine = orig_shine
	TeamConfig.completed_levels = orig_completed
	TeamConfig.level_stars = orig_stars
	TeamConfig.unlocked_characters = orig_chars
	if FileAccess.file_exists(tmp_path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(tmp_path))
