extends Node

const AutoBattleAI = preload("res://scripts/combat/auto_battle/auto_battle_ai.gd")
const AutoBattleController = preload("res://scripts/combat/auto_battle/auto_battle_controller.gd")
const DotsevaSG = preload("res://scripts/characters/dotseva_sky_guardian.gd")
const MatveySG = preload("res://scripts/characters/matvey_sky_guardian.gd")
const PusenkovSG = preload("res://scripts/characters/pusenkov_sky_guardian.gd")
const DyadAbilitiesScript = preload("res://scripts/characters/dyad.gd")
const RimesAsc = preload("res://scripts/characters/rimes_ascension.gd")
const SicirScript = preload("res://scripts/characters/sicir.gd")
const MikhailScript = preload("res://scripts/characters/mikhail.gd")
const SaraHarbingerScript = preload("res://scripts/characters/sara_harbinger.gd")
const JeffScript = preload("res://scripts/characters/jeff.gd")

func _ready() -> void:
	TeamConfig.is_test_mode_battle = true
	print("========================================================")
	print("  ЗАПУСК ТЕСТОВ: УМНЫЙ АВТОБОЙ И ФИКСЫ ПЕРСОНАЖЕЙ")
	print("========================================================")
	var passed := 0
	var failed := 0

	var tests := [
		["test_dotseva_sg_blessing_status_and_q_desc", test_dotseva_sg_blessing_status_and_q_desc],
		["test_rauni_no_freeze_and_no_av_advance", test_rauni_no_freeze_and_no_av_advance],
		["test_sicir_scales_gt5_kneecap_60_and_tech", test_sicir_scales_gt5_kneecap_60_and_tech],
		["test_sicir_spd_debuff_no_infinite_stack", test_sicir_spd_debuff_no_infinite_stack],
		["test_mikhail_skill_e_single_target", test_mikhail_skill_e_single_target],
		["test_sara_sicir_mikhail_jeff_40_turns_no_stall", test_sara_sicir_mikhail_jeff_40_turns_no_stall],
		["test_all_41_characters_have_valid_ai_decision", test_all_41_characters_have_valid_ai_decision],
		["test_special_mechanics_and_controller", test_special_mechanics_and_controller],
		["test_arseniy_ult_only_in_new_development", test_arseniy_ult_only_in_new_development],
		["test_matvey_sg_auto_battle_rimes_hikari_priority", test_matvey_sg_auto_battle_rimes_hikari_priority],
		["test_my_favorite_candy_light_cone", test_my_favorite_candy_light_cone],
		["test_matvey_star_guide_bonuses", test_matvey_star_guide_bonuses],
	]

	for t in tests:
		var ok: bool = t[1].call()
		if ok:
			passed += 1
			print("  [PASS] %s" % t[0])
		else:
			failed += 1
			print("  [FAIL] %s" % t[0])

	print("========================================================")
	print("  ИТОГИ ТЕСТИРОВАНИЯ: УСПЕШНО: %d | ОШИБОК: %d" % [passed, failed])
	print("========================================================")
	get_tree().quit(0 if failed == 0 else 1)

func _make_enemy(id_str: String, hp: float, max_hp: float, boss: bool = false) -> CombatUnit:
	var e := CombatUnit.new()
	e.setup_from_template({
		"id": id_str,
		"name": id_str,
		"element": CombatConstants.Element.QUANTUM,
		"is_ally": false,
		"stats": {"hp": max_hp, "atk": 500, "def": 300, "spd": 120}
	})
	e.stats.hp = hp
	e.is_elite = boss
	e.set_meta("is_boss", boss)
	return e

func test_dotseva_sg_blessing_status_and_q_desc() -> bool:
	var bm := BattleManager.new()
	var dotseva := DotsevaSG.create_unit(1)
	var matvey := MatveySG.create_unit(0)
	var rimes_def := MatveySG.create_rimes_definition(matvey)
	var rimes_sp := MemospriteSystem.summon(matvey, rimes_def, bm)
	bm.allies = [dotseva, matvey]
	bm.memosprites = [rimes_sp]
	bm.phase = BattleManager.Phase.RUNNING
	bm.skill_points = 3

	DotsevaSG.execute_skill_e(dotseva, bm)
	var st_dotseva := BattleInfoProvider.get_statuses_text(dotseva, bm.allies)
	var st_matvey := BattleInfoProvider.get_statuses_text(matvey, bm.allies)
	if not st_dotseva.contains("Благословение Эмпирейцев"):
		return false
	if st_dotseva.contains("-15%%"):
		return false
	if not st_matvey.contains("Благословение Эмпирейцев"):
		return false

	# Проверка Навыка Q напрямую в духа памяти Хранителя небес
	bm.skill_points = 2
	rimes_sp.action_value = 80.0
	DotsevaSG.execute_skill_q(dotseva, rimes_sp, bm)
	if rimes_sp.action_value >= 80.0:
		return false
	if int(rimes_sp.get_meta("dotseva_q_dmg_buff_turns", 0)) != 1:
		return false

	var skills_txt := BattleInfoProvider.get_skills_text(dotseva)
	if not skills_txt.contains("Доцева • Хранитель небес может использовать это умение только на Хранителях небес или их духах памяти"):
		return false
	return true

func test_rauni_no_freeze_and_no_av_advance() -> bool:
	var bm := BattleManager.new()
	var pusenkov := PusenkovSG.create_unit(0)
	var enemy := _make_enemy("boss", 50000.0, 50000.0, true)
	bm.allies = [pusenkov]
	bm.enemies = [enemy]
	bm.phase = BattleManager.Phase.RUNNING
	bm.skill_points = 3
	bm.current_unit = pusenkov

	PusenkovSG.execute_skill_e(pusenkov, bm)
	var rauni := PusenkovSG.get_rauni_sprite(pusenkov, bm)
	if rauni == null:
		return false
	var prev_av := rauni.action_value
	MemospriteSystem.advance_action(rauni, 50.0, bm)
	if rauni.action_value != prev_av:
		return false

	pusenkov.set_meta("pusenkov_gleam_of_dreams_turns", 3)
	PusenkovSG.check_rauni_extra_turn(pusenkov, bm)
	if bm.has_meta("is_rauni_acting"):
		return false
	if bm.current_unit != pusenkov:
		return false
	return true

func test_sicir_scales_gt5_kneecap_60_and_tech() -> bool:
	if not MemoryHallManager.has_attack_technique("sicir"):
		return false
	if not PureFictionManager.has_attack_technique("sicir"):
		return false
	var sicir := SicirScript.create_unit(0)
	var skills := BattleInfoProvider.get_skills_text(sicir)
	if not skills.contains("165 + 20 * Коллектор") or not skills.contains("70 + 12 * Коллектор"):
		return false
	if not skills.contains("больше 5, урон этой атаки повышается на 20%"):
		return false
	if not skills.contains("60% СА") or not skills.contains("Техника (Атакующая)"):
		return false

	# Сравнение урона при 5 и 6 стаках Коллектора (проверка +20% бонуса при > 5)
	var bm := BattleManager.new()
	sicir.stats.crit_rate = 0.0
	var e_5 := _make_enemy("e5", 500000.0, 500000.0, true)
	var e_6 := _make_enemy("e6", 500000.0, 500000.0, true)
	bm.allies = [sicir, MikhailScript.create_unit(0), SaraHarbingerScript.create_unit(0)] # >=3 Небытия (без Следа 1 extra hits)

	bm.enemies = [e_5]
	sicir.set_meta("sicir_collector_stacks", 5) # 1.65 + 1.00 = 2.65
	SicirScript.execute_enhanced_basic(sicir, e_5, bm)
	var dealt_5 := 500000.0 - e_5.stats.hp

	bm.enemies = [e_6]
	sicir.set_meta("sicir_collector_stacks", 6) # (1.65 + 1.20) * 1.20 = 3.42
	SicirScript.execute_enhanced_basic(sicir, e_6, bm)
	var dealt_6 := 500000.0 - e_6.stats.hp

	# Отношение 3.42 / 2.65 = 1.2905 (без +20% было бы 2.85 / 2.65 = 1.075)
	if dealt_6 / maxf(1.0, dealt_5) < 1.20:
		return false
	return true

func test_sicir_spd_debuff_no_infinite_stack() -> bool:
	var bm := BattleManager.new()
	var sicir := SicirScript.create_unit(0)
	var mikhail := MikhailScript.create_unit(0)
	var enemy := _make_enemy("boss", 500000.0, 500000.0, true)
	bm.allies = [sicir, mikhail]
	bm.enemies = [enemy]
	bm.phase = BattleManager.Phase.RUNNING

	var base_spd := enemy.stats.get_effective_spd() # 120
	# Прокаем «Стрельбу по коленям» 15 раз подряд — скорость НЕ должна упасть до 1!
	for i in range(15):
		enemy.set_meta("sicir_kneecapping", true)
		SicirScript.on_ally_attacked_enemy(mikhail, enemy, bm, "Basic")

	var debuffed_spd := enemy.stats.get_effective_spd()
	# Ровно -10% от 120 = 108!
	if absf(debuffed_spd - base_spd * 0.90) > 1.5:
		return false

	# После тика хода врага скорость должна полностью восстановиться до 120!
	enemy.set_meta("sicir_spd_debuff_skip_tick", false)
	bm._process_turn_start_statuses(enemy)
	if absf(enemy.stats.get_effective_spd() - base_spd) > 1.0:
		return false
	return true

func test_mikhail_skill_e_single_target() -> bool:
	var bm := BattleManager.new()
	var mikhail := MikhailScript.create_unit(0)
	return bm.get_action_type(mikhail, "skill_e") == "single"

func test_sara_sicir_mikhail_jeff_40_turns_no_stall() -> bool:
	var bm := BattleManager.new()
	var sara := SaraHarbingerScript.create_unit(0)
	var sicir := SicirScript.create_unit(0)
	var mikhail := MikhailScript.create_unit(0)
	var jeff := JeffScript.create_unit(0)
	var e1 := _make_enemy("e1", 900000.0, 900000.0)
	var e2 := _make_enemy("boss", 2000000.0, 2000000.0, true)
	var e3 := _make_enemy("e3", 900000.0, 900000.0)

	bm.allies = [sara, sicir, mikhail, jeff]
	bm.enemies = [e1, e2, e3]
	bm.phase = BattleManager.Phase.RUNNING
	bm.skill_points = 3
	for u in bm.get_all_units():
		u.recalculate_action_value()
		u.action_value = u.base_action_value

	# Эмулируем 45 ходов союзников через AutoBattleAI + методы BattleManager
	for step in range(45):
		var ally: CombatUnit = bm.allies[step % 4]
		bm.current_unit = ally
		bm._waiting_for_player = true

		# Пробуем ульту если готова
		if AutoBattleAI.should_cast_ultimate(ally, bm):
			var u_tgt := AutoBattleAI.pick_ultimate_target(ally, bm)
			ally.energy = 0.0
			bm._execute_ultimate(ally, u_tgt)

		# Выполняем ход Сицир с учётом возможных free_action (конвертация Долга в Коллектор)
		var safety := 0
		while bm._waiting_for_player and bm.current_unit == ally and safety < 10:
			safety += 1
			var dec := AutoBattleAI.decide_turn_action(ally, bm)
			var act := String(dec.get("action", "basic"))
			var tgt: CombatUnit = dec.get("target", null)
			match act:
				"enhanced_basic":
					bm.player_enhanced_basic(tgt)
				"skill":
					bm.player_skill(tgt)
				"skill_e":
					bm.player_skill_e(tgt)
				_:
					bm.player_basic_attack(tgt)

		# Если _waiting_for_player остался true — значит ход завис!
		if bm._waiting_for_player:
			print("    STALL ON: ", ally.id, " step=", step)
			return false

	# Убеждаемся, что скорость босса не упала в 1
	if e2.stats.get_effective_spd() < 80.0:
		return false
	return true

func test_all_41_characters_have_valid_ai_decision() -> bool:
	var bm := BattleManager.new()
	var enemy := _make_enemy("boss", 500000.0, 500000.0, true)
	bm.enemies = [enemy]
	bm.phase = BattleManager.Phase.RUNNING
	bm.skill_points = 3

	var all_chars: Array[Dictionary] = CharacterRegistry.get_available_characters()
	for c_dict in all_chars:
		var cid := String(c_dict.get("id", ""))
		if cid == "":
			continue
		var u: CombatUnit = bm._create_ally_by_id(cid, 0)
		if u == null:
			continue
		bm.allies = [u]
		bm.current_unit = u
		var dec := AutoBattleAI.decide_turn_action(u, bm)
		if not dec.has("action"):
			return false
	return true

func test_special_mechanics_and_controller() -> bool:
	var ctrl := AutoBattleController.new()
	if ctrl == null:
		return false
	ctrl.free()
	return true

func test_arseniy_ult_only_in_new_development() -> bool:
	var bm := BattleManager.new()
	var arseniy: CombatUnit = bm._create_ally_by_id("arseniy", 0)
	var enemy := _make_enemy("boss", 50000.0, 50000.0, true)
	bm.allies = [arseniy]
	bm.enemies = [enemy]
	bm.phase = BattleManager.Phase.RUNNING
	arseniy.energy = arseniy.max_energy

	if AutoBattleAI.should_cast_ultimate(arseniy, bm):
		return false
	arseniy.statuses.new_development_turns = 2
	if not AutoBattleAI.should_cast_ultimate(arseniy, bm):
		return false
	return true

func test_matvey_sg_auto_battle_rimes_hikari_priority() -> bool:
	var bm := BattleManager.new()
	var matvey := MatveySG.create_unit(0)
	var enemy := _make_enemy("boss", 50000.0, 50000.0, true)
	bm.allies = [matvey]
	bm.enemies = [enemy]
	bm.phase = BattleManager.Phase.RUNNING
	bm.skill_points = 3
	matvey.set_meta("memosprites_summoned", true)

	# 1) Rimes active, energy < max -> no switch (pre_skill_e == false), no ult
	matvey.set_meta("active_memosprite", "rimes")
	matvey.energy = 0.0
	if AutoBattleAI.should_cast_ultimate(matvey, bm):
		return false
	var dec_a := AutoBattleAI.decide_turn_action(matvey, bm)
	if bool(dec_a.get("pre_skill_e", false)):
		return false

	# 2) Hikari active, energy < max -> switch back to Rimes (pre_skill_e == true)
	matvey.set_meta("active_memosprite", "hikari")
	var dec_b := AutoBattleAI.decide_turn_action(matvey, bm)
	if not bool(dec_b.get("pre_skill_e", false)):
		return false

	# 3) Rimes active, energy == max -> hold ult & switch to Hikari first (pre_skill_e == true)
	matvey.set_meta("active_memosprite", "rimes")
	matvey.energy = matvey.max_energy
	if AutoBattleAI.should_cast_ultimate(matvey, bm):
		return false
	var dec_c := AutoBattleAI.decide_turn_action(matvey, bm)
	if not bool(dec_c.get("pre_skill_e", false)):
		return false

	# 4) Hikari active, energy == max -> cast ult
	matvey.set_meta("active_memosprite", "hikari")
	if not AutoBattleAI.should_cast_ultimate(matvey, bm):
		return false
	return true

func test_my_favorite_candy_light_cone() -> bool:
	var cone := LightConeRegistry.get_cone("my_favorite_candy")
	if cone.is_empty() or int(cone.get("rarity", 0)) != 5:
		return false
	if not BannerRotationManager.CONE_BANNERS.has("my_favorite_candy"):
		return false

	var bm := BattleManager.new()
	var marina: CombatUnit = bm._create_ally_by_id("marina_sky_guardian", 0)
	var enemy := _make_enemy("boss", 50000.0, 50000.0, true)
	bm.allies = [marina]
	bm.enemies = [enemy]
	bm.phase = BattleManager.Phase.RUNNING

	var base_cd := marina.stats.crit_dmg
	marina.set_meta("light_cone_id", "my_favorite_candy")
	bm._init_light_cone_effects(marina)
	if absf((marina.stats.crit_dmg - base_cd) - 0.40) > 0.001:
		return false

	# Marina (Radiance) + My Favorite Candy => counts as 2 Radiance members
	if bm.get_radiance_count() != 2:
		return false

	bm.set_meta("chosen_star_guide", "marina_sky_guardian")
	var st := BattleInfoProvider.get_statuses_text(marina, bm.allies)
	if not st.contains("Моя любимая конфета (Звёздный проводник)"):
		return false
	return true

func test_matvey_star_guide_bonuses() -> bool:
	var bm := BattleManager.new()
	var matvey := MatveySG.create_unit(0)
	var marina: CombatUnit = bm._create_ally_by_id("marina_sky_guardian", 1)
	var enemy := _make_enemy("boss", 50000.0, 50000.0, true)
	bm.allies = [matvey, marina]
	bm.enemies = [enemy]
	bm.phase = BattleManager.Phase.RUNNING

	var rimes_def := MatveySG.create_rimes_definition(matvey)
	var rimes_sp := MemospriteSystem.summon(matvey, rimes_def, bm)
	bm.memosprites = [rimes_sp]

	var base_memo_atk := bm.get_effective_atk_complete(rimes_sp)
	bm.set_chosen_star_guide("matvey_sky_guardian")
	var buffed_memo_atk := bm.get_effective_atk_complete(rimes_sp)
	if absf((buffed_memo_atk - base_memo_atk) - rimes_sp.stats.atk * 0.30) > 0.5:
		return false

	# 3 Radiance (Matvey + Marina + My Favorite Candy) -> +45% Memosprite ATK
	matvey.set_meta("light_cone_id", "my_favorite_candy")
	var buffed_3_atk := bm.get_effective_atk_complete(rimes_sp)
	if absf((buffed_3_atk - base_memo_atk) - rimes_sp.stats.atk * 0.45) > 0.5:
		return false

	var st := BattleInfoProvider.get_statuses_text(rimes_sp, bm.allies)
	if not st.contains("Звёздный проводник: Матвей • Хранитель небес"):
		return false
	return true
