extends Node

const BattleManager = preload("res://scripts/combat/battle_manager.gd")
const TestBoss = preload("res://scripts/enemies/test_boss.gd")
const SicirAbilities = preload("res://scripts/characters/sicir.gd")

const BENCHMARK_TURNS: int = 20 # 5 полных ротаций отряда (20 ходов союзников)
const BENCHMARK_SEED: int = 133742

var results: Array[Dictionary] = []

func _ready() -> void:
	Engine.time_scale = 100.0
	print("====================================================================")
	print("  БЕНЧМАРК ОТРЯДОВ: АНАЛИЗ ЭФФЕКТИВНОСТИ СИЦИР В РАЗНЫХ АРХЕТИПАХ")
	print("  Условия: 20 ходов союзников (5 полных ротаций), TestBoss (10M HP, 1200 DEF)")
	print("  Фиксация: Крит 100% (Test Mode), Сид RNG 133742")
	print("====================================================================
")

	await run_benchmarks()
	print_summary_report()
	get_tree().quit(0)

func run_benchmarks() -> void:
	# Пара 1: Небытие / ДоТ / Бинарный дебафф
	results.append(await run_single_squad("Пара 1A [Катарина + Сицир + Валраморс + Доцева]", [
		{"id": "katarina", "eidolon": 0},
		{"id": "sicir", "eidolon": 0},
		{"id": "valramors", "eidolon": 0},
		{"id": "dotseva_crimson_tears", "eidolon": 0}
	]))

	results.append(await run_single_squad("Пара 1B [Катарина + Сёдзи + Валраморс + Доцева]", [
		{"id": "katarina", "eidolon": 0},
		{"id": "shoji_swan", "eidolon": 0},
		{"id": "valramors", "eidolon": 0},
		{"id": "dotseva_crimson_tears", "eidolon": 0}
	]))

	# Пара 2: Бонус-атаки / Синергия Ленской
	results.append(await run_single_squad("Пара 2A [Ленская + Сангиния + Жоан + Джефф]", [
		{"id": "lenskaya", "eidolon": 0},
		{"id": "sanguinia", "eidolon": 0},
		{"id": "joan", "eidolon": 0},
		{"id": "jeff", "eidolon": 0}
	]))

	results.append(await run_single_squad("Пара 2B [Ленская + Сангиния + Сицир + Джефф]", [
		{"id": "lenskaya", "eidolon": 0},
		{"id": "sanguinia", "eidolon": 0},
		{"id": "sicir", "eidolon": 0},
		{"id": "jeff", "eidolon": 0}
	]))

	# Пара 3: Квантовый гипер-керри Раймса
	results.append(await run_single_squad("Пара 3A [Раймс + Валраморс + Милена + Данилл]", [
		{"id": "rimes", "eidolon": 0},
		{"id": "valramors", "eidolon": 0},
		{"id": "milena", "eidolon": 0},
		{"id": "danill", "eidolon": 0}
	]))

	results.append(await run_single_squad("Пара 3B [Раймс + Сицир + Милена + Данилл]", [
		{"id": "rimes", "eidolon": 0},
		{"id": "sicir", "eidolon": 0},
		{"id": "milena", "eidolon": 0},
		{"id": "danill", "eidolon": 0}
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

	# Автоматический ответ на запрос цели ультимейта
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

		# 4. Фоллбэк, если ход остался активен
		if bm.can_player_act() and unit.is_alive():
			tracker["sp_gained"] += 1
			bm.player_basic_attack(boss)

		is_acting = false

		if tracker["total_turns"] >= BENCHMARK_TURNS:
			finished = true

	bm.turn_started.connect(on_turn)

	seed(BENCHMARK_SEED)
	bm.start_battle(team, team[0].id)

	# Ждем завершения ротаций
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

	bm.turn_started.disconnect(on_turn)
	bm.ult_targeting_requested.disconnect(on_ult_target)
	bm.log_added.disconnect(on_log)
	bm.queue_free()
	await get_tree().process_frame
	print("  ✓ Завершено (%d ходов, %.1f AV) | Урон: %d
" % [tracker["total_turns"], tracker["final_av"], int(total_dmg)])
	return tracker

func _execute_smart_action(unit: CombatUnit, boss: CombatUnit, bm: BattleManager, tracker: Dictionary) -> void:
	match unit.id:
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

		"shoji_swan":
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

		"lenskaya":
			var in_stinger: bool = int(unit.get_meta("lenskaya_stinger_turns", 0)) > 0
			if in_stinger:
				tracker["sp_gained"] += 1
				bm.player_basic_attack(boss)
			elif bm.skill_points >= 1:
				tracker["sp_spent"] += 1
				bm.player_skill_e(boss)
			else:
				tracker["sp_gained"] += 1
				bm.player_basic_attack(boss)

		"sanguinia":
			var has_guest: bool = boss.has_meta("sanguinia_special_guest_charges") and int(boss.get_meta("sanguinia_special_guest_charges", 0)) > 0
			if not has_guest and bm.skill_points >= 2:
				tracker["sp_spent"] += 2
				bm.player_skill_e(boss)
			elif has_guest and bm.skill_points >= 1:
				var lensk: CombatUnit = bm.get_lenskaya_unit()
				if lensk != null:
					tracker["sp_spent"] += 1
					bm.player_skill(lensk)
				else:
					tracker["sp_gained"] += 1
					bm.player_basic_attack(boss)
			else:
				tracker["sp_gained"] += 1
				bm.player_basic_attack(boss)

		"joan":
			var coffee: int = int(unit.get_meta("joan_coffee_liqueur_stacks", 0))
			if coffee > 0 and bm.skill_points >= 1:
				tracker["sp_spent"] += 1
				bm.player_skill(boss)
			elif bm.skill_points >= 2:
				tracker["sp_spent"] += 1
				bm.player_skill(boss)
			else:
				tracker["sp_gained"] += 1
				bm.player_basic_attack(boss)

		"jeff":
			tracker["sp_gained"] += 1
			bm.player_basic_attack(boss)

		"rimes":
			var in_iso: bool = unit.has_meta("rimes_isolation_target")
			if not in_iso and bm.skill_points >= 2:
				tracker["sp_spent"] += 2
				bm.player_skill_e(boss)
			elif in_iso:
				if bm.skill_points >= 1:
					tracker["sp_spent"] += 1
					bm.player_skill(boss)
				else:
					tracker["sp_gained"] += 1
					bm.player_basic_attack(boss)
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

		"danill":
			var taunt: int = int(unit.get_meta("danill_taunt_turns", 0))
			if taunt <= 0 and bm.skill_points >= 2:
				tracker["sp_spent"] += 2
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
	print("                  СВОДНЫЙ ОТЧЁТ РЕЗУЛЬТАТОВ БЕНЧМАРКА")
	print("====================================================================")

	for r in results:
		print("
--------------------------------------------------------------------")
		print("  ОТРЯД: %s" % r["name"])
		print("--------------------------------------------------------------------")
		print("  Общий урон: %d  |  Ходов: %d  |  Ультимейтов: %d  |  SP остаток: %d  |  AV: %.1f" % [
			int(r["total_damage"]), r["total_turns"], r["ults_cast"], r["final_sp"], r["final_av"]
		])
		print("  Вклад персонажей в урон:")
		var breakdown: Dictionary = r["damage_breakdown"]
		for cid in breakdown:
			var val: float = float(breakdown[cid])
			var pct: float = (val / r["total_damage"]) * 100.0 if r["total_damage"] > 0 else 0.0
			print("    • %-22s: %9d урона (%5.1f%%)" % [cid, int(val), pct])

		if "sicir" in breakdown or r["name"].contains("Сицир"):
			print("  Метрики Сицир:")
			print("    - Усиленных базовых атак: %d" % r.get("sicir_enh_basics", 0))
			print("    - Активаций Зоны (E):      %d" % r.get("sicir_zone_casts", 0))
			print("    - Набрано стаков Долга:   %d" % r.get("sicir_debt_gained_total", 0))
			print("    - Пиковый Долг:           %d / 30" % r.get("sicir_debt_peak", 0))
			print("    - Бонус-атак Таланта (30): %d" % r.get("sicir_talent_fua", 0))
			print("    - Бонус-атак Коленей:     %d" % r.get("sicir_kneecap_fua", 0))
			print("    - Финальный Долг:         %d" % r.get("sicir_final_debt", 0))

	print("
====================================================================")
	print("                     ИТОГОВОЕ СРАВНЕНИЕ ПАР")
	print("====================================================================")
	_compare_pair(results[0], results[1], "ПАРА 1 (Катарина: Сицир VS Сёдзи)")
	_compare_pair(results[2], results[3], "ПАРА 2 (Ленская: Жоан VS Сицир)")
	_compare_pair(results[4], results[5], "ПАРА 3 (Раймс: Валраморс VS Сицир)")
	print("====================================================================
")

func _compare_pair(rA: Dictionary, rB: Dictionary, title: String) -> void:
	print("
--- %s ---" % title)
	var dmgA: float = rA["total_damage"]
	var dmgB: float = rB["total_damage"]
	var diff: float = dmgB - dmgA
	var diff_pct: float = ((dmgB - dmgA) / dmgA) * 100.0 if dmgA > 0 else 0.0
	print("  Отряд A: %9d урона (%s)" % [int(dmgA), rA["name"]])
	print("  Отряд B: %9d урона (%s)" % [int(dmgB), rB["name"]])
	if diff > 0:
		print("  >> Результат: Отряд B эффективнее на +%d (+%.2f%%)!" % [int(diff), diff_pct])
	elif diff < 0:
		print("  >> Результат: Отряд A эффективнее на +%d (+%.2f%%)!" % [int(-diff), -diff_pct])
	else:
		print("  >> Результат: Ровно равный урон!")
