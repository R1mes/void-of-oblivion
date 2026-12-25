# scripts/characters/matvey_admin.gd
class_name MatveyAdminAbilities
extends RefCounted

const LenskayaAdminAbilities = preload("res://scripts/characters/lenskaya_admin.gd")
const RimesAdminAbilities = preload("res://scripts/characters/rimes_admin.gd")

const ID: String = "matvey_admin"
const HIKI_ID: String = "hiki_memosprite"
const MAX_ENERGY: float = 200.0
const MAX_DEEP_LEARNING: int = 42
const E_UNLOCK_VECTORS: int = 50
const DDOS_TRIGGER_VECTORS: int = 120

# -----------------------------------------------------------------------------
# СОЗДАНИЕ И ИНИЦИАЛИЗАЦИЯ ПЕРСОНАЖА
# -----------------------------------------------------------------------------
static func create_unit(eidolon: int = 0) -> CombatUnit:
	var unit := CombatUnit.new()
	unit.setup_from_template({
		"id": ID,
		"name": "Матвей • Права администратора",
		"element": CombatConstants.Element.ICE,
		"path": CombatConstants.Path.REMEMBRANCE,
		"is_ally": true,
		"eidolon": eidolon,
		"max_energy": MAX_ENERGY,
		"stats": {
			"hp": 4800.0,
			"atk": 800.0,
			"def": 820.0,
			"spd": 100.0,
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
	unit.set_meta("matvey_admin_e_unlocked", false)
	unit.set_meta("deep_learning_stacks", 0)
	unit.set_meta("hiki_recorded_damage", 0.0)
	unit.set_meta("hiki_next_ddos", false)
	unit.set_meta("matvey_admin_trace3_spd_pct", 0.0)
	return unit

static func apply_traces(unit: CombatUnit, bm: BattleManager) -> void:
	if unit == null:
		return
	unit.set_meta("faction_console_member", true)
	if not unit.has_meta("matvey_admin_e_unlocked"):
		unit.set_meta("matvey_admin_e_unlocked", false)
	if not unit.has_meta("deep_learning_stacks"):
		unit.set_meta("deep_learning_stacks", 0)
	if not unit.has_meta("hiki_recorded_damage"):
		unit.set_meta("hiki_recorded_damage", 0.0)
	sync_trace3_speed(unit, bm)

# -----------------------------------------------------------------------------
# ОПРЕДЕЛЕНИЕ ДУХА ПАМЯТИ: Х.И.К.И. (ХИКИ)
# -----------------------------------------------------------------------------
static func create_hiki_definition(_owner: CombatUnit) -> MemospriteDefinition:
	var def := MemospriteDefinition.new()
	def.id = HIKI_ID
	def.display_name = "Х.И.К.И."
	def.element = CombatConstants.Element.ICE
	def.path = CombatConstants.Path.REMEMBRANCE

	def.hp_mode = MemospriteDefinition.HpMode.OWNER_SCALING
	def.hp_coefficient = 1.20
	def.hp_flat = 0.0

	def.speed_mode = MemospriteDefinition.SpeedMode.OWNER_SCALING
	def.speed_coefficient = 1.00

	def.inherits_attack = false
	def.inherits_defense = true
	def.inherits_crit_rate = true
	def.inherits_crit_damage = true
	def.inherits_break_effect = true
	def.inherits_damage_bonus = true
	def.inherits_effect_res = true
	def.inherits_effect_hit_rate = true
	def.inherits_speed = false
	def.inherits_hp = false
	def.can_receive_debuffs = false

	def.charge_enabled = false
	def.max_charge = 100.0
	def.skill_name = "Завершить процесс"
	def.talent_name = "Талант Х.И.К.И."
	def.skill_callable = Callable(MatveyAdminAbilities, "execute_hiki_turn")
	return def

# -----------------------------------------------------------------------------
# ХЕЛПЕРЫ ДЛЯ ПОЛУЧЕНИЯ ЮНИТОВ И СТАТУСОВ
# -----------------------------------------------------------------------------
static func get_matvey_admin_unit(bm: BattleManager) -> CombatUnit:
	if bm == null:
		return null
	for ally in bm.allies:
		if ally != null and ally.id == ID:
			return ally
	return null

static func get_hiki_unit(bm: BattleManager, owner: CombatUnit = null) -> Memosprite:
	if bm == null:
		return null
	var m := owner if owner != null else get_matvey_admin_unit(bm)
	if m != null and m.has_meta("hiki_memosprite_ref"):
		var ref = m.get_meta("hiki_memosprite_ref")
		if ref is Memosprite and is_instance_valid(ref):
			return ref
	for sprite in bm.memosprites:
		if sprite != null and is_instance_valid(sprite) and sprite.id == HIKI_ID:
			if m == null or sprite.owner == m:
				return sprite
	return null

static func get_server_landlord(bm: BattleManager) -> CombatUnit:
	if bm == null:
		return null
	for u in bm.get_all_allies_and_memosprites(true):
		if bool(u.get_meta("server_landlord_active", false)):
			return u
	return null

static func has_active_server_landlord(bm: BattleManager) -> bool:
	return get_server_landlord(bm) != null

static func is_e_unlocked(unit: CombatUnit, bm: BattleManager = null) -> bool:
	if unit == null:
		return false
	if bool(unit.get_meta("matvey_admin_e_unlocked", false)):
		return true
	if bm != null and bm.get_console_vectors() >= E_UNLOCK_VECTORS:
		unit.set_meta("matvey_admin_e_unlocked", true)
		return true
	return false

# След 3: +5% СКР ТОЛЬКО Х.И.К.И. за каждые 1000 макс. ХП Матвея выше 5000 (макс. +60%)
static func get_trace3_spd_bonus_pct(matvey: CombatUnit) -> float:
	if matvey == null:
		return 0.0
	var excess: float = matvey.stats.max_hp - 5000.0
	if excess < 1000.0:
		return 0.0
	var steps: int = int(floorf(excess / 1000.0))
	return minf(float(steps) * 0.05, 0.60)

static func sync_trace3_speed(matvey: CombatUnit, bm: BattleManager = null) -> void:
	if matvey == null:
		return
	var new_pct: float = get_trace3_spd_bonus_pct(matvey)
	# Снимаем возможный старый модификатор с самого Матвея (теперь След 3 ускоряет только Х.И.К.И.)
	var old_pct: float = float(matvey.get_meta("matvey_admin_trace3_spd_pct", 0.0))
	if old_pct > 0.0:
		matvey.remove_speed_modifier(old_pct, 0.0)
		matvey.set_meta("matvey_admin_trace3_spd_pct", 0.0)

	var hiki := get_hiki_unit(bm, matvey) if bm != null else null
	if hiki != null and hiki.is_alive():
		var h_old: float = float(hiki.get_meta("matvey_admin_trace3_spd_pct", 0.0))
		if absf(new_pct - h_old) > 0.0001:
			if h_old > 0.0:
				hiki.remove_speed_modifier(h_old, 0.0)
			if new_pct > 0.0:
				hiki.add_speed_modifier(new_pct, 0.0)
			hiki.set_meta("matvey_admin_trace3_spd_pct", new_pct)

static func get_deep_learning_stacks(bm: BattleManager) -> int:
	var m := get_matvey_admin_unit(bm)
	if m == null:
		return 0
	return int(m.get_meta("deep_learning_stacks", 0))

static func add_deep_learning_stack(bm: BattleManager, amount: int = 1) -> void:
	var m := get_matvey_admin_unit(bm)
	if m == null or not m.is_alive() or amount <= 0:
		return
	var cur: int = int(m.get_meta("deep_learning_stacks", 0))
	if cur >= MAX_DEEP_LEARNING:
		return
	var next_val: int = mini(MAX_DEEP_LEARNING, cur + amount)
	m.set_meta("deep_learning_stacks", next_val)
	if bm != null:
		bm.unit_updated.emit(m)

static func get_recorded_damage(bm: BattleManager) -> float:
	var m := get_matvey_admin_unit(bm)
	if m == null:
		return 0.0
	return float(m.get_meta("hiki_recorded_damage", 0.0))

static func add_recorded_damage(bm: BattleManager, amount: float) -> void:
	if amount <= 0.0 or bm == null:
		return
	var m := get_matvey_admin_unit(bm)
	if m == null:
		return
	var cur: float = float(m.get_meta("hiki_recorded_damage", 0.0)) + amount
	m.set_meta("hiki_recorded_damage", cur)
	var hiki := get_hiki_unit(bm, m)
	if hiki != null:
		hiki.set_meta("hiki_recorded_damage", cur)

static func reset_recorded_damage(bm: BattleManager) -> void:
	var m := get_matvey_admin_unit(bm)
	if m != null:
		m.set_meta("hiki_recorded_damage", 0.0)
	var hiki := get_hiki_unit(bm, m)
	if hiki != null:
		hiki.set_meta("hiki_recorded_damage", 0.0)

# Утилита расхода ХП союзника с поддержкой отрицательного ХП Арендодателя, E6, Таланта и записи Хики
static func consume_ally_hp(target: CombatUnit, raw_amount: float, bm: BattleManager, allow_negative: bool = false, floor_to_one: bool = true) -> float:
	if target == null or not target.is_alive() or raw_amount <= 0.0:
		return 0.0
	var amount: float = raw_amount
	# E6: Получаемый Арендодателем Серверов урон из любых источников (в т.ч. расход ХП) +50%
	var is_landlord: bool = bool(target.get_meta("server_landlord_active", false))
	if is_landlord:
		var landlord_owner := get_matvey_admin_unit(bm)
		if landlord_owner != null and landlord_owner.eidolon >= 6:
			amount *= 1.50

	var before: float = target.stats.hp
	var consumed: float = 0.0
	if allow_negative or is_landlord:
		target.stats.hp -= amount
		consumed = before - target.stats.hp
	elif floor_to_one:
		var new_hp: float = maxf(1.0, before - amount)
		consumed = maxf(0.0, before - new_hp)
		target.stats.hp = new_hp
	else:
		var new_hp: float = maxf(0.0, before - amount)
		consumed = maxf(0.0, before - new_hp)
		target.stats.hp = new_hp

	if consumed > 0.0:
		target.hp_changed.emit(target)
		add_recorded_damage(bm, consumed)
		add_deep_learning_stack(bm, 1)
		LenskayaAdminAbilities.on_ally_hp_consumed(target, consumed, bm)
		LenskayaAdminAbilities.on_other_ally_hp_lost(target, consumed, bm)
		RimesAdminAbilities.on_backup_copy_hp_lost(target, consumed, bm)
		if bm != null:
			bm.combat_text_spawned.emit(target, "-%d" % int(consumed), Color(0.75, 0.35, 0.85), "", false)
			bm.unit_updated.emit(target)
			bm.trigger_accepted_sin_hp_loss(target, consumed)
	return consumed

# Вспомогательный расчёт урона от произвольной базы (например, max_hp или записанного урона) через BattleManager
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
	# Подменяем базу через atk на время вызова calc_dmg, чтобы все дебаффы/защита/криты/бинарные бонусы считались через единый BattleManager
	attacker.stats.atk = base_amount
	if is_binary:
		attacker.set_meta("is_binary_attack", true)
	var res: Dictionary = bm.calc_dmg(attacker, target, 1.0, 0.0, false, 0.0, 0.0, false, true, tag)
	attacker.stats.atk = saved_atk
	if is_binary and not saved_binary:
		attacker.remove_meta("is_binary_attack")
	var dealt: float = bm.deal_damage(target, float(res.get("damage", 0.0)), attacker, CombatConstants.Element.ICE, bool(res.get("crit", false)), tag)
	return dealt

# -----------------------------------------------------------------------------
# СПОСОБНОСТИ МАТВЕЯ • ПРАВА АДМИНИСТРАТОРА
# -----------------------------------------------------------------------------

# 1. Базовая атака [Одиночная]: 800% от своего макс. ХП (ледяной урон)
static func execute_basic_attack(attacker: CombatUnit, target: CombatUnit, bm: BattleManager) -> void:
	if attacker == null or target == null or not target.is_alive() or bm == null:
		return
	sync_trace3_speed(attacker, bm)
	var base_dmg: float = attacker.stats.max_hp * 0.80
	_calc_and_deal_scaled_damage(attacker, target, base_dmg, bm, false, "Basic")
	ToughnessSystem.apply_weakness_hit(attacker, target, bm, 1.0)
	bm.gain_skill_point()
	bm.gain_energy_with_err(attacker, 20.0)
	bm.log_message("❄ Матвей • Права администратора использует Базовую атаку (80%% макс. ХП) по %s." % target.display_name)
	bm.unit_updated.emit(attacker)

# 2. Навык Q - 15% от макс. ХП [Отскок]
static func execute_skill_q(attacker: CombatUnit, target: CombatUnit, bm: BattleManager) -> void:
	if attacker == null or bm == null:
		return
	sync_trace3_speed(attacker, bm)

	# Расходуем 20% макс. ХП всех союзников (включая духов памяти)
	var consumed_allies: Array[CombatUnit] = []
	for u in bm.get_all_allies_and_memosprites(true):
		var cost: float = u.stats.max_hp * 0.20
		var c: float = consume_ally_hp(u, cost, bm, false, true)
		if c > 0.0:
			consumed_allies.append(u)

	# E4: Союзникам, у которых было затрачено ХП, +20% СКР на 1 ход
	if attacker.eidolon >= 4:
		for u in consumed_allies:
			if u != null and u.is_alive():
				var prev_spd: float = float(u.get_meta("matvey_e4_spd_bonus", 0.0))
				if prev_spd > 0.0:
					u.remove_speed_modifier(prev_spd, 0.0)
				u.add_speed_modifier(0.20, 0.0)
				u.set_meta("matvey_e4_spd_bonus", 0.20)
				u.set_meta("matvey_e4_spd_turns", 1)
				u.set_meta("matvey_e4_spd_skip_tick", true)
		bm.action_order_changed.emit()

	# Основной удар: 55% макс. ХП (ледяной урон)
	var main_target: CombatUnit = target
	if main_target == null or not main_target.is_alive():
		var living := bm.get_living_enemies()
		if not living.is_empty():
			main_target = living[0]
	if main_target != null and main_target.is_alive():
		_calc_and_deal_scaled_damage(attacker, main_target, attacker.stats.max_hp * 0.55, bm, false, "Skill")
		ToughnessSystem.apply_weakness_hit(attacker, main_target, bm, 1.0)

	# 4 дополнительных отскока: 40% макс. ХП Бинарным уроном, приоритет непоражённым целям
	var hit_set: Dictionary = {}
	if main_target != null:
		hit_set[main_target] = true
	var bounce_base: float = attacker.stats.max_hp * 0.40
	for _i in range(4):
		var living := bm.get_living_enemies()
		if living.is_empty():
			break
		var unhit: Array[CombatUnit] = []
		for e in living:
			if not hit_set.has(e):
				unhit.append(e)
		var pool: Array[CombatUnit] = unhit if not unhit.is_empty() else living
		var chosen: CombatUnit = pool[randi() % pool.size()]
		hit_set[chosen] = true
		_calc_and_deal_scaled_damage(attacker, chosen, bounce_base, bm, true, "Binary")
		ToughnessSystem.apply_weakness_hit(attacker, chosen, bm, 0.5)

	bm.gain_energy_with_err(attacker, 15.0)
	bm.log_message("💻 Навык Q Матвея: израсходовано 20%% макс. ХП отряда (%d юн.), нанесён удар и 4 бинарных отскока!" % consumed_allies.size())
	bm.unit_updated.emit(attacker)

# 3. Навык E - 1 SP [Призыв Х.И.К.И.] (разблокируется при 50 Векторах)
static func execute_skill_e(attacker: CombatUnit, bm: BattleManager) -> void:
	if attacker == null or bm == null:
		return
	sync_trace3_speed(attacker, bm)

	var hiki := get_hiki_unit(bm, attacker)
	if hiki != null and hiki.is_alive():
		var heal_amt: float = hiki.stats.max_hp * 0.40 + 300.0
		bm.heal_unit(hiki, heal_amt)
		bm.add_console_vectors(10)
		bm.log_message("🖥 Навык E Матвея: Х.И.К.И. уже призван — восстановлено %d ХП и +10 Векторов!" % int(heal_amt))
	else:
		var def := create_hiki_definition(attacker)
		var summoned := MemospriteSystem.summon(attacker, def, bm)
		if summoned != null:
			attacker.set_meta("hiki_memosprite_ref", summoned)
			summoned.set_meta("hiki_recorded_damage", get_recorded_damage(bm))
			summoned.set_meta("matvey_admin_trace3_spd_pct", 0.0)
			sync_trace3_speed(attacker, bm)
			check_hiki_vector_advance(bm)
			bm.log_message("🖥 Навык E Матвея: призван дух памяти Х.И.К.И. (ХП: %d, СКР: %.1f)!" % [int(summoned.stats.max_hp), summoned.stats.get_effective_spd()])

	bm.gain_energy_with_err(attacker, 30.0)
	bm.unit_updated.emit(attacker)

# 4. Сверхспособность (200 ЭН) [Групповая атака + Арендодатель Серверов]
static func execute_ultimate(attacker: CombatUnit, target_ally: CombatUnit, bm: BattleManager) -> void:
	if attacker == null or bm == null:
		return
	sync_trace3_speed(attacker, bm)

	# 1. Исцеляет себя и Хики на 20% макс. ХП Матвея + 230
	var heal_amt: float = attacker.stats.max_hp * 0.20 + 230.0
	bm.heal_unit(attacker, heal_amt)
	var hiki := get_hiki_unit(bm, attacker)
	if hiki != null and hiki.is_alive():
		bm.heal_unit(hiki, heal_amt)

	# 2. Выбираем союзника "Арендодатель Серверов" (нельзя выбрать себя или Х.И.К.И.)
	var chosen_ally: CombatUnit = target_ally
	if chosen_ally == null or not chosen_ally.is_alive() or not chosen_ally.is_ally or chosen_ally == attacker or chosen_ally.id == HIKI_ID:
		chosen_ally = null
		for u in bm.allies:
			if u != null and u.is_alive() and u != attacker and u.id != HIKI_ID:
				chosen_ally = u
				break
	if chosen_ally == null:
		bm.log_message("⚠ Ульт Матвея: нет подходящего союзника для статуса «Арендодатель Серверов» (нельзя выбрать себя или Х.И.К.И.).")
		bm.unit_updated.emit(attacker)
		return

	# Снимаем статус со старого Арендодателя, если он отличается
	var prev_landlord := get_server_landlord(bm)
	if prev_landlord != null and prev_landlord != chosen_ally:
		prev_landlord.set_meta("server_landlord_active", false)
		prev_landlord.remove_meta("server_landlord_turns")
		prev_landlord.remove_meta("server_landlord_skip_tick")
		prev_landlord.remove_meta("server_landlord_infinite")
		if prev_landlord.stats.hp <= 0.0:
			prev_landlord.stats.hp = 0.0
			prev_landlord.died.emit(prev_landlord)

	chosen_ally.set_meta("server_landlord_active", true)
	chosen_ally.set_meta("server_landlord_owner_id", ID)
	if attacker.eidolon >= 6:
		chosen_ally.set_meta("server_landlord_infinite", true)
		chosen_ally.set_meta("server_landlord_turns", 99)
	else:
		chosen_ally.set_meta("server_landlord_infinite", false)
		chosen_ally.set_meta("server_landlord_turns", 3)
		chosen_ally.set_meta("server_landlord_skip_tick", true)

	# Расходуем 200% макс. ХП Арендодателя (ХП может уйти в отрицательное значение!)
	var consume_raw: float = chosen_ally.stats.max_hp * 2.00
	var consumed_hp: float = consume_ally_hp(chosen_ally, consume_raw, bm, true, false)

	# 3. Урон по всем врагам: 60% от расходованного ХП Арендодателя (+E1: 80% общего макс. ХП Матвея и Х.И.К.И.) — единый удар
	var combined_max_hp: float = attacker.stats.max_hp + (hiki.stats.max_hp if (hiki != null and hiki.is_alive()) else 0.0)
	var total_aoe_dmg: float = consumed_hp * 0.60
	if attacker.eidolon >= 1:
		total_aoe_dmg += combined_max_hp * 0.80

	for enemy in bm.get_living_enemies():
		if enemy.is_alive():
			_calc_and_deal_scaled_damage(attacker, enemy, total_aoe_dmg, bm, true, "Binary")
			ToughnessSystem.apply_weakness_hit(attacker, enemy, bm, 2.0)

	bm.add_console_vectors(10)
	bm.log_message("⚡ УЛЬТ МАТВЕЯ: %s стал «Арендодателем Серверов» (расход: %d ХП, текущее ХП: %d). Бинарный урон + 10 Векторов!" % [chosen_ally.display_name, int(consumed_hp), int(chosen_ally.stats.hp)])
	bm.unit_updated.emit(chosen_ally)
	bm.unit_updated.emit(attacker)

# 5. Техника (Атакующая): 130% макс. ХП Бинарным уроном всем + 40 ЭН себе + 10 ЭН остальным союзникам
static func execute_technique(attacker: CombatUnit, bm: BattleManager) -> void:
	if attacker == null or bm == null:
		return
	sync_trace3_speed(attacker, bm)
	var base_dmg: float = attacker.stats.max_hp * 1.30
	for enemy in bm.get_living_enemies():
		if enemy.is_alive():
			_calc_and_deal_scaled_damage(attacker, enemy, base_dmg, bm, true, "Binary")
			ToughnessSystem.apply_weakness_hit(attacker, enemy, bm, 1.0)
	attacker.gain_energy(40.0)
	for ally in bm.allies:
		if ally != null and ally.is_alive() and ally != attacker:
			ally.gain_energy(10.0)
	bm.log_message("⚡ Техника Матвея: 130%% макс. ХП ледяным Бинарным уроном всем врагам! +40 ЭН себе, +10 ЭН союзникам.")

# -----------------------------------------------------------------------------
# ТАЛАНТ И ЭЙДОЛОНЫ (ХУКИ В BATTLEMANAGER)
# -----------------------------------------------------------------------------

# Когда союзник получает исцеление: +2 Вектора, +1 Глубокое изучение; E1: Матвей и Хики +80% КУ на 1 ход и +5 Векторов
static func on_ally_healed(target: CombatUnit, healed_amount: float, bm: BattleManager) -> void:
	if target == null or not target.is_ally or healed_amount <= 0.0 or bm == null:
		return
	if bool(bm.get_meta("matvey_admin_heal_hook_guard", false)):
		return
	var m := get_matvey_admin_unit(bm)
	if m == null or not m.is_alive():
		return
	bm.set_meta("matvey_admin_heal_hook_guard", true)
	add_deep_learning_stack(bm, 1)
	bm.add_console_vectors(2)

	# E1: При получении исцеления Матвей и Хики восстанавливают +5 Векторов
	if m.eidolon >= 1 and (target == m or target.id == HIKI_ID):
		bm.add_console_vectors(5)
		bm.log_message("✨ E1 Матвея: исцеление дало +5 Векторов!")
	bm.remove_meta("matvey_admin_heal_hook_guard")

# След 1: +10% входящего исцеления за каждые 1200 ХП в минусе у Арендодателя Серверов
static func get_incoming_heal_multiplier(target: CombatUnit, bm: BattleManager) -> float:
	var mult: float = 1.0
	var m := get_matvey_admin_unit(bm)
	if m == null or not m.is_alive() or target == null or not target.is_ally:
		return mult
	# Талант: Глубокое изучение (+0.5% получаемого исцеления за стак)
	var stacks: int = int(m.get_meta("deep_learning_stacks", 0))
	if stacks > 0:
		mult += float(stacks) * 0.005
	# След 1: Арендодатель Серверов получает +6% исцеления за каждые 1200 отрицательного ХП
	if bool(target.get_meta("server_landlord_active", false)) and target.stats.hp < 0.0:
		var neg_blocks: int = int(floorf(absf(target.stats.hp) / 1200.0))
		if neg_blocks > 0:
			mult += float(neg_blocks) * 0.06
	return mult

# Бонус Бинарного урона для Матвея и Хики (Глубокое изучение + След 2)
static func get_binary_dmg_bonus(attacker: CombatUnit, bm: BattleManager) -> float:
	if attacker == null or bm == null:
		return 0.0
	if attacker.id != ID and attacker.id != HIKI_ID:
		return 0.0
	var m := get_matvey_admin_unit(bm)
	if m == null or not m.is_alive():
		return 0.0
	var bonus: float = float(int(m.get_meta("deep_learning_stacks", 0))) * 0.015
	# След 2: Пока есть Арендодатель Серверов, Бинарный урон Хики +20%
	if attacker.id == HIKI_ID and has_active_server_landlord(bm):
		bonus += 0.20
	return bonus

# Начало хода любого союзника (E6 +20% к записанному расходу ХП, тики баффов)
static func on_ally_turn_start(unit: CombatUnit, bm: BattleManager) -> void:
	if unit == null or bm == null:
		return
	var m := get_matvey_admin_unit(bm)
	if bool(unit.get_meta("server_landlord_active", false)) and m != null and m.is_alive() and m.eidolon >= 6:
		var cur_rec: float = get_recorded_damage(bm)
		if cur_rec > 0.0:
			var extra: float = cur_rec * 0.20
			add_recorded_damage(bm, extra)
			bm.log_message("💾 E6 Матвея: ход Арендодателя Серверов увеличил запись Х.И.К.И. на +20%% (+%d)!" % int(extra))

# Конец хода любого союзника (тики длительности Арендодателя Серверов, E1 КУ, E4 СКР)
static func on_ally_turn_end(unit: CombatUnit, bm: BattleManager) -> void:
	if unit == null or bm == null:
		return
	# E1 КУ
	if int(unit.get_meta("matvey_e1_cd_turns", 0)) > 0:
		if bool(unit.get_meta("matvey_e1_cd_skip_tick", false)):
			unit.set_meta("matvey_e1_cd_skip_tick", false)
		else:
			var left: int = int(unit.get_meta("matvey_e1_cd_turns", 0)) - 1
			unit.set_meta("matvey_e1_cd_turns", left)

	# E4 СКР
	if int(unit.get_meta("matvey_e4_spd_turns", 0)) > 0:
		if bool(unit.get_meta("matvey_e4_spd_skip_tick", false)):
			unit.set_meta("matvey_e4_spd_skip_tick", false)
		else:
			var left_s: int = int(unit.get_meta("matvey_e4_spd_turns", 0)) - 1
			unit.set_meta("matvey_e4_spd_turns", left_s)
			if left_s <= 0:
				var prev_b: float = float(unit.get_meta("matvey_e4_spd_bonus", 0.0))
				if prev_b > 0.0:
					unit.remove_speed_modifier(prev_b, 0.0)
				unit.remove_meta("matvey_e4_spd_bonus")
				bm.action_order_changed.emit()

	# Арендодатель Серверов (не истекает при E6)
	if bool(unit.get_meta("server_landlord_active", false)) and not bool(unit.get_meta("server_landlord_infinite", false)):
		if bool(unit.get_meta("server_landlord_skip_tick", false)):
			unit.set_meta("server_landlord_skip_tick", false)
		else:
			var left_l: int = int(unit.get_meta("server_landlord_turns", 0)) - 1
			unit.set_meta("server_landlord_turns", left_l)
			if left_l <= 0:
				unit.set_meta("server_landlord_active", false)
				unit.remove_meta("server_landlord_turns")
				unit.remove_meta("server_landlord_infinite")
				if unit.stats.hp <= 0.0:
					unit.stats.hp = 0.0
					bm.log_message("☠ Арендодатель Серверов истёк при отрицательном ХП — %s погибает!" % unit.display_name)
					unit.died.emit(unit)
				else:
					bm.log_message("✅ Статус «Арендодатель Серверов» на %s завершился успешно (ХП положительное)." % unit.display_name)
				bm.unit_updated.emit(unit)

# Если Матвей погибает, E6 Арендодатель Серверов с отрицательным ХП тоже погибает
static func on_matvey_death(bm: BattleManager) -> void:
	if bm == null:
		return
	for u in bm.get_all_allies_and_memosprites(true):
		if bool(u.get_meta("server_landlord_active", false)) and bool(u.get_meta("server_landlord_infinite", false)):
			u.set_meta("server_landlord_active", false)
			u.remove_meta("server_landlord_infinite")
			u.remove_meta("server_landlord_turns")
			if u.stats.hp <= 0.0:
				u.stats.hp = 0.0
				bm.log_message("☠ Матвей пал — бессмертный Арендодатель Серверов %s погибает!" % u.display_name)
				u.died.emit(u)
				bm.unit_updated.emit(u)

# -----------------------------------------------------------------------------
# ДЕЙСТВИЯ ДУХА ПАМЯТИ Х.И.К.И.
# -----------------------------------------------------------------------------

# Проверка порога 120 Векторов: мгновенное действие + подготовка ДДоС-атаки
static func check_hiki_vector_advance(bm: BattleManager) -> void:
	if bm == null:
		return
	var m := get_matvey_admin_unit(bm)
	if m == null or not m.is_alive():
		return
	var hiki := get_hiki_unit(bm, m)
	if hiki == null or not hiki.is_alive():
		return
	if bm.get_console_vectors() >= DDOS_TRIGGER_VECTORS and not bool(m.get_meta("hiki_next_ddos", false)):
		m.set_meta("hiki_next_ddos", true)
		hiki.set_meta("hiki_next_ddos", true)
		hiki.action_value = 0.0
		bm.log_message("⚠ Х.И.К.И.: достигнуто %d Векторов! Немедленное действие — следующая атака: «ДДоС-атака»!" % bm.get_console_vectors())
		bm.action_order_changed.emit()

static func execute_hiki_turn(hiki: Memosprite, target: CombatUnit, bm: BattleManager) -> void:
	if hiki == null or not hiki.is_alive() or bm == null:
		return
	var m := hiki.owner if hiki.owner != null else get_matvey_admin_unit(bm)
	var use_ddos: bool = (m != null and bool(m.get_meta("hiki_next_ddos", false))) or bool(hiki.get_meta("hiki_next_ddos", false))
	if use_ddos:
		execute_hiki_ddos_attack(hiki, target, bm)
	else:
		execute_hiki_terminate_process(hiki, bm)

# Завершить процесс [Групповая атака]: -30% макс. ХП Хики, 140% макс. ХП Хики всем врагам (+40% урона, если цель на поле одна)
static func execute_hiki_terminate_process(hiki: Memosprite, bm: BattleManager) -> void:
	if hiki == null or not hiki.is_alive() or bm == null:
		return
	consume_ally_hp(hiki, hiki.stats.max_hp * 0.30, bm, false, true)
	var living := bm.get_living_enemies()
	var solo_mult: float = 1.40 if living.size() == 1 else 1.0
	var base_dmg: float = hiki.stats.max_hp * 1.40 * solo_mult
	for enemy in living:
		if enemy.is_alive():
			_calc_and_deal_scaled_damage(hiki, enemy, base_dmg, bm, false, "Memosprite")
			ToughnessSystem.apply_weakness_hit(hiki, enemy, bm, 1.0)
	if hiki.owner != null and hiki.owner.is_alive():
		bm.gain_energy_with_err(hiki.owner, 10.0)
	bm.log_message("🖥 Х.И.К.И. использует «Завершить процесс» (140%% макс. ХП%s)!" % [" ×1.4 (соло-цель)" if solo_mult > 1.0 else " по всем врагам"])
	bm.unit_updated.emit(hiki)

# ДДоС-атака [Взрывная / E2 Групповая]
static func execute_hiki_ddos_attack(hiki: Memosprite, target: CombatUnit, bm: BattleManager) -> void:
	if hiki == null or not hiki.is_alive() or bm == null:
		return
	var m := hiki.owner if hiki.owner != null else get_matvey_admin_unit(bm)
	var is_e2: bool = (m != null and m.eidolon >= 2)
	var recorded: float = get_recorded_damage(bm)

	# Сбрасываем Векторы до 0 и флаг следующей ДДоС-атаки
	bm.set_console_vectors(0)
	if m != null:
		m.set_meta("hiki_next_ddos", false)
	hiki.set_meta("hiki_next_ddos", false)

	var living := bm.get_living_enemies()
	if living.is_empty() or recorded <= 0.0:
		reset_recorded_damage(bm)
		return

	var e2_mult: float = 1.50 if (is_e2 and living.size() <= 3) else 1.0
	if is_e2:
		# E2: Групповая атака с мультипликатором центральной цели (90% записанного урона всем)
		var dmg_base: float = recorded * 0.90 * e2_mult
		for enemy in living:
			if enemy.is_alive():
				_calc_and_deal_scaled_damage(hiki, enemy, dmg_base, bm, true, "Binary")
				ToughnessSystem.apply_weakness_hit(hiki, enemy, bm, 2.0)
		bm.log_message("💥 Х.И.К.И. [E2] «ДДоС-атака»: 90%% записанного (%d) по ВСЕМ врагам%s!" % [int(recorded), " (×1.5 при ≤3 целях)" if e2_mult > 1.0 else ""])
	else:
		var main_target: CombatUnit = target
		if main_target == null or not main_target.is_alive():
			main_target = living[0]
		_calc_and_deal_scaled_damage(hiki, main_target, recorded * 0.90, bm, true, "Binary")
		ToughnessSystem.apply_weakness_hit(hiki, main_target, bm, 2.0)
		for adj in bm.get_adjacent_enemies(main_target):
			if adj.is_alive():
				_calc_and_deal_scaled_damage(hiki, adj, recorded * 0.35, bm, true, "Binary")
				ToughnessSystem.apply_weakness_hit(hiki, adj, bm, 1.0)
		bm.log_message("💥 Х.И.К.И. «ДДоС-атака»: 90%% (%d) по %s и 35%% соседям! Векторы и запись сброшены." % [int(recorded), main_target.display_name])

	reset_recorded_damage(bm)
	if hiki.owner != null and hiki.owner.is_alive():
		bm.gain_energy_with_err(hiki.owner, 10.0)
	bm.unit_updated.emit(hiki)
	if m != null:
		bm.unit_updated.emit(m)
