extends RefCounted

## Солдат Эмпирейцев
## Тип: Обычный | Тактика: Пробитие (Мусиенко • Пожиратель света)
## Уязвимости: Ветряной, Электрический
## Особенность: При пробитии его уязвимости соседние противники получают 1/3 от полученного солдатом урона пробития.

const ID := "empyrean_soldier"
const SUBTITLE := "Рядовой боец авангарда Эмпирейцев"


static func create_unit(slot_idx: int = 0) -> CombatUnit:
	var unit := CombatUnit.new()
	unit.setup_from_template({
		"id": ID,
		"name": "Солдат Эмпирейцев",
		"element": CombatConstants.Element.IMAGINARY,
		"path": CombatConstants.Path.DESTRUCTION,
		"is_ally": false,
		"is_elite": false,
		"stats": {
			"hp": 96000.0,
			"atk": 1580.0,
			"def": 840.0,
			"spd": 108.0,
			"crit_rate": 0.05,
			"crit_dmg": 0.50,
			"effect_hit_rate": 0.20,
			"effect_res": 0.15,
		},
		"toughness": 60.0,
		"weaknesses": [
			CombatConstants.Element.WIND,
			CombatConstants.Element.LIGHTNING,
		],
	})
	unit.slot_index = slot_idx
	unit.set_meta("enemy_subtitle", SUBTITLE)
	return unit


static func on_toughness_broken(enemy: CombatUnit, attacker: CombatUnit, break_dmg: float, bm: BattleManager) -> void:
	if enemy == null or bm == null or break_dmg <= 0.0:
		return
	var splash_dmg: float = break_dmg / 3.0
	var adj_enemies := bm.get_adjacent_enemies(enemy)
	if adj_enemies.is_empty():
		return
	var elem: int = attacker.element if attacker != null else CombatConstants.Element.WIND
	bm.log_message("⚔💥 [Осколочный резонанс Эмпирейцев] Пробита уязвимость %s! Соседние противники получают 1/3 урона пробития (%d ед.)!" % [enemy.display_name, int(round(splash_dmg))])
	for adj in adj_enemies:
		if adj != null and adj.is_alive():
			bm.deal_damage(adj, splash_dmg, attacker, elem, false, "Break")
			bm.unit_updated.emit(adj)


static func execute_turn(enemy: CombatUnit, _allies: Array, bm: BattleManager) -> void:
	if enemy == null or bm == null or not enemy.is_alive():
		return
	var turn_cnt: int = int(enemy.get_meta("turn_count", 1))
	var valid := bm.get_valid_targets_for_enemy(enemy)
	if valid.is_empty():
		valid = bm.get_living_allies()
	if valid.is_empty():
		return

	if turn_cnt % 2 == 1:
		var t: CombatUnit = bm.pick_target_from_valid(valid)
		bm.log_message("🛡 %s применяет «Копьё Эмпирейцев» по %s!" % [enemy.display_name, t.display_name])
		var res := bm.calc_dmg(enemy, t, 1.25)
		bm.deal_damage(t, float(res.get("damage", 0.0)), enemy, CombatConstants.Element.IMAGINARY, bool(res.get("crit", false)))
	else:
		var main_t: CombatUnit = bm.pick_target_from_valid(valid)
		var adjs := bm.get_adjacent_allies(main_t)
		bm.log_message("⚔ %s применяет «Сомкнутый строй» по %s и соседним целям!" % [enemy.display_name, main_t.display_name])
		var m_res := bm.calc_dmg(enemy, main_t, 1.05)
		bm.deal_damage(main_t, float(m_res.get("damage", 0.0)), enemy, CombatConstants.Element.IMAGINARY, bool(m_res.get("crit", false)))
		for adj in adjs:
			if adj != null and adj.is_alive():
				var a_res := bm.calc_dmg(enemy, adj, 0.70)
				bm.deal_damage(adj, float(a_res.get("damage", 0.0)), enemy, CombatConstants.Element.IMAGINARY, bool(a_res.get("crit", false)))
