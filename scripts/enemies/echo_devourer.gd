class_name EchoDevourer
extends RefCounted

const ID: String = "echo_devourer"
const ATTACK_COUNT: int = 3
const SKILLS: Array[String] = ["_execute_reflection_harvest", "_execute_wither", "_execute_ultimate_skill"]

static func create_unit(slot_idx: int = 0) -> CombatUnit:
	var unit := CombatUnit.new()
	unit.setup_from_template({
		"id": ID,
		"name": "∆∑‡Í",
		"element": CombatConstants.Element.QUANTUM,
		"path": CombatConstants.Path.PRESERVATION,
		"is_ally": false,
		"is_elite": true,
		"stats": {
			"hp": 150000.0,
			"atk": 1900.0,
			"def": 850.0,
			"spd": 104.0,
			"crit_rate": 0.10,
			"crit_dmg": 0.60,
			"effect_hit_rate": 0.30,
			"effect_res": 0.25,
		},
		"toughness": 160.0,
		"weaknesses": [
			CombatConstants.Element.IMAGINARY,
			CombatConstants.Element.QUANTUM,
			CombatConstants.Element.WIND,
		],
	})
	unit.slot_index = slot_idx
	unit.set_meta("base_hp_original", 150000.0)
	unit.set_meta("base_atk_original", 1900.0)
	unit.set_meta("base_def_original", 850.0)
	unit.set_meta("base_spd_original", 104.0)
	unit.set_meta("turn_count", 0)
	unit.set_meta("wither_active", false)
	unit.set_meta("wither_pool", 0.0)
	unit.set_meta("wither_turns_active", 0)
	unit.set_meta("wither_cooldown_turns", 0)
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
		bm.log_message("  🎲 ШПЭ проверка (∆∑‡Í): Базовый %.0f%% * (1 + ШПЭ %.0f%%) * (1 - Сопр %.0f%%) = Итог %.1f%%. Ролл: %.1f%% -> %s" % [
			base_chance * 100.0, ehr * 100.0, eff_res * 100.0, final_chance * 100.0, roll * 100.0,
			"УСПЕХ" if success else "СОПРОТИВЛЕНИЕ"
		])
	return success

static func execute_turn(enemy: CombatUnit, allies: Array, bm: BattleManager) -> void:
	var turn: int = int(enemy.get_meta("turn_count", 0)) + 1
	enemy.set_meta("turn_count", turn)

	var is_wither_active := bool(enemy.get_meta("wither_active", false))
	if is_wither_active:
		var w_turns: int = int(enemy.get_meta("wither_turns_active", 0)) + 1
		enemy.set_meta("wither_turns_active", w_turns)

	var cd: int = int(enemy.get_meta("wither_cooldown_turns", 0))
	if cd > 0:
		enemy.set_meta("wither_cooldown_turns", cd - 1)

	# Ротация умений:
	# Ход 3, 6, 9... -> Ультимейт (зависит от счетчика Иссушения)
	# Ход 2, 5, 8... -> Иссушение (если не на КД и не активно), иначе обычная атака
	# Ход 1, 4, 7... -> Жатва отражений
	if turn % 3 == 0:
		_execute_ultimate_skill(enemy, allies, bm)
	elif turn % 3 == 2:
		if not is_wither_active and cd <= 0:
			_execute_wither(enemy, allies, bm)
		else:
			_execute_reflection_harvest(enemy, allies, bm)
	else:
		_execute_reflection_harvest(enemy, allies, bm)

# Способность 1: Жатва отражений (Single Target, 120% СА + похищение 10 ЭН)
static func _execute_reflection_harvest(enemy: CombatUnit, allies: Array, bm: BattleManager) -> void:
	var target := pick_target(allies)
	if target == null:
		return
	bm.log_message("🌌 %s применяет «Жатву отражений» по %s!" % [enemy.display_name, target.display_name])
	var res: Dictionary = bm.calc_dmg(enemy, target, 1.20)
	bm.deal_damage(target, float(res.get("damage", 0.0)), enemy, enemy.element, bool(res.get("crit", false)))

	if target.is_alive() and target.energy > 0.0:
		target.energy = maxf(0.0, target.energy - 10.0)
		bm.log_message("  ⚡ %s теряет 10 ед. энергии!" % target.display_name)
		bm.unit_updated.emit(target)

# Способность 2: Иссушение (Wither)
static func _execute_wither(enemy: CombatUnit, allies: Array, bm: BattleManager) -> void:
	bm.log_message("🌀☠ %s активирует «Иссушение»! Максимальное восстанавливаемое ХП всех союзников ограничено на -30%%!" % enemy.display_name)
	var captured_total: float = 0.0

	for a in allies:
		if a is CombatUnit and a.is_alive():
			var cut: float = a.stats.max_hp * 0.30
			captured_total += cut
			a.set_meta("wither_reduced_pct", 0.30)
			# Ограничиваем текущее здоровье потолком 70%
			var allowed_hp: float = a.stats.max_hp * 0.70
			if a.stats.hp > allowed_hp:
				a.stats.hp = allowed_hp
				a.hp_changed.emit(a)
			bm.unit_updated.emit(a)

	enemy.set_meta("wither_pool", captured_total)
	enemy.set_meta("wither_active", true)
	enemy.set_meta("wither_turns_active", 0)
	bm.log_message("  📊 Счётчик Иссушения накоплен: %d ед. ХП! Атакуйте %s, чтобы вернуть восстанавливаемое ХП!" % [int(captured_total), enemy.display_name])

# Способность 3: Сверхспособность
static func _execute_ultimate_skill(enemy: CombatUnit, allies: Array, bm: BattleManager) -> void:
	var is_wither_active: bool = bool(enemy.get_meta("wither_active", false))
	var wither_turns: int = int(enemy.get_meta("wither_turns_active", 0))

	# Вариант 1: Счётчик Иссушения НЕ активен ИЛИ активен менее 3-х ходов
	if not is_wither_active or wither_turns < 3:
		bm.log_message("🛡❄ %s концентрирует абсолютную энтропию: получаемый урон снижен на 40%% до сброса счётчика Иссушения!" % enemy.display_name)
		enemy.set_meta("wither_shield_buff", true)
		enemy.set_meta("dmg_reduction", 0.40)

		# Наносит выбранному союзнику 115% АТК и имеет базовый шанс 90% Заморозить
		var target := pick_target(allies)
		if target != null:
			bm.log_message("  ❄ «Крио-удар энтропии»: удар 115%% СА по %s!" % target.display_name)
			var res: Dictionary = bm.calc_dmg(enemy, target, 1.15)
			bm.deal_damage(target, float(res.get("damage", 0.0)), enemy, enemy.element, bool(res.get("crit", false)))

			if target.is_alive():
				var frozen: bool = roll_debuff(0.90, enemy, target, bm)
				if frozen:
					target.statuses.skip_next_turn = true
					target.statuses.skip_next_turn_source = "Заморозка"
					bm.log_message("  🧊 %s заморожен и пропустит следующий ход!" % target.display_name)
					bm.unit_updated.emit(target)
				else:
					bm.combat_text_spawned.emit(target, "Сопротивление контролю", Color(0.85, 0.92, 1.0), "Сопротивление", false)
					bm.log_message("  🛡 %s сопротивляется Заморозке!" % target.display_name)

	# Вариант 2: Счётчик Иссушения активен 3 или более ходов (Ярость переполнения!)
	else:
		bm.log_message("💥🌌 ВСПЛЕСК ИССУШЕНИЯ: Счётчик активен более 3-х ходов! %s обрушивает по 10 ударов по 15%% СА на каждого союзника!" % enemy.display_name)
		for a in allies:
			if a is CombatUnit and a.is_alive():
				# 10 ударов по 15% СА
				for hit in range(10):
					if not a.is_alive():
						break
					var res: Dictionary = bm.calc_dmg(enemy, a, 0.15)
					bm.deal_damage(a, float(res.get("damage", 0.0)), enemy, enemy.element, bool(res.get("crit", false)))

				if a.is_alive():
					var frozen: bool = roll_debuff(0.80, enemy, a, bm)
					if frozen:
						a.statuses.skip_next_turn = true
						a.statuses.skip_next_turn_source = "Заморозка"
						bm.log_message("  🧊 %s скован Заморозкой на 1 ход!" % a.display_name)
						bm.unit_updated.emit(a)
					else:
						bm.combat_text_spawned.emit(a, "Сопротивление контролю", Color(0.85, 0.92, 1.0), "Сопротивление", false)
						bm.log_message("  🛡 %s избегает Заморозки!" % a.display_name)

# Выбивание ХП и реакция на атаки союзников
static func on_any_ally_attack(enemy: CombatUnit, attacker: CombatUnit, bm: BattleManager) -> void:
	if enemy == null or not enemy.is_alive() or bm == null:
		return
	if bool(enemy.get_meta("echo_devourer_proc_lock", false)):
		return

	enemy.set_meta("echo_devourer_proc_lock", true)

	var is_wither_active := bool(enemy.get_meta("wither_active", false))
	var wither_pool: float = float(enemy.get_meta("wither_pool", 0.0))

	# 1. Если активно Иссушение: каждая атака выбивает 1% макс. ХП и наносит 10% от счетчика Иссушения
	if is_wither_active and wither_pool > 0.0:
		var burst_occurred := false
		var all_restored := true

		for a in bm.allies:
			if a is CombatUnit and a.is_alive():
				var cur_red: float = float(a.get_meta("wither_reduced_pct", 0.0))
				if cur_red > 0.0:
					cur_red = maxf(0.0, cur_red - 0.01)
					if cur_red <= 0.0:
						a.remove_meta("wither_reduced_pct")
					else:
						a.set_meta("wither_reduced_pct", cur_red)
						all_restored = false
					bm.unit_updated.emit(a)

		# Дополнительный истинный урон: 10% от счётчика Иссушения
		var true_dmg: float = wither_pool * 0.10
		enemy.apply_damage(true_dmg)
		bm.log_message("⚡ Выбивание Иссушения: возвращен 1%% восстанавливаемого ХП! %s получает %d чистого урона (10%% счётчика)!" % [enemy.display_name, int(true_dmg)])

		# Если макс. восстанавливаемое ХП полностью возвращено (достигнут лимит)
		if all_restored:
			var burst_dmg: float = wither_pool * 0.50
			enemy.apply_damage(burst_dmg)
			bm.log_message("💥🎉 СЧЁТЧИК ИССУШЕНИЯ ЛОПАЕТСЯ! %s получает %d сокрушительного чистого урона (50%% от счётчика)!" % [enemy.display_name, int(burst_dmg)])
			enemy.set_meta("wither_active", false)
			enemy.set_meta("wither_pool", 0.0)
			enemy.set_meta("wither_cooldown_turns", 3)
			enemy.set_meta("wither_shield_buff", false)
			enemy.set_meta("dmg_reduction", 0.0)
			for a in bm.allies:
				if a is CombatUnit:
					a.remove_meta("wither_reduced_pct")
					bm.unit_updated.emit(a)

	# 2. Базовая слабость к частым атакам: 0.5% макс. ХП (1.0% от Духов Памяти)
	var is_sprite: bool = (attacker is Memosprite) or (attacker != null and bool(attacker.get_meta("is_memosprite", false)))
	var loss_pct: float = 0.010 if is_sprite else 0.005
	var hp_loss: float = enemy.stats.max_hp * loss_pct

	enemy.stats.hp = maxf(1.0, enemy.stats.hp - hp_loss)
	if is_sprite:
		bm.log_message("💥✨ Нестабильный резонанс: атака Духа Памяти сотрясает %s! Потеряно %d ХП (1.0%% макс. ХП)!" % [enemy.display_name, int(hp_loss)])
		var sprite_cast = attacker as Memosprite
		if sprite_cast != null and sprite_cast.owner != null and sprite_cast.owner.is_alive():
			sprite_cast.owner.gain_energy(10.0)
	else:
		bm.log_message("💥 Нестабильный резонанс: частая атака союзника дестабилизирует %s (-%d ХП, 0.5%% макс. ХП)!" % [enemy.display_name, int(hp_loss)])

	bm.unit_updated.emit(enemy)
	enemy.set_meta("echo_devourer_proc_lock", false)
