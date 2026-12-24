extends RefCounted

## Марко • Берсерк Эмпирейцев
## Тип: Элитный | Тактика: Пробитие (Мусиенко • Пожиратель света)
## Уязвимости: Ветряной, Квантовый, Электрический
## Особенность: Накладывает множественные противные дебаффы (2-3 за атаку: Горение, Кровотечение, срез ЗАЩ, срез СА, Замедление, Уязвимость, Оглушение).
## Очищение по 1 дебаффу не успевает — лучшая тактика пробивать его уязвимость (срыв ярости + Раскол Берсерка +25% урона пробития) и высокое Сопротивление эффектам.

const ID := "marco_empyrean_berserker"
const SUBTITLE := "Элитный Берсерк Эмпирейцев"


static func create_unit(slot_idx: int = 1) -> CombatUnit:
	var unit := CombatUnit.new()
	unit.setup_from_template({
		"id": ID,
		"name": "Марко • Берсерк Эмпирейцев",
		"element": CombatConstants.Element.FIRE,
		"path": CombatConstants.Path.NIHILITY,
		"is_ally": false,
		"is_elite": true,
		"stats": {
			"hp": 295000.0,
			"atk": 1920.0,
			"def": 980.0,
			"spd": 114.0,
			"crit_rate": 0.08,
			"crit_dmg": 0.50,
			"effect_hit_rate": 0.45,
			"effect_res": 0.25,
		},
		"toughness": 150.0,
		"weaknesses": [
			CombatConstants.Element.WIND,
			CombatConstants.Element.QUANTUM,
			CombatConstants.Element.LIGHTNING,
		],
	})
	unit.slot_index = slot_idx
	unit.set_meta("enemy_subtitle", SUBTITLE)
	unit.set_meta("marco_broken_vuln_turns", 0)
	return unit


static func _try_apply_debuff(base_chance: float, enemy: CombatUnit, target: CombatUnit) -> bool:
	if target == null or not target.is_alive():
		return false
	if bool(target.get_meta("doceva_tears_guarded_immune", false)):
		return false
	var ehr: float = enemy.stats.effect_hit_rate if enemy != null else 0.0
	var eres: float = target.stats.effect_res
	var real_chance: float = clampf(base_chance * (1.0 + ehr) * (1.0 - eres), 0.0, 1.0)
	return randf() <= real_chance


static func _apply_marco_burn(enemy: CombatUnit, target: CombatUnit, bm: BattleManager, base_chance: float = 0.85) -> bool:
	if not _try_apply_debuff(base_chance, enemy, target):
		return false
	var dot_val: float = maxf(target.stats.max_hp * 0.06, enemy.stats.atk * 0.45)
	target.set_meta("marco_burn_dmg", dot_val)
	target.set_meta("marco_burn_turns", 2)
	bm.unit_updated.emit(target)
	return true


static func _apply_marco_bleed(enemy: CombatUnit, target: CombatUnit, bm: BattleManager, base_chance: float = 0.85) -> bool:
	if not _try_apply_debuff(base_chance, enemy, target):
		return false
	var dot_val: float = maxf(target.stats.max_hp * 0.07, enemy.stats.atk * 0.50)
	target.set_meta("marco_bleed_dmg", dot_val)
	target.set_meta("marco_bleed_turns", 2)
	bm.unit_updated.emit(target)
	return true


static func _apply_marco_atk_down(enemy: CombatUnit, target: CombatUnit, bm: BattleManager, base_chance: float = 0.80) -> bool:
	if not _try_apply_debuff(base_chance, enemy, target):
		return false
	target.set_meta("marco_atk_down_turns", 2)
	target.set_meta("marco_atk_down_pct", 0.15)
	bm.unit_updated.emit(target)
	return true


static func _apply_marco_slow(enemy: CombatUnit, target: CombatUnit, bm: BattleManager, base_chance: float = 0.80) -> bool:
	if not _try_apply_debuff(base_chance, enemy, target):
		return false
	if not bool(target.get_meta("marco_slow_active", false)):
		target.add_speed_modifier(-0.18, 0.0)
		target.set_meta("marco_slow_active", true)
		target.recalculate_action_value()
	target.set_meta("marco_slow_turns", 2)
	bm.action_order_changed.emit()
	bm.unit_updated.emit(target)
	return true


static func _apply_marco_vuln(enemy: CombatUnit, target: CombatUnit, bm: BattleManager, base_chance: float = 0.80) -> bool:
	if not _try_apply_debuff(base_chance, enemy, target):
		return false
	target.set_meta("marco_vuln_turns", 2)
	target.set_meta("marco_vuln_pct", 0.18)
	bm.unit_updated.emit(target)
	return true


static func _apply_marco_def_shred(enemy: CombatUnit, target: CombatUnit, bm: BattleManager, pct: float = 0.20, base_chance: float = 0.85) -> bool:
	if not _try_apply_debuff(base_chance, enemy, target):
		return false
	bm.apply_def_reduction(target, "Марко (Пролом брони)", pct, 2)
	bm.unit_updated.emit(target)
	return true


static func on_toughness_broken(enemy: CombatUnit, bm: BattleManager) -> void:
	if enemy == null or bm == null:
		return
	enemy.set_meta("marco_broken_vuln_turns", 2)
	bm.log_message("🪓💥 [Раскол Берсерка] Пробита уязвимость %s! Шквал проклятий сорван — получаемый урон Пробития и Суперпробития повышен на +25%% на 2 хода!" % enemy.display_name)
	bm.unit_updated.emit(enemy)


static func process_ally_turn_start(unit: CombatUnit, bm: BattleManager) -> void:
	if unit == null or not unit.is_alive() or bm == null:
		return
	# Тики Горения и Кровотечения Марко
	var burn_t: int = int(unit.get_meta("marco_burn_turns", 0))
	if burn_t > 0:
		var bdmg: float = float(unit.get_meta("marco_burn_dmg", 0.0))
		if bdmg > 0.0 and unit.is_alive():
			bm.deal_damage(unit, bdmg, null, CombatConstants.Element.FIRE, false, "DoT")
			bm.log_message("🔥 [Горение Марко] %s получает %d огненного периодического урона!" % [unit.display_name, int(bdmg)])
		burn_t -= 1
		if burn_t <= 0:
			unit.remove_meta("marco_burn_turns")
			unit.remove_meta("marco_burn_dmg")
		else:
			unit.set_meta("marco_burn_turns", burn_t)

	var bleed_t: int = int(unit.get_meta("marco_bleed_turns", 0))
	if bleed_t > 0 and unit.is_alive():
		var bld: float = float(unit.get_meta("marco_bleed_dmg", 0.0))
		if bld > 0.0:
			bm.deal_damage(unit, bld, null, CombatConstants.Element.PHYSICAL, false, "DoT")
			bm.log_message("🩸 [Кровотечение Марко] %s получает %d физ. периодического урона!" % [unit.display_name, int(bld)])
		bleed_t -= 1
		if bleed_t <= 0:
			unit.remove_meta("marco_bleed_turns")
			unit.remove_meta("marco_bleed_dmg")
		else:
			unit.set_meta("marco_bleed_turns", bleed_t)

	# Тики статусов ослабления
	var atk_t: int = int(unit.get_meta("marco_atk_down_turns", 0))
	if atk_t > 0:
		atk_t -= 1
		if atk_t <= 0:
			unit.remove_meta("marco_atk_down_turns")
			unit.remove_meta("marco_atk_down_pct")
		else:
			unit.set_meta("marco_atk_down_turns", atk_t)

	var vuln_t: int = int(unit.get_meta("marco_vuln_turns", 0))
	if vuln_t > 0:
		vuln_t -= 1
		if vuln_t <= 0:
			unit.remove_meta("marco_vuln_turns")
			unit.remove_meta("marco_vuln_pct")
		else:
			unit.set_meta("marco_vuln_turns", vuln_t)

	var slow_t: int = int(unit.get_meta("marco_slow_turns", 0))
	if slow_t > 0:
		slow_t -= 1
		if slow_t <= 0:
			if bool(unit.get_meta("marco_slow_active", false)):
				unit.remove_speed_modifier(-0.18, 0.0)
				unit.remove_meta("marco_slow_active")
				unit.recalculate_action_value()
				bm.action_order_changed.emit()
			unit.remove_meta("marco_slow_turns")
		else:
			unit.set_meta("marco_slow_turns", slow_t)


static func count_marco_debuffs(unit: CombatUnit) -> int:
	if unit == null:
		return 0
	var c := 0
	if int(unit.get_meta("marco_burn_turns", 0)) > 0: c += 1
	if int(unit.get_meta("marco_bleed_turns", 0)) > 0: c += 1
	if int(unit.get_meta("marco_atk_down_turns", 0)) > 0: c += 1
	if int(unit.get_meta("marco_slow_turns", 0)) > 0: c += 1
	if int(unit.get_meta("marco_vuln_turns", 0)) > 0: c += 1
	return c


static func execute_turn(enemy: CombatUnit, _allies: Array, bm: BattleManager) -> void:
	if enemy == null or bm == null or not enemy.is_alive():
		return
	var turn_cnt: int = int(enemy.get_meta("turn_count", 1))
	var valid := bm.get_valid_targets_for_enemy(enemy)
	if valid.is_empty():
		valid = bm.get_living_allies()
	if valid.is_empty():
		return

	# Тик собственного дебаффа «Раскол Берсерка»
	var brk_t: int = int(enemy.get_meta("marco_broken_vuln_turns", 0))
	if brk_t > 0:
		brk_t -= 1
		enemy.set_meta("marco_broken_vuln_turns", brk_t)
		bm.unit_updated.emit(enemy)

	var cycle_idx: int = (turn_cnt - 1) % 3
	if cycle_idx == 0:
		# 1) Рваный натиск (Взрывная): 130% центр + 85% соседи + Горение, Срез ЗАЩ -20%, Срез СА -15%
		var main_t: CombatUnit = bm.pick_target_from_valid(valid)
		var adjs := bm.get_adjacent_allies(main_t)
		bm.log_message("🪓🔥 %s применяет «Рваный натиск» по %s и соседям (Горение + срез ЗАЩ + срез СА)!" % [enemy.display_name, main_t.display_name])
		var m_res := bm.calc_dmg(enemy, main_t, 1.30)
		bm.deal_damage(main_t, float(m_res.get("damage", 0.0)), enemy, CombatConstants.Element.FIRE, bool(m_res.get("crit", false)))
		if main_t.is_alive():
			_apply_marco_burn(enemy, main_t, bm, 0.90)
			_apply_marco_def_shred(enemy, main_t, bm, 0.20, 0.85)
			_apply_marco_atk_down(enemy, main_t, bm, 0.85)
		for adj in adjs:
			if adj != null and adj.is_alive():
				var a_res := bm.calc_dmg(enemy, adj, 0.85)
				bm.deal_damage(adj, float(a_res.get("damage", 0.0)), enemy, CombatConstants.Element.FIRE, bool(a_res.get("crit", false)))
				if adj.is_alive():
					_apply_marco_burn(enemy, adj, bm, 0.75)
					_apply_marco_atk_down(enemy, adj, bm, 0.75)
	elif cycle_idx == 1:
		# 2) Клеймо безумия (Групповая): 105% всем + Кровотечение, Замедление -18%, Уязвимость +18%
		bm.log_message("🪓🩸 %s применяет «Клеймо безумия» по всему отряду (Кровотечение + Замедление + Уязвимость)!" % enemy.display_name)
		for ally in bm.get_all_allies_and_memosprites(true):
			if ally == null or not ally.is_alive():
				continue
			var res := bm.calc_dmg(enemy, ally, 1.05)
			bm.deal_damage(ally, float(res.get("damage", 0.0)), enemy, CombatConstants.Element.FIRE, bool(res.get("crit", false)))
			if ally.is_alive():
				_apply_marco_bleed(enemy, ally, bm, 0.85)
				_apply_marco_slow(enemy, ally, bm, 0.80)
				_apply_marco_vuln(enemy, ally, bm, 0.80)
	else:
		# 3) Ярость Эмпирейцев (Одиночная казнь проклятых): 175% + 15% за каждый дебафф Марко на цели + Оглушение, Горение, Срез ЗАЩ -25%
		var t: CombatUnit = bm.pick_target_from_valid(valid)
		var deb_cnt: int = count_marco_debuffs(t)
		var mult: float = 1.75 + float(deb_cnt) * 0.15
		bm.log_message("🪓💢 %s обрушивает «Ярость Эмпирейцев» на %s (дебаффов: %d, множ. %d%% — Оглушение + Горение + срез ЗАЩ)!" % [enemy.display_name, t.display_name, deb_cnt, int(round(mult * 100.0))])
		var res := bm.calc_dmg(enemy, t, mult)
		bm.deal_damage(t, float(res.get("damage", 0.0)), enemy, CombatConstants.Element.FIRE, bool(res.get("crit", false)))
		if t.is_alive():
			_apply_marco_burn(enemy, t, bm, 0.90)
			_apply_marco_def_shred(enemy, t, bm, 0.25, 0.90)
			if _try_apply_debuff(0.65, enemy, t) and t.statuses != null:
				t.statuses.skip_next_turn = true
				bm.log_message("💫 [Ярость Эмпирейцев] %s оглушён и пропустит следующий ход!" % t.display_name)
				bm.unit_updated.emit(t)
