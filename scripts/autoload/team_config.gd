extends Node

const SkinRegistry = preload("res://scripts/data/skin_registry.gd")

const DailyQuestManager = preload("res://scripts/combat/daily_quest_manager.gd")
const StellarAssimilationManager = preload("res://scripts/combat/stellar_assimilation_manager.gd")
const CandyPartyManager = preload("res://scripts/combat/candy_party_manager.gd")

## Глобальное состояние, профиль игрока и система сохранения.

var team_members: Array[Dictionary] = []
var enemy_members: Array[Dictionary] = []
var battle_initiator_id: String = "vika"
var battle_mode: String = "custom"
var selected_level_id: String = ""

# --- ПРОФИЛЬ И ВАЛЮТА ---
var coins: int = 300
var shine: int = 0
var relic_shards: int = 0
var mnema_threads: int = 0
var unlocked_characters: Array[String] = ["vika"]
var unlocked_skins: Array[String] = []
var equipped_skins: Dictionary = {}

var unlocked_light_cones: Array[String] = [
	"database", "archive", "adversary", "arrows", "vitality", 
	"void_dot", "leak", "lullaby", "multiplication", "amber", "apocalypse", 
	"monument_of_silence", "impulse"
]

var current_level_progress: int = 1
var completed_levels: Array[String] = []
var menu_tutorial_completed: bool = false
var menu_tutorial_step: int = 0
var tutorial_skipped: bool = false

# Звезды за каждый уровень { "level_7": 3, "level_8": 2 }
var level_stars: Dictionary = {}
# Полученные награды за звезды ["stars_12"]
var claimed_star_rewards: Array[String] = []
# Активированные промокоды (очищаются при полном сбросе прогресса)
var redeemed_promo_codes: Array[String] = []

# --- ЗАЛ ВОСПОМИНАНИЙ (MEMORY HALL) ---
var memory_hall_unlocked_floor: int = 1
var memory_hall_stars: Dictionary = {} # {"floor_1": 3, "floor_2": 2, ...}
var memory_hall_claimed_rewards: Array[String] = [] # ["stars_3", "stars_6", "stars_9", "stars_12", "floor_4_clear"]
var memory_hall_team_1: Array = []
var memory_hall_team_2: Array = []
var memory_hall_initiator_1: String = ""
var memory_hall_initiator_2: String = ""

# --- ЧИСТЫЙ ВЫМЫСЕЛ (PURE FICTION) ---
var pure_fiction_unlocked_floor: int = 1
var pure_fiction_stars: Dictionary = {} # {"floor_1": 3, "1": 3, ...}
var pure_fiction_scores: Dictionary = {} # {"1": {"half1": 30000, "half2": 30000, "total": 60000}}
var pure_fiction_claimed_rewards: Array[String] = [] # ["star_1", ..., "star_12", "floor_4_3stars"]
var pure_fiction_team_1: Array = []
var pure_fiction_team_2: Array = []
var pure_fiction_cacophony_1: String = "potential"
var pure_fiction_cacophony_2: String = "potential"
var pure_fiction_initiator_1: String = ""
var pure_fiction_initiator_2: String = ""

# --- ЕЖЕДНЕВНЫЕ ЗАДАНИЯ И ЗВЁЗДНАЯ АССИМИЛЯЦИЯ ---
var daily_quests_data: Dictionary = {}
var stellar_assimilation_data: Dictionary = {}
var candy_party_data: Dictionary = {}

# --- ГАЧА И ГАРАНТЫ ---
var gacha_5star_pity: int = 0
var gacha_4star_pity: int = 0
var gacha_guaranteed_featured: bool = false
var gacha_weapon_5star_pity: int = 0
var gacha_weapon_guaranteed_featured: bool = false

var saved_builds: Dictionary = {}
var unlocked_eidolons: Dictionary = {}
var saved_teams: Dictionary = {}
var saved_teams_admin: Dictionary = {}
var last_used_team: Array[Dictionary] = []
var relic_inventory: Array[Dictionary] = []
var is_admin_battle: bool = false
var admin_enemy_hp_multiplier: float = 1.0
var dev_mode: bool = false

# --- ЖУРНАЛ СОБЫТИЙ (EVENTS LOG) ---
var event_data: Dictionary = {
	"blessed_moon": {
		"claimed_tasks": [],
		"cavern_clears": 0,
		"planar_clears": 0,
		"shop_chars_bought": 0,
		"gacha_pulls": 0,
		"grand_prize_claimed": false
	},
	"krasnodar_intro": {
		"completed": false,
		"grand_prize_claimed": false,
		"best_score": 0
	},
	"anomaly_simulation": {
		"high_score": 0,
		"beelzebub_high_score": 0,
		"claimed_tasks": []
	},
	"empyrean_hq_event": {
		"visited_hq": false,
		"drank_coffee": false,
		"checked_archive": false,
		"used_telescope": false,
		"claimed_tasks": [],
		"grand_prize_claimed": false
	}
}

# --- ТЕСТОВАЯ СРЕДА (SANDBOX) ---
var is_test_mode_battle: bool = false
var test_submode: String = "boss" # "boss", "trio", "fiction"
var test_boss_hp: float = 1500000.0
var test_trio_boss_hp: float = 1200000.0
var test_trio_elite_hp: float = 500000.0
var test_fiction_hp: float = 70000.0
var test_fiction_count: int = 30

const SAVE_PATH := "user://save_game.json"
const PRESETS_DIR := "user://team_presets/"
var is_test_environment: bool = false
var save_path: String = SAVE_PATH
var presets_dir: String = PRESETS_DIR

var master_volume: int = 7
var experimental_battle_ui: bool = false
var damage_sfx_enabled: bool = true
var battle_speed_2x: bool = false
var battle_auto_enabled: bool = false
var record_battle_replays: bool = false

func apply_audio_volume(vol: int) -> void:
	master_volume = clampi(vol, 0, 10)
	var bus_idx := AudioServer.get_bus_index("Master")
	if bus_idx >= 0:
		if master_volume <= 0:
			AudioServer.set_bus_mute(bus_idx, true)
		else:
			AudioServer.set_bus_mute(bus_idx, false)
			var linear: float = float(master_volume) / 10.0
			AudioServer.set_bus_volume_db(bus_idx, linear_to_db(linear))

func _ready() -> void:
	if not is_test_environment:
		load_game()
	apply_audio_volume(master_volume)

func reset() -> void:
	team_members.clear()
	enemy_members.clear()
	battle_initiator_id = "vika"
	battle_mode = "custom"
	selected_level_id = ""
	is_admin_battle = false
	admin_enemy_hp_multiplier = 1.0
	is_test_mode_battle = false
	test_submode = "boss"
	test_boss_hp = 1500000.0
	test_trio_boss_hp = 1200000.0
	test_trio_elite_hp = 500000.0
	test_fiction_hp = 70000.0
	test_fiction_count = 30

func reset_all_progress() -> void:
	coins = 300
	shine = 0
	relic_shards = 0
	mnema_threads = 0
	unlocked_characters = ["vika"]
	unlocked_skins.clear()
	equipped_skins.clear()
	unlocked_light_cones = [
		"database", "archive", "adversary", "arrows", "vitality", 
		"void_dot", "leak", "lullaby", "multiplication", "amber", "apocalypse", 
		"monument_of_silence", "impulse"
	]
	current_level_progress = 1
	completed_levels.clear()
	menu_tutorial_completed = false
	menu_tutorial_step = 0
	tutorial_skipped = false
	level_stars.clear()
	claimed_star_rewards.clear()
	redeemed_promo_codes.clear()
	memory_hall_unlocked_floor = 1
	memory_hall_stars.clear()
	memory_hall_claimed_rewards.clear()
	memory_hall_team_1.clear()
	memory_hall_team_2.clear()
	memory_hall_initiator_1 = ""
	memory_hall_initiator_2 = ""
	pure_fiction_unlocked_floor = 1
	pure_fiction_stars.clear()
	pure_fiction_scores.clear()
	pure_fiction_claimed_rewards.clear()
	pure_fiction_team_1.clear()
	pure_fiction_team_2.clear()
	pure_fiction_cacophony_1 = "potential"
	pure_fiction_cacophony_2 = "potential"
	pure_fiction_initiator_1 = ""
	pure_fiction_initiator_2 = ""
	daily_quests_data.clear()
	stellar_assimilation_data.clear()
	candy_party_data.clear()
	gacha_5star_pity = 0
	gacha_4star_pity = 0
	gacha_guaranteed_featured = false
	gacha_weapon_5star_pity = 0
	gacha_weapon_guaranteed_featured = false
	saved_builds.clear()
	saved_teams.clear()
	saved_teams_admin.clear()
	team_members.clear()
	last_used_team.clear()
	unlocked_eidolons.clear()
	relic_inventory.clear()
	event_data = {
		"blessed_moon": {
			"claimed_tasks": [],
			"cavern_clears": 0,
			"planar_clears": 0,
			"shop_chars_bought": 0,
			"gacha_pulls": 0,
			"grand_prize_claimed": false
		},
		"krasnodar_intro": {
			"completed": false,
			"grand_prize_claimed": false,
			"best_score": 0
		},
		"anomaly_simulation": {
			"high_score": 0,
			"beelzebub_high_score": 0,
			"claimed_tasks": []
		},
		"squad_training": {
			"completed_tutorials": [],
			"claimed_tutorials": [],
			"grand_prize_claimed": false
		},
		"empyrean_hq_event": {
			"visited_hq": false,
			"drank_coffee": false,
			"checked_archive": false,
			"used_telescope": false,
			"claimed_tasks": [],
			"grand_prize_claimed": false
		}
	}
	is_admin_battle = false
	dev_mode = false
	damage_sfx_enabled = true
	battle_speed_2x = false
	battle_auto_enabled = false
	master_volume = 7
	apply_audio_volume(7)
	
	if FileAccess.file_exists(save_path):
		DirAccess.remove_absolute(save_path)
		
	save_game()

func get_anomaly_high_score(mode: String = "rimes") -> int:
	var best: int = 0
	var key: String = "beelzebub_high_score" if mode == "beelzebub" else "high_score"
	if event_data.has("anomaly_simulation") and event_data["anomaly_simulation"] is Dictionary:
		best = int(event_data["anomaly_simulation"].get(key, 0))
	if dev_mode and is_anomaly_simulation_unlocked():
		return maxi(best, 8000000 if mode == "beelzebub" else 3000000)
	return best

func record_anomaly_score(score: int, mode: String = "rimes") -> bool:
	if not event_data.has("anomaly_simulation") or not (event_data["anomaly_simulation"] is Dictionary):
		event_data["anomaly_simulation"] = {"high_score": 0, "beelzebub_high_score": 0, "claimed_tasks": []}
	var key: String = "beelzebub_high_score" if mode == "beelzebub" else "high_score"
	var current: int = int(event_data["anomaly_simulation"].get(key, 0))
	if score > current:
		event_data["anomaly_simulation"][key] = score
		save_game()
		return true
	return false

func is_anomaly_task_claimed(task_id: String) -> bool:
	if event_data.has("anomaly_simulation") and event_data["anomaly_simulation"] is Dictionary:
		var claimed: Array = event_data["anomaly_simulation"].get("claimed_tasks", [])
		return task_id in claimed
	return false

func claim_anomaly_task(task_id: String) -> bool:
	if not event_data.has("anomaly_simulation") or not (event_data["anomaly_simulation"] is Dictionary):
		event_data["anomaly_simulation"] = {"high_score": 0, "claimed_tasks": []}
	var claimed: Array = event_data["anomaly_simulation"].get("claimed_tasks", [])
	if not (task_id in claimed):
		claimed.append(task_id)
		event_data["anomaly_simulation"]["claimed_tasks"] = claimed
		save_game()
		return true
	return false

# --- МЕТОДЫ ОБУЧЕНИЯ (ЗНАКОМСТВО С ОТРЯДАМИ) ---

func is_squad_tutorial_completed(tut_id: String) -> bool:
	if dev_mode and is_squad_training_unlocked():
		return true
	if event_data.has("squad_training") and event_data["squad_training"] is Dictionary:
		var list: Array = event_data["squad_training"].get("completed_tutorials", [])
		return tut_id in list
	return false

func add_mnema_threads(amount: int) -> void:
	mnema_threads += amount

func get_mnema_threads() -> int:
	return mnema_threads

func is_skin_unlocked(skin_id: String) -> bool:
	return skin_id in unlocked_skins

func unlock_skin(skin_id: String) -> void:
	if not skin_id.is_empty() and not (skin_id in unlocked_skins):
		unlocked_skins.append(skin_id)

func get_equipped_skin(char_id: String) -> String:
	var norm_id := SkinRegistry.normalize_character_id(char_id)
	var skin_id: String = String(equipped_skins.get(norm_id, ""))
	if not skin_id.is_empty() and not is_skin_unlocked(skin_id):
		return ""
	return skin_id

func set_equipped_skin(char_id: String, skin_id: String) -> void:
	var norm_id := SkinRegistry.normalize_character_id(char_id)
	if skin_id.is_empty():
		equipped_skins.erase(norm_id)
	elif is_skin_unlocked(skin_id):
		equipped_skins[norm_id] = skin_id

# Начисление Нитей мнемы за выпадение дубликатов конусов и персонажей
# - 4* конус/персонаж дубликат: 8 Нитей мнемы
# - 5* персонаж дубликат: 20 Нитей мнемы
# - 5* конус (любой: первый или копия): 40 Нитей мнемы
# - 4* персонаж (уже E6): 20 Нитей мнемы
# - 5* персонаж (уже E6): 100 Нитей мнемы
func award_gacha_mnema_threads(type: String, _id: String, rarity: int, is_duplicate: bool, cur_eidolon: int = 0) -> int:
	var threads := 0
	if type == "light_cone":
		if rarity >= 5:
			threads = 40
		elif rarity == 4 and is_duplicate:
			threads = 8
	elif type == "character":
		if is_duplicate:
			if rarity >= 5:
				if cur_eidolon >= 6:
					threads = 100
				else:
					threads = 20
			elif rarity == 4:
				if cur_eidolon >= 6:
					threads = 20
				else:
					threads = 8

	if threads > 0:
		mnema_threads += threads

	return threads

func complete_squad_tutorial(tut_id: String) -> void:
	if not event_data.has("squad_training") or not (event_data["squad_training"] is Dictionary):
		event_data["squad_training"] = {"completed_tutorials": [], "claimed_tutorials": [], "grand_prize_claimed": false}
	var list: Array = event_data["squad_training"].get("completed_tutorials", [])
	if not tut_id in list:
		list.append(tut_id)
		event_data["squad_training"]["completed_tutorials"] = list
		save_game()

func is_squad_tutorial_claimed(tut_id: String) -> bool:
	if event_data.has("squad_training") and event_data["squad_training"] is Dictionary:
		var list: Array = event_data["squad_training"].get("claimed_tutorials", [])
		return tut_id in list
	return false

func claim_squad_tutorial_reward(tut_id: String) -> bool:
	if not is_squad_tutorial_completed(tut_id) or is_squad_tutorial_claimed(tut_id):
		return false
	if not event_data.has("squad_training") or not (event_data["squad_training"] is Dictionary):
		event_data["squad_training"] = {"completed_tutorials": [], "claimed_tutorials": [], "grand_prize_claimed": false}
	var list: Array = event_data["squad_training"].get("claimed_tutorials", [])
	if not (tut_id in list):
		list.append(tut_id)
		event_data["squad_training"]["claimed_tutorials"] = list
		shine += 5
		save_game()
		return true
	return false

func is_squad_training_grand_prize_ready() -> bool:
	for t in ["training_console", "training_dot", "training_followup"]:
		if not is_squad_tutorial_completed(t):
			return false
	return true

func is_squad_training_grand_prize_claimed() -> bool:
	if event_data.has("squad_training") and event_data["squad_training"] is Dictionary:
		return bool(event_data["squad_training"].get("grand_prize_claimed", false))
	return false

func claim_squad_training_grand_prize() -> bool:
	if not is_squad_training_grand_prize_ready() or is_squad_training_grand_prize_claimed():
		return false
	if not event_data.has("squad_training") or not (event_data["squad_training"] is Dictionary):
		event_data["squad_training"] = {"completed_tutorials": [], "claimed_tutorials": [], "grand_prize_claimed": false}
	event_data["squad_training"]["grand_prize_claimed"] = true
	shine += 5
	save_game()
	return true

func has_unclaimed_squad_training_rewards() -> bool:
	for t in ["training_console", "training_dot", "training_followup"]:
		if is_squad_tutorial_completed(t) and not is_squad_tutorial_claimed(t):
			return true
	if is_squad_training_grand_prize_ready() and not is_squad_training_grand_prize_claimed():
		return true
	return false

# --- МЕТОДЫ СОБЫТИЯ: 2D ПАРКУР И ШТАБ ЭМПИРЕЙЦЕВ ---

const HQ_PARKOUR_ALIASES := {
	"visited_hq": "parkour_checkpoint_1",
	"parkour_checkpoint_1": "visited_hq",
	"drank_coffee": "parkour_unlock_double_jump",
	"parkour_unlock_double_jump": "drank_coffee",
	"checked_archive": "parkour_bounce_master",
	"parkour_bounce_master": "checked_archive",
	"used_telescope": "parkour_finish",
	"parkour_finish": "used_telescope"
}

func record_hq_event_action(action_id: String) -> void:
	if not event_data.has("empyrean_hq_event") or not (event_data["empyrean_hq_event"] is Dictionary):
		event_data["empyrean_hq_event"] = {
			"visited_hq": false, "drank_coffee": false, "checked_archive": false, "used_telescope": false,
			"parkour_checkpoint_1": false, "parkour_unlock_double_jump": false,
			"parkour_bounce_master": false, "parkour_finish": false,
			"claimed_tasks": [], "grand_prize_claimed": false
		}
	var data: Dictionary = event_data["empyrean_hq_event"]
	data[action_id] = true
	if HQ_PARKOUR_ALIASES.has(action_id):
		data[HQ_PARKOUR_ALIASES[action_id]] = true
	save_game(false)

func _ensure_hq_event_data() -> Dictionary:
	if not event_data.has("empyrean_hq_event") or not (event_data["empyrean_hq_event"] is Dictionary):
		event_data["empyrean_hq_event"] = {
			"visited_hq": false, "drank_coffee": false, "checked_archive": false, "used_telescope": false,
			"parkour_checkpoint_1": false, "parkour_unlock_double_jump": false,
			"parkour_bounce_master": false, "parkour_finish": false,
			"claimed_tasks": [], "grand_prize_claimed": false
		}
	return event_data["empyrean_hq_event"]

func is_hq_event_task_completed(task_id: String) -> bool:
	if dev_mode and is_parkour_unlocked():
		return true
	if not event_data.has("empyrean_hq_event") or not (event_data["empyrean_hq_event"] is Dictionary):
		return false
	var data: Dictionary = event_data["empyrean_hq_event"]
	if bool(data.get(task_id, false)):
		return true
	if HQ_PARKOUR_ALIASES.has(task_id):
		return bool(data.get(HQ_PARKOUR_ALIASES[task_id], false))
	return false

func is_hq_event_task_claimed(task_id: String) -> bool:
	if not event_data.has("empyrean_hq_event") or not (event_data["empyrean_hq_event"] is Dictionary):
		return false
	var claimed: Array = event_data["empyrean_hq_event"].get("claimed_tasks", [])
	if task_id in claimed:
		return true
	if HQ_PARKOUR_ALIASES.has(task_id) and HQ_PARKOUR_ALIASES[task_id] in claimed:
		return true
	return false

func claim_hq_event_task(task_id: String) -> bool:
	if not is_hq_event_task_completed(task_id) or is_hq_event_task_claimed(task_id):
		return false
	var data: Dictionary = _ensure_hq_event_data()
	var claimed: Array = data.get("claimed_tasks", [])
	claimed.append(task_id)
	if HQ_PARKOUR_ALIASES.has(task_id):
		claimed.append(HQ_PARKOUR_ALIASES[task_id])
	data["claimed_tasks"] = claimed
	shine += 4
	coins += 100
	save_game()
	return true

func can_claim_hq_grand_prize() -> bool:
	if is_hq_grand_prize_claimed():
		return false
	for t in ["visited_hq", "drank_coffee", "checked_archive", "used_telescope"]:
		if not is_hq_event_task_completed(t):
			return false
	return true

func is_hq_grand_prize_claimed() -> bool:
	if not event_data.has("empyrean_hq_event") or not (event_data["empyrean_hq_event"] is Dictionary):
		return false
	return bool(event_data["empyrean_hq_event"].get("grand_prize_claimed", false))

func claim_hq_grand_prize(chosen_cone_id: String) -> bool:
	if not can_claim_hq_grand_prize():
		return false
	var data: Dictionary = _ensure_hq_event_data()
	data["grand_prize_claimed"] = true
	shine += 4
	if not chosen_cone_id.is_empty():
		unlocked_light_cones.append(chosen_cone_id)
	save_game()
	return true

func has_unclaimed_hq_event_rewards() -> bool:
	for t in ["visited_hq", "drank_coffee", "checked_archive", "used_telescope"]:
		if is_hq_event_task_completed(t) and not is_hq_event_task_claimed(t):
			return true
	if can_claim_hq_grand_prize():
		return true
	return false

# Подсчет всех полученных звезд на всех уровнях
func get_total_stars() -> int:
	var total := 0
	for lvl_id in level_stars:
		total += int(level_stars[lvl_id])
	return total

# --- МЕТОДЫ ЗАЛА ВОСПОМИНАНИЙ ---

func is_memory_hall_unlocked() -> bool:
	return current_level_progress >= 15

func is_krasnodar_memory_unlocked() -> bool:
	return current_level_progress >= 5

func is_squad_training_unlocked() -> bool:
	return current_level_progress >= 5

func is_parkour_unlocked() -> bool:
	return current_level_progress >= 20

func is_anomaly_simulation_unlocked() -> bool:
	return current_level_progress >= 40

func get_memory_hall_total_stars() -> int:
	var total := 0
	for f_key in memory_hall_stars:
		total += int(memory_hall_stars[f_key])
	return total

func get_memory_hall_floor_stars(floor_num: int) -> int:
	if memory_hall_stars.has("floor_%d" % floor_num):
		return int(memory_hall_stars["floor_%d" % floor_num])
	elif memory_hall_stars.has(str(floor_num)):
		return int(memory_hall_stars[str(floor_num)])
	return 0

func is_memory_hall_floor_completed(floor_num: int) -> bool:
	return memory_hall_stars.has("floor_%d" % floor_num) or memory_hall_stars.has(str(floor_num))

func is_memory_hall_completed() -> bool:
	return is_memory_hall_floor_completed(4)

func can_claim_memory_hall_reward(reward_id: String) -> bool:
	if reward_id in memory_hall_claimed_rewards:
		return false
	var total_stars := get_memory_hall_total_stars()
	match reward_id:
		"stars_3": return total_stars >= 3
		"stars_6": return total_stars >= 6
		"stars_9": return total_stars >= 9
		"stars_12": return total_stars >= 12
		"floor_4_clear": return is_memory_hall_floor_completed(4)
	return false

func claim_single_memory_hall_reward(reward_id: String) -> Dictionary:
	if not can_claim_memory_hall_reward(reward_id):
		return {}
	memory_hall_claimed_rewards.append(reward_id)
	var shine_amount := 5
	var r_name := ""
	match reward_id:
		"stars_3":
			r_name = "3★ в Зале воспоминаний"
			shine_amount = 5
		"stars_6":
			r_name = "6★ в Зале воспоминаний"
			shine_amount = 5
		"stars_9":
			r_name = "9★ в Зале воспоминаний"
			shine_amount = 5
		"stars_12":
			r_name = "12★ в Зале воспоминаний"
			shine_amount = 5
		"floor_4_clear":
			r_name = "Прохождение 4-го этажа (Платина)"
			shine_amount = 4
	shine += shine_amount
	save_game()
	return {
		"id": reward_id,
		"name": r_name,
		"shine": shine_amount
	}

# Проверка и начисление всех доступных наград (например, при вызове «Собрать всё»):
# Каждые 3 полученные звезды дают +5 Блеска Свечения (3, 6, 9, 12).
# Прохождение 4-го этажа дает дополнительно +4 Блеска Свечения.
func claim_memory_hall_rewards() -> Array[Dictionary]:
	var granted: Array[Dictionary] = []
	var total_stars := get_memory_hall_total_stars()
	
	var star_milestones := [3, 6, 9, 12]
	for ms in star_milestones:
		var reward_key := "stars_%d" % ms
		if can_claim_memory_hall_reward(reward_key):
			var res := claim_single_memory_hall_reward(reward_key)
			if not res.is_empty():
				granted.append(res)
			
	if can_claim_memory_hall_reward("floor_4_clear"):
		var res_f4 := claim_single_memory_hall_reward("floor_4_clear")
		if not res_f4.is_empty():
			granted.append(res_f4)
		
	return granted

# --- МЕТОДЫ ЧИСТОГО ВЫМЫСЛА (PURE FICTION) ---

func is_pure_fiction_unlocked() -> bool:
	return current_level_progress >= 30

func get_pure_fiction_total_stars() -> int:
	var total := 0
	for f in range(1, 5):
		total += get_pure_fiction_floor_stars(f)
	return total

func get_pure_fiction_floor_stars(floor_num: int) -> int:
	if pure_fiction_stars.has("floor_%d" % floor_num):
		return int(pure_fiction_stars["floor_%d" % floor_num])
	elif pure_fiction_stars.has(str(floor_num)):
		return int(pure_fiction_stars[str(floor_num)])
	return 0

func is_pure_fiction_floor_completed(floor_num: int) -> bool:
	return pure_fiction_stars.has("floor_%d" % floor_num) or pure_fiction_stars.has(str(floor_num))

func is_pure_fiction_completed() -> bool:
	return is_pure_fiction_floor_completed(4)

func can_claim_pure_fiction_reward(reward_id: String) -> bool:
	if reward_id in pure_fiction_claimed_rewards:
		return false
	var total_stars := get_pure_fiction_total_stars()
	if reward_id.begins_with("star_"):
		var idx := int(reward_id.trim_prefix("star_"))
		return total_stars >= idx
	elif reward_id == "floor_4_3stars":
		return get_pure_fiction_floor_stars(4) >= 3
	return false

func claim_single_pure_fiction_reward(reward_id: String) -> Dictionary:
	if not can_claim_pure_fiction_reward(reward_id):
		return {}
	pure_fiction_claimed_rewards.append(reward_id)
	var shine_amount := 2
	var r_name := ""
	if reward_id.begins_with("star_"):
		var idx := int(reward_id.trim_prefix("star_"))
		r_name = "%d-я звезда в Чистом вымысле" % idx
		shine_amount = 2
	elif reward_id == "floor_4_3stars":
		r_name = "Закрытие 4-го этапа Чистого вымысла на 3★"
		shine_amount = 6
	shine += shine_amount
	save_game()
	return {
		"id": reward_id,
		"name": r_name,
		"shine": shine_amount
	}

func is_pure_fiction_milestone_claimed(milestone_idx: int) -> bool:
	if milestone_idx >= 1 and milestone_idx <= 4:
		for s in range((milestone_idx - 1) * 3 + 1, milestone_idx * 3 + 1):
			if not ("star_%d" % s in pure_fiction_claimed_rewards):
				return false
		return true
	elif milestone_idx == 5:
		return "floor_4_3stars" in pure_fiction_claimed_rewards
	return false

func can_claim_pure_fiction_milestone(milestone_idx: int) -> bool:
	if milestone_idx >= 1 and milestone_idx <= 4:
		var target_stars := milestone_idx * 3
		if get_pure_fiction_total_stars() < target_stars:
			return false
		for s in range((milestone_idx - 1) * 3 + 1, milestone_idx * 3 + 1):
			if not ("star_%d" % s in pure_fiction_claimed_rewards):
				return true
		return false
	elif milestone_idx == 5:
		return can_claim_pure_fiction_reward("floor_4_3stars")
	return false

func claim_pure_fiction_milestone(milestone_idx: int) -> Dictionary:
	if not can_claim_pure_fiction_milestone(milestone_idx):
		return {}
	var total_shine := 0
	if milestone_idx >= 1 and milestone_idx <= 4:
		for s in range((milestone_idx - 1) * 3 + 1, milestone_idx * 3 + 1):
			var key := "star_%d" % s
			if can_claim_pure_fiction_reward(key):
				var r := claim_single_pure_fiction_reward(key)
				total_shine += int(r.get("shine", 0))
		return {
			"milestone": milestone_idx,
			"name": "%d★ в Чистом вымысле" % (milestone_idx * 3),
			"shine": total_shine
		}
	elif milestone_idx == 5:
		return claim_single_pure_fiction_reward("floor_4_3stars")
	return {}

# Проверка и начисление всех доступных наград Чистого вымысла:
# За каждую звезду дается 2 Блеска Свечения (всего 24 за 12 звезд).
# За 3 звезды на 4-м этапе дается еще 6 Блеска Свечения (всего 30).
func claim_pure_fiction_rewards() -> Array[Dictionary]:
	var granted: Array[Dictionary] = []
	for s in range(1, 13):
		var star_key := "star_%d" % s
		if can_claim_pure_fiction_reward(star_key):
			var res := claim_single_pure_fiction_reward(star_key)
			if not res.is_empty():
				granted.append(res)

	if can_claim_pure_fiction_reward("floor_4_3stars"):
		var res_f4 := claim_single_pure_fiction_reward("floor_4_3stars")
		if not res_f4.is_empty():
			granted.append(res_f4)

	return granted

func get_saved_build(char_id: String) -> Dictionary:
	if saved_builds.has(char_id):
		var custom_build: Dictionary = saved_builds[char_id]
		return custom_build.duplicate(true)
		
	return {
		"id": char_id, 
		"eidolon": 0,
		"light_cone": "",
		"relics": {
			"cavern_set_1": "", 
			"cavern_set_2": "",
			"body": "crit_rate",
			"feet": "speed",
			"planar_set": "",   
			"sphere": "ice_dmg",
			"rope": "break_effect",
			"slots": {}
		}
	}

func set_saved_build(char_id: String, build_data: Dictionary) -> void:
	saved_builds[char_id] = build_data.duplicate(true)
	sync_team_members_with_saved_builds()

## Синхронизирует слоты команды с актуальными сборками из saved_builds
func sync_team_builds(team_list: Array) -> void:
	for i in range(team_list.size()):
		var slot = team_list[i]
		if slot != null and slot is Dictionary:
			if bool(slot.get("is_trial", false)) or bool(slot.get("custom_relics_enabled", false)) or (slot.has("custom_relics") and slot["custom_relics"] is Dictionary and not slot["custom_relics"].is_empty()):
				continue
			var c_id: String = String(slot.get("id", ""))
			if not c_id.is_empty():
				var slot_idx = slot.get("slot_idx", i)
				var fresh_build := get_saved_build(c_id)
				fresh_build["slot_idx"] = slot_idx
				for k in slot.keys():
					if not fresh_build.has(k):
						fresh_build[k] = slot[k]
				team_list[i] = fresh_build

## Синхронизирует team_members и last_used_team с актуальными сохраненными сборками
func sync_team_members_with_saved_builds() -> void:
	if not is_admin_battle:
		sync_team_builds(team_members)
	sync_team_builds(last_used_team)

func get_unlocked_eidolon(char_id: String) -> int:
	if unlocked_eidolons.has(char_id):
		return int(unlocked_eidolons[char_id])
	if saved_builds.has(char_id):
		return int(saved_builds[char_id].get("eidolon", 0))
	return 0

func set_unlocked_eidolon(char_id: String, level: int) -> void:
	var valid_lvl: int = clampi(level, 0, 6)
	unlocked_eidolons[char_id] = valid_lvl
	var b := get_saved_build(char_id)
	b["eidolon"] = valid_lvl
	set_saved_build(char_id, b)
	for m in team_members:
		if m != null and m is Dictionary and m.get("id", "") == char_id:
			m["eidolon"] = valid_lvl
	for m in last_used_team:
		if m != null and m is Dictionary and m.get("id", "") == char_id:
			m["eidolon"] = valid_lvl

func grant_character_or_eidolon(char_id: String) -> Dictionary:
	var is_new: bool = not (char_id in unlocked_characters)
	var new_e: int = 0
	if is_new:
		unlocked_characters.append(char_id)
		set_unlocked_eidolon(char_id, 0)
		new_e = 0
	else:
		var cur_e: int = get_unlocked_eidolon(char_id)
		new_e = mini(6, cur_e + 1)
		set_unlocked_eidolon(char_id, new_e)
	return { "char_id": char_id, "is_new": is_new, "eidolon": new_e }

func dev_grant_character(char_id: String) -> Dictionary:
	var res := grant_character_or_eidolon(char_id)
	save_game()
	return res

func is_blessed_moon_unlocked() -> bool:
	return menu_tutorial_completed or current_level_progress >= 5

# --- МЕТОДЫ ЖУРНАЛА СОБЫТИЙ ---

func record_event_progress(metric: String, amount: int = 1) -> void:
	if not event_data.has("blessed_moon"):
		event_data["blessed_moon"] = {
			"claimed_tasks": [],
			"cavern_clears": 0,
			"planar_clears": 0,
			"shop_chars_bought": 0,
			"gacha_pulls": 0,
			"grand_prize_claimed": false
		}
	var ed: Dictionary = event_data["blessed_moon"]
	ed[metric] = int(ed.get(metric, 0)) + amount
	save_game(false)

func get_event_task_progress(event_id: String, task_id: String) -> Dictionary:
	var ed: Dictionary = event_data.get(event_id, {})
	var claimed_list: Array = ed.get("claimed_tasks", [])
	var is_claimed: bool = task_id in claimed_list
	var cur: int = 0
	var req: int = 1

	match task_id:
		"cavern_dungeons":
			req = 3
			cur = int(ed.get("cavern_clears", 0))
			var cavern_relics_cnt := 0
			for r in relic_inventory:
				if RelicSystem.CAVERN_SLOTS.has(r.get("slot", "")):
					cavern_relics_cnt += 1
			if cavern_relics_cnt >= 6 and cur < 3:
				cur = maxi(cur, mini(3, int(cavern_relics_cnt / 2)))
		"upgrade_relics":
			req = 4
			var cnt := 0
			var checked_uids := {}
			for r in relic_inventory:
				var uid: String = String(r.get("uid", ""))
				if int(r.get("level", 0)) >= 12:
					if not checked_uids.has(uid):
						checked_uids[uid] = true
						cnt += 1
			for c_id in saved_builds:
				var b_dict: Dictionary = saved_builds[c_id]
				var r_dict: Dictionary = b_dict.get("relics", {})
				var slots: Dictionary = r_dict.get("slots", {})
				for s_key in slots:
					var r_item = slots[s_key]
					if r_item is Dictionary and int(r_item.get("level", 0)) >= 12:
						var uid = String(r_item.get("uid", s_key + "_" + c_id))
						if not checked_uids.has(uid):
							checked_uids[uid] = true
							cnt += 1
					elif r_item is String and not r_item.is_empty():
						var found_r = get_relic(r_item)
						if not found_r.is_empty() and int(found_r.get("level", 0)) >= 12:
							if not checked_uids.has(r_item):
								checked_uids[r_item] = true
								cnt += 1
				var cust: Dictionary = b_dict.get("custom_relics", {})
				for s_key in cust:
					var r_item = cust[s_key]
					if r_item is Dictionary and int(r_item.get("level", 0)) >= 12:
						var uid = String(r_item.get("uid", "cust_" + s_key + "_" + c_id))
						if not checked_uids.has(uid):
							checked_uids[uid] = true
							cnt += 1
			for m in team_members + last_used_team:
				if m is Dictionary:
					var cust_m: Dictionary = m.get("custom_relics", {})
					for s_key in cust_m:
						var r_item = cust_m[s_key]
						if r_item is Dictionary and int(r_item.get("level", 0)) >= 12:
							var uid = String(r_item.get("uid", "team_cust_" + s_key))
							if not checked_uids.has(uid):
								checked_uids[uid] = true
								cnt += 1
			cur = cnt
		"clear_level_12":
			req = 1
			cur = 1 if ("level_12" in completed_levels or current_level_progress >= 13 or level_stars.has("level_12")) else 0
		"buy_shop_characters":
			req = 2
			cur = int(ed.get("shop_chars_bought", 0))
		"kaori_mortal_world_set":
			req = 4
			cur = 0
			if "kaori" in unlocked_characters:
				var count_equipped := 0
				for r in relic_inventory:
					if r.get("equipped_to", "") == "kaori" and r.get("set_id", "") == "mortal_world":
						count_equipped += 1
				if saved_builds.has("kaori"):
					var kb: Dictionary = saved_builds["kaori"]
					var rel_dict: Dictionary = kb.get("relics", {})
					var slots: Dictionary = rel_dict.get("slots", {})
					var slots_mw := 0
					var cs1: String = str(rel_dict.get("cavern_set_1", ""))
					var cs2: String = str(rel_dict.get("cavern_set_2", ""))
					if cs1 == "mortal_world" and (cs2 == "mortal_world" or cs2.is_empty()):
						slots_mw = 4
					elif cs1 == "mortal_world" or cs2 == "mortal_world":
						slots_mw = 2
					for s_key in slots:
						var r_item = slots[s_key]
						if r_item is Dictionary and r_item.get("set_id", "") == "mortal_world":
							slots_mw += 1
						elif r_item is String and not r_item.is_empty():
							var rel = get_relic(r_item)
							if rel.get("set_id", "") == "mortal_world":
								slots_mw += 1
					count_equipped = maxi(count_equipped, slots_mw)
				cur = count_equipped
		"gacha_pulls":
			req = 20
			cur = int(ed.get("gacha_pulls", 0))
			cur = maxi(cur, gacha_5star_pity + gacha_weapon_5star_pity)
		"kaori_arrows_cone":
			req = 1
			cur = 0
			if "kaori" in unlocked_characters and saved_builds.has("kaori"):
				var k_cone := str(saved_builds["kaori"].get("light_cone", ""))
				if k_cone == "arrows":
					cur = 1
		"planar_dungeons":
			req = 3
			cur = int(ed.get("planar_clears", 0))
			var planar_relics_cnt := 0
			for r in relic_inventory:
				if RelicSystem.PLANAR_SLOTS.has(r.get("slot", "")):
					planar_relics_cnt += 1
			if planar_relics_cnt >= 6 and cur < 3:
				cur = maxi(cur, mini(3, int(planar_relics_cnt / 2)))

	if dev_mode and event_id == "blessed_moon" and is_blessed_moon_unlocked():
		cur = maxi(cur, req)

	if is_claimed:
		cur = maxi(cur, req)

	var is_done: bool = (cur >= req) or is_claimed
	return {
		"current": mini(cur, req),
		"raw_current": cur,
		"required": req,
		"is_done": is_done,
		"is_claimed": is_claimed
	}

func is_event_task_completed(event_id: String, task_id: String) -> bool:
	var info := get_event_task_progress(event_id, task_id)
	return bool(info.get("is_done", false)) or bool(info.get("is_claimed", false))

func is_event_task_claimed(event_id: String, task_id: String) -> bool:
	var info := get_event_task_progress(event_id, task_id)
	return bool(info.get("is_claimed", false))

func is_event_task_ready_to_claim(event_id: String, task_id: String) -> bool:
	var info := get_event_task_progress(event_id, task_id)
	return bool(info.get("is_done", false)) and not bool(info.get("is_claimed", false))

func claim_event_task(event_id: String, task_id: String) -> bool:
	var info := get_event_task_progress(event_id, task_id)
	if not bool(info.get("is_done", false)) or bool(info.get("is_claimed", false)):
		return false
	if not event_data.has(event_id) or not (event_data[event_id] is Dictionary):
		event_data[event_id] = {"claimed_tasks": [], "grand_prize_claimed": false}
	var ed: Dictionary = event_data[event_id]
	var claimed_list: Array = ed.get("claimed_tasks", [])
	if not task_id in claimed_list:
		claimed_list.append(task_id)
		ed["claimed_tasks"] = claimed_list
	shine += 4
	save_game()
	return true

func is_event_grand_prize_ready(event_id: String) -> bool:
	var all_tasks := [
		"cavern_dungeons", "upgrade_relics", "clear_level_12", "buy_shop_characters",
		"kaori_mortal_world_set", "gacha_pulls", "kaori_arrows_cone", "planar_dungeons"
	]
	for t in all_tasks:
		if not is_event_task_completed(event_id, t):
			return false
	return true

func is_event_grand_prize_claimed(event_id: String) -> bool:
	var ed: Dictionary = event_data.get(event_id, {})
	return bool(ed.get("grand_prize_claimed", false))

func claim_event_grand_prize(event_id: String) -> Dictionary:
	if not is_event_grand_prize_ready(event_id) or is_event_grand_prize_claimed(event_id):
		return {}
	if not event_data.has(event_id) or not (event_data[event_id] is Dictionary):
		event_data[event_id] = {"claimed_tasks": [], "grand_prize_claimed": false}
	var ed: Dictionary = event_data[event_id]
	ed["grand_prize_claimed"] = true
	shine += 10
	var char_res := grant_character_or_eidolon("lenskaya_sky_guardian")
	save_game()
	return char_res

func has_unclaimed_event_rewards() -> bool:
	var all_tasks := [
		"cavern_dungeons", "upgrade_relics", "clear_level_12", "buy_shop_characters",
		"kaori_mortal_world_set", "gacha_pulls", "kaori_arrows_cone", "planar_dungeons"
	]
	for t in all_tasks:
		var info := get_event_task_progress("blessed_moon", t)
		if bool(info.get("is_done", false)) and not bool(info.get("is_claimed", false)):
			return true
	if is_event_grand_prize_ready("blessed_moon") and not is_event_grand_prize_claimed("blessed_moon"):
		return true
	if is_krasnodar_event_completed() and not is_krasnodar_grand_prize_claimed():
		return true
	var best_anom := get_anomaly_high_score("rimes")
	if best_anom >= 1000000 and not is_anomaly_task_claimed("1m_score"):
		return true
	if best_anom >= 2000000 and not is_anomaly_task_claimed("2m_score"):
		return true
	if best_anom >= 3000000 and not is_anomaly_task_claimed("3m_score"):
		return true
	var best_beel := get_anomaly_high_score("beelzebub")
	if best_beel >= 4000000 and not is_anomaly_task_claimed("beel_4m_score"):
		return true
	if best_beel >= 8000000 and not is_anomaly_task_claimed("beel_8m_score"):
		return true
	if has_unclaimed_squad_training_rewards():
		return true
	if has_unclaimed_hq_event_rewards():
		return true
	if DailyQuestManager.has_unclaimed_rewards():
		return true
	return false

func is_krasnodar_event_completed() -> bool:
	if dev_mode and is_krasnodar_memory_unlocked():
		return true
	var kd: Dictionary = event_data.get("krasnodar_intro", {})
	return bool(kd.get("completed", false))

func is_krasnodar_grand_prize_claimed() -> bool:
	var kd: Dictionary = event_data.get("krasnodar_intro", {})
	return bool(kd.get("grand_prize_claimed", false))

func is_krasnodar_memory_reward_claimed() -> bool:
	var kd: Dictionary = event_data.get("krasnodar_intro", {})
	return bool(kd.get("memory_reward_claimed", false))

func claim_krasnodar_memory_reward() -> bool:
	if not event_data.has("krasnodar_intro"):
		event_data["krasnodar_intro"] = { "completed": false, "grand_prize_claimed": false, "memory_reward_claimed": false, "best_score": 0 }
	var kd: Dictionary = event_data["krasnodar_intro"]
	if bool(kd.get("memory_reward_claimed", false)):
		return false
	kd["memory_reward_claimed"] = true
	kd["completed"] = true
	shine += 20
	save_game(false)
	return true

func claim_krasnodar_grand_prize() -> bool:
	if not is_krasnodar_event_completed() or is_krasnodar_grand_prize_claimed():
		return false
	if not event_data.has("krasnodar_intro") or not (event_data["krasnodar_intro"] is Dictionary):
		event_data["krasnodar_intro"] = { "completed": true, "grand_prize_claimed": false, "memory_reward_claimed": false, "best_score": 0 }
	var kd: Dictionary = event_data["krasnodar_intro"]
	kd["grand_prize_claimed"] = true
	shine += 10
	if dev_mode and not bool(kd.get("memory_reward_claimed", false)):
		kd["memory_reward_claimed"] = true
		kd["completed"] = true
		shine += 20
	save_game()
	return true

func set_krasnodar_event_completed(completed: bool = true) -> void:
	if not event_data.has("krasnodar_intro"):
		event_data["krasnodar_intro"] = { "completed": false, "grand_prize_claimed": false, "memory_reward_claimed": false, "best_score": 0 }
	var kd: Dictionary = event_data["krasnodar_intro"]
	kd["completed"] = completed
	save_game(false)

# --- МЕТОДЫ УЧЁТА И ЭКИПИРОВКИ СВЕТОВЫХ КОНУСОВ ---

## Получить общее количество имеющихся копий светового конуса
func get_light_cone_total_count(lc_id: String) -> int:
	if lc_id.is_empty():
		return 0
	var cone_data := LightConeRegistry.get_cone(lc_id)
	if cone_data.is_empty():
		return 0
	if int(cone_data.get("rarity", 3)) == 3:
		return 999 # 3★ конусы не ограничены
	var count := 0
	for id_str in unlocked_light_cones:
		if id_str == lc_id:
			count += 1
	return count

func get_cone_copies(lc_id: String) -> int:
	return get_light_cone_total_count(lc_id)

## Получить список ID персонажей, у которых экипирован данный конус
func get_light_cone_equipped_characters(lc_id: String, active_team: Array = []) -> Array[String]:
	var result: Array[String] = []
	if lc_id.is_empty():
		return result
	var cone_data := LightConeRegistry.get_cone(lc_id)
	if int(cone_data.get("rarity", 3)) == 3:
		return result # 3★ конусы не отслеживают занятость
	
	var in_active_team: Dictionary = {}
	for slot in active_team:
		if slot != null and slot is Dictionary:
			var c_id: String = slot.get("id", "")
			if not c_id.is_empty():
				in_active_team[c_id] = true
				if slot.get("light_cone", "") == lc_id:
					result.append(c_id)

	for c_id in unlocked_characters:
		if in_active_team.has(c_id):
			continue
		var build := get_saved_build(c_id)
		if build.get("light_cone", "") == lc_id:
			result.append(c_id)
	return result

## Проверить, доступен ли конус для персонажа char_id
func can_equip_light_cone(char_id: String, lc_id: String, active_team: Array = []) -> bool:
	if lc_id.is_empty():
		return true
	var cone_data := LightConeRegistry.get_cone(lc_id)
	if cone_data.is_empty():
		return false
	if int(cone_data.get("rarity", 3)) == 3:
		return true
	var total := get_light_cone_total_count(lc_id)
	if total <= 0:
		return false
	var equipped := get_light_cone_equipped_characters(lc_id, active_team)
	if char_id in equipped:
		return true
	return equipped.size() < total

## Снять световой конус с указанного персонажа
func unequip_light_cone_from_character(char_id: String, active_team: Array = []) -> void:
	for slot in active_team:
		if slot != null and slot is Dictionary and slot.get("id", "") == char_id:
			slot["light_cone"] = ""
	if saved_builds.has(char_id):
		saved_builds[char_id]["light_cone"] = ""
		save_game()

## Экипировать световой конус на персонажа (при необходимости сняв с другого персонажа)
func equip_light_cone_to_character(to_char: String, lc_id: String, from_char: String = "", active_team: Array = []) -> void:
	if not from_char.is_empty() and from_char != to_char:
		unequip_light_cone_from_character(from_char, active_team)
	for slot in active_team:
		if slot != null and slot is Dictionary and slot.get("id", "") == to_char:
			slot["light_cone"] = lc_id
	var build := get_saved_build(to_char)
	build["light_cone"] = lc_id
	set_saved_build(to_char, build)
	save_game()

# --- МЕТОДЫ УПРАВЛЕНИЯ РЕЛИКВИЯМИ ---

func add_relic(relic: Dictionary) -> void:
	relic_inventory.append(relic)

func remove_relic(uid: String) -> bool:
	for i in range(relic_inventory.size()):
		if relic_inventory[i].get("uid", "") == uid:
			var eq_to: String = String(relic_inventory[i].get("equipped_to", ""))
			if not eq_to.is_empty():
				unequip_relic(eq_to, String(relic_inventory[i].get("slot", "")))
			relic_inventory.remove_at(i)
			return true
	return false

func get_relic(uid: String) -> Dictionary:
	for r in relic_inventory:
		if r.get("uid", "") == uid:
			return r
	return {}

func equip_relic(char_id: String, slot: String, uid: String) -> void:
	var target_relic := get_relic(uid)
	if target_relic.is_empty():
		return
		
	var prev_char: String = String(target_relic.get("equipped_to", ""))
	if not prev_char.is_empty() and prev_char != char_id:
		unequip_relic(prev_char, slot)
		
	unequip_relic(char_id, slot)
	target_relic["equipped_to"] = char_id
	
	var build := get_saved_build(char_id)
	if not build.has("relics") or not (build["relics"] is Dictionary):
		build["relics"] = {}
	if not build["relics"].has("slots") or not (build["relics"]["slots"] is Dictionary):
		build["relics"]["slots"] = {}
		
	build["relics"]["slots"][slot] = uid
	set_saved_build(char_id, build)

func unequip_relic(char_id: String, slot: String) -> void:
	var build := get_saved_build(char_id)
	if build.has("relics") and build["relics"] is Dictionary and build["relics"].has("slots") and (build["relics"]["slots"] is Dictionary):
		var old_uid: String = String(build["relics"]["slots"].get(slot, ""))
		if not old_uid.is_empty():
			var old_r := get_relic(old_uid)
			if not old_r.is_empty() and old_r.get("equipped_to", "") == char_id:
				old_r["equipped_to"] = ""
			build["relics"]["slots"].erase(slot)
			set_saved_build(char_id, build)
			
	for r in relic_inventory:
		if r.get("equipped_to", "") == char_id and r.get("slot", "") == slot:
			r["equipped_to"] = ""

func get_equipped_relics(char_id: String) -> Dictionary:
	var res: Dictionary = {}
	for r in relic_inventory:
		if r.get("equipped_to", "") == char_id:
			var slot: String = String(r.get("slot", ""))
			res[slot] = r
	if res.is_empty():
		var build := get_saved_build(char_id)
		var custom_r = build.get("custom_relics", {})
		if custom_r is Dictionary and not custom_r.is_empty():
			return custom_r
		if build.has("relics") and build["relics"] is Dictionary and build["relics"].has("slots"):
			var sl = build["relics"]["slots"]
			if sl is Dictionary:
				for s_name in sl:
					if sl[s_name] is Dictionary:
						res[s_name] = sl[s_name]
					elif sl[s_name] is String or sl[s_name] is StringName:
						var r_found := get_relic(String(sl[s_name]))
						if not r_found.is_empty():
							res[s_name] = r_found
	return res

func is_character_unlocked(char_id: String) -> bool:
	return char_id in unlocked_characters

# --- ПРЕСЕТЫ ОТРЯДОВ (СОХРАНЕНИЕ И ЗАГРУЗКА) ---

func save_team_preset(preset_name: String, members: Array, initiator_id: String = "", is_admin: bool = false) -> void:
	var clean_members: Array = []
	for member in members:
		if member != null and member is Dictionary:
			clean_members.append(member.duplicate(true))
		else:
			clean_members.append(null)
	
	var preset_data: Dictionary = {
		"name": preset_name,
		"members": clean_members,
		"initiator": initiator_id,
		"is_admin": is_admin
	}
	if is_admin:
		saved_teams_admin[preset_name] = preset_data
	else:
		saved_teams[preset_name] = preset_data
	
	# Сохраняем в отдельный файл пресета для защиты от стирания
	if not is_test_environment:
		var target_dir := presets_dir + ("admin/" if is_admin else "game/")
		var global_dir := ProjectSettings.globalize_path(target_dir)
		if not DirAccess.dir_exists_absolute(global_dir):
			DirAccess.make_dir_recursive_absolute(global_dir)
		var file_name := preset_name.validate_filename()
		if file_name.is_empty():
			file_name = "preset_%d" % int(Time.get_unix_time_from_system())
		var preset_file := FileAccess.open(target_dir + file_name + ".json", FileAccess.WRITE)
		if preset_file != null:
			preset_file.store_string(JSON.stringify(preset_data, "\t"))
			preset_file.close()

		save_game()

func delete_team_preset(preset_name: String, is_admin: bool = false) -> void:
	var target_dict := saved_teams_admin if is_admin else saved_teams
	if target_dict.has(preset_name):
		target_dict.erase(preset_name)
		if not is_test_environment:
			var file_name := preset_name.validate_filename()
			var target_dir := presets_dir + ("admin/" if is_admin else "game/")
			var p_path := target_dir + file_name + ".json"
			var global_path := ProjectSettings.globalize_path(p_path)
			if FileAccess.file_exists(p_path):
				DirAccess.remove_absolute(global_path)
			save_game()

func get_saved_teams(is_admin: bool = false) -> Dictionary:
	return saved_teams_admin if is_admin else saved_teams

func get_team_preset(preset_name: String, is_admin: bool = false) -> Dictionary:
	var target_dict := saved_teams_admin if is_admin else saved_teams
	if target_dict.has(preset_name):
		return target_dict[preset_name].duplicate(true)
	return {}

# --- СОХРАНЕНИЕ И ЗАГРУЗКА ---

func save_game(trigger_cloud: bool = true) -> bool:
	var data := {
		"coins": coins,
		"shine": shine,
		"relic_shards": relic_shards,
		"mnema_threads": mnema_threads,
		"unlocked_characters": unlocked_characters,
		"unlocked_skins": unlocked_skins,
		"equipped_skins": equipped_skins,
		"unlocked_light_cones": unlocked_light_cones,
		"current_level_progress": current_level_progress,
		"completed_levels": completed_levels,
		"menu_tutorial_completed": menu_tutorial_completed,
		"menu_tutorial_step": menu_tutorial_step,
		"tutorial_skipped": tutorial_skipped,
		"level_stars": level_stars,
		"claimed_star_rewards": claimed_star_rewards,
		"redeemed_promo_codes": redeemed_promo_codes,
		"memory_hall_unlocked_floor": memory_hall_unlocked_floor,
		"memory_hall_stars": memory_hall_stars,
		"memory_hall_claimed_rewards": memory_hall_claimed_rewards,
		"memory_hall_team_1": memory_hall_team_1,
		"memory_hall_team_2": memory_hall_team_2,
		"memory_hall_initiator_1": memory_hall_initiator_1,
		"memory_hall_initiator_2": memory_hall_initiator_2,
		"pure_fiction_unlocked_floor": pure_fiction_unlocked_floor,
		"pure_fiction_stars": pure_fiction_stars,
		"pure_fiction_scores": pure_fiction_scores,
		"pure_fiction_claimed_rewards": pure_fiction_claimed_rewards,
		"pure_fiction_team_1": pure_fiction_team_1,
		"pure_fiction_team_2": pure_fiction_team_2,
		"pure_fiction_cacophony_1": pure_fiction_cacophony_1,
		"pure_fiction_cacophony_2": pure_fiction_cacophony_2,
		"pure_fiction_initiator_1": pure_fiction_initiator_1,
		"pure_fiction_initiator_2": pure_fiction_initiator_2,
		"gacha_5star_pity": gacha_5star_pity,
		"gacha_4star_pity": gacha_4star_pity,
		"gacha_guaranteed_featured": gacha_guaranteed_featured,
		"gacha_weapon_5star_pity": gacha_weapon_5star_pity,
		"gacha_weapon_guaranteed_featured": gacha_weapon_guaranteed_featured,
		"saved_builds": saved_builds,
		"unlocked_eidolons": unlocked_eidolons,
		"saved_teams": saved_teams,
		"saved_teams_admin": saved_teams_admin,
		"last_used_team": last_used_team if not team_members.is_empty() else last_used_team,
		"relic_inventory": relic_inventory,
		"event_data": event_data,
		"daily_quests_data": daily_quests_data,
		"stellar_assimilation_data": stellar_assimilation_data,
		"candy_party_data": candy_party_data,
		"master_volume": master_volume,
		"experimental_battle_ui": experimental_battle_ui,
		"damage_sfx_enabled": damage_sfx_enabled,
		"battle_speed_2x": battle_speed_2x,
		"dev_mode": dev_mode
	}
	if not team_members.is_empty():
		var has_trial_member := false
		for tm in team_members:
			if tm is Dictionary and bool(tm.get("is_trial", false)):
				has_trial_member = true
				break
		if not has_trial_member:
			data["last_used_team"] = team_members.duplicate(true)
	var file := FileAccess.open(save_path, FileAccess.WRITE)
	if file != null:
		file.store_string(JSON.stringify(data))
		file.close()
		if trigger_cloud:
			_trigger_cloud_sync()
		return true
	return false

func _trigger_cloud_sync() -> void:
	if get_tree() != null and get_tree().root != null:
		var net = get_tree().root.get_node_or_null("NetworkManager")
		if net != null and net.get("sync") != null:
			var sync_mgr = net.get("sync")
			if sync_mgr.has_method("sync_to_cloud"):
				sync_mgr.sync_to_cloud()

func load_game() -> bool:
	var loaded_anything := false
	if FileAccess.file_exists(save_path):
		var file := FileAccess.open(save_path, FileAccess.READ)
		if file != null:
			var json_text := file.get_as_text()
			file.close()
			
			var parsed = JSON.parse_string(json_text)
			if parsed is Dictionary:
				coins = int(parsed.get("coins", 300))
				shine = int(parsed.get("shine", 0))
				relic_shards = int(parsed.get("relic_shards", 0))
				mnema_threads = int(parsed.get("mnema_threads", 0))
				unlocked_characters = Array(parsed.get("unlocked_characters", ["vika"]), TYPE_STRING, "", null)
				unlocked_skins = Array(parsed.get("unlocked_skins", []), TYPE_STRING, "", null)
				var raw_eq_skins = parsed.get("equipped_skins", {})
				equipped_skins = raw_eq_skins if raw_eq_skins is Dictionary else {}
				
				var loaded_cones = Array(parsed.get("unlocked_light_cones", []), TYPE_STRING, "", null)
				for c_id in ["database", "archive", "adversary", "arrows", "vitality", "void_dot", "leak", "lullaby", "multiplication", "amber", "apocalypse", "monument_of_silence", "impulse"]:
					if not c_id in loaded_cones:
						loaded_cones.append(c_id)
				unlocked_light_cones = loaded_cones
				
				current_level_progress = int(parsed.get("current_level_progress", 1))
				completed_levels = Array(parsed.get("completed_levels", []), TYPE_STRING, "", null)
				menu_tutorial_completed = bool(parsed.get("menu_tutorial_completed", false))
				menu_tutorial_step = 0 if menu_tutorial_completed else int(parsed.get("menu_tutorial_step", 0))
				if "sara" in unlocked_characters:
					menu_tutorial_completed = true
				tutorial_skipped = bool(parsed.get("tutorial_skipped", false))
				level_stars = parsed.get("level_stars", {})
				# Автовосстановление прогресса: если current_level_progress откатился из-за старого облачного снимка,
				# но в completed_levels / level_stars есть более высокие пройденные уровни — поднимаем прогресс вместо удаления!
				var max_done_lvl: int = 0
				for cl_chk in completed_levels:
					var cl_s := str(cl_chk)
					if cl_s.begins_with("level_") and cl_s.substr(6).is_valid_int():
						max_done_lvl = maxi(max_done_lvl, int(cl_s.substr(6)))
				for k_chk in level_stars:
					var k_s := str(k_chk)
					if k_s.begins_with("level_") and k_s.substr(6).is_valid_int() and int(level_stars[k_chk]) > 0:
						max_done_lvl = maxi(max_done_lvl, int(k_s.substr(6)))
				if max_done_lvl >= current_level_progress:
					current_level_progress = max_done_lvl + 1

				# Санитизация: убираем ошибочные звёзды и прохождения для неоткрытых уровней
				var valid_stars: Dictionary = {}
				for k in level_stars:
					var l_str := str(k)
					if l_str.begins_with("level_"):
						var l_num := int(l_str.replace("level_", ""))
						if l_num < current_level_progress:
							valid_stars[k] = int(level_stars[k])
					else:
						valid_stars[k] = int(level_stars[k])
				level_stars = valid_stars

				var valid_completed: Array[String] = []
				for cl in completed_levels:
					var cl_str := str(cl)
					if cl_str.begins_with("level_"):
						var cl_num := int(cl_str.replace("level_", ""))
						if cl_num < current_level_progress:
							valid_completed.append(cl_str)
					else:
						valid_completed.append(cl_str)
				completed_levels = valid_completed
				claimed_star_rewards = Array(parsed.get("claimed_star_rewards", []), TYPE_STRING, "", null)
				redeemed_promo_codes = Array(parsed.get("redeemed_promo_codes", []), TYPE_STRING, "", null)
				memory_hall_unlocked_floor = int(parsed.get("memory_hall_unlocked_floor", 1))
				memory_hall_stars = parsed.get("memory_hall_stars", {})
				memory_hall_claimed_rewards = Array(parsed.get("memory_hall_claimed_rewards", []), TYPE_STRING, "", null)
				memory_hall_team_1 = Array(parsed.get("memory_hall_team_1", []), TYPE_DICTIONARY, "", null)
				memory_hall_team_2 = Array(parsed.get("memory_hall_team_2", []), TYPE_DICTIONARY, "", null)
				memory_hall_initiator_1 = String(parsed.get("memory_hall_initiator_1", ""))
				memory_hall_initiator_2 = String(parsed.get("memory_hall_initiator_2", ""))
				pure_fiction_unlocked_floor = int(parsed.get("pure_fiction_unlocked_floor", 1))
				pure_fiction_stars = parsed.get("pure_fiction_stars", {})
				pure_fiction_scores = parsed.get("pure_fiction_scores", {})
				pure_fiction_claimed_rewards = Array(parsed.get("pure_fiction_claimed_rewards", []), TYPE_STRING, "", null)
				pure_fiction_team_1 = Array(parsed.get("pure_fiction_team_1", []), TYPE_DICTIONARY, "", null)
				pure_fiction_team_2 = Array(parsed.get("pure_fiction_team_2", []), TYPE_DICTIONARY, "", null)
				pure_fiction_cacophony_1 = String(parsed.get("pure_fiction_cacophony_1", "potential"))
				pure_fiction_cacophony_2 = String(parsed.get("pure_fiction_cacophony_2", "potential"))
				pure_fiction_initiator_1 = String(parsed.get("pure_fiction_initiator_1", ""))
				pure_fiction_initiator_2 = String(parsed.get("pure_fiction_initiator_2", ""))
				gacha_5star_pity = int(parsed.get("gacha_5star_pity", 0))
				gacha_4star_pity = int(parsed.get("gacha_4star_pity", 0))
				gacha_guaranteed_featured = bool(parsed.get("gacha_guaranteed_featured", false))
				gacha_weapon_5star_pity = int(parsed.get("gacha_weapon_5star_pity", 0))
				gacha_weapon_guaranteed_featured = bool(parsed.get("gacha_weapon_guaranteed_featured", false))
				saved_builds = parsed.get("saved_builds", {})
				unlocked_eidolons = parsed.get("unlocked_eidolons", {})
				for c_id in saved_builds:
					if not unlocked_eidolons.has(c_id):
						var e_val: int = int(saved_builds[c_id].get("eidolon", 0))
						if e_val > 0:
							unlocked_eidolons[c_id] = e_val

				saved_teams = parsed.get("saved_teams", {})
				saved_teams_admin = parsed.get("saved_teams_admin", {})
				var raw_lut = parsed.get("last_used_team", [])
				last_used_team.clear()
				if raw_lut is Array:
					for m in raw_lut:
						if m is Dictionary:
							last_used_team.append(m)
				if not last_used_team.is_empty():
					team_members = last_used_team.duplicate(true)
				var raw_relics = parsed.get("relic_inventory", [])
				relic_inventory.clear()
				for r in raw_relics:
					if r is Dictionary:
						relic_inventory.append(r)
				master_volume = int(parsed.get("master_volume", 7))
				experimental_battle_ui = bool(parsed.get("experimental_battle_ui", false))
				apply_audio_volume(master_volume)
				damage_sfx_enabled = bool(parsed.get("damage_sfx_enabled", true))
				battle_speed_2x = bool(parsed.get("battle_speed_2x", false))
				dev_mode = bool(parsed.get("dev_mode", false))

				if parsed.has("daily_quests_data") and parsed["daily_quests_data"] is Dictionary:
					daily_quests_data = parsed["daily_quests_data"]
				if parsed.has("stellar_assimilation_data") and parsed["stellar_assimilation_data"] is Dictionary:
					stellar_assimilation_data = parsed["stellar_assimilation_data"]
				if parsed.has("candy_party_data") and parsed["candy_party_data"] is Dictionary:
					candy_party_data = parsed["candy_party_data"]

				if parsed.has("event_data") and parsed["event_data"] is Dictionary:
					var loaded_events: Dictionary = parsed["event_data"]
					for ev_id in loaded_events:
						if event_data.has(ev_id) and event_data[ev_id] is Dictionary:
							var target_dict: Dictionary = event_data[ev_id]
							var src_dict: Dictionary = loaded_events[ev_id]
							for k in src_dict:
								target_dict[k] = src_dict[k]
						else:
							event_data[ev_id] = loaded_events[ev_id]

				loaded_anything = true

				# Синхронизация equipped_to между saved_builds и relic_inventory
				_sync_equipped_relics_from_builds()

				# Автоматическое восстановление 6 эйдолонов Даши: Права Администратора (только после полной загрузки всех полей!)
				if "dasha_admin" in unlocked_characters and get_unlocked_eidolon("dasha_admin") == 0 and not bool(get_meta("dasha_admin_e6_restored", false)):
					set_unlocked_eidolon("dasha_admin", 6)
					set_meta("dasha_admin_e6_restored", true)
					save_game(false)

	# Дополнительно подгружаем отдельные файлы пресетов из presets_dir
	_load_presets_from_folder(presets_dir + "game/", saved_teams)
	_load_presets_from_folder(presets_dir + "admin/", saved_teams_admin)
	_load_presets_from_folder(presets_dir, saved_teams)

	return loaded_anything

func _load_presets_from_folder(folder_path: String, target_dict: Dictionary) -> void:
	if not DirAccess.dir_exists_absolute(folder_path):
		return
	var dir := DirAccess.open(folder_path)
	if dir != null:
		dir.list_dir_begin()
		var file_name := dir.get_next()
		while file_name != "":
			if not dir.current_is_dir() and file_name.ends_with(".json"):
				var p_file := FileAccess.open(folder_path + file_name, FileAccess.READ)
				if p_file != null:
					var p_text := p_file.get_as_text()
					p_file.close()
					var p_json = JSON.parse_string(p_text)
					if p_json is Dictionary and p_json.has("name"):
						var t_name: String = str(p_json["name"])
						if not target_dict.has(t_name):
							target_dict[t_name] = p_json
			file_name = dir.get_next()
		dir.list_dir_end()

func has_save_file() -> bool:
	return FileAccess.file_exists(save_path)

func add_relic_shards(amount: int) -> void:
	relic_shards += maxi(0, amount)

func consume_relic_shards(amount: int) -> bool:
	if amount <= 0:
		return true
	if relic_shards >= amount:
		relic_shards -= amount
		return true
	return false

func _sync_equipped_relics_from_builds() -> void:
	for char_id in saved_builds:
		var b_val = saved_builds[char_id]
		if b_val is Dictionary and b_val.has("relics") and b_val["relics"] is Dictionary and b_val["relics"].has("slots") and b_val["relics"]["slots"] is Dictionary:
			var slots: Dictionary = b_val["relics"]["slots"]
			for s_name in slots:
				var slot_v = slots[s_name]
				if slot_v is String or slot_v is StringName:
					var r_uid: String = String(slot_v)
					if not r_uid.is_empty():
						var r := get_relic(r_uid)
						if not r.is_empty():
							r["equipped_to"] = char_id

func record_daily_quest_progress(metric: String, amount: int = 1) -> void:
	DailyQuestManager.record_progress(metric, amount)

func complete_stellar_assimilation_level(level: int) -> Dictionary:
	return StellarAssimilationManager.complete_level_today(level)

func complete_candy_party_level(level: int, spent_cycles: int) -> Dictionary:
	return CandyPartyManager.complete_level(level, spent_cycles)
