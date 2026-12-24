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
		printerr("  [FAIL] " + msg)

func _ready() -> void:
	TeamConfig.is_test_mode_battle = true
	print("========================================================")
	print("  ТЕСТЫ УРОВНЕЙ 71–80 (ВОЛНЫ, БОССЫ ПО ЦЕНТРУ, АНОМАЛИИ)")
	print("========================================================")

	var l78_hp1: float = 0.0
	var l80_hp1: float = 0.0

	for lvl in range(71, 81):
		var bm := BattleManager.new()
		add_child(bm)
		var lvl_id := "level_%d" % lvl
		bm.battle_mode = lvl_id
		LevelManager.setup_level_battle(lvl_id, bm)
		_assert(bm.enemies.size() >= 3, "%s: создано %d врагов" % [lvl_id, bm.enemies.size()])

		# Проверка баланса обычных врагов против элиток/боссов
		var max_normal_hp: float = 0.0
		var min_elite_hp: float = INF
		for e in bm.enemies:
			if e.is_elite or bool(e.get_meta("is_boss", false)):
				min_elite_hp = minf(min_elite_hp, e.stats.max_hp)
			else:
				max_normal_hp = maxf(max_normal_hp, e.stats.max_hp)
		if max_normal_hp > 0.0 and min_elite_hp < INF:
			_assert(max_normal_hp < min_elite_hp, "%s: обычные враги (%.0f) ощутимо слабее элиток/босса (%.0f)" % [lvl_id, max_normal_hp, min_elite_hp])

		if lvl == 74:
			_assert(bm.enemies[1].id == "server_virus" and bm.enemies[2].id == "ortofetamin_horror", "Уровень 74: противники под Консоль (Серверный вирус и Ортофетаминовый ужас)")
		elif lvl == 75:
			_assert(bm.enemies[1].id == "velzebul_boss", "Уровень 75: Вельзевул • Воплощение Чревоугодия строго по центру (слот 1)")
		elif lvl == 78:
			var b78: CombatUnit = bm.enemies[1]
			l78_hp1 = b78.stats.max_hp
			_assert(b78.id == "beelzebub_devourer", "Уровень 78: ослабленная Вельзевул строго по центру (слот 1)")
			_assert(absf(float(b78.get_meta("phase_2_hp", 0.0)) - l78_hp1) < 1.0 and absf(float(b78.get_meta("phase_3_hp", 0.0)) - l78_hp1 * 2.0) < 1.0, "Уровень 78: ХП Вельзевул 1:1:2")
		elif lvl == 80:
			var b80: CombatUnit = bm.enemies[1]
			l80_hp1 = b80.stats.max_hp
			_assert(b80.id == "beelzebub_devourer", "Уровень 80: финальная Вельзевул строго по центру (слот 1)")
			_assert(absf(float(b80.get_meta("phase_2_hp", 0.0)) - l80_hp1) < 1.0 and absf(float(b80.get_meta("phase_3_hp", 0.0)) - l80_hp1 * 2.0) < 1.0, "Уровень 80: ХП Вельзевул 1:1:2")
		bm.queue_free()

	_assert(l80_hp1 > l78_hp1, "Уровень 80 сильнее ослабленного Уровня 78 (%.0f > %.0f)" % [l80_hp1, l78_hp1])

	# Проверка аномалии 72 уровня (другой архетип: Пробитие +75% BE, пробитие даёт +1 ОН)
	var bm72 := BattleManager.new()
	add_child(bm72)
	TeamConfig.battle_mode = "level_72"
	bm72.start_battle([{"id": "marina", "eidolon": 0, "light_cone": "", "relics": {}}], "")
	_assert(bm72.allies[0].stats.break_effect >= 0.74, "Уровень 72: +75% эффекта пробития выдано отряду")
	bm72.skill_points = 1
	bm72.break_enemy_toughness(bm72.enemies[1], bm72.allies[0])
	_assert(bm72.skill_points >= 2, "Уровень 72: пробитие врага даёт +1 ОН")
	bm72.queue_free()

	# Проверка аномалии 74 уровня (Консоль: +25 Векторов Консоли на старте)
	var bm74 := BattleManager.new()
	add_child(bm74)
	TeamConfig.battle_mode = "level_74"
	bm74.start_battle([{"id": "arseniy_admin", "eidolon": 0, "light_cone": "", "relics": {}}, {"id": "dasha_admin", "eidolon": 0, "light_cone": "", "relics": {}}], "")
	_assert(bm74.get_console_vectors() >= 25, "Уровень 74: Консоль получает +25 Векторов на старте")
	bm74.queue_free()

	# Проверка компиляции main_menu.gd и dev_mode_ui.gd
	_assert(load("res://scenes/main_menu/main_menu.gd") != null, "scenes/main_menu/main_menu.gd компилируется без ошибок")
	_assert(load("res://scripts/ui/dev_mode_ui.gd") != null, "scripts/ui/dev_mode_ui.gd компилируется без ошибок")

	# Проверка админ-скипа до 80 уровня (СТРОГО в изолированный временный файл!)
	var orig_save_path: String = TeamConfig.save_path
	TeamConfig.save_path = "user://_tmp_test_levels_71_80.json"
	TeamConfig.reset_all_progress()
	var summary := LevelManager.admin_skip_to_level(80)
	_assert(int(summary.get("target_level", 0)) == 80, "Админ-скип поддерживает 80 уровень")
	_assert(TeamConfig.current_level_progress >= 81, "Прогресс открыт до 81 после 80 уровня")
	_assert(int(TeamConfig.level_stars.get("level_80", 0)) == 3, "Уровень 80 получает 3★")
	_assert("level_75_bonus" in TeamConfig.completed_levels, "Бонус 75 уровня выдан")
	_assert("level_78_bonus" in TeamConfig.completed_levels, "Бонус 78 уровня выдан")
	_assert("level_80_bonus" in TeamConfig.completed_levels, "Бонус 80 уровня выдан")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(TeamConfig.save_path))
	TeamConfig.save_path = orig_save_path

	print("--------------------------------------------------------")
	print("  РЕЗУЛЬТАТ: Пройдено: %d / %d  (Ошибок: %d)" % [passed, passed + failed, failed])
	print("========================================================")
	get_tree().quit(0 if failed == 0 else 1)
