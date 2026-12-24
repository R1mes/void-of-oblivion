extends Node

const BattleManager = preload("res://scripts/combat/battle_manager.gd")
const LevelManager = preload("res://scripts/combat/level_manager.gd")

var passed: int = 0
var failed: int = 0

func _assert(cond: bool, msg: String) -> void:
	if cond:
		passed += 1
		print("  [PASS] " + msg)
	else:
		failed += 1
		print("  [FAIL] " + msg)

func _ready() -> void:
	print("========================================================")
	print("  ТЕСТЫ УРОВНЕЙ 61–70 (ВОЛНЫ, БОССЫ ПО ЦЕНТРУ, НАГРАДЫ)")
	print("========================================================")

	for lvl in range(61, 71):
		var bm := BattleManager.new()
		add_child(bm)
		var lvl_id := "level_%d" % lvl
		bm.battle_mode = lvl_id
		LevelManager.setup_level_battle(lvl_id, bm)
		_assert(bm.enemies.size() >= 3, "%s: создано %d врагов" % [lvl_id, bm.enemies.size()])
		if lvl == 65:
			_assert(bm.enemies[1].id == "kyle_rebel_leader", "Уровень 65: Кайл строго по центру (слот 1)")
		elif lvl == 68:
			_assert(bm.enemies[1].id == "distortion_boss", "Уровень 68: ослабленное Искажение строго по центру (слот 1)")
		elif lvl == 70:
			_assert(bm.enemies[1].id == "distortion_boss", "Уровень 70: финальное Искажение строго по центру (слот 1)")
			_assert(bm.enemies[1].stats.max_hp >= 1100000.0 and float(bm.enemies[1].get_meta("phase_2_hp", 0.0)) >= 1500000.0, "Уровень 70: усиленные ХП Искажения (1.12M / 1.55M)")
		bm.queue_free()

	# Проверка админ-скипа до 70 уровня (в изолированный временный файл, чтобы не трогать сейв игрока!)
	var orig_save_path: String = TeamConfig.save_path
	TeamConfig.save_path = "user://_tmp_test_levels_61_70.json"
	TeamConfig.reset_all_progress()
	var summary := LevelManager.admin_skip_to_level(70)
	_assert(int(summary.get("target_level", 0)) == 70, "Админ-скип поддерживает 70 уровень")
	_assert(TeamConfig.current_level_progress >= 71, "Прогресс открыт до 71 после 70 уровня")
	_assert(int(TeamConfig.level_stars.get("level_70", 0)) == 3, "Уровень 70 получает 3★")
	_assert("level_70_bonus" in TeamConfig.completed_levels, "Бонус 70 уровня выдан")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(TeamConfig.save_path))
	TeamConfig.save_path = orig_save_path

	print("--------------------------------------------------------")
	print("  РЕЗУЛЬТАТ: Пройдено: %d / %d  (Ошибок: %d)" % [passed, passed + failed, failed])
	print("========================================================")
	get_tree().quit(0 if failed == 0 else 1)
