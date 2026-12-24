# scripts/characters/matvey_sky_guardian.gd
class_name MatveySkyGuardianAbilities
extends RefCounted

const ID: String = "matvey_sky_guardian"
const MAX_ENERGY: float = 190.0

const RIMES_SPRITE_ID: String = "rimes_memosprite"
const HIKARI_SPRITE_ID: String = "hikari_memosprite"

# -----------------------------------------------------------------------------
# СОЗДАНИЕ И ИНИЦИАЛИЗАЦИЯ ПЕРСОНАЖА
# -----------------------------------------------------------------------------
static func create_unit(eidolon: int = 0) -> CombatUnit:
	var unit := CombatUnit.new()
	unit.setup_from_template({
		"id": ID,
		"name": "Матвей • Хранитель небес",
		"element": CombatConstants.Element.PHYSICAL,
		"path": CombatConstants.Path.REMEMBRANCE,
		"is_ally": true,
		"eidolon": eidolon,
		"max_energy": MAX_ENERGY,
		"stats": {
			"hp": 3100.0,
			"atk": 1600.0,
			"def": 700.0,
			"spd": 104.0,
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
	unit.set_meta("memosprite_charge", 0.0)
	unit.set_meta("active_memosprite", "rimes")
	unit.set_meta("memosprites_summoned", false)
	return unit

# -----------------------------------------------------------------------------
# ОПРЕДЕЛЕНИЯ ДУХОВ ПАМЯТИ: РАЙМС И ХИКАРИ
# -----------------------------------------------------------------------------
static func create_rimes_definition(owner: CombatUnit) -> MemospriteDefinition:
	var def := MemospriteDefinition.new()
	def.id = "rimes_memosprite"
	def.display_name = "Раймс"
	def.element = CombatConstants.Element.QUANTUM
	def.path = CombatConstants.Path.REMEMBRANCE

	# ХП: 80% от макс. ХП Матвея + 640, АТК: 120%, Скорость: 80%
	def.hp_mode = MemospriteDefinition.HpMode.OWNER_SCALING
	def.hp_coefficient = 0.80
	def.hp_flat = 640.0

	def.speed_mode = MemospriteDefinition.SpeedMode.OWNER_SCALING
	def.speed_coefficient = 0.80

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

	def.charge_enabled = true
	def.max_charge = 100.0
	def.skill_name = "Соскучились?"
	def.talent_name = "Талант Раймса"
	return def

static func create_hikari_definition(owner: CombatUnit) -> MemospriteDefinition:
	var def := MemospriteDefinition.new()
	def.id = "hikari_memosprite"
	def.display_name = "Хикари"
	def.element = CombatConstants.Element.IMAGINARY
	def.path = CombatConstants.Path.REMEMBRANCE

	# ХП: 80% от макс. ХП Матвея + 640, АТК: 40%, Скорость: 160%
	def.hp_mode = MemospriteDefinition.HpMode.OWNER_SCALING
	def.hp_coefficient = 0.80
	def.hp_flat = 640.0

	def.speed_mode = MemospriteDefinition.SpeedMode.OWNER_SCALING
	def.speed_coefficient = 1.60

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

	def.charge_enabled = true
	def.max_charge = 100.0
	def.skill_name = "Ослепим врагов"
	def.talent_name = "Талант Хикари"
	return def

# -----------------------------------------------------------------------------
# ХЕЛПЕРЫ ДЛЯ ПОЛУЧЕНИЯ ЮНИТОВ
# -----------------------------------------------------------------------------
static func get_matvey_unit(bm: BattleManager) -> CombatUnit:
	if bm == null:
		return null
	for ally in bm.allies:
		if ally != null and ally.is_alive() and ally.id == ID:
			return ally
	return null

static func get_rimes_sprite(matvey: CombatUnit, bm: BattleManager = null) -> Memosprite:
	if matvey != null and matvey.has_meta("rimes_memosprite"):
		var r = matvey.get_meta("rimes_memosprite")
		if r is Memosprite:
			return r
	if bm != null:
		for m in bm.memosprites:
			if m != null and m.owner == matvey and (m.id in ["rimes_memosprite", "rimes"] or (m.definition != null and m.definition.id in ["rimes_memosprite", "rimes"])):
				return m
	return null

static func get_hikari_sprite(matvey: CombatUnit, bm: BattleManager = null) -> Memosprite:
	if matvey != null and matvey.has_meta("hikari_memosprite"):
		var h = matvey.get_meta("hikari_memosprite")
		if h is Memosprite:
			return h
	if bm != null:
		for m in bm.memosprites:
			if m != null and m.owner == matvey and (m.id in ["hikari_memosprite", "hikari"] or (m.definition != null and m.definition.id in ["hikari_memosprite", "hikari"])):
				return m
	return null

static func get_active_sprite(matvey: CombatUnit, bm: BattleManager) -> Memosprite:
	var active_name: String = String(matvey.get_meta("active_memosprite", "rimes"))
	if active_name == "rimes":
		return get_rimes_sprite(matvey, bm)
	else:
		return get_hikari_sprite(matvey, bm)

static func get_passive_sprite(matvey: CombatUnit, bm: BattleManager) -> Memosprite:
	var active_name: String = String(matvey.get_meta("active_memosprite", "rimes"))
	if active_name == "rimes":
		return get_hikari_sprite(matvey, bm)
	else:
		return get_rimes_sprite(matvey, bm)

# -----------------------------------------------------------------------------
# ЗАРЯД ДУХОВ ПАМЯТИ
# -----------------------------------------------------------------------------
static func add_memosprite_charge(amount: float, bm: BattleManager) -> void:
	var matvey := get_matvey_unit(bm)
	if matvey == null or not matvey.is_alive() or not bool(matvey.get_meta("memosprites_summoned", false)):
		return

	# E6: Получаемый заряд духа памяти увеличен на 100% (в 2 раза быстрее)
	if matvey.eidolon >= 6:
		amount *= 2.0

	var current: float = float(matvey.get_meta("memosprite_charge", 0.0))
	var new_val := minf(100.0, current + amount)
	matvey.set_meta("memosprite_charge", new_val)

	var active_sprite := get_active_sprite(matvey, bm)
	if active_sprite != null:
		if active_sprite.charge_comp != null:
			active_sprite.charge_comp.set_charge(new_val)
		active_sprite.energy = new_val
		bm.unit_updated.emit(active_sprite)

	bm.log_message("⚡ Заряд Духа Памяти Матвея: %.0f%% (+%.0f%%)" % [new_val, amount])

	if new_val >= 100.0:
		bm.log_message("🌟 Заряд Духа Памяти Матвея достиг 100%! Готов Особый Навык!")
		if active_sprite != null:
			active_sprite.set_meta("special_skill_ready", true)
			active_sprite.advance_action(100.0)
			bm.action_order_changed.emit()

static func reset_memosprite_charge(matvey: CombatUnit, bm: BattleManager) -> void:
	matvey.set_meta("memosprite_charge", 0.0)
	var active_sprite := get_active_sprite(matvey, bm)
	if active_sprite != null:
		active_sprite.remove_meta("special_skill_ready")
		if active_sprite.charge_comp != null:
			active_sprite.charge_comp.set_charge(0.0)
		active_sprite.energy = 0.0
		bm.unit_updated.emit(active_sprite)

static func trigger_special_skill(matvey: CombatUnit, bm: BattleManager, target: CombatUnit = null) -> void:
	var active_sprite := get_active_sprite(matvey, bm)
	if active_sprite == null or not active_sprite.is_alive():
		return

	var active_name: String = String(matvey.get_meta("active_memosprite", "rimes"))
	if active_name == "rimes":
		execute_rimes_special_skill(active_sprite, target, bm)
	else:
		execute_hikari_special_skill(active_sprite, target, bm)

# -----------------------------------------------------------------------------
# ВОССТАНОВЛЕНИЕ ЭНЕРГИИ МАТВЕЮ ОТ ДУХОВ ПАМЯТИ
# -----------------------------------------------------------------------------
static func restore_matvey_energy_from_memosprite(bm: BattleManager, amount: float = 10.0) -> void:
	if bm == null:
		return
	var matvey := get_matvey_unit(bm)
	if matvey != null and matvey.is_alive():
		bm.gain_energy_with_err(matvey, amount)
		bm.log_message("⚡ Атака Духа Памяти восстанавливает Матвею +%.0f ед. энергии!" % amount)

# Особый Навык Раймса: "Раньше это было моей Ультой" [Одиночная] (100% Заряда)
# Активируется, если активный дух памяти – Раймс.
# (Игрок выбирает цель)
# Наносит выбранному противнику 450% СА духа памяти Раймса квантового урона.
# Если после атаки ХП цели меньше 10%, а цель – НЕ элитный противник или Босс (обычный противник), то эта цель Казнится.
static func execute_rimes_special_skill(rimes: Memosprite, target: CombatUnit, bm: BattleManager) -> void:
	if rimes == null or not rimes.is_alive():
		return
	var matvey := get_matvey_unit(bm)
	if target == null or not target.is_alive():
		target = select_default_target(rimes, bm)
	if target == null:
		return

	bm.log_message("🔮 Раймс активирует Особый Навык «Раньше это было моей Ультой» по %s (420%% СА квант.)!" % target.display_name)
	bm.start_attack_action()

	var res := bm.calc_dmg(rimes, target, 4.20)
	var dmg: float = float(res.get("damage", 0.0))
	bm.deal_damage(target, dmg, rimes, CombatConstants.Element.QUANTUM, bool(res.get("crit", false)), "rimes_special_skill")
	ToughnessSystem.apply_weakness_hit(rimes, target, bm, 3.0)
	if matvey != null:
		_record_e2_damage(matvey, dmg)

	# Проверка Казни (ХП < 10%, не элитный и не босс)
	var is_boss_target: bool = bool(target.get_meta("is_boss", false)) or target.id.contains("boss") or target.id in ["chronomaster_boss", "kyle_rebel_leader", "rimes_final_boss", "velzebul_boss"]
	if target.is_alive() and target.get_hp_ratio() < 0.10 and not is_boss_target and not target.is_elite and not bool(target.get_meta("cannot_be_executed", false)):
		bm.log_message("💀 [КАЗНЬ] Здоровье %s ниже 10%%! Противник казнён способностью «Раньше это было моей Ультой»!" % target.display_name)
		bm.deal_damage(target, target.stats.hp + 99999.0, rimes, CombatConstants.Element.QUANTUM, false, "rimes_execution")

	bm.finish_attack_action()
	restore_matvey_energy_from_memosprite(bm, 15.0)

	if matvey != null:
		reset_memosprite_charge(matvey, bm)
		# E6: действия всех союзников продвигаются на 50%
		if matvey.eidolon >= 6:
			bm.log_message("👑 Эйдолон 6: Продвижение действий всех союзников на 50%!")
			for ally in bm.allies:
				if ally != null and ally.is_alive():
					ally.advance_action(50.0)
			bm.action_order_changed.emit()

# Особый Навык Хикари: "Тучи прочь!" [Усиление] (100% Заряда)
# Активируется, если активный дух памяти – Хикари.
# (Целью автоматически и ТОЛЬКО является Матвей: Хранитель небес. Игроку остаётся только подтвердить)
# Продвигает действие Матвея: Хранителя небес на 50% и увеличивает наносимый им урон на 80% на 1 ход.
# След 1: усиливает следующий Навык Q Матвея: Хранителя небес.
# E1: Умение "Тучи прочь" теперь может быть использовано на любом союзнике.
static func execute_hikari_special_skill(hikari: Memosprite, target: CombatUnit, bm: BattleManager) -> void:
	if hikari == null or not hikari.is_alive():
		return
	var matvey := get_matvey_unit(bm)
	var target_ally := target if (target != null and target.is_ally and target.is_alive()) else matvey
	if target_ally == null:
		return

	bm.log_message("☀️ Хикари активирует Особый Навык «Тучи прочь!» на %s!" % target_ally.display_name)

	# Продвигает действие Матвея (или выбранного союзника) на 50%
	target_ally.advance_action(50.0)

	# Увеличивает наносимый урон на 80% на 1 ход
	target_ally.set_meta("clouds_away_dmg_buff_turns", 1)
	target_ally.set_meta("clouds_away_dmg_buff_skip_tick", true)
	target_ally.set_meta("clouds_away_dmg_buff_val", 0.80)

	# След 1: Умение «Тучи прочь» усиливает следующий Навык Q Матвея: Хранителя небес (0 ОН, 350% / 120%)
	if matvey != null:
		matvey.set_meta("enhanced_skill_q_ready", true)
		bm.log_message("💥 След 1: Следующий Навык Q Матвея усилен (0 ОН, 350%% / 120%%)!")

	bm.action_order_changed.emit()
	bm.unit_updated.emit(target_ally)

	if matvey != null:
		reset_memosprite_charge(matvey, bm)
		# E6: действия всех союзников продвигаются на 50%
		if matvey.eidolon >= 6:
			bm.log_message("👑 Эйдолон 6: Продвижение действий всех союзников на 50%!")
			for ally in bm.allies:
				if ally != null and ally.is_alive():
					ally.advance_action(50.0)
			bm.action_order_changed.emit()

# -----------------------------------------------------------------------------
# НАВЫК Е [ОТСКОК] (0 SP)
# Меняет форму духов памяти местами. Активный становится пассивным, пассивный — активным.
# Ход Матвея продолжается!
# -----------------------------------------------------------------------------
static func execute_skill_e(matvey: CombatUnit, bm: BattleManager) -> void:
	if not bool(matvey.get_meta("memosprites_summoned", false)):
		bm.log_message("Навык E Матвея недоступен: Духи Памяти ещё не призваны!")
		return

	var current_active: String = String(matvey.get_meta("active_memosprite", "rimes"))
	var rimes := get_rimes_sprite(matvey, bm)
	var hikari := get_hikari_sprite(matvey, bm)

	if current_active == "rimes":
		# Переключаем на Хикари
		matvey.set_meta("active_memosprite", "hikari")
		if rimes != null:
			rimes.is_active = false
			rimes.appears_in_action_order = false
			if rimes in bm.memosprites:
				bm.memosprites.erase(rimes)
		if hikari != null:
			hikari.is_active = true
			hikari.appears_in_action_order = true
			if not hikari in bm.memosprites:
				bm.memosprites.append(hikari)
			# Переносим процентную готовность шкалы действия от предыдущего активного духа
			if rimes != null and rimes.action_value > 0.0 and rimes.action_value != INF and rimes.base_action_value > 0.0:
				var progress: float = clampf(rimes.action_value / rimes.base_action_value, 0.0, 1.0)
				hikari.base_action_value = CombatConstants.AV_BASE / hikari.stats.get_effective_spd()
				hikari.action_value = hikari.base_action_value * progress
			else:
				hikari.recalculate_action_value()
				hikari.action_value = hikari.base_action_value
			hikari._av_initialized = true
			matvey.set_meta("memosprite", hikari)
			if rimes != null:
				rimes.action_value = INF
		bm.log_message("🔄 Матвей использует Навык E: Активная форма — «Хикари», Пассивная — «Раймс»!")
	else:
		# Переключаем на Раймса
		matvey.set_meta("active_memosprite", "rimes")
		if hikari != null:
			hikari.is_active = false
			hikari.appears_in_action_order = false
			if hikari in bm.memosprites:
				bm.memosprites.erase(hikari)
		if rimes != null:
			rimes.is_active = true
			rimes.appears_in_action_order = true
			if not rimes in bm.memosprites:
				bm.memosprites.append(rimes)
			# Переносим процентную готовность шкалы действия от предыдущего активного духа
			if hikari != null and hikari.action_value > 0.0 and hikari.action_value != INF and hikari.base_action_value > 0.0:
				var progress: float = clampf(hikari.action_value / hikari.base_action_value, 0.0, 1.0)
				rimes.base_action_value = CombatConstants.AV_BASE / rimes.stats.get_effective_spd()
				rimes.action_value = rimes.base_action_value * progress
			else:
				rimes.recalculate_action_value()
				rimes.action_value = rimes.base_action_value
			rimes._av_initialized = true
			matvey.set_meta("memosprite", rimes)
			if hikari != null:
				hikari.action_value = INF
		bm.log_message("🔄 Матвей использует Навык E: Активная форма — «Раймс», Пассивная — «Хикари»!")

	# Обновление баффов пассивных форм
	update_passive_form_buffs(matvey, bm)
	bm.action_order_changed.emit()
	bm.unit_updated.emit(matvey)
	if rimes != null:
		bm.unit_updated.emit(rimes)
	if hikari != null:
		bm.unit_updated.emit(hikari)

static func update_passive_form_buffs(matvey: CombatUnit, bm: BattleManager) -> void:
	var summoned: bool = bool(matvey.get_meta("memosprites_summoned", false))
	var active_name: String = String(matvey.get_meta("active_memosprite", "rimes"))
	var rimes := get_rimes_sprite(matvey, bm)

	# Пассивная форма Хикари: +14% Скорости всей команде и их духам памяти (если скорость не фиксированная)
	var is_hikari_passive := summoned and (active_name == "rimes")
	for unit in bm.get_all_allies_and_memosprites(true):
		var is_fixed_spd_memo := false
		if unit is Memosprite and (unit as Memosprite).definition != null:
			var sm := (unit as Memosprite).definition.speed_mode
			if sm == MemospriteDefinition.SpeedMode.FIXED or sm == MemospriteDefinition.SpeedMode.ZERO:
				is_fixed_spd_memo = true
		if is_hikari_passive and not is_fixed_spd_memo:
			if not unit.has_meta("hikari_passive_spd_active"):
				unit.set_meta("hikari_passive_spd_active", true)
				unit.add_speed_modifier(0.14, 0.0)
				unit.recalculate_action_value()
		else:
			if unit.has_meta("hikari_passive_spd_active"):
				unit.remove_meta("hikari_passive_spd_active")
				unit.remove_speed_modifier(0.14, 0.0)
				unit.recalculate_action_value()

	# След 3: Когда Дух памяти Раймс находится в активной форме:
	# противники имеют повышенный на 20% шанс атаковать его, получаемый урон уменьшен на 20%.
	if rimes != null:
		if summoned and active_name == "rimes":
			rimes.aggro_value = 120.0
			rimes.set_meta("rimes_trace3_dmg_red", 0.20)
		else:
			rimes.aggro_value = 100.0
			rimes.remove_meta("rimes_trace3_dmg_red")

static func on_memosprite_died(sprite: Memosprite, bm: BattleManager) -> void:
	if sprite == null or sprite.owner == null or sprite.owner.id != ID:
		return
	var matvey: CombatUnit = sprite.owner
	if not bool(matvey.get_meta("memosprites_summoned", false)):
		return

	matvey.set_meta("memosprites_summoned", false)
	matvey.remove_meta("rimes_memosprite")
	matvey.remove_meta("hikari_memosprite")
	matvey.remove_meta("memosprite")
	matvey.remove_meta("active_memosprite")

	if bool(matvey.get_meta("e4_crit_applied", false)):
		matvey.stats.crit_rate = maxf(0.0, matvey.stats.crit_rate - 0.30)
		matvey.remove_meta("e4_crit_applied")

	if bm != null:
		update_passive_form_buffs(matvey, bm)
		bm.log_message("💀 Дух Памяти %s повержен! Навык E Матвея заблокирован — следующая Сверхспособность вновь призовёт духов!" % sprite.display_name)
		bm.unit_updated.emit(matvey)
		bm.action_order_changed.emit()

# -----------------------------------------------------------------------------
# ТАЛАНТ [УСИЛЕНИЕ]: РАЗДЕЛЕНИЕ ФИЗИЧЕСКОГО УРОНА
# Весь наносимый Матвеем ФИЗИЧЕСКИЙ урон разделяется на 2 отдельные атаки:
# 1) 50% физ. урон (Матвей)
# 2) 50% урон от пассивного духа памяти:
#    - Раймс: квантовый урон, игнор 20% защиты, считается атакой духа Раймса
#    - Хикари: мнимый урон, игнор 10% сопротивления, считается атакой духа Хикари
# -----------------------------------------------------------------------------
static func apply_talent_split_damage(matvey: CombatUnit, target: CombatUnit, mult: float, bm: BattleManager, action_tag: String, is_ultimate: bool = false) -> void:
	if not bool(matvey.get_meta("memosprites_summoned", false)):
		# До первого призыва духов — наносится обычный 100% физ. урон
		var res := bm.calc_dmg(matvey, target, mult, 0.0, false, 0.0, 0.0, is_ultimate, true, action_tag)
		var dmg: float = float(res.get("damage", 0.0))
		bm.deal_damage(target, dmg, matvey, CombatConstants.Element.PHYSICAL, bool(res.get("crit", false)), action_tag)
		_record_e2_damage(matvey, dmg)
		return

	var half_mult := mult * 0.50

	# Атака 1: 50% физ. урон от Матвея (расчет с физической стихией и бонусами физ. урона)
	var res_phys := bm.calc_dmg(matvey, target, half_mult, 0.0, false, 0.0, 0.0, is_ultimate, true, action_tag + "_phys_half")
	var dmg_phys: float = float(res_phys.get("damage", 0.0))
	bm.deal_damage(target, dmg_phys, matvey, CombatConstants.Element.PHYSICAL, bool(res_phys.get("crit", false)), action_tag + "_phys_half")
	_record_e2_damage(matvey, dmg_phys)

	if not target.is_alive():
		return

	# Атака 2: от пассивного духа памяти (расчет со стихией духа и его бонусами урона сфер)
	var active_name: String = String(matvey.get_meta("active_memosprite", "rimes"))
	if active_name == "hikari":
		# Пассивным является РАЙМС: 50% квантового урона, игнорирует 20% защиты
		var rimes := get_rimes_sprite(matvey, bm)
		var attacker_sprite: CombatUnit = rimes if rimes != null else matvey
		attacker_sprite.set_meta("def_ignore_bonus", 0.20)
		attacker_sprite.set_meta("current_attack_element", CombatConstants.Element.QUANTUM)
		var res_q := bm.calc_dmg(attacker_sprite, target, half_mult, 0.0, false, 0.0, 0.0, is_ultimate, true, "rimes_talent_quantum", half_mult * matvey.stats.atk)
		attacker_sprite.remove_meta("def_ignore_bonus")
		attacker_sprite.remove_meta("current_attack_element")
		var dmg_q: float = float(res_q.get("damage", 0.0))
		bm.deal_damage(target, dmg_q, attacker_sprite, CombatConstants.Element.QUANTUM, bool(res_q.get("crit", false)), "rimes_talent_quantum")
		_record_e2_damage(matvey, dmg_q)
		restore_matvey_energy_from_memosprite(bm, 5.0)
	else:
		# Пассивным является ХИКАРИ: 50% мнимого урона, игнорирует 10% сопротивления
		var hikari := get_hikari_sprite(matvey, bm)
		var attacker_sprite: CombatUnit = hikari if hikari != null else matvey
		attacker_sprite.set_meta("res_pen_bonus", 0.10)
		attacker_sprite.set_meta("current_attack_element", CombatConstants.Element.IMAGINARY)
		var res_i := bm.calc_dmg(attacker_sprite, target, half_mult, 0.0, false, 0.0, 0.0, is_ultimate, true, "hikari_talent_imaginary", half_mult * matvey.stats.atk)
		attacker_sprite.remove_meta("res_pen_bonus")
		attacker_sprite.remove_meta("current_attack_element")
		var dmg_i: float = float(res_i.get("damage", 0.0))
		bm.deal_damage(target, dmg_i, attacker_sprite, CombatConstants.Element.IMAGINARY, bool(res_i.get("crit", false)), "hikari_talent_imaginary")
		_record_e2_damage(matvey, dmg_i)
		restore_matvey_energy_from_memosprite(bm, 5.0)

# -----------------------------------------------------------------------------
# БАЗОВАЯ АТАКА (120% СА)
# -----------------------------------------------------------------------------
static func execute_basic_attack(matvey: CombatUnit, target: CombatUnit, bm: BattleManager) -> void:
	if matvey == null or target == null or not target.is_alive():
		return

	bm.log_message("⚔ %s использует Базовую атаку по %s!" % [matvey.display_name, target.display_name])
	bm.start_attack_action()

	apply_talent_split_damage(matvey, target, 1.20, bm, "basic_attack")
	ToughnessSystem.apply_weakness_hit(matvey, target, bm, 1.0)
	bm.finish_attack_action()

# -----------------------------------------------------------------------------
# НАВЫК Q [ВЗРЫВНАЯ АТАКА] (1 SP или 0 SP усиленный)
# Обычный: 200% СА цели, 100% СА двум соседям
# Усиленный: 350% СА цели, 120% СА двум соседям
# -----------------------------------------------------------------------------
static func execute_skill_q(matvey: CombatUnit, target: CombatUnit, bm: BattleManager) -> void:
	if matvey == null or target == null or not target.is_alive():
		return

	var is_enhanced: bool = bool(matvey.get_meta("enhanced_skill_q_ready", false))
	var mult_center := 3.50 if is_enhanced else 2.00
	var mult_adj := 1.20 if is_enhanced else 1.00

	if is_enhanced:
		bm.log_message("💥 %s применяет УСИЛЕННЫЙ Навык Q по %s (350%% / 120%%)!" % [matvey.display_name, target.display_name])
		matvey.remove_meta("enhanced_skill_q_ready")
	else:
		bm.log_message("💥 %s применяет Навык Q по %s (200%% / 100%%)!" % [matvey.display_name, target.display_name])

	bm.start_attack_action()

	# Центральная цель
	apply_talent_split_damage(matvey, target, mult_center, bm, "skill_q_center")
	ToughnessSystem.apply_weakness_hit(matvey, target, bm, 2.0)

	# Соседние цели
	var adjacent := bm.get_adjacent_enemies(target)
	for adj in adjacent:
		if adj != null and adj.is_alive():
			apply_talent_split_damage(matvey, adj, mult_adj, bm, "skill_q_adj")
			ToughnessSystem.apply_weakness_hit(matvey, adj, bm, 1.0)

	bm.finish_attack_action()

# -----------------------------------------------------------------------------
# СВЕРХСПОСОБНОСТЬ (190 ЭНЕРГИИ)
# Первое применение: призыв Раймса и Хикари
# Последующие: совместная атака 390% СА цели, 180% СА двум соседям:
#   - Если активен Раймс: атака становится [Групповой], Раймс наносит 110% СА всем
#   - Если активен Хикари: атака становится [Одиночной], урон от соседей перенаправляется в центр (750% СА),
#     создает зону «Олимп» на 120 AV
# -----------------------------------------------------------------------------
static func execute_ultimate(matvey: CombatUnit, target: CombatUnit, bm: BattleManager) -> void:
	if matvey == null:
		return

	var is_first_cast := not bool(matvey.get_meta("memosprites_summoned", false))
	if is_first_cast:
		_first_ultimate_summon(matvey, bm)
	else:
		_subsequent_ultimate_attack(matvey, target, bm)

	# За использование ульты дается +10% заряда духа памяти
	add_memosprite_charge(10.0, bm)

static func _first_ultimate_summon(matvey: CombatUnit, bm: BattleManager) -> void:
	bm.log_message("🕊 СВЕРХСПОСОБНОСТЬ: Матвей призывает двух Духов Памяти — «Раймс» и «Хикари»!")

	var rimes_def := create_rimes_definition(matvey)
	var hikari_def := create_hikari_definition(matvey)

	# Снапшот эффективных характеристик Матвея на момент спавна (включая реликвии, конус и активные баффы)
	var spawn_atk: float = bm.get_effective_atk_complete(matvey) if bm != null else matvey.stats.atk
	var spawn_spd: float = matvey.stats.get_effective_spd()
	var spawn_hp: float = matvey.stats.max_hp

	var rimes := MemospriteSystem.summon(matvey, rimes_def, bm)
	# Установка статов Раймса от характеристик Матвея на момент спавна: ХП 80%+640, СА 120%, СКР 80%
	rimes.stats.max_hp = spawn_hp * 0.80 + 640.0
	rimes.stats.hp = rimes.stats.max_hp
	rimes.stats.atk = spawn_atk * 1.20
	rimes.stats.spd = spawn_spd * 0.80
	rimes._base_spd = rimes.stats.spd
	rimes.set_meta("base_hp_original", rimes.stats.max_hp)
	rimes.set_meta("base_atk_original", rimes.stats.atk)
	rimes.set_meta("base_spd_original", rimes.stats.spd)
	rimes.recalculate_action_value()
	rimes.action_value = rimes.base_action_value
	rimes._av_initialized = true
	rimes.set_meta("owner_unit", matvey)
	setup_rimes_ai(rimes, matvey)

	# Хикари создается как второй спрайт (находится в пассивной форме)
	var hikari := Memosprite.new()
	hikari.init_from_definition(matvey, hikari_def)
	hikari.stats.max_hp = spawn_hp * 0.80 + 640.0
	hikari.stats.hp = hikari.stats.max_hp
	hikari.stats.atk = spawn_atk * 0.40
	hikari.stats.spd = spawn_spd * 1.60
	hikari._base_spd = hikari.stats.spd
	hikari.set_meta("base_hp_original", hikari.stats.max_hp)
	hikari.set_meta("base_atk_original", hikari.stats.atk)
	hikari.set_meta("base_spd_original", hikari.stats.spd)
	hikari.is_active = false
	hikari.appears_in_action_order = false
	hikari.action_value = INF
	hikari.set_meta("owner_unit", matvey)
	# Пассивный дух памяти НЕ находится на поле боя, на поле лишь 1 активный дух!
	setup_hikari_ai(hikari, matvey)

	for elem_meta in ["relic_phys_dmg_bonus", "relic_quantum_dmg_bonus", "relic_imaginary_dmg_bonus", "relic_dmg_bonus"]:
		if matvey.has_meta(elem_meta):
			rimes.set_meta(elem_meta, matvey.get_meta(elem_meta))
			hikari.set_meta(elem_meta, matvey.get_meta(elem_meta))

	matvey.set_meta("rimes_memosprite", rimes)
	matvey.set_meta("hikari_memosprite", hikari)
	matvey.set_meta("memosprites_summoned", true)
	matvey.set_meta("active_memosprite", "rimes")
	matvey.set_meta("memosprite", rimes)

	# E4: Пока призваны духи памяти, крит. шанс Матвея и духов повышен на 30%
	if matvey.eidolon >= 4:
		matvey.stats.crit_rate += 0.30
		matvey.set_meta("e4_crit_applied", true)
		rimes.stats.crit_rate += 0.30
		hikari.stats.crit_rate += 0.30
		bm.log_message("👑 Эйдолон 4: Крит. шанс Матвея и его духов памяти повышен на +30%!")

	# E2: Начало записи урона
	if matvey.eidolon >= 2:
		matvey.set_meta("e2_recording_active", true)
		matvey.set_meta("e2_recorded_damage", 0.0)
		bm.log_message("👑 Эйдолон 2: Активирована запись урона Матвея и его духов памяти!")

	# E6: Все противники навсегда получают статус «Выжигание»
	if matvey.eidolon >= 6:
		bm.log_message("👑 Эйдолон 6: Все противники навсегда получают статус «Выжигание»!")
		for enemy in bm.get_living_enemies():
			apply_scorch_burnout(enemy, 999, bm, true)

	update_passive_form_buffs(matvey, bm)
	bm.action_order_changed.emit()
	bm.unit_updated.emit(matvey)

static func _subsequent_ultimate_attack(matvey: CombatUnit, target: CombatUnit, bm: BattleManager) -> void:
	var living := bm.get_living_enemies()
	if living.is_empty():
		return

	if target == null or not target.is_alive():
		target = living[0]

	var active_name: String = String(matvey.get_meta("active_memosprite", "rimes"))
	var active_sprite := get_active_sprite(matvey, bm)

	bm.log_message("⚔ СВЕРХСПОСОБНОСТЬ: Совместная атака Матвея с Духом Памяти «%s» по %s!" % [active_sprite.display_name if active_sprite else active_name, target.display_name])
	bm.start_attack_action()

	if active_name == "rimes":
		# Вариант Раймса:
		# Матвей: 390% СА цели, 180% СА двум соседям (физ. урон, разделяемый талантом)
		apply_talent_split_damage(matvey, target, 3.90, bm, "ult_rimes_center", true)
		ToughnessSystem.apply_weakness_hit(matvey, target, bm, 3.0)

		var adjacent := bm.get_adjacent_enemies(target)
		for adj in adjacent:
			if adj != null and adj.is_alive():
				apply_talent_split_damage(matvey, adj, 1.80, bm, "ult_rimes_adj", true)
				ToughnessSystem.apply_weakness_hit(matvey, adj, bm, 1.5)

		# Раймс дополнительно наносит ВСЕМ противникам КВАНТОВЫЙ урон в размере 110% СА
		if active_sprite != null and active_sprite.is_alive():
			bm.log_message("🔮 Раймс наносит групповой квантовый урон (110%% СА) всем противникам!")
			for enemy in bm.get_living_enemies():
				var res_r := bm.calc_dmg(active_sprite, enemy, 1.10, 0.0, false, 0.0, 0.0, true, true, "rimes_ult_aoe")
				var dealt_r: float = float(res_r.get("damage", 0.0))
				bm.deal_damage(enemy, dealt_r, active_sprite, CombatConstants.Element.QUANTUM, bool(res_r.get("crit", false)), "rimes_ult_aoe")
				ToughnessSystem.apply_weakness_hit(active_sprite, enemy, bm, 1.0)
				_record_e2_damage(matvey, dealt_r)
			restore_matvey_energy_from_memosprite(bm, 10.0)

	else:
		# Вариант Хикари:
		# Одиночная атака, урон от соседних целей перенаправляется в центральную (390% + 180% + 180% = 750% СА)
		apply_talent_split_damage(matvey, target, 7.50, bm, "ult_hikari_single", true)
		ToughnessSystem.apply_weakness_hit(matvey, target, bm, 4.0)

	# E2: Дополнительный чистый урон от записанного значения
	if matvey.eidolon >= 2 and bool(matvey.get_meta("e2_recording_active", false)):
		var rec: float = float(matvey.get_meta("e2_recorded_damage", 0.0))
		if rec > 0.0 and target.is_alive():
			var extra_true := rec * 0.30
			bm.log_message("👑 Эйдолон 2: Сверхспособность дополнительно наносит 30%% от накопленного урона (%d чистым уроном)!" % int(extra_true))
			bm.deal_damage(target, extra_true, matvey, -1, false, "matvey_e2_pure_dmg")
			matvey.set_meta("e2_recorded_damage", rec * 0.20) # сброс 80%

	bm.finish_attack_action()

	if active_name == "hikari":
		# Создание зоны «Олимп» на 120 AV
		create_olymp_zone(matvey, bm)

# -----------------------------------------------------------------------------
# ЗОНА «ОЛИМП» (120 AV)
# Пока активна:
# - Противники получают 1 уровень «Призыва» за каждую полученную атаку
# - След 3: на союзников не может быть наложено замедление и эффекты контроля
# По истечению: каждый противник получает чистый урон a_n = n * (n + 9)% от СА Матвея
# -----------------------------------------------------------------------------
static func create_olymp_zone(matvey: CombatUnit, bm: BattleManager) -> void:
	# Удаляем старую зону, если была активна
	remove_existing_olymp_zone(bm)

	var olymp := CombatUnit.new()
	olymp.id = "olymp_zone_timer"
	olymp.display_name = "Зона «Олимп»"
	olymp.is_ally = true
	olymp.element = CombatConstants.Element.IMAGINARY
	olymp.stats.max_hp = 1.0
	olymp.stats.hp = 1.0
	olymp.stats.spd = 10000.0 / 120.0 # Ровно 120 AV
	olymp._base_spd = olymp.stats.spd
	olymp.action_value = 120.0
	olymp.base_action_value = 120.0
	olymp.set_meta("matvey_owner", matvey)

	bm.sanguinia_summons.append(olymp)
	bm.set_meta("is_olymp_zone_active", true)
	if matvey != null:
		matvey.set_meta("is_olymp_zone_active", true)
		matvey.set_meta("olymp_zone_timer_unit", olymp)
	bm.log_message("🏛 Хикари создает Зону «Олимп» на 120 индексов действия!")
	bm.action_order_changed.emit()

static func is_olymp_zone_active(bm: BattleManager) -> bool:
	if bm == null:
		return false
	return bool(bm.get_meta("is_olymp_zone_active", false))

static func remove_existing_olymp_zone(bm: BattleManager) -> void:
	if bm == null:
		return
	bm.remove_meta("is_olymp_zone_active")
	var matvey := get_matvey_unit(bm)
	if matvey != null:
		matvey.remove_meta("is_olymp_zone_active")
		matvey.remove_meta("olymp_zone_timer_unit")
	var to_erase: Array[CombatUnit] = []
	for s in bm.sanguinia_summons:
		if s != null and s.id == "olymp_zone_timer":
			to_erase.append(s)
	for e in to_erase:
		bm.sanguinia_summons.erase(e)

static func settle_olymp_zone(olymp: CombatUnit, bm: BattleManager) -> void:
	var matvey: CombatUnit = (olymp.get_meta("matvey_owner") as CombatUnit) if olymp.has_meta("matvey_owner") else null
	if matvey == null:
		matvey = get_matvey_unit(bm)

	bm.log_message("🏛 [ИТОГ ЗОНЫ «ОЛИМП»] Таймер истек! Расчет чистого урона статуса «Призыв»:")
	bm.remove_meta("is_olymp_zone_active")
	if matvey != null:
		matvey.remove_meta("is_olymp_zone_active")
		matvey.remove_meta("olymp_zone_timer_unit")

	var matvey_atk := matvey.stats.atk if matvey != null else 1250.0

	var sg_bonus: float = 0.0
	if bm.get_radiance_count() >= 2 and bm.get_chosen_star_guide() == ID:
		sg_bonus = 3.0 if bm.get_radiance_count() >= 3 else 2.0

	for enemy in bm.get_living_enemies():
		var stacks := int(enemy.get_meta("olymp_summon_stacks", 0))
		if stacks > 0:
			# Базовая прогрессия: 10% + 3.5% (+2%/+3% от Звёздного проводника Матвея) за каждый предыдущий уровень
			var step_pct := 3.5 + sg_bonus
			var mult_pct := float(stacks) * (10.0 + step_pct * float(stacks - 1) * 0.5) * 0.01
			var pure_dmg := matvey_atk * mult_pct
			bm.log_message("⚡ Враг %s (уровни «Призыва»: %d) получает чистый урон: %.1f%% СА (%d)!" % [enemy.display_name, stacks, mult_pct * 100.0, int(pure_dmg)])
			bm.deal_damage(enemy, pure_dmg, matvey if matvey else olymp, -1, false, "olymp_zone_settlement")
			if matvey != null:
				_record_e2_damage(matvey, pure_dmg)
			enemy.remove_meta("olymp_summon_stacks")

	bm.sanguinia_summons.erase(olymp)
	bm._end_turn(olymp)

# -----------------------------------------------------------------------------
# ДЕБАФФ «ВЫЖИГАНИЕ»
# Накладывается Хикари на 1 ход (или навсегда при Е6).
# Скорость противника понижается на 20%, получаемый финальный урон повышается на 15%.
# Когда духи памяти наносят урон, получает 12% чистого урона от урона духов.
# -----------------------------------------------------------------------------
static func apply_scorch_burnout(enemy: CombatUnit, turns: int, bm: BattleManager, is_permanent: bool = false) -> void:
	if enemy == null or not enemy.is_alive():
		return

	if not enemy.has_meta("scorch_burnout_active"):
		enemy.set_meta("scorch_burnout_active", true)
		enemy.add_speed_modifier(-0.20, 0.0) # -20% Скорости
		enemy.recalculate_action_value()

	enemy.set_meta("scorch_burnout_turns", turns)
	enemy.set_meta("scorch_burnout_skip_tick", false)
	if is_permanent:
		enemy.set_meta("scorch_burnout_permanent", true)
		bm.log_message("🔥 На %s навсегда наложен статус «Выжигание» (-20%% СКР, +15%% получ. урона, 12%% чистый урон от духов)!" % enemy.display_name)
	else:
		bm.log_message("🔥 На %s наложен статус «Выжигание» на %d х. (-20%% СКР, +15%% получ. урона, 12%% чистый урон от духов)!" % [enemy.display_name, turns])
	bm.unit_updated.emit(enemy)

static func check_scorch_burnout_turn_end(enemy: CombatUnit, bm: BattleManager) -> void:
	if enemy == null or not enemy.has_meta("scorch_burnout_turns"):
		return
	if bool(enemy.get_meta("scorch_burnout_permanent", false)):
		return

	if enemy.get_meta("scorch_burnout_skip_tick", false):
		enemy.set_meta("scorch_burnout_skip_tick", false)
		return

	var t := int(enemy.get_meta("scorch_burnout_turns", 0)) - 1
	enemy.set_meta("scorch_burnout_turns", t)
	if t <= 0:
		enemy.remove_meta("scorch_burnout_turns")
		enemy.remove_meta("scorch_burnout_active")
		enemy.remove_speed_modifier(-0.20, 0.0)
		enemy.recalculate_action_value()
		bm.log_message("🔥 Статус «Выжигание» на %s рассеялся." % enemy.display_name)
		bm.unit_updated.emit(enemy)

# -----------------------------------------------------------------------------
# НАВЫК ДУХА ПАМЯТИ: РАЙМС (ХОД)
# "Соскучились?": наносит цели с наибольшим ХП 310% СА Quantum, 180% СА двум соседям
# -----------------------------------------------------------------------------
static func execute_rimes_normal_skill(rimes: Memosprite, target: CombatUnit, bm: BattleManager) -> void:
	var living := bm.get_living_enemies()
	if living.is_empty():
		return

	if target == null or not target.is_alive():
		var highest_hp := -1.0
		for e in living:
			if e != null and e.is_alive() and e.stats.hp > highest_hp:
				highest_hp = e.stats.hp
				target = e
	if target == null:
		return

	bm.log_message("🔮 Ход Раймса: «Соскучились?» по %s (320%% / 210%%)!" % target.display_name)
	bm.start_attack_action()

	var res_c := bm.calc_dmg(rimes, target, 3.20)
	var dmg_c: float = float(res_c.get("damage", 0.0))
	bm.deal_damage(target, dmg_c, rimes, CombatConstants.Element.QUANTUM, bool(res_c.get("crit", false)), "rimes_skill_center")
	ToughnessSystem.apply_weakness_hit(rimes, target, bm, 2.0)
	var matvey := get_matvey_unit(bm)
	if matvey != null:
		_record_e2_damage(matvey, dmg_c)

	var adjacent := bm.get_adjacent_enemies(target)
	for adj in adjacent:
		if adj != null and adj.is_alive():
			var res_a := bm.calc_dmg(rimes, adj, 2.10)
			var dmg_a: float = float(res_a.get("damage", 0.0))
			bm.deal_damage(adj, dmg_a, rimes, CombatConstants.Element.QUANTUM, bool(res_a.get("crit", false)), "rimes_skill_adj")
			ToughnessSystem.apply_weakness_hit(rimes, adj, bm, 1.0)
			if matvey != null:
				_record_e2_damage(matvey, dmg_a)

	bm.finish_attack_action()
	restore_matvey_energy_from_memosprite(bm, 10.0)

# -----------------------------------------------------------------------------
# НАВЫК ДУХА ПАМЯТИ: ХИКАРИ (ХОД)
# "Ослепим врагов": накладывает «Выжигание» на 1 ход и наносит 150% СА Imaginary цели с наивысшим ХП
# -----------------------------------------------------------------------------
static func execute_hikari_normal_skill(hikari: Memosprite, target: CombatUnit, bm: BattleManager) -> void:
	var living := bm.get_living_enemies()
	if living.is_empty():
		return

	if target == null or not target.is_alive():
		var highest_hp := -1.0
		for e in living:
			if e != null and e.is_alive() and e.stats.hp > highest_hp:
				highest_hp = e.stats.hp
				target = e
	if target == null:
		return

	bm.log_message("☀️ Ход Хикари: «Ослепим врагов» по %s (150%% СА + Выжигание)!" % target.display_name)
	bm.start_attack_action()

	var matvey := get_matvey_unit(bm)
	var is_perm: bool = (matvey != null and matvey.eidolon >= 6)
	apply_scorch_burnout(target, 1 if not is_perm else 999, bm, is_perm)

	var res_c := bm.calc_dmg(hikari, target, 1.50)
	var dmg_c: float = float(res_c.get("damage", 0.0))
	bm.deal_damage(target, dmg_c, hikari, CombatConstants.Element.IMAGINARY, bool(res_c.get("crit", false)), "hikari_skill")
	ToughnessSystem.apply_weakness_hit(hikari, target, bm, 2.0)
	if matvey != null:
		_record_e2_damage(matvey, dmg_c)

	bm.finish_attack_action()
	restore_matvey_energy_from_memosprite(bm, 10.0)

# -----------------------------------------------------------------------------
# AI НАСТРОЙКИ ДЛЯ ДУХОВ ПАМЯТИ
# -----------------------------------------------------------------------------
static func setup_rimes_ai(sprite: Memosprite, _owner: CombatUnit) -> void:
	if sprite == null:
		return
	if sprite.ai_controller != null:
		sprite.ai_controller.clear_rules()
		var special_rule := MemospriteAI.ActionRule.new(
			"rimes_special_skill",
			200,
			Callable(MatveySkyGuardianAbilities, "can_rimes_special"),
			Callable(MatveySkyGuardianAbilities, "execute_rimes_special_skill"),
			Callable(MatveySkyGuardianAbilities, "select_default_target")
		)
		sprite.ai_controller.add_rule(special_rule)
		var rule := MemospriteAI.ActionRule.new(
			"rimes_auto_skill",
			100,
			Callable(MatveySkyGuardianAbilities, "can_rimes_act"),
			Callable(MatveySkyGuardianAbilities, "execute_rimes_normal_skill"),
			Callable(MatveySkyGuardianAbilities, "select_default_target")
		)
		sprite.ai_controller.add_rule(rule)

static func setup_hikari_ai(sprite: Memosprite, _owner: CombatUnit) -> void:
	if sprite == null:
		return
	if sprite.ai_controller != null:
		sprite.ai_controller.clear_rules()
		var special_rule := MemospriteAI.ActionRule.new(
			"hikari_special_skill",
			200,
			Callable(MatveySkyGuardianAbilities, "can_hikari_special"),
			Callable(MatveySkyGuardianAbilities, "execute_hikari_special_skill"),
			Callable(MatveySkyGuardianAbilities, "select_matvey_target")
		)
		sprite.ai_controller.add_rule(special_rule)
		var rule := MemospriteAI.ActionRule.new(
			"hikari_auto_skill",
			100,
			Callable(MatveySkyGuardianAbilities, "can_hikari_act"),
			Callable(MatveySkyGuardianAbilities, "execute_hikari_normal_skill"),
			Callable(MatveySkyGuardianAbilities, "select_default_target")
		)
		sprite.ai_controller.add_rule(rule)

static func can_rimes_special(sprite: Memosprite, _bm: BattleManager) -> bool:
	return sprite.is_active and bool(sprite.get_meta("special_skill_ready", false))

static func can_hikari_special(sprite: Memosprite, _bm: BattleManager) -> bool:
	return sprite.is_active and bool(sprite.get_meta("special_skill_ready", false))

static func can_rimes_act(sprite: Memosprite, _bm: BattleManager) -> bool:
	return sprite.is_active and not bool(sprite.get_meta("special_skill_ready", false))

static func can_hikari_act(sprite: Memosprite, _bm: BattleManager) -> bool:
	return sprite.is_active and not bool(sprite.get_meta("special_skill_ready", false))

static func select_matvey_target(_sprite: Memosprite, bm: BattleManager) -> CombatUnit:
	var matvey := get_matvey_unit(bm)
	if matvey != null and matvey.eidolon >= 1:
		var highest_atk := -1.0
		var best_ally: CombatUnit = matvey
		for a in bm.allies:
			if a != null and a.is_alive() and a.stats.atk > highest_atk:
				highest_atk = a.stats.atk
				best_ally = a
		return best_ally
	return matvey

static func select_default_target(_sprite: Memosprite, bm: BattleManager) -> CombatUnit:
	if bm == null:
		return null
	var living := bm.get_living_enemies()
	if living.is_empty():
		return null
	var best: CombatUnit = null
	var max_hp := -1.0
	for e in living:
		if e != null and e.is_alive() and e.stats.hp > max_hp:
			max_hp = e.stats.hp
			best = e
	return best

# -----------------------------------------------------------------------------
# СЛЕД 2: ВЗАИМОДЕЙСТВИЕ С ДЕВОЙ ЛУНЫ
# Не накапливает удары, но проводит совместную атаку (40% физ., 20% квант., 100% мним.)
# -----------------------------------------------------------------------------
static func on_moon_maiden_action(bm: BattleManager) -> void:
	var matvey := get_matvey_unit(bm)
	if matvey == null or not matvey.is_alive():
		return
	if not bool(matvey.get_meta("memosprites_summoned", false)):
		return

	var rimes := get_rimes_sprite(matvey, bm)
	var hikari := get_hikari_sprite(matvey, bm)
	if (rimes == null or not rimes.is_alive()) and (hikari == null or not hikari.is_alive()):
		return

	var living := bm.get_living_enemies()
	if living.is_empty():
		return

	bm.log_message("🌙 След 2: Матвей, Раймс и Хикари проводят совместную атаку с Девой луны!")
	bm.start_attack_action()

	for enemy in living:
		if not enemy.is_alive():
			continue

		# Матвей: 40% СА физ. урон (разделяется талантом 50/50)
		apply_talent_split_damage(matvey, enemy, 0.40, bm, "moon_maiden_matvey")

		# Раймс: 20% СА квант. урон
		if rimes != null and rimes.is_alive() and enemy.is_alive():
			var res_r := bm.calc_dmg(rimes, enemy, 0.20, 0.0, false, 0.0, 0.0, false, true, "moon_maiden_rimes")
			var dmg_r: float = float(res_r.get("damage", 0.0))
			bm.deal_damage(enemy, dmg_r, rimes, CombatConstants.Element.QUANTUM, bool(res_r.get("crit", false)), "moon_maiden_rimes")
			ToughnessSystem.apply_weakness_hit(rimes, enemy, bm, 0.5)
			_record_e2_damage(matvey, dmg_r)

		# Хикари: 100% СА мним. урон
		if hikari != null and hikari.is_alive() and enemy.is_alive():
			var res_h := bm.calc_dmg(hikari, enemy, 1.00, 0.0, false, 0.0, 0.0, false, true, "moon_maiden_hikari")
			var dmg_h: float = float(res_h.get("damage", 0.0))
			bm.deal_damage(enemy, dmg_h, hikari, CombatConstants.Element.IMAGINARY, bool(res_h.get("crit", false)), "moon_maiden_hikari")
			ToughnessSystem.apply_weakness_hit(hikari, enemy, bm, 1.0)
			_record_e2_damage(matvey, dmg_h)

	bm.finish_attack_action()
	restore_matvey_energy_from_memosprite(bm, 5.0)

# -----------------------------------------------------------------------------
# ТЕХНИКА: АТАКУЮЩАЯ
# Наносит всем противникам 160% СА Физического урона и восстанавливает 20% макс. энергии
# -----------------------------------------------------------------------------
static func execute_technique(matvey: CombatUnit, bm: BattleManager) -> void:
	if matvey == null or bm == null:
		return

	bm.log_message("🥋 Техника Матвея: Наносит 160%% СА всем врагам и восстанавливает 20%% энергии (38 ед.)!")
	bm.gain_energy_with_err(matvey, matvey.max_energy * 0.20)

	for enemy in bm.get_living_enemies():
		if enemy != null and enemy.is_alive():
			var res := bm.calc_dmg(matvey, enemy, 1.60)
			var dmg_val: float = float(res.get("damage", 0.0))
			bm.deal_damage(enemy, dmg_val, matvey, CombatConstants.Element.PHYSICAL, bool(res.get("crit", false)), "technique_damage")
			ToughnessSystem.apply_weakness_hit(matvey, enemy, bm, 2.0)

# -----------------------------------------------------------------------------
# E2 ХЕЛПЕР ЗАПИСИ УРОНА
# -----------------------------------------------------------------------------
static func _record_e2_damage(matvey: CombatUnit, dmg: float) -> void:
	if matvey != null and matvey.eidolon >= 2 and bool(matvey.get_meta("e2_recording_active", false)) and dmg > 0.0:
		var current: float = float(matvey.get_meta("e2_recorded_damage", 0.0))
		matvey.set_meta("e2_recorded_damage", current + dmg)
