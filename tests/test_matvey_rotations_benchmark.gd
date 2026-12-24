extends Node

const BattleManager = preload("res://scripts/combat/battle_manager.gd")
const AutoBattleAI = preload("res://scripts/combat/auto_battle/auto_battle_ai.gd")

const BENCHMARK_TURNS: int = 20
const BENCHMARK_SEED: int = 133742

var current_bm: BattleManager = null

func _ready() -> void:
	Engine.time_scale = 100.0
	print("================================================================================")
	print("   ТЕСТ РОТАЦИЙ МАТВЕЯ: ХН (Матвей ХН + Доцева ХН + Марина ХН + Диада)")
	print("   E0S0, %d ходов союзников, 100%% крит, Пров: Матвей" % BENCHMARK_TURNS)
	print("================================================================================\n")

	var strategies: Array[Dictionary] = [
		{"id": "always_rimes", "name": "1. Всегда Раймс (Ульта=Раймс AoE, Заряд=Раймс 420%)"},
		{"id": "always_hikari", "name": "2. Всегда Хикари (Ульта=Олимп, Заряд=Тучи прочь)"},
		{"id": "rimes_swap_ult_hikari", "name": "3. Раймс + свитч E->Ульта(Олимп)->E обратно в Раймса"},
		{"id": "rimes_hikari_charge", "name": "4. Раймс + свитч в Хикари под Ульту(Олимп) И под Заряд >=65%"},
		{"id": "hikari_ult_rimes_aoe", "name": "5. Хикари + свитч E->Ульта(Раймс AoE)->E обратно в Хикари"},
		{"id": "hikari_burn_then_rimes", "name": "6. Хикари (Ульта=Олимп + Выжигание), пока горит -> Раймс"},
	]

	print("--- СЦЕНАРИЙ A: 1 ТОЛСТЫЙ БОСС (20M HP, 1200 DEF) ---")
	var res_single: Array[Dictionary] = []
	for st in strategies:
		res_single.append(await run_scenario(st, "single"))
	res_single.sort_custom(func(a, b): return float(a["dpav"]) > float(b["dpav"]))
	print("\n  [ИТОГ: 1 ТОЛСТЫЙ БОСС — ПО DpAV]")
	for i in range(res_single.size()):
		var r := res_single[i]
		print("   #%d %-60s | DpAV: %5.0f | Урон: %7d | AV: %5.1f | %s" % [i + 1, r["name"], r["dpav"], int(r["dmg"]), r["av"], r["bd"]])

	print("\n--- СЦЕНАРИЙ B: 4 СРЕДНИХ ПРОТИВНИКА (по 2M HP, 1200 DEF) ---")
	var res_multi: Array[Dictionary] = []
	for st in strategies:
		res_multi.append(await run_scenario(st, "multi"))
	res_multi.sort_custom(func(a, b): return float(a["dpav"]) > float(b["dpav"]))
	print("\n  [ИТОГ: 4 СРЕДНИХ ПРОТИВНИКА — ПО DpAV]")
	for i in range(res_multi.size()):
		var r := res_multi[i]
		print("   #%d %-60s | DpAV: %5.0f | Урон: %7d | AV: %5.1f | %s" % [i + 1, r["name"], r["dpav"], int(r["dmg"]), r["av"], r["bd"]])

	get_tree().quit(0)

func _on_ult_targeting_requested(unit: CombatUnit) -> void:
	if current_bm == null:
		return
	var tgt := AutoBattleAI.pick_ultimate_target(unit, current_bm)
	if tgt == null:
		var liv := current_bm.get_living_enemies()
		tgt = liv[0] if not liv.is_empty() else null
	unit.set_meta("ult_target", tgt)
	current_bm.remove_meta("is_selecting_ult_target")

func _any_enemy_has_burn(bm: BattleManager) -> bool:
	for e in bm.get_living_enemies():
		if int(e.get_meta("hikari_burn_turns", 0)) > 0:
			return true
	return false

func _desired_ult_form(strat_id: String) -> String:
	if strat_id in ["always_rimes", "hikari_ult_rimes_aoe"]:
		return "rimes"
	return "hikari"

func _desired_active_form(matvey: CombatUnit, strat_id: String, bm: BattleManager) -> String:
	var charge: float = float(matvey.get_meta("memosprite_charge", 0.0))
	match strat_id:
		"always_rimes", "rimes_swap_ult_hikari":
			return "rimes"
		"always_hikari", "hikari_ult_rimes_aoe":
			return "hikari"
		"rimes_hikari_charge":
			return "hikari" if charge >= 65.0 else "rimes"
		"hikari_burn_then_rimes":
			return "rimes" if _any_enemy_has_burn(bm) else "hikari"
	return "rimes"

func _should_matvey_cast_ult_off_turn(matvey: CombatUnit, strat_id: String) -> bool:
	if not bool(matvey.get_meta("memosprites_summoned", false)):
		return true
	var active: String = String(matvey.get_meta("active_memosprite", "rimes"))
	return active == _desired_ult_form(strat_id)

func run_scenario(strat: Dictionary, mode: String) -> Dictionary:
	TeamConfig.reset()
	TeamConfig.is_test_mode_battle = true
	TeamConfig.battle_mode = "test_env"
	if mode == "single":
		TeamConfig.test_submode = "boss"
		TeamConfig.enemy_members = [{"id": "test_boss", "hp": 20000000.0, "def": 1200.0}]
	else:
		TeamConfig.test_submode = "boss"
		TeamConfig.enemy_members = [
			{"id": "test_elite", "hp": 2000000.0, "def": 1200.0},
			{"id": "test_elite", "hp": 2000000.0, "def": 1200.0},
			{"id": "test_elite", "hp": 2000000.0, "def": 1200.0},
			{"id": "test_elite", "hp": 2000000.0, "def": 1200.0},
		]

	var team: Array = [
		{"id": "matvey_sky_guardian", "eidolon": 0},
		{"id": "dotseva_sky_guardian", "eidolon": 0},
		{"id": "marina_sky_guardian", "eidolon": 0},
		{"id": "dyad", "eidolon": 0},
	]

	var bm := BattleManager.new()
	add_child(bm)
	current_bm = bm
	bm.ult_targeting_requested.connect(_on_ult_targeting_requested)

	seed(BENCHMARK_SEED)
	bm.start_battle(team, "matvey_sky_guardian")
	bm.set_chosen_star_guide("matvey_sky_guardian")

	var strat_id: String = strat["id"]
	var turns: int = 0
	var safety: int = 0

	while turns < BENCHMARK_TURNS and safety < 2500:
		await get_tree().process_frame
		safety += 1
		var liv_e := bm.get_living_enemies()
		if liv_e.is_empty():
			break

		var queued := false
		for ally in bm.allies:
			if ally != null and ally.is_alive() and ally.energy >= ally.max_energy and not bool(ally.get_meta("is_casting_ultimate", false)):
				var ok_ult := _should_matvey_cast_ult_off_turn(ally, strat_id) if ally.id == "matvey_sky_guardian" else AutoBattleAI.should_cast_ultimate(ally, bm)
				if ok_ult:
					var ut := AutoBattleAI.pick_ultimate_target(ally, bm)
					if ut == null: ut = liv_e[0]
					ally.set_meta("ult_target", ut)
					bm.queue_ultimate(ally)
					queued = true
		if queued:
			var uw := 0
			while bm._is_processing_ult_queue and uw < 60:
				await get_tree().process_frame
				uw += 1

		if bm.can_player_act():
			var unit := bm.current_unit
			if unit == null or not unit.is_alive():
				bm._waiting_for_player = false
				continue
			if unit is Memosprite:
				if unit.has_meta("ego_ready_for_reality"):
					var et := AutoBattleAI.pick_ego_reality_target(unit as Memosprite, bm)
					bm.player_memosprite_reality(unit, et if et != null else liv_e[0])
				elif unit.owner != null and unit.owner.id == "matvey_sky_guardian" and bool(unit.get_meta("special_skill_ready", false)):
					if unit.id in ["rimes_memosprite", "rimes"] or unit.display_name == "Раймс":
						var rt := AutoBattleAI.pick_rimes_special_target(unit as Memosprite, bm)
						bm.player_matvey_memosprite_special(unit as Memosprite, rt if rt != null else liv_e[0])
					else:
						var ht := AutoBattleAI.pick_hikari_clouds_away_target(unit as Memosprite, bm)
						bm.player_matvey_memosprite_special(unit as Memosprite, ht if ht != null else unit.owner)
				else:
					bm._waiting_for_player = false
			elif unit.is_ally:
				turns += 1
				if unit.id == "matvey_sky_guardian":
					# 1. Если ульта готова и нужна другая форма — свитч E -> Ульта -> обратно!
					if bool(unit.get_meta("memosprites_summoned", false)) and unit.energy >= unit.max_energy:
						var want_ult := _desired_ult_form(strat_id)
						if String(unit.get_meta("active_memosprite", "rimes")) != want_ult:
							bm.player_skill_e(liv_e[0])
						var ut2 := AutoBattleAI.pick_ultimate_target(unit, bm)
						if ut2 == null: ut2 = liv_e[0]
						unit.set_meta("ult_target", ut2)
						bm.queue_ultimate(unit)
						var uw2 := 0
						while bm._is_processing_ult_queue and uw2 < 60:
							await get_tree().process_frame
							uw2 += 1
					# 2. Переключаемся в целевую активную форму перед своим действием
					if bool(unit.get_meta("memosprites_summoned", false)) and bm.can_player_act() and bm.current_unit == unit:
						var want_form := _desired_active_form(unit, strat_id, bm)
						if String(unit.get_meta("active_memosprite", "rimes")) != want_form:
							bm.player_skill_e(liv_e[0])
					# 3. Действие Матвея (Усиленный Q / Q / Базовая)
					if bm.can_player_act() and bm.current_unit == unit:
						liv_e = bm.get_living_enemies()
						if not liv_e.is_empty():
							var tgt := AutoBattleAI.pick_best_enemy(unit, bm, "blast_center")
							if tgt == null: tgt = liv_e[0]
							if bool(unit.get_meta("enhanced_skill_q_ready", false)) or bm.skill_points >= 1:
								bm.player_skill(tgt)
							else:
								bm.player_basic_attack(tgt)
				else:
					var dec := AutoBattleAI.decide_turn_action(unit, bm)
					var tgt := dec.get("target", liv_e[0]) as CombatUnit
					if tgt == null: tgt = liv_e[0]
					match String(dec.get("action", "basic")):
						"skill": bm.player_skill(tgt)
						"skill_e": bm.player_skill_e(tgt)
						"enhanced_basic": bm.player_enhanced_basic(tgt)
						_: bm.player_basic_attack(tgt)
				if bm.can_player_act() and unit.is_alive() and not bm.get_living_enemies().is_empty():
					bm.player_basic_attack(bm.get_living_enemies()[0])

	var total_dmg: float = 0.0
	for cid in bm.damage_tracker:
		total_dmg += float(bm.damage_tracker[cid])
	var av: float = maxf(1.0, bm.accumulated_av)
	var dpav: float = total_dmg / av

	var m_dmg := int(float(bm.damage_tracker.get("matvey_sky_guardian", 0.0)))
	var d_dmg := int(float(bm.damage_tracker.get("dotseva_sky_guardian", 0.0)))
	var ma_dmg := int(float(bm.damage_tracker.get("marina_sky_guardian", 0.0)))
	var dy_dmg := int(float(bm.damage_tracker.get("dyad", 0.0)))
	var bd := "Мат:%dk Доц:%dk Мар:%dk Диа:%dk" % [m_dmg / 1000, d_dmg / 1000, ma_dmg / 1000, dy_dmg / 1000]

	if bm.ult_targeting_requested.is_connected(_on_ult_targeting_requested):
		bm.ult_targeting_requested.disconnect(_on_ult_targeting_requested)
	current_bm = null
	bm.queue_free()
	await get_tree().process_frame

	print("  ✓ %-60s | Урон: %7d | AV: %5.1f | DpAV: %5.0f | %s" % [strat["name"], int(total_dmg), av, dpav, bd])
	return {"name": strat["name"], "dmg": total_dmg, "av": av, "dpav": dpav, "bd": bd}
