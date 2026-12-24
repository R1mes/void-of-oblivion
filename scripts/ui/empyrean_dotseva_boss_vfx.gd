extends Control
class_name EmpyreanDotsevaBossVFX

## Модульный визуал и предупреждающее окно для босса «Дух Эмпирейцев • Доцева».
## 1) Модальное окно предупреждения при первом призыве Отражения (игрок закрывает кнопкой).
## 2) Атмосферное Эмпирейское сияние в Фазе 1 и Фазе 2 + вспышка перехода фаз.

var _time: float = 0.0
var _phase: int = 0
var _shattered: bool = false
var _flash_alpha: float = 0.0
var _warning_panel: Control = null

func _ready() -> void:
	name = "EmpyreanDotsevaBossVFX"
	top_level = true
	z_index = 4
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	visible = false

func sync_boss_state(boss: CombatUnit) -> void:
	if boss == null or not boss.is_alive():
		visible = false
		_phase = 0
		return
	var new_phase: int = int(boss.get_meta("phase", 1))
	if _phase == 1 and new_phase == 2:
		_flash_alpha = 0.85
	_phase = new_phase
	_shattered = int(boss.get_meta("empyrean_shattered_light_turns", 0)) > 0
	visible = true

func show_phase1_warning(reflection_name: String) -> void:
	if _warning_panel != null and is_instance_valid(_warning_panel):
		return
	var dim := ColorRect.new()
	dim.name = "EmpyreanWarningModal"
	dim.top_level = true
	dim.z_index = 120
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dim.color = Color(0.03, 0.02, 0.05, 0.78)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(dim)
	_warning_panel = dim

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dim.add_child(center)

	var card := PanelContainer.new()
	card.custom_minimum_size = Vector2(680, 310)
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.09, 0.08, 0.14, 0.98)
	style.border_color = Color(0.98, 0.78, 0.30, 0.95)
	style.set_border_width_all(3)
	style.set_corner_radius_all(12)
	style.set_content_margin_all(22)
	card.add_theme_stylebox_override("panel", style)
	center.add_child(card)

	var hb := HBoxContainer.new()
	hb.add_theme_constant_override("separation", 18)
	card.add_child(hb)

	# Сплеш-арт Босса Доцевой слева для наглядной визуальной подсказки
	var boss_tex: Texture2D = CharacterRegistry.get_character_splash("empyrean_spirit_dotseva")
	if boss_tex != null:
		var portrait_frame := PanelContainer.new()
		portrait_frame.custom_minimum_size = Vector2(185, 250)
		var p_style := StyleBoxFlat.new()
		p_style.bg_color = Color(0.05, 0.04, 0.08, 1.0)
		p_style.border_color = Color(0.98, 0.78, 0.30, 0.85)
		p_style.set_border_width_all(2)
		p_style.set_corner_radius_all(8)
		portrait_frame.add_theme_stylebox_override("panel", p_style)
		var tex_rect := TextureRect.new()
		tex_rect.texture = boss_tex
		tex_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tex_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		tex_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		portrait_frame.add_child(tex_rect)
		hb.add_child(portrait_frame)

	var vb := VBoxContainer.new()
	vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vb.add_theme_constant_override("separation", 14)
	hb.add_child(vb)

	var title := Label.new()
	title.text = "☀ ПРЕДУПРЕЖДЕНИЕ — ДУХ ЭМПИРЕЙЦЕВ • ДОЦЕВА"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 18)
	title.add_theme_color_override("font_color", Color(1.0, 0.84, 0.35))
	vb.add_child(title)

	var body := RichTextLabel.new()
	body.bbcode_enabled = true
	body.fit_content = true
	body.scroll_active = false
	body.custom_minimum_size = Vector2(420, 145)
	body.text = (
		"В 1-й фазе Доцева призывает [color=#fbbf24]%s[/color] и поддерживает ваш отряд усилениями.\n\n" +
		"• [color=#f87171][b]НЕ УБИВАЙТЕ ДОЦЕВУ В 1-Й ФАЗЕ![/b][/color] Если её ХП упадёт до 0, бой [color=#f87171]моментально завершится поражением[/color].\n" +
		"• Уязвимости Доцевой полностью [color=#93c5fd]заблокированы[/color], пока живо Отражение.\n" +
		"• [color=#4ade80]Победите Отражение[/color], чтобы разблокировать уязвимости Доцевой и перейти во 2-ю фазу!"
	) % reflection_name
	vb.add_child(body)

	var btn := Button.new()
	btn.text = "Понятно — атаковать Отражение"
	btn.custom_minimum_size = Vector2(280, 40)
	btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	btn.pressed.connect(func():
		if is_instance_valid(dim):
			dim.queue_free()
		_warning_panel = null
	)
	vb.add_child(btn)

func _process(delta: float) -> void:
	if not visible and _flash_alpha <= 0.0:
		return
	var vp_size := get_viewport_rect().size
	if size != vp_size:
		size = vp_size
	position = Vector2.ZERO
	_time += delta
	if _flash_alpha > 0.0:
		_flash_alpha = maxf(0.0, _flash_alpha - delta * 1.4)
	queue_redraw()

func _draw() -> void:
	var sz: Vector2 = size
	if sz.x <= 10.0 or sz.y <= 10.0:
		return
	var pulse: float = 0.5 + 0.5 * sin(_time * 2.0)

	# Золотисто-эмпирейское свечение по верхнему краю (Фаза 1 — мягкий свет, Фаза 2 — насыщенное затмение)
	var base_col: Color
	if _phase == 1:
		base_col = Color(0.95, 0.82, 0.42, 0.10 + 0.04 * pulse)
	elif _shattered:
		base_col = Color(1.0, 0.45, 0.16, 0.16 + 0.06 * pulse)
	else:
		base_col = Color(0.98, 0.72, 0.20, 0.14 + 0.05 * pulse)

	for i in range(4):
		var frac: float = float(i + 1) / 4.0
		var h: float = lerpf(10.0, 48.0, frac)
		var col := Color(base_col.r, base_col.g, base_col.b, base_col.a * (1.0 - frac * 0.75))
		draw_rect(Rect2(0.0, 0.0, sz.x, h), col)

	# Вспышка перехода во 2-ю фазу
	if _flash_alpha > 0.01:
		draw_rect(Rect2(0.0, 0.0, sz.x, sz.y), Color(1.0, 0.90, 0.55, _flash_alpha * 0.45))
