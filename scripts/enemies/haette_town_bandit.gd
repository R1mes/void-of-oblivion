class_name HaetteTownBandit
extends RefCounted

const ID: String = "haette_town_bandit"
const ATTACK_COUNT: int = 3
const SKILLS: Array[String] = ["_execute_dirty_trick", "_execute_racket", "_execute_alley_salvo"]

static func create_unit(slot_idx: int = 0) -> CombatUnit:
	var unit := CombatUnit.new()
	unit.setup_from_template({
		"id": ID,
		"name": "Разбойник Хаэтте-таун",
		"element": CombatConstants.Element.FIRE,
		"path": CombatConstants.Path.HUNT,
		"is_ally": false,
		"is_elite": true,
		"stats": {
			"hp": 165000.0,
			"atk": 1950.0,
			"def": 860.0,
			"spd": 106.0,
			"crit_rate": 0.10,
			"crit_dmg": 0.60,
			"effect_hit_rate": 0.30,
			"effect_res": 0.25,
		},
		"toughness": 160.0,
		"weaknesses": [
			CombatConstants.Element.LIGHTNING,
			CombatConstants.Element.IMAGINARY,
			CombatConstants.Element.QUANTUM,
		],
	})
	unit.slot_index = slot_idx
	unit.set_meta("base_hp_original", 165000.0)
	unit.set_meta("base_atk_original", 1950.0)
	unit.set_meta("base_def_original", 860.0)
	unit.set_meta("base_spd_original", 106.0)
	unit.set_meta("turn_count", 0)
	unit.set_meta("bandit_bravado", true)
	unit.set_meta("bandit_bravado_spd_applied", true)
	unit.add_speed_modifier(0.20, 0.0)
	unit.set_meta("bandit_panic_turns", 0)
	return unit

static func pick_target(allies: Array) -> CombatUnit:
	for a in allies:
		if a is CombatUnit and a.is_alive() and (a.id == "danill" or a.id == "danila"):
			if a.has_meta("danill_taunt_turns") and int(a.get_meta("danill_taunt_turns", 0)) > 0:
				return a
	var living: Array[CombatUnit] = []
	for a in allies:
		if a is CombatUnit and a.is_alive() and not bool(a.get_meta("untargetable", false)):
			living.append(a)
	if living.is_empty():
		for a in allies:
			if a is CombatUnit and a.is_alive():
				living.append(a)
	return living[randi() % living.size()] if not living.is_empty() else null

static func on_debuff_applied(enemy: CombatUnit, bm: BattleManager) -> void:
	if enemy == null or not enemy.is_alive():
		return
	if bool(enemy.get_meta("bandit_bravado", false)) and bm.get_unit_debuff_count(enemy) >= 3:
		enemy.set_meta("bandit_bravado", false)
		if bool(enemy.get_meta("bandit_bravado_spd_applied", false)):
			enemy.remove_meta("bandit_bravado_spd_applied")
			enemy.remove_speed_modifier(0.20, 0.0)
		enemy.set_meta("bandit_panic_turns", 2)
		bm.log_message("🔫💥 Ослабления срывают «Браваду» %s! Получена «Паника» (+20%% входящего урона, +25%% от DoT и бонус-атак на 2 хода)!" % enemy.display_name)
		bm.action_order_changed.emit()
		bm.unit_updated.emit(enemy)

static func _apply_bravado(enemy: CombatUnit, bm: BattleManager) -> void:
	enemy.set_meta("bandit_bravado", true)
	if not bool(enemy.get_meta("bandit_bravado_spd_applied", false)):
		enemy.set_meta("bandit_bravado_spd_applied", true)
		enemy.add_speed_modifier(0.20, 0.0)
		bm.action_order_changed.emit()

static func execute_turn(enemy: CombatUnit, allies: Array, bm: BattleManager) -> void:
	var turn: int = int(enemy.get_meta("turn_count", 0)) + 1
	enemy.set_meta("turn_count", turn)

	var panic_t: int = int(enemy.get_meta("bandit_panic_turns", 0))
	if panic_t > 0:
		enemy.set_meta("bandit_panic_turns", panic_t - 1)
		bm.unit_updated.emit(enemy)

	if bool(enemy.get_meta("bandit_bravado", false)) and not bool(enemy.get_meta("bandit_bravado_spd_applied", false)):
		_apply_bravado(enemy, bm)

	if turn % 3 == 0:
		_execute_alley_salvo(enemy, allies, bm)
	elif turn % 3 == 2:
		_execute_racket(enemy, allies, bm)
	else:
		_execute_dirty_trick(enemy, allies, bm)

static func _get_atk_mod(enemy: CombatUnit) -> float:
	if int(enemy.get_meta("bandit_panic_turns", 0)) > 0:
		return -0.15
	if bool(enemy.get_meta("bandit_bravado", false)):
		return 0.25
	return 0.0

static func _execute_dirty_trick(enemy: CombatUnit, allies: Array, bm: BattleManager) -> void:
	var target := pick_target(allies)
	if target == null:
		return
	bm.log_message("🔫 %s применяет «Грязный приём» по %s!" % [enemy.display_name, target.display_name])
	var res: Dictionary = bm.calc_dmg(enemy, target, 1.25, 0.0, false, _get_atk_mod(enemy))
	bm.deal_damage(target, float(res.get("damage", 0.0)), enemy, enemy.element, bool(res.get("crit", false)))
	if target.is_alive() and randf() < 0.75:
		target.statuses.break_status = "burn"
		target.statuses.break_status_turns = 2
		target.statuses.break_status_source = enemy.display_name
		bm.log_message("🔥 %s получает Горение от «Грязного приёма»!" % target.display_name)
		bm.unit_updated.emit(target)

static func _execute_racket(enemy: CombatUnit, allies: Array, bm: BattleManager) -> void:
	var target := pick_target(allies)
	if target == null:
		return
	bm.log_message("🔫💥 %s применяет «Рэкет Хаэтте-тауна» по %s и соседям!" % [enemy.display_name, target.display_name])
	var mod := _get_atk_mod(enemy)
	var res_main: Dictionary = bm.calc_dmg(enemy, target, 1.00, 0.0, false, mod)
	bm.deal_damage(target, float(res_main.get("damage", 0.0)), enemy, enemy.element, bool(res_main.get("crit", false)))
	for adj in bm.get_adjacent_allies(target):
		if adj != null and adj.is_alive():
			var res_adj: Dictionary = bm.calc_dmg(enemy, adj, 0.55, 0.0, false, mod)
			bm.deal_damage(adj, float(res_adj.get("damage", 0.0)), enemy, enemy.element, bool(res_adj.get("crit", false)))
	if int(enemy.get_meta("bandit_panic_turns", 0)) <= 0 and bm.get_unit_debuff_count(enemy) < 3:
		_apply_bravado(enemy, bm)
		bm.log_message("🔥 %s входит в «Браваду» (+25%% СА, +20%% СКР; срывается 3 ослаблениями)!" % enemy.display_name)
		bm.unit_updated.emit(enemy)

static func _execute_alley_salvo(enemy: CombatUnit, allies: Array, bm: BattleManager) -> void:
	bm.log_message("🔫🔥 %s открывает «Залп с переулка» по всему отряду!" % enemy.display_name)
	var mod := _get_atk_mod(enemy)
	for a in bm.get_all_allies_and_memosprites(true):
		if a != null and a.is_alive():
			var res: Dictionary = bm.calc_dmg(enemy, a, 1.15, 0.0, false, mod)
			bm.deal_damage(a, float(res.get("damage", 0.0)), enemy, enemy.element, bool(res.get("crit", false)))
	if bool(enemy.get_meta("bandit_bravado", false)) and bm.skill_points > 0:
		bm.skill_points = maxi(0, bm.skill_points - 1)
		bm.skill_points_changed.emit(bm.skill_points)
		bm.log_message("💸 Под «Бравадой» %s сжигает 1 Очко Навыков отряда!" % enemy.display_name)
