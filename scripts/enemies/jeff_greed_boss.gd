extends RefCounted

## Джефф • Носитель Алчности и Банда Джеффа (Красотка, Громила, 2 Солиста)
## Главные механики:
## 1) Два состояния: «Возбуждение» (опасное атакующее) и «Ласки» (полезное для команды игрока).
##    - Атака по существу в «Возбуждении» заполняет индивидуальный счётчик ударов и переводит его в «Ласки».
##    - Повторные удары в «Ласках» НЕ переводят обратно в «Возбуждение».
##    - Применив полезную способность в «Ласках», существо самостоятельно возвращается в «Возбуждение».
## 2) Общая шкала HP: все 5 участников разделяют единый запас здоровья.
## 3) Фаза 2 — «Припев»: отдельное событие на шкале действий (СКР 80).
##    - При срабатывании снимает пробитие и контроль со всей банды, переводит всех в «Возбуждение»
##      и выполняет групповую атаку «Рваные ноты».
##    - Каждое пробитие уязвимости любого члена банды задерживает «Припев» на 25%.

const ID := "jeff_greed_boss"
const BEAUTY_ID := "jeff_gang_beauty"
const BRUISER_ID := "jeff_gang_bruiser"
const SOLOIST_ID := "jeff_gang_soloist"
const CHORUS_ID := "jeff_chorus_event"

const STATE_EXCITEMENT := "excitement"
const STATE_CARESS := "caress"

const GANG_IDS := [ID, BEAUTY_ID, BRUISER_ID, SOLOIST_ID]

const DEFAULT_P1_HP := 1248000.0
const DEFAULT_P2_HP := 1568000.0


static func is_gang_member(unit: CombatUnit) -> bool:
	if unit == null:
		return false
	return unit.id in GANG_IDS or bool(unit.get_meta("jeff_shared_hp_member", false))


static func get_state(unit: CombatUnit) -> String:
	if unit == null:
		return STATE_EXCITEMENT
	return String(unit.get_meta("jeff_state", STATE_EXCITEMENT))


static func is_in_caress(unit: CombatUnit) -> bool:
	return get_state(unit) == STATE_CARESS


static func is_in_excitement(unit: CombatUnit) -> bool:
	return get_state(unit) == STATE_EXCITEMENT


static func get_effective_hits_to_flip(unit: CombatUnit) -> int:
	if unit == null:
		return 1
	var base_req: int = maxi(1, int(unit.get_meta("jeff_hits_to_flip", 1)))
	if int(unit.get_meta("jeff_backstage_fun_turns", 0)) > 0:
		base_req += 1
	return base_req


static func create_unit(slot_idx: int = 2) -> CombatUnit:
	var unit := CombatUnit.new()
	unit.setup_from_template({
		"id": ID,
		"name": "Джефф • Носитель Алчности",
		"element": CombatConstants.Element.FIRE,
		"path": CombatConstants.Path.ERUDITION,
		"is_ally": false,
		"is_elite": true,
		"stats": {
			"hp": DEFAULT_P1_HP,
			"atk": 2035.0,
			"def": 1425.0,
			"spd": 132.0,
			"crit_rate": 0.10,
			"crit_dmg": 0.60,
			"effect_hit_rate": 0.32,
			"effect_res": 0.30,
		},
		"toughness": 300.0,
		"weaknesses": [
			CombatConstants.Element.IMAGINARY,
			CombatConstants.Element.LIGHTNING,
			CombatConstants.Element.PHYSICAL,
		],
	})
	unit.slot_index = slot_idx
	unit.set_meta("is_boss", true)
	unit.set_meta("phase", 1)
	unit.set_meta("max_phases", 2)
	unit.set_meta("has_phase_2", true)
	unit.set_meta("phase_2_hp", DEFAULT_P2_HP)
	unit.set_meta("cannot_be_executed", true)
	unit.set_meta("jeff_shared_hp_member", true)
	unit.set_meta("jeff_state", STATE_EXCITEMENT)
	unit.set_meta("jeff_hits_to_flip", 1)
	unit.set_meta("jeff_cur_hits", 0)
	unit.set_meta("jeff_caress_rot", 0)
	unit.set_meta("jeff_excite_rot", 0)
	unit.set_meta("jeff_group_frenzy_stacks", 0)
	return unit


static func create_beauty_unit(shared_max_hp: float = DEFAULT_P1_HP, base_atk: float = 1672.0) -> CombatUnit:
	var unit := CombatUnit.new()
	unit.setup_from_template({
		"id": BEAUTY_ID,
		"name": "Красотка (Банда Джеффа)",
		"element": CombatConstants.Element.IMAGINARY,
		"path": CombatConstants.Path.HARMONY,
		"is_ally": false,
		"is_elite": false,
		"stats": {
			"hp": shared_max_hp,
			"atk": base_atk,
			"def": 1350.0,
			"spd": 124.0,
			"crit_rate": 0.05,
			"crit_dmg": 0.50,
			"effect_hit_rate": 0.25,
			"effect_res": 0.20,
		},
		"toughness": 60.0,
		"weaknesses": [
			CombatConstants.Element.IMAGINARY,
			CombatConstants.Element.LIGHTNING,
			CombatConstants.Element.PHYSICAL,
		],
	})
	unit.set_meta("cannot_be_executed", true)
	unit.set_meta("jeff_shared_hp_member", true)
	unit.set_meta("jeff_state", STATE_EXCITEMENT)
	unit.set_meta("jeff_hits_to_flip", 1)
	unit.set_meta("jeff_cur_hits", 0)
	return unit


static func create_bruiser_unit(shared_max_hp: float = DEFAULT_P1_HP, base_atk: float = 1804.0) -> CombatUnit:
	var unit := CombatUnit.new()
	unit.setup_from_template({
		"id": BRUISER_ID,
		"name": "Громила (Банда Джеффа)",
		"element": CombatConstants.Element.PHYSICAL,
		"path": CombatConstants.Path.DESTRUCTION,
		"is_ally": false,
		"is_elite": false,
		"stats": {
			"hp": shared_max_hp,
			"atk": base_atk,
			"def": 1380.0,
			"spd": 114.0,
			"crit_rate": 0.08,
			"crit_dmg": 0.50,
			"effect_hit_rate": 0.25,
			"effect_res": 0.22,
		},
		"toughness": 60.0,
		"weaknesses": [
			CombatConstants.Element.IMAGINARY,
			CombatConstants.Element.LIGHTNING,
			CombatConstants.Element.PHYSICAL,
		],
	})
	unit.set_meta("cannot_be_executed", true)
	unit.set_meta("jeff_shared_hp_member", true)
	unit.set_meta("jeff_state", STATE_EXCITEMENT)
	# Важная тонкость: у Громилы требуется 2 попадания для перевода в Ласки,
	# но при переходе он дополнительно снижает стойкость Джеффа!
	unit.set_meta("jeff_hits_to_flip", 2)
	unit.set_meta("jeff_cur_hits", 0)
	return unit


static func create_soloist_unit(shared_max_hp: float = DEFAULT_P1_HP, base_atk: float = 1716.0, index_tag: int = 1) -> CombatUnit:
	var unit := CombatUnit.new()
	unit.setup_from_template({
		"id": SOLOIST_ID,
		"name": "Солист (Банда Джеффа)",
		"element": CombatConstants.Element.QUANTUM,
		"path": CombatConstants.Path.ERUDITION,
		"is_ally": false,
		"is_elite": false,
		"stats": {
			"hp": shared_max_hp,
			"atk": base_atk,
			"def": 1335.0,
			"spd": 120.0 if index_tag == 1 else 117.0,
			"crit_rate": 0.05,
			"crit_dmg": 0.50,
			"effect_hit_rate": 0.26,
			"effect_res": 0.20,
		},
		"toughness": 60.0,
		"weaknesses": [
			CombatConstants.Element.IMAGINARY,
			CombatConstants.Element.LIGHTNING,
			CombatConstants.Element.PHYSICAL,
		],
	})
	unit.set_meta("cannot_be_executed", true)
	unit.set_meta("jeff_shared_hp_member", true)
	unit.set_meta("jeff_state", STATE_EXCITEMENT)
	unit.set_meta("jeff_hits_to_flip", 1)
	unit.set_meta("jeff_cur_hits", 0)
	unit.set_meta("jeff_soloist_idx", index_tag)
	return unit


static func create_chorus_event_unit() -> CombatUnit:
	var unit := CombatUnit.new()
	unit.setup_from_template({
		"id": CHORUS_ID,
		"name": "🎵 Припев",
		"element": CombatConstants.Element.FIRE,
		"path": CombatConstants.Path.HARMONY,
		"is_ally": false,
		"is_elite": false,
		"stats": {
			"hp": 1.0,
			"atk": 100.0,
			"def": 9999.0,
			"spd": 80.0,
		},
		"toughness": 0.0,
		"weaknesses": [],
	})
	unit.recalculate_action_value()
	return unit


static func build_full_gang_formation(jeff_boss: CombatUnit) -> Array[CombatUnit]:
	if jeff_boss == null:
		jeff_boss = create_unit()
	var hp_pool: float = jeff_boss.stats.max_hp
	var minion_atk: float = maxf(250.0, jeff_boss.stats.atk * 0.85)

	var sol_left := create_soloist_unit(hp_pool, minion_atk, 1)
	var beauty := create_beauty_unit(hp_pool, minion_atk * 0.96)
	var bruiser := create_bruiser_unit(hp_pool, minion_atk * 1.04)
	var sol_right := create_soloist_unit(hp_pool, minion_atk, 2)

	var squad: Array[CombatUnit] = [sol_left, beauty, jeff_boss, bruiser, sol_right]
	for i in range(squad.size()):
		squad[i].slot_index = i
		squad[i].stats.def = jeff_boss.stats.def
		squad[i].stats.max_hp = hp_pool
		squad[i].stats.hp = jeff_boss.stats.hp
		squad[i].set_meta("jeff_shared_hp_member", true)
	return squad


static func sync_broken_spirit(active: bool, bm: BattleManager) -> void:
	if bm == null:
		return
	for e in bm.enemies:
		if e == null or not is_gang_member(e):
			continue
		e.set_meta("katarina_broken_spirit", active)
		if not active and e.has_meta("katarina_recorded_broken_spirit_dmg"):
			e.set_meta("katarina_recorded_broken_spirit_dmg", 0.0)
		bm.unit_updated.emit(e)


static func get_and_clear_gang_recorded_bs_dmg(bm: BattleManager) -> float:
	if bm == null:
		return 0.0
	var total: float = 0.0
	for e in bm.enemies:
		if e == null or not is_gang_member(e):
			continue
		total += float(e.get_meta("katarina_recorded_broken_spirit_dmg", 0.0))
		if e.has_meta("katarina_recorded_broken_spirit_dmg"):
			e.set_meta("katarina_recorded_broken_spirit_dmg", 0.0)
	return total


static func sync_shared_hp_from(source: CombatUnit, bm: BattleManager) -> bool:
	if source == null or bm == null or not is_gang_member(source):
		return false
	if bool(source.get_meta("pending_phase_transition", false)):
		return false
	var new_hp: float = maxf(0.0, source.stats.hp)
	var new_max: float = maxf(1.0, source.stats.max_hp)
	var boss_ref := get_jeff_boss(bm)
	var boss_can_p2: bool = (boss_ref != null and bm.can_unit_phase_transition(boss_ref))

	for e in bm.enemies:
		if e == null or not is_gang_member(e):
			continue
		e.stats.max_hp = new_max
		e.stats.hp = new_hp
		if new_hp <= 0.0 and boss_can_p2:
			e.set_meta("pending_phase_transition", true)
		bm.unit_updated.emit(e)

	if new_hp <= 0.0 and boss_ref != null and boss_can_p2:
		if bm._attack_action_depth > 0:
			boss_ref.set_meta("pending_phase_transition", true)
			if not (boss_ref in bm._pending_phase_bosses):
				bm._pending_phase_bosses.append(boss_ref)
		else:
			bm._execute_boss_phase_transition(boss_ref)
		return true
	return false


static func get_jeff_boss(bm: BattleManager) -> CombatUnit:
	if bm == null:
		return null
	for e in bm.enemies:
		if e != null and e.id == ID:
			return e
	return null


static func get_gang_members(bm: BattleManager, only_alive: bool = true) -> Array[CombatUnit]:
	var res: Array[CombatUnit] = []
	if bm == null:
		return res
	for e in bm.enemies:
		if e != null and is_gang_member(e):
			if not only_alive or e.is_alive() or bool(e.get_meta("pending_phase_transition", false)):
				res.append(e)
	return res


static func set_unit_state(unit: CombatUnit, new_state: String, bm: BattleManager, reason: String = "") -> void:
	if unit == null:
		return
	var prev: String = get_state(unit)
	unit.set_meta("jeff_state", new_state)
	unit.set_meta("jeff_cur_hits", 0)
	if bm != null:
		if prev != new_state and not reason.is_empty():
			var icon := "💝" if new_state == STATE_CARESS else "🔥"
			var st_ru := "ЛАСКИ" if new_state == STATE_CARESS else "ВОЗБУЖДЕНИЕ"
			bm.log_message("%s %s переходит в состояние «%s» (%s)!" % [icon, unit.display_name, st_ru, reason])
		bm.unit_updated.emit(unit)


static func on_gang_member_attacked(target: CombatUnit, attacker: CombatUnit, bm: BattleManager) -> void:
	if target == null or bm == null or not is_gang_member(target):
		return
	if not target.is_alive():
		return
	if attacker != null and not attacker.is_ally:
		return
	# В состоянии Ласки повторные атаки НЕ вызывают обратного переключения в Возбуждение!
	if is_in_caress(target):
		return

	if bool(target.get_meta("jeff_hit_credited_action", false)):
		return
	target.set_meta("jeff_hit_credited_action", true)

	var cur_hits: int = int(target.get_meta("jeff_cur_hits", 0)) + 1
	var req_hits: int = get_effective_hits_to_flip(target)
	if cur_hits >= req_hits:
		_flip_to_caress_from_hits(target, bm)
	else:
		target.set_meta("jeff_cur_hits", cur_hits)
		bm.log_message("🎯 %s: удар в «Возбуждении» (%d/%d до перехода в «Ласки»)." % [target.display_name, cur_hits, req_hits])
		bm.unit_updated.emit(target)


static func clear_action_hit_credits(bm: BattleManager) -> void:
	if bm == null:
		return
	for e in bm.enemies:
		if e != null and e.has_meta("jeff_hit_credited_action"):
			e.remove_meta("jeff_hit_credited_action")


static func _flip_to_caress_from_hits(target: CombatUnit, bm: BattleManager) -> void:
	set_unit_state(target, STATE_CARESS, bm, "получена атака")

	# Тонкость Громилы: при переходе в Ласки дополнительно снижает стойкость главного босса Джеффа на 15!
	if target.id == BRUISER_ID:
		var boss_ref := get_jeff_boss(bm)
		if boss_ref != null and boss_ref.is_alive() and not boss_ref.statuses.toughness_broken and boss_ref.toughness > 0.0:
			var before_t: float = boss_ref.toughness
			boss_ref.toughness = maxf(0.0, boss_ref.toughness - 15.0)
			boss_ref.set_meta("jeff_card_popup", "🔨 -15 СТОЙКОСТИ!")
			bm.log_message("🔨 Переход Громилы в «Ласки» пошатнул Джеффа: стойкость босса -%d!" % int(round(before_t - boss_ref.toughness)))
			if boss_ref.toughness <= 0.0 and bm._last_attacker != null:
				ToughnessSystem._trigger_break(bm._last_attacker, boss_ref, bm)
			bm.unit_updated.emit(boss_ref)

	# Пассивная способность 3 Джеффа (во 2-й фазе): при переходе самого Джеффа в Ласки повышает СА всех союзников игрока
	if target.id == ID and int(target.get_meta("phase", 1)) >= 2:
		for ally in bm.get_all_allies_and_memosprites(true):
			if ally != null and ally.is_alive():
				var cur_st: int = mini(2, int(ally.get_meta("jeff_caress_atk_stacks", 0)) + 1)
				ally.set_meta("jeff_caress_atk_stacks", cur_st)
				ally.set_meta("jeff_caress_atk_turns", maxi(1, int(ally.get_meta("jeff_caress_atk_turns", 0))))
				bm.unit_updated.emit(ally)
		bm.log_message("💝 Пассив Джеффа (Фаза 2): переход босса в «Ласки» воодушевил команду (+20%% СА)!")


static func on_gang_member_toughness_broken(target: CombatUnit, bm: BattleManager) -> void:
	if target == null or bm == null or not is_gang_member(target):
		return
	if is_in_excitement(target):
		set_unit_state(target, STATE_CARESS, bm, "пробитие уязвимости")

	if bm.jeff_chorus_unit != null and int(get_jeff_boss_phase(bm)) >= 2:
		bm.jeff_chorus_unit.delay_action(25.0)
		bm.set_meta("jeff_vfx_chorus_delayed", true)
		bm.log_message("🎵⏳ Пробитие уязвимости %s задерживает «Припев» на 25%%!" % target.display_name)
		bm.action_order_changed.emit()


static func get_jeff_boss_phase(bm: BattleManager) -> int:
	var b := get_jeff_boss(bm)
	if b == null:
		return 1
	return int(b.get_meta("phase", 1))


static func get_gang_bonus_dmg_mult(attacker: CombatUnit, bm: BattleManager) -> float:
	if attacker == null or not is_gang_member(attacker):
		return 1.0
	var mult := 1.0
	if int(attacker.get_meta("jeff_backstage_fun_turns", 0)) > 0:
		mult += 0.25
	var boss_ref := get_jeff_boss(bm)
	if boss_ref != null:
		var frenzy_st: int = int(boss_ref.get_meta("jeff_group_frenzy_stacks", 0))
		if frenzy_st > 0:
			mult += 0.10 * float(frenzy_st)
	return mult


static func _cleanse_unit_cc(g: CombatUnit) -> void:
	if g == null:
		return
	g.statuses.skip_next_turn = false
	g.statuses.skip_next_turn_source = ""
	g.statuses.imaginary_chains_turns = 0
	g.statuses.imaginary_spd_debuff_turns = 0
	g.statuses.entanglement_stacks = 0
	if g.has_meta("sara_heart_in_mouth"):
		g.remove_meta("sara_heart_in_mouth")
	if g.has_meta("charmed_by_naama"):
		g.remove_meta("charmed_by_naama")


static func _try_apply_jeff_burn(source: CombatUnit, target: CombatUnit, base_chance: float, bm: BattleManager) -> void:
	if source == null or target == null or not target.is_alive():
		return
	var eff_chance: float = clampf(base_chance * (1.0 + source.stats.effect_hit_rate) * (1.0 - target.stats.effect_res), 0.15, 1.0)
	if randf() <= eff_chance:
		var cur_stacks: int = int(target.get_meta("jeff_burn_stacks", 0))
		var new_stacks: int = mini(3, cur_stacks + 1)
		target.set_meta("jeff_burn_stacks", new_stacks)
		target.set_meta("jeff_burn_turns", 3)
		target.set_meta("jeff_burn_atk", source.stats.atk)
		bm.log_message("🔥 %s получает статус «Горение» (%d/3 стака, 50%% СА на 3 хода)!" % [target.display_name, new_stacks])
		bm.unit_updated.emit(target)


static func _try_apply_jeff_slow(source: CombatUnit, target: CombatUnit, base_chance: float, bm: BattleManager) -> void:
	if source == null or target == null or not target.is_alive():
		return
	var eff_chance: float = clampf(base_chance * (1.0 + source.stats.effect_hit_rate) * (1.0 - target.stats.effect_res), 0.12, 1.0)
	if randf() <= eff_chance:
		if int(target.get_meta("jeff_slow_turns", 0)) <= 0:
			target.add_speed_modifier(-0.20, 0.0)
			target.set_meta("jeff_slow_active", true)
		target.set_meta("jeff_slow_turns", 2)
		bm.log_message("🐌 [Талант] %s замедлен на 20%% на 2 хода!" % target.display_name)
		bm.action_order_changed.emit()
		bm.unit_updated.emit(target)


static func tick_ally_turn_start(ally: CombatUnit, bm: BattleManager) -> void:
	if ally == null or bm == null or not ally.is_alive():
		return
	var burn_t: int = int(ally.get_meta("jeff_burn_turns", 0))
	var burn_st: int = int(ally.get_meta("jeff_burn_stacks", 0))
	if burn_t > 0 and burn_st > 0:
		var src_atk: float = maxf(200.0, float(ally.get_meta("jeff_burn_atk", 1500.0)))
		var boss_ref := get_jeff_boss(bm)
		var dot_dmg: float = src_atk * 0.50 * float(burn_st)
		if boss_ref != null:
			var res_dot := bm.calc_dmg(boss_ref, ally, 0.50 * float(burn_st), 0.0, false, 0.0, 0.0, true)
			dot_dmg = float(res_dot.get("damage", dot_dmg))
		bm.log_message("🔥 «Горение» (%d ст.) обжигает %s на %d огненного урона!" % [burn_st, ally.display_name, int(round(dot_dmg))])
		bm.deal_damage(ally, dot_dmg, boss_ref, CombatConstants.Element.FIRE, false, "DoT")
		burn_t -= 1
		if burn_t <= 0:
			ally.remove_meta("jeff_burn_turns")
			ally.remove_meta("jeff_burn_stacks")
			ally.remove_meta("jeff_burn_atk")
		else:
			ally.set_meta("jeff_burn_turns", burn_t)
		bm.unit_updated.emit(ally)


static func tick_ally_turn_end(ally: CombatUnit, bm: BattleManager) -> void:
	if ally == null:
		return
	var changed := false
	if int(ally.get_meta("jeff_slow_turns", 0)) > 0:
		var st: int = int(ally.get_meta("jeff_slow_turns", 0)) - 1
		if st <= 0:
			ally.remove_meta("jeff_slow_turns")
			if bool(ally.get_meta("jeff_slow_active", false)):
				ally.remove_speed_modifier(-0.20, 0.0)
				ally.remove_meta("jeff_slow_active")
				if bm != null:
					bm.action_order_changed.emit()
		else:
			ally.set_meta("jeff_slow_turns", st)
		changed = true

	if int(ally.get_meta("jeff_caress_atk_turns", 0)) > 0:
		var at: int = int(ally.get_meta("jeff_caress_atk_turns", 0)) - 1
		if at <= 0:
			ally.remove_meta("jeff_caress_atk_turns")
			ally.remove_meta("jeff_caress_atk_stacks")
		else:
			ally.set_meta("jeff_caress_atk_turns", at)
		changed = true

	if changed and bm != null:
		bm.unit_updated.emit(ally)


static func _tick_gang_self_buffs(enemy: CombatUnit, bm: BattleManager) -> void:
	if enemy == null:
		return
	if int(enemy.get_meta("jeff_backstage_fun_turns", 0)) > 0:
		var rem: int = int(enemy.get_meta("jeff_backstage_fun_turns", 0)) - 1
		if rem <= 0:
			enemy.remove_meta("jeff_backstage_fun_turns")
		else:
			enemy.set_meta("jeff_backstage_fun_turns", rem)
		if bm != null:
			bm.unit_updated.emit(enemy)


# ==============================================================================
# ХОД ГЛАВНОГО БОССА: ДЖЕФФ • НОСИТЕЛЬ АЛЧНОСТИ
# ==============================================================================

static func execute_turn(enemy: CombatUnit, _allies: Array, bm: BattleManager) -> void:
	if enemy == null or bm == null or not enemy.is_alive():
		return

	# Правило AGENTS.md §9: после длительного контроля / многочисленных задержек хода босс врывается в Возбуждение и применяет сильнейшее умение!
	if enemy.has_heavy_cc_or_delay():
		enemy.consume_heavy_cc_or_delay()
		set_unit_state(enemy, STATE_EXCITEMENT, bm, "ярость после контроля")
		_jeff_skill_1_aoe_fire(enemy, bm)
		_tick_gang_self_buffs(enemy, bm)
		return

	if is_in_caress(enemy):
		var rot: int = int(enemy.get_meta("jeff_caress_rot", 0))
		enemy.set_meta("jeff_caress_rot", rot + 1)
		if rot % 2 == 0:
			_jeff_skill_4_caress_atk_buff(enemy, bm)
			set_unit_state(enemy, STATE_EXCITEMENT, bm, "завершение Ласок")
		else:
			_jeff_skill_2_backstage_fun(enemy, bm)
		_tick_gang_self_buffs(enemy, bm)
		return

	var erot: int = int(enemy.get_meta("jeff_excite_rot", 0))
	enemy.set_meta("jeff_excite_rot", erot + 1)
	if erot % 2 == 0:
		_jeff_skill_3_blast_fire(enemy, bm)
	else:
		_jeff_skill_1_aoe_fire(enemy, bm)
	_tick_gang_self_buffs(enemy, bm)


static func _jeff_skill_1_aoe_fire(enemy: CombatUnit, bm: BattleManager) -> void:
	var targets := bm.get_all_allies_and_memosprites(true)
	if targets.is_empty():
		return
	var dmg_boost := get_gang_bonus_dmg_mult(enemy, bm)
	bm.log_message("🔥🎭 %s [Возбуждение] применяет «Пламя ненасытной сцены»: 200%% огненного урона всем целям, +20 ЭН поражённым, шанс Горения и Замедления!" % enemy.display_name)
	for t in targets:
		if t == null or not t.is_alive():
			continue
		var res := bm.calc_dmg(enemy, t, 2.00 * dmg_boost)
		bm.deal_damage(t, float(res.get("damage", 0.0)), enemy, CombatConstants.Element.FIRE, bool(res.get("crit", false)))
		if t.is_alive():
			t.gain_energy(20.0)
			_try_apply_jeff_burn(enemy, t, 0.85, bm)
			_try_apply_jeff_slow(enemy, t, 0.50, bm)
			bm.unit_updated.emit(t)

	if int(enemy.get_meta("phase", 1)) >= 2:
		var fst: int = mini(4, int(enemy.get_meta("jeff_group_frenzy_stacks", 0)) + 1)
		enemy.set_meta("jeff_group_frenzy_stacks", fst)
		bm.log_message("📈 Накал шоу растёт: наносимый Бандой Джеффа урон увеличен (+%d%%)!" % (fst * 10))
		bm.unit_updated.emit(enemy)


static func _jeff_skill_3_blast_fire(enemy: CombatUnit, bm: BattleManager) -> void:
	var valid := bm.get_valid_targets_for_enemy(enemy)
	if valid.is_empty():
		valid = bm.get_living_allies()
	if valid.is_empty():
		return
	var main_t: CombatUnit = bm.pick_target_from_valid(valid)
	var adj_list: Array[CombatUnit] = bm.get_adjacent_allies(main_t)
	var dmg_boost := get_gang_bonus_dmg_mult(enemy, bm)

	bm.log_message("🔥💥 %s [Возбуждение] применяет «Жгучий антракт» по %s (180%% СА) и соседям (150%% СА), +10 ЭН!" % [enemy.display_name, main_t.display_name])
	var main_res := bm.calc_dmg(enemy, main_t, 1.80 * dmg_boost)
	bm.deal_damage(main_t, float(main_res.get("damage", 0.0)), enemy, CombatConstants.Element.FIRE, bool(main_res.get("crit", false)))
	if main_t.is_alive():
		main_t.gain_energy(10.0)
		_try_apply_jeff_burn(enemy, main_t, 0.80, bm)
		_try_apply_jeff_slow(enemy, main_t, 0.50, bm)
		bm.unit_updated.emit(main_t)

	for adj in adj_list:
		if adj != null and adj.is_alive():
			var adj_res := bm.calc_dmg(enemy, adj, 1.50 * dmg_boost)
			bm.deal_damage(adj, float(adj_res.get("damage", 0.0)), enemy, CombatConstants.Element.FIRE, bool(adj_res.get("crit", false)))
			if adj.is_alive():
				adj.gain_energy(10.0)
				_try_apply_jeff_burn(enemy, adj, 0.75, bm)
				_try_apply_jeff_slow(enemy, adj, 0.50, bm)
				bm.unit_updated.emit(adj)


static func _jeff_skill_4_caress_atk_buff(enemy: CombatUnit, bm: BattleManager) -> void:
	bm.set_meta("jeff_vfx_banner", "💝 ЩЕДРЫЙ ГОНОРАР: СИЛА АТАКИ ВАШЕГО ОТРЯДА +20% И +10 ЭН!")
	bm.log_message("💝✨ %s [Ласки] применяет «Щедрый гонорар»: повышает СА всех союзников отряда на +20%% на 2 хода (до 2 стаков) и восстанавливает +10 ЭН!" % enemy.display_name)
	for ally in bm.get_all_allies_and_memosprites(true):
		if ally != null and ally.is_alive():
			var cur_st: int = mini(2, int(ally.get_meta("jeff_caress_atk_stacks", 0)) + 1)
			ally.set_meta("jeff_caress_atk_stacks", cur_st)
			ally.set_meta("jeff_caress_atk_turns", 2)
			ally.gain_energy(10.0)
			bm.unit_updated.emit(ally)


static func _jeff_skill_2_backstage_fun(enemy: CombatUnit, bm: BattleManager) -> void:
	bm.set_meta("jeff_vfx_banner", "🎭 ВЕСЕЛЬЕ ЗА КУЛИСАМИ: ВОЗВРАТ В ВОЗБУЖДЕНИЕ (+25% УРОНА, +1 УДАР ДО ЛАСОК)!")
	for ally in bm.get_all_allies_and_memosprites(true):
		if ally != null and ally.is_alive():
			ally.gain_energy(5.0)
			bm.unit_updated.emit(ally)

	var candidates: Array[CombatUnit] = []
	var caress_candidates: Array[CombatUnit] = []
	for g in get_gang_members(bm, true):
		if g != enemy:
			candidates.append(g)
			if is_in_caress(g):
				caress_candidates.append(g)

	var picked: CombatUnit = null
	if not caress_candidates.is_empty():
		picked = caress_candidates.pick_random()
	elif not candidates.is_empty():
		picked = candidates.pick_random()

	set_unit_state(enemy, STATE_EXCITEMENT, bm, "Веселье за кулисами")
	enemy.set_meta("jeff_backstage_fun_turns", 2)
	bm.unit_updated.emit(enemy)

	if picked != null:
		set_unit_state(picked, STATE_EXCITEMENT, bm, "Веселье за кулисами")
		picked.set_meta("jeff_backstage_fun_turns", 2)
		bm.unit_updated.emit(picked)
		bm.log_message("🎭🔥 %s [Ласки -> Возбуждение] активирует «Веселье за кулисами» на себя и %s (+25%% урона, +1 удар до переключения; отряду +5 ЭН)!" % [enemy.display_name, picked.display_name])
	else:
		bm.log_message("🎭🔥 %s [Ласки -> Возбуждение] активирует «Веселье за кулисами» (+25%% урона; отряду +5 ЭН)!" % enemy.display_name)


# ==============================================================================
# ХОДЫ БАНДЫ ДЖЕФФА: КРАСОТКА, ГРОМИЛА, СОЛИСТ
# ==============================================================================

static func execute_beauty_turn(enemy: CombatUnit, _allies: Array, bm: BattleManager) -> void:
	if enemy == null or bm == null or not enemy.is_alive():
		return
	if is_in_caress(enemy):
		bm.log_message("💝💃 %s [Ласки] применяет «Приглашение на танец»: продвигает действия всех ваших союзников на 50%%!" % enemy.display_name)
		for ally in bm.get_all_allies_and_memosprites(true):
			if ally != null and ally.is_alive():
				ally.advance_action(50.0)
				bm.unit_updated.emit(ally)
		bm.action_order_changed.emit()
		set_unit_state(enemy, STATE_EXCITEMENT, bm, "завершение Ласок")
	else:
		bm.log_message("🔥💃 %s [Возбуждение] применяет «Ритм кулис»: продвигает действия всей Банды Джеффа на 50%%!" % enemy.display_name)
		for g in get_gang_members(bm, true):
			if g != null and g != enemy and g.is_alive():
				g.advance_action(50.0)
				bm.unit_updated.emit(g)
		bm.action_order_changed.emit()
	_tick_gang_self_buffs(enemy, bm)


static func execute_bruiser_turn(enemy: CombatUnit, _allies: Array, bm: BattleManager) -> void:
	if enemy == null or bm == null or not enemy.is_alive():
		return
	if is_in_caress(enemy):
		bm.log_message("💝💪 %s [Ласки] применяет «Контрабандный запас»: восстанавливает команде +2 очка навыков!" % enemy.display_name)
		bm.gain_skill_point()
		bm.gain_skill_point()
		set_unit_state(enemy, STATE_EXCITEMENT, bm, "завершение Ласок")
	else:
		var before_sp: int = bm.skill_points
		bm.skill_points = maxi(0, bm.skill_points - 2)
		var drained: int = before_sp - bm.skill_points
		bm.skill_points_changed.emit(bm.skill_points)

		var valid := bm.get_valid_targets_for_enemy(enemy)
		if valid.is_empty():
			valid = bm.get_living_allies()
		if not valid.is_empty():
			var t: CombatUnit = bm.pick_target_from_valid(valid)
			var dmg_boost := get_gang_bonus_dmg_mult(enemy, bm)
			bm.log_message("🔥👊 %s [Возбуждение] применяет «Рэкет зала»: отнимает %d ОН и наносит физический удар по %s!" % [enemy.display_name, drained, t.display_name])
			var res := bm.calc_dmg(enemy, t, 1.15 * dmg_boost)
			bm.deal_damage(t, float(res.get("damage", 0.0)), enemy, CombatConstants.Element.PHYSICAL, bool(res.get("crit", false)))
		else:
			bm.log_message("🔥👊 %s [Возбуждение] отнимает %d очков навыков у команды!" % [enemy.display_name, drained])
	_tick_gang_self_buffs(enemy, bm)


static func execute_soloist_turn(enemy: CombatUnit, _allies: Array, bm: BattleManager) -> void:
	if enemy == null or bm == null or not enemy.is_alive():
		return
	if is_in_caress(enemy):
		var best_ally: CombatUnit = null
		var best_missing: float = -1.0
		for a in bm.get_living_allies():
			if a == null or not a.is_alive():
				continue
			var miss: float = maxf(0.0, a.max_energy - a.energy)
			if miss > best_missing:
				best_missing = miss
				best_ally = a
		if best_ally != null:
			best_ally.gain_energy(60.0)
			bm.unit_updated.emit(best_ally)
			bm.log_message("💝🎷 %s [Ласки] применяет «Соло вдохновения»: восстанавливает +60 ед. энергии для %s!" % [enemy.display_name, best_ally.display_name])
		set_unit_state(enemy, STATE_EXCITEMENT, bm, "завершение Ласок")
	else:
		var targets := bm.get_all_allies_and_memosprites(true)
		var dmg_boost := get_gang_bonus_dmg_mult(enemy, bm)
		bm.log_message("🔥🎷 %s [Возбуждение] применяет «Диссонанс купола»: квантовый урон всем целям и -40 ед. энергии!" % enemy.display_name)
		for t in targets:
			if t == null or not t.is_alive():
				continue
			var res := bm.calc_dmg(enemy, t, 0.90 * dmg_boost)
			bm.deal_damage(t, float(res.get("damage", 0.0)), enemy, CombatConstants.Element.QUANTUM, bool(res.get("crit", false)))
			if t.is_alive() and not (t is Memosprite):
				t.energy = maxf(0.0, t.energy - 40.0)
				bm.unit_updated.emit(t)
	_tick_gang_self_buffs(enemy, bm)


# ==============================================================================
# ФАЗА 2 И СОБЫТИЕ ШКАЛЫ ДЕЙСТВИЙ «ПРИПЕВ» («РВАНЫЕ НОТЫ»)
# ==============================================================================

static func start_phase_2(boss: CombatUnit, bm: BattleManager) -> void:
	if boss == null or bm == null:
		return
	var raw_p2_hp: float = float(boss.get_meta("phase_2_hp", DEFAULT_P2_HP))
	var p2_hp: float = bm.get_admin_scaled_hp(raw_p2_hp) if bm.has_method("get_admin_scaled_hp") else raw_p2_hp
	boss.set_meta("phase", 2)
	boss.set_meta("pending_phase_transition", false)
	boss.set_meta("jeff_hits_to_flip", 2)

	for g in get_gang_members(bm, false):
		if g == null:
			continue
		g.set_meta("pending_phase_transition", false)
		g.set_meta("katarina_broken_spirit", false)
		if g.has_meta("katarina_recorded_broken_spirit_dmg"):
			g.set_meta("katarina_recorded_broken_spirit_dmg", 0.0)
		g.stats.max_hp = p2_hp
		g.stats.hp = p2_hp
		g.set_meta("base_hp_original", p2_hp)
		g.toughness = g.max_toughness
		g.statuses.clear_break_phase()
		_cleanse_unit_cc(g)
		set_unit_state(g, STATE_EXCITEMENT, bm, "")
		bm.unit_updated.emit(g)

	if bm.jeff_chorus_unit == null:
		bm.jeff_chorus_unit = create_chorus_event_unit()
	else:
		bm.jeff_chorus_unit.reset_action_value()

	bm.log_message("🎭🎶 ВТОРАЯ ФАЗА: «ВЫПУСКНОЙ УЖИН»! На шкале действий появляется событие «🎵 Припев» (пробивайте уязвимость Банды Джеффа, чтобы задержать «Рваные ноты»)!")
	bm.action_order_changed.emit()


static func execute_chorus_turn(chorus_unit: CombatUnit, bm: BattleManager) -> void:
	if chorus_unit == null or bm == null:
		return
	var boss_ref := get_jeff_boss(bm)
	if boss_ref == null or not boss_ref.is_alive():
		return

	bm.log_message("🎵💥 ВЫПУСКНОЙ УЖИН — «ПРИПЕВ» ДОСТИГ НУЛЯ! С Банды Джеффа сняты пробитие и контроль, все участники переходят в «Возбуждение» и обрушивают «Рваные ноты»!")

	# 1. Снимаем пробитие уязвимости, 2. Снимаем эффекты контроля, 3. Всех переводим в Возбуждение
	for g in get_gang_members(bm, true):
		if g == null or not g.is_alive():
			continue
		g.statuses.clear_break_phase()
		g.toughness = g.max_toughness
		_cleanse_unit_cc(g)
		if g.has_meta("broken_delay_count"):
			g.set_meta("broken_delay_count", 0)
		set_unit_state(g, STATE_EXCITEMENT, bm, "")
		bm.unit_updated.emit(g)

	# 4. Активируется особая групповая атака «Рваные ноты»
	if bm.skill_points > 0:
		bm.skill_points = maxi(0, bm.skill_points - 1)
		bm.skill_points_changed.emit(bm.skill_points)

	var dmg_boost := get_gang_bonus_dmg_mult(boss_ref, bm)
	for t in bm.get_all_allies_and_memosprites(true):
		if t == null or not t.is_alive():
			continue
		var res_fire := bm.calc_dmg(boss_ref, t, 1.25 * dmg_boost)
		bm.deal_damage(t, float(res_fire.get("damage", 0.0)), boss_ref, CombatConstants.Element.FIRE, bool(res_fire.get("crit", false)))
		if t.is_alive():
			var res_q := bm.calc_dmg(boss_ref, t, 0.95 * dmg_boost)
			bm.deal_damage(t, float(res_q.get("damage", 0.0)), boss_ref, CombatConstants.Element.QUANTUM, bool(res_q.get("crit", false)))
		if t.is_alive():
			if not (t is Memosprite):
				t.energy = maxf(0.0, t.energy - 25.0)
			_try_apply_jeff_burn(boss_ref, t, 0.80, bm)
			_try_apply_jeff_slow(boss_ref, t, 0.55, bm)
			bm.unit_updated.emit(t)

	var fst: int = mini(4, int(boss_ref.get_meta("jeff_group_frenzy_stacks", 0)) + 1)
	boss_ref.set_meta("jeff_group_frenzy_stacks", fst)
	bm.unit_updated.emit(boss_ref)

	if bm.has_signal("jeff_chorus_triggered"):
		bm.emit_signal("jeff_chorus_triggered")

	chorus_unit.reset_action_value()
	bm.action_order_changed.emit()
