# Задача
Добавление сигнатурного светового конуса Сицир «Течение крови» (5★+, Путь Небытия) и его интеграция в ротацию баннеров, боевое ядро и витрину интерфейса.

## Что сделано
- **Регистрация Светового конуса «Течение крови»** ([`scripts/data/light_cone_registry.gd`](file:///Users/rimes/void-of-oblivion/scripts/data/light_cone_registry.gd), [`scripts/data/character_registry.gd`](file:///Users/rimes/void-of-oblivion/scripts/data/character_registry.gd)):
  - Зарегистрирован 5★+ конус `flow_of_blood` ("Течение крови") для Пути Небытия (`CombatConstants.Path.NIHILITY`).
  - Указан как сигнатурный конус Сицир в `LIGHT_CONE_SIGNATURES` и добавлен в персональные рекомендации Сицир.
- **Интеграция в систему баннеров и магазин** ([`scripts/network/banner_rotation_manager.gd`](file:///Users/rimes/void-of-oblivion/scripts/network/banner_rotation_manager.gd), [`scripts/network/banner_service.gd`](file:///Users/rimes/void-of-oblivion/scripts/network/banner_service.gd), [`scenes/main_menu/main_menu.gd`](file:///Users/rimes/void-of-oblivion/scenes/main_menu/main_menu.gd)):
  - В `EVENT_CHARACTERS` Сицир привязана к `cone_id: "flow_of_blood"`.
  - Добавлен баннер оружия `flow_of_blood` в `CONE_BANNERS`, `DEFAULT_BANNERS` и `BANNERS` (появляется в ротации вместе с Сицир).
- **Боевая механика конуса** ([`scripts/combat/battle_manager.gd`](file:///Users/rimes/void-of-oblivion/scripts/combat/battle_manager.gd), [`scripts/characters/sicir.gd`](file:///Users/rimes/void-of-oblivion/scripts/characters/sicir.gd)):
  - **Крит. шанс**: +22% при инициализации эффектов светового конуса (`_init_light_cone_effects`).
  - **Бонус урона Базовой и Усиленной Базовой атаки**: +60% урона по противникам со сниженной силой атаки (`atk_buff_percent < 0`, стаки Свинцовой бури `sicir_zone_atk_debuff_count > 0` или мета `atk_reduction` / `atk_down`).
  - **Стаки Силы Атаки от Бонус-атак**: проведение бонус-атаки (FUA) владельцем даёт +5% СА за стак, складывается до 14 раз (максимум +70% СА).
  - Учтён множитель СА в `calc_dmg` и `get_effective_atk_complete`.
  - Защита от дублирования стаков в рамках одной FUA-атаки по нескольким целям (`flow_of_blood_credited_this_fua` с очисткой при завершении действия).
- **Интерфейс боя** ([`scripts/ui/battle_info_provider.gd`](file:///Users/rimes/void-of-oblivion/scripts/ui/battle_info_provider.gd), [`scenes/battle/battle.gd`](file:///Users/rimes/void-of-oblivion/scenes/battle/battle.gd)):
  - Отображение статуса в окне Инфо: `Течение крови (xN): СА +M%`.
  - Отображение бейджа стаков на боевой карточке владельца: `Течение крови xN`.
- **Автоматические тесты** ([`tests/test_sicir.gd`](file:///Users/rimes/void-of-oblivion/tests/test_sicir.gd)):
  - Добавлен тест `test_flow_of_blood_light_cone` (проверка данных в реестре, +22% КШ, +60% урона базовой атаки по цели с дебаффом СА, накопление 14 стаков FUA до +70% СА и их отражение в эффективной СА).

## Изменённые файлы
- [`scripts/data/light_cone_registry.gd`](file:///Users/rimes/void-of-oblivion/scripts/data/light_cone_registry.gd): регистрация конуса `flow_of_blood`.
- [`scripts/data/character_registry.gd`](file:///Users/rimes/void-of-oblivion/scripts/data/character_registry.gd): сигнатура и рекомендации Сицир.
- [`scripts/network/banner_rotation_manager.gd`](file:///Users/rimes/void-of-oblivion/scripts/network/banner_rotation_manager.gd): связка баннера Сицир и баннера конуса.
- [`scripts/network/banner_service.gd`](file:///Users/rimes/void-of-oblivion/scripts/network/banner_service.gd): регистрация в дефолтных баннерах.
- [`scenes/main_menu/main_menu.gd`](file:///Users/rimes/void-of-oblivion/scenes/main_menu/main_menu.gd): регистрация баннера конуса в UI меню.
- [`scripts/combat/battle_manager.gd`](file:///Users/rimes/void-of-oblivion/scripts/combat/battle_manager.gd): пассивки конуса (+22% КШ, +60% урона базовой атаки по целям со сниженной СА, +5% СА до 14 раз от FUA).
- [`scripts/characters/sicir.gd`](file:///Users/rimes/void-of-oblivion/scripts/characters/sicir.gd): оборачивание FUA действий в экшен-фрейм.
- [`scripts/ui/battle_info_provider.gd`](file:///Users/rimes/void-of-oblivion/scripts/ui/battle_info_provider.gd): описание баффа в инфо.
- [`scenes/battle/battle.gd`](file:///Users/rimes/void-of-oblivion/scenes/battle/battle.gd): бейдж стаков на карточке персонажа.
- [`tests/test_sicir.gd`](file:///Users/rimes/void-of-oblivion/tests/test_sicir.gd): 20 тестов, включая `test_flow_of_blood_light_cone`.

## Как проверить
- Запуск тестов:
  ```bash
  /Applications/Godot.app/Contents/MacOS/Godot --headless --path . tests/test_sicir_runner.tscn
  ```
- Ожидаемый результат:
  `ИТОГИ ТЕСТИРОВАНИЯ: УСПЕШНО: 20 | ОШИБОК: 0` (код возврата 0).

## Что осталось / TODO
- Все требования выполнены в полном объёме.
