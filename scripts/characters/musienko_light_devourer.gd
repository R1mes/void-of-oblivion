class_name MusienkoLightDevourerAbilities
extends RefCounted

const ID: String = "musienko_light_devourer"
const MAX_ENERGY: float = 180.0
const SKILL_Q_ZERO_COST: int = 30
const SKILL_E_ZERO_COST: int = 45
const ZONE_DEFAULT_TURNS: int = 3
const TALENT_ZERO_STEP: int = 15
const TALENT_MAX_STACKS: int = 10
const TALENT_BREAK_PER_STACK: float = 0.03

static func create_unit(eidolon: int = 0) -> CombatUnit:
	var unit := CombatUnit.new()
	unit.setup_from_template({
		"id": ID,
		"name": "Мусиенко • Пожиратель света",
		"element": CombatConstants.Element.WIND,
		"path": CombatConstants.Path.DESTRUCTION,
		"is_ally": true,
		"eidolon": eidolon,
		"max_energy": MAX_ENERGY,
		"stats": {
			"hp": 2650,
			"atk": 2150,
			"def": 760,
			"spd": 106,
			"crit_rate": 0.05,
			"crit_dmg": 0.50,
			"effect_hit_rate": 0.0,
			"effect_res": 0.0,
			"break_effect": 0.50,
			"weakness_efficiency": 0.0,
			"damage_bonus": 0.0,
		},
	})
	unit.max_energy = MAX_ENERGY
	unit.energy = 0.0
	unit.set_meta("musienko_ld_zone_turns", 0)
	unit.set_meta("musienko_ld_talent_stacks", 0)
	unit.set_meta("musienko_ld_talent_turns", 0)
	unit.set_meta("musienko_ld_zero_spent_rem", 0)
	unit.set_meta("musienko_ld_e1_spd_applied", 0.0)
	unit.set_meta("musienko_ld_trace3_atk_pct", 0.0)
	unit.set_meta("musienko_ld_trace3_tgh_pct", 0.0)
	return unit

static func is_zone_active(unit: CombatUnit) -> bool:
	return unit != null and unit.is_alive() and int(unit.get_meta("musienko_ld_zone_turns", 0)) > 0

static func is_enhanced_basic_active(unit: CombatUnit) -> bool:
	# След 1: Пока активна зона, Базовая атака Мусиенко • Пожирателя света Усиливается.
	return is_zone_active(unit)

static func can_use_skill_q(unit: CombatUnit, bm: BattleManager) -> bool:
	if unit == null or bm == null:
		return false
	return bm.get_xaeroh() >= SKILL_Q_ZERO_COST

static func can_use_skill_e(unit: CombatUnit, bm: BattleManager) -> bool:
	if unit == null or bm == null:
		return false
	return bm.get_xaeroh() >= SKILL_E_ZERO_COST

static func get_talent_break_bonus(unit: CombatUnit) -> float:
	if unit == null or unit.id != ID:
		return 0.0
	if int(unit.get_meta("musienko_ld_talent_turns", 0)) <= 0:
		return 0.0
	return float(clampi(int(unit.get_meta("musienko_ld_talent_stacks", 0)), 0, TALENT_MAX_STACKS)) * TALENT_BREAK_PER_STACK

static func get_converted_be_from_crit_dmg(unit: CombatUnit) -> float:
	if unit == null or unit.id != ID:
		return 0.0
	var total_cd: float = maxf(0.0, unit.stats.get_effective_crit_dmg(unit.statuses))
	if unit.has_meta("antimatter_crit_dmg_turns") and int(unit.get_meta("antimatter_crit_dmg_turns", 0)) > 0:
		total_cd += float(unit.get_meta("antimatter_crit_dmg_bonus", 0.0))
	if unit.has_meta("musienko_ld_external_cd_buff"):
		total_cd += float(unit.get_meta("musienko_ld_external_cd_buff", 0.0))
	return maxf(0.0, total_cd / 3.0)

static func get_e2_crit_rate_bonus(unit: CombatUnit) -> float:
	if unit == null or unit.id != ID or unit.eidolon < 2:
		return 0.0
	return maxf(0.0, unit.get_effective_be() * 0.20)

static func get_break_crit_dmg_bonus(unit: CombatUnit) -> float:
	if unit == null or unit.id != ID or unit.eidolon < 2:
		return 0.0
	return 1.00 if unit.eidolon >= 6 else 0.40

static func roll_break_crit(unit: CombatUnit) -> Dictionary:
	if unit == null or unit.id != ID or unit.eidolon < 2:
		return {"crit": false, "mult": 1.0}
	var cr: float = clampf(unit.stats.crit_rate + get_e2_crit_rate_bonus(unit) + float(unit.get_meta("musienko_ld_external_cr_buff", 0.0)), 0.0, 1.0)
	var is_crit: bool = randf() < cr
	if is_crit:
		return {"crit": true, "mult": 1.0 + get_break_crit_dmg_bonus(unit)}
	return {"crit": false, "mult": 1.0}

static func sync_dynamic_auras(unit: CombatUnit, bm: BattleManager) -> void:
	if unit == null or unit.id != ID or bm == null:
		return
	# След 3: За каждого союзника Пожирателя света в команде (кроме себя) СА +20%, урон по стойкости +25%
	var other_ld: int = 0
	for a in bm.allies:
		if a != null and a != unit and a.id != ID:
			if FactionSystem.FACTIONS.has("light_devourers") and a.id in FactionSystem.FACTIONS["light_devourers"].members:
				other_ld += 1
	unit.set_meta("musienko_ld_trace3_atk_pct", float(other_ld) * 0.20)
	unit.set_meta("musienko_ld_trace3_tgh_pct", float(other_ld) * 0.10)

	# Динамическая синхронизация командных баффов Крит. урона для конвертации Таланта (0.5% ЭП за 1% КУ)
	var ext_cd: float = 0.0
	var velz := bm.get_velzebul_unit()
	if velz != null and velz.is_alive():
		var z_tiers: int = mini(6, int(floor(float(bm.get_xaeroh()) / 30.0)))
		ext_cd += float(z_tiers) * 0.10
	var sara_h := bm.get_sara_harbinger_unit()
	if sara_h != null and sara_h.is_alive() and sara_h.eidolon >= 1 and int(sara_h.get_meta("sara_immersion_stacks", 0)) >= 30:
		ext_cd += 0.60
	var marina_sg := bm.get_marina_sky_guardian_unit()
	if marina_sg != null and marina_sg.is_alive():
		if bm.has_method("is_unit_in_marina_link") and bm.is_unit_in_marina_link(unit):
			ext_cd += 0.20
	if bm.battle_mode == "planar_rebellion_hq":
		ext_cd += 0.30
	unit.set_meta("musienko_ld_external_cd_buff", ext_cd)

	# Синхронизация командных баффов КШ для E2 (крит пробития/суперпробития)
	var ext_cr: float = 0.0
	if velz != null and velz.is_alive():
		var z_tiers_cr: int = mini(6, int(floor(float(bm.get_xaeroh()) / 30.0)))
		ext_cr += float(z_tiers_cr) * 0.05
	if sara_h != null and sara_h.is_alive() and sara_h.eidolon >= 1 and int(sara_h.get_meta("sara_immersion_stacks", 0)) >= 30:
		ext_cr += 0.20
	var active_factions: Dictionary = bm.get_meta("active_factions", {})
	var doomed_c: int = int(active_factions.get("doomed", 0))
	if doomed_c >= 3:
		ext_cr += 0.30
	elif doomed_c >= 2:
		ext_cr += 0.15
	unit.set_meta("musienko_ld_external_cr_buff", ext_cr)

static func sync_zone_effects(unit: CombatUnit, bm: BattleManager) -> void:
	if bm == null:
		return
	var active: bool = is_zone_active(unit)

	# 1. Эффективность пробития стойкости: +10% всем союзникам (вкл. духов памяти), +20% самому Мусиенко
	for ally in bm.get_all_allies_and_memosprites(false):
		if ally == null:
			continue
		var desired_we: float = 0.0
		if active and ally.is_alive():
			desired_we = 0.20 if ally == unit else 0.10
		var applied_we: float = float(ally.get_meta("musienko_ld_zone_we_applied", 0.0))
		var delta_we: float = desired_we - applied_we
		if absf(delta_we) > 0.0001:
			ally.stats.weakness_efficiency += delta_we
			ally.set_meta("musienko_ld_zone_we_applied", desired_we)

	# 2. Эйдолон 1: Пока активна зона, СКР Мусиенко +30%
	if unit != null:
		var desired_spd: float = 0.30 if (active and unit.eidolon >= 1) else 0.0
		var applied_spd: float = float(unit.get_meta("musienko_ld_e1_spd_applied", 0.0))
		var delta_spd: float = desired_spd - applied_spd
		if absf(delta_spd) > 0.0001:
			if delta_spd > 0.0:
				unit.add_speed_modifier(delta_spd, 0.0)
			else:
				unit.remove_speed_modifier(-delta_spd, 0.0)
			unit.set_meta("musienko_ld_e1_spd_applied", desired_spd)
			bm.action_order_changed.emit()

	# 3. Эйдолон 4: В зоне «Молчание Бытия» защита противников понижается на 30% (не стакается)
	var e4_active: bool = active and unit != null and unit.eidolon >= 4
	for enemy in bm.enemies:
		if enemy != null:
			enemy.set_meta("musienko_ld_e4_def_shred", e4_active)

static func apply_battle_start(unit: CombatUnit, bm: BattleManager) -> void:
	if unit == null or not unit.is_alive() or bm == null:
		return
	sync_dynamic_auras(unit, bm)
	var t3_pct: float = float(unit.get_meta("musienko_ld_trace3_atk_pct", 0.0))
	var t3_tgh: float = float(unit.get_meta("musienko_ld_trace3_tgh_pct", 0.0))
	if t3_pct > 0.0:
		bm.log_message("🌑 [След 3 Мусиенко • Пожирателя света] СА +%d%% и урон по стойкости +%d%% за союзников «Пожирателей света»!" % [int(round(t3_pct * 100.0)), int(round(t3_tgh * 100.0))])
	bm.unit_updated.emit(unit)

static func apply_technique(unit: CombatUnit, bm: BattleManager) -> void:
	if unit == null or not unit.is_alive() or bm == null:
		return
	sync_dynamic_auras(unit, bm)
	bm.log_message("🌪️ Техника Мусиенко • Пожирателя света: 150%% СА ветряного урона и 30 урона стойкости всем врагам, +15 Зеро!")
	bm.add_xaeroh(15)
	unit.set_meta("current_hit_toughness", 30.0)
	for enemy in bm.get_living_enemies():
		if enemy == null or not enemy.is_alive():
			continue
		var res := bm.calc_dmg(unit, enemy, 1.50, 0.0, false, 0.0, 0.0, false, true, "Technique")
		bm.deal_damage(enemy, float(res.get("damage", 0.0)), unit, CombatConstants.Element.WIND, bool(res.get("crit", false)), "Technique")
		ToughnessSystem.apply_weakness_hit(unit, enemy, bm, 30.0 / 30.0)
	unit.remove_meta("current_hit_toughness")
	bm.unit_updated.emit(unit)

static func on_zero_spent(unit: CombatUnit, amount: int, bm: BattleManager) -> void:
	if unit == null or unit.id != ID or not unit.is_alive() or amount <= 0:
		return
	var rem: int = int(unit.get_meta("musienko_ld_zero_spent_rem", 0)) + amount
	var gained: int = int(rem / TALENT_ZERO_STEP)
	rem = rem % TALENT_ZERO_STEP
	unit.set_meta("musienko_ld_zero_spent_rem", rem)
	if gained > 0:
		var old_stacks: int = int(unit.get_meta("musienko_ld_talent_stacks", 0))
		var new_stacks: int = mini(TALENT_MAX_STACKS, old_stacks + gained)
		unit.set_meta("musienko_ld_talent_stacks", new_stacks)
		unit.set_meta("musienko_ld_talent_turns", 2)
		if bm != null and bm.current_unit == unit:
			unit.set_meta("musienko_ld_talent_skip_tick", true)
		if bm != null:
			bm.log_message("🌑 [Талант Мусиенко • Пожирателя света] Потрачено Зеро: урон пробития +%d%% (%d/%d ур., 2 х.)!" % [new_stacks * 3, new_stacks, TALENT_MAX_STACKS])
			bm.unit_updated.emit(unit)

static func tick_turn_start(unit: CombatUnit, bm: BattleManager) -> void:
	if unit == null or unit.id != ID:
		return
	sync_dynamic_auras(unit, bm)
	# Зона «Молчание Бытия»: уменьшается на 1 в начале каждого хода Мусиенко • Пожирателя света
	var z_turns: int = int(unit.get_meta("musienko_ld_zone_turns", 0))
	if z_turns > 0:
		z_turns -= 1
		unit.set_meta("musienko_ld_zone_turns", z_turns)
		if z_turns <= 0:
			sync_zone_effects(unit, bm)
			if bm != null:
				bm.log_message("🌑 Зона «Молчание Бытия» Мусиенко • Пожирателя света завершилась.")
		else:
			sync_zone_effects(unit, bm)
			if bm != null:
				bm.log_message("🌑 Зона «Молчание Бытия»: осталось %d ход(а)." % z_turns)

	# Стаки Таланта (2 хода)
	var t_turns: int = int(unit.get_meta("musienko_ld_talent_turns", 0))
	if t_turns > 0:
		if bool(unit.get_meta("musienko_ld_talent_skip_tick", false)):
			unit.set_meta("musienko_ld_talent_skip_tick", false)
		else:
			t_turns -= 1
			unit.set_meta("musienko_ld_talent_turns", t_turns)
			if t_turns <= 0:
				unit.set_meta("musienko_ld_talent_stacks", 0)
				if bm != null:
					bm.log_message("🌑 Стаки Таланта Мусиенко • Пожирателя света истекли.")
	if bm != null:
		bm.unit_updated.emit(unit)

static func on_death(unit: CombatUnit, bm: BattleManager) -> void:
	if unit == null or unit.id != ID:
		return
	unit.set_meta("musienko_ld_zone_turns", 0)
	sync_zone_effects(unit, bm)

static func on_enemy_weakness_broken(target: CombatUnit, bm: BattleManager) -> void:
	if bm == null or target == null:
		return
	var mus := bm.get_musienko_light_devourer_unit()
	if mus == null or not mus.is_alive():
		return
	# Эйдолон 6: Когда пробивается уязвимость противника, восстанавливается 10 единиц Зеро
	if mus.eidolon >= 6:
		bm.add_xaeroh(10)
		bm.log_message("🌑 [Э6 Мусиенко • Пожирателя света] Пробитие уязвимости %s восстановило +10 Зеро!" % target.display_name)
		bm.unit_updated.emit(mus)

static func on_enemy_toughness_recovered(enemy: CombatUnit, bm: BattleManager) -> void:
	if bm == null or enemy == null or not enemy.is_alive():
		return
	var mus := bm.get_musienko_light_devourer_unit()
	if mus == null or not mus.is_alive() or mus.eidolon < 6:
		return
	# Эйдолон 6: Когда противник восстанавливает свою Стойкость, Мусиенко наносит ему урон = 150% от его урона пробития
	sync_dynamic_auras(mus, bm)
	var dmg: float = DamageCalculator.calc_break_damage(mus, enemy, 1.50, CombatConstants.Element.WIND)
	var crit_res := roll_break_crit(mus)
	var is_crit: bool = bool(crit_res.get("crit", false))
	dmg *= float(crit_res.get("mult", 1.0))
	bm.deal_damage(enemy, dmg, mus, CombatConstants.Element.WIND, is_crit, "Break")
	bm.log_message("💥 [Э6 Мусиенко • Пожирателя света] %s восстановил стойкость и получил %d урона пробития (150%%)%s!" % [enemy.display_name, int(dmg), " [КРИТ!]" if is_crit else ""])

static func execute_basic_attack(attacker: CombatUnit, target: CombatUnit, bm: BattleManager) -> void:
	sync_dynamic_auras(attacker, bm)
	if target == null or not target.is_alive():
		var living := bm.get_living_enemies()
		if living.is_empty():
			return
		target = living[0]

	var t3_tgh_mult: float = 1.0 + float(attacker.get_meta("musienko_ld_trace3_tgh_pct", 0.0))
	if is_enhanced_basic_active(attacker):
		# Усиленная Базовая атака: 150% СА (30 ст.) цели + 80% СА (10 ст.) 2 соседям, +10 Зеро
		bm.log_message("🌪️ %s применяет Усиленную базовую атаку по %s (150%% / 80%% СА, +10 Зеро)!" % [attacker.display_name, target.display_name])
		var adjacent: Array[CombatUnit] = bm.get_adjacent_enemies(target)

		attacker.set_meta("current_hit_toughness", 30.0 * t3_tgh_mult)
		var res_main := bm.calc_dmg(attacker, target, 1.50, 0.0, false, 0.0, 0.0, false, true, "EnhancedBasic")
		bm.deal_damage(target, float(res_main.get("damage", 0.0)), attacker, CombatConstants.Element.WIND, bool(res_main.get("crit", false)), "EnhancedBasic")
		ToughnessSystem.apply_weakness_hit(attacker, target, bm, 30.0 / 30.0)

		attacker.set_meta("current_hit_toughness", 10.0 * t3_tgh_mult)
		for adj in adjacent:
			if adj != null and adj.is_alive():
				var res_adj := bm.calc_dmg(attacker, adj, 0.80, 0.0, false, 0.0, 0.0, false, true, "EnhancedBasic")
				bm.deal_damage(adj, float(res_adj.get("damage", 0.0)), attacker, CombatConstants.Element.WIND, bool(res_adj.get("crit", false)), "EnhancedBasic")
				ToughnessSystem.apply_weakness_hit(attacker, adj, bm, 10.0 / 30.0)
		attacker.remove_meta("current_hit_toughness")

		bm.add_xaeroh(10)
		bm.gain_skill_point()
		bm.gain_energy_with_err(attacker, 20.0)
		return

	# Обычная Базовая атака: 160% СА, 15 ст. одиночной цели
	attacker.set_meta("current_hit_toughness", 15.0 * t3_tgh_mult)
	bm.log_message("⚔ %s применяет Базовую атаку по %s (160%% СА)!" % [attacker.display_name, target.display_name])
	var res := bm.calc_dmg(attacker, target, 1.60, 0.0, false, 0.0, 0.0, false, true, "Basic")
	bm.deal_damage(target, float(res.get("damage", 0.0)), attacker, CombatConstants.Element.WIND, bool(res.get("crit", false)), "Basic")
	ToughnessSystem.apply_weakness_hit(attacker, target, bm, 15.0 / 30.0)
	attacker.remove_meta("current_hit_toughness")

	bm.gain_skill_point()
	bm.gain_energy_with_err(attacker, 20.0)

static func execute_skill_q(attacker: CombatUnit, _target: CombatUnit, bm: BattleManager) -> bool:
	sync_dynamic_auras(attacker, bm)
	if not bm.spend_xaeroh(SKILL_Q_ZERO_COST, attacker):
		bm.log_message("Недостаточно Зеро для Навыка Q Мусиенко • Пожирателя света (нужно %d Зеро)!" % SKILL_Q_ZERO_COST)
		return false

	bm.log_message("🌪️ %s применяет Навык Q (-%d Зеро): 200%% СА ветряного урона всем противникам!" % [attacker.display_name, SKILL_Q_ZERO_COST])
	var t3_tgh_mult: float = 1.0 + float(attacker.get_meta("musienko_ld_trace3_tgh_pct", 0.0))
	attacker.set_meta("current_hit_toughness", 20.0 * t3_tgh_mult)
	for enemy in bm.get_living_enemies():
		if enemy == null or not enemy.is_alive():
			continue
		var res := bm.calc_dmg(attacker, enemy, 2.00, 0.0, false, 0.0, 0.0, false, true, "Skill")
		bm.deal_damage(enemy, float(res.get("damage", 0.0)), attacker, CombatConstants.Element.WIND, bool(res.get("crit", false)), "Skill")
		ToughnessSystem.apply_weakness_hit(attacker, enemy, bm, 20.0 / 30.0)
	attacker.remove_meta("current_hit_toughness")
	bm.gain_energy_with_err(attacker, 30.0)
	return true

static func execute_skill_e(attacker: CombatUnit, target: CombatUnit, bm: BattleManager) -> bool:
	sync_dynamic_auras(attacker, bm)
	if not bm.spend_xaeroh(SKILL_E_ZERO_COST, attacker):
		bm.log_message("Недостаточно Зеро для Навыка E Мусиенко • Пожирателя света (нужно %d Зеро)!" % SKILL_E_ZERO_COST)
		return false

	if target == null or not target.is_alive():
		var living := bm.get_living_enemies()
		if living.is_empty():
			return true
		target = living[0]

	var adjacent: Array[CombatUnit] = bm.get_adjacent_enemies(target)
	bm.log_message("🌪️ %s применяет Навык E (-%d Зеро) по %s: 280%% СА цели (30 ст.) и 150%% СА соседям (10 ст.)!" % [attacker.display_name, SKILL_E_ZERO_COST, target.display_name])

	# Главная цель: 280% СА, 30 ст. + прямой урон пробития 150% (+50% урона по пробитым целям)
	var zone_on: bool = is_zone_active(attacker)
	var t3_tgh_mult: float = 1.0 + float(attacker.get_meta("musienko_ld_trace3_tgh_pct", 0.0))
	var zone_final_mult: float = 1.10 if zone_on else 1.0
	var main_has_wind: bool = CombatConstants.element_matches_weakness(CombatConstants.Element.WIND, target.weaknesses)
	var main_tgh: float = 30.0 if (zone_on or main_has_wind) else (30.0 * 0.70)
	var main_broken_bonus: float = 0.50 if (target.statuses.toughness_broken or target.toughness <= 0.0) else 0.0
	attacker.set_meta("current_hit_toughness", main_tgh * t3_tgh_mult)
	var res_main := bm.calc_dmg(attacker, target, 2.80, main_broken_bonus, false, 0.0, 0.0, false, true, "Skill")
	bm.deal_damage(target, float(res_main.get("damage", 0.0)), attacker, CombatConstants.Element.WIND, bool(res_main.get("crit", false)), "Skill")
	ToughnessSystem.apply_weakness_hit(attacker, target, bm, main_tgh / 30.0, true)
	if target.is_alive():
		var main_brk_mult: float = 1.50 if (target.statuses.toughness_broken or target.toughness <= 0.0) else 1.0
		var direct_main_brk := DamageCalculator.calc_break_damage(attacker, target, 0.60, CombatConstants.Element.WIND) * zone_final_mult * main_brk_mult
		var crit_m := roll_break_crit(attacker)
		direct_main_brk *= float(crit_m.get("mult", 1.0))
		bm.deal_damage(target, direct_main_brk, attacker, CombatConstants.Element.WIND, bool(crit_m.get("crit", false)), "Break")

	# Соседи: 150% СА, 10 ст. + прямой урон пробития 30% (+50% урона по пробитым целям)
	for adj in adjacent:
		if adj != null and adj.is_alive():
			var adj_has_wind: bool = CombatConstants.element_matches_weakness(CombatConstants.Element.WIND, adj.weaknesses)
			var adj_tgh: float = 10.0 if (zone_on or adj_has_wind) else (10.0 * 0.70)
			var adj_broken_bonus: float = 0.50 if (adj.statuses.toughness_broken or adj.toughness <= 0.0) else 0.0
			attacker.set_meta("current_hit_toughness", adj_tgh * t3_tgh_mult)
			var res_adj := bm.calc_dmg(attacker, adj, 1.50, adj_broken_bonus, false, 0.0, 0.0, false, true, "Skill")
			bm.deal_damage(adj, float(res_adj.get("damage", 0.0)), attacker, CombatConstants.Element.WIND, bool(res_adj.get("crit", false)), "Skill")
			ToughnessSystem.apply_weakness_hit(attacker, adj, bm, adj_tgh / 30.0, true)
			if adj.is_alive():
				var adj_brk_mult: float = 1.50 if (adj.statuses.toughness_broken or adj.toughness <= 0.0) else 1.0
				var direct_adj_brk := DamageCalculator.calc_break_damage(attacker, adj, 0.30, CombatConstants.Element.WIND) * zone_final_mult * adj_brk_mult
				var crit_a := roll_break_crit(attacker)
				direct_adj_brk *= float(crit_a.get("mult", 1.0))
				bm.deal_damage(adj, direct_adj_brk, attacker, CombatConstants.Element.WIND, bool(crit_a.get("crit", false)), "Break")

	attacker.remove_meta("current_hit_toughness")
	bm.gain_energy_with_err(attacker, 30.0)
	return true

static func execute_ultimate(attacker: CombatUnit, _target: CombatUnit, bm: BattleManager) -> void:
	sync_dynamic_auras(attacker, bm)
	bm.add_xaeroh(50)
	attacker.set_meta("musienko_ld_zone_turns", ZONE_DEFAULT_TURNS)
	sync_zone_effects(attacker, bm)
	var e4_str: String = " | Э4: защита врагов -30%" if attacker.eidolon >= 4 else ""
	var e1_str: String = " | Э1: СКР +30%, получ. урон -20%" if attacker.eidolon >= 1 else ""
	bm.log_message("🌑 %s активирует Сверхспособность: +50 Зеро и зона «Молчание Бытия» на %d хода! (Эфф. пробития: команда +10%%, Мусиенко +20%%; ЭП +60%%; игнор уязвимостей; фин. урон пробития +10%%, Суперпробития +10%%%s%s)" % [attacker.display_name, ZONE_DEFAULT_TURNS, e1_str, e4_str])
	bm.unit_updated.emit(attacker)
