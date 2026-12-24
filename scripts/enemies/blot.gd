class_name BlotEnemy
extends RefCounted

const ID: String = "blot"
const ATTACK_COUNT: int = 2
const SKILLS: Array[String] = ["_execute_ink_lunge", "_execute_rift_blot"]

static func create_unit(slot_idx: int = 0) -> CombatUnit:
	var unit := CombatUnit.new()
	unit.setup_from_template({
		"id": ID,
		"name": "Клякса",
		"element": CombatConstants.Element.QUANTUM,
		"path": CombatConstants.Path.NIHILITY,
		"is_ally": false,
		"is_elite": false,
		"stats": {
			"hp": 48000.0,
			"atk": 1450.0,
			"def": 660.0,
			"spd": 98.0,
			"crit_rate": 0.05,
			"crit_dmg": 0.50,
			"effect_hit_rate": 0.20,
			"effect_res": 0.15,
		},
		"toughness": 60.0,
		"weaknesses": [
			CombatConstants.Element.LIGHTNING,
			CombatConstants.Element.IMAGINARY,
		],
	})
	unit.slot_index = slot_idx
	unit.set_meta("base_hp_original", 48000.0)
	unit.set_meta("base_atk_original", 1450.0)
	unit.set_meta("base_def_original", 660.0)
	unit.set_meta("base_spd_original", 98.0)
	unit.set_meta("turn_count", 0)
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

static func execute_turn(enemy: CombatUnit, allies: Array, bm: BattleManager) -> void:
	var turn: int = int(enemy.get_meta("turn_count", 0)) + 1
	enemy.set_meta("turn_count", turn)
	if turn % 2 == 0:
		_execute_rift_blot(enemy, allies, bm)
	else:
		_execute_ink_lunge(enemy, allies, bm)

static func _execute_ink_lunge(enemy: CombatUnit, allies: Array, bm: BattleManager) -> void:
	var target := pick_target(allies)
	if target == null:
		return
	bm.log_message("🖤 %s применяет «Чернильный выпад» по %s!" % [enemy.display_name, target.display_name])
	var res: Dictionary = bm.calc_dmg(enemy, target, 1.00)
	bm.deal_damage(target, float(res.get("damage", 0.0)), enemy, enemy.element, bool(res.get("crit", false)))
	if target.is_alive() and randf() < 0.60:
		target.set_meta("blot_stain_turns", 2)
		target.statuses.atk_buff_percent = minf(target.statuses.atk_buff_percent, -0.12)
		target.statuses.atk_buff_turns = maxi(target.statuses.atk_buff_turns, 2)
		bm.log_message("🖤 %s получает «Запятнание» (-12%% СА на 2 хода)!" % target.display_name)
		bm.unit_updated.emit(target)

static func _execute_rift_blot(enemy: CombatUnit, allies: Array, bm: BattleManager) -> void:
	var target := pick_target(allies)
	if target == null:
		return
	bm.log_message("🖤💥 %s применяет «Кляксу разлома» по %s и соседям!" % [enemy.display_name, target.display_name])
	var res_main: Dictionary = bm.calc_dmg(enemy, target, 0.75)
	bm.deal_damage(target, float(res_main.get("damage", 0.0)), enemy, enemy.element, bool(res_main.get("crit", false)))
	for adj in bm.get_adjacent_allies(target):
		if adj != null and adj.is_alive():
			var res_adj: Dictionary = bm.calc_dmg(enemy, adj, 0.40)
			bm.deal_damage(adj, float(res_adj.get("damage", 0.0)), enemy, enemy.element, bool(res_adj.get("crit", false)))
	if bm.get_unit_debuff_count(enemy) == 0:
		enemy.advance_action(20.0)
		bm.log_message("🖤 Без ослаблений %s сгущается и продвигает своё действие на 20%%!" % enemy.display_name)
		bm.action_order_changed.emit()

static func on_death(enemy: CombatUnit, bm: BattleManager) -> void:
	if enemy == null or bm == null:
		return
	var debuffs: int = bm.get_unit_debuff_count(enemy)
	if debuffs >= 3:
		for e in bm.enemies:
			if e != null and e.is_alive() and e.id == "distortion_boss":
				var stacks: int = int(e.get_meta("distortion_synthesis_stacks", 0))
				if stacks > 0:
					bm.log_message("💥 Разъеденная %s распадается, ослабляя «Неправильный синтез» %s (-2 ур.)!" % [enemy.display_name, e.display_name])
					var DistortionBossScript = preload("res://scripts/enemies/distortion_boss.gd")
					DistortionBossScript.reduce_synthesis_stacks(e, 2, bm)
