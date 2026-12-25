class_name RelicSystem
extends RefCounted

## Центральный модуль системы Реликвий и Планарных украшений.
## Включает генерацию, расчет статов, роллы сабстатов, прокачку и данжи.

const SLOTS := {
	"head": "Голова",
	"hands": "Руки",
	"body": "Тело",
	"feet": "Ноги",
	"sphere": "Планарная сфера",
	"rope": "Соединительная вязь"
}

const CAVERN_SLOTS := ["head", "hands", "body", "feet"]
const PLANAR_SLOTS := ["sphere", "rope"]

const SET_NAMES := {
	# Пещерные сеты
	"symbiosis": "Жертва долгого симбиоза",
	"chaos": "Истинный родоначальник хаоса",
	"mortal_world": "Отпор бренного мира",
	"lava_fighter": "Боец огня и лавы",
	"light_gift": "Принявший дар света",
	"hope_beam": "Дающий луч надежды путник",
	"rapid_response": "Отряд быстрого реагирования",
	"biology_doctor": "Доктор биологических наук",
	"dying_planet": "Оборона умирающей планеты",
	"lost_self": "Потерянное в вечности «Я»",
	"galilean": "Галилеянин изолированного мира",
	"silhouette": "Прячущийся во тьме силуэт",
	"accepted_sin": "Принявший грех глава",
	"bereft_future": "Исследователь отнятого будущего",
	"damaged_strings": "След из повреждённых строк",
	"dying_stars_child": "Дитя умирающих звёзд",
	"dark_side_defector": "Перебежщик тёмной стороны",
	"bloom_defender": "Защитница цветущей земли",
	# Планарные сеты
	"detroit": "Сияющий Детройт",
	"lost_edge": "Лаборатория сгинувшего края",
	"japan_island": "Свободный остров Япония",
	"krasnodar": "Краснодар – сердце апокалипсиса",
	"other_side_universe": "Другая сторона вселенной",
	"irkutsk": "Погрязший в руинах Иркутск",
	"server_depths": "Сервер в глубинах реальности",
	"inverted_depths": "Потайные глубины Изнанки",
	"risen_krasnodar": "Восставший Краснодар",
	"ruins_hq": "Замурованный под руинами штаб",
	"eternal_elysium": "Вечный Элизиум",
	"haette_slums": "Трущобы Хаэттэ-Таун"
}

const SET_DESCRIPTIONS := {
	"symbiosis": "2 части: Наносимый ледяной урон увеличен на 10%.\n4 части: После того как владелец пробивает уязвимость противника, он понижает его защиту на 15% до восстановления уязвимости.",
	"chaos": "2 части: Увеличивает квантовый урон на 10%.\n4 части: Когда ХП владельца опускается ниже 50%, его урон увеличивается на 20%.",
	"mortal_world": "2 части: Увеличивает физический урон на 10%.\n4 части: Если уязвимость врага не пробита и владелец понижает уязвимость противника, дополнительно снимает 5 ед. стойкости.",
	"lava_fighter": "2 части: Увеличивает огненный урон на 10%.\n4 части: Урон, наносимый владельцем вне своего хода, увеличивается на 20%.",
	"light_gift": "2 части: Увеличивает электрический урон на 10%.\n4 части: При активации Сверхспособности владелец восстанавливает 25% от макс. ХП.",
	"hope_beam": "2 части: Увеличивает мнимый урон на 10%.\n4 части: Повышает урон, наносимый навыками владельца, на 12%, а также повышает урон следующей атаки владельца после использования Сверхспособности на 12%.",
	"rapid_response": "2 части: Увеличивает ветряной урон на 10%.\n4 части: После использования Сверхспособности действие владельца продвигается вперёд на 25%.",
	"biology_doctor": "2 части: Увеличивает исходящее исцеление на 10%.\n4 части: В начале боя восстанавливает 1 очко навыков.",
	"dying_planet": "2 части: Повышает защиту на 15%.\n4 части: Повышает прочность щитов владельца на 20%.",
	"lost_self": "2 части: Увеличивает силу атаки владельца на 15%.\n4 части: За каждый имеющийся у противника эффект периодического урона (до макс. 3) при нанесении урона владелец игнорирует 6% от защиты этого противника.",
	"galilean": "2 части: Повышает урон бонус-атаки на 20%.\n4 части: Когда владелец выполняет бонус-атаку, его сила атаки повышается на 6% за каждое попадание (до 8 раз, на 3 хода). Эффект снимается при следующей бонус-атаке владельца.",
	"silhouette": "2 части: Увеличивает крит. урон на 16%.\n4 части: После получения атаки сила атаки владельца повышается на 5% (суммируется до 5 раз). Если владелец Казнит противника, он получает 20 ед. скорости на 2 хода.",
	"accepted_sin": "2 части: Увеличивает макс. ХП владельца на 12%.\n4 части: При потере ХП владелец повышает свой крит. шанс на 5% на 1 ход (складывается до 6 раз).",
	"bereft_future": "2 части: Увеличивает скорость владельца на 6%.\n4 части: Когда владелец применяет Сверхспособность к союзнику (кроме себя)/союзникам, скорость всех союзников повышается на 12% на 1 ход.",
	"damaged_strings": "2 части: Увеличивает Бинарный урон на 15%.\n4 части: После использования Сверхспособности Бинарный урон владельца игнорирует 20% защиты противника на 3 хода.",
	"dying_stars_child": "2 части: Увеличивает крит. шанс владельца на 8%.\n4 части: Навыки Q и E владельца восстанавливают 5 ед. Зеро (если активна связь Антиматерия 1). Если текущее количество Зеро больше 40, увеличивает наносимый владельцем урон на 15%.",
	"dark_side_defector": "2 части: Повышает эффект пробития на 16%.\n4 части: Если эффект пробития владельца >= 130%, при нанесении урона пробития владелец игнорирует 10% защиты противника. Если эффект пробития >= 180%, наносимый им урон суперпробития игнорирует дополнительные 15% защиты.",
	"bloom_defender": "2 части: Повышает силу атаки владельца на 12%. Пока дух памяти владельца находится на поле боя, скорость владельца повышается на 6%.\n4 части: Когда дух памяти владельца выполняет атаку, крит. урон владельца и его духа памяти повышается на 30% на 2 хода.",
	# Планарные
	"detroit": "2 части: Повышает силу атаки владельца на 12%. Если скорость владельца выше или равна 120 ед., его сила атаки повышается на доп. 12%.",
	"lost_edge": "2 части: Повышает макс. ХП владельца на 12%. Если скорость владельца выше или равна 120 ед., сила атаки всех союзников повышается на доп. 8%.",
	"japan_island": "2 части: Повышает защиту владельца на 15%. Если шанс попадания эффектов владельца выше или равен 50%, его защита повышается на доп. 15%.",
	"krasnodar": "2 части: Повышает крит. шанс владельца на 8%. Если крит. шанс владельца выше или равен 50%, урон его Сверхспособности и бонус-атаки повышается на 15%.",
	"other_side_universe": "2 части: Повышает крит. шанс владельца на 12%. Если крит. шанс владельца не меньше 70%, урон его базовой атаки и навыков Q и E повышается на 20%.",
	"irkutsk": "2 части: Когда союзник выполняет бонус-атаку, владелец получает 1 ур. статуса «Подвиг» (до макс. 5 ур.). Каждый уровень повышает урон бонус-атаки владельца на 5%. На 5 ур. крит. урон владельца дополнительно повышается на 25%.",
	"server_depths": "2 части: Повышает скорость владельца на 6%. При использовании Навыка E скорость увеличивается на 12% на 2 хода. Если этот Навык E наносит Бинарный урон, поражённые враги получают на 18% больше урона в течение 2 ходов (складывается только от разных персонажей с этим сетом).",
	"inverted_depths": "2 части: Повышает силу атаки владельца на 12%. Если владелец не на первом месте в отряде и хотя бы одна Фракция первого персонажа совпадает с Фракцией владельца, увеличивает наносимый ими обоими урон на 10%.",
	"risen_krasnodar": "2 части: Повышает крит. урон владельца на 16%. Если на поле есть призванные владельцем существа или духи памяти, крит. урон владельца повышается на доп. 32%.",
	"ruins_hq": "2 части: Повышает эффект пробития владельца на 16%. Если скорость владельца выше или равна 145 ед., его эффект пробития повышается на доп. 20%.",
	"eternal_elysium": "2 части: Повышает скорость владельца на 6%. Если скорость владельца выше или равна 135/180 ед., исходящее исцеление владельца и его духа памяти повышается на 12%/20%.",
	"haette_slums": "2 части: Повышает силу атаки владельца на 12%. Если в начале боя есть хотя бы один союзник (не считая духов памяти), идущий тем же Путём, что и владелец, крит. шанс владельца повышается на 16%."
}

const SET_2PC_DESCRIPTIONS := {
	"symbiosis": "+10% Ледяного урона",
	"chaos": "+10% Квантового урона",
	"mortal_world": "+10% Физического урона",
	"lava_fighter": "+10% Огненного урона",
	"light_gift": "+10% Электро урона",
	"hope_beam": "+10% Мнимого урона",
	"rapid_response": "+10% Ветряного урона",
	"biology_doctor": "+10% Исходящего исцеления",
	"dying_planet": "+15% Защиты",
	"lost_self": "+15% Силы Атаки",
	"galilean": "+20% Урона Бонус-атак",
	"silhouette": "+16% Крит. Урона",
	"accepted_sin": "+12% Макс. ХП",
	"bereft_future": "+6% Скорости",
	"damaged_strings": "+15% Бинарного урона",
	"dying_stars_child": "+8% Крит. шанса",
	"dark_side_defector": "+16% Эффекта пробития",
	"bloom_defender": "+12% Силы Атаки (+6% Скорости при активном Духе Памяти)",
	# Планарные
	"lost_edge": "+12% Макс. ХП. Если скорость >= 120 ед., +8% СА всем союзникам",
	"japan_island": "+15% Защиты (+15% если ШПЭ >= 50%)",
	"krasnodar": "+8% Крит. шанса (+15% урон Сверхспособности и бонус-атаки если КШ >= 50%)",
	"detroit": "+12% Силы Атаки (+12% если скорость >= 120 ед.)",
	"other_side_universe": "+12% Крит. шанса (+20% к Базовой/Q/E если КШ >= 70%)",
	"irkutsk": "+5% урона бонус-атаки за ур. «Подвига» (до 5 ур.), +25% КУ на 5 ур.",
	"server_depths": "+6% Скорости. Навык E: +12% Скорости на 2 хода; если Бинарный — враги получают на 18% больше урона (2 хода, стакается от разных носителей)",
	"inverted_depths": "+12% Силы Атаки. Если не в 1-м слоте и фракция совпадает с 1-м союзником — урон обоих +10%",
	"risen_krasnodar": "+16% Крит. Урона (+32% при наличии призванных существ или Духа Памяти)",
	"ruins_hq": "+16% Эффекта пробития (+20% если Скорость >= 145 ед.)",
	"eternal_elysium": "+6% Скорости (+12%/20% исходящего исцеления владельца и духа памяти при Скорости >= 135/180 ед.)",
	"haette_slums": "+12% Силы Атаки (+16% КШ если в начале боя есть союзник того же Пути, не считая духов памяти)"
}

const SET_4PC_DESCRIPTIONS := {
	"symbiosis": "После пробития уязвимости противника понижает его защиту на 15% до восстановления уязвимости",
	"chaos": "Когда ХП владельца ниже 50%, его урон увеличивается на 20%",
	"mortal_world": "Если уязвимость врага не пробита и владелец её понижает, дополнительно снимает 5 ед. стойкости",
	"lava_fighter": "Урон, наносимый владельцем вне своего хода, увеличивается на 20%",
	"light_gift": "При активации Сверхспособности восстанавливает 25% от макс. ХП",
	"hope_beam": "Повышает урон навыков владельца на 12% и урон следующей атаки после Сверхспособности на 12%",
	"rapid_response": "После использования Сверхспособности действие владельца продвигается вперёд на 25%",
	"biology_doctor": "В начале боя восстанавливает 1 очко навыков",
	"dying_planet": "Повышает прочность щитов владельца на 20%",
	"lost_self": "За каждый эффект периодического урона на противнике (до макс. 3) игнорирует 6% его защиты",
	"galilean": "При бонус-атаке СА повышается на 6% за каждое попадание (до 8 раз, 3 хода; снимается при следующей бонус-атаке)",
	"silhouette": "После получения атаки СА +5% (до 5 раз). При Казни противника +20 ед. скорости на 2 хода",
	"accepted_sin": "При потере ХП крит. шанс +5% на 1 ход (до 6 раз)",
	"bereft_future": "При Сверхспособности на союзника (кроме себя)/союзников скорость всех союзников +12% на 1 ход",
	"damaged_strings": "После Сверхспособности Бинарный урон игнорирует 20% защиты противника на 3 хода",
	"dying_stars_child": "Навыки Q и E дают +5 Зеро (при Антиматерии 1). Если Зеро > 40, наносимый урон +15%",
	"dark_side_defector": "При ЭП >= 130% пробитие игнорирует 10% защиты; при ЭП >= 180% суперпробитие игнорирует доп. 15% защиты",
	"bloom_defender": "Когда дух памяти владельца атакует, крит. урон владельца и духа памяти повышается на 30% на 2 хода"
}

# Доступные основные характеристики по слотам
const MAIN_STATS_BY_SLOT := {
	"head": ["flat_hp"],
	"hands": ["flat_atk"],
	"body": ["hp_pct", "atk_pct", "def_pct", "ehr", "heal", "crit_dmg", "crit_rate"],
	"feet": ["hp_pct", "atk_pct", "def_pct", "speed"],
	"sphere": ["hp_pct", "atk_pct", "def_pct", "phys_dmg", "fire_dmg", "ice_dmg", "lightning_dmg", "wind_dmg", "quantum_dmg", "imaginary_dmg"],
	"rope": ["hp_pct", "atk_pct", "def_pct", "break_effect", "err"]
}

# Все доступные сабстаты (12 сабстатов)
const ALL_SUBSTATS := [
	"flat_hp", "flat_atk", "flat_def",
	"hp_pct", "atk_pct", "def_pct",
	"speed", "crit_rate", "crit_dmg",
	"ehr", "eff_res", "break_effect"
]

# Веса вероятности выпадения сабстатов (из официальной статистики распределения HSR)
const SUBSTAT_WEIGHTS := {
	"flat_hp": 978,
	"flat_atk": 1002,
	"flat_def": 1000,
	"hp_pct": 993,
	"atk_pct": 1028,
	"def_pct": 1007,
	"speed": 435,
	"crit_rate": 660,
	"crit_dmg": 633,
	"ehr": 821,
	"eff_res": 810,
	"break_effect": 830
}

# Возможные значения саброллов: [Low roll, Mid roll, High roll]
# 5★ заданы строго по таблице HSR:
#   Low = 0.8 * High, Mid = 0.9 * High, High = 1.0 * High
# 4★ = 0.8x от 5★, 3★ = 0.6x от 5★
const SUBSTAT_ROLL_TIERS := {
	"flat_hp": {
		5: [33.87, 38.104, 42.338],
		4: [27.096, 30.483, 33.87],
		3: [20.322, 22.862, 25.403]
	},
	"flat_atk": {
		5: [16.935, 19.052, 21.169],
		4: [13.548, 15.242, 16.935],
		3: [10.161, 11.431, 12.701]
	},
	"flat_def": {
		5: [16.935, 19.052, 21.169],
		4: [13.548, 15.242, 16.935],
		3: [10.161, 11.431, 12.701]
	},
	"hp_pct": {
		5: [0.03456, 0.03888, 0.0432],
		4: [0.02765, 0.03110, 0.03456],
		3: [0.02074, 0.02333, 0.02592]
	},
	"atk_pct": {
		5: [0.03456, 0.03888, 0.0432],
		4: [0.02765, 0.03110, 0.03456],
		3: [0.02074, 0.02333, 0.02592]
	},
	"def_pct": {
		5: [0.0432, 0.0486, 0.0540],
		4: [0.03456, 0.03888, 0.0432],
		3: [0.02592, 0.02916, 0.0324]
	},
	"speed": {
		5: [2.0, 2.3, 2.6],
		4: [1.6, 1.8, 2.0],
		3: [1.2, 1.4, 1.6]
	},
	"crit_rate": {
		5: [0.02592, 0.02916, 0.0324],
		4: [0.02074, 0.02333, 0.02592],
		3: [0.01555, 0.01750, 0.01944]
	},
	"crit_dmg": {
		5: [0.05184, 0.05832, 0.0648],
		4: [0.04147, 0.04666, 0.05184],
		3: [0.03110, 0.03499, 0.03888]
	},
	"ehr": {
		5: [0.03456, 0.03888, 0.0432],
		4: [0.02765, 0.03110, 0.03456],
		3: [0.02074, 0.02333, 0.02592]
	},
	"eff_res": {
		5: [0.03456, 0.03888, 0.0432],
		4: [0.02765, 0.03110, 0.03456],
		3: [0.02074, 0.02333, 0.02592]
	},
	"break_effect": {
		5: [0.05184, 0.05832, 0.0648],
		4: [0.04147, 0.04666, 0.05184],
		3: [0.03110, 0.03499, 0.03888]
	}
}

# Таблицы значений основных статов: [Базовое (ур. 0), Максимальное] для 3★, 4★, 5★
const MAIN_STAT_VALUES := {
	"flat_hp": {3: [50.0, 260.0], 4: [80.0, 440.0], 5: [112.0, 705.0]},
	"flat_atk": {3: [25.0, 130.0], 4: [40.0, 220.0], 5: [56.0, 352.0]},
	"hp_pct": {3: [0.041, 0.259], 4: [0.055, 0.345], 5: [0.069, 0.432]},
	"atk_pct": {3: [0.041, 0.259], 4: [0.055, 0.345], 5: [0.069, 0.432]},
	"def_pct": {3: [0.051, 0.324], 4: [0.069, 0.432], 5: [0.086, 0.540]},
	"ehr": {3: [0.041, 0.259], 4: [0.055, 0.345], 5: [0.069, 0.432]},
	"heal": {3: [0.033, 0.207], 4: [0.044, 0.276], 5: [0.055, 0.345]},
	"crit_rate": {3: [0.031, 0.194], 4: [0.041, 0.259], 5: [0.051, 0.324]},
	"crit_dmg": {3: [0.062, 0.388], 4: [0.082, 0.518], 5: [0.103, 0.648]},
	"speed": {3: [2.0, 15.0], 4: [3.0, 20.0], 5: [4.0, 25.0]},
	"break_effect": {3: [0.062, 0.388], 4: [0.082, 0.518], 5: [0.103, 0.648]},
	"err": {3: [0.018, 0.116], 4: [0.025, 0.155], 5: [0.031, 0.194]},
	"phys_dmg": {3: [0.037, 0.233], 4: [0.049, 0.311], 5: [0.062, 0.388]},
	"fire_dmg": {3: [0.037, 0.233], 4: [0.049, 0.311], 5: [0.062, 0.388]},
	"ice_dmg": {3: [0.037, 0.233], 4: [0.049, 0.311], 5: [0.062, 0.388]},
	"lightning_dmg": {3: [0.037, 0.233], 4: [0.049, 0.311], 5: [0.062, 0.388]},
	"wind_dmg": {3: [0.037, 0.233], 4: [0.049, 0.311], 5: [0.062, 0.388]},
	"quantum_dmg": {3: [0.037, 0.233], 4: [0.049, 0.311], 5: [0.062, 0.388]},
	"imaginary_dmg": {3: [0.037, 0.233], 4: [0.049, 0.311], 5: [0.062, 0.388]}
}

# Шаги прокачки/ролла сабстатов по умолчанию (средний ролл Mid)
const SUBSTAT_STEP_VALUES := {
	"flat_hp": {3: 22.86, 4: 30.48, 5: 38.104},
	"flat_atk": {3: 11.43, 4: 15.24, 5: 19.052},
	"flat_def": {3: 11.43, 4: 15.24, 5: 19.052},
	"hp_pct": {3: 0.0233, 4: 0.0311, 5: 0.03888},
	"atk_pct": {3: 0.0233, 4: 0.0311, 5: 0.03888},
	"def_pct": {3: 0.0292, 4: 0.0389, 5: 0.0486},
	"speed": {3: 1.4, 4: 1.8, 5: 2.3},
	"crit_rate": {3: 0.0175, 4: 0.0233, 5: 0.02916},
	"crit_dmg": {3: 0.0350, 4: 0.0467, 5: 0.05832},
	"ehr": {3: 0.0233, 4: 0.0311, 5: 0.03888},
	"eff_res": {3: 0.0233, 4: 0.0311, 5: 0.03888},
	"break_effect": {3: 0.0350, 4: 0.0467, 5: 0.05832}
}

# Максимальный уровень реликвии по редкости
const MAX_LEVELS := {
	3: 9,
	4: 12,
	5: 15
}

# Опыт для каждого уровня (от уровня L-1 к L)
const EXP_PER_LEVEL: Array[int] = [
	0,    # ур. 0
	300,  # ур. 1
	400,  # ур. 2
	550,  # ур. 3
	750,  # ур. 4
	1000, # ур. 5
	1300, # ур. 6
	1700, # ур. 7
	2200, # ур. 8
	2800, # ур. 9
	3500, # ур. 10
	4300, # ур. 11
	5200, # ур. 12
	6300, # ур. 13
	7600, # ур. 14
	9000  # ур. 15
]

# Базовый опыт при скармливании
const FEED_BASE_EXP := {
	3: 500,
	4: 1000,
	5: 1500
}

# Опыт за один Осколок реликвии
const SHARD_EXP_VALUE: int = 100

# Данжи пещерных реликвий (7 штук)
const CAVERN_DUNGEONS := [
	{
		"id": "dungeon_academy",
		"name": "Академия",
		"icon": "🏛",
		"sets": ["symbiosis", "chaos"],
		"desc": "Жертва долгого симбиоза и Истинный родоначальник хаоса"
	},
	{
		"id": "dungeon_hq",
		"name": "Штаб",
		"icon": "🏢",
		"sets": ["mortal_world", "lava_fighter"],
		"desc": "Отпор бренного мира и Боец огня и лавы"
	},
	{
		"id": "dungeon_kitchens",
		"name": "Район «TheКухни»",
		"icon": "🍳",
		"sets": ["light_gift", "hope_beam"],
		"desc": "Принявший дар света и Дающий луч надежды путник"
	},
	{
		"id": "dungeon_dam",
		"name": "Дмитриевская дамба",
		"icon": "🌊",
		"sets": ["rapid_response", "biology_doctor"],
		"desc": "Отряд быстрого реагирования и Доктор биологических наук"
	},
	{
		"id": "dungeon_dawn_chaos",
		"name": "Штаб «Рассвета хаоса»",
		"icon": "⚔",
		"sets": ["dying_planet", "lost_self"],
		"desc": "Оборона умирающей планеты и Потерянное в вечности «Я»"
	},
	{
		"id": "dungeon_as_house",
		"name": "Дом А.С.",
		"icon": "🏠",
		"sets": ["galilean", "silhouette"],
		"desc": "Галилеянин изолированного мира и Прячущийся во тьме силуэт"
	},
	{
		"id": "dungeon_slums_apt",
		"name": "Квартира посреди Трущоб",
		"icon": "🏚",
		"sets": ["accepted_sin", "bereft_future"],
		"desc": "Принявший грех глава и Исследователь отнятого будущего"
	},
	{
		"id": "dungeon_detroit_airfield",
		"name": "Аэродром Детройта",
		"icon": "🛫",
		"sets": ["damaged_strings", "dying_stars_child"],
		"desc": "След из повреждённых строк и Дитя умирающих звёзд"
	},
	{
		"id": "dungeon_rebellion_ruins",
		"name": "Руины восстания",
		"icon": "🏛",
		"sets": ["dark_side_defector", "bloom_defender"],
		"desc": "Перебежщик тёмной стороны и Защитница цветущей земли"
	}
]

# Данжи планарных украшений (5 штук)
const PLANAR_DUNGEONS := [
	{
		"id": "planar_empyreans",
		"name": "Эмпирейцы",
		"icon": "🌌",
		"sets": ["detroit", "lost_edge"],
		"desc": "Сияющий Детройт и Лаборатория сгинувшего края"
	},
	{
		"id": "planar_slums",
		"name": "Трущобы",
		"icon": "🌆",
		"sets": ["japan_island", "krasnodar"],
		"desc": "Свободный остров Япония и Краснодар – сердце апокалипсиса"
	},
	{
		"id": "planar_detroit",
		"name": "Детройт",
		"icon": "🏙",
		"sets": ["other_side_universe", "irkutsk"],
		"desc": "Другая сторона вселенной и Погрязший в руинах Иркутск"
	},
	{
		"id": "planar_server",
		"name": "Сервер",
		"icon": "🖥",
		"sets": ["server_depths", "inverted_depths"],
		"desc": "Сервер в глубинах реальности и Потайные глубины Изнанки"
	},
	{
		"id": "planar_rebellion_hq",
		"name": "Оплот восстания",
		"icon": "🏰",
		"sets": ["risen_krasnodar", "ruins_hq"],
		"desc": "Восставший Краснодар и Замурованный под руинами штаб"
	},
	{
		"id": "planar_elysium_slums",
		"name": "Вечный Элизиум и Трущобы",
		"icon": "🏛",
		"sets": ["eternal_elysium", "haette_slums"],
		"desc": "Вечный Элизиум и Трущобы Хаэттэ-Таун"
	}
]

# --- ГЕНЕРАЦИЯ РЕЛИКВИЙ ---

static func generate_relic(set_id: String, slot: String, rarity: int) -> Dictionary:
	rarity = clampi(rarity, 3, 5)
	var uid := "relic_%d_%d" % [int(Time.get_unix_time_from_system() * 1000.0), randi() % 100000]
	
	# Выбор основного стата из разрешенных для слота
	var allowed_mains: Array = MAIN_STATS_BY_SLOT.get(slot, ["hp_pct"])
	var main_stat_id: String = String(allowed_mains[randi() % allowed_mains.size()])
	var main_stat_val: float = calculate_main_stat_value(main_stat_id, rarity, 0)
	
	# Определение стартового количества сабстатов
	var init_sub_count: int = 1
	if rarity == 5:
		init_sub_count = 4 if (randf() < 0.30) else 3
	elif rarity == 4:
		init_sub_count = 3 if (randf() < 0.20) else 2
	else:
		init_sub_count = 2 if (randf() < 0.15) else 1
		
	var substats: Array[Dictionary] = []
	var available_subs := get_available_substats(main_stat_id, [])
	
	for i in range(init_sub_count):
		if available_subs.is_empty():
			break
		var sub_id := pick_weighted_substat(available_subs)
		var picked_idx := available_subs.find(sub_id)
		if picked_idx >= 0:
			available_subs.remove_at(picked_idx)
		
		var step_val: float = roll_substat_step(sub_id, rarity)
		substats.append({
			"type": sub_id,
			"value": step_val,
			"rolls": 1
		})
		
	return {
		"uid": uid,
		"set_id": set_id,
		"slot": slot,
		"rarity": rarity,
		"level": 0,
		"exp": 0,
		"invested_exp": 0,
		"main_stat": {
			"type": main_stat_id,
			"value": main_stat_val
		},
		"substats": substats,
		"equipped_to": ""
	}

# Список доступных сабстатов, исключая основной стат и уже имеющиеся
static func get_available_substats(main_stat_id: String, current_subs: Array) -> Array[String]:
	var current_sub_ids: Array[String] = []
	for s in current_subs:
		if s is Dictionary and s.has("type"):
			current_sub_ids.append(String(s["type"]))
			
	var result: Array[String] = []
	for sub_id in ALL_SUBSTATS:
		if sub_id == main_stat_id:
			continue # Сабстат не может быть таким же как мейнстат!
		if sub_id in current_sub_ids:
			continue # Сабстаты не могут повторяться!
		result.append(sub_id)
	return result

# Взвешенный выбор сабстата на основе распределения HSR
static func pick_weighted_substat(available_subs: Array[String]) -> String:
	if available_subs.is_empty():
		return ""
	var total_weight := 0
	for sub_id in available_subs:
		total_weight += int(SUBSTAT_WEIGHTS.get(sub_id, 1000))
	if total_weight <= 0:
		return available_subs[randi() % available_subs.size()]
	
	var r := randi() % total_weight
	var cumulative := 0
	for sub_id in available_subs:
		cumulative += int(SUBSTAT_WEIGHTS.get(sub_id, 1000))
		if r < cumulative:
			return sub_id
	return available_subs[available_subs.size() - 1]

# Случайный выбор одного из трех значений ролла (Low, Mid, High)
static func roll_substat_step(sub_id: String, rarity: int) -> float:
	var tiers_by_rarity: Dictionary = SUBSTAT_ROLL_TIERS.get(sub_id, {})
	var tier_list: Array = tiers_by_rarity.get(rarity, [1.0, 1.0, 1.0])
	return float(tier_list[randi() % tier_list.size()])

# Шаг значения для сабстата в зависимости от редкости (Mid roll)
static func get_substat_step(sub_id: String, rarity: int) -> float:
	var tiers_by_rarity: Dictionary = SUBSTAT_ROLL_TIERS.get(sub_id, {})
	var tier_list: Array = tiers_by_rarity.get(rarity, [1.0, 1.0, 1.0])
	return float(tier_list[1])

# Расчет значения основного стата по редкости и уровню
static func calculate_main_stat_value(stat_id: String, rarity: int, level: int) -> float:
	var table: Dictionary = MAIN_STAT_VALUES.get(stat_id, {})
	if not table.has(rarity):
		return 1.0
	var range_arr: Array = table[rarity]
	var base_val: float = float(range_arr[0])
	var max_val: float = float(range_arr[1])
	var max_lvl: int = MAX_LEVELS.get(rarity, 15)
	var clamped_lvl := clampi(level, 0, max_lvl)
	return base_val + (max_val - base_val) * (float(clamped_lvl) / float(max_lvl))

# --- ПРОКАЧКА И РОЛЛЫ САБСТАТОВ ---

# Повышение сабстатов на уровнях 3, 6, 9, 12, 15
static func roll_substat_upgrade(relic: Dictionary) -> void:
	var rarity: int = int(relic.get("rarity", 4))
	var main_stat_id: String = String(relic.get("main_stat", {}).get("type", ""))
	var subs: Array = relic.get("substats", [])
	
	if subs.size() < 4:
		# Меньше 4 сабстатов: добавляем новый уникальный сабстат взвешенно
		var avail := get_available_substats(main_stat_id, subs)
		if not avail.is_empty():
			var new_sub_id := pick_weighted_substat(avail)
			var step_val: float = roll_substat_step(new_sub_id, rarity)
			subs.append({
				"type": new_sub_id,
				"value": step_val,
				"rolls": 1
			})
	else:
		# Ровно 4 сабстата: случайно усиливаем один из них
		var roll_idx := randi() % subs.size()
		var target_sub: Dictionary = subs[roll_idx]
		var sub_id: String = String(target_sub.get("type", ""))
		var step_val: float = roll_substat_step(sub_id, rarity)
		target_sub["value"] = float(target_sub.get("value", 0.0)) + step_val
		target_sub["rolls"] = int(target_sub.get("rolls", 1)) + 1
		
	relic["substats"] = subs

# Добавление опыта и проверка повышения уровней с роллами
static func add_exp(relic: Dictionary, exp_to_add: int) -> Dictionary:
	var rarity: int = int(relic.get("rarity", 4))
	var max_lvl: int = MAX_LEVELS.get(rarity, 15)
	var current_lvl: int = int(relic.get("level", 0))
	var current_exp: int = int(relic.get("exp", 0))
	var invested_exp: int = int(relic.get("invested_exp", 0))
	
	if current_lvl >= max_lvl:
		var excess_already: int = exp_to_add
		var shards_already: int = int(ceil(float(excess_already) / float(SHARD_EXP_VALUE))) if excess_already > 0 else 0
		return {
			"levels_gained": 0,
			"rolls_triggered": 0,
			"excess_exp": excess_already,
			"shards_refunded": shards_already
		}
		
	current_exp += exp_to_add
	invested_exp += exp_to_add
	
	var initial_level := current_lvl
	var rolls_triggered := 0
	
	while current_lvl < max_lvl:
		var needed_exp: int = EXP_PER_LEVEL[current_lvl + 1]
		if current_exp >= needed_exp:
			current_exp -= needed_exp
			current_lvl += 1
			
			# Проверка порогов ролла сабстатов (3, 6, 9, 12, 15)
			if current_lvl in [3, 6, 9, 12, 15]:
				roll_substat_upgrade(relic)
				rolls_triggered += 1
		else:
			break
			
	var excess_exp: int = 0
	var shards_refunded: int = 0
	if current_lvl >= max_lvl:
		excess_exp = current_exp
		invested_exp -= excess_exp # Не считаем возвращенный опыт как инвестированный
		current_exp = 0 # Срезаем лишний опыт на капе
		if excess_exp > 0:
			shards_refunded = int(ceil(float(excess_exp) / float(SHARD_EXP_VALUE)))
		
	relic["level"] = current_lvl
	relic["exp"] = current_exp
	relic["invested_exp"] = invested_exp
	
	# Обновляем значение основного стата
	var main_stat_dict: Dictionary = relic.get("main_stat", {})
	var main_stat_id: String = String(main_stat_dict.get("type", ""))
	main_stat_dict["value"] = calculate_main_stat_value(main_stat_id, rarity, current_lvl)
	relic["main_stat"] = main_stat_dict
	
	return {
		"levels_gained": current_lvl - initial_level,
		"rolls_triggered": rolls_triggered,
		"excess_exp": excess_exp,
		"shards_refunded": shards_refunded
	}

# Опыт, который дает реликвия при скармливании
static func get_relic_feed_exp(relic: Dictionary) -> int:
	var rarity: int = int(relic.get("rarity", 3))
	var base_exp: int = int(FEED_BASE_EXP.get(rarity, 500))
	var invested: int = int(relic.get("invested_exp", 0))
	return base_exp + int(float(invested) * 0.80)

# --- ГЕНЕРАЦИЯ ДРОПА В ДАНЖАХ ---

static func generate_dungeon_drops(dungeon_id: String, player_level: int) -> Array[Dictionary]:
	var dungeon_def: Dictionary = {}
	for d in CAVERN_DUNGEONS:
		if d.id == dungeon_id:
			dungeon_def = d
			break
	if dungeon_def.is_empty():
		for d in PLANAR_DUNGEONS:
			if d.id == dungeon_id:
				dungeon_def = d
				break
				
	if dungeon_def.is_empty():
		return []
		
	var is_cavern := dungeon_id.begins_with("dungeon_")
	var possible_slots: Array = CAVERN_SLOTS if is_cavern else PLANAR_SLOTS
	var sets: Array = dungeon_def.get("sets", [])
	
	var drops: Array[Dictionary] = []
	
	# Дроп по правилам ТЗ (удвоенные в 2 раза награды):
	# - до 15 уровня: только 4★ (и 3★) реликвии (6 шт. 4★, 10 шт. 3★)
	# - с 15 уровня: 8 шт. 4★ реликвий, остальные 3★ (8 шт. 4★, 8 шт. 3★)
	# - с 25 уровня: 4 шт. 5★ реликвий, 8 шт. 4★ реликвий, остальные 3★ (4 шт. 5★, 8 шт. 4★, 6 шт. 3★)
	var count_5star := 0
	var count_4star := 0
	var count_3star := 0
	
	if player_level < 15:
		count_5star = 0
		count_4star = 6
		count_3star = 10
	elif player_level < 25:
		count_5star = 0
		count_4star = 8
		count_3star = 8
	else:
		count_5star = 4
		count_4star = 8
		count_3star = 6
		
	# Генерируем 5★
	for i in count_5star:
		var picked_set: String = sets[randi() % sets.size()]
		var picked_slot: String = possible_slots[randi() % possible_slots.size()]
		drops.append(generate_relic(picked_set, picked_slot, 5))
		
	# Генерируем 4★
	for i in count_4star:
		var picked_set: String = sets[randi() % sets.size()]
		var picked_slot: String = possible_slots[randi() % possible_slots.size()]
		drops.append(generate_relic(picked_set, picked_slot, 4))
		
	# Генерируем 3★
	for i in count_3star:
		var picked_set: String = sets[randi() % sets.size()]
		var picked_slot: String = possible_slots[randi() % possible_slots.size()]
		drops.append(generate_relic(picked_set, picked_slot, 3))
		
	return drops

# --- ВСПОМОГАТЕЛЬНЫЕ ФУНКЦИИ ФОРМАТИРОВАНИЯ ---

static func get_slot_name(slot: String) -> String:
	return SLOTS.get(slot, slot)

static func get_slot_icon(slot: String) -> String:
	match slot:
		"head": return "👑"
		"hands": return "🧤"
		"body": return "🦺"
		"feet": return "👢"
		"sphere": return "🔮"
		"rope": return "🪢"
		_: return "🛡"

static func get_set_name(set_id: String) -> String:
	return SET_NAMES.get(set_id, set_id)

static func get_set_desc(set_id: String) -> String:
	return SET_DESCRIPTIONS.get(set_id, "")

static func get_set_2pc_desc(set_id: String) -> String:
	return SET_2PC_DESCRIPTIONS.get(set_id, "")

static func get_set_4pc_desc(set_id: String) -> String:
	return SET_4PC_DESCRIPTIONS.get(set_id, "")

static func format_stat_name(stat_id: String) -> String:
	match stat_id:
		"flat_hp": return "ХП"
		"flat_atk": return "Сила Атаки"
		"flat_def": return "Защита"
		"hp_pct": return "ХП%"
		"atk_pct": return "Сила Атаки%"
		"def_pct": return "Защита%"
		"ehr": return "Шанс попадания эффектов"
		"eff_res": return "Сопротивление эффектам"
		"heal": return "Исходящее исцеление"
		"crit_rate": return "Крит. шанс"
		"crit_dmg": return "Крит. урон"
		"speed": return "Скорость"
		"break_effect": return "Эффект пробития"
		"err": return "Восст. энергии"
		"phys_dmg": return "Физ. урон"
		"fire_dmg": return "Огненный урон"
		"ice_dmg": return "Ледяной урон"
		"lightning_dmg": return "Электро урон"
		"wind_dmg": return "Ветряной урон"
		"quantum_dmg": return "Квантовый урон"
		"imaginary_dmg": return "Мнимый урон"
		_: return stat_id

static func format_stat_value(stat_id: String, val: float) -> String:
	match stat_id:
		"flat_hp", "flat_atk", "flat_def":
			return "+%d" % int(round(val))
		"speed":
			return "+%.1f" % val if (absf(val - round(val)) > 0.01) else "+%d" % int(round(val))
		_:
			return "+%.1f%%" % (val * 100.0)

static func get_rarity_color(rarity: int) -> Color:
	match rarity:
		5: return Color(1.0, 0.80, 0.20) # Золотой
		4: return Color(0.75, 0.40, 0.95) # Фиолетовый
		3: return Color(0.30, 0.65, 1.00) # Синий
		_: return Color.WHITE

static func get_dungeon_info(dungeon_id: String) -> Dictionary:
	match dungeon_id:
		"dungeon_academy":
			return {
				"name": "Академия",
				"icon": "🏛",
				"anomaly": "«Симбиоз Нуля и Хаоса»: Ледяной и Квантовый урон +30%, урон по замороженным и пробитым целям +40%!",
				"enemies": "Элитный Страж, Солдат Пустоты x2",
				"rewards": "Жертва долгого симбиоза, Истинный родоначальник хаоса"
			}
		"dungeon_hq":
			return {
				"name": "Штаб",
				"icon": "🏢",
				"anomaly": "«Лавовый отпор»: Огненный и Физ. урон +30%, пробитие уязвимости накладывает Горение (100% СА) на 2 хода!",
				"enemies": "Бронированный Рыцарь, Солдат Пустоты x2",
				"rewards": "Отпор бренного мира, Боец огня и лавы"
			}
		"dungeon_kitchens":
			return {
				"name": "Район «TheКухни»",
				"icon": "🍳",
				"anomaly": "«Световой резонанс»: Электро и Мнимый урон +30%, Навыки лечат 12% макс. ХП и дают +20% СА на 1 ход!",
				"enemies": "Элитный Страж, Заражённый x2",
				"rewards": "Принявший дар света, Дающий луч надежды путник"
			}
		"dungeon_dam":
			return {
				"name": "Дмитриевская дамба",
				"icon": "🌊",
				"anomaly": "«Стремительный поток»: Ветер +30% урона, Ульты продвигают ход на 30%, лечение дает +20% урона на 2 хода!",
				"enemies": "Элитный Страж, Заражённый",
				"rewards": "Отряд быстрого реагирования, Доктор биологических наук"
			}
		"dungeon_dawn_chaos":
			return {
				"name": "Штаб «Рассвета хаоса»",
				"icon": "⚔",
				"anomaly": "«Эгида и Тлен»: Персонажи под щитами получают +30% СА, каждый DoT на враге снижает защиту на 5% (до 30%)!",
				"enemies": "Бронированный Рыцарь, Заражённый x2",
				"rewards": "Оборона умирающей планеты, Потерянное в вечности «Я»"
			}
		"dungeon_as_house":
			return {
				"name": "Дом А.С.",
				"icon": "🏠",
				"anomaly": "«Театр Силуэтов»: Урон бонус-атак +50%, Крит. урон отряда +25%!",
				"enemies": "Элитный Страж, Солдат Пустоты x2",
				"rewards": "Галилеянин изолированного мира, Прячущийся во тьме силуэт"
			}
		"dungeon_slums_apt":
			return {
				"name": "Квартира посреди Трущоб",
				"icon": "🏚",
				"anomaly": "«Принятие Греха»: Смена ХП союзника (потеря от ударов/самоповреждения Мусиенко или лечение) дает +15% КШ и +30% урона на 2 хода (до 2 стаков, суммарно +30% КШ и +60% урона)!",
				"enemies": "Бронированный Рыцарь, Заражённый x2",
				"rewards": "Принявший грех глава, Исследователь отнятого будущего"
			}
		"planar_empyreans":
			return {
				"name": "Эмпирейцы",
				"icon": "🌌",
				"anomaly": "«Скоростной резонанс»: Скорость команды +20 ед., при Скорости >= 120 урон +35%!",
				"enemies": "Повелитель Пустоты (Босс), Элитный Страж",
				"rewards": "Сияющий Детройт, Лаборатория сгинувшего края"
			}
		"planar_slums":
			return {
				"name": "Трущобы",
				"icon": "🌆",
				"anomaly": "«Сердце Апокалипсиса»: Урон Сверхспособностей и Бонус-атак +40%!",
				"enemies": "Орто Мутант (Босс), Бронированный Рыцарь",
				"rewards": "Свободный остров Япония, Краснодар – сердце апокалипсиса"
			}
		"planar_detroit":
			return {
				"name": "Детройт",
				"icon": "🏙",
				"anomaly": "«Другая сторона»: Эффект пробития +50%, поверженный враг продвигает отряд на 25% и восстанавливает 20 энергии!",
				"enemies": "Силуэт в маске (Босс), Серверный Вирус (Босс)",
				"rewards": "Другая сторона вселенной, Погрязший в руинах Иркутск"
			}
		"dungeon_detroit_airfield":
			return {
				"name": "Аэродром Детройта",
				"icon": "🛫",
				"anomaly": "«Бинарный резонанс»: Бинарный урон отряда +30%, восстановление Зеро увеличивает наносимый урон на +20%!",
				"enemies": "Серверный Вирус (Босс), Элитный Страж",
				"rewards": "След из повреждённых строк, Дитя умирающих звёзд"
			}
		"planar_server":
			return {
				"name": "Сервер",
				"icon": "🖥",
				"anomaly": "«Глубины Системы»: Скорость +15%, совпадение фракций союзников с лидером дает +25% урона!",
				"enemies": "Орто Мутант (Босс), Повелитель Пустоты (Босс)",
				"rewards": "Сервер в глубинах реальности, Потайные глубины Изнанки"
			}
		"dungeon_rebellion_ruins":
			return {
				"name": "Руины восстания",
				"icon": "🏛",
				"anomaly": "«Эхо мятежа»: Эффект пробития отряда +40%. Атаки Духов Памяти истощают стойкость на 100% эффективнее. Пробитие уязвимости и Суперпробитие восстанавливают 10 ед. энергии и продвигают действие атакующего на 15%!",
				"enemies": "Восставший (Элитный), Раб Антиматерии x2",
				"rewards": "Перебежщик тёмной стороны, Защитница цветущей земли"
			}
		"planar_rebellion_hq":
			return {
				"name": "Оплот восстания",
				"icon": "🏰",
				"anomaly": "«Оплот свободы»: Крит. урон отряда +30%. Пока на поле боя активен Дух Памяти или призванное существо, отряд игнорирует 20% защиты врагов. Пробитие уязвимости наносит дополнительно 100% базового урона пробития!",
				"enemies": "Кайл • Лидер восстания (Босс), Восставший (Элитный)",
				"rewards": "Восставший Краснодар, Замурованный под руинами штаб"
			}
		"planar_elysium_slums":
			return {
				"name": "Вечный Элизиум и Трущобы",
				"icon": "🏛",
				"sets": ["eternal_elysium", "haette_slums"],
				"anomaly": "«Благословение небес и низов»: Скорость всех союзников повышена на 10%. Исходящее исцеление отряда повышено на 20%, а когда союзники одного Пути наносят урон, их крит. урон увеличивается на 25%!",
				"enemies": "Пожиратель эха (Босс), Призрак хранителя склепа (Элита)",
				"rewards": "Вечный Элизиум, Трущобы Хаэттэ-Таун"
			}
		_:
			return {
				"name": "Подземелье",
				"icon": "⚔",
				"anomaly": "Особые условия боя",
				"enemies": "Стражи подземелья",
				"rewards": "Комплекты реликвий"
			}

# --- ПРОГРЕССИЯ РАЗБЛОКИРОВКИ СЛОТОВ И ДАНЖЕЙ ---

static func is_slot_unlocked(slot: String, level_progress: int) -> bool:
	match slot:
		"head", "hands":
			return level_progress >= 5
		"body", "feet":
			return level_progress >= 8
		"sphere", "rope":
			return level_progress >= 10
		_:
			return false

static func get_slot_unlock_level(slot: String) -> int:
	match slot:
		"head", "hands": return 5
		"body", "feet": return 8
		"sphere", "rope": return 10
		_: return 5

static func is_dungeon_unlocked(dungeon_id: String, level_progress: int) -> bool:
	if dungeon_id == "dungeon_academy" or dungeon_id == "academy":
		return level_progress >= 5
	elif dungeon_id.begins_with("dungeon_") or dungeon_id in ["hq", "kitchens", "dam", "slums_apt", "cemetery", "snow_ruins"]:
		return level_progress >= 8
	elif dungeon_id.begins_with("planar_") or dungeon_id in ["detroit", "station", "garden"]:
		return level_progress >= 10
	return false

static func get_dungeon_unlock_level(dungeon_id: String) -> int:
	if dungeon_id == "dungeon_academy" or dungeon_id == "academy":
		return 5
	elif dungeon_id.begins_with("dungeon_") or dungeon_id in ["hq", "kitchens", "dam", "slums_apt", "cemetery", "snow_ruins"]:
		return 8
	elif dungeon_id.begins_with("planar_") or dungeon_id in ["detroit", "station", "garden"]:
		return 10
	return 5

# --- УНИЧТОЖЕНИЕ (РАЗБОР) РЕЛИКВИЙ НА ОСКОЛКИ ---

static func calculate_dismantle_shards(relic: Dictionary) -> int:
	var base_exp: int = get_relic_feed_exp(relic)
	return maxi(1, ceili(float(base_exp) / float(SHARD_EXP_VALUE)))

static func dismantle_relic(uid: String) -> int:
	var r := TeamConfig.get_relic(uid)
	if r.is_empty():
		return 0
	if not String(r.get("equipped_to", "")).is_empty():
		return 0 # Надетые реликвии нельзя уничтожать
	var shards := calculate_dismantle_shards(r)
	TeamConfig.remove_relic(uid)
	TeamConfig.add_relic_shards(shards)
	TeamConfig.save_game()
	return shards

# --- ГАРАНТИРОВАННЫЙ НАБОР ДЛЯ ОБУЧЕНИЯ (ВИКА) ---

static func generate_tutorial_drops() -> Array[Dictionary]:
	var drops: Array[Dictionary] = []

	# 1. 4★ Голова сета «chaos» (Истинный родоначальник хаоса)
	var head := generate_relic("chaos", "head", 4)
	head["main_stat"] = {"type": "flat_hp", "value": calculate_main_stat_value("flat_hp", 4, 0)}
	head["substats"] = [
		{"type": "crit_rate", "value": 0.024, "rolls": 1},
		{"type": "crit_dmg", "value": 0.048, "rolls": 1},
		{"type": "hp_pct", "value": 0.034, "rolls": 1}
	]
	drops.append(head)

	# 2. 4★ Руки сета «chaos» (Истинный родоначальник хаоса)
	var hands := generate_relic("chaos", "hands", 4)
	hands["main_stat"] = {"type": "flat_atk", "value": calculate_main_stat_value("flat_atk", 4, 0)}
	hands["substats"] = [
		{"type": "crit_rate", "value": 0.024, "rolls": 1},
		{"type": "atk_pct", "value": 0.034, "rolls": 1},
		{"type": "hp_pct", "value": 0.034, "rolls": 1}
	]
	drops.append(hands)

	# 3. Дополнительные 3★ реликвии на корм и разбор
	for i in range(4):
		var f_slot = ["head", "hands"][i % 2]
		var f_relic = generate_relic("symbiosis", f_slot, 3)
		drops.append(f_relic)

	return drops

## Извлекает количество надетых частей каждого сета из словаря реликвий
static func get_set_counts_from_equipped(equipped: Dictionary) -> Dictionary:
	var set_counts: Dictionary = {}
	if equipped.is_empty():
		return set_counts

	# 1. Пещерные слоты
	for c_s in CAVERN_SLOTS:
		if equipped.has(c_s):
			var r = equipped[c_s]
			var s_id: String = ""
			if r is Dictionary:
				s_id = String(r.get("set_id", ""))
			elif r is String or r is StringName:
				s_id = String(r)
			if not s_id.is_empty():
				set_counts[s_id] = int(set_counts.get(s_id, 0)) + 1

	# 2. Планарные слоты (sphere и rope)
	if equipped.has("sphere") and equipped.has("rope"):
		var sph_r = equipped["sphere"]
		var rope_r = equipped["rope"]
		var sph_s: String = String(sph_r.get("set_id", "")) if sph_r is Dictionary else String(sph_r)
		var rope_s: String = String(rope_r.get("set_id", "")) if rope_r is Dictionary else String(rope_r)
		if not sph_s.is_empty() and sph_s == rope_s:
			set_counts[sph_s] = int(set_counts.get(sph_s, 0)) + 2

	# 3. Поддержка пресетных ключей cavern_set_1, cavern_set_2, planar_set
	if equipped.has("planar_set"):
		var p_id: String = String(equipped["planar_set"])
		if not p_id.is_empty() and not set_counts.has(p_id):
			set_counts[p_id] = 2

	if equipped.has("cavern_set_1"):
		var s1 := String(equipped["cavern_set_1"])
		var s2 := String(equipped.get("cavern_set_2", ""))
		var r_type: int = int(equipped.get("type", 0))
		if r_type == 1 and not s1.is_empty():
			set_counts[s1] = 4
		elif r_type == 2:
			if not s1.is_empty(): set_counts[s1] = int(set_counts.get(s1, 0)) + 2
			if not s2.is_empty(): set_counts[s2] = int(set_counts.get(s2, 0)) + 2
		elif not s1.is_empty() and not set_counts.has(s1):
			set_counts[s1] = 2

	return set_counts

## Рассчитывает и добавляет бонусы комплектов (2 части, 4 части, планарные) к характеристикам total_stats
static func apply_set_bonuses_to_stats(set_counts: Dictionary, total_stats: Dictionary, base_spd: float = 100.0) -> Array[String]:
	var active_set_descs: Array[String] = []
	for set_id in set_counts:
		var cnt: int = int(set_counts[set_id])
		if cnt >= 2:
			match set_id:
				"lost_self":
					total_stats["atk_pct"] = float(total_stats.get("atk_pct", 0.0)) + 0.15
					active_set_descs.append("[2ч] Потерянное в вечности «Я» (+15% СА)")
				"dying_planet":
					total_stats["def_pct"] = float(total_stats.get("def_pct", 0.0)) + 0.15
					active_set_descs.append("[2ч] Оборона умирающей планеты (+15% ЗАЩ)")
				"biology_doctor":
					total_stats["heal"] = float(total_stats.get("heal", 0.0)) + 0.10
					active_set_descs.append("[2ч] Доктор биологических наук (+10% Исцеление)")
				"galilean":
					active_set_descs.append("[2ч] Галилеянин изолированного мира (+20% Урон Бонус-атак)")
				"silhouette":
					total_stats["crit_dmg"] = float(total_stats.get("crit_dmg", 0.0)) + 0.16
					active_set_descs.append("[2ч] Прячущийся во тьме силуэт (+16% КУ)")
				"accepted_sin":
					total_stats["hp_pct"] = float(total_stats.get("hp_pct", 0.0)) + 0.12
					active_set_descs.append("[2ч] Принявший грех глава (+12% Макс. ХП)")
				"bereft_future":
					total_stats["speed"] = float(total_stats.get("speed", 0.0)) + (base_spd * 0.06)
					active_set_descs.append("[2ч] Исследователь отнятого будущего (+6% СКОР)")
				"damaged_strings":
					active_set_descs.append("[2ч] След из повреждённых строк (+15% Бинарный урон)")
				"symbiosis":
					active_set_descs.append("[2ч] Жертва долгого симбиоза (+10% Ледяной урон)")
				"chaos":
					active_set_descs.append("[2ч] Истинный родоначальник хаоса (+10% Квантовый урон)")
				"mortal_world":
					active_set_descs.append("[2ч] Отпор бренного мира (+10% Физ. урон)")
				"lava_fighter":
					active_set_descs.append("[2ч] Боец огня и лавы (+10% Огненный урон)")
				"light_gift":
					active_set_descs.append("[2ч] Принявший дар света (+10% Электро урон)")
				"hope_beam":
					active_set_descs.append("[2ч] Дающий луч надежды путник (+10% Мнимый урон)")
				"rapid_response":
					active_set_descs.append("[2ч] Отряд быстрого реагирования (+10% Ветряной урон)")
				"dying_stars_child":
					total_stats["crit_rate"] = float(total_stats.get("crit_rate", 0.0)) + 0.08
					active_set_descs.append("[2ч] Дитя умирающих звёзд (+8% КШ)")
				"dark_side_defector":
					total_stats["break_effect"] = float(total_stats.get("break_effect", 0.0)) + 0.16
					active_set_descs.append("[2ч] Перебежчик тёмной стороны (+16% ЭП)")
				"bloom_defender":
					total_stats["atk_pct"] = float(total_stats.get("atk_pct", 0.0)) + 0.12
					active_set_descs.append("[2ч] Защитница цветущей земли (+12% СА)")
				# Планарные сеты
				"detroit":
					total_stats["atk_pct"] = float(total_stats.get("atk_pct", 0.0)) + 0.12
					active_set_descs.append("[2ч] Сияющий Детройт (+12% СА)")
				"lost_edge":
					total_stats["hp_pct"] = float(total_stats.get("hp_pct", 0.0)) + 0.12
					active_set_descs.append("[2ч] Лаборатория сгинувшего края (+12% ХП)")
				"japan_island":
					total_stats["def_pct"] = float(total_stats.get("def_pct", 0.0)) + 0.15
					active_set_descs.append("[2ч] Свободный остров Япония (+15% ЗАЩ)")
				"krasnodar":
					total_stats["crit_rate"] = float(total_stats.get("crit_rate", 0.0)) + 0.08
					active_set_descs.append("[2ч] Краснодар – сердце апокалипсиса (+8% КШ)")
				"other_side_universe":
					total_stats["crit_rate"] = float(total_stats.get("crit_rate", 0.0)) + 0.12
					active_set_descs.append("[2ч] Другая сторона вселенной (+12% КШ)")
				"irkutsk":
					active_set_descs.append("[2ч] Погрязший в руинах Иркутск (+5-25% Бонус-атаки, +25% КУ)")
				"server_depths":
					total_stats["speed"] = float(total_stats.get("speed", 0.0)) + (base_spd * 0.06)
					active_set_descs.append("[2ч] Сервер в глубинах реальности (+6% СКОР)")
				"inverted_depths":
					total_stats["atk_pct"] = float(total_stats.get("atk_pct", 0.0)) + 0.12
					active_set_descs.append("[2ч] Потайные глубины Изнанки (+12% СА)")
				"risen_krasnodar":
					total_stats["crit_dmg"] = float(total_stats.get("crit_dmg", 0.0)) + 0.16
					active_set_descs.append("[2ч] Восставший Краснодар (+16% КУ)")
				"ruins_hq":
					total_stats["break_effect"] = float(total_stats.get("break_effect", 0.0)) + 0.16
					active_set_descs.append("[2ч] Замурованный под руинами штаб (+16% ЭП)")
				"eternal_elysium":
					total_stats["speed"] = float(total_stats.get("speed", 0.0)) + (base_spd * 0.06)
					active_set_descs.append("[2ч] Вечный Элизиум (+6% СКОР)")
				"haette_slums":
					total_stats["atk_pct"] = float(total_stats.get("atk_pct", 0.0)) + 0.12
					active_set_descs.append("[2ч] Трущобы Хаэттэ-Таун (+12% СА)")

		if cnt >= 4:
			match set_id:
				"galilean":
					active_set_descs.append("[4ч] Галилеянин изолированного мира (+6% СА за стаки бонус-атак)")
				"symbiosis":
					total_stats["ehr"] = float(total_stats.get("ehr", 0.0)) + 0.12
					active_set_descs.append("[4ч] Жертва долгого симбиоза (+12% ШПЭ и +15% урона)")
				"chaos":
					active_set_descs.append("[4ч] Истинный родоначальник хаоса (Игнор 10-20% ЗАЩ)")
				"mortal_world":
					active_set_descs.append("[4ч] Отпор бренного мира (+15% эфф. пробития и +25% СА)")
				"lava_fighter":
					active_set_descs.append("[4ч] Боец огня и лавы (+12% КШ и +12% огненного урона после ульты)")
				"light_gift":
					active_set_descs.append("[4ч] Принявший дар света (+20% СА при использовании Навыка)")
				"hope_beam":
					active_set_descs.append("[4ч] Дающий луч надежды путник (+10% КШ по врагам с дебаффами)")
				"rapid_response":
					active_set_descs.append("[4ч] Отряд быстрого реагирования (+25% продвижение после ульты)")
				"biology_doctor":
					active_set_descs.append("[4ч] Доктор биологических наук (+1 очко навыков в начале боя)")
				"dying_planet":
					active_set_descs.append("[4ч] Оборона умирающей планеты (+20% прочности щитов)")
				"lost_self":
					total_stats["speed"] = float(total_stats.get("speed", 0.0)) + (base_spd * 0.06)
					active_set_descs.append("[4ч] Потерянное в вечности «Я» (За каждый имеющийся у противника эффект с периодическим уроном (до макс. 3) при нанесении урона владелец игнорирует 6% от защиты этого противника.)")
				"silhouette":
					active_set_descs.append("[4ч] Прячущийся во тьме силуэт (После того, как владелец получает атаку, его сила атаки повышается на 5% (суммируется до 5 раз). Если владелец Казнит противника, он получает 20 единиц скорости на 2 хода.)")
				"accepted_sin":
					active_set_descs.append("[4ч] Принявший грех глава (+8-16% КШ при изменении ХП)")
				"bereft_future":
					active_set_descs.append("[4ч] Исследователь отнятого будущего (+12% СКР союзникам после Сверхспособности)")
				"damaged_strings":
					active_set_descs.append("[4ч] След из повреждённых строк (Игнор 20% ЗАЩ бинарным уроном)")
				"dying_stars_child":
					active_set_descs.append("[4ч] Дитя умирающих звёзд (+5 Зеро, +15% урона)")
				"dark_side_defector":
					active_set_descs.append("[4ч] Перебежчик тёмной стороны (Игнор 10-15% ЗАЩ пробитием)")
				"bloom_defender":
					active_set_descs.append("[4ч] Защитница цветущей земли (+30% КУ при атаке Духа Памяти)")

	# Проверяем условные эффекты планарных сетов при выполнении порогов характеристик
	for set_id in set_counts:
		var cnt: int = int(set_counts[set_id])
		if cnt >= 2:
			match set_id:
				"detroit":
					if (base_spd + float(total_stats.get("speed", 0.0))) >= 120.0:
						total_stats["atk_pct"] = float(total_stats.get("atk_pct", 0.0)) + 0.12
				"japan_island":
					if float(total_stats.get("ehr", 0.0)) >= 0.50:
						total_stats["def_pct"] = float(total_stats.get("def_pct", 0.0)) + 0.15
				"ruins_hq":
					if (base_spd + float(total_stats.get("speed", 0.0))) >= 145.0:
						total_stats["break_effect"] = float(total_stats.get("break_effect", 0.0)) + 0.20

	return active_set_descs
