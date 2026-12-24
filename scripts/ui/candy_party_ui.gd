class_name CandyPartyUI
extends RefCounted

## Чистый и понятный UI боевого события «Конфетная вечеринка Сары».
## - Чёткий акцент на основных наградах (B, A, S — главная цель 15/15).
## - S+ и SSS+ вынесены как необязательный бонус за рекорды.
## - Все награды забираются вручную кнопкой «Забрать».

const CandyPartyManager = preload("res://scripts/combat/candy_party_manager.gd")
const CharacterRegistry = preload("res://scripts/data/character_registry.gd")

static var _selected_stage: int = 1

static func build_event_content(container: VBoxContainer, main_menu_ref: Control) -> void:
	if container == null:
		return
	for c in container.get_children():
		c.queue_free()

	CandyPartyManager.ensure_data_initialized()

	# 1. Компактная спокойная шапка события
	var header := PanelContainer.new()
	var h_sb := StyleBoxFlat.new()
	h_sb.bg_color = Color(0.11, 0.07, 0.14, 0.92)
	h_sb.border_color = Color(0.95, 0.45, 0.75, 0.45)
	h_sb.border_width_bottom = 2
	h_sb.set_corner_radius_all(10)
	h_sb.content_margin_left = 16
	h_sb.content_margin_right = 16
	h_sb.content_margin_top = 10
	h_sb.content_margin_bottom = 10
	header.add_theme_stylebox_override("panel", h_sb)
	container.add_child(header)

	var header_hbox := HBoxContainer.new()
	header_hbox.add_theme_constant_override("separation", 14)
	header.add_child(header_hbox)

	var avatar_wrap := PanelContainer.new()
	avatar_wrap.custom_minimum_size = Vector2(60, 60)
	avatar_wrap.clip_contents = true
	var av_sb := StyleBoxFlat.new()
	av_sb.bg_color = Color(0.20, 0.08, 0.22, 1.0)
	av_sb.border_color = Color(1.0, 0.65, 0.85, 0.70)
	av_sb.set_border_width_all(1)
	av_sb.set_corner_radius_all(10)
	avatar_wrap.add_theme_stylebox_override("panel", av_sb)
	header_hbox.add_child(avatar_wrap)

	var sara_tex: Texture2D = CharacterRegistry.get_character_splash("sara")
	if sara_tex != null:
		var tr := TextureRect.new()
		tr.texture = sara_tex
		tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		tr.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		avatar_wrap.add_child(tr)

	var h_txt := VBoxContainer.new()
	h_txt.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h_txt.alignment = BoxContainer.ALIGNMENT_CENTER
	h_txt.add_theme_constant_override("separation", 3)
	header_hbox.add_child(h_txt)

	var title_lbl := Label.new()
	title_lbl.text = "🍬 Конфетная вечеринка Сары"
	title_lbl.add_theme_font_size_override("font_size", 21)
	title_lbl.add_theme_color_override("font_color", Color(1.0, 0.84, 0.94))
	h_txt.add_child(title_lbl)

	var sub_lbl := Label.new()
	sub_lbl.text = "5 испытаний (сложность 70–80) • Лимит: 12 циклов • Главная цель: оценки B, A и S!"
	sub_lbl.add_theme_font_size_override("font_size", 12)
	sub_lbl.add_theme_color_override("font_color", Color(0.76, 0.80, 0.90))
	h_txt.add_child(sub_lbl)

	# Счётчик основных целей (B, A, S = 15/15)
	var prog_v := VBoxContainer.new()
	prog_v.alignment = BoxContainer.ALIGNMENT_CENTER
	header_hbox.add_child(prog_v)
	var main_cnt := CandyPartyManager.get_main_claimed_count()
	var prog_lbl := Label.new()
	prog_lbl.text = "🏆 %d / 15" % main_cnt
	prog_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	prog_lbl.add_theme_font_size_override("font_size", 19)
	prog_lbl.add_theme_color_override("font_color", Color(0.45, 1.0, 0.65) if main_cnt >= 15 else Color(1.0, 0.86, 0.42))
	prog_v.add_child(prog_lbl)
	var prog_sub := Label.new()
	prog_sub.text = "основных наград (B / A / S)"
	prog_sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	prog_sub.add_theme_font_size_override("font_size", 11)
	prog_sub.add_theme_color_override("font_color", Color(0.66, 0.70, 0.80))
	prog_v.add_child(prog_sub)

	# 2. 2-колоночная область: слева кнопки этапов, справа подробности и награды
	var body_hbox := HBoxContainer.new()
	body_hbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body_hbox.add_theme_constant_override("separation", 16)
	container.add_child(body_hbox)

	var left_col := VBoxContainer.new()
	left_col.custom_minimum_size = Vector2(265, 0)
	left_col.size_flags_vertical = Control.SIZE_EXPAND_FILL
	left_col.add_theme_constant_override("separation", 8)
	body_hbox.add_child(left_col)

	var left_hint := Label.new()
	left_hint.text = "ВЫБЕРИТЕ ЭТАП:"
	left_hint.add_theme_font_size_override("font_size", 11)
	left_hint.add_theme_color_override("font_color", Color(0.60, 0.65, 0.76))
	left_col.add_child(left_hint)

	for lvl in range(1, 6):
		var stage_btn := _create_stage_button(lvl, lvl == _selected_stage, func():
			_selected_stage = lvl
			build_event_content(container, main_menu_ref)
		)
		left_col.add_child(stage_btn)

	var right_panel := PanelContainer.new()
	right_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var rp_sb := StyleBoxFlat.new()
	rp_sb.bg_color = Color(0.08, 0.09, 0.14, 0.94)
	rp_sb.border_color = Color(0.24, 0.27, 0.38, 0.70)
	rp_sb.set_border_width_all(1)
	rp_sb.set_corner_radius_all(12)
	rp_sb.content_margin_left = 18
	rp_sb.content_margin_right = 18
	rp_sb.content_margin_top = 14
	rp_sb.content_margin_bottom = 14
	right_panel.add_theme_stylebox_override("panel", rp_sb)
	body_hbox.add_child(right_panel)

	var right_vbox := VBoxContainer.new()
	right_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right_vbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
	right_vbox.add_theme_constant_override("separation", 11)
	right_panel.add_child(right_vbox)

	_build_stage_details(right_vbox, _selected_stage, container, main_menu_ref)

static func _create_stage_button(lvl: int, is_selected: bool, on_select: Callable) -> Button:
	var cfg: Dictionary = CandyPartyManager.LEVEL_CONFIGS[lvl]
	var prog: Dictionary = CandyPartyManager.get_level_progress(lvl)
	var best_rating: String = String(prog.get("best_rating", ""))
	var unclaimed: int = CandyPartyManager.get_unclaimed_count_for_level(lvl)
	var accent: Color = cfg["accent"]

	var btn := Button.new()
	btn.custom_minimum_size = Vector2(0, 68)
	btn.size_flags_vertical = Control.SIZE_EXPAND_FILL
	btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	btn.pressed.connect(on_select)

	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(accent.r * 0.28, accent.g * 0.24, accent.b * 0.30, 0.98) if is_selected else Color(0.13, 0.14, 0.21, 0.95)
	sb.border_color = accent if is_selected else Color(0.32, 0.36, 0.48, 0.85)
	sb.set_border_width_all(2 if is_selected else 1)
	sb.border_width_bottom = 4 if is_selected else 3
	sb.set_corner_radius_all(10)
	btn.add_theme_stylebox_override("normal", sb)

	var sb_h := sb.duplicate() as StyleBoxFlat
	sb_h.bg_color = sb.bg_color.lightened(0.12)
	sb_h.border_color = accent.lightened(0.15)
	btn.add_theme_stylebox_override("hover", sb_h)

	var sb_p := sb.duplicate() as StyleBoxFlat
	sb_p.bg_color = sb.bg_color.darkened(0.08)
	sb_p.border_width_bottom = 1
	btn.add_theme_stylebox_override("pressed", sb_p)

	var hbox := HBoxContainer.new()
	hbox.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	hbox.offset_left = 12
	hbox.offset_right = -12
	hbox.offset_top = 6
	hbox.offset_bottom = -8
	hbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hbox.add_theme_constant_override("separation", 10)
	btn.add_child(hbox)

	var icon_lbl := Label.new()
	icon_lbl.text = String(cfg["icon"])
	icon_lbl.add_theme_font_size_override("font_size", 22)
	icon_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	icon_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hbox.add_child(icon_lbl)

	var txt_v := VBoxContainer.new()
	txt_v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	txt_v.alignment = BoxContainer.ALIGNMENT_CENTER
	txt_v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hbox.add_child(txt_v)

	var l1 := Label.new()
	l1.text = "%s%s%s" % ["▸ " if is_selected else "", String(cfg["title"]), " 🔴" if unclaimed > 0 else ""]
	l1.add_theme_font_size_override("font_size", 13)
	l1.add_theme_color_override("font_color", Color(1.0, 0.98, 1.0) if is_selected else Color(0.86, 0.89, 0.96))
	l1.mouse_filter = Control.MOUSE_FILTER_IGNORE
	txt_v.add_child(l1)

	var l2 := Label.new()
	l2.text = "%s • %d волн" % [String(cfg["archetype"]), int(cfg["waves"])]
	l2.add_theme_font_size_override("font_size", 11)
	l2.add_theme_color_override("font_color", accent.lightened(0.28) if is_selected else Color(0.62, 0.67, 0.78))
	l2.mouse_filter = Control.MOUSE_FILTER_IGNORE
	txt_v.add_child(l2)

	var rank_lbl := Label.new()
	rank_lbl.text = best_rating if not best_rating.is_empty() else "—"
	rank_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	rank_lbl.add_theme_font_size_override("font_size", 16 if not best_rating.is_empty() else 13)
	rank_lbl.add_theme_color_override("font_color", CandyPartyManager.get_rating_color(best_rating))
	rank_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hbox.add_child(rank_lbl)

	return btn

static func _notify_menu_claimed(container: VBoxContainer, main_menu_ref: Control) -> void:
	if main_menu_ref != null:
		if main_menu_ref.has_method("_refresh_currency_labels"):
			main_menu_ref._refresh_currency_labels()
		if main_menu_ref.has_method("_update_coins_display"):
			main_menu_ref._update_coins_display()
		if main_menu_ref.has_method("_play_sfx"):
			main_menu_ref._play_sfx("claim")
		if main_menu_ref.has_method("_refresh_events_screen"):
			main_menu_ref._refresh_events_screen()
	build_event_content(container, main_menu_ref)

static func _build_stage_details(detail_vbox: VBoxContainer, lvl: int, root_container: VBoxContainer, main_menu_ref: Control) -> void:
	var cfg: Dictionary = CandyPartyManager.LEVEL_CONFIGS[lvl]
	var prog: Dictionary = CandyPartyManager.get_level_progress(lvl)
	var accent: Color = cfg["accent"]
	var best_rating: String = String(prog.get("best_rating", ""))
	var best_cycles: int = int(prog.get("best_cycles", 99))

	# Заголовок этапа + рекорд
	var top_row := HBoxContainer.new()
	top_row.add_theme_constant_override("separation", 10)
	detail_vbox.add_child(top_row)

	var title_col := VBoxContainer.new()
	title_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title_col.add_theme_constant_override("separation", 2)
	top_row.add_child(title_col)

	var h_title := Label.new()
	h_title.text = "%s %s" % [String(cfg["icon"]), String(cfg["title"])]
	h_title.add_theme_font_size_override("font_size", 19)
	h_title.add_theme_color_override("font_color", accent.lightened(0.28))
	title_col.add_child(h_title)

	var h_sub := Label.new()
	h_sub.text = "%s  •  %s" % [String(cfg["difficulty"]), String(cfg["enemies_preview"])]
	h_sub.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	h_sub.add_theme_font_size_override("font_size", 12)
	h_sub.add_theme_color_override("font_color", Color(0.72, 0.77, 0.88))
	title_col.add_child(h_sub)

	var rec_lbl := Label.new()
	rec_lbl.text = "Рекорд: %s (%d ц.)" % [best_rating, best_cycles] if not best_rating.is_empty() else "Не пройдено"
	rec_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	rec_lbl.add_theme_font_size_override("font_size", 14)
	rec_lbl.add_theme_color_override("font_color", CandyPartyManager.get_rating_color(best_rating))
	top_row.add_child(rec_lbl)

	# Особенность этапа (спокойный плоский блок с левой полоской)
	var feat_box := PanelContainer.new()
	var fb_sb := StyleBoxFlat.new()
	fb_sb.bg_color = Color(0.05, 0.06, 0.10, 0.78)
	fb_sb.border_color = accent
	fb_sb.border_width_left = 4
	fb_sb.corner_radius_top_right = 8
	fb_sb.corner_radius_bottom_right = 8
	fb_sb.content_margin_left = 14
	fb_sb.content_margin_right = 14
	fb_sb.content_margin_top = 8
	fb_sb.content_margin_bottom = 8
	feat_box.add_theme_stylebox_override("panel", fb_sb)
	detail_vbox.add_child(feat_box)

	var feat_lbl := Label.new()
	feat_lbl.text = String(cfg["feature_full"])
	feat_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	feat_lbl.add_theme_font_size_override("font_size", 12)
	feat_lbl.add_theme_color_override("font_color", Color(0.90, 0.92, 0.98))
	feat_box.add_child(feat_lbl)

	# Пробные персонажи (одна чистая строка)
	var trial_ids := CandyPartyManager.get_trial_char_ids_for_level(lvl)
	var trial_names: Array[String] = []
	for cid in trial_ids:
		var tb := CandyPartyManager.get_trial_build(cid)
		var c_info := CharacterRegistry.get_character(cid)
		trial_names.append("%s (E%d)" % [String(c_info.get("name", cid)), int(tb.get("eidolon", 0))])

	var trial_summary := Label.new()
	if lvl == 5:
		trial_summary.text = "🔴 ПРОБНЫЕ ГЕРОИ (4★ +12): Все 14 героев со всех предыдущих этапов"
	else:
		trial_summary.text = "🔴 ПРОБНЫЕ ГЕРОИ (4★ +12): " + "  •  ".join(trial_names)
	trial_summary.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	trial_summary.add_theme_font_size_override("font_size", 12)
	trial_summary.add_theme_color_override("font_color", Color(1.0, 0.72, 0.74))
	detail_vbox.add_child(trial_summary)

	# ==========================================================================
	# ОСНОВНЫЕ НАГРАДЫ: B, A, S (крупно, заметно, главная цель этапа 3/3)
	# ==========================================================================
	var main_done := 0
	for tn in ["B", "A", "S"]:
		if CandyPartyManager.is_tier_claimed(lvl, tn):
			main_done += 1

	var main_hdr := HBoxContainer.new()
	detail_vbox.add_child(main_hdr)

	var main_title := Label.new()
	main_title.text = "⭐ ОСНОВНЫЕ НАГРАДЫ ЭТАПА — B / A / S (%d из 3)" % main_done
	main_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	main_title.add_theme_font_size_override("font_size", 13)
	main_title.add_theme_color_override("font_color", Color(1.0, 0.88, 0.45))
	main_hdr.add_child(main_title)

	var unclaimed_cnt := CandyPartyManager.get_unclaimed_count_for_level(lvl)
	if unclaimed_cnt > 0:
		var btn_all := Button.new()
		btn_all.text = "🎁 Забрать все (%d)" % unclaimed_cnt
		btn_all.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		btn_all.add_theme_font_size_override("font_size", 12)
		var ba_sb := StyleBoxFlat.new()
		ba_sb.bg_color = Color(0.18, 0.56, 0.28, 1.0)
		ba_sb.border_color = Color(0.50, 1.0, 0.65, 1.0)
		ba_sb.set_border_width_all(1)
		ba_sb.border_width_bottom = 3
		ba_sb.set_corner_radius_all(8)
		ba_sb.content_margin_left = 12
		ba_sb.content_margin_right = 12
		ba_sb.content_margin_top = 4
		ba_sb.content_margin_bottom = 4
		btn_all.add_theme_stylebox_override("normal", ba_sb)
		btn_all.pressed.connect(func():
			CandyPartyManager.claim_all_available_for_level(lvl)
			_notify_menu_claimed(root_container, main_menu_ref)
		)
		main_hdr.add_child(btn_all)

	var main_hbox := HBoxContainer.new()
	main_hbox.add_theme_constant_override("separation", 10)
	detail_vbox.add_child(main_hbox)

	for tier_name in ["B", "A", "S"]:
		main_hbox.add_child(_create_reward_card(lvl, tier_name, true, root_container, main_menu_ref))

	# ==========================================================================
	# ДОП. БОНУС ЗА РЕКОРД: S+, SSS+ (спокойно, компактно, необязательно)
	# ==========================================================================
	var bonus_lbl := Label.new()
	bonus_lbl.text = "Дополнительный бонус для мастеров (необязательно для закрытия этапа):"
	bonus_lbl.add_theme_font_size_override("font_size", 11)
	bonus_lbl.add_theme_color_override("font_color", Color(0.58, 0.62, 0.72))
	detail_vbox.add_child(bonus_lbl)

	var bonus_hbox := HBoxContainer.new()
	bonus_hbox.add_theme_constant_override("separation", 8)
	detail_vbox.add_child(bonus_hbox)

	for tier_name in ["S+", "SSS+"]:
		bonus_hbox.add_child(_create_reward_card(lvl, tier_name, false, root_container, main_menu_ref))

	var spacer := Control.new()
	spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	detail_vbox.add_child(spacer)

	# ЕДИНСТВЕННАЯ ГЛАВНАЯ КНОПКА БОЯ
	var btn_start := Button.new()
	btn_start.custom_minimum_size = Vector2(0, 52)
	btn_start.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	btn_start.text = "▶  ИГРАТЬ — ВЫБРАТЬ ОТРЯД (%s)" % String(cfg["title"])
	btn_start.add_theme_font_size_override("font_size", 16)
	btn_start.add_theme_color_override("font_color", Color(1.0, 1.0, 1.0))

	var go_sb := StyleBoxFlat.new()
	go_sb.bg_color = Color(accent.r * 0.72, accent.g * 0.42, accent.b * 0.62, 1.0)
	go_sb.border_color = accent.lightened(0.35)
	go_sb.set_border_width_all(2)
	go_sb.border_width_bottom = 5
	go_sb.set_corner_radius_all(12)
	btn_start.add_theme_stylebox_override("normal", go_sb)

	var go_h := go_sb.duplicate() as StyleBoxFlat
	go_h.bg_color = go_sb.bg_color.lightened(0.16)
	btn_start.add_theme_stylebox_override("hover", go_h)

	var go_p := go_sb.duplicate() as StyleBoxFlat
	go_p.bg_color = go_sb.bg_color.darkened(0.10)
	go_p.border_width_bottom = 2
	btn_start.add_theme_stylebox_override("pressed", go_p)

	btn_start.pressed.connect(func():
		if main_menu_ref != null and main_menu_ref.has_method("_open_candy_party_team_setup"):
			main_menu_ref._open_candy_party_team_setup(lvl)
	)
	detail_vbox.add_child(btn_start)

static func _create_reward_card(lvl: int, tier_name: String, is_main: bool, root_container: VBoxContainer, main_menu_ref: Control) -> PanelContainer:
	var r_info: Dictionary = CandyPartyManager.RATING_REWARDS[tier_name]
	var unlocked: bool = CandyPartyManager.is_tier_unlocked(lvl, tier_name)
	var claimed: bool = CandyPartyManager.is_tier_claimed(lvl, tier_name)
	var r_col: Color = CandyPartyManager.get_rating_color(tier_name)

	var card := PanelContainer.new()
	card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var sb := StyleBoxFlat.new()
	if claimed:
		sb.bg_color = Color(0.08, 0.16, 0.11, 0.85)
		sb.border_color = Color(0.32, 0.78, 0.48, 0.55)
	elif unlocked:
		sb.bg_color = Color(0.18, 0.14, 0.08, 0.95) if is_main else Color(0.14, 0.11, 0.16, 0.92)
		sb.border_color = Color(1.0, 0.85, 0.30, 0.95)
	else:
		sb.bg_color = Color(0.07, 0.08, 0.13, 0.92) if is_main else Color(0.05, 0.06, 0.09, 0.70)
		sb.border_color = Color(r_col.r, r_col.g, r_col.b, 0.55) if is_main else Color(0.22, 0.24, 0.32, 0.35)
	sb.set_border_width_all(2 if (is_main or unlocked) else 1)
	sb.set_corner_radius_all(8)
	sb.content_margin_left = 10 if is_main else 8
	sb.content_margin_right = 10 if is_main else 8
	sb.content_margin_top = 8 if is_main else 5
	sb.content_margin_bottom = 8 if is_main else 5
	card.add_theme_stylebox_override("panel", sb)

	var v := VBoxContainer.new()
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_theme_constant_override("separation", 4 if is_main else 2)
	card.add_child(v)

	var top_h := HBoxContainer.new()
	top_h.alignment = BoxContainer.ALIGNMENT_CENTER
	top_h.add_theme_constant_override("separation", 6)
	v.add_child(top_h)

	var tl := Label.new()
	tl.text = "Оценка %s (%s)" % [tier_name, String(r_info["label"])] if is_main else "%s (%s)" % [tier_name, String(r_info["label"])]
	tl.add_theme_font_size_override("font_size", 14 if is_main else 11)
	tl.add_theme_color_override("font_color", r_col if is_main else r_col.darkened(0.15))
	top_h.add_child(tl)

	var parts: Array[String] = []
	if int(r_info["shine"]) > 0:
		parts.append("+%d ✨ Блеска" % int(r_info["shine"]) if is_main else "+%d ✨" % int(r_info["shine"]))
	if int(r_info["coins"]) > 0:
		parts.append("+%d 💰" % int(r_info["coins"]))
	if int(r_info["relic_shards"]) > 0:
		parts.append("+%d 💎" % int(r_info["relic_shards"]))
	var rl := Label.new()
	rl.text = "  •  ".join(parts)
	rl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	rl.add_theme_font_size_override("font_size", 13 if is_main else 11)
	rl.add_theme_color_override("font_color", Color(1.0, 0.96, 0.80) if is_main else Color(0.76, 0.76, 0.82))
	v.add_child(rl)

	if claimed:
		var done_l := Label.new()
		done_l.text = "✅ Получено"
		done_l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		done_l.add_theme_font_size_override("font_size", 12 if is_main else 10)
		done_l.add_theme_color_override("font_color", Color(0.45, 0.95, 0.58))
		v.add_child(done_l)
	elif unlocked:
		var btn_claim := Button.new()
		btn_claim.text = "🎁 Забрать"
		btn_claim.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		btn_claim.custom_minimum_size = Vector2(0, 30 if is_main else 24)
		btn_claim.add_theme_font_size_override("font_size", 12 if is_main else 11)
		var bc_sb := StyleBoxFlat.new()
		bc_sb.bg_color = Color(0.20, 0.62, 0.30, 1.0)
		bc_sb.border_color = Color(0.55, 1.0, 0.65, 1.0)
		bc_sb.set_border_width_all(1)
		bc_sb.border_width_bottom = 3
		bc_sb.set_corner_radius_all(6)
		btn_claim.add_theme_stylebox_override("normal", bc_sb)
		var bc_h := bc_sb.duplicate() as StyleBoxFlat
		bc_h.bg_color = bc_sb.bg_color.lightened(0.15)
		btn_claim.add_theme_stylebox_override("hover", bc_h)
		btn_claim.pressed.connect(func():
			CandyPartyManager.claim_tier_reward(lvl, tier_name)
			_notify_menu_claimed(root_container, main_menu_ref)
		)
		v.add_child(btn_claim)
	else:
		var lock_l := Label.new()
		lock_l.text = "🔒 Закройте на %s" % tier_name if is_main else "🔒 Бонус"
		lock_l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		lock_l.add_theme_font_size_override("font_size", 11 if is_main else 10)
		lock_l.add_theme_color_override("font_color", Color(0.52, 0.56, 0.66))
		v.add_child(lock_l)

	return card

static func refresh_event_content(container: VBoxContainer, main_menu_ref: Control) -> void:
	build_event_content(container, main_menu_ref)

static func create_trial_roster_card(char_id: String, on_click: Callable) -> Button:
	var c_data := CharacterRegistry.get_character(char_id)
	if c_data.is_empty():
		return null
	var tb := CandyPartyManager.get_trial_build(char_id)

	var btn := Button.new()
	btn.custom_minimum_size = Vector2(170, 195)
	btn.clip_contents = true
	btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	btn.pressed.connect(on_click)

	var card_sb := StyleBoxFlat.new()
	card_sb.bg_color = Color(0.16, 0.07, 0.11, 0.95)
	card_sb.border_color = Color(0.95, 0.22, 0.26, 0.95)
	card_sb.set_border_width_all(2)
	card_sb.border_width_bottom = 4
	card_sb.set_corner_radius_all(10)
	btn.add_theme_stylebox_override("normal", card_sb)
	var card_h := card_sb.duplicate() as StyleBoxFlat
	card_h.border_color = Color(1.0, 0.45, 0.48, 1.0)
	card_h.bg_color = Color(0.22, 0.09, 0.14, 0.98)
	btn.add_theme_stylebox_override("hover", card_h)

	var splash_tex: Texture2D = CharacterRegistry.get_character_splash(char_id)
	if splash_tex != null:
		var splash_rect := TextureRect.new()
		splash_rect.texture = splash_tex
		splash_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		splash_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		splash_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
		splash_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		splash_rect.modulate = Color(0.45, 0.32, 0.36, 0.45)
		splash_rect.z_index = 0
		btn.add_child(splash_rect)

	var vbox := VBoxContainer.new()
	vbox.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	vbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vbox.add_theme_constant_override("separation", 3)
	vbox.z_index = 1
	btn.add_child(vbox)

	var trial_badge := PanelContainer.new()
	trial_badge.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	trial_badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var tb_sb := StyleBoxFlat.new()
	tb_sb.bg_color = Color(0.85, 0.12, 0.16, 0.96)
	tb_sb.set_corner_radius_all(5)
	tb_sb.content_margin_left = 8
	tb_sb.content_margin_right = 8
	tb_sb.content_margin_top = 2
	tb_sb.content_margin_bottom = 2
	trial_badge.add_theme_stylebox_override("panel", tb_sb)
	var tb_lbl := Label.new()
	tb_lbl.text = "ПРОБНЫЙ"
	tb_lbl.add_theme_font_size_override("font_size", 11)
	tb_lbl.add_theme_color_override("font_color", Color(1.0, 0.98, 0.98))
	tb_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	trial_badge.add_child(tb_lbl)
	vbox.add_child(trial_badge)

	var elem_lbl := Label.new()
	elem_lbl.text = CombatConstants.get_element_label(c_data.element)
	elem_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	elem_lbl.add_theme_font_size_override("font_size", 13)
	elem_lbl.add_theme_color_override("font_color", CombatConstants.get_element_color(c_data.element))
	elem_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vbox.add_child(elem_lbl)

	var name_lbl := Label.new()
	name_lbl.text = c_data.name
	name_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	name_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	name_lbl.custom_minimum_size = Vector2(154, 0)
	name_lbl.add_theme_font_size_override("font_size", 13)
	name_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vbox.add_child(name_lbl)

	var e_lbl := Label.new()
	e_lbl.text = "★ E%d • Рел. 4★ +12" % int(tb.get("eidolon", 0))
	e_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	e_lbl.add_theme_font_size_override("font_size", 11)
	e_lbl.add_theme_color_override("font_color", Color(1.0, 0.85, 0.35))
	e_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vbox.add_child(e_lbl)

	var add_lbl := Label.new()
	add_lbl.text = "+ Взять пробного"
	add_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_lbl.add_theme_font_size_override("font_size", 11)
	add_lbl.add_theme_color_override("font_color", Color(1.0, 0.55, 0.60))
	add_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vbox.add_child(add_lbl)

	return btn
