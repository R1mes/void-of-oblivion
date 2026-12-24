class_name JeffLightDevourerAbilities
extends RefCounted

const ID: String = "jeff_light_devourer"
const MAX_ENERGY: float = 120.0
const MAX_TALENT_CHARGE: float = 350.0

static func create_unit(eidolon: int = 0) -> CombatUnit:
	var unit := CombatUnit.new()
	unit.setup_from_template({
		"id": ID,
		"name": "Джефф • Пожиратель света",
		"element": CombatConstants.Element.PHYSICAL,
		"path": CombatConstants.Path.PRESERVATION,
		"is_ally": true,
		"eidolon": eidolon,
		"max_energy": MAX_ENERGY,
		"stats": {
			"hp": 2400,
			"atk": 1950,
			"def": 850,
			"spd": 105,
			"crit_rate": 0.05,
			"crit_dmg": 0.50,
			"effect_hit_rate": 0.0,
			"effect_res": 0.0,
			"break_effect": 0.30,
			"weakness_efficiency": 0.0,
			"damage_bonus": 0.0,
		},
	})
	unit.max_energy = MAX_ENERGY
	unit.energy = 0.0
	unit.set_meta("jeff_ld_talent_charge", 0.0)
	unit.set_meta("jeff_ld_talent_awakened", false)
	unit.set_meta("jeff_ld_talent_perm_shield_boost", 0.0)
	return unit

static func get_listener_unit(bm: BattleManager) -> CombatUnit:
	if bm == null:
		return null
	for a in bm.get_all_allies_and_memosprites(true):
		if a != null and a.is_alive() and bool(a.get_meta("jeff_ld_listener", false)):
			return a
	return null

static func has_active_listener(bm: BattleManager) -> bool:
	return get_listener_unit(bm) != null

static func is_listener_attacker(attacker: CombatUnit) -> bool:
	if attacker == null:
		return false
	if bool(attacker.get_meta("jeff_ld_listener", false)):
		return true
	if attacker is Memosprite and (attacker as Memosprite).owner != null:
		return bool((attacker as Memosprite).owner.get_meta("jeff_ld_listener", false))
	return false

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
	]

static func get_shield_strength_multiplier(jeff: CombatUnit, target: CombatUnit) -> float:
	if jeff == null:
		return 1.0
	var charge: float = float(jeff.get_meta("jeff_ld_talent_charge", 0.0))
	var charge_bonus: float = floorf(charge / 10.0) * 0.01
	var perm_bonus: float = float(jeff.get_meta("jeff_ld_talent_perm_shield_boost", 0.0))
	var e1_bonus: float = 0.0
	if jeff.eidolon >= 1 and target != null and bool(target.get_meta("jeff_ld_listener", false)):
		e1_bonus = 0.15
	var relic_bonus: float = float(jeff.get_meta("relic_shield_strength_pct", 0.0))
	return 1.0 + charge_bonus + perm_bonus + e1_bonus + relic_bonus

static func apply_stackable_shield(jeff: CombatUnit, target: CombatUnit, base_amount: float, turns: int, source_name: String, bm: BattleManager, apply_strength_mult: bool = true) -> float:
	if jeff == null or target == null or not target.is_alive():
		return 0.0
	var mult: float = get_shield_strength_multiplier(jeff, target) if apply_strength_mult else 1.0
	var new_shield: float = base_amount * mult
	if bm != null and bm.is_anomaly_simulation_mode():
		new_shield *= LevelManager.get_anomaly_cycle_heal_shield_mult(bm.get_current_cycles())
	if target.has_meta("anomaly_heal_shield_mult"):
		new_shield *= float(target.get_meta("anomaly_heal_shield_mult", 1.0))

	var cur_val: float = float(target.get_meta("shield_value", 0.0))
	var is_jeff_shield: bool = bool(target.get_meta("jeff_ld_shield_active", false)) and cur_val > 0.0
	var cap: float = new_shield * 2.0
	var final_val: float = new_shield

	if is_jeff_shield:
		final_val = maxf(cur_val, minf(cur_val + new_shield, cap))
	else:
		final_val = maxf(cur_val, new_shield)

	target.set_meta("shield_value", final_val)
	target.set_meta("shield_turns", maxi(int(target.get_meta("shield_turns", 0)), turns))
	target.set_meta("shield_source", source_name)
	target.set_meta("jeff_ld_shield_active", true)
	if bm != null and bm.current_unit == target:
		target.set_meta("shield_skip_tick", true)

	if bm != null:
		bm.combat_text_spawned.emit(target, "Щит: %d" % int(final_val), Color(0.85, 0.78, 0.55), "", false)
		bm.unit_updated.emit(target)
	return final_val

static func apply_battle_start(jeff: CombatUnit, bm: BattleManager) -> void:
	if jeff == null or not jeff.is_alive() or bm == null:
		return
	# След 2: В начале боя действие Джеффа • Пожирателя света продвигается вперёд на 40%
	jeff.advance_action(40.0)
	bm.action_order_changed.emit()
	bm.log_message("🛡 [След 2 Джеффа • Пожирателя света] Действие в начале боя продвинуто вперёд на 40%%!")
	bm.unit_updated.emit(jeff)

static func apply_technique(jeff: CombatUnit, bm: BattleManager) -> void:
	if jeff == null or not jeff.is_alive() or bm == null:
		return
	# Техника (Поддержка): Щит из Сверхспособности (20% СА + 100) с 50% эффективностью на 2 хода
	var eff_atk: float = bm.get_effective_atk_complete(jeff)
	var base_shield: float = (eff_atk * 0.20 + 100.0) * 0.50
	for ally in bm.get_all_allies_and_memosprites(true):
		if ally != null and ally.is_alive():
			apply_stackable_shield(jeff, ally, base_shield, 2, "Техника Джеффа • Пожирателя света", bm)
	bm.log_message("🛡 Техника поддержки Джеффа • Пожирателя света: все союзники получили щит (50%% от Сверхспособности) на 2 хода!")

static func execute_basic_attack(attacker: CombatUnit, target: CombatUnit, bm: BattleManager) -> void:
	if target == null or not target.is_alive():
		var living := bm.get_living_enemies()
		if living.is_empty():
			return
		target = living[0]

	attacker.set_meta("current_hit_toughness", 10.0)
	bm.log_message("⚔ %s применяет Базовую атаку по %s (90%% СА)!" % [attacker.display_name, target.display_name])
	var res := bm.calc_dmg(attacker, target, 0.90, 0.0, false, 0.0, 0.0, false, true, "Basic")
	bm.deal_damage(target, float(res.get("damage", 0.0)), attacker, CombatConstants.Element.PHYSICAL, bool(res.get("crit", false)), "Basic")
	ToughnessSystem.apply_weakness_hit(attacker, target, bm, 10.0 / 30.0)
	attacker.remove_meta("current_hit_toughness")

	bm.gain_skill_point()
	bm.gain_energy_with_err(attacker, 20.0)

static func execute_enhanced_basic(attacker: CombatUnit, target: CombatUnit, bm: BattleManager) -> void:
	if target == null or not target.is_alive():
		var living := bm.get_living_enemies()
		if living.is_empty():
			return
		target = living[0]

	attacker.set_meta("is_enhanced_basic", true)
	attacker.set_meta("jeff_ld_enh_basic_break_boost", 0.15)
	bm.log_message("💥 %s применяет Усиленную базовую атаку по %s и соседним целям (160%% / 50%% СА, +15%% к пробитию/суперпробитию)!" % [attacker.display_name, target.display_name])

	var neighbors := bm.get_adjacent_enemies(target)

	# Центральная цель: 160% СА, 15 стойкости
	attacker.set_meta("current_hit_toughness", 15.0)
	var res_main := bm.calc_dmg(attacker, target, 1.60, 0.0, false, 0.0, 0.0, false, true, "EnhancedBasic")
	bm.deal_damage(target, float(res_main.get("damage", 0.0)), attacker, CombatConstants.Element.PHYSICAL, bool(res_main.get("crit", false)), "EnhancedBasic")
	ToughnessSystem.apply_weakness_hit(attacker, target, bm, 15.0 / 30.0)

	# Окружающие цели: 50% СА, 5 стойкости
	for adj in neighbors:
		if adj != null and adj.is_alive():
			attacker.set_meta("current_hit_toughness", 5.0)
			var res_adj := bm.calc_dmg(attacker, adj, 0.50, 0.0, false, 0.0, 0.0, false, true, "EnhancedBasic")
			bm.deal_damage(adj, float(res_adj.get("damage", 0.0)), attacker, CombatConstants.Element.PHYSICAL, bool(res_adj.get("crit", false)), "EnhancedBasic")
			ToughnessSystem.apply_weakness_hit(attacker, adj, bm, 5.0 / 30.0)

	attacker.remove_meta("current_hit_toughness")
	attacker.remove_meta("jeff_ld_enh_basic_break_boost")
	attacker.remove_meta("is_enhanced_basic")

	bm.gain_skill_point()
	bm.gain_energy_with_err(attacker, 20.0)

static func execute_skill_q(attacker: CombatUnit, target: CombatUnit, bm: BattleManager) -> void:
	if target == null or not target.is_alive():
		target = attacker
		for a in bm.allies:
			if a != null and a.is_alive() and a != attacker:
				target = a
				break

	# Переносим статус «Слушатель» на выбранного союзника
	for a in bm.get_all_allies_and_memosprites(false):
		if a != null and bool(a.get_meta("jeff_ld_listener", false)):
			a.remove_meta("jeff_ld_listener")
			bm.unit_updated.emit(a)

	target.set_meta("jeff_ld_listener", true)
	attacker.set_meta("jeff_ld_listener_unit", target)

	var eff_atk: float = bm.get_effective_atk_complete(attacker)
	var base_shield: float = eff_atk * 0.20 + 250.0
	var target_new_shield: float = base_shield * get_shield_strength_multiplier(attacker, target)
	var final_shield := apply_stackable_shield(attacker, target, base_shield, 3, "Навык Q Джеффа • Пожирателя света", bm)
	# Если у Слушателя есть Дух Памяти, синхронизируем щит на Духа Памяти
	var synced_memos: Array[CombatUnit] = []
	if not (target is Memosprite):
		for m in bm.memosprites:
			if m != null and m.is_alive() and m.owner == target:
				apply_stackable_shield(attacker, m, base_shield, 3, "Навык Q Джеффа • Пожирателя света", bm)
				synced_memos.append(m)

	# E6: Использование Навыка Q также накладывает на всех остальных союзников щит в размере 40% от оригинального щита цели
	if attacker.eidolon >= 6:
		var other_shield_amt: float = target_new_shield * 0.40
		for ally in bm.get_all_allies_and_memosprites(true):
			if ally != null and ally.is_alive() and ally != target and not (ally in synced_memos):
				apply_stackable_shield(attacker, ally, other_shield_amt, 3, "Навык Q Джеффа • Пожирателя света [Э6]", bm, false)
		bm.log_message("🛡 [Э6 Джеффа • Пожирателя света] Остальные союзники получили щит (40%% от щита цели: %d ед.)!" % int(other_shield_amt))

	bm.gain_energy_with_err(attacker, 30.0)
	bm.log_message("🎧🛡 %s выбирает %s «Слушателем» и накладывает щит (%d ед., 3 х.)! Усиленная базовая атака активирована." % [
		attacker.display_name,
		target.display_name,
		int(final_shield),
	])
	bm.unit_updated.emit(attacker)
	bm.unit_updated.emit(target)

static func execute_skill_e(attacker: CombatUnit, bm: BattleManager) -> void:
	var cleansed_total: int = 0
	for ally in bm.get_all_allies_and_memosprites(true):
		if ally != null and ally.is_alive():
			if ally.statuses.cleanse_one():
				cleansed_total += 1
			if ally == attacker:
				attacker.set_meta("jeff_ld_self_advance_40_pending", true)
			else:
				ally.advance_action(40.0)
			bm.unit_updated.emit(ally)

	bm.action_order_changed.emit()
	bm.gain_energy_with_err(attacker, 30.0)
	bm.log_message("✨ %s применяет Навык E (2 ОН): снято по 1 ослаблению с союзников (%d очищено) и продвинуты действия всех союзников на 40%%!" % [
		attacker.display_name,
		cleansed_total,
	])

static func execute_ultimate(attacker: CombatUnit, bm: BattleManager) -> void:
	# E4: Использование Сверхспособности повышает ЭП Джеффа на 40% на 2 хода
	if attacker.eidolon >= 4:
		attacker.set_meta("jeff_ld_e4_be_turns", 2)
		attacker.set_meta("jeff_ld_e4_be_skip_tick", true)
		attacker.set_meta("jeff_ld_e4_be_buff", 0.40)
		bm.log_message("⚡ [Э4 Джеффа • Пожирателя света] Эффект пробития повышен на +40%% на 2 хода!")

	var living := bm.get_living_enemies()
	attacker.set_meta("current_hit_toughness", 20.0)
	bm.log_message("🛡💥 Сверхспособность %s: 200%% СА физ. урона всем врагам и щит всем союзникам (20%% СА + 100 на 3 х.)!" % attacker.display_name)
	for enemy in living:
		if enemy != null and enemy.is_alive():
			var res := bm.calc_dmg(attacker, enemy, 2.00, 0.0, false, 0.0, 0.0, true, true, "Ultimate")
			bm.deal_damage(enemy, float(res.get("damage", 0.0)), attacker, CombatConstants.Element.PHYSICAL, bool(res.get("crit", false)), "Ultimate")
			if enemy.is_alive():
				ToughnessSystem.apply_weakness_hit(attacker, enemy, bm, 20.0 / 30.0)
	attacker.remove_meta("current_hit_toughness")

	var eff_atk: float = bm.get_effective_atk_complete(attacker)
	var base_shield: float = eff_atk * 0.20 + 100.0
	for ally in bm.get_all_allies_and_memosprites(true):
		if ally != null and ally.is_alive():
			apply_stackable_shield(attacker, ally, base_shield, 3, "Сверхспособность Джеффа • Пожирателя света", bm)
	bm.unit_updated.emit(attacker)

static func on_enemy_toughness_damaged(attacker: CombatUnit, tgh_dealt: float, bm: BattleManager) -> void:
	if bm == null or tgh_dealt <= 0.0:
		return
	var jeff: CombatUnit = null
	for a in bm.allies:
		if a != null and a.id == ID and a.is_alive():
			jeff = a
			break
	if jeff == null:
		return
	if bool(jeff.get_meta("in_jeff_ld_talent_fua", false)):
		return

	var ratio: float = 0.75 if is_listener_attacker(attacker) else 0.25
	var gain: float = tgh_dealt * ratio
	var cur_charge: float = float(jeff.get_meta("jeff_ld_talent_charge", 0.0)) + gain
	if cur_charge >= MAX_TALENT_CHARGE:
		jeff.set_meta("jeff_ld_talent_charge", 0.0)
		if not bool(jeff.get_meta("jeff_ld_talent_awakened", false)):
			jeff.set_meta("jeff_ld_talent_awakened", true)
			jeff.set_meta("jeff_ld_talent_perm_shield_boost", 0.35)
			bm.set_meta("jeff_ld_team_break_boost", 0.18)
			for ally in bm.get_all_allies_and_memosprites(true):
				if ally != null and ally.is_alive():
					ally.set_meta("jeff_ld_talent_team_break_boost", 0.18)
					bm.unit_updated.emit(ally)
			bm.log_message("🎧🌟 [Талант Джеффа • Пожирателя света] Заряд впервые достиг 350! До конца боя: урон Пробития и Суперпробития отряда +18%%, прочность щитов Джеффа +35%%!")
		else:
			_execute_talent_fua(jeff, bm)
	else:
		jeff.set_meta("jeff_ld_talent_charge", cur_charge)
	bm.unit_updated.emit(jeff)

static func _execute_talent_fua(jeff: CombatUnit, bm: BattleManager) -> void:
	if jeff == null or not jeff.is_alive() or bm == null:
		return
	var living := bm.get_living_enemies()
	if living.is_empty():
		return
	jeff.set_meta("in_jeff_ld_talent_fua", true)
	jeff.set_meta("current_hit_toughness", 10.0)
	bm.log_message("🎧💥 [Бонус-атака Таланта Джеффа • Пожирателя света] 350 заряда: 100%% СА физ. урона и 10 стойкости всем врагам!")
	for enemy in living:
		if enemy != null and enemy.is_alive():
			var res := bm.calc_dmg(jeff, enemy, 1.00, 0.0, false, 0.0, 0.0, false, true, "Follow-up Attack")
			bm.deal_damage(enemy, float(res.get("damage", 0.0)), jeff, CombatConstants.Element.PHYSICAL, bool(res.get("crit", false)), "Follow-up Attack")
			ToughnessSystem.apply_weakness_hit(jeff, enemy, bm, 10.0 / 30.0)
	jeff.remove_meta("current_hit_toughness")
	jeff.remove_meta("in_jeff_ld_talent_fua")
	bm.unit_updated.emit(jeff)

static func on_enemy_weakness_broken(attacker: CombatUnit, target: CombatUnit, bm: BattleManager) -> void:
	if bm == null or target == null or attacker == null:
		return
	if not is_listener_attacker(attacker):
		return
	var jeff: CombatUnit = null
	for a in bm.allies:
		if a != null and a.id == ID and a.is_alive():
			jeff = a
			break
	if jeff == null:
		return

	# След 2: Слушатель пробивает уязвимость -> Джефф +15 ЭН, Слушатель +15% к урону Суперпробития на 1 ход
	bm.gain_energy_with_err(jeff, 15.0)
	attacker.set_meta("jeff_ld_trace2_sb_turns", 1)
	attacker.set_meta("jeff_ld_trace2_sb_skip_tick", true)
	attacker.set_meta("jeff_ld_trace2_sb_boost", 0.15)
	bm.log_message("🎧 [След 2 Джеффа • Пожирателя света] Слушатель %s пробил уязвимость: Джефф +15 ЭН, урон Суперпробития %s +15%% на 1 ход!" % [
		attacker.display_name,
		attacker.display_name,
	])
	bm.unit_updated.emit(attacker)

	# След 3: Слушатель пробивает Элиту/Босса -> щит 8% СА + 100 всем союзникам
	if is_elite_or_boss(target):
		var eff_atk: float = bm.get_effective_atk_complete(jeff)
		var base_shield: float = eff_atk * 0.08 + 100.0
		for ally in bm.get_all_allies_and_memosprites(true):
			if ally != null and ally.is_alive():
				apply_stackable_shield(jeff, ally, base_shield, 3, "След 3 Джеффа • Пожирателя света", bm)
		bm.log_message("🛡 [След 3 Джеффа • Пожирателя света] Слушатель пробил элитного врага/босса %s: все союзники получили щит (8%% СА + 100)!" % target.display_name)

	# E6: Когда Слушатель пробивает уязвимость, Джефф также наносит цели свой урон пробития
	if jeff.eidolon >= 6 and target.is_alive():
		var e6_brk: float = DamageCalculator.calc_break_damage(jeff, target, 1.0, CombatConstants.Element.PHYSICAL)
		bm.deal_damage(target, e6_brk, jeff, CombatConstants.Element.PHYSICAL, false, "Break")
		bm.log_message("💥 [Э6 Джеффа • Пожирателя света] Доп. физический урон пробития по %s: %d!" % [target.display_name, int(e6_brk)])

	bm.unit_updated.emit(jeff)
