extends Control
class_name MusienkoLDZoneVFX

## Визуальный оверлей зоны «Молчание Бытия» Мусиенко • Пожирателя света:
## хаотичные спутанные клубки колючей проволоки и торчащие под разными углами окровавленные лезвия по краям и углам экрана.
## top_level = true + z_index = 5: поверх поля боя, но СТРОГО ПОД анимациями Сверхспособностей и модалками.

var _time: float = 0.0
var _active: bool = false
var _fade_tween: Tween = null
var _coils: Array[Dictionary] = []
var _blades: Array[Dictionary] = []

func _ready() -> void:
	name = "MusienkoLDZoneVFX"
	top_level = true
	z_index = 5
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	visible = false
	modulate = Color(1.0, 1.0, 1.0, 0.0)
	_build_chaotic_layout()

func _build_chaotic_layout() -> void:
	_coils.clear()
	_blades.clear()
	var rng := RandomNumberGenerator.new()
	rng.seed = 904217

	# Неорганизованные скопления по 4 углам и разрозненные очаги по краям экрана (нормализованные координаты 0..1)
	var anchors: Array[Dictionary] = [
		# Углы (густые спутанные клубки)
		{"nx": 0.0, "ny": 0.0, "dir": Vector2(0.75, 0.70), "coils": 4, "blades": 5, "scale": 1.15},
		{"nx": 1.0, "ny": 0.0, "dir": Vector2(-0.78, 0.65), "coils": 4, "blades": 5, "scale": 1.15},
		{"nx": 0.0, "ny": 1.0, "dir": Vector2(0.72, -0.72), "coils": 4, "blades": 5, "scale": 1.10},
		{"nx": 1.0, "ny": 1.0, "dir": Vector2(-0.74, -0.70), "coils": 4, "blades": 5, "scale": 1.15},
		# Разрозненные очаги по верхнему и нижнему краю
		{"nx": 0.24, "ny": 0.0, "dir": Vector2(0.18, 0.98), "coils": 2, "blades": 3, "scale": 0.88},
		{"nx": 0.68, "ny": 0.0, "dir": Vector2(-0.22, 0.96), "coils": 2, "blades": 3, "scale": 0.92},
		{"nx": 0.34, "ny": 1.0, "dir": Vector2(-0.15, -0.98), "coils": 2, "blades": 2, "scale": 0.82},
		{"nx": 0.77, "ny": 1.0, "dir": Vector2(0.20, -0.96), "coils": 2, "blades": 3, "scale": 0.88},
		# Боковые рваные пучки
		{"nx": 0.0, "ny": 0.42, "dir": Vector2(0.97, 0.22), "coils": 2, "blades": 3, "scale": 0.85},
		{"nx": 1.0, "ny": 0.56, "dir": Vector2(-0.96, -0.24), "coils": 2, "blades": 3, "scale": 0.88},
	]

	for a in anchors:
		var base_dir: Vector2 = (a.dir as Vector2).normalized()
		var sc: float = float(a.scale)

		# 1. Хаотичные спутанные петли/обрывки колючей проволоки
		for _c in range(int(a.coils)):
			var seg_count: int = rng.randi_range(6, 10)
			var rel_pts: Array[Vector2] = []
			var cur := Vector2(rng.randf_range(-24.0, 24.0), rng.randf_range(-24.0, 24.0))
			rel_pts.append(cur)
			var cur_angle: float = base_dir.angle() + rng.randf_range(-0.95, 0.95)
			for _s in range(seg_count):
				cur_angle += rng.randf_range(-0.95, 0.95)
				var step_len: float = rng.randf_range(20.0, 44.0) * sc
				cur += Vector2.from_angle(cur_angle) * step_len
				# Слегка подтягиваем обратно к краю, чтобы петля оставалась в краевой зоне
				cur = cur.lerp(base_dir * rng.randf_range(18.0, 72.0) * sc, 0.22)
				rel_pts.append(cur)

			var barbs: Array[Dictionary] = []
			for i in range(1, rel_pts.size() - 1):
				if rng.randf() < 0.72:
					barbs.append({
						"idx": i,
						"ang": rng.randf_range(-PI, PI),
						"len": rng.randf_range(8.0, 16.0) * sc,
						"blood": rng.randf() < 0.65,
					})
			_coils.append({
				"nx": float(a.nx),
				"ny": float(a.ny),
				"pts": rel_pts,
				"barbs": barbs,
				"width": rng.randf_range(1.8, 3.0),
				"phase": rng.randf_range(0.0, TAU),
				"sway_amp": rng.randf_range(2.0, 5.0),
				"sway_spd": rng.randf_range(1.1, 2.2),
			})

		# 2. Неорганизованные торчащие обломки лезвий и ножевых пластин под хаотичными углами
		for _b in range(int(a.blades)):
			var spread: float = rng.randf_range(-1.05, 1.05)
			var ang: float = base_dir.angle() + spread
			var offset: Vector2 = base_dir * rng.randf_range(-6.0, 32.0) * sc + Vector2(-base_dir.y, base_dir.x) * rng.randf_range(-48.0, 48.0) * sc
			_blades.append({
				"nx": float(a.nx),
				"ny": float(a.ny),
				"offset": offset,
				"angle": ang,
				"length": rng.randf_range(34.0, 78.0) * sc,
				"width": rng.randf_range(9.0, 19.0) * sc,
				"kind": rng.randi_range(0, 2), # 0 = рваное лезвие-осколок, 1 = бритвенная пластина, 2 = зазубренный клинок
				"blood_ratio": rng.randf_range(0.32, 0.78),
				"phase": rng.randf_range(0.0, TAU),
				"sway_amp": rng.randf_range(0.025, 0.075),
				"sway_spd": rng.randf_range(1.2, 2.4),
				"drip": rng.randf() < 0.45,
			})

func set_zone_active(active: bool) -> void:
	if active == _active:
		return
	_active = active
	if _fade_tween != null and _fade_tween.is_valid():
		_fade_tween.kill()
	_fade_tween = create_tween()
	if active:
		visible = true
		_fade_tween.tween_property(self, "modulate:a", 1.0, 0.45).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	else:
		_fade_tween.tween_property(self, "modulate:a", 0.0, 0.40).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
		_fade_tween.tween_callback(func(): visible = false)

func _process(delta: float) -> void:
	if not visible:
		return
	var vp_size := get_viewport_rect().size
	if size != vp_size:
		size = vp_size
	position = Vector2.ZERO
	_time += delta
	queue_redraw()

func _draw() -> void:
	var sz: Vector2 = size
	if sz.x <= 10.0 or sz.y <= 10.0:
		sz = get_viewport_rect().size
	if sz.x <= 10.0 or sz.y <= 10.0:
		return

	var pulse: float = 0.5 + 0.5 * sin(_time * 1.8)

	# 1. Глубокая тёмно-багровая виньетка по краям
	var edge_layers: int = 5
	for i in range(edge_layers):
		var frac: float = float(i + 1) / float(edge_layers)
		var thickness: float = lerpf(16.0, 72.0, frac)
		var alpha: float = (1.0 - frac * 0.80) * (0.22 + 0.05 * pulse)
		var col := Color(0.28, 0.02, 0.03, alpha)
		draw_rect(Rect2(0.0, 0.0, sz.x, thickness), col)
		draw_rect(Rect2(0.0, sz.y - thickness, sz.x, thickness), col)
		draw_rect(Rect2(0.0, 0.0, thickness, sz.y), col)
		draw_rect(Rect2(sz.x - thickness, 0.0, thickness, sz.y), col)

	# 2. Задний слой: хаотичные спутанные петли колючей проволоки
	for coil in _coils:
		_draw_tangled_coil(coil, sz)

	# 3. Передний слой: торчащие под разными углами окровавленные лезвия
	for blade in _blades:
		_draw_chaotic_blade(blade, sz)

func _draw_tangled_coil(coil: Dictionary, sz: Vector2) -> void:
	var origin := Vector2(float(coil.nx) * sz.x, float(coil.ny) * sz.y)
	var rel_pts: Array = coil.pts
	var phase: float = float(coil.phase)
	var amp: float = float(coil.sway_amp)
	var spd: float = float(coil.sway_spd)
	var w: float = float(coil.width)

	var pts_a: PackedVector2Array = PackedVector2Array()
	var pts_b: PackedVector2Array = PackedVector2Array()
	var n: int = rel_pts.size()
	for i in range(n):
		var frac: float = float(i) / maxf(1.0, float(n - 1))
		var sway := Vector2(
			sin(_time * spd + phase + frac * 3.2) * amp * frac,
			cos(_time * spd * 0.85 + phase + frac * 2.5) * amp * frac
		)
		var pt: Vector2 = origin + (rel_pts[i] as Vector2) + sway
		var twist := Vector2(sin(frac * 14.0 + phase) * 2.2, cos(frac * 14.0 + phase) * 2.2)
		pts_a.append(pt + twist)
		pts_b.append(pt - twist * 0.7)

	draw_polyline(pts_a, Color(0.04, 0.01, 0.02, 0.86), w + 2.2, true)
	draw_polyline(pts_a, Color(0.24, 0.24, 0.28, 0.94), w, true)
	draw_polyline(pts_b, Color(0.56, 0.54, 0.58, 0.62), maxf(1.0, w * 0.55), true)
	draw_polyline(pts_a, Color(0.62, 0.03, 0.06, 0.68), maxf(1.0, w * 0.45), true)

	for barb in coil.barbs:
		var idx: int = int(barb.idx)
		if idx < 0 or idx >= pts_a.size():
			continue
		var c: Vector2 = pts_a[idx]
		var ang: float = float(barb.ang) + sin(_time * spd + phase) * 0.12
		var blen: float = float(barb.len)
		var d1 := Vector2.from_angle(ang) * blen
		var d2 := Vector2.from_angle(ang + 1.85) * (blen * 0.78)
		draw_line(c - d1 * 0.35, c + d1, Color(0.22, 0.23, 0.26, 0.95), 2.2, true)
		draw_line(c - d2 * 0.30, c + d2, Color(0.22, 0.23, 0.26, 0.92), 1.9, true)
		if bool(barb.blood):
			draw_line(c + d1 * 0.45, c + d1, Color(0.84, 0.04, 0.08, 0.92), 2.2, true)

func _draw_chaotic_blade(blade: Dictionary, sz: Vector2) -> void:
	var origin := Vector2(float(blade.nx) * sz.x, float(blade.ny) * sz.y)
	var phase: float = float(blade.phase)
	var spd: float = float(blade.sway_spd)
	var sway_ang: float = sin(_time * spd + phase) * float(blade.sway_amp)
	var sway_pos := Vector2(sin(_time * spd * 0.8 + phase) * 2.2, cos(_time * spd * 0.9 + phase) * 2.2)

	var base_pt: Vector2 = origin + (blade.offset as Vector2) + sway_pos
	var ang: float = float(blade.angle) + sway_ang
	var fwd := Vector2.from_angle(ang)
	var right := Vector2(-fwd.y, fwd.x)

	var L: float = float(blade.length)
	var hw: float = float(blade.width) * 0.5
	var kind: int = int(blade.kind)
	var br: float = float(blade.blood_ratio)

	var poly: PackedVector2Array = PackedVector2Array()
	if kind == 0:
		# Рваный заострённый клинок / осколок лезвия (как на референсе)
		poly = PackedVector2Array([
			base_pt - right * hw,
			base_pt + right * (hw * 0.85),
			base_pt + fwd * (L * 0.68) + right * (hw * 0.62),
			base_pt + fwd * L + right * (hw * 0.12),
			base_pt + fwd * (L * 0.80) - right * (hw * 0.72),
		])
	elif kind == 1:
		# Тёмная бритвенная пластина с вырезами
		poly = PackedVector2Array([
			base_pt - right * hw,
			base_pt + right * hw,
			base_pt + fwd * L + right * (hw * 0.92),
			base_pt + fwd * L - right * (hw * 0.92),
		])
	else:
		# Косой зазубренный нож-лезвие
		poly = PackedVector2Array([
			base_pt - right * (hw * 0.85),
			base_pt + right * (hw * 0.95),
			base_pt + fwd * (L * 0.55) + right * (hw * 0.80),
			base_pt + fwd * L - right * (hw * 0.15),
			base_pt + fwd * (L * 0.74) - right * (hw * 0.78),
		])

	# Тень
	var sh: PackedVector2Array = PackedVector2Array()
	for p in poly:
		sh.append(p + Vector2(3.0, 3.0))
	draw_colored_polygon(sh, Color(0.03, 0.01, 0.01, 0.72))

	# Тёмный потрёпанный металл
	draw_colored_polygon(poly, Color(0.22, 0.23, 0.26, 0.94))

	# Окровавленная часть лезвия (от кончика/режущей кромки)
	var b_start: float = clampf(1.0 - br, 0.15, 0.75)
	var blood_poly := PackedVector2Array([
		base_pt + fwd * (L * b_start) - right * (hw * 0.75),
		base_pt + fwd * (L * (b_start + 0.12)) + right * (hw * 0.65),
		base_pt + fwd * L + right * (hw * 0.15),
		base_pt + fwd * (L * 0.86) - right * (hw * 0.65),
	])
	draw_colored_polygon(blood_poly, Color(0.56, 0.03, 0.05, 0.86))

	# Холодный металлический блик по острой кромке
	var glint: float = 0.55 + 0.35 * sin(_time * 2.6 + phase)
	draw_line(poly[0], poly[poly.size() - 1], Color(0.78, 0.80, 0.86, glint), 1.5, true)
	draw_line(poly[poly.size() - 1], poly[poly.size() - 2], Color(0.92, 0.22, 0.22, glint), 1.6, true)

	# Прорезь на бритвенной пластине
	if kind == 1:
		draw_line(base_pt + fwd * (L * 0.22), base_pt + fwd * (L * 0.76), Color(0.08, 0.07, 0.09, 0.92), 2.8, true)

	# Редкая медленная капля крови с кончика лезвия
	if bool(blade.drip):
		var drip_c: float = fmod(_time * 0.42 + phase, 1.0)
		var tip: Vector2 = base_pt + fwd * L
		var drop_pos: Vector2 = tip + Vector2(0.0, 3.0 + drip_c * 16.0)
		var drop_a: float = sin(drip_c * PI) * 0.88
		draw_circle(drop_pos, 2.3 * (1.0 - drip_c * 0.30), Color(0.86, 0.04, 0.07, drop_a))
