extends Node

func _ready() -> void:
	print("\n========================================================")
	print("  ЗАПУСК АВТОТЕСТОВ РЕДИЗАЙНА МЕНЮ «ПЕРСОНАЖИ»")
	print("========================================================\n")

	TeamConfig.reset()

	var menu: Node = load("res://scenes/main_menu/main_menu.tscn").instantiate()
	add_child(menu)
	await get_tree().process_frame
	await get_tree().process_frame

	menu._show_screen("characters")
	await get_tree().process_frame

	# 1. Проверка структуры: 5 вкладок и 5 секций
	assert(menu.char_tab_btns.size() == 5, "Must have exactly 5 character section tabs")
	assert(menu.char_sec_stats != null and is_instance_valid(menu.char_sec_stats), "Stats section must exist")
	assert(menu.char_sec_cone != null and is_instance_valid(menu.char_sec_cone), "Light cone section must exist")
	assert(menu.char_sec_relics != null and is_instance_valid(menu.char_sec_relics), "Relics section must exist")
	assert(menu.char_sec_traces != null and is_instance_valid(menu.char_sec_traces), "Traces section must exist")
	assert(menu.char_sec_eidolons != null and is_instance_valid(menu.char_sec_eidolons), "Eidolons section must exist")

	for i in range(5):
		menu._switch_char_section(i)
		assert(menu._char_current_tab == i, "Active tab index should be %d" % i)
		assert(menu.char_sec_stats.visible == (i == 0), "Stats section visibility mismatch for tab %d" % i)
		assert(menu.char_sec_cone.visible == (i == 1), "Cone section visibility mismatch for tab %d" % i)
		assert(menu.char_sec_relics.visible == (i == 2), "Relics section visibility mismatch for tab %d" % i)
		assert(menu.char_sec_traces.visible == (i == 3), "Traces section visibility mismatch for tab %d" % i)
		assert(menu.char_sec_eidolons.visible == (i == 4), "Eidolons section visibility mismatch for tab %d" % i)
	print("  [PASS] test_1_five_sections_and_tab_switching")

	# 2. Проверка ростера и портретов с зумом лица
	assert(menu.char_build_roster_container != null, "Roster container must exist")
	assert(menu.char_build_roster_container.get_child_count() > 0, "Roster must contain character cards")
	
	# Проверяем портрет с приближением к лицу для персонажа со сплеш-артом (например, vika или rimes)
	var face_panel: Panel = menu._create_roster_face_portrait("rimes", 270, 72)
	assert(face_panel != null, "Face panel must be created")
	assert(face_panel.clip_contents == true, "Face panel must clip contents to frame face")
	var tex_rect: TextureRect = face_panel.get_node_or_null("RosterFaceTex")
	assert(tex_rect != null, "RosterFaceTex must exist in portrait panel")
	assert(tex_rect.texture != null, "Roster face texture must be loaded")
	assert(tex_rect.size.x > 52.0 and tex_rect.size.y > 52.0, "Texture must be zoomed into the face")
	print("  [PASS] test_2_roster_face_portrait_zoomed")

	# 3. Переключение персонажа в ростере
	menu._select_char_for_build("vika")
	assert(menu.selected_char_for_build == "vika", "Selected character should be vika")
	menu._switch_char_section(0)
	var hero_name_str: String = menu.char_stats_splash_name_lbl.text if menu.char_stats_splash_rect.visible else menu.char_stats_fallback_name_lbl.text
	assert("Вика" in hero_name_str, "Hero name on stats tab should match Vika")

	# Проверяем персонажа со сплеш-артом: чистый не затемненный арт и опущенный кадр
	menu._select_char_for_build("rimes")
	assert(menu.char_stats_splash_rect.visible == true, "Rimes must display splash rect")
	assert(menu.char_stats_splash_rect.modulate == Color(1.0, 1.0, 1.0, 1.0), "Splash art must not be dimmed/darkened")
	assert(menu.char_stats_splash_rect.offset_top > 0.0, "Splash art frame must be shifted lower down")
	assert(menu.char_stats_splash_name_lbl.text == "Раймс", "Hero name should be Rimes")
	print("  [PASS] test_3_character_selection_and_stats_tab")

	# 4. Расчет характеристик в реальном времени
	var base_calc: Dictionary = menu._calculate_realtime_character_stats("vika")
	assert(base_calc.has("total_hp") and base_calc["total_hp"] > 0, "Realtime stats must contain valid HP")
	assert(base_calc.has("total_atk") and base_calc["total_atk"] > 0, "Realtime stats must contain valid ATK")
	assert(base_calc.has("total_def") and base_calc["total_def"] > 0, "Realtime stats must contain valid DEF")
	assert(base_calc.has("total_spd") and base_calc["total_spd"] > 0, "Realtime stats must contain valid SPD")
	assert(base_calc.has("total_cr") and base_calc.has("total_cd"), "Realtime stats must contain Crit stats")
	print("  [PASS] test_4_realtime_stats_calculation")

	# 5. Вкладка «Световой конус»
	menu._switch_char_section(1)
	assert(menu.btn_choose_light_cone != null and is_instance_valid(menu.btn_choose_light_cone), "Choose cone button must exist")
	assert(menu.char_cone_title_lbl != null and is_instance_valid(menu.char_cone_title_lbl), "Cone title label must exist")
	print("  [PASS] test_5_light_cone_tab_widgets")

	# 6. Вкладка «Реликвии» — 6 слотов и панель сет-бонусов
	menu._switch_char_section(2)
	assert(menu.char_equipped_relics_container != null, "Equipped relics container must exist")
	assert(menu.char_equipped_relics_container.get_child_count() >= 4, "Must contain cavern grid, divider, planar header and planar grid")
	assert(menu.char_active_sets_label != null, "Relic sets sidebar must exist")
	print("  [PASS] test_6_relics_tab_slots_and_sets")

	# 7. Вкладка «Дерево умений и следов»
	menu._switch_char_section(3)
	assert(menu.char_traces_container != null, "Traces container must exist")
	assert(menu.char_trace_nodes_data.size() >= 8, "Must parse at least 8 ability and trace nodes")
	assert(menu.char_trace_node_buttons.size() >= 8, "Must generate buttons for all tree nodes")
	assert(menu.char_trace_detail_desc_box != null, "Detail description box must exist")

	# Проверяем интерактивный клик по ноде в дереве: выбор Сверхспособности
	if menu.char_trace_node_buttons.has("ult"):
		menu.char_trace_node_buttons["ult"].pressed.emit()
		assert(menu.char_trace_selected_node_id == "ult", "Selected node must be 'ult'")
		assert("Сверхспособность" in menu.char_trace_detail_title_lbl.text, "Inspector title must display Ultimate")
		assert(menu.char_trace_detail_desc_box.text.length() > 0, "Inspector description must not be empty")
	print("  [PASS] test_7_traces_and_skills_tab_and_node_selection")

	# 8. Вкладка «Эйдолоны» (с проверкой RichTextLabel и BBCode)
	menu._switch_char_section(4)
	assert(menu.char_eidolons_container != null, "Eidolons container must exist")
	assert(menu.char_eidolons_container.get_child_count() == 6, "Must display all 6 eidolon cards (E1-E6)")
	assert(menu.char_eidolon_level_btns_row != null and menu.char_eidolon_level_btns_row.get_child_count() >= 1, "Must have eidolon rank selector buttons")
	assert(menu.char_eidolon_status_lbl is RichTextLabel, "Status label must be RichTextLabel for BBCode support")
	assert(menu.char_eidolon_status_lbl.bbcode_enabled == true, "BBCode must be enabled to prevent raw color tags")
	print("  [PASS] test_8_eidolons_tab_and_bbcode_formatting")

	# 9. Обучение в меню: шаги 3, 4, 8, 102
	menu.is_menu_tutorial = true

	# Шаг 3: Переход на конусы, блокировка остальных вкладок, указатель на выбор конуса
	menu._run_menu_tut_step(3)
	assert(menu._char_current_tab == 1, "Tutorial step 3 must switch to tab 1 (Light Cone)")
	assert(menu.char_tab_btns[1].disabled == false, "Cone tab button must be enabled")
	assert(menu.char_tab_btns[0].disabled == true, "Stats tab button must be locked in tutorial step 3")
	assert(menu.char_tab_btns[2].disabled == true, "Relics tab button must be locked in tutorial step 3")

	# Шаг 4: Переход на реликвии, блокировка остальных вкладок, указатель на слот головы
	menu._run_menu_tut_step(4)
	assert(menu._char_current_tab == 2, "Tutorial step 4 must switch to tab 2 (Relics)")
	assert(menu.char_tab_btns[2].disabled == false, "Relics tab button must be enabled")
	assert(menu.char_tab_btns[1].disabled == true, "Cone tab button must be locked in tutorial step 4")
	assert(menu.tut_slot_btn_head != null and menu.tut_slot_btn_head.disabled == false, "Head slot button must be enabled")

	# Шаг 8: Сохранение сборки
	menu._run_menu_tut_step(8)
	assert(menu._char_current_tab == 2, "Tutorial step 8 must remain on relics tab")
	assert(menu.btn_save_char_build != null and menu.btn_save_char_build.disabled == false, "Save build button must be enabled")

	# Шаг 102: Разблокировка вкладок и указатель на выход в меню
	menu._run_menu_tut_step(102)
	for b in menu.char_tab_btns:
		assert(b.disabled == false, "All tabs must be unlocked after saving build (step 102)")
	assert(menu.btn_char_back != null and menu.btn_char_back.disabled == false, "Back button must be enabled")
	print("  [PASS] test_9_menu_tutorial_tab_integration")

	print("\n--------------------------------------------------------")
	print("  РЕЗУЛЬТАТ: Все 9 тестов меню успешно пройдены!")
	print("========================================================\n")

	get_tree().quit(0)
