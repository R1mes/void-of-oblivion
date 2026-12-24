extends RefCounted

## Помощник для глубокого визуального редизайна всех под-экранов main_menu.gd
## в едином стиле «Обсидиановый Атлас» (отступы, жирные заголовки с золотой осью,
## скошенные табы, стеклянные карточки, плавные переходы).

const ThemeOA = preload("res://scripts/ui/obsidian_atlas_theme.gd")


static func apply_screen_margins(screen: Control, left: float = 42.0, right: float = 42.0, top: float = 18.0, bottom: float = 18.0) -> void:
	if screen == null or not is_instance_valid(screen):
		return
	screen.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	screen.offset_left = left
	screen.offset_right = -right
	screen.offset_top = top
	screen.offset_bottom = -bottom


static func upgrade_header_label(lbl: Label, accent: Color = ThemeOA.GOLD, font_size: int = 26) -> void:
	if lbl == null or not is_instance_valid(lbl):
		return
	lbl.add_theme_font_override("font", ThemeOA.get_font(true))
	lbl.add_theme_font_size_override("font_size", font_size)
	lbl.add_theme_color_override("font_color", ThemeOA.TEXT_LIGHT)
	lbl.add_theme_color_override("font_shadow_color", Color(accent.r * 0.3, accent.g * 0.25, accent.b * 0.15, 0.5))
	lbl.add_theme_constant_override("shadow_offset_y", 2)


static func insert_gold_divider(screen: VBoxContainer, after_idx: int = 0, accent: Color = ThemeOA.GOLD) -> void:
	if screen == null or not is_instance_valid(screen):
		return
	var line := ColorRect.new()
	line.name = "ObsidianGoldDivider"
	line.custom_minimum_size = Vector2(0, 2)
	line.color = Color(accent.r, accent.g, accent.b, 0.38)
	line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	screen.add_child(line)
	screen.move_child(line, clampi(after_idx + 1, 0, screen.get_child_count() - 1))


static func animate_screen_in(screen: Control) -> void:
	if screen == null or not is_instance_valid(screen):
		return
	screen.modulate.a = 0.0
	var tw := screen.create_tween()
	tw.tween_property(screen, "modulate:a", 1.0, 0.20).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)


static func apply_all_screen_layouts(
	levels_screen: Control,
	relic_farming_screen: Control,
	gacha_screen: Control,
	inventory_screen: Control,
	shop_screen: Control,
	database_screen: Control,
	characters_screen: Control,
	memory_hall_screen: Control,
	events_screen: Control,
	help_screen: Control
) -> void:
	# Добавляем чистые отступы и единый воздух на ВСЕ экраны игры
	for scr in [levels_screen, relic_farming_screen, gacha_screen, inventory_screen, shop_screen, database_screen, characters_screen, memory_hall_screen, events_screen, help_screen]:
		if scr != null and is_instance_valid(scr):
			apply_screen_margins(scr, 44.0, 44.0, 18.0, 18.0)
			if scr is VBoxContainer:
				var vb := scr as VBoxContainer
				if vb.get_child_count() > 0:
					var first := vb.get_child(0)
					if first is Label:
						upgrade_header_label(first as Label, ThemeOA.GOLD, 26)
					else:
						for lbl in first.find_children("*", "Label", true, false):
							var l := lbl as Label
							if l.get_theme_font_size("font_size") >= 20:
								upgrade_header_label(l, ThemeOA.GOLD, 24)
								break
					if vb.get_node_or_null("ObsidianGoldDivider") == null:
						insert_gold_divider(vb, 0, ThemeOA.GOLD)
			ThemeOA.harmonize_subtree(scr)
