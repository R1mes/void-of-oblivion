class_name BannerService
extends Node

## Сервис управления баннерами: загрузка актуальных баннеров с сервера
## с автоматическим fallback на встроенные локальные баннеры.

signal banners_updated(banners_list: Array[Dictionary])

var firestore: FirestoreService
var current_banners: Array[Dictionary] = []

# Локальные баннеры по умолчанию (из main_menu.gd, отсортированы по дате выхода)
const DEFAULT_BANNERS: Array[Dictionary] = [
	{"id": "shoji", "name": "Сёдзи", "title": "🔥 Сёдзи • Небытие", "type": "character"},
	{"id": "dotseva", "name": "Юлия Доцева", "title": "✨ Юлия Доцева • Эрудиция", "type": "character"},
	{"id": "lenskaya", "name": "Ленская", "title": "❄ Ленская • Разрушение", "type": "character"},
	{"id": "rimes", "name": "Раймс", "title": "🔮 Раймс • Охота", "type": "character"},
	{"id": "musienko", "name": "Мусиенко", "title": "🔥 Мусиенко • Разрушение", "type": "character"},
	{"id": "valramors", "name": "Валраморс", "title": "🔮 Валраморс • Небытие", "type": "character"},
	{"id": "joan_spirit", "name": "Жоан • Форма духа", "title": "✨ Жоан • Форма духа • Эрудиция", "type": "character"},
	{"id": "isaac_admin", "name": "Айзек • Права администратора", "title": "⚔ Айзек • Права администратора • Разрушение", "type": "character"},
	{"id": "sara_admin", "name": "Сара • Права администратора", "title": "⚡ Сара • Права администратора • Гармония", "type": "character"},
	{"id": "shoji_swan", "name": "Сёдзи • Лебединое озеро", "title": "🌪 Сёдзи • Лебединое озеро • Небытие", "type": "character"},
	{"id": "katarina", "name": "Катарина", "title": "⚔ Катарина • Небытие", "type": "character"},
	{"id": "dotseva_crimson_tears", "name": "Доцева • Багровые слёзы", "title": "🌪 Доцева • Багровые слёзы • Сохранение", "type": "character"},
	{"id": "lenskaya_antimatter", "name": "Ленская • Явление антиматерии", "title": "🔮 Ленская • Явление антиматерии • Разрушение", "type": "character"},
	{"id": "velzebul", "name": "Вельзевул", "title": "❄ Вельзевул • Гармония", "type": "character"},
	{"id": "rimes_ascension", "name": "Раймс • Восхождение", "title": "🔮 Раймс • Восхождение • Память", "type": "character"},
	{"id": "sanguinia", "name": "Сангиния Ял", "title": "🔥 Сангиния Ял • Гармония", "type": "character"},
	{"id": "kaori_sky_guardian", "name": "Каори • Хранитель небес", "title": "🔥 Каори • Хранитель небес • Память", "type": "character"},
	{"id": "dyad", "name": "Диада", "title": "🌪 Диада • Память", "type": "character"},
	{"id": "sicir", "name": "Сицир", "title": "⚡ Сицир • Небытие", "type": "character"},
	{"id": "matvey_sky_guardian", "name": "Матвей • Хранитель небес", "title": "🛡 Матвей • Хранитель небес • Память", "type": "character"},
	{"id": "matvey_admin", "name": "Матвей • Права администратора", "title": "❄ Матвей • Права администратора • Память", "type": "character"},
	{"id": "lenskaya_admin", "name": "Ленская • Права администратора", "title": "🔥 Ленская • Права администратора • Изобилие", "type": "character"},
	{"id": "sara_harbinger", "name": "Сара • Предвестница войны", "title": "⚡ Сара • Предвестница войны • Небытие", "type": "character"},
	{"id": "satomi", "name": "Сатоми", "title": "⚡ Сатоми • Эрудиция", "type": "character"},
	{"id": "musienko_light_devourer", "name": "Мусиенко • Пожиратель света", "title": "🌪 Мусиенко • Пожиратель света • Разрушение", "type": "character"},
	{"id": "naama_light_devourer", "name": "Наама • Пожирательница света", "title": "❄ Наама • Пожирательница света • Гармония", "type": "character"},
	{"id": "crimson_tears", "type": "weapon", "title": "⚔ Басня о Багровых слезах (Конус)"},
	{"id": "perfect_metamorphosis", "type": "weapon", "title": "⚔ Идеальный Метаморфоз (Конус)"},
	{"id": "save_the_world_plan", "type": "weapon", "title": "⚔ План по спасению мира (Конус)"},
	{"id": "edge_of_existence", "type": "weapon", "title": "⚔ Рубеж Бытия (Конус)"},
	{"id": "inevitable_fall", "type": "weapon", "title": "⚔ Падение мира неизбежно (Конус)"},
	{"id": "corrupted_save", "type": "weapon", "title": "⚔ Повреждённое сохранение (Конус)"},
	{"id": "server_crash_moment", "type": "weapon", "title": "⚔ Момент, когда падают сервера (Конус)"},
	{"id": "history_soaked_in_blood", "type": "weapon", "title": "🩸 История, вымоченная в крови (Конус)"},
	{"id": "why_did_you_remember_me", "type": "weapon", "title": "⚔ Почему ты вспомнила меня? (Конус)"},
	{"id": "behind_the_curtains", "type": "weapon", "title": "🎭 Выход из-за кулис (Конус)"},
	{"id": "i_will_become_god", "type": "weapon", "title": "👑 Я стану богом (Конус)"},
	{"id": "sun_eclipses_moon", "type": "weapon", "title": "⚔ Солнце, что затмевает луну (Конус)"},
	{"id": "feel_my_presence", "type": "weapon", "title": "⚔ Ощути моё присутствие (Конус)"},
	{"id": "last_summer", "type": "weapon", "title": "🌸 Последнее лето (Конус)"},
	{"id": "alone_again", "type": "weapon", "title": "🕊️ И вновь я один (Конус)"},
	{"id": "unfading_star", "type": "weapon", "title": "⭐ Неугасающая звезда (Конус)"},
	{"id": "tango_of_world_saviors", "type": "weapon", "title": "⚔ Танго спасителей мира (Конус)"},
	{"id": "flow_of_blood", "type": "weapon", "title": "⚔ Течение крови (Конус)"},
	{"id": "my_favorite_candy", "type": "weapon", "title": "🍬 Моя любимая конфета (Конус)"},
	{"id": "synthesis_of_sins", "type": "weapon", "title": "🌪 Синтез грехов (Конус)"},
	{"id": "she_who_loves_love", "type": "weapon", "title": "💖 Та, кто любит любовь (Конус)"},
	{"id": "communication_i_believed_in", "type": "weapon", "title": "⚡ Общение, в которое я верила (Конус)"},
	{"id": "doomed_recipient", "type": "weapon", "title": "🩸 Обречённый реципиент (Конус)"},
	{"id": "world_where_happy", "type": "weapon", "title": "💻 Мир, в котором ты счастлива (Конус)"},
	{"id": "thus_fell_past_me", "type": "weapon", "title": "🔥 И так пала прошлая \"Я\" (Конус)"}
]

func _ready() -> void:
	firestore = get_node_or_null("../FirestoreService")
	current_banners = DEFAULT_BANNERS.duplicate(true)

func fetch_active_banners() -> void:
	if not FirebaseConfig.is_configured() or firestore == null:
		banners_updated.emit(current_banners)
		return

	# Запрашиваем активные баннеры из Firestore коллекции 'banners'
	firestore.get_collection("banners", func(success: bool, banners_from_cloud: Array[Dictionary]):
		if success and not banners_from_cloud.is_empty():
			var now := int(Time.get_unix_time_from_system())
			var filtered: Array[Dictionary] = []
			for b in banners_from_cloud:
				var start_t = int(b.get("start_timestamp", 0))
				var end_t = int(b.get("end_timestamp", 0))
				# Проверяем временное окно доступности баннера
				if (start_t == 0 or now >= start_t) and (end_t == 0 or now <= end_t):
					filtered.append(b)

			if not filtered.is_empty():
				current_banners = filtered
				print("[BannerService] Loaded %d active banners from Firestore!" % current_banners.size())

		banners_updated.emit(current_banners)
	)
