# Изменения: Кнопка ускорения боя «2х», иконки сущностей Сангинии и 3 сущности «Заселение!»

## Описание
1. **Кнопка переключения скорости боя «2х»**:
   - В верхней панели боя ([scenes/battle/battle.tscn](file:///Users/rimes/void-of-oblivion/scenes/battle/battle.tscn)) добавлена кнопка `%BtnSpeed` («1x ▶» / «2x ⏩»).
   - Управляет глобальной скоростью движка через `Engine.time_scale` (1.0 или 2.0), что работает как в редакторе, так и в финальном релизном билде игры.
   - Состояние сохраняется в [team_config.gd](file:///Users/rimes/void-of-oblivion/scripts/autoload/team_config.gd) (`battle_speed_2x`) и запоминается между боями.
   - При выходе из боя (`_exit_tree`, возврат в меню/карту) скорость гарантированно сбрасывается в `Engine.time_scale = 1.0`.

2. **Иконки на шкале действий для призываемых сущностей Сангинии**:
   - На шкале действий сущности Сангинии получили индивидуальные иконки:
     - **«Готовьтесь…»** (`sanguinia_prep`): карманные часы из левого верхнего угла сплеш-арта Сангинии (`assets/characters/sanguinia_prep.jpg`).
     - **«Заселение!»** (`sanguinia_settlement`): неоклассическое здание с колоннами правее от часов (`assets/characters/sanguinia_settlement.jpg`).
   - Иконки зарегистрированы в [character_registry.gd](file:///Users/rimes/void-of-oblivion/scripts/data/character_registry.gd) и отцентрированы на карточках шкалы действий в [battle.gd](file:///Users/rimes/void-of-oblivion/scenes/battle/battle.gd) с минимальным отступом (`zoom = 1.05`, `focus_x = 0.5, focus_y = 0.5`).

3. **3 раздельные сущности «Заселение!» на шкале действий**:
   - При использовании Сверхспособности Сангинии ([sanguinia.gd](file:///Users/rimes/void-of-oblivion/scripts/characters/sanguinia.gd)) призываются:
     - 1 сущность **«Готовьтесь…»** (AV 19.0).
     - 3 сущности **«Заселение!»** (AV 20.0, 20.01, 20.02) с элементом Огонь.
   - Удалена дедупликация «Заселение!» из [battle_manager.gd](file:///Users/rimes/void-of-oblivion/scripts/combat/battle_manager.gd) и [action_value_system.gd](file:///Users/rimes/void-of-oblivion/scripts/combat/action_value_system.gd), благодаря чему на шкале действий отображаются все 3 сущности.
   - Каждая сущность «Заселение!» совершает свой ход и наносит по 1 бонус-атаке (суммарно 3 бонус-атаки с трёх последовательных ходов), сбрасывая флаги бонус-атак Ленской перед каждым ударом, активируя комбо.
   - Описания в [level_manager.gd](file:///Users/rimes/void-of-oblivion/scripts/combat/level_manager.gd) и [battle_info_provider.gd](file:///Users/rimes/void-of-oblivion/scripts/ui/battle_info_provider.gd) приведены в соответствие.

## Тестирование
* `tests/test_squad_training_runner.tscn`: 102 / 102 тестов пройдено.
* `tests/test_sanguinia_runner.tscn`: 16 / 16 тестов пройдено.
* `tests/test_character_splashes_runner.tscn`: 58 / 58 тестов пройдено.
