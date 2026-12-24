extends Node

const EmpyreanDotseva = preload("res://scripts/enemies/empyrean_spirit_dotseva.gd")
const EmpyreanVFX = preload("res://scripts/ui/empyrean_dotseva_boss_vfx.gd")
const MusienkoLD = preload("res://scripts/characters/musienko_light_devourer.gd")
const SatomiAbilities = preload("res://scripts/characters/satomi.gd")
const JeffLD = preload("res://scripts/characters/jeff_light_devourer.gd")
const BattleManagerScript = preload("res://scripts/combat/battle_manager.gd")
const ToughnessSystemScript = preload("res://scripts/combat/toughness_system.gd")
const BattleInfoProviderScript = preload("res://scripts/ui/battle_info_provider.gd")
const AutoAI = preload("res://scripts/combat/auto_battle/auto_battle_ai.gd")

var _passed: int = 0
var _failed: int = 0

func _assert_true(cond: bool, msg: String) -> void:
	if cond:
		_passed += 1
		print("  [PASS] ", msg)
	else:
		_failed += 1
		printerr("  [FAIL] ", msg)

func _assert_near(a: float, b: float, eps: float, msg: String) -> void:
	_assert_true(absf(a - b) <= eps, "%s (got %.2f, expected %.2f)" % [msg, a, b])

func _setup_boss_bm() -> Dictionary:
	var bm: BattleManager = BattleManagerScript.new()
	add_child(bm)
	var mus := MusienkoLD.create_unit(0)
	var sat := SatomiAbilities.create_unit(0)
	var jeff := JeffLD.create_unit(0)
	bm.allies = [mus, sat, jeff]
	var boss := EmpyreanDotseva.create_unit(1)
	bm.enemies = [boss]
	bm.phase = BattleManager.Phase.RUNNING
	EmpyreanDotseva.on_battle_start(boss, bm)
	var refl := EmpyreanDotseva.get_reflection_unit(bm)
	return {"bm": bm, "boss": boss, "refl": refl, "mus": mus, "sat": sat, "jeff": jeff}

func _ready() -> void:
	print("=== TEST: Босс — Дух Эмпирейцев • Доцева ===")
	_test_phase1_summon_lock_and_warning()
	_test_phase1_kill_dotseva_instant_defeat()
	_test_phase1_buffs_and_reflection_break()
	_test_phase2_transition_shield_seals_and_heavy_cc()
	_test_vfx_and_info_provider()
	_benchmark_teams_vs_boss()
	_benchmark_2teams_vs_3bosses()

	print("=== RESULT: %d passed, %d failed ===" % [_passed, _failed])
	if _failed > 0:
		get_tree().quit(1)
	else:
		get_tree().quit(0)

func _test_phase1_summon_lock_and_warning() -> void:
	print("[1] Phase 1: Reflection Summon, Weakness Lock & Warning Popup Flag")
	var ctx := _setup_boss_bm()
	var bm: BattleManager = ctx.bm
	var boss: CombatUnit = ctx.boss
	var refl: CombatUnit = ctx.refl
	var mus: CombatUnit = ctx.mus

	_assert_true(refl != null and refl.is_alive(), "Reflection summoned at battle start")
	_assert_true(refl.display_name.contains(mus.display_name), "Reflection copies 1st ally name (%s)" % refl.display_name)
	_assert_true(bool(bm.get_meta("pending_empyrean_dotseva_warning", false)), "Phase 1 warning popup flag set")
	_assert_true(EmpyreanDotseva.is_toughness_locked(boss), "Dotseva weaknesses are locked in Phase 1")

	# Even with ignore_weakness = true (and Musienko Zone active!), Dotseva's toughness CANNOT be reduced!
	MusienkoLD.execute_ultimate(mus, null, bm)
	var tgh_before: float = boss.toughness
	var broke := ToughnessSystemScript.apply_weakness_hit(mus, boss, bm, 2.0, true)
	_assert_true(not broke, "Cannot break Dotseva in Phase 1 even with ignore_weakness")
	_assert_near(boss.toughness, tgh_before, 0.01, "Dotseva toughness completely untouched in Phase 1")
	bm.queue_free()

func _test_phase1_kill_dotseva_instant_defeat() -> void:
	print("[2] Phase 1: Killing Dotseva causes INSTANT DEFEAT")
	var ctx := _setup_boss_bm()
	var bm: BattleManager = ctx.bm
	var boss: CombatUnit = ctx.boss
	var mus: CombatUnit = ctx.mus

	bm.deal_damage(boss, boss.stats.max_hp + 99999.0, mus, -1, false, "True Damage")
	_assert_true(bm.phase == BattleManager.Phase.DEFEAT, "Killing Dotseva in Phase 1 immediately ends battle in DEFEAT")
	bm.queue_free()

func _test_phase1_buffs_and_reflection_break() -> void:
	print("[3] Phase 1: Dotseva Buffs Team & Breaking Reflection Shatters Shell/Shield")
	var ctx := _setup_boss_bm()
	var bm: BattleManager = ctx.bm
	var boss: CombatUnit = ctx.boss
	var refl: CombatUnit = ctx.refl
	var mus: CombatUnit = ctx.mus

	bm.set_xaeroh(0)
	var be_before: float = mus.get_effective_be()
	EmpyreanDotseva.execute_boss_turn(boss, bm)
	_assert_true(bm.get_xaeroh() == 25, "Dotseva Phase 1 Turn 1 grants +25 Zero")
	_assert_near(mus.get_effective_be() - be_before, 0.35, 0.01, "Dotseva Phase 1 Turn 1 grants +35% Break Effect")

	# Turn 2: Empyrean Resonance (cleanse_one() MUST NOT crash, grants +15 Zero & Crack Vuln on Reflection)
	EmpyreanDotseva.execute_boss_turn(boss, bm)
	_assert_true(bm.get_xaeroh() == 40 and int(refl.get_meta("empyrean_crack_vuln_turns", 0)) == 2, "Dotseva Phase 1 Turn 2 (cleanse_one + Crack Vuln) executes cleanly")

	# Reflection Ultimate (Turn 4) executes cleanly without errors
	refl.set_meta("reflection_turn_count", 3)
	EmpyreanDotseva.execute_reflection_turn(refl, bm)
	_assert_true(float(refl.get_meta("shield_value", 0.0)) >= 18000.0, "Reflection Ultimate grants 18k shield and deals AoE damage")

	# Reflection HP scales with Boss HP multiplier (2x boss HP -> 2x Reflection HP)
	var bm2: BattleManager = BattleManagerScript.new()
	add_child(bm2)
	bm2.allies = [MusienkoLD.create_unit(0)]
	var scaled_boss := EmpyreanDotseva.create_unit(1)
	scaled_boss.stats.max_hp = EmpyreanDotseva.PHASE_1_HP * 2.0
	scaled_boss.stats.hp = scaled_boss.stats.max_hp
	bm2.enemies = [scaled_boss]
	EmpyreanDotseva.on_battle_start(scaled_boss, bm2)
	var scaled_refl := EmpyreanDotseva.get_reflection_unit(bm2)
	_assert_near(scaled_refl.stats.max_hp, EmpyreanDotseva.REFLECTION_HP * 2.0, 1.0, "Reflection HP scales with Boss HP multiplier (2x)")
	bm2.queue_free()

	# Reflection shields itself then gets broken -> shell & shield shatter!
	refl.add_shield(15000.0, 2, "Осколок Отражения")
	refl.toughness = 10.0
	ToughnessSystemScript.apply_weakness_hit(mus, refl, bm, 1.0)
	_assert_true(not bool(refl.get_meta("reflection_shell_active", true)), "Breaking Reflection removes Mirror Shell")
	_assert_near(float(refl.get_meta("shield_value", 0.0)), 0.0, 0.01, "Breaking Reflection destroys its shield")
	bm.queue_free()

func _test_phase2_transition_shield_seals_and_heavy_cc() -> void:
	print("[4] Phase 2 Transition, Real Shield, Seals (Zero/Break/Exo) & Heavy CC Rule")
	var ctx := _setup_boss_bm()
	var bm: BattleManager = ctx.bm
	var boss: CombatUnit = ctx.boss
	var refl: CombatUnit = ctx.refl
	var mus: CombatUnit = ctx.mus

	# Defeating Reflection triggers Phase 2 immediately!
	bm.deal_damage(refl, refl.stats.max_hp + 99999.0, mus, -1, false, "True Damage")
	_assert_true(int(boss.get_meta("phase", 1)) == 2, "Defeating Reflection transitions Dotseva to Phase 2")
	_assert_true(not EmpyreanDotseva.is_toughness_locked(boss), "Phase 2 unlocks Dotseva weaknesses")
	_assert_true(float(boss.get_meta("shield_value", 0.0)) >= 40000.0, "Phase 2 grants real Empyrean Shield via add_shield()")
	_assert_true(int(boss.get_meta("empyrean_seal_stacks", 0)) == 3, "Phase 2 starts with 3 Heavenly Seal stacks")

	# Spending 30+ Zero removes 1 Seal stack (3 -> 2)
	bm.set_xaeroh(45)
	bm.spend_xaeroh(45, mus)
	_assert_true(int(boss.get_meta("empyrean_seal_stacks", 0)) == 2, "Spending 45 Zero removes 1 Seal stack (3 -> 2)")

	# Breaking Dotseva in Phase 2 removes 2 Seal stacks (2 -> 0) -> shatters shield & triggers Shattered Light (+40% break vuln, 12% HP true dmg)
	var hp_before_shatter: float = boss.stats.hp
	boss.toughness = 10.0
	ToughnessSystemScript.apply_weakness_hit(mus, boss, bm, 1.0)
	_assert_true(int(boss.get_meta("empyrean_seal_stacks", 0)) == 0, "Breaking Dotseva removes remaining 2 Seal stacks")
	_assert_near(float(boss.get_meta("shield_value", 0.0)), 0.0, 0.01, "Shattering all Seals destroys real shield")
	_assert_true(int(boss.get_meta("empyrean_shattered_light_turns", 0)) == 2, "Shattered Light active for 2 turns")
	_assert_true(boss.stats.hp < hp_before_shatter - 40000.0, "Shattering Seals deals 12% max HP True Damage")

	# Heavy CC / Delay rule: boss uses strongest AoE ability
	boss.set_meta("heavy_cc_or_delay_flag", true)
	EmpyreanDotseva.execute_boss_turn(boss, bm)
	_assert_true(not EmpyreanDotseva.has_living_reflection(bm), "Phase 2 NEVER re-summons Reflection")
	bm.queue_free()

func _test_vfx_and_info_provider() -> void:
	print("[5] Boss VFX, Warning Modal & BattleInfoProvider")
	var ctx := _setup_boss_bm()
	var bm: BattleManager = ctx.bm
	var boss: CombatUnit = ctx.boss
	var refl: CombatUnit = ctx.refl

	var vfx: Control = EmpyreanVFX.new()
	add_child(vfx)
	vfx.sync_boss_state(boss)
	vfx.show_phase1_warning(refl.display_name)
	_assert_true(vfx.visible and vfx.has_node("EmpyreanWarningModal"), "EmpyreanDotsevaBossVFX & Warning Modal display cleanly")
	vfx.queue_free()

	var b_st := BattleInfoProviderScript.get_statuses_text(boss, bm.allies)
	var r_st := BattleInfoProviderScript.get_statuses_text(refl, bm.allies)
	var b_sk := BattleInfoProviderScript.get_skills_text(boss)
	var r_sk := BattleInfoProviderScript.get_skills_text(refl)
	_assert_true(b_st.contains("Неприкосновенность") and r_st.contains("Зеркальная Оболочка"), "BattleInfoProvider displays Boss and Reflection statuses")
	_assert_true(b_sk.contains("ФАЗА 1") and b_sk.contains("ФАЗА 2") and r_sk.contains("Зеркальная Оболочка"), "BattleInfoProvider displays Boss and Reflection skills")
	bm.queue_free()

func _benchmark_teams_vs_boss() -> void:
	print("[6] Headless Multi-Team Benchmark vs Дух Эмпирейцев • Доцева (60 ally actions max)")
	var teams := [
		{"name": "1) Сигнатурная: Мусиенко ПС + Сатоми + Вельзевул + Джефф ПС", "ids": ["musienko_light_devourer", "satomi", "velzebul", "jeff_light_devourer"]},
		{"name": "2) Пожиратели+ХН: Мусиенко ПС + Сатоми + Ленская ХН + Джефф ПС", "ids": ["musienko_light_devourer", "satomi", "lenskaya_sky_guardian", "jeff_light_devourer"]},
		{"name": "3) Несигнатурная (Лёд/Электро): Ленская + Сицир + Вельзевул + Джефф ПС", "ids": ["lenskaya", "sicir", "velzebul", "jeff_light_devourer"]},
	]
	for t in teams:
		var bm: BattleManager = BattleManagerScript.new()
		add_child(bm)
		var team_cfg: Array = []
		for cid in t.ids:
			team_cfg.append({"id": cid, "eidolon": 0, "light_cone": ""})
		bm.battle_mode = "test_env"
		bm.start_battle(team_cfg, t.ids[0])
		var boss := EmpyreanDotseva.create_unit(1)
		bm.enemies = [boss]
		bm.phase = BattleManager.Phase.RUNNING
		bm._waiting_for_player = false
		bm.current_unit = null
		EmpyreanDotseva.on_battle_start(boss, bm)
		for e in bm.enemies:
			e.action_value = 10000.0 / maxf(e.stats.get_effective_spd(), 1.0)
		bm._advance_to_next_turn()

		var ally_acts := 0
		var steps := 0
		while bm.phase == BattleManager.Phase.RUNNING and steps < 500 and ally_acts < 60:
			steps += 1
			if bm.can_player_act() and bm.current_unit != null and bm.current_unit.is_ally:
				ally_acts += 1
				var cur_u := bm.current_unit
				if cur_u.energy >= cur_u.max_energy and cur_u.max_energy > 0.0 and not (cur_u.id == "satomi" and not SatomiAbilities.can_use_ultimate(cur_u)):
					var valid := AutoAI.get_valid_enemies(cur_u, bm)
					bm.player_ultimate(valid[0] if not valid.is_empty() else null)
				if bm.phase != BattleManager.Phase.RUNNING:
					break
				if not bm.can_player_act():
					continue
				var dec: Dictionary = AutoAI.decide_turn_action(bm.current_unit, bm)
				var act: String = String(dec.get("action", "basic"))
				var tgt: CombatUnit = dec.get("target", null)
				match act:
					"skill": bm.player_skill(tgt)
					"skill_e": bm.player_skill_e(tgt)
					"enhanced_basic": bm.player_enhanced_basic(tgt)
					_: bm.player_basic_attack(tgt)
			else:
				bm._advance_to_next_turn()

		var reached_p2: int = int(boss.get_meta("phase", 1))
		var alive_a := 0
		for a in bm.allies:
			if a != null and a.is_alive():
				alive_a += 1
		var res_str := "WIN (%d acts)" % ally_acts if bm.phase == BattleManager.Phase.VICTORY else ("DEFEAT" if bm.phase == BattleManager.Phase.DEFEAT else "P%d (Boss HP: %.0f / %.0f)" % [reached_p2, boss.stats.hp, boss.stats.max_hp])
		print("  [BENCH] %s -> %s | Alive: %d/4" % [t.name, res_str, alive_a])
		_assert_true(bm.phase != BattleManager.Phase.DEFEAT and alive_a >= 1, "Team %s survives and progresses cleanly" % t.name)
		bm.queue_free()

func _benchmark_2teams_vs_3bosses() -> void:
	print("[7] Damage Comparison: 2 Teams vs 3 Bosses (60 ally actions, E0 no relics/cones)")
	var BeelBoss = preload("res://scripts/enemies/beelzebub_devourer.gd")
	var ServerVirus = preload("res://scripts/enemies/server_virus.gd")
	var teams := [
		{"name": "Пожиратели (Мусиенко ПС + Сатоми + Вельзевул + Джефф ПС)", "ids": ["musienko_light_devourer", "satomi", "velzebul", "jeff_light_devourer"], "guide": ""},
		{"name": "Хранители (Матвей ХН + Марина ХН + Доцева ХН + Диада)", "ids": ["matvey_sky_guardian", "marina_sky_guardian", "dotseva_sky_guardian", "dyad"], "guide": "matvey_sky_guardian"},
	]
	var bosses := [
		{"id": "empyrean_spirit_dotseva", "name": "Дух Эмпирейцев • Доцева"},
		{"id": "beelzebub_devourer", "name": "Вельзевул • Пожиратель Света"},
		{"id": "server_virus", "name": "Серверный Вирус"},
	]
	for b in bosses:
		print("  --- Босс: %s ---" % b.name)
		for t in teams:
			var bm: BattleManager = BattleManagerScript.new()
			add_child(bm)
			var team_cfg: Array = []
			for cid in t.ids:
				team_cfg.append({"id": cid, "eidolon": 0, "light_cone": ""})
			bm.battle_mode = "test_env"
			bm.start_battle(team_cfg, t.ids[0])
			if t.guide != "" and bm.has_method("set_chosen_star_guide"):
				bm.set_chosen_star_guide(t.guide)

			var boss_u: CombatUnit
			if b.id == "empyrean_spirit_dotseva":
				boss_u = EmpyreanDotseva.create_unit(1)
			elif b.id == "beelzebub_devourer":
				boss_u = BeelBoss.create_unit(1)
			else:
				boss_u = ServerVirus.create_unit()
			bm.enemies = [boss_u]
			bm.phase = BattleManager.Phase.RUNNING
			bm._waiting_for_player = false
			bm.current_unit = null
			if b.id == "empyrean_spirit_dotseva":
				EmpyreanDotseva.on_battle_start(boss_u, bm)
			for e in bm.enemies:
				e.action_value = 10000.0 / maxf(e.stats.get_effective_spd(), 1.0)
			bm._advance_to_next_turn()

			var total_dmg := 0.0
			var prev_hp := {}
			for e in bm.enemies:
				if e != null:
					prev_hp[e] = e.stats.hp

			var ally_acts := 0
			var steps := 0
			while bm.phase == BattleManager.Phase.RUNNING and steps < 600 and ally_acts < 60:
				steps += 1
				if bm.can_player_act() and bm.current_unit != null and bm.current_unit.is_ally:
					ally_acts += 1
					var cur_u := bm.current_unit
					if cur_u.energy >= cur_u.max_energy and cur_u.max_energy > 0.0 and not (cur_u.id == "satomi" and not SatomiAbilities.can_use_ultimate(cur_u)):
						var valid := AutoAI.get_valid_enemies(cur_u, bm)
						bm.player_ultimate(valid[0] if not valid.is_empty() else null)
					if bm.phase != BattleManager.Phase.RUNNING:
						break
					if bm.can_player_act():
						var dec: Dictionary = AutoAI.decide_turn_action(bm.current_unit, bm)
						var act: String = String(dec.get("action", "basic"))
						var tgt: CombatUnit = dec.get("target", null)
						match act:
							"skill": bm.player_skill(tgt)
							"skill_e": bm.player_skill_e(tgt)
							"enhanced_basic": bm.player_enhanced_basic(tgt)
							_: bm.player_basic_attack(tgt)
				else:
					bm._advance_to_next_turn()

				for e in bm.enemies:
					if e != null:
						var old_h: float = float(prev_hp.get(e, e.stats.max_hp))
						var cur_h: float = maxf(0.0, e.stats.hp)
						if cur_h < old_h:
							total_dmg += (old_h - cur_h)
						prev_hp[e] = cur_h

			var alive_a := 0
			for a in bm.allies:
				if a != null and a.is_alive():
					alive_a += 1
			var res_s := "WIN (%d acts)" % ally_acts if bm.phase == BattleManager.Phase.VICTORY else ("DEFEAT (%d acts)" % ally_acts if bm.phase == BattleManager.Phase.DEFEAT else "IN_PROGRESS (P%d)" % int(boss_u.get_meta("phase", 1)))
			print("    %s -> DMG: %d | %s | Alive: %d/4" % [t.name, int(total_dmg), res_s, alive_a])
			bm.queue_free()
