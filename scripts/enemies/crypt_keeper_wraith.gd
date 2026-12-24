class_name CryptKeeperWraith
extends RefCounted

const ID: String = "crypt_keeper_wraith"
const ATTACK_COUNT: int = 4
const SKILLS: Array[String] = ["_execute_death_verdict", "_execute_tomb_of_silence", "_execute_funerary_toll", "_execute_crypt_shield"]

static func create_unit(slot_idx: int = 0) -> CombatUnit:
	var unit := CombatUnit.new()
	unit.setup_from_template({
		"id": ID,
		"name": "Мнемоглиф Изнанки",
		"element": CombatConstants.Element.PHYSICAL,
		"path": CombatConstants.Path.DESTRUCTION,
		"is_ally": false,
		"is_elite": true,
		"stats": {
			"hp": 180000.0,
			"atk": 2100.0,
			"def": 950.0,
			"spd": 98.0,
			"crit_rate": 0.12,
			"crit_dmg": 0.65,
			"effect_res": 0.30,
		},
		"toughness": 180.0,
		"weaknesses": [
			CombatConstants.Element.PHYSICAL,
			CombatConstants.Element.FIRE,
			CombatConstants.Element.IMAGINARY,
		],
	})
	unit.slot_index = slot_idx
	unit.set_meta("base_hp_original", 180000.0)
	unit.set_meta("base_atk_original", 2100.0)
	unit.set_meta("base_def_original", 950.0)
	unit.set_meta("base_spd_original", 98.0)
	unit.set_meta("turn_count", 0)
	unit.set_meta("crypt_armor_active", true)
	unit.set_meta("dmg_reduction", 0.30)
	return unit

static func pick_target(allies: Array, prioritize_lowest_hp: bool = false) -> CombatUnit:
	for a in allies:
		if a is CombatUnit and a.is_alive() and (a.id == "danill" or a.id == "danila"):
			if a.has_meta("danill_taunt_turns") and int(a.get_meta("danill_taunt_turns", 0)) > 0:
				return a

	if prioritize_lowest_hp:
		var min_hp: float = 99999999.0
		var weakest: CombatUnit = null
		for a in allies:
			if a is CombatUnit and a.is_alive():
				if a.has_meta("untargetable") and bool(a.get_meta("untargetable", false)):
					continue
				if a.stats.hp < min_hp:
					min_hp = a.stats.hp
					weakest = a
		if weakest != null:
			return weakest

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

static func execute_turn(enemy: CombatUnit, allies: Array, bm: BattleManager) -> void:
	var turn: int = int(enemy.get_meta("turn_count", 0)) + 1
	enemy.set_meta("turn_count", turn)

	# Восстановление панциря склепа раз в 4 хода
	if turn > 1 and turn % 4 == 0 and not bool(enemy.get_meta("crypt_armor_active", false)) and not enemy.statuses.toughness_broken:
		_execute_crypt_shield(enemy, bm)
		return

	# Ротация атак:
	# Ход 3, 6, 9... -> «Гробница безмолвия» (Single + Silence)
	# Ход 2, 5, 8... -> «Погребальный звон» (Blast + Bleed)
	# Ход 1, 4, 7... -> «Смертный приговор» (Heavy Single)
	if turn % 3 == 0:
		_execute_tomb_of_silence(enemy, allies, bm)
	elif turn % 3 == 2:
		_execute_funerary_toll(enemy, allies, bm)
	else:
		_execute_death_verdict(enemy, allies, bm)

# Способность 1: Смертный приговор (Single Target, 140% СА)
static func _execute_death_verdict(enemy: CombatUnit, allies: Array, bm: BattleManager) -> void:
	var target := pick_target(allies, true)
	if target == null:
		return
	bm.log_message("⚔💀 %s выносит «Смертный приговор» по %s!" % [enemy.display_name, target.display_name])
	var res: Dictionary = bm.calc_dmg(enemy, target, 1.40)
	bm.deal_damage(target, float(res.get("damage", 0.0)), enemy, enemy.element, bool(res.get("crit", false)))

# Способность 2: Гробница безмолвия (Single Target, 110% СА + Безмолвие на 2 хода с базовым шансом 120%)
static func _execute_tomb_of_silence(enemy: CombatUnit, allies: Array, bm: BattleManager) -> void:
	var target := pick_target(allies)
	if target == null:
		return
	bm.log_message("⚰ %s заключает %s в «Гробницу безмолвия»!" % [enemy.display_name, target.display_name])
	var res: Dictionary = bm.calc_dmg(enemy, target, 1.10)
	bm.deal_damage(target, float(res.get("damage", 0.0)), enemy, enemy.element, bool(res.get("crit", false)))

	if target.is_alive():
		var is_memosprite: bool = (target is Memosprite) or bool(target.get_meta("is_memosprite", false))
		if is_memosprite:
			bm.combat_text_spawned.emit(target, "Сопротивление контролю", Color(0.85, 0.92, 1.0), "Иммунитет", false)
			bm.log_message("  ✨ Дух Памяти %s не использует навыки Е и Q: Безмолвие рассеяно без вреда!" % target.display_name)
		else:
			var success: bool = roll_debuff(1.20, enemy, target, bm)
			if success:
				target.set_meta("silenced_turns", 2)
				bm.log_message("  🔇 %s лишен дара речи: навыки заблокированы на 2 хода (Базовый шанс 120%%)!" % target.display_name)
				bm.unit_updated.emit(target)
			else:
				bm.combat_text_spawned.emit(target, "Сопротивление контролю", Color(0.85, 0.92, 1.0), "Сопротивление", false)
				bm.log_message("  🛡 %s сопротивляется Безмолвию благодаря сопротивлению эффектам!" % target.display_name)

static func roll_debuff(base_chance: float, attacker: CombatUnit, target: CombatUnit, bm: BattleManager) -> bool:
	var ehr: float = attacker.stats.effect_hit_rate if attacker != null else 0.0
	var eff_res: float = 0.10
	if target != null:
		if target.is_ally:
			eff_res = float(target.get_meta("relic_effect_res", 0.0)) + target.statuses.effect_resist_bonus
		if target.stats and target.stats.effect_res > 0.0:
			eff_res = maxf(eff_res, target.stats.effect_res)
	var final_chance: float = base_chance * (1.0 + ehr) * (1.0 - eff_res)
	var roll: float = randf()
	var success: bool = roll < final_chance
	if bm != null:
		bm.log_message("  🎲 ШПЭ проверка: Базовый %.0f%% * (1 + ШПЭ %.0f%%) * (1 - Сопр %.0f%%) = Итог %.1f%%. Ролл: %.1f%% -> %s" % [
			base_chance * 100.0, ehr * 100.0, eff_res * 100.0, final_chance * 100.0, roll * 100.0,
			"УСПЕХ" if success else "СОПРОТИВЛЕНИЕ"
		])
	return success

# Способность 3: Погребальный звон (Blast, 90% основной / 45% смежным + Кровотечение)
static func _execute_funerary_toll(enemy: CombatUnit, allies: Array, bm: BattleManager) -> void:
	var target := pick_target(allies)
	if target == null:
		return
	bm.log_message("🔔 %s бьёт в «Погребальный колокол» по %s и смежным целям!" % [enemy.display_name, target.display_name])
	var res_main: Dictionary = bm.calc_dmg(enemy, target, 0.90)
	bm.deal_damage(target, float(res_main.get("damage", 0.0)), enemy, enemy.element, bool(res_main.get("crit", false)))

	# Кровотечение (DoT): 30% СА в начале хода
	target.set_meta("bleed_dot_val", enemy.stats.atk * 0.30)
	target.set_meta("bleed_dot_turns", 2)

	var adj := bm.get_adjacent_allies(target)
	for neighbor in adj:
		if neighbor.is_alive():
			var res_adj: Dictionary = bm.calc_dmg(enemy, neighbor, 0.45)
			bm.deal_damage(neighbor, float(res_adj.get("damage", 0.0)), enemy, enemy.element, bool(res_adj.get("crit", false)))

# Способность 4: Кристаллический панцирь склепа (Self Buff, -30% урона)
static func _execute_crypt_shield(enemy: CombatUnit, bm: BattleManager) -> void:
	enemy.set_meta("crypt_armor_active", true)
	enemy.set_meta("dmg_reduction", 0.30)
	bm.log_message("🛡 %s окружает себя «Кристаллическим панцирем склепа» (-30%% входящего урона до пробития)!" % enemy.display_name)
	bm.unit_updated.emit(enemy)

# Реакция на атаку Духа Памяти (Ментальное расщепление)
static func on_attacked_by_memosprite(enemy: CombatUnit, sprite: Memosprite, bm: BattleManager) -> void:
	if enemy == null or not enemy.is_alive() or bm == null:
		return
	# Дух Памяти разрушает панцирь и сносит дополнительно 30 стойкости
	if bool(enemy.get_meta("crypt_armor_active", false)):
		enemy.set_meta("crypt_armor_active", false)
		enemy.set_meta("dmg_reduction", 0.0)
		bm.log_message("💎💥 Дух Памяти %s раскалывает «Кристаллический панцирь» Хранителя Склепов!" % sprite.display_name)

	if not enemy.statuses.toughness_broken and enemy.toughness > 0.0:
		enemy.toughness = maxf(0.0, enemy.toughness - 30.0)
		bm.log_message("  ⚡ Ментальное расщепление: дополнительно снято 30 стойкости!" % [])
		if enemy.toughness <= 0.0:
			bm.break_enemy_toughness(enemy, sprite)
		bm.unit_updated.emit(enemy)

# Пробитие стойкости
static func on_weakness_break(enemy: CombatUnit, bm: BattleManager) -> void:
	if enemy == null or bm == null:
		return
	enemy.set_meta("crypt_armor_active", false)
	enemy.set_meta("dmg_reduction", 0.0)
	# Если пробитие было совершено или поддержано Духом Памяти — стан на ход
	for m in bm.memosprites:
		if m is Memosprite and m.is_alive():
			enemy.delay_action(100.0)
			bm.log_message("⚡🗿 Оцепенение склепа: присутствие Духа Памяти ввергает %s в глубокий стазис (действие задержано на 100%%)!" % enemy.display_name)
			bm.action_order_changed.emit()
			break
