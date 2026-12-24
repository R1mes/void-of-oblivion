class_name CombatUnit
extends RefCounted

signal hp_changed(unit: CombatUnit)
signal energy_changed(unit: CombatUnit)
signal died(unit: CombatUnit)

var id: String = ""
var display_name: String = ""
var element: CombatConstants.Element = CombatConstants.Element.PHYSICAL
var path: CombatConstants.Path = CombatConstants.Path.HUNT
var is_ally: bool = true
var is_elite: bool = false

var stats: CombatStats = CombatStats.new()
var statuses: StatusEffects = StatusEffects.new()

var energy: float = 0.0
var action_value: float = -1.0
var base_action_value: float = 100.0
var _av_initialized: bool = false

var max_toughness: float = 0.0
var toughness: float = 0.0
var weaknesses: Array = []

var eidolon: int = 0
var slot_index: int = 0
var max_energy: float = CombatConstants.MAX_ENERGY

var _base_spd: float = 100.0

func _init() -> void:
	statuses.owner_ref = weakref(self)

func setup_from_template(template: Dictionary) -> void:
	id = template.get("id", id)
	display_name = template.get("name", display_name)
	element = template.get("element", element)
	path = template.get("path", path)
	is_ally = template.get("is_ally", is_ally)
	is_elite = template.get("is_elite", false)
	eidolon = template.get("eidolon", 0)
	max_energy = template.get("max_energy", CombatConstants.MAX_ENERGY)

	var s: Dictionary = template.get("stats", {})
	stats.max_hp = s.get("hp", stats.max_hp)
	stats.hp = stats.max_hp
	stats.atk = s.get("atk", stats.atk)
	stats.def = s.get("def", stats.def)
	stats.spd = s.get("spd", stats.spd)
	stats.crit_rate = s.get("crit_rate", stats.crit_rate)
	stats.crit_dmg = s.get("crit_dmg", stats.crit_dmg)
	stats.effect_hit_rate = s.get("effect_hit_rate", stats.effect_hit_rate)
	stats.break_effect = s.get("break_effect", stats.break_effect)
	stats.weakness_efficiency = s.get("weakness_efficiency", stats.weakness_efficiency)
	stats.damage_bonus = s.get("damage_bonus", stats.damage_bonus)
	stats.effect_res = s.get("effect_res", stats.effect_res)

	_base_spd = stats.spd
	if template.has("toughness"):
		max_toughness = template.toughness
		toughness = max_toughness
	if template.has("weaknesses"):
		weaknesses = template.weaknesses.duplicate()

	recalculate_action_value()

func recalculate_action_value() -> void:
	var spd := stats.get_effective_spd()
	base_action_value = CombatConstants.AV_BASE / spd
	if not _av_initialized or action_value < 0.0:
		action_value = base_action_value
		_av_initialized = true

func on_speed_changed(old_spd: float, new_spd: float) -> void:
	if new_spd <= 0.0 or old_spd <= 0.0:
		return
	action_value *= old_spd / new_spd
	base_action_value = CombatConstants.AV_BASE / new_spd

func advance_action(percent: float) -> void:
	action_value = maxf(action_value - base_action_value * percent / 100.0, 0.0)

func delay_action(percent: float) -> void:
	action_value += base_action_value * percent / 100.0
	set_meta("action_delay_total", float(get_meta("action_delay_total", 0.0)) + percent)
	set_meta("action_delay_count", int(get_meta("action_delay_count", 0)) + 1)

func has_heavy_cc_or_delay() -> bool:
	var skips: int = int(get_meta("cc_turn_skipped_count", 0))
	var delays: float = float(get_meta("action_delay_total", 0.0))
	var delay_count: int = int(get_meta("action_delay_count", 0))
	var brokens: int = int(get_meta("broken_delay_count", 0))
	return skips >= 1 or delays >= 35.0 or delay_count >= 2 or brokens >= 1

func consume_heavy_cc_or_delay() -> bool:
	var triggered: bool = has_heavy_cc_or_delay()
	set_meta("cc_turn_skipped_count", 0)
	set_meta("action_delay_total", 0.0)
	set_meta("action_delay_count", 0)
	set_meta("broken_delay_count", 0)
	return triggered

func force_immediate_turn() -> void:
	action_value = 0.0

func reset_action_value() -> void:
	action_value = base_action_value

func gain_energy(amount: float) -> void:
	energy = minf(energy + amount, max_energy)
	energy_changed.emit(self)

func add_energy(amount: float) -> void:
	gain_energy(amount)

func spend_energy(amount: float) -> bool:
	if energy < amount:
		return false
	energy -= amount
	energy_changed.emit(self)
	return true

func apply_damage(amount: float) -> float:
	if bool(get_meta("server_landlord_active", false)):
		stats.hp -= amount
		hp_changed.emit(self)
		return amount
	var dealt := stats.take_damage(amount)
	hp_changed.emit(self)
	if not stats.is_alive():
		died.emit(self)
	return dealt

func heal(amount: float) -> float:
	var effective_max: float = stats.max_hp
	if has_meta("wither_reduced_pct"):
		var red: float = float(get_meta("wither_reduced_pct", 0.0))
		effective_max = stats.max_hp * (1.0 - red)
	var before := stats.hp
	stats.hp = minf(stats.hp + amount, effective_max)
	var healed := stats.hp - before
	hp_changed.emit(self)
	return healed

func is_alive() -> bool:
	if bool(get_meta("server_landlord_active", false)):
		return true
	return stats.is_alive()

func get_hp_ratio() -> float:
	if stats.max_hp <= 0.0:
		return 0.0
	return stats.hp / stats.max_hp

func get_toughness_ratio() -> float:
	if max_toughness <= 0.0:
		return 0.0
	return toughness / max_toughness

func get_effective_be() -> float:
	var be := stats.break_effect
	if has_meta("milena_be_buff"):
		be += float(get_meta("milena_be_buff", 0.0))
	if has_meta("lenskaya_ult_be_turns") and int(get_meta("lenskaya_ult_be_turns", 0)) > 0:
		be += float(get_meta("lenskaya_ult_be_buff", 0.40))
	if has_meta("lenskaya_trace2_be_turns") and int(get_meta("lenskaya_trace2_be_turns", 0)) > 0:
		be += float(get_meta("lenskaya_trace2_be_buff", 0.40))
	if has_meta("solo_dinner_be_turns") and int(get_meta("solo_dinner_be_turns", 0)) > 0:
		be += float(get_meta("solo_dinner_be_buff", 0.20))
	if has_meta("wdg_be_buff_turns") and int(get_meta("wdg_be_buff_turns", 0)) > 0:
		be += 0.24
	if id == "satomi" and bool(get_meta("satomi_antimatter_burst", false)):
		be += 0.70
	if id == "musienko_light_devourer":
		if int(get_meta("musienko_ld_zone_turns", 0)) > 0:
			be += 0.60
		# Талант: весь крит. урон конвертируется в ЭП в соотношении 1/3 (0.333% ЭП за 1% КУ)
		var m_cd: float = maxf(0.0, stats.get_effective_crit_dmg(statuses))
		if has_meta("antimatter_crit_dmg_turns") and int(get_meta("antimatter_crit_dmg_turns", 0)) > 0:
			m_cd += float(get_meta("antimatter_crit_dmg_bonus", 0.0))
		if has_meta("musienko_ld_external_cd_buff"):
			m_cd += float(get_meta("musienko_ld_external_cd_buff", 0.0))
		be += m_cd / 3.0
	if has_meta("jeff_ld_e4_be_turns") and int(get_meta("jeff_ld_e4_be_turns", 0)) > 0:
		be += float(get_meta("jeff_ld_e4_be_buff", 0.40))
	if int(get_meta("naama_ld_q_turns", 0)) > 0:
		be += float(get_meta("naama_ld_q_be_val", 0.0))
	if int(get_meta("naama_ld_lord_turns", 0)) > 0:
		be += float(get_meta("naama_ld_lord_be_val", 0.0))
	if int(get_meta("danil_ld_talent_be_turns", 0)) > 0:
		be += 0.35
	if float(get_meta("danil_ld_trace3_be_val", 0.0)) > 0.0 and int(get_meta("danil_ld_marshal_turns", 0)) > 0:
		be += float(get_meta("danil_ld_trace3_be_val", 0.0))
	if has_meta("empyrean_dotseva_be_buff_turns") and int(get_meta("empyrean_dotseva_be_buff_turns", 0)) > 0:
		be += float(get_meta("empyrean_dotseva_be_buff_val", 0.35))
	if id == "jeff_light_devourer" and has_meta("jeff_ld_listener_unit"):
		var listener_u = get_meta("jeff_ld_listener_unit")
		if listener_u is CombatUnit and listener_u.is_alive() and bool(listener_u.get_meta("jeff_ld_listener", false)):
			var listener_be: float = be if listener_u == self else listener_u.get_effective_be()
			be += listener_be * 0.20
	if has_meta("has_set_ruins_hq"):
		if stats.get_effective_spd() >= 145.0:
			be += 0.20
	if id == "kiki_memosprite" or bool(get_meta("is_kiki", false)):
		# Стаки «Проводник света»: +20% за уровень (до 3 стаков)
		var lc_stacks: int = int(get_meta("light_conduit_stacks", 0))
		be += float(lc_stacks) * 0.20
		# След 3: За каждые 10 единиц СА Кики, превышающие 1800, ЭП +0.8%
		var cur_atk := stats.get_effective_atk(statuses)
		if cur_atk > 1800.0:
			var excess_atk: float = cur_atk - 1800.0
			var steps: float = floorf(excess_atk / 10.0)
			be += steps * 0.008
	return be

func add_speed_modifier(pct: float, flat: float) -> void:
	var old_spd := stats.get_effective_spd()
	
	var current_pct := float(stats.get_meta("spd_pct_bonus", 0.0))
	var current_flat := float(stats.get_meta("spd_flat_bonus", 0.0))
	
	stats.set_meta("spd_pct_bonus", current_pct + pct)
	stats.set_meta("spd_flat_bonus", current_flat + flat)
	
	var new_spd := stats.get_effective_spd()
	if old_spd != new_spd:
		on_speed_changed(old_spd, new_spd)

func remove_speed_modifier(pct: float, flat: float) -> void:
	var old_spd := stats.get_effective_spd()
	
	var current_pct := float(stats.get_meta("spd_pct_bonus", 0.0))
	var current_flat := float(stats.get_meta("spd_flat_bonus", 0.0))
	
	stats.set_meta("spd_pct_bonus", current_pct - pct)
	stats.set_meta("spd_flat_bonus", current_flat - flat)
	
	var new_spd := stats.get_effective_spd()
	if old_spd != new_spd:
		on_speed_changed(old_spd, new_spd)

func add_shield(amount: float, turns: int = 2, source_name: String = "Щит") -> void:
	if has_meta("anomaly_heal_shield_mult"):
		amount *= float(get_meta("anomaly_heal_shield_mult", 1.0))
	var cur_val: float = float(get_meta("shield_value", 0.0))
	set_meta("shield_value", cur_val + amount)
	set_meta("shield_turns", maxi(int(get_meta("shield_turns", 0)), turns))
	set_meta("shield_source", source_name)
	set_meta("shield_skip_tick", true)
