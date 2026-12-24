extends Node

const BattleManager = preload("res://scripts/combat/battle_manager.gd")
const AutoBattleAI = preload("res://scripts/combat/auto_battle/auto_battle_ai.gd")
const SicirAbilities = preload("res://scripts/characters/sicir.gd")
const MikhailAbilities = preload("res://scripts/characters/mikhail.gd")

const BENCHMARK_TURNS: int = 40
const BENCHMARK_SEED: int = 133742

var results: Array[Dictionary] = []
var current_bm: BattleManager = null

func _ready() -> void:
	Engine.time_scale = 100.0
	print("==============================================================================")
	print("   ГЛУБОКИЙ БЕНЧМАРК: САРА • ПРЕДВЕСТНИЦА ВОЙНЫ (ПРАВИЛЬНАЯ РОТАЦИЯ СИЦИР/САРЫ)")
	print("   E0S0, 20 ходов союзников, TestBoss 20M HP / 1200 DEF, 100%% крит")
	print("==============================================================================\n")

	await run_benchmarks()
	print_summary()
	get_tree().quit(0)

func run_benchmarks() -> void:
	var squads: Array[Dictionary] = [
		{
			"name": "Сара: ПВ + Сицир + Михаил + Диада (ИСПР. ротация)",
			"guide": "",
			"team": [
				{"id": "sara_harbinger", "eidolon": 0},
				{"id": "sicir", "eidolon": 0},
				{"id": "mikhail", "eidolon": 0},
				{"id": "dyad", "eidolon": 0},
			]
		},
		{
			"name": "Сара: ПВ + Сицир + Михаил + Джефф (ИСПР. ротация)",
			"guide": "",
			"team": [
				{"id": "sara_harbinger", "eidolon": 0},
				{"id": "sicir", "eidolon": 0},
				{"id": "mikhail", "eidolon": 0},
				{"id": "jeff", "eidolon": 0},
			]
		},
		{
			"name": "Сара: ПВ + Сицир + Михаил + Доцева: БС (ИСПР. ротация)",
			"guide": "",
			"team": [
				{"id": "sara_harbinger", "eidolon": 0},
				{"id": "sicir", "eidolon": 0},
				{"id": "mikhail", "eidolon": 0},
				{"id": "dotseva_crimson_tears", "eidolon": 0},
			]
		},
		{
			"name": "Сара: ПВ + Сицир + Михаил + Сангиния (ИСПР. ротация)",
			"guide": "",
			"team": [
				{"id": "sara_harbinger", "eidolon": 0},
				{"id": "sicir", "eidolon": 0},
				{"id": "mikhail", "eidolon": 0},
				{"id": "sanguinia", "eidolon": 0},
			]
		},
		{
			"name": "Сара: ПВ + Сицир + Михаил + Марина: ХН (ИСПР. ротация)",
			"guide": "marina_sky_guardian",
			"team": [
				{"id": "sara_harbinger", "eidolon": 0},
				{"id": "sicir", "eidolon": 0},
				{"id": "mikhail", "eidolon": 0},
				{"id": "marina_sky_guardian", "eidolon": 0},
			]
		},
		{
			"name": "Сара: ПВ + Сицир + Катарина + Доцева: БС (DoT-ядро)",
			"guide": "",
			"team": [
				{"id": "sara_harbinger", "eidolon": 0},
				{"id": "sicir", "eidolon": 0},
				{"id": "katarina", "eidolon": 0},
				{"id": "dotseva_crimson_tears", "eidolon": 0},
			]
		},
		{
			"name": "Сара: ПВ + Марина: ХН + Доцева: БС + Диада (ХН-коляска)",
			"guide": "marina_sky_guardian",
			"team": [
				{"id": "sara_harbinger", "eidolon": 0},
				{"id": "marina_sky_guardian", "eidolon": 0},
				{"id": "dotseva_crimson_tears", "eidolon": 0},
				{"id": "dyad", "eidolon": 0},
			]
		},
		# === СРАВНЕНИЕ: КАТАРИНА ВМЕСТО САРЫ: ПВ ===
		{
			"name": "Катарина + Сицир + Михаил + Диада",
			"guide": "",
			"team": [
				{"id": "katarina", "eidolon": 0},
				{"id": "sicir", "eidolon": 0},
				{"id": "mikhail", "eidolon": 0},
				{"id": "dyad", "eidolon": 0},
			]
		},
		{
			"name": "Катарина + Сицир + Михаил + Марина: ХН",
			"guide": "marina_sky_guardian",
			"team": [
				{"id": "katarina", "eidolon": 0},
				{"id": "sicir", "eidolon": 0},
				{"id": "mikhail", "eidolon": 0},
				{"id": "marina_sky_guardian", "eidolon": 0},
			]
		},
		{
			"name": "Катарина + Сицир + Михаил + Доцева: БС",
			"guide": "",
			"team": [
				{"id": "katarina", "eidolon": 0},
				{"id": "sicir", "eidolon": 0},
				{"id": "mikhail", "eidolon": 0},
				{"id": "dotseva_crimson_tears", "eidolon": 0},
			]
		},
		{
			"name": "Катарина + Сицир + Михаил + Джефф",
			"guide": "",
			"team": [
				{"id": "katarina", "eidolon": 0},
				{"id": "sicir", "eidolon": 0},
				{"id": "mikhail", "eidolon": 0},
				{"id": "jeff", "eidolon": 0},
			]
		},
		# === СРАВНЕНИЕ: ДОЦЕВА: БС ВМЕСТО САРЫ: ПВ ===
		{
			"name": "Доцева: БС + Сицир + Михаил + Диада",
			"guide": "",
			"team": [
				{"id": "dotseva_crimson_tears", "eidolon": 0},
				{"id": "sicir", "eidolon": 0},
				{"id": "mikhail", "eidolon": 0},
				{"id": "dyad", "eidolon": 0},
			]
		},
		{
			"name": "Доцева: БС + Сицир + Михаил + Марина: ХН",
			"guide": "marina_sky_guardian",
			"team": [
				{"id": "dotseva_crimson_tears", "eidolon": 0},
				{"id": "sicir", "eidolon": 0},
				{"id": "mikhail", "eidolon": 0},
				{"id": "marina_sky_guardian", "eidolon": 0},
			]
		},
		{
			"name": "Доцева: БС + Сицир + Михаил + Джефф",
			"guide": "",
			"team": [
				{"id": "dotseva_crimson_tears", "eidolon": 0},
				{"id": "sicir", "eidolon": 0},
				{"id": "mikhail", "eidolon": 0},
				{"id": "jeff", "eidolon": 0},
			]
		},
	]

	for sq in squads:
		results.append(await run_single_squad(sq))

func _on_ult_targeting_requested(unit: CombatUnit) -> void:
	if current_bm == null:
		return
	var target: CombatUnit = AutoBattleAI.pick_ultimate_target(unit, current_bm)
	if target == null and not current_bm.enemies.is_empty():
		target = current_bm.enemies[0]
	unit.set_meta("ult_target", target)
	current_bm.remove_meta("is_selecting_ult_target")

func _execute_turn_properly(unit: CombatUnit, boss: CombatUnit, bm: BattleManager) -> void:
	# Обрабатываем возможные свободные действия (например, Q Сицир не тратит ход!)
	var sub_steps := 0
	while bm.can_player_act() and bm.current_unit == unit and unit.is_alive() and sub_steps < 6:
		sub_steps += 1
		var decision: Dictionary = AutoBattleAI.decide_turn_action(unit, bm)
		if bool(decision.get("pre_skill_e", false)):
			bm.player_skill_e(boss)
		var act: String = String(decision.get("action", "basic"))
		var tgt: CombatUnit = decision.get("target", boss) as CombatUnit
		if tgt == null:
			tgt = boss
		match act:
			"skill":
				bm.player_skill(tgt)
			"skill_e":
				bm.player_skill_e(tgt)
			"enhanced_basic":
				bm.player_enhanced_basic(tgt)
			_:
				bm.player_basic_attack(tgt)
		# Если это было НЕ свободное действие и ход всё равно не закончился — выходим фоллбэком
		if not bool(decision.get("free_action", false)):
			if bm.can_player_act() and bm.current_unit == unit and unit.is_alive():
				bm.player_basic_attack(boss)
			break

func run_single_squad(sq: Dictionary) -> Dictionary:
	var squad_name: String = sq["name"]
	var team: Array = sq["team"]
	var guide: String = String(sq.get("guide", ""))

	TeamConfig.reset()
	TeamConfig.is_test_mode_battle = true
	TeamConfig.battle_mode = "test_env"
	TeamConfig.test_submode = "boss"
	TeamConfig.test_boss_hp = 20000000.0
	TeamConfig.enemy_members = [{"id": "test_boss", "hp": 20000000.0, "def": 1200.0}]

	var bm := BattleManager.new()
	add_child(bm)
	current_bm = bm
	bm.ult_targeting_requested.connect(_on_ult_targeting_requested)

	seed(BENCHMARK_SEED)
	bm.start_battle(team, team[0].id)
	if not guide.is_empty():
		bm.set_chosen_star_guide(guide)

	var total_turns: int = 0
	var ults_cast: int = 0
	var safety: int = 0

	while total_turns < BENCHMARK_TURNS and safety < 2500:
		await get_tree().process_frame
		safety += 1

		var boss: CombatUnit = bm.enemies[0] if not bm.enemies.is_empty() else null
		if boss == null or not boss.is_alive():
			break

		var queued_any := false
		for ally in bm.allies:
			if ally != null and ally.is_alive() and ally.energy >= ally.max_energy and not bool(ally.get_meta("is_casting_ultimate", false)):
				if AutoBattleAI.should_cast_ultimate(ally, bm):
					var ut := AutoBattleAI.pick_ultimate_target(ally, bm)
					if ut == null:
						ut = boss
					ally.set_meta("ult_target", ut)
					bm.queue_ultimate(ally)
					ults_cast += 1
					queued_any = true

		if queued_any:
			var ult_wait := 0
			while bm._is_processing_ult_queue and ult_wait < 60:
				await get_tree().process_frame
				ult_wait += 1

		if bm.can_player_act():
			var unit := bm.current_unit
			if unit == null or not unit.is_alive():
				bm._waiting_for_player = false
				continue
			if unit is Memosprite:
				if unit.has_meta("ego_ready_for_reality"):
					var et := AutoBattleAI.pick_ego_reality_target(unit as Memosprite, bm)
					bm.player_memosprite_reality(unit, et if et != null else boss)
				else:
					bm._waiting_for_player = false
			elif unit.is_ally:
				total_turns += 1
				_execute_turn_properly(unit, boss, bm)

	var total_dmg: float = 0.0
	var breakdown: Array[String] = []
	for cid in bm.damage_tracker:
		var d: float = float(bm.damage_tracker[cid])
		total_dmg += d
		breakdown.append("%s:%d" % [cid, int(d)])
	var av: float = maxf(1.0, bm.accumulated_av)
	var dpav: float = total_dmg / av

	if bm.ult_targeting_requested.is_connected(_on_ult_targeting_requested):
		bm.ult_targeting_requested.disconnect(_on_ult_targeting_requested)
	current_bm = null
	bm.queue_free()
	await get_tree().process_frame

	print("  ✓ %-58s | Урон: %8d | AV: %5.1f | DpAV: %5.0f | Ульт: %2d" % [squad_name, int(total_dmg), av, dpav, ults_cast])
	print("      Разбивка: %s" % ", ".join(breakdown))
	return {
		"name": squad_name,
		"total_damage": total_dmg,
		"final_av": av,
		"dpav": dpav,
		"ults": ults_cast,
		"breakdown": ", ".join(breakdown),
	}

func print_summary() -> void:
	print("\n==============================================================================")
	print("   ИТОГИ ПО САРЕ • ПРЕДВЕСТНИЦЕ ВОЙНЫ (ПО DpAV)")
	print("==============================================================================")
	results.sort_custom(func(a, b): return float(a["dpav"]) > float(b["dpav"]))
	for i in range(results.size()):
		var r: Dictionary = results[i]
		print("  #%d %-58s | DpAV: %5.0f | Урон: %8d | AV: %5.1f | Ульт: %2d" % [
			i + 1, r["name"], float(r["dpav"]), int(r["total_damage"]), float(r["final_av"]), int(r["ults"])
		])
