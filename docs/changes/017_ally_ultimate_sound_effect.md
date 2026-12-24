# Задача
Добавление звукового эффекта активации Сверхспособности (Ультимейта) союзника

## Что сделано
- Скопирован и импортирован переданный аудиофайл `0928.mp3` в `assets/audio/ultimate_activate.mp3` (и `assets/audio/0928.mp3`).
- Сконфигурирован импорт в Godot (`AudioStreamMP3`, `loop = false`).
- В `scenes/battle/battle.gd` добавлен `AudioStreamPlayer` (`_ult_sfx_player`), выводящийся в аудиошину `Master`.
- Реализована функция `_play_ultimate_sfx()`, воспроизводящая звуковой эффект при активации кат-сцены Сверхспособности любого союзника (`_play_ultimate_cutin`).
- Реализована остановка звукового эффекта при выходе из боя (`_stop_ultimate_sfx()`, `_return_to_previous_screen()`, `_exit_tree()`).
- В `tests/test_character_splashes.gd` добавлен автоматический тест `test_15_ally_ultimate_sfx_playback`, проверяющий создание плеера, загрузку аудиострима и корректную привязку к шине `Master`.

## Изменённые файлы
- [`assets/audio/ultimate_activate.mp3`](file:///Users/rimes/void-of-oblivion/assets/audio/ultimate_activate.mp3): добавленный аудиофайл активации Сверхспособности.
- [`assets/audio/0928.mp3`](file:///Users/rimes/void-of-oblivion/assets/audio/0928.mp3): копия с исходным именем файла для совместимости.
- [`scenes/battle/battle.gd`](file:///Users/rimes/void-of-oblivion/scenes/battle/battle.gd): логика создания аудиострим-плеера, запуск звука при активации ультимейта союзника и очистка при выходе из битвы.
- [`tests/test_character_splashes.gd`](file:///Users/rimes/void-of-oblivion/tests/test_character_splashes.gd): автотест воспроизведения ультимейт-SFX союзника.

## Как проверить
- Запуск тестов: `/Applications/Godot.app/Contents/MacOS/Godot --headless --path . tests/test_character_splashes_runner.tscn`
- Ожидаемый результат: Все 15 тестов пройдены успешно (`[PASS] test_15_ally_ultimate_sfx_playback`).

## Что осталось / TODO
- Все требования выполнены в полном объёме.
