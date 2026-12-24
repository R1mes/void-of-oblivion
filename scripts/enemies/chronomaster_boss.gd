class_name ChronomasterBoss
extends RefCounted

const ID: String = "chronomaster_boss"
const TEAM_HIGH_HP_THRESHOLD: float = 26000.0
const PHASE_1_SKILLS: Array[String] = ["_execute_tempting_gaze", "_execute_sinful_aroma", "_execute_leopard_room_skill", "_execute_mistress_of_passion"]
const PHASE_2_SKILLS: Array[String] = ["_execute_absolute_temptation", "_execute_succubus_embrace", "_execute_leopard_room_skill", "_execute_ecstasy_of_void"]
const TOTAL_SKILLS: int = 8

static func create_unit(slot_idx: int = 0) -> CombatUnit:
	var unit := CombatUnit.new()
	unit.setup_from_template({
		"id": ID,
		"name": "Наама • Воплощение похоти",
		"element": CombatConstants.Element.QUANTUM,
		"path": CombatConstants.Path.ERUDITION,
		"is_ally": false,
		"is_elite": true,
		"stats": {
			"hp": 462000.0,
			"atk": 1800.0,
			"def": 950.0,
			"spd": 102.0,
			"crit_rate": 0.15,
			"crit_dmg": 0.70,
			"effect_hit_rate": 0.35,
			"effect_res": 0.35,
		},
		"toughness": 360.0,
		"weaknesses": [
			CombatConstants.Element.QUANTUM,
			CombatConstants.Element.WIND,
			CombatConstants.Element.IMAGINARY,
		],
	})
	unit.slot_index = slot_idx
	unit.set_meta("base_hp_original", 420000.0)
	unit.set_meta("base_atk_original", 1800.0)
	unit.set_meta("base_def_original", 950.0)
	unit.set_meta("base_spd_original", 102.0)
	unit.set_meta("phase", 1)
	unit.set_meta("turn_count", 0)
	unit.set_meta("turn_p2_count", 0)
	unit.set_meta("is_charging", false)
	unit.set_meta("phase_2_hp", 550000.0)
	unit.set_meta("phase_2_atk", 2200.0)
	unit.set_meta("phase_2_def", 1100.0)
	unit.set_meta("is_boss", true)
	return unit

static func pick_target(allies: Array, prioritize_highest_atk: bool = false, prioritize_lowest_hp: bool = false, prioritize_highest_hp: bool = false) -> CombatUnit:
	for a in allies:
		if a is CombatUnit and a.is_alive() and (a.id == "danill" or a.id == "danila"):
			if a.has_meta("danill_taunt_turns") and int(a.get_meta("danill_taunt_turns", 0)) > 0:
				return a

	if prioritize_highest_hp:
		var max_h: float = -1.0
		var best_h: CombatUnit = null
		for a in allies:
			if a is CombatUnit and a.is_alive():
				if a.has_meta("untargetable") and bool(a.get_meta("untargetable", false)):
					continue
				if a.stats.max_hp > max_h:
					max_h = a.stats.max_hp
					best_h = a
		if best_h != null:
			return best_h

	if prioritize_highest_atk:
		var max_atk: float = -1.0
		var top_a: CombatUnit = null
		for a in allies:
			if a is CombatUnit and a.is_alive():
				if a.has_meta("untargetable") and bool(a.get_meta("untargetable", false)):
					continue
				if a.stats.atk > max_atk:
					max_atk = a.stats.atk
					top_a = a
		if top_a != null:
			return top_a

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
		bm.log_message("  🎲 ШПЭ проверка (Наама): Базовый %.0f%% * (1 + ШПЭ %.0f%%) * (1 - Сопр %.0f%%) = Итог %.1f%%. Ролл: %.1f%% -> %s" % [
			base_chance * 100.0, ehr * 100.0, eff_res * 100.0, final_chance * 100.0, roll * 100.0,
			"УСПЕХ" if success else "СОПРОТИВЛЕНИЕ"
		])
	return success

# Расчет суммарного макс. ХП всего отряда (Герои + Духи Памяти)
static func get_team_total_max_hp(bm: BattleManager) -> float:
	if bm == null:
		return 0.0
	var total_hp := 0.0
	for a in bm.allies:
		if a is CombatUnit and a.is_alive():
			total_hp += a.stats.max_hp
	for m in bm.memosprites:
		if m is Memosprite and m.is_alive():
			total_hp += m.stats.max_hp
	return total_hp

static func _has_alive_memosprites(bm: BattleManager) -> bool:
	if bm == null:
		return false
	for m in bm.memosprites:
		if m is Memosprite and m.is_alive():
			return true
	return false

# Проверка и применение ауры страсти от суммарного макс. ХП
static func update_entropy_aura(enemy: CombatUnit, bm: BattleManager) -> void:
	var total_hp := get_team_total_max_hp(bm)
	var has_sprites := _has_alive_memosprites(bm)

	# Команда с высоким макс. ХП (благодаря Духам Памяти или плотным героям) подавляет ауру Наамы
	if total_hp >= TEAM_HIGH_HP_THRESHOLD or has_sprites:
		enemy.set_meta("boss_dmg_reduction", -0.30)
		enemy.set_meta("entropy_overloaded", true)
		bm.log_message("⏳✨ «Поле страсти подавлено»: Суммарное ХП отряда (%.0f) и Духи Памяти превосходят Нааму! Сопротивление босса снижено на 30%%!" % [total_hp])
	else:
		enemy.set_meta("boss_dmg_reduction", 0.0)
		enemy.set_meta("entropy_overloaded", false)
		bm.log_message("⏳ «Искушение пустоты»: Суммарное ХП отряда (%.0f) невелико. Наама упивается слабостью отряда (+20%% урона)!" % [total_hp])
	bm.unit_updated.emit(enemy)

static func execute_turn(enemy: CombatUnit, allies: Array, bm: BattleManager) -> void:
	update_entropy_aura(enemy, bm)

	var phase := int(enemy.get_meta("phase", 1))
	if phase == 1:
		_execute_phase_1(enemy, allies, bm)
	else:
		_execute_phase_2(enemy, allies, bm)

# ========================================================
# ФАЗА 1 (4 Способности)
# ========================================================
static func _execute_phase_1(enemy: CombatUnit, allies: Array, bm: BattleManager) -> void:
	var turn: int = int(enemy.get_meta("turn_count", 0)) + 1
	enemy.set_meta("turn_count", turn)

	var hp_ratio: float = enemy.stats.hp / enemy.stats.max_hp
	var p1_leopard_used: bool = bool(enemy.get_meta("p1_leopard_used", false))
	var was_delayed: bool = enemy.consume_heavy_cc_or_delay()

	# Активация Леопардовой комнаты:
	# 1. При выходе из долгого контроля/задержек действия
	# 2. Гарантированно на 2-й ход
	# 3. Либо при падении ХП ниже 75%, если еще не использовалась в Фазе 1
	# 4. Либо циклически каждые 3 хода (Ход 2, 5, 8...)
	var should_leopard := false
	if was_delayed:
		bm.log_message("⚡💋 НААМА ВЫХОДИТ ИЗ ЗАДЕРЖКИ! Проведя время в контроле, босс немедленно обрушивает свои сильнейшие чары!")
		if not p1_leopard_used:
			should_leopard = true
		else:
			_execute_mistress_of_passion(enemy, allies, bm)
			return
	elif not p1_leopard_used and hp_ratio < 0.75:
		should_leopard = true
	elif turn == 2 or (turn > 2 and (turn - 2) % 3 == 0):
		should_leopard = true

	if should_leopard:
		enemy.set_meta("p1_leopard_used", true)
		_execute_leopard_room_skill(enemy, allies, bm)
	elif turn % 3 == 0:
		_execute_mistress_of_passion(enemy, allies, bm)
	elif turn % 3 == 1:
		_execute_tempting_gaze(enemy, allies, bm)
	else:
		_execute_sinful_aroma(enemy, allies, bm)

# 1. Искушающий взор (Single Target, 110% СА + шанс Очарования)
static func _execute_tempting_gaze(enemy: CombatUnit, allies: Array, bm: BattleManager) -> void:
	var target := pick_target(allies, true)
	if target == null:
		return
	bm.log_message("💋👁 %s обращает «Искушающий взор» на %s!" % [enemy.display_name, target.display_name])
	var mult: float = 1.10
	if target.has_meta("charmed_by_naama") and bool(target.get_meta("charmed_by_naama", false)):
		mult *= 1.30 # +30% урона по очарованным
	var res: Dictionary = bm.calc_dmg(enemy, target, mult)
	bm.deal_damage(target, float(res.get("damage", 0.0)), enemy, enemy.element, bool(res.get("crit", false)))

	if target.is_alive():
		var charmed := roll_debuff(1.0, enemy, target, bm)
		if charmed:
			target.statuses.skip_next_turn = true
			target.statuses.skip_next_turn_source = "Очарование"
			target.set_meta("charmed_by_naama", true)
			bm.log_message("  💘 %s очарован Наамой: пропускает следующий ход и получает на 30%% больше урона от неё!" % target.display_name)
			bm.unit_updated.emit(target)
		else:
			bm.combat_text_spawned.emit(target, "Сопротивление контролю", Color(0.85, 0.92, 1.0), "Сопротивление", false)
			bm.log_message("  🛡 %s противится чарам Наамы благодаря сопротивлению эффектам!" % target.display_name)

# 2. Аромат греха (Blast, 80% основной / 40% смежным + снижает эффект-рез на 20%)
static func _execute_sinful_aroma(enemy: CombatUnit, allies: Array, bm: BattleManager) -> void:
	var target := pick_target(allies)
	if target == null:
		return
	bm.log_message("🌹💨 %s распыляет дурманящий «Аромат греха» по %s и смежным союзникам!" % [enemy.display_name, target.display_name])
	var res_main: Dictionary = bm.calc_dmg(enemy, target, 0.80)
	bm.deal_damage(target, float(res_main.get("damage", 0.0)), enemy, enemy.element, bool(res_main.get("crit", false)))

	# Дебафф -20% Effect RES
	target.set_meta("relic_effect_res", float(target.get_meta("relic_effect_res", 0.0)) - 0.20)
	bm.log_message("  📉 %s одурманен: сопротивление эффектам снижено на 20%%!" % target.display_name)

	var adj := bm.get_adjacent_allies(target)
	for neighbor in adj:
		if neighbor.is_alive():
			var res_adj: Dictionary = bm.calc_dmg(enemy, neighbor, 0.40)
			bm.deal_damage(neighbor, float(res_adj.get("damage", 0.0)), enemy, enemy.element, bool(res_adj.get("crit", false)))
			neighbor.set_meta("relic_effect_res", float(neighbor.get_meta("relic_effect_res", 0.0)) - 0.20)

# 3. Леопардовая комната (Уникальная механика свидания и поцелуев)
static func _execute_leopard_room_skill(enemy: CombatUnit, allies: Array, bm: BattleManager) -> void:
	bm.log_message("🐆💋 %s приглашает в «Леопардовую комнату»! Поле боя замирает для сладкого искушения!" % enemy.display_name)

	# Если UI активен и поддерживает интерактивную Леопардовую комнату: игрок сам выбирает цель
	if bm.has_meta("battle_scene"):
		var scene = bm.get_meta("battle_scene")
		if scene != null and scene.has_method("start_leopard_room"):
			scene.start_leopard_room(enemy, null)
			return

	var target := pick_target(allies, false, false, true) # Приоритет персонажу с наибольшим макс. ХП
	if target == null:
		return

	# Headless-симуляция (для тестов или фонового выполнения)
	execute_leopard_room_simulation(enemy, target, bm)

static func calc_leopard_kiss_damage(spent_hp: float, enemy: CombatUnit) -> float:
	if spent_hp <= 0.0:
		return 0.0
	var raw_dmg: float = spent_hp * 4.0 # 400% от реально потраченного ХП (12 000 за полный поцелуй на 3 000 ХП)
	if enemy != null and enemy.stats != null and enemy.stats.max_hp > 0.0:
		return minf(raw_dmg, enemy.stats.max_hp * 0.04) # Не более 4% от макс. ХП босса за 1 поцелуй
	return raw_dmg

# Симуляция Леопардовой комнаты
static func execute_leopard_room_simulation(enemy: CombatUnit, target: CombatUnit, bm: BattleManager) -> int:
	var kisses: int = 0

	while kisses < 10 and target.stats.hp > 1.0:
		kisses += 1
		# Тратит 3,000 ХП (не опускаясь ниже 1)
		var spent_hp: float = minf(3000.0, target.stats.hp - 1.0)
		target.stats.hp = maxf(1.0, target.stats.hp - spent_hp)
		target.hp_changed.emit(target)

		# Наносит чистый урон Нааме (400% от потраченного ХП, кап 4% макс. ХП босса за удар)
		var damage_per_kiss: float = calc_leopard_kiss_damage(spent_hp, enemy)
		enemy.apply_damage(damage_per_kiss)
		bm.log_message("  💋 Поцелуй %d/10: %s жертвует %d ХП и наносит Нааме %d чистого урона (400%% от потраченного ХП)!" % [
			kisses, target.display_name, int(spent_hp), int(damage_per_kiss)
		])

		if target.stats.hp <= 1.0:
			bm.log_message("  💔 У %s осталась 1 ед. ХП! Союзник покидает «Леопардовую комнату»!" % target.display_name)
			break

	# За каждый поцелуй скорость отряда повышается на 8% на 3 хода
	if kisses > 0:
		var spd_bonus: float = float(kisses) * 0.08
		for a in bm.get_all_allies_and_memosprites(true):
			if a is CombatUnit and a.is_alive():
				a.add_speed_modifier(spd_bonus, 0.0)
				a.set_meta("leopard_speed_turns", 3)
				a.set_meta("leopard_speed_bonus", spd_bonus)
		bm.log_message("⚡🐆 «Леопардовая комната» завершена: совершено %d поцелуев! Скорость всех союзников повышена на +%d%% на 3 хода!" % [
			kisses, int(spd_bonus * 100.0)
		])
		bm.action_order_changed.emit()

	return kisses

# 4. Владычица страсти (AoE, 75% СА всем + шанс очаровать каждого)
static func _execute_mistress_of_passion(enemy: CombatUnit, allies: Array, bm: BattleManager) -> void:
	bm.log_message("💋🌌 %s простирает объятия похоти: «Владычица страсти» по всему отряду!" % enemy.display_name)
	for a in allies:
		if a is CombatUnit and a.is_alive():
			var mult: float = 0.75
			if a.has_meta("charmed_by_naama") and bool(a.get_meta("charmed_by_naama", false)):
				mult *= 1.30
			var res: Dictionary = bm.calc_dmg(enemy, a, mult)
			bm.deal_damage(a, float(res.get("damage", 0.0)), enemy, enemy.element, bool(res.get("crit", false)))

			var charmed := roll_debuff(0.60, enemy, a, bm)
			if charmed:
				a.statuses.skip_next_turn = true
				a.statuses.skip_next_turn_source = "Очарование"
				a.set_meta("charmed_by_naama", true)
				bm.log_message("  💘 %s очарован!" % a.display_name)
				bm.unit_updated.emit(a)
			else:
				bm.combat_text_spawned.emit(a, "Сопротивление контролю", Color(0.85, 0.92, 1.0), "Сопротивление", false)
				bm.log_message("  🛡 %s противится чарам Наамы благодаря сопротивлению эффектам!" % a.display_name)

# ========================================================
# ПЕРЕХОД ВО 2-Ю ФАЗУ
# ========================================================
static func start_phase_2(enemy: CombatUnit, bm: BattleManager) -> void:
	enemy.set_meta("phase", 2)
	var p2_hp: float = bm.get_admin_scaled_hp(float(enemy.get_meta("phase_2_hp", 550000.0)))
	var p2_atk: float = float(enemy.get_meta("phase_2_atk", 2200.0))
	var p2_def: float = float(enemy.get_meta("phase_2_def", 1100.0))

	enemy.stats.max_hp = p2_hp
	enemy.stats.hp = p2_hp
	enemy.set_meta("base_hp_original", p2_hp)
	enemy.stats.atk = p2_atk
	enemy.set_meta("base_atk_original", p2_atk)
	enemy.stats.def = p2_def
	enemy.set_meta("base_def_original", p2_def)
	enemy.stats.spd = 108.0
	enemy.set_meta("base_spd_original", 108.0)
	enemy.statuses.toughness_broken = false
	enemy.max_toughness = 420.0
	enemy.toughness = 420.0
	enemy.set_meta("turn_p2_count", 0)
	enemy.set_meta("is_charging", false)

	bm.log_message("💋👑 НААМА ОБНАЖАЕТ СВОЮ ИСТИННУЮ СУЩНОСТЬ! Фаза 2: Абсолютное Воплощение Похоти (%d ХП, Стойкость: 420)!" % int(p2_hp))
	update_entropy_aura(enemy, bm)
	bm.unit_updated.emit(enemy)

# ========================================================
# ФАЗА 2 (4 Способности)
# ========================================================
static func _execute_phase_2(enemy: CombatUnit, allies: Array, bm: BattleManager) -> void:
	var turn: int = int(enemy.get_meta("turn_p2_count", 0)) + 1
	enemy.set_meta("turn_p2_count", turn)

	var hp_ratio: float = enemy.stats.hp / enemy.stats.max_hp
	var p2_leopard_used: bool = bool(enemy.get_meta("p2_leopard_used", false))
	var was_delayed: bool = enemy.consume_heavy_cc_or_delay()

	# Ротация Фазы 2:
	# Леопардовая комната активируется:
	# 1. При выходе из долгого контроля/задержек действия
	# 2. Гарантированно на 2-й ход
	# 3. Либо при падении ХП ниже 75%, если еще не использовалась в Фазе 2
	# 4. Либо циклически каждые 3 хода (Ход 2, 5, 8...)
	var should_leopard := false
	if was_delayed:
		bm.log_message("⚡💋 НААМА ВЫХОДИТ ИЗ ЗАДЕРЖКИ! Разорвав оковы контроля, Воплощение похоти немедленно пускает в ход высшие способности!")
		if not p2_leopard_used:
			should_leopard = true
		else:
			_execute_ecstasy_of_void(enemy, allies, bm)
			return
	elif not p2_leopard_used and hp_ratio < 0.75:
		should_leopard = true
	elif turn == 2 or (turn > 2 and (turn - 2) % 3 == 0):
		should_leopard = true

	if should_leopard:
		enemy.set_meta("p2_leopard_used", true)
		_execute_leopard_room_skill(enemy, allies, bm)
	elif turn % 4 == 0:
		_execute_ecstasy_of_void(enemy, allies, bm)
	elif turn % 4 == 2:
		_execute_succubus_embrace(enemy, allies, bm)
	else:
		_execute_absolute_temptation(enemy, allies, bm)

# 5. Абсолютное искушение (Single Target, 130% СА + 40% бонус по очарованным)
static func _execute_absolute_temptation(enemy: CombatUnit, allies: Array, bm: BattleManager) -> void:
	var target := pick_target(allies, false, true)
	if target == null:
		return
	bm.log_message("💋🗡 %s наносит сокрушительный удар «Абсолютного искушения» по %s!" % [enemy.display_name, target.display_name])
	var mult: float = 1.30
	if target.has_meta("charmed_by_naama") and bool(target.get_meta("charmed_by_naama", false)):
		mult += 0.40
		bm.log_message("  💘 Бонус по очарованной цели: урон увеличен на +40%%!")

	var res: Dictionary = bm.calc_dmg(enemy, target, mult)
	bm.deal_damage(target, float(res.get("damage", 0.0)), enemy, enemy.element, bool(res.get("crit", false)))

	if target.is_alive():
		var charmed := roll_debuff(1.10, enemy, target, bm)
		if charmed:
			target.statuses.skip_next_turn = true
			target.statuses.skip_next_turn_source = "Очарование"
			target.set_meta("charmed_by_naama", true)
			bm.log_message("  💘 %s вновь пленён чарами Наамы!" % target.display_name)
			bm.unit_updated.emit(target)
		else:
			bm.combat_text_spawned.emit(target, "Сопротивление контролю", Color(0.85, 0.92, 1.0), "Сопротивление", false)
			bm.log_message("  🛡 %s противится чарам Наамы благодаря сопротивлению эффектам!" % target.display_name)

# 6. Объятия суккуба (Blast, 95% основной / 45% смежным + кража 5% ХП)
static func _execute_succubus_embrace(enemy: CombatUnit, allies: Array, bm: BattleManager) -> void:
	var target := pick_target(allies)
	if target == null:
		return
	bm.log_message("💋🩸 %s заключает %s в смертоносные «Объятия суккуба»!" % [enemy.display_name, target.display_name])
	var res_main: Dictionary = bm.calc_dmg(enemy, target, 0.95)
	var dmg: float = float(res_main.get("damage", 0.0))
	bm.deal_damage(target, dmg, enemy, enemy.element, bool(res_main.get("crit", false)))

	# Вампиризм: Наама лечится на 50% от нанесенного урона
	var heal_val: float = dmg * 0.50
	enemy.stats.hp = minf(enemy.stats.max_hp, enemy.stats.hp + heal_val)
	bm.log_message("  💖 Наама поглощает жизненные соки: восстановлено +%d ХП!" % int(heal_val))

	var adj := bm.get_adjacent_allies(target)
	for neighbor in adj:
		if neighbor.is_alive():
			var res_adj: Dictionary = bm.calc_dmg(enemy, neighbor, 0.45)
			bm.deal_damage(neighbor, float(res_adj.get("damage", 0.0)), enemy, enemy.element, bool(res_adj.get("crit", false)))

# 7. Экстаз небытия (Ultimate AoE, 120% СА)
static func _execute_ecstasy_of_void(enemy: CombatUnit, allies: Array, bm: BattleManager) -> void:
	var is_overloaded := bool(enemy.get_meta("entropy_overloaded", false))
	var mult: float = 0.85 if is_overloaded else 1.20

	bm.log_message("💥💋 ВСПЛЕСК НЕИСТОВСТВА: %s высвобождает «Экстаз небытия» по всему отряду!" % enemy.display_name)
	for a in allies:
		if a is CombatUnit and a.is_alive():
			var res: Dictionary = bm.calc_dmg(enemy, a, mult)
			var dmg: float = float(res.get("damage", 0.0))

			# Духи Памяти перехватывают 40% урона
			if _has_alive_memosprites(bm):
				dmg *= 0.60

			bm.deal_damage(a, dmg, enemy, enemy.element, bool(res.get("crit", false)))
