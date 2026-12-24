extends Node

const MatveySkyGuardianAbilities = preload("res://scripts/characters/matvey_sky_guardian.gd")
const MarinaSkyGuardianAbilities = preload("res://scripts/characters/marina_sky_guardian.gd")
const FactionSystem = preload("res://scripts/combat/faction_system.gd")
const BattleManager = preload("res://scripts/combat/battle_manager.gd")
const DamageCalculator = preload("res://scripts/combat/damage_calculator.gd")
const CharacterRegistry = preload("res://scripts/data/character_registry.gd")
const BannerRotationManager = preload("res://scripts/network/banner_rotation_manager.gd")
const BannerService = preload("res://scripts/network/banner_service.gd")
const MainMenu = preload("res://scenes/main_menu/main_menu.gd")
const BattleInfoProvider = preload("res://scripts/ui/battle_info_provider.gd")

func _ready() -> void:
	print("\n========================================================")
	print("  ЗАПУСК ТЕСТОВ: МАТВЕЙ • ХРАНИТЕЛЬ НЕБЕС (5★+)")
	print("========================================================\n")

	var passed := 0
	var failed := 0

	var tests := [
		"test_stats_and_creation",
		"test_basic_attack_and_talent_split",
		"test_skill_q_normal_and_enhanced",
		"test_skill_e_form_swap_and_passive_buffs",
		"test_ultimate_first_cast_and_subsequent",
		"test_olymp_zone_and_summon_stacks",
		"test_scorch_burnout_debuff",
		"test_memosprite_charge_and_special_skills",
		"test_traces_and_eidolons",
		"test_technique",
		"test_registries_and_info_provider",
		"test_quantum_sphere_and_active_ult_unit",
		"test_memosprite_damage_tracker",
		"test_memosprite_energy_restoration"
	]

	for t_name in tests:
		var ok: bool = call(t_name)
		if ok:
			passed += 1
			print("  [PASS] %s" % t_name)
		else:
			failed += 1
			print("  [FAIL] ❌ %s" % t_name)

	print("\n========================================================")
	print("  ИТОГИ ТЕСТИРОВАНИЯ: УСПЕШНО: %d | ОШИБОК: %d" % [passed, failed])
	print("========================================================\n")

	if failed > 0:
		get_tree().quit(1)
	else:
		get_tree().quit(0)

func _create_dummy_enemy(hp: float = 50000.0) -> CombatUnit:
	var enemy := CombatUnit.new()
	enemy.setup_from_template({
		"id": "dummy_enemy",
		"name": "Тестовый враг",
		"element": CombatConstants.Element.PHYSICAL,
		"path": CombatConstants.Path.DESTRUCTION,
		"is_ally": false,
		"stats": {
			"hp": hp,
			"atk": 500,
			"def": 300,
			"spd": 100,
			"crit_rate": 0.05,
			"crit_dmg": 0.50,
		},
	})
	enemy.max_toughness = 60.0
	enemy.toughness = 60.0
	return enemy

func _create_bm() -> BattleManager:
	var bm := BattleManager.new()
	bm.battle_mode = "custom"
	bm.skill_points = 5
	return bm

# -----------------------------------------------------------------------------
# 1. ТЕСТ СТАТОВ И СОЗДАНИЯ
# -----------------------------------------------------------------------------
func test_stats_and_creation() -> bool:
	var matvey := MatveySkyGuardianAbilities.create_unit(0)
	if matvey == null:
		return false
	if matvey.id != "matvey_sky_guardian":
		return false
	if matvey.element != CombatConstants.Element.PHYSICAL:
		return false
	if matvey.path != CombatConstants.Path.REMEMBRANCE:
		return false
	if matvey.max_energy != 190.0:
		return false
	if matvey.stats.hp != 3100.0 or matvey.stats.atk != 1250.0 or matvey.stats.spd != 104.0:
		return false

	# Проверка фракций
	var factions := FactionSystem.get_unit_factions(matvey.id)
	if not "sky_guardians" in factions:
		return false
	if not "radiance" in factions:
		return false

	return true

# -----------------------------------------------------------------------------
# 2. ТЕСТ БАЗОВОЙ АТАКИ И РАЗДЕЛЕНИЯ ТАЛАНТА
# -----------------------------------------------------------------------------
func test_basic_attack_and_talent_split() -> bool:
	var bm := _create_bm()
	var matvey := MatveySkyGuardianAbilities.create_unit(0)
	bm.allies.append(matvey)

	var enemy := _create_dummy_enemy(100000.0)
	bm.enemies.append(enemy)

	# До призыва духов: наносится 100% физ. урон (120% СА)
	var hp_before := enemy.stats.hp
	MatveySkyGuardianAbilities.execute_basic_attack(matvey, enemy, bm)
	var dmg_without_summons := hp_before - enemy.stats.hp
	if dmg_without_summons <= 0.0:
		return false

	# Призываем духов: Раймс (активен), Хикари (пассивен)
	MatveySkyGuardianAbilities.execute_ultimate(matvey, enemy, bm)
	if not bool(matvey.get_meta("memosprites_summoned", false)):
		return false

	# Теперь пассивным является Хикари -> Талант делит урон на 50% физ. и 50% мнимый от Хикари с игнором 10% сопр.
	var hp_before_split := enemy.stats.hp
	MatveySkyGuardianAbilities.execute_basic_attack(matvey, enemy, bm)
	var dmg_with_split := hp_before_split - enemy.stats.hp
	if dmg_with_split <= 0.0:
		return false

	return true

# -----------------------------------------------------------------------------
# 3. ТЕСТ НАВЫКА Q (ОБЫЧНЫЙ И УСИЛЕННЫЙ)
# -----------------------------------------------------------------------------
func test_skill_q_normal_and_enhanced() -> bool:
	var bm := _create_bm()
	var matvey := MatveySkyGuardianAbilities.create_unit(0)
	bm.allies.append(matvey)

	var e1 := _create_dummy_enemy(100000.0)
	var e2 := _create_dummy_enemy(100000.0)
	var e3 := _create_dummy_enemy(100000.0)
	bm.enemies.append(e1)
	bm.enemies.append(e2)
	bm.enemies.append(e3)

	# Обычный Q: 200% цели, 100% соседям
	var e1_hp := e1.stats.hp
	var e2_hp := e2.stats.hp
	var e3_hp := e3.stats.hp
	MatveySkyGuardianAbilities.execute_skill_q(matvey, e2, bm)
	var dmg_c := e2_hp - e2.stats.hp
	var dmg_adj1 := e1_hp - e1.stats.hp
	var dmg_adj2 := e3_hp - e3.stats.hp
	if dmg_c <= 0.0 or dmg_adj1 <= 0.0 or dmg_adj2 <= 0.0:
		return false
	if dmg_c <= dmg_adj1: # центральный урон должен быть выше соседей
		return false

	# Усиленный Q (След 1): 350% цели, 120% соседям, 0 ОН
	matvey.set_meta("enhanced_skill_q_ready", true)
	e2_hp = e2.stats.hp
	MatveySkyGuardianAbilities.execute_skill_q(matvey, e2, bm)
	var dmg_c_enh := e2_hp - e2.stats.hp
	if dmg_c_enh <= dmg_c: # урон усиленного Q должен быть ощутимо выше
		return false
	# Флаг усиления должен сброситься после атаки
	if bool(matvey.get_meta("enhanced_skill_q_ready", false)):
		return false

	return true

# -----------------------------------------------------------------------------
# 4. ТЕСТ НАВЫКА Е: СМЕНА ФОРМ И ПАССИВНЫЕ ЭФФЕКТЫ
# -----------------------------------------------------------------------------
func test_skill_e_form_swap_and_passive_buffs() -> bool:
	var bm := _create_bm()
	var matvey := MatveySkyGuardianAbilities.create_unit(0)
	bm.allies.append(matvey)
	var enemy := _create_dummy_enemy(100000.0)
	bm.enemies.append(enemy)

	# Призыв духов через первый ультимейт
	MatveySkyGuardianAbilities.execute_ultimate(matvey, enemy, bm)

	# По умолчанию Раймс активен, Хикари пассивен
	if String(matvey.get_meta("active_memosprite")) != "rimes":
		return false

	# Пассивная форма Хикари даёт +12% скорости всем союзникам и духам
	if not matvey.has_meta("hikari_passive_spd_active"):
		return false

	# Меняем форму местами через Навык E (0 SP)
	MatveySkyGuardianAbilities.execute_skill_e(matvey, bm)
	if String(matvey.get_meta("active_memosprite")) != "hikari":
		return false

	# Хикари стал активным -> бафф скорости от пассивной формы Хикари снят
	if matvey.has_meta("hikari_passive_spd_active"):
		return false

	# Теперь пассивен Раймс -> проверяем, что Раймс неактивен на шкале действий
	var rimes := MatveySkyGuardianAbilities.get_rimes_sprite(matvey, bm)
	if rimes == null or rimes.is_active: # Раймс должен быть неактивен на шкале
		return false

	# Базовая атака Матвея при пассивном Раймсе разделяется на 50% физ и 50% квант (талант), восстанавливая энергию
	matvey.energy = 50.0
	var e_hp_before := enemy.stats.hp
	MatveySkyGuardianAbilities.execute_basic_attack(matvey, enemy, bm)
	var dealt := e_hp_before - enemy.stats.hp
	if dealt <= 0.0 or matvey.energy <= 50.0:
		return false

	return true

# -----------------------------------------------------------------------------
# 5. ТЕСТ СВЕРХСПОСОБНОСТИ (ПЕРВЫЙ И ПОСЛЕДУЮЩИЕ КАСТЫ)
# -----------------------------------------------------------------------------
func test_ultimate_first_cast_and_subsequent() -> bool:
	var bm := _create_bm()
	var matvey := MatveySkyGuardianAbilities.create_unit(0)
	bm.allies.append(matvey)
	var e1 := _create_dummy_enemy(100000.0)
	var e2 := _create_dummy_enemy(100000.0)
	var e3 := _create_dummy_enemy(100000.0)
	bm.enemies.append(e1)
	bm.enemies.append(e2)
	bm.enemies.append(e3)

	# 1. Первый каст: призыв Раймса и Хикари
	MatveySkyGuardianAbilities.execute_ultimate(matvey, e2, bm)
	var rimes := MatveySkyGuardianAbilities.get_rimes_sprite(matvey, bm)
	var hikari := MatveySkyGuardianAbilities.get_hikari_sprite(matvey, bm)
	if rimes == null or hikari == null:
		return false
	if not rimes.is_active or hikari.is_active:
		return false
	# Проверка масштабирования статов
	if rimes.stats.atk != matvey.stats.atk * 1.20:
		return false
	if hikari.stats.atk != matvey.stats.atk * 0.40:
		return false

	# 2. Последующий каст при активном Раймсе:
	# Групповая атака, Раймс дополнительно наносит 110% СА всем врагам
	var e1_hp := e1.stats.hp
	var e2_hp := e2.stats.hp
	var e3_hp := e3.stats.hp
	MatveySkyGuardianAbilities.execute_ultimate(matvey, e2, bm)
	if e1.stats.hp >= e1_hp or e2.stats.hp >= e2_hp or e3.stats.hp >= e3_hp:
		return false

	# 3. Последующий каст при активном Хикари:
	# Смена формы на Хикари
	MatveySkyGuardianAbilities.execute_skill_e(matvey, bm)
	if String(matvey.get_meta("active_memosprite")) != "hikari":
		return false
	# Одиночная атака, урон перенаправляется в центр (750% СА) + создание Зоны «Олимп»
	e2_hp = e2.stats.hp
	MatveySkyGuardianAbilities.execute_ultimate(matvey, e2, bm)
	var single_dmg := e2_hp - e2.stats.hp
	if single_dmg <= 0.0:
		return false
	if not MatveySkyGuardianAbilities.is_olymp_zone_active(bm):
		return false

	return true

# -----------------------------------------------------------------------------
# 6. ТЕСТ ЗОНЫ «ОЛИМП» И СТАТУСА «ПРИЗЫВ»
# -----------------------------------------------------------------------------
func test_olymp_zone_and_summon_stacks() -> bool:
	var bm := _create_bm()
	var matvey := MatveySkyGuardianAbilities.create_unit(0)
	bm.allies.append(matvey)
	var enemy := _create_dummy_enemy(100000.0)
	bm.enemies.append(enemy)

	# Призыв духов и создание зоны «Олимп»
	MatveySkyGuardianAbilities.execute_ultimate(matvey, enemy, bm)
	MatveySkyGuardianAbilities.execute_skill_e(matvey, bm) # переключаем на Хикари
	MatveySkyGuardianAbilities.execute_ultimate(matvey, enemy, bm) # Хикари создает Зону «Олимп»

	if not MatveySkyGuardianAbilities.is_olymp_zone_active(bm):
		return false

	# Проверяем накопление стаков «Призыв» за атаки
	bm.action_hit_enemies.clear()
	bm.action_hit_enemies.append(enemy)
	bm.finish_attack_action() # +1 стак
	bm.action_hit_enemies.clear()
	bm.action_hit_enemies.append(enemy)
	bm.finish_attack_action() # +2 стак

	var stacks := int(enemy.get_meta("olymp_summon_stacks", 0))
	if stacks != 2:
		return false

	# Таймер истекает: расчет урона 10% + 2.5% за каждый предыдущий уровень
	# Для n=2: 10% + 12.5% = 22.5% от СА Матвея
	var olymp_timer: CombatUnit = null
	for s in bm.sanguinia_summons:
		if s != null and s.id == "olymp_zone_timer":
			olymp_timer = s
			break
	if olymp_timer == null:
		return false

	var hp_before := enemy.stats.hp
	MatveySkyGuardianAbilities.settle_olymp_zone(olymp_timer, bm)
	var pure_dmg := hp_before - enemy.stats.hp
	var expected_dmg := matvey.stats.atk * 0.225
	if absf(pure_dmg - expected_dmg) > 5.0:
		return false

	# Стаки должны сброситься, зона завершиться
	if enemy.has_meta("olymp_summon_stacks"):
		return false
	if MatveySkyGuardianAbilities.is_olymp_zone_active(bm):
		return false

	return true

# -----------------------------------------------------------------------------
# 7. ТЕСТ ДЕБАФФА «ВЫЖИГАНИЕ»
# -----------------------------------------------------------------------------
func test_scorch_burnout_debuff() -> bool:
	var bm := _create_bm()
	var matvey := MatveySkyGuardianAbilities.create_unit(0)
	bm.allies.append(matvey)
	var enemy := _create_dummy_enemy(100000.0)
	bm.enemies.append(enemy)

	# Накладываем Выжигание
	var spd_before := enemy.stats.get_effective_spd()
	MatveySkyGuardianAbilities.apply_scorch_burnout(enemy, 1, bm)
	if not enemy.has_meta("scorch_burnout_active"):
		return false

	# -20% скорости
	var spd_after := enemy.stats.get_effective_spd()
	if spd_after >= spd_before:
		return false

	# Урон от духа памяти провоцирует 12% чистого урона
	var fake_memo := Memosprite.new()
	fake_memo.is_ally = true
	var hp_before := enemy.stats.hp
	bm.deal_damage(enemy, 1000.0, fake_memo, CombatConstants.Element.QUANTUM, false, "memo_hit")
	var dealt_total := hp_before - enemy.stats.hp
	# Должно быть 1000 + 120 (12% чистого) = 1120
	if dealt_total < 1100.0:
		return false

	return true

# -----------------------------------------------------------------------------
# 8. ТЕСТ ЗАРЯДА И ОСОБЫХ НАВЫКОВ ДУХОВ ПАМЯТИ
# -----------------------------------------------------------------------------
func test_memosprite_charge_and_special_skills() -> bool:
	var bm := _create_bm()
	var matvey := MatveySkyGuardianAbilities.create_unit(0)
	bm.allies.append(matvey)
	var enemy := _create_dummy_enemy(10000.0)
	bm.enemies.append(enemy)

	MatveySkyGuardianAbilities.execute_ultimate(matvey, enemy, bm)
	matvey.set_meta("memosprite_charge", 0.0)

	# 1. Накопление заряда до 90%
	MatveySkyGuardianAbilities.add_memosprite_charge(90.0, bm)
	if float(matvey.get_meta("memosprite_charge", 0.0)) != 90.0:
		return false

	# 2. Доводим до 100%: активен Раймс -> Готов Особый Навык «Раньше это было моей Ультой»
	var rimes := MatveySkyGuardianAbilities.get_rimes_sprite(matvey, bm)
	if rimes == null:
		return false
	# Опустим ХП врага до 5%, чтобы проверить Казнь
	enemy.stats.hp = enemy.stats.max_hp * 0.05
	MatveySkyGuardianAbilities.add_memosprite_charge(10.0, bm)

	if not bool(rimes.get_meta("special_skill_ready", false)):
		return false

	# Активация Особого Навыка Раймса «Раньше это было моей Ультой»
	MatveySkyGuardianAbilities.execute_rimes_special_skill(rimes, enemy, bm)

	# Заряд должен сброситься до 0
	if float(matvey.get_meta("memosprite_charge", 0.0)) != 0.0:
		return false
	# Обычный враг с ХП < 10% должен быть казнён
	if enemy.is_alive():
		return false

	# 3. Теперь тестируем Особый Навык Хикари «Тучи прочь!»
	# Меняем форму на Хикари
	MatveySkyGuardianAbilities.execute_skill_e(matvey, bm)
	var hikari := MatveySkyGuardianAbilities.get_hikari_sprite(matvey, bm)
	if hikari == null:
		return false

	# Откатываем AV Матвея, чтобы проверить продвижение на 50%
	matvey.action_value = matvey.base_action_value

	# Накапливаем 100% заряда
	MatveySkyGuardianAbilities.add_memosprite_charge(100.0, bm)
	if not bool(hikari.get_meta("special_skill_ready", false)):
		return false

	# Активация Особого Навыка Хикари «Тучи прочь!» (цель: Матвей)
	MatveySkyGuardianAbilities.execute_hikari_special_skill(hikari, matvey, bm)

	# Продвижение Матвея на 50%
	if matvey.action_value > matvey.base_action_value * 0.51:
		return false
	# Бафф урона на 1 ход (+80%)
	if int(matvey.get_meta("clouds_away_dmg_buff_turns", 0)) != 1:
		return false
	if float(matvey.get_meta("clouds_away_dmg_buff_val", 0.0)) != 0.80:
		return false
	# След 1: Усиленный Навык Q готов
	if not bool(matvey.get_meta("enhanced_skill_q_ready", false)):
		return false
	# Заряд снова 0
	if float(matvey.get_meta("memosprite_charge", 0.0)) != 0.0:
		return false

	return true

# -----------------------------------------------------------------------------
# 9. ТЕСТ СЛЕДОВ И ЭЙДОЛОНОВ
# -----------------------------------------------------------------------------
func test_traces_and_eidolons() -> bool:
	var bm := _create_bm()
	# Тестируем со всеми эйдолонами (E6)
	var matvey := MatveySkyGuardianAbilities.create_unit(6)
	bm.allies.append(matvey)
	var enemy := _create_dummy_enemy(100000.0)
	bm.enemies.append(enemy)

	# E2: Игнор 30% всех сопротивлений
	# E4: Крит. шанс +30% при призыве духов
	# E6: Заряд удваивается, авто-наложение вечного Выжигания
	MatveySkyGuardianAbilities.execute_ultimate(matvey, enemy, bm)

	# E4 проверка
	if matvey.stats.crit_rate < 0.35: # базовые 5% + 30% от Е4
		return false

	# E6 проверка: вечное Выжигание на всех врагах
	if not enemy.has_meta("scorch_burnout_active") or not bool(enemy.get_meta("scorch_burnout_permanent", false)):
		return false

	# E6 проверка: удвоенный заряд (дали 5% -> получили 10%)
	matvey.set_meta("memosprite_charge", 0.0)
	MatveySkyGuardianAbilities.add_memosprite_charge(5.0, bm)
	if float(matvey.get_meta("memosprite_charge", 0.0)) != 10.0:
		return false

	# След 2: совместная атака с Девой луны
	var e_hp := enemy.stats.hp
	MatveySkyGuardianAbilities.on_moon_maiden_action(bm)
	if enemy.stats.hp >= e_hp:
		return false

	# След 3: Агро +20% и срез получаемого урона на 20% у Раймса
	var rimes := MatveySkyGuardianAbilities.get_rimes_sprite(matvey, bm)
	if rimes == null or rimes.aggro_value < 119.0:
		return false
	if not rimes.has_meta("rimes_trace3_dmg_red"):
		return false
	var r_hp := rimes.stats.hp
	bm.deal_damage(rimes, 1000.0, enemy)
	var dealt_to_rimes := r_hp - rimes.stats.hp
	if dealt_to_rimes > 850.0:
		return false

	return true

# -----------------------------------------------------------------------------
# 10. ТЕСТ ТЕХНИКИ
# -----------------------------------------------------------------------------
func test_technique() -> bool:
	if not MemoryHallManager.has_attack_technique("matvey_sky_guardian"):
		return false
	if not PureFictionManager.has_attack_technique("matvey_sky_guardian"):
		return false

	var bm := _create_bm()
	var matvey := MatveySkyGuardianAbilities.create_unit(0)
	bm.allies.append(matvey)
	var enemy := _create_dummy_enemy(100000.0)
	bm.enemies.append(enemy)

	matvey.energy = 0.0
	var e_hp := enemy.stats.hp
	MatveySkyGuardianAbilities.execute_technique(matvey, bm)

	# Восстановление 20% макс. энергии = 38 ед.
	if matvey.energy < 38.0:
		return false
	# Нанесение 160% СА урона врагу
	if enemy.stats.hp >= e_hp:
		return false

	return true

# -----------------------------------------------------------------------------
# 11. ТЕСТ РЕЕСТРОВ И ИНФО ПРОВАЙДЕРА
# -----------------------------------------------------------------------------
func test_registries_and_info_provider() -> bool:
	# 1. Проверка в BannerRotationManager
	var found_in_event := false
	for c in BannerRotationManager.EVENT_CHARACTERS:
		if c.get("id") == "matvey_sky_guardian":
			found_in_event = true
			break
	if not found_in_event:
		return false

	# 2. Проверка в BannerService
	var found_in_service := false
	for c in BannerService.DEFAULT_BANNERS:
		if c.get("id") == "matvey_sky_guardian":
			found_in_service = true
			break
	if not found_in_service:
		return false

	# 3. Проверка в CharacterRegistry
	var found_in_cr := false
	for c in CharacterRegistry.get_available_characters():
		if c.get("id") == "matvey_sky_guardian":
			found_in_cr = true
			break
	if not found_in_cr:
		return false

	# 4. Проверка описания в BattleInfoProvider
	var matvey := MatveySkyGuardianAbilities.create_unit(0)
	var skills_desc := BattleInfoProvider.get_skills_text(matvey)
	if not "МАТВЕЙ • ХРАНИТЕЛЬ НЕБЕС" in skills_desc:
		return false
	if not "Хикари" in skills_desc or not "Раймс" in skills_desc:
		return false

	# 5. Проверка отображения дебаффов врага
	var enemy := _create_dummy_enemy()
	enemy.set_meta("scorch_burnout_active", true)
	enemy.set_meta("scorch_burnout_turns", 1)
	enemy.set_meta("olymp_summon_stacks", 3)
	var st_text := BattleInfoProvider.get_statuses_text(enemy)
	if not "Выжигание" in st_text:
		return false
	if not "Призыв x3" in st_text:
		return false

	return true


# -----------------------------------------------------------------------------
# 12. ТЕСТ КВАНТОВОЙ СФЕРЫ И СВОЙСТВА ACTIVE_ULT_UNIT
# -----------------------------------------------------------------------------
func test_quantum_sphere_and_active_ult_unit() -> bool:
	var bm := _create_bm()
	bm.phase = BattleManager.Phase.RUNNING
	var matvey := MatveySkyGuardianAbilities.create_unit(0)
	bm.allies.append(matvey)
	var enemy := _create_dummy_enemy(200000.0)
	enemy.weaknesses.clear()
	bm.enemies.append(enemy)

	# 1. Проверка свойства active_ult_unit
	if "active_ult_unit" not in bm:
		print("FAIL: active_ult_unit property missing on BattleManager")
		print("FAIL AT LINE 529"); return false
	if bm.active_ult_unit != null:
		print("FAIL AT LINE 531"); return false

	# 2. Наденем сферу на КВАНТОВЫЙ урон (+38.8%)
	matvey.set_meta("relic_quantum_dmg_bonus", 0.388)
	matvey.stats.crit_rate = 0.0

	# Первый каст Сверхспособности через queue_ultimate
	matvey.energy = matvey.max_energy
	bm.queue_ultimate(matvey)

	# Проверяем призыв духов и их типы
	if not bool(matvey.get_meta("memosprites_summoned", false)):
		print("FAIL AT LINE 542"); return false

	var rimes := MatveySkyGuardianAbilities.get_rimes_sprite(matvey, bm)
	var hikari := MatveySkyGuardianAbilities.get_hikari_sprite(matvey, bm)
	if rimes == null or hikari == null:
		print("FAIL AT LINE 547"); return false
	rimes.stats.crit_rate = 0.0
	hikari.stats.crit_rate = 0.0

	# Дух Памяти Раймс — КВАНТОВЫЙ, НЕ путать с персонажем Охоты Rimes!
	if rimes.element != CombatConstants.Element.QUANTUM or rimes.id != "rimes_memosprite":
		print("FAIL AT LINE 551"); return false
	if hikari.element != CombatConstants.Element.IMAGINARY or hikari.id != "hikari_memosprite":
		print("FAIL AT LINE 553"); return false

	# Дух Памяти Раймс должен унаследовать квантовый бонус сферы
	if absf(float(rimes.get_meta("relic_quantum_dmg_bonus", 0.0)) - 0.388) > 0.001:
		print("FAIL AT LINE 557"); return false

	# У Матвея нет физ. бонуса и нет мнимого бонуса сферы
	if float(matvey.get_meta("relic_phys_dmg_bonus", 0.0)) != 0.0:
		print("FAIL AT LINE 561"); return false
	if float(matvey.get_meta("relic_imaginary_dmg_bonus", 0.0)) != 0.0:
		print("FAIL AT LINE 563"); return false

	# 3. Проверка: Сфера на квантовый урон повышает ТОЛЬКО квантовый урон!
	# Переключаем активную форму на Хикари (значит пассивен Раймс -> Квант!)
	MatveySkyGuardianAbilities.execute_skill_e(matvey, bm)
	if String(matvey.get_meta("active_memosprite", "")) != "hikari":
		print("FAIL AT LINE 569"); return false

	# Базовая атака делит урон на 50% физ (Матвей) и 50% квант (Раймс)
	var bm_clean := _create_bm()
	bm_clean.phase = BattleManager.Phase.RUNNING
	var matvey_clean := MatveySkyGuardianAbilities.create_unit(0)
	matvey_clean.stats.crit_rate = 0.0
	bm_clean.allies.append(matvey_clean)
	var enemy_clean := _create_dummy_enemy(200000.0)
	enemy_clean.weaknesses.clear()
	bm_clean.enemies.append(enemy_clean)
	MatveySkyGuardianAbilities.execute_ultimate(matvey_clean, enemy_clean, bm_clean)
	MatveySkyGuardianAbilities.execute_skill_e(matvey_clean, bm_clean)
	var rimes_c := MatveySkyGuardianAbilities.get_rimes_sprite(matvey_clean, bm_clean)
	var hikari_c := MatveySkyGuardianAbilities.get_hikari_sprite(matvey_clean, bm_clean)
	if rimes_c: rimes_c.stats.crit_rate = 0.0
	if hikari_c: hikari_c.stats.crit_rate = 0.0

	var hp_before_sphere := enemy.stats.hp
	MatveySkyGuardianAbilities.execute_basic_attack(matvey, enemy, bm)
	var dmg_sphere := hp_before_sphere - enemy.stats.hp

	var hp_before_clean := enemy_clean.stats.hp
	MatveySkyGuardianAbilities.execute_basic_attack(matvey_clean, enemy_clean, bm_clean)
	var dmg_clean := hp_before_clean - enemy_clean.stats.hp

	# Урон со сферой ДОЛЖЕН быть строго выше урона без сферы (+38.8% к квантовой половине)
	if dmg_sphere <= dmg_clean:
		print("FAIL: dmg_sphere (%.1f) must be > dmg_clean (%.1f)" % [dmg_sphere, dmg_clean])
		print("FAIL AT LINE 593"); return false

	# Теперь переключаем на активного Раймса (пассивен Хикари -> Мнимый урон):
	MatveySkyGuardianAbilities.execute_skill_e(matvey, bm)
	MatveySkyGuardianAbilities.execute_skill_e(matvey_clean, bm_clean)

	var hp_h_sphere := enemy.stats.hp
	MatveySkyGuardianAbilities.execute_basic_attack(matvey, enemy, bm)
	var dmg_h_sphere := hp_h_sphere - enemy.stats.hp

	var hp_h_clean := enemy_clean.stats.hp
	MatveySkyGuardianAbilities.execute_basic_attack(matvey_clean, enemy_clean, bm_clean)
	var dmg_h_clean := hp_h_clean - enemy_clean.stats.hp

	# Квантовая сфера НЕ ДОЛЖНА давать прибавки к Мнимому урону Хикари и Физ. урону Матвея!
	if absf(dmg_h_sphere - dmg_h_clean) > 0.05:
		print("FAIL: Quantum sphere boosted non-quantum damage! diff: %.2f" % absf(dmg_h_sphere - dmg_h_clean))
		print("FAIL AT LINE 610"); return false

	return true

# -----------------------------------------------------------------------------
# 13. ТЕСТ ТРЕКЕРА УРОНА ДЛЯ ОБЕИХ ФОРМ ДУХОВ ПАМЯТИ
# -----------------------------------------------------------------------------
func test_memosprite_damage_tracker() -> bool:
	var bm := _create_bm()
	var matvey := MatveySkyGuardianAbilities.create_unit(0)
	bm.allies.append(matvey)
	var enemy := _create_dummy_enemy(200000.0)
	bm.enemies.append(enemy)

	MatveySkyGuardianAbilities.execute_ultimate(matvey, enemy, bm)
	var rimes := MatveySkyGuardianAbilities.get_rimes_sprite(matvey, bm)
	var hikari := MatveySkyGuardianAbilities.get_hikari_sprite(matvey, bm)
	if rimes == null or hikari == null:
		return false

	# Наносим урон от имени Раймса
	bm.deal_damage(enemy, 500.0, rimes, CombatConstants.Element.QUANTUM, false, "rimes_test_hit")
	# Наносим урон от имени Хикари
	bm.deal_damage(enemy, 300.0, hikari, CombatConstants.Element.IMAGINARY, false, "hikari_test_hit")

	if not bm.memosprite_damage_tracker.has("matvey_sky_guardian"):
		return false

	var tracker: Dictionary = bm.memosprite_damage_tracker["matvey_sky_guardian"]
	if not tracker.has(rimes.id) or not tracker.has(hikari.id):
		return false

	var r_info: Dictionary = tracker[rimes.id]
	var h_info: Dictionary = tracker[hikari.id]
	if float(r_info.get("damage", 0.0)) < 499.0:
		return false
	if float(h_info.get("damage", 0.0)) < 299.0:
		return false

	return true

# -----------------------------------------------------------------------------
# 14. ТЕСТ ВОССТАНОВЛЕНИЯ ЭНЕРГИИ МАТВЕЮ ПРИ АТАКАХ ДУХОВ ПАМЯТИ
# -----------------------------------------------------------------------------
func test_memosprite_energy_restoration() -> bool:
	var bm := _create_bm()
	var matvey := MatveySkyGuardianAbilities.create_unit(0)
	bm.allies.append(matvey)
	var enemy := _create_dummy_enemy(50000.0)
	bm.enemies.append(enemy)

	# Призываем духов
	MatveySkyGuardianAbilities.execute_ultimate(matvey, enemy, bm)
	var rimes := MatveySkyGuardianAbilities.get_rimes_sprite(matvey, bm)
	var hikari := MatveySkyGuardianAbilities.get_hikari_sprite(matvey, bm)
	if rimes == null or hikari == null:
		return false

	# 1. Атака Раймса (Ход) восстанавливает энергию
	matvey.energy = 10.0
	MatveySkyGuardianAbilities.execute_rimes_normal_skill(rimes, enemy, bm)
	if matvey.energy <= 10.0:
		print("FAIL: Rimes normal skill did not restore energy to Matvey")
		return false

	# 2. Особый Навык Раймса восстанавливает энергию
	matvey.energy = 10.0
	MatveySkyGuardianAbilities.execute_rimes_special_skill(rimes, enemy, bm)
	if matvey.energy <= 10.0:
		print("FAIL: Rimes special skill did not restore energy to Matvey")
		return false

	# 3. Атака Хикари восстанавливает энергию
	matvey.energy = 10.0
	MatveySkyGuardianAbilities.execute_hikari_normal_skill(hikari, enemy, bm)
	if matvey.energy <= 10.0:
		print("FAIL: Hikari normal skill did not restore energy to Matvey")
		return false

	# 4. Проверяем элементы духов: Раймс = Квантовый, Хикари = Мнимый
	if rimes.element != CombatConstants.Element.QUANTUM:
		return false
	if hikari.element != CombatConstants.Element.IMAGINARY:
		return false

	return true
