extends Node

const BattleManager = preload("res://scripts/combat/battle_manager.gd")
const BlotEnemy = preload("res://scripts/enemies/blot.gd")
const DistortedMoleEnemy = preload("res://scripts/enemies/distorted_mole.gd")
const HaetteTownBandit = preload("res://scripts/enemies/haette_town_bandit.gd")
const DistortionBoss = preload("res://scripts/enemies/distortion_boss.gd")
const BattleInfoProvider = preload("res://scripts/ui/battle_info_provider.gd")

var passed: int = 0
var failed: int = 0

func _assert(cond: bool, msg: String) -> void:
	if cond:
		passed += 1
		print("  [PASS] " + msg)
	else:
		failed += 1
		print("  [FAIL] " + msg)

func _ready() -> void:
	print("========================================================")
	print("  ТЕСТЫ 4 НОВЫХ ВРАГОВ: КЛЯКСА, КРОТ, РАЗБОЙНИК, ИСКАЖЕНИЕ")
	print("========================================================")

	test_1_creation_and_weaknesses()
	test_2_blot_mechanics()
	test_3_distorted_mole_mechanics()
	test_4_haette_town_bandit_mechanics()
	test_5_distortion_boss_synthesis_and_phases()
	test_6_info_provider_descriptions()

	print("--------------------------------------------------------")
	print("  РЕЗУЛЬТАТ: Пройдено: %d / %d  (Ошибок: %d)" % [passed, passed + failed, failed])
	print("========================================================")
	get_tree().quit(0 if failed == 0 else 1)

func _make_bm() -> BattleManager:
	var bm := BattleManager.new()
	add_child(bm)
	var a1 := CombatUnit.new()
	a1.setup_from_template({"id": "sicir", "name": "Сицир", "element": CombatConstants.Element.LIGHTNING, "path": CombatConstants.Path.NIHILITY, "is_ally": true, "stats": {"hp": 3000, "atk": 2000, "def": 900, "spd": 110}})
	bm.allies.append(a1)
	return bm

func test_1_creation_and_weaknesses() -> void:
	var blot := BlotEnemy.create_unit(0)
	_assert(blot.display_name == "Клякса" and not blot.is_elite, "Клякса — Обычный враг")
	_assert(CombatConstants.Element.LIGHTNING in blot.weaknesses and CombatConstants.Element.IMAGINARY in blot.weaknesses, "Уязвимости Кляксы: Электрический, Мнимый")

	var mole := DistortedMoleEnemy.create_unit(1)
	_assert(mole.display_name == "Искажённый крот" and not mole.is_elite, "Искажённый крот — Обычный враг")
	_assert(CombatConstants.Element.LIGHTNING in mole.weaknesses and CombatConstants.Element.FIRE in mole.weaknesses, "Уязвимости Крота: Электрический, Огненный")

	var bandit := HaetteTownBandit.create_unit(2)
	_assert(bandit.display_name == "Разбойник Хаэтте-таун" and bandit.is_elite, "Разбойник Хаэтте-таун — Элитный враг")
	_assert(CombatConstants.Element.LIGHTNING in bandit.weaknesses and CombatConstants.Element.IMAGINARY in bandit.weaknesses and CombatConstants.Element.QUANTUM in bandit.weaknesses, "Уязвимости Разбойника: Электрический, Мнимый, Квантовый")

	var boss := DistortionBoss.create_unit(3)
	_assert(boss.display_name == "Искажение" and bool(boss.get_meta("is_boss", false)), "Искажение — Босс")
	_assert(CombatConstants.Element.IMAGINARY in boss.weaknesses and CombatConstants.Element.LIGHTNING in boss.weaknesses and CombatConstants.Element.PHYSICAL in boss.weaknesses, "Уязвимости Искажения: Мнимый, Электрический, Физический")

func test_2_blot_mechanics() -> void:
	var bm := _make_bm()
	var blot := BlotEnemy.create_unit(0)
	var boss := DistortionBoss.create_unit(1)
	boss.set_meta("distortion_synthesis_stacks", 10)
	bm.enemies = [blot, boss]

	# Без дебаффов: -20% урона (1000 -> 800)
	var d_low: float = bm.deal_damage(blot, 1000.0, bm.allies[0], CombatConstants.Element.LIGHTNING, false)
	_assert(absf(d_low - 800.0) < 5.0, "Клякса без дебаффов получает -20%% урона (%d)" % int(d_low))

	# С 3 дебаффами: +25% урона и при смерти -2 стака синтеза босса
	blot.statuses.suppression_stacks = 1
	blot.statuses.break_status = "burn"
	blot.statuses.break_status_turns = 2
	blot.statuses.damage_taken_bonus = 0.15
	var d_high: float = bm.deal_damage(blot, 1000.0, bm.allies[0], CombatConstants.Element.LIGHTNING, false)
	_assert(d_high > 1200.0, "Клякса с 3+ дебаффами получает +25%% урона (%d)" % int(d_high))

	bm.deal_damage(blot, 999999.0, bm.allies[0], CombatConstants.Element.LIGHTNING, false)
	_assert(int(boss.get_meta("distortion_synthesis_stacks", 0)) == 8, "Смерть Кляксы под 3+ дебаффами снимает 2 уровня синтеза Искажения (10 -> 8)")
	bm.queue_free()

func test_3_distorted_mole_mechanics() -> void:
	var bm := _make_bm()
	var mole := DistortedMoleEnemy.create_unit(0)
	bm.enemies = [mole]

	DistortedMoleEnemy.execute_turn(mole, bm.allies, bm)
	_assert(int(mole.get_meta("mole_burrowed_turns", 0)) > 0, "Крот уходит Под землёй на 1-м ходу")
	var d_burrow: float = bm.deal_damage(mole, 1000.0, bm.allies[0], CombatConstants.Element.FIRE, false)
	_assert(absf(d_burrow - 650.0) < 5.0, "Под землёй Крот получает -35%% урона (%d)" % int(d_burrow))

	for _i in range(3):
		bm.notify_debuff_applied(mole, bm.allies[0])
	_assert(int(mole.get_meta("mole_burrowed_turns", 0)) == 0 and int(mole.get_meta("mole_disoriented_turns", 0)) == 2, "3 дебаффа выталкивают Крота и накладывают Дезориентацию")
	bm.queue_free()

func test_4_haette_town_bandit_mechanics() -> void:
	var bm := _make_bm()
	var bandit := HaetteTownBandit.create_unit(0)
	bm.enemies = [bandit]
	_assert(bool(bandit.get_meta("bandit_bravado", false)), "Разбойник стартует с Бравадой")

	bandit.statuses.suppression_stacks = 1
	bandit.statuses.break_status = "burn"
	bandit.statuses.break_status_turns = 2
	bandit.statuses.damage_taken_bonus = 0.15
	bm.notify_debuff_applied(bandit, bm.allies[0])
	_assert(not bool(bandit.get_meta("bandit_bravado", false)) and int(bandit.get_meta("bandit_panic_turns", 0)) == 2, "3+ дебаффа срывают Браваду и вводят Разбойника в Панику")
	bm.queue_free()

func test_5_distortion_boss_synthesis_and_phases() -> void:
	var bm := _make_bm()
	var boss := DistortionBoss.create_unit(0)
	bm.enemies = [boss]

	# 1-й ход Фазы 1 -> Неправильный синтез (30 уровней, -75% урона, щит)
	DistortionBoss.execute_turn(boss, bm.allies, bm)
	_assert(int(boss.get_meta("distortion_synthesis_stacks", 0)) == 30, "Неправильный синтез даёт 30 уровней")
	_assert(absf(DistortionBoss.get_synthesis_damage_reduction(boss) - 0.75) < 0.001, "30 уровней синтеза = 75%% снижения урона")
	_assert(float(boss.get_meta("shield_value", 0.0)) > 0.0, "Неправильный синтез накладывает небольшой щит")
	_assert(bm.enemies.size() >= 2, "Неправильный синтез призывает Клякс")

	# Проверка поглощения урона щитом + 75% снижения урона по щиту (10000 -> 2500 по щиту, 0 по ХП!)
	var hp_with_shield: float = boss.stats.hp
	var sh_before: float = float(boss.get_meta("shield_value", 0.0))
	bm.deal_damage(boss, 10000.0, bm.allies[0], CombatConstants.Element.LIGHTNING, false)
	var sh_after: float = float(boss.get_meta("shield_value", 0.0))
	_assert(boss.stats.hp == hp_with_shield, "Пока активен щит Синтеза, ХП Искажения не теряется")
	_assert(absf((sh_before - sh_after) - 2500.0) < 20.0, "Урон по щиту снижен на 75%% (10000 -> %d по щиту)" % int(sh_before - sh_after))

	# Проверка: 29 дебаффов -> 1 уровень; 30-й дебафф -> взрыв на 20% макс. ХП!
	var hp_before: float = boss.stats.hp
	for _i in range(29):
		bm.notify_debuff_applied(boss, bm.allies[0])
	_assert(int(boss.get_meta("distortion_synthesis_stacks", 0)) == 1, "После 29 дебаффов остался 1 уровень синтеза")
	bm.notify_debuff_applied(boss, bm.allies[0])
	_assert(int(boss.get_meta("distortion_synthesis_stacks", 0)) == 0, "30-й дебафф обнуляет синтез")
	_assert(float(boss.get_meta("shield_value", 0.0)) == 0.0, "Щит лопнул")
	var expected_drop: float = boss.stats.max_hp * 0.20
	_assert(absf((hp_before - boss.stats.hp) - expected_drop) < 10.0, "Взрыв щита нанёс 20%% от макс. ХП (%d)" % int(hp_before - boss.stats.hp))

	# 2-й ход Фазы 1 -> Неправильный синтез НЕ применяется повторно
	DistortionBoss.execute_turn(boss, bm.allies, bm)
	_assert(int(boss.get_meta("distortion_synthesis_stacks", 0)) == 0, "Неправильный синтез применяется лишь 1 раз за фазу")

	# Переход в Фазу 2 -> флаг сброшен, можно применить 1 раз в Фазе 2
	_assert(bm.can_unit_phase_transition(boss), "Искажение поддерживает переход во 2-ю фазу")
	DistortionBoss.trigger_phase_2(boss, bm)
	_assert(int(boss.get_meta("phase", 1)) == 2 and boss.stats.max_hp == 580000.0, "Фаза 2: 580k HP")
	DistortionBoss.execute_turn(boss, bm.allies, bm)
	_assert(int(boss.get_meta("distortion_synthesis_stacks", 0)) == 30, "В Фазе 2 Неправильный синтез снова активируется 1 раз")
	bm.queue_free()

func test_6_info_provider_descriptions() -> void:
	for u in [BlotEnemy.create_unit(), DistortedMoleEnemy.create_unit(), HaetteTownBandit.create_unit(), DistortionBoss.create_unit()]:
		var txt := BattleInfoProvider.get_skills_text(u)
		_assert(txt.length() > 50 and txt != "Нет данных о способностях.", "Описание умений есть для: " + u.display_name)
