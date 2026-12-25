class_name CharacterRegistry
extends RefCounted

const SkinRegistry = preload("res://scripts/data/skin_registry.gd")

static func get_available_characters() -> Array[Dictionary]:
	return [
		{
			"id": "vika",
			"name": "Вика",
			"element": CombatConstants.Element.QUANTUM,
			"path": CombatConstants.Path.DESTRUCTION,
			"rarity": 3,
			"description": "Первый бесплатный персонаж Разрушения (Квантовый). Боец со скейлингом урона от своего макс. ХП, легкая для новичков.",
		},
		{
			"id": "marina",
			"name": "Марина",
			"element": CombatConstants.Element.ICE,
			"path": CombatConstants.Path.ERUDITION,
			"rarity": 5,
			"description": "АоЕ ДД ледяного элемента. Накладывает Подавление.",
			"splash": "res://assets/characters/marina.jpg",
		},
		{
			"id": "sara",
			"name": "Сара",
			"element": CombatConstants.Element.PHYSICAL,
			"path": CombatConstants.Path.ABUNDANCE,
			"rarity": 4,
			"description": "Целитель физического элемента. Лечит союзников и накладывает «Заплатку».",
			"splash": "res://assets/characters/sara.jpg",
		},
		{
			"id": "arseniy",
			"name": "Арсений",
			"element": CombatConstants.Element.ICE,
			"path": CombatConstants.Path.HARMONY,
			"rarity": 4,
			"description": "Бафер ледяного элемента. «Тёмная печать» и «Новая разработка».",
		},
		{
			"id": "pusenkov",
			"name": "Кирилл",
			"element": CombatConstants.Element.WIND,
			"path": CombatConstants.Path.HUNT,
			"rarity": 5,
			"description": "Гиперкерри ветряного урона (Охота). Наносит огромный урон по одной цели, имеет низкую живучесть и очень дорогую ульту.",
			"splash": "res://assets/characters/pusenkov.jpg",
		},
		{
			"id": "kaori",
			"name": "Каори",
			"element": CombatConstants.Element.PHYSICAL,
			"path": CombatConstants.Path.HUNT,
			"rarity": 4,
			"description": "Охотница пробития (Физический). Понижает защиту врагов, накладывает уязвимости и играет от Эффекта Пробития.",
		},
		{
			"id": "shoji",
			"name": "Сёдзи",
			"element": CombatConstants.Element.FIRE,
			"path": CombatConstants.Path.NIHILITY,
			"rarity": 5,
			"description": "Специалист по периодическому огненному урону (Небытие). Снижает защиту врагов за каждый дебафф и взрывает ДоТ эффекты.",
			"splash": "res://assets/characters/shoji.jpg",
		},
		{
			"id": "dasha",
			"name": "Даша",
			"element": CombatConstants.Element.LIGHTNING,
			"path": CombatConstants.Path.DESTRUCTION,
			"rarity": 4,
			"description": "Специалист по бонус-атакам и суперпробитию (Разрушение). Входит в «Танец кругов» и обрушивает электрические молнии.",
		},
		{
			"id": "danill",
			"name": "Данилл",
			"element": CombatConstants.Element.FIRE,
			"path": CombatConstants.Path.PRESERVATION,
			"rarity": 4,
			"description": "Первый щитовик (Сохранение). Прочность его щитов и урон базовых атак полностью зависят от его показателя Защиты.",
		},
		{
			"id": "dotseva",
			"name": "Юлия Доцева",
			"element": CombatConstants.Element.IMAGINARY,
			"path": CombatConstants.Path.ERUDITION,
			"rarity": 5,
			"description": "Гиперкерри с бонус-атаками. Бьёт по всем целям и разгоняет свой урон за счёт стаков Калибровки.",
			"splash": "res://assets/characters/dotseva.jpg",
		},
		{
			"id": "milena",
			"name": "Милена",
			"element": CombatConstants.Element.QUANTUM,
			"path": CombatConstants.Path.HARMONY,
			"rarity": 5,
			"description": "Универсальный саппорт с особой системой баффов для Обречйнных",
			"splash": "res://assets/characters/milena.jpg",
		},
		{
			"id": "naama",
			"name": "Наама",
			"element": CombatConstants.Element.WIND,
			"path": CombatConstants.Path.NIHILITY,
			"rarity": 4,
			"description": "Специалист по накоплению стаков Опьянения (Небытие). Понижает защиту и наносит сокрушительный DoT урон в связке с Сёдзи.",
		},
		{
			"id": "lenskaya",
			"name": "Ленская",
			"element": CombatConstants.Element.ICE,
			"path": CombatConstants.Path.DESTRUCTION,
			"rarity": 5,
			"description": "Дипломат Рассвета Хаоса. Невероятный керри от бонус-атак, накапливающий заряды Манипуляции при каждом совместном ударе.",
			"splash": "res://assets/characters/lenskaya.jpg",
		},
		{
			"id": "rimes",
			"name": "Раймс",
			"element": CombatConstants.Element.QUANTUM,
			"path": CombatConstants.Path.HUNT,
			"rarity": 5,
			"description": "Безжалостный палач из Рассвета Хаоса (Квантовый). Способен затянуть противника в Вечную Изоляцию и казнить его чистым уроном.",
			"splash": "res://assets/characters/rimes.jpg",
		},
		{
			"id": "isaac",
			"name": "Айзек",
			"element": CombatConstants.Element.WIND,
			"path": CombatConstants.Path.HARMONY,
			"rarity": 4,
			"description": "Гениальный теоретик из Академии (Ветряной). Саппорт-баффер, способный продвигать ходы союзников на 100%, повышать их КУ на 100% и накладывать уязвимости.",
			"splash": "res://assets/characters/isaac.jpg",
		},
		{
			"id": "keloist",
			"name": "Келойст",
			"element": CombatConstants.Element.FIRE,
			"path": CombatConstants.Path.ERUDITION,
			"rarity": 4,
			"description": "Специалист по координации союзников из Эмпирейцев (Огненный). Накладывает защитный Ортощит и проводит сокрушительные совместные атаки.",
		},
		{
			"id": "musienko",
			"name": "Мусиенко",
			"element": CombatConstants.Element.FIRE,
			"path": CombatConstants.Path.DESTRUCTION,
			"rarity": 5,
			"description": "Безумный разрушитель из Рассвета Хаоса (Огненный). Меч правосудия, черпающий свою колоссальную мощь напрямую из собственного запаса ХП.",
			"splash": "res://assets/characters/musienko.jpg",
		},
		{
			"id": "joan",
			"name": "Жоан",
			"element": CombatConstants.Element.LIGHTNING,
			"path": CombatConstants.Path.HUNT,
			"rarity": 4,
			"description": "Участник отряда Искра-гамма. Позволяет концентрировать размазанный урон на одной главной цели. Отлично работает с Эрудитами.",
		},
		{
			"id": "jeff",
			"name": "Джефф",
			"element": CombatConstants.Element.LIGHTNING,
			"path": CombatConstants.Path.ABUNDANCE,
			"rarity": 5,
			"description": "Поп-везда Трущоб. Его музыка лечит союзников, и накладывает ДоТ эффекты на врагов",
			"splash": "res://assets/characters/jeff.jpg",
		},
		{
			"id": "valramors",
			"name": "Валраморс",
			"element": CombatConstants.Element.QUANTUM,
			"path": CombatConstants.Path.NIHILITY,
			"rarity": 5,
			"description": "Силуэт, чья личность покрыта тайной. Понижает защиту противников и вносит приличный урон.",
			"splash": "res://assets/characters/valramors.jpg",
		},
		{
			"id": "joan_spirit",
			"name": "Жоан • Дух решимости",
			"element": CombatConstants.Element.IMAGINARY,
			"path": CombatConstants.Path.ERUDITION,
			"rarity": 5,
			"description": "Легендарный гипер-керри Эрудиции (Мнимый). Входит в вечную «Форму духа», раскалывает одиночных боссов на 5 копий и обрушивает лавину Мнимого урона.",
			"splash": "res://assets/characters/joan_spirit.jpg",
		},
		{
			"id": "isaac_admin",
			"name": "Айзек • Права администратора",
			"element": CombatConstants.Element.PHYSICAL,
			"path": CombatConstants.Path.DESTRUCTION,
			"rarity": 5,
			"description": "Легендарный мейн ДД Консоли (Физический). Повелитель Бинарного урона, аккумулирующий Векторы для перегрузок Таланта и сокрушительного взлома.",
			"splash": "res://assets/characters/isaac_admin.jpg",
		},
		{
			"id": "sara_admin",
			"name": "Сара • Права администратора",
			"element": CombatConstants.Element.LIGHTNING,
			"path": CombatConstants.Path.HARMONY,
			"rarity": 5,
			"description": "Легендарный саппорт Консоли (Электрический). Разворачивает Среду разработки, разгоняет Бинарный урон от своей скорости и активирует протоколы команды.",
			"splash": "res://assets/characters/sara_admin.jpg",
		},
		{
			"id": "arseniy_admin",
			"name": "Арсений • Права администратора",
			"element": CombatConstants.Element.QUANTUM,
			"path": CombatConstants.Path.NIHILITY,
			"rarity": 4,
			"description": "Дебаффер Консоли (Квантовый). Срезает защиту и повышает получаемый Бинарный урон. Перегружает систему (сброс Векторов) при достижении 150 стаков.",
		},
		{
			"id": "dasha_admin",
			"name": "Даша • Права администратора",
			"element": CombatConstants.Element.IMAGINARY,
			"path": CombatConstants.Path.PRESERVATION,
			"rarity": 4,
			"description": "Элитный щитовик Консоли (Мнимый). Масштабирует прочность щитов от Цифровых следов, обновляет их ультой и усиливает команду.",
		},
		{
			"id": "shoji_swan",
			"name": "Сёдзи • Лебединое озеро",
			"element": CombatConstants.Element.WIND,
			"path": CombatConstants.Path.NIHILITY,
			"rarity": 5,
			"description": "Легендарный дуальный адаптатор Консоли (Ветряной). На 1 позиции — сокрушительный ДД с Бинарным уроном («Вирус»), на позициях 2–4 — мощный саппорт/сап-дд («Танец»), разгоняющий скорость, не-бинарный урон команды и пробитие сопротивлений гиперкерри.",
			"splash": "res://assets/characters/shoji_swan.jpg",
		},
		{
			"id": "katarina",
			"name": "Катарина",
			"element": CombatConstants.Element.PHYSICAL,
			"path": CombatConstants.Path.NIHILITY,
			"rarity": 5,
			"description": "Элитный ДД Небытия из Эмпирейцев (Физический). Накладывает физ. уязвимость, входит в неуязвимость Навыком E и обрушивает серию ударов «Журчания крови». Играет через статус «Сломленный дух», требуя Сап-ДД в команде.",
			"splash": "res://assets/characters/katarina.jpg",
		},
		{
			"id": "dotseva_crimson_tears",
			"name": "Доцева • Багровые слёзы",
			"element": CombatConstants.Element.WIND,
			"path": CombatConstants.Path.PRESERVATION,
			"rarity": 5,
			"description": "Легендарный щитовик и дебаффер из Эмпирейцев (Ветряной). Разворачивает защитную Зону с перенаправлением урона союзников на себя, ослабляет врагов и накапливает стаки «Закрой глаза».",
			"splash": "res://assets/characters/dotseva_crimson_tears.jpg",
		},
		{
			"id": "lenskaya_antimatter",
			"name": "Ленская • Явление антиматерии",
			"element": CombatConstants.Element.QUANTUM,
			"path": CombatConstants.Path.DESTRUCTION,
			"rarity": 5,
			"description": "Легендарный мейн ДД Антиматерии (Квантовый). Использует ресур Зеро для усиления умений. Переходит в формы «Хранитель Ничто» и «Воин небытия», казнит врагов из состояния «В изнанке» и обрушивает колоссальный урон Сверхспособности.",
			"splash": "res://assets/characters/lenskaya_antimatter.jpg",
		},
		{
			"id": "velzebul",
			"name": "Вельзевул",
			"element": CombatConstants.Element.ICE,
			"path": CombatConstants.Path.HARMONY,
			"rarity": 5,
			"description": "Легендарный саппорт Антиматерии (Ледяной). Собирает Грешные сердца для разблокировки Усиленного Навыка E и Сверхспособности. Накладывает «Печать Вельзевула», разгоняет Зеро, продвигает действия союзников и наделяет команду сокрушительными критами и бонусами урона.",
			"splash": "res://assets/characters/velzebul.jpg",
		},
		{
			"id": "marina_sky_guardian",
			"name": "Марина • Хранитель небес",
			"element": CombatConstants.Element.WIND,
			"path": CombatConstants.Path.REMEMBRANCE,
			"rarity": 5,
			"description": "Первый легендарный персонаж Пути Памяти (Ветряной). Стандартный кор команд Памяти, сап-ДД и саппорт. Призывает духа памяти «Эго», разворачивает зону «Элизиум», связывает союзников узами Крит. шанса и пробуждает «Деву луны» Хранителей небес.",
			"splash": "res://assets/characters/marina_sky_guardian.jpg",
		},
		{
			"id": "lenskaya_sky_guardian",
			"name": "Ленская • Хранитель небес",
			"element": CombatConstants.Element.IMAGINARY,
			"path": CombatConstants.Path.HUNT,
			"rarity": 4,
			"description": "Охотница Мнимого урона (4★). ДД и сап-ДД в командах от пробития. Накладывает на врага статус «Враг Свечения» (1.5x эффективность стойкости, +30% урона Пробития и Суперпробития), проводит 6-ударную усиленную базовую атаку и конвертирует атаки команды по пробитым врагам в 60% урона суперпробития.",
		},
		{
			"id": "kaori_sky_guardian",
			"name": "Каори • Хранитель небес",
			"element": CombatConstants.Element.FIRE,
			"path": CombatConstants.Path.REMEMBRANCE,
			"rarity": 5,
			"splash": "res://assets/characters/kaori_sky_guardian.jpg",
			"description": "Легендарный Брейк ДД Пути Памяти (Огненный, 5★+). Призывает духа памяти «Кики», внедряет огненную уязвимость, накладывает статус «Тысячегранная призма» со срезом стойкости вне уязвимостей, накапливает заряды «Проводник света» и проводит сокрушительные совместные атаки с конвертацией урона стойкости в Суперпробитие.",
		},
		{
			"id": "pusenkov_sky_guardian",
			"name": "Пусенков • Хранитель небес",
			"element": CombatConstants.Element.LIGHTNING,
			"path": CombatConstants.Path.REMEMBRANCE,
			"rarity": 4,
			"description": "Электрический ДД Пути Памяти (4★). Призывает духа памяти «Рауни» со скоростью 0, иммунитетом к дебаффам и авто-атаками. В состоянии «Проблеск мечтаний» баффает СА всей команды и заставляет Рауни атаковать после каждого умения Пусенкова.",
		},
		{
			"id": "rimes_ascension",
			"name": "Раймс • Восхождение",
			"element": CombatConstants.Element.QUANTUM,
			"path": CombatConstants.Path.REMEMBRANCE,
			"rarity": 5,
			"description": "Легендарный Hyper-carry Пути Памяти (Квантовый, 5★ Limited). Масштабирует урон от макс. ХП, жертвует здоровьем отряда для сокрушительных совместных атак с Духом Памяти «Лапы антиматерии», накапливает заряды «Крещендо» и разворачивает зону «Разрыв» со срезом всех сопротивлений противников.",
			"splash": "res://assets/characters/rimes_ascension.jpg",
		},
		{
			"id": "sanguinia",
			"name": "Сангиния Ял",
			"element": CombatConstants.Element.FIRE,
			"path": CombatConstants.Path.HARMONY,
			"rarity": 5,
			"description": "Сап-дд и саппорт Пути Гармонии (Огненный) для команд Бонус-атак и Ленской. Накладывает статус «Особый гость», проводит совместные бонус-атаки, накапливает «Журчание волн», продвигает сильнейшего союзника и призывает существ на шкалу действий.",
			"splash": "res://assets/characters/sanguinia.jpg",
		},
		{
			"id": "dyad",
			"name": "Диада",
			"element": CombatConstants.Element.WIND,
			"path": CombatConstants.Path.REMEMBRANCE,
			"rarity": 5,
			"splash": "res://assets/characters/dyad.jpg",
			"description": "Легендарный хиллер с уроном Пути Памяти (Ветряной, 5★+). Милена: Хранитель небес и её дух памяти Катарина: Хранитель небес. Обладает высокой базовой скоростью (128), лечит отряд от своего макс. ХП, активирует состояние «Навигационный сигнал», продвигает действия духов памяти и обрушивает совместную сверхспособность из серии ударов «Любовь» и «Ненависть» по числу уровней «Наблюдателя».",
		},
		{
			"id": "sicir",
			"name": "Сицир",
			"element": CombatConstants.Element.LIGHTNING,
			"path": CombatConstants.Path.NIHILITY,
			"rarity": 5,
			"splash": "res://assets/characters/sicir.jpg",
			"description": "Легендарный Сап-ДД / ДД Пути Небытия (Электрический, 5★+) из фракции «Предвестники войны». Собирает долги при наложении ослаблений, активирует зону «Свинцовая буря», срезает силу атаки и защиту врагов, проводит сокрушительные бонус-атаки и продлевает дебаффы своей сверхспособностью.",
		},
		{
			"id": "sara_harbinger",
			"name": "Сара • Предвестница войны",
			"element": CombatConstants.Element.IMAGINARY,
			"path": CombatConstants.Path.NIHILITY,
			"rarity": 5,
			"is_five_star_plus": true,
			"splash": "res://assets/characters/sara_harbinger.jpg",
			"description": "Легендарный ДД Пути Небытия (Мнимый, 5★+) из фракции «Предвестники войны». Обрушивает град выстрелов крюком, парализует врагов статусом «Душа в пятки», накладывает «Отбросить прошлое» со взрывом DoT и бонус-атаками.",
		},
		{
			"id": "satomi",
			"name": "Сатоми",
			"element": CombatConstants.Element.LIGHTNING,
			"path": CombatConstants.Path.ERUDITION,
			"rarity": 5,
			"is_five_star_plus": true,
			"splash": "res://assets/characters/satomi.jpg",
			"description": "Легендарный ДД/Сап-ДД пробития Пути Эрудиции (Электрический, 5★+) из фракций «Антиматерия» и «Пожиратели света». Ускоряется «Жаждой разрушения», усиливает урон пробития по врагам Навыком E (0 ОН, +100% продвижения), входит в состояние «Выброс антиматерии» и обрушивает 3-ударную «Пылающую гордыню» с накоплением зарядов пробития.",
		},
		{
			"id": "jeff_light_devourer",
			"name": "Джефф • Пожиратель света",
			"element": CombatConstants.Element.PHYSICAL,
			"path": CombatConstants.Path.PRESERVATION,
			"rarity": 4,
			"description": "Сустейн и саппорт пробития Пути Сохранения (Физический, 4★) из фракций «Антиматерия» и «Пожиратели света». Выбирает союзника «Слушателем» Навыком Q, накладывает суммирующиеся щиты от СА, снимает ослабления и продвигает команду Навыком E на 40%, заряжает Талант от урона по стойкости и усиливает Пробитие/Суперпробитие всего отряда.",
		},
		{
			"id": "musienko_light_devourer",
			"name": "Мусиенко • Пожиратель света",
			"element": CombatConstants.Element.WIND,
			"path": CombatConstants.Path.DESTRUCTION,
			"rarity": 5,
			"is_five_star_plus": true,
			"splash": "res://assets/characters/musienko_light_devourer.jpg",
			"description": "Легендарный ДД пробития и Зеро Пути Разрушения (Ветряной, 5★+) из фракций «Антиматерия» и «Пожиратели света». Расходует Зеро Навыками Q и E (игнорируя отсутствие ветряной уязвимости с 70% эффективностью), конвертирует Крит. урон в Эффект пробития и создаёт зону «Молчание Бытия», многократно усиливая пробитие и открывая Усиленную базовую атаку.",
		},
		{
			"id": "naama_light_devourer",
			"name": "Наама • Пожирательница света",
			"element": CombatConstants.Element.ICE,
			"path": CombatConstants.Path.HARMONY,
			"rarity": 5,
			"is_five_star_plus": true,
			"splash": "res://assets/characters/naama_light_devourer.jpg",
			"description": "Сигнатурный саппорт пробития и Зеро Пути Гармонии (Ледяной, 5★+) из фракций «Антиматерия» и «Пожиратели света». Заливает Зеро и энергию, накладывает «Неутолимое либидо» (+20% получ. урона пробития, -15% сопр.), продвигает Пожирателей света и дарует статус «Лорд Опустошения» (+20% ЭП Наамы и +35% доп. Суперпробития).",
		},
		{
			"id": "danil_light_devourer",
			"name": "Данил • Пожиратель света",
			"element": CombatConstants.Element.QUANTUM,
			"path": CombatConstants.Path.DESTRUCTION,
			"rarity": 4,
			"description": "Сап-ДД пробития Пути Разрушения (Квантовый, 4★) из фракций «Антиматерия» и «Пожиратели света». Назначает союзника «Маршалом уничтожения» (Навык E), нанося свой квантовый урон пробития при его пробитиях и передавая 15% своего ЭП. Расходует 30 Зеро Навыком Q (срез ЗАЩ -20%), а Ульт усиливает получаемый врагами урон пробития и Эфф. пробития союзников.",
		},
		{
			"id": "matvey_sky_guardian",
			"name": "Матвей • Хранитель небес",
			"element": CombatConstants.Element.PHYSICAL,
			"path": CombatConstants.Path.REMEMBRANCE,
			"rarity": 5,
			"splash": "res://assets/characters/matvey_guardian.jpg",
			"description": "Легендарный ДД Пути Памяти (Физический, 5★+) из фракций «Хранители небес» и «Свечение». Призывает двух духов памяти: Раймса и Хикари с активной и пассивной формами, переключаемыми Навыком E. Разделяет физ. урон на 2 атаки, создаёт Зону «Олимп», накладывает «Выжигание» и наносит колоссальный урон.",
		},
		{
			"id": "matvey_admin",
			"name": "Матвей • Права администратора",
			"element": CombatConstants.Element.ICE,
			"path": CombatConstants.Path.REMEMBRANCE,
			"rarity": 5,
			"limited": true,
			"splash": "res://assets/characters/matvey_admin.jpg",
			"description": "ДД в новом архетипе Консоли через ХП (Ледяной, Память, 5★+). Расходует ХП команды, призывает духа памяти Х.И.К.И. при 50 Векторах, переводит союзника в состояние «Арендодатель Серверов» с возможностью отрицательного ХП и наносит сокрушительный Бинарный урон от макс. ХП и записанного урона.",
		},
		{
			"id": "lenskaya_admin",
			"name": "Ленская • Права администратора",
			"element": CombatConstants.Element.FIRE,
			"path": CombatConstants.Path.ABUNDANCE,
			"rarity": 5,
			"limited": true,
			"splash": "res://assets/characters/lenskaya_admin.jpg",
			"description": "Изобилие-поддержка и саб-ДД в архетипе Консоли через ХП (Огненный, Изобилие, 5★+). Массовое исцеление, очищение, +20% макс. ХП (Навык E от 140 Векторов), состояние «Белый хакер», воскрешение и +50% Бинарного урона команде при ≤50 Векторах.",
		},
		{
			"id": "rimes_admin",
			"name": "Раймс • Права администратора",
			"element": CombatConstants.Element.IMAGINARY,
			"path": CombatConstants.Path.REMEMBRANCE,
			"rarity": 4,
			"description": "4★ саппорт/саб-ДД Памяти фракции Консоль через ХП. Призывает «Резервную копию» союзника (85% макс. ХП, СКР/СА/ЗАЩ = 0, спасает оригинал от гибели), накладывает «Блок-сбой» (+18% Бинарного урона) и усиливает макс. ХП союзника и его духа.",
		},
		{
			"id": "mikhail",
			"name": "Михаил",
			"element": CombatConstants.Element.IMAGINARY,
			"path": CombatConstants.Path.NIHILITY,
			"rarity": 4,
			"description": "Саппорт Пути Небытия (Мнимый, 4★) из фракции «Предвестники войны». Накладывает «Видение конца» и «Вытягивание жизни», активирует зону «Течение времени неостановимо», раздаёт стаки «Лидерства» и усиливает урон Небытия.",
		},
		{
			"id": "dotseva_sky_guardian",
			"name": "Доцева • Хранитель небес",
			"element": CombatConstants.Element.FIRE,
			"path": CombatConstants.Path.HARMONY,
			"rarity": 4,
			"description": "Саппорт Пути Гармонии (Огненный, 4★) для Хранителей небес. Продвигает действия Хранителей небес и их Духов Памяти Навыком Q (+50% урона), усиливает силу атаки отрядов Хранителей состоянием «Благословение Эмпирейцев», накладывает статус «Вознесись, павшая звезда» со скоростью и СА, и заливает энергию союзникам.",
		},
	]

static func get_character(id: String) -> Dictionary:
	for c in get_available_characters():
		if c.id == id:
			return c
	return {}

static func get_path_name(path: CombatConstants.Path) -> String:
	match path:
		CombatConstants.Path.ERUDITION: return "Эрудиция"
		CombatConstants.Path.HUNT: return "Охота"
		CombatConstants.Path.DESTRUCTION: return "Разрушение"
		CombatConstants.Path.HARMONY: return "Гармония"
		CombatConstants.Path.ABUNDANCE: return "Изобилие"
		CombatConstants.Path.PRESERVATION: return "Сохранение"
		CombatConstants.Path.NIHILITY: return "Небытие"
		CombatConstants.Path.REMEMBRANCE: return "Память"
		_: return "?"

static func get_path_icon(path: CombatConstants.Path) -> String:
	match path:
		CombatConstants.Path.ERUDITION: return "📖"
		CombatConstants.Path.HUNT: return "🏹"
		CombatConstants.Path.DESTRUCTION: return "⚔️"
		CombatConstants.Path.HARMONY: return "🎵"
		CombatConstants.Path.ABUNDANCE: return "💖"
		CombatConstants.Path.PRESERVATION: return "🛡️"
		CombatConstants.Path.NIHILITY: return "🌌"
		CombatConstants.Path.REMEMBRANCE: return "❄️"
		_: return "✦"

static func get_path_full_label(path: CombatConstants.Path) -> String:
	return "%s %s" % [get_path_icon(path), get_path_name(path)]

const CONE_SUITABLE_CHARACTERS: Dictionary = {
	"database": ["Марина", "Юлия Доцева", "Келойст"],
	"archive": ["Юлия Доцева", "Келойст", "Жоан • Дух решимости"],
	"adversary": ["Кирилл", "Раймс", "Жоан"],
	"arrows": ["Каори", "Раймс", "Ленская • Хранитель небес"],
	"vitality": ["Вика"],
	"void_dot": ["Сёдзи", "Наама", "Сицир"],
	"lullaby": ["Арсений", "Милена", "Айзек", "Сангиния Ял"],
	"multiplication": ["Сара", "Джефф"],
	"amber": ["Данилл", "Даша • Права администратора"],
	"beast_awakening": ["Вика", "Даша", "Ленская", "Мусиенко", "Ленская • Явление антиматерии"],
	"better_world": ["Милена", "Вельзевул"],
	"medical_smell": ["Сара", "Джефф"],
	"what_is_reality": ["Сёдзи", "Наама", "Валраморс", "Арсений • Права администратора", "Сёдзи • Лебединое озеро", "Сицир"],
	"cant_kill_you": ["Кирилл", "Раймс", "Жоан", "Ленская • Хранитель небес"],
	"moment_of_happiness": ["Марина", "Юлия Доцева"],
	"touch_waking_world": ["Арсений", "Милена", "Айзек", "Сангиния Ял"],
	"crimson_tears": ["Юлия Доцева", "Жоан • Форма духа", "Келойст", "Марина"],
	"perfect_metamorphosis": ["Сёдзи", "Наама", "Валраморс", "Сёдзи • Лебединое озеро", "Катарина"],
	"monument_of_silence": ["Арсений", "Айзек"],
	"impulse": ["Данилл", "Даша • Права администратора"],
	"warm_embraces": ["Марина", "Келойст", "Жоан: Дух решимости"],
	"echoes_of_the_past": ["Даша", "Айзек • Права администратора"],
	"forget_past_self": ["Кирилл", "Каори", "Раймс", "Жоан"],
	"save_the_world_plan": ["Ленская"],
	"edge_of_existence": ["Кирилл", "Раймс", "Ленская • Хранитель небес"],
	"apocalypse": ["Вика", "Даша", "Ленская", "Мусиенко", "Ленская • Явление антиматерии"],
	"leak": ["Сёдзи", "Валраморс", "Арсений • Права администратора", "Сёдзи • Лебединое озеро"],
	"new_life_start": ["Данилл", "Даша • Права администратора", "Доцева • Багровые слёзы"],
	"moon_dance": ["Валраморс", "Арсений • Права администратора", "Сёдзи • Лебединое озеро", "Катарина"],
	"inevitable_fall": ["Вика", "Мусиенко"],
	"mirror_illusion": ["Жоан", "Каори"],
	"scorching_gaze": ["Жоан • Дух решимости", "Марина", "Юлия Доцева", "Келойст"],
	"concert_dead": ["Сара", "Джефф"],
	"sun_eclipses_moon": ["Жоан • Дух решимости"],
	"feel_my_presence": ["Валраморс", "Катарина"],
	"quarantine": ["Арсений", "Милена", "Айзек", "Сара • Права администратора", "Вельзевул"],
	"corrupted_save": ["Сара • Права администратора"],
	"server_crash_moment": ["Айзек • Права администратора"],
	"first_minutes_of_war": ["Данилл", "Даша • Права администратора", "Доцева • Багровые слёзы"],
	"history_soaked_in_blood": ["Доцева • Багровые слёзы"],
	"why_did_you_remember_me": ["Катарина"],
	"behind_the_curtains": ["Ленская • Явление антиматерии", "Вика"],
	"i_will_become_god": ["Вельзевул", "Сангиния Ял"],
	"threads_of_mnema": ["Марина • Хранитель небес", "Раймс • Восхождение"],
	"burned_page": ["Марина • Хранитель небес", "Раймс • Восхождение", "Диада"],
	"let_past_stay_behind": ["Марина • Хранитель небес", "Раймс • Восхождение"],
	"farewell_before_awakening": ["Ленская • Хранитель небес", "Каори"],
	"last_summer": ["Сангиния Ял"],
	"alone_again": ["Раймс • Восхождение", "Марина • Хранитель небес"],
	"solo_dinner": ["Каори • Хранитель небес", "Марина • Хранитель небес", "Раймс • Восхождение"],
	"carefree_days": ["Милена", "Арсений", "Айзек", "Сара"],
	"unfading_star": ["Каори • Хранитель небес"],
	"tango_of_world_saviors": ["Диада"],
	"flow_of_blood": ["Сицир"],
	"my_favorite_candy": ["Матвей • Хранитель небес"],
	"world_destroyers_gathering": ["Мусиенко • Пожиратель света", "Данил • Пожиратель света", "Ленская • Явление антиматерии", "Мусиенко"],
	"synthesis_of_sins": ["Мусиенко • Пожиратель света"],
	"she_who_loves_love": ["Наама • Пожирательница света"],
	"communication_i_believed_in": ["Сатоми"],
	"doomed_recipient": ["Сара • Предвестница войны"]
}

const RELIC_SUITABLE_CHARACTERS := {
	"symbiosis": ["Марина", "Ленская"],
	"chaos": ["Вика", "Раймс", "Валраморс", "Айзек • Права администратора", "Раймс • Восхождение", "Ленская • Явление антиматерии"],
	"mortal_world": ["Каори", "Даша", "Катарина", "Ленская • Хранитель небес"],
	"lava_fighter": ["Сёдзи", "Келойст", "Мусиенко"],
	"light_gift": ["Даша", "Жоан"],
	"hope_beam": ["Доцева", "Жоан • Дух решимости"],
	"rapid_response": ["Кирилл", "Каори", "Наама", "Айзек", "Диада"],
	"biology_doctor": ["Сара", "Милена", "Джефф"],
	"dying_planet": ["Данилл", "Даша • Права администратора"],
	"lost_self": ["Арсений", "Сёдзи", "Наама", "Арсений • Права администратора"],
	"galilean": ["Сангиния Ял", "Доцева", "Ленская", "Жоан"],
	"silhouette": ["Раймс", "Валраморс", "Айзек • Права администратора", "Катарина"],
	"accepted_sin": ["Вика", "Мусиенко", "Доцева • Багровые слёзы"],
	"bereft_future": ["Сангиния Ял", "Арсений", "Милена", "Айзек", "Джефф", "Сара • Права администратора", "Арсений • Права администратора", "Сёдзи • Лебединое озеро"],
	"damaged_strings": ["Айзек • Права администратора", "Сара • Права администратора", "Арсений • Права администратора", "Сёдзи • Лебединое озеро"],
	"dying_stars_child": ["Ленская • Явление антиматерии", "Вельзевул"],
	"dark_side_defector": ["Ленская • Хранитель небес", "Каори • Хранитель небес"],
	"bloom_defender": ["Марина • Хранитель небес", "Раймс • Восхождение", "Диада"],
	# Планарные сеты
	"detroit": ["Марина", "Кирилл", "Сёдзи", "Доцева", "Все ДД от силы атаки"],
	"lost_edge": ["Айзек", "Арсений", "Джефф", "Сара", "Все саппорты"],
	"japan_island": ["Даша • Права администратора", "Данилл"],
	"krasnodar": ["Кирилл", "Доцева", "Жоан", "Мусиенко"],
	"other_side_universe": ["Жоан • Дух решимости", "Вика", "Валраморс", "Раймс", "Мусиенко", "Катарина"],
	"irkutsk": ["Сангиния Ял", "Ленская", "Доцева", "Жоан"],
	"server_depths": ["Айзек • Права администратора", "Сёдзи • Лебединое озеро", "Арсений • Права администратора", "Сара • Права администратора"],
	"inverted_depths": ["Вельзевул", "Валраморс"],
	"risen_krasnodar": ["Марина • Хранитель небес", "Раймс • Восхождение", "Диада"],
	"ruins_hq": ["Ленская • Хранитель небес", "Каори • Хранитель небес", "Каори", "Даша"]
}

static func get_suitable_characters_for_cone(cone_id: String) -> Array[String]:
	var result: Array[String] = []
	if CONE_SUITABLE_CHARACTERS.has(cone_id):
		for name in CONE_SUITABLE_CHARACTERS[cone_id]:
			result.append(String(name))
		return result
	
	# Фолбэк: поиск по совпадению названия конуса в рекомендациях базы данных
	var cone_data: Dictionary = LightConeRegistry.get_cone(cone_id)
	var cone_name: String = String(cone_data.get("name", "")).to_lower().strip_edges()
	var cone_path: int = int(cone_data.get("path", -1))
	if cone_name.is_empty():
		return result
	
	for char_info in get_available_characters():
		var char_path: int = int(char_info.get("path", -2))
		if cone_path != -1 and char_path != cone_path:
			continue
		var rec_cones: String = get_recommendation(String(char_info.get("id", "")), "cones").to_lower()
		if rec_cones.contains(cone_name):
			result.append(String(char_info.get("name", "")))
	
	return result

static func get_suitable_characters_for_relic_set(set_id: String) -> Array[String]:
	var result: Array[String] = []
	if RELIC_SUITABLE_CHARACTERS.has(set_id):
		for name in RELIC_SUITABLE_CHARACTERS[set_id]:
			result.append(String(name))
		return result
	
	# Фолбэк: поиск по совпадению названия сета в рекомендациях базы данных
	var set_name: String = String(RelicSystem.SET_NAMES.get(set_id, "")).to_lower().strip_edges()
	if set_name.is_empty():
		return result
	
	for char_info in get_available_characters():
		var rec_relics: String = get_recommendation(String(char_info.get("id", "")), "relics").to_lower()
		if rec_relics.contains(set_name):
			result.append(String(char_info.get("name", "")))
	
	return result

static func get_recommendation(char_id: String, type: String) -> String:
	match char_id:
		"sanguinia", "sanguinia_yal":
			match type:
				"allies": return "• [color=gold]Ленская[/color], [color=gold]Юлия Доцева[/color], [color=gold]Жоан[/color], [color=gold]Марина[/color]"
				"cones": return "• [color=cyan]Последнее лето[/color] (Сигнатурный)\n• [color=cyan]Я стану богом[/color], [color=cyan]Колыбельная[/color], [color=cyan]Я создам лучший мир[/color], [color=cyan]Коснись - и верни её в бодрствующий мир[/color]"
				"relics": return "• [color=lightgreen]Галилеянин изолированного мира[/color] (Лучший)\n• [color=lightgreen]Исследователь отнятого будущего[/color] + [color=lightgreen]ПОгрязший в руинах Иркутск[/color] (Планарный)"
				"tip": return "💡 [i]Сангиния — превосходный саппорт для бонус-атакеров. Накладывайте Навыком E статус «Особый гость» на сильнейшего врага для проведения разрушительных совместных бонус-атак![/i]"
		"dyad":
			match type:
				"allies": return "• [color=gold]Раймс • Восхождение[/color], [color=gold]Матвей • Хранитель небес[/color], [color=gold]Каори • Хранитель небес[/color], [color=gold]Марина • Хранитель небес[/color]"
				"cones": return "• [color=cyan]Танго спасителей мира[/color] (Сигнатурный)\n• [color=cyan]Сгоревшая страница[/color], [color=cyan]И вновь я один[/color], [color=cyan]Пусть прошлое остаётся позади[/color]"
				"relics": return "• [color=lightgreen]Вечный Элизиум[/color] (Планарный — Лучший)\n• [color=lightgreen]Защитница цветущей земли[/color], [color=lightgreen]Доктор биологических наук[/color] (Планарный)\n• [color=lightgreen]Отряд быстрого реагирования[/color] (Альтернатива)"
				"tip": return "💡 [i]Диада (Милена и Катарина: Хранители небес) — исключительный хиллер-дамагер. Навыком E призывайте и продвигайте Катарину, поддерживайте «Навигационный сигнал» и накапливайте уровни «Наблюдателя» для мощной серии Сверхспособности![/i]"
		"matvey_sky_guardian":
			match type:
				"allies": return "• [color=gold]Марина • Хранитель небес[/color], [color=gold]Ленская • Хранитель небес[/color], [color=gold]Доцева • Хранитель небес[/color], [color=gold]Диада[/color]"
				"cones": return "• [color=cyan]Моя любимая конфета[/color], [color=cyan]Пусть прошлое остаётся позади[/color], [color=cyan]Нити мнемы[/color]"
				"relics": return "• [color=lightgreen]Вечный Элизиум[/color] + [color=lightgreen]Защитница цветущей земли[/color]"
				"tip": return "💡 [i]Матвей • Хранитель небес меняет формы духов памяти Раймса и Хикари, сочетая сокрушительный урон с продвижением и мощными зонами![/i]"
		"matvey_admin":
			match type:
				"allies": return "• [color=gold]Ленская • Права администратора[/color] (Лучший союзник), [color=gold]Сара • Права администратора[/color], [color=cyan]Раймс • Права администратора[/color] (4★)"
				"cones": return "• [color=cyan]Мир, в котором ты счастлива[/color] (Сигнатурный), [color=cyan]Сгоревшая страница[/color]"
				"relics": return "• [color=lightgreen]След из повреждённых строк[/color] / [color=lightgreen]Принявший грех глава[/color] + [color=lightgreen]Восставший краснодар[/color]"
				"tip": return "💡 [i]Применяйте Сверхспособность в Ленскую • Права администратора, расходуйте ХП команды Навыком Q (без ОН) и копите запись Х.И.К.И. для сокрушительной ДДоС-атаки на 120 Векторах![/i]"
		"lenskaya_admin":
			match type:
				"allies": return "• [color=gold]Матвей • Права администратора[/color] (Лучший союзник), [color=gold]Сара • Права администратора[/color], [color=cyan]Раймс • Права администратора[/color] (4★)"
				"cones": return "• [color=cyan]И так пала прошлая Я[/color] (Сигнатурный), [color=cyan]Запах из медкабинета[/color], [color=cyan]Распространение[/color]"
				"relics": return "• [color=lightgreen]Доктор биологических наук[/color] + [color=lightgreen]Лаборатория сгинувшего края[/color]"
				"tip": return "💡 [i]Идеальный «Арендодатель Серверов» для Матвея ПА: держит команду на ХП через Навык Q без траты ОН, долечивает потери в «Белом хакере» и усиливает Бинарный урон при ≤50 Векторах![/i]"
		"rimes_admin":
			match type:
				"allies": return "• [color=gold]Матвей • Права администратора[/color], [color=gold]Ленская • Права администратора[/color], [color=gold]Сара • Права администратора[/color]"
				"cones": return "• [color=cyan]Сгоревшая страница[/color], [color=cyan]Моя любимая конфета[/color]"
				"relics": return "• [color=lightgreen]Принявший грех глава/Исследователь отнятого будущего[/color] + [color=lightgreen]Лаборатория сгинувшего края[/color]"
				"tip": return "💡 [i]Призывайте Резервную копию на Ленскую ПА или Матвея ПА: она страхует от гибели, накапливает Резерв для Навыка Q и срезает защиту врагам со статусом «Блок-сбой».[/i]"
		"lenskaya_sky_guardian":
			match type:
				"allies": return "• [color=gold]Каори • Хранитель небес[/color] (Лучший), [color=gold]Каори[/color], [color=gold]Даша[/color], [color=gold]Сара[/color], [color=gold]Валраморс[/color], [color=gold]Марина • Хранитель небес[/color]"
				"cones": return "• [color=cyan]Прощание перед пробуждением[/color] (Сигнатурный)\n• [color=cyan]Стрелы[/color], [color=cyan]Я не могу тебя убить[/color], [color=cyan]Нападение[/color]"
				"relics": return "• [color=lightgreen]Перебежчик тёмной стороны[/color] + [color=lightgreen]Восставший Краснодар[/color] (Планарный)\n• [color=lightgreen]Отпор бренного мира[/color] (Альтернатива)"
				"tip": return "💡 [i]Ленская • Хранитель небес сокрушает стойкость через статус «Враг Свечения» (1.5x стойкость) и конвертирует удары всей команды по пробитым врагам в колоссальный урон Суперпробития![/i]"
		"kaori_sky_guardian":
			match type:
				"allies": return "• [color=gold]Марина • Хранитель небес[/color], [color=gold]Ленская • Хранитель небес[/color], [color=gold]Милена[/color], [color=gold]Сара[/color], [color=gold]Доцева • Хранитель небес[/color]"
				"cones": return "• [color=cyan]Неугасающая звезда[/color] (Лучший) [color=cyan]Пусть прошлое остаётся позади[/color], [color=cyan]Нити мнемы[/color]"
				"relics": return "• [color=lightgreen]Перебежчик тёмной стороны[/color] + [color=lightgreen]Замурованный под руинами штаб[/color] (Планарный)\n• [color=lightgreen]Защитница цветущей земли[/color] (Альтернатива)"
				"tip": return "💡 [i]Каори • Хранитель небес сокрушает врагов через Духа Памяти Кики и статус «Тысячегранная призма». Поддерживайте заряды «Проводник света» для призыва и лечения Кики, а также разгоняйте Эффект Пробития выше 150%/300% для активации Суперпробития Следа 2![/i]"
		"pusenkov_sky_guardian":
			match type:
				"allies": return "• [color=gold]Марина • Хранитель небес[/color], [color=gold]Доцева • Хранитель небес[/color], [color=gold]Каори • Хранитель небес[/color], [color=gold]Диада[/color], [color=gold]Сара[/color]"
				"cones": return "• [color=cyan]Пусть прошлое остаётся позади[/color], [color=cyan]Моя любимая конфета[/color], [color=cyan]Нити мнемы[/color]"
				"relics": return "• [color=lightgreen]Защитница цветущей земли[/color] + [color=lightgreen]Восставший Краснодар[/color] (Планарный)\n• [color=lightgreen]Отпор бренного мира[/color] (Альтернатива)"
				"tip": return "💡 [i]Пусенков • Хранитель небес сокрушает врагов электрическим уроном вместе с духом памяти «Рауни». Поддерживайте состояние «Проблеск мечтаний» Сверхспособностью для баффа СА команды и автоматических атак Рауни![/i]"
		"marina_sky_guardian":
			match type:
				"allies": return "• [color=gold]Раймс • Восхождение[/color], [color=gold]Милена[/color], [color=gold]Валраморс[/color], [color=gold]Сара[/color], [color=gold]Ленская • Хранитель небес[/color], [color=gold]Все (универсал)[/color]"
				"cones": return "• [color=cyan]Пусть прошлое остаётся позади[/color] (Сигнатурный)\n• [color=cyan]И вновь я один[/color], [color=cyan]Нити мнемы[/color], [color=cyan]Сгоревшая страница[/color]"
				"relics": return "• [color=lightgreen]Защитница цветущей земли[/color] + [color=lightgreen]Восставший Краснодар[/color] (Планарный)\n"
				"tip": return "💡 [i]Марина • Хранитель небес призывает духа памяти «Эго» и раскрывает зону «Элизиум». Устанавливайте с сильнейшим союзником связь через Навык Q![/i]"
		"rimes_ascension":
			match type:
				"allies": return "• [color=gold]Вельзевул[/color], [color=gold]Марина • Хранитель небес[/color], [color=gold]Милена[/color], [color=gold]Джефф[/color], [color=gold]Валраморс[/color], [color=gold]Сара[/color]"
				"cones": return "• [color=cyan]И вновь я один[/color] (Сигнатурный)\n• [color=cyan]Пусть прошлое остаётся позади[/color], [color=cyan]Нити мнемы[/color]"
				"relics": return "• [color=lightgreen]Защитница цветущей земли[/color] + [color=lightgreen]Восставший Краснодар[/color] (Планарный)\n• [color=lightgreen]Истинный родоначальник хаоса[/color] (Альтернатива)"
				"tip": return "💡 [i]Раймс • Восхождение жертвует здоровьем отряда для накопления «Крещендо» и сокрушительных атак Духа Памяти «Лапы антиматерии». Весь его урон масштабируется от максимального HP![/i]"
		"vika":
			match type:
				"allies": return "• [color=gold]Валраморс[/color], [color=gold]Милена[/color], [color=gold]Данилл[/color], [color=gold]Сара[/color], [color=gold]Арсений[/color]"
				"cones": return "• [color=cyan]Падение мира неизбежно[/color] (Лучший)\n• [color=cyan]Пробуждение зверя[/color], [color=cyan]Апокалипсис[/color], [color=cyan]Живучесть[/color] (Альтернативы)"
				"relics": return "• [color=lightgreen]Истинный родоначальник хаоса[/color] (Лучший)\n• [color=lightgreen]Принявший грех глава[/color] (Альтернатива)"
				"tip": return "💡 [i]Используйте Навык E перед Сверхспособностью для максимизации урона от баффа Силы Атаки![/i]"
		"marina":
			match type:
				"allies": return "• [color=gold]Жоан[/color], [color=gold]Келойст[/color], [color=gold]Милена[/color], [color=gold]Доцева[/color], [color=gold]Сара[/color], [color=gold]Арсений[/color]"
				"cones": return "• [color=cyan]Мгновение счастья[/color], [color=cyan]В тёплых объятиях[/color], [color=cyan]База данных[/color]"
				"relics": return "• [color=lightgreen]Жертва долгого симбиоза[/color]"
				"tip": return "💡 [i]Марина может играть как Главный ДД, так и Сап-ДД. Экспериментируйте со сборками, чтобы найти лучший вариант![/i]"
		"sara":
			match type:
				"allies": return "• [color=gold]Все персонажи в игре[/color]"
				"cones": return "• [color=cyan]Распространение[/color], [color=cyan]Запах из медкабинета[/color]"
				"relics": return "• [color=lightgreen]Доктор биологических наук[/color]"
				"tip": return "💡 [i]Сверхспособность Сары позволяет союзникам избежать смерти и отлично лечит. Держите её до критического момента, когда у союзников мало здоровья![/i]"
		"arseniy":
			match type:
				"allies": return "• [color=gold]Вика[/color], [color=gold]Кирилл[/color], [color=gold]Каори[/color], [color=gold]Раймс[/color]"
				"cones": return "• [color=cyan]Коснись - и верни её в бодрствующий мир[/color], [color=cyan]Памятник тишине[/color], [color=cyan]Поместить в карантин[/color], [color=cyan]Колыбельная[/color]"
				"relics": return "• [color=lightgreen]Потерянное в вечности Я[/color] + [color=lightgreen]Исследователь отнятого будущего[/color] (2+2)"
				"tip": return "💡 [i]Арсений полезен только в состоянии «Новая разработка». Старайтесь, чтобы он находился в этом состоянии как можно чаще![/i]"
		"pusenkov":
			match type:
				"allies": return "• [color=gold]Айзек[/color], [color=gold]Валраморс[/color], [color=gold]Арсений[/color]"
				"cones": return "• [color=cyan]Я не могу тебя убить[/color], [color=cyan]Рубеж Бытия[/color], [color=cyan]Забудь прошлое Я[/color], [color=cyan]Нападение[/color]"
				"relics": return "• [color=lightgreen]Отряд быстрого реагирования[/color]"
				"tip": return "💡 [i]Кирилл — гиперкерри через Крит. урон против Боссов. Собирайте максимум КШ или активируйте синергию «Эмпирейцы 4»![/i]"
		"kaori":
			match type:
				"allies": return "• [color=gold]Вика[/color], [color=gold]Данилл[/color], [color=gold]Валраморс[/color], [color=gold]Арсений[/color]"
				"cones": return "• [color=cyan]Стрелы[/color], [color=cyan]Забудь прошлое Я[/color]"
				"relics": return "• [color=lightgreen]Отпор бренного мира[/color], [color=lightgreen]Отряд быстрого реагирования[/color]"
				"tip": return "💡 [i]Перед пробитием уязвимости мощной атакой (повторный Навык Е или повторный Ульт) старайтесь нажать Навык Q для максимизации урона![/i]"
		"shoji":
			match type:
				"allies": return "• [color=gold]Наама[/color], [color=gold]Джефф[/color], [color=gold]Валраморс[/color], [color=gold]Милена[/color], [color=gold]Арсений[/color], [color=gold]Марина (Е1)[/color]"
				"cones": return "• [color=cyan]Идеальный метаморфоз[/color], [color=cyan]Что есть реальность[/color], [color=cyan]Утечка[/color]"
				"relics": return "• [color=lightgreen]Потерянное в вечности Я[/color], [color=lightgreen]Боец огня и лавы[/color]"
				"tip": return "💡 [i]Сёдзи играет от Периодического урона (DoT). Старайтесь непрерывно поддерживать DoT-статусы на врагах![/i]"
		"dasha":
			match type:
				"allies": return "• [color=gold]Марина[/color], [color=gold]Милена[/color], [color=gold]Валраморс[/color]"
				"cones": return "• [color=cyan]Пробуждение зверя[/color], [color=cyan]Отголоски прошлого[/color], [color=cyan]Апокалипсис[/color]"
				"relics": return "• [color=lightgreen]Принявший дар света[/color], [color=lightgreen]Отпор бренного мира[/color]"
				"tip": return "💡 [i]Даша бьет Суперпробитием по пробитым врагам. Берите союзников, способных откладывать действия противников![/i]"
		"danill":
			match type:
				"allies": return "• [color=gold]Все персонажи в игре[/color]"
				"cones": return "• [color=cyan]Начало новой жизни[/color], [color=cyan]Стойкость / Напор[/color]"
				"relics": return "• [color=lightgreen]Оборона умирающей планеты[/color]"
				"tip": return "💡 [i]Для быстрого набора энергии Сверхспособности рекомендуется нажимать Навык Е для Провокации врагов![/i]"
		"dotseva":
			match type:
				"allies": return "• [color=gold]Жоан[/color], [color=gold]Айзек[/color], [color=gold]Милена[/color], [color=gold]Марина[/color], [color=gold]Арсений[/color], [color=gold]Келойст[/color], [color=gold]Сара[/color]"
				"cones": return "• [color=cyan]Басня о Багровых слезах[/color], [color=cyan]Мгновение счастья[/color], [color=cyan]Архив[/color]"
				"relics": return "• [color=lightgreen]Дающий луч надежды путник[/color], [color=lightgreen]Галилеянин изолированного мира[/color]"
				"tip": return "💡 [i]Доцева зависит от стаков Калибровки. Она безупречно показывает себя против толп врагов, но слабее против одиночных Боссов![/i]"
		"milena":
			match type:
				"allies": return "• [color=gold]Раймс[/color], [color=gold]Валраморс[/color] + все, кто играет от Силы атаки"
				"cones": return "• [color=cyan]Коснись - и верни её в бодрствующий мир[/color], [color=cyan]Колыбельная[/color], [color=cyan]Поместить в карантин[/color], [color=cyan]Я создам лучший мир[/color]"
				"relics": return "• [color=lightgreen]Исследователь отнятого будущего[/color], [color=lightgreen]Доктор биологических наук[/color]"
				"tip": return "💡 [i]Обновляйте статус «Обертон» Навыком Q, иначе придётся тратить в 2 раза больше ОН на повторный каст Навыка E![/i]"
		"naama":
			match type:
				"allies": return "• [color=gold]Сёдзи[/color], [color=gold]Джефф[/color], [color=gold]Милена[/color], [color=gold]Валраморс[/color]"
				"cones": return "• [color=cyan]Что есть реальность[/color], [color=cyan]Идеальный метаморфоз[/color]"
				"relics": return "• [color=lightgreen]Потерянное в вечности Я[/color], [color=lightgreen]Отряд быстрого реагирования[/color]"
				"tip": return "💡 [i]Нааме критически нужен Шанс Попадания Эффектов (ШПЭ), поэтому в реликвиях обязательно берите Тело на ШПЭ![/i]"
		"lenskaya":
			match type:
				"allies": return "• [color=gold]Сангиния Ял[/color], [color=gold]Жоан[/color], [color=gold]Доцева[/color], [color=gold]Джефф[/color], [color=gold]Валраморс[/color], [color=gold]Данилл[/color], [color=gold]Даша[/color], [color=gold]Мусиенко[/color]"
				"cones": return "• [color=cyan]План по спасению мира[/color], [color=cyan]Пробуждение зверя[/color], [color=cyan]Апокалипсис[/color]"
				"relics": return "• [color=lightgreen]Галилеянин[/color], [color=lightgreen]Погрязший в руинах Иркутск[/color], [color=lightgreen]Жертва долгого симбиоза[/color]"
				"tip": return "💡 [i]Ленской нужны союзники с Бонус-атаками для быстрого накопления стаков «Манипуляции»![/i]"
		"rimes":
			match type:
				"allies": return "• [color=gold]Валраморс[/color], [color=gold]Милена[/color], [color=gold]Арсений[/color], [color=gold]Айзек[/color], [color=gold]Данилл[/color]"
				"cones": return "• [color=cyan]Рубеж бытия[/color], [color=cyan]Я не могу тебя убить[/color], [color=cyan]Забудь прошлое Я[/color], [color=cyan]Нападение[/color], [color=cyan]Стрелы[/color]"
				"relics": return "• [color=lightgreen]Прячущийся во тьме Силуэт[/color], [color=lightgreen]Истинный родоначальник хаоса[/color]"
				"tip": return "💡 [i]Раймс уходит в «Изоляцию» с врагом. С ним не рекомендуется брать Сап-ДД, лучше сосредоточиться на баффах![/i]"
		"isaac":
			match type:
				"allies": return "• [color=gold]Сара[/color], [color=gold]Марина[/color], [color=gold]Кирилл[/color], [color=gold]Доцева[/color], [color=gold]Раймс[/color], [color=gold]Мусиенко[/color], [color=gold]Келойст[/color], [color=gold]Жоан[/color], [color=gold]Валраморс[/color]"
				"cones": return "• [color=cyan]Коснись - и верни её в бодрствующий мир[/color], [color=cyan]Поместить в карантин[/color], [color=cyan]Памятник тишине[/color], [color=cyan]Колыбельная[/color]"
				"relics": return "• [color=lightgreen]Исследователь отнятого будущего[/color], [color=lightgreen]Отряд быстрого реагирования[/color]"
				"tip": return "💡 [i]Айзек идеален с Крит-ДД. Нажимайте Навык Е на врага для максимизации КУ и собирайте синергию «Эмпирейцы 4»![/i]"
		"keloist":
			match type:
				"allies": return "• [color=gold]Марина[/color], [color=gold]Доцева[/color], [color=gold]Ленская[/color], [color=gold]Жоан[/color]"
				"cones": return "• [color=cyan]Басня о Багровых слезах[/color], [color=cyan]В тёплых объятиях[/color], [color=cyan]Архив[/color]"
				"relics": return "• [color=lightgreen]Боец огня и лавы[/color]"
				"tip": return "💡 [i]Келойсту нужны союзники Эрудиции. Накладывайте статус «Ортощит» на ДД и наблюдайте за автоматическими атаками Келойста![/i]"
		"musienko":
			match type:
				"allies": return "• [color=gold]Валраморс[/color], [color=gold]Милена[/color], [color=gold]Айзек[/color], [color=gold]Джефф[/color]"
				"cones": return "• [color=cyan]Падение мира неизбежно[/color], [color=cyan]Пробуждение зверя[/color], [color=cyan]Апокалипсис[/color]"
				"relics": return "• [color=lightgreen]Принявший грех глава[/color], [color=lightgreen]Боец огня и лавы[/color]"
				"tip": return "💡 [i]Урон Мусиенко скейлится от Макс. ХП. В Аннигиляции не повторяйте приемы подряд, чтобы накопить больше чистого урона![/i]"
		"joan":
			match type:
				"allies": return "• [color=gold]Марина[/color], [color=gold]Ленская[/color], [color=gold]Доцева[/color]"
				"cones": return "• [color=cyan]Забудь прошлое Я[/color], [color=cyan]Я не могу тебя убить[/color], [color=cyan]Нападение[/color]"
				"relics": return "• [color=lightgreen]Галилеянин изолированного мира[/color], [color=lightgreen]Принявший дар света[/color]"
				"tip": return "💡 [i]Жоан создан для баффа Эрудитов. Его Навык Е значительно повышает урон по одиночному врагу, а сам он частый FUA-атакер![/i]"
		"jeff":
			match type:
				"allies": return "• [color=gold]Сёдзи[/color], [color=gold]Наама[/color], [color=gold]Ленская[/color]"
				"cones": return "• [color=cyan]Запах из медкабинета[/color], [color=cyan]Распространение[/color]"
				"relics": return "• [color=lightgreen]Вечный Элизиум[/color] (Планарный — Лучший)\n• [color=lightgreen]Доктор биологических наук[/color], [color=lightgreen]Исследователь отнятого будущего[/color]"
				"tip": return "💡 [i]Джефф восстанавливает энергию пати и детонирует DoT. Ходите за союзников Базовой атакой для вызова его FUA![/i]"
		"valramors":
			match type:
				"allies": return "• [color=gold]Раймс[/color], [color=gold]Вика[/color], [color=gold]Кирилл[/color], [color=gold]Сёдзи[/color], [color=gold]Ленская[/color] + все гиперотряды"
				"cones": return "• [color=cyan]Идеальный метаморфоз[/color], [color=cyan]Танец при луне[/color], [color=cyan]Что есть реальность[/color], [color=cyan]Утечка[/color], [color=cyan]Ощути моё присутствие[/color]"
				"relics": return "• [color=lightgreen]Прячущийся во тьме Силуэт[/color], [color=lightgreen]Истинный родоначальник хаоса[/color]"
				"tip": return "💡 [i]Валраморс — сильнейший дебаффер. Передавайте порчу через Навык Е перед атакой своего главного ДД![/i]"
		"joan_spirit":
			match type:
				"allies": return "• [color=gold]Марина[/color], [color=gold]Жоан[/color], [color=gold]Айзек[/color], [color=gold]Валраморс[/color], [color=gold]Милена[/color]"
				"cones": return "• [color=cyan]Солнце, что затмевает луну[/color], [color=cyan]Палящий взор[/color], [color=cyan]Архив[/color]"
				"relics": return "• [color=lightgreen]Дающий луч надежды путник[/color], [color=lightgreen]Другая сторона вселенной[/color]"
				"tip": return "💡 [i]Жоан • Дух решимости — легендарный гипер-керри Эрудиции. Раскалывайте одиночных боссов на копии и обрушивайте лавину Мнимого урона![/i]"
		"isaac_admin":
			match type:
				"allies": return "• [color=gold]Сара • Права администратора[/color], [color=gold]Даша • Права администратора[/color], [color=gold]Арсений • Права администратора[/color]"
				"cones": return "• [color=cyan]Момент, когда падают сервера[/color], [color=cyan]Отголоски прошлого[/color]"
				"relics": return "• [color=lightgreen]Прячущийся во тьме Силуэт[/color], [color=lightgreen]Истинный родоначальник хаоса[/color]"
				"tip": return "💡 [i]Айзек • Права администратора – ядро команды Консоли. Старайтесь играть им вместе с другими союзниками Консоли, чтобы генерировать много Векторов![/i]"
		"sara_admin":
			match type:
				"allies": return "• [color=gold]Айзек • Права администратора[/color], [color=gold]Даша • Права администратора[/color], [color=gold]Арсений • Права администратора[/color]"
				"cones": return "• [color=cyan]Повреждённое сохранение[/color], [color=cyan]Поместить в карантин[/color]"
				"relics": return "• [color=lightgreen]Исследователь отнятого будущего[/color], [color=lightgreen]Лаборатория сгинувшего края[/color]"
				"tip": return "💡 [i]Сара • Права администратора – лучший саппорт в команды Консоли. Она генерирует много Векторов, повышает бинарный урон и может заставить союзников Консоли принудительно активировать свой Навык Е.[/i]"
		"arseniy_admin":
			match type:
				"allies": return "• [color=gold]Айзек • Права администратора[/color], [color=gold]Сара • Права администратора[/color], [color=gold]Даша • Права администратора[/color]"
				"cones": return "• [color=cyan]Танец при луне[/color], [color=cyan]Что есть реальность[/color], [color=cyan]Утечка[/color]"
				"relics": return "• [color=lightgreen]2+ 2 Исследователь отнятого будущего + Потерянное в вечности Я[/color], [color=lightgreen]Лаборатория сгинувшего края[/color], [color=lightgreen]Сияющий Детройт[/color]"
				"tip": return "💡 [i]Арсений • Права администратора – дебаффер, лучше всего раскрывающийся в отрядах консоли. Бейте по врагам, защиту которых снизил Арсений • Права администратора, чтобы получать много Векторов![/i]"
		"dasha_admin":
			match type:
				"allies": return "• [color=gold]Айзек • Права администратора[/color], [color=gold]Сара • Права администратора[/color], [color=gold]Арсений • Права администратора[/color]"
				"cones": return "• [color=cyan]Начало новой жизни[/color], [color=cyan]Напор[/color], [color=cyan]Стойкость[/color]"
				"relics": return "• [color=lightgreen]Оборона умирающей планеты[/color], [color=lightgreen]Свободный остров Япония[/color]"
				"tip": return "💡 [i]Даша • Права администратора — щитовик, который сильно зависит от количества Векторов в команде. Старайтесь играть ей с союзниками, которые могут генерировать много Векторов![/i]"
		"shoji_swan":
			match type:
				"allies": return "• [color=gold]Сара • Права администратора[/color], [color=gold]Даша • Права администратора[/color], [color=gold]Арсений • Права администратора[/color] (Слот 1 ДД) / [color=gold]Любой гиперкерри[/color] (Слот 2-4 Саппорт)"
				"cones": return "• [color=cyan]Идеальный метаморфоз[/color], [color=cyan]Танец при луне[/color], [color=cyan]Что есть реальность[/color], [color=cyan]Утечка[/color]"
				"relics": return "• [color=lightgreen]Исследователь отнятого будущего[/color], [color=lightgreen]Лаборатория сгинувшего края[/color], [color=lightgreen]Сияющий Детройт[/color]"
				"tip": return "💡 [i]Сёдзи • Лебединое озеро меняет роль от позиции в отряде: в Слоте 1 она выступает как Бинарный мейн-ДД Консоли, а в Слотах 2–4 — как универсальный скоростной саппорт и дебаффер для не-Бинарных керри![/i]"
		"katarina":
			match type:
				"allies": return "• [color=gold]Доцева • Багровые слёзы[/color], [color=gold]Валраморс[/color], [color=gold]Сёдзи • Лебединое озеро[/color], [color=gold]Арсений • Права администратора[/color], [color=gold]Милена[/color]"
				"cones": return "• [color=cyan]Почему ты вспомнила меня?[/color], [color=cyan]Танец при луне[/color], [color=cyan]Идеальный метаморфоз[/color], [color=cyan]Ощути моё присутствие[/color]"
				"relics": return "• [color=lightgreen]2+2: Отпор бренного мира[/color], [color=lightgreen]Прячущийся во тьме силуэт[/color], [color=lightgreen]Сияющий Детройт[/color]"
				"tip": return "💡 [i]Катарине необходим союзник Пути Небытия для раскрытия бонуса Крит. урона от Следа 1! Старайтесь как можно быстрее пробивать пороги ХП врагов, чтобы союзники снимали статус «Сломленный дух» и высвобождали накопленный урон.[/i]"
		"dotseva_crimson_tears":
			match type:
				"allies": return "• [color=gold]Катарина[/color], [color=gold]Валраморс[/color], [color=gold]Арсений • Права администратора[/color], [color=gold]Сара • Права администратора[/color]"
				"cones": return "• [color=cyan]История, вымоченная в крови[/color], [color=cyan]Первые минуты войны[/color], [color=cyan]Начало новой жизни[/color]"
				"relics": return "• [color=lightgreen]Принявший грех глава[/color], [color=lightgreen]лаборатория сгинувшего края[/color]"
				"tip": return "💡 [i]Поддерживайте защитную Зону Навыка E активной, чтобы перенаправлять урон с союзников и бесплатно применять Улучшенный Навык Q для исцеления всей команды![/i]"
		"lenskaya_antimatter":
			match type:
				"allies": return "• [color=gold]Вельзевул[/color] (Фракция Антиматерия), [color=gold]Валраморс[/color]"
				"cones": return "• [color=cyan]Выход из-за кулис[/color], [color=cyan]Пробуждение зверя[/color], [color=cyan]Апокалипсис[/color]"
				"relics": return "• [color=lightgreen]Дитя умирающих звёзд[/color], [color=lightgreen]Истинный родоначальник хаоса[/color], [color=lightgreen]Сияющий Детройт[/color]"
				"tip": return "💡 [i]Накапливайте Xaeroh для сокрушительного удара «Уничтожения сверхновой». В стойке «Воин небытия» используйте Навык E для ухода в Изнанку и последующей казни врагов Навыком Q![/i]"
		"velzebul":
			match type:
				"allies": return "• [color=gold]Ленская • Явление антиматерии[/color], [color=gold]Вика[/color], [color=gold]Раймс • Восхождение[/color], [color=gold]Ленская[/color]"
				"cones": return "• [color=cyan]Я стану богом[/color], [color=cyan]Поместить в карантин[/color], [color=cyan]Я создам лучший мир[/color]"
				"relics": return "• [color=lightgreen]Дитя умирающих звёзд[/color], [color=lightgreen]Потайные глубины Изнанки[/color]"
				"tip": return "💡 [i]Идеальный саппорт под Ленскую: Явление антиматерии и команду Антиматерии. В стойке «Подношение» используйте Усиленные базовые атаки, чтобы накопить 4 Грешных сердца, разблокировать Сверхспособность и активировать постоянный Усиленный Навык E с Печатью Вельзевула![/i]"
		"sicir":
			match type:
				"allies": return "• [color=gold]Сара • Предвестница войны[/color], [color=gold]Михаил[/color], [color=gold]Сёдзи[/color], [color=gold]Катарина[/color]"
				"cones": return "• [color=cyan]Течение крови[/color] (Сигнатурный)\n• [color=cyan]Идеальный Метаморфоз[/color], [color=cyan]Танец при луне[/color]"
				"relics": return "• [color=lightgreen]Истинный родоначальник хаоса[/color], [color=lightgreen]Сияющий Детройт[/color]"
				"tip": return "💡 [i]Идеальный Сап-ДД / ДД Пути Небытия. Поддерживайте зону «Свинцовая буря» для накопления ослаблений на врагах, накапливайте Коллекторы и уничтожайте врагов Усиленной Базовой атакой![/i]"
		"sara_harbinger":
			match type:
				"allies": return "• [color=gold]Сицир[/color], [color=gold]Михаил[/color], [color=gold]Сёдзи[/color], [color=gold]Валраморс[/color]"
				"cones": return "• [color=cyan]Течение крови[/color], [color=cyan]Идеальный Метаморфоз[/color]"
				"relics": return "• [color=lightgreen]Истинный родоначальник хаоса[/color], [color=lightgreen]Сияющий Детройт[/color]"
				"tip": return "💡 [i]Основной ДД Предвестников войны. Накладывайте «Душа в пятки» Навыком Q, обрушивайте выстрелы Навыком E для быстрого накопления Долга Сицир и взрывайте DoT Сверхспособностью![/i]"
		"satomi":
			match type:
				"allies": return "• [color=gold]Джефф • Пожиратель света[/color], [color=gold]Каори • Хранитель небес[/color], [color=gold]Ленская • Хранитель небес[/color], [color=gold]Вельзевул[/color]"
				"cones": return "• [color=cyan]Забвение перед пробуждением[/color], [color=cyan]Ужин в одного[/color], [color=cyan]Танго спасителей мира[/color]"
				"relics": return "• [color=lightgreen]Перебежчик тёмной стороны[/color], [color=lightgreen]Руины штаб-квартиры[/color]"
				"tip": return "💡 [i]ДД/Сап-ДД пробития и суперпробития (Пожиратели света / Антиматерия). Используйте Навык E (0 ОН) для +40% уязвимости к пробитию и немедленного хода, накапливайте заряды таланта при пробитиях и обрушивайте «Пылающую гордыню» в состоянии «Выброс антиматерии»![/i]"
		"jeff_light_devourer":
			match type:
				"allies": return "• [color=gold]Сатоми[/color], [color=gold]Мусиенко • Пожиратель света[/color], [color=gold]Каори • Хранитель небес[/color], [color=gold]Ленская • Хранитель небес[/color], [color=gold]Вельзевул[/color]"
				"cones": return "• [color=cyan]История, вымоченная в крови[/color], [color=cyan]Начало новой жизни[/color], [color=cyan]Напор[/color]"
				"relics": return "• [color=lightgreen]Оборона умирающей планеты[/color], [color=lightgreen]Перебежчик тёмной стороны[/color], [color=lightgreen]Руины штаб-квартиры[/color]"
				"tip": return "💡 [i]Идеальный сустейн под Сатоми и отряды пробития! Назначьте главного пробивальщика «Слушателем» Навыком Q, чтобы перенять 50% его ЭП, ускорить набор 350 зарядов Таланта и открыть усиленную взрывную базовую атаку![/i]"
		"musienko_light_devourer":
			match type:
				"allies": return "• [color=gold]Наама • Пожирательница света[/color], [color=gold]Сатоми[/color], [color=gold]Джефф • Пожиратель света[/color], [color=gold]Вельзевул[/color]"
				"cones": return "• [color=cyan]Синтез грехов[/color], [color=cyan]Собрание уничтожителей мира[/color], [color=cyan]Выход из-за кулис[/color]"
				"relics": return "• [color=lightgreen]Перебежчик тёмной стороны[/color], [color=lightgreen]Руины штаб-квартиры[/color]"
				"tip": return "💡 [i]Гиперкерри пробития и Зеро! Активируйте зону «Молчание Бытия» Сверхспособностью, конвертируйте Крит. урон в Эффект пробития и обрушивайте Навык E (45 Зеро) и Усиленную базовую атаку для сокрушительного Суперпробития![/i]"
		"naama_light_devourer":
			match type:
				"allies": return "• [color=gold]Мусиенко • Пожиратель света[/color], [color=gold]Сатоми[/color], [color=gold]Джефф • Пожиратель света[/color]"
				"cones": return "• [color=cyan]Та, кто любит любовь[/color], [color=cyan]Ощути моё присутствие[/color], [color=cyan]Танго спасителей мира[/color]"
				"relics": return "• [color=lightgreen]Перебежчик тёмной стороны[/color], [color=lightgreen]Руины штаб-квартиры[/color], [color=lightgreen]Оборона умирающей планеты[/color]"
				"tip": return "💡 [i]Идеальный саппорт для отрядов «Пожирателей света»! Поддерживайте «Неутолимое либидо» Навыком E, ускоряйте и бафайте команду Навыком Q и вешайте «Лорда Опустошения» Сверхспособностью на главного ДД![/i]"
		"danil_light_devourer":
			match type:
				"allies": return "• [color=gold]Мусиенко • Пожиратель света[/color], [color=gold]Наама • Пожирательница света[/color], [color=gold]Джефф • Пожиратель света[/color], [color=gold]Сатоми[/color]"
				"cones": return "• [color=cyan]Собрание уничтожителей мира[/color], [color=cyan]Синтез грехов[/color], [color=cyan]Выход из-за кулис[/color]"
				"relics": return "• [color=lightgreen]Перебежчик тёмной стороны[/color], [color=lightgreen]Руины штаб-квартиры[/color]"
				"tip": return "💡 [i]Отличная 4★ альтернатива Сатоми в отрядах Пожирателей света! Назначьте Мусиенко ПС «Маршалом уничтожения» Навыком E, поддерживайте срез ЗАЩ Навыком Q (30 Зеро) и усиливайте пробитие Сверхспособностью![/i]"
		"mikhail":
			match type:
				"allies": return "• [color=gold]Сицир[/color], [color=gold]Сёдзи[/color], [color=gold]Катарина[/color]"
				"cones": return "• [color=cyan]Начало новой жизни[/color], [color=cyan]Распространение[/color]"
				"relics": return "• [color=lightgreen]Оборона умирающей планеты[/color]"
				"tip": return "💡 [i]Михаил отлично усиливает союзников Небытия и фракции Предвестников войны. Поддерживайте связь [2] для доступа к Навыку E![/i]"
		"dotseva_sky_guardian":
			match type:
				"allies": return "• [color=gold]Марина • Хранитель небес[/color], [color=gold]Пусенков • Хранитель небес[/color], [color=gold]Каори • Хранитель небес[/color], [color=gold]Диада[/color]"
				"cones": return "• [color=cyan]Танго спасителей мира[/color], [color=cyan]Ощути моё присутствие[/color]"
				"relics": return "• [color=lightgreen]Сияющий Детройт[/color], [color=lightgreen]Оборона умирающей планеты[/color]"
				"tip": return "💡 [i]Специализированный саппорт Хранителей небес. Поддерживайте состояние «Благословение Эмпирейцев» (Навык E) и продвигайте ключевых ДД Навыком Q![/i]"
		_:
			match type:
				"allies": return "• [color=gray]Рекомендуемые союзники подбираются...[/color]"
				"cones": return "• [color=gray]Подходящие световые конусы подбираются...[/color]"
				"relics": return "• [color=gray]Рекомендуемый комплект реликвий подбирается...[/color]"
				"tip": return "💡 [i]Экспериментируйте с синергиями Фракций и подбором элементов под уязвимости противников![/i]"
	return ""

static func get_base_character_splash_path(char_id: String) -> String:
	match char_id:
		"sara": return "res://assets/characters/sara.jpg"
		"sara_admin": return "res://assets/characters/sara_admin.jpg"
		"sara_harbinger": return "res://assets/characters/sara_harbinger.jpg"
		"satomi": return "res://assets/characters/satomi.jpg"
		"isaac": return "res://assets/characters/isaac.jpg"
		"isaac_admin": return "res://assets/characters/isaac_admin.jpg"
		"rimes": return "res://assets/characters/rimes.jpg"
		"rimes_ascension", "rimes_asc", "rimes_final_boss": return "res://assets/characters/rimes_ascension.jpg"
		"pusenkov", "kirill": return "res://assets/characters/pusenkov.jpg"
		"marina": return "res://assets/characters/marina.jpg"
		"marina_sky_guardian", "marina_sg": return "res://assets/characters/marina_sky_guardian.jpg"
		"dotseva": return "res://assets/characters/dotseva.jpg"
		"dotseva_crimson_tears", "dotseva_tears", "doceva_tears": return "res://assets/characters/dotseva_crimson_tears.jpg"
		"musienko": return "res://assets/characters/musienko.jpg"
		"musienko_light_devourer": return "res://assets/characters/musienko_light_devourer.jpg"
		"naama_light_devourer": return "res://assets/characters/naama_light_devourer.jpg"
		"milena": return "res://assets/characters/milena.jpg"
		"jeff": return "res://assets/characters/jeff.jpg"
		"valramors": return "res://assets/characters/valramors.jpg"
		"shoji": return "res://assets/characters/shoji.jpg"
		"shoji_swan", "shoji_lake": return "res://assets/characters/shoji_swan.jpg"
		"joan_spirit": return "res://assets/characters/joan_spirit.jpg"
		"katarina": return "res://assets/characters/katarina.jpg"
		"sanguinia", "sanguinia_yal": return "res://assets/characters/sanguinia.jpg"
		"sanguinia_prep": return "res://assets/characters/sanguinia_prep.jpg"
		"sanguinia_settlement": return "res://assets/characters/sanguinia_settlement.jpg"
		"velzebul", "velz", "velzebul_boss": return "res://assets/characters/velzebul.jpg"
		"lenskaya": return "res://assets/characters/lenskaya.jpg"
		"lenskaya_antimatter", "lenskaya_am": return "res://assets/characters/lenskaya_antimatter.jpg"
		"kaori_sky_guardian", "kaori_sg", "kiki_memosprite", "kiki": return "res://assets/characters/kaori_sky_guardian.jpg"
		"dyad", "dyad_memosprite", "katarina_sky_guardian", "katarina_sky_guardian_memosprite": return "res://assets/characters/dyad.jpg"
		"matvey_sky_guardian", "matvey_sg", "rimes_memosprite", "hikari_memosprite": return "res://assets/characters/matvey_guardian.jpg"
		"matvey_admin": return "res://assets/characters/matvey_admin.jpg"
		"hiki_memosprite": return "res://assets/characters/hiki_memosprite.jpg"
		"lenskaya_admin": return "res://assets/characters/lenskaya_admin.jpg"
		"sicir": return "res://assets/characters/sicir.jpg"
		"moon_maiden": return "res://assets/characters/moon_maiden_splash.jpg"
		"naama_boss", "chronomaster_boss": return "res://assets/characters/naama_boss.jpg"
		"distortion_boss": return "res://assets/characters/distortion_boss.jpg"
		"beelzebub_devourer": return "res://assets/characters/beelzebub_devourer.jpg"
		"jeff_greed_boss": return "res://assets/characters/jeff_greed_boss.jpg"
		"empyrean_spirit_dotseva": return "res://assets/characters/dotseva_sg_boss.jpg"
		_: return ""

static func get_character_splash_path(char_id: String) -> String:
	var skin_path := SkinRegistry.get_skin_splash_path(char_id)
	if not skin_path.is_empty():
		return skin_path
	return get_base_character_splash_path(char_id)

static func has_character_splash(char_id: String) -> bool:
	return get_character_splash_path(char_id) != ""

static func _load_splash_from_path(path: String) -> Texture2D:
	if path == "":
		return null
	if ResourceLoader.exists(path):
		var res = load(path)
		if res is Texture2D:
			return res
	var global_p := ProjectSettings.globalize_path(path)
	if FileAccess.file_exists(global_p):
		var img := Image.new()
		if img.load(global_p) == OK:
			return ImageTexture.create_from_image(img)
	return null

static func get_base_character_splash(char_id: String) -> Texture2D:
	return _load_splash_from_path(get_base_character_splash_path(char_id))

static func get_character_splash(char_id: String) -> Texture2D:
	return _load_splash_from_path(get_character_splash_path(char_id))
