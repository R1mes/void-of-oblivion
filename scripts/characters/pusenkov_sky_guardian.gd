# scripts/characters/pusenkov_sky_guardian.gd
class_name PusenkovSkyGuardianAbilities
extends RefCounted

const ID: String = "pusenkov_sky_guardian"
const MAX_ENERGY: float = 130.0

static func create_unit(eidolon: int = 0) -> CombatUnit:
	var unit: CombatUnit = CombatUnit.new()
	unit.setup_from_template({
		"id": ID,
		"name": "Пусенков • Хранитель небес",
		"element": CombatConstants.Element.LIGHTNING,
		"path": CombatConstants.Path.REMEMBRANCE,
		"is_ally": true,
		"eidolon": eidolon,
		"max_energy": MAX_ENERGY,
		"stats": {
			"hp": 2500,
			"atk": 1650,
			"def": 680,
			"spd": 116,
			"crit_rate": 0.05,
			"crit_dmg": 0.50,
			"effect_hit_rate": 0.00,
			"break_effect": 0.00,
			"weakness_efficiency": 0.00,
			"damage_bonus": 0.00,
		},
	})
	unit.max_energy = MAX_ENERGY
	unit.energy = 0.0
	return unit

static func create_rauni_definition() -> MemospriteDefinition:
	var def := MemospriteDefinition.new()
	def.id = "rauni"
	def.display_name = "Рауни"
	def.element = CombatConstants.Element.LIGHTNING
	def.path = CombatConstants.Path.REMEMBRANCE
	
	# Характеристики Рауни:
	# ХП: 80% от макс. ХП владельца
	def.hp_mode = MemospriteDefinition.HpMode.OWNER_SCALING
	def.hp_coefficient = 0.80
	def.hp_flat = 0.0
	
	# Скорость Рауни остаётся равной 0, не появляется на панели порядка действий
	def.speed_mode = MemospriteDefinition.SpeedMode.ZERO
	def.appears_in_action_order = false
	def.can_receive_debuffs = false
	def.charge_enabled = false
	
	# Сила атаки: 100% от СА владельца. Все остальные характеристики идентичны владельцу.
	def.inherits_attack = true
	def.inherits_defense = true
	def.inherits_crit_rate = true
	def.inherits_crit_damage = true
	def.inherits_break_effect = true
	def.inherits_damage_bonus = true
	def.inherits_effect_res = true
	def.inherits_effect_hit_rate = true
	def.inherits_speed = false
	def.inherits_hp = false
	
	def.skill_name = "Рауни! Вперёд!"
	def.talent_name = "Талант Рауни"
	
	def.skill_callable = Callable(PusenkovSkyGuardianAbilities, "execute_rauni_skill")
	def.talent_callable = Callable(PusenkovSkyGuardianAbilities, "on_rauni_talent")
	
	return def

static func on_rauni_talent(_sprite: Memosprite, _ally: CombatUnit, _amount: float, _bm: BattleManager) -> void:
	pass

static func get_pusenkov_unit(bm: BattleManager) -> CombatUnit:
	if bm == null:
		return null
	for ally in bm.allies:
		if ally != null and ally.is_alive() and ally.id == ID:
			return ally
	return null

static func get_rauni_sprite(pusenkov: CombatUnit, bm: BattleManager) -> Memosprite:
	if pusenkov == null or bm == null:
		return null
	var sprite := MemospriteSystem.get_sprite(pusenkov, bm)
	if sprite != null and (sprite.id == "rauni_memosprite" or (sprite.definition != null and sprite.definition.id == "rauni")):
		return sprite
	for m in bm.memosprites:
		if m != null and m.owner == pusenkov and (m.id == "rauni_memosprite" or (m.definition != null and m.definition.id == "rauni")):
			return m
	return null

static func setup_rauni_ai(sprite: Memosprite, _owner: CombatUnit) -> void:
	if sprite == null:
		return
	sprite.set_meta("is_rauni", true)
	if sprite.ai_controller != null:
		sprite.ai_controller.clear_rules()
		var rule := MemospriteAI.ActionRule.new(
			"rauni_auto_skill",
			100,
			Callable(PusenkovSkyGuardianAbilities, "can_rauni_act"),
			Callable(PusenkovSkyGuardianAbilities, "execute_rauni_skill_for_ai"),
			Callable(PusenkovSkyGuardianAbilities, "select_rauni_target")
		)
		sprite.ai_controller.add_rule(rule)

static func can_rauni_act(_sprite: Memosprite, _bm: BattleManager) -> bool:
	return true

static func select_rauni_target(_sprite: Memosprite, bm: BattleManager) -> CombatUnit:
	if bm == null:
		return null
	var enemies := bm.get_living_enemies()
	if enemies.is_empty():
		return null
	return enemies[0]

static func execute_rauni_skill_for_ai(sprite: Memosprite, _target: CombatUnit, bm: BattleManager) -> void:
	execute_rauni_skill(sprite, bm)

# Базовая атака: Наносит 80% СА электрического урона выбранному противнику (+1 ОН, +20 ЭН, 10 стойкости)
static func execute_basic_attack(attacker: CombatUnit, target: CombatUnit, bm: BattleManager) -> void:
	if attacker == null or target == null or bm == null:
		return
	bm.set_meta("current_attack_type", "basic")
	var res := bm.calc_dmg(attacker, target, 0.80, 0.0, false, 0.0, 0.0, false, true, "Basic")
	var dmg: float = float(res.get("damage", 0.0))
	bm.deal_damage(target, dmg, attacker, attacker.element, bool(res.get("crit", false)), "Basic")
	ToughnessSystem.apply_weakness_hit(attacker, target, bm, 10.0 / 30.0)
	
	bm.gain_skill_point()
	bm.gain_energy_with_err(attacker, 20.0)
	bm.log_message("⚡ %s использует Базовую атаку по %s (80%% СА, 10 стойкости)!" % [attacker.display_name, target.display_name])
	
	on_pusenkov_or_rauni_damage_dealt(attacker, bm)
	check_rauni_extra_turn(attacker, bm)

# Навык Q - 1 SP: 20 единиц стойкости. Наносит 130% СА и повышает получаемый им урон на 15% на 2 хода (+30 ЭН)
static func execute_skill_q(attacker: CombatUnit, target: CombatUnit, bm: BattleManager) -> void:
	if attacker == null or target == null or bm == null:
		return
	if bm.has_method("spend_skill_points"):
		pass
	elif "skill_points" in bm:
		bm.skill_points = maxi(0, bm.skill_points - 1)
	bm.set_meta("current_attack_type", "skill_q")
	
	var res := bm.calc_dmg(attacker, target, 1.30, 0.0, false, 0.0, 0.0, false, true, "Skill")
	var dmg: float = float(res.get("damage", 0.0))
	bm.deal_damage(target, dmg, attacker, attacker.element, bool(res.get("crit", false)), "Skill")
	ToughnessSystem.apply_weakness_hit(attacker, target, bm, 20.0 / 30.0)
	
	apply_q_vulnerability(target, bm)
	
	bm.gain_energy_with_err(attacker, 30.0)
	bm.log_message("⚡ %s использует Навык Q по %s (130%% СА, 20 стойкости, +15%% получаемого урона на 2 хода)!" % [attacker.display_name, target.display_name])
	
	on_pusenkov_or_rauni_damage_dealt(attacker, bm)
	check_rauni_extra_turn(attacker, bm)

# Навык E - 2 SP: Призывает духа памяти Рауни (если уже призван, снимает все эффекты контроля) (+30 ЭН)
static func execute_skill_e(attacker: CombatUnit, bm: BattleManager) -> void:
	if attacker == null or bm == null:
		return
	if bm.has_method("spend_skill_points"):
		bm.spend_skill_points(2)
	elif "skill_points" in bm:
		bm.skill_points = maxi(0, bm.skill_points - 2)
	bm.set_meta("current_attack_type", "skill_e")
	
	var rauni := get_rauni_sprite(attacker, bm)
	if rauni == null or not rauni.is_alive():
		var def := create_rauni_definition()
		rauni = MemospriteSystem.summon(attacker, def, bm)
		setup_rauni_ai(rauni, attacker)
		bm.log_message("🕊 Навык E: Дух памяти Рауни призван на поле боя!")
	else:
		MemospriteSystem.dispel_crowd_control(rauni)
		bm.log_message("🕊 Навык E: С духа памяти Рауни сняты все эффекты контроля!")
		bm.unit_updated.emit(rauni)
		
	bm.gain_energy_with_err(attacker, 30.0)
	check_rauni_extra_turn(attacker, bm)

# Сверхспособность (130 Energy):
# Призывает Рауни (или лечит на 30% макс. ХП + 330 и снимает контроль).
# 30 единиц стойкости. Наносит 190% СА Пусенкова.
# Урон повышается на 30%, если текущее ХП цели > 60% или её уязвимость пробита.
# Входит в состояние "Проблеск мечтаний" на 3 хода (+15% СА Пусенкова + 220 всей команде).
static func execute_ultimate(attacker: CombatUnit, target: CombatUnit, bm: BattleManager) -> void:
	if attacker == null or bm == null:
		return
	if target == null or not target.is_alive():
		var living := bm.get_living_enemies()
		if not living.is_empty():
			target = living[0]
		else:
			return
			
	bm.log_message("🌌 СВЕРХСПОСОБНОСТЬ: Пусенков • Хранитель небес применяет Сверхспособность!")
	
	# 1. Призыв или лечение Рауни
	var rauni := get_rauni_sprite(attacker, bm)
	if rauni == null or not rauni.is_alive():
		var def := create_rauni_definition()
		rauni = MemospriteSystem.summon(attacker, def, bm)
		setup_rauni_ai(rauni, attacker)
		bm.log_message("🕊 Сверхспособность: Дух памяти Рауни призван на поле боя!")
	else:
		MemospriteSystem.dispel_crowd_control(rauni)
		var heal_amt: float = rauni.stats.max_hp * 0.30 + 330.0
		rauni.heal(heal_amt)
		bm.log_message("🕊 Сверхспособность: Духу памяти Рауни восстановлено %d ХП (30%% макс. ХП + 330) и снят контроль!" % int(heal_amt))
		bm.unit_updated.emit(rauni)
		
	# 2. Атака выбранного противника
	var base_mult := 1.90
	var hp_ratio := target.stats.hp / target.stats.max_hp if target.stats.max_hp > 0.0 else 0.0
	var is_broken: bool = target.statuses.toughness_broken
	var bonus_mult := 0.0
	if hp_ratio > 0.60 or is_broken:
		bonus_mult = 0.30
		bm.log_message("💥 Урон Сверхспособности повышен на 30%% (ХП врага %.1f%% > 60%% или уязвимость пробита)!" % (hp_ratio * 100.0))
		
	var res := bm.calc_dmg(attacker, target, base_mult * (1.0 + bonus_mult), 0.0, false, 0.0, 0.0, false, true, "Ultimate")
	var dmg: float = float(res.get("damage", 0.0))
	bm.deal_damage(target, dmg, attacker, attacker.element, bool(res.get("crit", false)), "Ultimate")
	ToughnessSystem.apply_weakness_hit(attacker, target, bm, 30.0 / 30.0)
	
	# 3. Вход в состояние «Проблеск мечтаний» на 3 хода
	attacker.set_meta("pusenkov_gleam_of_dreams_turns", 3)
	attacker.set_meta("pusenkov_gleam_skip_tick", true)
	var atk_buff_val := attacker.stats.atk * 0.15 + 220.0
	attacker.set_meta("pusenkov_gleam_atk_buff_val", atk_buff_val)
	if bm.has_method("get_all_allies_and_memosprites"):
		for a in bm.get_all_allies_and_memosprites(true):
			if a != null:
				a.set_meta("pusenkov_gleam_atk_buff", atk_buff_val)
				bm.unit_updated.emit(a)
	bm.log_message("✨ Пусенков • Хранитель небес переходит в состояние «Проблеск мечтаний» на 3 хода! СА всех союзников и духов повышена на +%d (+15%% СА + 220)!" % int(atk_buff_val))
	
	on_pusenkov_or_rauni_damage_dealt(attacker, bm)
	check_rauni_extra_turn(attacker, bm)
	bm.unit_updated.emit(attacker)

# Навык духа памяти: «Рауни! Вперёд!» [Групповая атака]
# 10 единиц стойкости. Наносит всем противникам 80% СА Рауни.
# Урон повышается на 1% за каждую единицу скорости Пусенкова выше 160 (макс. +40%).
# След 1: если наносит урон лишь 1 противнику, получаемый им урон +50%.
# E1: дополнительно наносит 80% СА противнику с самым высоким текущим ХП.
static func execute_rauni_skill(rauni: Memosprite, bm: BattleManager) -> void:
	if rauni == null or not rauni.is_alive() or bm == null:
		return
		
	var owner_unit: CombatUnit = rauni.owner
	if owner_unit == null and rauni.has_meta("owner_unit"):
		owner_unit = rauni.get_meta("owner_unit")
	if owner_unit == null:
		owner_unit = get_pusenkov_unit(bm)
	if owner_unit == null:
		return
		
	var living_enemies := bm.get_living_enemies()
	if living_enemies.is_empty():
		return
		
	bm.start_attack_recording(rauni)
	bm.start_attack_action()
	bm.set_meta("in_rauni_skill_action", true)
	
	# Расчёт бонуса от скорости Пусенкова
	var owner_spd: float = owner_unit.stats.get_effective_spd() if owner_unit.stats.has_method("get_effective_spd") else owner_unit.stats.spd
	var spd_diff: float = maxf(0.0, owner_spd - 160.0)
	var spd_bonus: float = minf(0.40, spd_diff * 0.01)
	
	# След 1: соло-цель получает +50% урона этой атакой
	var is_single_target := living_enemies.size() == 1
	var single_target_bonus: float = 0.50 if is_single_target else 0.0
	
	var total_dmg_mult: float = 0.80 * (1.0 + spd_bonus) * (1.0 + single_target_bonus)
	
	bm.log_message("🕊 [Рауни! Вперёд!] Групповая атака Рауни (база: 80%% СА, бонус СКР: +%d%%, След 1: +%d%%, 10 стойкости)!" % [
		int(spd_bonus * 100.0),
		int(single_target_bonus * 100.0)
	])
	
	var max_hp_target: CombatUnit = null
	var highest_cur_hp: float = -1.0
	
	for enemy in living_enemies:
		if enemy != null and enemy.is_alive():
			if enemy.stats.hp > highest_cur_hp:
				highest_cur_hp = enemy.stats.hp
				max_hp_target = enemy
				
			var res := bm.calc_dmg(rauni, enemy, total_dmg_mult, 0.0, false, 0.0, 0.0, false, true, "memosprite_skill")
			var dmg: float = float(res.get("damage", 0.0))
			bm.deal_damage(enemy, dmg, rauni, rauni.element, bool(res.get("crit", false)), "memosprite_skill")
			ToughnessSystem.apply_weakness_hit(rauni, enemy, bm, 10.0 / 30.0)
			
	# Эйдолон 1: Дополнительно наносит 80% СА противнику с наивысшим текущим ХП
	if owner_unit.eidolon >= 1 and max_hp_target != null and max_hp_target.is_alive():
		var e1_mult: float = 0.80 * (1.0 + spd_bonus) * (1.0 + single_target_bonus)
		var res_e1 := bm.calc_dmg(rauni, max_hp_target, e1_mult, 0.0, false, 0.0, 0.0, false, true, "memosprite_skill")
		var dmg_e1: float = float(res_e1.get("damage", 0.0))
		bm.deal_damage(max_hp_target, dmg_e1, rauni, rauni.element, bool(res_e1.get("crit", false)), "memosprite_skill")
		ToughnessSystem.apply_weakness_hit(rauni, max_hp_target, bm, 10.0 / 30.0)
		bm.log_message("🕊 Эйдолон 1: Рауни наносит дополнительный удар (80%% СА, 10 стойкости) по %s!" % max_hp_target.display_name)
		
	on_pusenkov_or_rauni_damage_dealt(rauni, bm)
	
	bm.remove_meta("in_rauni_skill_action")
	bm.finish_attack_action()
	bm.finish_attack_recording(rauni)
	bm.unit_updated.emit(rauni)

# Проверка авто-хода Рауни в состоянии «Проблеск мечтаний»
static func check_rauni_extra_turn(pusenkov: CombatUnit, bm: BattleManager) -> void:
	if pusenkov == null or bm == null:
		return
	if bm.phase != BattleManager.Phase.RUNNING:
		return
	if int(pusenkov.get_meta("pusenkov_gleam_of_dreams_turns", 0)) <= 0:
		return
	var rauni := get_rauni_sprite(pusenkov, bm)
	if rauni == null or not rauni.is_alive():
		return
	if rauni.has_meta("is_executing_rauni_turn"):
		return
		
	rauni.set_meta("is_executing_rauni_turn", true)
	rauni.set_meta("is_extra_turn", true)
	bm.set_meta("is_rauni_acting", true)
	bm.log_message("✨ Состояние «Проблеск мечтаний»: Рауни получает дополнительный ход и автоматически применяет «Рауни! Вперёд!»!")
	
	# Не затираем bm.current_unit и не вызываем turn_started(rauni), чтобы не скрыть панель действий
	# активного союзника и не сломать синхронный _end_turn(pusenkov) после await!
	bm.unit_updated.emit(rauni)
	
	var tree: SceneTree = bm.get_tree() if (bm.has_method("is_inside_tree") and bm.is_inside_tree()) else null
	if tree != null and not TeamConfig.is_test_mode_battle:
		await tree.create_timer(0.25).timeout
		
	if is_instance_valid(bm) and bm.phase == BattleManager.Phase.RUNNING and rauni != null and rauni.is_alive() and not bm.get_living_enemies().is_empty():
		execute_rauni_skill(rauni, bm)
	
	if is_instance_valid(bm):
		bm.remove_meta("is_rauni_acting")
		bm.unit_updated.emit(rauni)
		# Если бой ждёт ввода игрока — гарантируем, что UI активного союзника не остался скрытым
		if bm.phase == BattleManager.Phase.RUNNING and bm._waiting_for_player and bm.current_unit != null and bm.current_unit.is_alive():
			bm.turn_started.emit(bm.current_unit)
	if rauni != null:
		rauni.remove_meta("is_extra_turn")
		rauni.remove_meta("is_executing_rauni_turn")

# Талант: Когда Пусенков или Рауни наносят урон, наносимый Рауни урон повышается на 50% на 2 хода (до 3 раз)
static func on_pusenkov_or_rauni_damage_dealt(attacker: CombatUnit, bm: BattleManager) -> void:
	if attacker == null or bm == null:
		return
	var pusenkov := get_pusenkov_unit(bm)
	if pusenkov == null:
		return
	var rauni := get_rauni_sprite(pusenkov, bm)
	if rauni == null or not rauni.is_alive():
		return
	if attacker == pusenkov or attacker == rauni:
		var cur_stacks: int = int(rauni.get_meta("pusenkov_talent_dmg_stacks", 0))
		var new_stacks := mini(3, cur_stacks + 1)
		rauni.set_meta("pusenkov_talent_dmg_stacks", new_stacks)
		rauni.set_meta("pusenkov_talent_dmg_turns", 2)
		rauni.set_meta("pusenkov_talent_dmg_skip_tick", true)
		bm.log_message("⚡ Талант Пусенкова: Наносимый Рауни урон повышен на +%d%% (уровень %d/3) на 2 хода!" % [new_stacks * 50, new_stacks])
		bm.unit_updated.emit(rauni)

# Наложение дебаффа Навыка Q: получаемый урон +15% на 2 хода
static func apply_q_vulnerability(target: CombatUnit, bm: BattleManager) -> void:
	if target == null or bm == null:
		return
	target.set_meta("pusenkov_sg_q_vuln_turns", 2)
	target.set_meta("pusenkov_sg_q_vuln_skip_tick", true)
	bm.log_message("⚡ Получаемый %s урон повышен на 15%% на 2 хода!" % target.display_name)
	bm.notify_debuff_applied(target)
	bm.unit_updated.emit(target)

# След 2: В начале боя действие Пусенкова продвигается на 40%
static func apply_battle_start_traces(unit: CombatUnit, bm: BattleManager) -> void:
	if unit == null or bm == null:
		return
	unit.advance_action(40.0)
	bm.log_message("⚡ След 2: Действие Пусенкова • Хранителя небес продвинуто на 40%% в начале боя!")
	bm.action_order_changed.emit()
	bm.unit_updated.emit(unit)

# Эйдолон 2: Когда союзник пробивает уязвимость противника, Пусенков получает 12% скорости на 2 хода
static func trigger_e2(pusenkov: CombatUnit, bm: BattleManager) -> void:
	if pusenkov == null or not pusenkov.is_alive() or pusenkov.eidolon < 2 or bm == null:
		return
	var cur_turns := int(pusenkov.get_meta("pusenkov_e2_spd_turns", 0))
	if cur_turns <= 0:
		pusenkov.add_speed_modifier(0.12, 0.0)
	pusenkov.set_meta("pusenkov_e2_spd_turns", 2)
	pusenkov.set_meta("pusenkov_e2_spd_skip_tick", true)
	bm.log_message("⚡ Эйдолон 2: Скорость Пусенкова • Хранителя небес повышена на 12%% на 2 хода за пробитие уязвимости!")
	pusenkov.recalculate_action_value()
	bm.action_order_changed.emit()
	bm.unit_updated.emit(pusenkov)

# Техника (Атакующая): Наносит всем противникам 50% СА электрического урона и восстанавливает 20 энергии
static func apply_technique(enemies: Array, attacker_unit: CombatUnit, bm: BattleManager) -> void:
	if bm == null or attacker_unit == null:
		return
	bm.log_message("⚡ Атакующая техника: Пусенков • Хранитель небес вступает в бой!")
	for enemy in enemies:
		if enemy != null and enemy.is_alive():
			var res := bm.calc_dmg(attacker_unit, enemy, 0.50, 0.0, false, 0.0, 0.0, false, true, "Technique")
			var dmg: float = float(res.get("damage", 0.0))
			bm.deal_damage(enemy, dmg, attacker_unit, CombatConstants.Element.LIGHTNING, bool(res.get("crit", false)), "Technique")
	attacker_unit.gain_energy(20.0)
	bm.log_message("⚡ Техника Пусенкова: Всем противникам нанесено 50%% СА урона, восстановлено 20 ед. энергии.")
	bm.unit_updated.emit(attacker_unit)
