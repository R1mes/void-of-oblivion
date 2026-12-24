class_name ToughnessSystem
extends RefCounted

const KaoriSkyGuardianAbilities = preload("res://scripts/characters/kaori_sky_guardian.gd")
const SatomiAbilities = preload("res://scripts/characters/satomi.gd")
const JeffLightDevourerAbilities = preload("res://scripts/characters/jeff_light_devourer.gd")
const MusienkoLightDevourerAbilities = preload("res://scripts/characters/musienko_light_devourer.gd")
const NaamaLightDevourerAbilities = preload("res://scripts/characters/naama_light_devourer.gd")
const DanilLightDevourerAbilities = preload("res://scripts/characters/danil_light_devourer.gd")
const EmpyreanSpiritDotsevaBoss = preload("res://scripts/enemies/empyrean_spirit_dotseva.gd")
const EmpyreanSoldierEnemy = preload("res://scripts/enemies/empyrean_soldier.gd")
const MarcoEmpyreanBerserker = preload("res://scripts/enemies/marco_empyrean_berserker.gd")

const BASE_TGH_REDUCTION := 30.0

# Откройте toughness_system.gd и обновите первую функцию класса:
# === ЗАМЕНИТЬ МЕТОД apply_weakness_hit В TOUGHNESS_SYSTEM.GD ===
# === ОБНОВЛЕННЫЙ МЕТОД В TOUGHNESS_SYSTEM.GD ===
static func get_effective_hit_element(attacker: CombatUnit) -> int:
	if attacker == null:
		return CombatConstants.Element.PHYSICAL
	if attacker.has_meta("current_attack_element"):
		return int(attacker.get_meta("current_attack_element"))
	if attacker.id == "lenskaya_antimatter":
		var stance: String = String(attacker.get_meta("lenskaya_am_stance", "none"))
		if not stance in ["keeper", "warrior"] and attacker.eidolon < 6:
			return CombatConstants.Element.PHYSICAL
	return attacker.element

static func apply_weakness_hit(
	attacker: CombatUnit,
	target: CombatUnit,
	battle: BattleManager,
	multiplier: float = 1.0,
	ignore_weakness: bool = false
) -> bool:
	if target == null or attacker == null:
		return false 
	if target.has_meta("pending_phase_transition") and bool(target.get_meta("pending_phase_transition")):
		return false
	# Дух Эмпирейцев • Доцева (1-я фаза): уязвимости ЗАБЛОКИРОВАНЫ, стойкость нельзя пробить ни при каких обстоятельствах!
	if EmpyreanSpiritDotsevaBoss.is_toughness_locked(target):
		return false
	if target.has_meta("rimes_isolation_source") and attacker.id != "rimes":
		return false 
	if not target.is_ally and target.max_toughness <= 0.0:
		return false
	var hitting_exo: bool = false
	if target.toughness <= 0.0:
		if float(target.get_meta("exo_toughness", 0.0)) > 0.0:
			hitting_exo = true
		else:
			return false
	else:
		# Если основная стойкость восстановилась (ход, смена фазы босса и т.п.), сбрасываем флаг Псевдостойкости
		if bool(target.get_meta("exo_toughness_granted_this_break", false)):
			target.remove_meta("exo_toughness_granted_this_break")
			target.remove_meta("exo_toughness")
			target.remove_meta("exo_max_toughness")
	var hit_elem: int = get_effective_hit_element(attacker)
	var allow_ignore: bool = ignore_weakness
	var mus_ld_zone_active: bool = (attacker.id == MusienkoLightDevourerAbilities.ID and MusienkoLightDevourerAbilities.is_zone_active(attacker))
	if mus_ld_zone_active:
		allow_ignore = true
	if battle != null and (battle.battle_mode == "level_49" or battle.battle_mode == "level_60") and (attacker is Memosprite or bool(attacker.get_meta("is_memosprite", false))):
		allow_ignore = true
	# Марина • Хранитель небес и её дух памяти Эго не имеют игнорирования уязвимостей
	var is_marina_or_ego: bool = (attacker.id == "marina_sky_guardian" or attacker.id == "ego" or attacker.id == "ego_memosprite" or (attacker is Memosprite and ((attacker as Memosprite).owner_id == "marina_sky_guardian" or ((attacker as Memosprite).owner != null and (attacker as Memosprite).owner.id == "marina_sky_guardian"))))
	if is_marina_or_ego:
		allow_ignore = false
	# Урон по Псевдостойкости наносится ВСЕГДА вне зависимости от типов уязвимости противника
	if hitting_exo:
		allow_ignore = true
	if not allow_ignore and not CombatConstants.element_matches_weakness(hit_elem, target.weaknesses):
		return false

	# Учитываем множитель конкретного умения при срезе стойкости
	# (новое значение stats.weakness_efficiency автоматически учтено здесь)
	var reduction: float = BASE_TGH_REDUCTION * (1.0 + attacker.stats.weakness_efficiency) * multiplier
	if attacker.id == MusienkoLightDevourerAbilities.ID:
		var t3_tgh_pct: float = float(attacker.get_meta("musienko_ld_trace3_tgh_pct", 0.0))
		if t3_tgh_pct > 0.0:
			reduction *= (1.0 + t3_tgh_pct)
	if target.has_meta("lenskaya_radiance_enemy_turns") and int(target.get_meta("lenskaya_radiance_enemy_turns", 0)) > 0:
		reduction *= 1.50
	if battle != null and battle.battle_mode == "dungeon_rebellion_ruins" and (attacker is Memosprite or bool(attacker.get_meta("is_memosprite", false))):
		reduction *= 2.0
	if battle != null and battle.battle_mode == "level_55" and target.id == "kyle_rebel_leader" and (attacker is Memosprite or bool(attacker.get_meta("is_memosprite", false))):
		reduction *= 2.0
	if battle != null and battle.battle_mode == "level_60" and (attacker is Memosprite or bool(attacker.get_meta("is_memosprite", false))):
		reduction *= 1.50
	if battle != null and battle.battle_mode == "level_44":
		var any_broken: bool = false
		for e in battle.enemies:
			if e != null and e.is_alive() and e.statuses.toughness_broken:
				any_broken = true
				break
		if any_broken:
			reduction *= 1.50
	
	if hitting_exo:
		var prev_exo: float = float(target.get_meta("exo_toughness", 0.0))
		var exo: float = maxf(prev_exo - reduction, 0.0)
		var dealt_exo: float = maxf(0.0, prev_exo - exo)
		target.set_meta("exo_toughness", exo)
		if battle != null:
			battle.unit_updated.emit(target)
		var broke_exo := false
		if exo <= 0.0:
			_trigger_break(attacker, target, battle, hit_elem, true)
			broke_exo = true
		if dealt_exo > 0.0:
			JeffLightDevourerAbilities.on_enemy_toughness_damaged(attacker, dealt_exo, battle)
			if battle != null and battle.has_method("on_enemy_toughness_shred_hit"):
				battle.on_enemy_toughness_shred_hit(target, attacker, dealt_exo)
		return broke_exo

	var prev_tgh: float = target.toughness
	target.toughness = maxf(prev_tgh - reduction, 0.0)
	var dealt_tgh: float = maxf(0.0, prev_tgh - target.toughness)

	var broke_main := false
	if target.toughness <= 0.0:
		_trigger_break(attacker, target, battle, hit_elem, false)
		broke_main = true
	if dealt_tgh > 0.0:
		JeffLightDevourerAbilities.on_enemy_toughness_damaged(attacker, dealt_tgh, battle)
		if battle != null and battle.has_method("on_enemy_toughness_shred_hit"):
			battle.on_enemy_toughness_shred_hit(target, attacker, dealt_tgh)
	return broke_main

# === ЗАМЕНИТЬ МЕТОД _trigger_break В TOUGHNESS_SYSTEM.GD ===
static func _trigger_break(attacker: CombatUnit, target: CombatUnit, battle: BattleManager, break_elem: int = -1, is_exo_break: bool = false) -> void:
	var eff_elem: int = break_elem if break_elem != -1 else get_effective_hit_element(attacker)
	var break_dmg: float = DamageCalculator.calc_break_damage(attacker, target, 1.0, eff_elem)

	# Бонус фракции Свечение (Ленская • Хранитель небес): урон пробития команды +30% (или +45% при 3+)
	if battle != null and battle.get_radiance_count() >= 2 and battle.get_chosen_star_guide() == "lenskaya_sky_guardian":
		break_dmg *= (1.45 if battle.get_radiance_count() >= 3 else 1.30)

	# Аномалия Уровня 13: Урон Пробития и Суперпробития +50%
	if battle.battle_mode == "level_13":
		break_dmg *= 1.50

	# Бронированный Рыцарь: Снятие Адской Брони при пробое и удвоение урона пробития
	if target.id == "void_armored" and target.has_meta("hell_armor") and target.get_meta("hell_armor"):
		target.set_meta("hell_armor", false)
		break_dmg *= 2.0 # Удваиваем урон пробития
		battle.log_message("Уязвимость пробита в состоянии Адской Брони! Броня разрушена, урон пробития удвоен!")

	# Серверный Вирус: Пробитие его уязвимости даёт 40 Векторов
	if target.id == "server_virus":
		battle.add_console_vectors(40)
		battle.log_message("🌐 Пробита уязвимость Серверного Вируса! Получено +40 Векторов Консоли!")
		
		# Аномалия Уровня 15: сносит 2 слоя Файрвола и наносит 10% макс ХП
		if battle.battle_mode == "level_15" and target.has_meta("server_virus_firewall"):
			var fw: int = int(target.get_meta("server_virus_firewall", 0))
			fw = maxi(0, fw - 2)
			target.set_meta("server_virus_firewall", fw)
			battle.log_message("⚡ Аномалия Уровня 15: Пробитие стойкости снесло 2 слоя Файрвола! Осталось: %d" % fw)
			if fw == 0:
				battle.add_console_vectors(10)
				target.set_meta("server_virus_breached_turns", 2)
				battle.log_message("💥 Файрвол Серверного Вируса полностью взломан! Получено +10 Векторов, цель получает +20% уязвимости на 2 хода!")
				battle.unit_updated.emit(target)
			var extra_virus_dmg := target.stats.max_hp * 0.10
			battle.deal_damage(target, extra_virus_dmg, attacker, -1, false, "True Damage")


	# Мусиенко • Пожиратель света: След 2 (+50% урона при пробитии Псевдостойкости) и Зона (+10% ФИНАЛЬНОГО урона пробития)
	if attacker.id == MusienkoLightDevourerAbilities.ID:
		if is_exo_break:
			break_dmg *= 1.50
		if MusienkoLightDevourerAbilities.is_zone_active(attacker):
			break_dmg *= 1.10

	# Мусиенко • Пожиратель света E2/E6: урон пробития может быть критическим (+40% / +100% КУ)
	var is_break_crit: bool = false
	if attacker.id == MusienkoLightDevourerAbilities.ID and attacker.eidolon >= 2:
		var mus_crit := MusienkoLightDevourerAbilities.roll_break_crit(attacker)
		is_break_crit = bool(mus_crit.get("crit", false))
		break_dmg *= float(mus_crit.get("mult", 1.0))

	# ИСПРАВЛЕНО: Наносим урон через deal_damage, чтобы он записывался в статистику атакующего
	battle.deal_damage(target, break_dmg, attacker, -1, is_break_crit)

	battle.log_message(
		"%s пробил %s %s! Урон пробития: %d" % [
			attacker.display_name,
			"Псевдостойкость" if is_exo_break else "стойкость",
			target.display_name,
			int(break_dmg),
		],
	)

	target.statuses.toughness_broken = true
	target.statuses.toughness_break_source = attacker.display_name
	target.statuses.damage_taken_bonus = CombatConstants.BREAK_DAMAGE_BONUS
	# Пробитие Псевдостойкости НЕ откладывает действие противника (цель уже считается пробитой)
	if not is_exo_break:
		target.delay_action(CombatConstants.BREAK_ACTION_DELAY * 100.0)

		if target.statuses.suppression_stacks > 0:
			target.delay_action(CombatConstants.SUPPRESSION_BREAK_EXTRA_DELAY * 100.0)

		# След 3 Михаила: задержка действия врага с «Видением конца» на 20%
		if target.has_meta("mikhail_vision_of_end_turns") and int(target.get_meta("mikhail_vision_of_end_turns", 0)) > 0:
			target.delay_action(20.0)
			if battle != null and battle.has_method("log_message"):
				battle.log_message("👁 [След 3 Михаила] Пробитие уязвимости противника с «Видением конца»: действие %s задержано на 20%%!" % target.display_name)

	_apply_break_status(eff_elem, target, battle, attacker)
	if battle.has_method("on_enemy_toughness_broken"):
		battle.on_enemy_toughness_broken(target)
	if battle != null and battle.has_method("on_candy_party_weakness_broken"):
		battle.on_candy_party_weakness_broken(attacker, target)
	if battle.has_method("on_debuff_applied_to_enemy") and attacker != null and attacker.is_ally:
		battle.on_debuff_applied_to_enemy(target, attacker)
	if battle != null and battle.has_method("notify_debuff_applied") and attacker != null and attacker.is_ally:
		battle.notify_debuff_applied(target, attacker)

	# --- ИСПРАВЛЕНО: ГЛОБАЛЬНОЕ НАЛОЖЕНИЕ СРЕЗА ЗАЩИТЫ ЖЕРТВЫ СИМБИОЗА (4 части) ПРИ ПРОБОЕ ---
	if attacker.has_meta("set_symbiosis_4"):
		battle.apply_def_reduction(target, "Жертва долгого симбиоза (4ч)", 0.15, 99)
		battle.log_message("❄ Сет Симбиоза (4ч) %s: Защита %s снижена на 15%% при пробитии уязвимости!" % [attacker.display_name, target.display_name])

	# Каори • Хранитель небес: обработка талантов пробития
	KaoriSkyGuardianAbilities.on_enemy_weakness_broken(attacker, target, battle)
	# Сатоми: Талант (+1 заряд), След 2 (уязвимость к пробитию), След 3 (+1 заряд и +10 энергии за Элиту/Босса)
	SatomiAbilities.on_enemy_weakness_broken(target, battle)
	# Джефф • Пожиратель света: След 2 (+15 ЭН и +15% Суперпробития Слушателю), След 3 (щит за Элиту/Босса), E6 (доп. физ. пробитие)
	JeffLightDevourerAbilities.on_enemy_weakness_broken(attacker, target, battle)
	# Мусиенко • Пожиратель света: E6 (+10 Зеро при пробитии уязвимости врага)
	MusienkoLightDevourerAbilities.on_enemy_weakness_broken(target, battle)
	# Наама • Пожирательница света: Талант (+5 ЭН, +5 Зеро, +30% СКР), След 1 (+20 Зеро), След 3 (40% лед. пробитие +30% урона)
	NaamaLightDevourerAbilities.on_enemy_weakness_broken(attacker, target, battle, is_exo_break)
	# Данил • Пожиратель света: Маршал уничтожения, След 1 (+1 х.), След 2 (25% пробитие Маршала), Э4 (хил), Э6 (снятие долга смерти)
	DanilLightDevourerAbilities.on_enemy_weakness_broken(attacker, target, battle, is_exo_break)
	# Дух Эмпирейцев • Доцева и Отражение: реакция на пробитие стойкости / Псевдостойкости
	EmpyreanSpiritDotsevaBoss.on_unit_weakness_broken(target, attacker, battle, is_exo_break)
	# Солдат Эмпирейцев: при пробитии соседние враги получают 1/3 от урона пробития
	if target.id == EmpyreanSoldierEnemy.ID:
		EmpyreanSoldierEnemy.on_toughness_broken(target, attacker, break_dmg, battle)
	# Марко • Берсерк Эмпирейцев: Раскол Берсерка (+25% урона пробития/суперпробития на 2 хода)
	elif target.id == MarcoEmpyreanBerserker.ID:
		MarcoEmpyreanBerserker.on_toughness_broken(target, battle)

	# Пожиратели света [3]: при пробитии основной стойкости накладывает Псевдостойкость = 40% макс. стойкости
	# Инвариант: если у цели есть >0 обычной стойкости или ожидается смена фазы босса, Псевдостойкость НЕ накладывается!
	if not is_exo_break and battle != null and battle.has_method("get_light_devourers_count") and battle.get_light_devourers_count() >= 3:
		if target.is_alive() and target.toughness <= 0.0 and not bool(target.get_meta("pending_phase_transition", false)) and target.max_toughness > 0.0 and not bool(target.get_meta("exo_toughness_granted_this_break", false)):
			var exo_val: float = target.max_toughness * 0.40
			target.set_meta("exo_max_toughness", exo_val)
			target.set_meta("exo_toughness", exo_val)
			target.set_meta("exo_toughness_granted_this_break", true)
			battle.log_message("🌑 Пожиратели света [3]: %s получает Псевдостойкость (%.0f ед.)!" % [target.display_name, exo_val])
			battle.unit_updated.emit(target)

	# Пожиратели света [4]: пробитие основной стойкости Элиты -> +20% продвижения и +10% энергии; Босса -> +35% продвижения и +20% энергии (не на Псевдостойкости!)
	if not is_exo_break and battle != null and battle.has_method("get_light_devourers_count") and battle.get_light_devourers_count() >= 4:
		if SatomiAbilities.is_elite_or_boss(target):
			var is_boss_tgt: bool = bool(target.get_meta("is_boss", false)) or bool(target.get_meta("is_weekly_boss", false)) or target.id.contains("boss") or target.id in [
				"void_boss", "masked_silhouette", "shoji_vz", "velzebul_boss",
				"rimes_final_boss", "kyle_rebel_leader", "chronomaster_boss",
				"chronomaster_naama", "distortion_boss", "beelzebub_devourer",
				"jeff_greed_boss", "corrupted_light_devourer", "empyrean_spirit_dotseva",
			]
			var adv_pct: float = 35.0 if is_boss_tgt else 20.0
			var en_pct: float = 0.20 if is_boss_tgt else 0.10
			var affected_any := false
			for ally in battle.get_all_allies_and_memosprites(true):
				if ally != null and ally.is_alive() and battle.is_light_devourers_member(ally):
					ally.advance_action(adv_pct)
					battle.gain_energy_with_err(ally, ally.max_energy * en_pct)
					battle.unit_updated.emit(ally)
					affected_any = true
			if affected_any:
				battle.action_order_changed.emit()
				battle.log_message("🌑 Пожиратели света [4]: Пробитие %s %s продвинуло действия Пожирателей света на %d%% и восстановило %d%% энергии!" % ["босса" if is_boss_tgt else "элиты", target.display_name, int(adv_pct), int(en_pct * 100.0)])

	# ИСПРАВЛЕНО: След 1 Каори переработан на доп. урон (150 * ЭП)% от её силы атаки
	if attacker.id == KaoriAbilities.ID:
		var kaori_trace_dmg: float = (1.50 * attacker.get_effective_be()) * attacker.stats.atk
		battle.deal_damage(target, kaori_trace_dmg, attacker)
		battle.log_message(
			"След 1 Каори: Доп. урон пробития (150 * ЭП)%% СА — %d" % int(kaori_trace_dmg),
		)

	# --- ИСПРАВЛЕНО: Талант Даши (Получение стака «Пируэта») ---
	if attacker.id == "dasha" and attacker.get_meta("circle_dance", false):
		var stacks: int = int(attacker.get_meta("pirouette_stacks", 0)) + 1
		attacker.set_meta("pirouette_stacks", stacks)
		battle.log_message("Талант Даши: Получен стак «Пируэта» (%d/3)!" % stacks)
		if stacks >= 3:
			attacker.set_meta("pirouette_stacks", 0)
			# Моментальный запуск бонус-атаки
			battle.execute_dasha_bonus_attack(attacker)

	# --- ИСПРАВЛЕНО: След 3 Даши (Накапливаем количество пробитых врагов Навыком Q за этот удар) ---
	if attacker.id == "dasha" and battle.get_meta("current_attack_type", "") == "skill_q":
		attacker.set_meta("dasha_q_breaks", int(attacker.get_meta("dasha_q_breaks", 0)) + 1)

	# --- ИСПРАВЛЕНО: Trace 2 Марины (союзник пробил — Марина наносит урон на свой счет) ---
	for ally in battle.allies:
		if ally.id == MarinaAbilities.ID and ally != attacker and ally.is_alive():
			var marina_break: float = DamageCalculator.calc_break_damage(ally, target)
			battle.deal_damage(target, marina_break, ally)
			battle.log_message(
				"След Марины: доп. урон пробития %d" % int(marina_break),
			)

	# Эйдолон 4 Данилла: накладывает щит Q на пробившего союзника при пробое Элиты
	if target.is_elite:
		var danill: CombatUnit = battle.get_danila_unit()
		if danill and danill.is_alive() and danill.eidolon >= 4:
			var q_shield: float = danill.stats.def * 0.60 + 330.0
			battle.apply_shield(attacker, q_shield, 3, "Е4 Данилла")
			battle.log_message("Эйдолон 4 Данилла: На %s наложен щит за пробитие Элиты!" % attacker.display_name)

	# Конус «Коснись...»: дает 1 стак Долга при пробитии союзником уязвимости
	for ally in battle.allies:
		if ally.is_alive() and ally.get_meta("light_cone_id", "") == "touch_waking_world":
			var current_debt: int = int(ally.get_meta("mutual_debt_stacks", 0))
			var new_debt: int = mini(current_debt + 1, 5)
			ally.set_meta("mutual_debt_stacks", new_debt)
			battle.log_message("🛡 Конус «Коснись...»: %s получил %d стак «Общего долга» за пробитие." % [ally.display_name, new_debt])

	# Световой конус «Ужин в одного»: при пробитии владельцем или духом продвигает действие пробившего на 30% и +20% ЭП на 1 ход (1 раз за ход владельца)
	if attacker != null:
		var sd_owner: CombatUnit = attacker
		if attacker is Memosprite:
			sd_owner = (attacker as Memosprite).owner
		elif attacker.has_meta("owner_unit"):
			sd_owner = attacker.get_meta("owner_unit") as CombatUnit
		
		if sd_owner != null and sd_owner.get_meta("light_cone_id", "") == "solo_dinner":
			if not bool(sd_owner.get_meta("solo_dinner_used_this_turn", false)):
				sd_owner.set_meta("solo_dinner_used_this_turn", true)
				attacker.advance_action(30.0)
				attacker.set_meta("solo_dinner_be_turns", 1)
				attacker.set_meta("solo_dinner_be_buff", 0.20)
				if battle != null and battle.current_unit == attacker:
					attacker.set_meta("solo_dinner_be_skip_tick", true)
				if battle != null:
					battle.action_order_changed.emit()
					battle.log_message("🍽 Конус «Ужин в одного»: %s пробил уязвимость! Действие продвинуто на 30%%, ЭП +20%% на 1 ход." % attacker.display_name)
		if attacker.get_meta("light_cone_id", "") == "world_destroyers_gathering":
			attacker.set_meta("wdg_be_buff_turns", 2)
			if battle != null and battle.current_unit == attacker:
				attacker.set_meta("wdg_be_skip_tick", true)
			if battle != null:
				battle.log_message("⚔ Конус «Собрание уничтожителей мира»: %s пробил уязвимость -> ЭП +24%% на 2 хода!" % attacker.display_name)
				battle.unit_updated.emit(attacker)
			
	# Эйдолон 2 Пусенкова • Хранителя небес:
	# Когда союзник пробивает уязвимость противника, Пусенков получает 12% скорости на 2 хода.
	if battle != null and attacker != null and attacker.is_ally:
		var pusenkov_sg: CombatUnit = null
		if battle.has_method("get_pusenkov_sky_guardian_unit"):
			pusenkov_sg = battle.get_pusenkov_sky_guardian_unit()
		else:
			for a in battle.allies:
				if a != null and a.is_alive() and a.id == "pusenkov_sky_guardian":
					pusenkov_sg = a
					break
		if pusenkov_sg != null and pusenkov_sg.is_alive() and pusenkov_sg.eidolon >= 2:
			var PusenkovClass = load("res://scripts/characters/pusenkov_sky_guardian.gd")
			if PusenkovClass != null:
				PusenkovClass.trigger_e2(pusenkov_sg, battle)

static func _apply_break_status(
	element: CombatConstants.Element,
	target: CombatUnit,
	battle: BattleManager,
	attacker: CombatUnit,
) -> void:
	var src := attacker.display_name
	match element:
		CombatConstants.Element.FIRE:
			target.statuses.break_status = "Горение"
			target.statuses.break_status_turns = 3
			target.statuses.break_status_source = src
			battle.log_message("%s получает Горение" % target.display_name)
		CombatConstants.Element.WIND:
			target.statuses.break_status = "Выветривание"
			target.statuses.break_status_turns = 3
			target.statuses.break_status_source = src
			battle.log_message("%s получает Выветривание" % target.display_name)
		CombatConstants.Element.PHYSICAL:
			target.statuses.break_status = "Кровотечение"
			target.statuses.break_status_turns = 3
			target.statuses.break_status_source = src
			battle.log_message("%s получает Кровотечение" % target.display_name)
		CombatConstants.Element.LIGHTNING:
			target.statuses.break_status = "Шок"
			target.statuses.break_status_turns = 3
			target.statuses.break_status_source = src
			battle.log_message("%s получает Шок" % target.display_name)
		CombatConstants.Element.ICE:
			if KaoriSkyGuardianAbilities.check_kiki_cc_attempt(target, battle):
				pass
			else:
				target.statuses.skip_next_turn = true
				target.statuses.skip_next_turn_source = src
				battle.log_message("%s заморожен!" % target.display_name)
		CombatConstants.Element.QUANTUM:
			target.statuses.entanglement_stacks += 1
			target.statuses.entanglement_source = src
			battle.log_message("%s получает Связывание (стак %d)" % [
				target.display_name,
				target.statuses.entanglement_stacks,
			])
		CombatConstants.Element.IMAGINARY:
			target.delay_action(50.0)
			target.statuses.imaginary_spd_debuff_turns = 2
			target.statuses.imaginary_source = src
			target.stats.add_spd_debuff(0.20)
			battle.log_message("%s в Оковах" % target.display_name)

static func on_hit_entanglement(target: CombatUnit) -> void:
	if target.statuses.entanglement_stacks > 0:
		target.statuses.entanglement_stacks += 1

# === ОБНОВЛЕННЫЙ МЕТОД В TOUGHNESS_SYSTEM.GD ===
static func process_turn_start_dots(target: CombatUnit, battle: BattleManager) -> void:
	# 1. Обработка Подавления Марины на Е1
	if target.statuses.suppression_is_dot and target.statuses.suppression_stacks > 0:
		var marina := battle.get_marina_unit()
		if marina and marina.is_alive() and marina.eidolon >= 1:
			var stacks := target.statuses.suppression_stacks
			var talent_mult := 0.40 * float(stacks)
			
			var dot_res := battle.calc_dmg(marina, target, talent_mult, 0.0, false, 0.0, 0.0, false, false)
			var dot_dmg := float(dot_res.get("damage", 0.0))
			
			# Наносим урон и сохраняем ФАКТИЧЕСКИ нанесенное значение (после всех множителей в deal_damage)
			var actual_dmg: float = battle.deal_damage(target, dot_dmg, marina, CombatConstants.Element.ICE, false, "DoT")
			
			# Выводим в логгер реальный урон
			battle.log_message(
				"DoT Подавления x%d на %s: %d урона (Е1 Марины)." % [stacks, target.display_name, int(actual_dmg)]
			)

	# 2. Обработка Связывания (Квантовый пробой)
	if target.statuses.entanglement_stacks > 0:
		var stacks := target.statuses.entanglement_stacks
		var dot := DamageCalculator.calc_dot_damage(
			battle._get_last_attacker_or_default(),
			0.20 * float(stacks),
		)
		# Сохраняем и выводим фактический урон
		var actual_dmg: float = battle.deal_damage(target, dot, battle._get_last_attacker_or_default())
		battle.log_message(
			"Связывание на %s: %d урона (%d стаков)" % [
				target.display_name, int(actual_dmg), stacks,
			],
		)
		target.statuses.entanglement_stacks = 0
		return

	# 3. Обработка остальных периодических эффектов пробития (Шок, Горение и т.д.)
	if target.statuses.break_status != "" and target.statuses.break_status_turns > 0:
		var dot := DamageCalculator.calc_dot_damage(
			battle._get_last_attacker_or_default(),
			0.30,
		)
		# Сохраняем и выводим фактический урон
		var actual_dmg: float = battle.deal_damage(target, dot, battle._get_last_attacker_or_default())
		battle.log_message(
			"DoT (%s) на %s: %d" % [
				target.statuses.break_status,
				target.display_name,
				int(actual_dmg),
			],
		)
		target.statuses.break_status_turns -= 1
		if target.statuses.break_status_turns <= 0:
			target.statuses.break_status = ""
			target.statuses.break_status_source = ""

	# 4. Обработка Кровотечения от Взломанных Чистильщиков (до 5 стаков)
	if target.has_meta("hacked_bleed_stacks") and int(target.get_meta("hacked_bleed_stacks", 0)) > 0:
		var stacks: int = int(target.get_meta("hacked_bleed_stacks", 0))
		var turns: int = int(target.get_meta("hacked_bleed_turns", 0))
		var dot := DamageCalculator.calc_dot_damage(battle._get_last_attacker_or_default(), 0.30 * float(stacks))
		var actual_dmg: float = battle.deal_damage(target, dot, battle._get_last_attacker_or_default(), CombatConstants.Element.PHYSICAL, false, "DoT")
		battle.log_message("🩸 Кровотечение [Взлом] x%d на %s: %d физ. урона!" % [stacks, target.display_name, int(actual_dmg)])
		turns -= 1
		target.set_meta("hacked_bleed_turns", turns)
		if turns <= 0:
			target.remove_meta("hacked_bleed_stacks")
			target.remove_meta("hacked_bleed_turns")
			target.remove_meta("hacked_bleed_source")

	# 5. Обработка DoT Орбитальной пушки («Конфетная вечеринка Сары», Уровень 2)
	if battle != null and battle.has_method("process_candy_party_orbital_dots"):
		battle.process_candy_party_orbital_dots(target)
								
static func tick_imaginary_debuff(target: CombatUnit) -> void:
	if target.statuses.imaginary_spd_debuff_turns > 0:
		target.statuses.imaginary_spd_debuff_turns -= 1
		if target.statuses.imaginary_spd_debuff_turns <= 0:
			target.stats.clear_spd_debuffs()
			target.statuses.imaginary_source = ""
