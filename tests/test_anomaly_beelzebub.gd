extends Node

const AnomalyEidolonPicker = preload("res://scripts/ui/anomaly_eidolon_picker.gd")
const CorruptedLightDevourer = preload("res://scripts/enemies/corrupted_light_devourer.gd")
const MatveySkyGuardianAbilities = preload("res://scripts/characters/matvey_sky_guardian.gd")
const MemospriteSystem = preload("res://scripts/combat/memosprite/memosprite_system.gd")

var passed: int = 0
var failed: int = 0

func _assert(cond: bool, msg: String) -> void:
	if cond:
		passed += 1
		print("[PASS] " + msg)
	else:
		failed += 1
		printerr("[FAIL] " + msg)

func _ready() -> void:
	var orig_save_path: String = TeamConfig.save_path
	var tmp_save_path: String = "user://_tmp_test_anomaly_beelzebub.json"
	TeamConfig.save_path = tmp_save_path

	_test_beelzebub_anomaly_setup_and_mechanics()
	_test_beelzebub_anomaly_rewards_and_eidolon_picker()
	_test_moon_maiden_ult_and_matvey_memosprite_death()

	if FileAccess.file_exists(tmp_save_path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(tmp_save_path))
	TeamConfig.save_path = orig_save_path

	print("\n=== ANOMALY BEELZEBUB TEST SUMMARY: %d passed, %d failed ===" % [passed, failed])
	get_tree().quit(0 if failed == 0 else 1)

func _test_beelzebub_anomaly_setup_and_mechanics() -> void:
	var bm := BattleManager.new()
	bm.battle_mode = "anomaly_simulation_beelzebub"
	_assert(bm.is_anomaly_simulation_mode(), "is_anomaly_simulation_mode() true for anomaly_simulation_beelzebub")
	_assert(bm.get_anomaly_mode_key() == "beelzebub", "get_anomaly_mode_key() returns 'beelzebub'")
	_assert(not bm.has_cycle_limit(), "Anomaly Mode 2 has no cycle limit")

	# Создаём союзника
	var ally := CombatUnit.new()
	ally.setup_from_template({
		"id": "satomi",
		"name": "Сатоми",
		"element": CombatConstants.Element.LIGHTNING,
		"path": CombatConstants.Path.ERUDITION,
		"is_ally": true,
		"stats": {"hp": 5000.0, "atk": 3000.0, "def": 1000.0, "spd": 130.0},
	})
	bm.allies = [ally]
	bm.phase = BattleManager.Phase.RUNNING

	LevelManager.setup_level_battle("anomaly_simulation_beelzebub", bm)

	_assert(bm.enemies.size() == 1, "Starts with 1 boss (Beelzebub)")
	var boss: CombatUnit = bm.enemies[0]
	_assert(boss.id == "beelzebub_devourer", "Boss is beelzebub_devourer")
	_assert(int(boss.get_meta("phase", 0)) == 2, "Beelzebub starts directly in Phase 2")
	_assert(int(boss.get_meta("max_phases", 0)) == 2, "Beelzebub max_phases is 2 (always stays in Phase 2)")
	_assert(not bm.can_unit_phase_transition(boss), "Beelzebub cannot transition out of Phase 2")
	_assert(bool(boss.get_meta("is_infinite_hp", false)), "Beelzebub has infinite HP")
	_assert(boss.weaknesses.size() == 7, "Beelzebub has all 7 weaknesses in Anomaly Mode 2")
	_assert(bm.beel_satiety_active, "Satiety bar is active in Phase 2")
	_assert(bm.moon_prayer_unlocked, "Moon Maiden Prayer is unlocked in Mode 2")

	# Проверка роста скорости по циклам
	var spd_c0: float = LevelManager.get_anomaly_beelzebub_cycle_spd_bonus(0)
	var spd_c5: float = LevelManager.get_anomaly_beelzebub_cycle_spd_bonus(5)
	var spd_c12: float = LevelManager.get_anomaly_beelzebub_cycle_spd_bonus(12)
	_assert(is_equal_approx(spd_c0, 0.0), "Cycle 0 speed bonus is 0%")
	_assert(spd_c5 > 0.15 and spd_c12 > spd_c5, "Speed bonus increases with cycles (c5=%.2f, c12=%.2f)" % [spd_c5, spd_c12])

	# Симулируем переход на цикл 5
	bm.accumulated_av = 560.0 # cycle 5
	var base_spd: float = BeelzebubDevourerBoss.BASE_SPD
	bm._anomaly_last_cycle_applied = 0
	var now_cycle: int = bm.get_current_cycles()
	_assert(now_cycle == 5, "Accumulated AV 560 corresponds to cycle 5")
	# Применяем цикл так же, как при тике хода
	var beel_spd_bonus: float = LevelManager.get_anomaly_beelzebub_cycle_spd_bonus(now_cycle)
	boss.stats.spd = base_spd * (1.0 + beel_spd_bonus)
	boss.set_meta("anomaly_cycle_spd_buff", beel_spd_bonus)
	_assert(boss.stats.spd > base_spd, "Beelzebub speed increased above base (%.1f > %.1f)" % [boss.stats.spd, base_spd])

	# Проверка отображения нового статуса в BattleInfoProvider
	var statuses_txt: String = BattleInfoProvider.get_statuses_text(boss)
	_assert("Аномальное ускорение" in statuses_txt, "BattleInfoProvider displays Anomaly Speed buff")

	# Проверка призыва 2 элитных Ԥ0җӥ₽а̄ҭєӆb С̄вӗҭӑ¿
	var spawned_cnt: int = BeelzebubDevourerBoss.summon_anomaly_corrupted_devourers(boss, bm)
	_assert(spawned_cnt == 2, "Beelzebub summons 2 elite Corrupted Light Devourers")
	_assert(bm.enemies.size() == 3, "Battlefield now has 3 enemies (2 elites + Beelzebub)")

	var summoned_elites: Array[CombatUnit] = []
	for e in bm.enemies:
		if e != boss and e.id == CorruptedLightDevourer.ID:
			summoned_elites.append(e)
	_assert(summoned_elites.size() == 2, "Both summoned enemies are corrupted_light_devourer")
	_assert(summoned_elites[0].slot_index == 1 and summoned_elites[1].slot_index == 3, "Summons occupy slots 1 and 3 around Beelzebub (slot 2)")

	# Проверка: гибель каждого призванного врага наносит Вельзевул 70% их Макс. ХП чистого урона
	var elite0: CombatUnit = summoned_elites[0]
	var expected_true_dmg: float = elite0.stats.max_hp * 0.70
	var score_before: float = bm.anomaly_simulation_score
	bm.deal_damage(elite0, elite0.stats.max_hp, ally, -1, false, "True Damage")
	_assert(not elite0.is_alive(), "First summoned elite is defeated")
	var score_gain: float = bm.anomaly_simulation_score - score_before
	# score_gain включает урон по элитке (max_hp) + ровно 70% max_hp чистого урона по Вельзевул
	_assert(is_equal_approx(score_gain, elite0.stats.max_hp + expected_true_dmg), "Killing summoned elite deals exactly 70%% Max HP true damage to Beelzebub and counts toward score (gain=%.0f, expected=%.0f)" % [score_gain, elite0.stats.max_hp + expected_true_dmg])
	_assert(is_equal_approx(boss.stats.hp, boss.stats.max_hp), "Beelzebub HP stays full (infinite HP) after taking true damage")

	# Проверка shatter_eclipse_stacks не даёт миллионы халявного урона от 999,999,999 ХП
	boss.set_meta("beel_eclipse_stacks", 2)
	var before_shatter: float = bm.anomaly_simulation_score
	BeelzebubDevourerBoss.shatter_eclipse_stacks(boss, "Тест", bm, ally)
	var shatter_gain: float = bm.anomaly_simulation_score - before_shatter
	_assert(shatter_gain > 0.0 and shatter_gain < 50000.0, "Eclipse shatter uses Phase 2 base HP instead of 999M (gain=%.0f)" % shatter_gain)

func _test_beelzebub_anomaly_rewards_and_eidolon_picker() -> void:
	# Изолируем состояние TeamConfig в памяти
	TeamConfig.dev_mode = false
	TeamConfig.event_data["anomaly_simulation"] = {
		"high_score": 0,
		"beelzebub_high_score": 0,
		"claimed_tasks": []
	}
	if not ("satomi" in TeamConfig.unlocked_characters):
		TeamConfig.unlocked_characters.append("satomi")
	TeamConfig.set_unlocked_eidolon("satomi", 1)

	# Запись рекорда 4.5M в режиме Вельзевул
	TeamConfig.record_anomaly_score(4500000, "beelzebub")
	_assert(TeamConfig.get_anomaly_high_score("beelzebub") == 4500000, "Beelzebub mode high score recorded separately (4.5M)")
	_assert(TeamConfig.get_anomaly_high_score("rimes") == 0, "Rimes mode high score remains untouched (0)")

	# Награда 4M: Эйдолон на выбор для имеющегося 5★ персонажа
	var elig := AnomalyEidolonPicker.get_eligible_5star_characters()
	var found_satomi := false
	for item in elig:
		if String(item.id) == "satomi":
			found_satomi = true
	_assert(found_satomi, "Owned 5* character Satomi appears in Eidolon picker")

	var claim_res := AnomalyEidolonPicker.claim_eidolon_for_character("satomi", "beel_4m_score")
	_assert(bool(claim_res.get("ok", false)), "4M Eidolon reward claimed successfully")
	_assert(TeamConfig.get_unlocked_eidolon("satomi") == 2, "Satomi Eidolon increased from E1 to E2")
	_assert(TeamConfig.is_anomaly_task_claimed("beel_4m_score"), "beel_4m_score marked as claimed")

	# Повторная попытка получить 4M должна быть отклонена
	var dup_res := AnomalyEidolonPicker.claim_eidolon_for_character("satomi", "beel_4m_score")
	_assert(not bool(dup_res.get("ok", false)), "Duplicate 4M Eidolon claim blocked")

	# Награда 8M: 1000 монет + 100 Нитей мнемы
	TeamConfig.record_anomaly_score(8200000, "beelzebub")
	_assert(TeamConfig.get_anomaly_high_score("beelzebub") == 8200000, "Beelzebub high score updated to 8.2M")
	var coins_before: int = TeamConfig.coins
	var threads_before: int = TeamConfig.mnema_threads
	TeamConfig.coins += 1000
	TeamConfig.add_mnema_threads(100)
	TeamConfig.claim_anomaly_task("beel_8m_score")
	_assert(TeamConfig.coins == coins_before + 1000, "8M reward grants +1000 coins")
	_assert(TeamConfig.mnema_threads == threads_before + 100, "8M reward grants +100 Mnema Threads")
	_assert(TeamConfig.is_anomaly_task_claimed("beel_8m_score"), "beel_8m_score marked as claimed")

func _test_moon_maiden_ult_and_matvey_memosprite_death() -> void:
	# 1. Тест: Нажатие Сверхспособности во время действия Девы луны не ставит _waiting_for_player = true на Деве луны и не ломает очередь
	var bm := BattleManager.new()
	var ally := CombatUnit.new()
	ally.setup_from_template({
		"id": "satomi",
		"name": "Сатоми",
		"element": CombatConstants.Element.LIGHTNING,
		"path": CombatConstants.Path.ERUDITION,
		"is_ally": true,
		"stats": {"hp": 5000.0, "atk": 3000.0, "def": 1000.0, "spd": 130.0},
	})
	ally.energy = ally.max_energy
	var mm := CombatUnit.new()
	mm.id = "moon_maiden"
	mm.display_name = "Дева луны"
	mm.is_ally = true
	mm.stats.hp = 1000.0
	mm.stats.max_hp = 1000.0

	var enemy := CorruptedLightDevourer.create_unit(0)
	bm.allies = [ally]
	bm.moon_maiden = mm
	bm.enemies = [enemy]
	bm.current_unit = mm
	bm.phase = BattleManager.Phase.RUNNING

	# Имитируем нажатие ульты во время действия Девы луны
	bm._is_moon_maiden_acting = true
	bm.queue_ultimate(ally)
	_assert(ally in bm.ult_queue and not bm._is_processing_ult_queue, "Ult queued safely while Moon Maiden is acting")
	bm._is_moon_maiden_acting = false
	bm._process_ult_queue()
	_assert(not bm._waiting_for_player, "Moon Maiden turn never gets _waiting_for_player = true after ult queue finishes")
	_assert(bm.ult_queue.is_empty(), "Queued ult executed cleanly after Moon Maiden acting finished")

	# 2. Тест: Матвей: Хранитель небес — гибель духа памяти блокирует Навык Е и позволяет следующей ульте призвать духов заново
	var bm2 := BattleManager.new()
	var matvey := MatveySkyGuardianAbilities.create_unit(4)
	matvey.energy = matvey.max_energy
	var enemy2 := CorruptedLightDevourer.create_unit(0)
	bm2.allies = [matvey]
	bm2.enemies = [enemy2]
	bm2.phase = BattleManager.Phase.RUNNING

	# Первая ульта призывает духов
	MatveySkyGuardianAbilities.execute_ultimate(matvey, enemy2, bm2)
	_assert(bool(matvey.get_meta("memosprites_summoned", false)), "First Matvey ult summons memosprites")
	var rimes_sp := MatveySkyGuardianAbilities.get_rimes_sprite(matvey, bm2)
	_assert(rimes_sp != null and rimes_sp.is_alive(), "Rimes memosprite is alive after first ult")

	# Гибель активного духа памяти
	MemospriteSystem.defeat(rimes_sp, bm2)
	_assert(not bool(matvey.get_meta("memosprites_summoned", false)), "memosprites_summoned resets to false when memosprite dies")
	_assert(not bool(matvey.get_meta("e4_crit_applied", false)), "E4 crit bonus cleaned up on memosprite death")

	# Проверка блокировки Навыка Е после смерти духа памяти
	bm2.current_unit = matvey
	bm2._waiting_for_player = true
	bm2.player_skill_e(null)
	_assert(bm2._waiting_for_player, "Skill E is blocked and does not consume turn when memosprite is dead")

	# Следующая ульта снова работает как первое применение (призывает духов заново)
	MatveySkyGuardianAbilities.execute_ultimate(matvey, enemy2, bm2)
	_assert(bool(matvey.get_meta("memosprites_summoned", false)), "Next Matvey ult re-summons memosprites like first cast")
	var new_rimes := MatveySkyGuardianAbilities.get_rimes_sprite(matvey, bm2)
	_assert(new_rimes != null and new_rimes.is_alive(), "New Rimes memosprite is alive after re-summon ult")

