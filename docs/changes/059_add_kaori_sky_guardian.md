# Задача
Реализация нового легендарного персонажа Брейкера: **Каори • Хранитель небес ★★★★★+ (5★+)** (Огненный, Путь Памяти, фракции «Хранители небес» и «Свечение»).

## Что сделано
- **Создан скрипт способностей**: [`scripts/characters/kaori_sky_guardian.gd`](file:///Users/rimes/void-of-oblivion/scripts/characters/kaori_sky_guardian.gd):
  - `create_unit(eidolon: int)`: базовая инициализация персонажа (HP: 2600, СА: 1850, Защита: 700, СКР: 108, ЭП: 80%, Энергия: 180).
  - `create_kiki_definition()`: определение Духа Памяти Кики (СКР = 35% от Каори, макс. ХП = 66% от Каори + 720, наследование всех боевых характеристик).
  - `execute_basic_attack()`: 100% СА огненного урона по цели, срез 10 стойкости (+1 ОН, +20 ЭН).
  - `execute_skill_q()`: одиночная атака `(0.2 * ЭП + 200%)` от СА Каори, срез 30 стойкости, наложение огненной уязвимости на 2 хода и уникального статуса «Тысячегранная призма». При E1 не расходует очки навыков.
  - `trigger_prism_extra_hit()`: атаки Каори или Кики по цели с «Тысячегранной призмой» наносят доп. огненный урон 30% СА Каори и срезают 10 стойкости вне зависимости от уязвимости.
  - `execute_skill_e()`: требует 1 заряд «Проводник света». Призывает Кики либо восстанавливает ей 40% макс. ХП + 300 (+30 ЭН).
  - `execute_ultimate()` (180 ЭН): призывает Кики, а если она уже на поле боя — проводит Совместную атаку (Каори: 100% СА и 10 стойкости, Кики: `(0.5 * ЭП + 100%)` СА и 40 стойкости с игнорированием типов уязвимостей).
  - `execute_kiki_skill()` («Кики бежит на помощь!»): групповая атака (центр: `(140 + 0.5 * ЭП)%` СА и 30 стойкости; соседи: 70% СА и 10 стойкости).
  - `on_kiki_attack_prism_target()`: атака по цели с призмой разгоняет скорость Кики на +55 (до 5 раз, макс. +275).
  - `apply_kiki_trace2_super_break()` (След 2): при ЭП Кики >= 150%/300% урон стойкости по пробитым целям конвертируется в 100%/150% урона Суперпробития.
  - `on_enemy_weakness_broken()`: Талант Каори восстанавливает 5 энергии и 5% макс. ХП + 120 при пробитии Каори или Кики. При пробитии другим союзником Кики наносит врагу `(0.2 * ЭП)%` СА. При пробитии стойкости Кики во время своего хода или совместной атаки наносит `(0.8 * ЭП)%` СА и получает 1 уровень «Проводник света» (макс. 3, каждый +20% к ЭП Кики).
  - `apply_technique()`: атакующая техника внедряет огненную уязвимость на 2 хода, наносит `(ЭП * 0.3)%` СА и снижает 20 стойкости всем врагам.
  - Эйдолоны:
    - E1: игнорирование 15% защиты Каори и Кики, Навык Q не тратит ОН.
    - E2: победа над противником или пробитие стойкости Навыком духа памяти или Совместной атакой даёт Кики 1 дополнительный ход (1 раз за ход).
    - E4: Кики игнорирует любые эффекты контроля, при попытке наложения продвигает своё действие на 50%.
    - E6: +20% огненного RES PEN для Каори и Кики, пока Кики жива. При СКР Кики > 160/240/320 наносимый урон +10%/30%/60%, урон пробития +5%/15%/30%.
- **Интеграция в боевое ядро**:
  - [`scripts/combat/combat_unit.gd`](file:///Users/rimes/void-of-oblivion/scripts/combat/combat_unit.gd): в `get_effective_be()` добавлены расчёты стаков «Проводник света» (+20% за стак) и Следа 3 (+0.8% ЭП за каждые 10 СА Кики выше 1800).
  - [`scripts/combat/toughness_system.gd`](file:///Users/rimes/void-of-oblivion/scripts/combat/toughness_system.gd): вызов обработчиков пробития `KaoriSkyGuardianAbilities.on_enemy_weakness_broken()` и перехват контроля E4 в `_apply_break_status()`.
  - [`scripts/combat/damage_calculator.gd`](file:///Users/rimes/void-of-oblivion/scripts/combat/damage_calculator.gd): учёт Следа 1 (+30% урона Пробития и Суперпробития по «Тысячегранной призме»), E1 (15% игнора защиты), E6 (20% Fire RES PEN и пороги скорости Кики 160/240/320).
  - [`scripts/combat/battle_manager.gd`](file:///Users/rimes/void-of-oblivion/scripts/combat/battle_manager.gd): фабрика создания юнита, привязка базовой атаки, Q, E, Ультимейта, Атакующей техники, тикания 2-ходовой огненной уязвимости, типа действий в `get_action_type()`, сброса лимита доп. хода E2 и вспомогательных геттеров `get_kaori_sky_guardian_unit()` / `get_kiki_memosprite()`.
  - [`scripts/combat/memosprite/memosprite_ai.gd`](file:///Users/rimes/void-of-oblivion/scripts/combat/memosprite/memosprite_ai.gd): приоритизация врагов со статусом «Тысячегранная призма» при авто-выборе цели Кики.
  - [`scripts/combat/memosprite/memosprite_system.gd`](file:///Users/rimes/void-of-oblivion/scripts/combat/memosprite/memosprite_system.gd): проверка иммунитета к эффектам контроля E4 Кики при обработке хода.
  - [`scripts/combat/faction_system.gd`](file:///Users/rimes/void-of-oblivion/scripts/combat/faction_system.gd): регистрация `kaori_sky_guardian` во фракциях «Хранители небес» и «Свечение».
  - [`scripts/data/character_registry.gd`](file:///Users/rimes/void-of-oblivion/scripts/data/character_registry.gd): добавление описания, рекомендуемых союзников, конусов, реликвий и советов.
  - [`scripts/ui/battle_info_provider.gd`](file:///Users/rimes/void-of-oblivion/scripts/ui/battle_info_provider.gd): описания всех способностей, следов, эйдолонов, баффов «Проводник света» и дебаффов «Тысячегранная призма».
  - [`scenes/battle/battle.gd`](file:///Users/rimes/void-of-oblivion/scenes/battle/battle.gd): динамическая настройка кнопок Навыка Q (0/1 ОН) и Навыка E (требует 1 заряд «Проводник света»).
  - [`AGENTS.md`](file:///Users/rimes/void-of-oblivion/AGENTS.md): добавлена команда запуска автотестов Каори.
- **Тестирование**:
  - Создан полный сьют автоматических тестов: [`tests/test_kaori_sky_guardian.gd`](file:///Users/rimes/void-of-oblivion/tests/test_kaori_sky_guardian.gd) и сцена-раннер [`tests/test_kaori_runner.tscn`](file:///Users/rimes/void-of-oblivion/tests/test_kaori_runner.tscn) (19 тестов, 100% PASS).
  - Интеграция в сьют сплеш-артов: [`tests/test_character_splashes.gd`](file:///Users/rimes/void-of-oblivion/tests/test_character_splashes.gd) (58 тестов, 100% PASS).
- **Полировка и устранение замечаний**:
  - **Навык Q**: в [`scenes/battle/battle.gd`](file:///Users/rimes/void-of-oblivion/scenes/battle/battle.gd) добавлен переход в режим выбора врага (`_target_mode = "skill"`, `_set_target_buttons_visible(true, false)`), а в `KaoriSkyGuardianAbilities.execute_skill_q` добавлен защитный авто-выбор цели при `target == null`.
  - **Баннеры**: Каори добавлена в ивентовые баннеры [`scripts/network/banner_service.gd`](file:///Users/rimes/void-of-oblivion/scripts/network/banner_service.gd) и [`scenes/main_menu/main_menu.gd`](file:///Users/rimes/void-of-oblivion/scenes/main_menu/main_menu.gd) (`BANNERS`, `EIDOLON_DESCRIPTIONS`, `SHOP_PRICES`, `_create_unit_for_menu`), а также в [`scenes/team_setup/team_setup.gd`](file:///Users/rimes/void-of-oblivion/scenes/team_setup/team_setup.gd).
  - **Реликвии и рекомендации**: Каори добавлена в список подходящих союзников для сетов «Замурованный под руинами штаб» (`ruins_hq`) и «Перебежчик тёмной стороны» (`dark_side_defector`), а у Ленской • Хранитель небес Каори указана лучшим союзником.
  - **Метка «Тысячегранная призма»**: реализован класс `KaoriPrismMarkOverlay` в [`scenes/battle/battle.gd`](file:///Users/rimes/void-of-oblivion/scenes/battle/battle.gd). Во время хода Каори или Кики над врагом с призмой парит радужный полупрозрачный кристалл с мягким свечением и покачиванием; при наведении курсора на карточку врага метка плавно проявляется (альфа 0.95), увеличивая яркость граней и создавая орбитальные искорки.
  - **Сверхспособность**: при призыве Кики через ультимейт её действие продвигается на 40% вперед (`MemospriteSystem.advance_action(kiki, 40.0, bm)`). Описание обновлено в коде способностей и в [`scripts/ui/battle_info_provider.gd`](file:///Users/rimes/void-of-oblivion/scripts/ui/battle_info_provider.gd).
  - **Обновление сплеш-арта и шкалы действий**: в [`assets/characters/kaori_sky_guardian.jpg`](file:///Users/rimes/void-of-oblivion/assets/characters/kaori_sky_guardian.jpg) установлен новый сплеш-арт. В генераторе иконок шкалы действий пересчитано позиционирование под новое положение героев: Кики (`focus_x = 0.75, focus_y = 0.58, zoom = 3.1`), Каори (`focus_x = 0.47, focus_y = 0.32, zoom = 3.4`).

## Изменённые файлы
- [`scripts/characters/kaori_sky_guardian.gd`](file:///Users/rimes/void-of-oblivion/scripts/characters/kaori_sky_guardian.gd): класс боевых способностей Каори и Кики, логика продвижения действия Кики на 40% при вызове ультой.
- [`scripts/combat/combat_unit.gd`](file:///Users/rimes/void-of-oblivion/scripts/combat/combat_unit.gd): динамический расчёт статов Кики в `get_effective_be()`.
- [`scripts/combat/toughness_system.gd`](file:///Users/rimes/void-of-oblivion/scripts/combat/toughness_system.gd): интеграция таланта пробития и иммунитета контроля E4.
- [`scripts/combat/damage_calculator.gd`](file:///Users/rimes/void-of-oblivion/scripts/combat/damage_calculator.gd): множители урона пробития, игнорирования защиты и Fire RES PEN.
- [`scripts/combat/battle_manager.gd`](file:///Users/rimes/void-of-oblivion/scripts/combat/battle_manager.gd): управление жизненным циклом персонажа, ходами и способностями.
- [`scripts/combat/memosprite/memosprite_ai.gd`](file:///Users/rimes/void-of-oblivion/scripts/combat/memosprite/memosprite_ai.gd): приоритет цели с «Тысячегранной призмой».
- [`scripts/combat/memosprite/memosprite_system.gd`](file:///Users/rimes/void-of-oblivion/scripts/combat/memosprite/memosprite_system.gd): иммунитет к контролю Кики при старте хода.
- [`scripts/combat/faction_system.gd`](file:///Users/rimes/void-of-oblivion/scripts/combat/faction_system.gd): членство в «Хранителях небес» и «Свечении».
- [`scripts/data/character_registry.gd`](file:///Users/rimes/void-of-oblivion/scripts/data/character_registry.gd): запись в реестре персонажей, сплеш-пути, союзники и подходящие сеты реликвий.
- [`scripts/network/banner_service.gd`](file:///Users/rimes/void-of-oblivion/scripts/network/banner_service.gd): регистрация баннера Каори в DEFAULT_BANNERS.
- [`scenes/main_menu/main_menu.gd`](file:///Users/rimes/void-of-oblivion/scenes/main_menu/main_menu.gd): баннер в меню, описания эйдолонов, фабрика меню.
- [`scenes/team_setup/team_setup.gd`](file:///Users/rimes/void-of-oblivion/scenes/team_setup/team_setup.gd): фабрика создания юнита в отряде.
- [`scripts/ui/battle_info_provider.gd`](file:///Users/rimes/void-of-oblivion/scripts/ui/battle_info_provider.gd): тултипы и текстовые провайдеры (включая обновленное описание сверхспособности).
- [`scenes/battle/battle.gd`](file:///Users/rimes/void-of-oblivion/scenes/battle/battle.gd): логика кнопок боя, оверлей радужного кристалла `KaoriPrismMarkOverlay`, обновленный кроп шкалы действий для Каори и Кики.
- [`assets/characters/kaori_sky_guardian.jpg`](file:///Users/rimes/void-of-oblivion/assets/characters/kaori_sky_guardian.jpg): обновленный сплеш-арт персонажа.
- [`AGENTS.md`](file:///Users/rimes/void-of-oblivion/AGENTS.md): обновлён список тестов проекта.
- [`tests/test_kaori_sky_guardian.gd`](file:///Users/rimes/void-of-oblivion/tests/test_kaori_sky_guardian.gd): юнит-тесты персонажа (19 тестов).
- [`tests/test_kaori_runner.tscn`](file:///Users/rimes/void-of-oblivion/tests/test_kaori_runner.tscn): тестовый раннер Godot.
- [`tests/test_character_splashes.gd`](file:///Users/rimes/void-of-oblivion/tests/test_character_splashes.gd): интеграционные тесты сплеш-артов и баннеров.

## Как проверить
- Запуск тестов Каори:
  `/Applications/Godot.app/Contents/MacOS/Godot --headless --path . tests/test_kaori_runner.tscn`
  Ожидаемый результат: `19 / 19 (Ошибок: 0)`
- Проверка сплеш-артов и баннеров:
  `/Applications/Godot.app/Contents/MacOS/Godot --headless --path . tests/test_character_splashes_runner.tscn`
  Ожидаемый результат: `58 / 58 (Ошибок: 0)`
- Проверка регрессий (Марина, Ленская, Пробитие, Memosprites):
  `/Applications/Godot.app/Contents/MacOS/Godot --headless --path . tests/test_marina_runner.tscn`
  `/Applications/Godot.app/Contents/MacOS/Godot --headless --path . tests/test_lenskaya_runner.tscn`
  `/Applications/Godot.app/Contents/MacOS/Godot --headless --path . tests/test_break_runner.tscn`
  `/Applications/Godot.app/Contents/MacOS/Godot --headless --path . tests/test_runner.tscn`
  Ожидаемый результат: все тесты завершаются с кодом 0 и статусом PASS.

## Что осталось / TODO
- Все три пункта исправлений успешно выполнены и подтверждены автоматическими тестами.
  `/Applications/Godot.app/Contents/MacOS/Godot --headless --path . tests/test_runner.tscn`
  Ожидаемый результат: все тесты завершаются с кодом 0 и статусом PASS.

## Что осталось / TODO
- Все замечания устранены, сплеш-арт интегрирован, кроп настроен, тесты успешно пройдены.
