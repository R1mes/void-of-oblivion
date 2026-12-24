# Задача: Исправление багов (Талант Эго, Ежедневные поручения, Мемори, Награды ассимиляции, Сферы духов памяти)

## Что сделано
1. **Талант Эго Марины**:
   - В [`scripts/ui/battle_info_provider.gd`](file:///Users/rimes/void-of-oblivion/scripts/ui/battle_info_provider.gd): описание баффа «• Талант Эго» теперь добавляется духам памяти строго при наличии живой Марины • Хранителя небес в команде и активного духа Эго на поле боя.
   - В [`scripts/combat/battle_manager.gd`](file:///Users/rimes/void-of-oblivion/scripts/combat/battle_manager.gd): в `start_battle()` добавлен вызов `memosprites.clear()`, предотвращающий перенос духов памяти из предыдущих боёв.

2. **Кнопка «Забрать награду» в Ежедневных поручениях**:
   - В [`scripts/ui/daily_events_ui.gd`](file:///Users/rimes/void-of-oblivion/scripts/ui/daily_events_ui.gd): кнопке сбора присвоено явное имя `BtnClaim`, полосе прогресса `ProgressBar`, метке `ProgressLabel`.
   - В `refresh_daily_quests_content()` исправлен поиск `find_child("BtnClaim")` (ранее `find_child("Button")` возвращал `null` из-за генерации Godot имени `@Button@...`), обновляются текст прогресса `X / Y`, состояние и текст кнопки, обновляются валюты и проигрывается звук сбора.

3. **Задание Мемори в Ежедневных поручениях**:
   - В [`scripts/combat/daily_quest_manager.gd`](file:///Users/rimes/void-of-oblivion/scripts/combat/daily_quest_manager.gd): заголовок задания уточнён на `«Сыграйте в Мемори (мини-игра или Зал воспоминаний)»`.
   - В [`scenes/battle/battle.gd`](file:///Users/rimes/void-of-oblivion/scenes/battle/battle.gd) и [`scenes/main_menu/main_menu.gd`](file:///Users/rimes/void-of-oblivion/scenes/main_menu/main_menu.gd): прогресс засчитывается как при запуске/прохождении мини-игры Краснодар Мемори, так и при старте/завершении битвы в Зале воспоминаний (`memory_hall_*`).

4. **Монеты Звёздной ассимиляции и иконка**:
   - В [`scripts/combat/stellar_assimilation_manager.gd`](file:///Users/rimes/void-of-oblivion/scripts/combat/stellar_assimilation_manager.gd): награды монет для уровней 1–5 снижены ровно в 10 раз (100, 150, 200, 250, 400 вместо 1000–4000).
   - В [`scripts/ui/daily_events_ui.gd`](file:///Users/rimes/void-of-oblivion/scripts/ui/daily_events_ui.gd), [`scenes/main_menu/main_menu.gd`](file:///Users/rimes/void-of-oblivion/scenes/main_menu/main_menu.gd) и [`scenes/battle/battle.gd`](file:///Users/rimes/void-of-oblivion/scenes/battle/battle.gd): глиф монеты заменён на стандартную иконку `💰` с надписью `Монет`, совпадающую с магазином и главным меню.

5. **Бонус элементального урона со сфер для духов памяти**:
   - В [`scripts/combat/memosprite/memosprite.gd`](file:///Users/rimes/void-of-oblivion/scripts/combat/memosprite/memosprite.gd) и [`scripts/combat/memosprite/memosprite_system.gd`](file:///Users/rimes/void-of-oblivion/scripts/combat/memosprite/memosprite_system.gd): при призыве и воскрешении дух памяти копирует мету бонусов стихийного урона (`relic_*_dmg_bonus`, `relic_elemental_type`) от владельца.
   - В [`scripts/combat/battle_manager.gd`](file:///Users/rimes/void-of-oblivion/scripts/combat/battle_manager.gd): в формуле `calc_dmg` при расчёте `elem_dmg_bonus` для духа памяти проверяются как мета духа, так и мета его владельца.
   - В [`scripts/ui/battle_info_provider.gd`](file:///Users/rimes/void-of-oblivion/scripts/ui/battle_info_provider.gd): в тултипе/статусах боя духа памяти выводится бафф планарной сферы: `«• Планарная сфера (от владельца): Бонус <стихия> урона +19%»`.

## Изменённые файлы
- [`scripts/ui/battle_info_provider.gd`](file:///Users/rimes/void-of-oblivion/scripts/ui/battle_info_provider.gd)
- [`scripts/combat/battle_manager.gd`](file:///Users/rimes/void-of-oblivion/scripts/combat/battle_manager.gd)
- [`scripts/ui/daily_events_ui.gd`](file:///Users/rimes/void-of-oblivion/scripts/ui/daily_events_ui.gd)
- [`scripts/combat/daily_quest_manager.gd`](file:///Users/rimes/void-of-oblivion/scripts/combat/daily_quest_manager.gd)
- [`scripts/combat/stellar_assimilation_manager.gd`](file:///Users/rimes/void-of-oblivion/scripts/combat/stellar_assimilation_manager.gd)
- [`scripts/combat/memosprite/memosprite.gd`](file:///Users/rimes/void-of-oblivion/scripts/combat/memosprite/memosprite.gd)
- [`scripts/combat/memosprite/memosprite_system.gd`](file:///Users/rimes/void-of-oblivion/scripts/combat/memosprite/memosprite_system.gd)
- [`scenes/battle/battle.gd`](file:///Users/rimes/void-of-oblivion/scenes/battle/battle.gd)
- [`scenes/main_menu/main_menu.gd`](file:///Users/rimes/void-of-oblivion/scenes/main_menu/main_menu.gd)
- [`tests/test_batch_fixes_v2.gd`](file:///Users/rimes/void-of-oblivion/tests/test_batch_fixes_v2.gd)
- [`tests/test_batch_fixes_v2_runner.tscn`](file:///Users/rimes/void-of-oblivion/tests/test_batch_fixes_v2_runner.tscn)
- [`AGENTS.md`](file:///Users/rimes/void-of-oblivion/AGENTS.md)

## Как проверить
- Запуск тестов:
  `/Applications/Godot.app/Contents/MacOS/Godot --headless --path . tests/test_batch_fixes_v2_runner.tscn`
- Ожидаемый результат: 5 / 5 [PASS]
