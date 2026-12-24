class_name SkinRegistry
extends RefCounted

const SKINS: Array[Dictionary] = [
	{
		"id": "lenskaya_glamour_guardian",
		"character_id": "lenskaya_sky_guardian",
		"name": "Ленская: Хранитель гламура",
		"character_name": "Ленская • Хранитель небес",
		"description": "Эксклюзивный облик для Ленской • Хранитель небес из коллекции «Вселенский гламур».",
		"lore": "«Однажды Ленская уже побывала в Детройте, но на этот раз она собирается оставить после себя много шума. Сногшибальная красотка проникает на подиум в изящном костюме, сотканном из чистого Свечения. Она попрощалась с Матвеем и они разошлись по разные стороны подиума, и пока её брат прячется от ярких вспышек папарацци, она неутолимо купается во взглядах сотни дизайнеров и критиков, явно понимая, что после этого ей придётся задержаться на подпись пары автографов.»",
		"splash": "res://assets/characters/skins/lenskaya_glamour_guardian.jpg",
		"price": 120,
		"accent_color": Color(0.95, 0.55, 0.85)
	},
	{
		"id": "matvey_glamour_guardian",
		"character_id": "matvey_sky_guardian",
		"name": "Матвей: Хранитель гламура",
		"character_name": "Матвей • Хранитель небес",
		"description": "Эксклюзивный облик для Матвея • Хранителя небес из коллекции «Вселенский гламур».",
		"lore": "«Кто сказал, что битва – это обязательно море крови и куча ран? Матвей и Ленская отправились на модный показ в Детройт, чтобы доказать, что Хранители небес могут побежать зло красиво. Для этого показа были специально сшиты три наряда, и на подиум выходит Матвей с его гламурным костюмом, Раймс в эпатажном наряде, и всё это запечатлевает Хикари, чтобы разослать по всеми миру весть, что Хранитель небес сражают врагов наповал со стилем.»",
		"splash": "res://assets/characters/skins/matvey_glamour_guardian.jpg",
		"price": 120,
		"accent_color": Color(0.55, 0.82, 1.0)
	},
	{
		"id": "sara_candy_harbinger",
		"character_id": "sara_harbinger",
		"name": "Сара: Сахарная предвестница",
		"character_name": "Сара • Предвестница войны",
		"description": "Эксклюзивный облик для Сары • Предвестницы войны из коллекции «Вселенский гламур».",
		"lore": "«Где-то в другой Вселенной Сара не смогла выбраться с Сервера, но Матвей и Ленская смогли перезапустить его, и сознание девушки сохранилось идеально. Она решила возродить этот павший мир, и, заручившись силой Консоли, она нарисовала новую страну, где выжившие поселились в Конфетном городе. Она уже хотела оставить всё в руках людей, но те не хотели отпускать спасительницу, и Саре пришлось вести их за собой. Теперь она Айдол, собирающий вокруг себя толпы людей и вдохновляя их на добрые дела.»",
		"splash": "res://assets/characters/skins/sara_candy_harbinger.jpg",
		"price": 120,
		"accent_color": Color(1.0, 0.65, 0.80)
	},
	{
		"id": "marina_sg_carefree",
		"character_id": "marina_sky_guardian",
		"name": "Марина: Беспечные деньки",
		"character_name": "Марина • Хранитель небес",
		"description": "Эксклюзивный облик для Марины • Хранителя небес.",
		"lore": "«\"Я всегда мечтала, чтобы всё было по-другому...\" — с этими словами Марина погрузилась в вечный сон. Теперь она обычная школьница, которая радуется таким простым вещам, как, например, щекочущие лицо осенние листья. В этом мире нет боли, в этом мире не нужно бороться. Сейчас её главная проблема — это как сдать экзамен. Но не бойтесь: больше ей не нужно защищать мир от Антиматерии, поэтому она хорошо подготовилась.»",
		"splash": "res://assets/characters/skins/marina_sg_carefree.jpg",
		"price": 120,
		"accent_color": Color(0.98, 0.72, 0.35)
	}
]

static var _texture_cache: Dictionary = {}

static func _get_team_config() -> Node:
	var loop := Engine.get_main_loop()
	if loop is SceneTree:
		var root := (loop as SceneTree).root
		if root != null:
			return root.get_node_or_null("TeamConfig")
	return null

static func normalize_character_id(char_id: String) -> String:
	match char_id:
		"lenskaya_sg": return "lenskaya_sky_guardian"
		"matvey_sg": return "matvey_sky_guardian"
		"sara_war": return "sara_harbinger"
		"marina_sg": return "marina_sky_guardian"
		_: return char_id

static func get_all_skins() -> Array[Dictionary]:
	return SKINS

static func get_skin(skin_id: String) -> Dictionary:
	for s in SKINS:
		if String(s.get("id", "")) == skin_id:
			return s
	return {}

static func get_skins_for_character(char_id: String) -> Array[Dictionary]:
	var norm_id := normalize_character_id(char_id)
	var result: Array[Dictionary] = []
	for s in SKINS:
		if String(s.get("character_id", "")) == norm_id:
			result.append(s)
	return result

static func get_equipped_skin_id(char_id: String) -> String:
	var tc := _get_team_config()
	if tc == null or not tc.has_method("get_equipped_skin"):
		return ""
	return String(tc.call("get_equipped_skin", normalize_character_id(char_id)))

static func get_equipped_skin(char_id: String) -> Dictionary:
	var skin_id := get_equipped_skin_id(char_id)
	if skin_id.is_empty():
		return {}
	return get_skin(skin_id)

static func get_skin_splash_path(char_id: String) -> String:
	var lookup_id := char_id
	if lookup_id in ["rimes_memosprite", "hikari_memosprite"]:
		lookup_id = "matvey_sky_guardian"
	var skin := get_equipped_skin(lookup_id)
	if skin.is_empty():
		return ""
	return String(skin.get("splash", ""))

static func get_display_name(char_id: String, default_name: String) -> String:
	var skin := get_equipped_skin(char_id)
	if skin.is_empty():
		return default_name
	var skin_name := String(skin.get("name", ""))
	return skin_name if not skin_name.is_empty() else default_name

static func load_skin_texture(skin_id: String) -> Texture2D:
	var skin := get_skin(skin_id)
	if skin.is_empty():
		return null
	var path := String(skin.get("splash", ""))
	if path.is_empty():
		return null
	if _texture_cache.has(path):
		var cached = _texture_cache[path]
		if cached is Texture2D:
			return cached
	if ResourceLoader.exists(path):
		var res = load(path)
		if res is Texture2D:
			_texture_cache[path] = res
			return res
	var global_p := ProjectSettings.globalize_path(path)
	if FileAccess.file_exists(global_p):
		var img := Image.new()
		if img.load(global_p) == OK:
			var tex := ImageTexture.create_from_image(img)
			_texture_cache[path] = tex
			return tex
	return null
