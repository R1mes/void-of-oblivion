class_name NaamaLDLordVFX
extends Control

## Огненная аура «Лорд Опустошения» вокруг карточки усиленного союзника (Наама • Пожирательница света)

var _time: float = 0.0
var _active: bool = false
var _embers: Array[Dictionary] = []

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_preset(Control.PRESET_FULL_RECT)
	z_index = 4
	_init_embers()
	visible = false

func _init_embers() -> void:
	_embers.clear()
	var rng := RandomNumberGenerator.new()
	rng.seed = 90421
	for i in range(18):
		_embers.append({
			"side": i % 4,
			"u": rng.randf(),
			"phase": rng.randf() * TAU,
			"speed": rng.randf_range(0.55, 1.35),
			"size": rng.randf_range(1.8, 4.2),
			"drift": rng.randf_range(-8.0, 8.0),
		})

func set_active(active: bool) -> void:
	if _active == active:
		return
	_active = active
	visible = active
	set_process(active)
	if active:
		queue_redraw()

func _process(delta: float) -> void:
	if not _active:
		return
	_time += delta
	queue_redraw()

func _draw() -> void:
	if not _active:
		return
	var r := Rect2(Vector2.ZERO, size)
	if r.size.x < 10.0 or r.size.y < 10.0:
		return

	var pulse: float = 0.72 + 0.28 * sin(_time * 4.2)

	# 1. Внешнее тёплое пламенное свечение по периметру карточки
	draw_rect(r.grow(2.0), Color(1.0, 0.24, 0.06, 0.26 * pulse), false, 5.0)
	draw_rect(r.grow(-1.0), Color(1.0, 0.56, 0.14, 0.62 * pulse), false, 2.2)
	draw_rect(r.grow(-3.0), Color(1.0, 0.86, 0.42, 0.35 * pulse), false, 1.2)

	# 2. Танцующие языки пламени по нижнему и боковым краям карточки
	var flame_count: int = 10
	for i in range(flame_count):
		var t_norm: float = (float(i) + 0.5) / float(flame_count)
		var bx: float = r.size.x * t_norm
		var sway: float = sin(_time * 5.2 + float(i) * 1.35) * 4.5
		var fh: float = (9.0 + 7.5 * (0.5 + 0.5 * sin(_time * 6.8 + float(i) * 2.1)))
		var fw: float = 6.5
		var base_y: float = r.size.y - 1.0
		var poly := PackedVector2Array([
			Vector2(bx - fw, base_y),
			Vector2(bx + sway, base_y - fh),
			Vector2(bx + fw, base_y),
		])
		draw_colored_polygon(poly, Color(1.0, 0.32, 0.06, 0.45 * pulse))
		var inner_poly := PackedVector2Array([
			Vector2(bx - fw * 0.48, base_y),
			Vector2(bx + sway * 0.7, base_y - fh * 0.62),
			Vector2(bx + fw * 0.48, base_y),
		])
		draw_colored_polygon(inner_poly, Color(1.0, 0.82, 0.30, 0.58 * pulse))

	# 3. Поднимающиеся искры вокруг краёв карточки
	for e in _embers:
		var prog: float = fmod(_time * float(e.speed) + float(e.phase) / TAU, 1.0)
		var pos := Vector2.ZERO
		var side: int = int(e.side)
		if side == 0:
			# Левый край — искры летят вверх
			pos = Vector2(2.0 + sin(_time * 3.0 + float(e.phase)) * 3.5, r.size.y * (1.0 - prog))
		elif side == 1:
			# Правый край — искры летят вверх
			pos = Vector2(r.size.x - 2.0 + cos(_time * 3.2 + float(e.phase)) * 3.5, r.size.y * (1.0 - prog))
		elif side == 2:
			# Нижний край — искры вырываются вверх
			pos = Vector2(r.size.x * float(e.u) + float(e.drift) * prog, r.size.y - prog * 26.0)
		else:
			# Верхний край — искры тлеют вверх
			pos = Vector2(r.size.x * float(e.u) + float(e.drift) * prog, 3.0 - prog * 14.0)
		var alpha: float = sin(prog * PI) * 0.85
		var rad: float = float(e.size) * (1.0 - prog * 0.45)
		draw_circle(pos, rad * 1.6, Color(1.0, 0.35, 0.08, alpha * 0.35))
		draw_circle(pos, rad, Color(1.0, 0.85, 0.38, alpha))
