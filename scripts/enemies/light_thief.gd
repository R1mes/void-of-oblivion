class_name LightThiefEnemy
extends RefCounted

## Похититель света — Обычный противник
## Тактика: Духи памяти
## Уязвимости: Ветряной, Квантовый

const ID: String = "light_thief"
const MAX_STOLEN_STACKS: int = 3
const ATTACK_COUNT: int = 2
const SKILLS: Array[String] = ["_execute_ray_eclipse", "_execute_twilight_flash"]

static func create_unit(slot_idx: int = 0) -> CombatUnit:
	var unit := CombatUnit.new()
	unit.setup_from_template({
		"id": ID,
		"name": "Похититель света",
		"element": CombatConstants.Element.QUANTUM,
		"path": CombatConstants.Path.NIHILITY,
		"is_ally": false,
		"is_elite": false,
		"stats": {
			"hp": 52000.0,
			"atk": 1520.0,
			"def": 700.0,
			"spd": 106.0,
			"crit_rate": 0.08,
			"crit_dmg": 0.50,
			"effect_hit_rate": 0.25,
			"effect_res": 0.15,
		},
		"toughness": 60.0,
		"weaknesses": [
			CombatConstants.Element.WIND,
			CombatConstants.Element.QUANTUM,
		],
	})
	unit.slot_index = slot_idx
	unit.set_meta("base_hp_original", 52000.0)
	unit.set_meta("base_atk_original", 1520.0)
	unit.set_meta("base_def_original", 700.0)
	unit.set_meta("base_spd_original", 106.0)
	unit.set_meta("turn_count", 0)
	unit.set_meta("light_thief_stolen_stacks", 1)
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
	var stacks: int = int(enemy.get_meta("light_thief_stolen_stacks", 0))
	if stacks > 0:
		enemy.set_meta("light_thief_stolen_stacks", stacks - 1)
		bm.log_message("🕊✨ Дух Памяти %s выбивает «Украденный свет» из %s (%d/%d) и возвращает +8 ЭН всем союзникам!" % [
			sprite.display_name, enemy.display_name, stacks - 1, MAX_STOLEN_STACKS
		])
		for a in bm.get_all_allies_and_memosprites(true):
			if a != null and a.is_alive():
				bm.gain_energy_with_err(a, 8.0)
		bm.unit_updated.emit(enemy)

static func execute_turn(enemy: CombatUnit, allies: Array, bm: BattleManager) -> void:
	var turn: int = int(enemy.get_meta("turn_count", 0)) + 1
	enemy.set_meta("turn_count", turn)
	if turn % 2 == 0:
		_execute_twilight_flash(enemy, allies, bm)
	else:
		_execute_ray_eclipse(enemy, allies, bm)

static func _get_atk_bonus(enemy: CombatUnit) -> float:
	return float(int(enemy.get_meta("light_thief_stolen_stacks", 0))) * 0.10

static func _execute_ray_eclipse(enemy: CombatUnit, allies: Array, bm: BattleManager) -> void:
	var target := pick_target(allies)
	if target == null:
		return
	bm.log_message("🌑 %s применяет «Затмение луча» по %s!" % [enemy.display_name, target.display_name])
	var res: Dictionary = bm.calc_dmg(enemy, target, 1.05, 0.0, false, _get_atk_bonus(enemy))
	bm.deal_damage(target, float(res.get("damage", 0.0)), enemy, enemy.element, bool(res.get("crit", false)))
	if target.is_alive() and not (target is Memosprite):
		target.energy = maxf(0.0, target.energy - 10.0)
		bm.unit_updated.emit(target)
	var cur_st: int = int(enemy.get_meta("light_thief_stolen_stacks", 0))
	if cur_st < MAX_STOLEN_STACKS:
		enemy.set_meta("light_thief_stolen_stacks", cur_st + 1)
		bm.log_message("🌑 %s поглощает свет: «Украденный свет» (%d/%d)!" % [enemy.display_name, cur_st + 1, MAX_STOLEN_STACKS])
		bm.unit_updated.emit(enemy)

static func _execute_twilight_flash(enemy: CombatUnit, allies: Array, bm: BattleManager) -> void:
	var target := pick_target(allies)
	if target == null:
		return
	var bonus := _get_atk_bonus(enemy)
	bm.log_message("🌑💥 %s применяет «Вспышку сумерек» по %s и соседям!" % [enemy.display_name, target.display_name])
	var res_main: Dictionary = bm.calc_dmg(enemy, target, 0.80, 0.0, false, bonus)
	bm.deal_damage(target, float(res_main.get("damage", 0.0)), enemy, enemy.element, bool(res_main.get("crit", false)))
	for adj in bm.get_adjacent_allies(target):
		if adj != null and adj.is_alive():
			var res_adj: Dictionary = bm.calc_dmg(enemy, adj, 0.45, 0.0, false, bonus)
			bm.deal_damage(adj, float(res_adj.get("damage", 0.0)), enemy, enemy.element, bool(res_adj.get("crit", false)))
	if int(enemy.get_meta("light_thief_stolen_stacks", 0)) >= 2 and target.is_alive() and not (target is Memosprite):
		target.delay_action(15.0)
		bm.log_message("🌑 За счёт накопленного света %s замедляет %s (задержка действия 15%%)!" % [enemy.display_name, target.display_name])
		bm.action_order_changed.emit()

static func on_death(enemy: CombatUnit, bm: BattleManager) -> void:
	if enemy == null or bm == null:
		return
	bm.log_message("✨ %s повержен и высвобождает украденный свет: все союзники и Духи Памяти получают +10 ЭН!" % enemy.display_name)
	for a in bm.get_all_allies_and_memosprites(true):
		if a != null and a.is_alive():
			bm.gain_energy_with_err(a, 10.0)
	if bm.has_method("modify_beelzebub_satiety"):
		for e in bm.enemies:
			if e != null and e.is_alive() and e.id == "beelzebub_devourer":
				bm.modify_beelzebub_satiety(8.0, "Высвобожденный свет")
				if bm.has_method("add_moon_prayer_charge"):
					bm.add_moon_prayer_charge(1, "Повержен Похититель света")
				break
