extends Node

const BattleManager = preload("res://scripts/combat/battle_manager.gd")
const TestBoss = preload("res://scripts/enemies/test_boss.gd")
const SicirAbilities = preload("res://scripts/characters/sicir.gd")
const MikhailAbilities = preload("res://scripts/characters/mikhail.gd")

const BENCHMARK_TURNS: int = 20 # 5 полных ротаций отряда
const BENCHMARK_SEED: int = 133742

var results: Array[Dictionary] = []

func _ready() -> void:
	Engine.time_scale = 100.0
	print("====================================================================")
	print("   БЕНЧМАРК: СРАВНЕНИЕ ОТРЯДОВ С МИХАИЛОМ И БЕЗ МИХАИЛА ДЛЯ СИЦИР")
	print("  Условия: 20 ходов союзников (5 ротаций), TestBoss (10M HP, 1200 DEF)")
	print("  Фиксация: Крит 100% (Test Mode), Сид RNG 133742")
	print("====================================================================\n")

	await run_benchmarks()
	print_summary_report()
	get_tree().quit(0)

func run_benchmarks() -> void:
	# --- ГРУППА 1: САНГИНИЯ + ДЖЕФФ (Сицир + [Саппорт] + Сангиния + Джефф) ---
	results.append(await run_single_squad("[01. С МИХАИЛОМ] Сицир + Михаил + Сангиния + Джефф", [
		{"id": "sicir", "eidolon": 0},
		{"id": "mikhail", "eidolon": 0},
		{"id": "sanguinia", "eidolon": 0},
		{"id": "jeff", "eidolon": 0}
	]))

	results.append(await run_single_squad("[02. БЕЗ МИХАИЛА (Жоан)] Сицир + Жоан + Сангиния + Джефф", [
		{"id": "sicir", "eidolon": 0},
		{"id": "joan", "eidolon": 0},
		{"id": "sanguinia", "eidolon": 0},
		{"id": "jeff", "eidolon": 0}
	]))

	results.append(await run_single_squad("[03. БЕЗ МИХАИЛА (Валраморс)] Сицир + Валраморс + Сангиния + Джефф", [
		{"id": "sicir", "eidolon": 0},
		{"id": "valramors", "eidolon": 0},
		{"id": "sanguinia", "eidolon": 0},
		{"id": "jeff", "eidolon": 0}
	]))

	# --- ГРУППА 2: МИЛЕНА + ДЖЕФФ (Сицир + [Саппорт] + Милена + Джефф) ---
	results.append(await run_single_squad("[04. С МИХАИЛОМ] Сицир + Михаил + Милена + Джефф", [
		{"id": "sicir", "eidolon": 0},
		{"id": "mikhail", "eidolon": 0},
		{"id": "milena", "eidolon": 0},
		{"id": "jeff", "eidolon": 0}
	]))

	results.append(await run_single_squad("[05. БЕЗ МИХАИЛА (Валраморс)] Сицир + Валраморс + Милена + Джефф", [
		{"id": "sicir", "eidolon": 0},
		{"id": "valramors", "eidolon": 0},
		{"id": "milena", "eidolon": 0},
		{"id": "jeff", "eidolon": 0}
	]))

	results.append(await run_single_squad("[06. БЕЗ МИХАИЛА (Сёдзи Танец)] Сицир + Сёдзи (Танец) + Милена + Джефф", [
		{"id": "sicir", "eidolon": 0},
		{"id": "shoji_swan", "eidolon": 0},
		{"id": "milena", "eidolon": 0},
		{"id": "jeff", "eidolon": 0}
	]))

	# --- ГРУППА 3: КАТАРИНА + ДЖЕФФ (Катарина + [Саппорт] + Сицир + Джефф) ---
	results.append(await run_single_squad("[07. С МИХАИЛОМ] Катарина + Михаил + Сицир + Джефф", [
		{"id": "katarina", "eidolon": 0},
		{"id": "mikhail", "eidolon": 0},
		{"id": "sicir", "eidolon": 0},
		{"id": "jeff", "eidolon": 0}
	]))

	results.append(await run_single_squad("[08. БЕЗ МИХАИЛА (Валраморс)] Катарина + Валраморс + Сицир + Джефф", [
		{"id": "katarina", "eidolon": 0},
		{"id": "valramors", "eidolon": 0},
		{"id": "sicir", "eidolon": 0},
		{"id": "jeff", "eidolon": 0}
	]))

	results.append(await run_single_squad("[09. БЕЗ МИХАИЛА (Сёдзи Танец)] Катарина + Сёдзи (Танец) + Сицир + Джефф", [
		{"id": "katarina", "eidolon": 0},
		{"id": "shoji_swan", "eidolon": 0},
		{"id": "sicir", "eidolon": 0},
		{"id": "jeff", "eidolon": 0}
	]))

	# --- ГРУППА 4: КАТАРИНА + ДОЦЕВА БС (ТОПОВЫЙ DoT) ---
	results.append(await run_single_squad("[10. С МИХАИЛОМ] Катарина + Михаил + Сицир + Доцева БС", [
		{"id": "katarina", "eidolon": 0},
		{"id": "mikhail", "eidolon": 0},
		{"id": "sicir", "eidolon": 0},
		{"id": "dotseva_crimson_tears", "eidolon": 0}
	]))

	results.append(await run_single_squad("[11. БЕЗ МИХАИЛА (Валраморс)] Катарина + Валраморс + Сицир + Доцева БС", [
		{"id": "katarina", "eidolon": 0},
		{"id": "valramors", "eidolon": 0},
		{"id": "sicir", "eidolon": 0},
		{"id": "dotseva_crimson_tears", "eidolon": 0}
	]))

	# --- ГРУППА 5: СИЦИР ГИПЕРКЕРРИ С ДОЦЕВОЙ ---
	results.append(await run_single_squad("[12. С МИХАИЛОМ] Сицир + Михаил + Милена + Доцева БС", [
		{"id": "sicir", "eidolon": 0},
		{"id": "mikhail", "eidolon": 0},
		{"id": "milena", "eidolon": 0},
		{"id": "dotseva_crimson_tears", "eidolon": 0}
	]))

	results.append(await run_single_squad("[13. БЕЗ МИХАИЛА (Валраморс)] Сицир + Валраморс + Милена + Доцева БС", [
		{"id": "sicir", "eidolon": 0},
		{"id": "valramors", "eidolon": 0},
		{"id": "milena", "eidolon": 0},
		{"id": "dotseva_crimson_tears", "eidolon": 0}
	]))

	# --- ГРУППА 6: ТРИО НЕБЫТИЯ ---
	results.append(await run_single_squad("[14. С МИХАИЛОМ] Сицир + Михаил + Валраморс + Доцева БС", [
		{"id": "sicir", "eidolon": 0},
		{"id": "mikhail", "eidolon": 0},
		{"id": "valramors", "eidolon": 0},
		{"id": "dotseva_crimson_tears", "eidolon": 0}
	]))

	results.append(await run_single_squad("[15. БЕЗ МИХАИЛА (Сёдзи Танец)] Сицир + Валраморс + Сёдзи (Танец) + Доцева БС", [
		{"id": "sicir", "eidolon": 0},
		{"id": "valramors", "eidolon": 0},
		{"id": "shoji_swan", "eidolon": 0},
		{"id": "dotseva_crimson_tears", "eidolon": 0}
	]))

	# --- ГРУППА 7: СЁДЗИ-ВИРУС АГРО ---
	results.append(await run_single_squad("[16. С МИХАИЛОМ] Сёдзи (Вирус) + Сицир + Михаил + Арсений Админ", [
		{"id": "shoji_swan", "eidolon": 0},
		{"id": "sicir", "eidolon": 0},
		{"id": "mikhail", "eidolon": 0},
		{"id": "arseniy_admin", "eidolon": 0}
	]))

	results.append(await run_single_squad("[17. БЕЗ МИХАИЛА (Сара Админ)] Сёдзи (Вирус) + Сицир + Сара Админ + Арсений Админ", [
		{"id": "shoji_swan", "eidolon": 0},
		{"id": "sicir", "eidolon": 0},
		{"id": "sara_admin", "eidolon": 0},
		{"id": "arseniy_admin", "eidolon": 0}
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
		"mikhail_leadership_peak": 0,
	}

	var is_acting := false
	var finished := false

	var on_ult_target := func(target_unit: CombatUnit) -> void:
		var boss: CombatUnit = bm.enemies[0] if not bm.enemies.is_empty() else null
		target_unit.set_meta("ult_target", boss)
		bm.remove_meta("is_selecting_ult_target")

	bm.ult_targeting_requested.connect(on_ult_target)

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

	var safety := 0
	while not finished and tracker["total_turns"] < BENCHMARK_TURNS and safety < 2500:
		await get_tree().create_timer(0.01).timeout
		safety += 1

	finished = true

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

	var mikhail_unit: CombatUnit = bm.get_mikhail_unit()
	if mikhail_unit != null:
		tracker["mikhail_damage"] = float(bm.damage_tracker.get("mikhail", 0.0))
		tracker["mikhail_leadership_peak"] = int(mikhail_unit.get_meta("mikhail_leadership_stacks", 0))

	bm.turn_started.disconnect(on_turn)
	bm.ult_targeting_requested.disconnect(on_ult_target)
	bm.log_added.disconnect(on_log)
	bm.queue_free()
	await get_tree().process_frame
	print("  ✓ Завершено (%d ходов, %.1f AV) | Урон: %d (Сицир: %d, Михаил: %d)\n" % [
		tracker["total_turns"], tracker["final_av"], int(total_dmg), int(tracker.get("sicir_damage", 0.0)), int(tracker.get("mikhail_damage", 0.0))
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

		"mikhail":
			var can_e: bool = MikhailAbilities.can_use_skill_e(bm)
			var has_life_drain: bool = boss.has_meta("mikhail_life_drain")
			var has_vision: bool = boss.has_meta("mikhail_vision_of_end_turns") and int(boss.get_meta("mikhail_vision_of_end_turns", 0)) > 0
			
			if can_e and not has_life_drain and bm.skill_points >= 2:
				tracker["sp_spent"] += 2
				bm.player_skill_e(boss)
			elif not has_vision and bm.skill_points >= 1:
				tracker["sp_spent"] += 1
				bm.player_skill(boss)
			else:
				tracker["sp_gained"] += 1
				bm.player_basic_attack(boss)

		"jeff":
			var has_shock: bool = boss.has_meta("jeff_bass_listen_turns") and int(boss.get_meta("jeff_bass_listen_turns", 0)) > 0
			if not has_shock and bm.skill_points >= 2:
				tracker["sp_spent"] += 2
				bm.player_skill_e(boss)
			else:
				tracker["sp_gained"] += 1
				bm.player_basic_attack(boss)

		"sanguinia":
			if bm.skill_points >= 1:
				tracker["sp_spent"] += 1
				bm.player_skill(boss)
			else:
				tracker["sp_gained"] += 1
				bm.player_basic_attack(boss)

		"milena":
			if bm.skill_points >= 2 and not unit.has_meta("milena_overtone_active"):
				tracker["sp_spent"] += 2
				bm.player_skill_e(boss)
			else:
				tracker["sp_gained"] += 1
				bm.player_basic_attack(boss)

		"joan":
			var has_mark: bool = boss.has_meta("joan_dont_miss_turns") and int(boss.get_meta("joan_dont_miss_turns", 0)) > 0
			if not has_mark and bm.skill_points >= 1:
				tracker["sp_spent"] += 1
				bm.player_skill(boss)
			else:
				tracker["sp_gained"] += 1
				bm.player_basic_attack(boss)

		"shoji_swan":
			var is_slot_0 := (bm.allies.size() > 0 and bm.allies[0] == unit)
			if is_slot_0:
				if bm.skill_points >= 1:
					tracker["sp_spent"] += 1
					bm.player_skill(boss)
				else:
					tracker["sp_gained"] += 1
					bm.player_basic_attack(boss)
			else:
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

		"sara_admin":
			var is_trace1_active: bool = bool(unit.get_meta("sara_trace1_active", false))
			if not is_trace1_active and bm.skill_points >= 1:
				tracker["sp_spent"] += 1
				bm.player_skill_e(boss)
			else:
				tracker["sp_gained"] += 1
				bm.player_basic_attack(boss)

		_:
			tracker["sp_gained"] += 1
			bm.player_basic_attack(boss)

func print_summary_report() -> void:
	print("\n====================================================================")
	print("                 СВОДНЫЙ РЕЙТИНГ ВСЕХ 17 ОТРЯДОВ")
	print("====================================================================\n")

	var sorted_results := results.duplicate()
	sorted_results.sort_custom(func(a, b): return a["total_damage"] > b["total_damage"])

	for i in range(sorted_results.size()):
		var r: Dictionary = sorted_results[i]
		var rank := i + 1
		var sicir_dmg: float = float(r.get("sicir_damage", 0.0))
		var mikhail_dmg: float = float(r.get("mikhail_damage", 0.0))
		var sicir_pct: float = (sicir_dmg / maxf(1.0, float(r["total_damage"]))) * 100.0

		print("%2d. %s" % [rank, r["name"]])
		print("    УРОН:    %d  |  AV: %.1f  |  Ультов: %d  |  SP: %d" % [
			int(r["total_damage"]), r["final_av"], r["ults_cast"], r["final_sp"]
		])
		print("    Сицир:    %d урона (%4.1f%% отряда) | Усил. Базовых: %d | Долг пик: %d/30 (всего набрано: %d) | FUA Таланта: %d | FUA Коленей: %d" % [
			int(sicir_dmg), sicir_pct, r["sicir_enh_basics"], r["sicir_debt_peak"], r["sicir_debt_gained_total"], r["sicir_talent_fua"], r["sicir_kneecap_fua"]
		])
		if r.has("mikhail_damage"):
			print("    Михаил:   %d урона | Пик Лидерства: %d/15" % [int(mikhail_dmg), r.get("mikhail_leadership_peak", 0)])

		var breakdown_parts: Array[String] = []
		var bd: Dictionary = r["damage_breakdown"]
		for cid in bd:
			breakdown_parts.append("%s: %d" % [cid, int(bd[cid])])
		print("    Вклад команды: %s\n" % ", ".join(breakdown_parts))

	print("====================================================================")
	print("       ПРЯМЫЕ СРАВНЕНИЯ: С МИХАИЛОМ VS БЕЗ МИХАИЛА ПО АРХЕТИПАМ")
	print("====================================================================\n")

	_compare_pairs("1. Сангиния + Джефф", "[01. С МИХАИЛОМ] Сицир + Михаил + Сангиния + Джефф", [
		"[02. БЕЗ МИХАИЛА (Жоан)] Сицир + Жоан + Сангиния + Джефф",
		"[03. БЕЗ МИХАИЛА (Валраморс)] Сицир + Валраморс + Сангиния + Джефф"
	])

	_compare_pairs("2. Милена + Джефф", "[04. С МИХАИЛОМ] Сицир + Михаил + Милена + Джефф", [
		"[05. БЕЗ МИХАИЛА (Валраморс)] Сицир + Валраморс + Милена + Джефф",
		"[06. БЕЗ МИХАИЛА (Сёдзи Танец)] Сицир + Сёдзи (Танец) + Милена + Джефф"
	])

	_compare_pairs("3. Катарина + Джефф", "[07. С МИХАИЛОМ] Катарина + Михаил + Сицир + Джефф", [
		"[08. БЕЗ МИХАИЛА (Валраморс)] Катарина + Валраморс + Сицир + Джефф",
		"[09. БЕЗ МИХАИЛА (Сёдзи Танец)] Катарина + Сёдзи (Танец) + Сицир + Джефф"
	])

	_compare_pairs("4. Катарина + Доцева БС (Топовый DoT)", "[10. С МИХАИЛОМ] Катарина + Михаил + Сицир + Доцева БС", [
		"[11. БЕЗ МИХАИЛА (Валраморс)] Катарина + Валраморс + Сицир + Доцева БС"
	])

	_compare_pairs("5. Сицир Гиперкерри с Доцевой", "[12. С МИХАИЛОМ] Сицир + Михаил + Милена + Доцева БС", [
		"[13. БЕЗ МИХАИЛА (Валраморс)] Сицир + Валраморс + Милена + Доцева БС"
	])

	_compare_pairs("6. Трио Небытия с Доцевой", "[14. С МИХАИЛОМ] Сицир + Михаил + Валраморс + Доцева БС", [
		"[15. БЕЗ МИХАИЛА (Сёдзи Танец)] Сицир + Валраморс + Сёдзи (Танец) + Доцева БС"
	])

	_compare_pairs("7. Сёдзи (Вирус) Агро", "[16. С МИХАИЛОМ] Сёдзи (Вирус) + Сицир + Михаил + Арсений Админ", [
		"[17. БЕЗ МИХАИЛА (Сара Админ)] Сёдзи (Вирус) + Сицир + Сара Админ + Арсений Админ"
	])

func _find_result_by_name(qname: String) -> Dictionary:
	for r in results:
		if r["name"] == qname:
			return r
	return {}

func _compare_pairs(title: String, mikhail_squad: String, others: Array) -> void:
	var r_mik := _find_result_by_name(mikhail_squad)
	if r_mik.is_empty():
		return
	var mik_dmg := float(r_mik["total_damage"])

	print("--- %s ---" % title)
	print("  ★ %s: %d урона (Сицир: %d)" % [mikhail_squad, int(mik_dmg), int(r_mik.get("sicir_damage", 0.0))])
	for other_name in others:
		var r_oth := _find_result_by_name(other_name)
		if not r_oth.is_empty():
			var oth_dmg := float(r_oth["total_damage"])
			var diff := mik_dmg - oth_dmg
			var pct := (diff / maxf(1.0, oth_dmg)) * 100.0
			var sign_str := "+" if diff >= 0 else ""
			print("    vs %s: %d урона -> Разница: %s%d (%s%.1f%%)" % [
				other_name, int(oth_dmg), sign_str, int(diff), sign_str, pct
			])
	print("")
