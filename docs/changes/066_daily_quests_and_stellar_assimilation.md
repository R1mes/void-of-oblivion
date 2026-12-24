# Задача
Добавление системы Ежедневных заданий, постоянного режима «Звёздная ассимиляция» со случайной генерацией 5 уровней сложности и таймером сброса в 06:00 (GMT+3), а также исправление кадрирования Милены и Катарины на карточках и шкале действий.

## Что сделано
- **Ежедневные задания (Daily Quests)**:
  - Создан менеджер `DailyQuestManager` с расчётом времени сброса в 06:00 GMT+3 (03:00 UTC).
  - Игроку доступно 3 задания в день: обязательное «Пройдите Пещерные/Планарные данжи 3 раза» и 2 детерминированных случайных задания из пула (победа над 20 врагами, мини-игра Мемори, 3 уровня паркура, прохождение уровня кампании/ассимиляции).
  - Награда: 1 ✨ (Звёздный блеск) за каждое задание + супер-бонус +3 ✨ за выполнение всех трёх (всего 6 круток в день).
  - Реализован трекинг прогресса во всех игровых режимах (победы в боях, данжах, паркуре, мемори).
- **Постоянное событие «Звёздная ассимиляция» (Stellar Assimilation)**:
  - Создан `StellarAssimilationManager` с 5 ежедневными уровнями фиксированной сложности (Ур. 1: 5–10, Ур. 2: 20–25, Ур. 3: 40–50, Ур. 4: 50–55, Ур. 5: 55–60).
  - Реализована генерация волн со сбалансированными характеристиками:
    - Уровни 1–2: Волна 1 (5 обычных), Волна 2 (2 элитных).
    - Уровни 3–4: Волна 1 (5 обычных), Волна 2 (1 Босс + 2 элитных).
    - Уровень 5: Волна 1 (5 обычных), Волна 2 (1 Босс + 2 элитных), Волна 3 (Недельный босс с компактным запасом HP).
  - В `BattleManager` добавлены сигналы смены волн `stellar_assimilation_wave_advanced`, обработка победы и награды (+1 ✨ / +2 ✨ и монеты).
- **Интерфейс журнала Событий (`DailyEventsUI`)**:
  - Добавлены новые вкладки «📅 Ежедневные задания» и «🌌 Звёздная ассимиляция» с таймерами обратного отсчёта до 06:00 GMT+3, прогресс-барами, карточками уровней и индикаторами наград 🔴.
- **Кадрирование сплеш-арта Диады**:
  - На карточке персонажа устранены вертикальные искажения и растягивание: карточка изолирована через `CustomSplashClipper` с сохранением исходных пропорций (`zoom: 2.7, focus_x: 0.28`). Видна строго Милена без Катарины.
  - На карточке Духа Памяти Катарины отображается Катарина (`zoom: 2.7, focus_x: 0.72, focus_y: 0.32`).
  - В `CharacterRegistry` зарегистрирован ID духа `katarina_sky_guardian_memosprite` для корректной подгрузки сплеш-арта.
  - На шкале действий кадр Милены поднят выше и сдвинут правее (`focus_x: 0.38, focus_y: 0.38`), а для Катарины добавлен и корректно спозиционирован сплеш-арт на шкале действий.

## Изменённые файлы
- [`scripts/combat/daily_quest_manager.gd`](file:///Users/rimes/void-of-oblivion/scripts/combat/daily_quest_manager.gd): Менеджер сброса в 06:00 GMT+3, генерации и наград ежедневных поручений.
- [`scripts/combat/stellar_assimilation_manager.gd`](file:///Users/rimes/void-of-oblivion/scripts/combat/stellar_assimilation_manager.gd): Менеджер уровней, волн врагов и наград режима «Звёздная ассимиляция».
- [`scripts/ui/daily_events_ui.gd`](file:///Users/rimes/void-of-oblivion/scripts/ui/daily_events_ui.gd): Интерфейс вкладок ежедневных заданий и ассимиляции.
- [`scripts/autoload/team_config.gd`](file:///Users/rimes/void-of-oblivion/scripts/autoload/team_config.gd): Хранение, сохранение/загрузка данных поручений и ассимиляции, трекинг наград.
- [`scripts/combat/battle_manager.gd`](file:///Users/rimes/void-of-oblivion/scripts/combat/battle_manager.gd): Интеграция волн ассимиляции и трекинг поверженных врагов.
- [`scripts/combat/level_manager.gd`](file:///Users/rimes/void-of-oblivion/scripts/combat/level_manager.gd): Трекинг прохождения данжей и уровней кампании для поручений.
- [`scenes/parkour_event/parkour_game.gd`](file:///Users/rimes/void-of-oblivion/scenes/parkour_event/parkour_game.gd): Трекинг завершения уровней паркура.
- [`scripts/data/character_registry.gd`](file:///Users/rimes/void-of-oblivion/scripts/data/character_registry.gd): Регистрация сплеша `dyad.jpg` для `katarina_sky_guardian_memosprite`.
- [`scenes/battle/battle.gd`](file:///Users/rimes/void-of-oblivion/scenes/battle/battle.gd): Кадрирование сплеша Милены и Катарины без искажения пропорций, обновление иконки на шкале действий, обработка волн ассимиляции.
- [`scenes/main_menu/main_menu.gd`](file:///Users/rimes/void-of-oblivion/scenes/main_menu/main_menu.gd): Интеграция вкладок в меню Событий, трекинг Мемори и данжей, запуск отряда ассимиляции.
- [`tests/test_daily_and_assimilation.gd`](file:///Users/rimes/void-of-oblivion/tests/test_daily_and_assimilation.gd): Автотесты новой функциональности.
- [`tests/test_daily_and_assimilation_runner.tscn`](file:///Users/rimes/void-of-oblivion/tests/test_daily_and_assimilation_runner.tscn): Тест-раннер.

## Как проверить
- Запуск тестов: `/Applications/Godot.app/Contents/MacOS/Godot --headless --path . tests/test_daily_and_assimilation_runner.tscn` (Все 10 тестов пройдены успешно)
- Запуск тестов Диады: `/Applications/Godot.app/Contents/MacOS/Godot --headless --path . tests/test_dyad_runner.tscn` (Все 25 тестов пройдены успешно)

## Что осталось / TODO
- Все задачи выполнены в полном объёме.
