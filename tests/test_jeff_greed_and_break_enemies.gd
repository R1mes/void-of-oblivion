extends Node

const JeffGreedBoss = preload("res://scripts/enemies/jeff_greed_boss.gd")
const JeffGreedBossVFX = preload("res://scripts/ui/jeff_greed_boss_vfx.gd")
const WrongSurvivorEnemy = preload("res://scripts/enemies/wrong_survivor.gd")
const CorruptedLightDevourerEnemy = preload("res://scripts/enemies/corrupted_light_devourer.gd")
const BattleInfoProviderScript = preload("res://scripts/ui/battle_info_provider.gd")
const SkinShopUIScript = preload("res://scripts/ui/skin_shop_ui.gd")
const SkinRegistryScript = preload("res://scripts/data/skin_registry.gd")
const SatomiScript = preload("res://scripts/characters/satomi.gd")

var _failed: int = 0
var _passed: int = 0
var _orig_save_path: String = ""


func _ready() -> void:
	_orig_save_path = TeamConfig.save_path
	TeamConfig.save_path = "user://_tmp_test_jeff_greed_and_break.json"
	TeamConfig.is_test_mode_battle = true

	print("=== START: Test Skin Details Modal + Jeff Greed Boss Squad + Break Enemies ===")
	test_1_skin_details_modal_wide_16_9()
	test_2_jeff_squad_formation_and_shared_hp()
	test_3_state_switching_and_minion_thresholds()
	test_4_jeff_and_gang_skills_both_states()
	test_5_sara_heart_in_mouth_caress_synergy()
	test_6_phase_2_chorus_event_and_break_delay()
	test_7_wrong_survivor_and_corrupted_light_devourer()
	test_8_info_provider_vfx_and_battle_scene_compile()

	if FileAccess.file_exists("user://_tmp_test_jeff_greed_and_break.json"):
		DirAccess.remove_absolute(ProjectSettings.globalize_path("user://_tmp_test_jeff_greed_and_break.json"))
	TeamConfig.save_path = _orig_save_path

	print("=== SUMMARY: %d passed, %d failed ===" % [_passed, _failed])
	if _failed == 0:
		print("[PASS] ALL SKIN MODAL, JEFF GREED BOSS & BREAK ENEMIES TESTS PASSED!")
		get_tree().quit(0)
	else:
		printerr("[FAIL] %d assertions failed!" % _failed)
		get_tree().quit(1)


func _assert(cond: bool, msg: String) -> void:
	if cond:
		_passed += 1
	else:
		_failed += 1
		printerr("  [FAIL] " + msg)


func _make_bm(ally_ids: Array, enemy_ids: Array) -> BattleManager:
	var bm := BattleManager.new()
	add_child(bm)
	var team_data: Array = []
	for id in ally_ids:
		team_data.append({"id": id, "eidolon": 0, "light_cone": "", "relics": {}})
	TeamConfig.enemy_members = []
	for eid in enemy_ids:
		TeamConfig.enemy_members.append({"id": eid})
	TeamConfig.battle_mode = "free"
	bm.start_battle(team_data, "")
	return bm


func test_1_skin_details_modal_wide_16_9() -> void:
	var skins := SkinRegistryScript.get_all_skins()
	_assert(not skins.is_empty(), "SkinRegistry has skins")
	var host := Control.new()
	add_child(host)
	SkinShopUIScript.show_skin_details_modal(host, skins[0])

	var canvas: CanvasLayer = null
	for c in host.get_children():
		if c is CanvasLayer:
			canvas = c as CanvasLayer
			break
	_assert(canvas != null, "Skin details modal CanvasLayer created")
	if canvas != null:
		var found_panel: PanelContainer = null
		var found_art: Panel = null
		for n in canvas.find_children("*", "", true, false):
			if n is PanelContainer and (n as PanelContainer).custom_minimum_size.x >= 1500.0:
				found_panel = n as PanelContainer
			elif n is Panel and not (n is PanelContainer) and (n as Panel).custom_minimum_size.x >= 1200.0:
				found_art = n as Panel
		_assert(found_panel != null, "Wide modal panel (>=1500px) created")
		_assert(found_art != null, "Wide splash art frame (>=1200px) created")
		if found_art != null:
			var ratio: float = found_art.custom_minimum_size.x / found_art.custom_minimum_size.y
			_assert(absf(ratio - (16.0 / 9.0)) < 0.01, "Splash art frame is exact 16:9 without top/bottom letterbox bars")
		var tex := SkinRegistryScript.load_skin_texture(String(skins[0].get("id", "")))
		SkinShopUIScript.show_skin_fullscreen_splash(canvas, tex, "Тест", Color.GOLD)
		_assert(canvas.get_child_count() >= 2, "Fullscreen splash overlay opens cleanly")
	host.queue_free()


func test_2_jeff_squad_formation_and_shared_hp() -> void:
	var bm := _make_bm(["satomi", "sara_harbinger", "marina_sky_guardian", "dyad"], ["jeff_greed_boss"])
	_assert(bm.enemies.size() == 5, "Spawning jeff_greed_boss builds full 5-enemy gang formation")
	_assert(bm.enemies[0].id == "jeff_gang_soloist", "Slot 0 is Soloist 1")
	_assert(bm.enemies[1].id == "jeff_gang_beauty", "Slot 1 is Beauty")
	_assert(bm.enemies[2].id == "jeff_greed_boss", "Slot 2 (center) is Jeff Greed Boss")
	_assert(bm.enemies[3].id == "jeff_gang_bruiser", "Slot 3 is Bruiser")
	_assert(bm.enemies[4].id == "jeff_gang_soloist", "Slot 4 is Soloist 2")

	var jeff := bm.enemies[2]
	_assert(absf(jeff.max_toughness - 140.0) < 0.1, "Jeff max toughness is 140")
	_assert(absf(bm.enemies[1].max_toughness - 60.0) < 0.1, "Minions max toughness is 60")
	_assert(CombatConstants.Element.IMAGINARY in jeff.weaknesses and CombatConstants.Element.LIGHTNING in jeff.weaknesses and CombatConstants.Element.PHYSICAL in jeff.weaknesses, "Jeff has Imaginary, Lightning, Physical weaknesses")

	var start_hp: float = jeff.stats.hp
	bm.start_attack_action()
	bm.deal_damage(bm.enemies[0], 50000.0, bm.allies[0], CombatConstants.Element.LIGHTNING, false)
	bm.finish_attack_action()

	for i in range(5):
		_assert(absf(bm.enemies[i].stats.hp - bm.enemies[0].stats.hp) < 1.0, "Shared HP synced on slot %d" % i)
	_assert(jeff.stats.hp < start_hp - 10000.0, "Hitting Soloist reduced Jeff's shared HP pool")
	bm.queue_free()


func test_3_state_switching_and_minion_thresholds() -> void:
	var bm := _make_bm(["satomi", "sara_harbinger"], ["jeff_greed_boss"])
	var beauty := bm.enemies[1]
	var bruiser := bm.enemies[3]
	var jeff := bm.enemies[2]

	_assert(JeffGreedBoss.is_in_excitement(beauty), "Beauty starts in Excitement")
	_assert(JeffGreedBoss.is_in_excitement(bruiser), "Bruiser starts in Excitement")

	# 1 удар по Красотке -> сразу Ласки
	bm.start_attack_action()
	bm.deal_damage(beauty, 5000.0, bm.allies[0], CombatConstants.Element.LIGHTNING, false)
	bm.finish_attack_action()
	_assert(JeffGreedBoss.is_in_caress(beauty), "1 hit flips Beauty from Excitement to Caress")

	# Повторный удар в Ласках НЕ переводит обратно в Возбуждение
	bm.start_attack_action()
	bm.deal_damage(beauty, 5000.0, bm.allies[0], CombatConstants.Element.LIGHTNING, false)
	bm.finish_attack_action()
	_assert(JeffGreedBoss.is_in_caress(beauty), "Repeated hit in Caress does NOT flip Beauty back to Excitement")

	# Громиле нужно 2 удара; при переходе на 2-м ударе он снижает стойкость Джеффа на 15
	var jeff_tgh_before: float = jeff.toughness
	bm.start_attack_action()
	bm.deal_damage(bruiser, 5000.0, bm.allies[0], CombatConstants.Element.PHYSICAL, false)
	bm.finish_attack_action()
	_assert(JeffGreedBoss.is_in_excitement(bruiser) and int(bruiser.get_meta("jeff_cur_hits", 0)) == 1, "1st hit on Bruiser increments hit counter (1/2) without flipping yet")

	bm.start_attack_action()
	bm.deal_damage(bruiser, 5000.0, bm.allies[0], CombatConstants.Element.PHYSICAL, false)
	bm.finish_attack_action()
	_assert(JeffGreedBoss.is_in_caress(bruiser), "2nd hit flips Bruiser to Caress")
	_assert(absf(jeff.toughness - (jeff_tgh_before - 15.0)) < 0.1, "Bruiser flipping to Caress shaves 15 Toughness off Jeff")
	bm.queue_free()


func test_4_jeff_and_gang_skills_both_states() -> void:
	var bm := _make_bm(["satomi", "sara_harbinger"], ["jeff_greed_boss"])
	var sol := bm.enemies[0]
	var beauty := bm.enemies[1]
	var jeff := bm.enemies[2]
	var bruiser := bm.enemies[3]
	var ally0 := bm.allies[0]
	for a in bm.allies:
		a.stats.max_hp = 50000.0
		a.stats.hp = 50000.0

	# Джефф в Возбуждении: Умение 3 (Взрыв) и Умение 1 (AoE +20 ЭН)
	ally0.energy = 0.0
	JeffGreedBoss.execute_turn(jeff, bm.allies, bm) # Blast (+10 EN)
	_assert(ally0.energy >= 10.0, "Jeff Blast in Excitement restores +10 Energy to hit ally")
	var e_before_aoe: float = ally0.energy
	JeffGreedBoss.execute_turn(jeff, bm.allies, bm) # AoE (+20 EN)
	_assert(ally0.energy >= e_before_aoe + 19.9, "Jeff AoE in Excitement restores +20 Energy to hit allies")

	# Джефф в Ласках: Умение 4 (+20% СА всем союзникам +10 ЭН -> возврат в Возбуждение)
	var base_eff_atk: float = bm.get_effective_atk_complete(ally0)
	JeffGreedBoss.set_unit_state(jeff, JeffGreedBoss.STATE_CARESS, bm)
	JeffGreedBoss.execute_turn(jeff, bm.allies, bm)
	_assert(int(ally0.get_meta("jeff_caress_atk_stacks", 0)) == 1, "Jeff Skill 4 in Caress grants +20% ATK stack to player allies")
	_assert(bm.get_effective_atk_complete(ally0) > base_eff_atk * 1.10, "Effective ATK reflects Jeff's Caress ATK buff")
	_assert(BattleInfoProviderScript.get_unit_effective_atk_static(ally0, bm.allies) > base_eff_atk * 1.10, "BattleInfoProvider reflects Jeff's Caress ATK buff")
	_assert(JeffGreedBoss.is_in_excitement(jeff), "Jeff returns to Excitement after acting in Caress")

	# Джефф в Ласках (2-я ротация): Умение 2 («Веселье за кулисами») переводит себя и соратника в Возбуждение с баффом
	JeffGreedBoss.set_unit_state(jeff, JeffGreedBoss.STATE_CARESS, bm)
	JeffGreedBoss.set_unit_state(beauty, JeffGreedBoss.STATE_CARESS, bm)
	JeffGreedBoss.execute_turn(jeff, bm.allies, bm)
	_assert(JeffGreedBoss.is_in_excitement(jeff) and int(jeff.get_meta("jeff_backstage_fun_turns", 0)) > 0, "Jeff Skill 2 grants Backstage Fun and switches to Excitement")

	# Красотка в Ласках: продвигает союзников на 50%
	ally0.action_value = 80.0
	ally0.base_action_value = 100.0
	JeffGreedBoss.set_unit_state(beauty, JeffGreedBoss.STATE_CARESS, bm)
	JeffGreedBoss.execute_beauty_turn(beauty, bm.allies, bm)
	_assert(ally0.action_value <= 30.1 and JeffGreedBoss.is_in_excitement(beauty), "Beauty in Caress advances player allies by 50% and flips to Excitement")

	# Громила: Возбуждение (-2 ОН) и Ласки (+2 ОН)
	bm.skill_points = 3
	JeffGreedBoss.set_unit_state(bruiser, JeffGreedBoss.STATE_EXCITEMENT, bm)
	JeffGreedBoss.execute_bruiser_turn(bruiser, bm.allies, bm)
	_assert(bm.skill_points == 1, "Bruiser in Excitement drains 2 Skill Points")
	JeffGreedBoss.set_unit_state(bruiser, JeffGreedBoss.STATE_CARESS, bm)
	JeffGreedBoss.execute_bruiser_turn(bruiser, bm.allies, bm)
	_assert(bm.skill_points == 3 and JeffGreedBoss.is_in_excitement(bruiser), "Bruiser in Caress restores +2 Skill Points and flips to Excitement")

	# Солист: Возбуждение (-40 ЭН после квантового удара) и Ласки (+60 ЭН союзнику)
	ally0.energy = 50.0
	JeffGreedBoss.set_unit_state(sol, JeffGreedBoss.STATE_EXCITEMENT, bm)
	JeffGreedBoss.execute_soloist_turn(sol, bm.allies, bm)
	_assert(ally0.energy <= 25.0, "Soloist in Excitement drains 40 Energy (50 + hit energy - 40)")
	var e_after_drain: float = ally0.energy
	bm.allies[1].energy = bm.allies[1].max_energy
	JeffGreedBoss.set_unit_state(sol, JeffGreedBoss.STATE_CARESS, bm)
	JeffGreedBoss.execute_soloist_turn(sol, bm.allies, bm)
	_assert(absf(ally0.energy - minf(ally0.max_energy, e_after_drain + 60.0)) < 0.5 and JeffGreedBoss.is_in_excitement(sol), "Soloist in Caress restores +60 Energy to ally needing energy")
	bm.queue_free()


func test_5_sara_heart_in_mouth_caress_synergy() -> void:
	var bm := _make_bm(["sara_harbinger", "satomi"], ["jeff_greed_boss"])
	var bruiser := bm.enemies[3]
	bm.skill_points = 1
	JeffGreedBoss.set_unit_state(bruiser, JeffGreedBoss.STATE_CARESS, bm)
	bruiser.set_meta("sara_heart_in_mouth", true)
	bm._execute_enemy_turn(bruiser)
	_assert(bm.skill_points == 3, "Gang member in Caress advanced with Sara's Heart-in-Mouth still bestows +2 SP gift to player!")
	bm.queue_free()


func test_6_phase_2_chorus_event_and_break_delay() -> void:
	var bm := _make_bm(["satomi", "sara_harbinger"], ["jeff_greed_boss"])
	var sol := bm.enemies[0]
	var jeff := bm.enemies[2]

	# Опускаем общее ХП до 0 ударом по Солисту в 1-й фазе -> переход всей банды во 2-ю фазу!
	bm.start_attack_action()
	bm.deal_damage(sol, jeff.stats.max_hp + 50000.0, bm.allies[0], CombatConstants.Element.LIGHTNING, false)
	bm.finish_attack_action()

	_assert(int(jeff.get_meta("phase", 1)) == 2, "Killing shared HP pool via minion transitions Jeff to Phase 2")
	_assert(jeff.is_alive() and sol.is_alive() and absf(sol.stats.hp - jeff.stats.hp) < 1.0, "All 5 gang members alive with full shared Phase 2 HP")
	_assert(bm.jeff_chorus_unit != null and (bm.jeff_chorus_unit in bm.get_all_units()), "Phase 2 spawns Chorus event unit on Action Order Bar")

	# Пробитие уязвимости члена банды задерживает «Припев» на 25% и даёт заряды Таланта Сатоми
	var chorus_av_before: float = bm.jeff_chorus_unit.action_value
	var satomi_charges_before: int = int(bm.allies[0].get_meta("satomi_talent_charges", 0))
	bm._last_attacker = bm.allies[0]
	ToughnessSystem.apply_weakness_hit(bm.allies[0], sol, bm, 10.0, true)
	_assert(sol.statuses.toughness_broken, "Soloist toughness broken")
	_assert(bm.jeff_chorus_unit.action_value > chorus_av_before + 10.0, "Breaking gang member delays Chorus event by 25%")
	_assert(int(bm.allies[0].get_meta("satomi_talent_charges", 0)) > satomi_charges_before, "Satomi gains Talent charge from breaking gang member")

	# Срабатывание «Припева» («Рваные ноты»): снимает пробитие и контроль, всех переводит в Возбуждение
	jeff.statuses.skip_next_turn = true
	JeffGreedBoss.set_unit_state(bm.enemies[1], JeffGreedBoss.STATE_CARESS, bm)
	JeffGreedBoss.execute_chorus_turn(bm.jeff_chorus_unit, bm)
	_assert(not sol.statuses.toughness_broken and absf(sol.toughness - sol.max_toughness) < 0.1, "Chorus restores toughness & removes break from gang")
	_assert(not jeff.statuses.skip_next_turn, "Chorus cleanses CC from gang")
	_assert(JeffGreedBoss.is_in_excitement(bm.enemies[1]), "Chorus switches all gang members into Excitement")
	bm.queue_free()


func test_7_wrong_survivor_and_corrupted_light_devourer() -> void:
	var bm := _make_bm(["satomi", "sara_harbinger"], ["wrong_survivor", "corrupted_light_devourer"])
	var wrong := bm.enemies[0]
	var corr := bm.enemies[1]
	var satomi := bm.allies[0]

	_assert(wrong.id == "wrong_survivor" and not wrong.is_elite, "Wrong Survivor created as Normal enemy")
	_assert(corr.id == "corrupted_light_devourer" and corr.is_elite and SatomiScript.is_elite_or_boss(corr), "Corrupted Light Devourer created as Elite enemy recognized by Satomi Trace 3")
	_assert(int(corr.get_meta("corrupted_glitch_stacks", 0)) == 4, "Corrupted Light Devourer starts with 4 Glitch Shell stacks")

	# Удар Сатоми по стойкости сбивает стак Глитч-панциря и даёт +6 энергии
	satomi.energy = 0.0
	bm._last_attacker = satomi
	ToughnessSystem.apply_weakness_hit(satomi, corr, bm, 1.0)
	_assert(int(corr.get_meta("corrupted_glitch_stacks", 0)) == 3, "Toughness hit removes 1 Glitch Shell stack")
	_assert(satomi.energy >= 5.9, "Toughness hit on Glitch Shell grants +6 Energy to attacker")

	# Пробитие Неправильного: цепной урон стойкости соседу + +35% Break vuln
	var corr_tgh_before: float = corr.toughness
	ToughnessSystem.apply_weakness_hit(satomi, wrong, bm, 10.0, true)
	_assert(wrong.statuses.toughness_broken, "Wrong Survivor broken")
	_assert(corr.toughness <= corr_tgh_before - 14.9, "Wrong Survivor break explodes for -15 Toughness on adjacent enemy")
	_assert(DamageCalculator.get_break_vuln_bonus(wrong) >= 0.35, "Broken Wrong Survivor has +35% Break/Super Break vulnerability")

	# Пробитие Ԥ0җӥ₽а̄ҭєӆb С̄вӗҭӑ¿: сгорают все стаки Глитч-панциря, Коллапс кода +45% Break vuln
	ToughnessSystem.apply_weakness_hit(satomi, corr, bm, 15.0, true)
	_assert(corr.statuses.toughness_broken and int(corr.get_meta("corrupted_glitch_stacks", 0)) == 0, "Corrupted Light Devourer broken & Glitch Shell shattered")
	_assert(bool(corr.get_meta("corrupted_code_collapse", false)) and DamageCalculator.get_break_vuln_bonus(corr) >= 0.45, "Code Collapse grants +45% Break/Super Break vulnerability")

	WrongSurvivorEnemy.execute_turn(wrong, bm.allies, bm)
	corr.statuses.clear_break_phase()
	CorruptedLightDevourerEnemy.execute_turn(corr, bm.allies, bm)
	_assert(int(corr.get_meta("corrupted_glitch_stacks", 0)) == 4, "Corrupted Light Devourer reloads 4 Glitch Shell stacks upon recovering from break")
	bm.queue_free()


func test_8_info_provider_vfx_and_battle_scene_compile() -> void:
	var bm := _make_bm(["satomi"], ["jeff_greed_boss"])
	for u in bm.enemies:
		var sk := BattleInfoProviderScript.get_skills_text(u)
		var bd := BattleInfoProviderScript.get_statuses_text(u, bm.allies)
		_assert(sk != "Нет данных о способностях." and sk.length() > 80, "Skills text registered for " + u.id)
		_assert(bd.contains("Общая шкала HP"), "Buffs/debuffs info displays Shared HP & state for " + u.id)

	var ws := WrongSurvivorEnemy.create_unit()
	var cld := CorruptedLightDevourerEnemy.create_unit()
	_assert(BattleInfoProviderScript.get_skills_text(ws).contains("Корка Антиматерии"), "Skills text registered for wrong_survivor")
	_assert(BattleInfoProviderScript.get_skills_text(cld).contains("Глитч-панциря"), "Skills text registered for corrupted_light_devourer")

	var vfx := JeffGreedBossVFX.new()
	add_child(vfx)
	vfx.sync_from_battle(bm)
	vfx.trigger_phase_2_spotlight()
	vfx.trigger_ragged_notes_flash()
	_assert(vfx.visible, "JeffGreedBossVFX syncs and renders cleanly")
	vfx.queue_free()

	var battle_scene: PackedScene = load("res://scenes/battle/battle.tscn")
	_assert(battle_scene != null, "battle.tscn compiles and loads cleanly")
	bm.queue_free()
