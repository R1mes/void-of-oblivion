extends Node

const CandyPartyManager = preload("res://scripts/combat/candy_party_manager.gd")
const CandyPartyUI = preload("res://scripts/ui/candy_party_ui.gd")
const CandyPartyVFX = preload("res://scripts/ui/candy_party_vfx.gd")
const CharacterRegistry = preload("res://scripts/data/character_registry.gd")
const LightConeRegistry = preload("res://scripts/data/light_cone_registry.gd")
const BattleManager = preload("res://scripts/combat/battle_manager.gd")
const AutoBattleAI = preload("res://scripts/combat/auto_battle/auto_battle_ai.gd")
const ToughnessSystem = preload("res://scripts/combat/toughness_system.gd")

const TMP_SAVE := "user://_tmp_test_candy_party.json"

var _orig_save_path: String = ""
var _passed: int = 0
var _failed: int = 0

func _ready() -> void:
	_orig_save_path = TeamConfig.save_path
	TeamConfig.save_path = TMP_SAVE
	TeamConfig.is_test_mode_battle = true
	Engine.time_scale = 50.0

	print("=========================================================================")
	print("  ТЕСТЫ И БАЛАНС-БЕНЧМАРК: «КОНФЕТНАЯ ВЕЧЕРИНКА САРЫ»")
	print("=========================================================================")

	_run_test("test_trial_builds_rules", test_trial_builds_rules)
	_run_test("test_ratings_and_rewards_math", test_ratings_and_rewards_math)
	_run_test("test_stage1_break_wave_and_energy", test_stage1_break_wave_and_energy)
	_run_test("test_stage2_dot_cascade_and_orbital_cannon", test_stage2_dot_cascade_and_orbital_cannon)
	_run_test("test_stage3_fua_whack_mole_and_mech_hand", test_stage3_fua_whack_mole_and_mech_hand)
	_run_test("test_stage4_console_binary_crit_and_engine", test_stage4_console_binary_crit_and_engine)
	_run_test("test_stage5_finale_party_and_confetti_bounce", test_stage5_finale_party_and_confetti_bounce)
	_run_test("test_ui_and_vfx_smoke", test_ui_and_vfx_smoke)

	print("\n--- БАЛАНС-БЕНЧМАРК ВСЕХ 5 ЭТАПОВ НА ПРОБНЫХ ПЕРСОНАЖАХ ---")
	await _run_balance_benchmarks()

	# Очистка временного сейва (AGENTS.md §12)
	TeamConfig.save_path = _orig_save_path
	var abs_tmp := ProjectSettings.globalize_path(TMP_SAVE)
	if FileAccess.file_exists(TMP_SAVE):
		DirAccess.remove_absolute(abs_tmp)

	print("=========================================================================")
	print("  ИТОГ: УСПЕШНО: %d | ОШИБОК: %d" % [_passed, _failed])
	print("=========================================================================")
	get_tree().quit(0 if _failed == 0 else 1)

func _run_test(test_name: String, fn: Callable) -> void:
	var ok: bool = fn.call()
	if ok:
		_passed += 1
		print("  [PASS] %s" % test_name)
	else:
		_failed += 1
		print("  [FAIL] %s" % test_name)

func _assert(cond: bool, msg: String) -> bool:
	if not cond:
		print("    ASSERT FAILED: %s" % msg)
	return cond

func test_trial_builds_rules() -> bool:
	var all_ids := CandyPartyManager.get_trial_char_ids_for_level(5)
	if not _assert(all_ids.size() == 14, "Expected 14 trial chars on stage 5, got %d" % all_ids.size()):
		return false
	for cid in all_ids:
		var tb := CandyPartyManager.get_trial_build(cid)
		var c_info := CharacterRegistry.get_character(cid)
		var expected_e := 6 if int(c_info.get("rarity", 5)) == 4 else 0
		if not _assert(bool(tb.get("is_trial", false)), "%s missing is_trial" % cid):
			return false
		if not _assert(int(tb.get("eidolon", -1)) == expected_e, "%s eidolon %d != %d" % [cid, int(tb.get("eidolon", -1)), expected_e]):
			return false
		var lc_id: String = String(tb.get("light_cone_id", ""))
		var lc_rar := -1
		for entry in LightConeRegistry.LIST:
			if String(entry.get("id", "")) == lc_id:
				lc_rar = int(entry.get("rarity", -1))
				break
		if not _assert(lc_rar == 4 or lc_rar == 3, "%s cone %s rarity %d not 3/4" % [cid, lc_id, lc_rar]):
			return false
		var slots: Dictionary = tb.get("relics", {}).get("slots", {})
		if not _assert(slots.size() == 6, "%s expected 6 relics, got %d" % [cid, slots.size()]):
			return false
		for sname in slots:
			var r: Dictionary = slots[sname]
			if not _assert(int(r.get("rarity", 0)) == 4 and int(r.get("level", 0)) == 12, "%s %s not 4*+12" % [cid, sname]):
				return false
			var subs: Array = r.get("substats", [])
			if not _assert(subs.size() == 2, "%s %s subs %d != 2" % [cid, sname, subs.size()]):
				return false
	return true

func test_ratings_and_rewards_math() -> bool:
	TeamConfig.candy_party_data.clear()
	TeamConfig.shine = 0
	TeamConfig.coins = 0
	TeamConfig.relic_shards = 0

	if not _assert(CandyPartyManager.get_rating_for_cycles(3) == "SSS+", "3c -> SSS+"): return false
	if not _assert(CandyPartyManager.get_rating_for_cycles(4) == "S+", "4c -> S+"): return false
	if not _assert(CandyPartyManager.get_rating_for_cycles(6) == "S+", "6c -> S+"): return false
	if not _assert(CandyPartyManager.get_rating_for_cycles(8) == "S", "8c -> S"): return false
	if not _assert(CandyPartyManager.get_rating_for_cycles(10) == "A", "10c -> A"): return false
	if not _assert(CandyPartyManager.get_rating_for_cycles(12) == "B", "12c -> B"): return false
	if not _assert(CandyPartyManager.get_rating_for_cycles(13) == "", "13c -> fail"): return false

	# Прохождение на S: награды НЕ начисляются автоматически, а становятся доступными для ручного сбора!
	var r1 := TeamConfig.complete_candy_party_level(1, 8)
	if not _assert(r1["rating"] == "S" and TeamConfig.shine == 0 and TeamConfig.coins == 0 and CandyPartyManager.get_unclaimed_count_for_level(1) == 3, "S should unlock 3 unclaimed tiers without auto-grant: %s" % str(r1)):
		return false
	# Ручной сбор всех доступных наград за B + A + S = 6✨, 100💰
	var c1 := CandyPartyManager.claim_all_available_for_level(1)
	if not _assert(c1["ok"] and c1["shine"] == 6 and c1["coins"] == 100 and c1["relic_shards"] == 0 and TeamConfig.shine == 6 and TeamConfig.coins == 100, "Manual claim B+A+S mismatch: %s" % str(c1)):
		return false
	# Повторный сбор: 0 новых наград
	var c2 := CandyPartyManager.claim_all_available_for_level(1)
	if not _assert(not c2["ok"] and c2["shine"] == 0 and c2["coins"] == 0, "Duplicate claim should fail"):
		return false
	# Улучшение до SSS+ и ручной сбор S+ и SSS+ = 180💰, 120💎
	TeamConfig.complete_candy_party_level(1, 3)
	var c3 := CandyPartyManager.claim_all_available_for_level(1)
	if not _assert(c3["ok"] and c3["shine"] == 0 and c3["coins"] == 180 and c3["relic_shards"] == 120, "SSS+ manual claim mismatch: %s" % str(c3)):
		return false
	return true

func _make_bm(lvl: int, char_ids: Array[String]) -> BattleManager:
	var bm := BattleManager.new()
	add_child(bm)
	TeamConfig.battle_mode = "candy_party_%d" % lvl
	var team: Array[Dictionary] = []
	for i in range(char_ids.size()):
		var tb := CandyPartyManager.get_trial_build(char_ids[i])
		tb["slot_idx"] = i
		team.append(tb)
	TeamConfig.team_members = team
	bm.start_battle(team, "")
	return bm

func test_stage1_break_wave_and_energy() -> bool:
	var bm := _make_bm(1, ["kaori_sky_guardian", "lenskaya_sky_guardian", "dotseva_sky_guardian"])
	var ok := true
	var kaori := bm.allies[0]
	var enemy := bm.enemies[0]
	ok = ok and _assert(bm.candy_party_total_waves == 5, "Stage 1 should have 5 waves")
	ok = ok and _assert(absf(float(kaori.get_meta("candy_party_break_boost", 0.0)) - 0.50) < 0.01, "Break boost +50% missing")

	# Пробитие элиты восстанавливает 40 энергии
	kaori.energy = 0.0
	enemy.toughness = 10.0
	ToughnessSystem.apply_weakness_hit(kaori, enemy, bm, 1.0, true)
	ok = ok and _assert(kaori.energy >= 40.0, "Breaking elite should restore 40 energy, got %.1f" % kaori.energy)

	# Запись 50% Суперпробития -> при 100 000 срабатывает Волна (пробивает врага 2!)
	enemy.stats.max_hp = 500000.0
	enemy.stats.hp = 500000.0
	var enemy2 := bm.enemies[1]
	enemy2.toughness = 80.0
	enemy2.statuses.toughness_broken = false
	var hp2_before := enemy2.stats.hp
	bm.deal_damage(enemy, 220000.0, kaori, CombatConstants.Element.FIRE, false, "Суперпробитие")
	ok = ok and _assert(enemy2.statuses.toughness_broken, "Wave should break enemy2 toughness")
	ok = ok and _assert(enemy2.stats.hp < hp2_before, "Wave should deal fire break damage to enemy2")
	bm.queue_free()
	return ok

func test_stage2_dot_cascade_and_orbital_cannon() -> bool:
	var bm := _make_bm(2, ["shoji", "shoji_swan", "jeff", "naama"])
	var ok := true
	ok = ok and _assert(bm.candy_party_total_waves == 20, "Stage 2 should have 20 waves")
	ok = ok and _assert(bm.enemies.size() == 5, "Stage 2 wave 1 should have 5 enemies, got %d" % bm.enemies.size())
	for en in bm.enemies:
		ok = ok and _assert(int(en.get_meta("naama_intox_stacks", 0)) >= 3, "Stage 2 enemy should start with >=3 intox")
		ok = ok and _assert(int(en.get_meta("shoji_burn_stacks", 0)) == 1 and int(en.get_meta("shoji_burn_turns", 0)) >= 3, "Stage 2 enemy should start with 1 shoji burn")
	var w20 := CandyPartyManager.get_wave_enemies(2, 20)
	ok = ok and _assert(w20.size() == 5, "Stage 2 wave 20 should have 5 enemies")
	# Без Наамы и Сёдзи в отряде — Опьянение и Горение Сёдзи НЕ накладываются!
	var bm_no_dot := _make_bm(2, ["isaac_admin", "sara_admin"])
	for en2 in bm_no_dot.enemies:
		ok = ok and _assert(int(en2.get_meta("naama_intox_stacks", 0)) == 0, "Without Naama, intox should be 0")
		ok = ok and _assert(int(en2.get_meta("shoji_burn_stacks", 0)) == 0, "Without Shoji, shoji burn should be 0")
	bm_no_dot.queue_free()
	# Набиваем 50 зарядов Орбитальной пушки
	CandyPartyManager.add_orbital_cannon_charge(bm, 50)
	var e0 := bm.enemies[0]
	var e1 := bm.enemies[1]
	ok = ok and _assert(int(e0.get_meta("candy_dot_bleed_stacks", 0)) == 5, "Orbital bleed should be 5")
	ok = ok and _assert(int(e0.get_meta("candy_dot_wind_stacks", 0)) == 5, "Orbital wind should be 5")
	ok = ok and _assert(int(e0.get_meta("candy_dot_burn_stacks", 0)) == 5, "Orbital burn should be 5")
	ok = ok and _assert(int(e0.get_meta("candy_dot_shock_stacks", 0)) == 5, "Orbital shock should be 5")

	# Ход e0: его ДоТы тикают и каскадно срабатывают на соседе e1!
	var hp1_before := e1.stats.hp
	bm._process_turn_start_statuses(e0)
	ok = ok and _assert(e1.stats.hp < hp1_before, "Adjacent enemy e1 should take cascaded DoT damage on e0 turn")
	bm.queue_free()
	return ok

func test_stage3_fua_whack_mole_and_mech_hand() -> bool:
	var bm := _make_bm(3, ["lenskaya", "sanguinia", "joan"])
	var ok := true
	ok = ok and _assert(bm.candy_party_total_waves == 2, "Stage 3 should have 2 waves")
	ok = ok and _assert(bm.enemies.size() == 3 and bool(bm.enemies[1].get_meta("is_boss", false)), "Boss must be centered in index 1")
	var lens := bm.allies[0]
	var boss := bm.enemies[1]
	bm.current_attack_action_id = 999
	# 4 бонус-атаки за 1 действие -> «Бей крота!» на 2 хода
	bm.set_meta("candy_fua_repeating", true) # Отключаем рандом-повторы для детерминизма
	for _i in range(4):
		bm.deal_damage(boss, 5000.0, lens, CombatConstants.Element.ICE, false, "Бонус-атака")
	ok = ok and _assert(int(boss.get_meta("candy_whack_mole_turns", 0)) == 2, "4 FUAs should apply Бей крота! for 2 turns")

	# Следующая бонус-атака по «Бей крота!» вызывает Механическую руку (10 000 урона)
	var mech_fired := [false]
	bm.candy_party_effect_triggered.connect(func(eid, _p):
		if eid == "mech_hand":
			mech_fired[0] = true
	)
	var hp_before := boss.stats.hp
	bm.deal_damage(boss, 2000.0, lens, CombatConstants.Element.ICE, false, "Бонус-атака")
	bm.remove_meta("candy_fua_repeating")
	ok = ok and _assert(mech_fired[0], "Mechanical hand should trigger on FUA vs Бей крота!")
	ok = ok and _assert(hp_before - boss.stats.hp >= 12000.0, "Mechanical hand should add 10000 phys dmg")
	bm.queue_free()
	return ok

func test_stage4_console_binary_crit_and_engine() -> bool:
	var bm := _make_bm(4, ["isaac_admin", "sara_admin", "arseniy_admin", "dasha_admin"])
	var ok := true
	var isaac := bm.allies[0]
	var e := bm.enemies[1]

	# Проверяем 100% крит эффективность бинарного урона
	isaac.stats.crit_rate = 1.0
	isaac.stats.crit_dmg = 1.0
	var r_bin := bm.calc_dmg(isaac, e, 1.0, 0.0, false, 0.0, 0.0, false, true, "Binary")
	ok = ok and _assert(bool(r_bin.get("crit", false)), "Binary attack should crit at 100% CR")

	# Заполнение Движка до 200 векторов вызывает запуск Навыка Е всеми персонажами Консоли
	var engine_fired := [false]
	bm.candy_party_effect_triggered.connect(func(eid, _p):
		if eid == "console_engine":
			engine_fired[0] = true
	)
	var hp_before := e.stats.hp
	bm.add_console_vectors(200)
	ok = ok and _assert(engine_fired[0], "Engine should fire at 200 vectors")
	ok = ok and _assert(bm.candy_engine_vectors == 0, "Engine should reset after firing")
	ok = ok and _assert(e.stats.hp < hp_before, "Engine Skill E burst should damage enemies")
	bm.queue_free()
	return ok

func test_stage5_finale_party_and_confetti_bounce() -> bool:
	var bm := _make_bm(5, ["lenskaya", "sanguinia", "isaac_admin", "sara_admin"])
	var ok := true
	var ally := bm.allies[0]
	var enemy := bm.enemies[1]
	var spd_before := ally.stats.get_effective_spd()
	# Наносим 1 000 000 урона -> старт Вечеринки на 100 ИД, СКР +100%
	enemy.stats.max_hp = 5000000.0
	enemy.stats.hp = 5000000.0
	bm.deal_damage(enemy, 1050000.0, ally, CombatConstants.Element.ICE, false, "Skill")
	ok = ok and _assert(bm.candy_party_active, "Party should activate at 1M damage")
	ok = ok and _assert(absf(bm.candy_party_remaining_av - 100.0) < 0.1, "Party AV should be 100")
	ok = ok and _assert(ally.stats.get_effective_spd() > spd_before * 1.5, "Allies SPD should jump +100%")

	# Удар во время Вечеринки должен вызывать отскоки (3 раза по 80% затухания)
	var total_hp_before := 0.0
	for en in bm.get_living_enemies():
		total_hp_before += en.stats.hp
	bm.deal_damage(enemy, 100000.0, ally, CombatConstants.Element.ICE, false, "Skill")
	var total_hp_after := 0.0
	for en in bm.get_living_enemies():
		total_hp_after += en.stats.hp
	var dealt_total := total_hp_before - total_hp_after
	# 100k + 80k + 64k + 51.2k ≈ 295k (с учётом сопротивлений/уязвимостей точно > 180k)
	ok = ok and _assert(dealt_total > 180000.0, "Party confetti bounces should deal massive extra damage, got %d" % int(dealt_total))

	# Тик 100 ИД завершает Вечеринку и снимает бафф скорости
	CandyPartyManager.tick_party_av(bm, 100.0)
	ok = ok and _assert(not bm.candy_party_active, "Party should end after 100 AV")
	ok = ok and _assert(absf(ally.stats.get_effective_spd() - spd_before) < 2.0, "SPD buff should be cleanly removed")
	bm.queue_free()
	return ok

func test_ui_and_vfx_smoke() -> bool:
	var c := VBoxContainer.new()
	add_child(c)
	CandyPartyUI.build_event_content(c, null)
	var vfx := CandyPartyVFX.new()
	add_child(vfx)
	vfx.setup(5, {"level": 5, "wave": 1, "total_waves": 3, "party_active": true, "party_av": 80.0, "party_max_av": 100.0})
	vfx.trigger_effect("party_start", {"av": 100.0})
	vfx._process(0.1)
	var mm_scr: Script = load("res://scenes/main_menu/main_menu.gd")
	var bt_scr: Script = load("res://scenes/battle/battle.gd")
	var skin_d := SkinRegistry.get_skin("marina_sg_carefree")
	var skin_tex := SkinRegistry.load_skin_texture("marina_sg_carefree")
	var ok := c.get_child_count() >= 2 and mm_scr != null and mm_scr.can_instantiate() and bt_scr != null and bt_scr.can_instantiate() and not skin_d.is_empty() and skin_tex != null
	c.queue_free()
	vfx.queue_free()
	return ok

func _run_balance_benchmarks() -> void:
	var stage_teams: Dictionary = {
		1: ["kaori_sky_guardian", "lenskaya_sky_guardian", "dotseva_sky_guardian", "jeff"],
		2: ["shoji", "shoji_swan", "jeff", "naama"],
		3: ["lenskaya", "sanguinia", "joan", "jeff"],
		4: ["isaac_admin", "sara_admin", "arseniy_admin", "dasha_admin"],
		5: ["isaac_admin", "sara_admin", "arseniy_admin", "dasha_admin"],
	}
	for lvl in range(1, 6):
		var res := await _simulate_stage(lvl, stage_teams[lvl])
		var rating := CandyPartyManager.get_rating_for_cycles(int(res["cycles"])) if bool(res["victory"]) else "FAIL"
		print("  Этап %d | %s | Волн: %d/%d | Циклов: %d/12 | Оценка: %s | Ходов: %d" % [
			lvl,
			"ПОБЕДА" if bool(res["victory"]) else "ПОРАЖ.",
			int(res["wave"]), int(res["total_waves"]),
			int(res["cycles"]), rating, int(res["turns"])
		])

func _simulate_stage(lvl: int, char_ids: Array) -> Dictionary:
	seed(4242 + lvl)
	var bm := BattleManager.new()
	add_child(bm)
	TeamConfig.battle_mode = "candy_party_%d" % lvl
	var team: Array[Dictionary] = []
	for i in range(char_ids.size()):
		var tb := CandyPartyManager.get_trial_build(String(char_ids[i]))
		tb["slot_idx"] = i
		team.append(tb)
	TeamConfig.team_members = team

	bm.start_battle(team, String(char_ids[0]))

	var turns := 0
	var safety := 0
	while bm.phase == BattleManager.Phase.RUNNING and safety < 800:
		safety += 1
		# Проверка ультимейтов союзников
		for a in bm.allies:
			if a != null and a.is_alive() and a.energy >= a.max_energy and AutoBattleAI.should_cast_ultimate(a, bm):
				var ut := AutoBattleAI.pick_ultimate_target(a, bm)
				a.spend_energy(a.max_energy)
				bm._execute_ultimate(a, ut)
				if bm._check_battle_end():
					break
		if bm.phase != BattleManager.Phase.RUNNING:
			break
		if bm._waiting_for_player and bm.current_unit != null and bm.current_unit.is_ally:
			var actor: CombatUnit = bm.current_unit
			if actor is Memosprite:
				bm._waiting_for_player = false
				MemospriteSystem.process_turn(actor as Memosprite, bm)
				continue
			var dec := AutoBattleAI.decide_turn_action(actor, bm)
			var act_type: String = String(dec.get("action", "basic"))
			var tgt: CombatUnit = dec.get("target", null)
			if tgt == null or not tgt.is_alive():
				var liv := bm.get_living_enemies()
				tgt = liv[0] if not liv.is_empty() else null
			turns += 1
			match act_type:
				"skill_e":
					bm.player_skill_e(tgt)
				"skill_q", "skill":
					bm.player_skill(tgt)
				"enhanced_basic":
					bm.player_enhanced_basic(tgt)
				_:
					bm.player_basic_attack(tgt)
			# Защита от отказа навыка (не хватает ОН / заблокирован E) -> базовая атака
			if bm._waiting_for_player and bm.current_unit == actor and bm.phase == BattleManager.Phase.RUNNING:
				var liv2 := bm.get_living_enemies()
				bm.player_basic_attack(liv2[0] if not liv2.is_empty() else null)
		else:
			await get_tree().process_frame

	var out := {
		"victory": bm.phase == BattleManager.Phase.VICTORY,
		"cycles": bm.get_current_cycles(),
		"wave": bm.candy_party_wave,
		"total_waves": bm.candy_party_total_waves,
		"turns": turns
	}
	bm.queue_free()
	return out
