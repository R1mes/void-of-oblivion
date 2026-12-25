class_name BannerRotationManager
extends RefCounted

## Менеджер расписания и ротации ивентовых баннеров.
## Каждые 3 часа активны ровно 4 баннера персонажей и их сигнатурные световые конусы.
## Персонажи из текущей ротации не могут появиться в следующей.

const ROTATION_DURATION_SECONDS: int = 3 * 3600 # 10800 секунд = 3 часа
const ROTATION_EPOCH: int = 1793480400 # 1 ноября 2026, 00:00 (GMT+3)

# Точечные замены персонажей в конкретных ротациях: { rot_idx: { old_char_id: new_char_id } }
const ROTATION_CHAR_REPLACEMENTS: Dictionary = {}

# Гарантированные персонажи в конкретной ротации: { rot_idx: ["char_id", ...] }
const ROTATION_GUARANTEED_CHARS: Dictionary = {
	166467: ["dyad"],
	166494: ["matvey_admin", "lenskaya_admin"],
}

# Полный список 17 ивентовых 5★ персонажей
const EVENT_CHARACTERS: Array[Dictionary] = [
	{"id": "shoji", "name": "Сёдзи", "title": "🔥 Сёдзи • Небытие", "cone_id": "perfect_metamorphosis"},
	{"id": "dotseva", "name": "Юлия Доцева", "title": "✨ Юлия Доцева • Эрудиция", "cone_id": "crimson_tears"},
	{"id": "lenskaya", "name": "Ленская", "title": "❄ Ленская • Разрушение", "cone_id": "save_the_world_plan"},
	{"id": "rimes", "name": "Раймс", "title": "🔮 Раймс • Охота", "cone_id": "edge_of_existence"},
	{"id": "musienko", "name": "Мусиенко", "title": "🔥 Мусиенко • Разрушение", "cone_id": "inevitable_fall"},
	{"id": "valramors", "name": "Валраморс", "title": "🔮 Валраморс • Небытие", "cone_id": "feel_my_presence"},
	{"id": "joan_spirit", "name": "Жоан • Форма духа", "title": "✨ Жоан • Форма духа • Эрудиция", "cone_id": "sun_eclipses_moon"},
	{"id": "isaac_admin", "name": "Айзек • Права администратора", "title": "⚔ Айзек • Права администратора • Разрушение", "cone_id": "server_crash_moment"},
	{"id": "sara_admin", "name": "Сара • Права администратора", "title": "⚡ Сара • Права администратора • Гармония", "cone_id": "corrupted_save"},
	{"id": "shoji_swan", "name": "Сёдзи • Лебединое озеро", "title": "🌪 Сёдзи • Лебединое озеро • Небытие", "cone_id": ""}, # Исключение: нет сигнатурного конуса
	{"id": "katarina", "name": "Катарина", "title": "⚔ Катарина • Небытие", "cone_id": "why_did_you_remember_me"},
	{"id": "dotseva_crimson_tears", "name": "Доцева • Багровые слёзы", "title": "🌪 Доцева • Багровые слёзы • Сохранение", "cone_id": "history_soaked_in_blood"},
	{"id": "lenskaya_antimatter", "name": "Ленская • Явление антиматерии", "title": "🔮 Ленская • Явление антиматерии • Разрушение", "cone_id": "behind_the_curtains"},
	{"id": "velzebul", "name": "Вельзевул", "title": "❄ Вельзевул • Гармония", "cone_id": "i_will_become_god"},
	{"id": "rimes_ascension", "name": "Раймс • Восхождение", "title": "🔮 Раймс • Восхождение • Память", "cone_id": "alone_again"},
	{"id": "sanguinia", "name": "Сангиния Ял", "title": "🔥 Сангиния Ял • Гармония", "cone_id": "last_summer"},
	{"id": "sicir", "name": "Сицир", "title": "⚡ Сицир • Небытие", "cone_id": "flow_of_blood"},
	{"id": "kaori_sky_guardian", "name": "Каори • Хранитель небес", "title": "🔥 Каори • Хранитель небес • Память", "cone_id": "unfading_star"},
	{"id": "dyad", "name": "Диада", "title": "🌪 Диада • Память", "cone_id": "tango_of_world_saviors"},
	{"id": "matvey_sky_guardian", "name": "Матвей • Хранитель небес", "title": "🛡 Матвей • Хранитель небес • Память", "cone_id": "my_favorite_candy"},
	{"id": "matvey_admin", "name": "Матвей • Права администратора", "title": "❄ Матвей • Права администратора • Память", "cone_id": "world_where_happy"},
	{"id": "lenskaya_admin", "name": "Ленская • Права администратора", "title": "🔥 Ленская • Права администратора • Изобилие", "cone_id": "thus_fell_past_me"},
	{"id": "sara_harbinger", "name": "Сара • Предвестница войны", "title": "⚡ Сара • Предвестница войны • Небытие", "cone_id": "doomed_recipient"},
	{"id": "satomi", "name": "Сатоми", "title": "⚡ Сатоми • Эрудиция", "cone_id": "communication_i_believed_in"},
	{"id": "musienko_light_devourer", "name": "Мусиенко • Пожиратель света", "title": "🌪 Мусиенко • Пожиратель света • Разрушение", "cone_id": "synthesis_of_sins"},
	{"id": "naama_light_devourer", "name": "Наама • Пожирательница света", "title": "❄ Наама • Пожирательница света • Гармония", "cone_id": "she_who_loves_love"}
]

const CONE_BANNERS: Dictionary = {
	"edge_of_existence": {"id": "edge_of_existence", "type": "weapon", "title": "⚔ Рубеж Бытия (Конус)"},
	"crimson_tears": {"id": "crimson_tears", "type": "weapon", "title": "⚔ Басня о Багровых слезах (Конус)"},
	"perfect_metamorphosis": {"id": "perfect_metamorphosis", "type": "weapon", "title": "⚔ Идеальный Метаморфоз (Конус)"},
	"inevitable_fall": {"id": "inevitable_fall", "type": "weapon", "title": "⚔ Падение мира неизбежно (Конус)"},
	"sun_eclipses_moon": {"id": "sun_eclipses_moon", "type": "weapon", "title": "⚔ Солнце, что затмевает луну (Конус)"},
	"feel_my_presence": {"id": "feel_my_presence", "type": "weapon", "title": "⚔ Ощути моё присутствие (Конус)"},
	"save_the_world_plan": {"id": "save_the_world_plan", "type": "weapon", "title": "⚔ План по спасению мира (Конус)"},
	"server_crash_moment": {"id": "server_crash_moment", "type": "weapon", "title": "⚔ Момент, когда падают сервера (Конус)"},
	"corrupted_save": {"id": "corrupted_save", "type": "weapon", "title": "⚔ Повреждённое сохранение (Конус)"},
	"why_did_you_remember_me": {"id": "why_did_you_remember_me", "type": "weapon", "title": "⚔ Почему ты вспомнила меня? (Конус)"},
	"history_soaked_in_blood": {"id": "history_soaked_in_blood", "type": "weapon", "title": "🩸 История, вымоченная в крови (Конус)"},
	"behind_the_curtains": {"id": "behind_the_curtains", "type": "weapon", "title": "🎭 Выход из-за кулис (Конус)"},
	"i_will_become_god": {"id": "i_will_become_god", "type": "weapon", "title": "👑 Я стану богом (Конус)"},
	"alone_again": {"id": "alone_again", "type": "weapon", "title": "🕊️ И вновь я один (Конус)"},
	"last_summer": {"id": "last_summer", "type": "weapon", "title": "🌸 Последнее лето (Конус)"},
	"unfading_star": {"id": "unfading_star", "type": "weapon", "title": "⭐ Неугасающая звезда (Конус)"},
	"tango_of_world_saviors": {"id": "tango_of_world_saviors", "type": "weapon", "title": "⚔ Танго спасителей мира (Конус)"},
	"flow_of_blood": {"id": "flow_of_blood", "type": "weapon", "title": "⚔ Течение крови (Конус)"},
	"my_favorite_candy": {"id": "my_favorite_candy", "type": "weapon", "title": "🍬 Моя любимая конфета (Конус)"},
	"synthesis_of_sins": {"id": "synthesis_of_sins", "type": "weapon", "title": "🌪 Синтез грехов (Конус)"},
	"she_who_loves_love": {"id": "she_who_loves_love", "type": "weapon", "title": "💖 Та, кто любит любовь (Конус)"},
	"communication_i_believed_in": {"id": "communication_i_believed_in", "type": "weapon", "title": "⚡ Общение, в которое я верила (Конус)"},
	"doomed_recipient": {"id": "doomed_recipient", "type": "weapon", "title": "🩸 Обречённый реципиент (Конус)"},
	"world_where_happy": {"id": "world_where_happy", "type": "weapon", "title": "💻 Мир, в котором ты счастлива (Конус)"},
	"thus_fell_past_me": {"id": "thus_fell_past_me", "type": "weapon", "title": "🔥 И так пала прошлая \"Я\" (Конус)"}
}

static func get_now_unix() -> int:
	var offset: int = 0
	if Engine.has_singleton("NetworkManager"):
		var net = Engine.get_singleton("NetworkManager")
		if net != null and net.get("server_time_offset") != null:
			offset = int(net.get("server_time_offset"))
	return int(Time.get_unix_time_from_system()) + offset

static func get_rotation_index(time_unix: int = -1) -> int:
	var t: int = time_unix if time_unix >= 0 else get_now_unix()
	return int(t / ROTATION_DURATION_SECONDS)

static func get_rotation_start_timestamp(rotation_idx: int) -> int:
	return rotation_idx * ROTATION_DURATION_SECONDS

static func get_rotation_end_timestamp(rotation_idx: int) -> int:
	return (rotation_idx + 1) * ROTATION_DURATION_SECONDS

static func get_time_until_next_rotation(time_unix: int = -1) -> int:
	var t: int = time_unix if time_unix >= 0 else get_now_unix()
	var cur_idx := get_rotation_index(t)
	var end_t := get_rotation_end_timestamp(cur_idx)
	return maxi(0, end_t - t)

static func get_time_until_next_rotation_str(time_unix: int = -1) -> String:
	var diff := get_time_until_next_rotation(time_unix)
	var h: int = diff / 3600
	var m: int = (diff % 3600) / 60
	var s: int = diff % 60
	return "%02d:%02d:%02d" % [h, m, s]

## Генерация 4 персонажей для заданного индекса ротации с исключением персонажей из предыдущей ротации
static func _pick_characters_for_rotation(rot_idx: int, excluded_char_ids: Array[String]) -> Array[Dictionary]:
	var available: Array[Dictionary] = []
	for c in EVENT_CHARACTERS:
		if not c.id in excluded_char_ids:
			available.append(c)

	# Детерминированный генератор случайных чисел на основе индекса ротации (обновлённая ротация v2)
	var rng := RandomNumberGenerator.new()
	rng.seed = (rot_idx * 17903 + 202612) & 0x7FFFFFFF

	# Перемешивание доступных персонажей
	for i in range(available.size() - 1, 0, -1):
		var j := rng.randi_range(0, i)
		var tmp := available[i]
		available[i] = available[j]
		available[j] = tmp

	var result: Array[Dictionary] = []
	for i in range(mini(4, available.size())):
		result.append(available[i])
	return result

## Получение данных ротации по её глобальному индексу
static func get_rotation_data_by_index(rot_idx: int) -> Dictionary:
	# Вычисляем предыдущую ротацию для гарантии отсутствия пересечений
	var prev_idx := rot_idx - 1
	var prev_prev_idx := prev_idx - 1
	var prev_prev_chars := _pick_characters_for_rotation(prev_prev_idx, [])
	var prev_prev_ids: Array[String] = []
	for c in prev_prev_chars:
		prev_prev_ids.append(c.id)

	var prev_chars := _pick_characters_for_rotation(prev_idx, prev_prev_ids)
	var prev_ids: Array[String] = []
	for c in prev_chars:
		prev_ids.append(c.id)

	var current_chars := _pick_characters_for_rotation(rot_idx, prev_ids)

	if ROTATION_CHAR_REPLACEMENTS.has(rot_idx):
		var rep_map: Dictionary = ROTATION_CHAR_REPLACEMENTS[rot_idx]
		for i in range(current_chars.size()):
			var old_id: String = current_chars[i].get("id", "")
			if rep_map.has(old_id):
				var new_id: String = rep_map[old_id]
				for ec in EVENT_CHARACTERS:
					if ec.id == new_id:
						current_chars[i] = ec
						break

	if ROTATION_GUARANTEED_CHARS.has(rot_idx):
		var guaranteed_list: Array = ROTATION_GUARANTEED_CHARS[rot_idx]
		var replace_slot := 0
		for g_id in guaranteed_list:
			var already_in := false
			for cc in current_chars:
				if cc.get("id", "") == g_id:
					already_in = true
					break
			if not already_in and replace_slot < current_chars.size():
				for ec in EVENT_CHARACTERS:
					if ec.id == g_id:
						current_chars[replace_slot] = ec
						replace_slot += 1
						break

	var weapon_banners: Array[Dictionary] = []
	for c in current_chars:
		var c_id: String = c.get("cone_id", "")
		if not c_id.is_empty() and CONE_BANNERS.has(c_id):
			weapon_banners.append(CONE_BANNERS[c_id])

	var all_banners: Array[Dictionary] = []
	for c in current_chars:
		all_banners.append({
			"id": c.id,
			"name": c.name,
			"title": c.title,
			"type": "character"
		})
	for w in weapon_banners:
		all_banners.append(w)

	var start_t := get_rotation_start_timestamp(rot_idx)
	var end_t := get_rotation_end_timestamp(rot_idx)

	return {
		"rotation_index": rot_idx,
		"start_time": start_t,
		"end_time": end_t,
		"characters": current_chars,
		"weapons": weapon_banners,
		"all_banners": all_banners
	}

## Получение текущей активной ротации
static func get_current_rotation(time_unix: int = -1) -> Dictionary:
	var idx := get_rotation_index(time_unix)
	return get_rotation_data_by_index(idx)

## Получение расписания будущих ротаций (начиная со следующей)
static func get_upcoming_rotations(count: int = 5, time_unix: int = -1) -> Array[Dictionary]:
	var current_idx := get_rotation_index(time_unix)
	var cur_data := get_rotation_data_by_index(current_idx)

	var result: Array[Dictionary] = []
	var prev_ids: Array[String] = []
	for c in cur_data.characters:
		prev_ids.append(c.id)

	for step in range(1, count + 1):
		var next_idx := current_idx + step
		var next_chars := _pick_characters_for_rotation(next_idx, prev_ids)

		var next_weapons: Array[Dictionary] = []
		for c in next_chars:
			var c_id: String = c.get("cone_id", "")
			if not c_id.is_empty() and CONE_BANNERS.has(c_id):
				next_weapons.append(CONE_BANNERS[c_id])

		var all_b: Array[Dictionary] = []
		for c in next_chars:
			all_b.append({"id": c.id, "name": c.name, "title": c.title, "type": "character"})
		for w in next_weapons:
			all_b.append(w)

		result.append({
			"rotation_index": next_idx,
			"start_time": get_rotation_start_timestamp(next_idx),
			"end_time": get_rotation_end_timestamp(next_idx),
			"characters": next_chars,
			"weapons": next_weapons,
			"all_banners": all_b
		})

		prev_ids.clear()
		for c in next_chars:
			prev_ids.append(c.id)

	return result

static func format_rotation_time_range_gmt3(start_unix: int, end_unix: int) -> String:
	var gmt3_offset: int = 3 * 3600
	var dt_start := Time.get_datetime_dict_from_unix_time(start_unix + gmt3_offset)
	var dt_end := Time.get_datetime_dict_from_unix_time(end_unix + gmt3_offset)
	return "%02d.%02d %02d:00 — %02d:00 (МСК)" % [
		dt_start.day, dt_start.month, dt_start.hour, dt_end.hour
	]
