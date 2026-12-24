class_name PureFictionManager
extends RefCounted

## Менеджер игрового режима «Чистый вымысел» (Pure Fiction).
## Отвечает за проверку разблокировки (30 уровень), конфигурацию этажей,
## волны противников, правила «Нелепости» (Боевой дух) и усиления «Какофонии».

const UNLOCK_LEVEL: int = 30
const MAX_SCORE_PER_HALF: int = 40000
const TARGET_SCORE_PER_HALF: int = 30000
const MAX_TOTAL_SCORE: int = 80000
const TARGET_TOTAL_SCORE: int = 60000

const MAX_GRIT: int = 100
const GRIT_PER_HIT_SKILL: int = 5
const SURGE_DURATION_AV: float = 100.0 # Длительность всплеска боевого духа в индексах действия (AV)
const SURGE_DURATION_ACTIONS: int = 5 # Для обратной совместимости

# Резервы противников для непрерывного респавна на волнах
const WAVE1_RESERVE_COUNT: int = 15 # 5 на поле + 15 в резерве = 20 врагов
const WAVE2_RESERVE_COUNT: int = 15 # 1 элита + 4 миньона на поле + 15 в резерве = 20 врагов
const WAVE3_RESERVE_COUNT: int = 25 # 1 босс + 4 миньона на поле + 25 в резерве = 30 врагов

# Распределение очков за уничтожение врагов
const SCORE_WAVE1_KILL: int = 500 # 20 врагов * 500 = 10 000
const SCORE_WAVE2_MINION_KILL: int = 400 # 19 миньонов * 400 = 7 600
const SCORE_WAVE2_ELITE_KILL: int = 2400 # 7 600 + 2 400 = 10 000
const SCORE_WAVE3_MINION_KILL: int = 400 # До 10 000 очков за миньонов волны 3
const SCORE_WAVE3_BOSS_MAX: int = 10000 # До 10 000 очков за снижение ХП босса волны 3

const FLOORS: Dictionary = {
	1: {
		"id": 1,
		"title": "Словесные сплетения • Часть I",
		"level": 55,
		"cycles": 5,
		"waves": 3,
		"teams": 2,
	},
	2: {
		"id": 2,
		"title": "Словесные сплетения • Часть II",
		"level": 65,
		"cycles": 5,
		"waves": 3,
		"teams": 2,
	},
	3: {
		"id": 3,
		"title": "Словесные сплетения • Часть III",
		"level": 75,
		"cycles": 4,
		"waves": 3,
		"teams": 2,
	},
	4: {
		"id": 4,
		"title": "Словесные сплетения • Часть IV",
		"level": 85,
		"cycles": 4,
		"waves": 3,
		"teams": 2,
	},
}

const CACOPHONY_BUFFS: Dictionary = {
	"exposition": {
		"id": "exposition",
		"name": "Экспозиция",
		"icon": "🩸",
		"description": "Позволяет периодическому урону игнорировать 20% любых сопротивлений цели во время Всплеска боевого духа. Когда противник получает DoT-повреждение, наносимый всеми союзниками периодический урон повышается на 1%. Бонус складывается до 99 раз и длится до окончания Всплеска боевого духа."
	},
	"potential": {
		"id": "potential",
		"name": "Потенциал",
		"icon": "⚡",
		"description": "Переход в состояние Всплеск боевого духа активирует сверхспособность персонажа на 1-м месте в отряде (восстанавливает 100% энергии) и повышает наносимый его сверхспособностью урон на 50% до окончания Всплеска боевого духа."
	},
	"empathy": {
		"id": "empathy",
		"name": "Эмпатия",
		"icon": "🛡",
		"description": "В состоянии Всплеск боевого духа урон, получаемый союзником, распределяется поровну между всеми союзниками. При этом максимальное ХП всех союзников увеличивается на 30% до окончания Всплеска боевого духа."
	}
}

static func is_unlocked() -> bool:
	return TeamConfig.current_level_progress >= UNLOCK_LEVEL

static func get_cycles_limit(floor_num: int) -> int:
	if floor_num in [1, 2]:
		return 5
	return 4

static func calculate_stars(total_score: int) -> int:
	if total_score >= TARGET_TOTAL_SCORE:
		return 3
	elif total_score >= 50000:
		return 2
	elif total_score >= 40000:
		return 1
	return 0

static func get_fixed_damage_amount(floor_num: int, is_surge: bool) -> float:
	var base := 12000.0 + (floor_num - 1) * 3500.0
	return base * (1.5 if is_surge else 1.0)

# Создание противников для волны Чистого вымысла (всегда по 5 противников на поле)
static func get_wave_enemies(floor_num: int, wave_num: int, half_num: int) -> Array[CombatUnit]:
	var result: Array[CombatUnit] = []
	var hp_mult := 1.0 + (floor_num - 1) * 0.35
	var atk_mult := 1.0 + (floor_num - 1) * 0.25

	match wave_num:
		1:
			# Волна 1: 5 рядовых противников
			for i in 5:
				var sol: CombatUnit = null
				if half_num == 1:
					if i % 2 == 0:
						sol = VoidSoldier.create_unit()
						_apply_stats(sol, 18000.0 * hp_mult, 650.0 * atk_mult, 300.0, 95.0, 40.0, i)
					else:
						sol = AntimatterSlave.create_unit(i)
						_apply_stats(sol, 20000.0 * hp_mult, 700.0 * atk_mult, 320.0, 98.0, 45.0, i)
				else:
					if i % 2 == 0:
						sol = OrthoMutant.create_unit()
						_apply_stats(sol, 19000.0 * hp_mult, 680.0 * atk_mult, 310.0, 96.0, 40.0, i)
					else:
						sol = Infected.create_unit()
						_apply_stats(sol, 17000.0 * hp_mult, 720.0 * atk_mult, 290.0, 100.0, 40.0, i)
				sol.set_meta("is_pure_fiction_minion", true)
				result.append(sol)
		2:
			# Волна 2: 1 элитный противник по центру (слот 2) + 4 миньона
			for i in 5:
				var unit: CombatUnit = null
				if i == 2:
					# Элитный противник в центре
					if half_num == 1:
						unit = VoidElite.create_unit()
						_apply_stats(unit, 85000.0 * hp_mult, 1300.0 * atk_mult, 550.0, 102.0, 150.0, i)
					else:
						unit = CitadelCleaner.create_unit(i)
						_apply_stats(unit, 78000.0 * hp_mult, 1250.0 * atk_mult, 520.0, 105.0, 140.0, i)
					unit.set_meta("is_pure_fiction_elite", true)
				else:
					if half_num == 1:
						unit = Insurgent.create_unit(i)
						_apply_stats(unit, 22000.0 * hp_mult, 750.0 * atk_mult, 340.0, 98.0, 50.0, i)
					else:
						unit = VoidArmored.create_unit()
						_apply_stats(unit, 25000.0 * hp_mult, 720.0 * atk_mult, 380.0, 94.0, 60.0, i)
					unit.set_meta("is_pure_fiction_minion", true)
				result.append(unit)
		3:
			# Волна 3: Главный Босс по центру (слот 2) с колоссальным ХП + 4 миньона
			for i in 5:
				var unit: CombatUnit = null
				if i == 2:
					# Босс волны 3
					if half_num == 1:
						if floor_num <= 2:
							unit = ServerVirus.create_unit()
							_apply_stats(unit, 220000.0 * hp_mult, 1800.0 * atk_mult, 700.0, 106.0, 240.0, i)
						else:
							unit = MaskedSilhouette.create_unit()
							_apply_stats(unit, 340000.0 * hp_mult, 2100.0 * atk_mult, 850.0, 110.0, 320.0, i)
					else:
						if floor_num <= 2:
							unit = OrtofetaminHorror.create_unit()
							_apply_stats(unit, 210000.0 * hp_mult, 1750.0 * atk_mult, 680.0, 104.0, 230.0, i)
						else:
							unit = KyleRebelLeader.create_unit(i)
							_apply_stats(unit, 380000.0 * hp_mult, 2200.0 * atk_mult, 900.0, 108.0, 340.0, i)
					unit.set_meta("is_pure_fiction_boss", true)
					unit.set_meta("single_phase", true)
					unit.set_meta("cannot_be_executed", true)
				else:
					# Миньоны волны 3
					if half_num == 1:
						unit = VoidSoldier.create_unit()
						_apply_stats(unit, 24000.0 * hp_mult, 750.0 * atk_mult, 320.0, 98.0, 45.0, i)
					else:
						unit = AntimatterSlave.create_unit(i)
						_apply_stats(unit, 26000.0 * hp_mult, 780.0 * atk_mult, 340.0, 98.0, 50.0, i)
					unit.set_meta("is_pure_fiction_minion", true)
				result.append(unit)

	return result

# Создание нового респавнящегося миньона для любой волны Чистого вымысла
static func create_wave_respawn_minion(floor_num: int, wave_num: int, half_num: int, slot: int) -> CombatUnit:
	var hp_mult := 1.0 + (floor_num - 1) * 0.35
	var atk_mult := 1.0 + (floor_num - 1) * 0.25
	var unit: CombatUnit = null

	match wave_num:
		1:
			if half_num == 1:
				if slot % 2 == 0:
					unit = VoidSoldier.create_unit()
					_apply_stats(unit, 18000.0 * hp_mult, 650.0 * atk_mult, 300.0, 95.0, 40.0, slot)
				else:
					unit = AntimatterSlave.create_unit(slot)
					_apply_stats(unit, 20000.0 * hp_mult, 700.0 * atk_mult, 320.0, 98.0, 45.0, slot)
			else:
				if slot % 2 == 0:
					unit = OrthoMutant.create_unit()
					_apply_stats(unit, 19000.0 * hp_mult, 680.0 * atk_mult, 310.0, 96.0, 40.0, slot)
				else:
					unit = Infected.create_unit()
					_apply_stats(unit, 17000.0 * hp_mult, 720.0 * atk_mult, 290.0, 100.0, 40.0, slot)
		2:
			if half_num == 1:
				unit = Insurgent.create_unit(slot)
				_apply_stats(unit, 22000.0 * hp_mult, 750.0 * atk_mult, 340.0, 98.0, 50.0, slot)
			else:
				unit = VoidArmored.create_unit()
				_apply_stats(unit, 25000.0 * hp_mult, 720.0 * atk_mult, 380.0, 94.0, 60.0, slot)
		_:
			if half_num == 1:
				unit = VoidSoldier.create_unit()
				_apply_stats(unit, 24000.0 * hp_mult, 750.0 * atk_mult, 320.0, 98.0, 45.0, slot)
			else:
				unit = AntimatterSlave.create_unit(slot)
				_apply_stats(unit, 26000.0 * hp_mult, 780.0 * atk_mult, 340.0, 98.0, 50.0, slot)

	unit.set_meta("is_pure_fiction_minion", true)
	return unit

# Для обратной совместимости
static func create_wave3_respawn_minion(floor_num: int, half_num: int, slot: int) -> CombatUnit:
	return create_wave_respawn_minion(floor_num, 3, half_num, slot)

static func _apply_stats(unit: CombatUnit, hp: float, atk: float, def_val: float, spd_val: float, toughness_val: float, slot: int) -> void:
	unit.slot_index = slot
	unit.stats.max_hp = hp
	unit.stats.hp = hp
	unit.stats.atk = atk
	unit.stats.def = def_val
	unit.stats.spd = spd_val
	unit.toughness = toughness_val
	unit.max_toughness = toughness_val

	unit.set_meta("base_hp_original", hp)
	unit.set_meta("base_atk_original", atk)
	unit.set_meta("base_def_original", def_val)
	unit.set_meta("base_spd_original", spd_val)
	unit.recalculate_action_value()

static func is_season_active() -> bool:
	return true

static func get_season_time_remaining_str() -> String:
	return "28 дн. 18 ч."

static func has_attack_technique(char_id: String) -> bool:
	return MemoryHallManager.has_attack_technique(char_id) or char_id in [
		"sanguinia", "velzebul", "marina_sky_guardian", "isaac", "milena", "marina"
	]

static func get_floor_intel(floor_num: int) -> Dictionary:
	var info := {
		"floor": floor_num,
		"title": FLOORS.get(floor_num, {}).get("title", "Чистый вымысел"),
		"cycles_limit": get_cycles_limit(floor_num),
		"is_two_teams": true,
		"halves": [],
		"half1_waves": [],
		"half2_waves": []
	}

	var hp_mult := 1.0 + (floor_num - 1) * 0.35
	var minion_hp := int(35000 * hp_mult)
	var elite_hp := int(120000 * hp_mult)
	var boss_hp := int(380000 * hp_mult)

	var h1_w1_enemies := [
		{"name": "Фантом Пустоты (5 на поле + 15 в резерве)", "hp": minion_hp, "element": CombatConstants.Element.QUANTUM, "weaknesses": [CombatConstants.Element.QUANTUM, CombatConstants.Element.ICE, CombatConstants.Element.LIGHTNING], "is_elite": false},
		{"name": "Пехотинец Рассвета", "hp": minion_hp, "element": CombatConstants.Element.PHYSICAL, "weaknesses": [CombatConstants.Element.PHYSICAL, CombatConstants.Element.FIRE, CombatConstants.Element.WIND], "is_elite": false}
	]
	var h1_w2_enemies := [
		{"name": "Элитный Страж Искажения (ЭЛИТА)", "hp": elite_hp, "element": CombatConstants.Element.ICE, "weaknesses": [CombatConstants.Element.ICE, CombatConstants.Element.PHYSICAL, CombatConstants.Element.WIND], "is_elite": true},
		{"name": "Мятежник Бездны (4 на поле + 15 в резерве)", "hp": minion_hp, "element": CombatConstants.Element.QUANTUM, "weaknesses": [CombatConstants.Element.QUANTUM, CombatConstants.Element.ICE, CombatConstants.Element.LIGHTNING], "is_elite": false}
	]
	var h1_w3_enemies := [
		{"name": "Искажённый Хранитель (БОСС)", "hp": boss_hp, "element": CombatConstants.Element.QUANTUM, "weaknesses": [CombatConstants.Element.QUANTUM, CombatConstants.Element.LIGHTNING, CombatConstants.Element.FIRE], "is_elite": true, "note": "Высокое ХП, призыв миньонов из резерва (25 миньонов)"},
		{"name": "Резервные фантомы (4 на поле + 25 в резерве)", "hp": minion_hp, "element": CombatConstants.Element.QUANTUM, "weaknesses": [CombatConstants.Element.QUANTUM, CombatConstants.Element.ICE, CombatConstants.Element.LIGHTNING], "is_elite": false}
	]

	var h2_w1_enemies := [
		{"name": "Орто Мутант (5 на поле + 15 в резерве)", "hp": minion_hp, "element": CombatConstants.Element.FIRE, "weaknesses": [CombatConstants.Element.FIRE, CombatConstants.Element.ICE, CombatConstants.Element.WIND], "is_elite": false},
		{"name": "Заражённый", "hp": minion_hp, "element": CombatConstants.Element.IMAGINARY, "weaknesses": [CombatConstants.Element.IMAGINARY, CombatConstants.Element.QUANTUM, CombatConstants.Element.LIGHTNING], "is_elite": false}
	]
	var h2_w2_enemies := [
		{"name": "Чистильщик Цитадели (ЭЛИТА)", "hp": elite_hp, "element": CombatConstants.Element.FIRE, "weaknesses": [CombatConstants.Element.FIRE, CombatConstants.Element.PHYSICAL, CombatConstants.Element.ICE], "is_elite": true},
		{"name": "Бронированный воин (4 на поле + 15 в резерве)", "hp": minion_hp, "element": CombatConstants.Element.FIRE, "weaknesses": [CombatConstants.Element.FIRE, CombatConstants.Element.ICE, CombatConstants.Element.WIND], "is_elite": false}
	]
	var h2_w3_enemies := [
		{"name": "Судья Забвения (БОСС)", "hp": boss_hp, "element": CombatConstants.Element.IMAGINARY, "weaknesses": [CombatConstants.Element.IMAGINARY, CombatConstants.Element.ICE, CombatConstants.Element.PHYSICAL], "is_elite": true, "note": "Высокое ХП, призыв миньонов из резерва (25 миньонов)"},
		{"name": "Резервные скитальцы (4 на поле + 25 в резерве)", "hp": minion_hp, "element": CombatConstants.Element.FIRE, "weaknesses": [CombatConstants.Element.FIRE, CombatConstants.Element.ICE, CombatConstants.Element.WIND], "is_elite": false}
	]

	info.half1_waves = [
		{"wave": 1, "enemies": h1_w1_enemies},
		{"wave": 2, "enemies": h1_w2_enemies},
		{"wave": 3, "enemies": h1_w3_enemies}
	]
	info.half2_waves = [
		{"wave": 1, "enemies": h2_w1_enemies},
		{"wave": 2, "enemies": h2_w2_enemies},
		{"wave": 3, "enemies": h2_w3_enemies}
	]

	info.halves = [
		{"name": "Половина 1 (Команда 1)", "waves": info.half1_waves},
		{"name": "Половина 2 (Команда 2)", "waves": info.half2_waves}
	]

	return info
