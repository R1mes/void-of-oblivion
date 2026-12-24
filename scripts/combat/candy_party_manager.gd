class_name CandyPartyManager
extends RefCounted

## Менеджер боевого события «Конфетная вечеринка Сары».
## 5 уровней (сложность 70–80), пробные персонажи (5★ E0 / 4★ E6, 4★ +12 реликвии с 2 саб-статами,
## рекомендуемые 4★/3★ конусы), 12 циклов, оценки B/A/S/S+/SSS+ и уникальные боевые механики.

const VoidSoldier = preload("res://scripts/enemies/void_soldier.gd")
const AntimatterSlave = preload("res://scripts/enemies/antimatter_slave.gd")
const Insurgent = preload("res://scripts/enemies/insurgent.gd")
const PhantomMnemoglyph = preload("res://scripts/enemies/phantom_mnemoglyph.gd")
const EchoDevourer = preload("res://scripts/enemies/echo_devourer.gd")
const CryptKeeperWraith = preload("res://scripts/enemies/crypt_keeper_wraith.gd")
const CitadelCleaner = preload("res://scripts/enemies/citadel_cleaner.gd")
const Infected = preload("res://scripts/enemies/infected.gd")
const VoidArmored = preload("res://scripts/enemies/void_armored.gd")
const BlotEnemy = preload("res://scripts/enemies/blot.gd")
const DistortedMoleEnemy = preload("res://scripts/enemies/distorted_mole.gd")
const LightThiefEnemy = preload("res://scripts/enemies/light_thief.gd")
const EmpyreanMannequinEnemy = preload("res://scripts/enemies/empyrean_mannequin.gd")
const ServerVirus = preload("res://scripts/enemies/server_virus.gd")

const VoidElite = preload("res://scripts/enemies/void_elite.gd")
const HaetteTownBandit = preload("res://scripts/enemies/haette_town_bandit.gd")
const TutorialEliteEnemy = preload("res://scripts/enemies/tutorial_elite.gd")
const MaskedSilhouette = preload("res://scripts/enemies/masked_silhouette.gd")
const OrtofetaminHorror = preload("res://scripts/enemies/ortofetamin_horror.gd")
const ShojiVz = preload("res://scripts/enemies/shoji_vz.gd")

const KyleRebelLeader = preload("res://scripts/enemies/kyle_rebel_leader.gd")
const ChronomasterBoss = preload("res://scripts/enemies/chronomaster_boss.gd")
const VelzebulBoss = preload("res://scripts/enemies/velzebul_boss.gd")
const DistortionBoss = preload("res://scripts/enemies/distortion_boss.gd")
const VoidBoss = preload("res://scripts/enemies/void_boss.gd")

const RelicSystem = preload("res://scripts/data/relic_system.gd")
const CharacterRegistry = preload("res://scripts/data/character_registry.gd")

const MAX_CYCLES: int = 12
const WAVE_CHARGE_THRESHOLD: float = 100000.0
const ORBITAL_CANNON_THRESHOLD: int = 50
const CONSOLE_ENGINE_MAX: int = 200
const PARTY_DMG_THRESHOLD: float = 1000000.0
const PARTY_DURATION_AV: float = 100.0
const MECH_HAND_FIXED_DMG: float = 10000.0

const RATING_ORDER: Array[String] = ["B", "A", "S", "S+", "SSS+"]

const RATING_REWARDS: Dictionary = {
	"B": {"shine": 2, "coins": 0, "relic_shards": 0, "max_cycles": 12, "label": "≤12 ц."},
	"A": {"shine": 3, "coins": 0, "relic_shards": 0, "max_cycles": 10, "label": "≤10 ц."},
	"S": {"shine": 1, "coins": 100, "relic_shards": 0, "max_cycles": 8, "label": "≤8 ц."},
	"S+": {"shine": 0, "coins": 100, "relic_shards": 70, "max_cycles": 6, "label": "≤6 ц."},
	"SSS+": {"shine": 0, "coins": 80, "relic_shards": 50, "max_cycles": 3, "label": "<4 ц."},
}

const LEVEL_CONFIGS: Dictionary = {
	1: {
		"id": 1,
		"title": "Этап 1: Сладкий пролом",
		"archetype": "Пробитие",
		"icon": "💥",
		"accent": Color(1.0, 0.45, 0.25),
		"waves": 5,
		"difficulty": "Сложность 70–72",
		"trial_chars": ["kaori_sky_guardian", "lenskaya_sky_guardian", "dotseva_sky_guardian"],
		"enemies_preview": "5 волн элитных противников • Финальный босс 5-й волны: Владыка Пустоты",
		"feature_short": "Урон Пробития и Суперпробития +50% • Пробитие Элиты: +40 энергии • 100к записи Суперпробития → «Волна» (полный пробой + 200% огн. пробития отряда)",
		"feature_full": "Урон пробития и Суперпробития повышается на 50%. Пробитие уязвимости Элитного противника восстанавливает пробившему эту уязвимость персонажу 40 ед. энергии. Когда персонажи наносят урон Суперпробития, 50% от этого урона записывается. Когда значение достигает 100 000 ед., на врагов падает «Волна», пробивающая все уязвимости и наносящая огненный урон пробития, равный 200% от общего урона пробития союзников.",
	},
	2: {
		"id": 2,
		"title": "Этап 2: Карамельный ливень",
		"archetype": "Периодический урон (DoT)",
		"icon": "🛰️",
		"accent": Color(0.62, 0.35, 1.0),
		"waves": 20,
		"difficulty": "Сложность 72–74",
		"trial_chars": ["shoji", "shoji_swan", "jeff", "naama"],
		"enemies_preview": "20 волн по 5 противников (17 волн обычных + 3 финальные волны по 5 элитных стражей)",
		"feature_short": "DoT урон +50% • Каскад DoT по соседям (50% → 25% → 12.5% → 6.25%) • 50 срабатываний DoT → «Орбитальная пушка» (5 ур. всех 4 ДоТов всем врагам)",
		"feature_full": "Периодический урон увеличен на 50%. Когда противник в свой ход получает периодический урон, ДоТы срабатывают и на соседнем противнике, нанося 50% от общего урона статусов периодического урона на нём. Этот эффект может сработать и дальше, пока эффективность срабатывания ДоТов не станет ниже 6%. Каждый сработавший ДоТ на противнике даёт 1 заряд «Орбитальной пушки». На 50 зарядах Орбитальная пушка выстреливает и накладывает на всех противников Кровотечение, Выветривание, Горение и Шок 5 ур. каждого.",
	},
	3: {
		"id": 3,
		"title": "Этап 3: Бей крота!",
		"archetype": "Бонус-атаки",
		"icon": "🔨",
		"accent": Color(1.0, 0.72, 0.20),
		"waves": 2,
		"difficulty": "Сложность 74–76",
		"trial_chars": ["lenskaya", "sanguinia", "joan"],
		"enemies_preview": "2 волны: 1 усиленный Босс (1 фаза) по центру и 2 элитных противника по флангам",
		"feature_short": "Урон Бонус-атак +50% • 50% шанс повторить Бонус-атаку (до 3 раз) • 4 Бонус-атаки за серию → «Бей крота!» (2 хода): Механическая рука бьёт на 10 000 физ. урона",
		"feature_full": "Урон бонус-атак увеличен на 50%. Когда персонаж совершает Бонус-атаку, он имеет шанс 50% повторить её (до 3 раз за одно использование). Когда на противнике срабатывает 4 бонус-атаки за 1 раз, на него накладывается статус «Бей крота!» на 2 хода. Когда союзник совершает Бонус-атаку по противнику со статусом «Бей крота!», механическая рука проводит по нему Бонус-атаку, наносящую 10 000 физического урона. Пока статус активен, он не может быть наложен заново.",
	},
	4: {
		"id": 4,
		"title": "Этап 4: Разгон Движка",
		"archetype": "Консоль",
		"icon": "⚙️",
		"accent": Color(0.20, 0.90, 0.65),
		"waves": 3,
		"difficulty": "Сложность 76–78",
		"trial_chars": ["isaac_admin", "sara_admin", "arseniy_admin", "dasha_admin"],
		"enemies_preview": "3 кибер-волны (Серверные вирусы, Чистильщики, Кляксы и Сёдзи • Воплощение Зависти)",
		"feature_short": "Бинарный урон +40% и КРИТ со 100% эффективностью • Навык Е: +10 Векторов • Движок (200 Векторов) → все герои Консоли активируют Навык Е (+50% урона)",
		"feature_full": "Бинарный урон повышается на 40%. Бинарный урон теперь может быть критическим со 100% эффективностью. За каждое использование Навыка Е отряд получает 10 Векторов. Каждый полученный Вектор копируется в «Движок» (вместимость 200 ед.). Когда Движок заполняется, все персонажи Консоли немедленно активируют свой Навык Е и наносят им на 50% больше урона.",
	},
	5: {
		"id": 5,
		"title": "Этап 5: Финал — Вечеринка!",
		"archetype": "Финал (Все архетипы)",
		"icon": "🎉",
		"accent": Color(1.0, 0.32, 0.72),
		"waves": 3,
		"difficulty": "Сложность 78–80",
		"trial_chars": [
			"kaori_sky_guardian", "lenskaya_sky_guardian", "dotseva_sky_guardian",
			"shoji", "shoji_swan", "jeff", "naama",
			"lenskaya", "sanguinia", "joan",
			"isaac_admin", "sara_admin", "arseniy_admin", "dasha_admin"
		],
		"enemies_preview": "3 финальные волны элит и боссов с расширенными уязвимостями под любой отряд",
		"feature_short": "Весь урон +200%, Бинарный урон +200% • 1 000 000 урона → «Вечеринка» (100 ИД): Скорость +100%, конфетти и отскок 80% случайного элемента/Бинарного урона до 3 раз",
		"feature_full": "Наносимый урон +200%, наносимый Бинарный урон +200%. Наносимый урон записывается. Когда он достигает 1 000 000 ед., запускается действие «Вечеринка» на 100 индексов действий: всё взрывается конфетти, скорость всех союзников увеличивается на 100%, а при нанесении урона противнику случайная цель на поле боя получает случайный тип урона (включая Бинарный) в размере 80% от изначального урона, который может отскочить до 3 раз с таким же снижением урона (80% → 64% → 51.2%).",
	}
}

# ==============================================================================
# 1. ОЦЕНКИ, ПРОГРЕСС И НАГРАДЫ
# ==============================================================================

static func get_rating_for_cycles(cycles: int) -> String:
	if cycles < 4:
		return "SSS+"
	elif cycles <= 6:
		return "S+"
	elif cycles <= 8:
		return "S"
	elif cycles <= 10:
		return "A"
	elif cycles <= MAX_CYCLES:
		return "B"
	return ""

static func get_rating_rank(rating: String) -> int:
	return RATING_ORDER.find(rating)

static func get_rating_color(rating: String) -> Color:
	match rating:
		"SSS+": return Color(1.0, 0.35, 0.85)
		"S+": return Color(1.0, 0.82, 0.20)
		"S": return Color(1.0, 0.62, 0.22)
		"A": return Color(0.40, 0.85, 1.0)
		"B": return Color(0.55, 0.90, 0.55)
		_: return Color(0.65, 0.68, 0.75)

static func ensure_data_initialized() -> Dictionary:
	var d: Dictionary = TeamConfig.candy_party_data
	if not d.has("levels") or not (d["levels"] is Dictionary):
		d["levels"] = {}
	for lvl in range(1, 6):
		var key := str(lvl)
		if not d["levels"].has(key) or not (d["levels"][key] is Dictionary):
			d["levels"][key] = {
				"best_rating": "",
				"best_cycles": 99,
				"claimed_ratings": []
			}
	TeamConfig.candy_party_data = d
	return d

static func get_level_progress(lvl: int) -> Dictionary:
	var d := ensure_data_initialized()
	return d["levels"].get(str(lvl), {"best_rating": "", "best_cycles": 99, "claimed_ratings": []})

static func complete_level(lvl: int, spent_cycles: int) -> Dictionary:
	var d := ensure_data_initialized()
	var key := str(lvl)
	var prog: Dictionary = d["levels"][key]
	var rating := get_rating_for_cycles(spent_cycles)
	if rating == "":
		return {"rating": "", "cycles": spent_cycles, "new_tiers": [], "unclaimed_count": get_unclaimed_count_for_level(lvl)}

	var prev_best: String = String(prog.get("best_rating", ""))
	if get_rating_rank(rating) > get_rating_rank(prev_best):
		prog["best_rating"] = rating
	var cur_cycles: int = int(prog.get("best_cycles", 99))
	if spent_cycles < cur_cycles:
		prog["best_cycles"] = spent_cycles

	var claimed: Array = prog.get("claimed_ratings", [])
	var reached_idx := get_rating_rank(String(prog["best_rating"]))
	var new_tiers: Array[String] = []
	for idx in range(reached_idx + 1):
		var tier_name: String = RATING_ORDER[idx]
		if not (tier_name in claimed):
			new_tiers.append(tier_name)

	d["levels"][key] = prog
	TeamConfig.candy_party_data = d
	TeamConfig.save_game()
	return {
		"rating": rating,
		"cycles": spent_cycles,
		"new_tiers": new_tiers,
		"unclaimed_count": new_tiers.size(),
		"best_rating": String(prog["best_rating"])
	}

static func is_tier_unlocked(lvl: int, tier_name: String) -> bool:
	var prog := get_level_progress(lvl)
	var best_r: String = String(prog.get("best_rating", ""))
	if best_r.is_empty():
		return false
	return get_rating_rank(best_r) >= get_rating_rank(tier_name)

static func is_tier_claimed(lvl: int, tier_name: String) -> bool:
	var prog := get_level_progress(lvl)
	var claimed: Array = prog.get("claimed_ratings", [])
	return tier_name in claimed

static func claim_tier_reward(lvl: int, tier_name: String) -> Dictionary:
	if not is_tier_unlocked(lvl, tier_name) or is_tier_claimed(lvl, tier_name):
		return {"ok": false, "shine": 0, "coins": 0, "relic_shards": 0}
	var d := ensure_data_initialized()
	var key := str(lvl)
	var prog: Dictionary = d["levels"][key]
	var claimed: Array = prog.get("claimed_ratings", [])
	claimed.append(tier_name)
	prog["claimed_ratings"] = claimed
	d["levels"][key] = prog
	TeamConfig.candy_party_data = d

	var rew: Dictionary = RATING_REWARDS.get(tier_name, {})
	var s_add := int(rew.get("shine", 0))
	var c_add := int(rew.get("coins", 0))
	var sh_add := int(rew.get("relic_shards", 0))
	if s_add > 0:
		TeamConfig.shine += s_add
	if c_add > 0:
		TeamConfig.coins += c_add
	if sh_add > 0:
		TeamConfig.relic_shards += sh_add
	TeamConfig.save_game()
	return {"ok": true, "tier": tier_name, "shine": s_add, "coins": c_add, "relic_shards": sh_add}

static func claim_all_available_for_level(lvl: int) -> Dictionary:
	var total_shine := 0
	var total_coins := 0
	var total_shards := 0
	var claimed_now: Array[String] = []
	for tier_name in RATING_ORDER:
		if is_tier_unlocked(lvl, tier_name) and not is_tier_claimed(lvl, tier_name):
			var r := claim_tier_reward(lvl, tier_name)
			if bool(r.get("ok", false)):
				claimed_now.append(tier_name)
				total_shine += int(r["shine"])
				total_coins += int(r["coins"])
				total_shards += int(r["relic_shards"])
	return {"ok": not claimed_now.is_empty(), "tiers": claimed_now, "shine": total_shine, "coins": total_coins, "relic_shards": total_shards}

static func get_unclaimed_count_for_level(lvl: int) -> int:
	var cnt := 0
	for tier_name in RATING_ORDER:
		if is_tier_unlocked(lvl, tier_name) and not is_tier_claimed(lvl, tier_name):
			cnt += 1
	return cnt

static func get_total_unclaimed_count() -> int:
	var cnt := 0
	for lvl in range(1, 6):
		cnt += get_unclaimed_count_for_level(lvl)
	return cnt

static func get_main_claimed_count() -> int:
	var cnt := 0
	for lvl in range(1, 6):
		for tier_name in ["B", "A", "S"]:
			if is_tier_claimed(lvl, tier_name):
				cnt += 1
	return cnt

static func get_total_claimed_tiers_count() -> int:
	var d := ensure_data_initialized()
	var total := 0
	for lvl in range(1, 6):
		var prog: Dictionary = d["levels"].get(str(lvl), {})
		total += (prog.get("claimed_ratings", []) as Array).size()
	return total

# ==============================================================================
# 2. ПРОБНЫЕ ПЕРСОНАЖИ (5★ E0, 4★ E6, 4★ +12 РЕЛИКВИИ С 2 САБ-СТАТАМИ, 4★/3★ КОНУС)
# ==============================================================================

static func get_trial_char_ids_for_level(lvl: int) -> Array[String]:
	var cfg: Dictionary = LEVEL_CONFIGS.get(lvl, LEVEL_CONFIGS[1])
	var raw: Array = cfg.get("trial_chars", [])
	var res: Array[String] = []
	for id_v in raw:
		res.append(String(id_v))
	return res

static func _make_trial_relic(slot: String, set_id: String, main_stat: String, sub1: String, sub2: String) -> Dictionary:
	var main_val: float = RelicSystem.calculate_main_stat_value(main_stat, 4, 12)
	# Защита от совпадения саб-стата с основным статом
	var s1 := sub1
	var s2 := sub2
	if s1 == main_stat:
		s1 = "speed" if main_stat != "speed" else "atk_pct"
	if s2 == main_stat or s2 == s1:
		for fallback in ["atk_pct", "speed", "hp_pct", "break_effect", "crit_rate", "crit_dmg", "def_pct"]:
			if fallback != main_stat and fallback != s1:
				s2 = fallback
				break
	# 4★ реликвия +12 с 2 заранее настроенными подходящими саб-статами (по 2 средних ролла 4★ каждый)
	var v1: float = RelicSystem.get_substat_step(s1, 4) * 2.5
	var v2: float = RelicSystem.get_substat_step(s2, 4) * 2.5
	return {
		"uid": "trial_%s_%s" % [set_id, slot],
		"set_id": set_id,
		"slot": slot,
		"rarity": 4,
		"level": 12,
		"exp": 0,
		"invested_exp": 0,
		"main_stat": {"type": main_stat, "value": main_val},
		"substats": [
			{"type": s1, "value": v1},
			{"type": s2, "value": v2}
		],
		"equipped_to": ""
	}

static func _make_relic_loadout(cavern_set: String, planar_set: String, body_main: String, feet_main: String, sphere_main: String, rope_main: String, sub1: String, sub2: String) -> Dictionary:
	return {
		"slots": {
			"head": _make_trial_relic("head", cavern_set, "flat_hp", sub1, sub2),
			"hands": _make_trial_relic("hands", cavern_set, "flat_atk", sub1, sub2),
			"body": _make_trial_relic("body", cavern_set, body_main, sub1, sub2),
			"feet": _make_trial_relic("feet", cavern_set, feet_main, sub1, sub2),
			"sphere": _make_trial_relic("sphere", planar_set, sphere_main, sub1, sub2),
			"rope": _make_trial_relic("rope", planar_set, rope_main, sub1, sub2),
		}
	}

static func get_trial_build(char_id: String) -> Dictionary:
	var c_info := CharacterRegistry.get_character(char_id)
	var rarity: int = int(c_info.get("rarity", 5))
	var eidolon: int = 6 if rarity == 4 else 0
	var cone_id: String = ""
	var relics: Dictionary = {}

	match char_id:
		# --- Уровень 1: Пробитие ---
		"kaori_sky_guardian":
			# В рекомендациях 5★ + 3★ (Нити мнемы, Стрелы) -> берём 3★ «Нити мнемы»
			cone_id = "threads_of_mnema"
			relics = _make_relic_loadout("dark_side_defector", "ruins_hq", "atk_pct", "speed", "fire_dmg", "break_effect", "break_effect", "speed")
		"lenskaya_sky_guardian":
			# 4★ персонаж -> E6, рекомендуемый 4★ конус «Прощание перед пробуждением»
			cone_id = "farewell_before_awakening"
			relics = _make_relic_loadout("dark_side_defector", "ruins_hq", "atk_pct", "speed", "imaginary_dmg", "break_effect", "break_effect", "speed")
		"dotseva_sky_guardian":
			# 4★ персонаж -> E6, в рекомендациях только 5★ -> берём 3★ Гармонии «Колыбельная»
			cone_id = "lullaby"
			relics = _make_relic_loadout("bereft_future", "detroit", "hp_pct", "speed", "hp_pct", "break_effect", "speed", "break_effect")

		# --- Уровень 2: ДоТы ---
		"shoji":
			# 5★ E0, рекомендуемый 4★ «Что есть реальность?»
			cone_id = "what_is_reality"
			relics = _make_relic_loadout("lost_self", "detroit", "atk_pct", "speed", "fire_dmg", "atk_pct", "atk_pct", "speed")
		"shoji_swan":
			# 5★ E0, рекомендуемый 4★ «Танец при луне»
			cone_id = "moon_dance"
			relics = _make_relic_loadout("bereft_future", "detroit", "atk_pct", "speed", "wind_dmg", "atk_pct", "atk_pct", "speed")
		"jeff":
			# 5★ E0, рекомендуемый 4★ «Запах из медкабинета»
			cone_id = "medical_smell"
			relics = _make_relic_loadout("biology_doctor", "eternal_elysium", "heal", "speed", "hp_pct", "err", "speed", "hp_pct")
		"naama":
			# 4★ E6, рекомендуемый 4★ «Что есть реальность?»
			cone_id = "what_is_reality"
			relics = _make_relic_loadout("lost_self", "detroit", "ehr", "speed", "wind_dmg", "atk_pct", "ehr", "atk_pct")

		# --- Уровень 3: Бонус-атаки ---
		"lenskaya":
			# 5★ E0, рекомендуемый 4★ «Пробуждение зверя»
			cone_id = "beast_awakening"
			relics = _make_relic_loadout("galilean", "irkutsk", "crit_rate", "speed", "ice_dmg", "atk_pct", "crit_rate", "crit_dmg")
		"sanguinia":
			# 5★ E0, рекомендуемый 4★ «Я создам лучший мир»
			cone_id = "better_world"
			relics = _make_relic_loadout("galilean", "irkutsk", "crit_rate", "speed", "fire_dmg", "atk_pct", "crit_rate", "crit_dmg")
		"joan":
			# 4★ E6, рекомендуемый 4★ «Забудь прошлое «Я»»
			cone_id = "forget_past_self"
			relics = _make_relic_loadout("galilean", "irkutsk", "crit_rate", "speed", "lightning_dmg", "atk_pct", "crit_rate", "crit_dmg")

		# --- Уровень 4: Консоль ---
		"isaac_admin":
			# 5★ E0, рекомендуемый 4★ «Отголоски прошлого»
			cone_id = "echoes_of_the_past"
			relics = _make_relic_loadout("damaged_strings", "server_depths", "crit_rate", "speed", "phys_dmg", "atk_pct", "crit_rate", "crit_dmg")
		"sara_admin":
			# 5★ E0, рекомендуемый 4★ «Поместить в карантин»
			cone_id = "quarantine"
			relics = _make_relic_loadout("bereft_future", "server_depths", "atk_pct", "speed", "lightning_dmg", "err", "speed", "atk_pct")
		"arseniy_admin":
			# 4★ E6, рекомендуемый 4★ «Танец при луне»
			cone_id = "moon_dance"
			relics = _make_relic_loadout("damaged_strings", "server_depths", "crit_rate", "speed", "quantum_dmg", "atk_pct", "crit_rate", "crit_dmg")
		"dasha_admin":
			# 4★ E6, рекомендуемый 4★ «Начало новой жизни»
			cone_id = "new_life_start"
			relics = _make_relic_loadout("dying_planet", "japan_island", "def_pct", "speed", "def_pct", "def_pct", "def_pct", "speed")
		_:
			cone_id = "arrows"
			relics = _make_relic_loadout("lost_self", "detroit", "atk_pct", "speed", "atk_pct", "atk_pct", "atk_pct", "speed")

	return {
		"id": char_id,
		"eidolon": eidolon,
		"light_cone_id": cone_id,
		"relics": relics,
		"is_trial": true
	}

# ==============================================================================
# 3. ГЕНЕРАЦИЯ ВОЛН ПРОТИВНИКОВ (СЛОЖНОСТЬ 70–80, СБАЛАНСИРОВАННЫЕ ПОД АРХЕТИПЫ)
# ==============================================================================

static func _configure_enemy(u: CombatUnit, slot_idx: int, hp: float, atk: float, def_val: float, tgh: float, spd: float, is_el: bool, is_b: bool, extra_weaknesses: Array = [], custom_name: String = "") -> CombatUnit:
	u.slot_index = slot_idx
	u.stats.max_hp = hp
	u.stats.hp = hp
	u.stats.atk = atk
	u.stats.def = def_val
	u.max_toughness = tgh
	u.toughness = tgh
	if spd > 0.0:
		u.stats.spd = spd
	u.is_elite = is_el or is_b
	u.set_meta("is_boss", is_b)
	u.set_meta("base_hp_original", hp)
	u.set_meta("base_atk_original", atk)
	u.set_meta("base_def_original", def_val)
	u.set_meta("max_phases", 1)
	u.set_meta("phase", 1)
	for w in extra_weaknesses:
		if not (w in u.weaknesses):
			u.weaknesses.append(w)
	if not custom_name.is_empty():
		u.display_name = custom_name
	u.recalculate_action_value()
	u.reset_action_value()
	return u

static func get_total_waves(lvl: int) -> int:
	return int(LEVEL_CONFIGS.get(lvl, LEVEL_CONFIGS[1]).get("waves", 3))

static func get_wave_enemies(lvl: int, wave: int) -> Array[CombatUnit]:
	var list: Array[CombatUnit] = []
	match lvl:
		1:
			# 5 волн элитных врагов под Пробитие (Огонь + Мнимый), 5-я волна — Босс пробития (слегка усилено под S)
			var brk_w := [CombatConstants.Element.FIRE, CombatConstants.Element.IMAGINARY]
			match wave:
				1:
					list.append(_configure_enemy(HaetteTownBandit.create_unit(0), 0, 185000.0, 1520.0, 1180.0, 100.0, 120.0, true, false, brk_w))
					list.append(_configure_enemy(TutorialEliteEnemy.create_unit(1), 1, 210000.0, 1580.0, 1200.0, 110.0, 124.0, true, false, brk_w))
				2:
					list.append(_configure_enemy(VoidElite.create_unit(), 0, 205000.0, 1620.0, 1220.0, 110.0, 122.0, true, false, brk_w))
					list.append(_configure_enemy(MaskedSilhouette.create_unit(), 1, 225000.0, 1680.0, 1240.0, 110.0, 126.0, true, false, brk_w))
				3:
					list.append(_configure_enemy(OrtofetaminHorror.create_unit(), 0, 220000.0, 1700.0, 1260.0, 120.0, 124.0, true, false, brk_w))
					list.append(_configure_enemy(HaetteTownBandit.create_unit(1), 1, 238000.0, 1740.0, 1260.0, 120.0, 127.0, true, false, brk_w))
				4:
					list.append(_configure_enemy(TutorialEliteEnemy.create_unit(0), 0, 238000.0, 1780.0, 1280.0, 120.0, 127.0, true, false, brk_w))
					list.append(_configure_enemy(VoidElite.create_unit(), 1, 255000.0, 1820.0, 1300.0, 130.0, 130.0, true, false, brk_w))
				_:
					# Волна 5: Босс пробития по центру + элитные стражи
					list.append(_configure_enemy(HaetteTownBandit.create_unit(0), 0, 215000.0, 1760.0, 1280.0, 110.0, 126.0, true, false, brk_w))
					list.append(_configure_enemy(VoidBoss.create_unit(), 1, 575000.0, 1980.0, 1380.0, 210.0, 134.0, true, true, brk_w, "Карамельный Владыка Пустоты"))
					list.append(_configure_enemy(TutorialEliteEnemy.create_unit(2), 2, 215000.0, 1760.0, 1280.0, 110.0, 126.0, true, false, brk_w))

		2:
			# 20 волн по 5 противников на каждой волне: 1-17 обычные враги, 18-20 элитные
			# На каждом противнике со старта волны уже 3 ур. Опьянения и 1 Горение Сёдзи
			var dot_w := [CombatConstants.Element.FIRE, CombatConstants.Element.WIND, CombatConstants.Element.LIGHTNING]
			if wave <= 17:
				var hp_reg: float = 12500.0 + float(wave - 1) * 550.0
				var atk_reg: float = 820.0 + float(wave - 1) * 16.0
				var def_reg: float = 880.0 + float(wave - 1) * 8.0
				var spd_reg: float = 152.0 + float(wave % 4) * 5.0
				var pool: Array = [
					Callable(CitadelCleaner, "create_unit"),
					Callable(Infected, "create_unit"),
					Callable(AntimatterSlave, "create_unit"),
					Callable(PhantomMnemoglyph, "create_unit"),
					Callable(VoidSoldier, "create_unit"),
					Callable(DistortedMoleEnemy, "create_unit"),
					Callable(BlotEnemy, "create_unit")
				]
				for s in range(5):
					var idx: int = (wave * 5 + s) % pool.size()
					var u: CombatUnit = pool[idx].call()
					list.append(_configure_enemy(u, s, hp_reg, atk_reg, def_reg, 50.0, spd_reg, false, false, dot_w))
			else:
				# Волны 18, 19, 20: по 5 элитных противников
				var tier: int = wave - 18
				var hp_el: float = 55000.0 + float(tier) * 12000.0
				var atk_el: float = 1120.0 + float(tier) * 65.0
				var def_el: float = 1080.0 + float(tier) * 24.0
				var elites_w: Array = []
				if wave == 18:
					elites_w = [VoidElite.create_unit(), HaetteTownBandit.create_unit(1), MaskedSilhouette.create_unit(), TutorialEliteEnemy.create_unit(3), VoidElite.create_unit()]
				elif wave == 19:
					elites_w = [OrtofetaminHorror.create_unit(), TutorialEliteEnemy.create_unit(1), HaetteTownBandit.create_unit(2), MaskedSilhouette.create_unit(), OrtofetaminHorror.create_unit()]
				else:
					elites_w = [MaskedSilhouette.create_unit(), HaetteTownBandit.create_unit(1), ShojiVz.create_unit(), TutorialEliteEnemy.create_unit(3), OrtofetaminHorror.create_unit()]
				for s in range(5):
					list.append(_configure_enemy(elites_w[s], s, hp_el, atk_el, def_el, 110.0, 145.0, true, false, dot_w))

		3:
			# 2 волны: по 1 жирному однофазовому боссу в центре + 2 элитных по флангам
			var fua_w := [CombatConstants.Element.ICE, CombatConstants.Element.FIRE, CombatConstants.Element.LIGHTNING]
			if wave == 1:
				list.append(_configure_enemy(VoidElite.create_unit(), 0, 340000.0, 1540.0, 1260.0, 140.0, 122.0, true, false, fua_w))
				list.append(_configure_enemy(ChronomasterBoss.create_unit(), 1, 900000.0, 1800.0, 1380.0, 220.0, 130.0, true, true, fua_w, "Хрономастер (Босс)"))
				list.append(_configure_enemy(HaetteTownBandit.create_unit(2), 2, 340000.0, 1540.0, 1260.0, 140.0, 122.0, true, false, fua_w))
			else:
				list.append(_configure_enemy(OrtofetaminHorror.create_unit(), 0, 380000.0, 1620.0, 1280.0, 150.0, 125.0, true, false, fua_w))
				list.append(_configure_enemy(VelzebulBoss.create_unit(), 1, 1050000.0, 1900.0, 1420.0, 240.0, 134.0, true, true, fua_w, "Вельзевул • Арена кротов"))
				list.append(_configure_enemy(MaskedSilhouette.create_unit(), 2, 380000.0, 1620.0, 1280.0, 150.0, 125.0, true, false, fua_w))

		4:
			# Консоль: 3 кибер-волны под Бинарный АоЕ-урон и Движок (облегчено, без щита Искажения)
			var con_w := [CombatConstants.Element.PHYSICAL, CombatConstants.Element.LIGHTNING, CombatConstants.Element.QUANTUM, CombatConstants.Element.IMAGINARY]
			match wave:
				1:
					list.append(_configure_enemy(CitadelCleaner.create_unit(), 0, 390000.0, 1600.0, 1220.0, 90.0, 122.0, false, false, con_w))
					list.append(_configure_enemy(ServerVirus.create_unit(), 1, 660000.0, 1780.0, 1280.0, 130.0, 126.0, true, false, con_w))
					list.append(_configure_enemy(BlotEnemy.create_unit(), 2, 390000.0, 1600.0, 1220.0, 90.0, 122.0, false, false, con_w))
				2:
					list.append(_configure_enemy(ServerVirus.create_unit(), 0, 640000.0, 1780.0, 1300.0, 120.0, 125.0, true, false, con_w))
					list.append(_configure_enemy(HaetteTownBandit.create_unit(1), 1, 820000.0, 1860.0, 1340.0, 150.0, 130.0, true, false, con_w))
					list.append(_configure_enemy(ServerVirus.create_unit(), 2, 640000.0, 1780.0, 1300.0, 120.0, 125.0, true, false, con_w))
				_:
					list.append(_configure_enemy(ServerVirus.create_unit(), 0, 660000.0, 1850.0, 1320.0, 130.0, 128.0, true, false, con_w))
					list.append(_configure_enemy(ShojiVz.create_unit(), 1, 1460000.0, 2020.0, 1400.0, 200.0, 132.0, true, true, con_w, "Сёдзи • Воплощение Зависти"))
					list.append(_configure_enemy(ServerVirus.create_unit(), 2, 660000.0, 1850.0, 1320.0, 130.0, 128.0, true, false, con_w))

		5:
			# Финал: 3 грандиозные волны с широкими уязвимостями (Искажение перенесено сюда!)
			var all_w := [
				CombatConstants.Element.PHYSICAL, CombatConstants.Element.FIRE,
				CombatConstants.Element.ICE, CombatConstants.Element.LIGHTNING,
				CombatConstants.Element.WIND, CombatConstants.Element.QUANTUM,
				CombatConstants.Element.IMAGINARY
			]
			match wave:
				1:
					list.append(_configure_enemy(TutorialEliteEnemy.create_unit(0), 0, 610000.0, 1580.0, 1260.0, 130.0, 126.0, true, false, all_w))
					list.append(_configure_enemy(HaetteTownBandit.create_unit(1), 1, 820000.0, 1680.0, 1300.0, 160.0, 130.0, true, false, all_w))
					list.append(_configure_enemy(MaskedSilhouette.create_unit(), 2, 610000.0, 1580.0, 1260.0, 130.0, 126.0, true, false, all_w))
				2:
					list.append(_configure_enemy(ServerVirus.create_unit(), 0, 720000.0, 1660.0, 1320.0, 140.0, 128.0, true, false, all_w))
					list.append(_configure_enemy(DistortionBoss.create_unit(1), 1, 1320000.0, 1820.0, 1380.0, 220.0, 134.0, true, true, all_w, "Искажение Вечеринки"))
					list.append(_configure_enemy(OrtofetaminHorror.create_unit(), 2, 720000.0, 1660.0, 1320.0, 140.0, 128.0, true, false, all_w))
				_:
					list.append(_configure_enemy(VoidElite.create_unit(), 0, 850000.0, 1740.0, 1360.0, 150.0, 130.0, true, false, all_w))
					list.append(_configure_enemy(VoidBoss.create_unit(), 1, 2320000.0, 1960.0, 1440.0, 260.0, 138.0, true, true, all_w, "Король Конфетной Пустоты"))
					list.append(_configure_enemy(KyleRebelLeader.create_unit(), 2, 850000.0, 1740.0, 1360.0, 150.0, 130.0, true, false, all_w))
	return list

# ==============================================================================
# 4. БОЕВЫЕ МЕХАНИКИ 5 УРОВНЕЙ (ХУКИ ДЛЯ BATTLE_MANAGER)
# ==============================================================================

static func get_level_from_mode(battle_mode: String) -> int:
	if battle_mode.begins_with("candy_party_"):
		return int(battle_mode.trim_prefix("candy_party_"))
	return 0

static func setup_battle_state(bm: BattleManager, lvl: int) -> void:
	bm.candy_party_level = lvl
	bm.candy_party_wave = 1
	bm.candy_party_total_waves = get_total_waves(lvl)
	bm.candy_wave_charge = 0.0
	bm.candy_orbital_charges = 0
	bm.candy_engine_vectors = 0
	bm.candy_party_dmg_meter = 0.0
	bm.candy_party_active = false
	bm.candy_party_remaining_av = 0.0
	bm.set_meta("cycles_limited", true)
	bm.set_meta("cycle_limit", MAX_CYCLES + 1) # Разрешаем полный 12-й цикл (поражение при > 12)
	bm.set_meta("candy_party_level", lvl)

	if lvl == 1:
		for u in bm.get_all_allies_and_memosprites(false):
			u.set_meta("candy_party_break_boost", 0.50)

	bm.enemies.clear()
	var init_enemies := get_wave_enemies(lvl, 1)
	for e in init_enemies:
		bm._apply_admin_enemy_hp_multiplier(e)
		bm.enemies.append(e)
	if lvl == 2:
		apply_stage2_wave_starting_dots(bm, bm.enemies)

	var cfg: Dictionary = LEVEL_CONFIGS.get(lvl, LEVEL_CONFIGS[1])
	bm.log_message("🍬 Конфетная вечеринка Сары — %s (%s)!" % [String(cfg["title"]), String(cfg["archetype"])])
	bm.log_message("✨ %s" % String(cfg["feature_short"]))
	bm.candy_party_state_changed.emit(get_hud_state(bm))

static func get_hud_state(bm: BattleManager) -> Dictionary:
	var lvl: int = bm.candy_party_level
	return {
		"level": lvl,
		"wave": bm.candy_party_wave,
		"total_waves": bm.candy_party_total_waves,
		"wave_charge": bm.candy_wave_charge,
		"wave_max": WAVE_CHARGE_THRESHOLD,
		"orbital_charges": bm.candy_orbital_charges,
		"orbital_max": ORBITAL_CANNON_THRESHOLD,
		"engine_vectors": bm.candy_engine_vectors,
		"engine_max": CONSOLE_ENGINE_MAX,
		"party_dmg": bm.candy_party_dmg_meter,
		"party_max": PARTY_DMG_THRESHOLD,
		"party_active": bm.candy_party_active,
		"party_av": bm.candy_party_remaining_av,
		"party_max_av": PARTY_DURATION_AV
	}

# --- Уровень 1: Пробитие ---
static func on_elite_weakness_broken(bm: BattleManager, attacker: CombatUnit, target: CombatUnit) -> void:
	if bm.candy_party_level != 1 or target == null or attacker == null or not attacker.is_ally:
		return
	if target.is_elite or bool(target.get_meta("is_boss", false)):
		var recipient: CombatUnit = attacker
		if attacker is Memosprite and (attacker as Memosprite).owner != null:
			recipient = (attacker as Memosprite).owner
		elif attacker.has_meta("owner_unit"):
			var own := attacker.get_meta("owner_unit") as CombatUnit
			if own != null:
				recipient = own
		recipient.gain_energy(40.0)
		bm.unit_updated.emit(recipient)
		bm.log_message("🍬 [Сладкий пролом] Пробитие Элиты %s! %s восстанавливает 40 ед. энергии!" % [target.display_name, recipient.display_name])

static func on_super_break_dealt(bm: BattleManager, dealt: float, attacker: CombatUnit) -> void:
	if bm.candy_party_level != 1 or dealt <= 0.0:
		return
	if bm.has_meta("candy_wave_firing"):
		return
	bm.candy_wave_charge += dealt * 0.50
	if bm.candy_wave_charge >= WAVE_CHARGE_THRESHOLD:
		bm.candy_wave_charge = maxf(0.0, bm.candy_wave_charge - WAVE_CHARGE_THRESHOLD)
		_trigger_candy_wave(bm, attacker)
	bm.candy_party_state_changed.emit(get_hud_state(bm))

static func _trigger_candy_wave(bm: BattleManager, source: CombatUnit) -> void:
	bm.set_meta("candy_wave_firing", true)
	var living_enemies: Array[CombatUnit] = bm.get_living_enemies()
	var living_allies: Array[CombatUnit] = bm.get_all_allies_and_memosprites(true)
	var caster: CombatUnit = source if (source != null and source.is_alive() and source.is_ally) else (living_allies[0] if not living_allies.is_empty() else null)
	bm.log_message("🌊 [ВОЛНА ПРОБИТИЯ!] Накоплено 100 000 ед.! Обрушивается Огненная Волна на всех врагов!")
	bm.candy_party_effect_triggered.emit("candy_wave", {"enemies": living_enemies.size()})
	if caster != null:
		for enemy in living_enemies:
			if not enemy.is_alive():
				continue
			# Пробивает все уязвимости цели
			if not enemy.statuses.toughness_broken and enemy.toughness > 0.0:
				var need_mult: float = ceilf(enemy.toughness / 30.0) + 2.0
				ToughnessSystem.apply_weakness_hit(caster, enemy, bm, need_mult, true)
			if not enemy.is_alive():
				continue
			# 200% от общего урона пробития союзников (Огненный урон пробития)
			var combined_break: float = 0.0
			for ally in living_allies:
				combined_break += DamageCalculator.calc_break_damage(ally, enemy, 1.0, CombatConstants.Element.FIRE)
			var wave_dmg: float = combined_break * 2.0
			var actual: float = bm.deal_damage(enemy, wave_dmg, caster, CombatConstants.Element.FIRE, false, "Break")
			bm.log_message("🔥 Волна пробития по %s: %d огненного урона пробития!" % [enemy.display_name, int(actual)])
	bm.remove_meta("candy_wave_firing")

# --- Уровень 2: ДоТы & Орбитальная пушка ---
static func apply_stage2_wave_starting_dots(bm: BattleManager, wave_enemies: Array[CombatUnit]) -> void:
	if bm == null or bm.candy_party_level != 2:
		return
	var has_naama := false
	var has_shoji := false
	for ally in bm.allies:
		if ally == null:
			continue
		if ally.id == "naama":
			has_naama = true
		elif ally.id == "shoji":
			has_shoji = true
	if not has_naama and not has_shoji:
		return
	for e in wave_enemies:
		if e == null:
			continue
		if has_naama:
			e.set_meta("naama_intox_stacks", maxi(int(e.get_meta("naama_intox_stacks", 0)), 3))
		if has_shoji:
			e.set_meta("shoji_burn_stacks", maxi(int(e.get_meta("shoji_burn_stacks", 0)), 1))
			e.set_meta("shoji_burn_turns", maxi(int(e.get_meta("shoji_burn_turns", 0)), 3))

static func add_orbital_cannon_charge(bm: BattleManager, amount: int = 1) -> void:
	if bm.candy_party_level != 2 or amount <= 0:
		return
	if bm.has_meta("candy_cannon_firing"):
		return
	bm.candy_orbital_charges += amount
	if bm.candy_orbital_charges >= ORBITAL_CANNON_THRESHOLD:
		bm.candy_orbital_charges -= ORBITAL_CANNON_THRESHOLD
		_fire_orbital_cannon(bm)
	bm.candy_party_state_changed.emit(get_hud_state(bm))

static func _fire_orbital_cannon(bm: BattleManager) -> void:
	bm.set_meta("candy_cannon_firing", true)
	var enemies_list: Array[CombatUnit] = bm.get_living_enemies()
	bm.log_message("🛰️ [ОРБИТАЛЬНАЯ ПУШКА!] 50 зарядов достигнуто! Залп по полю боя: Кровотечение, Выветривание, Горение и Шок 5 ур. всем врагам!")
	bm.candy_party_effect_triggered.emit("orbital_cannon", {"targets": enemies_list.size()})
	for e in enemies_list:
		if not e.is_alive():
			continue
		e.set_meta("candy_dot_bleed_stacks", 5)
		e.set_meta("candy_dot_bleed_turns", 3)
		e.set_meta("candy_dot_wind_stacks", 5)
		e.set_meta("candy_dot_wind_turns", 3)
		e.set_meta("candy_dot_burn_stacks", 5)
		e.set_meta("candy_dot_burn_turns", 3)
		e.set_meta("candy_dot_shock_stacks", 5)
		e.set_meta("candy_dot_shock_turns", 3)
		bm.unit_updated.emit(e)
	bm.remove_meta("candy_cannon_firing")

static func process_orbital_dots_on_turn_start(unit: CombatUnit, bm: BattleManager) -> void:
	if unit == null or not unit.is_alive() or unit.is_ally:
		return
	var caster: CombatUnit = bm._get_last_attacker_or_default()
	if caster == null:
		return
	var dot_defs := [
		["candy_dot_bleed", "Кровотечение", CombatConstants.Element.PHYSICAL, 0.28],
		["candy_dot_wind", "Выветривание", CombatConstants.Element.WIND, 0.26],
		["candy_dot_burn", "Горение", CombatConstants.Element.FIRE, 0.28],
		["candy_dot_shock", "Шок", CombatConstants.Element.LIGHTNING, 0.26],
	]
	for d in dot_defs:
		var prefix: String = d[0]
		var lbl: String = d[1]
		var elem: int = int(d[2])
		var mult: float = float(d[3])
		var stacks: int = int(unit.get_meta(prefix + "_stacks", 0))
		var turns: int = int(unit.get_meta(prefix + "_turns", 0))
		if stacks > 0 and turns > 0 and unit.is_alive():
			var base_dot: float = DamageCalculator.calc_dot_damage(caster, mult * float(stacks))
			var dealt: float = bm.deal_damage(unit, base_dot, caster, elem, false, "DoT")
			bm.log_message("🛰️ [Орбит. %s ур.%d] на %s: %d урона." % [lbl, stacks, unit.display_name, int(dealt)])
			turns -= 1
			unit.set_meta(prefix + "_turns", turns)
			if turns <= 0:
				unit.remove_meta(prefix + "_stacks")
				unit.remove_meta(prefix + "_turns")

static func explode_orbital_dots(target: CombatUnit, attacker: CombatUnit, bm: BattleManager, efficiency: float) -> int:
	if target == null or not target.is_alive():
		return 0
	var caster: CombatUnit = attacker if attacker != null else bm._get_last_attacker_or_default()
	if caster == null:
		return 0
	var exploded := 0
	var dot_defs := [
		["candy_dot_bleed", "Кровотечение", CombatConstants.Element.PHYSICAL, 0.28],
		["candy_dot_wind", "Выветривание", CombatConstants.Element.WIND, 0.26],
		["candy_dot_burn", "Горение", CombatConstants.Element.FIRE, 0.28],
		["candy_dot_shock", "Шок", CombatConstants.Element.LIGHTNING, 0.26],
	]
	for d in dot_defs:
		var prefix: String = d[0]
		var elem: int = int(d[2])
		var mult: float = float(d[3])
		var stacks: int = int(target.get_meta(prefix + "_stacks", 0))
		var turns: int = int(target.get_meta(prefix + "_turns", 0))
		if stacks > 0 and turns > 0 and target.is_alive():
			var base_dot: float = DamageCalculator.calc_dot_damage(caster, mult * float(stacks))
			bm.deal_damage(target, base_dot * efficiency, caster, elem, false, "DoT")
			exploded += 1
	return exploded

static func trigger_dot_cascade_on_enemy_turn(enemy: CombatUnit, bm: BattleManager) -> void:
	if bm.candy_party_level != 2 or enemy == null or bm.has_meta("candy_dot_cascade_active"):
		return
	var living: Array[CombatUnit] = bm.get_living_enemies()
	if living.size() < 2:
		return
	bm.set_meta("candy_dot_cascade_active", true)
	var caster: CombatUnit = bm._get_last_attacker_or_default()
	# Распространение по соседним целям влево и вправо с делением эффективности пополам, пока >= 6%
	var origin_slot: int = enemy.slot_index
	var eff: float = 0.50
	var frontier: Array[CombatUnit] = [enemy]
	var prev_node: CombatUnit = null
	var step: int = 0
	while eff >= 0.06 and step < 4:
		var next_frontier: Array[CombatUnit] = []
		var triggered_this_step: Array[CombatUnit] = []
		for cur in frontier:
			var neighbors := _get_adjacent_enemies(cur, bm)
			for nb in neighbors:
				if nb != null and nb.is_alive() and not (nb in triggered_this_step) and (nb != prev_node or bm.get_living_enemies().size() == 2):
					triggered_this_step.append(nb)
					var cnt: int = bm.explode_dots(nb, caster, eff)
					if cnt > 0:
						bm.log_message("☣️ [Каскад DoT %.1f%%] ДоТы сработали на соседе %s!" % [eff * 100.0, nb.display_name])
						next_frontier.append(nb)
		if next_frontier.is_empty():
			break
		prev_node = frontier[0] if not frontier.is_empty() else null
		frontier = next_frontier
		eff *= 0.50
		step += 1
	bm.remove_meta("candy_dot_cascade_active")

static func _get_adjacent_enemies(target: CombatUnit, bm: BattleManager) -> Array[CombatUnit]:
	var res: Array[CombatUnit] = []
	var living: Array[CombatUnit] = bm.get_living_enemies()
	living.sort_custom(func(a, b): return a.slot_index < b.slot_index)
	var idx := living.find(target)
	if idx == -1:
		# Если исходный враг уже погиб от ДоТа в свой ход, ищем ближайших по slot_index
		for e in living:
			if absi(e.slot_index - target.slot_index) <= 1:
				res.append(e)
		return res
	if idx - 1 >= 0:
		res.append(living[idx - 1])
	if idx + 1 < living.size():
		res.append(living[idx + 1])
	return res

# --- Уровень 3: Бонус-атаки & «Бей крота!» ---
static func on_fua_hit(bm: BattleManager, attacker: CombatUnit, target: CombatUnit, dealt: float, elem: int, tag_override: String) -> void:
	if bm.candy_party_level != 3 or attacker == null or not attacker.is_ally or target == null or dealt <= 0.0:
		return
	if tag_override == "candy_mech_hand_fua":
		return

	# 1. Счётчик бонус-атак по цели за текущее действие (для статуса «Бей крота!»)
	var cur_act_id: int = bm.current_attack_action_id
	var last_act_id: int = int(target.get_meta("candy_fua_chain_act_id", -1))
	var chain_cnt: int = int(target.get_meta("candy_fua_chain_count", 0))
	if last_act_id != cur_act_id:
		chain_cnt = 0
		target.set_meta("candy_fua_chain_act_id", cur_act_id)
	chain_cnt += 1
	target.set_meta("candy_fua_chain_count", chain_cnt)

	# 2. Если на враге уже есть «Бей крота!» -> Механическая рука бьёт на 10 000 физ. урона!
	if target.is_alive() and int(target.get_meta("candy_whack_mole_turns", 0)) > 0:
		bm.log_message("🦾 [Механическая рука] Удар по «Бей крота!» на %s: 10 000 физ. урона!" % target.display_name)
		bm.candy_party_effect_triggered.emit("mech_hand", {"target": target.display_name, "damage": int(MECH_HAND_FIXED_DMG)})
		bm.deal_damage(target, MECH_HAND_FIXED_DMG, attacker, CombatConstants.Element.PHYSICAL, false, "candy_mech_hand_fua")
	elif target.is_alive() and chain_cnt >= 4 and int(target.get_meta("candy_whack_mole_turns", 0)) <= 0:
		target.set_meta("candy_whack_mole_turns", 2)
		target.set_meta("candy_fua_chain_count", 0)
		bm.unit_updated.emit(target)
		bm.log_message("🔨 [БЕЙ КРОТА!] 4 бонус-атаки за серию по %s! Наложен статус «Бей крота!» на 2 хода!" % target.display_name)
		bm.candy_party_effect_triggered.emit("whack_mole_applied", {"target": target.display_name})

	# 3. 50% шанс повторить бонус-атаку до 3 раз за одно использование
	if tag_override != "candy_fua_repeat_fua" and not bm.has_meta("candy_fua_repeating"):
		bm.set_meta("candy_fua_repeating", true)
		var repeats: int = 0
		while repeats < 3 and randf() < 0.50:
			repeats += 1
			var strike_target: CombatUnit = target
			if not strike_target.is_alive():
				var liv := bm.get_living_enemies()
				if liv.is_empty():
					break
				strike_target = liv[randi() % liv.size()]
			bm.log_message("🔁 [Повтор Бонус-атаки %d/3] %s повторяет удар по %s!" % [repeats, attacker.display_name, strike_target.display_name])
			var rep_elem: int = elem if elem >= 0 else int(attacker.element)
			bm.deal_damage(strike_target, dealt, attacker, rep_elem, false, "candy_fua_repeat_fua")
			ToughnessSystem.apply_weakness_hit(attacker, strike_target, bm, 0.34, false)
		bm.remove_meta("candy_fua_repeating")

	bm.candy_party_state_changed.emit(get_hud_state(bm))

static func tick_whack_mole_turn(unit: CombatUnit, bm: BattleManager) -> void:
	if unit == null or unit.is_ally:
		return
	var t: int = int(unit.get_meta("candy_whack_mole_turns", 0))
	if t > 0:
		t -= 1
		if t <= 0:
			unit.remove_meta("candy_whack_mole_turns")
			bm.log_message("🔨 Статус «Бей крота!» на %s завершился." % unit.display_name)
		else:
			unit.set_meta("candy_whack_mole_turns", t)

# --- Уровень 4: Консоль & Движок ---
static func on_skill_e_used(bm: BattleManager, attacker: CombatUnit) -> void:
	if bm.candy_party_level != 4 or attacker == null or not attacker.is_ally:
		return
	if bm.has_meta("candy_engine_firing"):
		return
	bm.log_message("⚙️ [Разгон Движка] Использование Навыка Е (%s): +10 Векторов!" % attacker.display_name)
	if bm.has_console_allies():
		bm.add_console_vectors(10)
	else:
		on_vectors_gained(bm, 10)

static func on_vectors_gained(bm: BattleManager, amount: int) -> void:
	if bm.candy_party_level != 4 or amount <= 0:
		return
	if bm.has_meta("candy_engine_firing"):
		return
	bm.candy_engine_vectors = mini(CONSOLE_ENGINE_MAX, bm.candy_engine_vectors + amount)
	bm.candy_party_state_changed.emit(get_hud_state(bm))
	if bm.candy_engine_vectors >= CONSOLE_ENGINE_MAX:
		bm.candy_engine_vectors = 0
		_trigger_console_engine_burst(bm)
		bm.candy_party_state_changed.emit(get_hud_state(bm))

static func _trigger_console_engine_burst(bm: BattleManager) -> void:
	if bm.get_living_enemies().is_empty():
		return
	bm.set_meta("candy_engine_firing", true)
	bm.log_message("⚙️🔥 [ДВИЖОК ЗАПОЛНЕН — 200/200!] Все персонажи Консоли немедленно активируют Навык Е (+50%% урона)!")
	bm.candy_party_effect_triggered.emit("console_engine", {})
	var prev_key: String = String(bm.get_meta("current_action_key", ""))
	bm.set_meta("current_action_key", "skill_e")

	for ally in bm.allies:
		if not ally.is_alive():
			continue
		if not (FactionSystem.FACTIONS.has("console") and ally.id in FactionSystem.FACTIONS["console"].members):
			continue
		if bm.get_living_enemies().is_empty():
			break
		ally.set_meta("candy_engine_e_dmg_boost", 0.50)
		ally.set_meta("is_casting_skill_e", true)
		bm.log_message("💻 [Движок] %s запускает усиленный Навык Е (+50%% урона)!" % ally.display_name)
		match ally.id:
			"isaac_admin":
				var liv := bm.get_living_enemies()
				if not liv.is_empty():
					var best: CombatUnit = liv[0]
					for e in liv:
						if e.stats.hp > best.stats.hp:
							best = e
					IsaacAdminAbilities.execute_skill_e(ally, best, bm, true)
			"sara_admin":
				SaraAdminAbilities.execute_skill_e(ally, bm)
			"arseniy_admin":
				ArseniyAdminAbilities.execute_skill_e(ally, bm, true)
			"dasha_admin":
				DashaAdminAbilities.execute_skill_e(ally, bm)
			"shoji_swan":
				ShojiSwanAbilities.execute_skill_e(ally, bm)
		ally.remove_meta("candy_engine_e_dmg_boost")
		ally.remove_meta("is_casting_skill_e")

	bm.set_meta("current_action_key", prev_key)
	bm.remove_meta("candy_engine_firing")

# --- Уровень 5: Финал — Вечеринка! ---
static func on_finale_damage_dealt(bm: BattleManager, attacker: CombatUnit, target: CombatUnit, dealt: float, tag_override: String) -> void:
	if bm.candy_party_level != 5 or attacker == null or not attacker.is_ally or target == null or target.is_ally or dealt <= 0.0:
		return
	if tag_override == "candy_party_bounce" or bm.has_meta("candy_party_bouncing"):
		return

	# 1. Если Вечеринка активна — отскоки случайного типа урона (80% -> 64% -> 51.2%, до 3 отскоков)
	if bm.candy_party_active:
		bm.set_meta("candy_party_bouncing", true)
		var bounce_dmg: float = dealt * 0.80
		for b_idx in range(3):
			var liv := bm.get_living_enemies()
			if liv.is_empty():
				break
			var rnd_target: CombatUnit = liv[randi() % liv.size()]
			# Случайный элемент (0..6) или Бинарный (-2)
			var roll_type: int = randi() % 8
			if roll_type == 7:
				attacker.set_meta("is_binary_attack", true)
				var d_b := bm.deal_damage(rnd_target, bounce_dmg, attacker, -1, false, "candy_party_bounce")
				attacker.remove_meta("is_binary_attack")
				bm.log_message("🎊 [Отскок Вечеринки %d/3] Бинарный конфетти-удар по %s: %d урона!" % [b_idx + 1, rnd_target.display_name, int(d_b)])
			else:
				var d_e := bm.deal_damage(rnd_target, bounce_dmg, attacker, roll_type, false, "candy_party_bounce")
				bm.log_message("🎊 [Отскок Вечеринки %d/3] %s конфетти-удар по %s: %d урона!" % [b_idx + 1, CombatConstants.get_element_label(roll_type), rnd_target.display_name, int(d_e)])
			bounce_dmg *= 0.80
		bm.remove_meta("candy_party_bouncing")

	# 2. Запись урона до 1 000 000 для запуска «Вечеринки»
	if not bm.candy_party_active:
		bm.candy_party_dmg_meter += dealt
		if bm.candy_party_dmg_meter >= PARTY_DMG_THRESHOLD:
			bm.candy_party_dmg_meter = 0.0
			_start_party_mode(bm)
		bm.candy_party_state_changed.emit(get_hud_state(bm))

static func _start_party_mode(bm: BattleManager) -> void:
	bm.candy_party_active = true
	bm.candy_party_remaining_av = PARTY_DURATION_AV
	for u in bm.get_all_allies_and_memosprites(true):
		if not bool(u.get_meta("candy_party_spd_buff", false)):
			u.add_speed_modifier(1.00, 0.0)
			u.set_meta("candy_party_spd_buff", true)
			u.recalculate_action_value()
			bm.unit_updated.emit(u)
	bm.action_order_changed.emit()
	bm.log_message("🎉🎊 [ВЕЧЕРИНКА НАЧАЛАСЬ!] Всё взрывается конфетти! Скорость всех союзников +100%% на 100 ИД! Атаки вызывают конфетти-отскоки (80%% × до 3 раз)!")
	bm.candy_party_effect_triggered.emit("party_start", {"av": PARTY_DURATION_AV})
	bm.candy_party_state_changed.emit(get_hud_state(bm))

static func tick_party_av(bm: BattleManager, tick_val: float) -> void:
	if bm.candy_party_level != 5 or not bm.candy_party_active or tick_val <= 0.0:
		return
	bm.candy_party_remaining_av -= tick_val
	if bm.candy_party_remaining_av <= 0.0:
		bm.candy_party_remaining_av = 0.0
		bm.candy_party_active = false
		for u in bm.get_all_allies_and_memosprites(false):
			if bool(u.get_meta("candy_party_spd_buff", false)):
				u.remove_speed_modifier(1.00, 0.0)
				u.remove_meta("candy_party_spd_buff")
				u.recalculate_action_value()
				bm.unit_updated.emit(u)
		bm.action_order_changed.emit()
		bm.log_message("🎊 «Вечеринка» завершилась! Запись урона возобновлена.")
		bm.candy_party_effect_triggered.emit("party_end", {})
	bm.candy_party_state_changed.emit(get_hud_state(bm))
