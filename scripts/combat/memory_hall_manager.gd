class_name MemoryHallManager
extends RefCounted

## Менеджер сезонного игрового режима «Зал воспоминаний» (Memory Hall).
## Отвечает за проверку времени сервера, расписание сезона, конфигурацию этажей,
## волны противников, модификаторы особенности и расчет звёзд.

# Окончание Сезона 1: 1 ноября 2026, 00:00 (GMT+3) (Завершён)
const SEASON_1_END_TIMESTAMP: int = 1793480400
# Окончание Сезона 2: 1 января 2027, 00:00 (GMT+3)
# В UTC это: 31 декабря 2026, 21:00:00 = 1798750800
const SEASON_2_END_TIMESTAMP: int = 1798750800
const CURRENT_SEASON: int = 2
const CURRENT_SEASON_END_TIMESTAMP: int = SEASON_2_END_TIMESTAMP
const GMT3_OFFSET_SECONDS: int = 3 * 3600
const UNLOCK_LEVEL: int = 15

static func is_unlocked() -> bool:
	return TeamConfig.is_memory_hall_unlocked()

const FLOORS: Dictionary = {
	1: {
		"id": 1,
		"title": "Бронзовый чертог",
		"level": 42,
		"waves": 1,
		"cycles": 14,
		"teams": 1,
	},
	2: {
		"id": 2,
		"title": "Серебряный чертог",
		"level": 55,
		"waves": 1,
		"cycles": 14,
		"teams": 1,
	},
	3: {
		"id": 3,
		"title": "Золотой чертог",
		"level": 70,
		"waves": 2,
		"cycles": 14,
		"teams": 1,
	},
	4: {
		"id": 4,
		"title": "Платиновый чертог",
		"level": 85,
		"waves": 2,
		"cycles": 28,
		"teams": 2,
	},
}

const ATTACK_TECHNIQUE_HEROES: Array[String] = [
	"pusenkov", "kaori", "shoji", "dasha", "vika", "rimes",
	"musienko", "joan", "joan_spirit", "isaac_admin", "shoji_swan",
	"lenskaya_antimatter", "lenskaya_sky_guardian", "rimes_ascension",
	"kaori_sky_guardian", "pusenkov_sky_guardian", "sicir",
	"matvey_sky_guardian", "satomi", "musienko_light_devourer", "danil_light_devourer"
]

static func has_attack_technique(char_id: String) -> bool:
	return char_id in ATTACK_TECHNIQUE_HEROES

# Текущее время сервера (преобразуется в GMT+3)
static func get_server_time_unix() -> int:
	var offset: int = 0
	if Engine.has_singleton("NetworkManager"):
		var net = Engine.get_singleton("NetworkManager")
		if net != null and net.get("server_time_offset") != null:
			offset = int(net.get("server_time_offset"))
	return int(Time.get_unix_time_from_system()) + offset

static func is_season_active() -> bool:
	return get_server_time_unix() < CURRENT_SEASON_END_TIMESTAMP

static func get_season_end_datetime_gmt3() -> Dictionary:
	var gmt3_time: int = CURRENT_SEASON_END_TIMESTAMP + GMT3_OFFSET_SECONDS
	return Time.get_datetime_dict_from_unix_time(gmt3_time)

static func get_season_end_datetime_gmt3_str() -> String:
	var dt := get_season_end_datetime_gmt3()
	return "%02d.%02d.%d 00:00 (GMT+3)" % [dt.day, dt.month, dt.year]

static func get_current_server_time_gmt3_str() -> String:
	var gmt3_time: int = get_server_time_unix() + GMT3_OFFSET_SECONDS
	var dt: Dictionary = Time.get_datetime_dict_from_unix_time(gmt3_time)
	return "%02d.%02d.%d %02d:%02d:%02d (GMT+3)" % [dt.day, dt.month, dt.year, dt.hour, dt.minute, dt.second]

static func get_season_time_remaining_str() -> String:
	var now: int = get_server_time_unix()
	var diff: int = CURRENT_SEASON_END_TIMESTAMP - now
	if diff <= 0:
		return "Сезон завершён (режим заблокирован)"
	var days: int = diff / 86400
	var hours: int = (diff % 86400) / 3600
	var minutes: int = (diff % 3600) / 60
	if days > 0:
		return "%d дн. %d ч. %d мин." % [days, hours, minutes]
	elif hours > 0:
		return "%d ч. %d мин." % [hours, minutes]
	else:
		return "%d мин." % minutes

# Особенность Сезона 2: «Турбулентность Памяти»
# Пробитие уязвимости даёт 1 заряд, а призыв духа памяти даёт 3 заряда Турбулентности.
# В начале каждого цикла происходит действие "Турбулентность зала",
# и за каждый заряд турбулентности это действие наносит случайному противнику
# урон Отскоком в размере 1% от общего макс. ХП всех противников на поле,
# расходуя по 1 заряду за удар, пока заряды не закончатся.
static func apply_turbulence(bm: BattleManager) -> void:
	if bm == null:
		return
	bm.memory_hall_turbulence_charges = 0
	bm._memory_hall_last_cycle = 0
	bm.log_message("🌀 Особенность Зала воспоминаний (Сезон 2): «Турбулентность Памяти» активирована:")
	bm.log_message("  ↳ Призыв Духа Памяти даёт +3 заряда, пробитие уязвимости даёт +1 заряд Турбулентности.")
	bm.log_message("  ↳ В начале цикла действие «Турбулентность зала» наносит урон Отскоком (1% макс. ХП всех врагов за заряд)!")
	bm.action_order_changed.emit()

# Расчёт звёзд за прохождение этажей
static func calculate_stars(floor_num: int, remaining_cycles: int) -> int:
	if floor_num in [1, 2, 3]:
		# Этажи 1-3: даётся 14 циклов
		if remaining_cycles >= 10:
			return 3
		elif remaining_cycles >= 7:
			return 2
		elif remaining_cycles >= 4:
			return 1
		else:
			return 0 # Меньше 4 циклов: 0 звезд, но этаж засчитан
	elif floor_num == 4:
		# Этаж 4: даётся 28 циклов
		if remaining_cycles >= 20:
			return 3
		elif remaining_cycles >= 16:
			return 2
		elif remaining_cycles >= 12:
			return 1
		else:
			return 0
	return 0

# Создание врагов для заданной волны и этажа (Сезон 2)
static func get_wave_enemies(floor_num: int, wave_num: int, half_num: int = 1) -> Array[CombatUnit]:
	var result: Array[CombatUnit] = []
	match floor_num:
		1:
			# Этаж 1 (Бронза) - Слегка усложнен, новые противники
			var elite: CombatUnit = VoidElite.create_unit()
			_apply_stats(elite, 26000.0, 800.0, 320.0, 96.0, 90.0, 0)
			result.append(elite)

			var phantom: CombatUnit = PhantomMnemoglyph.create_unit(1)
			_apply_stats(phantom, 20000.0, 700.0, 350.0, 95.0, 60.0, 1)
			result.append(phantom)

			for i in 2:
				var slave: CombatUnit = AntimatterSlave.create_unit(2 + i)
				_apply_stats(slave, 12000.0, 550.0, 280.0, 92.0, 40.0, 2 + i)
				result.append(slave)

		2:
			# Этаж 2 (Серебро) - ∆∑‡Í (Echo Devourer) + Бегун-Мутант + Чистильщик + Раб
			var echo: CombatUnit = EchoDevourer.create_unit(0)
			_apply_stats(echo, 80000.0, 1400.0, 550.0, 100.0, 150.0, 0)
			result.append(echo)

			var phantom: CombatUnit = PhantomMnemoglyph.create_unit(1)
			_apply_stats(phantom, 45000.0, 1200.0, 500.0, 102.0, 90.0, 1)
			result.append(phantom)

			var cleaner: CombatUnit = CitadelCleaner.create_unit(2)
			_apply_stats(cleaner, 38000.0, 1100.0, 480.0, 98.0, 80.0, 2)
			result.append(cleaner)

			var slave: CombatUnit = AntimatterSlave.create_unit(3)
			_apply_stats(slave, 30000.0, 1050.0, 450.0, 96.0, 70.0, 3)
			result.append(slave)

		3:
			# Этаж 3 (Золото) - 2 волны: Мнемоглиф Изнанки, ∆∑‡Í, Кайл
			if wave_num == 1:
				var wraith: CombatUnit = CryptKeeperWraith.create_unit(0)
				_apply_stats(wraith, 130000.0, 1950.0, 750.0, 102.0, 180.0, 0)
				result.append(wraith)

				var echo: CombatUnit = EchoDevourer.create_unit(1)
				_apply_stats(echo, 110000.0, 1750.0, 700.0, 102.0, 150.0, 1)
				result.append(echo)

				for i in 2:
					var phantom: CombatUnit = PhantomMnemoglyph.create_unit(2 + i)
					_apply_stats(phantom, 55000.0, 1400.0, 650.0, 104.0, 80.0, 2 + i)
					result.append(phantom)
			else:
				var kyle: CombatUnit = KyleRebelLeader.create_unit(0)
				_apply_stats(kyle, 230000.0, 2300.0, 950.0, 106.0, 270.0, 0)
				result.append(kyle)

				var echo: CombatUnit = EchoDevourer.create_unit(1)
				_apply_stats(echo, 180000.0, 2100.0, 900.0, 105.0, 240.0, 1)
				result.append(echo)

				var wraith: CombatUnit = CryptKeeperWraith.create_unit(2)
				_apply_stats(wraith, 160000.0, 2000.0, 850.0, 104.0, 210.0, 2)
				result.append(wraith)

		4:
			# Этаж 4 (Платина) - 2 отряда, по 2 волны в каждой половине
			if half_num == 1:
				# Половина 1 (Отряд 1)
				if wave_num == 1:
					var wraith: CombatUnit = CryptKeeperWraith.create_unit(0)
					_apply_stats(wraith, 160000.0, 2200.0, 850.0, 104.0, 200.0, 0)
					result.append(wraith)

					var echo: CombatUnit = EchoDevourer.create_unit(1)
					_apply_stats(echo, 140000.0, 2000.0, 800.0, 104.0, 180.0, 1)
					result.append(echo)

					for i in 2:
						var phantom: CombatUnit = PhantomMnemoglyph.create_unit(2 + i)
						_apply_stats(phantom, 75000.0, 1600.0, 700.0, 102.0, 90.0, 2 + i)
						result.append(phantom)
				else:
					# Волна 2: Наама • Воплощение похоти + ∆∑‡Í + Бегун-Мутант
					var naama: CombatUnit = ChronomasterBoss.create_unit(0)
					_apply_stats(naama, 340000.0, 2200.0, 1050.0, 105.0, 360.0, 0)
					naama.set_meta("phase_2_hp", 380000.0)
					naama.set_meta("phase_2_atk", 2400.0)
					result.append(naama)

					var echo: CombatUnit = EchoDevourer.create_unit(1)
					_apply_stats(echo, 200000.0, 2200.0, 950.0, 106.0, 240.0, 1)
					result.append(echo)

					var phantom: CombatUnit = PhantomMnemoglyph.create_unit(2)
					_apply_stats(phantom, 90000.0, 1800.0, 800.0, 105.0, 110.0, 2)
					result.append(phantom)
			else:
				# Половина 2 (Отряд 2)
				if wave_num == 1:
					var virus: CombatUnit = ServerVirus.create_unit()
					_apply_stats(virus, 180000.0, 2100.0, 850.0, 104.0, 210.0, 0)
					result.append(virus)

					var wraith: CombatUnit = CryptKeeperWraith.create_unit(1)
					_apply_stats(wraith, 150000.0, 1900.0, 800.0, 102.0, 180.0, 1)
					result.append(wraith)

					for i in 2:
						var phantom: CombatUnit = PhantomMnemoglyph.create_unit(2 + i)
						_apply_stats(phantom, 75000.0, 1550.0, 700.0, 100.0, 90.0, 2 + i)
						result.append(phantom)
				else:
					# Волна 2: Кайл • Лидер восстания + Твои воспоминания + ∆∑‡Í
					var kyle: CombatUnit = KyleRebelLeader.create_unit(0)
					_apply_stats(kyle, 360000.0, 2500.0, 1100.0, 105.0, 360.0, 0)
					result.append(kyle)

					var mem: CombatUnit = YourMemories.create_unit()
					_apply_stats(mem, 200000.0, 2200.0, 950.0, 105.0, 240.0, 1)
					result.append(mem)

					var echo: CombatUnit = EchoDevourer.create_unit(2)
					_apply_stats(echo, 180000.0, 2100.0, 900.0, 104.0, 220.0, 2)
					result.append(echo)

	return result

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

# Данные разведки для окна просмотра противников в лобби
static func get_floor_intel(floor_num: int) -> Dictionary:
	var info := {
		"floor": floor_num,
		"title": "",
		"cycles_limit": 14,
		"halves": []
	}

	match floor_num:
		1:
			info.title = "Этаж 1: Бронза"
			info.cycles_limit = 14
			info.halves = [
				{
					"name": "Основная битва",
					"waves": [
						{
							"wave": 1,
							"enemies": [
								{"name": "Элитный Страж", "hp": "26 000", "element": CombatConstants.Element.ICE, "weaknesses": [CombatConstants.Element.ICE, CombatConstants.Element.PHYSICAL, CombatConstants.Element.IMAGINARY, CombatConstants.Element.WIND], "is_elite": true},
								{"name": "Бегун-Мутант", "hp": "20 000", "element": CombatConstants.Element.PHYSICAL, "weaknesses": [CombatConstants.Element.WIND, CombatConstants.Element.FIRE, CombatConstants.Element.PHYSICAL], "is_elite": false, "note": "Мнемонический взрыв при пробое"},
								{"name": "Раб Антиматерии (x2)", "hp": "12 000", "element": CombatConstants.Element.QUANTUM, "weaknesses": [CombatConstants.Element.QUANTUM, CombatConstants.Element.ICE, CombatConstants.Element.PHYSICAL], "is_elite": false},
							]
						}
					]
				}
			]
		2:
			info.title = "Этаж 2: Серебро"
			info.cycles_limit = 14
			info.halves = [
				{
					"name": "Основная битва",
					"waves": [
						{
							"wave": 1,
							"enemies": [
								{"name": "∆∑‡Í (Пожиратель Эха)", "hp": "80 000", "element": CombatConstants.Element.QUANTUM, "weaknesses": [CombatConstants.Element.IMAGINARY, CombatConstants.Element.QUANTUM, CombatConstants.Element.WIND], "is_elite": true, "note": "Иссушение лечения и слабость к частым атакам"},
								{"name": "Бегун-Мутант", "hp": "45 000", "element": CombatConstants.Element.PHYSICAL, "weaknesses": [CombatConstants.Element.WIND, CombatConstants.Element.FIRE, CombatConstants.Element.PHYSICAL], "is_elite": false},
								{"name": "Чистильщик Цитадели", "hp": "38 000", "element": CombatConstants.Element.FIRE, "weaknesses": [CombatConstants.Element.WIND, CombatConstants.Element.FIRE], "is_elite": false},
								{"name": "Раб Антиматерии", "hp": "30 000", "element": CombatConstants.Element.QUANTUM, "weaknesses": [CombatConstants.Element.QUANTUM, CombatConstants.Element.ICE, CombatConstants.Element.PHYSICAL], "is_elite": false},
							]
						}
					]
				}
			]
		3:
			info.title = "Этаж 3: Золото"
			info.cycles_limit = 14
			info.halves = [
				{
					"name": "Основная битва",
					"waves": [
						{
							"wave": 1,
							"enemies": [
								{"name": "Мнемоглиф Изнанки", "hp": "130 000", "element": CombatConstants.Element.PHYSICAL, "weaknesses": [CombatConstants.Element.PHYSICAL, CombatConstants.Element.FIRE, CombatConstants.Element.IMAGINARY], "is_elite": true, "note": "Безмолвие E/Q и щит склепа"},
								{"name": "∆∑‡Í (Пожиратель Эха)", "hp": "110 000", "element": CombatConstants.Element.QUANTUM, "weaknesses": [CombatConstants.Element.IMAGINARY, CombatConstants.Element.QUANTUM, CombatConstants.Element.WIND], "is_elite": true},
								{"name": "Бегун-Мутант (x2)", "hp": "55 000", "element": CombatConstants.Element.PHYSICAL, "weaknesses": [CombatConstants.Element.WIND, CombatConstants.Element.FIRE, CombatConstants.Element.PHYSICAL], "is_elite": false},
							]
						},
						{
							"wave": 2,
							"enemies": [
								{"name": "Кайл • Лидер Восстания", "hp": "230 000", "element": CombatConstants.Element.QUANTUM, "weaknesses": [CombatConstants.Element.WIND, CombatConstants.Element.QUANTUM, CombatConstants.Element.PHYSICAL], "is_elite": true, "note": "Вуаль стойкости (-45% урона)"},
								{"name": "∆∑‡Í (Пожиратель Эха)", "hp": "180 000", "element": CombatConstants.Element.QUANTUM, "weaknesses": [CombatConstants.Element.IMAGINARY, CombatConstants.Element.QUANTUM, CombatConstants.Element.WIND], "is_elite": true},
								{"name": "Мнемоглиф Изнанки", "hp": "160 000", "element": CombatConstants.Element.PHYSICAL, "weaknesses": [CombatConstants.Element.PHYSICAL, CombatConstants.Element.FIRE, CombatConstants.Element.IMAGINARY], "is_elite": true},
							]
						}
					]
				}
			]
		4:
			info.title = "Этаж 4: Платина"
			info.cycles_limit = 28
			info.halves = [
				{
					"name": "Половина 1 (Отряд 1)",
					"waves": [
						{
							"wave": 1,
							"enemies": [
								{"name": "Мнемоглиф Изнанки", "hp": "160 000", "element": CombatConstants.Element.PHYSICAL, "weaknesses": [CombatConstants.Element.PHYSICAL, CombatConstants.Element.FIRE, CombatConstants.Element.IMAGINARY], "is_elite": true},
								{"name": "∆∑‡Í (Пожиратель Эха)", "hp": "140 000", "element": CombatConstants.Element.QUANTUM, "weaknesses": [CombatConstants.Element.IMAGINARY, CombatConstants.Element.QUANTUM, CombatConstants.Element.WIND], "is_elite": true},
								{"name": "Бегун-Мутант (x2)", "hp": "75 000", "element": CombatConstants.Element.PHYSICAL, "weaknesses": [CombatConstants.Element.WIND, CombatConstants.Element.FIRE, CombatConstants.Element.PHYSICAL], "is_elite": false},
							]
						},
						{
							"wave": 2,
							"enemies": [
								{"name": "Наама • Воплощение похоти", "hp": "340 000 (Фаза 1+2)", "element": CombatConstants.Element.QUANTUM, "weaknesses": [CombatConstants.Element.QUANTUM, CombatConstants.Element.WIND, CombatConstants.Element.IMAGINARY], "is_elite": true, "note": "Очарование, Леопардовая комната и Экстаз небытия"},
								{"name": "∆∑‡Í (Пожиратель Эха)", "hp": "200 000", "element": CombatConstants.Element.QUANTUM, "weaknesses": [CombatConstants.Element.IMAGINARY, CombatConstants.Element.QUANTUM, CombatConstants.Element.WIND], "is_elite": true},
								{"name": "Бегун-Мутант", "hp": "90 000", "element": CombatConstants.Element.PHYSICAL, "weaknesses": [CombatConstants.Element.WIND, CombatConstants.Element.FIRE, CombatConstants.Element.PHYSICAL], "is_elite": false},
							]
						}
					]
				},
				{
					"name": "Половина 2 (Отряд 2)",
					"waves": [
						{
							"wave": 1,
							"enemies": [
								{"name": "Серверный Вирус", "hp": "180 000", "element": CombatConstants.Element.LIGHTNING, "weaknesses": [CombatConstants.Element.PHYSICAL, CombatConstants.Element.LIGHTNING, CombatConstants.Element.WIND], "is_elite": true},
								{"name": "Мнемоглиф Изнанки", "hp": "150 000", "element": CombatConstants.Element.PHYSICAL, "weaknesses": [CombatConstants.Element.PHYSICAL, CombatConstants.Element.FIRE, CombatConstants.Element.IMAGINARY], "is_elite": true},
								{"name": "Бегун-Мутант (x2)", "hp": "75 000", "element": CombatConstants.Element.PHYSICAL, "weaknesses": [CombatConstants.Element.WIND, CombatConstants.Element.FIRE, CombatConstants.Element.PHYSICAL], "is_elite": false},
							]
						},
						{
							"wave": 2,
							"enemies": [
								{"name": "Кайл • Лидер Восстания", "hp": "360 000 (Фаза 1+2)", "element": CombatConstants.Element.QUANTUM, "weaknesses": [CombatConstants.Element.WIND, CombatConstants.Element.QUANTUM, CombatConstants.Element.PHYSICAL], "is_elite": true, "note": "Вуаль стойкости (-45% урона) и призывы"},
								{"name": "Твои Воспоминания", "hp": "200 000", "element": CombatConstants.Element.IMAGINARY, "weaknesses": [CombatConstants.Element.QUANTUM, CombatConstants.Element.ICE, CombatConstants.Element.LIGHTNING], "is_elite": true},
								{"name": "∆∑‡Í (Пожиратель Эха)", "hp": "180 000", "element": CombatConstants.Element.QUANTUM, "weaknesses": [CombatConstants.Element.IMAGINARY, CombatConstants.Element.QUANTUM, CombatConstants.Element.WIND], "is_elite": true},
							]
						}
					]
				}
			]

	info["is_two_teams"] = (floor_num == 4)
	info["cycles"] = info.cycles_limit
	if floor_num < 4 and not info.halves.is_empty():
		info["waves"] = info.halves[0].get("waves", [])
	elif floor_num == 4 and info.halves.size() >= 2:
		info["half1_waves"] = info.halves[0].get("waves", [])
		info["half2_waves"] = info.halves[1].get("waves", [])

	return info
