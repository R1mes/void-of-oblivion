class_name DistortedMoleEnemy
extends RefCounted

const ID: String = "distorted_mole"
const ATTACK_COUNT: int = 2
const SKILLS: Array[String] = ["_execute_distortion_burrow", "_execute_rock_eruption"]

static func create_unit(slot_idx: int = 0) -> CombatUnit:
	var unit := CombatUnit.new()
	unit.setup_from_template({
		"id": ID,
		"name": "Искажённый крот",
		"element": CombatConstants.Element.PHYSICAL,
		"path": CombatConstants.Path.DESTRUCTION,
		"is_ally": false,
		"is_elite": false,
		"stats": {
			"hp": 52000.0,
			"atk": 1500.0,
			"def": 720.0,
			"spd": 94.0,
			"crit_rate": 0.05,
			"crit_dmg": 0.50,
			"effect_hit_rate": 0.15,
			"effect_res": 0.15,
		},
		"toughness": 70.0,
		"weaknesses": [
			CombatConstants.Element.LIGHTNING,
			CombatConstants.Element.FIRE,
		],
	})
	unit.slot_index = slot_idx
	unit.set_meta("base_hp_original", 52000.0)
	unit.set_meta("base_atk_original", 1500.0)
	unit.set_meta("base_def_original", 720.0)
	unit.set_meta("base_spd_original", 94.0)
	unit.set_meta("turn_count", 0)
	unit.set_meta("mole_burrowed_turns", 0)
	unit.set_meta("mole_burrow_debuff_hits", 0)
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
	var burrowed: int = int(enemy.get_meta("mole_burrowed_turns", 0))
	if burrowed <= 0:
		return
	var hits: int = int(enemy.get_meta("mole_burrow_debuff_hits", 0)) + 1
	enemy.set_meta("mole_burrow_debuff_hits", hits)
	if hits >= 3:
		enemy.set_meta("mole_burrowed_turns", 0)
		enemy.set_meta("mole_burrow_debuff_hits", 0)
		enemy.set_meta("mole_disoriented_turns", 2)
		bm.log_message("🦔💥 Ослабления выталкивают %s на поверхность! «Панцирь помех» снят, получена «Дезориентация» (+25%% входящего урона на 2 хода)!" % enemy.display_name)
		bm.unit_updated.emit(enemy)

static func execute_turn(enemy: CombatUnit, allies: Array, bm: BattleManager) -> void:
	var turn: int = int(enemy.get_meta("turn_count", 0)) + 1
	enemy.set_meta("turn_count", turn)

	var dis_turns: int = int(enemy.get_meta("mole_disoriented_turns", 0))
	if dis_turns > 0:
		enemy.set_meta("mole_disoriented_turns", dis_turns - 1)

	var burrowed: int = int(enemy.get_meta("mole_burrowed_turns", 0))
	if burrowed > 0:
		_execute_rock_eruption(enemy, allies, bm, true)
		enemy.set_meta("mole_burrowed_turns", burrowed - 1)
		bm.unit_updated.emit(enemy)
	elif turn % 2 == 1:
		_execute_distortion_burrow(enemy, allies, bm)
	else:
		_execute_rock_eruption(enemy, allies, bm, false)

static func _execute_distortion_burrow(enemy: CombatUnit, allies: Array, bm: BattleManager) -> void:
	var target := pick_target(allies)
	if target == null:
		return
	bm.log_message("🦔 %s применяет «Подкоп искажения» по %s и уходит под землю!" % [enemy.display_name, target.display_name])
	var res: Dictionary = bm.calc_dmg(enemy, target, 0.95)
	bm.deal_damage(target, float(res.get("damage", 0.0)), enemy, enemy.element, bool(res.get("crit", false)))
	enemy.set_meta("mole_burrowed_turns", 2)
	enemy.set_meta("mole_burrow_debuff_hits", 0)
	bm.log_message("🛡 %s активирует «Панцирь помех» (-35%% входящего урона; сбивается 3 ослаблениями)!" % enemy.display_name)
	bm.unit_updated.emit(enemy)

static func _execute_rock_eruption(enemy: CombatUnit, allies: Array, bm: BattleManager, from_burrow: bool) -> void:
	var target := pick_target(allies)
	if target == null:
		return
	var bonus: float = 0.20 if from_burrow else 0.0
	bm.log_message("🦔💥 %s применяет «Выброс породы» по %s и соседям!" % [enemy.display_name, target.display_name])
	var res_main: Dictionary = bm.calc_dmg(enemy, target, 0.85, 0.0, false, bonus)
	bm.deal_damage(target, float(res_main.get("damage", 0.0)), enemy, enemy.element, bool(res_main.get("crit", false)))
	for adj in bm.get_adjacent_allies(target):
		if adj != null and adj.is_alive():
			var res_adj: Dictionary = bm.calc_dmg(enemy, adj, 0.45, 0.0, false, bonus)
			bm.deal_damage(adj, float(res_adj.get("damage", 0.0)), enemy, enemy.element, bool(res_adj.get("crit", false)))
