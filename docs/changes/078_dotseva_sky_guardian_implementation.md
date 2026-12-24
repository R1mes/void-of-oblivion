# Задача
Реализация нового 4★ персонажа: Доцева • Хранитель небес (Гармония, Огненный)

## Что сделано
- **Класс способностей персонажа**: Создан `scripts/characters/dotseva_sky_guardian.gd` (`DotsevaSkyGuardianAbilities`) со всеми характеристиками и механиками:
  - **Базовая атака**: 80% СА огненного урона (+1 ОН, +20 энергии). Э2 увеличивает наносимый базовой атакой урон на `(Скорость * 0.25)%`.
  - **Навык Q (1 ОН)**: Применяется только на Хранителей небес. Продвигает действие выбранного Хранителя небес на 50% и увеличивает наносимый им урон на 50% на 1 ход. След 2: если у союзника есть призванный дух памяти, его действие также продвигается на 50%.
  - **Навык E (2 ОН)**: Входит в состояние «Благословение Эмпирейцев» на 3 хода (длительность уменьшается на 1 в начале каждого хода Доцевой). Сила атаки всех Хранителей небес повышается на 30% от СА Доцевой + 100. След 1: при действии любого союзника или его духа памяти действие Доцевой продвигается на 5%. Э1: получаемый Доцевой урон снижается на 15%.
  - **Сверхспособность (140 энергии)**: Накладывает на выбранного союзника статус «Вознесись, павшая звезда» на 2 хода (+12% скорости). Для Хранителя небес дополнительно повышает СА на 40% от СА Доцевой + 180 и восстанавливает 1 ОН. Э4: сопротивление эффектам цели +30%. Э6: статус передается призванному духу памяти и спадает вместе со статусом владельца.
  - **Талант**: За каждые 10 ед. скорости свыше базовой (104) увеличивает ВЭ Доцевой на 2% (макс. +16% ВЭ). При ультимейте заливает 20 энергии союзнику с наименьшим значением энергии.
  - **След 3**: За каждого другого Хранителя небес в команде скорость Доцевой повышается на 5%.
  - **Техника**: В начале боя увеличивает наносимый всеми Хранителями небес урон на 15% на 2 хода.
- **Интеграция во фракции и реестры**:
  - `scripts/combat/faction_system.gd`: Добавлен `dotseva_sky_guardian` в `sky_guardians.members`.
  - `scripts/data/character_registry.gd`: Зарегистрирована Доцева • Хранитель небес, рекомендации конусов и реликвий, сплеш-арт `dotseva.jpg`.
  - `scenes/main_menu/main_menu.gd`: Добавлена в магазин за 480 монет (как 4★ персонаж), пул 4★ (`pool_4c`), описания эйдолонов, фабрику создания персонажа.
  - `scenes/team_setup/team_setup.gd`: Подключено создание персонажа в отряд.
  - `scripts/combat/battle_manager.gd`: Подключены обработка техники, продвижение AV (След 1), баффы СА, восстановление энергии с учетом таланта ВЭ, расход ОН, создание боевой единицы.
  - `scenes/battle/battle.gd`: Подключен таргетинг (Навык Q — только союзники-Хранители небес, Ультимейт — союзники, Навык E — селф), предзагружен скрипт.
  - `scripts/combat/damage_calculator.gd`: Подключено снижение получаемого урона для Э1 (0.85x).
  - `scripts/ui/battle_info_provider.gd`: Добавлены тултипы описания способностей и активных статусов.
- **Автотесты**: Создан сьют `tests/test_dotseva_sky_guardian.gd` и раннер `tests/test_dotseva_sky_guardian_runner.tscn`, покрывающий все 8 ключевых сценариев.

## Изменённые файлы
- [`scripts/characters/dotseva_sky_guardian.gd`](file:///Users/rimes/void-of-oblivion/scripts/characters/dotseva_sky_guardian.gd): Класс `DotsevaSkyGuardianAbilities`
- [`scripts/combat/faction_system.gd`](file:///Users/rimes/void-of-oblivion/scripts/combat/faction_system.gd): Регистрация персонажа во фракции Хранителей небес
- [`scripts/data/character_registry.gd`](file:///Users/rimes/void-of-oblivion/scripts/data/character_registry.gd): Регистрация в реестре персонажей
- [`scenes/main_menu/main_menu.gd`](file:///Users/rimes/void-of-oblivion/scenes/main_menu/main_menu.gd): Добавление в пул 4★, магазин за 480 монет, описания эйдолонов
- [`scenes/team_setup/team_setup.gd`](file:///Users/rimes/void-of-oblivion/scenes/team_setup/team_setup.gd): Создание отряда с Доцевой
- [`scripts/combat/battle_manager.gd`](file:///Users/rimes/void-of-oblivion/scripts/combat/battle_manager.gd): Боевая интеграция, тики статусов, баффы, продвижения AV
- [`scenes/battle/battle.gd`](file:///Users/rimes/void-of-oblivion/scenes/battle/battle.gd): UI таргетинга и кнопок способностей
- [`scripts/combat/damage_calculator.gd`](file:///Users/rimes/void-of-oblivion/scripts/combat/damage_calculator.gd): Э1 снижение урона
- [`scripts/ui/battle_info_provider.gd`](file:///Users/rimes/void-of-oblivion/scripts/ui/battle_info_provider.gd): Описания способностей и статусов
- [`tests/test_dotseva_sky_guardian.gd`](file:///Users/rimes/void-of-oblivion/tests/test_dotseva_sky_guardian.gd): Тестовый сьют
- [`tests/test_dotseva_sky_guardian_runner.tscn`](file:///Users/rimes/void-of-oblivion/tests/test_dotseva_sky_guardian_runner.tscn): Тестовый раннер

## Как проверить
- Запуск тестов Доцевой: `/Applications/Godot.app/Contents/MacOS/Godot --headless --path . tests/test_dotseva_sky_guardian_runner.tscn`
- Ожидаемый результат: `ИТОГИ ТЕСТИРОВАНИЯ: УСПЕШНО: 8 | ОШИБОК: 0`
- Запуск тестов Сицир: `/Applications/Godot.app/Contents/MacOS/Godot --headless --path . tests/test_sicir_runner.tscn`
- Ожидаемый результат: `ИТОГИ ТЕСТИРОВАНИЯ: УСПЕШНО: 23 | ОШИБОК: 0`

## Что осталось / TODO
- Все требования задания полностью реализованы и протестированы.
