class_name HQInteractable2D
extends Area2D

signal interacted(interactable: Area2D, player: Node2D)
signal player_entered(interactable: Area2D)
signal player_exited(interactable: Area2D)

@export var interact_id: String = ""
@export var title: String = "Объект"
@export var prompt_text: String = "Взаимодействовать"
@export var interact_type: String = "inspect" # "elevator", "coffee", "tactics", "archive", "npc", "telescope", "armory", "server"
@export var icon_emoji: String = "✨"
@export var glow_color: Color = Color(0.99, 0.88, 0.28, 0.8) # Empyrean gold
@export var dialog_data: Dictionary = {}

var is_focused: bool = false
var is_player_in_range: bool = false
var _bob_timer: float = 0.0
var _pulse_phase: float = 0.0

var collision_shape: CollisionShape2D = null

func _init() -> void:
	monitoring = true
	monitorable = true
	collision_layer = 2 # layer 2 for interactables
	collision_mask = 1  # layer 1 for player

func _ready() -> void:
	# Настройка формы коллизии для зоны взаимодействия
	if not has_node("CollisionShape2D"):
		collision_shape = CollisionShape2D.new()
		var circle := CircleShape2D.new()
		circle.radius = 55.0
		collision_shape.shape = circle
		add_child(collision_shape)
	else:
		collision_shape = get_node("CollisionShape2D") as CollisionShape2D

	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)

func _process(delta: float) -> void:
	_bob_timer += delta * 2.8
	_pulse_phase += delta * 3.5
	queue_redraw()

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player") or body.name == "Player":
		is_player_in_range = true
		player_entered.emit(self)

func _on_body_exited(body: Node2D) -> void:
	if body.is_in_group("player") or body.name == "Player":
		is_player_in_range = false
		is_focused = false
		player_exited.emit(self)

func set_focused(val: bool) -> void:
	is_focused = val
	queue_redraw()

func trigger_interaction(player: Node2D) -> void:
	interacted.emit(self, player)

func _draw() -> void:
	var float_y := sin(_bob_timer) * 4.0
	var pulse := (sin(_pulse_phase) + 1.0) * 0.5 # 0.0 .. 1.0
	
	# 1. Голографический диск на полу
	var ring_col := glow_color
	ring_col.a = (0.25 + 0.25 * pulse) if is_focused else 0.15
	draw_circle(Vector2.ZERO, 38.0 + (pulse * 4.0 if is_focused else 0.0), ring_col)
	
	var outer_ring_col := glow_color
	outer_ring_col.a = 0.6 if is_focused else 0.3
	draw_arc(Vector2.ZERO, 38.0, 0, TAU, 32, outer_ring_col, 2.0 if is_focused else 1.0)
	
	# Небольшие направляющие засечки по кругу
	for i in range(4):
		var angle := float(i) * (PI / 2.0) + (_bob_timer * 0.2)
		var p1 := Vector2(cos(angle), sin(angle)) * 34.0
		var p2 := Vector2(cos(angle), sin(angle)) * 42.0
		draw_line(p1, p2, outer_ring_col, 1.5)
	
	# 2. Иконка-эмодзи над объектом
	var icon_pos := Vector2(-12, -45.0 + float_y)
	draw_string(ThemeDB.fallback_font, icon_pos, icon_emoji, HORIZONTAL_ALIGNMENT_CENTER, -1, 24)

	# 3. Всплывающая плашка действия при фокусе игрока
	if is_focused:
		var prompt_str := "[E] " + prompt_text
		var font_size := 13
		var text_width := 130.0
		var badge_rect := Rect2(Vector2(-text_width * 0.5, -82.0 + float_y), Vector2(text_width, 26.0))
		
		# Тень плашки
		draw_rect(Rect2(badge_rect.position + Vector2(0, 3), badge_rect.size), Color(0.0, 0.0, 0.0, 0.5), true)
		# Фон плашки
		var bg_col := Color(0.07, 0.10, 0.16, 0.95)
		draw_rect(badge_rect, bg_col, true)
		# Золотистая рамка
		var border_col := glow_color
		border_col.a = 0.9 + 0.1 * pulse
		draw_rect(badge_rect, border_col, false, 1.5)
		# Стрелочка вниз к объекту
		var arrow_pts: PackedVector2Array = [
			Vector2(-5, badge_rect.end.y),
			Vector2(5, badge_rect.end.y),
			Vector2(0, badge_rect.end.y + 5)
		]
		draw_colored_polygon(arrow_pts, border_col)
		# Текст плашки
		draw_string(
			ThemeDB.fallback_font,
			Vector2(-text_width * 0.5, badge_rect.position.y + 18.0),
			prompt_str,
			HORIZONTAL_ALIGNMENT_CENTER,
			text_width,
			font_size,
			Color(1.0, 0.95, 0.7)
		)
