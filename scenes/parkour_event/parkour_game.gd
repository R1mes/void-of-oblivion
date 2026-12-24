class_name ParkourGame
extends Node2D

const DailyQuestManager = preload("res://scripts/combat/daily_quest_manager.gd")

# ==============================================================================
# ПАРКУР ПАМЯТИ: ВОСХОЖДЕНИЕ НА ЦИТАДЕЛЬ (2D MULTI-LEVEL MINI-GAME)
# ==============================================================================

# Константы физики паркура (рассчитаны с гарантией проходимости)
const GRAVITY: float = 980.0
const BASE_SPEED: float = 260.0
const JUMP_VELOCITY: float = -440.0         # Высота ~99 px, дальность ~233 px
const DOUBLE_JUMP_VELOCITY: float = -420.0  # Суммарная высота ~189 px, дальность ~345 px
const BOUNCE_VELOCITY: float = -680.0       # Высота взлёта ~236 px
const SPEED_BUFF_MULTIPLIER: float = 1.6    # Скорость ~416 px/s, прыжок до ~377 px
const COYOTE_TIME: float = 0.12
const JUMP_BUFFER_TIME: float = 0.12
const ABYSS_Y_THRESHOLD: float = 620.0

# Узлы сцены
var player: CharacterBody2D = null
var player_sprite: Sprite2D = null
var camera: Camera2D = null
var hud_layer: CanvasLayer = null
var bg_drawer: Node2D = null

# Состояние игрока
var has_double_jump: bool = false
var can_double_jump: bool = false
var speed_buff_timer: float = 0.0
var coyote_timer: float = 0.0
var jump_buffer_timer: float = 0.0
var walk_anim_time: float = 0.0
var is_facing_left: bool = false
var is_invulnerable_respawn: float = 0.0

# Текущий уровень и прогресс
var current_level: int = 1
var max_unlocked_level: int = 1
var current_checkpoint_id: int = 0
var current_checkpoint_pos: Vector2 = Vector2(80, 400)
var collected_stars: int = 0
var total_stars: int = 10
var session_time: float = 0.0
var is_game_finished: bool = false

# UI элементы
var lbl_title: Label = null
var lbl_checkpoint: Label = null
var lbl_double_jump: Label = null
var lbl_stars: Label = null
var lbl_timer: Label = null
var speed_bar: ProgressBar = null
var notification_banner: PanelContainer = null
var lbl_notification: Label = null
var notif_timer: float = 0.0
var victory_modal: Control = null
var level_select_modal: Control = null

# Объекты уровня
var platforms_container: Node2D = null
var bounce_pads: Array[Area2D] = []
var crumbling_platforms: Array[StaticBody2D] = []
var moving_platforms: Array[StaticBody2D] = []
var speed_gates: Array[Area2D] = []
var checkpoints: Array[Area2D] = []
var star_pickups: Array[Area2D] = []
var double_jump_crystal: Area2D = null
var finish_altar: Area2D = null

func _ready() -> void:
	# Инициализируем событие в TeamConfig если еще не было
	if not TeamConfig.event_data.has("empyrean_hq_event"):
		TeamConfig.record_hq_event_action("visited_hq")
	
	# Проверяем прогресс разблокировки уровней из сохранений
	if TeamConfig.is_hq_event_task_completed("parkour_checkpoint_1"):
		max_unlocked_level = maxi(max_unlocked_level, 2)
	if TeamConfig.is_hq_event_task_completed("parkour_bounce_master"):
		max_unlocked_level = maxi(max_unlocked_level, 3)
	if TeamConfig.is_hq_event_task_completed("parkour_unlock_double_jump"):
		has_double_jump = true

	_build_visual_background()
	_build_player()
	_build_hud()
	load_level(1)

# ------------------------------------------------------------------------------
# 1. ЗАГРУЗКА И ПЕРЕКЛЮЧЕНИЕ УРОВНЕЙ
# ------------------------------------------------------------------------------

func load_level(level_idx: int) -> void:
	current_level = level_idx
	current_checkpoint_id = 0
	current_checkpoint_pos = Vector2(80, 400)
	collected_stars = 0
	session_time = 0.0
	is_game_finished = false
	speed_buff_timer = 0.0
	
	if victory_modal:
		victory_modal.visible = false
	if level_select_modal:
		level_select_modal.visible = false

	# Обновление фона
	if bg_drawer:
		bg_drawer.set("level_theme", current_level)

	# Музыка уровня
	_play_bgm_for_level(current_level)

	# Очистка старой геометрии
	_clear_level_geometry()

	# Построение геометрии для выбранного уровня
	match current_level:
		1:
			_build_level_1_geometry()
		2:
			_build_level_2_geometry()
		3:
			_build_level_3_geometry()
		_:
			_build_level_1_geometry()

	# Сброс позиции игрока
	if player:
		player.position = current_checkpoint_pos
		player.velocity = Vector2.ZERO

	_update_hud_display()
	var lvl_names := {
		1: "Уровень 1: «Неоновые крыши»",
		2: "Уровень 2: «Антигравитационный шпиль»",
		3: "Уровень 3: «Цитадель Памяти • Вершина»"
	}
	_show_notification("🏁 Загружен %s!" % lvl_names.get(current_level, "Уровень %d" % current_level))

func _clear_level_geometry() -> void:
	if platforms_container:
		platforms_container.queue_free()
	
	bounce_pads.clear()
	crumbling_platforms.clear()
	moving_platforms.clear()
	speed_gates.clear()
	checkpoints.clear()
	star_pickups.clear()
	double_jump_crystal = null
	finish_altar = null

	platforms_container = Node2D.new()
	platforms_container.name = "Platforms"
	add_child(platforms_container)

func _play_bgm_for_level(lvl: int) -> void:
	var bgm_path := ""
	match lvl:
		1:
			bgm_path = "res://assets/audio/up_down_left_right.mp3"
		2, 3:
			bgm_path = "res://assets/audio/soaring_beyond_the_skyline.mp3"
		_:
			bgm_path = "res://assets/audio/up_down_left_right.mp3"

	if not ResourceLoader.exists(bgm_path):
		bgm_path = "res://assets/audio/spellbound_dreamscape.mp3"

	if has_node("ParkourBGM"):
		var cur_audio: AudioStreamPlayer = get_node("ParkourBGM")
		cur_audio.stop()
		if ResourceLoader.exists(bgm_path):
			cur_audio.stream = load(bgm_path)
			cur_audio.play()
	else:
		if ResourceLoader.exists(bgm_path):
			var audio := AudioStreamPlayer.new()
			audio.name = "ParkourBGM"
			audio.stream = load(bgm_path)
			audio.volume_db = -8.0
			audio.autoplay = true
			add_child(audio)

func _build_visual_background() -> void:
	var bg_script := preload("res://scenes/parkour_event/background_drawer.gd")
	bg_drawer = Node2D.new()
	bg_drawer.name = "BackgroundDecor"
	bg_drawer.set_script(bg_script)
	bg_drawer.set("level_theme", 1)
	add_child(bg_drawer)

# ------------------------------------------------------------------------------
# 2. ГЕОМЕТРИЯ УРОВНЕЙ (1, 2, 3)
# ------------------------------------------------------------------------------

# --- УРОВЕНЬ 1: НЕОНОВЫЕ КРЫШИ ---
func _build_level_1_geometry() -> void:
	total_stars = 10
	
	# Сектор 1: Обучение базовым прыжкам (X: 0 .. 1250)
	_create_platform(Vector2(0, 460), Vector2(300, 40), Color(0.16, 0.22, 0.35), "Начальная площадка")
	_create_platform(Vector2(410, 430), Vector2(170, 30), Color(0.18, 0.25, 0.40)) # gap 110
	_create_star(Vector2(495, 370)) # Звезда 1
	_create_platform(Vector2(690, 400), Vector2(170, 30), Color(0.18, 0.25, 0.40)) # gap 110
	_create_star(Vector2(775, 340)) # Звезда 2
	_create_platform(Vector2(980, 370), Vector2(280, 35), Color(0.20, 0.30, 0.48), "Сектор 1: Финиш")
	_create_checkpoint(1, Vector2(1080, 370), "Сектор 1 пройден!")
	_create_double_jump_crystal(Vector2(1180, 330))

	# Сектор 2: Батуты и осыпающиеся блоки (X: 1300 .. 2750)
	_create_bounce_pad(Vector2(1330, 370))
	_create_star(Vector2(1330, 220)) # Звезда 3
	_create_platform(Vector2(1420, 200), Vector2(180, 30), Color(0.20, 0.30, 0.48), "Верхний ярус")
	_create_crumbling_platform(Vector2(1720, 200), Vector2(140, 26))
	_create_star(Vector2(1790, 150)) # Звезда 4
	_create_platform(Vector2(1980, 190), Vector2(160, 30), Color(0.18, 0.25, 0.40))
	_create_crumbling_platform(Vector2(2260, 170), Vector2(140, 26))
	_create_platform(Vector2(2520, 160), Vector2(260, 35), Color(0.22, 0.32, 0.50), "Сектор 2: Финиш")
	_create_checkpoint(2, Vector2(2620, 160), "Сектор 2 пройден!")

	# Сектор 3: Ускоритель и движущаяся платформа (X: 2800 .. 4050)
	_create_speed_gate(Vector2(2840, 160))
	_create_star(Vector2(2840, 110)) # Звезда 5
	_create_moving_platform(Vector2(3050, 160), Vector2(180, 26), Vector2(140, 0), 2.2)
	_create_star(Vector2(3150, 100)) # Звезда 6
	_create_platform(Vector2(3450, 140), Vector2(240, 30), Color(0.20, 0.30, 0.48))
	_create_star(Vector2(3570, 80)) # Звезда 7
	_create_platform(Vector2(3810, 130), Vector2(260, 35), Color(0.22, 0.32, 0.52), "Сектор 3: Финиш")
	_create_checkpoint(3, Vector2(3920, 130), "Сектор 3 пройден!")

	# Сектор 4: Восхождение к порталу Уровня 1 (X: 4100 .. 5600)
	_create_bounce_pad(Vector2(4130, 130))
	_create_star(Vector2(4130, -20)) # Звезда 8
	_create_platform(Vector2(4230, -60), Vector2(200, 30), Color(0.24, 0.35, 0.55), "Терасса вершины")
	_create_platform(Vector2(4540, -110), Vector2(140, 26), Color(0.22, 0.34, 0.52))
	_create_star(Vector2(4610, -160)) # Звезда 9
	_create_crumbling_platform(Vector2(4790, -160), Vector2(140, 26))
	_create_platform(Vector2(5040, -210), Vector2(140, 26), Color(0.22, 0.34, 0.52))
	_create_star(Vector2(5110, -260)) # Звезда 10
	_create_platform(Vector2(5290, -250), Vector2(400, 45), Color(0.28, 0.42, 0.65), "Портал Уровня 1")
	_create_finish_altar(Vector2(5480, -250))

# --- УРОВЕНЬ 2: АНТИГРАВИТАЦИОННЫЙ ШПИЛЬ ---
func _build_level_2_geometry() -> void:
	total_stars = 10
	
	# Старт
	_create_platform(Vector2(0, 460), Vector2(260, 40), Color(0.22, 0.16, 0.32), "Шпиль: Старт")
	_create_speed_gate(Vector2(200, 460))
	_create_star(Vector2(200, 400)) # Звезда 1

	# Прыжок на скорости через широкий разлом
	_create_platform(Vector2(420, 430), Vector2(180, 30), Color(0.26, 0.20, 0.38))
	_create_star(Vector2(480, 370)) # Звезда 2
	_create_moving_platform(Vector2(750, 410), Vector2(160, 26), Vector2(120, 0), 2.0)
	_create_star(Vector2(830, 340)) # Звезда 3
	_create_platform(Vector2(1080, 380), Vector2(240, 35), Color(0.30, 0.22, 0.42))
	_create_checkpoint(1, Vector2(1180, 380), "Нижний шпиль пройден!")

	# Вертикальный взлёт: цепочка батутов
	_create_bounce_pad(Vector2(1260, 380))
	_create_star(Vector2(1260, 230)) # Звезда 4
	_create_platform(Vector2(1360, 180), Vector2(160, 28), Color(0.32, 0.24, 0.45))
	
	# Осыпающиеся уступы над пропастью
	_create_crumbling_platform(Vector2(1640, 160), Vector2(130, 26))
	_create_star(Vector2(1705, 110)) # Звезда 5
	_create_crumbling_platform(Vector2(1900, 130), Vector2(130, 26))
	_create_platform(Vector2(2150, 100), Vector2(220, 32), Color(0.35, 0.26, 0.48))
	_create_checkpoint(2, Vector2(2240, 100), "Центральный шпиль пройден!")

	# Второй мощный батут на вершину монолита
	_create_bounce_pad(Vector2(2320, 100))
	_create_star(Vector2(2320, -50)) # Звезда 6
	_create_platform(Vector2(2420, -90), Vector2(180, 30), Color(0.38, 0.28, 0.52))

	# Вертикально патрулирующая платформа
	_create_moving_platform(Vector2(2720, -100), Vector2(160, 26), Vector2(0, 70), 1.8)
	_create_star(Vector2(2800, -170)) # Звезда 7
	_create_crumbling_platform(Vector2(3000, -140), Vector2(140, 26))
	_create_star(Vector2(3070, -200)) # Звезда 8
	_create_platform(Vector2(3260, -160), Vector2(240, 32), Color(0.40, 0.30, 0.55))
	_create_checkpoint(3, Vector2(3360, -160), "Предвершинный рубеж!")

	# Финишный пролёт со скоростными вратами
	_create_speed_gate(Vector2(3440, -160))
	_create_star(Vector2(3440, -210)) # Звезда 9
	_create_platform(Vector2(3700, -200), Vector2(140, 26), Color(0.42, 0.32, 0.58))
	_create_star(Vector2(3770, -260)) # Звезда 10
	_create_platform(Vector2(3960, -230), Vector2(380, 45), Color(0.45, 0.35, 0.62), "Портал Шпиля")
	_create_finish_altar(Vector2(4150, -230))

# --- УРОВЕНЬ 3: ЦИТАДЕЛЬ ПАМЯТИ • ВЕРШИНА ---
func _build_level_3_geometry() -> void:
	total_stars = 10
	
	# Начальный сектор космической бездны
	_create_platform(Vector2(0, 460), Vector2(260, 40), Color(0.12, 0.18, 0.28), "Вершина: Старт")
	_create_crumbling_platform(Vector2(370, 420), Vector2(120, 26))
	_create_star(Vector2(430, 360)) # Звезда 1
	_create_crumbling_platform(Vector2(600, 380), Vector2(120, 26))
	_create_star(Vector2(660, 320)) # Звезда 2
	_create_platform(Vector2(830, 340), Vector2(220, 32), Color(0.15, 0.22, 0.35))
	_create_checkpoint(1, Vector2(920, 340), "Рубеж Памяти 1")

	# Ускорение + движущаяся платформа
	_create_speed_gate(Vector2(990, 340))
	_create_star(Vector2(990, 280)) # Звезда 3
	_create_moving_platform(Vector2(1180, 320), Vector2(160, 26), Vector2(140, 0), 2.4)
	_create_star(Vector2(1260, 250)) # Звезда 4
	_create_platform(Vector2(1480, 290), Vector2(220, 32), Color(0.18, 0.26, 0.40))
	
	# Батутная связка в невесомости
	_create_bounce_pad(Vector2(1560, 290))
	_create_star(Vector2(1560, 140)) # Звезда 5
	_create_platform(Vector2(1680, 90), Vector2(160, 28), Color(0.20, 0.30, 0.45))
	_create_bounce_pad(Vector2(1900, 90))
	_create_star(Vector2(1900, -60)) # Звезда 6
	_create_platform(Vector2(2020, -110), Vector2(240, 35), Color(0.22, 0.34, 0.50))
	_create_checkpoint(2, Vector2(2120, -110), "Рубеж Памяти 2")

	# Двойные движущиеся платформы и пропасть
	_create_moving_platform(Vector2(2380, -110), Vector2(150, 26), Vector2(0, 60), 2.0)
	_create_star(Vector2(2455, -180)) # Звезда 7
	_create_moving_platform(Vector2(2680, -130), Vector2(150, 26), Vector2(100, 0), 2.0)
	_create_star(Vector2(2755, -200)) # Звезда 8
	_create_platform(Vector2(2960, -150), Vector2(220, 32), Color(0.25, 0.38, 0.55))
	_create_checkpoint(3, Vector2(3050, -150), "Апогей Цитадели!")

	# Финальные ступени к Алтарю Вершины
	_create_speed_gate(Vector2(3120, -150))
	_create_star(Vector2(3120, -210)) # Звезда 9
	_create_crumbling_platform(Vector2(3340, -190), Vector2(120, 26))
	_create_crumbling_platform(Vector2(3560, -230), Vector2(120, 26))
	_create_star(Vector2(3620, -290)) # Звезда 10
	_create_platform(Vector2(3780, -270), Vector2(460, 48), Color(0.30, 0.45, 0.68), "Алтарь Вершины Памяти")
	_create_finish_altar(Vector2(4010, -270))

# Вспомогательный метод создания стандартной платформы
func _create_platform(pos: Vector2, p_size: Vector2, base_col: Color, p_name: String = "") -> StaticBody2D:
	var sb := StaticBody2D.new()
	sb.position = pos + p_size * 0.5
	sb.collision_layer = 4
	sb.collision_mask = 1
	if not p_name.is_empty():
		sb.name = p_name

	var col := CollisionShape2D.new()
	var box := RectangleShape2D.new()
	box.size = p_size
	col.shape = box
	sb.add_child(col)

	var gfx := Node2D.new()
	gfx.set_script(preload("res://scenes/parkour_event/platform_drawer.gd"))
	gfx.set("platform_size", p_size)
	gfx.set("platform_color", base_col)
	gfx.set("is_crumbling", false)
	sb.add_child(gfx)

	platforms_container.add_child(sb)
	return sb

func _create_crumbling_platform(pos: Vector2, p_size: Vector2) -> StaticBody2D:
	var sb := StaticBody2D.new()
	sb.position = pos + p_size * 0.5
	sb.collision_layer = 4
	sb.collision_mask = 1
	sb.name = "CrumblingPlatform"

	var col := CollisionShape2D.new()
	var box := RectangleShape2D.new()
	box.size = p_size
	col.shape = box
	sb.add_child(col)

	var gfx := Node2D.new()
	gfx.name = "Gfx"
	gfx.set_script(preload("res://scenes/parkour_event/platform_drawer.gd"))
	gfx.set("platform_size", p_size)
	gfx.set("platform_color", Color(0.45, 0.25, 0.20))
	gfx.set("is_crumbling", true)
	sb.add_child(gfx)

	sb.set_meta("original_pos", sb.position)
	sb.set_meta("state", "idle")
	sb.set_meta("shake_timer", 0.0)
	sb.set_meta("regen_timer", 0.0)
	sb.set_meta("fall_velocity", 0.0)

	crumbling_platforms.append(sb)
	platforms_container.add_child(sb)
	return sb

func _create_moving_platform(pos: Vector2, p_size: Vector2, amplitude: Vector2, speed_hz: float) -> StaticBody2D:
	var sb := _create_platform(pos, p_size, Color(0.20, 0.35, 0.55), "MovingPlatform")
	sb.set_meta("base_pos", sb.position)
	sb.set_meta("amplitude", amplitude)
	sb.set_meta("speed_hz", speed_hz)
	sb.set_meta("phase", 0.0)
	moving_platforms.append(sb)
	return sb

# ------------------------------------------------------------------------------
# 3. ИНТЕРАКТИВНЫЕ ОБЪЕКТЫ
# ------------------------------------------------------------------------------

func _create_bounce_pad(pos: Vector2) -> void:
	var pad := Area2D.new()
	pad.position = pos
	pad.collision_layer = 2
	pad.collision_mask = 1
	pad.name = "BouncePad"

	var col := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = Vector2(60, 24)
	col.shape = shape
	col.position = Vector2(0, -12)
	pad.add_child(col)

	var gfx := Node2D.new()
	gfx.set_script(preload("res://scenes/parkour_event/gimmick_drawer.gd"))
	gfx.set("gimmick_type", "bounce_pad")
	pad.add_child(gfx)

	pad.body_entered.connect(func(body: Node2D):
		if body == player and player.velocity.y >= -50.0:
			_on_player_bounce(pad)
	)

	bounce_pads.append(pad)
	platforms_container.add_child(pad)

func _create_speed_gate(pos: Vector2) -> void:
	var gate := Area2D.new()
	gate.position = pos
	gate.collision_layer = 2
	gate.collision_mask = 1
	gate.name = "SpeedGate"

	var col := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = Vector2(40, 70)
	col.shape = shape
	col.position = Vector2(0, -35)
	gate.add_child(col)

	var gfx := Node2D.new()
	gfx.set_script(preload("res://scenes/parkour_event/gimmick_drawer.gd"))
	gfx.set("gimmick_type", "speed_gate")
	gate.add_child(gfx)

	gate.body_entered.connect(func(body: Node2D):
		if body == player:
			speed_buff_timer = 3.5
			_show_notification("⚡ Ускорение активировано (+60% СКОР)!")
			_play_sfx_pitch(1.3)
	)

	speed_gates.append(gate)
	platforms_container.add_child(gate)

func _create_double_jump_crystal(pos: Vector2) -> void:
	double_jump_crystal = Area2D.new()
	double_jump_crystal.position = pos
	double_jump_crystal.collision_layer = 2
	double_jump_crystal.collision_mask = 1
	double_jump_crystal.name = "DoubleJumpCrystal"

	var col := CollisionShape2D.new()
	var shape := CircleShape2D.new()
	shape.radius = 24.0
	col.shape = shape
	double_jump_crystal.add_child(col)

	var gfx := Node2D.new()
	gfx.name = "CrystalGfx"
	gfx.set_script(preload("res://scenes/parkour_event/gimmick_drawer.gd"))
	gfx.set("gimmick_type", "double_jump_crystal")
	double_jump_crystal.add_child(gfx)

	double_jump_crystal.body_entered.connect(func(body: Node2D):
		if body == player and not has_double_jump:
			has_double_jump = true
			can_double_jump = true
			TeamConfig.record_hq_event_action("drank_coffee")
			TeamConfig.record_hq_event_action("parkour_unlock_double_jump")
			_show_notification("🪶 Двойной прыжок разблокирован! (Пробел в воздухе)")
			_play_sfx_pitch(1.5)
			_update_hud_display()
			
			var tw := create_tween()
			tw.tween_property(double_jump_crystal, "scale", Vector2(1.8, 1.8), 0.25)
			tw.parallel().tween_property(double_jump_crystal, "modulate:a", 0.0, 0.25)
	)

	platforms_container.add_child(double_jump_crystal)

func _create_checkpoint(cp_id: int, pos: Vector2, msg: String) -> void:
	var cp := Area2D.new()
	cp.position = pos
	cp.collision_layer = 2
	cp.collision_mask = 1
	cp.name = "Checkpoint_%d" % cp_id

	var col := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = Vector2(50, 90)
	col.shape = shape
	col.position = Vector2(0, -45)
	cp.add_child(col)

	var gfx := Node2D.new()
	gfx.name = "PylonGfx"
	gfx.set_script(preload("res://scenes/parkour_event/gimmick_drawer.gd"))
	gfx.set("gimmick_type", "checkpoint")
	gfx.set("is_active", false)
	cp.add_child(gfx)

	cp.body_entered.connect(func(body: Node2D):
		if body == player and current_checkpoint_id < cp_id:
			current_checkpoint_id = cp_id
			current_checkpoint_pos = pos + Vector2(0, -30)
			gfx.set("is_active", true)
			gfx.queue_redraw()
			
			if current_level == 1:
				if cp_id == 1:
					TeamConfig.record_hq_event_action("visited_hq")
					TeamConfig.record_hq_event_action("parkour_checkpoint_1")
				elif cp_id == 2:
					TeamConfig.record_hq_event_action("checked_archive")
					TeamConfig.record_hq_event_action("parkour_bounce_master")
			
			_show_notification("🚩 Контрольная точка %d сохранена! %s" % [cp_id, msg])
			_play_sfx_pitch(1.2)
			_update_hud_display()
	)

	checkpoints.append(cp)
	platforms_container.add_child(cp)

func _create_star(pos: Vector2) -> void:
	var star := Area2D.new()
	star.position = pos
	star.collision_layer = 2
	star.collision_mask = 1
	star.name = "StarShard"

	var col := CollisionShape2D.new()
	var shape := CircleShape2D.new()
	shape.radius = 18.0
	col.shape = shape
	star.add_child(col)

	var gfx := Node2D.new()
	gfx.set_script(preload("res://scenes/parkour_event/gimmick_drawer.gd"))
	gfx.set("gimmick_type", "star")
	star.add_child(gfx)

	star.body_entered.connect(func(body: Node2D):
		if body == player and is_instance_valid(star):
			collected_stars += 1
			_show_notification("⭐ Звезда Памяти собрана (%d/%d)!" % [collected_stars, total_stars])
			_play_sfx_pitch(1.6)
			_update_hud_display()
			star.queue_free()
	)

	star_pickups.append(star)
	platforms_container.add_child(star)

func _create_finish_altar(pos: Vector2) -> void:
	finish_altar = Area2D.new()
	finish_altar.position = pos
	finish_altar.collision_layer = 2
	finish_altar.collision_mask = 1
	finish_altar.name = "SummitAltar"

	var col := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = Vector2(80, 120)
	col.shape = shape
	col.position = Vector2(0, -60)
	finish_altar.add_child(col)

	var gfx := Node2D.new()
	gfx.set_script(preload("res://scenes/parkour_event/gimmick_drawer.gd"))
	gfx.set("gimmick_type", "finish_altar")
	finish_altar.add_child(gfx)

	finish_altar.body_entered.connect(func(body: Node2D):
		if body == player and not is_game_finished:
			_on_finish_reached()
	)

	platforms_container.add_child(finish_altar)

# ------------------------------------------------------------------------------
# 4. СОЗДАНИЕ И УПРАВЛЕНИЕ ИГРОКОМ
# ------------------------------------------------------------------------------

func _build_player() -> void:
	player = CharacterBody2D.new()
	player.name = "ParkourPlayer"
	player.position = current_checkpoint_pos
	player.collision_layer = 1
	player.collision_mask = 4 # коллизия с платформами

	var col := CollisionShape2D.new()
	var cap := CapsuleShape2D.new()
	cap.radius = 16.0
	cap.height = 46.0
	col.shape = cap
	col.position = Vector2(0, -23)
	player.add_child(col)

	player_sprite = Sprite2D.new()
	player_sprite.name = "Sprite2D"
	var tex_path := "res://assets/characters/marina_pixel_spritesheet.png"
	if ResourceLoader.exists(tex_path):
		player_sprite.texture = load(tex_path)
		player_sprite.hframes = 4
		player_sprite.vframes = 4
		player_sprite.frame = 0
		player_sprite.scale = Vector2(1.8, 1.8)
		player_sprite.position = Vector2(0, -26)
	player.add_child(player_sprite)

	camera = Camera2D.new()
	camera.name = "PlayerCamera"
	camera.position_smoothing_enabled = true
	camera.position_smoothing_speed = 7.0
	camera.zoom = Vector2(1.15, 1.15)
	camera.limit_bottom = 650
	camera.limit_top = -1200
	camera.offset = Vector2(0, -50)
	player.add_child(camera)

	add_child(player)

func _physics_process(delta: float) -> void:
	if not player or is_game_finished:
		return

	session_time += delta
	_update_hud_timer()

	if speed_buff_timer > 0.0:
		speed_buff_timer = maxf(0.0, speed_buff_timer - delta)

	if is_invulnerable_respawn > 0.0:
		is_invulnerable_respawn -= delta

	_process_crumbling_platforms(delta)
	_process_moving_platforms(delta)

	var on_floor := player.is_on_floor()

	if on_floor:
		coyote_timer = COYOTE_TIME
		can_double_jump = has_double_jump
	else:
		coyote_timer = maxf(0.0, coyote_timer - delta)

	jump_buffer_timer = maxf(0.0, jump_buffer_timer - delta)

	if Input.is_action_just_pressed("ui_up") or Input.is_action_just_pressed("ui_accept") or Input.is_physical_key_pressed(KEY_SPACE) or Input.is_physical_key_pressed(KEY_W):
		jump_buffer_timer = JUMP_BUFFER_TIME

	# Прыжок с земли
	if jump_buffer_timer > 0.0 and (on_floor or coyote_timer > 0.0):
		player.velocity.y = JUMP_VELOCITY
		jump_buffer_timer = 0.0
		coyote_timer = 0.0
		_play_sfx_pitch(1.0)
		_trigger_squash_stretch(Vector2(0.8, 1.25))
	
	# Двойной прыжок
	elif jump_buffer_timer > 0.0 and not on_floor and can_double_jump:
		player.velocity.y = DOUBLE_JUMP_VELOCITY
		can_double_jump = false
		jump_buffer_timer = 0.0
		_play_sfx_pitch(1.4)
		_trigger_squash_stretch(Vector2(0.85, 1.2))
		_spawn_double_jump_particles()

	# Гравитация
	if not on_floor:
		player.velocity.y += GRAVITY * delta
		player.velocity.y = minf(player.velocity.y, 900.0)

	# Горизонтальное перемещение
	var move_input := 0.0
	if Input.is_action_pressed("ui_left") or Input.is_physical_key_pressed(KEY_A):
		move_input -= 1.0
	if Input.is_action_pressed("ui_right") or Input.is_physical_key_pressed(KEY_D):
		move_input += 1.0

	var current_speed := BASE_SPEED * (SPEED_BUFF_MULTIPLIER if speed_buff_timer > 0.0 else 1.0)
	var target_vx := move_input * current_speed
	var accel := (1800.0 if on_floor else 1200.0) * delta
	player.velocity.x = move_toward(player.velocity.x, target_vx, accel)

	player.move_and_slide()
	_update_player_animation(delta, on_floor, move_input)

	if player.global_position.y > ABYSS_Y_THRESHOLD:
		_respawn_player_at_checkpoint()

func _update_player_animation(delta: float, on_floor: bool, move_input: float) -> void:
	if not player_sprite:
		return

	if move_input < 0.0:
		is_facing_left = true
	elif move_input > 0.0:
		is_facing_left = false

	var row := 2 if is_facing_left else 3
	var col := 0

	if on_floor:
		if abs(player.velocity.x) > 10.0:
			walk_anim_time += delta * 11.0
			col = int(walk_anim_time) % 4
		else:
			walk_anim_time = 0.0
			col = 0
	else:
		col = 1 if player.velocity.y < 0.0 else 3

	player_sprite.frame = row * 4 + col

func _trigger_squash_stretch(s_scale: Vector2) -> void:
	if not player_sprite:
		return
	var tw := create_tween()
	tw.tween_property(player_sprite, "scale", s_scale * 1.8, 0.08)
	tw.tween_property(player_sprite, "scale", Vector2(1.8, 1.8), 0.12)

func _spawn_double_jump_particles() -> void:
	var ring := Node2D.new()
	ring.position = player.global_position + Vector2(0, -6)
	add_child(ring)
	
	var tw := create_tween()
	tw.tween_method(func(_val: float):
		ring.queue_redraw()
	, 0.0, 1.0, 0.25)
	tw.tween_callback(ring.queue_free)

func _on_player_bounce(pad: Area2D) -> void:
	player.velocity.y = BOUNCE_VELOCITY
	can_double_jump = has_double_jump
	_play_sfx_pitch(1.25)
	_trigger_squash_stretch(Vector2(0.7, 1.4))
	_show_notification("🦘 Мощный толчок батута!")
	
	var tw := create_tween()
	tw.tween_property(pad, "scale", Vector2(1.3, 0.5), 0.06)
	tw.tween_property(pad, "scale", Vector2(1.0, 1.0), 0.14)

func _respawn_player_at_checkpoint() -> void:
	player.velocity = Vector2.ZERO
	player.global_position = current_checkpoint_pos
	is_invulnerable_respawn = 0.5
	_trigger_squash_stretch(Vector2(1.3, 0.7))
	_show_notification("⚠️ Падение в бездну! Возврат на контрольную точку.")
	_play_sfx_pitch(0.8)

# ------------------------------------------------------------------------------
# 5. ДИНАМИЧЕСКИЕ ПЛАТФОРМЫ
# ------------------------------------------------------------------------------

func _process_crumbling_platforms(delta: float) -> void:
	for cp in crumbling_platforms:
		if not is_instance_valid(cp):
			continue
		var state: String = cp.get_meta("state", "idle")
		var orig_pos: Vector2 = cp.get_meta("original_pos")
		var gfx: Node2D = cp.get_node_or_null("Gfx")

		if state == "idle":
			if player.is_on_floor() and abs(player.global_position.x - cp.global_position.x) < 80.0 and abs(player.global_position.y - cp.global_position.y) < 40.0:
				cp.set_meta("state", "shaking")
				cp.set_meta("shake_timer", 0.75)

		elif state == "shaking":
			var t: float = cp.get_meta("shake_timer") - delta
			cp.set_meta("shake_timer", t)
			var shake_offset := Vector2(randf_range(-3.0, 3.0), randf_range(-2.0, 2.0))
			cp.position = orig_pos + shake_offset
			if gfx:
				gfx.set("warning_tint", true)
				gfx.queue_redraw()

			if t <= 0.0:
				cp.set_meta("state", "fallen")
				cp.set_meta("fall_velocity", 120.0)
				cp.set_meta("regen_timer", 3.0)
				var col_node: CollisionShape2D = cp.get_child(0)
				if col_node:
					col_node.disabled = true

		elif state == "fallen":
			var v: float = cp.get_meta("fall_velocity") + 980.0 * delta
			cp.set_meta("fall_velocity", v)
			cp.position.y += v * delta
			if gfx:
				gfx.modulate.a = maxf(0.0, gfx.modulate.a - delta * 2.0)

			var regen: float = cp.get_meta("regen_timer") - delta
			cp.set_meta("regen_timer", regen)
			if regen <= 0.0:
				cp.position = orig_pos
				cp.set_meta("state", "idle")
				if gfx:
					gfx.modulate.a = 1.0
					gfx.set("warning_tint", false)
					gfx.queue_redraw()
				var col_node: CollisionShape2D = cp.get_child(0)
				if col_node:
					col_node.disabled = false

func _process_moving_platforms(delta: float) -> void:
	for mp in moving_platforms:
		if not is_instance_valid(mp):
			continue
		var base_pos: Vector2 = mp.get_meta("base_pos")
		var amp: Vector2 = mp.get_meta("amplitude")
		var speed_hz: float = mp.get_meta("speed_hz")
		var phase: float = mp.get_meta("phase") + delta * speed_hz
		mp.set_meta("phase", phase)
		mp.position = base_pos + amp * sin(phase)

# ------------------------------------------------------------------------------
# 6. ФИНИШ И НАГРАДЫ
# ------------------------------------------------------------------------------

func _on_finish_reached() -> void:
	is_game_finished = true
	player.velocity = Vector2.ZERO

	match current_level:
		1:
			TeamConfig.record_hq_event_action("visited_hq")
			TeamConfig.record_hq_event_action("parkour_checkpoint_1")
			TeamConfig.record_hq_event_action("drank_coffee")
			TeamConfig.record_hq_event_action("parkour_unlock_double_jump")
			max_unlocked_level = maxi(max_unlocked_level, 2)
		2:
			TeamConfig.record_hq_event_action("checked_archive")
			TeamConfig.record_hq_event_action("parkour_bounce_master")
			max_unlocked_level = maxi(max_unlocked_level, 3)
		3:
			TeamConfig.record_hq_event_action("visited_hq")
			TeamConfig.record_hq_event_action("parkour_checkpoint_1")
			TeamConfig.record_hq_event_action("drank_coffee")
			TeamConfig.record_hq_event_action("parkour_unlock_double_jump")
			TeamConfig.record_hq_event_action("checked_archive")
			TeamConfig.record_hq_event_action("parkour_bounce_master")
			TeamConfig.record_hq_event_action("used_telescope")
			TeamConfig.record_hq_event_action("parkour_finish")

	TeamConfig.record_daily_quest_progress(DailyQuestManager.TASK_PARKOUR, 1)
	_play_sfx_pitch(1.8)
	_show_victory_modal()

func _show_victory_modal() -> void:
	if victory_modal:
		victory_modal.queue_free()

	victory_modal = Control.new()
	victory_modal.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var overlay := ColorRect.new()
	overlay.color = Color(0, 0, 0, 0.82)
	overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	victory_modal.add_child(overlay)

	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(580, 400)
	panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.10, 0.14, 0.22, 0.98)
	sb.border_color = Color(1.0, 0.85, 0.35, 1.0)
	sb.set_border_width_all(3)
	sb.set_corner_radius_all(14)
	sb.content_margin_left = 24
	sb.content_margin_right = 24
	sb.content_margin_top = 22
	sb.content_margin_bottom = 22
	panel.add_theme_stylebox_override("panel", sb)
	victory_modal.add_child(panel)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 14)
	panel.add_child(vbox)

	var title := Label.new()
	var mins := int(session_time) / 60
	var secs := int(session_time) % 60
	
	if current_level == 3:
		title.text = "👑 ВЕРШИНА ЦИТАДЕЛИ ПОКОРЕНА!"
	else:
		title.text = "🏆 УРОВЕНЬ %d ЗАВЕРШЁН!" % current_level

	title.add_theme_font_size_override("font_size", 22)
	title.add_theme_color_override("font_color", Color(1.0, 0.88, 0.40))
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vbox.add_child(title)

	var desc := Label.new()
	var level_titles := {
		1: "«Неоновые крыши»",
		2: "«Антигравитационный шпиль»",
		3: "«Цитадель Памяти • Вершина»"
	}
	var cur_name: String = level_titles.get(current_level, "Уровень %d" % current_level)
	
	var reward_text := ""
	if current_level == 1:
		reward_text = "🎁 Награда за этап 1: ✨ 4 Блеска Свечения + 💰 100 Монет!"
	elif current_level == 2:
		reward_text = "🎁 Награда за этап 2: ✨ 6 Блеска Свечения + 💰 150 Монет!"
	else:
		reward_text = "🎁 ВСЕ 3 УРОВНЯ ПОКОРЕНЫ!\nСуммарно заработано: ✨ 20 Блеска, 💰 400 Монет и 4★ Световой конус на выбор!"

	desc.text = "Вы успешно преодолели полосу препятствий %s!\n\n⏱ Время прохождения: %02d:%02d\n⭐ Собрано Звёзд Памяти: %d / %d\n\n%s" % [
		cur_name, mins, secs, collected_stars, total_stars, reward_text
	]
	desc.add_theme_font_size_override("font_size", 14)
	desc.add_theme_color_override("font_color", Color(0.85, 0.90, 0.98))
	desc.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vbox.add_child(desc)

	var hbox_btns := HBoxContainer.new()
	hbox_btns.alignment = BoxContainer.ALIGNMENT_CENTER
	hbox_btns.add_theme_constant_override("separation", 16)
	vbox.add_child(hbox_btns)

	if current_level < 3:
		var btn_next := Button.new()
		btn_next.text = "▶ Следующий уровень: %d" % (current_level + 1)
		btn_next.custom_minimum_size = Vector2(240, 44)
		btn_next.add_theme_font_size_override("font_size", 14)
		var b_next_sb := StyleBoxFlat.new()
		b_next_sb.bg_color = Color(0.20, 0.70, 0.40)
		b_next_sb.set_corner_radius_all(8)
		btn_next.add_theme_stylebox_override("normal", b_next_sb)
		btn_next.add_theme_color_override("font_color", Color(0.05, 0.1, 0.05))
		btn_next.pressed.connect(func():
			load_level(current_level + 1)
		)
		hbox_btns.add_child(btn_next)

	var btn_claim := Button.new()
	btn_claim.text = "🎁 В меню за наградами"
	btn_claim.custom_minimum_size = Vector2(200, 44)
	btn_claim.add_theme_font_size_override("font_size", 14)
	var b_claim_sb := StyleBoxFlat.new()
	b_claim_sb.bg_color = Color(0.85, 0.65, 0.15)
	b_claim_sb.set_corner_radius_all(8)
	btn_claim.add_theme_stylebox_override("normal", b_claim_sb)
	btn_claim.add_theme_color_override("font_color", Color(0.1, 0.1, 0.15))
	btn_claim.pressed.connect(func():
		get_tree().change_scene_to_file("res://scenes/main_menu/main_menu.tscn")
	)
	hbox_btns.add_child(btn_claim)

	var btn_retry := Button.new()
	btn_retry.text = "🔄 Повторить"
	btn_retry.custom_minimum_size = Vector2(130, 44)
	btn_retry.add_theme_font_size_override("font_size", 14)
	btn_retry.pressed.connect(func():
		load_level(current_level)
	)
	hbox_btns.add_child(btn_retry)

	hud_layer.add_child(victory_modal)

# ------------------------------------------------------------------------------
# 7. ИНТЕРФЕЙС И ВЫБОР УРОВНЕЙ
# ------------------------------------------------------------------------------

func _build_hud() -> void:
	hud_layer = CanvasLayer.new()
	hud_layer.name = "ParkourHUD"
	add_child(hud_layer)

	var top_panel := PanelContainer.new()
	top_panel.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	top_panel.custom_minimum_size = Vector2(0, 50)
	var tp_sb := StyleBoxFlat.new()
	tp_sb.bg_color = Color(0.06, 0.08, 0.14, 0.90)
	tp_sb.border_color = Color(0.25, 0.35, 0.55, 0.8)
	tp_sb.set_border_width_all(1)
	tp_sb.content_margin_left = 20
	tp_sb.content_margin_right = 20
	top_panel.add_theme_stylebox_override("panel", tp_sb)
	hud_layer.add_child(top_panel)

	var hbox := HBoxContainer.new()
	hbox.add_theme_constant_override("separation", 20)
	top_panel.add_child(hbox)

	lbl_title = Label.new()
	lbl_title.text = "🏃 Уровень 1/3: «Неоновые крыши»"
	lbl_title.add_theme_font_size_override("font_size", 15)
	lbl_title.add_theme_color_override("font_color", Color(1.0, 0.88, 0.45))
	hbox.add_child(lbl_title)

	lbl_checkpoint = Label.new()
	lbl_checkpoint.text = "🚩 Старт"
	lbl_checkpoint.add_theme_font_size_override("font_size", 13)
	lbl_checkpoint.add_theme_color_override("font_color", Color(0.70, 0.85, 1.0))
	hbox.add_child(lbl_checkpoint)

	lbl_double_jump = Label.new()
	lbl_double_jump.text = "🪶 Двойной прыжок: " + ("АКТИВЕН" if has_double_jump else "ЗАКРЫТ")
	lbl_double_jump.add_theme_font_size_override("font_size", 13)
	lbl_double_jump.add_theme_color_override("font_color", Color(0.40, 0.90, 0.65) if has_double_jump else Color(0.6, 0.65, 0.75))
	hbox.add_child(lbl_double_jump)

	lbl_stars = Label.new()
	lbl_stars.text = "⭐ 0 / 10"
	lbl_stars.add_theme_font_size_override("font_size", 13)
	lbl_stars.add_theme_color_override("font_color", Color(1.0, 0.85, 0.20))
	hbox.add_child(lbl_stars)

	lbl_timer = Label.new()
	lbl_timer.text = "⏱ 00:00"
	lbl_timer.add_theme_font_size_override("font_size", 13)
	lbl_timer.add_theme_color_override("font_color", Color(0.85, 0.90, 0.98))
	hbox.add_child(lbl_timer)

	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hbox.add_child(spacer)

	var btn_levels := Button.new()
	btn_levels.text = "🗺️ Уровни"
	btn_levels.custom_minimum_size = Vector2(100, 32)
	btn_levels.add_theme_font_size_override("font_size", 12)
	btn_levels.pressed.connect(_toggle_level_select_modal)
	hbox.add_child(btn_levels)

	var btn_respawn := Button.new()
	btn_respawn.text = "🔄 Респавн"
	btn_respawn.custom_minimum_size = Vector2(95, 32)
	btn_respawn.add_theme_font_size_override("font_size", 12)
	btn_respawn.pressed.connect(_respawn_player_at_checkpoint)
	hbox.add_child(btn_respawn)

	var btn_menu := Button.new()
	btn_menu.text = "❌ Меню"
	btn_menu.custom_minimum_size = Vector2(80, 32)
	btn_menu.add_theme_font_size_override("font_size", 12)
	btn_menu.pressed.connect(func():
		get_tree().change_scene_to_file("res://scenes/main_menu/main_menu.tscn")
	)
	hbox.add_child(btn_menu)

	# Всплывающее уведомление
	notification_banner = PanelContainer.new()
	notification_banner.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
	notification_banner.position = Vector2(400, 60)
	var n_sb := StyleBoxFlat.new()
	n_sb.bg_color = Color(0.10, 0.14, 0.24, 0.95)
	n_sb.border_color = Color(0.40, 0.75, 1.0, 0.9)
	n_sb.set_border_width_all(2)
	n_sb.set_corner_radius_all(10)
	n_sb.content_margin_left = 16
	n_sb.content_margin_right = 16
	n_sb.content_margin_top = 8
	n_sb.content_margin_bottom = 8
	notification_banner.add_theme_stylebox_override("panel", n_sb)
	notification_banner.visible = false
	hud_layer.add_child(notification_banner)

	lbl_notification = Label.new()
	lbl_notification.add_theme_font_size_override("font_size", 14)
	lbl_notification.add_theme_color_override("font_color", Color(1.0, 0.95, 0.70))
	notification_banner.add_child(lbl_notification)

	# Нижняя подсказка управления
	var hint_lbl := Label.new()
	hint_lbl.text = "A / D / ← → : Бег   |   Пробел / W / ↑ : Прыжок   |   R : Респавн   |   L : Выбор уровня   |   Esc : Меню"
	hint_lbl.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	hint_lbl.position = Vector2(0, 680)
	hint_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint_lbl.add_theme_font_size_override("font_size", 12)
	hint_lbl.add_theme_color_override("font_color", Color(0.60, 0.68, 0.80, 0.85))
	hud_layer.add_child(hint_lbl)

func _toggle_level_select_modal() -> void:
	if level_select_modal and is_instance_valid(level_select_modal):
		level_select_modal.visible = not level_select_modal.visible
		return

	level_select_modal = Control.new()
	level_select_modal.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var overlay := ColorRect.new()
	overlay.color = Color(0, 0, 0, 0.75)
	overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	level_select_modal.add_child(overlay)

	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(500, 320)
	panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.12, 0.16, 0.24, 0.98)
	sb.border_color = Color(0.35, 0.65, 0.95, 1.0)
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(12)
	sb.set_content_margin_all(20)
	panel.add_theme_stylebox_override("panel", sb)
	level_select_modal.add_child(panel)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 14)
	panel.add_child(vbox)

	var title := Label.new()
	title.text = "🗺️ ВЫБОР УРОВНЯ ПАРКУРА"
	title.add_theme_font_size_override("font_size", 18)
	title.add_theme_color_override("font_color", Color(1.0, 0.88, 0.40))
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vbox.add_child(title)

	var levels_info := [
		{"id": 1, "name": "🌆 Уровень 1: Неоновые крыши", "theme": "Основы, Двойной прыжок, Батуты"},
		{"id": 2, "name": "🏛️ Уровень 2: Антигравитационный шпиль", "theme": "Врата скорости, Осыпающиеся плиты"},
		{"id": 3, "name": "🌌 Уровень 3: Цитадель Памяти • Вершина", "theme": "Апогей, Аврора, Алтарь Памяти"}
	]

	for l_data in levels_info:
		var l_id: int = l_data["id"]
		var is_unlocked: bool = (l_id <= max_unlocked_level)

		var hbox_lvl := HBoxContainer.new()
		hbox_lvl.add_theme_constant_override("separation", 12)
		vbox.add_child(hbox_lvl)

		var btn_play := Button.new()
		btn_play.text = ("▶ " if is_unlocked else "🔒 ") + String(l_data["name"])
		btn_play.custom_minimum_size = Vector2(350, 40)
		btn_play.disabled = not is_unlocked
		btn_play.add_theme_font_size_override("font_size", 13)
		var bsb := StyleBoxFlat.new()
		bsb.bg_color = Color(0.20, 0.30, 0.48) if is_unlocked else Color(0.14, 0.16, 0.22)
		bsb.set_corner_radius_all(8)
		btn_play.add_theme_stylebox_override("normal", bsb)
		btn_play.pressed.connect(func():
			level_select_modal.visible = false
			load_level(l_id)
		)
		hbox_lvl.add_child(btn_play)

	var btn_close := Button.new()
	btn_close.text = "Закрыть"
	btn_close.custom_minimum_size = Vector2(0, 36)
	btn_close.pressed.connect(func():
		level_select_modal.visible = false
	)
	vbox.add_child(btn_close)

	hud_layer.add_child(level_select_modal)

func _update_hud_display() -> void:
	if lbl_title:
		var names := {
			1: "🏃 Уровень 1/3: «Неоновые крыши»",
			2: "🏛️ Уровень 2/3: «Антигравитационный шпиль»",
			3: "🌌 Уровень 3/3: «Цитадель Памяти • Вершина»"
		}
		lbl_title.text = names.get(current_level, "Уровень %d" % current_level)

	if lbl_checkpoint:
		lbl_checkpoint.text = "🚩 Чекпоинт: " + ("Старт" if current_checkpoint_id == 0 else "Сектор %d" % current_checkpoint_id)
	if lbl_double_jump:
		lbl_double_jump.text = "🪶 Двойной прыжок: " + ("АКТИВЕН" if has_double_jump else "ЗАКРЫТ")
		lbl_double_jump.add_theme_color_override("font_color", Color(0.40, 0.90, 0.65) if has_double_jump else Color(0.6, 0.65, 0.75))
	if lbl_stars:
		lbl_stars.text = "⭐ %d / %d" % [collected_stars, total_stars]

func _update_hud_timer() -> void:
	if lbl_timer:
		var mins := int(session_time) / 60
		var secs := int(session_time) % 60
		lbl_timer.text = "⏱ %02d:%02d" % [mins, secs]
	if notif_timer > 0.0:
		notif_timer -= get_process_delta_time()
		if notif_timer <= 0.0 and notification_banner:
			notification_banner.visible = false

func _show_notification(text: String) -> void:
	if lbl_notification and notification_banner:
		lbl_notification.text = text
		notification_banner.visible = true
		notif_timer = 2.8

func _play_sfx_pitch(pitch: float) -> void:
	var sfx_path := "res://assets/audio/undertale_damage_taken.mp3"
	if ResourceLoader.exists(sfx_path):
		var p := AudioStreamPlayer.new()
		p.stream = load(sfx_path)
		p.volume_db = -12.0
		p.pitch_scale = pitch
		p.finished.connect(p.queue_free)
		add_child(p)
		p.play()

func _unhandled_input(event: InputEvent) -> void:
	if not (event is InputEventKey):
		return
	var ke := event as InputEventKey
	if not ke.pressed or ke.echo:
		return
	if ke.keycode == KEY_R:
		_respawn_player_at_checkpoint()
	elif ke.keycode == KEY_L or ke.keycode == KEY_M:
		_toggle_level_select_modal()
	elif ke.keycode == KEY_ESCAPE:
		if level_select_modal and level_select_modal.visible:
			level_select_modal.visible = false
		elif victory_modal and victory_modal.visible:
			get_tree().change_scene_to_file("res://scenes/main_menu/main_menu.tscn")
		else:
			get_tree().change_scene_to_file("res://scenes/main_menu/main_menu.tscn")
