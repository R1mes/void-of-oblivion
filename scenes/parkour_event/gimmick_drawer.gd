extends Node2D

@export var gimmick_type: String = "bounce_pad"
@export var is_active: bool = false

var anim_phase: float = 0.0

func _process(delta: float) -> void:
	anim_phase += delta * 3.0
	queue_redraw()

func _draw() -> void:
	match gimmick_type:
		"bounce_pad":
			_draw_bounce_pad()
		"speed_gate":
			_draw_speed_gate()
		"double_jump_crystal":
			_draw_double_jump_crystal()
		"checkpoint":
			_draw_checkpoint()
		"star":
			_draw_star()
		"finish_altar":
			_draw_finish_altar()

func _draw_bounce_pad() -> void:
	# База
	var base_rect := Rect2(-30, -6, 60, 6)
	draw_rect(base_rect, Color(0.18, 0.22, 0.32), true)
	draw_rect(base_rect, Color(0.4, 0.6, 0.8), false, 1.2)

	# Пружины
	var coil_col := Color(0.85, 0.75, 0.25)
	for i in range(-2, 3):
		var cx := float(i) * 11.0
		draw_line(Vector2(cx, -6), Vector2(cx + 4, -12), coil_col, 2.0)
		draw_line(Vector2(cx + 4, -12), Vector2(cx, -18), coil_col, 2.0)

	# Прыжковая поверхность
	var surf_pulse := (sin(anim_phase * 2.0) + 1.0) * 0.5
	var surf_col := Color(0.3, 0.95, 0.55).lerp(Color(1.0, 0.9, 0.3), surf_pulse)
	var surf_rect := Rect2(-28, -22, 56, 5)
	draw_rect(surf_rect, surf_col, true)
	draw_rect(surf_rect, Color(1.0, 1.0, 1.0, 0.9), false, 1.2)

func _draw_speed_gate() -> void:
	var pulse := (sin(anim_phase * 3.0) + 1.0) * 0.5
	var col := Color(1.0, 0.8, 0.2, 0.7 + 0.3 * pulse)

	# Стойки врат
	draw_line(Vector2(-18, 0), Vector2(-18, -65), Color(0.3, 0.5, 0.8, 0.8), 2.5)
	draw_line(Vector2(18, 0), Vector2(18, -65), Color(0.3, 0.5, 0.8, 0.8), 2.5)
	draw_line(Vector2(-18, -65), Vector2(18, -65), Color(0.4, 0.7, 1.0, 0.9), 2.5)

	# Стрелки ускорения >>
	var shift := fmod(anim_phase * 15.0, 20.0) - 10.0
	for arrow_x: float in [-8.0, 6.0]:
		var ax: float = arrow_x + shift * 0.2
		draw_line(Vector2(ax - 5, -45), Vector2(ax + 3, -35), col, 2.5)
		draw_line(Vector2(ax + 3, -35), Vector2(ax - 5, -25), col, 2.5)

func _draw_double_jump_crystal() -> void:
	var bob := sin(anim_phase * 1.5) * 6.0
	var c_center := Vector2(0, bob)
	var pulse := (cos(anim_phase * 2.5) + 1.0) * 0.5

	# Аура кристалла
	draw_circle(c_center, 18.0 + pulse * 4.0, Color(0.2, 0.85, 1.0, 0.25 + 0.15 * pulse))

	# Ромб / Кристалл
	var pts: PackedVector2Array = [
		c_center + Vector2(0, -18),
		c_center + Vector2(14, 0),
		c_center + Vector2(0, 18),
		c_center + Vector2(-14, 0)
	]
	draw_colored_polygon(pts, Color(0.3, 0.9, 1.0, 0.85))
	draw_polyline(pts + PackedVector2Array([pts[0]]), Color(1.0, 1.0, 1.0, 0.95), 2.0)

	# Внутренняя грань
	draw_line(c_center + Vector2(0, -18), c_center + Vector2(0, 18), Color(1.0, 1.0, 1.0, 0.6), 1.2)
	draw_line(c_center + Vector2(-14, 0), c_center + Vector2(14, 0), Color(1.0, 1.0, 1.0, 0.6), 1.2)

func _draw_checkpoint() -> void:
	var col := Color(1.0, 0.85, 0.25) if is_active else Color(0.3, 0.6, 0.95)
	
	# Пилон
	draw_line(Vector2(0, 0), Vector2(0, -75), Color(0.25, 0.35, 0.5), 3.0)
	draw_circle(Vector2(0, -75), 5.0, col)

	# Флаг / Световой вымпел
	var wave := sin(anim_phase * 2.5) * 4.0
	var flag_pts: PackedVector2Array = [
		Vector2(0, -75),
		Vector2(26, -65 + wave),
		Vector2(0, -55)
	]
	draw_colored_polygon(flag_pts, Color(col.r, col.g, col.b, 0.75))
	draw_polyline(flag_pts + PackedVector2Array([flag_pts[0]]), Color(1, 1, 1, 0.8), 1.2)

	# Сияние активного чекпоинта
	if is_active:
		var pulse := (sin(anim_phase * 3.0) + 1.0) * 0.5
		draw_circle(Vector2(0, -75), 14.0 + pulse * 6.0, Color(1.0, 0.85, 0.2, 0.25))

func _draw_star() -> void:
	var bob := sin(anim_phase * 2.0) * 5.0
	var center := Vector2(0, bob)
	var r_outer := 12.0
	var r_inner := 5.5
	var pts: PackedVector2Array = []
	for i in range(10):
		var angle := float(i) * PI / 5.0 - PI * 0.5
		var r := r_outer if (i % 2 == 0) else r_inner
		pts.append(center + Vector2(cos(angle) * r, sin(angle) * r))

	draw_circle(center, 14.0, Color(1.0, 0.85, 0.2, 0.22))
	draw_colored_polygon(pts, Color(1.0, 0.88, 0.25))
	draw_polyline(pts + PackedVector2Array([pts[0]]), Color(1.0, 1.0, 0.8, 0.9), 1.5)

func _draw_finish_altar() -> void:
	# Алтарь вершины
	var dais_rect := Rect2(-35, -12, 70, 12)
	draw_rect(dais_rect, Color(0.25, 0.32, 0.48), true)
	draw_rect(dais_rect, Color(0.9, 0.8, 0.4), false, 2.0)

	# Портал света
	var rot := anim_phase * 1.5
	var p_center := Vector2(0, -65)
	draw_circle(p_center, 30.0, Color(0.95, 0.85, 0.35, 0.2))
	draw_arc(p_center, 28.0, rot, rot + TAU * 0.8, 32, Color(1.0, 0.88, 0.35, 0.9), 2.5)
	draw_arc(p_center, 20.0, -rot, -rot + TAU * 0.7, 24, Color(0.4, 0.9, 1.0, 0.8), 2.0)
	draw_circle(p_center, 8.0, Color(1.0, 1.0, 0.9))
