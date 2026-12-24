class_name DailyQuestManager
extends RefCounted

## Менеджер Ежедневных Заданий.
## Обновляется каждый день в 06:00 (GMT+3) / 03:00 (UTC).
## Игрок получает 3 задания. За каждое 1 крутка (Звёздный блеск). За все 3 — бонус +3 крутки.

const SECONDS_IN_DAY: int = 86400
# Смещение: 06:00 GMT+3 соответствует 03:00 UTC (3 * 3600 = 10800 секунд)
const RESET_OFFSET_SECONDS: int = 10800

const TASK_DUNGEONS: String = "dungeons"
const TASK_ENEMIES: String = "enemies"
const TASK_MEMORY: String = "memory"
const TASK_PARKOUR: String = "parkour"
const TASK_CAMPAIGN_OR_ASSIMILATION: String = "campaign_or_assimilation"

static func get_now_unix() -> int:
	var offset: int = 0
	if Engine.has_singleton("NetworkManager"):
		var net = Engine.get_singleton("NetworkManager")
		if net != null and net.get("server_time_offset") != null:
			offset = int(net.get("server_time_offset"))
	return int(Time.get_unix_time_from_system()) + offset

static func get_current_day_index(time_unix: int = -1) -> int:
	var t: int = time_unix if time_unix >= 0 else get_now_unix()
	return int((t - RESET_OFFSET_SECONDS) / SECONDS_IN_DAY)

static func get_seconds_until_next_reset(time_unix: int = -1) -> int:
	var t: int = time_unix if time_unix >= 0 else get_now_unix()
	var cur_day := get_current_day_index(t)
	var next_reset := (cur_day + 1) * SECONDS_IN_DAY + RESET_OFFSET_SECONDS
	return maxi(0, next_reset - t)

static func get_time_until_reset_str(time_unix: int = -1) -> String:
	var rem := get_seconds_until_next_reset(time_unix)
	var h: int = rem / 3600
	var m: int = (rem % 3600) / 60
	var s: int = rem % 60
	return "%02d:%02d:%02d" % [h, m, s]

static func _get_random_pool_definitions() -> Array[Dictionary]:
	return [
		{
			"id": TASK_ENEMIES,
			"title": "Победите 20 противников",
			"target": 20,
			"reward": 1
		},
		{
			"id": TASK_MEMORY,
			"title": "Сыграйте в Мемори (мини-игра или Зал воспоминаний)",
			"target": 1,
			"reward": 1
		},
		{
			"id": TASK_PARKOUR,
			"title": "Пройдите (или перепройдите) 3 уровня в паркуре",
			"target": 3,
			"reward": 1
		},
		{
			"id": TASK_CAMPAIGN_OR_ASSIMILATION,
			"title": "Пройдите 1 уровень (уровни Звёздной ассимиляции тоже считаются)",
			"target": 1,
			"reward": 1
		}
	]

static func generate_quests_for_day(day_idx: int) -> Dictionary:
	var mandatory_task := {
		"id": TASK_DUNGEONS,
		"title": "Пройдите Пещерные/Планарные данжи 3 раза",
		"target": 3,
		"progress": 0,
		"reward": 1,
		"claimed": false
	}
	
	var pool := _get_random_pool_definitions()
	# Детерминированный выбор 2 заданий по day_idx
	# Используем LCG псевдорандом для предсказуемости
	var seed_val: int = abs(day_idx * 1103515245 + 12345)
	var idx1: int = seed_val % pool.size()
	seed_val = abs(seed_val * 1103515245 + 12345)
	var idx2: int = seed_val % (pool.size() - 1)
	if idx2 >= idx1:
		idx2 += 1
		
	var def1: Dictionary = pool[idx1]
	var def2: Dictionary = pool[idx2]
	
	var task1 := {
		"id": String(def1["id"]),
		"title": String(def1["title"]),
		"target": int(def1["target"]),
		"progress": 0,
		"reward": int(def1["reward"]),
		"claimed": false
	}
	var task2 := {
		"id": String(def2["id"]),
		"title": String(def2["title"]),
		"target": int(def2["target"]),
		"progress": 0,
		"reward": int(def2["reward"]),
		"claimed": false
	}
	
	return {
		"day_index": day_idx,
		"tasks": [mandatory_task, task1, task2],
		"all_bonus_claimed": false
	}

static func ensure_daily_quests_initialized() -> Dictionary:
	var cur_day := get_current_day_index()
	var d: Dictionary = TeamConfig.daily_quests_data
	if d.is_empty() or int(d.get("day_index", -1)) != cur_day or not d.has("tasks") or (d.get("tasks", []) as Array).size() < 3:
		d = generate_quests_for_day(cur_day)
		TeamConfig.daily_quests_data = d
		TeamConfig.save_game(false)
	if TeamConfig.dev_mode and TeamConfig.is_blessed_moon_unlocked():
		var tasks: Array = d.get("tasks", [])
		for t in tasks:
			if t is Dictionary:
				var tgt: int = int(t.get("target", 1))
				if int(t.get("progress", 0)) < tgt:
					t["progress"] = tgt
	return d

static func record_progress(metric: String, amount: int = 1) -> void:
	if amount <= 0:
		return
	var d := ensure_daily_quests_initialized()
	var tasks: Array = d.get("tasks", [])
	var changed := false
	for t in tasks:
		if t is Dictionary and String(t.get("id", "")) == metric:
			var cur_p: int = int(t.get("progress", 0))
			var tgt: int = int(t.get("target", 1))
			if cur_p < tgt:
				t["progress"] = mini(tgt, cur_p + amount)
				changed = true
	if changed:
		TeamConfig.save_game(false)

static func claim_task_reward(task_idx: int) -> bool:
	var d := ensure_daily_quests_initialized()
	var tasks: Array = d.get("tasks", [])
	if task_idx < 0 or task_idx >= tasks.size():
		return false
	var t: Dictionary = tasks[task_idx]
	var prog: int = int(t.get("progress", 0))
	var tgt: int = int(t.get("target", 1))
	var claimed: bool = bool(t.get("claimed", false))
	if prog >= tgt and not claimed:
		t["claimed"] = true
		TeamConfig.shine += int(t.get("reward", 1))
		TeamConfig.save_game()
		return true
	return false

static func can_claim_all_bonus() -> bool:
	var d := ensure_daily_quests_initialized()
	if bool(d.get("all_bonus_claimed", false)):
		return false
	var tasks: Array = d.get("tasks", [])
	if tasks.size() < 3:
		return false
	for t in tasks:
		if t is Dictionary:
			if not bool(t.get("claimed", false)):
				return false
	return true

static func claim_all_bonus() -> bool:
	if not can_claim_all_bonus():
		return false
	var d := ensure_daily_quests_initialized()
	d["all_bonus_claimed"] = true
	TeamConfig.shine += 3
	TeamConfig.save_game()
	return true

static func has_unclaimed_rewards() -> bool:
	var d := ensure_daily_quests_initialized()
	var tasks: Array = d.get("tasks", [])
	for t in tasks:
		if t is Dictionary:
			var prog: int = int(t.get("progress", 0))
			var tgt: int = int(t.get("target", 1))
			var claimed: bool = bool(t.get("claimed", false))
			if prog >= tgt and not claimed:
				return true
	if can_claim_all_bonus():
		return true
	return false
