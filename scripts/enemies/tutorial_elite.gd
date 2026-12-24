class_name TutorialEliteEnemy
extends RefCounted

## Т.У.Т.О.Р.И.А.Л. — Элитный противник
## Тактика: Духи памяти (системно раскрывает высокий темп Духов Памяти, активные зоны и массовое исцеление)
## Уязвимости: Физический, Квантовый, Мнимый

const ID: String = "tutorial_elite"
const BARRIER_MAX_STACKS: int = 4
const ATTACK_COUNT: int = 3
const SKILLS: Array[String] = ["_execute_lesson_formation", "_execute_lesson_audit", "_execute_final_attestation"]

static func create_unit(slot_idx: int = 0) -> CombatUnit:
	var unit := CombatUnit.new()
	unit.setup_from_template({
		"id": ID,
		"name": "Т.У.Т.О.Р.И.А.Л.",
		"element": CombatConstants.Element.IMAGINARY,
		"path": CombatConstants.Path.ERUDITION,
		"is_ally": false,
		"is_elite": true,
		"stats": {
			"hp": 195000.0,
			"atk": 2050.0,
			"def": 920.0,
			"spd": 112.0,
			"crit_rate": 0.10,
			"crit_dmg": 0.60,
			"effect_hit_rate": 0.35,
			"effect_res": 0.25,
		},
		"toughness": 180.0,
		"weaknesses": [
			CombatConstants.Element.PHYSICAL,
			CombatConstants.Element.QUANTUM,
			CombatConstants.Element.IMAGINARY,
		],
	})
	unit.slot_index = slot_idx
	unit.set_meta("base_hp_original", 195000.0)
	unit.set_meta("base_atk_original", 2050.0)
	unit.set_meta("base_def_original", 920.0)
	unit.set_meta("base_spd_original", 112.0)
	unit.set_meta("turn_count", 0)
	unit.set_meta("tutorial_barrier_stacks", BARRIER_MAX_STACKS)
	unit.set_meta("tutorial_exam_passed_turns", 0)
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

static func has_active_ally_zone(bm: BattleManager) -> bool:
	if bm == null:
		return false
	for a in bm.allies:
		if a == null or not a.is_alive():
			continue
		if int(a.get_meta("olympus_zone_turns", 0)) > 0 or int(a.get_meta("olymp_zone_turns", 0)) > 0:
			return true
		if int(a.get_meta("marina_elysium_turns", 0)) > 0 or int(a.get_meta("marina_sk_elysium_turns", 0)) > 0 or int(a.get_meta("marina_sk_elysium_zone_turns", 0)) > 0:
			return true
		if int(a.get_meta("sicir_lead_storm_turns", 0)) > 0 or int(a.get_meta("doceva_zone_turns", 0)) > 0:
			return true
	if bm.has_method("get_all_units"):
		for u in bm.get_all_units():
			if u != null and u.id == "olymp_zone_timer" and u.is_alive():
				return true
	return false

static func strip_barrier_stack(enemy: CombatUnit, amount: int, reason: String, bm: BattleManager, source_unit: CombatUnit = null) -> void:
	if enemy == null or not enemy.is_alive() or enemy.id != ID or bm == null:
		return
	var stacks: int = int(enemy.get_meta("tutorial_barrier_stacks", 0))
	if stacks <= 0:
		return
	var new_stacks: int = maxi(0, stacks - amount)
	enemy.set_meta("tutorial_barrier_stacks", new_stacks)
	bm.log_message("📘 %s: снят уровень «Учебного барьера» (%s) — осталось %d/%d!" % [
		enemy.display_name, reason, new_stacks, BARRIER_MAX_STACKS
	])
	if new_stacks <= 0:
		enemy.set_meta("tutorial_exam_passed_turns", 2)
		enemy.delay_action(30.0)
		bm.log_message("🎓💥 «ЭКЗАМЕН СДАН»! Барьер %s снят: получает +35%% урона (+50%% от Духов Памяти) на 2 хода, действие отложено на 30%%, все союзники и Духи Памяти восстанавливают 15%% ХП и +15 ЭН!" % enemy.display_name)
		for a in bm.get_all_allies_and_memosprites(true):
			if a != null and a.is_alive():
				bm.heal_unit(a, a.stats.max_hp * 0.15)
				bm.gain_energy_with_err(a, 15.0)
				if int(a.get_meta("tutorial_fail_mark_turns", 0)) > 0:
					a.set_meta("tutorial_fail_mark_turns", 0)
					bm.unit_updated.emit(a)
		bm.action_order_changed.emit()
	bm.unit_updated.emit(enemy)

static func on_memosprite_event(enemy: CombatUnit, sprite: CombatUnit, is_hit: bool, bm: BattleManager) -> void:
	if enemy == null or not enemy.is_alive() or bm == null:
		return
	strip_barrier_stack(enemy, 1, "Дух Памяти: %s" % sprite.display_name, bm, sprite)
	if is_hit and enemy.is_alive() and not enemy.statuses.toughness_broken and enemy.toughness > 0.0:
		enemy.toughness = maxf(0.0, enemy.toughness - 15.0)
		if enemy.toughness <= 0.0:
			ToughnessSystem._trigger_break(sprite, enemy, bm)
		bm.unit_updated.emit(enemy)

static func on_ally_healed(ally: CombatUnit, bm: BattleManager) -> void:
	if ally == null or not ally.is_alive() or bm == null:
		return
	if int(ally.get_meta("tutorial_fail_mark_turns", 0)) > 0:
		ally.set_meta("tutorial_fail_mark_turns", 0)
		bm.log_message("💚 Исцеление снимает «Незачёт» с %s!" % ally.display_name)
		bm.unit_updated.emit(ally)

static func _get_atk_mod(enemy: CombatUnit, bm: BattleManager) -> float:
	var mod: float = 0.0
	if has_active_ally_zone(bm):
		mod -= 0.15
	if int(enemy.get_meta("tutorial_exam_passed_turns", 0)) > 0:
		mod -= 0.15
	return mod

static func execute_turn(enemy: CombatUnit, allies: Array, bm: BattleManager) -> void:
	var turn: int = int(enemy.get_meta("turn_count", 0)) + 1
	enemy.set_meta("turn_count", turn)

	var passed_t: int = int(enemy.get_meta("tutorial_exam_passed_turns", 0))
	if passed_t > 0:
		enemy.set_meta("tutorial_exam_passed_turns", passed_t - 1)
		if passed_t - 1 == 0:
			enemy.set_meta("tutorial_barrier_stacks", BARRIER_MAX_STACKS)
			bm.log_message("📘 %s перезапускает «Учебный барьер» (%d/%d)!" % [enemy.display_name, BARRIER_MAX_STACKS, BARRIER_MAX_STACKS])
		bm.unit_updated.emit(enemy)

	if turn % 3 == 0:
		_execute_final_attestation(enemy, allies, bm)
	elif turn % 3 == 2:
		_execute_lesson_audit(enemy, allies, bm)
	else:
		_execute_lesson_formation(enemy, allies, bm)

static func _execute_lesson_formation(enemy: CombatUnit, allies: Array, bm: BattleManager) -> void:
	var target := pick_target(allies)
	if target == null:
		return
	var mod := _get_atk_mod(enemy, bm)
	bm.log_message("📘 %s запускает «Урок 1: Проверка строя» по %s и соседям!" % [enemy.display_name, target.display_name])
	var res_main: Dictionary = bm.calc_dmg(enemy, target, 1.15, 0.0, false, mod)
	bm.deal_damage(target, float(res_main.get("damage", 0.0)), enemy, enemy.element, bool(res_main.get("crit", false)))
	var hit_targets: Array[CombatUnit] = [target]
	for adj in bm.get_adjacent_allies(target):
		if adj != null and adj.is_alive():
			var res_adj: Dictionary = bm.calc_dmg(enemy, adj, 0.60, 0.0, false, mod)
			bm.deal_damage(adj, float(res_adj.get("damage", 0.0)), enemy, enemy.element, bool(res_adj.get("crit", false)))
			hit_targets.append(adj)
	for u in hit_targets:
		if u != null and u.is_alive() and not (u is Memosprite):
			u.set_meta("tutorial_fail_mark_turns", 2)
			bm.log_message("📝 %s получает «Незачёт» (+12%% входящего урона на 2 хода; снимается исцелением)!" % u.display_name)
			bm.unit_updated.emit(u)

static func _execute_lesson_audit(enemy: CombatUnit, _allies: Array, bm: BattleManager) -> void:
	var mod := _get_atk_mod(enemy, bm)
	bm.log_message("📘⚡ %s проводит «Урок 2: Контрольный срез» по всему отряду!" % enemy.display_name)
	for a in bm.get_all_allies_and_memosprites(true):
		if a != null and a.is_alive():
			var res: Dictionary = bm.calc_dmg(enemy, a, 0.95, 0.0, false, mod)
			bm.deal_damage(a, float(res.get("damage", 0.0)), enemy, enemy.element, bool(res.get("crit", false)))
			if a.is_alive() and not (a is Memosprite) and float(a.get_meta("shield_value", 0.0)) <= 0.0:
				var drain: float = minf(a.stats.hp - 1.0, a.stats.max_hp * 0.08)
				if drain > 0.0:
					a.stats.hp -= drain
					bm.unit_updated.emit(a)

static func _execute_final_attestation(enemy: CombatUnit, _allies: Array, bm: BattleManager) -> void:
	var living_sprites: int = 0
	for a in bm.get_all_allies_and_memosprites(true):
		if a is Memosprite and a.is_alive():
			living_sprites += 1
	var sprite_dr: float = minf(0.45, float(living_sprites) * 0.15)
	var mult: float = 1.35 * (1.0 - sprite_dr)
	if int(enemy.get_meta("tutorial_barrier_stacks", 0)) <= 0:
		mult *= 0.70
	var mod := _get_atk_mod(enemy, bm)
	bm.log_message("📘💥 %s активирует «Урок 3: Итоговая аттестация»! Духи Памяти на поле (%d) снижают урон на %.0f%%!" % [
		enemy.display_name, living_sprites, sprite_dr * 100.0
	])
	for a in bm.get_all_allies_and_memosprites(true):
		if a != null and a.is_alive():
			var res: Dictionary = bm.calc_dmg(enemy, a, mult, 0.0, false, mod)
			bm.deal_damage(a, float(res.get("damage", 0.0)), enemy, enemy.element, bool(res.get("crit", false)))
