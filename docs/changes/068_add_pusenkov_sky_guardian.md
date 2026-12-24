# Задача
Реализация нового 4★ персонажа Памяти: Пусенков • Хранитель небес

## Что сделано
- Создан модуль способностей [`scripts/characters/pusenkov_sky_guardian.gd`](file:///Users/rimes/void-of-oblivion/scripts/characters/pusenkov_sky_guardian.gd):
  - Базовые характеристики и создание юнита (4★, Электрический, Память, Хранители небес, 130 энергии).
  - Базовая атака: 80% СА электрического урона (10 стойкости, +1 ОН, +20 ЭН).
  - Навык Q: 130% СА одиночной цели (20 стойкости, 1 ОН, +30 ЭН), повышает получаемый целью урон на 15% на 2 хода.
  - Навык E: 2 ОН, +30 ЭН, призывает духа памяти Рауни (или снимает все эффекты контроля, если Рауни уже на поле).
  - Сверхспособность: 130 энергии, 190% СА выбранному противнику (30 стойкости), урон +30% по целям с ХП > 60% или с пробитой уязвимостью. Призывает/лечит Рауни на 30% макс. ХП + 330 и снимает контроль. Переходит в состояние «Проблеск мечтаний» на 3 хода (+15% СА Пусенкова + 220 ед. всем союзникам и духам памяти).
  - Талант Пусенкова: при нанесении урона Пусенковым или Рауни урон Рауни повышается на 50% на 2 хода (до 3 стаков, макс +150%).
  - Дух памяти Рауни: скорость 0, не отображается на шкале ходов, иммунитет к ослаблениям. Наследует 80% макс. ХП и 100% СА владельца.
  - Навык Рауни «Рауни! Вперёд!»: 80% СА всем врагам (10 стойкости), урон масштабируется на +1% за каждую единицу скорости Пусенкова выше 160 (макс +40%).
  - Талант Рауни: пока Рауни жив, КУ Пусенкова и Рауни +40%. В состоянии «Проблеск мечтаний» любое умение Пусенкова немедленно даёт Рауни 1 доп. ход с авто-кастом «Рауни! Вперёд!».
  - Следы: След 1 (+50% урона Рауни по одиночной цели), След 2 (+40% продвижения Пусенкова на старте боя), След 3 (+25% КУ по пробитым врагам).
  - Эйдолоны: E1 (доп. удар 80% СА по цели с наибольшим ХП), E2 (+12% скорости Пусенкову на 2 хода при пробитии), E4 (-30% получаемого Рауни урона в «Проблеске мечтаний»), E6 (+40% КШ Пусенкову и Рауни в «Проблеске мечтаний»).
  - Техника (Атакующая): наносит 50% СА всем врагам и даёт 20 энергии в начале боя.
- Интегрирован в боевое ядро [`scripts/combat/battle_manager.gd`](file:///Users/rimes/void-of-oblivion/scripts/combat/battle_manager.gd):
  - Регистрация вызовов атак, навыков, ультимейта, авто-ходов Рауни, баффов СА, критов и уязвимости Q.
  - Обработка тиков длительности состояний в начале ходов.
- Интегрирован в [`scripts/combat/faction_system.gd`](file:///Users/rimes/void-of-oblivion/scripts/combat/faction_system.gd) во фракцию «Хранители небес» (синергия с Девой Луны).
- Интегрирован в [`scripts/combat/damage_calculator.gd`](file:///Users/rimes/void-of-oblivion/scripts/combat/damage_calculator.gd) и [`scripts/combat/toughness_system.gd`](file:///Users/rimes/void-of-oblivion/scripts/combat/toughness_system.gd).
- Зарегистрирован в реестрах [`scripts/data/character_registry.gd`](file:///Users/rimes/void-of-oblivion/scripts/data/character_registry.gd), [`scripts/network/banner_rotation_manager.gd`](file:///Users/rimes/void-of-oblivion/scripts/network/banner_rotation_manager.gd), [`scripts/network/banner_service.gd`](file:///Users/rimes/void-of-oblivion/scripts/network/banner_service.gd), [`scenes/main_menu/main_menu.gd`](file:///Users/rimes/void-of-oblivion/scenes/main_menu/main_menu.gd) и UI боя [`scenes/battle/battle.gd`](file:///Users/rimes/void-of-oblivion/scenes/battle/battle.gd).
- Добавлены подробные тултипы и описания в [`scripts/ui/battle_info_provider.gd`](file:///Users/rimes/void-of-oblivion/scripts/ui/battle_info_provider.gd).
- Создан и успешно пройден сьют автотестов [`tests/test_pusenkov_sky_guardian_runner.tscn`](file:///Users/rimes/void-of-oblivion/tests/test_pusenkov_sky_guardian_runner.tscn) (17/17 PASS).
- Исправлена стоимость в магазине с 1850 на 480 (как 4★ персонаж) в [`scenes/main_menu/main_menu.gd`](file:///Users/rimes/void-of-oblivion/scenes/main_menu/main_menu.gd) и добавлен в `pool_4c`.
- Исправлено добавление в бой: добавлен case в `start_battle()` в [`scripts/combat/battle_manager.gd`](file:///Users/rimes/void-of-oblivion/scripts/combat/battle_manager.gd) (плюс безопасный fallback на `_create_ally_by_id`) и в `_create_base_unit_for_character()` в [`scenes/team_setup/team_setup.gd`](file:///Users/rimes/void-of-oblivion/scenes/team_setup/team_setup.gd), предотвращая мгновенное поражение из-за пустого списка союзников.
- Добавлена поддержка атакующей техники в опции инициатора [`scenes/team_setup/team_setup.gd`](file:///Users/rimes/void-of-oblivion/scenes/team_setup/team_setup.gd).
- В [`scenes/battle/battle.gd`](file:///Users/rimes/void-of-oblivion/scenes/battle/battle.gd) добавлено определение Навыка E как `self_buff` и визуализация активных статусов («Проблеск мечтаний», стаки урона Рауни, бонус скорости E2).
- Последовательная плавная анимация хода Рауни: сначала Пусенков полностью завершает атаку и опускается обратно на своё место, затем после паузы (0.15с) плавно приподнимается карточка Рауни (+20px, активная рамка хода), выдерживается задержка (0.40с), наносится атака «Рауни! Вперёд!», после чего карточка Рауни возвращается на место перед передачей хода.
- В [`scenes/battle/battle.gd`](file:///Users/rimes/void-of-oblivion/scenes/battle/battle.gd) в `_reset_active_unit_visual()` добавлена фильтрация `only_for_unit`, исключающая сброс анимации чужого активного юнита при завершении предыдущего хода.
- Исправлено отображение статуса «Проблеск мечтаний (N)» на карточке Пусенкова (исправлен ключ метаданных на `pusenkov_gleam_of_dreams_turns`), а также вывод статуса «СА+ [Проблеск]» на карточках союзников.
- В [`scripts/ui/battle_info_provider.gd`](file:///Users/rimes/void-of-oblivion/scripts/ui/battle_info_provider.gd) реализовано отображение полных описаний Навыка «Рауни! Вперёд!», пассивного Таланта и эйдолонов Рауни в окне умений Духа Памяти.
- В [`scripts/ui/battle_info_provider.gd`](file:///Users/rimes/void-of-oblivion/scripts/ui/battle_info_provider.gd) включен бафф состояния «Проблеск мечтаний» (+15% СА Пусенкова + 220 ед.) в расчёт эффективной силы атаки союзников в характеристиках (`СА: ... (эфф. ...)`).
- В расчёт характеристик добавлены +40% КУ от Таланта Рауни и +40% КШ от E6 Пусенкова.
- Проведён аудит баффов персонажей (начиная с Раймса: Восхождение): в [`scripts/combat/battle_manager.gd`](file:///Users/rimes/void-of-oblivion/scripts/combat/battle_manager.gd) добавлен тик и своевременная очистка баффа СА +70% Эйдолона 1 Сицира (`sicir_e1_atk_buff_turns`).

## Изменённые файлы
- [`scripts/characters/pusenkov_sky_guardian.gd`](file:///Users/rimes/void-of-oblivion/scripts/characters/pusenkov_sky_guardian.gd): реализация персонажа и духа памяти Рауни
- [`scripts/combat/battle_manager.gd`](file:///Users/rimes/void-of-oblivion/scripts/combat/battle_manager.gd): интеграция способностей, спавн в `start_battle`, баффы, перерасчеты урона и тики ходов
- [`scripts/combat/faction_system.gd`](file:///Users/rimes/void-of-oblivion/scripts/combat/faction_system.gd): добавление в состав фракции «Хранители небес»
- [`scripts/combat/damage_calculator.gd`](file:///Users/rimes/void-of-oblivion/scripts/combat/damage_calculator.gd): множители уязвимости Q и снижения урона E4
- [`scripts/combat/toughness_system.gd`](file:///Users/rimes/void-of-oblivion/scripts/combat/toughness_system.gd): триггер бонуса скорости E2 при пробитии
- [`scripts/data/character_registry.gd`](file:///Users/rimes/void-of-oblivion/scripts/data/character_registry.gd): регистрация карточки персонажа, сплэша и рекомендаций по сборке
- [`scripts/network/banner_rotation_manager.gd`](file:///Users/rimes/void-of-oblivion/scripts/network/banner_rotation_manager.gd): регистрация в расписании баннеров
- [`scripts/network/banner_service.gd`](file:///Users/rimes/void-of-oblivion/scripts/network/banner_service.gd): регистрация в сервисе баннеров
- [`scenes/main_menu/main_menu.gd`](file:///Users/rimes/void-of-oblivion/scenes/main_menu/main_menu.gd): цена 480 в магазине, пул 4★, предзагрузка, эйдолоны
- [`scenes/team_setup/team_setup.gd`](file:///Users/rimes/void-of-oblivion/scenes/team_setup/team_setup.gd): создание юнита в отряде и атакующая техника в инициаторе боя
- [`scenes/battle/battle.gd`](file:///Users/rimes/void-of-oblivion/scenes/battle/battle.gd): поддержка кнопок Базовой атаки, Q, E, селф-таргетинг E и отображение статусов
- [`scripts/ui/battle_info_provider.gd`](file:///Users/rimes/void-of-oblivion/scripts/ui/battle_info_provider.gd): описания способностей, статусов, баффов и дебаффов
- [`tests/test_pusenkov_sky_guardian.gd`](file:///Users/rimes/void-of-oblivion/tests/test_pusenkov_sky_guardian.gd): тесты механик персонажа, цены в магазине и интеграции `start_battle`
- [`tests/test_pusenkov_sky_guardian_runner.tscn`](file:///Users/rimes/void-of-oblivion/tests/test_pusenkov_sky_guardian_runner.tscn): тестовый раннер

## Как проверить
- Запуск тестов: `/Applications/Godot.app/Contents/MacOS/Godot --headless --path . tests/test_pusenkov_sky_guardian_runner.tscn`
- Ожидаемый результат: `[PASS]` для всех 17 тестов, код возврата 0.

## Что осталось / TODO
- Персонаж полностью готов и играбелен.
