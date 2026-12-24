class_name LevelManager
extends RefCounted

## Модуль управления Уровнями, Обучением и Сюжетными Встречами.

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
const CorruptedLightDevourer = preload("res://scripts/enemies/corrupted_light_devourer.gd")
const WrongSurvivor = preload("res://scripts/enemies/wrong_survivor.gd")
const JeffGreedBoss = preload("res://scripts/enemies/jeff_greed_boss.gd")
const ShojiVz = preload("res://scripts/enemies/shoji_vz.gd")
const EmpyreanSoldierEnemy = preload("res://scripts/enemies/empyrean_soldier.gd")
const MarcoEmpyreanBerserker = preload("res://scripts/enemies/marco_empyrean_berserker.gd")
const EmpyreanSpiritDotsevaBoss = preload("res://scripts/enemies/empyrean_spirit_dotseva.gd")
const VelzebulBoss = preload("res://scripts/enemies/velzebul_boss.gd")
const DailyQuestManager = preload("res://scripts/combat/daily_quest_manager.gd")

static var current_level_id: String = ""
static var is_tutorial: bool = false
static var tut_step: int = 0

# UI-элементы обучения
const TutorialGuideOverlayScript = preload("res://scripts/ui/tutorial_guide_overlay.gd")
static var guide_overlay: Control = null
static var tut_overlay: Control = null
static var tut_panel: Control = null
static var tut_label: Control = null
static var tut_next_btn: Control = null
static var tut_pointer: Control = null

# --- 1. ИНИЦИАЛИЗАЦИЯ И НАСТРОЙКА УРОВНЕЙ ---

static func setup_anomaly_simulation_battle(bm: BattleManager) -> void:
	bm.enemies.clear()
	var boss := RimesFinalBoss.create_unit()
	boss.set_meta("phase", 3)
	boss.set_meta("max_phases", 3)
	boss.set_meta("turn_p3_count", 0)
	boss.slot_index = 2

	var p3_atk: float = 2380.0
	var p3_def: float = 1350.0
	boss.stats.atk = p3_atk
	boss.set_meta("base_atk_original", p3_atk)
	boss.stats.def = p3_def
	boss.set_meta("base_def_original", p3_def)
	boss.toughness = 900.0
	boss.max_toughness = 900.0

	var inf_hp: float = 999999999.0
	boss.stats.max_hp = inf_hp
	boss.stats.hp = inf_hp
	boss.set_meta("base_hp_original", inf_hp)
	boss.set_meta("is_infinite_hp", true)
	boss.set_meta("anomaly_simulation_target", true)

	boss.weaknesses = [
		CombatConstants.Element.QUANTUM,
		CombatConstants.Element.ICE,
		CombatConstants.Element.PHYSICAL,
		CombatConstants.Element.FIRE,
		CombatConstants.Element.WIND,
		CombatConstants.Element.LIGHTNING,
		CombatConstants.Element.IMAGINARY
	]

	boss.set_meta("all_res_20", true)
	boss.remove_meta("imaginary_res_bonus")
	boss.remove_meta("ice_res_bonus")

	bm.enemies.append(boss)
	bm.set_meta("cycles_limited", false)
	bm.chorus_unlocked = false
	bm.log_message("🌀 Режим «Симуляция Аномалий»: Босс наделён бесконечным ХП и всеми уязвимостями! Наберите максимум очков урона!")

static func setup_anomaly_simulation_beelzebub_battle(bm: BattleManager) -> void:
	bm.enemies.clear()
	var boss := BeelzebubDevourerBoss.create_unit(2)
	boss.set_meta("phase", 2)
	boss.set_meta("max_phases", 2)
	boss.set_meta("turn_p2_count", 0)
	boss.slot_index = 2

	var p2_atk: float = 2350.0
	var p2_def: float = 1250.0
	var base_spd: float = BeelzebubDevourerBoss.BASE_SPD
	boss.stats.atk = p2_atk
	boss.set_meta("base_atk_original", p2_atk)
	boss.stats.def = p2_def
	boss.set_meta("base_def_original", p2_def)
	boss.stats.spd = base_spd
	boss._base_spd = base_spd
	boss.set_meta("base_spd_original", base_spd)
	boss.toughness = 420.0
	boss.max_toughness = 420.0

	var inf_hp: float = 999999999.0
	boss.stats.max_hp = inf_hp
	boss.stats.hp = inf_hp
	boss.set_meta("base_hp_original", inf_hp)
	boss.set_meta("is_infinite_hp", true)
	boss.set_meta("anomaly_simulation_target", true)
	boss.set_meta("anomaly_beelzebub_mode", true)

	boss.weaknesses = [
		CombatConstants.Element.QUANTUM,
		CombatConstants.Element.ICE,
		CombatConstants.Element.PHYSICAL,
		CombatConstants.Element.FIRE,
		CombatConstants.Element.WIND,
		CombatConstants.Element.LIGHTNING,
		CombatConstants.Element.IMAGINARY
	]

	boss.set_meta("all_res_20", true)
	boss.recalculate_action_value()

	bm.enemies.append(boss)
	bm.set_meta("cycles_limited", false)
	bm.chorus_unlocked = false
	bm.activate_beelzebub_satiety()
	bm.unlock_moon_maiden_prayer()
	bm.log_message("🌀👑 Режим «Симуляция Аномалий • Пожиратель Света»: Вельзевул всегда во 2-й фазе с бесконечным ХП и всеми уязвимостями! С циклами растут её урон и скорость, снижаются лечение и щиты, а призванные «Ԥ0җӥ₽а̄ҭєӆb С̄вӗҭӑ¿» при гибели наносят ей чистый урон (70%% их Макс. ХП)!")

static func get_anomaly_beelzebub_cycle_spd_bonus(cycle: int) -> float:
	if cycle <= 0:
		return 0.0
	var bonus: float = 0.0
	if cycle <= 10:
		bonus = float(cycle) * 0.04
	elif cycle <= 15:
		bonus = 0.40 + float(cycle - 10) * 0.06
	else:
		bonus = 0.70 + float(cycle - 15) * 0.08
	return minf(bonus, 2.0)

static func get_anomaly_cycle_dmg_buff(cycle: int) -> float:
	if cycle <= 0:
		return 0.0
	if cycle <= 10:
		return float(cycle) * 0.05
	elif cycle <= 15:
		return 0.50 + float(cycle - 10) * 0.10
	elif cycle <= 20:
		return 1.00 + float(cycle - 15) * 0.15
	else:
		return 1.75 + float(cycle - 20) * 0.20

static func get_anomaly_cycle_heal_shield_mult(cycle: int) -> float:
	if cycle < 10:
		return 1.0
	var mult: float = 1.0
	# С 10 цикла: снижение на 5% каждый цикл (мультипликативно 5% от предыдущего)
	var steps_5: int = mini(cycle - 9, 10)
	for _i in range(steps_5):
		mult *= 0.95
	# С 20 цикла: снижение на 15% каждый цикл
	if cycle >= 20:
		var steps_15: int = cycle - 19
		for _j in range(steps_15):
			mult *= 0.85
	# Никогда не достигает 0
	return maxf(mult, 0.01)

static func setup_level_battle(level_id: String, bm: BattleManager) -> void:
	current_level_id = level_id
	is_tutorial = true
	tut_step = 1
	TeamConfig.enemy_members.clear()
	
	if level_id == "anomaly_simulation":
		is_tutorial = false
		tut_step = 0
		bm.skill_points = 3
		bm.skill_points_changed.emit(3)
		bm.enemies.clear()
		setup_anomaly_simulation_battle(bm)
		return

	if level_id == "anomaly_simulation_beelzebub":
		is_tutorial = false
		tut_step = 0
		bm.skill_points = 3
		bm.skill_points_changed.emit(3)
		bm.enemies.clear()
		setup_anomaly_simulation_beelzebub_battle(bm)
		return

	if level_id == "training_console":
		is_tutorial = true
		tut_step = 1
		bm.skill_points = 3
		bm.skill_points_changed.emit(3)
		bm.enemies.clear()
		var elite: CombatUnit = VoidElite.create_unit()
		elite.display_name = "Учебный Элитный Страж"
		elite.stats.max_hp = 200000.0
		elite.stats.hp = 200000.0
		elite.stats.def = 500.0
		elite.toughness = 160.0
		elite.max_toughness = 160.0
		elite.weaknesses = [CombatConstants.Element.PHYSICAL, CombatConstants.Element.ICE, CombatConstants.Element.QUANTUM, CombatConstants.Element.LIGHTNING]
		elite.set_meta("min_hp_clamp", 1.0)
		elite.stats.spd = 80.0
		for ally in bm.allies:
			if ally.id == "sara_admin": ally.stats.spd = 140.0
			elif ally.id == "arseniy_admin": ally.stats.spd = 130.0
			elif ally.id == "isaac_admin": ally.stats.spd = 120.0
			elif ally.id == "dasha_admin": ally.stats.spd = 110.0
		bm.enemies.append(elite)
		bm.log_message("💻 Обучение: Фракция «Консоль» и Векторы")
		return

	if level_id == "training_dot":
		is_tutorial = true
		tut_step = 1
		bm.skill_points = 3
		bm.skill_points_changed.emit(3)
		bm.enemies.clear()
		var elite: CombatUnit = VoidElite.create_unit()
		elite.display_name = "Учебный Страж ДоТ"
		elite.stats.max_hp = 120000.0
		elite.stats.hp = 120000.0
		elite.stats.def = 500.0
		elite.stats.spd = 80.0
		elite.toughness = 120.0
		elite.max_toughness = 120.0
		elite.weaknesses = [CombatConstants.Element.FIRE, CombatConstants.Element.WIND, CombatConstants.Element.LIGHTNING]
		elite.set_meta("min_hp_clamp", 1.0)
		bm.enemies.append(elite)

		for i in 2:
			var soldier: CombatUnit = VoidSoldier.create_unit()
			soldier.display_name = "Учебный Солдат %d" % (i + 1)
			soldier.stats.max_hp = 60000.0
			soldier.stats.hp = 60000.0
			soldier.stats.def = 400.0
			soldier.stats.spd = 80.0
			soldier.toughness = 80.0
			soldier.max_toughness = 80.0
			soldier.weaknesses = [CombatConstants.Element.FIRE, CombatConstants.Element.WIND, CombatConstants.Element.LIGHTNING]
			soldier.set_meta("min_hp_clamp", 1.0)
			bm.enemies.append(soldier)

		for ally in bm.allies:
			if ally.id == "naama": ally.stats.spd = 140.0
			elif ally.id == "shoji": ally.stats.spd = 130.0
			elif ally.id == "jeff": ally.stats.spd = 120.0
			elif ally.id == "milena": ally.stats.spd = 110.0

		for e in bm.enemies:
			e.set_meta("shoji_burn_stacks", 1)
			e.set_meta("shoji_burn_turns", 3)
			e.set_meta("naama_intox_stacks", 5)
			e.set_meta("naama_intox_turns", 3)
		bm.log_message("☣ Обучение: ДоТ урон и детонация статусов")
		return

	if level_id == "training_followup":
		is_tutorial = true
		tut_step = 1
		bm.skill_points = 3
		bm.skill_points_changed.emit(3)
		bm.enemies.clear()
		
		var soldier_left: CombatUnit = VoidSoldier.create_unit()
		soldier_left.display_name = "Солдат Пустоты (Левый)"
		soldier_left.stats.max_hp = 120000.0
		soldier_left.stats.hp = 120000.0
		soldier_left.stats.def = 400.0
		soldier_left.stats.spd = 80.0
		soldier_left.toughness = 90.0
		soldier_left.max_toughness = 90.0
		soldier_left.weaknesses = [CombatConstants.Element.QUANTUM, CombatConstants.Element.FIRE, CombatConstants.Element.PHYSICAL, CombatConstants.Element.LIGHTNING]
		soldier_left.set_meta("min_hp_clamp", 1.0)
		
		var boss: CombatUnit = VoidArmored.create_unit()
		boss.display_name = "Учебный Рыцарь Бонус-атак"
		boss.stats.max_hp = 220000.0
		boss.stats.hp = 220000.0
		boss.stats.def = 500.0
		boss.stats.spd = 80.0
		boss.toughness = 180.0
		boss.max_toughness = 180.0
		boss.weaknesses = [CombatConstants.Element.QUANTUM, CombatConstants.Element.FIRE, CombatConstants.Element.PHYSICAL, CombatConstants.Element.LIGHTNING]
		boss.set_meta("min_hp_clamp", 1.0)
		
		var soldier_right: CombatUnit = VoidSoldier.create_unit()
		soldier_right.display_name = "Солдат Пустоты (Правый)"
		soldier_right.stats.max_hp = 120000.0
		soldier_right.stats.hp = 120000.0
		soldier_right.stats.def = 400.0
		soldier_right.stats.spd = 80.0
		soldier_right.toughness = 90.0
		soldier_right.max_toughness = 90.0
		soldier_right.weaknesses = [CombatConstants.Element.QUANTUM, CombatConstants.Element.FIRE, CombatConstants.Element.PHYSICAL, CombatConstants.Element.LIGHTNING]
		soldier_right.set_meta("min_hp_clamp", 1.0)
		
		bm.enemies.append(soldier_left)
		bm.enemies.append(boss)
		bm.enemies.append(soldier_right)
		
		for ally in bm.allies:
			if ally.id == "lenskaya": ally.stats.spd = 140.0
			elif ally.id == "sanguinia": ally.stats.spd = 130.0
			elif ally.id == "jeff": ally.stats.spd = 120.0
			elif ally.id == "joan": ally.stats.spd = 110.0
			ally.base_action_value = CombatConstants.AV_BASE / ally.stats.get_effective_spd()
			ally.action_value = ally.base_action_value
		bm.log_message("⚔ Обучение: Бонус-атаки и комбо-цепочки")
		return

	if level_id.begins_with("dungeon_") or level_id.begins_with("planar_"):
		is_tutorial = false
		tut_step = 0
		bm.skill_points = 3
		bm.skill_points_changed.emit(3)
		bm.enemies.clear()
		
		var player_lvl: int = TeamConfig.current_level_progress
		var is_planar: bool = level_id.begins_with("planar_")
		
		# Градация сложности по уровням игрока:
		# - до 15 уровня: легче базовой сложности (45% ХП и АТК)
		# - с 15 до 24 уровня: сложнее, чем до 15 (75% ХП и АТК)
		# - с 25 уровня: стандартная сложность (100% ХП и АТК)
		var hp_scale := 1.0
		var atk_scale := 1.0
		if player_lvl < 15:
			hp_scale = 0.45
			atk_scale = 0.45
		elif player_lvl < 25:
			hp_scale = 0.75
			atk_scale = 0.75
		else:
			hp_scale = 1.0
			atk_scale = 1.0
			
		# Планарные пещеры сложнее пещерных (там боссы + множитель прочности)
		if is_planar:
			hp_scale *= 1.25
			atk_scale *= 1.15
		
		match level_id:
			# --- ПЕЩЕРНЫЕ ПОДЗЕМЕЛЬЯ (ТОЛЬКО ОБЫЧНЫЕ И ЭЛИТНЫЕ ВРАГИ, БЕЗ БОССОВ) ---
			"dungeon_academy":
				var elite: CombatUnit = VoidElite.create_unit()
				elite.display_name = "Элитный Страж"
				elite.stats.max_hp = 85000.0 * hp_scale
				elite.stats.hp = elite.stats.max_hp
				elite.stats.atk = 2200.0 * atk_scale
				bm.enemies.append(elite)
				
				for i in 2:
					var soldier: CombatUnit = VoidSoldier.create_unit()
					soldier.display_name = "Солдат Пустоты %d" % (i + 1)
					soldier.stats.max_hp = 35000.0 * hp_scale
					soldier.stats.hp = soldier.stats.max_hp
					soldier.stats.atk = 1600.0 * atk_scale
					bm.enemies.append(soldier)
				bm.log_message("🏛 Академия | Аномалия «Симбиоз Нуля и Хаоса»: Ледяной и Квантовый урон +30%, урон по замороженным и пробитым целям +40%!")

			"dungeon_hq":
				var arm: CombatUnit = VoidArmored.create_unit()
				arm.display_name = "Бронированный Рыцарь"
				arm.stats.max_hp = 90000.0 * hp_scale
				arm.stats.hp = arm.stats.max_hp
				arm.stats.atk = 2100.0 * atk_scale
				bm.enemies.append(arm)
				
				for i in 2:
					var soldier: CombatUnit = VoidSoldier.create_unit()
					soldier.display_name = "Солдат Пустоты %d" % (i + 1)
					soldier.stats.max_hp = 35000.0 * hp_scale
					soldier.stats.hp = soldier.stats.max_hp
					soldier.stats.atk = 1600.0 * atk_scale
					bm.enemies.append(soldier)
				bm.log_message("🏢 Штаб | Аномалия «Лавовый отпор»: Огненный и Физ. урон +30%, пробитие уязвимости накладывает Горение (100% СА)!")

			"dungeon_kitchens":
				var elite: CombatUnit = VoidElite.create_unit()
				elite.display_name = "Элитный Страж"
				elite.stats.max_hp = 85000.0 * hp_scale
				elite.stats.hp = elite.stats.max_hp
				elite.stats.atk = 2100.0 * atk_scale
				bm.enemies.append(elite)
				
				for i in 2:
					var inf: CombatUnit = Infected.create_unit()
					inf.display_name = "Заражённый %d" % (i + 1)
					inf.stats.max_hp = 40000.0 * hp_scale
					inf.stats.hp = inf.stats.max_hp
					inf.stats.atk = 1600.0 * atk_scale
					bm.enemies.append(inf)
				bm.log_message("🍳 Район «TheКухни» | Аномалия «Световой резонанс»: Электро и Мнимый урон +30%, Навыки лечат 12% макс. ХП и дают +20% СА на 1 ход!")

			"dungeon_dam":
				var elite: CombatUnit = VoidElite.create_unit()
				elite.display_name = "Элитный Страж"
				elite.stats.max_hp = 85000.0 * hp_scale
				elite.stats.hp = elite.stats.max_hp
				elite.stats.atk = 2200.0 * atk_scale
				bm.enemies.append(elite)

				var infected: CombatUnit = Infected.create_unit()
				infected.display_name = "Заражённый"
				infected.stats.max_hp = 45000.0 * hp_scale
				infected.stats.hp = infected.stats.max_hp
				infected.stats.atk = 1700.0 * atk_scale
				bm.enemies.append(infected)
				bm.log_message("🌊 Дмитриевская дамба | Аномалия «Стремительный поток»: Ветер +30% урона, Ульты продвигают ход на 30%, лечение дает +20% урона на 2 хода!")

			"dungeon_dawn_chaos":
				var arm: CombatUnit = VoidArmored.create_unit()
				arm.display_name = "Бронированный Рыцарь"
				arm.stats.max_hp = 90000.0 * hp_scale
				arm.stats.hp = arm.stats.max_hp
				arm.stats.atk = 2100.0 * atk_scale
				bm.enemies.append(arm)
				
				for i in 2:
					var inf: CombatUnit = Infected.create_unit()
					inf.display_name = "Заражённый %d" % (i + 1)
					inf.stats.max_hp = 40000.0 * hp_scale
					inf.stats.hp = inf.stats.max_hp
					inf.stats.atk = 1600.0 * atk_scale
					bm.enemies.append(inf)
				bm.log_message("⚔ Штаб «Рассвета хаоса» | Аномалия «Эгида и Тлен»: Персонажи под щитами получают +30% СА, каждый DoT на враге снижает защиту на 5% (до 30%)!")

			"dungeon_as_house":
				var elite: CombatUnit = VoidElite.create_unit()
				elite.display_name = "Элитный Страж"
				elite.stats.max_hp = 85000.0 * hp_scale
				elite.stats.hp = elite.stats.max_hp
				elite.stats.atk = 2200.0 * atk_scale
				bm.enemies.append(elite)
				
				for i in 2:
					var soldier: CombatUnit = VoidSoldier.create_unit()
					soldier.display_name = "Солдат Пустоты %d" % (i + 1)
					soldier.stats.max_hp = 35000.0 * hp_scale
					soldier.stats.hp = soldier.stats.max_hp
					soldier.stats.atk = 1600.0 * atk_scale
					bm.enemies.append(soldier)
				for ally in bm.allies:
					ally.stats.crit_dmg += 0.25
				bm.log_message("🏠 Дом А.С. | Аномалия «Театр Силуэтов»: Урон бонус-атак +50%, Крит. урон отряда +25%!")

			"dungeon_slums_apt":
				var arm: CombatUnit = VoidArmored.create_unit()
				arm.display_name = "Бронированный Рыцарь"
				arm.stats.max_hp = 90000.0 * hp_scale
				arm.stats.hp = arm.stats.max_hp
				arm.stats.atk = 2100.0 * atk_scale
				bm.enemies.append(arm)
				
				for i in 2:
					var inf: CombatUnit = Infected.create_unit()
					inf.display_name = "Заражённый %d" % (i + 1)
					inf.stats.max_hp = 42000.0 * hp_scale
					inf.stats.hp = inf.stats.max_hp
					inf.stats.atk = 1650.0 * atk_scale
					bm.enemies.append(inf)
				bm.log_message("🏚 Квартира посреди Трущоб | Аномалия «Принятие Греха»: Смена ХП союзника (потеря или лечение) дает +15% КШ и +30% урона на 2 хода (до 2 стаков)!")

			# --- ПЛАНАРНЫЕ ПОДЗЕМЕЛЬЯ (С БОССАМИ — ПОВЫШЕННАЯ СЛОЖНОСТЬ) ---
			"planar_empyreans":
				var boss: CombatUnit = VoidBoss.create_unit()
				boss.display_name = "Повелитель Пустоты"
				boss.stats.max_hp = 120000.0 * hp_scale
				boss.stats.hp = boss.stats.max_hp
				boss.stats.atk = 2300.0 * atk_scale
				bm.enemies.append(boss)
				
				var elite: CombatUnit = VoidElite.create_unit()
				elite.display_name = "Элитный Страж"
				elite.stats.max_hp = 70000.0 * hp_scale
				elite.stats.hp = elite.stats.max_hp
				elite.stats.atk = 2000.0 * atk_scale
				bm.enemies.append(elite)
				for ally in bm.allies:
					ally.stats.spd += 20.0
				bm.log_message("🌌 Эмпирейцы | Аномалия «Скоростной резонанс»: Скорость команды +20 ед., при Скорости >= 120 урон +35%!")

			"planar_slums":
				var boss: CombatUnit = OrthoMutant.create_unit()
				boss.display_name = "Орто Мутант"
				boss.stats.max_hp = 115000.0 * hp_scale
				boss.stats.hp = boss.stats.max_hp
				boss.stats.atk = 2300.0 * atk_scale
				bm.enemies.append(boss)

				var arm: CombatUnit = VoidArmored.create_unit()
				arm.display_name = "Бронированный Рыцарь"
				arm.stats.max_hp = 80000.0 * hp_scale
				arm.stats.hp = arm.stats.max_hp
				arm.stats.atk = 2000.0 * atk_scale
				bm.enemies.append(arm)
				bm.log_message("🌆 Трущобы | Аномалия «Сердце Апокалипсиса»: Урон Сверхспособностей и Бонус-атак +40%!")

			"planar_detroit":
				var boss1: CombatUnit = MaskedSilhouette.create_unit()
				boss1.display_name = "Силуэт в маске"
				boss1.stats.max_hp = 105000.0 * hp_scale
				boss1.stats.hp = boss1.stats.max_hp
				boss1.stats.atk = 2200.0 * atk_scale
				bm.enemies.append(boss1)
				
				var boss2: CombatUnit = ServerVirus.create_unit()
				boss2.display_name = "Серверный Вирус"
				boss2.stats.max_hp = 100000.0 * hp_scale
				boss2.stats.hp = boss2.stats.max_hp
				boss2.stats.atk = 2100.0 * atk_scale
				bm.enemies.append(boss2)
				for ally in bm.allies:
					ally.stats.break_effect += 0.50
				bm.log_message("🏙 Детройт | Аномалия «Другая сторона»: Эффект пробития +50%, поверженный враг продвигает отряд на 25% и восстанавливает 20 энергии!")

			"dungeon_detroit_airfield":
				var elite: CombatUnit = OrtofetaminHorror.create_unit()
				elite.display_name = "Ужас ортофетамина"
				elite.stats.max_hp = 135000.0 * hp_scale
				elite.stats.hp = elite.stats.max_hp
				elite.stats.atk = 2500.0 * atk_scale
				bm.enemies.append(elite)

				for i in 2:
					var inf: CombatUnit = Infected.create_unit()
					inf.display_name = "Заражённый %d" % (i + 1)
					inf.stats.max_hp = 42000.0 * hp_scale
					inf.stats.hp = inf.stats.max_hp
					inf.stats.atk = 1600.0 * atk_scale
					bm.enemies.append(inf)
				bm.log_message("🛫 Аэродром Детройта | Аномалия «Звёздный распад»: Крит. урон +30%, Бинарный урон игнорирует 20% защиты, урон по ослабленным целям +25%!")

			"planar_server":
				var boss: CombatUnit = ShojiVz.create_unit()
				boss.display_name = "Сёдзи ВЗ"
				boss.stats.max_hp = 240000.0 * hp_scale
				boss.stats.hp = boss.stats.max_hp
				boss.stats.atk = 2500.0 * atk_scale
				bm.enemies.append(boss)

				for i in 2:
					var cleaner: CombatUnit = CitadelCleaner.create_unit(i + 1, true)
					cleaner.display_name = "Чистильщик Цитадели %d" % (i + 1)
					cleaner.stats.max_hp = 38000.0 * hp_scale
					cleaner.stats.hp = cleaner.stats.max_hp
					cleaner.stats.atk = 1500.0 * atk_scale
					bm.enemies.append(cleaner)
				bm.log_message("🖥 Сервер | Аномалия «Глубины реальности»: Скорость отряда +15%, подрыв DoT восстанавливает 5 энергии и 1 Вектор!")

			"dungeon_rebellion_ruins":
				var elite: CombatUnit = Insurgent.create_unit()
				elite.display_name = "Восставший"
				elite.stats.max_hp = 225000.0 * hp_scale
				elite.stats.hp = elite.stats.max_hp
				elite.stats.atk = 1900.0 * atk_scale
				bm.enemies.append(elite)

				for i in 2:
					var slave: CombatUnit = AntimatterSlave.create_unit(i + 1)
					slave.display_name = "Раб Антиматерии %d" % (i + 1)
					slave.stats.max_hp = 30000.0 * hp_scale
					slave.stats.hp = slave.stats.max_hp
					slave.stats.atk = 1200.0 * atk_scale
					bm.enemies.append(slave)

				for ally in bm.allies:
					ally.stats.break_effect += 0.40
				bm.log_message("🏛 Руины восстания | Аномалия «Разлом сингулярности»: Эффект пробития отряда +40%! Атаки Духов Памяти истощают стойкость на 100% эффективнее, а пробитие уязвимости восстанавливает 10 энергии и продвигает действие на 15%!")

			"planar_rebellion_hq":
				var boss: CombatUnit = KyleRebelLeader.create_unit()
				boss.display_name = "Кайл • Лидер восстания"
				boss.stats.max_hp = 350000.0 * hp_scale
				boss.stats.hp = boss.stats.max_hp
				boss.stats.atk = 2400.0 * atk_scale
				bm.enemies.append(boss)

				var elite: CombatUnit = Insurgent.create_unit(1)
				elite.display_name = "Восставший"
				elite.stats.max_hp = 180000.0 * hp_scale
				elite.stats.hp = elite.stats.max_hp
				elite.stats.atk = 1800.0 * atk_scale
				bm.enemies.append(elite)

				for ally in bm.allies:
					ally.stats.crit_dmg += 0.30
				bm.log_message("🚩 Оплот восстания | Аномалия «Эхо революции»: Крит. урон отряда +30%! Пока на поле есть Дух Памяти, весь отряд игнорирует 20% защиты, а пробитие уязвимости наносит дополнительный урон в 100% базового пробития!")

			"planar_elysium_slums":
				var boss: CombatUnit = EchoDevourer.create_unit()
				boss.display_name = "Пожиратель эха"
				boss.stats.max_hp = 340000.0 * hp_scale
				boss.stats.hp = boss.stats.max_hp
				boss.stats.atk = 2200.0 * atk_scale
				bm.enemies.append(boss)

				var elite: CombatUnit = CryptKeeperWraith.create_unit()
				elite.display_name = "Призрак хранителя склепа"
				elite.stats.max_hp = 190000.0 * hp_scale
				elite.stats.hp = elite.stats.max_hp
				elite.stats.atk = 1700.0 * atk_scale
				bm.enemies.append(elite)

				for ally in bm.allies:
					ally.stats.spd *= 1.10
					ally.recalculate_action_value()
				bm.log_message("🏛 Вечный Элизиум и Трущобы | Аномалия «Благословение небес и низов»: Скорость всех союзников повышена на 10%! Исходящее исцеление отряда +20%, а союзники одного Пути наносят на 25% больше Крит. урона!")

			_:
				var elite_def: CombatUnit = VoidElite.create_unit()
				elite_def.stats.max_hp = 85000.0 * hp_scale
				elite_def.stats.hp = elite_def.stats.max_hp
				elite_def.stats.atk = 2200.0 * atk_scale
				elite_def.display_name = "Элитный Страж"
				bm.enemies.append(elite_def)
				for i in 2:
					var soldier_def: CombatUnit = VoidSoldier.create_unit()
					soldier_def.stats.max_hp = 35000.0 * hp_scale
					soldier_def.stats.hp = soldier_def.stats.max_hp
					soldier_def.stats.atk = 1600.0 * atk_scale
					soldier_def.display_name = "Страж Коррозии %d" % (i + 1)
					bm.enemies.append(soldier_def)
				bm.log_message("⚔ Добыча реликвий: победите Хранителя и Стражей для получения наград!")
		return
		
	if level_id == "level_1":
		bm.skill_points = 0
		bm.skill_points_changed.emit(0)
		bm.enemies.clear()
		for i in 3:
			var soldier: CombatUnit = VoidSoldier.create_unit()
			soldier.stats.max_hp = 3200.0
			soldier.stats.hp = 3200.0
			soldier.stats.atk = 600.0
			bm.enemies.append(soldier)
		bm.log_message("⚔ Уровень 1: Обучение бою с 3 Солдатами Пустоты")

	elif level_id == "level_2":
		bm.skill_points = 3
		bm.skill_points_changed.emit(3)
		bm.enemies.clear()
		for i in 2:
			var soldier: CombatUnit = VoidSoldier.create_unit()
			soldier.stats.max_hp = 3500.0
			soldier.stats.hp = 3500.0
			soldier.stats.atk = 1100.0
			bm.enemies.append(soldier)
		bm.log_message("⚔ Уровень 2: Обучение Уязвимостям и Щитам Данилла")

	elif level_id == "level_3":
		bm.skill_points = 2
		bm.skill_points_changed.emit(2)
		bm.enemies.clear()
		var elite: CombatUnit = VoidElite.create_unit()
		elite.stats.max_hp *= 0.70
		elite.stats.hp = elite.stats.max_hp
		elite.max_toughness = 90.0
		elite.toughness = 90.0
		bm.enemies.append(elite)
		bm.log_message("⚔ Уровень 3: Фракции и Пробитие Каори против Элитного Стража (70% ХП)")

	elif level_id == "level_4":
		bm.skill_points = 3
		bm.skill_points_changed.emit(3)
		bm.enemies.clear()
		
		# Солдат слева (70% ХП)
		var s1: CombatUnit = VoidSoldier.create_unit()
		s1.stats.max_hp *= 0.70; s1.stats.hp = s1.stats.max_hp
		bm.enemies.append(s1)
		
		# Элитный Страж в центре (70% ХП)
		var elite: CombatUnit = VoidElite.create_unit()
		elite.stats.max_hp *= 0.70; elite.stats.hp = elite.stats.max_hp
		bm.enemies.append(elite)
		
		# Солдат справа (70% ХП)
		var s2: CombatUnit = VoidSoldier.create_unit()
		s2.stats.max_hp *= 0.70; s2.stats.hp = s2.stats.max_hp
		bm.enemies.append(s2)
		
		bm.log_message("⚔ Уровень 4: Боевой экзамен за 10 Циклов")
	elif level_id == "level_5":
		is_tutorial = false
		bm.skill_points = 3
		bm.skill_points_changed.emit(3)
		bm.enemies.clear()
		
		# Солдат Пустоты (100% ХП)
		var s1 := VoidSoldier.create_unit()
		bm.enemies.append(s1)
		
		# Элитный Страж в центре (100% ХП = 19800)
		var elite := VoidElite.create_unit()
		bm.enemies.append(elite)
		
		# Солдат Пустоты (100% ХП)
		var s2 := VoidSoldier.create_unit()
		bm.enemies.append(s2)
		
		bm.log_message("⚔ Уровень 5: Экзамен против Элитного Стража и Солдатов (100% ХП)")
	elif level_id == "level_6":
		is_tutorial = false
		bm.skill_points = 3
		bm.skill_points_changed.emit(3)
		bm.enemies.clear()
		for i in 5:
			var soldier: CombatUnit = VoidSoldier.create_unit()
			soldier.stats.max_hp *= 0.50
			soldier.stats.hp = soldier.stats.max_hp
			bm.enemies.append(soldier)
		bm.log_message("⚔ Уровень 6: 5 Солдатов Пустоты (50% ХП, Аномалия: Эрудиция +20% урона)")
	elif level_id == "level_7":
		is_tutorial = false
		bm.skill_points = 3
		bm.enemies.clear()
		for i in 3:
			var elite: CombatUnit = VoidElite.create_unit()
			elite.stats.max_hp *= 0.60
			elite.stats.hp = elite.stats.max_hp
			bm.enemies.append(elite)
		bm.log_message("⚔ Уровень 7: 3 Элитных Стража (60% ХП, Аномалия: Крит. Шанс +50% на 3 хода)")

	elif level_id == "level_8":
		is_tutorial = false
		bm.skill_points = 3
		bm.enemies.clear()
		var boss: CombatUnit = VoidBoss.create_unit()
		boss.stats.max_hp *= 0.48; boss.stats.hp = boss.stats.max_hp
		bm.enemies.append(boss)
		bm.log_message("⚔ Уровень 8: Повелитель Бездны 48% ХП (Аномалия: Охота игнорирует 40% ЗАЩ)")

	elif level_id == "level_9":
		is_tutorial = false
		bm.skill_points = 3
		bm.enemies.clear()
		for i in 2:
			var elite: CombatUnit = VoidElite.create_unit()
			elite.stats.max_hp *= 0.80
			elite.stats.hp = elite.stats.max_hp
			bm.enemies.append(elite)
		for i in 3:
			var soldier: CombatUnit = VoidSoldier.create_unit()
			soldier.stats.max_hp *= 0.80
			soldier.stats.hp = soldier.stats.max_hp
			bm.enemies.append(soldier)
		bm.log_message("⚔ Уровень 9: 2 Стража и 3 Солдатов (80% ХП, Аномалия: Ульт наносит +30% Чистого урона)")
	elif level_id == "level_10":
		is_tutorial = false
		bm.skill_points = 3
		bm.enemies.clear()
		
		var s1: CombatUnit = VoidSoldier.create_unit()
		s1.stats.max_hp *= 1.60; s1.stats.hp = s1.stats.max_hp
		s1.stats.atk *= 2.50
		bm.enemies.append(s1)
		
		# Повелитель Пустоты (Босс) в центре (104% ХП, 200% АТК)
		var boss: CombatUnit = VoidBoss.create_unit()
		boss.stats.max_hp *= 1.04; boss.stats.hp = boss.stats.max_hp
		boss.stats.atk *= 2.00
		bm.enemies.append(boss)
		
		# Солдат бездны справа (160% ХП, 250% АТК)
		var s2: CombatUnit = VoidSoldier.create_unit()
		s2.stats.max_hp *= 1.60; s2.stats.hp = s2.stats.max_hp
		s2.stats.atk *= 2.50
		bm.enemies.append(s2)
		
		bm.log_message("⚔ Уровень 10 (Босс): Повелитель Бездны и Солдаты")
	elif level_id == "level_11":
		is_tutorial = false
		bm.skill_points = 3
		bm.skill_points_changed.emit(3)
		bm.enemies.clear()
		for i in 5:
			var inf: CombatUnit = Infected.create_unit()
			inf.stats.max_hp = 49500.0
			inf.stats.hp = 49500.0
			inf.stats.atk = 1650.0
			bm.enemies.append(inf)
		bm.log_message("⚔ Уровень 11: Очаг Заражения (5 Заражённых)")
	elif level_id == "level_12":
		is_tutorial = false
		bm.skill_points = 3
		bm.skill_points_changed.emit(3)
		bm.enemies.clear()
		var inf1: CombatUnit = Infected.create_unit()
		inf1.stats.max_hp = 64350.0; inf1.stats.hp = inf1.stats.max_hp; inf1.stats.atk = 1700.0
		bm.enemies.append(inf1)
		var mutant: CombatUnit = OrthoMutant.create_unit()
		mutant.stats.max_hp = 127600.0; mutant.stats.hp = mutant.stats.max_hp; mutant.stats.atk = 2500.0
		bm.enemies.append(mutant)
		var inf2: CombatUnit = Infected.create_unit()
		inf2.stats.max_hp = 64350.0; inf2.stats.hp = inf2.stats.max_hp; inf2.stats.atk = 1700.0
		bm.enemies.append(inf2)
		bm.log_message("⚔ Уровень 12: Биохимическая Мутация (Орто Мутант и Заражённые)")
	elif level_id == "level_13":
		is_tutorial = false
		bm.skill_points = 3
		bm.skill_points_changed.emit(3)
		bm.enemies.clear()
		var arm1: CombatUnit = VoidArmored.create_unit()
		arm1.stats.max_hp = 84825.0; arm1.stats.hp = arm1.stats.max_hp; arm1.stats.def = 1250.0; arm1.stats.atk = 1600.0
		bm.enemies.append(arm1)
		var elite: CombatUnit = VoidElite.create_unit()
		elite.stats.max_hp = 98010.0; elite.stats.hp = elite.stats.max_hp; elite.stats.def = 900.0; elite.stats.atk = 2200.0
		bm.enemies.append(elite)
		var arm2: CombatUnit = VoidArmored.create_unit()
		arm2.stats.max_hp = 84825.0; arm2.stats.hp = arm2.stats.max_hp; arm2.stats.def = 1250.0; arm2.stats.atk = 1600.0
		bm.enemies.append(arm2)
		bm.log_message("⚔ Уровень 13: Бронированный Авангард (2 Бронированных Стража и Элитный Страж)")
	elif level_id == "level_14":
		is_tutorial = false
		bm.skill_points = 3
		bm.skill_points_changed.emit(3)
		bm.enemies.clear()
		var inf1: CombatUnit = Infected.create_unit()
		inf1.stats.max_hp = 59400.0; inf1.stats.hp = inf1.stats.max_hp; inf1.stats.atk = 1650.0
		bm.enemies.append(inf1)
		var mutant: CombatUnit = OrthoMutant.create_unit()
		mutant.stats.max_hp = 139200.0; mutant.stats.hp = mutant.stats.max_hp; mutant.stats.atk = 2600.0
		bm.enemies.append(mutant)
		var elite: CombatUnit = VoidElite.create_unit()
		elite.stats.max_hp = 80190.0; elite.stats.hp = elite.stats.max_hp; elite.stats.atk = 2200.0
		bm.enemies.append(elite)
		var inf2: CombatUnit = Infected.create_unit()
		inf2.stats.max_hp = 59400.0; inf2.stats.hp = inf2.stats.max_hp; inf2.stats.atk = 1650.0
		bm.enemies.append(inf2)
		bm.log_message("⚔ Уровень 14: Симбиоз Мутации и Пустоты")
	elif level_id == "level_15":
		is_tutorial = false
		bm.skill_points = 3
		bm.skill_points_changed.emit(3)
		bm.enemies.clear()
		var inf1: CombatUnit = Infected.create_unit()
		inf1.stats.max_hp = 64350.0; inf1.stats.hp = inf1.stats.max_hp; inf1.stats.atk = 1800.0
		bm.enemies.append(inf1)
		var virus: CombatUnit = ServerVirus.create_unit()
		virus.stats.max_hp = 243000.0; virus.stats.hp = virus.stats.max_hp; virus.stats.atk = 2800.0
		virus.set_meta("server_virus_firewall", 4)
		bm.enemies.append(virus)
		var inf2: CombatUnit = Infected.create_unit()
		inf2.stats.max_hp = 64350.0; inf2.stats.hp = inf2.stats.max_hp; inf2.stats.atk = 1800.0
		bm.enemies.append(inf2)
		bm.log_message("⚔ Уровень 15 (Мини-босс): Серверный Сбой (Серверный Вирус и Заражённые)")
	elif level_id == "level_16":
		is_tutorial = false
		bm.skill_points = 3
		bm.skill_points_changed.emit(3)
		bm.enemies.clear()
		var v1: CombatUnit = ServerVirus.create_unit()
		v1.stats.max_hp = 141750.0; v1.stats.hp = v1.stats.max_hp; v1.stats.atk = 2400.0
		v1.set_meta("server_virus_firewall", 2)
		bm.enemies.append(v1)
		var s1: CombatUnit = VoidSoldier.create_unit()
		s1.stats.max_hp = 52650.0; s1.stats.hp = s1.stats.max_hp; s1.stats.atk = 2800.0
		bm.enemies.append(s1)
		var v2: CombatUnit = ServerVirus.create_unit()
		v2.stats.max_hp = 141750.0; v2.stats.hp = v2.stats.max_hp; v2.stats.atk = 2400.0
		v2.set_meta("server_virus_firewall", 2)
		bm.enemies.append(v2)
		var s2: CombatUnit = VoidSoldier.create_unit()
		s2.stats.max_hp = 52650.0; s2.stats.hp = s2.stats.max_hp; s2.stats.atk = 2800.0
		bm.enemies.append(s2)
		bm.log_message("⚔ Уровень 16: Прорыв Сети (2 Вируса и 2 Солдата Бездны)")
	elif level_id == "level_17":
		is_tutorial = false
		bm.skill_points = 3
		bm.skill_points_changed.emit(3)
		bm.enemies.clear()
		var m1: CombatUnit = OrthoMutant.create_unit()
		m1.stats.max_hp = 150800.0; m1.stats.hp = m1.stats.max_hp; m1.stats.atk = 2700.0
		bm.enemies.append(m1)
		var arm: CombatUnit = VoidArmored.create_unit()
		arm.stats.max_hp = 104400.0; arm.stats.hp = arm.stats.max_hp; arm.stats.def = 1300.0; arm.stats.atk = 1800.0
		bm.enemies.append(arm)
		var m2: CombatUnit = OrthoMutant.create_unit()
		m2.stats.max_hp = 150800.0; m2.stats.hp = m2.stats.max_hp; m2.stats.atk = 2700.0
		bm.enemies.append(m2)
		bm.log_message("⚔ Уровень 17: Двойной Биохазард (2 Орто Мутанта и Бронированный Страж)")
	elif level_id == "level_18":
		is_tutorial = false
		bm.skill_points = 3
		bm.skill_points_changed.emit(3)
		bm.enemies.clear()
		var e1: CombatUnit = VoidElite.create_unit()
		e1.stats.max_hp = 111375.0; e1.stats.hp = e1.stats.max_hp; e1.stats.atk = 2600.0
		bm.enemies.append(e1)
		var boss: CombatUnit = VoidBoss.create_unit()
		boss.stats.max_hp = 210600.0; boss.stats.hp = boss.stats.max_hp; boss.stats.atk = 3200.0
		bm.enemies.append(boss)
		var e2: CombatUnit = VoidElite.create_unit()
		e2.stats.max_hp = 111375.0; e2.stats.hp = e2.stats.max_hp; e2.stats.atk = 2600.0
		bm.enemies.append(e2)
		bm.log_message("⚔ Уровень 18: Гвардия Забвения (Повелитель Бездны и 2 Элитных Стража)")
	elif level_id == "level_19":
		is_tutorial = false
		bm.skill_points = 3
		bm.skill_points_changed.emit(3)
		bm.enemies.clear()
		var virus: CombatUnit = ServerVirus.create_unit()
		virus.stats.max_hp = 162000.0; virus.stats.hp = virus.stats.max_hp; virus.stats.atk = 2700.0
		virus.set_meta("server_virus_firewall", 3)
		bm.enemies.append(virus)
		var mutant: CombatUnit = OrthoMutant.create_unit()
		mutant.stats.max_hp = 162400.0; mutant.stats.hp = mutant.stats.max_hp; mutant.stats.atk = 2800.0
		bm.enemies.append(mutant)
		var elite: CombatUnit = VoidElite.create_unit()
		elite.stats.max_hp = 133650.0; elite.stats.hp = elite.stats.max_hp; elite.stats.atk = 2800.0
		bm.enemies.append(elite)
		bm.log_message("⚔ Уровень 19: Преддверие Бездны (Трио Элит: Вирус, Мутант и Страж)")
	elif level_id == "level_20":
		is_tutorial = false
		bm.skill_points = 3
		bm.skill_points_changed.emit(3)
		bm.enemies.clear()
		var s1: CombatUnit = VoidSoldier.create_unit()
		s1.stats.max_hp = 70200.0; s1.stats.hp = s1.stats.max_hp; s1.stats.atk = 2800.0
		bm.enemies.append(s1)
		var silhouette: CombatUnit = MaskedSilhouette.create_unit()
		silhouette.stats.max_hp = 180000.0; silhouette.stats.hp = silhouette.stats.max_hp; silhouette.stats.atk = 2800.0
		silhouette.set_meta("base_hp_original", 180000.0)
		bm.enemies.append(silhouette)
		var s2: CombatUnit = VoidSoldier.create_unit()
		s2.stats.max_hp = 70200.0; s2.stats.hp = s2.stats.max_hp; s2.stats.atk = 2800.0
		bm.enemies.append(s2)
		bm.log_message("⚔ Уровень 20 (БОСС): Силуэт в Маске (2 Фазы) и Солдаты Бездны")
	elif level_id == "level_21":
		is_tutorial = false
		bm.skill_points = 3
		bm.skill_points_changed.emit(3)
		bm.enemies.clear()
		var mutant: CombatUnit = OrthoMutant.create_unit()
		mutant.stats.max_hp = 160000.0; mutant.stats.hp = mutant.stats.max_hp; mutant.stats.atk = 2500.0
		mutant.slot_index = 0
		bm.enemies.append(mutant)
		var cleaner1: CombatUnit = CitadelCleaner.create_unit(1, true)
		cleaner1.stats.max_hp = 75000.0; cleaner1.stats.hp = cleaner1.stats.max_hp; cleaner1.stats.atk = 1900.0
		bm.enemies.append(cleaner1)
		var cleaner2: CombatUnit = CitadelCleaner.create_unit(2, true)
		cleaner2.stats.max_hp = 75000.0; cleaner2.stats.hp = cleaner2.stats.max_hp; cleaner2.stats.atk = 1900.0
		bm.enemies.append(cleaner2)
		var soldier: CombatUnit = VoidSoldier.create_unit()
		soldier.stats.max_hp = 60000.0; soldier.stats.hp = soldier.stats.max_hp; soldier.stats.atk = 2200.0
		soldier.slot_index = 3
		bm.enemies.append(soldier)
		bm.log_message("⚔ Уровень 21: Фильтрационный шлюз Цитадели (Орто Мутант, 2 Чистильщика и Солдат Пустоты)")

	elif level_id == "level_22":
		is_tutorial = false
		bm.skill_points = 3
		bm.skill_points_changed.emit(3)
		bm.enemies.clear()
		var virus: CombatUnit = ServerVirus.create_unit()
		virus.stats.max_hp = 180000.0; virus.stats.hp = virus.stats.max_hp; virus.stats.atk = 2600.0
		virus.set_meta("server_virus_firewall", 3)
		virus.slot_index = 0
		bm.enemies.append(virus)
		var cleaner1: CombatUnit = CitadelCleaner.create_unit(1, true)
		cleaner1.stats.max_hp = 80000.0; cleaner1.stats.hp = cleaner1.stats.max_hp; cleaner1.stats.atk = 2000.0
		bm.enemies.append(cleaner1)
		var cleaner2: CombatUnit = CitadelCleaner.create_unit(2, true)
		cleaner2.stats.max_hp = 80000.0; cleaner2.stats.hp = cleaner2.stats.max_hp; cleaner2.stats.atk = 2000.0
		bm.enemies.append(cleaner2)
		var arm: CombatUnit = VoidArmored.create_unit()
		arm.stats.max_hp = 110000.0; arm.stats.hp = arm.stats.max_hp; arm.stats.def = 1300.0; arm.stats.atk = 1900.0
		arm.slot_index = 3
		bm.enemies.append(arm)
		bm.log_message("⚔ Уровень 22: Серверный коридор (Серверный Вирус [3 слоя], 2 Чистильщика и Бронированный Страж)")

	elif level_id == "level_23":
		is_tutorial = false
		bm.skill_points = 3
		bm.skill_points_changed.emit(3)
		bm.enemies.clear()
		var horror: CombatUnit = OrtofetaminHorror.create_unit()
		horror.stats.max_hp = 210000.0; horror.stats.hp = horror.stats.max_hp; horror.stats.atk = 2500.0
		horror.slot_index = 0
		bm.enemies.append(horror)
		var inf1: CombatUnit = Infected.create_unit()
		inf1.stats.max_hp = 70000.0; inf1.stats.hp = inf1.stats.max_hp; inf1.stats.atk = 1900.0
		inf1.slot_index = 1
		bm.enemies.append(inf1)
		var inf2: CombatUnit = Infected.create_unit()
		inf2.stats.max_hp = 70000.0; inf2.stats.hp = inf2.stats.max_hp; inf2.stats.atk = 1900.0
		inf2.slot_index = 2
		bm.enemies.append(inf2)
		var cleaner: CombatUnit = CitadelCleaner.create_unit(3, true)
		cleaner.stats.max_hp = 85000.0; cleaner.stats.hp = cleaner.stats.max_hp; cleaner.stats.atk = 2100.0
		bm.enemies.append(cleaner)
		bm.log_message("⚔ Уровень 23: Биохимический отсек (Ужас ортофетамина, 2 Заражённых и Взломанный Чистильщик)")

	elif level_id == "level_24":
		is_tutorial = false
		bm.skill_points = 3
		bm.skill_points_changed.emit(3)
		bm.enemies.clear()
		var memories: CombatUnit = YourMemories.create_unit()
		memories.stats.max_hp = 220000.0; memories.stats.hp = memories.stats.max_hp; memories.stats.atk = 2400.0
		memories.slot_index = 0
		bm.enemies.append(memories)
		var elite: CombatUnit = VoidElite.create_unit()
		elite.stats.max_hp = 170000.0; elite.stats.hp = elite.stats.max_hp; elite.stats.atk = 2500.0
		elite.slot_index = 1
		bm.enemies.append(elite)
		var cleaner1: CombatUnit = CitadelCleaner.create_unit(2, true)
		cleaner1.stats.max_hp = 85000.0; cleaner1.stats.hp = cleaner1.stats.max_hp; cleaner1.stats.atk = 2100.0
		bm.enemies.append(cleaner1)
		var cleaner2: CombatUnit = CitadelCleaner.create_unit(3, true)
		cleaner2.stats.max_hp = 85000.0; cleaner2.stats.hp = cleaner2.stats.max_hp; cleaner2.stats.atk = 2100.0
		bm.enemies.append(cleaner2)
		bm.log_message("⚔ Уровень 24: Архив Консоли (Твои воспоминания, Элитный Страж и 2 Чистильщика)")

	elif level_id == "level_25":
		is_tutorial = false
		bm.skill_points = 3
		bm.skill_points_changed.emit(3)
		bm.enemies.clear()
		var virus: CombatUnit = ServerVirus.create_unit()
		virus.stats.max_hp = 280000.0; virus.stats.hp = virus.stats.max_hp; virus.stats.atk = 2900.0
		virus.set_meta("server_virus_firewall", 5)
		virus.slot_index = 0
		bm.enemies.append(virus)
		var horror: CombatUnit = OrtofetaminHorror.create_unit()
		horror.stats.max_hp = 250000.0; horror.stats.hp = horror.stats.max_hp; horror.stats.atk = 2700.0
		horror.slot_index = 1
		bm.enemies.append(horror)
		var cleaner1: CombatUnit = CitadelCleaner.create_unit(2, true)
		cleaner1.stats.max_hp = 95000.0; cleaner1.stats.hp = cleaner1.stats.max_hp; cleaner1.stats.atk = 2300.0
		bm.enemies.append(cleaner1)
		var cleaner2: CombatUnit = CitadelCleaner.create_unit(3, true)
		cleaner2.stats.max_hp = 95000.0; cleaner2.stats.hp = cleaner2.stats.max_hp; cleaner2.stats.atk = 2300.0
		bm.enemies.append(cleaner2)
		bm.log_message("⚔ Уровень 25 (МИНИ-БОСС): Аварийный протокол Консоли (Вирус [5 слоёв], Ужас ортофетамина и Чистильщики)")

	elif level_id == "level_26":
		is_tutorial = false
		bm.skill_points = 3
		bm.skill_points_changed.emit(3)
		bm.enemies.clear()
		var memories: CombatUnit = YourMemories.create_unit()
		memories.stats.max_hp = 240000.0; memories.stats.hp = memories.stats.max_hp; memories.stats.atk = 2600.0
		memories.slot_index = 0
		bm.enemies.append(memories)
		var boss: CombatUnit = VoidBoss.create_unit()
		boss.stats.max_hp = 220000.0; boss.stats.hp = boss.stats.max_hp; boss.stats.atk = 3000.0
		boss.slot_index = 1
		bm.enemies.append(boss)
		var s1: CombatUnit = VoidSoldier.create_unit()
		s1.stats.max_hp = 75000.0; s1.stats.hp = s1.stats.max_hp; s1.stats.atk = 2400.0
		s1.slot_index = 2
		bm.enemies.append(s1)
		var s2: CombatUnit = VoidSoldier.create_unit()
		s2.stats.max_hp = 75000.0; s2.stats.hp = s2.stats.max_hp; s2.stats.atk = 2400.0
		s2.slot_index = 3
		bm.enemies.append(s2)
		bm.log_message("⚔ Уровень 26: Пересечение Бездны и Сети (Твои воспоминания, Повелитель Бездны и Солдаты)")

	elif level_id == "level_27":
		is_tutorial = false
		bm.skill_points = 3
		bm.skill_points_changed.emit(3)
		bm.enemies.clear()
		var horror: CombatUnit = OrtofetaminHorror.create_unit()
		horror.stats.max_hp = 270000.0; horror.stats.hp = horror.stats.max_hp; horror.stats.atk = 2800.0
		horror.slot_index = 0
		bm.enemies.append(horror)
		var m1: CombatUnit = OrthoMutant.create_unit()
		m1.stats.max_hp = 170000.0; m1.stats.hp = m1.stats.max_hp; m1.stats.atk = 2600.0
		m1.slot_index = 1
		bm.enemies.append(m1)
		var m2: CombatUnit = OrthoMutant.create_unit()
		m2.stats.max_hp = 170000.0; m2.stats.hp = m2.stats.max_hp; m2.stats.atk = 2600.0
		m2.slot_index = 2
		bm.enemies.append(m2)
		var arm: CombatUnit = VoidArmored.create_unit()
		arm.stats.max_hp = 130000.0; arm.stats.hp = arm.stats.max_hp; arm.stats.def = 1400.0; arm.stats.atk = 2200.0
		arm.slot_index = 3
		bm.enemies.append(arm)
		bm.log_message("⚔ Уровень 27: Химический реактор (Ужас ортофетамина, 2 Орто Мутанта и Бронированный Страж)")

	elif level_id == "level_28":
		is_tutorial = false
		bm.skill_points = 3
		bm.skill_points_changed.emit(3)
		bm.enemies.clear()
		var memories: CombatUnit = YourMemories.create_unit()
		memories.stats.max_hp = 250000.0; memories.stats.hp = memories.stats.max_hp; memories.stats.atk = 2700.0
		memories.slot_index = 0
		bm.enemies.append(memories)
		var virus: CombatUnit = ServerVirus.create_unit()
		virus.stats.max_hp = 240000.0; virus.stats.hp = virus.stats.max_hp; virus.stats.atk = 2800.0
		virus.set_meta("server_virus_firewall", 4)
		virus.slot_index = 1
		bm.enemies.append(virus)
		var cleaner1: CombatUnit = CitadelCleaner.create_unit(2, true)
		cleaner1.stats.max_hp = 90000.0; cleaner1.stats.hp = cleaner1.stats.max_hp; cleaner1.stats.atk = 2200.0
		bm.enemies.append(cleaner1)
		var cleaner2: CombatUnit = CitadelCleaner.create_unit(3, true)
		cleaner2.stats.max_hp = 90000.0; cleaner2.stats.hp = cleaner2.stats.max_hp; cleaner2.stats.atk = 2200.0
		bm.enemies.append(cleaner2)
		bm.log_message("⚔ Уровень 28: Центральный сервер (Твои воспоминания, Серверный Вирус [4 слоя] и 2 Чистильщика)")

	elif level_id == "level_29":
		is_tutorial = false
		bm.skill_points = 3
		bm.skill_points_changed.emit(3)
		bm.enemies.clear()
		var memories: CombatUnit = YourMemories.create_unit()
		memories.stats.max_hp = 270000.0; memories.stats.hp = memories.stats.max_hp; memories.stats.atk = 2800.0
		memories.slot_index = 0
		bm.enemies.append(memories)
		var horror: CombatUnit = OrtofetaminHorror.create_unit()
		horror.stats.max_hp = 280000.0; horror.stats.hp = horror.stats.max_hp; horror.stats.atk = 2900.0
		horror.slot_index = 1
		bm.enemies.append(horror)
		var virus: CombatUnit = ServerVirus.create_unit()
		virus.stats.max_hp = 220000.0; virus.stats.hp = virus.stats.max_hp; virus.stats.atk = 2700.0
		virus.set_meta("server_virus_firewall", 3)
		virus.slot_index = 2
		bm.enemies.append(virus)
		var cleaner: CombatUnit = CitadelCleaner.create_unit(3, true)
		cleaner.stats.max_hp = 100000.0; cleaner.stats.hp = cleaner.stats.max_hp; cleaner.stats.atk = 2300.0
		bm.enemies.append(cleaner)
		bm.log_message("⚔ Уровень 29: Преддверие Ядра: Триада Консоли (Твои воспоминания, Ужас ортофетамина, Вирус и Чистильщик)")

	elif level_id == "level_30":
		is_tutorial = false
		bm.skill_points = 3
		bm.skill_points_changed.emit(3)
		bm.enemies.clear()
		var shoji_boss: CombatUnit = ShojiVz.create_unit()
		shoji_boss.stats.max_hp = 350000.0; shoji_boss.stats.hp = shoji_boss.stats.max_hp; shoji_boss.stats.atk = 2700.0
		shoji_boss.stats.def = 1000.0
		shoji_boss.set_meta("phase_2_hp", 450000.0)
		shoji_boss.set_meta("phase_2_atk", 3200.0)
		shoji_boss.slot_index = 0
		bm.enemies.append(shoji_boss)
		var cleaner1: CombatUnit = CitadelCleaner.create_unit(1, true)
		cleaner1.stats.max_hp = 90000.0; cleaner1.stats.hp = cleaner1.stats.max_hp; cleaner1.stats.atk = 2200.0
		bm.enemies.append(cleaner1)
		var cleaner2: CombatUnit = CitadelCleaner.create_unit(2, true)
		cleaner2.stats.max_hp = 90000.0; cleaner2.stats.hp = cleaner2.stats.max_hp; cleaner2.stats.atk = 2200.0
		bm.enemies.append(cleaner2)
		bm.log_message("⚔ Уровень 30 (ВЕЛИКИЙ БОСС): Сёдзи ВЗ • Воплощение Зависти (2 Фазы, Брандмауэр Цитадели, Каскадный сбой)")

	elif level_id == "level_31":
		is_tutorial = false
		bm.skill_points = 3
		bm.skill_points_changed.emit(3)
		bm.enemies.clear()
		var memories: CombatUnit = YourMemories.create_unit()
		memories.stats.max_hp = 280000.0; memories.stats.hp = memories.stats.max_hp; memories.stats.atk = 2800.0
		memories.slot_index = 0
		bm.enemies.append(memories)
		var slave1: CombatUnit = AntimatterSlave.create_unit(1)
		slave1.stats.max_hp = 120000.0; slave1.stats.hp = slave1.stats.max_hp; slave1.stats.atk = 2200.0
		bm.enemies.append(slave1)
		var slave2: CombatUnit = AntimatterSlave.create_unit(2)
		slave2.stats.max_hp = 120000.0; slave2.stats.hp = slave2.stats.max_hp; slave2.stats.atk = 2200.0
		bm.enemies.append(slave2)
		var cleaner: CombatUnit = CitadelCleaner.create_unit(3, true)
		cleaner.stats.max_hp = 90000.0; cleaner.stats.hp = cleaner.stats.max_hp; cleaner.stats.atk = 2100.0
		bm.enemies.append(cleaner)
		bm.log_message("⚔ Уровень 31: Разлом сингулярности (Твои воспоминания, 2 Раба антиматерии, Чистильщик цитадели)")

	elif level_id == "level_32":
		is_tutorial = false
		bm.skill_points = 3
		bm.skill_points_changed.emit(3)
		bm.enemies.clear()
		var horror: CombatUnit = OrtofetaminHorror.create_unit()
		horror.stats.max_hp = 290000.0; horror.stats.hp = horror.stats.max_hp; horror.stats.atk = 2900.0
		horror.slot_index = 0
		bm.enemies.append(horror)
		var slave1: CombatUnit = AntimatterSlave.create_unit(1)
		slave1.stats.max_hp = 125000.0; slave1.stats.hp = slave1.stats.max_hp; slave1.stats.atk = 2200.0
		bm.enemies.append(slave1)
		var slave2: CombatUnit = AntimatterSlave.create_unit(2)
		slave2.stats.max_hp = 125000.0; slave2.stats.hp = slave2.stats.max_hp; slave2.stats.atk = 2200.0
		bm.enemies.append(slave2)
		var infected: CombatUnit = Infected.create_unit()
		infected.stats.max_hp = 85000.0; infected.stats.hp = infected.stats.max_hp; infected.stats.atk = 2000.0
		infected.slot_index = 3
		bm.enemies.append(infected)
		bm.log_message("⚔ Уровень 32: Токсичные нити (Ужас ортофетамина, 2 Раба антиматерии, Заражённый)")

	elif level_id == "level_33":
		is_tutorial = false
		bm.skill_points = 3
		bm.skill_points_changed.emit(3)
		bm.enemies.clear()
		var memories: CombatUnit = YourMemories.create_unit()
		memories.stats.max_hp = 290000.0; memories.stats.hp = memories.stats.max_hp; memories.stats.atk = 2900.0
		memories.slot_index = 0
		bm.enemies.append(memories)
		var horror: CombatUnit = OrtofetaminHorror.create_unit()
		horror.stats.max_hp = 290000.0; horror.stats.hp = horror.stats.max_hp; horror.stats.atk = 2900.0
		horror.slot_index = 1
		bm.enemies.append(horror)
		var slave1: CombatUnit = AntimatterSlave.create_unit(2)
		slave1.stats.max_hp = 130000.0; slave1.stats.hp = slave1.stats.max_hp; slave1.stats.atk = 2250.0
		bm.enemies.append(slave1)
		var slave2: CombatUnit = AntimatterSlave.create_unit(3)
		slave2.stats.max_hp = 130000.0; slave2.stats.hp = slave2.stats.max_hp; slave2.stats.atk = 2250.0
		bm.enemies.append(slave2)
		bm.log_message("⚔ Уровень 33: Тандем кошмаров (Твои воспоминания, Ужас ортофетамина, 2 Раба антиматерии)")

	elif level_id == "level_34":
		is_tutorial = false
		bm.skill_points = 3
		bm.skill_points_changed.emit(3)
		bm.enemies.clear()
		var virus: CombatUnit = ServerVirus.create_unit()
		virus.stats.max_hp = 260000.0; virus.stats.hp = virus.stats.max_hp; virus.stats.atk = 2800.0
		virus.set_meta("server_virus_firewall", 4)
		virus.slot_index = 0
		bm.enemies.append(virus)
		var memories: CombatUnit = YourMemories.create_unit()
		memories.stats.max_hp = 300000.0; memories.stats.hp = memories.stats.max_hp; memories.stats.atk = 2950.0
		memories.slot_index = 1
		bm.enemies.append(memories)
		var slave1: CombatUnit = AntimatterSlave.create_unit(2)
		slave1.stats.max_hp = 135000.0; slave1.stats.hp = slave1.stats.max_hp; slave1.stats.atk = 2300.0
		bm.enemies.append(slave1)
		var slave2: CombatUnit = AntimatterSlave.create_unit(3)
		slave2.stats.max_hp = 135000.0; slave2.stats.hp = slave2.stats.max_hp; slave2.stats.atk = 2300.0
		bm.enemies.append(slave2)
		bm.log_message("⚔ Уровень 34: Системный тупик (Серверный Вирус [4 слоя], Твои воспоминания, 2 Раба антиматерии)")

	elif level_id == "level_35":
		is_tutorial = false
		bm.skill_points = 3
		bm.skill_points_changed.emit(3)
		bm.enemies.clear()
		var velz_boss: CombatUnit = VelzebulBoss.create_unit()
		velz_boss.stats.max_hp = 380000.0; velz_boss.stats.hp = velz_boss.stats.max_hp; velz_boss.stats.atk = 2800.0
		velz_boss.stats.def = 1000.0
		velz_boss.set_meta("phase_2_hp", 470000.0)
		velz_boss.set_meta("phase_2_atk", 3300.0)
		velz_boss.set_meta("phase_2_def", 1100.0)
		velz_boss.slot_index = 0
		bm.enemies.append(velz_boss)
		var slave1: CombatUnit = AntimatterSlave.create_unit(1)
		slave1.stats.max_hp = 130000.0; slave1.stats.hp = slave1.stats.max_hp; slave1.stats.atk = 2250.0
		bm.enemies.append(slave1)
		var slave2: CombatUnit = AntimatterSlave.create_unit(2)
		slave2.stats.max_hp = 130000.0; slave2.stats.hp = slave2.stats.max_hp; slave2.stats.atk = 2250.0
		bm.enemies.append(slave2)
		bm.log_message("⚔ Уровень 35 (БОСС): Вельзевул • Владычица Мух (2 Фазы, Панцирь антиматерии, Рикошет урона)")

	elif level_id == "level_36":
		is_tutorial = false
		bm.skill_points = 3
		bm.skill_points_changed.emit(3)
		bm.enemies.clear()
		var memories: CombatUnit = YourMemories.create_unit()
		memories.stats.max_hp = 320000.0; memories.stats.hp = memories.stats.max_hp; memories.stats.atk = 3000.0
		memories.slot_index = 0
		bm.enemies.append(memories)
		var arm: CombatUnit = VoidArmored.create_unit()
		arm.stats.max_hp = 160000.0; arm.stats.hp = arm.stats.max_hp; arm.stats.atk = 2400.0
		arm.slot_index = 1
		bm.enemies.append(arm)
		var slave1: CombatUnit = AntimatterSlave.create_unit(2)
		slave1.stats.max_hp = 140000.0; slave1.stats.hp = slave1.stats.max_hp; slave1.stats.atk = 2300.0
		bm.enemies.append(slave1)
		var slave2: CombatUnit = AntimatterSlave.create_unit(3)
		slave2.stats.max_hp = 140000.0; slave2.stats.hp = slave2.stats.max_hp; slave2.stats.atk = 2300.0
		bm.enemies.append(slave2)
		bm.log_message("⚔ Уровень 36: Стальная память (Твои воспоминания, Бронированный страж, 2 Раба антиматерии)")

	elif level_id == "level_37":
		is_tutorial = false
		bm.skill_points = 3
		bm.skill_points_changed.emit(3)
		bm.enemies.clear()
		var horror: CombatUnit = OrtofetaminHorror.create_unit()
		horror.stats.max_hp = 330000.0; horror.stats.hp = horror.stats.max_hp; horror.stats.atk = 3050.0
		horror.slot_index = 0
		bm.enemies.append(horror)
		var vboss: CombatUnit = VoidBoss.create_unit()
		vboss.stats.max_hp = 260000.0; vboss.stats.hp = vboss.stats.max_hp; vboss.stats.atk = 2700.0
		vboss.slot_index = 1
		bm.enemies.append(vboss)
		var slave1: CombatUnit = AntimatterSlave.create_unit(2)
		slave1.stats.max_hp = 140000.0; slave1.stats.hp = slave1.stats.max_hp; slave1.stats.atk = 2300.0
		bm.enemies.append(slave1)
		var slave2: CombatUnit = AntimatterSlave.create_unit(3)
		slave2.stats.max_hp = 140000.0; slave2.stats.hp = slave2.stats.max_hp; slave2.stats.atk = 2300.0
		bm.enemies.append(slave2)
		bm.log_message("⚔ Уровень 37: Двойная бездна (Ужас ортофетамина, Повелитель Бездны, 2 Раба антиматерии)")

	elif level_id == "level_38":
		is_tutorial = false
		bm.skill_points = 3
		bm.skill_points_changed.emit(3)
		bm.enemies.clear()
		var memories: CombatUnit = YourMemories.create_unit()
		memories.stats.max_hp = 340000.0; memories.stats.hp = memories.stats.max_hp; memories.stats.atk = 3100.0
		memories.slot_index = 0
		bm.enemies.append(memories)
		var horror: CombatUnit = OrtofetaminHorror.create_unit()
		horror.stats.max_hp = 340000.0; horror.stats.hp = horror.stats.max_hp; horror.stats.atk = 3100.0
		horror.slot_index = 1
		bm.enemies.append(horror)
		var slave1: CombatUnit = AntimatterSlave.create_unit(2)
		slave1.stats.max_hp = 150000.0; slave1.stats.hp = slave1.stats.max_hp; slave1.stats.atk = 2400.0
		bm.enemies.append(slave1)
		var slave2: CombatUnit = AntimatterSlave.create_unit(3)
		slave2.stats.max_hp = 150000.0; slave2.stats.hp = slave2.stats.max_hp; slave2.stats.atk = 2400.0
		bm.enemies.append(slave2)
		bm.log_message("⚔ Уровень 38: Предел восприятия (Твои воспоминания, Ужас ортофетамина, 2 Раба антиматерии)")

	elif level_id == "level_39":
		is_tutorial = false
		bm.skill_points = 3
		bm.skill_points_changed.emit(3)
		bm.enemies.clear()
		var memories: CombatUnit = YourMemories.create_unit()
		memories.stats.max_hp = 350000.0; memories.stats.hp = memories.stats.max_hp; memories.stats.atk = 3150.0
		memories.slot_index = 0
		bm.enemies.append(memories)
		var horror: CombatUnit = OrtofetaminHorror.create_unit()
		horror.stats.max_hp = 350000.0; horror.stats.hp = horror.stats.max_hp; horror.stats.atk = 3150.0
		horror.slot_index = 1
		bm.enemies.append(horror)
		var virus: CombatUnit = ServerVirus.create_unit()
		virus.stats.max_hp = 300000.0; virus.stats.hp = virus.stats.max_hp; virus.stats.atk = 2900.0
		virus.set_meta("server_virus_firewall", 5)
		virus.slot_index = 2
		bm.enemies.append(virus)
		var slave: CombatUnit = AntimatterSlave.create_unit(3)
		slave.stats.max_hp = 160000.0; slave.stats.hp = slave.stats.max_hp; slave.stats.atk = 2450.0
		bm.enemies.append(slave)
		bm.log_message("⚔ Уровень 39: Врата Забвения (Квартет: Воспоминания, Ужас, Вирус [5 слоёв], Раб)")

	elif level_id == "level_40":
		is_tutorial = false
		bm.skill_points = 3
		bm.skill_points_changed.emit(3)
		bm.enemies.clear()
		var rimes_boss: CombatUnit = RimesFinalBoss.create_unit()
		rimes_boss.stats.max_hp = 420000.0; rimes_boss.stats.hp = rimes_boss.stats.max_hp; rimes_boss.stats.atk = 3500.0
		rimes_boss.stats.def = 2300.0
		rimes_boss.set_meta("max_phases", 3)
		rimes_boss.set_meta("phase_2_hp", 690000.0)
		rimes_boss.set_meta("phase_2_atk", 3900.0)
		rimes_boss.set_meta("phase_2_def", 2500.0)
		rimes_boss.set_meta("phase_3_hp", 1035000.0)
		rimes_boss.set_meta("phase_3_atk", 4300.0)
		rimes_boss.set_meta("phase_3_def", 2700.0)
		rimes_boss.slot_index = 0
		bm.enemies.append(rimes_boss)
		var paws: CombatUnit = VoidPaws.create_unit(1)
		paws.stats.max_hp = 110000.0; paws.stats.hp = paws.stats.max_hp; paws.stats.atk = 3300.0
		bm.enemies.append(paws)
		bm.log_message("⚔ Уровень 40 (ФИНАЛЬНЫЙ БОСС): Раймс • Финальный Босс (3 Фазы, Хор Человечества, Лапы Ничто)")

	elif level_id == "level_41":
		is_tutorial = false
		bm.skill_points = 3
		bm.skill_points_changed.emit(3)
		bm.enemies.clear()
		var ins: CombatUnit = Insurgent.create_unit(0)
		ins.stats.max_hp = 380000.0; ins.stats.hp = ins.stats.max_hp; ins.stats.atk = 3500.0
		bm.enemies.append(ins)
		var inf: CombatUnit = Infected.create_unit()
		inf.stats.max_hp = 240000.0; inf.stats.hp = inf.stats.max_hp; inf.stats.atk = 3200.0
		inf.slot_index = 1
		bm.enemies.append(inf)
		var slave: CombatUnit = AntimatterSlave.create_unit(2)
		slave.stats.max_hp = 190000.0; slave.stats.hp = slave.stats.max_hp; slave.stats.atk = 3100.0
		bm.enemies.append(slave)
		bm.log_message("⚔ Уровень 41: Мятеж в тени Бездны (Восставший, Заражённый, Раб Антиматерии)")

	elif level_id == "level_42":
		is_tutorial = false
		bm.skill_points = 3
		bm.skill_points_changed.emit(3)
		bm.enemies.clear()
		var elite: CombatUnit = VoidElite.create_unit()
		elite.stats.max_hp = 360000.0; elite.stats.hp = elite.stats.max_hp; elite.stats.atk = 3550.0
		elite.slot_index = 0
		bm.enemies.append(elite)
		var ins: CombatUnit = Insurgent.create_unit(1)
		ins.stats.max_hp = 390000.0; ins.stats.hp = ins.stats.max_hp; ins.stats.atk = 3550.0
		bm.enemies.append(ins)
		var slave: CombatUnit = AntimatterSlave.create_unit(2)
		slave.stats.max_hp = 200000.0; slave.stats.hp = slave.stats.max_hp; slave.stats.atk = 3150.0
		bm.enemies.append(slave)
		bm.log_message("⚔ Уровень 42: Зов Лунной Девы (Элитный Страж, Восставший, Раб Антиматерии)")

	elif level_id == "level_43":
		is_tutorial = false
		bm.skill_points = 3
		bm.skill_points_changed.emit(3)
		bm.enemies.clear()
		var mem: CombatUnit = YourMemories.create_unit()
		mem.stats.max_hp = 420000.0; mem.stats.hp = mem.stats.max_hp; mem.stats.atk = 3600.0
		mem.slot_index = 0
		bm.enemies.append(mem)
		var arm: CombatUnit = VoidArmored.create_unit()
		arm.stats.max_hp = 340000.0; arm.stats.hp = arm.stats.max_hp; arm.stats.atk = 3500.0
		arm.slot_index = 1
		bm.enemies.append(arm)
		var slave: CombatUnit = AntimatterSlave.create_unit(2)
		slave.stats.max_hp = 220000.0; slave.stats.hp = slave.stats.max_hp; slave.stats.atk = 3200.0
		bm.enemies.append(slave)
		bm.log_message("⚔ Уровень 43: Эхо Забвения (Твои Воспоминания, Бронированный Страж, Раб Антиматерии)")

	elif level_id == "level_44":
		is_tutorial = false
		bm.skill_points = 3
		bm.skill_points_changed.emit(3)
		bm.enemies.clear()
		var ins: CombatUnit = Insurgent.create_unit(0)
		ins.stats.max_hp = 420000.0; ins.stats.hp = ins.stats.max_hp; ins.stats.atk = 3650.0
		bm.enemies.append(ins)
		var inf: CombatUnit = Infected.create_unit()
		inf.stats.max_hp = 260000.0; inf.stats.hp = inf.stats.max_hp; inf.stats.atk = 3300.0
		inf.slot_index = 1
		bm.enemies.append(inf)
		var arm: CombatUnit = VoidArmored.create_unit()
		arm.stats.max_hp = 350000.0; arm.stats.hp = arm.stats.max_hp; arm.stats.atk = 3550.0
		arm.slot_index = 2
		bm.enemies.append(arm)
		var slave: CombatUnit = AntimatterSlave.create_unit(3)
		slave.stats.max_hp = 230000.0; slave.stats.hp = slave.stats.max_hp; slave.stats.atk = 3250.0
		bm.enemies.append(slave)
		bm.log_message("⚔ Уровень 44: Цепной Сверхпрорыв (Восставший, Заражённый, Бронированный Страж, Раб)")

	elif level_id == "level_45":
		is_tutorial = false
		bm.skill_points = 3
		bm.skill_points_changed.emit(3)
		bm.enemies.clear()
		var horror: CombatUnit = OrtofetaminHorror.create_unit()
		horror.stats.max_hp = 480000.0; horror.stats.hp = horror.stats.max_hp; horror.stats.atk = 3800.0
		horror.set_meta("phase_2_hp", 620000.0)
		horror.set_meta("phase_2_atk", 4200.0)
		horror.slot_index = 0
		bm.enemies.append(horror)
		var ins: CombatUnit = Insurgent.create_unit(1)
		ins.stats.max_hp = 420000.0; ins.stats.hp = ins.stats.max_hp; ins.stats.atk = 3700.0
		bm.enemies.append(ins)
		var slave: CombatUnit = AntimatterSlave.create_unit(2)
		slave.stats.max_hp = 240000.0; slave.stats.hp = slave.stats.max_hp; slave.stats.atk = 3300.0
		bm.enemies.append(slave)
		bm.log_message("⚔ Уровень 45 (МИНИ-БОСС): Мутировавший Ужас (2 Фазы, Токсичный Мятеж, 7 Круток)")

	elif level_id == "level_46":
		is_tutorial = false
		bm.skill_points = 3
		bm.skill_points_changed.emit(3)
		bm.enemies.clear()
		var vboss: CombatUnit = VoidBoss.create_unit()
		vboss.stats.max_hp = 460000.0; vboss.stats.hp = vboss.stats.max_hp; vboss.stats.atk = 3750.0
		vboss.slot_index = 0
		bm.enemies.append(vboss)
		var ins: CombatUnit = Insurgent.create_unit(1)
		ins.stats.max_hp = 440000.0; ins.stats.hp = ins.stats.max_hp; ins.stats.atk = 3750.0
		bm.enemies.append(ins)
		var inf: CombatUnit = Infected.create_unit()
		inf.stats.max_hp = 270000.0; inf.stats.hp = inf.stats.max_hp; inf.stats.atk = 3350.0
		inf.slot_index = 2
		bm.enemies.append(inf)
		var slave: CombatUnit = AntimatterSlave.create_unit(3)
		slave.stats.max_hp = 250000.0; slave.stats.hp = slave.stats.max_hp; slave.stats.atk = 3300.0
		bm.enemies.append(slave)
		bm.log_message("⚔ Уровень 46: Астральный Щит и Раж (Повелитель Бездны, Восставший, Заражённый, Раб)")

	elif level_id == "level_47":
		is_tutorial = false
		bm.skill_points = 3
		bm.skill_points_changed.emit(3)
		bm.enemies.clear()
		var ins: CombatUnit = Insurgent.create_unit(0)
		ins.stats.max_hp = 460000.0; ins.stats.hp = ins.stats.max_hp; ins.stats.atk = 3800.0
		bm.enemies.append(ins)
		var elite: CombatUnit = VoidElite.create_unit()
		elite.stats.max_hp = 440000.0; elite.stats.hp = elite.stats.max_hp; elite.stats.atk = 3750.0
		elite.slot_index = 1
		bm.enemies.append(elite)
		var cleaner: CombatUnit = CitadelCleaner.create_unit(2, true)
		cleaner.stats.max_hp = 320000.0; cleaner.stats.hp = cleaner.stats.max_hp; cleaner.stats.atk = 3600.0
		bm.enemies.append(cleaner)
		var slave: CombatUnit = AntimatterSlave.create_unit(3)
		slave.stats.max_hp = 260000.0; slave.stats.hp = slave.stats.max_hp; slave.stats.atk = 3350.0
		bm.enemies.append(slave)
		bm.log_message("⚔ Уровень 47: Сингулярность Пробития (Восставший, Элитный Страж, Чистильщик, Раб)")

	elif level_id == "level_48":
		is_tutorial = false
		bm.skill_points = 3
		bm.skill_points_changed.emit(3)
		bm.enemies.clear()
		var silhouette: CombatUnit = MaskedSilhouette.create_unit()
		silhouette.stats.max_hp = 580000.0; silhouette.stats.hp = silhouette.stats.max_hp; silhouette.stats.atk = 3800.0; silhouette.stats.def = 1150.0
		silhouette.set_meta("base_hp_original", 580000.0)
		silhouette.set_meta("phase_2_hp", 850000.0)
		silhouette.set_meta("phase_2_atk", 4400.0)
		silhouette.set_meta("phase_2_def", 1300.0)
		silhouette.slot_index = 0
		bm.enemies.append(silhouette)
		var ins: CombatUnit = Insurgent.create_unit(1)
		ins.stats.max_hp = 480000.0; ins.stats.hp = ins.stats.max_hp; ins.stats.atk = 3900.0
		bm.enemies.append(ins)
		var slave: CombatUnit = AntimatterSlave.create_unit(2)
		slave.stats.max_hp = 270000.0; slave.stats.hp = slave.stats.max_hp; slave.stats.atk = 3400.0
		bm.enemies.append(slave)
		bm.log_message("⚔ Уровень 48 (БОСС): Силуэт в Маске (2 Фазы), Восставший, Раб Антиматерии")

	elif level_id == "level_49":
		is_tutorial = false
		bm.skill_points = 3
		bm.skill_points_changed.emit(3)
		bm.enemies.clear()
		var virus: CombatUnit = ServerVirus.create_unit()
		virus.stats.max_hp = 650000.0; virus.stats.hp = virus.stats.max_hp; virus.stats.atk = 4100.0
		virus.set_meta("server_virus_firewall", 5)
		virus.slot_index = 0
		bm.enemies.append(virus)
		var ins: CombatUnit = Insurgent.create_unit(1)
		ins.stats.max_hp = 680000.0; ins.stats.hp = ins.stats.max_hp; ins.stats.atk = 4150.0
		bm.enemies.append(ins)
		var arm: CombatUnit = VoidArmored.create_unit()
		arm.stats.max_hp = 520000.0; arm.stats.hp = arm.stats.max_hp; arm.stats.atk = 3900.0
		arm.slot_index = 2
		bm.enemies.append(arm)
		var slave: CombatUnit = AntimatterSlave.create_unit(3)
		slave.stats.max_hp = 420000.0; slave.stats.hp = slave.stats.max_hp; slave.stats.atk = 3500.0
		bm.enemies.append(slave)
		bm.log_message("⚔ Уровень 49: Гармония Памяти (Серверный Вирус [5 слоёв], Восставший, Бронированный Страж, Раб)")

	elif level_id == "level_50":
		is_tutorial = false
		bm.skill_points = 3
		bm.skill_points_changed.emit(3)
		bm.enemies.clear()
		var kyle_boss: CombatUnit = KyleRebelLeader.create_unit()
		kyle_boss.stats.max_hp = 650000.0; kyle_boss.stats.hp = kyle_boss.stats.max_hp; kyle_boss.stats.atk = 2390.0
		kyle_boss.stats.def = 1250.0
		kyle_boss.set_meta("phase_2_hp", 980000.0)
		kyle_boss.set_meta("phase_2_atk", 2500.0)
		kyle_boss.set_meta("phase_2_def", 1400.0)
		kyle_boss.slot_index = 0
		bm.enemies.append(kyle_boss)
		var ins: CombatUnit = Insurgent.create_unit(1)
		ins.stats.max_hp = 520000.0; ins.stats.hp = ins.stats.max_hp; ins.stats.atk = 2580.0
		bm.enemies.append(ins)
		var slave1: CombatUnit = AntimatterSlave.create_unit(2)
		slave1.stats.max_hp = 300000.0; slave1.stats.hp = slave1.stats.max_hp; slave1.stats.atk = 2390.0
		bm.enemies.append(slave1)
		var slave2: CombatUnit = AntimatterSlave.create_unit(3)
		slave2.stats.max_hp = 300000.0; slave2.stats.hp = slave2.stats.max_hp; slave2.stats.atk = 2390.0
		bm.enemies.append(slave2)
		bm.log_message("⚔ Уровень 50 (ФИНАЛ КАМПАНИИ): Кайл • Лидер Восстания (2 Фазы, Сверхпрорыв Памяти, Завеса)")

	elif level_id == "level_51":
		is_tutorial = false
		bm.skill_points = 3
		bm.skill_points_changed.emit(3)
		bm.enemies.clear()
		var mg1: CombatUnit = PhantomMnemoglyph.create_unit(0)
		mg1.stats.max_hp = 700000.0; mg1.stats.hp = mg1.stats.max_hp; mg1.stats.atk = 2620.0; mg1.stats.def = 1100.0
		bm.enemies.append(mg1)
		var mg2: CombatUnit = PhantomMnemoglyph.create_unit(1)
		mg2.stats.max_hp = 700000.0; mg2.stats.hp = mg2.stats.max_hp; mg2.stats.atk = 2620.0; mg2.stats.def = 1100.0
		bm.enemies.append(mg2)
		var sl1: CombatUnit = AntimatterSlave.create_unit(2)
		sl1.stats.max_hp = 700000.0; sl1.stats.hp = sl1.stats.max_hp; sl1.stats.atk = 2540.0
		bm.enemies.append(sl1)
		var sl2: CombatUnit = AntimatterSlave.create_unit(3)
		sl2.stats.max_hp = 700000.0; sl2.stats.hp = sl2.stats.max_hp; sl2.stats.atk = 2540.0
		bm.enemies.append(sl2)
		bm.log_message("⚔ Уровень 51: Пробуждение Мнемоглифов (2x Бегун-Мутант, 2x Раб Антиматерии)")

	elif level_id == "level_52":
		is_tutorial = false
		bm.skill_points = 3
		bm.skill_points_changed.emit(3)
		bm.enemies.clear()
		var ed: CombatUnit = EchoDevourer.create_unit(0)
		ed.stats.max_hp = 1400000.0; ed.stats.hp = ed.stats.max_hp; ed.stats.atk = 2690.0; ed.stats.def = 1200.0
		bm.enemies.append(ed)
		var mg1: CombatUnit = PhantomMnemoglyph.create_unit(1)
		mg1.stats.max_hp = 750000.0; mg1.stats.hp = mg1.stats.max_hp; mg1.stats.atk = 2640.0; mg1.stats.def = 1120.0
		bm.enemies.append(mg1)
		var mg2: CombatUnit = PhantomMnemoglyph.create_unit(2)
		mg2.stats.max_hp = 750000.0; mg2.stats.hp = mg2.stats.max_hp; mg2.stats.atk = 2640.0; mg2.stats.def = 1120.0
		bm.enemies.append(mg2)
		bm.log_message("⚔ Уровень 52: Иссушение ∆∑‡Í (∆∑‡Í, 2x Бегун-Мутант)")

	elif level_id == "level_53":
		is_tutorial = false
		bm.skill_points = 3
		bm.skill_points_changed.emit(3)
		bm.enemies.clear()
		var ckw: CombatUnit = CryptKeeperWraith.create_unit(0)
		ckw.stats.max_hp = 1300000.0; ckw.stats.hp = ckw.stats.max_hp; ckw.stats.atk = 2730.0; ckw.stats.def = 1250.0
		bm.enemies.append(ckw)
		var ins: CombatUnit = Insurgent.create_unit(1)
		ins.stats.max_hp = 1000000.0; ins.stats.hp = ins.stats.max_hp; ins.stats.atk = 2690.0; ins.stats.def = 1150.0
		bm.enemies.append(ins)
		var mg: CombatUnit = PhantomMnemoglyph.create_unit(2)
		mg.stats.max_hp = 750000.0; mg.stats.hp = mg.stats.max_hp; mg.stats.atk = 2650.0; mg.stats.def = 1120.0
		bm.enemies.append(mg)
		bm.log_message("⚔ Уровень 53: Хранитель Изнанки (Мнемоглиф Изнанки, Восставший, Бегун-Мутант)")

	elif level_id == "level_54":
		is_tutorial = false
		bm.skill_points = 3
		bm.skill_points_changed.emit(3)
		bm.enemies.clear()
		var ed: CombatUnit = EchoDevourer.create_unit(0)
		ed.stats.max_hp = 1250000.0; ed.stats.hp = ed.stats.max_hp; ed.stats.atk = 2770.0; ed.stats.def = 1220.0
		bm.enemies.append(ed)
		var ckw: CombatUnit = CryptKeeperWraith.create_unit(1)
		ckw.stats.max_hp = 1250000.0; ckw.stats.hp = ckw.stats.max_hp; ckw.stats.atk = 2770.0; ckw.stats.def = 1250.0
		bm.enemies.append(ckw)
		var mg: CombatUnit = PhantomMnemoglyph.create_unit(2)
		mg.stats.max_hp = 700000.0; mg.stats.hp = mg.stats.max_hp; mg.stats.atk = 2670.0; mg.stats.def = 1140.0
		bm.enemies.append(mg)
		bm.log_message("⚔ Уровень 54: Призрачный Дуэт (∆∑‡Í, Мнемоглиф Изнанки, Бегун-Мутант)")

	elif level_id == "level_55":
		is_tutorial = false
		bm.skill_points = 3
		bm.skill_points_changed.emit(3)
		bm.enemies.clear()
		var boss: CombatUnit = ChronomasterBoss.create_unit(0)
		boss.stats.max_hp = 1050000.0; boss.stats.hp = boss.stats.max_hp; boss.stats.atk = 2150.0; boss.stats.def = 1300.0
		boss.set_meta("phase", 1)
		boss.set_meta("max_phases", 1)
		bm.enemies.append(boss)
		var mg1: CombatUnit = PhantomMnemoglyph.create_unit(1)
		mg1.stats.max_hp = 520000.0; mg1.stats.hp = mg1.stats.max_hp; mg1.stats.atk = 2050.0; mg1.stats.def = 1150.0
		bm.enemies.append(mg1)
		var mg2: CombatUnit = PhantomMnemoglyph.create_unit(2)
		mg2.stats.max_hp = 520000.0; mg2.stats.hp = mg2.stats.max_hp; mg2.stats.atk = 2050.0; mg2.stats.def = 1150.0
		bm.enemies.append(mg2)
		bm.log_message("⚔ Уровень 55: Искушение Наамы (Наама [Мини-босс, 1 фаза], 2x Бегун-Мутант)")

	elif level_id == "level_56":
		is_tutorial = false
		bm.skill_points = 3
		bm.skill_points_changed.emit(3)
		bm.enemies.clear()
		var ed1: CombatUnit = EchoDevourer.create_unit(0)
		ed1.stats.max_hp = 1050000.0; ed1.stats.hp = ed1.stats.max_hp; ed1.stats.atk = 2810.0; ed1.stats.def = 1220.0
		bm.enemies.append(ed1)
		var ed2: CombatUnit = EchoDevourer.create_unit(1)
		ed2.stats.max_hp = 1050000.0; ed2.stats.hp = ed2.stats.max_hp; ed2.stats.atk = 2810.0; ed2.stats.def = 1220.0
		bm.enemies.append(ed2)
		var mg1: CombatUnit = PhantomMnemoglyph.create_unit(2)
		mg1.stats.max_hp = 750000.0; mg1.stats.hp = mg1.stats.max_hp; mg1.stats.atk = 2710.0; mg1.stats.def = 1150.0
		bm.enemies.append(mg1)
		var mg2: CombatUnit = PhantomMnemoglyph.create_unit(3)
		mg2.stats.max_hp = 750000.0; mg2.stats.hp = mg2.stats.max_hp; mg2.stats.atk = 2710.0; mg2.stats.def = 1150.0
		bm.enemies.append(mg2)
		bm.log_message("⚔ Уровень 56: Шквал Отражений (2x ∆∑‡Í, 2x Бегун-Мутант)")

	elif level_id == "level_57":
		is_tutorial = false
		bm.skill_points = 3
		bm.skill_points_changed.emit(3)
		bm.enemies.clear()
		var ckw1: CombatUnit = CryptKeeperWraith.create_unit(0)
		ckw1.stats.max_hp = 1300000.0; ckw1.stats.hp = ckw1.stats.max_hp; ckw1.stats.atk = 2840.0; ckw1.stats.def = 1280.0
		bm.enemies.append(ckw1)
		var ckw2: CombatUnit = CryptKeeperWraith.create_unit(1)
		ckw2.stats.max_hp = 1300000.0; ckw2.stats.hp = ckw2.stats.max_hp; ckw2.stats.atk = 2840.0; ckw2.stats.def = 1280.0
		bm.enemies.append(ckw2)
		var ins: CombatUnit = Insurgent.create_unit(2)
		ins.stats.max_hp = 1200000.0; ins.stats.hp = ins.stats.max_hp; ins.stats.atk = 2810.0; ins.stats.def = 1200.0
		bm.enemies.append(ins)
		bm.log_message("⚔ Уровень 57: Склеп Изнанки (2x Мнемоглиф Изнанки, Восставший)")

	elif level_id == "level_58":
		is_tutorial = false
		bm.skill_points = 3
		bm.skill_points_changed.emit(3)
		bm.enemies.clear()
		var velz_boss: CombatUnit = VelzebulBoss.create_unit()
		velz_boss.stats.max_hp = 850000.0; velz_boss.stats.hp = velz_boss.stats.max_hp; velz_boss.stats.atk = 2770.0
		velz_boss.stats.def = 1300.0
		velz_boss.set_meta("phase_2_hp", 1250000.0)
		velz_boss.set_meta("phase_2_atk", 3000.0)
		velz_boss.set_meta("phase_2_def", 1450.0)
		velz_boss.slot_index = 0
		bm.enemies.append(velz_boss)
		var ckw: CombatUnit = CryptKeeperWraith.create_unit(1)
		ckw.stats.max_hp = 1100000.0; ckw.stats.hp = ckw.stats.max_hp; ckw.stats.atk = 2840.0; ckw.stats.def = 1260.0
		bm.enemies.append(ckw)
		var mg: CombatUnit = PhantomMnemoglyph.create_unit(2)
		mg.stats.max_hp = 850000.0; mg.stats.hp = mg.stats.max_hp; mg.stats.atk = 2730.0; mg.stats.def = 1180.0
		bm.enemies.append(mg)
		bm.log_message("⚔ Уровень 58 (БОСС): Вельзевул • Владычица Мух (2 Фазы, Панцирь антиматерии, Рой мух), Мнемоглиф Изнанки, Бегун-Мутант")

	elif level_id == "level_59":
		is_tutorial = false
		bm.skill_points = 3
		bm.skill_points_changed.emit(3)
		bm.enemies.clear()
		var ed: CombatUnit = EchoDevourer.create_unit(0)
		ed.stats.max_hp = 1200000.0; ed.stats.hp = ed.stats.max_hp; ed.stats.atk = 2880.0; ed.stats.def = 1280.0
		bm.enemies.append(ed)
		var ckw: CombatUnit = CryptKeeperWraith.create_unit(1)
		ckw.stats.max_hp = 1300000.0; ckw.stats.hp = ckw.stats.max_hp; ckw.stats.atk = 2900.0; ckw.stats.def = 1300.0
		bm.enemies.append(ckw)
		var mg1: CombatUnit = PhantomMnemoglyph.create_unit(2)
		mg1.stats.max_hp = 900000.0; mg1.stats.hp = mg1.stats.max_hp; mg1.stats.atk = 2770.0; mg1.stats.def = 1200.0
		bm.enemies.append(mg1)
		var mg2: CombatUnit = PhantomMnemoglyph.create_unit(3)
		mg2.stats.max_hp = 900000.0; mg2.stats.hp = mg2.stats.max_hp; mg2.stats.atk = 2770.0; mg2.stats.def = 1200.0
		bm.enemies.append(mg2)
		bm.log_message("⚔ Уровень 59: Авангард Забвения (∆∑‡Í, Мнемоглиф Изнанки, 2x Бегун-Мутант)")

	elif level_id == "level_60":
		is_tutorial = false
		bm.skill_points = 3
		bm.skill_points_changed.emit(3)
		bm.enemies.clear()
		var chronos: CombatUnit = ChronomasterBoss.create_unit(0)
		chronos.stats.max_hp = 780000.0; chronos.stats.hp = chronos.stats.max_hp; chronos.stats.atk = 2150.0
		chronos.stats.def = 1350.0
		chronos.set_meta("phase_2_hp", 1200000.0)
		chronos.set_meta("phase_2_atk", 2350.0)
		chronos.set_meta("phase_2_def", 1500.0)
		bm.enemies.append(chronos)
		var ed: CombatUnit = EchoDevourer.create_unit(1)
		ed.stats.max_hp = 640000.0; ed.stats.hp = ed.stats.max_hp; ed.stats.atk = 2150.0; ed.stats.def = 1300.0
		bm.enemies.append(ed)
		var ckw: CombatUnit = CryptKeeperWraith.create_unit(2)
		ckw.stats.max_hp = 640000.0; ckw.stats.hp = ckw.stats.max_hp; ckw.stats.atk = 2150.0; ckw.stats.def = 1300.0
		bm.enemies.append(ckw)
		bm.log_message("⚔ Уровень 60 (ФИНАЛ СЕЗОНА): Наама • Воплощение похоти (2 Фазы, ∆∑‡Í, Мнемоглиф Изнанки)")

	elif level_id == "level_61":
		is_tutorial = false
		bm.skill_points = 3
		bm.skill_points_changed.emit(3)
		bm.enemies.clear()
		var b1: CombatUnit = BlotEnemy.create_unit(0)
		b1.stats.max_hp = 610000.0; b1.stats.hp = b1.stats.max_hp; b1.stats.atk = 2600.0; b1.stats.def = 1230.0
		bm.enemies.append(b1)
		var h1: CombatUnit = HaetteTownBandit.create_unit(1)
		h1.stats.max_hp = 1450000.0; h1.stats.hp = h1.stats.max_hp; h1.stats.atk = 2880.0; h1.stats.def = 1320.0
		bm.enemies.append(h1)
		var m1: CombatUnit = DistortedMoleEnemy.create_unit(2)
		m1.stats.max_hp = 620000.0; m1.stats.hp = m1.stats.max_hp; m1.stats.atk = 2620.0; m1.stats.def = 1240.0
		bm.enemies.append(m1)
		bm.log_message("⚔ Уровень 61: Чернильный разлом (Клякса, Разбойник Хаэтте-таун, Искажённый крот)")

	elif level_id == "level_62":
		is_tutorial = false
		bm.skill_points = 3
		bm.skill_points_changed.emit(3)
		bm.enemies.clear()
		var m1: CombatUnit = DistortedMoleEnemy.create_unit(0)
		m1.stats.max_hp = 640000.0; m1.stats.hp = m1.stats.max_hp; m1.stats.atk = 2650.0; m1.stats.def = 1250.0
		bm.enemies.append(m1)
		var h1: CombatUnit = HaetteTownBandit.create_unit(1)
		h1.stats.max_hp = 1490000.0; h1.stats.hp = h1.stats.max_hp; h1.stats.atk = 2910.0; h1.stats.def = 1340.0
		bm.enemies.append(h1)
		var m2: CombatUnit = DistortedMoleEnemy.create_unit(2)
		m2.stats.max_hp = 640000.0; m2.stats.hp = m2.stats.max_hp; m2.stats.atk = 2650.0; m2.stats.def = 1250.0
		bm.enemies.append(m2)
		bm.log_message("⚔ Уровень 62: Подземный сбой (2x Искажённый крот, Разбойник Хаэтте-таун)")

	elif level_id == "level_63":
		is_tutorial = false
		bm.skill_points = 3
		bm.skill_points_changed.emit(3)
		bm.enemies.clear()
		var b1: CombatUnit = BlotEnemy.create_unit(0)
		b1.stats.max_hp = 660000.0; b1.stats.hp = b1.stats.max_hp; b1.stats.atk = 2680.0; b1.stats.def = 1260.0
		bm.enemies.append(b1)
		var h1: CombatUnit = HaetteTownBandit.create_unit(1)
		h1.stats.max_hp = 1520000.0; h1.stats.hp = h1.stats.max_hp; h1.stats.atk = 2940.0; h1.stats.def = 1350.0
		bm.enemies.append(h1)
		var h2: CombatUnit = HaetteTownBandit.create_unit(2)
		h2.stats.max_hp = 1520000.0; h2.stats.hp = h2.stats.max_hp; h2.stats.atk = 2940.0; h2.stats.def = 1350.0
		bm.enemies.append(h2)
		var b2: CombatUnit = BlotEnemy.create_unit(3)
		b2.stats.max_hp = 660000.0; b2.stats.hp = b2.stats.max_hp; b2.stats.atk = 2680.0; b2.stats.def = 1260.0
		bm.enemies.append(b2)
		bm.log_message("⚔ Уровень 63: Переулки Хаэтте-тауна (2x Клякса, 2x Разбойник Хаэтте-таун)")

	elif level_id == "level_64":
		is_tutorial = false
		bm.skill_points = 3
		bm.skill_points_changed.emit(3)
		bm.enemies.clear()
		var mg: CombatUnit = PhantomMnemoglyph.create_unit(0)
		mg.stats.max_hp = 680000.0; mg.stats.hp = mg.stats.max_hp; mg.stats.atk = 2710.0; mg.stats.def = 1280.0
		bm.enemies.append(mg)
		var ed: CombatUnit = EchoDevourer.create_unit(1)
		ed.stats.max_hp = 1550000.0; ed.stats.hp = ed.stats.max_hp; ed.stats.atk = 2990.0; ed.stats.def = 1360.0
		bm.enemies.append(ed)
		var ins: CombatUnit = Insurgent.create_unit(2)
		ins.stats.max_hp = 1470000.0; ins.stats.hp = ins.stats.max_hp; ins.stats.atk = 2930.0; ins.stats.def = 1340.0
		bm.enemies.append(ins)
		bm.log_message("⚔ Уровень 64: Контратака авангарда (Бегун-Мутант, ∆∑‡Í, Восставший)")

	elif level_id == "level_65":
		is_tutorial = false
		bm.skill_points = 3
		bm.skill_points_changed.emit(3)
		bm.enemies.clear()
		var b1: CombatUnit = BlotEnemy.create_unit(0)
		b1.stats.max_hp = 680000.0; b1.stats.hp = b1.stats.max_hp; b1.stats.atk = 2730.0; b1.stats.def = 1290.0
		bm.enemies.append(b1)
		var kyle: CombatUnit = KyleRebelLeader.create_unit()
		kyle.slot_index = 1
		kyle.stats.max_hp = 980000.0; kyle.stats.hp = kyle.stats.max_hp; kyle.stats.atk = 2860.0; kyle.stats.def = 1380.0
		kyle.set_meta("phase_2_hp", 1320000.0)
		kyle.set_meta("phase_2_atk", 3270.0)
		kyle.set_meta("phase_2_def", 1500.0)
		kyle.set_meta("has_phase_2", true)
		bm.enemies.append(kyle)
		var m1: CombatUnit = DistortedMoleEnemy.create_unit(2)
		m1.stats.max_hp = 680000.0; m1.stats.hp = m1.stats.max_hp; m1.stats.atk = 2730.0; m1.stats.def = 1290.0
		bm.enemies.append(m1)
		bm.log_message("⚔ Уровень 65 (БОСС): Возвращение Тирана (Клякса, Кайл • Лидер Восстания [2 Фазы], Искажённый крот)")

	elif level_id == "level_66":
		is_tutorial = false
		bm.skill_points = 3
		bm.skill_points_changed.emit(3)
		bm.enemies.clear()
		var m1: CombatUnit = DistortedMoleEnemy.create_unit(0)
		m1.stats.max_hp = 700000.0; m1.stats.hp = m1.stats.max_hp; m1.stats.atk = 2750.0; m1.stats.def = 1290.0
		bm.enemies.append(m1)
		var h1: CombatUnit = HaetteTownBandit.create_unit(1)
		h1.stats.max_hp = 1600000.0; h1.stats.hp = h1.stats.max_hp; h1.stats.atk = 3010.0; h1.stats.def = 1380.0
		bm.enemies.append(h1)
		var ckw: CombatUnit = CryptKeeperWraith.create_unit(2)
		ckw.stats.max_hp = 1600000.0; ckw.stats.hp = ckw.stats.max_hp; ckw.stats.atk = 3010.0; ckw.stats.def = 1380.0
		bm.enemies.append(ckw)
		var b1: CombatUnit = BlotEnemy.create_unit(3)
		b1.stats.max_hp = 700000.0; b1.stats.hp = b1.stats.max_hp; b1.stats.atk = 2750.0; b1.stats.def = 1290.0
		bm.enemies.append(b1)
		bm.log_message("⚔ Уровень 66: Каскад искажений (Искажённый крот, Разбойник Хаэтте-таун, Мнемоглиф Изнанки, Клякса)")

	elif level_id == "level_67":
		is_tutorial = false
		bm.skill_points = 3
		bm.skill_points_changed.emit(3)
		bm.enemies.clear()
		var am: CombatUnit = AntimatterSlave.create_unit(0)
		am.stats.max_hp = 720000.0; am.stats.hp = am.stats.max_hp; am.stats.atk = 2780.0; am.stats.def = 1310.0
		bm.enemies.append(am)
		var ed: CombatUnit = EchoDevourer.create_unit(1)
		ed.stats.max_hp = 1630000.0; ed.stats.hp = ed.stats.max_hp; ed.stats.atk = 3040.0; ed.stats.def = 1400.0
		bm.enemies.append(ed)
		var ckw: CombatUnit = CryptKeeperWraith.create_unit(2)
		ckw.stats.max_hp = 1630000.0; ckw.stats.hp = ckw.stats.max_hp; ckw.stats.atk = 3040.0; ckw.stats.def = 1400.0
		bm.enemies.append(ckw)
		bm.log_message("⚔ Уровень 67: Пульс Антиматерии и Памяти (Раб Антиматерии, ∆∑‡Í, Мнемоглиф Изнанки)")

	elif level_id == "level_68":
		is_tutorial = false
		bm.skill_points = 3
		bm.skill_points_changed.emit(3)
		bm.enemies.clear()
		var m1: CombatUnit = DistortedMoleEnemy.create_unit(0)
		m1.stats.max_hp = 720000.0; m1.stats.hp = m1.stats.max_hp; m1.stats.atk = 2800.0; m1.stats.def = 1320.0
		bm.enemies.append(m1)
		var dist_weak: CombatUnit = DistortionBoss.create_unit(1)
		dist_weak.stats.max_hp = 960000.0; dist_weak.stats.hp = dist_weak.stats.max_hp; dist_weak.stats.atk = 2940.0; dist_weak.stats.def = 1400.0
		dist_weak.set_meta("base_hp_original", 960000.0)
		dist_weak.set_meta("base_atk_original", 2940.0)
		dist_weak.set_meta("base_def_original", 1400.0)
		dist_weak.set_meta("phase_2_hp", 1300000.0)
		dist_weak.set_meta("phase_2_atk", 3350.0)
		dist_weak.set_meta("phase_2_def", 1550.0)
		bm.enemies.append(dist_weak)
		var b1: CombatUnit = BlotEnemy.create_unit(2)
		b1.stats.max_hp = 720000.0; b1.stats.hp = b1.stats.max_hp; b1.stats.atk = 2800.0; b1.stats.def = 1320.0
		bm.enemies.append(b1)
		bm.log_message("⚔ Уровень 68 (ОСЛАБЛ. БОСС): Трещина синтеза (Искажённый крот, Искажение [2 Фазы], Клякса)")

	elif level_id == "level_69":
		is_tutorial = false
		bm.skill_points = 3
		bm.skill_points_changed.emit(3)
		bm.enemies.clear()
		var b1: CombatUnit = BlotEnemy.create_unit(0)
		b1.stats.max_hp = 730000.0; b1.stats.hp = b1.stats.max_hp; b1.stats.atk = 2820.0; b1.stats.def = 1330.0
		bm.enemies.append(b1)
		var h1: CombatUnit = HaetteTownBandit.create_unit(1)
		h1.stats.max_hp = 1680000.0; h1.stats.hp = h1.stats.max_hp; h1.stats.atk = 3090.0; h1.stats.def = 1420.0
		bm.enemies.append(h1)
		var h2: CombatUnit = HaetteTownBandit.create_unit(2)
		h2.stats.max_hp = 1680000.0; h2.stats.hp = h2.stats.max_hp; h2.stats.atk = 3090.0; h2.stats.def = 1420.0
		bm.enemies.append(h2)
		var m1: CombatUnit = DistortedMoleEnemy.create_unit(3)
		m1.stats.max_hp = 730000.0; m1.stats.hp = m1.stats.max_hp; m1.stats.atk = 2820.0; m1.stats.def = 1330.0
		bm.enemies.append(m1)
		bm.log_message("⚔ Уровень 69: Гвардия Хаэтте-тауна (Клякса, 2x Разбойник Хаэтте-таун, Искажённый крот)")

	elif level_id == "level_70":
		is_tutorial = false
		bm.skill_points = 3
		bm.skill_points_changed.emit(3)
		bm.enemies.clear()
		var h1: CombatUnit = HaetteTownBandit.create_unit(0)
		h1.stats.max_hp = 1180000.0; h1.stats.hp = h1.stats.max_hp; h1.stats.atk = 3030.0; h1.stats.def = 1400.0
		bm.enemies.append(h1)
		var dist_full: CombatUnit = DistortionBoss.create_unit(1)
		dist_full.stats.max_hp = 1120000.0; dist_full.stats.hp = dist_full.stats.max_hp; dist_full.stats.atk = 3150.0; dist_full.stats.def = 1520.0
		dist_full.set_meta("base_hp_original", 1120000.0)
		dist_full.set_meta("base_atk_original", 3150.0)
		dist_full.set_meta("base_def_original", 1520.0)
		dist_full.set_meta("phase_2_hp", 1550000.0)
		dist_full.set_meta("phase_2_atk", 3600.0)
		dist_full.set_meta("phase_2_def", 1700.0)
		bm.enemies.append(dist_full)
		var b1: CombatUnit = BlotEnemy.create_unit(2)
		b1.stats.max_hp = 650000.0; b1.stats.hp = b1.stats.max_hp; b1.stats.atk = 2860.0; b1.stats.def = 1350.0
		bm.enemies.append(b1)
		bm.log_message("⚔ Уровень 70 (ФИНАЛ ГЛАВЫ): Абсолютное Искажение (Разбойник Хаэтте-таун, Искажение [2 Фазы], Клякса)")

	elif level_id == "level_71":
		is_tutorial = false
		bm.skill_points = 3
		bm.skill_points_changed.emit(3)
		bm.enemies.clear()
		var lt1: CombatUnit = LightThiefEnemy.create_unit(0)
		lt1.stats.max_hp = 740000.0; lt1.stats.hp = lt1.stats.max_hp; lt1.stats.atk = 2800.0; lt1.stats.def = 1320.0
		bm.enemies.append(lt1)
		var tut1: CombatUnit = TutorialEliteEnemy.create_unit(1)
		tut1.stats.max_hp = 1700000.0; tut1.stats.hp = tut1.stats.max_hp; tut1.stats.atk = 3090.0; tut1.stats.def = 1420.0
		bm.enemies.append(tut1)
		var em1: CombatUnit = EmpyreanMannequinEnemy.create_unit(2)
		em1.stats.max_hp = 740000.0; em1.stats.hp = em1.stats.max_hp; em1.stats.atk = 2780.0; em1.stats.def = 1340.0
		bm.enemies.append(em1)
		bm.log_message("⚔ Уровень 71: Эхо сияния (Похититель света, Т.У.Т.О.Р.И.А.Л., Робо-манекен Эмпирейцев)")

	elif level_id == "level_72":
		is_tutorial = false
		bm.skill_points = 3
		bm.skill_points_changed.emit(3)
		bm.enemies.clear()
		var em1: CombatUnit = EmpyreanMannequinEnemy.create_unit(0)
		em1.stats.max_hp = 750000.0; em1.stats.hp = em1.stats.max_hp; em1.stats.atk = 2820.0; em1.stats.def = 1350.0
		bm.enemies.append(em1)
		var ins1: CombatUnit = Insurgent.create_unit(1)
		ins1.stats.max_hp = 1740000.0; ins1.stats.hp = ins1.stats.max_hp; ins1.stats.atk = 3120.0; ins1.stats.def = 1430.0
		bm.enemies.append(ins1)
		var am1: CombatUnit = AntimatterSlave.create_unit(2)
		am1.stats.max_hp = 750000.0; am1.stats.hp = am1.stats.max_hp; am1.stats.atk = 2820.0; am1.stats.def = 1340.0
		bm.enemies.append(am1)
		bm.log_message("⚔ Уровень 72: Раскол протокола (Робо-манекен Эмпирейцев, Восставший, Раб Антиматерии)")

	elif level_id == "level_73":
		is_tutorial = false
		bm.skill_points = 3
		bm.skill_points_changed.emit(3)
		bm.enemies.clear()
		var lt1: CombatUnit = LightThiefEnemy.create_unit(0)
		lt1.stats.max_hp = 760000.0; lt1.stats.hp = lt1.stats.max_hp; lt1.stats.atk = 2850.0; lt1.stats.def = 1350.0
		bm.enemies.append(lt1)
		var tut1: CombatUnit = TutorialEliteEnemy.create_unit(1)
		tut1.stats.max_hp = 1780000.0; tut1.stats.hp = tut1.stats.max_hp; tut1.stats.atk = 3150.0; tut1.stats.def = 1450.0
		bm.enemies.append(tut1)
		var ckw: CombatUnit = CryptKeeperWraith.create_unit(2)
		ckw.stats.max_hp = 1780000.0; ckw.stats.hp = ckw.stats.max_hp; ckw.stats.atk = 3150.0; ckw.stats.def = 1450.0
		bm.enemies.append(ckw)
		var em1: CombatUnit = EmpyreanMannequinEnemy.create_unit(3)
		em1.stats.max_hp = 760000.0; em1.stats.hp = em1.stats.max_hp; em1.stats.atk = 2850.0; em1.stats.def = 1360.0
		bm.enemies.append(em1)
		bm.log_message("⚔ Уровень 73: Небесный резонанс (Похититель света, Т.У.Т.О.Р.И.А.Л., Мнемоглиф Изнанки, Робо-манекен Эмпирейцев)")

	elif level_id == "level_74":
		is_tutorial = false
		bm.skill_points = 3
		bm.skill_points_changed.emit(3)
		bm.enemies.clear()
		var inf1: CombatUnit = Infected.create_unit()
		inf1.slot_index = 0
		inf1.stats.max_hp = 770000.0; inf1.stats.hp = inf1.stats.max_hp; inf1.stats.atk = 2860.0; inf1.stats.def = 1360.0
		bm.enemies.append(inf1)
		var sv1: CombatUnit = ServerVirus.create_unit()
		sv1.slot_index = 1
		sv1.stats.max_hp = 1800000.0; sv1.stats.hp = sv1.stats.max_hp; sv1.stats.atk = 3190.0; sv1.stats.def = 1460.0
		bm.enemies.append(sv1)
		var oh1: CombatUnit = OrtofetaminHorror.create_unit()
		oh1.slot_index = 2
		oh1.stats.max_hp = 1800000.0; oh1.stats.hp = oh1.stats.max_hp; oh1.stats.atk = 3190.0; oh1.stats.def = 1460.0
		bm.enemies.append(oh1)
		var inf2: CombatUnit = Infected.create_unit()
		inf2.slot_index = 3
		inf2.stats.max_hp = 770000.0; inf2.stats.hp = inf2.stats.max_hp; inf2.stats.atk = 2860.0; inf2.stats.def = 1360.0
		bm.enemies.append(inf2)
		bm.log_message("⚔ Уровень 74: Корневой доступ (2x Заражённый, Серверный вирус, Ортофетаминовый ужас)")

	elif level_id == "level_75":
		is_tutorial = false
		bm.skill_points = 3
		bm.skill_points_changed.emit(3)
		bm.enemies.clear()
		var lt1: CombatUnit = LightThiefEnemy.create_unit(0)
		lt1.stats.max_hp = 780000.0; lt1.stats.hp = lt1.stats.max_hp; lt1.stats.atk = 2880.0; lt1.stats.def = 1370.0
		bm.enemies.append(lt1)
		var velz_boss: CombatUnit = VelzebulBoss.create_unit()
		velz_boss.slot_index = 1
		velz_boss.stats.max_hp = 920000.0; velz_boss.stats.hp = velz_boss.stats.max_hp; velz_boss.stats.atk = 3070.0; velz_boss.stats.def = 1460.0
		velz_boss.set_meta("base_hp_original", 920000.0)
		velz_boss.set_meta("base_atk_original", 3070.0)
		velz_boss.set_meta("base_def_original", 1460.0)
		velz_boss.set_meta("max_phases", 2)
		velz_boss.set_meta("phase_2_hp", 1280000.0)
		velz_boss.set_meta("phase_2_atk", 3480.0)
		velz_boss.set_meta("phase_2_def", 1600.0)
		bm.enemies.append(velz_boss)
		var em1: CombatUnit = EmpyreanMannequinEnemy.create_unit(2)
		em1.stats.max_hp = 780000.0; em1.stats.hp = em1.stats.max_hp; em1.stats.atk = 2880.0; em1.stats.def = 1370.0
		bm.enemies.append(em1)
		bm.log_message("⚔ Уровень 75 (БОСС): Чревоугодие затмения (Похититель света, Вельзевул • Воплощение Чревоугодия [2 Фазы], Робо-манекен Эмпирейцев)")

	elif level_id == "level_76":
		is_tutorial = false
		bm.skill_points = 3
		bm.skill_points_changed.emit(3)
		bm.enemies.clear()
		var pm1: CombatUnit = PhantomMnemoglyph.create_unit(0)
		pm1.stats.max_hp = 790000.0; pm1.stats.hp = pm1.stats.max_hp; pm1.stats.atk = 2900.0; pm1.stats.def = 1380.0
		bm.enemies.append(pm1)
		var tut1: CombatUnit = TutorialEliteEnemy.create_unit(1)
		tut1.stats.max_hp = 1840000.0; tut1.stats.hp = tut1.stats.max_hp; tut1.stats.atk = 3220.0; tut1.stats.def = 1480.0
		bm.enemies.append(tut1)
		var ed1: CombatUnit = EchoDevourer.create_unit(2)
		ed1.stats.max_hp = 1840000.0; ed1.stats.hp = ed1.stats.max_hp; ed1.stats.atk = 3220.0; ed1.stats.def = 1480.0
		bm.enemies.append(ed1)
		var lt1: CombatUnit = LightThiefEnemy.create_unit(3)
		lt1.stats.max_hp = 790000.0; lt1.stats.hp = lt1.stats.max_hp; lt1.stats.atk = 2900.0; lt1.stats.def = 1380.0
		bm.enemies.append(lt1)
		bm.log_message("⚔ Уровень 76: Ускоренный экзамен (Бегун-Мутант, Т.У.Т.О.Р.И.А.Л., ∆∑‡Í, Похититель света)")

	elif level_id == "level_77":
		is_tutorial = false
		bm.skill_points = 3
		bm.skill_points_changed.emit(3)
		bm.enemies.clear()
		var em1: CombatUnit = EmpyreanMannequinEnemy.create_unit(0)
		em1.stats.max_hp = 800000.0; em1.stats.hp = em1.stats.max_hp; em1.stats.atk = 2930.0; em1.stats.def = 1390.0
		bm.enemies.append(em1)
		var tut1: CombatUnit = TutorialEliteEnemy.create_unit(1)
		tut1.stats.max_hp = 1880000.0; tut1.stats.hp = tut1.stats.max_hp; tut1.stats.atk = 3260.0; tut1.stats.def = 1500.0
		bm.enemies.append(tut1)
		var h1: CombatUnit = HaetteTownBandit.create_unit(2)
		h1.stats.max_hp = 1860000.0; h1.stats.hp = h1.stats.max_hp; h1.stats.atk = 3240.0; h1.stats.def = 1490.0
		bm.enemies.append(h1)
		var pm1: CombatUnit = PhantomMnemoglyph.create_unit(3)
		pm1.stats.max_hp = 800000.0; pm1.stats.hp = pm1.stats.max_hp; pm1.stats.atk = 2930.0; pm1.stats.def = 1390.0
		bm.enemies.append(pm1)
		bm.log_message("⚔ Уровень 77: Звёздный щит (Робо-манекен Эмпирейцев, Т.У.Т.О.Р.И.А.Л., Разбойник Хаэтте-таун, Бегун-Мутант)")

	elif level_id == "level_78":
		is_tutorial = false
		bm.skill_points = 3
		bm.skill_points_changed.emit(3)
		bm.enemies.clear()
		var lt1: CombatUnit = LightThiefEnemy.create_unit(0)
		lt1.stats.max_hp = 540000.0; lt1.stats.hp = lt1.stats.max_hp; lt1.stats.atk = 2400.0; lt1.stats.def = 1390.0
		bm.enemies.append(lt1)
		var shoji_boss: CombatUnit = ShojiVz.create_unit()
		shoji_boss.slot_index = 1
		shoji_boss.stats.max_hp = 980000.0; shoji_boss.stats.hp = shoji_boss.stats.max_hp; shoji_boss.stats.atk = 2500.0; shoji_boss.stats.def = 1420.0
		shoji_boss.set_meta("base_hp_original", 980000.0)
		shoji_boss.set_meta("base_atk_original", 2500.0)
		shoji_boss.set_meta("base_def_original", 1420.0)
		shoji_boss.set_meta("phase_2_hp", 1380000.0)
		shoji_boss.set_meta("phase_2_atk", 2700.0)
		bm.enemies.append(shoji_boss)
		var em1: CombatUnit = EmpyreanMannequinEnemy.create_unit(2)
		em1.stats.max_hp = 540000.0; em1.stats.hp = em1.stats.max_hp; em1.stats.atk = 2400.0; em1.stats.def = 1390.0
		bm.enemies.append(em1)
		bm.log_message("⚔ Уровень 78 (БОСС): Порог зависти (Похититель света, Сёдзи: Воплощение Зависти [2 Фазы], Робо-манекен Эмпирейцев)")

	elif level_id == "level_79":
		is_tutorial = false
		bm.skill_points = 3
		bm.skill_points_changed.emit(3)
		bm.enemies.clear()
		var lt1: CombatUnit = LightThiefEnemy.create_unit(0)
		lt1.stats.max_hp = 650000.0; lt1.stats.hp = lt1.stats.max_hp; lt1.stats.atk = 2720.0; lt1.stats.def = 1410.0
		bm.enemies.append(lt1)
		var tut1: CombatUnit = TutorialEliteEnemy.create_unit(1)
		tut1.stats.max_hp = 1420000.0; tut1.stats.hp = tut1.stats.max_hp; tut1.stats.atk = 2980.0; tut1.stats.def = 1520.0
		bm.enemies.append(tut1)
		var tut2: CombatUnit = TutorialEliteEnemy.create_unit(2)
		tut2.stats.max_hp = 1420000.0; tut2.stats.hp = tut2.stats.max_hp; tut2.stats.atk = 2980.0; tut2.stats.def = 1520.0
		bm.enemies.append(tut2)
		var em1: CombatUnit = EmpyreanMannequinEnemy.create_unit(3)
		em1.stats.max_hp = 650000.0; em1.stats.hp = em1.stats.max_hp; em1.stats.atk = 2720.0; em1.stats.def = 1410.0
		bm.enemies.append(em1)
		bm.log_message("⚔ Уровень 79: Высшая аттестация (Похититель света, 2x Т.У.Т.О.Р.И.А.Л., Робо-манекен Эмпирейцев)")

	elif level_id == "level_80":
		is_tutorial = false
		bm.skill_points = 3
		bm.skill_points_changed.emit(3)
		bm.enemies.clear()
		var tut1: CombatUnit = TutorialEliteEnemy.create_unit(0)
		tut1.stats.max_hp = 1060000.0; tut1.stats.hp = tut1.stats.max_hp; tut1.stats.atk = 2350.0; tut1.stats.def = 1480.0
		bm.enemies.append(tut1)
		var beel_full: CombatUnit = BeelzebubDevourerBoss.create_unit(1)
		beel_full.slot_index = 1
		beel_full.stats.max_hp = 840000.0; beel_full.stats.hp = beel_full.stats.max_hp; beel_full.stats.atk = 2200.0; beel_full.stats.def = 1520.0
		beel_full.set_meta("base_hp_original", 840000.0)
		beel_full.set_meta("base_atk_original", 2200.0)
		beel_full.set_meta("base_def_original", 1520.0)
		beel_full.set_meta("phase_2_hp", 840000.0)
		beel_full.set_meta("phase_2_atk", 2350.0)
		beel_full.set_meta("phase_2_def", 1600.0)
		beel_full.set_meta("phase_3_hp", 1680000.0)
		beel_full.set_meta("phase_3_atk", 2500.0)
		beel_full.set_meta("phase_3_def", 1720.0)
		bm.enemies.append(beel_full)
		var lt1: CombatUnit = LightThiefEnemy.create_unit(2)
		lt1.stats.max_hp = 640000.0; lt1.stats.hp = lt1.stats.max_hp; lt1.stats.atk = 2300.0; lt1.stats.def = 1420.0
		bm.enemies.append(lt1)
		bm.log_message("⚔ Уровень 80 (ФИНАЛ ГЛАВЫ): Пир Вечности (Т.У.Т.О.Р.И.А.Л., Вельзевул • Пожиратель Света [3 Фазы], Похититель света)")

	elif level_id == "level_81":
		is_tutorial = false
		bm.skill_points = 3
		bm.skill_points_changed.emit(3)
		bm.enemies.clear()
		var w1: CombatUnit = WrongSurvivor.create_unit(0)
		w1.stats.max_hp = 520000.0; w1.stats.hp = w1.stats.max_hp; w1.stats.atk = 2450.0; w1.stats.def = 1380.0
		bm.enemies.append(w1)
		var cld1: CombatUnit = CorruptedLightDevourer.create_unit(1)
		cld1.stats.max_hp = 1450000.0; cld1.stats.hp = cld1.stats.max_hp; cld1.stats.atk = 2780.0; cld1.stats.def = 1460.0
		bm.enemies.append(cld1)
		var w2: CombatUnit = WrongSurvivor.create_unit(2)
		w2.stats.max_hp = 520000.0; w2.stats.hp = w2.stats.max_hp; w2.stats.atk = 2450.0; w2.stats.def = 1380.0
		bm.enemies.append(w2)
		bm.log_message("⚔ Уровень 81: Импульс пробития (Неправильный, Ԥ0җӥ₽а̄ҭєӆb С̄вӗҭӑ¿, Неправильный)")

	elif level_id == "level_82":
		is_tutorial = false
		bm.skill_points = 3
		bm.skill_points_changed.emit(3)
		bm.enemies.clear()
		var b1: CombatUnit = BlotEnemy.create_unit(0)
		b1.stats.max_hp = 540000.0; b1.stats.hp = b1.stats.max_hp; b1.stats.atk = 2480.0; b1.stats.def = 1390.0
		bm.enemies.append(b1)
		var h1: CombatUnit = HaetteTownBandit.create_unit(1)
		h1.stats.max_hp = 1480000.0; h1.stats.hp = h1.stats.max_hp; h1.stats.atk = 2800.0; h1.stats.def = 1470.0
		bm.enemies.append(h1)
		var cld1: CombatUnit = CorruptedLightDevourer.create_unit(2)
		cld1.stats.max_hp = 1480000.0; cld1.stats.hp = cld1.stats.max_hp; cld1.stats.atk = 2800.0; cld1.stats.def = 1470.0
		bm.enemies.append(cld1)
		var w1: CombatUnit = WrongSurvivor.create_unit(3)
		w1.stats.max_hp = 540000.0; w1.stats.hp = w1.stats.max_hp; w1.stats.atk = 2480.0; w1.stats.def = 1390.0
		bm.enemies.append(w1)
		bm.log_message("⚔ Уровень 82: Клеймо войны (Клякса, Разбойник Хаэтте-таун, Ԥ0җӥ₽а̄ҭєӆb С̄вӗҭӑ¿, Неправильный)")

	elif level_id == "level_83":
		is_tutorial = false
		bm.skill_points = 3
		bm.skill_points_changed.emit(3)
		bm.enemies.clear()
		var w1: CombatUnit = WrongSurvivor.create_unit(0)
		w1.stats.max_hp = 550000.0; w1.stats.hp = w1.stats.max_hp; w1.stats.atk = 2500.0; w1.stats.def = 1400.0
		bm.enemies.append(w1)
		var ins1: CombatUnit = Insurgent.create_unit(1)
		ins1.stats.max_hp = 1500000.0; ins1.stats.hp = ins1.stats.max_hp; ins1.stats.atk = 2820.0; ins1.stats.def = 1480.0
		bm.enemies.append(ins1)
		var lt1: CombatUnit = LightThiefEnemy.create_unit(2)
		lt1.stats.max_hp = 550000.0; lt1.stats.hp = lt1.stats.max_hp; lt1.stats.atk = 2500.0; lt1.stats.def = 1400.0
		bm.enemies.append(lt1)
		bm.log_message("⚔ Уровень 83: Эхо возмездия (Неправильный, Восставший, Похититель света)")

	elif level_id == "level_84":
		is_tutorial = false
		bm.skill_points = 3
		bm.skill_points_changed.emit(3)
		bm.enemies.clear()
		var w1: CombatUnit = WrongSurvivor.create_unit(0)
		w1.stats.max_hp = 560000.0; w1.stats.hp = w1.stats.max_hp; w1.stats.atk = 2520.0; w1.stats.def = 1400.0
		bm.enemies.append(w1)
		var cld1: CombatUnit = CorruptedLightDevourer.create_unit(1)
		cld1.stats.max_hp = 1540000.0; cld1.stats.hp = cld1.stats.max_hp; cld1.stats.atk = 2840.0; cld1.stats.def = 1490.0
		bm.enemies.append(cld1)
		var cw1: CombatUnit = CryptKeeperWraith.create_unit(2)
		cw1.stats.max_hp = 1520000.0; cw1.stats.hp = cw1.stats.max_hp; cw1.stats.atk = 2820.0; cw1.stats.def = 1480.0
		bm.enemies.append(cw1)
		var w2: CombatUnit = WrongSurvivor.create_unit(3)
		w2.stats.max_hp = 560000.0; w2.stats.hp = w2.stats.max_hp; w2.stats.atk = 2520.0; w2.stats.def = 1400.0
		bm.enemies.append(w2)
		bm.log_message("⚔ Уровень 84: Распад барьеров (Неправильный, Ԥ0җӥ₽а̄ҭєӆb С̄вӗҭӑ¿, Мнемоглиф Изнанки, Неправильный)")

	elif level_id == "level_85":
		is_tutorial = false
		bm.skill_points = 3
		bm.skill_points_changed.emit(3)
		bm.enemies.clear()
		var jeff_weak: CombatUnit = JeffGreedBoss.create_unit(2)
		jeff_weak.stats.max_hp = 1350000.0; jeff_weak.stats.hp = jeff_weak.stats.max_hp; jeff_weak.stats.atk = 2350.0; jeff_weak.stats.def = 1450.0
		jeff_weak.set_meta("base_hp_original", 1350000.0)
		jeff_weak.set_meta("base_atk_original", 2350.0)
		jeff_weak.set_meta("base_def_original", 1450.0)
		jeff_weak.set_meta("phase_2_hp", 1680000.0)
		bm.enemies = JeffGreedBoss.build_full_gang_formation(jeff_weak)
		bm.log_message("⚔ Уровень 85 (ОСЛАБЛ. БОСС): Репетиция алчности (Джефф • Носитель Алчности [Ослабл., 2 Фазы] и его Банда)")

	elif level_id == "level_86":
		is_tutorial = false
		bm.skill_points = 3
		bm.skill_points_changed.emit(3)
		bm.enemies.clear()
		var w1: CombatUnit = WrongSurvivor.create_unit(0)
		w1.stats.max_hp = 580000.0; w1.stats.hp = w1.stats.max_hp; w1.stats.atk = 2560.0; w1.stats.def = 1410.0
		bm.enemies.append(w1)
		var cld1: CombatUnit = CorruptedLightDevourer.create_unit(1)
		cld1.stats.max_hp = 1580000.0; cld1.stats.hp = cld1.stats.max_hp; cld1.stats.atk = 2880.0; cld1.stats.def = 1500.0
		bm.enemies.append(cld1)
		var h1: CombatUnit = HaetteTownBandit.create_unit(2)
		h1.stats.max_hp = 1560000.0; h1.stats.hp = h1.stats.max_hp; h1.stats.atk = 2860.0; h1.stats.def = 1500.0
		bm.enemies.append(h1)
		var b1: CombatUnit = BlotEnemy.create_unit(3)
		b1.stats.max_hp = 580000.0; b1.stats.hp = b1.stats.max_hp; b1.stats.atk = 2560.0; b1.stats.def = 1410.0
		bm.enemies.append(b1)
		bm.log_message("⚔ Уровень 86: Объявление приговора (Неправильный, Ԥ0җӥ₽а̄ҭєӆb С̄вӗҭӑ¿, Разбойник Хаэтте-таун, Клякса)")

	elif level_id == "level_87":
		is_tutorial = false
		bm.skill_points = 3
		bm.skill_points_changed.emit(3)
		bm.enemies.clear()
		var am1: CombatUnit = AntimatterSlave.create_unit(0)
		am1.stats.max_hp = 590000.0; am1.stats.hp = am1.stats.max_hp; am1.stats.atk = 2580.0; am1.stats.def = 1420.0
		bm.enemies.append(am1)
		var ed1: CombatUnit = EchoDevourer.create_unit(1)
		ed1.stats.max_hp = 1600000.0; ed1.stats.hp = ed1.stats.max_hp; ed1.stats.atk = 2900.0; ed1.stats.def = 1510.0
		bm.enemies.append(ed1)
		var cld1: CombatUnit = CorruptedLightDevourer.create_unit(2)
		cld1.stats.max_hp = 1600000.0; cld1.stats.hp = cld1.stats.max_hp; cld1.stats.atk = 2900.0; cld1.stats.def = 1510.0
		bm.enemies.append(cld1)
		var w1: CombatUnit = WrongSurvivor.create_unit(3)
		w1.stats.max_hp = 590000.0; w1.stats.hp = w1.stats.max_hp; w1.stats.atk = 2580.0; w1.stats.def = 1420.0
		bm.enemies.append(w1)
		bm.log_message("⚔ Уровень 87: Резонанс сингулярности (Раб Антиматерии, ∆∑‡Í, Ԥ0җӥ₽а̄ҭєӆb С̄вӗҭӑ¿, Неправильный)")

	elif level_id == "level_88":
		is_tutorial = false
		bm.skill_points = 3
		bm.skill_points_changed.emit(3)
		bm.enemies.clear()
		var w1: CombatUnit = WrongSurvivor.create_unit(0)
		w1.stats.max_hp = 540000.0; w1.stats.hp = w1.stats.max_hp; w1.stats.atk = 2480.0; w1.stats.def = 1420.0
		bm.enemies.append(w1)
		var dist_boss: CombatUnit = DistortionBoss.create_unit(1)
		dist_boss.slot_index = 1
		dist_boss.stats.max_hp = 1180000.0; dist_boss.stats.hp = dist_boss.stats.max_hp; dist_boss.stats.atk = 2650.0; dist_boss.stats.def = 1480.0
		dist_boss.set_meta("base_hp_original", 1180000.0)
		dist_boss.set_meta("base_atk_original", 2650.0)
		dist_boss.set_meta("base_def_original", 1480.0)
		dist_boss.set_meta("phase_2_hp", 1620000.0)
		dist_boss.set_meta("phase_2_atk", 2820.0)
		dist_boss.set_meta("phase_2_def", 1560.0)
		bm.enemies.append(dist_boss)
		var b1: CombatUnit = BlotEnemy.create_unit(2)
		b1.stats.max_hp = 540000.0; b1.stats.hp = b1.stats.max_hp; b1.stats.atk = 2480.0; b1.stats.def = 1420.0
		bm.enemies.append(b1)
		bm.log_message("⚔ Уровень 88 (БОСС): Разлом синтеза (Неправильный, Искажение [2 Фазы], Клякса)")

	elif level_id == "level_89":
		is_tutorial = false
		bm.skill_points = 3
		bm.skill_points_changed.emit(3)
		bm.enemies.clear()
		var w1: CombatUnit = WrongSurvivor.create_unit(0)
		w1.stats.max_hp = 620000.0; w1.stats.hp = w1.stats.max_hp; w1.stats.atk = 2620.0; w1.stats.def = 1430.0
		bm.enemies.append(w1)
		var cld1: CombatUnit = CorruptedLightDevourer.create_unit(1)
		cld1.stats.max_hp = 1640000.0; cld1.stats.hp = cld1.stats.max_hp; cld1.stats.atk = 2920.0; cld1.stats.def = 1530.0
		bm.enemies.append(cld1)
		var cld2: CombatUnit = CorruptedLightDevourer.create_unit(2)
		cld2.stats.max_hp = 1640000.0; cld2.stats.hp = cld2.stats.max_hp; cld2.stats.atk = 2920.0; cld2.stats.def = 1530.0
		bm.enemies.append(cld2)
		var w2: CombatUnit = WrongSurvivor.create_unit(3)
		w2.stats.max_hp = 620000.0; w2.stats.hp = w2.stats.max_hp; w2.stats.atk = 2620.0; w2.stats.def = 1430.0
		bm.enemies.append(w2)
		bm.log_message("⚔ Уровень 89: Авангард затмения (Неправильный, 2x Ԥ0җӥ₽а̄ҭєӆb С̄вӗҭӑ¿, Неправильный)")

	elif level_id == "level_90":
		is_tutorial = false
		bm.skill_points = 3
		bm.skill_points_changed.emit(3)
		bm.enemies.clear()
		var jeff_full: CombatUnit = JeffGreedBoss.create_unit(2)
		jeff_full.stats.max_hp = 1680000.0; jeff_full.stats.hp = jeff_full.stats.max_hp; jeff_full.stats.atk = 2550.0; jeff_full.stats.def = 1550.0
		jeff_full.set_meta("base_hp_original", 1680000.0)
		jeff_full.set_meta("base_atk_original", 2550.0)
		jeff_full.set_meta("base_def_original", 1550.0)
		jeff_full.set_meta("phase_2_hp", 2150000.0)
		bm.enemies = JeffGreedBoss.build_full_gang_formation(jeff_full)
		bm.log_message("⚔ Уровень 90 (ФИНАЛ ГЛАВЫ): Выпускной ужин (Джефф • Носитель Алчности [2 Фазы] и его Банда)")

	elif level_id == "level_91":
		is_tutorial = false
		bm.skill_points = 3
		bm.skill_points_changed.emit(3)
		bm.enemies.clear()
		var es1: CombatUnit = EmpyreanSoldierEnemy.create_unit(0)
		es1.stats.max_hp = 580000.0; es1.stats.hp = es1.stats.max_hp; es1.stats.atk = 2580.0; es1.stats.def = 1430.0
		bm.enemies.append(es1)
		var m1: CombatUnit = MarcoEmpyreanBerserker.create_unit(1)
		m1.stats.max_hp = 1660000.0; m1.stats.hp = m1.stats.max_hp; m1.stats.atk = 2860.0; m1.stats.def = 1520.0
		bm.enemies.append(m1)
		var es2: CombatUnit = EmpyreanSoldierEnemy.create_unit(2)
		es2.stats.max_hp = 580000.0; es2.stats.hp = es2.stats.max_hp; es2.stats.atk = 2580.0; es2.stats.def = 1430.0
		bm.enemies.append(es2)
		bm.log_message("⚔ Уровень 91: Строй Эмпирейцев (Солдат Эмпирейцев, Марко • Берсерк Эмпирейцев, Солдат Эмпирейцев)")

	elif level_id == "level_92":
		is_tutorial = false
		bm.skill_points = 3
		bm.skill_points_changed.emit(3)
		bm.enemies.clear()
		var es1: CombatUnit = EmpyreanSoldierEnemy.create_unit(0)
		es1.stats.max_hp = 600000.0; es1.stats.hp = es1.stats.max_hp; es1.stats.atk = 2600.0; es1.stats.def = 1440.0
		bm.enemies.append(es1)
		var cld1: CombatUnit = CorruptedLightDevourer.create_unit(1)
		cld1.stats.max_hp = 1690000.0; cld1.stats.hp = cld1.stats.max_hp; cld1.stats.atk = 2900.0; cld1.stats.def = 1530.0
		bm.enemies.append(cld1)
		var m1: CombatUnit = MarcoEmpyreanBerserker.create_unit(2)
		m1.stats.max_hp = 1690000.0; m1.stats.hp = m1.stats.max_hp; m1.stats.atk = 2900.0; m1.stats.def = 1530.0
		bm.enemies.append(m1)
		var w1: CombatUnit = WrongSurvivor.create_unit(3)
		w1.stats.max_hp = 600000.0; w1.stats.hp = w1.stats.max_hp; w1.stats.atk = 2600.0; w1.stats.def = 1440.0
		bm.enemies.append(w1)
		bm.log_message("⚔ Уровень 92: Расколотая фаланга (Солдат Эмпирейцев, Ԥ0җӥ₽а̄ҭєӆb С̄вӗҭӑ¿, Марко • Берсерк, Неправильный)")

	elif level_id == "level_93":
		is_tutorial = false
		bm.skill_points = 3
		bm.skill_points_changed.emit(3)
		bm.enemies.clear()
		var lt1: CombatUnit = LightThiefEnemy.create_unit(0)
		lt1.stats.max_hp = 610000.0; lt1.stats.hp = lt1.stats.max_hp; lt1.stats.atk = 2620.0; lt1.stats.def = 1440.0
		bm.enemies.append(lt1)
		var cw1: CombatUnit = CryptKeeperWraith.create_unit(1)
		cw1.stats.max_hp = 1710000.0; cw1.stats.hp = cw1.stats.max_hp; cw1.stats.atk = 2920.0; cw1.stats.def = 1540.0
		bm.enemies.append(cw1)
		var es1: CombatUnit = EmpyreanSoldierEnemy.create_unit(2)
		es1.stats.max_hp = 610000.0; es1.stats.hp = es1.stats.max_hp; es1.stats.atk = 2620.0; es1.stats.def = 1440.0
		bm.enemies.append(es1)
		bm.log_message("⚔ Уровень 93: Резонанс Духов (Похититель света, Мнемоглиф Изнанки, Солдат Эмпирейцев)")

	elif level_id == "level_94":
		is_tutorial = false
		bm.skill_points = 3
		bm.skill_points_changed.emit(3)
		bm.enemies.clear()
		var es1: CombatUnit = EmpyreanSoldierEnemy.create_unit(0)
		es1.stats.max_hp = 630000.0; es1.stats.hp = es1.stats.max_hp; es1.stats.atk = 2640.0; es1.stats.def = 1450.0
		bm.enemies.append(es1)
		var m1: CombatUnit = MarcoEmpyreanBerserker.create_unit(1)
		m1.stats.max_hp = 1740000.0; m1.stats.hp = m1.stats.max_hp; m1.stats.atk = 2940.0; m1.stats.def = 1550.0
		bm.enemies.append(m1)
		var ins1: CombatUnit = Insurgent.create_unit(2)
		ins1.stats.max_hp = 1720000.0; ins1.stats.hp = ins1.stats.max_hp; ins1.stats.atk = 2920.0; ins1.stats.def = 1540.0
		bm.enemies.append(ins1)
		var es2: CombatUnit = EmpyreanSoldierEnemy.create_unit(3)
		es2.stats.max_hp = 630000.0; es2.stats.hp = es2.stats.max_hp; es2.stats.atk = 2640.0; es2.stats.def = 1450.0
		bm.enemies.append(es2)
		bm.log_message("⚔ Уровень 94: Неукротимый натиск (Солдат Эмпирейцев, Марко • Берсерк, Восставший, Солдат Эмпирейцев)")

	elif level_id == "level_95":
		is_tutorial = false
		bm.skill_points = 3
		bm.skill_points_changed.emit(3)
		bm.enemies.clear()
		var dot_weak: CombatUnit = EmpyreanSpiritDotsevaBoss.create_unit(1)
		dot_weak.slot_index = 1
		dot_weak.stats.max_hp = 1450000.0; dot_weak.stats.hp = dot_weak.stats.max_hp; dot_weak.stats.atk = 2500.0; dot_weak.stats.def = 1480.0
		dot_weak.set_meta("base_hp_original", 1450000.0)
		dot_weak.set_meta("base_atk_original", 2500.0)
		dot_weak.set_meta("base_def_original", 1480.0)
		dot_weak.set_meta("empyrean_hp_mult", 1.65)
		bm.enemies.append(dot_weak)
		bm.log_message("⚔ Уровень 95 (ОСЛАБЛ. БОСС): Зеркало Эмпирейцев (Дух Эмпирейцев • Доцева [Ослабл., 2 Фазы])")

	elif level_id == "level_96":
		is_tutorial = false
		bm.skill_points = 3
		bm.skill_points_changed.emit(3)
		bm.enemies.clear()
		var es1: CombatUnit = EmpyreanSoldierEnemy.create_unit(0)
		es1.stats.max_hp = 640000.0; es1.stats.hp = es1.stats.max_hp; es1.stats.atk = 2660.0; es1.stats.def = 1460.0
		bm.enemies.append(es1)
		var m1: CombatUnit = MarcoEmpyreanBerserker.create_unit(1)
		m1.stats.max_hp = 1780000.0; m1.stats.hp = m1.stats.max_hp; m1.stats.atk = 2960.0; m1.stats.def = 1560.0
		bm.enemies.append(m1)
		var h1: CombatUnit = HaetteTownBandit.create_unit(2)
		h1.stats.max_hp = 1750000.0; h1.stats.hp = h1.stats.max_hp; h1.stats.atk = 2940.0; h1.stats.def = 1550.0
		bm.enemies.append(h1)
		var b1: CombatUnit = BlotEnemy.create_unit(3)
		b1.stats.max_hp = 640000.0; b1.stats.hp = b1.stats.max_hp; b1.stats.atk = 2660.0; b1.stats.def = 1460.0
		bm.enemies.append(b1)
		bm.log_message("⚔ Уровень 96: Клеймо берсерка (Солдат Эмпирейцев, Марко • Берсерк, Разбойник Хаэтте-таун, Клякса)")

	elif level_id == "level_97":
		is_tutorial = false
		bm.skill_points = 3
		bm.skill_points_changed.emit(3)
		bm.enemies.clear()
		var am1: CombatUnit = AntimatterSlave.create_unit(0)
		am1.stats.max_hp = 650000.0; am1.stats.hp = am1.stats.max_hp; am1.stats.atk = 2680.0; am1.stats.def = 1470.0
		bm.enemies.append(am1)
		var ed1: CombatUnit = EchoDevourer.create_unit(1)
		ed1.stats.max_hp = 1800000.0; ed1.stats.hp = ed1.stats.max_hp; ed1.stats.atk = 2980.0; ed1.stats.def = 1570.0
		bm.enemies.append(ed1)
		var es1: CombatUnit = EmpyreanSoldierEnemy.create_unit(2)
		es1.stats.max_hp = 650000.0; es1.stats.hp = es1.stats.max_hp; es1.stats.atk = 2680.0; es1.stats.def = 1470.0
		bm.enemies.append(es1)
		bm.log_message("⚔ Уровень 97: Шквал возмездия (Раб Антиматерии, ∆∑‡Í, Солдат Эмпирейцев)")

	elif level_id == "level_98":
		is_tutorial = false
		bm.skill_points = 3
		bm.skill_points_changed.emit(3)
		bm.enemies.clear()
		var es1: CombatUnit = EmpyreanSoldierEnemy.create_unit(0)
		es1.stats.max_hp = 620000.0; es1.stats.hp = es1.stats.max_hp; es1.stats.atk = 2620.0; es1.stats.def = 1460.0
		bm.enemies.append(es1)
		var velz_b: CombatUnit = VelzebulBoss.create_unit()
		velz_b.slot_index = 1
		velz_b.stats.max_hp = 1550000.0; velz_b.stats.hp = velz_b.stats.max_hp; velz_b.stats.atk = 2780.0; velz_b.stats.def = 1540.0
		velz_b.set_meta("base_hp_original", 1550000.0)
		velz_b.set_meta("base_atk_original", 2780.0)
		velz_b.set_meta("base_def_original", 1540.0)
		velz_b.set_meta("phase_2_hp", 1950000.0)
		bm.enemies.append(velz_b)
		var es2: CombatUnit = EmpyreanSoldierEnemy.create_unit(2)
		es2.stats.max_hp = 620000.0; es2.stats.hp = es2.stats.max_hp; es2.stats.atk = 2620.0; es2.stats.def = 1460.0
		bm.enemies.append(es2)
		bm.log_message("⚔ Уровень 98 (БОСС): Панцирь Антиматерии (Солдат Эмпирейцев, Вельзевул [2 Фазы], Солдат Эмпирейцев)")

	elif level_id == "level_99":
		is_tutorial = false
		bm.skill_points = 3
		bm.skill_points_changed.emit(3)
		bm.enemies.clear()
		var es1: CombatUnit = EmpyreanSoldierEnemy.create_unit(0)
		es1.stats.max_hp = 680000.0; es1.stats.hp = es1.stats.max_hp; es1.stats.atk = 2720.0; es1.stats.def = 1490.0
		bm.enemies.append(es1)
		var m1: CombatUnit = MarcoEmpyreanBerserker.create_unit(1)
		m1.stats.max_hp = 1850000.0; m1.stats.hp = m1.stats.max_hp; m1.stats.atk = 3020.0; m1.stats.def = 1590.0
		bm.enemies.append(m1)
		var m2: CombatUnit = MarcoEmpyreanBerserker.create_unit(2)
		m2.stats.max_hp = 1850000.0; m2.stats.hp = m2.stats.max_hp; m2.stats.atk = 3020.0; m2.stats.def = 1590.0
		bm.enemies.append(m2)
		var es2: CombatUnit = EmpyreanSoldierEnemy.create_unit(3)
		es2.stats.max_hp = 680000.0; es2.stats.hp = es2.stats.max_hp; es2.stats.atk = 2720.0; es2.stats.def = 1490.0
		bm.enemies.append(es2)
		bm.log_message("⚔ Уровень 99: Гвардия Эмпирейцев (Солдат Эмпирейцев, 2x Марко • Берсерк Эмпирейцев, Солдат Эмпирейцев)")

	elif level_id == "level_100":
		is_tutorial = false
		bm.skill_points = 3
		bm.skill_points_changed.emit(3)
		bm.enemies.clear()
		var dot_full: CombatUnit = EmpyreanSpiritDotsevaBoss.create_unit(1)
		dot_full.slot_index = 1
		dot_full.stats.max_hp = 1950000.0; dot_full.stats.hp = dot_full.stats.max_hp; dot_full.stats.atk = 2780.0; dot_full.stats.def = 1600.0
		dot_full.set_meta("base_hp_original", 1950000.0)
		dot_full.set_meta("base_atk_original", 2780.0)
		dot_full.set_meta("base_def_original", 1600.0)
		dot_full.set_meta("empyrean_hp_mult", 2.25)
		bm.enemies.append(dot_full)
		bm.log_message("⚔ Уровень 100 (ФИНАЛ ГЛАВЫ): Эмпирейский Рассвет (Дух Эмпирейцев • Доцева [Полная, 2 Фазы])")


# --- 2. ПОДПИСКА И УПРАВЛЕНИЕ ОБУЧЕНИЕМ В UI ---

static func init_tutorial_ui(battle_ui: Control) -> void:
	if not is_tutorial:
		return

	if current_level_id == "level_1":
		battle_ui.battle_manager.skill_points = 0
		battle_ui.battle_manager.skill_points_changed.emit(0)

	if guide_overlay and is_instance_valid(guide_overlay):
		guide_overlay.queue_free()
		guide_overlay = null

	guide_overlay = TutorialGuideOverlayScript.new()
	battle_ui.add_child(guide_overlay)
	
	# Для обратной совместимости со старыми ссылками
	tut_overlay = guide_overlay
	tut_panel = guide_overlay.dialog_panel
	tut_label = guide_overlay.text_label
	tut_next_btn = guide_overlay.btn_next
	tut_pointer = guide_overlay.pointer_label

	guide_overlay.set_skip_callback(func(): _show_skip_confirmation(battle_ui))

	if current_level_id == "level_1": _run_step_l1(1, battle_ui)
	elif current_level_id == "level_2": _run_step_l2(1, battle_ui)
	elif current_level_id == "level_3": _run_step_l3(1, battle_ui)
	elif current_level_id == "level_4": _run_step_l4(1, battle_ui)
	elif current_level_id == "training_console":
		_run_step_tc(1, battle_ui)
	elif current_level_id == "training_dot":
		_run_step_td(1, battle_ui)
	elif current_level_id == "training_followup":
		_run_step_tf(1, battle_ui)

# --- 3. ПОШАГОВЫЕ СЦЕНАРИИ ОБУЧЕНИЯ ---

# Сценарий Уровня 1 (Основы, Очки навыков, Взрывной урон, Баффы и Ульта)
static func _run_step_l1(step: int, battle_ui: Control) -> void:
	tut_step = step
	if not guide_overlay or not is_instance_valid(guide_overlay):
		return
	guide_overlay.hide_pointer()
	_lock_all_buttons(battle_ui, true)

	match step:
		1:
			guide_overlay.set_dialog(
				"🧭 Наставник",
				"ПРИВЕТ! Готов погрузиться в тактические битвы?\n\nЭта игра — пошаговая боевая система. Вверху отображается [b]очередность ходов[/b] твоих бойцов и противников. При наведении на иконку видно полное имя.",
				"✦ ОБУЧЕНИЕ 1 • ЭТАП 1/13 ✦",
				true,
				"Далее ➔",
				func(): _on_next_pressed(battle_ui),
				true
			)
			if battle_ui.action_bar:
				guide_overlay.point_at(battle_ui.action_bar)
		2:
			guide_overlay.set_dialog(
				"🧭 Наставник",
				"Сейчас твой ход! У персонажа есть 4 умения: Базовая атака, Навык Q, Навык E и Сверхспособность.\n\nСейчас у тебя [b]0 Очков Навыков (ОН)[/b]. Базовая атака не требует очков и [b]восстанавливает +1 ОН[/b]!\n\nНажми [b]«Базовую атаку»[/b]!",
				"✦ ОБУЧЕНИЕ 1 • ЭТАП 2/13 ✦",
				false
			)
			battle_ui.btn_basic.disabled = false
			guide_overlay.point_at(battle_ui.btn_basic)
		3:
			guide_overlay.set_dialog(
				"🧭 Наставник",
				"Базовая атака — Одиночное умение, поражающее одну цель.\n\nНажми [b]«🎯 Выбрать целью»[/b] у центрального Солдата Пустоты!\n\n💡 [color=gold][b]Горячие клавиши:[/b][/color] переключать цели можно на клавиши [b]A[/b] и [b]D[/b] (или стрелочками), подтверждать на [b]Пробел/Enter[/b], а выбирать способности — на [b]Q, W, E, R[/b]!",
				"✦ ОБУЧЕНИЕ 1 • ЭТАП 3/13 ✦",
				false
			)
			var center_enemy: CombatUnit = battle_ui.battle_manager.enemies[1] if battle_ui.battle_manager.enemies.size() > 1 else battle_ui.battle_manager.enemies[0]
			_unlock_target_only(battle_ui, center_enemy)
		4:
			battle_ui.battle_manager.set_meta("tutorial_paused", true)
			guide_overlay.set_dialog(
				"🧭 Наставник",
				"Ты нанёс противнику урон! Каждая успешная атака накапливает [b]Энергию[/b], необходимую для применения мощной Сверхспособности.",
				"✦ ОБУЧЕНИЕ 1 • ЭТАП 4/13 ✦",
				true,
				"Далее ➔",
				func(): _on_next_pressed(battle_ui)
			)
			var vika: CombatUnit = battle_ui.battle_manager.allies[0]
			var vika_p = battle_ui._unit_panels.get(vika)
			if vika_p:
				guide_overlay.point_at(vika_p)
		5:
			guide_overlay.set_dialog(
				"🧭 Наставник",
				"Теперь наступает ход противников. При получении ударов твой персонаж также накапливает энергию!",
				"✦ ОБУЧЕНИЕ 1 • ЭТАП 5/13 ✦",
				true,
				"Понятно (пуск) ➔",
				func(): _on_next_pressed(battle_ui)
			)
			if battle_ui.action_bar:
				guide_overlay.point_at(battle_ui.action_bar)
		6:
			guide_overlay.dialog_panel.show()
			battle_ui.battle_manager.set_meta("tutorial_paused", true)
			guide_overlay.set_dialog(
				"🧭 Наставник",
				"Противники нанесли урон, и шкала энергии почти полная! Благодаря прошлой базовой атаке у тебя есть [b]1 Очко Навыков[/b].\n\nНажми [b]Навык Q[/b], чтобы атаковать сразу группу врагов!",
				"✦ ОБУЧЕНИЕ 1 • ЭТАП 6/13 ✦",
				false
			)
			battle_ui.btn_skill.disabled = false
			guide_overlay.point_at(battle_ui.btn_skill)
		7:
			guide_overlay.set_dialog(
				"🧭 Наставник",
				"Навык Q Вики — [b]Взрывная атака[/b]. Она бьёт сильно по центру и слабее по соседним целям.\n\nВыбери [b]центральную цель[/b], чтобы задеть всех троих!",
				"✦ ОБУЧЕНИЕ 1 • ЭТАП 7/13 ✦",
				false
			)
			var center_enemy: CombatUnit = battle_ui.battle_manager.enemies[1] if battle_ui.battle_manager.enemies.size() > 1 else battle_ui.battle_manager.enemies[0]
			_unlock_target_only(battle_ui, center_enemy)
		8:
			guide_overlay.dialog_panel.show()
			battle_ui.battle_manager.set_meta("tutorial_paused", true)
			var vika: CombatUnit = battle_ui.battle_manager.allies[0]
			battle_ui.battle_manager.current_unit = vika
			battle_ui.battle_manager._waiting_for_player = true
			vika.energy = vika.max_energy
			battle_ui._refresh_unit_panel(vika)
			battle_ui.battle_manager.skill_points = mini(battle_ui.battle_manager.skill_points + 2, CombatConstants.MAX_SKILL_POINTS)
			battle_ui.battle_manager.skill_points_changed.emit(battle_ui.battle_manager.skill_points)
			battle_ui._update_action_buttons(vika)
			_lock_all_buttons(battle_ui, true)
			guide_overlay.set_dialog(
				"🧭 Наставник",
				"Превосходно! У тебя зарядилась Сверхспособность, но перед её ударом давай усилим Вику. Я добавил тебе Очки Навыков.\n\nНавык E Вики тратит её ХП, но даёт взамен огромный [b]бонус Силы Атаки[/b]!\n\nНажми [b]Навык E[/b]!",
				"✦ ОБУЧЕНИЕ 1 • ЭТАП 8/13 ✦",
				false
			)
			battle_ui.btn_skill_e.disabled = false
			guide_overlay.point_at(battle_ui.btn_skill_e)
		9:
			battle_ui.battle_manager.set_meta("tutorial_paused", true)
			var vika: CombatUnit = battle_ui.battle_manager.allies[0]
			vika.energy = vika.max_energy
			battle_ui._refresh_unit_panel(vika)
			_lock_all_buttons(battle_ui, true)
			guide_overlay.set_dialog(
				"🧭 Наставник",
				"Супер! Вика получила бафф силы атаки. Чтобы посмотреть текущие параметры, длительность эффектов и умения, нажми [b]«Инфо»[/b] на карточке Вики!",
				"✦ ОБУЧЕНИЕ 1 • ЭТАП 9/13 ✦",
				false
			)
			_unlock_card_button(battle_ui, "vika", "InfoButton")
		10:
			guide_overlay.set_dialog(
				"🧭 Наставник",
				"Это окно характеристик и статусов. Бафф Навыка E длится [b]3 хода[/b] Вики и уменьшается каждый её ход.\n\nЗакрой окно инфо, нажав на крестик (✕)!",
				"✦ ОБУЧЕНИЕ 1 • ЭТАП 10/13 ✦",
				false
			)
			if battle_ui._btn_inspect_header_close:
				battle_ui._btn_inspect_header_close.disabled = false
				guide_overlay.point_at(battle_ui._btn_inspect_header_close)
			elif battle_ui.btn_close_inspect:
				battle_ui.btn_close_inspect.disabled = false
				guide_overlay.point_at(battle_ui.btn_close_inspect)
		11:
			battle_ui.battle_manager.set_meta("tutorial_paused", true)
			var vika: CombatUnit = battle_ui.battle_manager.allies[0]
			vika.energy = vika.max_energy
			battle_ui._refresh_unit_panel(vika)
			_lock_all_buttons(battle_ui, true)
			guide_overlay.set_dialog(
				"🧭 Наставник",
				"Смотри! Сверхспособность готова к бою! Её можно применить [b]В ЛЮБОЙ МОМЕНТ[/b], даже во время хода противника, и она не тратит ходы баффов.\n\nЖми [b]Сверхспособность[/b] на карточке Вики!\n\n💡 [color=gold][b]Горячие клавиши:[/b][/color] Сверхспособности персонажей можно активировать на клавиши [b]1, 2, 3, 4[/b] (по номеру позиции в отряде)!",
				"✦ ОБУЧЕНИЕ 1 • ЭТАП 11/13 ✦",
				false
			)
			_unlock_card_button(battle_ui, "vika", "UltButtonOnCard")
		12:
			guide_overlay.set_dialog(
				"🧭 Наставник",
				"Сверхспособность Вики — мощнейшая Взрывная атака. Выбери [b]центральную цель[/b]!",
				"✦ ОБУЧЕНИЕ 1 • ЭТАП 12/13 ✦",
				false
			)
			var center_enemy: CombatUnit = battle_ui.battle_manager.enemies[1] if battle_ui.battle_manager.enemies.size() > 1 else battle_ui.battle_manager.enemies[0]
			_unlock_target_only(battle_ui, center_enemy)
		13:
			battle_ui.battle_manager.set_meta("tutorial_paused", true)
			guide_overlay.hide_pointer()
			guide_overlay.set_dialog(
				"🧭 Наставник",
				"Потрясающе! Вика вошла в состояние [b]«Пробуждение»[/b]: теперь она восстанавливает здоровье в начале каждого своего хода!\n\nТвоя задача — добить оставшихся врагов. [b]В БОЙ![/b]",
				"✦ ОБУЧЕНИЕ 1 • ЭТАП 13/13 ✦",
				true,
				"В бой! ⚔",
				func(): _on_next_pressed(battle_ui)
			)

# Сценарий Уровня 2 (Данилл, Стойкость, Уязвимости и Щиты)
static func _run_step_l2(step: int, battle_ui: Control) -> void:
	tut_step = step
	if not guide_overlay or not is_instance_valid(guide_overlay):
		return
	guide_overlay.hide_pointer()
	_lock_all_buttons(battle_ui, true)

	match step:
		1:
			battle_ui.battle_manager.set_meta("tutorial_paused", true)
			guide_overlay.set_dialog(
				"🧭 Наставник",
				"У каждого персонажа свой [b]Путь[/b] (роль) и [b]Элемент[/b] атаки. У противников над шкалой ХП отображается белая полоса — [b]Стойкость[/b].\n\nПосмотри уязвимости врага в его [b]Инфо[/b]!",
				"✦ ОБУЧЕНИЕ 2 • ЭТАП 1/11 ✦",
				false,
				"Далее ➔",
				Callable(),
				true
			)
			_unlock_enemy_info_button(battle_ui)
		2:
			guide_overlay.set_dialog(
				"🧭 Наставник",
				"Внизу показаны [b]Уязвимости[/b] противника (Огонь, Лед, Электро). У Вики — Квантовый элемент, у Данилла — Огненный. Элементы, к которым нет уязвимости, не снижают стойкость и наносят меньше урона!\n\nЗакрой окно инфо.",
				"✦ ОБУЧЕНИЕ 2 • ЭТАП 2/11 ✦",
				false
			)
			if battle_ui._btn_inspect_header_close:
				battle_ui._btn_inspect_header_close.disabled = false
				guide_overlay.point_at(battle_ui._btn_inspect_header_close)
			elif battle_ui.btn_close_inspect:
				battle_ui.btn_close_inspect.disabled = false
				guide_overlay.point_at(battle_ui.btn_close_inspect)
		3:
			battle_ui.battle_manager.remove_meta("tutorial_paused")
			var vika_unit: CombatUnit = battle_ui.battle_manager.allies[0]
			battle_ui.battle_manager.current_unit = vika_unit
			battle_ui.battle_manager._waiting_for_player = true
			battle_ui._update_action_buttons(vika_unit)
			guide_overlay.set_dialog(
				"🧭 Наставник",
				"Сходи Базовой атакой на первого Солдата Пустоты!\n\n💡 [color=gold][b]Управление:[/b][/color]\n• Выбрать Базовую атаку можно клавишей [b]W[/b] (или кликом мышью).\n• Подтвердить атаку по цели: клавиша [b]Пробел[/b] или [b]Enter[/b]!\n• Переключать цели: клавиши [b]A[/b] и [b]D[/b].",
				"✦ ОБУЧЕНИЕ 2 • ЭТАП 3/11 ✦",
				false
			)
			battle_ui.btn_basic.disabled = false
			guide_overlay.point_at(battle_ui.btn_basic)
		4:
			battle_ui.battle_manager.remove_meta("tutorial_paused")
			var danill_unit: CombatUnit = battle_ui.battle_manager.allies[1] if battle_ui.battle_manager.allies.size() > 1 else battle_ui.battle_manager.allies[0]
			battle_ui.battle_manager.current_unit = danill_unit
			battle_ui.battle_manager._waiting_for_player = true
			battle_ui._update_action_buttons(danill_unit)
			guide_overlay.set_dialog(
				"🧭 Наставник",
				"Стойкость врага не изменилась, ведь у него нет Квантовой уязвимости!\n\nТеперь ход Данилла. Его элемент — [b]Огонь[/b]!\nВыбери атаку клавишей [b]W[/b] и подтверди удар по этому же врагу клавишей [b]Пробел[/b] или [b]Enter[/b]!",
				"✦ ОБУЧЕНИЕ 2 • ЭТАП 4/11 ✦",
				false
			)
			battle_ui.btn_basic.disabled = false
			guide_overlay.point_at(battle_ui.btn_basic)
		5:
			battle_ui.battle_manager.set_meta("tutorial_paused", true)
			guide_overlay.hide_pointer()
			guide_overlay.set_dialog(
				"🧭 Наставник",
				"Смотри — Стойкость врага снизилась! Данилл пробил её огнём. Когда стойкость падает до 0, враг получает [b]урон Пробития[/b], а его ход откладывается!",
				"✦ ОБУЧЕНИЕ 2 • ЭТАП 5/11 ✦",
				true,
				"Далее ➔",
				func(): _on_next_pressed(battle_ui)
			)
		6:
			battle_ui.battle_manager.remove_meta("tutorial_paused")
			var vika_unit: CombatUnit = battle_ui.battle_manager.allies[0]
			battle_ui.battle_manager.current_unit = vika_unit
			battle_ui.battle_manager._waiting_for_player = true
			battle_ui._update_action_buttons(vika_unit)
			guide_overlay.set_dialog(
				"🧭 Наставник",
				"Теперь нажми [b]Навык E Вики[/b], чтобы усилить её атаку перед следующим ударом!",
				"✦ ОБУЧЕНИЕ 2 • ЭТАП 6/11 ✦",
				false
			)
			battle_ui.btn_skill_e.disabled = false
			guide_overlay.point_at(battle_ui.btn_skill_e)
		7:
			battle_ui.battle_manager.remove_meta("tutorial_paused")
			var danill_unit: CombatUnit = battle_ui.battle_manager.allies[1] if battle_ui.battle_manager.allies.size() > 1 else battle_ui.battle_manager.allies[0]
			battle_ui.battle_manager.current_unit = danill_unit
			battle_ui.battle_manager._waiting_for_player = true
			battle_ui._update_action_buttons(danill_unit)
			guide_overlay.set_dialog(
				"🧭 Наставник",
				"Вика потратила здоровье. Данилл следует [b]Пути Сохранения[/b] — он защищает союзников щитами.\n\nНажми [b]Навык Q Данилла[/b]!",
				"✦ ОБУЧЕНИЕ 2 • ЭТАП 7/11 ✦",
				false
			)
			battle_ui.btn_skill.disabled = false
			guide_overlay.point_at(battle_ui.btn_skill)
		8:
			battle_ui.battle_manager.remove_meta("tutorial_paused")
			var vika_unit: CombatUnit = battle_ui.battle_manager.allies[0]
			battle_ui.battle_manager.current_unit = vika_unit
			battle_ui.battle_manager._waiting_for_player = true
			battle_ui._update_action_buttons(vika_unit)
			guide_overlay.set_dialog(
				"🧭 Наставник",
				"Вика под щитом! Сходи за Вику Базовой атакой ([b]W[/b] + [b]Пробел/Enter[/b]), чтобы восстановить Очки навыков для Данилла!",
				"✦ ОБУЧЕНИЕ 2 • ЭТАП 8/11 ✦",
				false
			)
			battle_ui.btn_basic.disabled = false
			guide_overlay.point_at(battle_ui.btn_basic)
		9:
			battle_ui.battle_manager.remove_meta("tutorial_paused")
			var danill_unit: CombatUnit = battle_ui.battle_manager.allies[1] if battle_ui.battle_manager.allies.size() > 1 else battle_ui.battle_manager.allies[0]
			battle_ui.battle_manager.current_unit = danill_unit
			battle_ui.battle_manager._waiting_for_player = true
			battle_ui._update_action_buttons(danill_unit)
			battle_ui.battle_manager.skill_points = mini(battle_ui.battle_manager.skill_points + 2, CombatConstants.MAX_SKILL_POINTS)
			battle_ui.battle_manager.skill_points_changed.emit(battle_ui.battle_manager.skill_points)
			guide_overlay.set_dialog(
				"🧭 Наставник",
				"Навык E Данилла накладывает [b]Провокацию[/b] на всех врагов на 3 хода. Враги будут бить только Данилла, сохраняя жизнь союзникам!\n\nНажми [b]Навык E Данилла[/b]!",
				"✦ ОБУЧЕНИЕ 2 • ЭТАП 9/11 ✦",
				false
			)
			battle_ui.btn_skill_e.disabled = false
			guide_overlay.point_at(battle_ui.btn_skill_e)
		10:
			battle_ui.battle_manager.set_meta("tutorial_paused", true)
			for ally in battle_ui.battle_manager.allies:
				if ally.id == "danill":
					ally.energy = ally.max_energy
					battle_ui._refresh_unit_panel(ally)
			guide_overlay.set_dialog(
				"🧭 Наставник",
				"Сверхспособность Данилла накладывает мощный щит на [b]ВСЕХ союзников разом[/b]!\n\nНажми [b]Сверхспособность Данилла[/b] на его карточке!\n\n💡 [color=gold][b]Горячие клавиши:[/b][/color] Нажми [b]2[/b] для мгновенной активации!",
				"✦ ОБУЧЕНИЕ 2 • ЭТАП 10/11 ✦",
				false
			)
			_unlock_card_button(battle_ui, "danill", "UltButtonOnCard")
		11:
			battle_ui.battle_manager.set_meta("tutorial_paused", true)
			guide_overlay.hide_pointer()
			guide_overlay.set_dialog(
				"🧭 Наставник",
				"Супер! Вся команда защищена, а враги заблокированы провокацией. Победи противников, чтобы принять Данилла в команду!",
				"✦ ОБУЧЕНИЕ 2 • ЭТАП 11/11 ✦",
				true,
				"В бой! ⚔",
				func(): _on_next_pressed(battle_ui)
			)

# Сценарий Уровня 3 (Каори, Путь Охоты, Фракции и Пробитие)
static func _run_step_l3(step: int, battle_ui: Control) -> void:
	tut_step = step
	if not guide_overlay or not is_instance_valid(guide_overlay):
		return
	guide_overlay.hide_pointer()
	_lock_all_buttons(battle_ui, true)

	match step:
		1:
			battle_ui.battle_manager.set_meta("tutorial_paused", true)
			guide_overlay.set_dialog(
				"🧭 Наставник",
				"Это Каори! Она следует [b]Пути Охоты[/b] — её умения бьют сосредоточенным уроном по одиночным целям.\n\nНажми на кнопку [b]«Синергии»[/b] вверху экрана!",
				"✦ ОБУЧЕНИЕ 3 • ЭТАП 1/7 ✦",
				false,
				"Далее ➔",
				Callable(),
				true
			)
			_unlock_top_button(battle_ui, "btn_factions")
		2:
			guide_overlay.set_dialog(
				"🧭 Наставник",
				"Персонажи из одной [b]Фракции[/b] усиливают друг друга. Каори и Данилл — из «Рассвета хаоса» (+15% СА и ХП). Вика — из «Академии» (+1 ОН на старте боя).\n\nЗакрой окно Синергий.",
				"✦ ОБУЧЕНИЕ 3 • ЭТАП 2/7 ✦",
				false
			)
			if battle_ui.factions_panel:
				var f_close = battle_ui.factions_panel.find_child("Button", true, false)
				if f_close:
					f_close.disabled = false
					guide_overlay.point_at(f_close)
				else:
					_unlock_top_button(battle_ui, "btn_factions")
			else:
				_unlock_top_button(battle_ui, "btn_factions")
		3:
			battle_ui.battle_manager.set_meta("tutorial_paused", true)
			guide_overlay.hide_pointer()
			guide_overlay.set_dialog(
				"🧭 Наставник",
				"Основной урон Каори раскрывается при [b]Пробитии уязвимости[/b]. Её способности наносят огромный Дополнительный урон по пробитой стойкости врага!\n\nДавай подготовим пробитие!",
				"✦ ОБУЧЕНИЕ 3 • ЭТАП 3/7 ✦",
				true,
				"Далее ➔",
				func(): _on_next_pressed(battle_ui)
			)
		4:
			battle_ui.battle_manager.remove_meta("tutorial_paused")
			var kaori_unit: CombatUnit = null
			for a in battle_ui.battle_manager.allies:
				if a.id == "kaori":
					kaori_unit = a
					break
			if kaori_unit == null and not battle_ui.battle_manager.allies.is_empty():
				kaori_unit = battle_ui.battle_manager.allies[0]
			battle_ui.battle_manager.current_unit = kaori_unit
			battle_ui.battle_manager._waiting_for_player = true
			kaori_unit.action_value = 0.0
			battle_ui._update_action_buttons(kaori_unit)
			guide_overlay.set_dialog(
				"🧭 Наставник",
				"Сходи Базовой атакой Каори на Элитного Стража!\n\n💡 [color=gold][b]Управление:[/b][/color]\n• Выбрать атаку: клавиша [b]W[/b] (или клик мышью).\n• Подтвердить удар: клавиша [b]Пробел[/b] или [b]Enter[/b]!",
				"✦ ОБУЧЕНИЕ 3 • ЭТАП 4/7 ✦",
				false
			)
			battle_ui.btn_basic.disabled = false
			guide_overlay.point_at(battle_ui.btn_basic)
		5:
			battle_ui.battle_manager.remove_meta("tutorial_paused")
			var kaori_unit: CombatUnit = null
			for a in battle_ui.battle_manager.allies:
				if a.id == "kaori":
					kaori_unit = a
					break
			if kaori_unit == null and not battle_ui.battle_manager.allies.is_empty():
				kaori_unit = battle_ui.battle_manager.allies[0]
			battle_ui.battle_manager.current_unit = kaori_unit
			battle_ui.battle_manager._waiting_for_player = true
			kaori_unit.action_value = 0.0
			for ally in battle_ui.battle_manager.allies:
				if ally.id == "kaori":
					ally.set_meta("weakness_concentration", true)
					battle_ui._refresh_unit_panel(ally)
			battle_ui._update_action_buttons(kaori_unit)
			guide_overlay.set_dialog(
				"🧭 Наставник",
				"Базовая атака Каори превратилась в [b]Улучшенную Базовую атаку[/b]! Это Талант Каори: нанесение урона усиливает её следующую атаку.\n\nАтакуй Элитного Стража клавишей [b]W[/b] (или кликом) и подтверди на [b]Пробел/Enter[/b]!",
				"✦ ОБУЧЕНИЕ 3 • ЭТАП 5/7 ✦",
				false
			)
			battle_ui.btn_basic.disabled = false
			battle_ui.btn_enhanced_basic.disabled = false
			var btn_target = battle_ui.btn_enhanced_basic if battle_ui.btn_enhanced_basic.visible else battle_ui.btn_basic
			guide_overlay.point_at(btn_target)
		6:
			battle_ui.battle_manager.set_meta("tutorial_paused", true)
			guide_overlay.hide_pointer()
			guide_overlay.set_dialog(
				"🧭 Наставник",
				"Стойкость врага [b]ПРОБИТА[/b]! Пока действует пробитие, получаемый им урон увеличен. Враг восстановит стойкость в свой следующий ход, поэтому атакуй на максимуме!",
				"✦ ОБУЧЕНИЕ 3 • ЭТАП 6/7 ✦",
				true,
				"Далее ➔",
				func(): _on_next_pressed(battle_ui)
			)
		7:
			battle_ui.battle_manager.set_meta("tutorial_paused", true)
			guide_overlay.hide_pointer()
			guide_overlay.set_dialog(
				"🧭 Наставник",
				"Добей Элитного Стража, чтобы принять Каори в отряд!",
				"✦ ОБУЧЕНИЕ 3 • ЭТАП 7/7 ✦",
				true,
				"В бой! ⚔",
				func(): _on_next_pressed(battle_ui)
			)

# Сценарий Уровня 4 (Боевой Экзамен)
static func _run_step_l4(step: int, battle_ui: Control) -> void:
	tut_step = step
	if not guide_overlay or not is_instance_valid(guide_overlay):
		return
	guide_overlay.hide_pointer()
	_lock_all_buttons(battle_ui, true)

	match step:
		1:
			battle_ui.battle_manager.set_meta("tutorial_paused", true)
			guide_overlay.set_dialog(
				"🧭 Наставник",
				"Финальный боевой экзамен! Победи этого Элитного стража и Солдатов Пустоты не более чем за [b]10 Циклов[/b]!\n\nСчетчик текущего цикла находится здесь.",
				"✦ ОБУЧЕНИЕ 4 • ЭТАП 1/2 ✦",
				true,
				"Далее ➔",
				func(): _on_next_pressed(battle_ui),
				true
			)
			if battle_ui.turn_label:
				guide_overlay.point_at(battle_ui.turn_label)
		2:
			guide_overlay.set_dialog(
				"🧭 Наставник",
				"В правом верхнем углу доступны [b]«Графики урона»[/b] для подробной аналитики боя.\n\nПокажи всё, чему научился! Удачи!",
				"✦ ОБУЧЕНИЕ 4 • ЭТАП 2/2 ✦",
				true,
				"В бой! ⚔",
				func(): _on_next_pressed(battle_ui)
			)
			_unlock_top_button(battle_ui, "btn_graphs")

# Сценарий Обучения: Фракция «Консоль» и Векторы
static func _run_step_tc(step: int, battle_ui: Control) -> void:
	tut_step = step
	if not guide_overlay or not is_instance_valid(guide_overlay):
		return
	guide_overlay.hide_pointer()
	_lock_all_buttons(battle_ui, true)
	battle_ui.btn_ult.disabled = true

	match step:
		1:
			battle_ui.battle_manager.set_meta("tutorial_paused", true)
			for ally in battle_ui.battle_manager.allies:
				if ally.id == "sara_admin":
					battle_ui.battle_manager.current_unit = ally
					battle_ui.battle_manager._waiting_for_player = true
					battle_ui._update_action_buttons(ally)
					break
			guide_overlay.set_dialog(
				"💻 Наставник: Консоль",
				"Добро пожаловать в обучение фракции [b]«Консоль»[/b]!\n\n• Союзники Консоли активируют общий [b]счётчик Векторов[/b].\n• Умения наносят гибридный [b]Бинарный урон[/b]. Он не усиливается обычными бонусами урона, но может наносить критический удар (крит. урон снижен на 50%)!\n• Бинарный урон растёт [b]только от количества Векторов[/b]. Больше Векторов = Больше Бинарный урон!\n• Однако при превышении порога персонажи сбрасывают Векторы и принудительно атакуют (как Айзек и Арсений).\n• Навык E изначально заблокирован и требует набора Векторов.",
				"✦ ОБУЧЕНИЕ: КОНСОЛЬ (1/5) ✦",
				true,
				"Далее ➔",
				func(): _run_step_tc(2, battle_ui),
				true
			)
		2:
			battle_ui.battle_manager.remove_meta("tutorial_paused")
			for ally in battle_ui.battle_manager.allies:
				if ally.id == "sara_admin":
					battle_ui.battle_manager.current_unit = ally
					battle_ui.battle_manager._waiting_for_player = true
					battle_ui._update_action_buttons(ally)
					break
			_lock_all_buttons(battle_ui, true)
			guide_overlay.set_dialog(
				"💻 Наставник: Консоль",
				"Ход [b]Сары: Права администратора[/b]!\n\nТактика: поддерживайте Навык Q на Саре. Пока активна [b]«Среда разработки»[/b], базовая атака Сары активно восстанавливает Векторы!\n\nАктивируйте [b]Навык Q[/b] Сары!",
				"✦ ОБУЧЕНИЕ: КОНСОЛЬ (2/5) ✦",
				false
			)
			battle_ui.btn_skill.disabled = false
			guide_overlay.point_at(battle_ui.btn_skill)
		3:
			battle_ui.battle_manager.remove_meta("tutorial_paused")
			for ally in battle_ui.battle_manager.allies:
				if ally.id == "arseniy_admin":
					battle_ui.battle_manager.current_unit = ally
					battle_ui.battle_manager._waiting_for_player = true
					battle_ui._update_action_buttons(ally)
					break
			_lock_all_buttons(battle_ui, true)
			guide_overlay.set_dialog(
				"💻 Наставник: Консоль",
				"Ход [b]Арсения: Права администратора[/b]!\n\nПериодически накладывайте дебаффы Арсения с его Навыка Q и Ультимейта, ослабляя защиту врагов и накапливая Векторы.\n\nПримените [b]Навык Q[/b] Арсения!",
				"✦ ОБУЧЕНИЕ: КОНСОЛЬ (3/5) ✦",
				false
			)
			battle_ui.btn_skill.disabled = false
			guide_overlay.point_at(battle_ui.btn_skill)
		4:
			battle_ui.battle_manager.remove_meta("tutorial_paused")
			battle_ui.battle_manager.add_console_vectors(35)
			for ally in battle_ui.battle_manager.allies:
				if ally.id == "isaac_admin":
					battle_ui.battle_manager.current_unit = ally
					battle_ui.battle_manager._waiting_for_player = true
					battle_ui._update_action_buttons(ally)
					break
			_lock_all_buttons(battle_ui, true)
			guide_overlay.set_dialog(
				"💻 Наставник: Консоль",
				"Векторы накоплены! [b]Навык E[/b] Айзека разблокирован!\n\nПостоянно жмите Навык E на Айзеке для нанесения колоссального Бинарного урона!\n\nПримените [b]Навык E[/b] Айзека!",
				"✦ ОБУЧЕНИЕ: КОНСОЛЬ (4/5) ✦",
				false
			)
			battle_ui.btn_skill_e.disabled = false
			guide_overlay.point_at(battle_ui.btn_skill_e)
		5:
			battle_ui.battle_manager.remove_meta("tutorial_paused")
			for ally in battle_ui.battle_manager.allies:
				if ally.id == "sara_admin":
					ally.energy = ally.max_energy
					battle_ui._refresh_unit_panel(ally)
					break
			for e in battle_ui.battle_manager.enemies:
				e.remove_meta("min_hp_clamp")
				e.stats.hp = minf(e.stats.hp, 45000.0)
			_lock_all_buttons(battle_ui, true)
			guide_overlay.set_dialog(
				"💻 Наставник: Консоль",
				"Сверхспособность Сары заряжена!\n\nУльтимейт Сары принудительно заставляет [b]ВСЕХ союзников Консоли одновременно использовать свои Навыки E[/b], нанося колоссальный урон!\n\nАктивируйте Сверхспособность Сары на её карточке!",
				"✦ ОБУЧЕНИЕ: КОНСОЛЬ (5/5) ✦",
				false
			)
			_unlock_card_button(battle_ui, "sara_admin", "UltButtonOnCard")

# Сценарий Обучения: ДоТ (Периодический урон)
static func _run_step_td(step: int, battle_ui: Control) -> void:
	tut_step = step
	if not guide_overlay or not is_instance_valid(guide_overlay):
		return
	guide_overlay.hide_pointer()
	_lock_all_buttons(battle_ui, true)
	battle_ui.btn_ult.disabled = true

	match step:
		1:
			battle_ui.battle_manager.set_meta("tutorial_paused", true)
			for ally in battle_ui.battle_manager.allies:
				if ally.id == "naama":
					battle_ui.battle_manager.current_unit = ally
					battle_ui.battle_manager._waiting_for_player = true
					battle_ui._update_action_buttons(ally)
					break
			guide_overlay.set_dialog(
				"☣ Наставник: ДоТ",
				"Добро пожаловать в обучение [b]ДоТ (периодическому урону)[/b]!\n\n• На врагах уже есть [b]Горение Сёдзи[/b] и [b]Опьянение Наамы[/b] от их Техник.\n• Опьянение схоже с Выветриванием: атаки Наамы складывают его [b]до 20 раз[/b]. Чем больше стаков — тем выше урон в ход врага!\n\nХод Наамы: используйте [b]Навык Q[/b], чтобы добавить стаков Опьянения!",
				"✦ ОБУЧЕНИЕ: ДОТ (1/5) ✦",
				true,
				"В атаку ➔",
				func():
					battle_ui.battle_manager.remove_meta("tutorial_paused")
					_lock_all_buttons(battle_ui, true)
					battle_ui.btn_skill.disabled = false
					guide_overlay.point_at(battle_ui.btn_skill),
				true
			)
		2:
			battle_ui.battle_manager.remove_meta("tutorial_paused")
			for ally in battle_ui.battle_manager.allies:
				if ally.id == "shoji":
					battle_ui.battle_manager.current_unit = ally
					battle_ui.battle_manager._waiting_for_player = true
					battle_ui._update_action_buttons(ally)
					break
			_lock_all_buttons(battle_ui, true)
			guide_overlay.set_dialog(
				"☣ Наставник: ДоТ",
				"Ход [b]Сёдзи[/b]!\n\n[b]Навык Q Сёдзи[/b] активирует и взрывает ВСЕ ДоТы на цели прямо сейчас [b]с пониженной эффективностью[/b], не дожидаясь хода противника!\n\nПримените [b]Навык Q[/b] Сёдзи!",
				"✦ ОБУЧЕНИЕ: ДОТ (2/5) ✦",
				false
			)
			battle_ui.btn_skill.disabled = false
			guide_overlay.point_at(battle_ui.btn_skill)
		3:
			battle_ui.battle_manager.remove_meta("tutorial_paused")
			for ally in battle_ui.battle_manager.allies:
				if ally.id == "jeff":
					battle_ui.battle_manager.current_unit = ally
					battle_ui.battle_manager._waiting_for_player = true
					battle_ui._update_action_buttons(ally)
					break
			_lock_all_buttons(battle_ui, true)
			guide_overlay.set_dialog(
				"☣ Наставник: ДоТ",
				"Ход [b]Джеффа[/b]!\n\n• Джефф получает статус «Пошумим» после хода. Базовые атаки союзников вызывают его бонус-атаку и накладывают ДоТ «Бассы! Слушай!».\n• [b]Навык E Джеффа[/b] накладывает «Бассы!» сразу на 3 врагов.\n• При срабатывании ДоТов на враге с «Бассами», Джефф [b]лечит всех союзников[/b]!\n\nИспользуйте [b]Навык E[/b] Джеффа!",
				"✦ ОБУЧЕНИЕ: ДОТ (3/5) ✦",
				false
			)
			battle_ui.btn_skill_e.disabled = false
			guide_overlay.point_at(battle_ui.btn_skill_e)
		4:
			battle_ui.battle_manager.remove_meta("tutorial_paused")
			for ally in battle_ui.battle_manager.allies:
				if ally.id == "naama":
					ally.energy = ally.max_energy
					battle_ui._refresh_unit_panel(ally)
					break
			_lock_all_buttons(battle_ui, true)
			guide_overlay.set_dialog(
				"☣ Наставник: ДоТ",
				"Сверхспособности разблокированы!\n\n[b]Сверхспособность Наамы[/b] делает так, чтобы в следующий ход врага Опьянение [b]НЕ сбросилось[/b]!\n\nАктивируйте Сверхспособность Наамы на её карточке!",
				"✦ ОБУЧЕНИЕ: ДОТ (4/5) ✦",
				false
			)
			_unlock_card_button(battle_ui, "naama", "UltButtonOnCard")
		5:
			battle_ui.battle_manager.remove_meta("tutorial_paused")
			for ally in battle_ui.battle_manager.allies:
				if ally.id == "shoji":
					ally.energy = ally.max_energy
					battle_ui._refresh_unit_panel(ally)
					break
			for e in battle_ui.battle_manager.enemies:
				e.remove_meta("min_hp_clamp")
				e.stats.hp = minf(e.stats.hp, 25000.0)
			_lock_all_buttons(battle_ui, true)
			guide_overlay.set_dialog(
				"☣ Наставник: ДоТ",
				"Финальный взрыв! Сверхспособность [b]Сёдзи[/b]!\n\nОна взрывает ВСЕ ДоТы на [b]ВСЕХ врагах со 100% эффективностью[/b], а исцеление Джеффа восстановит всем союзникам ХП!\n\nАктивируйте Сверхспособность Сёдзи на его карточке!",
				"✦ ОБУЧЕНИЕ: ДОТ (5/5) ✦",
				false
			)
			_unlock_card_button(battle_ui, "shoji", "UltButtonOnCard")

# Сценарий Обучения: Бонус-атаки и комбо-цепочки
static func _run_step_tf(step: int, battle_ui: Control) -> void:
	tut_step = step
	if not guide_overlay or not is_instance_valid(guide_overlay):
		return
	guide_overlay.hide_pointer()
	_lock_all_buttons(battle_ui, true)
	battle_ui.btn_ult.disabled = true

	match step:
		1:
			battle_ui.battle_manager.set_meta("tutorial_paused", true)
			for ally in battle_ui.battle_manager.allies:
				if ally.id == "lenskaya":
					battle_ui.battle_manager.current_unit = ally
					battle_ui.battle_manager._waiting_for_player = true
					battle_ui._update_action_buttons(ally)
					break
			guide_overlay.set_dialog(
				"⚔ Наставник: Бонус-атаки",
				"Добро пожаловать в обучение [b]Бонус-атакам[/b]!\n\n• [b]Ленская[/b] и [b]Сангиния[/b] — основа отряда бонус-атак.\n• Сангиния помечает врагов статусом [b]«Особый гость»[/b], а Ленская накладывает [b]«Награду за голову»[/b], вызывающую бонус-атаки при ударах союзников.\n\nХод Ленской: нажмите [b]Навык Q[/b], чтобы атаковать всех врагов!",
				"✦ ОБУЧЕНИЕ: БОНУС-АТАКИ (1/7) ✦",
				true,
				"В атаку ➔",
				func():
					battle_ui.battle_manager.remove_meta("tutorial_paused")
					_lock_all_buttons(battle_ui, true)
					battle_ui.btn_skill.disabled = false
					guide_overlay.point_at(battle_ui.btn_skill),
				true
			)
		2:
			battle_ui.battle_manager.remove_meta("tutorial_paused")
			for ally in battle_ui.battle_manager.allies:
				if ally.id == "sanguinia":
					battle_ui.battle_manager.current_unit = ally
					battle_ui.battle_manager._waiting_for_player = true
					battle_ui._update_action_buttons(ally)
					break
			_lock_all_buttons(battle_ui, true)
			guide_overlay.set_dialog(
				"⚔ Наставник: Бонус-атаки",
				"Ход [b]Сангинии Ял[/b]!\n\nПримените [b]Навык E[/b] на центрального врага. Это накладывает статус [b]«Особый гость»[/b] (получаемый урон от бонус-атак повышен на 70%).\n\nПри атаках союзников количество зарядов статуса снижается на 1, а при достижении 9, 6, 3 и 0 зарядов Сангиния проводит [b]бонус-атаку[/b]!",
				"✦ ОБУЧЕНИЕ: БОНУС-АТАКИ (2/7) ✦",
				false
			)
			battle_ui.btn_skill_e.disabled = false
			guide_overlay.point_at(battle_ui.btn_skill_e)
		3:
			battle_ui.battle_manager.remove_meta("tutorial_paused")
			for ally in battle_ui.battle_manager.allies:
				if ally.id in ["jeff", "joan"]:
					battle_ui.battle_manager.current_unit = ally
					battle_ui.battle_manager._waiting_for_player = true
					battle_ui._update_action_buttons(ally)
					break
			_lock_all_buttons(battle_ui, true)
			guide_overlay.set_dialog(
				"⚔ Наставник: Бонус-атаки",
				"Ход [b]Джеффа[/b]!\n\nПри атаке союзников статус [b]«Особый гость»[/b] снижается на 1. На цели сейчас 10 зарядов.\n\nКогда количество стаков снизится до 9, Сангиния проведет [b]бонус-атаку[/b]!\n\nАтакуйте цель с «Особым гостем» [b]Базовой атакой[/b] Джеффа!",
				"✦ ОБУЧЕНИЕ: БОНУС-АТАКИ (3/7) ✦",
				false
			)
			battle_ui.btn_basic.disabled = false
			guide_overlay.point_at(battle_ui.btn_basic)
		4:
			battle_ui.battle_manager.set_meta("tutorial_paused", true)
			for ally in battle_ui.battle_manager.allies:
				if ally.id == "lenskaya":
					ally.energy = ally.max_energy
					battle_ui._refresh_unit_panel(ally)
					break
			_lock_all_buttons(battle_ui, true)
			guide_overlay.set_dialog(
				"⚔ Наставник: Бонус-атаки",
				"Бонус-атака Сангинии зарядила Сверхспособность [b]Ленской[/b]!\n\nАктивируйте [b]Сверхспособность Ленской[/b] на её карточке!\n\nОна перейдет в состояние [b]«Жало»[/b] на 3 хода, усилит свои способности и нанесет мгновенный удар!",
				"✦ ОБУЧЕНИЕ: БОНУС-АТАКИ (4/7) ✦",
				false
			)
			_unlock_card_button(battle_ui, "lenskaya", "UltButtonOnCard")
		5:
			battle_ui.battle_manager.set_meta("tutorial_paused", true)
			for ally in battle_ui.battle_manager.allies:
				if ally.id == "sanguinia":
					ally.energy = ally.max_energy
					battle_ui._refresh_unit_panel(ally)
				elif ally.id == "lenskaya":
					ally.action_value = ally.base_action_value
			_lock_all_buttons(battle_ui, true)
			guide_overlay.set_dialog(
				"⚔ Наставник: Бонус-атаки",
				"Теперь активируйте Сверхспособность Сангинии [b]«Заселение!»[/b] на её карточке!\n\nОна призовет на шкалу действий сущности [b]«Готовьтесь...»[/b] (AV 19) и три [b]«Заселение!»[/b] (AV 20)!",
				"✦ ОБУЧЕНИЕ: БОНУС-АТАКИ (5/7) ✦",
				false
			)
			_unlock_card_button(battle_ui, "sanguinia", "UltButtonOnCard")
		6:
			battle_ui.battle_manager.set_meta("tutorial_paused", true)
			_lock_all_buttons(battle_ui, true)
			var cur_u: CombatUnit = battle_ui.battle_manager.current_unit
			if cur_u != null and cur_u.is_ally and not cur_u.id.begins_with("sanguinia_"):
				battle_ui.battle_manager._waiting_for_player = false
				battle_ui.battle_manager._end_turn(cur_u)
			guide_overlay.set_dialog(
				"⚔ Наставник: Бонус-атаки",
				"Обратите внимание на шкалу действий слева!\n\nСверхспособность Сангинии добавила ключевые сущности:\n• [b]«Готовьтесь...»[/b] (AV 19) — сейчас немедленно продвинет действие Ленской на 100%!\n• Три [b]«Заселение!»[/b] (AV 20) — совершат 3 последовательных хода с бонус-атаками по всем врагам!\n\nНажмите [b]«В бой ➔»[/b], чтобы «Готовьтесь...» продвинуло Ленскую!",
				"✦ ОБУЧЕНИЕ: БОНУС-АТАКИ (6/7) ✦",
				true,
				"В бой ➔",
				func():
					if guide_overlay:
						guide_overlay.hide_pointer()
					battle_ui.battle_manager.remove_meta("tutorial_paused")
					var cur: CombatUnit = battle_ui.battle_manager.current_unit
					if cur != null and cur.is_ally and not cur.id.begins_with("sanguinia_") and battle_ui.battle_manager._waiting_for_player:
						battle_ui.battle_manager._waiting_for_player = false
						battle_ui.battle_manager._end_turn(cur)
					battle_ui.get_tree().create_timer(1.5).timeout.connect(func():
						if not is_instance_valid(battle_ui): return
						if is_tutorial and current_level_id == "training_followup" and tut_step == 6:
							var prep_found: CombatUnit = null
							for s in battle_ui.battle_manager.sanguinia_summons:
								if s != null and s.id == "sanguinia_prep":
									prep_found = s
									break
							if prep_found != null:
								battle_ui.battle_manager._execute_sanguinia_prep_turn(prep_found)
							for ally in battle_ui.battle_manager.allies:
								if ally.id == "lenskaya":
									battle_ui.battle_manager.current_unit = ally
									battle_ui.battle_manager._waiting_for_player = true
									break
							_run_step_tf(7, battle_ui)
					)
			)
			guide_overlay.point_at(battle_ui.action_bar)
		7:
			battle_ui.battle_manager.remove_meta("tutorial_paused")
			_lock_all_buttons(battle_ui, true)
			guide_overlay.set_dialog(
				"⚔ Наставник: Бонус-атаки",
				"Действие [b]Ленской[/b] продвинуто на 100%!\n\nПримените [b]Усиленный Навык Q[/b] на врага с «Особым гостем»!\n\nОн наложит статус [b]«Награда за голову»[/b]: при каждой из трёх атак «Заселения!» Ленская проведет [b]бонус-атаку[/b], активируя сокрушительное комбо!",
				"✦ ОБУЧЕНИЕ: БОНУС-АТАКИ (7/7) ✦",
				false
			)
			battle_ui.btn_skill.disabled = false
			guide_overlay.point_at(battle_ui.btn_skill)

static func _on_next_pressed(battle_ui: Control) -> void:
	if current_level_id == "level_1":
		match tut_step:
			1: _run_step_l1(2, battle_ui)
			4: _run_step_l1(5, battle_ui)
			5:
				if guide_overlay:
					guide_overlay.hide_pointer()
					guide_overlay.dialog_panel.hide()
				battle_ui.battle_manager.remove_meta("tutorial_paused")
			13:
				_finish_tutorial(battle_ui)

	elif current_level_id == "training_console":
		match tut_step:
			1: _run_step_tc(2, battle_ui)
			5: _finish_tutorial(battle_ui)

	elif current_level_id == "training_dot":
		match tut_step:
			1: _run_step_td(2, battle_ui)
			5: _finish_tutorial(battle_ui)

	elif current_level_id == "training_followup":
		match tut_step:
			1: _run_step_tf(2, battle_ui)
			6:
				if guide_overlay:
					guide_overlay.hide_pointer()
				battle_ui.battle_manager.remove_meta("tutorial_paused")
				var cur: CombatUnit = battle_ui.battle_manager.current_unit
				if cur != null and cur.is_ally and not cur.id.begins_with("sanguinia_") and battle_ui.battle_manager._waiting_for_player:
					battle_ui.battle_manager._waiting_for_player = false
					battle_ui.battle_manager._end_turn(cur)
				battle_ui.get_tree().create_timer(1.5).timeout.connect(func():
					if not is_instance_valid(battle_ui): return
					if is_tutorial and current_level_id == "training_followup" and tut_step == 6:
						var prep_found: CombatUnit = null
						for s in battle_ui.battle_manager.sanguinia_summons:
							if s != null and s.id == "sanguinia_prep":
								prep_found = s
								break
						if prep_found != null:
							battle_ui.battle_manager._execute_sanguinia_prep_turn(prep_found)
						for ally in battle_ui.battle_manager.allies:
							if ally.id == "lenskaya":
								battle_ui.battle_manager.current_unit = ally
								battle_ui.battle_manager._waiting_for_player = true
								break
						_run_step_tf(7, battle_ui)
				)

	elif current_level_id == "level_2":
		match tut_step:
			5:
				battle_ui.battle_manager.remove_meta("tutorial_paused")
				_run_step_l2(6, battle_ui)
			11:
				_finish_tutorial(battle_ui)

	elif current_level_id == "level_3":
		match tut_step:
			3:
				battle_ui.battle_manager.remove_meta("tutorial_paused")
				_run_step_l3(4, battle_ui)
			6:
				_run_step_l3(7, battle_ui)
			7:
				_finish_tutorial(battle_ui)

	elif current_level_id == "level_4":
		match tut_step:
			1:
				_run_step_l4(2, battle_ui)
			2:
				_finish_tutorial(battle_ui)

static func _finish_tutorial(battle_ui: Control) -> void:
	is_tutorial = false
	tut_step = 0
	battle_ui.battle_manager.remove_meta("tutorial_paused")
	if guide_overlay and is_instance_valid(guide_overlay):
		guide_overlay.queue_free()
		guide_overlay = null
	_lock_all_buttons(battle_ui, false)
	for unit in battle_ui._unit_panels:
		var panel: PanelContainer = battle_ui._unit_panels[unit]
		var vbox: VBoxContainer = panel.get_child(0)
		var target_btn: Button = vbox.get_node_or_null("TargetButton")
		if target_btn:
			target_btn.disabled = false
	if battle_ui.battle_manager.current_unit:
		battle_ui._update_action_buttons(battle_ui.battle_manager.current_unit)

	if current_level_id.begins_with("training_"):
		battle_ui.get_tree().create_timer(1.2).timeout.connect(func():
			if not is_instance_valid(battle_ui) or battle_ui.battle_manager == null:
				return
			for e in battle_ui.battle_manager.enemies:
				if e != null:
					e.remove_meta("min_hp_clamp")
					e.stats.hp = 0.0
			battle_ui.battle_manager._check_battle_end()
		)

static func is_ult_allowed_in_tutorial(unit_id: String) -> bool:
	if not is_tutorial:
		return true
	if current_level_id == "training_dot":
		return (tut_step == 4 and unit_id == "naama") or (tut_step == 5 and unit_id == "shoji")
	elif current_level_id == "training_console":
		return tut_step == 5 and unit_id == "sara_admin"
	elif current_level_id == "training_followup":
		return (tut_step == 4 and unit_id == "lenskaya") or (tut_step == 5 and unit_id == "sanguinia")
	elif current_level_id == "level_1":
		return (tut_step in [11, 12] and unit_id == "danill") or guide_overlay == null
	elif current_level_id == "level_2":
		return (tut_step >= 10 and unit_id == "vika") or guide_overlay == null
	return true

# --- 4. РЕАКЦИИ НА ДЕЙСТВИЯ ИГРОКА ---

static func on_turn_started(unit: CombatUnit, battle_ui: Control) -> void:
	if not is_tutorial: return
	
	if current_level_id == "level_1":
		if unit.is_ally:
			if tut_step == 5: _run_step_l1(6, battle_ui)
			elif tut_step == 7: _run_step_l1(8, battle_ui)
			elif tut_step == 12: _run_step_l1(13, battle_ui)

	elif current_level_id == "level_2":
		if unit.is_ally:
			if tut_step == 3 and unit.id == "danill": _run_step_l2(4, battle_ui)
			elif tut_step == 5 and unit.id == "vika": _run_step_l2(6, battle_ui)
			elif tut_step == 6 and unit.id == "danill": _run_step_l2(7, battle_ui)
			elif tut_step == 7 and unit.id == "vika": _run_step_l2(8, battle_ui)
			elif tut_step == 8 and unit.id == "danill": _run_step_l2(9, battle_ui)

	elif current_level_id == "level_3":
		if unit.is_ally:
			if tut_step == 4 and unit.id == "kaori":
				_run_step_l3(5, battle_ui)

	elif current_level_id == "training_console":
		if unit.is_ally:
			if tut_step == 2 and unit.id == "arseniy_admin":
				_run_step_tc(3, battle_ui)
			elif tut_step == 3 and unit.id == "isaac_admin":
				_run_step_tc(4, battle_ui)

	elif current_level_id == "training_dot":
		if unit.is_ally:
			if tut_step == 1 and unit.id == "shoji":
				_run_step_td(2, battle_ui)
			elif tut_step == 2 and unit.id == "jeff":
				_run_step_td(3, battle_ui)

	elif current_level_id == "training_followup":
		if unit.is_ally:
			if tut_step == 1 and unit.id == "sanguinia":
				_run_step_tf(2, battle_ui)
			elif tut_step == 2 and (unit.id == "jeff" or unit.id == "joan"):
				_run_step_tf(3, battle_ui)
			elif tut_step == 6 and unit.id == "lenskaya":
				_run_step_tf(7, battle_ui)

static func on_turn_ended(_unit: CombatUnit, _battle_ui: Control) -> void:
	if not is_tutorial: return

static func on_action_used(action_type: String, unit: CombatUnit, battle_ui: Control) -> void:
	if not is_tutorial: return

	if current_level_id == "training_console":
		if action_type == "skill_e" and tut_step == 4 and unit != null and unit.id == "isaac_admin":
			battle_ui.get_tree().create_timer(1.2).timeout.connect(func():
				if not is_instance_valid(battle_ui): return
				if is_tutorial and current_level_id == "training_console" and tut_step == 4:
					_run_step_tc(5, battle_ui)
			)
		elif action_type == "ultimate" and tut_step == 5 and unit != null and unit.id == "sara_admin":
			battle_ui.get_tree().create_timer(2.0).timeout.connect(func():
				if not is_instance_valid(battle_ui): return
				if is_tutorial and current_level_id == "training_console" and tut_step == 5:
					_finish_tutorial(battle_ui)
			)

	elif current_level_id == "training_dot":
		if action_type == "skill_e" and tut_step == 3 and unit != null and unit.id == "jeff":
			battle_ui.get_tree().create_timer(1.2).timeout.connect(func():
				if not is_instance_valid(battle_ui): return
				if is_tutorial and current_level_id == "training_dot" and tut_step == 3:
					_run_step_td(4, battle_ui)
			)
		elif action_type == "ultimate" and tut_step == 4 and unit != null and unit.id == "naama":
			battle_ui.get_tree().create_timer(1.2).timeout.connect(func():
				if not is_instance_valid(battle_ui): return
				if is_tutorial and current_level_id == "training_dot" and tut_step == 4:
					_run_step_td(5, battle_ui)
			)
		elif action_type == "ultimate" and tut_step == 5 and unit != null and unit.id == "shoji":
			battle_ui.get_tree().create_timer(2.0).timeout.connect(func():
				if not is_instance_valid(battle_ui): return
				if is_tutorial and current_level_id == "training_dot" and tut_step == 5:
					_finish_tutorial(battle_ui)
			)

	elif current_level_id == "training_followup":
		if action_type == "skill_q" and tut_step == 1 and unit != null and unit.id == "lenskaya":
			battle_ui.get_tree().create_timer(1.2).timeout.connect(func():
				if not is_instance_valid(battle_ui): return
				if is_tutorial and current_level_id == "training_followup" and tut_step == 1:
					_run_step_tf(2, battle_ui)
			)
		elif action_type == "skill_e" and tut_step == 2 and unit != null and unit.id == "sanguinia":
			var main_enemy: CombatUnit = battle_ui.battle_manager.enemies[1] if battle_ui.battle_manager.enemies.size() > 1 else battle_ui.battle_manager.enemies[0]
			if main_enemy != null:
				main_enemy.set_meta("sanguinia_special_guest_charges", 10)
				battle_ui.battle_manager.unit_updated.emit(main_enemy)
			battle_ui.get_tree().create_timer(1.2).timeout.connect(func():
				if not is_instance_valid(battle_ui): return
				if is_tutorial and current_level_id == "training_followup" and tut_step == 2:
					_run_step_tf(3, battle_ui)
			)
		elif action_type == "basic" and tut_step == 3 and unit != null and (unit.id == "jeff" or unit.id == "joan"):
			battle_ui.get_tree().create_timer(1.8).timeout.connect(func():
				if not is_instance_valid(battle_ui): return
				if is_tutorial and current_level_id == "training_followup" and tut_step == 3:
					_run_step_tf(4, battle_ui)
			)
		elif action_type == "ultimate" and tut_step == 4 and unit != null and unit.id == "lenskaya":
			battle_ui.get_tree().create_timer(1.2).timeout.connect(func():
				if not is_instance_valid(battle_ui): return
				if is_tutorial and current_level_id == "training_followup" and tut_step == 4:
					_run_step_tf(5, battle_ui)
			)
		elif action_type == "ultimate" and tut_step == 5 and unit != null and unit.id == "sanguinia":
			battle_ui.get_tree().create_timer(1.2).timeout.connect(func():
				if not is_instance_valid(battle_ui): return
				if is_tutorial and current_level_id == "training_followup" and tut_step == 5:
					_run_step_tf(6, battle_ui)
			)
		elif action_type == "skill_q" and tut_step == 7 and unit != null and unit.id == "lenskaya":
			guide_overlay.hide_pointer()
			for e in battle_ui.battle_manager.enemies:
				if e != null:
					e.remove_meta("min_hp_clamp")
					e.stats.hp = minf(e.stats.hp, 25000.0)
			guide_overlay.set_dialog(
				"⚔ Наставник: Бонус-атаки",
				"Комбо активировано!\n\nСмотрите, как 3 волны [b]«Заселения!»[/b] наносят удары и вызывают непрерывную серию [b]бонус-атак Ленской[/b]!",
				"✦ ОБУЧЕНИЕ: БОНУС-АТАКИ (ФИНАЛ) ✦",
				false
			)
			battle_ui.get_tree().create_timer(4.5).timeout.connect(func():
				if not is_instance_valid(battle_ui): return
				if is_tutorial and current_level_id == "training_followup" and tut_step == 7:
					_finish_tutorial(battle_ui)
			)

static func on_action_pressed(action_type: String, battle_ui: Control) -> void:
	if not is_tutorial: return
	
	if current_level_id == "level_1":
		if action_type == "basic" and tut_step == 2:
			_run_step_l1(3, battle_ui)
		elif action_type == "basic_target_selected" and tut_step == 3:
			_run_step_l1(4, battle_ui)
		elif action_type == "skill_q" and tut_step == 6:
			_run_step_l1(7, battle_ui)
		elif action_type == "skill_q_target_selected" and tut_step == 7:
			_run_step_l1(8, battle_ui)
		elif action_type == "skill_e" and tut_step == 8:
			_run_step_l1(9, battle_ui)
		elif action_type == "inspect_open" and tut_step == 9:
			_run_step_l1(10, battle_ui)
		elif action_type == "inspect_close" and tut_step == 10:
			_run_step_l1(11, battle_ui)
		elif action_type == "ult_card" and tut_step == 11:
			_run_step_l1(12, battle_ui)
		elif action_type == "ult_target_selected" and tut_step == 12:
			_run_step_l1(13, battle_ui)

	elif current_level_id == "level_2":
		if action_type == "inspect_open" and tut_step == 1:
			_run_step_l2(2, battle_ui)
		elif action_type == "inspect_close" and tut_step == 2:
			_run_step_l2(3, battle_ui)
		elif action_type == "basic" and tut_step == 3:
			var target_enemy: CombatUnit = battle_ui.battle_manager.enemies[0]
			_unlock_target_only(battle_ui, target_enemy)
		elif action_type == "basic_target_selected" and tut_step == 3:
			pass
		elif action_type == "basic" and tut_step == 4:
			var target_enemy: CombatUnit = battle_ui.battle_manager.enemies[0]
			_unlock_target_only(battle_ui, target_enemy)
		elif action_type == "basic_target_selected" and tut_step == 4:
			_run_step_l2(5, battle_ui)
		elif action_type == "skill_e" and tut_step == 6:
			pass
		elif action_type == "skill_q" and tut_step == 7:
			var vika_unit: CombatUnit = battle_ui.battle_manager.allies[0]
			_unlock_target_only(battle_ui, vika_unit)
		elif action_type == "skill_q_target_selected" and tut_step == 7:
			pass
		elif action_type == "basic" and tut_step == 8:
			var target_enemy: CombatUnit = battle_ui.battle_manager.enemies[0]
			_unlock_target_only(battle_ui, target_enemy)
		elif action_type == "basic_target_selected" and tut_step == 8:
			pass
		elif action_type == "skill_e" and tut_step == 9:
			_run_step_l2(10, battle_ui)
		elif action_type == "ult_card" and tut_step == 10:
			_run_step_l2(11, battle_ui)

	elif current_level_id == "level_3":
		if action_type == "factions_toggle" and tut_step == 1:
			_run_step_l3(2, battle_ui)
		elif action_type == "factions_toggle" and tut_step == 2:
			_run_step_l3(3, battle_ui)
		elif action_type == "basic" and tut_step == 4:
			var elite = battle_ui.battle_manager.enemies[0]
			_unlock_target_only(battle_ui, elite)
		elif action_type == "basic_target_selected" and tut_step == 4:
			battle_ui.get_tree().create_timer(0.6).timeout.connect(func():
				if is_tutorial and current_level_id == "level_3" and tut_step == 4:
					_run_step_l3(5, battle_ui)
			)
		elif (action_type == "basic" or action_type == "enhanced_basic") and tut_step == 5:
			var elite = battle_ui.battle_manager.enemies[0]
			_unlock_target_only(battle_ui, elite)
		elif (action_type == "basic_target_selected" or action_type == "enhanced_basic_target_selected") and tut_step == 5:
			battle_ui.get_tree().create_timer(0.7).timeout.connect(func():
				if is_tutorial and current_level_id == "level_3" and tut_step == 5:
					_run_step_l3(6, battle_ui)
			)

	elif current_level_id == "training_console":
		if action_type == "skill_q" and tut_step == 2:
			guide_overlay.set_dialog(
				"💻 Наставник: Консоль",
				"Подтвердите активацию [b]Навыка Q[/b] Сары!\n\nНажмите ещё раз на кнопку Навыка Q (или на карточку Сары), чтобы активировать «Среду разработки».",
				"✦ ПОДТВЕРЖДЕНИЕ НАВЫКА ✦",
				false
			)
			battle_ui.btn_skill.disabled = false
			guide_overlay.point_at(battle_ui.btn_skill)
		elif action_type == "skill_q" and tut_step == 3:
			var target_enemy: CombatUnit = battle_ui.battle_manager.enemies[0]
			_unlock_target_only(battle_ui, target_enemy)
			guide_overlay.set_dialog(
				"💻 Наставник: Консоль",
				"Выберите противника, чтобы атаковать [b]Навыком Q[/b] Арсения и наложить дебаффы!",
				"✦ ВЫБОР ЦЕЛИ ✦",
				false
			)
		elif action_type == "skill_e" and tut_step == 4:
			var target_enemy: CombatUnit = battle_ui.battle_manager.enemies[0]
			_unlock_target_only(battle_ui, target_enemy)
			guide_overlay.set_dialog(
				"💻 Наставник: Консоль",
				"Выберите противника для нанесения Бинарного урона [b]Навыком E[/b] Айзека!",
				"✦ ВЫБОР ЦЕЛИ ✦",
				false
			)
		elif action_type == "ult_card" and tut_step == 5:
			guide_overlay.set_dialog(
				"💻 Наставник: Консоль",
				"Подтвердите активацию Сверхспособности на карточке Сары, чтобы союзники Консоли одновременно использовали свои Навыки E!",
				"✦ ПОДТВЕРЖДЕНИЕ СВЕРХСПОСОБНОСТИ ✦",
				false
			)
			_unlock_card_button(battle_ui, "sara_admin", "UltButtonOnCard")

	elif current_level_id == "training_dot":
		var center_enemy: CombatUnit = battle_ui.battle_manager.enemies[1] if battle_ui.battle_manager.enemies.size() > 1 else battle_ui.battle_manager.enemies[0]
		if action_type == "skill_q" and tut_step == 1:
			_unlock_target_only(battle_ui, center_enemy)
			guide_overlay.set_dialog(
				"☣ Наставник: ДоТ",
				"Выберите противника для [b]Навыка Q[/b] Наамы, чтобы наложить стаки Опьянения!",
				"✦ ВЫБОР ЦЕЛИ ✦",
				false
			)
		elif action_type == "skill_q" and tut_step == 2:
			_unlock_target_only(battle_ui, center_enemy)
			guide_overlay.set_dialog(
				"☣ Наставник: ДоТ",
				"Выберите цель для [b]Навыка Q[/b] Сёдзи, чтобы взорвать накопленные ДоТы прямо сейчас!",
				"✦ ВЫБОР ЦЕЛИ ✦",
				false
			)
		elif action_type == "skill_e" and tut_step == 3:
			_unlock_target_only(battle_ui, center_enemy)
			guide_overlay.set_dialog(
				"☣ Наставник: ДоТ",
				"Выберите противников для [b]Навыка E[/b] Джеффа, чтобы наложить «Бассы! Слушай!» сразу на 3 врагов!",
				"✦ ВЫБОР ЦЕЛИ ✦",
				false
			)
		elif action_type == "ult_card" and tut_step == 4:
			guide_overlay.set_dialog(
				"☣ Наставник: ДоТ",
				"Подтвердите активацию Сверхспособности на карточке Наамы, чтобы стаки Опьянения не сбросились в ход врага!",
				"✦ ПОДТВЕРЖДЕНИЕ СВЕРХСПОСОБНОСТИ ✦",
				false
			)
			_unlock_card_button(battle_ui, "naama", "UltButtonOnCard")
		elif action_type == "ult_card" and tut_step == 5:
			guide_overlay.set_dialog(
				"☣ Наставник: ДоТ",
				"Подтвердите активацию Сверхспособности на карточке Сёдзи для тотального подрыва ДоТов со 100% эффективностью!",
				"✦ ПОДТВЕРЖДЕНИЕ СВЕРХСПОСОБНОСТИ ✦",
				false
			)
			_unlock_card_button(battle_ui, "shoji", "UltButtonOnCard")

	elif current_level_id == "training_followup":
		var main_enemy: CombatUnit = battle_ui.battle_manager.enemies[1] if battle_ui.battle_manager.enemies.size() > 1 else battle_ui.battle_manager.enemies[0]
		if action_type == "skill_q" and tut_step == 1:
			_unlock_target_only(battle_ui, main_enemy)
			battle_ui.btn_skill.disabled = false
			guide_overlay.set_dialog(
				"⚔ Наставник: Бонус-атаки",
				"Групповая атака! Нажмите на врага или кнопку Навыка Q ещё раз, чтобы подтвердить удар по всем противникам!",
				"✦ ПОДТВЕРЖДЕНИЕ АТАКИ ✦",
				false
			)
		elif action_type == "skill_e" and tut_step == 2:
			_unlock_target_only(battle_ui, main_enemy)
			guide_overlay.set_dialog(
				"⚔ Наставник: Бонус-атаки",
				"Выберите противника для [b]Навыка E[/b] Сангинии, чтобы наложить статус «Особый гость»!",
				"✦ ВЫБОР ЦЕЛИ ✦",
				false
			)
		elif action_type == "basic" and tut_step == 3:
			_unlock_target_only(battle_ui, main_enemy)
			guide_overlay.set_dialog(
				"⚔ Наставник: Бонус-атаки",
				"Выберите цель с «Особым гостем» для [b]Базовой атаки[/b] Джеффа! Заряды статуса снизятся с 10 до 9, и Сангиния проведет [b]бонус-атаку[/b]!",
				"✦ ВЫБОР ЦЕЛИ ✦",
				false
			)
		elif action_type == "ult_card" and tut_step == 4:
			guide_overlay.set_dialog(
				"⚔ Наставник: Бонус-атаки",
				"Подтвердите активацию Сверхспособности на карточке Ленской, чтобы перейти в стойку «Жало»!",
				"✦ ПОДТВЕРЖДЕНИЕ СВЕРХСПОСОБНОСТИ ✦",
				false
			)
			_unlock_card_button(battle_ui, "lenskaya", "UltButtonOnCard")
		elif action_type == "ult_card" and tut_step == 5:
			guide_overlay.set_dialog(
				"⚔ Наставник: Бонус-атаки",
				"Подтвердите активацию Сверхспособности на карточке Сангинии [b]«Заселение!»[/b]!",
				"✦ ПОДТВЕРЖДЕНИЕ СВЕРХСПОСОБНОСТИ ✦",
				false
			)
			_unlock_card_button(battle_ui, "sanguinia", "UltButtonOnCard")
		elif action_type == "skill_q" and tut_step == 7:
			_unlock_target_only(battle_ui, main_enemy)
			guide_overlay.set_dialog(
				"⚔ Наставник: Бонус-атаки",
				"Выберите центрального противника с «Особым гостем», чтобы наложить статус [b]«Награда за голову»[/b]!",
				"✦ ВЫБОР ЦЕЛИ ✦",
				false
			)

# Реакция на пробитие стойкости (принимает любой Узел без ошибок типизации)
static func on_toughness_broken(caller_node = null) -> void:
	if is_tutorial and current_level_id == "level_3" and (tut_step == 5 or tut_step == 6):
		var battle_ui: Control = null
		if caller_node is Control:
			battle_ui = caller_node
		elif caller_node is Node and caller_node.get_parent() is Control:
			battle_ui = caller_node.get_parent() as Control
			
		if battle_ui:
			_run_step_l3(6, battle_ui)

# --- 5. ВЫДАЧА НАГРАД ПРИ ПОБЕДЕ ---

static func on_battle_ended(victory: bool, bm: BattleManager = null) -> void:
	if victory and current_level_id.begins_with("training_"):
		TeamConfig.complete_squad_tutorial(current_level_id)
		TeamConfig.save_game()
		if bm != null:
			bm.log_message("🎉 Обучение отряда завершено! Награда доступна в меню «Помощь» (раздел «Обучение»).")
		return

	if victory and (current_level_id.begins_with("dungeon_") or current_level_id.begins_with("planar_")):
		TeamConfig.record_daily_quest_progress(DailyQuestManager.TASK_DUNGEONS, 1)
		var drops: Array[Dictionary] = []
		if TeamConfig.has_meta("tutorial_dungeon_academy"):
			TeamConfig.remove_meta("tutorial_dungeon_academy")
			drops = RelicSystem.generate_tutorial_drops()
			TeamConfig.add_relic_shards(30)
		else:
			drops = RelicSystem.generate_dungeon_drops(current_level_id, TeamConfig.current_level_progress)
		for r in drops:
			TeamConfig.add_relic(r)
		TeamConfig.save_game()
		TeamConfig.set_meta("pending_relic_drops", drops)
		if bm != null:
			bm.log_message("🎉 Победа в Подземелье! Получено %d реликвий." % drops.size())
		return

	if victory and current_level_id.begins_with("level_"):
		TeamConfig.record_daily_quest_progress(DailyQuestManager.TASK_CAMPAIGN_OR_ASSIMILATION, 1)
		# Узнаем точное число циклов из текущего боя
		var cycles := 1
		if bm != null:
			cycles = bm.get_current_cycles()
		
		# Внутри on_battle_ended() в level_manager.gd:
		match current_level_id:
			"level_1":
				if not "level_1" in TeamConfig.completed_levels:
					TeamConfig.completed_levels.append("level_1")
					TeamConfig.coins += 150
				if TeamConfig.current_level_progress < 2: TeamConfig.current_level_progress = 2
			"level_2":
				if not "level_2" in TeamConfig.completed_levels:
					TeamConfig.completed_levels.append("level_2")
					TeamConfig.coins += 200
					if not "danill" in TeamConfig.unlocked_characters: TeamConfig.unlocked_characters.append("danill")
				if TeamConfig.current_level_progress < 3: TeamConfig.current_level_progress = 3
			"level_3":
				if not "level_3" in TeamConfig.completed_levels:
					TeamConfig.completed_levels.append("level_3")
					TeamConfig.coins += 250
					if not "kaori" in TeamConfig.unlocked_characters: TeamConfig.unlocked_characters.append("kaori")
				if TeamConfig.current_level_progress < 4: TeamConfig.current_level_progress = 4
			"level_4":
				if not "level_4" in TeamConfig.completed_levels:
					TeamConfig.completed_levels.append("level_4")
					TeamConfig.coins += 300
				if TeamConfig.current_level_progress < 5: TeamConfig.current_level_progress = 5
			"level_5":
				if not "level_5" in TeamConfig.completed_levels:
					TeamConfig.completed_levels.append("level_5")
					TeamConfig.shine += 10
					TeamConfig.set_meta("show_level_5_reward", true)
				if TeamConfig.current_level_progress < 6: TeamConfig.current_level_progress = 6
			"level_6":
				if not "level_6" in TeamConfig.completed_levels:
					TeamConfig.completed_levels.append("level_6")
					TeamConfig.coins += 300
				if TeamConfig.current_level_progress < 7: TeamConfig.current_level_progress = 7
			"level_7":
				_process_star_rewards("level_7", cycles, 9, 11, 16, 2, 8)
			"level_8":
				_process_star_rewards("level_8", cycles, 6, 9, 13, 3, 9)
				if not "level_8_relic_notified" in TeamConfig.completed_levels and cycles <= 13:
					TeamConfig.completed_levels.append("level_8_relic_notified")
					TeamConfig.set_meta("show_level_8_relic_unlock_popup", true)
			"level_9":
				_process_star_rewards("level_9", cycles, 7, 9, 13, 0, 10)
			"level_10":
				_process_star_rewards("level_10", cycles, 9, 11, 13, 10, 11) # Единая функция!
			"level_11":
				_process_star_rewards("level_11", cycles, 5, 8, 12, 1, 12)
			"level_12":
				_process_star_rewards("level_12", cycles, 8, 12, 14, 1, 13)
			"level_13":
				_process_star_rewards("level_13", cycles, 6, 9, 14, 2, 14)
			"level_14":
				_process_star_rewards("level_14", cycles, 7, 10, 15, 2, 15)
			"level_15":
				_process_star_rewards("level_15", cycles, 8, 11, 15, 6, 16)
			"level_16":
				_process_star_rewards("level_16", cycles, 7, 10, 14, 2, 17)
			"level_17":
				_process_star_rewards("level_17", cycles, 7, 10, 14, 2, 18)
			"level_18":
				_process_star_rewards("level_18", cycles, 8, 11, 15, 3, 19)
			"level_19":
				_process_star_rewards("level_19", cycles, 8, 11, 15, 3, 20)
			"level_20":
				_process_star_rewards("level_20", cycles, 10, 14, 18, 8, 21)
			"level_21":
				_process_star_rewards("level_21", cycles, 7, 10, 14, 2, 22)
			"level_22":
				_process_star_rewards("level_22", cycles, 7, 10, 14, 2, 23)
			"level_23":
				_process_star_rewards("level_23", cycles, 8, 11, 15, 3, 24)
			"level_24":
				_process_star_rewards("level_24", cycles, 8, 11, 15, 3, 25)
			"level_25":
				_process_star_rewards("level_25", cycles, 9, 13, 17, 8, 26)
				if not "level_25_bonus" in TeamConfig.completed_levels and cycles <= 17:
					TeamConfig.completed_levels.append("level_25_bonus")
					TeamConfig.coins += 500
			"level_26":
				_process_star_rewards("level_26", cycles, 8, 11, 15, 4, 27)
			"level_27":
				_process_star_rewards("level_27", cycles, 8, 12, 16, 4, 28)
			"level_28":
				_process_star_rewards("level_28", cycles, 8, 12, 16, 5, 29)
			"level_29":
				_process_star_rewards("level_29", cycles, 9, 13, 17, 6, 30)
			"level_30":
				_process_star_rewards("level_30", cycles, 11, 15, 19, 12, 31)
				if not "level_30_bonus" in TeamConfig.completed_levels and cycles <= 19:
					TeamConfig.completed_levels.append("level_30_bonus")
					TeamConfig.coins += 1000
			"level_31":
				_process_star_rewards("level_31", cycles, 8, 11, 15, 4, 32)
			"level_32":
				_process_star_rewards("level_32", cycles, 8, 11, 15, 4, 33)
			"level_33":
				_process_star_rewards("level_33", cycles, 8, 12, 16, 5, 34)
			"level_34":
				_process_star_rewards("level_34", cycles, 9, 12, 16, 5, 35)
			"level_35":
				_process_star_rewards("level_35", cycles, 9, 13, 17, 8, 36)
				if not "level_35_bonus" in TeamConfig.completed_levels and cycles <= 17:
					TeamConfig.completed_levels.append("level_35_bonus")
					TeamConfig.coins += 500
			"level_36":
				_process_star_rewards("level_36", cycles, 8, 12, 16, 5, 37)
			"level_37":
				_process_star_rewards("level_37", cycles, 8, 12, 16, 5, 38)
			"level_38":
				_process_star_rewards("level_38", cycles, 9, 13, 17, 6, 39)
			"level_39":
				_process_star_rewards("level_39", cycles, 9, 13, 17, 6, 40)
			"level_40":
				_process_star_rewards("level_40", cycles, 11, 15, 19, 12, 41)
				if not "level_40_bonus" in TeamConfig.completed_levels and cycles <= 19:
					TeamConfig.completed_levels.append("level_40_bonus")
					TeamConfig.coins += 1000
			"level_41":
				_process_star_rewards("level_41", cycles, 8, 11, 15, 3, 42)
			"level_42":
				_process_star_rewards("level_42", cycles, 8, 11, 15, 3, 43)
			"level_43":
				_process_star_rewards("level_43", cycles, 8, 12, 16, 3, 44)
			"level_44":
				_process_star_rewards("level_44", cycles, 9, 12, 16, 5, 45)
			"level_45":
				_process_star_rewards("level_45", cycles, 9, 13, 17, 7, 46)
				if not "level_45_bonus" in TeamConfig.completed_levels and cycles <= 17:
					TeamConfig.completed_levels.append("level_45_bonus")
					TeamConfig.coins += 500
			"level_46":
				_process_star_rewards("level_46", cycles, 9, 13, 17, 3, 47)
			"level_47":
				_process_star_rewards("level_47", cycles, 9, 13, 17, 5, 48)
			"level_48":
				_process_star_rewards("level_48", cycles, 9, 13, 17, 5, 49)
			"level_49":
				_process_star_rewards("level_49", cycles, 10, 14, 18, 5, 50)
			"level_50":
				_process_star_rewards("level_50", cycles, 7, 10, 14, 10, 51)
				if not "level_50_bonus" in TeamConfig.completed_levels and cycles <= 14:
					TeamConfig.completed_levels.append("level_50_bonus")
					TeamConfig.coins += 1500
			"level_51":
				_process_star_rewards("level_51", cycles, 5, 8, 10, 3, 52)
			"level_52":
				_process_star_rewards("level_52", cycles, 5, 8, 10, 3, 53)
			"level_53":
				_process_star_rewards("level_53", cycles, 5, 8, 10, 3, 54)
			"level_54":
				_process_star_rewards("level_54", cycles, 5, 8, 10, 5, 55)
			"level_55":
				_process_star_rewards("level_55", cycles, 7, 10, 14, 7, 56)
				if not "level_55_bonus" in TeamConfig.completed_levels and cycles <= 14:
					TeamConfig.completed_levels.append("level_55_bonus")
					TeamConfig.coins += 1000
			"level_56":
				_process_star_rewards("level_56", cycles, 5, 8, 10, 5, 57)
			"level_57":
				_process_star_rewards("level_57", cycles, 5, 8, 10, 5, 58)
			"level_58":
				_process_star_rewards("level_58", cycles, 8, 12, 16, 10, 59)
				if not "level_58_bonus" in TeamConfig.completed_levels and cycles <= 16:
					TeamConfig.completed_levels.append("level_58_bonus")
					TeamConfig.coins += 1500
			"level_59":
				_process_star_rewards("level_59", cycles, 5, 8, 10, 7, 60)
			"level_60":
				_process_star_rewards("level_60", cycles, 10, 14, 18, 15, 61)
				if not "level_60_bonus" in TeamConfig.completed_levels and cycles <= 18:
					TeamConfig.completed_levels.append("level_60_bonus")
					TeamConfig.coins += 3000
			"level_61":
				_process_star_rewards("level_61", cycles, 5, 8, 10, 3, 62)
			"level_62":
				_process_star_rewards("level_62", cycles, 5, 8, 10, 3, 63)
			"level_63":
				_process_star_rewards("level_63", cycles, 5, 8, 10, 3, 64)
			"level_64":
				_process_star_rewards("level_64", cycles, 5, 8, 10, 5, 65)
			"level_65":
				_process_star_rewards("level_65", cycles, 7, 10, 14, 7, 66)
				if not "level_65_bonus" in TeamConfig.completed_levels and cycles <= 14:
					TeamConfig.completed_levels.append("level_65_bonus")
					TeamConfig.coins += 1000
			"level_66":
				_process_star_rewards("level_66", cycles, 5, 8, 10, 5, 67)
			"level_67":
				_process_star_rewards("level_67", cycles, 5, 8, 10, 5, 68)
			"level_68":
				_process_star_rewards("level_68", cycles, 8, 12, 16, 10, 69)
				if not "level_68_bonus" in TeamConfig.completed_levels and cycles <= 16:
					TeamConfig.completed_levels.append("level_68_bonus")
					TeamConfig.coins += 1500
			"level_69":
				_process_star_rewards("level_69", cycles, 5, 8, 10, 7, 70)
			"level_70":
				_process_star_rewards("level_70", cycles, 10, 14, 18, 15, 71)
				if not "level_70_bonus" in TeamConfig.completed_levels and cycles <= 18:
					TeamConfig.completed_levels.append("level_70_bonus")
					TeamConfig.coins += 3000
			"level_71":
				_process_star_rewards("level_71", cycles, 5, 8, 10, 3, 72)
			"level_72":
				_process_star_rewards("level_72", cycles, 5, 8, 10, 3, 73)
			"level_73":
				_process_star_rewards("level_73", cycles, 5, 8, 10, 3, 74)
			"level_74":
				_process_star_rewards("level_74", cycles, 5, 8, 10, 5, 75)
			"level_75":
				_process_star_rewards("level_75", cycles, 8, 11, 15, 7, 76)
				if not "level_75_bonus" in TeamConfig.completed_levels and cycles <= 15:
					TeamConfig.completed_levels.append("level_75_bonus")
					TeamConfig.coins += 1000
			"level_76":
				_process_star_rewards("level_76", cycles, 5, 8, 10, 5, 77)
			"level_77":
				_process_star_rewards("level_77", cycles, 5, 8, 10, 5, 78)
			"level_78":
				_process_star_rewards("level_78", cycles, 8, 12, 16, 10, 79)
				if not "level_78_bonus" in TeamConfig.completed_levels and cycles <= 16:
					TeamConfig.completed_levels.append("level_78_bonus")
					TeamConfig.coins += 1500
			"level_79":
				_process_star_rewards("level_79", cycles, 5, 8, 10, 7, 80)
			"level_80":
				_process_star_rewards("level_80", cycles, 10, 14, 18, 15, 81)
				if not "level_80_bonus" in TeamConfig.completed_levels and cycles <= 18:
					TeamConfig.completed_levels.append("level_80_bonus")
					TeamConfig.coins += 3000
			"level_81":
				_process_star_rewards("level_81", cycles, 5, 8, 10, 3, 82)
			"level_82":
				_process_star_rewards("level_82", cycles, 5, 8, 10, 3, 83)
			"level_83":
				_process_star_rewards("level_83", cycles, 5, 8, 10, 3, 84)
			"level_84":
				_process_star_rewards("level_84", cycles, 5, 8, 10, 5, 85)
			"level_85":
				_process_star_rewards("level_85", cycles, 8, 11, 15, 7, 86)
				if not "level_85_bonus" in TeamConfig.completed_levels and cycles <= 15:
					TeamConfig.completed_levels.append("level_85_bonus")
					TeamConfig.coins += 1000
			"level_86":
				_process_star_rewards("level_86", cycles, 5, 8, 10, 5, 87)
			"level_87":
				_process_star_rewards("level_87", cycles, 5, 8, 10, 5, 88)
			"level_88":
				_process_star_rewards("level_88", cycles, 8, 12, 16, 10, 89)
				if not "level_88_bonus" in TeamConfig.completed_levels and cycles <= 16:
					TeamConfig.completed_levels.append("level_88_bonus")
					TeamConfig.coins += 1500
			"level_89":
				_process_star_rewards("level_89", cycles, 5, 8, 10, 7, 90)
			"level_90":
				_process_star_rewards("level_90", cycles, 10, 14, 18, 15, 91)
				if not "level_90_bonus" in TeamConfig.completed_levels and cycles <= 18:
					TeamConfig.completed_levels.append("level_90_bonus")
					TeamConfig.coins += 3000
			"level_91":
				_process_star_rewards("level_91", cycles, 5, 8, 10, 3, 92)
			"level_92":
				_process_star_rewards("level_92", cycles, 5, 8, 10, 3, 93)
			"level_93":
				_process_star_rewards("level_93", cycles, 5, 8, 10, 3, 94)
			"level_94":
				_process_star_rewards("level_94", cycles, 5, 8, 10, 5, 95)
			"level_95":
				_process_star_rewards("level_95", cycles, 8, 11, 15, 8, 96)
				if not "level_95_bonus" in TeamConfig.completed_levels and cycles <= 15:
					TeamConfig.completed_levels.append("level_95_bonus")
					TeamConfig.coins += 1200
			"level_96":
				_process_star_rewards("level_96", cycles, 5, 8, 10, 5, 97)
			"level_97":
				_process_star_rewards("level_97", cycles, 5, 8, 10, 5, 98)
			"level_98":
				_process_star_rewards("level_98", cycles, 8, 12, 16, 10, 99)
				if not "level_98_bonus" in TeamConfig.completed_levels and cycles <= 16:
					TeamConfig.completed_levels.append("level_98_bonus")
					TeamConfig.coins += 1800
			"level_99":
				_process_star_rewards("level_99", cycles, 5, 8, 10, 7, 100)
			"level_100":
				_process_star_rewards("level_100", cycles, 10, 14, 18, 20, 101)
				if not "level_100_bonus" in TeamConfig.completed_levels and cycles <= 18:
					TeamConfig.completed_levels.append("level_100_bonus")
					TeamConfig.coins += 4000
		TeamConfig.save_game()

# Расчет звёзд с зачислением разницы наград при перепрохождении на лучший результат
static func _process_star_rewards(level_id: String, cycles: int, c3: int, c2: int, c1: int, shine_bonus: int, next_prog: int) -> void:
	var new_stars := 0
	if cycles <= c3: new_stars = 3
	elif cycles <= c2: new_stars = 2
	elif cycles <= c1: new_stars = 1
	
	if new_stars > 0:
		var old_stars: int = int(TeamConfig.level_stars.get(level_id, 0))
		
		# Если получен новый рекорд по звездам
		if new_stars > old_stars:
			var added_stars := new_stars - old_stars
			TeamConfig.coins += added_stars * 50 # Доначисляем по 50 монет за каждую новую звезду!
			
			# Если 3 звезды выбиты впервые -> выдаем ивентовый бонус Блеска Свечения!
			if new_stars == 3 and old_stars < 3 and shine_bonus > 0:
				TeamConfig.shine += shine_bonus
				
			TeamConfig.level_stars[level_id] = new_stars
			
			if not level_id in TeamConfig.completed_levels:
				TeamConfig.completed_levels.append(level_id)
				
		if TeamConfig.current_level_progress < next_prog:
			TeamConfig.current_level_progress = next_prog

## Админ-скип (Режим разработчика): автоматически проходит все уровни 1..target_level на 3★ с полными наградами
static func admin_skip_to_level(target_level: int) -> Dictionary:
	var clamped_target: int = clampi(target_level, 1, 100)
	var coins_before: int = TeamConfig.coins
	var shine_before: int = TeamConfig.shine
	var stars_before: int = TeamConfig.get_total_stars()
	var chars_before: Array[String] = TeamConfig.unlocked_characters.duplicate()
	var levels_newly_cleared: int = 0

	for lvl in range(1, clamped_target + 1):
		var lvl_id := "level_%d" % lvl
		var was_completed: bool = lvl_id in TeamConfig.completed_levels
		var old_stars: int = int(TeamConfig.level_stars.get(lvl_id, 0))
		match lvl:
			1:
				if not "level_1" in TeamConfig.completed_levels:
					TeamConfig.completed_levels.append("level_1")
					TeamConfig.coins += 150
				if TeamConfig.current_level_progress < 2: TeamConfig.current_level_progress = 2
			2:
				if not "level_2" in TeamConfig.completed_levels:
					TeamConfig.completed_levels.append("level_2")
					TeamConfig.coins += 200
					if not "danill" in TeamConfig.unlocked_characters: TeamConfig.unlocked_characters.append("danill")
				if TeamConfig.current_level_progress < 3: TeamConfig.current_level_progress = 3
			3:
				if not "level_3" in TeamConfig.completed_levels:
					TeamConfig.completed_levels.append("level_3")
					TeamConfig.coins += 250
					if not "kaori" in TeamConfig.unlocked_characters: TeamConfig.unlocked_characters.append("kaori")
				if TeamConfig.current_level_progress < 4: TeamConfig.current_level_progress = 4
			4:
				if not "level_4" in TeamConfig.completed_levels:
					TeamConfig.completed_levels.append("level_4")
					TeamConfig.coins += 300
				if TeamConfig.current_level_progress < 5: TeamConfig.current_level_progress = 5
			5:
				if not "level_5" in TeamConfig.completed_levels:
					TeamConfig.completed_levels.append("level_5")
					TeamConfig.shine += 10
				if TeamConfig.current_level_progress < 6: TeamConfig.current_level_progress = 6
			6:
				if not "level_6" in TeamConfig.completed_levels:
					TeamConfig.completed_levels.append("level_6")
					TeamConfig.coins += 300
				if TeamConfig.current_level_progress < 7: TeamConfig.current_level_progress = 7
			7: _process_star_rewards("level_7", 1, 9, 11, 16, 2, 8)
			8:
				_process_star_rewards("level_8", 1, 6, 9, 13, 3, 9)
				if not "level_8_relic_notified" in TeamConfig.completed_levels:
					TeamConfig.completed_levels.append("level_8_relic_notified")
			9: _process_star_rewards("level_9", 1, 7, 9, 13, 0, 10)
			10: _process_star_rewards("level_10", 1, 9, 11, 13, 10, 11)
			11: _process_star_rewards("level_11", 1, 5, 8, 12, 1, 12)
			12: _process_star_rewards("level_12", 1, 8, 12, 14, 1, 13)
			13: _process_star_rewards("level_13", 1, 6, 9, 14, 2, 14)
			14: _process_star_rewards("level_14", 1, 7, 10, 15, 2, 15)
			15: _process_star_rewards("level_15", 1, 8, 11, 15, 6, 16)
			16: _process_star_rewards("level_16", 1, 7, 10, 14, 2, 17)
			17: _process_star_rewards("level_17", 1, 7, 10, 14, 2, 18)
			18: _process_star_rewards("level_18", 1, 8, 11, 15, 3, 19)
			19: _process_star_rewards("level_19", 1, 8, 11, 15, 3, 20)
			20: _process_star_rewards("level_20", 1, 10, 14, 18, 8, 21)
			21: _process_star_rewards("level_21", 1, 7, 10, 14, 2, 22)
			22: _process_star_rewards("level_22", 1, 7, 10, 14, 2, 23)
			23: _process_star_rewards("level_23", 1, 8, 11, 15, 3, 24)
			24: _process_star_rewards("level_24", 1, 8, 11, 15, 3, 25)
			25:
				_process_star_rewards("level_25", 1, 9, 13, 17, 8, 26)
				if not "level_25_bonus" in TeamConfig.completed_levels:
					TeamConfig.completed_levels.append("level_25_bonus")
					TeamConfig.coins += 500
			26: _process_star_rewards("level_26", 1, 8, 11, 15, 4, 27)
			27: _process_star_rewards("level_27", 1, 8, 12, 16, 4, 28)
			28: _process_star_rewards("level_28", 1, 8, 12, 16, 5, 29)
			29: _process_star_rewards("level_29", 1, 9, 13, 17, 6, 30)
			30:
				_process_star_rewards("level_30", 1, 11, 15, 19, 12, 31)
				if not "level_30_bonus" in TeamConfig.completed_levels:
					TeamConfig.completed_levels.append("level_30_bonus")
					TeamConfig.coins += 1000
			31: _process_star_rewards("level_31", 1, 8, 11, 15, 4, 32)
			32: _process_star_rewards("level_32", 1, 8, 11, 15, 4, 33)
			33: _process_star_rewards("level_33", 1, 8, 12, 16, 5, 34)
			34: _process_star_rewards("level_34", 1, 9, 12, 16, 5, 35)
			35:
				_process_star_rewards("level_35", 1, 9, 13, 17, 8, 36)
				if not "level_35_bonus" in TeamConfig.completed_levels:
					TeamConfig.completed_levels.append("level_35_bonus")
					TeamConfig.coins += 500
			36: _process_star_rewards("level_36", 1, 8, 12, 16, 5, 37)
			37: _process_star_rewards("level_37", 1, 8, 12, 16, 5, 38)
			38: _process_star_rewards("level_38", 1, 9, 13, 17, 6, 39)
			39: _process_star_rewards("level_39", 1, 9, 13, 17, 6, 40)
			40:
				_process_star_rewards("level_40", 1, 11, 15, 19, 12, 41)
				if not "level_40_bonus" in TeamConfig.completed_levels:
					TeamConfig.completed_levels.append("level_40_bonus")
					TeamConfig.coins += 1000
			41: _process_star_rewards("level_41", 1, 8, 11, 15, 3, 42)
			42: _process_star_rewards("level_42", 1, 8, 11, 15, 3, 43)
			43: _process_star_rewards("level_43", 1, 8, 12, 16, 3, 44)
			44: _process_star_rewards("level_44", 1, 9, 12, 16, 5, 45)
			45:
				_process_star_rewards("level_45", 1, 9, 13, 17, 7, 46)
				if not "level_45_bonus" in TeamConfig.completed_levels:
					TeamConfig.completed_levels.append("level_45_bonus")
					TeamConfig.coins += 500
			46: _process_star_rewards("level_46", 1, 9, 13, 17, 3, 47)
			47: _process_star_rewards("level_47", 1, 9, 13, 17, 5, 48)
			48: _process_star_rewards("level_48", 1, 9, 13, 17, 5, 49)
			49: _process_star_rewards("level_49", 1, 10, 14, 18, 5, 50)
			50:
				_process_star_rewards("level_50", 1, 7, 10, 14, 10, 51)
				if not "level_50_bonus" in TeamConfig.completed_levels:
					TeamConfig.completed_levels.append("level_50_bonus")
					TeamConfig.coins += 1500
			51: _process_star_rewards("level_51", 1, 5, 8, 10, 3, 52)
			52: _process_star_rewards("level_52", 1, 5, 8, 10, 3, 53)
			53: _process_star_rewards("level_53", 1, 5, 8, 10, 3, 54)
			54: _process_star_rewards("level_54", 1, 5, 8, 10, 5, 55)
			55:
				_process_star_rewards("level_55", 1, 7, 10, 14, 7, 56)
				if not "level_55_bonus" in TeamConfig.completed_levels:
					TeamConfig.completed_levels.append("level_55_bonus")
					TeamConfig.coins += 1000
			56: _process_star_rewards("level_56", 1, 5, 8, 10, 5, 57)
			57: _process_star_rewards("level_57", 1, 5, 8, 10, 5, 58)
			58:
				_process_star_rewards("level_58", 1, 8, 12, 16, 10, 59)
				if not "level_58_bonus" in TeamConfig.completed_levels:
					TeamConfig.completed_levels.append("level_58_bonus")
					TeamConfig.coins += 1500
			59: _process_star_rewards("level_59", 1, 5, 8, 10, 7, 60)
			60:
				_process_star_rewards("level_60", 1, 10, 14, 18, 15, 61)
				if not "level_60_bonus" in TeamConfig.completed_levels:
					TeamConfig.completed_levels.append("level_60_bonus")
					TeamConfig.coins += 3000
			61: _process_star_rewards("level_61", 1, 5, 8, 10, 3, 62)
			62: _process_star_rewards("level_62", 1, 5, 8, 10, 3, 63)
			63: _process_star_rewards("level_63", 1, 5, 8, 10, 3, 64)
			64: _process_star_rewards("level_64", 1, 5, 8, 10, 5, 65)
			65:
				_process_star_rewards("level_65", 1, 7, 10, 14, 7, 66)
				if not "level_65_bonus" in TeamConfig.completed_levels:
					TeamConfig.completed_levels.append("level_65_bonus")
					TeamConfig.coins += 1000
			66: _process_star_rewards("level_66", 1, 5, 8, 10, 5, 67)
			67: _process_star_rewards("level_67", 1, 5, 8, 10, 5, 68)
			68:
				_process_star_rewards("level_68", 1, 8, 12, 16, 10, 69)
				if not "level_68_bonus" in TeamConfig.completed_levels:
					TeamConfig.completed_levels.append("level_68_bonus")
					TeamConfig.coins += 1500
			69: _process_star_rewards("level_69", 1, 5, 8, 10, 7, 70)
			70:
				_process_star_rewards("level_70", 1, 10, 14, 18, 15, 71)
				if not "level_70_bonus" in TeamConfig.completed_levels:
					TeamConfig.completed_levels.append("level_70_bonus")
					TeamConfig.coins += 3000
			71: _process_star_rewards("level_71", 1, 5, 8, 10, 3, 72)
			72: _process_star_rewards("level_72", 1, 5, 8, 10, 3, 73)
			73: _process_star_rewards("level_73", 1, 5, 8, 10, 3, 74)
			74: _process_star_rewards("level_74", 1, 5, 8, 10, 5, 75)
			75:
				_process_star_rewards("level_75", 1, 8, 11, 15, 7, 76)
				if not "level_75_bonus" in TeamConfig.completed_levels:
					TeamConfig.completed_levels.append("level_75_bonus")
					TeamConfig.coins += 1000
			76: _process_star_rewards("level_76", 1, 5, 8, 10, 5, 77)
			77: _process_star_rewards("level_77", 1, 5, 8, 10, 5, 78)
			78:
				_process_star_rewards("level_78", 1, 8, 12, 16, 10, 79)
				if not "level_78_bonus" in TeamConfig.completed_levels:
					TeamConfig.completed_levels.append("level_78_bonus")
					TeamConfig.coins += 1500
			79: _process_star_rewards("level_79", 1, 5, 8, 10, 7, 80)
			80:
				_process_star_rewards("level_80", 1, 10, 14, 18, 15, 81)
				if not "level_80_bonus" in TeamConfig.completed_levels:
					TeamConfig.completed_levels.append("level_80_bonus")
					TeamConfig.coins += 3000
			81: _process_star_rewards("level_81", 1, 5, 8, 10, 3, 82)
			82: _process_star_rewards("level_82", 1, 5, 8, 10, 3, 83)
			83: _process_star_rewards("level_83", 1, 5, 8, 10, 3, 84)
			84: _process_star_rewards("level_84", 1, 5, 8, 10, 5, 85)
			85:
				_process_star_rewards("level_85", 1, 8, 11, 15, 7, 86)
				if not "level_85_bonus" in TeamConfig.completed_levels:
					TeamConfig.completed_levels.append("level_85_bonus")
					TeamConfig.coins += 1000
			86: _process_star_rewards("level_86", 1, 5, 8, 10, 5, 87)
			87: _process_star_rewards("level_87", 1, 5, 8, 10, 5, 88)
			88:
				_process_star_rewards("level_88", 1, 8, 12, 16, 10, 89)
				if not "level_88_bonus" in TeamConfig.completed_levels:
					TeamConfig.completed_levels.append("level_88_bonus")
					TeamConfig.coins += 1500
			89: _process_star_rewards("level_89", 1, 5, 8, 10, 7, 90)
			90:
				_process_star_rewards("level_90", 1, 10, 14, 18, 15, 91)
				if not "level_90_bonus" in TeamConfig.completed_levels:
					TeamConfig.completed_levels.append("level_90_bonus")
					TeamConfig.coins += 3000
			91: _process_star_rewards("level_91", 1, 5, 8, 10, 3, 92)
			92: _process_star_rewards("level_92", 1, 5, 8, 10, 3, 93)
			93: _process_star_rewards("level_93", 1, 5, 8, 10, 3, 94)
			94: _process_star_rewards("level_94", 1, 5, 8, 10, 5, 95)
			95:
				_process_star_rewards("level_95", 1, 8, 11, 15, 8, 96)
				if not "level_95_bonus" in TeamConfig.completed_levels:
					TeamConfig.completed_levels.append("level_95_bonus")
					TeamConfig.coins += 1200
			96: _process_star_rewards("level_96", 1, 5, 8, 10, 5, 97)
			97: _process_star_rewards("level_97", 1, 5, 8, 10, 5, 98)
			98:
				_process_star_rewards("level_98", 1, 8, 12, 16, 10, 99)
				if not "level_98_bonus" in TeamConfig.completed_levels:
					TeamConfig.completed_levels.append("level_98_bonus")
					TeamConfig.coins += 1800
			99: _process_star_rewards("level_99", 1, 5, 8, 10, 7, 100)
			100:
				_process_star_rewards("level_100", 1, 10, 14, 18, 20, 101)
				if not "level_100_bonus" in TeamConfig.completed_levels:
					TeamConfig.completed_levels.append("level_100_bonus")
					TeamConfig.coins += 4000
		if not was_completed or (lvl >= 7 and int(TeamConfig.level_stars.get(lvl_id, 0)) > old_stars):
			levels_newly_cleared += 1

	if clamped_target >= 4:
		TeamConfig.tutorial_skipped = true
	if clamped_target >= 5:
		TeamConfig.menu_tutorial_completed = true

	TeamConfig.save_game()

	var newly_unlocked_chars: Array[String] = []
	for c_id in TeamConfig.unlocked_characters:
		if not (c_id in chars_before):
			newly_unlocked_chars.append(c_id)

	return {
		"target_level": clamped_target,
		"levels_cleared": levels_newly_cleared,
		"coins_gained": TeamConfig.coins - coins_before,
		"shine_gained": TeamConfig.shine - shine_before,
		"stars_gained": TeamConfig.get_total_stars() - stars_before,
		"unlocked_chars": newly_unlocked_chars
	}
			
# --- ВСПОМОГАТЕЛЬНЫЕ ФУНКЦИИ ГЛОБАЛЬНОЙ БЛОКИРОВКИ И НАВИГАЦИИ ---

static func _set_text(txt: String) -> void:
	if guide_overlay:
		guide_overlay.text_label.text = txt
	elif tut_label:
		tut_label.text = txt

static func _show_pointer(pos: Vector2) -> void:
	if tut_pointer and is_instance_valid(tut_pointer):
		tut_pointer.global_position = pos
		tut_pointer.visible = true

static func _lock_all_buttons(battle_ui: Control, locked: bool) -> void:
	battle_ui.btn_basic.disabled = locked
	battle_ui.btn_enhanced_basic.disabled = locked
	battle_ui.btn_skill.disabled = locked
	battle_ui.btn_skill_e.disabled = locked
	battle_ui.btn_ult.disabled = locked

	for unit in battle_ui._unit_panels:
		var panel: PanelContainer = battle_ui._unit_panels[unit]
		var vbox: VBoxContainer = panel.get_child(0)
		
		if vbox.has_node("InfoButton"):
			var info_btn: Button = vbox.get_node("InfoButton")
			info_btn.disabled = locked
			
		if vbox.has_node("UltButtonOnCard"):
			var ult_btn: Button = vbox.get_node("UltButtonOnCard")
			ult_btn.disabled = locked

		if vbox.has_node("TargetButton"):
			var target_btn: Button = vbox.get_node("TargetButton")
			if not locked:
				target_btn.disabled = false

	if "btn_skills_help" in battle_ui and battle_ui.btn_skills_help:
		battle_ui.btn_skills_help.disabled = locked
	if "btn_factions" in battle_ui and battle_ui.btn_factions:
		battle_ui.btn_factions.disabled = locked
	if "btn_graphs" in battle_ui and battle_ui.btn_graphs:
		battle_ui.btn_graphs.disabled = locked

	var give_up = battle_ui.find_child("BtnGiveUp", true, false)
	if give_up is Button:
		give_up.disabled = locked

static func _unlock_target_only(battle_ui: Control, target_unit: CombatUnit) -> void:
	var target_btn: Button = null
	var is_targeting_ally: bool = (target_unit != null and target_unit.is_ally)
	for u in battle_ui._unit_panels:
		var panel: PanelContainer = battle_ui._unit_panels[u]
		var vbox: VBoxContainer = panel.get_child(0)
		var btn: Button = vbox.get_node_or_null("TargetButton")
		if btn:
			var can_target: bool = (u.is_ally == is_targeting_ally and u.is_alive())
			btn.visible = can_target
			btn.disabled = false
			if u == target_unit:
				target_btn = btn
	if target_unit:
		battle_ui._selected_target_unit = target_unit
		battle_ui._update_targeting_visuals()
	if target_btn and guide_overlay:
		guide_overlay.point_at(target_btn)
	elif target_btn:
		_show_pointer(target_btn.global_position + Vector2(20, -50))

static func _unlock_card_button(battle_ui: Control, unit_id: String, btn_name: String) -> void:
	for unit in battle_ui._unit_panels:
		if unit.id == unit_id:
			var panel: PanelContainer = battle_ui._unit_panels[unit]
			var vbox: VBoxContainer = panel.get_child(0)
			var btn: Button = vbox.get_node(btn_name)
			btn.disabled = false
			if guide_overlay:
				guide_overlay.point_at(btn)
			else:
				_show_pointer(btn.global_position + Vector2(50, -50))

static func _unlock_enemy_info_button(battle_ui: Control) -> void:
	for unit in battle_ui._unit_panels:
		if not unit.is_ally and unit.is_alive():
			var panel: PanelContainer = battle_ui._unit_panels[unit]
			var vbox: VBoxContainer = panel.get_child(0)
			var btn: Button = vbox.get_node("InfoButton")
			btn.disabled = false
			if guide_overlay:
				guide_overlay.point_at(btn)
			else:
				_show_pointer(btn.global_position + Vector2(-30, -70))
			return

static func _unlock_top_button(battle_ui: Control, btn_var_name: String) -> void:
	if battle_ui.get(btn_var_name):
		var btn: Button = battle_ui.get(btn_var_name)
		btn.disabled = false
		if guide_overlay:
			guide_overlay.point_at(btn)
		else:
			_show_pointer(btn.global_position + Vector2(40, 40))

# --- ДИАЛОГ И ЛОГИКА ПРОПУСКА ОБУЧЕНИЯ В БОЮ ---

static func _show_skip_confirmation(battle_ui: Control) -> void:
	var overlay := ColorRect.new()
	overlay.color = Color(0, 0, 0, 0.85)
	overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay.z_index = 200
	battle_ui.add_child(overlay)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay.add_child(center)

	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(520, 240)
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.08, 0.10, 0.16, 0.98)
	sb.border_color = Color(1.0, 0.85, 0.3, 1.0)
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(14)
	sb.content_margin_left = 20
	sb.content_margin_right = 20
	sb.content_margin_top = 18
	sb.content_margin_bottom = 18
	panel.add_theme_stylebox_override("panel", sb)
	center.add_child(panel)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 15)
	panel.add_child(vbox)

	var title := Label.new()
	if current_level_id.begins_with("training_"):
		title.text = "⚠ ВЫХОД ИЗ ОБУЧЕНИЯ"
	else:
		title.text = "⚠ ПРОПУСК БОЕВОГО ОБУЧЕНИЯ"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 22)
	title.add_theme_color_override("font_color", Color(1.0, 0.85, 0.3))
	vbox.add_child(title)

	var msg := Label.new()
	if current_level_id.begins_with("training_"):
		msg.text = "Вы уверены, что хотите выйти из обучения отряда? Прогресс этой тренировки не сохранится."
	else:
		msg.text = "Вы уверены, что хотите пропустить боевое обучение? Вы сразу завершите 1–4 уровни, получите персонажей Данилла и Каори, 900 монет и перейдёте к обучению по меню!"
	msg.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	msg.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	msg.add_theme_font_size_override("font_size", 14)
	vbox.add_child(msg)

	var btn_hbox := HBoxContainer.new()
	btn_hbox.alignment = BoxContainer.ALIGNMENT_CENTER
	btn_hbox.add_theme_constant_override("separation", 20)
	vbox.add_child(btn_hbox)

	var confirm_btn := Button.new()
	if current_level_id.begins_with("training_"):
		confirm_btn.text = "Выйти в меню"
		confirm_btn.pressed.connect(func():
			overlay.queue_free()
			is_tutorial = false
			tut_step = 0
			if guide_overlay and is_instance_valid(guide_overlay):
				guide_overlay.queue_free()
				guide_overlay = null
			battle_ui.get_tree().change_scene_to_file("res://scenes/main_menu/main_menu.tscn")
		)
	else:
		confirm_btn.text = "Да, пропустить"
		confirm_btn.pressed.connect(func():
			overlay.queue_free()
			_execute_skip_combat_tutorial(battle_ui)
		)
	confirm_btn.custom_minimum_size = Vector2(170, 46)
	confirm_btn.add_theme_font_size_override("font_size", 15)
	confirm_btn.add_theme_color_override("font_color", Color(1.0, 0.85, 0.3))
	btn_hbox.add_child(confirm_btn)

	var cancel_btn := Button.new()
	cancel_btn.text = "Отмена"
	cancel_btn.custom_minimum_size = Vector2(130, 46)
	cancel_btn.add_theme_font_size_override("font_size", 15)
	cancel_btn.pressed.connect(func(): overlay.queue_free())
	btn_hbox.add_child(cancel_btn)

static func _execute_skip_combat_tutorial(battle_ui: Control) -> void:
	is_tutorial = false
	tut_step = 0
	TeamConfig.tutorial_skipped = true
	
	for lvl in ["level_1", "level_2", "level_3", "level_4"]:
		if not lvl in TeamConfig.completed_levels:
			TeamConfig.completed_levels.append(lvl)
	
	if not "danill" in TeamConfig.unlocked_characters:
		TeamConfig.unlocked_characters.append("danill")
	if not "kaori" in TeamConfig.unlocked_characters:
		TeamConfig.unlocked_characters.append("kaori")
		
	TeamConfig.coins += 900
	if TeamConfig.current_level_progress < 5:
		TeamConfig.current_level_progress = 5
	TeamConfig.save_game()
	
	if guide_overlay and is_instance_valid(guide_overlay):
		guide_overlay.queue_free()
		guide_overlay = null
		
	battle_ui.get_tree().change_scene_to_file("res://scenes/main_menu/main_menu.tscn")
