# Задача
Реализация нового 5★+ персонажа «Сара • Предвестница войны» (Мнимый, Небытие)

## Что сделано
- **Класс способностей (`scripts/characters/sara_harbinger.gd`)**:
  - Создана базовая структура персонажа 5★+ (HP 1086, ATK 679, DEF 485, SPD 102, Max Energy 240).
  - Реализована Базовая атака (110% СА, +1 ОН, +20 ЭН, наложение уязвимости +2% на 2 хода до 15 раз, стаки таланта, детонация DoT 100% + Бонус-атака 110% СА + детонация 50% при статусе «Отбросить прошлое»).
  - Реализована Усиленная базовая атака (каждая 3-я, 150% СА цели и 2 соседям, срез сопротивления эффектам на 30% на 2 хода, След 1: +1 Коллектор Сицир, След 2: +1 ОН, +20 ЭН).
  - Реализован Навык Q (110% СА всем врагам, продвижение врагов на 100%, 100% базовый шанс наложить «Душа в пятки» на пропуск хода без уменьшения длительностей).
  - Реализован Навык E (6 выстрелов по случайным целям, накладывающих уязвимость, +30 ЭН, напрямую передаёт +6 Долга Сицир в обход лимита 2 за действие).
  - Реализована Сверхспособность (250% СА всем врагам, наложение «Отбросить прошлое» на 2 хода со статусом DoT 80% СА в ход врага).
  - Реализован Талант «Погружение» (до 30 стаков, +1.5% урона за стак, при 30 стаках +20% КШ Саре) и его активация от наложения ослаблений другими союзниками.
  - Реализованы Эйдолоны:
    - **E1**: при 30 стаках Погружения другие союзники получают +20% КШ, а вся команда +60% КУ.
    - **E2**: След 3 даёт +20% ВЭ безусловно; старт боя с 30 стаками Погружения и 180 энергии (75% от максимума).
    - **E4**: Враги с «Душа в пятки» наносят на 40% меньше урона (боссы на 20%).
    - **E6**: Враги с «Отбросить прошлое» получают +60% общего урона и +40% урона базовых атак, любой урон по ним становится критическим.
  - Реализована Техника Поддержки (+1 ОН на старте боя, +35% СА всем союзникам фракции «Предвестники войны» на 2 хода).
- **Интеграция в боевую систему и UI**:
  - `scripts/combat/faction_system.gd`: включена в состав фракции «Предвестники войны».
  - `scripts/combat/battle_manager.gd`: регистрация персонажа, геттеры, синергии фракции, обработка «Душа в пятки» и «Отбросить прошлое» в DoT-системе и детонациях, расчёт урона и множителей уязвимости/критов.
  - `scenes/battle/battle.gd`: кнопки Базовой и Усиленной базовой атаки, Навыков Q и E, таргетинг и тултипы.
  - `scripts/ui/battle_info_provider.gd`: отображение статусов, баффов и описания умений.
  - `scripts/data/character_registry.gd`, `scripts/network/banner_rotation_manager.gd`, `scripts/network/banner_service.gd`, `scenes/main_menu/main_menu.gd`, `scenes/team_setup/team_setup.gd`: регистрация 5★+ баннеров и эйдолонов.
- **Тесты (`tests/test_sara_harbinger.gd`, `tests/test_sara_harbinger_runner.tscn`)**:
  - Написан изолированный набор автотестов из 10 категорий (53 проверки), покрывающий весь скиллсет и синергии. Все тесты успешно пройдены (53/53 PASS).

## Изменённые файлы
- [`scripts/characters/sara_harbinger.gd`](file:///Users/rimes/void-of-oblivion/scripts/characters/sara_harbinger.gd): логика способностей Сары • Предвестницы войны
- [`scripts/combat/battle_manager.gd`](file:///Users/rimes/void-of-oblivion/scripts/combat/battle_manager.gd): интеграция в боевой менеджер, расчёт урона и детонаций
- [`scripts/combat/faction_system.gd`](file:///Users/rimes/void-of-oblivion/scripts/combat/faction_system.gd): добавление Сары во фракцию Предвестников войны
- [`scripts/data/character_registry.gd`](file:///Users/rimes/void-of-oblivion/scripts/data/character_registry.gd): реестр персонажей
- [`scripts/network/banner_rotation_manager.gd`](file:///Users/rimes/void-of-oblivion/scripts/network/banner_rotation_manager.gd): ротация 5★+ баннеров
- [`scripts/network/banner_service.gd`](file:///Users/rimes/void-of-oblivion/scripts/network/banner_service.gd): баннеры призыва
- [`scenes/main_menu/main_menu.gd`](file:///Users/rimes/void-of-oblivion/scenes/main_menu/main_menu.gd): описания эйдолонов и создание юнита
- [`scenes/team_setup/team_setup.gd`](file:///Users/rimes/void-of-oblivion/scenes/team_setup/team_setup.gd): поддержка в меню отряда
- [`scenes/battle/battle.gd`](file:///Users/rimes/void-of-oblivion/scenes/battle/battle.gd): кнопки действий и таргетинг
- [`scripts/ui/battle_info_provider.gd`](file:///Users/rimes/void-of-oblivion/scripts/ui/battle_info_provider.gd): тултипы и инфо-панели
- [`tests/test_sara_harbinger.gd`](file:///Users/rimes/void-of-oblivion/tests/test_sara_harbinger.gd): модульные автотесты способностей
- [`tests/test_sara_harbinger_runner.tscn`](file:///Users/rimes/void-of-oblivion/tests/test_sara_harbinger_runner.tscn): раннер тестов

## Как проверить
- Запуск тестов:
  `/Applications/Godot.app/Contents/MacOS/Godot --headless --path . tests/test_sara_harbinger_runner.tscn`
- Ожидаемый результат: `ИТОГИ ТЕСТИРОВАНИЯ: УСПЕШНО: 53 | ОШИБОК: 0` и exit code 0.

## Что осталось / TODO
- Полнофункционально завершено.
