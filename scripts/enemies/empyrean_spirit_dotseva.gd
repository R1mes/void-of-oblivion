class_name EmpyreanSpiritDotsevaBoss
extends RefCounted

## Дух Эмпирейцев • Доцева — Босс (2 Фазы)
## Тактика: Пробитие (Пожиратели света)
## Уязвимости: Ветряной, Ледяной, Электрический
##
## Фаза 1 («Испытание Зеркалом»):
##   - Призывает Отражение (копия 1-го персонажа в отряде с фиксированными способностями).
##   - Пока Отражение живо, уязвимости Доцевой ЗАБЛОКИРОВАНЫ (стойкость невозможно уменьшить ни при каких обстоятельствах).
##   - Доцева помогает команде баффами (ЭП, Зеро, Энергия, ОН, очистка).
##   - Убийство Доцевой в 1-й фазе = МГНОВЕННОЕ ПОРАЖЕНИЕ (выводится предупреждающее окно на старте боя).
##   - Победа над Отражением мгновенно переводит бой во 2-ю фазу.
##
## Фаза 2 («Суд Духа Эмпирейцев»):
##   - Отражение больше не призывается, уязвимости Доцевой разблокированы.
##   - Реальный щит «Сияние Эмпирейцев» + 3 заряда «Небесная Печать» (-25% обычного урона; Пробитие/Суперпробитие не режутся).
##   - Пробитие стойкости снимает 2 заряда, пробитие Псевдостойкости снимает все заряды сразу, трата 30+ Зеро снимает 1 заряд.
##   - Снятие всех зарядов разрушает щит, наносит 12% макс. ХП чистого урона и накладывает «Расколотый Свет» (+40% получаемого урона пробития/Суперпробития на 2 х.).

const ID: String = "empyrean_spirit_dotseva"
const REFLECTION_ID: String = "dotseva_reflection"

const PHASE_1_HP: float = 242000.0
const PHASE_2_HP: float = 572000.0
const REFLECTION_HP: float = 308000.0
const BOSS_TOUGHNESS: float = 240.0
const REFLECTION_TOUGHNESS: float = 180.0
const EMPYREAN_SHIELD_VAL: float = 45000.0
const MAX_SEAL_STACKS: int = 3

static func create_unit(slot_idx: int = 1) -> CombatUnit:
	var unit := CombatUnit.new()
	unit.setup_from_template({
		"id": ID,
		"name": "Дух Эмпирейцев • Доцева",
		"element": CombatConstants.Element.IMAGINARY,
		"path": CombatConstants.Path.HARMONY,
		"is_ally": false,
		"is_elite": true,
		"stats": {
			"hp": PHASE_1_HP,
			"atk": 1350.0,
			"def": 1100.0,
			"spd": 118.0,
			"crit_rate": 0.10,
			"crit_dmg": 0.50,
			"effect_hit_rate": 0.25,
			"effect_res": 0.30,
		},
		"toughness": BOSS_TOUGHNESS,
		"weaknesses": [
			CombatConstants.Element.WIND,
			CombatConstants.Element.ICE,
			CombatConstants.Element.LIGHTNING,
		],
	})
	unit.slot_index = slot_idx
	unit.max_toughness = BOSS_TOUGHNESS
	unit.toughness = BOSS_TOUGHNESS
	unit.set_meta("base_hp_original", PHASE_1_HP)
	unit.set_meta("base_atk_original", 1350.0)
	unit.set_meta("base_def_original", 1100.0)
	unit.set_meta("base_spd_original", 118.0)
	unit.set_meta("phase", 1)
	unit.set_meta("max_phases", 2)
	unit.set_meta("phase_2_hp", PHASE_2_HP)
	unit.set_meta("phase_2_atk", 1550.0)
	unit.set_meta("phase_2_def", 1150.0)
	unit.set_meta("phase_2_spd", 126.0)
	unit.set_meta("is_boss", true)
	unit.set_meta("cannot_be_executed", true)
	unit.set_meta("cannot_be_split", true)
	unit.set_meta("empyrean_dotseva_tgh_locked", true)
	unit.set_meta("empyrean_turn_count", 0)
	unit.set_meta("empyrean_p2_turn_count", 0)
	unit.set_meta("empyrean_seal_stacks", 0)
	unit.set_meta("empyrean_shattered_light_turns", 0)
	unit.set_meta("empyrean_warning_shown", false)
	return unit

static func create_reflection_unit(copied_ally: CombatUnit, slot_idx: int = 2) -> CombatUnit:
	var copy_name: String = copied_ally.display_name if copied_ally != null else "Мусиенко • Пожиратель света"
	var copy_id: String = copied_ally.id if copied_ally != null else "musienko_light_devourer"
	var unit := CombatUnit.new()
	unit.setup_from_template({
		"id": REFLECTION_ID,
		"name": "Отражение: %s" % copy_name,
		"element": CombatConstants.Element.WIND,
		"path": CombatConstants.Path.DESTRUCTION,
		"is_ally": false,
		"is_elite": true,
		"stats": {
			"hp": REFLECTION_HP,
			"atk": 1250.0,
			"def": 1050.0,
			"spd": 122.0,
			"crit_rate": 0.10,
			"crit_dmg": 0.50,
			"effect_hit_rate": 0.25,
			"effect_res": 0.20,
		},
		"toughness": REFLECTION_TOUGHNESS,
		"weaknesses": [
			CombatConstants.Element.WIND,
			CombatConstants.Element.ICE,
			CombatConstants.Element.LIGHTNING,
		],
	})
	unit.slot_index = slot_idx
	unit.max_toughness = REFLECTION_TOUGHNESS
	unit.toughness = REFLECTION_TOUGHNESS
	unit.set_meta("copied_ally_id", copy_id)
	unit.set_meta("copied_ally_name", copy_name)
	unit.set_meta("is_dotseva_reflection", true)
	unit.set_meta("cannot_be_executed", true)
	unit.set_meta("reflection_turn_count", 0)
	unit.set_meta("reflection_shell_active", true)
	return unit

static func has_living_reflection(bm: BattleManager) -> bool:
	if bm == null:
		return false
	for e in bm.enemies:
		if e != null and e.is_alive() and e.id == REFLECTION_ID:
			return true
	return false

static func get_reflection_unit(bm: BattleManager) -> CombatUnit:
	if bm == null:
		return null
	for e in bm.enemies:
		if e != null and e.is_alive() and e.id == REFLECTION_ID:
			return e
	return null

static func get_boss_unit(bm: BattleManager) -> CombatUnit:
	if bm == null:
		return null
	for e in bm.enemies:
		if e != null and e.id == ID:
			return e
	return null

static func is_toughness_locked(target: CombatUnit) -> bool:
	if target == null or target.id != ID:
		return false
	return int(target.get_meta("phase", 1)) == 1 and bool(target.get_meta("empyrean_dotseva_tgh_locked", false))

static func on_battle_start(boss: CombatUnit, bm: BattleManager) -> void:
	if boss == null or bm == null or boss.id != ID:
		return
	if int(boss.get_meta("phase", 1)) != 1:
		return
	# Блокируем уязвимости Доцевой в 1-й фазе и призываем Отражение 1-го союзника
	boss.set_meta("empyrean_dotseva_tgh_locked", true)
	if not has_living_reflection(bm):
		var first_ally: CombatUnit = bm.allies[0] if not bm.allies.is_empty() else null
		var refl := create_reflection_unit(first_ally, bm.enemies.size())
		# Масштабируем ХП Отражения по мультипликатору ХП босса (Админ-панель и уровни)
		var admin_scaled: float = bm.get_admin_scaled_hp(REFLECTION_HP) if bm.has_method("get_admin_scaled_hp") else REFLECTION_HP
		var boss_ratio: float = maxf(1.0, boss.stats.max_hp / PHASE_1_HP)
		var final_refl_hp: float = maxf(admin_scaled, REFLECTION_HP * boss_ratio)
		refl.stats.max_hp = final_refl_hp
		refl.stats.hp = final_refl_hp
		refl.set_meta("base_hp_original", final_refl_hp)
		refl.action_value = 10000.0 / maxf(refl.stats.get_effective_spd(), 1.0)
		bm.enemies.append(refl)
		bm.log_message("🪞 [Дух Эмпирейцев • Доцева] Призывает «%s» (HP: %d)! Уязвимости Доцевой заблокированы. НЕ убивайте Доцеву — победите Отражение!" % [refl.display_name, int(final_refl_hp)])
		bm.action_order_changed.emit()
		bm.unit_updated.emit(boss)
		bm.unit_updated.emit(refl)
	if not bool(boss.get_meta("empyrean_warning_shown", false)):
		boss.set_meta("empyrean_warning_shown", true)
		bm.set_meta("pending_empyrean_dotseva_warning", true)

static func on_reflection_defeated(bm: BattleManager) -> void:
	if bm == null:
		return
	var boss := get_boss_unit(bm)
	if boss == null or not boss.is_alive():
		return
	if int(boss.get_meta("phase", 1)) != 1:
		return
	enter_phase_2(boss, bm)

static func enter_phase_2(boss: CombatUnit, bm: BattleManager) -> void:
	if boss == null or bm == null:
		return
	boss.set_meta("phase", 2)
	boss.set_meta("empyrean_dotseva_tgh_locked", false)
	var base_p2_hp: float = float(boss.get_meta("phase_2_hp", PHASE_2_HP))
	var p2_hp: float = bm.get_admin_scaled_hp(base_p2_hp) if bm.has_method("get_admin_scaled_hp") else base_p2_hp
	var p2_atk: float = float(boss.get_meta("phase_2_atk", 1550.0))
	var p2_def: float = float(boss.get_meta("phase_2_def", 1150.0))
	var p2_spd: float = float(boss.get_meta("phase_2_spd", 126.0))
	boss.stats.max_hp = p2_hp
	boss.stats.hp = p2_hp
	boss.stats.atk = p2_atk
	boss.stats.def = p2_def
	boss.stats.spd = p2_spd
	boss.set_meta("base_hp_original", p2_hp)
	boss.set_meta("base_atk_original", p2_atk)
	boss.set_meta("base_def_original", p2_def)
	boss.set_meta("base_spd_original", p2_spd)
	boss.statuses.toughness_broken = false
	boss.toughness = boss.max_toughness
	boss.remove_meta("exo_toughness")
	boss.remove_meta("exo_max_toughness")
	boss.remove_meta("exo_toughness_granted_this_break")

	# Накладываем реальный щит «Сияние Эмпирейцев» + 3 заряда «Небесной Печати»
	_grant_empyrean_seal(boss, bm)
	bm.log_message("✨ [ФАЗА 2 — Дух Эмпирейцев • Доцева] Отражение повержено! Уязвимости Доцевой разблокированы! Она возводит щит «Сияние Эмпирейцев» и 3 «Небесные Печати»!")
	bm.boss_phase_changed.emit(boss, 2)
	bm.unit_updated.emit(boss)
	bm.action_order_changed.emit()

static func _grant_empyrean_seal(boss: CombatUnit, bm: BattleManager) -> void:
	boss.set_meta("empyrean_seal_stacks", MAX_SEAL_STACKS)
	boss.add_shield(EMPYREAN_SHIELD_VAL, 3, "Сияние Эмпирейцев")
	if bm != null:
		bm.combat_text_spawned.emit(boss, "Щит: %d" % int(EMPYREAN_SHIELD_VAL), Color(1.0, 0.88, 0.45), "Небесная Печать x3", false)
		bm.unit_updated.emit(boss)

static func reduce_seal_stacks(boss: CombatUnit, amount: int, reason: String, bm: BattleManager, source_unit: CombatUnit = null) -> void:
	if boss == null or not boss.is_alive() or boss.id != ID:
		return
	if int(boss.get_meta("phase", 1)) < 2:
		return
	var cur: int = int(boss.get_meta("empyrean_seal_stacks", 0))
	if cur <= 0:
		return
	var nxt: int = maxi(0, cur - amount)
	boss.set_meta("empyrean_seal_stacks", nxt)
	if bm != null:
		bm.log_message("⚡ [Небесная Печать Доцевой] Снято %d ур. (%s). Осталось: %d/%d." % [cur - nxt, reason, nxt, MAX_SEAL_STACKS])
	if nxt == 0:
		# Печать разрушена -> ломаем щит, накладываем «Расколотый Свет» (+40% уязв. пробития), 12% макс. ХП чистого урона!
		boss.set_meta("shield_value", 0.0)
		boss.set_meta("shield_turns", 0)
		boss.set_meta("empyrean_shattered_light_turns", 2)
		boss.set_meta("empyrean_shattered_light_skip_tick", true)
		if bm != null:
			var shatter_dmg: float = boss.stats.max_hp * 0.12
			var dmg_src: CombatUnit = source_unit if source_unit != null else (bm.allies[0] if not bm.allies.is_empty() else null)
			bm.deal_damage(boss, shatter_dmg, dmg_src, -1, false, "True Damage")
			bm.log_message("💥 [Расколотый Свет] Все «Небесные Печати» Доцевой разрушены! Щит уничтожен, получено %d чистого урона, получаемый урон Пробития и Суперпробития +40%% на 2 хода!" % int(shatter_dmg))
			bm.combat_text_spawned.emit(boss, "РАСКОЛОТЫЙ СВЕТ!", Color(1.0, 0.72, 0.25), "+40% Пробитие", true)
			bm.unit_updated.emit(boss)
	elif bm != null:
		bm.unit_updated.emit(boss)

static func on_zero_spent(amount: int, spender: CombatUnit, bm: BattleManager) -> void:
	if bm == null or amount < 30:
		return
	var boss := get_boss_unit(bm)
	if boss != null and boss.is_alive() and int(boss.get_meta("phase", 1)) >= 2:
		reduce_seal_stacks(boss, 1, "расход %d Зеро" % amount, bm, spender)

static func on_unit_weakness_broken(target: CombatUnit, attacker: CombatUnit, bm: BattleManager, is_exo_break: bool) -> void:
	if target == null or bm == null:
		return
	if target.id == REFLECTION_ID:
		# Пробитие Отражения снимает «Зеркальную Оболочку» и разрушает его щит
		target.set_meta("reflection_shell_active", false)
		target.set_meta("shield_value", 0.0)
		target.set_meta("shield_turns", 0)
		target.set_meta("reflection_broken_vuln", true)
		bm.log_message("🪞 [Отражение] «Зеркальная Оболочка» и щит разрушены пробитием! Получаемый урон Пробития/Суперпробития повышен на +25%%!")
		bm.unit_updated.emit(target)
	elif target.id == ID and int(target.get_meta("phase", 1)) >= 2:
		var stacks_to_remove: int = MAX_SEAL_STACKS if is_exo_break else 2
		var reason: String = "пробитие Псевдостойкости" if is_exo_break else "пробитие уязвимости"
		reduce_seal_stacks(target, stacks_to_remove, reason, bm, attacker)

static func on_reflection_toughness_recovered(refl: CombatUnit, bm: BattleManager) -> void:
	if refl == null or refl.id != REFLECTION_ID or not refl.is_alive():
		return
	refl.set_meta("reflection_shell_active", true)
	refl.set_meta("reflection_broken_vuln", false)
	if bm != null:
		bm.log_message("🪞 [Отражение] Восстанавливает «Зеркальную Оболочку» (-35%% обычного урона до пробития).")
		bm.unit_updated.emit(refl)

static func _pick_target(bm: BattleManager) -> CombatUnit:
	var living: Array[CombatUnit] = []
	for a in bm.get_all_allies_and_memosprites(true):
		if a != null and a.is_alive():
			if (a.id == "danill" or a.id == "danila") and int(a.get_meta("danill_taunt_turns", 0)) > 0:
				return a
			if not bool(a.get_meta("untargetable", false)):
				living.append(a)
	if living.is_empty():
		return bm.allies[0] if not bm.allies.is_empty() else null
	return living[randi() % living.size()]

static func execute_boss_turn(boss: CombatUnit, bm: BattleManager) -> void:
	if boss == null or not boss.is_alive() or bm == null:
		return
	var phase: int = int(boss.get_meta("phase", 1))

	# Тик «Расколотого Света»
	var sl_turns: int = int(boss.get_meta("empyrean_shattered_light_turns", 0))
	if sl_turns > 0:
		if bool(boss.get_meta("empyrean_shattered_light_skip_tick", false)):
			boss.set_meta("empyrean_shattered_light_skip_tick", false)
		else:
			sl_turns -= 1
			boss.set_meta("empyrean_shattered_light_turns", sl_turns)

	if phase == 1:
		# Если Отражение каким-то образом отсутствует в 1-й фазе — переходим во 2-ю фазу
		if not has_living_reflection(bm):
			enter_phase_2(boss, bm)
			return
		var t_cnt: int = int(boss.get_meta("empyrean_turn_count", 0)) + 1
		boss.set_meta("empyrean_turn_count", t_cnt)
		if t_cnt % 2 == 1:
			# «Благословение Зеркала»: бафф команды (+35% ЭП на 2 х., +25 Зеро, +15 ЭН, хил 12%)
			for ally in bm.get_all_allies_and_memosprites(true):
				if ally != null and ally.is_alive():
					ally.set_meta("empyrean_dotseva_be_buff_turns", 2)
					ally.set_meta("empyrean_dotseva_be_buff_val", 0.35)
					bm.gain_energy_with_err(ally, 15.0)
					bm.heal_unit(ally, ally.stats.max_hp * 0.12)
					bm.unit_updated.emit(ally)
			bm.add_xaeroh(25)
			bm.log_message("✨ [Дух Эмпирейцев • Доцева — Благословение Зеркала] Команда получает +35%% ЭП (2 х.), +25 Зеро, +15 ЭН и 12%% исцеления!")
		else:
			# «Эмпирейский Резонанс»: +25% уязвимости пробития на Отражение +1 ОН +15 Зеро + очистка 1 ослабления
			var refl := get_reflection_unit(bm)
			if refl != null and refl.is_alive():
				refl.set_meta("empyrean_crack_vuln_turns", 2)
				bm.unit_updated.emit(refl)
			bm.gain_skill_point()
			bm.add_xaeroh(15)
			for ally in bm.get_all_allies_and_memosprites(true):
				if ally != null and ally.is_alive():
					ally.statuses.cleanse_one()
					bm.unit_updated.emit(ally)
			bm.log_message("🌟 [Дух Эмпирейцев • Доцева — Эмпирейский Резонанс] На Отражение наложена «Трещина Света» (+25%% урона пробития, 2 х.), команда получает +1 ОН, +15 Зеро и очищение!")
		return

	# === ФАЗА 2: «Суд Духа Эмпирейцев» ===
	var p2_t: int = int(boss.get_meta("empyrean_p2_turn_count", 0)) + 1
	boss.set_meta("empyrean_p2_turn_count", p2_t)

	# Правило боссов после тяжёлого контроля/задержки хода -> применяет сильнейшую способность!
	var forced_heavy: bool = boss.has_heavy_cc_or_delay()
	if forced_heavy:
		boss.consume_heavy_cc_or_delay()

	var is_shattered: bool = int(boss.get_meta("empyrean_shattered_light_turns", 0)) > 0
	var dmg_scale: float = 0.65 if is_shattered else 1.0

	if forced_heavy or p2_t % 4 == 0:
		# УЛЬТИМЕЙТ: «Реквием Эмпирейцев» (редкая сокрушительная АоЕ-атака + срез защиты + обновление щита/печатей)
		bm.log_message("☀👑 [УЛЬТИМЕЙТ — Дух Эмпирейцев • Доцева] Обрушивает «Реквием Эмпирейцев» (185%% СА) на всю команду%s!" % (" (ослаблено Расколотым Светом)" if is_shattered else ""))
		for ally in bm.get_all_allies_and_memosprites(true):
			if ally != null and ally.is_alive():
				var res := bm.calc_dmg(boss, ally, 1.85 * dmg_scale, 0.0, false, 0.0, 0.0, false, false, "BossUltimate")
				bm.deal_damage(ally, float(res.get("damage", 0.0)), boss, CombatConstants.Element.IMAGINARY, false, "BossUltimate")
				if ally.is_alive():
					bm.apply_def_reduction(ally, "Печать Затмения", 0.20, 2)
					bm.unit_updated.emit(ally)
		if int(boss.get_meta("empyrean_seal_stacks", 0)) <= 0 and not is_shattered:
			_grant_empyrean_seal(boss, bm)
	elif p2_t % 4 == 3:
		# «Приговор Затмения» (АоЕ + замедление)
		bm.log_message("☀🔥 [Дух Эмпирейцев • Доцева] Применяет «Приговор Затмения» по всему отряду%s!" % (" (ослаблено Расколотым Светом)" if is_shattered else ""))
		for ally in bm.get_all_allies_and_memosprites(true):
			if ally != null and ally.is_alive():
				var res := bm.calc_dmg(boss, ally, 1.45 * dmg_scale, 0.0, false, 0.0, 0.0, false, false, "BossAoE")
				bm.deal_damage(ally, float(res.get("damage", 0.0)), boss, CombatConstants.Element.IMAGINARY, false, "BossAoE")
				if ally.is_alive():
					ally.set_meta("empyrean_judgment_slow_turns", 1)
					bm.unit_updated.emit(ally)
	elif p2_t % 4 == 2:
		# «Звёздное Рассечение» (мощный одиночный удар по самой здоровой цели) + «Карающий Свет» обновление щита
		var target_hp: CombatUnit = null
		for a in bm.get_all_allies_and_memosprites(true):
			if a != null and a.is_alive() and not bool(a.get_meta("untargetable", false)):
				if target_hp == null or a.stats.hp > target_hp.stats.hp:
					target_hp = a
		if target_hp == null:
			target_hp = _pick_target(bm)
		if target_hp != null and target_hp.is_alive():
			bm.log_message("⚔✨ [Дух Эмпирейцев • Доцева] Наносит «Звёздное Рассечение» (165%% СА) по %s!" % target_hp.display_name)
			var res_s := bm.calc_dmg(boss, target_hp, 1.65 * dmg_scale, 0.0, false, 0.0, 0.0, false, false, "BossSingle")
			bm.deal_damage(target_hp, float(res_s.get("damage", 0.0)), boss, CombatConstants.Element.IMAGINARY, false, "BossSingle")
			if target_hp.is_alive():
				bm.apply_def_reduction(target_hp, "Звёздное Рассечение", 0.25, 1)
				bm.unit_updated.emit(target_hp)
		if int(boss.get_meta("empyrean_seal_stacks", 0)) <= 0:
			_grant_empyrean_seal(boss, bm)
	else:
		# «Копьё Эмпирейцев» (Взрывная атака)
		var main_t := _pick_target(bm)
		if main_t != null and main_t.is_alive():
			bm.log_message("⚡ [Дух Эмпирейцев • Доцева] Пронзает %s «Копьём Эмпирейцев»!" % main_t.display_name)
			var res_m := bm.calc_dmg(boss, main_t, 1.15 * dmg_scale, 0.0, false, 0.0, 0.0, false, false, "BossBlast")
			bm.deal_damage(main_t, float(res_m.get("damage", 0.0)), boss, CombatConstants.Element.IMAGINARY, false, "BossBlast")
			var idx := bm.allies.find(main_t)
			if idx >= 0:
				for adj_i in [idx - 1, idx + 1]:
					if adj_i >= 0 and adj_i < bm.allies.size():
						var adj := bm.allies[adj_i]
						if adj != null and adj.is_alive():
							var res_a := bm.calc_dmg(boss, adj, 0.75 * dmg_scale, 0.0, false, 0.0, 0.0, false, false, "BossBlast")
							bm.deal_damage(adj, float(res_a.get("damage", 0.0)), boss, CombatConstants.Element.IMAGINARY, false, "BossBlast")

static func execute_reflection_turn(refl: CombatUnit, bm: BattleManager) -> void:
	if refl == null or not refl.is_alive() or bm == null:
		return
	var r_t: int = int(refl.get_meta("reflection_turn_count", 0)) + 1
	refl.set_meta("reflection_turn_count", r_t)

	# Тик «Трещины Света»
	var cr_t: int = int(refl.get_meta("empyrean_crack_vuln_turns", 0))
	if cr_t > 0:
		refl.set_meta("empyrean_crack_vuln_turns", cr_t - 1)

	var forced_heavy: bool = refl.has_heavy_cc_or_delay()
	if forced_heavy:
		refl.consume_heavy_cc_or_delay()

	var shell_on: bool = bool(refl.get_meta("reflection_shell_active", false))
	var shell_mult: float = 1.25 if shell_on else 0.75

	if forced_heavy or r_t % 4 == 0:
		# УЛЬТИМЕЙТ: «Апофеоз Отражения» (редкий мощный АоЕ-удар 155% СА + задержка 15% + щит 18 000)
		bm.log_message("🪞👑 [УЛЬТИМЕЙТ — %s] Высвобождает «Апофеоз Отражения» (155%% СА по всем, задержка 15%%)!" % refl.display_name)
		for ally in bm.get_all_allies_and_memosprites(true):
			if ally != null and ally.is_alive():
				var res := bm.calc_dmg(refl, ally, 1.55 * shell_mult, 0.0, false, 0.0, 0.0, false, false, "BossUltimate")
				bm.deal_damage(ally, float(res.get("damage", 0.0)), refl, CombatConstants.Element.WIND, false, "BossUltimate")
				if ally.is_alive():
					ally.delay_action(15.0)
					bm.unit_updated.emit(ally)
		refl.add_shield(18000.0, 2, "Осколок Отражения")
		bm.action_order_changed.emit()
		bm.unit_updated.emit(refl)
	elif r_t % 4 == 3:
		# «Зеркальный Разлом» (4 отскока по 55% СА случайным союзникам)
		bm.log_message("🪞⚡ [%s] Обрушивает «Зеркальный Разлом» (4 удара по 55%% СА)!" % refl.display_name)
		for _hit in range(4):
			var rnd_t := _pick_target(bm)
			if rnd_t != null and rnd_t.is_alive():
				var res_b := bm.calc_dmg(refl, rnd_t, 0.55, 0.0, false, 0.0, 0.0, false, false, "BossBounce")
				bm.deal_damage(rnd_t, float(res_b.get("damage", 0.0)), refl, CombatConstants.Element.WIND, false, "BossBounce")
	elif r_t % 4 == 2:
		# «Осколочный Вихрь» (Взрыв + реальный щит 15 000 на себя)
		var main_t := _pick_target(bm)
		if main_t != null and main_t.is_alive():
			bm.log_message("🪞🌪 [%s] Обрушивает «Осколочный Вихрь» на %s и возводит щит!" % [refl.display_name, main_t.display_name])
			var res_m := bm.calc_dmg(refl, main_t, 0.95, 0.0, false, 0.0, 0.0, false, false, "BossBlast")
			bm.deal_damage(main_t, float(res_m.get("damage", 0.0)), refl, CombatConstants.Element.WIND, false, "BossBlast")
			var idx := bm.allies.find(main_t)
			if idx >= 0:
				for adj_i in [idx - 1, idx + 1]:
					if adj_i >= 0 and adj_i < bm.allies.size():
						var adj := bm.allies[adj_i]
						if adj != null and adj.is_alive():
							var res_a := bm.calc_dmg(refl, adj, 0.65, 0.0, false, 0.0, 0.0, false, false, "BossBlast")
							bm.deal_damage(adj, float(res_a.get("damage", 0.0)), refl, CombatConstants.Element.WIND, false, "BossBlast")
		refl.add_shield(15000.0, 2, "Осколок Отражения")
		bm.unit_updated.emit(refl)
	else:
		# «Искажённый Выпад» (Одиночный + срез защиты -15% на 2 х.)
		var main_t := _pick_target(bm)
		if main_t != null and main_t.is_alive():
			bm.log_message("🪞⚔ [%s] Наносит «Искажённый Выпад» по %s!" % [refl.display_name, main_t.display_name])
			var res := bm.calc_dmg(refl, main_t, 1.10, 0.0, false, 0.0, 0.0, false, false, "BossSingle")
			bm.deal_damage(main_t, float(res.get("damage", 0.0)), refl, CombatConstants.Element.WIND, false, "BossSingle")
			if main_t.is_alive():
				bm.apply_def_reduction(main_t, "Зеркальный скол", 0.15, 2)
				bm.unit_updated.emit(main_t)
