extends RefCounted

## Полноценный экспериментальный интерфейс боя «Обсидиановый Тактический HUD»
## (максимально близко к концепту concept_battle_obsidian.gd).
## Активируется ТОЛЬКО при TeamConfig.experimental_battle_ui == true.
## Сохраняет 100% реальной механики боя, все сигналы, сплеш-арты, Духов Памяти,
## Векторы, Зеро, Чистый Вымысел и VFX персонажей/боссов.

const ThemeOA = preload("res://scripts/ui/obsidian_atlas_theme.gd")


static func apply(battle: Control) -> void:
	if battle == null or not is_instance_valid(battle):
		return

	var fb := ThemeOA.get_font(true)
	var fr := ThemeOA.get_font(false)
	battle.theme = ThemeOA.build_global_theme()

	# 1. Живой обсидианово-космический фон (под всеми спецэффектами боссов, Жоана, Мусиенко и Доцевой!)
	if battle.get_node_or_null("ObsidianAtlasBackdrop") == null:
		var backdrop := ThemeOA.build_backdrop(battle)
		backdrop.z_index = -50
		var old_bg := battle.get_node_or_null("Background") as ColorRect
		if old_bg != null:
			old_bg.visible = false

	# 2. Стеклянный верхний бар в точности как в концепте
	var top_bar := battle.get_node_or_null("TopBar") as Control
	if top_bar != null:
		top_bar.offset_left = 16.0
		top_bar.offset_right = -16.0
		top_bar.offset_top = 8.0
		top_bar.offset_bottom = 56.0
		if battle.get_node_or_null("ObsidianTopBarBG") == null:
			var top_bg := Panel.new()
			top_bg.name = "ObsidianTopBarBG"
			top_bg.z_index = 19
			top_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
			top_bg.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
			top_bg.offset_left = 16.0
			top_bg.offset_right = -16.0
			top_bg.offset_top = 8.0
			top_bg.offset_bottom = 56.0
			top_bg.add_theme_stylebox_override(
				"panel",
				ThemeOA.make_panel_style(Color(0.042, 0.048, 0.080, 0.92), Color(0.92, 0.74, 0.34, 0.36), 10, 1, 16, 4)
			)
			battle.add_child(top_bg)
			battle.move_child(top_bg, top_bar.get_index())
		for ch in top_bar.find_children("*", "Button", true, false):
			var b := ch as Button
			ThemeOA.style_tab_button(b, false, ThemeOA.GOLD)
			b.add_theme_font_size_override("font_size", 12)
		for ch in top_bar.find_children("*", "Label", true, false):
			var l := ch as Label
			l.add_theme_font_override("font", fb)

	# 3. Расширенная левая шкала действий (ХОДЫ ↓) в стиле концепта
	var action_bar_panel := battle.get_node_or_null("ActionBarPanel") as PanelContainer
	if action_bar_panel != null:
		action_bar_panel.offset_left = 16.0
		action_bar_panel.offset_top = 66.0
		action_bar_panel.offset_right = 142.0
		action_bar_panel.offset_bottom = -112.0
		var title := action_bar_panel.find_child("ActionBarTitle", true, false) as Label
		if title != null:
			title.text = "ХОДЫ  ↓"
			title.add_theme_font_override("font", fb)
			title.add_theme_color_override("font_color", ThemeOA.GOLD)

	# 4. Просторная центральная арена (поднята чуть выше, чтобы вместить врагов + союзников + Духов Памяти)
	var battlefield := battle.get_node_or_null("Battlefield") as Control
	if battlefield != null:
		battlefield.offset_left = -700.0
		battlefield.offset_right = 760.0
		battlefield.offset_top = -336.0
		battlefield.offset_bottom = 282.0
		for ch in battlefield.find_children("*", "Label", true, false):
			var l := ch as Label
			if l.name in ["EnemiesLabel", "AlliesLabel"]:
				l.add_theme_font_override("font", fb)
				l.add_theme_font_size_override("font_size", 12)
				l.add_theme_color_override("font_color", ThemeOA.GOLD)
				l.text = l.text.to_upper()

	# 5. Компактная нижняя панель умений — МАКСИМАЛЬНО ВНИЗ, плитки как в концепте!
	var action_panel := battle.get_node_or_null("ActionPanel") as PanelContainer
	if action_panel != null:
		action_panel.offset_left = -520.0
		action_panel.offset_right = 520.0
		action_panel.offset_top = -82.0
		action_panel.offset_bottom = -4.0
		var ap_sb := ThemeOA.make_panel_style(Color(0.038, 0.044, 0.076, 0.96), Color(0.92, 0.74, 0.34, 0.42), 14, 1, 18, 8)
		ap_sb.shadow_color = Color(0.0, 0.0, 0.0, 0.58)
		ap_sb.shadow_size = 18
		action_panel.add_theme_stylebox_override("panel", ap_sb)

	for b_info in [
		["%BtnBasic", Color(0.32, 0.88, 0.62)],
		["%BtnEnhancedBasic", Color(0.32, 0.88, 0.62)],
		["%BtnSkill", ThemeOA.ICE],
		["%BtnSkillE", ThemeOA.GOLD],
		["%BtnUlt", ThemeOA.GOLD_BRIGHT],
	]:
		var btn := battle.get_node_or_null(str(b_info[0])) as Button
		if btn != null:
			_style_concept_skill_tile(btn, b_info[1], fb)

	# 6. Панель ОН (SkillPointsPanel) и Лог боя (LogPanel) — в одну линию внизу
	var sp_panel := battle.get_node_or_null("SkillPointsPanel") as PanelContainer
	if sp_panel != null:
		sp_panel.offset_bottom = -6.0
		sp_panel.add_theme_stylebox_override(
			"panel",
			ThemeOA.make_panel_style(Color(0.044, 0.050, 0.084, 0.95), ThemeOA.GOLD, 12, 1, 14, 6)
		)
	var log_panel := battle.get_node_or_null("LogPanel") as PanelContainer
	if log_panel != null:
		log_panel.offset_bottom = -6.0
		log_panel.add_theme_stylebox_override(
			"panel",
			ThemeOA.make_panel_style(Color(0.040, 0.046, 0.078, 0.95), ThemeOA.GOLD_SOFT, 12, 1, 12, 6)
		)
	var skills_panel := battle.get_node_or_null("SkillsPanel") as PanelContainer
	if skills_panel != null:
		skills_panel.add_theme_stylebox_override(
			"panel",
			ThemeOA.make_panel_style(Color(0.036, 0.042, 0.070, 0.98), ThemeOA.GOLD, 16, 1, 20, 16)
		)

	# 7. Полировка всех создаваемых карточек союзников, врагов, Духов Памяти и шкалы действий
	var enemies_c := battle.get_node_or_null("%EnemiesContainer")
	var allies_c := battle.get_node_or_null("%AlliesContainer")
	var action_bar := battle.get_node_or_null("%ActionBar")
	if enemies_c != null:
		enemies_c.child_entered_tree.connect(func(ch: Node):
			(func(): if is_instance_valid(ch): polish_unit_card(ch, false, fb, fr)).call_deferred()
		)
	if allies_c != null:
		allies_c.child_entered_tree.connect(func(ch: Node):
			(func(): if is_instance_valid(ch): polish_unit_card(ch, true, fb, fr)).call_deferred()
		)
	if action_bar != null:
		action_bar.child_entered_tree.connect(func(ch: Node):
			(func(): if is_instance_valid(ch): polish_action_icon(ch, fb)).call_deferred()
		)


static func _style_concept_skill_tile(btn: Button, accent: Color, fb: Font) -> void:
	btn.add_theme_font_override("font", fb)
	btn.add_theme_font_size_override("font_size", 14)
	btn.custom_minimum_size = Vector2(maxf(btn.custom_minimum_size.x, 188.0), 44.0)

	var sb_n := StyleBoxFlat.new()
	sb_n.bg_color = Color(0.062, 0.070, 0.110, 0.95)
	sb_n.border_color = Color(accent.r, accent.g, accent.b, 0.65)
	sb_n.border_width_bottom = 3
	sb_n.border_width_left = 1
	sb_n.border_width_right = 1
	sb_n.border_width_top = 1
	sb_n.set_corner_radius_all(8)
	sb_n.content_margin_left = 14
	sb_n.content_margin_right = 14
	sb_n.content_margin_top = 4
	sb_n.content_margin_bottom = 4

	var sb_h := sb_n.duplicate() as StyleBoxFlat
	sb_h.bg_color = Color(accent.r * 0.24 + 0.06, accent.g * 0.22 + 0.06, accent.b * 0.20 + 0.09, 0.98)
	sb_h.border_color = accent
	sb_h.shadow_color = Color(accent.r, accent.g, accent.b, 0.34)
	sb_h.shadow_size = 12

	var sb_d := sb_n.duplicate() as StyleBoxFlat
	sb_d.bg_color = Color(0.038, 0.042, 0.064, 0.60)
	sb_d.border_color = Color(1, 1, 1, 0.08)
	sb_d.border_width_bottom = 1

	btn.add_theme_stylebox_override("normal", sb_n)
	btn.add_theme_stylebox_override("hover", sb_h)
	btn.add_theme_stylebox_override("pressed", sb_h)
	btn.add_theme_stylebox_override("focus", sb_h)
	btn.add_theme_stylebox_override("disabled", sb_d)
	btn.add_theme_color_override("font_color", ThemeOA.TEXT_LIGHT)
	btn.add_theme_color_override("font_hover_color", accent)
	btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND


static func _make_modern_bar_styles(fill_col: Color, bg_col: Color = Color(0.02, 0.025, 0.045, 0.85)) -> Array[StyleBoxFlat]:
	var bg := StyleBoxFlat.new()
	bg.bg_color = bg_col
	bg.set_corner_radius_all(4)
	var fg := StyleBoxFlat.new()
	fg.bg_color = fill_col
	fg.set_corner_radius_all(4)
	return [bg, fg]


static func polish_unit_card(card: Node, is_ally: bool, fb: Font, fr: Font) -> void:
	if card is PanelContainer:
		var pc := card as PanelContainer
		pc.clip_contents = true
		var sb := pc.get_theme_stylebox("panel")
		if sb is StyleBoxFlat:
			var f := (sb as StyleBoxFlat).duplicate() as StyleBoxFlat
			f.set_corner_radius_all(14)
			f.bg_color = Color(0.048, 0.054, 0.090, 0.92)
			f.shadow_color = Color(0.0, 0.0, 0.0, 0.50)
			f.shadow_size = 14
			f.shadow_offset = Vector2(0, 4)
			pc.add_theme_stylebox_override("panel", f)

	# Современные скруглённые полоски HP / Стойкость / Псевдостойкость / Энергия
	for pb_node in card.find_children("*", "ProgressBar", true, false):
		var pb := pb_node as ProgressBar
		match pb.name:
			"HPBar":
				var st := _make_modern_bar_styles(Color(0.28, 0.88, 0.60) if is_ally else Color(0.94, 0.30, 0.36))
				pb.add_theme_stylebox_override("background", st[0])
				pb.add_theme_stylebox_override("fill", st[1])
				pb.modulate = Color.WHITE
			"TghBar":
				var st := _make_modern_bar_styles(Color(0.95, 0.96, 0.98))
				pb.add_theme_stylebox_override("background", st[0])
				pb.add_theme_stylebox_override("fill", st[1])
				pb.modulate = Color.WHITE
			"ExoTghBar":
				var st := _make_modern_bar_styles(Color(0.98, 0.42, 0.22))
				pb.add_theme_stylebox_override("background", st[0])
				pb.add_theme_stylebox_override("fill", st[1])
				pb.modulate = Color.WHITE
			"EnergyBarOnCard":
				var st := _make_modern_bar_styles(ThemeOA.GOLD)
				pb.add_theme_stylebox_override("background", st[0])
				pb.add_theme_stylebox_override("fill", st[1])

	# Кнопка Сверхспособности на карточке — золотая CTA как в концепте!
	var ult_btn := card.find_child("UltButtonOnCard", true, false) as Button
	if ult_btn != null:
		ThemeOA.style_primary_cta(ult_btn, 0.04)
		ult_btn.add_theme_font_override("font", fb)
		ult_btn.add_theme_color_override("font_color", Color(0.06, 0.05, 0.04))
		ult_btn.add_theme_color_override("font_hover_color", Color(0.06, 0.05, 0.04))

	for lbl_node in card.find_children("*", "Label", true, false):
		var l := lbl_node as Label
		if l.name in ["NameLabel", "HPLabel", "TghLabel"] or l.get_theme_font_size("font_size") >= 13:
			l.add_theme_font_override("font", fb)
		else:
			l.add_theme_font_override("font", fr)


static func polish_action_icon(icon_node: Node, fb: Font) -> void:
	if icon_node is PanelContainer:
		var pc := icon_node as PanelContainer
		pc.clip_contents = true
		var sb := pc.get_theme_stylebox("panel")
		if sb is StyleBoxFlat:
			var f := (sb as StyleBoxFlat).duplicate() as StyleBoxFlat
			f.set_corner_radius_all(8)
			f.shadow_color = Color(0, 0, 0, 0.45)
			f.shadow_size = 8
			pc.add_theme_stylebox_override("panel", f)
	for lbl_node in icon_node.find_children("*", "Label", true, false):
		(lbl_node as Label).add_theme_font_override("font", fb)
