# scripts/characters/dotseva_sky_guardian.gd
class_name DotsevaSkyGuardianAbilities
extends RefCounted

const ID: String = "dotseva_sky_guardian"
const MAX_ENERGY: float = 140.0
const BASE_SPD: float = 104.0

static func create_unit(eidolon: int = 0) -> CombatUnit:
	var unit := CombatUnit.new()
	unit.setup_from_template({
		"id": ID,
		"name": "Доцева • Хранитель небес",
		"element": CombatConstants.Element.FIRE,
		"path": CombatConstants.Path.HARMONY,
		"is_ally": true,
		"eidolon": eidolon,
		"max_energy": MAX_ENERGY,
		"stats": {
			"hp": 2200,
			"atk": 1550,
			"def": 900,
			"spd": BASE_SPD,
			"crit_rate": 0.05,
			"crit_dmg": 0.50,
			"effect_hit_rate": 0.0,
			"effect_res": 0.0,
			"break_effect": 0.0,
			"weakness_efficiency": 0.0,
			"damage_bonus": 0.0,
		},
	})
	unit.max_energy = MAX_ENERGY
	unit.energy = 0.0
	unit.set_meta("dotseva_empyrean_blessing_turns", 0)
	unit.set_meta("is_sky_guardian", true)
	return unit

static func is_sky_guardian(unit: CombatUnit) -> bool:
	if unit == null:
		return false
	if FactionSystem.FACTIONS.has("sky_guardians"):
		var members: Array = FactionSystem.FACTIONS["sky_guardians"].members
		if unit.id in members:
			return true
		if unit is Memosprite:
			if unit.owner != null and unit.owner.id in members:
				return true
			if unit.owner_id != "" and unit.owner_id in members:
				return true
		var meta_owner_id: String = String(unit.get_meta("owner_id", ""))
		if meta_owner_id != "" and meta_owner_id in members:
			return true
	return bool(unit.get_meta("is_sky_guardian", false))

static func get_talent_err_bonus(unit: CombatUnit) -> float:
	var eff_spd: float = float(unit.stats.get_effective_spd())
	var extra_spd := maxf(0.0, eff_spd - BASE_SPD)
	var steps := int(floor(extra_spd / 10.0))
	return minf(0.16, float(steps) * 0.02)

static func apply_traces(unit: CombatUnit, bm: BattleManager = null) -> void:
	if bm == null:
		return
	# След 3: За каждого Хранителя небес (помимо самой Доцевой • Хранителя небес) в команде, скорость Доцевой повышается на 5%
	if not unit.has_meta("dotseva_trace3_applied"):
		var other_sg_count := 0
		for a in bm.allies:
			if a != null and a != unit and a.is_alive() and not (a is Memosprite) and is_sky_guardian(a):
				other_sg_count += 1
		if other_sg_count > 0:
			var spd_pct := 0.05 * float(other_sg_count)
			unit.add_speed_modifier(spd_pct, 0.0)
			unit.set_meta("dotseva_trace3_applied", true)
			unit.set_meta("dotseva_trace3_spd_pct", spd_pct)
			if bm != null:
				bm.log_message("🕊 [След 3 Доцевой] Скорость повышена на +%d%% за %d других Хранителей небес!" % [
					int(spd_pct * 100.0), other_sg_count
				])

static func on_turn_started(unit: CombatUnit, bm: BattleManager) -> void:
	apply_traces(unit, bm)
	# Длительность "Благословения Эмпирейцев" уменьшается на 1 в НАЧАЛЕ каждого хода Доцевой
	var turns := int(unit.get_meta("dotseva_empyrean_blessing_turns", 0))
	if turns > 0:
		turns -= 1
		unit.set_meta("dotseva_empyrean_blessing_turns", turns)
		if turns <= 0:
			bm.log_message("✨ Состояние «Благословение Эмпирейцев» Доцевой • Хранителя небес завершилось.")
			bm.unit_updated.emit(unit)
		else:
			bm.log_message("✨ «Благословение Эмпирейцев» активно (осталось ходов: %d)." % turns)

static func on_ally_action_executed(acting_unit: CombatUnit, bm: BattleManager) -> void:
	# След 1: Пока Доцева находится в состоянии "Благословение Эмпирейцев", когда любой союзник или его дух памяти совершает действие,
	# следующее действие Доцевой продвигается на 5%.
	if bm == null or acting_unit == null:
		return
	var dotseva: CombatUnit = bm.get_dotseva_sky_guardian_unit()
	if dotseva == null or not dotseva.is_alive():
		return
	if acting_unit == dotseva:
		return
	if int(dotseva.get_meta("dotseva_empyrean_blessing_turns", 0)) > 0:
		dotseva.advance_action(5.0)
		bm.log_message("🕊 [След 1 Доцевой] Действие союзника %s продвинуло действие Доцевой на 5%%!" % acting_unit.display_name)
		bm.action_order_changed.emit()

static func execute_basic_attack(attacker: CombatUnit, target: CombatUnit, bm: BattleManager) -> void:
	if target == null or not target.is_alive():
		return
	apply_traces(attacker, bm)
	# E2: Наносимый базовой атакой урон повышается на (Скорость * 0.25)%
	var bonus_dmg_pct := 0.0
	if attacker.eidolon >= 2:
		var spd: float = float(attacker.stats.get_effective_spd())
		bonus_dmg_pct = (spd * 0.25) / 100.0
	
	bm.log_message("⚔ %s применяет Базовую атаку по %s!" % [attacker.display_name, target.display_name])
	var dmg_res := bm.calc_dmg(attacker, target, 0.80, 0.0, false, bonus_dmg_pct, 0.0, false, false, "Basic")
	var is_crit := bool(dmg_res.get("crit", false))
	var dealt := float(dmg_res.get("damage", 0.0))
	bm.deal_damage(target, dealt, attacker, CombatConstants.Element.FIRE, is_crit, "Basic")
	bm.gain_sp(1)
	bm.gain_energy_with_err(attacker, 20.0)

static func execute_skill_q(attacker: CombatUnit, target_ally: CombatUnit, bm: BattleManager) -> void:
	apply_traces(attacker, bm)
	if target_ally == null or not target_ally.is_alive():
		bm.log_message("❌ Не выбрана цель для Навыка Q Доцевой!")
		return
	if not is_sky_guardian(target_ally):
		bm.log_message("❌ Доцева • Хранитель небес может использовать Навык Q только на Хранителях небес или их духах памяти!")
		return
	
	bm.spend_sp(1)
	bm.log_message("✨ %s применяет Навык Q на %s (1 ОН)!" % [attacker.display_name, target_ally.display_name])
	
	# Продвигает действие выбранного Хранителя небес или его духа памяти на 50%
	if target_ally is Memosprite:
		MemospriteSystem.advance_action(target_ally, 50.0, bm)
	else:
		target_ally.advance_action(50.0)
		bm.log_message("⏩ Действие %s продвинуто на 50%%!" % target_ally.display_name)
	
	# Увеличивает наносимый им урон на 50% на 1 ход
	if not (target_ally is Memosprite):
		if not target_ally.has_meta("dotseva_q_dmg_buff_applied"):
			target_ally.stats.damage_bonus += 0.50
			target_ally.set_meta("dotseva_q_dmg_buff_applied", true)
	target_ally.set_meta("dotseva_q_dmg_buff_turns", 1)
	target_ally.set_meta("dotseva_q_dmg_buff_skip_tick", true)
	
	# След 2: Если у союзника, продвинутого Навыком Q, есть призванный дух памяти, то его действие также продвигается на 50%
	if not (target_ally is Memosprite):
		for a in bm.get_all_allies_and_memosprites(true):
			if a is Memosprite and a.is_alive() and (a.owner == target_ally or a.owner_id == target_ally.id):
				MemospriteSystem.advance_action(a, 50.0, bm)
				bm.log_message("🕊 [След 2 Доцевой] Дух Памяти %s союзника %s также продвинут на 50%%!" % [a.display_name, target_ally.display_name])
	
	bm.gain_energy_with_err(attacker, 30.0)
	bm.action_order_changed.emit()
	bm.unit_updated.emit(target_ally)
	bm.unit_updated.emit(attacker)

static func execute_skill_e(attacker: CombatUnit, bm: BattleManager) -> void:
	apply_traces(attacker, bm)
	bm.spend_sp(2)
	attacker.set_meta("dotseva_empyrean_blessing_turns", 3)
	bm.log_message("✨ %s применяет Навык E (2 ОН): входит в состояние «Благословение Эмпирейцев» на 3 хода!" % attacker.display_name)
	bm.log_message("🕊 Сила атаки всех Хранителей небес повышена на +30%% СА Доцевой + 100!")
	bm.gain_energy_with_err(attacker, 30.0)
	bm.unit_updated.emit(attacker)
	for a in bm.get_all_allies_and_memosprites(true):
		if is_sky_guardian(a):
			bm.unit_updated.emit(a)

static func execute_ultimate(attacker: CombatUnit, target_ally: CombatUnit, bm: BattleManager) -> void:
	apply_traces(attacker, bm)
	var target := target_ally
	if target == null or not target.is_alive() or not target.is_ally:
		target = pick_best_ally(attacker, bm)
	if target == null:
		return
	
	bm.log_message("🌟 %s применяет Сверхспособность «Вознесись, павшая звезда» на %s!" % [
		attacker.display_name, target.display_name
	])
	
	# Накладывает статус "Вознесись, павшая звезда" на 2 хода
	target.set_meta("dotseva_fallen_star_turns", 2)
	target.set_meta("dotseva_fallen_star_skip_tick", true)
	
	# Скорость союзника со статусом увеличивается на 12%
	target.add_speed_modifier(0.12, 0.0)
	target.set_meta("dotseva_fallen_star_spd_pct", 0.12)
	
	# E4: Сопротивление эффектам повышается на 30%
	if attacker.eidolon >= 4:
		target.stats.effect_res += 0.30
		target.set_meta("dotseva_e4_res_applied", true)
	
	# Если этот союзник – Хранитель небес: повышает его СА на 40% от СА Доцевой + 180 и восстанавливает 1 ОН
	var is_sg := is_sky_guardian(target)
	if is_sg:
		var atk_boost := attacker.stats.atk * 0.40 + 180.0
		target.set_meta("dotseva_fallen_star_flat_atk", atk_boost)
		bm.gain_sp(1)
		bm.log_message("🕊 %s — Хранитель небес: СА повышена на +%d ед., восстановлено 1 ОН!" % [
			target.display_name, int(atk_boost)
		])
	
	# E6: Когда накладывает статус на союзника, его дух памяти тоже получает этот статус
	if attacker.eidolon >= 6:
		for a in bm.allies:
			if a is Memosprite and a.is_alive() and (a.owner == target or a.owner_id == target.id):
				a.set_meta("dotseva_fallen_star_turns", 2)
				a.set_meta("dotseva_fallen_star_skip_tick", true)
				a.set_meta("dotseva_fallen_star_owner", target)
				a.add_speed_modifier(0.12, 0.0)
				a.set_meta("dotseva_fallen_star_spd_pct", 0.12)
				if attacker.eidolon >= 4:
					a.stats.effect_res += 0.30
					a.set_meta("dotseva_e4_res_applied", true)
				if is_sg:
					var atk_boost := attacker.stats.atk * 0.40 + 180.0
					a.set_meta("dotseva_fallen_star_flat_atk", atk_boost)
				bm.log_message("🌟 [Э6 Доцевой] Дух Памяти %s также наделён статусом «Вознесись, павшая звезда»!" % a.display_name)
				bm.unit_updated.emit(a)
	
	# Талант: Восстанавливает союзнику с наименьшим значением энергии 20 единиц энергии
	_restore_energy_to_lowest_ally(attacker, bm)
	
	bm.unit_updated.emit(target)
	bm.unit_updated.emit(attacker)

static func _restore_energy_to_lowest_ally(attacker: CombatUnit, bm: BattleManager) -> void:
	var lowest_ally: CombatUnit = null
	var min_energy: float = 999999.0
	for a in bm.get_all_allies_and_memosprites(true):
		if a != null and a != attacker and a.is_alive() and not (a is Memosprite) and a.max_energy > 0:
			if a.energy < min_energy:
				min_energy = a.energy
				lowest_ally = a
	if lowest_ally != null:
		bm.gain_energy_with_err(lowest_ally, 20.0)
		bm.log_message("💡 [Талант Доцевой] Союзник %s с наименьшей энергией (%.1f/%.1f) получает +20 энергии!" % [
			lowest_ally.display_name, min_energy, lowest_ally.max_energy
		])
		bm.unit_updated.emit(lowest_ally)

static func remove_fallen_star(unit: CombatUnit, bm: BattleManager) -> void:
	if unit == null:
		return
	unit.remove_meta("dotseva_fallen_star_turns")
	if unit.has_meta("dotseva_fallen_star_spd_pct"):
		var spd_pct := float(unit.get_meta("dotseva_fallen_star_spd_pct", 0.12))
		unit.remove_speed_modifier(spd_pct, 0.0)
		unit.remove_meta("dotseva_fallen_star_spd_pct")
	if unit.has_meta("dotseva_e4_res_applied"):
		unit.stats.effect_res = maxf(0.0, unit.stats.effect_res - 0.30)
		unit.remove_meta("dotseva_e4_res_applied")
	if unit.has_meta("dotseva_fallen_star_flat_atk"):
		unit.remove_meta("dotseva_fallen_star_flat_atk")
	bm.log_message("🌟 Статус «Вознесись, павшая звезда» на %s завершился." % unit.display_name)
	bm.unit_updated.emit(unit)
	
	# E6: Если статус снят с владельца, снимаем и со связанного духа памяти
	for a in bm.allies:
		if a is Memosprite and a.has_meta("dotseva_fallen_star_owner"):
			if a.get_meta("dotseva_fallen_star_owner") == unit:
				a.remove_meta("dotseva_fallen_star_owner")
				remove_fallen_star(a, bm)

static func pick_best_ally(attacker: CombatUnit, bm: BattleManager) -> CombatUnit:
	var sg_allies: Array[CombatUnit] = []
	var other_allies: Array[CombatUnit] = []
	for a in bm.allies:
		if a != null and a.is_alive() and not (a is Memosprite):
			if a != attacker and is_sky_guardian(a):
				sg_allies.append(a)
			elif a != attacker:
				other_allies.append(a)
	if not sg_allies.is_empty():
		return sg_allies[0]
	if not other_allies.is_empty():
		return other_allies[0]
	return attacker

static func apply_technique(attacker: CombatUnit, bm: BattleManager) -> void:
	# Техника. Поддержка: В начале боя увеличивает наносимый всеми Хранителями небес урон на 15% на 2 хода.
	bm.log_message("🕊 [Техника Доцевой • Хранителя небес] Наносимый всеми Хранителями небес урон повышен на +15%% на 2 хода!")
	for a in bm.get_all_allies_and_memosprites(true):
		if is_sky_guardian(a):
			a.stats.damage_bonus += 0.15
			a.set_meta("dotseva_tech_dmg_buff_turns", 2)
			a.set_meta("dotseva_tech_dmg_buff_skip_tick", true)
			bm.unit_updated.emit(a)
