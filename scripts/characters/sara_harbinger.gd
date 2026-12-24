class_name SaraHarbingerAbilities
extends RefCounted

const ID: String = "sara_harbinger"
const MAX_ENERGY: float = 240.0

static func create_unit(eidolon: int = 0) -> CombatUnit:
	var unit := CombatUnit.new()
	unit.setup_from_template({
		"id": ID,
		"name": "Сара • Предвестница войны",
		"element": CombatConstants.Element.IMAGINARY,
		"path": CombatConstants.Path.NIHILITY,
		"is_ally": true,
		"eidolon": eidolon,
		"max_energy": MAX_ENERGY,
		"stats": {
			"hp": 2850,
			"atk": 2150,
			"def": 820,
			"spd": 106,
			"crit_rate": 0.05,
			"crit_dmg": 0.50,
			"effect_hit_rate": 0.25,
			"effect_res": 0.0,
			"break_effect": 0.0,
			"weakness_efficiency": 0.0,
			"damage_bonus": 0.0,
		},
	})
	unit.max_energy = MAX_ENERGY
	unit.energy = 0.0
	unit.set_meta("sara_immersion_stacks", 0)
	unit.set_meta("sara_basic_counter", 0)
	unit.set_meta("sara_basic_talent_stacks", 0)
	return unit

static func roll_debuff(base_chance: float, attacker: CombatUnit, target: CombatUnit, bm: BattleManager) -> bool:
	var ehr: float = attacker.stats.effect_hit_rate if (attacker != null and attacker.stats != null) else 0.0
	var eff_res: float = target.stats.effect_res if (target != null and target.stats != null) else 0.0
	var final_chance: float = clampf(base_chance * (1.0 + ehr) * (1.0 - eff_res), 0.0, 1.0)
	return randf() < final_chance

static func add_immersion_stack(sara: CombatUnit, bm: BattleManager, amount: int = 1) -> void:
	if sara == null or not sara.is_alive():
		return
	var current := int(sara.get_meta("sara_immersion_stacks", 0))
	if current >= 30:
		return
	var new_stacks := mini(30, current + amount)
	sara.set_meta("sara_immersion_stacks", new_stacks)
	if bm != null:
		bm.log_message("🌊 Сара • Предвестница войны получает «Погружение» (%d/30, +%.1f%% урона)!" % [new_stacks, float(new_stacks) * 1.5])
	if current < 30 and new_stacks >= 30:
		sara.stats.crit_rate += 0.20
		if bm != null:
			bm.log_message("🌊 [Талант] Сара достигла 30 уровней Погружения! Крит. шанс +20%% до конца боя!")
			if sara.eidolon >= 1:
				bm.log_message("🌊 [Э1] 30 уровней Погружения: Крит. шанс всех других союзников +20%%, Крит. урон отряда +60%%!")
			bm.unit_updated.emit(sara)

static func execute_basic_attack(attacker: CombatUnit, target: CombatUnit, bm: BattleManager) -> void:
	if target == null or not target.is_alive():
		var living := bm.get_living_enemies()
		if living.is_empty():
			return
		target = living[0]

	bm.log_message("⚡ %s применяет Базовую атаку по %s!" % [attacker.display_name, target.display_name])
	var dmg_res := bm.calc_dmg(attacker, target, 0.90, 0.0, false, 0.0, 0.0, false, true, "Basic")
	bm.deal_damage(target, float(dmg_res.get("damage", 0.0)), attacker, CombatConstants.Element.IMAGINARY, bool(dmg_res.get("crit", false)), "Basic")
	ToughnessSystem.apply_weakness_hit(attacker, target, bm, 1.0)

	# Повышает получаемый урон на 2% на 2 хода (до 15 стаков)
	var v_st: int = mini(15, int(target.get_meta("sara_vuln_stacks", 0)) + 1)
	target.set_meta("sara_vuln_stacks", v_st)
	target.set_meta("sara_vuln_turns", 2)
	target.set_meta("sara_vuln_skip_tick", true)
	bm.log_message("🎯 Уязвимость от Базовой атаки Сары на %s увеличена до %d стаков (+%d%% получаемого урона)!" % [target.display_name, v_st, v_st * 2])
	bm.notify_debuff_applied(target, attacker)
	bm.unit_updated.emit(target)

	bm.gain_sp(1)
	bm.gain_energy_with_err(attacker, 20.0)

	# Талант: +5% урона базовой/усиленной атаки (до 10 стаков)
	var t_st: int = mini(10, int(attacker.get_meta("sara_basic_talent_stacks", 0)) + 1)
	attacker.set_meta("sara_basic_talent_stacks", t_st)
	bm.log_message("💡 [Талант] Сара увеличивает урон Базовых атак (+%d%%, стаков: %d/10)!" % [t_st * 5, t_st])

	# След 1: счетчик для активации усиленной базовой атаки (каждая 3-я)
	var b_cnt := int(attacker.get_meta("sara_basic_counter", 0)) + 1
	attacker.set_meta("sara_basic_counter", b_cnt)
	bm.unit_updated.emit(attacker)

	# Детонация и бонус-атака при наличии "Отбросить прошлое"
	if target.is_alive() and target.has_meta("sara_cast_aside_past_turns") and int(target.get_meta("sara_cast_aside_past_turns", 0)) > 0:
		_proc_cast_aside_past(attacker, target, bm)

static func execute_enhanced_basic(attacker: CombatUnit, target: CombatUnit, bm: BattleManager) -> void:
	if target == null or not target.is_alive():
		var living := bm.get_living_enemies()
		if living.is_empty():
			return
		target = living[0]

	bm.log_message("⚡ %s применяет Усиленную базовую атаку по %s и окружающим целям!" % [attacker.display_name, target.display_name])
	var hit_targets: Array[CombatUnit] = []
	hit_targets.append(target)

	var neighbors := bm.get_adjacent_enemies(target)
	for n in neighbors:
		if n != null and n.is_alive() and not (n in hit_targets):
			hit_targets.append(n)

	for hit_enemy in hit_targets:
		if hit_enemy != null and hit_enemy.is_alive():
			var dmg_res := bm.calc_dmg(attacker, hit_enemy, 2.35, 0.0, false, 0.0, 0.0, false, true, "EnhancedBasic")
			bm.deal_damage(hit_enemy, float(dmg_res.get("damage", 0.0)), attacker, CombatConstants.Element.IMAGINARY, bool(dmg_res.get("crit", false)), "EnhancedBasic")
			ToughnessSystem.apply_weakness_hit(attacker, hit_enemy, bm, 1.0)

			# Сопротивление эффектам понижается на 30% на 2 хода
			if not hit_enemy.has_meta("sara_eff_res_debuff_turns") or int(hit_enemy.get_meta("sara_eff_res_debuff_turns", 0)) <= 0:
				hit_enemy.stats.effect_res = maxf(0.0, hit_enemy.stats.effect_res - 0.30)
			hit_enemy.set_meta("sara_eff_res_debuff_turns", 2)
			hit_enemy.set_meta("sara_eff_res_skip_tick", true)
			hit_enemy.set_meta("sara_eff_res_debuff", 0.30)
			bm.log_message("👁 Сопротивление эффектам %s снижено на 30%% на 2 хода!" % hit_enemy.display_name)
			bm.notify_debuff_applied(hit_enemy, attacker)
			bm.unit_updated.emit(hit_enemy)

	# След 1: Когда Сара использует Усиленную базовую атаку, а в отряде есть Сицир, Сицир получает 1 Коллектор
	var sicir := bm.get_sicir_unit()
	if sicir != null and sicir.is_alive():
		var col := int(sicir.get_meta("sicir_collector_stacks", 0)) + 1
		sicir.set_meta("sicir_collector_stacks", col)
		bm.log_message("⚖ [След 1 Сары] Сицир получает 1 уровень «Коллектора» (всего: %d)!" % col)
		bm.unit_updated.emit(sicir)

	# След 2: Использование Усиленной Базовой атаки восстанавливает 1 очко навыков
	bm.gain_sp(1)
	bm.gain_energy_with_err(attacker, 20.0)

	# Талант: +5% урона базовой/усиленной атаки (до 10 стаков)
	var t_st: int = mini(10, int(attacker.get_meta("sara_basic_talent_stacks", 0)) + 1)
	attacker.set_meta("sara_basic_talent_stacks", t_st)
	bm.log_message("💡 [Талант] Сара увеличивает урон Базовых атак (+%d%%, стаков: %d/10)!" % [t_st * 5, t_st])

	# Сброс счетчика базовых атак
	attacker.set_meta("sara_basic_counter", 0)
	bm.unit_updated.emit(attacker)

	# Последовательная проверка и проведение бонус-атак по каждому задетому врагу со статусом "Отбросить прошлое"
	for hit_enemy in hit_targets:
		if hit_enemy != null and hit_enemy.is_alive() and hit_enemy.has_meta("sara_cast_aside_past_turns") and int(hit_enemy.get_meta("sara_cast_aside_past_turns", 0)) > 0:
			_proc_cast_aside_past(attacker, hit_enemy, bm)

static func _proc_cast_aside_past(attacker: CombatUnit, target: CombatUnit, bm: BattleManager) -> void:
	if target == null or not target.is_alive():
		return

	# 1. Активирует все эффекты периодического урона на нём со 100% эффективностью
	bm.log_message("⏳ [Отбросить прошлое] Детонация DoT (100%% эфф.) на %s!" % target.display_name)
	bm.explode_dots(target, attacker, 1.0)

	# 2. Бонус-атака 110% СА (считается Базовой атакой)
	if not target.is_alive():
		return
	var prev_id: int = bm.current_attack_action_id
	bm.current_attack_action_id += 1
	bm.advance_fua_sequence()
	bm.start_attack_action()

	bm.log_message("🎯 [Отбросить прошлое] Сара • Предвестница войны проводит бонус-атаку (110%% СА) по %s!" % target.display_name)
	var fua_res := bm.calc_dmg(attacker, target, 1.10, 0.0, false, 0.0, 0.0, false, true, "Basic")
	bm.deal_damage(target, float(fua_res.get("damage", 0.0)), attacker, CombatConstants.Element.IMAGINARY, bool(fua_res.get("crit", false)), "Basic")
	ToughnessSystem.apply_weakness_hit(attacker, target, bm, 1.0)

	# 3. Повторная детонация DoT с 50% эффективностью
	if target.is_alive():
		bm.log_message("⏳ [Отбросить прошлое] Повторная детонация DoT (50%% эфф.) на %s!" % target.display_name)
		bm.explode_dots(target, attacker, 0.5)

	# Срабатывание статуса считается ослаблением и даёт Сицир стак
	bm.notify_debuff_applied(target, attacker)

	bm.finish_attack_action()
	bm.current_attack_action_id = prev_id

static func execute_skill_q(attacker: CombatUnit, bm: BattleManager) -> void:
	bm.log_message("🌪 %s применяет Навык Q: наносит 110%% СА всем противникам и продвигает их действия на 100%%!" % attacker.display_name)

	var living := bm.get_living_enemies()
	for enemy in living:
		if enemy != null and enemy.is_alive():
			var dmg_res := bm.calc_dmg(attacker, enemy, 1.10, 0.0, false, 0.0, 0.0, false, true, "Skill")
			bm.deal_damage(enemy, float(dmg_res.get("damage", 0.0)), attacker, CombatConstants.Element.IMAGINARY, bool(dmg_res.get("crit", false)), "Skill")
			ToughnessSystem.apply_weakness_hit(attacker, enemy, bm, 2.0)

			# Продвижение действия врага на 100%
			enemy.advance_action(100.0)

			# Базовый шанс 100% наложить ослабление «Душа в пятки» на следующий ход врага
			var is_boss: bool = enemy.is_elite or enemy.id.ends_with("_boss") or enemy.id.contains("boss")
			var ehr: float = attacker.stats.effect_hit_rate
			var eff_res: float = enemy.stats.effect_res if (is_boss or enemy.stats != null) else 0.0
			var chance: float = clampf(1.0 * (1.0 + ehr) * (1.0 - eff_res), 0.0, 1.0)
			if randf() < chance:
				enemy.set_meta("sara_heart_in_mouth", true)
				bm.notify_debuff_applied(enemy, attacker)
				bm.log_message("😱 На %s наложено ослабление «Душа в пятки»!" % enemy.display_name)
			else:
				bm.log_message("🛡 %s сопротивляется эффекту «Душа в пятки»!" % enemy.display_name)
			bm.unit_updated.emit(enemy)

	bm.gain_energy_with_err(attacker, 30.0)
	bm.action_order_changed.emit()
	bm.unit_updated.emit(attacker)

static func execute_skill_e(attacker: CombatUnit, bm: BattleManager, primary_target: CombatUnit = null) -> void:
	bm.set_meta("sara_casting_skill_e", true)
	bm.log_message("🎯 %s запрыгивает на зацепной крюк и совершает 6 выстрелов (Навык E, 85%% эфф. Базовой атаки)!" % attacker.display_name)

	for i in range(6):
		var living := bm.get_living_enemies()
		if living.is_empty():
			break
		var target: CombatUnit = primary_target if (i == 0 and primary_target != null and primary_target.is_alive()) else living.pick_random()
		var dmg_res := bm.calc_dmg(attacker, target, 0.90 * 0.85, 0.0, false, 0.0, 0.0, false, true, "Basic")
		bm.deal_damage(target, float(dmg_res.get("damage", 0.0)), attacker, CombatConstants.Element.IMAGINARY, bool(dmg_res.get("crit", false)), "Basic")
		ToughnessSystem.apply_weakness_hit(attacker, target, bm, 0.5)

		# Накладывает дебафф базовой атаки
		var v_st: int = mini(15, int(target.get_meta("sara_vuln_stacks", 0)) + 1)
		target.set_meta("sara_vuln_stacks", v_st)
		target.set_meta("sara_vuln_turns", 2)
		target.set_meta("sara_vuln_skip_tick", true)
		bm.notify_debuff_applied(target, attacker)
		bm.unit_updated.emit(target)

	bm.remove_meta("sara_casting_skill_e")

	# Талант: +5% урон базовой
	var t_st: int = mini(10, int(attacker.get_meta("sara_basic_talent_stacks", 0)) + 1)
	attacker.set_meta("sara_basic_talent_stacks", t_st)
	bm.log_message("💡 [Талант] Сара увеличивает урон Базовых атак (+%d%%, стаков: %d/10)!" % [t_st * 5, t_st])

	# След 1: Навык E совершает 6 базовых атак, поэтому мгновенно заряжает Усиленную базовую атаку на следующий ход
	attacker.set_meta("sara_basic_counter", 2)
	bm.log_message("⚡ [След 1 Сары] Выстрелы Навыка E зарядили Усиленную базовую атаку на следующий ход!")

	# Сицир восстанавливает 6 уровней Долга напрямую (в обход лимита 2 Долга за действие)
	var sicir := bm.get_sicir_unit()
	if sicir != null and sicir.is_alive():
		var debt := int(sicir.get_meta("sicir_debt_stacks", 0)) + 6
		sicir.set_meta("sicir_debt_stacks", debt)
		bm.log_message("⚖ [Навык E Сары] Сицир напрямую получает +6 «Долга» в обход лимита (всего: %d/30)!" % debt)
		bm.unit_updated.emit(sicir)
		if debt >= 30:
			SicirAbilities._trigger_talent_follow_up(sicir, bm)

	bm.gain_energy_with_err(attacker, 30.0)
	bm.unit_updated.emit(attacker)

static func execute_ultimate(attacker: CombatUnit, bm: BattleManager) -> void:
	bm.log_message("💥 %s применяет Сверхспособность! Наносит 250%% СА всем противникам и накладывает «Отбросить прошлое» на 2 хода!" % attacker.display_name)

	var living := bm.get_living_enemies()
	for enemy in living:
		if enemy != null and enemy.is_alive():
			var dmg_res := bm.calc_dmg(attacker, enemy, 2.50, 0.0, false, 0.0, 0.0, true, true, "Ultimate")
			bm.deal_damage(enemy, float(dmg_res.get("damage", 0.0)), attacker, CombatConstants.Element.IMAGINARY, bool(dmg_res.get("crit", false)), "Ultimate")
			ToughnessSystem.apply_weakness_hit(attacker, enemy, bm, 2.0)

			enemy.set_meta("sara_cast_aside_past_turns", 2)
			enemy.set_meta("sara_cast_aside_past_skip_tick", true)
			bm.notify_debuff_applied(enemy, attacker)
			bm.log_message("⏳ На %s наложен статус «Отбросить прошлое» на 2 хода!" % enemy.display_name)
			bm.unit_updated.emit(enemy)

	bm.gain_energy_with_err(attacker, 5.0)
	bm.unit_updated.emit(attacker)
