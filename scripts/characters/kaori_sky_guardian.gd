class_name KaoriSkyGuardianAbilities
extends RefCounted

const ID: String = "kaori_sky_guardian"
const MAX_ENERGY: float = 180.0

static func create_unit(eidolon: int = 0) -> CombatUnit:
	var unit := CombatUnit.new()
	unit.setup_from_template({
		"id": ID,
		"name": "Каори • Хранитель небес",
		"element": CombatConstants.Element.FIRE,
		"path": CombatConstants.Path.REMEMBRANCE,
		"is_ally": true,
		"eidolon": eidolon,
		"max_energy": MAX_ENERGY,
		"stats": {
			"hp": 2600,
			"atk": 1850,
			"def": 700,
			"spd": 108,
			"crit_rate": 0.05,
			"crit_dmg": 0.50,
			"effect_hit_rate": 0.0,
			"effect_res": 0.0,
			"break_effect": 0.80, # 80% базового эффекта пробития
			"weakness_efficiency": 0.0,
			"damage_bonus": 0.0,
		},
	})
	unit.max_energy = MAX_ENERGY
	unit.energy = 0.0
	unit.set_meta("light_conduit_stacks", 0)
	return unit

static func create_kiki_definition() -> MemospriteDefinition:
	var def := MemospriteDefinition.new()
	def.id = "kiki"
	def.display_name = "Кики"
	def.element = CombatConstants.Element.FIRE
	def.path = CombatConstants.Path.REMEMBRANCE
	
	# Изначально скорость Кики равна 35% от скорости Каори,
	# а макс. ХП – 66% от макс. ХП Каори плюс 720 ед.
	def.hp_mode = MemospriteDefinition.HpMode.OWNER_SCALING
	def.hp_coefficient = 0.66
	def.hp_flat = 720.0
	
	def.speed_mode = MemospriteDefinition.SpeedMode.OWNER_SCALING
	def.speed_coefficient = 0.35
	
	def.charge_enabled = false
	
	# Все остальные характеристики идентичны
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
	
	def.skill_name = "Кики бежит на помощь!"
	def.talent_name = "Талант Кики"
	
	def.skill_callable = Callable(KaoriSkyGuardianAbilities, "execute_kiki_skill")
	def.talent_callable = Callable(KaoriSkyGuardianAbilities, "on_kiki_talent")
	
	return def

static func on_kiki_talent(_sprite: Memosprite, _ally: CombatUnit, _amount: float, _bm: BattleManager) -> void:
	pass

static func get_kaori_unit(bm: BattleManager) -> CombatUnit:
	if bm == null:
		return null
	for ally in bm.allies:
		if ally != null and ally.is_alive() and ally.id == ID:
			return ally
	return null

static func get_kiki_sprite(kaori: CombatUnit, bm: BattleManager) -> Memosprite:
	if kaori == null or bm == null:
		return null
	var sprite := MemospriteSystem.get_sprite(kaori, bm)
	if sprite != null and (sprite.id == "kiki_memosprite" or sprite.definition.id == "kiki"):
		return sprite
	for m in bm.memosprites:
		if m != null and m.owner == kaori and (m.id == "kiki_memosprite" or (m.definition != null and m.definition.id == "kiki")):
			return m
	return null

static func setup_kiki_ai(sprite: Memosprite, _owner: CombatUnit) -> void:
	if sprite == null:
		return
	sprite.set_meta("is_kiki", true)
	if sprite.ai_controller != null:
		sprite.ai_controller.clear_rules()
		var rule := MemospriteAI.ActionRule.new(
			"kiki_auto_skill",
			100,
			Callable(KaoriSkyGuardianAbilities, "can_kiki_act"),
			Callable(KaoriSkyGuardianAbilities, "execute_kiki_skill"),
			Callable(KaoriSkyGuardianAbilities, "select_kiki_target")
		)
		sprite.ai_controller.add_rule(rule)

static func can_kiki_act(_sprite: Memosprite, _bm: BattleManager) -> bool:
	return true

static func select_kiki_target(_sprite: Memosprite, bm: BattleManager) -> CombatUnit:
	if bm == null:
		return null
	var enemies := bm.get_living_enemies()
	if enemies.is_empty():
		return null
	# Отдает предпочтение противникам со статусом Тысячегранная призма
	for enemy in enemies:
		if enemy != null and enemy.is_alive() and enemy.has_meta("kaori_prism"):
			return enemy
	return MemospriteAI.select_target_default(_sprite, bm)

# Базовая атака: Наносит 100% СА огненного урона выбранному противнику
static func execute_basic_attack(attacker: CombatUnit, target: CombatUnit, bm: BattleManager) -> void:
	var res := bm.calc_dmg(attacker, target, 1.0, 0.0, false, 0.0, 0.0, false, true, "Basic")
	var dmg: float = float(res.get("damage", 0.0))
	bm.deal_damage(target, dmg, attacker, attacker.element, bool(res.get("crit", false)), "Basic")
	ToughnessSystem.apply_weakness_hit(attacker, target, bm, 10.0 / 30.0)
	
	if target.has_meta("kaori_prism"):
		trigger_prism_extra_hit(attacker, target, bm)
		
	bm.gain_skill_point()
	bm.gain_energy_with_err(attacker, 20.0)
	bm.log_message("🔥 %s использует Базовую атаку по %s (100%% СА, 10 стойкости)!" % [attacker.display_name, target.display_name])

# Навык Q - 1 SP: Добавляет огненную уязвимость на 2 хода, наносит (0.2 * ЭП + 200%) от СА, накладывает Тысячегранную призму
static func execute_skill_q(attacker: CombatUnit, target: CombatUnit, bm: BattleManager) -> void:
	if target == null or not target.is_alive() or not bm.enemies.has(target):
		target = null
		for enemy in bm.enemies:
			if enemy != null and enemy.is_alive() and enemy.has_meta("kaori_prism"):
				target = enemy
				break
		if target == null:
			for enemy in bm.enemies:
				if enemy != null and enemy.is_alive():
					target = enemy
					break
	if target == null:
		return

	var is_e1 := attacker.eidolon >= 1
	if not is_e1:
		bm.spend_skill_points(1)
	else:
		bm.log_message("💎 Эйдолон 1: Навык Q Каори не расходует очки навыков!")
		
	# Добавляет выбранному противнику огненную уязвимость на 2 хода
	apply_fire_weakness(target, 2, bm)
	
	# Накладывает статус Тысячегранная призма (может существовать только один)
	for enemy in bm.enemies:
		if enemy != null and enemy.has_meta("kaori_prism") and enemy != target:
			enemy.remove_meta("kaori_prism")
			bm.unit_updated.emit(enemy)
	target.set_meta("kaori_prism", true)
	bm.log_message("💎 На %s наложен статус «Тысячегранная призма»!" % target.display_name)
	bm.unit_updated.emit(target)
	
	# Расчет урона: (0.2 * ЭП + 200%) от СА
	var eff_be := attacker.get_effective_be()
	var mult: float = 0.2 * eff_be + 2.0
	var res := bm.calc_dmg(attacker, target, mult, 0.0, false, 0.0, 0.0, false, true, "Skill")
	var dmg: float = float(res.get("damage", 0.0))
	bm.deal_damage(target, dmg, attacker, attacker.element, bool(res.get("crit", false)), "Skill")
	ToughnessSystem.apply_weakness_hit(attacker, target, bm, 30.0 / 30.0)
	
	# Дополнительный урон Тысячегранной призмы
	trigger_prism_extra_hit(attacker, target, bm)
	
	bm.gain_energy_with_err(attacker, 30.0)
	bm.log_message("🔥 %s использует Навык Q по %s (%.0f%% СА, 30 стойкости)!" % [attacker.display_name, target.display_name, mult * 100.0])

# Навык E - 1 Проводник света: Призывает духа памяти Кики или лечит ее на 40% макс. ХП + 300
static func execute_skill_e(attacker: CombatUnit, bm: BattleManager) -> void:
	var stacks: int = int(attacker.get_meta("light_conduit_stacks", 0))
	if stacks < 1:
		bm.log_message("❌ У %s недостаточно зарядов «Проводник света» для использования Навыка E!" % attacker.display_name)
		return
		
	attacker.set_meta("light_conduit_stacks", stacks - 1)
	var kiki := get_kiki_sprite(attacker, bm)
	if kiki != null:
		kiki.set_meta("light_conduit_stacks", stacks - 1)
		
	if kiki == null or not kiki.is_alive():
		var def := create_kiki_definition()
		kiki = MemospriteSystem.summon(attacker, def, bm)
		setup_kiki_ai(kiki, attacker)
		if attacker.eidolon >= 4:
			kiki.set_meta("e4_cc_immune", true)
		kiki.set_meta("light_conduit_stacks", attacker.get_meta("light_conduit_stacks", 0))
		bm.log_message("☀️ Навык E: Израсходован 1 «Проводник света». Дух памяти Кики призван на поле боя!")
	else:
		MemospriteSystem.dispel_crowd_control(kiki)
		var heal_amt: float = kiki.stats.max_hp * 0.40 + 300.0
		kiki.heal(heal_amt)
		bm.log_message("☀️ Навык E: Израсходован 1 «Проводник света». Кики восстановлено %d ХП (40%% макс. ХП + 300)!" % int(heal_amt))
		bm.unit_updated.emit(kiki)
		
	bm.gain_energy_with_err(attacker, 30.0)
	bm.unit_updated.emit(attacker)

# Сверхспособность (180 Energy): Призывает Кики и продвигает её действие на 40% (только если Кики не призвана) или проводит Совместную атаку
static func execute_ultimate(attacker: CombatUnit, bm: BattleManager) -> void:
	var kiki := get_kiki_sprite(attacker, bm)
	
	if kiki == null or not kiki.is_alive():
		bm.log_message("🌌 СВЕРХСПОСОБНОСТЬ: Каори • Хранитель небес призывает духа памяти Кики и продвигает её действие на 40%!")
		var def := create_kiki_definition()
		kiki = MemospriteSystem.summon(attacker, def, bm)
		setup_kiki_ai(kiki, attacker)
		if attacker.eidolon >= 4:
			kiki.set_meta("e4_cc_immune", true)
		kiki.set_meta("light_conduit_stacks", attacker.get_meta("light_conduit_stacks", 0))
		MemospriteSystem.advance_action(kiki, 40.0, bm)
		bm.unit_updated.emit(attacker)
		return
		
	bm.log_message("🌌 СВЕРХСПОСОБНОСТЬ: Каори • Хранитель небес и Кики проводят Совместную атаку!")
	bm.set_meta("in_kaori_joint_attack", true)
	
	var enemies := bm.get_living_enemies()
	# 1. Каори наносит всем противникам 100% СА и 10 единиц стойкости (игнорирует типы уязвимостей)
	for enemy in enemies:
		if enemy != null and enemy.is_alive():
			var res_k := bm.calc_dmg(attacker, enemy, 1.0, 0.0, false, 0.0, 0.0, false, true, "Ultimate")
			var dmg_k: float = float(res_k.get("damage", 0.0))
			bm.deal_damage(enemy, dmg_k, attacker, attacker.element, bool(res_k.get("crit", false)), "Ultimate")
			ToughnessSystem.apply_weakness_hit(attacker, enemy, bm, 10.0 / 30.0, true)
			if enemy.has_meta("kaori_prism"):
				trigger_prism_extra_hit(attacker, enemy, bm)
				
	# 2. Кики наносит всем противникам (0.5 * ЭП + 100)% СА и 40 единиц стойкости (игнорирует типы уязвимостей)
	var kiki_eff_be := kiki.get_effective_be()
	var kiki_mult: float = 0.5 * kiki_eff_be + 1.0
	for enemy in bm.get_living_enemies():
		if enemy != null and enemy.is_alive():
			var res_ki := bm.calc_dmg(kiki, enemy, kiki_mult, 0.0, false, 0.0, 0.0, false, true, "Ultimate")
			var dmg_ki: float = float(res_ki.get("damage", 0.0))
			var was_broken := enemy.statuses.toughness_broken
			bm.deal_damage(enemy, dmg_ki, kiki, kiki.element, bool(res_ki.get("crit", false)), "Ultimate")
			ToughnessSystem.apply_weakness_hit(kiki, enemy, bm, 40.0 / 30.0, true)
			
			if enemy.has_meta("kaori_prism"):
				on_kiki_attack_prism_target(kiki, bm)
				trigger_prism_extra_hit(kiki, enemy, bm)
				
			# След 2: Преобразование урона стойкости (40) в Суперпробитие по пробитой цели
			if was_broken and enemy.is_alive():
				apply_kiki_trace2_super_break(kiki, enemy, 40.0, bm)
				
	bm.remove_meta("in_kaori_joint_attack")
	bm.unit_updated.emit(attacker)
	bm.unit_updated.emit(kiki)

# Навык духа памяти: Кики бежит на помощь!
# Наносит противнику (140 + 0.5 * ЭП)% СА и 30 стойкости. Соседним: 70% СА и 10 стойкости.
static func execute_kiki_skill(kiki: Memosprite, target: CombatUnit, bm: BattleManager) -> void:
	if kiki == null or target == null or not target.is_alive() or bm == null:
		return
		
	bm.set_meta("in_kiki_skill_action", true)
	var kaori := get_kaori_unit(bm)
	var eff_be := kiki.get_effective_be()
	var main_mult: float = 1.40 + 0.5 * eff_be
	
	bm.log_message("🐾 Кики использует Навык «Кики бежит на помощь!» по %s!" % target.display_name)
	
	# Главная цель
	var was_broken_main := target.statuses.toughness_broken
	var res_main := bm.calc_dmg(kiki, target, main_mult, 0.0, false, 0.0, 0.0, false, true, "Skill")
	var dmg_main: float = float(res_main.get("damage", 0.0))
	bm.deal_damage(target, dmg_main, kiki, kiki.element, bool(res_main.get("crit", false)), "Skill")
	ToughnessSystem.apply_weakness_hit(kiki, target, bm, 30.0 / 30.0)
	
	if target.has_meta("kaori_prism"):
		on_kiki_attack_prism_target(kiki, bm)
		trigger_prism_extra_hit(kiki, target, bm)
		
	if was_broken_main and target.is_alive():
		apply_kiki_trace2_super_break(kiki, target, 30.0, bm)
		
	# Два окружающих противника: 70% СА и 10 стойкости
	var adjacents := bm.get_adjacent_enemies(target)
	var living_adj: Array[CombatUnit] = []
	for adj in adjacents:
		if adj != null and adj.is_alive():
			living_adj.append(adj)

	if living_adj.is_empty():
		# Если задет только один враг, то соседние удары перенаправляются на него
		bm.log_message("🐾 «Кики бежит на помощь!»: Задет только один враг (%s), соседние удары (2x 70%% СА, 2x 10 стойкости) перенаправлены на него!" % target.display_name)
		for i in range(2):
			if not target.is_alive():
				break
			var was_broken_red := target.statuses.toughness_broken
			var res_red := bm.calc_dmg(kiki, target, 0.70, 0.0, false, 0.0, 0.0, false, true, "Skill")
			var dmg_red: float = float(res_red.get("damage", 0.0))
			bm.deal_damage(target, dmg_red, kiki, kiki.element, bool(res_red.get("crit", false)), "Skill")
			ToughnessSystem.apply_weakness_hit(kiki, target, bm, 10.0 / 30.0)

			if target.has_meta("kaori_prism"):
				on_kiki_attack_prism_target(kiki, bm)
				trigger_prism_extra_hit(kiki, target, bm)

			if was_broken_red and target.is_alive():
				apply_kiki_trace2_super_break(kiki, target, 10.0, bm)
	else:
		for adj in living_adj:
			var was_broken_adj := adj.statuses.toughness_broken
			var res_adj := bm.calc_dmg(kiki, adj, 0.70, 0.0, false, 0.0, 0.0, false, true, "Skill")
			var dmg_adj: float = float(res_adj.get("damage", 0.0))
			bm.deal_damage(adj, dmg_adj, kiki, kiki.element, bool(res_adj.get("crit", false)), "Skill")
			ToughnessSystem.apply_weakness_hit(kiki, adj, bm, 10.0 / 30.0)
			
			if adj.has_meta("kaori_prism"):
				on_kiki_attack_prism_target(kiki, bm)
				trigger_prism_extra_hit(kiki, adj, bm)
				
			if was_broken_adj and adj.is_alive():
				apply_kiki_trace2_super_break(kiki, adj, 10.0, bm)
				
	bm.remove_meta("in_kiki_skill_action")
	if kaori != null:
		bm.gain_energy_with_err(kaori, 20.0)
	bm.unit_updated.emit(kiki)

# Талант Кики: При атаке цели со статусом Тысячегранная призма скорость повышается на 55 (макс 5 стаков)
static func on_kiki_attack_prism_target(kiki: Memosprite, bm: BattleManager) -> void:
	if kiki == null or bm == null:
		return
	var cur_stacks: int = int(kiki.get_meta("kiki_prism_spd_stacks", 0))
	if cur_stacks < 5:
		var new_stacks := cur_stacks + 1
		kiki.set_meta("kiki_prism_spd_stacks", new_stacks)
		kiki.add_speed_modifier(0.0, 55.0)
		bm.log_message("🐾 Талант Кики: Скорость Кики повышена на +55 за атаку по Тысячегранной призме (%d/5, СКР: %.0f)!" % [new_stacks, kiki.stats.get_effective_spd()])
		bm.action_order_changed.emit()
		bm.unit_updated.emit(kiki)

# Дополнительный урон Тысячегранной призмы: 30% СА Каори и срез 10 стойкости вне уязвимости
static func trigger_prism_extra_hit(attacker: CombatUnit, target: CombatUnit, bm: BattleManager) -> void:
	if attacker == null or target == null or not target.is_alive() or bm == null:
		return
	if not target.has_meta("kaori_prism"):
		return
	if bm.has_meta("in_prism_proc"):
		return
		
	bm.set_meta("in_prism_proc", true)
	var kaori := get_kaori_unit(bm)
	var proc_actor: CombatUnit = kaori if (kaori != null and kaori.is_alive()) else attacker
	var kaori_atk: float = proc_actor.stats.atk
	var extra_dmg: float = kaori_atk * 0.30
	
	bm.deal_damage(target, extra_dmg, proc_actor, CombatConstants.Element.FIRE, false, "Тысячегранная призма")
	ToughnessSystem.apply_weakness_hit(proc_actor, target, bm, 10.0 / 30.0, true)
	bm.log_message("💎 Тысячегранная призма (Каори): %s получает дополнительный урон %d и теряет 10 стойкости вне зависимости от уязвимостей!" % [target.display_name, int(extra_dmg)])
	bm.remove_meta("in_prism_proc")

# След 2: Преобразование урона стойкости в Суперпробитие (100% при ЭП >= 150%, 150% при ЭП >= 300%)
static func apply_kiki_trace2_super_break(kiki: Memosprite, target: CombatUnit, base_tgh: float, bm: BattleManager) -> void:
	if kiki == null or target == null or not target.is_alive() or bm == null:
		return
	var eff_be := kiki.get_effective_be()
	var ratio := 0.0
	if eff_be >= 3.0:
		ratio = 1.50
	elif eff_be >= 1.5:
		ratio = 1.00
		
	if ratio > 0.0:
		var sb_dmg := DamageCalculator.calc_super_break_damage(kiki, target, base_tgh) * ratio
		bm.deal_damage(target, sb_dmg, kiki, kiki.element, false, "Суперпробитие")
		bm.log_message("🐾 След 2 Кики: Урон стойкости по пробитой цели %s конвертирован в %d урона Суперпробития (%.0f%%)!" % [target.display_name, int(sb_dmg), ratio * 100.0])

# Обработка события пробития уязвимости противника
static func on_enemy_weakness_broken(attacker: CombatUnit, target: CombatUnit, bm: BattleManager) -> void:
	if bm == null or target == null:
		return
	var kaori := get_kaori_unit(bm)
	if kaori == null or not kaori.is_alive():
		return
	var kiki := get_kiki_sprite(kaori, bm)
	
	var is_kaori := attacker != null and attacker.id == ID
	var is_kiki := attacker != null and (attacker.id == "kiki_memosprite" or bool(attacker.get_meta("is_kiki", false)))
	
	if is_kaori or is_kiki:
		# Талант: +5 энергии и восстановление 5% макс. ХП + 120
		bm.gain_energy_with_err(kaori, 5.0)
		var heal_target: CombatUnit = attacker if attacker != null else kaori
		var heal_amt: float = heal_target.stats.max_hp * 0.05 + 120.0
		heal_target.heal(heal_amt)
		bm.log_message("🕊 Талант Каори: %s восстанавливает +5 энергии и %d ХП за пробитие уязвимости!" % [heal_target.display_name, int(heal_amt)])
		bm.unit_updated.emit(heal_target)
		bm.unit_updated.emit(kaori)
		
		# Талант духа памяти: Во время своего хода или совместной атаки
		if is_kiki:
			var is_kiki_turn := bm.current_unit == attacker
			var is_joint := bool(bm.get_meta("in_kaori_joint_attack", false))
			if is_kiki_turn or is_joint:
				var kiki_unit: Memosprite = attacker as Memosprite if attacker is Memosprite else kiki
				if kiki_unit != null:
					var extra_break_dmg: float = (0.8 * kiki_unit.get_effective_be()) * kiki_unit.stats.atk
					bm.deal_damage(target, extra_break_dmg, kiki_unit, CombatConstants.Element.FIRE, false, "KikiTalentBreakExtra")
					bm.log_message("✨ Талант Кики: Дополнительный урон за пробитие стойкости %d (0.8 ЭП)!" % int(extra_break_dmg))
					if target.has_meta("kaori_prism"):
						trigger_prism_extra_hit(kiki_unit, target, bm)
					
					# Получает 1 уровень «Проводник света» (макс 3, каждый +20% ЭП)
					var cur_stacks := int(kiki_unit.get_meta("light_conduit_stacks", 0))
					var new_stacks := mini(cur_stacks + 1, 3)
					kiki_unit.set_meta("light_conduit_stacks", new_stacks)
					kaori.set_meta("light_conduit_stacks", new_stacks)
					bm.log_message("☀️ Талант Кики: Получен заряд «Проводник света» (%d/3)! Эффект пробития Кики +20%%." % new_stacks)
					bm.unit_updated.emit(kiki_unit)
					bm.unit_updated.emit(kaori)
					
					# Эйдолон 2: Дополнительный ход при пробитии уязвимости
					if kaori.eidolon >= 2:
						check_and_grant_e2_extra_turn(kiki_unit, bm, "пробитие уязвимости")
	else:
		# Любой другой союзник пробивает, когда Кики на поле боя: Кики наносит (0.2 * ЭП)% от СА Кики
		if kiki != null and kiki.is_alive():
			var ally_break_dmg: float = (0.2 * kiki.get_effective_be()) * kiki.stats.atk
			bm.deal_damage(target, ally_break_dmg, kiki, CombatConstants.Element.FIRE, false, "KikiAllyBreakTalent")
			bm.log_message("🕊 Талант Каори: Кики наносит %s урон %d (0.2 ЭП) за пробитие уязвимости союзником!" % [target.display_name, int(ally_break_dmg)])
			if target.has_meta("kaori_prism"):
				trigger_prism_extra_hit(kiki, target, bm)

# Эйдолон 2: Победа над противником или пробитие даёт Кики 1 дополнительный ход (1 раз за ход)
static func check_and_grant_e2_extra_turn(kiki: Memosprite, bm: BattleManager, reason: String = "") -> void:
	if kiki == null or bm == null:
		return
	var kaori := get_kaori_unit(bm)
	if kaori == null or kaori.eidolon < 2:
		return
	if bool(kiki.get_meta("e2_extra_turn_used_this_turn", false)):
		return
		
	kiki.set_meta("e2_extra_turn_used_this_turn", true)
	kiki.set_meta("is_extra_turn", true)
	if bm.current_unit == kiki:
		kiki.set_meta("kiki_extra_turn_pending", true)
	else:
		kiki.action_value = 0.0
		bm.action_order_changed.emit()
	bm.log_message("⚡ Эйдолон 2: Кики получает дополнительный ход (%s)!" % reason)

# Эйдолон 4: Игнорирование контроля и продвижение действия на 50%
static func check_kiki_cc_attempt(target: CombatUnit, bm: BattleManager) -> bool:
	if target == null:
		return false
	if target.id == "kiki_memosprite" or bool(target.get_meta("is_kiki", false)):
		var kaori := get_kaori_unit(bm)
		if (kaori != null and kaori.eidolon >= 4) or bool(target.get_meta("e4_cc_immune", false)):
			target.advance_action(50.0)
			if bm != null:
				bm.log_message("🛡️ Эйдолон 4: Кики игнорирует попытку наложения эффекта контроля, её действие продвинуто на 50%!")
				bm.action_order_changed.emit()
			return true
	return false

# Наложение огненной уязвимости на N ходов
static func apply_fire_weakness(target: CombatUnit, turns: int, bm: BattleManager) -> void:
	if target == null:
		return
	if not CombatConstants.Element.FIRE in target.weaknesses:
		target.weaknesses.append(CombatConstants.Element.FIRE)
		target.set_meta("kaori_sg_added_fire_weakness", true)
	target.set_meta("kaori_sg_fire_weakness_turns", turns)
	target.set_meta("kaori_sg_fire_weakness_skip_tick", true)
	if bm != null:
		bm.log_message("🔥 На %s наложена огненная уязвимость на %d хода!" % [target.display_name, turns])
		bm.unit_updated.emit(target)

# Техника: Накладывает на всех противников огненную уязвимость на 2 хода,
# наносит (ЭП * 0.3)% СА и снижает стойкость на 20 единиц
static func apply_technique(enemies: Array, attacker_unit: CombatUnit, bm: BattleManager) -> void:
	if bm == null or attacker_unit == null:
		return
	bm.log_message("🔥 Атакующая техника: Каори • Хранитель небес вступает в бой!")
	var eff_be := attacker_unit.get_effective_be()
	var mult: float = eff_be * 0.30
	for enemy in enemies:
		if enemy != null and enemy.is_alive():
			apply_fire_weakness(enemy, 2, bm)
			var res := bm.calc_dmg(attacker_unit, enemy, mult, 0.0, false, 0.0, 0.0, false, true, "Technique")
			var dmg: float = float(res.get("damage", 0.0))
			bm.deal_damage(enemy, dmg, attacker_unit, attacker_unit.element, bool(res.get("crit", false)), "Technique")
			ToughnessSystem.apply_weakness_hit(attacker_unit, enemy, bm, 20.0 / 30.0)
