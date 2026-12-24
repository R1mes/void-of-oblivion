class_name StellarAssimilationManager
extends RefCounted

const DailyQuestManager = preload("res://scripts/combat/daily_quest_manager.gd")

## Менеджер режима «Звёздная ассимиляция».
## Обновляется каждый день в 06:00 (GMT+3).
## 5 уровней случайной генерации с фиксированной сложностью.

const VoidSoldier = preload("res://scripts/enemies/void_soldier.gd")
const AntimatterSlave = preload("res://scripts/enemies/antimatter_slave.gd")
const Insurgent = preload("res://scripts/enemies/insurgent.gd")
const PhantomMnemoglyph = preload("res://scripts/enemies/phantom_mnemoglyph.gd")
const EchoDevourer = preload("res://scripts/enemies/echo_devourer.gd")
const CryptKeeperWraith = preload("res://scripts/enemies/crypt_keeper_wraith.gd")
const CitadelCleaner = preload("res://scripts/enemies/citadel_cleaner.gd")
const Infected = preload("res://scripts/enemies/infected.gd")
const VoidArmored = preload("res://scripts/enemies/void_armored.gd")

const VoidElite = preload("res://scripts/enemies/void_elite.gd")
const KyleRebelLeader = preload("res://scripts/enemies/kyle_rebel_leader.gd")
const ChronomasterBoss = preload("res://scripts/enemies/chronomaster_boss.gd")
const OrtofetaminHorror = preload("res://scripts/enemies/ortofetamin_horror.gd")
const MaskedSilhouette = preload("res://scripts/enemies/masked_silhouette.gd")
const VoidPaws = preload("res://scripts/enemies/void_paws.gd")

const VelzebulBoss = preload("res://scripts/enemies/velzebul_boss.gd")
const ShojiVz = preload("res://scripts/enemies/shoji_vz.gd")

const RimesFinalBoss = preload("res://scripts/enemies/rimes_final_boss.gd")
const VoidBoss = preload("res://scripts/enemies/void_boss.gd")

const LEVEL_CONFIGS: Dictionary = {
	1: {
		"title": "Уровень 1: Звёздная пыль",
		"difficulty_label": "Сложность 5–10",
		"desc": "Волна 1: 5 обычных противников | Волна 2: 2 элитных стража",
		"waves_count": 2,
		"regular_hp": 4000.0,
		"regular_atk": 350.0,
		"regular_def": 250.0,
		"regular_toughness": 40.0,
		"elite_hp": 16000.0,
		"elite_atk": 650.0,
		"elite_def": 400.0,
		"elite_toughness": 80.0,
		"boss_hp": 0.0,
		"boss_atk": 0.0,
		"boss_def": 0.0,
		"boss_toughness": 0.0,
		"shine_reward": 1,
		"coins_reward": 100
	},
	2: {
		"title": "Уровень 2: Мерцание туманности",
		"difficulty_label": "Сложность 20–25",
		"desc": "Волна 1: 5 обычных противников | Волна 2: 2 элитных стража",
		"waves_count": 2,
		"regular_hp": 15000.0,
		"regular_atk": 950.0,
		"regular_def": 500.0,
		"regular_toughness": 60.0,
		"elite_hp": 65000.0,
		"elite_atk": 1450.0,
		"elite_def": 700.0,
		"elite_toughness": 120.0,
		"boss_hp": 0.0,
		"boss_atk": 0.0,
		"boss_def": 0.0,
		"boss_toughness": 0.0,
		"shine_reward": 1,
		"coins_reward": 150
	},
	3: {
		"title": "Уровень 3: Пульсар сингулярности",
		"difficulty_label": "Сложность 40–50",
		"desc": "Волна 1: 5 обычных противников | Волна 2: 1 Босс и 2 элитных стража",
		"waves_count": 2,
		"regular_hp": 35000.0,
		"regular_atk": 1500.0,
		"regular_def": 800.0,
		"regular_toughness": 80.0,
		"elite_hp": 110000.0,
		"elite_atk": 1900.0,
		"elite_def": 900.0,
		"elite_toughness": 140.0,
		"boss_hp": 260000.0,
		"boss_atk": 2200.0,
		"boss_def": 1000.0,
		"boss_toughness": 220.0,
		"shine_reward": 1,
		"coins_reward": 200
	},
	4: {
		"title": "Уровень 4: Квазар искажения",
		"difficulty_label": "Сложность 50–55",
		"desc": "Волна 1: 5 обычных противников | Волна 2: 1 Босс и 2 элитных стража",
		"waves_count": 2,
		"regular_hp": 60000.0,
		"regular_atk": 2000.0,
		"regular_def": 950.0,
		"regular_toughness": 90.0,
		"elite_hp": 180000.0,
		"elite_atk": 2400.0,
		"elite_def": 1100.0,
		"elite_toughness": 160.0,
		"boss_hp": 480000.0,
		"boss_atk": 2700.0,
		"boss_def": 1200.0,
		"boss_toughness": 280.0,
		"shine_reward": 1,
		"coins_reward": 250
	},
	5: {
		"title": "Уровень 5: Горизонт событий",
		"difficulty_label": "Сложность 55–60",
		"desc": "Волна 1: 5 обычных | Волна 2: 1 Босс + 2 элиты | Волна 3: Недельный Босс",
		"waves_count": 3,
		"regular_hp": 80000.0,
		"regular_atk": 2200.0,
		"regular_def": 1050.0,
		"regular_toughness": 100.0,
		"elite_hp": 220000.0,
		"elite_atk": 2600.0,
		"elite_def": 1150.0,
		"elite_toughness": 180.0,
		"boss_hp": 550000.0,
		"boss_atk": 2900.0,
		"boss_def": 1250.0,
		"boss_toughness": 300.0,
		"weekly_boss_hp": 600000.0,
		"weekly_boss_atk": 3000.0,
		"weekly_boss_def": 1250.0,
		"weekly_boss_toughness": 360.0,
		"shine_reward": 2,
		"coins_reward": 400
	}
}

static func _get_regular_enemy_callables() -> Array[Callable]:
	return [
		Callable(VoidSoldier, "create_unit"),
		Callable(AntimatterSlave, "create_unit"),
		Callable(Insurgent, "create_unit"),
		Callable(PhantomMnemoglyph, "create_unit"),
		Callable(EchoDevourer, "create_unit"),
		Callable(CryptKeeperWraith, "create_unit"),
		Callable(CitadelCleaner, "create_unit"),
		Callable(Infected, "create_unit"),
		Callable(VoidArmored, "create_unit")
	]

static func _get_elite_enemy_callables() -> Array[Callable]:
	return [
		Callable(VoidElite, "create_unit"),
		Callable(KyleRebelLeader, "create_unit"),
		Callable(ChronomasterBoss, "create_unit"),
		Callable(OrtofetaminHorror, "create_unit"),
		Callable(MaskedSilhouette, "create_unit"),
		Callable(VoidPaws, "create_unit")
	]

static func _get_boss_callables() -> Array[Callable]:
	return [
		Callable(VelzebulBoss, "create_unit"),
		Callable(ShojiVz, "create_unit"),
		Callable(ChronomasterBoss, "create_unit")
	]

static func _get_weekly_boss_callables() -> Array[Callable]:
	return [
		Callable(RimesFinalBoss, "create_unit"),
		Callable(VoidBoss, "create_unit")
	]

static func _pseudo_rand(seed_val: int) -> int:
	return abs(seed_val * 1103515245 + 12345)

static func get_wave_enemies(level: int, wave: int) -> Array[CombatUnit]:
	var day_idx := DailyQuestManager.get_current_day_index()
	var cfg: Dictionary = LEVEL_CONFIGS.get(level, LEVEL_CONFIGS[1])
	var result: Array[CombatUnit] = []
	
	var seed_val: int = _pseudo_rand(day_idx * 1000 + level * 50 + wave)
	
	var regular_pool := _get_regular_enemy_callables()
	var elite_pool := _get_elite_enemy_callables()
	var boss_pool := _get_boss_callables()
	var weekly_boss_pool := _get_weekly_boss_callables()
	
	if wave == 1:
		# Волна 1: 5 обычных противников
		for i in 5:
			seed_val = _pseudo_rand(seed_val + i)
			var c_idx := seed_val % regular_pool.size()
			var fn: Callable = regular_pool[c_idx]
			var enemy: CombatUnit = fn.call()
			_apply_stats(enemy, float(cfg["regular_hp"]), float(cfg["regular_atk"]), float(cfg["regular_def"]), float(cfg["regular_toughness"]))
			enemy.slot_index = i
			result.append(enemy)
			
	elif wave == 2:
		if level <= 2:
			# Уровни 1-2, волна 2: 2 элитных противника
			for i in 2:
				seed_val = _pseudo_rand(seed_val + i * 7)
				var e_idx := seed_val % elite_pool.size()
				var fn: Callable = elite_pool[e_idx]
				var elite: CombatUnit = fn.call()
				_apply_stats(elite, float(cfg["elite_hp"]), float(cfg["elite_atk"]), float(cfg["elite_def"]), float(cfg["elite_toughness"]))
				elite.slot_index = i + 1
				result.append(elite)
		else:
			# Уровни 3-5, волна 2: 1 босс и 2 элитных
			seed_val = _pseudo_rand(seed_val + 11)
			var b_idx := seed_val % boss_pool.size()
			var b_fn: Callable = boss_pool[b_idx]
			var boss: CombatUnit = b_fn.call()
			_apply_stats(boss, float(cfg["boss_hp"]), float(cfg["boss_atk"]), float(cfg["boss_def"]), float(cfg["boss_toughness"]))
			boss.slot_index = 1
			boss.set_meta("phase", 1)
			boss.set_meta("max_phases", 1)
			
			seed_val = _pseudo_rand(seed_val + 23)
			var e1_idx := seed_val % elite_pool.size()
			var e1: CombatUnit = elite_pool[e1_idx].call()
			_apply_stats(e1, float(cfg["elite_hp"]), float(cfg["elite_atk"]), float(cfg["elite_def"]), float(cfg["elite_toughness"]))
			e1.slot_index = 0
			
			seed_val = _pseudo_rand(seed_val + 37)
			var e2_idx := seed_val % elite_pool.size()
			var e2: CombatUnit = elite_pool[e2_idx].call()
			_apply_stats(e2, float(cfg["elite_hp"]), float(cfg["elite_atk"]), float(cfg["elite_def"]), float(cfg["elite_toughness"]))
			e2.slot_index = 2
			
			result.append(e1)
			result.append(boss)
			result.append(e2)
			
	elif wave == 3 and level >= 5:
		# Уровень 5, волна 3: Недельный босс (компактное ХП, 1 фаза)
		seed_val = _pseudo_rand(seed_val + 49)
		var wb_idx := seed_val % weekly_boss_pool.size()
		var wb: CombatUnit = weekly_boss_pool[wb_idx].call()
		_apply_stats(wb, float(cfg["weekly_boss_hp"]), float(cfg["weekly_boss_atk"]), float(cfg["weekly_boss_def"]), float(cfg["weekly_boss_toughness"]))
		wb.slot_index = 1
		wb.set_meta("phase", 1)
		wb.set_meta("max_phases", 1)
		result.append(wb)
		
	return result

static func _apply_stats(unit: CombatUnit, hp_val: float, atk_val: float, def_val: float, t_val: float) -> void:
	if unit == null:
		return
	unit.stats.max_hp = hp_val
	unit.stats.hp = hp_val
	unit.stats.atk = atk_val
	unit.stats.def = def_val
	unit.max_toughness = t_val
	unit.toughness = t_val
	unit.set_meta("base_hp_original", hp_val)
	unit.set_meta("base_atk_original", atk_val)
	unit.set_meta("base_def_original", def_val)

static func ensure_stellar_assimilation_initialized() -> Dictionary:
	var cur_day := DailyQuestManager.get_current_day_index()
	var d: Dictionary = TeamConfig.stellar_assimilation_data
	if d.is_empty() or int(d.get("day_index", -1)) != cur_day or not d.has("completed_levels"):
		d = {
			"day_index": cur_day,
			"completed_levels": []
		}
		TeamConfig.stellar_assimilation_data = d
		TeamConfig.save_game(false)
	return d

static func _has_completed_level(comp: Array, level: int) -> bool:
	for v in comp:
		if int(v) == level:
			return true
	return false

static func is_level_completed_today(level: int) -> bool:
	var d := ensure_stellar_assimilation_initialized()
	var comp: Array = d.get("completed_levels", [])
	return _has_completed_level(comp, level)

static func complete_level_today(level: int) -> Dictionary:
	var d := ensure_stellar_assimilation_initialized()
	var comp: Array = d.get("completed_levels", [])
	var is_first_time := not _has_completed_level(comp, level)
	var cfg: Dictionary = LEVEL_CONFIGS.get(level, LEVEL_CONFIGS[1])
	var s_reward: int = int(cfg.get("shine_reward", 1))
	var c_reward: int = int(cfg.get("coins_reward", 100))
	
	if is_first_time:
		comp.append(level)
		d["completed_levels"] = comp
		TeamConfig.shine += s_reward
		TeamConfig.coins += c_reward
		TeamConfig.save_game()
		
	# Засчитываем в ежедневные задания
	DailyQuestManager.record_progress(DailyQuestManager.TASK_CAMPAIGN_OR_ASSIMILATION, 1)
	
	return {
		"level": level,
		"is_first_time": is_first_time,
		"shine": s_reward,
		"coins": c_reward
	}
