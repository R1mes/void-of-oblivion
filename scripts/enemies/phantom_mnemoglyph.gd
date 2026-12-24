class_name PhantomMnemoglyph
extends RefCounted

const ID: String = "phantom_mnemoglyph"
const ATTACK_COUNT: int = 2
const SKILLS: Array[String] = ["_execute_distortion_glyph", "_execute_void_resonance"]

static func create_unit(slot_idx: int = 0) -> CombatUnit:
	var unit := CombatUnit.new()
	unit.setup_from_template({
		"id": ID,
		"name": "Бегун-Мутант",
		"element": CombatConstants.Element.WIND,
		"path": CombatConstants.Path.NIHILITY,
		"is_ally": false,
		"is_elite": false,
		"stats": {
			"hp": 45000.0,
			"atk": 1400.0,
			"def": 650.0,
			"spd": 95.0,
			"crit_rate": 0.05,
			"crit_dmg": 0.50,
			"effect_res": 0.15,
		},
		"toughness": 60.0,
		"weaknesses": [
			CombatConstants.Element.WIND,
			CombatConstants.Element.FIRE,
			CombatConstants.Element.PHYSICAL,
		],
	})
	unit.slot_index = slot_idx
	unit.set_meta("base_hp_original", 45000.0)
	unit.set_meta("base_atk_original", 1400.0)
	unit.set_meta("base_def_original", 650.0)
	unit.set_meta("base_spd_original", 95.0)
	unit.set_meta("turn_count", 0)
	return unit

static func pick_target(allies: Array) -> CombatUnit:
	for a in allies:
		if a is CombatUnit and a.is_alive() and (a.id == "danill" or a.id == "danila"):
			if a.has_meta("danill_taunt_turns") and int(a.get_meta("danill_taunt_turns", 0)) > 0:
				return a

	var living: Array[CombatUnit] = []
	for a in allies:
		if a is CombatUnit and a.is_alive():
			if a.has_meta("untargetable") and bool(a.get_meta("untargetable", false)):
				continue
			living.append(a)

	if living.is_empty():
		for a in allies:
			if a is CombatUnit and a.is_alive():
				living.append(a)

	if living.is_empty():
		return null

	return living[randi() % living.size()]

static func _has_alive_memosprite(bm: BattleManager) -> Memosprite:
	if bm == null:
		return null
	for m in bm.memosprites:
		if m is Memosprite and m.is_alive():
			return m
	return null

static func execute_turn(enemy: CombatUnit, allies: Array, bm: BattleManager) -> void:
	var turn: int = int(enemy.get_meta("turn_count", 0)) + 1
	enemy.set_meta("turn_count", turn)

	# Чередование двух атак: нечетный ход — «Глиф искажения» (Single), четный ход — «Резонанс пустоты» (Blast)
	if turn % 2 == 0:
		_execute_void_resonance(enemy, allies, bm)
	else:
		_execute_distortion_glyph(enemy, allies, bm)

# Способность 1: Глиф искажения (Single Target, 100% СА)
static func _execute_distortion_glyph(enemy: CombatUnit, allies: Array, bm: BattleManager) -> void:
	var target := pick_target(allies)
	if target == null:
		return
	bm.log_message("📜 %s начертает «Глиф искажения» по %s!" % [enemy.display_name, target.display_name])
	var res: Dictionary = bm.calc_dmg(enemy, target, 1.00)
	bm.deal_damage(target, float(res.get("damage", 0.0)), enemy, enemy.element, bool(res.get("crit", false)))

# Способность 2: Резонанс пустоты (Blast, 70% основной / 35% смежным)
static func _execute_void_resonance(enemy: CombatUnit, allies: Array, bm: BattleManager) -> void:
	var target := pick_target(allies)
	if target == null:
		return
	bm.log_message("📜💥 %s активирует «Резонанс пустоты» по %s и смежным союзникам!" % [enemy.display_name, target.display_name])
	var res_main: Dictionary = bm.calc_dmg(enemy, target, 0.70)
	bm.deal_damage(target, float(res_main.get("damage", 0.0)), enemy, enemy.element, bool(res_main.get("crit", false)))

	var adj := bm.get_adjacent_allies(target)
	for neighbor in adj:
		if neighbor.is_alive():
			var res_adj: Dictionary = bm.calc_dmg(enemy, neighbor, 0.35)
			bm.deal_damage(neighbor, float(res_adj.get("damage", 0.0)), enemy, enemy.element, bool(res_adj.get("crit", false)))

# Реакция на атаку Духа Памяти
static func on_attacked_by_memosprite(enemy: CombatUnit, sprite: Memosprite, bm: BattleManager) -> void:
	if enemy == null or not enemy.is_alive() or bm == null:
		return
	# Диссонанс эха: дополнительно срезается 15 стойкости и продвигается владелец Духа
	if not enemy.statuses.toughness_broken and enemy.toughness > 0.0:
		enemy.toughness = maxf(0.0, enemy.toughness - 15.0)
		bm.log_message("🌀 Диссонанс эха: Дух Памяти %s разрушает структуру Мнемоглифа (-15 стойкости)!" % sprite.display_name)
		if enemy.toughness <= 0.0:
			bm.break_enemy_toughness(enemy, sprite)
		bm.unit_updated.emit(enemy)

	if sprite.owner != null and sprite.owner.is_alive():
		sprite.owner.advance_action(10.0)
		bm.log_message("  ⚡ Резонанс памяти продвигает действие %s на 10%%!" % sprite.owner.display_name)
		bm.action_order_changed.emit()

# Пробитие стойкости: взрыв ментального эха
static func on_weakness_break(enemy: CombatUnit, bm: BattleManager) -> void:
	if enemy == null or bm == null:
		return
	var sprite := _has_alive_memosprite(bm)
	if sprite != null:
		var bonus_dmg: float = enemy.stats.max_hp * 0.15
		bm.deal_damage(enemy, bonus_dmg, sprite, CombatConstants.Element.IMAGINARY, false, "Коллапс эха")
		bm.log_message("💥 Рассеивание глифа: Дух Памяти взывает к коллапсу эха! Мнемоглиф получает %d истинного урона и дарует 5 энергии отряду!" % int(bonus_dmg))
		for a in bm.allies:
			if a is CombatUnit and a.is_alive():
				a.gain_energy(5.0)
