class_name SicirAbilities
extends RefCounted

const ID: String = "sicir"
const MAX_ENERGY: float = 170.0

static func create_unit(eidolon: int = 0) -> CombatUnit:
	var unit := CombatUnit.new()
	unit.setup_from_template({
		"id": ID,
		"name": "Сицир",
		"element": CombatConstants.Element.LIGHTNING,
		"path": CombatConstants.Path.NIHILITY,
		"is_ally": true,
		"eidolon": eidolon,
		"max_energy": MAX_ENERGY,
		"stats": {
			"hp": 2360,
			"atk": 1750,
			"def": 985,
			"spd": 109,
			"crit_rate": 0.05,
			"crit_dmg": 0.50,
			"effect_hit_rate": 0.30,
			"effect_res": 0.0,
			"break_effect": 0.0,
			"weakness_efficiency": 0.0,
			"damage_bonus": 0.0,
		},
	})
	unit.max_energy = MAX_ENERGY
	unit.energy = 0.0
	unit.set_meta("sicir_debt_stacks", 0)
	unit.set_meta("sicir_collector_stacks", 0)
	unit.set_meta("sicir_lead_storm_turns", 0)
	return unit

static func apply_traces(unit: CombatUnit, bm: BattleManager = null) -> void:
	# След 3: Если шанс попадания эффектов Сицир >= 70%, её сила атаки повышается на 80%
	if unit.stats.effect_hit_rate >= 0.70:
		if not unit.has_meta("sicir_t3_atk_applied"):
			unit.set_meta("sicir_t3_atk_applied", true)
			unit.statuses.self_atk_buff_percent += 0.80
			if bm != null:
				bm.log_message("⚡ [След 3] ШПЭ Сицир >= 70%%: Сила атаки повышена на +80%%!")

	# След 1 (>= 3 Небытия в отряде или E6): Скорость всех союзников пути Небытия +40%
	if bm != null:
		var nihility_spd_active: bool = unit.is_alive() and (get_nihility_allies_count(bm) >= 3 or unit.eidolon >= 6)
		var any_changed := false
		for ally in bm.get_all_allies_and_memosprites(false):
			if ally == null:
				continue
			var should_buff: bool = nihility_spd_active and ally.is_alive() and ally.path == CombatConstants.Path.NIHILITY
			if should_buff and not ally.has_meta("sicir_t1_spd_applied"):
				ally.set_meta("sicir_t1_spd_applied", true)
				ally.add_speed_modifier(0.40, 0.0)
				any_changed = true
			elif not should_buff and ally.has_meta("sicir_t1_spd_applied"):
				ally.remove_meta("sicir_t1_spd_applied")
				ally.remove_speed_modifier(0.40, 0.0)
				any_changed = true
		if any_changed:
			if nihility_spd_active:
				bm.log_message("⚡ [След 1 Сицир] В отряде >= 3 союзников Небытия: Скорость всех союзников Небытия повышена на +40%%!")
			bm.action_order_changed.emit()

static func get_nihility_allies_count(bm: BattleManager) -> int:
	var count := 0
	if bm == null:
		return 0
	for a in bm.allies:
		if a != null and a.is_alive() and a.path == CombatConstants.Path.NIHILITY:
			count += 1
	return count

static func get_skill_e_cost(unit: CombatUnit, bm: BattleManager) -> int:
	var cost := 2
	var nihility_count := get_nihility_allies_count(bm)
	# След 1 / Э6: Если >= 3 персонажей Небытия или Э6, стоимость Навыка E понижается на 1 ОН
	if nihility_count >= 3 or unit.eidolon >= 6:
		cost -= 1
	# Техника: Следующий Навык E стоит на 1 ОН меньше
	if bool(unit.get_meta("sicir_tech_free_sp", false)):
		cost -= 1
	return maxi(0, cost)

static func is_zone_active(unit: CombatUnit) -> bool:
	return int(unit.get_meta("sicir_lead_storm_turns", 0)) > 0

static func on_turn_started(unit: CombatUnit, bm: BattleManager) -> void:
	apply_traces(unit, bm)
	# Уменьшение длительности зоны в начале хода Сицир
	var zone_turns := int(unit.get_meta("sicir_lead_storm_turns", 0))
	if zone_turns > 0:
		zone_turns -= 1
		unit.set_meta("sicir_lead_storm_turns", zone_turns)
		if zone_turns <= 0:
			bm.log_message("🌪 Зона Сицир «Свинцовая буря» рассеялась.")
			# Очищаем дебаффы снижения СА и сопротивлений зоны с врагов
			for e in bm.enemies:
				if e != null:
					e.remove_meta("sicir_zone_atk_debuff_count")
					e.remove_meta("sicir_lead_storm_res_debuff")
					e.statuses.atk_buff_percent = 0.0
					e.statuses.atk_buff_turns = 0
					bm.unit_updated.emit(e)
		else:
			bm.log_message("🌪 Зона «Свинцовая буря» активна (осталось ходов: %d)." % zone_turns)

static func execute_basic_attack(attacker: CombatUnit, target: CombatUnit, bm: BattleManager) -> void:
	if target == null or not target.is_alive():
		return
	bm.log_message("⚡ %s применяет Базовую атаку по %s!" % [attacker.display_name, target.display_name])
	var dmg_res := bm.calc_dmg(attacker, target, 0.90, 0.0, false, 0.0, 0.0, false, false, "Basic")
	bm.deal_damage(target, float(dmg_res.get("damage", 0.0)), attacker, CombatConstants.Element.LIGHTNING, bool(dmg_res.get("crit", false)), "Basic")
	bm.gain_sp(1)
	bm.gain_energy_with_err(attacker, 20.0)

static func execute_enhanced_basic(attacker: CombatUnit, target: CombatUnit, bm: BattleManager) -> void:
	if target == null or not target.is_alive():
		return
	var collector := int(attacker.get_meta("sicir_collector_stacks", 0))
	var nihility_count := get_nihility_allies_count(bm)
	var is_e6 := attacker.eidolon >= 6
	var trace1_bonus := (nihility_count < 3) or is_e6

	# Основной урон: (165 + 20 * Коллектор)% СА
	var main_mult := 1.65 + 0.20 * float(collector)
	# Урон по соседним: (70 + 12 * Коллектор)% СА
	var blast_mult := 0.70 + 0.12 * float(collector)
	# Если уровней Коллектора больше 5, урон этой атаки повышается на 20%
	var collector_gt5_bonus := 0.20 if collector > 5 else 0.0

	if trace1_bonus:
		# След 1: Урон Усиленной базовой атаки повышается на 100%
		main_mult *= 2.0
		blast_mult *= 2.0

	bm.log_message("⚡ %s применяет Усиленную базовую атаку [Коллектор: %d]!" % [attacker.display_name, collector])

	var targets: Array = bm.get_blast_targets(target) # [main, left, right]
	for idx in range(targets.size()):
		var t: CombatUnit = targets[idx]
		if t != null and t.is_alive():
			var mult := main_mult if idx == 0 else blast_mult
			var debuff_count := bm.get_unit_debuff_count(t)
			var debuff_bonus := (0.30 if debuff_count >= 5 else 0.0) + collector_gt5_bonus

			var dmg_res := bm.calc_dmg(attacker, t, mult, 0.0, false, debuff_bonus, 0.0, false, false, "EnhancedBasic")
			var is_crit := bool(dmg_res.get("crit", false))
			var dealt := float(dmg_res.get("damage", 0.0))
			bm.deal_damage(t, dealt, attacker, CombatConstants.Element.LIGHTNING, is_crit, "EnhancedBasic")

			# След 1: за каждый потраченный стак Коллектора наносит доп. 30% СА отдельными ударами
			if trace1_bonus and collector > 0:
				for s in range(collector):
					if t.is_alive():
						var extra_res := bm.calc_dmg(attacker, t, 0.30, 0.0, false, collector_gt5_bonus, 0.0, false, false, "sicir_trace1_extra")
						bm.deal_damage(t, float(extra_res.get("damage", 0.0)), attacker, CombatConstants.Element.LIGHTNING, bool(extra_res.get("crit", false)), "sicir_trace1_extra")

			# Э2: При крите в зоне шанс равный EHR нанести 60% доп. урона до 4 раз подряд
			if is_crit and is_zone_active(attacker) and attacker.eidolon >= 2:
				_trigger_e2_chain(attacker, t, dealt, bm)

	# Сбрасывает уровни Коллектора до 0
	attacker.set_meta("sicir_collector_stacks", 0)
	bm.gain_sp(1)
	bm.gain_energy_with_err(attacker, 20.0)
	bm.unit_updated.emit(attacker)

static func execute_skill_q(attacker: CombatUnit, bm: BattleManager) -> void:
	var debt := int(attacker.get_meta("sicir_debt_stacks", 0))
	if debt < 4:
		bm.log_message("⚠ Недостаточно уровней «Долга» (%d/4) для Навыка Q Сицир!" % debt)
		return
	attacker.set_meta("sicir_debt_stacks", debt - 4)
	var collector := int(attacker.get_meta("sicir_collector_stacks", 0)) + 1
	attacker.set_meta("sicir_collector_stacks", collector)
	bm.log_message("⚖ %s использует Навык Q: израсходовано 4 «Долга» (осталось: %d), получен 1 «Коллектор» (всего: %d)!" % [
		attacker.display_name, debt - 4, collector
	])
	# Продолжительность баффов не уменьшается
	attacker.set_meta("skip_buff_tick_this_action", true)
	bm.gain_energy_with_err(attacker, 5.0)
	bm.unit_updated.emit(attacker)

static func execute_skill_e(attacker: CombatUnit, bm: BattleManager) -> void:
	if bool(attacker.get_meta("sicir_tech_free_sp", false)):
		attacker.remove_meta("sicir_tech_free_sp")

	attacker.set_meta("sicir_lead_storm_turns", 3)
	bm.log_message("🌪 %s активирует зону «Свинцовая буря» на 3 хода!" % attacker.display_name)

	# Сопротивление ко всем элементам всех противников уменьшается на 20% (ослабление)
	var nihility_count := get_nihility_allies_count(bm)
	var is_e6 := attacker.eidolon >= 6
	var has_trace_1: bool = bool(attacker.get_meta("trace_1_unlocked", false))
	var disables_res := has_trace_1 and nihility_count < 3 and not is_e6
	if not disables_res:
		for e in bm.enemies:
			if e != null and e.is_alive():
				e.set_meta("sicir_lead_storm_res_debuff", true)
				bm.notify_debuff_applied(e, attacker)
				bm.unit_updated.emit(e)

	bm.gain_energy_with_err(attacker, 30.0)
	bm.unit_updated.emit(attacker)

static func execute_ultimate(attacker: CombatUnit, bm: BattleManager) -> void:
	# Получает 2 уровня Коллектора
	var collector := int(attacker.get_meta("sicir_collector_stacks", 0)) + 2
	attacker.set_meta("sicir_collector_stacks", collector)
	bm.log_message("⚡ %s применяет Сверхспособность! Получено 2 «Коллектора» (всего: %d)." % [attacker.display_name, collector])

	# След 2: продлевает длительность всех ослаблений на противниках на 1 ход
	_extend_enemy_debuffs(bm)

	# 150% СА в 3 удара (40%, 40%, 70%)
	var hit_splits := [0.40, 0.40, 0.70]
	var living_enemies: Array = bm.get_living_enemies()

	for hit_pct in hit_splits:
		for e in living_enemies:
			if e != null and e.is_alive():
				var dmg_res := bm.calc_dmg(attacker, e, hit_pct, 0.0, false, 0.0, 0.0, false, false, "Ultimate")
				var is_crit := bool(dmg_res.get("crit", false))
				var dealt := float(dmg_res.get("damage", 0.0))
				bm.deal_damage(e, dealt, attacker, CombatConstants.Element.LIGHTNING, is_crit, "Ultimate")

				if is_crit and is_zone_active(attacker) and attacker.eidolon >= 2:
					_trigger_e2_chain(attacker, e, dealt, bm)

	# С базовым шансом 90% накладывает ослабление «Стрельба по коленям»
	for e in living_enemies:
		if e != null and e.is_alive():
			var chance := _calc_debuff_chance(0.90, attacker, e)
			if randf() <= chance:
				e.set_meta("sicir_kneecapping", true)
				bm.log_message("🎯 На %s наложено ослабление «Стрельба по коленям»!" % e.display_name)
				bm.notify_debuff_applied(e, attacker)

static func _extend_enemy_debuffs(bm: BattleManager) -> void:
	for e in bm.enemies:
		if e != null and e.is_alive():
			# Продление статусов стойкости / контроля
			if e.statuses.suppression_turns > 0:
				e.statuses.suppression_turns += 1
			if e.statuses.imaginary_spd_debuff_turns > 0:
				e.statuses.imaginary_spd_debuff_turns += 1
			# Продление снижений защиты
			if e.has_meta("def_reductions"):
				var reds: Dictionary = e.get_meta("def_reductions")
				for k in reds:
					var r = reds[k]
					if r is Dictionary and r.has("turns"):
						r["turns"] = int(r["turns"]) + 1
			# Продление меток ослаблений
			for meta_key in e.get_meta_list():
				if meta_key.ends_with("_turns") and int(e.get_meta(meta_key, 0)) > 0:
					e.set_meta(meta_key, int(e.get_meta(meta_key, 0)) + 1)
	bm.log_message("⏳ [След 2] Сверхспособность Сицир продлила длительность всех ослаблений на противниках на 1 ход!")

static func _calc_debuff_chance(base_chance: float, attacker: CombatUnit, target: CombatUnit) -> float:
	var ehr := attacker.stats.effect_hit_rate
	var eres := target.stats.effect_res
	return clampf(base_chance * (1.0 + ehr) * (1.0 - eres), 0.0, 1.0)

static func on_ally_attacked_enemy(ally: CombatUnit, target: CombatUnit, bm: BattleManager, tag_override: String = "") -> void:
	var sicir: CombatUnit = bm.get_sicir_unit()
	if sicir == null or not sicir.is_alive():
		return

	# Зона «Свинцовая буря»: при нанесении урона любыми союзниками понижает СА цели на 4% до конца зоны (до 5 стаков)
	# Исключаем чистый урон и DoT для избежания повторного наложения от одной и той же атаки
	if is_zone_active(sicir) and target != null and target.is_alive() and tag_override != "True Damage" and tag_override != "DoT":
		var current_shreds := int(target.get_meta("sicir_zone_atk_debuff_count", 0))
		if current_shreds < 5:
			current_shreds += 1
			target.set_meta("sicir_zone_atk_debuff_count", current_shreds)
			target.statuses.atk_buff_percent = -0.04 * float(current_shreds)
			target.statuses.atk_buff_turns = 99
			target.statuses.atk_buff_source = "Сицир"
			bm.log_message("🌪 Зона Сицир: СА %s снижена на %d%% (ослабление, стаков: %d/5)!" % [target.display_name, current_shreds * 4, current_shreds])
			bm.notify_debuff_applied(target, sicir)
			bm.unit_updated.emit(target)

	# Проверка бонуса энергии при атаке цели со снижением защиты таланта Сицир во время своего хода:
	# Союзник Сицир (не сама Сицир) восстанавливает 10 энергии во время своего хода.
	# Максимум 10 энергии за 1 атаку. Последующие атаки этого союзника по цели с понижением Защиты
	# от Таланта Сицир не восстановят ему энергию. Этот эффект сбрасывается при повторном срабатывании Бонус-атаки Таланта Сицир.
	var is_sicir: bool = (ally == sicir or ally.id == ID)
	var is_turn_owner: bool = (bm.current_unit == ally and not bm._is_processing_ult_queue and tag_override != "Ultimate" and not tag_override.begins_with("ult") and tag_override != "FollowUp" and not tag_override.ends_with("_fua") and tag_override != "True Damage" and tag_override != "DoT")
	if not is_sicir and is_turn_owner and target != null and target.has_meta("sicir_talent_def_active") and bool(target.get_meta("sicir_talent_def_active", false)):
		if not bool(ally.get_meta("sicir_talent_energy_credited", false)):
			ally.set_meta("sicir_talent_energy_credited", true)
			bm.gain_energy_with_err(ally, 10.0)
			bm.log_message("🔋 Союзник %s получил +10 энергии за атаку цели под ослаблением Таланта Сицир (макс. 10 за атаку, 1 раз за цикл Таланта)!" % ally.display_name)
			bm.unit_updated.emit(ally)

	# Проверка «Стрельба по коленям»:
	# Срабатывает при атаке союзника (не Сицир, либо при Э6 включая союзников Небытия)
	var can_trigger_kneecap: bool = (ally != sicir) or (sicir.eidolon >= 6 and ally.path == CombatConstants.Path.NIHILITY)
	if can_trigger_kneecap and target != null and target.is_alive() and bool(target.get_meta("sicir_kneecapping", false)):
		_trigger_kneecapping_fua(sicir, target, bm)

static func _trigger_kneecapping_fua(sicir: CombatUnit, target: CombatUnit, bm: BattleManager) -> void:
	if sicir.has_meta("is_triggering_sicir_kneecap"):
		return
	sicir.set_meta("is_triggering_sicir_kneecap", true)
	target.remove_meta("sicir_kneecapping")
	var prev_action_id: int = bm.current_attack_action_id
	bm.current_attack_action_id += 1
	bm.advance_fua_sequence()
	bm.start_attack_action()

	bm.log_message("🎯 Сицир проводит Бонус-атаку («Стрельба по коленям») по %s!" % target.display_name)
	var dmg_res := bm.calc_dmg(sicir, target, 0.60, 0.0, false, 0.0, 0.0, false, false, "sicir_kneecap_fua")
	var is_crit := bool(dmg_res.get("crit", false))
	var dealt := float(dmg_res.get("damage", 0.0))
	bm.deal_damage(target, dealt, sicir, CombatConstants.Element.LIGHTNING, is_crit, "sicir_kneecap_fua")

	# Понижает скорость на 10% на 1 ход как ослабление (не складывается бесконечно!)
	if target.is_alive():
		if not bool(target.get_meta("sicir_spd_debuff_applied", false)):
			target.add_speed_modifier(-0.10, 0.0)
			target.set_meta("sicir_spd_debuff_applied", true)
		target.set_meta("sicir_spd_debuff_turns", 1)
		target.set_meta("sicir_spd_debuff_skip_tick", true)
		bm.log_message("🎯 Скорость %s понижена на 10%% на 1 ход!" % target.display_name)
		bm.notify_debuff_applied(target, sicir)
		bm.unit_updated.emit(target)

	if is_crit and is_zone_active(sicir) and sicir.eidolon >= 2:
		_trigger_e2_chain(sicir, target, dealt, bm)

	bm.finish_attack_action()
	bm.current_attack_action_id = prev_action_id
	sicir.remove_meta("is_triggering_sicir_kneecap")

static func on_debuff_applied(target: CombatUnit, bm: BattleManager) -> void:
	var sicir: CombatUnit = bm.get_sicir_unit()
	if sicir == null or not sicir.is_alive():
		return

	# Ограничение: максимум 2 уровня Статуса «Долг» за одно действие союзника/противника
	var current_act_id: int = bm.current_attack_action_id
	var debts_by_action: Dictionary = sicir.get_meta("sicir_debts_by_action", {})
	var action_debt_gained: int = int(debts_by_action.get(current_act_id, 0))

	if action_debt_gained >= 2:
		return

	action_debt_gained += 1
	debts_by_action[current_act_id] = action_debt_gained
	sicir.set_meta("sicir_debts_by_action", debts_by_action)
	sicir.set_meta("sicir_debt_last_action_id", current_act_id)
	sicir.set_meta("sicir_debt_action_gained", action_debt_gained)

	var debt := int(sicir.get_meta("sicir_debt_stacks", 0)) + 1
	sicir.set_meta("sicir_debt_stacks", debt)
	bm.log_message("⚖ Талант: Сицир получает +1 «Долг» (всего: %d/30)." % debt)

	if debt >= 30:
		_trigger_talent_follow_up(sicir, bm)

static func on_ally_ultimate_used(ally: CombatUnit, bm: BattleManager) -> void:
	var sicir: CombatUnit = bm.get_sicir_unit()
	if sicir == null or not sicir.is_alive():
		return
	# Э1: Когда любой союзник использует Сверхспособность, Сицир получает 7 уровней «Долга»
	if sicir.eidolon >= 1:
		var debt := int(sicir.get_meta("sicir_debt_stacks", 0)) + 7
		sicir.set_meta("sicir_debt_stacks", debt)
		bm.log_message("⚖ [Э1] Сверхспособность союзника %s даёт Сицир +7 «Долга» (всего: %d/30)!" % [ally.display_name, debt])
		if debt >= 30:
			_trigger_talent_follow_up(sicir, bm)

static func _trigger_talent_follow_up(sicir: CombatUnit, bm: BattleManager) -> void:
	if sicir.has_meta("is_triggering_sicir_talent"):
		return
	sicir.set_meta("is_triggering_sicir_talent", true)
	sicir.set_meta("sicir_debt_stacks", 0)

	# Сброс ограничения восстановления энергии от Таланта для всех союзников
	for a in bm.get_all_allies_and_memosprites(false):
		if a != null:
			a.remove_meta("sicir_talent_energy_credited")

	bm.log_message("⚖ Талант: Долг Сицир достиг 30! Сброс Долга, очищение контроля и восстановление 40%% энергии.")

	# Снимает с Сицир все эффекты контроля
	sicir.statuses.skip_next_turn = false
	sicir.statuses.suppression_turns = 0
	sicir.statuses.suppression_stacks = 0
	sicir.statuses.imaginary_chains_turns = 0
	sicir.statuses.entanglement_stacks = 0
	sicir.statuses.break_status = ""
	sicir.statuses.break_status_turns = 0

	# Восстанавливает 40% от макс. энергии
	bm.gain_energy_with_err(sicir, sicir.max_energy * 0.40)

	# Э4: Бонус-атака таланта восстанавливает 2 ОН
	if sicir.eidolon >= 4:
		bm.gain_sp(2)
		bm.log_message("⚖ [Э4] Бонус-атака таланта Сицир восстановила +2 ОН!")

	# Э1: Сила атаки всех союзников повышается на 70% на 1 ход
	if sicir.eidolon >= 1:
		for a in bm.get_all_allies_and_memosprites(true):
			a.statuses.self_atk_buff_percent += 0.70
			a.set_meta("sicir_e1_atk_buff_turns", 1)
		bm.log_message("⚖ [Э1] Сила атаки всех союзников повышена на +70%% на 1 ход!")

	var prev_action_id: int = bm.current_attack_action_id
	bm.current_attack_action_id += 1
	bm.advance_fua_sequence()
	bm.start_attack_action()

	# С базовым шансом 90% снижает защиту всех противников на 40% на 1 ход
	for e in bm.enemies:
		if e != null and e.is_alive():
			var chance := _calc_debuff_chance(0.90, sicir, e)
			if randf() <= chance:
				bm.apply_def_reduction(e, "sicir_talent_def", 0.40, 1)
				e.set_meta("sicir_talent_def_active", true)

	# Наносит 200% СА электрического урона всем противникам
	for e in bm.get_living_enemies():
		if e != null and e.is_alive():
			var dmg_res := bm.calc_dmg(sicir, e, 2.00, 0.0, false, 0.0, 0.0, false, false, "sicir_talent_fua")
			var is_crit := bool(dmg_res.get("crit", false))
			var dealt := float(dmg_res.get("damage", 0.0))
			bm.deal_damage(e, dealt, sicir, CombatConstants.Element.LIGHTNING, is_crit, "sicir_talent_fua")

			if is_crit and is_zone_active(sicir) and sicir.eidolon >= 2:
				_trigger_e2_chain(sicir, e, dealt, bm)
	bm.finish_attack_action()
	bm.current_attack_action_id = prev_action_id
	sicir.remove_meta("is_triggering_sicir_talent")

static func _trigger_e2_chain(attacker: CombatUnit, target: CombatUnit, base_damage: float, bm: BattleManager) -> void:
	# Э2: При нанесении Крит. урона с вероятностью, равной шансу попадания эффектов Сицир,
	# наносит доп. урон в размере 60% от нанесённого. Может критовать и наноситься до 4 раз подряд.
	var cur_dmg := base_damage
	var ehr_prob := clampf(attacker.stats.effect_hit_rate, 0.0, 1.0)

	for chain_idx in range(4):
		if target == null or not target.is_alive():
			break
		if randf() > ehr_prob:
			break # Не сработало по вероятности EHR

		var proc_dmg := cur_dmg * 0.60
		# Проверка на крит дополнительного удара
		var is_crit := randf() <= attacker.stats.crit_rate
		if is_crit:
			proc_dmg *= (1.0 + attacker.stats.crit_dmg)

		bm.log_message("⚡ [Э2] Дополнительный удар %d/4: %d урона (Крит: %s)!" % [chain_idx + 1, int(proc_dmg), str(is_crit)])
		bm.deal_damage(target, proc_dmg, attacker, CombatConstants.Element.LIGHTNING, is_crit, "sicir_e2_chain")
		cur_dmg = proc_dmg

static func apply_technique(enemies: Array, attacker: CombatUnit, bm: BattleManager) -> void:
	bm.log_message("⚡ Атакующая техника Сицир: 120% СА урона всем врагам и задержка действия на 40%!")
	attacker.set_meta("sicir_tech_free_sp", true)

	for e in enemies:
		if e != null and e.is_alive():
			var dmg_res := bm.calc_dmg(attacker, e, 1.20, 0.0, false, 0.0, 0.0, false, false, "Technique")
			bm.deal_damage(e, float(dmg_res.get("damage", 0.0)), attacker, CombatConstants.Element.LIGHTNING, bool(dmg_res.get("crit", false)), "Technique")
			e.delay_action(40.0)
	bm.action_order_changed.emit()
