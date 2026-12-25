# scripts/characters/lenskaya_admin.gd
class_name LenskayaAdminAbilities
extends RefCounted

const RimesAdminAbilities = preload("res://scripts/characters/rimes_admin.gd")

const ID: String = "lenskaya_admin"
const BASE_SPD: float = 112.0
const MAX_ENERGY: float = 240.0
const E_UNLOCK_VECTORS: int = 140

# -----------------------------------------------------------------------------
# СОЗДАНИЕ И ИНИЦИАЛИЗАЦИЯ ПЕРСОНАЖА
# -----------------------------------------------------------------------------
static func create_unit(eidolon: int = 0) -> CombatUnit:
	var unit := CombatUnit.new()
	unit.setup_from_template({
		"id": ID,
		"name": "Ленская • Права администратора",
		"element": CombatConstants.Element.FIRE,
		"path": CombatConstants.Path.ABUNDANCE,
		"is_ally": true,
		"eidolon": eidolon,
		"max_energy": MAX_ENERGY,
		"stats": {
			"hp": 4500.0,
			"atk": 800.0,
			"def": 860.0,
			"spd": BASE_SPD,
			"crit_rate": 0.05,
			"crit_dmg": 0.50,
			"effect_hit_rate": 0.0,
			"effect_res": 0.10,
			"break_effect": 0.0,
			"weakness_efficiency": 0.0,
			"damage_bonus": 0.0,
		},
	})
	unit.max_energy = MAX_ENERGY
	unit.energy = 0.0
	unit.set_meta("faction_console_member", true)
	unit.set_meta("lenskaya_admin_e_unlocked", false)
	unit.set_meta("white_hacker_turns", 0)
	unit.set_meta("lenskaya_revive_used", false)
	unit.set_meta("lenskaya_revive_cooldown", 0)
	unit.set_meta("lenskaya_talent_energy_this_action", 0.0)
	unit.set_meta("lenskaya_trace2_hp_pct", 0.0)
	unit.set_meta("lenskaya_base_max_hp", 4600.0)
	return unit

static func apply_traces(unit: CombatUnit, bm: BattleManager) -> void:
	if unit == null:
		return
	unit.set_meta("faction_console_member", true)
	if not unit.has_meta("lenskaya_admin_e_unlocked"):
		unit.set_meta("lenskaya_admin_e_unlocked", false)
	if not unit.has_meta("lenskaya_base_max_hp"):
		unit.set_meta("lenskaya_base_max_hp", unit.stats.max_hp)
	sync_trace2_max_hp(unit, bm)

# -----------------------------------------------------------------------------
# ХЕЛПЕРЫ
# -----------------------------------------------------------------------------
static func get_lenskaya_admin_unit(bm: BattleManager) -> CombatUnit:
	if bm == null:
		return null
	for ally in bm.allies:
		if ally != null and ally.id == ID:
			return ally
	return null

static func is_e_unlocked(unit: CombatUnit, bm: BattleManager = null) -> bool:
	if unit == null:
		return false
	if bool(unit.get_meta("lenskaya_admin_e_unlocked", false)):
		return true
	if bm != null and bm.get_console_vectors() >= E_UNLOCK_VECTORS:
		unit.set_meta("lenskaya_admin_e_unlocked", true)
		return true
	return false

# След 2: +14% макс. ХП за каждые 20 СКР выше базовой (112), макс. +42%
static func get_trace2_hp_bonus_pct(unit: CombatUnit) -> float:
	if unit == null:
		return 0.0
	var excess_spd: float = maxf(0.0, unit.stats.get_effective_spd() - BASE_SPD)
	var steps: int = int(floorf(excess_spd / 20.0))
	return minf(float(steps) * 0.14, 0.42)

static func sync_trace2_max_hp(unit: CombatUnit, _bm: BattleManager = null) -> void:
	if unit == null:
		return
	var base_max: float = float(unit.get_meta("lenskaya_base_max_hp", unit.stats.max_hp))
	var old_pct: float = float(unit.get_meta("lenskaya_trace2_hp_pct", 0.0))
	var new_pct: float = get_trace2_hp_bonus_pct(unit)
	if absf(new_pct - old_pct) <= 0.0001:
		return
	var old_bonus: float = base_max * old_pct
	var new_bonus: float = base_max * new_pct
	var delta: float = new_bonus - old_bonus
	unit.stats.max_hp += delta
	if delta > 0.0:
		unit.stats.hp += delta
	else:
		unit.stats.hp = minf(unit.stats.hp, unit.stats.max_hp)
	unit.set_meta("lenskaya_trace2_hp_pct", new_pct)

# Снятие 1 ослабления (приоритет: контроль)
static func cleanse_one_debuff(target: CombatUnit, bm: BattleManager = null) -> bool:
	if target == null or not target.is_alive():
		return false
	if target is Memosprite:
		MemospriteSystem.dispel_crowd_control(target as Memosprite)
	var cc_keys: Array[String] = [
		"frozen_turns", "imprisoned_turns", "entangled_turns", "stunned_turns", "silence_turns", "skip_next_turn"
	]
	for k in cc_keys:
		if target.has_meta(k) and (bool(target.get_meta(k, false)) if k == "skip_next_turn" else int(target.get_meta(k, 0)) > 0):
			target.remove_meta(k)
			if bm != null:
				bm.unit_updated.emit(target)
			return true
	var other_debuffs: Array[String] = [
		"def_down_turns", "atk_down_turns", "spd_down_turns", "vulnerability_turns",
		"burn_turns", "bleed_turns", "shock_turns", "wind_shear_turns", "marco_vuln_turns"
	]
	for k in other_debuffs:
		if target.has_meta(k) and int(target.get_meta(k, 0)) > 0:
			target.set_meta(k, 0)
			if bm != null:
				bm.unit_updated.emit(target)
			return true
	return false

# Универсальный хил от Ленской (триггерит E6 огненный Бинарный урон от номинальной величины исцеления!)
static func heal_by_lenskaya(lenskaya: CombatUnit, target: CombatUnit, nominal_amount: float, bm: BattleManager) -> float:
	if lenskaya == null or target == null or not target.is_alive() or nominal_amount <= 0.0 or bm == null:
		return 0.0
	var healed: float = bm.heal_unit(target, nominal_amount)
	if lenskaya.eidolon >= 6 and lenskaya.is_alive() and not bool(bm.get_meta("lenskaya_e6_dmg_guard", false)):
		var living := bm.get_living_enemies()
		if not living.is_empty():
			bm.set_meta("lenskaya_e6_dmg_guard", true)
			var chosen: CombatUnit = living[randi() % living.size()]
			_deal_hp_or_heal_scaled_damage(lenskaya, chosen, nominal_amount * 0.60, bm, true, "Binary")
			bm.remove_meta("lenskaya_e6_dmg_guard")
	return healed

static func _deal_hp_or_heal_scaled_damage(
	attacker: CombatUnit,
	target: CombatUnit,
	base_amount: float,
	bm: BattleManager,
	is_binary: bool,
	tag: String
) -> float:
	if attacker == null or target == null or not target.is_alive() or base_amount <= 0.0 or bm == null:
		return 0.0
	var saved_atk: float = attacker.stats.atk
	var saved_binary: bool = attacker.has_meta("is_binary_attack")
	var saved_cr: float = attacker.stats.crit_rate
	var saved_cd: float = attacker.stats.crit_dmg
	attacker.stats.atk = base_amount
	if is_binary:
		attacker.set_meta("is_binary_attack", true)
		if attacker.eidolon >= 6:
			attacker.stats.crit_rate = 10.0 # E6: всегда крит
			attacker.stats.crit_dmg = 0.80  # E6: фикс. 80% крит. урона
	var res: Dictionary = bm.calc_dmg(attacker, target, 1.0, 0.0, false, 0.0, 0.0, false, true, tag)
	var is_crit: bool = bool(res.get("crit", false))
	var dmg: float = float(res.get("damage", 0.0))
	attacker.stats.atk = saved_atk
	attacker.stats.crit_rate = saved_cr
	attacker.stats.crit_dmg = saved_cd
	if is_binary and not saved_binary:
		attacker.remove_meta("is_binary_attack")
	return bm.deal_damage(target, dmg, attacker, CombatConstants.Element.FIRE, is_crit, tag)

# Вспомогательный расход ХП (без летала для обычных союзников, с отрицательным для Арендодателя Серверов)
static func _consume_hp(target: CombatUnit, raw_amount: float, bm: BattleManager, allow_negative: bool = false, floor_to_one: bool = true, consumer: CombatUnit = null) -> float:
	if target == null or not target.is_alive() or raw_amount <= 0.0:
		return 0.0
	var is_landlord: bool = bool(target.get_meta("server_landlord_active", false))
	var before: float = target.stats.hp
	var consumed: float = 0.0
	if allow_negative or is_landlord:
		target.stats.hp -= raw_amount
		consumed = before - target.stats.hp
	elif floor_to_one:
		var new_hp: float = maxf(1.0, before - raw_amount)
		consumed = maxf(0.0, before - new_hp)
		target.stats.hp = new_hp
	else:
		var new_hp: float = maxf(0.0, before - raw_amount)
		consumed = maxf(0.0, before - new_hp)
		target.stats.hp = new_hp
	if consumed > 0.0:
		target.hp_changed.emit(target)
		on_ally_hp_consumed(target, consumed, bm)
		RimesAdminAbilities.on_backup_copy_hp_lost(target, consumed, bm)
		if bm != null:
			bm.combat_text_spawned.emit(target, "-%d" % int(consumed), Color(1.0, 0.45, 0.25), "", false)
			bm.unit_updated.emit(target)
			bm.trigger_accepted_sin_hp_loss(target, consumed)
			if consumer != null:
				bm.on_owner_consumed_ally_hp(consumer, target, consumed)
	return consumed

# -----------------------------------------------------------------------------
# СПОСОБНОСТИ
# -----------------------------------------------------------------------------

# 1. Базовая атака: 60% макс. ХП огненным уроном
static func execute_basic_attack(attacker: CombatUnit, target: CombatUnit, bm: BattleManager) -> void:
	if attacker == null or target == null or not target.is_alive() or bm == null:
		return
	sync_trace2_max_hp(attacker, bm)
	_deal_hp_or_heal_scaled_damage(attacker, target, attacker.stats.max_hp * 0.60, bm, false, "Basic")
	ToughnessSystem.apply_weakness_hit(attacker, target, bm, 1.0)
	bm.gain_skill_point()
	bm.gain_energy_with_err(attacker, 20.0)
	bm.log_message("🔥 Ленская ПА использует Базовую атаку (60%% макс. ХП) по %s." % target.display_name)
	bm.unit_updated.emit(attacker)

# 2. Навык Q - 5% от макс. ХП [Восстановление] (не тратит ОН)
static func execute_skill_q(attacker: CombatUnit, bm: BattleManager) -> void:
	if attacker == null or bm == null:
		return
	sync_trace2_max_hp(attacker, bm)
	attacker.set_meta("lenskaya_talent_energy_this_action", 0.0)
	var all_allies := bm.get_all_allies_and_memosprites(true)
	for u in all_allies:
		_consume_hp(u, u.stats.max_hp * 0.05, bm, false, true, attacker)

	var aoe_heal: float = attacker.stats.max_hp * 0.10 + 180.0
	var lowest_unit: CombatUnit = null
	for u in all_allies:
		if u.is_alive():
			if lowest_unit == null or u.stats.hp < lowest_unit.stats.hp:
				lowest_unit = u
	for u in all_allies:
		if u.is_alive():
			heal_by_lenskaya(attacker, u, aoe_heal, bm)
	if lowest_unit != null and lowest_unit.is_alive():
		var extra_heal: float = attacker.stats.max_hp * 0.075 + 150.0
		heal_by_lenskaya(attacker, lowest_unit, extra_heal, bm)

	bm.gain_energy_with_err(attacker, 30.0)
	bm.log_message("🔥 Навык Q Ленской ПА: расход 5%% макс. ХП команды, восстановление %d ХП всем%s!" % [int(aoe_heal), (" (+доп. хил %s)" % lowest_unit.display_name) if lowest_unit != null else ""])
	bm.unit_updated.emit(attacker)

# 3. Навык E - 2 SP [Восстановление] (разблокируется при 140 Векторах)
static func execute_skill_e(attacker: CombatUnit, bm: BattleManager) -> void:
	if attacker == null or bm == null:
		return
	sync_trace2_max_hp(attacker, bm)
	var all_allies := bm.get_all_allies_and_memosprites(true)
	var base_heal: float = attacker.stats.max_hp * 0.03 + 80.0
	for u in all_allies:
		if not u.is_alive():
			continue
		cleanse_one_debuff(u, bm)
		# +20% макс. ХП на 3 хода (не складывается!)
		if not bool(u.get_meta("lenskaya_e_hp_buff_active", false)):
			var bonus_hp: float = u.stats.max_hp * 0.20
			u.set_meta("lenskaya_e_hp_buff_amount", bonus_hp)
			u.set_meta("lenskaya_e_hp_buff_active", true)
			u.stats.max_hp += bonus_hp
			u.stats.hp += bonus_hp
		u.set_meta("lenskaya_e_hp_buff_turns", 3)
		u.set_meta("lenskaya_e_hp_buff_skip_tick", true)

		var missing_ratio: float = clampf(1.0 - u.get_hp_ratio(), 0.0, 1.0)
		var scaled_heal: float = base_heal * (1.0 + missing_ratio * 0.50)
		heal_by_lenskaya(attacker, u, scaled_heal, bm)

	bm.gain_energy_with_err(attacker, 30.0)
	bm.log_message("🔥 Навык E Ленской ПА: очищено по 1 ослаблению, +20%% макс. ХП на 3 хода и адаптивное лечение команды!")
	bm.unit_updated.emit(attacker)

# 4. Сверхспособность (240 ЭН) [Белый хакер]
static func execute_ultimate(attacker: CombatUnit, bm: BattleManager) -> void:
	if attacker == null or bm == null:
		return
	sync_trace2_max_hp(attacker, bm)
	attacker.set_meta("lenskaya_talent_energy_this_action", 0.0)

	# E1: тратит 40% макс. ХП (может уйти в минус), моментально возвращает и даёт +15 ЭН
	if attacker.eidolon >= 1:
		var e1_cost: float = attacker.stats.max_hp * 0.40
		var spent: float = _consume_hp(attacker, e1_cost, bm, true, false, attacker)
		if spent > 0.0:
			heal_by_lenskaya(attacker, attacker, spent, bm)
		attacker.gain_energy(15.0)
		bm.log_message("✨ E1 Ленской ПА: потрачено и мгновенно возвращено %d ХП, +15 ЭН!" % int(spent))

	var self_heal: float = attacker.stats.max_hp * 0.60 + 800.0
	heal_by_lenskaya(attacker, attacker, self_heal, bm)
	attacker.set_meta("white_hacker_turns", 3)
	attacker.set_meta("white_hacker_skip_tick", true)
	bm.log_message("🤍 УЛЬТ ЛЕНСКОЙ ПА: состояние «Белый хакер» активировано на 3 хода! (+10%% вх. исцеления команде)")
	bm.unit_updated.emit(attacker)

# 5. Техника (Поддержка): «Антивирус» на 3 хода всем союзникам (+40% сопр. эффектам, реген 5% макс. ХП Ленской + 110)
static func execute_technique(attacker: CombatUnit, bm: BattleManager) -> void:
	if attacker == null or bm == null:
		return
	sync_trace2_max_hp(attacker, bm)
	for u in bm.get_all_allies_and_memosprites(true):
		if not bool(u.get_meta("antivirus_active", false)):
			u.stats.effect_res += 0.40
			u.set_meta("antivirus_active", true)
		u.set_meta("antivirus_turns", 3)
		u.set_meta("antivirus_skip_tick", false)
		bm.unit_updated.emit(u)
	bm.log_message("🛡 Техника Ленской ПА: статус «Антивирус» (+40%% сопр. эффектам и реген) наложен на всю команду на 3 хода!")

# -----------------------------------------------------------------------------
# ТАЛАНТ, СЛЕДЫ И ХУКИ В BATTLEMANAGER
# -----------------------------------------------------------------------------

# Талант: потеря ХП от расхода ХП -> +2 ЭН фикс. (без ERR, макс +10 за действие) + E2 бафф
static func on_ally_hp_consumed(_target: CombatUnit, consumed: float, bm: BattleManager) -> void:
	if consumed <= 0.0 or bm == null:
		return
	var l := get_lenskaya_admin_unit(bm)
	if l == null or not l.is_alive():
		return
	var gained_now: float = float(l.get_meta("lenskaya_talent_energy_this_action", 0.0))
	if gained_now < 10.0:
		var add: float = minf(2.0, 10.0 - gained_now)
		l.gain_energy(add) # фиксированно, БЕЗ ERR!
		l.set_meta("lenskaya_talent_energy_this_action", gained_now + add)
		_trigger_e2_buff(l, bm)

# Белый хакер: при получении урона/расходе ХП другого союзника тратит 2.5% своего макс. ХП и хилит 40% потери
static func on_other_ally_hp_lost(target: CombatUnit, lost_amount: float, bm: BattleManager) -> void:
	if target == null or lost_amount <= 0.0 or bm == null:
		return
	if bool(bm.get_meta("lenskaya_wh_guard", false)):
		return
	var l := get_lenskaya_admin_unit(bm)
	if l == null or not l.is_alive() or target == l:
		return
	if int(l.get_meta("white_hacker_turns", 0)) <= 0:
		return
	bm.set_meta("lenskaya_wh_guard", true)
	_consume_hp(l, l.stats.max_hp * 0.025, bm, false, true, l)
	heal_by_lenskaya(l, target, lost_amount * 0.40, bm)
	bm.remove_meta("lenskaya_wh_guard")

static func _trigger_e2_buff(lenskaya: CombatUnit, bm: BattleManager) -> void:
	if lenskaya == null or lenskaya.eidolon < 2 or bm == null:
		return
	for u in bm.get_all_allies_and_memosprites(true):
		u.set_meta("lenskaya_e2_buff_turns", 1)
		u.set_meta("lenskaya_e2_buff_skip_tick", true)

# Воскрешение (1 раз за бой, E4: 1 раз за 5 ходов Ленской)
static func try_revive_ally(target: CombatUnit, bm: BattleManager) -> bool:
	if target == null or not target.is_ally or (target is Memosprite) or bm == null:
		return false
	var l := get_lenskaya_admin_unit(bm)
	if l == null or not l.is_alive() or target == l:
		return false
	if l.eidolon >= 4:
		if int(l.get_meta("lenskaya_revive_cooldown", 0)) > 0:
			return false
		l.set_meta("lenskaya_revive_cooldown", 5)
	else:
		if bool(l.get_meta("lenskaya_revive_used", false)):
			return false
		l.set_meta("lenskaya_revive_used", true)
	target.stats.hp = target.stats.max_hp * 0.60
	target.hp_changed.emit(target)
	_trigger_e2_buff(l, bm)
	bm.log_message("🕊 ТАЛАНТ ЛЕНСКОЙ ПА: %s воскрешён с 60%% макс. ХП (%d)!" % [target.display_name, int(target.stats.hp)])
	bm.unit_updated.emit(target)
	return true

# Множитель входящего исцеления (Белый хакер +10% всем, Талант +20% себе при <=5% ХП)
static func get_incoming_heal_multiplier(target: CombatUnit, bm: BattleManager) -> float:
	var mult: float = 1.0
	var l := get_lenskaya_admin_unit(bm)
	if l == null or not l.is_alive() or target == null or not target.is_ally:
		return mult
	if int(l.get_meta("white_hacker_turns", 0)) > 0:
		mult += 0.10
	if target == l and target.get_hp_ratio() <= 0.05:
		mult += 0.20
	return mult

# След 3: Если Векторов <= 50, отменяет общий бафф от Векторов и даёт +50% Бинарного урона всем союзникам
static func is_trace3_override_active(bm: BattleManager) -> bool:
	var l := get_lenskaya_admin_unit(bm)
	if l == null or not l.is_alive():
		return false
	return bm.get_console_vectors() <= 50

static func get_team_binary_dmg_bonus(bm: BattleManager) -> float:
	var bonus: float = 0.0
	var l := get_lenskaya_admin_unit(bm)
	if l == null or not l.is_alive():
		return bonus
	if bm.get_console_vectors() <= 50:
		bonus += 0.50
	if int(l.get_meta("lenskaya_e2_buff_turns", 0)) > 0:
		bonus += 0.40
	return bonus

# Начало хода любого союзника (След 1 авто-очищение, Антивирус реген, тик Белого хакера, откат E4)
static func on_ally_turn_start(unit: CombatUnit, bm: BattleManager) -> void:
	if unit == null or not unit.is_ally or bm == null:
		return
	var l := get_lenskaya_admin_unit(bm)
	if l != null and l.is_alive():
		if unit == l:
			sync_trace2_max_hp(l, bm)
			l.set_meta("lenskaya_talent_energy_this_action", 0.0)
			if int(l.get_meta("lenskaya_revive_cooldown", 0)) > 0:
				l.set_meta("lenskaya_revive_cooldown", maxi(0, int(l.get_meta("lenskaya_revive_cooldown", 0)) - 1))
			# Белый хакер тикает в начале каждого хода Ленской
			if int(l.get_meta("white_hacker_turns", 0)) > 0:
				if bool(l.get_meta("white_hacker_skip_tick", false)):
					l.set_meta("white_hacker_skip_tick", false)
				else:
					l.set_meta("white_hacker_turns", maxi(0, int(l.get_meta("white_hacker_turns", 0)) - 1))
		# След 1: при ХП <= 25% снимает 1 ослабление (приоритет контроль)
		if unit.get_hp_ratio() <= 0.25:
			cleanse_one_debuff(unit, bm)
		# Антивирус: реген 5% макс. ХП Ленской + 110 в начале хода
		if bool(unit.get_meta("antivirus_active", false)) and int(unit.get_meta("antivirus_turns", 0)) > 0:
			var regen: float = l.stats.max_hp * 0.05 + 110.0
			heal_by_lenskaya(l, unit, regen, bm)

# Конец хода любого союзника (тики Антивируса, +20% макс. ХП с E, E2 баффа)
static func on_ally_turn_end(unit: CombatUnit, bm: BattleManager) -> void:
	if unit == null or not unit.is_ally or bm == null:
		return
	if bool(unit.get_meta("antivirus_active", false)):
		var left_av: int = int(unit.get_meta("antivirus_turns", 0)) - 1
		unit.set_meta("antivirus_turns", left_av)
		if left_av <= 0:
			unit.set_meta("antivirus_active", false)
			unit.stats.effect_res = maxf(0.0, unit.stats.effect_res - 0.40)

	if bool(unit.get_meta("lenskaya_e_hp_buff_active", false)):
		if bool(unit.get_meta("lenskaya_e_hp_buff_skip_tick", false)):
			unit.set_meta("lenskaya_e_hp_buff_skip_tick", false)
		else:
			var left_hp: int = int(unit.get_meta("lenskaya_e_hp_buff_turns", 0)) - 1
			unit.set_meta("lenskaya_e_hp_buff_turns", left_hp)
			if left_hp <= 0:
				var amt: float = float(unit.get_meta("lenskaya_e_hp_buff_amount", 0.0))
				unit.stats.max_hp = maxf(1.0, unit.stats.max_hp - amt)
				unit.stats.hp = minf(unit.stats.hp, unit.stats.max_hp)
				unit.set_meta("lenskaya_e_hp_buff_active", false)
				unit.remove_meta("lenskaya_e_hp_buff_amount")

	if int(unit.get_meta("lenskaya_e2_buff_turns", 0)) > 0:
		if bool(unit.get_meta("lenskaya_e2_buff_skip_tick", false)):
			unit.set_meta("lenskaya_e2_buff_skip_tick", false)
		else:
			unit.set_meta("lenskaya_e2_buff_turns", maxi(0, int(unit.get_meta("lenskaya_e2_buff_turns", 0)) - 1))
