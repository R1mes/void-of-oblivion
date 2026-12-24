extends Node

const BattleManager = preload("res://scripts/combat/battle_manager.gd")
const AutoBattleAI = preload("res://scripts/combat/auto_battle/auto_battle_ai.gd")

const MAX_TURNS: int = 80
const BENCHMARK_SEED: int = 133742

var results: Array[Dictionary] = []
var current_bm: BattleManager = null

func _ready() -> void:
	Engine.time_scale = 100.0
	print("==============================================================================")
	print("   ТЕСТ БАЛАНСА БОССА «ИСКАЖЕНИЕ» (P1: 440k HP / 1350 DEF, P2: 580k HP / 1550 DEF)")
	print("   Разные отряды (E0S0, 100%% крит, до победы или лимита %d ходов)" % MAX_TURNS)
	print("==============================================================================\n")

	await run_all()
	print_summary()
	get_tree().quit(0)

func run_all() -> void:
	var squads: Array[Dictionary] = [
		{
			"name": "Сицир + Михаил + Катарина + Доцева: БС (Сигн. Небытие)",
			"guide": "",
			"team": [
				{"id": "sicir", "eidolon": 0},
				{"id": "mikhail", "eidolon": 0},
				{"id": "katarina", "eidolon": 0},
				{"id": "dotseva_crimson_tears", "eidolon": 0},
			]
		},
		{
			"name": "Сицир + Михаил + Сангиния + Джефф (Гиперкерри Сицир)",
			"guide": "",
			"team": [
				{"id": "sicir", "eidolon": 0},
				{"id": "mikhail", "eidolon": 0},
				{"id": "sanguinia", "eidolon": 0},
				{"id": "jeff", "eidolon": 0},
			]
		},
		{
			"name": "Сара: ПВ + Сицир + Михаил + Доцева: БС (Предвестники)",
			"guide": "",
			"team": [
				{"id": "sara_harbinger", "eidolon": 0},
				{"id": "sicir", "eidolon": 0},
				{"id": "mikhail", "eidolon": 0},
				{"id": "dotseva_crimson_tears", "eidolon": 0},
			]
		},
		{
			"name": "Матвей: ХН + Доцева: ХН + Марина: ХН + Диада (Топ ХН)",
			"guide": "matvey_sky_guardian",
			"team": [
				{"id": "matvey_sky_guardian", "eidolon": 0},
				{"id": "dotseva_sky_guardian", "eidolon": 0},
				{"id": "marina_sky_guardian", "eidolon": 0},
				{"id": "dyad", "eidolon": 0},
			]
		},
		{
			"name": "Раймс: Восхождение + Пусенков: ХН + Марина: ХН + Диада",
			"guide": "marina_sky_guardian",
			"team": [
				{"id": "rimes_ascension", "eidolon": 0},
				{"id": "pusenkov_sky_guardian", "eidolon": 0},
				{"id": "marina_sky_guardian", "eidolon": 0},
				{"id": "dyad", "eidolon": 0},
			]
		},
		{
			"name": "Каори: ХН + Ленская: ХН + Марина: ХН + Диада (Пробитие)",
			"guide": "lenskaya_sky_guardian",
			"team": [
				{"id": "kaori_sky_guardian", "eidolon": 0},
				{"id": "lenskaya_sky_guardian", "eidolon": 0},
				{"id": "marina_sky_guardian", "eidolon": 0},
				{"id": "dyad", "eidolon": 0},
			]
		},
		{
			"name": "Катарина + Доцева: БС + Валраморс + Джефф (Классик DoT)",
			"guide": "",
			"team": [
				{"id": "katarina", "eidolon": 0},
				{"id": "dotseva_crimson_tears", "eidolon": 0},
				{"id": "valramors", "eidolon": 0},
				{"id": "jeff", "eidolon": 0},
			]
		},
	]
	for sq in squads:
		results.append(await run_single(sq))

func _on_ult_targeting_requested(unit: CombatUnit) -> void:
	if current_bm == null:
		return
	var target: CombatUnit = AutoBattleAI.pick_ultimate_target(unit, current_bm)
	if target == null:
		var living := current_bm.get_living_enemies()
		target = living[0] if not living.is_empty() else null
	unit.set_meta("ult_target", target)
	current_bm.remove_meta("is_selecting_ult_target")

func _execute_turn(unit: CombatUnit, bm: BattleManager) -> void:
	var sub := 0
	while bm.can_player_act() and bm.current_unit == unit and unit.is_alive() and sub < 6:
		sub += 1
		var living := bm.get_living_enemies()
		if living.is_empty():
			return
		var fallback_e: CombatUnit = living[0]
		var decision: Dictionary = AutoBattleAI.decide_turn_action(unit, bm)
		if bool(decision.get("pre_skill_e", false)):
			bm.player_skill_e(fallback_e)
		var act: String = String(decision.get("action", "basic"))
		var tgt: CombatUnit = decision.get("target", fallback_e) as CombatUnit
		if tgt == null or (not tgt.is_ally and not tgt.is_alive()):
			tgt = fallback_e
		match act:
			"skill": bm.player_skill(tgt)
			"skill_e": bm.player_skill_e(tgt)
			"enhanced_basic": bm.player_enhanced_basic(tgt)
			_: bm.player_basic_attack(tgt)
		if not bool(decision.get("free_action", false)):
			if bm.can_player_act() and bm.current_unit == unit and unit.is_alive():
				bm.player_basic_attack(fallback_e)
			break

func run_single(sq: Dictionary) -> Dictionary:
	TeamConfig.reset()
	TeamConfig.is_test_mode_battle = true
	TeamConfig.battle_mode = "test_env"
	TeamConfig.enemy_members = [{"id": "distortion_boss"}]

	var bm := BattleManager.new()
	add_child(bm)
	current_bm = bm
	bm.ult_targeting_requested.connect(_on_ult_targeting_requested)

	seed(BENCHMARK_SEED)
	bm.start_battle(sq["team"], sq["team"][0].id)
	if not String(sq.get("guide", "")).is_empty():
		bm.set_chosen_star_guide(String(sq["guide"]))

	var turns: int = 0
	var safety: int = 0
	var outcome: String = "ТАЙМАУТ"
	var p2_reached: bool = false
	var synthesis_shatters: int = 0
	var prev_syn_active: bool = false

	while turns < MAX_TURNS and safety < 4000:
		await get_tree().process_frame
		safety += 1

		var living_e := bm.get_living_enemies()
		if living_e.is_empty():
			outcome = "ПОБЕДА"
			break
		var living_a := bm.get_living_allies()
		if living_a.is_empty():
			outcome = "ПОРАЖЕНИЕ"
			break

		var boss: CombatUnit = null
		for e in bm.enemies:
			if e != null and e.id == "distortion_boss":
				boss = e
				break
		if boss != null:
			if int(boss.get_meta("phase", 1)) >= 2:
				p2_reached = true
			var syn_now: bool = int(boss.get_meta("distortion_synthesis_stacks", 0)) > 0
			if prev_syn_active and not syn_now and int(boss.get_meta("distortion_breached_turns", 0)) > 0:
				synthesis_shatters += 1
			prev_syn_active = syn_now

		var queued_any := false
		for ally in bm.allies:
			if ally != null and ally.is_alive() and ally.energy >= ally.max_energy and not bool(ally.get_meta("is_casting_ultimate", false)):
				if AutoBattleAI.should_cast_ultimate(ally, bm):
					var ut := AutoBattleAI.pick_ultimate_target(ally, bm)
					if ut == null:
						ut = living_e[0]
					ally.set_meta("ult_target", ut)
					bm.queue_ultimate(ally)
					queued_any = true
		if queued_any:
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
					bm.player_memosprite_reality(unit, et if et != null else living_e[0])
				elif unit.owner != null and unit.owner.id == "matvey_sky_guardian" and bool(unit.get_meta("special_skill_ready", false)):
					if unit.id in ["rimes_memosprite", "rimes"] or unit.display_name == "Раймс":
						var rt := AutoBattleAI.pick_rimes_special_target(unit as Memosprite, bm)
						bm.player_matvey_memosprite_special(unit as Memosprite, rt if rt != null else living_e[0])
					else:
						var ht := AutoBattleAI.pick_hikari_clouds_away_target(unit as Memosprite, bm)
						bm.player_matvey_memosprite_special(unit as Memosprite, ht if ht != null else unit.owner)
				else:
					bm._waiting_for_player = false
			elif unit.is_ally:
				turns += 1
				_execute_turn(unit, bm)

	var total_dmg: float = 0.0
	for cid in bm.damage_tracker:
		total_dmg += float(bm.damage_tracker[cid])
	var av: float = maxf(1.0, bm.accumulated_av)
	var boss_hp_left: int = 0
	var boss_phase: int = 1
	for e in bm.enemies:
		if e != null and e.id == "distortion_boss":
			boss_hp_left = int(maxf(0.0, e.stats.hp))
			boss_phase = int(e.get_meta("phase", 1))

	if bm.ult_targeting_requested.is_connected(_on_ult_targeting_requested):
		bm.ult_targeting_requested.disconnect(_on_ult_targeting_requested)
	current_bm = null
	bm.queue_free()
	await get_tree().process_frame

	print("  %-56s | %-9s | Ход:%2d | AV:%6.1f | Взр.синт:%d | Ф%d ХП:%7d" % [
		sq["name"], outcome, turns, av, synthesis_shatters, boss_phase, boss_hp_left
	])
	return {
		"name": sq["name"],
		"outcome": outcome,
		"turns": turns,
		"av": av,
		"shatters": synthesis_shatters,
		"boss_phase": boss_phase,
		"boss_hp_left": boss_hp_left,
		"total_damage": total_dmg,
	}

func print_summary() -> void:
	print("\n==============================================================================")
	print("   ИТОГИ ПРОТИВ БОССА «ИСКАЖЕНИЕ» (СОРТИРОВКА: ПОБЕДЫ ПО AV)")
	print("==============================================================================")
	results.sort_custom(func(a, b):
		var a_win: int = 0 if a["outcome"] == "ПОБЕДА" else 1
		var b_win: int = 0 if b["outcome"] == "ПОБЕДА" else 1
		if a_win != b_win:
			return a_win < b_win
		return float(a["av"]) < float(b["av"])
	)
	for i in range(results.size()):
		var r: Dictionary = results[i]
		print("  #%d %-56s | %-9s | %2d ход. | AV: %6.1f | Взрывов щита: %d" % [
			i + 1, r["name"], r["outcome"], int(r["turns"]), float(r["av"]), int(r["shatters"])
		])
