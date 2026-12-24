extends Node

const BattleManager = preload("res://scripts/combat/battle_manager.gd")
const TestBoss = preload("res://scripts/enemies/test_boss.gd")
const DotsevaSkyGuardianAbilities = preload("res://scripts/characters/dotseva_sky_guardian.gd")
const MarinaSkyGuardianAbilities = preload("res://scripts/characters/marina_sky_guardian.gd")
const KaoriSkyGuardianAbilities = preload("res://scripts/characters/kaori_sky_guardian.gd")
const LenskayaSkyGuardianAbilities = preload("res://scripts/characters/lenskaya_sky_guardian.gd")
const DyadAbilities = preload("res://scripts/characters/dyad.gd")
const PusenkovSkyGuardianAbilities = preload("res://scripts/characters/pusenkov_sky_guardian.gd")

const BENCHMARK_TURNS: int = 20 # 5 полных ротаций отряда
const BENCHMARK_SEED: int = 133742

var results: Array[Dictionary] = []
var current_bm: BattleManager = null

func _ready() -> void:
	Engine.time_scale = 100.0
	print("====================================================================")
	print("   БЕНЧМАРК: СРАВНЕНИЕ ОТРЯДОВ С ДОЦЕВОЙ • ХН И МАРИНОЙ • ХН")
	print("   Сравнение с Диадой и без (Джефф / 4-й Хранитель небес)")
	print("  Условия: 20 ходов союзников (5 ротаций), TestBoss (10M HP, 1200 DEF)")
	print("  Фиксация: Крит 100% (Test Mode), Сид RNG 133742")
	print("====================================================================\n")

	await run_benchmarks()
	print_summary_report()
	get_tree().quit(0)

func run_benchmarks() -> void:
	# --- ПАРА 1: КАОРИ + ЛЕНСКАЯ ---
	# С Диадой:
	results.append(await run_single_squad("[01. Каори + Марина + Диада] Каори: ХН + Ленская: ХН + Марина: ХН + Диада", [
		{"id": "kaori_sky_guardian", "eidolon": 0},
		{"id": "lenskaya_sky_guardian", "eidolon": 0},
		{"id": "marina_sky_guardian", "eidolon": 0},
		{"id": "dyad", "eidolon": 0}
	]))

	results.append(await run_single_squad("[02. Каори + Доцева + Диада] Каори: ХН + Ленская: ХН + Доцева: ХН + Диада", [
		{"id": "kaori_sky_guardian", "eidolon": 0},
		{"id": "lenskaya_sky_guardian", "eidolon": 0},
		{"id": "dotseva_sky_guardian", "eidolon": 0},
		{"id": "dyad", "eidolon": 0}
	]))

	# Без Диады (с Джеффом):
	results.append(await run_single_squad("[03. Каори + Марина БЕЗ Диады (Джефф)] Каори: ХН + Ленская: ХН + Марина: ХН + Джефф", [
		{"id": "kaori_sky_guardian", "eidolon": 0},
		{"id": "lenskaya_sky_guardian", "eidolon": 0},
		{"id": "marina_sky_guardian", "eidolon": 0},
		{"id": "jeff", "eidolon": 0}
	]))

	results.append(await run_single_squad("[04. Каори + Доцева БЕЗ Диады (Джефф)] Каори: ХН + Ленская: ХН + Доцева: ХН + Джефф", [
		{"id": "kaori_sky_guardian", "eidolon": 0},
		{"id": "lenskaya_sky_guardian", "eidolon": 0},
		{"id": "dotseva_sky_guardian", "eidolon": 0},
		{"id": "jeff", "eidolon": 0}
	]))

	# Без Диады (Фулл 4 Хранителя небес — с Пусенковым):
	results.append(await run_single_squad("[05. Каори + Марина БЕЗ Диады (Пусенков)] Каори: ХН + Ленская: ХН + Марина: ХН + Пусенков: ХН", [
		{"id": "kaori_sky_guardian", "eidolon": 0},
		{"id": "lenskaya_sky_guardian", "eidolon": 0},
		{"id": "marina_sky_guardian", "eidolon": 0},
		{"id": "pusenkov_sky_guardian", "eidolon": 0}
	]))

	results.append(await run_single_squad("[06. Каори + Доцева БЕЗ Диады (Пусенков)] Каори: ХН + Ленская: ХН + Доцева: ХН + Пусенков: ХН", [
		{"id": "kaori_sky_guardian", "eidolon": 0},
		{"id": "lenskaya_sky_guardian", "eidolon": 0},
		{"id": "dotseva_sky_guardian", "eidolon": 0},
		{"id": "pusenkov_sky_guardian", "eidolon": 0}
	]))

	# --- ПАРА 2: ПУСЕНКОВ + МИЛЕНА ---
	# С Диадой:
	results.append(await run_single_squad("[07. Пусенков + Милена + Марина + Диада] Пусенков: ХН + Милена + Марина: ХН + Диада", [
		{"id": "pusenkov_sky_guardian", "eidolon": 0},
		{"id": "milena", "eidolon": 0},
		{"id": "marina_sky_guardian", "eidolon": 0},
		{"id": "dyad", "eidolon": 0}
	]))

	results.append(await run_single_squad("[08. Пусенков + Милена + Доцева + Диада] Пусенков: ХН + Милена + Доцева: ХН + Диада", [
		{"id": "pusenkov_sky_guardian", "eidolon": 0},
		{"id": "milena", "eidolon": 0},
		{"id": "dotseva_sky_guardian", "eidolon": 0},
		{"id": "dyad", "eidolon": 0}
	]))

	# Без Диады (с Джеффом):
	results.append(await run_single_squad("[09. Пусенков + Милена + Марина БЕЗ Диады (Джефф)] Пусенков: ХН + Милена + Марина: ХН + Джефф", [
		{"id": "pusenkov_sky_guardian", "eidolon": 0},
		{"id": "milena", "eidolon": 0},
		{"id": "marina_sky_guardian", "eidolon": 0},
		{"id": "jeff", "eidolon": 0}
	]))

	results.append(await run_single_squad("[10. Пусенков + Милена + Доцева БЕЗ Диады (Джефф)] Пусенков: ХН + Милена + Доцева: ХН + Джефф", [
		{"id": "pusenkov_sky_guardian", "eidolon": 0},
		{"id": "milena", "eidolon": 0},
		{"id": "dotseva_sky_guardian", "eidolon": 0},
		{"id": "jeff", "eidolon": 0}
	]))

	# Без Диады (с Каори):
	results.append(await run_single_squad("[11. Пусенков + Милена + Марина БЕЗ Диады (Каори)] Пусенков: ХН + Милена + Марина: ХН + Каори: ХН", [
		{"id": "pusenkov_sky_guardian", "eidolon": 0},
		{"id": "milena", "eidolon": 0},
		{"id": "marina_sky_guardian", "eidolon": 0},
		{"id": "kaori_sky_guardian", "eidolon": 0}
	]))

	results.append(await run_single_squad("[12. Пусенков + Милена + Доцева БЕЗ Диады (Каори)] Пусенков: ХН + Милена + Доцева: ХН + Каори: ХН", [
		{"id": "pusenkov_sky_guardian", "eidolon": 0},
		{"id": "milena", "eidolon": 0},
		{"id": "dotseva_sky_guardian", "eidolon": 0},
		{"id": "kaori_sky_guardian", "eidolon": 0}
	]))

func _on_ult_targeting_requested(unit: CombatUnit) -> void:
	if current_bm == null:
		return
	if unit.id == "dotseva_sky_guardian":
		unit.set_meta("ult_target", _pick_dotseva_target(current_bm))
	elif unit.id == "marina_sky_guardian":
		unit.set_meta("ult_target", _pick_dps(current_bm))
	else:
		var boss: CombatUnit = current_bm.enemies[0] if not current_bm.enemies.is_empty() else null
		unit.set_meta("ult_target", boss)
	current_bm.remove_meta("is_selecting_ult_target")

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
	current_bm = bm

	bm.ult_targeting_requested.connect(_on_ult_targeting_requested)

	var tracker := {
		"name": squad_name,
		"team": team,
		"total_turns": 0,
		"sp_gained": 0,
		"sp_spent": 0,
		"ults_cast": 0,
	}

	seed(BENCHMARK_SEED)
	bm.start_battle(team, team[0].id)

	var finished := false
	var safety := 0

	while not finished and tracker["total_turns"] < BENCHMARK_TURNS and safety < 6000:
		await get_tree().process_frame
		safety += 1

		var boss: CombatUnit = bm.enemies[0] if not bm.enemies.is_empty() else null
		if boss == null or not boss.is_alive():
			finished = true
			break

		# 1. Проверяем готовые ультимейты всех союзников перед действием
		var queued_any := false
		for ally in bm.allies:
			if ally.is_alive() and ally.energy >= ally.max_energy and not bool(ally.get_meta("is_casting_ultimate", false)):
				tracker["ults_cast"] += 1
				if ally.id == "dotseva_sky_guardian":
					ally.set_meta("ult_target", _pick_dotseva_target(bm))
				else:
					ally.set_meta("ult_target", boss)
				bm.queue_ultimate(ally)
				queued_any = true

		if queued_any and bm._is_processing_ult_queue:
			await bm.ult_queue_finished

		# 2. Если сейчас очередь игрока
		if bm.can_player_act():
			var unit := bm.current_unit
			if unit != null and unit.is_alive():
				if unit is Memosprite:
					if unit.has_meta("ego_ready_for_reality"):
						bm.player_memosprite_reality(unit, boss)
					else:
						bm._waiting_for_player = false
				elif unit.is_ally:
					tracker["total_turns"] += 1
					_execute_smart_action(unit, boss, bm, tracker)

					# Защитный фоллбэк: если действие не завершило ход игрока
					if bm.can_player_act() and unit.is_alive():
						tracker["sp_gained"] += 1
						bm.player_basic_attack(boss)

					if tracker["total_turns"] >= BENCHMARK_TURNS:
						finished = true
						break

	var total_dmg: float = 0.0
	for cid in bm.damage_tracker:
		total_dmg += float(bm.damage_tracker[cid])

	tracker["total_damage"] = total_dmg
	tracker["damage_breakdown"] = bm.damage_tracker.duplicate()
	tracker["final_av"] = bm.accumulated_av
	tracker["final_sp"] = bm.skill_points

	if bm.ult_targeting_requested.is_connected(_on_ult_targeting_requested):
		bm.ult_targeting_requested.disconnect(_on_ult_targeting_requested)
	current_bm = null
	bm.queue_free()
	await get_tree().process_frame

	print("  ✓ Завершено (%d ходов, %.1f AV) | Урон: %d (SP: %d)\n" % [
		tracker["total_turns"], tracker["final_av"], int(total_dmg), tracker["final_sp"]
	])
	return tracker

func _pick_dps(bm: BattleManager) -> CombatUnit:
	var dps_candidates: Array[String] = [
		"kaori_sky_guardian",
		"pusenkov_sky_guardian",
		"lenskaya_sky_guardian",
		"dyad"
	]
	for cid in dps_candidates:
		for a in bm.allies:
			if a != null and a.is_alive() and a.id == cid:
				return a
	for a in bm.allies:
		if a != null and a.is_alive() and not (a is Memosprite):
			return a
	return null

func _pick_dotseva_target(bm: BattleManager) -> CombatUnit:
	var priority: Array[String] = [
		"kaori_sky_guardian",
		"pusenkov_sky_guardian",
		"lenskaya_sky_guardian",
		"dyad"
	]
	for cid in priority:
		for a in bm.allies:
			if a != null and a.is_alive() and a.id == cid:
				return a
	for a in bm.allies:
		if a != null and a.is_alive() and not (a is Memosprite) and a.id != "dotseva_sky_guardian" and DotsevaSkyGuardianAbilities.is_sky_guardian(a):
			return a
	return null

func _execute_smart_action(unit: CombatUnit, boss: CombatUnit, bm: BattleManager, tracker: Dictionary) -> void:
	match unit.id:
		"dotseva_sky_guardian":
			var blessing_turns := int(unit.get_meta("dotseva_empyrean_blessing_turns", 0))
			if blessing_turns <= 0 and bm.skill_points >= 2:
				tracker["sp_spent"] += 2
				bm.player_skill_e(boss)
			elif bm.skill_points >= 1:
				var target_ally := _pick_dotseva_target(bm)
				if target_ally != null:
					tracker["sp_spent"] += 1
					bm.player_skill(target_ally)
				else:
					tracker["sp_gained"] += 1
					bm.player_basic_attack(boss)
			else:
				tracker["sp_gained"] += 1
				bm.player_basic_attack(boss)

		"marina_sky_guardian":
			var ego := MarinaSkyGuardianAbilities.get_ego_sprite(unit, bm)
			var ego_alive := (ego != null and ego.is_alive())
			var linked_ally: CombatUnit = unit.get_meta("marina_sk_linked_ally") if unit.has_meta("marina_sk_linked_ally") else null
			var link_turns := int(unit.get_meta("marina_sk_link_turns", 0))
			
			if not ego_alive and bm.skill_points >= 1:
				tracker["sp_spent"] += 1
				bm.player_skill_e(boss)
			elif (linked_ally == null or link_turns <= 0) and bm.skill_points >= 1:
				var dps := _pick_dps(bm)
				tracker["sp_spent"] += 1
				bm.player_skill(dps if dps != null else boss)
			else:
				tracker["sp_gained"] += 1
				bm.player_basic_attack(boss)

		"kaori_sky_guardian":
			var kiki := KaoriSkyGuardianAbilities.get_kiki_sprite(unit, bm)
			var kiki_alive := (kiki != null and kiki.is_alive())
			var light_conduit := int(unit.get_meta("light_conduit_stacks", 0))
			
			if not kiki_alive and light_conduit >= 1:
				bm.player_skill_e(boss)
			elif bm.skill_points >= 1:
				tracker["sp_spent"] += 1
				bm.player_skill(boss)
			else:
				tracker["sp_gained"] += 1
				bm.player_basic_attack(boss)

		"lenskaya_sky_guardian":
			var rad_turns := int(boss.get_meta("lenskaya_radiance_enemy_turns", 0))
			if rad_turns <= 0 and bm.skill_points >= 1:
				tracker["sp_spent"] += 1
				bm.player_skill(boss)
			elif bm.skill_points >= 2:
				tracker["sp_spent"] += 2
				bm.player_skill_e(boss)
			elif bool(unit.get_meta("is_enhanced_basic", false)):
				tracker["sp_gained"] += 1
				bm.player_enhanced_basic(boss)
			else:
				tracker["sp_gained"] += 1
				bm.player_basic_attack(boss)

		"dyad":
			var kat := DyadAbilities.get_katarina_sprite(unit, bm)
			var kat_alive := (kat != null and kat.is_alive())
			if not kat_alive and bm.skill_points >= 2:
				tracker["sp_spent"] += 2
				bm.player_skill_e(boss)
			else:
				tracker["sp_gained"] += 1
				bm.player_basic_attack(boss)

		"pusenkov_sky_guardian":
			var rauni := PusenkovSkyGuardianAbilities.get_rauni_sprite(unit, bm)
			var rauni_alive := (rauni != null and rauni.is_alive())
			if not rauni_alive and bm.skill_points >= 2:
				tracker["sp_spent"] += 2
				bm.player_skill_e(boss)
			elif not boss.has_meta("pusenkov_sg_q_vuln_turns") and bm.skill_points >= 1:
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

		"jeff":
			var has_shock: bool = boss.has_meta("jeff_bass_listen_turns") and int(boss.get_meta("jeff_bass_listen_turns", 0)) > 0
			if not has_shock and bm.skill_points >= 2:
				tracker["sp_spent"] += 2
				bm.player_skill_e(boss)
			else:
				tracker["sp_gained"] += 1
				bm.player_basic_attack(boss)

		_:
			tracker["sp_gained"] += 1
			bm.player_basic_attack(boss)

func print_summary_report() -> void:
	print("\n====================================================================")
	print("                  СВОДНЫЙ РЕЙТИНГ ВСЕХ 12 ОТРЯДОВ")
	print("====================================================================\n")

	var sorted_results := results.duplicate()
	sorted_results.sort_custom(func(a, b): return a["total_damage"] > b["total_damage"])

	for i in range(sorted_results.size()):
		var r: Dictionary = sorted_results[i]
		var rank := i + 1

		print("%2d. %s" % [rank, r["name"]])
		print("    УРОН:    %d  |  AV: %.1f  |  Ультов: %d  |  SP: %d" % [
			int(r["total_damage"]), r["final_av"], r["ults_cast"], r["final_sp"]
		])

		var breakdown_parts: Array[String] = []
		var bd: Dictionary = r["damage_breakdown"]
		for cid in bd:
			breakdown_parts.append("%s: %d" % [cid, int(bd[cid])])
		print("    Вклад команды: %s\n" % ", ".join(breakdown_parts))

	print("====================================================================")
	print("        СРАВНИТЕЛЬНЫЙ АНАЛИЗ: МАРИНА • ХН VS ДОЦЕВА • ХН")
	print("====================================================================\n")

	_compare_two("Пара 1: Каори + Ленская + [Саппорт] + Диада",
		"[02. Каори + Доцева + Диада] Каори: ХН + Ленская: ХН + Доцева: ХН + Диада",
		"[01. Каори + Марина + Диада] Каори: ХН + Ленская: ХН + Марина: ХН + Диада")

	_compare_two("Пара 1 (Без Диады / Джефф): Каори + Ленская + [Саппорт] + Джефф",
		"[04. Каори + Доцева БЕЗ Диады (Джефф)] Каори: ХН + Ленская: ХН + Доцева: ХН + Джефф",
		"[03. Каори + Марина БЕЗ Диады (Джефф)] Каори: ХН + Ленская: ХН + Марина: ХН + Джефф")

	_compare_two("Пара 1 (Без Диады / Пусенков): Каори + Ленская + [Саппорт] + Пусенков",
		"[06. Каори + Доцева БЕЗ Диады (Пусенков)] Каори: ХН + Ленская: ХН + Доцева: ХН + Пусенков: ХН",
		"[05. Каори + Марина БЕЗ Диады (Пусенков)] Каори: ХН + Ленская: ХН + Марина: ХН + Пусенков: ХН")

	_compare_two("Пара 2: Пусенков + Милена + [Саппорт] + Диада",
		"[08. Пусенков + Милена + Доцева + Диада] Пусенков: ХН + Милена + Доцева: ХН + Диада",
		"[07. Пусенков + Милена + Марина + Диада] Пусенков: ХН + Милена + Марина: ХН + Диада")

	_compare_two("Пара 2 (Без Диады / Джефф): Пусенков + Милена + [Саппорт] + Джефф",
		"[10. Пусенков + Милена + Доцева БЕЗ Диады (Джефф)] Пусенков: ХН + Милена + Доцева: ХН + Джефф",
		"[09. Пусенков + Милена + Марина БЕЗ Диады (Джефф)] Пусенков: ХН + Милена + Марина: ХН + Джефф")

	_compare_two("Пара 2 (Без Диады / Каори): Пусенков + Милена + [Саппорт] + Каори",
		"[12. Пусенков + Милена + Доцева БЕЗ Диады (Каори)] Пусенков: ХН + Милена + Доцева: ХН + Каори: ХН",
		"[11. Пусенков + Милена + Марина БЕЗ Диады (Каори)] Пусенков: ХН + Милена + Марина: ХН + Каори: ХН")

	print("====================================================================")
	print("        СРАВНИТЕЛЬНЫЙ АНАЛИЗ: С ДИАДОЙ VS БЕЗ ДИАДЫ")
	print("====================================================================\n")

	_compare_two("Каори + Марина: С Диадой vs Джефф (Без Диады)",
		"[01. Каори + Марина + Диада] Каори: ХН + Ленская: ХН + Марина: ХН + Диада",
		"[03. Каори + Марина БЕЗ Диады (Джефф)] Каори: ХН + Ленская: ХН + Марина: ХН + Джефф")

	_compare_two("Каори + Доцева: С Диадой vs Джефф (Без Диады)",
		"[02. Каори + Доцева + Диада] Каори: ХН + Ленская: ХН + Доцева: ХН + Диада",
		"[04. Каори + Доцева БЕЗ Диады (Джефф)] Каори: ХН + Ленская: ХН + Доцева: ХН + Джефф")

	_compare_two("Каори + Марина: С Диадой vs Пусенков (Без Диады, 4 ХН)",
		"[01. Каори + Марина + Диада] Каори: ХН + Ленская: ХН + Марина: ХН + Диада",
		"[05. Каори + Марина БЕЗ Диады (Пусенков)] Каори: ХН + Ленская: ХН + Марина: ХН + Пусенков: ХН")

	_compare_two("Каори + Доцева: С Диадой vs Пусенков (Без Диады, 4 ХН)",
		"[02. Каори + Доцева + Диада] Каори: ХН + Ленская: ХН + Доцева: ХН + Диада",
		"[06. Каори + Доцева БЕЗ Диады (Пусенков)] Каори: ХН + Ленская: ХН + Доцева: ХН + Пусенков: ХН")

	_compare_two("Пусенков + Милена + Марина: С Диадой vs Джефф (Без Диады)",
		"[07. Пусенков + Милена + Марина + Диада] Пусенков: ХН + Милена + Марина: ХН + Диада",
		"[09. Пусенков + Милена + Марина БЕЗ Диады (Джефф)] Пусенков: ХН + Милена + Марина: ХН + Джефф")

	_compare_two("Пусенков + Милена + Доцева: С Диадой vs Джефф (Без Диады)",
		"[08. Пусенков + Милена + Доцева + Диада] Пусенков: ХН + Милена + Доцева: ХН + Диада",
		"[10. Пусенков + Милена + Доцева БЕЗ Диады (Джефф)] Пусенков: ХН + Милена + Доцева: ХН + Джефф")

	_compare_two("Пусенков + Милена + Марина: С Диадой vs Каори (Без Диады)",
		"[07. Пусенков + Милена + Марина + Диада] Пусенков: ХН + Милена + Марина: ХН + Диада",
		"[11. Пусенков + Милена + Марина БЕЗ Диады (Каори)] Пусенков: ХН + Милена + Марина: ХН + Каори: ХН")

	_compare_two("Пусенков + Милена + Доцева: С Диадой vs Каори (Без Диады)",
		"[08. Пусенков + Милена + Доцева + Диада] Пусенков: ХН + Милена + Доцева: ХН + Диада",
		"[12. Пусенков + Милена + Доцева БЕЗ Диады (Каори)] Пусенков: ХН + Милена + Доцева: ХН + Каори: ХН")

func _find_squad(name_part: String) -> Dictionary:
	for r in results:
		if name_part in r["name"]:
			return r
	return {}

func _compare_two(title: String, name_a: String, name_b: String) -> void:
	var squad_a := _find_squad(name_a)
	var squad_b := _find_squad(name_b)
	if squad_a.is_empty() or squad_b.is_empty():
		return

	var dmg_a: float = squad_a["total_damage"]
	var dmg_b: float = squad_b["total_damage"]
	var diff := dmg_a - dmg_b
	var pct := (diff / dmg_b * 100.0) if dmg_b > 0.0 else 0.0

	var winner_str := ""
	if diff > 0:
		winner_str = "▲ Преимущество А: +%d (+%.1f%%)" % [int(diff), pct]
	elif diff < 0:
		winner_str = "▼ Преимущество B: +%d (+%.1f%%)" % [int(-diff), -pct]
	else:
		winner_str = "= Равный результат"

	print("• %s:" % title)
	print("   A: %d урона (AV: %.1f) | B: %d урона (AV: %.1f) -> %s\n" % [
		int(dmg_a), squad_a["final_av"], int(dmg_b), squad_b["final_av"], winner_str
	])
