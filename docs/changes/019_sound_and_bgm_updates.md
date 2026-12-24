# Обновление 019: Аудиоэффекты боя, фоновая музыка меню и босса, геометрия шкалы действий, экран загрузки, фон боя

## 1. Геометрия цифр индекса действия (AV) на шкале действий
- В [`scenes/battle/battle.gd`](file:///Users/rimes/void-of-oblivion/scenes/battle/battle.gd) скорректировано позиционирование и параметры метки `lbl_av`:
  - `offset_top = -16.0`, `offset_bottom = -2.0` при пресете `PRESET_BOTTOM_WIDE`.
  - `outline_size = 1` для аккуратного контура без визуального перекрытия и зарезания.
  - Нижний край шрифта и обводка теперь имеют безопасный отступ 2-3 px от нижней границы карточки (`card_h = 50.0`), предотвращая обрезание цифр ("0", "9", "10", "21") из-за `clip_contents = true`.

## 2. Звуковой эффект получения урона и настройка отключения
- Добавлен ассет `assets/audio/undertale_damage_taken.mp3`.
- В [`scenes/battle/battle.gd`](file:///Users/rimes/void-of-oblivion/scenes/battle/battle.gd) реализован метод `_play_damage_sfx()`:
  - Выделенный `AudioStreamPlayer` ("DamageSFXPlayer") с `max_polyphony = 4` и мягкой громкостью `-14.0 dB`.
  - Дросселирование с интервалом не чаще 35 мс для предотвращения акустической перегрузки при одновременном уроне по нескольким целям.
  - Подключен в `_on_combat_text_spawned()` для всех случаев урона союзникам и противникам.
- В настройках игры добавлена опция отключения звуков урона:
  - В [`scripts/autoload/team_config.gd`](file:///Users/rimes/void-of-oblivion/scripts/autoload/team_config.gd) добавлено свойство `damage_sfx_enabled: bool = true` с сохранением в JSON и сериализацией.
  - В окне настроек (`_show_settings_dialog` в [`scenes/main_menu/main_menu.gd`](file:///Users/rimes/void-of-oblivion/scenes/main_menu/main_menu.gd)) добавлен переключатель `CheckButton`: «Звуковые эффекты получения урона (SFX)».
  - В `_play_damage_sfx()` добавлена проверка `if not TeamConfig.damage_sfx_enabled: return`.

## 3. Звуковой эффект при гибели персонажа
- Добавлен ассет `assets/audio/fa4811c6c7e5a78.mp3` (и его алиас `assets/audio/character_death.mp3`).
- В [`scenes/battle/battle.gd`](file:///Users/rimes/void-of-oblivion/scenes/battle/battle.gd) реализован метод `_play_character_death_sfx()`:
  - Громкость выставлена на комфортный уровень `-8.0 dB`.
  - Подключен через сигнал `unit.died` для персонажей-союзников и продублирован проверкой в `_refresh_unit_panel()`.
  - Метаданные `death_sfx_played` гарантируют однократное воспроизведение на одну гибель героя.

## 4. Разделение фоновой музыки меню и экран загрузки
- В [`scenes/main_menu/main_menu.gd`](file:///Users/rimes/void-of-oblivion/scenes/main_menu/main_menu.gd) реализовано четкое разделение треков:
  - Стартовый титульный экран (`"main"`): играет `Silent Gambit` (`res://assets/audio/silent_gambit.mp3`).
  - Внутреннее меню игры (`"hub"`, инвентарь, магазин, персонажи, испытания и т.д.): играет `Spellbound Dreamscape` (`res://assets/audio/spellbound_dreamscape.mp3`).
- **Экран загрузки при нажатии «Начать игру»**:
  - Метод `_start_game_with_loading_screen()` открывает оверлей с космическим оформлением.
  - Показывает карточку «💡 ЗНАЕТЕ ЛИ ВЫ?» со случайным фактом/советом о боевых механиках игры из пула `GAMEPLAY_FACTS`.
  - Длится случайно от 4.0 до 7.5 секунд.
  - Реализована динамическая полоска загрузки: не просто линейное движение, а чередование рывков, естественных замедлений и остановок (пауз), имитирующих загрузку игровых ассетов.
  - Во время экрана загрузки продолжает играть трек главного меню `Silent Gambit`.
  - **Устранено мелькание титульного экрана**: при старте загрузки контейнер `main_center_container` сразу скрывается (`visible = false`), а переход на экран `_show_screen("hub")` и переключение музыки на `Spellbound Dreamscape` производятся *до* начала растворения непрозрачного оверлея. Экран загрузки растворяется непосредственно над открытым хабом без единого кадра главного меню.

## 5. Задний фон боя с глубоким затемнением
- Загружен и импортирован атмосферный неоновый арт в [`assets/battle_bg/battle_background.jpg`](file:///Users/rimes/void-of-oblivion/assets/battle_bg/battle_background.jpg).
- В [`scenes/battle/battle.gd`](file:///Users/rimes/void-of-oblivion/scenes/battle/battle.gd) добавлен метод `_init_battle_background()`:
  - Создает `TextureRect` («BattleCityBackground») в режиме `STRETCH_KEEP_ASPECT_COVERED`.
  - Текстура затемнена и приглушена по цветности (`modulate = Color(0.38, 0.35, 0.44, 1.0)`).
  - Поверх наложен глубокий сглаживающий слой `ColorRect` («BattleBgDarkOverlay») с цветом `Color(0.01, 0.02, 0.05, 0.50)`.
  - В результате неоновые огни и мокрый асфальт мягко читаются на фоне, но не отвлекают и обеспечивают высокую контрастность для карточек персонажей, полосок HP, урона и шкалы ходов.

## 6. Фоновая музыка битвы с Сёдзи: Воплощение Зависти
- Добавлен ассет `assets/audio/the_final_overlord.mp3`.
- В [`scenes/battle/battle.gd`](file:///Users/rimes/void-of-oblivion/scenes/battle/battle.gd):
  - Константа `BGM_SHOJI_VZ_PATH = "res://assets/audio/the_final_overlord.mp3"`.
  - В методе `_setup_battle_bgm()` добавлена проверка наличия босса `enemy.id == "shoji_vz"`, при которой запускается тема "The Final Overlord".

## 7. Автотесты
- В [`tests/test_character_splashes.gd`](file:///Users/rimes/void-of-oblivion/tests/test_character_splashes.gd) добавлены и обновлены тесты (всего 30 тестов):
  - `test_24_shoji_vz_custom_bgm`: проверка темы The Final Overlord для Сёдзи: Воплощение Зависти.
  - `test_25_damage_taken_sfx`: проверка инициализации плеера эффекта урона.
  - `test_26_main_menu_silent_gambit_bgm`: проверка воспроизведения Silent Gambit на титульном экране.
  - `test_27_damage_sfx_toggle_setting`: проверка отключения звуков урона через `TeamConfig.damage_sfx_enabled`.
  - `test_28_character_death_sfx`: проверка плеера звука гибели персонажа (`fa4811c6c7e5a78.mp3`).
  - `test_29_internal_menu_bgm_and_gameplay_facts`: проверка перехода музыки на Spellbound Dreamscape во внутреннем меню и наличия пула советов геймплея.
  - `test_30_battle_darkened_city_background`: проверка инициализации затемненного фона боя и оверлея контрастности.
