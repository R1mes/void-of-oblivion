class_name MikhailAbilities
extends RefCounted

const ID: String = "mikhail"
const MAX_ENERGY: float = 130.0

static func create_unit(eidolon: int = 0) -> CombatUnit:
	var unit := CombatUnit.new()
	unit.setup_from_template({
		"id": ID,
		"name": "Михаил",
		"element": CombatConstants.Element.IMAGINARY,
		"path": CombatConstants.Path.NIHILITY,
		"is_ally": true,
		"eidolon": eidolon,
		"max_energy": MAX_ENERGY,
		"stats": {
			"hp": 2350,
			"atk": 1750,
			"def": 850,
			"spd": 102,
			"crit_rate": 0.05,
			"crit_dmg": 0.50,
			"effect_hit_rate": 0.20,
			"effect_res": 0.0,
			"break_effect": 0.0,
			"weakness_efficiency": 0.0,
			"damage_bonus": 0.0,
		},
	})
	unit.max_energy = MAX_ENERGY
	unit.energy = 0.0
	unit.set_meta("mikhail_zone_time_stream_turns", 0)
	return unit

static func get_harbingers_count(bm: BattleManager) -> int:
	if bm == null:
		return 0
	var count := 0
	if bm.has_meta("active_factions"):
		count = int(bm.get_meta("active_factions", {}).get("harbingers_of_war", 0))
	if count <= 0:
		for a in bm.allies:
			if a != null and a.is_alive() and ("harbingers_of_war" in FactionSystem.get_unit_factions(a.id)):
				count += 1
	return count

static func can_use_skill_e(bm: BattleManager) -> bool:
	return get_harbingers_count(bm) >= 2

static func is_zone_active(unit: CombatUnit) -> bool:
	return int(unit.get_meta("mikhail_zone_time_stream_turns", 0)) > 0

static func on_turn_started(unit: CombatUnit, bm: BattleManager) -> void:
	var zone_turns := int(unit.get_meta("mikhail_zone_time_stream_turns", 0))
	if zone_turns > 0:
		zone_turns -= 1
		unit.set_meta("mikhail_zone_time_stream_turns", zone_turns)
		if zone_turns <= 0:
			bm.log_message("⏳ Зона Михаила «Течение времени неостановимо» рассеялась.")
			for e in bm.enemies:
				if e != null and e.has_meta("mikhail_daze"):
					e.remove_meta("mikhail_daze")
					bm.unit_updated.emit(e)
		bm.unit_updated.emit(unit)

static func proc_trace1_ehr_boost(attacker: CombatUnit, bm: BattleManager) -> void:
	if attacker == null or not attacker.is_ally:
		return
	var mikhail: CombatUnit = bm.get_mikhail_unit() if bm != null else null
	if mikhail == null or not mikhail.is_alive():
		return
	if not attacker.has_meta("mikhail_t1_proc_this_turn"):
		attacker.set_meta("mikhail_t1_proc_this_turn", true)
		attacker.set_meta("mikhail_t1_ehr_applied", true)
		attacker.set_meta("mikhail_t1_ehr_turns", 1)
		attacker.set_meta("mikhail_t1_ehr_skip_tick", true)
		attacker.stats.effect_hit_rate += 0.60
		if bm != null:
			bm.log_message("👁 [След 1 Михаила] Проверка ШПЭ не пройдена! ШПЭ %s повышена на +60%% на 1 ход!" % attacker.display_name)
			bm.unit_updated.emit(attacker)

static func roll_debuff(base_chance: float, attacker: CombatUnit, target: CombatUnit, bm: BattleManager) -> bool:
	var ehr: float = attacker.stats.effect_hit_rate if (attacker != null and attacker.stats != null) else 0.0
	var eff_res: float = 0.0
	if target != null and target.stats != null:
		eff_res = target.stats.effect_res
	var final_chance: float = base_chance * (1.0 + ehr) * (1.0 - eff_res)
	var roll: float = randf()
	var success: bool = roll < final_chance
	if not success and attacker != null and attacker.is_ally:
		proc_trace1_ehr_boost(attacker, bm)
	return success

static func execute_basic_attack(unit: CombatUnit, target: CombatUnit, bm: BattleManager) -> void:
	if target == null:
		var living := bm.get_living_enemies()
		if living.is_empty():
			return
		target = living[0]
	var res := bm.calc_dmg(unit, target, 0.80)
	bm.deal_damage(target, res.damage, unit, CombatConstants.Element.IMAGINARY, res.crit, "Basic")
	ToughnessSystem.apply_weakness_hit(unit, target, bm, 1.0)
	bm.gain_energy_with_err(unit, 20.0)
	bm.add_sp(1)
	
	# E1: Базовая атака Михаила дополнительно наносит случайной цели 20% СА мнимого урона
	if unit.eidolon >= 1:
		var living := bm.get_living_enemies()
		if not living.is_empty():
			var extra_target: CombatUnit = living.pick_random()
			var e1_res := bm.calc_dmg(unit, extra_target, 0.20)
			bm.deal_damage(extra_target, e1_res.damage, unit, CombatConstants.Element.IMAGINARY, e1_res.crit, "E1")
			ToughnessSystem.apply_weakness_hit(unit, extra_target, bm, 0.5)
			bm.log_message("👁 [Эйдолон 1] Дополнительный удар наносит %d урона по %s!" % [int(e1_res.damage), extra_target.display_name])

static func execute_skill_q(unit: CombatUnit, target: CombatUnit, bm: BattleManager) -> void:
	if target == null:
		var living := bm.get_living_enemies()
		if living.is_empty():
			return
		target = living[0]
	bm.gain_energy_with_err(unit, 30.0)
	var adjacent := bm.get_adjacent_enemies(target)
	
	# Главная цель: 120% СА
	var res := bm.calc_dmg(unit, target, 1.20)
	bm.deal_damage(target, res.damage, unit, CombatConstants.Element.IMAGINARY, res.crit, "Skill")
	ToughnessSystem.apply_weakness_hit(unit, target, bm, 2.0)
	
	if roll_debuff(0.85, unit, target, bm):
		target.set_meta("mikhail_vision_of_end_turns", 2)
		target.set_meta("mikhail_vision_of_end_skip_tick", true)
		if unit.eidolon >= 4:
			target.set_meta("mikhail_e4_res_shred", true)
		bm.notify_debuff_applied(target, unit)
		bm.log_message("👁 На %s наложен статус «Видение конца» на 2 хода!" % target.display_name)
		bm.unit_updated.emit(target)
		
	# Соседи: 60% СА
	for adj in adjacent:
		if adj.is_alive():
			var adj_res := bm.calc_dmg(unit, adj, 0.60)
			bm.deal_damage(adj, adj_res.damage, unit, CombatConstants.Element.IMAGINARY, adj_res.crit, "Skill")
			ToughnessSystem.apply_weakness_hit(unit, adj, bm, 1.0)
			if roll_debuff(0.85, unit, adj, bm):
				adj.set_meta("mikhail_vision_of_end_turns", 2)
				adj.set_meta("mikhail_vision_of_end_skip_tick", true)
				if unit.eidolon >= 4:
					adj.set_meta("mikhail_e4_res_shred", true)
				bm.notify_debuff_applied(adj, unit)
				bm.log_message("👁 На соседа %s наложен статус «Видение конца» на 2 хода!" % adj.display_name)
				bm.unit_updated.emit(adj)

static func execute_skill_e(unit: CombatUnit, target: CombatUnit, bm: BattleManager) -> void:
	if target == null:
		var living := bm.get_living_enemies()
		if living.is_empty():
			return
		target = living[0]
	bm.gain_energy_with_err(unit, 30.0)
	var res := bm.calc_dmg(unit, target, 1.60)
	bm.deal_damage(target, res.damage, unit, CombatConstants.Element.IMAGINARY, res.crit, "Skill")
	ToughnessSystem.apply_weakness_hit(unit, target, bm, 2.0)
	
	if roll_debuff(0.85, unit, target, bm):
		# Одновременно может быть только 1 противник с таким статусом
		for e in bm.enemies:
			if e != target and e.has_meta("mikhail_life_drain"):
				e.remove_meta("mikhail_life_drain")
				e.remove_meta("mikhail_life_drain_hits")
				e.remove_meta("mikhail_life_drain_last_action_id")
				bm.unit_updated.emit(e)
				
		target.set_meta("mikhail_life_drain", true)
		target.set_meta("mikhail_life_drain_hits", 0)
		target.set_meta("mikhail_life_drain_last_action_id", -1)
		bm.notify_debuff_applied(target, unit)
		bm.log_message("🩸 На %s наложено ослабление «Вытягивание жизни»!" % target.display_name)
		bm.unit_updated.emit(target)

static func execute_ultimate(unit: CombatUnit, bm: BattleManager) -> void:
	unit.set_meta("mikhail_zone_time_stream_turns", 3)
	bm.log_message("⏳ Михаил активирует зону «Течение времени неостановимо» на 3 хода!")
	bm.unit_updated.emit(unit)

static func on_enemy_action(enemy: CombatUnit, bm: BattleManager) -> void:
	var mikhail: CombatUnit = bm.get_mikhail_unit()
	if mikhail == null or not mikhail.is_alive():
		return
	if not bool(enemy.get_meta("mikhail_daze", false)):
		enemy.set_meta("mikhail_daze", true)
		bm.log_message("⏳ [Течение времени неостановимо] На %s наложен статус «Ошеломление»!" % enemy.display_name)
		bm.notify_debuff_applied(enemy, mikhail)
		bm.unit_updated.emit(enemy)
		
	var living := bm.get_living_enemies()
	if living.is_empty():
		return
	var all_dazed := true
	for e in living:
		if not bool(e.get_meta("mikhail_daze", false)):
			all_dazed = false
			break
	if all_dazed:
		trigger_daze_fua(mikhail, bm)

static func trigger_daze_fua(mikhail: CombatUnit, bm: BattleManager) -> void:
	bm.log_message("⚡ [Течение времени неостановимо] Все противники ошеломлены! Михаил проводит сокрушительную бонус-атаку!")
	var living := bm.get_living_enemies()
	for e in living:
		e.remove_meta("mikhail_daze")
		bm.unit_updated.emit(e)
		
	bm.start_attack_action()
	for e in living:
		if e.is_alive():
			var res := bm.calc_dmg(mikhail, e, 1.30, 0.0, false, 0.0, 0.0, false, true, "FollowUp")
			bm.deal_damage(e, res.damage, mikhail, CombatConstants.Element.IMAGINARY, res.crit, "FollowUp")
			ToughnessSystem.apply_weakness_hit(mikhail, e, bm, 1.0)
			if roll_debuff(0.85, mikhail, e, bm):
				e.set_meta("mikhail_def_down_turns", 1)
				e.set_meta("mikhail_def_down_skip_tick", true)
				bm.notify_debuff_applied(e, mikhail)
				bm.log_message("🛡️ Защита %s снижена на 20%% на 1 ход!" % e.display_name)
				bm.unit_updated.emit(e)
	bm.finish_attack_action()

static func on_debuff_applied(target: CombatUnit, source_hero: CombatUnit, bm: BattleManager) -> void:
	var mikhail: CombatUnit = bm.get_mikhail_unit()
	if mikhail == null or not mikhail.is_alive():
		return
	var hero: CombatUnit = source_hero if source_hero != null else bm._last_attacker
	if hero == null or not hero.is_ally:
		return
	if hero is Memosprite and (hero as Memosprite).owner != null:
		hero = (hero as Memosprite).owner
		
	if bool(hero.get_meta("mikhail_leadership_locked", false)):
		return
		
	var stacks: int = int(hero.get_meta("mikhail_leadership_stacks", 0)) + 1
	stacks = mini(15, stacks)
	hero.set_meta("mikhail_leadership_stacks", stacks)
	hero.set_meta("mikhail_leadership_turns", 1)
	hero.set_meta("mikhail_leadership_skip_tick", true)
	
	if stacks >= 15:
		hero.set_meta("mikhail_leadership_locked", true)
		hero.stats.effect_hit_rate += 0.30
		hero.stats.crit_rate += 0.15
		if mikhail.eidolon >= 6:
			hero.set_meta("mikhail_e6_def_ignore", true)
			hero.set_meta("mikhail_e6_active", true)
		bm.log_message("👑 [Талант Михаила] %s достиг 15 уровней Лидерства! Статус заблокирован: +30%% СА, +30%% ШПЭ и +15%% Крит. шанса навсегда!" % hero.display_name)
	else:
		bm.log_message("👑 [Талант Михаила] %s получает уровень Лидерства (%d/15, +%d%% СА на 1 ход)!" % [hero.display_name, stacks, stacks * 2])
	bm.unit_updated.emit(hero)

static func proc_life_drain_completion(target: CombatUnit, bm: BattleManager) -> void:
	if target != null:
		target.remove_meta("mikhail_life_drain")
		target.remove_meta("mikhail_life_drain_hits")
		target.remove_meta("mikhail_life_drain_last_action_id")
		bm.unit_updated.emit(target)
	var mikhail: CombatUnit = bm.get_mikhail_unit()
	var atk_val: float = mikhail.stats.atk if mikhail != null else 1750.0
	var heal_val := atk_val * 0.10
	var allies_all: Array = bm.get_all_allies_and_memosprites(true)
	for a in allies_all:
		bm.heal_unit(a, heal_val)
	# Базовое восстановление 2 ОН + След 2: 1 дополнительное ОН
	var sp_restored := 3
	bm.add_sp(sp_restored)
	bm.log_message("🩸 [Вытягивание жизни] Проведено 6 атак! Михаил исцеляет всех союзников на %d ХП и восстанавливает %d ОН!" % [int(heal_val), sp_restored])

static func apply_technique(bm: BattleManager) -> void:
	for a in bm.allies:
		if a != null and a.is_alive():
			a.set_meta("mikhail_tech_ehr_turns", 1)
			a.set_meta("mikhail_tech_ehr_skip_tick", true)
			a.stats.effect_hit_rate += 0.30
			bm.unit_updated.emit(a)
	bm.log_message("👁 [Техника Михаила: Поддержка] ШПЭ всех союзников увеличена на +30%% на 1 ход!")
