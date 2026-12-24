class_name PlayerAvatar2D
extends CharacterBody2D

const HQInteractable2D = preload("res://scenes/empyrean_hq_2d/hq_interactable_2d.gd")

signal focused_interactable_changed(interactable: HQInteractable2D)
signal speed_buff_changed(remaining_sec: float, multiplier: float)
signal character_switched(char_id: String, char_name: String)

@export var character_id: String = "marina"
@export var base_speed: float = 250.0
@export var acceleration: float = 1600.0
@export var friction: float = 1800.0

var speed_multiplier: float = 1.0
var speed_buff_timer: float = 0.0

var facing_direction: Vector2 = Vector2.DOWN
var is_moving: bool = false
var walk_phase: float = 0.0
var step_particle_timer: float = 0.0

var sprite_node: Sprite2D = null
var marina_spritesheet: Texture2D = null

var current_focused_interactable: HQInteractable2D = null
var nearby_interactables: Array[HQInteractable2D] = []

# Данные персонажей Эмпирейцев
const CHAR_PROFILES := {
	"marina": {
		"name": "Марина",
		"title": "Хранитель небес",
		"faction": "Хранители небес / Эмпирейцы",
		"primary_color": Color(0.28, 0.78, 0.98), # Azure
		"accent_color": Color(0.99, 0.88, 0.28),  # Solar Gold
		"hair_color": Color(0.85, 0.94, 1.0),     # Silver-cyan
		"portrait_path": "res://assets/characters/marina.jpg"
	},
	"isaac": {
		"name": "Айзек",
		"title": "Глава Верховного Совета",
		"faction": "Эмпирейцы / Академия",
		"primary_color": Color(0.20, 0.35, 0.55), # Navy Blue
		"accent_color": Color(0.99, 0.88, 0.28),  # Solar Gold
		"hair_color": Color(0.18, 0.18, 0.22),    # Dark Raven
		"portrait_path": "res://assets/characters/isaac.jpg"
	},
	"joan": {
		"name": "Жоан",
		"title": "Проводник Памяти",
		"faction": "Эмпирейцы",
		"primary_color": Color(0.65, 0.50, 0.95), # Spectral Violet
		"accent_color": Color(0.99, 0.88, 0.28),  # Solar Gold
		"hair_color": Color(0.92, 0.88, 0.98),    # Ethereal Lilac
		"portrait_path": "res://assets/characters/joan_spirit.jpg"
	},
	"sara": {
		"name": "Сара",
		"title": "Верховный Жрец Света",
		"faction": "Эмпирейцы / Академия",
		"primary_color": Color(0.98, 0.75, 0.30), # Radiant Amber
		"accent_color": Color(1.0, 0.95, 0.65),   # Holy Light
		"hair_color": Color(0.98, 0.88, 0.55),    # Golden Blonde
		"portrait_path": "res://assets/characters/sara.jpg"
	}
}

var interaction_detector: Area2D = null

func _init() -> void:
	add_to_group("player")
	collision_layer = 1 # layer 1: player
	collision_mask = 4  # layer 3/4: walls and furniture

func _ready() -> void:
	# Физическая коллизия тела
	var col_shape := CollisionShape2D.new()
	var circle := CircleShape2D.new()
	circle.radius = 16.0
	col_shape.shape = circle
	col_shape.position = Vector2(0, 4)
	add_child(col_shape)
	
	# Детектор ближайших интерактивных объектов
	interaction_detector = Area2D.new()
	interaction_detector.collision_layer = 0
	interaction_detector.collision_mask = 2 # layer 2: interactables
	var det_shape := CollisionShape2D.new()
	var det_circle := CircleShape2D.new()
	det_circle.radius = 75.0
	det_shape.shape = det_circle
	interaction_detector.add_child(det_shape)
	add_child(interaction_detector)

	interaction_detector.area_entered.connect(_on_interactable_entered)
	interaction_detector.area_exited.connect(_on_interactable_exited)

	# Пиксель-арт спрайт для Марины (Undertale-style)
	sprite_node = Sprite2D.new()
	sprite_node.name = "AvatarSprite"
	sprite_node.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	sprite_node.hframes = 4
	sprite_node.vframes = 4
	sprite_node.scale = Vector2(1.8, 1.8)
	sprite_node.position = Vector2(0, -18)
	add_child(sprite_node)
	
	if ResourceLoader.exists("res://assets/characters/marina_pixel_spritesheet.png"):
		marina_spritesheet = load("res://assets/characters/marina_pixel_spritesheet.png") as Texture2D
		sprite_node.texture = marina_spritesheet
	
	_update_avatar_visuals()

func set_character(char_id: String) -> void:
	if not char_id in CHAR_PROFILES:
		char_id = "marina"
	character_id = char_id
	var profile: Dictionary = CHAR_PROFILES[char_id]
	_update_avatar_visuals()
	character_switched.emit(char_id, profile["name"])
	queue_redraw()

func _update_avatar_visuals() -> void:
	if sprite_node:
		if character_id == "marina" and marina_spritesheet:
			sprite_node.texture = marina_spritesheet
			sprite_node.visible = true
			_update_sprite_frame()
		else:
			sprite_node.visible = false

func _update_sprite_frame() -> void:
	if not sprite_node or not sprite_node.visible:
		return
	var row := 0
	if abs(facing_direction.x) > abs(facing_direction.y):
		row = 2 if facing_direction.x < 0 else 3
	else:
		row = 1 if facing_direction.y < 0 else 0
	
	var col := (int(walk_phase) % 4) if is_moving else 0
	sprite_node.frame = row * 4 + col

func get_character_profile() -> Dictionary:
	return CHAR_PROFILES.get(character_id, CHAR_PROFILES["marina"])

func apply_speed_buff(multiplier: float, duration: float) -> void:
	speed_multiplier = multiplier
	speed_buff_timer = duration
	speed_buff_changed.emit(speed_buff_timer, speed_multiplier)

func _physics_process(delta: float) -> void:
	# 1. Обновление баффов скорости
	if speed_buff_timer > 0.0:
		speed_buff_timer -= delta
		if speed_buff_timer <= 0.0:
			speed_buff_timer = 0.0
			speed_multiplier = 1.0
		speed_buff_changed.emit(speed_buff_timer, speed_multiplier)

	# 2. Опрос управления перемещением (WASD и стрелочки)
	var input_vec := Vector2.ZERO
	if Input.is_physical_key_pressed(KEY_W) or Input.is_physical_key_pressed(KEY_UP):
		input_vec.y -= 1.0
	if Input.is_physical_key_pressed(KEY_S) or Input.is_physical_key_pressed(KEY_DOWN):
		input_vec.y += 1.0
	if Input.is_physical_key_pressed(KEY_A) or Input.is_physical_key_pressed(KEY_LEFT):
		input_vec.x -= 1.0
	if Input.is_physical_key_pressed(KEY_D) or Input.is_physical_key_pressed(KEY_RIGHT):
		input_vec.x += 1.0

	input_vec = input_vec.normalized()
	
	if input_vec != Vector2.ZERO:
		facing_direction = input_vec
		is_moving = true
		walk_phase += delta * 12.0
		var target_vel := input_vec * (base_speed * speed_multiplier)
		velocity = velocity.move_toward(target_vel, acceleration * delta)
	else:
		is_moving = false
		walk_phase = 0.0
		velocity = velocity.move_toward(Vector2.ZERO, friction * delta)

	move_and_slide()

	_update_sprite_frame()

	# 3. Обновление фокуса интерактивных объектов
	_update_focused_interactable()

	# Перерисовка персонажа
	queue_redraw()

func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.physical_keycode == KEY_E or event.physical_keycode == KEY_SPACE:
			interact_with_current()

func interact_with_current() -> void:
	if current_focused_interactable and is_instance_valid(current_focused_interactable):
		current_focused_interactable.trigger_interaction(self)

func _on_interactable_entered(area: Area2D) -> void:
	if area is HQInteractable2D and not nearby_interactables.has(area):
		nearby_interactables.append(area)
		_update_focused_interactable()

func _on_interactable_exited(area: Area2D) -> void:
	if area is HQInteractable2D:
		nearby_interactables.erase(area)
		if current_focused_interactable == area:
			current_focused_interactable.set_focused(false)
			current_focused_interactable = null
			focused_interactable_changed.emit(null)
		_update_focused_interactable()

func _update_focused_interactable() -> void:
	var closest: HQInteractable2D = null
	var min_dist: float = 999999.0

	for item in nearby_interactables:
		if not is_instance_valid(item):
			continue
		var d := global_position.distance_to(item.global_position)
		if d < min_dist:
			min_dist = d
			closest = item

	if closest != current_focused_interactable:
		if current_focused_interactable and is_instance_valid(current_focused_interactable):
			current_focused_interactable.set_focused(false)
		
		current_focused_interactable = closest
		
		if current_focused_interactable:
			current_focused_interactable.set_focused(true)
		
		focused_interactable_changed.emit(current_focused_interactable)

func _draw() -> void:
	var profile: Dictionary = get_character_profile()
	var accent_col: Color = profile["accent_color"]
	
	# 1. Мягкая эллиптическая тень
	draw_ellipse_shape(Vector2(0, 10), 22.0, 9.0, Color(0.0, 0.0, 0.0, 0.42))
	
	# 2. Аура баффа скорости (если активен)
	if speed_multiplier > 1.0:
		var pulse := (sin(Time.get_ticks_msec() * 0.008) + 1.0) * 0.5
		var aura_col := Color(1.0, 0.85, 0.3, 0.25 + 0.15 * pulse)
		draw_circle(Vector2(0, -12), 26.0 + pulse * 4.0, aura_col)

	# 3. Плашка с именем персонажа над головой
	var name_text: String = profile["name"]
	var name_w := 80.0
	var name_rect := Rect2(Vector2(-name_w * 0.5, -58.0), Vector2(name_w, 16.0))
	draw_rect(name_rect, Color(0.05, 0.08, 0.14, 0.75), true)
	draw_rect(name_rect, accent_col * Color(1, 1, 1, 0.5), false, 1.0)
	draw_string(
		ThemeDB.fallback_font,
		Vector2(-name_w * 0.5, name_rect.position.y + 12.0),
		name_text,
		HORIZONTAL_ALIGNMENT_CENTER,
		name_w,
		10,
		Color(1.0, 0.95, 0.75)
	)

	# Если активен спрайт (Марина), тело уже отрисовано пиксельным спрайтом
	if sprite_node and sprite_node.visible:
		return

	var primary_col: Color = profile["primary_color"]
	var hair_col: Color = profile["hair_color"]
	var bob_y := sin(walk_phase) * (2.5 if is_moving else 0.0)
	var sway_x := cos(walk_phase * 0.5) * (1.2 if is_moving else 0.0)
	
	# 3. Мантия / Одежда Эмпирейцев
	var body_center := Vector2(sway_x, -4 + bob_y)
	# Основной плащ
	draw_circle(body_center + Vector2(0, 2), 16.0, primary_col)
	# Золотая окантовка воротника/плаща
	draw_arc(body_center + Vector2(0, 2), 16.0, 0, TAU, 24, accent_col, 2.0)
	# Золотая солнечная пряжка / эмблема Эмпирейцев
	draw_circle(body_center + Vector2(0, -2), 4.5, accent_col)
	draw_arc(body_center + Vector2(0, -2), 4.5, 0, TAU, 12, Color(1.0, 1.0, 1.0, 0.9), 1.2)
	
	# 4. Голова
	var head_center := Vector2(sway_x * 0.8, -22 + bob_y)
	# Кожа лица
	draw_circle(head_center, 11.5, Color(0.98, 0.88, 0.80))
	# Волосы
	draw_circle(head_center + Vector2(0, -3), 12.0, hair_col)
	# Челка / пряди
	var hair_pts: PackedVector2Array = [
		head_center + Vector2(-12, -2),
		head_center + Vector2(12, -2),
		head_center + Vector2(7, 3),
		head_center + Vector2(0, 5),
		head_center + Vector2(-7, 3)
	]
	draw_colored_polygon(hair_pts, hair_col)
	
	# 5. Особые аксессуары персонажа
	if character_id == "sara":
		# Сияющий золотой нимб над головой
		draw_arc(head_center + Vector2(0, -16), 9.0, 0, TAU, 20, Color(1.0, 0.92, 0.45, 0.9), 2.0)
		draw_circle(head_center + Vector2(0, -16), 3.0, Color(1.0, 1.0, 0.8, 0.6))
	elif character_id == "marina":
		# Небесные кристаллы / ленты
		draw_circle(head_center + Vector2(-13, 0), 3.0, primary_col)
		draw_circle(head_center + Vector2(13, 0), 3.0, primary_col)
	elif character_id == "isaac":
		# Тактический окуляр / очки
		draw_line(head_center + Vector2(-6, 0), head_center + Vector2(6, 0), Color(0.2, 0.85, 0.95, 0.9), 2.0)
	elif character_id == "joan":
		# Духовные огоньки
		var wisp_offset := sin(Time.get_ticks_msec() * 0.005) * 6.0
		draw_circle(head_center + Vector2(-16, -10 + wisp_offset), 3.5, Color(0.85, 0.75, 1.0, 0.75))
		draw_circle(head_center + Vector2(16, -8 - wisp_offset), 3.0, Color(0.85, 0.75, 1.0, 0.75))

	# 6. Взгляд / Глаза по направлению движения
	var eye_offset := facing_direction.normalized() * 3.5
	if facing_direction.y >= -0.2: # если не смотрит строго назад
		draw_circle(head_center + Vector2(-4, 0) + eye_offset, 1.6, Color(0.12, 0.15, 0.25))
		draw_circle(head_center + Vector2(4, 0) + eye_offset, 1.6, Color(0.12, 0.15, 0.25))

func draw_ellipse_shape(center: Vector2, rx: float, ry: float, col: Color) -> void:
	var pts: PackedVector2Array = []
	var count := 20
	for i in range(count):
		var angle := float(i) * TAU / float(count)
		pts.append(center + Vector2(cos(angle) * rx, sin(angle) * ry))
	draw_colored_polygon(pts, col)
