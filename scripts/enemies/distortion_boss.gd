class_name DistortionBoss
extends RefCounted

const ID: String = "distortion_boss"
const SYNTHESIS_MAX_STACKS: int = 30
const SYNTHESIS_DR_PER_STACK: float = 0.025 # 2.5% за уровень (макс 75%)
const SYNTHESIS_SHATTER_HP_PCT: float = 0.20 # 20% от макс. ХП при 0 уровнях
const PHASE_1_SKILLS: Array[String] = ["_execute_wrong_synthesis", "_execute_texture_rift", "_execute_void_static", "_execute_reality_collapse"]
const PHASE_2_SKILLS: Array[String] = ["_execute_wrong_synthesis", "_execute_singular_shift", "_execute_static_cascade", "_execute_absolute_collapse"]
const TOTAL_SKILLS: int = 8

const BlotEnemyScript = preload("res://scripts/enemies/blot.gd")

static func create_unit(slot_idx: int = 0) -> CombatUnit:
	var unit := CombatUnit.new()
	unit.setup_from_template({
		"id": ID,
		"name": "Искажение",
		"element": CombatConstants.Element.QUANTUM,
		"path": CombatConstants.Path.NIHILITY,
		"is_ally": false,
		"is_elite": true,
		"stats": {
			"hp": 440000.0,
			"atk": 2350.0,
			"def": 1350.0,
			"spd": 104.0,
			"crit_rate": 0.12,
			"crit_dmg": 0.65,
			"effect_hit_rate": 0.35,
			"effect_res": 0.30,
		},
		"toughness": 360.0,
		"weaknesses": [
			CombatConstants.Element.IMAGINARY,
			CombatConstants.Element.LIGHTNING,
			CombatConstants.Element.PHYSICAL,
		],
	})
	unit.slot_index = slot_idx
	unit.set_meta("base_hp_original", 440000.0)
	unit.set_meta("base_atk_original", 1850.0)
	unit.set_meta("base_def_original", 1350.0)
	unit.set_meta("base_spd_original", 104.0)
	unit.set_meta("phase", 1)
	unit.set_meta("max_phases", 2)
	unit.set_meta("has_phase_2", true)
	unit.set_meta("turn_count", 0)
	unit.set_meta("turn_p2_count", 0)
	unit.set_meta("phase_2_hp", 580000.0)
	unit.set_meta("phase_2_atk", 2250.0)
	unit.set_meta("phase_2_def", 1550.0)
	unit.set_meta("is_boss", true)
	unit.set_meta("cannot_be_executed", true)
	unit.set_meta("distortion_synthesis_stacks", 0)
	unit.set_meta("distortion_synthesis_used_p1", false)
	unit.set_meta("distortion_synthesis_used_p2", false)
	unit.set_meta("distortion_breached_turns", 0)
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
		if int(a.get_meta("sicir_lead_storm_turns", 0)) > 0:
			return true
		if int(a.get_meta("marina_elysium_turns", 0)) > 0 or int(a.get_meta("marina_sk_elysium_turns", 0)) > 0:
			return true
		if int(a.get_meta("olympus_zone_turns", 0)) > 0:
			return true
		if int(a.get_meta("doceva_zone_turns", 0)) > 0:
			return true
	return false

static func get_synthesis_damage_reduction(unit: CombatUnit) -> float:
	if unit == null or unit.id != ID:
		return 0.0
	var stacks: int = clampi(int(unit.get_meta("distortion_synthesis_stacks", 0)), 0, SYNTHESIS_MAX_STACKS)
	return float(stacks) * SYNTHESIS_DR_PER_STACK

static func reduce_synthesis_stacks(boss: CombatUnit, amount: int, bm: BattleManager, source_unit: CombatUnit = null) -> void:
	if boss == null or not boss.is_alive() or boss.id != ID:
		return
	var stacks: int = int(boss.get_meta("distortion_synthesis_stacks", 0))
	if stacks <= 0:
		return
	var new_stacks: int = maxi(0, stacks - amount)
	boss.set_meta("distortion_synthesis_stacks", new_stacks)
	bm.log_message("🧬 «Неправильный синтез» %s ослаблен: %d/%d (-%.1f%% снижения урона)" % [
		boss.display_name, new_stacks, SYNTHESIS_MAX_STACKS, float(new_stacks) * 2.5
	])
	if new_stacks <= 0:
		# Щит лопается и наносит Искажению урон в размере 20% от макс. ХП
		boss.set_meta("shield_value", 0.0)
		boss.set_meta("shield_turns", 0)
		boss.set_meta("distortion_breached_turns", 2)
		boss.set_meta("distortion_vfx_event", "shatter")
		var shatter_dmg: float = boss.stats.max_hp * SYNTHESIS_SHATTER_HP_PCT
		bm.log_message("💥🧬 Щит «Неправильного синтеза» %s ЛОПАЕТСЯ! Искажение получает %d чистого урона (20%% макс. ХП), действие отложено на 25%% и получена «Разгерметизация» (+25%% входящего урона на 2 хода)!" % [
			boss.display_name, int(shatter_dmg)
		])
		var credit: CombatUnit = source_unit if (source_unit != null and source_unit.is_ally) else null
		bm.deal_damage(boss, shatter_dmg, credit, CombatConstants.Element.IMAGINARY, false, "True")
		if bm.battle_mode == "level_68":
			bm.log_message("⚡ Аномалия 68 Уровня: Взрыв синтеза восстанавливает отряду +35 ЭН и продвигает действия на +30%%!")
			for a in bm.get_all_allies_and_memosprites(true):
				if a != null and a.is_alive():
					bm.gain_energy_with_err(a, 35.0)
					a.advance_action(30.0)
			bm.action_order_changed.emit()
		elif bm.battle_mode == "level_70":
			bm.log_message("⚡ Аномалия 70 Уровня: Взрыв синтеза восстанавливает отряду +40 ЭН и +2 ОН!")
			bm.gain_skill_point()
			bm.gain_skill_point()
			for a in bm.get_all_allies_and_memosprites(true):
				if a != null and a.is_alive():
					bm.gain_energy_with_err(a, 40.0)
		if boss.is_alive():
			boss.delay_action(25.0)
			bm.action_order_changed.emit()
	bm.unit_updated.emit(boss)

static func on_debuff_applied(boss: CombatUnit, source_unit: CombatUnit, bm: BattleManager) -> void:
	if boss == null or not boss.is_alive() or boss.id != ID:
		return
	# 1. Снимает 1 уровень «Неправильного синтеза»
	reduce_synthesis_stacks(boss, 1, bm, source_unit)
	# 2. Органический резонанс с активной союзной зоной: наложение ослаблений дополнительно истощает 5 стойкости
	if boss.is_alive() and has_active_ally_zone(bm) and not boss.statuses.toughness_broken and boss.toughness > 0.0:
		boss.toughness = maxf(0.0, boss.toughness - 5.0)
		if boss.toughness <= 0.0 and source_unit != null and source_unit.is_ally:
			ToughnessSystem._trigger_break(source_unit, boss, bm)
		bm.unit_updated.emit(boss)

static func trigger_phase_2(boss: CombatUnit, bm: BattleManager) -> void:
	boss.set_meta("phase", 2)
	boss.set_meta("turn_p2_count", 0)
	boss.set_meta("distortion_synthesis_stacks", 0)
	boss.set_meta("distortion_synthesis_used_p2", false)
	boss.set_meta("distortion_breached_turns", 0)
	boss.set_meta("shield_value", 0.0)
	boss.set_meta("shield_turns", 0)
	if boss.has_meta("pending_phase_transition"):
		boss.remove_meta("pending_phase_transition")
	if boss.statuses != null:
		boss.statuses.cleanse_all()
		boss.statuses.skip_next_turn = false
		boss.statuses.toughness_broken = false

	var base_p2_hp: float = float(boss.get_meta("phase_2_hp", 580000.0))
	var p2_hp: float = bm.get_admin_scaled_hp(base_p2_hp) if bm != null else base_p2_hp
	var p2_atk: float = float(boss.get_meta("phase_2_atk", 2250.0))
	var p2_def: float = float(boss.get_meta("phase_2_def", 1550.0))
	boss.stats.max_hp = p2_hp
	boss.stats.hp = p2_hp
	boss.stats.atk = p2_atk
	boss.stats.def = p2_def
	boss.stats.spd = 110.0
	boss._base_spd = 110.0
	boss.set_meta("base_hp_original", p2_hp)
	boss.set_meta("base_atk_original", p2_atk)
	boss.set_meta("base_def_original", p2_def)
	boss.set_meta("base_spd_original", 110.0)
	boss.max_toughness = 360.0
	boss.toughness = 360.0
	boss.recalculate_action_value()
	boss.set_meta("distortion_vfx_event", "phase2")

	bm.log_message("🌀⚡ ФАЗА 2: %s искажает пространство вокруг себя! ХП восстановлено до %d, «Неправильный синтез» готов к повторной активации!" % [
		boss.display_name, int(p2_hp)
	])
	bm.unit_updated.emit(boss)
	bm.action_order_changed.emit()

static func execute_turn(enemy: CombatUnit, allies: Array, bm: BattleManager) -> void:
	var phase: int = int(enemy.get_meta("phase", 1))
	var breach_t: int = int(enemy.get_meta("distortion_breached_turns", 0))
	if breach_t > 0:
		enemy.set_meta("distortion_breached_turns", breach_t - 1)

	# Органический откат помех: если на Искажении есть DoT, перед атакой оно получает откат
	var exploded: int = bm.explode_dots(enemy, null, 0.30)
	if exploded > 0:
		bm.log_message("🩸⚡ [Резонанс сбоя] Периодические эффекты (%d) разрывают нестабильную форму %s!" % [exploded, enemy.display_name])
		if not enemy.is_alive():
			return
		reduce_synthesis_stacks(enemy, 1, bm)
		if not enemy.is_alive():
			return

	# Правило боссов (AGENTS.md §9): после длительного контроля/задержки — сильнейшее умение
	if enemy.has_heavy_cc_or_delay():
		enemy.consume_heavy_cc_or_delay()
		if phase >= 2:
			_execute_absolute_collapse(enemy, allies, bm)
		else:
			_execute_reality_collapse(enemy, allies, bm)
		return

	if phase == 1:
		var turn: int = int(enemy.get_meta("turn_count", 0)) + 1
		enemy.set_meta("turn_count", turn)
		if not bool(enemy.get_meta("distortion_synthesis_used_p1", false)):
			enemy.set_meta("distortion_synthesis_used_p1", true)
			_execute_wrong_synthesis(enemy, bm)
			return
		match turn % 3:
			0: _execute_reality_collapse(enemy, allies, bm)
			2: _execute_void_static(enemy, allies, bm)
			_: _execute_texture_rift(enemy, allies, bm)
	else:
		var turn_p2: int = int(enemy.get_meta("turn_p2_count", 0)) + 1
		enemy.set_meta("turn_p2_count", turn_p2)
		if not bool(enemy.get_meta("distortion_synthesis_used_p2", false)):
			enemy.set_meta("distortion_synthesis_used_p2", true)
			_execute_wrong_synthesis(enemy, bm)
			return
		match turn_p2 % 3:
			0: _execute_absolute_collapse(enemy, allies, bm)
			2: _execute_static_cascade(enemy, allies, bm)
			_: _execute_singular_shift(enemy, allies, bm)

static func _get_debuff_atk_penalty(enemy: CombatUnit, bm: BattleManager) -> float:
	var cnt: int = mini(8, bm.get_unit_debuff_count(enemy))
	return -float(cnt) * 0.03 # до -24% урона босса при 8 ослаблениях

static func _execute_wrong_synthesis(enemy: CombatUnit, bm: BattleManager) -> void:
	var shield_pct: float = 0.14 if (bm != null and bm.battle_mode == "level_68") else 0.18
	var shield_amt: float = enemy.stats.max_hp * shield_pct
	enemy.add_shield(shield_amt, 99, "Неправильный синтез")
	enemy.set_meta("distortion_synthesis_stacks", SYNTHESIS_MAX_STACKS)
	enemy.set_meta("distortion_vfx_event", "synthesis")
	bm.log_message("🧬🌀 %s применяет «Неправильный синтез»! Получен щит (%d) и 30 уровней снижения урона (-75%%). Каждое ослабление снимает 1 уровень!" % [
		enemy.display_name, int(shield_amt)
	])
	# Призывает до 2 Клякс рядом с собой (вознаграждает взрывные/AoE-атаки и дебаффы)
	var alive_enemies := bm.get_living_enemies().size()
	var to_summon: int = mini(2, maxi(0, 4 - alive_enemies))
	for _i in range(to_summon):
		var blot := BlotEnemyScript.create_unit(bm.enemies.size())
		bm.enemies.append(blot)
		bm.log_message("🖤 %s выделяет из себя «Кляксу»!" % enemy.display_name)
	if to_summon > 0:
		bm.enemies_reshuffled.emit()
		bm.action_order_changed.emit()
	bm.unit_updated.emit(enemy)

static func _execute_texture_rift(enemy: CombatUnit, allies: Array, bm: BattleManager) -> void:
	var target := pick_target(allies)
	if target == null:
		return
	bm.log_message("🌀 %s применяет «Разлом текстуры» по %s!" % [enemy.display_name, target.display_name])
	var res: Dictionary = bm.calc_dmg(enemy, target, 1.30, 0.0, false, _get_debuff_atk_penalty(enemy, bm))
	bm.deal_damage(target, float(res.get("damage", 0.0)), enemy, enemy.element, bool(res.get("crit", false)))
	if target.is_alive() and randf() < 0.70:
		target.delay_action(15.0)
		bm.log_message("🌀 Действие %s отложено на 15%% из-за «Рассинхрона»!" % target.display_name)
		bm.action_order_changed.emit()

static func _execute_void_static(enemy: CombatUnit, allies: Array, bm: BattleManager) -> void:
	var target := pick_target(allies)
	if target == null:
		return
	bm.log_message("🌀⚡ %s применяет «Шум пустоты» по %s и соседям!" % [enemy.display_name, target.display_name])
	var mod := _get_debuff_atk_penalty(enemy, bm)
	var res_main: Dictionary = bm.calc_dmg(enemy, target, 1.05, 0.0, false, mod)
	bm.deal_damage(target, float(res_main.get("damage", 0.0)), enemy, enemy.element, bool(res_main.get("crit", false)))
	for adj in bm.get_adjacent_allies(target):
		if adj != null and adj.is_alive():
			var res_adj: Dictionary = bm.calc_dmg(enemy, adj, 0.60, 0.0, false, mod)
			bm.deal_damage(adj, float(res_adj.get("damage", 0.0)), enemy, enemy.element, bool(res_adj.get("crit", false)))

static func _execute_reality_collapse(enemy: CombatUnit, allies: Array, bm: BattleManager) -> void:
	var syn_bonus: float = 0.25 if int(enemy.get_meta("distortion_synthesis_stacks", 0)) > 0 else 0.0
	var mod := _get_debuff_atk_penalty(enemy, bm) + syn_bonus
	bm.log_message("🌀💥 %s обрушивает «Коллапс реальности» на весь отряд!" % enemy.display_name)
	for a in bm.get_all_allies_and_memosprites(true):
		if a != null and a.is_alive():
			var res: Dictionary = bm.calc_dmg(enemy, a, 1.55, 0.0, false, mod)
			bm.deal_damage(a, float(res.get("damage", 0.0)), enemy, enemy.element, bool(res.get("crit", false)))

static func _execute_singular_shift(enemy: CombatUnit, allies: Array, bm: BattleManager) -> void:
	var target := pick_target(allies)
	if target == null:
		return
	bm.log_message("🌀⚡ %s применяет «Сингулярный сдвиг» по %s!" % [enemy.display_name, target.display_name])
	var res: Dictionary = bm.calc_dmg(enemy, target, 1.55, 0.0, false, _get_debuff_atk_penalty(enemy, bm))
	bm.deal_damage(target, float(res.get("damage", 0.0)), enemy, enemy.element, bool(res.get("crit", false)))
	if target.is_alive():
		target.delay_action(20.0)
		target.energy = maxf(0.0, target.energy - 15.0)
		bm.log_message("🌀 %s теряет 15 энергии и её действие отложено на 20%%!" % target.display_name)
		bm.action_order_changed.emit()
		bm.unit_updated.emit(target)

static func _execute_static_cascade(enemy: CombatUnit, allies: Array, bm: BattleManager) -> void:
	var target := pick_target(allies)
	if target == null:
		return
	bm.log_message("🌀💥 %s применяет «Каскад помех» по %s и соседям!" % [enemy.display_name, target.display_name])
	var mod := _get_debuff_atk_penalty(enemy, bm)
	var res_main: Dictionary = bm.calc_dmg(enemy, target, 1.25, 0.0, false, mod)
	bm.deal_damage(target, float(res_main.get("damage", 0.0)), enemy, enemy.element, bool(res_main.get("crit", false)))
	for adj in bm.get_adjacent_allies(target):
		if adj != null and adj.is_alive():
			var res_adj: Dictionary = bm.calc_dmg(enemy, adj, 0.75, 0.0, false, mod)
			bm.deal_damage(adj, float(res_adj.get("damage", 0.0)), enemy, enemy.element, bool(res_adj.get("crit", false)))

static func _execute_absolute_collapse(enemy: CombatUnit, allies: Array, bm: BattleManager) -> void:
	var syn_bonus: float = 0.25 if int(enemy.get_meta("distortion_synthesis_stacks", 0)) > 0 else 0.0
	var mod := _get_debuff_atk_penalty(enemy, bm) + syn_bonus
	bm.log_message("🌀🔥 %s активирует «Абсолютный коллапс реальности» по всему отряду!" % enemy.display_name)
	for a in bm.get_all_allies_and_memosprites(true):
		if a != null and a.is_alive():
			var res: Dictionary = bm.calc_dmg(enemy, a, 1.85, 0.0, false, mod)
			bm.deal_damage(a, float(res.get("damage", 0.0)), enemy, enemy.element, bool(res.get("crit", false)))
	if bm.skill_points > 0:
		bm.skill_points = maxi(0, bm.skill_points - 1)
		bm.skill_points_changed.emit(bm.skill_points)
		bm.log_message("🌀 «Абсолютный коллапс» поглощает 1 Очко Навыков отряда!")
