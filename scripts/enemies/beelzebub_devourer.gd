class_name BeelzebubDevourerBoss
extends RefCounted

## Вельзевул • Пожиратель Света — Недельный Босс (3 Фазы)
## Распределение ХП по фазам: 1 : 1 : 2 (420k : 420k : 840k)
## Высокая базовая скорость: 140
## Уязвимости: Ветряной, Квантовый, Физический
## Музыка: Фаза 1 — Hourglass (ENMY), Фаза 2 и 3 — Nuit blanche (Iñigo Montoya)
## Тактика: Команды Духов Памяти и Хранители небес

const CorruptedLightDevourer = preload("res://scripts/enemies/corrupted_light_devourer.gd")

const ID: String = "beelzebub_devourer"
const PHASE_1_HP: float = 420000.0
const PHASE_2_HP: float = 420000.0
const PHASE_3_HP: float = 840000.0
const BASE_SPD: float = 140.0

const SATIETY_MAX: float = 100.0
const SATIETY_DRAIN_PER_ACTION: float = 12.0
const SATIETY_DRAIN_PER_20_AV: float = 5.0
const SATIETY_DRAIN_ULT: float = 28.0
const SATIETY_GAIN_MOON_MAIDEN: float = 20.0
const SATIETY_GAIN_MOON_PRAYER: float = 60.0
const SATIETY_GAIN_BREAK: float = 15.0

const MOON_PRAYER_MAX_CHARGES: int = 16
const SACRIFICE_FIRE_DAMAGE: float = 666666.0
const MAX_ECLIPSE_STACKS: int = 6

static func create_unit(slot_idx: int = 2) -> CombatUnit:
	var unit := CombatUnit.new()
	unit.setup_from_template({
		"id": ID,
		"name": "Вельзевул • Пожиратель Света",
		"element": CombatConstants.Element.QUANTUM,
		"path": CombatConstants.Path.DESTRUCTION,
		"is_ally": false,
		"is_elite": true,
		"stats": {
			"hp": PHASE_1_HP,
			"atk": 2200.0,
			"def": 1800.0,
			"spd": BASE_SPD,
			"crit_rate": 0.15,
			"crit_dmg": 0.65,
			"effect_hit_rate": 0.40,
			"effect_res": 0.40,
		},
		"toughness": 420.0,
		"weaknesses": [
			CombatConstants.Element.WIND,
			CombatConstants.Element.QUANTUM,
			CombatConstants.Element.PHYSICAL,
		],
	})
	unit.slot_index = slot_idx
	unit.set_meta("base_hp_original", PHASE_1_HP)
	unit.set_meta("base_atk_original", 2200.0)
	unit.set_meta("base_def_original", 1200.0)
	unit.set_meta("base_spd_original", BASE_SPD)
	unit.set_meta("phase", 1)
	unit.set_meta("max_phases", 3)
	unit.set_meta("phase_2_hp", PHASE_2_HP)
	unit.set_meta("phase_3_hp", PHASE_3_HP)
	unit.set_meta("phase_2_atk", 2350.0)
	unit.set_meta("phase_3_atk", 2550.0)
	unit.set_meta("phase_2_def", 1250.0)
	unit.set_meta("phase_3_def", 1350.0)
	unit.set_meta("turn_count", 0)
	unit.set_meta("turn_p2_count", 0)
	unit.set_meta("turn_p3_count", 0)
	unit.set_meta("is_weekly_boss", true)
	unit.set_meta("is_boss", true)
	unit.set_meta("cannot_be_executed", true)
	unit.set_meta("cannot_be_split", true)
	unit.set_meta("all_res_20", true)
	unit.set_meta("beel_eclipse_stacks", 0)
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

static func _get_eclipse_atk_bonus(boss: CombatUnit) -> float:
	return float(clampi(int(boss.get_meta("beel_eclipse_stacks", 0)), 0, MAX_ECLIPSE_STACKS)) * 0.05

static func add_eclipse_stack(boss: CombatUnit, amount: int, bm: BattleManager) -> void:
	if boss == null or not boss.is_alive() or boss.id != ID:
		return
	var cur: int = int(boss.get_meta("beel_eclipse_stacks", 0))
	var nxt: int = mini(MAX_ECLIPSE_STACKS, cur + amount)
	if nxt != cur:
		boss.set_meta("beel_eclipse_stacks", nxt)
		if bm != null:
			bm.unit_updated.emit(boss)

static func shatter_eclipse_stacks(boss: CombatUnit, reason: String, bm: BattleManager, source_unit: CombatUnit = null) -> void:
	if boss == null or not boss.is_alive() or boss.id != ID or bm == null:
		return
	var cur: int = int(boss.get_meta("beel_eclipse_stacks", 0))
	if cur <= 0:
		return
	boss.set_meta("beel_eclipse_stacks", 0)
	var base_hp_for_shatter: float = boss.stats.max_hp
	if boss.has_meta("anomaly_simulation_target") or boss.has_meta("is_infinite_hp"):
		base_hp_for_shatter = PHASE_2_HP
	var true_dmg: float = base_hp_for_shatter * (0.015 * float(cur))
	boss.set_meta("beel_vfx_event", "eclipse_shatter")
	bm.log_message("☀️💥 %s раскалывает %d ур. «Затмения» %s! Босс получает %d чистого урона!" % [
		reason, cur, boss.display_name, int(true_dmg)
	])
	bm.deal_damage(boss, true_dmg, source_unit, -1, false, "True Damage")
	bm.unit_updated.emit(boss)

static func on_toughness_broken(boss: CombatUnit, bm: BattleManager) -> void:
	if boss == null or boss.id != ID or bm == null:
		return
	if bm.beel_satiety_active:
		bm.modify_beelzebub_satiety(SATIETY_GAIN_BREAK, "Пробитие уязвимости")
	shatter_eclipse_stacks(boss, "Пробитие уязвимости", bm)

# --- ПЕРЕХОДЫ ФАЗ ---

static func trigger_phase_2(boss: CombatUnit, bm: BattleManager) -> void:
	boss.set_meta("phase", 2)
	boss.set_meta("turn_p2_count", 0)
	boss.set_meta("beel_eclipse_stacks", 0)
	if boss.has_meta("pending_phase_transition"):
		boss.remove_meta("pending_phase_transition")
	if boss.statuses != null:
		boss.statuses.cleanse_all()
		boss.statuses.skip_next_turn = false
		boss.statuses.toughness_broken = false

	var base_p2_hp: float = float(boss.get_meta("phase_2_hp", PHASE_2_HP))
	var p2_hp: float = bm.get_admin_scaled_hp(base_p2_hp) if bm != null else base_p2_hp
	var p2_atk: float = float(boss.get_meta("phase_2_atk", 2350.0))
	var p2_def: float = float(boss.get_meta("phase_2_def", 1250.0))
	boss.stats.max_hp = p2_hp
	boss.stats.hp = p2_hp
	boss.stats.atk = p2_atk
	boss.stats.def = p2_def
	boss.stats.spd = BASE_SPD
	boss._base_spd = BASE_SPD
	boss.set_meta("base_hp_original", p2_hp)
	boss.set_meta("base_atk_original", p2_atk)
	boss.set_meta("base_def_original", p2_def)
	boss.set_meta("base_spd_original", BASE_SPD)
	boss.max_toughness = 420.0
	boss.toughness = 420.0
	boss.recalculate_action_value()
	boss.set_meta("beel_vfx_event", "phase2")

	if bm != null:
		bm.activate_beelzebub_satiety()
		bm.unlock_moon_maiden_prayer()
		bm.log_message("👑🌑 ФАЗА 2: %s раскрывает пасть Бездны (%d ХП)! Активирована шкала «Насыщения» (100%%) и открыта Помощь «Молитва Девы луны»!" % [
			boss.display_name, int(p2_hp)
		])
		bm.unit_updated.emit(boss)
		bm.action_order_changed.emit()

static func trigger_phase_3(boss: CombatUnit, bm: BattleManager) -> void:
	boss.set_meta("phase", 3)
	boss.set_meta("turn_p3_count", 0)
	boss.set_meta("beel_eclipse_stacks", 0)
	if boss.has_meta("pending_phase_transition"):
		boss.remove_meta("pending_phase_transition")
	if boss.statuses != null:
		boss.statuses.cleanse_all()
		boss.statuses.skip_next_turn = false
		boss.statuses.toughness_broken = false

	var base_p3_hp: float = float(boss.get_meta("phase_3_hp", PHASE_3_HP))
	var p3_hp: float = bm.get_admin_scaled_hp(base_p3_hp) if bm != null else base_p3_hp
	var p3_atk: float = float(boss.get_meta("phase_3_atk", 2550.0))
	var p3_def: float = float(boss.get_meta("phase_3_def", 1350.0))
	boss.stats.max_hp = p3_hp
	boss.stats.hp = p3_hp
	boss.stats.atk = p3_atk
	boss.stats.def = p3_def
	boss.stats.spd = BASE_SPD
	boss._base_spd = BASE_SPD
	boss.set_meta("base_hp_original", p3_hp)
	boss.set_meta("base_atk_original", p3_atk)
	boss.set_meta("base_def_original", p3_def)
	boss.set_meta("base_spd_original", BASE_SPD)
	boss.max_toughness = 480.0
	boss.toughness = 480.0
	boss.recalculate_action_value()
	boss.set_meta("beel_vfx_event", "phase3")

	if bm != null:
		if not bm.beel_satiety_active:
			bm.activate_beelzebub_satiety()
		if not bm.moon_prayer_unlocked:
			bm.unlock_moon_maiden_prayer()
		bm.log_message("👑🔥 ФАЗА 3: %s поглощает остатки света (%d ХП — в 2 раза больше)! Дева луны возносит молитву Человечеству — открыта Помощь «Молитва Девы луны»!" % [
			boss.display_name, int(p3_hp)
		])
		bm.unit_updated.emit(boss)
		bm.action_order_changed.emit()

# --- ОСНОВНОЙ ЦИКЛ ХОДА ---

static func execute_turn(enemy: CombatUnit, allies: Array, bm: BattleManager) -> void:
	var phase: int = int(enemy.get_meta("phase", 1))
	add_eclipse_stack(enemy, 1, bm)
	if bm != null and bm.moon_prayer_unlocked and not bm.moon_prayer_scripted_locked:
		bm.add_moon_prayer_charge(2, "Действие Вельзевул • Пожирателя Света")

	# Правило боссов (AGENTS.md §9): после длительного контроля/задержки — сильнейшее умение фазы
	if enemy.has_heavy_cc_or_delay():
		enemy.consume_heavy_cc_or_delay()
		bm.log_message("👑⚡ %s срывает оковы контроля и немедленно обрушивает сильнейшую способность!" % enemy.display_name)
		match phase:
			1:
				_skill_p1_bounce_barrage(enemy, allies, bm)
			2:
				_drain_satiety_for_action(enemy, bm)
				if bm.phase != BattleManager.Phase.RUNNING:
					return
				_skill_starvation_blast(enemy, allies, bm)
			_:
				_skill_p3_ultimate(enemy, allies, bm)
		return

	match phase:
		1:
			_execute_phase_1(enemy, allies, bm)
		2:
			_execute_phase_2(enemy, allies, bm)
		_:
			_execute_phase_3(enemy, allies, bm)

static func _drain_satiety_for_action(enemy: CombatUnit, bm: BattleManager, amount: float = SATIETY_DRAIN_PER_ACTION) -> void:
	if bm == null or not bm.beel_satiety_active:
		return
	bm.modify_beelzebub_satiety(-amount, enemy.display_name)

# --- ФАЗА 1 ---
static func _execute_phase_1(enemy: CombatUnit, allies: Array, bm: BattleManager) -> void:
	var turn: int = int(enemy.get_meta("turn_count", 0)) + 1
	enemy.set_meta("turn_count", turn)
	match turn % 4:
		1:
			_skill_p1_single(enemy, allies, bm)
		2:
			_skill_starvation_blast(enemy, allies, bm)
		3:
			_skill_p1_aoe(enemy, allies, bm)
		0:
			_skill_p1_bounce_barrage(enemy, allies, bm)

# --- ФАЗА 2 ---
static func _execute_phase_2(enemy: CombatUnit, allies: Array, bm: BattleManager) -> void:
	var turn_p2: int = int(enemy.get_meta("turn_p2_count", 0)) + 1
	enemy.set_meta("turn_p2_count", turn_p2)
	_drain_satiety_for_action(enemy, bm)
	if bm.phase != BattleManager.Phase.RUNNING:
		return
	if enemy.has_meta("anomaly_simulation_target") and (turn_p2 == 1 or turn_p2 % 3 == 1):
		summon_anomaly_corrupted_devourers(enemy, bm)
	match turn_p2 % 4:
		1:
			_skill_p2_aoe(enemy, allies, bm)
		2:
			_skill_starvation_blast(enemy, allies, bm)
		3:
			_skill_p2_blast(enemy, allies, bm)
		0:
			_skill_madness_sacrifice(enemy, allies, bm)

static func summon_anomaly_corrupted_devourers(boss: CombatUnit, bm: BattleManager) -> int:
	if boss == null or bm == null or not boss.is_alive():
		return 0
	# Убираем мёртвые призванные элитки с поля
	var to_remove: Array[CombatUnit] = []
	var alive_summons: int = 0
	for e in bm.enemies:
		if e is CombatUnit and e != boss:
			if not e.is_alive():
				to_remove.append(e)
			elif bool(e.get_meta("anomaly_beel_summon", false)):
				alive_summons += 1
	for dead_e in to_remove:
		bm.enemies.erase(dead_e)

	if alive_summons >= 2:
		if not to_remove.is_empty():
			bm.enemies_reshuffled.emit()
		return 0

	var spawned: int = 0
	for slot in [1, 3]:
		if alive_summons + spawned >= 2:
			break
		var slot_occupied := false
		for e in bm.enemies:
			if e is CombatUnit and e.is_alive() and e.slot_index == slot:
				slot_occupied = true
				break
		if not slot_occupied:
			var elite: CombatUnit = CorruptedLightDevourer.create_unit(slot)
			elite.set_meta("anomaly_beel_summon", true)
			elite.set_meta("anomaly_summon_owner", boss)
			elite.recalculate_action_value()
			elite.action_value = elite.base_action_value
			if boss.has_meta("anomaly_cycle_dmg_buff"):
				elite.set_meta("anomaly_cycle_dmg_buff", boss.get_meta("anomaly_cycle_dmg_buff", 0.0))
			bm.enemies.append(elite)
			spawned += 1

	bm.enemies.sort_custom(func(a: CombatUnit, b: CombatUnit) -> bool:
		return a.slot_index < b.slot_index
	)

	if spawned > 0 or not to_remove.is_empty():
		if spawned > 0:
			bm.log_message("👑👾 [АНОМАЛИЯ ПОЖИРАТЕЛЯ]: %s призывает вокруг себя %d элитных «%s»! При их гибели босс получит чистый урон (70%% их Макс. ХП)!" % [
				boss.display_name, spawned, CorruptedLightDevourer.DISPLAY_NAME
			])
		bm.enemies_reshuffled.emit()
		bm.action_order_changed.emit()
	return spawned

static func on_anomaly_summon_died(dead_enemy: CombatUnit, attacker: CombatUnit, bm: BattleManager) -> void:
	if dead_enemy == null or bm == null:
		return
	if not bool(dead_enemy.get_meta("anomaly_beel_summon", false)):
		return
	if bool(dead_enemy.get_meta("anomaly_beel_death_processed", false)):
		return
	dead_enemy.set_meta("anomaly_beel_death_processed", true)

	var boss: CombatUnit = null
	for e in bm.enemies:
		if e is CombatUnit and e.is_alive() and e.id == ID and e.has_meta("anomaly_simulation_target"):
			boss = e
			break
	if boss == null:
		return

	var true_dmg: float = dead_enemy.stats.max_hp * 0.70
	bm.log_message("💥👑 Гибель «%s» наносит %s %d чистого урона (70%% Макс. ХП)!" % [
		dead_enemy.display_name, boss.display_name, int(true_dmg)
	])
	bm.deal_damage(boss, true_dmg, attacker, -1, false, "True Damage")
	bm.unit_updated.emit(boss)

# --- ФАЗА 3 ---
static func _execute_phase_3(enemy: CombatUnit, allies: Array, bm: BattleManager) -> void:
	var turn_p3: int = int(enemy.get_meta("turn_p3_count", 0)) + 1
	enemy.set_meta("turn_p3_count", turn_p3)
	match turn_p3 % 5:
		1:
			_drain_satiety_for_action(enemy, bm)
			if bm.phase != BattleManager.Phase.RUNNING:
				return
			_skill_p3_curse_e(enemy, allies, bm)
		2:
			_drain_satiety_for_action(enemy, bm)
			if bm.phase != BattleManager.Phase.RUNNING:
				return
			_skill_p3_blast(enemy, allies, bm)
		3:
			_drain_satiety_for_action(enemy, bm)
			if bm.phase != BattleManager.Phase.RUNNING:
				return
			_skill_madness_sacrifice(enemy, allies, bm)
		4:
			_drain_satiety_for_action(enemy, bm)
			if bm.phase != BattleManager.Phase.RUNNING:
				return
			_skill_p3_aoe(enemy, allies, bm)
		0:
			# Ультимейт сам понижает Насыщение на 28% (вместо стандартных 15%)
			_skill_p3_ultimate(enemy, allies, bm)

# =============================================================================
# СПОСОБНОСТИ ФАЗЫ 1
# =============================================================================

static func _skill_p1_single(enemy: CombatUnit, allies: Array, bm: BattleManager) -> void:
	var target := pick_target(allies)
	if target == null:
		return
	bm.log_message("🌑 %s наносит «Укус Тьмы» по %s!" % [enemy.display_name, target.display_name])
	var res: Dictionary = bm.calc_dmg(enemy, target, 1.35, 0.0, false, _get_eclipse_atk_bonus(enemy))
	bm.deal_damage(target, float(res.get("damage", 0.0)), enemy, enemy.element, bool(res.get("crit", false)))

static func _skill_p1_aoe(enemy: CombatUnit, _allies: Array, bm: BattleManager) -> void:
	bm.log_message("🌑🌊 %s обрушивает «Волну Затмения» на всех союзников!" % enemy.display_name)
	var bonus := _get_eclipse_atk_bonus(enemy)
	for a in bm.get_all_allies_and_memosprites(true):
		if a != null and a.is_alive():
			var res: Dictionary = bm.calc_dmg(enemy, a, 0.95, 0.0, false, bonus)
			bm.deal_damage(a, float(res.get("damage", 0.0)), enemy, enemy.element, bool(res.get("crit", false)))

## Особая атака 1 (Фаза 1) [Отскок]: 8 снарядов огромного урона.
## В первую очередь летят в Духов Памяти; Духам Памяти наносят на 50% меньше урона.
static func _skill_p1_bounce_barrage(enemy: CombatUnit, _allies: Array, bm: BattleManager) -> void:
	enemy.set_meta("beel_vfx_event", "bounce")
	bm.log_message("🌑☄️ [ОСОБАЯ АТАКА — ОТСКОК] %s выпускает 8 снарядов «Ливня Пожирателя»! Снаряды в первую очередь бьют по Духам Памяти (-50%% урона по ним)!" % enemy.display_name)
	var bonus := _get_eclipse_atk_bonus(enemy)
	for _i in range(8):
		var living_all: Array[CombatUnit] = bm.get_all_allies_and_memosprites(true)
		if living_all.is_empty():
			break
		var sprites: Array[CombatUnit] = []
		for u in living_all:
			if u is Memosprite and u.is_alive():
				sprites.append(u)
		var target: CombatUnit = null
		if not sprites.is_empty():
			target = sprites[randi() % sprites.size()]
		else:
			target = living_all[randi() % living_all.size()]
		if target == null or not target.is_alive():
			continue
		var mult: float = 0.78
		if target is Memosprite:
			mult *= 0.50
		var res: Dictionary = bm.calc_dmg(enemy, target, mult, 0.0, false, bonus)
		bm.deal_damage(target, float(res.get("damage", 0.0)), enemy, enemy.element, bool(res.get("crit", false)))

## Особая атака 2 (Фаза 1) / Особая атака 1 (Фаза 2) [Взрывная атака + Голодание]
## Соседи получают на 50% меньше урона. 90% базовый шанс наложить «Голодание» на 1 ход.
## Духи Памяти игнорируют «Голодание» и не могут его получить.
static func _skill_starvation_blast(enemy: CombatUnit, allies: Array, bm: BattleManager) -> void:
	var target := pick_target(allies)
	if target == null:
		return
	enemy.set_meta("beel_vfx_event", "starvation")
	var bonus := _get_eclipse_atk_bonus(enemy)
	bm.log_message("🩸🌑 [ВЗРЫВНАЯ АТАКА] %s обрушивает «Голодную Мглу» на %s и соседей!" % [enemy.display_name, target.display_name])
	var hit_list: Array[CombatUnit] = []

	var res_main: Dictionary = bm.calc_dmg(enemy, target, 1.30, 0.0, false, bonus)
	bm.deal_damage(target, float(res_main.get("damage", 0.0)), enemy, enemy.element, bool(res_main.get("crit", false)))
	hit_list.append(target)

	for adj in bm.get_adjacent_allies(target):
		if adj != null and adj.is_alive():
			var res_adj: Dictionary = bm.calc_dmg(enemy, adj, 0.65, 0.0, false, bonus)
			bm.deal_damage(adj, float(res_adj.get("damage", 0.0)), enemy, enemy.element, bool(res_adj.get("crit", false)))
			hit_list.append(adj)

	for u in hit_list:
		if u == null or not u.is_alive():
			continue
		if u is Memosprite or bool(u.get_meta("is_memosprite", false)):
			bm.log_message("  🕊 %s (Дух Памяти) игнорирует статус «Голодание»!" % u.display_name)
			continue
		var ehr: float = enemy.stats.effect_hit_rate
		var eres: float = u.stats.effect_res
		var final_chance: float = clampf(0.90 * (1.0 + ehr) * (1.0 - eres), 0.05, 1.0)
		if randf() < final_chance:
			u.set_meta("beel_starvation_turns", 1)
			bm.log_message("  🩸 %s поражён статусом «Голодание» (1 ход): в свой ход атакует союзника базовой атакой (-70%% урона)!" % u.display_name)
			bm.unit_updated.emit(u)
		else:
			bm.log_message("  🛡 %s сопротивляется «Голоданию»!" % u.display_name)

# =============================================================================
# СПОСОБНОСТИ ФАЗЫ 2
# =============================================================================

static func _skill_p2_aoe(enemy: CombatUnit, _allies: Array, bm: BattleManager) -> void:
	bm.log_message("🌑🌊 %s применяет «Поглощение Горизонта» по всему отряду!" % enemy.display_name)
	var bonus := _get_eclipse_atk_bonus(enemy)
	for a in bm.get_all_allies_and_memosprites(true):
		if a != null and a.is_alive():
			var res: Dictionary = bm.calc_dmg(enemy, a, 1.10, 0.0, false, bonus)
			bm.deal_damage(a, float(res.get("damage", 0.0)), enemy, enemy.element, bool(res.get("crit", false)))

static func _skill_p2_blast(enemy: CombatUnit, allies: Array, bm: BattleManager) -> void:
	var target := pick_target(allies)
	if target == null:
		return
	var bonus := _get_eclipse_atk_bonus(enemy)
	bm.log_message("🌑💥 %s вонзает «Клык Бездны» в %s и двух соседей!" % [enemy.display_name, target.display_name])
	var res_main: Dictionary = bm.calc_dmg(enemy, target, 1.55, 0.0, false, bonus)
	bm.deal_damage(target, float(res_main.get("damage", 0.0)), enemy, enemy.element, bool(res_main.get("crit", false)))
	for adj in bm.get_adjacent_allies(target):
		if adj != null and adj.is_alive():
			var res_adj: Dictionary = bm.calc_dmg(enemy, adj, 0.75, 0.0, false, bonus)
			bm.deal_damage(adj, float(res_adj.get("damage", 0.0)), enemy, enemy.element, bool(res_adj.get("crit", false)))

## Особая атака 2 (Фаза 2 и 3): Жертвоприношение — игрок выбирает союзника (или Духа Памяти),
## который получает 666 666 огненного урона и мгновенно погибает.
static func _skill_madness_sacrifice(enemy: CombatUnit, _allies: Array, bm: BattleManager) -> void:
	var candidates: Array[CombatUnit] = bm.get_all_allies_and_memosprites(true)
	if candidates.is_empty():
		return
	enemy.set_meta("beel_vfx_event", "sacrifice")
	bm.log_message("👁🔥 [БЕЗУМИЕ ПОЖИРАТЕЛЯ] %s сводит отряд с ума! Выберите союзника (или Духа Памяти), который будет принесён в жертву (666 666 огненного урона)!" % enemy.display_name)
	bm.request_beelzebub_sacrifice(enemy, candidates)

static func execute_sacrifice_kill(boss: CombatUnit, victim: CombatUnit, bm: BattleManager) -> void:
	if victim == null or not victim.is_alive() or bm == null:
		return
	# Снимаем щит, чтобы жертвоприношение на 666 666 огненного урона всегда было фатальным
	victim.set_meta("shield_value", 0.0)
	victim.set_meta("shield_turns", 0)
	var is_sprite: bool = (victim is Memosprite) or bool(victim.get_meta("is_memosprite", false))
	if is_sprite:
		bm.log_message("🔥🕊 В жертву принесён Дух Памяти %s! Получено 666 666 огненного урона — его можно призвать вновь!" % victim.display_name)
	else:
		bm.log_message("🔥💀 В жертву принесён %s! Получено 666 666 огненного урона!" % victim.display_name)
	bm.deal_damage(victim, SACRIFICE_FIRE_DAMAGE, boss, CombatConstants.Element.FIRE, false, "beel_sacrifice")
	if victim.is_alive():
		victim.stats.hp = 0.0
		bm.unit_updated.emit(victim)
	bm.unit_updated.emit(boss)

# =============================================================================
# СПОСОБНОСТИ ФАЗЫ 3
# =============================================================================

static func _skill_p3_aoe(enemy: CombatUnit, _allies: Array, bm: BattleManager) -> void:
	bm.log_message("🌑🔥 %s выпускает «Мрак Пожирателя» по всему отряду!" % enemy.display_name)
	var bonus := _get_eclipse_atk_bonus(enemy)
	for a in bm.get_all_allies_and_memosprites(true):
		if a != null and a.is_alive():
			var res: Dictionary = bm.calc_dmg(enemy, a, 1.20, 0.0, false, bonus)
			bm.deal_damage(a, float(res.get("damage", 0.0)), enemy, enemy.element, bool(res.get("crit", false)))

static func _skill_p3_blast(enemy: CombatUnit, allies: Array, bm: BattleManager) -> void:
	var target := pick_target(allies)
	if target == null:
		return
	var bonus := _get_eclipse_atk_bonus(enemy)
	bm.log_message("🌑⚡ %s применяет «Рассечение Света» по %s и соседям!" % [enemy.display_name, target.display_name])
	var res_main: Dictionary = bm.calc_dmg(enemy, target, 1.60, 0.0, false, bonus)
	bm.deal_damage(target, float(res_main.get("damage", 0.0)), enemy, enemy.element, bool(res_main.get("crit", false)))
	for adj in bm.get_adjacent_allies(target):
		if adj != null and adj.is_alive():
			var res_adj: Dictionary = bm.calc_dmg(enemy, adj, 0.80, 0.0, false, bonus)
			bm.deal_damage(adj, float(res_adj.get("damage", 0.0)), enemy, enemy.element, bool(res_adj.get("crit", false)))

## Особая атака 1 (Фаза 3): Накладывает НЕСНИМАЕМОЕ ослабление «Проклятие ненасытности» на 1 ход.
## Если союзник с этим ослаблением применяет Навык E, Вельзевул контратакует всех союзников!
static func _skill_p3_curse_e(enemy: CombatUnit, _allies: Array, bm: BattleManager) -> void:
	enemy.set_meta("beel_vfx_event", "curse")
	bm.log_message("🟣👁 [ПРОКЛЯТИЕ] %s накладывает НЕСНИМАЕМОЕ «Проклятие ненасытности» на отряд (1 ход)! Использование Навыка E вызовет сокрушительную контратаку по всей команде!" % enemy.display_name)
	for a in bm.allies:
		if a != null and a.is_alive() and not (a is Memosprite):
			a.set_meta("beel_curse_e_turns", 1)
			a.set_meta("beel_curse_e_unremovable", true)
			bm.unit_updated.emit(a)

static func trigger_curse_e_counter(boss: CombatUnit, offender: CombatUnit, bm: BattleManager) -> void:
	if boss == null or not boss.is_alive() or offender == null or bm == null:
		return
	add_eclipse_stack(boss, 1, bm)
	boss.set_meta("beel_vfx_event", "curse_counter")
	bm.log_message("🟣💥 [КАРА ЧРЕВОУГОДИЯ] %s использовал(а) Навык E под «Проклятием ненасытности»! %s обрушивает возмездие на весь отряд!" % [
		offender.display_name, boss.display_name
	])
	var bonus := _get_eclipse_atk_bonus(boss)
	for a in bm.get_all_allies_and_memosprites(true):
		if a != null and a.is_alive():
			var res: Dictionary = bm.calc_dmg(boss, a, 1.35, 0.0, false, bonus)
			bm.deal_damage(a, float(res.get("damage", 0.0)), boss, boss.element, bool(res.get("crit", false)))

## Ультимейт (Фаза 3): «Пир Затмения»
## Колоссальный AoE урон, ДЕЛЯЩИЙСЯ между всеми живыми союзниками и Духами Памяти.
## Понижает Насыщение на 28%. Следующее действие Вельзевул откладывается на 30%.
static func _skill_p3_ultimate(enemy: CombatUnit, _allies: Array, bm: BattleManager) -> void:
	enemy.set_meta("beel_vfx_event", "ultimate")
	var targets: Array[CombatUnit] = bm.get_all_allies_and_memosprites(true)
	if targets.is_empty():
		return
	var divisor: float = float(maxi(1, targets.size()))
	# Общий пул колоссального урона = 840% СА, делится поровну на всех живых (при 4 героях 210% каждому, при 7 с духами — 120%!)
	var per_target_mult: float = 8.40 / divisor
	var bonus := _get_eclipse_atk_bonus(enemy)
	bm.log_message("👑🔥 [СВЕРХСПОСОБНОСТЬ — ПИР ЗАТМЕНИЯ] %s сходит с ума! Колоссальный урон делится между %d союзниками и Духами Памяти (по %.0f%% СА каждому), Насыщение -28%%, действие босса отложено на 30%%!" % [
		enemy.display_name, targets.size(), per_target_mult * 100.0
	])
	for a in targets:
		if a != null and a.is_alive():
			var res: Dictionary = bm.calc_dmg(enemy, a, per_target_mult, 0.0, false, bonus)
			bm.deal_damage(a, float(res.get("damage", 0.0)), enemy, enemy.element, bool(res.get("crit", false)))

	_drain_satiety_for_action(enemy, bm, SATIETY_DRAIN_ULT)
	if bm.phase != BattleManager.Phase.RUNNING:
		return

	# Откладываем следующее действие Вельзевул на 30% (помечаем флагом, чтобы применить после reset_action_value в _end_turn)
	enemy.set_meta("beel_post_turn_delay_pct", 30.0)
	bm.unit_updated.emit(enemy)
