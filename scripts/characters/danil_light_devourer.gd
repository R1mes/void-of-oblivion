class_name DanilLightDevourerAbilities
extends RefCounted

const ID: String = "danil_light_devourer"
const MAX_ENERGY: float = 145.0
const SKILL_Q_ZERO_COST: int = 30

static func create_unit(eidolon: int = 0) -> CombatUnit:
	var unit := CombatUnit.new()
	unit.setup_from_template({
		"id": ID,
		"name": "Данил • Пожиратель света",
		"element": CombatConstants.Element.QUANTUM,
		"path": CombatConstants.Path.DESTRUCTION,
		"is_ally": true,
		"eidolon": eidolon,
		"max_energy": MAX_ENERGY,
		"stats": {
			"hp": 2500,
			"atk": 1850,
			"def": 820,
			"spd": 104,
			"crit_rate": 0.05,
			"crit_dmg": 0.50,
			"effect_hit_rate": 0.0,
			"effect_res": 0.0,
			"break_effect": 0.45,
			"weakness_efficiency": 0.0,
			"damage_bonus": 0.0,
		},
	})
	unit.max_energy = MAX_ENERGY
	unit.energy = 0.0
	unit.set_meta("danil_ld_e6_revive_used", false)
	return unit

static func is_light_devourer(unit: CombatUnit) -> bool:
	if unit == null:
		return false
	if FactionSystem.FACTIONS.has("light_devourers") and unit.id in FactionSystem.FACTIONS["light_devourers"].members:
		return true
	if unit is Memosprite and (unit as Memosprite).owner != null:
		var owner_u: CombatUnit = (unit as Memosprite).owner
		return FactionSystem.FACTIONS.has("light_devourers") and owner_u.id in FactionSystem.FACTIONS["light_devourers"].members
	return false

static func can_use_skill_q(unit: CombatUnit, bm: BattleManager) -> bool:
	if unit == null or bm == null:
		return false
	return bm.get_xaeroh() >= SKILL_Q_ZERO_COST

static func get_marshal_unit(bm: BattleManager) -> CombatUnit:
	if bm == null:
		return null
	for a in bm.get_all_allies_and_memosprites(true):
		if a != null and a.is_alive() and int(a.get_meta("danil_ld_marshal_turns", 0)) > 0:
			return a
	return null

static func pick_best_marshal(danil: CombatUnit, bm: BattleManager) -> CombatUnit:
	if bm == null:
		return danil
	var best_ld: CombatUnit = null
	var best_score: float = -1.0
	for a in bm.allies:
		if a == null or not a.is_alive() or a == danil:
			continue
		var score: float = a.stats.atk + a.get_effective_be() * 1000.0 + (2000.0 if is_light_devourer(a) else 0.0)
		if a.id == "musienko_light_devourer":
			score += 3000.0
		elif a.id == "satomi":
			score += 2500.0
		if score > best_score:
			best_score = score
			best_ld = a
	return best_ld if best_ld != null else danil

static func sync_marshal_auras(bm: BattleManager) -> void:
	if bm == null:
		return
	var danil := bm.get_danil_light_devourer_unit()
	var marshal := get_marshal_unit(bm)
	var danil_alive: bool = danil != null and danil.is_alive()

	# След 3: ЭП Маршала уничтожения +15% от ЭП Данила (без рекурсии)
	var danil_base_be: float = 0.0 
	if danil_alive:
		danil_base_be = danil.get_effective_be() - float(danil.get_meta("danil_ld_trace3_be_val", 0.0))
		danil_base_be = maxf(0.0, danil_base_be)

	for a in bm.get_all_allies_and_memosprites(false):
		if a == null:
			continue
		var is_m: bool = danil_alive and marshal != null and a == marshal and int(a.get_meta("danil_ld_marshal_turns", 0)) > 0
		a.set_meta("danil_ld_trace3_be_val", danil_base_be * 0.15 if is_m else 0.0)
		var prev_def_delta: float = float(a.get_meta("danil_ld_e1_def_applied", 0.0))
		var base_def_orig: float = float(a.get_meta("base_def_original", a.stats.def - prev_def_delta))
		var desired_def_delta: float = (base_def_orig * 0.15) if (is_m and danil.eidolon >= 1) else 0.0
		var diff_def: float = desired_def_delta - prev_def_delta
		if absf(diff_def) > 0.01:
			a.stats.def += diff_def
			a.set_meta("danil_ld_e1_def_applied", desired_def_delta)
		a.set_meta("danil_ld_e1_def_pct", 0.15 if (is_m and danil.eidolon >= 1) else 0.0)

	# E2: СА Данила +20% от СА Маршала уничтожения
	if danil != null:
		var e2_flat_atk: float = 0.0
		if danil_alive and danil.eidolon >= 2 and marshal != null and marshal != danil:
			e2_flat_atk = marshal.stats.atk * 0.20
		danil.set_meta("danil_ld_e2_atk_flat", e2_flat_atk)

static func apply_technique(danil: CombatUnit, bm: BattleManager) -> void:
	if danil == null or not danil.is_alive() or bm == null:
		return
	danil.set_meta("danil_ld_tech_brk_turns", 2)
	danil.set_meta("current_hit_toughness", 10.0)
	bm.log_message("🌌 Техника Данила • Пожирателя света: 100%% СА квантового урона и 10 урона стойкости всем врагам, урон пробития Данила +25%% (2 х.)!")
	for enemy in bm.get_living_enemies():
		if enemy == null or not enemy.is_alive():
			continue
		var res := bm.calc_dmg(danil, enemy, 1.00, 0.0, false, 0.0, 0.0, false, true, "Technique")
		bm.deal_damage(enemy, float(res.get("damage", 0.0)), danil, CombatConstants.Element.QUANTUM, bool(res.get("crit", false)), "Technique")
		ToughnessSystem.apply_weakness_hit(danil, enemy, bm, 10.0 / 30.0)
	danil.remove_meta("current_hit_toughness")
	bm.unit_updated.emit(danil)

static func execute_basic_attack(attacker: CombatUnit, target: CombatUnit, bm: BattleManager) -> void:
	sync_marshal_auras(bm)
	if target == null or not target.is_alive():
		var living := bm.get_living_enemies()
		if living.is_empty():
			return
		target = living[0]
	attacker.set_meta("current_hit_toughness", 10.0)
	bm.log_message("⚔ %s применяет Базовую атаку по %s (110%% СА)!" % [attacker.display_name, target.display_name])
	var res := bm.calc_dmg(attacker, target, 1.10, 0.0, false, 0.0, 0.0, false, true, "Basic")
	bm.deal_damage(target, float(res.get("damage", 0.0)), attacker, CombatConstants.Element.QUANTUM, bool(res.get("crit", false)), "Basic")
	ToughnessSystem.apply_weakness_hit(attacker, target, bm, 10.0 / 30.0)
	attacker.remove_meta("current_hit_toughness")
	bm.gain_skill_point()
	bm.gain_energy_with_err(attacker, 20.0)

static func execute_skill_q(attacker: CombatUnit, target: CombatUnit, bm: BattleManager) -> bool:
	if not can_use_skill_q(attacker, bm):
		return false
	if not bm.spend_xaeroh(SKILL_Q_ZERO_COST, attacker):
		return false
	sync_marshal_auras(bm)
	if target == null or not target.is_alive():
		var living := bm.get_living_enemies()
		if living.is_empty():
			return true
		target = living[0]

	attacker.set_meta("current_hit_toughness", 25.0)
	bm.apply_def_reduction(target, "Навык Q Данила • ПС", 0.20, 1)
	bm.log_message("🌌 %s использует Навык Q (30 Зеро) по %s: 200%% СА, ЗАЩ -20%% (1 х.), 25 стойкости!" % [attacker.display_name, target.display_name])
	var res := bm.calc_dmg(attacker, target, 2.00, 0.0, false, 0.0, 0.0, false, true, "Skill")
	bm.deal_damage(target, float(res.get("damage", 0.0)), attacker, CombatConstants.Element.QUANTUM, bool(res.get("crit", false)), "Skill")
	ToughnessSystem.apply_weakness_hit(attacker, target, bm, 25.0 / 30.0)
	attacker.remove_meta("current_hit_toughness")
	bm.gain_energy_with_err(attacker, 30.0)
	bm.unit_updated.emit(target)
	bm.unit_updated.emit(attacker)
	return true

static func execute_skill_e(attacker: CombatUnit, target: CombatUnit, bm: BattleManager) -> bool:
	if target == null or not target.is_alive() or not target.is_ally:
		target = pick_best_marshal(attacker, bm)
	if target == null:
		return false

	# Снимаем статус с предыдущего Маршала уничтожения
	for a in bm.get_all_allies_and_memosprites(false):
		if a != null and a != target and int(a.get_meta("danil_ld_marshal_turns", 0)) > 0:
			a.remove_meta("danil_ld_marshal_turns")
			a.remove_meta("danil_ld_marshal_skip_tick")
			bm.unit_updated.emit(a)

	target.set_meta("danil_ld_marshal_turns", 3)
	if target == bm.current_unit:
		target.set_meta("danil_ld_marshal_skip_tick", true)
	sync_marshal_auras(bm)
	bm.gain_energy_with_err(attacker, 30.0)
	bm.log_message("🛡️ %s назначает %s «Маршалом уничтожения» на 3 хода (+15%% от ЭП Данила%s)!" % [
		attacker.display_name, target.display_name,
		", Э1: ЗАЩ +15%" if attacker.eidolon >= 1 else ""
	])
	bm.unit_updated.emit(target)
	bm.unit_updated.emit(attacker)
	return true

static func execute_ultimate(attacker: CombatUnit, _target: CombatUnit, bm: BattleManager) -> void:
	sync_marshal_auras(bm)
	# +10% эффективности пробития всем союзникам (включая Духов Памяти) на 2 хода
	for ally in bm.get_all_allies_and_memosprites(true):
		if ally == null or not ally.is_alive():
			continue
		var prev_we: float = float(ally.get_meta("danil_ld_ult_we_applied", 0.0))
		var delta_we: float = 0.10 - prev_we
		if absf(delta_we) > 0.0001:
			ally.stats.weakness_efficiency += delta_we
			ally.set_meta("danil_ld_ult_we_applied", 0.10)
		ally.set_meta("danil_ld_ult_we_turns", 2)
		if ally == bm.current_unit:
			ally.set_meta("danil_ld_ult_we_skip_tick", true)
		bm.unit_updated.emit(ally)

	attacker.set_meta("current_hit_toughness", 20.0)
	bm.log_message("💥 %s использует Сверхспособность: 220%% СА всем врагам (20 ст.), получ. урон пробития врагов +20%% и Эфф. пробития союзников +10%% (2 х.)!" % attacker.display_name)
	for enemy in bm.get_living_enemies():
		if enemy == null or not enemy.is_alive():
			continue
		enemy.set_meta("danil_ld_ult_vuln_turns", 2)
		var res := bm.calc_dmg(attacker, enemy, 2.20, 0.0, false, 0.0, 0.0, true, true, "Ultimate")
		bm.deal_damage(enemy, float(res.get("damage", 0.0)), attacker, CombatConstants.Element.QUANTUM, bool(res.get("crit", false)), "Ultimate")
		ToughnessSystem.apply_weakness_hit(attacker, enemy, bm, 20.0 / 30.0)
		bm.unit_updated.emit(enemy)
	attacker.remove_meta("current_hit_toughness")
	bm.unit_updated.emit(attacker)

static func on_zero_spent(amount: int, bm: BattleManager) -> void:
	if amount <= 0 or bm == null:
		return
	var danil := bm.get_danil_light_devourer_unit()
	if danil == null or not danil.is_alive():
		return
	var en_gain: float = float(amount) * 0.15
	bm.gain_energy_with_err(danil, en_gain)
	bm.unit_updated.emit(danil)
	bm.log_message("🌌 [Талант Данила • ПС] Потрачено %d Зеро -> Данил восстановил %.1f энергии!" % [amount, en_gain])

static func on_zero_gained(amount: int, bm: BattleManager) -> void:
	if amount <= 0 or bm == null:
		return
	var danil := bm.get_danil_light_devourer_unit()
	if danil == null or not danil.is_alive():
		return
	danil.set_meta("danil_ld_talent_be_turns", 1)
	if bm.current_unit == danil:
		danil.set_meta("danil_ld_talent_be_skip_tick", true)
	sync_marshal_auras(bm)
	bm.unit_updated.emit(danil)

static func on_enemy_weakness_broken(attacker: CombatUnit, target: CombatUnit, bm: BattleManager, _is_exo_break: bool = false) -> void:
	if bm == null or target == null or target.is_ally:
		return
	# E6 снятие долга смерти: если любой союзник пробил любую стойкость, воскрешённый союзник спасён!
	if attacker != null and attacker.is_ally:
		for ally in bm.get_all_allies_and_memosprites(true):
			if ally != null and int(ally.get_meta("danil_ld_e6_debt_turns", 0)) > 0:
				ally.remove_meta("danil_ld_e6_debt_turns")
				ally.remove_meta("danil_ld_e6_debt_skip_tick")
				bm.log_message("✨ [Э6 Данила • ПС] Стойкость пробита! %s окончательно спасён от смерти!" % ally.display_name)
				bm.unit_updated.emit(ally)

	var danil := bm.get_danil_light_devourer_unit()
	if danil == null or not danil.is_alive():
		return
	if attacker == null or not attacker.is_ally:
		return

	sync_marshal_auras(bm)
	var marshal := get_marshal_unit(bm)
	if marshal == null or not marshal.is_alive():
		return

	if attacker == marshal:
		# Навык E: Маршал пробил стойкость/Псевдостойкость -> Данил наносит свой квантовый урон пробития
		if target.is_alive():
			var d_brk: float = DamageCalculator.calc_break_damage(danil, target, 1.0, CombatConstants.Element.QUANTUM)
			bm.deal_damage(target, d_brk, danil, CombatConstants.Element.QUANTUM, false, "Break")
			bm.log_message("🌌 [Маршал уничтожения] %s пробил стойкость -> Данил • ПС наносит %d квантового урона пробития!" % [marshal.display_name, int(d_brk)])
		# След 1: +1 ход к длительности «Маршала уничтожения» (макс. 5)
		var cur_m: int = int(marshal.get_meta("danil_ld_marshal_turns", 0))
		var new_m: int = mini(5, cur_m + 1)
		marshal.set_meta("danil_ld_marshal_turns", new_m)
		bm.log_message("🛡️ [След 1 Данила • ПС] Статус «Маршал уничтожения» на %s продлён до %d х.!" % [marshal.display_name, new_m])
		# E4: Маршал восстанавливает 5% от макс. ХП Данила
		if danil.eidolon >= 4:
			var heal_amt: float = danil.stats.max_hp * 0.05
			bm.heal_unit(marshal, heal_amt)
			bm.log_message("💚 [Э4 Данила • ПС] %s восстановил %d ХП (5%% макс. ХП Данила)!" % [marshal.display_name, int(heal_amt)])
		bm.unit_updated.emit(marshal)
	else:
		# След 2: Другой союзник (вкл. Данила) пробил стойкость/Псевдостойкость -> Маршал наносит 25% своего урона пробития
		if target.is_alive():
			var m_brk: float = DamageCalculator.calc_break_damage(marshal, target, 0.25, marshal.element)
			bm.deal_damage(target, m_brk, marshal, marshal.element, false, "Break")
			bm.log_message("🛡️ [След 2 Данила • ПС] Пробитие от %s -> Маршал %s доп. наносит %d урона пробития (25%%)!" % [attacker.display_name, marshal.display_name, int(m_brk)])

static func try_cancel_ally_death_e6(target: CombatUnit, bm: BattleManager) -> bool:
	if target == null or not target.is_ally or bm == null:
		return false
	if not is_light_devourer(target):
		return false
	var danil := bm.get_danil_light_devourer_unit()
	if danil == null or danil.eidolon < 6:
		return false
	if bool(danil.get_meta("danil_ld_e6_revive_used", false)):
		return false
	# Данил может спасти союзника (включая себя), если эффект ещё не использован в этом бою
	danil.set_meta("danil_ld_e6_revive_used", true)
	target.stats.hp = maxf(1.0, target.stats.max_hp * 0.20)
	target.set_meta("danil_ld_e6_debt_turns", 2)
	if bm.current_unit == target:
		target.set_meta("danil_ld_e6_debt_skip_tick", true)
	bm.log_message("💀✨ [Э6 Данила • ПС] Смерть %s отменена! Восстановлено 20%% ХП (%d). Пробейте любую стойкость за 2 хода, иначе союзник погибнет!" % [target.display_name, int(target.stats.hp)])
	bm.unit_updated.emit(target)
	bm.unit_updated.emit(danil)
	return true

static func tick_unit_turn_end(unit: CombatUnit, bm: BattleManager) -> void:
	if unit == null:
		return
	var changed: bool = false

	# Статус «Маршал уничтожения» (уменьшается в конце хода Маршала)
	var m_t: int = int(unit.get_meta("danil_ld_marshal_turns", 0))
	if m_t > 0:
		if bool(unit.get_meta("danil_ld_marshal_skip_tick", false)):
			unit.set_meta("danil_ld_marshal_skip_tick", false)
		else:
			m_t -= 1
			unit.set_meta("danil_ld_marshal_turns", m_t)
			if m_t <= 0:
				unit.remove_meta("danil_ld_marshal_turns")
				if bm != null:
					bm.log_message("🛡️ Статус «Маршал уничтожения» на %s завершился." % unit.display_name)
			changed = true

	# Ульт: +10% Эфф. пробития (2 хода)
	var we_t: int = int(unit.get_meta("danil_ld_ult_we_turns", 0))
	if we_t > 0:
		if bool(unit.get_meta("danil_ld_ult_we_skip_tick", false)):
			unit.set_meta("danil_ld_ult_we_skip_tick", false)
		else:
			we_t -= 1
			unit.set_meta("danil_ld_ult_we_turns", we_t)
			if we_t <= 0:
				var app_we: float = float(unit.get_meta("danil_ld_ult_we_applied", 0.0))
				if absf(app_we) > 0.0001:
					unit.stats.weakness_efficiency -= app_we
				unit.remove_meta("danil_ld_ult_we_applied")
				unit.remove_meta("danil_ld_ult_we_turns")
			changed = true

	# Талант Данила: +35% ЭП (1 ход)
	var tbe_t: int = int(unit.get_meta("danil_ld_talent_be_turns", 0))
	if tbe_t > 0:
		if bool(unit.get_meta("danil_ld_talent_be_skip_tick", false)):
			unit.set_meta("danil_ld_talent_be_skip_tick", false)
		else:
			tbe_t -= 1
			unit.set_meta("danil_ld_talent_be_turns", tbe_t)
			if tbe_t <= 0:
				unit.remove_meta("danil_ld_talent_be_turns")
			changed = true

	# Техника Данила: +25% урона пробития (2 хода)
	var tech_t: int = int(unit.get_meta("danil_ld_tech_brk_turns", 0))
	if tech_t > 0:
		tech_t -= 1
		unit.set_meta("danil_ld_tech_brk_turns", tech_t)
		if tech_t <= 0:
			unit.remove_meta("danil_ld_tech_brk_turns")
		changed = true

	# E6 долг смерти (2 хода): если не пробили стойкость за 2 хода -> мгновенная смерть!
	var debt_t: int = int(unit.get_meta("danil_ld_e6_debt_turns", 0))
	if debt_t > 0 and unit.is_alive():
		if bool(unit.get_meta("danil_ld_e6_debt_skip_tick", false)):
			unit.set_meta("danil_ld_e6_debt_skip_tick", false)
		else:
			debt_t -= 1
			unit.set_meta("danil_ld_e6_debt_turns", debt_t)
			if debt_t <= 0:
				unit.remove_meta("danil_ld_e6_debt_turns")
				unit.stats.hp = 0.0
				if bm != null:
					bm.log_message("💀 [Э6 Данила • ПС] За 2 хода стойкость не была пробита — %s мгновенно погибает!" % unit.display_name)
					bm.unit_updated.emit(unit)
					bm._check_battle_end()
			changed = true

	# Дебафф Ульта на враге: +20% получ. урона пробития (2 хода)
	if not unit.is_ally:
		var v_t: int = int(unit.get_meta("danil_ld_ult_vuln_turns", 0))
		if v_t > 0:
			v_t -= 1
			unit.set_meta("danil_ld_ult_vuln_turns", v_t)
			if v_t <= 0:
				unit.remove_meta("danil_ld_ult_vuln_turns")
			changed = true

	if changed and bm != null:
		sync_marshal_auras(bm)
		bm.unit_updated.emit(unit)
