extends Node2D

@export var platform_size: Vector2 = Vector2(100, 30)
@export var platform_color: Color = Color(0.2, 0.3, 0.45)
@export var is_crumbling: bool = false
@export var warning_tint: bool = false

func _draw() -> void:
	var half_w := platform_size.x * 0.5
	var half_h := platform_size.y * 0.5
	var rect := Rect2(-half_w, -half_h, platform_size.x, platform_size.y)

	var fill_col := platform_color
	var border_col := platform_color.lightened(0.4)

	if is_crumbling:
		if warning_tint:
			fill_col = Color(0.75, 0.25, 0.15, 0.95)
			border_col = Color(1.0, 0.6, 0.2, 1.0)
		else:
			fill_col = Color(0.40, 0.28, 0.22, 0.95)
			border_col = Color(0.85, 0.55, 0.35, 0.8)

	# 1. Тело платформы
	draw_rect(rect, fill_col, true)
	
	# 2. Неоновая окантовка
	draw_rect(rect, border_col, false, 1.5)

	# 3. Сияющая верхняя линия
	var top_line_col := Color(0.4, 0.85, 1.0, 0.95) if not is_crumbling else (Color(1.0, 0.8, 0.3, 1.0) if warning_tint else Color(0.9, 0.7, 0.4, 0.8))
	draw_line(Vector2(-half_w, -half_h), Vector2(half_w, -half_h), top_line_col, 2.5)

	# 4. Если разрушающаяся - рисуем трещины
	if is_crumbling:
		var crack_col := Color(1.0, 0.9, 0.5, 0.85) if warning_tint else Color(0.2, 0.15, 0.1, 0.6)
		draw_line(Vector2(-half_w * 0.4, -half_h), Vector2(-half_w * 0.2, half_h * 0.2), crack_col, 1.5)
		draw_line(Vector2(-half_w * 0.2, half_h * 0.2), Vector2(0, -half_h * 0.3), crack_col, 1.2)
		draw_line(Vector2(half_w * 0.1, -half_h), Vector2(half_w * 0.3, half_h * 0.5), crack_col, 1.5)
