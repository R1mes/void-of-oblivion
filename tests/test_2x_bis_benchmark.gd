extends Node

const BattleManager = preload("res://scripts/combat/battle_manager.gd")
const AutoBattleAI = preload("res://scripts/combat/auto_battle/auto_battle_ai.gd")

const BENCHMARK_TURNS: int = 20
const BENCHMARK_SEED: int = 133742

var results: Array[Dictionary] = []
var current_bm: BattleManager = null

func _ready() -> void:
	Engine.time_scale = 100.0
	print("==========================================================================")
	print("   БЕНЧМАРК 2.x БИС-ОТРЯДОВ (E0S0, 20 ХОДОВ, TestBoss 20M HP, 1200 DEF)")
	print("   Условия: AutoBattleAI, 100%% крит (Test Mode), Сид RNG %d" % BENCHMARK_SEED)
	print("==========================================================================\n")

	await run_benchmarks()
	print_summary_report()
	get_tree().quit(0)

func run_benchmarks() -> void:
	var squads: Array[Dictionary] = [
		# === 1. РАЙМС • ВОСХОЖДЕНИЕ ===
		{
			"group": "Раймс • Восхождение",
			"name": "[★] Раймс: Восхождение + Вельзевул + Марина: ХН + Джефф",
			"guide": "marina_sky_guardian",
			"team": [
				{"id": "rimes_ascension", "eidolon": 0},
				{"id": "velzebul", "eidolon": 0},
				{"id": "marina_sky_guardian", "eidolon": 0},
				{"id": "jeff", "eidolon": 0},
			]
		},
		{
			"group": "Раймс • Восхождение",
			"name": "[★] Раймс: Восхождение + Вельзевул + Марина: ХН + Диада",
			"guide": "marina_sky_guardian",
			"team": [
				{"id": "rimes_ascension", "eidolon": 0},
				{"id": "velzebul", "eidolon": 0},
				{"id": "marina_sky_guardian", "eidolon": 0},
				{"id": "dyad", "eidolon": 0},
			]
		},
		{
			"group": "Раймс • Восхождение",
			"name": "[★] Раймс: Восхождение + Пусенков: ХН + Марина: ХН + Диада",
			"guide": "marina_sky_guardian",
			"team": [
				{"id": "rimes_ascension", "eidolon": 0},
				{"id": "pusenkov_sky_guardian", "eidolon": 0},
				{"id": "marina_sky_guardian", "eidolon": 0},
				{"id": "dyad", "eidolon": 0},
			]
		},
		{
			"group": "Раймс • Восхождение",
			"name": "Раймс: Восхождение + Вельзевул + Доцева: БС + Диада",
			"guide": "",
			"team": [
				{"id": "rimes_ascension", "eidolon": 0},
				{"id": "velzebul", "eidolon": 0},
				{"id": "dotseva_crimson_tears", "eidolon": 0},
				{"id": "dyad", "eidolon": 0},
			]
		},
		{
			"group": "Раймс • Восхождение",
			"name": "Раймс: Восхождение + Ленская: АМ + Вельзевул + Диада",
			"guide": "",
			"team": [
				{"id": "rimes_ascension", "eidolon": 0},
				{"id": "lenskaya_antimatter", "eidolon": 0},
				{"id": "velzebul", "eidolon": 0},
				{"id": "dyad", "eidolon": 0},
			]
		},

		# === 2. МАТВЕЙ • ХРАНИТЕЛЬ НЕБЕС ===
		{
			"group": "Матвей • Хранитель небес",
			"name": "[★] Матвей: ХН + Ленская: ХН + Марина: ХН + Диада (Пров: Матвей)",
			"guide": "matvey_sky_guardian",
			"team": [
				{"id": "matvey_sky_guardian", "eidolon": 0},
				{"id": "lenskaya_sky_guardian", "eidolon": 0},
				{"id": "marina_sky_guardian", "eidolon": 0},
				{"id": "dyad", "eidolon": 0},
			]
		},
		{
			"group": "Матвей • Хранитель небес",
			"name": "[★] Матвей: ХН + Доцева: ХН + Марина: ХН + Диада (Пров: Матвей)",
			"guide": "matvey_sky_guardian",
			"team": [
				{"id": "matvey_sky_guardian", "eidolon": 0},
				{"id": "dotseva_sky_guardian", "eidolon": 0},
				{"id": "marina_sky_guardian", "eidolon": 0},
				{"id": "dyad", "eidolon": 0},
			]
		},
		{
			"group": "Матвей • Хранитель небес",
			"name": "[★] Матвей: ХН + Доцева: ХН + Марина: ХН + Доцева: БС (Пров: Матвей)",
			"guide": "matvey_sky_guardian",
			"team": [
				{"id": "matvey_sky_guardian", "eidolon": 0},
				{"id": "dotseva_sky_guardian", "eidolon": 0},
				{"id": "marina_sky_guardian", "eidolon": 0},
				{"id": "dotseva_crimson_tears", "eidolon": 0},
			]
		},
		{
			"group": "Матвей • Хранитель небес",
			"name": "Матвей: ХН + Доцева: ХН + Марина: ХН + Диада (Пров: Марина)",
			"guide": "marina_sky_guardian",
			"team": [
				{"id": "matvey_sky_guardian", "eidolon": 0},
				{"id": "dotseva_sky_guardian", "eidolon": 0},
				{"id": "marina_sky_guardian", "eidolon": 0},
				{"id": "dyad", "eidolon": 0},
			]
		},
		{
			"group": "Матвей • Хранитель небес",
			"name": "Матвей: ХН + Доцева: ХН + Пусенков: ХН + Диада",
			"guide": "matvey_sky_guardian",
			"team": [
				{"id": "matvey_sky_guardian", "eidolon": 0},
				{"id": "dotseva_sky_guardian", "eidolon": 0},
				{"id": "pusenkov_sky_guardian", "eidolon": 0},
				{"id": "dyad", "eidolon": 0},
			]
		},
		{
			"group": "Матвей • Хранитель небес",
			"name": "Матвей: ХН + Сангиния + Марина: ХН + Диада",
			"guide": "matvey_sky_guardian",
			"team": [
				{"id": "matvey_sky_guardian", "eidolon": 0},
				{"id": "sanguinia", "eidolon": 0},
				{"id": "marina_sky_guardian", "eidolon": 0},
				{"id": "dyad", "eidolon": 0},
			]
		},

		# === 3. КАОРИ • ХРАНИТЕЛЬ НЕБЕС ===
		{
			"group": "Каори • Хранитель небес",
			"name": "Каори: ХН + Ленская: ХН + Марина: ХН + Диада (Пров: Ленская)",
			"guide": "lenskaya_sky_guardian",
			"team": [
				{"id": "kaori_sky_guardian", "eidolon": 0},
				{"id": "lenskaya_sky_guardian", "eidolon": 0},
				{"id": "marina_sky_guardian", "eidolon": 0},
				{"id": "dyad", "eidolon": 0},
			]
		},
		{
			"group": "Каори • Хранитель небес",
			"name": "Каори: ХН + Ленская: ХН + Доцева: ХН + Диада (Пров: Ленская)",
			"guide": "lenskaya_sky_guardian",
			"team": [
				{"id": "kaori_sky_guardian", "eidolon": 0},
				{"id": "lenskaya_sky_guardian", "eidolon": 0},
				{"id": "dotseva_sky_guardian", "eidolon": 0},
				{"id": "dyad", "eidolon": 0},
			]
		},
		{
			"group": "Каори • Хранитель небес",
			"name": "Каори: ХН + Ленская: ХН + Доцева: ХН + Марина: ХН (Пров: Ленская)",
			"guide": "lenskaya_sky_guardian",
			"team": [
				{"id": "kaori_sky_guardian", "eidolon": 0},
				{"id": "lenskaya_sky_guardian", "eidolon": 0},
				{"id": "dotseva_sky_guardian", "eidolon": 0},
				{"id": "marina_sky_guardian", "eidolon": 0},
			]
		},
		{
			"group": "Каори • Хранитель небес",
			"name": "Каори: ХН + Ленская: ХН + Сангиния + Диада",
			"guide": "lenskaya_sky_guardian",
			"team": [
				{"id": "kaori_sky_guardian", "eidolon": 0},
				{"id": "lenskaya_sky_guardian", "eidolon": 0},
				{"id": "sanguinia", "eidolon": 0},
				{"id": "dyad", "eidolon": 0},
			]
		},

		# === 4. ПУСЕНКОВ • ХРАНИТЕЛЬ НЕБЕС ===
		{
			"group": "Пусенков • Хранитель небес",
			"name": "Пусенков: ХН + Доцева: ХН + Марина: ХН + Диада",
			"guide": "marina_sky_guardian",
			"team": [
				{"id": "pusenkov_sky_guardian", "eidolon": 0},
				{"id": "dotseva_sky_guardian", "eidolon": 0},
				{"id": "marina_sky_guardian", "eidolon": 0},
				{"id": "dyad", "eidolon": 0},
			]
		},
		{
			"group": "Пусенков • Хранитель небес",
			"name": "Пусенков: ХН + Милена + Марина: ХН + Диада",
			"guide": "marina_sky_guardian",
			"team": [
				{"id": "pusenkov_sky_guardian", "eidolon": 0},
				{"id": "milena", "eidolon": 0},
				{"id": "marina_sky_guardian", "eidolon": 0},
				{"id": "dyad", "eidolon": 0},
			]
		},
		{
			"group": "Пусенков • Хранитель небес",
			"name": "Пусенков: ХН + Сангиния + Марина: ХН + Диада",
			"guide": "marina_sky_guardian",
			"team": [
				{"id": "pusenkov_sky_guardian", "eidolon": 0},
				{"id": "sanguinia", "eidolon": 0},
				{"id": "marina_sky_guardian", "eidolon": 0},
				{"id": "dyad", "eidolon": 0},
			]
		},
		{
			"group": "Пусенков • Хранитель небес",
			"name": "Пусенков: ХН + Доцева: ХН + Сангиния + Диада",
			"guide": "",
			"team": [
				{"id": "pusenkov_sky_guardian", "eidolon": 0},
				{"id": "dotseva_sky_guardian", "eidolon": 0},
				{"id": "sanguinia", "eidolon": 0},
				{"id": "dyad", "eidolon": 0},
			]
		},

		# === 5. САРА • ПРЕДВЕСТНИЦА ВОЙНЫ ===
		{
			"group": "Сара • Предвестница войны",
			"name": "Сара: ПВ + Михаил + Сёдзи + Диада",
			"guide": "",
			"team": [
				{"id": "sara_harbinger", "eidolon": 0},
				{"id": "mikhail", "eidolon": 0},
				{"id": "shoji", "eidolon": 0},
				{"id": "dyad", "eidolon": 0},
			]
		},
		{
			"group": "Сара • Предвестница войны",
			"name": "Сара: ПВ + Доцева: БС + Катарина + Диада",
			"guide": "",
			"team": [
				{"id": "sara_harbinger", "eidolon": 0},
				{"id": "dotseva_crimson_tears", "eidolon": 0},
				{"id": "katarina", "eidolon": 0},
				{"id": "dyad", "eidolon": 0},
			]
		},
		{
			"group": "Сара • Предвестница войны",
			"name": "Сара: ПВ + Сицир + Михаил + Диада",
			"guide": "",
			"team": [
				{"id": "sara_harbinger", "eidolon": 0},
				{"id": "sicir", "eidolon": 0},
				{"id": "mikhail", "eidolon": 0},
				{"id": "dyad", "eidolon": 0},
			]
		},
		{
			"group": "Сара • Предвестница войны",
			"name": "Сара: ПВ + Сангиния + Доцева: БС + Диада",
			"guide": "",
			"team": [
				{"id": "sara_harbinger", "eidolon": 0},
				{"id": "sanguinia", "eidolon": 0},
				{"id": "dotseva_crimson_tears", "eidolon": 0},
				{"id": "dyad", "eidolon": 0},
			]
		},
		{
			"group": "Сара • Предвестница войны",
			"name": "Сара: ПВ + Марина: ХН + Доцева: БС + Диада",
			"guide": "marina_sky_guardian",
			"team": [
				{"id": "sara_harbinger", "eidolon": 0},
				{"id": "marina_sky_guardian", "eidolon": 0},
				{"id": "dotseva_crimson_tears", "eidolon": 0},
				{"id": "dyad", "eidolon": 0},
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

		# Проверяем готовые ульты
		var queued_any := false
		for ally in bm.allies:
			if ally != null and ally.is_alive() and ally.energy >= ally.max_energy and not bool(ally.get_meta("is_casting_ultimate", false)):
				if AutoBattleAI.should_cast_ultimate(ally, bm):
					if ally.id == "lenskaya_antimatter":
						ally.set_meta("lenskaya_am_ult_choice", AutoBattleAI.pick_lenskaya_am_ult_choice(ally, bm))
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
				elif unit.owner != null and unit.owner.id == "matvey_sky_guardian" and bool(unit.get_meta("special_skill_ready", false)):
					if unit.id in ["rimes_memosprite", "rimes"] or unit.display_name == "Раймс":
						var rt := AutoBattleAI.pick_rimes_special_target(unit as Memosprite, bm)
						bm.player_matvey_memosprite_special(unit as Memosprite, rt if rt != null else boss)
					else:
						var ht := AutoBattleAI.pick_hikari_clouds_away_target(unit as Memosprite, bm)
						bm.player_matvey_memosprite_special(unit as Memosprite, ht if ht != null else unit.owner)
				else:
					bm._waiting_for_player = false
			elif unit.is_ally:
				total_turns += 1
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
				if bm.can_player_act() and unit.is_alive():
					bm.player_basic_attack(boss)

	var total_dmg: float = 0.0
	for cid in bm.damage_tracker:
		total_dmg += float(bm.damage_tracker[cid])
	var av: float = maxf(1.0, bm.accumulated_av)
	var dpav: float = total_dmg / av

	if bm.ult_targeting_requested.is_connected(_on_ult_targeting_requested):
		bm.ult_targeting_requested.disconnect(_on_ult_targeting_requested)
	current_bm = null
	bm.queue_free()
	await get_tree().process_frame

	print("  ✓ %-64s | Урон: %9d | AV: %6.1f | DpAV: %6.0f" % [squad_name, int(total_dmg), av, dpav])
	return {
		"group": sq["group"],
		"name": squad_name,
		"total_damage": total_dmg,
		"final_av": av,
		"dpav": dpav,
		"turns": total_turns,
		"ults": ults_cast,
	}

func print_summary_report() -> void:
	print("\n==========================================================================")
	print("   ИТОГОВАЯ ТАБЛИЦА БИС-ОТРЯДОВ 2.x (ОТСОРТИРОВАНО ПО DpAV В КАЖДОЙ ГРУППЕ)")
	print("==========================================================================")
	var groups: Array[String] = [
		"Раймс • Восхождение",
		"Матвей • Хранитель небес",
		"Каори • Хранитель небес",
		"Пусенков • Хранитель небес",
		"Сара • Предвестница войны",
	]
	for g in groups:
		print("\n--- %s ---" % g)
		var g_res: Array[Dictionary] = []
		for r in results:
			if r["group"] == g:
				g_res.append(r)
		g_res.sort_custom(func(a, b): return float(a["dpav"]) > float(b["dpav"]))
		var idx := 1
		for r in g_res:
			print("  #%d  %-64s | Урон: %9d | AV: %5.1f | DpAV: %6.0f | Ульт: %2d" % [
				idx, r["name"], int(r["total_damage"]), float(r["final_av"]), float(r["dpav"]), int(r["ults"])
			])
			idx += 1

	print("\n--- ОБЩИЙ РЕЙТИНГ ТОП-10 ПО DpAV (УРОН ЗА 1 ЕД. ДЕЙСТВИЯ) ---")
	var all_sorted := results.duplicate()
	all_sorted.sort_custom(func(a, b): return float(a["dpav"]) > float(b["dpav"]))
	for i in range(mini(10, all_sorted.size())):
		var r: Dictionary = all_sorted[i]
		print("  #%2d %-64s | DpAV: %6.0f | Урон: %9d | AV: %5.1f" % [
			i + 1, r["name"], float(r["dpav"]), int(r["total_damage"]), float(r["final_av"])
		])
