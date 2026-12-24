class_name BattleRecorder
extends RefCounted

## Модульный рекордер ручных ротаций для анализа и улучшения AutoBattleAI.
## Активируется только при TeamConfig.record_battle_replays == true.
## Сохраняет компактный JSON в user://replays/last_battle.json и архив (до 20 последних боёв).

const REPLAYS_DIR := "user://replays"
const LAST_REPLAY_PATH := "user://replays/last_battle.json"
const MAX_ARCHIVED_REPLAYS := 20

var _bm: Node = null
var _auto_ai = null
var _active: bool = false
var _saved: bool = false
var _data: Dictionary = {}
var _current_step: Dictionary = {}
var _damage_by_ally: Dictionary = {}
var _diff_count: int = 0

func begin_battle(bm: Node) -> void:
	_bm = bm
	_saved = false
	_current_step = {}
	_damage_by_ally = {}
	_diff_count = 0
	_active = (bm != null and TeamConfig.record_battle_replays)
	if not _active:
		return

	if not bm.battle_ended.is_connected(_on_battle_ended):
		bm.battle_ended.connect(_on_battle_ended)

	var dt := Time.get_datetime_dict_from_system()
	var ts := "%04d-%02d-%02d %02d:%02d:%02d" % [dt.year, dt.month, dt.day, dt.hour, dt.minute, dt.second]
	_data = {
		"version": 1,
		"timestamp": ts,
		"battle_mode": bm.battle_mode,
		"admin_enemy_hp_mult": TeamConfig.admin_enemy_hp_multiplier if TeamConfig.is_admin_battle else 1.0,
		"allies": [],
		"enemies_initial": [],
		"steps": [],
		"summary": {},
	}
	_capture_initial_roster()

func _capture_initial_roster() -> void:
	if not _active or _bm == null:
		return
	var allies_arr: Array = []
	for a in _bm.allies:
		if a == null:
			continue
		allies_arr.append({
			"id": a.id,
			"name": a.display_name,
			"slot": a.slot_index,
			"eidolon": a.eidolon,
			"light_cone": String(a.get_meta("light_cone_id", "")),
			"hp": int(round(a.stats.max_hp)),
			"atk": int(round(a.stats.atk)),
			"def": int(round(a.stats.def)),
			"spd": snappedf(a.stats.spd, 0.1),
			"crit_rate": snappedf(a.stats.crit_rate * 100.0, 0.1),
			"crit_dmg": snappedf(a.stats.crit_dmg * 100.0, 0.1),
			"break_effect": snappedf(a.stats.break_effect * 100.0, 0.1),
		})
	_data["allies"] = allies_arr
	_capture_enemies_if_empty()

func _capture_enemies_if_empty() -> void:
	if not _active or _bm == null:
		return
	if not (_data.get("enemies_initial", []) as Array).is_empty():
		return
	var enemies_arr: Array = []
	for e in _bm.enemies:
		if e == null:
			continue
		enemies_arr.append({
			"id": e.id,
			"name": e.display_name,
			"slot": e.slot_index,
			"max_hp": int(round(e.stats.max_hp)),
			"max_toughness": snappedf(e.max_toughness, 0.1),
			"is_elite": e.is_elite,
			"is_boss": bool(e.get_meta("is_boss", false)),
		})
	_data["enemies_initial"] = enemies_arr

func record_player_action(actor: CombatUnit, action: String, target: CombatUnit) -> void:
	if not _active or _bm == null or actor == null:
		return
	_capture_enemies_if_empty()

	var steps: Array = _data["steps"]
	var ai_cmp := _evaluate_auto_ai_shadow(actor, action, target)
	if bool(ai_cmp.get("differs", false)):
		_diff_count += 1

	var step_entry := {
		"n": steps.size() + 1,
		"av": snappedf(_bm.accumulated_av, 0.1),
		"cycle": _bm.get_current_cycles() if _bm.has_method("get_current_cycles") else 0,
		"sp": _bm.skill_points,
		"xaeroh": _bm.get_xaeroh() if _bm.has_method("get_xaeroh") else 0,
		"is_auto": TeamConfig.battle_auto_enabled,
		"actor": {
			"id": actor.id,
			"name": actor.display_name,
			"hp_pct": snappedf((actor.stats.hp / maxf(actor.stats.max_hp, 1.0)) * 100.0, 0.1),
			"energy": snappedf(actor.energy, 0.1),
			"max_energy": snappedf(actor.max_energy, 0.1),
			"state": _extract_unit_state(actor),
		},
		"action": action,
		"target": _snapshot_target(target),
		"auto_ai_would_do": ai_cmp,
		"dmg_dealt": 0,
	}
	steps.append(step_entry)
	_current_step = step_entry

func record_damage(attacker: CombatUnit, target: CombatUnit, dealt: float) -> void:
	if not _active or dealt <= 0.0:
		return
	if target != null and not target.is_ally:
		if not _current_step.is_empty():
			_current_step["dmg_dealt"] = int(_current_step.get("dmg_dealt", 0)) + int(round(dealt))
		if attacker != null and attacker.is_ally:
			var key := attacker.id
			if attacker is Memosprite and (attacker as Memosprite).owner != null:
				key = (attacker as Memosprite).owner.id
			_damage_by_ally[key] = int(_damage_by_ally.get(key, 0)) + int(round(dealt))

func _evaluate_auto_ai_shadow(actor: CombatUnit, player_action: String, player_target: CombatUnit) -> Dictionary:
	if _auto_ai == null:
		_auto_ai = load("res://scripts/combat/auto_battle/auto_battle_ai.gd")
	var p_tgt_id := player_target.id if player_target != null else ""
	if player_action == "ultimate":
		var prev_e := actor.energy
		if actor.max_energy > 0.0 and actor.energy < actor.max_energy:
			actor.energy = actor.max_energy
		var would_cast: bool = _auto_ai.should_cast_ultimate(actor, _bm)
		actor.energy = prev_e
		var ai_tgt: CombatUnit = _auto_ai.pick_ultimate_target(actor, _bm)
		var ai_tgt_id := ai_tgt.id if ai_tgt != null else ""
		var differs := (not would_cast) or (p_tgt_id != "" and ai_tgt_id != "" and p_tgt_id != ai_tgt_id)
		return {
			"should_cast": would_cast,
			"target_id": ai_tgt_id,
			"differs": differs,
		}
	if player_action == "chorus":
		return {
			"should_cast": _auto_ai.should_activate_chorus(_bm),
			"differs": false,
		}
	var dec: Dictionary = _auto_ai.decide_turn_action(actor, _bm)
	var ai_act := String(dec.get("action", "basic"))
	var ai_tgt: CombatUnit = dec.get("target", null)
	var ai_tgt_id := ai_tgt.id if ai_tgt != null else ""
	var differs := (ai_act != player_action) or (p_tgt_id != "" and ai_tgt_id != "" and p_tgt_id != ai_tgt_id)
	return {
		"action": ai_act,
		"target_id": ai_tgt_id,
		"differs": differs,
	}

func _snapshot_target(target: CombatUnit) -> Dictionary:
	if target == null:
		return {}
	var d := {
		"id": target.id,
		"name": target.display_name,
		"slot": target.slot_index,
		"is_ally": target.is_ally,
		"hp_pct": snappedf((target.stats.hp / maxf(target.stats.max_hp, 1.0)) * 100.0, 0.1),
	}
	if not target.is_ally:
		d["toughness"] = snappedf(target.toughness, 0.1)
		d["max_toughness"] = snappedf(target.max_toughness, 0.1)
		d["exo_toughness"] = snappedf(float(target.get_meta("exo_toughness", 0.0)), 0.1)
		d["broken"] = bool(target.statuses != null and target.statuses.toughness_broken)
		d["phase"] = int(target.get_meta("phase", 1))
	return d

func _extract_unit_state(u: CombatUnit) -> Dictionary:
	var out: Dictionary = {}
	if u == null:
		return out
	var ignored_prefixes := ["light_cone_", "relic_", "cached_", "ui_", "vfx_", "splash_", "is_casting_", "current_hit_"]
	for k in u.get_meta_list():
		var ks := String(k)
		var skip := false
		for pref in ignored_prefixes:
			if ks.begins_with(pref):
				skip = true
				break
		if skip:
			continue
		var val = u.get_meta(k)
		var t := typeof(val)
		if t == TYPE_INT and int(val) != 0:
			out[ks] = int(val)
		elif t == TYPE_FLOAT and absf(float(val)) > 0.001:
			out[ks] = snappedf(float(val), 0.01)
		elif t == TYPE_BOOL and bool(val):
			out[ks] = true
		elif t == TYPE_STRING and String(val) != "" and String(val).length() <= 32:
			out[ks] = String(val)
	return out

func _on_battle_ended(victory: bool) -> void:
	if not _active or _saved or _bm == null:
		return
	_saved = true

	var total_dmg := 0
	for v in _damage_by_ally.values():
		total_dmg += int(v)

	var alive_allies := 0
	for a in _bm.allies:
		if a != null and a.is_alive():
			alive_allies += 1

	_data["summary"] = {
		"outcome": "VICTORY" if victory else "DEFEAT",
		"final_av": snappedf(_bm.accumulated_av, 0.1),
		"cycles": _bm.get_current_cycles() if _bm.has_method("get_current_cycles") else 0,
		"total_steps": (_data["steps"] as Array).size(),
		"ai_diffs": _diff_count,
		"alive_allies": alive_allies,
		"total_damage": total_dmg,
		"damage_by_ally": _damage_by_ally,
	}

	_save_to_disk()

func _save_to_disk() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(REPLAYS_DIR))
	var json_str := JSON.stringify(_data, "\t")

	var f_last := FileAccess.open(LAST_REPLAY_PATH, FileAccess.WRITE)
	if f_last != null:
		f_last.store_string(json_str)
		f_last.close()

	var dt := Time.get_datetime_dict_from_system()
	var mode_safe := String(_data.get("battle_mode", "battle")).replace("/", "_").replace(" ", "_")
	var archive_name := "replay_%04d%02d%02d_%02d%02d%02d_%s.json" % [
		dt.year, dt.month, dt.day, dt.hour, dt.minute, dt.second, mode_safe
	]
	var archive_path := "%s/%s" % [REPLAYS_DIR, archive_name]
	var f_arch := FileAccess.open(archive_path, FileAccess.WRITE)
	if f_arch != null:
		f_arch.store_string(json_str)
		f_arch.close()

	_prune_old_replays()

	if _bm != null:
		var abs_path := ProjectSettings.globalize_path(LAST_REPLAY_PATH)
		_bm.log_message("🎬 [Запись ротации] Бой сохранён (%d ходов, %d отличий от Автобоя) -> %s" % [
			(_data["steps"] as Array).size(),
			_diff_count,
			abs_path,
		])

func _prune_old_replays() -> void:
	var dir := DirAccess.open(REPLAYS_DIR)
	if dir == null:
		return
	var files: Array[String] = []
	dir.list_dir_begin()
	var fn := dir.get_next()
	while fn != "":
		if not dir.current_is_dir() and fn.begins_with("replay_") and fn.ends_with(".json"):
			files.append(fn)
		fn = dir.get_next()
	dir.list_dir_end()
	if files.size() <= MAX_ARCHIVED_REPLAYS:
		return
	files.sort()
	var to_remove := files.size() - MAX_ARCHIVED_REPLAYS
	for i in range(to_remove):
		dir.remove(files[i])
