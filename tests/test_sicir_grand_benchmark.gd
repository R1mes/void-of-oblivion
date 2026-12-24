extends Node

const BattleManager = preload("res://scripts/combat/battle_manager.gd")
const TestBoss = preload("res://scripts/enemies/test_boss.gd")
const SicirAbilities = preload("res://scripts/characters/sicir.gd")

const BENCHMARK_TURNS: int = 20 # 5 полных ротаций отряда
const BENCHMARK_SEED: int = 133742

var results: Array[Dictionary] = []

func _ready() -> void:
	Engine.time_scale = 100.0
	print("====================================================================")
	print("      ГРАНД-БЕНЧМАРК: ПОИСК НАИЛУЧШЕГО ОТРЯДА ДЛЯ СИЦИР (14 ОТРЯДОВ)")
	print("  Условия: 20 ходов союзников (5 ротаций), TestBoss (10M HP, 1200 DEF)")
	print("  Фиксация: Крит 100% (Test Mode), Сид RNG 133742")
	print("====================================================================
")

	await run_benchmarks()
	print_summary_report()
	get_tree().quit(0)

func run_benchmarks() -> void:
	# --- ГРУППА 1: СИЦИР КАК ГЛАВНЫЙ ДД (Слот 0) ---
	results.append(await run_single_squad("[01. Сицир-ДД Трио Небытия] Сицир + Валраморс + Сёдзи (Танец) + Доцева БС", [
		{"id": "sicir", "eidolon": 0},
		{"id": "valramors", "eidolon": 0},
		{"id": "shoji_swan", "eidolon": 0},
		{"id": "dotseva_crimson_tears", "eidolon": 0}
	]))

	results.append(await run_single_squad("[02. Сицир-ДД + Катарина] Сицир + Катарина + Валраморс + Доцева БС", [
		{"id": "sicir", "eidolon": 0},
		{"id": "katarina", "eidolon": 0},
		{"id": "valramors", "eidolon": 0},
		{"id": "dotseva_crimson_tears", "eidolon": 0}
	]))

	results.append(await run_single_squad("[03. Сицир-ДД След-1 Буст] Сицир + Валраморс + Сара Админ + Доцева БС", [
		{"id": "sicir", "eidolon": 0},
		{"id": "valramors", "eidolon": 0},
		{"id": "sara_admin", "eidolon": 0},
		{"id": "dotseva_crimson_tears", "eidolon": 0}
	]))

	results.append(await run_single_squad("[04. Сицир-ДД Гармония] Сицир + Валраморс + Милена + Доцева БС", [
		{"id": "sicir", "eidolon": 0},
		{"id": "valramors", "eidolon": 0},
		{"id": "milena", "eidolon": 0},
		{"id": "dotseva_crimson_tears", "eidolon": 0}
	]))

	results.append(await run_single_squad("[05. Сицир-ДД Консоль-гибрид] Сицир + Сара Админ + Даша Админ + Валраморс", [
		{"id": "sicir", "eidolon": 0},
		{"id": "sara_admin", "eidolon": 0},
		{"id": "dasha_admin", "eidolon": 0},
		{"id": "valramors", "eidolon": 0}
	]))

	# --- ГРУППА 2: СИЦИР КАК САП-ДД В КОНСОЛИ (Сёдзи Вирус ДД) ---
	results.append(await run_single_squad("[06. Консоль: Сёдзи-Вирус + Сицир + Арсений Админ + Даша Админ]", [
		{"id": "shoji_swan", "eidolon": 0},
		{"id": "sicir", "eidolon": 0},
		{"id": "arseniy_admin", "eidolon": 0},
		{"id": "dasha_admin", "eidolon": 0}
	]))

	results.append(await run_single_squad("[07. Консоль: Сёдзи-Вирус + Сицир + Сара Админ + Даша Админ]", [
		{"id": "shoji_swan", "eidolon": 0},
		{"id": "sicir", "eidolon": 0},
		{"id": "sara_admin", "eidolon": 0},
		{"id": "dasha_admin", "eidolon": 0}
	]))

	results.append(await run_single_squad("[08. Консоль Агро: Сёдзи-Вирус + Сицир + Арсений Админ + Сара Админ]", [
		{"id": "shoji_swan", "eidolon": 0},
		{"id": "sicir", "eidolon": 0},
		{"id": "arseniy_admin", "eidolon": 0},
		{"id": "sara_admin", "eidolon": 0}
	]))

	# Контрольные для Консоли (Сицир VS Валраморс / Айзек Админ):
	results.append(await run_single_squad("[09. КОНТРОЛЬ: Сёдзи-Вирус + Валраморс + Арсений Админ + Даша Админ]", [
		{"id": "shoji_swan", "eidolon": 0},
		{"id": "valramors", "eidolon": 0},
		{"id": "arseniy_admin", "eidolon": 0},
		{"id": "dasha_admin", "eidolon": 0}
	]))

	results.append(await run_single_squad("[10. КОНТРОЛЬ: Чистая Консоль: Сёдзи-Вирус + Айзек Админ + Сара Админ + Даша Админ]", [
		{"id": "shoji_swan", "eidolon": 0},
		{"id": "isaac_admin", "eidolon": 0},
		{"id": "sara_admin", "eidolon": 0},
		{"id": "dasha_admin", "eidolon": 0}
	]))

	# --- ГРУППА 3: СИЦИР КАК САП-ДД В DoT / НЕБЫТИИ ---
	results.append(await run_single_squad("[11. Катарина-ДД + Сицир + Валраморс + Доцева БС]", [
		{"id": "katarina", "eidolon": 0},
		{"id": "sicir", "eidolon": 0},
		{"id": "valramors", "eidolon": 0},
		{"id": "dotseva_crimson_tears", "eidolon": 0}
	]))

	results.append(await run_single_squad("[12. Катарина-ДД + Сицир + Сёдзи (Танец) + Доцева БС]", [
		{"id": "katarina", "eidolon": 0},
		{"id": "sicir", "eidolon": 0},
		{"id": "shoji_swan", "eidolon": 0},
		{"id": "dotseva_crimson_tears", "eidolon": 0}
	]))

	results.append(await run_single_squad("[13. Катарина-ДД + Сицир + Сара Админ + Доцева БС]", [
		{"id": "katarina", "eidolon": 0},
		{"id": "sicir", "eidolon": 0},
		{"id": "sara_admin", "eidolon": 0},
		{"id": "dotseva_crimson_tears", "eidolon": 0}
	]))

	results.append(await run_single_squad("[14. DoT-Консоль: Сёдзи (Танец) + Сицир + Валраморс + Даша Админ]", [
		{"id": "shoji_swan", "eidolon": 0},
		{"id": "sicir", "eidolon": 0},
		{"id": "valramors", "eidolon": 0},
		{"id": "dasha_admin", "eidolon": 0}
	]))

func run_single_squad(squad_name: String, team: Array) -> Dictionary:
	print("▶ Запуск теста: %s..." % squad_name)
	TeamConfig.reset()
	TeamConfig.is_test_mode_battle = true
	TeamConfig.battle_mode = "test_env"
	TeamConfig.test_submode = "boss"
	TeamConfig.test_boss_hp = 10000000.0
	TeamConfig.enemy_members = [{"id": "test_boss", "hp": 10000000.0, "def": 1200.0}]

	var bm := BattleManager.new()
	add_child(bm)

	var tracker := {
		"name": squad_name,
		"team": team,
		"total_turns": 0,
		"sp_gained": 0,
		"sp_spent": 0,
		"ults_cast": 0,
		"sicir_debt_peak": 0,
		"sicir_talent_fua": 0,
		"sicir_kneecap_fua": 0,
		"sicir_enh_basics": 0,
		"sicir_zone_casts": 0,
		"sicir_debt_gained_total": 0,
	}

	var is_acting := false
	var finished := false

	# Автоматический выбор цели ультимейта
	var on_ult_target := func(target_unit: CombatUnit) -> void:
		var boss: CombatUnit = bm.enemies[0] if not bm.enemies.is_empty() else null
		target_unit.set_meta("ult_target", boss)
		bm.remove_meta("is_selecting_ult_target")

	bm.ult_targeting_requested.connect(on_ult_target)

	# Лог-парсер
	var on_log := func(msg: String) -> void:
		if "Долг Сицир достиг 30!" in msg:
			tracker["sicir_talent_fua"] += 1
		elif "Стрельба по коленям" in msg and "Бонус-атаку" in msg:
			tracker["sicir_kneecap_fua"] += 1
		elif "Сицир получает +" in msg and "Долг" in msg:
			tracker["sicir_debt_gained_total"] += 1

	bm.log_added.connect(on_log)

	var on_turn := func(unit: CombatUnit) -> void:
		if finished or is_acting:
			return
		if not unit.is_ally:
			return

		if tracker["total_turns"] >= BENCHMARK_TURNS:
			finished = true
			return

		is_acting = true
		tracker["total_turns"] += 1
		var boss: CombatUnit = bm.enemies[0] if not bm.enemies.is_empty() else null
		if boss == null or not boss.is_alive():
			finished = true
			is_acting = false
			return

		# 1. Проверяем готовые ультимейты всех союзников перед действием
		var queued_any := false
		for ally in bm.allies:
			if ally.is_alive() and ally.energy >= ally.max_energy:
				tracker["ults_cast"] += 1
				ally.set_meta("ult_target", boss)
				bm.queue_ultimate(ally)
				queued_any = true

		if queued_any and bm._is_processing_ult_queue:
			await bm.ult_queue_finished

		# 2. Ждем готовности к ходу
		var wait_count := 0
		while not bm.can_player_act() and wait_count < 20:
			await get_tree().process_frame
			wait_count += 1

		# 3. Выполняем ротацию активного героя
		_execute_smart_action(unit, boss, bm, tracker)

		# 4. Фоллбэк
		if bm.can_player_act() and unit.is_alive():
			tracker["sp_gained"] += 1
			bm.player_basic_attack(boss)

		is_acting = false

		if tracker["total_turns"] >= BENCHMARK_TURNS:
			finished = true

	bm.turn_started.connect(on_turn)

	seed(BENCHMARK_SEED)
	bm.start_battle(team, team[0].id)

	# Ждем завершения 20 ходов
	var safety := 0
	while not finished and tracker["total_turns"] < BENCHMARK_TURNS and safety < 2500:
		await get_tree().create_timer(0.01).timeout
		safety += 1

	finished = true

	# Сбор статистики
	var total_dmg: float = 0.0
	for cid in bm.damage_tracker:
		total_dmg += float(bm.damage_tracker[cid])

	tracker["total_damage"] = total_dmg
	tracker["damage_breakdown"] = bm.damage_tracker.duplicate()
	tracker["final_av"] = bm.accumulated_av
	tracker["final_sp"] = bm.skill_points

	var sicir_unit: CombatUnit = bm.get_sicir_unit()
	if sicir_unit != null:
		tracker["sicir_final_debt"] = int(sicir_unit.get_meta("sicir_debt_stacks", 0))
		tracker["sicir_damage"] = float(bm.damage_tracker.get("sicir", 0.0))

	bm.turn_started.disconnect(on_turn)
	bm.ult_targeting_requested.disconnect(on_ult_target)
	bm.log_added.disconnect(on_log)
	bm.queue_free()
	await get_tree().process_frame
	print("  ✓ Завершено (%d ходов, %.1f AV) | Урон: %d (Сицир: %d)
" % [
		tracker["total_turns"], tracker["final_av"], int(total_dmg), int(tracker.get("sicir_damage", 0.0))
	])
	return tracker

func _execute_smart_action(unit: CombatUnit, boss: CombatUnit, bm: BattleManager, tracker: Dictionary) -> void:
	match unit.id:
		"sicir":
			var in_zone: bool = SicirAbilities.is_zone_active(unit)
			var e_cost: int = SicirAbilities.get_skill_e_cost(unit, bm)
			var collector: int = int(unit.get_meta("sicir_collector_stacks", 0))
			var debt: int = int(unit.get_meta("sicir_debt_stacks", 0))
			tracker["sicir_debt_peak"] = maxi(int(tracker["sicir_debt_peak"]), debt)

			if not in_zone and bm.skill_points >= e_cost:
				tracker["sp_spent"] += e_cost
				tracker["sicir_zone_casts"] += 1
				bm.player_skill_e(boss)
			elif collector > 0:
				tracker["sp_gained"] += 1
				tracker["sicir_enh_basics"] += 1
				bm.player_enhanced_basic(boss)
			elif debt >= 5:
				bm.player_skill(boss)
				tracker["sp_gained"] += 1
				tracker["sicir_enh_basics"] += 1
				bm.player_enhanced_basic(boss)
			else:
				tracker["sp_gained"] += 1
				bm.player_basic_attack(boss)

		"shoji_swan":
			var is_slot_0 := (bm.allies.size() > 0 and bm.allies[0] == unit)
			if is_slot_0:
				# Стойка «Вирус» (Главный ДД Консоли)
				if bm.skill_points >= 1:
					tracker["sp_spent"] += 1
					bm.player_skill(boss)
				else:
					tracker["sp_gained"] += 1
					bm.player_basic_attack(boss)
			else:
				# Стойка «Танец» (Саппорт)
				if bool(unit.get_meta("shoji_swan_enhanced_basic", false)):
					tracker["sp_gained"] += 1
					bm.player_enhanced_basic(boss)
				elif int(unit.get_meta("shoji_swan_q_cooldown_turns", 0)) <= 0 and bm.skill_points >= 1:
					tracker["sp_spent"] += 1
					bm.player_skill(boss)
				else:
					tracker["sp_gained"] += 1
					bm.player_basic_attack(boss)

		"valramors":
			var has_def_red: bool = boss.has_meta("def_reductions") and boss.get_meta("def_reductions").has("valramors_skill")
			if not has_def_red and bm.skill_points >= 1:
				tracker["sp_spent"] += 1
				bm.player_skill(boss)
			else:
				tracker["sp_gained"] += 1
				bm.player_basic_attack(boss)

		"katarina":
			var has_vuln: bool = boss.has_meta("katarina_vuln_turns") and int(boss.get_meta("katarina_vuln_turns", 0)) > 0
			if not has_vuln and bm.skill_points >= 1:
				tracker["sp_spent"] += 1
				bm.player_skill(boss)
			elif bm.skill_points >= 2:
				tracker["sp_spent"] += 1
				bm.player_skill(boss)
			else:
				tracker["sp_gained"] += 1
				bm.player_basic_attack(boss)

		"dotseva_crimson_tears":
			var in_zone: bool = bool(unit.get_meta("doceva_tears_zone_active", false))
			if not in_zone and bm.skill_points >= 2:
				tracker["sp_spent"] += 2
				bm.player_skill_e(boss)
			elif in_zone and bm.skill_points >= 1:
				tracker["sp_spent"] += 1
				bm.player_skill(boss)
			else:
				tracker["sp_gained"] += 1
				bm.player_basic_attack(boss)

		"arseniy_admin":
			var has_def_red: bool = boss.has_meta("def_reductions") and boss.get_meta("def_reductions").has("arseniy_admin_q")
			if not has_def_red and bm.skill_points >= 1:
				tracker["sp_spent"] += 1
				bm.player_skill(boss)
			elif bm.skill_points >= 2 and not boss.has_meta("arseniy_binary_vuln_turns"):
				tracker["sp_spent"] += 1
				bm.player_skill_e(boss)
			else:
				tracker["sp_gained"] += 1
				bm.player_basic_attack(boss)

		"dasha_admin":
			var footprint: int = int(unit.get_meta("dasha_digital_footprint", 0))
			if footprint >= 30 and bm.skill_points < 3:
				tracker["sp_gained"] += 1
				bm.player_skill(boss)
			elif bm.skill_points >= 2 and not unit.has_meta("shield_active"):
				tracker["sp_spent"] += 2
				bm.player_skill_e(boss)
			else:
				tracker["sp_gained"] += 1
				bm.player_basic_attack(boss)

		"sara_admin":
			var in_env: bool = int(unit.get_meta("sara_dev_env_turns", 0)) > 0
			if not in_env and bm.skill_points >= 1:
				tracker["sp_spent"] += 1
				bm.player_skill(boss)
			elif bm.skill_points >= 1 and not unit.has_meta("sara_e1_spd_active"):
				tracker["sp_spent"] += 1
				bm.player_skill_e(boss)
			else:
				tracker["sp_gained"] += 1
				bm.player_basic_attack(boss)

		"isaac_admin":
			if bm.skill_points >= 1:
				tracker["sp_spent"] += 1
				bm.player_skill(boss)
			else:
				tracker["sp_gained"] += 1
				bm.player_basic_attack(boss)

		"milena":
			var ot: int = int(unit.get_meta("milena_overtone_turns", 0))
			if ot <= 0 and bm.skill_points >= 1:
				tracker["sp_spent"] += 1
				bm.player_skill_e(boss)
			else:
				tracker["sp_gained"] += 1
				bm.player_basic_attack(boss)

		_:
			tracker["sp_gained"] += 1
			bm.player_basic_attack(boss)

func print_summary_report() -> void:
	print("
====================================================================")
	print("                СВОДНЫЙ РЕЙТИНГ ВСЕХ 14 ОТРЯДОВ")
	print("====================================================================")

	# Сортируем отряды по общему урону
	var sorted_results := results.duplicate()
	sorted_results.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		return float(a["total_damage"]) > float(b["total_damage"])
	)

	var rank := 1
	for r in sorted_results:
		var sicir_dmg: float = float(r.get("sicir_damage", 0.0))
		var sicir_pct: float = (sicir_dmg / r["total_damage"]) * 100.0 if r["total_damage"] > 0 else 0.0
		print("
%2d. %s" % [rank, r["name"]])
		print("    УРОН: %9d  |  AV: %5.1f  |  Ультов: %d  |  SP: %d" % [
			int(r["total_damage"]), r["final_av"], r["ults_cast"], r["final_sp"]
		])
		if "sicir" in r["damage_breakdown"]:
			print("    Сицир: %8d урона (%4.1f%% отряда) | Усил. Базовых: %d | Долг пик: %d/30 (всего набрано: %d) | FUA Таланта: %d | FUA Коленей: %d" % [
				int(sicir_dmg), sicir_pct, r.get("sicir_enh_basics", 0), r.get("sicir_debt_peak", 0),
				r.get("sicir_debt_gained_total", 0), r.get("sicir_talent_fua", 0), r.get("sicir_kneecap_fua", 0)
			])
		print("    Вклад команды: %s" % _format_breakdown(r["damage_breakdown"]))
		rank += 1

	print("
====================================================================")
	print("                 ДЕТАЛЬНЫЙ СРАВНИТЕЛЬНЫЙ АНАЛИЗ")
	print("====================================================================
")

func _format_breakdown(b: Dictionary) -> String:
	var parts: Array[String] = []
	for k in b:
		parts.append("%s: %d" % [k, int(b[k])])
	return ", ".join(parts)
