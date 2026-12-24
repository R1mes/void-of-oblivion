extends Node

const BattleManager = preload("res://scripts/combat/battle_manager.gd")
const DotsevaSkyGuardianAbilities = preload("res://scripts/characters/dotseva_sky_guardian.gd")
const MarinaSkyGuardianAbilities = preload("res://scripts/characters/marina_sky_guardian.gd")
const PusenkovSkyGuardianAbilities = preload("res://scripts/characters/pusenkov_sky_guardian.gd")
const MatveySkyGuardianAbilities = preload("res://scripts/characters/matvey_sky_guardian.gd")
const DyadAbilities = preload("res://scripts/characters/dyad.gd")
const RimesAscensionAbilities = preload("res://scripts/characters/rimes_ascension.gd")
const SicirAbilities = preload("res://scripts/characters/sicir.gd")
const MikhailAbilities = preload("res://scripts/characters/mikhail.gd")

const BENCHMARK_AV_LIMIT: float = 1000.0
const BENCHMARK_SEED: int = 133742
const TRACE_SARA: bool = false

var current_bm: BattleManager = null
var results_boss: Array[Dictionary] = []
var results_trio: Array[Dictionary] = []

func _ready() -> void:
	Engine.time_scale = 100.0
	print("=========================================================================")
	print("  СРАВНИТЕЛЬНЫЙ БЕНЧМАРК 5 ОТРЯДОВ (УРОН ЗА 1000 ИД / AV)")
	print("  Условия: E0, 1000 ИД (~10 циклов), Крит 100% (Test Mode), Сид 133742")
	print("  Режим A: Соло-босс (TestBoss 10M HP, 1200 DEF)")
	print("  Режим B: Трио (TestBoss 10M HP + 2 TestElite 5M HP)")
	print("=========================================================================\n")

	var squads: Array = [
		{
			"name": "1. Матвей ХН + Доцева ХН + Марина ХН + Диада",
			"team": [
				{"id": "matvey_sky_guardian", "eidolon": 0},
				{"id": "dotseva_sky_guardian", "eidolon": 0},
				{"id": "marina_sky_guardian", "eidolon": 0},
				{"id": "dyad", "eidolon": 0}
			]
		},
		{
			"name": "2. Сара ПВ + Сицир ПВ + Михаил + Джефф",
			"team": [
				{"id": "sara_harbinger", "eidolon": 0},
				{"id": "sicir", "eidolon": 0},
				{"id": "mikhail", "eidolon": 0},
				{"id": "jeff", "eidolon": 0}
			]
		},
		{
			"name": "3. Пусенков ХН + Доцева ХН + Марина ХН + Диада",
			"team": [
				{"id": "pusenkov_sky_guardian", "eidolon": 0},
				{"id": "dotseva_sky_guardian", "eidolon": 0},
				{"id": "marina_sky_guardian", "eidolon": 0},
				{"id": "dyad", "eidolon": 0}
			]
		},
		{
			"name": "4. Раймс Восхождение + Марина ХН + Вельзевул + Диада",
			"team": [
				{"id": "rimes_ascension", "eidolon": 0},
				{"id": "marina_sky_guardian", "eidolon": 0},
				{"id": "velzebul", "eidolon": 0},
				{"id": "dyad", "eidolon": 0}
			]
		},
		{
			"name": "5. Ленская (Лёд/Разр.) + Сангиния + Жоан + Джефф",
			"team": [
				{"id": "lenskaya", "eidolon": 0},
				{"id": "sanguinia", "eidolon": 0},
				{"id": "joan", "eidolon": 0},
				{"id": "jeff", "eidolon": 0}
			]
		},
	]

	print("--- РЕЖИМ A: СОЛО-БОСС (1 цель) ---")
	for sq in squads:
		results_boss.append(await run_single_squad(sq["name"], sq["team"], "boss"))

	print("\n--- РЕЖИМ B: ТРИО (Босс + 2 Элиты, 3 цели) ---")
	for sq in squads:
		results_trio.append(await run_single_squad(sq["name"], sq["team"], "trio"))

	_print_table("РЕЖИМ A: СОЛО-БОСС (1 цель, 1000 ИД)", results_boss)
	_print_table("РЕЖИМ B: ТРИО (3 цели, 1000 ИД)", results_trio)
	get_tree().quit(0)

func _on_ult_targeting_requested(unit: CombatUnit) -> void:
	if current_bm == null:
		return
	var living := current_bm.get_living_enemies()
	var main_enemy: CombatUnit = living[0] if not living.is_empty() else null
	if unit.id == "dotseva_sky_guardian":
		unit.set_meta("ult_target", _pick_dps(current_bm))
	elif unit.id == "marina_sky_guardian":
		unit.set_meta("ult_target", _pick_dps(current_bm))
	elif unit.id == "sanguinia":
		unit.set_meta("ult_target", main_enemy)
	else:
		unit.set_meta("ult_target", main_enemy)
	current_bm.remove_meta("is_selecting_ult_target")

func _is_ult_ready(ally: CombatUnit, bm: BattleManager) -> bool:
	if ally == null or not ally.is_alive():
		return false
	if bool(ally.get_meta("is_casting_ultimate", false)):
		return false
	if ally in bm.ult_queue or bm.active_ult_unit == ally:
		return false
	if ally.id == "rimes_ascension":
		return float(ally.get_meta("crescendo_stacks", 0.0)) >= 100.0
	if ally.id == "velzebul":
		var need_z: int = 80
		return bm.get_xaeroh() >= need_z and ally.energy >= ally.max_energy
	return ally.max_energy > 0.0 and ally.energy >= ally.max_energy

func run_single_squad(squad_name: String, team: Array, submode: String) -> Dictionary:
	TeamConfig.is_test_environment = true
	TeamConfig.reset()
	TeamConfig.saved_builds.clear()
	TeamConfig.relic_inventory.clear()
	TeamConfig.is_test_mode_battle = true
	TeamConfig.battle_mode = "test_env"
	TeamConfig.test_submode = submode
	if submode == "boss":
		TeamConfig.test_boss_hp = 10000000.0
		TeamConfig.enemy_members = [{"id": "test_boss", "hp": 10000000.0, "def": 1200.0}]
	else:
		TeamConfig.test_trio_boss_hp = 10000000.0
		TeamConfig.test_trio_elite_hp = 5000000.0
		TeamConfig.enemy_members = [
			{"id": "test_elite", "hp": 5000000.0, "def": 1000.0},
			{"id": "test_boss", "hp": 10000000.0, "def": 1200.0},
			{"id": "test_elite", "hp": 5000000.0, "def": 1000.0},
		]

	var bm := BattleManager.new()
	add_child(bm)
	current_bm = bm
	bm.ult_targeting_requested.connect(_on_ult_targeting_requested)

	var tracker := {
		"name": squad_name,
		"total_turns": 0,
		"ults_cast": 0,
		"total_damage": 0.0,
		"final_av": 0.0,
		"dpav100": 0.0,
		"damage_breakdown": {},
		"memo_breakdown": {},
		"elapsed_ms": 0,
	}

	var t_start := Time.get_ticks_msec()
	seed(BENCHMARK_SEED)
	bm.start_battle(team, team[0].id)

	var safety := 0
	while bm.accumulated_av < BENCHMARK_AV_LIMIT and safety < 12000:
		await get_tree().process_frame
		safety += 1

		var living := bm.get_living_enemies()
		if living.is_empty():
			break
		var boss: CombatUnit = living[living.size() / 2]

		# 1. Проверяем готовые ультимейты
		var queued_any := false
		for ally in bm.allies:
			if _is_ult_ready(ally, bm):
				tracker["ults_cast"] += 1
				if TRACE_SARA and squad_name.contains("Сара"):
					print("    [ULT %s] %s (AV=%.1f, SP=%d, boss_debuffs=%d)" % [submode, ally.id, bm.accumulated_av, bm.skill_points, bm.get_unit_debuff_count(boss)])
				if ally.id == "dotseva_sky_guardian" or ally.id == "marina_sky_guardian":
					ally.set_meta("ult_target", _pick_dps(bm))
				else:
					ally.set_meta("ult_target", boss)
				bm.queue_ultimate(ally)
				queued_any = true

		if queued_any and bm._is_processing_ult_queue:
			await bm.ult_queue_finished

		# 2. Ход игрока / духа памяти
		if bm.can_player_act():
			var unit := bm.current_unit
			if unit != null and unit.is_alive():
				if unit is Memosprite:
					if unit.has_meta("ego_ready_for_reality"):
						bm.player_memosprite_reality(unit, boss)
					elif unit.id in ["rimes_memosprite", "hikari_memosprite"]:
						bm.player_matvey_memosprite_special(unit as Memosprite, boss)
					else:
						bm._waiting_for_player = false
				elif unit.is_ally:
					tracker["total_turns"] += 1
					var sp_pre := bm.skill_points
					_execute_smart_action(unit, boss, bm, submode)
					if bm.can_player_act() and bm.current_unit == unit and unit.is_alive():
						bm.player_basic_attack(boss)
					if TRACE_SARA and squad_name.contains("Сара"):
						var s_u := bm.get_sara_harbinger_unit()
						var sc_u := bm.get_sicir_unit()
						print("    [T%02d %s] %-14s SP:%d->%d | SaraE:%.0f/240 Imm:%d bCnt:%d | SicirDebt:%d/30 Col:%d E:%.0f | BossDeb:%d" % [
							tracker["total_turns"], submode, unit.id, sp_pre, bm.skill_points,
							s_u.energy if s_u else 0.0, int(s_u.get_meta("sara_immersion_stacks", 0)) if s_u else 0, int(s_u.get_meta("sara_basic_counter", 0)) if s_u else 0,
							int(sc_u.get_meta("sicir_debt_stacks", 0)) if sc_u else 0, int(sc_u.get_meta("sicir_collector_stacks", 0)) if sc_u else 0, sc_u.energy if sc_u else 0.0,
							bm.get_unit_debuff_count(boss)
						])

	tracker["elapsed_ms"] = Time.get_ticks_msec() - t_start
	var total_dmg: float = 0.0
	for cid in bm.damage_tracker:
		total_dmg += float(bm.damage_tracker[cid])
	tracker["total_damage"] = total_dmg
	tracker["final_av"] = bm.accumulated_av
	tracker["dpav100"] = (total_dmg / bm.accumulated_av * 100.0) if bm.accumulated_av > 0.0 else 0.0
	tracker["damage_breakdown"] = bm.damage_tracker.duplicate()
	tracker["memo_breakdown"] = bm.memosprite_damage_tracker.duplicate(true)

	if bm.ult_targeting_requested.is_connected(_on_ult_targeting_requested):
		bm.ult_targeting_requested.disconnect(_on_ult_targeting_requested)
	current_bm = null
	bm.queue_free()
	await get_tree().process_frame

	print("  ✓ %-52s | Урон: %9d | ИД: %6.1f | Урон/100 ИД: %8d | Ульт: %2d | %dms" % [
		squad_name, int(total_dmg), tracker["final_av"], int(tracker["dpav100"]), tracker["ults_cast"], tracker["elapsed_ms"]
	])
	return tracker

func _pick_dps(bm: BattleManager) -> CombatUnit:
	var priority: Array[String] = [
		"matvey_sky_guardian",
		"pusenkov_sky_guardian",
		"rimes_ascension",
		"lenskaya",
		"sara_harbinger",
		"sicir",
		"dyad"
	]
	for cid in priority:
		for a in bm.allies:
			if a != null and a.is_alive() and a.id == cid:
				return a
	for a in bm.allies:
		if a != null and a.is_alive() and not (a is Memosprite):
			return a
	return null

func _execute_smart_action(unit: CombatUnit, boss: CombatUnit, bm: BattleManager, submode: String) -> void:
	match unit.id:
		"matvey_sky_guardian":
			var summoned := bool(unit.get_meta("memosprites_summoned", false))
			# Если призваны, перед ультой переключаемся на Хикари (если зона Олимп не активна) ради зоны Олимп
			if summoned and not MatveySkyGuardianAbilities.is_olymp_zone_active(bm):
				if String(unit.get_meta("active_memosprite", "rimes")) == "rimes" and unit.energy >= unit.max_energy * 0.7:
					bm.player_skill_e(null) # 0 SP, не завершает ход
			if bool(unit.get_meta("enhanced_skill_q_ready", false)):
				bm.player_skill(boss)
			elif bm.skill_points >= 1:
				bm.player_skill(boss)
			else:
				bm.player_basic_attack(boss)

		"dotseva_sky_guardian":
			var blessing_turns := int(unit.get_meta("dotseva_empyrean_blessing_turns", 0))
			if blessing_turns <= 0 and bm.skill_points >= 2:
				bm.player_skill_e(null)
			elif bm.skill_points >= 1:
				var t_ally := _pick_dps(bm)
				if t_ally != null and DotsevaSkyGuardianAbilities.is_sky_guardian(t_ally):
					bm.player_skill(t_ally)
				else:
					bm.player_basic_attack(boss)
			else:
				bm.player_basic_attack(boss)

		"marina_sky_guardian":
			var ego := MarinaSkyGuardianAbilities.get_ego_sprite(unit, bm)
			var ego_alive := (ego != null and ego.is_alive())
			var link_turns := int(unit.get_meta("marina_sk_link_turns", 0))
			if not ego_alive and bm.skill_points >= 2:
				bm.player_skill_e(null)
			elif link_turns <= 0 and bm.skill_points >= 1:
				bm.player_skill(_pick_dps(bm))
			else:
				bm.player_basic_attack(boss)

		"dyad":
			var kat := DyadAbilities.get_katarina_sprite(unit, bm)
			if (kat == null or not kat.is_alive()) and bm.skill_points >= 2:
				bm.player_skill_e(null)
			else:
				bm.player_basic_attack(boss)

		"pusenkov_sky_guardian":
			var rauni := PusenkovSkyGuardianAbilities.get_rauni_sprite(unit, bm)
			if (rauni == null or not rauni.is_alive()) and bm.skill_points >= 2:
				bm.player_skill_e(null)
			elif bm.skill_points >= 1:
				bm.player_skill(boss)
			else:
				bm.player_basic_attack(boss)

		"sara_harbinger":
			var b_cnt := int(unit.get_meta("sara_basic_counter", 0))
			var has_cast_past := int(boss.get_meta("sara_cast_aside_past_turns", 0)) > 0
			var mikhail_u := bm.get_mikhail_unit()
			var mikhail_zone := mikhail_u != null and mikhail_u.is_alive() and MikhailAbilities.is_zone_active(mikhail_u)
			var any_not_dazed := false
			for e in bm.get_living_enemies():
				if not bool(e.get_meta("mikhail_daze", false)):
					any_not_dazed = true
					break
			var is_trio := (submode != "boss")

			# 1. Усиленная Базовая атака (бесплатно +1 SP, +1 Коллектор Сицир, -30% EffRes, 3x детонация DoT под Ультой)
			if b_cnt >= 2:
				bm.player_enhanced_basic(boss)
			# 2. Под «Отбросить прошлое»: в Трио при активной зоне Михаила Q даёт 3x тик DoT + FUA Михаила;
			#    иначе Базовая (детонация DoT 150% + FUA 110% + копит Усил. Базовую +1 SP)
			elif has_cast_past:
				if is_trio and mikhail_zone and any_not_dazed and bm.skill_points >= 1 and b_cnt == 0:
					bm.player_skill(boss)
				else:
					bm.player_basic_attack(boss)
			# 3. Навык E (2 SP): 6x110% = 660% СА (скейлится от Таланта Базовых до +100%!) + 6 стаков уязвимости + +6 Долга Сицир + +30 энергии
			elif bm.skill_points >= 2:
				bm.player_skill_e(boss)
			# 4. Навык Q (1 SP): когда нет 2 SP на E — продвижение врагов + «Душа в пятки» + мгновенная AoE FUA Михаила (-20% DEF) + +30 энергии
			elif bm.skill_points >= 1 and (mikhail_zone or is_trio or unit.energy >= unit.max_energy - 35.0):
				bm.player_skill(boss)
			else:
				bm.player_basic_attack(boss)

		"sicir":
			var zone_turns := int(unit.get_meta("sicir_lead_storm_turns", 0))
			var e_cost := SicirAbilities.get_skill_e_cost(unit, bm)
			# 1. Всегда держим зону «Свинцовая буря» (-20% RES + до 5 стаков -4% СА = +5 дебаффов для Предвестников [2]!)
			if zone_turns <= 0 and bm.skill_points >= e_cost:
				bm.player_skill_e(null)
				return
			# 2. НЕ сжигаем Долг на Q — копим 30 Долга для Таланта (200% AoE + -40% DEF + +40% энергии себе + +10 энергии Саре)!
			#    Коллектор получаем бесплатно от Ульты Сицир (+2) и Усиленной Базовой Сары (+1)
			if int(unit.get_meta("sicir_collector_stacks", 0)) >= 1:
				bm.player_enhanced_basic(boss)
			else:
				bm.player_basic_attack(boss)

		"mikhail":
			var any_drain := false
			for e in bm.get_living_enemies():
				if bool(e.get_meta("mikhail_life_drain", false)):
					any_drain = true
					break
			var has_vision := int(boss.get_meta("mikhail_vision_of_end_turns", 0)) > 0
			# 1. Сначала «Видение конца» (+40% уязвимости для Сары и Сицир по 3 целям за 1 SP!)
			if not has_vision and bm.skill_points >= 1:
				bm.player_skill(boss)
			# 2. Затем «Вытягивание жизни» (за 6 атак возвращает +3 SP + хил + дебафф!)
			elif not any_drain and MikhailAbilities.can_use_skill_e(bm) and bm.skill_points >= 2:
				bm.player_skill_e(boss)
			else:
				bm.player_basic_attack(boss)

		"jeff":
			var has_shock := int(boss.get_meta("jeff_bass_listen_turns", 0)) > 0
			var sara_u := bm.get_sara_harbinger_unit()
			var need_shock_for_sara := sara_u != null and (sara_u.energy >= 160.0 or int(boss.get_meta("sara_cast_aside_past_turns", 0)) > 0)
			# Поддерживаем Шок («Бассы! Слушай!») для детонации Сарой + дебафф для Предвестников [2], иначе копим SP и Ульту (+20 энергии всем!)
			if not has_shock and bm.skill_points >= 2 and (need_shock_for_sara or bm.skill_points >= 3):
				bm.player_skill_e(boss)
			else:
				bm.player_basic_attack(boss)

		"rimes_ascension":
			var paws := RimesAscensionAbilities.get_paws_sprite(unit, bm)
			if (paws == null or not paws.is_alive()) and bm.skill_points >= 2:
				bm.player_skill_e(null)
			else:
				bm.player_skill(null) # 0 SP совместная атака!

		"velzebul":
			if bool(unit.get_meta("velzebul_in_offering", false)):
				bm.player_enhanced_basic(boss)
			elif bm.skill_points >= 2:
				bm.player_skill_e(boss)
			elif bm.skill_points >= 1:
				bm.player_skill(boss)
			else:
				bm.player_basic_attack(boss)

		"lenskaya":
			var manip := int(unit.get_meta("lenskaya_manipulation", 0))
			var in_stinger := int(unit.get_meta("lenskaya_stinger_turns", 0)) > 0
			if manip >= 8 and bm.skill_points >= 1:
				bm.player_skill_e(boss)
			elif bm.skill_points >= 1:
				bm.player_skill(boss if in_stinger else null)
			else:
				bm.player_basic_attack(boss)

		"sanguinia":
			var has_guest := boss.has_meta("sanguinia_special_guest_charges")
			var dps := _pick_dps(bm)
			var dps_buffed := dps != null and int(dps.get_meta("sanguinia_q_atk_turns", 0)) > 0
			if not has_guest and bm.skill_points >= 2:
				bm.player_skill_e(boss)
			elif not dps_buffed and dps != null and bm.skill_points >= 1:
				bm.player_skill(dps)
			else:
				bm.player_basic_attack(boss)

		"joan":
			var has_vuln := int(boss.get_meta("joan_dont_miss_turns", 0)) > 0
			if not has_vuln and bm.skill_points >= 2:
				bm.player_skill_e(boss)
			elif bm.skill_points >= 1:
				bm.player_skill(boss)
			else:
				bm.player_basic_attack(boss)

		_:
			bm.player_basic_attack(boss)

func _print_table(title: String, list: Array[Dictionary]) -> void:
	print("\n=========================================================================")
	print("  %s" % title)
	print("=========================================================================")
	var sorted := list.duplicate()
	sorted.sort_custom(func(a, b): return a["dpav100"] > b["dpav100"])
	for i in range(sorted.size()):
		var r: Dictionary = sorted[i]
		print("#%d  %s" % [i + 1, r["name"]])
		print("    Общий урон: %d | Затрачено ИД (AV): %.1f | Урон/100 ИД: %d | Ультов: %d" % [
			int(r["total_damage"]), r["final_av"], int(r["dpav100"]), r["ults_cast"]
		])
		var parts: Array[String] = []
		for cid in r["damage_breakdown"]:
			parts.append("%s: %d" % [cid, int(r["damage_breakdown"][cid])])
		print("    Вклад: %s" % ", ".join(parts))
