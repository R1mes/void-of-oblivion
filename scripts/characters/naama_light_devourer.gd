class_name NaamaLightDevourerAbilities
extends RefCounted

const ID: String = "naama_light_devourer"
const MAX_ENERGY: float = 140.0

static func create_unit(eidolon: int = 0) -> CombatUnit:
	var unit := CombatUnit.new()
	unit.setup_from_template({
		"id": ID,
		"name": "Наама • Пожирательница света",
		"element": CombatConstants.Element.ICE,
		"path": CombatConstants.Path.HARMONY,
		"is_ally": true,
		"eidolon": eidolon,
		"max_energy": MAX_ENERGY,
		"stats": {
			"hp": 2900,
			"atk": 1700,
			"def": 900,
			"spd": 109,
			"crit_rate": 0.05,
			"crit_dmg": 0.50,
			"effect_hit_rate": 0.0,
			"effect_res": 0.10,
			"break_effect": 0.60,
			"weakness_efficiency": 0.0,
			"damage_bonus": 0.0,
		},
	})
	unit.max_energy = MAX_ENERGY
	unit.energy = 0.0
	unit.set_meta("naama_ld_trace1_break_ready", false)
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

static func count_light_devourers(bm: BattleManager) -> int:
	if bm == null:
		return 0
	var cnt: int = 0
	for a in bm.allies:
		if a != null and is_light_devourer(a):
			cnt += 1
	return cnt

static func get_naama_share_be(naama: CombatUnit) -> float:
	if naama == null:
		return 0.0
	var eff_be: float = naama.get_effective_be()
	if int(naama.get_meta("naama_ld_q_turns", 0)) > 0:
		eff_be -= float(naama.get_meta("naama_ld_q_be_val", 0.0))
	if int(naama.get_meta("naama_ld_lord_turns", 0)) > 0:
		eff_be -= float(naama.get_meta("naama_ld_lord_be_val", 0.0))
	return maxf(0.0, eff_be)

static func pick_highest_max_energy_ally(naama: CombatUnit, bm: BattleManager) -> CombatUnit:
	if bm == null:
		return null
	var best: CombatUnit = null
	var best_e: float = -1.0
	for a in bm.allies:
		if a == null or not a.is_alive():
			continue
		if a.max_energy > best_e:
			best = a
			best_e = a.max_energy
		elif absf(a.max_energy - best_e) < 0.01 and best != null:
			if is_light_devourer(a) and not is_light_devourer(best):
				best = a
			elif a != naama and best == naama:
				best = a
	return best

static func pick_best_ult_target(naama: CombatUnit, bm: BattleManager) -> CombatUnit:
	if bm == null:
		return naama
	var best_ld: CombatUnit = null
	var best_ld_e: float = -1.0
	for a in bm.allies:
		if a == null or not a.is_alive() or a == naama:
			continue
		if is_light_devourer(a) and a.max_energy > best_ld_e:
			best_ld = a
			best_ld_e = a.max_energy
	if best_ld != null:
		return best_ld
	var best_any: CombatUnit = null
	var best_atk: float = -1.0
	for a in bm.allies:
		if a == null or not a.is_alive() or a == naama:
			continue
		if a.stats.atk > best_atk:
			best_any = a
			best_atk = a.stats.atk
	return best_any if best_any != null else naama

static func has_libido(enemy: CombatUnit) -> bool:
	if enemy == null:
		return false
	if bool(enemy.get_meta("naama_ld_libido_permanent", false)):
		return true
	return int(enemy.get_meta("naama_ld_libido_turns", 0)) > 0

static func _trigger_talent_3ld_bonus(naama: CombatUnit, bm: BattleManager) -> void:
	if naama == null or not naama.is_alive() or bm == null:
		return
	if count_light_devourers(bm) < 3:
		return
	bm.add_xaeroh(5)
	var top_ally := pick_highest_max_energy_ally(naama, bm)
	if top_ally != null and top_ally.is_alive():
		bm.gain_energy_with_err(top_ally, 5.0)
		bm.unit_updated.emit(top_ally)
		bm.log_message("❄️ [Талант Наамы • ПС (3+ Пожирателя света)] +5 Зеро и +5 энергии для %s!" % top_ally.display_name)
	else:
		bm.log_message("❄️ [Талант Наамы • ПС (3+ Пожирателя света)] +5 Зеро!")

static func apply_battle_start(naama: CombatUnit, bm: BattleManager) -> void:
	if naama == null or not naama.is_alive() or bm == null:
		return
	# След 2: В начале боя +25 энергии за каждого другого Пожирателя света в отряде
	var other_ld: int = 0
	for a in bm.allies:
		if a != null and a != naama and is_light_devourer(a):
			other_ld += 1
	if other_ld > 0:
		var en_gain: float = float(other_ld) * 25.0
		bm.gain_energy_with_err(naama, en_gain)
		bm.log_message("❄️ [След 2 Наамы • Пожирательницы света] В начале боя восстановлено %d энергии за %d союзников «Пожирателей света»!" % [int(en_gain), other_ld])

	# Э4: В начале боя Навык E активируется автоматически (бесплатно)
	if naama.eidolon >= 4:
		bm.log_message("💋 [Э4 Наамы • Пожирательницы света] Автоматическая активация Навыка E в начале боя!")
		_apply_skill_e_effect(naama, bm, false)

	# Э6: В начале боя восстанавливает себе и всем Пожирателям света 100% энергии и продвигает их действия на 100%
	if naama.eidolon >= 6:
		for ally in bm.get_all_allies_and_memosprites(true):
			if ally != null and ally.is_alive() and is_light_devourer(ally):
				ally.energy = ally.max_energy
				ally.advance_action(100.0)
				bm.unit_updated.emit(ally)
		bm.action_order_changed.emit()
		bm.log_message("🔥 [Э6 Наамы • Пожирательницы света] Все Пожиратели света получили 100%% энергии и 100%% продвижения действия!")

	bm.unit_updated.emit(naama)

static func apply_technique(naama: CombatUnit, bm: BattleManager) -> void:
	if naama == null or not naama.is_alive() or bm == null:
		return
	bm.add_xaeroh(20)
	var top_ally := pick_highest_max_energy_ally(naama, bm)
	if top_ally != null and top_ally.is_alive():
		top_ally.advance_action(60.0)
		var is_ld := is_light_devourer(top_ally)
		if is_ld:
			bm.gain_energy_with_err(top_ally, 60.0)
		bm.unit_updated.emit(top_ally)
		bm.action_order_changed.emit()
		if is_ld:
			bm.log_message("❄️ [Техника Наамы • Пожирательницы света] +20 Зеро! Действие %s продвинуто на 60%% и восстановлено 60 энергии!" % top_ally.display_name)
		else:
			bm.log_message("❄️ [Техника Наамы • Пожирательницы света] +20 Зеро! Действие %s продвинуто на 60%%!" % top_ally.display_name)
	else:
		bm.log_message("❄️ [Техника Наамы • Пожирательницы света] +20 Зеро!")
	bm.unit_updated.emit(naama)

static func execute_basic_attack(attacker: CombatUnit, target: CombatUnit, bm: BattleManager) -> void:
	if target == null or not target.is_alive():
		var living := bm.get_living_enemies()
		if living.is_empty():
			return
		target = living[0]
	attacker.set_meta("current_hit_toughness", 15.0)
	bm.log_message("❄️ %s применяет Базовую атаку по %s (100%% СА)!" % [attacker.display_name, target.display_name])
	var res := bm.calc_dmg(attacker, target, 1.00, 0.0, false, 0.0, 0.0, false, true, "Basic")
	bm.deal_damage(target, float(res.get("damage", 0.0)), attacker, CombatConstants.Element.ICE, bool(res.get("crit", false)), "Basic")
	ToughnessSystem.apply_weakness_hit(attacker, target, bm, 15.0 / 30.0)
	attacker.remove_meta("current_hit_toughness")
	bm.gain_skill_point()
	bm.gain_energy_with_err(attacker, 20.0)

static func execute_skill_q(attacker: CombatUnit, _target: CombatUnit, bm: BattleManager) -> bool:
	bm.add_xaeroh(20)
	var share_be: float = get_naama_share_be(attacker) * 0.20
	var we_bonus: float = 0.20

	for ally in bm.get_all_allies_and_memosprites(true):
		if ally == null or not ally.is_alive():
			continue
		var prev_we: float = float(ally.get_meta("naama_ld_q_we_applied", 0.0))
		var delta_we: float = we_bonus - prev_we
		if absf(delta_we) > 0.0001:
			ally.stats.weakness_efficiency += delta_we
			ally.set_meta("naama_ld_q_we_applied", we_bonus)
		ally.set_meta("naama_ld_q_be_val", share_be)
		ally.set_meta("naama_ld_q_turns", 1)
		if ally == bm.current_unit:
			ally.set_meta("naama_ld_q_skip_tick", true)
		if is_light_devourer(ally):
			ally.advance_action(10.0)
		bm.unit_updated.emit(ally)

	bm.action_order_changed.emit()
	var en_gain: float = 30.0 * (1.30 if attacker.eidolon >= 2 else 1.0)
	bm.gain_energy_with_err(attacker, en_gain)
	bm.log_message("❄️ %s использует Навык Q: +20 Зеро, всем союзникам +%d%% ЭП и +20%% Эфф. пробития (1 х.), Пожиратели света продвинуты на 10%%!" % [attacker.display_name, int(round(share_be * 100.0))])
	_trigger_talent_3ld_bonus(attacker, bm)
	bm.unit_updated.emit(attacker)
	return true

static func _apply_skill_e_effect(attacker: CombatUnit, bm: BattleManager, grant_energy: bool) -> void:
	bm.add_xaeroh(10)
	var is_perm: bool = attacker.eidolon >= 2
	for enemy in bm.get_living_enemies():
		if enemy == null or not enemy.is_alive():
			continue
		if is_perm:
			enemy.set_meta("naama_ld_libido_permanent", true)
			enemy.set_meta("naama_ld_libido_turns", -1)
		else:
			enemy.set_meta("naama_ld_libido_turns", 3)
		bm.unit_updated.emit(enemy)
	attacker.set_meta("naama_ld_trace1_break_ready", true)
	if grant_energy:
		bm.gain_energy_with_err(attacker, 30.0)
	var dur_txt := "бессрочно (Э2)" if is_perm else "3 х."
	bm.log_message("💋 %s использует Навык E: +10 Зеро! Все враги получили «Неутолимое либидо» (%s: +20%% получ. урона пробития/суперпробития, -10%% сопр. всем типам)!" % [attacker.display_name, dur_txt])
	_trigger_talent_3ld_bonus(attacker, bm)
	bm.unit_updated.emit(attacker)

static func execute_skill_e(attacker: CombatUnit, _target: CombatUnit, bm: BattleManager) -> bool:
	_apply_skill_e_effect(attacker, bm, true)
	return true

static func execute_ultimate(attacker: CombatUnit, target: CombatUnit, bm: BattleManager) -> void:
	if target == null or not target.is_alive() or not target.is_ally:
		target = pick_best_ult_target(attacker, bm)
	if target == null:
		return

	bm.add_xaeroh(40)
	var sp_gain: int = 2 if attacker.eidolon >= 1 else 1
	for _i in range(sp_gain):
		bm.gain_skill_point()

	if attacker.eidolon >= 1:
		target.set_meta("naama_ld_e1_turns", 3)
		if target == bm.current_unit:
			target.set_meta("naama_ld_e1_skip_tick", true)

	if is_light_devourer(target):
		var lord_be: float = get_naama_share_be(attacker) * 0.20
		var lord_sb_mult: float = 1.00 if attacker.eidolon >= 6 else 0.35
		target.set_meta("naama_ld_lord_turns", 2)
		target.set_meta("naama_ld_lord_be_val", lord_be)
		target.set_meta("naama_ld_lord_sb_mult", lord_sb_mult)
		if target == bm.current_unit:
			target.set_meta("naama_ld_lord_skip_tick", true)
		target.advance_action(100.0)
		bm.action_order_changed.emit()
		bm.log_message("🔥 %s использует Сверхспособность на %s: +40 Зеро, +%d ОН, продвижение 100%% и статус «Лорд Опустошения» (2 х.: +%d%% ЭП, +%d%% доп. Суперпробития)%s!" % [
			attacker.display_name, target.display_name, sp_gain, int(round(lord_be * 100.0)), int(round(lord_sb_mult * 100.0)),
			" + Э1 (+50% урона, +30% пробития, 3 х.)" if attacker.eidolon >= 1 else ""
		])
	else:
		target.set_meta("naama_ld_non_ld_dmg_turns", 2)
		if target == bm.current_unit:
			target.set_meta("naama_ld_non_ld_skip_tick", true)
		bm.log_message("❄️ %s использует Сверхспособность на %s: +40 Зеро, +%d ОН, наносимый урон +30%% (2 х.)%s!" % [
			attacker.display_name, target.display_name, sp_gain,
			" + Э1 (+50% урона, +30% пробития, 3 х.)" if attacker.eidolon >= 1 else ""
		])

	_trigger_talent_3ld_bonus(attacker, bm)
	bm.unit_updated.emit(target)
	bm.unit_updated.emit(attacker)

static func on_ally_zero_spent(spender: CombatUnit, amount: int, bm: BattleManager) -> void:
	if amount <= 0 or bm == null:
		return
	var naama := bm.get_naama_light_devourer_unit()
	if naama == null or not naama.is_alive():
		return
	bm.add_xaeroh(3)
	bm.gain_energy_with_err(naama, 5.0)
	if spender != null and spender.is_alive() and spender != naama:
		bm.gain_energy_with_err(spender, 5.0)
		bm.unit_updated.emit(spender)
	bm.unit_updated.emit(naama)
	bm.log_message("❄️ [Талант Наамы • ПС] Трата Зеро -> +3 Зеро команде, +5 энергии %s и Нааме!" % (spender.display_name if spender != null else "союзнику"))

static func on_ally_attack_hit_enemy(attacker: CombatUnit, enemy: CombatUnit, bm: BattleManager) -> void:
	if attacker == null or not attacker.is_ally or enemy == null or enemy.is_ally or bm == null:
		return
	var naama := bm.get_naama_light_devourer_unit()
	if naama == null or not naama.is_alive():
		return
	if not has_libido(enemy):
		return
	# След 1: максимум 5 Зеро за одну атаку по врагу/врагам с «Неутолимым либидо»
	if bool(bm.get_meta("naama_ld_trace1_attack_triggered", false)):
		return
	bm.set_meta("naama_ld_trace1_attack_triggered", true)
	bm.add_xaeroh(5)
	bm.log_message("💋 [След 1 Наамы • ПС] Атака по «Неутолимому либидо» восстановила +5 Зеро!")

static func on_enemy_weakness_broken(attacker: CombatUnit, target: CombatUnit, bm: BattleManager, _is_exo_break: bool = false) -> void:
	if bm == null or target == null or target.is_ally:
		return
	var naama := bm.get_naama_light_devourer_unit()
	if naama == null or not naama.is_alive():
		return
	if attacker == null or not attacker.is_ally:
		return

	# Талант (часть 1): при пробитии стойкости/псевдостойкости +5 энергии пробившему и Нааме, +3 Зеро команде
	bm.add_xaeroh(3)
	bm.gain_energy_with_err(naama, 5.0)
	if attacker != naama and attacker.is_alive():
		bm.gain_energy_with_err(attacker, 5.0)

	bm.log_message("❄️ [Талант Наамы • ПС] Пробитие %s -> +5 Зеро, +5 энергии!" % target.display_name)

	# След 1 (часть 2): пробитие врага с «Неутолимым либидо» -> +20 Зеро (1 раз за Навык E, на E2 — 1 раз за ход Наамы)
	if has_libido(target) and bool(naama.get_meta("naama_ld_trace1_break_ready", false)):
		naama.set_meta("naama_ld_trace1_break_ready", false)
		bm.add_xaeroh(20)
		bm.log_message("💋 [След 1 Наамы • ПС] Пробитие цели с «Неутолимым либидо» восстановило +20 Зеро!")

	# След 3: Наама доп. наносит 40% своего ледяного урона пробития; если пробивший — Пожиратель света, его урон +30% на 2 хода
	if target.is_alive():
		var extra_brk: float = DamageCalculator.calc_break_damage(naama, target, 0.40, CombatConstants.Element.ICE)
		bm.deal_damage(target, extra_brk, naama, CombatConstants.Element.ICE, false, "Break")
		bm.log_message("❄️ [След 3 Наамы • ПС] Доп. ледяной урон пробития (40%%): %d по %s!" % [int(extra_brk), target.display_name])
	if is_light_devourer(attacker) and attacker.is_alive():
		attacker.set_meta("naama_ld_trace3_dmg_turns", 2)
		if bm.current_unit == attacker:
			attacker.set_meta("naama_ld_trace3_dmg_skip_tick", true)
		bm.log_message("❄️ [След 3 Наамы • ПС] Урон %s повышен на +30%% (2 х.)!" % attacker.display_name)

	bm.unit_updated.emit(attacker)
	bm.unit_updated.emit(naama)

static func tick_unit_turn_start(unit: CombatUnit, _bm: BattleManager) -> void:
	if unit == null:
		return
	# E2 Наамы: След 1 (+20 Зеро за пробитие) обновляется в начале каждого хода Наамы
	if unit.id == ID and unit.eidolon >= 2 and unit.is_alive():
		unit.set_meta("naama_ld_trace1_break_ready", true)

static func tick_unit_turn_end(unit: CombatUnit, bm: BattleManager) -> void:
	if unit == null:
		return
	var changed: bool = false

	# Бафф Навыка Q (ЭП + Эфф. пробития, 1 ход)
	var q_t: int = int(unit.get_meta("naama_ld_q_turns", 0))
	if q_t > 0:
		if bool(unit.get_meta("naama_ld_q_skip_tick", false)):
			unit.set_meta("naama_ld_q_skip_tick", false)
		else:
			q_t -= 1
			unit.set_meta("naama_ld_q_turns", q_t)
			if q_t <= 0:
				var app_we: float = float(unit.get_meta("naama_ld_q_we_applied", 0.0))
				if absf(app_we) > 0.0001:
					unit.stats.weakness_efficiency -= app_we
				unit.remove_meta("naama_ld_q_we_applied")
				unit.remove_meta("naama_ld_q_be_val")
			changed = true

	# Лорд Опустошения (2 хода)
	var l_t: int = int(unit.get_meta("naama_ld_lord_turns", 0))
	if l_t > 0:
		if bool(unit.get_meta("naama_ld_lord_skip_tick", false)):
			unit.set_meta("naama_ld_lord_skip_tick", false)
		else:
			l_t -= 1
			unit.set_meta("naama_ld_lord_turns", l_t)
			if l_t <= 0:
				unit.remove_meta("naama_ld_lord_be_val")
				unit.remove_meta("naama_ld_lord_sb_mult")
			changed = true

	# Не-Пожиратель света ульт +30% урона (2 хода)
	var nld_t: int = int(unit.get_meta("naama_ld_non_ld_dmg_turns", 0))
	if nld_t > 0:
		if bool(unit.get_meta("naama_ld_non_ld_skip_tick", false)):
			unit.set_meta("naama_ld_non_ld_skip_tick", false)
		else:
			nld_t -= 1
			unit.set_meta("naama_ld_non_ld_dmg_turns", nld_t)
			changed = true

	# Э1 бафф (+50% урона, +30% урона пробития, 3 хода)
	var e1_t: int = int(unit.get_meta("naama_ld_e1_turns", 0))
	if e1_t > 0:
		if bool(unit.get_meta("naama_ld_e1_skip_tick", false)):
			unit.set_meta("naama_ld_e1_skip_tick", false)
		else:
			e1_t -= 1
			unit.set_meta("naama_ld_e1_turns", e1_t)
			changed = true

	# След 3: +30% урона Пожирателю света (2 хода)
	var t3_t: int = int(unit.get_meta("naama_ld_trace3_dmg_turns", 0))
	if t3_t > 0:
		if bool(unit.get_meta("naama_ld_trace3_dmg_skip_tick", false)):
			unit.set_meta("naama_ld_trace3_dmg_skip_tick", false)
		else:
			t3_t -= 1
			unit.set_meta("naama_ld_trace3_dmg_turns", t3_t)
			changed = true

	# Дебафф на враге: «Неутолимое либидо» (если не бессрочный от E2)
	if not unit.is_ally and not bool(unit.get_meta("naama_ld_libido_permanent", false)):
		var lib_t: int = int(unit.get_meta("naama_ld_libido_turns", 0))
		if lib_t > 0:
			lib_t -= 1
			unit.set_meta("naama_ld_libido_turns", lib_t)
			changed = true

	if changed and bm != null:
		bm.unit_updated.emit(unit)
