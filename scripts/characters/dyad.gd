class_name DyadAbilities
extends RefCounted

## Диада (Милена: Хранитель небес и её дух памяти Катарина: Хранитель небес)
## Элемент: Ветряной (WIND)
## Путь: Память (REMEMBRANCE)
## Роль: Хиллер с уроном. Фракция: Хранители небес.
## Особенность: Высокая базовая скорость (128).

const ID: String = "dyad"
const MAX_ENERGY: float = 170.0
const KATARINA_DEF_ID: String = "katarina_sky_guardian"

static func create_unit(eidolon: int = 0) -> CombatUnit:
	var unit := CombatUnit.new()
	unit.setup_from_template({
		"id": ID,
		"name": "Диада",
		"element": CombatConstants.Element.WIND,
		"path": CombatConstants.Path.REMEMBRANCE,
		"is_ally": true,
		"eidolon": eidolon,
		"max_energy": MAX_ENERGY,
		"stats": {
			"hp": 3300,
			"atk": 1400,
			"def": 800,
			"spd": 128, # Особенность: Высокая базовая скорость (128)
			"crit_rate": 0.05,
			"crit_dmg": 0.50,
			"effect_hit_rate": 0.0,
			"effect_res": 0.0,
			"break_effect": 0.0,
			"weakness_efficiency": 0.0,
			"damage_bonus": 0.0,
		},
	})
	unit.display_name = "Милена • Хранитель небес"
	unit.max_energy = MAX_ENERGY
	unit.energy = 0.0
	unit.set_meta("is_milena_sky_guardian", true)
	unit.set_meta("observer_stacks", 0)
	unit.set_meta("navigational_signal_turns", 0)
	
	# След 1: Сопротивление эффектам Диады повышается на 50%
	unit.stats.effect_res += 0.50
	
	# Эйдолон 1: Крит. шанс Диады повышается на 100%
	if eidolon >= 1:
		unit.stats.crit_rate += 1.00
		
	return unit

static func create_katarina_definition(owner_unit: CombatUnit) -> MemospriteDefinition:
	var def := MemospriteDefinition.new()
	def.id = KATARINA_DEF_ID
	def.display_name = "Катарина • Хранитель небес"
	def.element = CombatConstants.Element.WIND
	def.path = CombatConstants.Path.REMEMBRANCE
	
	# Дух памяти Катарина имеет другие характеристики:
	# Макс. ХП = 50% от макс. ХП Милены.
	# Скорость = 90% от скорости Милены.
	# Все эти характеристики считаются от характеристик В НАЧАЛЕ боя.
	def.hp_mode = MemospriteDefinition.HpMode.OWNER_SCALING
	def.hp_coefficient = 0.50
	def.hp_flat = 0.0
	
	def.speed_mode = MemospriteDefinition.SpeedMode.OWNER_SCALING
	def.speed_coefficient = 0.90
	
	def.charge_enabled = false
	
	# Характеристики наследуются
	def.inherits_defense = true
	def.inherits_crit_rate = true
	def.inherits_crit_damage = true
	def.inherits_break_effect = true
	def.inherits_damage_bonus = true
	def.inherits_effect_res = true
	def.inherits_effect_hit_rate = true
	def.inherits_speed = false
	def.inherits_hp = false
	def.inherits_attack = false # СА рассчитывается по специальной формуле
	
	def.skill_name = "Навык духа памяти"
	def.talent_name = "Талант духа памяти"
	
	def.skill_callable = Callable(DyadAbilities, "execute_katarina_skill")
	def.talent_callable = Callable(DyadAbilities, "on_katarina_talent")
	
	return def

static func setup_katarina_initial_stats(katarina: Memosprite, milena: CombatUnit) -> void:
	if katarina == null or milena == null:
		return
	
	katarina.display_name = "Катарина • Хранитель небес"
	katarina.set_meta("is_katarina_sky_guardian", true)
	katarina.set_meta("owner_unit", milena)
	
	# Формула СА: 170% от СА Милены + 40% от макс. ХП Милены (от начальных статов)
	var base_milena_atk: float = milena.stats.atk
	var base_milena_hp: float = milena.stats.max_hp
	var calc_atk: float = base_milena_atk * 1.40 + base_milena_hp * 0.32
	katarina.stats.atk = calc_atk
	katarina.set_meta("base_calculated_atk", calc_atk)
	
	# Формула ХП: 50% от макс. ХП Милены
	var calc_hp: float = base_milena_hp * 0.50
	katarina.stats.max_hp = calc_hp
	katarina.stats.hp = calc_hp
	katarina.set_meta("base_calculated_hp", calc_hp)
	
	# Скорость: 90% от скорости Милены
	var calc_spd: float = milena.stats.spd * 0.90
	katarina.stats.spd = calc_spd
	katarina._base_spd = calc_spd
	katarina.set_meta("base_calculated_spd", calc_spd)
	
	# След 1: Сопротивление эффектам Диады повышается на 50%
	katarina.stats.effect_res = milena.stats.effect_res
	
	# Эйдолон 1: Крит. шанс Диады повышается на 100%
	if milena.eidolon >= 1:
		katarina.stats.crit_rate = milena.stats.crit_rate
		
	# Применение Следа 3 (если скорость Милены превышает 200)
	check_and_apply_trace_3(milena, katarina)
	if milena != null:
		var tango_stacks := int(milena.get_meta("tango_contemplation_stacks", 0))
		if tango_stacks > 0:
			katarina.set_meta("tango_contemplation_stacks", tango_stacks)
			katarina.set_meta("lc_atk_pct_bonus", tango_stacks * 0.10)
		if milena.has_meta("tango_max_contemplation_active"):
			katarina.set_meta("tango_max_contemplation_active", true)
			katarina.stats.damage_bonus += 0.15
	
	# Настройка AI
	setup_katarina_ai(katarina, milena)

static func check_and_apply_trace_3(milena: CombatUnit, katarina: Memosprite) -> void:
	if milena == null:
		return
	var eff_spd := milena.stats.get_effective_spd()
	if eff_spd > 200.0:
		if not milena.has_meta("dyad_trace3_active"):
			milena.set_meta("dyad_trace3_active", true)
			# Макс. ХП Милены повышается на 20%
			milena.stats.max_hp *= 1.20
			milena.stats.hp = minf(milena.stats.hp * 1.20, milena.stats.max_hp)
			if katarina != null and katarina.is_alive():
				katarina.stats.atk *= 1.20
	else:
		if milena.has_meta("dyad_trace3_active"):
			milena.remove_meta("dyad_trace3_active")
			milena.stats.max_hp /= 1.20
			milena.stats.hp = minf(milena.stats.hp, milena.stats.max_hp)
			if katarina != null and katarina.is_alive():
				katarina.stats.atk /= 1.20

static func update_katarina_stats(milena: CombatUnit, katarina: Memosprite) -> void:
	if milena == null or katarina == null:
		return
	var base_milena_atk: float = milena.stats.atk
	var base_milena_hp: float = milena.stats.max_hp
	var calc_atk: float = base_milena_atk * 1.40 + base_milena_hp * 0.32
	var calc_hp: float = base_milena_hp * 0.50
	var calc_spd: float = milena.stats.spd * 0.90
	
	katarina.stats.atk = calc_atk
	katarina.stats.max_hp = calc_hp
	katarina.stats.hp = minf(katarina.stats.hp, katarina.stats.max_hp)
	katarina.stats.spd = calc_spd
	katarina._base_spd = calc_spd
	
	check_and_apply_trace_3(milena, katarina)
	if milena != null:
		var tango_stacks := int(milena.get_meta("tango_contemplation_stacks", 0))
		if tango_stacks > 0:
			katarina.set_meta("tango_contemplation_stacks", tango_stacks)
			katarina.set_meta("lc_atk_pct_bonus", tango_stacks * 0.10)
		if milena.has_meta("tango_max_contemplation_active"):
			katarina.set_meta("tango_max_contemplation_active", true)
			katarina.stats.damage_bonus += 0.15

static func get_dyad_unit(bm: BattleManager) -> CombatUnit:
	if bm == null:
		return null
	for ally in bm.allies:
		if ally != null and ally.is_alive() and ally.id == ID:
			return ally
	return null

static func get_katarina_sprite(milena: CombatUnit, bm: BattleManager) -> Memosprite:
	if milena == null or bm == null:
		return null
	var sprite := MemospriteSystem.get_sprite(milena, bm)
	if sprite != null and (sprite.id == "katarina_sky_guardian_memosprite" or (sprite.definition != null and sprite.definition.id == KATARINA_DEF_ID)):
		return sprite
	for m in bm.memosprites:
		if m != null and m.owner == milena and (m.id == "katarina_sky_guardian_memosprite" or (m.definition != null and m.definition.id == KATARINA_DEF_ID)):
			return m
	return null

static func setup_katarina_ai(sprite: Memosprite, _owner: CombatUnit) -> void:
	if sprite == null:
		return
	if sprite.ai_controller != null:
		sprite.ai_controller.clear_rules()
		var rule := MemospriteAI.ActionRule.new(
			"katarina_auto_skill",
			100,
			Callable(DyadAbilities, "can_katarina_act"),
			Callable(DyadAbilities, "execute_katarina_skill"),
			Callable(DyadAbilities, "select_katarina_target")
		)
		sprite.ai_controller.add_rule(rule)

static func can_katarina_act(_sprite: Memosprite, _bm: BattleManager) -> bool:
	return true

## Выбор центрального врага по приоритету:
## 1. Враг, которого в последний раз атаковала Милена: Хранитель небес.
## 2. Враг, который был атакован Катариной: Хранителем небес в прошлый раз (если ещё жив).
## 3. Враг с наибольшим текущим хп.
static func select_katarina_target(sprite: Memosprite, bm: BattleManager) -> CombatUnit:
	if bm == null:
		return null
	var enemies := bm.get_living_enemies()
	if enemies.is_empty():
		return null
		
	var owner_unit: CombatUnit = sprite.owner if sprite != null else null
	if owner_unit != null and owner_unit.has_meta("last_attacked_enemy"):
		var last_m: CombatUnit = owner_unit.get_meta("last_attacked_enemy")
		if last_m != null and last_m.is_alive() and last_m in enemies:
			return last_m
			
	if sprite != null and sprite.has_meta("last_attacked_enemy"):
		var last_k: CombatUnit = sprite.get_meta("last_attacked_enemy")
		if last_k != null and last_k.is_alive() and last_k in enemies:
			return last_k
			
	var best_target: CombatUnit = null
	var max_hp: float = -1.0
	for e in enemies:
		if e != null and e.is_alive() and e.stats.hp > max_hp:
			max_hp = e.stats.hp
			best_target = e
	return best_target if best_target != null else enemies[0]

static func on_katarina_talent(_sprite: Memosprite, _ally: CombatUnit, _amount: float, _bm: BattleManager) -> void:
	pass

## Расчёт исходящего исцеления Диады с учётом Следа 2 и Следа 3
static func calculate_dyad_heal(milena: CombatUnit, target: CombatUnit, base_heal: float) -> float:
	var mult: float = 1.0
	if milena == null:
		return base_heal
		
	# След 2: В состоянии Навигационный сигнал исходящее исцеление Диады
	# союзников с текущим ХП ниже или равным 50% от их макс. ХП повышается на 25%.
	if is_navigational_signal_active(milena):
		if target != null and target.stats.max_hp > 0.0 and (target.stats.hp / target.stats.max_hp) <= 0.50:
			mult += 0.25
			
	# След 3: За каждую 1 ед. скорости Милены, превышающую 200, исходящее исцеление
	# повышается на 1%. Эффект может засчитывать до 200 ед. скорости (макс +200%).
	var eff_spd := milena.stats.get_effective_spd()
	if eff_spd > 200.0:
		var excess := minf(eff_spd - 200.0, 200.0)
		mult += excess * 0.01
		
	# Самоисцеление Диады: входящее исцеление Милены от собственных умений повышено на +30%
	if target == milena:
		mult += 0.30

	# Световой конус «Танго спасителей мира»: при 5 зарядах Созерцания исходящее исцеление +25%
	if milena.has_meta("tango_max_contemplation_active"):
		mult += 0.25
		
	return base_heal * mult

## Снятие по 1 ослаблению со всех союзников и исцеление Милены (След 1)
static func apply_trace_1_dispel(milena: CombatUnit, bm: BattleManager) -> void:
	if bm == null:
		return
	var targets: Array = bm.get_all_allies_and_memosprites(true)
	for ally in targets:
		if ally != null and ally.is_alive():
			if ally.statuses != null:
				if ally.statuses.cleanse_one():
					bm.unit_updated.emit(ally)
			if ally is Memosprite:
				MemospriteSystem.dispel_crowd_control(ally as Memosprite)
	bm.log_message("🕊 След 1 Диады: снято по 1 ослаблению со всех союзников!")
	if milena != null and milena.is_alive():
		var heal_val := milena.stats.max_hp * 0.065 + 160.0
		bm.heal_unit(milena, heal_val)
		bm.log_message("💚 След 1 Диады: Милена восстановила %d ХП (6.5%% макс. ХП + 160)!" % int(heal_val))

# ==============================================================================
# 1. БАЗОВАЯ АТАКА [Одиночная атака]
# Наносит 45% от макс. ХП Милены ветряного урона выбранному противнику.
# ==============================================================================
static func execute_basic_attack(attacker: CombatUnit, target: CombatUnit, bm: BattleManager) -> void:
	if target == null:
		var enemies := bm.get_living_enemies()
		if not enemies.is_empty():
			target = enemies[0]
	if target == null:
		return

	# Урон: 45% от макс. ХП Милены
	var raw_dmg := attacker.stats.max_hp * 0.45
	var res := bm.calc_dmg(attacker, target, 0.45, 0.0, false, 0.0, 0.0, false, true, "Basic")
	var dmg: float = float(res.get("damage", raw_dmg))
	bm.deal_damage(target, dmg, attacker, attacker.element, bool(res.get("crit", false)), "Basic")
	ToughnessSystem.apply_weakness_hit(attacker, target, bm, 10.0 / 30.0)
	
	attacker.set_meta("last_attacked_enemy", target)
	bm.gain_skill_point()
	bm.gain_energy_with_err(attacker, 20.0)
	bm.log_message("🌪 %s использует Базовую атаку по %s: %d ветряного урона (45%% макс. ХП)!" % [
		attacker.display_name, target.display_name, int(dmg)
	])
	
	_trigger_cone_and_e2_attack_proc(attacker, bm)
	_trigger_cone_action_effect(attacker, bm)

# ==============================================================================
# 2. НАВЫК Q - 1 SP [Восстановление]
# Восстанавливает всем союзникам HP, равное 10.5% от макс. ХП Милены плюс 210 ед.
# ==============================================================================
static func execute_skill_q(attacker: CombatUnit, bm: BattleManager) -> void:
	# Снятие 1 ослабления (След 1)
	apply_trace_1_dispel(attacker, bm)
	
	var targets: Array = bm.get_all_allies_and_memosprites(true)
	var base_heal_amount := attacker.stats.max_hp * 0.105 + 210.0
	
	for ally in targets:
		if ally != null and ally.is_alive():
			var heal_amt := base_heal_amount + (attacker.stats.max_hp * 0.06 if ally == attacker else 0.0)
			var effective_heal := calculate_dyad_heal(attacker, ally, heal_amt)
			bm.heal_unit(ally, effective_heal)
			
	bm.gain_energy_with_err(attacker, 30.0)
	bm.log_message("💚 %s использует Навык Q: Восстановление всей команды на %d ХП (10.5%% макс. ХП + 210)!" % [
		attacker.display_name, int(base_heal_amount)
	])
	
	_trigger_cone_action_effect(attacker, bm)

# ==============================================================================
# 3. НАВЫК E - 2 SP [Призыв]
# Призывает духа памяти Катарина: Хранитель небес.
# Если Катарина уже призвана, продвигает её действие на 100% и восстанавливает 60% макс. ХП.
# ==============================================================================
static func execute_skill_e(attacker: CombatUnit, bm: BattleManager) -> void:
	# Снятие 1 ослабления (След 1)
	apply_trace_1_dispel(attacker, bm)
	
	var katarina := get_katarina_sprite(attacker, bm)
	var is_already_summoned := katarina != null and katarina.is_alive()

	# Самоисцеление Милены при применении Навыка E (12% макс. ХП)
	var self_e_heal := calculate_dyad_heal(attacker, attacker, attacker.stats.max_hp * 0.12)
	bm.heal_unit(attacker, self_e_heal)
	
	if not is_already_summoned:
		var def := create_katarina_definition(attacker)
		katarina = MemospriteSystem.summon(attacker, def, bm)
		setup_katarina_initial_stats(katarina, attacker)
		bm.log_message("🕊 Навык E: Милена призывает духа памяти «Катарина • Хранитель небес»!")
	else:
		# Если уже призвана: продвигает действие на 100% и восстанавливает 75% от своего макс. ХП
		MemospriteSystem.advance_action(katarina, 100.0, bm)
		var heal_val := katarina.stats.max_hp * 0.75
		bm.heal_unit(katarina, heal_val)
		bm.log_message("🕊 Навык E: Катарина продвинута на 100%% и восстановила %d ХП (75%% макс. ХП)!" % int(heal_val))
		
	# Талант духа памяти: следующая атака Катарины заменяется «Навигационным сигналом»
	katarina.set_meta("pending_navigational_signal", true)
	bm.log_message("🧭 Талант духа памяти: в следующий свой ход Катарина вознесёт меч и активирует «Навигационный сигнал»!")
	
	bm.gain_energy_with_err(attacker, 30.0)
	bm.unit_updated.emit(attacker)
	if katarina != null:
		bm.unit_updated.emit(katarina)
		
	_trigger_cone_action_effect(attacker, bm)

# ==============================================================================
# 4. СВЕРХСПОСОБНОСТЬ (170 Energy) [Одиночная атака]
# ==============================================================================
static func start_ultimate_sequence(attacker: CombatUnit, target: CombatUnit, bm: BattleManager) -> void:
	# Призывает Катарину, если не призвана. Иначе восстанавливает 35% макс. ХП + 400.
	var katarina := get_katarina_sprite(attacker, bm)
	if katarina == null or not katarina.is_alive():
		var def := create_katarina_definition(attacker)
		katarina = MemospriteSystem.summon(attacker, def, bm)
		setup_katarina_initial_stats(katarina, attacker)
		bm.log_message("🌌 Сверхспособность Диады: Катарина призвана на поле боя!")
	else:
		var heal_val := katarina.stats.max_hp * 0.45 + 520.0
		bm.heal_unit(katarina, heal_val)
		bm.log_message("🌌 Сверхспособность Диады: Катарина восстановила %d ХП (45%% макс. ХП + 520)!" % int(heal_val))
		
	# Снятие 1 ослабления (След 1)
	apply_trace_1_dispel(attacker, bm)
	
	# После использования Сверхспособности: в начале следующего хода Катарина активирует Навигационный сигнал
	if katarina != null:
		katarina.set_meta("pending_ult_navigational_signal", true)
		
	# Фиксация цели
	attacker.set_meta("dyad_ult_target", target)
	attacker.set_meta("dyad_in_interactive_ult", true)
	
	# Начинаем с удара «Ненависть» (не тратит уровни Наблюдателя)
	execute_hate_strike(attacker, katarina, target, bm)
	
	# Запоминаем текущие стаки Наблюдателя
	var obs_stacks := int(attacker.get_meta("observer_stacks", 0))
	attacker.set_meta("dyad_ult_remaining_observer", obs_stacks)
	attacker.set_meta("dyad_ult_next_strike", "love")
	
	bm.log_message("⚔ Сверхспособность: Первый удар «Ненависть» нанесён! Накоплено уровней Наблюдателя: %d." % obs_stacks)
	
	if obs_stacks <= 0:
		# Если стаков нет — сразу проводим последнюю совместную атаку
		finish_ultimate_sequence(attacker, katarina, target, bm)

static func execute_next_interactive_strike(attacker: CombatUnit, target: CombatUnit, bm: BattleManager) -> bool:
	var katarina := get_katarina_sprite(attacker, bm)
	if target == null or not target.is_alive():
		var enemies := bm.get_living_enemies()
		if enemies.is_empty():
			finish_ultimate_sequence(attacker, katarina, target, bm)
			return false
		target = enemies[0]
		attacker.set_meta("dyad_ult_target", target)
		
	var remaining: int = int(attacker.get_meta("dyad_ult_remaining_observer", 0))
	var next_strike: String = String(attacker.get_meta("dyad_ult_next_strike", "love"))
	
	if remaining <= 0:
		finish_ultimate_sequence(attacker, katarina, target, bm)
		return false
		
	remaining -= 1
	attacker.set_meta("dyad_ult_remaining_observer", remaining)
	
	if next_strike == "love":
		execute_love_strike(attacker, katarina, target, bm)
		attacker.set_meta("dyad_ult_next_strike", "hate")
	else:
		execute_hate_strike(attacker, katarina, target, bm)
		attacker.set_meta("dyad_ult_next_strike", "love")
		
	if remaining <= 0:
		finish_ultimate_sequence(attacker, katarina, target, bm)
		return false
		
	return true

## Удар: Любовь
## Урон по стойкости: 4
## Наносит выбранному противнику ветряной урон 20% СА Милены
## и восстанавливает всем союзникам ХП в размере 5% макс. ХП Милены + 70.
static func execute_love_strike(milena: CombatUnit, _katarina: Memosprite, target: CombatUnit, bm: BattleManager) -> void:
	if target == null or not target.is_alive():
		return
		
	var res := bm.calc_dmg(milena, target, 0.20, 0.0, false, 0.0, 0.0, false, true, "Ultimate")
	var dmg: float = float(res.get("damage", milena.stats.atk * 0.20))
	bm.deal_damage(target, dmg, milena, milena.element, bool(res.get("crit", false)), "Ultimate")
	ToughnessSystem.apply_weakness_hit(milena, target, bm, 4.0 / 30.0)
	
	# Восстановление ХП всем союзникам
	var base_heal := milena.stats.max_hp * 0.065 + 95.0
	for ally in bm.get_all_allies_and_memosprites(true):
		if ally != null and ally.is_alive():
			var eff_heal := calculate_dyad_heal(milena, ally, base_heal)
			bm.heal_unit(ally, eff_heal)
			
	bm.log_message("💖 Удар: Любовь — %d урона (20%% СА Милены, 4 стойкости), вся команда восстановила %d ХП!" % [
		int(dmg), int(base_heal)
	])

## Удар: Ненависть
## Урон по стойкости: 7
## Наносит выбранному противнику ветряной урон 30% СА Катарины
static func execute_hate_strike(milena: CombatUnit, katarina: Memosprite, target: CombatUnit, bm: BattleManager) -> void:
	if target == null or not target.is_alive():
		return
		
	var actor: CombatUnit = katarina if (katarina != null and katarina.is_alive()) else milena
	var res := bm.calc_dmg(actor, target, 0.30, 0.0, false, 0.0, 0.0, false, true, "Ultimate")
	var dmg: float = float(res.get("damage", actor.stats.atk * 0.30))
	bm.deal_damage(target, dmg, actor, actor.element, bool(res.get("crit", false)), "Ultimate")
	ToughnessSystem.apply_weakness_hit(actor, target, bm, 7.0 / 30.0)
	
	# E1: При нанесении урона Катариной — дополнительный урон 20% от макс. ХП Милены
	_trigger_katarina_e1_damage(milena, katarina, target, bm)
	
	bm.log_message("🖤 Удар: Ненависть — %d урона (30%% СА Катарины, 7 стойкости)!" % int(dmg))

## Финальная совместная атака:
## 30% макс. ХП Милены + 150% СА Катарины.
## Активирует эффекты использования Сверхспособности!
static func finish_ultimate_sequence(milena: CombatUnit, katarina: Memosprite, target: CombatUnit, bm: BattleManager) -> void:
	attacker_cleanup_ult_state(milena)
	
	if target == null or not target.is_alive():
		var living := bm.get_living_enemies()
		if not living.is_empty():
			target = living[0]
			
	if target != null and target.is_alive():
		var k_atk := katarina.stats.atk if (katarina != null and katarina.is_alive()) else milena.stats.atk
		var base_dmg_stat := milena.stats.max_hp * 0.30 + k_atk * 1.50
		
		# Рассчитываем урон как совместную атаку (Joint Attack / Ultimate)
		bm.set_meta("in_dyad_joint_attack", true)
		var res := bm.calc_dmg(milena, target, base_dmg_stat / maxf(1.0, milena.stats.atk), 0.0, false, 0.0, 0.0, false, true, "Ultimate")
		var dmg: float = float(res.get("damage", base_dmg_stat))
		
		# След 2: В состоянии Навигационный сигнал СОВМЕСТНЫЕ АТАКИ всех союзников наносят на 30% больше урона
		if is_navigational_signal_active(milena):
			dmg *= 1.30
		# Конус Танго спасителей мира: урон совместных атак +25%
		if milena.has_meta("tango_joint_dmg_buff"):
			dmg *= 1.25
			
		bm.deal_damage(target, dmg, milena, milena.element, bool(res.get("crit", false)), "Ultimate")
		ToughnessSystem.apply_weakness_hit(milena, target, bm, 20.0 / 30.0)
		bm.remove_meta("in_dyad_joint_attack")
		
		# E1: Доп урон Катарины
		_trigger_katarina_e1_damage(milena, katarina, target, bm)
		
		bm.log_message("💥 Последняя совместная атака Диады: %d ветряного урона (30%% макс. ХП Милены + 150%% СА Катарины) по %s!" % [
			int(dmg), target.display_name
		])
		
	# Сброс стаков Наблюдателя
	milena.set_meta("observer_stacks", 0)
	if katarina != null:
		katarina.set_meta("observer_stacks", 0)
		
	# Активация триггеров ультимейта (реликвии "Отряд быстрого реагирования" и т.д.)
	_trigger_cone_action_effect(milena, bm)
	milena.set_meta("dyad_ult_already_executed", true)
	bm.log_message("✨ Сверхспособность Диады полностью завершена.")
	bm.unit_updated.emit(milena)
	if katarina != null:
		bm.unit_updated.emit(katarina)

static func attacker_cleanup_ult_state(milena: CombatUnit) -> void:
	if milena != null:
		milena.remove_meta("dyad_in_interactive_ult")
		milena.remove_meta("dyad_ult_target")
		milena.remove_meta("dyad_ult_remaining_observer")
		milena.remove_meta("dyad_ult_next_strike")

## Полная авто-сверхспособность (для авто-боя и автотестов)
static func execute_ultimate(attacker: CombatUnit, target: CombatUnit, bm: BattleManager) -> void:
	if target == null:
		var enemies := bm.get_living_enemies()
		if not enemies.is_empty():
			target = enemies[0]
	if target == null:
		return
		
	start_ultimate_sequence(attacker, target, bm)
	while attacker.has_meta("dyad_in_interactive_ult") and bool(attacker.get_meta("dyad_in_interactive_ult", false)):
		var tgt: CombatUnit = attacker.get_meta("dyad_ult_target", target)
		var cont := execute_next_interactive_strike(attacker, tgt, bm)
		if not cont:
			break

# ==============================================================================
# 5. НАВЫК ДУХА ПАМЯТИ (КАТАРИНА: ХРАНИТЕЛЬ НЕБЕС)
# Наносит противнику 140% СА и 40% СА двум окружающим целям.
# Получает 1 уровень статуса "Наблюдатель" (макс: 8).
# E6: наносит всем целям урон 140% СА и считается [Групповой атакой].
# ==============================================================================
static func execute_katarina_skill(katarina: Memosprite, target_or_bm = null, maybe_bm: BattleManager = null) -> void:
	var bm: BattleManager = null
	var given_target: CombatUnit = null
	if maybe_bm != null:
		given_target = target_or_bm as CombatUnit
		bm = maybe_bm
	elif target_or_bm is BattleManager:
		bm = target_or_bm as BattleManager
	elif target_or_bm is CombatUnit:
		given_target = target_or_bm as CombatUnit
		
	if katarina == null or not katarina.is_alive() or bm == null:
		return
		
	var milena: CombatUnit = katarina.owner
	var target := select_katarina_target(katarina, bm)
	if target == null:
		target = given_target
	if target == null or not target.is_alive():
		var living := bm.get_living_enemies()
		if not living.is_empty():
			target = living[randi() % living.size()]
	if target == null:
		return
		
	var enemies := bm.get_living_enemies()
	var is_e6: bool = milena != null and milena.eidolon >= 6
	
	if is_e6:
		# E6: наносит ВСЕМ целям на поле боя урон с мультипликатором основной цели (115% СА)
		bm.log_message("💎 Эйдолон 6: Навык духа памяти Катарины считается [Групповой атакой] и наносит 115%% СА ВСЕМ врагам!")
		for e in enemies:
			if e != null and e.is_alive():
				var res := bm.calc_dmg(katarina, e, 1.15, 0.0, false, 0.0, 0.0, false, true, "Skill")
				var dmg: float = float(res.get("damage", katarina.stats.atk * 1.15))
				bm.deal_damage(e, dmg, katarina, katarina.element, bool(res.get("crit", false)), "Skill")
				ToughnessSystem.apply_weakness_hit(katarina, e, bm, 20.0 / 30.0)
				_trigger_katarina_e1_damage(milena, katarina, e, bm)
	else:
		# Центр: 115% СА, соседи: 35% СА
		var res := bm.calc_dmg(katarina, target, 1.15, 0.0, false, 0.0, 0.0, false, true, "Skill")
		var main_dmg: float = float(res.get("damage", katarina.stats.atk * 1.15))
		bm.deal_damage(target, main_dmg, katarina, katarina.element, bool(res.get("crit", false)), "Skill")
		ToughnessSystem.apply_weakness_hit(katarina, target, bm, 20.0 / 30.0)
		_trigger_katarina_e1_damage(milena, katarina, target, bm)
		
		var adj := bm.get_adjacent_enemies(target)
		for e in adj:
			if e != null and e.is_alive():
				var adj_res := bm.calc_dmg(katarina, e, 0.35, 0.0, false, 0.0, 0.0, false, true, "Skill")
				var adj_dmg: float = float(adj_res.get("damage", katarina.stats.atk * 0.35))
				bm.deal_damage(e, adj_dmg, katarina, katarina.element, bool(adj_res.get("crit", false)), "Skill")
				ToughnessSystem.apply_weakness_hit(katarina, e, bm, 10.0 / 30.0)
				_trigger_katarina_e1_damage(milena, katarina, e, bm)
				
	katarina.set_meta("last_attacked_enemy", target)
	
	# Получает 1 уровень статуса «Наблюдатель» (макс: 8)
	add_observer_stack(milena, katarina, 1, bm)
	
	_trigger_cone_and_e2_attack_proc(katarina, bm)

static func add_observer_stack(milena: CombatUnit, katarina: Memosprite, count: int, bm: BattleManager) -> void:
	var cur_stacks: int = 0
	if milena != null:
		cur_stacks = int(milena.get_meta("observer_stacks", 0))
	elif katarina != null:
		cur_stacks = int(katarina.get_meta("observer_stacks", 0))
		
	var new_stacks := mini(8, cur_stacks + count)
	if milena != null:
		milena.set_meta("observer_stacks", new_stacks)
		bm.unit_updated.emit(milena)
	if katarina != null:
		katarina.set_meta("observer_stacks", new_stacks)
		bm.unit_updated.emit(katarina)
		
	bm.log_message("👁 Статус «Наблюдатель»: +%d уровень (Всего: %d/8)!" % [count, new_stacks])

# ==============================================================================
# 6. ХОД КАТАРИНЫ И НАВИГАЦИОННЫЙ СИГНАЛ
# ==============================================================================
static func on_katarina_turn_start(katarina: Memosprite, bm: BattleManager) -> bool:
	if katarina == null or not katarina.is_alive():
		return false
		
	var milena: CombatUnit = katarina.owner
	
	# 1. Если после ультимейта: в начале хода активирует Навигационный сигнал (не считается ходом)
	if katarina.has_meta("pending_ult_navigational_signal") and bool(katarina.get_meta("pending_ult_navigational_signal")):
		katarina.remove_meta("pending_ult_navigational_signal")
		activate_navigational_signal(milena, katarina, bm, 3)
		bm.log_message("📡 Катарина активирует «Навигационный сигнал» на 3 хода (не тратит ход)!")
		# Затем продолжит своё обычное действие!
		
	# 2. Если Навигационный сигнал уже активен: уменьшаем длительность на 1 ход
	tick_navigational_signal(milena, katarina, bm)
	
	# 3. Если после Навыка E Милены: атака ЗАМЕНЯЕТСЯ Навигационным сигналом
	if katarina.has_meta("pending_navigational_signal") and bool(katarina.get_meta("pending_navigational_signal")):
		katarina.remove_meta("pending_navigational_signal")
		activate_navigational_signal(milena, katarina, bm, 3)
		# Продвигает действия всех духов памяти на 40%
		for sprite in bm.memosprites:
			if sprite != null and sprite.is_alive():
				MemospriteSystem.advance_action(sprite, 40.0, bm)
		bm.log_message("⚔ Катарина возносит меч и активирует «Навигационный сигнал» на 3 хода! Действия всех духов памяти продвинуты на 40%!")
		# Ход завершен, так как атака была заменена!
		return true
		
	return false

static func activate_navigational_signal(milena: CombatUnit, katarina: Memosprite, bm: BattleManager, duration: int = 3) -> void:
	if milena != null:
		milena.set_meta("navigational_signal_turns", duration)
	if katarina != null:
		katarina.set_meta("navigational_signal_turns", duration)
		
	# Бафф макс. ХП всех союзников: +30% плюс 600 ед. (При E2: дополнительно +50%)
	var hp_pct_boost: float = 0.30
	if milena != null and milena.eidolon >= 2:
		hp_pct_boost += 0.50
		bm.log_message("💎 Эйдолон 2: Навигационный сигнал дополнительно увеличивает макс. ХП союзников на +50% (Всего +80% + 600)!")
		
	for ally in bm.get_all_allies_and_memosprites(true):
		if ally != null and ally.is_alive():
			if not ally.has_meta("navigational_signal_buff_applied"):
				ally.set_meta("navigational_signal_buff_applied", true)
				var bonus_hp: float = ally.stats.max_hp * hp_pct_boost + 600.0
				ally.stats.max_hp += bonus_hp
				ally.stats.hp += bonus_hp
				ally.set_meta("navigational_signal_added_hp", bonus_hp)
				bm.unit_updated.emit(ally)
				
	bm.log_message("📡 Состояние «Навигационный сигнал» АКТИВНО (Урон духов памяти +40%%, макс. ХП команды +%.0f%% + 600, длительность: %d ходов Катарины)!" % [
		hp_pct_boost * 100.0, duration
	])
	
	if bm.has_signal("navigational_signal_vfx_requested"):
		bm.navigational_signal_vfx_requested.emit(milena, katarina)

static func tick_navigational_signal(milena: CombatUnit, katarina: Memosprite, bm: BattleManager) -> void:
	var turns := 0
	if katarina != null:
		turns = int(katarina.get_meta("navigational_signal_turns", 0))
	elif milena != null:
		turns = int(milena.get_meta("navigational_signal_turns", 0))
		
	if turns > 0:
		turns -= 1
		if milena != null:
			milena.set_meta("navigational_signal_turns", turns)
		if katarina != null:
			katarina.set_meta("navigational_signal_turns", turns)
		bm.log_message("📡 Длительность «Навигационного сигнала» уменьшена (осталось ходов Катарины: %d)." % turns)
		if turns <= 0:
			deactivate_navigational_signal(milena, katarina, bm)

static func deactivate_navigational_signal(milena: CombatUnit, katarina: Memosprite, bm: BattleManager) -> void:
	if milena != null:
		milena.set_meta("navigational_signal_turns", 0)
	if katarina != null:
		katarina.set_meta("navigational_signal_turns", 0)
		
	for ally in bm.get_all_allies_and_memosprites(false):
		if ally != null and ally.has_meta("navigational_signal_buff_applied"):
			var added: float = float(ally.get_meta("navigational_signal_added_hp", 0.0))
			ally.stats.max_hp = maxf(1.0, ally.stats.max_hp - added)
			ally.stats.hp = minf(ally.stats.hp, ally.stats.max_hp)
			ally.remove_meta("navigational_signal_buff_applied")
			ally.remove_meta("navigational_signal_added_hp")
			bm.unit_updated.emit(ally)
			
	bm.log_message("📡 Состояние «Навигационный сигнал» завершилось.")

static func is_navigational_signal_active(milena: CombatUnit) -> bool:
	if milena == null:
		return false
	return int(milena.get_meta("navigational_signal_turns", 0)) > 0

# ==============================================================================
# 7. ТАЛАНТ ДИАДЫ (ХИЛ ПРИ ПОТЕРЕ ХП И ОЧКО НАВЫКОВ ОТ ДЕВЫ ЛУНЫ)
# ==============================================================================
## Срабатывание таланта: «Когда Дева луны совершает действие, а Диада способна
## сражаться (Милена жива), отряд восстанавливает 1 очко навыков».
static func on_moon_maiden_action(milena: CombatUnit, bm: BattleManager) -> void:
	if milena != null and milena.is_alive():
		bm.gain_skill_point()
		bm.log_message("🌙 Талант Диады: Дева луны совершила действие -> отряд восстановил +1 очко навыков!")
		if is_navigational_signal_active(milena):
			var self_heal_base: float = milena.stats.max_hp * 0.16
			var ally_heal_base: float = milena.stats.max_hp * 0.06 + 200.0
			for unit in bm.get_all_allies_and_memosprites(true):
				if unit == null or not unit.is_alive():
					continue
				if unit == milena:
					var eff_self := calculate_dyad_heal(milena, milena, self_heal_base)
					bm.heal_unit(milena, eff_self)
				else:
					var eff_ally := calculate_dyad_heal(milena, unit, ally_heal_base)
					bm.heal_unit(unit, eff_ally)
			bm.log_message("💚🌙 [Навигационный сигнал] Действие Девы луны исцеляет Милену (+16%% макс. ХП) и всех остальных союзников (+6%% макс. ХП Милены + 200)!")

## Срабатывание таланта: «Если состояние "Навигационный сигнал" активно, то если ХП
## какого-либо союзника, кроме Милены, опускается, Милена расходует 4% от своего макс. ХП
## в начале хода или после действия любого союзника и восстанавливает этому союзнику
## ХП, равное 4% от макс. ХП Милены плюс 40 ед.».
static func check_and_apply_talent_heal(milena: CombatUnit, bm: BattleManager) -> void:
	if milena == null or not milena.is_alive() or not is_navigational_signal_active(milena):
		return
		
	var allies: Array = bm.get_all_allies_and_memosprites(true)
	for ally in allies:
		if ally == null or not ally.is_alive() or ally == milena:
			continue
			
		# Проверяем, опустилось ли ХП у союзника
		var last_hp: float = float(ally.get_meta("dyad_last_hp", ally.stats.max_hp))
		var hp_dropped: bool = bool(ally.get_meta("dyad_hp_dropped", false)) or (ally.stats.hp < last_hp)
		
		if hp_dropped and ally.stats.hp < ally.stats.max_hp:
			ally.remove_meta("dyad_hp_dropped")
			# Милена должна иметь достаточно здоровья (остается минимум 1 ХП)
			var drain := milena.stats.max_hp * 0.04
			if milena.stats.hp > 1.0:
				milena.stats.hp = maxf(1.0, milena.stats.hp - drain)
				var base_heal := milena.stats.max_hp * 0.055 + 60.0
				var eff_heal := calculate_dyad_heal(milena, ally, base_heal)
				bm.heal_unit(ally, eff_heal)
				bm.log_message("💚 Талант Диады: Милена пожертвовала %d ХП (4%% макс. ХП) и восстановила %s %d ХП!" % [
					int(drain), ally.display_name, int(eff_heal)
				])
				bm.unit_updated.emit(milena)
		# Обновляем зафиксированное здоровье
		ally.set_meta("dyad_last_hp", ally.stats.hp)

# ==============================================================================
# 8. ЭЙДОЛОНЫ (E1, E2, E4, E6)
# ==============================================================================
static func _trigger_katarina_e1_damage(milena: CombatUnit, katarina: Memosprite, target: CombatUnit, bm: BattleManager) -> void:
	if milena == null or milena.eidolon < 1 or target == null or not target.is_alive():
		return
	var actor: CombatUnit = katarina if (katarina != null and katarina.is_alive()) else milena
	var e1_dmg := milena.stats.max_hp * 0.20
	var res := bm.calc_dmg(actor, target, e1_dmg / maxf(1.0, actor.stats.atk), 0.0, false, 0.0, 0.0, false, true, "dyad_e1_wind")
	var dmg: float = float(res.get("damage", e1_dmg))
	bm.deal_damage(target, dmg, actor, CombatConstants.Element.WIND, bool(res.get("crit", false)), "dyad_e1_wind")
	bm.log_message("💎 Эйдолон 1: Катарина дополнительно наносит %s %d ветряного урона (20%% макс. ХП Милены)!" % [
		target.display_name, int(dmg)
	])

static func _trigger_cone_and_e2_attack_proc(attacker: CombatUnit, bm: BattleManager) -> void:
	var milena := get_dyad_unit(bm)
	if milena == null or not milena.is_alive():
		return
		
	# E2: Пока активно состояние «Навигационный сигнал», после использования атаки союзники
	# восстанавливают ХП, равное 10.5% от макс. ХП Милены
	if milena.eidolon >= 2 and is_navigational_signal_active(milena):
		var heal_val := milena.stats.max_hp * 0.105
		for ally in bm.get_all_allies_and_memosprites(true):
			if ally != null and ally.is_alive():
				var eff_heal := calculate_dyad_heal(milena, ally, heal_val)
				bm.heal_unit(ally, eff_heal)
		bm.log_message("💎 Эйдолон 2: Атака %s восстановила всей команде %d ХП (10.5%% макс. ХП Милены)!" % [
			attacker.display_name, int(heal_val)
		])

static func on_ally_healed(ally: CombatUnit, bm: BattleManager) -> void:
	var milena := get_dyad_unit(bm)
	if milena == null or not milena.is_alive():
		return
		
	# E4: Когда союзник восстанавливает ХП, его скорость повышается на 30% на 2 хода.
	# Этот эффект не суммируется.
	if milena.eidolon >= 4 and ally != null and ally.is_alive():
		if not ally.has_meta("dyad_e4_spd_buff"):
			ally.set_meta("dyad_e4_spd_buff", true)
			ally.set_meta("dyad_e4_spd_turns", 2)
			ally.add_speed_modifier(0.30, 0.0)
			bm.log_message("💎 Эйдолон 4: Исцеление повысило скорость %s на +30%% на 2 хода!" % ally.display_name)
			bm.action_order_changed.emit()
			bm.unit_updated.emit(ally)

static func tick_e4_spd_buff(unit: CombatUnit) -> void:
	if unit != null and unit.has_meta("dyad_e4_spd_buff"):
		var t := int(unit.get_meta("dyad_e4_spd_turns", 0)) - 1
		if t <= 0:
			unit.remove_meta("dyad_e4_spd_buff")
			unit.remove_meta("dyad_e4_spd_turns")
			unit.remove_speed_modifier(0.30, 0.0)
		else:
			unit.set_meta("dyad_e4_spd_turns", t)

# ==============================================================================
# 9. ТЕХНИКА (TECHNIQUE)
# В начале следующего боя повышает макс. ХП всех союзников на 20% на 2 хода
# и даёт иммунитет к ослаблениям на 2 хода.
# ==============================================================================
static func apply_technique_battle_start(milena: CombatUnit, bm: BattleManager) -> void:
	if milena == null or bm == null:
		return
	for ally in bm.get_all_allies_and_memosprites(true):
		if ally != null and ally.is_alive():
			var hp_boost: float = ally.stats.max_hp * 0.20
			ally.stats.max_hp += hp_boost
			ally.stats.hp += hp_boost
			ally.set_meta("dyad_technique_hp_boost", hp_boost)
			ally.set_meta("dyad_technique_turns", 2)
			ally.set_meta("debuff_immunity_turns", 2)
			bm.unit_updated.emit(ally)
	bm.log_message("✨ Техника Диады: Макс. ХП всех союзников повышено на 20%%, получен иммунитет к ослаблениям на 2 хода!")

static func tick_technique_buff(unit: CombatUnit) -> void:
	if unit != null and unit.has_meta("dyad_technique_turns"):
		var t := int(unit.get_meta("dyad_technique_turns", 0)) - 1
		if t <= 0:
			var boost := float(unit.get_meta("dyad_technique_hp_boost", 0.0))
			unit.stats.max_hp = maxf(1.0, unit.stats.max_hp - boost)
			unit.stats.hp = minf(unit.stats.hp, unit.stats.max_hp)
			unit.remove_meta("dyad_technique_turns")
			unit.remove_meta("dyad_technique_hp_boost")
			unit.remove_meta("debuff_immunity_turns")
		else:
			unit.set_meta("dyad_technique_turns", t)

# ==============================================================================
# 10. СВЕТОВОЙ КОНУС: «ТАНГО СПАСИТЕЛЕЙ МИРА»
# ==============================================================================
static func _trigger_cone_action_effect(actor: CombatUnit, bm: BattleManager) -> void:
	if actor == null or bm == null:
		return
	var owner: CombatUnit = actor if actor.id == ID else (actor.get_meta("owner_unit") if actor.has_meta("owner_unit") else null)
	if owner == null or not owner.is_alive():
		return
	if owner.get_meta("light_cone_id", "") != "tango_of_world_saviors":
		return

	# Расход 1% макс. ХП каждого союзника (включая духов памяти)
	for ally in bm.get_all_allies_and_memosprites(true):
		if ally != null and ally.is_alive():
			var hp_cost := maxf(1.0, ally.stats.max_hp * 0.01)
			ally.stats.hp = maxf(1.0, ally.stats.hp - hp_cost)
			bm.unit_updated.emit(ally)

	# Получение 1 заряда Созерцания (максимум: 5)
	var cur_stacks := int(owner.get_meta("tango_contemplation_stacks", 0))
	var new_stacks := mini(5, cur_stacks + 1)
	owner.set_meta("tango_contemplation_stacks", new_stacks)
	owner.set_meta("lc_atk_pct_bonus", new_stacks * 0.10)

	var katarina := get_katarina_sprite(owner, bm)
	if katarina != null:
		katarina.set_meta("tango_contemplation_stacks", new_stacks)
		katarina.set_meta("lc_atk_pct_bonus", new_stacks * 0.10)

	bm.log_message("⚔ Конус «Танго спасителей мира»: Израсходовано 1%% макс. ХП каждого союзника. Получен 1 заряд Созерцания (%d/5)! СА владельца и духа памяти +%d%%." % [
		new_stacks, int(new_stacks * 10)
	])

	# При достижении 5 зарядов: исходящее исцеление владельца +25%, урон духа памяти +15%
	if new_stacks >= 5 and not owner.has_meta("tango_max_contemplation_active"):
		owner.set_meta("tango_max_contemplation_active", true)
		if katarina != null:
			katarina.set_meta("tango_max_contemplation_active", true)
			katarina.stats.damage_bonus += 0.15
		bm.log_message("✨ Конус «Танго спасителей мира»: Накоплено 5 зарядов Созерцания! Исходящее исцеление Милены +25%%, урон Катарины +15%% до конца боя!")
