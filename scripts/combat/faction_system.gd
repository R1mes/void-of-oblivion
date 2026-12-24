class_name FactionSystem
extends RefCounted

const FACTIONS := {
	"doomed": {
		"name": "Обречённые",
		"members": ["arseniy", "danill", "dasha", "shoji", "milena", "naama", "rimes", "musienko", "jeff", "valramors", "sanguinia"],
		"desc_tiers": {
			2: "Все персонажи в отряде получают +15% Крит. шанса.",
			3: "Все персонажи в отряде получают +30% Крит. шанса.",
			4: "Все персонажи в отряде получают +30% Крит. шанса, а Сверхспособности Обречённых полностью заряжены на старте."
		}
	},
	"chaos": {
		"name": "Рассвет Хаоса",
		"members": ["arseniy", "danill", "dasha", "shoji", "kaori", "milena", "naama", "lenskaya", "rimes", "musienko", "valramors"],
		"desc_tiers": {
			2: "Сила атаки (СА) и макс. ХП участников Рассвета Хаоса повышены на 15%.",
			4: "СА и ХП участников повышены на 15%, а их действия продвигаются на 50% в начале боя."
		}
	},
	"empyreans": {
		"name": "Эмпирейцы",
		"members": ["dotseva", "marina", "pusenkov", "sara", "vika", "isaac", "keloist", "joan", "joan_spirit", "katarina", "dotseva_crimson_tears", "rimes_ascension"],
		"desc_tiers": {
			2: "Сила атаки Эмпирейцев увеличена на 30%.",
			4: "Сила атаки Эмпирейцев увеличена на 30%, а их Крит. шанс становится равен 100% на первые 4 хода боя."
		}
	},
	"academy": {
		"name": "Академия",
		"members": ["dotseva", "vika", "sara", "isaac"],
		"desc_tiers": {
			1: "+1 Очко навыков (ОН) в начале боя",
			2: "+1 ОН на старте, скорость всех союзников повышена на 8%.",
			3: "+1 ОН на старте, скорость союзников +8%. При получении лечения или щита персонаж наносит на 30% больше урона на 2 хода."
		}
	},
	"console": {
		"name": "Консоль",
		"members": ["isaac_admin", "sara_admin", "arseniy_admin", "dasha_admin", "shoji_swan", "matvey_admin", "lenskaya_admin", "rimes_admin"],
		"desc_tiers": {
			2: "Синхронизация протокола: Скорость всех участников Консоли повышена на +10%.",
			4: "Полный доступ: Все участники начинают бой с +15 Векторами, а их Бинарный урон повышен на +20%."
		}
	},
	"antimatter": {
		"name": "Антиматерия",
		"members": ["vika", "rimes", "lenskaya", "lenskaya_antimatter", "velzebul", "rimes_ascension", "satomi", "jeff_light_devourer", "musienko_light_devourer", "naama_light_devourer", "danil_light_devourer"],
		"desc_tiers": {
			1: "Активируется счётчик Xaeroh, общий для всей команды (+20 единиц Xaeroh на старте). Каждые 20 единиц Xaeroh понижают защиту противников на 5%.",
			2: "Когда союзник расходует Зеро, за каждые 10 потраченных Зеро его крит. урон повышается на 6% на 1 ход. Этот эффект не складывается и учитывает только последнюю трату Зеро.",
			3: "Призывает Чёрную дыру. Она казнит обычных и элитных противников, чьё макс. хп опускается ниже 7% и получает 1 заряд Поглощения. Если вместо собственной казни противника казнит союзник, она получает 2 заряда Поглощения. Во время хода противников за каждый заряд Поглощения Чёрная дыра наносит ему квантовый урон в размере 5% от общей силы атаки всех союзников Антиматерии. Этот эффект считается эффектом периодического урона, но не может быть спровоцирован вне хода противника.",
			4: "Все союзники получают на 40% меньше урона. Когда один из союзников погибает, немедленно тратится 100 единиц Xaeroh, а вместо гибели союзник восстанавливает 50% от своего макс. хп."
		}
	},
	"sky_guardians": {
		"name": "Хранители небес",
		"members": ["marina_sky_guardian", "lenskaya_sky_guardian", "kaori_sky_guardian", "dyad", "pusenkov_sky_guardian", "dotseva_sky_guardian", "matvey_sky_guardian", "matvey_admin", "lenskaya_admin"],
		"desc_tiers": {
			1: "За каждого Хранителя небес в команде Хранители небес дополнительно наносят 5% чистого урона врагу. Призывает Деву луны (СКР 60), которая продвигает действия всех союзников на 40% и наносит всем противникам чистый урон (7% СА + 2% макс. ХП союзников за удар). Действия Хранителей небес и их духов Памяти накапливают количество ударов (+1 за действие).",
			2: "Для духов Памяти бонус чистого урона увеличивается до 8% за каждого Хранителя небес в команде. Дева луны восстанавливает всем союзникам 15% от их макс. энергии.",
			4: "Действия союзников с особенностью Хранители небес продвигают действие Девы луны вперёд на 5%, а также увеличивают количество ударов на 2 вместо 1."
		}
	},
	"radiance": {
		"name": "Свечение",
		"members": ["marina_sky_guardian", "lenskaya_sky_guardian", "kaori_sky_guardian", "matvey_sky_guardian"],
		"desc_tiers": {
			2: "Активирует бонусы выбранного Звёздного проводника: Марина • Хранитель небес — наносимый духами Памяти команды урон +20%, их Крит. урон +30%; Ленская • Хранитель небес — урон пробития команды +30%; Матвей • Хранитель небес — урон зоны «Олимп» от уровней Призыва +2% за каждый предыдущий уровень, СА всех духов памяти +30%.",
			3: "Бонусы выбранного Звёздного проводника повышаются в 1.5 раза."
		}
	},
	"harbingers_of_war": {
		"name": "Предвестники войны",
		"members": ["sicir", "mikhail", "sara_harbinger"],
		"desc_tiers": {
			2: "При нанесении урона противнику с ослаблениями Предвестником войны, поражённый противник получает доп. чистый урон в размере (5% * количество ослаблений на нём) от нанесённого урона.",
			3: "В начале боя происходит действие «Восстание». Действия всех противников откладываются на 100%, а их защита понижается на 60% на 1 ход."
		}
	},
	"light_devourers": {
		"name": "Пожиратели света",
		"members": ["satomi", "jeff_light_devourer", "musienko_light_devourer", "naama_light_devourer", "danil_light_devourer"],
		"desc_tiers": {
			1: "Персонажи Фракции «Пожиратели света» могут наносить урон суперпробития. Когда союзник атакует врага с пробитой уязвимостью, урон стойкости этой атаки конвертируется в 20% урона суперпробития 1 раз.",
			2: "Наносимый Пожирателями света урон пробития и Суперпробития увеличивается на 20%.",
			3: "Наносимый Пожирателями света урон пробития и Суперпробития дополнительно увеличивается на 20%. При пробитии стойкости врага он получает Псевдостойкость, равную 40% от его макс. стойкости. Когда эта Псевдостойкость опускается до 0, цель снова получает урон пробития уязвимости.",
			4: "Враги с пробитой уязвимостью или Псевдостойкостью получают на 20% больше урона. Урон суперпробития усиливается и наносит 50% урона суперпробития 1 раз. Пробитие основной стойкости Элиты продвигает действия всех Пожирателей света на 20% и восстанавливает 10% энергии; пробитие Босса (в т.ч. Недельного) — продвигает на 35% и восстанавливает 20% энергии."
		}
	},
}

static func get_unit_factions(unit_id: String) -> Array[String]:
	var list: Array[String] = []
	for f_key in FACTIONS:
		var members: Array = FACTIONS[f_key].get("members", [])
		if unit_id in members:
			list.append(f_key)
	return list

const FACTION_COLORS := {
	"doomed": Color(0.97, 0.44, 0.44),        # #f87171 Red
	"chaos": Color(0.98, 0.57, 0.24),         # #fb923c Orange
	"empyreans": Color(0.99, 0.88, 0.28),     # #fde047 Gold
	"academy": Color(0.38, 0.65, 0.98),       # #60a5fa Cyan-Blue
	"console": Color(0.20, 0.83, 0.60),       # #34d399 Emerald
	"antimatter": Color(0.75, 0.52, 0.99),    # #c084fc Purple
	"sky_guardians": Color(0.22, 0.74, 0.97), # #38bdf8 Sky Blue
	"radiance": Color(0.96, 0.45, 0.71),      # #f472b6 Pink
	"harbingers_of_war": Color(0.92, 0.28, 0.24), # Crimson
	"light_devourers": Color(0.96, 0.74, 0.22),   # Solar Eclipse Amber
}

const FACTION_ICONS := {
	"doomed": "💀",
	"chaos": "🔥",
	"empyreans": "☀️",
	"academy": "📜",
	"console": "💻",
	"antimatter": "🌀",
	"sky_guardians": "🕊️",
	"radiance": "✨",
	"harbingers_of_war": "⚔️",
	"light_devourers": "🌑",
}

static func get_faction_name(faction_id: String) -> String:
	if FACTIONS.has(faction_id):
		return FACTIONS[faction_id].get("name", faction_id)
	return faction_id

static func get_unit_faction_names(unit_id: String) -> Array[String]:
	var names: Array[String] = []
	for f_key in get_unit_factions(unit_id):
		names.append(get_faction_name(f_key))
	return names

static func get_unit_factions_formatted(unit_id: String) -> String:
	var f_keys := get_unit_factions(unit_id)
	if f_keys.is_empty():
		return "[color=#94a3b8]Вне фракций[/color]"
	var parts: Array[String] = []
	for f in f_keys:
		var f_name := get_faction_name(f)
		var col: Color = FACTION_COLORS.get(f, Color(0.8, 0.8, 0.9))
		var icon: String = FACTION_ICONS.get(f, "🏛")
		parts.append("[color=#%s]%s %s[/color]" % [col.to_html(false), icon, f_name])
	return ", ".join(parts)

static func get_unit_factions_plain(unit_id: String) -> String:
	var f_keys := get_unit_factions(unit_id)
	if f_keys.is_empty():
		return "Вне фракций"
	var parts: Array[String] = []
	for f in f_keys:
		var f_name := get_faction_name(f)
		var icon: String = FACTION_ICONS.get(f, "🏛")
		parts.append("%s %s" % [icon, f_name])
	return ", ".join(parts)

static func have_shared_faction(id1: String, id2: String) -> bool:
	if id1.is_empty() or id2.is_empty():
		return false
	var f1 := get_unit_factions(id1)
	var f2 := get_unit_factions(id2)
	for f in f1:
		if f in f2:
			return true
	return false
