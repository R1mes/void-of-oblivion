class_name EmpyreanHQ2D
extends Node2D

const PlayerAvatar2D = preload("res://scenes/empyrean_hq_2d/player_avatar_2d.gd")
const HQInteractable2D = preload("res://scenes/empyrean_hq_2d/hq_interactable_2d.gd")
const HQDialogModal = preload("res://scenes/empyrean_hq_2d/hq_dialog_modal.gd")

# 2D Режим исследования — Штаб-квартира Эмпирейцев
# Включает 3 этажа, интерактивные объекты, перемещение на WASD, диалоговые окна и мини-карту.

var current_floor: int = 1 # 1, 2, 3
var player: PlayerAvatar2D = null
var camera: Camera2D = null
var dialog_modal: HQDialogModal = null

var world_root: Node2D = null
var floor_view: Node2D = null
var walls_body: StaticBody2D = null
var props_container: Node2D = null
var particles_container: Node2D = null

# Элементы интерфейса (HUD)
var hud_layer: CanvasLayer = null
var location_label: Label = null
var floor_btn_1: Button = null
var floor_btn_2: Button = null
var floor_btn_3: Button = null
var avatar_btn: Button = null
var buff_pill: PanelContainer = null
var buff_label: Label = null
var minimap_control: Control = null
var controls_hint_panel: PanelContainer = null
var fade_overlay: ColorRect = null

var bgm_player: AudioStreamPlayer = null

# Данные этажей
const FLOOR_CONFIG := {
	1: {
		"title": "ЭТАЖ 1: ВЕСТИБЮЛЬ ЦИТАДЕЛИ И ЛАУНЖ",
		"sub": "Главный атриум • Кафетерий • Оружейная • Сад флоры",
		"spawn_pos": Vector2(800, 220), # около лифта
		"bg_tint": Color(0.12, 0.14, 0.18),
		"theme_color": Color(0.99, 0.88, 0.28) # Золото
	},
	2: {
		"title": "ЭТАЖ 2: ТАКТИЧЕСКИЙ ЦЕНТР И АРХИВЫ",
		"sub": "Оперативный штаб • Голо-стол • Великий архив • Серверное ядро",
		"spawn_pos": Vector2(800, 220),
		"bg_tint": Color(0.06, 0.10, 0.18),
		"theme_color": Color(0.25, 0.75, 0.98) # Голубой/Циан
	},
	3: {
		"title": "ЭТАЖ 3: ЗАЛ СОВЕТА И СМОТРОВАЯ ТЕРРАСА",
		"sub": "Зал Верховного Совета • Панорама космоса • Телескоп • Кабинет",
		"spawn_pos": Vector2(400, 220),
		"bg_tint": Color(0.08, 0.07, 0.16),
		"theme_color": Color(0.75, 0.55, 0.98) # Пурпур
	}
}

# Вращение голограммы для 2-го этажа
var _holo_angle: float = 0.0

func _ready() -> void:
	_setup_audio()
	_setup_world_structure()
	_setup_player_and_camera()
	_setup_hud()
	_setup_dialog_modal()
	
	load_floor(1)
	TeamConfig.record_hq_event_action("visited_hq")

func _process(delta: float) -> void:
	_holo_angle += delta * 0.8
	if floor_view and is_instance_valid(floor_view):
		floor_view.queue_redraw()
	if minimap_control and is_instance_valid(minimap_control):
		minimap_control.queue_redraw()

func _setup_audio() -> void:
	bgm_player = AudioStreamPlayer.new()
	bgm_player.name = "HQBgmPlayer"
	bgm_player.bus = "Master"
	add_child(bgm_player)
	
	var track_path := "res://assets/audio/spellbound_dreamscape.mp3"
	if ResourceLoader.exists(track_path):
		var stream: AudioStream = load(track_path) as AudioStream
		if stream is AudioStreamMP3:
			(stream as AudioStreamMP3).loop = true
		bgm_player.stream = stream
		bgm_player.volume_db = -6.0
		bgm_player.play()

func _setup_world_structure() -> void:
	world_root = Node2D.new()
	world_root.name = "WorldRoot"
	add_child(world_root)

	# Отрисовка комнат, полов и стен
	floor_view = CustomFloorRenderer.new(self)
	floor_view.name = "FloorView"
	world_root.add_child(floor_view)

	# Коллизии стен
	walls_body = StaticBody2D.new()
	walls_body.name = "WallsBody"
	walls_body.collision_layer = 4 # layer 3/4: walls
	walls_body.collision_mask = 1  # layer 1: player
	world_root.add_child(walls_body)

	# Контейнер для интерактивных объектов
	props_container = Node2D.new()
	props_container.name = "PropsContainer"
	world_root.add_child(props_container)

	# Атмосферные частицы
	particles_container = Node2D.new()
	particles_container.name = "ParticlesContainer"
	world_root.add_child(particles_container)
	_setup_ambient_particles()

func _setup_ambient_particles() -> void:
	var cpu_part := CPUParticles2D.new()
	cpu_part.amount = 60
	cpu_part.lifetime = 6.0
	cpu_part.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	cpu_part.emission_rect_extents = Vector2(900, 600)
	cpu_part.position = Vector2(950, 550)
	cpu_part.gravity = Vector2(0, -5)
	cpu_part.initial_velocity_min = 5.0
	cpu_part.initial_velocity_max = 18.0
	cpu_part.scale_amount_min = 1.5
	cpu_part.scale_amount_max = 3.5
	cpu_part.color = Color(0.99, 0.88, 0.35, 0.35)
	particles_container.add_child(cpu_part)

func _setup_player_and_camera() -> void:
	player = PlayerAvatar2D.new()
	player.name = "Player"
	world_root.add_child(player)
	player.position = FLOOR_CONFIG[1]["spawn_pos"]

	player.speed_buff_changed.connect(_on_speed_buff_changed)

	# Камера с плавным следованием
	camera = Camera2D.new()
	camera.name = "HQCamera"
	camera.position_smoothing_enabled = true
	camera.position_smoothing_speed = 7.0
	camera.zoom = Vector2(1.1, 1.1)
	camera.limit_left = 30
	camera.limit_top = 30
	camera.limit_right = 2150
	camera.limit_bottom = 1380
	player.add_child(camera)

func _setup_hud() -> void:
	hud_layer = CanvasLayer.new()
	hud_layer.name = "HUDLayer"
	add_child(hud_layer)

	# --- ВЕРХНЯЯ ПАНЕЛЬ (Header Bar) ---
	var top_panel := PanelContainer.new()
	top_panel.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	top_panel.custom_minimum_size = Vector2(0, 58)
	var top_sb := StyleBoxFlat.new()
	top_sb.bg_color = Color(0.06, 0.08, 0.13, 0.92)
	top_sb.border_color = Color(0.99, 0.88, 0.28, 0.6)
	top_sb.border_width_bottom = 2
	top_sb.set_content_margin_all(10)
	top_panel.add_theme_stylebox_override("panel", top_sb)
	hud_layer.add_child(top_panel)

	var top_hbox := HBoxContainer.new()
	top_hbox.add_theme_constant_override("separation", 14)
	top_panel.add_child(top_hbox)

	# Иконка и заголовок
	var badge_vbox := VBoxContainer.new()
	badge_vbox.add_theme_constant_override("separation", 1)
	top_hbox.add_child(badge_vbox)

	var title_lbl := Label.new()
	title_lbl.text = "🏛 ШТАБ ЭМПИРЕЙЦЕВ • 2D РЕЖИМ"
	title_lbl.add_theme_font_size_override("font_size", 16)
	title_lbl.add_theme_color_override("font_color", Color(1.0, 0.90, 0.40))
	badge_vbox.add_child(title_lbl)

	location_label = Label.new()
	location_label.text = FLOOR_CONFIG[1]["title"]
	location_label.add_theme_font_size_override("font_size", 11)
	location_label.add_theme_color_override("font_color", Color(0.70, 0.80, 0.95))
	badge_vbox.add_child(location_label)

	var sp1 := Control.new()
	sp1.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top_hbox.add_child(sp1)

	# Бафф капсула (скрыта по умолчанию)
	buff_pill = PanelContainer.new()
	buff_pill.visible = false
	var bp_sb := StyleBoxFlat.new()
	bp_sb.bg_color = Color(0.20, 0.15, 0.08, 0.9)
	bp_sb.border_color = Color(1.0, 0.8, 0.2, 0.9)
	bp_sb.set_border_width_all(1)
	bp_sb.set_corner_radius_all(14)
	bp_sb.set_content_margin_all(6)
	buff_pill.add_theme_stylebox_override("panel", bp_sb)
	top_hbox.add_child(buff_pill)

	buff_label = Label.new()
	buff_label.text = "☕ Эспрессо: +25% СКР"
	buff_label.add_theme_font_size_override("font_size", 12)
	buff_label.add_theme_color_override("font_color", Color(1.0, 0.9, 0.4))
	buff_pill.add_child(buff_label)

	# Переключатели этажей
	var floor_btns_hbox := HBoxContainer.new()
	floor_btns_hbox.add_theme_constant_override("separation", 6)
	top_hbox.add_child(floor_btns_hbox)

	floor_btn_1 = _create_tab_button("1F Вестибюль", 1, floor_btns_hbox)
	floor_btn_2 = _create_tab_button("2F Тактика", 2, floor_btns_hbox)
	floor_btn_3 = _create_tab_button("3F Совет", 3, floor_btns_hbox)

	# Кнопка смены аватара
	avatar_btn = Button.new()
	avatar_btn.custom_minimum_size = Vector2(170, 36)
	avatar_btn.text = "👤 Аватар: Марина ▾"
	avatar_btn.pressed.connect(_cycle_avatar)
	_style_hud_button(avatar_btn, Color(0.12, 0.20, 0.32), Color(0.3, 0.7, 0.95))
	top_hbox.add_child(avatar_btn)

	# Кнопка подсказки управления
	var btn_hint := Button.new()
	btn_hint.custom_minimum_size = Vector2(120, 36)
	btn_hint.text = "⌨️ Управление"
	btn_hint.pressed.connect(func(): controls_hint_panel.visible = not controls_hint_panel.visible)
	_style_hud_button(btn_hint, Color(0.10, 0.14, 0.22), Color(0.4, 0.5, 0.7))
	top_hbox.add_child(btn_hint)

	# Кнопка выхода в Главное меню
	var btn_back := Button.new()
	btn_back.custom_minimum_size = Vector2(160, 36)
	btn_back.text = "↩ В главное меню"
	btn_back.pressed.connect(_on_exit_to_menu)
	_style_hud_button(btn_back, Color(0.28, 0.12, 0.14), Color(0.95, 0.4, 0.4))
	top_hbox.add_child(btn_back)

	# --- ПОДСКАЗКА УПРАВЛЕНИЯ (Floating Hint Panel) ---
	controls_hint_panel = PanelContainer.new()
	controls_hint_panel.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	controls_hint_panel.position = Vector2(1280, 68)
	controls_hint_panel.custom_minimum_size = Vector2(300, 140)
	var ch_sb := StyleBoxFlat.new()
	ch_sb.bg_color = Color(0.06, 0.08, 0.14, 0.95)
	ch_sb.border_color = Color(0.99, 0.88, 0.28, 0.8)
	ch_sb.set_border_width_all(1)
	ch_sb.set_corner_radius_all(10)
	ch_sb.set_content_margin_all(14)
	controls_hint_panel.add_theme_stylebox_override("panel", ch_sb)
	hud_layer.add_child(controls_hint_panel)

	var hint_vbox := VBoxContainer.new()
	hint_vbox.add_theme_constant_override("separation", 6)
	controls_hint_panel.add_child(hint_vbox)

	var hint_title := Label.new()
	hint_title.text = "УПРАВЛЕНИЕ В 2D"
	hint_title.add_theme_font_size_override("font_size", 14)
	hint_title.add_theme_color_override("font_color", Color(1.0, 0.9, 0.4))
	hint_vbox.add_child(hint_title)

	var hint_body := Label.new()
	hint_body.text = "• [W][A][S][D] / Стрелочки — Ходьба\n• [E] / Пробел — Взаимодействие\n• Колёсико мыши — Зум камеры\n• [ESC] — Закрыть диалог / Выход"
	hint_body.add_theme_font_size_override("font_size", 11)
	hint_body.add_theme_color_override("font_color", Color(0.8, 0.88, 1.0))
	hint_vbox.add_child(hint_body)

	# --- МИНИ-КАРТА (Bottom-Right Radar) ---
	minimap_control = CustomMinimapRenderer.new(self)
	minimap_control.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
	minimap_control.position = Vector2(1360, 660)
	minimap_control.custom_minimum_size = Vector2(220, 160)
	hud_layer.add_child(minimap_control)

	# Затемнение для перехода между этажами (Screen Fade)
	fade_overlay = ColorRect.new()
	fade_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	fade_overlay.color = Color(0.0, 0.0, 0.0, 0.0)
	fade_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud_layer.add_child(fade_overlay)

func _setup_dialog_modal() -> void:
	dialog_modal = HQDialogModal.new()
	dialog_modal.name = "DialogModal"
	hud_layer.add_child(dialog_modal)
	dialog_modal.action_selected.connect(_on_modal_action)
	dialog_modal.modal_closed.connect(func():
		if player:
			player.set_process_unhandled_input(true)
	)

func _create_tab_button(text: String, floor_num: int, parent: Control) -> Button:
	var btn := Button.new()
	btn.text = text
	btn.custom_minimum_size = Vector2(110, 36)
	_style_hud_button(btn, Color(0.10, 0.14, 0.22), Color(0.4, 0.5, 0.7))
	btn.pressed.connect(func(): switch_floor_with_fade(floor_num))
	parent.add_child(btn)
	return btn

func _style_hud_button(btn: Button, bg_col: Color, border_col: Color) -> void:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg_col
	sb.border_color = border_col
	sb.set_border_width_all(1)
	sb.set_corner_radius_all(8)
	btn.add_theme_stylebox_override("normal", sb)
	
	var sb_h := sb.duplicate() as StyleBoxFlat
	sb_h.bg_color = bg_col.lightened(0.15)
	sb_h.border_color = Color(1.0, 0.9, 0.4)
	btn.add_theme_stylebox_override("hover", sb_h)

func _update_floor_buttons_visual() -> void:
	var active_sb := StyleBoxFlat.new()
	active_sb.bg_color = Color(0.25, 0.35, 0.55)
	active_sb.border_color = Color(1.0, 0.9, 0.4)
	active_sb.set_border_width_all(2)
	active_sb.set_corner_radius_all(8)
	
	_style_hud_button(floor_btn_1, Color(0.10, 0.14, 0.22), Color(0.4, 0.5, 0.7))
	_style_hud_button(floor_btn_2, Color(0.10, 0.14, 0.22), Color(0.4, 0.5, 0.7))
	_style_hud_button(floor_btn_3, Color(0.10, 0.14, 0.22), Color(0.4, 0.5, 0.7))

	if current_floor == 1:
		floor_btn_1.add_theme_stylebox_override("normal", active_sb)
	elif current_floor == 2:
		floor_btn_2.add_theme_stylebox_override("normal", active_sb)
	elif current_floor == 3:
		floor_btn_3.add_theme_stylebox_override("normal", active_sb)

func _cycle_avatar() -> void:
	var chars := ["marina", "isaac", "joan", "sara"]
	var idx := chars.find(player.character_id)
	var next_idx := (idx + 1) % chars.size()
	player.set_character(chars[next_idx])
	var profile: Dictionary = player.get_character_profile()
	avatar_btn.text = "👤 " + profile["name"] + " ▾"

func _on_speed_buff_changed(remaining: float, mult: float) -> void:
	if remaining > 0.0:
		buff_pill.visible = true
		buff_label.text = "☕ Эспрессо: +25% СКР (" + str(int(ceil(remaining))) + "с)"
	else:
		buff_pill.visible = false

# --- СМЕНА ЭТАЖЕЙ С АНИМАЦИЕЙ ---
func switch_floor_with_fade(new_floor: int) -> void:
	if new_floor == current_floor:
		return
	var tween := create_tween()
	tween.tween_property(fade_overlay, "color", Color(0, 0, 0, 1.0), 0.25)
	tween.tween_callback(func():
		load_floor(new_floor)
	)
	tween.tween_property(fade_overlay, "color", Color(0, 0, 0, 0.0), 0.3)

func load_floor(floor_num: int) -> void:
	current_floor = floor_num
	var cfg: Dictionary = FLOOR_CONFIG.get(floor_num, FLOOR_CONFIG[1])
	if location_label:
		location_label.text = cfg["title"]
	_update_floor_buttons_visual()

	if is_inside_tree() and fade_overlay:
		fade_overlay.color = Color(0, 0, 0, 0.6)
		var tw := create_tween()
		if tw:
			tw.tween_property(fade_overlay, "color", Color(0, 0, 0, 0), 0.25)

	# Очистка старых объектов и стен
	for child in props_container.get_children():
		child.queue_free()
	for child in walls_body.get_children():
		child.queue_free()

	# Перемещение игрока к лифту
	if player:
		player.position = cfg["spawn_pos"]
		player.velocity = Vector2.ZERO

	# Создание стен коллизий и интерактивных объектов для этажа
	_build_floor_collisions(floor_num)
	_build_floor_interactables(floor_num)

	if floor_view:
		floor_view.queue_redraw()
	if minimap_control:
		minimap_control.queue_redraw()

# --- КОЛЛИЗИИ СТЕН (StaticBody2D) ---
func _build_floor_collisions(floor_num: int) -> void:
	if floor_num == 1:
		# Внешний периметр этажа 1
		_add_wall_box(Vector2(1100, 40), Vector2(2100, 30))   # Северная стена
		_add_wall_box(Vector2(1100, 1340), Vector2(2100, 30))  # Южная стена
		_add_wall_box(Vector2(50, 700), Vector2(30, 1300))     # Западная стена
		_add_wall_box(Vector2(2050, 700), Vector2(30, 1300))   # Восточная стена

		# Внутренние стены
		# Перегородка Сада Флоры слева (x = 390) с проёмом (y = 700..840)
		_add_wall_box(Vector2(390, 480), Vector2(24, 280))
		_add_wall_box(Vector2(390, 1050), Vector2(24, 280))

		# Перегородка правого крыла (x = 1190) с проёмами в Кафетерий и Оружейную
		_add_wall_box(Vector2(1190, 260), Vector2(24, 180))
		_add_wall_box(Vector2(1190, 680), Vector2(24, 180))
		_add_wall_box(Vector2(1190, 1180), Vector2(24, 180))

		# Разделитель между Кафетерием и Оружейной (y = 730)
		_add_wall_box(Vector2(1620, 730), Vector2(860, 24))

		# Лифтовой холл (x: 650..950, y: 60..280)
		_add_wall_box(Vector2(640, 170), Vector2(24, 240))
		_add_wall_box(Vector2(960, 170), Vector2(24, 240))

		# Мебель и структуры:
		_add_wall_box(Vector2(800, 410), Vector2(200, 45))  # Ресепшн
		# 6 Колонн
		_add_wall_box(Vector2(550, 480), Vector2(44, 44))
		_add_wall_box(Vector2(1050, 480), Vector2(44, 44))
		_add_wall_box(Vector2(550, 780), Vector2(44, 44))
		_add_wall_box(Vector2(1050, 780), Vector2(44, 44))
		_add_wall_box(Vector2(550, 1080), Vector2(44, 44))
		_add_wall_box(Vector2(1050, 1080), Vector2(44, 44))
		# Кафе-бар и витрины
		_add_wall_box(Vector2(1450, 300), Vector2(260, 45)) # Стойка бара
		_add_wall_box(Vector2(240, 760), Vector2(160, 180)) # Бассейн фонтана
		_add_wall_box(Vector2(1450, 880), Vector2(60, 45))  # Витрина конусов 1
		_add_wall_box(Vector2(1650, 880), Vector2(60, 45))  # Витрина конусов 2
		_add_wall_box(Vector2(1850, 880), Vector2(60, 45))  # Витрина конусов 3

	elif floor_num == 2:
		# Внешний периметр этажа 2
		_add_wall_box(Vector2(1100, 40), Vector2(2100, 30))
		_add_wall_box(Vector2(1100, 1340), Vector2(2100, 30))
		_add_wall_box(Vector2(50, 700), Vector2(30, 1300))
		_add_wall_box(Vector2(2130, 700), Vector2(30, 1300))

		# Внутренние стены
		# Перегородка Серверной (x = 410) с проходом (y = 620..760)
		_add_wall_box(Vector2(410, 400), Vector2(24, 280))
		_add_wall_box(Vector2(410, 1000), Vector2(24, 300))

		# Перегородка Кибер-Архива (x = 1290) с проходом (y = 620..760)
		_add_wall_box(Vector2(1290, 400), Vector2(24, 280))
		_add_wall_box(Vector2(1290, 1000), Vector2(24, 300))

		# Лифтовой шлюз
		_add_wall_box(Vector2(640, 170), Vector2(24, 240))
		_add_wall_box(Vector2(960, 170), Vector2(24, 240))

		# Мебель и структуры:
		_add_wall_box(Vector2(860, 260), Vector2(680, 40))  # Стена мониторов
		_add_wall_box(Vector2(860, 680), Vector2(150, 150)) # Голо-стол
		# Серверные шкафы
		_add_wall_box(Vector2(160, 460), Vector2(80, 45))
		_add_wall_box(Vector2(160, 620), Vector2(80, 45))
		_add_wall_box(Vector2(160, 780), Vector2(80, 45))
		_add_wall_box(Vector2(160, 940), Vector2(80, 45))
		_add_wall_box(Vector2(320, 460), Vector2(80, 45))
		_add_wall_box(Vector2(320, 620), Vector2(80, 45))
		# Дата-башни архива
		_add_wall_box(Vector2(1500, 400), Vector2(100, 45))
		_add_wall_box(Vector2(1700, 400), Vector2(100, 45))
		_add_wall_box(Vector2(1900, 400), Vector2(100, 45))
		_add_wall_box(Vector2(1500, 920), Vector2(100, 45))
		_add_wall_box(Vector2(1700, 920), Vector2(100, 45))
		_add_wall_box(Vector2(1900, 920), Vector2(100, 45))

	elif floor_num == 3:
		# Внешний периметр этажа 3
		_add_wall_box(Vector2(1100, 40), Vector2(2100, 30))
		_add_wall_box(Vector2(1100, 1340), Vector2(2100, 30))
		_add_wall_box(Vector2(80, 700), Vector2(30, 1300))
		_add_wall_box(Vector2(2060, 700), Vector2(30, 1300))

		# Внутренние стены
		# Перегородка Зала Совета и Террасы (x = 1000) с арочным выходом (y = 660..800)
		_add_wall_box(Vector2(1000, 460), Vector2(24, 280))
		_add_wall_box(Vector2(1000, 1020), Vector2(24, 280))

		# Кабинет Командующего вверху (y = 330, x: 720..1300)
		_add_wall_box(Vector2(1010, 330), Vector2(580, 24))

		# Лифтовой холл (x: 250..550, y: 70..280)
		_add_wall_box(Vector2(240, 170), Vector2(24, 220))
		_add_wall_box(Vector2(560, 170), Vector2(24, 220))

		# Мебель и структуры:
		_add_wall_box(Vector2(540, 760), Vector2(180, 140)) # Стол Совета
		_add_wall_box(Vector2(540, 520), Vector2(90, 40))   # Подиум Кодекса
		_add_wall_box(Vector2(1010, 110), Vector2(120, 35)) # Камин
		_add_wall_box(Vector2(1010, 220), Vector2(140, 45)) # Письменный стол
		_add_wall_box(Vector2(1650, 720), Vector2(120, 120)) # Основание телескопа

func _add_wall_box(pos: Vector2, size: Vector2) -> void:
	var col := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = size
	col.shape = rect
	col.position = pos
	walls_body.add_child(col)

# --- ИНТЕРАКТИВНЫЕ ОБЪЕКТЫ ---
func _build_floor_interactables(floor_num: int) -> void:
	if floor_num == 1:
		_spawn_interactable("elevator", "🛗 Лифт Штаба Эмпирейцев", "Выбрать этаж", "elevator", "🛗", Color(0.99, 0.88, 0.28), Vector2(800, 130))
		_spawn_interactable("info_kiosk", "💁 Голографический Консьерж", "Справка о цитадели", "dialogue", "ℹ️", Color(0.3, 0.8, 1.0), Vector2(800, 370))
		_spawn_interactable("coffee_machine", "☕ Кофемашина «Эмпирейский эспрессо»", "Сварить кофе (+25% СКР)", "coffee", "☕", Color(1.0, 0.75, 0.3), Vector2(1450, 260))
		_spawn_interactable("jukebox", "📻 Неоновый Музыкальный Автомат", "Сменить трек", "jukebox", "🎵", Color(0.9, 0.4, 0.9), Vector2(1920, 260))
		_spawn_interactable("armory_showcase", "⚔️ Стенд Световых Конусов Эмпирейцев", "Осмотреть вооружение", "armory", "💎", Color(0.99, 0.88, 0.28), Vector2(1450, 840))
		_spawn_interactable("relic_synth", "🔮 Верстак Синтеза Реликвий", "Инспекция реликвий", "inspect", "🔮", Color(0.85, 0.55, 1.0), Vector2(1700, 1080))

	elif floor_num == 2:
		_spawn_interactable("elevator", "🛗 Лифт Штаба Эмпирейцев", "Выбрать этаж", "elevator", "🛗", Color(0.99, 0.88, 0.28), Vector2(800, 130))
		_spawn_interactable("holo_table", "🌌 Тактический Голо-Стол Операций", "Сводка боевых операций", "tactics", "🌌", Color(0.25, 0.85, 1.0), Vector2(860, 680))
		_spawn_interactable("npc_isaac", "Айзек • Глава Совета", "Поговорить с Айзеком", "dialogue", "💬", Color(0.3, 0.85, 0.5), Vector2(730, 640))
		_spawn_interactable("grand_archive", "📚 Великий Архив Эмпирейцев", "Читать хроники фракций", "archive", "📚", Color(0.99, 0.88, 0.28), Vector2(1700, 660))
		_spawn_interactable("deep_transmitter", "📡 Трансивер Дальней Связи", "Перехват сигналов Бездны", "inspect", "📡", Color(0.3, 0.8, 1.0), Vector2(240, 1080))

	elif floor_num == 3:
		_spawn_interactable("elevator", "🛗 Лифт Штаба Эмпирейцев", "Выбрать этаж", "elevator", "🛗", Color(0.99, 0.88, 0.28), Vector2(400, 130))
		_spawn_interactable("npc_marina", "Марина • Хранитель небес", "Поговорить с Мариной", "dialogue", "🕊", Color(0.25, 0.78, 0.98), Vector2(460, 700))
		_spawn_interactable("npc_joan", "Жоан • Проводник Памяти", "Поговорить с Жоаном", "dialogue", "✨", Color(0.75, 0.55, 0.98), Vector2(620, 700))
		_spawn_interactable("council_codex", "📜 Кодекс Верховного Командования", "Читать заветы Эмпирейцев", "inspect", "📜", Color(0.99, 0.88, 0.28), Vector2(540, 490))
		_spawn_interactable("telescope", "🔭 Астрономический Телескоп Террасы", "Взглянуть на Бездну и звёзды", "telescope", "🔭", Color(0.4, 0.85, 1.0), Vector2(1650, 720))
		_spawn_interactable("commander_desk", "🗄 Рабочий стол Командующего", "Изучить секретные приказы", "inspect", "🗄", Color(0.9, 0.8, 0.5), Vector2(1010, 200))

func _spawn_interactable(id: String, title_text: String, prompt: String, type: String, emoji: String, glow_col: Color, pos: Vector2) -> HQInteractable2D:
	var item := HQInteractable2D.new()
	item.interact_id = id
	item.title = title_text
	item.prompt_text = prompt
	item.interact_type = type
	item.icon_emoji = emoji
	item.glow_color = glow_col
	item.position = pos
	props_container.add_child(item)
	item.interacted.connect(_on_object_interacted)
	return item

# --- ОБРАБОТКА ДЕЙСТВИЙ И ВЗАИМОДЕЙСТВИЙ ---
func _on_object_interacted(obj: HQInteractable2D, _actor: Node2D) -> void:
	if not dialog_modal:
		return

	if obj.interact_id == "elevator":
		_open_elevator_dialog()
	elif obj.interact_id == "coffee_machine":
		_open_coffee_dialog()
	elif obj.interact_id == "holo_table":
		_open_tactics_dialog()
	elif obj.interact_id == "grand_archive":
		_open_archive_dialog("empyreans")
	elif obj.interact_id == "npc_marina":
		_open_marina_dialog()
	elif obj.interact_id == "npc_isaac":
		_open_isaac_dialog()
	elif obj.interact_id == "npc_joan":
		_open_joan_dialog()
	elif obj.interact_id == "telescope":
		_open_telescope_dialog()
	elif obj.interact_id == "armory_showcase":
		_open_armory_dialog()
	elif obj.interact_id == "jukebox":
		_open_jukebox_dialog()
	elif obj.interact_id == "info_kiosk":
		_open_kiosk_dialog()
	elif obj.interact_id == "council_codex":
		_open_codex_dialog()
	elif obj.interact_id == "relic_synth" or obj.interact_id == "deep_transmitter" or obj.interact_id == "commander_desk":
		_open_generic_inspect_dialog(obj)

func _open_elevator_dialog() -> void:
	var body := "[color=#ffe566][b]Центральная лифтовая шахта Цитадели Эмпирейцев.[/b][/color]\n\n"
	body += "Выберите пункт назначения:\n"
	body += "• [color=#ffd700]Этаж 1[/color]: Вестибюль, Кафетерий и Лаунж, Оружейная комната.\n"
	body += "• [color=#38bdf8]Этаж 2[/color]: Оперативный Командный Центр, Голо-стол и Великий Архив.\n"
	body += "• [color=#c084fc]Этаж 3[/color]: Зал Верховного Совета и Панорамная Смотровая Терраса.\n"
	
	var buttons: Array[Dictionary] = [
		{"text": "1F Вестибюль", "action_id": "goto_floor_1", "is_primary": (current_floor != 1)},
		{"text": "2F Тактический центр", "action_id": "goto_floor_2", "is_primary": (current_floor != 2)},
		{"text": "3F Зал Совета", "action_id": "goto_floor_3", "is_primary": (current_floor != 3)},
		{"text": "Остаться", "action_id": "close"}
	]
	dialog_modal.show_dialog("🛗 Лифт Цитадели", "Выбор этажа комплекса", body, "", buttons, "elevator")

func _open_coffee_dialog() -> void:
	var body := "[color=#fef08a][b]Кофемашина высшего класса «Эмпирейский эспрессо»[/b][/color]\n\n"
	body += "Синтезирует идеальный энергетический напиток на основе очищенных зёрен с планеты Краснодар и солнечной пыльцы Эмпирейцев.\n\n"
	body += "[color=#4ade80]• Чашка кофе ускоряет перемещение аватара на +25% на 45 секунд![/color]"
	
	var buttons: Array[Dictionary] = [
		{"text": "☕ Сварить Эспрессо (+25% СКР)", "action_id": "drink_coffee", "is_primary": true, "min_width": 240.0},
		{"text": "🍵 Заварить Небесный Чай", "action_id": "drink_tea", "min_width": 200.0},
		{"text": "Отойти", "action_id": "close"}
	]
	dialog_modal.show_dialog("☕ Кофемашина «Эмпирейский эспрессо»", "Лаунж-зона • Энергетический бар", body, "", buttons, "coffee")

func _open_tactics_dialog() -> void:
	var progress := TeamConfig.current_level_progress
	var stars: int = TeamConfig.get_total_stars()
	var body := "[color=#38bdf8][b]ОПЕРАТИВНЫЙ ГОЛОГРАФИЧЕСКИЙ СТОЛ[/b][/color]\n\n"
	body += "Текущий статус военной кампании против Бездны:\n"
	body += "• Исследовано рубежей: [color=#fde047]%d / 60[/color]\n" % progress
	body += "• Собрано Звёзд Памяти: [color=#fde047]%d ★[/color]\n\n" % stars
	body += "[color=#ffe566][b]Доктрина фракции «Эмпирейцы» в бою:[/b][/color]\n"
	body += "• [2 союзника]: Сила атаки Эмпирейцев повышена на [color=#fde047]+30%[/color].\n"
	body += "• [4 союзника]: 100% Крит. шанс на первые 4 хода боя! Позволяет уничтожать противников в первой же ротации.\n\n"
	body += "Совет командования: Сочетайте Марину, Айзека, Жоана и Сару для максимального синергетического взрыва."
	
	var buttons: Array[Dictionary] = [
		{"text": "Понятно", "action_id": "close", "is_primary": true}
	]
	dialog_modal.show_dialog("🌌 Тактический Голо-Стол", "Оперативный статус секторов Бездны", body, "", buttons, "tactics")

func _open_archive_dialog(faction_key: String) -> void:
	TeamConfig.record_hq_event_action("checked_archive")
	var f_info: Dictionary = FactionSystem.FACTIONS.get(faction_key, FactionSystem.FACTIONS["empyreans"])
	var f_name: String = f_info["name"]
	var f_icon: String = FactionSystem.FACTION_ICONS.get(faction_key, "☀️")
	var f_color: Color = FactionSystem.FACTION_COLORS.get(faction_key, Color.WHITE)
	var hex_col: String = f_color.to_html(false)

	var body := "[color=#%s][b]%s %s — ХРОНИКИ И ДОКТРИНА[/b][/color]\n\n" % [hex_col, f_icon, f_name]
	var members: Array = f_info.get("members", [])
	body += "Участники фракции: [color=#fde047]%s[/color]\n\n" % ", ".join(members)
	body += "[b]Особенности синергии отряда:[/b]\n"
	var tiers: Dictionary = f_info.get("desc_tiers", {})
	for tier in tiers:
		body += "• [%s участника]: %s\n" % [str(tier), str(tiers[tier])]

	var buttons: Array[Dictionary] = [
		{"text": "☀️ Эмпирейцы", "action_id": "archive_empyreans"},
		{"text": "🕊 Хранители небес", "action_id": "archive_sky_guardians"},
		{"text": "🔥 Рассвет Хаоса", "action_id": "archive_chaos"},
		{"text": "💀 Обречённые", "action_id": "archive_doomed"},
		{"text": "💻 Консоль", "action_id": "archive_console"},
		{"text": "Закрыть архив", "action_id": "close"}
	]
	dialog_modal.show_dialog("📚 Великий Архив Эмпирейцев", "Хроники и досье на 7 фракций мира", body, "", buttons, "archive")

func _open_marina_dialog() -> void:
	var body := "«Приветствую тебя в Цитадели, путник. Пока небеса хранят воспоминания, Бездна не сможет поглотить наш мир.\n\n"
	body += "Как Хранитель Небес, я призываю Деву Луны и Духов Памяти. Они наносят чистый урон и двигают союзников вперёд.\n\n"
	body += "Если в бою тебе встретится крепкая стойкость врага — доверься пробитию и моим духам. Мы никогда не подведём.»"
	
	var buttons: Array[Dictionary] = [
		{"text": "Слава Небесам!", "action_id": "close", "is_primary": true}
	]
	dialog_modal.show_dialog("Марина", "Хранитель небес • Лидер стражей", body, "res://assets/characters/marina.jpg", buttons, "npc_marina")

func _open_isaac_dialog() -> void:
	var body := "«Рад видеть дисциплину в рядах. Я проанализировал последние 60 боевых столкновений с силами Бездны.\n\n"
	body += "Завеса Восстания Кайла сильна, однако точечные суперпробития и синхронизация протоколов Консоли сводят его преимущество к нулю.\n\n"
	body += "Штаб функционирует штатно. Все защитные рубежи 3-х этажей активны.»"
	
	var buttons: Array[Dictionary] = [
		{"text": "Принято, Айзек", "action_id": "close", "is_primary": true}
	]
	dialog_modal.show_dialog("Айзек", "Глава Верховного Совета Эмпирейцев", body, "res://assets/characters/isaac.jpg", buttons, "npc_isaac")

func _open_joan_dialog() -> void:
	var body := "«Слышишь этот тихий шелест? Это эхо тех, кто когда-то стоял на этой террасе...\n\n"
	body += "Форма духа открывает истинное зрение. Память — не просто прошлое, это оружие, способное рассечь квантовую тьму.\n\n"
	body += "Останься здесь на мгновение, посмотри на звёзды. Даже в самой глубокой пустоте горит свет.»"
	
	var buttons: Array[Dictionary] = [
		{"text": "Внимать тишине", "action_id": "close", "is_primary": true}
	]
	dialog_modal.show_dialog("Жоан", "Проводник Памяти • Форма духа", body, "res://assets/characters/joan_spirit.jpg", buttons, "npc_joan")

func _open_telescope_dialog() -> void:
	TeamConfig.record_hq_event_action("used_telescope")
	var body := "[color=#38bdf8][b]Взгляд сквозь призму звёздного телескопа террасы...[/b][/color]\n\n"
	body += "Перед вашим взором открывается бескрайнее полотно космоса: мерцающие туманности созвездия Эмпирей, золотые вспышки сверхновых и далёкие фиолетовые разломы Бездны.\n\n"
	body += "Отсюда видно, насколько хрупок этот мир — и за что именно сражаются стражи Цитадели каждый день."
	
	var buttons: Array[Dictionary] = [
		{"text": "Отойти от окуляра", "action_id": "close", "is_primary": true}
	]
	dialog_modal.show_dialog("🔭 Астрономический Телескоп", "Смотровая терраса • Вид на космос", body, "", buttons, "telescope")

func _open_armory_dialog() -> void:
	var body := "[color=#ffe566][b]Оружейная палата Эмпирейцев[/b][/color]\n\n"
	body += "В герметичных витринах покоятся легендарные Световые Конусы:\n"
	body += "• [color=#fde047]«Свет Рассвета»[/color] — легендарный конус Пути Сохранения.\n"
	body += "• [color=#38bdf8]«Небесный Завет»[/color] — сигнатурный конус Марины, усиливающий урон Духов Памяти.\n"
	body += "• [color=#c084fc]«Эхо Прошлых Жизней»[/color] — конус Жоана, аккумулирующий энергию сверхспособности."
	
	var buttons: Array[Dictionary] = [
		{"text": "Закрыть стенд", "action_id": "close", "is_primary": true}
	]
	dialog_modal.show_dialog("⚔️ Оружейная Палата", "Стенды легендарного снаряжения", body, "", buttons, "armory")

func _open_jukebox_dialog() -> void:
	var tracks := [
		{"name": "Spellbound Dreamscape (Атмосферный)", "path": "res://assets/audio/spellbound_dreamscape.mp3"},
		{"name": "My Heart (Спокойный лаунж)", "path": "res://assets/audio/my_heart.mp3"},
		{"name": "Silent Gambit (Тактический эмбиент)", "path": "res://assets/audio/silent_gambit.mp3"}
	]
	var body := "[color=#f472b6][b]Неоновый музыкальный автомат лаунж-зоны[/b][/color]\n\nВыберите музыкальное сопровождение штаб-квартиры:"
	var buttons: Array[Dictionary] = [
		{"text": "🎵 Dreamscape", "action_id": "play_dreamscape", "min_width": 170.0},
		{"text": "🎵 My Heart", "action_id": "play_myheart", "min_width": 170.0},
		{"text": "🎵 Silent Gambit", "action_id": "play_gambit", "min_width": 170.0},
		{"text": "Закрыть", "action_id": "close"}
	]
	dialog_modal.show_dialog("📻 Музыкальный Автомат", "Управление звуковым фоном", body, "", buttons, "jukebox")

func _open_kiosk_dialog() -> void:
	var body := "«Добро пожаловать в Штаб-квартиру Эмпирейцев!\n\n"
	body += "Наш комплекс построен на парящей платформе над планетой Краснодар. На 1 этаже вы найдёте лаунж и оружейную, на 2 этаже — военный штаб и библиотеку, на 3 этаже — зал совета и панорамную террасу с телескопом.\n\n"
	body += "Используйте лифт в северном крыле для перемещения между уровнями!»"
	var buttons: Array[Dictionary] = [{"text": "Благодарю", "action_id": "close", "is_primary": true}]
	dialog_modal.show_dialog("💁 Информационный Консьерж", "Гид по комплексу цитадели", body, "", buttons, "kiosk")

func _open_codex_dialog() -> void:
	var body := "[color=#ffd700][b]КОДЕКС ВЕРХОВНОГО КОМАНДОВАНИЯ ЭМПИРЕЙЦЕВ[/b][/color]\n\n"
	body += "1. [i]Свет рождается из стойкости.[/i] Ни один враг не сможет устоять перед несокрушимым щитом веры.\n"
	body += "2. [i]Память священна.[/i] Духи прошлого направляют клинок настоящего.\n"
	body += "3. [i]Единство порождает силу.[/i] Отряд из 4-х соратников Эмпирейцев сокрушает любую тьму гарантированными критическими ударами."
	var buttons: Array[Dictionary] = [{"text": "Присягнуть Кодексу", "action_id": "close", "is_primary": true}]
	dialog_modal.show_dialog("📜 Кодекс Эмпирейцев", "Священные заветы Верховного Совета", body, "", buttons, "codex")

func _open_generic_inspect_dialog(obj: HQInteractable2D) -> void:
	var body := "Вы внимательно осматриваете: [color=#ffe566]%s[/color].\n\nВсе системы работают в штатном режиме высокой готовности." % obj.title
	var buttons: Array[Dictionary] = [{"text": "Ок", "action_id": "close", "is_primary": true}]
	dialog_modal.show_dialog(obj.title, "Осмотр объекта", body, "", buttons, "generic")

func _on_modal_action(action_id: String, _extra: Dictionary) -> void:
	if action_id == "goto_floor_1":
		dialog_modal.close()
		load_floor(1)
	elif action_id == "goto_floor_2":
		dialog_modal.close()
		load_floor(2)
	elif action_id == "goto_floor_3":
		dialog_modal.close()
		load_floor(3)
	elif action_id == "drink_coffee" or action_id == "drink_tea":
		TeamConfig.record_hq_event_action("drank_coffee")
		if player:
			player.apply_speed_buff(1.25, 45.0)
		dialog_modal.close()
	elif action_id.begins_with("archive_"):
		var f_key := action_id.replace("archive_", "")
		_open_archive_dialog(f_key)
	elif action_id == "play_dreamscape":
		_switch_music("res://assets/audio/spellbound_dreamscape.mp3")
		dialog_modal.close()
	elif action_id == "play_myheart":
		_switch_music("res://assets/audio/my_heart.mp3")
		dialog_modal.close()
	elif action_id == "play_gambit":
		_switch_music("res://assets/audio/silent_gambit.mp3")
		dialog_modal.close()

func _switch_music(track_path: String) -> void:
	if ResourceLoader.exists(track_path) and bgm_player:
		var stream: AudioStream = load(track_path) as AudioStream
		if stream is AudioStreamMP3:
			(stream as AudioStreamMP3).loop = true
		bgm_player.stream = stream
		bgm_player.play()

func _on_exit_to_menu() -> void:
	TeamConfig.battle_mode = "story"
	get_tree().change_scene_to_file("res://scenes/main_menu/main_menu.tscn")

# -------------------------------------------------------------
# ВСПОМОГАТЕЛЬНЫЕ КЛАССЫ ОТРИСОВКИ (Floor & Minimap Renderers)
# -------------------------------------------------------------
class CustomFloorRenderer extends Node2D:
	var hq: EmpyreanHQ2D

	func _init(p_hq: EmpyreanHQ2D) -> void:
		hq = p_hq

	func _draw() -> void:
		if not hq:
			return
		var floor_num := hq.current_floor
		var time := Time.get_ticks_msec() * 0.001

		if floor_num == 1:
			_draw_floor_1(time)
		elif floor_num == 2:
			_draw_floor_2(time)
		elif floor_num == 3:
			_draw_floor_3(time)

	# =========================================================
	# ЭТАЖ 1: ВЕЛИКИЙ АТРИУМ, САД ФЛОРЫ, ЛАУНЖ-БАР И ОРУЖЕЙНАЯ
	# =========================================================
	func _draw_floor_1(time: float) -> void:
		# 1. Внешний фон террасы цитадели (не пустота!)
		_draw_citadel_exterior_backdrop(Color(0.08, 0.10, 0.15))

		# 2. Комнаты
		# Центральный Атриум
		var r_atrium := Rect2(400, 280, 800, 920)
		_draw_marble_checkerboard(r_atrium)

		# Сад Небесной Флоры (слева)
		var r_garden := Rect2(80, 420, 320, 680)
		_draw_flagstone_garden(r_garden, time)

		# Кафетерий и Лаунж (справа вверху)
		var r_lounge := Rect2(1200, 180, 820, 540)
		_draw_wood_parquet(r_lounge)

		# Оружейная и Лаборатория (справа внизу)
		var r_armory := Rect2(1200, 740, 820, 560)
		_draw_industrial_grating(r_armory, time)

		# Лифтовой холл (вверху)
		var r_lift := Rect2(650, 60, 300, 220)
		_draw_marble_checkerboard(r_lift)

		# Коридоры и проходы
		draw_rect(Rect2(380, 700, 40, 140), Color(0.25, 0.28, 0.35), true)
		draw_rect(Rect2(1180, 380, 40, 140), Color(0.28, 0.18, 0.14), true)
		draw_rect(Rect2(1180, 880, 40, 140), Color(0.18, 0.22, 0.28), true)
		draw_rect(Rect2(730, 260, 140, 40), Color(0.55, 0.10, 0.16), true)

		# 3. Декоративные структуры Атриума
		# Красная бархатная ковровая дорожка с золотым орнаментом
		var carpet_rect := Rect2(740, 60, 120, 1120)
		draw_rect(carpet_rect, Color(0.55, 0.10, 0.16), true)
		draw_rect(carpet_rect, Color(0.99, 0.88, 0.28, 0.85), false, 2.0)
		var cy := 100.0
		while cy < 1180.0:
			draw_line(Vector2(745, cy), Vector2(855, cy), Color(0.99, 0.88, 0.28, 0.35), 1.5)
			cy += 80.0

		# Большой солнечный герб Эмпирейцев в центре Атриума
		_draw_empyrean_sun_crest(Vector2(800, 780), 130.0, time)

		# Стойка ресепшна
		_draw_reception_desk(Vector2(800, 410))

		# 6 Мраморных колонн с золотыми капителями
		var pillars := [
			Vector2(550, 480), Vector2(1050, 480),
			Vector2(550, 780), Vector2(1050, 780),
			Vector2(550, 1080), Vector2(1050, 1080)
		]
		for p in pillars:
			_draw_marble_pillar(p)

		# 4. Структуры Лаунжа
		_draw_bar_counter(Vector2(1450, 300), 260.0)
		_draw_lounge_booth(Vector2(1750, 320))
		_draw_lounge_booth(Vector2(1450, 550))
		_draw_lounge_booth(Vector2(1800, 550))
		_draw_jukebox(Vector2(1920, 260), time)

		# 5. Структуры Оружейной
		_draw_light_cone_showcase(Vector2(1450, 880), "💎 Свет", Color(1.0, 0.85, 0.3), time)
		_draw_light_cone_showcase(Vector2(1650, 880), "🕊 Небеса", Color(0.3, 0.8, 1.0), time + 1.0)
		_draw_light_cone_showcase(Vector2(1850, 880), "✨ Память", Color(0.8, 0.5, 1.0), time + 2.0)
		_draw_relic_forge(Vector2(1700, 1080), time)

		# 6. Лифтовые двери
		_draw_lift_doors(Vector2(800, 70), "ЭТАЖ 1 • ВЕСТИБЮЛЬ", Color(0.99, 0.88, 0.28))

		# 7. Архитектурные стены
		_draw_thick_wall(r_atrium, Color(0.99, 0.88, 0.28))
		_draw_thick_wall(r_garden, Color(0.35, 0.85, 0.55))
		_draw_thick_wall(r_lounge, Color(0.95, 0.65, 0.30))
		_draw_thick_wall(r_armory, Color(0.30, 0.70, 0.95))
		_draw_thick_wall(r_lift, Color(0.99, 0.88, 0.28))

	# =========================================================
	# ЭТАЖ 2: КИБЕРНЕТИЧЕСКИЙ МОСТИК, СЕРВЕРНОЕ ЯДРО И АРХИВ
	# =========================================================
	func _draw_floor_2(time: float) -> void:
		# 1. Кибер-фон с техническими коммуникациями
		_draw_cyber_backdrop()

		# 2. Комнаты
		# Оперативный Командный Мостик (Center)
		var r_bridge := Rect2(420, 280, 880, 920)
		_draw_cyber_hex_floor(r_bridge, time)

		# Серверное Ядро (Left)
		var r_server := Rect2(80, 380, 340, 820)
		_draw_server_room_floor(r_server)

		# Великий Кибер-Архив (Right)
		var r_archive := Rect2(1300, 220, 800, 980)
		_draw_archive_floor(r_archive, time)

		# Лифтовой шлюз (North)
		var r_lift := Rect2(650, 60, 300, 220)
		_draw_cyber_hex_floor(r_lift, time)

		# Проходы
		_draw_cyber_conduit_path(Rect2(400, 620, 40, 140))
		_draw_cyber_conduit_path(Rect2(1280, 620, 40, 140))
		_draw_cyber_conduit_path(Rect2(730, 260, 140, 40))

		# 3. Декорации Мостика
		_draw_hazard_border(Rect2(650, 500, 420, 380))
		_draw_northern_monitor_wall(Vector2(530, 230), time)
		_draw_tactical_holo_table(Vector2(860, 680), 110.0, time)

		# Операторские консоли
		_draw_operator_console(Vector2(560, 500), -0.4)
		_draw_operator_console(Vector2(1160, 500), 0.4)
		_draw_operator_console(Vector2(560, 880), -0.4)
		_draw_operator_console(Vector2(1160, 880), 0.4)

		# 4. Серверная: стойки и трансивер
		var server_racks := [
			Vector2(160, 460), Vector2(160, 620), Vector2(160, 780), Vector2(160, 940),
			Vector2(320, 460), Vector2(320, 620)
		]
		for s in server_racks:
			_draw_server_rack_cabinet(s, time)
		_draw_satellite_dish_terminal(Vector2(240, 1080), time)

		# 5. Кибер-Архив: дата-башни
		var data_stacks := [
			Vector2(1500, 400), Vector2(1700, 400), Vector2(1900, 400),
			Vector2(1500, 920), Vector2(1700, 920), Vector2(1900, 920)
		]
		for ds in data_stacks:
			_draw_data_stack_pod(ds, time)
		_draw_archive_central_dais(Vector2(1700, 660), time)

		# 6. Лифтовые двери
		_draw_lift_doors(Vector2(800, 70), "ЭТАЖ 2 • ТАКТИЧЕСКИЙ ЦЕНТР", Color(0.25, 0.85, 1.0))

		# 7. Стены
		_draw_thick_wall(r_bridge, Color(0.25, 0.85, 1.0))
		_draw_thick_wall(r_server, Color(0.20, 0.90, 0.60))
		_draw_thick_wall(r_archive, Color(0.35, 0.70, 0.98))
		_draw_thick_wall(r_lift, Color(0.25, 0.85, 1.0))

	# =========================================================
	# ЭТАЖ 3: ЗАЛ ВЕРХОВНОГО СОВЕТА, КАБИНЕТ И СМОТРОВАЯ ТЕРРАСА
	# =========================================================
	func _draw_floor_3(time: float) -> void:
		# 1. Живая космическая туманность
		_draw_deep_space_panorama(time)

		# 2. Комнаты
		# Зал Совета (Left)
		var r_council := Rect2(120, 340, 840, 880)
		_draw_council_velvet_floor(r_council, time)

		# Смотровая терраса (Right) — Кристальное прозрачное стекло!
		var r_terrace := Rect2(1060, 220, 960, 1020)
		_draw_transparent_glass_terrace(r_terrace, time)

		# Кабинет Командующего (Top Center)
		var r_study := Rect2(720, 80, 580, 260)
		_draw_wood_parquet(r_study)

		# Лифтовой вестибюль (North-West)
		var r_lift := Rect2(250, 80, 300, 220)
		_draw_council_velvet_floor(r_lift, time)

		# Проходы
		draw_rect(Rect2(940, 660, 140, 140), Color(0.28, 0.16, 0.38), true)
		draw_rect(Rect2(580, 320, 140, 40), Color(0.28, 0.16, 0.38), true)
		draw_rect(Rect2(330, 280, 140, 60), Color(0.28, 0.16, 0.38), true)

		# 3. Декорации Зала Совета
		_draw_council_horseshoe_table(Vector2(540, 760))
		_draw_council_podium(Vector2(540, 520), time)

		# 4. Кабинет Командующего: Камин и стол
		_draw_cozy_fireplace(Vector2(1010, 100), time)
		_draw_commander_desk(Vector2(1010, 220))

		# 5. Смотровая терраса: Телескоп, перила, клумбы
		_draw_brass_telescope(Vector2(1650, 720))
		_draw_terrace_golden_balustrade(r_terrace)
		_draw_celestial_flower_bench(Vector2(1300, 400))
		_draw_celestial_flower_bench(Vector2(1300, 1000))

		# 6. Лифтовые двери Совета
		_draw_lift_doors(Vector2(400, 70), "ЭТАЖ 3 • ВЕРХОВНЫЙ СОВЕТ", Color(0.75, 0.55, 0.98))

		# 7. Стены
		_draw_thick_wall(r_council, Color(0.75, 0.55, 0.98))
		_draw_thick_wall(r_study, Color(0.95, 0.70, 0.30))
		_draw_thick_wall(r_lift, Color(0.75, 0.55, 0.98))

	# ---------------------------------------------------------
	# ВСПОМОГАТЕЛЬНЫЕ МЕТОДЫ ПРОРИСОВКИ ДЕТАЛЕЙ
	# ---------------------------------------------------------
	func _draw_citadel_exterior_backdrop(col: Color) -> void:
		draw_rect(Rect2(-500, -500, 3200, 2600), col, true)
		# Сетка каменной кладки внешней террасы
		var step := 70.0
		var x := -400.0
		while x < 2600.0:
			draw_line(Vector2(x, -400), Vector2(x, 2000), Color(1, 1, 1, 0.03), 1.0)
			x += step
		var y := -400.0
		while y < 2000.0:
			draw_line(Vector2(-400, y), Vector2(2600, y), Color(1, 1, 1, 0.03), 1.0)
			y += step

	func _draw_marble_checkerboard(rect: Rect2) -> void:
		draw_rect(rect, Color(0.86, 0.84, 0.80), true)
		var tile_s := 50.0
		var alt_col := Color(0.78, 0.76, 0.70)
		var xi := 0
		var x := rect.position.x
		while x < rect.end.x:
			var yi := 0
			var y := rect.position.y
			while y < rect.end.y:
				if (xi + yi) % 2 == 1:
					var tw := minf(tile_s, rect.end.x - x)
					var th := minf(tile_s, rect.end.y - y)
					draw_rect(Rect2(x, y, tw, th), alt_col, true)
				draw_rect(Rect2(x, y, minf(tile_s, rect.end.x - x), minf(tile_s, rect.end.y - y)), Color(0.95, 0.88, 0.45, 0.12), false, 1.0)
				y += tile_s
				yi += 1
			x += tile_s
			xi += 1

	func _draw_wood_parquet(rect: Rect2) -> void:
		draw_rect(rect, Color(0.24, 0.14, 0.10), true)
		var step := 30.0
		var x := rect.position.x
		while x < rect.end.x:
			draw_line(Vector2(x, rect.position.y), Vector2(x, rect.end.y), Color(0.16, 0.09, 0.06), 1.5)
			x += step
		var y := rect.position.y
		while y < rect.end.y:
			draw_line(Vector2(rect.position.x, y), Vector2(rect.end.x, y), Color(0.32, 0.20, 0.14), 1.0)
			y += step * 2.0

	func _draw_flagstone_garden(rect: Rect2, time: float) -> void:
		draw_rect(rect, Color(0.18, 0.22, 0.24), true)
		# Пруд
		var pond := Rect2(140, 640, 200, 240)
		draw_rect(pond, Color(0.12, 0.35, 0.55), true)
		draw_rect(pond, Color(0.35, 0.75, 0.95, 0.8), false, 3.0)
		var rip := (sin(time * 2.5) + 1.0) * 0.5
		draw_arc(Vector2(240, 760), 30.0 + rip * 25.0, 0, TAU, 24, Color(0.5, 0.85, 1.0, 0.5 - rip * 0.4), 1.5)
		# Кувшинки
		draw_circle(Vector2(210, 730), 12.0, Color(0.2, 0.6, 0.3))
		draw_circle(Vector2(260, 780), 10.0, Color(0.2, 0.6, 0.3))
		# 4 Клумбы
		var planters := [Vector2(140, 480), Vector2(340, 480), Vector2(140, 980), Vector2(340, 980)]
		for pl in planters:
			draw_circle(pl, 22.0, Color(0.15, 0.18, 0.20))
			draw_circle(pl, 18.0, Color(0.25, 0.55, 0.35))
			draw_circle(pl, 7.0, Color(0.4, 0.9, 0.6))

	func _draw_industrial_grating(rect: Rect2, time: float) -> void:
		draw_rect(rect, Color(0.10, 0.12, 0.16), true)
		# Светящиеся силовые кабели
		var pulse := (sin(time * 3.0) + 1.0) * 0.5
		var conduit_col := Color(0.2, 0.7, 0.95, 0.4 + 0.3 * pulse)
		draw_line(Vector2(rect.position.x, 880), Vector2(rect.end.x, 880), conduit_col, 5.0)
		draw_line(Vector2(rect.position.x, 1080), Vector2(rect.end.x, 1080), conduit_col, 5.0)
		# Металлическая решётка
		var step := 40.0
		var x := rect.position.x
		while x < rect.end.x:
			draw_line(Vector2(x, rect.position.y), Vector2(x, rect.end.y), Color(0.16, 0.20, 0.26), 1.5)
			x += step

	func _draw_empyrean_sun_crest(c: Vector2, r: float, time: float) -> void:
		# Внешнее сияние
		draw_circle(c, r, Color(0.99, 0.88, 0.28, 0.08))
		draw_arc(c, r, 0, TAU, 48, Color(0.99, 0.88, 0.28, 0.8), 3.0)
		draw_arc(c, r * 0.7, 0, TAU, 36, Color(0.99, 0.88, 0.28, 0.5), 2.0)
		# 16 Лучей солнца
		for i in range(16):
			var a := float(i) * TAU / 16.0
			var p1 := c + Vector2(cos(a), sin(a)) * (r * 0.7)
			var p2 := c + Vector2(cos(a), sin(a)) * (r * 0.96)
			draw_line(p1, p2, Color(0.99, 0.88, 0.28, 0.8), 2.5)
		# Центральный солнечный диск
		draw_circle(c, 28.0, Color(1.0, 0.95, 0.65))

	func _draw_marble_pillar(p: Vector2) -> void:
		# Тень
		draw_circle(p + Vector2(0, 16), 26.0, Color(0, 0, 0, 0.35))
		# Основание
		draw_rect(Rect2(p - Vector2(24, 20), Vector2(48, 40)), Color(0.72, 0.70, 0.66), true)
		# Тело колонны (цилиндр)
		draw_circle(p, 20.0, Color(0.85, 0.84, 0.82))
		draw_circle(p - Vector2(4, 4), 16.0, Color(0.94, 0.93, 0.90))
		# Золотой капитель
		draw_arc(p, 22.0, 0, TAU, 24, Color(0.99, 0.88, 0.28), 2.5)
		draw_circle(p, 6.0, Color(0.99, 0.88, 0.28))

	func _draw_reception_desk(p: Vector2) -> void:
		var r := Rect2(p - Vector2(100, 20), Vector2(200, 40))
		draw_rect(r, Color(0.35, 0.18, 0.12), true)
		draw_rect(r, Color(0.99, 0.88, 0.28), false, 2.0)
		# Монитор
		draw_rect(Rect2(p - Vector2(20, 15), Vector2(40, 15)), Color(0.1, 0.2, 0.3), true)

	func _draw_bar_counter(p: Vector2, w: float) -> void:
		var r := Rect2(p - Vector2(w * 0.5, 20), Vector2(w, 40))
		draw_rect(r, Color(0.40, 0.20, 0.14), true)
		draw_rect(r, Color(0.90, 0.85, 0.78), false, 3.0)
		# Кофемашина
		draw_rect(Rect2(p - Vector2(25, 30), Vector2(50, 25)), Color(0.75, 0.75, 0.8), true)
		draw_circle(p + Vector2(0, -35), 4.0, Color(1, 1, 1, 0.6))

	func _draw_lounge_booth(p: Vector2) -> void:
		# Полукруглый диван
		draw_arc(p, 48.0, PI * 0.1, PI * 0.9, 24, Color(0.60, 0.14, 0.22), 22.0)
		draw_arc(p, 48.0, PI * 0.1, PI * 0.9, 24, Color(0.99, 0.88, 0.28), 2.0)
		# Кофейный столик в центре
		draw_circle(p + Vector2(0, 15), 18.0, Color(0.30, 0.16, 0.12))
		draw_circle(p + Vector2(0, 15), 18.0, Color(0.99, 0.88, 0.28, 0.5))

	func _draw_jukebox(p: Vector2, time: float) -> void:
		var r := Rect2(p - Vector2(24, 30), Vector2(48, 60))
		draw_rect(r, Color(0.12, 0.10, 0.20), true)
		draw_rect(r, Color(0.95, 0.35, 0.90), false, 2.0)
		# Эквалайзер
		for i in range(4):
			var bar_h := (sin(time * 6.0 + float(i) * 1.5) + 1.2) * 8.0
			draw_line(Vector2(p.x - 12 + i * 8, p.y + 10), Vector2(p.x - 12 + i * 8, p.y + 10 - bar_h), Color(0.3, 0.8, 1.0), 3.0)

	func _draw_light_cone_showcase(p: Vector2, text: String, col: Color, time: float) -> void:
		# Пьедестал
		draw_circle(p, 25.0, Color(0.10, 0.15, 0.25))
		draw_arc(p, 25.0, 0, TAU, 24, col, 2.0)
		# Парящая карточка светового конуса
		var bob := sin(time * 3.0) * 5.0
		var card_r := Rect2(p.x - 14, p.y - 32 + bob, 28, 40)
		draw_rect(card_r, Color(0.15, 0.25, 0.45, 0.95), true)
		draw_rect(card_r, col, false, 1.5)
		draw_circle(p + Vector2(0, -12 + bob), 5.0, col)

	func _draw_relic_forge(p: Vector2, time: float) -> void:
		var r := Rect2(p - Vector2(40, 20), Vector2(80, 40))
		draw_rect(r, Color(0.20, 0.22, 0.28), true)
		draw_rect(r, Color(0.85, 0.55, 1.0), false, 2.0)
		# Плазменное свечение
		var p_glow := (sin(time * 5.0) + 1.0) * 0.5
		draw_circle(p, 8.0 + p_glow * 3.0, Color(0.85, 0.55, 1.0, 0.8))

	# ---------------------------------------------------------
	# ЭТАЖ 2: КИБЕРНЕТИЧЕСКИЕ СТРУКТУРЫ
	# ---------------------------------------------------------
	func _draw_cyber_backdrop() -> void:
		draw_rect(Rect2(-500, -500, 3200, 2600), Color(0.04, 0.06, 0.10), true)

	func _draw_cyber_hex_floor(rect: Rect2, time: float) -> void:
		draw_rect(rect, Color(0.07, 0.10, 0.15), true)
		# Неоновые линии дорожек
		var x := rect.position.x
		while x < rect.end.x:
			draw_line(Vector2(x, rect.position.y), Vector2(x, rect.end.y), Color(0.2, 0.6, 0.85, 0.08), 1.0)
			x += 60.0
		var y := rect.position.y
		while y < rect.end.y:
			draw_line(Vector2(rect.position.x, y), Vector2(rect.end.x, y), Color(0.2, 0.6, 0.85, 0.08), 1.0)
			y += 60.0

	func _draw_server_room_floor(rect: Rect2) -> void:
		draw_rect(rect, Color(0.05, 0.08, 0.12), true)

	func _draw_archive_floor(rect: Rect2, time: float) -> void:
		draw_rect(rect, Color(0.06, 0.09, 0.16), true)
		# Светящиеся силовые линии
		draw_line(Vector2(rect.position.x, 660), Vector2(rect.end.x, 660), Color(0.3, 0.7, 0.95, 0.3), 3.0)

	func _draw_cyber_conduit_path(rect: Rect2) -> void:
		draw_rect(rect, Color(0.10, 0.15, 0.22), true)

	func _draw_hazard_border(rect: Rect2) -> void:
		draw_rect(rect, Color(0.09, 0.13, 0.20), true)
		draw_rect(rect, Color(0.95, 0.80, 0.15, 0.8), false, 3.0)

	func _draw_northern_monitor_wall(p: Vector2, time: float) -> void:
		# 5 Мониторов
		for i in range(5):
			var m_r := Rect2(p.x + i * 130, p.y, 115, 70)
			draw_rect(m_r, Color(0.05, 0.08, 0.14), true)
			draw_rect(m_r, Color(0.25, 0.85, 1.0, 0.8), false, 2.0)
			if i == 0:
				# Радар со сканером
				var c := m_r.get_center()
				draw_circle(c, 24.0, Color(0.1, 0.3, 0.4, 0.4))
				draw_arc(c, 24.0, 0, TAU, 16, Color(0.25, 0.85, 1.0, 0.6), 1.0)
				var a := time * 3.0
				draw_line(c, c + Vector2(cos(a), sin(a)) * 24.0, Color(0.3, 1.0, 0.5), 1.5)
			elif i == 1:
				# 3D Планета
				var c := m_r.get_center()
				draw_circle(c, 20.0, Color(0.15, 0.4, 0.7))
				draw_arc(c, 20.0, 0, TAU, 16, Color(0.5, 0.85, 1.0), 1.5)
			elif i == 2:
				# Данные матрицы
				draw_string(ThemeDB.fallback_font, m_r.position + Vector2(10, 25), "01001101", HORIZONTAL_ALIGNMENT_LEFT, 90, 9, Color(0.3, 0.9, 0.5))
				draw_string(ThemeDB.fallback_font, m_r.position + Vector2(10, 45), "SYS: ACTIVE", HORIZONTAL_ALIGNMENT_LEFT, 90, 9, Color(0.4, 0.8, 1.0))
			elif i == 3:
				# Внимание
				var blink := (sin(time * 4.0) + 1.0) * 0.5
				draw_string(ThemeDB.fallback_font, m_r.position + Vector2(10, 38), "SECTOR 60", HORIZONTAL_ALIGNMENT_LEFT, 90, 10, Color(1, 0.3, 0.3, 0.5 + 0.5 * blink))
			elif i == 4:
				# Полосы энергии
				draw_rect(Rect2(m_r.position + Vector2(15, 20), Vector2(85, 8)), Color(0.2, 0.8, 0.4), true)
				draw_rect(Rect2(m_r.position + Vector2(15, 36), Vector2(65, 8)), Color(0.25, 0.75, 1.0), true)

	func _draw_tactical_holo_table(c: Vector2, r: float, time: float) -> void:
		# Стол
		draw_circle(c, r, Color(0.08, 0.12, 0.20))
		draw_arc(c, r, 0, TAU, 48, Color(0.25, 0.85, 1.0), 3.0)
		# 4 Концентрических кольца
		for i in range(4):
			var r_i := 25.0 + float(i) * 22.0
			var spd := (1.0 if i % 2 == 0 else -1.3) * time
			draw_arc(c, r_i, spd, spd + PI * 1.4, 24, Color(0.3, 0.85, 1.0, 0.75), 1.5)
			# Орбитальная планета
			var p_pos := c + Vector2(cos(spd), sin(spd)) * r_i
			draw_circle(p_pos, 4.0, Color(1.0, 0.9, 0.3))
		# Ядро голограммы
		draw_circle(c, 16.0, Color(0.4, 0.9, 1.0, 0.9))

	func _draw_operator_console(p: Vector2, angle: float) -> void:
		var r := Rect2(p - Vector2(35, 20), Vector2(70, 40))
		draw_rect(r, Color(0.12, 0.16, 0.24), true)
		draw_rect(r, Color(0.3, 0.7, 0.9), false, 1.5)
		draw_rect(Rect2(p - Vector2(25, 12), Vector2(50, 10)), Color(0.2, 0.8, 1.0, 0.6), true)

	func _draw_server_rack_cabinet(p: Vector2, time: float) -> void:
		var r := Rect2(p - Vector2(40, 22), Vector2(80, 45))
		draw_rect(r, Color(0.10, 0.12, 0.16), true)
		draw_rect(r, Color(0.25, 0.35, 0.45), false, 2.0)
		# Светодиоды
		for i in range(4):
			var blink := sin(time * 5.0 + float(i) * 2.0) > 0.0
			var led_col := Color(0.2, 0.9, 0.4) if blink else Color(0.1, 0.3, 0.15)
			draw_circle(p + Vector2(-25 + i * 16, 0), 3.0, led_col)

	func _draw_satellite_dish_terminal(p: Vector2, time: float) -> void:
		draw_circle(p, 25.0, Color(0.12, 0.16, 0.24))
		draw_arc(p, 25.0, 0, TAU, 24, Color(0.3, 0.85, 1.0), 2.0)
		draw_string(ThemeDB.fallback_font, p + Vector2(-10, 6), "📡", HORIZONTAL_ALIGNMENT_CENTER, 20, 18)

	func _draw_data_stack_pod(p: Vector2, time: float) -> void:
		var r := Rect2(p - Vector2(50, 22), Vector2(100, 45))
		draw_rect(r, Color(0.08, 0.14, 0.22), true)
		draw_rect(r, Color(0.35, 0.70, 0.98), false, 2.0)
		# Светящиеся дата-кубы
		for i in range(3):
			var cube_col := Color(0.3, 0.85, 1.0, 0.7)
			draw_rect(Rect2(p.x - 35 + i * 26, p.y - 10, 18, 20), cube_col, true)

	func _draw_archive_central_dais(p: Vector2, time: float) -> void:
		draw_circle(p, 36.0, Color(0.12, 0.18, 0.28))
		draw_arc(p, 36.0, 0, TAU, 32, Color(0.99, 0.88, 0.28), 2.5)
		draw_string(ThemeDB.fallback_font, p + Vector2(-12, 8), "📚", HORIZONTAL_ALIGNMENT_CENTER, 24, 22)

	# ---------------------------------------------------------
	# ЭТАЖ 3: СТРУКТУРЫ СОВЕТА И СМОТРОВОЙ ТЕРРАСЫ
	# ---------------------------------------------------------
	func _draw_deep_space_panorama(time: float) -> void:
		# Космический градиент
		draw_rect(Rect2(-500, -500, 3200, 2600), Color(0.04, 0.03, 0.08), true)
		# Туманности
		draw_circle(Vector2(1600, 600), 400.0, Color(0.45, 0.15, 0.65, 0.15))
		draw_circle(Vector2(1400, 900), 300.0, Color(0.15, 0.35, 0.75, 0.18))
		# Звезды
		var star_seeds := [
			Vector2(1200, 300), Vector2(1500, 250), Vector2(1800, 350),
			Vector2(1300, 650), Vector2(1750, 600), Vector2(1950, 450),
			Vector2(1250, 950), Vector2(1550, 1100), Vector2(1850, 1050)
		]
		for s in star_seeds:
			var twinkle := (sin(time * 2.0 + s.x * 0.1) + 1.0) * 0.5
			draw_circle(s, 2.0 + twinkle * 2.5, Color(1, 1, 1, 0.4 + 0.6 * twinkle))

	func _draw_council_velvet_floor(rect: Rect2, time: float) -> void:
		draw_rect(rect, Color(0.18, 0.10, 0.26), true)
		# Золотые созвездия на ковре
		var stars := [
			Vector2(300, 500), Vector2(380, 460), Vector2(460, 520),
			Vector2(350, 900), Vector2(420, 980), Vector2(500, 920)
		]
		for i in range(stars.size() - 1):
			draw_line(stars[i], stars[i + 1], Color(0.99, 0.88, 0.28, 0.3), 1.5)
			draw_circle(stars[i], 4.0, Color(0.99, 0.88, 0.28, 0.8))

	func _draw_transparent_glass_terrace(rect: Rect2, time: float) -> void:
		# Стекло с отражением звезд
		draw_rect(rect, Color(0.08, 0.12, 0.25, 0.45), true)
		# Рамы остекления пола
		var x := rect.position.x
		while x < rect.end.x:
			draw_line(Vector2(x, rect.position.y), Vector2(x, rect.end.y), Color(0.5, 0.8, 1.0, 0.25), 1.5)
			x += 120.0
		var y := rect.position.y
		while y < rect.end.y:
			draw_line(Vector2(rect.position.x, y), Vector2(rect.end.x, y), Color(0.5, 0.8, 1.0, 0.25), 1.5)
			y += 120.0

	func _draw_council_horseshoe_table(c: Vector2) -> void:
		# Стол в форме подковы
		draw_arc(c, 110.0, PI * 0.15, PI * 0.85, 32, Color(0.30, 0.16, 0.22), 36.0)
		draw_arc(c, 110.0, PI * 0.15, PI * 0.85, 32, Color(0.99, 0.88, 0.28), 3.0)
		# 7 Тронов
		for i in range(7):
			var a := PI * 0.2 + float(i) * (PI * 0.6 / 6.0)
			var pos := c + Vector2(cos(a), sin(a)) * 140.0
			draw_circle(pos, 15.0, Color(0.99, 0.88, 0.28))
			draw_circle(pos, 11.0, Color(0.40, 0.15, 0.35))

	func _draw_council_podium(p: Vector2, time: float) -> void:
		draw_rect(Rect2(p - Vector2(45, 20), Vector2(90, 40)), Color(0.35, 0.20, 0.12), true)
		draw_rect(Rect2(p - Vector2(45, 20), Vector2(90, 40)), Color(0.99, 0.88, 0.28), false, 2.0)
		# Золотой Кодекс
		draw_string(ThemeDB.fallback_font, p + Vector2(-12, 6), "📜", HORIZONTAL_ALIGNMENT_CENTER, 24, 18)

	func _draw_cozy_fireplace(p: Vector2, time: float) -> void:
		var r := Rect2(p - Vector2(60, 20), Vector2(120, 40))
		draw_rect(r, Color(0.22, 0.20, 0.20), true)
		draw_rect(r, Color(0.6, 0.3, 0.15), false, 2.5)
		# Пламя
		var f_pulse := (sin(time * 8.0) + 1.0) * 0.5
		draw_circle(p, 14.0 + f_pulse * 4.0, Color(1.0, 0.5, 0.1, 0.5))
		draw_circle(p, 8.0, Color(1.0, 0.8, 0.2))

	func _draw_commander_desk(p: Vector2) -> void:
		var r := Rect2(p - Vector2(70, 22), Vector2(140, 45))
		draw_rect(r, Color(0.32, 0.16, 0.10), true)
		draw_rect(r, Color(0.99, 0.88, 0.28), false, 2.0)
		# Зеленая лампа
		draw_circle(p + Vector2(-45, -5), 6.0, Color(0.2, 0.8, 0.3))

	func _draw_brass_telescope(p: Vector2) -> void:
		# Штатив
		draw_circle(p, 36.0, Color(0.25, 0.20, 0.10))
		draw_arc(p, 36.0, 0, TAU, 32, Color(0.99, 0.85, 0.30), 3.0)
		# Труба телескопа
		draw_line(p - Vector2(20, -20), p + Vector2(35, -35), Color(0.95, 0.80, 0.25), 8.0)
		draw_circle(p + Vector2(35, -35), 8.0, Color(0.4, 0.85, 1.0))
		draw_string(ThemeDB.fallback_font, p + Vector2(-12, 8), "🔭", HORIZONTAL_ALIGNMENT_CENTER, 24, 22)

	func _draw_terrace_golden_balustrade(r: Rect2) -> void:
		# Перила
		draw_line(Vector2(r.position.x, r.end.y), Vector2(r.end.x, r.end.y), Color(0.99, 0.88, 0.28), 4.0)
		draw_line(Vector2(r.end.x, r.position.y), Vector2(r.end.x, r.end.y), Color(0.99, 0.88, 0.28), 4.0)

	func _draw_celestial_flower_bench(p: Vector2) -> void:
		draw_rect(Rect2(p - Vector2(35, 15), Vector2(70, 30)), Color(0.2, 0.15, 0.3), true)
		draw_rect(Rect2(p - Vector2(35, 15), Vector2(70, 30)), Color(0.75, 0.55, 0.98), false, 1.5)
		draw_circle(p, 8.0, Color(0.4, 0.9, 0.6))

	func _draw_lift_doors(p: Vector2, label: String, col: Color) -> void:
		var r := Rect2(p - Vector2(60, 20), Vector2(120, 40))
		draw_rect(r, Color(0.15, 0.18, 0.25), true)
		draw_rect(r, Color(0.25, 0.30, 0.45), false, 2.0)
		draw_rect(r, col, false, 2.0)
		draw_string(ThemeDB.fallback_font, p + Vector2(-55, 4), label, HORIZONTAL_ALIGNMENT_CENTER, 110, 8, Color(1, 1, 0.8))

	func _draw_thick_wall(rect: Rect2, accent: Color) -> void:
		draw_rect(rect, Color(0.04, 0.06, 0.10), false, 12.0)
		var ac := accent
		ac.a = 0.8
		draw_rect(rect, ac, false, 2.0)

# -------------------------------------------------------------
# МИНИ-КАРТА (Custom Minimap Renderer)
# -------------------------------------------------------------
class CustomMinimapRenderer extends Control:
	var hq: EmpyreanHQ2D

	func _init(p_hq: EmpyreanHQ2D) -> void:
		hq = p_hq

	func _draw() -> void:
		var map_size := size
		draw_rect(Rect2(Vector2.ZERO, map_size), Color(0.06, 0.08, 0.13, 0.92), true)
		draw_rect(Rect2(Vector2.ZERO, map_size), Color(0.99, 0.88, 0.28, 0.7), false, 1.5)

		draw_string(ThemeDB.fallback_font, Vector2(10, 18), "РАДАР ЭТАЖА %d" % hq.current_floor, HORIZONTAL_ALIGNMENT_LEFT, 150, 10, Color(1, 0.9, 0.5))

		var scale_factor := Vector2(map_size.x / 2200.0, (map_size.y - 24.0) / 1400.0)
		var offset := Vector2(0, 20)

		# Индивидуальная планировка этажей на радаре
		var rooms: Array[Rect2] = []
		if hq.current_floor == 1:
			rooms = [
				Rect2(400, 280, 800, 920),
				Rect2(80, 420, 320, 680),
				Rect2(1200, 180, 820, 540),
				Rect2(1200, 740, 820, 560),
				Rect2(650, 60, 300, 220)
			]
		elif hq.current_floor == 2:
			rooms = [
				Rect2(420, 280, 880, 920),
				Rect2(80, 380, 340, 820),
				Rect2(1300, 220, 800, 980),
				Rect2(650, 60, 300, 220)
			]
		elif hq.current_floor == 3:
			rooms = [
				Rect2(120, 340, 840, 880),
				Rect2(1060, 220, 960, 1020),
				Rect2(720, 80, 580, 260),
				Rect2(250, 80, 300, 220)
			]

		for r in rooms:
			var m_r := Rect2(r.position * scale_factor + offset, r.size * scale_factor)
			draw_rect(m_r, Color(0.18, 0.25, 0.40, 0.55), true)
			draw_rect(m_r, Color(0.40, 0.70, 0.95, 0.7), false, 1.0)

		# Метки объектов
		if hq.props_container:
			for item in hq.props_container.get_children():
				if item is Node2D:
					var pt: Vector2 = (item as Node2D).position * scale_factor + offset
					draw_circle(pt, 2.5, Color(1.0, 0.85, 0.2, 0.9))

		# Игрок
		if hq.player:
			var player_pt: Vector2 = hq.player.position * scale_factor + offset
			var pulse := (sin(Time.get_ticks_msec() * 0.008) + 1.0) * 0.5
			draw_circle(player_pt, 4.5 + pulse * 2.0, Color(0.2, 0.9, 1.0, 0.4))
			draw_circle(player_pt, 3.0, Color(0.2, 0.9, 1.0, 1.0))
