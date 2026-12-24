extends Node

## ЭКСПЕРИМЕНТАЛЬНЫЙ РЕЖИМ БОЯ V2 (на базе оригинального дизайна battle.gd)
## Основной дизайн (experimental_battle_ui == false) НЕ затрагивается.
## Включается только при TeamConfig.experimental_battle_ui == true:
##   1. Выбранная кнопка способности остаётся выделенной до применения/отмены.
##   2. Спокойный динамичный слой (частицы + мягкие лучи) поверх СТАНДАРТНОГО фона, БЕЗ покачивания.
##   3. ActionBarPanel чуть шире (+10 px) с обновлённым обсидиановым дизайном,
##      при сохранении оригинального кадрирования, увеличения текущего хода и припрыжки.
##   4. Полоски босса остаются И на карточке (на 40% прозрачнее, чтобы был виден сплеш-арт),
##      И вверху экрана (HSRBossBar, компактный), когда на поле ровно 1 живой босс.
##   5. HSRBossBar поддерживает подсветку совпадающей уязвимости и жёлтый предпросмотр
##      урона стойкости (и псевдостойкости) при наведении/выборе способности союзником.
##   6. Компактные карточки союзников при наличии Духов Памяти.
##   7. Освежённый, более чистый и понятный стиль карточек союзников.

const ThemeOA = preload("res://scripts/ui/obsidian_atlas_theme.gd")
const EmpyreanSpiritDotsevaBoss = preload("res://scripts/enemies/empyrean_spirit_dotseva.gd")

var _battle: Control = null
var _bm: Node = null

# Динамичный фон поверх стандартного Background (без покачивания!)
var _bg_time: float = 0.0
var _particles: Array[Dictionary] = []
var _fx_layer: Control = null

# HSR-виджет босса вверху экрана (компактный)
var _boss_hud: PanelContainer = null
var _boss_portrait_tr: TextureRect = null
var _boss_portrait_fallback: Label = null
var _boss_phase_box: HBoxContainer = null
var _boss_name_lbl: Label = null
var _boss_weak_box: HBoxContainer = null
var _boss_tgh_bg: ColorRect = null
var _boss_tgh_fill: ColorRect = null
var _boss_tgh_preview: ColorRect = null
var _boss_exo_fill: ColorRect = null
var _boss_tgh_lock_lbl: Label = null
var _boss_hp_bg: ColorRect = null
var _boss_hp_fill: ColorRect = null
var _boss_shield_fill: ColorRect = null
var _boss_hp_pct_lbl: Label = null
var _boss_hp_val_lbl: Label = null
var _boss_status_lbl: Label = null

var _dimmed_boss_cards: Dictionary = {} # CombatUnit -> true
var _sync_timer: float = 0.0
var _styled_action_bar: bool = false
var _last_allies_count: int = -1
var _last_has_memo: bool = false

# Состояние выделения кнопок способностей
var _skill_buttons: Dictionary = {} # target_mode -> { btn: Button, col: Color, sb_n: StyleBoxFlat, sb_h: StyleBoxFlat }
var _selected_mode: String = ""


func setup(battle: Control, bm: Node) -> void:
	_battle = battle
	_bm = bm
	name = "ObsidianBattleV2"

	_setup_dynamic_standard_background()
	_style_action_bar_panel()
	_style_skill_buttons()
	_build_hsr_boss_bar()

	if _bm != null:
		_safe_connect(_bm, "action_order_changed", _on_action_order_changed)
		_safe_connect(_bm, "unit_updated", func(_u):
			_sync_boss_bar()
			_refresh_unit_cards_style()
		)

	call_deferred("_on_action_order_changed")
	call_deferred("_sync_boss_bar")
	call_deferred("_refresh_unit_cards_style")


func _safe_connect(obj: Object, sig: String, cb: Callable) -> void:
	if obj.has_signal(sig) and not obj.is_connected(sig, cb):
		obj.connect(sig, cb)


func _process(delta: float) -> void:
	if _battle == null or not is_instance_valid(_battle):
		return
	_bg_time += delta
	_animate_background(delta)
	_sync_selected_skill_button()

	_sync_timer += delta
	if _sync_timer >= 0.08:
		_sync_timer = 0.0
		_sync_boss_bar()
		_refresh_unit_cards_style()


# ==============================================================================
# 1. ПАНЕЛЬ ДЕЙСТВИЙ (+10 px шире, обновлённый обсидиановый дизайн,
#    оригинальное кадрирование сплеш-артов, увеличение и припрыжка сохранены)
# ==============================================================================

func _style_action_bar_panel() -> void:
	var panel := _battle.get_node_or_null("ActionBarPanel") as PanelContainer
	if panel != null and not _styled_action_bar:
		_styled_action_bar = true
		panel.offset_right = 124.0 # на 10 px шире стандартных 114.0

		var sb := StyleBoxFlat.new()
		sb.bg_color = Color(0.032, 0.038, 0.068, 0.84)
		sb.border_color = Color(0.92, 0.74, 0.34, 0.52)
		sb.set_border_width_all(1)
		sb.border_width_top = 2
		sb.border_width_right = 2
		sb.set_corner_radius_all(14)
		sb.content_margin_left = 8
		sb.content_margin_right = 8
		sb.content_margin_top = 8
		sb.content_margin_bottom = 8
		sb.shadow_color = Color(0.0, 0.0, 0.0, 0.52)
		sb.shadow_size = 14
		panel.add_theme_stylebox_override("panel", sb)

		var title := panel.get_node_or_null("ActionBarVBox/ActionBarTitle") as Label
		if title != null:
			title.text = "ХОДЫ ↓"
			title.add_theme_font_override("font", ThemeOA.get_font(true))
			title.add_theme_font_size_override("font_size", 11)
			title.add_theme_color_override("font_color", ThemeOA.GOLD)


func _on_action_order_changed() -> void:
	call_deferred("_polish_action_bar_icons")


func _polish_action_bar_icons() -> void:
	if _battle == null or not is_instance_valid(_battle):
		return
	var ab := _battle.get_node_or_null("%ActionBar") as Control
	if ab == null:
		return

	# НЕ трогаем позиции/размеры/кадрирование/tween-анимации оригинала!
	for i in range(ab.get_child_count()):
		var child := ab.get_child(i)
		if not (child is Panel):
			continue
		var p := child as Panel
		if p.has_meta("oa_v2_polished"):
			continue
		p.set_meta("oa_v2_polished", true)
		var cur_sb := p.get_theme_stylebox("panel")
		if cur_sb is StyleBoxFlat:
			var sb := (cur_sb as StyleBoxFlat).duplicate() as StyleBoxFlat
			sb.set_corner_radius_all(9)
			if i == 0:
				sb.border_color = ThemeOA.GOLD_BRIGHT
				sb.set_border_width_all(2)
				sb.shadow_color = Color(0.96, 0.78, 0.34, 0.42)
				sb.shadow_size = 8
			else:
				sb.shadow_color = Color(sb.border_color.r, sb.border_color.g, sb.border_color.b, 0.24)
				sb.shadow_size = 4
			p.add_theme_stylebox_override("panel", sb)


# ==============================================================================
# 2. ДИНАМИЧНЫЙ ЗАДНИЙ ФОН ПОВЕРХ СТАНДАРТНОГО (БЕЗ покачивания и масштабирования!)
# ==============================================================================

func _setup_dynamic_standard_background() -> void:
	var bg_node := _battle.get_node_or_null("Background") as Control
	if bg_node == null:
		return

	var bg_tex := bg_node.get_node_or_null("BattleCityBackground") as TextureRect
	if bg_tex != null:
		bg_tex.scale = Vector2.ONE
		bg_tex.rotation = 0.0

	if bg_node.get_node_or_null("ExpBattleBgFX") != null:
		_fx_layer = bg_node.get_node_or_null("ExpBattleBgFX") as Control
		return

	_fx_layer = Control.new()
	_fx_layer.name = "ExpBattleBgFX"
	_fx_layer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_fx_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bg_node.add_child(_fx_layer)

	# Спокойные полупрозрачные диагональные лучи света
	for i in range(2):
		var ray := ColorRect.new()
		ray.name = "LightRay_%d" % i
		ray.mouse_filter = Control.MOUSE_FILTER_IGNORE
		ray.color = Color(0.92, 0.78, 0.45, 0.028) if i == 0 else Color(0.45, 0.75, 1.0, 0.024)
		ray.size = Vector2(220, 1400)
		ray.position = Vector2(260 + i * 520, -240)
		ray.rotation = deg_to_rad(22.0 + i * 8.0)
		_fx_layer.add_child(ray)

	# Мягкие дрейфующие частицы
	var rng := RandomNumberGenerator.new()
	rng.seed = 42077
	_particles.clear()
	for i in range(26):
		var dot := ColorRect.new()
		var sz := rng.randf_range(2.0, 4.0)
		dot.size = Vector2(sz, sz)
		dot.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var is_gold := rng.randf() < 0.58
		var col := Color(1.0, 0.85, 0.52, rng.randf_range(0.16, 0.40)) if is_gold else Color(0.55, 0.86, 1.0, rng.randf_range(0.14, 0.34))
		dot.color = col
		var start_pos := Vector2(rng.randf_range(0.0, 1440.0), rng.randf_range(0.0, 900.0))
		dot.position = start_pos
		_fx_layer.add_child(dot)
		_particles.append({
			"node": dot,
			"base_x": start_pos.x,
			"speed_y": rng.randf_range(8.0, 22.0),
			"sway_amp": rng.randf_range(6.0, 18.0),
			"sway_spd": rng.randf_range(0.35, 0.85),
			"phase": rng.randf_range(0.0, TAU),
			"base_alpha": col.a,
		})


func _animate_background(delta: float) -> void:
	# Сам фон НЕ масштабируется и НЕ покачивается! Только лёгкие частицы и мягкий свет.
	if _fx_layer == null or not is_instance_valid(_fx_layer):
		return

	var r0 := _fx_layer.get_node_or_null("LightRay_0") as ColorRect
	if r0 != null:
		r0.color.a = 0.024 + sin(_bg_time * 0.32) * 0.010
	var r1 := _fx_layer.get_node_or_null("LightRay_1") as ColorRect
	if r1 != null:
		r1.color.a = 0.020 + cos(_bg_time * 0.28) * 0.008

	var vp_h: float = maxf(_fx_layer.size.y, 720.0)
	var vp_w: float = maxf(_fx_layer.size.x, 1280.0)
	for p in _particles:
		var node := p["node"] as ColorRect
		if node == null or not is_instance_valid(node):
			continue
		var y := node.position.y - float(p["speed_y"]) * delta
		if y < -12.0:
			y = vp_h + 10.0
		var ph := float(p["phase"])
		var x := fposmod(float(p["base_x"]) + sin(_bg_time * float(p["sway_spd"]) + ph) * float(p["sway_amp"]), vp_w)
		node.position = Vector2(x, y)
		node.color.a = float(p["base_alpha"]) * (0.65 + 0.35 * sin(_bg_time * 1.4 + ph))


# ==============================================================================
# 3. КОМПАКТНАЯ HSR-ПОЛОСКА БОССА ВВЕРХУ ЭКРАНА
#    (полоски на карточке босса остаются, но становятся на 40% прозрачнее)
# ==============================================================================

func _build_hsr_boss_bar() -> void:
	var fb := ThemeOA.get_font(true)
	var fr := ThemeOA.get_font(false)

	_boss_hud = PanelContainer.new()
	_boss_hud.name = "HSRBossBar"
	_boss_hud.visible = false
	_boss_hud.z_index = 22
	_boss_hud.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_boss_hud.anchor_left = 0.5
	_boss_hud.anchor_right = 0.5
	_boss_hud.anchor_top = 0.0
	_boss_hud.anchor_bottom = 0.0
	# Компактнее по ширине и высоте, чуть опущена вниз
	_boss_hud.offset_left = -268
	_boss_hud.offset_right = 268
	_boss_hud.offset_top = 66
	_boss_hud.offset_bottom = 134

	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.032, 0.038, 0.068, 0.80)
	sb.border_color = Color(0.92, 0.74, 0.34, 0.42)
	sb.set_border_width_all(1)
	sb.set_corner_radius_all(12)
	sb.content_margin_left = 10
	sb.content_margin_right = 12
	sb.content_margin_top = 5
	sb.content_margin_bottom = 5
	sb.shadow_color = Color(0, 0, 0, 0.42)
	sb.shadow_size = 8
	_boss_hud.add_theme_stylebox_override("panel", sb)
	_battle.add_child(_boss_hud)

	var main_hb := HBoxContainer.new()
	main_hb.add_theme_constant_override("separation", 10)
	main_hb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_boss_hud.add_child(main_hb)

	var p_wrap := Control.new()
	p_wrap.custom_minimum_size = Vector2(48, 48)
	p_wrap.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	p_wrap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	main_hb.add_child(p_wrap)

	var mask := Panel.new()
	mask.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mask.clip_children = CanvasItem.CLIP_CHILDREN_ONLY
	mask.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var msb := StyleBoxFlat.new()
	msb.bg_color = Color(1, 1, 1, 1)
	msb.set_corner_radius_all(24)
	mask.add_theme_stylebox_override("panel", msb)
	p_wrap.add_child(mask)

	var p_bg := ColorRect.new()
	p_bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	p_bg.color = Color(0.14, 0.08, 0.12, 1.0)
	p_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	mask.add_child(p_bg)

	_boss_portrait_tr = TextureRect.new()
	_boss_portrait_tr.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_boss_portrait_tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_boss_portrait_tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	_boss_portrait_tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	mask.add_child(_boss_portrait_tr)

	_boss_portrait_fallback = Label.new()
	_boss_portrait_fallback.text = "♛"
	_boss_portrait_fallback.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_boss_portrait_fallback.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_boss_portrait_fallback.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_boss_portrait_fallback.add_theme_font_override("font", fb)
	_boss_portrait_fallback.add_theme_font_size_override("font_size", 22)
	_boss_portrait_fallback.add_theme_color_override("font_color", ThemeOA.GOLD_BRIGHT)
	_boss_portrait_fallback.mouse_filter = Control.MOUSE_FILTER_IGNORE
	mask.add_child(_boss_portrait_fallback)

	var p_ring := Panel.new()
	p_ring.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	p_ring.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var rsb := StyleBoxFlat.new()
	rsb.bg_color = Color(0, 0, 0, 0)
	rsb.border_color = ThemeOA.GOLD
	rsb.set_border_width_all(2)
	rsb.set_corner_radius_all(24)
	p_ring.add_theme_stylebox_override("panel", rsb)
	p_wrap.add_child(p_ring)

	var vb := VBoxContainer.new()
	vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vb.add_theme_constant_override("separation", 2)
	vb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	main_hb.add_child(vb)

	var hdr := HBoxContainer.new()
	hdr.add_theme_constant_override("separation", 6)
	hdr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vb.add_child(hdr)

	_boss_phase_box = HBoxContainer.new()
	_boss_phase_box.add_theme_constant_override("separation", 4)
	_boss_phase_box.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_boss_phase_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hdr.add_child(_boss_phase_box)

	_boss_name_lbl = Label.new()
	_boss_name_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_boss_name_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_boss_name_lbl.clip_text = true
	_boss_name_lbl.add_theme_font_override("font", fb)
	_boss_name_lbl.add_theme_font_size_override("font_size", 13)
	_boss_name_lbl.add_theme_color_override("font_color", Color(0.98, 0.96, 0.92))
	_boss_name_lbl.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.85))
	_boss_name_lbl.add_theme_constant_override("shadow_offset_y", 1)
	hdr.add_child(_boss_name_lbl)

	_boss_weak_box = HBoxContainer.new()
	_boss_weak_box.add_theme_constant_override("separation", 5)
	_boss_weak_box.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_boss_weak_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hdr.add_child(_boss_weak_box)

	# Полоска стойкости + жёлтый предпросмотр урона стойкости!
	_boss_tgh_bg = ColorRect.new()
	_boss_tgh_bg.custom_minimum_size = Vector2(0, 7)
	_boss_tgh_bg.color = Color(0.16, 0.19, 0.26, 0.92)
	_boss_tgh_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vb.add_child(_boss_tgh_bg)

	_boss_tgh_fill = ColorRect.new()
	_boss_tgh_fill.anchor_bottom = 1.0
	_boss_tgh_fill.color = Color(0.96, 0.96, 0.98, 0.98)
	_boss_tgh_fill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_boss_tgh_bg.add_child(_boss_tgh_fill)

	_boss_exo_fill = ColorRect.new()
	_boss_exo_fill.anchor_bottom = 1.0
	_boss_exo_fill.color = Color(1.0, 0.42, 0.18, 0.96)
	_boss_exo_fill.visible = false
	_boss_exo_fill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_boss_tgh_bg.add_child(_boss_exo_fill)

	_boss_tgh_preview = ColorRect.new()
	_boss_tgh_preview.anchor_bottom = 1.0
	_boss_tgh_preview.color = Color(1.0, 0.84, 0.24, 0.96)
	_boss_tgh_preview.visible = false
	_boss_tgh_preview.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_boss_tgh_bg.add_child(_boss_tgh_preview)

	_boss_tgh_lock_lbl = Label.new()
	_boss_tgh_lock_lbl.text = "ЗАБЛОКИРОВАНО"
	_boss_tgh_lock_lbl.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_boss_tgh_lock_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_boss_tgh_lock_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_boss_tgh_lock_lbl.add_theme_font_override("font", fb)
	_boss_tgh_lock_lbl.add_theme_font_size_override("font_size", 7)
	_boss_tgh_lock_lbl.add_theme_color_override("font_color", Color(0.85, 0.85, 0.88))
	_boss_tgh_lock_lbl.visible = false
	_boss_tgh_lock_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_boss_tgh_bg.add_child(_boss_tgh_lock_lbl)

	# Полоска ХП + Щит
	_boss_hp_bg = ColorRect.new()
	_boss_hp_bg.custom_minimum_size = Vector2(0, 12)
	_boss_hp_bg.color = Color(0.16, 0.08, 0.10, 0.94)
	_boss_hp_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vb.add_child(_boss_hp_bg)

	_boss_hp_fill = ColorRect.new()
	_boss_hp_fill.anchor_bottom = 1.0
	_boss_hp_fill.color = Color(0.86, 0.25, 0.22, 0.98)
	_boss_hp_fill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_boss_hp_bg.add_child(_boss_hp_fill)

	_boss_shield_fill = ColorRect.new()
	_boss_shield_fill.anchor_bottom = 1.0
	_boss_shield_fill.color = Color(0.95, 0.97, 1.0, 0.72)
	_boss_shield_fill.visible = false
	_boss_shield_fill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_boss_hp_bg.add_child(_boss_shield_fill)

	_boss_hp_pct_lbl = Label.new()
	_boss_hp_pct_lbl.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_boss_hp_pct_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_boss_hp_pct_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_boss_hp_pct_lbl.add_theme_font_override("font", fb)
	_boss_hp_pct_lbl.add_theme_font_size_override("font_size", 9)
	_boss_hp_pct_lbl.add_theme_color_override("font_color", Color.WHITE)
	_boss_hp_pct_lbl.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.9))
	_boss_hp_pct_lbl.add_theme_constant_override("shadow_offset_y", 1)
	_boss_hp_pct_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_boss_hp_bg.add_child(_boss_hp_pct_lbl)

	_boss_hp_val_lbl = Label.new()
	_boss_hp_val_lbl.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_boss_hp_val_lbl.offset_right = -5
	_boss_hp_val_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_boss_hp_val_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_boss_hp_val_lbl.add_theme_font_override("font", fr)
	_boss_hp_val_lbl.add_theme_font_size_override("font_size", 8)
	_boss_hp_val_lbl.add_theme_color_override("font_color", Color(1, 1, 1, 0.80))
	_boss_hp_val_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_boss_hp_bg.add_child(_boss_hp_val_lbl)

	_boss_status_lbl = Label.new()
	_boss_status_lbl.clip_text = true
	_boss_status_lbl.add_theme_font_override("font", fr)
	_boss_status_lbl.add_theme_font_size_override("font_size", 9)
	_boss_status_lbl.add_theme_color_override("font_color", Color(0.92, 0.90, 0.82))
	vb.add_child(_boss_status_lbl)


func _find_solo_boss() -> CombatUnit:
	if _bm == null or not is_instance_valid(_bm):
		return null
	var bosses: Array[CombatUnit] = []
	for u in _bm.enemies:
		if u == null or not is_instance_valid(u) or not u.is_alive():
			continue
		var rank: int = int(_battle.call("_get_enemy_priority_rank", u)) if _battle.has_method("_get_enemy_priority_rank") else 1
		if rank >= 3:
			bosses.append(u)
	return bosses[0] if bosses.size() == 1 else null


func _set_boss_card_bars_alpha(unit: CombatUnit, alpha: float) -> void:
	var unit_panels = _battle.get("_unit_panels")
	if not (unit_panels is Dictionary) or not unit_panels.has(unit):
		return
	var panel := unit_panels[unit] as Control
	if panel == null or not is_instance_valid(panel):
		return
	for node_name in ["BarWrapper", "HPLabel", "WeaknessContainer", "TghBar", "ExoTghBar", "TghLabel"]:
		var n := panel.find_child(node_name, true, false) as CanvasItem
		if n != null:
			# Полоски остаются видимыми, но становятся на 40% прозрачнее (alpha = 0.60)
			n.modulate.a = alpha


func _sync_boss_bar() -> void:
	if _boss_hud == null or not is_instance_valid(_boss_hud):
		return
	var boss := _find_solo_boss()

	var to_restore: Array = []
	for prev_u in _dimmed_boss_cards.keys():
		if prev_u == null or not is_instance_valid(prev_u) or prev_u != boss:
			to_restore.append(prev_u)
	for prev_u in to_restore:
		if prev_u != null and is_instance_valid(prev_u):
			_set_boss_card_bars_alpha(prev_u, 1.0)
		_dimmed_boss_cards.erase(prev_u)

	if boss == null:
		_boss_hud.visible = false
		return

	_boss_hud.visible = true
	_set_boss_card_bars_alpha(boss, 0.60) # на 40% прозрачнее!
	_dimmed_boss_cards[boss] = true

	# Портрет
	var splash_id: String = String(boss.get_meta("copied_ally_id", boss.id)) if boss.id == "dotseva_reflection" else String(boss.id)
	var sp := CharacterRegistry.get_character_splash_path(splash_id)
	if sp != "" and ResourceLoader.exists(sp):
		var tex := load(sp) as Texture2D
		if _boss_portrait_tr.texture != tex:
			_boss_portrait_tr.texture = tex
		_boss_portrait_tr.visible = true
		_boss_portrait_fallback.visible = false
	else:
		_boss_portrait_tr.visible = false
		_boss_portrait_fallback.visible = true

	_boss_name_lbl.text = str(boss.display_name)

	# Точки фаз
	for ch in _boss_phase_box.get_children():
		_boss_phase_box.remove_child(ch)
		ch.queue_free()
	var total_phases: int = maxi(1, int(boss.get_meta("max_phases", 2 if boss.has_meta("phase") else 1)))
	var cur_phase: int = clampi(int(boss.get_meta("phase", 1)), 1, total_phases)
	for i in range(total_phases):
		var dot := Panel.new()
		dot.custom_minimum_size = Vector2(8, 8)
		var dsb := StyleBoxFlat.new()
		var remaining: bool = i >= (cur_phase - 1)
		dsb.bg_color = Color(1.0, 0.28, 0.24) if remaining else Color(0.24, 0.24, 0.30)
		dsb.border_color = Color(1.0, 0.78, 0.74) if remaining else Color(0.45, 0.45, 0.52)
		dsb.set_border_width_all(1)
		dsb.set_corner_radius_all(4)
		dot.add_theme_stylebox_override("panel", dsb)
		_boss_phase_box.add_child(dot)

	# Уязвимости с подсветкой совпадающего элемента текущей атаки союзника!
	for ch in _boss_weak_box.get_children():
		_boss_weak_box.remove_child(ch)
		ch.queue_free()
	var is_locked := EmpyreanSpiritDotsevaBoss.is_toughness_locked(boss)
	var atk_el: int = int(_battle.call("_get_current_attacker_element")) if _battle.has_method("_get_current_attacker_element") else -1
	var target_mode: String = str(_battle.get("_target_mode"))
	var has_proj: bool = boss.has_meta("projected_tgh_reduction") and float(boss.get_meta("projected_tgh_reduction", 0.0)) > 0.0
	var highlight_active: bool = (target_mode != "" or has_proj) and not is_locked

	for w_el in boss.weaknesses:
		var el_i := int(w_el)
		var is_match := highlight_active and el_i == atk_el
		var pill := PanelContainer.new()
		var psb := StyleBoxFlat.new()
		var el_col := CombatConstants.get_element_color(el_i)
		if is_match:
			psb.bg_color = Color(el_col.r, el_col.g, el_col.b, 0.34)
			psb.border_color = Color(1.0, 0.94, 0.55, 1.0)
			psb.set_border_width_all(2)
			psb.shadow_color = Color(el_col.r, el_col.g, el_col.b, 0.75)
			psb.shadow_size = 7
		else:
			psb.bg_color = Color(0, 0, 0, 0)
			psb.border_color = Color(0, 0, 0, 0)
		psb.set_corner_radius_all(6)
		psb.content_margin_left = 3
		psb.content_margin_right = 3
		psb.content_margin_top = 0
		psb.content_margin_bottom = 0
		pill.add_theme_stylebox_override("panel", psb)

		var wl := Label.new()
		wl.text = CombatConstants.get_element_symbol(el_i)
		wl.add_theme_font_override("font", ThemeOA.get_font(true))
		wl.add_theme_font_size_override("font_size", 15 if is_match else 13)
		wl.add_theme_color_override("font_color", Color(0.45, 0.47, 0.52) if is_locked else (Color.WHITE if is_match else el_col))
		pill.add_child(wl)
		_boss_weak_box.add_child(pill)

	# Стойкость + Псевдостойкость + жёлтый предпросмотр!
	var has_tgh := float(boss.max_toughness) > 0.0
	_boss_tgh_bg.visible = has_tgh
	_boss_tgh_preview.visible = false
	if has_tgh:
		var exo := float(boss.get_meta("exo_toughness", 0.0))
		var proj := float(boss.get_meta("projected_tgh_reduction", 0.0)) if boss.has_meta("projected_tgh_reduction") else 0.0
		if is_locked:
			_boss_tgh_fill.anchor_right = 1.0
			_boss_tgh_fill.color = Color(0.32, 0.34, 0.40, 0.95)
			_boss_exo_fill.visible = false
			_boss_tgh_lock_lbl.visible = true
		elif exo > 0.0 and float(boss.toughness) <= 0.0:
			var emax := maxf(1.0, float(boss.get_meta("exo_max_toughness", boss.max_toughness * 0.40)))
			var cur_r := clampf(exo / emax, 0.0, 1.0)
			_boss_tgh_fill.anchor_right = 0.0
			_boss_exo_fill.visible = true
			_boss_exo_fill.anchor_right = cur_r
			_boss_tgh_lock_lbl.visible = false
			if proj > 0.0:
				var new_r := clampf((exo - proj) / emax, 0.0, 1.0)
				_boss_tgh_preview.visible = new_r < cur_r
				_boss_tgh_preview.anchor_left = new_r
				_boss_tgh_preview.anchor_right = cur_r
		else:
			var max_t := maxf(1.0, float(boss.max_toughness))
			var cur_r := clampf(float(boss.toughness) / max_t, 0.0, 1.0)
			_boss_tgh_fill.anchor_right = cur_r
			_boss_tgh_fill.color = Color(0.96, 0.96, 0.98, 0.98)
			_boss_exo_fill.visible = false
			_boss_tgh_lock_lbl.visible = false
			if proj > 0.0 and float(boss.toughness) > 0.0:
				var new_r := clampf((float(boss.toughness) - proj) / max_t, 0.0, 1.0)
				_boss_tgh_preview.visible = new_r < cur_r
				_boss_tgh_preview.anchor_left = new_r
				_boss_tgh_preview.anchor_right = cur_r

	# ХП + Щит
	var max_hp := maxf(1.0, float(boss.stats.max_hp))
	var cur_hp := clampf(float(boss.stats.hp), 0.0, max_hp)
	var pct := cur_hp / max_hp
	_boss_hp_fill.anchor_right = pct
	var sh := float(boss.get_meta("shield_value", 0.0))
	_boss_shield_fill.visible = sh > 0.0
	if sh > 0.0:
		_boss_shield_fill.anchor_right = clampf(sh / max_hp, 0.0, 1.0)
	_boss_hp_pct_lbl.text = "%d%%" % int(round(pct * 100.0))
	_boss_hp_val_lbl.text = ("%d / %d • Щит %d" % [int(cur_hp), int(max_hp), int(sh)]) if sh > 0.0 else ("%d / %d" % [int(cur_hp), int(max_hp)])

	# Статусы из StatusLabel карточки босса
	var st_txt := ""
	var unit_panels = _battle.get("_unit_panels")
	if unit_panels is Dictionary and unit_panels.has(boss):
		var bp := unit_panels[boss] as Control
		if bp != null and is_instance_valid(bp):
			var sl := bp.find_child("StatusLabel", true, false) as Label
			if sl != null:
				st_txt = sl.text.replace("\n", "  •  ").strip_edges()
	_boss_status_lbl.text = st_txt
	_boss_status_lbl.visible = st_txt != ""


# ==============================================================================
# 4. ДИЗАЙН, ДИНАМИЧНОСТЬ И ВЫДЕЛЕНИЕ НА ОРИГИНАЛЬНЫХ КНОПКАХ СПОСОБНОСТЕЙ
# ==============================================================================

func _style_skill_buttons() -> void:
	var action_panel := _battle.get_node_or_null("ActionPanel") as PanelContainer
	if action_panel != null:
		var ap_sb := StyleBoxFlat.new()
		ap_sb.bg_color = Color(0.036, 0.042, 0.072, 0.88)
		ap_sb.border_color = Color(0.92, 0.74, 0.34, 0.42)
		ap_sb.set_border_width_all(1)
		ap_sb.border_width_top = 2
		ap_sb.set_corner_radius_all(14)
		ap_sb.content_margin_left = 14
		ap_sb.content_margin_right = 14
		ap_sb.content_margin_top = 10
		ap_sb.content_margin_bottom = 10
		ap_sb.shadow_color = Color(0, 0, 0, 0.50)
		ap_sb.shadow_size = 14
		action_panel.add_theme_stylebox_override("panel", ap_sb)

	var sp_panel := _battle.get_node_or_null("SkillPointsPanel") as PanelContainer
	if sp_panel != null:
		sp_panel.add_theme_stylebox_override(
			"panel",
			ThemeOA.make_panel_style(Color(0.042, 0.048, 0.080, 0.90), Color(0.92, 0.74, 0.34, 0.52), 12, 1, 12, 6)
		)

	var fb := ThemeOA.get_font(true)
	var btn_defs := [
		["%BtnBasic", "basic", Color(0.32, 0.88, 0.62)],
		["%BtnEnhancedBasic", "enhanced_basic", Color(0.38, 0.96, 0.72)],
		["%BtnSkill", "skill", ThemeOA.ICE],
		["%BtnSkillE", "skill_e", ThemeOA.GOLD],
		["%BtnUlt", "ult", ThemeOA.GOLD_BRIGHT],
	]
	for pair in btn_defs:
		var btn := _battle.get_node_or_null(str(pair[0])) as Button
		if btn == null:
			continue
		var mode: String = str(pair[1])
		var col: Color = pair[2]
		_apply_dynamic_skill_style(btn, mode, col, fb)


func _apply_dynamic_skill_style(btn: Button, mode: String, col: Color, fb: Font) -> void:
	btn.add_theme_font_override("font", fb)
	btn.add_theme_color_override("font_color", ThemeOA.TEXT_LIGHT)
	btn.add_theme_color_override("font_hover_color", Color.WHITE)
	btn.add_theme_color_override("font_disabled_color", Color(0.45, 0.48, 0.54))
	btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND

	var sb_n := StyleBoxFlat.new()
	sb_n.bg_color = Color(0.056, 0.064, 0.104, 0.95)
	sb_n.border_color = Color(col.r, col.g, col.b, 0.68)
	sb_n.set_border_width_all(1)
	sb_n.border_width_bottom = 3
	sb_n.set_corner_radius_all(8)
	sb_n.content_margin_left = 10
	sb_n.content_margin_right = 10
	sb_n.content_margin_top = 6
	sb_n.content_margin_bottom = 6

	var sb_h := sb_n.duplicate() as StyleBoxFlat
	sb_h.bg_color = Color(col.r * 0.28 + 0.07, col.g * 0.25 + 0.07, col.b * 0.22 + 0.10, 0.98)
	sb_h.border_color = col
	sb_h.set_border_width_all(2)
	sb_h.border_width_bottom = 3
	sb_h.shadow_color = Color(col.r, col.g, col.b, 0.45)
	sb_h.shadow_size = 12

	var sb_d := sb_n.duplicate() as StyleBoxFlat
	sb_d.bg_color = Color(0.04, 0.044, 0.062, 0.72)
	sb_d.border_color = Color(0.26, 0.28, 0.34, 0.45)

	btn.add_theme_stylebox_override("normal", sb_n)
	btn.add_theme_stylebox_override("hover", sb_h)
	btn.add_theme_stylebox_override("pressed", sb_h)
	btn.add_theme_stylebox_override("focus", sb_h)
	btn.add_theme_stylebox_override("disabled", sb_d)

	_skill_buttons[mode] = {"btn": btn, "col": col, "sb_n": sb_n, "sb_h": sb_h}

	btn.pivot_offset = btn.size * 0.5
	btn.resized.connect(func():
		if is_instance_valid(btn):
			btn.pivot_offset = btn.size * 0.5
	)
	btn.mouse_entered.connect(func():
		if is_instance_valid(btn) and not btn.disabled:
			btn.pivot_offset = btn.size * 0.5
			var tw := btn.create_tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
			tw.tween_property(btn, "scale", Vector2(1.045, 1.045), 0.10)
	)
	btn.mouse_exited.connect(func():
		if is_instance_valid(btn) and _selected_mode != mode:
			btn.pivot_offset = btn.size * 0.5
			var tw := btn.create_tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
			tw.tween_property(btn, "scale", Vector2.ONE, 0.12)
	)
	btn.button_down.connect(func():
		if is_instance_valid(btn) and not btn.disabled:
			btn.pivot_offset = btn.size * 0.5
			var tw := btn.create_tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
			tw.tween_property(btn, "scale", Vector2(0.96, 0.96), 0.06)
	)
	btn.button_up.connect(func():
		if is_instance_valid(btn):
			btn.pivot_offset = btn.size * 0.5
			var target_sc := Vector2(1.045, 1.045) if (_selected_mode == mode or btn.is_hovered()) else Vector2.ONE
			var tw := btn.create_tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
			tw.tween_property(btn, "scale", target_sc, 0.08)
	)


func _sync_selected_skill_button() -> void:
	var tm: String = str(_battle.get("_target_mode"))
	if tm == "skill_q":
		tm = "skill"
	if tm == _selected_mode:
		return
	_selected_mode = tm
	for mode in _skill_buttons.keys():
		var d: Dictionary = _skill_buttons[mode]
		var btn := d["btn"] as Button
		if btn == null or not is_instance_valid(btn):
			continue
		var is_sel: bool = (mode == _selected_mode and _selected_mode != "")
		btn.add_theme_stylebox_override("normal", d["sb_h"] if is_sel else d["sb_n"])
		btn.pivot_offset = btn.size * 0.5
		var target_sc := Vector2(1.045, 1.045) if (is_sel or btn.is_hovered()) else Vector2.ONE
		var tw := btn.create_tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		tw.tween_property(btn, "scale", target_sc, 0.10)


# ==============================================================================
# 5. КОМПАКТНОСТЬ ПРИ ДУХАХ ПАМЯТИ И ОСВЕЖЁННЫЕ КАРТОЧКИ СОЮЗНИКОВ И ПРОТИВНИКОВ
# ==============================================================================

func _refresh_unit_cards_style() -> void:
	if _battle == null or _bm == null or not is_instance_valid(_bm):
		return
	var allies_c := _battle.get_node_or_null("%AlliesContainer") as HBoxContainer
	if allies_c == null:
		return
	var unit_panels = _battle.get("_unit_panels")
	if not (unit_panels is Dictionary):
		return

	var total_allies: int = 0
	var has_memo: bool = false
	for u in unit_panels.keys():
		if u != null and is_instance_valid(u) and u.is_ally and u.is_alive():
			total_allies += 1
			if u is Memosprite:
				has_memo = true

	var layout_changed: bool = (total_allies != _last_allies_count) or (has_memo != _last_has_memo)
	if layout_changed:
		_last_allies_count = total_allies
		_last_has_memo = has_memo
		var target_sep: int = 6 if (has_memo or total_allies > 4) else 12
		allies_c.add_theme_constant_override("separation", target_sep)

	for u in unit_panels.keys():
		if u == null or not is_instance_valid(u):
			continue
		var panel := unit_panels[u] as PanelContainer
		if panel == null or not is_instance_valid(panel):
			continue

		if u.is_ally:
			var is_memo := u is Memosprite
			if layout_changed and (has_memo or total_allies > 4):
				var max_w: float = 126.0 if is_memo else (154.0 if total_allies >= 6 else 166.0)
				if panel.custom_minimum_size.x > max_w:
					panel.custom_minimum_size.x = max_w

			if not panel.has_meta("oa_v2_styled"):
				panel.set_meta("oa_v2_styled", true)
				var el_col := CombatConstants.get_element_color(u.element)
				var border_col := Color(el_col.r, el_col.g, el_col.b, 0.78) if not is_memo else Color(0.45, 0.82, 1.0, 0.82)
				_apply_obsidian_card_style(panel, Color(0.044, 0.052, 0.088, 0.86), border_col)
		else:
			if not panel.has_meta("oa_v2_styled"):
				panel.set_meta("oa_v2_styled", true)
				var rank: int = int(_battle.call("_get_enemy_priority_rank", u)) if _battle.has_method("_get_enemy_priority_rank") else 1
				var border_col: Color
				var bg_col: Color
				if rank >= 3:
					border_col = Color(0.96, 0.34, 0.38, 0.88) # Босс: багровый акцент
					bg_col = Color(0.068, 0.036, 0.062, 0.88)
				elif rank == 2:
					border_col = Color(0.94, 0.72, 0.32, 0.82) # Элита: золотисто-янтарный
					bg_col = Color(0.058, 0.046, 0.072, 0.86)
				else:
					border_col = Color(0.68, 0.72, 0.84, 0.56) # Обычный: стальной
					bg_col = Color(0.044, 0.046, 0.076, 0.84)
				_apply_obsidian_card_style(panel, bg_col, border_col)


func _apply_obsidian_card_style(panel: PanelContainer, bg_col: Color, border_col: Color) -> void:
	# Клонируем текущий StyleBoxFlat, чтобы сохранить ОРИГИНАЛЬНЫЕ content_margin и избежать дёрганья!
	var cur_sb := panel.get_theme_stylebox("panel")
	var sb: StyleBoxFlat
	if cur_sb is StyleBoxFlat:
		sb = (cur_sb as StyleBoxFlat).duplicate() as StyleBoxFlat
	else:
		sb = StyleBoxFlat.new()
		sb.content_margin_left = 6
		sb.content_margin_right = 6
		sb.content_margin_top = 6
		sb.content_margin_bottom = 6
	sb.bg_color = bg_col
	sb.border_color = border_col
	sb.set_border_width_all(1)
	sb.border_width_bottom = 3
	sb.set_corner_radius_all(11)
	sb.shadow_color = Color(0.0, 0.0, 0.0, 0.44)
	sb.shadow_size = 8
	panel.add_theme_stylebox_override("panel", sb)

	var name_lbl := panel.find_child("NameLabel", true, false) as Label
	if name_lbl != null:
		name_lbl.add_theme_font_override("font", ThemeOA.get_font(true))
		name_lbl.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.92))
		name_lbl.add_theme_constant_override("shadow_offset_y", 1)
	var hp_lbl := panel.find_child("HPLabel", true, false) as Label
	if hp_lbl != null:
		hp_lbl.add_theme_font_override("font", ThemeOA.get_font(true))
		hp_lbl.add_theme_color_override("font_color", Color(0.95, 0.96, 0.98))
		hp_lbl.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.90))
		hp_lbl.add_theme_constant_override("shadow_offset_y", 1)

	var info_btn := panel.find_child("InfoButton", true, false) as Button
	if info_btn != null and info_btn.custom_minimum_size.y > 4.0:
		info_btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		info_btn.custom_minimum_size = Vector2(
			maxf(40.0, info_btn.custom_minimum_size.x - 4.0),
			maxf(16.0, info_btn.custom_minimum_size.y - 2.0)
		)
