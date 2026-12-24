class_name SatomiAbilities
extends RefCounted

const ID: String = "satomi"
const MAX_ENERGY: float = 160.0

static func create_unit(eidolon: int = 0) -> CombatUnit:
	var unit := CombatUnit.new()
	unit.setup_from_template({
		"id": ID,
		"name": "Сатоми",
		"element": CombatConstants.Element.LIGHTNING,
		"path": CombatConstants.Path.ERUDITION,
		"is_ally": true,
		"eidolon": eidolon,
		"max_energy": MAX_ENERGY,
		"stats": {
			"hp": 2700,
			"atk": 2000,
			"def": 780,
			"spd": 107,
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
	unit.set_meta("satomi_lust_stacks", 0)
	unit.set_meta("satomi_lust_turns", 0)
	unit.set_meta("satomi_lust_applied_pct", 0.0)
	unit.set_meta("satomi_antimatter_burst", false)
	unit.set_meta("satomi_smoldering_charges", 0)
	unit.set_meta("satomi_burst_hit_step", 0)
	unit.set_meta("satomi_talent_charges", 0)
	unit.set_meta("satomi_skill_e_disabled", false)
	return unit

static func get_max_talent_charges(unit: CombatUnit) -> int:
	if unit != null and unit.eidolon >= 6:
		return 20
	return 10

static func is_in_antimatter_burst(unit: CombatUnit) -> bool:
	return unit != null and bool(unit.get_meta("satomi_antimatter_burst", false))

static func can_use_skill_q(unit: CombatUnit) -> bool:
	return not is_in_antimatter_burst(unit)

static func can_use_skill_e(unit: CombatUnit) -> bool:
	if is_in_antimatter_burst(unit):
		return false
	return not bool(unit.get_meta("satomi_skill_e_disabled", false))

static func can_use_ultimate(unit: CombatUnit) -> bool:
	return not is_in_antimatter_burst(unit)

static func apply_battle_start(unit: CombatUnit, bm: BattleManager) -> void:
	if unit == null or not unit.is_alive():
		return
	if unit.eidolon >= 6:
		var max_c := get_max_talent_charges(unit)
		var cur_c := int(unit.get_meta("satomi_talent_charges", 0))
		unit.set_meta("satomi_talent_charges", mini(max_c, cur_c + 5))
		if bm != null:
			bm.log_message("⚡ [Э6 Сатоми] В начале боя Сатоми получает 5 ед. заряда таланта (%d/%d)!" % [int(unit.get_meta("satomi_talent_charges", 0)), max_c])
			bm.unit_updated.emit(unit)

static func is_elite_or_boss(target: CombatUnit) -> bool:
	if target == null:
		return false
	if target.is_elite or bool(target.get_meta("is_boss", false)) or bool(target.get_meta("is_weekly_boss", false)):
		return true
	if target.id.contains("boss"):
		return true
	return target.id in [
		"void_boss", "masked_silhouette", "shoji_vz", "velzebul_boss",
		"rimes_final_boss", "kyle_rebel_leader", "chronomaster_boss",
		"chronomaster_naama", "distortion_boss", "beelzebub_devourer",
		"jeff_greed_boss", "corrupted_light_devourer", "empyrean_spirit_dotseva",
	]

static func _add_lust_of_destruction(unit: CombatUnit, bm: BattleManager) -> void:
	var old_stacks := int(unit.get_meta("satomi_lust_stacks", 0))
	var new_stacks := mini(3, old_stacks + 1)
	var old_pct := float(unit.get_meta("satomi_lust_applied_pct", 0.0))
	var new_pct := float(new_stacks) * 0.25
	var delta := new_pct - old_pct
	if absf(delta) > 0.0001:
		unit.add_speed_modifier(delta, 0.0)
	unit.set_meta("satomi_lust_stacks", new_stacks)
	unit.set_meta("satomi_lust_applied_pct", new_pct)
	unit.set_meta("satomi_lust_turns", 1)
	unit.set_meta("satomi_lust_skip_tick", true)
	if bm != null:
		bm.log_message("⚡ Сатоми получает «Жажду разрушения» (%d/3, СКР +%d%% на 1 ход)!" % [new_stacks, new_stacks * 25])
		bm.action_order_changed.emit()
		bm.unit_updated.emit(unit)

static func clear_lust_of_destruction(unit: CombatUnit) -> void:
	if unit == null:
		return
	var applied := float(unit.get_meta("satomi_lust_applied_pct", 0.0))
	if absf(applied) > 0.0001:
		unit.remove_speed_modifier(applied, 0.0)
	unit.set_meta("satomi_lust_stacks", 0)
	unit.set_meta("satomi_lust_turns", 0)
	unit.set_meta("satomi_lust_applied_pct", 0.0)

static func tick_turn_start(unit: CombatUnit, bm: BattleManager) -> void:
	if unit == null or unit.id != ID:
		return
	var lust_turns := int(unit.get_meta("satomi_lust_turns", 0))
	if lust_turns > 0:
		if bool(unit.get_meta("satomi_lust_skip_tick", false)):
			unit.set_meta("satomi_lust_skip_tick", false)
		else:
			lust_turns -= 1
			if lust_turns <= 0:
				clear_lust_of_destruction(unit)
				if bm != null:
					bm.log_message("⚡ «Жажда разрушения» Сатоми истекла.")
					bm.action_order_changed.emit()
					bm.unit_updated.emit(unit)
			else:
				unit.set_meta("satomi_lust_turns", lust_turns)

static func execute_basic_attack(attacker: CombatUnit, target: CombatUnit, bm: BattleManager) -> void:
	if target == null or not target.is_alive():
		var living := bm.get_living_enemies()
		if living.is_empty():
			return
		target = living[0]

	attacker.set_meta("current_hit_toughness", 10.0)
	bm.log_message("⚡ %s применяет Базовую атаку по %s (100%% СА)!" % [attacker.display_name, target.display_name])
	var dmg_res := bm.calc_dmg(attacker, target, 1.00, 0.0, false, 0.0, 0.0, false, true, "Basic")
	bm.deal_damage(target, float(dmg_res.get("damage", 0.0)), attacker, CombatConstants.Element.LIGHTNING, bool(dmg_res.get("crit", false)), "Basic")
	ToughnessSystem.apply_weakness_hit(attacker, target, bm, 10.0 / 30.0)
	attacker.remove_meta("current_hit_toughness")

	_add_lust_of_destruction(attacker, bm)
	bm.gain_skill_point()
	bm.gain_energy_with_err(attacker, 20.0)

static func _apply_enhanced_basic_toughness(attacker: CombatUnit, enemy: CombatUnit, bm: BattleManager, base_tgh: float) -> void:
	if enemy == null or not enemy.is_alive():
		return
	var has_lightning_weakness := CombatConstants.element_matches_weakness(CombatConstants.Element.LIGHTNING, enemy.weaknesses)
	var eff_tgh := base_tgh if has_lightning_weakness else (base_tgh * 0.80)
	ToughnessSystem.apply_weakness_hit(attacker, enemy, bm, eff_tgh / 30.0, true)

static func execute_enhanced_basic_step(attacker: CombatUnit, target: CombatUnit, bm: BattleManager) -> bool:
	var step: int = int(attacker.get_meta("satomi_burst_hit_step", 0))
	var living := bm.get_living_enemies()
	if living.is_empty():
		_finish_enhanced_basic(attacker, bm)
		return true

	attacker.set_meta("is_enhanced_basic", true)
	var e2_dmg_bonus: float = 0.30 if attacker.eidolon >= 2 else 0.0
	var e2_main_tgh: float = 15.0 if attacker.eidolon >= 2 else 10.0
	var preview_charges: int = int(attacker.get_meta("satomi_talent_charges", 0))
	var preview_univ_tgh: float = 2.0 + float(preview_charges) * 1.5

	if step == 0 or step == 1:
		if target == null or not target.is_alive():
			target = living[0]
		var hit_num := step + 1
		bm.log_message("⚡🔥 %s — «Пылающая гордыня» (Удар %d/3) по %s!" % [attacker.display_name, hit_num, target.display_name])
		var neighbors := bm.get_adjacent_enemies(target)

		if target != null and target.is_alive():
			var has_lw_main := CombatConstants.element_matches_weakness(CombatConstants.Element.LIGHTNING, target.weaknesses)
			var main_total_tgh := (30.0 if attacker.eidolon < 2 else 40.0) * (1.0 if has_lw_main else 0.80) + preview_univ_tgh
			attacker.set_meta("current_hit_toughness", main_total_tgh)
			var res_main := bm.calc_dmg(attacker, target, 1.20, e2_dmg_bonus, false, 0.0, 0.0, false, true, "EnhancedBasic")
			bm.deal_damage(target, float(res_main.get("damage", 0.0)), attacker, CombatConstants.Element.LIGHTNING, bool(res_main.get("crit", false)), "EnhancedBasic")
			_apply_enhanced_basic_toughness(attacker, target, bm, e2_main_tgh)

		for adj in neighbors:
			if adj != null and adj.is_alive():
				var has_lw_adj := CombatConstants.element_matches_weakness(CombatConstants.Element.LIGHTNING, adj.weaknesses)
				var adj_total_tgh := 20.0 * (1.0 if has_lw_adj else 0.80) + preview_univ_tgh
				attacker.set_meta("current_hit_toughness", adj_total_tgh)
				var res_adj := bm.calc_dmg(attacker, adj, 0.90, 0.0, false, 0.0, 0.0, false, true, "EnhancedBasic")
				bm.deal_damage(adj, float(res_adj.get("damage", 0.0)), attacker, CombatConstants.Element.LIGHTNING, bool(res_adj.get("crit", false)), "EnhancedBasic")
				_apply_enhanced_basic_toughness(attacker, adj, bm, 5.0)

		attacker.remove_meta("current_hit_toughness")
		# Если на поле остались только боссы в ожидании смены фазы (например, Джефф 1->2 фаза) — переводим их сразу,
		# чтобы Сатоми могла продолжить оставшиеся удары (2/3, 3/3) уже по 2-й фазе!
		var has_hp_alive := false
		for e_chk in bm.enemies:
			if e_chk != null and e_chk.is_alive():
				has_hp_alive = true
				break
		if not has_hp_alive and bm.has_pending_phase_boss():
			bm._process_pending_phase_transitions()
		# Если все враги уже погибли окончательно — завершаем атаку сразу
		if bm.get_living_enemies().is_empty():
			_finish_enhanced_basic(attacker, bm)
			return true

		attacker.set_meta("satomi_burst_hit_step", step + 1)
		bm.unit_updated.emit(attacker)
		return false

	# Удар 3/3: всем противникам 160% СА + Талант (100% + 40%*заряды электр. урона пробития и 2 + 1.5*заряды стойкости)
	bm.log_message("⚡🔥 %s — «Пылающая гордыня» (Удар 3/3 — финальный удар по всем)!" % attacker.display_name)
	var charges_used: int = int(attacker.get_meta("satomi_talent_charges", 0))
	attacker.set_meta("satomi_talent_charges", 0)
	var talent_break_mult: float = 1.00 + float(charges_used) * 0.40
	var talent_univ_tgh: float = 2.0 + float(charges_used) * 1.5

	var all_enemies := bm.get_living_enemies()
	for enemy in all_enemies:
		if enemy == null or not enemy.is_alive():
			continue
		var has_lw := CombatConstants.element_matches_weakness(CombatConstants.Element.LIGHTNING, enemy.weaknesses)
		var total_hit3_tgh := (10.0 if has_lw else 8.0) + talent_univ_tgh
		attacker.set_meta("current_hit_toughness", total_hit3_tgh)
		var res_aoe := bm.calc_dmg(attacker, enemy, 1.60, 0.0, false, 0.0, 0.0, false, true, "EnhancedBasic")
		bm.deal_damage(enemy, float(res_aoe.get("damage", 0.0)), attacker, CombatConstants.Element.LIGHTNING, bool(res_aoe.get("crit", false)), "EnhancedBasic")
		_apply_enhanced_basic_toughness(attacker, enemy, bm, 10.0)

		if enemy.is_alive():
			ToughnessSystem.apply_weakness_hit(attacker, enemy, bm, talent_univ_tgh / 30.0, true)
			if enemy.is_alive():
				var t_brk_dmg := DamageCalculator.calc_break_damage(attacker, enemy, talent_break_mult, CombatConstants.Element.LIGHTNING)
				bm.deal_damage(enemy, t_brk_dmg, attacker, CombatConstants.Element.LIGHTNING, false, "Break")

	bm.log_message("⚡ [Талант «Пылающая гордыня»] Потрачено %d ед. заряда: доп. урон пробития %d%% и -%.1f стойкости всем врагам!" % [
		charges_used,
		int(round(talent_break_mult * 100.0)),
		talent_univ_tgh,
	])

	# E6: После выполнения третьего удара «Пылающей гордыни» получает 10 ед. заряда
	if attacker.eidolon >= 6:
		var max_c := get_max_talent_charges(attacker)
		var cur_c := int(attacker.get_meta("satomi_talent_charges", 0))
		var new_c := mini(max_c, cur_c + 10)
		attacker.set_meta("satomi_talent_charges", new_c)
		bm.log_message("⚡ [Э6 Сатоми] После 3-го удара «Пылающей гордыни» получено +10 ед. заряда (%d/%d)!" % [new_c, max_c])

	_finish_enhanced_basic(attacker, bm)
	return true

static func _finish_enhanced_basic(attacker: CombatUnit, bm: BattleManager) -> void:
	attacker.set_meta("satomi_burst_hit_step", 0)
	attacker.remove_meta("current_hit_toughness")
	attacker.remove_meta("is_enhanced_basic")

	# Усиленная Базовая атака не восстанавливает ОН, но даёт энергию
	bm.gain_energy_with_err(attacker, 20.0)

	# Расходуем 1 ед. заряда «Тлеющие воспоминания»
	var rem_charges := maxi(0, int(attacker.get_meta("satomi_smoldering_charges", 0)) - 1)
	attacker.set_meta("satomi_smoldering_charges", rem_charges)
	if rem_charges <= 0 and is_in_antimatter_burst(attacker):
		exit_antimatter_burst(attacker, bm)
	else:
		bm.log_message("🔥 Осталось зарядов «Тлеющие воспоминания»: %d/3" % rem_charges)
		bm.unit_updated.emit(attacker)

static func execute_enhanced_basic(attacker: CombatUnit, target: CombatUnit, bm: BattleManager) -> void:
	for _i in range(3):
		if execute_enhanced_basic_step(attacker, target, bm):
			break

static func execute_skill_q(attacker: CombatUnit, bm: BattleManager) -> void:
	var living := bm.get_living_enemies()
	bm.log_message("⚡ %s применяет Навык Q по всем противникам (200%% СА, 15 стойкости)!" % attacker.display_name)
	attacker.set_meta("current_hit_toughness", 15.0)
	for enemy in living:
		if enemy != null and enemy.is_alive():
			var res := bm.calc_dmg(attacker, enemy, 2.00, 0.0, false, 0.0, 0.0, false, true, "Skill")
			bm.deal_damage(enemy, float(res.get("damage", 0.0)), attacker, CombatConstants.Element.LIGHTNING, bool(res.get("crit", false)), "Skill")
			ToughnessSystem.apply_weakness_hit(attacker, enemy, bm, 15.0 / 30.0)
	attacker.remove_meta("current_hit_toughness")
	bm.gain_energy_with_err(attacker, 30.0)

static func _extend_all_buffs(unit: CombatUnit, extra_turns: int = 1) -> int:
	if unit == null or extra_turns <= 0:
		return 0
	var extended: int = 0
	if unit.statuses != null:
		if unit.statuses.patch_turns > 0:
			unit.statuses.patch_turns += extra_turns
			extended += 1
		if unit.statuses.dark_seal_turns > 0:
			unit.statuses.dark_seal_turns += extra_turns
			extended += 1
		if unit.statuses.new_development_turns > 0:
			unit.statuses.new_development_turns += extra_turns
			extended += 1
		if unit.statuses.atk_buff_turns > 0:
			unit.statuses.atk_buff_turns += extra_turns
			extended += 1
		if unit.statuses.self_atk_buff_turns > 0:
			unit.statuses.self_atk_buff_turns += extra_turns
			extended += 1
		if unit.statuses.crit_dmg_buff_turns > 0:
			unit.statuses.crit_dmg_buff_turns += extra_turns
			extended += 1
	var debuff_tokens := [
		"beel_", "tutorial_fail", "debuff", "vuln", "shred", "burn", "bleed",
		"shock", "dot", "poison", "wither", "slow", "freeze", "stun", "starvation",
		"curse", "fail", "silence", "lock", "reduce_def"
	]
	for key in unit.get_meta_list():
		var k_str := String(key)
		if not k_str.ends_with("_turns"):
			continue
		var is_debuff := false
		for tok in debuff_tokens:
			if k_str.contains(tok):
				is_debuff = true
				break
		if is_debuff:
			continue
		var cur_val := int(unit.get_meta(key, 0))
		if cur_val > 0:
			unit.set_meta(key, cur_val + extra_turns)
			extended += 1
	return extended

static func execute_skill_e(attacker: CombatUnit, bm: BattleManager) -> void:
	var living := bm.get_living_enemies()
	bm.log_message("⚡💥 %s применяет Навык E (0 ОН): 350%% СА, 30 стойкости, +40%% получаемого урона пробития/суперпробития на 3 хода!" % attacker.display_name)
	attacker.set_meta("current_hit_toughness", 30.0)
	for enemy in living:
		if enemy != null and enemy.is_alive():
			var res := bm.calc_dmg(attacker, enemy, 3.50, 0.0, false, 0.0, 0.0, false, true, "Skill")
			bm.deal_damage(enemy, float(res.get("damage", 0.0)), attacker, CombatConstants.Element.LIGHTNING, bool(res.get("crit", false)), "Skill")
			ToughnessSystem.apply_weakness_hit(attacker, enemy, bm, 30.0 / 30.0)
			if enemy.is_alive():
				enemy.set_meta("satomi_e_break_vuln_turns", 3)
				enemy.set_meta("satomi_e_break_vuln_skip_tick", true)
				enemy.set_meta("satomi_e_break_vuln_pct", 0.40)
				bm.notify_debuff_applied(enemy, attacker)
				bm.unit_updated.emit(enemy)
	attacker.remove_meta("current_hit_toughness")
	bm.gain_energy_with_err(attacker, 25.0)

	# Продлевает длительность всех баффов Сатоми на 1 ход
	var ext_cnt := _extend_all_buffs(attacker, 1)
	if ext_cnt > 0:
		bm.log_message("✨ Навык E Сатоми продлил длительность всех её баффов (%d) на +1 ход!" % ext_cnt)

	# Отключаем Навык E и продвигаем следующее действие Сатоми на 100%
	attacker.set_meta("satomi_skill_e_disabled", true)
	attacker.set_meta("satomi_advance_100_pending", true)
	bm.log_message("⚡ Навык E Сатоми отключён до следующего использования Сверхспособности; следующее действие продвинуто на 100%%!")
	bm.unit_updated.emit(attacker)

static func execute_ultimate(attacker: CombatUnit, bm: BattleManager) -> void:
	var was_in_burst := is_in_antimatter_burst(attacker)
	attacker.set_meta("satomi_antimatter_burst", true)
	attacker.set_meta("satomi_smoldering_charges", 3)
	attacker.set_meta("satomi_burst_hit_step", 0)

	if not was_in_burst:
		attacker.stats.weakness_efficiency += 0.75
		attacker.set_meta("satomi_burst_wbe_applied", 0.75)

	# След 1: Использование Сверхспособности вновь активирует Навык E (доступен после выхода из Выброса антиматерии)
	attacker.set_meta("satomi_skill_e_disabled", false)

	# E4: Пока Сатоми в состоянии «Выброс антиматерии», скорость всех союзников +12%, урон пробития +20%
	if attacker.eidolon >= 4 and not was_in_burst:
		for ally in bm.get_all_allies_and_memosprites(true):
			if ally != null and ally.is_alive():
				if not bool(ally.get_meta("satomi_e4_aura_active", false)):
					ally.add_speed_modifier(0.12, 0.0)
					ally.set_meta("satomi_e4_aura_active", true)
					ally.set_meta("satomi_e4_break_boost", 0.20)
					bm.unit_updated.emit(ally)
		bm.log_message("⚡ [Э4 Сатоми] Состояние «Выброс антиматерии»: СКР всех союзников +12%%, урон пробития +20%%!")

	# Немедленно получает дополнительный ход
	if bm.current_unit == attacker:
		attacker.set_meta("satomi_extra_turn_pending", true)
	else:
		attacker.force_immediate_turn()
		attacker.set_meta("is_extra_turn", true)
	bm.action_order_changed.emit()

	bm.log_message("🌌⚡ Сверхспособность Сатоми: «Выброс антиматерии» активирован! +3 «Тлеющих воспоминания», Эффективность пробития +75%%, Эффект пробития +70%%, дополнительный ход! (След 1: Навык E будет снова доступен после выхода)")
	bm.unit_updated.emit(attacker)

static func exit_antimatter_burst(attacker: CombatUnit, bm: BattleManager) -> void:
	if attacker == null:
		return
	attacker.set_meta("satomi_antimatter_burst", false)
	attacker.set_meta("satomi_smoldering_charges", 0)
	attacker.set_meta("satomi_burst_hit_step", 0)

	var applied_wbe := float(attacker.get_meta("satomi_burst_wbe_applied", 0.0))
	if applied_wbe > 0.0:
		attacker.stats.weakness_efficiency = maxf(0.0, attacker.stats.weakness_efficiency - applied_wbe)
		attacker.set_meta("satomi_burst_wbe_applied", 0.0)

	# Снимаем E4 ауру со всех союзников и духов памяти
	if bm != null:
		for ally in bm.get_all_allies_and_memosprites(false):
			if ally != null and bool(ally.get_meta("satomi_e4_aura_active", false)):
				ally.remove_speed_modifier(0.12, 0.0)
				ally.remove_meta("satomi_e4_aura_active")
				ally.remove_meta("satomi_e4_break_boost")
				bm.unit_updated.emit(ally)
		bm.action_order_changed.emit()

	if bm != null:
		bm.log_message("🌌 Состояние «Выброс антиматерии» Сатоми завершено!")

	# E1: Выход из состояния Выброс антиматерии восстанавливает 20 ед. энергии
	if attacker.eidolon >= 1 and attacker.is_alive() and bm != null:
		bm.gain_energy_with_err(attacker, 20.0)
		bm.log_message("⚡ [Э1 Сатоми] Выход из «Выброса антиматерии» восстановил Сатоми +20 ед. энергии!")

	if bm != null:
		bm.unit_updated.emit(attacker)

static func on_enemy_weakness_broken(target: CombatUnit, bm: BattleManager) -> void:
	if target == null or bm == null:
		return
	var satomi: CombatUnit = null
	for a in bm.allies:
		if a != null and a.id == ID and a.is_alive():
			satomi = a
			break
	if satomi == null:
		return

	# Талант: +1 ед. заряда (до макс. 10, на E6 до 20)
	var max_c := get_max_talent_charges(satomi)
	var cur_c := int(satomi.get_meta("satomi_talent_charges", 0))
	var add_c := 1
	var elite_or_boss := is_elite_or_boss(target)
	# След 3: Пробитие уязвимости противника элитного ранга и выше доп. +1 заряд и +10 энергии
	if elite_or_boss:
		add_c += 1
	var new_c := mini(max_c, cur_c + add_c)
	satomi.set_meta("satomi_talent_charges", new_c)
	if elite_or_boss:
		bm.gain_energy_with_err(satomi, 10.0)
		bm.log_message("⚡ [Талант + След 3 Сатоми] Пробит элитный враг/босс %s: +%d заряда (%d/%d) и +10 энергии!" % [target.display_name, add_c, new_c, max_c])
	else:
		bm.log_message("⚡ [Талант Сатоми] Пробита уязвимость %s: +1 заряд (%d/%d)!" % [target.display_name, new_c, max_c])

	# След 2: Получаемый врагом урон пробития повышается на 2% + 1% за каждые 100 СА Сатоми сверх 4400 (макс. доп. +8%, итого до +10%) на 2 хода
	var eff_atk: float = bm.get_effective_atk_complete(satomi)
	var extra_vuln: float = 0.0
	if eff_atk > 4400.0:
		extra_vuln = minf(0.08, floorf((eff_atk - 4400.0) / 100.0) * 0.01)
	var total_vuln: float = 0.02 + extra_vuln
	if target.is_alive():
		target.set_meta("satomi_trace2_break_vuln_turns", 2)
		target.set_meta("satomi_trace2_break_vuln_skip_tick", true)
		target.set_meta("satomi_trace2_break_vuln_pct", total_vuln)
		bm.notify_debuff_applied(target, satomi)
		bm.log_message("⚡ [След 2 Сатоми] Получаемый %s урон пробития повышен на +%d%% на 2 хода (СА Сатоми: %d)!" % [
			target.display_name,
			int(round(total_vuln * 100.0)),
			int(round(eff_atk)),
		])
		bm.unit_updated.emit(target)

	bm.unit_updated.emit(satomi)

static func execute_technique(attacker: CombatUnit, bm: BattleManager) -> void:
	if attacker == null or bm == null:
		return
	var living := bm.get_living_enemies()
	bm.log_message("⚡💥 Техника Сатоми: 30 универсального урона стойкости и 200%% электр. урона пробития каждой цели (+180%% соседним целям), +10 энергии!")
	for enemy in living:
		if enemy == null or not enemy.is_alive():
			continue
		ToughnessSystem.apply_weakness_hit(attacker, enemy, bm, 30.0 / 30.0, true)
		if enemy.is_alive():
			var main_brk := DamageCalculator.calc_break_damage(attacker, enemy, 2.00, CombatConstants.Element.LIGHTNING)
			bm.deal_damage(enemy, main_brk, attacker, CombatConstants.Element.LIGHTNING, false, "Break")
		for adj in bm.get_adjacent_enemies(enemy):
			if adj != null and adj.is_alive():
				var adj_brk := DamageCalculator.calc_break_damage(attacker, adj, 1.80, CombatConstants.Element.LIGHTNING)
				bm.deal_damage(adj, adj_brk, attacker, CombatConstants.Element.LIGHTNING, false, "Break")
	bm.gain_energy_with_err(attacker, 10.0)
	bm.unit_updated.emit(attacker)
