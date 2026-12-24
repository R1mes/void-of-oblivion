class_name EmpyreanMannequinEnemy
extends RefCounted

## Робо-манекен Эмпирейцев — Обычный противник
## Тактика: Духи памяти
## Уязвимости: Физический, Ветряной

const ID: String = "empyrean_mannequin"
const ATTACK_COUNT: int = 2
const SKILLS: Array[String] = ["_execute_calibration_strike", "_execute_resonance_wave"]

static func create_unit(slot_idx: int = 0) -> CombatUnit:
	var unit := CombatUnit.new()
	unit.setup_from_template({
		"id": ID,
		"name": "Робо-манекен Эмпирейцев",
		"element": CombatConstants.Element.IMAGINARY,
		"path": CombatConstants.Path.PRESERVATION,
		"is_ally": false,
		"is_elite": false,
		"stats": {
			"hp": 56000.0,
			"atk": 1480.0,
			"def": 780.0,
			"spd": 96.0,
			"crit_rate": 0.05,
			"crit_dmg": 0.50,
			"effect_hit_rate": 0.20,
			"effect_res": 0.15,
		},
		"toughness": 70.0,
		"weaknesses": [
			CombatConstants.Element.PHYSICAL,
			CombatConstants.Element.WIND,
		],
	})
	unit.slot_index = slot_idx
	unit.set_meta("base_hp_original", 56000.0)
	unit.set_meta("base_atk_original", 1480.0)
	unit.set_meta("base_def_original", 780.0)
	unit.set_meta("base_spd_original", 96.0)
	unit.set_meta("turn_count", 0)
	unit.set_meta("mannequin_guard_active", true)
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

static func on_hit_by_memosprite(enemy: CombatUnit, sprite: CombatUnit, bm: BattleManager) -> void:
	if enemy == null or not enemy.is_alive() or bm == null:
		return
	if bool(enemy.get_meta("mannequin_guard_active", false)):
		enemy.set_meta("mannequin_guard_active", false)
		bm.log_message("🤖💥 Атака Духа Памяти %s взламывает «Эмпирейский протокол» %s! Защитная стойка отключена!" % [
			sprite.display_name, enemy.display_name
		])
	if not enemy.statuses.toughness_broken and enemy.toughness > 0.0:
		enemy.toughness = maxf(0.0, enemy.toughness - 15.0)
		if enemy.toughness <= 0.0:
			ToughnessSystem._trigger_break(sprite, enemy, bm)
	bm.unit_updated.emit(enemy)

static func on_toughness_broken(enemy: CombatUnit, bm: BattleManager) -> void:
	if enemy == null or bm == null:
		return
	enemy.set_meta("mannequin_guard_active", false)
	bm.gain_skill_point()
	var advanced_count: int = 0
	for a in bm.get_all_allies_and_memosprites(true):
		if a is Memosprite and a.is_alive():
			a.advance_action(20.0)
			advanced_count += 1
	bm.log_message("🤖⚡ «Сбой манекена»: пробитие %s даёт +1 ОН и продвигает Духов Памяти (%d) на 20%%!" % [
		enemy.display_name, advanced_count
	])
	bm.action_order_changed.emit()
	bm.unit_updated.emit(enemy)

static func execute_turn(enemy: CombatUnit, allies: Array, bm: BattleManager) -> void:
	var turn: int = int(enemy.get_meta("turn_count", 0)) + 1
	enemy.set_meta("turn_count", turn)
	if turn % 2 == 0:
		_execute_resonance_wave(enemy, allies, bm)
	else:
		_execute_calibration_strike(enemy, allies, bm)

static func _execute_calibration_strike(enemy: CombatUnit, allies: Array, bm: BattleManager) -> void:
	var target := pick_target(allies)
	if target == null:
		return
	bm.log_message("🤖 %s применяет «Калибровочный выпад» по %s!" % [enemy.display_name, target.display_name])
	var res: Dictionary = bm.calc_dmg(enemy, target, 1.00)
	bm.deal_damage(target, float(res.get("damage", 0.0)), enemy, enemy.element, bool(res.get("crit", false)))
	if not bool(enemy.get_meta("mannequin_guard_active", false)):
		enemy.set_meta("mannequin_guard_active", true)
		bm.log_message("🤖🛡 %s активирует «Эмпирейский протокол» (-30%% входящего урона от обычных персонажей; сбивается атакой Духа Памяти)!" % enemy.display_name)
		bm.unit_updated.emit(enemy)

static func _execute_resonance_wave(enemy: CombatUnit, _allies: Array, bm: BattleManager) -> void:
	bm.log_message("🤖⚡ %s запускает «Резонансную волну» по всему отряду!" % enemy.display_name)
	for a in bm.get_all_allies_and_memosprites(true):
		if a != null and a.is_alive():
			var res: Dictionary = bm.calc_dmg(enemy, a, 0.75)
			bm.deal_damage(a, float(res.get("damage", 0.0)), enemy, enemy.element, bool(res.get("crit", false)))
	if bool(enemy.get_meta("mannequin_guard_active", false)):
		var sh: float = enemy.stats.max_hp * 0.10
		enemy.add_shield(sh, 2, "Эмпирейский протокол")
		bm.log_message("🤖🛡 Под «Эмпирейским протоколом» %s получает щит (%d)!" % [enemy.display_name, int(sh)])
		bm.unit_updated.emit(enemy)
