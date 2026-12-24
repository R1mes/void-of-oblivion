class_name ParkourBackgroundDrawer
extends Node2D

@export var level_theme: int = 1:
	set(val):
		level_theme = val
		queue_redraw()

var time_passed: float = 0.0

func _process(delta: float) -> void:
	time_passed += delta
	# Плавное обновление мерцания огней и авроры раз в несколько кадров
	queue_redraw()

func _draw() -> void:
	match level_theme:
		1:
			_draw_cyberpunk_neon_city()
		2:
			_draw_empyrean_spire()
		3:
			_draw_cosmic_memory_apex()
		_:
			_draw_cyberpunk_neon_city()

# ------------------------------------------------------------------------------
# УРОВЕНЬ 1: НЕОНОВЫЕ КРЫШИ (CYBERPUNK NEON SKYLINE)
# ------------------------------------------------------------------------------
func _draw_cyberpunk_neon_city() -> void:
	var width := 8000.0
	var height := 2600.0
	var origin_x := -600.0
	var origin_y := -1000.0

	# 1. Градиент ночного неба
	draw_rect(Rect2(origin_x, origin_y, width, height), Color(0.04, 0.05, 0.12, 1.0))
	draw_rect(Rect2(origin_x, origin_y + 800, width, height - 800), Color(0.10, 0.04, 0.18, 0.65))

	# 2. Неоновая Луна / Кибер-кольцо
	var moon_pos := Vector2(origin_x + 1200.0, origin_y + 450.0)
	draw_circle(moon_pos, 110.0, Color(0.95, 0.25, 0.65, 0.18))
	draw_circle(moon_pos, 75.0, Color(0.95, 0.35, 0.75, 0.40))
	draw_arc(moon_pos, 85.0, 0.0, TAU, 48, Color(0.30, 0.90, 1.0, 0.85), 3.0)
	draw_arc(moon_pos, 105.0, time_passed * 0.4, time_passed * 0.4 + PI, 36, Color(1.0, 0.4, 0.8, 0.6), 2.0)

	# 3. Звёздное небо (псевдослучайные детерминированные координаты)
	for i in range(70):
		var sx: float = origin_x + fposmod(float(i * 137 + 43), width)
		var sy: float = origin_y + fposmod(float(i * 89 + 17), 750.0)
		var blink: float = 0.4 + 0.6 * sin(time_passed * 2.5 + float(i))
		draw_circle(Vector2(sx, sy), 1.8, Color(0.85, 0.95, 1.0, blink * 0.75))

	# 4. Дальний силуэт небоскрёбов (тёмно-фиолетовый слой)
	var b_x: float = origin_x
	var idx: int = 0
	while b_x < origin_x + width:
		idx += 1
		var b_w: float = 140.0 + fposmod(float(idx * 73), 110.0)
		var b_h: float = 550.0 + fposmod(float(idx * 109), 350.0)
		var b_y: float = origin_y + height - b_h - 600.0
		draw_rect(Rect2(b_x, b_y, b_w, b_h + 800.0), Color(0.08, 0.07, 0.16, 0.90))
		
		# Окна на зданиях
		var win_cols: int = int(b_w / 28.0)
		var win_rows: int = int(b_h / 36.0)
		for r in range(mini(win_rows, 12)):
			for c in range(win_cols):
				if (idx + r * 3 + c * 7) % 3 != 0:
					var wx: float = b_x + 8.0 + float(c) * 26.0
					var wy: float = b_y + 20.0 + float(r) * 32.0
					var is_cyan := (idx + c) % 2 == 0
					var win_col := Color(0.25, 0.85, 1.0, 0.45) if is_cyan else Color(1.0, 0.35, 0.70, 0.40)
					draw_rect(Rect2(wx, wy, 14.0, 18.0), win_col)

		# Антенна со вспышкой на вершине
		if idx % 2 == 0:
			var ant_x: float = b_x + b_w * 0.5
			draw_line(Vector2(ant_x, b_y), Vector2(ant_x, b_y - 45.0), Color(0.4, 0.5, 0.7, 0.8), 2.0)
			var led_blink: float = 0.5 + 0.5 * sin(time_passed * 4.0 + float(idx))
			draw_circle(Vector2(ant_x, b_y - 45.0), 3.5, Color(1.0, 0.1, 0.2, led_blink))

		b_x += b_w + 35.0

# ------------------------------------------------------------------------------
# УРОВЕНЬ 2: АНТИГРАВИТАЦИОННЫЙ ШПИЛЬ (EMPYREAN SPIRE)
# ------------------------------------------------------------------------------
func _draw_empyrean_spire() -> void:
	var width := 8000.0
	var height := 2600.0
	var origin_x := -600.0
	var origin_y := -1000.0

	# 1. Градиент золотисто-пурпурного рассвета Эмпиреи
	draw_rect(Rect2(origin_x, origin_y, width, height), Color(0.08, 0.05, 0.14, 1.0))
	draw_rect(Rect2(origin_x, origin_y + 600, width, height - 600), Color(0.24, 0.12, 0.18, 0.70))
	draw_rect(Rect2(origin_x, origin_y + 1200, width, height - 1200), Color(0.35, 0.22, 0.10, 0.50))

	# 2. Нисходящие лучи небесного света (Light Rays)
	for r in range(6):
		var rx: float = origin_x + 500.0 + float(r) * 1100.0 + sin(time_passed * 0.2 + float(r)) * 60.0
		var pts: PackedVector2Array = [
			Vector2(rx, origin_y),
			Vector2(rx + 90.0, origin_y),
			Vector2(rx + 420.0, origin_y + height),
			Vector2(rx + 250.0, origin_y + height)
		]
		draw_colored_polygon(pts, Color(1.0, 0.90, 0.60, 0.08))

	# 3. Золотистые парящие руины и шпили
	for s in range(12):
		var sx: float = origin_x + float(s) * 620.0 + 120.0
		var sy: float = origin_y + 580.0 + sin(time_passed * 0.8 + float(s)) * 25.0
		# Парящий монолит
		draw_rect(Rect2(sx, sy, 80.0, 260.0), Color(0.20, 0.16, 0.28, 0.85))
		draw_line(Vector2(sx, sy), Vector2(sx + 80.0, sy), Color(1.0, 0.85, 0.45, 0.8), 2.5)
		draw_line(Vector2(sx + 40.0, sy - 40.0), Vector2(sx, sy), Color(0.9, 0.75, 0.35, 0.7), 2.0)
		draw_line(Vector2(sx + 40.0, sy - 40.0), Vector2(sx + 80.0, sy), Color(0.9, 0.75, 0.35, 0.7), 2.0)
		# Светящееся золотое ядро монолита
		var core_pulse: float = 0.5 + 0.5 * sin(time_passed * 3.0 + float(s))
		draw_circle(Vector2(sx + 40.0, sy + 70.0), 12.0, Color(1.0, 0.85, 0.30, core_pulse * 0.8))

	# 4. Парящие облака / золотистый туман
	for c in range(16):
		var cx: float = origin_x + fposmod(float(c * 520) + time_passed * 18.0, width)
		var cy: float = origin_y + 850.0 + fposmod(float(c * 170), 500.0)
		draw_circle(Vector2(cx, cy), 130.0, Color(0.40, 0.22, 0.30, 0.18))
		draw_circle(Vector2(cx + 80.0, cy - 20.0), 90.0, Color(0.55, 0.35, 0.20, 0.15))

# ------------------------------------------------------------------------------
# УРОВЕНЬ 3: ЦИТАДЕЛЬ ПАМЯТИ • ВЕРШИНА (COSMIC APEX & AURORA)
# ------------------------------------------------------------------------------
func _draw_cosmic_memory_apex() -> void:
	var width := 8000.0
	var height := 2600.0
	var origin_x := -600.0
	var origin_y := -1000.0

	# 1. Глубокий звёздный космос
	draw_rect(Rect2(origin_x, origin_y, width, height), Color(0.02, 0.04, 0.08, 1.0))
	draw_rect(Rect2(origin_x, origin_y + 400, width, height - 400), Color(0.05, 0.08, 0.16, 0.80))

	# 2. Гигантская туманность Воспоминаний
	var neb_center := Vector2(origin_x + 3500.0, origin_y + 600.0)
	draw_circle(neb_center, 600.0, Color(0.25, 0.10, 0.40, 0.16))
	draw_circle(neb_center + Vector2(200, -100), 400.0, Color(0.10, 0.35, 0.55, 0.18))
	draw_circle(neb_center + Vector2(-150, 120), 300.0, Color(0.45, 0.15, 0.45, 0.14))

	# 3. Волны Авроры (Aurora Borealis)
	for band in range(3):
		var pts: PackedVector2Array = []
		var pts_bottom: PackedVector2Array = []
		var seg_count := 40
		var band_base_y := origin_y + 350.0 + float(band) * 110.0
		var col := Color(0.15, 0.90, 0.70, 0.18) if band == 0 else (Color(0.65, 0.20, 0.85, 0.15) if band == 1 else Color(0.20, 0.60, 1.0, 0.14))
		
		for s in range(seg_count + 1):
			var x_ratio: float = float(s) / float(seg_count)
			var px: float = origin_x + x_ratio * width
			var wave: float = sin(x_ratio * 12.0 + time_passed * 1.2 + float(band) * 1.5) * 65.0
			wave += cos(x_ratio * 6.0 - time_passed * 0.8) * 35.0
			pts.append(Vector2(px, band_base_y + wave))
			pts_bottom.append(Vector2(px, band_base_y + wave + 90.0))

		var full_poly: PackedVector2Array = []
		full_poly.append_array(pts)
		pts_bottom.reverse()
		full_poly.append_array(pts_bottom)
		draw_colored_polygon(full_poly, col)

	# 4. Яркие звёзды памяти и парящие кристаллические осколки
	for st in range(90):
		var sx: float = origin_x + fposmod(float(st * 163 + 71), width)
		var sy: float = origin_y + fposmod(float(st * 113 + 37), 900.0)
		var twinkle: float = 0.3 + 0.7 * sin(time_passed * 3.2 + float(st))
		draw_circle(Vector2(sx, sy), 2.2, Color(0.85, 0.95, 1.0, twinkle * 0.85))

	# Парящие кристаллы мнемоглифов
	for cr in range(10):
		var cx: float = origin_x + float(cr) * 750.0 + 200.0
		var cy: float = origin_y + 500.0 + sin(time_passed * 1.5 + float(cr)) * 30.0
		var cr_pts: PackedVector2Array = [
			Vector2(cx, cy - 35.0),
			Vector2(cx + 20.0, cy),
			Vector2(cx, cy + 35.0),
			Vector2(cx - 20.0, cy)
		]
		draw_colored_polygon(cr_pts, Color(0.30, 0.65, 1.0, 0.35))
		draw_polyline(cr_pts, Color(0.80, 0.95, 1.0, 0.80), 2.0, true)
