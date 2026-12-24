extends RefCounted

## Ԥ0җӥ₽а̄ҭєӆb С̄вӗҭӑ¿
## Тип: Элитный | Тактика: Пробитие (Сатоми) | Уязвимости: Мнимый, Электрический, Физический

const ID := "corrupted_light_devourer"
const DISPLAY_NAME := "Ԥ0җӥ₽а̄ҭєӆb С̄вӗҭӑ¿"
const MAX_GLITCH_STACKS := 4


static func create_unit(slot_idx: int = 0) -> CombatUnit:
	var unit := CombatUnit.new()
	unit.setup_from_template({
		"id": ID,
		"name": DISPLAY_NAME,
		"element": CombatConstants.Element.QUANTUM,
		"path": CombatConstants.Path.ERUDITION,
		"is_ally": false,
		"is_elite": true,
		"stats": {
			"hp": 240000.0,
			"atk": 1920.0,
			"def": 920.0,
			"spd": 126.0,
			"crit_rate": 0.08,
			"crit_dmg": 0.55,
			"effect_hit_rate": 0.28,
			"effect_res": 0.25,
		},
		"toughness": 160.0,
		"weaknesses": [
			CombatConstants.Element.IMAGINARY,
			CombatConstants.Element.LIGHTNING,
			CombatConstants.Element.PHYSICAL,
		],
	})
	unit.slot_index = slot_idx
	unit.set_meta("corrupted_glitch_stacks", MAX_GLITCH_STACKS)
	unit.set_meta("corrupted_code_collapse", false)
	unit.set_meta("corrupted_overcharge_ready", false)
	return unit


static func on_toughness_shred_hit(enemy: CombatUnit, attacker: CombatUnit, bm: BattleManager) -> void:
	if enemy == null or bm == null or enemy.id != ID or not enemy.is_alive():
		return
	var cur_st: int = int(enemy.get_meta("corrupted_glitch_stacks", 0))
	if cur_st > 0:
		cur_st -= 1
		enemy.set_meta("corrupted_glitch_stacks", cur_st)
		if attacker != null and attacker.is_ally and attacker.is_alive():
			bm.gain_energy_with_err(attacker, 6.0)
		bm.log_message("⚡👾 Удар по стойкости сбивает стак «Глитч-панциря» %s (осталось %d/%d; атакующему +6 ЭН)!" % [enemy.display_name, cur_st, MAX_GLITCH_STACKS])
		bm.unit_updated.emit(enemy)


static func on_toughness_broken(enemy: CombatUnit, bm: BattleManager) -> void:
	if enemy == null or bm == null or enemy.id != ID:
		return
	enemy.set_meta("corrupted_glitch_stacks", 0)
	enemy.set_meta("corrupted_code_collapse", true)
	enemy.set_meta("corrupted_overcharge_ready", false)
	enemy.delay_action(25.0)

	var atk_ref: CombatUnit = bm._last_attacker
	bm.log_message("💥👾 [КОЛЛАПС БИТОГО КОДА] Уязвимость %s пробита! Глитч-панцирь разрушен, задержка +25%%, получаемый урон Пробития/Суперпробития +45%%, разряд по всем врагам!" % enemy.display_name)
	for other in bm.get_living_enemies():
		if other == null or not other.is_alive() or other == enemy:
			continue
		if not other.statuses.toughness_broken and other.toughness > 0.0:
			other.toughness = maxf(0.0, other.toughness - 15.0)
			if other.toughness <= 0.0 and atk_ref != null:
				ToughnessSystem._trigger_break(atk_ref, other, bm)
		if other.is_alive():
			var arc_dmg: float = minf(enemy.stats.max_hp * 0.10, other.stats.max_hp * 0.08)
			bm.deal_damage(other, arc_dmg, atk_ref, -1, false, "True Damage")
		bm.unit_updated.emit(other)

	bm.action_order_changed.emit()
	bm.unit_updated.emit(enemy)


static func on_turn_recovered_from_break(enemy: CombatUnit, bm: BattleManager) -> void:
	if enemy == null or enemy.id != ID:
		return
	if bool(enemy.get_meta("corrupted_code_collapse", false)) and not enemy.statuses.toughness_broken:
		enemy.set_meta("corrupted_code_collapse", false)
		enemy.set_meta("corrupted_glitch_stacks", MAX_GLITCH_STACKS)
		if bm != null:
			bm.log_message("👾🔄 %s перезагружает «Глитч-панцирь» (%d стака)!" % [enemy.display_name, MAX_GLITCH_STACKS])
			bm.unit_updated.emit(enemy)


static func execute_turn(enemy: CombatUnit, _allies: Array, bm: BattleManager) -> void:
	if enemy == null or bm == null or not enemy.is_alive():
		return

	on_turn_recovered_from_break(enemy, bm)

	var valid := bm.get_valid_targets_for_enemy(enemy)
	if valid.is_empty():
		valid = bm.get_living_allies()
	if valid.is_empty():
		return

	var turn_cnt: int = int(enemy.get_meta("turn_count", 1))
	var glitch_st: int = int(enemy.get_meta("corrupted_glitch_stacks", 0))

	if bool(enemy.get_meta("corrupted_overcharge_ready", false)):
		enemy.set_meta("corrupted_overcharge_ready", false)
		var mult: float = 1.60 + 0.12 * float(glitch_st)
		bm.log_message("👾⚡ %s обрушивает «Короткое замыкание пустоты» по всем союзникам (%d%% СА)!" % [enemy.display_name, int(round(mult * 100.0))])
		for t in bm.get_all_allies_and_memosprites(true):
			if t == null or not t.is_alive():
				continue
			var res := bm.calc_dmg(enemy, t, mult)
			bm.deal_damage(t, float(res.get("damage", 0.0)), enemy, CombatConstants.Element.QUANTUM, bool(res.get("crit", false)))
		bm.unit_updated.emit(enemy)
		return

	if turn_cnt % 3 == 2:
		var main_t: CombatUnit = bm.pick_target_from_valid(valid)
		var adjs := bm.get_adjacent_allies(main_t)
		bm.log_message("👾💥 %s применяет «Разрыв спектра» по %s (-15 ЭН) и соседям, накапливая заряд «Короткого замыкания»!" % [enemy.display_name, main_t.display_name])
		var m_res := bm.calc_dmg(enemy, main_t, 1.40)
		bm.deal_damage(main_t, float(m_res.get("damage", 0.0)), enemy, CombatConstants.Element.QUANTUM, bool(m_res.get("crit", false)))
		if main_t.is_alive() and not (main_t is Memosprite):
			main_t.energy = maxf(0.0, main_t.energy - 15.0)
			bm.unit_updated.emit(main_t)
		for adj in adjs:
			if adj != null and adj.is_alive():
				var a_res := bm.calc_dmg(enemy, adj, 1.00)
				bm.deal_damage(adj, float(a_res.get("damage", 0.0)), enemy, CombatConstants.Element.QUANTUM, bool(a_res.get("crit", false)))
		enemy.set_meta("corrupted_overcharge_ready", true)
		bm.unit_updated.emit(enemy)
	else:
		var t: CombatUnit = bm.pick_target_from_valid(valid)
		bm.log_message("👾🔦 %s применяет «Битый луч» по %s!" % [enemy.display_name, t.display_name])
		var res := bm.calc_dmg(enemy, t, 1.55)
		bm.deal_damage(t, float(res.get("damage", 0.0)), enemy, CombatConstants.Element.QUANTUM, bool(res.get("crit", false)))
		if t.is_alive():
			var eff_c: float = clampf(0.70 * (1.0 + enemy.stats.effect_hit_rate) * (1.0 - t.stats.effect_res), 0.15, 1.0)
			if randf() <= eff_c:
				if int(t.get_meta("corrupted_slow_turns", 0)) <= 0:
					t.add_speed_modifier(-0.15, 0.0)
					t.set_meta("corrupted_slow_active", true)
				t.set_meta("corrupted_slow_turns", 2)
				bm.log_message("🐌 «Битый луч» исказил ритм %s: СКР -15%% на 2 хода!" % t.display_name)
				bm.action_order_changed.emit()
				bm.unit_updated.emit(t)
