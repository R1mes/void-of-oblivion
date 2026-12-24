# scripts/characters/rimes_admin.gd
class_name RimesAdminAbilities
extends RefCounted

const ID: String = "rimes_admin"
const COPY_ID: String = "backup_copy_memosprite"
const MAX_ENERGY: float = 140.0
const E_UNLOCK_VECTORS: int = 55

# -----------------------------------------------------------------------------
# СОЗДАНИЕ И ИНИЦИАЛИЗАЦИЯ
# -----------------------------------------------------------------------------
static func create_unit(eidolon: int = 0) -> CombatUnit:
	var unit := CombatUnit.new()
	unit.setup_from_template({
		"id": ID,
		"name": "Раймс • Права администратора",
		"element": CombatConstants.Element.IMAGINARY,
		"path": CombatConstants.Path.REMEMBRANCE,
		"is_ally": true,
		"eidolon": eidolon,
		"max_energy": MAX_ENERGY,
		"stats": {
			"hp": 4100.0,
			"atk": 700.0,
			"def": 780.0,
			"spd": 106.0,
			"crit_rate": 0.05,
			"crit_dmg": 0.50,
			"effect_hit_rate": 0.0,
			"effect_res": 0.0,
			"break_effect": 0.0,
			"weakness_efficiency": 0.0,
			"damage_bonus": 0.0,
		},
	})
	unit.max_energy = MAX_ENERGY
	unit.energy = 0.0
	unit.set_meta("faction_console_member", true)
	unit.set_meta("rimes_admin_e_unlocked", false)
	unit.set_meta("rimes_backup_reserve", 0.0)
	unit.set_meta("rimes_admin_trace2_applied", false)
	return unit

static func apply_traces(unit: CombatUnit, bm: BattleManager) -> void:
	if unit == null:
		return
	unit.set_meta("faction_console_member", true)
	if not unit.has_meta("rimes_admin_e_unlocked"):
		unit.set_meta("rimes_admin_e_unlocked", false)
	if not unit.has_meta("rimes_backup_reserve"):
		unit.set_meta("rimes_backup_reserve", 0.0)
	# След 2: Если в отряде 2+ персонажа Консоли, в начале боя +5 Векторов
	if bm != null and not bool(unit.get_meta("rimes_admin_trace2_applied", false)):
		var console_count: int = 0
		for a in bm.allies:
			if a != null and a.is_ally and not (a is Memosprite):
				if FactionSystem.FACTIONS.has("console") and a.id in FactionSystem.FACTIONS["console"].members:
					console_count += 1
		if console_count >= 2:
			unit.set_meta("rimes_admin_trace2_applied", true)
			bm.add_console_vectors(5)
			bm.log_message("💾 След 2 Раймса ПА: в отряде 2+ героя Консоли — восстановлено +5 Векторов!")

# -----------------------------------------------------------------------------
# ХЕЛПЕРЫ
# -----------------------------------------------------------------------------
static func get_rimes_admin_unit(bm: BattleManager) -> CombatUnit:
	if bm == null:
		return null
	for a in bm.allies:
		if a != null and a.id == ID:
			return a
	return null

static func get_backup_copy(bm: BattleManager, owner: CombatUnit = null) -> Memosprite:
	if bm == null:
		return null
	var r := owner if owner != null else get_rimes_admin_unit(bm)
	if r != null and r.has_meta("backup_copy_ref"):
		var ref = r.get_meta("backup_copy_ref")
		if ref is Memosprite and is_instance_valid(ref):
			return ref
	for sp in bm.memosprites:
		if sp != null and is_instance_valid(sp) and sp.id == COPY_ID:
			return sp
	return null

static func is_backup_copy_alive(bm: BattleManager) -> bool:
	var c := get_backup_copy(bm)
	return c != null and c.is_alive()

static func is_e_unlocked(unit: CombatUnit, bm: BattleManager = null) -> bool:
	if unit == null:
		return false
	if bool(unit.get_meta("rimes_admin_e_unlocked", false)):
		return true
	if bm != null and bm.get_console_vectors() >= E_UNLOCK_VECTORS:
		unit.set_meta("rimes_admin_e_unlocked", true)
		return true
	return false

static func create_backup_copy_definition(template_ally: CombatUnit, rimes: CombatUnit) -> MemospriteDefinition:
	var def := MemospriteDefinition.new()
	def.id = COPY_ID
	def.display_name = "Резервная копия"
	def.element = template_ally.element if template_ally != null else CombatConstants.Element.IMAGINARY
	def.path = CombatConstants.Path.REMEMBRANCE

	# Фикс: ХП = 85% (E1: 90%) от оригинала; СКР = 0, СА = 0, ЗАЩ = 0
	var hp_ratio: float = 0.90 if (rimes != null and rimes.eidolon >= 1) else 0.85
	def.hp_mode = MemospriteDefinition.HpMode.FIXED
	def.fixed_hp = maxf(1.0, (template_ally.stats.max_hp if template_ally != null else 3000.0) * hp_ratio)
	def.speed_mode = MemospriteDefinition.SpeedMode.ZERO
	def.base_speed = 0.0

	def.inherits_attack = false
	def.inherits_defense = false
	def.inherits_crit_rate = false
	def.inherits_crit_damage = false
	def.inherits_break_effect = false
	def.inherits_damage_bonus = false
	def.inherits_effect_res = false
	def.inherits_effect_hit_rate = false
	def.inherits_speed = false
	def.inherits_hp = false
	def.can_receive_debuffs = true
	def.charge_enabled = false
	def.skill_name = "Нет навыков"
	def.talent_name = "Резервная копия"
	return def

static func _calc_and_deal_scaled_damage(
	attacker: CombatUnit,
	target: CombatUnit,
	base_amount: float,
	bm: BattleManager,
	is_binary: bool,
	tag: String
) -> float:
	if attacker == null or target == null or not target.is_alive() or base_amount <= 0.0 or bm == null:
		return 0.0
	var saved_atk: float = attacker.stats.atk
	var saved_binary: bool = attacker.has_meta("is_binary_attack")
	attacker.stats.atk = base_amount
	if is_binary:
		attacker.set_meta("is_binary_attack", true)
	var res: Dictionary = bm.calc_dmg(attacker, target, 1.0, 0.0, false, 0.0, 0.0, false, true, tag)
	attacker.stats.atk = saved_atk
	if is_binary and not saved_binary:
		attacker.remove_meta("is_binary_attack")
	return bm.deal_damage(target, float(res.get("damage", 0.0)), attacker, CombatConstants.Element.IMAGINARY, bool(res.get("crit", false)), tag)

# -----------------------------------------------------------------------------
# СПОСОБНОСТИ
# -----------------------------------------------------------------------------

# 1. Базовая атака: 50% макс. ХП мнимым уроном + 2 Вектора
static func execute_basic_attack(attacker: CombatUnit, target: CombatUnit, bm: BattleManager) -> void:
	if attacker == null or target == null or not target.is_alive() or bm == null:
		return
	_calc_and_deal_scaled_damage(attacker, target, attacker.stats.max_hp * 0.50, bm, false, "Basic")
	ToughnessSystem.apply_weakness_hit(attacker, target, bm, 1.0)
	bm.add_console_vectors(2)
	bm.gain_skill_point()
	bm.gain_energy_with_err(attacker, 20.0)
	bm.log_message("💠 Раймс ПА использует Базовую атаку (50%% макс. ХП) и восстанавливает +2 Вектора!")
	bm.unit_updated.emit(attacker)

# 2. Навык Q - 20% от макс. ХП (без ОН): 90% макс. ХП Бинарным уроном + Резерв (100%) + Блок-сбой (+18% Бинарного, 2 х.) + 5 Векторов (E2: -15% ЗАЩ)
static func execute_skill_q(attacker: CombatUnit, target: CombatUnit, bm: BattleManager) -> void:
	if attacker == null or bm == null:
		return
	var cost: float = attacker.stats.max_hp * 0.20
	var before: float = attacker.stats.hp
	var new_hp: float = maxf(1.0, before - cost)
	var spent: float = maxf(0.0, before - new_hp)
	if spent > 0.0:
		attacker.stats.hp = new_hp
		attacker.hp_changed.emit(attacker)
		bm.combat_text_spawned.emit(attacker, "-%d" % int(spent), Color(0.95, 0.78, 0.25), "", false)
		bm.unit_updated.emit(attacker)

	var main_target: CombatUnit = target
	if main_target == null or not main_target.is_alive():
		var living := bm.get_living_enemies()
		if not living.is_empty():
			main_target = living[0]

	var reserve: float = float(attacker.get_meta("rimes_backup_reserve", 0.0))
	attacker.set_meta("rimes_backup_reserve", 0.0)

	if main_target != null and main_target.is_alive():
		var total_dmg: float = attacker.stats.max_hp * 0.90 + reserve
		_calc_and_deal_scaled_damage(attacker, main_target, total_dmg, bm, true, "Binary")
		ToughnessSystem.apply_weakness_hit(attacker, main_target, bm, 1.0)
		main_target.set_meta("rimes_block_fault_turns", 2)
		main_target.set_meta("rimes_block_fault_skip_tick", true)
		if attacker.eidolon >= 2:
			bm.apply_def_reduction(main_target, "Раймс ПА [E2] (Навык Q)", 0.15, 2)
		bm.unit_updated.emit(main_target)

	bm.add_console_vectors(5)
	bm.gain_energy_with_err(attacker, 30.0)
	bm.log_message("💾 Навык Q Раймса ПА: расход 20%% ХП, «Блок-сбой» (+36%% Бинарного урона), +5 Векторов%s!" % [(" (+Резерв %d)" % int(reserve)) if reserve > 0.0 else ""])
	bm.unit_updated.emit(attacker)

# 3. Навык E - 1 SP [Призыв] (от 55 Векторов)
static func execute_skill_e(attacker: CombatUnit, target_ally: CombatUnit, bm: BattleManager) -> void:
	if attacker == null or bm == null:
		return
	var existing := get_backup_copy(bm, attacker)
	if existing != null and existing.is_alive():
		var heal_amt: float = existing.stats.max_hp * 0.35
		bm.heal_unit(existing, heal_amt)
		bm.add_console_vectors(5)
		bm.log_message("💾 Навык E Раймса ПА: «Резервная копия» восстановлена на %d ХП (+5 Векторов)!" % int(heal_amt))
	else:
		var template_ally: CombatUnit = target_ally
		if template_ally == null or not template_ally.is_alive() or not template_ally.is_ally or (template_ally is Memosprite) or template_ally == attacker:
			template_ally = null
			for a in bm.allies:
				if a != null and a.is_alive() and a != attacker and not (a is Memosprite):
					template_ally = a
					break
		if template_ally == null:
			bm.log_message("⚠ Навык E Раймса ПА: нет другого живого союзника для создания Резервной копии.")
			bm.unit_updated.emit(attacker)
			return
		var def := create_backup_copy_definition(template_ally, attacker)
		var copy := MemospriteSystem.summon(attacker, def, bm)
		if copy != null:
			# Фиксируем характеристики строго на 0 (СА, СКР, ЗАЩ) и помечаем как копию без хода
			copy.stats.atk = 0.0
			copy.stats.def = 0.0
			copy.stats.spd = 0.0
			copy.action_value = 999999.0
			copy.set_meta("is_backup_copy", true)
			copy.set_meta("backup_copy_original_id", template_ally.id)
			copy.set_meta("backup_copy_original_ref", template_ally)
			copy.set_meta("hide_from_action_order", true)
			attacker.set_meta("backup_copy_ref", copy)
			bm.log_message("💾 Навык E Раймса ПА: призвана «Резервная копия» (оригинал: %s, макс. ХП: %d)!" % [template_ally.display_name, int(copy.stats.max_hp)])
	bm.gain_energy_with_err(attacker, 30.0)
	bm.unit_updated.emit(attacker)

# 4. Сверхспособность (140 ЭН): +15% макс. ХП и +40% Бинарного урона выбранному союзнику и его духу памяти на 2 х. + 8 Векторов (+30% хил копии)
static func execute_ultimate(attacker: CombatUnit, target_ally: CombatUnit, bm: BattleManager) -> void:
	if attacker == null or bm == null:
		return
	var chosen: CombatUnit = target_ally
	if chosen == null or not chosen.is_alive() or not chosen.is_ally or (chosen is Memosprite):
		chosen = attacker
		for a in bm.allies:
			if a != null and a.is_alive() and a != attacker:
				chosen = a
				break

	var targets_to_buff: Array[CombatUnit] = [chosen]
	for sp in bm.memosprites:
		if sp != null and sp.is_alive() and sp.owner == chosen:
			targets_to_buff.append(sp)

	for u in targets_to_buff:
		if not bool(u.get_meta("rimes_admin_ult_hp_active", false)):
			var bonus_hp: float = u.stats.max_hp * 0.15
			u.set_meta("rimes_admin_ult_hp_amount", bonus_hp)
			u.set_meta("rimes_admin_ult_hp_active", true)
			u.stats.max_hp += bonus_hp
			u.stats.hp += bonus_hp
		u.set_meta("rimes_admin_ult_hp_turns", 2)
		u.set_meta("rimes_admin_ult_hp_skip_tick", true)
		u.set_meta("rimes_admin_ult_binary_turns", 2)
		u.set_meta("rimes_admin_ult_binary_skip_tick", true)
		bm.unit_updated.emit(u)

	var copy := get_backup_copy(bm, attacker)
	if copy != null and copy.is_alive():
		bm.heal_unit(copy, copy.stats.max_hp * 0.30)

	bm.add_console_vectors(8)
	bm.log_message("✨ УЛЬТ РАЙМСА ПА: макс. ХП %s (и его духа) +15%% и Бинарный урон +40%% на 2 хода, +8 Векторов!" % chosen.display_name)
	bm.unit_updated.emit(attacker)

# 5. Техника (Поддержка): +10% СКР и +12% Бинарного урона всем союзникам на 2 хода
static func execute_technique(attacker: CombatUnit, bm: BattleManager) -> void:
	if attacker == null or bm == null:
		return
	for u in bm.get_all_allies_and_memosprites(true):
		if not bool(u.get_meta("rimes_admin_tech_active", false)):
			u.add_speed_modifier(0.10, 0.0)
			u.set_meta("rimes_admin_tech_active", true)
		u.set_meta("rimes_admin_tech_turns", 2)
		u.set_meta("rimes_admin_tech_skip_tick", false)
		bm.unit_updated.emit(u)
	bm.action_order_changed.emit()
	bm.log_message("💾 Техника Раймса ПА: +10%% СКР и +12%% Бинарного урона команде на 2 хода!")

# -----------------------------------------------------------------------------
# ТАЛАНТ, СЛЕДЫ, ЭЙДОЛОНЫ И ХУКИ В BATTLEMANAGER
# -----------------------------------------------------------------------------

# Когда Резервная копия получает урон или расходует ХП: 40% записывается в Резерв
static func on_backup_copy_hp_lost(copy: CombatUnit, amount: float, bm: BattleManager) -> void:
	if copy == null or copy.id != COPY_ID or amount <= 0.0 or bm == null:
		return
	var r := get_rimes_admin_unit(bm)
	if r == null or not r.is_alive():
		return
	var cur: float = float(r.get_meta("rimes_backup_reserve", 0.0)) + amount * 0.40
	r.set_meta("rimes_backup_reserve", cur)
	bm.unit_updated.emit(r)

# Когда умирает Резервная копия (E6: +15% макс. ХП копии хил всем + +10% Бинарного урона на 2 х.)
static func on_backup_copy_died(copy: CombatUnit, bm: BattleManager) -> void:
	if copy == null or bm == null:
		return
	if bool(bm.get_meta("rimes_copy_e6_guard", false)):
		return
	var r := get_rimes_admin_unit(bm)
	if r != null and r.eidolon >= 6:
		bm.set_meta("rimes_copy_e6_guard", true)
		var heal_amt: float = copy.stats.max_hp * 0.15
		for u in bm.get_all_allies_and_memosprites(true):
			bm.heal_unit(u, heal_amt)
			u.set_meta("rimes_admin_e6_binary_turns", 2)
			u.set_meta("rimes_admin_e6_binary_skip_tick", true)
		bm.log_message("✨ E6 Раймса ПА: гибель Резервной копии исцелила всех на %d ХП и дала +10%% Бинарного урона на 2 хода!" % int(heal_amt))
		bm.remove_meta("rimes_copy_e6_guard")

# Если погибает Оригинал Резервной копии -> копия тратит 100% ХП и погибает, Оригинал возрождается с 40% макс. ХП
static func try_save_original(target: CombatUnit, bm: BattleManager) -> bool:
	if target == null or not target.is_ally or (target is Memosprite) or bm == null:
		return false
	var copy := get_backup_copy(bm)
	if copy == null or not copy.is_alive():
		return false
	var orig_ref = copy.get_meta("backup_copy_original_ref", null)
	if orig_ref != target:
		return false
	on_backup_copy_hp_lost(copy, copy.stats.hp, bm)
	copy.stats.hp = 0.0
	MemospriteSystem.defeat(copy, bm)
	target.stats.hp = target.stats.max_hp * 0.40
	target.hp_changed.emit(target)
	var r := get_rimes_admin_unit(bm)
	if r != null and r.eidolon >= 4:
		bm.add_console_vectors(5)
		bm.log_message("✨ E4 Раймса ПА: воскрешение через Резервную копию дало +5 Векторов!")
	bm.log_message("💾 РЕЗЕРВНАЯ КОПИЯ: поглощена для возрождения %s с 40%% макс. ХП!" % target.display_name)
	on_backup_copy_died(copy, bm)
	bm.unit_updated.emit(target)
	return true

# След 3: Пока копия активна, входящее исцеление владельца копии +15%
static func get_incoming_heal_multiplier(target: CombatUnit, bm: BattleManager) -> float:
	if target == null or bm == null:
		return 1.0
	var copy := get_backup_copy(bm)
	if copy != null and copy.is_alive() and copy.get_meta("backup_copy_original_ref", null) == target:
		return 1.15
	return 1.0

# Бонус Бинарного урона команды (Техника +12%, E6 +10%) и Талант (+20% за каждого Хранителя небес, макс +40%)
static func get_team_binary_dmg_bonus(attacker: CombatUnit) -> float:
	if attacker == null:
		return 0.0
	var b: float = 0.0
	if int(attacker.get_meta("rimes_admin_tech_turns", 0)) > 0:
		b += 0.12
	if int(attacker.get_meta("rimes_admin_e6_binary_turns", 0)) > 0:
		b += 0.10
	if int(attacker.get_meta("rimes_admin_ult_binary_turns", 0)) > 0:
		b += 0.40
	return b

static func get_sky_guardian_binary_bonus(attacker: CombatUnit, bm: BattleManager) -> float:
	if attacker == null or bm == null:
		return 0.0
	var r := get_rimes_admin_unit(bm)
	if r == null or not r.is_alive():
		return 0.0
	var check_u: CombatUnit = (attacker as Memosprite).owner if (attacker is Memosprite and (attacker as Memosprite).owner != null) else attacker
	if check_u == null or not (FactionSystem.FACTIONS.has("sky_guardians") and check_u.id in FactionSystem.FACTIONS["sky_guardians"].members):
		return 0.0
	var sg_count: int = 0
	for a in bm.allies:
		if a != null and a.is_alive() and not (a is Memosprite):
			if a.id in FactionSystem.FACTIONS["sky_guardians"].members:
				sg_count += 1
	return minf(float(sg_count) * 0.20, 0.40)

# Тик конца хода союзников и врагов
static func on_unit_turn_end(unit: CombatUnit, bm: BattleManager) -> void:
	if unit == null or bm == null:
		return
	if not unit.is_ally:
		if int(unit.get_meta("rimes_block_fault_turns", 0)) > 0:
			if bool(unit.get_meta("rimes_block_fault_skip_tick", false)):
				unit.set_meta("rimes_block_fault_skip_tick", false)
			else:
				unit.set_meta("rimes_block_fault_turns", maxi(0, int(unit.get_meta("rimes_block_fault_turns", 0)) - 1))
		return

	if bool(unit.get_meta("rimes_admin_ult_hp_active", false)):
		if bool(unit.get_meta("rimes_admin_ult_hp_skip_tick", false)):
			unit.set_meta("rimes_admin_ult_hp_skip_tick", false)
		else:
			var lt: int = int(unit.get_meta("rimes_admin_ult_hp_turns", 0)) - 1
			unit.set_meta("rimes_admin_ult_hp_turns", lt)
			if lt <= 0:
				var amt: float = float(unit.get_meta("rimes_admin_ult_hp_amount", 0.0))
				unit.stats.max_hp = maxf(1.0, unit.stats.max_hp - amt)
				unit.stats.hp = minf(unit.stats.hp, unit.stats.max_hp)
				unit.set_meta("rimes_admin_ult_hp_active", false)
				unit.remove_meta("rimes_admin_ult_hp_amount")

	if bool(unit.get_meta("rimes_admin_tech_active", false)):
		if bool(unit.get_meta("rimes_admin_tech_skip_tick", false)):
			unit.set_meta("rimes_admin_tech_skip_tick", false)
		else:
			var tt: int = int(unit.get_meta("rimes_admin_tech_turns", 0)) - 1
			unit.set_meta("rimes_admin_tech_turns", tt)
			if tt <= 0:
				unit.remove_speed_modifier(0.10, 0.0)
				unit.set_meta("rimes_admin_tech_active", false)
				bm.action_order_changed.emit()

	if int(unit.get_meta("rimes_admin_e6_binary_turns", 0)) > 0:
		if bool(unit.get_meta("rimes_admin_e6_binary_skip_tick", false)):
			unit.set_meta("rimes_admin_e6_binary_skip_tick", false)
		else:
			unit.set_meta("rimes_admin_e6_binary_turns", maxi(0, int(unit.get_meta("rimes_admin_e6_binary_turns", 0)) - 1))

	if int(unit.get_meta("rimes_admin_ult_binary_turns", 0)) > 0:
		if bool(unit.get_meta("rimes_admin_ult_binary_skip_tick", false)):
			unit.set_meta("rimes_admin_ult_binary_skip_tick", false)
		else:
			unit.set_meta("rimes_admin_ult_binary_turns", maxi(0, int(unit.get_meta("rimes_admin_ult_binary_turns", 0)) - 1))
