# Задача
Добавление Сицир («Сицир • Небытие») и её сигнатурного светового конуса «Течение крови» в текущий активный баннер ротации.

## Что сделано
- **Ротация баннеров** ([`scripts/network/banner_rotation_manager.gd`](file:///Users/rimes/void-of-oblivion/scripts/network/banner_rotation_manager.gd)):
  - Скорректирована позиция Сицир в пуле `EVENT_CHARACTERS`, в результате чего Сицир и её сигнатурный световой конус «Течение крови» (`flow_of_blood`) стали активны в **текущей ротации**.
  - Сохранено строгое правило ротаций (отсутствие пересечений персонажей между соседними ротациями).
  - Текущая четвёрка персонажей в активном баннере: **Сицир**, **Раймс • Восхождение**, **Юлия Доцева**, **Валраморс**, а также баннеры их сигнатурных световых конусов (включая «Течение крови»).

## Изменённые файлы
- [`scripts/network/banner_rotation_manager.gd`](file:///Users/rimes/void-of-oblivion/scripts/network/banner_rotation_manager.gd): позиционирование Сицир в списке `EVENT_CHARACTERS`.

## Как проверить
- Запуск тестов расписания и ротации:
  ```bash
  /Applications/Godot.app/Contents/MacOS/Godot --headless --path . tests/test_memory_hall_runner.tscn
  /Applications/Godot.app/Contents/MacOS/Godot --headless --path . tests/test_sicir_runner.tscn
  ```
- Ожидаемый результат: `РЕЗУЛЬТАТ: Пройдено: 13 / 13 (Ошибок: 0)` и `ИТОГИ ТЕСТИРОВАНИЯ: УСПЕШНО: 21 | ОШИБОК: 0`.

## Что осталось / TODO
- Сицир и её световой конус доступны прямо сейчас в Гаче.
