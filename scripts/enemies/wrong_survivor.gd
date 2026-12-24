extends RefCounted

## Неправильный (Выживший Хаэтте-таун, поражённый Антиматерией)
## Тип: Обычный | Тактика: Пробитие | Уязвимости: Электрический, Физический

const ID := "wrong_survivor"
const SUBTITLE := "Выживший Хаэтте-таун, поражённый Антиматерией"


static func create_unit(slot_idx: int = 0) -> CombatUnit:
	var unit := CombatUnit.new()
	unit.setup_from_template({
		"id": ID,
		"name": "Неправильный",
		"element": CombatConstants.Element.PHYSICAL,
		"path": CombatConstants.Path.DESTRUCTION,
		"is_ally": false,
		"is_elite": false,
		"stats": {
			"hp": 92000.0,
			"atk": 1520.0,
			"def": 820.0,
			"spd": 108.0,
			"crit_rate": 0.05,
			"crit_dmg": 0.50,
			"effect_hit_rate": 0.20,
			"effect_res": 0.15,
		},
		"toughness": 60.0,
		"weaknesses": [
			CombatConstants.Element.LIGHTNING,
			CombatConstants.Element.PHYSICAL,
		],
	})
	unit.slot_index = slot_idx
	unit.set_meta("enemy_subtitle", SUBTITLE)
	unit.set_meta("wrong_spasm_turns", 0)
	return unit


static func on_toughness_broken(enemy: CombatUnit, bm: BattleManager) -> void:
	if enemy == null or bm == null:
		return
	enemy.set_meta("wrong_spasm_turns", 0)
	var atk_ref: CombatUnit = bm._last_attacker
	if atk_ref != null and atk_ref.is_ally and atk_ref.is_alive():
		bm.gain_energy_with_err(atk_ref, 10.0)

	var adj_enemies := bm.get_adjacent_enemies(enemy)
	bm.log_message("⚡💥 [Цепной распад Хаэтте] Пробита уязвимость %s! Взрыв Антиматерии бьёт соседних врагов (-15 стойкости) и повышает получаемый им урон пробития на +35%%!" % enemy.display_name)
	for adj in adj_enemies:
		if adj == null or not adj.is_alive():
			continue
		if not adj.statuses.toughness_broken and adj.toughness > 0.0:
			adj.toughness = maxf(0.0, adj.toughness - 15.0)
			if adj.toughness <= 0.0 and atk_ref != null:
				ToughnessSystem._trigger_break(atk_ref, adj, bm)
		if adj.is_alive():
			var shock_dmg: float = minf(enemy.stats.max_hp * 0.14, adj.stats.max_hp * 0.08)
			bm.deal_damage(adj, shock_dmg, atk_ref, -1, false, "True Damage")
		bm.unit_updated.emit(adj)
	bm.unit_updated.emit(enemy)


static func execute_turn(enemy: CombatUnit, _allies: Array, bm: BattleManager) -> void:
	if enemy == null or bm == null or not enemy.is_alive():
		return
	var turn_cnt: int = int(enemy.get_meta("turn_count", 1))
	var valid := bm.get_valid_targets_for_enemy(enemy)
	if valid.is_empty():
		valid = bm.get_living_allies()
	if valid.is_empty():
		return

	var bonus_mult: float = 1.15 if int(enemy.get_meta("wrong_spasm_turns", 0)) > 0 else 1.0

	if turn_cnt % 2 == 1:
		var t: CombatUnit = bm.pick_target_from_valid(valid)
		bm.log_message("🦴 %s применяет «Искажённый выпад» по %s!" % [enemy.display_name, t.display_name])
		var res := bm.calc_dmg(enemy, t, 1.25 * bonus_mult)
		bm.deal_damage(t, float(res.get("damage", 0.0)), enemy, CombatConstants.Element.PHYSICAL, bool(res.get("crit", false)))
		if not enemy.statuses.toughness_broken:
			enemy.set_meta("wrong_spasm_turns", 2)
			bm.unit_updated.emit(enemy)
	else:
		var main_t: CombatUnit = bm.pick_target_from_valid(valid)
		var adjs := bm.get_adjacent_allies(main_t)
		bm.log_message("🌌🦴 %s применяет «Осколочный всплеск Антиматерии» по %s и соседним целям!" % [enemy.display_name, main_t.display_name])
		var m_res := bm.calc_dmg(enemy, main_t, 1.10 * bonus_mult)
		bm.deal_damage(main_t, float(m_res.get("damage", 0.0)), enemy, CombatConstants.Element.PHYSICAL, bool(m_res.get("crit", false)))
		if main_t.is_alive() and not (main_t is Memosprite) and not enemy.statuses.toughness_broken:
			main_t.energy = maxf(0.0, main_t.energy - 8.0)
			bm.unit_updated.emit(main_t)
		for adj in adjs:
			if adj != null and adj.is_alive():
				var a_res := bm.calc_dmg(enemy, adj, 0.75 * bonus_mult)
				bm.deal_damage(adj, float(a_res.get("damage", 0.0)), enemy, CombatConstants.Element.PHYSICAL, bool(a_res.get("crit", false)))

	if int(enemy.get_meta("wrong_spasm_turns", 0)) > 0:
		var rem: int = int(enemy.get_meta("wrong_spasm_turns", 0)) - 1
		if rem <= 0:
			enemy.remove_meta("wrong_spasm_turns")
		else:
			enemy.set_meta("wrong_spasm_turns", rem)
		bm.unit_updated.emit(enemy)
