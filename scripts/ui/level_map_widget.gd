extends Control

## Модульная улучшенная карта уровней (1–100) с главами, быстрой навигацией,
## подсветкой боссов и автоматическим расчётом ширины прокрутки.

const TOTAL_LEVELS: int = 100
const STEP_X: float = 160.0
const LEFT_PAD: float = 130.0
const RIGHT_PAD: float = 280.0
const MAP_HEIGHT: float = 470.0
const CENTER_Y: float = 245.0
const WAVE_AMPLITUDE: float = 82.0

const CHAPTER_TITLES: Array[String] = [
	"Глава I • Пробуждение",
	"Глава II • Испытание",
	"Глава III • Консоль",
	"Глава IV • Разлом",
	"Глава V • Изнанка",
	"Глава VI • Память",
	"Глава VII • Предвестники",
	"Глава VIII • Затмение",
	"Глава IX • Пожиратели света",
	"Глава X • Эмпирейский Рассвет",
]

const CHAPTER_ACCENTS: Array[Color] = [
	Color(0.35, 0.72, 1.0),
	Color(0.32, 0.85, 0.65),
	Color(0.25, 0.88, 0.72),
	Color(0.95, 0.62, 0.28),
	Color(0.76, 0.50, 1.0),
	Color(0.36, 0.78, 0.98),
	Color(0.94, 0.36, 0.36),
	Color(0.85, 0.42, 0.95),
	Color(0.98, 0.76, 0.25),
	Color(0.32, 0.92, 0.78),
]

var points: Array[Vector2] = []


static func get_map_total_width() -> float:
	return LEFT_PAD + float(TOTAL_LEVELS - 1) * STEP_X + RIGHT_PAD


static func get_level_x(level_num: int) -> float:
	var idx: int = clampi(level_num - 1, 0, TOTAL_LEVELS - 1)
	return LEFT_PAD + float(idx) * STEP_X


static func is_boss_level(level_num: int) -> bool:
	if level_num < 10:
		return level_num == 5 or level_num == 10
	var rem: int = level_num % 10
	return rem == 5 or rem == 8 or rem == 0


static func build_chapter_bar(scroll: Control) -> Control:
	var bar_scroll := ScrollContainer.new()
	bar_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	bar_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	bar_scroll.custom_minimum_size = Vector2(0, 52)
	bar_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL

	var hbox := HBoxContainer.new()
	hbox.alignment = BoxContainer.ALIGNMENT_CENTER
	hbox.add_theme_constant_override("separation", 8)
	hbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bar_scroll.add_child(hbox)

	var total_chapters: int = int(ceil(float(TOTAL_LEVELS) / 10.0))
	var cur_prog: int = clampi(TeamConfig.current_level_progress, 1, TOTAL_LEVELS)
	var cur_chapter: int = int((cur_prog - 1) / 10)

	# Кнопка быстрого перехода к текущему уровню
	var btn_cur := Button.new()
	btn_cur.text = "🎯 Ур. %d" % cur_prog
	btn_cur.custom_minimum_size = Vector2(96, 38)
	btn_cur.add_theme_font_size_override("font_size", 13)
	var sb_cur := StyleBoxFlat.new()
	sb_cur.bg_color = Color(0.16, 0.42, 0.86, 0.95)
	sb_cur.border_color = Color(0.55, 0.85, 1.0, 0.95)
	sb_cur.set_border_width_all(2)
	sb_cur.set_corner_radius_all(10)
	var sb_cur_h := sb_cur.duplicate()
	sb_cur_h.bg_color = Color(0.22, 0.52, 0.96, 1.0)
	btn_cur.add_theme_stylebox_override("normal", sb_cur)
	btn_cur.add_theme_stylebox_override("hover", sb_cur_h)
	btn_cur.add_theme_color_override("font_color", Color.WHITE)
	btn_cur.pressed.connect(func():
		if scroll != null and scroll.has_method("scroll_to_h"):
			var target_x: float = maxf(0.0, get_level_x(cur_prog) - 420.0)
			scroll.scroll_to_h(target_x)
	)
	hbox.add_child(btn_cur)

	for ch_idx in range(total_chapters):
		var start_lvl: int = ch_idx * 10 + 1
		var end_lvl: int = mini(TOTAL_LEVELS, (ch_idx + 1) * 10)
		var ch_unlocked: bool = TeamConfig.current_level_progress >= start_lvl
		var is_active_ch: bool = (ch_idx == cur_chapter)

		var earned_st: int = 0
		var max_st: int = 0
		for l_num in range(start_lvl, end_lvl + 1):
			if l_num >= 7:
				max_st += 3
				earned_st += int(TeamConfig.level_stars.get("level_%d" % l_num, 0))

		var btn := Button.new()
		if max_st > 0:
			btn.text = "%d–%d  ★%d/%d" % [start_lvl, end_lvl, earned_st, max_st]
		else:
			btn.text = "%d–%d" % [start_lvl, end_lvl]
		btn.custom_minimum_size = Vector2(114, 38)
		btn.add_theme_font_size_override("font_size", 12)

		var accent: Color = CHAPTER_ACCENTS[ch_idx % CHAPTER_ACCENTS.size()]
		var sb := StyleBoxFlat.new()
		sb.set_corner_radius_all(10)
		if is_active_ch:
			sb.bg_color = Color(accent.r * 0.28, accent.g * 0.28, accent.b * 0.34, 0.96)
			sb.border_color = accent
			sb.set_border_width_all(2)
			btn.add_theme_color_override("font_color", Color.WHITE)
		elif ch_unlocked:
			sb.bg_color = Color(0.10, 0.13, 0.20, 0.90)
			sb.border_color = Color(accent.r, accent.g, accent.b, 0.45)
			sb.set_border_width_all(1)
			btn.add_theme_color_override("font_color", Color(0.88, 0.92, 0.98))
		else:
			sb.bg_color = Color(0.06, 0.07, 0.11, 0.78)
			sb.border_color = Color(0.20, 0.24, 0.32, 0.35)
			sb.set_border_width_all(1)
			btn.add_theme_color_override("font_color", Color(0.45, 0.50, 0.60))

		var sb_h := sb.duplicate()
		sb_h.bg_color = Color(accent.r * 0.34, accent.g * 0.34, accent.b * 0.40, 0.98)
		sb_h.border_color = accent
		btn.add_theme_stylebox_override("normal", sb)
		btn.add_theme_stylebox_override("hover", sb_h)

		var jump_lvl: int = start_lvl
		btn.pressed.connect(func():
			if scroll != null and scroll.has_method("scroll_to_h"):
				var target_x: float = maxf(0.0, get_level_x(jump_lvl) - 110.0)
				scroll.scroll_to_h(target_x)
		)
		hbox.add_child(btn)

	return bar_scroll


func _ready() -> void:
	custom_minimum_size = Vector2(get_map_total_width(), MAP_HEIGHT)
	points.clear()
	for i in range(TOTAL_LEVELS):
		var x: float = LEFT_PAD + float(i) * STEP_X
		var y: float = CENTER_Y + sin(float(i) * 0.78) * WAVE_AMPLITUDE
		points.append(Vector2(x, y))

	# Заголовки глав сверху карты
	var total_chapters: int = int(ceil(float(TOTAL_LEVELS) / 10.0))
	for ch_idx in range(total_chapters):
		var start_x: float = LEFT_PAD + float(ch_idx * 10) * STEP_X - 45.0
		var accent: Color = CHAPTER_ACCENTS[ch_idx % CHAPTER_ACCENTS.size()]
		var ch_title: String = CHAPTER_TITLES[ch_idx] if ch_idx < CHAPTER_TITLES.size() else ("Глава %d" % (ch_idx + 1))

		var pill := PanelContainer.new()
		pill.position = Vector2(start_x, 14.0)
		pill.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var psb := StyleBoxFlat.new()
		psb.bg_color = Color(0.07, 0.09, 0.14, 0.88)
		psb.border_color = Color(accent.r, accent.g, accent.b, 0.65)
		psb.set_border_width_all(1)
		psb.set_corner_radius_all(8)
		psb.content_margin_left = 12
		psb.content_margin_right = 12
		psb.content_margin_top = 4
		psb.content_margin_bottom = 4
		pill.add_theme_stylebox_override("panel", psb)

		var lbl := Label.new()
		lbl.text = "%s  (%d–%d)" % [ch_title, ch_idx * 10 + 1, mini(TOTAL_LEVELS, (ch_idx + 1) * 10)]
		lbl.add_theme_font_size_override("font_size", 14)
		lbl.add_theme_color_override("font_color", accent)
		lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		pill.add_child(lbl)
		add_child(pill)

	# Узлы уровней
	for i in range(points.size()):
		var level_num: int = i + 1
		var ch_idx: int = int(i / 10)
		var accent: Color = CHAPTER_ACCENTS[ch_idx % CHAPTER_ACCENTS.size()]
		var is_boss: bool = is_boss_level(level_num)
		var is_unlocked: bool = (level_num <= TeamConfig.current_level_progress)
		var is_current: bool = (level_num == TeamConfig.current_level_progress)
		var is_cleared: bool = is_unlocked and (level_num < TeamConfig.current_level_progress or ("level_%d" % level_num) in TeamConfig.completed_levels)

		var node_size: float = 72.0 if is_boss else 62.0
		var half: float = node_size * 0.5

		var btn := Button.new()
		btn.text = ("👑\n%d" % level_num) if is_boss else str(level_num)
		btn.custom_minimum_size = Vector2(node_size, node_size)
		btn.size = Vector2(node_size, node_size)
		btn.position = points[i] - Vector2(half, half)

		var sb := StyleBoxFlat.new()
		sb.set_corner_radius_all(int(half))

		if is_unlocked:
			if is_current:
				sb.bg_color = Color(0.18, 0.44, 0.92, 1.0)
				sb.border_color = Color(0.62, 0.90, 1.0, 1.0)
				sb.set_border_width_all(3)
				sb.shadow_color = Color(0.30, 0.72, 1.0, 0.55)
				sb.shadow_size = 10
			elif is_boss:
				sb.bg_color = Color(0.45, 0.14, 0.22, 0.96) if is_cleared else Color(0.55, 0.16, 0.18, 0.96)
				sb.border_color = Color(1.0, 0.82, 0.30, 1.0)
				sb.set_border_width_all(3)
				sb.shadow_color = Color(1.0, 0.70, 0.25, 0.35)
				sb.shadow_size = 6
			else:
				sb.bg_color = Color(0.10, 0.42, 0.34, 0.95)
				sb.border_color = Color(accent.r, accent.g, accent.b, 0.85)
				sb.set_border_width_all(2)

			var sb_hover := sb.duplicate()
			sb_hover.bg_color = sb.bg_color.lightened(0.16)
			sb_hover.border_color = Color.WHITE
			sb_hover.shadow_size = 12
			var sb_pressed := sb.duplicate()
			sb_pressed.bg_color = sb.bg_color.darkened(0.12)

			btn.add_theme_stylebox_override("normal", sb)
			btn.add_theme_stylebox_override("hover", sb_hover)
			btn.add_theme_stylebox_override("pressed", sb_pressed)
			btn.add_theme_color_override("font_color", Color.WHITE)
			btn.disabled = false
		else:
			sb.bg_color = Color(0.06, 0.07, 0.11, 0.90)
			sb.border_color = Color(0.24, 0.20, 0.24, 0.55) if is_boss else Color(0.16, 0.20, 0.28, 0.45)
			sb.set_border_width_all(2 if is_boss else 1)
			btn.add_theme_stylebox_override("disabled", sb)
			btn.add_theme_color_override("font_disabled_color", Color(0.32, 0.36, 0.46, 0.55))
			btn.disabled = true

		btn.add_theme_font_size_override("font_size", 16 if is_boss else 20)
		btn.pressed.connect(func(): _on_level_selected(level_num))
		add_child(btn)

		# Метка «ТЕКУЩИЙ» или «БОСС» сверху узла
		if is_current:
			var cur_tag := Label.new()
			cur_tag.text = "▼ ТЕКУЩИЙ"
			cur_tag.custom_minimum_size = Vector2(96, 18)
			cur_tag.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			cur_tag.position = points[i] + Vector2(-48, -half - 22)
			cur_tag.add_theme_font_size_override("font_size", 11)
			cur_tag.add_theme_color_override("font_color", Color(0.60, 0.92, 1.0))
			cur_tag.mouse_filter = Control.MOUSE_FILTER_IGNORE
			add_child(cur_tag)
		elif is_boss and is_unlocked:
			var boss_tag := Label.new()
			boss_tag.text = "БОСС"
			boss_tag.custom_minimum_size = Vector2(76, 16)
			boss_tag.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			boss_tag.position = points[i] + Vector2(-38, -half - 19)
			boss_tag.add_theme_font_size_override("font_size", 10)
			boss_tag.add_theme_color_override("font_color", Color(1.0, 0.82, 0.35))
			boss_tag.mouse_filter = Control.MOUSE_FILTER_IGNORE
			add_child(boss_tag)

		# Отображение Звёздочек СТРОГО начиная с 7 Уровня!
		if level_num >= 7:
			var stars_label := RichTextLabel.new()
			stars_label.custom_minimum_size = Vector2(90, 24)
			stars_label.position = points[i] + Vector2(-45, half + 6)
			stars_label.bbcode_enabled = true
			stars_label.mouse_filter = Control.MOUSE_FILTER_IGNORE

			var earned_stars: int = 0
			if is_unlocked:
				earned_stars = int(TeamConfig.level_stars.get("level_%d" % level_num, 0))

			match earned_stars:
				3: stars_label.text = "[center][color=gold]★ ★ ★[/color][/center]"
				2: stars_label.text = "[center][color=gold]★ ★[/color] [color=#475569]★[/color][/center]"
				1: stars_label.text = "[center][color=gold]★[/color] [color=#475569]★ ★[/color][/center]"
				_: stars_label.text = "[center][color=#334155]★ ★ ★[/color][/center]"

			add_child(stars_label)


func _on_level_selected(level_num: int) -> void:
	if level_num > TeamConfig.current_level_progress:
		return

	if level_num == 1:
		TeamConfig.reset()
		TeamConfig.battle_mode = "level_1"
		TeamConfig.team_members = [
			TeamConfig.get_saved_build("vika")
		]
		get_tree().change_scene_to_file("res://scenes/battle/battle.tscn")

	elif level_num == 2:
		TeamConfig.reset()
		TeamConfig.battle_mode = "level_2"
		TeamConfig.team_members = [
			TeamConfig.get_saved_build("vika"),
			TeamConfig.get_saved_build("danill")
		]
		get_tree().change_scene_to_file("res://scenes/battle/battle.tscn")

	elif level_num == 3:
		TeamConfig.reset()
		TeamConfig.battle_mode = "level_3"
		TeamConfig.team_members = [
			TeamConfig.get_saved_build("kaori"),
			TeamConfig.get_saved_build("danill"),
			TeamConfig.get_saved_build("vika")
		]
		TeamConfig.battle_initiator_id = "kaori"
		get_tree().change_scene_to_file("res://scenes/battle/battle.tscn")

	elif level_num == 4:
		TeamConfig.reset()
		TeamConfig.battle_mode = "level_4"
		TeamConfig.team_members = [
			TeamConfig.get_saved_build("vika"),
			TeamConfig.get_saved_build("danill"),
			TeamConfig.get_saved_build("kaori")
		]
		get_tree().change_scene_to_file("res://scenes/battle/battle.tscn")

	else:
		var main_scene = get_tree().current_scene
		if main_scene and main_scene.has_method("_open_level_team_setup"):
			main_scene._open_level_team_setup(level_num)


func _draw() -> void:
	# Фоны глав (чередующиеся полупрозрачные полосы + вертикальные разделители)
	var total_chapters: int = int(ceil(float(TOTAL_LEVELS) / 10.0))
	for ch_idx in range(total_chapters):
		var x0: float = LEFT_PAD + float(ch_idx * 10) * STEP_X - STEP_X * 0.5
		var x1: float = LEFT_PAD + float(mini(TOTAL_LEVELS, (ch_idx + 1) * 10)) * STEP_X - STEP_X * 0.5
		var accent: Color = CHAPTER_ACCENTS[ch_idx % CHAPTER_ACCENTS.size()]
		var bg_alpha: float = 0.06 if (ch_idx % 2 == 0) else 0.03
		draw_rect(Rect2(x0, 6.0, x1 - x0, MAP_HEIGHT - 12.0), Color(accent.r, accent.g, accent.b, bg_alpha), true)
		if ch_idx > 0:
			draw_line(Vector2(x0, 18.0), Vector2(x0, MAP_HEIGHT - 18.0), Color(accent.r, accent.g, accent.b, 0.25), 2.0, true)

	# Линия пути: светящаяся для открытых уровней, приглушённая для закрытых
	if points.size() > 1:
		var unlocked_max_idx: int = clampi(TeamConfig.current_level_progress - 1, 0, points.size() - 1)
		for i in range(points.size() - 1):
			var p1: Vector2 = points[i]
			var p2: Vector2 = points[i + 1]
			if i < unlocked_max_idx:
				draw_line(p1, p2, Color(0.32, 0.72, 1.0, 0.30), 10.0, true)
				draw_line(p1, p2, Color(0.55, 0.88, 1.0, 0.92), 4.5, true)
			else:
				draw_line(p1, p2, Color(0.28, 0.34, 0.48, 0.42), 3.5, true)
