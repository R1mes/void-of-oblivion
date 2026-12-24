class_name BeelzebubDevourerVFX
extends Control

## Визуальный и UI-модуль недельного босса «Вельзевул • Пожиратель Света»:
## - 3-фазная атмосфера затмения (поглощаемые частицы света, корона затмения, рамка карточки босса)
## - Шкала «Насыщения» (Фаза 2 и 3) с плавной анимацией, пульсацией опасности и всплывающими дельтами
## - Полноэкранная анимация закрывания пасти с зубами при падении Насыщения до 0%
## - Интерактивное окно выбора жертвы (666 666 огненного урона) с подсветкой Духов Памяти
## - Сияющий эффект активации помощи «Молитва Девы луны»

var _phase: int = 1
var _eclipse_stacks: int = 0
var _time: float = 0.0
var _burst_timer: float = 0.0
var _burst_color: Color = Color(0.95, 0.25, 0.45, 1.0)
var _motes: Array[Dictionary] = []
var _card_overlay: Control = null

# Шкала Насыщения
var _satiety_panel: PanelContainer = null
var _satiety_bar: ProgressBar = null
var _satiety_value_lbl: Label = null
var _satiety_sub_lbl: Label = null
var _satiety_display_val: float = 100.0
var _satiety_target_val: float = 100.0
var _satiety_active: bool = false

# Анимация закрывания пасти
var _jaws_overlay: Control = null
var _jaws_progress: float = 0.0
var _jaws_playing: bool = false

# Модалка жертвоприношения
var _sacrifice_overlay: Control = null

# Затемнение перехода фаз 1 -> 2 (3с пауза + 4с проявление)
var _blackout_rect: ColorRect = null
var _blackout_revealing: bool = false
var _blackout_reveal_elapsed: float = 0.0
var _blackout_reveal_duration: float = 4.0

# Вспышка и золотые блёстки Молитвы Девы луны
var _prayer_flash_alpha: float = 0.0
var _prayer_sparkles: Array[Dictionary] = []

# Постоянный розово-золотой туман с блёстками по периметру экрана (после 29с)
var _rose_gold_mist_active: bool = false
var _mist_puffs: Array[Dictionary] = []
var _mist_sparkles: Array[Dictionary] = []
var _gold_edge_vignette: TextureRect = null

func _ready() -> void:
	name = "BeelzebubDevourerVFX"
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	z_index = 40
	_init_light_motes()

func _init_light_motes() -> void:
	_motes.clear()
	for _i in range(28):
		_motes.append({
			"angle": randf_range(0.0, TAU),
			"dist": randf_range(0.18, 0.56),
			"speed": randf_range(0.05, 0.14),
			"size": randf_range(2.0, 5.2),
			"gold": randf() < 0.55,
		})

func sync_from_boss(boss: CombatUnit, boss_panel: Control = null, satiety_active: bool = false, satiety_val: float = 100.0) -> void:
	if boss == null or not boss.is_alive():
		if not _jaws_playing and not _rose_gold_mist_active and _prayer_flash_alpha <= 0.01:
			visible = false
		if _card_overlay != null and is_instance_valid(_card_overlay):
			_card_overlay.visible = false
		if _satiety_panel != null and is_instance_valid(_satiety_panel) and not _jaws_playing:
			_satiety_panel.visible = false
		return

	visible = true
	_phase = int(boss.get_meta("phase", 1))
	_eclipse_stacks = int(boss.get_meta("beel_eclipse_stacks", 0))
	_satiety_active = satiety_active
	_satiety_target_val = clampf(satiety_val, 0.0, 100.0)

	# Рамка затмения на карточке босса
	if boss_panel != null and is_instance_valid(boss_panel):
		if _card_overlay == null or not is_instance_valid(_card_overlay) or _card_overlay.get_parent() != boss_panel:
			if _card_overlay != null and is_instance_valid(_card_overlay):
				_card_overlay.queue_free()
			_card_overlay = _BossCardEclipseFrame.new()
			boss_panel.add_child(_card_overlay)
		_card_overlay.visible = true
		_card_overlay.set_meta("phase", _phase)
		_card_overlay.set_meta("eclipse_stacks", _eclipse_stacks)

	# Шкала Насыщения (Фаза 2 и 3)
	if _satiety_active:
		_ensure_satiety_hud()
		if _satiety_panel != null and is_instance_valid(_satiety_panel):
			_satiety_panel.visible = true
	elif _satiety_panel != null and is_instance_valid(_satiety_panel):
		_satiety_panel.visible = false

	# События вспышек босса
	if boss.has_meta("beel_vfx_event"):
		var ev := String(boss.get_meta("beel_vfx_event", ""))
		boss.remove_meta("beel_vfx_event")
		match ev:
			"phase2":
				play_phase_transition(2)
			"phase3":
				play_phase_transition(3)
			"bounce":
				_trigger_burst(Color(0.75, 0.35, 1.0), 0.65)
				_show_banner("☄️ ЛИВЕНЬ ПОЖИРАТЕЛЯ • 8 СНАРЯДОВ (ПРИОРИТЕТ: ДУХИ ПАМЯТИ)", Color(0.86, 0.55, 1.0))
			"starvation":
				_trigger_burst(Color(0.95, 0.20, 0.38), 0.55)
				_show_banner("🩸 ГОЛОДНАЯ МГЛА • СТАТУС «ГОЛОДАНИЕ»", Color(1.0, 0.38, 0.50))
			"sacrifice":
				_trigger_burst(Color(1.0, 0.14, 0.14), 0.70)
				_show_banner("👁🔥 БЕЗУМИЕ ПОЖИРАТЕЛЯ • ТРЕБУЕТСЯ ЖЕРТВА", Color(1.0, 0.32, 0.22))
			"curse":
				_trigger_burst(Color(0.72, 0.15, 0.95), 0.60)
				_show_banner("🟣 ПРОКЛЯТИЕ НЕНАСЫТНОСТИ • НАВЫК E ВЫЗОВЕТ КАРУ", Color(0.90, 0.45, 1.0))
			"curse_counter":
				_trigger_burst(Color(1.0, 0.18, 0.62), 0.60)
				_show_banner("🟣💥 КАРА ЧРЕВОУГОДИЯ!", Color(1.0, 0.28, 0.68))
			"ultimate":
				_trigger_burst(Color(1.0, 0.28, 0.18), 0.95)
				_show_banner("👑🔥 СВЕРХСПОСОБНОСТЬ: ПИР ЗАТМЕНИЯ • НАСЫЩЕНИЕ -28%", Color(1.0, 0.72, 0.25))
			"eclipse_shatter":
				_trigger_burst(Color(1.0, 0.92, 0.50), 0.55)
				_show_banner("☀️ ЗАТМЕНИЕ РАСКОЛОТО!", Color(1.0, 0.92, 0.45))

func update_satiety(value: float, delta_change: float = 0.0, active: bool = true) -> void:
	_satiety_active = active
	_satiety_target_val = clampf(value, 0.0, 100.0)
	if active:
		visible = true
		_ensure_satiety_hud()
		if _satiety_panel != null and is_instance_valid(_satiety_panel):
			_satiety_panel.visible = true
			if absf(delta_change) >= 0.5:
				_spawn_satiety_delta_popup(delta_change)
	elif _satiety_panel != null and is_instance_valid(_satiety_panel):
		_satiety_panel.visible = false

func play_phase_transition(new_phase: int) -> void:
	_phase = new_phase
	if new_phase == 2:
		_trigger_burst(Color(0.95, 0.18, 0.35), 1.05)
		_show_banner("👑🌑 ФАЗА II • ГОЛОД БЕЗДНЫ — НАСЫЩЕНИЕ И «МОЛИТВА ДЕВЫ ЛУНЫ»!", Color(1.0, 0.42, 0.42))
	elif new_phase == 3:
		_trigger_burst(Color(1.0, 0.78, 0.28), 1.20)
		_show_banner("👑🔥 ФАЗА III • ПОЖИРАТЕЛЬ СВЕТА — 2× ХП И ПИР ЗАТМЕНИЯ!", Color(1.0, 0.78, 0.28))

static func create_starvation_card_overlay() -> Control:
	return _StarvationVeinOverlay.new()

func start_phase2_blackout() -> void:
	visible = true
	_blackout_revealing = false
	_blackout_reveal_elapsed = 0.0
	if _blackout_rect == null or not is_instance_valid(_blackout_rect):
		_blackout_rect = ColorRect.new()
		_blackout_rect.name = "BeelPhase2Blackout"
		_blackout_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		_blackout_rect.color = Color(0.0, 0.0, 0.0, 1.0)
		_blackout_rect.z_as_relative = false
		_blackout_rect.z_index = 390
		add_child(_blackout_rect)
	_blackout_rect.visible = true
	_blackout_rect.mouse_filter = Control.MOUSE_FILTER_STOP
	_blackout_rect.modulate.a = 1.0

func reveal_phase2_blackout(duration: float = 4.0) -> void:
	if _blackout_rect == null or not is_instance_valid(_blackout_rect):
		return
	_blackout_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_blackout_revealing = true
	_blackout_reveal_elapsed = 0.0
	_blackout_reveal_duration = maxf(0.1, duration)

func play_button_charge_aura(target_btn: Control) -> void:
	if target_btn == null or not is_instance_valid(target_btn):
		return
	visible = true
	var aura := _ButtonChargeAura.new()
	aura.z_as_relative = false
	aura.z_index = 260
	add_child(aura)
	var rect: Rect2 = target_btn.get_global_rect()
	var center_pos: Vector2 = rect.position + rect.size * 0.5
	if rect.size.length() < 4.0:
		center_pos = Vector2(size.x * 0.12, size.y * 0.80)
	aura.setup(center_pos, maxf(rect.size.x, rect.size.y) * 0.55)

func play_moon_prayer_vfx(target_btn: Control = null, is_scripted: bool = false) -> void:
	visible = true
	if target_btn != null and is_instance_valid(target_btn):
		play_button_charge_aura(target_btn)
	# Вспышка бело-нежно-жёлторозовая + быстро разлетающиеся золотые блёстки
	_prayer_flash_alpha = 0.88
	_spawn_prayer_sparkles(target_btn)
	_trigger_burst(Color(1.0, 0.86, 0.78), 1.25)
	if is_scripted:
		_show_banner("🌙✨ МОЛИТВА ДЕВЫ ЛУНЫ • НАСЫЩЕНИЕ +50% • СВЕТ ЧЕЛОВЕЧЕСТВА!", Color(1.0, 0.90, 0.78))
	else:
		_show_banner("🌙✨ МОЛИТВА ДЕВЫ ЛУНЫ • НАСЫЩЕНИЕ +60% • ДУХИ ПАМЯТИ +100% ХОДА!", Color(1.0, 0.90, 0.78))

func _spawn_prayer_sparkles(target_btn: Control = null) -> void:
	_prayer_sparkles.clear()
	var origin := Vector2(size.x * 0.5, size.y * 0.5)
	if target_btn != null and is_instance_valid(target_btn):
		var r := target_btn.get_global_rect()
		if r.size.length() > 4.0:
			origin = r.position + r.size * 0.5
	for _i in range(60):
		var ang: float = randf_range(0.0, TAU)
		var spd: float = randf_range(340.0, 1080.0)
		_prayer_sparkles.append({
			"pos": origin + Vector2(randf_range(-18.0, 18.0), randf_range(-18.0, 18.0)),
			"vel": Vector2(cos(ang), sin(ang)) * spd,
			"life": randf_range(0.75, 1.45),
			"max_life": 1.45,
			"size": randf_range(3.0, 7.5),
			"warm": randf() < 0.70,
		})

func enable_rose_gold_perimeter_mist() -> void:
	visible = true
	if _rose_gold_mist_active:
		return
	_rose_gold_mist_active = true
	_ensure_olympus_gold_vignette()
	_mist_puffs.clear()
	_mist_sparkles.clear()
	for i in range(36):
		var edge: int = i % 4 # 0=top, 1=bottom, 2=left, 3=right
		_mist_puffs.append({
			"edge": edge,
			"t": randf_range(0.0, 1.0),
			"drift": randf_range(0.015, 0.042) * (1.0 if randf() < 0.5 else -1.0),
			"radius": randf_range(65.0, 130.0),
			"phase": randf_range(0.0, TAU),
			"pink": randf() < 0.55,
		})
	for i in range(44):
		var edge: int = i % 4
		_mist_sparkles.append({
			"edge": edge,
			"t": randf_range(0.0, 1.0),
			"depth": randf_range(8.0, 68.0),
			"drift": randf_range(0.018, 0.055) * (1.0 if randf() < 0.5 else -1.0),
			"phase": randf_range(0.0, TAU),
			"size": randf_range(1.8, 4.2),
		})

func play_jaws_devour_animation(on_finished: Callable = Callable()) -> void:
	visible = true
	_jaws_playing = true
	_jaws_progress = 0.0

	if _jaws_overlay != null and is_instance_valid(_jaws_overlay):
		_jaws_overlay.queue_free()

	var jaws := _ClosingJawsOverlay.new()
	jaws.z_as_relative = false
	jaws.z_index = 400
	add_child(jaws)
	_jaws_overlay = jaws

	var tw := create_tween()
	# 1. Пасть широко раскрывается по краям, затем стремительно захлопывается с зубами
	tw.tween_method(func(v: float):
		if is_instance_valid(jaws):
			jaws.set_progress(v)
	, 0.0, 0.22, 0.35).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	tw.tween_method(func(v: float):
		if is_instance_valid(jaws):
			jaws.set_progress(v)
	, 0.22, 1.0, 0.30).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_IN)
	tw.tween_callback(func():
		if is_instance_valid(jaws):
			jaws.trigger_snap_flash()
	)
	tw.tween_interval(1.25)
	tw.tween_callback(func():
		_jaws_playing = false
		if is_instance_valid(jaws):
			jaws.queue_free()
		_jaws_overlay = null
		if on_finished.is_valid():
			on_finished.call()
	)

func show_sacrifice_modal(candidates: Array[CombatUnit], on_chosen: Callable) -> void:
	if _sacrifice_overlay != null and is_instance_valid(_sacrifice_overlay):
		_sacrifice_overlay.queue_free()
	visible = true

	var overlay := ColorRect.new()
	overlay.name = "BeelzebubSacrificeOverlay"
	overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay.color = Color(0.08, 0.01, 0.03, 0.84)
	overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	overlay.z_as_relative = false
	overlay.z_index = 350
	add_child(overlay)
	_sacrifice_overlay = overlay

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay.add_child(center)

	var frame := PanelContainer.new()
	frame.custom_minimum_size = Vector2(760, 320)
	var fsb := StyleBoxFlat.new()
	fsb.bg_color = Color(0.07, 0.02, 0.05, 0.96)
	fsb.border_color = Color(0.98, 0.22, 0.28, 0.95)
	fsb.set_border_width_all(3)
	fsb.set_corner_radius_all(12)
	fsb.content_margin_left = 24
	fsb.content_margin_right = 24
	fsb.content_margin_top = 20
	fsb.content_margin_bottom = 20
	frame.add_theme_stylebox_override("panel", fsb)
	center.add_child(frame)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 14)
	frame.add_child(vbox)

	var title := Label.new()
	title.text = "👁🔥 БЕЗУМИЕ ПОЖИРАТЕЛЯ СВЕТА — ВЫБЕРИТЕ ЖЕРТВУ"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 21)
	title.add_theme_color_override("font_color", Color(1.0, 0.34, 0.32))
	vbox.add_child(title)

	var subtitle := Label.new()
	subtitle.text = "Вельзевул заставляет вас собственноручно принести союзника в жертву (666 666 огненного урона).\nСовет: вы можете выбрать Духа Памяти и призвать его снова!"
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	subtitle.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	subtitle.add_theme_font_size_override("font_size", 14)
	subtitle.add_theme_color_override("font_color", Color(0.92, 0.84, 0.86))
	vbox.add_child(subtitle)

	var grid := HFlowContainer.new()
	grid.alignment = FlowContainer.ALIGNMENT_CENTER
	grid.add_theme_constant_override("h_separation", 12)
	grid.add_theme_constant_override("v_separation", 12)
	vbox.add_child(grid)

	for u in candidates:
		if u == null or not u.is_alive():
			continue
		var is_sprite: bool = (u is Memosprite) or bool(u.get_meta("is_memosprite", false))
		var btn := Button.new()
		btn.custom_minimum_size = Vector2(165, 96)
		var tag_line: String = "🕊 ДУХ ПАМЯТИ" if is_sprite else "⚔ СОЮЗНИК"
		btn.text = "%s\n%s\nХП: %d / %d" % [tag_line, u.display_name, int(u.stats.hp), int(u.stats.max_hp)]
		var bsb := StyleBoxFlat.new()
		bsb.bg_color = Color(0.08, 0.18, 0.24, 0.95) if is_sprite else Color(0.20, 0.05, 0.08, 0.95)
		bsb.border_color = Color(0.45, 0.92, 1.0, 0.95) if is_sprite else Color(0.95, 0.35, 0.35, 0.85)
		bsb.set_border_width_all(2)
		bsb.set_corner_radius_all(8)
		btn.add_theme_stylebox_override("normal", bsb)
		var bsb_h := bsb.duplicate()
		bsb_h.bg_color = bsb.bg_color.lightened(0.18)
		btn.add_theme_stylebox_override("hover", bsb_h)
		btn.add_theme_font_size_override("font_size", 13)
		var picked_unit: CombatUnit = u
		btn.pressed.connect(func():
			if is_instance_valid(overlay):
				overlay.queue_free()
			_sacrifice_overlay = null
			if on_chosen.is_valid():
				on_chosen.call(picked_unit)
		)
		grid.add_child(btn)

func _ensure_olympus_gold_vignette() -> void:
	if _gold_edge_vignette != null and is_instance_valid(_gold_edge_vignette):
		_gold_edge_vignette.visible = true
		return
	var add_mat := CanvasItemMaterial.new()
	add_mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD

	var vignette := TextureRect.new()
	vignette.name = "BeelOlympusGoldVignette"
	vignette.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	vignette.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vignette.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	vignette.stretch_mode = TextureRect.STRETCH_SCALE
	vignette.material = add_mat
	vignette.modulate.a = 0.0

	var rad_grad := Gradient.new()
	rad_grad.colors = PackedColorArray([
		Color(1.0, 0.95, 0.65, 0.0),
		Color(1.0, 0.92, 0.60, 0.045),
		Color(0.95, 0.82, 0.35, 0.18)
	])
	rad_grad.offsets = PackedFloat32Array([0.0, 0.55, 1.0])
	var rad_tex := GradientTexture2D.new()
	rad_tex.gradient = rad_grad
	rad_tex.fill = GradientTexture2D.FILL_RADIAL
	rad_tex.fill_from = Vector2(0.5, 0.5)
	rad_tex.fill_to = Vector2(1.0, 1.0)
	vignette.texture = rad_tex
	add_child(vignette)
	_gold_edge_vignette = vignette

	var fade_in := create_tween()
	fade_in.tween_property(vignette, "modulate:a", 1.0, 1.2).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	fade_in.tween_callback(func():
		if is_instance_valid(vignette):
			var vig_loop := create_tween().set_loops()
			vig_loop.tween_property(vignette, "modulate:a", 0.70, 3.2).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
			vig_loop.tween_property(vignette, "modulate:a", 1.0, 3.2).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	)

func _ensure_satiety_hud() -> void:
	if _satiety_panel != null and is_instance_valid(_satiety_panel):
		return
	var panel := PanelContainer.new()
	panel.name = "BeelzebubSatietyHUD"
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	panel.offset_left = -358
	panel.offset_right = -18
	panel.offset_top = 135
	panel.offset_bottom = 205
	panel.z_index = 5

	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.06, 0.02, 0.08, 0.92)
	sb.border_color = Color(0.96, 0.72, 0.28, 0.92)
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(10)
	sb.content_margin_left = 14
	sb.content_margin_right = 14
	sb.content_margin_top = 6
	sb.content_margin_bottom = 6
	panel.add_theme_stylebox_override("panel", sb)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 4)
	panel.add_child(vbox)

	var hbox := HBoxContainer.new()
	vbox.add_child(hbox)

	var lbl_title := Label.new()
	lbl_title.text = "🦷 ШКАЛА НАСЫЩЕНИЯ"
	lbl_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lbl_title.add_theme_font_size_override("font_size", 14)
	lbl_title.add_theme_color_override("font_color", Color(1.0, 0.86, 0.45))
	hbox.add_child(lbl_title)

	var lbl_val := Label.new()
	lbl_val.text = "100%"
	lbl_val.add_theme_font_size_override("font_size", 16)
	lbl_val.add_theme_color_override("font_color", Color(1.0, 0.96, 0.85))
	hbox.add_child(lbl_val)
	_satiety_value_lbl = lbl_val

	var bar := ProgressBar.new()
	bar.min_value = 0.0
	bar.max_value = 100.0
	bar.value = 100.0
	bar.show_percentage = false
	bar.custom_minimum_size = Vector2(310, 14)
	var bg_sb := StyleBoxFlat.new()
	bg_sb.bg_color = Color(0.14, 0.04, 0.08, 0.95)
	bg_sb.set_corner_radius_all(6)
	bar.add_theme_stylebox_override("background", bg_sb)
	var fill_sb := StyleBoxFlat.new()
	fill_sb.bg_color = Color(0.98, 0.76, 0.25, 1.0)
	fill_sb.set_corner_radius_all(6)
	bar.add_theme_stylebox_override("fill", fill_sb)
	vbox.add_child(bar)
	_satiety_bar = bar

	var lbl_sub := Label.new()
	lbl_sub.text = "Ход: -12% • 20 ИД: -5% • Дева луны: +20% • 0% = поражение"
	lbl_sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl_sub.add_theme_font_size_override("font_size", 11)
	lbl_sub.add_theme_color_override("font_color", Color(0.84, 0.76, 0.88))
	vbox.add_child(lbl_sub)
	_satiety_sub_lbl = lbl_sub

	add_child(panel)
	_satiety_panel = panel

func _spawn_satiety_delta_popup(delta_val: float) -> void:
	if _satiety_panel == null or not is_instance_valid(_satiety_panel):
		return
	var pop := Label.new()
	pop.text = "%+.0f%%" % delta_val
	pop.add_theme_font_size_override("font_size", 18)
	pop.add_theme_color_override("font_color", Color(0.45, 0.98, 1.0) if delta_val > 0.0 else Color(1.0, 0.25, 0.30))
	pop.position = Vector2(_satiety_panel.size.x * 0.5 - 24.0, 48.0)
	pop.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_satiety_panel.add_child(pop)
	var tw := create_tween()
	tw.set_parallel(true)
	tw.tween_property(pop, "position:y", pop.position.y + (26.0 if delta_val < 0.0 else -24.0), 0.85)
	tw.tween_property(pop, "modulate:a", 0.0, 0.85)
	tw.chain().tween_callback(func():
		if is_instance_valid(pop):
			pop.queue_free()
	)

func _trigger_burst(col: Color, duration: float) -> void:
	_burst_color = col
	_burst_timer = maxf(_burst_timer, duration)

func _show_banner(text: String, accent: Color) -> void:
	var old := get_node_or_null("BeelEventBanner")
	if old != null and is_instance_valid(old):
		old.queue_free()

	var panel := PanelContainer.new()
	panel.name = "BeelEventBanner"
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.set_anchors_preset(Control.PRESET_CENTER_TOP)
	panel.offset_top = 88
	panel.offset_left = -370
	panel.offset_right = 370
	panel.offset_bottom = 136
	panel.z_index = 15

	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.05, 0.01, 0.07, 0.94)
	sb.border_color = accent
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(6)
	sb.content_margin_left = 18
	sb.content_margin_right = 18
	sb.content_margin_top = 8
	sb.content_margin_bottom = 8
	panel.add_theme_stylebox_override("panel", sb)

	var lbl := Label.new()
	lbl.text = text
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	lbl.add_theme_font_size_override("font_size", 16)
	lbl.add_theme_color_override("font_color", accent)
	panel.add_child(lbl)
	add_child(panel)

	panel.modulate.a = 0.0
	var tw := create_tween()
	tw.tween_property(panel, "modulate:a", 1.0, 0.14)
	tw.tween_interval(1.8)
	tw.tween_property(panel, "modulate:a", 0.0, 0.45)
	tw.tween_callback(func():
		if is_instance_valid(panel):
			panel.queue_free()
	)

func _process(delta: float) -> void:
	if not visible:
		return
	var real_dt: float = delta / maxf(0.1, Engine.time_scale)
	_time += real_dt
	if _burst_timer > 0.0:
		_burst_timer = maxf(0.0, _burst_timer - real_dt)

	# Медленное проявление экрана после 3с затемнения (4 реальных секунды)
	if _blackout_revealing and _blackout_rect != null and is_instance_valid(_blackout_rect):
		_blackout_reveal_elapsed += real_dt
		var prog: float = clampf(_blackout_reveal_elapsed / _blackout_reveal_duration, 0.0, 1.0)
		_blackout_rect.modulate.a = 1.0 - prog
		if prog >= 1.0:
			_blackout_revealing = false
			_blackout_rect.visible = false

	# Вспышка и разлёт золотых блёсток Молитвы
	if _prayer_flash_alpha > 0.0:
		_prayer_flash_alpha = maxf(0.0, _prayer_flash_alpha - real_dt * 1.15)
	if not _prayer_sparkles.is_empty():
		var alive_sp: Array[Dictionary] = []
		for sp in _prayer_sparkles:
			sp["life"] = float(sp["life"]) - real_dt
			if float(sp["life"]) > 0.0:
				var vel: Vector2 = sp["vel"]
				sp["pos"] = (sp["pos"] as Vector2) + vel * real_dt
				sp["vel"] = vel * (1.0 - minf(0.9, real_dt * 1.6))
				alive_sp.append(sp)
		_prayer_sparkles = alive_sp

	# Плавное развеивание розово-золотого тумана и блёсток по периметру
	if _rose_gold_mist_active:
		for pf in _mist_puffs:
			pf["t"] = wrapf(float(pf["t"]) + float(pf["drift"]) * real_dt, 0.0, 1.0)
		for ms in _mist_sparkles:
			ms["t"] = wrapf(float(ms["t"]) + float(ms["drift"]) * real_dt, 0.0, 1.0)

	# Частицы света, втягиваемые в затмение
	var pull_mult: float = 1.0 + float(_phase - 1) * 0.45
	for m in _motes:
		m["dist"] = float(m["dist"]) - float(m["speed"]) * pull_mult * delta
		m["angle"] = float(m["angle"]) + (0.25 * delta)
		if float(m["dist"]) <= 0.06:
			m["dist"] = randf_range(0.42, 0.58)
			m["angle"] = randf_range(0.0, TAU)

	# Плавное обновление шкалы Насыщения
	if _satiety_active and _satiety_bar != null and is_instance_valid(_satiety_bar):
		_satiety_display_val = lerpf(_satiety_display_val, _satiety_target_val, minf(1.0, delta * 8.0))
		_satiety_bar.value = _satiety_display_val
		if _satiety_value_lbl != null and is_instance_valid(_satiety_value_lbl):
			_satiety_value_lbl.text = "%.0f%%" % _satiety_target_val
		var fill_sb := _satiety_bar.get_theme_stylebox("fill") as StyleBoxFlat
		if fill_sb != null:
			if _satiety_target_val <= 30.0:
				var pulse: float = 0.72 + 0.28 * sin(_time * 8.5)
				fill_sb.bg_color = Color(1.0, 0.14 * pulse, 0.18 * pulse, 1.0)
			elif _satiety_target_val <= 60.0:
				fill_sb.bg_color = Color(0.98, 0.48, 0.20, 1.0)
			else:
				fill_sb.bg_color = Color(0.98, 0.78, 0.28, 1.0)
		if _satiety_panel != null and is_instance_valid(_satiety_panel):
			var psb := _satiety_panel.get_theme_stylebox("panel") as StyleBoxFlat
			if psb != null:
				if _satiety_target_val <= 30.0:
					var danger_a: float = 0.65 + 0.35 * sin(_time * 9.0)
					psb.border_color = Color(1.0, 0.18, 0.22, danger_a)
				else:
					psb.border_color = Color(0.96, 0.72, 0.28, 0.90)

	queue_redraw()

func _draw() -> void:
	var sz := size
	if sz.x < 10.0 or sz.y < 10.0:
		return
	var center := Vector2(sz.x * 0.5, sz.y * 0.26)
	var min_dim: float = minf(sz.x, sz.y)

	# 1. Корона затмения на фоне верхней арены
	var ring_r: float = min_dim * (0.14 + 0.015 * float(_phase - 1))
	var pulse: float = 1.0 + 0.04 * sin(_time * (2.2 + float(_phase) * 0.8))
	var corona_col: Color = Color(0.82, 0.56, 1.0, 0.16)
	if _phase == 2:
		corona_col = Color(0.98, 0.24, 0.38, 0.22)
	elif _phase >= 3:
		corona_col = Color(1.0, 0.52, 0.18, 0.28)
	draw_arc(center, ring_r * pulse, 0.0, TAU, 48, corona_col, 3.0 + float(_phase))
	draw_arc(center, ring_r * 0.82, _time * 0.5, _time * 0.5 + PI * 1.4, 36, Color(1.0, 0.86, 0.45, 0.18 + 0.05 * float(_phase)), 2.0)

	# 2. Частицы света, притягиваемые в пасть затмения
	for m in _motes:
		var ang: float = float(m["angle"])
		var d: float = float(m["dist"]) * min_dim
		var pos := center + Vector2(cos(ang), sin(ang) * 0.65) * d
		var m_sz: float = float(m["size"])
		var col: Color = Color(1.0, 0.88, 0.52, 0.38) if bool(m["gold"]) else Color(0.88, 0.36, 1.0, 0.35)
		if _phase >= 3 and not bool(m["gold"]):
			col = Color(1.0, 0.28, 0.32, 0.42)
		draw_circle(pos, m_sz, col)

	# 3. Вспышка события по краям экрана
	if _burst_timer > 0.0:
		var ba: float = clampf(_burst_timer * 0.32, 0.0, 0.34)
		var bc := Color(_burst_color.r, _burst_color.g, _burst_color.b, ba)
		draw_rect(Rect2(0, 0, sz.x, 12.0), bc)
		draw_rect(Rect2(0, sz.y - 12.0, sz.x, 12.0), bc)
		draw_rect(Rect2(0, 0, 12.0, sz.y), bc)
		draw_rect(Rect2(sz.x - 12.0, 0, 12.0, sz.y), bc)

	# 4. Лёгкий розово-золотой туман с блёстками по всему периметру экрана (как дым)
	if _rose_gold_mist_active:
		for pf in _mist_puffs:
			var edge: int = int(pf["edge"])
			var t_pos: float = float(pf["t"])
			var ph_off: float = float(pf["phase"])
			var rad: float = float(pf["radius"]) * (0.90 + 0.14 * sin(_time * 1.1 + ph_off))
			var sway: float = sin(_time * 0.9 + ph_off) * 16.0
			var p_xy := Vector2.ZERO
			match edge:
				0: p_xy = Vector2(t_pos * sz.x, 12.0 + sway * 0.4)
				1: p_xy = Vector2(t_pos * sz.x, sz.y - 12.0 + sway * 0.4)
				2: p_xy = Vector2(12.0 + sway * 0.4, t_pos * sz.y)
				3: p_xy = Vector2(sz.x - 12.0 + sway * 0.4, t_pos * sz.y)
			var mist_a: float = 0.065 + 0.03 * sin(_time * 1.3 + ph_off)
			var mist_col: Color = Color(1.0, 0.76, 0.84, mist_a) if bool(pf["pink"]) else Color(1.0, 0.88, 0.62, mist_a)
			draw_circle(p_xy, rad, mist_col)
			draw_circle(p_xy + Vector2(sway * 0.6, -sway * 0.3), rad * 0.58, Color(1.0, 0.92, 0.85, mist_a * 0.75))

		for ms in _mist_sparkles:
			var edge: int = int(ms["edge"])
			var t_pos: float = float(ms["t"])
			var depth: float = float(ms["depth"]) + sin(_time * 1.6 + float(ms["phase"])) * 10.0
			var sp_xy := Vector2.ZERO
			match edge:
				0: sp_xy = Vector2(t_pos * sz.x, depth)
				1: sp_xy = Vector2(t_pos * sz.x, sz.y - depth)
				2: sp_xy = Vector2(depth, t_pos * sz.y)
				3: sp_xy = Vector2(sz.x - depth, t_pos * sz.y)
			var twk: float = 0.35 + 0.65 * absf(sin(_time * 3.1 + float(ms["phase"])))
			var r_sp: float = float(ms["size"]) * (0.7 + 0.4 * twk)
			var sp_col := Color(1.0, 0.90, 0.68, 0.65 * twk)
			draw_circle(sp_xy, r_sp, sp_col)
			draw_line(sp_xy - Vector2(r_sp * 2.0, 0.0), sp_xy + Vector2(r_sp * 2.0, 0.0), Color(1.0, 0.96, 0.88, 0.45 * twk), 1.2)
			draw_line(sp_xy - Vector2(0.0, r_sp * 2.0), sp_xy + Vector2(0.0, r_sp * 2.0), Color(1.0, 0.96, 0.88, 0.45 * twk), 1.2)

	# 5. Бело-нежно-жёлторозовая вспышка Молитвы Девы луны
	if _prayer_flash_alpha > 0.005:
		draw_rect(Rect2(Vector2.ZERO, sz), Color(1.0, 0.94, 0.88, _prayer_flash_alpha * 0.72))
		draw_rect(Rect2(Vector2.ZERO, sz), Color(1.0, 0.84, 0.86, _prayer_flash_alpha * 0.35))

	# 6. Золотые блёстки, быстро разлетающиеся по экрану
	for sp in _prayer_sparkles:
		var pos: Vector2 = sp["pos"]
		var ratio: float = clampf(float(sp["life"]) / float(sp["max_life"]), 0.0, 1.0)
		var r_s: float = float(sp["size"]) * (0.5 + 0.7 * ratio)
		var col: Color = Color(1.0, 0.88, 0.42, ratio) if bool(sp["warm"]) else Color(1.0, 0.95, 0.82, ratio)
		draw_circle(pos, r_s, col)
		draw_line(pos - Vector2(r_s * 2.4, 0.0), pos + Vector2(r_s * 2.4, 0.0), Color(1.0, 0.96, 0.75, ratio * 0.85), 1.6)
		draw_line(pos - Vector2(0.0, r_s * 2.4), pos + Vector2(0.0, r_s * 2.4), Color(1.0, 0.96, 0.75, ratio * 0.85), 1.6)


class _BossCardEclipseFrame extends Control:
	var _t: float = 0.0

	func _ready() -> void:
		name = "BeelzebubCardEclipseFrame"
		set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		z_index = 26

	func _process(delta: float) -> void:
		if not visible:
			return
		_t += delta
		queue_redraw()

	func _draw() -> void:
		var sz := size
		if sz.x < 10.0 or sz.y < 10.0:
			return
		var ph: int = int(get_meta("phase", 1))
		var pulse: float = 0.65 + 0.35 * sin(_t * (3.2 + float(ph)))
		var c_outer: Color = Color(0.95, 0.76, 0.30, 0.78 * pulse)
		var c_inner: Color = Color(0.66, 0.22, 0.96, 0.80)
		if ph == 2:
			c_outer = Color(0.98, 0.20, 0.32, 0.90 * pulse)
			c_inner = Color(1.0, 0.68, 0.26, 0.75)
		elif ph >= 3:
			c_outer = Color(1.0, 0.26, 0.16, 0.95 * pulse)
			c_inner = Color(1.0, 0.85, 0.35, 0.90)

		draw_rect(Rect2(-2.0, -2.0, sz.x + 4.0, sz.y + 4.0), c_outer, false, 3.0)
		draw_rect(Rect2(2.0, 2.0, sz.x - 4.0, sz.y - 4.0), c_inner, false, 1.5)

		# Декоративные «клыки» сверху и снизу карточки в 2 и 3 фазах
		if ph >= 2:
			var fang_cnt: int = 5 if ph == 2 else 7
			var step: float = sz.x / float(fang_cnt + 1)
			for i in range(1, fang_cnt + 1):
				var fx: float = step * float(i)
				var fh: float = 9.0 + (3.0 if ph >= 3 else 0.0)
				draw_colored_polygon(PackedVector2Array([
					Vector2(fx - 5.0, 0.0), Vector2(fx + 5.0, 0.0), Vector2(fx, fh)
				]), c_outer)
				draw_colored_polygon(PackedVector2Array([
					Vector2(fx - 5.0, sz.y), Vector2(fx + 5.0, sz.y), Vector2(fx, sz.y - fh)
				]), c_outer)


class _ClosingJawsOverlay extends Control:
	var _progress: float = 0.0
	var _snap_flash: float = 0.0

	func _ready() -> void:
		name = "BeelzebubClosingJaws"
		set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		mouse_filter = Control.MOUSE_FILTER_STOP

	func set_progress(p: float) -> void:
		_progress = clampf(p, 0.0, 1.0)
		queue_redraw()

	func trigger_snap_flash() -> void:
		_snap_flash = 1.0
		queue_redraw()

	func _process(delta: float) -> void:
		if _snap_flash > 0.0:
			_snap_flash = maxf(0.0, _snap_flash - delta * 2.2)
			queue_redraw()

	func _draw() -> void:
		var sz := size
		if sz.x < 10.0 or sz.y < 10.0:
			return
		# Затемнение фона
		draw_rect(Rect2(Vector2.ZERO, sz), Color(0.03, 0.0, 0.04, 0.55 + 0.40 * _progress))

		var half_h: float = sz.y * 0.5
		var jaw_y_top: float = lerpf(-80.0, half_h, _progress)
		var jaw_y_bot: float = lerpf(sz.y + 80.0, half_h, _progress)
		var tooth_h: float = sz.y * 0.14
		var teeth_count: int = 9
		var tooth_w: float = sz.x / float(teeth_count)
		var shake_y: float = sin(_snap_flash * 42.0) * 10.0 * _snap_flash

		# Верхняя и нижняя тёмные челюсти
		draw_rect(Rect2(0.0, 0.0, sz.x, maxf(0.0, jaw_y_top + shake_y)), Color(0.05, 0.01, 0.06, 0.98))
		draw_rect(Rect2(0.0, jaw_y_bot - shake_y, sz.x, maxf(0.0, sz.y - jaw_y_bot + shake_y)), Color(0.05, 0.01, 0.06, 0.98))

		# Острые клыки (слоновая кость + багровый контур)
		for i in range(teeth_count):
			var x0: float = float(i) * tooth_w
			var xm: float = x0 + tooth_w * 0.5
			var x1: float = x0 + tooth_w
			var local_h: float = tooth_h * (1.22 if (i == 1 or i == teeth_count - 2 or i == teeth_count / 2) else 0.88)

			# Верхний зуб
			var top_poly := PackedVector2Array([
				Vector2(x0 + 4.0, jaw_y_top - 4.0 + shake_y),
				Vector2(x1 - 4.0, jaw_y_top - 4.0 + shake_y),
				Vector2(xm, jaw_y_top + local_h + shake_y),
			])
			draw_colored_polygon(top_poly, Color(0.96, 0.92, 0.88, 0.98))
			draw_polyline(top_poly, Color(0.95, 0.18, 0.28, 0.95), 3.0)

			# Нижний зуб (со смещением для смыкания)
			var bx0: float = x0 + tooth_w * 0.5
			var bxm: float = bx0 + tooth_w * 0.5
			var bx1: float = bx0 + tooth_w
			var bot_poly := PackedVector2Array([
				Vector2(bx0 + 4.0, jaw_y_bot + 4.0 - shake_y),
				Vector2(bx1 - 4.0, jaw_y_bot + 4.0 - shake_y),
				Vector2(bxm, jaw_y_bot - local_h - shake_y),
			])
			draw_colored_polygon(bot_poly, Color(0.96, 0.92, 0.88, 0.98))
			draw_polyline(bot_poly, Color(0.95, 0.18, 0.28, 0.95), 3.0)

		# Багровая вспышка и текст при захлопывании
		if _snap_flash > 0.0:
			draw_rect(Rect2(Vector2.ZERO, sz), Color(1.0, 0.08, 0.16, _snap_flash * 0.55))
		if _progress >= 0.95:
			var band_h: float = 68.0
			var band_y: float = half_h - band_h * 0.5
			draw_rect(Rect2(0.0, band_y, sz.x, band_h), Color(0.03, 0.0, 0.04, 0.94))
			draw_line(Vector2(0.0, band_y), Vector2(sz.x, band_y), Color(1.0, 0.25, 0.30, 0.95), 2.5)
			draw_line(Vector2(0.0, band_y + band_h), Vector2(sz.x, band_y + band_h), Color(1.0, 0.25, 0.30, 0.95), 2.5)
			var font := ThemeDB.fallback_font
			if font != null:
				var msg := "НАСЫЩЕНИЕ 0% — ПОЖИРАТЕЛЬ СВЕТА ПОГЛОТИЛ ОТРЯД"
				draw_string(font, Vector2(2.0, half_h + 10.0), msg, HORIZONTAL_ALIGNMENT_CENTER, sz.x, 26, Color(0.0, 0.0, 0.0, 0.95))
				draw_string(font, Vector2(0.0, half_h + 8.0), msg, HORIZONTAL_ALIGNMENT_CENTER, sz.x, 26, Color(1.0, 0.92, 0.62, 1.0))



class _StarvationVeinOverlay extends Control:
	var _t: float = 0.0

	func _ready() -> void:
		name = "StarvationRedOverlay"
		set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		z_index = 22

	func _process(delta: float) -> void:
		if not visible:
			return
		_t += delta / maxf(0.1, Engine.time_scale)
		queue_redraw()

	func _draw() -> void:
		var sz := size
		if sz.x < 10.0 or sz.y < 10.0:
			return
		var pulse: float = 0.5 + 0.5 * sin(_t * 4.2)
		# Более прозрачная пульсирующая красная дымка + красная обводка
		var fill_a: float = 0.07 + 0.08 * pulse
		var border_a: float = 0.58 + 0.34 * pulse
		draw_rect(Rect2(Vector2.ZERO, sz), Color(0.92, 0.08, 0.14, fill_a))
		draw_rect(Rect2(1.5, 1.5, sz.x - 3.0, sz.y - 3.0), Color(1.0, 0.14, 0.18, border_a), false, 3.0)

		# Небольшие пульсирующие красные вены, проступающие от углов и краёв карточки
		var vein_a: float = 0.28 + 0.32 * pulse
		var v_col := Color(0.85, 0.05, 0.12, vein_a)
		var v_thin := Color(1.0, 0.16, 0.22, vein_a * 0.8)
		var w := sz.x
		var h := sz.y
		# Левый верхний угол
		draw_polyline(PackedVector2Array([Vector2(0, h * 0.16), Vector2(w * 0.12, h * 0.22), Vector2(w * 0.21, h * 0.15)]), v_col, 1.8)
		draw_polyline(PackedVector2Array([Vector2(w * 0.12, h * 0.22), Vector2(w * 0.18, h * 0.30)]), v_thin, 1.2)
		# Правый верхний угол
		draw_polyline(PackedVector2Array([Vector2(w, h * 0.18), Vector2(w * 0.87, h * 0.24), Vector2(w * 0.78, h * 0.18)]), v_col, 1.8)
		draw_polyline(PackedVector2Array([Vector2(w * 0.87, h * 0.24), Vector2(w * 0.82, h * 0.34)]), v_thin, 1.2)
		# Левый нижний угол
		draw_polyline(PackedVector2Array([Vector2(0, h * 0.82), Vector2(w * 0.13, h * 0.76), Vector2(w * 0.23, h * 0.83)]), v_col, 1.8)
		draw_polyline(PackedVector2Array([Vector2(w * 0.13, h * 0.76), Vector2(w * 0.19, h * 0.67)]), v_thin, 1.2)
		# Правый нижний угол
		draw_polyline(PackedVector2Array([Vector2(w, h * 0.80), Vector2(w * 0.86, h * 0.74), Vector2(w * 0.76, h * 0.82)]), v_col, 1.8)
		draw_polyline(PackedVector2Array([Vector2(w * 0.86, h * 0.74), Vector2(w * 0.80, h * 0.64)]), v_thin, 1.2)


class _ButtonChargeAura extends Control:
	var _center: Vector2 = Vector2.ZERO
	var _base_r: float = 54.0
	var _elapsed: float = 0.0
	var _duration: float = 1.0

	func _ready() -> void:
		name = "MoonPrayerChargeAura"
		set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func setup(center_pos: Vector2, base_radius: float) -> void:
		_center = center_pos
		_base_r = maxf(36.0, base_radius)
		_elapsed = 0.0
		queue_redraw()

	func _process(delta: float) -> void:
		_elapsed += delta / maxf(0.1, Engine.time_scale)
		if _elapsed >= _duration:
			queue_free()
			return
		queue_redraw()

	func _draw() -> void:
		var t: float = clampf(_elapsed / _duration, 0.0, 1.0)
		var ease_t: float = 1.0 - pow(1.0 - t, 3.0)
		var alpha: float = (1.0 - t)
		var r1: float = _base_r + ease_t * 175.0
		var r2: float = _base_r * 0.75 + ease_t * 125.0
		draw_arc(_center, r1, 0.0, TAU, 48, Color(1.0, 0.90, 0.72, alpha * 0.95), 5.0 * alpha + 1.2)
		draw_arc(_center, r2, 0.0, TAU, 40, Color(1.0, 0.78, 0.88, alpha * 0.80), 3.5 * alpha + 0.8)
		draw_circle(_center, _base_r * (1.0 + ease_t * 0.7), Color(1.0, 0.94, 0.86, alpha * 0.24))
		# Лучи, расходящиеся в стороны от кнопки
		for i in range(12):
			var ang: float = (TAU / 12.0) * float(i) + ease_t * 0.35
			var p0 := _center + Vector2(cos(ang), sin(ang)) * (_base_r * 0.6 + ease_t * 45.0)
			var p1 := _center + Vector2(cos(ang), sin(ang)) * (r1 + 26.0)
			draw_line(p0, p1, Color(1.0, 0.92, 0.76, alpha * 0.75), 2.2 * alpha + 0.5)
