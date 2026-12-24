# Задача
Исправления Сицир: корректировка восстановления энергии Навыка Q и учёт бонус-атаки как отдельного действия для лимита Долга

## Что сделано
- **Навык Q Сицир**: уменьшено начисление энергии за каждое использование Навыка Q с 30 до символичных 5 ед. энергии (`bm.gain_energy_with_err(attacker, 5.0)`).
- **Бонус-атака («Стрельба по коленям»)**: выделена в отдельное боевое действие (`bm.current_attack_action_id += 1`, `bm.advance_fua_sequence()`).
- **Лимит накопления Долга (Талант)**: учёт стаков Долга изолирован по `action_id` через словарь `sicir_debts_by_action`. Теперь бонус-атака Сицир имеет свой независимый лимит в 2 стака Долга за действие, даже если союзник перед этим уже исчерпал свой лимит в 2 Долга в своём действии.
- **UI / Описания**: в [battle_info_provider.gd](file:///Users/rimes/void-of-oblivion/scripts/ui/battle_info_provider.gd) обновлено описание Навыка Q Сицир (+5 энергии).
- **Тесты**: в [test_sicir.gd](file:///Users/rimes/void-of-oblivion/tests/test_sicir.gd) обновлена проверка энергии Навыка Q и добавлен тест `test_sicir_kneecap_fua_debt_gain_separate_action`.

## Изменённые файлы
- [`scripts/characters/sicir.gd`](file:///Users/rimes/void-of-oblivion/scripts/characters/sicir.gd): Начисление 5 энергии за Q; инкремент `current_attack_action_id` и `advance_fua_sequence()` для бонус-атаки; учёт лимита Долга по `debts_by_action`.
- [`scripts/ui/battle_info_provider.gd`](file:///Users/rimes/void-of-oblivion/scripts/ui/battle_info_provider.gd): Обновление описания Навыка Q Сицир (+5 энергии).
- [`tests/test_sicir.gd`](file:///Users/rimes/void-of-oblivion/tests/test_sicir.gd): Проверка +5 энергии за Навык Q и тест бонус-атаки как отдельного действия с отдельным лимитом Долга.

## Как проверить
- Запуск тестов: `/Applications/Godot.app/Contents/MacOS/Godot --headless --path . tests/test_sicir_runner.tscn`
- Ожидаемый результат: все 23 теста успешно проходят (`[PASS]`), код выхода 0.

## Что осталось / TODO
- Нет (все требования задания выполнены в полном объёме).
