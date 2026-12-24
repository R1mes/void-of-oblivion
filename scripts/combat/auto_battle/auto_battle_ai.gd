# scripts/combat/auto_battle/auto_battle_ai.gd
class_name AutoBattleAI
extends RefCounted

const SatomiAbilities = preload("res://scripts/characters/satomi.gd")
const JeffLightDevourerAbilities = preload("res://scripts/characters/jeff_light_devourer.gd")
const MusienkoLightDevourerAbilities = preload("res://scripts/characters/musienko_light_devourer.gd")
const NaamaLightDevourerAbilities = preload("res://scripts/characters/naama_light_devourer.gd")
const DanilLightDevourerAbilities = preload("res://scripts/characters/danil_light_devourer.gd")

# ==============================================================================
# УМНАЯ СИСТЕМА АВТОБОЯ (ПОЛНЫЕ РОТАЦИИ ВСЕХ ПЕРСОНАЖЕЙ И ДУХОВ ПАМЯТИ)
# ==============================================================================
# Без привязки к UI (поддерживает headless-тесты).
# Анализирует гиперкерри отряда, ХП/щиты/контроль союзников, экономику ОН,
# Векторы консоли, Зеро Антиматерии, стойки и дебаффы врагов.

const DPS_ARCHETYPE_WEIGHTS: Dictionary = {
	"matvey_sky_guardian": 100.0,
	"rimes_ascension": 98.0,
	"lenskaya_antimatter": 95.0,
	"pusenkov_sky_guardian": 92.0,
	"sara_harbinger": 90.0,
	"satomi": 91.0,
	"jeff_light_devourer": 62.0,
	"musienko_light_devourer": 95.0,
	"naama_light_devourer": 86.0,
	"danil_light_devourer": 78.0,
	"sicir": 89.0,
	"kaori_sky_guardian": 86.0,
	"lenskaya_sky_guardian": 85.0,
	"velzebul": 84.0,
	"katarina": 83.0,
	"shoji_swan": 82.0,
	"joan_spirit": 81.0,
	"mikhail": 78.0,
	"isaac_admin": 77.0,
	"arseniy_admin": 75.0,
	"sara_admin": 74.0,
	"lenskaya": 72.0,
	"rimes": 71.0,
	"musienko": 70.0,
	"kaori": 68.0,
	"naama": 66.0,
	"shoji": 65.0,
	"pusenkov": 64.0,
	"arseniy": 62.0,
	"joan": 58.0,
	"vika": 56.0,
	"dotseva": 54.0,
	"dyad": 50.0,
}

const PURE_HEAL_ULT_IDS: Array[String] = [
	"danill", "marina", "jeff"
]

static func _is_boss_unit(u: CombatUnit) -> bool:
	if u == null:
		return false
	return bool(u.get_meta("is_boss", false)) or u.id.contains("boss") or u.id in ["chronomaster_naama", "chronomaster_boss", "kyle_rebel_leader", "rimes_final_boss", "velzebul_boss", "beelzebub_devourer"]

# ==============================================================================
# 1. АНАЛИЗ КОНТЕКСТА БОЯ
# ==============================================================================
static func analyze_context(bm: BattleManager) -> Dictionary:
	var all_allies := bm.get_all_allies_and_memosprites(true)
	var living_heroes: Array[CombatUnit] = []
	for a in bm.allies:
		if a != null and a.is_alive() and not (a is Memosprite):
			living_heroes.append(a)

	var living_enemies := bm.get_living_enemies()
	var lowest_ally: CombatUnit = null
	var lowest_hp_ratio: float = 1.0
	var injured_count: int = 0
	var critical_count: int = 0
	var needs_cleanse_unit: CombatUnit = null
	var has_rimes_ascension: bool = false
	var team_missing_shield: int = 0

	for a in all_allies:
		if a == null or not a.is_alive():
			continue
		var ratio := a.get_hp_ratio()
		if ratio < lowest_hp_ratio:
			lowest_hp_ratio = ratio
			lowest_ally = a
		if ratio < 0.72:
			injured_count += 1
		if ratio < 0.45:
			critical_count += 1
		if a.statuses != null and (a.statuses.skip_next_turn or a.statuses.break_status in ["freeze", "imprisonment", "entanglement"]):
			if needs_cleanse_unit == null:
				needs_cleanse_unit = a
		if a.id == "rimes_ascension":
			has_rimes_ascension = true
		if float(a.get_meta("shield_value", 0.0)) <= 10.0 and not (a is Memosprite):
			team_missing_shield += 1

	var main_dps := pick_main_dps(bm, "")
	var sg_dps := pick_main_dps(bm, "sky_guardians")

	# Экономика ОН: если ОН <= 1 и скоро ходит главный ДД, саппорты экономят ОН
	var sp_pressure: bool = false
	if bm.skill_points <= 1 and main_dps != null and main_dps != bm.current_unit:
		if not (main_dps.id in ["rimes_ascension", "joan_spirit"]):
			if main_dps.action_value >= 0.0 and main_dps.action_value < 45.0:
				sp_pressure = true

	var boss_enemy: CombatUnit = null
	for e in living_enemies:
		if _is_boss_unit(e) or e.is_elite:
			if boss_enemy == null or e.stats.hp > boss_enemy.stats.hp:
				boss_enemy = e

	return {
		"all_allies": all_allies,
		"living_heroes": living_heroes,
		"living_enemies": living_enemies,
		"enemy_count": living_enemies.size(),
		"boss_enemy": boss_enemy,
		"lowest_ally": lowest_ally,
		"lowest_hp_ratio": lowest_hp_ratio,
		"injured_count": injured_count,
		"critical_count": critical_count,
		"needs_cleanse_unit": needs_cleanse_unit,
		"has_rimes_ascension": has_rimes_ascension,
		"team_missing_shield": team_missing_shield,
		"main_dps": main_dps,
		"sg_dps": sg_dps,
		"sp": bm.skill_points,
		"sp_pressure": sp_pressure,
		"xaeroh": bm.get_xaeroh(),
		"vectors": bm.get_console_vectors() if bm.has_method("get_console_vectors") else 0,
	}

static func pick_main_dps(bm: BattleManager, faction_filter: String = "", exclude_unit: CombatUnit = null) -> CombatUnit:
	var best: CombatUnit = null
	var best_score: float = -1.0
	for a in bm.allies:
		if a == null or not a.is_alive() or (a is Memosprite) or a == exclude_unit:
			continue
		if faction_filter == "sky_guardians" and not DotsevaSkyGuardianAbilities.is_sky_guardian(a):
			continue
		var score: float = float(DPS_ARCHETYPE_WEIGHTS.get(a.id, 40.0))
		if a.id == "shoji_swan" and bm.get_shoji_swan_stance() == "dance":
			score -= 35.0
		score += a.stats.crit_rate * 20.0 + a.stats.crit_dmg * 10.0
		if a.path in [CombatConstants.Path.DESTRUCTION, CombatConstants.Path.HUNT, CombatConstants.Path.ERUDITION, CombatConstants.Path.REMEMBRANCE]:
			score += 12.0
		elif a.path in [CombatConstants.Path.ABUNDANCE, CombatConstants.Path.PRESERVATION]:
			score -= 20.0
		elif a.path == CombatConstants.Path.HARMONY:
			score -= 15.0
		if score > best_score:
			best_score = score
			best = a
	return best

static func _has_other_living_hero(unit: CombatUnit, bm: BattleManager) -> bool:
	for a in bm.allies:
		if a != null and a.is_alive() and a != unit and not (a is Memosprite):
			return true
	return false

# ==============================================================================
# 2. ВЫБОР ПРИОРИТЕТНОЙ ЦЕЛИ СРЕДИ ПРОТИВНИКОВ
# ==============================================================================
static func get_valid_enemies(attacker: CombatUnit, bm: BattleManager) -> Array[CombatUnit]:
	var living := bm.get_living_enemies()
	if living.is_empty():
		return living
	# Дух Эмпирейцев • Доцева (Фаза 1): автобой обязан бить Отражение, а не Доцеву!
	for e in living:
		if e != null and e.id == "dotseva_reflection":
			return [e]
	if not bm.is_rimes_duel_active():
		if attacker != null and attacker.id == "rimes" and attacker.has_meta("rimes_isolation_target"):
			var iso = attacker.get_meta("rimes_isolation_target")
			if iso is CombatUnit and iso.is_alive():
				return [iso]
		else:
			var non_iso: Array[CombatUnit] = []
			for e in living:
				if not e.has_meta("rimes_isolation_source"):
					non_iso.append(e)
			if not non_iso.is_empty():
				return non_iso
	return living

static func pick_best_enemy(attacker: CombatUnit, bm: BattleManager, mode: String = "default", missing_meta: String = "") -> CombatUnit:
	var candidates := get_valid_enemies(attacker, bm)
	if candidates.is_empty():
		return null
	if candidates.size() == 1:
		return candidates[0]

	var best: CombatUnit = candidates[0]
	var best_score: float = -999999.0

	for e in candidates:
		var score: float = 0.0
		var hp_ratio := e.get_hp_ratio()

		match mode:
			"blast_center":
				var adj_alive := 0
				for adj in bm.get_adjacent_enemies(e):
					if adj != null and adj.is_alive():
						adj_alive += 1
				score += float(adj_alive) * 50.0
				if _is_boss_unit(e):
					score += 25.0
				elif e.is_elite:
					score += 15.0
				score += hp_ratio * 10.0

			"execute_low_hp":
				if not _is_boss_unit(e) and not e.is_elite and hp_ratio <= 0.22:
					score += 120.0 - hp_ratio * 100.0
				elif _is_boss_unit(e):
					score += 50.0 + (1.0 - hp_ratio) * 20.0
				else:
					score += (1.0 - hp_ratio) * 35.0

			"debuff_missing":
				var has_debuff := false
				if missing_meta != "":
					var val = e.get_meta(missing_meta, 0)
					if val is bool:
						has_debuff = val
					elif val is int or val is float:
						has_debuff = float(val) > 0.0
				if not has_debuff:
					score += 60.0
				if _is_boss_unit(e):
					score += 35.0
				elif e.is_elite:
					score += 20.0
				score += hp_ratio * 10.0

			_:
				if _is_boss_unit(e):
					score += 45.0
				elif e.is_elite:
					score += 25.0
				if hp_ratio <= 0.18 and not _is_boss_unit(e):
					score += 35.0
				if attacker != null and not e.statuses.toughness_broken and attacker.element in e.weaknesses:
					score += 18.0
				score += hp_ratio * 8.0

		if score > best_score:
			best_score = score
			best = e

	return best

static func pick_multi_enemies(attacker: CombatUnit, bm: BattleManager, count: int = 3) -> Array[CombatUnit]:
	var candidates := get_valid_enemies(attacker, bm)
	var picked: Array[CombatUnit] = []
	var sorted := candidates.duplicate()
	sorted.sort_custom(func(a: CombatUnit, b: CombatUnit) -> bool:
		var sa := (100.0 if _is_boss_unit(a) else (50.0 if a.is_elite else 0.0)) + a.stats.hp * 0.0001
		var sb := (100.0 if _is_boss_unit(b) else (50.0 if b.is_elite else 0.0)) + b.stats.hp * 0.0001
		return sa > sb
	)
	for i in range(mini(count, sorted.size())):
		picked.append(sorted[i])
	return picked

# ==============================================================================
# 3. РОТАЦИИ ДЛЯ ВСЕХ 41 ИГРАБЕЛЬНЫХ ПЕРСОНАЖЕЙ
# ==============================================================================
static func decide_turn_action(unit: CombatUnit, bm: BattleManager) -> Dictionary:
	var ctx := analyze_context(bm)
	var enemies: Array[CombatUnit] = ctx["living_enemies"]
	if enemies.is_empty():
		return {"action": "basic", "target": null}

	var sp: int = int(ctx["sp"])
	var xaeroh: int = int(ctx["xaeroh"])
	var vectors: int = int(ctx["vectors"])
	var main_dps: CombatUnit = ctx["main_dps"]
	var sg_dps: CombatUnit = ctx["sg_dps"]
	var sp_pressure: bool = bool(ctx["sp_pressure"])
	var default_enemy := pick_best_enemy(unit, bm, "default")
	var blast_enemy := pick_best_enemy(unit, bm, "blast_center")

	match unit.id:
		# ======================================================================
		# ФРАКЦИЯ: ХРАНИТЕЛИ НЕБЕС
		# ======================================================================
		"matvey_sky_guardian":
			var summoned := bool(unit.get_meta("memosprites_summoned", false))
			var active_m := String(unit.get_meta("active_memosprite", "rimes"))
			var pre_switch := false
			if summoned:
				# Приоритет: держим Раймса активным. На Хикари переключаемся ТОЛЬКО перед Ультой Матвея!
				if active_m == "rimes" and unit.energy >= unit.max_energy:
					pre_switch = true
				elif active_m == "hikari" and unit.energy < unit.max_energy:
					pre_switch = true
			if bool(unit.get_meta("enhanced_skill_q_ready", false)) or sp >= 1:
				return {"action": "skill", "target": blast_enemy, "pre_skill_e": pre_switch}
			return {"action": "basic", "target": default_enemy, "pre_skill_e": pre_switch}

		"dotseva_sky_guardian":
			var eb_turns := int(unit.get_meta("dotseva_empyrean_blessing_turns", 0))
			if eb_turns <= 0 and sp >= 2:
				return {"action": "skill_e", "target": unit}
			if sp >= 1 and (not sp_pressure or sp >= 2):
				var q_target := _pick_dotseva_sg_q_target(unit, sg_dps, bm)
				if q_target != null:
					return {"action": "skill", "target": q_target}
			return {"action": "basic", "target": default_enemy}

		"marina_sky_guardian":
			var ego := MarinaSkyGuardianAbilities.get_ego_sprite(unit, bm)
			var ego_alive := ego != null and ego.is_alive()
			var ego_cc := ego_alive and ego.statuses != null and (ego.statuses.skip_next_turn or ego.statuses.break_status in ["freeze", "imprisonment", "entanglement"])
			if (not ego_alive or ego_cc) and sp >= 2:
				return {"action": "skill_e", "target": unit}
			if int(unit.get_meta("marina_sk_link_turns", 0)) <= 0 and sp >= 1:
				var link_tgt := main_dps if (main_dps != null and main_dps != unit) else unit
				return {"action": "skill", "target": link_tgt}
			return {"action": "basic", "target": default_enemy}

		"dyad":
			var kat := DyadAbilities.get_katarina_sprite(unit, bm)
			var kat_alive := kat != null and kat.is_alive()
			if not kat_alive and sp >= 2:
				return {"action": "skill_e", "target": unit}
			var need_heal: bool = (float(ctx["lowest_hp_ratio"]) < 0.65) or (int(ctx["injured_count"]) >= 2) or (bool(ctx["has_rimes_ascension"]) and float(ctx["lowest_hp_ratio"]) < 0.85 and sp >= 2)
			if need_heal and sp >= 1:
				return {"action": "skill", "target": ctx["lowest_ally"]}
			if kat_alive and kat.get_hp_ratio() < 0.45 and sp >= 2:
				return {"action": "skill_e", "target": unit}
			return {"action": "basic", "target": default_enemy}

		"pusenkov_sky_guardian":
			var rauni := PusenkovSkyGuardianAbilities.get_rauni_sprite(unit, bm)
			if (rauni == null or not rauni.is_alive()) and sp >= 2:
				return {"action": "skill_e", "target": unit}
			if sp >= 1:
				var vuln_tgt := pick_best_enemy(unit, bm, "debuff_missing", "pusenkov_sg_q_vuln_turns")
				return {"action": "skill", "target": vuln_tgt}
			return {"action": "basic", "target": default_enemy}

		"kaori_sky_guardian":
			var lc_stacks := int(unit.get_meta("light_conduit_stacks", 0))
			var kiki := MemospriteSystem.get_sprite(unit, bm)
			var kiki_alive := kiki != null and kiki.is_alive()
			if lc_stacks >= 1 and (not kiki_alive or kiki.get_hp_ratio() < 0.55):
				return {"action": "skill_e", "target": unit}
			if unit.eidolon >= 1 or sp >= 1:
				var prism_tgt := pick_best_enemy(unit, bm, "debuff_missing", "kaori_prism_turns")
				return {"action": "skill", "target": prism_tgt}
			if lc_stacks >= 2:
				return {"action": "skill_e", "target": unit}
			return {"action": "basic", "target": default_enemy}

		"lenskaya_sky_guardian":
			if int(unit.get_meta("lenskaya_enhanced_basic_turns", 0)) > 0:
				return {"action": "enhanced_basic", "target": default_enemy}
			var e1_free := unit.eidolon >= 1 and not unit.has_meta("lenskaya_e1_used")
			var e_cost := 1 if e1_free else 2
			var debuff_tgt := pick_best_enemy(unit, bm, "debuff_missing", "lenskaya_sg_radiance_enemy")
			if sp >= e_cost and default_enemy != null and bool(default_enemy.get_meta("lenskaya_sg_radiance_enemy", false)):
				return {"action": "skill_e", "target": default_enemy}
			if sp >= 1:
				return {"action": "skill", "target": debuff_tgt}
			return {"action": "basic", "target": default_enemy}

		# ======================================================================
		# ФРАКЦИЯ: ПРЕДВЕСТНИКИ ВОЙНЫ (СИЦИР, САРА, МИХАИЛ)
		# ======================================================================
		"sicir":
			var debt := int(unit.get_meta("sicir_debt_stacks", 0))
			var col := int(unit.get_meta("sicir_collector_stacks", 0))
			var e_cost_s := SicirAbilities.get_skill_e_cost(unit, bm)
			var zone_turns := int(unit.get_meta("sicir_lead_storm_turns", 0))
			# 1. Навык Q (0 ОН, не тратит ход!): всегда конвертируем каждые 4 Долга в Коллектор перед атакой
			if debt >= 4:
				return {"action": "skill", "target": unit, "free_action": true}
			# 2. Поддерживаем зону «Свинцовая буря»
			if zone_turns <= 0 and sp >= e_cost_s:
				return {"action": "skill_e", "target": unit}
			# 3. При наличии хотя бы 1 Коллектора обычная базовая скрыта — доступна только Усиленная базовая!
			if col >= 1:
				return {"action": "enhanced_basic", "target": blast_enemy}
			return {"action": "basic", "target": default_enemy}

		"sara_harbinger":
			if int(unit.get_meta("sara_basic_counter", 0)) >= 2:
				return {"action": "enhanced_basic", "target": blast_enemy}
			if sp >= 2:
				return {"action": "skill_e", "target": default_enemy}
			if sp >= 1:
				return {"action": "skill", "target": default_enemy}
			return {"action": "basic", "target": default_enemy}

		"satomi":
			if SatomiAbilities.is_in_antimatter_burst(unit):
				return {"action": "enhanced_basic", "target": blast_enemy}
			if SatomiAbilities.can_use_skill_e(unit):
				return {"action": "skill_e", "target": default_enemy}
			if sp >= 1 and (not sp_pressure or sp >= 2):
				return {"action": "skill", "target": default_enemy}
			return {"action": "basic", "target": default_enemy}

		"jeff_light_devourer":
			var listener := JeffLightDevourerAbilities.get_listener_unit(bm)
			if listener == null and sp >= 1:
				var best_ally: CombatUnit = ctx.get("hypercarry", null)
				if best_ally == null or best_ally == unit or not best_ally.is_alive():
					for a in bm.allies:
						if a != null and a.is_alive() and a != unit:
							best_ally = a
							break
				if best_ally == null:
					best_ally = unit
				return {"action": "skill", "target": best_ally}
			if sp >= 2 and (ctx.get("needs_cleanse_unit", null) != null or sp >= 4):
				return {"action": "skill_e", "target": unit}
			if listener != null:
				return {"action": "enhanced_basic", "target": blast_enemy}
			return {"action": "basic", "target": default_enemy}

		"musienko_light_devourer":
			if MusienkoLightDevourerAbilities.can_use_skill_e(unit, bm):
				return {"action": "skill_e", "target": blast_enemy}
			if MusienkoLightDevourerAbilities.can_use_skill_q(unit, bm) and enemies.size() >= 2:
				return {"action": "skill", "target": default_enemy}
			if MusienkoLightDevourerAbilities.is_enhanced_basic_active(unit):
				return {"action": "enhanced_basic", "target": blast_enemy}
			if MusienkoLightDevourerAbilities.can_use_skill_q(unit, bm):
				return {"action": "skill", "target": default_enemy}
			return {"action": "basic", "target": default_enemy}

		"naama_light_devourer":
			var any_missing_libido := false
			for e in enemies:
				if not NaamaLightDevourerAbilities.has_libido(e):
					any_missing_libido = true
					break
			if sp >= 2 and (any_missing_libido or (unit.eidolon < 2 and not bool(unit.get_meta("naama_ld_trace1_break_ready", false)))):
				return {"action": "skill_e", "target": default_enemy}
			if sp >= 1:
				return {"action": "skill", "target": unit}
			return {"action": "basic", "target": default_enemy}

		"danil_light_devourer":
			var marshal := DanilLightDevourerAbilities.get_marshal_unit(bm)
			if sp >= 2 and (marshal == null or int(marshal.get_meta("danil_ld_marshal_turns", 0)) <= 1):
				return {"action": "skill_e", "target": DanilLightDevourerAbilities.pick_best_marshal(unit, bm)}
			if DanilLightDevourerAbilities.can_use_skill_q(unit, bm):
				return {"action": "skill", "target": default_enemy}
			return {"action": "basic", "target": default_enemy}

		"mikhail":
			if MikhailAbilities.can_use_skill_e(bm) and sp >= 2:
				var any_drain := false
				for e in enemies:
					if bool(e.get_meta("mikhail_life_drain", false)):
						any_drain = true
						break
				if not any_drain:
					return {"action": "skill_e", "target": default_enemy}
			if sp >= 1 and (not sp_pressure or sp >= 2):
				var vis_tgt := pick_best_enemy(unit, bm, "debuff_missing", "mikhail_vision_of_end_turns")
				return {"action": "skill", "target": vis_tgt}
			return {"action": "basic", "target": default_enemy}

		# ======================================================================
		# ФРАКЦИЯ: АНТИМАТЕРИЯ
		# ======================================================================
		"rimes_ascension":
			var paws := RimesAscensionAbilities.get_paws_sprite(unit, bm)
			var paws_alive := paws != null and paws.is_alive()
			if not paws_alive and sp >= 2:
				return {"action": "skill_e", "target": unit}
			if paws_alive:
				var paws_hp_ratio := paws.get_hp_ratio()
				var paws_charge := paws.get_charge() if paws.charge_comp != null else 1.0
				var e_cost_r := 1 if bool(unit.get_meta("trace_1_unlocked", false)) else 2
				if (paws_hp_ratio < 0.45 and sp >= e_cost_r) or (paws_charge < 4.0 and sp >= e_cost_r + 2):
					return {"action": "skill_e", "target": unit}
				if float(ctx["lowest_hp_ratio"]) < 0.20 and int(ctx["critical_count"]) >= 2:
					return {"action": "basic", "target": default_enemy}
			return {"action": "skill", "target": default_enemy}

		"lenskaya_antimatter":
			var stance := String(unit.get_meta("lenskaya_am_stance", "none"))
			match stance:
				"none":
					if sp >= 2:
						return {"action": "skill_e", "target": default_enemy}
					if sp >= 1:
						return {"action": "skill", "target": default_enemy}
					return {"action": "basic", "target": default_enemy}
				"keeper":
					if xaeroh >= 60:
						return {"action": "skill_e", "target": unit}
					if xaeroh >= 30:
						return {"action": "skill", "target": default_enemy}
					return {"action": "enhanced_basic", "target": default_enemy}
				"warrior":
					var in_inv := bool(unit.get_meta("lenskaya_am_in_inverted", false))
					if xaeroh >= 60 and not in_inv:
						return {"action": "skill_e", "target": unit}
					if xaeroh >= 30:
						return {"action": "skill", "target": default_enemy}
					return {"action": "enhanced_basic", "target": default_enemy}
			return {"action": "basic", "target": default_enemy}

		"velzebul":
			var in_offering := bool(unit.get_meta("velzebul_in_offering", false))
			var hearts := int(unit.get_meta("velzebul_sinful_hearts", 0))
			if in_offering:
				# В Подношении базовая атака скрыта, Навык E заблокирован -> бьём Усиленной базовой (0 ОН)!
				return {"action": "enhanced_basic", "target": blast_enemy}
			if hearts < 4 and sp >= 2:
				return {"action": "skill_e", "target": unit}
			if sp >= 1:
				return {"action": "skill", "target": default_enemy}
			return {"action": "basic", "target": default_enemy}

		# ======================================================================
		# ФРАКЦИЯ: ПРАВА АДМИНИСТРАТОРА / КОНСОЛЬ И СЁДЗИ • ЛЕБЕДИНОЕ ОЗЕРО
		# ======================================================================
		"isaac_admin":
			var in_hacked := int(unit.get_meta("isaac_hacked_turns", 0)) > 0
			var e_un_i := bool(unit.get_meta("isaac_admin_e_unlocked", false)) or vectors >= 50
			if in_hacked and sp >= 1:
				return {"action": "skill", "target": blast_enemy}
			if e_un_i and sp >= 1 and int(unit.get_meta("isaac_admin_trace2_atk_turns", 0)) <= 0:
				return {"action": "skill_e", "target": default_enemy}
			if sp >= 1:
				return {"action": "skill", "target": blast_enemy}
			return {"action": "enhanced_basic" if in_hacked else "basic", "target": default_enemy}

		"sara_admin":
			var e_un_s := bool(unit.get_meta("sara_admin_e_unlocked", false)) or vectors >= 30
			if int(unit.get_meta("sara_dev_env_turns", 0)) <= 1 and sp >= 1:
				return {"action": "skill", "target": unit}
			# По реплею с Матвеем ПА: экономим ОН для призыва Х.И.К.И./Копии — Навык E вызывается бесплатно с ульты Сары
			var has_matvey_adm := false
			for _a in bm.allies:
				if _a != null and _a.is_alive() and _a.id == "matvey_admin":
					has_matvey_adm = true
					break
			if not has_matvey_adm and e_un_s and sp >= 3 and not sp_pressure:
				return {"action": "skill_e", "target": unit}
			return {"action": "basic", "target": default_enemy}

		"arseniy_admin":
			var e_un_a := bool(unit.get_meta("arseniy_admin_e_unlocked", false)) or vectors >= 40
			var need_bin_vuln := (default_enemy != null and int(default_enemy.get_meta("arseniy_binary_vuln_turns", 0)) <= 1)
			if e_un_a and sp >= 2 and need_bin_vuln:
				return {"action": "skill_e", "target": unit}
			if sp >= 1 and not sp_pressure:
				return {"action": "skill", "target": default_enemy}
			return {"action": "basic", "target": default_enemy}

		"dasha_admin":
			var e_un_d := bool(unit.get_meta("dasha_admin_e_unlocked", false)) or vectors >= 80
			if e_un_d and sp >= 2 and (int(ctx["team_missing_shield"]) >= 2 or float(ctx["lowest_hp_ratio"]) < 0.70):
				return {"action": "skill_e", "target": unit}
			if int(unit.get_meta("dasha_digital_footprint", 0)) >= 15 and sp >= 1 and (int(ctx["team_missing_shield"]) >= 1 or float(ctx["lowest_hp_ratio"]) < 0.85):
				return {"action": "skill", "target": unit}
			return {"action": "basic", "target": default_enemy}

		"matvey_admin":
			var e_un_ma := bool(unit.get_meta("matvey_admin_e_unlocked", false)) or vectors >= 50
			var hiki_alive := false
			for m_sp in bm.memosprites:
				if m_sp != null and m_sp.id == "hiki_memosprite" and m_sp.is_alive():
					hiki_alive = true
					break
			# По реплею: при 50+ Векторах и 2 ОН сразу призываем Х.И.К.И.
			if e_un_ma and sp >= 2 and not hiki_alive:
				return {"action": "skill_e", "target": unit}
			# Навык Q не тратит ОН и разгоняет запись Х.И.К.И. + стаки Глубокого изучения -> всегда приоритет Q
			return {"action": "skill", "target": default_enemy}

		"lenskaya_admin":
			var e_un_la := bool(unit.get_meta("lenskaya_admin_e_unlocked", false)) or vectors >= 140
			var is_landlord_low: bool = bool(unit.get_meta("server_landlord_active", false)) and unit.stats.hp < unit.stats.max_hp * 0.25
			# По реплею: если сама Арендодатель в минусе — сразу бесплатный Q (не тратить 2 ОН на E)
			if is_landlord_low:
				return {"action": "skill", "target": unit}
			# E (2 ОН) жмём только если бафф +20% макс. ХП не активен и команда просела
			if e_un_la and sp >= 2 and not bool(unit.get_meta("lenskaya_e_hp_buff_active", false)) and float(ctx["lowest_hp_ratio"]) < 0.65:
				return {"action": "skill_e", "target": unit}
			# Бесплатный Q (0 ОН) при просадке ХП или для разгона первых 35 Векторов
			if float(ctx["lowest_hp_ratio"]) < 0.85 or vectors < 35:
				return {"action": "skill", "target": unit}
			# При здоровой команде копим ОН базовой атакой для Сары/Матвея/Раймса
			return {"action": "basic", "target": default_enemy}

		"rimes_admin":
			var e_un_ra := bool(unit.get_meta("rimes_admin_e_unlocked", false)) or vectors >= 55
			var copy_ref: CombatUnit = null
			for m_sp in bm.memosprites:
				if m_sp != null and m_sp.id == "backup_copy_memosprite" and m_sp.is_alive():
					copy_ref = m_sp
					break
			if e_un_ra and sp >= 1 and copy_ref == null:
				var best_a: CombatUnit = null
				for a in bm.allies:
					if a != null and a.is_alive() and a != unit and not (a is Memosprite):
						if a.id == "lenskaya_admin":
							best_a = a
							break
						if best_a == null or a.stats.max_hp > best_a.stats.max_hp:
							best_a = a
				if best_a != null:
					return {"action": "skill_e", "target": best_a}
			if copy_ref != null and copy_ref.get_hp_ratio() < 0.55 and sp >= 2:
				return {"action": "skill_e", "target": copy_ref}
			return {"action": "skill", "target": default_enemy}

		"shoji_swan":
			var s_stance := bm.get_shoji_swan_stance()
			var s_enh := bool(unit.get_meta("shoji_swan_enhanced_basic", false))
			var e_un_sh := bool(unit.get_meta("shoji_swan_e_unlocked", false)) or vectors >= 20
			var q_cd := int(unit.get_meta("shoji_swan_q_cooldown_turns", 0))
			if s_enh:
				return {"action": "enhanced_basic", "target": blast_enemy}
			if s_stance == "virus":
				if e_un_sh and sp >= 1:
					return {"action": "skill_e", "target": unit}
				if sp >= 1:
					return {"action": "skill", "target": blast_enemy}
				return {"action": "basic", "target": default_enemy}
			# В танце (слоты 2-4): Навык Q по КД при >=2 ОН (иначе базовая для ОН)
			if q_cd <= 0 and sp >= 2:
				return {"action": "skill", "target": default_enemy}
			return {"action": "basic", "target": default_enemy}

		# ======================================================================
		# ЭМПИРЕЙЦЫ И ДРУГИЕ 5★ / 5★+ ГЕРОИ
		# ======================================================================
		"sanguinia":
			var guest_tgt := default_enemy
			if guest_tgt != null and not bool(guest_tgt.get_meta("sanguinia_special_guest", false)) and sp >= 2:
				return {"action": "skill_e", "target": guest_tgt}
			if sp >= 2 and main_dps != null and main_dps != unit and int(main_dps.get_meta("sanguinia_prep_atk_turns", 0)) <= 0 and not sp_pressure:
				return {"action": "skill", "target": main_dps}
			return {"action": "basic", "target": default_enemy}

		"dotseva_crimson_tears":
			var z_active := bool(unit.get_meta("doceva_tears_zone_active", false))
			if not z_active and sp >= 2:
				var guard_ally: CombatUnit = main_dps if (main_dps != null and main_dps != unit) else (ctx["lowest_ally"] if ctx["lowest_ally"] != null else unit)
				return {"action": "skill_e", "target": guard_ally}
			if z_active:
				# При дефиците ОН (<= 1) генерируем ОН базовой атакой, иначе бесплатный усиленный Q
				if sp <= 1:
					return {"action": "basic", "target": default_enemy}
				return {"action": "skill", "target": blast_enemy}
			if sp >= 1:
				return {"action": "skill", "target": unit}
			return {"action": "basic", "target": default_enemy}

		"danil_light_devourer":
			var marshal := DanilLightDevourerAbilities.get_marshal_unit(bm)
			if sp >= 2 and (marshal == null or int(marshal.get_meta("danil_ld_marshal_turns", 0)) <= 1):
				return {"action": "skill_e", "target": DanilLightDevourerAbilities.pick_best_marshal(unit, bm)}
			if DanilLightDevourerAbilities.can_use_skill_q(unit, bm):
				return {"action": "skill", "target": default_enemy}
			return {"action": "basic", "target": default_enemy}

		"joan_spirit":
			if not bool(unit.get_meta("joan_spirit_form", false)):
				# До входа в форму духа Жоан ходит автоматически (талант в battle.gd)
				return {"action": "wait_auto", "target": null}
			var regrets := int(unit.get_meta("joan_regret", 0))
			var j_e_cost := 3 if unit.eidolon >= 1 else 4
			if regrets >= j_e_cost:
				return {"action": "skill_e", "target": unit}
			if bm.get_living_enemies().size() >= 4:
				return {"action": "skill", "target": blast_enemy}
			if regrets <= 1:
				return {"action": "joan_enhanced_basic", "target": blast_enemy}
			return {"action": "skill", "target": blast_enemy}

		"katarina":
			if int(unit.get_meta("katarina_just_a_memory_turns", 0)) <= 0 and unit.get_hp_ratio() < 0.50 and sp >= 2:
				return {"action": "skill_e", "target": unit}
			if sp >= 1:
				return {"action": "skill", "target": default_enemy}
			return {"action": "basic", "target": default_enemy}

		"milena":
			var over_t := int(unit.get_meta("milena_overtone_turns", 0))
			if over_t <= 0 and sp >= 2:
				return {"action": "skill_e", "target": unit}
			if over_t <= 1 and sp >= 1 and not sp_pressure:
				return {"action": "skill", "target": unit}
			return {"action": "basic", "target": default_enemy}

		"marina":
			var need_heal_m: bool = float(ctx["lowest_hp_ratio"]) < 0.68 or int(ctx["injured_count"]) >= 2
			if int(ctx["injured_count"]) >= 2 and sp >= 2:
				return {"action": "skill_e", "target": unit}
			if need_heal_m and sp >= 1:
				return {"action": "skill", "target": ctx["lowest_ally"]}
			return {"action": "basic", "target": default_enemy}

		"pusenkov":
			if int(unit.get_meta("basic_counter", 0)) >= 3:
				return {"action": "basic", "target": default_enemy}
			if sp >= 2:
				return {"action": "skill_e", "target": default_enemy}
			if sp >= 1:
				return {"action": "skill", "target": default_enemy}
			return {"action": "basic", "target": default_enemy}

		"jeff":
			var need_heal_j: bool = float(ctx["lowest_hp_ratio"]) < 0.70 or (bool(ctx["has_rimes_ascension"]) and float(ctx["lowest_hp_ratio"]) < 0.85)
			if need_heal_j and sp >= 1 and ctx["lowest_ally"] != null:
				return {"action": "skill", "target": ctx["lowest_ally"]}
			if sp >= 3 and not sp_pressure and not bool(unit.get_meta("jeff_make_noise_active", false)):
				var bass_tgt := pick_best_enemy(unit, bm, "debuff_missing", "jeff_bass_listen_turns")
				if bass_tgt != null and int(bass_tgt.get_meta("jeff_bass_listen_turns", 0)) <= 0:
					return {"action": "skill_e", "target": bass_tgt}
			return {"action": "basic", "target": default_enemy}

		# ======================================================================
		# КЛАССИЧЕСКИЕ 4★ И 5★ ПЕРСОНАЖИ
		# ======================================================================
		"danill":
			var need_heal_d: bool = float(ctx["lowest_hp_ratio"]) < 0.68 or (bool(ctx["has_rimes_ascension"]) and float(ctx["lowest_hp_ratio"]) < 0.85)
			if int(ctx["injured_count"]) >= 2 and sp >= 2:
				return {"action": "skill_e", "target": unit}
			if need_heal_d and sp >= 1 and ctx["lowest_ally"] != null:
				return {"action": "skill", "target": ctx["lowest_ally"]}
			return {"action": "basic", "target": default_enemy}

		"dasha":
			var in_dance := bool(unit.get_meta("circle_dance", false))
			var in_overload := int(unit.get_meta("overload_turns", 0)) > 0
			if not in_dance and sp >= 2 and (int(ctx["team_missing_shield"]) >= 2 or float(ctx["lowest_hp_ratio"]) < 0.75):
				return {"action": "skill_e", "target": unit}
			if in_dance and (in_overload or (sp >= 1 and int(ctx["team_missing_shield"]) >= 1)):
				return {"action": "skill", "target": unit}
			return {"action": "basic", "target": default_enemy}

		"sara":
			if sp >= 2 and main_dps != null and main_dps != unit and not sp_pressure:
				return {"action": "skill_e", "target": main_dps}
			if sp >= 1 and main_dps != null and main_dps != unit and not sp_pressure:
				return {"action": "skill", "target": main_dps}
			return {"action": "basic", "target": default_enemy}

		"arseniy":
			var in_nd := ArseniyAbilities.is_new_development(unit)
			var q_free := not ArseniyAbilities.skill_q_costs_sp(unit)
			if not in_nd and sp >= 2:
				return {"action": "skill_e", "target": unit}
			if in_nd:
				if sp >= 1 and main_dps != null and main_dps != unit:
					return {"action": "skill", "target": main_dps}
				return {"action": "basic", "target": default_enemy}
			if q_free or sp >= 1:
				return {"action": "skill_multi", "targets": pick_multi_enemies(unit, bm, 3)}
			return {"action": "basic", "target": default_enemy}

		"kaori":
			var shuriken = unit.get_meta("e_shuriken_target") if unit.has_meta("e_shuriken_target") else null
			if shuriken is CombatUnit and shuriken.is_alive():
				return {"action": "skill_e", "target": shuriken}
			if bool(unit.get_meta("weakness_concentration", false)):
				return {"action": "basic", "target": default_enemy}
			if sp >= 2:
				return {"action": "skill_e", "target": default_enemy}
			if sp >= 1:
				return {"action": "skill", "target": default_enemy}
			return {"action": "basic", "target": default_enemy}

		"shoji":
			if sp >= 1 and not sp_pressure:
				var burn_tgt := pick_best_enemy(unit, bm, "debuff_missing", "shoji_burn_turns")
				if burn_tgt != null and int(burn_tgt.get_meta("shoji_burn_turns", 0)) <= 0:
					return {"action": "skill_e", "target": burn_tgt}
				return {"action": "skill", "target": blast_enemy}
			return {"action": "basic", "target": default_enemy}

		"vika":
			if int(unit.get_meta("vika_awakening_turns", 0)) <= 0 and sp >= 2:
				return {"action": "skill_e", "target": unit}
			if sp >= 1:
				return {"action": "skill", "target": default_enemy}
			return {"action": "basic", "target": default_enemy}

		"dotseva":
			var in_fog := int(unit.get_meta("dotseva_fog_turns", 0)) > 0
			if not in_fog and sp >= 2:
				return {"action": "skill_e", "target": unit}
			if in_fog:
				return {"action": "skill", "target": blast_enemy}
			if sp >= 1:
				return {"action": "skill", "target": blast_enemy}
			return {"action": "basic", "target": default_enemy}

		"naama":
			var has_intox_n := false
			var need_dot_vuln_n := false
			for en in bm.get_living_enemies():
				if en != null and en.is_alive() and int(en.get_meta("naama_intox_stacks", 0)) > 0:
					has_intox_n = true
					if int(en.get_meta("naama_dot_vuln_turns", 0)) <= 0:
						need_dot_vuln_n = true
			var e4_free_n := bool(unit.get_meta("naama_e4_free_skill", false))
			var close_to_ult_n := (unit.max_energy > 0.0 and unit.energy < unit.max_energy and unit.energy >= unit.max_energy - 35.0)
			if has_intox_n and (e4_free_n or (sp >= 2 and not sp_pressure and (need_dot_vuln_n or close_to_ult_n))):
				return {"action": "skill_e", "target": default_enemy}
			if sp >= 1 and not sp_pressure:
				return {"action": "skill", "target": blast_enemy}
			return {"action": "basic", "target": default_enemy}

		"lenskaya":
			var in_stinger_l := int(unit.get_meta("lenskaya_stinger_turns", 0)) > 0
			if in_stinger_l:
				var has_bounty_on_best := (default_enemy != null and int(default_enemy.get_meta("lenskaya_bounty_turns", 0)) > 0)
				if not has_bounty_on_best and sp >= 1:
					return {"action": "skill", "target": default_enemy}
				return {"action": "basic", "target": default_enemy}
			if sp >= 1:
				return {"action": "skill", "target": blast_enemy}
			return {"action": "basic", "target": default_enemy}

		"rimes":
			var in_iso := unit.has_meta("rimes_isolation_target")
			if not in_iso and _has_other_living_hero(unit, bm) and sp >= 2:
				# Если у цели ещё мало дебаффов на старте — сначала Q, чтобы саппорты-дебафферы успели наложить срезы до Изоляции
				var tgt_debuffs: int = int(bm.get_unit_debuff_count(default_enemy)) if default_enemy != null else 0
				if tgt_debuffs < 2 and int(unit.get_meta("rimes_talent_stacks", 0)) >= 3 and sp >= 3:
					return {"action": "skill", "target": default_enemy}
				return {"action": "skill_e", "target": default_enemy}
			if sp >= 1:
				return {"action": "skill", "target": default_enemy}
			return {"action": "basic", "target": default_enemy}

		"isaac":
			var th_stacks := int(unit.get_meta("isaac_theory_stacks", 0))
			if th_stacks >= 8 and (unit.eidolon >= 2 or sp >= 1) and main_dps != null:
				return {"action": "skill", "target": main_dps}
			if sp >= 2 and not sp_pressure:
				return {"action": "skill_e", "target": default_enemy}
			if sp >= 1:
				return {"action": "skill", "target": default_enemy}
			return {"action": "basic", "target": default_enemy}

		"keloist":
			if sp >= 2 and _has_other_living_hero(unit, bm) and (float(ctx["lowest_hp_ratio"]) < 0.75 or int(ctx["team_missing_shield"]) >= 2):
				var shield_ally: CombatUnit = main_dps if (main_dps != null and main_dps != unit) else ctx["lowest_ally"]
				if shield_ally != null and shield_ally != unit:
					return {"action": "skill_e", "target": shield_ally}
			if sp >= 1 and not sp_pressure:
				return {"action": "skill", "target": default_enemy}
			return {"action": "basic", "target": default_enemy}

		"musienko":
			var in_anni := unit.has_meta("musienko_annihilation_active")
			if not in_anni and sp >= 2:
				return {"action": "skill_e", "target": unit}
			if sp >= 1:
				return {"action": "skill", "target": blast_enemy}
			return {"action": "basic", "target": default_enemy}

		"joan":
			if sp >= 3 and not sp_pressure:
				return {"action": "skill", "target": default_enemy}
			if sp >= 4 and int(unit.get_meta("joan_coffee_liqueur_stacks", 0)) <= 0:
				return {"action": "skill_e", "target": default_enemy}
			return {"action": "basic", "target": default_enemy}

		"valramors":
			if sp >= 1 and ctx["needs_cleanse_unit"] != null:
				return {"action": "skill_e", "target": ctx["needs_cleanse_unit"]}
			if main_dps != null and main_dps != unit and not bool(main_dps.get_meta("valramors_corruption_transfer", false)) and sp >= 1:
				return {"action": "skill_e", "target": main_dps}
			if sp >= 1 and not sp_pressure:
				return {"action": "skill", "target": default_enemy}
			return {"action": "basic", "target": default_enemy}

		_:
			if sp >= 1 and not sp_pressure:
				return {"action": "skill", "target": default_enemy}
			return {"action": "basic", "target": default_enemy}

static func _pick_dotseva_sg_q_target(dotseva: CombatUnit, sg_dps: CombatUnit, bm: BattleManager) -> CombatUnit:
	if sg_dps != null and sg_dps != dotseva and sg_dps.is_alive():
		return sg_dps
	for a in bm.get_all_allies_and_memosprites(true):
		if a != null and a != dotseva and a.is_alive() and DotsevaSkyGuardianAbilities.is_sky_guardian(a):
			return a
	return dotseva

# ==============================================================================
# 4. СВЕРХСПОСОБНОСТИ (ТАЙМИНГ И ВЫБОР ЦЕЛИ)
# ==============================================================================
static func should_cast_ultimate(unit: CombatUnit, bm: BattleManager) -> bool:
	if unit == null or not unit.is_alive() or not unit.is_ally or (unit is Memosprite):
		return false
	if bm.get_living_enemies().is_empty():
		return false
	if unit.statuses != null and (unit.statuses.skip_next_turn or unit.statuses.break_status in ["freeze", "imprisonment", "entanglement"]):
		return false
	if int(unit.get_meta("beel_starvation_turns", 0)) > 0:
		return false
	if bool(unit.get_meta("charmed_by_naama", false)):
		return false
	if unit.id == ArseniyAbilities.ID and not ArseniyAbilities.is_new_development(unit):
		return false
	if unit.id == "dasha" and not bool(unit.get_meta("circle_dance", false)):
		return false
	if unit.id == "velzebul" and int(unit.get_meta("velzebul_sinful_hearts", 0)) < 4:
		return false
	if unit.id == "satomi" and not SatomiAbilities.can_use_ultimate(unit):
		return false
	if unit.id == "joan_spirit":
		var in_sp := bool(unit.get_meta("joan_spirit_form", false))
		var req := 8 if in_sp else 12
		return int(unit.get_meta("joan_last_wish", 0)) >= req
	if unit.id == "rimes_ascension":
		return float(unit.get_meta("crescendo_stacks", 0.0)) >= 100.0
	if unit.max_energy <= 0.0 or unit.energy < unit.max_energy:
		return false

	var ctx := analyze_context(bm)

	if unit.id in PURE_HEAL_ULT_IDS:
		if float(ctx["lowest_hp_ratio"]) > 0.78 and not bool(ctx["has_rimes_ascension"]):
			return false

	if unit.id == "matvey_sky_guardian":
		if not bool(unit.get_meta("memosprites_summoned", false)):
			return true
		# Перед Ультой Матвей должен переключиться на Хикари в свой ход
		if String(unit.get_meta("active_memosprite", "rimes")) == "rimes":
			return false
		return true

	return true

static func pick_ultimate_target(unit: CombatUnit, bm: BattleManager) -> CombatUnit:
	var ctx := analyze_context(bm)
	if unit == null:
		return pick_best_enemy(null, bm, "default")
	match unit.id:
		"naama_light_devourer":
			return NaamaLightDevourerAbilities.pick_best_ult_target(unit, bm)
		"dotseva_sky_guardian":
			var sg_dps: CombatUnit = ctx["sg_dps"]
			if sg_dps != null and sg_dps != unit:
				return sg_dps
			return DotsevaSkyGuardianAbilities.pick_best_ally(unit, bm)
		"isaac", "sara", "sanguinia":
			return ctx["main_dps"] if ctx["main_dps"] != null else unit
		"isaac_admin", "lenskaya_sky_guardian", "sara_admin", "dasha", "dasha_admin", "milena", "lenskaya_admin":
			return unit
		"matvey_admin":
			var best_sl: CombatUnit = null
			for a in bm.allies:
				if a != null and a.is_alive() and a != unit and not (a is Memosprite):
					if a.id == "lenskaya_admin":
						return a
					if best_sl == null or a.stats.max_hp > best_sl.stats.max_hp:
						best_sl = a
			return best_sl if best_sl != null else unit
		"rimes_admin":
			var best_ra: CombatUnit = null
			for a in bm.allies:
				if a != null and a.is_alive() and not (a is Memosprite):
					if a.id == "matvey_admin":
						return a
					if best_ra == null or a.stats.max_hp > best_ra.stats.max_hp:
						best_ra = a
			return best_ra if best_ra != null else unit
		"danill", "marina", "jeff", "dotseva_crimson_tears":
			return ctx["lowest_ally"] if ctx["lowest_ally"] != null else unit
		_:
			return pick_best_enemy(unit, bm, "blast_center" if unit.id in ["katarina", "shoji_swan"] else "default")

static func pick_lenskaya_am_ult_choice(unit: CombatUnit, bm: BattleManager, forms_only: bool = false) -> String:
	var xaeroh := bm.get_xaeroh()
	var stance := String(unit.get_meta("lenskaya_am_stance", "none"))
	if forms_only:
		return "keeper" if xaeroh < 60 else "warrior"
	if stance == "none" and xaeroh < 40:
		return "keeper"
	return "supernova"

# ==============================================================================
# 5. ОСОБЫЕ КНОПКИ И ДУХИ ПАМЯТИ (БЕЗ ЗАДЕРЖЕК!)
# ==============================================================================
static func should_activate_chorus(bm: BattleManager) -> bool:
	if not bm.chorus_unlocked or bm.chorus_charges < 12:
		return false
	if bm.get_living_enemies().is_empty():
		return false
	return true

static func pick_chorus_target(bm: BattleManager) -> CombatUnit:
	var dps := pick_main_dps(bm)
	if dps != null and dps.is_alive():
		return dps
	for a in bm.allies:
		if a != null and a.is_alive() and not (a is Memosprite):
			return a
	return null

static func pick_leopard_date_candidate(candidates: Array[CombatUnit]) -> CombatUnit:
	var best: CombatUnit = null
	var best_hp: float = -1.0
	for c in candidates:
		if c == null or not c.is_alive():
			continue
		var eff_hp := c.stats.hp
		if c is Memosprite and c.stats.hp >= 6000.0:
			eff_hp *= 1.15
		if eff_hp > best_hp:
			best_hp = eff_hp
			best = c
	return best

static func pick_rimes_special_target(rimes: Memosprite, bm: BattleManager) -> CombatUnit:
	return pick_best_enemy(rimes, bm, "execute_low_hp")

static func pick_hikari_clouds_away_target(hikari: Memosprite, bm: BattleManager) -> CombatUnit:
	var matvey := MatveySkyGuardianAbilities.get_matvey_unit(bm)
	if matvey != null and matvey.is_alive():
		return matvey
	return pick_main_dps(bm)

static func pick_ego_reality_target(ego: Memosprite, bm: BattleManager) -> CombatUnit:
	return pick_best_enemy(ego, bm, "debuff_missing", "ego_reality_vuln_turns")
