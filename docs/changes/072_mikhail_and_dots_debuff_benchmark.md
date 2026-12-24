# Задача
Исследование синергии и сравнительный бенчмарк отрядов с персонажем Михаил (Небытие, Мнимый) и Сицир (включая отряды с Сангинией, Джеффом, Миленой, Катариной, Валраморсом и Консолью), а также проверка и исправление учёта всех DoT (Джефф, Сёдзи, пробития, опьянение и др.) как полноценных ослаблений в боевой системе.

## Что сделано
- **Исправлен учёт DoT как ослаблений (дебаффов)**:
  - В [`scripts/characters/jeff.gd`](file:///Users/rimes/void-of-oblivion/scripts/characters/jeff.gd) в методе `apply_bass_listen` добавлен вызов `bm.notify_debuff_applied(target, jeff)`, благодаря чему наложение Шока Джеффа корректно триггерит набор Долга Сицир, стаки Лидерства Михаила и механику Доцевой.
  - В [`scripts/combat/battle_manager.gd`](file:///Users/rimes/void-of-oblivion/scripts/combat/battle_manager.gd) в метод `get_unit_debuff_count` добавлены все типы периодического урона и контроля: `jeff_bass_listen_turns`, `shoji_burn_turns`, `radiance_status_turns`, `hq_burn_turns`, `ortho_acid_dot_turns`, `hacked_bleed_stacks`, `entanglement_stacks`, `skip_next_turn`.
  - При наложении Горения Сёдзи (Навык Q и Сверхспособность) добавлен вызов `notify_debuff_applied`.
  - В [`scripts/combat/toughness_system.gd`](file:///Users/rimes/void-of-oblivion/scripts/combat/toughness_system.gd) при наложении статусов пробития добавлен вызов `battle.notify_debuff_applied(target, attacker)`.
  - В [`scripts/characters/naama.gd`](file:///Users/rimes/void-of-oblivion/scripts/characters/naama.gd) при добавлении стаков Опьянения добавлен вызов `notify_debuff_applied`.
  - В [`tests/test_mikhail.gd`](file:///Users/rimes/void-of-oblivion/tests/test_mikhail.gd) зафиксирован расчёт без случайного крита (`allow_crit = false`) в тесте уязвимости «Видения конца».
- **Создан и проведён гранд-бенчмарк отрядов с Михаилом**:
  - Создан тестовый скрипт [`tests/test_sicir_mikhail_benchmark.gd`](file:///Users/rimes/void-of-oblivion/tests/test_sicir_mikhail_benchmark.gd) и сцена-раннер [`tests/test_sicir_mikhail_benchmark_runner.tscn`](file:///Users/rimes/void-of-oblivion/tests/test_sicir_mikhail_benchmark_runner.tscn).
  - Протестировано 17 отрядов по 20 ходов союзников (5 ротаций) в идентичных условиях против TestBoss (10M HP, 1200 DEF, сид 133742, 100% крит).

## Результаты сравнения «С Михаилом» vs «Без Михаила»
1. **Сицир + [Саппорт] + Сангиния + Джефф**:
   - **С Михаилом**: **42 404 урона** (Сицир: 8 672, Михаил: 17 023).
   - vs с Жоаном: 33 831 урона (**Михаил сильнее на +25.3%**).
   - vs с Валраморсом: 36 303 урона (**Михаил сильнее на +16.8%**).
2. **Сицир + [Саппорт] + Милена + Джефф**:
   - **С Михаилом**: **57 629 урона** (Сицир: **18 342**, Михаил: 17 238).
   - vs с Валраморсом: 53 313 урона (**Михаил сильнее на +8.1%**, а личный урон Сицир выше на **+177%**!).
   - vs со Сёдзи (Танец): 32 598 урона (**Михаил сильнее на +76.8%**).
3. **Катарина + [Саппорт] + Сицир + Джефф**:
   - С Михаилом: 107 954 урона.
   - vs с Валраморсом: 143 457 урона (Валраморс сильнее за счёт 40% DEF-шреда для соло-керри Катарины).
   - vs со Сёдзи (Танец): 157 795 урона.
4. **Катарина + [Саппорт] + Сицир + Доцева БС**:
   - С Михаилом: **201 154 урона** (Катарина: 108k, Доцева: 49k, Михаил: 37k, Сицир: 6k, остаток 5 SP).
   - vs с Валраморсом: 234 022 урона.
5. **Сицир + [Саппорт] + Валраморс + Доцева БС (Трио Небытия)**:
   - **С Михаилом**: **148 866 урона** (Михаил: 41 386, Сицир: 13 155, дуэт Предвестников: 54.5k).
   - vs со Сёдзи (Танец): 141 363 урона (**Михаил сильнее на +5.3%**).

## Изменённые файлы
- [`scripts/characters/jeff.gd`](file:///Users/rimes/void-of-oblivion/scripts/characters/jeff.gd): вызов `notify_debuff_applied` при наложении Шока Джеффа.
- [`scripts/combat/battle_manager.gd`](file:///Users/rimes/void-of-oblivion/scripts/combat/battle_manager.gd): добавление всех DoT и контроля в `get_unit_debuff_count`, вызов `notify_debuff_applied` при наложении Горения Сёдзи.
- [`scripts/combat/toughness_system.gd`](file:///Users/rimes/void-of-oblivion/scripts/combat/toughness_system.gd): вызов `notify_debuff_applied` при наложении статусов пробития стойкости.
- [`scripts/characters/naama.gd`](file:///Users/rimes/void-of-oblivion/scripts/characters/naama.gd): вызов `notify_debuff_applied` при добавлении стаков Опьянения.
- [`tests/test_mikhail.gd`](file:///Users/rimes/void-of-oblivion/tests/test_mikhail.gd): устранение фактора случайного крита в юнит-тесте.
- [`tests/test_sicir_mikhail_benchmark.gd`](file:///Users/rimes/void-of-oblivion/tests/test_sicir_mikhail_benchmark.gd): стенд для сравнительного тестирования 17 отрядов.
- [`tests/test_sicir_mikhail_benchmark_runner.tscn`](file:///Users/rimes/void-of-oblivion/tests/test_sicir_mikhail_benchmark_runner.tscn): раннер бенчмарка.
- [`docs/changes/072_mikhail_and_dots_debuff_benchmark.md`](file:///Users/rimes/void-of-oblivion/docs/changes/072_mikhail_and_dots_debuff_benchmark.md): отчёт по задаче.

## Как проверить
- Запуск тестов: `/Applications/Godot.app/Contents/MacOS/Godot --headless --path . tests/test_sicir_mikhail_benchmark_runner.tscn`
- Проверка юнит-тестов Михаила: `/Applications/Godot.app/Contents/MacOS/Godot --headless --path . tests/test_mikhail_runner.tscn`
- Ожидаемый результат: все тесты завершаются с кодом 0.
