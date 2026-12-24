class_name AnomalyEidolonPicker
extends RefCounted

## Модальный выбор Эйдолона на одного из имеющихся 5★ персонажей (награда 4.000.000 очков Симуляции Аномалий • Вельзевул)

static func _find_character_data(char_id: String) -> Dictionary:
	for entry in CharacterRegistry.get_available_characters():
		if String(entry.get("id", "")) == char_id:
			return entry
	return {}


static func get_eligible_5star_characters() -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for char_id_var in TeamConfig.unlocked_characters:
		var char_id: String = String(char_id_var)
		var data: Dictionary = _find_character_data(char_id)
		if data.is_empty():
			continue
		var rarity: int = int(data.get("rarity", 4))
		if rarity < 5:
			continue
		var cur_e: int = TeamConfig.get_unlocked_eidolon(char_id)
		result.append({
			"id": char_id,
			"name": String(data.get("name", char_id)),
			"eidolon": cur_e,
			"can_upgrade": cur_e < 6,
		})
	result.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		if bool(a.can_upgrade) != bool(b.can_upgrade):
			return bool(a.can_upgrade)
		return String(a.name) < String(b.name)
	)
	return result


static func claim_eidolon_for_character(char_id: String, task_id: String = "beel_4m_score") -> Dictionary:
	if TeamConfig.is_anomaly_task_claimed(task_id):
		return {"ok": false, "reason": "already_claimed"}
	if TeamConfig.get_anomaly_high_score("beelzebub") < 4000000:
		return {"ok": false, "reason": "score_too_low"}
	if not (char_id in TeamConfig.unlocked_characters):
		return {"ok": false, "reason": "not_owned"}
	var data: Dictionary = _find_character_data(char_id)
	if data.is_empty():
		return {"ok": false, "reason": "unknown_character"}
	if int(data.get("rarity", 4)) < 5:
		return {"ok": false, "reason": "not_5_star"}
	var cur_e: int = TeamConfig.get_unlocked_eidolon(char_id)
	if cur_e >= 6:
		return {"ok": false, "reason": "max_eidolon"}

	var new_e: int = cur_e + 1
	TeamConfig.set_unlocked_eidolon(char_id, new_e)
	TeamConfig.claim_anomaly_task(task_id)
	TeamConfig.save_game()
	return {
		"ok": true,
		"char_id": char_id,
		"name": String(data.get("name", char_id)),
		"old_eidolon": cur_e,
		"new_eidolon": new_e,
	}


static func show_modal(parent: Node, task_id: String, on_claimed: Callable) -> Control:
	var overlay := ColorRect.new()
	overlay.color = Color(0.0, 0.0, 0.0, 0.88)
	overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay.z_index = 220
	parent.add_child(overlay)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay.add_child(center)

	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(740, 560)
	var p_sb := StyleBoxFlat.new()
	p_sb.bg_color = Color(0.08, 0.09, 0.15, 0.98)
	p_sb.border_color = Color(0.95, 0.72, 0.25, 0.95)
	p_sb.set_border_width_all(2)
	p_sb.set_corner_radius_all(14)
	p_sb.set_content_margin_all(20)
	panel.add_theme_stylebox_override("panel", p_sb)
	center.add_child(panel)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 12)
	panel.add_child(vbox)

	var title := Label.new()
	title.text = "🌟 Выбор Эйдолона 5★ персонажа (Награда: 4.000.000 очков)"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 19)
	title.add_theme_color_override("font_color", Color(1.0, 0.88, 0.42))
	vbox.add_child(title)

	var sub := Label.new()
	sub.text = "Выберите одного из ваших 5★ / 5★+ персонажей, чтобы повысить его уровень Эйдолона на +1."
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sub.add_theme_font_size_override("font_size", 13)
	sub.add_theme_color_override("font_color", Color(0.75, 0.82, 0.94))
	vbox.add_child(sub)

	vbox.add_child(HSeparator.new())

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vbox.add_child(scroll)

	var grid := GridContainer.new()
	grid.columns = 2
	grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	grid.add_theme_constant_override("h_separation", 10)
	grid.add_theme_constant_override("v_separation", 10)
	scroll.add_child(grid)

	var candidates := get_eligible_5star_characters()
	if candidates.is_empty():
		var empty_lbl := Label.new()
		empty_lbl.text = "У вас пока нет разблокированных 5★ персонажей."
		empty_lbl.add_theme_font_size_override("font_size", 14)
		empty_lbl.add_theme_color_override("font_color", Color(0.95, 0.55, 0.55))
		grid.add_child(empty_lbl)
	else:
		for item in candidates:
			var cid: String = String(item.id)
			var cname: String = String(item.name)
			var cur_e: int = int(item.eidolon)
			var can_up: bool = bool(item.can_upgrade)

			var btn := Button.new()
			btn.custom_minimum_size = Vector2(320, 56)
			btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			btn.add_theme_font_size_override("font_size", 14)
			if can_up:
				btn.text = "★ %s   (E%d → E%d)" % [cname, cur_e, cur_e + 1]
				var sb := StyleBoxFlat.new()
				sb.bg_color = Color(0.14, 0.16, 0.25, 0.95)
				sb.border_color = Color(0.92, 0.72, 0.30, 0.85)
				sb.set_border_width_all(1)
				sb.set_corner_radius_all(8)
				btn.add_theme_stylebox_override("normal", sb)
				var sb_h := sb.duplicate()
				sb_h.bg_color = Color(0.24, 0.26, 0.38, 1.0)
				sb_h.border_color = Color(1.0, 0.86, 0.42, 1.0)
				btn.add_theme_stylebox_override("hover", sb_h)
				btn.add_theme_color_override("font_color", Color(1.0, 0.95, 0.82))
				btn.pressed.connect(func():
					var res := claim_eidolon_for_character(cid, task_id)
					overlay.queue_free()
					if on_claimed.is_valid():
						on_claimed.call(res)
				)
			else:
				btn.text = "★ %s   (E6 МАКС)" % cname
				btn.disabled = true
				var sb_d := StyleBoxFlat.new()
				sb_d.bg_color = Color(0.10, 0.11, 0.14, 0.7)
				sb_d.border_color = Color(0.25, 0.28, 0.35, 0.5)
				sb_d.set_border_width_all(1)
				sb_d.set_corner_radius_all(8)
				btn.add_theme_stylebox_override("disabled", sb_d)
				btn.add_theme_color_override("font_color", Color(0.55, 0.58, 0.66))
			grid.add_child(btn)

	var btn_close := Button.new()
	btn_close.text = "Отмена"
	btn_close.custom_minimum_size = Vector2(180, 40)
	btn_close.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	btn_close.pressed.connect(overlay.queue_free)
	vbox.add_child(btn_close)

	return overlay
