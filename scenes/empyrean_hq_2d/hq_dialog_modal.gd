class_name HQDialogModal
extends Control

signal action_selected(action_id: String, extra_data: Dictionary)
signal modal_closed()

var panel: PanelContainer
var portrait_texture_rect: TextureRect
var title_label: Label
var subtitle_label: Label
var body_label: RichTextLabel
var buttons_container: HBoxContainer
var extra_vbox: VBoxContainer

var current_dialog_id: String = ""

func _init() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	visible = false

func _ready() -> void:
	_build_ui()

func _build_ui() -> void:
	# Полупрозрачный затемняющий оверлей
	var bg := ColorRect.new()
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg.color = Color(0.04, 0.06, 0.10, 0.65)
	add_child(bg)
	bg.gui_input.connect(func(event: InputEvent):
		if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
			close()
	)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)

	panel = PanelContainer.new()
	panel.custom_minimum_size = Vector2(720, 420)
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.07, 0.09, 0.15, 0.96)
	sb.border_color = Color(0.99, 0.88, 0.28, 0.85) # Solar Gold
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(16)
	sb.set_content_margin_all(24)
	sb.shadow_color = Color(0.99, 0.88, 0.28, 0.20)
	sb.shadow_size = 14
	panel.add_theme_stylebox_override("panel", sb)
	center.add_child(panel)

	var main_vbox := VBoxContainer.new()
	main_vbox.add_theme_constant_override("separation", 14)
	panel.add_child(main_vbox)

	# Шапка модалки
	var header_hbox := HBoxContainer.new()
	header_hbox.add_theme_constant_override("separation", 16)
	main_vbox.add_child(header_hbox)

	portrait_texture_rect = TextureRect.new()
	portrait_texture_rect.custom_minimum_size = Vector2(74, 74)
	portrait_texture_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	portrait_texture_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	# Стилизация рамки портрета
	var port_panel := PanelContainer.new()
	var port_sb := StyleBoxFlat.new()
	port_sb.bg_color = Color(0.12, 0.16, 0.24)
	port_sb.border_color = Color(0.99, 0.88, 0.28, 0.8)
	port_sb.set_border_width_all(2)
	port_sb.set_corner_radius_all(10)
	port_panel.add_theme_stylebox_override("panel", port_sb)
	port_panel.add_child(portrait_texture_rect)
	header_hbox.add_child(port_panel)

	var title_vbox := VBoxContainer.new()
	title_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title_vbox.add_theme_constant_override("separation", 4)
	header_hbox.add_child(title_vbox)

	title_label = Label.new()
	title_label.text = "Объект взаимодействия"
	title_label.add_theme_font_size_override("font_size", 20)
	title_label.add_theme_color_override("font_color", Color(1.0, 0.92, 0.5))
	title_vbox.add_child(title_label)

	subtitle_label = Label.new()
	subtitle_label.text = "Штаб Эмпирейцев"
	subtitle_label.add_theme_font_size_override("font_size", 12)
	subtitle_label.add_theme_color_override("font_color", Color(0.65, 0.75, 0.9))
	title_vbox.add_child(subtitle_label)

	var btn_close := Button.new()
	btn_close.text = "✕"
	btn_close.custom_minimum_size = Vector2(36, 36)
	btn_close.pressed.connect(close)
	header_hbox.add_child(btn_close)

	var div := HSeparator.new()
	var div_sb := StyleBoxLine.new()
	div_sb.color = Color(0.3, 0.4, 0.6, 0.4)
	div_sb.thickness = 1
	div.add_theme_stylebox_override("separator", div_sb)
	main_vbox.add_child(div)

	# Тело сообщения
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(670, 190)
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	main_vbox.add_child(scroll)

	var scroll_vbox := VBoxContainer.new()
	scroll_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll_vbox.add_theme_constant_override("separation", 10)
	scroll.add_child(scroll_vbox)

	body_label = RichTextLabel.new()
	body_label.bbcode_enabled = true
	body_label.fit_content = true
	body_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	body_label.add_theme_font_size_override("normal_font_size", 14)
	body_label.add_theme_color_override("default_color", Color(0.9, 0.93, 1.0))
	scroll_vbox.add_child(body_label)

	extra_vbox = VBoxContainer.new()
	extra_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	extra_vbox.add_theme_constant_override("separation", 8)
	scroll_vbox.add_child(extra_vbox)

	# Нижняя панель действий
	buttons_container = HBoxContainer.new()
	buttons_container.alignment = BoxContainer.ALIGNMENT_END
	buttons_container.add_theme_constant_override("separation", 12)
	main_vbox.add_child(buttons_container)

func show_dialog(title_text: String, sub_text: String, body_bbcode: String, portrait_path: String, buttons: Array[Dictionary], dialog_id: String = "") -> void:
	current_dialog_id = dialog_id
	title_label.text = title_text
	subtitle_label.text = sub_text
	body_label.text = body_bbcode
	
	# Очистка дополнительных элементов
	for child in extra_vbox.get_children():
		child.queue_free()

	# Установка портрета
	if portrait_path != "" and ResourceLoader.exists(portrait_path):
		var tex := load(portrait_path) as Texture2D
		portrait_texture_rect.texture = tex
		portrait_texture_rect.visible = true
	else:
		portrait_texture_rect.texture = null
		portrait_texture_rect.visible = false

	# Создание кнопок действий
	for btn in buttons_container.get_children():
		btn.queue_free()

	for btn_info in buttons:
		var btn := Button.new()
		btn.text = btn_info.get("text", "Ок")
		var min_w: float = btn_info.get("min_width", 130.0)
		btn.custom_minimum_size = Vector2(min_w, 40.0)
		
		var action_id: String = btn_info.get("action_id", "close")
		var is_primary: bool = btn_info.get("is_primary", false)
		var is_danger: bool = btn_info.get("is_danger", false)
		
		var sb_btn := StyleBoxFlat.new()
		if is_primary:
			sb_btn.bg_color = Color(0.18, 0.32, 0.52, 0.95)
			sb_btn.border_color = Color(0.99, 0.88, 0.28, 0.9)
		elif is_danger:
			sb_btn.bg_color = Color(0.42, 0.15, 0.18, 0.95)
			sb_btn.border_color = Color(0.95, 0.4, 0.4, 0.9)
		else:
			sb_btn.bg_color = Color(0.10, 0.14, 0.22, 0.90)
			sb_btn.border_color = Color(0.35, 0.45, 0.65, 0.7)
		sb_btn.set_border_width_all(1)
		sb_btn.set_corner_radius_all(8)
		btn.add_theme_stylebox_override("normal", sb_btn)
		
		btn.pressed.connect(func():
			if action_id == "close":
				close()
			else:
				action_selected.emit(action_id, btn_info)
		)
		buttons_container.add_child(btn)

	visible = true

func close() -> void:
	visible = false
	modal_closed.emit()

func _input(event: InputEvent) -> void:
	if visible and event is InputEventKey and event.pressed and not event.echo:
		if event.physical_keycode == KEY_ESCAPE:
			close()
			get_viewport().set_input_as_handled()
