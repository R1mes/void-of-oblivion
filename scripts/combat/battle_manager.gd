class_name BattleManager
extends Node

const StellarAssimilationManager = preload("res://scripts/combat/stellar_assimilation_manager.gd")
const DailyQuestManager = preload("res://scripts/combat/daily_quest_manager.gd")
const CandyPartyManager = preload("res://scripts/combat/candy_party_manager.gd")

const ServerVirus = preload("res://scripts/enemies/server_virus.gd")
const OrthoMutant = preload("res://scripts/enemies/ortho_mutant.gd")
const Infected = preload("res://scripts/enemies/infected.gd")
const CitadelCleaner = preload("res://scripts/enemies/citadel_cleaner.gd")
const OrtofetaminHorror = preload("res://scripts/enemies/ortofetamin_horror.gd")
const ShojiVz = preload("res://scripts/enemies/shoji_vz.gd")
const VelzebulBoss = preload("res://scripts/enemies/velzebul_boss.gd")
const RimesFinalBoss = preload("res://scripts/enemies/rimes_final_boss.gd")
const AntimatterSlave = preload("res://scripts/enemies/antimatter_slave.gd")
const Insurgent = preload("res://scripts/enemies/insurgent.gd")
const KyleRebelLeader = preload("res://scripts/enemies/kyle_rebel_leader.gd")
const PhantomMnemoglyph = preload("res://scripts/enemies/phantom_mnemoglyph.gd")
const EchoDevourer = preload("res://scripts/enemies/echo_devourer.gd")
const CryptKeeperWraith = preload("res://scripts/enemies/crypt_keeper_wraith.gd")
const ChronomasterBoss = preload("res://scripts/enemies/chronomaster_boss.gd")
const BlotEnemy = preload("res://scripts/enemies/blot.gd")
const DistortedMoleEnemy = preload("res://scripts/enemies/distorted_mole.gd")
const HaetteTownBandit = preload("res://scripts/enemies/haette_town_bandit.gd")
const DistortionBoss = preload("res://scripts/enemies/distortion_boss.gd")
const LightThiefEnemy = preload("res://scripts/enemies/light_thief.gd")
const EmpyreanMannequinEnemy = preload("res://scripts/enemies/empyrean_mannequin.gd")
const TutorialEliteEnemy = preload("res://scripts/enemies/tutorial_elite.gd")
const BeelzebubDevourerBoss = preload("res://scripts/enemies/beelzebub_devourer.gd")
const EmpyreanSpiritDotsevaBoss = preload("res://scripts/enemies/empyrean_spirit_dotseva.gd")
const JeffGreedBoss = preload("res://scripts/enemies/jeff_greed_boss.gd")
const WrongSurvivorEnemy = preload("res://scripts/enemies/wrong_survivor.gd")
const EmpyreanSoldierEnemy = preload("res://scripts/enemies/empyrean_soldier.gd")
const MarcoEmpyreanBerserker = preload("res://scripts/enemies/marco_empyrean_berserker.gd")
const CorruptedLightDevourerEnemy = preload("res://scripts/enemies/corrupted_light_devourer.gd")
const YourMemories = preload("res://scripts/enemies/your_memories.gd")
const VoidPaws = preload("res://scripts/enemies/void_paws.gd")
const LenskayaAntimatterAbilities = preload("res://scripts/characters/lenskaya_antimatter.gd")
const VelzebulAbilities = preload("res://scripts/characters/velzebul.gd")
const MarinaSkyGuardianAbilities = preload("res://scripts/characters/marina_sky_guardian.gd")
const LenskayaSkyGuardianAbilities = preload("res://scripts/characters/lenskaya_sky_guardian.gd")
const RimesAscensionAbilities = preload("res://scripts/characters/rimes_ascension.gd")
const SanguiniaAbilities = preload("res://scripts/characters/sanguinia.gd")
const KaoriSkyGuardianAbilities = preload("res://scripts/characters/kaori_sky_guardian.gd")
const PusenkovSkyGuardianAbilities = preload("res://scripts/characters/pusenkov_sky_guardian.gd")
const DyadAbilities = preload("res://scripts/characters/dyad.gd")
const SicirAbilities = preload("res://scripts/characters/sicir.gd")
const MikhailAbilities = preload("res://scripts/characters/mikhail.gd")
const SaraHarbingerAbilities = preload("res://scripts/characters/sara_harbinger.gd")
const SatomiAbilities = preload("res://scripts/characters/satomi.gd")
const JeffLightDevourerAbilities = preload("res://scripts/characters/jeff_light_devourer.gd")
const MusienkoLightDevourerAbilities = preload("res://scripts/characters/musienko_light_devourer.gd")
const NaamaLightDevourerAbilities = preload("res://scripts/characters/naama_light_devourer.gd")
const DanilLightDevourerAbilities = preload("res://scripts/characters/danil_light_devourer.gd")
const DotsevaSkyGuardianAbilities = preload("res://scripts/characters/dotseva_sky_guardian.gd")
const MatveySkyGuardianAbilities = preload("res://scripts/characters/matvey_sky_guardian.gd")
const MatveyAdminAbilities = preload("res://scripts/characters/matvey_admin.gd")
const LenskayaAdminAbilities = preload("res://scripts/characters/lenskaya_admin.gd")
const RimesAdminAbilities = preload("res://scripts/characters/rimes_admin.gd")
const SkinRegistry = preload("res://scripts/data/skin_registry.gd")
const MemoryHallManager = preload("res://scripts/combat/memory_hall_manager.gd")
const PureFictionManager = preload("res://scripts/combat/pure_fiction_manager.gd")
const BattleRecorderScript = preload("res://scripts/combat/battle_recorder.gd")

signal battle_started
signal turn_started(unit: CombatUnit)
signal turn_ended(unit: CombatUnit)
signal skill_points_changed(points: int)
signal battle_ended(victory: bool)
signal log_added(message: String)
signal action_order_changed
signal unit_updated(unit: CombatUnit)
signal arya_changed(active: bool, remaining: float)
signal combat_text_spawned(unit: CombatUnit, text: String, color: Color, tag: String, is_crit: bool)
signal ult_targeting_requested(unit: CombatUnit)
signal ultimate_started(unit: CombatUnit)
signal ult_queue_finished
signal enemies_reshuffled
signal screen_impact_requested(color: Color, intensity: float)
signal xaeroh_changed(current_xaeroh: int)
signal black_hole_absorption_changed(stacks: int)
signal lenskaya_am_followup_ult_requested(unit: CombatUnit)
signal lenskaya_am_supernova_vfx_requested(attacker: CombatUnit, target: CombatUnit)
signal lenskaya_am_keeper_q_vfx_requested(attacker: CombatUnit, targets: Array)
signal lenskaya_am_warrior_q_vfx_requested(attacker: CombatUnit, target: CombatUnit, is_from_inverted: bool)
signal lenskaya_am_warrior_e_slash_requested(attacker: CombatUnit)
signal lenskaya_am_inverted_exit_requested(attacker: CombatUnit)
signal chorus_charges_changed(charges: int, unlocked: bool)
signal chorus_activated(chosen_ally: CombatUnit)
signal beel_satiety_changed(value: float, delta_change: float, active: bool)
signal beel_satiety_zero_defeat()
signal moon_prayer_charges_changed(charges: int, unlocked: bool)
signal moon_prayer_activated()
signal beel_sacrifice_requested(boss: CombatUnit, candidates: Array)
signal moon_maiden_hits_changed(hits: int)
signal jeff_chorus_triggered
signal boss_phase_changed(boss_unit: CombatUnit, new_phase: int)
signal memory_hall_wave_advanced(wave: int, total_waves: int)
signal memory_hall_half1_cleared(spent_cycles: int, remaining_cycles: int)
signal memory_hall_turbulence_charges_changed(charges: int)
signal memory_hall_turbulence_triggered(total_damage: float, hits_count: int)
signal pure_fiction_score_changed(current_score: int, max_score: int)
signal pure_fiction_grit_changed(current_grit: int, is_surge: bool)
signal pure_fiction_surge_triggered()
signal pure_fiction_half1_cleared(score1: int)
signal pure_fiction_wave_advanced(wave: int, total_waves: int)
signal pure_fiction_enemy_respawned(slot_idx: int, old_enemy: CombatUnit, new_enemy: CombatUnit)
signal anomaly_score_changed(score: float)
signal navigational_signal_vfx_requested(milena: CombatUnit, katarina: CombatUnit)
signal stellar_assimilation_wave_advanced(wave: int, total_waves: int)
signal candy_party_wave_advanced(wave: int, total_waves: int)
signal candy_party_state_changed(state: Dictionary)
signal candy_party_effect_triggered(effect_id: String, payload: Dictionary)
signal sara_rimes_copy_requested(rimes_unit: CombatUnit)

enum Phase { SETUP, RUNNING, VICTORY, DEFEAT }

var phase: Phase = Phase.SETUP
var battle_recorder: RefCounted = null
var allies: Array[CombatUnit] = []
var enemies: Array[CombatUnit] = []
var memosprites: Array[Memosprite] = []
var moon_maiden: CombatUnit = null
var jeff_chorus_unit: CombatUnit = null
var moon_maiden_hits: int = 1
var sanguinia_summons: Array[CombatUnit] = []
var skill_points: int = 3
var current_unit: CombatUnit = null
var _last_attacker: CombatUnit = null
var _waiting_for_player: bool = false
var battle_mode: String = "custom"
var anomaly_simulation_score: float = 0.0
var _anomaly_last_cycle_applied: int = -1
var memory_hall_floor: int = 0
var memory_hall_wave: int = 1
var memory_hall_total_waves: int = 1
var memory_hall_half: int = 1
var memory_hall_half1_spent_cycles: int = 0
var is_waiting_for_memory_hall_half2: bool = false
var memory_hall_turbulence_charges: int = 0
var _memory_hall_last_cycle: int = 0
var _mh_half1_transition_triggered: bool = false
var pure_fiction_floor: int = 0
var pure_fiction_half: int = 1
var pure_fiction_wave: int = 1
var pure_fiction_total_waves: int = 3
var pure_fiction_score_half1: int = 0
var pure_fiction_score_half2: int = 0
var pure_fiction_current_score: int = 0
var pure_fiction_cacophony_1: String = "potential"
var pure_fiction_cacophony_2: String = "potential"
var pure_fiction_active_cacophony: String = "potential"
var pure_fiction_grit: int = 0
var pure_fiction_is_surge: bool = false
var pure_fiction_surge_actions_remaining: int = 0
var pure_fiction_surge_av_remaining: float = 0.0
var pure_fiction_dot_buff_stacks: int = 0
var stellar_assimilation_level: int = 1
var stellar_assimilation_wave: int = 1
var stellar_assimilation_total_waves: int = 2
var candy_party_level: int = 0
var candy_party_wave: int = 1
var candy_party_total_waves: int = 1
var candy_wave_charge: float = 0.0
var candy_orbital_charges: int = 0
var candy_engine_vectors: int = 0
var candy_party_dmg_meter: float = 0.0
var candy_party_active: bool = false
var candy_party_remaining_av: float = 0.0
var pure_fiction_wave_reserve_pool: int = 0
var pure_fiction_wave3_minions_pool: int:
	get: return pure_fiction_wave_reserve_pool
	set(v): pure_fiction_wave_reserve_pool = v
var pure_fiction_boss_unit: CombatUnit = null
var pure_fiction_boss_max_hp: float = 0.0
var pure_fiction_boss_hp_score_awarded: float = 0.0
var is_waiting_for_pure_fiction_half2: bool = false
var fiction_max_pool: int = 10 # 10 резервных солдат в "Чистом вымысле"
var fiction_defeated_count: int = 0 # Общий счетчик убитых солдат
# Массив уникальных противников, задетых за текущее действие (для таланта Жоана)
var action_hit_enemies: Array[CombatUnit] = []
var current_action_total_dmg: float = 0.0
var current_attack_action_id: int = 0
var current_fua_sequence_id: int = 0

func advance_fua_sequence() -> int:
	current_fua_sequence_id += 1
	return current_fua_sequence_id

var _attack_action_depth: int = 0
var _pending_phase_bosses: Array[CombatUnit] = []

func start_attack_action() -> void:
	_attack_action_depth += 1
	if _attack_action_depth == 1:
		action_hit_enemies.clear()
		set_meta("current_action_total_dmg", 0.0)
		remove_meta("lenskaya_talent_triggered_this_action")
		remove_meta("ld_sb_targets_this_action")
		remove_meta("naama_ld_lord_sb_targets_this_action")
		remove_meta("naama_ld_trace1_attack_triggered")
		remove_meta("sos_hit_targets_this_action")
		remove_meta("action_spent_xaeroh")
		remove_meta("sanguinia_guest_credited_this_action")

func finish_attack_action() -> void:
	_attack_action_depth = maxi(0, _attack_action_depth - 1)
	if _attack_action_depth == 0:
		remove_meta("sanguinia_guest_credited_this_action")
		if has_meta("matvey_charge_credited_this_action"):
			remove_meta("matvey_charge_credited_this_action")
		for a in allies:
			if a != null and a.has_meta("mikhail_e2_energy_proc"):
				a.remove_meta("mikhail_e2_energy_proc")
		if has_meta("flow_of_blood_credited_this_fua"):
			remove_meta("flow_of_blood_credited_this_fua")
		if has_meta("sql_injection_pending_clear_unit"):
			var sql_u: CombatUnit = get_meta("sql_injection_pending_clear_unit")
			if sql_u != null:
				sql_u.remove_meta("sql_injection_turns")
				sql_u.remove_meta("sql_injection_skip_tick")
				unit_updated.emit(sql_u)
			remove_meta("sql_injection_pending_clear_unit")
		if MatveySkyGuardianAbilities.is_olymp_zone_active(self):
			for e in action_hit_enemies:
				if e != null and e.is_alive():
					var cur_st: int = int(e.get_meta("olymp_summon_stacks", 0)) + 1
					e.set_meta("olymp_summon_stacks", cur_st)
					unit_updated.emit(e)
		JeffGreedBoss.clear_action_hit_credits(self)
		check_joan_talent_trigger()
		_process_elysium_zone_proc()
		_process_pending_phase_transitions()
		if battle_mode.begins_with("pure_fiction_"):
			var cur_atk_type := String(get_meta("current_attack_type", ""))
			if cur_atk_type.begins_with("skill_"):
				_process_pure_fiction_skill_attack(_last_attacker)

func can_unit_phase_transition(unit: CombatUnit) -> bool:
	if unit == null or unit.is_ally:
		return false
	if unit.get_meta("single_phase", false) or bool(unit.get_meta("no_phase_2", false)):
		return false
	var max_p: int = int(unit.get_meta("max_phases", 3 if unit.id in ["rimes_final_boss", "beelzebub_devourer"] else 99))
	if max_p <= int(unit.get_meta("phase", 1)):
		return false

	# В подземельях реликвий (dungeon_ / planar_) и Зале воспоминаний (memory_hall_) боссы рассчитаны строго на 1 фазу
	if battle_mode.begins_with("pure_fiction_") or battle_mode.begins_with("dungeon_") or battle_mode.begins_with("planar_") or battle_mode.begins_with("memory_hall_"):
		return false

	var cur_phase: int = int(unit.get_meta("phase", 1))

	if unit.id == "masked_silhouette":
		return cur_phase == 1

	if unit.id == "shoji_vz":
		if cur_phase == 1:
			return unit.has_meta("phase_2_hp") or int(unit.get_meta("max_phases", 1)) >= 2 or battle_mode == "level_30"
		return false

	if unit.id == "velzebul_boss":
		if cur_phase == 1:
			return unit.has_meta("phase_2_hp") or int(unit.get_meta("max_phases", 1)) >= 2 or battle_mode == "level_35"
		return false

	if unit.id == "kyle_rebel_leader":
		if cur_phase == 1:
			return bool(unit.get_meta("has_phase_2", false)) or unit.has_meta("phase_2_hp") or int(unit.get_meta("max_phases", 1)) >= 2
		return false

	if unit.id == "rimes_final_boss":
		if cur_phase in [1, 2]:
			return unit.has_meta("phase_2_hp") or int(unit.get_meta("max_phases", 1)) >= 2 or battle_mode == "level_40"
		return false

	if unit.id == "chronomaster_boss":
		return cur_phase == 1

	if unit.id == "distortion_boss":
		return cur_phase == 1

	if unit.id == "beelzebub_devourer":
		return cur_phase in [1, 2]

	if unit.id == "jeff_greed_boss":
		return cur_phase == 1

	if unit.id == "ortofetamin_horror" and (battle_mode == "level_45" or unit.has_meta("phase_2_hp")):
		return cur_phase == 1

	return false

func has_pending_phase_boss() -> bool:
	if not _pending_phase_bosses.is_empty():
		return true
	for enemy in enemies:
		if enemy != null:
			if enemy.has_meta("pending_phase_transition") and bool(enemy.get_meta("pending_phase_transition")):
				return true
			if can_unit_phase_transition(enemy):
				return true
	return false

func _process_pending_phase_transitions() -> void:
	if _pending_phase_bosses.is_empty():
		return
	var pending_copy := _pending_phase_bosses.duplicate()
	_pending_phase_bosses.clear()
	for boss in pending_copy:
		if boss != null:
			_execute_boss_phase_transition(boss)
			if boss.has_meta("pending_phase_transition"):
				boss.remove_meta("pending_phase_transition")

func _execute_boss_phase_transition(target: CombatUnit) -> void:
	if target == null:
		return
		
	# Сброс статуса «Сломленный дух» Катарины и Псевдостойкости при любой смене фазы любого босса
	target.remove_meta("exo_toughness")
	target.remove_meta("exo_max_toughness")
	target.remove_meta("exo_toughness_granted_this_break")
	target.set_meta("katarina_broken_spirit", false)
	if target.has_meta("katarina_broken_spirit"):
		target.remove_meta("katarina_broken_spirit")
	if target.has_meta("katarina_recorded_broken_spirit_dmg"):
		target.remove_meta("katarina_recorded_broken_spirit_dmg")
	log_message("⛓ Смена фазы: Статус «Сломленный дух» Катарины сброшен с %s!" % target.display_name)

	# Воскрешение Силуэта в маске и переход во вторую фазу
	if target.id == "masked_silhouette" and int(target.get_meta("phase", 1)) == 1:
		target.set_meta("phase", 2)
		var p2_hp: float = get_admin_scaled_hp(float(target.get_meta("phase_2_hp", 180000.0)))
		var p2_atk: float = float(target.get_meta("phase_2_atk", target.stats.atk))
		var p2_def: float = float(target.get_meta("phase_2_def", target.stats.def))
		target.stats.max_hp = p2_hp
		target.stats.hp = p2_hp
		target.set_meta("base_hp_original", p2_hp)
		target.stats.atk = p2_atk
		target.set_meta("base_atk_original", p2_atk)
		target.stats.def = p2_def
		target.set_meta("base_def_original", p2_def)
		target.set_meta("first_action_p2", true)
		target.statuses.toughness_broken = false
		target.toughness = target.max_toughness
		
		# ИСПРАВЛЕНО: Безусловный моментальный каст Маски и задержка на 150%
		MaskedSilhouette.execute_turn(target, allies, self)
		
		log_message("🎭 Поражение первой маски! Силуэт восстанавливает силы, мгновенно накладывает «Тайну сияющей маски» и откладывает свой ход на 150%!")
		boss_phase_changed.emit(target, 2)
		unit_updated.emit(target)
		_check_battle_end()
		return

	# Воскрешение и смена фазы Сёдзи ВЗ (Фаза 1 -> Фаза 2)
	if target.id == "shoji_vz" and int(target.get_meta("phase", 1)) == 1:
		target.set_meta("phase", 2)
		var p2_hp: float = get_admin_scaled_hp(float(target.get_meta("phase_2_hp", 290000.0)))
		target.stats.max_hp = p2_hp
		target.stats.hp = p2_hp
		target.set_meta("base_hp_original", p2_hp)
		var p2_atk: float = float(target.get_meta("phase_2_atk", 2550.0))
		target.stats.atk = p2_atk
		target.set_meta("base_atk_original", p2_atk)
		target.stats.def = 1100.0
		target.set_meta("base_def_original", 1100.0)
		target.statuses.toughness_broken = false
		target.toughness = target.max_toughness
		target.set_meta("turn_p2_count", 0)
		log_message("⚡ Смена фазы Сёдзи ВЗ! Перезагрузка ядра Цитадели, переход во 2 фазу!")
		boss_phase_changed.emit(target, 2)
		ShojiVz.execute_turn(target, allies, self)
		target.set_meta("acted_in_phase_transition", true)
		target.reset_action_value()
		action_order_changed.emit()
		unit_updated.emit(target)
		_check_battle_end()
		return

	# Воскрешение и смена фазы Мутировавшего Ужаса (Мини-босс Уровня 45)
	if target.id == "ortofetamin_horror" and (battle_mode == "level_45" or target.has_meta("phase_2_hp")) and int(target.get_meta("phase", 1)) == 1:
		target.set_meta("phase", 2)
		var p2_hp: float = get_admin_scaled_hp(float(target.get_meta("phase_2_hp", 620000.0)))
		var p2_atk: float = float(target.get_meta("phase_2_atk", 3800.0))
		target.stats.max_hp = p2_hp
		target.stats.hp = p2_hp
		target.set_meta("base_hp_original", p2_hp)
		target.stats.atk = p2_atk
		target.set_meta("base_atk_original", p2_atk)
		target.statuses.toughness_broken = false
		target.toughness = target.max_toughness
		log_message("👑 Смена фазы Мини-босса! Мутировавший Ужас мутирует в Фазу 2, токсичные споры наполняют поле боя!")
		boss_phase_changed.emit(target, 2)
		unit_updated.emit(target)
		_check_battle_end()
		return

	# Воскрешение и смена фазы Вельзевул (Фаза 1 -> Фаза 2)
	if target.id == "velzebul_boss" and int(target.get_meta("phase", 1)) == 1:
		target.set_meta("phase", 2)
		var p2_hp: float = get_admin_scaled_hp(float(target.get_meta("phase_2_hp", 400000.0)))
		target.stats.max_hp = p2_hp
		target.stats.hp = p2_hp
		target.set_meta("base_hp_original", p2_hp)
		var p2_atk: float = float(target.get_meta("phase_2_atk", 2650.0))
		target.stats.atk = p2_atk
		target.set_meta("base_atk_original", p2_atk)
		target.stats.def = 1050.0
		target.set_meta("base_def_original", 1050.0)
		target.statuses.toughness_broken = false
		target.toughness = target.max_toughness
		target.set_meta("turn_p2_count", 0)
		target.set_meta("self_dmg_80_done", false)
		target.set_meta("self_dmg_50_done", false)
		log_message("👑 Пробуждение Истинной Вельзевул! Владычица Мух восстанавливает силы и начинает 2-ю фазу (%d ХП)!" % int(p2_hp))
		boss_phase_changed.emit(target, 2)
		VelzebulBoss.execute_turn(target, allies, self)
		target.set_meta("acted_in_phase_transition", true)
		target.reset_action_value()
		action_order_changed.emit()
		unit_updated.emit(target)
		_check_battle_end()
		return

	# Воскрешение и смена фазы Кайл • Лидер восстания (Фаза 1 -> Фаза 2)
	if target.id == "kyle_rebel_leader" and int(target.get_meta("phase", 1)) == 1:
		KyleRebelLeader.start_phase_2(target, self)
		boss_phase_changed.emit(target, 2)
		KyleRebelLeader.execute_turn(target, allies, self)
		target.set_meta("acted_in_phase_transition", true)
		target.reset_action_value()
		action_order_changed.emit()
		unit_updated.emit(target)
		_check_battle_end()
		return

	# Воскрешение и смена фазы Архитектор Забвения • Хрономастер (Фаза 1 -> Фаза 2)
	if target.id == "chronomaster_boss" and int(target.get_meta("phase", 1)) == 1:
		ChronomasterBoss.start_phase_2(target, self)
		boss_phase_changed.emit(target, 2)
		ChronomasterBoss.execute_turn(target, allies, self)
		target.set_meta("acted_in_phase_transition", true)
		target.reset_action_value()
		action_order_changed.emit()
		unit_updated.emit(target)
		_check_battle_end()
		return

	# Воскрешение и смена фазы Вельзевул • Пожиратель Света (Фаза 1 -> Фаза 2)
	if target.id == "beelzebub_devourer" and int(target.get_meta("phase", 1)) == 1:
		BeelzebubDevourerBoss.trigger_phase_2(target, self)
		if not TeamConfig.is_test_mode_battle:
			beel_phase2_cinematic_frozen = true
			_pending_beel_p2_boss = target
			beel_satiety_scripted_lock = true
			moon_prayer_scripted_hidden = true
			moon_prayer_scripted_locked = true
			_waiting_for_player = false
			moon_prayer_charges = 0
			moon_prayer_charges_changed.emit(0, true)
			boss_phase_changed.emit(target, 2)
			unit_updated.emit(target)
			return
		boss_phase_changed.emit(target, 2)
		BeelzebubDevourerBoss.execute_turn(target, allies, self)
		target.set_meta("acted_in_phase_transition", true)
		target.reset_action_value()
		action_order_changed.emit()
		unit_updated.emit(target)
		_check_battle_end()
		return

	# Воскрешение и смена фазы Вельзевул • Пожиратель Света (Фаза 2 -> Фаза 3)
	if target.id == "beelzebub_devourer" and int(target.get_meta("phase", 1)) == 2:
		BeelzebubDevourerBoss.trigger_phase_3(target, self)
		boss_phase_changed.emit(target, 3)
		BeelzebubDevourerBoss.execute_turn(target, allies, self)
		target.set_meta("acted_in_phase_transition", true)
		target.reset_action_value()
		action_order_changed.emit()
		unit_updated.emit(target)
		_check_battle_end()
		return

	# Воскрешение и смена фазы Джефф • Носитель Алчности (Фаза 1 -> Фаза 2)
	if target.id == "jeff_greed_boss" and int(target.get_meta("phase", 1)) == 1:
		JeffGreedBoss.start_phase_2(target, self)
		boss_phase_changed.emit(target, 2)
		JeffGreedBoss.execute_turn(target, allies, self)
		target.set_meta("acted_in_phase_transition", true)
		target.reset_action_value()
		action_order_changed.emit()
		unit_updated.emit(target)
		_check_battle_end()
		return

	# Воскрешение и смена фазы Искажение (Фаза 1 -> Фаза 2)
	if target.id == "distortion_boss" and int(target.get_meta("phase", 1)) == 1:
		DistortionBoss.trigger_phase_2(target, self)
		boss_phase_changed.emit(target, 2)
		DistortionBoss.execute_turn(target, allies, self)
		target.set_meta("acted_in_phase_transition", true)
		target.reset_action_value()
		action_order_changed.emit()
		unit_updated.emit(target)
		_check_battle_end()
		return

	# Воскрешение и смена фазы Раймс • Финальный босс (Фаза 1 -> Фаза 2)
	if target.id == "rimes_final_boss" and int(target.get_meta("phase", 1)) == 1:
		target.set_meta("phase", 2)
		var p2_hp: float = get_admin_scaled_hp(float(target.get_meta("phase_2_hp", 380000.0)))
		target.stats.max_hp = p2_hp
		target.stats.hp = p2_hp
		target.set_meta("base_hp_original", p2_hp)
		var p2_atk: float = float(target.get_meta("phase_2_atk", 2200.0))
		target.stats.atk = p2_atk
		target.set_meta("base_atk_original", p2_atk)
		target.stats.def = 1250.0
		target.set_meta("base_def_original", 1250.0)
		target.statuses.toughness_broken = false
		target.toughness = target.max_toughness
		target.set_meta("turn_p2_count", 0)
		unlock_chorus_of_humanity()
		log_message("👑 Раймс • Финальный босс переходит во 2-ю фазу (%d ХП)! Открыт доступ к «Хору Человечества»!" % int(p2_hp))
		boss_phase_changed.emit(target, 2)
		RimesFinalBoss.execute_turn(target, allies, self)
		target.set_meta("acted_in_phase_transition", true)
		target.reset_action_value()
		action_order_changed.emit()
		unit_updated.emit(target)
		_check_battle_end()
		return

	# Воскрешение и смена фазы Раймс • Финальный босс (Фаза 2 -> Фаза 3)
	if target.id == "rimes_final_boss" and int(target.get_meta("phase", 1)) == 2:
		target.set_meta("phase", 3)
		var p3_hp: float = get_admin_scaled_hp(float(target.get_meta("phase_3_hp", 690000.0)))
		target.stats.max_hp = p3_hp
		target.stats.hp = p3_hp
		target.set_meta("base_hp_original", p3_hp)
		var p3_atk: float = float(target.get_meta("phase_3_atk", 2380.0))
		target.stats.atk = p3_atk
		target.set_meta("base_atk_original", p3_atk)
		target.stats.def = 1350.0
		target.set_meta("base_def_original", 1350.0)
		target.statuses.toughness_broken = false
		target.toughness = target.max_toughness
		target.set_meta("turn_p3_count", 0)
		log_message("👑 Раймс • Финальный босс переходит в 3-ю фазу (%d ХП)! Пространство содрогается под натиском Бездны!" % int(p3_hp))
		boss_phase_changed.emit(target, 3)
		RimesFinalBoss.execute_turn(target, allies, self)
		target.set_meta("acted_in_phase_transition", true)
		target.reset_action_value()
		action_order_changed.emit()
		unit_updated.emit(target)
		_check_battle_end()
		return

# Буфер для таланта Сары (Векторы, которые копятся, пока талант активен)
var sara_buffered_vectors: int = 0
var sara_talent_active: bool = false # true, если мы "зафиксировались" на 100
var sara_talent_cooldown: int = 0

var arya_active: bool = false
var arya_remaining: float = 0.0
var sara_e4_used: bool = false
var dark_seal_holder: CombatUnit = null

# Трекер урона для графиков
var damage_tracker: Dictionary = {}
var memosprite_damage_tracker: Dictionary = {}

# Переменные для шкалы циклов
var accumulated_av: float = 0.0

# Очередь моментальных ультимейтов (Ultimate Queue)
var ult_queue: Array[CombatUnit] = []
var active_ult_unit: CombatUnit = null
var _is_processing_ult_queue: bool = false

# Хор Человечества (Поддержка против Раймса)
var chorus_charges: int = 0
var chorus_unlocked: bool = false

# Вельзевул • Пожиратель Света: Насыщение, Молитва Девы луны и Жертвоприношение
var beel_satiety: float = 100.0
var beel_satiety_active: bool = false
var beel_satiety_av_accum: float = 0.0
var moon_prayer_charges: int = 0
var moon_prayer_unlocked: bool = false
var _pending_beel_sacrifice_boss: CombatUnit = null
var _waiting_for_beel_sacrifice: bool = false
var beel_phase2_cinematic_frozen: bool = false
var _pending_beel_p2_boss: CombatUnit = null
var beel_satiety_scripted_lock: bool = false
var moon_prayer_scripted_hidden: bool = false
var moon_prayer_scripted_locked: bool = false
var moon_maiden_prayer_summoned: bool = false
var _is_moon_maiden_acting: bool = false
var ally_turn_counter: int = 0



func get_all_units() -> Array:
	var all: Array = []
	
	# Если на арене активна Дуэль 1 на 1 Раймса, на шкале ходов остаются ТОЛЬКО Раймс и его противник!
	if has_meta("rimes_duel_active") and get_meta("rimes_duel_active"):
		var rimes_ref := get_rimes_unit()
		if rimes_ref and rimes_ref.is_alive():
			all.append(rimes_ref)
		for enemy in enemies:
			if enemy.is_alive():
				all.append(enemy)
		return all
		
	all.append_array(allies)
	all.append_array(enemies)
	for m in memosprites:
		if m != null and m.is_alive() and m.is_active and m.appears_in_action_order and m.stats.spd > 0.0:
			all.append(m)
	if moon_maiden != null and is_moon_maiden_active() and moon_maiden.is_alive():
		all.append(moon_maiden)
	if jeff_chorus_unit != null:
		var jb_ref := JeffGreedBoss.get_jeff_boss(self)
		if jb_ref != null and jb_ref.is_alive():
			all.append(jeff_chorus_unit)
	for s in sanguinia_summons:
		if s != null and s.is_alive():
			all.append(s)
	return all

func get_living_enemies() -> Array[CombatUnit]:
	var result: Array[CombatUnit] = []
	for e in enemies:
		if e != null and (e.is_alive() or (e.has_meta("pending_phase_transition") and bool(e.get_meta("pending_phase_transition"))) or can_unit_phase_transition(e)):
			result.append(e)
	return result

func get_random_living_enemy() -> CombatUnit:
	var living := get_living_enemies()
	if living.is_empty():
		return null
	return living[randi() % living.size()]

func get_living_allies() -> Array[CombatUnit]:
	var result: Array[CombatUnit] = []
	for a in allies:
		if a.is_alive():
			result.append(a)
	return result

func get_first_ally() -> CombatUnit:
	for a in allies:
		if a.slot_index == 0:
			return a
	if not allies.is_empty():
		return allies[0]
	return null

func log_message(msg: String) -> void:
	log_added.emit(msg)

func record_damage(attacker: CombatUnit, amount: float) -> void:
	if attacker and attacker.is_ally:
		var credited_id := attacker.id
		if attacker is Memosprite and (attacker as Memosprite).owner != null:
			var owner_id: String = (attacker as Memosprite).owner.id
			credited_id = owner_id
			if not memosprite_damage_tracker.has(owner_id) or not (memosprite_damage_tracker[owner_id] is Dictionary):
				memosprite_damage_tracker[owner_id] = {}
			var owner_dict: Dictionary = memosprite_damage_tracker[owner_id]
			if not owner_dict.has(attacker.id):
				owner_dict[attacker.id] = {"name": attacker.display_name, "damage": 0.0}
			owner_dict[attacker.id]["damage"] = float(owner_dict[attacker.id].get("damage", 0.0)) + amount
		if not damage_tracker.has(credited_id):
			damage_tracker[credited_id] = 0.0
		damage_tracker[credited_id] += amount

# Получение текущего игрового цикла по стандартам HSR
func get_current_cycles() -> int:
	if accumulated_av <= 150.0:
		return 0
	return 1 + int((accumulated_av - 150.0) / 100.0)

## Возвращает счётчик ИД к началу текущего цикла при переходе на новую волну (не для фаз боссов).
func _reset_cycle_av_for_new_wave() -> void:
	var old_av: float = accumulated_av
	if accumulated_av <= 150.0:
		accumulated_av = 0.0
	else:
		var c: int = get_current_cycles()
		accumulated_av = 150.0 + float(c - 1) * 100.0 + 0.001
	if old_av > accumulated_av + 0.01:
		log_message("⏱ Новая волна: счётчик ИД возвращён к началу цикла %d (%.1f → %.0f ИД)." % [get_current_cycles(), old_av, floor(accumulated_av)])

func is_anomaly_simulation_mode() -> bool:
	return battle_mode == "anomaly_simulation" or battle_mode == "anomaly_simulation_beelzebub"

func get_anomaly_mode_key() -> String:
	return "beelzebub" if battle_mode == "anomaly_simulation_beelzebub" else "rimes"

## Проверка, ограничены ли циклы в текущем боевом режиме
func has_cycle_limit() -> bool:
	if is_anomaly_simulation_mode():
		return false
	if has_meta("cycles_limited"):
		return bool(get_meta("cycles_limited"))
	if battle_mode.begins_with("memory_hall_"):
		return true
	if battle_mode.begins_with("pure_fiction_"):
		return true
	if battle_mode.begins_with("level_"):
		var lvl := int(battle_mode.trim_prefix("level_"))
		return lvl >= 6
	return false

## Получение максимального лимита циклов для режима
func get_cycle_limit() -> int:
	if has_meta("cycle_limit"):
		return int(get_meta("cycle_limit"))
	if battle_mode == "memory_hall_4":
		return 28
	elif battle_mode.begins_with("memory_hall_"):
		return 14
	elif battle_mode.begins_with("pure_fiction_"):
		return PureFictionManager.get_cycles_limit(pure_fiction_floor)
	elif battle_mode.begins_with("level_"):
		match battle_mode:
			"level_6": return 5
			"level_7": return 17
			"level_8", "level_9", "level_10": return 14
			"level_11": return 13
			"level_12": return 14
			"level_13", "level_16", "level_17": return 15
			"level_14", "level_15", "level_18", "level_19": return 16
			"level_20": return 19
			"level_21", "level_22", "level_31", "level_32": return 15
			"level_23", "level_24", "level_26", "level_33", "level_34", "level_36": return 16
			"level_27", "level_28", "level_37": return 17
			"level_25", "level_29", "level_35", "level_38", "level_39": return 18
			"level_30": return 20
			"level_40": return 22
			"level_41", "level_42": return 15
			"level_43", "level_44": return 16
			"level_45", "level_46", "level_47": return 17
			"level_48": return 17
			"level_49": return 18
			"level_50", "level_55", "level_65": return 14
			"level_75", "level_85", "level_95": return 15
			"level_51", "level_52", "level_53", "level_54", "level_56", "level_57", "level_59": return 10
			"level_61", "level_62", "level_63", "level_64", "level_66", "level_67", "level_69": return 10
			"level_71", "level_72", "level_73", "level_74", "level_76", "level_77", "level_79": return 10
			"level_81", "level_82", "level_83", "level_84", "level_86", "level_87", "level_89": return 10
			"level_91", "level_92", "level_93", "level_94", "level_96", "level_97", "level_99": return 10
			"level_58", "level_68", "level_78", "level_88", "level_98": return 16
			"level_60", "level_70", "level_80", "level_90", "level_100": return 18
	return 0


func _get_last_attacker_or_default() -> CombatUnit:
	if _last_attacker and _last_attacker.is_alive():
		return _last_attacker
	if not allies.is_empty():
		return allies[0]
	return enemies[0]

func get_marina_unit() -> CombatUnit:
	for a in allies:
		if a.id == MarinaAbilities.ID:
			return a
	return null

func get_sara_harbinger_unit() -> CombatUnit:
	for a in allies:
		if a != null and a.id == "sara_harbinger":
			return a
	return null

func get_satomi_unit() -> CombatUnit:
	for a in allies:
		if a != null and a.id == "satomi":
			return a
	return null

func get_jeff_light_devourer_unit() -> CombatUnit:
	for a in allies:
		if a != null and a.id == "jeff_light_devourer":
			return a
	return null

func get_musienko_light_devourer_unit() -> CombatUnit:
	for a in allies:
		if a != null and a.id == "musienko_light_devourer":
			return a
	return null

func get_naama_light_devourer_unit() -> CombatUnit:
	for a in allies:
		if a != null and a.id == "naama_light_devourer":
			return a
	return null

func get_danil_light_devourer_unit() -> CombatUnit:
	for a in allies:
		if a != null and a.id == "danil_light_devourer":
			return a
	return null

func sync_she_who_loves_love_aura() -> void:
	var active: bool = false
	for a in allies:
		if a != null and a.is_alive() and a.get_meta("light_cone_id", "") == "she_who_loves_love":
			if a.get_effective_be() >= 2.40:
				active = true
				break
	var bonus: float = 0.14 if active else 0.0
	for ally in get_all_allies_and_memosprites(true):
		if ally != null:
			ally.set_meta("she_who_loves_love_sb_bonus", bonus)

func _on_basic_attack_completed(attacker: CombatUnit) -> void:
	if attacker == null or not attacker.is_alive():
		return
	if attacker.get_meta("light_cone_id", "") == "communication_i_believed_in" and bool(attacker.get_meta("new_life_active", false)):
		var cnt: int = int(attacker.get_meta("new_life_basic_count", 0)) + 1
		if cnt >= 2:
			attacker.set_meta("new_life_active", false)
			attacker.set_meta("new_life_basic_count", 0)
			if attacker == current_unit:
				attacker.set_meta("action_advance_pending", float(attacker.get_meta("action_advance_pending", 0.0)) + 50.0)
			else:
				attacker.advance_action(50.0)
			action_order_changed.emit()
			log_message("⚡ Конус «Общение, в которое я верила» («Новая жизнь»): %s выполнил 2 базовые атаки -> действие продвинуто на 50%%!" % attacker.display_name)
		else:
			attacker.set_meta("new_life_basic_count", cnt)
			log_message("⚡ Конус «Общение, в которое я верила» («Новая жизнь»): базовых атак %d/2." % cnt)
		unit_updated.emit(attacker)

func get_sara_unit() -> CombatUnit:
	for a in allies:
		if a.id == SaraAbilities.ID:
			return a
	return null

func get_arseniy_unit() -> CombatUnit:
	for a in allies:
		if a.id == ArseniyAbilities.ID:
			return a
	return null
	
func get_shoji_unit() -> CombatUnit:
	for a in allies:
		if a.id == ShojiAbilities.ID:
			return a
	return null

func get_dasha_unit() -> CombatUnit:
	for a in allies:
		if a.id == "dasha":
			return a
	return null

func get_danila_unit() -> CombatUnit:
	for a in allies:
		if a.id == "danila" or a.id == "danill":
			return a
	return null
	
func get_dotseva_unit() -> CombatUnit:
	for a in allies:
		if a.id == "dotseva":
			return a
	return null
	
func get_milena_unit() -> CombatUnit:
	for a in allies:
		if a.id == "milena":
			return a
	return null

func start_battle(team_data: Array, initiator_id: String) -> void:
	phase = Phase.SETUP
	
	battle_mode = TeamConfig.battle_mode
	
	if TeamConfig.is_test_mode_battle or battle_mode == "test_env":
		const TEST_ENV_SEED: int = 133742
		seed(TEST_ENV_SEED)
		log_message("🧪 Режим «Тестовая среда» активирован. RNG сид зафиксирован (%d)." % TEST_ENV_SEED)

	if battle_mode == "fiction":
		fiction_max_pool = 10
		fiction_defeated_count = 0
		log_message("⚔ Запуск режима «Чистый вымысел»: Победите 15 Солдат Пустоты!")
	elif battle_mode == "test_env" and TeamConfig.test_submode == "fiction":
		fiction_max_pool = maxi(0, TeamConfig.test_fiction_count - 5)
		fiction_defeated_count = 0
		log_message("⚔ Запуск режима «Тестовая среда — Чистый вымысел»: Победите %d противников!" % TeamConfig.test_fiction_count)
	elif battle_mode == "boss":
		log_message("⚔ Запуск режима «Босс-файт»: Битва с Повелителем Пустоты!")
	elif battle_mode == "test_env" and TeamConfig.test_submode == "boss":
		log_message("⚔ Запуск режима «Тестовая среда — Босс»: Битва с Тест Боссом!")
	elif battle_mode == "test_env" and TeamConfig.test_submode == "trio":
		log_message("⚔ Запуск режима «Тестовая среда — 3 противника»: Битва с Тест Боссом и 2 Тест Элитами!")
	# Внутри start_battle() в battle_manager.gd (после создания противников):
	if battle_mode == "level_10":
		for enemy in enemies:
			enemy.add_speed_modifier(0.30, 0.0)
			enemy.recalculate_action_value()
		log_message("⚡ Аномалия 10 Уровня: Скорость всех противников увеличена на +30%!")
	allies.clear()
	enemies.clear()
	damage_tracker.clear()
	memosprite_damage_tracker.clear()
	memosprite_damage_tracker.clear()
	accumulated_av = 0.0
	skill_points = 3
	arya_active = false
	arya_remaining = 0.0
	sara_e4_used = false
	dark_seal_holder = null
	ult_queue.clear()
	_is_processing_ult_queue = false
	active_ult_unit = null
	sanguinia_summons.clear()
	memosprites.clear()
	beel_satiety = 100.0
	beel_satiety_active = false
	beel_satiety_av_accum = 0.0
	moon_prayer_charges = 0
	moon_prayer_unlocked = false
	_pending_beel_sacrifice_boss = null
	_waiting_for_beel_sacrifice = false
	beel_phase2_cinematic_frozen = false
	_pending_beel_p2_boss = null
	beel_satiety_scripted_lock = false
	moon_prayer_scripted_hidden = false
	moon_prayer_scripted_locked = false
	_is_moon_maiden_acting = false
	moon_maiden_prayer_summoned = false
	jeff_chorus_unit = null
	JeffGreedBoss.clear_action_hit_credits(self)
	beel_satiety_changed.emit(beel_satiety, 0.0, false)
	moon_prayer_charges_changed.emit(0, false)

	for member in team_data:
		var unit: CombatUnit = null
		match member.get("id", ""):
			MarinaAbilities.ID:
				unit = MarinaAbilities.create_unit(member.get("eidolon", 0))
			SaraAbilities.ID:
				unit = SaraAbilities.create_unit(member.get("eidolon", 0))
			ArseniyAbilities.ID:
				unit = ArseniyAbilities.create_unit(member.get("eidolon", 0))
			PusenkovAbilities.ID:
				unit = PusenkovAbilities.create_unit(member.get("eidolon", 0))
			KaoriAbilities.ID:
				unit = KaoriAbilities.create_unit(member.get("eidolon", 0))
			ShojiAbilities.ID:
				unit = ShojiAbilities.create_unit(member.get("eidolon", 0))
			"dasha":
				unit = DashaAbilities.create_unit(member.get("eidolon", 0))
			"danill":
				unit = DanillAbilities.create_unit(member.get("eidolon", 0))
			"vika":
				unit = VikaAbilities.create_unit(member.get("eidolon", 0))
			"dotseva":
				unit = DotsevaAbilities.create_unit(member.get("eidolon", 0))
			"milena":
				unit = MilenaAbilities.create_unit(member.get("eidolon", 0))
			"naama": # <--- ДОБАВИТЬ ЭТО
				unit = NaamaAbilities.create_unit(member.get("eidolon", 0))
			"lenskaya":
				unit = LenskayaAbilities.create_unit(member.get("eidolon", 0))
			"rimes":
				unit = RimesAbilities.create_unit(member.get("eidolon", 0))
			"isaac":
				unit = IsaacAbilities.create_unit(member.get("eidolon", 0))
			"keloist":
				unit = KeloistAbilities.create_unit(member.get("eidolon", 0))
			"musienko": 
				unit = MusienkoAbilities.create_unit(member.get("eidolon", 0))
			"joan":
				unit = JoanAbilities.create_unit(member.get("eidolon", 0))
			"jeff":
				unit = JeffAbilities.create_unit(member.get("eidolon", 0))
			"valramors":
				unit = ValramorsAbilities.create_unit(member.get("eidolon", 0))
			"joan_spirit":
				unit = JoanSpiritAbilities.create_unit(member.get("eidolon", 0))
			"isaac_admin":
				unit = IsaacAdminAbilities.create_unit(member.get("eidolon", 0))
			"sara_admin":
				unit = SaraAdminAbilities.create_unit(member.get("eidolon", 0))
			"arseniy_admin":
				unit = ArseniyAdminAbilities.create_unit(member.get("eidolon", 0))
			"dasha_admin":
				unit = DashaAdminAbilities.create_unit(member.get("eidolon", 0))
			"shoji_swan":
				unit = ShojiSwanAbilities.create_unit(member.get("eidolon", 0))
			"katarina":
				unit = KatarinaAbilities.create_unit(member.get("eidolon", 0))
			"dotseva_crimson_tears":
				unit = DotsevaCrimsonTearsAbilities.create_unit(member.get("eidolon", 0))
			"lenskaya_antimatter":
				unit = LenskayaAntimatterAbilities.create_unit(member.get("eidolon", 0))
			"velzebul":
				unit = VelzebulAbilities.create_unit(member.get("eidolon", 0))
			"marina_sky_guardian":
				unit = MarinaSkyGuardianAbilities.create_unit(member.get("eidolon", 0))
			"lenskaya_sky_guardian":
				unit = LenskayaSkyGuardianAbilities.create_unit(member.get("eidolon", 0))
			"rimes_ascension":
				unit = RimesAscensionAbilities.create_unit(member.get("eidolon", 0))
			"sanguinia":
				unit = SanguiniaAbilities.create_unit(member.get("eidolon", 0))
			"kaori_sky_guardian":
				unit = KaoriSkyGuardianAbilities.create_unit(member.get("eidolon", 0))
			"pusenkov_sky_guardian":
				unit = PusenkovSkyGuardianAbilities.create_unit(member.get("eidolon", 0))
			"dyad":
				unit = DyadAbilities.create_unit(member.get("eidolon", 0))
			"sicir":
				unit = SicirAbilities.create_unit(member.get("eidolon", 0))
			"mikhail":
				unit = MikhailAbilities.create_unit(member.get("eidolon", 0))
			"dotseva_sky_guardian", "dotseva_sg":
				unit = DotsevaSkyGuardianAbilities.create_unit(member.get("eidolon", 0))
			"matvey_sky_guardian", "matvey_sg":
				unit = MatveySkyGuardianAbilities.create_unit(member.get("eidolon", 0))
			"matvey_admin":
				unit = MatveyAdminAbilities.create_unit(member.get("eidolon", 0))
			"lenskaya_admin":
				unit = LenskayaAdminAbilities.create_unit(member.get("eidolon", 0))
			"rimes_admin":
				unit = RimesAdminAbilities.create_unit(member.get("eidolon", 0))
			"sara_harbinger":
				unit = SaraHarbingerAbilities.create_unit(member.get("eidolon", 0))
			"satomi":
				unit = SatomiAbilities.create_unit(member.get("eidolon", 0))
			"jeff_light_devourer":
				unit = JeffLightDevourerAbilities.create_unit(member.get("eidolon", 0))
			"musienko_light_devourer":
				unit = MusienkoLightDevourerAbilities.create_unit(member.get("eidolon", 0))
			"naama_light_devourer":
				unit = NaamaLightDevourerAbilities.create_unit(member.get("eidolon", 0))
			"danil_light_devourer":
				unit = DanilLightDevourerAbilities.create_unit(member.get("eidolon", 0))
				
		if unit == null:
			unit = _create_ally_by_id(member.get("id", ""), int(member.get("eidolon", 0)))

		if unit:
			unit.slot_index = allies.size()
			unit.set_meta("light_cone_id", member.get("light_cone", ""))
			unit.display_name = SkinRegistry.get_display_name(unit.id, unit.display_name)
			
			# --- ПРИМЕНЕНИЕ ЭФФЕКТОВ РЕЛИКВИЙ НА СТАРТЕ БОЯ ---
			var relics_data: Dictionary = member.get("relics", {})
			_apply_relic_effects(unit, relics_data)
			
			allies.append(unit)
			
		
			
	for ally in allies:
		if ally.id == MarinaAbilities.ID:
			MarinaAbilities.apply_traces(ally, allies)
		elif ally.id == "sicir":
			SicirAbilities.apply_traces(ally, self)
		elif ally.id == SaraAbilities.ID:
			SaraAbilities.apply_traces(ally)
		elif ally.id == ArseniyAbilities.ID:
			ArseniyAbilities.apply_traces(ally)
		elif ally.id == PusenkovAbilities.ID:
			PusenkovAbilities.apply_traces(ally)
		elif ally.id == KaoriAbilities.ID:
			KaoriAbilities.apply_traces(ally)
		elif ally.id == ShojiAbilities.ID:
			ShojiAbilities.apply_traces(ally)
		elif ally.id == "dasha":
			DashaAbilities.apply_traces(ally)
		elif ally.id == "danill":
			DanillAbilities.apply_traces(ally)
		elif ally.id == "vika":
			VikaAbilities.apply_traces(ally)
		elif ally.id == "dotseva":
			DotsevaAbilities.apply_traces(ally)
		elif ally.id == "milena":
			MilenaAbilities.apply_traces(ally, allies)
		elif ally.id == "naama":
			NaamaAbilities.apply_traces(ally)
		elif ally.id == "lenskaya": 
			LenskayaAbilities.apply_traces(ally)
		elif ally.id == "rimes": 
			RimesAbilities.apply_traces(ally)
		elif ally.id == "isaac": 
			IsaacAbilities.apply_traces(ally)
		elif ally.id == "keloist": 
			KeloistAbilities.apply_traces(ally)
		elif ally.id == "musienko": 
			MusienkoAbilities.apply_traces(ally)
		elif ally.id == "joan":
			JoanAbilities.apply_traces(ally)
		elif ally.id == "jeff":
			JeffAbilities.apply_traces(ally)
		elif ally.id == "valramors":
			ValramorsAbilities.apply_traces(ally)
		elif ally.id == "joan_spirit":
			JoanSpiritAbilities.apply_traces(ally, self)
		elif ally.id == "isaac_admin":
			IsaacAdminAbilities.apply_traces(ally, self)
		elif ally.id == "sara_admin":
			SaraAdminAbilities.apply_traces(ally, self)
		elif ally.id == "arseniy_admin":
			ArseniyAdminAbilities.apply_traces(ally, self)
		elif ally.id == "dasha_admin":
			DashaAdminAbilities.apply_traces(ally, self)
		elif ally.id == "matvey_admin":
			MatveyAdminAbilities.apply_traces(ally, self)
		elif ally.id == "lenskaya_admin":
			LenskayaAdminAbilities.apply_traces(ally, self)
		elif ally.id == "rimes_admin":
			RimesAdminAbilities.apply_traces(ally, self)
		elif ally.id == "shoji_swan":
			ShojiSwanAbilities.apply_traces(ally, self)
		elif ally.id == "katarina":
			KatarinaAbilities.apply_traces(ally, self)
		elif ally.id == "dotseva_crimson_tears":
			DotsevaCrimsonTearsAbilities.apply_traces(ally, self)
		elif ally.id == "lenskaya_antimatter":
			LenskayaAntimatterAbilities.apply_traces(ally, self)
		elif ally.id == "velzebul":
			VelzebulAbilities.apply_traces(ally, self)
		elif ally.id == "dotseva_sky_guardian":
			DotsevaSkyGuardianAbilities.apply_traces(ally, self)
			
		_init_light_cone_effects(ally)

	if TeamConfig.is_test_mode_battle:
		for ally in allies:
			ally.stats.crit_rate = maxf(ally.stats.crit_rate, 1.0)

	# --- СПАВН ПРОТИВНИКОВ (Пропускается для Уровней и Данжей, так как их спавнит LevelManager) ---
	if battle_mode.begins_with("level_") or battle_mode.begins_with("dungeon_") or battle_mode.begins_with("planar_") or is_anomaly_simulation_mode() or battle_mode.begins_with("training_"):
		LevelManager.setup_level_battle(battle_mode, self)
	elif battle_mode.begins_with("memory_hall_"):
		_setup_memory_hall_battle()
	elif battle_mode.begins_with("pure_fiction_"):
		_setup_pure_fiction_battle()
	elif battle_mode.begins_with("stellar_assimilation_"):
		_setup_stellar_assimilation_battle()
	elif battle_mode.begins_with("candy_party_"):
		_setup_candy_party_battle()
	elif not TeamConfig.enemy_members.is_empty():
			for enemy_data in TeamConfig.enemy_members:
				var e_id = enemy_data.get("id", "")
				var enemy_unit: CombatUnit = null
				match e_id:
					"test_boss":
						var b_hp: float = float(enemy_data.get("hp", TeamConfig.test_boss_hp if TeamConfig.test_submode == "boss" else TeamConfig.test_trio_boss_hp))
						var b_def: float = float(enemy_data.get("def", 1200.0))
						enemy_unit = TestBoss.create_unit(b_hp, b_def)
					"test_elite":
						var e_hp: float = float(enemy_data.get("hp", TeamConfig.test_trio_elite_hp))
						var e_def: float = float(enemy_data.get("def", 800.0))
						enemy_unit = TestElite.create_unit(e_hp, e_def)
					"test_soldier":
						var s_hp: float = float(enemy_data.get("hp", TeamConfig.test_fiction_hp))
						var s_def: float = float(enemy_data.get("def", 400.0))
						enemy_unit = TestSoldier.create_unit(s_hp, s_def)
					VoidSoldier.ID:
						enemy_unit = VoidSoldier.create_unit()
					VoidElite.ID:
						enemy_unit = VoidElite.create_unit()
					"void_boss":
						enemy_unit = VoidBoss.create_unit()
					"void_armored":
						enemy_unit = VoidArmored.create_unit()
					"void_dummy":
						enemy_unit = VoidDummy.create_unit()
					"masked_silhouette":
						enemy_unit = MaskedSilhouette.create_unit()
					"server_virus":
						enemy_unit = ServerVirus.create_unit()
					"ortho_mutant":
						enemy_unit = OrthoMutant.create_unit()
					"infected":
						enemy_unit = Infected.create_unit()
					"ortho_spore":
						enemy_unit = OrthoMutant.create_spore()
					"citadel_cleaner":
						enemy_unit = CitadelCleaner.create_unit()
					"ortofetamin_horror":
						enemy_unit = OrtofetaminHorror.create_unit()
					"shoji_vz":
						enemy_unit = ShojiVz.create_unit()
					"velzebul_boss":
						enemy_unit = VelzebulBoss.create_unit()
					"rimes_final_boss":
						enemy_unit = RimesFinalBoss.create_unit()
					"your_memories":
						enemy_unit = YourMemories.create_unit()
					"void_paws":
						enemy_unit = VoidPaws.create_unit()
					"antimatter_slave":
						enemy_unit = AntimatterSlave.create_unit()
					"insurgent":
						enemy_unit = Insurgent.create_unit()
					"kyle_rebel_leader":
						enemy_unit = KyleRebelLeader.create_unit()
					"phantom_mnemoglyph":
						enemy_unit = PhantomMnemoglyph.create_unit()
					"echo_devourer":
						enemy_unit = EchoDevourer.create_unit()
					"crypt_keeper_wraith":
						enemy_unit = CryptKeeperWraith.create_unit()
					"chronomaster_boss":
						enemy_unit = ChronomasterBoss.create_unit()
					"blot":
						enemy_unit = BlotEnemy.create_unit()
					"distorted_mole":
						enemy_unit = DistortedMoleEnemy.create_unit()
					"haette_town_bandit":
						enemy_unit = HaetteTownBandit.create_unit()
					"distortion_boss":
						enemy_unit = DistortionBoss.create_unit()
					"light_thief":
						enemy_unit = LightThiefEnemy.create_unit()
					"empyrean_mannequin":
						enemy_unit = EmpyreanMannequinEnemy.create_unit()
					"tutorial_elite":
						enemy_unit = TutorialEliteEnemy.create_unit()
					"beelzebub_devourer":
						enemy_unit = BeelzebubDevourerBoss.create_unit()
					"jeff_greed_boss":
						enemy_unit = JeffGreedBoss.create_unit()
					"jeff_gang_beauty":
						enemy_unit = JeffGreedBoss.create_beauty_unit()
					"jeff_gang_bruiser":
						enemy_unit = JeffGreedBoss.create_bruiser_unit()
					"jeff_gang_soloist":
						enemy_unit = JeffGreedBoss.create_soloist_unit()
					"wrong_survivor":
						enemy_unit = WrongSurvivorEnemy.create_unit()
					"empyrean_soldier":
						enemy_unit = EmpyreanSoldierEnemy.create_unit()
					"marco_empyrean_berserker":
						enemy_unit = MarcoEmpyreanBerserker.create_unit()
					"corrupted_light_devourer":
						enemy_unit = CorruptedLightDevourerEnemy.create_unit()
					"empyrean_spirit_dotseva":
						enemy_unit = EmpyreanSpiritDotsevaBoss.create_unit()
				if enemy_unit:
					if enemy_unit.id == "rimes_final_boss":
						enemy_unit.slot_index = 2
						if int(enemy_unit.get_meta("phase", 1)) >= 2:
							unlock_chorus_of_humanity()
					elif enemy_unit.id == "beelzebub_devourer":
						enemy_unit.slot_index = 2
						if int(enemy_unit.get_meta("phase", 1)) >= 2:
							activate_beelzebub_satiety()
							unlock_moon_maiden_prayer()
					enemies.append(enemy_unit)
				else:
					enemies.append(VoidSoldier.create_unit())
					enemies.append(VoidSoldier.create_unit())
					enemies.append(VoidElite.create_unit())
	
	var _spawned_jeff_boss: CombatUnit = null
	for _eu in enemies:
		if _eu != null and _eu.id == "jeff_greed_boss":
			_spawned_jeff_boss = _eu
			break
	if _spawned_jeff_boss != null:
		enemies = JeffGreedBoss.build_full_gang_formation(_spawned_jeff_boss)
		if int(_spawned_jeff_boss.get_meta("phase", 1)) >= 2 and jeff_chorus_unit == null:
			jeff_chorus_unit = JeffGreedBoss.create_chorus_event_unit()

	for enemy_unit in enemies:
		_apply_admin_enemy_hp_multiplier(enemy_unit)
		enemy_unit.set_meta("base_hp_original", enemy_unit.stats.max_hp)
		enemy_unit.set_meta("base_atk_original", enemy_unit.stats.atk)
		enemy_unit.set_meta("base_def_original", enemy_unit.stats.def)
		enemy_unit.set_meta("base_spd_original", enemy_unit.stats.spd)
	if _spawned_jeff_boss != null:
		JeffGreedBoss.sync_shared_hp_from(_spawned_jeff_boss, self)
		
	for unit in get_all_units():
		unit.recalculate_action_value()

	var initiator: CombatUnit = null
	for a in allies:
		if a.id == initiator_id:
			initiator = a
			break
	if initiator == null and not allies.is_empty():
		initiator = allies[0]
		
	# Внутри start_battle() -> перед вызовом _apply_all_techniques():
	# --- СИСТЕМА ФРАКЦИЙ: РАСЧЕТ И АКТИВАЦИЯ СИНЕРГИЙ ---
	var faction_counts := { "doomed": 0, "chaos": 0, "empyreans": 0, "academy": 0, "console": 0, "antimatter": 0, "sky_guardians": 0, "radiance": 0, "harbingers_of_war": 0, "light_devourers": 0 }
	for ally in allies:
		for f_id in FactionSystem.FACTIONS:
			if ally.id in FactionSystem.FACTIONS[f_id].members:
				if not faction_counts.has(f_id):
					faction_counts[f_id] = 0
				faction_counts[f_id] += 1
		if ally.get_meta("light_cone_id", "") == "my_favorite_candy":
			faction_counts["radiance"] = int(faction_counts.get("radiance", 0)) + 1
				
	set_meta("active_factions", faction_counts) # Сохраняем для UI-панели

	# 1. ОБРЕЧЁННЫЕ [2 / 3 / 4]
	var doomed_count: int = faction_counts["doomed"]
	var doomed_crit := 0.0
	if doomed_count == 2:
		doomed_crit = 0.15
	elif doomed_count >= 3:
		doomed_crit = 0.30
		
	if doomed_crit > 0.0:
		for ally in allies:
			ally.stats.crit_rate += doomed_crit
			ally.set_meta("faction_crit_bonus", doomed_crit)
			
	if doomed_count >= 4:
		for ally in allies:
			# ИСПРАВЛЕНО: Обращаемся к массиву участников обреченных в реестре фракций
			if ally.id in FactionSystem.FACTIONS["doomed"].members:
				ally.energy = ally.max_energy
				log_message("Обречённые [4]: Сверхспособность %s полностью заряжена!" % ally.display_name)

	# 2. РАССВЕТ ХАОСА [2 / 4]
	var chaos_count: int = faction_counts["chaos"]
	if chaos_count >= 2:
		for ally in allies:
			if ally.id in FactionSystem.FACTIONS["chaos"].members:
				# Записываем проценты баффов в метаданные
				ally.set_meta("faction_chaos_atk_pct", 0.15)
				ally.set_meta("faction_chaos_hp_pct", 0.15)
				ally.set_meta("faction_chaos_atk_hp", true)
				
				# ИСПРАВЛЕНО: Рассчитываем итоговое ХП аддитивно от оригинальной базы
				recalculate_unit_max_hp(ally)
				
	if chaos_count >= 4:
		for ally in allies:
			if ally.id in FactionSystem.FACTIONS["chaos"].members:
				ally.advance_action(50.0) 
				log_message("Рассвет Хаоса [4]: действие %s продвинуто на 50%%." % ally.display_name)

	# 3. ЭМПИРЕЙЦЫ [2 / 4]
	var empyreans_count: int = faction_counts["empyreans"]
	if empyreans_count >= 2:
		for ally in allies:
			if ally.id in FactionSystem.FACTIONS["empyreans"].members:
				# Записываем +30% СА в метаданные для аддитивного буста эффективной атаки
				ally.set_meta("faction_empyrean_atk_pct", 0.30)
				ally.set_meta("faction_empyrean_atk", true)
				
	if empyreans_count >= 4:
		for ally in allies:
			if ally.id in FactionSystem.FACTIONS["empyreans"].members:
				ally.set_meta("faction_empyrean_crit_turns", 4)
				ally.set_meta("faction_original_crit_rate", ally.stats.crit_rate)
				ally.stats.crit_rate = 1.0 # Гарантированный Крит

	# 4. АКАДЕМИЯ [1 / 2 / 3]
	var academy_count: int = faction_counts["academy"]
	if academy_count >= 1:
		skill_points = mini(skill_points + 1, CombatConstants.MAX_SKILL_POINTS)
		skill_points_changed.emit(skill_points)
		log_message("Академия [1]: получено +1 ОН на старте боя.")
		
	if academy_count >= 2:
		for ally in allies:
			ally.add_speed_modifier(0.08, 0.0) # Скорость +8%
			ally.set_meta("faction_academy_spd", true)
	
	# 5. КОНСОЛЬ [2 / 4]
	var console_count: int = faction_counts["console"]
	if console_count >= 2:
		for ally in allies:
			if ally.id in FactionSystem.FACTIONS["console"].members:
				ally.add_speed_modifier(0.10, 0.0) # Скорость +10%
				ally.set_meta("faction_console_spd", true)
				log_message("Консоль [2]: Скорость %s повышена на +10%%." % ally.display_name)
				
	if console_count >= 4:
		for ally in allies:
			if ally.id in FactionSystem.FACTIONS["console"].members:
				ally.set_meta("faction_console_full_access", true)
				log_message("Консоль [4]: Полный доступ активирован для %s!" % ally.display_name)
		# Консоль [4]: Отряд начинает бой с +15 Векторами
		set_console_vectors(get_console_vectors() + 15)
		
	# 6. АНТИМАТЕРИЯ [1 / 2 / 3 / 4]
	var antimatter_count: int = faction_counts.get("antimatter", 0)
	if antimatter_count >= 1:
		add_xaeroh(20)
		log_message("🌌 Антиматерия [1]: Активирован счётчик Xaeroh (+20 ед. на старте).")
		
	# 7. ХРАНИТЕЛИ НЕБЕС [1 / 2 / 4]
	var sg_count: int = faction_counts.get("sky_guardians", 0)
	if sg_count >= 1:
		init_moon_maiden()
		log_message("🌙 Хранители небес [%d]: Призвана Дева луны (базовая скорость 60) на шкале действий!" % sg_count)
		
	# 8. СВЕЧЕНИЕ [2 / 3]
	var rad_count: int = faction_counts.get("radiance", 0)
	if rad_count >= 2:
		log_message("✨ Свечение [%d]: Активирован бонус Звёздного проводника!" % rad_count)

	# 9. ПРЕДВЕСТНИКИ ВОЙНЫ [3]
	var harbingers_count: int = faction_counts.get("harbingers_of_war", 0)
	if harbingers_count >= 3:
		log_message("⚔️ Предвестники войны [3]: Активировано действие «Восстание»! Действия всех противников отложены на 100%, их защита понижена на 60% на 1 ход!")
		for e in enemies:
			if e != null and e.is_alive():
				e.delay_action(100.0)
				apply_def_reduction(e, "Восстание (Предвестники войны)", 0.60, 1)
				notify_debuff_applied(e, null)
		action_order_changed.emit()

	# 10. ПОЖИРАТЕЛИ СВЕТА [1 / 2 / 3 / 4]
	var ld_count: int = faction_counts.get("light_devourers", 0)
	if ld_count >= 1:
		var ld_brk_bonus: float = 0.0
		if ld_count >= 3:
			ld_brk_bonus = 0.40
		elif ld_count >= 2:
			ld_brk_bonus = 0.20
		if ld_brk_bonus > 0.0:
			for ally in allies:
				if is_light_devourers_member(ally):
					ally.set_meta("light_devourers_break_bonus", ld_brk_bonus)
		if ld_count >= 4:
			for e in enemies:
				if e != null:
					e.set_meta("light_devourers_t4_active", true)
		log_message("🌑 Пожиратели света [%d]: Активирована синергия Суперпробития!" % ld_count)

	var satomi_bs := get_satomi_unit()
	if satomi_bs != null and satomi_bs.is_alive():
		SatomiAbilities.apply_battle_start(satomi_bs, self)
	var jeff_ld_bs := get_jeff_light_devourer_unit()
	if jeff_ld_bs != null and jeff_ld_bs.is_alive():
		JeffLightDevourerAbilities.apply_battle_start(jeff_ld_bs, self)
	var mus_ld_bs := get_musienko_light_devourer_unit()
	if mus_ld_bs != null and mus_ld_bs.is_alive():
		MusienkoLightDevourerAbilities.apply_battle_start(mus_ld_bs, self)
	var naama_ld_bs := get_naama_light_devourer_unit()
	if naama_ld_bs != null and naama_ld_bs.is_alive():
		NaamaLightDevourerAbilities.apply_battle_start(naama_ld_bs, self)
	var emp_dot_bs := EmpyreanSpiritDotsevaBoss.get_boss_unit(self)
	if emp_dot_bs != null and emp_dot_bs.is_alive():
		EmpyreanSpiritDotsevaBoss.on_battle_start(emp_dot_bs, self)

	var sara_h_bs := get_sara_harbinger_unit()
	if sara_h_bs != null and sara_h_bs.is_alive() and sara_h_bs.eidolon >= 2:
		sara_h_bs.set_meta("sara_immersion_stacks", 30)
		sara_h_bs.stats.crit_rate += 0.20
		sara_h_bs.energy = minf(sara_h_bs.max_energy, sara_h_bs.energy + 180.0)
		unit_updated.emit(sara_h_bs)
		log_message("🌊 [Э2] Сара • Предвестница войны начинает бой с 30 уровнями Погружения и 75%% энергии (+180 ед.)!")
		if sara_h_bs.eidolon >= 1:
			log_message("🌊 [Э1] 30 уровней Погружения: Крит. шанс других союзников +20%%, Крит. урон отряда +60%%!")
		
	if battle_mode.begins_with("memory_hall_"):
		MemoryHallManager.apply_turbulence(self)

	_apply_all_techniques(initiator_id)
	
	for ally in allies:
		if ally != null and ally.is_alive() and ally.id == "marina_sky_guardian":
			MarinaSkyGuardianAbilities.apply_battle_start_traces(ally, self)
		elif ally != null and ally.is_alive() and ally.id == "pusenkov_sky_guardian":
			PusenkovSkyGuardianAbilities.apply_battle_start_traces(ally, self)

	# Сёздзи Е4: В начале боя восстанавливает 3 ОН
	var shoji_u := get_shoji_unit()
	if shoji_u and shoji_u.eidolon >= 4:
		skill_points = mini(skill_points + 3, CombatConstants.MAX_SKILL_POINTS)
		skill_points_changed.emit(skill_points)
		log_message("Эйдолон 4 Сёдзи: в начале боя получено 3 ОН!")
		
	var keloist_unit := get_keloist_unit()
	if keloist_unit and keloist_unit.is_alive() and keloist_unit.eidolon >= 4:
		gain_energy_with_err(keloist_unit, 30.0)
		log_message("🎯 Эйдолон 4 Келойста: получено +30 энергии на старте боя!")
	
	for ally in allies:
		if ally.is_alive() and ally.has_meta("set_biology_doctor_4"):
			gain_skill_point()
			log_message("🧪 Сет Доктора наук (4ч) %s: Восстановлено +1 ОН на старте боя!" % ally.display_name)
			
	var rimes_unit := get_rimes_unit()
	if rimes_unit and rimes_unit.is_alive() and rimes_unit.eidolon >= 1:
		RimesAbilities.increment_talent_stacks(rimes_unit, self)
		RimesAbilities.increment_talent_stacks(rimes_unit, self)
		log_message("🎯 Эйдолон 1 Раймса: получено +2 стака таланта на старте боя!")
	
	var musienko_unit := get_musienko_unit()
	if musienko_unit and musienko_unit.is_alive():
		var musienko_chaos_allies: int = 0
		for ally in allies:
			if ally.id != "musienko" and ally.id in FactionSystem.FACTIONS["chaos"].members:
				musienko_chaos_allies += 1
		if musienko_chaos_allies > 0:
			var hp_boost: float = 0.10 * float(musienko_chaos_allies)
			musienko_unit.set_meta("musienko_trace3_hp_pct", hp_boost)
			
			# ИСПРАВЛЕНО: Рассчитываем ХП аддитивно через единую функцию
			recalculate_unit_max_hp(musienko_unit)
			log_message("След 3 Мусиенко: макс. ХП увеличено на +%d%% за участников Рассвета Хаоса." % int(hp_boost * 100.0))
	
	# --- СВЕТОВОЙ КОНУС: ПЛАН ПО СПАСЕНИЮ МИРА (РЕФОРМА) ---
	for ally in allies:
		if ally.is_alive() and ally.get_meta("light_cone_id", "") == "save_the_world_plan":
			gain_energy_with_err(ally, 40.0)
			log_message("🛡 Конус спасения: %s восстановил +40 энергии на старте боя!" % ally.display_name)
			
	# ИСПРАВЛЕНО: Рассчитываем баффы Келойста на старте боя (например, от его Техники)
	KeloistAbilities.recalculate_allies_atk_buffs(self)
	
	phase = Phase.RUNNING
	battle_recorder = BattleRecorderScript.new()
	battle_recorder.begin_battle(self)
	battle_started.emit()
	var milena_unit := get_milena_unit()
	if milena_unit and milena_unit.is_alive():
		for ally in allies:
			ally.set_meta("milena_be_buff", 0.40)
	if battle_mode == "level_7":
		for ally in allies:
			ally.stats.crit_rate += 0.50
			log_message("⚡ Аномалия 7 Уровня: Крит. шанс %s повышен на +50%% на 3 хода!" % ally.display_name)
	elif battle_mode == "level_12":
		if not allies.is_empty():
			var first_ally: CombatUnit = allies[0]
			var lead_elem: CombatConstants.Element = first_ally.element
			var elem_name: String = String(CombatConstants.ELEMENT_NAMES.get(lead_elem, "Неизвестный"))
			for enemy in enemies:
				if enemy != null and enemy.is_alive():
					if not (lead_elem in enemy.weaknesses):
						enemy.weaknesses.append(lead_elem)
						enemy.set_meta("level_12_implanted_weakness", lead_elem)
			log_message("⚡ Особенность Уровня 12: Все противники получили Уязвимость к элементу первого персонажа (%s: %s)!" % [first_ally.display_name, elem_name])
	elif battle_mode == "level_16":
		for ally in allies:
			ally.add_speed_modifier(0.0, 20.0)
			log_message("⚡ Аномалия 16 Уровня: Скорость %s повышена на +20 ед.!" % ally.display_name)
	elif battle_mode == "level_19":
		var paths: Array = []
		for ally in allies:
			if ally.is_alive() and not ally.path in paths:
				paths.append(ally.path)
		var unique_paths := paths.size()
		var bonus_dmg := 0.06 * float(unique_paths)
		var bonus_cr := 0.04 * float(unique_paths)
		for ally in allies:
			ally.set_meta("level19_dmg_buff", bonus_dmg)
			ally.stats.crit_rate += bonus_cr
		log_message("⚡ Аномалия 19 Уровня: Найдено %d уникальных Путей! Урон отряда +%d%%, Крит. шанс +%d%%!" % [unique_paths, int(bonus_dmg * 100.0), int(bonus_cr * 100.0)])
	elif battle_mode == "level_25":
		for ally in allies:
			ally.set_meta("level25_sb_boost", true)
		log_message("⚡ Аномалия 25 Уровня: «Аварийный каскад» — Урон Суперпробития отряда увеличен на +40%!")
	elif battle_mode == "level_28":
		for ally in allies:
			ally.set_meta("level28_sb_boost", true)
		log_message("⚡ Аномалия 28 Уровня: «Квантово-ледяной импульс» — Квантовый и Ледяной урон +35%, Суперпробитие +50%!")
	elif battle_mode == "level_29":
		var paths: Array = []
		for ally in allies:
			if ally.is_alive() and not ally.path in paths:
				paths.append(ally.path)
		var unique_paths := paths.size()
		var bonus_dmg: float = 0.80 if unique_paths >= 4 else 0.10 * float(unique_paths)
		var bonus_cr: float = 0.40 if unique_paths >= 4 else 0.05 * float(unique_paths)
		for ally in allies:
			ally.set_meta("level29_dmg_buff", bonus_dmg)
			ally.stats.crit_rate += bonus_cr
		log_message("⚡ Аномалия 29 Уровня: «Гармония Путей»! Найдено %d уникальных Путей! Урон отряда +%d%%, Крит. шанс +%d%%!" % [unique_paths, int(bonus_dmg * 100.0), int(bonus_cr * 100.0)])
	elif battle_mode == "level_33":
		for ally in allies:
			ally.set_meta("level33_sb_boost", true)
		log_message("⚡ Аномалия 33 Уровня: «Разрушительный резонанс» — Урон Суперпробития отряда увеличен на +45%!")
	elif battle_mode == "level_35":
		for ally in allies:
			if ally.path == CombatConstants.Path.HUNT or ally.path == CombatConstants.Path.DESTRUCTION:
				ally.add_speed_modifier(0.30, 0.0)
				ally.set_meta("level35_def_ignore", 0.35)
				log_message("⚡ Аномалия 35 Уровня: Герой %s (+30%% СКОР, игнор 35%% защиты)!" % ally.display_name)
	elif battle_mode == "level_37":
		for ally in allies:
			ally.set_meta("level37_sb_boost", true)
		log_message("⚡ Аномалия 37 Уровня: «Сингулярный прорыв» — Урон Суперпробития отряда увеличен на +60%!")
	elif battle_mode == "level_39":
		var paths: Array = []
		for ally in allies:
			if ally.is_alive() and not ally.path in paths:
				paths.append(ally.path)
		var unique_paths := paths.size()
		var bonus_dmg: float = 0.96 if unique_paths >= 4 else 0.12 * float(unique_paths)
		var bonus_cr: float = 0.48 if unique_paths >= 4 else 0.06 * float(unique_paths)
		for ally in allies:
			ally.set_meta("level39_dmg_buff", bonus_dmg)
			ally.stats.crit_rate += bonus_cr
		log_message("⚡ Аномалия 39 Уровня: «Синхронизация путей»! Уникальных Путей: %d. Урон отряда +%d%%, Крит. шанс +%d%%!" % [unique_paths, int(bonus_dmg * 100.0), int(bonus_cr * 100.0)])
	elif battle_mode == "level_33":
		for ally in allies:
			ally.set_meta("level33_sb_boost", true)
		log_message("⚡ Аномалия 33 Уровня: «Бронебойный резонанс» — Урон Суперпробития +50%, Навыки снижают защиту врагов на 15%!")
	elif battle_mode == "level_36":
		for ally in allies:
			ally.stats.crit_rate += 0.15
		log_message("⚡ Аномалия 36 Уровня: «Штурмовой строй» — Крит. шанс отряда +15%, Бонус-атаки +45% урона!")
	elif battle_mode == "level_38":
		for ally in allies:
			if ally.is_alive() and (ally.path == CombatConstants.Path.HUNT or ally.path == CombatConstants.Path.DESTRUCTION):
				ally.stats.spd += 30.0
		log_message("⚡ Аномалия 38 Уровня: «Владычица Мух» — Охота и Разрушение получают +30 СКР и 35% пробития защиты!")
	elif battle_mode == "level_39":
		var paths: Array = []
		for ally in allies:
			if ally.is_alive() and not ally.path in paths:
				paths.append(ally.path)
		var unique_paths := paths.size()
		var bonus_dmg: float = 0.96 if unique_paths >= 4 else 0.12 * float(unique_paths)
		var bonus_cr: float = 0.48 if unique_paths >= 4 else 0.06 * float(unique_paths)
		for ally in allies:
			ally.set_meta("level39_dmg_buff", bonus_dmg)
			ally.stats.crit_rate += bonus_cr
		log_message("⚡ Аномалия 39 Уровня: «Гармония Путей»! Найдено %d уникальных Путей! Урон отряда +%d%%, Крит. шанс +%d%%!" % [unique_paths, int(bonus_dmg * 100.0), int(bonus_cr * 100.0)])
	elif battle_mode == "level_41":
		for ally in allies:
			ally.stats.break_effect += 0.80
		log_message("⚡ Аномалия 41 Уровня: «Катализатор Пробития» — Эффект пробития отряда +80%!")
	elif battle_mode == "level_42":
		log_message("⚡ Аномалия 42 Уровня: «Благословение Небес» — Скорость Духов Памяти +40%, урон +50%!")
	elif battle_mode == "level_43":
		log_message("⚡ Аномалия 43 Уровня: «Синхронный Резонанс» — Действия союзников продвигают Духов Памяти на 25%!")
	elif battle_mode == "level_44":
		for ally in allies:
			ally.set_meta("level44_sb_boost", true)
		log_message("⚡ Аномалия 44 Уровня: «Цепной Сверхпрорыв» — Урон Суперпробития отряда +70%!")
	elif battle_mode == "level_45":
		log_message("⚡ Аномалия 45 Уровня (МИНИ-БОСС): «Чистый Свет Хранителей» — Чистый урон Хранителей и Девы луны +60%!")
	elif battle_mode == "level_46":
		log_message("⚡ Аномалия 46 Уровня: «Астральный Щит и Раж» — Крит. шанс Духов Памяти +30%, Крит. урон +80%!")
	elif battle_mode == "level_47":
		for ally in allies:
			ally.set_meta("level47_sb_boost", true)
			ally.set_meta("level47_def_ignore", 0.30)
		log_message("⚡ Аномалия 47 Уровня: «Сингулярность Пробития» — Суперпробитие +100%, атаки по пробитым целям игнорируют 30% защиты!")
	elif battle_mode == "level_48":
		log_message("⚡ Аномалия 48 Уровня: «Лунное Затмение» — Удары Девы луны +2 за действие, её урон +50%!")
	elif battle_mode == "level_49":
		log_message("⚡ Аномалия 49 Уровня: «Гармония Памяти» — Стойкость истощается независимо от уязвимости, +25% урона за каждого Духа Памяти!")
	elif battle_mode == "level_50":
		for ally in allies:
			ally.set_meta("level50_sb_boost", true)
		log_message("⚡ Аномалия 50 Уровня (ФИНАЛ): «Сверхпрорыв Памяти» — Суперпробитие +120%, атаки Духов Памяти истощают стойкость и Завесу Кайла!")
	elif battle_mode == "level_51":
		for ally in allies:
			ally.stats.break_effect += 1.00
			ally.set_meta("level51_sb_boost", true)
		log_message("⚡ Аномалия 51 Уровня: «Мнемонический отклик» — Эффект пробития +100%, Духи Памяти истощают на +40% больше стойкости!")
	elif battle_mode == "level_52":
		log_message("⚡ Аномалия 52 Уровня: «Частотный шквал» — Частые атаки союзников и Духов Памяти истощают Пожирателя Эха!")
	elif battle_mode == "level_53":
		log_message("⚡ Аномалия 53 Уровня: «Очищение душ» — Разрушение щита Склепа Духом Памяти наносит колоссальный урон!")
	elif battle_mode == "level_54":
		for ally in allies:
			ally.set_meta("level54_sb_boost", true)
		log_message("⚡ Аномалия 54 Уровня: «Синхронизация памяти» — Духи Памяти получают +50% скорости и бонус к суперпробитию!")
	elif battle_mode == "level_55":
		log_message("⚡ Аномалия 55 Уровня (МИНИ-БОСС): «Временное искажение» — Высокое общее ХП отряда перегружает ауру Наамы!")
	elif battle_mode == "level_56":
		log_message("⚡ Аномалия 56 Уровня: «Гиперчастота» — Непрерывные атаки союзников и Духов Памяти сокрушают врагов!")
	elif battle_mode == "level_57":
		for ally in allies:
			ally.set_meta("level57_broken_buff", true)
		log_message("⚡ Аномалия 57 Уровня: «Свет памяти» — Прочность щитов +50%, сокрушительный урон стойкости от Духов!")
	elif battle_mode == "level_58":
		log_message("⚡ Аномалия 58 Уровня (БОСС): «Рой Бездны» — Вельзевул повелевает роем! Урон Духов Памяти +120%, их атаки рассеивают рой мух!")
	elif battle_mode == "level_59":
		log_message("⚡ Аномалия 59 Уровня: «Резонанс Вечности» — Высокий запас макс. ХП отряда усиливает урон и критический шанс!")
	elif battle_mode == "level_60":
		log_message("⚡ Аномалия 60 Уровня (ФИНАЛ СЕЗОНА): «Абсолютная Энтропия» — Наама • Воплощение похоти! Победа требует синергии Духов Памяти и высокого макс. ХП!")
	elif battle_mode == "level_61":
		log_message("⚡ Аномалия 61 Уровня: «Кислотные помехи» — Наложение ослабления даёт отряду +5 ЭН; при 3+ ослаблениях враг получает +25% урона!")
	elif battle_mode == "level_62":
		log_message("⚡ Аномалия 62 Уровня: «Резонанс разложения» — Периодический урон (DoT) +60%, а срабатывание DoT истощает 10 стойкости врага!")
	elif battle_mode == "level_63":
		for ally in allies:
			if ally != null and ally.path == CombatConstants.Path.NIHILITY:
				ally.add_speed_modifier(0.20, 0.0)
		log_message("⚡ Аномалия 63 Уровня: «Эхо свинцового шторма» — Союзники Небытия получают +20% СКР, а при активной зоне игнорируют 20% защиты врагов!")
	elif battle_mode == "level_64":
		for ally in allies:
			if ally != null:
				ally.stats.break_effect += 0.60
		log_message("⚡ Аномалия 64 Уровня: «Цепной импульс» — Урон Бонус-атак +70%, Эффект пробития +60%, каждая Бонус-атака продвигает следующего союзника на 10%!")
	elif battle_mode == "level_65":
		log_message("⚡ Аномалия 65 Уровня (БОСС): «Сломленный приговор» — За каждое ослабление на Кайле (до 6) он получает +8% урона; каждые 3 ослабления снимают слой Завесы и дают +1 ОН!")
	elif battle_mode == "level_66":
		set_meta("l66_debuff_counter", 0)
		log_message("⚡ Аномалия 66 Уровня: «Перегрузка сигнатуры» — Каждое 4-е наложенное ослабление наносит всем врагам 6% макс. ХП чистого урона и даёт +1 ОН!")
	elif battle_mode == "level_67":
		for ally in allies:
			if ally != null:
				var is_am: bool = FactionSystem.FACTIONS.has("antimatter") and ally.id in FactionSystem.FACTIONS["antimatter"].members
				var is_sg: bool = FactionSystem.FACTIONS.has("sky_guardians") and ally.id in FactionSystem.FACTIONS["sky_guardians"].members
				if is_am or is_sg:
					ally.stats.max_hp *= 1.25
					ally.stats.hp = ally.stats.max_hp
					ally.stats.crit_dmg += 0.35
		log_message("⚡ Аномалия 67 Уровня: «Сингулярный прилив» — Урон Духов Памяти +60%; союзники Антиматерии и Хранителей небес получают +25% макс. ХП и +35% КУ!")
	elif battle_mode == "level_68":
		for ally in allies:
			if ally != null and ally.path == CombatConstants.Path.NIHILITY:
				ally.stats.effect_hit_rate += 0.35
		log_message("⚡ Аномалия 68 Уровня (ОСЛАБЛ. БОСС): «Разлад матрицы» — Небытие +35% ШПЭ и +30% урона! Взрыв щита «Неправильного синтеза» даёт +35 ЭН и продвижение +30%!")
	elif battle_mode == "level_69":
		log_message("⚡ Аномалия 69 Уровня: «Приговор Предвестников» — Враги с 4+ ослаблениями получают +40% урона от Усиленных базовых, Бонус-атак и DoT, их СКР -15%!")
	elif battle_mode == "level_70":
		log_message("⚡ Аномалия 70 Уровня (ФИНАЛ ГЛАВЫ): «Коллапс предзнаменований» — При 4+ ослаблениях враги теряют 20% эффективной защиты, активная зона даёт +30% урона отряду, а взрыв синтеза даёт +40 ЭН и +2 ОН!")
	elif battle_mode == "level_71":
		log_message("⚡ Аномалия 71 Уровня: «Эхо сияния» — Урон Духов Памяти +45%; призыв Духа Памяти даёт +15 ЭН и +15% КШ всему отряду!")
	elif battle_mode == "level_72":
		for ally in allies:
			if ally != null:
				ally.stats.break_effect += 0.75
		log_message("⚡ Аномалия 72 Уровня: «Раскол протокола» — Эффект пробития +75%, Суперпробитие +55%; пробитие наносит 12% макс. ХП чистого урона всем врагам и даёт +1 ОН!")
	elif battle_mode == "level_73":
		log_message("⚡ Аномалия 73 Уровня: «Небесный резонанс» — Скорость Духов Памяти +20%; при активной союзной зоне урон и исцеление отряда повышены на +25%!")
	elif battle_mode == "level_74":
		set_console_vectors(get_console_vectors() + 25)
		for ally in allies:
			if ally != null and FactionSystem.FACTIONS.has("console") and ally.id in FactionSystem.FACTIONS["console"].members:
				ally.add_speed_modifier(0.20, 0.0)
		log_message("⚡ Аномалия 74 Уровня: «Корневой доступ Консоли» — +25 Векторов Консоли на старте, СКР союзников Консоли +20%, Бинарный урон +65% (+5 ЭН и +3 Вектора за бинарный удар)!")
	elif battle_mode == "level_75":
		for ally in allies:
			if ally != null:
				ally.stats.max_hp *= 1.20
				ally.stats.hp = ally.stats.max_hp
		log_message("⚡ Аномалия 75 Уровня (БОСС): «Чревоугодие затмения» — Макс. ХП союзников +20%, урон Духов Памяти +50%; действие Девы луны продвигает отряд дополнительно на +15%!")
	elif battle_mode == "level_76":
		set_meta("l76_memo_dmg_stacks", 0)
		log_message("⚡ Аномалия 76 Уровня: «Ускоренный экзамен» — Каждое действие Духа Памяти повышает урон отряда на +8% (до 40%) и исцеляет 6% макс. ХП всей команде!")
	elif battle_mode == "level_77":
		set_meta("l77_memo_action_cnt", 0)
		log_message("⚡ Аномалия 77 Уровня: «Звёздный щит» — Прочность щитов +40%, Крит. урон Духов Памяти +55%; каждое 3-е действие Духа даёт +1 ОН и продвигает владельца на 20%!")
	elif battle_mode == "level_78":
		log_message("⚡ Аномалия 78 Уровня (БОСС): «Порог зависти» — Урон Духов Памяти +45%, призыв Духа даёт +1 доп. Желание; пробитие Сёдзи ВЗ даёт +25 ЭН и +1 ОН отряду!")
	elif battle_mode == "level_79":
		log_message("⚡ Аномалия 79 Уровня: «Высшая аттестация» — Пробитые враги и враги без барьера получают +35% урона; при 2+ живых Духах Памяти урон отряда +30%!")
	elif battle_mode == "level_80":
		log_message("⚡ Аномалия 80 Уровня (ФИНАЛ ГЛАВЫ): «Пир Вечности» — При живом Духе Памяти на поле урон отряда +25%; активация «Молитвы Девы луны» даёт +2 ОН и +30 ЭН всей команде!")
	elif battle_mode == "level_81":
		for ally in allies:
			if ally != null:
				ally.stats.break_effect += 0.60
				ally.stats.weakness_efficiency += 0.25
		log_message("⚡ Аномалия 81 Уровня: «Импульс пробития» — Эффект пробития +60%, эффективность пробития +25%; пробитие восстанавливает +15 ЭН атакующему!")
	elif battle_mode == "level_82":
		log_message("⚡ Аномалия 82 Уровня: «Клеймо войны» — Враги с 3+ ослаблениями получают +35% урона!")
	elif battle_mode == "level_83":
		set_meta("l83_fua_cnt", 0)
		log_message("⚡ Аномалия 83 Уровня: «Эхо возмездия» — Урон Бонус-атак +55%, Крит. урон Бонус-атак +40%; каждая 3-я Бонус-атака даёт +1 ОН и +15 ЭН отряду!")
	elif battle_mode == "level_84":
		for ally in allies:
			if ally != null:
				ally.set_meta("break_dmg_boost", float(ally.get_meta("break_dmg_boost", 0.0)) + 0.45)
		log_message("⚡ Аномалия 84 Уровня: «Распад барьеров» — Урон Пробития и Суперпробития +45%; атака по пробитому врагу наносит доп. 8% макс. ХП чистого урона!")
	elif battle_mode == "level_85":
		for ally in allies:
			if ally != null:
				ally.stats.break_effect += 0.50
				ally.set_meta("super_break_mult", float(ally.get_meta("super_break_mult", 0.0)) + 0.35)
		log_message("⚡ Аномалия 85 Уровня (ОСЛАБЛ. БОСС): «Репетиция алчности» — Эффект пробития +50%, Суперпробитие +35%; пробитие Банды Джеффа даёт +1 ОН и +20% ИД пробившему!")
	elif battle_mode == "level_86":
		log_message("⚡ Аномалия 86 Уровня: «Объявление приговора» — При 3+ ослаблениях враги получают +30% урона от Базовых/Усил. атак и +30% урона Пробития!")
	elif battle_mode == "level_87":
		add_xaeroh(30)
		for ally in allies:
			if ally != null and is_antimatter_member(ally):
				ally.add_speed_modifier(0.15, 0.0)
		log_message("⚡ Аномалия 87 Уровня: «Резонанс сингулярности» — +30 Зеро на старте, урон DoT +50%, союзники Антиматерии получают +25% урона и +15% СКР!")
	elif battle_mode == "level_88":
		for ally in allies:
			if ally != null:
				ally.stats.effect_hit_rate += 0.30
				ally.set_meta("break_dmg_boost", float(ally.get_meta("break_dmg_boost", 0.0)) + 0.35)
		log_message("⚡ Аномалия 88 Уровня (БОСС): «Разлом синтеза» — ШПЭ +30%, урон Пробития и Небытия +35%; пробитие Искажения даёт +25 ЭН и +1 ОН отряду!")
	elif battle_mode == "level_89":
		for ally in allies:
			if ally != null:
				ally.set_meta("super_break_mult", float(ally.get_meta("super_break_mult", 0.0)) + 0.40)
		log_message("⚡ Аномалия 89 Уровня: «Авангард затмения» — Урон Суперпробития +40%; враги с 3+ ослаблениями или пробитой стойкостью получают +30% урона!")
	elif battle_mode == "level_90":
		for ally in allies:
			if ally != null:
				ally.stats.weakness_efficiency += 0.25
				ally.set_meta("break_dmg_boost", float(ally.get_meta("break_dmg_boost", 0.0)) + 0.40)
		log_message("⚡ Аномалия 90 Уровня (ФИНАЛ ГЛАВЫ): «Выпускной ужин» — Эффективность пробития +25%, Пробитие/Суперпробитие +40%; пробитие Банды даёт +15 ЭН команде, враги с 3+ ослаблениями получают +20% урона!")
	elif battle_mode == "level_91":
		for ally in allies:
			if ally != null:
				ally.stats.break_effect += 0.60
				ally.stats.weakness_efficiency += 0.25
		log_message("⚡ Аномалия 91 Уровня: «Строй Эмпирейцев» — ЭП отряда +60%, Эффективность пробития +25%!")
	elif battle_mode == "level_92":
		for ally in allies:
			if ally != null:
				ally.stats.effect_res += 0.30
				ally.set_meta("break_dmg_boost", float(ally.get_meta("break_dmg_boost", 0.0)) + 0.35)
		log_message("⚡ Аномалия 92 Уровня: «Расколотая фаланга» — Сопротивление эффектам +30%, урон Пробития и Суперпробития +35%!")
	elif battle_mode == "level_93":
		for ally in get_all_allies_and_memosprites(true):
			if ally != null and (ally is Memosprite or ally.path == CombatConstants.Path.REMEMBRANCE):
				ally.stats.damage_bonus += 0.45
		log_message("⚡ Аномалия 93 Уровня: «Резонанс Духов» — Урон персонажей и Духов Памяти +45%!")
	elif battle_mode == "level_94":
		for ally in allies:
			if ally != null:
				ally.stats.effect_res += 0.25
				ally.stats.weakness_efficiency += 0.30
		log_message("⚡ Аномалия 94 Уровня: «Неукротимый натиск» — Сопротивление эффектам +25%, Эффективность пробития +30%!")
	elif battle_mode == "level_95":
		for ally in allies:
			if ally != null:
				ally.stats.break_effect += 0.50
				ally.stats.weakness_efficiency += 0.25
		log_message("⚡ Аномалия 95 Уровня (ОСЛАБЛ. БОСС): «Зеркало Эмпирейцев» — ЭП отряда +50%, Эффективность пробития +25%!")
	elif battle_mode == "level_96":
		for ally in allies:
			if ally != null:
				ally.stats.effect_res += 0.35
				ally.set_meta("super_break_mult", float(ally.get_meta("super_break_mult", 0.0)) + 0.35)
		log_message("⚡ Аномалия 96 Уровня: «Клеймо берсерка» — Сопротивление эффектам +35%, урон Суперпробития +35%!")
	elif battle_mode == "level_97":
		for ally in allies:
			if ally != null:
				ally.stats.crit_rate += 0.15
				ally.stats.damage_bonus += 0.35
		log_message("⚡ Аномалия 97 Уровня: «Шквал возмездия» — Крит. шанс отряда +15%, весь наносимый урон (Бонус-атаки/ДоТ) +35%!")
	elif battle_mode == "level_98":
		for ally in allies:
			if ally != null:
				ally.stats.break_effect += 0.40
				ally.stats.damage_bonus += 0.25
		log_message("⚡ Аномалия 98 Уровня (БОСС): «Панцирь Антиматерии» — ЭП отряда +40%, урон отряда +25%!")
	elif battle_mode == "level_99":
		for ally in allies:
			if ally != null:
				ally.stats.effect_res += 0.40
				ally.stats.weakness_efficiency += 0.30
				ally.set_meta("break_dmg_boost", float(ally.get_meta("break_dmg_boost", 0.0)) + 0.35)
		log_message("⚡ Аномалия 99 Уровня: «Гвардия Эмпирейцев» — Сопр. эффектам +40%, Эфф. пробития +30%, урон Пробития/Суперпробития +35%!")
	elif battle_mode == "level_100":
		for ally in allies:
			if ally != null:
				ally.stats.break_effect += 0.60
				ally.stats.weakness_efficiency += 0.30
				ally.set_meta("break_dmg_boost", float(ally.get_meta("break_dmg_boost", 0.0)) + 0.35)
		log_message("⚡ Аномалия 100 Уровня (ФИНАЛ ГЛАВЫ): «Эмпирейский Рассвет» — ЭП +60%, Эффективность пробития +30%, Пробитие/Суперпробитие +35%!")
		
	_advance_to_next_turn()
	
func _init_light_cone_effects(unit: CombatUnit) -> void:
	var lc: String = unit.get_meta("light_cone_id", "")
	match lc:
		"amber":
			unit.stats.def *= 1.20
		"what_is_reality":
			unit.stats.effect_hit_rate += 0.40
		"adversary":
			unit.stats.crit_rate += 0.24
			unit.set_meta("adversary_buff_turns", 3)
			log_message("Световой конус Нападение: Крит. шанс %s повышен на 24%% на 3 хода!" % unit.display_name)
		# ИСПРАВЛЕНО: вечные баффы СА записываются в независимые мета-проценты
		"cant_kill_you":
			unit.stats.crit_dmg += 0.45
			log_message("Световой конус «Я не могу тебя убить»: Крит. урон %s повышен на +45%%." % unit.display_name)
		"moment_of_happiness":
			unit.set_meta("lc_atk_pct_bonus", 0.40) # вечный бафф СА
			log_message("Световой конус «Мгновение счастья»: Сила атаки %s повышена на +40%%." % unit.display_name)
		"touch_waking_world":
			unit.set_meta("lc_atk_pct_bonus", 0.25) # вечный бафф СА
			log_message("Световой конус «Коснись...»: Сила атаки %s повышена на +25%%." % unit.display_name)
		"crimson_tears":
			unit.set_meta("lc_atk_pct_bonus", 0.45) # вечный бафф СА
			log_message("Световой конус «Басня...»: Сила атаки %s повышена на +45%%." % unit.display_name)
		"perfect_metamorphosis":
			unit.stats.damage_bonus += 0.30
			log_message("Световой конус «Идеальный Метаморфоз»: Наносимый %s урон повышен на +30%%." % unit.display_name)
		"let_past_stay_behind":
			unit.stats.crit_dmg += 0.36
			log_message("Световой конус «Пусть прошлое остаётся позади»: Крит. урон %s повышен на +36%%." % unit.display_name)
		"farewell_before_awakening":
			unit.stats.break_effect += 0.50
			log_message("Световой конус «Прощание перед пробуждением»: Эффект пробития %s повышен на +50%%." % unit.display_name)
		"last_summer":
			log_message("Световой конус «Последнее лето»: Экипирован на %s (урон бонус-атак +30%%, наложение «Закрой глаза»)." % unit.display_name)
		"alone_again":
			var cur_relic_hp_pct := float(unit.get_meta("relic_hp_pct", 0.0))
			unit.set_meta("relic_hp_pct", cur_relic_hp_pct + 0.30)
			var base_hp := float(unit.get_meta("base_hp_original", unit.stats.max_hp))
			unit.stats.max_hp += base_hp * 0.30
			unit.stats.hp += base_hp * 0.30
			log_message("Световой конус «И вновь я один»: Макс. HP %s повышено на +30%%." % unit.display_name)
		# --- НОВЫЕ КОНУСЫ ВЕРСИИ 1.1 ---
		"monument_of_silence":
			for ally in allies:
				ally.statuses.atk_buff_percent += 0.25
				ally.statuses.atk_buff_turns = 2
				ally.statuses.atk_buff_source = "Памятник тишине"
			log_message("Конус «Памятник тишине»: СА всех союзников повышена на +25%% на 2 хода.")
			
		"impulse":
			var owner_def: float = unit.stats.def
			var relic_def_pct: float = float(unit.get_meta("relic_def_pct", 0.0))
			var effective_def: float = owner_def * (1.0 + relic_def_pct)
			var shield_amt: float = effective_def * 0.20
			
			for ally in allies:
				apply_shield(ally, shield_amt, 2, "Напор (конус)")
			log_message("Конус «Напор»: на всех союзников наложен щит прочностью %d на 2 хода." % int(shield_amt))
			
		"warm_embraces":
			unit.stats.crit_rate += 0.20
			log_message("Конус «В тёплых объятиях»: Крит. шанс %s повышен на +20%%." % unit.display_name)
			
		"echoes_of_the_past":
			# Эффект угасания урона ульты и восстановления ХП рассчитывается во время боя
			log_message("Конус «Отголоски прошлого»: Экипирован на %s." % unit.display_name)
			
		"forget_past_self":
			unit.stats.crit_dmg += 0.25
			log_message("Конус «Забудь прошлое Я»: Крит. урон %s повышен на +25%%." % unit.display_name)
			
		"save_the_world_plan":
			log_message("Световой конус «План по спасению мира»: Экипирован на %s." % unit.display_name)
			
		"edge_of_existence":
			unit.stats.crit_dmg += 0.40
			log_message("Конус «Рубеж Бытия»: Крит. урон %s повышен на +40%%." % unit.display_name)
		"apocalypse":
			log_message("Конус «Апокалипсис»: Экипирован на %s." % unit.display_name)
			
		"leak":
			unit.stats.effect_hit_rate += 0.40
			unit.set_meta("lc_leak_turns", 3)
			unit.set_meta("lc_leak_skip_tick", true)
			log_message("Конус «Утечка»: ШПЭ %s увеличен на +40%% на 3 хода." % unit.display_name)
			
		"new_life_start":
			# Записываем прибавку +24% к защите в мета-проценты реликвий
			var cur_def_pct: float = float(unit.get_meta("relic_def_pct", 0.0))
			unit.set_meta("relic_def_pct", cur_def_pct + 0.24)
			# Мутация unit.stats.def УДАЛЕНА. Все расчеты теперь идут динамически через get_effective_def_complete
			
			# Пересчитываем защиту юнита с учетом нового процента
			var base_def: float = float(unit.get_meta("base_def_original", unit.stats.def))
			unit.stats.def = base_def * (1.0 + cur_def_pct + 0.24)
			unit.set_meta("base_def", unit.stats.def)
			
			# Бафф Сопротивления ко всем типам урона на +12% для всех союзников
			for ally in allies:
				ally.set_meta("lc_all_res_bonus", 0.12)
			log_message("Конус «Начало новой жизни»: Защита %s повышена на +24%%, все союзники получили +12%% Сопротивления урону." % unit.display_name)
			
		"moon_dance":
			unit.stats.crit_rate += 0.16
			log_message("Конус «Танец при луне»: Крит. шанс %s повышен на +16%%." % unit.display_name)
			
		"tango_of_world_saviors":
			var cur_relic_hp_pct := float(unit.get_meta("relic_hp_pct", 0.0))
			unit.set_meta("relic_hp_pct", cur_relic_hp_pct + 0.35)
			var base_hp := float(unit.get_meta("base_hp_original", unit.stats.max_hp))
			unit.stats.max_hp += base_hp * 0.35
			unit.stats.hp += base_hp * 0.35
			log_message("Световой конус «Танго спасителей мира»: Макс. HP %s повышено на +35%%." % unit.display_name)
			
		"flow_of_blood":
			unit.stats.crit_rate += 0.22
			log_message("Световой конус «Течение крови»: Крит. шанс %s повышен на +22%%." % unit.display_name)
		"my_favorite_candy":
			unit.stats.crit_dmg += 0.40
			log_message("Световой конус «Моя любимая конфета»: Крит. урон %s повышен на +40%%." % unit.display_name)
			
		"inevitable_fall":
			# Аддитивный бафф ХП (+30%) от чистой базы
			var current_hp_pct: float = float(unit.get_meta("relic_hp_pct", 0.0))
			unit.set_meta("relic_hp_pct", current_hp_pct + 0.30)
			recalculate_unit_max_hp(unit)
			log_message("Конус «Падение мира неизбежно»: Макс. ХП %s повышено на +30%%." % unit.display_name)
		"mirror_illusion":
			unit.set_meta("lc_atk_pct_bonus", float(unit.get_meta("lc_atk_pct_bonus", 0.0)) + 0.20)
			unit.set_meta("mirror_illusion_triggers", 3)
			log_message("Конус «Зеркальная иллюзия»: СА %s повышена на +20%%." % unit.display_name)
			
		"scorching_gaze":
			unit.stats.crit_dmg += 0.25
			log_message("Конус «Палящий взор»: Крит. урон %s повышен на +25%%." % unit.display_name)
			
		"concert_dead":
			unit.set_meta("relic_err_bonus", float(unit.get_meta("relic_err_bonus", 0.0)) + 0.12)
			log_message("Конус «Концерт для мертвецов»: ВЭ %s повышена на +12%%." % unit.display_name)
			
		"sun_eclipses_moon":
			unit.stats.crit_rate += 0.22
			log_message("Конус «Солнце, затмевающее луну»: Крит. шанс %s повышен на +22%%." % unit.display_name)
			
		"feel_my_presence":
			unit.stats.crit_dmg += 0.40
			log_message("Конус «Ощути моё присутствие»: Крит. урон %s повышен на +40%%." % unit.display_name)
			
		"quarantine":
			log_message("Конус «Поместить в карантин»: Экипирован на %s." % unit.display_name)
			
		"corrupted_save":
			unit.add_speed_modifier(0.18, 0.0)
			add_console_vectors(10)
			unit.set_meta("immersion_turns", 3)
			unit.set_meta("immersion_skip_tick", true)
			log_message("Конус «Повреждённое сохранение»: Скорость %s повышена на +18%%, получено 10 Векторов, статус «Погружение» на 3 хода!" % unit.display_name)
			
		"server_crash_moment":
			log_message("Конус «Момент, когда падают сервера»: Экипирован на %s (Бинарный урон +40%%)." % unit.display_name)
			
		"first_minutes_of_war":
			log_message("Конус «Первые минуты войны»: Экипирован на %s (получаемый урон снижен на 20%%)." % unit.display_name)

		"history_soaked_in_blood":
			unit.stats.atk *= 1.40
			unit.set_meta("blood_soaked_recorded_dmg", 0.0)
			unit.set_meta("blood_soaked_dmg_red_stacks", 0)
			log_message("Конус «История, вымоченная в крови»: СА %s повышена на +40%%." % unit.display_name)

		"why_did_you_remember_me":
			unit.stats.atk *= 1.40
			unit.set_meta("remember_me_recorded_outgoing", 0.0)
			unit.set_meta("remember_me_in_position", false)
			log_message("Конус «Почему ты вспомнила меня?»: СА %s повышена на +40%%." % unit.display_name)
			
		"behind_the_curtains":
			unit.stats.crit_rate += 0.22
			log_message("Световой конус «Выход из-за кулис»: Крит. шанс %s повышен на +22%%." % unit.display_name)
			
		"i_will_become_god":
			unit.stats.spd += 12.0
			unit.set_meta("base_spd_original", float(unit.get_meta("base_spd_original", unit.stats.spd)) + 12.0)
			unit.recalculate_action_value()
			log_message("Световой конус «Я стану богом»: Базовая скорость %s повышена на +12 ед." % unit.display_name)
			
		"solo_dinner":
			unit.set_meta("solo_dinner_used_this_turn", false)
			log_message("Световой конус «Ужин в одного»: Экипирован на %s." % unit.display_name)
		"world_destroyers_gathering":
			unit.stats.crit_dmg += 0.24
			log_message("⚔ Световой конус «Собрание уничтожителей мира»: Крит. урон %s повышен на +24%%." % unit.display_name)
		"synthesis_of_sins":
			unit.stats.break_effect += 0.60
			log_message("🌪 Световой конус «Синтез грехов»: Эффект пробития %s повышен на +60%%." % unit.display_name)
		"she_who_loves_love":
			unit.stats.break_effect += 0.48
			log_message("💖 Световой конус «Та, кто любит любовь»: Эффект пробития %s повышен на +48%%." % unit.display_name)
		"communication_i_believed_in":
			unit.stats.break_effect += 0.60
			gain_energy_with_err(unit, 30.0)
			unit.set_meta("new_life_active", false)
			unit.set_meta("new_life_basic_count", 0)
			log_message("⚡ Световой конус «Общение, в которое я верила»: ЭП %s +60%%, восстановлено 30 энергии." % unit.display_name)
		"doomed_recipient":
			unit.set_meta("sepsis_stacks", 0)
			log_message("🩸 Световой конус «Обречённый реципиент»: Экипирован на %s." % unit.display_name)
		"written_on_godot":
			unit.set_meta("relic_hp_pct", float(unit.get_meta("relic_hp_pct", 0.0)) + 0.20)
			recalculate_unit_max_hp(unit)
			unit.set_meta("written_on_godot_used_this_turn", false)
			log_message("💻 Световой конус «Написано на Godot!»: Макс. ХП %s повышено на +20%%." % unit.display_name)
		"world_where_happy":
			unit.set_meta("relic_hp_pct", float(unit.get_meta("relic_hp_pct", 0.0)) + 0.36)
			recalculate_unit_max_hp(unit)
			log_message("💻 Световой конус «Мир, в котором ты счастлива»: Макс. ХП %s повышено на +36%%." % unit.display_name)
		"thus_fell_past_me":
			unit.set_meta("relic_hp_pct", float(unit.get_meta("relic_hp_pct", 0.0)) + 0.36)
			recalculate_unit_max_hp(unit)
			unit.set_meta("past_me_emergency_cd", 0)
			log_message("🔥 Световой конус «И так пала прошлая \"Я\"»: Макс. ХП %s повышено на +36%%." % unit.display_name)
			
		"carefree_days":
			unit.add_speed_modifier(0.18, 0.0)
			unit.set_meta("carefree_days_spd_turns", 3)
			unit.set_meta("carefree_days_spd_skip_tick", true)
			log_message("Световой конус «Беспечные деньки»: Скорость %s повышена на +18%% на 3 хода." % unit.display_name)

		"unfading_star":
			unit.stats.break_effect += 0.60
			gain_energy_with_err(unit, 50.0)
			unit.set_meta("unfading_star_mode", "day")
			unit.add_speed_modifier(0.14, 0.0)
			log_message("⭐ Световой конус «Неугасающая звезда»: Эффект пробития %s повышен на +60%%, восстановлено 50 энергии, статус «День» (+14%% скорости)." % unit.display_name)
			
# Новый метод активации техник Атаки и Поддержки в battle_manager.gd:
func _apply_all_techniques(selected_attacker_id: String) -> void:
	var has_marina := false
	
	
	# 1. Активируем ВСЕ техники Поддержки (срабатывают всегда, если герой в пати)
	for ally in allies:
		if ally.is_alive():
			match ally.id:
				ArseniyAbilities.ID:
					ArseniyAbilities.apply_technique(ally)
					log_message("Техника поддержки Арсения: «Новая разработка» +20%% СА на 2 хода.")
				"danill":
					var def_val: float = get_effective_def_complete(ally)
					var shield_amount: float = def_val * 0.24 + 150.0
					for target_ally in allies:
						apply_shield(target_ally, shield_amount, 2, "Техника Данилла")
					log_message("Техника поддержки Данилла: На всех наложен щит %d на 2 хода." % int(shield_amount))
				SaraAbilities.ID:
					SaraAbilities.apply_technique_to_team(allies, self)
				"dotseva":
					# ИСПРАВЛЕНО: Теперь это техника ПОДДЕРЖКИ. 
					# Дает бонусы Доцевой автоматически при входе в бой. Без нанесения урона!
					add_calibration_stacks(ally, 20)
					ally.statuses.self_atk_buff_percent += 0.10
					ally.statuses.self_atk_buff_turns = 3
					ally.statuses.self_atk_buff_source = "Техника Доцевой"
					log_message("Техника поддержки Доцевой: получено 20 зарядов Калибровки и +10%% СА на 3 хода.")
				MarinaAbilities.ID:
					has_marina = true 
				# Внутри _apply_all_techniques() -> match ally.id:
				"milena":
					# Техника Поддержки: автоматически активирует Навык E без затрат SP
					ally.set_meta("milena_overtone_turns", 3)
					ally.set_meta("milena_overtone_skip_tick", true)
					update_milena_overtone_spd_buff(ally, true)
					log_message("Техника поддержки Милены: на старте боя активирован «Обертон» на 3 хода.")
				"naama": # <--- ДОБАВИТЬ ЭТО
					for enemy in enemies:
						NaamaAbilities.add_intox_stacks(enemy, 3, self)
					log_message("Техника поддержки Наамы: все противники получили 3 стака Опьянения.")
				"lenskaya": # <--- ДОБАВИТЬ ЭТО
					for target_ally in allies:
						target_ally.set_meta("lenskaya_tech_fua_buff_turns", 2)
						target_ally.set_meta("lenskaya_tech_fua_buff_skip_tick", true)
					log_message("Техника поддержки Ленской: урон бонус-атак союзников повышен на 40% на 2 хода.")
				"isaac": # <--- ДОБАВИТЬ ЭТО
					var energy_restore := ally.max_energy * 0.50
					gain_energy_with_err(ally, energy_restore)
					log_message("Техника поддержки Айзека: восполнено 50%% энергии на старте боя (+%d ед.)." % int(energy_restore))
				"keloist": # <--- ДОБАВИТЬ ЭТО
					var best_ally: CombatUnit = null
					for target_ally in allies:
						if target_ally.is_alive() and target_ally != ally:
							if best_ally == null or target_ally.stats.atk > best_ally.stats.atk:
								best_ally = target_ally
					if best_ally:
						best_ally.set_meta("keloist_orthoshield_turns", 3)
						best_ally.set_meta("keloist_orthoshield_skip_tick", true)
						log_message("Техника поддержки Келойста: На союзника %s с наивысшей СА наложен Ортощит на 3 хода." % best_ally.display_name)
				"jeff": # ДОБАВЛЕНО: Техника поддержки Джеффа
					ally.set_meta("jeff_make_noise_active", true)
					
					# Находим противника с наивысшим макс. ХП
					var strongest: CombatUnit = null
					for enemy in enemies:
						if enemy.is_alive():
							if strongest == null or enemy.stats.max_hp > strongest.stats.max_hp:
								strongest = enemy
								
					if strongest:
						JeffAbilities.apply_bass_listen(ally, strongest, self, 2)
						log_message("Техника поддержки Джеффа: активирован статус «Пошумите!», на %s наложена метка «Бассы! Слушай!» на 2 хода." % strongest.display_name)
				"valramors":
					for target_ally in allies:
						if target_ally.is_alive():
							target_ally.set_meta("valramors_tech_ignore_turns", 2)
							target_ally.set_meta("valramors_tech_ignore_skip_tick", true)
					log_message("Техника поддержки Валраморса: Все союзники игнорируют 15%% защиты противников на 2 хода.")
				"sara_admin":
					SaraAdminAbilities.add_vectors(20, self)
					for target_ally in allies:
						if target_ally.is_alive():
							target_ally.set_meta("sara_tech_binary_turns", 3)
							target_ally.set_meta("sara_tech_binary_skip_tick", true)
					log_message("Техника поддержки Сары: Получено +20 Векторов, Бинарный урон отряда повышен на +30%% на 3 хода.")
				"arseniy_admin":
					var sara_adm := get_sara_admin_unit()
					if sara_adm and sara_adm.is_alive():
						SaraAdminAbilities.add_vectors(10, self) # Через Сару (с учётом буфера)
					else:
						var isaac_adm := get_isaac_admin_unit()
						if isaac_adm and isaac_adm.is_alive():
							IsaacAdminAbilities.add_vectors(isaac_adm, 10, self)
						else:
							set_console_vectors(get_console_vectors() + 10)
					log_message("Техника поддержки Арсения: Получено +10 Векторов на старте боя.")
				"dasha_admin":
					var dasha_u := get_dasha_admin_unit()
					if dasha_u and dasha_u.is_alive():
						DashaAdminAbilities.add_digital_footprint(dasha_u, 10, self)
					for target_ally in allies:
						if target_ally.is_alive():
							target_ally.set_meta("dasha_tech_reduce_turns", 2)
							target_ally.set_meta("dasha_tech_reduce_skip_tick", true)
					log_message("Техника поддержки Даши: Получено +10 Цифровых следов, входящий урон отряда снижен на 40%% на 2 хода.")
				"katarina":
					KatarinaAbilities.apply_technique(ally, self)
				"dotseva_crimson_tears":
					DotsevaCrimsonTearsAbilities.apply_technique(ally, self)
				"marina_sky_guardian":
					MarinaSkyGuardianAbilities.apply_technique(ally, self)
				"sanguinia":
					SanguiniaAbilities.execute_technique(ally, self)
				"sara_harbinger":
					gain_skill_point()
					for a in allies:
						if a != null and a.is_alive() and ("harbingers_of_war" in FactionSystem.get_unit_factions(a.id)):
							a.set_meta("sara_harbinger_tech_atk_turns", 2)
							a.set_meta("sara_harbinger_tech_atk_skip_tick", true)
							a.statuses.atk_buff_percent += 0.35
					log_message("Техника поддержки Сары • Предвестницы войны: Восстановлено +1 ОН, СА всех Предвестников войны повышена на +35%% на 2 хода!")
				"dyad":
					DyadAbilities.apply_technique_battle_start(ally, self)
				"jeff_light_devourer":
					JeffLightDevourerAbilities.apply_technique(ally, self)
					
					
	# 2. Активируем ЕДИНСТВЕННУЮ выбранную Атакующую технику
	var attacker_unit: CombatUnit = null
	for ally in allies:
		if ally.id == selected_attacker_id:
			attacker_unit = ally
			break
			
	var is_attacker_shoji := selected_attacker_id == ShojiAbilities.ID
	var is_attacker_dasha := selected_attacker_id == "dasha"
	var is_attacker_kaori := selected_attacker_id == KaoriAbilities.ID
	var is_attacker_kirill := selected_attacker_id == PusenkovAbilities.ID
	var is_attacker_vika := selected_attacker_id == "vika"
	var is_attacker_rimes := selected_attacker_id == "rimes"
	var is_attacker_musienko := selected_attacker_id == "musienko" 
	var is_attacker_joan := selected_attacker_id == "joan" 
	var is_attacker_joan_spirit := selected_attacker_id == "joan_spirit"
	var is_attacker_isaac_admin := selected_attacker_id == "isaac_admin"
	var is_attacker_shoji_swan := selected_attacker_id == "shoji_swan"
	var is_attacker_lenskaya_am := selected_attacker_id == "lenskaya_antimatter"
	var is_attacker_lenskaya_sg := selected_attacker_id == "lenskaya_sky_guardian"
	var is_attacker_rimes_asc := selected_attacker_id == "rimes_ascension"
	var is_attacker_kaori_sg := selected_attacker_id == "kaori_sky_guardian"
	var is_attacker_pusenkov_sg := selected_attacker_id == "pusenkov_sky_guardian"
	var is_attacker_sicir := selected_attacker_id == "sicir"
	var is_attacker_mikhail := selected_attacker_id == "mikhail"
	var is_attacker_dotseva_sg := selected_attacker_id == "dotseva_sky_guardian"
	var is_attacker_matvey_sg := selected_attacker_id == "matvey_sky_guardian"
	var is_attacker_satomi := selected_attacker_id == "satomi"
	var is_attacker_musienko_ld := selected_attacker_id == "musienko_light_devourer"
	var is_attacker_naama_ld := selected_attacker_id == "naama_light_devourer"
	var is_attacker_danil_ld := selected_attacker_id == "danil_light_devourer"
	
	var has_attacker_tech := is_attacker_shoji or is_attacker_dasha or is_attacker_kaori or is_attacker_kirill or is_attacker_vika or is_attacker_rimes or is_attacker_joan or is_attacker_musienko or is_attacker_joan_spirit or is_attacker_isaac_admin or is_attacker_shoji_swan or is_attacker_lenskaya_am or is_attacker_lenskaya_sg or is_attacker_rimes_asc or is_attacker_kaori_sg or is_attacker_pusenkov_sg or is_attacker_sicir or is_attacker_mikhail or is_attacker_dotseva_sg or is_attacker_matvey_sg or is_attacker_satomi or is_attacker_musienko_ld or is_attacker_naama_ld or is_attacker_danil_ld
	
	if has_attacker_tech and attacker_unit and not LevelManager.is_tutorial:
		start_attack_action()
		match selected_attacker_id:
			"dotseva_sky_guardian":
				DotsevaSkyGuardianAbilities.apply_technique(attacker_unit, self)
			"mikhail":
				MikhailAbilities.apply_technique(self)
			"pusenkov_sky_guardian":
				PusenkovSkyGuardianAbilities.apply_technique(enemies, attacker_unit, self)
			"sicir":
				SicirAbilities.apply_technique(enemies, attacker_unit, self)
			"kaori_sky_guardian":
				KaoriSkyGuardianAbilities.apply_technique(enemies, attacker_unit, self)
			ShojiAbilities.ID:
				for enemy in enemies:
					if enemy.is_alive():
						enemy.set_meta("shoji_burn_stacks", 1)
						enemy.set_meta("shoji_burn_turns", 3)
				log_message("Атакующая техника Сёдзи: Все противники получили 1 уровень Горения Сёдзи на 3 хода.")
			"dasha":
				execute_dasha_bonus_attack(attacker_unit)
			KaoriAbilities.ID:
				var max_hp_enemy: CombatUnit = null
				for enemy in enemies:
					if enemy.is_alive():
						if max_hp_enemy == null or enemy.stats.max_hp > max_hp_enemy.stats.max_hp:
							max_hp_enemy = enemy
				if max_hp_enemy:
					var tgh_reduction := max_hp_enemy.max_toughness * 0.30
					max_hp_enemy.toughness = maxf(max_hp_enemy.toughness - tgh_reduction, 0.0)
					max_hp_enemy.set_meta("phys_res_reduced_turns", 2)
					log_message("Атакующая техника Каори: %s получил %d урона стойкости и −20%% физ. сопр. на 2 хода." % [max_hp_enemy.display_name, int(tgh_reduction)])
			PusenkovAbilities.ID:
				for enemy in enemies:
					if enemy.is_alive():
						var res := calc_dmg(attacker_unit, enemy, 1.50)
						deal_damage(enemy, res.damage, attacker_unit)
				attacker_unit.gain_energy(attacker_unit.max_energy * 0.30)
				log_message("Атакующая техника Кирилла: нанес 150%% ветра всем врагам и восстановил 30%% энергии.")
			"vika":
				for enemy in enemies:
					if enemy.is_alive():
						var res := calc_dmg(attacker_unit, enemy, 1.30)
						deal_damage(enemy, res.damage, attacker_unit)
				log_message("Атакующая техника Вики: нанесла 130%% СА квантового урона всем врагам.")
			"rimes":
				var max_hp_enemy: CombatUnit = null
				for enemy in enemies:
					if enemy.is_alive():
						if max_hp_enemy == null or enemy.stats.max_hp > max_hp_enemy.stats.max_hp:
							max_hp_enemy = enemy
				if max_hp_enemy:
					var res := calc_dmg(attacker_unit, max_hp_enemy, 3.00)
					deal_damage(max_hp_enemy, res.damage, attacker_unit, attacker_unit.element, res.crit)
				
				# Немедленно дает 1 стак Таланта
				RimesAbilities.increment_talent_stacks(attacker_unit, self)
			"musienko": # ДОБАВЛЕНО: Атакующая техника Мусиенко
				# Мгновенно вводим Мусиенко в состояние «Аннигиляция бытия»
				attacker_unit.set_meta("musienko_annihilation_active", true)
				attacker_unit.set_meta("musienko_annihilation_spd_bonus", 80.0)
				attacker_unit.add_speed_modifier(0.0, 80.0)
				attacker_unit.recalculate_action_value()
				
				if attacker_unit.get_meta("light_cone_id", "") == "inevitable_fall":
					attacker_unit.set_meta("inevitable_fall_wrath_turns", 3)
					attacker_unit.set_meta("inevitable_fall_wrath_skip_tick", true)
					log_message("🌋 Конус «Падение мира»: Навык E активирован Техникой! На Мусиенко наложен статус «Проявление Гнева» на 3 хода.")
				
				# Наносим урон 160% от макс. ХП всем противникам
				for enemy in enemies:
					if enemy.is_alive():
						var res := calc_dmg(attacker_unit, enemy, 1.60)
						deal_damage(enemy, res.damage, attacker_unit, attacker_unit.element, res.crit)
				log_message("⚡ Атакующая техника Мусиенко: нанес всем 160%% ХП огненного урона и вошел в состояние «Аннигиляция бытия»!")
			"joan":
				for enemy in enemies:
					if enemy.is_alive():
						var res := calc_dmg(attacker_unit, enemy, 0.50)
						deal_damage(enemy, res.damage, attacker_unit)
						
						# Накладываем уязвимость +20% на 1 ход
						enemy.set_meta("joan_tech_vuln_turns", 1)
				log_message("Атакующая техника Жоана: нанес всем 50%% СА урона и наложил уязвимость +20%% на 1 ход.")
			"joan_spirit":
				var wish_gain: int = 2
				
				# Проверка наличия 4 Эмпирейцев в отряде
				var f_map: Dictionary = get_meta("active_factions", {})
				var empyreans_count: int = int(f_map.get("empyreans", 0))
				if empyreans_count >= 4:
					wish_gain += 4
					log_message("🏛 Синергия Эмпирейцев [4]: Техника даёт +4 дополнительных заряда «Последнего желания»!")
					
				JoanSpiritAbilities.add_last_wish(attacker_unit, wish_gain, self)
				
				for enemy in enemies:
					if enemy.is_alive():
						var res := calc_dmg(attacker_unit, enemy, 2.10)
						deal_damage(enemy, res.damage, attacker_unit, CombatConstants.Element.IMAGINARY, res.crit)
						
				log_message("⚔ Атакующая техника Жоана: получено +%d «Последнего желания», нанесено 210%% урона всем врагам!" % wish_gain)
			"isaac_admin":
				IsaacAdminAbilities.add_vectors(attacker_unit, 15, self)
				attacker_unit.set_meta("is_binary_attack", true)
				for enemy in enemies:
					if enemy.is_alive():
						var res := calc_dmg(attacker_unit, enemy, 1.60, 0.0, false, 0.0, 0.0, false, true, "Binary")
						deal_damage(enemy, res.damage, attacker_unit, CombatConstants.Element.PHYSICAL, res.crit, "Binary")
				attacker_unit.remove_meta("is_binary_attack")
				log_message("⚔ Атакующая техника Айзека: нанесено 160%% Бинарного урона всем врагам, получено +15 Векторов!")
			"shoji_swan":
				ShojiSwanAbilities.apply_technique(enemies, attacker_unit, self)
			"lenskaya_antimatter":
				LenskayaAntimatterAbilities.execute_technique(attacker_unit, self)
			"lenskaya_sky_guardian":
				LenskayaSkyGuardianAbilities.execute_technique(attacker_unit, self)
			"rimes_ascension":
				RimesAscensionAbilities.execute_technique(attacker_unit, self)
			"matvey_sky_guardian":
				MatveySkyGuardianAbilities.execute_technique(attacker_unit, self)
			"matvey_admin":
				MatveyAdminAbilities.execute_technique(attacker_unit, self)
			"lenskaya_admin":
				LenskayaAdminAbilities.execute_technique(attacker_unit, self)
			"rimes_admin":
				RimesAdminAbilities.execute_technique(attacker_unit, self)
			"satomi":
				SatomiAbilities.execute_technique(attacker_unit, self)
			"musienko_light_devourer":
				MusienkoLightDevourerAbilities.apply_technique(attacker_unit, self)
			"naama_light_devourer":
				NaamaLightDevourerAbilities.apply_technique(attacker_unit, self)
			"danil_light_devourer":
				DanilLightDevourerAbilities.apply_technique(attacker_unit, self)
		finish_attack_action()

	# 3. Активируем технику Марины
	if has_marina:
		var marina_unit := get_marina_unit()
		if marina_unit:
			MarinaAbilities.apply_technique(enemies, marina_unit)
			var target_to_advance: CombatUnit = null
			if has_attacker_tech and attacker_unit:
				target_to_advance = attacker_unit
			elif not allies.is_empty():
				target_to_advance = allies[0]
			if target_to_advance:
				target_to_advance.advance_action(100.0)
				log_message("Техника Марины: враги задержаны, %s продвинут на 100%%." % target_to_advance.display_name)
				
	# 4. Активируем технику Вельзевул
	var velz_tech_u := get_velzebul_unit()
	if velz_tech_u and velz_tech_u.is_alive():
		VelzebulAbilities.execute_technique(allies, velz_tech_u, self)
										
func _advance_to_next_turn() -> void:
	if beel_phase2_cinematic_frozen:
		return
	while (has_meta("is_selecting_ult_target") and get_meta("is_selecting_ult_target")) or _is_processing_ult_queue or not ult_queue.is_empty() or has_meta("tutorial_paused") or (has_meta("leopard_room_active") and bool(get_meta("leopard_room_active"))) or (has_meta("is_rauni_acting") and bool(get_meta("is_rauni_acting"))):
		if get_tree() and not TeamConfig.is_test_mode_battle:
			await get_tree().create_timer(0.1).timeout
		else:
			break

	# Единая проверка превышения лимита циклов для Уровней
	var cur_c := get_current_cycles()
	if battle_mode.begins_with("memory_hall_"):
		if battle_mode == "memory_hall_4":
			var spent := (memory_hall_half1_spent_cycles + cur_c) if memory_hall_half == 2 else cur_c
			if spent > 28:
				phase = Phase.DEFEAT
				log_message("⏳ Время истекло! Превышен лимит 28 циклов Зала воспоминаний. Поражение!")
				battle_ended.emit(false)
				return
		else:
			if cur_c > 14:
				phase = Phase.DEFEAT
				log_message("⏳ Время истекло! Превышен лимит 14 циклов Зала воспоминаний. Поражение!")
				battle_ended.emit(false)
				return
	elif battle_mode.begins_with("pure_fiction_"):
		var limit := PureFictionManager.get_cycles_limit(pure_fiction_floor)
		if cur_c >= limit:
			log_message("⏳ Лимит циклов (%d) Чистого вымысла исчерпан! Завершение половины." % limit)
			_end_pure_fiction_half("cycles_exceeded")
			return
	elif has_cycle_limit() and cur_c >= get_cycle_limit():
		phase = Phase.DEFEAT
		log_message("⏳ Время истекло! Превышен лимит циклов (%d). Поражение!" % get_cycle_limit())
		battle_ended.emit(false)
		return
		
	if _check_battle_end():
		return

	var result := ActionValueSystem.get_next_actor(get_all_units())
	current_unit = result.unit
	if current_unit == null:
		return

	var tick_val: float = float(result.get("tick", 0.0))
	
	if tick_val > 0.0 and sara_talent_active:
		release_sara_buffer()
		
	accumulated_av += tick_val
	if beel_satiety_active and not beel_satiety_scripted_lock and tick_val > 0.0 and phase == Phase.RUNNING:
		beel_satiety_av_accum += tick_val
		while beel_satiety_av_accum >= 20.0 and phase == Phase.RUNNING:
			beel_satiety_av_accum -= 20.0
			modify_beelzebub_satiety(-BeelzebubDevourerBoss.SATIETY_DRAIN_PER_20_AV, "Прошло 20 ИД")
		if phase != Phase.RUNNING:
			return

	if battle_mode.begins_with("memory_hall_"):
		var mh_now_cycle: int = get_current_cycles()
		if mh_now_cycle > _memory_hall_last_cycle:
			while _memory_hall_last_cycle < mh_now_cycle:
				_memory_hall_last_cycle += 1
				_execute_memory_hall_turbulence()
				if _check_battle_end():
					return

	if is_anomaly_simulation_mode():
		var now_cycle: int = get_current_cycles()
		if now_cycle != _anomaly_last_cycle_applied:
			_anomaly_last_cycle_applied = now_cycle
			var cycle_buff: float = LevelManager.get_anomaly_cycle_dmg_buff(now_cycle)
			var hs_mult: float = LevelManager.get_anomaly_cycle_heal_shield_mult(now_cycle)
			var beel_spd_bonus: float = LevelManager.get_anomaly_beelzebub_cycle_spd_bonus(now_cycle) if battle_mode == "anomaly_simulation_beelzebub" else 0.0
			set_meta("anomaly_heal_shield_mult", hs_mult)
			for a in allies:
				if a != null:
					a.set_meta("anomaly_heal_shield_mult", hs_mult)
					unit_updated.emit(a)
			for e in enemies:
				if e != null and e.is_alive():
					e.set_meta("anomaly_cycle_dmg_buff", cycle_buff)
					if battle_mode == "anomaly_simulation_beelzebub" and e.id == "beelzebub_devourer":
						var base_spd: float = float(e.get_meta("base_spd_original", BeelzebubDevourerBoss.BASE_SPD))
						var old_eff_spd: float = e.stats.get_effective_spd()
						e.stats.spd = base_spd * (1.0 + beel_spd_bonus)
						e.set_meta("anomaly_cycle_spd_buff", beel_spd_bonus)
						var new_eff_spd: float = e.stats.get_effective_spd()
						e.on_speed_changed(old_eff_spd, new_eff_spd)
					unit_updated.emit(e)
			if cycle_buff > 0.0:
				log_message("🌀 Симуляция Аномалий: Цикл %d! Урон врагов увеличен на +%d%%!" % [now_cycle, int(cycle_buff * 100.0)])
			if beel_spd_bonus > 0.0:
				log_message("⚡ Симуляция Аномалий: Цикл %d! Скорость Вельзевул повышена на +%d%%!" % [now_cycle, int(beel_spd_bonus * 100.0)])
			if hs_mult < 1.0:
				log_message("🌀 Симуляция Аномалий: Цикл %d! Исцеление и прочность щитов снижены (множитель: %.1f%%)!" % [now_cycle, hs_mult * 100.0])

	if arya_active and tick_val > 0.0:
		arya_remaining -= tick_val
		arya_changed.emit(true, arya_remaining)
		if arya_remaining <= 0.0:
			_end_arya()
	if candy_party_level == 5 and candy_party_active and tick_val > 0.0:
		CandyPartyManager.tick_party_av(self, tick_val)

	if battle_mode.begins_with("pure_fiction_") and pure_fiction_is_surge and tick_val > 0.0:
		pure_fiction_surge_av_remaining -= tick_val
		if pure_fiction_surge_av_remaining <= 0.0:
			_end_pure_fiction_surge()

	action_order_changed.emit()

	check_sanguinia_pending_forced_skill()

	if current_unit.statuses.skip_next_turn:
		if current_unit.is_ally and MatveySkyGuardianAbilities.is_olymp_zone_active(self):
			current_unit.statuses.skip_next_turn = false
			current_unit.statuses.skip_next_turn_source = ""
			current_unit.remove_meta("charmed_by_naama")
			log_message("🏛 Зона «Олимп»: %s защищен от эффектов контроля!" % current_unit.display_name)
		else:
			current_unit.statuses.skip_next_turn = false
			current_unit.set_meta("cc_turn_skipped_count", int(current_unit.get_meta("cc_turn_skipped_count", 0)) + 1)
			var reason := current_unit.statuses.skip_next_turn_source if current_unit.statuses.skip_next_turn_source != "" else "Заморозка"
			log_message("%s пропускает ход (%s)" % [current_unit.display_name, reason])
			current_unit.statuses.skip_next_turn_source = ""
			current_unit.remove_meta("charmed_by_naama")
			unit_updated.emit(current_unit)
			_end_turn(current_unit)
			check_sanguinia_pending_forced_skill()
			return

	_process_turn_start_statuses(current_unit)
	if not current_unit.is_alive():
		_end_turn(current_unit)
		return
	_update_marina_e4()

	if current_unit.id == KaoriAbilities.ID and current_unit.is_alive():
		if current_unit.eidolon >= 4 and _is_only_one_elite_enemy():
			var target := get_living_enemies()[0]
			if not CombatConstants.Element.PHYSICAL in target.weaknesses:
				target.weaknesses.append(CombatConstants.Element.PHYSICAL)
				target.set_meta("e4_phys_weakness_turns", 3)
				log_message("Эйдолон 4 Каори: наложена Физическая уязвимость на %s на 3 хода!" % target.display_name)

	if current_unit.id == "moon_maiden":
		_waiting_for_player = false
		turn_started.emit(current_unit)
		if get_tree() and not TeamConfig.is_test_mode_battle:
			await get_tree().create_timer(0.4).timeout
		while (has_meta("is_selecting_ult_target") and get_meta("is_selecting_ult_target")) or _is_processing_ult_queue or not ult_queue.is_empty():
			if get_tree() and not TeamConfig.is_test_mode_battle:
				await get_tree().create_timer(0.1).timeout
			else:
				break
		_execute_moon_maiden_turn()
		return

	if current_unit.id == "backup_copy_memosprite":
		current_unit.action_value = 999999.0
		_end_turn(current_unit)
		return

	if current_unit.id == "hiki_memosprite":
		var _hiki_ddos: bool = bool(current_unit.get_meta("hiki_next_ddos", false))
		if _hiki_ddos and not TeamConfig.is_test_mode_battle:
			_waiting_for_player = true
			turn_started.emit(current_unit)
			return
		_waiting_for_player = false
		var _hiki_label: String = "ДДоС-атака" if _hiki_ddos else "Завершить процесс"
		turn_started.emit(current_unit)
		combat_text_spawned.emit(current_unit, _hiki_label, Color(0.25, 0.95, 1.0), "", _hiki_ddos)
		if get_tree() and not TeamConfig.is_test_mode_battle:
			await get_tree().create_timer(0.65).timeout
		while (has_meta("is_selecting_ult_target") and get_meta("is_selecting_ult_target")) or _is_processing_ult_queue or not ult_queue.is_empty():
			if get_tree() and not TeamConfig.is_test_mode_battle:
				await get_tree().create_timer(0.1).timeout
			else:
				break
		MatveyAdminAbilities.execute_hiki_turn(current_unit as Memosprite, null, self)
		_end_turn(current_unit)
		return

	if current_unit.id == "sanguinia_prep":
		_waiting_for_player = false
		turn_started.emit(current_unit)
		if get_tree() and not TeamConfig.is_test_mode_battle:
			await get_tree().create_timer(0.4).timeout
		while (has_meta("is_selecting_ult_target") and get_meta("is_selecting_ult_target")) or _is_processing_ult_queue or not ult_queue.is_empty():
			if get_tree() and not TeamConfig.is_test_mode_battle:
				await get_tree().create_timer(0.1).timeout
			else:
				break
		_execute_sanguinia_prep_turn(current_unit)
		return

	if current_unit.id == "sanguinia_settlement":
		_waiting_for_player = false
		turn_started.emit(current_unit)
		if get_tree() and not TeamConfig.is_test_mode_battle:
			await get_tree().create_timer(0.4).timeout
		while (has_meta("is_selecting_ult_target") and get_meta("is_selecting_ult_target")) or _is_processing_ult_queue or not ult_queue.is_empty():
			if get_tree() and not TeamConfig.is_test_mode_battle:
				await get_tree().create_timer(0.1).timeout
			else:
				break
		_execute_sanguinia_settlement_turn(current_unit)
		return

	if current_unit.id == "jeff_chorus_event":
		_waiting_for_player = false
		turn_started.emit(current_unit)
		if get_tree() and not TeamConfig.is_test_mode_battle:
			await get_tree().create_timer(0.45).timeout
		while (has_meta("is_selecting_ult_target") and get_meta("is_selecting_ult_target")) or _is_processing_ult_queue or not ult_queue.is_empty():
			if get_tree() and not TeamConfig.is_test_mode_battle:
				await get_tree().create_timer(0.1).timeout
			else:
				break
		JeffGreedBoss.execute_chorus_turn(current_unit, self)
		if _check_battle_end():
			return
		_advance_to_next_turn()
		return

	if current_unit.id == "olymp_zone_timer":
		_waiting_for_player = false
		turn_started.emit(current_unit)
		if get_tree():
			await get_tree().create_timer(0.4).timeout
		while (has_meta("is_selecting_ult_target") and get_meta("is_selecting_ult_target")) or _is_processing_ult_queue or not ult_queue.is_empty():
			if get_tree():
				await get_tree().create_timer(0.1).timeout
			else:
				break
		MatveySkyGuardianAbilities.settle_olymp_zone(current_unit, self)
		return

	if current_unit is Memosprite:
		MatveySkyGuardianAbilities.add_memosprite_charge(5.0, self)
		var sprite_actor := current_unit as Memosprite
		if (sprite_actor.has_meta("ego_ready_for_reality") and bool(sprite_actor.get_meta("ego_ready_for_reality"))) or bool(sprite_actor.get_meta("special_skill_ready", false)):
			_waiting_for_player = true
			turn_started.emit(sprite_actor)
			return

		_waiting_for_player = false
		turn_started.emit(sprite_actor)
		if get_tree() and not TeamConfig.is_test_mode_battle:
			await get_tree().create_timer(0.4).timeout
		while (has_meta("is_selecting_ult_target") and get_meta("is_selecting_ult_target")) or _is_processing_ult_queue or not ult_queue.is_empty():
			if get_tree() and not TeamConfig.is_test_mode_battle:
				await get_tree().create_timer(0.1).timeout
			else:
				break
		MarinaSkyGuardianAbilities.check_other_memosprite_action(sprite_actor, self)
		MemospriteSystem.process_turn(sprite_actor, self)
		return

	if current_unit.is_ally and not (current_unit is Memosprite) and int(current_unit.get_meta("beel_starvation_turns", 0)) > 0:
		_waiting_for_player = false
		turn_started.emit(current_unit)
		if get_tree() and not TeamConfig.is_test_mode_battle:
			await get_tree().create_timer(0.35).timeout
		_execute_starvation_forced_basic(current_unit)
		return

	if current_unit.is_ally:
		_waiting_for_player = true
	else:
		_waiting_for_player = false

	turn_started.emit(current_unit)

	if not current_unit.is_ally:
		var enemy_actor := current_unit
		if get_tree() and not TeamConfig.is_test_mode_battle:
			await get_tree().create_timer(0.6).timeout
		while (has_meta("is_selecting_ult_target") and get_meta("is_selecting_ult_target")) or _is_processing_ult_queue or not ult_queue.is_empty():
			if get_tree() and not TeamConfig.is_test_mode_battle:
				await get_tree().create_timer(0.1).timeout
			else:
				break
		_execute_enemy_turn(enemy_actor)
		
func _is_only_one_elite_enemy() -> bool:
	var living := get_living_enemies()
	return living.size() == 1 and living[0].is_elite

func _process_turn_start_statuses(unit: CombatUnit) -> void:
	advance_fua_sequence()
	set_meta("joan_wish_granted_this_turn", false)
	if candy_party_level == 2 and unit != null and not unit.is_ally:
		set_meta("candy_turn_dot_unit", unit)
		set_meta("candy_turn_dot_hit", false)
	if candy_party_level == 3 and unit != null and not unit.is_ally:
		CandyPartyManager.tick_whack_mole_turn(unit, self)
	if unit.is_ally:
		JeffGreedBoss.tick_ally_turn_start(unit, self)
		if not unit.is_alive():
			return
		# Е1 Айзека Админа: Восстанавливает 3 Вектора на старте хода ЛЮБОГО союзника, кроме самого Айзека
		var isaac_adm := get_isaac_admin_unit()
		if isaac_adm and isaac_adm.is_alive() and isaac_adm.eidolon >= 1 and unit != isaac_adm:
			IsaacAdminAbilities.add_vectors(isaac_adm, 3, self)
		# Е1 Ленской • Явление антиматерии: +3 Xaeroh на старте хода любого союзника, кроме самой Ленской
		var lam := get_lenskaya_am_unit()
		if lam and lam.is_alive() and lam.eidolon >= 1 and unit != lam:
			add_xaeroh(3)
		# Тики дебаффов Марко • Берсерка Эмпирейцев в начале хода союзника
		MarcoEmpyreanBerserker.process_ally_turn_start(unit, self)
		# E6 Вельзевул: В начале каждого своего действия восстанавливает 10 Зеро
		if unit.id == "velzebul" and unit.eidolon >= 6:
			add_xaeroh(10)
		if unit.id == "matvey_sky_guardian":
			MatveySkyGuardianAbilities.add_memosprite_charge(10.0, self)
		MatveyAdminAbilities.on_ally_turn_start(unit, self)
		LenskayaAdminAbilities.on_ally_turn_start(unit, self)
		# Марина • Хранитель небес: сброс энергии от других духов и тик зоны «Элизиум»
		if unit.id == "marina_sky_guardian":
			unit.set_meta("marina_sk_other_sprite_energy_triggered", false)
			if unit.get_meta("marina_sk_elysium_skip_start_tick", false):
				unit.set_meta("marina_sk_elysium_skip_start_tick", false)
			elif unit.has_meta("marina_sk_elysium_zone_turns") and int(unit.get_meta("marina_sk_elysium_zone_turns", 0)) > 0:
				var ez_turns := int(unit.get_meta("marina_sk_elysium_zone_turns", 0)) - 1
				unit.set_meta("marina_sk_elysium_zone_turns", ez_turns)
				if ez_turns == 0:
					log_message("🌌 Зона «Элизиум» рассеялась.")
		# Пусенков • Хранитель небес: тик состояния «Проблеск мечтаний» и баффа скорости E2
		if unit.id == "pusenkov_sky_guardian":
			if unit.get_meta("pusenkov_gleam_skip_tick", false):
				unit.set_meta("pusenkov_gleam_skip_tick", false)
			elif unit.has_meta("pusenkov_gleam_of_dreams_turns") and int(unit.get_meta("pusenkov_gleam_of_dreams_turns", 0)) > 0:
				var gleam_t := int(unit.get_meta("pusenkov_gleam_of_dreams_turns", 0)) - 1
				unit.set_meta("pusenkov_gleam_of_dreams_turns", gleam_t)
				if gleam_t == 0:
					for a in get_all_allies_and_memosprites(false):
						if a != null and a.has_meta("pusenkov_gleam_atk_buff"):
							a.remove_meta("pusenkov_gleam_atk_buff")
							unit_updated.emit(a)
					log_message("✨ Действие состояния «Проблеск мечтаний» завершилось.")
			if unit.get_meta("pusenkov_e2_spd_skip_tick", false):
				unit.set_meta("pusenkov_e2_spd_skip_tick", false)
			elif unit.has_meta("pusenkov_e2_spd_turns") and int(unit.get_meta("pusenkov_e2_spd_turns", 0)) > 0:
				var spd_t := int(unit.get_meta("pusenkov_e2_spd_turns", 0)) - 1
				unit.set_meta("pusenkov_e2_spd_turns", spd_t)
				if spd_t == 0:
					unit.remove_speed_modifier(0.12, 0.0)
					log_message("⚡ Бафф скорости Эйдолона 2 Пусенкова завершился.")
		# Сицир Э1: тик баффа силы атаки (+70%)
		if unit.has_meta("sicir_e1_atk_buff_turns") and int(unit.get_meta("sicir_e1_atk_buff_turns", 0)) > 0:
			if unit.get_meta("sicir_e1_atk_skip_tick", false):
				unit.set_meta("sicir_e1_atk_skip_tick", false)
			else:
				var s1_t := int(unit.get_meta("sicir_e1_atk_buff_turns", 0)) - 1
				unit.set_meta("sicir_e1_atk_buff_turns", s1_t)
				if s1_t == 0:
					unit.statuses.self_atk_buff_percent = maxf(0.0, unit.statuses.self_atk_buff_percent - 0.70)
					unit.remove_meta("sicir_e1_atk_buff_turns")
					unit_updated.emit(unit)
		# Рауни: тик стаков таланта
		if unit.id == "rauni_memosprite" or bool(unit.get_meta("is_rauni", false)):
			if unit.get_meta("pusenkov_talent_dmg_skip_tick", false):
				unit.set_meta("pusenkov_talent_dmg_skip_tick", false)
			elif unit.has_meta("pusenkov_talent_dmg_turns") and int(unit.get_meta("pusenkov_talent_dmg_turns", 0)) > 0:
				var r_t := int(unit.get_meta("pusenkov_talent_dmg_turns", 0)) - 1
				unit.set_meta("pusenkov_talent_dmg_turns", r_t)
				if r_t == 0:
					unit.remove_meta("pusenkov_talent_dmg_stacks")
					log_message("⚡ Бафф таланта Рауни завершился.")
		# Кики: сброс лимита дополнительного хода Е2 в начале обычного хода
		if unit.id == "kiki_memosprite" or bool(unit.get_meta("is_kiki", false)):
			if not bool(unit.get_meta("is_extra_turn", false)):
				unit.set_meta("e2_extra_turn_used_this_turn", false)
			unit.set_meta("is_extra_turn", false)
		# 1. Зеркальная иллюзия: обновление зарядов до 3 в свой ход
		if unit.get_meta("light_cone_id", "") == "mirror_illusion":
			unit.set_meta("mirror_illusion_triggers", 3)

		# Конус «Прощание перед пробуждением»: сброс срабатывания восстановления энергии за ход
		if unit.get_meta("light_cone_id", "") == "farewell_before_awakening":
			unit.set_meta("farewell_energy_proc_this_turn", false)

		# Конус «Ужин в одного»: сброс срабатывания за ход владельца
		if unit.get_meta("light_cone_id", "") == "solo_dinner":
			unit.set_meta("solo_dinner_used_this_turn", false)
		# Конус «Написано на Godot!»: сброс срабатывания за ход владельца
		if unit.get_meta("light_cone_id", "") == "written_on_godot":
			unit.set_meta("written_on_godot_used_this_turn", false)
		# Конус «И так пала прошлая "Я"»: тик перезарядки экстренного восстановления
		if int(unit.get_meta("past_me_emergency_cd", 0)) > 0:
			unit.set_meta("past_me_emergency_cd", int(unit.get_meta("past_me_emergency_cd", 0)) - 1)
		# Конус «Мир, в котором ты счастлива»: тик статуса «SQL-инъекция»
		if unit.has_meta("sql_injection_turns") and int(unit.get_meta("sql_injection_turns", 0)) > 0:
			if unit.get_meta("sql_injection_skip_tick", false):
				unit.set_meta("sql_injection_skip_tick", false)
			else:
				var sql_t := int(unit.get_meta("sql_injection_turns", 0)) - 1
				unit.set_meta("sql_injection_turns", sql_t)
				if sql_t <= 0:
					unit.remove_meta("sql_injection_turns")
					unit_updated.emit(unit)
		# Конус «И так пала прошлая "Я"»: тик баффа Бинарного урона +35%
		if unit.has_meta("past_me_binary_dmg_turns") and int(unit.get_meta("past_me_binary_dmg_turns", 0)) > 0:
			if unit.get_meta("past_me_binary_dmg_skip_tick", false):
				unit.set_meta("past_me_binary_dmg_skip_tick", false)
			else:
				var pm_t := int(unit.get_meta("past_me_binary_dmg_turns", 0)) - 1
				unit.set_meta("past_me_binary_dmg_turns", pm_t)
				if pm_t <= 0:
					unit.remove_meta("past_me_binary_dmg_turns")
					unit_updated.emit(unit)
		if unit.get_meta("light_cone_id", "") == "synthesis_of_sins":
			add_xaeroh(10)
			log_message("🌪 Конус «Синтез грехов»: В начале хода %s восстановлено +10 Зеро!" % unit.display_name)
		sync_she_who_loves_love_aura()

		# Конус «И вновь я один»: тик статуса «Искупление»
		if unit.has_meta("redemption_turns") and int(unit.get_meta("redemption_turns", 0)) > 0:
			if unit.get_meta("redemption_skip_tick", false):
				unit.set_meta("redemption_skip_tick", false)
			else:
				var r_t := int(unit.get_meta("redemption_turns", 0)) - 1
				unit.set_meta("redemption_turns", r_t)
				if r_t == 0:
					unit.remove_meta("redemption_turns")
					log_message("🕊️ Статус «Искупление» на %s завершился." % unit.display_name)
					unit_updated.emit(unit)
			
		# 2. Солнце, что затмевает луну: потеря 1% ХП в начале своего хода
		if unit.get_meta("light_cone_id", "") == "sun_eclipses_moon":
			var hp_loss: float = unit.stats.max_hp * 0.01
			unit.stats.hp = maxf(unit.stats.hp - hp_loss, 1.0)
			log_message("☀ Конус «Солнце, затмевающее луну»: «Пылающее солнце» отняло 1%% ХП (остаток: %d)." % int(unit.stats.hp))
			unit_updated.emit(unit)
			trigger_accepted_sin_hp_loss(unit, hp_loss)
		# Конус Падения мира неизбежно: теряет 1% макс. ХП в начале своего хода (не ниже 1 ХП)
		if unit.has_meta("inevitable_fall_wrath_turns") and int(unit.get_meta("inevitable_fall_wrath_turns", 0)) > 0:
			var hp_loss: float = unit.stats.max_hp * 0.01
			unit.stats.hp = maxf(unit.stats.hp - hp_loss, 1.0)
			log_message("🩸 Конус «Падение мира»: «Проявление Гнева» отняло 1%% ХП (остаток: %d)." % int(unit.stats.hp))
			unit_updated.emit(unit)
			trigger_accepted_sin_hp_loss(unit, hp_loss)
			
			# ИСПРАВЛЕНО: Снятие ХП конусом зачисляет Мусиенко стак Кровавого Возмездия по Таланту!
			if unit.id == "musienko":
				MusienkoAbilities.increment_retribution_stacks(unit, self)
		SaraAbilities.on_ally_turn_start(unit, self)
		if unit.id == "satomi":
			SatomiAbilities.tick_turn_start(unit, self)
		if unit.id == "musienko_light_devourer":
			MusienkoLightDevourerAbilities.tick_turn_start(unit, self)
		NaamaLightDevourerAbilities.tick_unit_turn_start(unit, self)
		if int(unit.get_meta("empyrean_dotseva_be_buff_turns", 0)) > 0:
			var ed_t := int(unit.get_meta("empyrean_dotseva_be_buff_turns", 0)) - 1
			unit.set_meta("empyrean_dotseva_be_buff_turns", ed_t)
			if ed_t <= 0:
				unit.remove_meta("empyrean_dotseva_be_buff_turns")
				unit.remove_meta("empyrean_dotseva_be_buff_val")
		if int(unit.get_meta("empyrean_judgment_slow_turns", 0)) > 0:
			var ej_t := int(unit.get_meta("empyrean_judgment_slow_turns", 0)) - 1
			unit.set_meta("empyrean_judgment_slow_turns", ej_t)
			if ej_t <= 0:
				unit.remove_meta("empyrean_judgment_slow_turns")
		if unit.has_meta("jeff_ld_e4_be_turns") and int(unit.get_meta("jeff_ld_e4_be_turns", 0)) > 0:
			if unit.get_meta("jeff_ld_e4_be_skip_tick", false):
				unit.set_meta("jeff_ld_e4_be_skip_tick", false)
			else:
				var jt4 := int(unit.get_meta("jeff_ld_e4_be_turns", 0)) - 1
				unit.set_meta("jeff_ld_e4_be_turns", jt4)
				if jt4 <= 0:
					unit.remove_meta("jeff_ld_e4_be_turns")
					unit.remove_meta("jeff_ld_e4_be_buff")
					unit_updated.emit(unit)
		if unit.has_meta("jeff_ld_trace2_sb_turns") and int(unit.get_meta("jeff_ld_trace2_sb_turns", 0)) > 0:
			if unit.get_meta("jeff_ld_trace2_sb_skip_tick", false):
				unit.set_meta("jeff_ld_trace2_sb_skip_tick", false)
			else:
				var jt2 := int(unit.get_meta("jeff_ld_trace2_sb_turns", 0)) - 1
				unit.set_meta("jeff_ld_trace2_sb_turns", jt2)
				if jt2 <= 0:
					unit.remove_meta("jeff_ld_trace2_sb_turns")
					unit.remove_meta("jeff_ld_trace2_sb_boost")
					unit_updated.emit(unit)

		if unit.has_meta("sara_harbinger_tech_atk_turns") and int(unit.get_meta("sara_harbinger_tech_atk_turns", 0)) > 0:
			if unit.get_meta("sara_harbinger_tech_atk_skip_tick", false):
				unit.set_meta("sara_harbinger_tech_atk_skip_tick", false)
			else:
				var t := int(unit.get_meta("sara_harbinger_tech_atk_turns", 0)) - 1
				unit.set_meta("sara_harbinger_tech_atk_turns", t)
				if t <= 0:
					unit.remove_meta("sara_harbinger_tech_atk_turns")
					unit.statuses.atk_buff_percent = maxf(0.0, unit.statuses.atk_buff_percent - 0.35)
					log_message("Бонус СА от техники Сары • Предвестницы войны на %s завершился." % unit.display_name)
					unit_updated.emit(unit)
		if unit.id == "dotseva" and unit.is_alive():
			add_calibration_stacks(unit, 2)
			log_message("След 2 Доцевой: Начало хода. Получено +2 стака Калибровки.")
		if unit.id == "sicir" and unit.is_alive():
			SicirAbilities.on_turn_started(unit, self)
		if unit.id == "mikhail" and unit.is_alive():
			MikhailAbilities.on_turn_started(unit, self)
		if unit.id == "dotseva_sky_guardian" and unit.is_alive():
			DotsevaSkyGuardianAbilities.on_turn_started(unit, self)
		if unit.has_meta("mikhail_t1_proc_this_turn"):
			unit.remove_meta("mikhail_t1_proc_this_turn")
		if unit.has_meta("mikhail_leadership_turns") and not bool(unit.get_meta("mikhail_leadership_locked", false)):
			if unit.get_meta("mikhail_leadership_skip_tick", false):
				unit.set_meta("mikhail_leadership_skip_tick", false)
			else:
				var lt := int(unit.get_meta("mikhail_leadership_turns", 0)) - 1
				unit.set_meta("mikhail_leadership_turns", lt)
				if lt <= 0:
					unit.remove_meta("mikhail_leadership_turns")
					unit.remove_meta("mikhail_leadership_stacks")
					unit_updated.emit(unit)
		if unit.has_meta("mikhail_t1_ehr_turns"):
			if unit.get_meta("mikhail_t1_ehr_skip_tick", false):
				unit.set_meta("mikhail_t1_ehr_skip_tick", false)
			else:
				var t1_t := int(unit.get_meta("mikhail_t1_ehr_turns", 0)) - 1
				unit.set_meta("mikhail_t1_ehr_turns", t1_t)
				if t1_t <= 0:
					unit.remove_meta("mikhail_t1_ehr_turns")
					unit.remove_meta("mikhail_t1_ehr_applied")
					unit.stats.effect_hit_rate -= 0.60
					unit_updated.emit(unit)
		if unit.has_meta("mikhail_tech_ehr_turns"):
			if unit.get_meta("mikhail_tech_ehr_skip_tick", false):
				unit.set_meta("mikhail_tech_ehr_skip_tick", false)
			else:
				var tech_t := int(unit.get_meta("mikhail_tech_ehr_turns", 0)) - 1
				unit.set_meta("mikhail_tech_ehr_turns", tech_t)
				if tech_t <= 0:
					unit.remove_meta("mikhail_tech_ehr_turns")
					unit.stats.effect_hit_rate -= 0.30
					unit_updated.emit(unit)
		if unit.id == "dotseva_crimson_tears" and unit.is_alive():
			DotsevaCrimsonTearsAbilities.on_turn_start(unit, self)
		var doceva_tears_ref := get_dotseva_crimson_tears_unit()
		if doceva_tears_ref and doceva_tears_ref.is_alive() and unit != doceva_tears_ref:
			DotsevaCrimsonTearsAbilities.on_ally_turn_started(doceva_tears_ref, unit, self)
		if unit.id == "katarina" and unit.is_alive() and unit.has_meta("katarina_just_a_memory_turns") and int(unit.get_meta("katarina_just_a_memory_turns", 0)) > 0:
			if unit.get_meta("katarina_just_a_memory_skip_tick", false):
				unit.set_meta("katarina_just_a_memory_skip_tick", false)
			else:
				var mem_turns := int(unit.get_meta("katarina_just_a_memory_turns", 0)) - 1
				unit.set_meta("katarina_just_a_memory_turns", mem_turns)
				if mem_turns == 0:
					gain_energy_with_err(unit, 50.0)
					log_message("🕊 Состояние «Лишь воспоминание» завершено! %s восстановила +50 единиц энергии!" % unit.display_name)
		if unit.has_meta("katarina_q_ally_atk_buff_turns") and int(unit.get_meta("katarina_q_ally_atk_buff_turns", 0)) > 0:
			if unit.get_meta("katarina_q_ally_atk_buff_skip_tick", false):
				unit.set_meta("katarina_q_ally_atk_buff_skip_tick", false)
			else:
				var atk_turns := int(unit.get_meta("katarina_q_ally_atk_buff_turns", 0)) - 1
				unit.set_meta("katarina_q_ally_atk_buff_turns", atk_turns)
		# Бафф скорости от Леопардовой комнаты Наамы
		if unit.has_meta("leopard_speed_turns") and int(unit.get_meta("leopard_speed_turns", 0)) > 0:
			var l_turns := int(unit.get_meta("leopard_speed_turns", 0)) - 1
			if l_turns <= 0:
				var l_bonus: float = float(unit.get_meta("leopard_speed_bonus", 0.0))
				unit.remove_speed_modifier(l_bonus, 0.0)
				unit.remove_meta("leopard_speed_turns")
				unit.remove_meta("leopard_speed_bonus")
				log_message("🐆 Страсть Наамы рассеялась: ускорение спало с %s." % unit.display_name)
			else:
				unit.set_meta("leopard_speed_turns", l_turns)
			unit_updated.emit(unit)
		if battle_mode == "level_10" and unit.is_ally:
			if unit.path == CombatConstants.Path.ABUNDANCE or unit.path == CombatConstants.Path.PRESERVATION:
				var base_val := maxf(unit.stats.max_hp, unit.stats.def)
				var heal_amt := base_val * 0.08 + 150.0

				for ally in allies:
					if ally.is_alive():
						heal_unit(ally, heal_amt)
				log_message("💖 Аномалия %s: Весь отряд исцелен на %d ХП!" % [unit.display_name, int(heal_amt)])
		if unit.id == "isaac" and unit.is_alive() and unit.statuses.patch_turns > 0:
			var has_sara := false
			for ally in allies:
				if ally.id == SaraAbilities.ID and ally.is_alive():
					has_sara = true
					break
			if has_sara:
				gain_energy_with_err(unit, 5.0)
				log_message("След 2 Айзека: Наличие Сары и Заплатки восстановило +5 энергии.")
		if unit.id == "joan" and unit.is_alive():
			JoanAbilities.add_coffee_liqueur_stacks(unit, 1, self)
			log_message("☕ Ход Жоана: получен 1 стак «Кофейного ликёра» (пассивный Таланта).")
		if unit.id == "jeff" and unit.is_alive():
			unit.set_meta("jeff_make_noise_active", true)
			log_message("🎶 Ход Джеффа: статус «Пошумите!» активирован (пассивный Таланта).")
		
		# Статусы Ленской • Хранитель небес
		if unit.has_meta("lenskaya_enhanced_basic_turns") and int(unit.get_meta("lenskaya_enhanced_basic_turns", 0)) > 0:
			if unit.get_meta("lenskaya_enhanced_basic_skip_tick", false):
				unit.set_meta("lenskaya_enhanced_basic_skip_tick", false)
			else:
				var t := int(unit.get_meta("lenskaya_enhanced_basic_turns", 0)) - 1
				unit.set_meta("lenskaya_enhanced_basic_turns", t)
				if t <= 0:
					unit.remove_meta("lenskaya_enhanced_basic_turns")
					log_message("Усиленная базовая атака Ленской • Хранитель небес завершилась.")
					unit_updated.emit(unit)
		if unit.has_meta("lenskaya_ult_be_turns") and int(unit.get_meta("lenskaya_ult_be_turns", 0)) > 0:
			if unit.get_meta("lenskaya_ult_be_skip_tick", false):
				unit.set_meta("lenskaya_ult_be_skip_tick", false)
			else:
				var t := int(unit.get_meta("lenskaya_ult_be_turns", 0)) - 1
				unit.set_meta("lenskaya_ult_be_turns", t)
				if t == 0:
					unit.remove_meta("lenskaya_ult_be_buff")
					unit_updated.emit(unit)
		if unit.has_meta("lenskaya_trace2_be_turns") and int(unit.get_meta("lenskaya_trace2_be_turns", 0)) > 0:
			if unit.get_meta("lenskaya_trace2_be_skip_tick", false):
				unit.set_meta("lenskaya_trace2_be_skip_tick", false)
			else:
				var t := int(unit.get_meta("lenskaya_trace2_be_turns", 0)) - 1
				unit.set_meta("lenskaya_trace2_be_turns", t)
				if t == 0:
					unit.remove_meta("lenskaya_trace2_be_buff")
					unit_updated.emit(unit)

		# Статусы Сангинии Ял
		if unit.has_meta("sanguinia_q_atk_turns") and int(unit.get_meta("sanguinia_q_atk_turns", 0)) > 0:
			if unit.get_meta("sanguinia_q_atk_skip_tick", false):
				unit.set_meta("sanguinia_q_atk_skip_tick", false)
			else:
				var t := int(unit.get_meta("sanguinia_q_atk_turns", 0)) - 1
				unit.set_meta("sanguinia_q_atk_turns", t)
				if t <= 0:
					unit.remove_meta("sanguinia_q_atk_turns")
					unit.remove_meta("sanguinia_q_atk_buff")
					unit.remove_meta("sanguinia_q_buffed_by")
					log_message("Бафф СА от Навыка Q Сангинии на %s завершился." % unit.display_name)
					unit_updated.emit(unit)

		if unit.has_meta("sanguinia_prep_atk_turns") and int(unit.get_meta("sanguinia_prep_atk_turns", 0)) > 0:
			if unit.get_meta("sanguinia_prep_atk_skip_tick", false):
				unit.set_meta("sanguinia_prep_atk_skip_tick", false)
			else:
				var t := int(unit.get_meta("sanguinia_prep_atk_turns", 0)) - 1
				unit.set_meta("sanguinia_prep_atk_turns", t)
				if t <= 0:
					unit.remove_meta("sanguinia_prep_atk_turns")
					unit.remove_meta("sanguinia_prep_atk_buff")
					log_message("Бафф СА от «Готовьтесь...» на %s завершился." % unit.display_name)
					unit_updated.emit(unit)

		if unit.has_meta("sanguinia_tech_spd_turns") and int(unit.get_meta("sanguinia_tech_spd_turns", 0)) > 0:
			if unit.get_meta("sanguinia_tech_spd_skip_tick", false):
				unit.set_meta("sanguinia_tech_spd_skip_tick", false)
			else:
				var t := int(unit.get_meta("sanguinia_tech_spd_turns", 0)) - 1
				unit.set_meta("sanguinia_tech_spd_turns", t)
				if t <= 0:
					unit.remove_meta("sanguinia_tech_spd_turns")
					unit.remove_speed_modifier(0.0, 15.0)
					log_message("Бонус скорости от техники Сангинии на %s завершился." % unit.display_name)
					unit_updated.emit(unit)

		if unit.has_meta("sanguinia_e4_atk_turns") and int(unit.get_meta("sanguinia_e4_atk_turns", 0)) > 0:
			if unit.get_meta("sanguinia_e4_atk_skip_tick", false):
				unit.set_meta("sanguinia_e4_atk_skip_tick", false)
			else:
				var t := int(unit.get_meta("sanguinia_e4_atk_turns", 0)) - 1
				unit.set_meta("sanguinia_e4_atk_turns", t)
				if t <= 0:
					unit.remove_meta("sanguinia_e4_atk_turns")
					unit.remove_meta("sanguinia_e4_atk_buff")
					log_message("Эйдолон 4 Сангинии: бонус СА завершился.")
					unit_updated.emit(unit)

		if unit.has_meta("sanguinia_e2_dmg_turns") and int(unit.get_meta("sanguinia_e2_dmg_turns", 0)) > 0:
			if unit.get_meta("sanguinia_e2_dmg_skip_tick", false):
				unit.set_meta("sanguinia_e2_dmg_skip_tick", false)
			else:
				var t := int(unit.get_meta("sanguinia_e2_dmg_turns", 0)) - 1
				unit.set_meta("sanguinia_e2_dmg_turns", t)
				if t <= 0:
					unit.remove_meta("sanguinia_e2_dmg_turns")
					unit.remove_meta("sanguinia_e2_dmg_buff")
					log_message("Эйдолон 2 Сангинии: бонус урона завершился.")
					unit_updated.emit(unit)

		if unit.has_meta("ballast_turns") and int(unit.get_meta("ballast_turns", 0)) > 0:
			var ballast_dmg: float = 2500.0 * 0.05 # 5% от базовой СА босса (125 ед.)
			log_message("⚓ Балласт: Ход %s. Отряд получает по %d урона под тяжестью балласта!" % [unit.display_name, int(ballast_dmg)])
			for ally in allies:
				if ally.is_alive():
					deal_damage(ally, ballast_dmg, null, -1, false, "ballast_damage")
		if unit.has_meta("trojan_turns") and int(unit.get_meta("trojan_turns", 0)) > 0:
			var t_atk: float = float(unit.get_meta("trojan_source_atk", 2600.0))
			var t_dmg: float = t_atk * 0.30
			log_message("👾 Троян: %s получает %d урона от вредоносного скрипта!" % [unit.display_name, int(t_dmg)])
			deal_damage(unit, t_dmg, null, CombatConstants.Element.LIGHTNING, false, "DoT")

		# Конус «Нити мнемы»: в начале хода духа памяти владелец и дух получают +1 ур. статуса «Почитание памяти» (до 4)
		if unit is Memosprite:
			var memo_owner: CombatUnit = (unit as Memosprite).owner
			if memo_owner != null and memo_owner.is_alive() and memo_owner.get_meta("light_cone_id", "") == "threads_of_mnema":
				var cur_stk: int = int(memo_owner.get_meta("mnema_reverence_stacks", 0))
				if cur_stk < 4:
					var new_stk: int = cur_stk + 1
					memo_owner.set_meta("mnema_reverence_stacks", new_stk)
					unit.set_meta("mnema_reverence_stacks", new_stk)
					log_message("🧵 Конус «Нити мнемы»: %s и %s получают уровень статуса «Почитание памяти» (%d/4, +%d%% урона)!" % [memo_owner.display_name, unit.display_name, new_stk, new_stk * 8])
					unit_updated.emit(memo_owner)
					unit_updated.emit(unit)

		# Конус «Сгоревшая страница»: тики баффа скорости и макс. HP
		if unit.has_meta("burned_page_turns") and int(unit.get_meta("burned_page_turns", 0)) > 0:
			if unit.get_meta("burned_page_skip_tick", false):
				unit.set_meta("burned_page_skip_tick", false)
			else:
				var bp_t := int(unit.get_meta("burned_page_turns", 0)) - 1
				unit.set_meta("burned_page_turns", bp_t)
				if bp_t == 0:
					unit.remove_meta("burned_page_turns")
					unit.remove_meta("burned_page_hp_pct")
					unit.add_speed_modifier(-0.08, 0.0)
					recalculate_unit_max_hp(unit)
					log_message("🔥 Бафф конуса «Сгоревшая страница» на %s завершился." % unit.display_name)
					unit_updated.emit(unit)
	else:		
		if not unit.is_ally:
			# Статус «Отбросить прошлое» Сары • Предвестницы войны (DoT)
			if unit.has_meta("sara_cast_aside_past_turns") and int(unit.get_meta("sara_cast_aside_past_turns", 0)) > 0:
				var sara_h_dot := get_sara_harbinger_unit()
				if sara_h_dot and sara_h_dot.is_alive():
					var dot_res := calc_dmg(sara_h_dot, unit, 0.80, 0.0, false, 0.0, 0.0, false, false, "DoT")
					var dot_dmg: float = float(dot_res.get("damage", 0.0))
					deal_damage(unit, dot_dmg, sara_h_dot, CombatConstants.Element.IMAGINARY, false, "DoT")
					log_message("⏳ «Отбросить прошлое» наносит %d мнимого DoT урона по %s!" % [int(dot_dmg), unit.display_name])
					notify_debuff_applied(unit, sara_h_dot)
				if not (unit.has_meta("sara_heart_in_mouth") and bool(unit.get_meta("sara_heart_in_mouth"))):
					if unit.get_meta("sara_cast_aside_past_skip_tick", false):
						unit.set_meta("sara_cast_aside_past_skip_tick", false)
					else:
						var c_turns := int(unit.get_meta("sara_cast_aside_past_turns", 0)) - 1
						unit.set_meta("sara_cast_aside_past_turns", c_turns)
						if c_turns <= 0:
							unit.remove_meta("sara_cast_aside_past_turns")
							log_message("⏳ Статус «Отбросить прошлое» на %s рассеялся." % unit.display_name)
							unit_updated.emit(unit)

			# Ослабление сопротивления эффектам Сары • Предвестницы войны
			if unit.has_meta("sara_eff_res_debuff_turns") and int(unit.get_meta("sara_eff_res_debuff_turns", 0)) > 0:
				if not (unit.has_meta("sara_heart_in_mouth") and bool(unit.get_meta("sara_heart_in_mouth"))):
					if unit.get_meta("sara_eff_res_skip_tick", false):
						unit.set_meta("sara_eff_res_skip_tick", false)
					else:
						var er_t := int(unit.get_meta("sara_eff_res_debuff_turns", 0)) - 1
						unit.set_meta("sara_eff_res_debuff_turns", er_t)
						if er_t <= 0:
							unit.remove_meta("sara_eff_res_debuff_turns")
							unit.stats.effect_res += float(unit.get_meta("sara_eff_res_debuff", 0.30))
							unit.remove_meta("sara_eff_res_debuff")
							log_message("Снижение сопр. эффектам Сары на %s рассеялось." % unit.display_name)
							unit_updated.emit(unit)

			# Дебаффы Сатоми: уязвимость к пробитию/суперпробитию от Навыка E и Следа 2
			if unit.has_meta("satomi_e_break_vuln_turns") and int(unit.get_meta("satomi_e_break_vuln_turns", 0)) > 0:
				if unit.get_meta("satomi_e_break_vuln_skip_tick", false):
					unit.set_meta("satomi_e_break_vuln_skip_tick", false)
				else:
					var se_t := int(unit.get_meta("satomi_e_break_vuln_turns", 0)) - 1
					unit.set_meta("satomi_e_break_vuln_turns", se_t)
					if se_t <= 0:
						unit.remove_meta("satomi_e_break_vuln_turns")
						unit.remove_meta("satomi_e_break_vuln_pct")
						log_message("⚡ Уязвимость к пробитию от Навыка E Сатоми на %s завершилась." % unit.display_name)
						unit_updated.emit(unit)

			if unit.has_meta("satomi_trace2_break_vuln_turns") and int(unit.get_meta("satomi_trace2_break_vuln_turns", 0)) > 0:
				if unit.get_meta("satomi_trace2_break_vuln_skip_tick", false):
					unit.set_meta("satomi_trace2_break_vuln_skip_tick", false)
				else:
					var st2_t := int(unit.get_meta("satomi_trace2_break_vuln_turns", 0)) - 1
					unit.set_meta("satomi_trace2_break_vuln_turns", st2_t)
					if st2_t <= 0:
						unit.remove_meta("satomi_trace2_break_vuln_turns")
						unit.remove_meta("satomi_trace2_break_vuln_pct")
						unit_updated.emit(unit)

			# Уязвимость Базовой атаки Сары • Предвестницы войны
			if unit.has_meta("sara_vuln_turns") and int(unit.get_meta("sara_vuln_turns", 0)) > 0:
				if not (unit.has_meta("sara_heart_in_mouth") and bool(unit.get_meta("sara_heart_in_mouth"))):
					if unit.get_meta("sara_vuln_skip_tick", false):
						unit.set_meta("sara_vuln_skip_tick", false)
					else:
						var v_t := int(unit.get_meta("sara_vuln_turns", 0)) - 1
						unit.set_meta("sara_vuln_turns", v_t)
						if v_t <= 0:
							unit.remove_meta("sara_vuln_turns")
							unit.remove_meta("sara_vuln_stacks")
							log_message("Уязвимость Базовой атаки Сары на %s рассеялась." % unit.display_name)
							unit_updated.emit(unit)

			# Конус «Пусть прошлое остаётся позади»: тики статуса «По следам воспоминаний» на враге
			if unit.has_meta("traces_of_memories_turns") and int(unit.get_meta("traces_of_memories_turns", 0)) > 0:
				if unit.get_meta("traces_of_memories_skip_tick", false):
					unit.set_meta("traces_of_memories_skip_tick", false)
				else:
					var tm_t := int(unit.get_meta("traces_of_memories_turns", 0)) - 1
					unit.set_meta("traces_of_memories_turns", tm_t)
					if tm_t == 0:
						unit.remove_meta("traces_of_memories_turns")
						unit.remove_meta("traces_of_memories_owner")
						log_message("👣 Статус «По следам воспоминаний» на %s завершился." % unit.display_name)
						unit_updated.emit(unit)

			# Конус «Последнее лето»: тики статуса «Закрой глаза» на враге
			if unit.has_meta("close_eyes_turns") and int(unit.get_meta("close_eyes_turns", 0)) > 0:
				if unit.get_meta("close_eyes_skip_tick", false):
					unit.set_meta("close_eyes_skip_tick", false)
				else:
					var ce_t := int(unit.get_meta("close_eyes_turns", 0)) - 1
					unit.set_meta("close_eyes_turns", ce_t)
					if ce_t == 0:
						unit.remove_meta("close_eyes_turns")
						log_message("👁️ Статус «Закрой глаза» на %s завершился." % unit.display_name)
						unit_updated.emit(unit)

			if unit.has_meta("mikhail_vision_of_end_turns") and int(unit.get_meta("mikhail_vision_of_end_turns", 0)) > 0:
				if unit.get_meta("mikhail_vision_of_end_skip_tick", false):
					unit.set_meta("mikhail_vision_of_end_skip_tick", false)
				else:
					var v_t := int(unit.get_meta("mikhail_vision_of_end_turns", 0)) - 1
					unit.set_meta("mikhail_vision_of_end_turns", v_t)
					if v_t <= 0:
						unit.remove_meta("mikhail_vision_of_end_turns")
						unit_updated.emit(unit)
			if unit.has_meta("mikhail_def_down_turns") and int(unit.get_meta("mikhail_def_down_turns", 0)) > 0:
				if unit.get_meta("mikhail_def_down_skip_tick", false):
					unit.set_meta("mikhail_def_down_skip_tick", false)
				else:
					var d_t := int(unit.get_meta("mikhail_def_down_turns", 0)) - 1
					unit.set_meta("mikhail_def_down_turns", d_t)
					if d_t <= 0:
						unit.remove_meta("mikhail_def_down_turns")
						unit_updated.emit(unit)

			if unit.has_meta("sicir_spd_debuff_turns") and int(unit.get_meta("sicir_spd_debuff_turns", 0)) > 0:
				if unit.get_meta("sicir_spd_debuff_skip_tick", false):
					unit.set_meta("sicir_spd_debuff_skip_tick", false)
				else:
					var s_t := int(unit.get_meta("sicir_spd_debuff_turns", 0)) - 1
					unit.set_meta("sicir_spd_debuff_turns", s_t)
					if s_t <= 0:
						if bool(unit.get_meta("sicir_spd_debuff_applied", false)):
							unit.remove_speed_modifier(-0.10, 0.0)
							unit.remove_meta("sicir_spd_debuff_applied")
						unit.remove_meta("sicir_spd_debuff_turns")
						unit_updated.emit(unit)

			NaamaAbilities.process_enemy_turn_start(unit, self)
			# Чёрная дыра Антиматерии [3]: Урон за стаки Поглощения
			if get_antimatter_count() >= 3:
				var bh_stacks: int = get_black_hole_absorption()
				if bh_stacks > 0:
					var total_am_atk: float = 0.0
					for ally in allies:
						if ally.is_alive() and FactionSystem.FACTIONS.has("antimatter") and ally.id in FactionSystem.FACTIONS["antimatter"].members:
							total_am_atk += get_effective_atk_complete(ally)
					if total_am_atk > 0.0:
						var bh_dot: float = float(bh_stacks) * 0.05 * total_am_atk
						log_message("🕳️ Чёрная дыра [3]: Ход %s -> %d Квантового DoT урона (%d зарядов Поглощения)." % [unit.display_name, int(bh_dot), bh_stacks])
						deal_damage(unit, bh_dot, null, CombatConstants.Element.QUANTUM, false, "DoT")
		if unit.has_meta("level18_vuln_turns") and int(unit.get_meta("level18_vuln_turns", 0)) > 0:
			var l18_t := int(unit.get_meta("level18_vuln_turns", 0)) - 1
			unit.set_meta("level18_vuln_turns", l18_t)
			if l18_t <= 0:
				unit.statuses.damage_taken_bonus = maxf(0.0, unit.statuses.damage_taken_bonus - 0.15)
				log_message("⚡ Аномалия 18 уровня: действие ослабления на %s закончилось." % unit.display_name)
		if unit.statuses.toughness_broken:
			unit.statuses.toughness_broken = false
			unit.statuses.damage_taken_bonus = 0.0
			unit.statuses.toughness_break_source = ""
			var recover_ratio: float = 1.0
			var jeff_ld_e2 := get_jeff_light_devourer_unit()
			if jeff_ld_e2 != null and jeff_ld_e2.is_alive() and jeff_ld_e2.eidolon >= 2:
				recover_ratio = 0.90
			unit.toughness = unit.max_toughness * recover_ratio
			unit.remove_meta("exo_toughness")
			unit.remove_meta("exo_max_toughness")
			unit.remove_meta("exo_toughness_granted_this_break")
			if recover_ratio < 1.0:
				log_message("%s восстановил 90%% стойкости [Э2 Джеффа • Пожирателя света]" % unit.display_name)
			else:
				log_message("%s восстановил стойкость" % unit.display_name)
			MusienkoLightDevourerAbilities.on_enemy_toughness_recovered(unit, self)
			if unit.id == EmpyreanSpiritDotsevaBoss.REFLECTION_ID:
				EmpyreanSpiritDotsevaBoss.on_reflection_toughness_recovered(unit, self)
		
		# Отработка тиков Шока «Бассы! Слушай!» Джеффа в ход врага
		if unit.has_meta("jeff_bass_listen_turns") and int(unit.get_meta("jeff_bass_listen_turns", 0)) > 0:
			var jeff := get_jeff_unit()
			if jeff and jeff.is_alive():
				var dot_mult: float = 0.80 # Базовый коэффициент Шока 80% СА
				
				# Е2: Урон DoT повышается на 50% при 2 союзниках Небытия
				if jeff.eidolon >= 2 and check_nihility_allies_e2():
					dot_mult *= 1.50
					
				var res := calc_dmg(jeff, unit, dot_mult, 0.0, false, 0.0, 0.0, false, false, "DoT")
				deal_damage(unit, res.damage, jeff, CombatConstants.Element.LIGHTNING, false, "DoT")
				
				# Восстановление Джеффу 5 энергии за каждый тик Шока
				gain_energy_with_err(jeff, 5.0)
				log_message("🎶 Бассы! Слушай! (Шок): Джефф восстановил +5 энергии за тик на %s." % unit.display_name)
				
		if unit.has_meta("def_reductions"):
				var reductions: Dictionary = unit.get_meta("def_reductions")
				if reductions.has("Жертва долгого симбиоза (4ч)"):
					reductions.erase("Жертва долгого симбиоза (4ч)")
					recalculate_target_def(unit)
		if unit.id == "masked_silhouette" and unit.has_meta("mask_layers"):
			var layers := int(unit.get_meta("mask_layers", 0))
			if layers > 0:
				unit.remove_meta("mask_layers")
				unit.set_meta("silhouette_mask_def_buff_permanent", 0.40) # ИСПРАВЛЕНО
				log_message("🎭 Тайна сияющей маски: время на сброс вышло! Прибавка защиты +40% зафиксирована НАВСЕГДА.")
			else:
				unit.remove_meta("mask_layers")
		if unit.has_meta("phys_res_reduced_turns"):
			var turns: int = int(unit.get_meta("phys_res_reduced_turns", 0))
			if turns > 0:
				unit.set_meta("phys_res_reduced_turns", turns - 1)
				if turns - 1 == 0:
					log_message("Физ. уязвимость от техники Каори на %s рассеялась." % unit.display_name)
		
		if unit.has_meta("arseniy_binary_vuln_turns") and int(unit.get_meta("arseniy_binary_vuln_turns", 0)) > 0:
			if unit.get_meta("arseniy_binary_vuln_skip_tick", false):
				unit.set_meta("arseniy_binary_vuln_skip_tick", false)
			else:
				var t := int(unit.get_meta("arseniy_binary_vuln_turns", 0)) - 1
				unit.set_meta("arseniy_binary_vuln_turns", t)

		if unit.has_meta("admin_vuln_turns") and int(unit.get_meta("admin_vuln_turns", 0)) > 0:
			unit.set_meta("admin_vuln_turns", int(unit.get_meta("admin_vuln_turns", 0)) - 1)

		if unit.has_meta("arseniy_atk_weaken_turns") and int(unit.get_meta("arseniy_atk_weaken_turns", 0)) > 0:
			if unit.get_meta("arseniy_atk_weaken_skip_tick", false):
				unit.set_meta("arseniy_atk_weaken_skip_tick", false)
			else:
				var t := int(unit.get_meta("arseniy_atk_weaken_turns", 0)) - 1
				unit.set_meta("arseniy_atk_weaken_turns", t)
				
		if unit.has_meta("arseniy_trace3_vuln_turns") and int(unit.get_meta("arseniy_trace3_vuln_turns", 0)) > 0:
			if unit.get_meta("arseniy_trace3_vuln_skip_tick", false):
				unit.set_meta("arseniy_trace3_vuln_skip_tick", false)
			else:
				var t := int(unit.get_meta("arseniy_trace3_vuln_turns", 0)) - 1
				unit.set_meta("arseniy_trace3_vuln_turns", t)
				
		if unit.has_meta("quantum_res_reduced_turns") and int(unit.get_meta("quantum_res_reduced_turns", 0)) > 0:
			if unit.get_meta("quantum_res_reduced_skip_tick", false):
				unit.set_meta("quantum_res_reduced_skip_tick", false)
			else:
				var t := int(unit.get_meta("quantum_res_reduced_turns", 0)) - 1
				unit.set_meta("quantum_res_reduced_turns", t)

		if unit.has_meta("velzebul_seal_turns") and int(unit.get_meta("velzebul_seal_turns", 0)) > 0:
			var vst := int(unit.get_meta("velzebul_seal_turns", 0)) - 1
			unit.set_meta("velzebul_seal_turns", vst)
			if vst == 0:
				unit.remove_meta("velzebul_seal_turns")
				log_message("Статус «Печать Вельзевула» на %s рассеялся." % unit.display_name)

		if unit.has_meta("velzebul_ice_quantum_res_turns") and int(unit.get_meta("velzebul_ice_quantum_res_turns", 0)) > 0:
			var vrt := int(unit.get_meta("velzebul_ice_quantum_res_turns", 0)) - 1
			unit.set_meta("velzebul_ice_quantum_res_turns", vrt)
			if vrt == 0:
				unit.remove_meta("velzebul_ice_quantum_res_turns")

		if unit.has_meta("worship_turns") and int(unit.get_meta("worship_turns", 0)) > 0:
			var wt := int(unit.get_meta("worship_turns", 0)) - 1
			unit.set_meta("worship_turns", wt)
			if wt == 0:
				unit.remove_meta("worship_turns")
				log_message("Статус «Поклонение» на %s рассеялся." % unit.display_name)

		if unit.has_meta("shoji_swan_dance_vuln_turns") and int(unit.get_meta("shoji_swan_dance_vuln_turns", 0)) > 0:
			if unit.get_meta("shoji_swan_dance_vuln_skip_tick", false):
				unit.set_meta("shoji_swan_dance_vuln_skip_tick", false)
			else:
				var t := int(unit.get_meta("shoji_swan_dance_vuln_turns", 0)) - 1
				unit.set_meta("shoji_swan_dance_vuln_turns", t)

		if unit.has_meta("shoji_swan_tech_vuln_turns") and int(unit.get_meta("shoji_swan_tech_vuln_turns", 0)) > 0:
			if unit.get_meta("shoji_swan_tech_vuln_skip_tick", false):
				unit.set_meta("shoji_swan_tech_vuln_skip_tick", false)
			else:
				var t := int(unit.get_meta("shoji_swan_tech_vuln_turns", 0)) - 1
				unit.set_meta("shoji_swan_tech_vuln_turns", t)
				
		if unit.has_meta("katarina_vuln_turns") and int(unit.get_meta("katarina_vuln_turns", 0)) > 0:
			if unit.get_meta("katarina_vuln_skip_tick", false):
				unit.set_meta("katarina_vuln_skip_tick", false)
			else:
				var t := int(unit.get_meta("katarina_vuln_turns", 0)) - 1
				unit.set_meta("katarina_vuln_turns", t)
				if t == 0:
					unit.remove_meta("katarina_phys_res_reduction")
					unit.remove_meta("katarina_all_res_reduction")
					if unit.get_meta("katarina_added_phys_weakness", false):
						unit.weaknesses.erase(CombatConstants.Element.PHYSICAL)
						unit.remove_meta("katarina_added_phys_weakness")
						log_message("Физическая уязвимость от Катарины на %s рассеялась." % unit.display_name)
						unit_updated.emit(unit)

		if unit.has_meta("pusenkov_sg_q_vuln_turns") and int(unit.get_meta("pusenkov_sg_q_vuln_turns", 0)) > 0:
			if unit.get_meta("pusenkov_sg_q_vuln_skip_tick", false):
				unit.set_meta("pusenkov_sg_q_vuln_skip_tick", false)
			else:
				var q_t := int(unit.get_meta("pusenkov_sg_q_vuln_turns", 0)) - 1
				unit.set_meta("pusenkov_sg_q_vuln_turns", q_t)
				if q_t == 0:
					log_message("Ослабление Навыка Q Пусенкова на %s рассеялось." % unit.display_name)
					unit_updated.emit(unit)

		if unit.has_meta("katarina_e1_spd_debuff_turns") and int(unit.get_meta("katarina_e1_spd_debuff_turns", 0)) > 0:
			if unit.get_meta("katarina_e1_spd_skip_tick", false):
				unit.set_meta("katarina_e1_spd_skip_tick", false)
			else:
				var t := int(unit.get_meta("katarina_e1_spd_debuff_turns", 0)) - 1
				unit.set_meta("katarina_e1_spd_debuff_turns", t)
				if t == 0:
					unit.remove_speed_modifier(-0.30, 0.0)

		if unit.has_meta("katarina_q_ally_mark_turns") and int(unit.get_meta("katarina_q_ally_mark_turns", 0)) > 0:
			if unit.get_meta("katarina_q_ally_mark_skip_tick", false):
				unit.set_meta("katarina_q_ally_mark_skip_tick", false)
			else:
				var t := int(unit.get_meta("katarina_q_ally_mark_turns", 0)) - 1
				unit.set_meta("katarina_q_ally_mark_turns", t)

		if unit.has_meta("doceva_tears_q_vuln_turns") and int(unit.get_meta("doceva_tears_q_vuln_turns", 0)) > 0:
			if unit.get_meta("doceva_tears_q_vuln_skip_tick", false):
				unit.set_meta("doceva_tears_q_vuln_skip_tick", false)
			else:
				var t := int(unit.get_meta("doceva_tears_q_vuln_turns", 0)) - 1
				unit.set_meta("doceva_tears_q_vuln_turns", t)

		if unit.has_meta("doceva_tears_outgoing_dmg_red_turns") and int(unit.get_meta("doceva_tears_outgoing_dmg_red_turns", 0)) > 0:
			if unit.get_meta("doceva_tears_outgoing_dmg_red_skip_tick", false):
				unit.set_meta("doceva_tears_outgoing_dmg_red_skip_tick", false)
			else:
				var t := int(unit.get_meta("doceva_tears_outgoing_dmg_red_turns", 0)) - 1
				unit.set_meta("doceva_tears_outgoing_dmg_red_turns", t)

		if unit.has_meta("doceva_tears_e2_vuln_turns") and int(unit.get_meta("doceva_tears_e2_vuln_turns", 0)) > 0:
			if unit.get_meta("doceva_tears_e2_vuln_skip_tick", false):
				unit.set_meta("doceva_tears_e2_vuln_skip_tick", false)
			else:
				var t := int(unit.get_meta("doceva_tears_e2_vuln_turns", 0)) - 1
				unit.set_meta("doceva_tears_e2_vuln_turns", t)

		# Статусы Ленской • Хранитель небес на враге
		if unit.has_meta("lenskaya_radiance_enemy_turns") and int(unit.get_meta("lenskaya_radiance_enemy_turns", 0)) > 0:
			if unit.get_meta("lenskaya_radiance_enemy_skip_tick", false):
				unit.set_meta("lenskaya_radiance_enemy_skip_tick", false)
			else:
				var t := int(unit.get_meta("lenskaya_radiance_enemy_turns", 0)) - 1
				unit.set_meta("lenskaya_radiance_enemy_turns", t)
				if t == 0:
					unit.remove_meta("lenskaya_radiance_enemy_e2")
					unit.remove_meta("lenskaya_radiance_enemy_source")
					log_message("Статус «Враг Свечения» на %s рассеялся." % unit.display_name)
					unit_updated.emit(unit)

		if unit.has_meta("lenskaya_e6_weakness_turns") and int(unit.get_meta("lenskaya_e6_weakness_turns", 0)) > 0:
			if unit.get_meta("lenskaya_e6_weakness_skip_tick", false):
				unit.set_meta("lenskaya_e6_weakness_skip_tick", false)
			else:
				var t := int(unit.get_meta("lenskaya_e6_weakness_turns", 0)) - 1
				unit.set_meta("lenskaya_e6_weakness_turns", t)
				if t == 0:
					if unit.get_meta("lenskaya_added_imaginary_weakness", false):
						unit.weaknesses.erase(CombatConstants.Element.IMAGINARY)
						unit.remove_meta("lenskaya_added_imaginary_weakness")
						log_message("Мнимая уязвимость от Ленской • Хранитель небес на %s рассеялась." % unit.display_name)
						unit_updated.emit(unit)
				
		if unit.has_meta("kaori_sg_fire_weakness_turns") and int(unit.get_meta("kaori_sg_fire_weakness_turns", 0)) > 0:
			if unit.get_meta("kaori_sg_fire_weakness_skip_tick", false):
				unit.set_meta("kaori_sg_fire_weakness_skip_tick", false)
			else:
				var t := int(unit.get_meta("kaori_sg_fire_weakness_turns", 0)) - 1
				unit.set_meta("kaori_sg_fire_weakness_turns", t)
				if t == 0:
					if unit.get_meta("kaori_sg_added_fire_weakness", false):
						unit.weaknesses.erase(CombatConstants.Element.FIRE)
						unit.remove_meta("kaori_sg_added_fire_weakness")
						log_message("Огненная уязвимость от Каори • Хранитель небес на %s рассеялась." % unit.display_name)
						unit_updated.emit(unit)
				
		if unit.has_meta("e4_phys_weakness_turns"):
			var e4_turns: int = int(unit.get_meta("e4_phys_weakness_turns", 0))
			if e4_turns > 0:
				unit.set_meta("e4_phys_weakness_turns", e4_turns - 1)
				if e4_turns - 1 == 0:
					unit.weaknesses.erase(CombatConstants.Element.PHYSICAL)
					log_message("Слабость от Е4 Каори на %s рассеялась." % unit.display_name)

		if unit.has_meta("level37_burn_turns") and int(unit.get_meta("level37_burn_turns", 0)) > 0:
			var l37_dmg: float = float(unit.get_meta("level37_burn_damage", 0.0))
			if l37_dmg > 0.0:
				deal_damage(unit, l37_dmg, null, CombatConstants.Element.FIRE, false, "DoT")
				log_message("🔥 Горение (Аномалия 37 Уровня) наносит %d огненного урона по %s!" % [int(l37_dmg), unit.display_name])
			var l37_t: int = int(unit.get_meta("level37_burn_turns", 0)) - 1
			if l37_t <= 0:
				unit.remove_meta("level37_burn_turns")
				unit.remove_meta("level37_burn_damage")
			else:
				unit.set_meta("level37_burn_turns", l37_t)

		if unit.has_meta("shoji_burn_turns") and int(unit.get_meta("shoji_burn_turns", 0)) > 0:
			var shoji := get_shoji_unit()
			if shoji and shoji.is_alive():
				var talent_mult := 1.20 
				if shoji.eidolon >= 5:
					talent_mult *= 1.20 
					
				var dot_res: Dictionary = calc_dmg(shoji, unit, talent_mult, 0.0, false, 0.0, 0.0, false, false)
				var dot_dmg: float = float(dot_res.get("damage", 0.0))
				
				if shoji.eidolon >= 2:
					dot_dmg *= 1.30
					
				deal_damage(unit, dot_dmg, shoji, CombatConstants.Element.FIRE, false, "DoT")
				log_message("DoT Горения Сёдзи на %s: %d урона." % [unit.display_name, int(dot_dmg)])
				
				var turns: int = int(unit.get_meta("shoji_burn_turns", 0)) - 1
				unit.set_meta("shoji_burn_turns", turns)
				if turns <= 0:
					unit.set_meta("shoji_burn_stacks", 0)
					log_message("Горение Сёдзи на %s угасло." % unit.display_name)
					
		if unit.has_meta("shoji_fire_res_reduced_turns"):
			var fr_turns: int = int(unit.get_meta("shoji_fire_res_reduced_turns", 0))
			if fr_turns > 0:
				unit.set_meta("shoji_fire_res_reduced_turns", fr_turns - 1)
				if fr_turns - 1 == 0:
					log_message("Огненная уязвимость Сёдзи на %s рассеялась." % unit.display_name)
					
		# ИСПРАВЛЕНО: Периодический урон Сияния (Идеальный Метаморфоз) наносится в ход врага
		if unit.has_meta("radiance_status_turns") and int(unit.get_meta("radiance_status_turns", 0)) > 0:
			var radiance_host: CombatUnit = unit.get_meta("radiance_owner")
			if radiance_host and radiance_host.is_alive():
				var dot_res := calc_dmg(radiance_host, unit, 0.70, 0.0, false, 0.0, 0.0, false, false)
				var dot_dmg: float = float(dot_res.get("damage", 0.0))
				deal_damage(unit, dot_dmg, radiance_host, CombatConstants.Element.FIRE, false, "DoT")
				log_message("DoT Сияния на %s: %d урона." % [unit.display_name, int(dot_dmg)])
				
			var r_turns := int(unit.get_meta("radiance_status_turns", 0)) - 1
			unit.set_meta("radiance_status_turns", r_turns)
		
		if unit.has_meta("hq_burn_turns") and int(unit.get_meta("hq_burn_turns", 0)) > 0:
			var hq_turns: int = int(unit.get_meta("hq_burn_turns", 0)) - 1
			unit.set_meta("hq_burn_turns", hq_turns)
			var hq_dmg: float = float(unit.get_meta("hq_burn_dmg", 1000.0))
			var hq_atk: CombatUnit = unit.get_meta("hq_burn_attacker", null)
			deal_damage(unit, hq_dmg, hq_atk, CombatConstants.Element.FIRE, false, "DoT")
			log_message("🔥 DoT Горения «Лавовый отпор» на %s: %d урона." % [unit.display_name, int(hq_dmg)])
			if hq_turns <= 0:
				unit.remove_meta("hq_burn_turns")
				unit.remove_meta("hq_burn_dmg")
				unit.remove_meta("hq_burn_attacker")
		
	if unit.id == "vika" and unit.is_alive():
		if int(unit.get_meta("vika_awakening_turns", 0)) > 0:
			var heal_amt := unit.stats.max_hp * 0.30
			heal_unit(unit, heal_amt)
			log_message("Пробуждение Вики: восстановлено 30%% макс. ХП (+%d)." % int(heal_amt))

	set_meta("current_damage_tag", "DoT")
	ToughnessSystem.process_turn_start_dots(unit, self)
	set_meta("current_damage_tag", "")
	if candy_party_level == 2 and unit != null and not unit.is_ally:
		var took_turn_dot := bool(get_meta("candy_turn_dot_hit", false))
		remove_meta("candy_turn_dot_unit")
		remove_meta("candy_turn_dot_hit")
		if took_turn_dot:
			CandyPartyManager.trigger_dot_cascade_on_enemy_turn(unit, self)
	MarinaAbilities.tick_suppression_turn(unit)
	ToughnessSystem.tick_imaginary_debuff(unit)
	
func _update_marina_e4() -> void:
	for ally in allies:
		if ally.id == MarinaAbilities.ID:
			MarinaAbilities.apply_e4_speed_bonus(ally, enemies)

# === НАЙДИТЕ И ОБНОВИТЕ ЭТИ МЕТОДЫ В BATTLE_MANAGER.GD ===

func _execute_enemy_turn(enemy: CombatUnit) -> void:
	current_attack_action_id += 1
	if not enemy.is_alive():
		_end_turn(enemy)
		return

	if enemy.has_meta("acted_in_phase_transition") and bool(enemy.get_meta("acted_in_phase_transition")):
		enemy.remove_meta("acted_in_phase_transition")
		_end_turn(enemy)
		return

	if enemy.has_meta("sara_heart_in_mouth") and bool(enemy.get_meta("sara_heart_in_mouth")):
		enemy.remove_meta("sara_heart_in_mouth")
		if JeffGreedBoss.is_gang_member(enemy) and JeffGreedBoss.is_in_caress(enemy):
			log_message("💝 [Душа в пятки -> Ласки] %s продвинут в состоянии «Ласки» и применяет полезную способность для команды!" % enemy.display_name)
		else:
			log_message("😱 [Душа в пятки] %s в ужасе пропускает свой ход (длительность эффектов не уменьшена)!" % enemy.display_name)
			var mikhail_him := get_mikhail_unit()
			if mikhail_him != null and mikhail_him.is_alive() and MikhailAbilities.is_zone_active(mikhail_him):
				MikhailAbilities.on_enemy_action(enemy, self)
			if enemy.id == "beelzebub_devourer" and moon_prayer_unlocked and not moon_prayer_scripted_locked:
				add_moon_prayer_charge(2, "Действие Вельзевул • Пожирателя Света")
			unit_updated.emit(enemy)
			_end_turn(enemy)
			return

	if enemy.has_meta("is_joan_spirit_clone"):
		var available_targets := get_valid_targets_for_enemy(enemy)
		if available_targets.is_empty():
			available_targets = get_living_allies()
		if not available_targets.is_empty():
			var target_ally: CombatUnit = available_targets.pick_random()
			log_message("👻 %s атакует %s на 5%% СА!" % [enemy.display_name, target_ally.display_name])
			var res := calc_dmg(enemy, target_ally, 0.05)
			deal_damage(target_ally, res.damage, enemy, enemy.element, res.crit)
		_end_turn(enemy)
		return
	var turn_count: int = enemy.get_meta("turn_count", 0) + 1
	enemy.set_meta("turn_count", turn_count)

	var mikhail_u := get_mikhail_unit()
	if mikhail_u != null and mikhail_u.is_alive() and MikhailAbilities.is_zone_active(mikhail_u):
		MikhailAbilities.on_enemy_action(enemy, self)

	match enemy.id:
		VoidElite.ID:
			match VoidElite.pick_skill(turn_count):
				"aoe":
					VoidElite.execute_aoe_skill(enemy, allies, self)
				"heal":
					VoidElite.execute_self_heal(enemy, self)
				_:
					_execute_enemy_basic(enemy)
		VoidSoldier.ID:
			if VoidSoldier.should_use_splash(turn_count):
				VoidSoldier.execute_splash_attack(enemy, allies, self)
			else:
				_execute_enemy_basic(enemy)
		"void_boss":
			var available_targets: Array[CombatUnit] = get_valid_targets_for_enemy(enemy) # <--- ИСПРАВЛЕНО
			if available_targets.is_empty():
				for a in allies:
					if a.is_alive(): available_targets.append(a)
						
			var danill := get_danila_unit()
			var selected_target: CombatUnit = null
			if danill and danill.is_alive() and int(danill.get_meta("danill_taunt_turns", 0)) > 0 and danill in available_targets:
				selected_target = danill
			else:
				selected_target = VoidBoss.pick_target(available_targets)
				
			if selected_target:
				match VoidBoss.pick_skill(turn_count, enemy):
					"freeze":
						VoidBoss.execute_freeze_attack(enemy, selected_target, self)
					"aoe":
						VoidBoss.execute_aoe_attack(enemy, allies, self)
					_:
						var result: Dictionary = VoidBoss.execute_basic_attack(enemy, selected_target)
						var dmg_val: float = float(result.get("damage", 0.0))
						deal_damage(selected_target, dmg_val, enemy, -1, result.get("crit", false))
						log_message("%s атакует %s: %d урона." % [enemy.display_name, selected_target.display_name, int(dmg_val)])
		"void_armored":
			var available_targets: Array[CombatUnit] = get_valid_targets_for_enemy(enemy) # <--- ИСПРАВЛЕНО
			if available_targets.is_empty():
				for a in allies:
					if a.is_alive(): available_targets.append(a)
						
			var danill := get_danila_unit()
			var selected_target: CombatUnit = null
			if danill and danill.is_alive() and int(danill.get_meta("danill_taunt_turns", 0)) > 0 and danill in available_targets:
				selected_target = danill
			else:
				selected_target = VoidArmored.pick_target(available_targets)
				
			if selected_target:
				if turn_count > 0 and turn_count % VoidArmored.ARMOR_INTERVAL == 0:
					VoidArmored.execute_armor_skill(enemy, self)
				else:
					var result: Dictionary = VoidArmored.execute_basic_attack(enemy, selected_target)
					var dmg_val: float = float(result.get("damage", 0.0))
					deal_damage(selected_target, dmg_val, enemy, -1, result.get("crit", false))
					log_message("%s атакует %s: %d урона." % [enemy.display_name, selected_target.display_name, int(dmg_val)])
		"masked_silhouette": # ДОБАВЛЕНО: Обработка хода Силуэта в маске
			MaskedSilhouette.execute_turn(enemy, allies, self)
		"server_virus":
			ServerVirus.execute_turn(enemy, allies, self)
		"ortho_mutant":
			OrthoMutant.execute_turn(enemy, allies, self)
		"infected":
			Infected.execute_turn(enemy, allies, self)
		"ortho_spore":
			OrthoMutant.execute_spore_turn(enemy, allies, self)
		"citadel_cleaner":
			CitadelCleaner.execute_turn(enemy, allies, self)
		"ortofetamin_horror":
			OrtofetaminHorror.execute_turn(enemy, allies, self)
		"shoji_vz":
			ShojiVz.execute_turn(enemy, allies, self)
		"velzebul_boss":
			VelzebulBoss.execute_turn(enemy, allies, self)
		"rimes_final_boss":
			RimesFinalBoss.execute_turn(enemy, allies, self)
		"your_memories":
			YourMemories.execute_turn(enemy, allies, self)
		"void_paws":
			VoidPaws.execute_turn(enemy, allies, self)
		"test_boss":
			TestBoss.execute_turn(enemy, allies, self)
		"test_elite":
			TestElite.execute_turn(enemy, allies, self)
		"test_soldier":
			TestSoldier.execute_turn(enemy, allies, self)
		"antimatter_slave":
			AntimatterSlave.execute_turn(enemy, allies, self)
		"insurgent":
			Insurgent.execute_turn(enemy, allies, self)
		"kyle_rebel_leader":
			KyleRebelLeader.execute_turn(enemy, allies, self)
		"phantom_mnemoglyph":
			PhantomMnemoglyph.execute_turn(enemy, allies, self)
		"echo_devourer":
			EchoDevourer.execute_turn(enemy, allies, self)
		"crypt_keeper_wraith":
			CryptKeeperWraith.execute_turn(enemy, allies, self)
		"chronomaster_boss":
			ChronomasterBoss.execute_turn(enemy, allies, self)
		"blot":
			BlotEnemy.execute_turn(enemy, allies, self)
		"distorted_mole":
			DistortedMoleEnemy.execute_turn(enemy, allies, self)
		"haette_town_bandit":
			HaetteTownBandit.execute_turn(enemy, allies, self)
		"distortion_boss":
			DistortionBoss.execute_turn(enemy, allies, self)
		"light_thief":
			LightThiefEnemy.execute_turn(enemy, allies, self)
		"empyrean_mannequin":
			EmpyreanMannequinEnemy.execute_turn(enemy, allies, self)
		"tutorial_elite":
			TutorialEliteEnemy.execute_turn(enemy, allies, self)
		"beelzebub_devourer":
			BeelzebubDevourerBoss.execute_turn(enemy, allies, self)
		"jeff_greed_boss":
			JeffGreedBoss.execute_turn(enemy, allies, self)
		"jeff_gang_beauty":
			JeffGreedBoss.execute_beauty_turn(enemy, allies, self)
		"jeff_gang_bruiser":
			JeffGreedBoss.execute_bruiser_turn(enemy, allies, self)
		"jeff_gang_soloist":
			JeffGreedBoss.execute_soloist_turn(enemy, allies, self)
		"wrong_survivor":
			WrongSurvivorEnemy.execute_turn(enemy, allies, self)
		"empyrean_soldier":
			EmpyreanSoldierEnemy.execute_turn(enemy, allies, self)
		"marco_empyrean_berserker":
			MarcoEmpyreanBerserker.execute_turn(enemy, allies, self)
		"corrupted_light_devourer":
			CorruptedLightDevourerEnemy.execute_turn(enemy, allies, self)
		"empyrean_spirit_dotseva":
			EmpyreanSpiritDotsevaBoss.execute_boss_turn(enemy, self)
		"dotseva_reflection":
			EmpyreanSpiritDotsevaBoss.execute_reflection_turn(enemy, self)
		_:
			_execute_enemy_basic(enemy)

	if _waiting_for_beel_sacrifice:
		return
	if phase != Phase.RUNNING:
		return

	_end_turn(enemy)
	
func pick_target_from_valid(available: Array[CombatUnit]) -> CombatUnit:
	if available.is_empty():
		return null
	var rimes_sp: CombatUnit = null
	for t in available:
		if t != null and t.has_meta("rimes_trace3_dmg_red"):
			rimes_sp = t
			break
	if rimes_sp != null and randf() < 0.20:
		return rimes_sp
	return available.pick_random()

func _execute_enemy_basic(enemy: CombatUnit) -> void:
	var available_targets: Array[CombatUnit] = get_valid_targets_for_enemy(enemy) # <--- ИСПРАВЛЕНО
	if available_targets.is_empty():
		for a in allies:
			if a.is_alive(): available_targets.append(a)
				
	if available_targets.is_empty():
		return

	var danill := get_danila_unit()
	var target: CombatUnit = null
	if danill and danill.is_alive() and int(danill.get_meta("danill_taunt_turns", 0)) > 0 and danill in available_targets:
		target = danill
	else:
		target = pick_target_from_valid(available_targets)
		
	if target == null:
		return

	var result := VoidSoldier.execute_basic_attack(enemy, target)
	deal_damage(target, result.damage, enemy, -1, result.crit)
	log_message(
		"%s атакует %s: %d урона%s" % [
			enemy.display_name,
			target.display_name,
			int(result.damage),
			" (КРИТ!)" if result.crit else "",
		],
	)
	
func _get_element_color(elem: int) -> Color:
	match elem:
		CombatConstants.Element.FIRE:
			return Color(1.0, 0.28, 0.2)     
		CombatConstants.Element.ICE:
			return Color(0.3, 0.8, 1.0)      
		CombatConstants.Element.LIGHTNING:
			return Color(0.75, 0.45, 1.0)    
		CombatConstants.Element.WIND:
			return Color(0.2, 0.85, 0.45)    
		CombatConstants.Element.PHYSICAL:
			return Color(0.673, 0.673, 0.673, 1.0)      
		CombatConstants.Element.QUANTUM:
			return Color(0.55, 0.2, 0.85)
		CombatConstants.Element.IMAGINARY:
			return Color(0.971, 0.802, 0.243, 1.0) 
		_:
			var elem_str = str(elem).to_lower()
			if "fire" in elem_str: return Color(1.0, 0.28, 0.2)
			if "ice" in elem_str: return Color(0.3, 0.8, 1.0)
			if "lightning" in elem_str: return Color(0.75, 0.45, 1.0)
			if "wind" in elem_str: return Color(0.2, 0.85, 0.45)
			if "quantum" in elem_str: return Color(0.55, 0.2, 0.85)
			if "physical" in elem_str: return Color(0.673, 0.673, 0.673, 1.0) 
			if "imaginary" in elem_str: return Color(0.971, 0.802, 0.243, 1.0) 
			return Color(0.9, 0.9, 0.9)
				
# Новый хелпер: наносит урон стойкости и дополнительно задерживает на 75% при пробитии под Подавлением
# Исправленная версия с поддержкой передачи self (BattleManager) на 3-й позиции
# Исправленная версия: 3-й аргумент стал необязательным (по умолчанию null)
# Обновленный хелпер apply_weakness_hit_and_delay:
# === ЗАМЕНИТЬ ЭТОТ МЕТОД В BATTLE_MANAGER.GD ===
func apply_weakness_hit_and_delay(attacker: CombatUnit, target: CombatUnit, battle_manager: BattleManager = null, multiplier: float = 1.0) -> void:
	if target == null:
		return
	if target.has_meta("pending_phase_transition") and bool(target.get_meta("pending_phase_transition")):
		return
	var bm = battle_manager
	if bm == null:
		bm = self 
		
	var was_broken: bool = target.statuses.toughness_broken # Явно типизирован bool
	ToughnessSystem.apply_weakness_hit(attacker, target, bm, multiplier)
	LevelManager.on_toughness_broken(self)
	
	if not was_broken and target.statuses.toughness_broken:
		if battle_mode == "dungeon_hq" and attacker.is_ally:
			target.set_meta("hq_burn_turns", 2)
			target.set_meta("hq_burn_dmg", attacker.stats.atk * 1.0)
			target.set_meta("hq_burn_attacker", attacker)
			log_message("🔥 Аномалия «Лавовый отпор»: Пробитие стойкости наложило Горение на %s (100%% СА = %d урона на 2 хода)!" % [target.display_name, int(attacker.stats.atk * 1.0)])
			
		# --- ГЛОБАЛЬНЫЙ СРЕЗ ЗАЩИТЫ ЖЕРТВЫ СИМБИОЗА (4 части) ПРИ ПРОБОЕ ---
		if attacker.has_meta("set_symbiosis_4"):
			apply_def_reduction(target, "Жертва долгого симбиоза (4ч)", 0.15, 99) # 99 ходов (до восстановления уязвимости)
			log_message("❄ Сет Симбиоза (4ч) %s: Защита %s снижена на 15%% при пробитии!" % [attacker.display_name, target.display_name])
		
		if attacker.id == "joan" and attacker.eidolon >= 4:
			target.delay_action(30.0)
			log_message("⚡ Эйдолон 4 Жоана: Ход %s отложен на доп. 30%% при пробитии уязвимости!" % target.display_name)
			
		var milena := get_milena_unit()
		if milena and milena.is_alive():
			# 1. Обертон: задержка цели на 50% при пробитии
			if int(milena.get_meta("milena_overtone_turns", 0)) > 0:
				target.delay_action(50.0)
				log_message("💥 Обертон Милены: действие %s задержано на доп. 50%% при пробитии уязвимости." % target.display_name)
				
			# 2. След 2: накладывает 2 уровня Заключения при любом пробитии
			target.delay_action(60.0)
			target.statuses.imaginary_spd_debuff_turns = 2
			target.statuses.imaginary_source = "Милена (След 2)"
			target.stats.add_spd_debuff(0.20)
			log_message("💥 След 2 Милены: %s получил 2 уровня Заключения независимо от уязвимостей." % target.display_name)

		if target.statuses.suppression_stacks > 0:
			target.delay_action(75.0)
			log_message("💥 Талант Марины: уязвимость %s пробита под Подавлением! Ход задержан на доп. 75%%." % target.display_name)
			
# Вспомогательный метод: применение среза защиты (рассчитывается от БАЗОВОЙ защиты врага)
func apply_def_reduction(target: CombatUnit, source_name: String, percent: float, turns: int) -> void:
	if target == null:
		return

	# --- ВЗАИМНОЕ ИСКЛЮЧЕНИЕ СРЕЗОВ ЗАЩИТЫ ВАЛРАМОРСА ---
	if source_name == "Передача порчи (Валраморс)":
		if has_def_reduction_source(target, "Навык Валраморса") or has_def_reduction_source(target, "Навык Валраморса (Е6)"):
			log_message("🛡 Иммунитет: На %s уже действует срез защиты от Навыка Q. Порча отклонена!" % target.display_name)
			return
	elif source_name == "Навык Валраморса" or source_name == "Навык Валраморса (Е6)":
		if has_def_reduction_source(target, "Передача порчи (Валраморс)"):
			log_message("🛡 Иммунитет: На %s уже действует срез от Передачи порчи. Срез Навыка Q отклонен!" % target.display_name)
			return
	var base_def := float(target.get_meta("base_def", target.stats.def))
	if not target.has_meta("base_def"):
		target.set_meta("base_def", target.stats.def)
		base_def = target.stats.def
		
	var reductions: Dictionary = {}
	if target.has_meta("def_reductions"):
		reductions = target.get_meta("def_reductions")

	
	# Записываем срез (если источник уже есть, он просто обновит проценты и длительность)
	reductions[source_name] = {
		"percent": percent,
		"turns": turns
	}
	target.set_meta("def_reductions", reductions)
	
	if battle_mode == "level_18" and target != null and not target.is_ally:
		if not target.has_meta("level18_vuln_turns") or int(target.get_meta("level18_vuln_turns", 0)) <= 0:
			target.set_meta("level18_vuln_turns", 2)
			target.statuses.damage_taken_bonus += 0.15
			log_message("⚡ Аномалия 18 Уровня: Наложение ослабления повысило получаемый урон %s на +15%% на 2 хода!" % target.display_name)
	
	notify_debuff_applied(target)
	recalculate_target_def(target)

func notify_debuff_applied(target: CombatUnit = null, source_unit: CombatUnit = null) -> void:
	if target != null and not bool(get_meta("sara_casting_skill_e", false)):
		SicirAbilities.on_debuff_applied(target, self)
	MikhailAbilities.on_debuff_applied(target, source_unit, self)
	var dt := get_dotseva_crimson_tears_unit()
	if dt and dt.is_alive():
		DotsevaCrimsonTearsAbilities.add_close_your_eyes_stack(dt, self)
	var hero := source_unit if source_unit != null else _last_attacker
	if target != null and target.id == "your_memories" and hero != null and hero.is_ally:
		on_debuff_applied_to_enemy(target, hero)
	if target != null and target.is_alive() and not target.is_ally:
		if target.id == "distorted_mole":
			DistortedMoleEnemy.on_debuff_applied(target, self)
		elif target.id == "haette_town_bandit":
			HaetteTownBandit.on_debuff_applied(target, self)
		elif target.id == "distortion_boss":
			DistortionBoss.on_debuff_applied(target, hero, self)
	if target != null and target.is_alive() and not target.is_ally and hero != null and hero.is_ally:
		if battle_mode == "level_61":
			for a in allies:
				if a != null and a.is_alive():
					gain_energy_with_err(a, 5.0)
		elif battle_mode == "level_65" and target.id == "kyle_rebel_leader":
			var l65_cnt := int(get_meta("l65_debuff_cnt", 0)) + 1
			if l65_cnt >= 3:
				set_meta("l65_debuff_cnt", 0)
				gain_skill_point()
				var cur_v := int(target.get_meta("kyle_veil_layers", 0))
				if cur_v > 0:
					target.set_meta("kyle_veil_layers", cur_v - 1)
					log_message("⚡ Аномалия 65 Уровня: 3 ослабления сняли слой «Завесы восстания» с Кайла и дали +1 ОН!")
			else:
				set_meta("l65_debuff_cnt", l65_cnt)
		elif battle_mode == "level_66":
			var l66_cnt := int(get_meta("l66_debuff_counter", 0)) + 1
			if l66_cnt >= 4:
				set_meta("l66_debuff_counter", 0)
				gain_skill_point()
				log_message("⚡ Аномалия 66 Уровня: Перегрузка сигнатуры! Все враги получают 6%% макс. ХП чистого урона (+1 ОН)!")
				for e in get_living_enemies():
					if e != null and e.is_alive():
						deal_damage(e, e.stats.max_hp * 0.06, hero, -1, false, "True")
			else:
				set_meta("l66_debuff_counter", l66_cnt)
		elif battle_mode == "level_69" and get_unit_debuff_count(target) >= 4 and not bool(target.get_meta("l69_spd_debuff", false)):
			target.set_meta("l69_spd_debuff", true)
			target.add_speed_modifier(-0.15, 0.0)
			action_order_changed.emit()
	if battle_mode == "level_32" and target != null and target.is_alive() and target.id == "antimatter_slave":
		target.toughness = maxf(0.0, target.toughness - 20.0)
		log_message("💥 Аномалия 32 Уровня: Наложение ослабления сняло 20 стойкости с %s!" % target.display_name)
		if target.toughness <= 0.0 and not target.statuses.toughness_broken:
			if hero != null:
				ToughnessSystem._trigger_break(hero, target, self)
		unit_updated.emit(target)
	var sara_h := get_sara_harbinger_unit()
	if sara_h != null and sara_h.is_alive():
		var src_h := source_unit if source_unit != null else _last_attacker
		if src_h != null and src_h.is_ally and src_h != sara_h and src_h.id != "sara_harbinger":
			SaraHarbingerAbilities.add_immersion_stack(sara_h, self, 1)


func get_unit_debuff_count(unit: CombatUnit) -> int:
	if unit == null:
		return 0
	var count: int = 0
	if unit.has_meta("def_reductions"):
		var reds: Dictionary = unit.get_meta("def_reductions")
		count += reds.size()
	if unit.statuses.break_status != "":
		count += 1
	if unit.statuses.suppression_stacks > 0:
		count += 1
	if unit.statuses.imaginary_spd_debuff_turns > 0:
		count += 1
	if unit.statuses.atk_buff_percent < 0.0:
		count += 1
	if unit.statuses.damage_taken_bonus > 0.0:
		count += 1
	count += unit.statuses.debuffs.size()
	if int(unit.get_meta("doceva_tears_q_vuln_turns", 0)) > 0: count += 1
	if int(unit.get_meta("doceva_tears_outgoing_dmg_red_turns", 0)) > 0: count += 1
	if int(unit.get_meta("bandit_panic_turns", 0)) > 0: count += 1
	if int(unit.get_meta("mole_disoriented_turns", 0)) > 0: count += 1
	if int(unit.get_meta("distortion_breached_turns", 0)) > 0: count += 1
	if int(unit.get_meta("blot_stain_turns", 0)) > 0: count += 1
	if int(unit.get_meta("doceva_tears_e2_vuln_turns", 0)) > 0: count += 1
	if int(unit.get_meta("katarina_vuln_turns", 0)) > 0: count += 1
	if int(unit.get_meta("pusenkov_sg_q_vuln_turns", 0)) > 0: count += 1
	if int(unit.get_meta("katarina_e1_spd_debuff_turns", 0)) > 0: count += 1
	if int(unit.get_meta("katarina_q_ally_mark_turns", 0)) > 0: count += 1
	if bool(unit.get_meta("katarina_broken_spirit", false)): count += 1
	if unit.has_meta("katarina_e6_binary_vuln"): count += 1
	if int(unit.get_meta("shoji_swan_dance_vuln_turns", 0)) > 0: count += 1
	if int(unit.get_meta("shoji_swan_tech_vuln_turns", 0)) > 0: count += 1
	if int(unit.get_meta("shoji_fire_res_reduced_turns", 0)) > 0: count += 1
	if int(unit.get_meta("phys_res_reduced_turns", 0)) > 0: count += 1
	if int(unit.get_meta("quantum_res_reduced_turns", 0)) > 0: count += 1
	if int(unit.get_meta("naama_kiss_turns", 0)) > 0: count += 1
	if int(unit.get_meta("naama_dot_vuln_turns", 0)) > 0: count += 1
	if int(unit.get_meta("naama_intox_stacks", 0)) > 0: count += 1
	if int(unit.get_meta("valramors_talent_turns", 0)) > 0: count += 1
	if int(unit.get_meta("sicir_zone_atk_debuff_count", 0)) > 0: count += int(unit.get_meta("sicir_zone_atk_debuff_count", 0))
	if bool(unit.get_meta("sicir_kneecapping", false)): count += 1
	if int(unit.get_meta("sicir_spd_debuff_turns", 0)) > 0: count += 1
	if bool(unit.get_meta("sicir_talent_def_active", false)): count += 1
	if bool(unit.get_meta("sicir_lead_storm_res_debuff", false)): count += 1
	if int(unit.get_meta("mikhail_vision_of_end_turns", 0)) > 0: count += 1
	if bool(unit.get_meta("mikhail_life_drain", false)): count += 1
	if bool(unit.get_meta("mikhail_daze", false)): count += 1
	if int(unit.get_meta("mikhail_def_down_turns", 0)) > 0: count += 1
	if int(unit.get_meta("valramors_ult_vuln_turns", 0)) > 0: count += 1
	if int(unit.get_meta("joan_dont_miss_turns", 0)) > 0: count += 1
	if int(unit.get_meta("joan_tech_vuln_turns", 0)) > 0: count += 1
	if int(unit.get_meta("sara_e2_vuln_turns", 0)) > 0: count += 1
	if int(unit.get_meta("sara_vuln_stacks", 0)) > 0: count += 1
	if int(unit.get_meta("sara_eff_res_debuff_turns", 0)) > 0: count += 1
	if bool(unit.get_meta("sara_heart_in_mouth", false)): count += 1
	if int(unit.get_meta("jeff_burn_turns", 0)) > 0: count += 1
	if int(unit.get_meta("jeff_slow_turns", 0)) > 0: count += 1
	if int(unit.get_meta("corrupted_slow_turns", 0)) > 0: count += 1
	if int(unit.get_meta("sara_cast_aside_past_turns", 0)) > 0: count += 1
	if int(unit.get_meta("binary_vuln_turns", 0)) > 0: count += 1
	if int(unit.get_meta("arseniy_binary_vuln_turns", 0)) > 0: count += 1
	if int(unit.get_meta("sql_injection_vuln_turns", 0)) > 0: count += 1
	if int(unit.get_meta("arseniy_trace3_vuln_turns", 0)) > 0: count += 1
	if int(unit.get_meta("isaac_crit_dmg_taken_turns", 0)) > 0: count += 1
	if int(unit.get_meta("isaac_dmg_reduce_turns", 0)) > 0: count += 1
	if int(unit.get_meta("satomi_e_break_vuln_turns", 0)) > 0: count += 1
	if int(unit.get_meta("satomi_trace2_break_vuln_turns", 0)) > 0: count += 1
	if bool(unit.get_meta("naama_ld_libido_permanent", false)) or int(unit.get_meta("naama_ld_libido_turns", 0)) > 0: count += 1
	# Периодические эффекты (DoT) и статусы контроля
	if int(unit.get_meta("jeff_bass_listen_turns", 0)) > 0: count += 1
	if int(unit.get_meta("shoji_burn_turns", 0)) > 0: count += 1
	if int(unit.get_meta("radiance_status_turns", 0)) > 0: count += 1
	if int(unit.get_meta("hq_burn_turns", 0)) > 0: count += 1
	if int(unit.get_meta("ortho_acid_dot_turns", 0)) > 0: count += 1
	if int(unit.get_meta("hacked_bleed_stacks", 0)) > 0: count += 1
	if int(unit.get_meta("candy_whack_mole_turns", 0)) > 0: count += 1
	if int(unit.get_meta("candy_dot_bleed_stacks", 0)) > 0: count += 1
	if int(unit.get_meta("candy_dot_wind_stacks", 0)) > 0: count += 1
	if int(unit.get_meta("candy_dot_burn_stacks", 0)) > 0: count += 1
	if int(unit.get_meta("candy_dot_shock_stacks", 0)) > 0: count += 1
	if unit.statuses.entanglement_stacks > 0: count += 1
	if unit.statuses.skip_next_turn: count += 1
	return count

# Метод перерасчета текущей защиты врага на основе всех активных дебаффов
# Метод перерасчета текущей защиты врага на основе всех активных дебаффов
func recalculate_target_def(target: CombatUnit) -> void:
	var base_def := float(target.get_meta("base_def", target.stats.def))
	if not target.has_meta("base_def"):
		target.set_meta("base_def", target.stats.def)
		base_def = target.stats.def
		
	var total_reduction_pct := 0.0
	
	# Чтение стандартных срезов из словаря дебаффов
	if target.has_meta("def_reductions"):
		var reductions: Dictionary = target.get_meta("def_reductions")
		for src in reductions:
			var data: Dictionary = reductions[src]
			if int(data.get("turns", 0)) > 0:
				total_reduction_pct += float(data.get("percent", 0.0))
				
	# --- СЛЕД 2 НААМЫ: Срез защиты при наличии статуса Поцелуй бездны ---
	if target.has_meta("naama_kiss_turns") and int(target.get_meta("naama_kiss_turns", 0)) > 0:
		total_reduction_pct += 0.15
		
	if target.has_meta("naama_intox_stacks") and int(target.get_meta("naama_intox_stacks", 0)) >= 20:
		total_reduction_pct += 0.20
		
	total_reduction_pct = minf(total_reduction_pct, 1.0) # Срез защиты не может превышать 100%
	target.stats.def = maxf(base_def * (1.0 - total_reduction_pct), 0.0)
	unit_updated.emit(target)
									
func deal_damage(target: CombatUnit, amount: float, attacker: CombatUnit = null, element_override: int = -1, is_crit: bool = false, tag_override: String = "") -> float:
	if amount <= 0.0:
		return 0.0
		
	# Если босс ожидает перехода в следующую фазу после окончания текущей атаки
	if target and target.has_meta("pending_phase_transition") and bool(target.get_meta("pending_phase_transition")):
		target.stats.hp = 0.0
		unit_updated.emit(target)
		var final_element = element_override
		if final_element == -1 and attacker != null:
			final_element = attacker.element
		elif final_element == -1:
			final_element = CombatConstants.Element.PHYSICAL
		var color := _get_element_color(final_element)
		var final_tag := tag_override
		if final_tag in ["Skill", "Basic", "Ultimate", "skill", "basic", "ultimate"]:
			final_tag = ""
		elif final_tag == "chorus_of_humanity":
			final_tag = "Хор Человечества"
			color = Color(0.95, 0.75, 0.8)
		elif final_tag == "moon_maiden_prayer":
			final_tag = "Молитва Девы луны"
			color = Color(0.70, 0.94, 1.0)
		elif final_tag == "beel_sacrifice":
			final_tag = "Жертвоприношение"
			color = Color(1.0, 0.25, 0.15)
		elif final_tag == "Binary" or final_tag == "binary":
			final_tag = "Бинарный"
		combat_text_spawned.emit(target, str(int(amount)), color, final_tag, is_crit)
		if attacker and attacker.is_ally and amount > 0.0:
			record_damage(attacker, amount)
		return amount
		
	var was_alive := target.is_alive()
	var was_hp_ratio: float = (target.stats.hp / target.stats.max_hp) if target.stats.max_hp > 0.0 else 1.0
	var original_amount: float = amount

	if attacker:
		_last_attacker = attacker
	
	var is_true_damage: bool = (tag_override == "lenskaya_true_fua" or tag_override == "sanguinia_true_fua" or tag_override == "musienko_true_damage" or tag_override == "rimes_execution" or tag_override == "lenskaya_am_execution" or tag_override == "black_hole_execution" or tag_override == "True Damage" or tag_override == "chorus_of_humanity" or tag_override == "moon_maiden" or tag_override == "sky_guardian_pure_dmg" or tag_override == "ego_reality_proc" or tag_override == "elysium_e2_true_dmg" or tag_override == "olymp_zone_settlement" or tag_override == "matvey_e2_pure_dmg" or tag_override == "scorch_burnout_pure_dmg" or tag_override == "scorch_burnout_true_dmg" or tag_override == "harbingers_true_dmg" or tag_override == "moon_maiden_prayer")

	# Эйдолон 4 Сары • Предвестницы войны: враги с «Душа в пятки» наносят на 40% меньше урона (боссы на 20%)
	if attacker != null and not attacker.is_ally and attacker.has_meta("sara_heart_in_mouth") and bool(attacker.get_meta("sara_heart_in_mouth", false)):
		var sara_h_e4 := get_sara_harbinger_unit()
		if sara_h_e4 != null and sara_h_e4.is_alive() and sara_h_e4.eidolon >= 4:
			var is_boss_atk: bool = attacker.is_elite or attacker.id.ends_with("_boss") or attacker.id.contains("boss")
			var red_mult: float = 0.80 if is_boss_atk else 0.60
			amount *= red_mult
	
	# Иммунитет к Казни
	if target and bool(target.get_meta("cannot_be_executed", false)):
		if tag_override == "rimes_execution" or tag_override == "lenskaya_am_execution" or tag_override == "black_hole_execution":
			combat_text_spawned.emit(target, "Иммунитет", Color(1.0, 0.6, 0.6), "Нельзя казнить", false)
			log_message("🛡 %s не может быть казнён!" % target.display_name)
			return 0.0

	# «Призма памяти» врага «Твои воспоминания»
	if target and target.is_alive() and target.id == "your_memories" and bool(target.get_meta("has_memory_prism", false)):
		var is_ice := (element_override == CombatConstants.Element.ICE or (attacker != null and attacker.element == CombatConstants.Element.ICE))
		if is_ice:
			target.set_meta("has_memory_prism", false)
			target.delay_action(25.0)
			gain_skill_point()
			log_message("💎 Ледяная атака %s разбивает «Призму памяти»! Действие противника задержано на 25%%, получено +1 Очко Навыков!" % (attacker.display_name if attacker != null else "отряда"))
			action_order_changed.emit()
			unit_updated.emit(target)

	# Снятие стаков «Зоны коллапса» Раймса при ударе союзника
	if target and target.is_alive() and target.id == "rimes_final_boss" and int(target.get_meta("rimes_collapse_zone_stacks", 0)) > 0 and attacker != null and attacker.is_ally:
		var cz_st: int = int(target.get_meta("rimes_collapse_zone_stacks", 0)) - 1
		target.set_meta("rimes_collapse_zone_stacks", cz_st)
		if cz_st > 0:
			log_message("🕳 Атака разрушает 1 стак Зоны коллапса (осталось: %d)!" % cz_st)
		else:
			log_message("💥 Зона коллапса Раймса полностью рассеяна!")
	
	var is_binary: bool = (tag_override == "Binary" or tag_override == "binary" or tag_override == "BinaryGroup" or tag_override == "lenskaya_am_e2_proc" or (attacker != null and attacker.has_meta("is_binary_attack")))
	var isaac_admin_ref: CombatUnit = get_isaac_admin_unit()
	var shoji_swan_ref: CombatUnit = get_shoji_swan_unit()
	if ((isaac_admin_ref and isaac_admin_ref.is_alive() and isaac_admin_ref.eidolon >= 6) or (shoji_swan_ref and shoji_swan_ref.is_alive() and shoji_swan_ref.eidolon >= 6)) and attacker != null and attacker.is_ally:
		is_binary = true

	# Проверка иммунитета от дуэли Вечной Изоляции Раймса
	if target and (target.has_meta("rimes_isolation_target") or target.has_meta("rimes_isolation_source")):
		if not is_rimes_duel_active():
			var is_immune := true
			if target.id == "rimes":
				if attacker == target.get_meta("rimes_isolation_target"):
					is_immune = false
			else:
				if attacker == target.get_meta("rimes_isolation_source"):
					is_immune = false
			if is_immune:
				return 0.0

	if attacker and attacker.is_ally and attacker.id != "rimes" and (attacker.has_meta("rimes_isolation_target") or attacker.has_meta("rimes_isolation_source")):
		if not is_rimes_duel_active():
			if target != attacker:
				return 0.0

	if attacker and not attacker.is_ally and (attacker.has_meta("rimes_isolation_target") or attacker.has_meta("rimes_isolation_source")):
		if not is_rimes_duel_active():
			if target.id != "rimes" and target != attacker:
				return 0.0

	# Иммунитет Катарины в состоянии «Лишь воспоминание»
	if target and target.id == "katarina" and int(target.get_meta("katarina_just_a_memory_turns", 0)) > 0:
		combat_text_spawned.emit(target, "Иммунитет", Color(0.9, 0.9, 1.0), "Лишь воспоминание", false)
		return 0.0

	# Иммунитет Ленской • Явление антиматерии в состоянии «В изнанке»
	if target and target.id == "lenskaya_antimatter" and bool(target.get_meta("lenskaya_am_in_inverted", false)):
		combat_text_spawned.emit(target, "Недосягаемость", Color(0.9, 0.9, 1.0), "В изнанке", false)
		return 0.0

	# Блокировка урона Катарины по целям со статусом «Сломленный дух»
	if attacker and attacker.id == "katarina" and target and bool(target.get_meta("katarina_broken_spirit", false)):
		if attacker.has_meta("katarina_blood_murmur") and bool(attacker.get_meta("katarina_blood_murmur", false)):
			var recorded: float = float(target.get_meta("katarina_recorded_broken_spirit_dmg", 0.0)) + amount
			target.set_meta("katarina_recorded_broken_spirit_dmg", recorded)
			log_message("⛓ Сломленный дух: %s неуязвим к урону Катарины! Записано %d ед. урона." % [target.display_name, int(amount)])
		_handle_why_did_you_remember_me(attacker, target, original_amount, 0.0, tag_override)
		combat_text_spawned.emit(target, "Блок (Дух)", Color(0.7, 0.7, 0.7), "Сломленный дух", false)
		return 0.0

	# Ограничение урона Катарины пороговыми значениями (80%, 50%, 5%) и наложение «Сломленного духа»
	if attacker and attacker.id == "katarina" and target and not target.is_ally and target.stats.max_hp > 0.0:
		var has_bs := bool(target.get_meta("katarina_broken_spirit", false))
		if not has_bs:
			var cur_ratio := target.stats.hp / target.stats.max_hp
			var projected_ratio := (target.stats.hp - amount) / target.stats.max_hp
			var hit_threshold := false
			var target_hp := target.stats.hp

			if cur_ratio > 0.60 and projected_ratio <= 0.60:
				target_hp = target.stats.max_hp * 0.60
				amount = maxf(0.0, target.stats.hp - target_hp)
				hit_threshold = true
			elif cur_ratio > 0.05 and projected_ratio <= 0.05:
				target_hp = target.stats.max_hp * 0.05
				amount = maxf(0.0, target.stats.hp - target_hp)
				hit_threshold = true

			if hit_threshold:
				target.set_meta("katarina_broken_spirit", true)
				if JeffGreedBoss.is_gang_member(target):
					JeffGreedBoss.sync_broken_spirit(true, self)
				if attacker.has_meta("katarina_blood_murmur") and bool(attacker.get_meta("katarina_blood_murmur", false)):
					var excess_dmg: float = maxf(0.0, original_amount - amount)
					if excess_dmg > 0.0:
						var recorded: float = float(target.get_meta("katarina_recorded_broken_spirit_dmg", 0.0)) + excess_dmg
						target.set_meta("katarina_recorded_broken_spirit_dmg", recorded)
						log_message("⛓ Сломленный дух (Порог): Избыточный урон %d записан для %s (Всего: %d)." % [int(excess_dmg), target.display_name, int(recorded)])
				log_message("⛓ Талант Катарины: Урон ограничен порогом! Наложен статус «Сломленный дух» на %s (Катарина перестаёт наносить урон)." % target.display_name)
				unit_updated.emit(target)

	# Перенаправление урона Зоны Доцевой • Багровые слёзы
	if target and target.is_ally and tag_override != "doceva_tears_redirect":
		var doceva_tears_unit: CombatUnit = get_dotseva_crimson_tears_unit()
		if doceva_tears_unit and doceva_tears_unit.is_alive() and bool(doceva_tears_unit.get_meta("doceva_tears_zone_active", false)):
			var guarded_ally: CombatUnit = doceva_tears_unit.get_meta("doceva_tears_guarded_ally") if doceva_tears_unit.has_meta("doceva_tears_guarded_ally") else null
			if target == guarded_ally:
				gain_energy_with_err(target, 10.0)
				gain_energy_with_err(doceva_tears_unit, 5.0)
				combat_text_spawned.emit(target, "100% В Доцеву", Color(1.0, 0.4, 0.4), "Перенаправление", false)
				deal_damage(doceva_tears_unit, amount, attacker, element_override, is_crit, "doceva_tears_redirect")
				return 0.0
			elif target != doceva_tears_unit:
				var redirected: float = amount * 0.70
				amount = amount * 0.30
				gain_energy_with_err(doceva_tears_unit, 5.0)
				deal_damage(doceva_tears_unit, redirected, attacker, element_override, is_crit, "doceva_tears_redirect")

	# Какофония «Эмпатия» в Чистом вымысле: урон распределяется поровну между всеми союзниками
	if target and target.is_ally and battle_mode.begins_with("pure_fiction_") and pure_fiction_is_surge and pure_fiction_active_cacophony == "empathy" and tag_override != "empathy_shared_dmg":
		var living_allies: Array[CombatUnit] = []
		for a in allies:
			if a and a.is_alive():
				living_allies.append(a)
		if living_allies.size() > 1:
			var split_dmg := amount / float(living_allies.size())
			for a in living_allies:
				deal_damage(a, split_dmg, attacker, element_override, is_crit, "empathy_shared_dmg")
			return amount

	# След 2 Доцевой: Получаемый урон уменьшается на 30%
	if target and target.id == "dotseva_crimson_tears":
		amount *= 0.70

	# Конус «Первые минуты войны»: Получаемый урон снижается на 20%
	if target and target.get_meta("light_cone_id", "") == "first_minutes_of_war":
		amount *= 0.80

	# Конус «История, вымоченная в крови»: За каждую полученную атаку получаемый урон снижается на 3% (макс 10 стаков = 30%)
	if target and target.get_meta("light_cone_id", "") == "history_soaked_in_blood":
		var b_stacks: int = int(target.get_meta("blood_soaked_dmg_red_stacks", 0))
		if b_stacks > 0:
			amount *= (1.0 - minf(float(b_stacks) * 0.03, 0.30))
		
	# Синергия Антиматерии [4]: Все союзники получают на 40% меньше урона
	if target and target.is_ally and get_antimatter_count() >= 4:
		amount *= 0.60
		
	var dealt: float = 0.0
	
	# --- ТРИГГЕРЫ СИЛУЭТА В МАСКЕ (БОСС) ---
	# 1. Сбивание слоев «Тайны сияющей маски» при получении любого урона в Фазе 2
	if target.id == "masked_silhouette" and target.has_meta("mask_layers") and int(target.get_meta("mask_layers", 0)) > 0:
		var allies_alive := get_living_allies()
		var is_isolated := false
		
		if target.has_meta("rimes_isolation_source") or allies_alive.size() <= 1:
			is_isolated = true
			
		if is_isolated:
			target.remove_meta("mask_layers")
			target.set_meta("silhouette_mask_def_buff", 0.0)
			apply_def_reduction(target, "Разоблачение Силуэта", 0.20, 99)
			log_message("🎭 Тайна сияющей маски: Силуэт остался один на один! Защитные слои маски мгновенно рассыпались. Защита −20%% до конца боя.")
			unit_updated.emit(target)
		else:
			var layers := int(target.get_meta("mask_layers", 0)) - 1
			target.set_meta("mask_layers", layers)
			log_message("🎭 Силуэт в маске получил урон! Слои маски снижены: %d/14." % layers)
			
			if allies_alive.size() > 0:
				var first_ally := allies_alive[0]
				var retal_dmg := first_ally.stats.max_hp * 0.03
				deal_damage(first_ally, retal_dmg, target, CombatConstants.Element.QUANTUM, false, "mask_retaliation")
				
			if layers == 0:
				target.remove_meta("mask_layers")
				target.set_meta("silhouette_mask_def_buff", 0.0)
				apply_def_reduction(target, "Разоблачение Силуэта", 0.20, 99)
				log_message("🎭 Тайна сияющей маски: Все слои уничтожены! Защита Силуэта снижена на -20%% до конца боя!")
				unit_updated.emit(target)
				
	# Статус «Особый гость» Сангинии: получаемый урон бонус-атак повышается на 70% (для чистого урона)
	if is_true_damage and (tag_override == "sanguinia_true_fua" or tag_override == "lenskaya_true_fua") and target != null and (target.has_meta("sanguinia_special_guest_charges") or target.statuses.debuffs.has("sanguinia_special_guest")):
		amount *= 1.70

	# Аномалия 31 Уровня: Урон Духов Памяти и бонус-атак +35%
	if battle_mode == "level_31" and attacker != null and attacker.is_ally:
		if (attacker is Memosprite) or attacker.has_meta("owner_unit") or tag_override in ["Follow-up Attack", "follow_up", "dotseva_fua", "dotseva_fua_normal", "lenskaya_true_fua", "sanguinia_true_fua"]:
			amount *= 1.35

	# Аномалия 38 Уровня: Квантовый и Ветряной урон отряда +40%
	if battle_mode == "level_38" and attacker != null and attacker.is_ally:
		var eff_elem: int = element_override if element_override != -1 else attacker.element
		if eff_elem == CombatConstants.Element.QUANTUM or eff_elem == CombatConstants.Element.WIND:
			amount *= 1.40

	# Аномалия 39 Уровня: «Синхронизация путей»
	if attacker != null and attacker.has_meta("level39_dmg_buff"):
		amount *= (1.0 + float(attacker.get_meta("level39_dmg_buff", 0.0)))

	# Аномалия 42 Уровня: Урон Духов Памяти +50%
	if battle_mode == "level_42" and attacker != null and attacker.is_ally:
		if (attacker is Memosprite) or attacker.has_meta("owner_unit"):
			amount *= 1.50

	# Аномалия 45 Уровня: Чистый урон +60%
	if battle_mode == "level_45" and is_true_damage:
		amount *= 1.60

	# Аномалия 49 Уровня: +25% урона за каждого живого Духа Памяти на поле
	if battle_mode == "level_49" and attacker != null and attacker.is_ally:
		var sprite_count := 0
		for a in allies:
			if a is Memosprite and a.is_alive():
				sprite_count += 1
		if sprite_count > 0:
			amount *= (1.0 + float(sprite_count) * 0.25)

	# Аномалия 53 Уровня: Урон Духов Памяти по пробитым целям +80%
	if battle_mode == "level_53" and attacker != null and attacker.is_ally and target != null and target.statuses.toughness_broken:
		if (attacker is Memosprite) or attacker.has_meta("owner_unit") or bool(attacker.get_meta("is_memosprite", false)):
			amount *= 1.80

	# Аномалия 58 Уровня: Урон Духов Памяти +120%
	if battle_mode == "level_58" and attacker != null and attacker.is_ally:
		if (attacker is Memosprite) or attacker.has_meta("owner_unit") or bool(attacker.get_meta("is_memosprite", false)):
			amount *= 2.20

	if is_true_damage:
		dealt = target.apply_damage(amount)
		if battle_recorder != null:
			battle_recorder.record_damage(attacker, target, maxf(amount, dealt))
		if was_alive and not target.is_alive() and target.is_ally:
			DanilLightDevourerAbilities.try_cancel_ally_death_e6(target, self)
	else:
		if target.has_meta("dotseva_e6_shared_target") and tag_override != "copied_e6":
			var adjacent := get_adjacent_enemies(target)
			for adj in adjacent:
				if adj.is_alive():
					deal_damage(adj, amount, attacker, -1, false, "copied_e6")

		var shield_absorbed := 0.0
		if target.is_ally:
			var shield_val: float = float(target.get_meta("shield_value", 0.0))
			if shield_val > 0.0:
				var had_dasha_shield := (String(target.get_meta("shield_source", "")) == "Щит Даши • Админ")
				if amount >= shield_val:
					shield_absorbed = shield_val
					amount -= shield_val
					target.set_meta("shield_value", 0.0)
					target.set_meta("shield_turns", 0)
					log_message("Щит на %s был полностью разрушен!" % target.display_name)
					if target.id == "danill" and target.get_meta("e_shield_active", false):
						_on_danill_e_shield_broken(target)
				else:
					shield_absorbed = amount
					shield_val -= amount
					amount = 0.0
					target.set_meta("shield_value", shield_val)

				if had_dasha_shield:
					var dasha_u := get_dasha_admin_unit()
					if dasha_u and dasha_u.is_alive():
						add_console_vectors(1)
						DashaAdminAbilities.add_digital_footprint(dasha_u, 2, self)
						log_message("🛡 След 2 Даши: Удар по защищенному союзнику восполнил +1 Вектор и +2 Цифровых следа!")

				if shield_absorbed > 0.0:
					combat_text_spawned.emit(target, "-%d" % int(shield_absorbed), Color(0.75, 0.85, 1.0), "Щит", false)
					if battle_mode == "level_38" and attacker != null and not attacker.is_ally and attacker.is_alive():
						var refl_dmg: float = shield_absorbed * 0.20
						deal_damage(attacker, refl_dmg, target, -1, false, "Отражение щита")
						log_message("🛡 Аномалия 38 Уровня: Щит поглотил урон и отразил %d чистого урона атакующему (%s)!" % [int(refl_dmg), attacker.display_name])
		elif not target.is_ally and tag_override != "True":
			var e_shield_val: float = float(target.get_meta("shield_value", 0.0))
			if e_shield_val > 0.0:
				var shield_dmg: float = amount
				if target.id == "distortion_boss":
					var syn_dr_sh: float = DistortionBoss.get_synthesis_damage_reduction(target)
					if syn_dr_sh > 0.0:
						shield_dmg *= maxf(0.05, 1.0 - syn_dr_sh)
				if shield_dmg >= e_shield_val:
					shield_absorbed = e_shield_val
					amount = maxf(0.0, shield_dmg - e_shield_val)
					target.set_meta("shield_value", 0.0)
					target.set_meta("shield_turns", 0)
					if target.id == "distortion_boss" and int(target.get_meta("distortion_synthesis_stacks", 0)) > 0:
						target.set_meta("distortion_synthesis_stacks", 0)
						log_message("🛡💥 Щит «Неправильного синтеза» на %s пробит прямым уроном!" % target.display_name)
					else:
						log_message("🛡 Щит на %s разрушен!" % target.display_name)
				else:
					shield_absorbed = shield_dmg
					e_shield_val -= shield_dmg
					amount = 0.0
					target.set_meta("shield_value", e_shield_val)
					if attacker and attacker.is_ally and shield_absorbed > 0.0:
						record_damage(attacker, shield_absorbed)
					combat_text_spawned.emit(target, "Щит -%d" % int(shield_absorbed), Color(0.35, 0.92, 1.0), "Щит", is_crit)

		var would_kill := target.stats.hp - amount <= 0.0
		
		# Защита Подкрепления «Лапы антиматерии»: здоровье союзников не опускается ниже 1 ед., Лапы принимают 300% урона
		var paws_protect := get_antimatter_paws_sprite()
		if target.is_ally and not (target is Memosprite) and (target.stats.hp - amount < 1.0) and paws_protect != null and paws_protect.is_alive() and tag_override != "paws_backup_redirection":
			var char_dmg := maxf(0.0, target.stats.hp - 1.0)
			amount = char_dmg
			would_kill = false
			log_message("🛡 Подкрепление «Лапы антиматерии»: Здоровье %s защищено на 1 ед.! Дух памяти принимает на себя 300%% урона." % target.display_name)
			var redirected_dmg: float = original_amount * 3.0
			deal_damage(paws_protect, redirected_dmg, attacker, -1, false, "paws_backup_redirection")
		
		# Обучающая защита: если у цели активен clamp минимального ХП
		if target.has_meta("min_hp_clamp"):
			var min_hp: float = float(target.get_meta("min_hp_clamp", 1.0))
			if target.stats.hp - amount < min_hp:
				amount = maxf(0.0, target.stats.hp - min_hp)
				would_kill = false

		if would_kill and target.id == "musienko" and target.has_meta("musienko_annihilation_active") and target.eidolon >= 2:
			if attacker and not attacker.is_ally:
				amount = maxf(0.0, target.stats.hp - 1.0)
				would_kill = false
				log_message("🛡 Эйдолон 2 Мусиенко: Бессмертие заблокировало гибель!")
		
		if would_kill and target.id == "joan_spirit":
			if target.get_meta("joan_spirit_form", false):
				target.set_meta("joan_spirit_form", false)
				target.set_meta("joan_last_wish", 0)
				target.energy = 0.0
				target.stats.hp = target.stats.max_hp * 0.10
				amount = 0.0
				would_kill = false
				log_message("🌟 Талант Жоана: «Форма духа» развеяна! Здоровье спасено на 10%%, Жоан возвращается к жизни.")
				unit_updated.emit(target)
				return 0.0
				
		if would_kill and target.is_ally:
			var is_chaos_ally := target.id in ["arseniy", "dasha", "shoji", "danill", "kaori", "musienko", "lenskaya", "valramors"]
			if is_chaos_ally:
				var milena := get_milena_unit()
				if milena and milena.is_alive() and not target.has_meta("second_chance_used"):
					target.stats.hp = 1.0
					target.set_meta("second_chance_active", true)
					target.set_meta("second_chance_turns", 2)
					target.set_meta("second_chance_used", true)
					log_message("⏳ Талант Милены: «Второй шанс» предотвратил гибель %s!" % target.display_name)
					unit_updated.emit(target)
					_check_battle_end()
					return 0.0

			if arya_active:
				amount = maxf(0.0, target.stats.hp - 1.0)
			elif get_antimatter_count() >= 4 and get_xaeroh() >= 100:
				spend_xaeroh(100)
				target.stats.hp = target.stats.max_hp * 0.50
				log_message("🌌 Антиматерия [4]: %s избегает гибели ценой 100 Xaeroh и восстанавливает 50%% ХП!" % target.display_name)
				combat_text_spawned.emit(target, "Спасение!", Color(0.6, 0.4, 1.0), "Xaeroh 100", false)
				unit_updated.emit(target)
				_check_battle_end()
				return 0.0
			elif SaraAbilities.try_e4_revive(target, self):
				unit_updated.emit(target)
				return 0.0
				
		if target.id == "vika" and not target.get_meta("vika_talent_used", false):
			var projected_hp := target.stats.hp - amount
			var projected_hp_ratio := projected_hp / target.stats.max_hp
			
			if projected_hp <= 0.0:
				target.stats.hp = target.stats.max_hp 
				target.set_meta("vika_talent_used", true)
				target.set_meta("vika_awakening_turns", 0) 
				if target.eidolon >= 1:
					gain_energy_with_err(target, 40.0)
				unit_updated.emit(target)
				_check_battle_end()
				return 0.0 
			elif projected_hp_ratio < 0.20:
				dealt = target.apply_damage(amount)
				target.heal(target.stats.max_hp) 
				target.set_meta("vika_talent_used", true)
				target.advance_action(100.0) 
				if target.eidolon >= 1:
					gain_energy_with_err(target, 40.0)
				unit_updated.emit(target)
				action_order_changed.emit()
				_check_battle_end()
				return dealt
				
		if has_meta("admin_god_mode") and bool(get_meta("admin_god_mode", false)) and target.is_ally:
			amount = 0.0

		if target != null and target.has_meta("rimes_trace3_dmg_red"):
			amount *= (1.0 - float(target.get_meta("rimes_trace3_dmg_red", 0.20)))

		# Модификаторы урона для Кляксы, Искажённого крота, Разбойника Хаэтте-таун и Босса Искажение
		if target != null and not target.is_ally and tag_override != "True":
			var is_dot_or_fua: bool = tag_override in ["DoT", "Bleed", "Shock", "Burn", "WindShear", "FollowUp", "FUA", "sicir_trace1_extra"] or tag_override.contains("dot") or tag_override.contains("fua")
			var is_dot_only: bool = tag_override in ["DoT", "Bleed", "Shock", "Burn", "WindShear"] or tag_override.contains("dot") or String(get_meta("current_damage_tag", "")) == "DoT"
			var is_fua_only: bool = tag_override in ["FollowUp", "FUA", "Follow-up Attack", "follow_up", "Бонус-атака", "sicir_trace1_extra", "dotseva_fua", "lenskaya_true_fua", "sanguinia_true_fua"] or tag_override.contains("fua")
			# Конфетная вечеринка Сары: модификаторы уровней 2, 3, 5
			if candy_party_level == 2 and is_dot_only:
				amount *= 1.50
			elif candy_party_level == 3 and is_fua_only and tag_override != "candy_mech_hand_fua":
				amount *= 1.50
			elif candy_party_level == 5 and attacker != null and attacker.is_ally and tag_override in ["Break", "SuperBreak", "Суперпробитие"]:
				amount *= 3.00
			# Аномалии уровней 61–70
			if battle_mode == "level_61" and get_unit_debuff_count(target) >= 3:
				amount *= 1.25
			elif battle_mode == "level_62" and is_dot_only:
				amount *= 1.60
				if not target.statuses.toughness_broken and target.toughness > 0.0:
					target.toughness = maxf(0.0, target.toughness - 10.0)
			elif battle_mode == "level_63" and attacker != null and attacker.is_ally and attacker.path == CombatConstants.Path.NIHILITY and DistortionBoss.has_active_ally_zone(self):
				amount *= 1.20
			elif battle_mode == "level_64" and is_fua_only:
				amount *= 1.70
				var next_a: CombatUnit = null
				var best_av: float = INF
				for a in allies:
					if a != null and a.is_alive() and a != attacker and a.action_value < best_av:
						best_av = a.action_value
						next_a = a
				if next_a != null:
					next_a.advance_action(10.0)
					action_order_changed.emit()
			elif battle_mode == "level_65" and target.id == "kyle_rebel_leader":
				var k_dc := mini(6, get_unit_debuff_count(target))
				if k_dc > 0:
					amount *= (1.0 + float(k_dc) * 0.08)
			elif battle_mode == "level_67" and attacker != null and (attacker is Memosprite or bool(attacker.get_meta("is_memosprite", false))):
				amount *= 1.60
			elif battle_mode == "level_68" and attacker != null and attacker.is_ally and attacker.path == CombatConstants.Path.NIHILITY:
				amount *= 1.30
			elif battle_mode == "level_69" and get_unit_debuff_count(target) >= 4:
				if is_dot_or_fua or tag_override == "EnhancedBasic":
					amount *= 1.40
			elif battle_mode == "level_70" and attacker != null and attacker.is_ally:
				if get_unit_debuff_count(target) >= 4:
					amount *= 1.20
				if DistortionBoss.has_active_ally_zone(self):
					amount *= 1.30
			elif battle_mode == "level_71" and attacker != null and (attacker is Memosprite or bool(attacker.get_meta("is_memosprite", false))):
				amount *= 1.45
			elif battle_mode == "level_72" and (tag_override == "SuperBreak" or tag_override == "Суперпробитие" or tag_override.contains("super_break")):
				amount *= 1.55
			elif battle_mode == "level_73" and attacker != null and attacker.is_ally and TutorialEliteEnemy.has_active_ally_zone(self):
				amount *= 1.25
			elif battle_mode == "level_74" and attacker != null and attacker.is_ally:
				var is_bin74: bool = (tag_override == "Binary" or tag_override == "binary" or tag_override == "BinaryGroup" or tag_override == "lenskaya_am_e2_proc" or attacker.has_meta("is_binary_attack"))
				if is_bin74:
					amount *= 1.65
					gain_energy_with_err(attacker, 5.0)
					add_console_vectors(3)
			elif battle_mode == "level_75" and attacker != null and (attacker is Memosprite or bool(attacker.get_meta("is_memosprite", false))):
				amount *= 1.50
			elif battle_mode == "level_76" and attacker != null and attacker.is_ally:
				var l76_st: int = mini(5, int(get_meta("l76_memo_dmg_stacks", 0)))
				if l76_st > 0:
					amount *= (1.0 + 0.08 * float(l76_st))
			elif battle_mode == "level_77" and attacker != null and (attacker is Memosprite or bool(attacker.get_meta("is_memosprite", false))) and is_crit:
				amount *= 1.35
			elif battle_mode == "level_78" and attacker != null and (attacker is Memosprite or bool(attacker.get_meta("is_memosprite", false))):
				amount *= 1.45
			elif battle_mode == "level_79" and attacker != null and attacker.is_ally:
				if target.statuses.toughness_broken or (target.id == "tutorial_elite" and int(target.get_meta("tutorial_barrier_stacks", 0)) <= 0):
					amount *= 1.35
				var live_ms79: int = 0
				for ms79 in memosprites:
					if ms79 != null and ms79.is_alive():
						live_ms79 += 1
				if live_ms79 >= 2:
					amount *= 1.30
			elif battle_mode == "level_80" and attacker != null and attacker.is_ally:
				var has_ms80: bool = false
				for ms80 in memosprites:
					if ms80 != null and ms80.is_alive():
						has_ms80 = true
						break
				if has_ms80:
					amount *= 1.25
			elif battle_mode == "level_82" and target != null and not target.is_ally and get_unit_debuff_count(target) >= 3:
				amount *= 1.35
			elif battle_mode == "level_83" and attacker != null and attacker.is_ally and tag_override in ["Follow-up Attack", "follow_up", "dotseva_fua", "dotseva_fua_normal", "lenskaya_true_fua", "sanguinia_true_fua"]:
				amount *= 1.55
			elif battle_mode == "level_86" and target != null and not target.is_ally and get_unit_debuff_count(target) >= 3:
				if tag_override in ["Basic", "basic", "EnhancedBasic", "enhanced_basic", "Break", "Суперпробитие", "SuperBreak"]:
					amount *= 1.30
			elif battle_mode == "level_87" and attacker != null and attacker.is_ally:
				if tag_override in ["DoT", "dot"]:
					amount *= 1.50
				elif is_antimatter_member(attacker):
					amount *= 1.25
			elif battle_mode == "level_88" and attacker != null and attacker.is_ally and attacker.path == CombatConstants.Path.NIHILITY:
				amount *= 1.35
			elif battle_mode == "level_89" and target != null and not target.is_ally and (get_unit_debuff_count(target) >= 3 or target.statuses.toughness_broken):
				amount *= 1.30
			elif battle_mode == "level_90" and target != null and not target.is_ally and get_unit_debuff_count(target) >= 3:
				amount *= 1.20
			if target.id == "distortion_boss":
				var extra_vuln: float = 0.0
				if int(target.get_meta("distortion_breached_turns", 0)) > 0:
					extra_vuln += 0.25
				var d_cnt: int = mini(8, get_unit_debuff_count(target))
				extra_vuln += float(d_cnt) * 0.04
				if is_dot_or_fua and DistortionBoss.has_active_ally_zone(self):
					extra_vuln += 0.25
				if extra_vuln > 0.0:
					amount *= (1.0 + extra_vuln)
			elif target.id == "blot":
				var b_debuffs: int = get_unit_debuff_count(target)
				if b_debuffs < 2:
					amount *= 0.80
				elif b_debuffs >= 3:
					amount *= 1.25
			elif target.id == "distorted_mole":
				if int(target.get_meta("mole_burrowed_turns", 0)) > 0:
					amount *= 0.65
				elif int(target.get_meta("mole_disoriented_turns", 0)) > 0:
					amount *= 1.25
			elif target.id == "haette_town_bandit":
				if int(target.get_meta("bandit_panic_turns", 0)) > 0:
					amount *= (1.45 if is_dot_or_fua else 1.20)
			elif target.id == "light_thief":
				var is_ms_atk: bool = attacker != null and (attacker is Memosprite or bool(attacker.get_meta("is_memosprite", false)))
				if is_ms_atk:
					amount *= 1.25
				else:
					var lt_st: int = int(target.get_meta("light_thief_stolen_stacks", 0))
					if lt_st > 0:
						amount *= maxf(0.50, 1.0 - 0.12 * float(lt_st))
			elif target.id == "empyrean_mannequin":
				var is_ms_atk2: bool = attacker != null and (attacker is Memosprite or bool(attacker.get_meta("is_memosprite", false)))
				if is_ms_atk2:
					amount *= 1.30
				elif bool(target.get_meta("mannequin_guard_active", false)):
					amount *= 0.70
			elif target.id == "tutorial_elite":
				var is_ms_atk3: bool = attacker != null and (attacker is Memosprite or bool(attacker.get_meta("is_memosprite", false)))
				var tb_st: int = int(target.get_meta("tutorial_barrier_stacks", 0))
				if tb_st > 0:
					amount *= maxf(0.65, 1.0 - 0.07 * float(tb_st))
				if int(target.get_meta("tutorial_exam_passed_turns", 0)) > 0:
					amount *= (1.50 if is_ms_atk3 else 1.35)
				if TutorialEliteEnemy.has_active_ally_zone(self) and attacker != null and attacker.is_ally:
					amount *= 1.20
			elif target.id == "wrong_survivor":
				if not target.statuses.toughness_broken and tag_override != "Break" and tag_override != "Super Break" and not is_true_damage:
					amount *= 0.75
			elif target.id == "corrupted_light_devourer":
				var cg_st: int = int(target.get_meta("corrupted_glitch_stacks", 0))
				if cg_st > 0 and tag_override != "Break" and tag_override != "Super Break" and not is_true_damage:
					amount *= maxf(0.55, 1.0 - 0.10 * float(cg_st))

		if target != null and target.is_ally:
			if bool(get_meta("is_starvation_basic", false)):
				amount *= 0.30
			elif int(target.get_meta("tutorial_fail_mark_turns", 0)) > 0 and attacker != null and not attacker.is_ally:
				amount *= 1.12
			if tag_override == "beel_sacrifice":
				amount = BeelzebubDevourerBoss.SACRIFICE_FIRE_DAMAGE
			if target.is_ally and int(target.get_meta("marco_vuln_turns", 0)) > 0:
				amount *= (1.0 + float(target.get_meta("marco_vuln_pct", 0.18)))
			if bool(target.get_meta("server_landlord_active", false)):
				var _ma_e6 := MatveyAdminAbilities.get_matvey_admin_unit(self)
				if _ma_e6 != null and _ma_e6.eidolon >= 6:
					amount *= 1.50

		dealt = target.apply_damage(amount)
		if target != null and target.is_ally and dealt > 0.0:
			MatveyAdminAbilities.add_recorded_damage(self, dealt)
			MatveyAdminAbilities.add_deep_learning_stack(self, 1)
			LenskayaAdminAbilities.on_other_ally_hp_lost(target, dealt, self)
			RimesAdminAbilities.on_backup_copy_hp_lost(target, dealt, self)
		if was_alive and target != null and not target.is_alive() and target.id == "backup_copy_memosprite":
			RimesAdminAbilities.on_backup_copy_died(target, self)
		if was_alive and target != null and not target.is_alive() and target.is_ally:
			if not RimesAdminAbilities.try_save_original(target, self):
				LenskayaAdminAbilities.try_revive_ally(target, self)
		if was_alive and target != null and not target.is_alive() and target.id == "matvey_admin":
			MatveyAdminAbilities.on_matvey_death(self)
		if battle_recorder != null:
			battle_recorder.record_damage(attacker, target, maxf(amount, dealt))
		if was_alive and not target.is_alive() and target.is_ally:
			DanilLightDevourerAbilities.try_cancel_ally_death_e6(target, self)

		if target != null and not target.is_ally and target.is_alive() and attacker != null and (attacker is Memosprite or bool(attacker.get_meta("is_memosprite", false))):
			if target.id == "light_thief":
				LightThiefEnemy.on_hit_by_memosprite(target, attacker, self)
			elif target.id == "empyrean_mannequin":
				EmpyreanMannequinEnemy.on_hit_by_memosprite(target, attacker, self)
			elif target.id == "tutorial_elite":
				TutorialEliteEnemy.on_memosprite_event(target, attacker, true, self)

		if was_alive and not target.is_alive():
			if target.id == "blot":
				BlotEnemy.on_death(target, self)
			elif target.id == "light_thief":
				LightThiefEnemy.on_death(target, self)

	if target != null and not target.is_ally and JeffGreedBoss.is_gang_member(target):
		var _jeff_phase_triggered: bool = JeffGreedBoss.sync_shared_hp_from(target, self)
		if _jeff_phase_triggered:
			return dealt
		if attacker != null and attacker.is_ally and tag_override != "DoT":
			JeffGreedBoss.on_gang_member_attacked(target, attacker, self)

	if is_anomaly_simulation_mode() and not target.is_ally and dealt > 0.0:
		anomaly_simulation_score += dealt
		anomaly_score_changed.emit(anomaly_simulation_score)
	if target and target.has_meta("anomaly_simulation_target"):
		target.stats.hp = target.stats.max_hp
		unit_updated.emit(target)

	# Синергия Антиматерии [3]: Чёрная дыра казнит мобов с ХП < 7%
	if not target.is_ally and target.is_alive() and get_antimatter_count() >= 3 and tag_override != "black_hole_execution":
		var is_boss: bool = target.id in ["void_boss", "masked_silhouette", "shoji_vz", "velzebul_boss", "rimes_final_boss", "kyle_rebel_leader", "chronomaster_boss", "distortion_boss", "beelzebub_devourer"] or bool(target.get_meta("cannot_be_executed", false)) or bool(target.get_meta("is_weekly_boss", false)) or (target.stats.max_hp >= 50000 and not target.is_elite)
		if not is_boss and target.stats.hp / target.stats.max_hp <= 0.07:
			log_message("🕳️ Чёрная дыра [3]: ХП %s опустилось ниже 7%% -> поглощение и казнь!" % target.display_name)
			deal_damage(target, target.stats.max_hp, attacker if attacker != null else target, CombatConstants.Element.QUANTUM, false, "black_hole_execution")
			add_black_hole_absorption(1)

	# Проверка гибели Лап антиматерии
	if target is Memosprite and (target as Memosprite).definition != null and (target as Memosprite).definition.id == "antimatter_paws" and target.stats.hp <= 0.0:
		if not bool(target.get_meta("paws_despawn_handled", false)):
			target.set_meta("paws_despawn_handled", true)
			RimesAscensionAbilities.on_paws_despawn(target as Memosprite, self)
			target.defeat()

	# --- ОБЩИЕ ПОСТ-ТРИГГЕРЫ УРОНА (РАБОТАЮТ ДЛЯ ВСЕХ ВИДОВ УРОНА) ---
	if dealt > 0.0:
		var actual_loss: float = maxf(0.0, (was_hp_ratio * target.stats.max_hp) - target.stats.hp) if was_alive else dealt
		trigger_accepted_sin_hp_loss(target, actual_loss)
		# Конус «Мир, в котором ты счастлива»: статус «SQL-инъекция» накладывает уязвимость к Бинарному урону (+42%)
		if attacker != null and attacker.is_ally and not target.is_ally and int(attacker.get_meta("sql_injection_turns", 0)) > 0:
			target.set_meta("sql_injection_vuln_turns", 2)
			target.set_meta("sql_injection_vuln_skip_tick", true)
			set_meta("sql_injection_pending_clear_unit", attacker)
			log_message("💻 Конус «Мир, в котором ты счастлива»: SQL-инъекция повышает получаемый %s Бинарный урон на +42%% (2 х.)!" % target.display_name)
			unit_updated.emit(target)
		if target.is_ally and was_alive and attacker != null and not attacker.is_ally:
			if not has_meta("matvey_charge_credited_this_action"):
				set_meta("matvey_charge_credited_this_action", true)
				MatveySkyGuardianAbilities.add_memosprite_charge(2.0, self)

		if not target.is_ally and target.is_alive() and target.has_meta("scorch_burnout_active") and tag_override != "scorch_burnout_true_dmg":
			var is_memo_atk := (attacker is Memosprite) or (attacker != null and bool(attacker.get_meta("is_memosprite", false)))
			if is_memo_atk:
				var scorch_true_dmg := dealt * 0.12
				log_message("🔥 «Выжигание»: %s получает дополнительный чистый урон от урона духа памяти (%d)!" % [target.display_name, int(scorch_true_dmg)])
				deal_damage(target, scorch_true_dmg, attacker, -1, false, "scorch_burnout_true_dmg")
		# Талант Раймса: начисление Крещендо и баффа урона при получении урона союзниками
		if target.is_ally and was_alive and tag_override != "paws_backup_redirection":
			var prev_hp: float = was_hp_ratio * target.stats.max_hp
			if target.stats.hp < prev_hp:
				var hp_loss: float = prev_hp - target.stats.hp
				var r_asc := get_rimes_ascension_unit()
				if r_asc and r_asc.is_alive():
					RimesAscensionAbilities.on_ally_hp_lost(r_asc, target, hp_loss, self)
				target.set_meta("dyad_hp_dropped", true)
	
	# Талант Арсения Админа: Союзник атакует цель под срезом защиты Арсения -> +5 Векторов
	if dealt > 0.0 and target.is_alive() and not target.is_ally and attacker and attacker.is_ally:
		var has_ars_def_shred := false
		if target.has_meta("def_reductions"):
			for src in target.get_meta("def_reductions"):
				if "арсений" in src.to_lower() or "arseniy" in src.to_lower():
					has_ars_def_shred = true
					break
					
		if has_ars_def_shred:
			if not has_meta("arseniy_talent_credited_this_action"):
				set_meta("arseniy_talent_credited_this_action", true)
				var ars := get_arseniy_admin_unit()
				if ars and ars.is_alive():
					log_message("⚡ Талант Арсения Админа: Атака по ослабленной цели восстановила 5 Векторов!")
					add_console_vectors(5)

	# Конус «Пусть прошлое остаётся позади»: когда дух памяти атакует противника -> накладывает «По следам воспоминаний» на 1 ход
	if dealt > 0.0 and target.is_alive() and not target.is_ally and attacker is Memosprite:
		var m_owner: CombatUnit = (attacker as Memosprite).owner
		if m_owner != null and m_owner.is_alive() and m_owner.get_meta("light_cone_id", "") == "let_past_stay_behind":
			if not target.has_meta("traces_of_memories_turns") or int(target.get_meta("traces_of_memories_turns", 0)) <= 0:
				target.set_meta("traces_of_memories_turns", 1)
				target.set_meta("traces_of_memories_skip_tick", true)
				target.set_meta("traces_of_memories_owner", m_owner)
				log_message("👣 Конус «Пусть прошлое остаётся позади»: %s наложил статус «По следам воспоминаний» на %s на 1 ход!" % [attacker.display_name, target.display_name])
				unit_updated.emit(target)

	# Слабость Пожирателя Эха к частым атакам (теряет 0.5% макс. ХП при любой атаке союзника)
	if dealt > 0.0 and target.is_alive() and not target.is_ally and target.id == "echo_devourer" and attacker != null and (attacker.is_ally or attacker is Memosprite or bool(attacker.get_meta("is_memosprite", false))):
		EchoDevourer.on_any_ally_attack(target, attacker, self)

	# Дух памяти атакует противника -> реакции AntimatterSlave, KyleRebelLeader, PhantomMnemoglyph, CryptKeeperWraith
	if dealt > 0.0 and target.is_alive() and not target.is_ally and (attacker is Memosprite or (attacker != null and bool(attacker.get_meta("is_memosprite", false)))):
		if target.id == "antimatter_slave":
			AntimatterSlave.on_attacked_by_memosprite(target, attacker, self)
		elif target.id == "kyle_rebel_leader":
			KyleRebelLeader.on_attacked_by_memosprite(target, attacker, self)
		elif target.id == "phantom_mnemoglyph":
			PhantomMnemoglyph.on_attacked_by_memosprite(target, attacker as Memosprite, self)
		elif target.id == "crypt_keeper_wraith":
			CryptKeeperWraith.on_attacked_by_memosprite(target, attacker as Memosprite, self)

		if battle_mode == "level_43":
			var stacks: int = int(target.get_meta("oblivion_mark_stacks", 0))
			if stacks < 4:
				stacks += 1
				target.set_meta("oblivion_mark_stacks", stacks)
			target.set_meta("kyle_mind_fracture_turns", 2)
			target.set_meta("kyle_vuln_pct", stacks * 0.10)
			log_message("👁 Аномалия 43 Уровня: «Метка Забвения» на %s (%d/4 стаков, +%d%% получаемого урона)!" % [target.display_name, stacks, stacks * 10])
			unit_updated.emit(target)

		if battle_mode == "level_45":
			var living_e := get_living_enemies()
			if not living_e.is_empty():
				var rand_e = living_e[randi() % living_e.size()]
				var maiden_strike: float = (rand_e.stats.max_hp * 0.05) + 5000.0
				deal_damage(rand_e, maiden_strike, moon_maiden if moon_maiden != null else attacker, -1, false, "moon_maiden_extra")
				log_message("🌙 Аномалия 45 Уровня: Атака Духа Памяти активировала дополнительный удар Девы луны по %s!" % rand_e.display_name)

		if battle_mode == "level_46" and not has_meta("l46_sprite_buff_proc_this_turn"):
			set_meta("l46_sprite_buff_proc_this_turn", true)
			gain_skill_point()
			for a in allies:
				if a is CombatUnit and a.is_alive():
					apply_shield(a, a.stats.max_hp * 0.12, 2, "Астральный Щит")
			log_message("🛡 Аномалия 46 Уровня: Действие Духа Памяти даровало отряду щит (12%% макс. ХП) и +1 ОН!")

		if battle_mode == "level_52" and not has_meta("l52_sprite_tgh_proc_this_turn"):
			set_meta("l52_sprite_tgh_proc_this_turn", true)
			gain_skill_point()
			if not target.statuses.toughness_broken and target.toughness > 0.0:
				target.toughness = maxf(0.0, target.toughness - 30.0)
				if target.toughness <= 0.0:
					break_enemy_toughness(target, attacker)
			log_message("⚡ Аномалия 52 Уровня: Атака Духа Памяти срезает 30 стойкости %s и восстанавливает 1 ОН!" % target.display_name)

		if (battle_mode == "level_50" or battle_mode == "level_55") and target.id == "kyle_rebel_leader":
			var cur_veil: int = int(target.get_meta("rebellion_veil_stacks", 0))
			if cur_veil > 0:
				cur_veil -= 1
				target.set_meta("rebellion_veil_stacks", cur_veil)
				target.set_meta("boss_dmg_reduction", cur_veil * 0.15)
				log_message("⚡ Аномалия Сверхпрорыва: Дух Памяти сжигает дополнительный стак Завесы Кайла! (Осталось: %d)" % cur_veil)

		if battle_mode == "level_58" and not has_meta("l58_sprite_buff_proc_this_turn"):
			set_meta("l58_sprite_buff_proc_this_turn", true)
			gain_skill_point()
			for a in allies:
				if a is CombatUnit and a.is_alive():
					apply_shield(a, a.stats.max_hp * 0.15, 2, "Щит Небес")
			log_message("🛡 Аномалия 58 Уровня: Действие Духа Памяти дарует отряду щит (15%% макс. ХП) и +1 ОН!")

		var m_owner: CombatUnit = (attacker as Memosprite).owner if (attacker is Memosprite) else (attacker.get_meta("owner_unit") if attacker.has_meta("owner_unit") else null)
		if m_owner != null and m_owner.has_meta("set_bloom_defender_4"):
			if not m_owner.has_meta("bloom_defender_crit_turns") or int(m_owner.get_meta("bloom_defender_crit_turns", 0)) <= 0:
				m_owner.stats.crit_dmg += 0.30
			m_owner.set_meta("bloom_defender_crit_turns", 2)
			m_owner.set_meta("bloom_defender_crit_skip_tick", true)
			if not attacker.has_meta("bloom_defender_crit_turns") or int(attacker.get_meta("bloom_defender_crit_turns", 0)) <= 0:
				attacker.stats.crit_dmg += 0.30
			attacker.set_meta("bloom_defender_crit_turns", 2)
			attacker.set_meta("bloom_defender_crit_skip_tick", true)
			log_message("🌸 Сет «Защитница цветущей земли»: атака духа памяти повысила Крит. урон %s и %s на +30%% на 2 хода!" % [m_owner.display_name, attacker.display_name])
			unit_updated.emit(m_owner)
			unit_updated.emit(attacker)

	# Конус «Пусть прошлое остаётся позади»: когда владелец атакует противника со статусом «По следам воспоминаний»
	if dealt > 0.0 and target.is_alive() and not target.is_ally and attacker and not (attacker is Memosprite):
		if attacker.get_meta("light_cone_id", "") == "let_past_stay_behind":
			if target.has_meta("traces_of_memories_turns") and int(target.get_meta("traces_of_memories_turns", 0)) > 0:
				target.remove_meta("traces_of_memories_turns")
				target.remove_meta("traces_of_memories_skip_tick")
				target.remove_meta("traces_of_memories_owner")
				gain_energy_with_err(attacker, 10.0)
				apply_def_reduction(target, "По следам воспоминаний (конус)", 0.10, 1)
				log_message("👣 Конус «Пусть прошлое остаётся позади»: %s атаковал цель со статусом «По следам воспоминаний»! Восстановлено +10 энергии, защита %s снижена на 10%% на 1 ход!" % [attacker.display_name, target.display_name])
				unit_updated.emit(attacker)
				unit_updated.emit(target)
					
	# Талант Ленской • Хранитель небес:
	# Когда Ленская или другие союзники атакуют противника с пробитой уязвимостью,
	# урон этой атаки конвертируется в 60% урона суперпробития 1 раз за действие (или на каждый удар для Усиленной базовой атаки).
	if dealt > 0.0 and target.is_alive() and not target.is_ally and attacker and attacker.is_ally:
		if target.statuses.toughness_broken or target.toughness <= 0.0:
			if not is_true_damage and tag_override != "Суперпробитие" and tag_override != "DoT" and tag_override != "cant_kill_bonus_hit" and tag_override != "copied_e6" and tag_override != "debtor_proc" and tag_override != "elysium_extra_dmg":
				if has_lenskaya_sky_guardian_unit():
					var can_proc_talent: bool = false
					if tag_override == "EnhancedBasic":
						can_proc_talent = true
					elif not has_meta("lenskaya_talent_triggered_this_action"):
						set_meta("lenskaya_talent_triggered_this_action", true)
						can_proc_talent = true
					
					if can_proc_talent:
						var tgh: float = 30.0
						if attacker.id == "lenskaya_sky_guardian":
							if tag_override == "EnhancedBasic":
								tgh = 5.0
							elif tag_override == "Basic":
								tgh = 10.0
							elif tag_override in ["Skill", "skill_e"]:
								tgh = 30.0
						elif tag_override in ["Basic", "basic"]:
							tgh = 10.0
						elif tag_override in ["Skill", "skill", "skill_q", "skill_e"]:
							tgh = 30.0
						elif tag_override in ["Ultimate", "ultimate"]:
							tgh = 60.0

						var s_break := DamageCalculator.calc_super_break_damage(attacker, target, tgh) * 0.60
						if get_radiance_count() >= 2 and get_chosen_star_guide() == "lenskaya_sky_guardian":
							s_break *= (1.45 if get_radiance_count() >= 3 else 1.30)
						var sb_crit := false
						if attacker.id == "musienko_light_devourer" and attacker.eidolon >= 2:
							var mc_sb := MusienkoLightDevourerAbilities.roll_break_crit(attacker)
							sb_crit = bool(mc_sb.get("crit", false))
							s_break *= float(mc_sb.get("mult", 1.0))
						deal_damage(target, s_break, attacker, attacker.element, sb_crit, "Суперпробитие")
						log_message("🏹 Талант Ленской • Хранитель небес: Атака по пробитой цели %s конвертирована в %d урона суперпробития (60%%)!" % [target.display_name, int(s_break)])

	# Пожиратели света [1 / 4]: Конвертация урона стойкости атаки по пробитому врагу в 20% (или 50% при [4]) урона суперпробития 1 раз
	if dealt > 0.0 and target.is_alive() and not target.is_ally and attacker and attacker.is_ally:
		sync_she_who_loves_love_aura()
		var ld_tier := get_light_devourers_count()
		if ld_tier >= 4 and not bool(target.get_meta("light_devourers_t4_active", false)):
			target.set_meta("light_devourers_t4_active", true)
		if ld_tier >= 1 and is_light_devourers_member(attacker) and (target.statuses.toughness_broken or target.toughness <= 0.0):
			if not is_true_damage and not (tag_override in ["Суперпробитие", "SuperBreak", "Break", "DoT", "True Damage", "cant_kill_bonus_hit", "copied_e6", "debtor_proc", "elysium_extra_dmg", "harbingers_true_dmg"]):
				var ld_hits: Array = get_meta("ld_sb_targets_this_action", [])
				if not (target in ld_hits):
					ld_hits.append(target)
					set_meta("ld_sb_targets_this_action", ld_hits)
					var ld_tgh: float = 30.0
					if attacker.has_meta("current_hit_toughness"):
						ld_tgh = float(attacker.get_meta("current_hit_toughness", 30.0))
					elif tag_override in ["Basic", "basic"]:
						ld_tgh = 10.0
					elif tag_override in ["EnhancedBasic", "enhanced_basic"]:
						ld_tgh = 25.0
					elif tag_override in ["Skill", "skill", "skill_q", "skill_e"]:
						ld_tgh = 30.0
					elif tag_override in ["Ultimate", "ultimate"]:
						ld_tgh = 60.0
					var ld_sb_mult: float = 0.50 if ld_tier >= 4 else 0.20
					var ld_sb_dmg := DamageCalculator.calc_super_break_damage(attacker, target, ld_tgh) * ld_sb_mult
					var ld_sb_crit := false
					if attacker.id == "musienko_light_devourer" and attacker.eidolon >= 2:
						var mc_ld := MusienkoLightDevourerAbilities.roll_break_crit(attacker)
						ld_sb_crit = bool(mc_ld.get("crit", false))
						ld_sb_dmg *= float(mc_ld.get("mult", 1.0))
					deal_damage(target, ld_sb_dmg, attacker, attacker.element, ld_sb_crit, "Суперпробитие")
					log_message("🌑 Пожиратели света [%d]: Атака %s по пробитой цели %s конвертирована в %d урона суперпробития (%d%%)!" % [ld_tier, attacker.display_name, target.display_name, int(ld_sb_dmg), int(ld_sb_mult * 100.0)])

	# Наама • Пожирательница света: След 1 (+5 Зеро за атаку по врагу с «Неутолимым либидо», макс. 5 за атаку) и «Лорд Опустошения» (+50% / +150% Суперпробития)
	if dealt > 0.0 and not target.is_ally and attacker != null and attacker.is_ally:
		if not is_true_damage and not (tag_override in ["Суперпробитие", "SuperBreak", "Break", "DoT", "True Damage", "cant_kill_bonus_hit", "copied_e6", "debtor_proc", "elysium_extra_dmg", "harbingers_true_dmg"]):
			NaamaLightDevourerAbilities.on_ally_attack_hit_enemy(attacker, target, self)
			if target.is_alive() and int(attacker.get_meta("naama_ld_lord_turns", 0)) > 0 and (target.statuses.toughness_broken or target.toughness <= 0.0):
				var lord_hits: Array = get_meta("naama_ld_lord_sb_targets_this_action", [])
				if not (target in lord_hits):
					lord_hits.append(target)
					set_meta("naama_ld_lord_sb_targets_this_action", lord_hits)
					var lord_tgh: float = 30.0
					if attacker.has_meta("current_hit_toughness"):
						lord_tgh = float(attacker.get_meta("current_hit_toughness", 30.0))
					elif tag_override in ["Basic", "basic"]:
						lord_tgh = 10.0
					elif tag_override in ["EnhancedBasic", "enhanced_basic"]:
						lord_tgh = 25.0
					elif tag_override in ["Skill", "skill", "skill_q", "skill_e"]:
						lord_tgh = 30.0
					elif tag_override in ["Ultimate", "ultimate"]:
						lord_tgh = 60.0
					var lord_sb_mult: float = float(attacker.get_meta("naama_ld_lord_sb_mult", 0.35))
					var lord_sb_dmg := DamageCalculator.calc_super_break_damage(attacker, target, lord_tgh) * lord_sb_mult
					var lord_sb_crit := false
					if attacker.id == "musienko_light_devourer" and attacker.eidolon >= 2:
						var mc_lord := MusienkoLightDevourerAbilities.roll_break_crit(attacker)
						lord_sb_crit = bool(mc_lord.get("crit", false))
						lord_sb_dmg *= float(mc_lord.get("mult", 1.0))
					deal_damage(target, lord_sb_dmg, attacker, attacker.element, lord_sb_crit, "Суперпробитие")
					log_message("🔥 «Лорд Опустошения»: %s дополнительно наносит %s %d урона Суперпробития (%d%%)!" % [attacker.display_name, target.display_name, int(lord_sb_dmg), int(lord_sb_mult * 100.0)])

			# Конус «Синтез грехов»: доп. ветряной урон пробития 20% (не пробит) / 50% (пробит), +25% если атака тратила Зеро
			if target.is_alive() and attacker.get_meta("light_cone_id", "") == "synthesis_of_sins":
				var sos_hits: Array = get_meta("sos_hit_targets_this_action", [])
				if not (target in sos_hits):
					sos_hits.append(target)
					set_meta("sos_hit_targets_this_action", sos_hits)
					var is_tgt_broken: bool = target.statuses.toughness_broken or target.toughness <= 0.0
					var sos_mult: float = 0.50 if is_tgt_broken else 0.20
					var spent_zero: bool = bool(get_meta("action_spent_xaeroh", false))
					var sos_dmg: float = DamageCalculator.calc_break_damage(attacker, target, sos_mult, CombatConstants.Element.WIND) * (1.25 if spent_zero else 1.0)
					var sos_crit: bool = false
					if attacker.id == "musienko_light_devourer" and attacker.eidolon >= 2:
						var mc_sos := MusienkoLightDevourerAbilities.roll_break_crit(attacker)
						sos_crit = bool(mc_sos.get("crit", false))
						sos_dmg *= float(mc_sos.get("mult", 1.0))
					deal_damage(target, sos_dmg, attacker, CombatConstants.Element.WIND, sos_crit, "Break")
					log_message("🌪 Конус «Синтез грехов»: %s наносит %s %d доп. ветряного урона пробития (%d%%%s)!" % [attacker.display_name, target.display_name, int(sos_dmg), int(sos_mult * 100.0), " ×1.25 за Зеро" if spent_zero else ""])

			# Конус «Обречённый реципиент»: за каждое нанесение урона базовой атакой +1 ур. «Сепсиса»; при 6 ур. сброс, снятие контроля и продвижение 100% (перезарядка 1 ход владельца)
			if attacker.get_meta("light_cone_id", "") == "doomed_recipient" and (tag_override in ["Basic", "basic", "EnhancedBasic", "enhanced_basic"]):
				if int(attacker.get_meta("sepsis_cooldown_turns", 0)) <= 0:
					var sep: int = int(attacker.get_meta("sepsis_stacks", 0)) + 1
					if sep >= 6:
						attacker.set_meta("sepsis_stacks", 0)
						attacker.set_meta("sepsis_cooldown_turns", 1)
						attacker.set_meta("sepsis_cd_skip_tick", attacker == current_unit)
						attacker.statuses.skip_next_turn = false
						attacker.statuses.skip_next_turn_source = ""
						attacker.remove_meta("charmed_by_naama")
						if attacker == current_unit:
							attacker.set_meta("action_advance_pending", float(attacker.get_meta("action_advance_pending", 0.0)) + 100.0)
						else:
							attacker.advance_action(100.0)
						action_order_changed.emit()
						log_message("🩸 Конус «Обречённый реципиент»: 6/6 «Сепсиса»! С %s снят контроль, действие продвинуто на 100%% (перезарядка 1 ход)!" % attacker.display_name)
					else:
						attacker.set_meta("sepsis_stacks", sep)
					unit_updated.emit(attacker)

	# Предвестники войны [2]: Дополнительный чистый урон от нанесенного урона
	if dealt > 0.0 and target.is_alive() and not target.is_ally and attacker and attacker.is_ally:
		if not is_true_damage and tag_override != "harbingers_true_dmg" and tag_override != "True Damage":
			var h_tier := int(get_meta("active_factions", {}).get("harbingers_of_war", 0))
			if h_tier >= 2 and ("harbingers_of_war" in FactionSystem.get_unit_factions(attacker.id)):
				var d_cnt := get_unit_debuff_count(target)
				if d_cnt > 0:
					var p_dmg: float = dealt * (0.05 * float(d_cnt))
					deal_damage(target, p_dmg, attacker, -1, false, "harbingers_true_dmg")
					log_message("⚔️ Предвестники войны [2]: Доп. чистый урон по %s: %d (5%% * %d ослаблений)!" % [target.display_name, int(p_dmg), d_cnt])
											
	if was_alive and not target.is_alive() and target.is_ally and target.id == "musienko_light_devourer":
		MusienkoLightDevourerAbilities.on_death(target, self)

	if was_alive and not target.is_alive() and not target.is_ally:
		var ars := get_arseniy_admin_unit()
		if ars and ars.is_alive() and ars.eidolon >= 1:
			gain_energy_with_err(ars, 5.0)

		# Эйдолон 2 Каори • Хранитель небес: Победа над противником Навыком духа памяти или Совместной атакой даёт Кики доп. ход
		if attacker != null and (attacker.id == "kiki_memosprite" or bool(attacker.get_meta("is_kiki", false))):
			var is_kiki_skill := bool(get_meta("in_kiki_skill_action", false))
			var is_joint := bool(get_meta("in_kaori_joint_attack", false))
			if is_kiki_skill or is_joint:
				var kiki_sp: Memosprite = attacker as Memosprite if attacker is Memosprite else null
				if kiki_sp != null:
					KaoriSkyGuardianAbilities.check_and_grant_e2_extra_turn(kiki_sp, self, "победа над противником")
			
	# Талант Жоана: +1 Последнее желание, когда союзник наносит урон себе сам
	if dealt > 0.0 and target.is_ally and attacker == target:
		if not has_meta("joan_wish_granted_self_harm_turn"):
			set_meta("joan_wish_granted_self_harm_turn", true)
			var js: CombatUnit = get_joan_spirit_unit()
			if js and js.is_alive():
				JoanSpiritAbilities.add_last_wish(js, 1, self)
		
	if dealt > 0.0 and target.is_ally and attacker and not attacker.is_ally:
		if target.has_meta("set_silhouette_4"):
			var s_stacks: int = int(target.get_meta("relic_silhouette_stacks", 0))
			if s_stacks < 5:
				var new_s_stacks: int = s_stacks + 1
				target.set_meta("relic_silhouette_stacks", new_s_stacks)
				target.set_meta("relic_silhouette_atk_pct", float(new_s_stacks) * 0.05)

	# Чистый вымысел: начисление очков за урон боссу
	if dealt > 0.0 and battle_mode.begins_with("pure_fiction_") and target != null and (target.get_meta("is_pure_fiction_boss", false) or target == pure_fiction_boss_unit):
		if pure_fiction_boss_max_hp > 0.0:
			var hp_lost_pct: float = clampf(1.0 - (target.stats.hp / pure_fiction_boss_max_hp), 0.0, 1.0)
			var target_score: int = int(hp_lost_pct * float(PureFictionManager.SCORE_WAVE3_BOSS_MAX))
			var delta_score: int = target_score - int(pure_fiction_boss_hp_score_awarded)
			if delta_score > 0:
				pure_fiction_boss_hp_score_awarded = float(target_score)
				pure_fiction_current_score = mini(PureFictionManager.MAX_SCORE_PER_HALF, pure_fiction_current_score + delta_score)
				pure_fiction_score_changed.emit(pure_fiction_current_score, PureFictionManager.MAX_SCORE_PER_HALF)

	# Чистый вымысел: Какофония «Экспозиция» — стак периодического урона
	if dealt > 0.0 and battle_mode.begins_with("pure_fiction_") and target != null and not target.is_ally and (tag_override == "DoT" or tag_override == "dot"):
		if pure_fiction_is_surge and pure_fiction_active_cacophony == "exposition":
			pure_fiction_dot_buff_stacks = mini(99, pure_fiction_dot_buff_stacks + 1)

	# Аномалия 53 Уровня: Атака по пробитому врагу продвигает Духов Памяти на 20%
	if dealt > 0.0 and battle_mode == "level_53" and target != null and not target.is_ally and target.statuses.toughness_broken and attacker != null and attacker.is_ally and not (attacker is Memosprite):
		if not has_meta("l53_adv_proc_this_action"):
			set_meta("l53_adv_proc_this_action", true)
			for m in memosprites:
				if m is Memosprite and m.is_alive():
					m.advance_action(20.0)
			action_order_changed.emit()
			log_message("⚡ Аномалия 53 Уровня: Атака по пробитому врагу продвинула Духов Памяти на 20%!")

	# Аномалия 54 Уровня: Суперпробитие детонирует DoT-эффекты (60% силы)
	if dealt > 0.0 and battle_mode == "level_54" and (tag_override == "Суперпробитие" or tag_override == "SuperBreak") and target != null and not target.is_ally and target.is_alive():
		explode_dots(target, attacker, 0.60)
		log_message("☣ Аномалия 54 Уровня: Суперпробитие сдетонировало DoT-эффекты на %s (60%% силы)!" % target.display_name)

	# Аномалия 56 Уровня: Бонус-атака по пробитому врагу вызывает Сверхпробой (75%) и даёт 10 энергии
	if dealt > 0.0 and battle_mode == "level_56" and tag_override in ["Follow-up Attack", "follow_up", "dotseva_fua", "dotseva_fua_normal", "lenskaya_true_fua", "sanguinia_true_fua"] and target != null and not target.is_ally and target.statuses.toughness_broken and target.is_alive():
		var extra_sb := DamageCalculator.calc_super_break_damage(attacker, target, 30.0) * 0.75
		deal_damage(target, extra_sb, attacker, attacker.element, false, "Суперпробитие")
		gain_energy_with_err(attacker, 10.0)
		log_message("⚡ Аномалия 56 Уровня: Бонус-атака по пробитому врагу вызвала Сверхпробой (%d урона) и дала 10 энергии %s!" % [int(extra_sb), attacker.display_name])

	# Конфетная вечеринка Сары — пост-триггеры урона (Уровни 1, 2, 5)
	if dealt > 0.0 and candy_party_level > 0 and target != null and not target.is_ally:
		if candy_party_level == 1 and (tag_override == "Суперпробитие" or tag_override == "SuperBreak"):
			CandyPartyManager.on_super_break_dealt(self, dealt, attacker)
		elif candy_party_level == 2 and (tag_override == "DoT" or tag_override == "dot" or String(get_meta("current_damage_tag", "")) == "DoT"):
			if has_meta("candy_turn_dot_unit") and get_meta("candy_turn_dot_unit") == target:
				set_meta("candy_turn_dot_hit", true)
			CandyPartyManager.add_orbital_cannon_charge(self, 1)
		elif candy_party_level == 5 and attacker != null and attacker.is_ally:
			CandyPartyManager.on_finale_damage_dealt(self, attacker, target, dealt, tag_override)
				
	if attacker and attacker.get_meta("light_cone_id", "") == "perfect_metamorphosis" and tag_override != "copied_e6" and tag_override != "cant_kill_bonus_hit" and tag_override != "debtor_proc" and tag_override != "dotseva_fua" and tag_override != "dotseva_fua_normal" and tag_override != "DoT":
		var current_stacks := int(attacker.get_meta("meta_spd_stacks", 0))
		if current_stacks < 3:
			attacker.set_meta("meta_spd_stacks", current_stacks + 1)
			attacker.add_speed_modifier(0.0, 6.0)

	if attacker and attacker.get_meta("light_cone_id", "") == "perfect_metamorphosis" and not target.is_ally:
		if not target.has_meta("radiance_status_turns") or int(target.get_meta("radiance_status_turns", 0)) <= 0:
			target.set_meta("radiance_status_turns", 1)
			target.set_meta("radiance_owner", attacker)
			log_message("🦋 Конус «Идеальный метаморфоз»: на %s наложен статус «Сияние» (Горение) на 1 ход." % target.display_name)
			
	if attacker and attacker.get_meta("light_cone_id", "") == "cant_kill_you" and is_crit and tag_override != "cant_kill_bonus_hit" and tag_override != "copied_e6" and tag_override != "debtor_proc" and tag_override != "dotseva_fua" and tag_override != "dotseva_fua_normal" and tag_override != "DoT":
		var extra_dmg := attacker.stats.get_effective_atk(attacker.statuses) * 0.20
		deal_damage(target, extra_dmg, attacker, attacker.element, false, "cant_kill_bonus_hit")

	# Конус «Прощание перед пробуждением»: Атака восстанавливает 8 ед. энергии (1 раз за ход)
	if dealt > 0.0 and attacker and attacker.is_ally and not target.is_ally and attacker.get_meta("light_cone_id", "") == "farewell_before_awakening":
		var is_non_attack := (tag_override in ["DoT", "Break", "SuperBreak", "Суперпробитие", "cant_kill_bonus_hit", "copied_e6", "debtor_proc", "mask_retaliation", "elysium_extra_dmg", "paws_backup_redirection"]) or has_meta("is_processing_dots")
		if not is_non_attack and not bool(attacker.get_meta("farewell_energy_proc_this_turn", false)):
			attacker.set_meta("farewell_energy_proc_this_turn", true)
			gain_energy_with_err(attacker, 8.0)
			log_message("🏹 Конус «Прощание перед пробуждением»: %s совершил атаку и восстановил 8 ед. энергии!" % attacker.display_name)
			unit_updated.emit(attacker)
		
	var is_any_fua: bool = (tag_override == "Бонус-атака" or tag_override == "FollowUp" or tag_override == "dotseva_fua" or tag_override == "copied_e6" or tag_override == "debtor_proc" or tag_override == "lenskaya_fua" or tag_override == "lenskaya_true_fua" or tag_override == "sanguinia_true_fua" or tag_override == "sicir_kneecap_fua" or tag_override == "sicir_talent_fua" or tag_override.ends_with("_fua") or bool(get_meta("is_sanguinia_guest_fua", false)))
	if attacker and attacker.is_ally and is_any_fua:
		# Конус «Последнее лето»:
		# Когда владелец (в т.ч. призываемые существа) наносит FUA -> накладывает «Закрой глаза» на 1 ход (+30% получаемого FUA урона)
		var is_last_summer_attacker: bool = (attacker.get_meta("light_cone_id", "") == "last_summer")
		if not is_last_summer_attacker and attacker is Memosprite:
			var m_owner: CombatUnit = (attacker as Memosprite).owner
			if m_owner != null and m_owner.get_meta("light_cone_id", "") == "last_summer":
				is_last_summer_attacker = true
		elif not is_last_summer_attacker and attacker.has_meta("owner_unit"):
			var s_owner: CombatUnit = attacker.get_meta("owner_unit")
			if s_owner != null and s_owner.get_meta("light_cone_id", "") == "last_summer":
				is_last_summer_attacker = true

		if is_last_summer_attacker and target != null and target.is_alive() and not target.is_ally:
			target.set_meta("close_eyes_turns", 1)
			target.set_meta("close_eyes_skip_tick", true)
			log_message("🌸 Конус «Последнее лето»: %s наложил статус «Закрой глаза» на %s на 1 ход!" % [attacker.display_name, target.display_name])
			unit_updated.emit(target)

		# Когда союзники наносят урон FUA по противнику со статусом «Закрой глаза» -> +3% получаемого FUA урона (до 48%)
		if not is_last_summer_attacker and target != null and target.is_alive() and not target.is_ally and target.has_meta("close_eyes_turns") and int(target.get_meta("close_eyes_turns", 0)) > 0:
			var cur_perm: float = float(target.get_meta("close_eyes_perm_fua_vuln", 0.0))
			if cur_perm < 0.48:
				var new_perm: float = minf(cur_perm + 0.03, 0.48)
				target.set_meta("close_eyes_perm_fua_vuln", new_perm)
				log_message("🌸 Конус «Последнее лето»: FUA союзника повысила получаемый %s урон бонус-атак на +3%% (всего: +%d%%/48%%)!" % [target.display_name, int(new_perm * 100.0)])
				unit_updated.emit(target)

		# Конус «Течение крови»: Бонус-атака повышает СА владельца на 5% (до 14 раз = +70%)
		if attacker.get_meta("light_cone_id", "") == "flow_of_blood":
			var is_current_fua: bool = (tag_override == "Бонус-атака" or tag_override == "FollowUp" or tag_override == "sicir_kneecap_fua" or tag_override == "sicir_talent_fua" or tag_override.ends_with("_fua") or tag_override == "debtor_proc" or tag_override == "dotseva_fua" or tag_override == "lenskaya_fua" or tag_override == "lenskaya_true_fua" or tag_override == "sanguinia_true_fua" or bool(get_meta("is_sanguinia_guest_fua", false)))
			if is_current_fua:
				if not has_meta("flow_of_blood_credited_this_fua"):
					set_meta("flow_of_blood_credited_this_fua", true)
					var cur_stacks: int = int(attacker.get_meta("flow_of_blood_atk_stacks", 0))
					if cur_stacks < 14:
						var new_stacks: int = cur_stacks + 1
						attacker.set_meta("flow_of_blood_atk_stacks", new_stacks)
						attacker.set_meta("flow_of_blood_atk_pct", float(new_stacks) * 0.05)
						log_message("🩸 Конус «Течение крови»: Бонус-атака повысила СА %s на +5%% (стаки: %d/14, всего: +%d%%)!" % [
							attacker.display_name, new_stacks, new_stacks * 5
						])
						unit_updated.emit(attacker)

		# Конус «Зеркальная иллюзия»: +5 энергии за Бонус-атаку (до 3 раз за ход)
		if attacker.get_meta("light_cone_id", "") == "mirror_illusion":
			if not has_meta("mirror_illusion_credited_this_fua"):
				set_meta("mirror_illusion_credited_this_fua", true)
				var trig: int = int(attacker.get_meta("mirror_illusion_triggers", 0))
				if trig > 0:
					attacker.set_meta("mirror_illusion_triggers", trig - 1)
					gain_energy_with_err(attacker, 5.0)
					log_message("🪞 Конус «Зеркальная иллюзия»: Бонус-атака восстановила 5 ед. энергии %s (осталось зарядов: %d/3)." % [attacker.display_name, trig - 1])
					
		if attacker.has_meta("set_galilean_4"):
			if not has_meta("galilean_fua_started_this_action"):
				set_meta("galilean_fua_started_this_action", true)
				attacker.set_meta("relic_galilean_stacks", 0)
				attacker.set_meta("relic_galilean_atk_pct", 0.0)
				
			var cur_g_stacks: int = int(attacker.get_meta("relic_galilean_stacks", 0))
			if cur_g_stacks < 8:
				var new_g_stacks: int = cur_g_stacks + 1
				attacker.set_meta("relic_galilean_stacks", new_g_stacks)
				attacker.set_meta("relic_galilean_atk_pct", float(new_g_stacks) * 0.04)
				attacker.set_meta("relic_galilean_turns", 3)
				attacker.set_meta("relic_galilean_skip_tick", true)
				
		for ally in allies:
			if ally.is_alive() and ally.has_meta("has_set_irkutsk") and ally != attacker:
				if not ally.has_meta("irkutsk_fua_credited_this_action"):
					ally.set_meta("irkutsk_fua_credited_this_action", true)
					
					var i_stacks: int = int(ally.get_meta("relic_irkutsk_feat_stacks", 0))
					if i_stacks < 5:
						var new_i_stacks: int = i_stacks + 1
						ally.set_meta("relic_irkutsk_feat_stacks", new_i_stacks)
						log_message("Сет Иркутска: %s получил стак Подвига от %s (%d/5)." % [ally.display_name, attacker.display_name, new_i_stacks])

	# Е6 Сары: При нанесении Бинарного урона союзником Сара бьет на 30% СА и продвигает пати на 3%
	if is_binary and attacker and attacker.is_ally and attacker.id != "sara_admin" and not has_meta("sara_e6_processing"):
		var sara_e6 := get_sara_admin_unit()
		if sara_e6 and sara_e6.is_alive() and sara_e6.eidolon >= 6 and target.is_alive():
			set_meta("sara_e6_processing", true)
			var res_e6 := calc_dmg(sara_e6, target, 0.30, 0.0, false, 0.0, 0.0, false, true, "Binary")
			deal_damage(target, res_e6.damage, sara_e6, CombatConstants.Element.LIGHTNING, res_e6.crit, "Binary")
			
			for ally in allies:
				if ally.is_alive():
					ally.advance_action(3.0)
			action_order_changed.emit()
			remove_meta("sara_e6_processing")

	# Файрвол Серверного Вируса: каждый удар Бинарного урона (или любая атака союзника на 34 уровне) снимает 1 слой
	if (is_binary or (battle_mode == "level_34" and attacker != null and attacker.is_ally)) and target.is_alive() and target.id == "server_virus" and target.has_meta("server_virus_firewall"):
		var fw: int = int(target.get_meta("server_virus_firewall", 0))
		if fw > 0:
			fw -= 1
			target.set_meta("server_virus_firewall", fw)
			log_message("🛡 Файрвол Серверного Вируса ослаблен! Осталось слоёв: %d" % fw)
			if battle_mode == "level_34":
				gain_skill_point()
				for ally in allies:
					if ally != null and ally.is_alive():
						ally.advance_action(15.0)
				action_order_changed.emit()
				log_message("⚡ Аномалия 34 Уровня: Снятие слоя Брандмауэра продвинуло отряд на 15%% и восстановило 1 ОН!")
			if fw == 0:
				add_console_vectors(10)
				target.set_meta("server_virus_breached_turns", 2)
				log_message("💥 Файрвол Серверного Вируса полностью взломан! Получено +10 Векторов, цель получает +20% уязвимости на 2 хода!")
				unit_updated.emit(target)
			
	var has_debtor := target.has_meta("dotseva_debtor_status")
	var dotseva_unit := get_dotseva_unit()
	
	if dotseva_unit and dotseva_unit.is_alive() and dotseva_unit.eidolon >= 6:
		has_debtor = true
		
	if was_alive and not target.is_alive() and has_debtor:
		if dotseva_unit and dotseva_unit.is_alive():
			add_calibration_stacks(dotseva_unit, 2)
			var cal_stacks := int(dotseva_unit.get_meta("dotseva_calibration_stacks", 0))
			var debtor_dmg := dotseva_unit.stats.atk * 0.30 + (cal_stacks * 80.0)
			
			var adjacent := get_adjacent_enemies(target)
			for adj in adjacent:
				if adj.is_alive():
					deal_damage(adj, debtor_dmg, dotseva_unit, dotseva_unit.element, false, "debtor_proc")
			
	if was_alive and not target.is_alive() and tag_override == "dotseva_fua":
		var dotseva := get_dotseva_unit()
		if dotseva and dotseva.is_alive():
			add_calibration_stacks(dotseva, 2)

	if attacker != null and attacker.is_ally and not target.is_ally and amount > 0.0:
		if not target in action_hit_enemies:
			action_hit_enemies.append(target)
		current_action_total_dmg += amount
		set_meta("current_action_total_dmg", current_action_total_dmg)

		# Вытягивание жизни (Михаил): исцеление атакующего союзника на 0.5% урона и счётчик 6 атак
		if target.has_meta("mikhail_life_drain") and bool(target.get_meta("mikhail_life_drain")):
			var leech := maxf(1.0, amount * 0.005)
			heal_unit(attacker, leech)
			var last_action_id: int = int(target.get_meta("mikhail_life_drain_last_action_id", -1))
			if last_action_id != current_attack_action_id:
				target.set_meta("mikhail_life_drain_last_action_id", current_attack_action_id)
				var hits: int = int(target.get_meta("mikhail_life_drain_hits", 0)) + 1
				target.set_meta("mikhail_life_drain_hits", hits)
				unit_updated.emit(target)
				if hits >= 6:
					MikhailAbilities.proc_life_drain_completion(target, self)

		# Эйдолон 2 Михаила: при нанесении урона врагу с дебаффами восстанавливает 3 энергии
		if attacker.id == "mikhail" and attacker.eidolon >= 2 and get_unit_debuff_count(target) > 0:
			if not attacker.has_meta("mikhail_e2_energy_proc"):
				attacker.set_meta("mikhail_e2_energy_proc", true)
				attacker.gain_energy(3.0)
		
		# Чистый урон фракции «Хранители небес» и дебаффа «Реальность»
		if not is_true_damage and tag_override != "sky_guardian_pure_dmg" and tag_override != "ego_reality_proc" and tag_override != "elysium_e2_true_dmg" and tag_override != "elysium_extra_dmg" and tag_override != "moon_maiden":
			var sg_cnt := get_sky_guardians_count()
			var is_sg_hero: bool = (FactionSystem.FACTIONS.has("sky_guardians") and attacker.id in FactionSystem.FACTIONS["sky_guardians"].members)
			var is_sg_memosprite: bool = (attacker is Memosprite and attacker.owner != null and FactionSystem.FACTIONS.has("sky_guardians") and attacker.owner.id in FactionSystem.FACTIONS["sky_guardians"].members)
			
			if is_sg_hero and sg_cnt >= 1 and target.is_alive():
				var pure_amt := amount * (0.05 * float(sg_cnt))
				if pure_amt > 0.0:
					deal_damage(target, pure_amt, attacker, -1, false, "sky_guardian_pure_dmg")
			elif is_sg_memosprite and sg_cnt >= 2 and target.is_alive():
				var pure_amt := amount * 0.08
				if pure_amt > 0.0:
					deal_damage(target, pure_amt, attacker, -1, false, "sky_guardian_pure_dmg")
					
			if target.is_alive() and target.has_meta("ego_reality_true_dmg_turns") and int(target.get_meta("ego_reality_true_dmg_turns", 0)) > 0:
				var reality_pure := amount * 0.05
				if reality_pure > 0.0:
					deal_damage(target, reality_pure, attacker, -1, false, "ego_reality_proc")
	
	# Сет: Сервер в глубинах реальности (Бинарная уязвимость +18% на 2 хода при поражении Бинарным Навыком E)
	if attacker != null and attacker.has_meta("has_set_server_depths") and attacker.has_meta("is_casting_skill_e"):
		if is_binary and not target.is_ally and target.is_alive():
			var vuln_dict: Dictionary = target.get_meta("server_depths_vuln_sources", {}).duplicate()
			vuln_dict[attacker.id] = 2
			target.set_meta("server_depths_vuln_sources", vuln_dict)
			target.set_meta("server_depths_vuln_skip_tick", true)
	
	# Е4 Арсения: доп. 40% СА Бинарным уроном по врагу с ослаблениями (с защитой от рекурсии)
	if attacker and attacker.id == "arseniy_admin" and attacker.eidolon >= 4 and not target.is_ally and not has_meta("arseniy_e4_processing"):
		if not target.statuses.debuffs.is_empty() or target.has_meta("def_reductions") or has_any_dot(target):
			set_meta("arseniy_e4_processing", true)
			var extra_e4 := calc_dmg(attacker, target, 0.40, 0.0, false, 0.0, 0.0, false, true, "Binary")
			deal_damage(target, extra_e4.damage, attacker, CombatConstants.Element.QUANTUM, extra_e4.crit, "Binary")
			remove_meta("arseniy_e4_processing")
			
	# Аномалия Уровня 13 / 33: Навыки союзников снижают защиту целей на -10% / -15% на 2 хода
	if (battle_mode == "level_13" or battle_mode == "level_33") and attacker != null and attacker.is_ally and (tag_override == "Skill" or tag_override == "skill"):
		var shred_pct: float = 0.15 if battle_mode == "level_33" else 0.10
		var shred_name: String = "Сверлящий разряд (ур. 33)" if battle_mode == "level_33" else "Сверлящий разряд (ур. 13)"
		apply_def_reduction(target, shred_name, shred_pct, 2)
	
	var is_non_ult_tag: bool = (tag_override == "Skill" or tag_override == "skill" or tag_override == "Basic" or tag_override == "basic" or tag_override == "Binary" or tag_override == "Follow-up" or tag_override == "DoT" or tag_override == "True Damage" or tag_override == "blood_soaked_ult_bonus")
	var is_ult_hit: bool = (tag_override == "Ultimate" or tag_override == "ultimate" or (attacker != null and attacker.has_meta("is_casting_ultimate") and not is_non_ult_tag))
	if battle_mode == "level_9" and is_ult_hit and tag_override != "True Damage" and not has_meta("level9_true_processing"):
		if attacker != null and attacker.is_ally and target != null and target.is_alive():
			set_meta("level9_true_processing", true)
			var raw_true_dmg := amount * 0.30
			deal_damage(target, raw_true_dmg, attacker, -1, false, "True Damage")
			remove_meta("level9_true_processing")
	
	# --- ТРИГГЕР ДЖЕФФА: Хилл отряда при тиках DoT на цели под Бассами ---
	if tag_override == "DoT" and target.is_alive() and target.has_meta("jeff_bass_listen_turns") and int(target.get_meta("jeff_bass_listen_turns", 0)) > 0:
		var jeff := get_jeff_unit()
		if jeff and jeff.is_alive():
			var heal_pct: float = 0.03
			var heal_val := jeff.stats.max_hp * heal_pct
			for ally in allies:
				if ally.is_alive():
					heal_unit(ally, heal_val)
			log_message("🎶 Бассы! Слушай!: Сработал DoT-эффект на %s. Отряд исцелен на %d ХП (3%% макс. ХП Джеффа)!" % [target.display_name, int(heal_val)])
			
	
	if target.id == "musienko" and dealt > 0.0:
		MusienkoAbilities.increment_retribution_stacks(target, self)
	
	if original_amount > 0.0 and target.is_ally:
		# 1. Атака врага по союзнику (даже если урон ушел в щит)
		if attacker and not attacker.is_ally:
			gain_energy_with_err(target, 10.0)
			# Срабатывает только в ход врага, при АоЕ по 4 союзникам выдаст ровно 1 стак на первом союзнике
			if current_unit and not current_unit.is_ally:
				notify_joan_spirit_last_wish("enemy_attack")
				
		# 2. Урон союзника самому себе или отряду (в свой ход)
		elif attacker and attacker.is_ally:
			if current_unit and current_unit.is_ally:
				notify_joan_spirit_last_wish("ally_self_harm")
	
	if dealt > 0.0:
		if was_alive and not target.is_alive() and not target.is_ally:
			var keloist := get_keloist_unit()
			if keloist and keloist.is_alive():
				gain_energy_with_err(keloist, 5.0)
			if target.has_meta("keloist_orthoshield_turns") and int(target.get_meta("keloist_orthoshield_turns", 0)) > 0:
				if keloist and keloist.is_alive() and keloist.eidolon >= 2:
					gain_skill_point()
					gain_skill_point()

		if attacker and attacker.is_ally and attacker.id != "keloist" and not target.is_ally and tag_override != "DoT":
			var keloist := get_keloist_unit()
			if keloist and keloist.is_alive():
				KeloistAbilities.increment_command_stacks(keloist, 1, self)
				
		if attacker and attacker.is_ally and tag_override != "DoT" and tag_override != "keloist_joint_attack" and target.is_alive():
			if attacker.has_meta("keloist_orthoshield_turns") and int(attacker.get_meta("keloist_orthoshield_turns", 0)) > 0:
				var hit_list: Array = []
				if attacker.has_meta("keloist_joint_attack_hit_list"):
					hit_list = attacker.get_meta("keloist_joint_attack_hit_list")
				if not target in hit_list:
					hit_list.append(target)
					attacker.set_meta("keloist_joint_attack_hit_list", hit_list)
					KeloistAbilities.trigger_joint_attack(target, self)
	
	var is_ult: bool = (tag_override == "Ultimate" or tag_override == "ultimate" or (attacker != null and attacker.has_meta("is_casting_ultimate") and not is_non_ult_tag))
	
	if attacker and attacker.is_ally and (is_any_fua or is_ult):
		var js: CombatUnit = get_joan_spirit_unit()
		if js and js.is_alive():
			JoanSpiritAbilities.add_gold_remnants(js, self)


	# --- СЛЕД 2 ЖОАНА: Восстановление 1 «Последнего желания» за каждые 4 атаки по единственному врагу ---
	if attacker and attacker.is_ally and not target.is_ally and (dealt > 0.0 or original_amount > 0.0) and tag_override != "DoT" and tag_override != "True Damage":
		_check_joan_spirit_trace2_solo_hit(target, attacker, tag_override, was_alive)
			
	if dealt > 0.0:
		if attacker and attacker.is_ally:
			var lc_id: String = attacker.get_meta("light_cone_id", "")
			match lc_id:
				"warm_embraces":
					if is_ult:
						var enemy_count: int = get_living_enemies().size()
						if enemy_count <= 3:
							apply_def_reduction(target, "В тёплых объятиях", 0.15, 1)
				"echoes_of_the_past":
					if is_ult:
						if not has_meta("echoes_ult_triggered_this_action"):
							set_meta("echoes_ult_triggered_this_action", true)
							var heal_amt: float = attacker.stats.max_hp * 0.15
							heal_unit(attacker, heal_amt)
							attacker.add_speed_modifier(0.40, 0.0)
							attacker.set_meta("echoes_spd_buff_turns", 2)
							attacker.set_meta("echoes_spd_buff_skip_tick", true)
				"save_the_world_plan":
					if is_any_fua:
						var last_seq: int = int(attacker.get_meta("save_world_plan_last_fua_seq", -1))
						if last_seq != current_fua_sequence_id:
							attacker.set_meta("save_world_plan_last_fua_seq", current_fua_sequence_id)
							var cur_stacks: int = int(attacker.get_meta("save_world_plan_stacks", 0))
							var new_stacks: int = int(mini(cur_stacks + 1, 10))
							attacker.set_meta("save_world_plan_stacks", new_stacks)
							attacker.set_meta("save_world_plan_turns", 2)
							attacker.set_meta("save_world_plan_skip_tick", true)
							log_message("Конус спасения: %s получил стак Проработки плана (%d/10)." % [attacker.display_name, new_stacks])
				"edge_of_existence":
					if not has_meta("edge_existence_stack_credited"):
						set_meta("edge_existence_stack_credited", true)
						var cur_stacks: int = int(attacker.get_meta("edge_existence_stacks", 0))
						var new_stacks: int = int(mini(cur_stacks + 1, 6))
						attacker.set_meta("edge_existence_stacks", new_stacks)
						var diff: int = new_stacks - cur_stacks
						if diff > 0:
							attacker.stats.crit_rate += 0.03 * float(diff)
				"history_soaked_in_blood":
					if is_ult and tag_override != "blood_soaked_ult_bonus":
						var rec_dmg: float = float(attacker.get_meta("blood_soaked_recorded_dmg", 0.0))
						if rec_dmg > 0.0:
							var hit_targets: Array = attacker.get_meta("blood_soaked_hit_targets", [])
							if not hit_targets.has(target):
								hit_targets.append(target)
								attacker.set_meta("blood_soaked_hit_targets", hit_targets)
								attacker.set_meta("blood_soaked_ult_triggered", true)
								var living_enemies := get_living_enemies()
								var enemy_count: int = living_enemies.size()
								if not target in living_enemies and was_alive:
									enemy_count += 1
								var mult: float = 2.0 if enemy_count <= 1 else 1.3
								var extra_dmg: float = rec_dmg * mult
								log_message("🩸 Конус «История, вымоченная в крови»: Сверхспособность дополнительно наносит %d%% от накопленного урона (%d) по %s!" % [int(mult * 100.0), int(extra_dmg), target.display_name])
								var dmg_info := calc_dmg(attacker, target, 0.0, 0.0, false, 0.0, 0.0, true, false, "blood_soaked_ult_bonus", extra_dmg)
								deal_damage(target, dmg_info.damage, attacker, CombatConstants.Element.WIND, false, "blood_soaked_ult_bonus")
	
	if target.is_alive() and target.has_meta("rimes_isolation_source"):
		var rimes_ref: CombatUnit = target.get_meta("rimes_isolation_source")
		if rimes_ref.is_alive() and target.stats.hp / target.stats.max_hp < 0.15:
			RimesAbilities.execute_target(target, rimes_ref, self)
	
	if was_alive and not target.is_alive() and not target.is_ally:
		if get_antimatter_count() >= 3:
			if tag_override in ["rimes_execution", "lenskaya_am_execution"]:
				add_black_hole_absorption(2)
				log_message("🕳️ Чёрная дыра [3]: Союзник казнил врага (%s)! Чёрная дыра поглощает останки (+2 заряда, всего: %d)." % [target.display_name, get_black_hole_absorption()])
		if attacker and attacker.has_meta("set_silhouette_4") and tag_override == "rimes_execution":
			if attacker.has_meta("relic_silhouette_spd_turns") and int(attacker.get_meta("relic_silhouette_spd_turns", 0)) > 0:
				attacker.remove_speed_modifier(0.0, 20.0)
			attacker.add_speed_modifier(0.0, 20.0)
			attacker.set_meta("relic_silhouette_spd_turns", 2)
			attacker.set_meta("relic_silhouette_spd_skip_tick", true)
			
	if dealt > 0.0:
		if attacker and attacker.is_ally and is_any_fua:
			var last_credited: String = String(get_meta("lenskaya_fua_attacker_credited", ""))
			if last_credited != attacker.id:
				set_meta("lenskaya_fua_attacker_credited", attacker.id)
				if has_meta("lenskaya_fua_triggered_this_action"):
					remove_meta("lenskaya_fua_triggered_this_action")
				LenskayaAbilities.on_ally_fua(attacker, target, self)
				SanguiniaAbilities.add_waves_stacks(2, self)
			if candy_party_level == 3 and not target.is_ally:
				CandyPartyManager.on_fua_hit(self, attacker, target, dealt, element_override, tag_override)
			
		if attacker and attacker.is_ally and attacker.id != "lenskaya" and target.is_alive() and target.has_meta("lenskaya_bounty_turns") and int(target.get_meta("lenskaya_bounty_turns", 0)) > 0:
			if not has_meta("lenskaya_fua_triggered_this_action"):
				set_meta("lenskaya_fua_triggered_this_action", true)
				LenskayaAbilities.trigger_bounty_fua(target, is_any_fua, self)

		# Особый гость Сангинии
		var is_non_attack_dmg: bool = (tag_override in ["DoT", "Break", "SuperBreak", "Суперпробитие", "cant_kill_bonus_hit", "copied_e6", "debtor_proc", "mask_retaliation", "elysium_extra_dmg", "paws_backup_redirection"]) or has_meta("is_processing_dots")
		if attacker and attacker.is_ally and not target.is_ally and not has_meta("sanguinia_guest_credited_this_action") and not is_non_attack_dmg and not has_meta("is_sanguinia_guest_fua"):
			var is_sanguinia_fua: bool = (attacker.id == "sanguinia" and (tag_override == "Бонус-атака" or tag_override == "sanguinia_true_fua"))
			if not is_sanguinia_fua:
				set_meta("sanguinia_guest_credited_this_action", true)
				SanguiniaAbilities.on_ally_attack_action_performed(attacker, self, target)
	
	if attacker and attacker.has_meta("hope_beam_ult_buff"):
		attacker.remove_meta("hope_beam_ult_buff")
	
	if was_alive and not target.is_alive() and not target.is_ally:
		if battle_mode == "planar_detroit":
			for ally in allies:
				if ally.is_alive():
					ally.advance_action(25.0)
					ally.gain_energy(20.0)
			action_order_changed.emit()
			log_message("🏙 Аномалия «Другая сторона»: Враг повержен! Действие отряда продвинуто на 25%% и получено 20 ед. энергии.")
		
	if was_alive and not target.is_alive() and not target.is_ally:
		if target.has_meta("rimes_isolation_source"):
			var rimes_ref: CombatUnit = target.get_meta("rimes_isolation_source")
			RimesAbilities.remove_eternal_isolation(rimes_ref, target, self, true)
		if bool(target.get_meta("anomaly_beel_summon", false)):
			BeelzebubDevourerBoss.on_anomaly_summon_died(target, attacker, self)
		
	# === НАЙДИТЕ СЕКЦИЮ СМЕРТИ В deal_damage() И ВСТАВЬТЕ ЭТО ===
	if not target.is_alive() and not target.is_ally and not bool(target.get_meta("pending_phase_transition", false)):
		if can_unit_phase_transition(target):
			if _attack_action_depth > 0:
				target.stats.hp = 0.0
				target.set_meta("pending_phase_transition", true)
				if not target in _pending_phase_bosses:
					_pending_phase_bosses.append(target)
				unit_updated.emit(target)
				log_message("💀 %s повержен в фазе %d! Ожидание завершения атаки перед переходом..." % [target.display_name, int(target.get_meta("phase", 1))])
			else:
				_execute_boss_phase_transition(target)
				return 0.0
			
	if was_alive and not target.is_alive() and not target.is_ally and not can_unit_phase_transition(target) and not bool(target.get_meta("pending_phase_transition", false)):
		if JeffGreedBoss.is_gang_member(target):
			jeff_chorus_unit = null
		if target.id == "empyrean_spirit_dotseva" and int(target.get_meta("phase", 1)) == 1:
			phase = Phase.DEFEAT
			log_message("💀 Вы убили Дух Эмпирейцев • Доцеву в 1-й фазе! Бой моментально завершается поражением!")
			battle_ended.emit(false)
			return dealt
		if target.id == "dotseva_reflection":
			EmpyreanSpiritDotsevaBoss.on_reflection_defeated(self)
		if target.id == "rimes_final_boss":
			for e in enemies:
				if e.is_alive() and e.id == "void_paws":
					e.stats.hp = 0.0
					unit_updated.emit(e)
			log_message("👑 Раймс • Финальный босс повержен! Все Лапы Ничто растворились в небытии!")

		ArseniyAbilities.on_enemy_killed(attacker, target, self)

		if battle_mode == "level_14":
			for ally in allies:
				if ally.is_alive():
					gain_energy_with_err(ally, 10.0)
					heal_unit(ally, ally.stats.max_hp * 0.05)
			log_message("⚡ Аномалия уровня 14: Гибель врага восстановила отряду +10 энергии и 5% ХП!")

		if battle_mode == "level_20" and target.id == "void_soldier" and attacker != null and attacker.is_ally:
			gain_energy_with_err(attacker, 30.0)
			log_message("⚡ Аномалия уровня 20: Добивание Солдата Бездны восстановило +30 энергии %s!" % attacker.display_name)

		if target.id == "infected":
			add_console_vectors(4)
			log_message("⚡ Победа над %s: получено +4 Вектора Консоли!" % target.display_name)
			if was_hp_ratio < 0.30:
				log_message("💥 %s взрывается при гибели!" % target.display_name)
				var explode_dmg: float = target.stats.max_hp * 0.15
				var adjacents := get_adjacent_enemies(target)
				for adj in adjacents:
					if adj.is_alive():
						deal_damage(adj, explode_dmg, null, CombatConstants.Element.PHYSICAL, false, "Взрыв заразы")
		
		if target.id == "ortho_spore":
			var spore_toughness: float = 40.0 if battle_mode == "level_17" else 30.0
			for e in enemies:
				if e.is_alive() and e.id == "ortho_mutant":
					e.toughness = maxf(e.toughness - spore_toughness, 0.0)
					log_message("💥 Уничтожение Орто-споры травмирует Орто Мутанта (-%d стойкости)!" % int(spore_toughness))
					if e.toughness <= 0.0 and not e.statuses.toughness_broken:
						var break_attacker: CombatUnit = attacker if attacker != null else (allies[0] if not allies.is_empty() else null)
						if break_attacker:
							ToughnessSystem._trigger_break(break_attacker, e, self)
					unit_updated.emit(e)
			if battle_mode == "level_17":
				var sp_grants: int = int(get_meta("level17_sp_grants_cycle", 0))
				if sp_grants < 2:
					set_meta("level17_sp_grants_cycle", sp_grants + 1)
					gain_skill_point()
					log_message("⚡ Аномалия уровня 17: Уничтожение споры восстановило 1 ОН (%d/2 за цикл)!" % (sp_grants + 1))

		if target.id == "citadel_cleaner":
			CitadelCleaner.on_hacked_death_explode(target, self)
			if battle_mode == "level_21":
				for e in enemies:
					if e != null and e.is_alive() and e != target:
						deal_damage(e, e.stats.max_hp * 0.06, attacker, CombatConstants.Element.PHYSICAL, false, "Цепная детонация")
						e.toughness = maxf(0.0, e.toughness - 40.0)
						if e.toughness <= 0.0 and not e.statuses.toughness_broken:
							var brk_u: CombatUnit = attacker if attacker != null else (allies[0] if not allies.is_empty() else null)
							if brk_u:
								ToughnessSystem._trigger_break(brk_u, e, self)
						unit_updated.emit(e)
				log_message("💥 Аномалия 21 Уровня: «Цепная детонация» нанесла урон и сняла 40 стойкости врагам!")
			elif battle_mode == "level_30":
				for e in enemies:
					if e != null and e.is_alive() and e.id == "shoji_vz":
						apply_def_reduction(e, "Детонация Чистильщика (Ур. 30)", 0.15, 2)
						log_message("💥 Аномалия 30 Уровня: Детонация Чистильщика снизила защиту Сёдзи ВЗ на 15%% на 2 хода!")

		if target.id == "antimatter_slave":
			if battle_mode == "level_31":
				for e in enemies:
					if e != null and e.is_alive() and e.id == "insurgent":
						deal_damage(e, e.stats.max_hp * 0.15, attacker, CombatConstants.Element.QUANTUM, false, "Взрыв Раба")
						e.toughness = maxf(0.0, e.toughness - 40.0)
						if e.toughness <= 0.0 and not e.statuses.toughness_broken:
							var brk_u: CombatUnit = attacker if attacker != null else (allies[0] if not allies.is_empty() else null)
							if brk_u:
								ToughnessSystem._trigger_break(brk_u, e, self)
						unit_updated.emit(e)
				log_message("💥 Аномалия 31 Уровня: Гибель Раба Антиматерии наносит 15% урона и снимает 40 стойкости Восставшему!")
			elif battle_mode == "level_35":
				for e in enemies:
					if e != null and e.is_alive() and e.id == "kyle_rebel_leader":
						var cur_veil: int = int(e.get_meta("rebellion_veil_stacks", 0))
						if cur_veil > 0:
							cur_veil -= 1
							e.set_meta("rebellion_veil_stacks", cur_veil)
							e.set_meta("boss_dmg_reduction", float(cur_veil) * 0.15)
							log_message("🛡 Аномалия 35 Уровня: Гибель Раба Антиматерии развеяла 1 стак Завесы Кайла (осталось %d)!" % cur_veil)
						e.toughness = maxf(0.0, e.toughness - 60.0)
						if e.toughness <= 0.0 and not e.statuses.toughness_broken:
							var brk_u: CombatUnit = attacker if attacker != null else (allies[0] if not allies.is_empty() else null)
							if brk_u:
								ToughnessSystem._trigger_break(brk_u, e, self)
						unit_updated.emit(e)

		if target.id == "void_paws" and battle_mode == "level_40":
			for e in enemies:
				if e != null and e.is_alive() and e.id == "rimes_final_boss":
					deal_damage(e, 75000.0, attacker, CombatConstants.Element.QUANTUM, false, "Гибель Лапы Ничто")
					log_message("💥 Аномалия 40 Уровня: Уничтожение Лапы Ничто нанесло 75 000 чистого урона Раймсу!")
					unit_updated.emit(e)

		if attacker and attacker.get_meta("light_cone_id", "") == "forget_past_self" and not target.has_meta("forget_past_self_energy_credited"):
			target.set_meta("forget_past_self_energy_credited", true)
			gain_energy_with_err(attacker, 3.0)
		
		if attacker and attacker.id == "rimes" and not target.has_meta("rimes_stacks_credited"):
			target.set_meta("rimes_stacks_credited", true)
			RimesAbilities.increment_talent_stacks(attacker, self)
			if attacker.eidolon >= 2 and not attacker.has_meta("rimes_e2_triggered_this_action"):
				attacker.set_meta("rimes_e2_triggered_this_action", true)
				attacker.advance_action(100.0)
				action_order_changed.emit()
			
		_handle_enemy_death_reinforcement(target)
		TeamConfig.record_daily_quest_progress(DailyQuestManager.TASK_ENEMIES, 1)
	
	if was_alive and not target.is_alive() and target.id == "milena":
		for ally in allies:
			if ally.has_meta("milena_be_buff"):
				ally.remove_meta("milena_be_buff")
		
	if dealt > 0.0:
		# Аномалия 35 Уровня: 20% урона по Рабу антиматерии рикошетит в Вельзевул
		if battle_mode == "level_35" and target != null and target.id == "antimatter_slave" and not has_meta("level35_ricochet_active") and attacker != null and attacker.is_ally:
			set_meta("level35_ricochet_active", true)
			for e in enemies:
				if e != null and e.is_alive() and e.id == "velzebul_boss":
					deal_damage(e, dealt * 0.20, attacker, CombatConstants.Element.QUANTUM, false, "Рикошет")
					log_message("💥 Аномалия 35 Уровня: 20%% урона (%d) отрикошетило в Вельзевул!" % int(dealt * 0.20))
			remove_meta("level35_ricochet_active")

		# Аномалия 32 Уровня: DoT-урон по Рабу антиматерии срезает 20 стойкости
		if battle_mode == "level_32" and tag_override == "DoT" and target != null and target.is_alive() and target.id == "antimatter_slave":
			target.toughness = maxf(0.0, target.toughness - 20.0)
			log_message("💥 Аномалия 32 Уровня: DoT-урон снял 20 стойкости с %s!" % target.display_name)
			if target.toughness <= 0.0 and not target.statuses.toughness_broken:
				var brk_u: CombatUnit = attacker if attacker != null else (allies[0] if not allies.is_empty() else null)
				if brk_u != null:
					ToughnessSystem._trigger_break(brk_u, target, self)
			unit_updated.emit(target)

		var final_element = element_override
		if final_element == -1 and attacker != null:
			final_element = attacker.element
		elif final_element == -1:
			final_element = CombatConstants.Element.PHYSICAL
			
		if final_element == CombatConstants.Element.PHYSICAL and tag_override == "DoT":
			var break_name: String = target.statuses.break_status
			if break_name != "":
				if "Горение" in break_name:
					final_element = CombatConstants.Element.FIRE
				elif "Выветривание" in break_name:
					final_element = CombatConstants.Element.WIND
				elif "Шок" in break_name:
					final_element = CombatConstants.Element.LIGHTNING
				elif "Связывание" in break_name:
					final_element = CombatConstants.Element.QUANTUM
			if target.statuses.suppression_stacks > 0:
				final_element = CombatConstants.Element.ICE

		var color := _get_element_color(final_element)
		var final_tag := tag_override
		
		if final_tag == "Skill" or final_tag == "Basic" or final_tag == "Ultimate" or final_tag == "skill" or final_tag == "basic" or final_tag == "ultimate" or final_tag == "MemospriteTalent" or final_tag == "MemospriteSkill" or final_tag == "memosprite_skill":
			final_tag = ""
		elif final_tag == "lenskaya_true_fua" or final_tag == "sanguinia_true_fua" or final_tag == "musienko_true_damage" or final_tag == "True Damage":
			final_tag = "True Damage"
			color = Color(0.8, 0.95, 1.0) # Неоново-бело-голубой цвет Чистого урона!
		elif final_tag == "sky_guardian_pure_dmg" or final_tag == "ego_reality_proc" or final_tag == "elysium_e2_true_dmg" or final_tag == "moon_maiden" or final_tag == "olymp_zone_settlement":
			final_tag = "Чистый урон"
			color = Color(0.8, 0.95, 1.0)
		elif final_tag == "elysium_extra_dmg":
			final_tag = "Элизиум"
			color = _get_element_color(CombatConstants.Element.WIND)
		elif final_tag == "rimes_execution" or final_tag == "lenskaya_am_execution" or final_tag == "black_hole_execution":
			final_tag = "Казнь"
			color = Color(0.8, 0.95, 1.0)
		elif final_tag == "chorus_of_humanity":
			final_tag = "Хор Человечества"
			color = Color(0.95, 0.75, 0.8)
		elif final_tag == "moon_maiden_prayer":
			final_tag = "Молитва Девы луны"
			color = Color(0.70, 0.94, 1.0)
		elif final_tag == "beel_sacrifice":
			final_tag = "Жертвоприношение"
			color = Color(1.0, 0.25, 0.15)
		elif final_tag == "Binary" or final_tag == "binary" or final_tag == "lenskaya_am_e2_proc":
			final_tag = "Бинарный"
			
		if final_tag == "" and has_meta("current_damage_tag"):
			final_tag = get_meta("current_damage_tag", "")
		if final_tag == "" and is_crit:
			final_tag = "Крит. удар"
			

		check_arseniy_talent(target, attacker)

		var display_dmg: float = maxf(amount, dealt)
		combat_text_spawned.emit(target, str(int(display_dmg)), color, final_tag, is_crit)

		# Перехват атак союзников для Сицир (Зона, Стрельба по коленям, Энергия)
		if attacker != null and attacker.is_ally and target != null and tag_override != "harbingers_true_dmg":
			SicirAbilities.on_ally_attacked_enemy(attacker, target, self, tag_override)

	# Э2 Ленской (Явление антиматерии): дополнительный удар бинарным уроном (20% СА) по целям под «Разложением»
	if dealt > 0.0 and not target.is_ally and target.is_alive() and attacker and attacker.id == "lenskaya_antimatter" and attacker.eidolon >= 2:
		if target.has_meta("lenskaya_am_decomp_turns") and int(target.get_meta("lenskaya_am_decomp_turns", 0)) > 0:
			if tag_override != "lenskaya_am_e2_proc" and tag_override != "black_hole_execution" and tag_override != "lenskaya_am_execution":
				var e2_res := calc_dmg(attacker, target, 0.20, 0.0, false, 0.0, 0.0, false, true, "Binary")
				deal_damage(target, float(e2_res.get("damage", 0.0)), attacker, CombatConstants.Element.QUANTUM, bool(e2_res.get("crit", false)), "lenskaya_am_e2_proc")

	# «Печать Вельзевула»: При нанесении урона этому противнику Навыком Q, если макс. энергия > 240, восстанавливает 15 энергии и 5 Зеро (1 раз за действие)
	if dealt > 0.0 and not target.is_ally and attacker and attacker.is_ally:
		if int(target.get_meta("velzebul_seal_turns", 0)) > 0:
			if String(get_meta("current_attack_type", "")) == "skill_q" or tag_override == "Skill":
				if attacker.max_energy > 240.0 and not attacker.has_meta("velzebul_seal_proc_action"):
					attacker.set_meta("velzebul_seal_proc_action", true)
					gain_energy_with_err(attacker, 15.0)
					add_xaeroh(5)
					log_message("🩸 «Печать Вельзевула»: %s наносит урон Навыком Q -> +15 Энергии и +5 Зеро!" % attacker.display_name)

	# Световой конус «Я стану богом»: При нанесении урона владельцем накладывает статус «Поклонение» (-30% защиты на 1 ход)
	if dealt > 0.0 and not target.is_ally and attacker and attacker.is_ally:
		if attacker.get_meta("light_cone_id", "") == "i_will_become_god":
			target.set_meta("worship_turns", 1)
			apply_def_reduction(target, "Поклонение", 0.30, 1)
			log_message("👑 «Поклонение»: На %s наложен статус «Поклонение» (защита -30%% на 1 ход)." % target.display_name)
		
		# При нанесении урона союзником по противнику со статусом «Поклонение» восстанавливается 3 Зеро отряду
		if int(target.get_meta("worship_turns", 0)) > 0:
			if attacker.get_meta("worship_zero_action_id", -1) != current_attack_action_id:
				attacker.set_meta("worship_zero_action_id", current_attack_action_id)
				add_xaeroh(3)
				log_message("👑 «Поклонение»: %s наносит урон противнику под «Поклонением» -> +3 Зеро отряду!" % attacker.display_name)

	if attacker and attacker.is_ally and amount > 0.0:
		record_damage(attacker, amount)

	if target.id == "dasha" and target.get_meta("circle_dance", false):
		if target.stats.hp < target.stats.max_hp * 0.20:
			target.set_meta("circle_dance", false)

	if target.is_ally and target.stats.hp / target.stats.max_hp <= 0.30:
		var danill := get_danila_unit()
		if danill and danill.is_alive() and danill.eidolon >= 6:
			if int(danill.get_meta("e6_cooldown", 0)) == 0:
				var e6_val: float = danill.stats.def * 0.20 + 100.0
				apply_shield(target, e6_val, 1, "Е6 Данилла")
				danill.set_meta("e6_cooldown", 3)
				
	# Э4 Даши: Если ХП союзника упало ниже 20% — бесплатный Навык E (1 раз за бой)
	if dealt > 0.0 and target.is_ally and target.get_hp_ratio() < 0.20:
		var dasha_u := get_dasha_admin_unit()
		if dasha_u and dasha_u.is_alive() and dasha_u.eidolon >= 4 and not dasha_u.has_meta("dasha_e4_used"):
			dasha_u.set_meta("dasha_e4_used", true)
			log_message("🛡 Э4 Даши: Здоровье союзника упало ниже 20%! Экстренная активация Навыка E!")
			DashaAdminAbilities.execute_skill_e(dasha_u, self)

	if target.id == "danill" and dealt > 0.0:
		var stacks: int = int(target.get_meta("danill_talent_stacks", 0))
		if stacks < 3:
			target.set_meta("danill_talent_stacks", stacks + 1)

	if target.is_ally and dealt > 0.0:
		SaraAbilities.on_ally_damaged(target, dealt, self)

	if was_alive and not target.is_alive() and not target.is_ally:
		ArseniyAbilities.on_enemy_killed(attacker, target, self)
		var dotseva := get_dotseva_unit()
		if dotseva and dotseva.is_alive():
			add_calibration_stacks(dotseva, 3)
		
		var has_any_burn: bool = (target.statuses.break_status == "Горение" or (target.has_meta("shoji_burn_turns") and int(target.get_meta("shoji_burn_turns", 0)) > 0))
		if has_any_burn:
			var shoji := get_shoji_unit()
			if shoji and shoji.is_alive():
				gain_energy_with_err(shoji, 5.0)
		
		if attacker and attacker.is_ally and attacker.get_meta("light_cone_id", "") == "arrows":
			if not attacker.has_meta("arrows_buff_turns") or int(attacker.get_meta("arrows_buff_turns", 0)) <= 0:
				var spd_bonus: float = attacker.stats.spd * 0.18
				attacker.stats.spd += spd_bonus
				attacker.set_meta("arrows_spd_bonus", spd_bonus)
			attacker.set_meta("arrows_buff_turns", 2)
			
		if attacker and attacker.get_meta("light_cone_id", "") == "crimson_tears":
			if attacker.has_meta("crimson_tears_spd_turns") and int(attacker.get_meta("crimson_tears_spd_turns", 0)) > 0:
				var current_crimson_atk_boost: float = float(attacker.get_meta("crimson_tears_atk_pct", 0.0))
				if current_crimson_atk_boost < 0.40:
					var new_boost: float = current_crimson_atk_boost + 0.05
					attacker.set_meta("crimson_tears_atk_pct", new_boost)
					attacker.set_meta("lc_atk_pct_bonus", 0.45 + new_boost)
					unit_updated.emit(attacker)

	if was_alive and not target.is_alive() and target.is_ally:
		if target is Memosprite:
			MatveySkyGuardianAbilities.on_memosprite_died(target as Memosprite, self)
		MemospriteSystem.on_owner_died(target, self)
		if target.id == "marina_sky_guardian":
			target.set_meta("marina_sk_link_turns", 0)
			target.set_meta("marina_sk_link_crit_rate", 0.0)
			var linked_ally_ref: CombatUnit = target.get_meta("marina_sk_linked_ally", null)
			if linked_ally_ref != null:
				linked_ally_ref.remove_meta("marina_sk_linked_by")
			target.remove_meta("marina_sk_linked_ally")
		elif target.has_meta("marina_sk_linked_by"):
			var marina_unit: CombatUnit = target.get_meta("marina_sk_linked_by")
			if marina_unit != null:
				marina_unit.set_meta("marina_sk_link_turns", 0)
				marina_unit.set_meta("marina_sk_link_crit_rate", 0.0)
				marina_unit.remove_meta("marina_sk_linked_ally")
			target.remove_meta("marina_sk_linked_by")
		var danill := get_danila_unit()
		if danill and danill.is_alive():
			for ally in allies:
				if ally.is_alive():
					ally.set_meta("danill_trace3_def_buff", true)
			
	if was_alive and not target.is_alive() and target.is_ally:
		if target.id == "joan":
			JoanAbilities.trigger_death_trace(target, self)
		var rimes_ref := get_rimes_unit()
		if rimes_ref and rimes_ref.is_alive():
			var other_allies_alive := false
			for ally in allies:
				if ally.is_alive() and ally != rimes_ref:
					other_allies_alive = true
					break
			if not other_allies_alive and rimes_ref.has_meta("rimes_isolation_target"):
				var isolated_enemy: CombatUnit = rimes_ref.get_meta("rimes_isolation_target")
				RimesAbilities.remove_eternal_isolation(rimes_ref, isolated_enemy, self, false)

	if attacker and attacker.id == KaoriAbilities.ID and dealt > 0.0:
		if not attacker.get_meta("weakness_concentration", false):
			attacker.set_meta("weakness_concentration", true)
	
	if dealt > 0.0 and attacker and attacker.id == "musienko" and attacker.has_meta("musienko_annihilation_active") and not target.is_ally:
		var current_rec: float = float(target.get_meta("musienko_recorded_damage", 0.0))
		target.set_meta("musienko_recorded_damage", current_rec + dealt)
	
	if was_alive and not target.is_alive() and not target.is_ally:
		var musienko := get_musienko_unit()
		if musienko and musienko.is_alive():
			var heal_val := musienko.stats.max_hp * 0.20
			heal_unit(musienko, heal_val)
	
	# Проверка урона по Катарине (След 3)
	if target and target.id == "katarina" and dealt > 0.0:
		KatarinaAbilities.on_katarina_took_damage(target, self)

	# Срабатывание метки Навыка Q Катарины при атаках союзников
	if target and target.has_meta("katarina_q_ally_mark_turns") and int(target.get_meta("katarina_q_ally_mark_turns", 0)) > 0:
		if attacker != null and attacker.is_ally:
			attacker.set_meta("katarina_q_ally_atk_buff_turns", 2)
			attacker.set_meta("katarina_q_ally_atk_buff_skip_tick", true)
			log_message("⚔ Метка Навыка Q Катарины: %s получает +15%% СА на 2 хода!" % attacker.display_name)

	# Экстренное лечение Доцевой • Багровые слёзы (E1)
	var doceva_tears_u := get_dotseva_crimson_tears_unit()
	if doceva_tears_u:
		DotsevaCrimsonTearsAbilities.check_e1_emergency_heal(doceva_tears_u, self)

	# Проверка порогов ХП противника для Таланта Катарины («Сломленный дух»)
	if target and not target.is_ally:
		var new_hp_ratio: float = (target.stats.hp / target.stats.max_hp) if target.stats.max_hp > 0.0 else 0.0
		KatarinaAbilities.check_talent_thresholds(target, was_hp_ratio, new_hp_ratio, self, attacker)
		if target.id == "velzebul_boss":
			VelzebulBoss.check_self_damage_thresholds(target, was_hp_ratio, new_hp_ratio, self)
		if target.id == "citadel_cleaner" and (tag_override in ["DoT", "Binary"] or (attacker != null and attacker.has_meta("is_binary_attack"))):
			CitadelCleaner.trigger_sensor_overload(target, self)

	# Конус «История, вымоченная в крови»: запись полученного урона и стаки снижения урона
	_handle_history_soaked_in_blood_receive(target, dealt)

	# Конус «Почему ты вспомнила меня?»: запись исходящего урона и статус «Занять позицию»
	_handle_why_did_you_remember_me(attacker, target, original_amount, dealt, tag_override)

	unit_updated.emit(target)
	_check_battle_end()
	return dealt

func _handle_history_soaked_in_blood_receive(target_unit: CombatUnit, dealt_amt: float) -> void:
	if target_unit == null or dealt_amt <= 0.0:
		return
	if target_unit.get_meta("light_cone_id", "") != "history_soaked_in_blood":
		return

	var cur_rec: float = float(target_unit.get_meta("blood_soaked_recorded_dmg", 0.0)) + dealt_amt
	target_unit.set_meta("blood_soaked_recorded_dmg", cur_rec)
	var cur_stk: int = int(target_unit.get_meta("blood_soaked_dmg_red_stacks", 0))
	if cur_stk < 10:
		var new_stk: int = cur_stk + 1
		target_unit.set_meta("blood_soaked_dmg_red_stacks", new_stk)
		log_message("🩸 Конус «История, вымоченная в крови»: %s получил урон (%d). Всего записано: %d. Стаки снижения урона: %d/10 (-%d%%)." % [target_unit.display_name, int(dealt_amt), int(cur_rec), new_stk, new_stk * 3])

func start_attack_recording(attacker: CombatUnit) -> void:
	if attacker == null or attacker.get_meta("light_cone_id", "") != "why_did_you_remember_me":
		return
	var depth: int = int(attacker.get_meta("attack_rec_depth", 0))
	attacker.set_meta("attack_rec_depth", depth + 1)
	if depth == 0:
		attacker.set_meta("attack_rec_outgoing", 0.0)
		attacker.set_meta("attack_rec_dealt", 0.0)
		attacker.set_meta("attack_rec_targets", [])

func finish_attack_recording(attacker: CombatUnit) -> void:
	if attacker == null or attacker.get_meta("light_cone_id", "") != "why_did_you_remember_me":
		return
	var depth: int = int(attacker.get_meta("attack_rec_depth", 0))
	if depth <= 0:
		return
	depth -= 1
	attacker.set_meta("attack_rec_depth", depth)
	if depth > 0:
		return
	attacker.remove_meta("attack_rec_depth")

	var out_amt: float = float(attacker.get_meta("attack_rec_outgoing", 0.0))
	var dealt_amt: float = float(attacker.get_meta("attack_rec_dealt", 0.0))
	var hit_targets: Array = attacker.get_meta("attack_rec_targets", [])
	attacker.remove_meta("attack_rec_outgoing")
	attacker.remove_meta("attack_rec_dealt")
	attacker.remove_meta("attack_rec_targets")

	var is_in_murmur: bool = bool(attacker.get_meta("katarina_blood_murmur", false))
	var released := false

	# 1. Если был активен статус «Занять позицию» и в этой атаке нанесён урон (> 0)
	# ВАЖНО: Во время Сверхспособности Катарины (Журчание крови) статус не высвобождается посередине ударов серии
	if not is_in_murmur and dealt_amt > 0.0 and bool(attacker.get_meta("remember_me_in_position", false)):
		var recorded: float = float(attacker.get_meta("remember_me_recorded_outgoing", 0.0))
		var bonus_total: float = recorded * 0.20
		attacker.set_meta("remember_me_in_position", false)
		attacker.set_meta("remember_me_recorded_outgoing", 0.0)
		released = true
		unit_updated.emit(attacker)

		if bonus_total > 0.0 and not hit_targets.is_empty():
			var living_targets: Array[CombatUnit] = []
			for t in hit_targets:
				if t is CombatUnit and t.is_alive():
					living_targets.append(t)

			if living_targets.is_empty():
				for e in get_living_enemies():
					if e.is_alive():
						living_targets.append(e)

			if not living_targets.is_empty():
				var dmg_per_target: float = bonus_total / float(living_targets.size())
				log_message("🗡 Конус «Почему ты вспомнила меня?»: Статус «Занять позицию» высвобождает +20%% накопленного урона (%d всего, по %d на цель)!" % [int(bonus_total), int(dmg_per_target)])
				for lt in living_targets:
					deal_damage(lt, dmg_per_target, attacker, attacker.element, false, "why_did_you_remember_me_proc")
			else:
				log_message("🗡 Конус «Почему ты вспомнила меня?»: Статус «Занять позицию» сброшен, но поражённые цели уже повержены.")

	# 2. Если в конце атаки исходящий урон > нанесённого урона, записывается разница между исходящим и фактическим уроном
	# ВАЖНО: Если статус был только что высвобожден (released == true), то на этой же атаке повторная запись НЕ производится!
	if not released and out_amt > dealt_amt:
		var diff: float = out_amt - dealt_amt
		var cur_rec: float = float(attacker.get_meta("remember_me_recorded_outgoing", 0.0)) + diff
		attacker.set_meta("remember_me_recorded_outgoing", cur_rec)
		attacker.set_meta("remember_me_in_position", true)
		unit_updated.emit(attacker)
		log_message("🗡 Конус «Почему ты вспомнила меня?»: Исходящий урон (%d) > нанесённого (%d)! В статус «Занять позицию» добавлена разница %d (Всего записано: %d)." % [int(out_amt), int(dealt_amt), int(diff), int(cur_rec)])

func _handle_why_did_you_remember_me(atk_unit: CombatUnit, tgt_unit: CombatUnit, orig_amt: float, dealt_amt: float, tag: String) -> void:
	if atk_unit == null or tgt_unit == null or tgt_unit.is_ally or tag == "why_did_you_remember_me_proc":
		return
	if atk_unit.get_meta("light_cone_id", "") != "why_did_you_remember_me":
		return

	var auto_single_hit: bool = (int(atk_unit.get_meta("attack_rec_depth", 0)) == 0)
	if auto_single_hit:
		start_attack_recording(atk_unit)

	# Если враг погиб от удара (не заблокирован Сломленным духом и не упёрся в порог ХП),
	# то фактический урон считается полным (оверкилл не является заблокированным уроном)
	var effective_dealt := dealt_amt
	if not tgt_unit.is_alive() and not bool(tgt_unit.get_meta("katarina_broken_spirit", false)):
		effective_dealt = maxf(dealt_amt, orig_amt)

	var cur_out: float = float(atk_unit.get_meta("attack_rec_outgoing", 0.0)) + orig_amt
	var cur_dealt: float = float(atk_unit.get_meta("attack_rec_dealt", 0.0)) + effective_dealt
	atk_unit.set_meta("attack_rec_outgoing", cur_out)
	atk_unit.set_meta("attack_rec_dealt", cur_dealt)

	if dealt_amt > 0.0:
		var tgts: Array = atk_unit.get_meta("attack_rec_targets", [])
		if not tgts.has(tgt_unit):
			tgts.append(tgt_unit)
			atk_unit.set_meta("attack_rec_targets", tgts)

	if auto_single_hit:
		finish_attack_recording(atk_unit)
				
func heal_unit(target: CombatUnit, amount: float) -> float:
	if target != null and target.is_ally and amount > 0.0:
		TutorialEliteEnemy.on_ally_healed(target, self)
		if battle_mode == "level_73" and TutorialEliteEnemy.has_active_ally_zone(self):
			amount *= 1.25
	if target.has_meta("anomaly_heal_shield_mult"):
		amount *= float(target.get_meta("anomaly_heal_shield_mult", 1.0))
	elif is_anomaly_simulation_mode():
		var hs_mult: float = LevelManager.get_anomaly_cycle_heal_shield_mult(get_current_cycles())
		amount *= hs_mult

	# Партнёр по сцене: получаемое исцеление +15%
	if target.has_meta("stage_partner_turns") and int(target.get_meta("stage_partner_turns", 0)) > 0:
		amount *= 1.15
		
	if current_unit and current_unit.is_ally:
		if current_unit.get_meta("light_cone_id", "") == "multiplication":
			amount *= 1.25
			
		if current_unit.has_meta("medical_smell_healing_turns"):
			var smell_turns: int = int(current_unit.get_meta("medical_smell_healing_turns", 0))
			if smell_turns > 0:
				amount *= 1.24
		
		if current_unit.has_meta("relic_heal_bonus"):
			amount *= (1.0 + float(current_unit.get_meta("relic_heal_bonus", 0.0)))

		# Сет планарных украшений «Вечный Элизиум»:
		# Исходящее исцеление владельца и его духа памяти +12% (при СКОР >= 135) / +20% (при СКОР >= 180)
		var healer_unit: CombatUnit = current_unit
		var wearer: CombatUnit = (healer_unit as Memosprite).owner if (healer_unit is Memosprite and (healer_unit as Memosprite).owner != null) else healer_unit
		if wearer != null and wearer.id == "moon_maiden":
			var dyad_src := get_dyad_unit()
			if dyad_src != null:
				wearer = dyad_src
		if wearer != null and wearer.has_meta("has_set_eternal_elysium"):
			var spd_val: float = wearer.stats.get_effective_spd()
			var elysium_bonus: float = 0.0
			if spd_val >= 180.0:
				elysium_bonus = 0.20
			elif spd_val >= 135.0:
				elysium_bonus = 0.12
			if elysium_bonus > 0.0:
				amount *= (1.0 + elysium_bonus)

		if battle_mode == "planar_elysium_slums":
			amount *= 1.20
			
		# След 3 Джеффа: +20% исходящего лечения на 1 ход за FUA
		if current_unit.has_meta("jeff_trace3_heal_buff") and int(current_unit.get_meta("jeff_trace3_heal_turns", 0)) > 0:
			amount *= (1.0 + float(current_unit.get_meta("jeff_trace3_heal_buff", 0.0)))
			
		# Е2 Джеффа: +30% исходящего исцеления при 2 напарниках Небытия в пати
		if current_unit.id == "jeff" and current_unit.eidolon >= 2 and check_nihility_allies_e2():
			amount *= 1.30
	
	if target.id == "musienko" and target.has_meta("musienko_annihilation_active") and target.eidolon >= 2:
		var max_allowed: float = target.stats.max_hp * 0.60
		if target.stats.hp >= max_allowed:
			return 0.0
		amount = minf(amount, max_allowed - target.stats.hp)
		
	if target.id == "vika":
		var missing_hp_ratio := 1.0 - target.get_hp_ratio()
		var missing_10pct_blocks := floorf(missing_hp_ratio * 10.0)
		var heal_multiplier := 1.0 + (missing_10pct_blocks * 0.05)
		amount *= heal_multiplier
		
	# E4 Раймса • Восхождение: получаемое всеми союзниками исцеление повышается на 30%
	var rimes_e4_u := get_rimes_ascension_unit()
	if rimes_e4_u and rimes_e4_u.is_alive() and rimes_e4_u.eidolon >= 4 and target.is_ally:
		amount *= 1.30
	if target != null and target.is_ally:
		amount *= MatveyAdminAbilities.get_incoming_heal_multiplier(target, self)
		amount *= LenskayaAdminAbilities.get_incoming_heal_multiplier(target, self)
		amount *= RimesAdminAbilities.get_incoming_heal_multiplier(target, self)
		
	var healed: float = target.heal(amount)
	
	if healed > 0.0:
		if target != null and target.is_ally:
			MatveyAdminAbilities.on_ally_healed(target, healed, self)
		combat_text_spawned.emit(target, "+%d" % int(healed), Color(0.2, 0.85, 0.3), "", false)
		if battle_mode == "dungeon_slums_apt" and target.is_ally:
			trigger_dungeon_slums_hp_change(target)
		if battle_mode == "dungeon_dam" and target.is_ally:
			target.set_meta("dungeon_dam_heal_buff_turns", 2)
			target.set_meta("dungeon_dam_heal_skip_tick", true)
			log_message("🌊 Аномалия «Стремительный поток»: Исцеление увеличило урон %s на +20%% на 2 хода!" % target.display_name)
		if battle_mode == "level_27" and target.is_ally:
			apply_shield(target, healed * 0.15, 2, "Биохимический щит")
			log_message("🛡 Аномалия 27 Уровня: «Биохимический резонанс» — на %s наложен щит на %d ед.!" % [target.display_name, int(healed * 0.15)])
		
		# След 2 Раймса • Восхождение: 30% от восстановленного % ХП союзников конвертируется в Крещендо (до 12% на союзника)
		if target.is_ally and not (target is Memosprite):
			var rimes_t2_u := get_rimes_ascension_unit()
			if rimes_t2_u and rimes_t2_u.is_alive() and target.stats.max_hp > 0.0:
				var healed_pct := (healed / target.stats.max_hp) * 100.0
				var conv_gain := healed_pct * 0.30
				var already_conv := float(target.get_meta("rimes_heal_crescendo_gained", 0.0))
				var allowed := maxf(0.0, 12.0 - already_conv)
				var actual_add := minf(conv_gain, allowed)
				if actual_add > 0.0:
					target.set_meta("rimes_heal_crescendo_gained", already_conv + actual_add)
					RimesAscensionAbilities.add_crescendo(rimes_t2_u, actual_add, self)
		
		# Эйдолон 4 Диады: Когда союзник восстанавливает ХП, его скорость повышается на 30% на 2 хода
		DyadAbilities.on_ally_healed(target, self)
		
	unit_updated.emit(target)
	return healed
	
func gain_skill_point() -> void:
	if skill_points < CombatConstants.MAX_SKILL_POINTS:
		skill_points += 1
		skill_points_changed.emit(skill_points)

func gain_sp(amount: int = 1) -> void:
	skill_points = mini(CombatConstants.MAX_SKILL_POINTS, skill_points + amount)
	skill_points_changed.emit(skill_points)

func spend_sp(amount: int = 1) -> void:
	_spend_skill_points(amount)

func get_all_allies_and_memosprites(only_alive: bool = true) -> Array[CombatUnit]:
	var result: Array[CombatUnit] = []
	for a in allies:
		if a != null:
			if not only_alive or a.is_alive():
				result.append(a)
	for m in memosprites:
		if m != null:
			if not only_alive or m.is_alive():
				result.append(m)
	return result

func start_arya(duration: float) -> void:
	arya_active = true
	arya_remaining = duration
	arya_changed.emit(true, arya_remaining)

func _end_arya() -> void:
	arya_active = false
	arya_remaining = 0.0
	arya_changed.emit(false, 0.0)
	var sara := get_sara_unit()
	if sara:
		SaraAbilities.end_arya(sara, self)

func gain_energy_with_err(unit: CombatUnit, amount: float) -> void:
	if unit.id == "joan_spirit":
		return
	var err := 1.0
	if unit.get_meta("light_cone_id", "") == "medical_smell":
		err += 0.16
		
	if unit.get_meta("light_cone_id", "") == "corrupted_save" and int(unit.get_meta("immersion_turns", 0)) > 0:
		err += 0.12

	if unit.get_meta("light_cone_id", "") == "server_crash_moment" and int(unit.get_meta("refactoring_turns", 0)) > 0:
		err += 0.15

	if unit.get_meta("light_cone_id", "") == "behind_the_curtains" and int(unit.get_meta("btc_err_turns", 0)) > 0:
		err += 0.10

	if unit.get_meta("light_cone_id", "") == "she_who_loves_love" and unit.get_effective_be() >= 2.40:
		err += 0.10

	if unit.has_meta("relic_err_bonus"):
		err += float(unit.get_meta("relic_err_bonus", 0.0))

	# След 3 и Э2 Сары • Предвестницы войны
	if unit.id == "sara_harbinger":
		if unit.eidolon >= 2:
			err += 0.20
		else:
			var total_enemy_debuffs: int = 0
			for e in enemies:
				if e != null and e.is_alive():
					total_enemy_debuffs += get_unit_debuff_count(e)
			var sara_err: float = minf(floorf(float(total_enemy_debuffs) / 5.0) * 0.02, 0.20)
			err += sara_err

	if unit.id == "dotseva_sky_guardian":
		err += DotsevaSkyGuardianAbilities.get_talent_err_bonus(unit)
		
	# ИСПРАВЛЕНО: Конус «Коснись...» дает пати +2% ВЭ за каждый стак «Общего долга» владельца на поле
	var total_debt_err_bonus := 0.0
	for ally in allies:
		if ally.is_alive() and ally.get_meta("light_cone_id", "") == "touch_waking_world":
			var stacks := int(ally.get_meta("mutual_debt_stacks", 0))
			total_debt_err_bonus += float(stacks) * 0.02
			
	unit.gain_energy(amount * (err + total_debt_err_bonus))
	MemospriteSystem.on_ally_energy_gained(unit, amount, self)
	
# === ПОЛНОСТЬЮ ЗАМЕНИТЕ МЕТОД _end_turn() В BATTLE_MANAGER.GD ===
func _end_turn(unit: CombatUnit) -> void:
	action_hit_enemies.clear()
	if unit != null and unit.has_meta("velzebul_seal_proc_action"):
		unit.remove_meta("velzebul_seal_proc_action")
	set_meta("joan_wish_granted_this_turn", false)
	if has_meta("arseniy_talent_credited_this_action"):
		remove_meta("arseniy_talent_credited_this_action")
	ArseniyAbilities.tick_turn_end(unit, self)
	if unit != null and unit.is_ally:
		MatveyAdminAbilities.on_ally_turn_end(unit, self)
		LenskayaAdminAbilities.on_ally_turn_end(unit, self)
	if unit != null:
		RimesAdminAbilities.on_unit_turn_end(unit, self)
	if unit != null:
		if unit.has_meta("sanguinia_extra_turn_after_current"):
			unit.remove_meta("sanguinia_extra_turn_after_current")
		else:
			SanguiniaAbilities.check_reset_waves_stacks(unit, self)
		if unit.has_meta("sanguinia_prep_ignore_def_attack"):
			unit.remove_meta("sanguinia_prep_ignore_def_attack")
	check_sanguinia_pending_forced_skill()
	unit.reset_action_value()
	if unit != null and unit.has_meta("beel_post_turn_delay_pct"):
		var b_delay: float = float(unit.get_meta("beel_post_turn_delay_pct", 0.0))
		unit.remove_meta("beel_post_turn_delay_pct")
		if b_delay > 0.0:
			unit.delay_action(b_delay)
			action_order_changed.emit()
	if unit != null and unit.is_ally:
		if int(unit.get_meta("beel_curse_e_turns", 0)) > 0:
			var rem_c: int = int(unit.get_meta("beel_curse_e_turns", 0)) - 1
			unit.set_meta("beel_curse_e_turns", rem_c)
			if rem_c <= 0:
				unit.remove_meta("beel_curse_e_unremovable")
			unit_updated.emit(unit)
		if int(unit.get_meta("tutorial_fail_mark_turns", 0)) > 0:
			unit.set_meta("tutorial_fail_mark_turns", int(unit.get_meta("tutorial_fail_mark_turns", 0)) - 1)
			unit_updated.emit(unit)
		JeffGreedBoss.tick_ally_turn_end(unit, self)
		if int(unit.get_meta("corrupted_slow_turns", 0)) > 0:
			var cs_rem: int = int(unit.get_meta("corrupted_slow_turns", 0)) - 1
			if cs_rem <= 0:
				unit.remove_meta("corrupted_slow_turns")
				if bool(unit.get_meta("corrupted_slow_active", false)):
					unit.remove_speed_modifier(-0.15, 0.0)
					unit.remove_meta("corrupted_slow_active")
					action_order_changed.emit()
			else:
				unit.set_meta("corrupted_slow_turns", cs_rem)
			unit_updated.emit(unit)
	if unit != null and (unit is Memosprite or bool(unit.get_meta("is_memosprite", false))):
		if moon_prayer_unlocked:
			add_moon_prayer_charge(1, "Действие Духа Памяти")
		if battle_mode == "level_76":
			var l76_s: int = mini(5, int(get_meta("l76_memo_dmg_stacks", 0)) + 1)
			set_meta("l76_memo_dmg_stacks", l76_s)
			for a76 in get_all_allies_and_memosprites(true):
				if a76 != null and a76.is_alive():
					heal_unit(a76, a76.stats.max_hp * 0.06)
			log_message("⚡ Аномалия 76 Уровня: Действие Духа Памяти усиливает урон команды (+%d%%) и исцеляет 6%% макс. ХП!" % (l76_s * 8))
		elif battle_mode == "level_77":
			var l77_c: int = int(get_meta("l77_memo_action_cnt", 0)) + 1
			if l77_c >= 3:
				set_meta("l77_memo_action_cnt", 0)
				gain_skill_point()
				var ms_own: CombatUnit = (unit as Memosprite).owner if (unit is Memosprite) else null
				if ms_own != null and ms_own.is_alive():
					ms_own.advance_action(20.0)
					action_order_changed.emit()
				log_message("⚡ Аномалия 77 Уровня: 3-е действие Духа Памяти даёт +1 ОН и продвигает владельца на 20%!")
			else:
				set_meta("l77_memo_action_cnt", l77_c)
	if unit != null and unit.has_meta("jeff_ld_self_advance_40_pending"):
		unit.remove_meta("jeff_ld_self_advance_40_pending")
		unit.advance_action(40.0)
		action_order_changed.emit()
	if unit != null and unit.has_meta("satomi_advance_100_pending"):
		unit.remove_meta("satomi_advance_100_pending")
		unit.action_value = 0.0
		action_order_changed.emit()
	if unit != null and unit.has_meta("satomi_extra_turn_pending"):
		unit.remove_meta("satomi_extra_turn_pending")
		unit.action_value = 0.0
		unit.set_meta("is_extra_turn", true)
		log_message("🌌⚡ Сатоми активирует дополнительный ход «Выброса антиматерии»!")
		action_order_changed.emit()
	if unit != null and unit.has_meta("kiki_extra_turn_pending"):
		unit.remove_meta("kiki_extra_turn_pending")
		unit.action_value = 0.0
		unit.set_meta("is_extra_turn", true)
		log_message("⚡ Эйдолон 2: Кики активирует дополнительный ход!")
		action_order_changed.emit()
	if unit != null and unit.has_meta("pure_fiction_surge_advance_pending"):
		unit.remove_meta("pure_fiction_surge_advance_pending")
		unit.action_value = 0.0 
	
	# Сброс накопительной суммы конвертации исцеления Следа 2 Раймса после действия любого существа
	for ally in allies:
		if ally != null and ally.has_meta("rimes_heal_crescendo_gained"):
			ally.set_meta("rimes_heal_crescendo_gained", 0.0)

	if unit is Memosprite and (unit as Memosprite).definition != null and (unit as Memosprite).definition.id == "antimatter_paws":
		unit.set_meta("paws_trace3_stacks", 0)

	if unit.id == "rimes_ascension":
		if unit.get_meta("rimes_rupture_skip_tick", false):
			unit.set_meta("rimes_rupture_skip_tick", false)
		else:
			var r_turns := int(unit.get_meta("rupture_zone_turns", 0))
			if r_turns > 0:
				r_turns -= 1
				unit.set_meta("rupture_zone_turns", r_turns)
				unit.set_meta("rimes_rupture_zone_turns", r_turns)
				if r_turns == 0:
					log_message("🔮 Зона «Разрыв» Раймса завершилась!")
					unit_updated.emit(unit)

		if unit.get_meta("rimes_talent_skip_tick", false):
			unit.set_meta("rimes_talent_skip_tick", false)
		else:
			var t_turns := int(unit.get_meta("talent_dmg_turns", 0))
			if t_turns > 0:
				t_turns -= 1
				unit.set_meta("talent_dmg_turns", t_turns)
				if t_turns == 0:
					unit.set_meta("talent_dmg_stacks", 0)
					log_message("✨ Талант Раймса: Бонус урона завершился.")

	if unit.is_ally:
		ally_turn_counter += 1
		if chorus_unlocked and ally_turn_counter % 12 == 0:
			add_chorus_charge("12 ходов отряда")
		DotsevaSkyGuardianAbilities.on_ally_action_executed(unit, self)
	
	# Проверяем, ходит ли Раймс в активной Дуэли 1 на 1
	var is_rimes_duel: bool = (unit.id == "rimes" and has_meta("rimes_duel_active") and bool(get_meta("rimes_duel_active")))
	
	# Если Раймс в Дуэли — мы пропускаем только списание длительности его баффов, щитов и меток
	if is_rimes_duel:
		log_message("🛡 Вечная Изоляция (Дуэль): Длительность баффов %s заморожена!" % unit.display_name)
		# Очищаем временные транзакции Ленской
		if has_meta("lenskaya_fua_triggered_this_action"):
			remove_meta("lenskaya_fua_triggered_this_action")
		if has_meta("lenskaya_fua_attacker_credited"):
			remove_meta("lenskaya_fua_attacker_credited")
	else:
		# Очистка разового флага FUA Зеркальной иллюзии
		if has_meta("mirror_illusion_credited_this_fua"):
			remove_meta("mirror_illusion_credited_this_fua")
		if has_meta("flow_of_blood_credited_this_fua"):
			remove_meta("flow_of_blood_credited_this_fua")
		if has_meta("sql_injection_pending_clear_unit"):
			var sql_u: CombatUnit = get_meta("sql_injection_pending_clear_unit")
			if sql_u != null:
				sql_u.remove_meta("sql_injection_turns")
				sql_u.remove_meta("sql_injection_skip_tick")
				unit_updated.emit(sql_u)
			remove_meta("sql_injection_pending_clear_unit")
			
		# Списание бонуса Палящего взора после использования Навыка Е
		if String(get_meta("current_attack_type", "")) == "skill_e" and unit.has_meta("scorching_gaze_next_e_buff"):
			unit.remove_meta("scorching_gaze_next_e_buff")

		# Списание аномалий подземелий
		if unit.has_meta("dungeon_slums_turns") and int(unit.get_meta("dungeon_slums_turns", 0)) > 0:
			if unit.get_meta("dungeon_slums_skip_tick", false):
				unit.set_meta("dungeon_slums_skip_tick", false)
			else:
				var ds_t := int(unit.get_meta("dungeon_slums_turns", 0)) - 1
				unit.set_meta("dungeon_slums_turns", ds_t)
				if ds_t == 0:
					var stks := int(unit.get_meta("dungeon_slums_stacks", 0))
					unit.stats.crit_rate -= float(stks) * 0.15
					unit.remove_meta("dungeon_slums_stacks")
					unit.remove_meta("dungeon_slums_turns")
					log_message("🏚 Аномалия «Принятие Греха» на %s завершилась." % unit.display_name)

		if unit.has_meta("dungeon_kitchens_atk_turns") and int(unit.get_meta("dungeon_kitchens_atk_turns", 0)) > 0:
			if unit.get_meta("dungeon_kitchens_atk_skip_tick", false):
				unit.set_meta("dungeon_kitchens_atk_skip_tick", false)
			else:
				var dk_t := int(unit.get_meta("dungeon_kitchens_atk_turns", 0)) - 1
				unit.set_meta("dungeon_kitchens_atk_turns", dk_t)
				if dk_t == 0:
					unit.remove_meta("dungeon_kitchens_atk_turns")

		if unit.has_meta("dungeon_dam_heal_buff_turns") and int(unit.get_meta("dungeon_dam_heal_buff_turns", 0)) > 0:
			if unit.get_meta("dungeon_dam_heal_skip_tick", false):
				unit.set_meta("dungeon_dam_heal_skip_tick", false)
			else:
				var dd_t := int(unit.get_meta("dungeon_dam_heal_buff_turns", 0)) - 1
				unit.set_meta("dungeon_dam_heal_buff_turns", dd_t)
				if dd_t == 0:
					unit.remove_meta("dungeon_dam_heal_buff_turns")

		# Списание «Партнёра по сцене»
		if unit.has_meta("stage_partner_turns") and int(unit.get_meta("stage_partner_turns", 0)) > 0:
			if unit.get_meta("stage_partner_skip_tick", false):
				unit.set_meta("stage_partner_skip_tick", false)
			else:
				var sp_turns := int(unit.get_meta("stage_partner_turns", 0)) - 1
				unit.set_meta("stage_partner_turns", sp_turns)
				if sp_turns == 0:
					log_message("Статус «Партнёр по сцене» на %s завершился." % unit.display_name)
					
		# Списание «Пылающего солнца»
		if unit.has_meta("blazing_sun_turns") and int(unit.get_meta("blazing_sun_turns", 0)) > 0:
			if unit.get_meta("blazing_sun_skip_tick", false):
				unit.set_meta("blazing_sun_skip_tick", false)
			else:
				var bs_turns := int(unit.get_meta("blazing_sun_turns", 0)) - 1
				unit.set_meta("blazing_sun_turns", bs_turns)
				if bs_turns == 0:
					log_message("Статус «Пылающее солнце» на %s угас." % unit.display_name)

		# Списание «Погружения» (Конус «Повреждённое сохранение»)
		if unit.has_meta("immersion_turns") and int(unit.get_meta("immersion_turns", 0)) > 0:
			if unit.get_meta("immersion_skip_tick", false):
				unit.set_meta("immersion_skip_tick", false)
			else:
				var im_turns := int(unit.get_meta("immersion_turns", 0)) - 1
				unit.set_meta("immersion_turns", im_turns)
				if im_turns == 0:
					log_message("Статус «Погружение» на %s завершился." % unit.display_name)

		# Списание «Рефакторинга» (Конус «Момент, когда падают сервера»)
		if unit.has_meta("refactoring_turns") and int(unit.get_meta("refactoring_turns", 0)) > 0:
			if unit.get_meta("refactoring_skip_tick", false):
				unit.set_meta("refactoring_skip_tick", false)
			else:
				var rf_turns := int(unit.get_meta("refactoring_turns", 0)) - 1
				unit.set_meta("refactoring_turns", rf_turns)
				if rf_turns == 0:
					log_message("Статус «Рефакторинг» на %s завершился." % unit.display_name)

		# Списание бонусов конуса «Выход из-за кулис»
		if unit.has_meta("btc_err_turns") and int(unit.get_meta("btc_err_turns", 0)) > 0:
			if unit.get_meta("btc_err_skip_tick", false):
				unit.set_meta("btc_err_skip_tick", false)
			else:
				var btc_err_t := int(unit.get_meta("btc_err_turns", 0)) - 1
				unit.set_meta("btc_err_turns", btc_err_t)
				if btc_err_t == 0:
					unit.remove_meta("btc_err_turns")
					log_message("🎭 Бафф ВЭ от «Выход из-за кулис» на %s завершился." % unit.display_name)

		if unit.has_meta("btc_atk_buff_turns") and int(unit.get_meta("btc_atk_buff_turns", 0)) > 0:
			var btc_atk_t := int(unit.get_meta("btc_atk_buff_turns", 0)) - 1
			unit.set_meta("btc_atk_buff_turns", btc_atk_t)
			if btc_atk_t == 0:
				unit.remove_meta("btc_atk_buff_turns")
				log_message("🎭 Бафф СА от «Выход из-за кулис» на %s завершился." % unit.display_name)

		# Списание «Ужина в одного» (бафф ЭП)
		if unit.has_meta("solo_dinner_be_turns") and int(unit.get_meta("solo_dinner_be_turns", 0)) > 0:
			if unit.get_meta("solo_dinner_be_skip_tick", false):
				unit.set_meta("solo_dinner_be_skip_tick", false)
			else:
				var sd_turns := int(unit.get_meta("solo_dinner_be_turns", 0)) - 1
				unit.set_meta("solo_dinner_be_turns", sd_turns)
				if sd_turns <= 0:
					unit.remove_meta("solo_dinner_be_turns")
					unit.remove_meta("solo_dinner_be_buff")
					log_message("Световой конус «Ужин в одного»: Бафф ЭП на %s завершился." % unit.display_name)
		if unit.has_meta("wdg_be_buff_turns") and int(unit.get_meta("wdg_be_buff_turns", 0)) > 0:
			if bool(unit.get_meta("wdg_be_skip_tick", false)):
				unit.set_meta("wdg_be_skip_tick", false)
			else:
				var wdg_turns := int(unit.get_meta("wdg_be_buff_turns", 0)) - 1
				unit.set_meta("wdg_be_buff_turns", wdg_turns)
				if wdg_turns <= 0:
					unit.remove_meta("wdg_be_buff_turns")
					log_message("⚔ Световой конус «Собрание уничтожителей мира»: Бафф ЭП на %s завершился." % unit.display_name)

		# Списание «Беспечные деньки» (скорость владельца)
		if unit.has_meta("carefree_days_spd_turns") and int(unit.get_meta("carefree_days_spd_turns", 0)) > 0:
			if unit.get_meta("carefree_days_spd_skip_tick", false):
				unit.set_meta("carefree_days_spd_skip_tick", false)
			else:
				var cd_spd_turns := int(unit.get_meta("carefree_days_spd_turns", 0)) - 1
				unit.set_meta("carefree_days_spd_turns", cd_spd_turns)
				if cd_spd_turns <= 0:
					unit.remove_meta("carefree_days_spd_turns")
					unit.remove_speed_modifier(0.18, 0.0)
					action_order_changed.emit()
					log_message("Световой конус «Беспечные деньки»: Бонус к скорости %s завершился." % unit.display_name)

		# Списание «Беспечные деньки» (командный бафф СА)
		if unit.has_meta("carefree_days_team_atk_turns") and int(unit.get_meta("carefree_days_team_atk_turns", 0)) > 0:
			if unit.get_meta("carefree_days_team_atk_skip_tick", false):
				unit.set_meta("carefree_days_team_atk_skip_tick", false)
			else:
				var cd_atk_turns := int(unit.get_meta("carefree_days_team_atk_turns", 0)) - 1
				unit.set_meta("carefree_days_team_atk_turns", cd_atk_turns)
				if cd_atk_turns <= 0:
					unit.remove_meta("carefree_days_team_atk_turns")
					unit.remove_meta("carefree_days_team_atk_buff")
					log_message("Световой конус «Беспечные деньки»: Бонус к СА на %s завершился." % unit.display_name)

		# Списание баффов и дебаффов Наамы • Пожирательницы света строго В КОНЦЕ хода цели
		NaamaLightDevourerAbilities.tick_unit_turn_end(unit, self)
		DanilLightDevourerAbilities.tick_unit_turn_end(unit, self)
		if int(unit.get_meta("sepsis_cooldown_turns", 0)) > 0:
			if bool(unit.get_meta("sepsis_cd_skip_tick", false)):
				unit.set_meta("sepsis_cd_skip_tick", false)
			else:
				var scd := int(unit.get_meta("sepsis_cooldown_turns", 0)) - 1
				unit.set_meta("sepsis_cooldown_turns", scd)
				if scd <= 0:
					unit.remove_meta("sepsis_cooldown_turns")
					
		# Обычное уменьшение длительности дебаффов и баффов для всех остальных случаев
		if unit.has_meta("def_reductions"):
			var reductions: Dictionary = unit.get_meta("def_reductions")
			var to_remove := []
			for src in reductions:
				# ИСПРАВЛЕНО: Срез защиты от сета Симбиоза (4 части) НЕ сгорает на концах ходов!
				# Он висит вечно и сбрасывается только в момент физического восстановления уязвимости (toughness restored)
				if src == "Жертва долгого симбиоза (4ч)":
					continue
					
				var data: Dictionary = reductions[src]
				var turns: int = int(data.get("turns", 0)) - 1
				data["turns"] = turns
				if turns <= 0:
					to_remove.append(src)
					log_message("Срез защиты от %s на %s завершился." % [src, unit.display_name])
			for src in to_remove:
				reductions.erase(src)
			recalculate_target_def(unit)
		
		# Списание статуса «Троян»
		if unit.has_meta("trojan_turns") and int(unit.get_meta("trojan_turns", 0)) > 0:
			var tr_turns := int(unit.get_meta("trojan_turns", 0)) - 1
			unit.set_meta("trojan_turns", tr_turns)
			if tr_turns == 0:
				log_message("Статус «Троян» на %s завершился." % unit.display_name)

		# Списание «Задержки пакетов»
		if unit.has_meta("packet_delay_turns") and int(unit.get_meta("packet_delay_turns", 0)) > 0:
			var pd_turns := int(unit.get_meta("packet_delay_turns", 0)) - 1
			unit.set_meta("packet_delay_turns", pd_turns)
			if pd_turns == 0:
				unit.remove_speed_modifier(-0.15, 0.0)
				unit.recalculate_action_value()
				action_order_changed.emit()
				log_message("Статус «Задержка пакетов» на %s завершился." % unit.display_name)

		# Списание «Взлома файрвола»
		if unit.has_meta("server_virus_breached_turns") and int(unit.get_meta("server_virus_breached_turns", 0)) > 0:
			var sv_turns := int(unit.get_meta("server_virus_breached_turns", 0)) - 1
			unit.set_meta("server_virus_breached_turns", sv_turns)
			if sv_turns == 0:
				log_message("Статус «Взлом файрвола» на %s завершился." % unit.display_name)
		
		if unit.id == "dasha_admin":
			if unit.has_meta("dasha_tech_reduce_turns") and int(unit.get_meta("dasha_tech_reduce_turns", 0)) > 0:
				if unit.get_meta("dasha_tech_reduce_skip_tick", false):
					unit.set_meta("dasha_tech_reduce_skip_tick", false)
				else:
					var t := int(unit.get_meta("dasha_tech_reduce_turns", 0)) - 1
					unit.set_meta("dasha_tech_reduce_turns", t)
					
		if unit.has_meta("dasha_ult_binary_turns") and int(unit.get_meta("dasha_ult_binary_turns", 0)) > 0:
			if unit.get_meta("dasha_ult_binary_skip_tick", false):
				unit.set_meta("dasha_ult_binary_skip_tick", false)
			else:
				var t := int(unit.get_meta("dasha_ult_binary_turns", 0)) - 1
				unit.set_meta("dasha_ult_binary_turns", t)
				
		if unit.has_meta("dasha_e6_binary_turns") and int(unit.get_meta("dasha_e6_binary_turns", 0)) > 0:
			if unit.get_meta("dasha_e6_binary_skip_tick", false):
				unit.set_meta("dasha_e6_binary_skip_tick", false)
			else:
				var t := int(unit.get_meta("dasha_e6_binary_turns", 0)) - 1
				unit.set_meta("dasha_e6_binary_turns", t)

		# Списание баффов Доцевой • Хранителя небес
		if unit.has_meta("dotseva_q_dmg_buff_turns") and int(unit.get_meta("dotseva_q_dmg_buff_turns", 0)) > 0:
			if unit.get_meta("dotseva_q_dmg_buff_skip_tick", false):
				unit.set_meta("dotseva_q_dmg_buff_skip_tick", false)
			else:
				var t := int(unit.get_meta("dotseva_q_dmg_buff_turns", 0)) - 1
				unit.set_meta("dotseva_q_dmg_buff_turns", t)
				if t <= 0:
					if unit.has_meta("dotseva_q_dmg_buff_applied"):
						unit.stats.damage_bonus = maxf(0.0, unit.stats.damage_bonus - 0.50)
						unit.remove_meta("dotseva_q_dmg_buff_applied")
					elif not (unit is Memosprite):
						unit.stats.damage_bonus = maxf(0.0, unit.stats.damage_bonus - 0.50)
					unit.remove_meta("dotseva_q_dmg_buff_turns")
					unit_updated.emit(unit)

		if unit.has_meta("dotseva_fallen_star_turns") and int(unit.get_meta("dotseva_fallen_star_turns", 0)) > 0:
			if unit.get_meta("dotseva_fallen_star_skip_tick", false):
				unit.set_meta("dotseva_fallen_star_skip_tick", false)
			else:
				var t := int(unit.get_meta("dotseva_fallen_star_turns", 0)) - 1
				unit.set_meta("dotseva_fallen_star_turns", t)
				if t <= 0:
					DotsevaSkyGuardianAbilities.remove_fallen_star(unit, self)

		if unit.has_meta("dotseva_tech_dmg_buff_turns") and int(unit.get_meta("dotseva_tech_dmg_buff_turns", 0)) > 0:
			if unit.get_meta("dotseva_tech_dmg_buff_skip_tick", false):
				unit.set_meta("dotseva_tech_dmg_buff_skip_tick", false)
			else:
				var t := int(unit.get_meta("dotseva_tech_dmg_buff_turns", 0)) - 1
				unit.set_meta("dotseva_tech_dmg_buff_turns", t)
				if t <= 0:
					unit.stats.damage_bonus = maxf(0.0, unit.stats.damage_bonus - 0.15)
					unit.remove_meta("dotseva_tech_dmg_buff_turns")
					unit_updated.emit(unit)
				
		# Списание игнорирования защиты сета «След из повреждённых строк» (3 хода)
		if unit.has_meta("damaged_strings_def_ignore_turns") and int(unit.get_meta("damaged_strings_def_ignore_turns", 0)) > 0:
			if unit.get_meta("damaged_strings_skip_tick", false):
				unit.set_meta("damaged_strings_skip_tick", false)
			else:
				var t := int(unit.get_meta("damaged_strings_def_ignore_turns", 0)) - 1
				unit.set_meta("damaged_strings_def_ignore_turns", t)

		# Списание бонуса скорости сета «Сервер в глубинах реальности» (2 хода)
		if unit.has_meta("server_depths_spd_turns") and int(unit.get_meta("server_depths_spd_turns", 0)) > 0:
			if unit.get_meta("server_depths_spd_skip_tick", false):
				unit.set_meta("server_depths_spd_skip_tick", false)
			else:
				var s_t := int(unit.get_meta("server_depths_spd_turns", 0)) - 1
				unit.set_meta("server_depths_spd_turns", s_t)
				if s_t == 0:
					unit.remove_speed_modifier(0.12, 0.0)
					unit.recalculate_action_value()
					log_message("Сет Сервер в глубинах реальности: бонус скорости на %s завершился." % unit.display_name)
					action_order_changed.emit()

		# Списание бонуса КУ сета «Защитница цветущей земли» (2 хода)
		if unit.has_meta("bloom_defender_crit_turns") and int(unit.get_meta("bloom_defender_crit_turns", 0)) > 0:
			if unit.get_meta("bloom_defender_crit_skip_tick", false):
				unit.set_meta("bloom_defender_crit_skip_tick", false)
			else:
				var b_t := int(unit.get_meta("bloom_defender_crit_turns", 0)) - 1
				unit.set_meta("bloom_defender_crit_turns", b_t)
				if b_t == 0:
					unit.stats.crit_dmg -= 0.30
					log_message("🌸 Сет Защитница цветущей земли: бонус Крит. урона на %s завершился." % unit.display_name)

		# Списание дебаффа «Подавление» Кайла (2 хода)
		if unit.has_meta("kyle_suppression_turns") and int(unit.get_meta("kyle_suppression_turns", 0)) > 0:
			var ks_t := int(unit.get_meta("kyle_suppression_turns", 0)) - 1
			unit.set_meta("kyle_suppression_turns", ks_t)
			if ks_t == 0:
				unit.remove_speed_modifier(-0.15, 0.0)
				log_message("🌀 Подавление Кайла на %s завершилось." % unit.display_name)

		# Списание дебаффа «Раскол разума» на Кайле (2 хода)
		if unit.has_meta("kyle_mind_fracture_turns") and int(unit.get_meta("kyle_mind_fracture_turns", 0)) > 0:
			var km_t := int(unit.get_meta("kyle_mind_fracture_turns", 0)) - 1
			unit.set_meta("kyle_mind_fracture_turns", km_t)
			if km_t == 0:
				unit.remove_meta("kyle_mind_fracture_stacks")
				unit.remove_meta("kyle_vuln_pct")
				log_message("🧠 Раскол разума на %s рассеялся." % unit.display_name)

		# Списание бонуса КУ Аномалии 24 Уровня («Зеркальный резонанс», 2 хода)
		if unit.has_meta("level24_crit_turns") and int(unit.get_meta("level24_crit_turns", 0)) > 0:
			if unit.get_meta("level24_crit_skip_tick", false):
				unit.set_meta("level24_crit_skip_tick", false)
			else:
				var l24_t := int(unit.get_meta("level24_crit_turns", 0)) - 1
				unit.set_meta("level24_crit_turns", l24_t)
				if l24_t == 0:
					log_message("🪞 «Зеркальный резонанс» на %s завершился." % unit.display_name)
					unit_updated.emit(unit)

		# Списание бонуса КУ Аномалии 36 Уровня («Кристаллический щит», 2 хода)
		if unit.has_meta("level36_crit_turns") and int(unit.get_meta("level36_crit_turns", 0)) > 0:
			if unit.get_meta("level36_crit_skip_tick", false):
				unit.set_meta("level36_crit_skip_tick", false)
			else:
				var l36_t := int(unit.get_meta("level36_crit_turns", 0)) - 1
				unit.set_meta("level36_crit_turns", l36_t)
				if l36_t == 0:
					log_message("🛡 Бонус Крит. урона Кристаллического щита на %s завершился." % unit.display_name)
					unit_updated.emit(unit)

		# Списание баффа КУ от иллюзии памяти против Кайла (2 хода)
		if unit.has_meta("kyle_crit_buff_turns") and int(unit.get_meta("kyle_crit_buff_turns", 0)) > 0:
			var kc_t := int(unit.get_meta("kyle_crit_buff_turns", 0)) - 1
			unit.set_meta("kyle_crit_buff_turns", kc_t)
			if kc_t == 0:
				unit.stats.crit_dmg -= 0.25
				log_message("⚔ Бонус крит. урона от иллюзии памяти на %s завершился." % unit.display_name)

		# Списание уязвимости к Бинарному урону сета «Сервер в глубинах реальности» (2 хода на враге)
		if unit.has_meta("server_depths_vuln_sources"):
			if unit.get_meta("server_depths_vuln_skip_tick", false):
				unit.set_meta("server_depths_vuln_skip_tick", false)
			else:
				var s_sources: Dictionary = unit.get_meta("server_depths_vuln_sources", {}).duplicate()
				var to_erase: Array = []
				for src_id in s_sources:
					var rem := int(s_sources[src_id]) - 1
					if rem <= 0:
						to_erase.append(src_id)
					else:
						s_sources[src_id] = rem
				for src_id in to_erase:
					s_sources.erase(src_id)
				if s_sources.is_empty():
					unit.remove_meta("server_depths_vuln_sources")
				else:
					unit.set_meta("server_depths_vuln_sources", s_sources)
				
		if has_meta("arseniy_e4_processing"):
			remove_meta("arseniy_e4_processing")
			
		# Зона Сары «Среда разработки» уменьшает длительность В НАЧАЛЕ своего хода
		if unit.id == "sara_admin":
			if unit.has_meta("sara_dev_env_turns") and int(unit.get_meta("sara_dev_env_turns", 0)) > 0:
				if unit.get_meta("sara_dev_env_skip_tick", false):
					unit.set_meta("sara_dev_env_skip_tick", false)
				else:
					var env_t := int(unit.get_meta("sara_dev_env_turns", 0)) - 1
					unit.set_meta("sara_dev_env_turns", env_t)
					if env_t == 0:
						log_message("Зона «Среда разработки» Сары завершилась.")
						
			# Кулдаун таланта
			var cd := int(unit.get_meta("sara_talent_cooldown", 0))
			if cd > 0:
				unit.set_meta("sara_talent_cooldown", cd - 1)
				sara_talent_cooldown = cd - 1
				
		# Списание RES PEN
		if unit.has_meta("sara_ult_res_pen_turns") and int(unit.get_meta("sara_ult_res_pen_turns", 0)) > 0:
			if unit.get_meta("sara_ult_res_pen_skip_tick", false):
				unit.set_meta("sara_ult_res_pen_skip_tick", false)
			else:
				var pen_t := int(unit.get_meta("sara_ult_res_pen_turns", 0)) - 1
				unit.set_meta("sara_ult_res_pen_turns", pen_t)
				
		# Списание скорости Е1
		if unit.has_meta("sara_e1_spd_turns") and int(unit.get_meta("sara_e1_spd_turns", 0)) > 0:
			if unit.get_meta("sara_e1_spd_skip_tick", false):
				unit.set_meta("sara_e1_spd_skip_tick", false)
			else:
				var spd_t := int(unit.get_meta("sara_e1_spd_turns", 0)) - 1
				unit.set_meta("sara_e1_spd_turns", spd_t)
				if spd_t == 0 and unit.has_meta("sara_e1_spd_active"):
					unit.remove_meta("sara_e1_spd_active")
					unit.remove_speed_modifier(0.30, 0.0)
					unit.recalculate_action_value()
					action_order_changed.emit()
					
		# Списание техники
		if unit.has_meta("sara_tech_binary_turns") and int(unit.get_meta("sara_tech_binary_turns", 0)) > 0:
			if unit.get_meta("sara_tech_binary_skip_tick", false):
				unit.set_meta("sara_tech_binary_skip_tick", false)
			else:
				var tech_t := int(unit.get_meta("sara_tech_binary_turns", 0)) - 1
				unit.set_meta("sara_tech_binary_turns", tech_t)
				
		if unit.has_meta("lenskaya_trace3_turns") and int(unit.get_meta("lenskaya_trace3_turns", 0)) > 0:
			var t3_turns: int = int(unit.get_meta("lenskaya_trace3_turns", 0)) - 1
			unit.set_meta("lenskaya_trace3_turns", t3_turns)
			if t3_turns == 0:
				unit.remove_meta("lenskaya_trace3_stacks")
				unit.remove_meta("lenskaya_trace3_atk_percent")
				log_message("Усиление атаки от Следа 3 Ленской на %s испарилось." % unit.display_name)
		
		if unit.id == "isaac_admin":
			if unit.has_meta("isaac_hacked_turns") and int(unit.get_meta("isaac_hacked_turns", 0)) > 0:
				if unit.get_meta("isaac_hacked_skip_tick", false):
					unit.set_meta("isaac_hacked_skip_tick", false)
				else:
					var h_t := int(unit.get_meta("isaac_hacked_turns", 0)) - 1
					unit.set_meta("isaac_hacked_turns", h_t)
					if h_t == 0:
						log_message("Состояние «Взлом» Айзека завершилось.")
						
			if unit.has_meta("isaac_admin_trace2_atk_turns") and int(unit.get_meta("isaac_admin_trace2_atk_turns", 0)) > 0:
				if unit.get_meta("isaac_admin_trace2_skip_tick", false):
					unit.set_meta("isaac_admin_trace2_skip_tick", false)
				else:
					var a_t := int(unit.get_meta("isaac_admin_trace2_atk_turns", 0)) - 1
					unit.set_meta("isaac_admin_trace2_atk_turns", a_t)

		if unit.id == "shoji_swan":
			var q_cd: int = int(unit.get_meta("shoji_swan_q_cooldown_turns", 0))
			if q_cd > 0:
				unit.set_meta("shoji_swan_q_cooldown_turns", q_cd - 1)
				if q_cd - 1 == 0:
					log_message("🦢 Навык Q Сёдзи перезаряжен и готов к использованию!")

			if unit.has_meta("shoji_swan_sprawl"):
				var cur_sprawl: float = float(unit.get_meta("shoji_swan_sprawl", -0.50))
				if cur_sprawl < 0.10:
					var new_sprawl: float = minf(snappedf(cur_sprawl + 0.15, 0.01), 0.10)
					unit.set_meta("shoji_swan_sprawl", new_sprawl)
					if new_sprawl < 0.0:
						log_message("🦢 Статус «Разрастание»: штраф к Бинарному урону Сёдзи ослаблен до %d%%." % int(round(new_sprawl * 100.0)))
					elif new_sprawl == 0.0:
						log_message("🦢 Статус «Разрастание»: штраф к Бинарному урону Сёдзи нейтрализован (0%%).")
					else:
						log_message("🦢 Статус «Разрастание»: Бинарный урон Сёдзи усилен на +%d%%!" % int(round(new_sprawl * 100.0)))
					unit_updated.emit(unit)

			if unit.has_meta("shoji_swan_trace2_spd_turns") and int(unit.get_meta("shoji_swan_trace2_spd_turns", 0)) > 0:
				if unit.get_meta("shoji_swan_trace2_spd_skip_tick", false):
					unit.set_meta("shoji_swan_trace2_spd_skip_tick", false)
				else:
					var spd_t := int(unit.get_meta("shoji_swan_trace2_spd_turns", 0)) - 1
					unit.set_meta("shoji_swan_trace2_spd_turns", spd_t)
					if spd_t == 0 and unit.has_meta("shoji_swan_trace2_spd_active"):
						unit.remove_meta("shoji_swan_trace2_spd_active")
						unit.remove_speed_modifier(0.20, 0.0)
						log_message("Бонус скорости +20%% от Следа 2 Сёдзи на %s рассеялся." % unit.display_name)

		if unit.has_meta("shoji_swan_atk_turns") and int(unit.get_meta("shoji_swan_atk_turns", 0)) > 0:
			if unit.get_meta("shoji_swan_atk_skip_tick", false):
				unit.set_meta("shoji_swan_atk_skip_tick", false)
			else:
				var a_t := int(unit.get_meta("shoji_swan_atk_turns", 0)) - 1
				unit.set_meta("shoji_swan_atk_turns", a_t)
				if a_t == 0:
					log_message("Бафф +50%% СА от таланта Сёдзи на %s рассеялся." % unit.display_name)
					
		if unit.has_meta("binary_vuln_turns") and int(unit.get_meta("binary_vuln_turns", 0)) > 0:
			if unit.get_meta("binary_vuln_skip_tick", false):
				unit.set_meta("binary_vuln_skip_tick", false)
			else:
				var v_t := int(unit.get_meta("binary_vuln_turns", 0)) - 1
				unit.set_meta("binary_vuln_turns", v_t)
		if unit.has_meta("sql_injection_vuln_turns") and int(unit.get_meta("sql_injection_vuln_turns", 0)) > 0:
			if unit.get_meta("sql_injection_vuln_skip_tick", false):
				unit.set_meta("sql_injection_vuln_skip_tick", false)
			else:
				var sv_t := int(unit.get_meta("sql_injection_vuln_turns", 0)) - 1
				unit.set_meta("sql_injection_vuln_turns", sv_t)
				if sv_t <= 0:
					unit.remove_meta("sql_injection_vuln_turns")
					unit_updated.emit(unit)
				
		if unit.has_meta("jeff_trace3_heal_turns") and int(unit.get_meta("jeff_trace3_heal_turns", 0)) > 0:
			if unit.get_meta("jeff_trace3_heal_skip_tick", false):
				unit.set_meta("jeff_trace3_heal_skip_tick", false)
			else:
				var j_heal_t := int(unit.get_meta("jeff_trace3_heal_turns", 0)) - 1
				unit.set_meta("jeff_trace3_heal_turns", j_heal_t)
				if j_heal_t == 0:
					log_message("Исходящее исцеление Джеффа приведено к норме.")
		if unit.has_meta("valramors_ult_vuln_turns") and int(unit.get_meta("valramors_ult_vuln_turns", 0)) > 0:
			if unit.get_meta("valramors_ult_vuln_skip_tick", false):
				unit.set_meta("valramors_ult_vuln_skip_tick", false)
			else:
				var v_turns := int(unit.get_meta("valramors_ult_vuln_turns", 0)) - 1
				unit.set_meta("valramors_ult_vuln_turns", v_turns)
				if v_turns == 0:
					log_message("Уязвимость от Сверхспособности Валраморса на %s рассеялась." % unit.display_name)
				
		if unit.has_meta("valramors_talent_turns") and int(unit.get_meta("valramors_talent_turns", 0)) > 0:
			if unit.get_meta("valramors_talent_skip_tick", false):
				unit.set_meta("valramors_talent_skip_tick", false)
			else:
				var t_turns := int(unit.get_meta("valramors_talent_turns", 0)) - 1
				unit.set_meta("valramors_talent_turns", t_turns)
				if t_turns == 0:
					# Возвращаем скорость цели в норму
					if unit.has_meta("valramors_spd_applied"):
						unit.remove_meta("valramors_spd_applied")
						unit.remove_speed_modifier(-0.08, 0.0)
						unit.recalculate_action_value()
						action_order_changed.emit()
						
					# Снимаем наложенную уязвимость первого союзника
					var elem := int(unit.get_meta("valramors_talent_weakness", -1))
					if elem != -1:
						unit.weaknesses.erase(elem)
					log_message("Ослабление Таланта Валраморса на %s завершилось. Характеристики возвращены в норму." % unit.display_name)
					
		if unit.has_meta("valramors_tech_ignore_turns") and int(unit.get_meta("valramors_tech_ignore_turns", 0)) > 0:
			if unit.get_meta("valramors_tech_ignore_skip_tick", false):
				unit.set_meta("valramors_tech_ignore_skip_tick", false)
			else:
				var t_turns := int(unit.get_meta("valramors_tech_ignore_turns", 0)) - 1
				unit.set_meta("valramors_tech_ignore_turns", t_turns)
				if t_turns == 0:
					log_message("Игнорирование защиты от техники Валраморса на %s завершилось." % unit.display_name)
					
				
		if unit.has_meta("ballast_turns") and int(unit.get_meta("ballast_turns", 0)) > 0:
			if unit.get_meta("ballast_skip_tick", false):
				unit.set_meta("ballast_skip_tick", false)
			else:
				var b_turns := int(unit.get_meta("ballast_turns", 0)) - 1
				unit.set_meta("ballast_turns", b_turns)
				if b_turns == 0:
					log_message("Статус «Балласт» на %s рассеялся." % unit.display_name)
		# Хранители небес: накопление ударов Девы луны
		if unit.id != "moon_maiden":
			var is_matvey_actor: bool = (unit.id == "matvey_sky_guardian" or (unit is Memosprite and unit.owner != null and unit.owner.id == "matvey_sky_guardian"))
			var is_sg_actor: bool = not is_matvey_actor and ((FactionSystem.FACTIONS.has("sky_guardians") and unit.id in FactionSystem.FACTIONS["sky_guardians"].members) or (unit is Memosprite and unit.owner != null and FactionSystem.FACTIONS.has("sky_guardians") and unit.owner.id in FactionSystem.FACTIONS["sky_guardians"].members))
			if is_sg_actor:
				var sg_cnt := get_sky_guardians_count()
				var add_hits_val := 2 if sg_cnt >= 4 else 1
				moon_maiden_hits += add_hits_val
				moon_maiden_hits_changed.emit(moon_maiden_hits)
				if sg_cnt >= 4 and moon_maiden != null:
					moon_maiden.advance_action(5.0)
					log_message("🌙 Действие Хранителя небес накапливает +%d удара Девы луны (Всего: %d) и продвигает её на 5%%!" % [add_hits_val, moon_maiden_hits])
					action_order_changed.emit()
				else:
					log_message("🌙 Действие Хранителя небес накапливает +%d удар(а) Девы луны (Всего: %d)!" % [add_hits_val, moon_maiden_hits])

		# Статус «Выжигание» от Хикари
		MatveySkyGuardianAbilities.check_scorch_burnout_turn_end(unit, self)

		# Навык Q Марины • Хранителя небес: уменьшается в конце хода
		if unit.id == "marina_sky_guardian":
			if unit.get_meta("marina_sk_link_skip_tick", false):
				unit.set_meta("marina_sk_link_skip_tick", false)
			elif unit.has_meta("marina_sk_link_turns") and int(unit.get_meta("marina_sk_link_turns", 0)) > 0:
				var link_t := int(unit.get_meta("marina_sk_link_turns", 0)) - 1
				unit.set_meta("marina_sk_link_turns", link_t)
				if link_t == 0:
					unit.set_meta("marina_sk_link_crit_rate", 0.0)
					var linked_ally_ref: CombatUnit = unit.get_meta("marina_sk_linked_ally", null)
					if linked_ally_ref:
						linked_ally_ref.remove_meta("marina_sk_linked_by")
					unit.remove_meta("marina_sk_linked_ally")
					log_message("🔗 Связь Навыка Q Марины • Хранителя небес рассеялась.")

		# Ослабление «Реальность» Эго на врагах
		if unit.has_meta("ego_reality_vuln_turns") and int(unit.get_meta("ego_reality_vuln_turns", 0)) > 0:
			if unit.get_meta("ego_reality_skip_tick", false):
				unit.set_meta("ego_reality_skip_tick", false)
			else:
				var er_t := int(unit.get_meta("ego_reality_vuln_turns", 0)) - 1
				unit.set_meta("ego_reality_vuln_turns", er_t)
				unit.set_meta("ego_reality_true_dmg_turns", er_t)
				if er_t == 0:
					log_message("👁 Ослабление «Реальность» на %s рассеялось." % unit.display_name)

		# E6 Марины: бафф урона духа памяти спадает через 1 ход
		if unit is Memosprite and unit.has_meta("marina_sk_e6_dmg_buff_turns"):
			unit.remove_meta("marina_sk_e6_dmg_buff_turns")

		if unit.id == PusenkovAbilities.ID:
			if unit.has_meta("spd_buff_turns"):
				var spd_turns: int = int(unit.get_meta("spd_buff_turns", 0))
				if spd_turns > 0:
					unit.set_meta("spd_buff_turns", spd_turns - 1)
					if spd_turns - 1 == 0:
						unit.stats.spd -= 20.0
						log_message("Ускорение Кирилла завершилось.")
						
		elif unit.id == KaoriAbilities.ID:
			if unit.has_meta("untargetable"):
				var untarg_turns: int = int(unit.get_meta("untargetable_turns", 0))
				if untarg_turns > 0:
					unit.set_meta("untargetable_turns", untarg_turns - 1)
					if untarg_turns - 1 == 0:
						unit.set_meta("untargetable", false)
						log_message("Каори вышла из тумана (Недосягаемость снята).")
						
			if unit.has_meta("ult_recast_window"):
				var recast_w: int = int(unit.get_meta("ult_recast_window", 0))
				if recast_w > 0:
					unit.set_meta("ult_recast_window", recast_w - 1)
					if recast_w - 1 == 0:
						log_message("Окно повторного применения Сверхспособности Каори закрылось.")

		elif unit.id == "dasha":
			if unit.get_meta("overload_skip_tick", false):
				unit.set_meta("overload_skip_tick", false) 
			elif unit.has_meta("overload_turns"):
				var overload_t: int = int(unit.get_meta("overload_turns", 0))
				if overload_t > 0:
					unit.set_meta("overload_turns", overload_t - 1)
					if overload_t - 1 == 0:
						log_message("Состояние «Перегрузка» Даши завершилось.")
						
		elif unit.id == "danill":
			var cd: int = int(unit.get_meta("e6_cooldown", 0))
			if cd > 0:
				unit.set_meta("e6_cooldown", cd - 1)
				
			if unit.get_meta("danill_taunt_skip_tick", false):
				unit.set_meta("danill_taunt_skip_tick", false)
			else:
				var taunt_t: int = int(unit.get_meta("danill_taunt_turns", 0))
				if taunt_t > 0:
					unit.set_meta("danill_taunt_turns", taunt_t - 1)
					if taunt_t - 1 == 0:
						log_message("Провокация Данилла завершилась.")
						
		elif unit.id == "vika":
			if unit.has_meta("vika_awakening_turns") and int(unit.get_meta("vika_awakening_turns", 0)) > 0:
				if unit.get_meta("vika_awk_skip_tick", false):
					unit.set_meta("vika_awk_skip_tick", false)
				else:
					var awk_t := int(unit.get_meta("vika_awakening_turns", 0)) - 1
					unit.set_meta("vika_awakening_turns", awk_t)
					if awk_t == 0:
						log_message("Состояние «Пробуждение» Вики завершилось.")
						
			if unit.has_meta("vika_e2_turns") and int(unit.get_meta("vika_e2_turns", 0)) > 0:
				if unit.get_meta("vika_e2_skip_tick", false):
					unit.set_meta("vika_e2_skip_tick", false)
				else:
					var e2_t := int(unit.get_meta("vika_e2_turns", 0)) - 1
					unit.set_meta("vika_e2_turns", e2_t)
					if e2_t == 0:
						unit.stats.crit_rate -= 0.30
						log_message("Эйдолон 2 Вики: Бафф крит. шанса завершился.")
						
			if unit.has_meta("vika_e_atk_turns") and int(unit.get_meta("vika_e_atk_turns", 0)) > 0:
				var e_turns := int(unit.get_meta("vika_e_atk_turns", 0)) - 1
				unit.set_meta("vika_e_atk_turns", e_turns)
				if e_turns == 0:
					unit.set_meta("vika_e_atk_buff", 0.0)
					log_message("Навык E Вики: Бафф силы атаки завершился.")
		elif unit.id == "dotseva":
			# 1. Списание ходов «Легкого тумана» Сверхспособности
			if unit.has_meta("dotseva_fog_turns") and int(unit.get_meta("dotseva_fog_turns", 0)) > 0:
				if unit.get_meta("dotseva_fog_skip_tick", false):
					unit.set_meta("dotseva_fog_skip_tick", false)
				else:
					var fog_t := int(unit.get_meta("dotseva_fog_turns", 0)) - 1
					unit.set_meta("dotseva_fog_turns", fog_t)
					if fog_t == 0:
						log_message("Состояние «Лёгкий туман» Доцевой рассеялось.")
		elif unit.id == "milena":
			# 1. Списание Обертона
			if unit.has_meta("milena_overtone_turns") and int(unit.get_meta("milena_overtone_turns", 0)) > 0:
				if unit.get_meta("milena_overtone_skip_tick", false):
					unit.set_meta("milena_overtone_skip_tick", false)
				else:
					var ov_t := int(unit.get_meta("milena_overtone_turns", 0)) - 1
					unit.set_meta("milena_overtone_turns", ov_t)
					if ov_t == 0:
						update_milena_overtone_spd_buff(unit, false)
						log_message("Действие статуса «Обертон» Милены завершилось. Скорость союзников нормализована.")
		
		if unit.id == "rimes":
			if unit.has_meta("rimes_e2_triggered_this_action"):
				unit.remove_meta("rimes_e2_triggered_this_action")
						
		if unit.has_meta("archive_buff_turns") and int(unit.get_meta("archive_buff_turns", 0)) > 0:
				var arch_t := int(unit.get_meta("archive_buff_turns", 0)) - 1
				unit.set_meta("archive_buff_turns", arch_t)
				if arch_t == 0:
					unit.statuses.self_atk_buff_percent -= 0.30
					log_message("Световой конус Архив: Бафф СА завершился.")
				
		if unit.has_meta("crimson_tears_spd_turns") and int(unit.get_meta("crimson_tears_spd_turns", 0)) > 0:
			if unit.get_meta("crimson_tears_spd_skip_tick", false):
				unit.set_meta("crimson_tears_spd_skip_tick", false)
			else:
				var spd_t := int(unit.get_meta("crimson_tears_spd_turns", 0)) - 1
				unit.set_meta("crimson_tears_spd_turns", spd_t)
				if spd_t == 0:
					unit.remove_speed_modifier(0.40, 0.0)
					log_message("Конус «Басня...»: Скорость возвращена к норме.")
		
		if unit.has_meta("antimatter_crit_dmg_turns") and int(unit.get_meta("antimatter_crit_dmg_turns", 0)) > 0:
			var ac_t := int(unit.get_meta("antimatter_crit_dmg_turns", 0)) - 1
			unit.set_meta("antimatter_crit_dmg_turns", ac_t)
			if ac_t == 0:
				unit.remove_meta("antimatter_crit_dmg_bonus")
				unit.remove_meta("antimatter_crit_dmg_turns")

		if unit.has_meta("lenskaya_am_atk_buff_turns") and int(unit.get_meta("lenskaya_am_atk_buff_turns", 0)) > 0:
			var la_t := int(unit.get_meta("lenskaya_am_atk_buff_turns", 0)) - 1
			unit.set_meta("lenskaya_am_atk_buff_turns", la_t)
			if la_t == 0:
				unit.remove_meta("lenskaya_am_atk_buff_turns")

		if unit.has_meta("lenskaya_am_team_atk_turns") and int(unit.get_meta("lenskaya_am_team_atk_turns", 0)) > 0:
			if unit.get_meta("lenskaya_am_team_atk_skip_tick", false):
				unit.set_meta("lenskaya_am_team_atk_skip_tick", false)
			else:
				var lat_t := int(unit.get_meta("lenskaya_am_team_atk_turns", 0)) - 1
				unit.set_meta("lenskaya_am_team_atk_turns", lat_t)
				if lat_t == 0:
					unit.remove_meta("lenskaya_am_team_atk_boost")
					unit.remove_meta("lenskaya_am_team_atk_turns")

		if unit.has_meta("lenskaya_am_spd_buff_turns") and int(unit.get_meta("lenskaya_am_spd_buff_turns", 0)) > 0:
			if unit.get_meta("lenskaya_am_spd_buff_skip_tick", false):
				unit.set_meta("lenskaya_am_spd_buff_skip_tick", false)
			else:
				var lsp_t := int(unit.get_meta("lenskaya_am_spd_buff_turns", 0)) - 1
				unit.set_meta("lenskaya_am_spd_buff_turns", lsp_t)
				if lsp_t == 0:
					if unit.has_meta("lenskaya_am_spd_gain"):
						var old_gain: float = float(unit.get_meta("lenskaya_am_spd_gain", 0.0))
						unit.remove_speed_modifier(0.0, old_gain)
						unit.remove_meta("lenskaya_am_spd_gain")
					unit.remove_meta("lenskaya_am_spd_buff_turns")
					unit_updated.emit(unit)
					action_order_changed.emit()

		if unit.has_meta("velzebul_ult_antimatter_dmg_turns") and int(unit.get_meta("velzebul_ult_antimatter_dmg_turns", 0)) > 0:
			var vut := int(unit.get_meta("velzebul_ult_antimatter_dmg_turns", 0)) - 1
			unit.set_meta("velzebul_ult_antimatter_dmg_turns", vut)
			if vut == 0:
				unit.remove_meta("velzebul_ult_antimatter_dmg_turns")

		if unit.has_meta("velzebul_tech_dmg_turns") and int(unit.get_meta("velzebul_tech_dmg_turns", 0)) > 0:
			var vtt := int(unit.get_meta("velzebul_tech_dmg_turns", 0)) - 1
			unit.set_meta("velzebul_tech_dmg_turns", vtt)
			if vtt == 0:
				unit.remove_meta("velzebul_tech_dmg_turns")

		if unit.has_meta("velzebul_e4_spd_turns") and int(unit.get_meta("velzebul_e4_spd_turns", 0)) > 0:
			var vet := int(unit.get_meta("velzebul_e4_spd_turns", 0)) - 1
			unit.set_meta("velzebul_e4_spd_turns", vet)
			if vet == 0:
				unit.remove_meta("velzebul_e4_spd_turns")
				unit.remove_speed_modifier(0.30, 0.0)
				log_message("🩸 Эйдолон 4 Вельзевул: Бонус скорости завершился.")

		if unit.has_meta("lenskaya_am_decomp_turns") and int(unit.get_meta("lenskaya_am_decomp_turns", 0)) > 0:
			var dec_t := int(unit.get_meta("lenskaya_am_decomp_turns", 0)) - 1
			unit.set_meta("lenskaya_am_decomp_turns", dec_t)
			if dec_t == 0:
				unit.remove_meta("lenskaya_am_decomp_vuln")
				unit.remove_meta("lenskaya_am_e2_single_pen")
				unit.remove_meta("lenskaya_am_decomp_turns")

		if unit.has_meta("jeff_bass_listen_turns") and int(unit.get_meta("jeff_bass_listen_turns", 0)) > 0:
			if unit.get_meta("jeff_bass_listen_skip_tick", false):
				unit.set_meta("jeff_bass_listen_skip_tick", false)
			else:
				var j_turns: int = int(unit.get_meta("jeff_bass_listen_turns", 0)) - 1
				unit.set_meta("jeff_bass_listen_turns", j_turns)
				if j_turns == 0:
					log_message("Дебафф «Бассы! Слушай!» на %s завершился." % unit.display_name)
					
		if unit.has_meta("second_chance_active") and int(unit.get_meta("second_chance_active", 0)) > 0:
			var sc_t := int(unit.get_meta("second_chance_active", 0)) - 1
			unit.set_meta("second_chance_active", sc_t)
			if sc_t == 0:
				log_message("Срок действия статуса «Второй шанс» для %s истек." % unit.display_name)
				
		if unit.has_meta("arseniy_q_turns"):
			var q_turns: int = int(unit.get_meta("arseniy_q_turns", 0))
			if q_turns > 0:
				unit.set_meta("arseniy_q_turns", q_turns - 1)
				if q_turns - 1 == 0:
					unit.set_meta("arseniy_q_atk_percent", 0.0)
					unit.set_meta("arseniy_q_atk_flat", 0.0)
					log_message("Усиление Q Арсения на %s завершилось." % unit.display_name)

		# Ход завершается — уменьшаем длительность любого щита
		if unit.has_meta("shield_turns") and int(unit.get_meta("shield_turns", 0)) > 0:
			if unit.get_meta("shield_skip_tick", false):
				unit.set_meta("shield_skip_tick", false) 
			else:
				var sh_turns: int = int(unit.get_meta("shield_turns", 0)) - 1
				unit.set_meta("shield_turns", sh_turns)
				
				if sh_turns <= 0:
					unit.set_meta("shield_value", 0.0)
					log_message("Действие щита на %s завершилось." % unit.display_name)
					
					if unit.id == "danill" and unit.get_meta("e_shield_active", false):
						_on_danill_e_shield_broken(unit)

		if unit.is_ally:
			if unit.has_meta("archive_buff_turns"):
				var archive_t: int = int(unit.get_meta("archive_buff_turns", 0))
				if archive_t > 0:
					unit.set_meta("archive_buff_turns", archive_t - 1)
					if archive_t - 1 == 0:
						unit.statuses.self_atk_buff_percent -= 0.30
						log_message("Световой конус Архив: Бафф СА завершился.")
						
			if unit.has_meta("adversary_buff_turns"):
				var adv_t: int = int(unit.get_meta("adversary_buff_turns", 0))
				if adv_t > 0:
					unit.set_meta("adversary_buff_turns", adv_t - 1)
					if adv_t - 1 == 0:
						unit.stats.crit_rate -= 0.24
						log_message("Световой конус Нападение: Крит. шанс возвращен к исходному.")
						
			if unit.has_meta("arrows_buff_turns"):
				var arr_t: int = int(unit.get_meta("arrows_buff_turns", 0))
				if arr_t > 0:
					unit.set_meta("arrows_buff_turns", arr_t - 1)
					if arr_t - 1 == 0:
						var bonus_spd: float = float(unit.get_meta("arrows_spd_bonus", 0.0))
						unit.stats.spd -= bonus_spd
						log_message("Световой конус Стрелы: Бафф скорости завершился.")
						
			if unit.has_meta("medical_smell_healing_turns"):
				var smell_turns: int = int(unit.get_meta("medical_smell_healing_turns", 0))
				if smell_turns > 0:
					unit.set_meta("medical_smell_healing_turns", smell_turns - 1)
					
			# Внутри _end_turn() -> в блоке союзников:
			# ИСПРАВЛЕНО: Списание ходов для каждого источника среза защиты независимо
			if unit.has_meta("def_reductions"):
				var reductions: Dictionary = unit.get_meta("def_reductions")
				var to_remove := []
				for src in reductions:
					var data: Dictionary = reductions[src]
					var turns: int = int(data.get("turns", 0)) - 1
					data["turns"] = turns
					if turns <= 0:
						to_remove.append(src)
						log_message("Срез защиты от %s на %s завершился." % [src, unit.display_name])
				for src in to_remove:
					reductions.erase(src)
				recalculate_target_def(unit)
		
		if has_meta("lenskaya_fua_triggered_this_action"):
			remove_meta("lenskaya_fua_triggered_this_action")
			
		if has_meta("lenskaya_fua_attacker_credited"): 
			remove_meta("lenskaya_fua_attacker_credited")
		# В конец метода _end_turn перед проверкой ult_queue:
		if unit.has_meta("naama_dot_vuln_turns") and int(unit.get_meta("naama_dot_vuln_turns", 0)) > 0:
			var v_turns := int(unit.get_meta("naama_dot_vuln_turns", 0)) - 1
			unit.set_meta("naama_dot_vuln_turns", v_turns)
			if v_turns == 0:
				log_message("Слабость к DoT от Наамы на %s рассеялась." % unit.display_name)
				
		if unit.has_meta("naama_kiss_turns") and int(unit.get_meta("naama_kiss_turns", 0)) > 0:
			var k_turns := int(unit.get_meta("naama_kiss_turns", 0)) - 1
			unit.set_meta("naama_kiss_turns", k_turns)
			if k_turns == 0:
				log_message("«Поцелуй бездны» на %s исчез." % unit.display_name)
				
				# Эйдолон Е6 Наамы:
				var naama_ref := get_naama_unit()
				if naama_ref and naama_ref.is_alive() and naama_ref.eidolon >= 6:
					log_message("Эйдолон 6 Наамы: «Поцелуй бездны» исчез! Детонация всех DoT!")
					explode_dots(unit, naama_ref, 1.0)
					gain_skill_point()
				recalculate_target_def(unit)
		
		if unit.id == "musienko":
		# Списание баффа КУ от Е4 (+60% КУ на 3 хода)
			if unit.has_meta("musienko_e4_cd_turns") and int(unit.get_meta("musienko_e4_cd_turns", 0)) > 0:
				if unit.get_meta("musienko_e4_cd_skip_tick", false):
					unit.set_meta("musienko_e4_cd_skip_tick", false)
				else:
					var e4_turns := int(unit.get_meta("musienko_e4_cd_turns", 0)) - 1
					unit.set_meta("musienko_e4_cd_turns", e4_turns)
					if e4_turns == 0:
						log_message("Эйдолон 4 Мусиенко: Бафф Крит. урона +60%% завершился.")
		
		
	# Очистка разовых блокировщиков FUA-наборов версии 1.1
	if has_meta("galilean_fua_started_this_action"):
		remove_meta("galilean_fua_started_this_action")
	if unit.has_meta("irkutsk_fua_credited_this_action"):
		unit.remove_meta("irkutsk_fua_credited_this_action")

	# Списание скорости Силуэта (+20 скорости на 2 хода)
	if unit.has_meta("relic_silhouette_spd_turns") and int(unit.get_meta("relic_silhouette_spd_turns", 0)) > 0:
		if unit.get_meta("relic_silhouette_spd_skip_tick", false):
			unit.set_meta("relic_silhouette_spd_skip_tick", false)
		else:
			var s_turns: int = int(unit.get_meta("relic_silhouette_spd_turns", 0)) - 1
			unit.set_meta("relic_silhouette_spd_turns", s_turns)
			if s_turns == 0:
				unit.remove_speed_modifier(0.0, 20.0)
				unit.recalculate_action_value()
				log_message("Сет Силуэта: Ускорение +20 ед. завершилось.")
				action_order_changed.emit()
				
	if unit.has_meta("sara_e2_vuln_turns") and int(unit.get_meta("sara_e2_vuln_turns", 0)) > 0:
			if unit.get_meta("sara_e2_vuln_skip_tick", false):
				unit.set_meta("sara_e2_vuln_skip_tick", false)
			else:
				var e2_t := int(unit.get_meta("sara_e2_vuln_turns", 0)) - 1
				unit.set_meta("sara_e2_vuln_turns", e2_t)

	# Списание КШ Принявшего грех глава (+5% за стак на 1 ход)
	if unit.has_meta("relic_sin_turns") and int(unit.get_meta("relic_sin_turns", 0)) > 0:
		if unit.get_meta("relic_sin_skip_tick", false):
			unit.set_meta("relic_sin_skip_tick", false)
		else:
			var s_turns: int = int(unit.get_meta("relic_sin_turns", 0)) - 1
			unit.set_meta("relic_sin_turns", s_turns)
			if s_turns == 0:
				var s_stacks: int = int(unit.get_meta("relic_sin_stacks", 0))
				unit.stats.crit_rate -= 0.05 * float(s_stacks)
				unit.remove_meta("relic_sin_stacks")
				log_message("Сет Принявшего грех: Бафф крит. шанса завершился.")

	# Списание скорости Исследователя будущего (+12% скорости на 1 ход)
	if unit.has_meta("relic_bereft_spd_turns") and int(unit.get_meta("relic_bereft_spd_turns", 0)) > 0:
		if unit.get_meta("relic_bereft_spd_skip_tick", false):
			unit.set_meta("relic_bereft_spd_skip_tick", false)
		else:
			var r_turns: int = int(unit.get_meta("relic_bereft_spd_turns", 0)) - 1
			unit.set_meta("relic_bereft_spd_turns", r_turns)
			if r_turns == 0:
				unit.remove_speed_modifier(0.12, 0.0)
				unit.recalculate_action_value()
				log_message("Сет Исследователя отнятого будущего: бафф скорости завершился.")
				action_order_changed.emit()

	# Списание баффа СА Галилеянина (3 хода)
	if unit.has_meta("clouds_away_dmg_buff_turns") and int(unit.get_meta("clouds_away_dmg_buff_turns", 0)) > 0:
		if unit.get_meta("clouds_away_dmg_buff_skip_tick", false):
			unit.set_meta("clouds_away_dmg_buff_skip_tick", false)
		else:
			var c_turns: int = int(unit.get_meta("clouds_away_dmg_buff_turns", 0)) - 1
			unit.set_meta("clouds_away_dmg_buff_turns", c_turns)
			if c_turns == 0:
				unit.remove_meta("clouds_away_dmg_buff_turns")
				unit.remove_meta("clouds_away_dmg_buff_val")
				log_message("Усиление урона «Тучи прочь» на %s завершилось." % unit.display_name)

	if unit.has_meta("light_scatters_def_turns") and int(unit.get_meta("light_scatters_def_turns", 0)) > 0:
		if unit.get_meta("light_scatters_def_skip_tick", false):
			unit.set_meta("light_scatters_def_skip_tick", false)
		else:
			var l_turns: int = int(unit.get_meta("light_scatters_def_turns", 0)) - 1
			unit.set_meta("light_scatters_def_turns", l_turns)
			if l_turns == 0:
				unit.remove_meta("light_scatters_def_turns")
				unit.remove_meta("light_scatters_def_val")
				log_message("Усиление защиты «Свет рассеет тьму» на %s завершилось." % unit.display_name)

	if unit.has_meta("relic_galilean_turns") and int(unit.get_meta("relic_galilean_turns", 0)) > 0:
		if unit.get_meta("relic_galilean_skip_tick", false):
			unit.set_meta("relic_galilean_skip_tick", false)
		else:
			var g_turns: int = int(unit.get_meta("relic_galilean_turns", 0)) - 1
			unit.set_meta("relic_galilean_turns", g_turns)
			if g_turns == 0:
				unit.remove_meta("relic_galilean_stacks")
				unit.remove_meta("relic_galilean_atk_pct")
				log_message("Сет Галилеянина: Бафф силы атаки завершился.")
				
		# В конец метода _end_turn перед проверкой ult_queue:
	if unit.has_meta("keloist_orthoshield_turns") and int(unit.get_meta("keloist_orthoshield_turns", 0)) > 0:
		if unit.get_meta("keloist_orthoshield_skip_tick", false):
			unit.set_meta("keloist_orthoshield_skip_tick", false)
		else:
			var o_turns: int = int(unit.get_meta("keloist_orthoshield_turns", 0)) - 1
			unit.set_meta("keloist_orthoshield_turns", o_turns)
			if o_turns == 0:
				log_message("Ортощит Келойста на %s завершился." % unit.display_name)
				
	# Очищаем список пораженных целей совместной атаки Келойста за этот ход
	if unit.has_meta("keloist_joint_attack_hit_list"):
		unit.remove_meta("keloist_joint_attack_hit_list")
		
	if unit.has_meta("lenskaya_stinger_turns") and int(unit.get_meta("lenskaya_stinger_turns", 0)) > 0:
		if unit.get_meta("lenskaya_stinger_skip_tick", false):
			unit.set_meta("lenskaya_stinger_skip_tick", false)
		else:
			var s_turns: int = int(unit.get_meta("lenskaya_stinger_turns", 0)) - 1
			unit.set_meta("lenskaya_stinger_turns", s_turns)
			if s_turns == 0:
				log_message("Состояние «Жало» Ленской завершилось.")
				
	if unit.has_meta("lenskaya_bounty_turns") and int(unit.get_meta("lenskaya_bounty_turns", 0)) > 0:
		var b_turns: int = int(unit.get_meta("lenskaya_bounty_turns", 0)) - 1
		unit.set_meta("lenskaya_bounty_turns", b_turns)
		if b_turns == 0:
			log_message("Статус «Награда за голову» на %s завершился." % unit.display_name)
			
	if unit.has_meta("lenskaya_tech_fua_buff_turns") and int(unit.get_meta("lenskaya_tech_fua_buff_turns", 0)) > 0:
		if unit.get_meta("lenskaya_tech_fua_buff_skip_tick", false):
			unit.set_meta("lenskaya_tech_fua_buff_skip_tick", false)
		else:
			var t_turns: int = int(unit.get_meta("lenskaya_tech_fua_buff_turns", 0)) - 1
			unit.set_meta("lenskaya_tech_fua_buff_turns", t_turns)
			if t_turns == 0:
				log_message("Бафф Техники Ленской на бонус-атаки %s рассеялся." % unit.display_name)
				
	if unit.has_meta("lenskaya_slow_turns") and int(unit.get_meta("lenskaya_slow_turns", 0)) > 0:
		var sl_turns: int = int(unit.get_meta("lenskaya_slow_turns", 0)) - 1
		unit.set_meta("lenskaya_slow_turns", sl_turns)
		if sl_turns == 0:
			var slow_val: float = float(unit.get_meta("lenskaya_slow_value", 20.0))
			unit.add_speed_modifier(0.0, slow_val) # Возвращаем скорость в норму
			log_message("Замедление Ленской на %s рассеялось." % unit.display_name)
			
	# Внутри _end_turn() в самом конце перед проверкой ult_queue:
	# 1. Эмпирейцы [4]: списание гарантированного крита
	if unit.has_meta("faction_empyrean_crit_turns") and int(unit.get_meta("faction_empyrean_crit_turns", 0)) > 0:
		var turns := int(unit.get_meta("faction_empyrean_crit_turns", 0)) - 1
		unit.set_meta("faction_empyrean_crit_turns", turns)
		if turns == 0:
			var orig_cr: float = float(unit.get_meta("faction_original_crit_rate", 0.05))
			unit.stats.crit_rate = orig_cr
			log_message("Эмпирейцы [4]: бафф гарантированного Крита на %s завершился." % unit.display_name)
			
	# 2. Академия [3]: списание баффа наносимого урона
	if unit.has_meta("academy_dmg_bonus_turns") and int(unit.get_meta("academy_dmg_bonus_turns", 0)) > 0:
		if unit.get_meta("academy_dmg_bonus_skip_tick", false):
			unit.set_meta("academy_dmg_bonus_skip_tick", false)
		else:
			var turns := int(unit.get_meta("academy_dmg_bonus_turns", 0)) - 1
			unit.set_meta("academy_dmg_bonus_turns", turns)
			if turns == 0:
				log_message("Академия [3]: бафф урона на %s завершился." % unit.display_name)
					
		# Очистка разовых блокировщиков стаков конусов версии 1.1
	if has_meta("echoes_ult_triggered_this_action"):
		remove_meta("echoes_ult_triggered_this_action")
	if has_meta("save_world_plan_credited_this_action"):
		remove_meta("save_world_plan_credited_this_action")
	if has_meta("edge_existence_stack_credited"):
		remove_meta("edge_existence_stack_credited")

	# Списание скорости Отголосков прошлого (+40% на 2 хода)
	if unit.has_meta("echoes_spd_buff_turns") and int(unit.get_meta("echoes_spd_buff_turns", 0)) > 0:
		if unit.get_meta("echoes_spd_buff_skip_tick", false):
			unit.set_meta("echoes_spd_buff_skip_tick", false)
		else:
			var e_turns: int = int(unit.get_meta("echoes_spd_buff_turns", 0)) - 1
			unit.set_meta("echoes_spd_buff_turns", e_turns)
			if e_turns == 0:
				unit.remove_speed_modifier(0.40, 0.0)
				log_message("Ускорение конуса «Отголоски прошлого» на %s завершилось." % unit.display_name)
	
	if unit.has_meta("isaac_dmg_buff_turns") and int(unit.get_meta("isaac_dmg_buff_turns", 0)) > 0:
		if unit.get_meta("isaac_dmg_buff_skip_tick", false):
			unit.set_meta("isaac_dmg_buff_skip_tick", false)
		else:
			var d_turns: int = int(unit.get_meta("isaac_dmg_buff_turns", 0)) - 1
			unit.set_meta("isaac_dmg_buff_turns", d_turns)
			if d_turns == 0:
				log_message("Улучшенный Навык Q Айзека: бафф урона на %s завершился." % unit.display_name)
				
	if unit.has_meta("isaac_ult_buff_turns") and int(unit.get_meta("isaac_ult_buff_turns", 0)) > 0:
		if unit.get_meta("isaac_ult_buff_skip_tick", false):
			unit.set_meta("isaac_ult_buff_skip_tick", false)
		else:
			var u_turns: int = int(unit.get_meta("isaac_ult_buff_turns", 0)) - 1
			unit.set_meta("isaac_ult_buff_turns", u_turns)
			if u_turns == 0:
				var spd_bonus: float = float(unit.get_meta("isaac_ult_spd_bonus", 20.0))
				unit.remove_speed_modifier(0.0, spd_bonus)
				unit.recalculate_action_value()
				log_message("Сверхспособность Айзека: баффы крит. урона и скорости на %s завершились." % unit.display_name)
				action_order_changed.emit()
				
	if unit.has_meta("isaac_crit_dmg_taken_turns") and int(unit.get_meta("isaac_crit_dmg_taken_turns", 0)) > 0:
		var c_turns: int = int(unit.get_meta("isaac_crit_dmg_taken_turns", 0)) - 1
		unit.set_meta("isaac_crit_dmg_taken_turns", c_turns)
		if c_turns == 0:
			log_message("Дебафф крит. урона Айзека на %s рассеялся." % unit.display_name)
			
	if unit.has_meta("isaac_dmg_reduce_turns") and int(unit.get_meta("isaac_dmg_reduce_turns", 0)) > 0:
		var r_turns: int = int(unit.get_meta("isaac_dmg_reduce_turns", 0)) - 1
		unit.set_meta("isaac_dmg_reduce_turns", r_turns)
		if r_turns == 0:
			log_message("Снижение урона от Навыка E Айзека на %s рассеялось." % unit.display_name)
	
	if unit.has_meta("joan_dont_miss_turns") and int(unit.get_meta("joan_dont_miss_turns", 0)) > 0:
		if unit.get_meta("joan_dont_miss_skip_tick", false):
			unit.set_meta("joan_dont_miss_skip_tick", false)
		else:
			var turns: int = int(unit.get_meta("joan_dont_miss_turns", 0)) - 1
			unit.set_meta("joan_dont_miss_turns", turns)
			if turns == 0:
				log_message("Дебафф «Не промахнись» на %s завершился." % unit.display_name)

	if unit.has_meta("joan_tech_vuln_turns") and int(unit.get_meta("joan_tech_vuln_turns", 0)) > 0:
		var tech_turns: int = int(unit.get_meta("joan_tech_vuln_turns", 0)) - 1
		unit.set_meta("joan_tech_vuln_turns", tech_turns)
		if tech_turns == 0:
			log_message("Уязвимость от техники Жоана на %s рассеялась." % unit.display_name)
				
	# ИСПРАВЛЕНО: Списание ходов Утечки (+40% ШПЭ на 3 хода)
	if unit.has_meta("lc_leak_turns") and int(unit.get_meta("lc_leak_turns", 0)) > 0:
		if unit.get_meta("lc_leak_skip_tick", false):
			unit.set_meta("lc_leak_skip_tick", false)
		else:
			var l_turns: int = int(unit.get_meta("lc_leak_turns", 0)) - 1
			unit.set_meta("lc_leak_turns", l_turns)
			if l_turns == 0:
				unit.stats.effect_hit_rate -= 0.40
				log_message("Световой конус Утечка: Бафф ШПЭ на %s завершился." % unit.display_name)
					
	# Списание стаков Плана по спасению мира (исчезают через 2 хода)
	if unit.has_meta("save_world_plan_turns") and int(unit.get_meta("save_world_plan_turns", 0)) > 0:
		if unit.get_meta("save_world_plan_skip_tick", false):
			unit.set_meta("save_world_plan_skip_tick", false)
		else:
			var p_turns: int = int(unit.get_meta("save_world_plan_turns", 0)) - 1
			unit.set_meta("save_world_plan_turns", p_turns)
			if p_turns == 0:
				unit.remove_meta("save_world_plan_stacks")
				log_message("Стаки Проработки плана конуса спасения на %s рассеялись." % unit.display_name)
	
	if unit.has_meta("action_advance_pending"):
		var advance_percent: float = float(unit.get_meta("action_advance_pending", 0.0))
		if advance_percent > 0.0:
			unit.advance_action(advance_percent)
			unit.set_meta("action_advance_pending", 0.0) 
			log_message("Продвижение действия %s на %.0f%% успешно применено к шкале." % [unit.display_name, advance_percent])
	
	if has_meta("arseniy_talent_credited_this_action"):
			remove_meta("arseniy_talent_credited_this_action")
			
	check_joan_talent_trigger()
	
	evaluate_feel_my_presence(unit)

	# Аномалии Уровней 41-60
	if has_meta("l46_sprite_buff_proc_this_turn"):
		remove_meta("l46_sprite_buff_proc_this_turn")
	if has_meta("l52_sprite_tgh_proc_this_turn"):
		remove_meta("l52_sprite_tgh_proc_this_turn")
	if has_meta("l53_adv_proc_this_action"):
		remove_meta("l53_adv_proc_this_action")
	if has_meta("l58_sprite_buff_proc_this_turn"):
		remove_meta("l58_sprite_buff_proc_this_turn")

	if battle_mode == "level_43" and unit != null and unit.is_ally and not (unit is Memosprite):
		for m in memosprites:
			if m != null and m.is_alive():
				m.advance_action(25.0)
				log_message("⏳ Аномалия 43 Уровня: Ход союзника продвигает Духа Памяти %s на 25%%!" % m.display_name)
		action_order_changed.emit()
		
	# Проверяем отложенную смену фаз боссов перед ультимейтами и окончанием хода
	if not _pending_phase_bosses.is_empty():
		_process_pending_phase_transitions()

	# Талант Диады: проверка исцеления союзников при падении ХП
	var dyad_unit := get_dyad_unit()
	if dyad_unit != null and dyad_unit.is_alive():
		DyadAbilities.check_and_apply_talent_heal(dyad_unit, self)
		
	# Тик баффов Диады
	DyadAbilities.tick_e4_spd_buff(unit)
	DyadAbilities.tick_technique_buff(unit)
	
	# E6 Диады: бафф пробития всех типов сопротивлений союзников
	var dyad_e6_active := dyad_unit != null and dyad_unit.is_alive() and dyad_unit.eidolon >= 6
	var katarina_sp := get_katarina_sky_guardian_sprite()
	var katarina_is_on_field := katarina_sp != null and katarina_sp.is_alive()
	for a in allies:
		if a != null:
			if dyad_e6_active and katarina_is_on_field:
				a.set_meta("dyad_e6_all_res_pen", 0.20)
			else:
				a.remove_meta("dyad_e6_all_res_pen")

	# Проверяем отложенную смену фаз боссов перед ультимейтами и окончанием хода
	if not _pending_phase_bosses.is_empty():
		_process_pending_phase_transitions()

	# === СТРОГО ВНЕ ВЕТКИ ELSE (В САМОМ КОНЦЕ МЕТОДА _end_turn) ===
	if not ult_queue.is_empty():
		await _process_ult_queue()

	turn_ended.emit(unit)
	action_order_changed.emit()
	if is_inside_tree() and get_tree():
		if not TeamConfig.is_test_mode_battle:
			await get_tree().create_timer(0.3).timeout
		_advance_to_next_turn()

func force_end_turn() -> void:
	if current_unit != null:
		_end_turn(current_unit)

func _check_battle_end() -> bool:
	if phase == Phase.VICTORY or phase == Phase.DEFEAT:
		return true
	if get_living_allies().is_empty():
		if battle_mode.begins_with("pure_fiction_"):
			_end_pure_fiction_half("allies_defeated")
			return true
		if is_anomaly_simulation_mode():
			TeamConfig.record_anomaly_score(int(anomaly_simulation_score), get_anomaly_mode_key())
		phase = Phase.DEFEAT
		log_message("Поражение...")
		battle_ended.emit(false)
		return true

	if has_pending_phase_boss():
		return false

	if is_waiting_for_pure_fiction_half2:
		return false
	if battle_mode.begins_with("pure_fiction_") and get_living_enemies().is_empty():
		if pure_fiction_wave < pure_fiction_total_waves:
			pure_fiction_wave += 1
			_reset_cycle_av_for_new_wave()
			enemies.clear()
			var next_enemies := PureFictionManager.get_wave_enemies(pure_fiction_floor, pure_fiction_wave, pure_fiction_half)
			for e in next_enemies:
				_apply_admin_enemy_hp_multiplier(e)
				enemies.append(e)
			if pure_fiction_wave == 2:
				pure_fiction_wave_reserve_pool = PureFictionManager.WAVE2_RESERVE_COUNT
			elif pure_fiction_wave == 3:
				pure_fiction_wave_reserve_pool = PureFictionManager.WAVE3_RESERVE_COUNT
				pure_fiction_boss_hp_score_awarded = 0.0
				for e in enemies:
					if e.get_meta("is_pure_fiction_boss", false):
						pure_fiction_boss_unit = e
						pure_fiction_boss_max_hp = e.stats.max_hp
						break
			log_message("🌊 Чистый вымысел: Волна %d/%d вступает в бой! (Резерв: %d)" % [pure_fiction_wave, pure_fiction_total_waves, pure_fiction_wave_reserve_pool])
			enemies_reshuffled.emit()
			action_order_changed.emit()
			pure_fiction_wave_advanced.emit(pure_fiction_wave, pure_fiction_total_waves)
			return false
		else:
			_end_pure_fiction_half("all_enemies_defeated")
			return true

	if battle_mode == "level_6" and get_living_enemies().is_empty():
		if get_living_allies().size() < allies.size():
			phase = Phase.DEFEAT
			log_message("💀 Поражение! Не выполнено условие: погиб союзник!")
			battle_ended.emit(false)
			return true
	if battle_mode == "level_10" and get_living_enemies().is_empty():
		if get_living_allies().size() < allies.size():
			phase = Phase.DEFEAT
			log_message("💀 Поражение! Не выполнено условие: погиб один из союзников!")
			battle_ended.emit(false)
			return true
	if battle_mode.begins_with("memory_hall_") and get_living_enemies().is_empty():
		if memory_hall_wave < memory_hall_total_waves:
			memory_hall_wave += 1
			_reset_cycle_av_for_new_wave()
			enemies.clear()
			var next_enemies := MemoryHallManager.get_wave_enemies(memory_hall_floor, memory_hall_wave, memory_hall_half)
			for e in next_enemies:
				_apply_admin_enemy_hp_multiplier(e)
				enemies.append(e)
			log_message("🌊 Вторая волна противников вступает в бой! (Волна %d/%d)" % [memory_hall_wave, memory_hall_total_waves])
			enemies_reshuffled.emit()
			action_order_changed.emit()
			memory_hall_wave_advanced.emit(memory_hall_wave, memory_hall_total_waves)
			return false
		elif battle_mode == "memory_hall_4" and memory_hall_half == 1:
			if _mh_half1_transition_triggered:
				return false
			_mh_half1_transition_triggered = true
			memory_hall_half1_spent_cycles = get_current_cycles()
			var rem: int = maxi(0, 28 - memory_hall_half1_spent_cycles)
			log_message("🎉 Отряд 1 победил! Затрачено циклов: %d. Осталось циклов: %d." % [memory_hall_half1_spent_cycles, rem])
			memory_hall_half1_cleared.emit(memory_hall_half1_spent_cycles, rem)
			return false
		else:
			phase = Phase.VICTORY
			log_message("🎉 Победа в Зале воспоминаний!")
			battle_ended.emit(true)
			return true
	elif battle_mode.begins_with("stellar_assimilation_") and get_living_enemies().is_empty():
		if stellar_assimilation_wave < stellar_assimilation_total_waves:
			stellar_assimilation_wave += 1
			_reset_cycle_av_for_new_wave()
			enemies.clear()
			var next_enemies := StellarAssimilationManager.get_wave_enemies(stellar_assimilation_level, stellar_assimilation_wave)
			for e in next_enemies:
				_apply_admin_enemy_hp_multiplier(e)
				enemies.append(e)
			log_message("🌊 Звёздная ассимиляция: Волна %d из %d началась!" % [stellar_assimilation_wave, stellar_assimilation_total_waves])
			enemies_reshuffled.emit()
			action_order_changed.emit()
			stellar_assimilation_wave_advanced.emit(stellar_assimilation_wave, stellar_assimilation_total_waves)
			return false
		else:
			phase = Phase.VICTORY
			log_message("🎉 Победа в Звёздной ассимиляции!")
			battle_ended.emit(true)
			return true
	elif battle_mode.begins_with("candy_party_") and get_living_enemies().is_empty():
		if candy_party_wave < candy_party_total_waves:
			candy_party_wave += 1
			_reset_cycle_av_for_new_wave()
			enemies.clear()
			var next_enemies := CandyPartyManager.get_wave_enemies(candy_party_level, candy_party_wave)
			for e in next_enemies:
				_apply_admin_enemy_hp_multiplier(e)
				enemies.append(e)
			if candy_party_level == 2:
				CandyPartyManager.apply_stage2_wave_starting_dots(self, enemies)
			log_message("🍬 Конфетная вечеринка: Волна %d из %d началась!" % [candy_party_wave, candy_party_total_waves])
			enemies_reshuffled.emit()
			action_order_changed.emit()
			candy_party_wave_advanced.emit(candy_party_wave, candy_party_total_waves)
			candy_party_state_changed.emit(CandyPartyManager.get_hud_state(self))
			return false
		else:
			phase = Phase.VICTORY
			log_message("🎉 Победа в «Конфетной вечеринке Сары» (Этап %d) за %d циклов!" % [candy_party_level, get_current_cycles()])
			battle_ended.emit(true)
			return true
	elif battle_mode == "fiction" or (battle_mode == "test_env" and TeamConfig.test_submode == "fiction"):
		# В Вымысле победа засчитывается, когда резерв исчерпан И на поле никого не осталось
		if fiction_max_pool == 0 and get_living_enemies().is_empty():
			phase = Phase.VICTORY
			var total_count: int = TeamConfig.test_fiction_count if (battle_mode == "test_env") else 15
			var e_name: String = "Тест Солдат" if (battle_mode == "test_env") else "Солдат Пустоты"
			log_message("Победа в Чистом вымысле! Все %d %s уничтожены!" % [total_count, e_name])
			battle_ended.emit(true)
			return true
	else:
		if get_living_enemies().is_empty():
			phase = Phase.VICTORY
			log_message("Победа!")
			battle_ended.emit(true)
			return true
			
	return false

func can_player_act() -> bool:
	if beel_phase2_cinematic_frozen:
		return false
	if LevelManager.is_tutorial and phase == Phase.RUNNING and current_unit != null and current_unit.is_ally:
		return true
	return _waiting_for_player and phase == Phase.RUNNING

func player_basic_attack(target: CombatUnit) -> void:
	if not can_player_act() or current_unit == null:
		return
	if current_unit.id == "sicir" and int(current_unit.get_meta("sicir_collector_stacks", 0)) >= 1:
		player_enhanced_basic(target)
		return
	if current_unit.id == "satomi" and SatomiAbilities.is_in_antimatter_burst(current_unit):
		player_enhanced_basic(target)
		return
	if current_unit.id == "jeff_light_devourer" and JeffLightDevourerAbilities.has_active_listener(self):
		player_enhanced_basic(target)
		return
	action_hit_enemies.clear()
	_waiting_for_player = false
	if battle_recorder != null:
		battle_recorder.record_player_action(current_unit, "basic", target)
	# --- ИЗОЛЯЦИЯ: Срез изменений от других союзников ---
	var is_rimes := current_unit.id == "rimes"
	if not is_rimes:
		capture_isolation_snapshot()
		
	_execute_basic_attack(current_unit, target)
	
	if not is_rimes:
		restore_isolation_snapshot()
		
	_end_turn(current_unit)

func player_enhanced_basic(target: CombatUnit) -> void:
	if not can_player_act() or current_unit == null:
		return
	if battle_recorder != null and not (current_unit.id == "satomi" and int(current_unit.get_meta("satomi_burst_hit_step", 0)) > 0):
		battle_recorder.record_player_action(current_unit, "enhanced_basic", target)
	if not (current_unit.id == "satomi" and int(current_unit.get_meta("satomi_burst_hit_step", 0)) > 0):
		current_attack_action_id += 1
		
	if current_unit.id == "isaac_admin":
		action_hit_enemies.clear()
		_waiting_for_player = false
		start_attack_action()
		IsaacAdminAbilities.execute_enhanced_basic(current_unit, target, self)
		finish_attack_action()
		_end_turn(current_unit)
		return
	if current_unit.id == "shoji_swan":
		action_hit_enemies.clear()
		_waiting_for_player = false
		start_attack_action()
		ShojiSwanAbilities.execute_enhanced_basic(current_unit, target, self)
		finish_attack_action()
		_end_turn(current_unit)
		return
	if current_unit.id == "lenskaya_antimatter":
		action_hit_enemies.clear()
		_waiting_for_player = false
		start_attack_action()
		LenskayaAntimatterAbilities.execute_enhanced_basic(current_unit, target, self)
		finish_attack_action()
		_end_turn(current_unit)
		return
	if current_unit.id == "velzebul":
		action_hit_enemies.clear()
		_waiting_for_player = false
		start_attack_action()
		VelzebulAbilities.execute_enhanced_basic(current_unit, target, self)
		finish_attack_action()
		_end_turn(current_unit)
		return
	if current_unit.id == "lenskaya_sky_guardian":
		action_hit_enemies.clear()
		_waiting_for_player = false
		_last_attacker = current_unit
		start_attack_recording(current_unit)
		start_attack_action()
		LenskayaSkyGuardianAbilities.execute_enhanced_basic(current_unit, target, self)
		finish_attack_action()
		finish_attack_recording(current_unit)
		_end_turn(current_unit)
		return
	if current_unit.id == "sara_harbinger":
		action_hit_enemies.clear()
		_waiting_for_player = false
		_last_attacker = current_unit
		start_attack_recording(current_unit)
		start_attack_action()
		SaraHarbingerAbilities.execute_enhanced_basic(current_unit, target, self)
		finish_attack_action()
		finish_attack_recording(current_unit)
		_end_turn(current_unit)
		return
	if current_unit.id == "satomi":
		if not SatomiAbilities.is_in_antimatter_burst(current_unit):
			log_message("Усиленная базовая атака Сатоми доступна только в состоянии «Выброс антиматерии»!")
			return
		var sat_step: int = int(current_unit.get_meta("satomi_burst_hit_step", 0))
		_waiting_for_player = false
		_last_attacker = current_unit
		if sat_step == 0:
			action_hit_enemies.clear()
			start_attack_recording(current_unit)
			start_attack_action()
		var finished: bool = SatomiAbilities.execute_enhanced_basic_step(current_unit, target, self)
		if finished:
			_on_basic_attack_completed(current_unit)
			finish_attack_action()
			finish_attack_recording(current_unit)
			_end_turn(current_unit)
		else:
			unit_updated.emit(current_unit)
			_waiting_for_player = true
			turn_started.emit(current_unit)
		return
	if current_unit.id == "jeff_light_devourer":
		action_hit_enemies.clear()
		_waiting_for_player = false
		_last_attacker = current_unit
		start_attack_recording(current_unit)
		start_attack_action()
		JeffLightDevourerAbilities.execute_enhanced_basic(current_unit, target, self)
		finish_attack_action()
		finish_attack_recording(current_unit)
		_end_turn(current_unit)
		return
	if current_unit.id == "musienko_light_devourer":
		action_hit_enemies.clear()
		_waiting_for_player = false
		_last_attacker = current_unit
		start_attack_recording(current_unit)
		start_attack_action()
		MusienkoLightDevourerAbilities.execute_basic_attack(current_unit, target, self)
		finish_attack_action()
		finish_attack_recording(current_unit)
		_end_turn(current_unit)
		return
	if current_unit.id == "sicir":
		action_hit_enemies.clear()
		_waiting_for_player = false
		start_attack_action()
		SicirAbilities.execute_enhanced_basic(current_unit, target, self)
		finish_attack_action()
		_end_turn(current_unit)
		return
	if current_unit.id != ArseniyAbilities.ID:
		return
	if not ArseniyAbilities.is_new_development(current_unit):
		log_message("Усиленная атака доступна только в «Новой разработке»!")
		return
	_waiting_for_player = false
	start_attack_action()
	ArseniyAbilities.execute_enhanced_basic(current_unit, target, self)
	finish_attack_action()
	_end_turn(current_unit)

func player_skill(target: CombatUnit, extra_targets: Array = []) -> void:
	if not can_player_act() or current_unit == null:
		return
	if current_unit.id == "satomi" and not SatomiAbilities.can_use_skill_q(current_unit):
		log_message("Навыки Сатоми заблокированы в состоянии «Выброс антиматерии»!")
		return
	if current_unit.id == "musienko_light_devourer" and not MusienkoLightDevourerAbilities.can_use_skill_q(current_unit, self):
		log_message("Недостаточно Зеро для Навыка Q Мусиенко • Пожирателя света (нужно 30 Зеро)!")
		return
	if current_unit.id == "danil_light_devourer" and not DanilLightDevourerAbilities.can_use_skill_q(current_unit, self):
		log_message("Недостаточно Зеро для Навыка Q Данила • Пожирателя света (нужно 30 Зеро)!")
		return
	if current_unit.id == "sicir":
		var debt := int(current_unit.get_meta("sicir_debt_stacks", 0))
		if debt < 4:
			log_message("Недостаточно Долга (%d/4) для Навыка Q Сицир!" % debt)
			return
		if battle_recorder != null:
			battle_recorder.record_player_action(current_unit, "skill", target)
		SicirAbilities.execute_skill_q(current_unit, self)
		unit_updated.emit(current_unit)
		_waiting_for_player = true
		turn_started.emit(current_unit)
		return

	if battle_recorder != null:
		battle_recorder.record_player_action(current_unit, "skill", target)
	var costs_sp := true
	if current_unit.id == ArseniyAbilities.ID and not ArseniyAbilities.skill_q_costs_sp(current_unit):
		costs_sp = false
	elif current_unit.id == KaoriAbilities.ID and target == (current_unit.get_meta("e_shuriken_target") if current_unit.has_meta("e_shuriken_target") else null):
		costs_sp = false
	elif current_unit.id == "dasha" and current_unit.has_meta("overload_turns") and int(current_unit.get_meta("overload_turns", 0)) > 0:
		costs_sp = false
	elif current_unit.id == "isaac" and int(current_unit.get_meta("isaac_theory_stacks", 0)) >= 8:
		# Е2: Усиленный Навык Q Айзека не тратит очки навыков
		if current_unit.eidolon >= 2:
			costs_sp = false
	elif current_unit.id == "joan_spirit":
		costs_sp = false
	elif current_unit.id == "musienko_light_devourer":
		costs_sp = false
	elif current_unit.id == "danil_light_devourer":
		costs_sp = false
	elif current_unit.id == "dotseva" and int(current_unit.get_meta("dotseva_fog_turns", 0)) > 0:
		costs_sp = false
	elif current_unit.id == "matvey_admin":
		costs_sp = false
	elif current_unit.id == "lenskaya_admin":
		costs_sp = false
	elif current_unit.id == "rimes_admin":
		costs_sp = false
	elif current_unit.id == "dotseva_crimson_tears" and bool(current_unit.get_meta("doceva_tears_zone_active", false)):
		costs_sp = false
	elif current_unit.id == "lenskaya_antimatter" and String(current_unit.get_meta("lenskaya_am_stance", "none")) != "none":
		costs_sp = false
	elif current_unit.id == "rimes_ascension":
		costs_sp = false
	elif current_unit.id == "matvey_sky_guardian" and bool(current_unit.get_meta("enhanced_skill_q_ready", false)):
		costs_sp = false
	elif current_unit.id == "kaori_sky_guardian":
		costs_sp = false
	elif current_unit.id == "dotseva_sky_guardian":
		costs_sp = false

	if costs_sp and skill_points < 1:
		log_message("Недостаточно ОН!")
		return

	_waiting_for_player = false
	if costs_sp:
		_spend_skill_points(1)
		
	if current_unit.get_meta("light_cone_id", "") == "lullaby":
		gain_energy_with_err(current_unit, 5.0)
		
	if current_unit.get_meta("light_cone_id", "") == "vitality":
		heal_unit(current_unit, current_unit.stats.max_hp * 0.10)
		log_message("Конус Живучесть: %s восстановил 10%% ХП." % current_unit.display_name)

	if current_unit.get_meta("light_cone_id", "") == "behind_the_curtains" and is_antimatter_member(current_unit):
		current_unit.set_meta("btc_err_turns", 2)
		current_unit.set_meta("btc_err_skip_tick", true)
		log_message("🎭 «Выход из-за кулис»: %s использовал Навык Q -> ВЭ +10%% на 2 хода!" % current_unit.display_name)

	if battle_mode == "dungeon_kitchens" and current_unit.is_ally:
		heal_unit(current_unit, current_unit.stats.max_hp * 0.12)
		current_unit.set_meta("dungeon_kitchens_atk_turns", 1)
		current_unit.set_meta("dungeon_kitchens_atk_skip_tick", true)
		log_message("🍳 Аномалия «Световой резонанс»: %s восстановил 12%% макс. ХП и получил +20%% СА на 1 ход!" % current_unit.display_name)

	var is_rimes := current_unit.id == "rimes"
	if not is_rimes:
		capture_isolation_snapshot()

	action_hit_enemies.clear()
	set_meta("current_attack_type", "skill_q")
	_execute_skill(current_unit, target, extra_targets)
	set_meta("current_attack_type", "")
	
	if not is_rimes:
		restore_isolation_snapshot()
	
	_end_turn(current_unit)

func player_skill_e(target: CombatUnit) -> void:
	if not can_player_act() or current_unit == null:
		return
	
	if current_unit.id == "rimes":
		var other_allies_alive := false
		for ally in allies:
			if ally.is_alive() and ally != current_unit:
				other_allies_alive = true
				break
		if not other_allies_alive:
			log_message("Нельзя использовать Навык E: на поле боя нет других живых союзников!")
			return
		
	if battle_recorder != null:
		battle_recorder.record_player_action(current_unit, "skill_e", target)
	var costs_sp := 2
	if current_unit.id == KaoriAbilities.ID and target == (current_unit.get_meta("e_shuriken_target") if current_unit.has_meta("e_shuriken_target") else null):
		costs_sp = 0
	elif current_unit.id == "dasha":
		costs_sp = 2
	elif current_unit.id == ShojiAbilities.ID or current_unit.id == "rimes_admin":
		costs_sp = 1
	elif current_unit.id == "dotseva": # <--- ДОБАВЛЕНО: Доцева в Тумане тратит только 1 ОН
		var in_fog := int(current_unit.get_meta("dotseva_fog_turns", 0)) > 0
		costs_sp = 1 if in_fog else 2
	elif current_unit.id == "naama":
		if current_unit.get_meta("naama_e4_free_skill", false):
			costs_sp = 0
		else:
			costs_sp = 2
	elif current_unit.id == "lenskaya": # <--- ДОБАВИТЬ ЭТО ДЛЯ ЛЕНСКОЙ
		costs_sp = 1
	elif current_unit.id == "rimes":
		costs_sp = 2
	elif current_unit.id == "musienko":
		if current_unit.has_meta("musienko_annihilation_active"):
			log_message("Навык E заблокирован в состоянии «Аннигиляции бытия»!")
			return
		costs_sp = 2
	elif current_unit.id == "valramors":
		costs_sp = 1
	elif current_unit.id == "joan_spirit":
		var e_cost := 3 if current_unit.eidolon >= 1 else 4
		var regrets := int(current_unit.get_meta("joan_regret", 0))
		if regrets < e_cost:
			log_message("Недостаточно зарядов «Сожаления» (%d/%d)!" % [regrets, e_cost])
			return
		costs_sp = 0
	elif current_unit.id == "isaac_admin":
		costs_sp = 1
	elif current_unit.id == "sara_admin":
		costs_sp = 1
	elif current_unit.id == "shoji_swan":
		costs_sp = 1
	elif current_unit.id == "katarina":
		costs_sp = 2
	elif current_unit.id == "dotseva_crimson_tears":
		costs_sp = 2
	elif current_unit.id == "lenskaya_antimatter":
		var stance: String = String(current_unit.get_meta("lenskaya_am_stance", "none"))
		costs_sp = 2 if stance == "none" else 0
	elif current_unit.id == "velzebul":
		var is_enh: bool = bool(current_unit.get_meta("velzebul_e_enhanced", false))
		costs_sp = 1 if is_enh else 2
	elif current_unit.id == "lenskaya_sky_guardian":
		var e1_free := current_unit.eidolon >= 1 and not current_unit.has_meta("lenskaya_e1_used")
		costs_sp = 1 if e1_free else 2
	elif current_unit.id == "rimes_ascension":
		var has_trace_1: bool = bool(current_unit.get_meta("trace_1_unlocked", false))
		costs_sp = 1 if has_trace_1 else 2
	elif current_unit.id == "sanguinia":
		costs_sp = 2
	elif current_unit.id == "matvey_sky_guardian":
		if not bool(current_unit.get_meta("memosprites_summoned", false)):
			log_message("Навык E Матвея недоступен: Духи Памяти не призваны!")
			return
		costs_sp = 0
	elif current_unit.id == "sicir":
		costs_sp = SicirAbilities.get_skill_e_cost(current_unit, self)
	elif current_unit.id == "mikhail":
		if not MikhailAbilities.can_use_skill_e(self):
			log_message("Навык E Михаила доступен только при активации связи «Предвестники войны» [2] и выше!")
			return
		costs_sp = 2
	elif current_unit.id == "satomi":
		if not SatomiAbilities.can_use_skill_e(current_unit):
			log_message("Навык E Сатоми отключён или заблокирован в состоянии «Выброс антиматерии»!")
			return
		costs_sp = 0
	elif current_unit.id == "musienko_light_devourer":
		if not MusienkoLightDevourerAbilities.can_use_skill_e(current_unit, self):
			log_message("Недостаточно Зеро для Навыка E Мусиенко • Пожирателя света (нужно 45 Зеро)!")
			return
		costs_sp = 0
	elif current_unit.id == "dotseva_sky_guardian":
		if skill_points < 2:
			log_message("Недостаточно ОН!")
			return
		costs_sp = 0

	if skill_points < costs_sp:
		log_message("Недостаточно ОН!")
		return
		
	_waiting_for_player = false
	if costs_sp > 0:
		_spend_skill_points(costs_sp)
		
	if current_unit.get_meta("light_cone_id", "") == "lullaby":
		gain_energy_with_err(current_unit, 5.0)
		
	if current_unit.get_meta("light_cone_id", "") == "vitality":
		heal_unit(current_unit, current_unit.stats.max_hp * 0.10)

	if battle_mode == "dungeon_kitchens" and current_unit.is_ally:
		heal_unit(current_unit, current_unit.stats.max_hp * 0.12)
		current_unit.set_meta("dungeon_kitchens_atk_turns", 1)
		current_unit.set_meta("dungeon_kitchens_atk_skip_tick", true)
		log_message("🍳 Аномалия «Световой резонанс»: %s восстановил 12%% макс. ХП и получил +20%% СА на 1 ход!" % current_unit.display_name)
	
	if current_unit.get_meta("light_cone_id", "") == "perfect_metamorphosis":
		var current_stacks := int(current_unit.get_meta("meta_spd_stacks", 0))
		if current_stacks < 3:
			current_unit.set_meta("meta_spd_stacks", current_stacks + 1)
			current_unit.add_speed_modifier(0.0, 6.0) # +6 Скорости flat
			log_message("🦋 Конус «Метаморфоз»: Скорость %s повышена на +6 ед. (стаки: %d/3)!" % [current_unit.display_name, current_stacks + 1])
			
	# --- ИЗОЛЯЦИЯ: Срез изменений от других союзников ---
	var is_rimes := current_unit.id == "rimes"
	if not is_rimes:
		capture_isolation_snapshot()
		
	# Конус Падения мира: использование навыка E накладывает Проявление Гнева на 3 хода
	if current_unit.get_meta("light_cone_id", "") == "inevitable_fall":
		current_unit.set_meta("inevitable_fall_wrath_turns", 3)
		current_unit.set_meta("inevitable_fall_wrath_skip_tick", true)
		log_message("Конус «Падение мира неизбежно»: На %s наложен статус «Проявление Гнева» на 3 хода." % current_unit.display_name)

	var _had_beel_curse_e: bool = current_unit != null and int(current_unit.get_meta("beel_curse_e_turns", 0)) > 0
	action_hit_enemies.clear()
	set_meta("current_attack_type", "skill_e")
	_execute_skill_e(current_unit, target)
	set_meta("current_attack_type", "")
	if _had_beel_curse_e and current_unit != null:
		for _be in enemies:
			if _be != null and _be.is_alive() and _be.id == "beelzebub_devourer":
				BeelzebubDevourerBoss.trigger_curse_e_counter(_be, current_unit, self)
				break
	
	if not is_rimes:
		restore_isolation_snapshot()

	if current_unit.id == "matvey_sky_guardian":
		_waiting_for_player = true
		turn_started.emit(current_unit)
		return

	_end_turn(current_unit)
	if current_unit.id == "naama" and current_unit.get_meta("naama_e4_free_skill", false):
		current_unit.set_meta("naama_e4_free_skill", false)

# НОВАЯ МЕХАНИКА: Добавление ультимейта в моментальную очередь
func queue_ultimate(unit: CombatUnit) -> void:
	if not unit.is_ally or not unit.is_alive():
		return
	if int(unit.get_meta("beel_starvation_turns", 0)) > 0:
		log_message("🩸 %s не может использовать Сверхспособность под статусом «Голодание»!" % unit.display_name)
		return
	if unit.statuses != null and (unit.statuses.skip_next_turn or unit.statuses.break_status in ["freeze", "imprisonment", "entanglement"]):
		log_message("⛔ %s не может использовать Сверхспособность под эффектом контроля!" % unit.display_name)
		return
	if bool(unit.get_meta("charmed_by_naama", false)):
		log_message("💋 %s не может использовать Сверхспособность под «Очарованием Наамы»!" % unit.display_name)
		return
	if unit in ult_queue or active_ult_unit == unit:
		return
	
	# След 3 Арсения Админа: Если союзник тратит > 200 Энергии на ульту
	var ars := get_arseniy_admin_unit()
	if ars and ars.is_alive() and unit.max_energy > 200.0:
		for enemy in get_living_enemies():
			enemy.set_meta("arseniy_trace3_vuln_turns", 3)
			enemy.set_meta("arseniy_trace3_vuln_skip_tick", true)
		log_message("⚡ След 3 Арсения: Потрачено >200 Энергии! Все враги получают +30% уязвимости ко всему урону на 3 хода.")
	# ИСПРАВЛЕНО: Если это Арсений и он НЕ в «Новой разработке» — не даем ультовать,
	# сохраняя ему 100% энергии для последующей активации Навыка E
	if unit.id == "arseniy" and not ArseniyAbilities.is_new_development(unit):
		log_message("⚡ %s не находится в «Новой разработке»! Сверхспособность удержана на 100%% энергии." % unit.display_name)
		return # Выходим без сброса энергии и постановки в очередь
		
	var recast_window := int(unit.get_meta("ult_recast_window", 0))
	var costs_energy := true
	if unit.id == KaoriAbilities.ID and recast_window > 0:
		costs_energy = false
		
	if unit.id == "joan_spirit":
		var in_spirit: bool = bool(unit.get_meta("joan_spirit_form", false))
		var wishes: int = int(unit.get_meta("joan_last_wish", 0))
		var required: int = 8 if in_spirit else 12
		if wishes < required:
			return
		# Немедленно списываем стаки Желаний при постановке в очередь ульты
		if not in_spirit:
			unit.set_meta("joan_last_wish", 0)
			unit.energy = 0.0
		else:
			unit.set_meta("joan_last_wish", maxi(0, wishes - 8))
			unit.energy = float(unit.get_meta("joan_last_wish", 0))
		unit_updated.emit(unit)
		costs_energy = false
		
	if unit.id == "satomi" and not SatomiAbilities.can_use_ultimate(unit):
		log_message("Сверхспособность Сатоми заблокирована в состоянии «Выброс антиматерии»!")
		return
	if unit.id == "velzebul":
		var hearts: int = int(unit.get_meta("velzebul_sinful_hearts", 0))
		if hearts < 4:
			log_message("Сверхспособность Вельзевул заблокирована: требуется собрать 4 Грешных сердца (сейчас: %d/4)!" % hearts)
			return

	if unit.id == "rimes_ascension":
		var crescendo: float = float(unit.get_meta("crescendo_stacks", 0.0))
		if crescendo < 100.0:
			log_message("Сверхспособность Раймса заблокирована: требуется 100%% Крещендо (сейчас: %.0f%%)!" % crescendo)
			return
		costs_energy = false

	if LevelManager.is_tutorial and costs_energy and unit.energy < unit.max_energy:
		unit.energy = unit.max_energy

	if costs_energy and unit.energy < unit.max_energy:
		return 
		
	# След 2 Вельзевул: Временные 80 Зеро при ультимейте союзника Антиматерии
	var velz_ref := get_velzebul_unit()
	if velz_ref != null and velz_ref.is_alive() and unit.id != "velzebul" and is_antimatter_member(unit):
		add_xaeroh(80)
		unit.set_meta("temp_velzebul_zero", 80)
		log_message("🩸 След 2 Вельзевул: %s временно получает +80 Зеро на время Сверхспособности!" % unit.display_name)

	if costs_energy:
		unit.spend_energy(unit.max_energy)
		
	for ally in allies:
		if ally.is_alive() and ally != unit and ally.get_meta("light_cone_id", "") == "touch_waking_world":
			var energy_gain := ally.max_energy * 0.08
			gain_energy_with_err(ally, energy_gain)
			log_message("Конус «Коснись...»: %s получил %d энергии за ульт союзника." % [ally.display_name, int(energy_gain)])
		
	if unit.get_meta("light_cone_id", "") == "medical_smell":
		unit.set_meta("medical_smell_healing_turns", 2)
		
	if unit.get_meta("light_cone_id", "") == "archive" and costs_energy:
		unit.statuses.self_atk_buff_percent += 0.30
		unit.set_meta("archive_buff_turns", 2)
		log_message("Конус Архив: СА %s повышена на 30%% на 2 хода!" % unit.display_name)
	
	action_hit_enemies.clear()
	ult_queue.append(unit)
	log_message("⚡ Сверхспособность %s поставлена в очередь!" % unit.display_name)
	
	if _waiting_for_player:
		_waiting_for_player = false
		
	if not _is_processing_ult_queue and not _is_moon_maiden_acting:
		_process_ult_queue()
		
# НОВАЯ МЕХАНИКА: Пошаговая обработка прерываний из очереди Сверхспособностей
func _process_ult_queue() -> void:
	if _is_processing_ult_queue:
		return
		
	_is_processing_ult_queue = true
	
	while not ult_queue.is_empty():
		if phase != Phase.RUNNING:
			ult_queue.clear()
			_is_processing_ult_queue = false
			active_ult_unit = null
			ult_queue_finished.emit()
			return
			
		var unit: CombatUnit = ult_queue.pop_front()
		active_ult_unit = unit
		current_attack_action_id += 1
		log_message("⚡ Активация Сверхспособности %s из очереди!" % unit.display_name)
		
		var target: CombatUnit = null
		if unit.has_meta("ult_target"):
			target = unit.get_meta("ult_target")
			unit.remove_meta("ult_target")
			
		# 1. СНАЧАЛА воспроизводится кат-сцена Сверхспособности персонажа
		ultimate_started.emit(unit)
		var cutin_watchdog := 5.0
		while has_meta("is_playing_ult_cutin") and bool(get_meta("is_playing_ult_cutin")):
			if not is_inside_tree() or not get_tree() or cutin_watchdog <= 0.0:
				remove_meta("is_playing_ult_cutin")
				break
			await get_tree().create_timer(0.05).timeout
			cutin_watchdog -= 0.05
		
		# 2. И только ПОТОМ, после кат-сцены — выбор цели (если Сверхспособность требует цели)
		var requires_target := unit.id in [
			"arseniy", "pusenkov", "kaori", "shoji", "vika", "rimes",
			"isaac", "musienko", "joan", "valramors", "arseniy_admin",
			"katarina", "isaac_admin", "lenskaya_sky_guardian", "marina",
			"sara_admin", "naama", "sanguinia", "lenskaya", "velzebul",
			"dasha", "dasha_admin", "danill", "milena", "dotseva",
			"dotseva_crimson_tears", "rimes_ascension", "dyad", "pusenkov_sky_guardian",
			"dotseva_sky_guardian", "naama_light_devourer", "danil_light_devourer", "matvey_admin", "lenskaya_admin", "rimes_admin"
		] or (unit.id == "lenskaya_antimatter" and String(unit.get_meta("lenskaya_am_ult_choice", "supernova")) == "supernova") or (unit.id == "matvey_sky_guardian" and bool(unit.get_meta("memosprites_summoned", false)))
		if requires_target and target == null:
			set_meta("is_selecting_ult_target", true)
			ult_targeting_requested.emit(unit)
			
			while has_meta("is_selecting_ult_target") and get_meta("is_selecting_ult_target"):
				if not is_inside_tree() or not get_tree():
					break
				if get_tree() and not TeamConfig.is_test_mode_battle:
					await get_tree().create_timer(0.1).timeout
				else:
					break
				
			if unit.has_meta("ult_target"):
				target = unit.get_meta("ult_target")
				unit.remove_meta("ult_target")
		
		# Защитная подстраховка: если цель не выбрана, но ультимейт направленный
		if requires_target and target == null:
			if unit.id == "dotseva_sky_guardian":
				target = DotsevaSkyGuardianAbilities.pick_best_ally(unit, self)
			elif unit.id == "naama_light_devourer":
				target = NaamaLightDevourerAbilities.pick_best_ult_target(unit, self)
			else:
				var fallback_enemies := get_living_enemies()
				if not fallback_enemies.is_empty():
					target = fallback_enemies[0]
		
		# 3. Выполнение Сверхспособности
		_execute_ultimate(unit, target)
		
		if unit.has_meta("lenskaya_am_e6_followup_ult") and bool(unit.get_meta("lenskaya_am_e6_followup_ult", false)):
			unit.remove_meta("lenskaya_am_e6_followup_ult")
			lenskaya_am_followup_ult_requested.emit(unit)
		
		check_joan_talent_trigger()
		
		# ИСПРАВЛЕНО: Вызываем проверку конуса ЗДЕСЬ — внутри цикла для ультующего героя!
		evaluate_feel_my_presence(unit)
		
		if unit.has_meta("milena_e1_res_pen"):
			unit.remove_meta("milena_e1_res_pen")
		
		unit_updated.emit(unit)
		if target:
			unit_updated.emit(target)
			
		if is_inside_tree() and get_tree() and not TeamConfig.is_test_mode_battle:
			await get_tree().create_timer(0.6).timeout
		active_ult_unit = null
		
	_is_processing_ult_queue = false
	ult_queue_finished.emit()
	active_ult_unit = null
	
	var _is_auto_special_unit: bool = current_unit != null and current_unit.id in ["moon_maiden", "jeff_chorus_event", "sanguinia_prep", "sanguinia_settlement"]
	if current_unit and current_unit.is_ally and not _is_auto_special_unit and phase == Phase.RUNNING:
		if current_unit is Memosprite:
			_waiting_for_player = bool(current_unit.has_meta("ego_ready_for_reality"))
		else:
			_waiting_for_player = true 
	
	unit_updated.emit(current_unit)
	ult_queue_finished.emit()
	
func player_ultimate(target: CombatUnit = null) -> void:
	if not can_player_act() or current_unit == null:
		return
	
	var ars_admin := get_arseniy_admin_unit()
	if ars_admin and ars_admin.is_alive() and current_unit.is_ally:
		if current_unit.max_energy > 200.0:
			for enemy in get_living_enemies():
				if enemy.is_alive():
					enemy.set_meta("arseniy_trace3_vuln_turns", 3)
					enemy.set_meta("arseniy_trace3_vuln_skip_tick", true)
			log_message("⚡ След 3 Арсения: %s потратил >200 энергии на Сверхспособность! Все враги получают +30%% уязвимости ко ВСЕМУ урону на 3 хода." % current_unit.display_name)
			
	var recast_window: int = int(current_unit.get_meta("ult_recast_window", 0))
	var costs_energy := true
	if current_unit.id == KaoriAbilities.ID and recast_window > 0:
		costs_energy = false 
		
	if costs_energy and current_unit.energy < current_unit.max_energy:
		log_message("Недостаточно энергии!")
		return
	if current_unit.id == ArseniyAbilities.ID and not ArseniyAbilities.is_new_development(current_unit):
		log_message("Сверхспособность доступна только в «Новой разработке»!")
		return
	if current_unit.id == "satomi" and not SatomiAbilities.can_use_ultimate(current_unit):
		log_message("Сверхспособность Сатоми заблокирована в состоянии «Выброс антиматерии»!")
		return
	_waiting_for_player = false
	if costs_energy:
		current_unit.spend_energy(current_unit.max_energy)
		
	if current_unit.get_meta("light_cone_id", "") == "medical_smell":
		current_unit.set_meta("medical_smell_healing_turns", 2)
		
	if current_unit.get_meta("light_cone_id", "") == "archive" and costs_energy:
		current_unit.statuses.self_atk_buff_percent += 0.30
		current_unit.set_meta("archive_buff_turns", 2)
		log_message("Конус Архив: СА %s повышена на 30%% на 2 хода!" % current_unit.display_name)
		
	_execute_ultimate(current_unit, target)
	_end_turn(current_unit)

func _execute_basic_attack(attacker: CombatUnit, target: CombatUnit) -> void:
	current_attack_action_id += 1
	_last_attacker = attacker
	start_attack_recording(attacker)
	start_attack_action()
	match attacker.id:
		MarinaAbilities.ID:
			var mult := MarinaAbilities.get_basic_multiplier(attacker.eidolon)
			var result := calc_dmg(attacker, target, mult)
			deal_damage(target, result.damage, attacker, attacker.element, result.crit)
			ToughnessSystem.apply_weakness_hit(attacker, target, self)
			ToughnessSystem.on_hit_entanglement(target)
			gain_skill_point()
			gain_energy_with_err(attacker, 20.0)
			log_message("%s — базовая атака по %s: %d%s" % [attacker.display_name, target.display_name, int(result.damage), " (КРИТ!)" if result.crit else ""])
		SaraAbilities.ID:
			SaraAbilities.execute_basic(attacker, target, self)
		ArseniyAbilities.ID:
			if ArseniyAbilities.is_new_development(attacker):
				ArseniyAbilities.execute_enhanced_basic(attacker, target, self)
			else:
				ArseniyAbilities.execute_basic(attacker, target, self)
		PusenkovAbilities.ID:
			var counter: int = attacker.get_meta("basic_counter", 0)
			if counter >= 3:
				var mult: float = 2.30 + 0.30 
				if attacker.eidolon >= 3:
					mult *= 1.20 
					
				var extra_cd: float = attacker.stats.get_effective_crit_dmg(attacker.statuses) + get_extra_crit_dmg(attacker)
				var old_cr: float = attacker.stats.crit_rate
				attacker.stats.crit_rate = 2.0
				
				var res: Dictionary = DamageCalculator.calc_damage(attacker, target, mult, 0.0, true, 0.0, extra_cd)
				attacker.stats.crit_rate = old_cr
				
				var final_dmg: float = float(res.get("damage", 0.0))
				if attacker.eidolon >= 4 and randf() < 0.40:
					final_dmg *= 3.0
					log_message("Эйдолон 4 Кирилла: Сработал тройной урон!")
					
				deal_damage(target, final_dmg, attacker, attacker.element, true)
				ToughnessSystem.apply_weakness_hit(attacker, target, self, 2.0)
				
				if attacker.has_meta("untargetable") and attacker.get_meta("untargetable"):
					attacker.set_meta("untargetable", false)
					log_message("Кирилл провел Усиленную базовую атаку и вышел из состояния Недосягаемости.")
				
				if target.has_meta("dead_or_alive") and target.get_meta("dead_or_alive"):
					target.set_meta("dead_or_alive", false)
					var bonus_mult: float = 3.0
					if attacker.eidolon >= 6:
						bonus_mult += 1.40 
					if attacker.eidolon >= 5:
						bonus_mult *= 1.20 
					var extra_res: Dictionary = calc_dmg(attacker, target, bonus_mult)
					var extra_dmg: float = float(extra_res.get("damage", 0.0))
					deal_damage(target, extra_dmg, attacker, attacker.element, extra_res.crit)
					log_message("Статус «Живым или мёртвым» снят! Враг получил %d доп. урона." % int(extra_dmg))
					
				attacker.set_meta("basic_counter", 0)
				gain_energy_with_err(attacker, 20.0)
				log_message("%s — Усиленная базовая атака по %s: %d (КРИТ!)" % [attacker.display_name, target.display_name, int(final_dmg)])
			else:
				var mult: float = 1.50
				if attacker.eidolon >= 3:
					mult *= 1.20 
					
				var is_doa: bool = target.has_meta("dead_or_alive") and target.get_meta("dead_or_alive")
				var penalty: float = 1.0
				if is_doa:
					if skill_points > 0:
						if attacker.eidolon < 6:
							_spend_skill_points(1) 
					else:
						penalty = 0.30 
						log_message("У Кирилла нет ОН для атак по Живым/Мёртвым! Урон снижен на 70%.")
						
					attacker.set_meta("action_advance_pending", 100.0)
					
				var res: Dictionary = calc_dmg(attacker, target, mult * penalty)
				var normal_dmg: float = float(res.get("damage", 0.0))
				deal_damage(target, normal_dmg, attacker, attacker.element, res.crit)
				ToughnessSystem.apply_weakness_hit(attacker, target, self)
				
				if not is_doa:
					gain_skill_point()
					
				attacker.set_meta("basic_counter", counter + 1)
				gain_energy_with_err(attacker, 20.0)
				log_message("%s — Базовая атака (%d/3) по %s: %d урона." % [attacker.display_name, counter + 1, target.display_name, int(normal_dmg)])
				
		KaoriAbilities.ID:
			var is_enhanced: bool = attacker.get_meta("weakness_concentration", false)
			if is_enhanced:
				var mult: float = 1.50
				if attacker.eidolon >= 3:
					mult *= 1.20 
					
				var extra_efficiency := 0.20
				if attacker.eidolon >= 1:
					extra_efficiency += 0.10
					
				var old_eff := attacker.stats.weakness_efficiency
				attacker.stats.weakness_efficiency += extra_efficiency
				
				var res := calc_dmg(attacker, target, mult)
				deal_damage(target, res.damage, attacker, attacker.element, res.crit)
				ToughnessSystem.apply_weakness_hit(attacker, target, self)
				
				attacker.stats.weakness_efficiency = old_eff
				attacker.set_meta("weakness_concentration", false)
				
				if attacker.eidolon >= 6:
					gain_skill_point()
				
				gain_energy_with_err(attacker, 20.0)
				log_message("%s совершила Усиленную базовую атаку по %s: %d" % [attacker.display_name, target.display_name, int(res.damage)])
			else:
				var mult := 1.0
				if attacker.eidolon >= 3:
					mult *= 1.20
				var res := calc_dmg(attacker, target, mult)
				deal_damage(target, res.damage, attacker, attacker.element, res.crit)
				ToughnessSystem.apply_weakness_hit(attacker, target, self)
				gain_skill_point()
				gain_energy_with_err(attacker, 20.0)
				log_message("%s — Базовая атака по %s: %d" % [attacker.display_name, target.display_name, int(res.damage)])
		"shoji":
			var mult: float = 1.20
			if attacker.eidolon >= 3:
				mult *= 1.20 
				
			if attacker.eidolon >= 1:
				target.set_meta("shoji_fire_res_reduced_turns", 3)
				log_message("Эйдолон 1 Сёдзи: Наложена огненная уязвимость на %s на 3 хода!" % target.display_name)
				
			var res := calc_dmg(attacker, target, mult)
			deal_damage(target, res.damage, attacker, attacker.element, res.crit)
			ToughnessSystem.apply_weakness_hit(attacker, target, self)
			gain_skill_point()
			gain_energy_with_err(attacker, 20.0)
			log_message("%s — Базовая атака по %s: %d" % [attacker.display_name, target.display_name, int(res.damage)])
		"dasha":
			var in_dance: bool = attacker.get_meta("circle_dance", false)
			if in_dance:
				var mult: float = 1.60
				var res := calc_dmg(attacker, target, mult)
				deal_damage(target, res.damage, attacker, attacker.element, res.crit)
				ToughnessSystem.apply_weakness_hit(attacker, target, self, 1.25)
				
				var adjacent := get_adjacent_enemies(target)
				for adj in adjacent:
					var adj_res := calc_dmg(attacker, adj, 0.90)
					deal_damage(adj, adj_res.damage, attacker, attacker.element, adj_res.crit)
					ToughnessSystem.apply_weakness_hit(attacker, adj, self, 0.75)
			else:
				var mult: float = 0.60
				var res := calc_dmg(attacker, target, mult)
				deal_damage(target, res.damage, attacker, attacker.element, res.crit)
				ToughnessSystem.apply_weakness_hit(attacker, target, self)
				gain_skill_point()
				
			gain_energy_with_err(attacker, 20.0)
		"danill":
			var def_val: float = attacker.stats.def
			var stacks: int = int(attacker.get_meta("danill_talent_stacks", 0))
			def_val *= (1.0 + 0.10 * float(stacks))
			
			var mult: float = 0.50 # Занерфлено: 70% -> 50%
			if attacker.eidolon >= 1:
				mult += 0.30 # 80% при Е1
				
			var def_mult := DamageCalculator.calc_def_multiplier(target.stats.def)
			var res := calc_dmg(attacker, target, mult)
			deal_damage(target, res.damage, attacker, attacker.element, res.crit)
			ToughnessSystem.apply_weakness_hit(attacker, target, self)
			gain_skill_point()
			gain_energy_with_err(attacker, 20.0)
			log_message("%s — базовая атака по %s: %d урона от защиты." % [attacker.display_name, target.display_name, int(res.damage)])
		"vika":
			var res := calc_dmg(attacker, target, 0.50)
			deal_damage(target, res.damage, attacker, attacker.element, res.crit)
			ToughnessSystem.apply_weakness_hit(attacker, target, self)
			gain_skill_point()
			gain_energy_with_err(attacker, 20.0)
			log_message("%s — базовая атака по %s: %d урона." % [attacker.display_name, target.display_name, int(res.damage)])
		"dotseva":
			var in_fog := int(attacker.get_meta("dotseva_fog_turns", 0)) > 0
			if in_fog:
				var stacks := int(attacker.get_meta("dotseva_calibration_stacks", 0))
				var living := get_living_enemies()
				
				for enemy in living:
					var res := calc_dmg(attacker, enemy, 0.45)
					var def_mult := DamageCalculator.calc_def_multiplier(enemy.stats.def)
					var res_mult := DamageCalculator.get_res_multiplier(attacker, enemy)
					var total_dmg := float(res.damage) + ((stacks * 40.0) * def_mult * res_mult)
					
					deal_damage(enemy, total_dmg, attacker, attacker.element, res.crit)
					apply_weakness_hit_and_delay(attacker, enemy, self)
					
				gain_energy_with_err(attacker, 20.0)
				log_message("Усиленная базовая атака: %s наносит АоЕ-урон от Калибровки." % attacker.display_name)
			else:
				var res := calc_dmg(attacker, target, 1.10)
				deal_damage(target, res.damage, attacker, attacker.element, res.crit)
				apply_weakness_hit_and_delay(attacker, target, self)
				gain_skill_point()
				gain_energy_with_err(attacker, 20.0)
				log_message("%s — базовая атака по %s: %d урона." % [attacker.display_name, target.display_name, int(res.damage)])
		"milena":
			# ИСПРАВЛЕНО: Безопасное наложение среза через систему словарных дебаффов
			apply_def_reduction(target, "Милена (Базовая)", 0.20, 1)
			
			if attacker.eidolon >= 2:
				target.delay_action(35.0)
				log_message("Э2 Милены: действие %s задержано на 35%%." % target.display_name)
				
			if attacker.eidolon >= 4:
				attacker.advance_action(40.0)
				action_order_changed.emit()
				log_message("Э4 Милены: её собственное действие продвинуто на 40%%.")
				
			gain_skill_point()
			gain_energy_with_err(attacker, 20.0)
			log_message("%s использует базовую атаку на %s: наложен срез защиты −20%% (БЕЗ УРОНА)." % [attacker.display_name, target.display_name])
		"naama":
			NaamaAbilities.execute_basic_attack(attacker, target, self)
		"lenskaya":
			LenskayaAbilities.execute_basic_attack(attacker, target, self)
		"rimes":
			RimesAbilities.execute_basic_attack(attacker, target, self)
		"isaac":
			IsaacAbilities.execute_basic_attack(attacker, target, self)
		"keloist":
			KeloistAbilities.execute_basic_attack(attacker, target, self)
		"musienko":
			MusienkoAbilities.execute_basic_attack(attacker, target, self)
		"joan":
			JoanAbilities.execute_basic_attack(attacker, target, self)
		"jeff":
			JeffAbilities.execute_basic_attack(attacker, target, self)
		"valramors":
			ValramorsAbilities.execute_basic_attack(attacker, target, self)
		"joan_spirit":
			if attacker.get_meta("joan_spirit_form", false) and has_meta("joan_spirit_enhanced_basic_selected"):
				remove_meta("joan_spirit_enhanced_basic_selected")
				JoanSpiritAbilities.execute_enhanced_basic(attacker, target, self)
			else:
				JoanSpiritAbilities.execute_basic_attack(attacker, target, self)
		"isaac_admin":
			var in_hacked := int(attacker.get_meta("isaac_hacked_turns", 0)) > 0
			if in_hacked:
				IsaacAdminAbilities.execute_enhanced_basic(attacker, target, self)
			else:
				IsaacAdminAbilities.execute_basic_attack(attacker, target, self)
		"sara_admin":
			SaraAdminAbilities.execute_basic_attack(attacker, target, self)
		"arseniy_admin":
			ArseniyAdminAbilities.execute_basic_attack(attacker, target, self)
		"dasha_admin":
			DashaAdminAbilities.execute_basic_attack(attacker, target, self)
		"shoji_swan":
			var is_enhanced: bool = bool(attacker.get_meta("shoji_swan_enhanced_basic", false))
			if is_enhanced:
				ShojiSwanAbilities.execute_enhanced_basic(attacker, target, self)
			else:
				ShojiSwanAbilities.execute_basic_attack(attacker, target, self)
		"katarina":
			KatarinaAbilities.execute_basic_attack(attacker, target, self)
		"dotseva_crimson_tears":
			DotsevaCrimsonTearsAbilities.execute_basic_attack(attacker, target, self)
		"lenskaya_antimatter":
			if String(attacker.get_meta("lenskaya_am_stance", "none")) in ["keeper", "warrior"]:
				LenskayaAntimatterAbilities.execute_enhanced_basic(attacker, target, self)
			else:
				LenskayaAntimatterAbilities.execute_basic_attack(attacker, target, self)
		"velzebul":
			if bool(attacker.get_meta("velzebul_in_offering", false)):
				VelzebulAbilities.execute_enhanced_basic(attacker, target, self)
			else:
				VelzebulAbilities.execute_basic_attack(attacker, target, self)
		"marina_sky_guardian":
			MarinaSkyGuardianAbilities.execute_basic_attack(attacker, target, self)
		"lenskaya_sky_guardian":
			if int(attacker.get_meta("lenskaya_enhanced_basic_turns", 0)) > 0:
				LenskayaSkyGuardianAbilities.execute_enhanced_basic(attacker, target, self)
			else:
				LenskayaSkyGuardianAbilities.execute_basic_attack(attacker, target, self)
		"rimes_ascension":
			RimesAscensionAbilities.execute_basic_attack(attacker, target, self)
		"sanguinia":
			SanguiniaAbilities.execute_basic_attack(attacker, target, self)
		"sara_harbinger":
			SaraHarbingerAbilities.execute_basic_attack(attacker, target, self)
		"satomi":
			if SatomiAbilities.is_in_antimatter_burst(attacker):
				SatomiAbilities.execute_enhanced_basic(attacker, target, self)
			else:
				SatomiAbilities.execute_basic_attack(attacker, target, self)
		"jeff_light_devourer":
			if JeffLightDevourerAbilities.has_active_listener(self):
				JeffLightDevourerAbilities.execute_enhanced_basic(attacker, target, self)
			else:
				JeffLightDevourerAbilities.execute_basic_attack(attacker, target, self)
		"musienko_light_devourer":
			MusienkoLightDevourerAbilities.execute_basic_attack(attacker, target, self)
		"naama_light_devourer":
			NaamaLightDevourerAbilities.execute_basic_attack(attacker, target, self)
		"danil_light_devourer":
			DanilLightDevourerAbilities.execute_basic_attack(attacker, target, self)
		"matvey_sky_guardian":
			MatveySkyGuardianAbilities.execute_basic_attack(attacker, target, self)
		"matvey_admin":
			MatveyAdminAbilities.execute_basic_attack(attacker, target, self)
		"lenskaya_admin":
			LenskayaAdminAbilities.execute_basic_attack(attacker, target, self)
		"rimes_admin":
			RimesAdminAbilities.execute_basic_attack(attacker, target, self)
		"kaori_sky_guardian":
			KaoriSkyGuardianAbilities.execute_basic_attack(attacker, target, self)
		"pusenkov_sky_guardian":
			PusenkovSkyGuardianAbilities.execute_basic_attack(attacker, target, self)
		"dyad":
			DyadAbilities.execute_basic_attack(attacker, target, self)
		"sicir":
			var sicir_col := int(attacker.get_meta("sicir_collector_stacks", 0))
			if sicir_col >= 1:
				SicirAbilities.execute_enhanced_basic(attacker, target, self)
			else:
				SicirAbilities.execute_basic_attack(attacker, target, self)
		"mikhail":
			MikhailAbilities.execute_basic_attack(attacker, target, self)
		"dotseva_sky_guardian":
			DotsevaSkyGuardianAbilities.execute_basic_attack(attacker, target, self)
			
			
	finish_attack_action()
	# --- ПЕРЕХВАТ ТАЛАНТА ДЖЕФФА ПРИ АТАКАХ СОЮЗНИКОВ ---
	if attacker.id != "jeff" and attacker.is_ally:
		var jeff := get_jeff_unit()
		if jeff and jeff.is_alive() and jeff.get_meta("jeff_make_noise_active", false):
			jeff.set_meta("jeff_make_noise_active", false)
			JeffAbilities.trigger_talent_fua(jeff, target, self)
	_on_basic_attack_completed(attacker)
	finish_attack_recording(attacker)
		
func _execute_skill(attacker: CombatUnit, target: CombatUnit, extra_targets: Array = []) -> void:
	current_attack_action_id += 1
	_last_attacker = attacker
	start_attack_recording(attacker)
	start_attack_action()

	# Сет: Дитя умирающих звёзд (4 части: Навык Q дает +5 Зеро при Антиматерии 1)
	if attacker != null and attacker.has_meta("set_dying_stars_child_4") and get_antimatter_count() >= 1:
		add_xaeroh(5)
		log_message("🌌 [Дитя умирающих звёзд] %s восстанавливает +5 Зеро от Навыка Q!" % attacker.display_name)
	match attacker.id:
		MarinaAbilities.ID:
			var living := get_living_enemies()
			for enemy in living:
				# Условие >50% ХП вырезано по ребалансу, передаем всегда false
				var mult := MarinaAbilities.get_skill_multiplier(attacker.eidolon, false)
				var result := calc_dmg(attacker, enemy, mult)
				deal_damage(enemy, result.damage, attacker, attacker.element, result.crit)
				apply_weakness_hit_and_delay(attacker, enemy)
				ToughnessSystem.on_hit_entanglement(enemy)
				log_message("Навык Q: %d урона по %s%s" % [int(result.damage), enemy.display_name, " (КРИТ!)" if result.crit else ""])
				if attacker.eidolon >= 6:
					MarinaAbilities.apply_suppression(enemy, 1, 2)
			gain_energy_with_err(attacker, 30.0)
			_update_marina_e4()
		SaraAbilities.ID:
			if target == null or not target.is_ally:
				log_message("Выберите союзника!")
				return
			SaraAbilities.execute_skill_q(attacker, target, self)
		ArseniyAbilities.ID:
			if ArseniyAbilities.is_new_development(attacker):
				if target == null or not target.is_ally:
					log_message("Выберите союзника!")
					return
				ArseniyAbilities.execute_skill_q_buff(attacker, target, self)
			else:
				if target == null:
					log_message("Выберите противника!")
					return
				var targets_to_hit: Array[CombatUnit] = [target]
				var adjacent := get_adjacent_enemies(target)
				for adj in adjacent:
					targets_to_hit.append(adj)
				ArseniyAbilities.execute_skill_q_damage(attacker, targets_to_hit, self)
		PusenkovAbilities.ID:
			if target == null or target.is_ally:
				log_message("Выберите врага!")
				return
			PusenkovAbilities.set_target_status(target, "priority", self)
			attacker.set_meta("action_advance_pending", 80.0)
			
			var current_spd_turns: int = int(attacker.get_meta("spd_buff_turns", 0))
			if current_spd_turns == 0:
				attacker.stats.spd += 20.0
			attacker.set_meta("spd_buff_turns", 2)
			
			gain_energy_with_err(attacker, 30.0)
			log_message("%s наложил «Приоритетную Цель» на %s. Кирилл продвинется на 80%% после своего хода." % [attacker.display_name, target.display_name])
			
		KaoriAbilities.ID:
			attacker.set_meta("untargetable", true)
			attacker.set_meta("untargetable_turns", 2)
			attacker.set_meta("in_fog_buff", true)
			gain_energy_with_err(attacker, 30.0)
			log_message("%s ушла «В туман» на 2 хода (Недосягаемость). Следующая атака нанесет на 100%% больше урона." % attacker.display_name)
		"shoji":
			if target == null or target.is_ally:
				log_message("Выберите врага!")
				return
			
			# Кэшируем соседей до нанесения урона и подрыва DoT
			var adjacent := get_adjacent_enemies(target)
			
			# ИСПРАВЛЕНО: Если надет Метаморфоз, накладываем Сияние ПЕРВЫМ делом на цель и соседей до любого урона и взрыва!
			if attacker.get_meta("light_cone_id", "") == "perfect_metamorphosis":
				target.set_meta("radiance_status_turns", 1)
				target.set_meta("radiance_owner", attacker)
				log_message("🦋 Конус Метаморфоза: на %s наложен статус «Сияние» (Горение) на 1 ход." % target.display_name)
				
				# Накладываем на всех живых соседей
				for adj in adjacent:
					if adj.is_alive():
						adj.set_meta("radiance_status_turns", 1)
						adj.set_meta("radiance_owner", attacker)
						log_message("🦋 Конус Метаморфоза: на соседа %s наложен статус «Сияние» (Горение) на 1 ход." % adj.display_name)
			
			var mult: float = 1.60
			if attacker.eidolon >= 3:
				mult *= 1.20 
				
			var res := calc_dmg(attacker, target, mult)
			deal_damage(target, res.damage, attacker, attacker.element, res.crit)
			ToughnessSystem.apply_weakness_hit(attacker, target, self)
			
			# Взрываем DoT на главной цели (Сияние уже наложено!)
			explode_dots(target, attacker, 1.0)
			
			for adj in adjacent:
				if adj.is_alive():
					var adj_res := calc_dmg(attacker, adj, 0.40)
					deal_damage(adj, adj_res.damage, attacker, attacker.element, adj_res.crit)
					ToughnessSystem.apply_weakness_hit(attacker, adj, self)
					
					# Взрываем DoT на соседе (Сияние уже наложено!)
					explode_dots(adj, attacker, 0.40)
					
			gain_energy_with_err(attacker, 20.0)
			log_message("%s — Навык Q по %s: %d урона, взорваны все DoT!" % [attacker.display_name, target.display_name, int(res.damage)])
		"dasha":
			if target == null or target.is_ally:
				log_message("Выберите врага!")
				return
				
			# Кэшируем соседей до нанесения урона
			var adjacent := get_adjacent_enemies(target)
			
			set_meta("current_attack_type", "skill_q")
			attacker.set_meta("dasha_q_breaks", 0)
			
			var mult := 2.0
			var res := calc_dmg(attacker, target, mult)
			deal_damage(target, res.damage, attacker, attacker.element, res.crit)
			# Навык Q Даши по центральной цели: +25% истощения стойкости (1.25x)
			ToughnessSystem.apply_weakness_hit(attacker, target, self, 1.25)
			
			if target.statuses.toughness_broken or target.toughness <= 0.0:
				var s_break := DamageCalculator.calc_super_break_damage(attacker, target, 30.0)
				deal_damage(target, s_break, attacker, attacker.element, false, "Суперпробитие")
				log_message("Суперпробитие по %s! Нанесено %d урона суперпробития." % [target.display_name, int(s_break)])
				
			for adj in adjacent:
				if adj.is_alive():
					var adj_res := calc_dmg(attacker, adj, 2.0)
					deal_damage(adj, adj_res.damage, attacker, attacker.element, adj_res.crit)
					# Навык Q Даши по соседним целям: -25% истощения стойкости (0.75x)
					ToughnessSystem.apply_weakness_hit(attacker, adj, self, 0.75)
					
					if adj.statuses.toughness_broken or adj.toughness <= 0.0:
						var s_break_adj := DamageCalculator.calc_super_break_damage(attacker, adj, 30.0)
						deal_damage(adj, s_break_adj, attacker, attacker.element, false, "Суперпробитие")
						log_message("Суперпробитие по соседу %s! Нанесено %d урона суперпробития." % [adj.display_name, int(s_break_adj)])
					
			var q_breaks: int = int(attacker.get_meta("dasha_q_breaks", 0))
			if q_breaks > 0:
				gain_energy_with_err(attacker, attacker.max_energy * 0.05 * float(q_breaks))
				log_message("След 3 Даши: Восстановлено %d%% энергии за %d пробитых уязвимостей!" % [q_breaks * 5, q_breaks])
				
			set_meta("current_attack_type", "")
			gain_energy_with_err(attacker, 30.0)
		"danill":
			if target == null or not target.is_ally:
				log_message("Выберите союзника!")
				return
			var shield_amount := get_effective_def_complete(attacker) * 0.40 + 300.0 # Занерфлено: 60% -> 40%
			apply_shield(target, shield_amount, 3, "Навык Q Данилла")
			gain_energy_with_err(attacker, 30.0)
			log_message("Навык Q Данилла: На %s наложен щит прочностью %d на 3 хода." % [target.display_name, int(shield_amount)])
		"vika":
			if target == null or target.is_ally:
				log_message("Выберите врага!")
				return
				
			var adjacent := get_adjacent_enemies(target)
			
			var res := calc_dmg(attacker, target, 1.55)
			deal_damage(target, res.damage, attacker, attacker.element, res.crit)
			ToughnessSystem.apply_weakness_hit(attacker, target, self, 1.5)
			
			var hp_dmg_base := attacker.stats.max_hp * 0.20
			for adj in adjacent:
				if adj.is_alive():
					var def_mult := DamageCalculator.calc_def_multiplier(adj.stats.def)
					var final_adj_dmg := hp_dmg_base * def_mult
					deal_damage(adj, final_adj_dmg, attacker, attacker.element, false)
					ToughnessSystem.apply_weakness_hit(attacker, adj, self, 0.5)
					
			gain_energy_with_err(attacker, 30.0)
			log_message("Навык Q: %s нанесла %d квантового урона по %s и задела соседей." % [attacker.display_name, int(res.damage), target.display_name])
		# Внутри _execute_skill() -> match attacker.id:
		# Внутри _execute_skill() -> match attacker.id -> "dotseva":
		# Внутри _execute_skill() -> match attacker.id:
		"dotseva":
			var in_fog := int(attacker.get_meta("dotseva_fog_turns", 0)) > 0
			var stacks := int(attacker.get_meta("dotseva_calibration_stacks", 0))
			
			if in_fog:
				# Усиленный навык Q (1 ОН): наносит всем (Калибровка * 10)% СА + 350
				var mult := (float(stacks) * 10.0) / 100.0
				var living := get_living_enemies()
				var hit_count := 0
				
				for enemy in living:
					hit_count += 1
					var res := calc_dmg(attacker, enemy, mult)
					var def_mult := DamageCalculator.calc_def_multiplier(enemy.stats.def)
					var res_mult := DamageCalculator.get_res_multiplier(attacker, enemy)
					var total_dmg := float(res.damage) + (350.0 * def_mult * res_mult)
					
					deal_damage(enemy, total_dmg, attacker, attacker.element, res.crit)
					apply_weakness_hit_and_delay(attacker, enemy, self)
					
				# Накладываем стаки строго после вычисления и нанесения урона
				if hit_count > 0:
					add_calibration_stacks(attacker, hit_count)
					log_message("След Доцевой: получено +%d стаков Калибровки за %d пораженных целей." % [hit_count, hit_count])
					
				gain_energy_with_err(attacker, 30.0)
				log_message("🔷 Усиленный Навык Q: Доцева нанесла урон всем врагам в Тумане.")
			else:
				if target == null or target.is_ally:
					var living := get_living_enemies()
					if not living.is_empty():
						target = living[0]
					else:
						log_message("Выберите врага!")
						return
						
				# Кэшируем соседей до нанесения урона
				var adjacent := get_adjacent_enemies(target)
				# ИСПРАВЛЕНО: Обычный навык Q (1 ОН): 165% СА + 300 центру, 80% СА + 50 соседям
				
				# Центр (выбранный противник)
				var res_central := calc_dmg(attacker, target, 1.65)
				var def_mult_c := DamageCalculator.calc_def_multiplier(target.stats.def)
				var res_mult_c := DamageCalculator.get_res_multiplier(attacker, target)
				var final_c := float(res_central.damage) + (300.0 * def_mult_c * res_mult_c)
				
				deal_damage(target, final_c, attacker, attacker.element, res_central.crit)
				apply_weakness_hit_and_delay(attacker, target, self)
				
				# Соседи (смежные цели получают 80% СА + 50)
				for adj in adjacent:
					if adj.is_alive():
						var res_adj := calc_dmg(attacker, adj, 0.80) # Снижено до 80% СА
						var def_mult_a := DamageCalculator.calc_def_multiplier(adj.stats.def)
						var res_mult_a := DamageCalculator.get_res_multiplier(attacker, adj)
						var final_a := float(res_adj.damage) + (50.0 * def_mult_a * res_mult_a)
						
						deal_damage(adj, final_a, attacker, attacker.element, res_adj.crit)
						apply_weakness_hit_and_delay(attacker, adj, self)
						
				gain_energy_with_err(attacker, 30.0)
				log_message("Навык Q: Доцева наносит урон по %s и окружающим врагам." % target.display_name)
		# Внутри _execute_skill() -> match attacker.id:
		"milena":
			# Обновляет Обертон
			if int(attacker.get_meta("milena_overtone_turns", 0)) > 0:
				attacker.set_meta("milena_overtone_turns", 3)
				# ИСПРАВЛЕНО: Взводим флаг пропуска, чтобы ход не списался в конце этого же действия
				attacker.set_meta("milena_overtone_skip_tick", true)
				
			# Энергетический обмен: забирает 10% макс. энергии у союзников и отдает им обратно
			for ally in allies:
				if ally.is_alive() and ally != attacker:
					var steal_val := ally.max_energy * 0.10
					var actual_stolen := minf(ally.energy, steal_val)
					
					ally.energy -= actual_stolen
					gain_energy_with_err(attacker, actual_stolen)
					
					ally.gain_energy(ally.max_energy * 0.10)
					unit_updated.emit(ally)
					
			gain_energy_with_err(attacker, 30.0)
			log_message("Навык Q: %s обновила шкалы энергии союзников и продлила Обертон до 3 ходов." % attacker.display_name)
		"naama":
			NaamaAbilities.execute_skill_q(attacker, target, extra_targets, self)
		"lenskaya":
			LenskayaAbilities.execute_skill_q(attacker, target, extra_targets, self)
		"rimes":
			RimesAbilities.execute_skill_q(attacker, target, extra_targets, self)
		"isaac":
			IsaacAbilities.execute_skill_q(attacker, target, extra_targets, self)
		"keloist":
			KeloistAbilities.execute_skill_q(attacker, target, extra_targets, self)
		"musienko":
			MusienkoAbilities.execute_skill_q(attacker, target, extra_targets, self)
		"joan":
			JoanAbilities.execute_skill_q(attacker, target, self)
		"jeff":
			JeffAbilities.execute_skill_q(attacker, target, self)
		"valramors":
			ValramorsAbilities.execute_skill_q(attacker, target, self)
		"joan_spirit":
			JoanSpiritAbilities.execute_skill_q(attacker, self)
		"isaac_admin":
			var in_hacked := int(attacker.get_meta("isaac_hacked_turns", 0)) > 0
			if in_hacked:
				IsaacAdminAbilities.execute_enhanced_skill_q(attacker, target, self)
			else:
				IsaacAdminAbilities.execute_skill_q(attacker, target, self)
		"sara_admin":
			SaraAdminAbilities.execute_skill_q(attacker, self)
		"arseniy_admin":
			ArseniyAdminAbilities.execute_skill_q(attacker, target, self)
		"dasha_admin":
			DashaAdminAbilities.execute_skill_q(attacker, self)
		"shoji_swan":
			ShojiSwanAbilities.execute_skill_q(attacker, target, self)
		"katarina":
			KatarinaAbilities.execute_skill_q(attacker, target, self)
		"dotseva_crimson_tears":
			DotsevaCrimsonTearsAbilities.execute_skill_q(attacker, target, self)
		"lenskaya_antimatter":
			LenskayaAntimatterAbilities.execute_skill_q(attacker, target, self)
		"velzebul":
			VelzebulAbilities.execute_skill_q(attacker, self)
		"marina_sky_guardian":
			MarinaSkyGuardianAbilities.execute_skill_q(attacker, target, self)
		"lenskaya_sky_guardian":
			LenskayaSkyGuardianAbilities.execute_skill_q(attacker, target, self)
		"rimes_ascension":
			RimesAscensionAbilities.execute_skill_q(attacker, self)
		"sanguinia":
			SanguiniaAbilities.execute_skill_q(attacker, target, self)
		"sara_harbinger":
			SaraHarbingerAbilities.execute_skill_q(attacker, self)
		"satomi":
			SatomiAbilities.execute_skill_q(attacker, self)
		"jeff_light_devourer":
			JeffLightDevourerAbilities.execute_skill_q(attacker, target, self)
		"musienko_light_devourer":
			MusienkoLightDevourerAbilities.execute_skill_q(attacker, target, self)
		"naama_light_devourer":
			NaamaLightDevourerAbilities.execute_skill_q(attacker, target, self)
		"danil_light_devourer":
			DanilLightDevourerAbilities.execute_skill_q(attacker, target, self)
		"matvey_sky_guardian":
			MatveySkyGuardianAbilities.execute_skill_q(attacker, target, self)
		"matvey_admin":
			MatveyAdminAbilities.execute_skill_q(attacker, target, self)
		"lenskaya_admin":
			LenskayaAdminAbilities.execute_skill_q(attacker, self)
		"rimes_admin":
			RimesAdminAbilities.execute_skill_q(attacker, target, self)
		"kaori_sky_guardian":
			KaoriSkyGuardianAbilities.execute_skill_q(attacker, target, self)
		"pusenkov_sky_guardian":
			PusenkovSkyGuardianAbilities.execute_skill_q(attacker, target, self)
		"dyad":
			DyadAbilities.execute_skill_q(attacker, self)
		"sicir":
			SicirAbilities.execute_skill_q(attacker, self)
		"mikhail":
			MikhailAbilities.execute_skill_q(attacker, target, self)
		"dotseva_sky_guardian":
			DotsevaSkyGuardianAbilities.execute_skill_q(attacker, target, self)
	if attacker != null and attacker.has_meta("velzebul_seal_proc_action"):
		attacker.remove_meta("velzebul_seal_proc_action")
	finish_attack_action()
	finish_attack_recording(attacker)

func _execute_skill_e(attacker: CombatUnit, target: CombatUnit) -> void:
	if attacker != null and attacker.id == "lenskaya_antimatter":
		if (attacker.get_meta("lenskaya_am_stance", "none") in ["keeper", "warrior"]) and get_xaeroh() < 30:
			# Талант Ленской (Сброс/Отмена): вспомогательное действие, не является Навыком Е и не активирует реликвии/пассивки Навыка Е
			LenskayaAntimatterAbilities.execute_talent_reset(attacker, self)
			return

	current_attack_action_id += 1
	_last_attacker = attacker
	start_attack_recording(attacker)
	start_attack_action()
	if attacker != null:
		attacker.set_meta("is_casting_skill_e", true)

	# Сет: Дитя умирающих звёзд (4 части: Навык E дает +5 Зеро при Антиматерии 1)
	if attacker != null and attacker.has_meta("set_dying_stars_child_4") and get_antimatter_count() >= 1:
		add_xaeroh(5)
		log_message("🌌 [Дитя умирающих звёзд] %s восстанавливает +5 Зеро от Навыка E!" % attacker.display_name)

	# Сет: Сервер в глубинах реальности (При Навыке E скорость +12% на 2 хода)
	if attacker != null and attacker.has_meta("has_set_server_depths"):
		if int(attacker.get_meta("server_depths_spd_turns", 0)) == 0:
			attacker.add_speed_modifier(0.12, 0.0)
			attacker.recalculate_action_value()
			action_order_changed.emit()
		attacker.set_meta("server_depths_spd_turns", 2)
		attacker.set_meta("server_depths_spd_skip_tick", true)
		log_message("⚡ [Сервер в глубинах реальности] Скорость %s повышена на +12%% на 2 хода!" % attacker.display_name)
	match attacker.id:
		MarinaAbilities.ID:
			var living := get_living_enemies()
			var is_dot := attacker.eidolon >= 1
			# Накладывает 1 уровень Подавления на всех на 3 хода
			for enemy in living:
				MarinaAbilities.apply_suppression(enemy, 1, 3, is_dot)
				enemy.statuses.dot_pending_marina_proc = true
				
			log_message("Навык E: На всех врагов наложено Подавление на 3 хода.")
			gain_energy_with_err(attacker, 25.0)
			_update_marina_e4()
		SaraAbilities.ID:
			if target == null or not target.is_ally:
				log_message("Выберите союзника!")
				return
			SaraAbilities.execute_skill_e(attacker, target, self)
		ArseniyAbilities.ID:
			ArseniyAbilities.execute_skill_e(attacker, self)
		# Внутри _execute_skill_e() -> match attacker.id:
		PusenkovAbilities.ID:
			if target == null or target.is_ally:
				log_message("Выберите противника!")
				return
			var mult: float = 0.70
			if attacker.eidolon >= 3:
				mult *= 1.20 
				
			# ИСПРАВЛЕНО: Безопасное наложение среза Кирилла через словарный хелпер
			apply_def_reduction(target, "Кирилл (Навык E)", 0.40, 1)
			
			var result: Dictionary = calc_dmg(attacker, target, mult)
			var skill_dmg: float = float(result.get("damage", 0.0))
			deal_damage(target, skill_dmg, attacker, attacker.element, result.crit)
			apply_weakness_hit_and_delay(attacker, target, self)
			
			target.delay_action(65.0) 
			gain_energy_with_err(attacker, 30.0)
			log_message("%s — Навык E по %s: %d урона." % [attacker.display_name, target.display_name, int(skill_dmg)])
			
		KaoriAbilities.ID:
			if target == null or target.is_ally:
				log_message("Выберите противника!")
				return
				
			var is_enhanced: bool = (target == (attacker.get_meta("e_shuriken_target") if attacker.has_meta("e_shuriken_target") else null))
			var mult: float = 0.0
			var extra_efficiency := 0.0
			
			if is_enhanced:
				mult = 1.00 * attacker.get_effective_be() + 1.00
				extra_efficiency = 0.20
				attacker.set_meta("e_shuriken_target", null)
				log_message("Каори применила Усиленный Навык E. Метка сюрикена снята.")
			else:
				mult = 0.50 * attacker.get_effective_be() + 0.30
				attacker.set_meta("e_shuriken_target", target) 
				
			if attacker.eidolon >= 3:
				mult *= 1.20 
				
			var old_eff := attacker.stats.weakness_efficiency
			attacker.stats.weakness_efficiency += extra_efficiency
			
			var result := calc_dmg(attacker, target, mult)
			deal_damage(target, result.damage, attacker, attacker.element, result.crit)
			ToughnessSystem.apply_weakness_hit(attacker, target, self)
			
			attacker.stats.weakness_efficiency = old_eff
			gain_energy_with_err(attacker, 30.0)
			log_message("%s бросила сюрикен в %s: %d урона." % [attacker.display_name, target.display_name, int(result.damage)])
		# Внутри _execute_skill_e() -> match attacker.id:
		"shoji":
			if target == null or target.is_ally:
				log_message("Выберите врага!")
				return
			
			var adjacent := get_adjacent_enemies(target)
			
			var mult: float = 0.70
			if attacker.eidolon >= 3:
				mult *= 1.20 
				
			var res := calc_dmg(attacker, target, mult)
			deal_damage(target, res.damage, attacker, attacker.element, res.crit)
			ToughnessSystem.apply_weakness_hit(attacker, target, self)
			
			# Наложение Горения на главную цель по формуле ШПЭ (Базовый шанс 100%)
			if NaamaAbilities.roll_debuff(1.00, attacker, target, self):
				var current_turns_t := int(target.get_meta("shoji_burn_turns", 0))
				target.set_meta("shoji_burn_stacks", 1)
				target.set_meta("shoji_burn_turns", maxi(current_turns_t, 3))
				notify_debuff_applied(target, attacker)
				log_message("%s получил Горение Сёдзи на 3 хода." % target.display_name)
			
			# Наложение Горения на соседей (Базовый шанс 100%)
			for adj in adjacent:
				if adj.is_alive():
					var adj_res := calc_dmg(attacker, adj, 0.30)
					deal_damage(adj, adj_res.damage, attacker, attacker.element, adj_res.crit)
					ToughnessSystem.apply_weakness_hit(attacker, adj, self)
					
					if NaamaAbilities.roll_debuff(1.00, attacker, adj, self):
						var current_turns_a := int(adj.get_meta("shoji_burn_turns", 0))
						adj.set_meta("shoji_burn_stacks", 1)
						adj.set_meta("shoji_burn_turns", maxi(current_turns_a, 3))
						notify_debuff_applied(adj, attacker)
						log_message("Сосед %s получил Горение Сёдзи на 3 хода." % adj.display_name)
			gain_energy_with_err(attacker, 15.0)
		"dasha":
			attacker.set_meta("circle_dance", true)
			log_message("%s входит в состояние «Танец кругов»." % attacker.display_name)
			
			if attacker.eidolon >= 1:
				attacker.statuses.self_atk_buff_percent += 0.20
				attacker.set_meta("dasha_e1_turns", 3)
				log_message("Эйдолон 1 Даши: Сила атаки увеличена на 20%% на 3 хода.")
				
			gain_energy_with_err(attacker, 30.0)
			
			# ИСПРАВЛЕНО: Даша мгновенно проводит бонус-атаку (взмах таланта) при входе в Танец кругов
			execute_dasha_bonus_attack(attacker)
		"danill":
			var shield_amount := get_effective_def_complete(attacker) * 0.50 + 400.0 # Занерфлено: 100% + 500 -> 50% + 400
			apply_shield(attacker, shield_amount, 3, "Навык E Данилла")
			attacker.set_meta("e_shield_active", true)
			
			attacker.set_meta("danill_taunt_turns", 3)
			gain_energy_with_err(attacker, 30.0)
			log_message("Навык E: Данилл наложил на себя щит %d, вошел в Провокацию на 3 хода и снизил входящий урон союзников на 30%%." % int(shield_amount))
		"vika":
			var current_hp := attacker.stats.hp
			var max_hp := attacker.stats.max_hp
			var lost_hp := 0.0
			
			if attacker.get_hp_ratio() <= 0.50:
				lost_hp = current_hp - 1.0
				attacker.stats.hp = 1.0
			else:
				lost_hp = current_hp * 0.50
				attacker.stats.hp = current_hp - lost_hp
				
			unit_updated.emit(attacker)
			
			# Навешиваем бафф СА
			var atk_buff := lost_hp * 0.50
			var current_buff := float(attacker.get_meta("vika_e_atk_buff", 0.0))
			attacker.set_meta("vika_e_atk_buff", current_buff + atk_buff)
			attacker.set_meta("vika_e_atk_turns", 4)
			
			# След 1: Продлевает "Пробуждение" на 2 хода
			var awk_t := int(attacker.get_meta("vika_awakening_turns", 0))
			if awk_t > 0:
				attacker.set_meta("vika_awakening_turns", awk_t + 2)
				log_message("След Вики: Состояние «Пробуждение» продлено на 2 хода.")
				
			attacker.advance_action(50.0)
			action_order_changed.emit()
			gain_energy_with_err(attacker, 30.0)
			log_message("Навык E: %s потратила %d ХП. СА увеличена на +%d на 3 хода. Действие продвинуто на 50%%." % [attacker.display_name, int(lost_hp), int(atk_buff)])
			trigger_accepted_sin_hp_loss(current_unit, lost_hp)
		"dotseva":
			var in_fog := int(attacker.get_meta("dotseva_fog_turns", 0)) > 0
			if in_fog:
				if attacker.eidolon >= 6:
					# Е6: Все уже имеют статус Должника, поэтому выбираем 1 цель под Shared DMG
					if target == null or target.is_ally:
						log_message("Выберите врага!")
						return
					for enemy in enemies:
						if enemy.has_meta("dotseva_e6_shared_target"):
							enemy.remove_meta("dotseva_e6_shared_target")
					target.set_meta("dotseva_e6_shared_target", true)
					log_message("Э6 Доцевой: %s выбран главной целью. Весь получаемый им урон копируется соседям!" % target.display_name)
				else:
					# ИСПРАВЛЕНО: статус 'Должник' теперь вечный (без ограничения по ходам)
					if target == null or target.is_ally:
						log_message("Выберите врага!")
						return
					target.set_meta("dotseva_debtor_status", true)
					
					var adjacent := get_adjacent_enemies(target)
					for adj in adjacent:
						adj.set_meta("dotseva_debtor_status", true)
					log_message("Усиленный Навык E: На %s и соседей наложен статус Должника." % target.display_name)
			else:
				# Обычный навык 2 (2 ОН): Калибровка +5 стаков, Бонус-атака без сброса стаков
				add_calibration_stacks(attacker, 5)
				
				var living := get_living_enemies()
				for enemy in living:
					# ИСПРАВЛЕНО: урон бонус-атаки занерфлен до 100% СА (вместо 180% СА)
					var res := calc_dmg(attacker, enemy, 1.00, 0.0, false, 0.0, 0.0, false, true, "Бонус-атака")
					var def_mult := DamageCalculator.calc_def_multiplier(enemy.stats.def)
					var res_mult := DamageCalculator.get_res_multiplier(attacker, enemy)
					var total_dmg := float(res.damage) + (300.0 * def_mult * res_mult)
					
					deal_damage(enemy, total_dmg, attacker, attacker.element, res.crit, "Бонус-атака")
				log_message("Навык E: Доцева получила +5 стаков Калибровки и провела бонус-атаку по всем целям.")
			gain_energy_with_err(attacker, 30.0)
		"milena":
			attacker.set_meta("milena_overtone_turns", 3)
			if current_unit == attacker:
				attacker.set_meta("milena_overtone_skip_tick", true)
				
			update_milena_overtone_spd_buff(attacker, true)
			gain_energy_with_err(attacker, 50.0)
			log_message("Навык E: Милена активирует «Обертон» на 3 хода. Сила атаки союзников повышена на 30%% от СА Милены, а скорость на 15%%.")
			unit_updated.emit(attacker)
		"naama":
			NaamaAbilities.execute_skill_e(attacker, target, self)
		"lenskaya":
			LenskayaAbilities.execute_skill_e(attacker, target, self)
		"rimes":
			RimesAbilities.execute_skill_e(attacker, target, self)
			if target != null and target.id == "masked_silhouette" and target.has_meta("mask_layers"):
				target.remove_meta("mask_layers")
				target.set_meta("silhouette_mask_def_buff", 0.0)
				apply_def_reduction(target, "Разоблачение Силуэта", 0.20, 99)
				
				log_message("🎭 Тайна сияющей маски: Раймс затянул Силуэт в Изоляцию! Маска мгновенно уничтожена. Защита Силуэта снижена на -20%% до конца боя!")
				unit_updated.emit(target)
		"isaac":
			IsaacAbilities.execute_skill_e(attacker, target, self)
		"keloist":
			KeloistAbilities.execute_skill_e(attacker, target, self)
		"musienko":
			MusienkoAbilities.execute_skill_e(attacker, target, self)
		"joan":
			JoanAbilities.execute_skill_e(attacker, target, self)
		"jeff":
			JeffAbilities.execute_skill_e(attacker, target, self)
		"valramors":
			ValramorsAbilities.execute_skill_e(attacker, target, self)
		"joan_spirit":
			JoanSpiritAbilities.execute_skill_e(attacker, self)
		"isaac_admin":
			IsaacAdminAbilities.execute_skill_e(attacker, target, self)
		"sara_admin":
			SaraAdminAbilities.execute_skill_e(attacker, self)
		"arseniy_admin":
			ArseniyAdminAbilities.execute_skill_e(attacker, self, false)
		"dasha_admin":
			DashaAdminAbilities.execute_skill_e(attacker, self)
		"shoji_swan":
			ShojiSwanAbilities.execute_skill_e(attacker, self)
		"katarina":
			KatarinaAbilities.execute_skill_e(attacker, self)
		"dotseva_crimson_tears":
			DotsevaCrimsonTearsAbilities.execute_skill_e(attacker, target, self)
		"lenskaya_antimatter":
			LenskayaAntimatterAbilities.execute_skill_e(attacker, target, self)
		"velzebul":
			VelzebulAbilities.execute_skill_e(attacker, target, self)
		"marina_sky_guardian":
			MarinaSkyGuardianAbilities.execute_skill_e(attacker, self)
		"lenskaya_sky_guardian":
			LenskayaSkyGuardianAbilities.execute_skill_e(attacker, target, self)
		"rimes_ascension":
			RimesAscensionAbilities.execute_skill_e(attacker, self)
		"sanguinia":
			SanguiniaAbilities.execute_skill_e(attacker, target, self)
		"sara_harbinger":
			SaraHarbingerAbilities.execute_skill_e(attacker, self, target)
		"satomi":
			SatomiAbilities.execute_skill_e(attacker, self)
		"jeff_light_devourer":
			JeffLightDevourerAbilities.execute_skill_e(attacker, self)
		"musienko_light_devourer":
			MusienkoLightDevourerAbilities.execute_skill_e(attacker, target, self)
		"naama_light_devourer":
			NaamaLightDevourerAbilities.execute_skill_e(attacker, target, self)
		"danil_light_devourer":
			DanilLightDevourerAbilities.execute_skill_e(attacker, target, self)
		"matvey_sky_guardian":
			MatveySkyGuardianAbilities.execute_skill_e(attacker, self)
		"matvey_admin":
			MatveyAdminAbilities.execute_skill_e(attacker, self)
		"lenskaya_admin":
			LenskayaAdminAbilities.execute_skill_e(attacker, self)
		"rimes_admin":
			RimesAdminAbilities.execute_skill_e(attacker, target, self)
		"kaori_sky_guardian":
			KaoriSkyGuardianAbilities.execute_skill_e(attacker, self)
		"pusenkov_sky_guardian":
			PusenkovSkyGuardianAbilities.execute_skill_e(attacker, self)
		"dyad":
			DyadAbilities.execute_skill_e(attacker, self)
		"sicir":
			SicirAbilities.execute_skill_e(attacker, self)
		"mikhail":
			MikhailAbilities.execute_skill_e(attacker, target, self)
		"dotseva_sky_guardian":
			DotsevaSkyGuardianAbilities.execute_skill_e(attacker, self)
	if attacker != null and attacker.has_meta("is_casting_skill_e"):
		attacker.remove_meta("is_casting_skill_e")
	if candy_party_level == 4 and attacker != null and attacker.is_ally:
		CandyPartyManager.on_skill_e_used(self, attacker)
	finish_attack_action()
	finish_attack_recording(attacker)
			
func _execute_ultimate(attacker: CombatUnit, target: CombatUnit) -> void:
	if battle_recorder != null and attacker != null and attacker.is_ally:
		battle_recorder.record_player_action(attacker, "ultimate", target)
	SicirAbilities.on_ally_ultimate_used(attacker, self)
	start_attack_recording(attacker)
	start_attack_action()
	set_meta("current_action_key", "ultimate") # ДОБАВЛЕНО: Фиксируем каст ультимейта на менеджере
	attacker.set_meta("is_casting_ultimate", true)
	_last_attacker = attacker

	# Вельзевул • Пожиратель Света: Сверхспособность НЕ-Памяти восстанавливает +7% Насыщения и даёт +1 Желание
	if attacker != null and attacker.is_ally and attacker.path != CombatConstants.Path.REMEMBRANCE:
		if beel_satiety_active:
			modify_beelzebub_satiety(7.0, "Сверхспособность %s" % attacker.display_name)
		if moon_prayer_unlocked and not moon_prayer_scripted_locked:
			add_moon_prayer_charge(1, "Сверхспособность %s" % attacker.display_name)

	# Хор Человечества: +1 заряд за применение Сверхспособности
	if chorus_unlocked and attacker.is_ally:
		var is_recast := false
		if attacker.id == "kaori" and int(attacker.get_meta("ult_recast_window", 0)) > 0:
			is_recast = true
		elif attacker.id == "katarina" and bool(attacker.get_meta("katarina_blood_murmur", false)):
			is_recast = true
		if not is_recast:
			add_chorus_charge("Сверхспособность %s" % attacker.display_name)

	# Сет: След из повреждённых строк (4 части: Бинарный урон игнорирует 20% защиты на 3 хода после ульты)
	if attacker.has_meta("set_damaged_strings_4"):
		attacker.set_meta("damaged_strings_def_ignore_turns", 3)
		attacker.set_meta("damaged_strings_skip_tick", true)
		log_message("📜 [След из повреждённых строк] Бинарный урон %s игнорирует 20%% защиты на 3 хода!" % attacker.display_name)

	if battle_mode == "level_16" and attacker.is_ally:
		attacker.advance_action(25.0)
		action_order_changed.emit()
		log_message("⚡ Аномалия уровня 16: Активация Сверхспособности продвинула действие %s на 25%%!" % attacker.display_name)
	elif battle_mode == "dungeon_dam" and attacker.is_ally:
		attacker.advance_action(30.0)
		action_order_changed.emit()
		log_message("🌊 Аномалия «Стремительный поток»: Сверхспособность продвинула действие %s на 30%%!" % attacker.display_name)

	if attacker.is_ally:
		var sanguinia_ref := get_sanguinia_unit()
		if sanguinia_ref and sanguinia_ref.is_alive():
			var highest_ally := SanguiniaAbilities.get_highest_atk_ally(self, sanguinia_ref.eidolon >= 4)
			if highest_ally == attacker:
				SanguiniaAbilities.add_waves_stacks(2, self)
	
	# След 3 Арсения Админа: Если любой союзник тратит >200 энергии на ульту (Айзек тратит 250)
	var ars_admin := get_arseniy_admin_unit()
	if ars_admin and ars_admin.is_alive() and attacker.is_ally:
		if attacker.max_energy > 200.0:
			for enemy in get_living_enemies():
				if enemy.is_alive():
					enemy.set_meta("arseniy_trace3_vuln_turns", 3)
					enemy.set_meta("arseniy_trace3_vuln_skip_tick", true)
			log_message("⚡ След 3 Арсения: %s потратил >200 энергии на Сверхспособность! Все враги получают +30%% уязвимости ко ВСЕМУ урону на 3 хода." % attacker.display_name)
	
	var isaac_ref := get_isaac_unit()
	if isaac_ref and isaac_ref.is_alive():
		IsaacAbilities.add_theory_stacks(isaac_ref, 1, self)
		
	if attacker.is_ally and attacker.get_meta("light_cone_id", "") == "echoes_of_the_past":
		# Восстановление 15% ХП
		var heal_amt: float = attacker.stats.max_hp * 0.15
		heal_unit(attacker, heal_amt)
		
		# Увеличение скорости на 40% на 2 хода (сбрасываем старый модификатор при быстром перекасте)
		if attacker.has_meta("echoes_spd_buff_turns") and int(attacker.get_meta("echoes_spd_buff_turns", 0)) > 0:
			attacker.remove_speed_modifier(0.40, 0.0)
			
		attacker.add_speed_modifier(0.40, 0.0)
		attacker.set_meta("echoes_spd_buff_turns", 2)
		attacker.set_meta("echoes_spd_buff_skip_tick", true)
		log_message("Конус «Отголоски прошлого»: %s безусловно восстановил 15%% ХП и ускорился на 40%% за активацию ульты!" % attacker.display_name)

	if attacker.is_ally and attacker.get_meta("light_cone_id", "") == "first_minutes_of_war":
		var heal_amt: float = attacker.stats.max_hp * 0.20
		heal_unit(attacker, heal_amt)
		log_message("Конус «Первые минуты войны»: %s восстановил 20%% макс. ХП (%d) после Сверхспособности." % [attacker.display_name, int(heal_amt)])
	
	# --- СЕТ ИССЛЕДОВАТЕЛЯ БУДУЩЕГО (4ч) ---
	# Срабатывает при Сверхспособности типа [Поддержка] (НЕ [Усиление]!) или выборе другого союзника целью,
	# а также для командных щитовиков/хилеров (Данилл, Джефф).
	if attacker.is_ally and attacker.has_meta("set_bereft_future_4"):
		var ult_type: String = get_action_type(attacker, "ultimate")
		var targets_ally: bool = false
		if ult_type == "support":
			targets_ally = true
		elif target != null and target.is_ally and target != attacker:
			targets_ally = true
		elif attacker.id in ["danill", "jeff", "rimes_admin"]:
			targets_ally = true
			
		if targets_ally:
			log_message("🌪 Сет Исследователя отнятого будущего: %s ускорил команду на +12%% на 1 ход!" % attacker.display_name)
			for ally in allies:
				if ally.is_alive():
					if ally.has_meta("relic_bereft_spd_turns") and int(ally.get_meta("relic_bereft_spd_turns", 0)) > 0:
						ally.remove_speed_modifier(0.12, 0.0)
						
					ally.add_speed_modifier(0.12, 0.0)
					ally.set_meta("relic_bereft_spd_turns", 1)
					
					# ИСПРАВЛЕНО: skip_tick равен true ТОЛЬКО для самого активного ультующего героя!
					if ally == attacker:
						ally.set_meta("relic_bereft_spd_skip_tick", true)
					else:
						ally.set_meta("relic_bereft_spd_skip_tick", false)
						
					ally.recalculate_action_value()
			action_order_changed.emit()
	
	if attacker.get_meta("light_cone_id", "") == "concert_dead":
		if attacker.id == "jeff": # Массовая ульта Джеффа накладывает статус на ВСЕХ союзников
			for ally in allies:
				if ally.is_alive():
					ally.set_meta("stage_partner_turns", 2)
					ally.set_meta("stage_partner_skip_tick", true)
			log_message("🎭 Конус «Концерт для мертвецов»: Сверхспособность Джеффа наложила статус «Партнёр по сцене» (+15%% СА, +15%% лечения) на всех союзников на 2 хода!")
		elif target != null and target.is_ally: # Одиночный выбор союзника
			target.set_meta("stage_partner_turns", 2)
			target.set_meta("stage_partner_skip_tick", true)
			log_message("🎭 Конус «Концерт для мертвецов»: На %s наложен статус «Партнёр по сцене» (+15%% СА, +15%% лечения) на 2 хода!" % target.display_name)
		# Сара не выбирает союзников, а открывает зону, поэтому на неё статус не накладывается, как вы и просили!

	# 3. КОНУС «ПАЛЯЩИЙ ВЗОР»: Бафф следующего Навыка Е на +30%
	if attacker.get_meta("light_cone_id", "") == "scorching_gaze":
		attacker.set_meta("scorching_gaze_next_e_buff", true)
		log_message("🔥 Конус «Палящий взор»: Урон следующего Навыка Е %s будет повышен на +30%%!" % attacker.display_name)

	# 4. КОНУС «СОЛНЦЕ, ЧТО ЗАТМЕВАЕТ ЛУНУ»: Статус «Пылающее солнце» (+40% СА на 3 хода)
	if attacker.get_meta("light_cone_id", "") == "sun_eclipses_moon":
		attacker.set_meta("blazing_sun_turns", 3)
		attacker.set_meta("blazing_sun_skip_tick", true)
		log_message("☀ Конус «Солнце, затмевающее луну»: %s получил статус «Пылающее солнце» (+40%% СА на 3 хода)!" % attacker.display_name)
				
	# ИСПРАВЛЕНО: Глобальная активация конуса «Басня...» для любого владельца при ульте
	if attacker.get_meta("light_cone_id", "") == "crimson_tears":
		attacker.add_speed_modifier(0.40, 0.0)
		attacker.set_meta("crimson_tears_spd_turns", 3)
		attacker.set_meta("crimson_tears_spd_skip_tick", true)
		log_message("Конус «Басня...»: Сверхспособность активирована! Скорость %s повышен на +40%% на 2 хода." % attacker.display_name)
		
	# ИСПРАВЛЕНО: Конус «Я не могу тебя убить» восстанавливает 1 ОД с шансом 80% при касте ульты (даже без выбранной цели)
	if attacker.get_meta("light_cone_id", "") == "cant_kill_you":
		if target != null:
			target.set_meta("cant_kill_you_crit_boost_" + attacker.id, true)
		else:
			for enemy in get_living_enemies():
				enemy.set_meta("cant_kill_you_crit_boost_" + attacker.id, true)
				
		if randf() < 0.80:
			gain_skill_point()
			log_message("🎯 Конус «Я не могу тебя убить»: Сверхспособность восстановила 1 ОД!")

	# Конус «Поместить в карантин»: продвижение действий всех союзников на 24%
	if attacker.get_meta("light_cone_id", "") == "quarantine":
		for ally in allies:
			if ally.is_alive():
				if ally == current_unit:
					ally.set_meta("action_advance_pending", float(ally.get_meta("action_advance_pending", 0.0)) + 24.0)
				else:
					ally.advance_action(24.0)
		action_order_changed.emit()
		log_message("🛡 Конус «Поместить в карантин»: Сверхспособность %s продвинула действия всех союзников на 24%%!" % attacker.display_name)

	# Конус «Повреждённое сохранение»: использование Сверхспособности на союзнике даёт статус «Погружение» на 3 хода
	if attacker.get_meta("light_cone_id", "") == "corrupted_save":
		var targets_ally: bool = (target != null and target.is_ally) or get_action_type(attacker, "ultimate") == "support" or attacker.id in ["danill", "milena", "jeff", "sara_admin", "sara", "dotseva_sky_guardian", "naama_light_devourer"]
		if targets_ally:
			attacker.set_meta("immersion_turns", 3)
			attacker.set_meta("immersion_skip_tick", true)
			log_message("🌊 Конус «Повреждённое сохранение»: %s применил Сверхспособность на союзника и получил статус «Погружение» на 3 хода!" % attacker.display_name)

	# Конус «Момент, когда падают сервера»: даёт владельцу статус «Рефакторинг» на 3 хода
	if attacker.get_meta("light_cone_id", "") == "server_crash_moment":
		attacker.set_meta("refactoring_turns", 3)
		attacker.set_meta("refactoring_skip_tick", true)
		log_message("⚙ Конус «Момент, когда падают сервера»: %s получил статус «Рефакторинг» на 3 хода!" % attacker.display_name)

	# Конус «Общение, в которое я верила»: после Сверхспособности активирует статус «Новая жизнь»
	if attacker.get_meta("light_cone_id", "") == "communication_i_believed_in":
		attacker.set_meta("new_life_active", true)
		attacker.set_meta("new_life_basic_count", 0)
		log_message("⚡ Конус «Общение, в которое я верила»: %s активировал статус «Новая жизнь» (2 базовые атаки -> продвижение 50%%)!" % attacker.display_name)
		unit_updated.emit(attacker)

	# Конус «Беспечные деньки»: бафф СА всех союзников на 20% на 1 ход
	if attacker.get_meta("light_cone_id", "") == "carefree_days":
		for ally in allies:
			if ally != null and ally.is_alive():
				ally.set_meta("carefree_days_team_atk_turns", 1)
				ally.set_meta("carefree_days_team_atk_buff", 0.20)
				ally.set_meta("carefree_days_team_atk_skip_tick", ally == attacker or ally == current_unit)
		log_message("🕊 Конус «Беспечные деньки»: %s применил Сверхспособность! СА всех союзников повышена на +20%% на 1 ход." % attacker.display_name)

	# Конус «Неугасающая звезда»: смена статуса «День» на «Ночь» после первого применения Сверхспособности
	if attacker.get_meta("light_cone_id", "") == "unfading_star":
		if String(attacker.get_meta("unfading_star_mode", "")) == "day":
			attacker.set_meta("unfading_star_mode", "night")
			attacker.remove_speed_modifier(0.14, 0.0)
			action_order_changed.emit()
			log_message("⭐ Конус «Неугасающая звезда»: %s впервые применил Сверхспособность! Статус «День» сменился на «Ночь» (Урон пробития и суперпробития владельца и духа памяти +15%% до конца боя)." % attacker.display_name)
	
	# --- СЕТЫ РЕЛИКВИЙ ПРИ АКТИВАЦИИ СВЕРХСПОСОБНОСТИ ---
	
	# Принявший дар света (4 части): лечит 25% от макс ХП за ульту
	if attacker.has_meta("set_light_gift_4"):
		var heal_amt: float = attacker.stats.max_hp * 0.25
		heal_unit(attacker, heal_amt)
		log_message("⚡ Сет Дара Света (4ч): %s восстановил %d ХП за ульту!" % [attacker.display_name, int(heal_amt)])
		
	# Дающий луч надежды путник (4 части): вешает бафф +12% на следующую атаку
	if attacker.has_meta("set_hope_beam_4"):
		attacker.set_meta("hope_beam_ult_buff", true)
		
	# Отряд быстрого реагирования (4 части): продвигает действие на 25% за ульту
	if attacker.has_meta("set_rapid_response_4"):
		attacker.advance_action(25.0)
		log_message("🌪 Сет Отряда быстрого реагирования (4ч): действие %s продвинуто на 25%%!" % attacker.display_name)
		action_order_changed.emit()
		
	match attacker.id:
		MarinaAbilities.ID:
			var living := get_living_enemies()
			var is_dot := attacker.eidolon >= 1
			for enemy in living:
				# 1. Применяем Подавление ПЕРВЫМ делом, чтобы снизить скорость цели до расчёта урона.
				# Это гарантирует, что конус «Мгновение счастья» зафиксирует замедление и даст +25% урона.
				MarinaAbilities.apply_suppression(enemy, 1, 3, is_dot)
				if is_dot:
					enemy.statuses.dot_pending_marina_proc = true
				
				# 2. Рассчитываем урон (скорость цели уже снижена дебаффом Подавления)
				var mult := MarinaAbilities.get_ult_multiplier(attacker.eidolon, living.size(), enemy.is_elite)
				var result := calc_dmg(attacker, enemy, mult, 0.0, false, 0.0, 0.0, true) 
				
				# 3. Наносим урон Сверхспособности
				deal_damage(enemy, result.damage, attacker, attacker.element, result.crit)
				
				# 4. Пробиваем стойкость и накладываем Связывание
				apply_weakness_hit_and_delay(attacker, enemy, self)
				ToughnessSystem.on_hit_entanglement(enemy)
				
				log_message("Сверхспособность: %d урона по %s" % [int(result.damage), enemy.display_name])
			_update_marina_e4()
		SaraAbilities.ID:
			SaraAbilities.execute_ultimate(attacker, self)
		ArseniyAbilities.ID:
			if target == null or target.is_ally:
				log_message("Выберите противника!")
				return
			ArseniyAbilities.execute_ultimate(attacker, target, self) 
		PusenkovAbilities.ID:
			if target == null or target.is_ally:
				log_message("Выберите противника!")
				return
			attacker.set_meta("untargetable", true)
			if target.has_meta("priority_target") and target.get_meta("priority_target"):
				PusenkovAbilities.set_target_status(target, "dead_or_alive", self)
				log_message("Сверхспособность: Статус %s повышен до «Живым или мёртвым»!" % target.display_name)
			else:
				PusenkovAbilities.set_target_status(target, "priority", self)
				log_message("Сверхспособность: %s помечен как «Приоритетная Цель»!" % target.display_name)
			log_message("%s перешел в состояние Недосягаемости." % attacker.display_name)
			
		KaoriAbilities.ID:
			if target == null or target.is_ally:
				log_message("Выберите противника!")
				return
				
			var recast_window: int = int(attacker.get_meta("ult_recast_window", 0))
			var mult: float = 0.0
			var tgh_mult := 1.0
			
			if recast_window > 0:
				mult = 1.00 * attacker.get_effective_be() + 1.00
				attacker.set_meta("ult_recast_window", 0) 
				tgh_mult = 1.5 
				log_message("Каори производит бесплатное повторное применение сверхспособности!")
			else:
				mult = 1.00 * attacker.get_effective_be() + 1.00
				attacker.set_meta("ult_recast_window", 2) 
				
			if attacker.eidolon >= 5:
				mult *= 1.20 
				
			var result := calc_dmg(attacker, target, mult, 0.0, false, 0.0, 0.0, true) 
			deal_damage(target, result.damage, attacker, attacker.element, result.crit)
			
			ToughnessSystem.apply_weakness_hit(attacker, target, self, tgh_mult)
			gain_energy_with_err(attacker, 5.0)
		# Внутри _execute_ultimate() -> match attacker.id:
		"shoji":
			var living := get_living_enemies()
			var mult: float = 1.30
			if attacker.eidolon >= 5:
				mult *= 1.20 
				
			for enemy in living:
				# 1. ПЕРВЫМ ДЕЛОМ: Накладываем статус «Сияния» от конуса Метаморфоза
				if attacker.get_meta("light_cone_id", "") == "perfect_metamorphosis":
					enemy.set_meta("radiance_status_turns", 1)
					enemy.set_meta("radiance_owner", attacker)
					log_message("🦋 Конус Метаморфоза: на %s наложен статус «Сияние» (Горение) на 1 ход." % enemy.display_name)
					
				# 2. Накладываем/обновляем стандартное Горение Сёдзи по формуле ШПЭ (Базовый шанс 100%, 2 хода)
				if NaamaAbilities.roll_debuff(1.00, attacker, enemy, self):
					var current_turns := int(enemy.get_meta("shoji_burn_turns", 0))
					enemy.set_meta("shoji_burn_stacks", 1)
					enemy.set_meta("shoji_burn_turns", maxi(current_turns, 2))
					notify_debuff_applied(enemy, attacker)
					log_message("%s получил Горение Сёдзи на 2 хода." % enemy.display_name)
				
				# 3. Наносим прямой урон Сверхспособности Сёдзи
				var res := calc_dmg(attacker, enemy, mult, 0.0, false, 0.0, 0.0, true)
				deal_damage(enemy, res.damage, attacker, attacker.element, res.crit)
				ToughnessSystem.apply_weakness_hit(attacker, enemy, self, 1.2)
				
				# 4. И только ПОСЛЕ этого производим подрыв всех DoT-эффектов!
				explode_dots(enemy, attacker, 1.0)
				
				if enemy.statuses.break_status != "":
					enemy.statuses.break_status_turns = 3
				if enemy.statuses.suppression_stacks > 0:
					enemy.statuses.suppression_turns = 2
					
			gain_energy_with_err(attacker, 5.0)
			log_message("%s применила Сверхспособность: %d ультимативного урона по всем, DoT-эффекты обновлены и подорваны!" % [attacker.display_name, int(mult * attacker.stats.atk)])
		"dasha":
			var current_hp_ratio := attacker.get_hp_ratio()
			var lost_hp := 0.0
			
			if current_hp_ratio <= 0.30:
				var target_hp := attacker.stats.max_hp * 0.01
				lost_hp = maxf(attacker.stats.hp - target_hp, 0.0)
				attacker.stats.hp = target_hp
			else:
				var damage_self := attacker.stats.max_hp * 0.30
				lost_hp = attacker.stats.take_damage(damage_self)
				
			unit_updated.emit(attacker)
			
			if attacker.get_meta("circle_dance", false):
				if attacker.stats.hp < attacker.stats.max_hp * 0.20:
					attacker.set_meta("circle_dance", false)
					log_message("Внимание! Здоровье Даши упало ниже 20%%! Состояние «Танец кругов» автоматически сброшено.")
			
			attacker.set_meta("overload_turns", 2)
			attacker.set_meta("overload_skip_tick", true) 
			log_message("%s применила Сверхспособность, потеряв %d ХП (напрямую в обход щитов), и вошла в состояние «Перегрузка» на 2 хода!" % [attacker.display_name, int(lost_hp)])
			gain_energy_with_err(attacker, 5.0)
			trigger_accepted_sin_hp_loss(attacker, lost_hp)
		"danill":
			var mult_e2 := 1.20 if attacker.eidolon >= 2 else 1.00 
			var shield_amount := (get_effective_def_complete(attacker) * 0.25 + 300.0) * mult_e2 # Занерфлено: 40% + 400 -> 25% + 300
			
			for ally in allies:
				if ally.is_alive():
					apply_shield(ally, shield_amount, 3, "Ульта Данилла")
			gain_energy_with_err(attacker, 5.0)
			log_message("Сверхспособность: Наложен массовый щит %d на всех союзников на 3 хода." % int(shield_amount))
		"vika":
			if target == null or target.is_ally:
				log_message("Выберите врага!")
				return
				
			# E2 Крит. шанс
			if attacker.eidolon >= 2:
				if not attacker.has_meta("vika_e2_active") or not bool(attacker.get_meta("vika_e2_active")):
					attacker.set_meta("vika_e2_active", true)
					attacker.stats.crit_rate += 0.30
					log_message("Э2: крит. шанс Вики повышен на +30%% на 2 хода!")
				else:
					log_message("Э2: длительность баффа крит. шанса Вики обновлена!")
				attacker.set_meta("vika_e2_turns", 2)
				if current_unit == attacker:
					attacker.set_meta("vika_e2_skip_tick", true)
				
			var adjacent := get_adjacent_enemies(target)
			
			# Центр: 280% СА + 30% макс. ХП
			var base_dmg_central := calc_dmg(attacker, target, 2.80, 0.0, false, 0.0, 0.0, true)
			var hp_addition_central := attacker.stats.max_hp * 0.30
			var def_mult_central := DamageCalculator.calc_def_multiplier(target.stats.def)
			# ИСПРАВЛЕНО: Приведение к float для исключения ошибок нетипизированного словаря (Variant)
			var final_central: float = float(base_dmg_central.get("damage", 0.0)) + (hp_addition_central * def_mult_central)
			
			deal_damage(target, final_central, attacker, attacker.element, base_dmg_central.get("crit", false))
			ToughnessSystem.apply_weakness_hit(attacker, target, self, 1.5)
			
			# Соседи: 50% СА + 30% макс. ХП
			var hp_addition_adj := attacker.stats.max_hp * 0.30
			for adj in adjacent:
				if adj.is_alive():
					var base_dmg_adj := calc_dmg(attacker, adj, 0.50, 0.0, false, 0.0, 0.0, true)
					var def_mult_adj := DamageCalculator.calc_def_multiplier(adj.stats.def)
					# ИСПРАВЛЕНО: Приведение к float для исключения ошибок нетипизированного словаря (Variant)
					var final_adj: float = float(base_dmg_adj.get("damage", 0.0)) + (hp_addition_adj * def_mult_adj)
					deal_damage(adj, final_adj, attacker, attacker.element, base_dmg_adj.get("crit", false))
					ToughnessSystem.apply_weakness_hit(attacker, adj, self, 1.0)
					
			# След 2: Снимает все дебаффы при входе в состояние "Пробуждение"
			attacker.statuses.cleanse_all()
			log_message("След Вики: Сняты все дебаффы с %s!" % attacker.display_name)
			
			# Переход в Пробуждение
			var current_awk := int(attacker.get_meta("vika_awakening_turns", 0))
			attacker.set_meta("vika_awakening_turns", maxi(current_awk, 2))
			if current_unit == attacker:
				attacker.set_meta("vika_awk_skip_tick", true)
				
			gain_energy_with_err(attacker, 5.0)
			log_message("Сверхспособность: %s нанесла урон по %s и перешла в состояние «Пробуждение» на 2 хода!" % [attacker.display_name, target.display_name])
		"dotseva":
			var turns := 3 if attacker.eidolon >= 1 else 2
			
			attacker.set_meta("dotseva_fog_turns", turns)
			if current_unit == attacker:
				attacker.set_meta("dotseva_fog_skip_tick", true)
				
			log_message("Сверхспособность: Доцева переходит в состояние «Лёгкий туман» на %d х. Способности усилены!" % turns)
			gain_energy_with_err(attacker, 5.0)
		"milena":
			log_message("⚡ СВЕРХСПОСОБНОСТЬ МИЛЕНЫ")
			
			for ally in allies:
				if ally.is_alive() and ally != attacker:
					var is_doomed := ally.id in ["arseniy", "dasha", "shoji", "danill", "naama", "rimes", "musienko", "jeff", "valramors"]
					
					# Е6: Сверхспособность теперь восстанавливает энергию любых союзников (но активирует лишь если они Обреченные)
					if is_doomed or attacker.eidolon >= 6:
						ally.gain_energy(ally.max_energy)
						unit_updated.emit(ally)
						
					if is_doomed:
						# Е1: Атакующие Сверхспобности Обречённых, активированные Миленой, игнорируют 10% сопротивления
						if attacker.eidolon >= 1:
							ally.set_meta("milena_e1_res_pen", 0.10)
							
						queue_ultimate(ally)
						
			gain_energy_with_err(attacker, 5.0)
		"naama":
			if target == null or target.is_ally:
				var living := get_living_enemies()
				target = living[0] if not living.is_empty() else null
			if target != null:
				NaamaAbilities.execute_ultimate(attacker, target, self)
		"lenskaya":
			if target == null or target.is_ally:
				var living := get_living_enemies()
				target = living[0] if not living.is_empty() else null
			if target != null:
				LenskayaAbilities.execute_ultimate(attacker, target, self)
		"rimes":
			if target == null or target.is_ally:
				var living := get_living_enemies()
				target = living[0] if not living.is_empty() else null
			if target != null:
				RimesAbilities.execute_ultimate(attacker, target, self)
		"isaac":
			if target == null:
				var living_allies := get_living_allies()
				target = living_allies[0] if not living_allies.is_empty() else attacker
			if target != null:
				IsaacAbilities.execute_ultimate(attacker, target, self)
		"keloist":
			if target == null or target.is_ally:
				var living := get_living_enemies()
				target = living[0] if not living.is_empty() else null
			if target != null:
				KeloistAbilities.execute_ultimate(attacker, target, self)
		"musienko":
			if target == null or target.is_ally:
				var living := get_living_enemies()
				target = living[0] if not living.is_empty() else null
			if target != null:
				MusienkoAbilities.execute_ultimate(attacker, target, self)
		"joan":
			if target == null or target.is_ally:
				var living := get_living_enemies()
				target = living[0] if not living.is_empty() else null
			if target != null:
				JoanAbilities.execute_ultimate(attacker, target, self)
		"jeff":
			if target == null or target.is_ally:
				var living := get_living_enemies()
				target = living[0] if not living.is_empty() else null
			if target != null:
				JeffAbilities.execute_ultimate(attacker, target, self)
		"valramors":
			if target == null or target.is_ally:
				var living := get_living_enemies()
				target = living[0] if not living.is_empty() else null
			if target != null:
				ValramorsAbilities.execute_ultimate(attacker, target, self)
		"joan_spirit":
			JoanSpiritAbilities.execute_ultimate(attacker, self)
		"isaac_admin":
			IsaacAdminAbilities.execute_ultimate(attacker, self)
		"sara_admin":
			SaraAdminAbilities.execute_ultimate(attacker, self)
		"arseniy_admin":
			ArseniyAdminAbilities.execute_ultimate(attacker, target, self)
		"dasha_admin":
			DashaAdminAbilities.execute_ultimate(attacker, self)
		"shoji_swan":
			ShojiSwanAbilities.execute_ultimate(attacker, self)
		"katarina":
			KatarinaAbilities.execute_ultimate(attacker, target, self)
		"dotseva_crimson_tears":
			DotsevaCrimsonTearsAbilities.execute_ultimate(attacker, self)
		"lenskaya_antimatter":
			var choice: String = String(attacker.get_meta("lenskaya_am_ult_choice", "supernova"))
			match choice:
				"keeper":
					LenskayaAntimatterAbilities.choose_ult_keeper(attacker, self)
				"warrior":
					LenskayaAntimatterAbilities.choose_ult_warrior(attacker, self)
				"supernova":
					if target == null or not target.is_alive():
						var living := get_living_enemies()
						if not living.is_empty():
							target = living.pick_random()
					if target != null:
						LenskayaAntimatterAbilities.choose_ult_supernova(attacker, target, self)
		"velzebul":
			VelzebulAbilities.execute_ultimate(attacker, self)
		"marina_sky_guardian":
			MarinaSkyGuardianAbilities.execute_ultimate(attacker, self)
		"lenskaya_sky_guardian":
			LenskayaSkyGuardianAbilities.execute_ultimate(attacker, self)
		"rimes_ascension":
			RimesAscensionAbilities.execute_ultimate(attacker, self)
		"sanguinia":
			SanguiniaAbilities.execute_ultimate(attacker, self)
		"sara_harbinger":
			SaraHarbingerAbilities.execute_ultimate(attacker, self)
		"satomi":
			SatomiAbilities.execute_ultimate(attacker, self)
		"jeff_light_devourer":
			JeffLightDevourerAbilities.execute_ultimate(attacker, self)
		"musienko_light_devourer":
			MusienkoLightDevourerAbilities.execute_ultimate(attacker, target, self)
		"naama_light_devourer":
			NaamaLightDevourerAbilities.execute_ultimate(attacker, target, self)
		"danil_light_devourer":
			DanilLightDevourerAbilities.execute_ultimate(attacker, target, self)
		"matvey_sky_guardian":
			MatveySkyGuardianAbilities.execute_ultimate(attacker, target, self)
		"matvey_admin":
			MatveyAdminAbilities.execute_ultimate(attacker, target, self)
		"lenskaya_admin":
			LenskayaAdminAbilities.execute_ultimate(attacker, self)
		"rimes_admin":
			RimesAdminAbilities.execute_ultimate(attacker, target, self)
			gain_energy_with_err(attacker, 5.0)
		"kaori_sky_guardian":
			KaoriSkyGuardianAbilities.execute_ultimate(attacker, self)
		"pusenkov_sky_guardian":
			PusenkovSkyGuardianAbilities.execute_ultimate(attacker, target, self)
		"dyad":
			if attacker.has_meta("dyad_ult_already_executed"):
				attacker.remove_meta("dyad_ult_already_executed")
			else:
				DyadAbilities.execute_ultimate(attacker, target, self)
		"sicir":
			SicirAbilities.execute_ultimate(attacker, self)
		"mikhail":
			MikhailAbilities.execute_ultimate(attacker, self)
		"dotseva_sky_guardian":
			DotsevaSkyGuardianAbilities.execute_ultimate(attacker, target, self)
	if attacker.get_meta("light_cone_id", "") == "history_soaked_in_blood":
		attacker.remove_meta("blood_soaked_hit_targets")
		if bool(attacker.get_meta("blood_soaked_ult_triggered", false)):
			attacker.remove_meta("blood_soaked_ult_triggered")
			attacker.set_meta("blood_soaked_recorded_dmg", 0.0)
			log_message("🩸 Конус «История, вымоченная в крови»: Накопленный урон очищен после Сверхспособности.")
			unit_updated.emit(attacker)

	# Конус «И вновь я один»: Использование сверхспособности продвигает действие владельца вперед на 12%
	if attacker.get_meta("light_cone_id", "") == "alone_again":
		attacker.advance_action(12.0)
		log_message("🕊️ Конус «И вновь я один»: Сверхспособность продвинула действие %s на 12%%!" % attacker.display_name)
		action_order_changed.emit()

	# След 2 Вельзевул: списание временных 80 Зеро после Сверхспособности
	if attacker.has_meta("temp_velzebul_zero"):
		var temp_z: int = int(attacker.get_meta("temp_velzebul_zero", 0))
		attacker.remove_meta("temp_velzebul_zero")
		var cur_z := get_xaeroh()
		set_xaeroh(maxi(0, cur_z - temp_z))
		log_message("🩸 След 2 Вельзевул: Временные 80 Зеро списаны после Сверхспособности.")

	# ИСПРАВЛЕНО: Снимаем флаг выполнения Сверхспособности для Басни о Багровых Слезах
	if attacker.has_meta("is_casting_ultimate"):
		attacker.remove_meta("is_casting_ultimate")
	remove_meta("current_action_key") # ДОБАВЛЕНО: Безопасно снимаем флаг каста ультимейта
	finish_attack_action()
	finish_attack_recording(attacker)
	
func spend_skill_points(amount: int) -> bool:
	if skill_points < amount:
		return false
	_spend_skill_points(amount)
	return true

func _spend_skill_points(amount: int) -> void:
	skill_points -= amount
	skill_points_changed.emit(skill_points)

func get_action_preview() -> Array:
	var living: Array[CombatUnit] = []
	var active_u: CombatUnit = current_unit if phase == Phase.RUNNING else null

	for u in get_all_units():
		if u != null and u.is_alive() and not bool(u.get_meta("hide_from_action_order", false)):
			if not living.has(u):
				living.append(u)

	living.sort_custom(func(a: CombatUnit, b: CombatUnit) -> bool:
		var av_a: float = (0.0 if a.has_meta("sanguinia_extra_turn_after_current") else a.base_action_value) if a == active_u else a.action_value
		var av_b: float = (0.0 if b.has_meta("sanguinia_extra_turn_after_current") else b.base_action_value) if b == active_u else b.action_value
		if absf(av_a - av_b) < 0.001:
			if a.is_ally != b.is_ally:
				return a.is_ally
		return av_a < av_b
	)

	return living

func get_extra_crit_dmg(attacker: CombatUnit) -> float:
	if attacker.is_ally:
		var bonus := 0.0
		bonus += ArseniyAbilities.get_ally_crit_bonus(self)
		if attacker.id == PusenkovAbilities.ID:
			bonus += PusenkovAbilities.get_excess_crit_dmg_bonus(attacker)
		return bonus
	return 0.0
	
func add_calibration_stacks(unit: CombatUnit, count: int) -> void:
	var max_stacks := 25
	max_stacks += 5 # След 1: +5 к макс. лимиту (всего 30)
	if unit.eidolon >= 2:
		max_stacks += 10 # Е2: +10 к макс. лимиту (всего 40)
		
	var current := int(unit.get_meta("dotseva_calibration_stacks", 0))
	var new_stacks := mini(current + count, max_stacks)
	unit.set_meta("dotseva_calibration_stacks", new_stacks)
	unit.set_meta("dotseva_calibration_turns", 3) # Обновляем длительность до 3 ходов
	
	log_message("Калибровка Доцевой: %d/%d стаков." % [new_stacks, max_stacks])
	
	if new_stacks >= max_stacks:
		trigger_dotseva_talent_fua(unit, new_stacks)
		
func trigger_dotseva_talent_fua(unit: CombatUnit, stacks: int) -> void:
	if has_meta("lenskaya_fua_attacker_credited"):
		remove_meta("lenskaya_fua_attacker_credited")
	log_message("💥 ТАЛАНТ ДОЦЕВОЙ: Достигнут максимум Калибровки! Бонус-атака по всем целям!")
	unit.set_meta("dotseva_calibration_stacks", 0)
	unit.set_meta("dotseva_calibration_turns", 0)
	
	var mult := (5.0 * float(stacks)) / 100.0
	var living := get_living_enemies()
	
	for enemy in living:
		var res := calc_dmg(unit, enemy, mult, 0.0, false, 0.0, 0.0, false, true, "Бонус-атака")
		var def_mult := DamageCalculator.calc_def_multiplier(enemy.stats.def)
		var res_mult := DamageCalculator.get_res_multiplier(unit, enemy)
		var total_dmg := float(res.damage) + (300.0 * def_mult * res_mult)
		
		deal_damage(enemy, total_dmg, unit, unit.element, res.crit, "Бонус-атака")
	
	if has_meta("lenskaya_fua_attacker_credited"):
		remove_meta("lenskaya_fua_attacker_credited")

func calc_dmg(attacker: CombatUnit, target: CombatUnit, mult: float, element_bonus: float = 0.0, force_crit: bool = false, extra_damage_bonus: float = 0.0, extra_crit_dmg: float = 0.0, is_ultimate: bool = false, allow_crit: bool = true, tag_override: String = "", base_damage_override: float = -1.0) -> Dictionary:
	if target == null:
		return { "damage": 0.0, "crit": false }
		
	# --- ТРИГГЕР ПРЕДВАРИТЕЛЬНОГО НАЛОЖЕНИЯ ПЕРЕДАЧИ ПОРЧИ ВАЛРАМОРСА ---
	# Срабатывает до вычисления урона, чтобы первая атака наносилась по ослабленной цели
	var has_transfer: bool = false
	if attacker != null and attacker.is_ally:
		if attacker.has_meta("valramors_corruption_transfer") and bool(attacker.get_meta("valramors_corruption_transfer")):
			has_transfer = true
		elif attacker is Memosprite and (attacker as Memosprite).owner != null and (attacker as Memosprite).owner.has_meta("valramors_corruption_transfer") and bool((attacker as Memosprite).owner.get_meta("valramors_corruption_transfer")):
			has_transfer = true
			
	if has_transfer and tag_override != "DoT" and tag_override != "cant_kill_bonus_hit" and tag_override != "copied_e6" and tag_override != "debtor_proc":
		# Тратим статус сразу с атакующего, владельца и связанного духа памяти
		if attacker.has_meta("valramors_corruption_transfer"):
			attacker.remove_meta("valramors_corruption_transfer")
			unit_updated.emit(attacker)
		if attacker is Memosprite and (attacker as Memosprite).owner != null:
			var memo_owner: CombatUnit = (attacker as Memosprite).owner
			if memo_owner.has_meta("valramors_corruption_transfer"):
				memo_owner.remove_meta("valramors_corruption_transfer")
				unit_updated.emit(memo_owner)
		if "memosprites" in self:
			for sprite in memosprites:
				if sprite != null and sprite.owner == attacker and sprite.has_meta("valramors_corruption_transfer"):
					sprite.remove_meta("valramors_corruption_transfer")
					unit_updated.emit(sprite)
		
		var cur_action_key := String(get_meta("current_attack_type", ""))
		if tag_override == "Basic" or tag_override == "basic":
			cur_action_key = "basic"
		elif tag_override == "Skill" or tag_override == "skill":
			cur_action_key = "skill_q"
		elif is_ultimate:
			cur_action_key = "ultimate"
			
		var act_type := get_action_type(attacker, cur_action_key, tag_override)
		var target_to_debuff := target
		
		# Если атака бьет по площади, находим цель с наибольшим текущим ХП (под Голоданием — среди поражаемых союзников!)
		if act_type == "blast" or act_type == "group" or act_type == "bounce":
			if bool(get_meta("is_starvation_basic", false)) and target != null and target.is_ally:
				var hit_allies: Array[CombatUnit] = get_blast_targets(target)
				var highest_ally_hp: float = 0.0
				for ha in hit_allies:
					if ha != null and ha.is_alive() and ha != attacker and ha.stats.hp > highest_ally_hp:
						highest_ally_hp = ha.stats.hp
						target_to_debuff = ha
			else:
				var living := get_living_enemies()
				var highest_hp: float = 0.0
				for enemy in living:
					if enemy.is_alive() and enemy.stats.hp > highest_hp:
						highest_hp = enemy.stats.hp
						target_to_debuff = enemy
					
		if target_to_debuff:
			var valramors := get_valramors_unit()
			var ehr := ValramorsAbilities.get_valramors_ehr(valramors) if valramors else 0.0
			var eff_res := NaamaAbilities.get_effect_res(target_to_debuff)
			
			var final_chance: float = float(1.20 * (1.0 + ehr) * (1.0 - eff_res))
			if randf() < final_chance:
				apply_def_reduction(target_to_debuff, "Передача порчи (Валраморс)", 0.40, 3)
				log_message("🔮 Передача порчи: %s передал порчу на %s перед ударом! Защита цели снижена на -40%%." % [attacker.display_name, target_to_debuff.display_name])
			else:
				log_message("💨 Промах! «Передача порчи» на %s не наложилась перед ударом из-за сопротивления." % target_to_debuff.display_name)

	var is_fua: bool = (tag_override == "Бонус-атака" or tag_override == "FollowUp" or tag_override == "sicir_kneecap_fua" or tag_override == "sicir_talent_fua" or tag_override.ends_with("_fua") or tag_override == "dotseva_fua" or tag_override == "lenskaya_fua" or tag_override == "lenskaya_true_fua" or tag_override == "debtor_proc" or tag_override == "sanguinia_true_fua" or bool(get_meta("is_sanguinia_guest_fua", false)))
	
	# --- 1. РАСЧЕТ БАЗОВОГО УРОНА ---
	# Базовый урон = Множитель способности * Характеристика + Дополнительный урон
	var base_stat_val: float = attacker.stats.atk
	if attacker.id == "musienko":
		base_stat_val = float(attacker.get_meta("base_hp_original", attacker.stats.max_hp))
	elif attacker.id == "danill":
		var danill_relic_def: float = float(attacker.get_meta("relic_def_pct", 0.0))
		var effective_def: float = attacker.stats.def * (1.0 + danill_relic_def)
		var stacks: int = int(attacker.get_meta("danill_talent_stacks", 0))
		effective_def *= (1.0 + 0.10 * float(stacks))
		if attacker.has_meta("danill_trace3_def_buff") and attacker.get_meta("danill_trace3_def_buff"):
			effective_def *= 1.30
		base_stat_val = get_effective_def_complete(attacker)
	if attacker.id == "dasha_admin":
		base_stat_val = get_effective_def_complete(attacker)
	elif attacker.id == "rimes_ascension" or attacker.id == "antimatter_paws" or (attacker is Memosprite and (attacker as Memosprite).definition != null and (attacker as Memosprite).definition.id == "antimatter_paws"):
		base_stat_val = attacker.stats.max_hp
		
	# Сбор плоских баффов характеристики (СА)
	var extra_atk_flat: float = 0.0
	if attacker.has_meta("keloist_flat_atk_buff"):
		extra_atk_flat += float(attacker.get_meta("keloist_flat_atk_buff", 0.0))
	if attacker.has_meta("relic_galilean_atk_pct"):
		extra_atk_flat += attacker.stats.atk * float(attacker.get_meta("relic_galilean_atk_pct", 0.0))
	if attacker.has_meta("relic_silhouette_atk_pct"):
		extra_atk_flat += attacker.stats.atk * float(attacker.get_meta("relic_silhouette_atk_pct", 0.0))
		
	var milena_flat_atk: float = 0.0
	var milena := get_milena_unit()
	if milena and milena.is_alive() and attacker.is_ally:
		var milena_relic_pct: float = float(milena.get_meta("relic_atk_pct", 0.0))
		var milena_eff_atk: float = milena.stats.atk * (1.0 + milena_relic_pct)
		if attacker.id != "milena":
			milena_flat_atk += milena_eff_atk * 0.05

	var vika_flat: float = 0.0
	if attacker.id == "vika" and attacker.has_meta("vika_e_atk_buff"):
		vika_flat = float(attacker.get_meta("vika_e_atk_buff", 0.0))
	
	var pusenkov_sg := get_pusenkov_sky_guardian_unit()
	if pusenkov_sg != null and pusenkov_sg.is_alive() and attacker.is_ally:
		if int(pusenkov_sg.get_meta("pusenkov_gleam_of_dreams_turns", 0)) > 0:
			extra_atk_flat += pusenkov_sg.stats.atk * 0.15 + 220.0
	
	var valramors_debuff_pct: float = 0.0
	if attacker != null and attacker.has_meta("valramors_talent_turns") and int(attacker.get_meta("valramors_talent_turns", 0)) > 0:
		valramors_debuff_pct = -0.15
		
	var q_flat: float = 0.0
	var q_pct: float = 0.0
	if attacker.has_meta("arseniy_q_turns") and int(attacker.get_meta("arseniy_q_turns", 0)) > 0:
		q_pct = float(attacker.get_meta("arseniy_q_atk_percent", 0.0))
		q_flat = float(attacker.get_meta("arseniy_q_atk_flat", 0.0))

	# Процентные баффы характеристики (СА)
	var stat_multiplier: float = 1.0 + q_pct + attacker.statuses.self_atk_buff_percent + attacker.statuses.atk_buff_percent + valramors_debuff_pct
	if attacker.has_meta("relic_atk_pct"):
		stat_multiplier += float(attacker.get_meta("relic_atk_pct", 0.0))
	if attacker.has_meta("faction_chaos_atk_pct"):
		stat_multiplier += float(attacker.get_meta("faction_chaos_atk_pct", 0.0))
	if attacker.has_meta("faction_empyrean_atk_pct"):
		stat_multiplier += float(attacker.get_meta("faction_empyrean_atk_pct", 0.0))
	if attacker.has_meta("lc_atk_pct_bonus"):
		stat_multiplier += float(attacker.get_meta("lc_atk_pct_bonus", 0.0))
	if attacker.has_meta("lenskaya_trace3_atk_percent"):
		stat_multiplier += float(attacker.get_meta("lenskaya_trace3_atk_percent", 0.0))
	if attacker.has_meta("save_world_plan_stacks"):
		stat_multiplier += 0.04 * float(attacker.get_meta("save_world_plan_stacks", 0))
	
	var js_unit := get_joan_spirit_unit()
	if js_unit and js_unit.is_alive():
		var gold_stacks: int = int(js_unit.get_meta("joan_gold_remnants", 0))
		stat_multiplier += float(gold_stacks) * 0.04

	# Талант Михаила: +2% СА за каждый уровень Лидерства
	if attacker != null and attacker.has_meta("mikhail_leadership_stacks"):
		var l_st: int = int(attacker.get_meta("mikhail_leadership_stacks", 0))
		if l_st > 0:
			stat_multiplier += float(l_st) * 0.02

	# Конус «Течение крови»: +5% СА за стак бонус-атак (макс 14)
	if attacker != null and attacker.has_meta("flow_of_blood_atk_pct"):
		stat_multiplier += float(attacker.get_meta("flow_of_blood_atk_pct", 0.0))

	# Звёздный проводник Матвей • Хранитель небес: СА всех духов памяти +30% ([2]) / +45% ([3])
	if attacker is Memosprite and get_radiance_count() >= 2 and get_chosen_star_guide() == "matvey_sky_guardian":
		stat_multiplier += 0.45 if get_radiance_count() >= 3 else 0.30

	# Планарный сет: Сияющий Детройт (+12% СА если Скорость >= 120)
	if attacker.has_meta("has_set_detroit") and attacker.stats.get_effective_spd() >= 120.0:
		stat_multiplier += 0.12

	# Планарный сет: Лаборатория сгинувшего края (+8% СА пати за каждого союзника с сетом и СКР >= 120)
	if attacker.is_ally:
		var lost_edge_count: int = 0
		for ally in allies:
			if ally is CombatUnit and ally.is_alive() and ally.has_meta("has_set_lost_edge"):
				if ally.stats.get_effective_spd() >= 120.0:
					lost_edge_count += 1
		if lost_edge_count > 0:
			stat_multiplier += 0.08 * float(lost_edge_count)
	
	# След 2 Айзека Админа: +30% СА на 2 хода после Навыка Е
	if attacker != null and attacker.has_meta("isaac_admin_trace2_atk_turns") and int(attacker.get_meta("isaac_admin_trace2_atk_turns", 0)) > 0:
		stat_multiplier += 0.30
			
	if milena and milena.is_alive() and attacker.is_ally:
		if int(milena.get_meta("milena_overtone_turns", 0)) > 0:
			stat_multiplier += 0.30
			
	# Бафф статуса «Партнёр по сцене» (+15% СА)
	if attacker.has_meta("stage_partner_turns") and int(attacker.get_meta("stage_partner_turns", 0)) > 0:
		stat_multiplier += 0.15
		
	# Бафф статуса «Пылающее солнце» (+40% СА)
	if attacker.has_meta("blazing_sun_turns") and int(attacker.get_meta("blazing_sun_turns", 0)) > 0:
		stat_multiplier += 0.40
	if attacker != null and int(attacker.get_meta("jeff_caress_atk_turns", 0)) > 0:
		stat_multiplier += 0.20 * float(clampi(int(attacker.get_meta("jeff_caress_atk_stacks", 0)), 0, 2))

	# Бафф Таланта Сёдзи (+50% СА на 2 хода при сбросе 90 Векторов)
	if attacker.has_meta("shoji_swan_atk_turns") and int(attacker.get_meta("shoji_swan_atk_turns", 0)) > 0:
		stat_multiplier += 0.50

	# Бафф Силы Атаки от Таланта Доцевой • Багровые слёзы («Закрой глаза»)
	if attacker.has_meta("doceva_tears_atk_buff_pct"):
		stat_multiplier += float(attacker.get_meta("doceva_tears_atk_buff_pct", 0.0))

	# Бафф Силы Атаки от метки Навыка Q Катарины
	if attacker.has_meta("katarina_q_ally_atk_buff_turns") and int(attacker.get_meta("katarina_q_ally_atk_buff_turns", 0)) > 0:
		stat_multiplier += 0.15
		
	# Бафф Силы Атаки Ленской при выходе из «В изнанке» (+40% на 3 хода)
	if attacker.has_meta("lenskaya_am_atk_buff_turns") and int(attacker.get_meta("lenskaya_am_atk_buff_turns", 0)) > 0:
		stat_multiplier += 0.40
		
	# Бафф Силы Атаки команды от Навыка E «Хранитель Ничто»
	if attacker.has_meta("lenskaya_am_team_atk_turns") and int(attacker.get_meta("lenskaya_am_team_atk_turns", 0)) > 0:
		extra_atk_flat += float(attacker.get_meta("lenskaya_am_team_atk_boost", 0.0))
		
	# Бафф Силы Атаки команды от светового конуса «Беспечные деньки» (+20% на 1 ход)
	if attacker.has_meta("carefree_days_team_atk_turns") and int(attacker.get_meta("carefree_days_team_atk_turns", 0)) > 0:
		stat_multiplier += float(attacker.get_meta("carefree_days_team_atk_buff", 0.20))
		
	# Бафф Силы Атаки союзникам Антиматерии от Следа 3 Вельзевул (+10% за каждое сердце, макс +40%)
	var velz_t3_unit := get_velzebul_unit()
	if velz_t3_unit and velz_t3_unit.is_alive() and is_antimatter_member(attacker):
		var hearts: int = int(velz_t3_unit.get_meta("velzebul_sinful_hearts", 0))
		stat_multiplier += minf(float(hearts) * 0.10, 0.40)
	
	# Баффы Силы Атаки от Сангинии Ял (Навык Q, «Готовьтесь...», Эйдолон 4)
	if attacker.has_meta("sanguinia_q_atk_turns") and int(attacker.get_meta("sanguinia_q_atk_turns", 0)) > 0:
		stat_multiplier += float(attacker.get_meta("sanguinia_q_atk_buff", 0.40))
	if attacker.has_meta("sanguinia_prep_atk_turns") and int(attacker.get_meta("sanguinia_prep_atk_turns", 0)) > 0:
		stat_multiplier += float(attacker.get_meta("sanguinia_prep_atk_buff", 0.60))
	if attacker.has_meta("sanguinia_e4_atk_turns") and int(attacker.get_meta("sanguinia_e4_atk_turns", 0)) > 0:
		stat_multiplier += float(attacker.get_meta("sanguinia_e4_atk_buff", 0.40))
	
	if attacker.id == "valramors":
		var is_active := (attacker.slot_index == 0) or (attacker.eidolon >= 6)
		if is_active:
			var ehr := ValramorsAbilities.get_valramors_ehr(attacker)
			stat_multiplier += ehr

	var final_scaling_stat: float = base_stat_val * stat_multiplier + extra_atk_flat + milena_flat_atk + vika_flat + q_flat + attacker.statuses.atk_buff_flat

	# Учет дополнительного плоского урона
	var flat_additional_damage: float = 0.0
	if tag_override == "debtor_proc":
		var cal_stacks := int(attacker.get_meta("dotseva_calibration_stacks", 0))
		flat_additional_damage = 300.0 + (cal_stacks * 80.0)
	elif tag_override == "dotseva_fua" or tag_override == "Бонус-атака":
		flat_additional_damage = 300.0
	elif attacker.id == "dotseva":
		var cur_attack: String = String(get_meta("current_attack_type", ""))
		if cur_attack == "skill_q" or tag_override == "Skill":
			flat_additional_damage = 300.0 # Обычный Q дает +300 к урону
		elif tag_override == "dotseva_fua_normal":
			flat_additional_damage = 350.0

	var crit_rate_sum: float = attacker.stats.crit_rate
	if attacker.id == "lenskaya":
		var manipulation: int = int(attacker.get_meta("lenskaya_manipulation", 0))
		crit_rate_sum += float(clampi(manipulation, 0, 15)) * 0.05
	elif attacker.id == "rimes":
		var stacks: int = int(attacker.get_meta("rimes_talent_stacks", 0))
		var max_stacks: int = 6 if attacker.eidolon >= 1 else 4
		if stacks == max_stacks:
			crit_rate_sum += 0.35
		if attacker.has_meta("rimes_isolation_target"):
			crit_rate_sum += 0.20

	var sara_u := get_sara_admin_unit()
	if sara_u and sara_u.is_alive() and attacker.is_ally:
		if get_console_vectors() >= 30:
			crit_rate_sum += 0.20

	var velz_talent_unit := get_velzebul_unit()
	if velz_talent_unit and velz_talent_unit.is_alive() and attacker != null and attacker.is_ally:
		var z_tiers: int = mini(6, int(floor(float(get_xaeroh()) / 30.0)))
		if z_tiers > 0:
			crit_rate_sum += float(z_tiers) * 0.05

	var marina_sg_unit := get_marina_sky_guardian_unit()
	if marina_sg_unit and marina_sg_unit.is_alive():
		if MarinaSkyGuardianAbilities.is_in_skill_q_link(attacker, marina_sg_unit, self):
			crit_rate_sum += float(marina_sg_unit.get_meta("marina_sk_link_crit_rate", 0.0))

	# Сара • Предвестница войны: Эйдолон 1 (+20% КШ другим союзникам при 30 стаках Погружения)
	var sara_h_cr_u := get_sara_harbinger_unit()
	if sara_h_cr_u and sara_h_cr_u.is_alive() and sara_h_cr_u.eidolon >= 1:
		if int(sara_h_cr_u.get_meta("sara_immersion_stacks", 0)) >= 30:
			if attacker != null and attacker.is_ally and attacker != sara_h_cr_u and attacker.id != "sara_harbinger":
				crit_rate_sum += 0.20

	var s_chk := get_sicir_unit()
	if attacker == s_chk and s_chk != null and s_chk.is_alive() and SicirAbilities.is_zone_active(s_chk) and s_chk.eidolon >= 2:
		crit_rate_sum += 0.60

	if attacker != null and attacker.id == "musienko_light_devourer":
		MusienkoLightDevourerAbilities.sync_dynamic_auras(attacker, self)
		if attacker.eidolon >= 2:
			crit_rate_sum += MusienkoLightDevourerAbilities.get_e2_crit_rate_bonus(attacker)

	var base_damage: float = mult * final_scaling_stat + flat_additional_damage
	if base_damage_override >= 0.0:
		base_damage = base_damage_override

	# --- 2. МНОЖИТЕЛЬ ПОВЫШЕНИЯ УРОНА (Outgoing DMG Boost) ---
	var attack_element: int = attacker.element
	if attacker.has_meta("current_attack_element"):
		attack_element = int(attacker.get_meta("current_attack_element"))
	
	var elem_dmg_bonus: float = 0.0
	var owner_unit: CombatUnit = (attacker as Memosprite).owner if attacker is Memosprite else null
	match attack_element:
		CombatConstants.Element.PHYSICAL:
			elem_dmg_bonus = float(attacker.get_meta("relic_phys_dmg_bonus", 0.0))
			if elem_dmg_bonus == 0.0 and owner_unit != null:
				elem_dmg_bonus = float(owner_unit.get_meta("relic_phys_dmg_bonus", 0.0))
		CombatConstants.Element.QUANTUM:
			elem_dmg_bonus = float(attacker.get_meta("relic_quantum_dmg_bonus", 0.0))
			if elem_dmg_bonus == 0.0 and owner_unit != null:
				elem_dmg_bonus = float(owner_unit.get_meta("relic_quantum_dmg_bonus", 0.0))
		CombatConstants.Element.ICE:
			elem_dmg_bonus = float(attacker.get_meta("relic_ice_dmg_bonus", 0.0))
			if elem_dmg_bonus == 0.0 and owner_unit != null:
				elem_dmg_bonus = float(owner_unit.get_meta("relic_ice_dmg_bonus", 0.0))
		CombatConstants.Element.FIRE:
			elem_dmg_bonus = float(attacker.get_meta("relic_fire_dmg_bonus", 0.0))
			if elem_dmg_bonus == 0.0 and owner_unit != null:
				elem_dmg_bonus = float(owner_unit.get_meta("relic_fire_dmg_bonus", 0.0))
		CombatConstants.Element.WIND:
			elem_dmg_bonus = float(attacker.get_meta("relic_wind_dmg_bonus", 0.0))
			if elem_dmg_bonus == 0.0 and owner_unit != null:
				elem_dmg_bonus = float(owner_unit.get_meta("relic_wind_dmg_bonus", 0.0))
		CombatConstants.Element.LIGHTNING:
			elem_dmg_bonus = float(attacker.get_meta("relic_lightning_dmg_bonus", 0.0))
			if elem_dmg_bonus == 0.0 and owner_unit != null:
				elem_dmg_bonus = float(owner_unit.get_meta("relic_lightning_dmg_bonus", 0.0))
		CombatConstants.Element.IMAGINARY:
			elem_dmg_bonus = float(attacker.get_meta("relic_imaginary_dmg_bonus", 0.0))
			if elem_dmg_bonus == 0.0 and owner_unit != null:
				elem_dmg_bonus = float(owner_unit.get_meta("relic_imaginary_dmg_bonus", 0.0))

	var dmg_boost_sum: float = attacker.stats.damage_bonus + elem_dmg_bonus + element_bonus + extra_damage_bonus
	if int(attacker.get_meta("naama_ld_non_ld_dmg_turns", 0)) > 0:
		dmg_boost_sum += 0.30
	if int(attacker.get_meta("naama_ld_e1_turns", 0)) > 0:
		dmg_boost_sum += 0.50
	if int(attacker.get_meta("naama_ld_trace3_dmg_turns", 0)) > 0:
		dmg_boost_sum += 0.30
	var sg_id: String = get_chosen_star_guide()
	if sg_id != "":
		var sg_has_candy := false
		for ally in allies:
			if ally != null and ally.is_alive() and ally.id == sg_id and ally.get_meta("light_cone_id", "") == "my_favorite_candy":
				sg_has_candy = true
				break
		if sg_has_candy:
			var is_remembrance_attacker := false
			if attacker is Memosprite:
				var m_owner: CombatUnit = (attacker as Memosprite).owner
				is_remembrance_attacker = m_owner != null and m_owner.path == CombatConstants.Path.REMEMBRANCE
			elif attacker.path == CombatConstants.Path.REMEMBRANCE:
				is_remembrance_attacker = true
			if is_remembrance_attacker:
				dmg_boost_sum += 0.30
	if attacker is Memosprite:
		if get_radiance_count() >= 2 and get_chosen_star_guide() == "marina_sky_guardian":
			dmg_boost_sum += 0.30 if get_radiance_count() >= 3 else 0.20
		if attacker.has_meta("marina_sk_e6_dmg_buff_turns"):
			dmg_boost_sum += 0.50
		if attacker.has_meta("paws_trace3_stacks"):
			var t3_st := int(attacker.get_meta("paws_trace3_stacks", 0))
			if t3_st > 0:
				dmg_boost_sum += float(t3_st) * 0.05
	
	# Бафф умения «Тучи прочь» (+80% наносимого урона)
	if attacker != null and attacker.has_meta("clouds_away_dmg_buff_turns") and int(attacker.get_meta("clouds_away_dmg_buff_turns", 0)) > 0:
		dmg_boost_sum += float(attacker.get_meta("clouds_away_dmg_buff_val", 0.80))

	# Эйдолон 1 Матвея: когда активен Хикари, урон всех союзников и их духов +30%
	var matvey_e1_ref := MatveySkyGuardianAbilities.get_matvey_unit(self)
	if matvey_e1_ref and matvey_e1_ref.is_alive() and matvey_e1_ref.eidolon >= 1 and attacker != null and attacker.is_ally:
		if String(matvey_e1_ref.get_meta("active_memosprite", "rimes")) == "hikari":
			dmg_boost_sum += 0.30

	# Талант Раймса • Восхождение: +15% наносимого урона за стак (до 3 раз) для Раймса и Лап
	var rimes_asc_dmg_u := get_rimes_ascension_unit()
	if rimes_asc_dmg_u and rimes_asc_dmg_u.is_alive():
		var is_rimes_or_paws := (attacker == rimes_asc_dmg_u) or (attacker is Memosprite and (attacker as Memosprite).owner == rimes_asc_dmg_u)
		if is_rimes_or_paws:
			var t_stacks: int = int(rimes_asc_dmg_u.get_meta("talent_dmg_stacks", 0))
			if t_stacks > 0:
				dmg_boost_sum += float(t_stacks) * 0.15
	
	# Конус «Нити мнемы»: +8% наносимого урона за каждый стак Почитания памяти (макс 4)
	if attacker.has_meta("mnema_reverence_stacks"):
		var mnema_stk := int(attacker.get_meta("mnema_reverence_stacks", 0))
		if mnema_stk > 0:
			dmg_boost_sum += float(mnema_stk) * 0.08

	# Сара • Предвестница войны: Базовая/Усиленная базовая +5% за стак Таланта (макс 10)
	if attacker != null and attacker.id == "sara_harbinger":
		var cur_a_key := String(get_meta("current_attack_type", ""))
		if tag_override in ["Basic", "basic", "EnhancedBasic", "enhanced_basic"] or cur_a_key in ["basic", "enhanced_basic"]:
			var b_stacks := int(attacker.get_meta("sara_basic_talent_stacks", 0))
			if b_stacks > 0:
				dmg_boost_sum += float(b_stacks) * 0.05
		# Талант «Погружение»: +1.5% наносимого урона за каждый уровень (макс 30)
		var imm_st := int(attacker.get_meta("sara_immersion_stacks", 0))
		if imm_st > 0:
			dmg_boost_sum += float(imm_st) * 0.015

	# Эйдолон 2 Михаила: +10% урона по противникам с ослаблениями
	if attacker != null and attacker.id == "mikhail" and attacker.eidolon >= 2 and target != null and get_unit_debuff_count(target) > 0:
		dmg_boost_sum += 0.10
	
	var final_is_ultimate: bool = is_ultimate or (get_meta("current_action_key", "") == "ultimate")
	# --- СВЕТОВЫЕ КОНУСЫ: БАФФЫ НАНОСИМОГО УРОНА ---
	var lc_equipped: String = attacker.get_meta("light_cone_id", "")
	var cur_act_key := String(get_meta("current_attack_type", ""))
	var is_basic_or_skill: bool = (tag_override == "Basic" or tag_override == "basic" or tag_override == "Skill" or tag_override == "skill" or cur_act_key == "basic" or cur_act_key == "skill_q" or cur_act_key == "skill_e")
	
	# 1. Конус «Апокалипсис»: Базовая атака и навыки +18% урона
	if lc_equipped == "apocalypse":
		if is_basic_or_skill and not final_is_ultimate and not is_fua:
			dmg_boost_sum += 0.18
			
	# 2. Конус «Пробуждение зверя»: Урон +25% (+30% если % ХП врага >= % ХП владельца)
	if lc_equipped == "beast_awakening":
		dmg_boost_sum += 0.25
		if target != null and attacker.stats.max_hp > 0 and target.stats.max_hp > 0:
			var owner_hp_ratio := attacker.stats.hp / attacker.stats.max_hp
			var target_hp_ratio := target.stats.hp / target.stats.max_hp
			if target_hp_ratio >= owner_hp_ratio:
				dmg_boost_sum += 0.30
				
	# 3. Конусы DoT-урона: «Пустота» (+20%) и «Что есть реальность?» (+38%)
	if tag_override == "DoT":
		if lc_equipped == "void_dot":
			dmg_boost_sum += 0.20
		elif lc_equipped == "what_is_reality":
			dmg_boost_sum += 0.38
	
	# 4. Конус «Отголоски прошлого»: Урон Сверхспособности -30%
	if final_is_ultimate and lc_equipped == "echoes_of_the_past":
		dmg_boost_sum -= 0.30
		
	# 5. Конус «План по спасению мира»: Урон бонус-атак +30%
	if is_fua and lc_equipped == "save_the_world_plan":
		dmg_boost_sum += 0.30

	# Конус «Последнее лето»: Урон бонус-атак владельца (и его призываемых существ) +30%
	if is_fua:
		var is_last_summer_wearer: bool = (lc_equipped == "last_summer")
		if not is_last_summer_wearer and attacker is Memosprite and (attacker as Memosprite).owner != null:
			is_last_summer_wearer = ((attacker as Memosprite).owner.get_meta("light_cone_id", "") == "last_summer")
		elif not is_last_summer_wearer and attacker.has_meta("owner_unit"):
			var o_ls: CombatUnit = attacker.get_meta("owner_unit")
			if o_ls != null and o_ls.get_meta("light_cone_id", "") == "last_summer":
				is_last_summer_wearer = true
		if is_last_summer_wearer:
			dmg_boost_sum += 0.30
		
	# ИСПРАВЛЕНО: Безопасное определение ультимейта по метаданным (решает проблему сброса Е1 при перерасчете)
	
	
	if battle_mode == "level_6" and attacker != null and attacker.path == CombatConstants.Path.ERUDITION:
		dmg_boost_sum += 0.20
	
	
	# Конус «Течение крови»: Урон Базовой и Усиленной Базовой атаки по целям с пониженной СА +60%
	if lc_equipped == "flow_of_blood":
		var is_basic_attack: bool = (tag_override == "Basic" or tag_override == "basic" or tag_override == "EnhancedBasic" or tag_override == "enhanced_basic" or cur_act_key == "basic" or cur_act_key == "enhanced_basic")
		if is_basic_attack and not final_is_ultimate and not is_fua:
			var has_atk_reduction: bool = false
			if target != null:
				if target.statuses != null and target.statuses.atk_buff_percent < 0.0:
					has_atk_reduction = true
				elif int(target.get_meta("sicir_zone_atk_debuff_count", 0)) > 0:
					has_atk_reduction = true
				elif target.has_meta("atk_reduction") or target.has_meta("atk_down"):
					has_atk_reduction = true
			if has_atk_reduction:
				dmg_boost_sum += 0.60

	# Палящий взор: +30% урона следующего Навыка Е
	if attacker.get_meta("light_cone_id", "") == "scorching_gaze":
		var cur_atk_type := String(get_meta("current_attack_type", ""))
		if (cur_atk_type == "skill_e" or tag_override == "Skill") and attacker.has_meta("scorching_gaze_next_e_buff"):
			dmg_boost_sum += 0.30
			
	# Ощути моё присутствие: +25% урона при 3 стаках
	if attacker.has_meta("feel_presence_dmg_bonus"):
		dmg_boost_sum += float(attacker.get_meta("feel_presence_dmg_bonus", 0.0))
		
	if final_is_ultimate:
		if attacker.get_meta("light_cone_id", "") == "database":
			dmg_boost_sum += 0.30
		if attacker.get_meta("light_cone_id", "") == "moment_of_happiness":
			var target_spd_reduced := false
			if target.stats.get_effective_spd() < target.stats.spd:
				target_spd_reduced = true
			elif target.statuses.imaginary_spd_debuff_turns > 0 or target.statuses.suppression_stacks > 0:
				target_spd_reduced = true
			if target_spd_reduced:
				dmg_boost_sum += 0.25
	

		
	if attacker.has_meta("in_fog_buff") and attacker.get_meta("in_fog_buff"):
		dmg_boost_sum += 1.0
		attacker.set_meta("in_fog_buff", false)
				
		# 1. Е1 Жоана: повышает урон СВЕРХСПОСОБНОСТЕЙ персонажей Эрудиции на 10%
		var joan_unit = get_joan_unit()
		if joan_unit and joan_unit.is_alive() and joan_unit.eidolon >= 1:
			if attacker.path == CombatConstants.Path.ERUDITION:
				dmg_boost_sum += 0.10
				# Лог пишется только во время основного хода, чтобы избежать спама при перерасчете
				if not is_ultimate: 
					log_message("⚡ Эйдолон 1 Жоана: Урон Сверхспособности Эрудита %s повышен на 10%%." % attacker.display_name)
	
	if attacker.is_ally: # ИСПРАВЛЕНО: Конус больше не баффает противников с совпадающим элементом!
		for ally in allies:
			if ally.is_alive() and ally.get_meta("light_cone_id", "") == "better_world":
				if attacker.element == ally.element:
					dmg_boost_sum += 0.20
					break
					
	if is_fua:
		var lenskaya_ref := get_lenskaya_unit()
		if lenskaya_ref and lenskaya_ref.is_alive():
			var manipulation: int = int(lenskaya_ref.get_meta("lenskaya_manipulation", 0))
			dmg_boost_sum += float(clampi(manipulation, 0, 15)) * 0.03
		var sanguinia_ref := get_sanguinia_unit()
		if sanguinia_ref and sanguinia_ref.is_alive():
			var waves: int = int(sanguinia_ref.get_meta("sanguinia_waves", 0))
			dmg_boost_sum += float(waves) * 0.02
			if sanguinia_ref.eidolon >= 1:
				dmg_boost_sum += 0.15
		if attacker.has_meta("set_galilean_2") or attacker.has_meta("set_galilean_4"):
			dmg_boost_sum += 0.20
		if attacker.has_meta("has_set_irkutsk"):
			var i_stacks: int = int(attacker.get_meta("relic_irkutsk_feat_stacks", 0))
			dmg_boost_sum += 0.05 * float(i_stacks)
		if attacker.has_meta("lenskaya_tech_fua_buff_turns") and int(attacker.get_meta("lenskaya_tech_fua_buff_turns", 0)) > 0:
			dmg_boost_sum += 0.40
		if attacker.is_ally:
			for ally in allies:
				if ally.is_alive() and ally.get_meta("light_cone_id", "") == "save_the_world_plan":
					if int(ally.get_meta("save_world_plan_stacks", 0)) >= 10:
						dmg_boost_sum += 0.20
						break
			if battle_mode == "level_18" or battle_mode == "level_31":
				dmg_boost_sum += 0.35
			elif battle_mode == "level_36":
				var has_slave := false
				for e in enemies:
					if e != null and e.is_alive() and e.id == "antimatter_slave":
						has_slave = true
						break
				if has_slave:
					dmg_boost_sum += 0.45

	if attacker.has_meta("sanguinia_talent_dmg_boost"):
		dmg_boost_sum += float(attacker.get_meta("sanguinia_talent_dmg_boost", 1.00))
	if attacker.has_meta("sanguinia_e2_dmg_turns") and int(attacker.get_meta("sanguinia_e2_dmg_turns", 0)) > 0:
		dmg_boost_sum += float(attacker.get_meta("sanguinia_e2_dmg_buff", 0.60))

	# Талант Пусенкова: +50% урона Рауни за стак (до 3 стаков)
	if attacker.id == "rauni_memosprite" or bool(attacker.get_meta("is_rauni", false)):
		var rauni_stacks: int = int(attacker.get_meta("pusenkov_talent_dmg_stacks", 0))
		if rauni_stacks > 0 and int(attacker.get_meta("pusenkov_talent_dmg_turns", 0)) > 0:
			dmg_boost_sum += float(rauni_stacks) * 0.50

	if attacker.has_meta("set_chaos_4") and (attacker.stats.hp / attacker.stats.max_hp) < 0.50:
		dmg_boost_sum += 0.20
	if attacker.has_meta("set_lava_fighter_4") and current_unit != attacker:
		dmg_boost_sum += 0.20
	if attacker.has_meta("set_hope_beam_4"):
		var cur_attack: String = String(get_meta("current_attack_type", ""))
		if cur_attack == "skill_q" or cur_attack == "skill_e":
			dmg_boost_sum += 0.12
		if attacker.has_meta("hope_beam_ult_buff") and attacker.get_meta("hope_beam_ult_buff"):
			dmg_boost_sum += 0.12
			
	if attacker.has_meta("has_set_krasnodar"):
		if crit_rate_sum >= 0.50: # ИСПРАВЛЕНО: Сверяется с динамическим КШ в бою
			if is_ultimate or is_fua:
				dmg_boost_sum += 0.15
				
	if attacker.has_meta("has_set_other_side_universe"):
		if crit_rate_sum >= 0.70:
			# ИСПРАВЛЕНО: Переименовали переменную в is_osu_basic_skill во избежание конфликта
			var is_osu_basic_skill: bool = (tag_override == "Basic" or tag_override == "basic" or tag_override == "Skill" or tag_override == "skill" or tag_override == "debtor_proc" or tag_override == "copied_e6")
			if is_osu_basic_skill and not is_ultimate and not is_fua:
				dmg_boost_sum += 0.20

	if attacker.id == "dotseva":
		var enemy_count := get_living_enemies().size()
		dmg_boost_sum += 0.10 * float(enemy_count)
		
	if attacker.has_meta("academy_dmg_bonus_turns") and int(attacker.get_meta("academy_dmg_bonus_turns", 0)) > 0:
		dmg_boost_sum += 0.30
		
	# Аномалии подземелий (Dungeon Anomalies DMG Boost)
	if attacker != null and attacker.is_ally:
		if battle_mode == "dungeon_academy":
			if attacker.element == CombatConstants.Element.ICE or attacker.element == CombatConstants.Element.QUANTUM:
				dmg_boost_sum += 0.30
			if target != null and (target.statuses.skip_next_turn or target.statuses.toughness_broken or target.toughness <= 0.0):
				dmg_boost_sum += 0.40
		elif battle_mode == "dungeon_hq":
			if attacker.element == CombatConstants.Element.FIRE or attacker.element == CombatConstants.Element.PHYSICAL:
				dmg_boost_sum += 0.30
		elif battle_mode == "dungeon_kitchens":
			if attacker.element == CombatConstants.Element.LIGHTNING or attacker.element == CombatConstants.Element.IMAGINARY:
				dmg_boost_sum += 0.30
			if attacker.has_meta("dungeon_kitchens_atk_turns") and int(attacker.get_meta("dungeon_kitchens_atk_turns", 0)) > 0:
				dmg_boost_sum += 0.20
		elif battle_mode == "dungeon_dam":
			if attacker.element == CombatConstants.Element.WIND:
				dmg_boost_sum += 0.30
			if attacker.has_meta("dungeon_dam_heal_buff_turns") and int(attacker.get_meta("dungeon_dam_heal_buff_turns", 0)) > 0:
				dmg_boost_sum += 0.20
		elif battle_mode == "dungeon_dawn_chaos":
			if attacker.current_shield > 0.0:
				dmg_boost_sum += 0.30
		elif battle_mode == "dungeon_as_house":
			if is_fua:
				dmg_boost_sum += 0.50
		elif battle_mode == "planar_empyreans":
			if attacker.stats.get_effective_spd() >= 120.0:
				dmg_boost_sum += 0.35
		elif battle_mode == "planar_slums":
			if final_is_ultimate or is_fua:
				dmg_boost_sum += 0.40
				
		if attacker.has_meta("dungeon_slums_stacks") and int(attacker.get_meta("dungeon_slums_turns", 0)) > 0:
			dmg_boost_sum += float(attacker.get_meta("dungeon_slums_stacks", 0)) * 0.30
	
	# Расчет эффектов Следа 2 Жоана при 1 противнике на поле
	var joan_unit = get_joan_unit()
	if joan_unit and joan_unit.is_alive() and get_living_enemies().size() == 1:
		var cur_action_key := String(get_meta("current_attack_type", ""))
		if tag_override == "Basic" or tag_override == "basic":
			cur_action_key = "basic"
		elif tag_override == "Skill" or tag_override == "skill":
			cur_action_key = "skill_q"
		elif is_ultimate:
			cur_action_key = "ultimate"
			
		var act_type := get_action_type(attacker, cur_action_key, tag_override)
		
		if act_type == "blast":
			dmg_boost_sum += 0.10 # Взрывные атаки +10%
			log_message("⚡ След 2 Жоана: Взрывная атака %s наносит на 10%% больше урона единственной цели!" % attacker.display_name)
		elif act_type == "group":
			dmg_boost_sum += 0.75 # Групповые атаки +75%
			log_message("⚡ След 2 Жоана: Групповая атака %s наносит на 75%% больше урона единственной цели!" % attacker.display_name)
			
	# 2. Е2 Жоана: повышает урон самого Жоана по целям с меткой «Не промахнись» на 20%
	if attacker.id == "joan" and attacker.eidolon >= 2:
		if target.has_meta("joan_dont_miss_turns") and int(target.get_meta("joan_dont_miss_turns", 0)) > 0:
			dmg_boost_sum += 0.20
			log_message("⚡ Эйдолон 2 Жоана: Урон Жоана по цели %s с меткой повышен на 20%%!" % target.display_name)
	
	if attacker.has_meta("inevitable_fall_wrath_turns") and int(attacker.get_meta("inevitable_fall_wrath_turns", 0)) > 0:
		dmg_boost_sum += 0.30
		
	if attacker.has_meta("isaac_dmg_buff_turns") and int(attacker.get_meta("isaac_dmg_buff_turns", 0)) > 0:
		dmg_boost_sum += 0.50
		
	if attacker.has_meta("level19_dmg_buff"):
		dmg_boost_sum += float(attacker.get_meta("level19_dmg_buff", 0.0))
	if attacker.has_meta("level29_dmg_buff"):
		dmg_boost_sum += float(attacker.get_meta("level29_dmg_buff", 0.0))
	if attacker.has_meta("level39_dmg_buff"):
		dmg_boost_sum += float(attacker.get_meta("level39_dmg_buff", 0.0))
	if battle_mode == "level_31" and (attacker is Memosprite or bool(attacker.get_meta("is_memosprite", false))):
		dmg_boost_sum += 0.35
	if battle_mode == "level_28" and attacker.is_ally and (attack_element == CombatConstants.Element.QUANTUM or attack_element == CombatConstants.Element.ICE):
		dmg_boost_sum += 0.35

	if battle_mode == "level_20" and attacker != null and attacker.is_ally and target != null and target.id == "masked_silhouette":
		var mask_broken := int(target.get_meta("mask_layers", 0)) <= 0
		var in_isolation: bool = (target.has_meta("rimes_isolated") and bool(target.get_meta("rimes_isolated"))) or (attacker.has_meta("rimes_isolation_target") and attacker.get_meta("rimes_isolation_target") == target)
		if mask_broken or in_isolation:
			dmg_boost_sum += 0.40

	if js_unit and js_unit.is_alive():
		# Е2: Бонус урона Эрудитам
		if js_unit.eidolon >= 2 and attacker.path == CombatConstants.Path.ERUDITION:
			var living_cnt := get_living_enemies().size()
			match living_cnt:
				2: dmg_boost_sum += 0.80
				3: dmg_boost_sum += 0.45
				4: dmg_boost_sum += 0.30
				5: dmg_boost_sum += 0.15

	if attacker != null and attacker.id == "lenskaya_antimatter":
		# След 3: За каждые 10 единиц «Xaeroh» получает +3% Квантового урона (макс. +60%)
		var x_val := get_xaeroh()
		dmg_boost_sum += minf(floor(float(x_val) / 10.0) * 0.03, 0.60)
		if attacker.has_meta("temp_spd_dmg_boost"):
			dmg_boost_sum += float(attacker.get_meta("temp_spd_dmg_boost", 0.0))
		if attacker.eidolon >= 4 and (tag_override == "Binary" or attacker.has_meta("is_binary_attack") or attacker.eidolon >= 6):
			dmg_boost_sum += 0.20

	# Бафф урона союзникам Антиматерии от Сверхспособности Вельзевул (+40%)
	if attacker != null and attacker.has_meta("velzebul_ult_antimatter_dmg_turns") and int(attacker.get_meta("velzebul_ult_antimatter_dmg_turns", 0)) > 0:
		dmg_boost_sum += 0.40

	# Бафф урона от Техники Вельзевул (+15%)
	if attacker != null and attacker.has_meta("velzebul_tech_dmg_turns") and int(attacker.get_meta("velzebul_tech_dmg_turns", 0)) > 0:
		dmg_boost_sum += 0.15

	# Эйдолон 6 Вельзевул: +1% урона всем союзникам за каждую 1 ед. Зеро свыше 30
	var velz_e6_unit := get_velzebul_unit()
	if velz_e6_unit and velz_e6_unit.is_alive() and velz_e6_unit.eidolon >= 6 and attacker != null and attacker.is_ally:
		var cur_z_e6 := get_xaeroh()
		if cur_z_e6 > 30:
			dmg_boost_sum += float(cur_z_e6 - 30) * 0.01

	# Сет: Дитя умирающих звёзд (4 части: если Зеро > 40, наносимый урон +15%)
	if attacker != null and attacker.has_meta("set_dying_stars_child_4") and get_xaeroh() > 40:
		dmg_boost_sum += 0.15

	# Сет: Потайные глубины Изнанки (+10% урона обоим персонажам при совпадении фракции с лидером)
	if attacker != null and attacker.is_ally:
		if attacker.slot_index != 0 and (attacker.has_meta("has_set_inverted_depths") or String(attacker.get_meta("planar_set", "")) == "inverted_depths"):
			var first_ally := get_first_ally()
			if first_ally != null and first_ally.is_alive() and FactionSystem.have_shared_faction(attacker.id, first_ally.id):
				dmg_boost_sum += 0.10
		elif attacker.slot_index == 0:
			var match_count: int = 0
			for ally in allies:
				if ally is CombatUnit and ally.is_alive() and ally != attacker and ally.slot_index != 0:
					if (ally.has_meta("has_set_inverted_depths") or String(ally.get_meta("planar_set", "")) == "inverted_depths"):
						if FactionSystem.have_shared_faction(attacker.id, ally.id):
							match_count += 1
			if match_count > 0:
				dmg_boost_sum += 0.10 * float(match_count)

	# Пассивка «Отражение на льду»: +15% ледяного урона после наложения дебаффа на Твои воспоминания
	if attacker != null and attacker.is_ally and attacker.has_meta("ice_reflection_bonus") and int(attacker.get_meta("ice_reflection_buff_turns", 0)) > 0 and (attacker.element == CombatConstants.Element.ICE or element_bonus > 0.0):
		dmg_boost_sum += float(attacker.get_meta("ice_reflection_bonus", 0.15))

	# Чистый вымысел: Какофония «Потенциал» (+50% урон сверхспособности первого союзника во время Всплеска)
	if battle_mode.begins_with("pure_fiction_") and pure_fiction_is_surge and pure_fiction_active_cacophony == "potential":
		if is_ultimate and attacker != null and not allies.is_empty() and attacker == allies[0]:
			dmg_boost_sum += 0.50

	# Чистый вымысел: Какофония «Экспозиция» (+1% за каждый стак DoT во время Всплеска)
	if battle_mode.begins_with("pure_fiction_") and pure_fiction_is_surge and pure_fiction_active_cacophony == "exposition" and (tag_override == "DoT" or tag_override == "dot"):
		dmg_boost_sum += float(pure_fiction_dot_buff_stacks) * 0.01

	var outgoing_dmg_boost_mult: float = 1.0 + dmg_boost_sum
	
	# --- УНИВЕРСАЛЬНАЯ СИСТЕМА БИНАРНОГО УРОНА (КОНСОЛЬ) ---
	var is_binary: bool = (tag_override == "Binary" or tag_override == "binary" or tag_override == "BinaryGroup" or tag_override == "lenskaya_am_e2_proc" or (attacker != null and attacker.has_meta("is_binary_attack")))
	if attacker != null and attacker.id == "lenskaya_antimatter" and attacker.eidolon >= 6:
		is_binary = true
	var isaac_admin_ref := get_isaac_admin_unit()
	var sara_admin_ref := get_sara_admin_unit() # <--- ЕДИНОЕ ОБЪЯВЛЕНИЕ ДЛЯ ВСЕЙ ФУНКЦИИ
	var shoji_swan_ref := get_shoji_swan_unit()
	
	# Сёдзи в состоянии «Танец»: её Бинарный урон перестаёт быть Бинарным (если нет E6)
	if attacker != null and attacker.id == "shoji_swan" and get_shoji_swan_stance() == "dance":
		if not (shoji_swan_ref and shoji_swan_ref.eidolon >= 6):
			is_binary = false
			
	# Сёдзи в состоянии «Танец»: повышает наносимый союзниками не-Бинарный урон на +25%
	if shoji_swan_ref and shoji_swan_ref.is_alive() and get_shoji_swan_stance() == "dance":
		if not is_binary and attacker != null and attacker.is_ally:
			dmg_boost_sum += 0.25
			outgoing_dmg_boost_mult = 1.0 + dmg_boost_sum

	# Конфетная вечеринка Сары: глобальные бонусы урона (Уровни 4 и 5)
	if candy_party_level == 4 and attacker != null and attacker.has_meta("candy_engine_e_dmg_boost"):
		dmg_boost_sum += float(attacker.get_meta("candy_engine_e_dmg_boost", 0.0))
		outgoing_dmg_boost_mult = 1.0 + dmg_boost_sum
	elif candy_party_level == 5 and attacker != null and attacker.is_ally:
		dmg_boost_sum += 2.00
		outgoing_dmg_boost_mult = 1.0 + dmg_boost_sum

	# Е6 Айзека / Е6 Сёдзи: Весь урон всех союзников конвертируется в Бинарный
	if ((isaac_admin_ref and isaac_admin_ref.is_alive() and isaac_admin_ref.eidolon >= 6) or (shoji_swan_ref and shoji_swan_ref.is_alive() and shoji_swan_ref.eidolon >= 6)) and attacker != null and attacker.is_ally:
		is_binary = true
	
	if is_binary:
		var binary_boost: float = 0.0
		
		# Ультра Даши: +50% Бинарного урона на 1 ход
		if attacker != null and attacker.has_meta("dasha_ult_binary_turns") and int(attacker.get_meta("dasha_ult_binary_turns", 0)) > 0:
			binary_boost += 0.50

		# Аномалия 15 уровня: Бинарный урон увеличен на +30%
		if battle_mode == "level_15" and attacker != null and attacker.is_ally:
			binary_boost += 0.30
		if candy_party_level == 4 and attacker != null and attacker.is_ally:
			binary_boost += 0.40
		elif candy_party_level == 5 and attacker != null and attacker.is_ally:
			binary_boost += 2.00
			
		# Е6 Даши: +30% Бинарного урона на 2 хода
		if attacker != null and attacker.has_meta("dasha_e6_binary_turns") and int(attacker.get_meta("dasha_e6_binary_turns", 0)) > 0:
			binary_boost += 0.30
			
		# Е2 Даши: +20% Бинарного урона Навыку E
		if attacker != null and attacker.has_meta("dasha_e2_binary_boost"):
			binary_boost += 0.20
			
		# Синергия Консоли [4]: Бинарный урон участников +20%
		if attacker != null and attacker.has_meta("faction_console_full_access"):
			binary_boost += 0.20
			
		# 1. Базовый бонус: +1% за каждый Вектор из ОБЩЕГО пула Консоли (След 3 Ленской ПА отменяет при <=50)
		if has_console_allies() and not LenskayaAdminAbilities.is_trace3_override_active(self):
			var cur_vectors: int = get_console_vectors()
			if attacker != null and attacker.has_meta("sara_override_vectors"):
				cur_vectors = int(attacker.get_meta("sara_override_vectors", 20))
			binary_boost += float(cur_vectors) * 0.01
		binary_boost += LenskayaAdminAbilities.get_team_binary_dmg_bonus(self)
		binary_boost += RimesAdminAbilities.get_team_binary_dmg_bonus(attacker)
		binary_boost += RimesAdminAbilities.get_sky_guardian_binary_bonus(attacker, self)
		
		# 1b. Талант и След 2 Матвея • Права администратора
		binary_boost += MatveyAdminAbilities.get_binary_dmg_bonus(attacker, self)
		# 1c. Конус «И так пала прошлая "Я"»: +35% Бинарного урона союзнику
		if attacker != null and int(attacker.get_meta("past_me_binary_dmg_turns", 0)) > 0:
			binary_boost += 0.35
		
		# 2. Зона Сары («Среда разработки»)
		if sara_admin_ref and sara_admin_ref.is_alive() and int(sara_admin_ref.get_meta("sara_dev_env_turns", 0)) > 0:
			var spd_over: float = maxf(sara_admin_ref.stats.get_effective_spd() - 100.0, 0.0)
			var env_bonus: float = minf(spd_over, 60.0) * 0.01
			binary_boost += env_bonus
			
		# 3. Техника Сары
		if attacker != null and attacker.has_meta("sara_tech_binary_turns") and int(attacker.get_meta("sara_tech_binary_turns", 0)) > 0:
			binary_boost += 0.30
			
		# 4. Е4 Сары
		if attacker != null and attacker.id == "sara_admin" and attacker.eidolon >= 4:
			binary_boost += 0.40
			
		# 5. След 1 Айзека Админа
		if isaac_admin_ref and isaac_admin_ref.is_alive() and int(isaac_admin_ref.get_meta("isaac_hacked_turns", 0)) > 0:
			binary_boost += 0.20
			
		# 6. Конус «Повреждённое сохранение»: пока есть Погружение, Бинарный урон союзников +25%
		if attacker != null and attacker.is_ally:
			for ally in allies:
				if ally.is_alive() and ally.get_meta("light_cone_id", "") == "corrupted_save" and int(ally.get_meta("immersion_turns", 0)) > 0:
					binary_boost += 0.25
					break

		# 7. Конус «Момент, когда падают сервера»: постоянный бонус Бинарного урона +40%
		if attacker != null and attacker.get_meta("light_cone_id", "") == "server_crash_moment":
			binary_boost += 0.40

		# 8. Сёдзи (Вирус): бонус +40% Бинарного урона при ульте
		if attacker != null and attacker.has_meta("shoji_swan_ult_virus_bonus"):
			binary_boost += float(attacker.get_meta("shoji_swan_ult_virus_bonus", 0.40))

		# 8.1 Сёдзи (Вирус): статус «Разрастание» (изменяет наносимый Сёдзи Бинарный урон от -50% до +10%)
		if attacker != null and attacker.id == "shoji_swan" and attacker.has_meta("shoji_swan_sprawl"):
			binary_boost += float(attacker.get_meta("shoji_swan_sprawl", 0.0))

		# 9. Е2 Сёдзи (Вирус): союзники наносят +50% Бинарного урона
		if shoji_swan_ref and shoji_swan_ref.is_alive() and get_shoji_swan_stance() == "virus" and shoji_swan_ref.eidolon >= 2 and attacker != null and attacker.is_ally:
			binary_boost += 0.50

		# 10. Сет: След из повреждённых строк (2 части: +15% Бинарного урона)
		if attacker != null and attacker.has_meta("set_damaged_strings_2"):
			binary_boost += 0.15
			
		# Е6 Айзека / Е6 Сёдзи: Бинарный урон получает усиление от обычных баффов урона
		if (isaac_admin_ref and isaac_admin_ref.is_alive() and isaac_admin_ref.eidolon >= 6) or (shoji_swan_ref and shoji_swan_ref.is_alive() and shoji_swan_ref.eidolon >= 6):
			outgoing_dmg_boost_mult = 1.0 + dmg_boost_sum + binary_boost
		else:
			outgoing_dmg_boost_mult = 1.0 + binary_boost
			
	# --- 3. МНОЖИТЕЛЬ КРИТА (Crit Multiplier) ---
	var crit_dmg_sum: float = attacker.stats.get_effective_crit_dmg(attacker.statuses) + extra_crit_dmg
	
	# Сет Иркутска: При 5 стаках Подвига Крит. урон повышается на +25%
	if attacker.has_meta("has_set_irkutsk"):
		var i_stacks: int = int(attacker.get_meta("relic_irkutsk_feat_stacks", 0))
		if i_stacks == 5:
			crit_dmg_sum += 0.25 # Добавлено: +25% КУ при макс. стаках
	
	# Конус «Танец при луне»: Крит. урон +48% по врагам под дебаффом ЗАЩ или Замедлением
	if attacker.get_meta("light_cone_id", "") == "moon_dance":
		var has_def_debuff := target.has_meta("def_reductions") or (target.statuses.toughness_broken)
		var has_spd_debuff := target.statuses.imaginary_spd_debuff_turns > 0 or target.has_meta("lenskaya_slow_turns") or (target.stats.get_effective_spd() < target.stats.spd)
		if has_def_debuff or has_spd_debuff:
			crit_dmg_sum += 0.48
			
	# Новый След 3 Жоана: Если на цели есть DoT, получаемый КУ увеличен на +50%
	var js_trace3_unit := get_joan_spirit_unit()
	if js_trace3_unit and js_trace3_unit.is_alive() and not target.is_ally:
		if has_any_dot(target):
			crit_dmg_sum += 0.50
			
	if attacker.id == "rimes":
		if attacker.has_meta("rimes_isolation_target"):
			crit_dmg_sum += 0.80

	if target.has_meta("priority_target") or target.has_meta("dead_or_alive"):
		crit_rate_sum += 0.10
		var cd_bonus: float = 0.20
		if target.has_meta("dead_or_alive") and attacker.id == "pusenkov" and attacker.eidolon >= 2:
			cd_bonus += 0.20
		crit_dmg_sum += cd_bonus
	
	if attacker.id == "valramors":
		var is_active := (attacker.slot_index == 0) or (attacker.eidolon >= 6)
		if is_active:
			crit_dmg_sum += 0.60

	if target.has_meta("isaac_crit_dmg_taken_turns") and int(target.get_meta("isaac_crit_dmg_taken_turns", 0)) > 0:
		crit_dmg_sum += 0.35
	if attacker.has_meta("isaac_ult_buff_turns") and int(attacker.get_meta("isaac_ult_buff_turns", 0)) > 0:
		crit_dmg_sum += 0.60
	if int(attacker.get_meta("matvey_e1_cd_turns", 0)) > 0:
		crit_dmg_sum += 0.80
		
	if sara_admin_ref and sara_admin_ref.is_alive() and attacker.is_ally:
		if get_console_vectors() >= 30:
			crit_dmg_sum += 0.50

	# Е2 Сёдзи: в состоянии «Вирус» увеличивает свой Крит. урон на +1% за каждый Вектор
	if shoji_swan_ref and shoji_swan_ref.is_alive() and get_shoji_swan_stance() == "virus" and shoji_swan_ref.eidolon >= 2:
		if attacker != null and attacker.id == "shoji_swan":
			crit_dmg_sum += float(get_console_vectors()) * 0.01

	# Антиматерия [2]: Бонус крит. урона за расход Xaeroh
	if attacker != null and attacker.has_meta("antimatter_crit_dmg_turns") and int(attacker.get_meta("antimatter_crit_dmg_turns", 0)) > 0:
		crit_dmg_sum += float(attacker.get_meta("antimatter_crit_dmg_bonus", 0.0))

	# Талант Вельзевул: +5% КШ и +10% КУ всем союзникам за каждые 30 Зеро (макс 6 уровней: +30% КШ / +60% КУ)
	if velz_talent_unit and velz_talent_unit.is_alive() and attacker != null and attacker.is_ally:
		var z_tiers: int = mini(6, int(floor(float(get_xaeroh()) / 30.0)))
		if z_tiers > 0:
			crit_dmg_sum += float(z_tiers) * 0.10

	if marina_sg_unit and marina_sg_unit.is_alive():
		if MarinaSkyGuardianAbilities.is_in_skill_q_link(attacker, marina_sg_unit, self):
			crit_dmg_sum += 0.20

	# Сара • Предвестница войны: Эйдолон 1 (+60% КУ всей команде при 30 стаках Погружения)
	var sara_h_cd_u := get_sara_harbinger_unit()
	if sara_h_cd_u and sara_h_cd_u.is_alive() and sara_h_cd_u.eidolon >= 1:
		if int(sara_h_cd_u.get_meta("sara_immersion_stacks", 0)) >= 30:
			if attacker != null and attacker.is_ally:
				crit_dmg_sum += 0.60
	if attacker is Memosprite:
		var ego_sprite := get_ego_memosprite()
		if ego_sprite and ego_sprite.is_alive():
			crit_dmg_sum += ego_sprite.stats.crit_dmg * 0.13 + 0.30
		if get_radiance_count() >= 2 and get_chosen_star_guide() == "marina_sky_guardian":
			crit_dmg_sum += 0.45 if get_radiance_count() >= 3 else 0.30

	# Зона «Разрыв» Раймса • Восхождение: за каждые 10 Зеро выше 50 -> +10% КУ (макс 60%) Раймсу и Лапам
	var rimes_asc_z_u := get_rimes_ascension_unit()
	if rimes_asc_z_u and rimes_asc_z_u.is_alive() and int(rimes_asc_z_u.get_meta("rupture_zone_turns", 0)) > 0:
		var is_rimes_or_paws := (attacker == rimes_asc_z_u) or (attacker is Memosprite and (attacker as Memosprite).owner == rimes_asc_z_u)
		if is_rimes_or_paws:
			var extra_z := maxf(0.0, float(get_xaeroh()) - 50.0)
			var z_cd := minf(floorf(extra_z / 10.0) * 0.10, 0.60)
			crit_dmg_sum += z_cd

	# Сет: Восставший Краснодар (+16% КУ базово в статах, +32% если на поле есть призванные существа или духи памяти)
	if attacker != null and attacker.has_meta("has_set_risen_krasnodar"):
		var has_memosprite_on_field: bool = false
		for m in memosprites:
			if m is Memosprite and m.is_alive() and m.owner == attacker:
				has_memosprite_on_field = true
				break
		if has_memosprite_on_field or bool(attacker.get_meta("has_summoned_entity", false)):
			crit_dmg_sum += 0.32

	# Пусенков • Хранитель небес и дух памяти Рауни (Талант Рауни, След 3, Эйдолон 6)
	var is_pusenkov_or_rauni := attacker.id == "pusenkov_sky_guardian" or attacker.id in ["rauni", "rauni_memosprite"] or bool(attacker.get_meta("is_rauni", false))
	if is_pusenkov_or_rauni:
		var rauni_sp := get_rauni_memosprite()
		if rauni_sp != null and rauni_sp.is_alive():
			crit_dmg_sum += 0.40
		if target != null and target.statuses.toughness_broken:
			crit_dmg_sum += 0.25
		var p_unit := get_pusenkov_sky_guardian_unit()
		if p_unit != null and p_unit.eidolon >= 6 and int(p_unit.get_meta("pusenkov_gleam_of_dreams_turns", 0)) > 0:
			crit_rate_sum += 0.40

	# Аномалия планарного данжа «Оплот восстания»: Крит. урон отряда +30%
	if battle_mode == "planar_rebellion_hq" and attacker != null and attacker.is_ally:
		crit_dmg_sum += 0.30

	# Аномалия планарного данжа «Вечный Элизиум и Трущобы»: Крит. урон +25% при наличии союзников того же Пути
	if battle_mode == "planar_elysium_slums" and attacker != null and attacker.is_ally:
		var has_shared_path: bool = false
		for ally in allies:
			if ally != null and ally != attacker and ally.is_alive():
				if not (ally is Memosprite) and not bool(ally.get_meta("is_memosprite", false)):
					if ally.path == attacker.path:
						has_shared_path = true
						break
		if has_shared_path:
			crit_dmg_sum += 0.25

	# Аномалия 20 уровня: +50% Крит. урона по Силуэту без маски или в Изоляции
	if battle_mode == "level_20" and attacker != null and attacker.is_ally and target != null and target.id == "masked_silhouette":
		var mask_broken := int(target.get_meta("mask_layers", 0)) <= 0
		var in_isolation: bool = (target.has_meta("rimes_isolated") and bool(target.get_meta("rimes_isolated"))) or (attacker.has_meta("rimes_isolation_target") and attacker.get_meta("rimes_isolation_target") == target)
		if mask_broken or in_isolation:
			crit_dmg_sum += 0.50

	# Аномалия 24 Уровня: «Зеркальный резонанс» (+35% Крит. урона на 2 хода)
	if attacker != null and attacker.has_meta("level24_crit_turns") and int(attacker.get_meta("level24_crit_turns", 0)) > 0:
		crit_dmg_sum += 0.35

	# Аномалия 36 Уровня: «Кристаллический щит» (+30% Крит. урона на 2 хода)
	if attacker != null and attacker.has_meta("level36_crit_turns") and int(attacker.get_meta("level36_crit_turns", 0)) > 0:
		crit_dmg_sum += 0.30

	# Аномалия 57 Уровня: +30% КШ и +60% КУ по пробитым врагам
	if battle_mode == "level_57" and attacker != null and attacker.is_ally and target != null and target.statuses.toughness_broken:
		crit_rate_sum += 0.30
		crit_dmg_sum += 0.60

	# След 1 Катарины: +4% КШ за каждое ослабление на цели (макс 32%)
	if attacker != null and attacker.id == "katarina" and target != null:
		var debuff_cnt := get_unit_debuff_count(target)
		crit_rate_sum += minf(float(debuff_cnt) * 0.04, 0.32)

	# Эйдолон 6 Катарины: весь урон по цели со статусом «Сломленный дух» становится критическим
	var kat_unit := get_katarina_unit()
	if kat_unit and kat_unit.is_alive() and kat_unit.eidolon >= 6:
		if target != null and target.has_meta("katarina_broken_spirit") and bool(target.get_meta("katarina_broken_spirit", false)):
			if allow_crit and tag_override != "DoT" and tag_override != "True Damage":
				force_crit = true

	# Эйдолон 6 Сары • Предвестницы войны: весь урон по цели со статусом «Отбросить прошлое» становится критическим
	if target != null and target.has_meta("sara_cast_aside_past_turns") and int(target.get_meta("sara_cast_aside_past_turns", 0)) > 0:
		var sara_h_e6_u := get_sara_harbinger_unit()
		if sara_h_e6_u and sara_h_e6_u.is_alive() and sara_h_e6_u.eidolon >= 6:
			if allow_crit and tag_override != "DoT" and tag_override != "True Damage":
				force_crit = true

	var is_crit: bool = false
	if allow_crit:
		is_crit = force_crit or (randf() < crit_rate_sum)

	# Талант Мусиенко • Пожирателя света: весь крит. урон конвертирован в Эффект пробития (на Э2+ крит. урон сохраняется)
	if attacker != null and attacker.id == "musienko_light_devourer" and attacker.eidolon < 2:
		crit_dmg_sum = 0.0

	var crit_mult: float = 1.0
	if is_crit:
		# Бинарный урон МОЖЕТ быть критическим, но наносит на 50% меньше критического урона (на 4-м этапе Конфетной вечеринки — 100% эффективность!)
		var effective_crit_dmg: float = (crit_dmg_sum * 0.50) if (is_binary and candy_party_level != 4) else crit_dmg_sum
		crit_mult = 1.0 + effective_crit_dmg

	# --- 4. МНОЖИТЕЛЬ БЕССИЛИЯ (Weaken) ---
	var weaken_sum: float = 0.0
	if attacker.has_meta("naama_kiss_turns") and int(attacker.get_meta("naama_kiss_turns", 0)) > 0:
		weaken_sum += 0.20
	if attacker.has_meta("isaac_dmg_reduce_turns") and int(attacker.get_meta("isaac_dmg_reduce_turns", 0)) > 0:
		weaken_sum += 0.20
		
	if attacker != null and attacker.has_meta("arseniy_atk_weaken_turns") and int(attacker.get_meta("arseniy_atk_weaken_turns", 0)) > 0:
		weaken_sum += 0.30

	# Сверхспособность Доцевой • Багровые слёзы: уменьшает наносимый врагами урон на 30%
	if attacker != null and attacker.has_meta("doceva_tears_outgoing_dmg_red_turns") and int(attacker.get_meta("doceva_tears_outgoing_dmg_red_turns", 0)) > 0:
		weaken_sum += 0.30
		
	var weaken_mult: float = maxf(0.0, 1.0 - weaken_sum)
	
		
	# --- 5. МНОЖИТЕЛЬ ЗАЩИТЫ (DEF) ---
	var level_atk: float = float(attacker.get_meta("level", 80.0)) if attacker != null else 80.0
	var level_def: float = float(target.get_meta("level", 80.0))

	var def_buff: float = 0.0
	var def_shred: float = 0.0
	if target != null and int(target.get_meta("rimes_block_fault_turns", 0)) > 0 and RimesAdminAbilities.is_backup_copy_alive(self):
		def_shred += 0.15
	var def_ignore: float = 0.0

	# Если цель защищается и это союзник, учитываем его реликвии на защиту
	if target.is_ally:
		def_buff += float(target.get_meta("relic_def_pct", 0.0))
	
	if attacker != null and attacker.has_meta("talent_ignore_20_def"):
		def_ignore += 0.20
	if attacker != null and attacker.has_meta("def_ignore_bonus"):
		def_ignore += float(attacker.get_meta("def_ignore_bonus", 0.0))
		
	# Учет прибавок Маски Силуэта на противнике
	if target.has_meta("silhouette_mask_def_buff"): # ИСПРАВЛЕНО
		def_buff += float(target.get_meta("silhouette_mask_def_buff", 0.0))
	if target.has_meta("silhouette_mask_def_buff_permanent"): # ИСПРАВЛЕНО
		def_buff += float(target.get_meta("silhouette_mask_def_buff_permanent", 0.0))
		
	if target.has_meta("danill_talent_stacks"):
		def_buff += 0.10 * float(target.get_meta("danill_talent_stacks", 0))
	if target.has_meta("danill_trace3_def_buff") and bool(target.get_meta("danill_trace3_def_buff")):
		def_buff += 0.30
	if target.has_meta("light_scatters_def_turns") and int(target.get_meta("light_scatters_def_turns", 0)) > 0:
		def_buff += float(target.get_meta("light_scatters_def_val", 0.40))
		
	if js_unit and js_unit.is_alive():
		# Е6: Вся команда игнорирует 40% защиты врагов
		if js_unit.eidolon >= 6 and attacker.is_ally:
			def_ignore += 0.40

	if target.has_meta("def_reductions"):
		var reductions: Dictionary = target.get_meta("def_reductions")
		for src in reductions:
			var data: Dictionary = reductions[src]
			if int(data.get("turns", 0)) > 0:
				def_shred += float(data.get("percent", 0.0))

	if target.has_meta("naama_kiss_turns") and int(target.get_meta("naama_kiss_turns", 0)) > 0:
		def_shred += 0.15
		
	if target.has_meta("naama_intox_stacks") and int(target.get_meta("naama_intox_stacks", 0)) >= 20:
		def_shred += 0.20
		
	if attacker != null and attacker.has_meta("set_lost_self_4"):
		var dot_count := get_active_dots_count(target)
		def_ignore += minf(float(clampi(dot_count, 0, 3)) * 0.06, 0.18)

	if battle_mode == "dungeon_dawn_chaos" and target != null and not target.is_ally:
		var chaos_dots := get_active_dots_count(target)
		def_shred += minf(0.30, float(chaos_dots) * 0.05)


	var lenskaya_ref := get_lenskaya_unit()
	if lenskaya_ref and lenskaya_ref.is_alive() and is_fua:
		if lenskaya_ref.eidolon >= 2:
			def_ignore += 0.40
			
	if battle_mode == "level_8" and attacker != null and attacker.path == CombatConstants.Path.HUNT:
		def_ignore += 0.40
			
	if attacker.has_meta("valramors_tech_ignore_turns") and int(attacker.get_meta("valramors_tech_ignore_turns", 0)) > 0:
		def_ignore += 0.15

	# След 2 Сангинии: Следующая атака союзника от «Готовьтесь...» игнорирует 20% защиты
	if attacker != null and attacker.has_meta("sanguinia_prep_ignore_def_attack"):
		def_ignore += 0.20

	# Эйдолон 2 Сангинии: атаки союзников игнорируют защиту цели, равную (15% + Журчание волн * 0.5%)
	var sanguinia_e2_u := get_sanguinia_unit()
	if sanguinia_e2_u and sanguinia_e2_u.is_alive() and sanguinia_e2_u.eidolon >= 2 and attacker != null and attacker.is_ally:
		var waves: int = int(sanguinia_e2_u.get_meta("sanguinia_waves", 0))
		def_ignore += 0.15 + (float(waves) * 0.005)

	# Конус «Момент, когда падают сервера»: под статусом «Рефакторинг» Бинарный урон игнорирует 20% защиты цели
	if is_binary and attacker != null and attacker.get_meta("light_cone_id", "") == "server_crash_moment" and int(attacker.get_meta("refactoring_turns", 0)) > 0:
		def_ignore += 0.20

	# Сет: След из повреждённых строк (4 части: после ульты Бинарный урон игнорирует 20% защиты цели)
	if is_binary and attacker != null and attacker.has_meta("damaged_strings_def_ignore_turns") and int(attacker.get_meta("damaged_strings_def_ignore_turns", 0)) > 0:
		def_ignore += 0.20

	# Аномалия планарного данжа «Оплот восстания»: пока на поле есть Дух Памяти или призванное существо, урон отряда игнорирует 20% защиты
	if battle_mode == "planar_rebellion_hq" and attacker != null and attacker.is_ally:
		var has_any_memo_or_summon := false
		for m in memosprites:
			if m is Memosprite and m.is_alive():
				has_any_memo_or_summon = true
				break
		if has_any_memo_or_summon or bool(attacker.get_meta("has_summoned_entity", false)):
			def_ignore += 0.20

	if (battle_mode == "level_26" or battle_mode == "level_38") and attacker != null and attacker.is_ally and (attacker.path == CombatConstants.Path.HUNT or attacker.path == CombatConstants.Path.DESTRUCTION):
		def_ignore += 0.35

	# Навык Q Катарины: игнорирует 30% защиты цели
	if attacker != null and attacker.id == "katarina":
		var cur_atk_type := String(get_meta("current_attack_type", ""))
		if cur_atk_type == "skill_q" or tag_override == "Skill":
			def_ignore += 0.30

	# Э4 Марины: связанные цели и их духи памяти игнорируют 18% защиты цели
	if marina_sg_unit and marina_sg_unit.is_alive() and marina_sg_unit.eidolon >= 4:
		if MarinaSkyGuardianAbilities.is_in_skill_q_link(attacker, marina_sg_unit, self):
			def_ignore += 0.18

	# Антиматерия [1]: Каждые 20 ед. Xaeroh понижают защиту противников на 5%
	if get_antimatter_count() >= 1:
		def_shred += minf(0.75, floor(float(get_xaeroh()) / 20.0) * 0.05)

	# Эйдолон 4 Мусиенко • Пожирателя света: в зоне «Молчание Бытия» защита врагов снижена на 30%
	if target != null and bool(target.get_meta("musienko_ld_e4_def_shred", false)):
		def_shred += 0.30

	# Сенсорная перегрузка Чистильщика Цитадели (-20% защиты)
	if target.has_meta("cleaner_def_reduction_turns") and int(target.get_meta("cleaner_def_reduction_turns", 0)) > 0:
		def_shred += float(target.get_meta("cleaner_def_reduction_pct", 0.20))

	# Тяжесть прошлого: если скорость Твоих воспоминаний ниже базовой -> Защита снижена на 20%
	if target != null and target.id == "your_memories":
		if target.stats.get_effective_spd() < float(target.get_meta("base_spd_original", target.stats.spd)):
			def_shred += 0.20

	# Лапы Ничто: -10% защиты за каждые 20 Зеро команды
	if target != null and target.id == "void_paws":
		var z_steps: int = int(floor(float(get_xaeroh()) / 20.0))
		def_shred += float(z_steps) * 0.10
		
	# Ленская • Явление антиматерии: игнорирование защиты
	if attacker != null and attacker.id == "lenskaya_antimatter":
		var am_st: String = String(attacker.get_meta("lenskaya_am_stance", "none"))
		if am_st in ["keeper", "warrior"]:
			def_ignore += 0.10 # След 2: +10% игнор защиты в стойках
		if attacker.has_meta("lenskaya_am_ignore_20_def"):
			def_ignore += 0.20 # Воин из «В изнанке»: +20% игнор защиты
		if attacker.eidolon >= 6 and attacker.has_meta("lenskaya_am_supernova_100_zero"):
			def_ignore += 0.30 # Е6: +30% игнор защиты при 100+ Xaeroh

	# Конус «И вновь я один»: статус «Искупление» игнорирует 30% защиты противников
	var is_redemption_active: bool = false
	if attacker != null:
		if attacker.has_meta("redemption_turns") and int(attacker.get_meta("redemption_turns", 0)) > 0:
			is_redemption_active = true
		elif attacker is Memosprite and (attacker as Memosprite).owner != null and (attacker as Memosprite).owner.has_meta("redemption_turns") and int((attacker as Memosprite).owner.get_meta("redemption_turns", 0)) > 0:
			is_redemption_active = true
		elif attacker.has_meta("owner_unit"):
			var o_red: CombatUnit = attacker.get_meta("owner_unit")
			if o_red != null and o_red.has_meta("redemption_turns") and int(o_red.get_meta("redemption_turns", 0)) > 0:
				is_redemption_active = true
	if is_redemption_active:
		def_ignore += 0.30

	# Эйдолон 6 Михаила: союзники с зафиксированным статусом Лидерство игнорируют 20% защиты
	if attacker != null and bool(attacker.get_meta("mikhail_leadership_locked", false)):
		var mikhail_u_def := get_mikhail_unit()
		if mikhail_u_def != null and mikhail_u_def.eidolon >= 6:
			def_ignore += 0.20

	# Срез защиты от бонус-атаки Сверхспособности Михаила (-20%)
	if target != null and target.has_meta("mikhail_def_down_turns") and int(target.get_meta("mikhail_def_down_turns", 0)) > 0:
		def_shred += 0.20

	# Эйдолон 1 Сатоми: в состоянии «Выброс антиматерии» урон игнорирует 15% защиты
	if attacker != null and attacker.id == "satomi" and attacker.eidolon >= 1 and SatomiAbilities.is_in_antimatter_burst(attacker):
		def_ignore += 0.15

	var def_multiplier_bracket: float = 0.0
	if target.is_ally:
		# Для персонажей база защиты берется из их характеристик (base_def_original)
		var base_def_char: float = float(target.get_meta("base_def_original", target.stats.def))
		var final_target_def: float = base_def_char * maxf(0.0, 1.0 + def_buff - def_shred - def_ignore)
		def_multiplier_bracket = 1.0 - (final_target_def / (final_target_def + 200.0 + 10.0 * level_atk))
	else:
		# Для противников формула со скриншота:
		var numerator: float = level_atk + 20.0
		var denominator: float = (level_def + 20.0) * maxf(0.0, 1.0 + def_buff - def_shred - def_ignore) + level_atk + 20.0
		def_multiplier_bracket = numerator / denominator

	# --- 6. МНОЖИТЕЛЬ СОПРОТИВЛЕНИЯ (RES) ---
	var final_element: int = attack_element

	var is_weak: bool = final_element in target.weaknesses
	var base_res: float = 0.0 if is_weak else 0.20
	if final_element == CombatConstants.Element.ICE and target.has_meta("ice_res_bonus"):
		base_res = float(target.get_meta("ice_res_bonus", 0.40))
	if final_element == CombatConstants.Element.IMAGINARY and target.has_meta("imaginary_res_bonus"):
		base_res = float(target.get_meta("imaginary_res_bonus", 0.40))

	var res_shred: float = 0.0
	if final_element == CombatConstants.Element.PHYSICAL and target.has_meta("phys_res_reduced_turns") and int(target.get_meta("phys_res_reduced_turns", 0)) > 0:
		res_shred += 0.20
	if final_element == CombatConstants.Element.FIRE and target.has_meta("shoji_fire_res_reduced_turns") and int(target.get_meta("shoji_fire_res_reduced_turns", 0)) > 0:
		res_shred += 0.40
		
	if final_element == CombatConstants.Element.QUANTUM and target.has_meta("quantum_res_reduced_turns") and int(target.get_meta("quantum_res_reduced_turns", 0)) > 0:
		res_shred += 0.12

	# Снижение сопротивления льду и кванту от Сверхспособности Вельзевул (-20%)
	if target.has_meta("velzebul_ice_quantum_res_turns") and int(target.get_meta("velzebul_ice_quantum_res_turns", 0)) > 0:
		if final_element == CombatConstants.Element.ICE or final_element == CombatConstants.Element.QUANTUM:
			res_shred += 0.20

	# Снижение сопротивлений от Навыка Q Катарины (E1 снижает все типы на 20%, база - физ на 20%)
	if target.has_meta("katarina_all_res_reduction") and int(target.get_meta("katarina_vuln_turns", 0)) > 0:
		res_shred += float(target.get_meta("katarina_all_res_reduction", 0.20))
	elif final_element == CombatConstants.Element.PHYSICAL and target.has_meta("katarina_phys_res_reduction") and int(target.get_meta("katarina_vuln_turns", 0)) > 0:
		res_shred += float(target.get_meta("katarina_phys_res_reduction", 0.20))
		
	# Е6 Арсения: если Векторы >= 60, ВСЕ типы сопротивления -20%
	if get_console_vectors() >= 60:
		var ars_e6 := get_arseniy_admin_unit()
		if ars_e6 and ars_e6.is_alive() and ars_e6.eidolon >= 6:
			res_shred += 0.20

	# Зона «Разрыв» Раймса • Восхождение: понижает все типы сопротивлений противников на 20%
	var rimes_asc_shred_u := get_rimes_ascension_unit()
	if rimes_asc_shred_u and rimes_asc_shred_u.is_alive() and int(rimes_asc_shred_u.get_meta("rupture_zone_turns", 0)) > 0:
		res_shred += 0.20

	# Эйдолон 4 Михаила: «Видение конца» снижает сопр. Мнимому и Электрическому на 10%
	if target != null and target.has_meta("mikhail_vision_of_end_turns") and int(target.get_meta("mikhail_vision_of_end_turns", 0)) > 0:
		var mikhail_u_res := get_mikhail_unit()
		if mikhail_u_res != null and mikhail_u_res.eidolon >= 4:
			if final_element == CombatConstants.Element.IMAGINARY or final_element == CombatConstants.Element.LIGHTNING:
				res_shred += 0.10

	var res_pen: float = get_valramors_res_pen(attacker) # Интегрирован След 1 и Е2
	# Чистый вымысел: Какофония «Экспозиция» (игнорирование 20% всех сопротивлений цели для DoT)
	if battle_mode.begins_with("pure_fiction_") and pure_fiction_is_surge and pure_fiction_active_cacophony == "exposition" and (tag_override == "DoT" or tag_override == "dot"):
		res_pen += 0.20
	if attacker.id == "musienko" and attacker.has_meta("musienko_annihilation_active") and attacker.eidolon >= 2:
		res_pen += 0.20
	
	if attacker.has_meta("joan_ult_ignore_imaginary_res"):
		res_pen += 1.0 # 100% пробитие сопротивления
	
	if attacker.has_meta("sara_ult_res_pen_turns") and int(attacker.get_meta("sara_ult_res_pen_turns", 0)) > 0:
		res_pen += 0.20
		
	# След 3 Сёдзи: в состоянии «Танец» не действует на союзников Консоли
	if shoji_swan_ref and shoji_swan_ref.is_alive() and get_shoji_swan_stance() == "dance":
		if attacker != null and not allies.is_empty() and attacker == allies[0]:
			var is_console_ally: bool = (FactionSystem.FACTIONS.has("console") and attacker.id in FactionSystem.FACTIONS["console"].members)
			if not is_console_ally:
				var spd_over: float = maxf(shoji_swan_ref.stats.get_effective_spd() - 110.0, 0.0)
				var shoji_t3_pen: float = minf(floor(spd_over / 2.0) * 0.01, 0.25)
				res_pen += shoji_t3_pen
		
	if attacker.has_meta("milena_e1_res_pen"):
		res_pen += float(attacker.get_meta("milena_e1_res_pen", 0.0))
	if attacker.id == "lenskaya" and attacker.eidolon >= 6:
		res_pen += 0.20
	if target != null and target.has_meta("lenskaya_am_e2_single_pen"):
		res_pen += 0.20
	if (attacker.id == "rimes_ascension" and attacker.eidolon >= 6) or (attacker is Memosprite and (attacker as Memosprite).owner != null and (attacker as Memosprite).owner.id == "rimes_ascension" and (attacker as Memosprite).owner.eidolon >= 6):
		res_pen += 0.20

	# Эйдолон 1 Сангинии: Пробитие сопротивления всех типов +18% (для усиленного Навыком Q еще +12%)
	var sanguinia_e1_u := get_sanguinia_unit()
	if sanguinia_e1_u and sanguinia_e1_u.is_alive() and sanguinia_e1_u.eidolon >= 1 and attacker != null and attacker.is_ally:
		res_pen += 0.18
		if attacker.has_meta("sanguinia_q_atk_turns") and int(attacker.get_meta("sanguinia_q_atk_turns", 0)) > 0:
			res_pen += 0.12
		
	var sicir_u := get_sicir_unit()
	if target != null and (target.has_meta("sicir_lead_storm_res_debuff") or target.has_meta("sicir_all_res_reduction")):
		res_shred += 0.20
	elif sicir_u != null and sicir_u.is_alive() and SicirAbilities.is_zone_active(sicir_u) and target != null and not target.is_ally:
		var n_cnt := SicirAbilities.get_nihility_allies_count(self)
		var has_t1 := bool(sicir_u.get_meta("trace_1_unlocked", false))
		if not has_t1 or n_cnt >= 3 or sicir_u.eidolon >= 6:
			res_shred += 0.20

	if attacker != null and attacker.has_meta("res_pen_bonus"):
		res_pen += float(attacker.get_meta("res_pen_bonus", 0.0))

	# Эйдолон 2 Матвея: Матвей и его духи памяти игнорируют 30% всех сопротивлений
	var matvey_e2_ref := MatveySkyGuardianAbilities.get_matvey_unit(self)
	if matvey_e2_ref and matvey_e2_ref.is_alive() and matvey_e2_ref.eidolon >= 2:
		if attacker == matvey_e2_ref or (attacker is Memosprite and (attacker as Memosprite).owner == matvey_e2_ref):
			res_pen += 0.30

	var res_multiplier_bracket: float = 1.0 - (base_res - res_shred - res_pen)

	# --- 7. МНОЖИТЕЛЬ СЛАБОСТИ (Vulnerability) ---
	var vulnerability_sum: float = 0.0
	if target != null and target.has_meta("scorch_burnout_active"):
		vulnerability_sum += 0.15
	if target.statuses.toughness_broken:
		vulnerability_sum += 0.20
	vulnerability_sum += target.statuses.damage_taken_bonus

	# Чистый вымысел: Всплеск боевого духа повышает получаемый врагами урон на 50%
	if battle_mode.begins_with("pure_fiction_") and pure_fiction_is_surge and not target.is_ally:
		vulnerability_sum += 0.50

	# Статус «Особый гость» Сангинии: получаемый урон бонус-атак повышается на 70% (пока действует этот статус)
	if is_fua and target != null and (target.has_meta("sanguinia_special_guest_charges") or target.statuses.debuffs.has("sanguinia_special_guest")):
		vulnerability_sum += 0.70

	# Конус «Последнее лето»: статус «Закрой глаза» (+30% получаемого урона FUA) и постоянные стаки (до +48%)
	if is_fua and target != null:
		if target.has_meta("close_eyes_turns") and int(target.get_meta("close_eyes_turns", 0)) > 0:
			vulnerability_sum += 0.30
		if target.has_meta("close_eyes_perm_fua_vuln") and float(target.get_meta("close_eyes_perm_fua_vuln", 0.0)) > 0.0:
			vulnerability_sum += float(target.get_meta("close_eyes_perm_fua_vuln", 0.0))
		
	# Эйдолон 2 Ленской: Разложение (+30% / +60% получаемого квантового урона)
	if target != null and target.has_meta("lenskaya_am_decomp_turns") and int(target.get_meta("lenskaya_am_decomp_turns", 0)) > 0:
		vulnerability_sum += float(target.get_meta("lenskaya_am_decomp_vuln", 0.30))
		
	# Сёдзи в состоянии «Вирус»: повышает получаемый врагами Бинарный урон на +40%
	if is_binary and shoji_swan_ref and shoji_swan_ref.is_alive() and get_shoji_swan_stance() == "virus":
		vulnerability_sum += 0.40

	# Уязвимость от Сверхспособности Сёдзи (Танец)
	if target.has_meta("shoji_swan_dance_vuln_turns") and int(target.get_meta("shoji_swan_dance_vuln_turns", 0)) > 0:
		vulnerability_sum += float(target.get_meta("shoji_swan_dance_vuln_pct", 0.0))

	# Уязвимость от Техники Сёдзи (+25% на 2 хода)
	if target.has_meta("shoji_swan_tech_vuln_turns") and int(target.get_meta("shoji_swan_tech_vuln_turns", 0)) > 0:
		vulnerability_sum += 0.25
		
	# След 2 Арсения: Векторы > 40 -> +20% уязвимости к Бинарному урону
	if is_binary and get_console_vectors() > 40:
		var arseniy_adm_ref := get_arseniy_admin_unit()
		if arseniy_adm_ref and arseniy_adm_ref.is_alive():
			vulnerability_sum += 0.20
			
	# Уязвимость от Навыка E Арсения (+30% к Бинарному урону)
	if is_binary and target.has_meta("arseniy_binary_vuln_turns") and int(target.get_meta("arseniy_binary_vuln_turns", 0)) > 0:
		vulnerability_sum += 0.30
	# Уязвимость от Навыка Q Раймса ПА «Блок-сбой» (+36% к Бинарному урону)
	if is_binary and int(target.get_meta("rimes_block_fault_turns", 0)) > 0:
		vulnerability_sum += 0.36
		
	# Уязвимость от Следа 3 Арсения (+30% КО ВСЕМУ урону)
	if target.has_meta("arseniy_trace3_vuln_turns") and int(target.get_meta("arseniy_trace3_vuln_turns", 0)) > 0:
		vulnerability_sum += 0.30

	if target.has_meta("valramors_ult_vuln_turns") and int(target.get_meta("valramors_ult_vuln_turns", 0)) > 0:
		vulnerability_sum += 0.20

	# Уязвимость от Навыка Q Пусенкова • Хранителя небес (+15% получаемого урона)
	if target.has_meta("pusenkov_sg_q_vuln_turns") and int(target.get_meta("pusenkov_sg_q_vuln_turns", 0)) > 0:
		vulnerability_sum += 0.15

	# Зона «Элизиум» Марины: +30% входящего урона всем врагам
	if marina_sg_unit and marina_sg_unit.is_alive() and int(marina_sg_unit.get_meta("marina_sk_elysium_zone_turns", 0)) > 0:
		vulnerability_sum += 0.30

	# Статус «Реальность»: +30% входящего урона цели
	if target != null and target.has_meta("ego_reality_vuln_turns") and int(target.get_meta("ego_reality_vuln_turns", 0)) > 0:
		vulnerability_sum += 0.30
	
	if tag_override == "DoT":
		if target.has_meta("naama_dot_vuln_turns") and int(target.get_meta("naama_dot_vuln_turns", 0)) > 0:
			vulnerability_sum += 0.30
		if target.statuses.suppression_stacks > 0:
			vulnerability_sum += 0.15 * float(target.statuses.suppression_stacks)
	
	# ИСПРАВЛЕНО: Дебаффы Жоана добавлены в финальный перерасчет deal_damage
	# Навык Е Жоана: +20% или +50% получаемого урона (дебафф "Не промахнись")
	if target.has_meta("joan_dont_miss_turns") and int(target.get_meta("joan_dont_miss_turns", 0)) > 0:
		vulnerability_sum += float(target.get_meta("joan_dont_miss_vuln", 0.20))
		
	# Техника Жоана: +20% получаемого урона
	if target.has_meta("joan_tech_vuln_turns") and int(target.get_meta("joan_tech_vuln_turns", 0)) > 0:
		vulnerability_sum += 0.20
	
	if target.has_meta("sara_e2_vuln_turns") and int(target.get_meta("sara_e2_vuln_turns", 0)) > 0:
		vulnerability_sum += 0.30

	# Пожиратели света [4]: Враги с пробитой уязвимостью или Псевдостойкостью получают на 50% больше урона
	if get_light_devourers_count() >= 4 and target != null and not target.is_ally and (target.statuses.toughness_broken or float(target.get_meta("exo_toughness", 0.0)) > 0.0):
		vulnerability_sum += 0.50

	# Сара • Предвестница войны: Уязвимость от Базовой атаки (+2% за стак, до 15)
	if target != null and target.has_meta("sara_vuln_stacks") and int(target.get_meta("sara_vuln_stacks", 0)) > 0:
		vulnerability_sum += float(target.get_meta("sara_vuln_stacks", 0)) * 0.02

	# Сара • Предвестница войны: Эйдолон 6 по «Отбросить прошлое» (+60% ко всему урону, +40% к Базовым атакам)
	if target != null and target.has_meta("sara_cast_aside_past_turns") and int(target.get_meta("sara_cast_aside_past_turns", 0)) > 0:
		var sara_h_e6_v := get_sara_harbinger_unit()
		if sara_h_e6_v and sara_h_e6_v.is_alive() and sara_h_e6_v.eidolon >= 6:
			vulnerability_sum += 0.60
			var cur_atk_key := String(get_meta("current_attack_type", ""))
			if tag_override in ["Basic", "basic", "EnhancedBasic", "enhanced_basic"] or cur_atk_key in ["basic", "enhanced_basic"]:
				vulnerability_sum += 0.40

	# Статус «Видение конца» (Михаил): повышает получаемый урон от персонажей пути Небытия на 15%,
	# а если атакующий персонаж ещё и фракции «Предвестники войны» — дополнительно на +25% (итого +40%).
	if target != null and target.has_meta("mikhail_vision_of_end_turns") and int(target.get_meta("mikhail_vision_of_end_turns", 0)) > 0:
		if attacker != null and attacker.is_ally:
			var eff_atk: CombatUnit = attacker
			if eff_atk is Memosprite and eff_atk.owner != null:
				eff_atk = eff_atk.owner
			if eff_atk.path == CombatConstants.Path.NIHILITY:
				vulnerability_sum += 0.15
				if "harbingers_of_war" in FactionSystem.get_unit_factions(eff_atk.id):
					vulnerability_sum += 0.25
			elif "harbingers_of_war" in FactionSystem.get_unit_factions(eff_atk.id):
				vulnerability_sum += 0.25

	# Е4: Слабость к Бинарному урону +20%
	if is_binary and target.has_meta("binary_vuln_turns") and int(target.get_meta("binary_vuln_turns", 0)) > 0:
		vulnerability_sum += 0.20
	# Конус «Мир, в котором ты счастлива» (SQL-инъекция): +42% получаемого Бинарного урона
	if is_binary and target.has_meta("sql_injection_vuln_turns") and int(target.get_meta("sql_injection_vuln_turns", 0)) > 0:
		vulnerability_sum += 0.42

	# Сет: Сервер в глубинах реальности (получаемый Бинарный урон +10% за каждый уникальный источник)
	if is_binary and target != null and target.has_meta("server_depths_vuln_sources"):
		var s_sources: Dictionary = target.get_meta("server_depths_vuln_sources", {})
		var s_count: int = 0
		for src_id in s_sources:
			if int(s_sources[src_id]) > 0:
				s_count += 1
		if s_count > 0:
			vulnerability_sum += float(s_count) * 0.10

	# Серверный Вирус: +25% получаемого Бинарного урона
	if is_binary and target.id == "server_virus":
		vulnerability_sum += 0.25

	# Взлом файрвола Серверного Вируса: +20% уязвимости
	if target.has_meta("server_virus_breached_turns") and int(target.get_meta("server_virus_breached_turns", 0)) > 0:
		vulnerability_sum += 0.20

	# Орто Мутант: +30% уязвимости к AoE-атакам (Эрудиция / атаки по площади)
	if target.id == "ortho_mutant":
		var is_aoe := false
		if attacker != null and attacker.path == CombatConstants.Path.ERUDITION:
			is_aoe = true
		elif action_hit_enemies.size() >= 3:
			is_aoe = true
		elif tag_override == "group" or tag_override == "blast" or tag_override == "BinaryGroup":
			is_aoe = true
		if is_aoe:
			vulnerability_sum += 0.30
		
	# Тестовая админ-уязвимость
	if target.has_meta("admin_vuln_turns") and int(target.get_meta("admin_vuln_turns", 0)) > 0:
		vulnerability_sum += float(target.get_meta("admin_vuln_pct", 0.30))

	# Уязвимость от Улучшенного Навыка Q Доцевой • Багровые слёзы (+15%)
	if target.has_meta("doceva_tears_q_vuln_turns") and int(target.get_meta("doceva_tears_q_vuln_turns", 0)) > 0:
		vulnerability_sum += float(target.get_meta("doceva_tears_q_vuln_pct", 0.15))

	# Уязвимость от Эйдолона 2 Доцевой • Багровые слёзы (+40%)
	if target.has_meta("doceva_tears_e2_vuln_turns") and int(target.get_meta("doceva_tears_e2_vuln_turns", 0)) > 0:
		vulnerability_sum += float(target.get_meta("doceva_tears_e2_vuln_pct", 0.40))

	# След 2 / E6 Катарины: уязвимость к Бинарному урону
	if is_binary and target != null:
		if target.has_meta("katarina_e6_binary_vuln"):
			vulnerability_sum += float(target.get_meta("katarina_e6_binary_vuln", 0.40))
		elif target.has_meta("katarina_broken_spirit") and bool(target.get_meta("katarina_broken_spirit", false)):
			var kat_ref := get_katarina_unit()
			if kat_ref and kat_ref.is_alive():
				vulnerability_sum += 0.30

	# Сёдзи ВЗ (Фаза 2): уязвимость к Бинарному урону и DoT за каждый DoT (+5% за стак, до 30%)
	if target != null and target.id == "shoji_vz" and target.has_meta("shoji_vz_p2_dot_vuln"):
		if is_binary or tag_override == "DoT":
			vulnerability_sum += float(target.get_meta("shoji_vz_p2_dot_vuln", 0.0))

	var vulnerability_mult: float = 1.0 + vulnerability_sum

	# --- 8. МНОЖИТЕЛЬ СНИЖЕНИЯ ПОЛУЧАЕМОГО УРОНА (Мультипликативный) ---
	var dmg_reduction_mult: float = 1.0
	
	if tag_override == "DoT" and not target.is_ally:
		var js_dot_ref := get_joan_spirit_unit()
		if js_dot_ref and js_dot_ref.is_alive():
			if has_any_dot(target):
				dmg_reduction_mult *= 0.10 # Оставляет лишь 10% входящего DoT
	
	if target.has_meta("dasha_tech_reduce_turns") and int(target.get_meta("dasha_tech_reduce_turns", 0)) > 0:
		dmg_reduction_mult *= (1.0 - 0.40) # -40% входящего урона
		
	if target.is_ally:
		if target.has_meta("lc_all_res_bonus"):
			dmg_reduction_mult *= (1.0 - 0.12)
		if target.has_meta("keloist_orthoshield_turns") and int(target.get_meta("keloist_orthoshield_turns", 0)) > 0:
			dmg_reduction_mult *= (1.0 - 0.40)
		if target.id == "keloist":
			var any_orthoshield := false
			for ally in allies:
				if ally.is_alive() and ally.has_meta("keloist_orthoshield_turns") and int(ally.get_meta("keloist_orthoshield_turns", 0)) > 0:
					any_orthoshield = true
					break
			if any_orthoshield:
				dmg_reduction_mult *= (1.0 - 0.20)
			if target.id == "joan_spirit" and target.get_meta("joan_spirit_form", false):
				dmg_reduction_mult *= 0.60 # -40% получаемого урона в Форме духа
			if target.has_meta("rimes_trace3_dmg_red"):
				dmg_reduction_mult *= (1.0 - float(target.get_meta("rimes_trace3_dmg_red", 0.20))) # -20% получаемого урона Духа памяти Раймса
	else:
		if target.id == "void_armored" and target.has_meta("hell_armor") and target.get_meta("hell_armor"):
			dmg_reduction_mult *= (1.0 - 0.40)
		if target.id == "server_virus" and not is_binary:
			dmg_reduction_mult *= 0.75 # Не-Бинарный урон снижен на 25%

		# Ужас ортофетамина: защита от свиты Заражённых (до -50%)
		if target.id == "ortofetamin_horror" and target.has_meta("orto_horror_symbiosis_reduction"):
			dmg_reduction_mult *= (1.0 - float(target.get_meta("orto_horror_symbiosis_reduction", 0.0)))

		# Сёдзи ВЗ: Брандмауэр Цитадели (-10% прямого урона, DoT наносит 100%)
		if target.id == "shoji_vz" and bool(target.get_meta("shoji_vz_firewall_active", false)):
			if tag_override != "DoT":
				dmg_reduction_mult *= float(target.get_meta("shoji_firewall_mult", 0.90))

		# Вельзевул: Панцирь Антиматерии (-15% входящего урона, если нет срезки физ. сопра)
		if target.id == "velzebul_boss":
			if VelzebulBoss.is_antimatter_shell_active(target):
				dmg_reduction_mult *= float(target.get_meta("velzebul_antimatter_mult", 0.85))

		# Раймс • Финальный босс: Зона коллапса (-20% входящего урона)
		if target.id == "rimes_final_boss" and int(target.get_meta("rimes_collapse_zone_stacks", 0)) > 0:
			dmg_reduction_mult *= 0.80

		# Эйдолон 1 Мусиенко • Пожирателя света: пока активна зона «Молчание Бытия», получаемый урон снижен на 20%
		if target.id == "musienko_light_devourer" and target.eidolon >= 1 and int(target.get_meta("musienko_ld_zone_turns", 0)) > 0:
			dmg_reduction_mult *= 0.80

		# Отражение Доцевой: «Зеркальная Оболочка» (-35% обычного урона; Пробитие/Суперпробитие не режет)
		if target.id == "dotseva_reflection" and bool(target.get_meta("reflection_shell_active", false)):
			dmg_reduction_mult *= 0.65

		# Дух Эмпирейцев • Доцева (2 фаза): «Небесная Печать» (-25% обычного урона; Пробитие/Суперпробитие не режет)
		if target.id == "empyrean_spirit_dotseva" and int(target.get_meta("empyrean_seal_stacks", 0)) > 0:
			dmg_reduction_mult *= 0.75
			

	# --- 9. МНОЖИТЕЛЬ ПРОБИТОЙ УЯЗВИМОСТИ ---
	var broken_vulnerability_mult: float = 1.0 if target.statuses.toughness_broken else 0.90

	# --- 10. МОДИФИКАТОРЫ СОСТОЯНИЯ ВИКИ ---
	var vika_awakening_mult: float = 1.0
	if attacker.id == "vika" and int(attacker.get_meta("vika_awakening_turns", 0)) > 0:
		vika_awakening_mult = 1.20 if attacker.eidolon >= 6 else 0.80
	


	# Сборка финального значения урона
	var final_damage: float = base_damage * crit_mult * outgoing_dmg_boost_mult * weaken_mult * def_multiplier_bracket * res_multiplier_bracket * vulnerability_mult * dmg_reduction_mult * broken_vulnerability_mult * vika_awakening_mult
	if sicir_u and sicir_u.is_alive() and attacker != null and attacker.is_ally and attacker.path == CombatConstants.Path.NIHILITY:
		var nih_cnt := SicirAbilities.get_nihility_allies_count(self)
		if nih_cnt >= 3 or sicir_u.eidolon >= 6:
			final_damage *= 1.15

	return {
		"damage": maxf(0.0, final_damage),
		"crit": is_crit
	}
	
func get_battlefield_enemies_order() -> Array[CombatUnit]:
	var velz_unit: CombatUnit = null
	for enemy in enemies:
		if enemy != null and enemy.id == "velzebul_boss":
			velz_unit = enemy
			break

	if velz_unit != null:
		var side_enemies: Array[CombatUnit] = []
		for enemy in enemies:
			if enemy != null and enemy != velz_unit:
				side_enemies.append(enemy)

		var total_side: int = side_enemies.size()
		if total_side == 0:
			return [velz_unit]
		var left_count: int = total_side / 2
		var order: Array[CombatUnit] = []
		for i in range(left_count):
			order.append(side_enemies[i])
		order.append(velz_unit)
		for i in range(left_count, total_side):
			order.append(side_enemies[i])
		return order

	var regular_order: Array[CombatUnit] = []
	for e in enemies:
		if e != null:
			regular_order.append(e)
	return regular_order

func get_blast_targets(target: CombatUnit) -> Array[CombatUnit]:
	var result: Array[CombatUnit] = []
	if target != null and target.is_alive():
		result.append(target)
	var adj: Array[CombatUnit] = get_adjacent_allies(target) if (target != null and target.is_ally) else get_adjacent_enemies(target)
	var starving_attacker: CombatUnit = _last_attacker if bool(get_meta("is_starvation_basic", false)) else null
	for a in adj:
		if a != null and a.is_alive() and not (a in result) and a != starving_attacker:
			result.append(a)
	return result

func get_adjacent_enemies(target: CombatUnit) -> Array[CombatUnit]:
	var adjacent: Array[CombatUnit] = []
	if target == null:
		return adjacent
	var bf_enemies := get_battlefield_enemies_order()
	var idx: int = bf_enemies.find(target)
	if idx >= 0:
		# Ищем ближайшего живого соседа слева (пропуская погибших)
		for i in range(idx - 1, -1, -1):
			if bf_enemies[i].is_alive():
				adjacent.append(bf_enemies[i])
				break
		# Ищем ближайшего живого соседа справа (пропуская погибших)
		for i in range(idx + 1, bf_enemies.size()):
			if bf_enemies[i].is_alive():
				adjacent.append(bf_enemies[i])
				break
		return adjacent
	# Страховка: если цель находится среди союзников (например, враг атакует отряд взрывным ударом)
	var bf_allies := get_battlefield_allies_order()
	var ally_idx: int = bf_allies.find(target)
	if ally_idx >= 0:
		for i in range(ally_idx - 1, -1, -1):
			if bf_allies[i].is_alive():
				adjacent.append(bf_allies[i])
				break
		for i in range(ally_idx + 1, bf_allies.size()):
			if bf_allies[i].is_alive():
				adjacent.append(bf_allies[i])
				break
	return adjacent

# Полная и исправленная версия метода подрыва DoT-эффектов с независимой детонацией каждого статуса
# Полная и исправленная версия метода подрыва DoT-эффектов с независимой детонацией каждого статуса
func explode_dots(target: CombatUnit, attacker: CombatUnit, efficiency: float = 1.0) -> int:
	var exploded_count: int = 0
	if target.statuses.suppression_is_dot and target.statuses.suppression_stacks > 0:
		var marina := get_marina_unit()
		if marina and marina.is_alive():
			var dot := DamageCalculator.calc_dot_damage(marina, 0.15 * target.statuses.suppression_stacks)
			deal_damage(target, dot * efficiency, marina, CombatConstants.Element.ICE, false, "DoT")
			log_message("Взрыв Подавления на %s: %d" % [target.display_name, int(dot * efficiency)])
			exploded_count += 1
	
	# --- НААМА: Взрыв Опьянения вне своего хода ---
	if target.has_meta("naama_intox_stacks") and int(target.get_meta("naama_intox_stacks", 0)) > 0:
		NaamaAbilities.trigger_intoxication_explosion(target, attacker, self, efficiency)
		exploded_count += 1
		
	if target.statuses.entanglement_stacks > 0:
		var dot := DamageCalculator.calc_dot_damage(_get_last_attacker_or_default(), 0.20 * float(target.statuses.entanglement_stacks))
		deal_damage(target, dot * efficiency, _get_last_attacker_or_default(), _get_last_attacker_or_default().element, false, "DoT")
		log_message("Взрыв Связывания на %s: %d" % [target.display_name, int(dot * efficiency)])
		exploded_count += 1
		
	if target.statuses.break_status != "":
		var dot := DamageCalculator.calc_dot_damage(_get_last_attacker_or_default(), 0.30)
		deal_damage(target, dot * efficiency, _get_last_attacker_or_default(), _get_last_attacker_or_default().element, false, "DoT")
		log_message("Взрыв пробоя (%s) на %s: %d" % [target.statuses.break_status, target.display_name, int(dot * efficiency)])
		exploded_count += 1
		
	# ИСПРАВЛЕНО: Две независимые изолированные проверки для раздельного взрыва каждого статуса урона!
	
	# 1. ОТДЕЛЬНЫЙ ВЗРЫВ: Стандартное Горение Сёдзи (120% СА)
	if target.has_meta("shoji_burn_turns") and int(target.get_meta("shoji_burn_turns", 0)) > 0:
		var talent_mult := 1.20
		if attacker.eidolon >= 5:
			talent_mult *= 1.20 # E5
			
		var dot_res: Dictionary = calc_dmg(attacker, target, talent_mult, 0.0, false, 0.0, 0.0, false, false)
		var dot_dmg: float = float(dot_res.get("damage", 0.0))
		
		if attacker.eidolon >= 2:
			dot_dmg *= 1.30
			
		# Е6 Сёдзи: доп. взрывной урон
		if attacker.eidolon >= 6:
			var bonus_mult := 0.60
			var e6_res: Dictionary = calc_dmg(attacker, target, bonus_mult, 0.0, false, 0.0, 0.0, false, false)
			dot_dmg += float(e6_res.get("damage", 0.0))
			log_message("Эйдолон 6 Сёдзи: доп. взрывное Горение наносит %d." % int(float(e6_res.get("damage", 0.0))))
			
		deal_damage(target, dot_dmg * efficiency, attacker, CombatConstants.Element.FIRE, false, "DoT")
		log_message("Взрыв Горения Сёдзи на %s: %d урона." % [target.display_name, int(dot_dmg * efficiency)])
		exploded_count += 1

	# 2. ОТДЕЛЬНЫЙ ВЗРЫВ: Сияние от Идеального Метаморфоза (120% СА)
	if target.has_meta("radiance_status_turns") and int(target.get_meta("radiance_status_turns", 0)) > 0:
		var talent_mult := 0.80
		if attacker.eidolon >= 5:
			talent_mult *= 1.20 # E5
			
		var dot_res: Dictionary = calc_dmg(attacker, target, talent_mult, 0.0, false, 0.0, 0.0, false, false)
		var dot_dmg: float = float(dot_res.get("damage", 0.0))
		
		if attacker.eidolon >= 2:
			dot_dmg *= 1.30
			
		# Е6 Сёдзи: доп. взрывной урон
		if attacker.eidolon >= 6:
			var bonus_mult := 0.60
			var e6_res: Dictionary = calc_dmg(attacker, target, bonus_mult, 0.0, false, 0.0, 0.0, false, false)
			dot_dmg += float(e6_res.get("damage", 0.0))
			log_message("Эйдолон 6 Сёдзи: доп. взрывное Сияние наносит %d." % int(float(e6_res.get("damage", 0.0))))
			
		deal_damage(target, dot_dmg * efficiency, attacker, CombatConstants.Element.FIRE, false, "DoT")
		log_message("Взрыв Сияния Метаморфоза на %s: %d урона." % [target.display_name, int(dot_dmg * efficiency)])
		exploded_count += 1
	
	if target.has_meta("jeff_bass_listen_turns") and int(target.get_meta("jeff_bass_listen_turns", 0)) > 0:
		var jeff := get_jeff_unit()
		if jeff and jeff.is_alive():
			var dot_mult := 0.80 # Базовый коэффициент Шока 80% СА
			
			if jeff.eidolon >= 2 and check_nihility_allies_e2():
				dot_mult *= 1.50
				
			var dot_res: Dictionary = calc_dmg(jeff, target, dot_mult, 0.0, false, 0.0, 0.0, false, false, "DoT")
			var dot_dmg: float = float(dot_res.get("damage", 0.0))
			
			deal_damage(target, dot_dmg * efficiency, jeff, CombatConstants.Element.LIGHTNING, false, "DoT")
			log_message("🎶 Бассы! Слушай! (Взрыв) на %s: нанесено %d урона (%d%% эффективности)." % [target.display_name, int(dot_dmg * efficiency), int(efficiency * 100.0)])
			exploded_count += 1

	# Взрыв Кровотечения от Взломанных Чистильщиков
	if target.has_meta("hacked_bleed_stacks") and int(target.get_meta("hacked_bleed_stacks", 0)) > 0:
		var stacks: int = int(target.get_meta("hacked_bleed_stacks", 0))
		var dot := DamageCalculator.calc_dot_damage(attacker if attacker != null else _get_last_attacker_or_default(), 0.30 * float(stacks))
		deal_damage(target, dot * efficiency, attacker, CombatConstants.Element.PHYSICAL, false, "DoT")
		log_message("🩸 Взрыв Кровотечения [Взлом] x%d на %s: %d урона (%d%% эфф.)." % [stacks, target.display_name, int(dot * efficiency), int(efficiency * 100.0)])
		exploded_count += stacks

	# Взрыв «Отбросить прошлое» Сары • Предвестницы войны
	if target.has_meta("sara_cast_aside_past_turns") and int(target.get_meta("sara_cast_aside_past_turns", 0)) > 0:
		var sara_h := get_sara_harbinger_unit()
		var source_unit := sara_h if sara_h != null and sara_h.is_alive() else attacker
		if source_unit != null:
			var dot_mult := 0.80 # 80% СА
			var dot_res: Dictionary = calc_dmg(source_unit, target, dot_mult, 0.0, false, 0.0, 0.0, false, false, "DoT")
			var dot_dmg: float = float(dot_res.get("damage", 0.0))
			deal_damage(target, dot_dmg * efficiency, source_unit, CombatConstants.Element.IMAGINARY, false, "DoT")
			log_message("⏳ Взрыв «Отбросить прошлое» на %s: нанесено %d урона (%d%% эффективности)." % [target.display_name, int(dot_dmg * efficiency), int(efficiency * 100.0)])
			exploded_count += 1
			notify_debuff_applied(target, source_unit)

	exploded_count += CandyPartyManager.explode_orbital_dots(target, attacker, self, efficiency)

	return exploded_count
				
func execute_dasha_bonus_attack(attacker: CombatUnit) -> void:
	start_attack_action()
	if has_meta("lenskaya_fua_attacker_credited"):
		remove_meta("lenskaya_fua_attacker_credited")
	log_message("★ БОНУС-АТАКА Даши активирована!")
	
	var is_overload: bool = attacker.has_meta("overload_turns") and int(attacker.get_meta("overload_turns", 0)) > 0
	var enemy_count: int = get_living_enemies().size()
	
	var be_val: float = attacker.stats.break_effect
	var hp_pct: float = attacker.stats.hp / attacker.stats.max_hp
	if hp_pct > 0.50:
		var excess_hp_pct: float = (hp_pct - 0.50) * 100.0
		be_val += excess_hp_pct * 0.015
		
	var mult: float = 0.0
	var flat_damage: float = 0.0
	if is_overload:
		mult = 0.20 * be_val + 1.50
		flat_damage = 50.0 * float(enemy_count)
	else:
		mult = 0.10 * be_val + 1.40
		flat_damage = 20.0 * float(enemy_count)
		
	if attacker.eidolon >= 5:
		mult *= 1.20
		flat_damage *= 1.20
		
	var targets := get_living_enemies()
	for enemy in targets:
		var def_ignore := 0.0
		var extra_mult := 1.0
		if attacker.eidolon >= 6:
			def_ignore = 0.20
			if targets.size() == 1:
				extra_mult = 2.0
				log_message("Эйдолон 6 Даши: Бонус-атака по единственной цели наносит удвоенный урон!")
				
		var old_def := enemy.stats.def
		enemy.stats.def *= (1.0 - def_ignore)
		
		var result := calc_dmg(attacker, enemy, mult, 0.0, false, 0.0, 0.0, false, true, "Бонус-атака")
		var bonus_dmg: float = (float(result.get("damage", 0.0)) + flat_damage) * extra_mult
		
		enemy.stats.def = old_def
		
		deal_damage(enemy, bonus_dmg, attacker, attacker.element, result.crit, "Бонус-атака")
		ToughnessSystem.apply_weakness_hit(attacker, enemy, self)
		
	if attacker.eidolon >= 2 and not _has_abundance_ally():
		var heal_pct: float = 50.0 * be_val
		var heal_amount: float = attacker.stats.max_hp * (heal_pct / 100.0)
		heal_unit(attacker, heal_amount)
		log_message("Эйдолон 2 Даши: Восстановлено %d ХП (лечение от ЭП)." % int(heal_amount))
		
	if has_meta("lenskaya_fua_attacker_credited"):
		remove_meta("lenskaya_fua_attacker_credited")
	finish_attack_action()

func _has_abundance_ally() -> bool:
	for ally in allies:
		if ally.path == CombatConstants.Path.ABUNDANCE and ally.is_alive():
			return true
	return false

func apply_shield(unit: CombatUnit, amount: float, turns: int, source_name: String) -> void:
	if unit == null or not unit.is_alive():
		return
	if is_anomaly_simulation_mode():
		var hs_mult: float = LevelManager.get_anomaly_cycle_heal_shield_mult(get_current_cycles())
		amount *= hs_mult
	if unit.has_meta("relic_shield_strength_pct"):
		amount *= (1.0 + float(unit.get_meta("relic_shield_strength_pct", 0.0)))
	var current_val: float = float(unit.get_meta("shield_value", 0.0))
	
	if (unit.id == "danill" or unit.id == "danila") and unit.get_meta("e_shield_active", false):
		if "Ульта" in source_name or "Ult" in source_name:
			unit.set_meta("shield_turns", turns)
			
			if amount > current_val:
				unit.set_meta("shield_value", amount)
				log_message("Щит Данилла перекрыт ультимейтом: прочность обновлена до %d, длительность продлена до %d х." % [int(amount), turns])
			else:
				log_message("Щит Данилла сохранил прочность %d, длительность продлена до %d х." % [int(current_val), turns])
			
			if current_unit == unit:
				unit.set_meta("shield_skip_tick", true)
				
			combat_text_spawned.emit(unit, "Щит: %d" % int(unit.get_meta("shield_value")), Color(0.7, 0.7, 0.7), "", false)
			unit_updated.emit(unit)
			_sync_shield_to_memosprite(unit, float(unit.get_meta("shield_value")), turns, source_name)
			return
	
	if amount >= current_val:
		unit.set_meta("shield_value", amount)
		unit.set_meta("shield_turns", turns)
		unit.set_meta("shield_source", source_name)
		
		if current_unit == unit:
			unit.set_meta("shield_skip_tick", true)
			
		combat_text_spawned.emit(unit, "Щит: %d" % int(amount), Color(0.7, 0.7, 0.7), "", false)
	else:
		var current_turns := int(unit.get_meta("shield_turns", 0))
		if turns > current_turns:
			unit.set_meta("shield_turns", turns)
			log_message("Длительность щита %s продлена до %d х." % [unit.display_name, turns])
			combat_text_spawned.emit(unit, "Щит: %d" % int(current_val), Color(0.7, 0.7, 0.7), "", false)
			
	unit_updated.emit(unit)
	_sync_shield_to_memosprite(unit, amount, turns, source_name)

func _sync_shield_to_memosprite(owner_unit: CombatUnit, amount: float, turns: int, source_name: String) -> void:
	if owner_unit == null or owner_unit is Memosprite or bool(owner_unit.get_meta("is_memosprite", false)):
		return
	if has_meta("in_memosprite_shield_sync") and bool(get_meta("in_memosprite_shield_sync")):
		return
	set_meta("in_memosprite_shield_sync", true)
	if "memosprites" in self:
		for m in memosprites:
			if m != null and m.is_alive() and m.owner == owner_unit:
				apply_shield(m, amount, turns, source_name)
	remove_meta("in_memosprite_shield_sync")
	
# === НАЙДИТЕ И ОБНОВИТЕ ЭТОТ МЕТОД В BATTLE_MANAGER.GD ===
func update_milena_overtone_spd_buff(_unit: CombatUnit, active: bool) -> void:
	for ally in allies:
		if ally.id != "milena" and ally.is_alive():
			var has_buff: bool = ally.get_meta("milena_overtone_spd_active", false)
			
			# Считываем ОРИГИНАЛЬНУЮ чистую базу скорости союзника (без учета реликвий)
			var base_spd: float = float(ally.get_meta("base_spd_original", ally.stats.spd))
			var flat_spd_bonus: float = base_spd * 0.15 # Ровно 15% от чистой базы
			
			if active and not has_buff:
				ally.set_meta("milena_overtone_spd_active", true)
				# Запоминаем точное начисленное плоское значение для последующего корректного снятия
				ally.set_meta("milena_overtone_spd_val", flat_spd_bonus)
				
				ally.add_speed_modifier(0.0, flat_spd_bonus)
				ally.recalculate_action_value()
				action_order_changed.emit()
			elif not active and has_buff:
				var applied_val: float = float(ally.get_meta("milena_overtone_spd_val", flat_spd_bonus))
				ally.set_meta("milena_overtone_spd_active", false)
				
				ally.remove_speed_modifier(0.0, applied_val)
				ally.recalculate_action_value()
				action_order_changed.emit()
				
func _on_danill_e_shield_broken(danill: CombatUnit) -> void:
	if has_meta("lenskaya_fua_attacker_credited"):
		remove_meta("lenskaya_fua_attacker_credited")
	if not danill.get_meta("e_shield_active", false):
		return
	danill.set_meta("e_shield_active", false)
	log_message("★ След Данилла: Усиленный щит навыка E рассеялся!")
	
	var def_val: float = get_effective_def_complete(danill) # ИСПРАВЛЕНО
	var stacks: int = int(danill.get_meta("danill_talent_stacks", 0))
	def_val *= (1.0 + 0.10 * float(stacks))
	if danill.has_meta("danill_trace3_def_buff") and danill.get_meta("danill_trace3_def_buff"):
		def_val *= 1.30
		
	var bonus_dmg: float = def_val * 0.40
	var enemies_list := get_living_enemies()
	for enemy in enemies_list:
		var res := calc_dmg(danill, enemy, 0.40, 0.0, false, 0.0, 0.0, false, true, "Бонус-атака")
		deal_damage(enemy, res.damage, danill, danill.element, res.crit, "Бонус-атака")
		ToughnessSystem.apply_weakness_hit(danill, enemy, self)
		
	log_message("Бонус-атака Данилла нанесла %d урона всем врагам." % int(bonus_dmg))
	gain_skill_point()
	log_message("След Данилла: Восстановлено 1 ОД!")
	
	if has_meta("lenskaya_fua_attacker_credited"):
		remove_meta("lenskaya_fua_attacker_credited")
	
func _apply_relic_effects(unit: CombatUnit, relics: Dictionary) -> void:
	if relics.is_empty() and TeamConfig.get_equipped_relics(unit.id).is_empty():
		return
		
	# Проверяем, есть ли индивидуальные реликвии новой системы
	var equipped_relics: Dictionary = {}
	if relics.has("slots") and relics["slots"] is Dictionary and not relics["slots"].is_empty():
		for slot_name in relics["slots"]:
			var slot_val = relics["slots"][slot_name]
			if slot_val is Dictionary:
				equipped_relics[slot_name] = slot_val
			elif slot_val is String or slot_val is StringName:
				var uid: String = String(slot_val)
				var r_dict: Dictionary = TeamConfig.get_relic(uid)
				if not r_dict.is_empty():
					equipped_relics[slot_name] = r_dict
	elif not TeamConfig.get_equipped_relics(unit.id).is_empty():
		equipped_relics = TeamConfig.get_equipped_relics(unit.id)
		
	var cavern_set_1: String = ""
	var cavern_set_2: String = ""
	var planar_set: String = ""
	
	var relic_atk_pct: float = 0.0
	var relic_def_pct: float = 0.0
	var relic_hp_pct: float = 0.0
	
	if not equipped_relics.is_empty():
		# 1. Применяем характеристики каждой надетой реликвии (основные статы + сабстаты)
		for slot_name in equipped_relics:
			var r: Dictionary = equipped_relics[slot_name]
			var stats_to_apply: Array[Dictionary] = []
			
			var m_stat: Dictionary = r.get("main_stat", {})
			if not m_stat.is_empty():
				stats_to_apply.append(m_stat)
			for s in r.get("substats", []):
				if s is Dictionary:
					stats_to_apply.append(s)
					
			for st in stats_to_apply:
				var s_type: String = String(st.get("type", ""))
				var s_val: float = float(st.get("value", 0.0))
				match s_type:
					"flat_hp":
						unit.stats.max_hp += s_val
					"flat_atk":
						unit.stats.atk += s_val
					"flat_def":
						unit.stats.def += s_val
					"hp_pct":
						relic_hp_pct += s_val
					"atk_pct":
						relic_atk_pct += s_val
					"def_pct":
						relic_def_pct += s_val
					"crit_rate":
						unit.stats.crit_rate += s_val
					"crit_dmg":
						unit.stats.crit_dmg += s_val
					"speed":
						unit.add_speed_modifier(0.0, s_val)
						unit.set_meta("relic_speed_flat", float(unit.get_meta("relic_speed_flat", 0.0)) + s_val)
						unit.recalculate_action_value()
					"ehr":
						unit.stats.effect_hit_rate += s_val
					"eff_res":
						unit.set_meta("relic_effect_res", float(unit.get_meta("relic_effect_res", 0.0)) + s_val)
					"heal":
						unit.set_meta("relic_heal_bonus", float(unit.get_meta("relic_heal_bonus", 0.0)) + s_val)
					"break_effect":
						unit.stats.break_effect += s_val
					"err":
						unit.set_meta("relic_err_bonus", float(unit.get_meta("relic_err_bonus", 0.0)) + s_val)
					"phys_dmg":
						if unit.element == CombatConstants.Element.PHYSICAL or unit.id == "lenskaya_antimatter" or unit.id == "matvey_sky_guardian":
							unit.set_meta("relic_phys_dmg_bonus", float(unit.get_meta("relic_phys_dmg_bonus", 0.0)) + s_val)
					"fire_dmg":
						if unit.element == CombatConstants.Element.FIRE:
							unit.set_meta("relic_fire_dmg_bonus", float(unit.get_meta("relic_fire_dmg_bonus", 0.0)) + s_val)
					"ice_dmg":
						if unit.element == CombatConstants.Element.ICE:
							unit.set_meta("relic_ice_dmg_bonus", float(unit.get_meta("relic_ice_dmg_bonus", 0.0)) + s_val)
					"lightning_dmg":
						if unit.element == CombatConstants.Element.LIGHTNING:
							unit.set_meta("relic_lightning_dmg_bonus", float(unit.get_meta("relic_lightning_dmg_bonus", 0.0)) + s_val)
					"wind_dmg":
						if unit.element == CombatConstants.Element.WIND:
							unit.set_meta("relic_wind_dmg_bonus", float(unit.get_meta("relic_wind_dmg_bonus", 0.0)) + s_val)
					"quantum_dmg":
						if unit.element == CombatConstants.Element.QUANTUM or unit.id == "lenskaya_antimatter" or unit.id == "matvey_sky_guardian":
							unit.set_meta("relic_quantum_dmg_bonus", float(unit.get_meta("relic_quantum_dmg_bonus", 0.0)) + s_val)
					"imaginary_dmg":
						if unit.element == CombatConstants.Element.IMAGINARY or unit.id == "matvey_sky_guardian":
							unit.set_meta("relic_imaginary_dmg_bonus", float(unit.get_meta("relic_imaginary_dmg_bonus", 0.0)) + s_val)
							
		# 2. Подсчет сетовых бонусов из надетых частей
		var cavern_counts: Dictionary = {}
		for c_slot in RelicSystem.CAVERN_SLOTS:
			if equipped_relics.has(c_slot):
				var s_id: String = String(equipped_relics[c_slot].get("set_id", ""))
				if not s_id.is_empty():
					cavern_counts[s_id] = cavern_counts.get(s_id, 0) + 1
					
		for s_id in cavern_counts:
			if cavern_counts[s_id] >= 4:
				cavern_set_1 = s_id
				cavern_set_2 = ""
				break
			elif cavern_counts[s_id] >= 2:
				if cavern_set_1.is_empty():
					cavern_set_1 = s_id
				elif cavern_set_2.is_empty() and cavern_set_1 != s_id:
					cavern_set_2 = s_id
					
		if equipped_relics.has("sphere") and equipped_relics.has("rope"):
			var sph_s: String = String(equipped_relics["sphere"].get("set_id", ""))
			var rope_s: String = String(equipped_relics["rope"].get("set_id", ""))
			if sph_s == rope_s and not sph_s.is_empty():
				planar_set = sph_s
				unit.set_meta("planar_set", planar_set)
				
		unit.set_meta("base_hp_original", unit.stats.max_hp)
		unit.set_meta("base_atk_original", unit.stats.atk)
		unit.set_meta("base_def_original", unit.stats.def)
		unit.set_meta("base_spd_original", unit.stats.spd)
	else:
		cavern_set_1 = String(relics.get("cavern_set_1", ""))
		cavern_set_2 = String(relics.get("cavern_set_2", ""))
		var has_cavern_set: bool = (cavern_set_1 != "")
		
		# 1. СНАЧАЛА ПРИМЕНЯЕМ ПЛОСКИЕ ХАРАКТЕРИСТИКИ ГОЛОВЫ И РУК (ОНИ ВХОДЯТ В ПОСТОЯННЫЕ)
		if has_cavern_set:
			unit.stats.max_hp += 350.0
			unit.stats.atk += 175.0
			
		# 2. КЭШИРУЕМ ПОСТОЯННЫЕ ХАРАКТЕРИСТИКИ (ОНИ ВКЛЮЧАЮТ ГОЛОВУ И РУКИ, НО НЕ ВКЛЮЧАЮТ ПРОЦЕНТЫ)
		unit.set_meta("base_hp_original", unit.stats.max_hp)
		unit.set_meta("base_atk_original", unit.stats.atk)
		unit.set_meta("base_def_original", unit.stats.def)
		unit.set_meta("base_spd_original", unit.stats.spd)
		
		if has_cavern_set:
			# Тело и Ноги: процентные прибавки будут отталкиваться от новых постоянных чисел
			var body_stat: String = String(relics.get("body", ""))
			match body_stat:
				"atk_pct": relic_atk_pct += 0.21
				"def_pct": relic_def_pct += 0.26
				"ehr": unit.stats.effect_hit_rate += 0.21
				"hp_pct": relic_hp_pct += 0.21
				"heal": unit.set_meta("relic_heal_bonus", float(unit.get_meta("relic_heal_bonus", 0.0)) + 0.17)
				"crit_rate": unit.stats.crit_rate += 0.16
				"crit_dmg": unit.stats.crit_dmg += 0.32
				
			var feet_stat: String = String(relics.get("feet", ""))
			match feet_stat:
				"atk_pct": relic_atk_pct += 0.21
				"hp_pct": relic_hp_pct += 0.21
				"def_pct": relic_def_pct += 0.26
				"speed":
					unit.add_speed_modifier(0.0, 12.0)
					unit.set_meta("relic_speed_flat", 12.0)
					unit.recalculate_action_value()

		planar_set = String(relics.get("planar_set", ""))
		var has_planar_set: bool = (planar_set != "")
		
		if has_planar_set:
			unit.set_meta("planar_set", planar_set)
			
			var sphere_stat: String = String(relics.get("sphere", ""))
			var sphere_matched_element: int = -1
			match sphere_stat:
				"phys_dmg": sphere_matched_element = CombatConstants.Element.PHYSICAL
				"ice_dmg": sphere_matched_element = CombatConstants.Element.ICE
				"fire_dmg": sphere_matched_element = CombatConstants.Element.FIRE
				"wind_dmg": sphere_matched_element = CombatConstants.Element.WIND
				"lightning_dmg": sphere_matched_element = CombatConstants.Element.LIGHTNING
				"quantum_dmg": sphere_matched_element = CombatConstants.Element.QUANTUM
				"imaginary_dmg": sphere_matched_element = CombatConstants.Element.IMAGINARY
			
			if sphere_matched_element != -1:
				var matches: bool = (unit.element == sphere_matched_element) or (unit.id == "lenskaya_antimatter" and (sphere_matched_element == CombatConstants.Element.PHYSICAL or sphere_matched_element == CombatConstants.Element.QUANTUM)) or (unit.id == "matvey_sky_guardian" and (sphere_matched_element == CombatConstants.Element.PHYSICAL or sphere_matched_element == CombatConstants.Element.QUANTUM or sphere_matched_element == CombatConstants.Element.IMAGINARY))
				if matches:
					var meta_key := ""
					match sphere_matched_element:
						CombatConstants.Element.PHYSICAL: meta_key = "relic_phys_dmg_bonus"
						CombatConstants.Element.QUANTUM: meta_key = "relic_quantum_dmg_bonus"
						CombatConstants.Element.ICE: meta_key = "relic_ice_dmg_bonus"
						CombatConstants.Element.FIRE: meta_key = "relic_fire_dmg_bonus"
						CombatConstants.Element.WIND: meta_key = "relic_wind_dmg_bonus"
						CombatConstants.Element.LIGHTNING: meta_key = "relic_lightning_dmg_bonus"
						CombatConstants.Element.IMAGINARY: meta_key = "relic_imaginary_dmg_bonus"
					if meta_key != "":
						unit.set_meta(meta_key, float(unit.get_meta(meta_key, 0.0)) + 0.19)
					unit.set_meta("relic_dmg_bonus", 0.19)
					unit.set_meta("relic_elemental_type", sphere_stat)
					log_message("🛡 Релики: Наложен бонус стихийного урона +19%% для %s." % unit.display_name)
				else:
					log_message("🛡 Релики: Сфера %s не подходит элементу %s (урон не начислен)." % [sphere_stat, unit.display_name])
			elif sphere_stat == "atk_pct":
				relic_atk_pct += 0.21
			elif sphere_stat == "def_pct":
				relic_def_pct += 0.26
			elif sphere_stat == "hp_pct":
				relic_hp_pct += 0.21
				
			var rope_stat: String = String(relics.get("rope", ""))
			match rope_stat:
				"atk_pct": relic_atk_pct += 0.21
				"hp_pct": relic_hp_pct += 0.21
				"def_pct": relic_def_pct += 0.26
				"break_effect": unit.stats.break_effect += 0.32
				"err": unit.set_meta("relic_err_bonus", 0.10)
			
	# --- 3. АКТИВАЦИЯ ЭФФЕКТОВ НАБОРОВ (РАССЧИТЫВАЕТСЯ ДО ПРИМЕНЕНИЯ ПРОЦЕНТОВ К СТАТАМ) ---
	var is_symbiosis_2: bool = (cavern_set_1 == "symbiosis" or cavern_set_2 == "symbiosis")
	var is_symbiosis_4: bool = (cavern_set_1 == "symbiosis" and cavern_set_2 == "")
	var is_chaos_2: bool = (cavern_set_1 == "chaos" or cavern_set_2 == "chaos")
	var is_chaos_4: bool = (cavern_set_1 == "chaos" and cavern_set_2 == "")
	var is_mortal_world_2: bool = (cavern_set_1 == "mortal_world" or cavern_set_2 == "mortal_world")
	var is_mortal_world_4: bool = (cavern_set_1 == "mortal_world" and cavern_set_2 == "")
	var is_lava_fighter_2: bool = (cavern_set_1 == "lava_fighter" or cavern_set_2 == "lava_fighter")
	var is_lava_fighter_4: bool = (cavern_set_1 == "lava_fighter" and cavern_set_2 == "")
	var is_light_gift_2: bool = (cavern_set_1 == "light_gift" or cavern_set_2 == "light_gift")
	var is_light_gift_4: bool = (cavern_set_1 == "light_gift" and cavern_set_2 == "")
	var is_hope_beam_2: bool = (cavern_set_1 == "hope_beam" or cavern_set_2 == "hope_beam")
	var is_hope_beam_4: bool = (cavern_set_1 == "hope_beam" and cavern_set_2 == "")
	var is_rapid_response_2: bool = (cavern_set_1 == "rapid_response" or cavern_set_2 == "rapid_response")
	var is_rapid_response_4: bool = (cavern_set_1 == "rapid_response" and cavern_set_2 == "")
	var is_biology_doctor_2: bool = (cavern_set_1 == "biology_doctor" or cavern_set_2 == "biology_doctor")
	var is_biology_doctor_4: bool = (cavern_set_1 == "biology_doctor" and cavern_set_2 == "")
	var is_dying_planet_2: bool = (cavern_set_1 == "dying_planet" or cavern_set_2 == "dying_planet")
	var is_dying_planet_4: bool = (cavern_set_1 == "dying_planet" and cavern_set_2 == "")
	# Регистрация 2-частных и 4-частных комплектов версии 1.1 и 1.2
	var is_lost_self_2: bool = (cavern_set_1 == "lost_self" or cavern_set_2 == "lost_self")
	var is_lost_self_4: bool = (cavern_set_1 == "lost_self" and cavern_set_2 == "")
	var is_galilean_2: bool = (cavern_set_1 == "galilean" or cavern_set_2 == "galilean")
	var is_galilean_4: bool = (cavern_set_1 == "galilean" and cavern_set_2 == "")
	var is_silhouette_2: bool = (cavern_set_1 == "silhouette" or cavern_set_2 == "silhouette")
	var is_silhouette_4: bool = (cavern_set_1 == "silhouette" and cavern_set_2 == "")
	var is_accepted_sin_2: bool = (cavern_set_1 == "accepted_sin" or cavern_set_2 == "accepted_sin")
	var is_accepted_sin_4: bool = (cavern_set_1 == "accepted_sin" and cavern_set_2 == "")
	var is_bereft_future_2: bool = (cavern_set_1 == "bereft_future" or cavern_set_2 == "bereft_future")
	var is_bereft_future_4: bool = (cavern_set_1 == "bereft_future" and cavern_set_2 == "")
	var is_damaged_strings_2: bool = (cavern_set_1 == "damaged_strings" or cavern_set_2 == "damaged_strings")
	var is_damaged_strings_4: bool = (cavern_set_1 == "damaged_strings" and cavern_set_2 == "")
	var is_dying_stars_child_2: bool = (cavern_set_1 == "dying_stars_child" or cavern_set_2 == "dying_stars_child")
	var is_dying_stars_child_4: bool = (cavern_set_1 == "dying_stars_child" and cavern_set_2 == "")
	var is_dark_side_defector_2: bool = (cavern_set_1 == "dark_side_defector" or cavern_set_2 == "dark_side_defector")
	var is_dark_side_defector_4: bool = (cavern_set_1 == "dark_side_defector" and cavern_set_2 == "")
	var is_bloom_defender_2: bool = (cavern_set_1 == "bloom_defender" or cavern_set_2 == "bloom_defender")
	var is_bloom_defender_4: bool = (cavern_set_1 == "bloom_defender" and cavern_set_2 == "")
	
	# Сет 1: Жертва долгого симбиоза
	if is_symbiosis_2 and unit.element == CombatConstants.Element.ICE:
		unit.set_meta("relic_ice_dmg_bonus", float(unit.get_meta("relic_ice_dmg_bonus", 0.0)) + 0.10)
	if is_symbiosis_4:
		unit.stats.effect_hit_rate += 0.12
		unit.set_meta("set_symbiosis_4", true)
		
	# Сет 2: Истинный родоначальник хаоса
	if is_chaos_2 and (unit.element == CombatConstants.Element.QUANTUM or unit.id == "lenskaya_antimatter"):
		unit.set_meta("relic_quantum_dmg_bonus", float(unit.get_meta("relic_quantum_dmg_bonus", 0.0)) + 0.10)
	if is_chaos_4:
		unit.set_meta("set_chaos_4", true)
		
	# Сет 3: Отпор бренного мира
	if is_mortal_world_2 and (unit.element == CombatConstants.Element.PHYSICAL or unit.id == "lenskaya_antimatter"):
		unit.set_meta("relic_phys_dmg_bonus", float(unit.get_meta("relic_phys_dmg_bonus", 0.0)) + 0.10)
	if is_mortal_world_4:
		unit.stats.weakness_efficiency += 0.15 
		unit.set_meta("set_mortal_world_4", true)

	# Сет 4: Боец огня и лавы
	if is_lava_fighter_2 and unit.element == CombatConstants.Element.FIRE:
		unit.set_meta("relic_fire_dmg_bonus", float(unit.get_meta("relic_fire_dmg_bonus", 0.0)) + 0.10)
	if is_lava_fighter_4:
		unit.set_meta("set_lava_fighter_4", true)

	# Сет 5: Принявший дар света
	if is_light_gift_2 and unit.element == CombatConstants.Element.LIGHTNING:
		unit.set_meta("relic_lightning_dmg_bonus", float(unit.get_meta("relic_lightning_dmg_bonus", 0.0)) + 0.10)
	if is_light_gift_4:
		unit.set_meta("set_light_gift_4", true)

	# Сет 6: Дающий луч надежды путник
	if is_hope_beam_2 and unit.element == CombatConstants.Element.IMAGINARY:
		unit.set_meta("relic_imaginary_dmg_bonus", float(unit.get_meta("relic_imaginary_dmg_bonus", 0.0)) + 0.10)
	if is_hope_beam_4:
		unit.set_meta("set_hope_beam_4", true)

	# Сет 7: Отряд быстрого реагирования
	if is_rapid_response_2 and unit.element == CombatConstants.Element.WIND:
		unit.set_meta("relic_wind_dmg_bonus", float(unit.get_meta("relic_wind_dmg_bonus", 0.0)) + 0.10)
	if is_rapid_response_4:
		unit.set_meta("set_rapid_response_4", true)
		
	# Сет 8: Доктор биологических наук (исходящее исцеление)
	if is_biology_doctor_2:
		unit.set_meta("relic_heal_bonus", float(unit.get_meta("relic_heal_bonus", 0.0)) + 0.10)
	if is_biology_doctor_4:
		unit.set_meta("set_biology_doctor_4", true)
		
	# Сет 9: Оборона умирающей планеты (защита и щиты)
	if is_dying_planet_2:
		relic_def_pct += 0.15 # Добавляем к проценту защиты ДО применения
	if is_dying_planet_4:
		unit.set_meta("relic_shield_strength_pct", 0.20)
		
	# Сет: Потерянное в вечности «Я» (+15% СА)
	if is_lost_self_2:
		relic_atk_pct += 0.15
	if is_lost_self_4:
		unit.set_meta("set_lost_self_4", true)
		
	# Сет: Галилеянин изолированного мира (+20% урон бонус-атак базово)
	if is_galilean_2:
		unit.set_meta("set_galilean_2", true)
	if is_galilean_4:
		unit.set_meta("set_galilean_4", true)
		
	# Сет: Прячущийся во тьме силуэт (+16% Крит. урона)
	if is_silhouette_2:
		unit.stats.crit_dmg += 0.16
	if is_silhouette_4:
		unit.set_meta("set_silhouette_4", true)
		
	# Сет: Принявший грех глава (+12% ХП)
	if is_accepted_sin_2:
		relic_hp_pct += 0.12
	if is_accepted_sin_4:
		unit.set_meta("set_accepted_sin_4", true)
		
	# Сет: Исследователь отнятого будущего (+6% скорости)
	if is_bereft_future_2:
		unit.add_speed_modifier(0.06, 0.0)
	if is_bereft_future_4:
		unit.set_meta("set_bereft_future_4", true)

	# Сет: След из повреждённых строк
	if is_damaged_strings_2:
		unit.set_meta("set_damaged_strings_2", true)
	if is_damaged_strings_4:
		unit.set_meta("set_damaged_strings_4", true)

	# Сет: Дитя умирающих звёзд
	if is_dying_stars_child_2:
		unit.stats.crit_rate += 0.08
	if is_dying_stars_child_4:
		unit.set_meta("set_dying_stars_child_4", true)

	# Сет: Перебежщик тёмной стороны (+16% ЭП)
	if is_dark_side_defector_2:
		unit.stats.break_effect += 0.16
	if is_dark_side_defector_4:
		unit.set_meta("set_dark_side_defector_4", true)

	# Сет: Защитница цветущей земли (+12% СА, +6% скорости пока дух на поле)
	if is_bloom_defender_2:
		relic_atk_pct += 0.12
		unit.set_meta("set_bloom_defender_2", true)
		var spr: Memosprite = MemospriteSystem.get_sprite(unit, self)
		if spr != null and spr.is_alive():
			unit.add_speed_modifier(0.06, 0.0)
			unit.set_meta("bloom_defender_spd_active", true)
	if is_bloom_defender_4:
		unit.set_meta("set_bloom_defender_4", true)
		
	# ПЛАНАРНЫЕ НАБОРЫ (Базовое безусловное начисление)
	if planar_set == "lost_edge":
		relic_hp_pct += 0.12 # Базовые +12% ХП начисляются всегда
		unit.set_meta("has_set_lost_edge", true) # Вешаем маркер для динамического баффа пати

	# Свободный остров Япония (+15% защиты, доп. +15% если ШПЭ >= 50%)
	if planar_set == "japan_island":
		relic_def_pct += 0.15 # Базовые +15% Защиты
		unit.set_meta("has_set_japan_island", true)
		var check_ehr: float = unit.stats.effect_hit_rate
		if unit.id == "valramors":
			check_ehr += unit.stats.crit_rate * 0.35
		if check_ehr >= 0.50:
			relic_def_pct += 0.15 # Дополнительные +15% Защиты (ШПЭ статичен на старте)

	# Краснодар - сердце апокалипсиса
	if planar_set == "krasnodar":
		unit.stats.crit_rate += 0.08 # Базовые +8% Крита
		unit.set_meta("has_set_krasnodar", true) # Вешаем маркер для динамического баффа ульты
			
	# Сияющий Детройт (+12% СА базово)
	if planar_set == "detroit":
		relic_atk_pct += 0.12 # Базовые +12% Силы Атаки начисляются всегда
		unit.set_meta("has_set_detroit", true) # Вешаем маркер для динамического баффа +12% СА при скорости >= 120
		
	# Сет: Другая сторона вселенной
	if planar_set == "other_side_universe":
		unit.stats.crit_rate += 0.12
		unit.set_meta("has_set_other_side_universe", true)
		
	# Сет: Погрязший в руинах Иркутск
	if planar_set == "irkutsk":
		unit.set_meta("has_set_irkutsk", true)

	# Сет: Сервер в глубинах реальности (+6% скорости)
	if planar_set == "server_depths":
		unit.add_speed_modifier(0.06, 0.0)
		unit.set_meta("has_set_server_depths", true)

	# Сет: Потайные глубины Изнанки (+12% СА)
	if planar_set == "inverted_depths":
		relic_atk_pct += 0.12
		unit.set_meta("has_set_inverted_depths", true)

	# Сет: Восставший Краснодар (+16% КУ)
	if planar_set == "risen_krasnodar":
		unit.stats.crit_dmg += 0.16
		unit.set_meta("has_set_risen_krasnodar", true)

	# Сет: Замурованный под руинами штаб (+16% ЭП)
	if planar_set == "ruins_hq":
		unit.stats.break_effect += 0.16
		unit.set_meta("has_set_ruins_hq", true)

	# Сет: Вечный Элизиум (+6% СКОР)
	if planar_set == "eternal_elysium":
		unit.add_speed_modifier(0.06, 0.0)
		unit.set_meta("has_set_eternal_elysium", true)

	# Сет: Трущобы Хаэттэ-Таун (+12% СА)
	if planar_set == "haette_slums":
		relic_atk_pct += 0.12
		unit.set_meta("has_set_haette_slums", true)

	# Аномалия данжа «Руины восстания»: +40% Эффекта пробития отряду
	if battle_mode == "dungeon_rebellion_ruins" and unit.is_ally:
		unit.stats.break_effect += 0.40
			
	# --- 4. ПРИМЕНЕНИЕ ВСЕХ НАКОПЛЕННЫХ ПРОЦЕНТОВ К СТАТАМ ---
	# ИСПРАВЛЕНО: Процентные модификаторы НЕ МУТИРУЮТ unit.stats.atk и unit.stats.def напрямую!
	# Они сохраняются в метаданные и рассчитываются динамически (СА в calc_dmg, ЗАЩ при ударах врагов)
	if relic_hp_pct > 0.0:
		unit.set_meta("relic_hp_pct", relic_hp_pct)
		unit.stats.max_hp += unit.stats.max_hp * relic_hp_pct
		
	if relic_atk_pct > 0.0:
		unit.set_meta("relic_atk_pct", relic_atk_pct)
		# unit.stats.atk остается неизменной (только база + руки)
		
	if relic_def_pct > 0.0:
		unit.set_meta("relic_def_pct", relic_def_pct)
		# unit.stats.def остается неизменной (только база)
		
	# Восстанавливаем здоровье до 100% после изменения max_hp
	unit.stats.hp = unit.stats.max_hp
		
func _handle_enemy_death_reinforcement(dead_enemy: CombatUnit) -> void:
	if dead_enemy == null or dead_enemy.is_ally:
		return

	if battle_mode.begins_with("pure_fiction_"):
		var idx: int = enemies.find(dead_enemy)
		if idx == -1:
			return

		var is_boss: bool = dead_enemy.get_meta("is_pure_fiction_boss", false) or dead_enemy == pure_fiction_boss_unit
		var is_elite: bool = dead_enemy.get_meta("is_pure_fiction_elite", false)

		# Начисляем 5 ед. Боевого духа за победу над любым противником
		add_pure_fiction_grit(5)

		if is_boss:
			pure_fiction_current_score = PureFictionManager.MAX_SCORE_PER_HALF
			pure_fiction_boss_hp_score_awarded = float(PureFictionManager.SCORE_WAVE3_BOSS_MAX)
			pure_fiction_score_changed.emit(pure_fiction_current_score, PureFictionManager.MAX_SCORE_PER_HALF)
			log_message("👑 Босс Чистого вымысла повержен! Достигнут максимум очков (%d)!" % PureFictionManager.MAX_SCORE_PER_HALF)
			_end_pure_fiction_half("boss_defeated")
			return

		# Начисляем очки за уничтожение противника
		add_pure_fiction_kill_score(false, is_elite)

		# Резерв подкрепления: спавним нового противника на освободившийся слот
		if pure_fiction_wave_reserve_pool > 0 and not is_boss:
			pure_fiction_wave_reserve_pool -= 1
			var new_m := PureFictionManager.create_wave_respawn_minion(pure_fiction_floor, pure_fiction_wave, pure_fiction_half, idx)
			_apply_admin_enemy_hp_multiplier(new_m)
			enemies[idx] = new_m
			log_message("📥 Подкрепление вступает в бой на Волне %d! (Осталось в запасе: %d)" % [pure_fiction_wave, pure_fiction_wave_reserve_pool])
			pure_fiction_enemy_respawned.emit(idx, dead_enemy, new_m)
			action_order_changed.emit()
		else:
			# Резерв исчерпан или это босс - удаляем поверженного врага из списка и оповещаем UI
			enemies.erase(dead_enemy)
			pure_fiction_enemy_respawned.emit(idx, dead_enemy, null)
			action_order_changed.emit()
		return

	var is_fiction := (battle_mode == "fiction")
	var is_test_fiction := (battle_mode == "test_env" and TeamConfig.test_submode == "fiction")
	if not is_fiction and not is_test_fiction:
		return
		
	fiction_defeated_count += 1
	var total_count: int = TeamConfig.test_fiction_count if is_test_fiction else 15
	var enemy_name: String = "Тест Солдат" if is_test_fiction else "солдат Пустоты"
	log_message("💀 Повержен %s (%d / %d)" % [enemy_name, fiction_defeated_count, total_count])
	
	var idx: int = enemies.find(dead_enemy) # Явно типизирован int
	if idx == -1:
		return
		
	if fiction_max_pool > 0:
		fiction_max_pool -= 1
		
		# Создаём абсолютно чистого нового юнита
		var new_soldier: CombatUnit = null
		if is_test_fiction:
			new_soldier = TestSoldier.create_unit(TeamConfig.test_fiction_hp, 400.0)
		else:
			new_soldier = VoidSoldier.create_unit() # Явно типизирован CombatUnit
		new_soldier.slot_index = idx # Закрепляем за тем же слотом
		_apply_admin_enemy_hp_multiplier(new_soldier)
		
		# Задаем чистую шкалу AV без хвостов
		new_soldier.recalculate_action_value()
		new_soldier.action_value = new_soldier.base_action_value
		
		# Кэшируем его оригинальные статы для Инфо
		new_soldier.set_meta("base_hp_original", new_soldier.stats.max_hp)
		new_soldier.set_meta("base_atk_original", new_soldier.stats.atk)
		new_soldier.set_meta("base_def_original", new_soldier.stats.def)
		new_soldier.set_meta("base_spd_original", new_soldier.stats.spd)
		
		# Заменяем мертвого солдата на живого в массиве
		enemies[idx] = new_soldier
		
		log_message("📥 На поле боя вступает новый %s! (Осталось в запасе: %d)" % [enemy_name, fiction_max_pool])
		
		# Оповещаем UI, что нужно обновить связи карточек с новыми врагами
		enemies_reshuffled.emit.call_deferred()
		action_order_changed.emit()

# Мост для прямой регистрации дебаффов (гарантирует совместимость и защиту от вылетов)
func register_feel_my_presence_debuff(unit: CombatUnit, debuff_type: String) -> void:
	if unit == null or not unit.is_alive():
		return
	if unit.get_meta("light_cone_id", "") != "feel_my_presence":
		return
		
	var type_name := "Защиты" if debuff_type == "def" else ("Скорости" if debuff_type == "spd" else "Силы атаки")
	_grant_feel_presence_stack(unit, debuff_type, type_name)
	
# === ДОБАВИТЬ ЭТОТ МЕТОД В САМЫЙ НИЗ BATTLE_MANAGER.GD ===
func _evaluate_planar_start_conditions(unit: CombatUnit) -> void:
	if not unit.has_meta("planar_set"):
		return
		
	var planar_set: String = String(unit.get_meta("planar_set", ""))
	
	if planar_set == "detroit":
		var spd: float = unit.stats.get_effective_spd()
		if spd >= 120.0:
			var base_atk_val: float = float(unit.get_meta("base_atk_original", unit.stats.atk))
			var current_relic_pct: float = float(unit.get_meta("relic_atk_pct", 0.0))
			
			# Обновляем процент баффа в метаданных (было 12%, стало 24%)
			var new_relic_pct: float = current_relic_pct + 0.12
			unit.set_meta("relic_atk_pct", new_relic_pct)
			
			# Пересчитываем итоговую СА от чистой базы
			unit.stats.atk = base_atk_val * (1.0 + new_relic_pct)
			
			unit.set_meta("relic_detroit_atk_pct", 0.24)
			log_message("⚡ Сет Детройта: Скорость %s на старте боя %.0f >= 120! Получен дополнительный бонус +12%% СА." % [unit.display_name, spd])
			
	elif planar_set == "lost_edge":
		var spd: float = unit.stats.get_effective_spd()
		if spd >= 120.0:
			unit.set_meta("planar_lost_edge_active", true)
			log_message("⚡ Сет Лаборатории края: Скорость %s на старте боя %.0f >= 120! Вся пати получает +8%% СА." % [unit.display_name, spd])
			
	elif planar_set == "japan_island":
		var ehr: float = unit.stats.effect_hit_rate
		if ehr >= 0.50:
			var current_relic_def: float = float(unit.get_meta("relic_def_pct", 0.0))
			# Обновляем процент защиты в метаданных (добавляем +15%)
			unit.set_meta("relic_def_pct", current_relic_def + 0.15)
			# Мутация unit.stats.def УДАЛЕНА.
			log_message("⚡ Сет Японии: ШПЭ %s на старте боя %.0f%% >= 50%%! Получена дополнительная защита +15%% DEF." % [unit.display_name, ehr * 100.0])
			
	elif planar_set == "krasnodar":
		var cr: float = unit.stats.crit_rate
		if cr >= 0.50:
			unit.set_meta("planar_krasnodar_active", true)
			log_message("⚡ Сет Краснодара: Крит. Шанс %s на старте боя %.0f%% >= 50%%! Урон ульты и бонус-атак повышен на 15%%." % [unit.display_name, cr * 100.0])

	elif planar_set == "haette_slums":
		var path_shared: bool = false
		for ally in allies:
			if ally != null and ally != unit and ally.is_alive():
				if not (ally is Memosprite) and not bool(ally.get_meta("is_memosprite", false)):
					if ally.path == unit.path:
						path_shared = true
						break
		if path_shared:
			unit.stats.crit_rate += 0.12
			unit.set_meta("haette_slums_crit_active", true)
			log_message("🏙 [Трущобы Хаэттэ-Таун] В отряде есть союзник того же Пути (%s)! Крит. шанс %s повышен на +12%%." % [CharacterRegistry.get_path_name(unit.path), unit.display_name])

# === НАЙДИТЕ ЭТОТ МЕТОД В САМОМ НИЗУ BATTLE_MANAGER.GD И ЗАМЕНИТЕ ЕГО ===
# === ПОЛНОСТЬЮ ЗАМЕНИТЕ ЭТОТ МЕТОД В САМЫЙ НИЗУ BATTLE_MANAGER.GD ===
# Полный расчет боевой силы атаки с защитой от бесконечной рекурсии таланта Милены
# === ПОЛНОСТЬЮ ЗАМЕНИТЕ ЭТОТ МЕТОД В BATTLE_MANAGER.GD ===
func get_effective_atk_complete(unit: CombatUnit) -> float:
	if unit == null:
		return 0.0
		
	var s := unit.stats
	var relic_atk_pct_val: float = float(unit.get_meta("relic_atk_pct", 0.0))
	
	
	if unit.id == "valramors":
		var is_active := (unit.slot_index == 0) or (unit.eidolon >= 6)
		if is_active:
			var ehr := ValramorsAbilities.get_valramors_ehr(unit)
			relic_atk_pct_val += ehr # Прибавляем ШПЭ (например, 0.60 для +60% СА) в проценты реликвий
			
	var lc_pct_val: float = 0.0
	if unit.has_meta("lc_atk_pct_bonus"):
		lc_pct_val = float(unit.get_meta("lc_atk_pct_bonus", 0.0))
		
	var detroit_dynamic_atk_pct := 0.0
	if unit.has_meta("has_set_detroit"):
		if s.get_effective_spd() >= 120.0:
			detroit_dynamic_atk_pct = 0.12
	
	var dasha_e1_flat: float = 0.0
	if unit.id == "dasha_admin" and unit.eidolon >= 1:
		var eff_def := get_effective_def_complete(unit)
		if eff_def > 3000.0:
			dasha_e1_flat += floorf((eff_def - 3000.0) / 100.0) * 150.0
			
	# Независимые баффы силы атаки от новых конусов
	var stage_partner_pct: float = 0.0
	if unit.has_meta("stage_partner_turns") and int(unit.get_meta("stage_partner_turns", 0)) > 0:
		stage_partner_pct = 0.15
		
	# Независимый дебафф силы атаки от Таланта Валраморса (-15% СА)
	var valramors_debuff_pct: float = 0.0
	if unit.has_meta("valramors_talent_turns") and int(unit.get_meta("valramors_talent_turns", 0)) > 0:
		valramors_debuff_pct = -0.15

	var blazing_sun_pct: float = 0.0
	if unit.has_meta("blazing_sun_turns") and int(unit.get_meta("blazing_sun_turns", 0)) > 0:
		blazing_sun_pct = 0.40
		
	var lost_edge_count: int = 0
	for ally in allies:
		if ally.is_alive() and ally.has_meta("has_set_lost_edge"):
			if ally.stats.get_effective_spd() >= 120.0:
				lost_edge_count += 1
				
	var lost_edge_bonus: float = 0.08 * float(lost_edge_count)
	
	var q_pct: float = 0.0
	var q_flat: float = 0.0
	if unit.has_meta("arseniy_q_turns") and int(unit.get_meta("arseniy_q_turns", 0)) > 0:
		q_pct = float(unit.get_meta("arseniy_q_atk_percent", 0.0))
		q_flat = float(unit.get_meta("arseniy_q_atk_flat", 0.0))
		
	var faction_pct: float = 0.0
	if unit.has_meta("faction_chaos_atk_pct"):
		faction_pct += float(unit.get_meta("faction_chaos_atk_pct", 0.0))
	if unit.has_meta("faction_empyrean_atk_pct"):
		faction_pct += float(unit.get_meta("faction_empyrean_atk_pct", 0.0))
	
	var relic_flat_atk: float = 0.0
	if unit.has_meta("relic_galilean_atk_pct"):
		relic_flat_atk += unit.stats.atk * float(unit.get_meta("relic_galilean_atk_pct", 0.0))
	if unit.has_meta("relic_silhouette_atk_pct"):
		relic_flat_atk += unit.stats.atk * float(unit.get_meta("relic_silhouette_atk_pct", 0.0))
	

	# След 2 Айзека: +30% СА на 2 хода после использования Навыка Е
	var isaac_trace2_pct: float = 0.0
	if unit.has_meta("isaac_admin_trace2_atk_turns") and int(unit.get_meta("isaac_admin_trace2_atk_turns", 0)) > 0:
		isaac_trace2_pct = 0.30
		
	var milena_flat_atk: float = 0.0
	var milena_overtone_pct: float = 0.0
	var milena_unit := get_milena_unit()
	if milena_unit and milena_unit.is_alive() and unit.is_ally:
		# ИСПРАВЛЕНО: Рекурсивный вызов перенесен внутрь проверки. Бесконечный цикл устранен.
		if unit.id != "milena":
			var milena_eff_atk: float = get_effective_atk_complete(milena_unit)
			milena_flat_atk += milena_eff_atk * 0.05
			if int(milena_unit.get_meta("milena_overtone_turns", 0)) > 0:
				milena_overtone_pct = 0.30
			
	var vika_flat: float = 0.0
	if unit.id == "vika" and unit.has_meta("vika_e_atk_buff"):
		vika_flat = float(unit.get_meta("vika_e_atk_buff", 0.0))
		
	var keloist_flat_atk_buff_val: float = 0.0
	if unit.has_meta("keloist_flat_atk_buff"):
		keloist_flat_atk_buff_val = float(unit.get_meta("keloist_flat_atk_buff", 0.0))
		
	var standard_pct: float = unit.statuses.self_atk_buff_percent + unit.statuses.atk_buff_percent
	var standard_flat: float = unit.statuses.atk_buff_flat
	
	var pusenkov_sg := get_pusenkov_sky_guardian_unit()
	if pusenkov_sg != null and pusenkov_sg.is_alive() and unit.is_ally:
		if int(pusenkov_sg.get_meta("pusenkov_gleam_of_dreams_turns", 0)) > 0:
			standard_flat += pusenkov_sg.stats.atk * 0.15 + 220.0

	var dotseva_sg := get_dotseva_sky_guardian_unit()
	if dotseva_sg != null and dotseva_sg.is_alive() and unit.is_ally:
		if int(dotseva_sg.get_meta("dotseva_empyrean_blessing_turns", 0)) > 0:
			if DotsevaSkyGuardianAbilities.is_sky_guardian(unit):
				standard_flat += dotseva_sg.stats.atk * 0.30 + 100.0

	if unit.has_meta("dotseva_fallen_star_turns") and int(unit.get_meta("dotseva_fallen_star_turns", 0)) > 0:
		if DotsevaSkyGuardianAbilities.is_sky_guardian(unit):
			if dotseva_sg != null and dotseva_sg.is_alive():
				standard_flat += dotseva_sg.stats.atk * 0.40 + 180.0
			elif unit.has_meta("dotseva_fallen_star_flat_atk"):
				standard_flat += float(unit.get_meta("dotseva_fallen_star_flat_atk", 0.0))
	
	var lenskaya_t3_pct := 0.0
	if unit.has_meta("lenskaya_trace3_atk_percent"):
		lenskaya_t3_pct = float(unit.get_meta("lenskaya_trace3_atk_percent", 0.0))
	
	# Прибавка силы атаки союзникам от Остатков золота Жоана (+4% за стак)
	var joan_gold_pct := 0.0
	var js_unit := get_joan_spirit_unit()
	if js_unit and js_unit.is_alive() and unit.is_ally:
		var gold_stacks: int = int(js_unit.get_meta("joan_gold_remnants", 0))
		joan_gold_pct = float(gold_stacks) * 0.04
	
	var shoji_swan_atk_pct := 0.0
	if unit.has_meta("shoji_swan_atk_turns") and int(unit.get_meta("shoji_swan_atk_turns", 0)) > 0:
		shoji_swan_atk_pct = 0.50

	var save_world_plan_atk_pct := 0.0
	if unit.has_meta("save_world_plan_stacks"):
		save_world_plan_atk_pct = 0.04 * float(unit.get_meta("save_world_plan_stacks", 0))

	# Бафф Силы Атаки Ленской при выходе из «В изнанке» (+40% на 3 хода)
	var lenskaya_am_self_atk_pct := 0.0
	if unit.has_meta("lenskaya_am_atk_buff_turns") and int(unit.get_meta("lenskaya_am_atk_buff_turns", 0)) > 0:
		lenskaya_am_self_atk_pct = 0.40

	# Бафф Силы Атаки команды от Навыка E «Хранитель Ничто»
	var lenskaya_am_team_flat := 0.0
	if unit.has_meta("lenskaya_am_team_atk_turns") and int(unit.get_meta("lenskaya_am_team_atk_turns", 0)) > 0:
		lenskaya_am_team_flat = float(unit.get_meta("lenskaya_am_team_atk_boost", 0.0))

	# Бафф Силы Атаки союзникам Антиматерии от Следа 3 Вельзевул (+10% за каждое сердце, макс +40%)
	var velz_t3_pct := 0.0
	var velz_t3_unit := get_velzebul_unit()
	if velz_t3_unit and velz_t3_unit.is_alive() and is_antimatter_member(unit):
		var hearts: int = int(velz_t3_unit.get_meta("velzebul_sinful_hearts", 0))
		velz_t3_pct = minf(float(hearts) * 0.10, 0.40)
		
	# Бафф Силы Атаки от светового конуса «Выход из-за кулис» (+30% на 1 ход)
	var btc_atk_pct := 0.0
	if unit.has_meta("btc_atk_buff_turns") and int(unit.get_meta("btc_atk_buff_turns", 0)) > 0:
		btc_atk_pct = 0.30

	# Бафф Силы Атаки команды от светового конуса «Беспечные деньки» (+20% на 1 ход)
	var carefree_days_atk_pct := 0.0
	if unit.has_meta("carefree_days_team_atk_turns") and int(unit.get_meta("carefree_days_team_atk_turns", 0)) > 0:
		carefree_days_atk_pct = float(unit.get_meta("carefree_days_team_atk_buff", 0.20))

	# Баффы Силы Атаки от Сангинии Ял (Навык Q, «Готовьтесь...», Эйдолон 4)
	var sanguinia_atk_pct := 0.0
	if unit.has_meta("sanguinia_q_atk_turns") and int(unit.get_meta("sanguinia_q_atk_turns", 0)) > 0:
		sanguinia_atk_pct += float(unit.get_meta("sanguinia_q_atk_buff", 0.40))
	if unit.has_meta("sanguinia_prep_atk_turns") and int(unit.get_meta("sanguinia_prep_atk_turns", 0)) > 0:
		sanguinia_atk_pct += float(unit.get_meta("sanguinia_prep_atk_buff", 0.60))
	if unit.has_meta("sanguinia_e4_atk_turns") and int(unit.get_meta("sanguinia_e4_atk_turns", 0)) > 0:
		sanguinia_atk_pct += float(unit.get_meta("sanguinia_e4_atk_buff", 0.40))

	var flow_of_blood_atk_pct := float(unit.get_meta("flow_of_blood_atk_pct", 0.0))

	var matvey_sg_memo_atk_pct := 0.0
	if unit is Memosprite and get_radiance_count() >= 2 and get_chosen_star_guide() == "matvey_sky_guardian":
		matvey_sg_memo_atk_pct = 0.45 if get_radiance_count() >= 3 else 0.30
	var jeff_caress_atk_pct := 0.0
	if int(unit.get_meta("jeff_caress_atk_turns", 0)) > 0:
		jeff_caress_atk_pct = 0.20 * float(clampi(int(unit.get_meta("jeff_caress_atk_stacks", 0)), 0, 2))

	var mus_ld_t3_pct := 0.0
	if unit.id == "musienko_light_devourer":
		mus_ld_t3_pct = float(unit.get_meta("musienko_ld_trace3_atk_pct", 0.0))
	var danil_ld_e2_flat := 0.0
	if unit.id == "danil_light_devourer":
		danil_ld_e2_flat = float(unit.get_meta("danil_ld_e2_atk_flat", 0.0))
	var marco_atk_pen := 0.0
	if int(unit.get_meta("marco_atk_down_turns", 0)) > 0:
		marco_atk_pen = -float(unit.get_meta("marco_atk_down_pct", 0.15))

	var eff_atk: float = s.atk * (1.0 + standard_pct + q_pct + faction_pct + lc_pct_val + lost_edge_bonus + detroit_dynamic_atk_pct + relic_atk_pct_val + milena_overtone_pct + lenskaya_t3_pct + joan_gold_pct + stage_partner_pct + blazing_sun_pct + valramors_debuff_pct + isaac_trace2_pct + shoji_swan_atk_pct + save_world_plan_atk_pct + lenskaya_am_self_atk_pct + velz_t3_pct + btc_atk_pct + carefree_days_atk_pct + sanguinia_atk_pct + flow_of_blood_atk_pct + matvey_sg_memo_atk_pct + jeff_caress_atk_pct + mus_ld_t3_pct + marco_atk_pen) + standard_flat + q_flat + vika_flat + milena_flat_atk + keloist_flat_atk_buff_val + relic_flat_atk + dasha_e1_flat + lenskaya_am_team_flat + danil_ld_e2_flat
	return eff_atk

func get_sanguinia_unit() -> CombatUnit:
	for a in allies:
		if a != null and a.is_alive() and a.id == SanguiniaAbilities.ID:
			return a
	return null

func check_sanguinia_pending_forced_skill() -> void:
	var sanguinia := get_sanguinia_unit()
	if sanguinia == null or not sanguinia.is_alive():
		return
	if not sanguinia.has_meta("sanguinia_pending_forced_skill_unit"):
		return
	var target_ally: CombatUnit = sanguinia.get_meta("sanguinia_pending_forced_skill_unit") as CombatUnit
	if target_ally != null and SanguiniaAbilities.can_unit_execute_skill_e(target_ally, self):
		SanguiniaAbilities.execute_forced_skill_e(target_ally, self)

func get_naama_unit() -> CombatUnit:
	for a in allies:
		if a.id == "naama":
			return a
	return null

func get_lenskaya_unit() -> CombatUnit:
	for a in allies:
		if a.id == "lenskaya":
			return a
	return null
	
func get_keloist_unit() -> CombatUnit:
	for a in allies:
		if a.id == "keloist":
			return a
	return null

# === ДОБАВИТЬ В САМЫЙ НИЗ BATTLE_MANAGER.GD ===

# Переменные для хранения слепка состояния изолированного врага
var _isolation_snapshot_meta: Dictionary = {}
var _isolation_snapshot_statuses: Dictionary = {}
var _isolated_unit_ref: CombatUnit = null

# Метод сохранения слепка состояния
func capture_isolation_snapshot() -> void:
	_isolation_snapshot_meta.clear()
	_isolation_snapshot_statuses.clear()
	_isolated_unit_ref = null
	
	for enemy in enemies:
		if enemy.is_alive() and enemy.has_meta("rimes_isolation_source"):
			_isolated_unit_ref = enemy
			break
			
	if _isolated_unit_ref == null:
		return
		
	# Кэшируем метаданные, кроме системных меток изоляции
	for meta_name in _isolated_unit_ref.get_meta_list():
		if meta_name != "rimes_isolation_source" and meta_name != "rimes_isolation_start_hp":
			_isolation_snapshot_meta[meta_name] = _isolated_unit_ref.get_meta(meta_name)
			
	# Динамически кэшируем все скриптовые свойства класса StatusEffects
	var st = _isolated_unit_ref.statuses
	if st and st.get_script():
		for prop in st.get_script().get_script_property_list():
			var p_name: String = String(prop.get("name", ""))
			if p_name != "" and int(prop.get("usage", 0)) & PROPERTY_USAGE_SCRIPT_VARIABLE:
				_isolation_snapshot_statuses[p_name] = st.get(p_name)

# Метод восстановления состояния из слепка
func restore_isolation_snapshot() -> void:
	if _isolated_unit_ref == null or not _isolated_unit_ref.is_alive():
		return
		
	# Стираем дебаффы/баффы, наложенные за это действие
	var current_meta := _isolated_unit_ref.get_meta_list()
	for meta_name in current_meta:
		if meta_name != "rimes_isolation_source" and meta_name != "rimes_isolation_start_hp":
			_isolated_unit_ref.remove_meta(meta_name)
			
	# Восстанавливаем оригинальные метаданные
	for meta_name in _isolation_snapshot_meta:
		_isolated_unit_ref.set_meta(meta_name, _isolation_snapshot_meta[meta_name])
		
	# Восстанавливаем оригинальные статусы
	var st = _isolated_unit_ref.statuses
	if st:
		for p_name in _isolation_snapshot_statuses:
			st.set(p_name, _isolation_snapshot_statuses[p_name])
			
	unit_updated.emit(_isolated_unit_ref)
	
	# Очищаем временную память
	_isolation_snapshot_meta.clear()
	_isolation_snapshot_statuses.clear()
	_isolated_unit_ref = null

# Получение ссылки на Раймса
func get_rimes_unit() -> CombatUnit:
	for a in allies:
		if a.id == "rimes":
			return a
	return null

func get_isaac_unit() -> CombatUnit:
	for a in allies:
		if a.id == "isaac":
			return a
	return null
	
func get_musienko_unit() -> CombatUnit:
	for a in allies:
		if a.id == "musienko":
			return a
	return null
	
func get_joan_unit() -> CombatUnit:
	for a in allies:
		if a.id == "joan":
			return a
	return null
	
func get_jeff_unit() -> CombatUnit:
	for a in allies:
		if a.id == "jeff":
			return a
	return null
	
func get_valramors_unit() -> CombatUnit:
	for a in allies:
		if a.id == "valramors":
			return a
	return null
	
# Фильтрация валидных целей для вражеского ИИ с учетом Изоляции
# === ПОЛНОСТЬЮ ЗАМЕНИТЕ ЭТОТ МЕТОД В BATTLE_MANAGER.GD ===
func get_valid_targets_for_enemy(enemy: CombatUnit) -> Array[CombatUnit]:
	var valid: Array[CombatUnit] = []
	
	# Если это дуэль 1 на 1 (единственный враг), то все союзники затянуты в Изоляцию. Враг видит и атакует всех союзников нормально!
	if is_rimes_duel_active():
		for ally in allies:
			if ally.is_alive():
				if ally.has_meta("untargetable") and ally.get_meta("untargetable"):
					continue
				valid.append(ally)
		return valid
		
	# Иначе (если врагов несколько), изолированный враг видит только Раймса
	if enemy.has_meta("rimes_isolation_source"):
		var rimes_ref: CombatUnit = enemy.get_meta("rimes_isolation_source")
		if rimes_ref.is_alive():
			valid.append(rimes_ref)
		return valid
		
	# И не-изолированные враги не видят изолированного Раймса
	for ally in allies:
		if ally.is_alive():
			if ally.has_meta("untargetable") and ally.get_meta("untargetable"):
				continue
			if ally.id == "rimes" and ally.has_meta("rimes_isolation_target"):
				continue
			valid.append(ally)

	for m in memosprites:
		if m != null and m.is_alive() and m.is_active and m.is_targetable:
			if m.has_meta("untargetable") and m.get_meta("untargetable"):
				continue
			valid.append(m)

	return valid
	
# === ДОБАВЬТЕ ЭТОТ МЕТОД В САМЫЙ НИЗ BATTLE_MANAGER.GD ===
func is_rimes_duel_active() -> bool:
	var rimes_ref: CombatUnit = get_rimes_unit()
	if rimes_ref and rimes_ref.is_alive() and rimes_ref.has_meta("rimes_isolation_target"):
		if get_living_enemies().size() == 1:
			return true
	return false

# === ДОБАВИТЬ В САМЫЙ НИЗ BATTLE_MANAGER.GD ===
func recalculate_unit_max_hp(unit: CombatUnit) -> void:
	var base_hp: float = float(unit.get_meta("base_hp_original", unit.stats.max_hp))
	var total_hp_pct := 0.0
	
	# 1. Процентные прибавки ХП от реликвий
	if unit.has_meta("relic_hp_pct"):
		total_hp_pct += float(unit.get_meta("relic_hp_pct", 0.0))
		
	# 2. Процент синергии Рассвета Хаоса (+15%)
	if unit.has_meta("faction_chaos_hp_pct"):
		total_hp_pct += float(unit.get_meta("faction_chaos_hp_pct", 0.0))
		
	# 3. Процент Следа 3 Мусиенко (+10% за каждого напарника из Рассвета Хаоса)
	if unit.has_meta("musienko_trace3_hp_pct"):
		total_hp_pct += float(unit.get_meta("musienko_trace3_hp_pct", 0.0))
		
	# 4. Процент конуса «Сгоревшая страница» (+15%)
	if unit.has_meta("burned_page_hp_pct"):
		total_hp_pct += float(unit.get_meta("burned_page_hp_pct", 0.0))
		
	var old_max := unit.stats.max_hp
	unit.stats.max_hp = base_hp * (1.0 + total_hp_pct)
	if unit.stats.hp > unit.stats.max_hp:
		unit.stats.hp = unit.stats.max_hp
	elif unit.stats.max_hp > old_max:
		unit.stats.hp = minf(unit.stats.max_hp, unit.stats.hp + (unit.stats.max_hp - old_max))
	unit_updated.emit(unit)

# === ДОБАВИТЬ ЭТОТ МЕТОД В САМЫЙ НИЗ BATTLE_MANAGER.GD ===
func trigger_dungeon_slums_hp_change(unit: CombatUnit) -> void:
	if unit == null or not unit.is_ally or not unit.is_alive():
		return
	var stacks: int = int(unit.get_meta("dungeon_slums_stacks", 0))
	if stacks < 2:
		stacks += 1
		unit.set_meta("dungeon_slums_stacks", stacks)
		unit.stats.crit_rate += 0.15
	unit.set_meta("dungeon_slums_turns", 2)
	unit.set_meta("dungeon_slums_skip_tick", true)
	log_message("🏚 Аномалия «Принятие Греха»: %s меняет ХП! Крит. шанс +%d%%, Урон +%d%% (%d/2 стака на 2 хода)." % [unit.display_name, stacks * 15, stacks * 30, stacks])

func on_owner_consumed_ally_hp(owner_unit: CombatUnit, target_unit: CombatUnit, consumed: float) -> void:
	if owner_unit == null or target_unit == null or consumed <= 0.0:
		return
	if owner_unit.get_meta("light_cone_id", "") == "thus_fell_past_me":
		var heal_back: float = consumed * 0.20
		heal_unit(target_unit, heal_back)
		target_unit.set_meta("past_me_binary_dmg_turns", 2)
		target_unit.set_meta("past_me_binary_dmg_skip_tick", true)
		log_message("🔥 Конус «И так пала прошлая \"Я\"»: %s восстанавливает %s %d ХП (20%% расхода) и повышает Бинарный урон на +35%% (2 х.)." % [owner_unit.display_name, target_unit.display_name, int(heal_back)])
		unit_updated.emit(target_unit)

func trigger_accepted_sin_hp_loss(unit: CombatUnit, hp_loss: float = 0.0) -> void:
	if unit == null:
		return
	if unit.is_ally and current_unit and current_unit.is_ally:
		notify_joan_spirit_last_wish("ally_self_harm")
	if battle_mode == "dungeon_slums_apt" and unit.is_ally:
		trigger_dungeon_slums_hp_change(unit)
	if unit.is_ally and hp_loss > 0.0:
		var r_asc := get_rimes_ascension_unit()
		if r_asc and r_asc.is_alive():
			RimesAscensionAbilities.on_ally_hp_lost(r_asc, unit, hp_loss, self)
		# Конус «Написано на Godot!»: +5 энергии при уменьшении ХП (1 раз за ход владельца)
		if unit.get_meta("light_cone_id", "") == "written_on_godot" and not bool(unit.get_meta("written_on_godot_used_this_turn", false)):
			unit.set_meta("written_on_godot_used_this_turn", true)
			gain_energy_with_err(unit, 5.0)
			log_message("💻 Конус «Написано на Godot!»: %s теряет ХП и восстанавливает 5 ед. энергии (1/1 за ход)." % unit.display_name)
		# Конус «И так пала прошлая "Я"»: при ХП < 2% макс. ХП — хил 40% макс. ХП и +15 энергии (1 раз в 3 хода)
		if unit.is_alive() and unit.get_meta("light_cone_id", "") == "thus_fell_past_me" and unit.stats.max_hp > 0.0 and unit.stats.hp < unit.stats.max_hp * 0.02:
			if int(unit.get_meta("past_me_emergency_cd", 0)) <= 0:
				unit.set_meta("past_me_emergency_cd", 3)
				var emerg_heal: float = unit.stats.max_hp * 0.40
				heal_unit(unit, emerg_heal)
				gain_energy_with_err(unit, 15.0)
				log_message("🔥 Конус «И так пала прошлая \"Я\"»: ХП %s ниже 2%%! Восстановлено 40%% макс. ХП (%d) и 15 ед. энергии (КД: 3 хода)." % [unit.display_name, int(emerg_heal)])
		# Конус «Мир, в котором ты счастлива»: если союзник теряет > 80% макс. ХП за раз
		if unit.stats.max_hp > 0.0 and hp_loss > unit.stats.max_hp * 0.80:
			for ally in allies:
				if ally != null and ally.is_alive() and ally.get_meta("light_cone_id", "") == "world_where_happy":
					ally.set_meta("sql_injection_turns", 1)
					ally.set_meta("sql_injection_skip_tick", true)
					ally.gain_energy(20.0)
					log_message("💻 Конус «Мир, в котором ты счастлива»: %s потерял >80%% макс. ХП! %s получает «SQL-инъекцию» на 1 ход и фикс. +20 энергии!" % [unit.display_name, ally.display_name])
					unit_updated.emit(ally)
	if unit.is_alive() and unit.has_meta("set_accepted_sin_4"):
		var s_stacks: int = int(unit.get_meta("relic_sin_stacks", 0))
		if s_stacks < 6:
			var new_s_stacks: int = s_stacks + 1
			unit.set_meta("relic_sin_stacks", new_s_stacks)
			
			# Начисляем крит. шанс напрямую
			unit.stats.crit_rate += 0.05
			log_message("🩸 Сет Принявшего грех: %s получил +5%% КШ (%d/6)." % [unit.display_name, new_s_stacks])
		else:
			log_message("🩸 Сет Принявшего грех: Бафф крит. шанса на %s обновлен на максимуме (6/6)." % unit.display_name)
			
		# ИСПРАВЛЕНО: Обновление ходов и skip_tick вынесено сюда, чтобы они продлевались и на 6 стаках!
		unit.set_meta("relic_sin_turns", 1)
		unit.set_meta("relic_sin_skip_tick", true)

	# Конус «И вновь я один»:
	# Если во время своего хода владелец или его дух памяти теряют HP -> «Искупление» на 2 хода
	var lc_owner_alone: CombatUnit = null
	if unit.get_meta("light_cone_id", "") == "alone_again":
		lc_owner_alone = unit
	elif unit is Memosprite and (unit as Memosprite).owner != null and (unit as Memosprite).owner.get_meta("light_cone_id", "") == "alone_again":
		lc_owner_alone = (unit as Memosprite).owner
	elif unit.has_meta("owner_unit"):
		var o_al: CombatUnit = unit.get_meta("owner_unit")
		if o_al != null and o_al.get_meta("light_cone_id", "") == "alone_again":
			lc_owner_alone = o_al

	if lc_owner_alone != null:
		var is_own_turn: bool = (current_unit == lc_owner_alone)
		if not is_own_turn and current_unit is Memosprite and (current_unit as Memosprite).owner == lc_owner_alone:
			is_own_turn = true
		if not is_own_turn and "memosprites" in self:
			for m in memosprites:
				if m is Memosprite and m == current_unit and m.owner == lc_owner_alone:
					is_own_turn = true
					break
		if is_own_turn:
			lc_owner_alone.set_meta("redemption_turns", 2)
			lc_owner_alone.set_meta("redemption_skip_tick", true)
			log_message("🕊️ Конус «И вновь я один»: %s получил статус «Искупление» на 2 хода (игнорирование 30%% защиты)!" % lc_owner_alone.display_name)
			unit_updated.emit(lc_owner_alone)

# Полный динамический расчет боевой защиты без мутации базовых характеристик
func get_effective_def_complete(unit: CombatUnit) -> float:
	if unit == null:
		return 0.0
	var s := unit.stats
	var base_def: float = float(unit.get_meta("base_def_original", s.def))
	var relic_def_pct_val: float = float(unit.get_meta("relic_def_pct", 0.0))
	
	# Учет прибавок Маски Силуэта
	if unit.has_meta("silhouette_mask_def_buff"): # ИСПРАВЛЕНО
		relic_def_pct_val += float(unit.get_meta("silhouette_mask_def_buff", 0.0))
	if unit.has_meta("silhouette_mask_def_buff_permanent"): # ИСПРАВЛЕНО
		relic_def_pct_val += float(unit.get_meta("silhouette_mask_def_buff_permanent", 0.0))
		
	# Учет баффов защиты (например, таланта Данилла и Следа 3)
	var def_buff_pct: float = 0.0
	if unit.has_meta("danill_talent_stacks"):
		def_buff_pct += 0.10 * float(unit.get_meta("danill_talent_stacks", 0))
	if unit.has_meta("danill_trace3_def_buff") and bool(unit.get_meta("danill_trace3_def_buff")):
		def_buff_pct += 0.30
	if unit.has_meta("light_scatters_def_turns") and int(unit.get_meta("light_scatters_def_turns", 0)) > 0:
		def_buff_pct += float(unit.get_meta("light_scatters_def_val", 0.40))
		
	return base_def * (1.0 + relic_def_pct_val + def_buff_pct)

func check_joan_talent_trigger() -> void:
	var joan: CombatUnit = null
	for ally in allies:
		if ally.is_alive() and ally.id == "joan":
			joan = ally
			break
	if joan == null:
		return
		
	var living_enemies := get_living_enemies()
	if living_enemies.is_empty() or action_hit_enemies.is_empty():
		return
		
	# Проверяем, задела ли атака всех живых противников на арене
	var all_hit := true
	for enemy in living_enemies:
		if not enemy in action_hit_enemies:
			all_hit = false
			break
			
	if all_hit:
		# Находим противника с самым большим макс. ХП
		var strongest_enemy: CombatUnit = null
		for enemy in living_enemies:
			if strongest_enemy == null or enemy.stats.max_hp > strongest_enemy.stats.max_hp:
				strongest_enemy = enemy
				
		if strongest_enemy:
			action_hit_enemies.clear()
			JoanAbilities.trigger_talent_fua(joan, strongest_enemy, self, false)
			return
			
	action_hit_enemies.clear()

# Возвращает категорию текущей атаки согласно классификации
func get_action_type(unit: CombatUnit, action_key: String, tag_override: String = "") -> String:
	if tag_override == "BinaryGroup":
		return "group"
	if tag_override == "Бонус-атака" or tag_override == "FollowUp":
		match unit.id:
			"dasha", "danill", "musienko": return "group"
			"lenskaya":
				# Различаем бонус-атаки Награды (одиночная) и Следа 2 (взрывная)
				if has_meta("lenskaya_fua_is_bounty"):
					return "single"
				return "blast"
			"joan": return "single"
		return "single"
		
	if tag_override == "debtor_proc" or tag_override == "copied_e6":
		return "group" if unit.id == "dotseva" else "single"
		
	if unit is Memosprite:
		match unit.id:
			"antimatter_paws":
				if unit.charge_comp != null and unit.charge_comp.current_charge >= 4.0:
					return "group"
				return "bounce"
			"ego", "ego_sprite":
				return "blast"
			"moon_maiden":
				return "group"
			"kiki_memosprite", "kiki":
				return "blast"
			"katarina_sky_guardian_memosprite", "katarina_sky_guardian":
				var owner_u: CombatUnit = unit.owner if (unit is Memosprite and (unit as Memosprite).owner != null) else (unit.get_meta("owner_unit") if unit.has_meta("owner_unit") else null)
				return "group" if (owner_u != null and owner_u.eidolon >= 6) else "blast"
		return "group"
		
	match unit.id:
		"marina":
			match action_key:
				"basic": return "single"
				"skill_q": return "group"
				"skill_e": return "group"
				"ultimate": return "group"
		"sara":
			match action_key:
				"basic": return "single"
				"skill_q", "skill_e", "ultimate": return "heal"
		"arseniy":
			match action_key:
				"basic":
					if ArseniyAbilities.is_new_development(unit):
						return "debuff"
					return "single"
				"skill_q":
					if ArseniyAbilities.is_new_development(unit):
						return "support"
					return "blast"
				"skill_e": return "self_buff"
				"ultimate": return "single"
		"pusenkov":
			match action_key:
				"basic": return "single"
				"skill_q": return "debuff"
				"skill_e": return "single"
				"ultimate": return "debuff"
		"kaori":
			match action_key:
				"basic": return "single"
				"skill_q": return "self_buff"
				"skill_e": return "single"
				"ultimate": return "single"
		"shoji":
			match action_key:
				"basic": return "single"
				"skill_q", "skill_e": return "blast"
				"ultimate": return "group"
		"dasha":
			match action_key:
				"basic":
					if unit.get_meta("circle_dance", false):
						return "blast"
					return "single"
				"skill_q": return "blast"
				"skill_e", "ultimate": return "self_buff"
		"danill":
			match action_key:
				"basic": return "single"
				"skill_q", "skill_e", "ultimate": return "shield"
		"vika":
			match action_key:
				"basic": return "single"
				"skill_q", "ultimate": return "blast"
				"skill_e": return "self_buff"
		"dotseva":
			match action_key:
				"basic":
					var in_fog := int(unit.get_meta("dotseva_fog_turns", 0)) > 0
					return "group" if in_fog else "single"
				"skill_q":
					var in_fog := int(unit.get_meta("dotseva_fog_turns", 0)) > 0
					return "group" if in_fog else "blast"
				"skill_e":
					var in_fog := int(unit.get_meta("dotseva_fog_turns", 0)) > 0
					return "debuff" if in_fog else "group"
				"ultimate": return "self_buff"
		"milena":
			match action_key:
				"basic": return "debuff"
				"skill_q", "skill_e", "ultimate": return "support"
		"naama":
			match action_key:
				"basic": return "single"
				"skill_q": return "blast"
				"skill_e": return "debuff"
				"ultimate": return "group"
		"lenskaya":
			match action_key:
				"basic":
					var in_stinger := int(unit.get_meta("lenskaya_stinger_turns", 0)) > 0
					return "blast" if in_stinger else "single"
				"skill_q":
					var in_stinger := int(unit.get_meta("lenskaya_stinger_turns", 0)) > 0
					return "debuff" if in_stinger else "group"
				"skill_e": return "blast"
				"ultimate": return "group"
		"rimes":
			match action_key:
				"basic", "skill_q", "ultimate": return "single"
				"skill_e": return "self_buff"
		"isaac":
			match action_key:
				"basic": return "single"
				"skill_q":
					var stacks := int(unit.get_meta("isaac_theory_stacks", 0))
					return "support" if stacks >= 8 else "group"
				"skill_e": return "blast"
				"ultimate": return "support"
		"keloist":
			match action_key:
				"basic": return "single"
				"skill_q": return "group"
				"skill_e": return "support"
				"ultimate": return "group"
		"musienko":
			match action_key:
				"basic":
					var in_anni := unit.has_meta("musienko_annihilation_active")
					return "blast" if in_anni else "single"
				"skill_q", "ultimate": return "single" if action_key == "skill_q" else "blast"
				"skill_e": return "self_buff"
		"joan":
			match action_key:
				"basic", "skill_q", "ultimate": return "single"
				"skill_e": return "debuff"
		"jeff":
			match action_key:
				"basic": return "single"
				"skill_q": return "heal"
				"skill_e": return "debuff"
				"ultimate": return "heal"
		"valramors":
			match action_key:
				"basic": return "single"
				"skill_q":
					var e6_active := unit.eidolon >= 6
					return "group" if e6_active else "single"
				"skill_e": return "support"
				"ultimate": return "blast"
		"joan_spirit":
			match action_key:
				"basic":
					var in_spirit: bool = bool(unit.get_meta("joan_spirit_form", false))
					if in_spirit and bool(unit.get_meta("joan_spirit_enhanced_basic_selected", false)):
						return "blast"
					return "single"
				"skill_q", "skill_e": 
					return "group"
				"ultimate":
					var in_spirit: bool = bool(unit.get_meta("joan_spirit_form", false))
					return "group" if in_spirit else "self_buff"
		"isaac_admin":
			match action_key:
				"basic":
					var in_hacked := int(unit.get_meta("isaac_hacked_turns", 0)) > 0
					return "blast" if in_hacked else "single"
				"skill_q": 
					return "blast" # И обычный, и Улучшенный Навык Q бьют сплэшом (Взрывная)
				"skill_e": 
					return "bounce" # Отскоки по случайным врагам
				"ultimate": 
					return "self_buff" # Переход во Взлом (Усиление)
		"sara_admin":
			match action_key:
				"basic": 
					return "single"
				"skill_q": 
					return "support" # Активирует зону (Поддержка)
				"skill_e": 
					return "group" # Наносит Бинарный урон всем (Групповая)
				"ultimate": 
					return "support" # Запускает Навыки Е команды (Поддержка)
		"arseniy_admin":
			match action_key:
				"basic", "skill_q": return "single"
				"skill_e": return "group"
				"ultimate": return "blast"
		"dasha_admin":
			match action_key:
				"basic": return "single"
				"skill_q": return "heal"
				"skill_e": return "group"
				"ultimate": return "support"
		"sara_harbinger":
			match action_key:
				"basic": return "single"
				"enhanced_basic": return "blast"
				"skill_q": return "group"
				"skill_e": return "bounce"
				"ultimate": return "group"
		"satomi":
			match action_key:
				"basic": return "single"
				"enhanced_basic": return "blast"
				"skill_q": return "group"
				"skill_e": return "group"
				"ultimate": return "self_buff"
		"jeff_light_devourer":
			match action_key:
				"basic": return "single"
				"enhanced_basic": return "blast"
				"skill_q": return "ally"
				"skill_e": return "support"
				"ultimate": return "group"
		"musienko_light_devourer":
			match action_key:
				"basic": return "single"
				"enhanced_basic": return "blast"
				"skill_q": return "group"
				"skill_e": return "blast"
				"ultimate": return "self_buff"
		"dotseva_sky_guardian":
			match action_key:
				"basic": return "single"
				"skill_q": return "support"
				"skill_e": return "self_buff"
				"ultimate": return "support"
		"naama_light_devourer":
			match action_key:
				"basic": return "single"
				"skill_q": return "self_buff"
				"skill_e": return "group"
				"ultimate": return "support"
		"danil_light_devourer":
			match action_key:
				"basic": return "single"
				"skill_q": return "single"
				"skill_e": return "ally"
				"ultimate": return "group"
		"sicir":
			match action_key:
				"basic": return "single"
				"enhanced_basic": return "blast"
				"skill_q": return "single"
				"skill_e": return "support"
				"ultimate": return "single"
		"mikhail":
			match action_key:
				"basic": return "single"
				"skill_q": return "blast"
				"skill_e": return "single"
				"ultimate": return "group"
		"rimes_ascension":
			match action_key:
				"basic": return "single"
				"skill_q": return "group"
				"skill_e": return "support"
				"ultimate": return "group"
		"shoji_swan":
			match action_key:
				"basic": return "single"
				"skill_q":
					var stance := get_shoji_swan_stance()
					return "group" if stance != "virus" else "blast"
				"skill_e": return "group"
				"ultimate": return "blast"
		"katarina":
			match action_key:
				"basic", "skill_q": return "single"
				"skill_e": return "self_buff"
				"ultimate": return "group" if unit.eidolon >= 2 else "blast"
		"lenskaya_sky_guardian":
			match action_key:
				"basic", "skill_e": return "single"
				"skill_q": return "debuff"
				"ultimate": return "self_buff"
		"dotseva_crimson_tears":
			match action_key:
				"basic": return "single"
				"skill_q":
					var zone_active: bool = bool(unit.get_meta("doceva_tears_zone_active", false))
					return "blast" if zone_active else "group"
				"skill_e", "ultimate": return "support"
		"velzebul":
			match action_key:
				"basic": return "single"
				"skill_q": return "group"
				"skill_e": return "blast" if bool(unit.get_meta("velzebul_e_enhanced", false)) else "single"
				"ultimate": return "group"
		"kaori_sky_guardian":
			match action_key:
				"basic", "skill_q": return "single"
				"skill_e": return "self_buff"
				"ultimate": return "group"
		"pusenkov_sky_guardian":
			match action_key:
				"basic", "skill_q", "ultimate": return "single"
				"skill_e": return "self_buff"
		"dyad":
			match action_key:
				"basic": return "single"
				"skill_q": return "heal"
				"skill_e": return "self_buff"
				"ultimate": return "single"
	return "single"

func check_nihility_allies_e2() -> bool:
	var count := 0
	for ally in allies:
		if ally.is_alive() and ally.path == CombatConstants.Path.NIHILITY:
			count += 1
	return count >= 2

# Полный расчет Quantum RES PEN / ALL RES PEN с учетом Е2 Валраморса
func get_valramors_res_pen(attacker: CombatUnit) -> float:
	var valramors := get_valramors_unit()
	if valramors == null or not valramors.is_alive():
		return 0.0
		
	# Считаем количество живых Quantum-союзников в отряде
	var q_count := 0
	for ally in allies:
		if ally.is_alive() and ally.element == CombatConstants.Element.QUANTUM:
			q_count += 1
			
	if valramors.eidolon >= 2:
		# Е2: ALL RES PEN для всей пати от любого количества Квантовых
		if q_count >= 2:
			return 0.30
		elif q_count >= 1:
			return 0.20
	else:
		# Стандарт: Quantum RES PEN только для Квантовых атак
		if attacker.element == CombatConstants.Element.QUANTUM:
			if q_count >= 4:
				return 0.30
			elif q_count >= 3:
				return 0.20
			elif q_count >= 2:
				return 0.10
	return 0.0

# Возвращает true, если на цель наложен активный срез защиты из указанного источника
func has_def_reduction_source(target: CombatUnit, source_name: String) -> bool:
	if target.has_meta("def_reductions"):
		var reductions: Dictionary = target.get_meta("def_reductions")
		if reductions.has(source_name):
			var data: Dictionary = reductions[source_name]
			if int(data.get("turns", 0)) > 0:
				return true
	return false

func get_battlefield_allies_order() -> Array[CombatUnit]:
	var order: Array[CombatUnit] = []
	for ally in allies:
		order.append(ally)
		for sprite in memosprites:
			if sprite != null and sprite.is_alive() and sprite.owner == ally:
				order.append(sprite)
	for sprite in memosprites:
		if sprite != null and sprite.is_alive() and not sprite in order:
			order.append(sprite)
	return order

func get_adjacent_allies(target: CombatUnit) -> Array[CombatUnit]:
	var adjacent: Array[CombatUnit] = []
	if target == null:
		return adjacent
	var bf_allies := get_battlefield_allies_order()
	var idx: int = bf_allies.find(target)
	if idx >= 0:
		for i in range(idx - 1, -1, -1):
			if bf_allies[i].is_alive():
				adjacent.append(bf_allies[i])
				break
		for i in range(idx + 1, bf_allies.size()):
			if bf_allies[i].is_alive():
				adjacent.append(bf_allies[i])
				break
		return adjacent
	var enemy_idx: int = enemies.find(target)
	if enemy_idx >= 0:
		for i in range(enemy_idx - 1, -1, -1):
			if enemies[i].is_alive():
				adjacent.append(enemies[i])
				break
		for i in range(enemy_idx + 1, enemies.size()):
			if enemies[i].is_alive():
				adjacent.append(enemies[i])
				break
	return adjacent

func get_joan_spirit_unit() -> CombatUnit:
	for a in allies:
		if a.id == "joan_spirit":
			return a
	return null

# Единый контроллер начисления стаков Последнего желания (строго 1 стак за 1 ход)
func notify_joan_spirit_last_wish(trigger_type: String) -> void:
	var js: CombatUnit = get_joan_spirit_unit()
	if js == null or not js.is_alive():
		return
		
	# Если за этот ход Жоан уже получил стак — блокируем любые повторные начисления
	if bool(get_meta("joan_wish_granted_this_turn", false)):
		return
		
	if trigger_type == "enemy_attack":
		set_meta("joan_wish_granted_this_turn", true)
		JoanSpiritAbilities.add_last_wish(js, 1, self)
		log_message("🌟 Талант Жоана: +1 «Последнее желание» за атаку врага в его ход.")
	elif trigger_type == "ally_self_harm":
		set_meta("joan_wish_granted_this_turn", true)
		JoanSpiritAbilities.add_last_wish(js, 1, self)
		log_message("🌟 Талант Жоана: +1 «Последнее желание» за расход ХП союзником в свой ход.")

# След 2 Жоана: за каждые 4 атаки по единственному противнику Жоан восстанавливает 1 Последнее желание
func _check_joan_spirit_trace2_solo_hit(target: CombatUnit, attacker: CombatUnit, tag_override: String, was_target_alive: bool) -> void:
	var js: CombatUnit = get_joan_spirit_unit()
	if js == null or not js.is_alive():
		return
		
	var living_enemies := get_living_enemies()
	var is_solo_enemy: bool = false
	if living_enemies.size() == 1 and living_enemies[0] == target:
		is_solo_enemy = true
	elif living_enemies.is_empty() and was_target_alive:
		is_solo_enemy = true
		
	if not is_solo_enemy:
		set_meta("joan_trace2_solo_hits", 0)
		return
		
	# Защита от мультихитов внутри одной атаки
	var attack_key: String = "%d_%s_%s" % [current_attack_action_id, attacker.id if attacker else "ally", tag_override]
	if target.has_meta("joan_t2_last_attack_key") and String(target.get_meta("joan_t2_last_attack_key", "")) == attack_key:
		return
	target.set_meta("joan_t2_last_attack_key", attack_key)
	
	var hits: int = int(get_meta("joan_trace2_solo_hits", 0)) + 1
	if hits >= 4:
		set_meta("joan_trace2_solo_hits", 0)
		JoanSpiritAbilities.add_last_wish(js, 1, self)
		log_message("⚡ След 2 Жоана: 4 атаки по единственному противнику! Восстановлено 1 «Последнее желание» (%d/12)." % int(js.get_meta("joan_last_wish", 0)))
	else:
		set_meta("joan_trace2_solo_hits", hits)
		log_message("⚡ След 2 Жоана: Атака по единственному противнику от %s (%d/4 для +1 «Последнего желания»)." % [attacker.display_name, hits])

# === ЕДИНЫЙ ЦЕНТРАЛЬНЫЙ РЕЕСТР DoT-СТАТУСОВ ===

# Возвращает список всех активных периодических эффектов на юните
static func get_unit_active_dots(unit: CombatUnit) -> Array[String]:
	var dots: Array[String] = []
	if unit == null:
		return dots
		
	# 1. Периодический урон от пробития уязвимостей (Горение, Шок, Выветривание, Кровотечение)
	if unit.statuses.break_status != "":
		dots.append(unit.statuses.break_status)
		
	# 2. Подавление Марины (при наличии Е1 официально считается DoT)
	if unit.statuses.suppression_is_dot and unit.statuses.suppression_stacks > 0:
		dots.append("Подавление")
		
	# 3. Горение Сёдзи
	if unit.has_meta("shoji_burn_turns") and int(unit.get_meta("shoji_burn_turns", 0)) > 0:
		dots.append("Горение Сёдзи")
		
	# 4. Опьянение Наамы
	if unit.has_meta("naama_intox_stacks") and int(unit.get_meta("naama_intox_stacks", 0)) > 0:
		dots.append("Опьянение")
		
	# 5. Шок Джеффа («Бассы! Слушай!»)
	if unit.has_meta("jeff_bass_listen_turns") and int(unit.get_meta("jeff_bass_listen_turns", 0)) > 0:
		dots.append("Шок Джеффа")
		
	# 6. Сияние от конуса «Идеальный Метаморфоз»
	if unit.has_meta("radiance_status_turns") and int(unit.get_meta("radiance_status_turns", 0)) > 0:
		dots.append("Сияние")
		
	# 7. Кислотный мутаген Орто Мутанта (пассивный DoT для активации Следа 3 Жоана)
	if unit.has_meta("ortho_acid_dot_turns") and int(unit.get_meta("ortho_acid_dot_turns", 0)) > 0:
		dots.append("Кислотный мутаген")

	# 8. Горение Штаба («Лавовый отпор»)
	if unit.has_meta("hq_burn_turns") and int(unit.get_meta("hq_burn_turns", 0)) > 0:
		dots.append("Горение Штаба")

	# 9. Кровотечение от Взломанных Чистильщиков
	if unit.has_meta("hacked_bleed_stacks") and int(unit.get_meta("hacked_bleed_stacks", 0)) > 0:
		var b_st: int = int(unit.get_meta("hacked_bleed_stacks", 0))
		dots.append("Кровотечение [Взлом] x%d" % b_st)

	# 10. Отбросить прошлое Сары (Предвестница войны)
	if unit.has_meta("sara_cast_aside_past_turns") and int(unit.get_meta("sara_cast_aside_past_turns", 0)) > 0:
		dots.append("Отбросить прошлое")
		
	return dots

# Проверка: есть ли на цели хотя бы один активный DoT
func has_any_dot(unit: CombatUnit) -> bool:
	return not get_unit_active_dots(unit).is_empty()

# Количество активных DoT на цели
func get_active_dots_count(unit: CombatUnit) -> int:
	return get_unit_active_dots(unit).size()

# Универсальный метод начисления стаков конуса «Ощути моё присутствие»
# Единый автоматический анализатор дебаффов для конуса «Ощути моё присутствие»
func evaluate_feel_my_presence(attacker: CombatUnit) -> void:
	if attacker == null or not attacker.is_alive():
		return
	if attacker.get_meta("light_cone_id", "") != "feel_my_presence":
		return
	if bool(attacker.get_meta("feel_presence_completed", false)):
		return # 3 стака уже получены на весь бой
		
	var living := get_living_enemies()
	var applied_def := false
	var applied_spd := false
	var applied_atk := false
	
	for enemy in living:
		# 1. КАТЕГОРИЯ: СНИЖЕНИЕ ЗАЩИТЫ (DEF)
		if enemy.has_meta("def_reductions"):
			var reds: Dictionary = enemy.get_meta("def_reductions")
			for src in reds:
				if int(reds[src].get("turns", 0)) > 0:
					applied_def = true
		if attacker.id == "naama":
			if enemy.has_meta("naama_kiss_turns") and int(enemy.get_meta("naama_kiss_turns", 0)) > 0:
				applied_def = true # След 2 Наамы снижает ЗАЩ на 15%
			if int(enemy.get_meta("naama_intox_stacks", 0)) >= 20:
				applied_def = true # 20 стаков Опьянения снижают ЗАЩ на 20%
				
		# 2. КАТЕГОРИЯ: СНИЖЕНИЕ СКОРОСТИ (SPD) — только реальный срез СКР, не задержка хода!
		if attacker.id == "valramors" and enemy.has_meta("valramors_talent_turns") and int(enemy.get_meta("valramors_talent_turns", 0)) > 0:
			applied_spd = true # Талант Валраморса режет СКР на -8%
		if attacker.id == "marina" and enemy.statuses.suppression_stacks > 0:
			applied_spd = true # Подавление Марины режет СКР на -8%/стак
		if attacker.id == "lenskaya" and enemy.has_meta("lenskaya_slow_turns") and int(enemy.get_meta("lenskaya_slow_turns", 0)) > 0:
			applied_spd = true # Замедление Ленской режет СКР на -20%
			
		# 3. КАТЕГОРИЯ: СНИЖЕНИЕ СИЛЫ АТАКИ (ATK) — только реальный срез СА, не бессилие урона!
		if attacker.id == "valramors" and enemy.has_meta("valramors_talent_turns") and int(enemy.get_meta("valramors_talent_turns", 0)) > 0:
			applied_atk = true # Талант Валраморса режет СА на -15%
		if enemy.statuses.atk_buff_percent < 0.0:
			applied_atk = true # Прямой отрицательный дебафф СА
			
	# Начисляем строго по 1 стаку за каждую подтвержденную категорию дебаффа
	if applied_def: _grant_feel_presence_stack(attacker, "def", "Защиты")
	if applied_spd: _grant_feel_presence_stack(attacker, "spd", "Скорости")
	if applied_atk: _grant_feel_presence_stack(attacker, "atk", "Силы атаки")

func _grant_feel_presence_stack(unit: CombatUnit, category_key: String, category_name: String) -> void:
	var meta_key := "feel_presence_" + category_key + "_credited"
	if not bool(unit.get_meta(meta_key, false)):
		unit.set_meta(meta_key, true)
		var cur: int = int(unit.get_meta("feel_presence_stacks", 0)) + 1
		unit.set_meta("feel_presence_stacks", cur)
		log_message("👁 Конус «Ощути моё присутствие»: %s получил стак «Истощения» за срез %s (%d/3)!" % [unit.display_name, category_name, cur])
		
		if cur >= 3:
			unit.set_meta("feel_presence_completed", true)
			unit.set_meta("feel_presence_dmg_bonus", 0.25)
			log_message("👁 МАКСИМУМ КОНУСА: Собрано 3 стака! Урон %s +25%%, Крит. шанс ВСЕХ союзников +20%% до конца боя!" % unit.display_name)
			for ally in allies:
				if ally.is_alive():
					ally.stats.crit_rate += 0.20
					ally.set_meta("feel_presence_team_crit", true)
					unit_updated.emit(ally)

func has_console_allies() -> bool:
	for ally in allies:
		if ally != null and ally.is_ally and not (ally is Memosprite):
			if FactionSystem.FACTIONS.has("console") and ally.id in FactionSystem.FACTIONS["console"].members:
				return true
	return false

# Единый центральный метод добавления Векторов Консоли (интегрирован со всеми талантами)
func add_console_vectors(amount: int) -> void:
	if not has_console_allies() or amount <= 0:
		return
	
	var shoji_u := get_shoji_swan_unit()
	var shoji_active: bool = (shoji_u != null and shoji_u.is_alive())
	
	var sara := get_sara_admin_unit()
	# Если талант Сары активен (фиксация на 100), всё, что выше — в буфер
	if sara and sara.is_alive() and sara_talent_active:
		sara_buffered_vectors += amount
		set_console_vectors(100) # Жесткая фиксация на 100
		log_message("🛡 Буфер Сары: +%d Векторов записано в буфер (всего в буфере: %d, пул зафиксирован на 100)." % [amount, sara_buffered_vectors])
		if candy_party_level == 4:
			CandyPartyManager.on_vectors_gained(self, amount)
		return
		
	var cur := get_console_vectors()
	var peak_val := cur + amount
	var new_val := peak_val
	
	# След 1 Даши: За каждые 10 полученных командой Векторов даёт 1 Цифровой след
	var dasha_adm := get_dasha_admin_unit()
	if dasha_adm and dasha_adm.is_alive():
		var acc: int = int(dasha_adm.get_meta("dasha_vector_acc", 0)) + amount
		if acc >= 10:
			var foot_gain := int(acc / 10)
			acc = acc % 10
			DashaAdminAbilities.add_digital_footprint(dasha_adm, foot_gain, self)
		dasha_adm.set_meta("dasha_vector_acc", acc)
		
	# Разблокировки способностей по пиковому значению (навсегда)
	if peak_val >= 20 and shoji_u and shoji_u.is_alive() and not bool(shoji_u.get_meta("shoji_swan_e_unlocked", false)):
		shoji_u.set_meta("shoji_swan_e_unlocked", true)
		log_message("🔓 [SYSTEM UNLOCKED]: Накоплено 20 Векторов! Навык Е Сёдзи разблокирован навсегда.")
		
	var sara_u := get_sara_admin_unit()
	if peak_val >= 30 and sara_u and sara_u.is_alive() and not bool(sara_u.get_meta("sara_admin_e_unlocked", false)):
		sara_u.set_meta("sara_admin_e_unlocked", true)
		log_message("🔓 [SYSTEM UNLOCKED]: Накоплено 30 Векторов! Навык Е Сары разблокирован.")

	var arseniy_u := get_arseniy_admin_unit()
	if peak_val >= 40 and arseniy_u and arseniy_u.is_alive() and not bool(arseniy_u.get_meta("arseniy_admin_e_unlocked", false)):
		arseniy_u.set_meta("arseniy_admin_e_unlocked", true)
		log_message("🔓 [SYSTEM UNLOCKED]: Накоплено 40 Векторов! Навык Е Арсения разблокирован.")

	var isaac_u := get_isaac_admin_unit()
	if peak_val >= 50 and isaac_u and isaac_u.is_alive() and not bool(isaac_u.get_meta("isaac_admin_e_unlocked", false)):
		isaac_u.set_meta("isaac_admin_e_unlocked", true)
		log_message("🔓 [ROOT ACCESS]: Накоплено 50 Векторов! Навык Е Айзека разблокирован.")

	var matvey_adm_u := MatveyAdminAbilities.get_matvey_admin_unit(self)
	if peak_val >= 50 and matvey_adm_u and matvey_adm_u.is_alive() and not bool(matvey_adm_u.get_meta("matvey_admin_e_unlocked", false)):
		matvey_adm_u.set_meta("matvey_admin_e_unlocked", true)
		log_message("🔓 [ADMIN ACCESS]: Накоплено 50 Векторов! Навык Е Матвея разблокирован навсегда.")

	var lenskaya_adm_u := LenskayaAdminAbilities.get_lenskaya_admin_unit(self)
	if peak_val >= 140 and lenskaya_adm_u and lenskaya_adm_u.is_alive() and not bool(lenskaya_adm_u.get_meta("lenskaya_admin_e_unlocked", false)):
		lenskaya_adm_u.set_meta("lenskaya_admin_e_unlocked", true)
		log_message("🔓 [ANTIVIRUS ROOT]: Накоплено 140 Векторов! Навык Е Ленской разблокирован навсегда.")

	var rimes_adm_u := RimesAdminAbilities.get_rimes_admin_unit(self)
	if peak_val >= 55 and rimes_adm_u and rimes_adm_u.is_alive() and not bool(rimes_adm_u.get_meta("rimes_admin_e_unlocked", false)):
		rimes_adm_u.set_meta("rimes_admin_e_unlocked", true)
		log_message("🔓 [BACKUP READY]: Накоплено 55 Векторов! Навык Е Раймса разблокирован навсегда.")

	if peak_val >= 80 and dasha_adm and dasha_adm.is_alive() and not bool(dasha_adm.get_meta("dasha_admin_e_unlocked", false)):
		dasha_adm.set_meta("dasha_admin_e_unlocked", true)
		log_message("🔓 [SYSTEM UNLOCKED]: Накоплено 80 Векторов! Навык Е Даши разблокирован навсегда.")

	# Энергия Айзека (Талант: Векторы = Энергия)
	if isaac_u and isaac_u.is_alive():
		gain_energy_with_err(isaac_u, float(amount))

	# ПРИОРИТЕТ 1: ТАЛАНТ СЁДЗИ (ПОРОГ 90)
	# В отряде с Сёдзи Лебединое озеро Векторы МОМЕНТАЛЬНО сбрасываются при достижении 90!
	# Талант Сары (100) НИКОГДА не срабатывает в отряде с живой Сёдзи.
	if shoji_active and new_val >= 90:
		while new_val >= 90:
			new_val -= 90
			for ally in allies:
				if ally.is_alive():
					ally.set_meta("shoji_swan_atk_turns", 2)
					ally.set_meta("shoji_swan_atk_skip_tick", true)
			log_message("🦢 ТАЛАНТ СЁДЗИ: Накоплено 90 Векторов! Счётчик сброшен до %d, все союзники получают +50%% СА на 2 хода!" % new_val)
		
		set_console_vectors(new_val)
		unit_updated.emit(shoji_u)
		action_order_changed.emit()
		if candy_party_level == 4:
			CandyPartyManager.on_vectors_gained(self, amount)
		return

	# ПРИОРИТЕТ 2: ТАЛАНТ САРЫ (ПОРОГ 100) — ТОЛЬКО ЕСЛИ СЁДЗИ НЕТ ИЛИ ОНА МЕРТВА
	if not shoji_active and sara and sara.is_alive() and sara_talent_cooldown == 0 and new_val >= 100:
		activate_sara_talent(new_val - 100)
		if candy_party_level == 4:
			CandyPartyManager.on_vectors_gained(self, amount)
		return

	set_console_vectors(new_val)
	log_message("⚡ [КОНСОЛЬ]: Пул Векторов: %d (+%d)." % [new_val, amount])
	if candy_party_level == 4:
		CandyPartyManager.on_vectors_gained(self, amount)
		
	# 4. Талант Айзека (>101 Вектор)
	if isaac_u and isaac_u.is_alive():
		while get_console_vectors() >= 101:
			var v_cur := get_console_vectors()
			set_console_vectors(v_cur - 101)
			if isaac_u and isaac_u.is_alive():
				isaac_u.set_meta("isaac_vectors", v_cur - 101)
			log_message("💥 ТАЛАНТ АДМИНИСТРАТОРА: 101 Вектор превышен! Мгновенная атака 400%% СА (-101 Вектор).")
			IsaacAdminAbilities.trigger_talent_overload_attack(isaac_u if isaac_u else allies[0], self)
		
	# 5. Талант Х.И.К.И. (>=120 Векторов -> немедленное действие и ДДоС-атака, приоритет выше Арсения 150!)
	MatveyAdminAbilities.check_hiki_vector_advance(self)

	# 6. Талант Арсения (>150 Векторов)
	var ars := get_arseniy_admin_unit()
	if ars and ars.is_alive():
		ArseniyAdminAbilities.check_overload_talent(ars, self)
		
	unit_updated.emit(null)
	
func get_isaac_admin_unit() -> CombatUnit:
	for a in allies:
		if a.id == "isaac_admin": return a
	return null
	
# Получение общего пула Векторов Консоли
func get_console_vectors() -> int:
	if not has_console_allies():
		return 0
	return int(get_meta("console_vectors", 0))

# Установка общего пула Векторов Консоли
func set_console_vectors(val: int) -> void:
	if not has_console_allies():
		set_meta("console_vectors", 0)
		for ally in allies:
			ally.set_meta("console_vectors", 0)
		return
	set_meta("console_vectors", val)
	# Синхронизируем значение для карточек союзников в UI
	for ally in allies:
		ally.set_meta("console_vectors", val)
		
	# ТАЛАНТ Х.И.К.И. (120+ Векторов) — приоритет ниже Айзека (101), но ВЫШЕ Арсения (150)!
	MatveyAdminAbilities.check_hiki_vector_advance(self)

	# ТАЛАНТ АРСЕНИЯ АДМИНА: Проверка перегрузки 150+ Векторов
	var ars := get_arseniy_admin_unit()
	if ars and ars.is_alive():
		ArseniyAdminAbilities.check_overload_talent(ars, self)
		
func get_sara_admin_unit() -> CombatUnit:
	for a in allies:
		if a.id == "sara_admin": return a
	return null

func get_arseniy_admin_unit() -> CombatUnit:
	for a in allies:
		if a.id == "arseniy_admin": return a
	return null
	
func get_dasha_admin_unit() -> CombatUnit:
	for a in allies:
		if a.id == "dasha_admin": return a
	return null

func get_shoji_swan_unit() -> CombatUnit:
	for a in allies:
		if a.id == "shoji_swan": return a
	return null

func get_katarina_unit() -> CombatUnit:
	for a in allies:
		if a.id == "katarina": return a
	return null

func get_dotseva_crimson_tears_unit() -> CombatUnit:
	for a in allies:
		if a.id == "dotseva_crimson_tears": return a
	return null

func get_shoji_swan_stance() -> String:
	var u := get_shoji_swan_unit()
	if u:
		return String(u.get_meta("shoji_swan_stance", "virus"))
	return "virus"

# Проверка и активация Таланта Арсения Админа (+5 Векторов при атаке ослабленной цели)
func check_arseniy_talent(target: CombatUnit, attacker: CombatUnit) -> void:
	if attacker == null or not attacker.is_alive() or not attacker.is_ally:
		return
	if target == null or not target.is_alive() or target.is_ally:
		return
		
	var has_ars_def_shred := false
	if target.has_meta("def_reductions"):
		var reds: Dictionary = target.get_meta("def_reductions")
		for src in reds:
			if "арсений" in src.to_lower() or "arseniy" in src.to_lower():
				has_ars_def_shred = true
				break
				
	if has_ars_def_shred:
		if not has_meta("arseniy_talent_credited_this_action"):
			set_meta("arseniy_talent_credited_this_action", true)
			var ars := get_arseniy_admin_unit()
			if ars and ars.is_alive():
				log_message("⚡ Талант Арсения Админа: Атака по ослабленной цели восстановила 5 Векторов!")
				add_console_vectors(3)

# Обертка для безопасного исполнения перегрузки Арсения на следующем кадре
func _execute_arseniy_overload(ars_unit: CombatUnit) -> void:
	current_attack_action_id += 1
	start_attack_action()
	ArseniyAdminAbilities.execute_overload_damage(ars_unit, self)
	finish_attack_action()

func activate_sara_talent(excess: int) -> void:
	var sara := get_sara_admin_unit()
	if not sara or not sara.is_alive(): return
	
	sara_talent_active = true
	sara_buffered_vectors = excess
	set_console_vectors(100) # Фиксируем на 100
	
	log_message("🛡 ТАЛАНТ САРЫ: Пул зафиксирован на 100! Записано в буфер: +%d Векторов. Продвижение действий союзников Консоли на 100%%!" % excess)
	for ally in allies:
		if ally.is_alive() and ally.id in FactionSystem.FACTIONS["console"].members:
			ally.advance_action(100.0)
	action_order_changed.emit()
	
func release_sara_buffer() -> void:
	sara_talent_active = false
	var vectors_to_add := sara_buffered_vectors
	sara_buffered_vectors = 0
	sara_talent_cooldown = 3
	var sara := get_sara_admin_unit()
	if sara and sara.is_alive():
		sara.set_meta("sara_talent_cooldown", 3)
	
	log_message("🛡 ТАЛАНТ САРЫ: Индекс действия сменился! Выгрузка буфера: +%d Векторов. Талант деактивирован на 3 хода." % vectors_to_add)
	
	var final_vectors: int = 100 + vectors_to_add
	set_console_vectors(final_vectors)
	
	var isaac := get_isaac_admin_unit()
	if isaac and isaac.is_alive():
		while get_console_vectors() >= 101:
			var v_cur := get_console_vectors()
			set_console_vectors(v_cur - 101)
			if isaac and isaac.is_alive():
				isaac.set_meta("isaac_vectors", v_cur - 101)
			log_message("💥 ТАЛАНТ АДМИНИСТРАТОРА: 101 Вектор превышен! Мгновенная атака 400%% СА (-101 Вектор).")
			IsaacAdminAbilities.trigger_talent_overload_attack(isaac, self)
			
	var ars := get_arseniy_admin_unit()
	if ars and ars.is_alive():
		ArseniyAdminAbilities.check_overload_talent(ars, self)

# --- СИСТЕМА АНТИМАТЕРИИ И РЕСУРС XAEROH ---
func get_xaeroh() -> int:
	return int(get_meta("antimatter_xaeroh", 0))

func set_xaeroh(val: int) -> void:
	var clamped_val: int = clampi(val, 0, 300)
	set_meta("antimatter_xaeroh", clamped_val)
	for ally in allies:
		ally.set_meta("antimatter_xaeroh", clamped_val)
	var mus_ld_sync := get_musienko_light_devourer_unit()
	if mus_ld_sync != null and mus_ld_sync.is_alive():
		MusienkoLightDevourerAbilities.sync_dynamic_auras(mus_ld_sync, self)
	xaeroh_changed.emit(clamped_val)

func add_xaeroh(amount: int) -> void:
	var cur := get_xaeroh()
	var new_val := clampi(cur + amount, 0, 300)
	var gained := new_val - cur
	set_xaeroh(new_val)
	if gained > 0:
		var lam := get_lenskaya_am_unit()
		if lam and lam.is_alive() and lam.eidolon >= 1:
			var adv_pct: float = minf(floor(float(gained) / 3.0) * 1.0, 30.0)
			if adv_pct > 0.0:
				lam.advance_action(adv_pct)
				log_message("🌌 Эйдолон 1 Ленской: получено +%d Xaeroh -> продвижение действия на %d%%!" % [gained, int(adv_pct)])
		DanilLightDevourerAbilities.on_zero_gained(gained, self)

func spend_xaeroh(amount: int, spender: CombatUnit = null) -> bool:
	var cur := get_xaeroh()
	if cur < amount:
		return false
	set_xaeroh(cur - amount)
	set_meta("action_spent_xaeroh", true)
	if get_antimatter_count() >= 2 and spender != null and spender.is_alive():
		var tens: int = int(floor(float(amount) / 10.0))
		if tens > 0:
			var crit_add: float = float(tens) * 0.06
			spender.set_meta("antimatter_crit_dmg_bonus", crit_add)
			spender.set_meta("antimatter_crit_dmg_turns", 2)
			log_message("🌌 Антиматерия [2]: %s потратил %d Зеро -> Крит. урон +%d%% на 1 ход!" % [spender.display_name, amount, int(crit_add * 100)])

	# Талант Мусиенко • Пожирателя света: +5% урона пробития на 2 хода за каждые 15 потраченных Зеро (до 10 стаков)
	var mus_ld_sp := get_musienko_light_devourer_unit()
	if mus_ld_sp != null and mus_ld_sp.is_alive():
		MusienkoLightDevourerAbilities.on_zero_spent(mus_ld_sp, amount, self)
	# Талант Наамы • Пожирательницы света: трата Зеро -> +5 энергии потратившему и Нааме, +5 Зеро команде
	NaamaLightDevourerAbilities.on_ally_zero_spent(spender, amount, self)
	# Талант Данила • Пожирателя света: трата Зеро -> Данил восстанавливает 15% от потраченных Зеро в энергию
	DanilLightDevourerAbilities.on_zero_spent(amount, self)

	# Дух Эмпирейцев • Доцева (2 фаза): трата 30+ Зеро снимает 1 заряд «Небесной Печати»
	EmpyreanSpiritDotsevaBoss.on_zero_spent(amount, spender, self)

	# Световой конус «Выход из-за кулис»: При трате Зеро владелец восстанавливает 20% от потраченных Зеро и получает +30% СА на 1 ход (не стакается)
	for ally in allies:
		if ally.is_alive() and ally.get_meta("light_cone_id", "") == "behind_the_curtains":
			gain_energy_with_err(ally, float(amount) * 0.20)
			ally.set_meta("btc_atk_buff_turns", 2)
			log_message("🎭 «Выход из-за кулис»: Потрачено %d Зеро -> %s восстанавливает %d энергии и получает +30%% СА на 1 ход!" % [amount, ally.display_name, int(float(amount) * 0.20)])
	return true

func get_black_hole_absorption() -> int:
	return int(get_meta("black_hole_absorption", 0))

func add_black_hole_absorption(amount: int) -> void:
	var cur := get_black_hole_absorption()
	var new_val := cur + amount
	set_meta("black_hole_absorption", new_val)
	black_hole_absorption_changed.emit(new_val)
	log_message("🕳️ Чёрная дыра: +%d зарядов Поглощения (всего: %d)!" % [amount, new_val])

func get_antimatter_count() -> int:
	var c: int = 0
	for ally in allies:
		if FactionSystem.FACTIONS.has("antimatter") and ally.id in FactionSystem.FACTIONS["antimatter"].members:
			c += 1
	return c

func get_lenskaya_am_unit() -> CombatUnit:
	for ally in allies:
		if ally.id == "lenskaya_antimatter":
			return ally
	return null

func get_velzebul_unit() -> CombatUnit:
	for ally in allies:
		if ally.id == "velzebul":
			return ally
	return null

func is_antimatter_member(unit: CombatUnit) -> bool:
	if unit == null:
		return false
	return FactionSystem.FACTIONS.has("antimatter") and unit.id in FactionSystem.FACTIONS["antimatter"].members

func get_light_devourers_count() -> int:
	var c: int = 0
	for ally in allies:
		if ally != null and FactionSystem.FACTIONS.has("light_devourers") and ally.id in FactionSystem.FACTIONS["light_devourers"].members:
			c += 1
	return c

func is_light_devourers_member(unit: CombatUnit) -> bool:
	if unit == null:
		return false
	if FactionSystem.FACTIONS.has("light_devourers") and unit.id in FactionSystem.FACTIONS["light_devourers"].members:
		return true
	if unit is Memosprite and (unit as Memosprite).owner != null:
		return FactionSystem.FACTIONS.has("light_devourers") and (unit as Memosprite).owner.id in FactionSystem.FACTIONS["light_devourers"].members
	return false

# --- ФРАКЦИИ «ХРАНИТЕЛИ НЕБЕС» И «СВЕЧЕНИЕ» ---

func get_sky_guardians_count() -> int:
	var count: int = 0
	for ally in allies:
		if ally != null and ally.is_alive() and FactionSystem.FACTIONS.has("sky_guardians") and ally.id in FactionSystem.FACTIONS["sky_guardians"].members:
			count += 1
	return count

func get_radiance_count() -> int:
	var count: int = 0
	for ally in allies:
		if ally != null and ally.is_alive():
			if FactionSystem.FACTIONS.has("radiance") and ally.id in FactionSystem.FACTIONS["radiance"].members:
				count += 1
			if ally.get_meta("light_cone_id", "") == "my_favorite_candy":
				count += 1
	return count

func set_chosen_star_guide(guide_id: String) -> void:
	set_meta("chosen_star_guide", guide_id)
	var guide_name := "Марина • Хранитель небес"
	if guide_id == "lenskaya_sky_guardian":
		guide_name = "Ленская • Хранитель небес"
	elif guide_id == "matvey_sky_guardian":
		guide_name = "Матвей • Хранитель небес"
	log_message("🌟 Звёздным проводником фракции «Свечение» выбран(а): %s!" % guide_name)
	for ally in allies:
		if ally != null:
			ally.set_meta("chosen_star_guide", guide_id)
			if ally.is_alive():
				unit_updated.emit(ally)
	for memo in memosprites:
		if memo != null:
			memo.set_meta("chosen_star_guide", guide_id)
			if memo.is_alive():
				unit_updated.emit(memo)

func get_chosen_star_guide() -> String:
	if has_meta("chosen_star_guide"):
		return String(get_meta("chosen_star_guide"))
	# По умолчанию, если выбор еще не сделан (например, в headless-тестах):
	for ally in allies:
		if ally != null and ally.is_alive() and (ally.id == "marina_sky_guardian" or ally.id == "lenskaya_sky_guardian" or ally.id == "matvey_sky_guardian"):
			return ally.id
	return ""

func is_moon_maiden_active() -> bool:
	return get_sky_guardians_count() > 0 or moon_maiden_prayer_summoned

func init_moon_maiden() -> void:
	moon_maiden = CombatUnit.new()
	moon_maiden.id = "moon_maiden"
	moon_maiden.display_name = "Дева луны"
	moon_maiden.element = CombatConstants.Element.WIND
	moon_maiden.path = CombatConstants.Path.REMEMBRANCE
	moon_maiden.stats.max_hp = 1.0
	moon_maiden.stats.hp = 1.0
	moon_maiden.stats.spd = 60.0
	moon_maiden._base_spd = 60.0
	moon_maiden.is_ally = true
	moon_maiden.set_meta("is_moon_maiden", true)
	moon_maiden.recalculate_action_value()
	moon_maiden_hits = 1
	moon_maiden_hits_changed.emit(moon_maiden_hits)

func get_marina_sky_guardian_unit() -> CombatUnit:
	for ally in allies:
		if ally != null and ally.is_alive() and ally.id == "marina_sky_guardian":
			return ally
	return null

func get_ego_memosprite() -> Memosprite:
	var marina := get_marina_sky_guardian_unit()
	if marina != null:
		return MemospriteSystem.get_sprite(marina, self)
	return null

func get_lenskaya_sky_guardian_unit() -> CombatUnit:
	for ally in allies:
		if ally != null and ally.is_alive() and ally.id == "lenskaya_sky_guardian":
			return ally
	return null

func get_matvey_sky_guardian_unit() -> CombatUnit:
	for ally in allies:
		if ally != null and ally.is_alive() and ally.id == "matvey_sky_guardian":
			return ally
	return null

func get_dotseva_sky_guardian_unit() -> CombatUnit:
	for ally in allies:
		if ally != null and ally.is_alive() and ally.id == "dotseva_sky_guardian":
			return ally
	return null

func get_dyad_unit() -> CombatUnit:
	for ally in allies:
		if ally != null and ally.is_alive() and ally.id == "dyad":
			return ally
	return null

func has_lenskaya_sky_guardian_unit() -> bool:
	return get_lenskaya_sky_guardian_unit() != null

func get_rimes_ascension_unit() -> CombatUnit:
	for ally in allies:
		if ally != null and ally.is_alive() and ally.id == "rimes_ascension":
			return ally
	return null

func get_antimatter_paws_sprite() -> Memosprite:
	var r_asc := get_rimes_ascension_unit()
	if r_asc != null:
		return RimesAscensionAbilities.get_paws_sprite(r_asc, self)
	return null

func get_kaori_sky_guardian_unit() -> CombatUnit:
	for ally in allies:
		if ally != null and ally.is_alive() and ally.id == "kaori_sky_guardian":
			return ally
	return null

func get_kiki_memosprite() -> Memosprite:
	var kaori := get_kaori_sky_guardian_unit()
	if kaori != null:
		return KaoriSkyGuardianAbilities.get_kiki_sprite(kaori, self)
	return null

func get_pusenkov_sky_guardian_unit() -> CombatUnit:
	for ally in allies:
		if ally != null and ally.is_alive() and ally.id == "pusenkov_sky_guardian":
			return ally
	return null

func get_rauni_memosprite() -> Memosprite:
	var pusenkov := get_pusenkov_sky_guardian_unit()
	if pusenkov != null:
		return PusenkovSkyGuardianAbilities.get_rauni_sprite(pusenkov, self)
	return null

func get_sicir_unit() -> CombatUnit:
	for a in allies:
		if a != null and a.id == "sicir":
			return a
	return null

func get_mikhail_unit() -> CombatUnit:
	for a in allies:
		if a != null and a.id == "mikhail":
			return a
	return null

func add_sp(amount: int = 1) -> void:
	skill_points = mini(skill_points + amount, CombatConstants.MAX_SKILL_POINTS)
	skill_points_changed.emit(skill_points)


func get_katarina_sky_guardian_sprite() -> Memosprite:
	var dyad := get_dyad_unit()
	if dyad != null:
		return DyadAbilities.get_katarina_sprite(dyad, self)
	return null

func _execute_moon_maiden_turn() -> void:
	_is_moon_maiden_acting = true
	if moon_maiden != null:
		moon_maiden.set_meta("custom_cutin_action_title", "Благословение безликой богини")
		if not TeamConfig.is_test_mode_battle:
			set_meta("is_playing_ult_cutin", true)
			ultimate_started.emit(moon_maiden)
			var cutin_watchdog := 5.0
			while has_meta("is_playing_ult_cutin") and bool(get_meta("is_playing_ult_cutin")):
				if not is_inside_tree() or not get_tree() or cutin_watchdog <= 0.0:
					remove_meta("is_playing_ult_cutin")
					break
				await get_tree().create_timer(0.05).timeout
				cutin_watchdog -= 0.05

	log_message("🌙 [ХОД ДЕВЫ ЛУНЫ: БЛАГОСЛОВЕНИЕ БЕЗЛИКОЙ БОГИНИ] Накоплено ударов: %d" % moon_maiden_hits)
	# Талант Диады: Когда Дева луны совершает действие, а Диада способна сражаться, отряд восстанавливает 1 ОН
	var dyad_u := get_dyad_unit()
	if dyad_u != null and dyad_u.is_alive():
		DyadAbilities.on_moon_maiden_action(dyad_u, self)
	# 1. Продвигает действия всех союзников на 40%
	for ally in allies:
		if ally.is_alive():
			ally.advance_action(40.0)
	log_message("⏩ Дева луны продвигает действия всех союзников на 40%!")
	action_order_changed.emit()
	
	# 2. Наносит всем противникам чистый урон (7% общей СА + 2% общего макс. ХП союзников за каждый удар)
	var total_atk: float = 0.0
	var total_hp: float = 0.0
	for ally in allies:
		if ally.is_alive():
			total_atk += ally.stats.atk
			total_hp += ally.stats.max_hp
	var hit_dmg: float = (total_atk * 0.07) + (total_hp * 0.02)
	if battle_mode == "level_48":
		hit_dmg *= 1.50
	
	start_attack_action()
	for i in range(moon_maiden_hits):
		var living := get_living_enemies()
		if living.is_empty():
			break
		for enemy in living:
			deal_damage(enemy, hit_dmg, moon_maiden, -1, false, "moon_maiden")
	finish_attack_action()
	
	if battle_mode == "level_42":
		for ally in allies:
			if ally.is_alive():
				gain_energy_with_err(ally, 5.0 * float(moon_maiden_hits))
		log_message("🌙 Аномалия 42 Уровня: Дева луны восстановила %d энергии союзникам!" % int(5 * moon_maiden_hits))

	if battle_mode == "level_48":
		for ally in allies:
			if ally.is_alive() and ((FactionSystem.FACTIONS.has("sky_guardians") and ally.id in FactionSystem.FACTIONS["sky_guardians"].members) or ally is Memosprite):
				ally.advance_action(30.0)
		log_message("🌙 Аномалия 48 Уровня: Хранители и Духи Памяти продвинуты на 30%!")
		action_order_changed.emit()

	# 3. При 2+ участниках Хранителей небес: восстанавливает всем союзникам 15% макс. энергии
	if get_sky_guardians_count() >= 2:
		for ally in allies:
			if ally.is_alive():
				gain_energy_with_err(ally, ally.max_energy * 0.15)
		log_message("🌙 Дева луны восстанавливает всем союзникам 15% макс. энергии!")
		
	# Совместная атака Матвея и его духов (След 2)
	MatveySkyGuardianAbilities.on_moon_maiden_action(self)

	if battle_mode == "level_75":
		for a75 in get_all_allies_and_memosprites(true):
			if a75 != null and a75.is_alive():
				a75.advance_action(15.0)
		log_message("⚡ Аномалия 75 Уровня: Дева луны дополнительно продвигает всех союзников на 15%!")
		action_order_changed.emit()

	# Вельзевул • Пожиратель Света: действия Девы луны повышают Насыщение на 20%
	if beel_satiety_active:
		modify_beelzebub_satiety(BeelzebubDevourerBoss.SATIETY_GAIN_MOON_MAIDEN, "Дева луны")

	# 4. Сброс количества ударов до 1
	moon_maiden_hits = 1
	moon_maiden_hits_changed.emit(moon_maiden_hits)
	
	_is_moon_maiden_acting = false
	if not ult_queue.is_empty() and not _is_processing_ult_queue and phase == Phase.RUNNING:
		_process_ult_queue()
		if _is_processing_ult_queue and is_inside_tree() and get_tree() and not TeamConfig.is_test_mode_battle:
			await ult_queue_finished

	# 5. Завершение хода Девы луны
	_end_turn(moon_maiden)

func _execute_sanguinia_prep_turn(prep: CombatUnit) -> void:
	SanguiniaAbilities.execute_prep_turn(prep, self)
	sanguinia_summons.erase(prep)
	_end_turn(prep)

func _execute_sanguinia_settlement_turn(settlement: CombatUnit) -> void:
	SanguiniaAbilities.execute_settlement_turn(settlement, self)
	sanguinia_summons.erase(settlement)
	_end_turn(settlement)

func player_memosprite_reality(sprite: Memosprite, target: CombatUnit) -> void:
	if sprite == null or not sprite.is_alive() or target == null:
		return
	_waiting_for_player = false
	sprite.remove_meta("ego_ready_for_reality")
	MarinaSkyGuardianAbilities.execute_ego_reality(sprite, target, self)
	MarinaSkyGuardianAbilities.check_other_memosprite_action(sprite, self)
	_end_turn(sprite)

func player_matvey_memosprite_special(sprite: Memosprite, target: CombatUnit) -> void:
	if sprite == null or not sprite.is_alive() or target == null:
		return
	_waiting_for_player = false
	if sprite.id in ["rimes_memosprite", "rimes"] or sprite.display_name == "Раймс":
		MatveySkyGuardianAbilities.execute_rimes_special_skill(sprite, target, self)
	else:
		MatveySkyGuardianAbilities.execute_hikari_special_skill(sprite, target, self)
	_end_turn(sprite)

func player_hiki_ddos(sprite: Memosprite, target: CombatUnit) -> void:
	if sprite == null or not sprite.is_alive():
		return
	_waiting_for_player = false
	MatveyAdminAbilities.execute_hiki_ddos_attack(sprite, target, self)
	_end_turn(sprite)

func trigger_immediate_memosprite_turn(sprite: Memosprite) -> void:
	if sprite == null or not sprite.is_alive():
		return
	if phase != Phase.RUNNING:
		return
	if _waiting_for_player and current_attack_action_id > 0 and not _is_processing_ult_queue:
		current_unit = sprite
		_waiting_for_player = true
		turn_started.emit(sprite)

func _process_elysium_zone_proc() -> void:
	var marina := get_marina_sky_guardian_unit()
	if marina == null or not marina.is_alive():
		return
	if not marina.has_meta("marina_sk_elysium_zone_turns") or int(marina.get_meta("marina_sk_elysium_zone_turns", 0)) <= 0:
		return
	if action_hit_enemies.is_empty():
		return
	if float(get_meta("current_action_total_dmg", 0.0)) <= 0.0:
		return
	if _last_attacker == null or not _last_attacker.is_ally:
		return
	if has_meta("elysium_proc_active") and bool(get_meta("elysium_proc_active")):
		return
		
	set_meta("elysium_proc_active", true)
	
	# Ищем врага с наибольшим текущим ХП среди пораженных этой атакой
	var best_enemy: CombatUnit = null
	for enemy in action_hit_enemies:
		if enemy != null and (enemy.is_alive() or enemy.has_meta("pending_phase_transition")):
			if best_enemy == null or enemy.stats.hp > best_enemy.stats.hp:
				best_enemy = enemy
				
	if best_enemy != null:
		var hits_count := action_hit_enemies.size()
		var mult := 0.30
		if marina.eidolon >= 1:
			mult *= 1.20 # 36% СА
			hits_count += 1
			
		var extra_dmg := marina.stats.atk * mult
		log_message("🌌 ЭЛИЗИУМ: Враг с наибольшим ХП (%s) получает %d доп. ударов ветряного урона (по %d)!" % [best_enemy.display_name, hits_count, int(extra_dmg)])
		
		for i in range(hits_count):
			if best_enemy.is_alive() or best_enemy.has_meta("pending_phase_transition"):
				deal_damage(best_enemy, extra_dmg, marina, CombatConstants.Element.WIND, false, "elysium_extra_dmg")
				
		if marina.eidolon >= 2:
			var total_dmg: float = float(get_meta("current_action_total_dmg", 0.0))
			if total_dmg > 0.0:
				var true_dmg := total_dmg * 0.20
				log_message("👑 Эйдолон 2: Зона «Элизиум» наносит цели %d истинного урона (20%% от общего урона атаки)!" % int(true_dmg))
				deal_damage(best_enemy, true_dmg, marina, -1, false, "elysium_e2_true_dmg")
				
	remove_meta("elysium_proc_active")

# --- ХОР ЧЕЛОВЕЧЕСТВА (МЕХАНИКА ПОДДЕРЖКИ ПРОТИВ РАЙМСА) ---

func unlock_chorus_of_humanity() -> void:
	if is_anomaly_simulation_mode():
		chorus_unlocked = false
		chorus_charges_changed.emit(0, false)
		return
	chorus_unlocked = true
	chorus_charges_changed.emit(chorus_charges, chorus_unlocked)

func add_chorus_charge(reason: String = "") -> void:
	if is_anomaly_simulation_mode():
		return
	if not chorus_unlocked:
		return
	if chorus_charges < 12:
		chorus_charges = mini(12, chorus_charges + 1)
		if reason != "":
			log_message("✨ Хор Человечества: +1 заряд (%s) [%d/12]!" % [reason, chorus_charges])
		else:
			log_message("✨ Хор Человечества: +1 заряд [%d/12]!" % chorus_charges)
		chorus_charges_changed.emit(chorus_charges, chorus_unlocked)

func activate_chorus_of_humanity(chosen_ally: CombatUnit) -> void:
	if is_anomaly_simulation_mode() or chorus_charges < 12 or chosen_ally == null or not chosen_ally.is_alive():
		return
	if battle_recorder != null:
		battle_recorder.record_player_action(chosen_ally, "chorus", chosen_ally)
	chorus_charges = 0
	chorus_charges_changed.emit(chorus_charges, chorus_unlocked)
	
	log_message("🌟 АКТИВАЦИЯ «ХОРА ЧЕЛОВЕЧЕСТВА»! Выбран союзник: %s!" % chosen_ally.display_name)
	
	# Восстановление энергии / «Последних желаний»
	if chosen_ally.id == "joan_spirit":
		var JoanSpiritScript = load("res://scripts/characters/joan_spirit.gd")
		if JoanSpiritScript != null:
			JoanSpiritScript.add_last_wish(chosen_ally, 12, self)
		else:
			chosen_ally.set_meta("joan_last_wish", 12)
			chosen_ally.energy = 12.0
	else:
		chosen_ally.energy = chosen_ally.max_energy
		gain_energy_with_err(chosen_ally, 0.0)
	unit_updated.emit(chosen_ally)
	
	# Расчет урона: 12 ударов Чистого урона = 10% СА суммарной + 3% макс ХП суммарного
	var sum_atk: float = 0.0
	var sum_hp: float = 0.0
	for a in allies:
		if a.is_alive():
			sum_atk += a.stats.atk
			sum_hp += a.stats.max_hp
	var hit_dmg: float = (0.10 * sum_atk) + (0.03 * sum_hp)
	
	current_attack_action_id += 1
	start_attack_action()
	log_message("⚔ «Хор Человечества» обрушивает 12 ударов Чистого урона (по %d ед. за удар [10%% СА + 3%% ХП]) по всем врагам!" % int(hit_dmg))
	for i in range(12):
		for e in get_living_enemies():
			deal_damage(e, hit_dmg, null, -1, false, "chorus_of_humanity")
	finish_attack_action()
	
	chorus_activated.emit(chosen_ally)

# --- ВЕЛЬЗЕВУЛ • ПОЖИРАТЕЛЬ СВЕТА: НАСЫЩЕНИЕ, МОЛИТВА ДЕВЫ ЛУНЫ, ЖЕРТВОПРИНОШЕНИЕ, ГОЛОДАНИЕ ---

func activate_beelzebub_satiety() -> void:
	beel_satiety = BeelzebubDevourerBoss.SATIETY_MAX
	beel_satiety_active = true
	beel_satiety_av_accum = 0.0
	beel_satiety_changed.emit(beel_satiety, 0.0, true)

func unfreeze_beel_phase2_cinematic() -> void:
	if not beel_phase2_cinematic_frozen:
		return
	beel_phase2_cinematic_frozen = false
	var boss: CombatUnit = _pending_beel_p2_boss
	_pending_beel_p2_boss = null
	if boss != null and boss.is_alive() and phase == Phase.RUNNING:
		BeelzebubDevourerBoss.execute_turn(boss, allies, self)
		boss.set_meta("acted_in_phase_transition", true)
		boss.reset_action_value()
		action_order_changed.emit()
		unit_updated.emit(boss)
		if not _check_battle_end() and not _waiting_for_beel_sacrifice:
			_advance_to_next_turn()
	elif phase == Phase.RUNNING:
		_advance_to_next_turn()

func set_beelzebub_satiety_scripted(val: float) -> void:
	if not beel_satiety_active:
		return
	var prev_val: float = beel_satiety
	beel_satiety = clampf(val, 0.0, BeelzebubDevourerBoss.SATIETY_MAX)
	beel_satiety_changed.emit(beel_satiety, beel_satiety - prev_val, true)

func modify_beelzebub_satiety(delta: float, reason: String = "") -> void:
	if not beel_satiety_active or beel_satiety_scripted_lock:
		return
	var prev_val: float = beel_satiety
	beel_satiety = clampf(beel_satiety + delta, 0.0, BeelzebubDevourerBoss.SATIETY_MAX)
	var actual_delta: float = beel_satiety - prev_val
	if reason != "":
		log_message("🦷 Шкала Насыщения: %+.0f%% (%s) -> %.0f%%" % [delta, reason, beel_satiety])
	beel_satiety_changed.emit(beel_satiety, actual_delta, true)
	if beel_satiety <= 0.0 and phase == Phase.RUNNING:
		log_message("🦷💀 НАСЫЩЕНИЕ ОПУСТИЛОСЬ ДО 0%%! Пасть Вельзевул захлопывается — мгновенное поражение!")
		if is_anomaly_simulation_mode():
			TeamConfig.record_anomaly_score(int(anomaly_simulation_score), get_anomaly_mode_key())
		phase = Phase.DEFEAT
		_waiting_for_player = false
		_waiting_for_beel_sacrifice = false
		beel_satiety_zero_defeat.emit()
		battle_ended.emit(false)

func unlock_moon_maiden_prayer() -> void:
	if battle_mode == "anomaly_simulation":
		moon_prayer_unlocked = false
		moon_prayer_charges_changed.emit(0, false)
		return
	moon_prayer_unlocked = true
	moon_prayer_charges_changed.emit(moon_prayer_charges, moon_prayer_unlocked)

func add_moon_prayer_charge(amount: int = 1, reason: String = "") -> void:
	if not moon_prayer_unlocked or battle_mode == "anomaly_simulation":
		return
	if moon_prayer_charges < BeelzebubDevourerBoss.MOON_PRAYER_MAX_CHARGES:
		moon_prayer_charges = mini(BeelzebubDevourerBoss.MOON_PRAYER_MAX_CHARGES, moon_prayer_charges + amount)
		if reason != "":
			log_message("🌙 Желание (Молитва Девы луны): +%d (%s) [%d/%d]" % [
				amount, reason, moon_prayer_charges, BeelzebubDevourerBoss.MOON_PRAYER_MAX_CHARGES
			])
		moon_prayer_charges_changed.emit(moon_prayer_charges, moon_prayer_unlocked)

func activate_moon_maiden_prayer(is_scripted_forced: bool = false) -> void:
	if not moon_prayer_unlocked:
		return
	if not is_scripted_forced and (moon_prayer_scripted_locked or moon_prayer_charges < BeelzebubDevourerBoss.MOON_PRAYER_MAX_CHARGES):
		return
	if is_scripted_forced:
		beel_satiety_scripted_lock = false
		moon_prayer_scripted_locked = false
		moon_prayer_scripted_hidden = false
		beel_satiety_av_accum = 0.0
	moon_prayer_charges = 0
	moon_prayer_charges_changed.emit(moon_prayer_charges, moon_prayer_unlocked)
	log_message("🌙✨ АКТИВАЦИЯ ПОМОЩИ «МОЛИТВА ДЕВЫ ЛУНЫ»! Дева луны молится Человечеству!")

	if beel_satiety_active:
		var sat_gain: float = 50.0 if is_scripted_forced else BeelzebubDevourerBoss.SATIETY_GAIN_MOON_PRAYER
		modify_beelzebub_satiety(sat_gain, "Молитва Девы луны")

	# Если в отряде нет ни одного Хранителя небес — первое использование Молитвы призывает Деву луны до конца боя (СКР 60)
	if get_sky_guardians_count() == 0 and not moon_maiden_prayer_summoned:
		moon_maiden_prayer_summoned = true
		init_moon_maiden()
		log_message("🌙✨ В отряде нет Хранителей небес: «Молитва Девы луны» призывает Деву луны на поле боя до конца сражения (базовая скорость 60)!")
		action_order_changed.emit()

	var sum_atk: float = 0.0
	var sum_hp: float = 0.0
	var all_living: Array[CombatUnit] = get_all_allies_and_memosprites(true)
	for u in all_living:
		if u != null and u.is_alive():
			sum_atk += u.stats.atk
			sum_hp += u.stats.max_hp
	var hit_dmg: float = (sum_atk * 0.10) + (sum_hp * 0.03)

	current_attack_action_id += 1
	start_attack_action()
	log_message("🌙⚔ «Молитва Девы луны» наносит 4 удара по всем врагам (по %d ед. [10%% общей СА + 3%% общего макс. ХП всех союзников и Духов Памяти])!" % int(hit_dmg))
	for _i in range(4):
		for e in get_living_enemies():
			if e != null and e.is_alive():
				deal_damage(e, hit_dmg, moon_maiden, -1, false, "moon_maiden_prayer")
	for e in get_living_enemies():
		if e != null and e.is_alive() and e.id == "beelzebub_devourer":
			BeelzebubDevourerBoss.shatter_eclipse_stacks(e, "Молитва Девы луны", self)
	finish_attack_action()

	# Продвижение всех Духов Памяти на 100%, остальных союзников на 40%
	for u in get_all_allies_and_memosprites(true):
		if u == null or not u.is_alive():
			continue
		if u is Memosprite or bool(u.get_meta("is_memosprite", false)):
			u.advance_action(100.0)
		else:
			u.advance_action(40.0)
	log_message("⏩ «Молитва Девы луны» продвигает действия всех Духов Памяти на 100%% и остальных союзников на 40%%!")
	if battle_mode == "level_80":
		gain_skill_point()
		gain_skill_point()
		for a80 in get_all_allies_and_memosprites(true):
			if a80 != null and a80.is_alive():
				gain_energy_with_err(a80, 30.0)
		log_message("⚡ Аномалия 80 Уровня: Молитва Девы луны даёт +2 ОН и +30 ЭН всей команде!")
	action_order_changed.emit()
	moon_prayer_activated.emit()

func request_beelzebub_sacrifice(boss: CombatUnit, candidates: Array[CombatUnit]) -> void:
	if candidates.is_empty():
		return
	# В автобое или тестовом режиме (если не включён ручной тест) автоматически выбираем Духа Памяти в приоритете
	var auto_pick: bool = (TeamConfig.is_test_mode_battle and not bool(get_meta("beel_sacrifice_manual_test", false))) or bool(get_meta("auto_battle_enabled", false))
	if auto_pick:
		var chosen: CombatUnit = null
		for c in candidates:
			if c != null and c.is_alive() and (c is Memosprite or bool(c.get_meta("is_memosprite", false))):
				chosen = c
				break
		if chosen == null:
			chosen = candidates[0]
			for c in candidates:
				if c != null and c.is_alive() and c.stats.atk < chosen.stats.atk:
					chosen = c
		BeelzebubDevourerBoss.execute_sacrifice_kill(boss, chosen, self)
		return

	_pending_beel_sacrifice_boss = boss
	_waiting_for_beel_sacrifice = true
	_waiting_for_player = false
	beel_sacrifice_requested.emit(boss, candidates)

func resolve_beelzebub_sacrifice(victim: CombatUnit) -> void:
	if not _waiting_for_beel_sacrifice:
		return
	var boss: CombatUnit = _pending_beel_sacrifice_boss
	_pending_beel_sacrifice_boss = null
	_waiting_for_beel_sacrifice = false
	if boss != null and victim != null and victim.is_alive():
		BeelzebubDevourerBoss.execute_sacrifice_kill(boss, victim, self)
	if boss != null and not bool(boss.get_meta("acted_in_phase_transition", false)):
		_end_turn(boss)
	else:
		_check_battle_end()

func _pick_starvation_target(attacker: CombatUnit) -> CombatUnit:
	# 1. В первую очередь союзник со статусом «Голодание» старается атаковать СВОЕГО Духа Памяти
	var own_sprites: Array[CombatUnit] = []
	for ms in memosprites:
		if ms != null and ms.is_alive() and ms.owner == attacker:
			own_sprites.append(ms)
	if not own_sprites.is_empty():
		return own_sprites[randi() % own_sprites.size()]
	# 2. Иначе случайный живой союзник или Дух Памяти (кроме себя)
	var others: Array[CombatUnit] = []
	for u in get_all_allies_and_memosprites(true):
		if u != null and u.is_alive() and u != attacker:
			others.append(u)
	return others[randi() % others.size()] if not others.is_empty() else null

func _execute_starvation_forced_basic(attacker: CombatUnit) -> void:
	if attacker == null or not attacker.is_alive():
		return
	attacker.set_meta("beel_starvation_turns", maxi(0, int(attacker.get_meta("beel_starvation_turns", 0)) - 1))
	var ally_target := _pick_starvation_target(attacker)
	if ally_target == null:
		log_message("🩸 %s страдает от «Голодания», но на поле нет других союзников — ход потерян!" % attacker.display_name)
		unit_updated.emit(attacker)
		_end_turn(attacker)
		return

	log_message("🩸😱 [ГОЛОДАНИЕ] %s теряет рассудок и принудительно атакует союзника %s базовой атакой (-70%% урона)!" % [
		attacker.display_name, ally_target.display_name
	])
	_last_attacker = attacker
	set_meta("is_starvation_basic", true)
	# Если у союзника активна особая/усиленная базовая атака — применяем её эффект к союзнику!
	var used_special_basic: bool = false
	if attacker.id == "sicir" and int(attacker.get_meta("sicir_collector_stacks", 0)) >= 1:
		start_attack_action()
		SicirAbilities.execute_enhanced_basic(attacker, ally_target, self)
		finish_attack_action()
		used_special_basic = true
	elif attacker.id == "velzebul" and bool(attacker.get_meta("velzebul_enhanced_basic_ready", false)):
		start_attack_action()
		VelzebulAbilities.execute_enhanced_basic(attacker, ally_target, self)
		finish_attack_action()
		used_special_basic = true
	elif attacker.id == "lenskaya_sky_guardian" and int(attacker.get_meta("lenskaya_sg_enhanced_basic_charges", 0)) > 0:
		start_attack_action()
		LenskayaSkyGuardianAbilities.execute_enhanced_basic(attacker, ally_target, self)
		finish_attack_action()
		used_special_basic = true
	elif attacker.id == "sara_harbinger" and bool(attacker.get_meta("sara_harbinger_enhanced_basic_ready", false)):
		start_attack_action()
		SaraHarbingerAbilities.execute_enhanced_basic(attacker, ally_target, self)
		finish_attack_action()
		used_special_basic = true
	elif attacker.id == "satomi" and SatomiAbilities.is_in_antimatter_burst(attacker):
		start_attack_action()
		SatomiAbilities.execute_enhanced_basic(attacker, ally_target, self)
		finish_attack_action()
		used_special_basic = true
	elif attacker.id == "jeff_light_devourer" and JeffLightDevourerAbilities.has_active_listener(self):
		start_attack_action()
		JeffLightDevourerAbilities.execute_enhanced_basic(attacker, ally_target, self)
		finish_attack_action()
		used_special_basic = true
	if not used_special_basic:
		_execute_basic_attack(attacker, ally_target)
	remove_meta("is_starvation_basic")

	for _be in enemies:
		if _be != null and _be.is_alive() and _be.id == "beelzebub_devourer":
			BeelzebubDevourerBoss.add_eclipse_stack(_be, 1, self)
			break

	unit_updated.emit(attacker)
	unit_updated.emit(ally_target)
	_end_turn(attacker)

func break_enemy_toughness(enemy: CombatUnit, attacker: CombatUnit = null) -> void:
	if enemy == null or enemy.statuses.toughness_broken:
		return
	enemy.toughness = 0.0
	enemy.statuses.toughness_broken = true
	enemy.statuses.toughness_break_source = attacker.display_name if attacker != null else ""
	enemy.statuses.damage_taken_bonus = CombatConstants.BREAK_DAMAGE_BONUS
	enemy.delay_action(CombatConstants.BREAK_ACTION_DELAY * 100.0)
	on_enemy_toughness_broken(enemy)
	unit_updated.emit(enemy)

func on_enemy_toughness_shred_hit(enemy: CombatUnit, attacker: CombatUnit, _dealt_tgh: float) -> void:
	if enemy != null and enemy.id == "corrupted_light_devourer":
		CorruptedLightDevourerEnemy.on_toughness_shred_hit(enemy, attacker, self)

func on_enemy_toughness_broken(enemy: CombatUnit) -> void:
	if battle_mode.begins_with("memory_hall_"):
		add_memory_hall_turbulence_charge(1, "Пробитие уязвимости")
	if moon_prayer_unlocked:
		add_moon_prayer_charge(1, "Пробитие уязвимости")

	if enemy != null:
		enemy.set_meta("broken_delay_count", int(enemy.get_meta("broken_delay_count", 0)) + 1)
		if JeffGreedBoss.is_gang_member(enemy):
			JeffGreedBoss.on_gang_member_toughness_broken(enemy, self)
		if enemy.id == "wrong_survivor":
			WrongSurvivorEnemy.on_toughness_broken(enemy, self)
		elif enemy.id == "corrupted_light_devourer":
			CorruptedLightDevourerEnemy.on_toughness_broken(enemy, self)
		if enemy.id == "empyrean_mannequin":
			EmpyreanMannequinEnemy.on_toughness_broken(enemy, self)
		elif enemy.id == "beelzebub_devourer":
			BeelzebubDevourerBoss.on_toughness_broken(enemy, self)
			if battle_mode == "level_78":
				modify_beelzebub_satiety(10.0, "Аномалия 78 Уровня")
				for a78 in get_all_allies_and_memosprites(true):
					if a78 != null and a78.is_alive():
						gain_energy_with_err(a78, 25.0)
				log_message("⚡ Аномалия 78 Уровня: Пробитие Вельзевул восстанавливает +10% Насыщения и +25 ЭН команде!")
		if battle_mode == "level_72":
			gain_skill_point()
			for e72 in get_living_enemies():
				if e72 != null and e72.is_alive():
					deal_damage(e72, e72.stats.max_hp * 0.12, null, -1, false, "True Damage")
			log_message("⚡ Аномалия 72 Уровня: Пробитие наносит 12% макс. ХП чистого урона всем врагам и даёт +1 ОН!")
		if battle_mode == "level_78" and enemy.id == "shoji_vz":
			gain_skill_point()
			for a78 in get_all_allies_and_memosprites(true):
				if a78 != null and a78.is_alive():
					gain_energy_with_err(a78, 25.0)
			log_message("⚡ Аномалия 78 Уровня: Пробитие Сёдзи ВЗ восстанавливает +25 ЭН и +1 ОН команде!")
		if battle_mode == "level_81" and _last_attacker != null and _last_attacker.is_ally and _last_attacker.is_alive():
			gain_energy_with_err(_last_attacker, 15.0)
			log_message("⚡ Аномалия 81 Уровня: Пробитие уязвимости восстановило +15 ЭН для %s!" % _last_attacker.display_name)
		if battle_mode == "level_85" and JeffGreedBoss.is_gang_member(enemy):
			gain_skill_point()
			if _last_attacker != null and _last_attacker.is_ally and _last_attacker.is_alive():
				_last_attacker.advance_action(20.0)
				action_order_changed.emit()
			log_message("⚡ Аномалия 85 Уровня: Пробитие Банды Джеффа дало +1 ОН и продвинуло пробившего на 20%!")
		if battle_mode == "level_88" and enemy.id == "distortion_boss":
			gain_skill_point()
			for a88 in get_all_allies_and_memosprites(true):
				if a88 != null and a88.is_alive():
					gain_energy_with_err(a88, 25.0)
			log_message("⚡ Аномалия 88 Уровня: Пробитие Искажения восстановило +25 ЭН и +1 ОН отряду!")
		if battle_mode == "level_90" and JeffGreedBoss.is_gang_member(enemy):
			for a90 in get_all_allies_and_memosprites(true):
				if a90 != null and a90.is_alive():
					gain_energy_with_err(a90, 15.0)
			log_message("⚡ Аномалия 90 Уровня: Пробитие Банды Джеффа восстановило +15 ЭН всей команде!")
		if enemy.id == "antimatter_slave":
			AntimatterSlave.on_weakness_break(enemy, self)
		elif enemy.id == "insurgent":
			Insurgent.on_weakness_break(enemy, self)
		elif enemy.id == "phantom_mnemoglyph":
			PhantomMnemoglyph.on_weakness_break(enemy, self)
		elif enemy.id == "crypt_keeper_wraith":
			CryptKeeperWraith.on_weakness_break(enemy, self)

	# Аномалия планарного данжа «Оплот восстания»: дополнительный урон в размере 100% базового пробития
	if battle_mode == "planar_rebellion_hq" and enemy != null and _last_attacker != null and _last_attacker.is_ally:
		var bonus_brk := DamageCalculator.calc_break_damage(_last_attacker, enemy, 1.0)
		deal_damage(enemy, bonus_brk, _last_attacker, _last_attacker.element, false, "Аномалия: Эхо революции")
		log_message("💥 Аномалия «Эхо революции»: дополнительный урон пробития по %s: %d!" % [enemy.display_name, int(bonus_brk)])

	# Аномалия пещерного данжа «Руины восстания»: пробитие уязвимости восстанавливает 10 энергии и продвигает действие на 15%
	if battle_mode == "dungeon_rebellion_ruins" and _last_attacker != null and _last_attacker.is_ally:
		_last_attacker.gain_energy(10.0)
		_last_attacker.advance_action(15.0)
		log_message("⚡ Аномалия «Разлом сингулярности»: %s восстановил 10 энергии и продвинул действие на 15%%!" % _last_attacker.display_name)
		action_order_changed.emit()
		unit_updated.emit(_last_attacker)

	# Аномалии сюжетных уровней 21–30
	if battle_mode == "level_22" and enemy != null and enemy.id == "server_virus":
		if _last_attacker != null and _last_attacker.is_ally:
			_last_attacker.advance_action(25.0)
		for ally in allies:
			if ally != null and ally.is_alive():
				ally.gain_energy(10.0)
		log_message("⚡ Аномалия 22 Уровня: Стойкость Вируса пробита! Атакующий продвинут на 25%%, отряд получил +10 энергии!")
		action_order_changed.emit()

	elif battle_mode == "level_23" and enemy != null and enemy.id == "ortofetamin_horror":
		log_message("💥 Аномалия 23 Уровня: «Токсичный катализ» активирует DoT-эффекты на всех врагах (+40%% урона)!")
		for e in enemies:
			if e != null and e.is_alive():
				explode_dots(e, _last_attacker, 1.40)

	elif battle_mode == "level_25" and enemy != null:
		for e in enemies:
			if e != null and e.is_alive():
				if e.id == "server_virus" and e.has_meta("server_virus_firewall"):
					var fw: int = int(e.get_meta("server_virus_firewall", 0))
					fw = maxi(0, fw - 2)
					e.set_meta("server_virus_firewall", fw)
					log_message("⚡ Аномалия 25 Уровня: «Аварийный каскад» сносит 2 слоя Файрвола (осталось: %d)!" % fw)
					if fw == 0:
						add_console_vectors(10)
						e.set_meta("server_virus_breached_turns", 2)
						unit_updated.emit(e)
				elif e.id == "ortofetamin_horror":
					var extra_horror_dmg := e.stats.max_hp * 0.15
					deal_damage(e, extra_horror_dmg, _last_attacker, CombatConstants.Element.QUANTUM, false, "Аварийный каскад")
					log_message("💥 Аномалия 25 Уровня: Ужас ортофетамина получил %d чистого урона!" % int(extra_horror_dmg))

	elif battle_mode == "level_26" and enemy != null and enemy.id == "void_boss":
		gain_skill_point()
		gain_skill_point()
		log_message("⚔ Аномалия 26 Уровня: Стойкость Повелителя Бездны сломлена, получено +2 ОН!")

	elif battle_mode == "level_27" and enemy != null:
		log_message("⚡ Аномалия 27 Уровня: «Биохимический резонанс» накладывает Шок на всех врагов и задерживает их на 20%%!")
		for e in enemies:
			if e != null and e.is_alive():
				e.statuses.break_status = "Шок"
				e.statuses.break_status_turns = 2
				e.statuses.break_status_source = "Аномалия 27"
				e.delay_action(20.0)
		action_order_changed.emit()

	elif battle_mode == "level_28" and enemy != null:
		enemy.delay_action(20.0)
		action_order_changed.emit()
		log_message("❄ Аномалия 28 Уровня: Действие цели дополнительно задержано на 20%%!")

	elif battle_mode == "level_30" and enemy != null and enemy.id == "shoji_vz":
		gain_skill_point()
		gain_skill_point()
		for ally in allies:
			if ally != null and ally.is_alive():
				ally.advance_action(30.0)
		action_order_changed.emit()
		log_message("⚡ Аномалия 30 Уровня: Стойкость Сёдзи ВЗ сломлена! Отряд продвинут на 30%%, получено +2 ОН!")

	elif battle_mode == "level_31" and enemy != null and enemy.id == "antimatter_slave":
		for e in enemies:
			if e != null and e.is_alive() and e.id == "your_memories":
				var trans_dmg: float = enemy.stats.max_hp * 0.15
				deal_damage(e, trans_dmg, _last_attacker, CombatConstants.Element.QUANTUM, false, "Резонанс памяти")
				log_message("💥 Аномалия 31 Уровня: Пробитие Раба передало %d урона Твоим воспоминаниям!" % int(trans_dmg))

	elif battle_mode == "level_32" and enemy != null:
		log_message("💥 Аномалия 32 Уровня: «Токсичный катализ» взрывает DoT на всех врагах (+50%% урона)!")
		for e in enemies:
			if e != null and e.is_alive():
				explode_dots(e, _last_attacker, 1.50)

	elif battle_mode == "level_33" and enemy != null:
		for e in enemies:
			if e != null and e.is_alive() and e.id == "ortofetamin_horror":
				var horror_dmg: float = e.stats.max_hp * 0.15
				deal_damage(e, horror_dmg, _last_attacker, CombatConstants.Element.QUANTUM, false, "Разрушительный резонанс")
				log_message("💥 Аномалия 33 Уровня: Пробитие нанесло %d чистого урона Ужасу ортофетамина!" % int(horror_dmg))

	elif battle_mode == "level_36" and enemy != null:
		log_message("🛡 Аномалия 36 Уровня: «Кристаллический щит» — Отряд получает щит (10%% макс. ХП) и +30%% Крит. урона на 2 хода!")
		for a in allies:
			if a != null and a.is_alive():
				apply_shield(a, a.stats.max_hp * 0.10, 2, "Кристаллический щит")
				a.stats.crit_dmg += 0.30

	elif battle_mode == "level_37" and enemy != null and enemy.is_elite:
		gain_skill_point()
		gain_skill_point()
		for a in allies:
			if a != null and a.is_alive():
				a.gain_energy(20.0)
		log_message("⚡ Аномалия 37 Уровня: Пробитие элиты восстановило 20 энергии всему отряду и 2 ОН!")

	elif battle_mode == "level_40" and enemy != null and enemy.id == "rimes_final_boss":
		gain_skill_point()
		gain_skill_point()
		for a in allies:
			if a != null and a.is_alive():
				a.gain_energy(30.0)
				a.advance_action(50.0)
		action_order_changed.emit()
		log_message("⚡ Аномалия 40 Уровня: Стойкость Раймса сломлена! Отряд продвинут на 50%%, получил 30 энергии и 2 ОН!")

	elif battle_mode == "level_41" and enemy != null:
		log_message("💥 Аномалия 41 Уровня: «Катализатор Пробития» — Волна Суперпробития поражает всех врагов!")
		for e in enemies:
			if e != null and e.is_alive() and e != enemy:
				if not e.statuses.toughness_broken and e.toughness > 0.0:
					e.toughness = maxf(0.0, e.toughness - 30.0)
					if e.toughness <= 0.0:
						ToughnessSystem._trigger_break(_last_attacker if _last_attacker else allies[0], e, self)
				deal_damage(e, e.stats.max_hp * 0.10, _last_attacker, -1, false, "SuperBreak")

	elif battle_mode == "level_44" and enemy != null:
		var broken_count := 0
		for e in enemies:
			if e != null and e.is_alive() and e.statuses.toughness_broken:
				broken_count += 1
		if broken_count >= 2:
			log_message("⚡ Аномалия 44 Уровня: Цепной Сверхпрорыв задерживает действия всех врагов на 40%!")
			for e in enemies:
				if e != null and e.is_alive():
					e.delay_action(40.0)
			action_order_changed.emit()

	elif battle_mode == "level_45" and enemy != null and enemy.id == "ortofetamin_horror":
		log_message("✨ Аномалия 45 Уровня: Пробитие Мутировавшего Ужаса снимает споры и лечит отряд на 20% макс. ХП!")
		for a in allies:
			if a != null and a.is_alive():
				heal_unit(a, a.stats.max_hp * 0.20)

	elif battle_mode == "level_48" and enemy != null:
		if enemy.id == "masked_silhouette":
			log_message("🎭 Аномалия 48 Уровня: Маска Силуэта сокрушена! Задержка действия на 50%!")
			enemy.delay_action(50.0)
			action_order_changed.emit()

	elif battle_mode == "level_50" and enemy != null:
		if enemy.id == "kyle_rebel_leader":
			log_message("👑 Аномалия 50 Уровня: Стойкость Кайла сломлена! Ход задержан на 60%, отряд получает сокрушительный импульс!")
			enemy.delay_action(60.0)
			action_order_changed.emit()
		else:
			for e in enemies:
				if e != null and e.is_alive() and e.id == "kyle_rebel_leader":
					var minion_trans: float = e.stats.max_hp * 0.10
					deal_damage(e, minion_trans, _last_attacker, CombatConstants.Element.QUANTUM, false, "Эхо мятежа")
					log_message("💥 Аномалия 50 Уровня: Пробитие миньона передало %d чистого урона Кайлу!" % int(minion_trans))

	elif battle_mode == "level_51" and enemy != null:
		log_message("⚡ Аномалия 51 Уровня: Пробитие уязвимости продвигает действие союзника на 25% и даёт 1 Очко Навыков!")
		var breaker = _last_attacker if _last_attacker and _last_attacker.is_alive() else allies[0]
		breaker.advance_action(25.0)
		gain_skill_point()
		action_order_changed.emit()

	elif battle_mode == "level_58" and enemy != null:
		if enemy.id == "velzebul_boss":
			log_message("👑 Аномалия 58 Уровня: Стойкость Владычицы Мух сломлена! Рой рассеивается, ход задержан на 60%!")
			enemy.delay_action(60.0)
			action_order_changed.emit()

	elif battle_mode == "level_60" and enemy != null:
		if enemy.id == "chronomaster_boss":
			log_message("👑 Аномалия 60 Уровня (ФИНАЛ СЕЗОНА): Стойкость Наамы сокрушена! Ход задержан на 80 AV, весь отряд получает 50 энергии и 3 ОН!")
			enemy.delay_action(80.0)
			gain_skill_point()
			gain_skill_point()
			gain_skill_point()
			for a in allies:
				if a != null and a.is_alive():
					gain_energy_with_err(a, 50.0)
			action_order_changed.emit()

	elif battle_mode == "level_32" and enemy != null and enemy.id == "antimatter_slave":
		enemy.set_meta("dmg_reduction", 0.0)
		for e in enemies:
			if e != null and e.is_alive():
				e.delay_action(25.0)
		action_order_changed.emit()
		log_message("⚡ Аномалия 32 Уровня: Стойкость Раба Антиматерии сломлена! Защита снята, все враги задержаны на 25%%!")

	elif battle_mode == "level_37" and enemy != null:
		var burner: CombatUnit = _last_attacker if _last_attacker != null and _last_attacker.is_ally else (allies[0] if not allies.is_empty() else null)
		if burner != null:
			burner.advance_action(25.0)
			action_order_changed.emit()
			var burn_dot: float = burner.stats.atk * 1.20
			enemy.set_meta("level37_burn_damage", burn_dot)
			enemy.set_meta("level37_burn_turns", 2)
			log_message("🔥 Аномалия 37 Уровня: Пробитие накладывает Горение (%d ед./ход) и продвигает %s на 25%%!" % [int(burn_dot), burner.display_name])

	elif battle_mode == "level_40" and enemy != null and enemy.id == "rimes_final_boss":
		gain_skill_point()
		gain_skill_point()
		for ally in allies:
			if ally != null and ally.is_alive():
				ally.advance_action(35.0)
		action_order_changed.emit()
		log_message("👑 Аномалия 40 Уровня: Стойкость Владыки Забвения сломлена! Отряд продвинут на 35%%, получено +2 ОН!")

	if not chorus_unlocked or enemy == null:
		return
	if enemy.id == "rimes_final_boss":
		add_chorus_charge("Пробитие уязвимости Раймса")

func on_debuff_applied_to_enemy(enemy: CombatUnit, source_hero: CombatUnit) -> void:
	if enemy == null or source_hero == null:
		return
	if enemy.id == "your_memories":
		YourMemories.on_debuff_applied_by(source_hero, self)
	if battle_mode == "level_24" and enemy.id == "your_memories":
		for a in allies:
			if a != null and a.is_alive():
				a.set_meta("level24_crit_turns", 2)
				a.set_meta("level24_crit_skip_tick", true)
				unit_updated.emit(a)
		log_message("🪞 Аномалия 24 Уровня: «Зеркальный резонанс» — Крит. урон отряда увеличен на +35%% на 2 хода!")
	elif battle_mode == "level_34":
		for a in allies:
			if a != null and a.is_alive():
				a.stats.spd += 15.0
				gain_energy_with_err(a, 5.0)
		log_message("⚡ Аномалия 34 Уровня: Ослабление врага ускоряет отряд (+15 СКР) и восстанавливает +5 энергии!")

func count_unique_debuffs(unit: CombatUnit) -> int:
	return get_unit_debuff_count(unit)

# --- ВСПОМОГАТЕЛЬНЫЕ МЕТОДЫ СОЗДАНИЯ И НАСТРОЙКИ СОЮЗНИКОВ ---

func _create_ally_by_id(c_id: String, eidolon: int) -> CombatUnit:
	match c_id:
		MarinaAbilities.ID: return MarinaAbilities.create_unit(eidolon)
		SaraAbilities.ID: return SaraAbilities.create_unit(eidolon)
		ArseniyAbilities.ID: return ArseniyAbilities.create_unit(eidolon)
		PusenkovAbilities.ID: return PusenkovAbilities.create_unit(eidolon)
		KaoriAbilities.ID: return KaoriAbilities.create_unit(eidolon)
		ShojiAbilities.ID: return ShojiAbilities.create_unit(eidolon)
		"dasha": return DashaAbilities.create_unit(eidolon)
		"danill": return DanillAbilities.create_unit(eidolon)
		"vika": return VikaAbilities.create_unit(eidolon)
		"dotseva": return DotsevaAbilities.create_unit(eidolon)
		"milena": return MilenaAbilities.create_unit(eidolon)
		"naama": return NaamaAbilities.create_unit(eidolon)
		"lenskaya": return LenskayaAbilities.create_unit(eidolon)
		"rimes": return RimesAbilities.create_unit(eidolon)
		"isaac": return IsaacAbilities.create_unit(eidolon)
		"keloist": return KeloistAbilities.create_unit(eidolon)
		"musienko": return MusienkoAbilities.create_unit(eidolon)
		"joan": return JoanAbilities.create_unit(eidolon)
		"jeff": return JeffAbilities.create_unit(eidolon)
		"valramors": return ValramorsAbilities.create_unit(eidolon)
		"joan_spirit": return JoanSpiritAbilities.create_unit(eidolon)
		"isaac_admin": return IsaacAdminAbilities.create_unit(eidolon)
		"sara_admin": return SaraAdminAbilities.create_unit(eidolon)
		"arseniy_admin": return ArseniyAdminAbilities.create_unit(eidolon)
		"dasha_admin": return DashaAdminAbilities.create_unit(eidolon)
		"shoji_swan": return ShojiSwanAbilities.create_unit(eidolon)
		"katarina": return KatarinaAbilities.create_unit(eidolon)
		"dotseva_crimson_tears": return DotsevaCrimsonTearsAbilities.create_unit(eidolon)
		"lenskaya_antimatter": return LenskayaAntimatterAbilities.create_unit(eidolon)
		"velzebul": return VelzebulAbilities.create_unit(eidolon)
		"marina_sky_guardian": return MarinaSkyGuardianAbilities.create_unit(eidolon)
		"lenskaya_sky_guardian": return LenskayaSkyGuardianAbilities.create_unit(eidolon)
		"rimes_ascension": return RimesAscensionAbilities.create_unit(eidolon)
		"sanguinia": return SanguiniaAbilities.create_unit(eidolon)
		"kaori_sky_guardian": return KaoriSkyGuardianAbilities.create_unit(eidolon)
		"pusenkov_sky_guardian": return PusenkovSkyGuardianAbilities.create_unit(eidolon)
		"dyad": return DyadAbilities.create_unit(eidolon)
		"sicir": return SicirAbilities.create_unit(eidolon)
		"mikhail": return MikhailAbilities.create_unit(eidolon)
		"dotseva_sky_guardian", "dotseva_sg": return DotsevaSkyGuardianAbilities.create_unit(eidolon)
		"matvey_sky_guardian", "matvey_sg": return MatveySkyGuardianAbilities.create_unit(eidolon)
		"sara_harbinger": return SaraHarbingerAbilities.create_unit(eidolon)
		"satomi": return SatomiAbilities.create_unit(eidolon)
		"jeff_light_devourer": return JeffLightDevourerAbilities.create_unit(eidolon)
		"musienko_light_devourer": return MusienkoLightDevourerAbilities.create_unit(eidolon)
		"naama_light_devourer": return NaamaLightDevourerAbilities.create_unit(eidolon)
		"danil_light_devourer": return DanilLightDevourerAbilities.create_unit(eidolon)
	return null

func _apply_ally_traces_and_cones(ally: CombatUnit) -> void:
	if ally == null:
		return
	if ally.id == MarinaAbilities.ID:
		MarinaAbilities.apply_traces(ally, allies)
	elif ally.id == SaraAbilities.ID:
		SaraAbilities.apply_traces(ally)
	elif ally.id == ArseniyAbilities.ID:
		ArseniyAbilities.apply_traces(ally)
	elif ally.id == PusenkovAbilities.ID:
		PusenkovAbilities.apply_traces(ally)
	elif ally.id == KaoriAbilities.ID:
		KaoriAbilities.apply_traces(ally)
	elif ally.id == ShojiAbilities.ID:
		ShojiAbilities.apply_traces(ally)
	elif ally.id == "dasha":
		DashaAbilities.apply_traces(ally)
	elif ally.id == "danill":
		DanillAbilities.apply_traces(ally)
	elif ally.id == "vika":
		VikaAbilities.apply_traces(ally)
	elif ally.id == "dotseva":
		DotsevaAbilities.apply_traces(ally)
	elif ally.id == "milena":
		MilenaAbilities.apply_traces(ally, allies)
	elif ally.id == "naama":
		NaamaAbilities.apply_traces(ally)
	elif ally.id == "lenskaya":
		LenskayaAbilities.apply_traces(ally)
	elif ally.id == "rimes":
		RimesAbilities.apply_traces(ally)
	elif ally.id == "isaac":
		IsaacAbilities.apply_traces(ally)
	elif ally.id == "keloist":
		KeloistAbilities.apply_traces(ally)
	elif ally.id == "musienko":
		MusienkoAbilities.apply_traces(ally)
	elif ally.id == "joan":
		JoanAbilities.apply_traces(ally)
	elif ally.id == "jeff":
		JeffAbilities.apply_traces(ally)
	elif ally.id == "valramors":
		ValramorsAbilities.apply_traces(ally)
	elif ally.id == "joan_spirit":
		JoanSpiritAbilities.apply_traces(ally, self)
	elif ally.id == "isaac_admin":
		IsaacAdminAbilities.apply_traces(ally, self)
	elif ally.id == "sara_admin":
		SaraAdminAbilities.apply_traces(ally, self)
	elif ally.id == "arseniy_admin":
		ArseniyAdminAbilities.apply_traces(ally, self)
	elif ally.id == "dasha_admin":
		DashaAdminAbilities.apply_traces(ally, self)
	elif ally.id == "shoji_swan":
		ShojiSwanAbilities.apply_traces(ally, self)
	elif ally.id == "katarina":
		KatarinaAbilities.apply_traces(ally, self)
	elif ally.id == "dotseva_crimson_tears":
		DotsevaCrimsonTearsAbilities.apply_traces(ally, self)
	elif ally.id == "lenskaya_antimatter":
		LenskayaAntimatterAbilities.apply_traces(ally, self)
	elif ally.id == "velzebul":
		VelzebulAbilities.apply_traces(ally, self)
	elif ally.id == "sicir":
		SicirAbilities.apply_traces(ally, self)
	elif ally.id == "dotseva_sky_guardian":
		DotsevaSkyGuardianAbilities.apply_traces(ally, self)
	_init_light_cone_effects(ally)

func get_admin_scaled_hp(base_hp: float) -> float:
	if not TeamConfig.is_admin_battle:
		return base_hp
	var mult: float = maxf(0.1, TeamConfig.admin_enemy_hp_multiplier)
	if is_equal_approx(mult, 1.0):
		return base_hp
	return maxf(1.0, roundf(base_hp * mult))

func _apply_admin_enemy_hp_multiplier(enemy_unit: CombatUnit) -> void:
	if enemy_unit == null or not TeamConfig.is_admin_battle:
		return
	if bool(enemy_unit.get_meta("admin_hp_mult_applied", false)):
		return
	var mult: float = maxf(0.1, TeamConfig.admin_enemy_hp_multiplier)
	if is_equal_approx(mult, 1.0):
		return
	enemy_unit.set_meta("admin_hp_mult_applied", true)
	var scaled_hp: float = get_admin_scaled_hp(enemy_unit.stats.max_hp)
	enemy_unit.stats.max_hp = scaled_hp
	enemy_unit.stats.hp = scaled_hp

func _setup_stellar_assimilation_battle() -> void:
	stellar_assimilation_level = int(battle_mode.trim_prefix("stellar_assimilation_"))
	stellar_assimilation_wave = 1
	stellar_assimilation_total_waves = 3 if stellar_assimilation_level >= 5 else 2
	enemies.clear()
	var initial_enemies := StellarAssimilationManager.get_wave_enemies(stellar_assimilation_level, 1)
	for e in initial_enemies:
		enemies.append(e)

func _setup_candy_party_battle() -> void:
	var lvl: int = CandyPartyManager.get_level_from_mode(battle_mode)
	CandyPartyManager.setup_battle_state(self, lvl)

func on_candy_party_weakness_broken(attacker: CombatUnit, target: CombatUnit) -> void:
	if candy_party_level == 1:
		CandyPartyManager.on_elite_weakness_broken(self, attacker, target)

func process_candy_party_orbital_dots(target: CombatUnit) -> void:
	if candy_party_level == 2:
		CandyPartyManager.process_orbital_dots_on_turn_start(target, self)

# --- ИНТЕГРАЦИЯ РЕЖИМА «ЗАЛ ВОСПОМИНАНИЙ» ---

func _setup_memory_hall_battle() -> void:
	memory_hall_turbulence_charges = 0
	_memory_hall_last_cycle = 0
	match battle_mode:
		"memory_hall_1":
			memory_hall_floor = 1
			memory_hall_total_waves = 1
			memory_hall_half = 1
		"memory_hall_2":
			memory_hall_floor = 2
			memory_hall_total_waves = 1
			memory_hall_half = 1
		"memory_hall_3":
			memory_hall_floor = 3
			memory_hall_total_waves = 2
			memory_hall_half = 1
		"memory_hall_4":
			memory_hall_floor = 4
			memory_hall_total_waves = 2
			memory_hall_half = 1
			memory_hall_half1_spent_cycles = 0
			_mh_half1_transition_triggered = false

	memory_hall_wave = 1
	enemies.clear()
	var initial_enemies := MemoryHallManager.get_wave_enemies(memory_hall_floor, 1, memory_hall_half)
	for e in initial_enemies:
		enemies.append(e)
	log_message("⚔ Зал воспоминаний: Этаж %d | Волна 1/%d" % [memory_hall_floor, memory_hall_total_waves])

func add_memory_hall_turbulence_charge(amount: int = 1, reason: String = "") -> void:
	if not battle_mode.begins_with("memory_hall_"):
		return
	memory_hall_turbulence_charges += amount
	log_message("🌀 Турбулентность Зала: +%d заряд (%s)! Всего: %d" % [amount, reason, memory_hall_turbulence_charges])
	memory_hall_turbulence_charges_changed.emit(memory_hall_turbulence_charges)

func on_memosprite_summoned(sprite: Memosprite) -> void:
	if battle_mode.begins_with("memory_hall_"):
		add_memory_hall_turbulence_charge(3, "Призыв Духа Памяти")
	if moon_prayer_unlocked:
		add_moon_prayer_charge(1, "Призыв Духа Памяти")
	for e in enemies:
		if e != null and e.is_alive() and e.id == "tutorial_elite":
			TutorialEliteEnemy.on_memosprite_event(e, sprite, false, self)
	if battle_mode == "level_71":
		for a71 in get_all_allies_and_memosprites(true):
			if a71 != null and a71.is_alive():
				gain_energy_with_err(a71, 15.0)
				a71.stats.crit_rate = minf(2.0, a71.stats.crit_rate + 0.15)
		log_message("⚡ Аномалия 71 Уровня: Призыв Духа Памяти даёт +15 ЭН и +15% КШ всему отряду!")
	elif battle_mode == "level_73" and sprite != null:
		sprite.add_speed_modifier(0.20, 0.0)
		action_order_changed.emit()
	elif battle_mode == "level_75" and sprite != null:
		sprite.stats.max_hp *= 1.20
		sprite.stats.hp = sprite.stats.max_hp
	elif battle_mode == "level_78" and moon_prayer_unlocked:
		add_moon_prayer_charge(1, "Аномалия 78 Уровня")

func _execute_memory_hall_turbulence() -> void:
	if not battle_mode.begins_with("memory_hall_"):
		return
	var initial_charges := memory_hall_turbulence_charges
	log_message("🌀 Действие «Турбулентность зала» в начале цикла! Накоплено зарядов: %d" % initial_charges)
	if initial_charges <= 0:
		log_message("🌀 Турбулентность Зала: Нет зарядов для нанесения урона.")
		return

	var total_dealt: float = 0.0
	var hits_done: int = 0

	while memory_hall_turbulence_charges > 0:
		var alive := get_living_enemies()
		if alive.is_empty():
			break

		var total_max_hp: float = 0.0
		for e in alive:
			if e != null and e.is_alive():
				total_max_hp += e.stats.max_hp

		if total_max_hp <= 0.0:
			break

		var dmg_per_hit: float = total_max_hp * 0.01
		var target: CombatUnit = alive[randi() % alive.size()]

		# Расходуем 1 заряд на каждый отскок
		memory_hall_turbulence_charges -= 1
		memory_hall_turbulence_charges_changed.emit(memory_hall_turbulence_charges)

		deal_damage(target, dmg_per_hit, null, -1, false, "Турбулентность (Отскок)")
		total_dealt += dmg_per_hit
		hits_done += 1
		log_message("🌀 Турбулентность Зала (Отскок): Удар %d нанёс %d урона по %s! Осталось зарядов: %d" % [
			hits_done, int(dmg_per_hit), target.display_name, memory_hall_turbulence_charges
		])

	memory_hall_turbulence_charges = 0
	memory_hall_turbulence_charges_changed.emit(0)
	memory_hall_turbulence_triggered.emit(total_dealt, hits_done)
	log_message("🌀 Турбулентность Зала: Все заряды израсходованы.")

func setup_memory_hall_team2(team2_data: Array, initiator_id: String) -> void:
	is_waiting_for_memory_hall_half2 = false
	memory_hall_half = 2
	memory_hall_wave = 1
	memory_hall_total_waves = 2
	memory_hall_turbulence_charges = 0
	_memory_hall_last_cycle = 0

	allies.clear()
	enemies.clear()
	memosprites.clear()
	sanguinia_summons.clear()
	accumulated_av = 0.0
	current_unit = null
	skill_points = 3
	skill_points_changed.emit(skill_points)
	ult_queue.clear()
	_is_processing_ult_queue = false
	active_ult_unit = null
	action_hit_enemies.clear()
	dark_seal_holder = null
	arya_active = false
	arya_remaining = 0.0
	damage_tracker.clear()
	memosprite_damage_tracker.clear()
	sara_e4_used = false

	# Сброс фракционных метаданных и счетчиков отряда 1
	remove_meta("active_factions")
	set_xaeroh(0)
	set_meta("antimatter_inverted", false)
	set_console_vectors(0)
	remove_meta("moon_maiden")
	remove_meta("moon_maiden_unit")
	for m_key in ["rimes_duel", "rimes_duel_active", "shoji_swan_active_viruses", "joan_spirit_ult_queued"]:
		if has_meta(m_key):
			remove_meta(m_key)

	for member in team2_data:
		var unit: CombatUnit = _create_ally_by_id(member.get("id", ""), int(member.get("eidolon", 0)))
		if unit:
			unit.slot_index = allies.size()
			unit.set_meta("light_cone_id", member.get("light_cone", ""))
			unit.display_name = SkinRegistry.get_display_name(unit.id, unit.display_name)
			var relics_data: Dictionary = member.get("relics", {})
			_apply_relic_effects(unit, relics_data)
			allies.append(unit)

	for ally in allies:
		_apply_ally_traces_and_cones(ally)

	_apply_faction_synergies()

	enemies = MemoryHallManager.get_wave_enemies(memory_hall_floor, 1, 2)
	for enemy_unit in enemies:
		_apply_admin_enemy_hp_multiplier(enemy_unit)
		enemy_unit.set_meta("base_hp_original", enemy_unit.stats.max_hp)
		enemy_unit.set_meta("base_atk_original", enemy_unit.stats.atk)
		enemy_unit.set_meta("base_def_original", enemy_unit.stats.def)
		enemy_unit.set_meta("base_spd_original", enemy_unit.stats.spd)
		enemy_unit.recalculate_action_value()

	for ally in allies:
		ally.recalculate_action_value()

	MemoryHallManager.apply_turbulence(self)

	var eff_init: String = initiator_id if not initiator_id.is_empty() else (allies[0].id if not allies.is_empty() else "")
	_apply_all_techniques(eff_init)

	# Сёздзи Е4: В начале боя восстанавливает 3 ОН
	var shoji_u := get_shoji_unit()
	if shoji_u and shoji_u.eidolon >= 4:
		skill_points = mini(skill_points + 3, CombatConstants.MAX_SKILL_POINTS)
		skill_points_changed.emit(skill_points)

	var keloist_unit := get_keloist_unit()
	if keloist_unit and keloist_unit.is_alive() and keloist_unit.eidolon >= 4:
		gain_energy_with_err(keloist_unit, 30.0)

	log_message("⚔ Отряд 2 вступает в бой! Волна 1/2. Доступно циклов: %d" % maxi(0, 28 - memory_hall_half1_spent_cycles))

	phase = Phase.RUNNING
	enemies_reshuffled.emit()
	action_order_changed.emit()
	if not allies.is_empty():
		turn_started.emit(allies[0])
	_advance_to_next_turn()

func _apply_faction_synergies() -> void:
	var faction_counts := { "doomed": 0, "chaos": 0, "empyreans": 0, "academy": 0, "console": 0, "antimatter": 0, "sky_guardians": 0, "radiance": 0, "harbingers_of_war": 0, "light_devourers": 0 }
	for ally in allies:
		for f_id in FactionSystem.FACTIONS:
			if ally.id in FactionSystem.FACTIONS[f_id].members:
				if not faction_counts.has(f_id):
					faction_counts[f_id] = 0
				faction_counts[f_id] += 1
		if ally.get_meta("light_cone_id", "") == "my_favorite_candy":
			faction_counts["radiance"] = int(faction_counts.get("radiance", 0)) + 1
				
	set_meta("active_factions", faction_counts)

	# 1. ОБРЕЧЁННЫЕ [2 / 3 / 4]
	var doomed_count: int = faction_counts["doomed"]
	var doomed_crit := 0.0
	if doomed_count == 2:
		doomed_crit = 0.15
	elif doomed_count >= 3:
		doomed_crit = 0.30
		
	if doomed_crit > 0.0:
		for ally in allies:
			ally.stats.crit_rate += doomed_crit
			ally.set_meta("faction_crit_bonus", doomed_crit)
			
	if doomed_count >= 4:
		for ally in allies:
			if ally.id in FactionSystem.FACTIONS["doomed"].members:
				ally.energy = ally.max_energy
				log_message("Обречённые [4]: Сверхспособность %s полностью заряжена!" % ally.display_name)

	# 2. РАССВЕТ ХАОСА [2 / 4]
	var chaos_count: int = faction_counts["chaos"]
	if chaos_count >= 2:
		for ally in allies:
			if ally.id in FactionSystem.FACTIONS["chaos"].members:
				ally.set_meta("faction_chaos_atk_pct", 0.15)
				ally.set_meta("faction_chaos_hp_pct", 0.15)
				ally.set_meta("faction_chaos_atk_hp", true)
				recalculate_unit_max_hp(ally)
				
	if chaos_count >= 4:
		for ally in allies:
			if ally.id in FactionSystem.FACTIONS["chaos"].members:
				ally.advance_action(50.0) 
				log_message("Рассвет Хаоса [4]: действие %s продвинуто на 50%%." % ally.display_name)

	# 3. ЭМПИРЕЙЦЫ [2 / 4]
	var empyreans_count: int = faction_counts["empyreans"]
	if empyreans_count >= 2:
		for ally in allies:
			if ally.id in FactionSystem.FACTIONS["empyreans"].members:
				ally.set_meta("faction_empyrean_atk_pct", 0.30)
				ally.set_meta("faction_empyrean_atk", true)
				
	if empyreans_count >= 4:
		for ally in allies:
			if ally.id in FactionSystem.FACTIONS["empyreans"].members:
				ally.set_meta("faction_empyrean_crit_turns", 4)
				ally.set_meta("faction_original_crit_rate", ally.stats.crit_rate)
				ally.stats.crit_rate = 1.0

	# 4. АКАДЕМИЯ [1 / 2 / 3]
	var academy_count: int = faction_counts["academy"]
	if academy_count >= 1:
		skill_points = mini(skill_points + 1, CombatConstants.MAX_SKILL_POINTS)
		skill_points_changed.emit(skill_points)
		log_message("Академия [1]: получено +1 ОН на старте боя.")
		
	if academy_count >= 2:
		for ally in allies:
			ally.add_speed_modifier(0.08, 0.0)
			ally.set_meta("faction_academy_spd", true)
	
	# 5. КОНСОЛЬ [2 / 4]
	var console_count: int = faction_counts["console"]
	if console_count >= 2:
		for ally in allies:
			if ally.id in FactionSystem.FACTIONS["console"].members:
				ally.add_speed_modifier(0.10, 0.0)
				ally.set_meta("faction_console_spd", true)
				log_message("Консоль [2]: Скорость %s повышена на +10%%." % ally.display_name)
				
	if console_count >= 4:
		for ally in allies:
			if ally.id in FactionSystem.FACTIONS["console"].members:
				ally.set_meta("faction_console_full_access", true)
				log_message("Консоль [4]: Полный доступ активирован для %s!" % ally.display_name)
		set_console_vectors(get_console_vectors() + 15)
		
	# 6. АНТИМАТЕРИЯ [1 / 2 / 3 / 4]
	var antimatter_count: int = faction_counts.get("antimatter", 0)
	if antimatter_count >= 1:
		add_xaeroh(20)
		log_message("🌌 Антиматерия [1]: Активирован счётчик Xaeroh (+20 ед. на старте).")
		
	# 7. ХРАНИТЕЛИ НЕБЕС [1 / 2 / 4]
	var sg_count: int = faction_counts.get("sky_guardians", 0)
	if sg_count >= 1:
		init_moon_maiden()
		log_message("🌙 Хранители небес [%d]: Призвана Дева луны (базовая скорость 60) на шкале действий!" % sg_count)
		
	# 8. СВЕЧЕНИЕ [2 / 3]
	var rad_count: int = faction_counts.get("radiance", 0)
	if rad_count >= 2:
		log_message("✨ Свечение [%d]: Активирован бонус Звёздного проводника!" % rad_count)

	# 9. ПРЕДВЕСТНИКИ ВОЙНЫ [3]
	var harbingers_count: int = faction_counts.get("harbingers_of_war", 0)
	if harbingers_count >= 3:
		log_message("⚔️ Предвестники войны [3]: Активировано действие «Восстание»! Действия всех противников отложены на 100%, их защита понижена на 60% на 1 ход!")
		for e in enemies:
			if e != null and e.is_alive():
				e.delay_action(100.0)
				apply_def_reduction(e, "Восстание (Предвестники войны)", 0.60, 1)
				notify_debuff_applied(e, null)

	# 10. ПОЖИРАТЕЛИ СВЕТА [1 / 2 / 3 / 4]
	var ld_count: int = faction_counts.get("light_devourers", 0)
	if ld_count >= 1:
		var ld_brk_bonus: float = 0.0
		if ld_count >= 3:
			ld_brk_bonus = 0.40
		elif ld_count >= 2:
			ld_brk_bonus = 0.20
		if ld_brk_bonus > 0.0:
			for ally in allies:
				if is_light_devourers_member(ally):
					ally.set_meta("light_devourers_break_bonus", ld_brk_bonus)
		if ld_count >= 4:
			for e in enemies:
				if e != null:
					e.set_meta("light_devourers_t4_active", true)
		log_message("🌑 Пожиратели света [%d]: Активирована синергия Суперпробития!" % ld_count)

	var satomi_bs := get_satomi_unit()
	if satomi_bs != null and satomi_bs.is_alive():
		SatomiAbilities.apply_battle_start(satomi_bs, self)
	var jeff_ld_bs := get_jeff_light_devourer_unit()
	if jeff_ld_bs != null and jeff_ld_bs.is_alive():
		JeffLightDevourerAbilities.apply_battle_start(jeff_ld_bs, self)
	var mus_ld_bs := get_musienko_light_devourer_unit()
	if mus_ld_bs != null and mus_ld_bs.is_alive():
		MusienkoLightDevourerAbilities.apply_battle_start(mus_ld_bs, self)
	var naama_ld_bs := get_naama_light_devourer_unit()
	if naama_ld_bs != null and naama_ld_bs.is_alive():
		NaamaLightDevourerAbilities.apply_battle_start(naama_ld_bs, self)
	var emp_dot_bs := EmpyreanSpiritDotsevaBoss.get_boss_unit(self)
	if emp_dot_bs != null and emp_dot_bs.is_alive():
		EmpyreanSpiritDotsevaBoss.on_battle_start(emp_dot_bs, self)

	var sara_h_bs := get_sara_harbinger_unit()
	if sara_h_bs != null and sara_h_bs.is_alive() and sara_h_bs.eidolon >= 2:
		sara_h_bs.set_meta("sara_immersion_stacks", 30)
		sara_h_bs.stats.crit_rate += 0.20
		sara_h_bs.energy = minf(sara_h_bs.max_energy, sara_h_bs.energy + 180.0)
		unit_updated.emit(sara_h_bs)
		log_message("🌊 [Э2] Сара • Предвестница войны начинает бой с 30 уровнями Погружения и 75%% энергии (+180 ед.)!")
		if sara_h_bs.eidolon >= 1:
			log_message("🌊 [Э1] 30 уровней Погружения: Крит. шанс других союзников +20%%, Крит. урон отряда +60%%!")

# --- ИНТЕГРАЦИЯ РЕЖИМА «ЧИСТЫЙ ВЫМЫСЕЛ» (PURE FICTION) ---

func _setup_pure_fiction_battle() -> void:
	var f_num := 1
	if battle_mode.begins_with("pure_fiction_"):
		f_num = int(battle_mode.trim_prefix("pure_fiction_"))
	pure_fiction_floor = f_num
	pure_fiction_half = 1
	pure_fiction_wave = 1
	pure_fiction_total_waves = 3
	pure_fiction_wave_reserve_pool = PureFictionManager.WAVE1_RESERVE_COUNT
	pure_fiction_score_half1 = 0
	pure_fiction_score_half2 = 0
	pure_fiction_current_score = 0
	pure_fiction_boss_hp_score_awarded = 0.0
	pure_fiction_boss_unit = null
	pure_fiction_grit = 0
	pure_fiction_is_surge = false
	pure_fiction_surge_actions_remaining = 0
	pure_fiction_surge_av_remaining = 0.0
	pure_fiction_dot_buff_stacks = 0
	pure_fiction_cacophony_1 = TeamConfig.pure_fiction_cacophony_1
	pure_fiction_cacophony_2 = TeamConfig.pure_fiction_cacophony_2
	pure_fiction_active_cacophony = pure_fiction_cacophony_1
	is_waiting_for_pure_fiction_half2 = false

	enemies.clear()
	var initial_enemies := PureFictionManager.get_wave_enemies(pure_fiction_floor, 1, 1)
	for e in initial_enemies:
		enemies.append(e)

	pure_fiction_grit_changed.emit(pure_fiction_grit, false)
	pure_fiction_score_changed.emit(pure_fiction_current_score, PureFictionManager.MAX_SCORE_PER_HALF)
	log_message("⚔ Запуск режима «Чистый вымысел»: Этаж %d | Половина 1/2" % pure_fiction_floor)

func setup_pure_fiction_team2(team2_data: Array, cacophony: String, initiator_id: String) -> void:
	is_waiting_for_pure_fiction_half2 = false
	pure_fiction_half = 2
	pure_fiction_wave = 1
	pure_fiction_wave_reserve_pool = PureFictionManager.WAVE1_RESERVE_COUNT
	pure_fiction_current_score = 0
	pure_fiction_boss_hp_score_awarded = 0.0
	pure_fiction_boss_unit = null
	pure_fiction_active_cacophony = cacophony if not cacophony.is_empty() else pure_fiction_cacophony_2
	pure_fiction_grit = 0
	pure_fiction_is_surge = false
	pure_fiction_surge_actions_remaining = 0
	pure_fiction_surge_av_remaining = 0.0
	pure_fiction_dot_buff_stacks = 0

	allies.clear()
	enemies.clear()
	memosprites.clear()
	sanguinia_summons.clear()
	accumulated_av = 0.0
	current_unit = null
	skill_points = 3
	skill_points_changed.emit(skill_points)
	ult_queue.clear()
	_is_processing_ult_queue = false
	active_ult_unit = null
	action_hit_enemies.clear()
	dark_seal_holder = null
	arya_active = false
	arya_remaining = 0.0
	damage_tracker.clear()
	memosprite_damage_tracker.clear()
	sara_e4_used = false

	remove_meta("active_factions")
	set_xaeroh(0)
	set_meta("antimatter_inverted", false)
	set_console_vectors(0)
	remove_meta("moon_maiden")
	remove_meta("moon_maiden_unit")
	for m_key in ["rimes_duel", "rimes_duel_active", "shoji_swan_active_viruses", "joan_spirit_ult_queued"]:
		if has_meta(m_key):
			remove_meta(m_key)

	for member in team2_data:
		var unit: CombatUnit = _create_ally_by_id(member.get("id", ""), int(member.get("eidolon", 0)))
		if unit:
			unit.slot_index = allies.size()
			unit.set_meta("light_cone_id", member.get("light_cone", ""))
			unit.display_name = SkinRegistry.get_display_name(unit.id, unit.display_name)
			var relics_data: Dictionary = member.get("relics", {})
			_apply_relic_effects(unit, relics_data)
			allies.append(unit)

	for ally in allies:
		_apply_ally_traces_and_cones(ally)

	_apply_faction_synergies()

	enemies = PureFictionManager.get_wave_enemies(pure_fiction_floor, 1, 2)
	for enemy_unit in enemies:
		_apply_admin_enemy_hp_multiplier(enemy_unit)
		enemy_unit.set_meta("base_hp_original", enemy_unit.stats.max_hp)
		enemy_unit.set_meta("base_atk_original", enemy_unit.stats.atk)
		enemy_unit.set_meta("base_def_original", enemy_unit.stats.def)
		enemy_unit.set_meta("base_spd_original", enemy_unit.stats.spd)
		enemy_unit.recalculate_action_value()

	for ally in allies:
		ally.recalculate_action_value()

	var eff_init: String = initiator_id if not initiator_id.is_empty() else (allies[0].id if not allies.is_empty() else "")
	_apply_all_techniques(eff_init)

	pure_fiction_grit_changed.emit(pure_fiction_grit, false)
	pure_fiction_score_changed.emit(pure_fiction_current_score, PureFictionManager.MAX_SCORE_PER_HALF)
	log_message("⚔ Отряд 2 Чистого вымысла вступает в бой! Половина 2/2 | Волна 1/3")

	phase = Phase.RUNNING
	enemies_reshuffled.emit()
	action_order_changed.emit()
	if not allies.is_empty():
		turn_started.emit(allies[0])
	_advance_to_next_turn()

func add_pure_fiction_grit(amount: int) -> void:
	if not battle_mode.begins_with("pure_fiction_") or pure_fiction_is_surge:
		return
	pure_fiction_grit = mini(PureFictionManager.MAX_GRIT, pure_fiction_grit + amount)
	pure_fiction_grit_changed.emit(pure_fiction_grit, false)
	log_message("🔥 Боевой дух: %d / %d (+%d)" % [pure_fiction_grit, PureFictionManager.MAX_GRIT, amount])
	if pure_fiction_grit >= PureFictionManager.MAX_GRIT:
		trigger_pure_fiction_surge()

func trigger_pure_fiction_surge() -> void:
	if pure_fiction_is_surge:
		return
	pure_fiction_is_surge = true
	pure_fiction_surge_av_remaining = PureFictionManager.SURGE_DURATION_AV
	pure_fiction_surge_actions_remaining = 0
	pure_fiction_grit = PureFictionManager.MAX_GRIT
	pure_fiction_grit_changed.emit(pure_fiction_grit, true)
	pure_fiction_surge_triggered.emit()
	log_message("💥 АКТИВИРОВАН «ВСПЛЕСК БОЕВОГО ДУХА»!")
	log_message("  ↳ Длительность: 100 единиц действия (AV)!")
	log_message("  ↳ Продвижение всех союзников на 100%!")
	log_message("  ↳ Получаемый противниками урон повышен на 50%!")

	for ally in allies:
		if ally and ally.is_alive():
			ally.action_value = 0.0
	if current_unit != null and current_unit.is_ally:
		current_unit.set_meta("pure_fiction_surge_advance_pending", true)
	action_order_changed.emit()

	match pure_fiction_active_cacophony:
		"potential":
			if not allies.is_empty() and allies[0] and allies[0].is_alive():
				allies[0].energy = allies[0].max_energy
				allies[0].energy_changed.emit(allies[0])
				log_message("⚡ Какофония «Потенциал»: Сверхспособность %s активирована!" % allies[0].display_name)
				unit_updated.emit(allies[0])
		"empathy":
			for ally in allies:
				if ally and ally.is_alive():
					var bonus := ally.stats.max_hp * 0.30
					ally.stats.max_hp += bonus
					ally.stats.hp += bonus
					ally.set_meta("pure_fiction_empathy_bonus", bonus)
					unit_updated.emit(ally)
			log_message("🛡 Какофония «Эмпатия»: Макс. ХП союзников +30%, входящий урон распределяется поровну!")
		"exposition":
			pure_fiction_dot_buff_stacks = 0
			log_message("🩸 Какофония «Экспозиция»: Периодический урон игнорирует 20% сопротивлений цели!")

func _end_pure_fiction_surge() -> void:
	pure_fiction_is_surge = false
	pure_fiction_grit = 0
	pure_fiction_surge_av_remaining = 0.0
	pure_fiction_surge_actions_remaining = 0
	if pure_fiction_active_cacophony == "empathy":
		for ally in allies:
			if ally and ally.has_meta("pure_fiction_empathy_bonus"):
				var bonus: float = float(ally.get_meta("pure_fiction_empathy_bonus", 0.0))
				ally.remove_meta("pure_fiction_empathy_bonus")
				ally.stats.max_hp = maxf(1.0, ally.stats.max_hp - bonus)
				ally.stats.hp = minf(ally.stats.hp, ally.stats.max_hp)
				unit_updated.emit(ally)
	pure_fiction_dot_buff_stacks = 0
	pure_fiction_grit_changed.emit(pure_fiction_grit, false)
	action_order_changed.emit()
	log_message("💨 Всплеск боевого духа завершился.")

func _process_pure_fiction_skill_attack(attacker: CombatUnit) -> void:
	if not battle_mode.begins_with("pure_fiction_"):
		return
	if attacker == null or not attacker.is_ally:
		return

	var hits_count := action_hit_enemies.size()
	var grit_to_add: int = (hits_count * PureFictionManager.GRIT_PER_HIT_SKILL) if hits_count > 0 else PureFictionManager.GRIT_PER_HIT_SKILL
	add_pure_fiction_grit(grit_to_add)

	if action_hit_enemies.is_empty():
		return

	var fixed_dmg := PureFictionManager.get_fixed_damage_amount(pure_fiction_floor, pure_fiction_is_surge)
	var targets_to_deal: Array[CombatUnit] = []
	if pure_fiction_is_surge:
		for enemy in action_hit_enemies:
			if enemy and enemy.is_alive() and not enemy in targets_to_deal:
				targets_to_deal.append(enemy)
			var adjacent := get_adjacent_enemies(enemy)
			for adj in adjacent:
				if adj and adj.is_alive() and not adj in targets_to_deal:
					targets_to_deal.append(adj)
		if not targets_to_deal.is_empty():
			log_message("💥 Всплеск боевого духа: дополнительный фиксированный урон (%d) по целям и соседям!" % int(fixed_dmg))
	else:
		for enemy in action_hit_enemies:
			if enemy and enemy.is_alive() and not enemy in targets_to_deal:
				targets_to_deal.append(enemy)
		if not targets_to_deal.is_empty():
			log_message("🌊 Мощный прилив: дополнительный фиксированный урон (%d) по атакованным целям!" % int(fixed_dmg))

	for t in targets_to_deal:
		deal_damage(t, fixed_dmg, attacker, attacker.element, false, "True Damage")

func add_pure_fiction_kill_score(is_boss: bool = false, is_elite: bool = false) -> void:
	if not battle_mode.begins_with("pure_fiction_"):
		return
	if is_boss:
		var remain_boss_score := PureFictionManager.SCORE_WAVE3_BOSS_MAX - int(pure_fiction_boss_hp_score_awarded)
		if remain_boss_score > 0:
			pure_fiction_current_score = mini(PureFictionManager.MAX_SCORE_PER_HALF, pure_fiction_current_score + remain_boss_score)
			pure_fiction_boss_hp_score_awarded = float(PureFictionManager.SCORE_WAVE3_BOSS_MAX)
			pure_fiction_score_changed.emit(pure_fiction_current_score, PureFictionManager.MAX_SCORE_PER_HALF)
		return

	if pure_fiction_wave == 1:
		pure_fiction_current_score = mini(10000, pure_fiction_current_score + PureFictionManager.SCORE_WAVE1_KILL)
	elif pure_fiction_wave == 2:
		var pts := PureFictionManager.SCORE_WAVE2_ELITE_KILL if is_elite else PureFictionManager.SCORE_WAVE2_MINION_KILL
		pure_fiction_current_score = mini(20000, pure_fiction_current_score + pts)
	else:
		pure_fiction_current_score = mini(PureFictionManager.MAX_SCORE_PER_HALF, pure_fiction_current_score + PureFictionManager.SCORE_WAVE3_MINION_KILL)
	pure_fiction_score_changed.emit(pure_fiction_current_score, PureFictionManager.MAX_SCORE_PER_HALF)

func _end_pure_fiction_half(reason: String) -> void:
	if is_waiting_for_pure_fiction_half2:
		return
	if pure_fiction_half == 1:
		pure_fiction_score_half1 = pure_fiction_current_score
		is_waiting_for_pure_fiction_half2 = true
		log_message("🎉 Половина 1 Чистого вымысла завершена (%s)! Набрано очков: %d / %d" % [
			reason, pure_fiction_score_half1, PureFictionManager.MAX_SCORE_PER_HALF
		])
		pure_fiction_half1_cleared.emit(pure_fiction_score_half1)
	else:
		pure_fiction_score_half2 = pure_fiction_current_score
		var total_score: int = pure_fiction_score_half1 + pure_fiction_score_half2
		var stars := PureFictionManager.calculate_stars(total_score)

		var old_stars: int = TeamConfig.get_pure_fiction_floor_stars(pure_fiction_floor)
		if stars > old_stars:
			TeamConfig.pure_fiction_stars["floor_%d" % pure_fiction_floor] = stars
			TeamConfig.pure_fiction_stars[str(pure_fiction_floor)] = stars
		elif not TeamConfig.pure_fiction_stars.has("floor_%d" % pure_fiction_floor):
			TeamConfig.pure_fiction_stars["floor_%d" % pure_fiction_floor] = stars
			TeamConfig.pure_fiction_stars[str(pure_fiction_floor)] = stars

		TeamConfig.pure_fiction_scores[str(pure_fiction_floor)] = {
			"half1": pure_fiction_score_half1,
			"half2": pure_fiction_score_half2,
			"total": total_score
		}

		if stars >= 1 and pure_fiction_floor < 4 and TeamConfig.pure_fiction_unlocked_floor < pure_fiction_floor + 1:
			TeamConfig.pure_fiction_unlocked_floor = pure_fiction_floor + 1

		TeamConfig.save_game()

		phase = Phase.VICTORY
		log_message("🏆 Чистый вымысел Этап %d завершён! Очки: %d + %d = %d (Звёзд: %d★)" % [
			pure_fiction_floor, pure_fiction_score_half1, pure_fiction_score_half2, total_score, stars
		])
		battle_ended.emit(total_score >= 40000)
