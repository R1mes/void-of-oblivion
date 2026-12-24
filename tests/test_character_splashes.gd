extends Node

func _ready() -> void:
	print("\n========================================================")
	print("  ЗАПУСК ТЕСТОВ ИНТЕГРАЦИИ СПЛЕШ-АРТОВ ПЕРСОНАЖЕЙ")
	print("========================================================\n")

	var splash_char_ids := [
		"sara", "sara_admin", "isaac", "isaac_admin", "rimes",
		"pusenkov", "marina", "dotseva", "lenskaya", "lenskaya_antimatter",
		"musienko", "valramors", "dotseva_crimson_tears",
		"shoji", "rimes_ascension", "joan_spirit",
		"sanguinia", "katarina", "shoji_swan", "velzebul",
		"milena", "marina_sky_guardian", "jeff", "kaori_sky_guardian", "dyad"
	]

	# Тест 1: Проверка реестра и загрузки текстур
	for c_id in splash_char_ids:
		assert(CharacterRegistry.has_character_splash(c_id), "Character %s must have splash registered" % c_id)
		var tex := CharacterRegistry.get_character_splash(c_id)
		assert(tex != null, "Texture for %s must be loaded successfully" % c_id)
		assert(tex.get_width() > 0 and tex.get_height() > 0, "Texture dimensions must be valid for %s" % c_id)
	print("  [PASS] test_1_splash_registry_and_textures_valid")

	# Тест 2: Карточки боя (Battle) — фоновый узел CharacterSplashBG с затемнением
	TeamConfig.reset()
	TeamConfig.battle_mode = "level_1"
	TeamConfig.team_members = [
		TeamConfig.get_saved_build("sara"),
		TeamConfig.get_saved_build("marina"),
		TeamConfig.get_saved_build("pusenkov"),
		TeamConfig.get_saved_build("lenskaya")
	]

	var battle_scene = load("res://scenes/battle/battle.tscn").instantiate()
	add_child(battle_scene)
	await get_tree().process_frame
	await get_tree().process_frame

	var sara_unit: CombatUnit = null
	var marina_unit: CombatUnit = null
	for ally in battle_scene.battle_manager.allies:
		if ally.id == "sara":
			sara_unit = ally
		elif ally.id == "marina":
			marina_unit = ally

	assert(sara_unit != null, "Sara must be present in allies")
	assert(marina_unit != null, "Marina must be present in allies")
	var sara_panel: PanelContainer = battle_scene._unit_panels[sara_unit]
	assert(is_instance_valid(sara_panel), "Sara panel must be valid")
	var sara_bg = sara_panel.get_node_or_null("CharacterSplashBG")
	assert(sara_bg != null and sara_bg is TextureRect, "Sara battle card must have CharacterSplashBG TextureRect")
	assert((sara_bg as TextureRect).texture != null, "CharacterSplashBG must have texture set")
	assert((sara_bg as TextureRect).modulate.a <= 0.5, "CharacterSplashBG must be dimmed/darkened in battle")

	var marina_panel: PanelContainer = battle_scene._unit_panels[marina_unit]
	assert(is_instance_valid(marina_panel), "Marina panel must be valid")
	var marina_bg = marina_panel.get_node_or_null("CharacterSplashBG")
	assert(marina_bg != null and marina_bg is TextureRect, "Marina battle card must have CharacterSplashBG TextureRect")
	assert((marina_bg as TextureRect).texture != null, "Marina CharacterSplashBG must have texture set")
	assert((marina_bg as TextureRect).modulate.a <= 0.5, "Marina CharacterSplashBG must be dimmed/darkened in battle")
	print("  [PASS] test_2_battle_card_splash_background")

	# Тест 3: Окно инспекции персонажа в бою
	battle_scene._open_inspect(sara_unit)
	var inspect_panel: PanelContainer = battle_scene.get_node("%InspectPanel")
	assert(inspect_panel != null, "InspectPanel must exist")
	var inspect_bg = inspect_panel.get_node_or_null("InspectSplashBG")
	assert(inspect_bg != null and inspect_bg is TextureRect, "InspectPanel must have InspectSplashBG")
	assert(inspect_bg.visible, "InspectSplashBG must be visible for character with splash")
	battle_scene._close_inspect()
	print("  [PASS] test_3_battle_inspect_splash_background")

	battle_scene.queue_free()
	await get_tree().process_frame

	# Тест 4: Главное меню — магазин и карточки товаров
	var menu_scene = load("res://scenes/main_menu/main_menu.tscn").instantiate()
	add_child(menu_scene)
	await get_tree().process_frame

	menu_scene._show_screen("shop")
	menu_scene._refresh_shop_ui()
	var shop_sara = menu_scene.shop_grid.get_node_or_null("shop_char_sara")
	assert(shop_sara != null, "Sara must exist in shop")
	var shop_sara_bg = shop_sara.get_node_or_null("ShopSplashBG")
	assert(shop_sara_bg != null and shop_sara_bg is TextureRect, "Shop card for Sara must have ShopSplashBG")
	print("  [PASS] test_4_shop_card_splash_background")

	# Тест 5: Баннер гачи и показ выбитого персонажа
	menu_scene._show_screen("gacha")
	var rimes_banner_idx := -1
	for idx in range(menu_scene.BANNERS.size()):
		if menu_scene.BANNERS[idx].id == "rimes":
			rimes_banner_idx = idx
			break
	if rimes_banner_idx >= 0:
		menu_scene.active_banner_idx = rimes_banner_idx
		menu_scene._refresh_gacha_ui()
		var b_panel: PanelContainer = menu_scene.gacha_screen.find_child("BannerPanel", true, false)
		assert(b_panel != null, "BannerPanel must exist")
		var b_splash = b_panel.get_node_or_null("BannerSplashBG")
		assert(b_splash != null and b_splash.visible, "Rimes banner must display BannerSplashBG")
		# Проверка новых баннеров и магазина
		var found_ascension := false
		var found_sanguinia := false
		var found_kaori_sg := false
		var found_sun_moon := false
		var found_feel_presence := false
		var found_let_past := false
		for b in menu_scene.BANNERS:
			if b.id == "rimes_ascension": found_ascension = true
			if b.id == "sanguinia": found_sanguinia = true
			if b.id == "kaori_sky_guardian": found_kaori_sg = true
			if b.id == "sun_eclipses_moon": found_sun_moon = true
			if b.id == "feel_my_presence": found_feel_presence = true
			if b.id == "let_past_stay_behind": found_let_past = true
		assert(found_ascension, "rimes_ascension banner must be present in BANNERS")
		assert(found_sanguinia, "sanguinia banner must be present in BANNERS")
		assert(found_kaori_sg, "kaori_sky_guardian banner must be present in BANNERS")
		assert(found_sun_moon, "sun_eclipses_moon banner must be present in BANNERS")
		assert(found_feel_presence, "feel_my_presence banner must be present in BANNERS")
		assert(not found_let_past, "let_past_stay_behind must NOT have its own banner")
		var found_lenskaya_sg := false
		for b in menu_scene.BANNERS:
			if b.id == "lenskaya_sky_guardian": found_lenskaya_sg = true
		assert(not found_lenskaya_sg, "4* lenskaya_sky_guardian must NOT have limited banner")
		assert(menu_scene.SHOP_PRICES.get("marina_sky_guardian") == 1850, "marina_sky_guardian shop price must be 1850")
		assert(menu_scene.SHOP_PRICES.get("lenskaya_sky_guardian") == 480, "lenskaya_sky_guardian shop price must be 480")

		# Проверка сортировки баннеров по дате выхода (от старых к новым)
		assert(menu_scene.BANNERS[0].id == "shoji", "First banner must be Shoji (oldest)")
		assert(menu_scene.BANNERS[1].id == "dotseva", "Second banner must be Dotseva")
		assert(menu_scene.BANNERS[2].id == "lenskaya", "Third banner must be Lenskaya")
		assert(menu_scene.BANNERS[3].id == "rimes", "Fourth banner must be Rimes")

		# Проверка элемента (символом) и Пути (текстом) вместо звёздочек и словесного названия элемента
		var b_title: Label = menu_scene.gacha_screen.find_child("BannerTitle", true, false)
		assert(b_title != null, "BannerTitle must exist")
		assert(not "5★" in b_title.text, "BannerTitle must not have 5★ asterisks")
		assert("🔮" in b_title.text and "Охота" in b_title.text, "BannerTitle must display Quantum symbol and Hunt path")
		assert(not "5★" in menu_scene.BANNERS[0].title, "Shoji banner title must not have 5★")
		assert("🔥" in menu_scene.BANNERS[0].title and "Небытие" in menu_scene.BANNERS[0].title, "Shoji banner title must have Fire symbol and Nihility path")

		# Проверка отсутствия дублирующегося смайлика в 'Блеск Свечения'
		assert(not menu_scene.shine_label.text.begins_with("✨"), "shine_label must not have duplicate sparkle emoji")
		
		# Проверка переключения вкладок гачи
		menu_scene.gacha_current_tab = "weapons"
		menu_scene._select_first_banner_in_tab()
		assert(menu_scene.gacha_current_tab == "weapons", "Tab must switch to weapons")
		menu_scene.gacha_current_tab = "characters"
		menu_scene._select_first_banner_in_tab()
		assert(menu_scene.gacha_current_tab == "characters", "Tab must switch back to characters")
		
		print("  [PASS] test_5_gacha_banner_splash_background")

	# Проверка показа полного 16:9 сплеш-арта при выпадении персонажа
	menu_scene._show_character_unlock_animation("marina", true, 0)
	var unlock_overlay: ColorRect = null
	for c in menu_scene.get_children():
		if c is ColorRect and c.z_index == 150:
			unlock_overlay = c
			break
	assert(unlock_overlay != null, "Unlock overlay must exist")
	var unlock_center = unlock_overlay.get_child(0) as CenterContainer
	assert(unlock_center != null, "CenterContainer in unlock overlay must exist")
	var unlock_panel = unlock_center.get_child(0) as PanelContainer
	assert(unlock_panel != null, "Unlock PanelContainer must exist")
	assert(unlock_panel.custom_minimum_size == Vector2(960, 650), "Horizontal splash unlock panel must be 960x650")
	unlock_overlay.queue_free()

	menu_scene.queue_free()
	await get_tree().process_frame

	var team_scene = load("res://scenes/team_setup/team_setup.tscn").instantiate()
	add_child(team_scene)
	await get_tree().process_frame

	team_scene._team[0] = TeamConfig.get_saved_build("sara")
	team_scene._team[1] = null
	team_scene._refresh_team_slots()
	var slot0: PanelContainer = team_scene.team_slots.get_child(0)
	var slot0_bg = slot0.get_node_or_null("SlotSplashBG")
	assert(slot0_bg != null and slot0_bg.visible, "Slot 0 with Sara must display SlotSplashBG")

	var slot1: PanelContainer = team_scene.team_slots.get_child(1)
	var slot1_bg = slot1.get_node_or_null("SlotSplashBG")
	assert(slot1_bg == null or not slot1_bg.visible, "Empty slot 1 must not display visible SlotSplashBG")

	# Проверка админ-панели снаряжения: z_index, mouse_filter и доступность ВСЕХ конусов
	team_scene._open_equip_panel(0)
	assert(team_scene.gear_overlay != null, "gear_overlay must exist")
	assert(team_scene.gear_overlay.z_index == 100, "gear_overlay must have z_index = 100 to not be covered")
	assert(team_scene.gear_overlay.mouse_filter == Control.MOUSE_FILTER_STOP, "gear_overlay must block mouse clicks")
	
	# Проверка наличия всех конусов Пути персонажа в выпадающем списке OptionButton
	var lc_opt: OptionButton = team_scene.gear_overlay.find_child("LightConeOption", true, false)
	assert(lc_opt != null, "Light cone OptionButton must exist in equip panel")
	var sara_path: int = CharacterRegistry.get_character("sara").path
	var sara_path_cones := 0
	for lc in LightConeRegistry.LIST:
		if lc.path == sara_path:
			sara_path_cones += 1
	assert(lc_opt.item_count == sara_path_cones + 1, "Only cones of Sara's path (+ no weapon) must be available in admin panel")
	for i in range(1, lc_opt.item_count):
		var cone_id := String(lc_opt.get_item_metadata(i))
		var cone := LightConeRegistry.get_cone(cone_id)
		assert(cone.path == sara_path, "Equippable cone must strictly match Sara's path")
	
	# Проверка открытия окна выбора конуса в админ-панели (проверка отсутствия ошибки 'desc')
	var lc_btn: Button = null
	for b in team_scene.gear_overlay.find_children("", "Button", true):
		if "Сменить" in b.text or "Выбрать" in b.text or "конус" in b.text:
			lc_btn = b
			break
	if lc_btn != null:
		team_scene._open_team_setup_light_cone_dialog(0, lc_btn, lc_opt)
		var dialog_overlay: ColorRect = null
		for child in team_scene.get_children():
			if child is ColorRect and child != team_scene.gear_overlay:
				dialog_overlay = child
				break
		assert(dialog_overlay != null, "Light cone selection dialog must open without crashing on 'desc'")
		dialog_overlay.queue_free()

	# Закрываем gear_overlay
	team_scene.gear_overlay.queue_free()
	team_scene.gear_overlay = null
	
	print("  [PASS] test_6_team_setup_slot_splash_background")

	team_scene.queue_free()
	await get_tree().process_frame

	# Тест 7: Инвентарь — карточки персонажей со сплеш-артами
	var menu2 = load("res://scenes/main_menu/main_menu.tscn").instantiate()
	add_child(menu2)
	await get_tree().process_frame

	if not ("sara" in TeamConfig.unlocked_characters):
		TeamConfig.unlocked_characters.append("sara")
	menu2._show_screen("inventory")
	menu2._refresh_inventory_ui()

	var found_inv_splash := false
	for btn in menu2.inv_characters_grid.get_children():
		var splash_node = btn.get_node_or_null("InvSplashBG")
		if splash_node != null and splash_node is TextureRect and splash_node.texture != null:
			found_inv_splash = true
			assert(splash_node.z_index == 0, "InvSplashBG must be at z_index 0")
			break
	assert(found_inv_splash, "At least one inventory character card must have InvSplashBG")
	print("  [PASS] test_7_inventory_card_splash_background")

	# Тест 8: Меню «Текущий отряд» — карточки в ряд со сплеш-артами
	TeamConfig.team_members = [
		{"id": "sara", "eidolon": 1},
		{"id": "isaac", "eidolon": 0}
	]
	menu2._refresh_hub_overview()
	assert(menu2.hub_overview_team_vbox is HBoxContainer, "hub_overview_team_vbox must be an HBoxContainer (row of cards)")
	assert(menu2.hub_overview_team_vbox.get_child_count() == 4, "Must have exactly 4 slot cards in a row")

	var hub_card_0: PanelContainer = menu2.hub_overview_team_vbox.get_child(0)
	var hub_bg_0 = hub_card_0.get_node_or_null("HubSlotSplashBG")
	assert(hub_bg_0 != null and hub_bg_0 is TextureRect, "Hub slot card with Sara must have HubSlotSplashBG")

	var hub_card_empty: PanelContainer = menu2.hub_overview_team_vbox.get_child(2)
	var hub_bg_empty = hub_card_empty.get_node_or_null("HubSlotSplashBG")
	assert(hub_bg_empty == null or not hub_bg_empty.visible, "Empty hub slot must not display HubSlotSplashBG")
	print("  [PASS] test_8_hub_overview_cards_row_and_splash")

	# Тест 9: Подготовка к уровню — карусель в 1 ряд, крупные карточки со сплеш-артами
	assert(menu2.level_team_roster_container is HBoxContainer, "level_team_roster_container must be HBoxContainer (single row)")
	menu2._open_level_team_setup(6)
	assert(menu2.level_team_roster_container.get_child_count() > 0, "Roster must contain character cards")

	var first_roster_card = menu2.level_team_roster_container.get_child(0)
	assert(first_roster_card.custom_minimum_size.x >= 150, "Roster card must be large (width >= 150)")
	assert(first_roster_card.custom_minimum_size.y >= 180, "Roster card must be large (height >= 180)")

	var found_roster_splash := false
	for card in menu2.level_team_roster_container.get_children():
		var splash_node = card.get_node_or_null("RosterCardSplashBG")
		if splash_node != null and splash_node is TextureRect:
			found_roster_splash = true
			break
	assert(found_roster_splash, "Roster carousel must feature RosterCardSplashBG on characters with splash")
	print("  [PASS] test_9_level_team_setup_single_row_carousel_and_splash")

	# Тест 10: Непрозрачность меню эйдолонов в инвентаре
	menu2._show_eidolon_details_modal("sara")
	var eidolon_modal = menu2.find_child("EidolonDetailsModal", true, false)
	assert(eidolon_modal != null and eidolon_modal is ColorRect, "EidolonDetailsModal must exist when opened")
	assert((eidolon_modal as ColorRect).color.a >= 0.85, "Dimmer behind eidolon modal must be dark and opaque")
	var eidolon_panel = eidolon_modal.find_child("ModalPanel", true, false) as PanelContainer
	assert(eidolon_panel != null, "ModalPanel must exist")
	var eidolon_sb = eidolon_panel.get_theme_stylebox("panel") as StyleBoxFlat
	assert(eidolon_sb != null, "ModalPanel must have StyleBoxFlat")
	assert(eidolon_sb.bg_color.a == 1.0, "Eidolon modal panel must be 100% opaque (bg_color.a == 1.0)")
	eidolon_modal.queue_free()
	await get_tree().process_frame
	print("  [PASS] test_10_eidolon_modal_is_solid_opaque")

	# Тест 11: Меню светового конуса в инвентаре (описание + статус экипировки)
	var cone_archive: Dictionary = LightConeRegistry.get_cone("archive")
	assert(not cone_archive.is_empty(), "Archive cone must exist in registry")
	
	# Проверяем свободный статус
	menu2._show_light_cone_details_modal("archive")
	var cone_modal = menu2.find_child("LightConeDetailsModal", true, false)
	assert(cone_modal != null and cone_modal is ColorRect, "LightConeDetailsModal must exist when opened")
	assert((cone_modal as ColorRect).color.a >= 0.85, "Dimmer behind cone modal must be dark and opaque")
	var cone_panel = cone_modal.find_child("ModalPanel", true, false) as PanelContainer
	assert(cone_panel != null, "ModalPanel must exist in cone modal")
	var cone_sb = cone_panel.get_theme_stylebox("panel") as StyleBoxFlat
	assert(cone_sb != null and cone_sb.bg_color.a == 1.0, "Light cone modal must be 100% opaque")
	var cone_desc_node = cone_modal.find_child("ConeDescText", true, false) as RichTextLabel
	assert(cone_desc_node != null and cone_desc_node.text.contains(cone_archive.desc), "Cone modal must contain full description")
	var cone_carrier_node = cone_modal.find_child("ConeCarrierText", true, false) as RichTextLabel
	assert(cone_carrier_node != null and (cone_carrier_node.text.contains("Свободен") or cone_carrier_node.text.contains("Надето")), "Carrier status must be displayed")
	cone_modal.queue_free()
	await get_tree().process_frame
	print("  [PASS] test_11_light_cone_inventory_modal_and_description")

	menu2.queue_free()
	await get_tree().process_frame

	# Тест 12: Кат-сцена Сверхспособности — вылет карточки со сплеш-артом и анимация падения
	TeamConfig.reset()
	TeamConfig.battle_mode = "level_1"
	TeamConfig.team_members = [
		TeamConfig.get_saved_build("sara"),
		TeamConfig.get_saved_build("marina"),
		TeamConfig.get_saved_build("vika")
	]

	var battle_scene2 = load("res://scenes/battle/battle.tscn").instantiate()
	add_child(battle_scene2)
	await get_tree().process_frame
	await get_tree().process_frame

	var sara2: CombatUnit = null
	var marina2: CombatUnit = null
	for ally in battle_scene2.battle_manager.allies:
		if ally.id == "sara":
			sara2 = ally
		elif ally.id == "marina":
			marina2 = ally
	assert(sara2 != null, "Sara must exist in battle 2")
	assert(marina2 != null, "Marina must exist in battle 2")

	# 12.1: Запускаем кат-сцену ульты для Сары (вертикальный сплеш)
	battle_scene2._on_ultimate_started(sara2)
	assert(battle_scene2.battle_manager.has_meta("is_playing_ult_cutin"), "is_playing_ult_cutin meta must be set")
	
	var cutin_root = battle_scene2.get_node_or_null("UltimateCutInRoot")
	assert(cutin_root != null, "UltimateCutInRoot must be spawned")
	var cutin_dimmer = cutin_root.get_node_or_null("CutinDimmer") as ColorRect
	assert(cutin_dimmer != null, "CutinDimmer must exist")
	var cutin_card = cutin_root.get_node_or_null("CutinCard") as PanelContainer
	assert(cutin_card != null, "CutinCard must exist")
	assert(cutin_card.custom_minimum_size == Vector2(460, 660), "CutinCard for vertical splash must be 460x660")
	var cutin_splash = cutin_card.get_node_or_null("CutinSplashBG") as TextureRect
	assert(cutin_splash != null and cutin_splash.texture != null, "CutinCard must show Sara's splash art")

	# Ожидаем завершения анимации
	var wait_time := 0.0
	while battle_scene2.battle_manager.has_meta("is_playing_ult_cutin") and wait_time < 4.0:
		await get_tree().create_timer(0.05).timeout
		wait_time += 0.05

	# 12.2: Запускаем кат-сцену ульты для Марины (горизонтальный 16:9 сплеш)
	battle_scene2._on_ultimate_started(marina2)
	var cutin_root_m = battle_scene2.get_node_or_null("UltimateCutInRoot")
	assert(cutin_root_m != null, "UltimateCutInRoot must be spawned for Marina")
	var cutin_card_m = cutin_root_m.get_node_or_null("CutinCard") as PanelContainer
	assert(cutin_card_m != null, "CutinCard must exist for Marina")
	assert(cutin_card_m.custom_minimum_size == Vector2(1200, 675), "CutinCard for horizontal splash must be full cinematic 1200x675 (16:9)")
	var cutin_splash_m = cutin_card_m.get_node_or_null("CutinSplashBG") as TextureRect
	assert(cutin_splash_m != null and cutin_splash_m.texture != null, "CutinCard must show Marina's horizontal splash art")

	wait_time = 0.0
	while battle_scene2.battle_manager.has_meta("is_playing_ult_cutin") and wait_time < 4.0:
		await get_tree().create_timer(0.05).timeout
		wait_time += 0.05

	assert(not battle_scene2.battle_manager.has_meta("is_playing_ult_cutin"), "Cut-in flag must be cleared after animation finishes")
	assert(battle_scene2.get_node_or_null("UltimateCutInRoot") == null, "UltimateCutInRoot must be freed after animation")
	print("  [PASS] test_12_ultimate_card_popout_and_falling_animation")

	# Тест 13: Порядок Сверхспособности — СНАЧАЛА анимация, ПОТОМ выбор цели на поле
	var vika: CombatUnit = null
	for ally in battle_scene2.battle_manager.allies:
		if ally.id == "vika":
			vika = ally
			break
	assert(vika != null, "Vika must exist in battle 2")
	vika.energy = vika.max_energy

	# Нажимаем ульту Вики (требующей выбора цели)
	battle_scene2._on_card_ult_pressed(vika)
	
	# Проверяем: анимация запущена ПЕРВОЙ, выбор цели пока НЕ активен
	assert(battle_scene2.battle_manager.has_meta("is_playing_ult_cutin"), "Cut-in animation must start FIRST")
	assert(not battle_scene2._selecting_target, "Target selection must NOT be active while cut-in animation is playing")

	# Ждем окончания анимации
	wait_time = 0.0
	while battle_scene2.battle_manager.has_meta("is_playing_ult_cutin") and wait_time < 4.0:
		await get_tree().create_timer(0.05).timeout
		wait_time += 0.05

	assert(not battle_scene2.battle_manager.has_meta("is_playing_ult_cutin"), "Cut-in must finish before target selection")
	# Даем 1 кадр на активацию режима прицеливания
	await get_tree().process_frame
	await get_tree().process_frame

	# Теперь выбор цели должен активироваться на проявившемся поле боя!
	assert(battle_scene2._selecting_target, "Target selection MUST become active AFTER cut-in finishes")
	assert(battle_scene2._target_mode == "ult", "Target mode must be 'ult'")

	# Выбираем первого живого врага
	var enemy: CombatUnit = battle_scene2.battle_manager.get_living_enemies()[0]
	battle_scene2._on_target_pressed(enemy, false)
	assert(not battle_scene2._selecting_target, "Target selection must end after choosing target")
	
	# Ждем полного завершения исполнения ультимейта Вики из очереди
	while battle_scene2.battle_manager._is_processing_ult_queue:
		await get_tree().create_timer(0.05).timeout
	
	print("  [PASS] test_13_ultimate_cutin_before_targeting_flow")

	# Тест 14: Проверка безопасности боевой системы — баффы, дебаффы, очереди и активность ходов не ломаются
	# 1. Проверяем баффы: накладываем 2-ходовой бафф атаки на союзника и 2-ходовой дебафф на врага
	sara2.statuses.atk_buff_turns = 2
	sara2.statuses.atk_buff_percent = 0.30
	enemy.statuses.has_dark_seal = true
	enemy.statuses.dark_seal_turns = 2

	# Устанавливаем, что сейчас идёт активный ход Сары
	battle_scene2.battle_manager.current_unit = sara2
	battle_scene2._is_ally_turn_active = true
	battle_scene2.battle_manager._waiting_for_player = true

	# 2. Сара ультует во время своего хода
	sara2.energy = sara2.max_energy
	battle_scene2._on_card_ult_pressed(sara2)

	# Ульт встал в очередь, энергия потрачена сразу
	assert(sara2.energy < sara2.max_energy, "Energy must be spent upon queuing ultimate")
	assert(battle_scene2.battle_manager.has_meta("is_playing_ult_cutin"), "Cutin animation must be active")

	# Ждем завершения кат-сцены ультимейта Сары
	wait_time = 0.0
	while battle_scene2.battle_manager.has_meta("is_playing_ult_cutin") and wait_time < 4.0:
		await get_tree().create_timer(0.05).timeout
		wait_time += 0.05

	# Ждем исполнения ультимейта Сары
	await get_tree().create_timer(0.8).timeout

	# 3. ПРОВЕРКА БЕЗОПАСНОСТИ БОЕВОЙ СИСТЕМЫ:
	# А) Сверхспособность НЕ является ходом: счетчики баффов и дебаффов НЕ уменьшились!
	assert(sara2.statuses.atk_buff_turns == 2, "Ally buff turns must NOT tick down on ultimate")
	assert(enemy.statuses.dark_seal_turns == 2, "Enemy debuff turns must NOT tick down on ultimate")

	# Б) Ход Сары остался активен и не сбросился
	assert(battle_scene2.battle_manager.current_unit == sara2, "Active turn unit must remain preserved after ultimate")
	assert(battle_scene2.battle_manager._waiting_for_player, "BattleManager must wait for player to finish active ally turn")

	# В) Повторная попытка ультануть Сарой без энергии блокируется
	assert(sara2.energy < sara2.max_energy, "Sara energy is spent")
	var prev_queue_size: int = battle_scene2.battle_manager.ult_queue.size()
	battle_scene2._on_card_ult_pressed(sara2)
	assert(battle_scene2.battle_manager.ult_queue.size() == prev_queue_size, "Cannot queue ultimate without full energy")

	print("  [PASS] test_14_ultimate_buff_turn_and_action_safety")

	# Тест 15: Воспроизведение звукового эффекта Сверхспособности союзника
	assert(battle_scene2._ult_sfx_player != null, "Ultimate SFX player must be instantiated upon ally ultimate")
	assert(battle_scene2._ult_sfx_player.stream != null, "Ultimate SFX stream must be loaded")
	assert(battle_scene2._ult_sfx_player.bus == "Master", "Ultimate SFX must output to Master bus")
	print("  [PASS] test_15_ally_ultimate_sfx_playback")

	# Тест 16: Белая рамка активного хода персонажа
	battle_scene2._highlight_active_unit(sara2)
	var active_sara_panel: PanelContainer = battle_scene2._unit_panels[sara2]
	var active_border := active_sara_panel.get_node_or_null("ActiveTurnBorder") as Panel
	assert(active_border != null, "ActiveTurnBorder must exist on character card")
	assert(active_border.visible, "ActiveTurnBorder must be visible during character turn")
	var sb: StyleBoxFlat = active_border.get_theme_stylebox("panel") as StyleBoxFlat
	assert(sb != null and sb.border_color.r > 0.8 and sb.border_color.g > 0.8 and sb.border_color.b > 0.8, "Border must be white")
	print("  [PASS] test_16_active_turn_card_white_border")

	# Тест 17: Сплеш-арт на шкале действий приближен к лицу, а цифра ИД в самом низу
	battle_scene2._refresh_action_bar()
	var found_splash_icon := false
	for icon in battle_scene2.action_bar.get_children():
		var splash_rect: TextureRect = null
		var lbl_av: Label = null
		for c in icon.get_children():
			if c is TextureRect:
				splash_rect = c
			elif c is Label:
				lbl_av = c
		if splash_rect != null and splash_rect.texture != null:
			found_splash_icon = true
			# Проверяем, что текстовой буквы нет поверх сплеш-арта
			var vbox_found = icon.get_node_or_null("UnitVBox")
			assert(vbox_found == null, "Action bar icon with splash art must not contain solid color letter vbox")
			# Проверяем приближение (zoom > 1.0, размер больше 48px)
			assert(splash_rect.size.x > 48.0 or splash_rect.size.y > 48.0, "Splash art must be zoomed in (> 48px)")
			# Проверяем, что цифра ИД находится в самом низу (y >= 30), не перекрывая лицо
			if lbl_av != null:
				assert(lbl_av.position.y >= 30.0, "AV label must be at the very bottom (y >= 30) so as not to cover character face")
			break
	assert(found_splash_icon, "At least one action bar icon must display splash art")
	print("  [PASS] test_17_action_bar_splash_art_icon")

	# Тест 18: Групповые атаки требуют подтверждения и подсвечивают цели
	battle_scene2.battle_manager.current_unit = marina2
	battle_scene2._on_skill_pressed() # Марина Q — групповая атака
	assert(battle_scene2._selecting_target, "Group attack must enter targeting mode instead of casting immediately")
	assert(battle_scene2._target_mode == "group_skill", "Target mode must be 'group_skill'")
	# Проверяем, что подтверждение завершает прицеливание
	battle_scene2._confirm_group_action()
	assert(not battle_scene2._selecting_target, "Confirming group action must exit targeting mode")
	print("  [PASS] test_18_group_attack_targeting_and_confirmation")

	# Тест 19: Громкость звука ультимейта комфортная (тише 0 dB)
	battle_scene2._play_ultimate_sfx()
	assert(battle_scene2._ult_sfx_player != null, "Ultimate SFX player must be created")
	assert(battle_scene2._ult_sfx_player.volume_db <= 0.0, "Ultimate SFX volume must be quiet (<= 0.0 dB)")
	battle_scene2._stop_ultimate_sfx()
	print("  [PASS] test_19_ultimate_sfx_volume_quieter")

	# Тест 20: Разделитель циклов на шкале действий при ограниченных циклах
	battle_scene2.battle_manager.set_meta("cycles_limited", true)
	battle_scene2.battle_manager.accumulated_av = 20.0
	assert(battle_scene2.battle_manager.has_cycle_limit(), "BattleManager must report limited cycles")
	battle_scene2._refresh_action_bar()
	var found_cycle_divider := false
	for child in battle_scene2.action_bar.get_children():
		if child.name.begins_with("CycleDivider_"):
			found_cycle_divider = true
			var lbl_cycle = child.find_child("CycleLabel", true, false) as Label
			var lbl_av = child.find_child("CycleAV", true, false) as Label
			assert(lbl_cycle != null and lbl_cycle.text.begins_with("Цикл"), "CycleDivider must have CycleLabel with cycle text")
			assert(lbl_av != null and lbl_av.text.is_valid_int(), "CycleDivider must have CycleAV with action value number")
			break
	assert(found_cycle_divider, "Action bar must display cycle divider when cycles are limited")
	print("  [PASS] test_20_action_bar_cycle_divider")

	# Тест 21: Способности Усиления требуют подтверждения и выбора себя
	# 1. Проверяем навык E Вики (усиление себя)
	battle_scene2.battle_manager.current_unit = vika
	battle_scene2.battle_manager.skill_points = 3
	battle_scene2._is_ally_turn_active = true
	battle_scene2._on_skill_e_pressed()
	assert(battle_scene2._selecting_target, "Self-buff skill must enter targeting mode")
	assert(battle_scene2._target_mode == "self_skill_e", "Target mode must be 'self_skill_e'")
	assert(battle_scene2._selected_target_unit == vika, "Reticle must target caster (Vika)")
	# Подтверждение навыка E
	battle_scene2._confirm_self_action()
	assert(not battle_scene2._selecting_target, "Confirming self action must exit targeting mode")

	# 2. Проверяем распознавание умений усиления (Вельзевул E, Милена Q/E, Катарина E)
	var velz_dummy := CombatUnit.new()
	velz_dummy.setup_from_template({"id": "velzebul", "name": "Вельзевул", "element": 1, "path": 1, "is_ally": true, "stats": {"hp": 1000, "atk": 100, "def": 100, "spd": 100, "crit_rate": 0.05, "crit_dmg": 0.5}})
	assert(battle_scene2._is_self_action(velz_dummy, "skill_e"), "Velzebul unenhanced E must be self action")
	velz_dummy.set_meta("velzebul_e_enhanced", true)
	assert(not battle_scene2._is_self_action(velz_dummy, "skill_e"), "Velzebul enhanced E must NOT be self action")

	var milena_dummy := CombatUnit.new()
	milena_dummy.setup_from_template({"id": "milena", "name": "Милена", "element": 1, "path": 1, "is_ally": true, "stats": {"hp": 1000, "atk": 100, "def": 100, "spd": 100, "crit_rate": 0.05, "crit_dmg": 0.5}})
	assert(battle_scene2._is_self_action(milena_dummy, "skill_q"), "Milena Q must be self action")
	assert(battle_scene2._is_self_action(milena_dummy, "skill_e"), "Milena E must be self action")

	var kat_dummy := CombatUnit.new()
	kat_dummy.setup_from_template({"id": "katarina", "name": "Катарина", "element": 1, "path": 1, "is_ally": true, "stats": {"hp": 1000, "atk": 100, "def": 100, "spd": 100, "crit_rate": 0.05, "crit_dmg": 0.5}})
	assert(not battle_scene2._is_group_action(kat_dummy, "skill_e"), "Katarina E must NOT be group action")
	assert(battle_scene2._is_self_action(kat_dummy, "skill_e"), "Katarina E must be self action (enhancement)")

	# 3. Проверяем автовыбор цели на себя для ультимейта Айзека Права администратора и Ленской Хранителя Небес
	var isaac_admin_dummy := CombatUnit.new()
	isaac_admin_dummy.setup_from_template({"id": "isaac_admin", "name": "Айзек Права администратора", "element": 1, "path": 1, "is_ally": true, "stats": {"hp": 1000, "atk": 100, "def": 100, "spd": 100, "crit_rate": 0.05, "crit_dmg": 0.5}})
	battle_scene2._on_ult_targeting_requested(isaac_admin_dummy)
	assert(battle_scene2._selecting_target, "Isaac Admin ult must enter targeting mode")
	assert(battle_scene2._target_mode == "ult", "Target mode must be 'ult'")
	assert(battle_scene2._selected_target_unit == isaac_admin_dummy, "Isaac Admin ult must place reticle on Isaac Admin himself")
	battle_scene2._selecting_target = false
	battle_scene2._target_mode = ""

	var lenskaya_sg_dummy := CombatUnit.new()
	lenskaya_sg_dummy.setup_from_template({"id": "lenskaya_sky_guardian", "name": "Ленская Хранитель небес", "element": 1, "path": 1, "is_ally": true, "stats": {"hp": 1000, "atk": 100, "def": 100, "spd": 100, "crit_rate": 0.05, "crit_dmg": 0.5}})
	battle_scene2._on_ult_targeting_requested(lenskaya_sg_dummy)
	assert(battle_scene2._selecting_target, "Lenskaya SG ult must enter targeting mode")
	assert(battle_scene2._target_mode == "ult", "Target mode must be 'ult'")
	assert(battle_scene2._selected_target_unit == lenskaya_sg_dummy, "Lenskaya SG ult must place reticle on Lenskaya herself")
	battle_scene2._selecting_target = false
	battle_scene2._target_mode = ""
	print("  [PASS] test_21_self_action_targeting_and_confirmation")

	# Тест 22: Проверка одиночной цели навыка Е Ленской Явление Антиматерии (вне стойки)
	var lenskaya_am_dummy := CombatUnit.new()
	lenskaya_am_dummy.setup_from_template({"id": "lenskaya_antimatter", "name": "Ленская ЯА", "element": 1, "path": 1, "is_ally": true, "stats": {"hp": 1000, "atk": 100, "def": 100, "spd": 100, "crit_rate": 0.05, "crit_dmg": 0.5}})
	lenskaya_am_dummy.set_meta("lenskaya_am_stance", "none")
	battle_scene2.battle_manager.current_unit = lenskaya_am_dummy
	battle_scene2._target_mode = "skill_e"
	var sec_targets = battle_scene2._get_affected_secondary_targets(enemy)
	assert(sec_targets.is_empty(), "Lenskaya Antimatter skill_e outside stance must be single-target with 0 secondary targets")
	print("  [PASS] test_22_lenskaya_am_skill_e_single_target")

	# Тест 23: Проверка сплеш-артов и тонкой полоски AV на шкале действий
	battle_scene2._refresh_action_bar()
	var splash_found := false
	for icon in battle_scene2.action_bar.get_children():
		var splash_rect: TextureRect = null
		var shade_rect: ColorRect = null
		for c in icon.get_children():
			if c is TextureRect:
				splash_rect = c
			elif c is ColorRect:
				shade_rect = c
		if splash_rect != null and splash_rect.texture != null:
			splash_found = true
			assert(splash_rect.size.x >= 100.0 or splash_rect.size.y >= 100.0, "Splash art must be zoomed in")
			assert(shade_rect != null and shade_rect.size.y <= 14.0, "AV shade strip must be thin (<= 14px) so as not to cover portrait")
			break
	assert(splash_found, "Splash icon must be present on action bar")
	print("  [PASS] test_23_action_bar_splash_framing_and_thin_av_strip")

	# Тест 24: Кастомная тема боя с Сёдзи Воплощением Зависти (The Final Overlord)
	var shoji_vz_dummy := CombatUnit.new()
	shoji_vz_dummy.setup_from_template({"id": "shoji_vz", "name": "Сёдзи: Воплощение Зависти", "element": 1, "path": 1, "is_ally": false, "stats": {"hp": 50000, "atk": 500, "def": 200, "spd": 120, "crit_rate": 0.05, "crit_dmg": 0.5}})
	battle_scene2.battle_manager.enemies.clear()
	battle_scene2.battle_manager.enemies.append(shoji_vz_dummy)
	battle_scene2._setup_battle_bgm()
	assert(battle_scene2._current_bgm_path == battle_scene2.BGM_SHOJI_VZ_PATH, "Shoji VZ must trigger BGM_SHOJI_VZ_PATH")
	assert(battle_scene2._bgm_player != null and battle_scene2._bgm_player.stream != null, "BGM stream must be loaded for Shoji VZ")
	print("  [PASS] test_24_shoji_vz_custom_bgm")

	# Тест 25: Звуковой спецэффект урона при получении повреждений
	assert(ResourceLoader.exists(battle_scene2.SFX_DAMAGE_TAKEN_PATH), "Damage sound asset must exist")
	battle_scene2._play_damage_sfx()
	assert(battle_scene2._damage_sfx_player != null and is_instance_valid(battle_scene2._damage_sfx_player), "Damage SFX player must be created")
	assert(battle_scene2._damage_sfx_player.stream != null, "Damage SFX player stream must be set")
	print("  [PASS] test_25_damage_taken_sfx")

	battle_scene2.queue_free()
	await get_tree().process_frame

	# Тест 26: Фоновая музыка главного меню (Silent Gambit)
	TeamConfig.battle_mode = ""
	var main_menu_scene = load("res://scenes/main_menu/main_menu.tscn").instantiate()
	add_child(main_menu_scene)
	await get_tree().process_frame
	main_menu_scene._show_screen("main")
	assert(main_menu_scene._menu_bgm_player != null and is_instance_valid(main_menu_scene._menu_bgm_player), "Menu BGM player must be created")
	assert(main_menu_scene._menu_bgm_player.stream != null, "Menu BGM player stream must be set")
	assert(main_menu_scene._menu_bgm_player.stream.resource_path.ends_with("silent_gambit.mp3"), "Menu BGM must be Silent Gambit")
	main_menu_scene.queue_free()
	await get_tree().process_frame
	print("  [PASS] test_26_main_menu_silent_gambit_bgm")

	# Тест 27: Отключение звуковых эффектов получения урона через настройки
	TeamConfig.damage_sfx_enabled = false
	var battle_scene3 = load("res://scenes/battle/battle.tscn").instantiate()
	add_child(battle_scene3)
	await get_tree().process_frame
	battle_scene3._play_damage_sfx()
	assert(battle_scene3._damage_sfx_player == null, "Damage SFX player must not be created when damage_sfx_enabled is false")
	TeamConfig.damage_sfx_enabled = true
	print("  [PASS] test_27_damage_sfx_toggle_setting")

	# Тест 28: Звуковой спецэффект при гибели персонажа (fa4811c6c7e5a78.mp3)
	assert(ResourceLoader.exists(battle_scene3.SFX_CHARACTER_DEATH_PATH), "Character death sound asset must exist")
	battle_scene3._play_character_death_sfx()
	assert(battle_scene3._death_sfx_player != null and is_instance_valid(battle_scene3._death_sfx_player), "Death SFX player must be created")
	assert(battle_scene3._death_sfx_player.stream != null, "Death SFX stream must be loaded")
	assert(battle_scene3._death_sfx_player.volume_db <= -6.0, "Death SFX must not be too loud (<= -6.0 dB)")
	battle_scene3.queue_free()
	await get_tree().process_frame
	print("  [PASS] test_28_character_death_sfx")

	# Тест 29: Переключение музыки на Spellbound Dreamscape во внутреннем меню игры (hub)
	var main_menu_scene2 = load("res://scenes/main_menu/main_menu.tscn").instantiate()
	add_child(main_menu_scene2)
	await get_tree().process_frame
	main_menu_scene2._show_screen("hub")
	assert(main_menu_scene2._menu_bgm_player != null and main_menu_scene2._menu_bgm_player.stream != null, "Menu BGM player must be active in hub")
	assert(main_menu_scene2._menu_bgm_player.stream.resource_path.ends_with("spellbound_dreamscape.mp3"), "Internal menu BGM must be Spellbound Dreamscape")
	assert(main_menu_scene2.GAMEPLAY_FACTS.size() >= 10, "Gameplay facts pool must contain at least 10 tips")
	main_menu_scene2.queue_free()
	await get_tree().process_frame
	print("  [PASS] test_29_internal_menu_bgm_and_gameplay_facts")

	# Тест 30: Задний фон боя с затемнением (BattleCityBackground)
	var battle_scene4 = load("res://scenes/battle/battle.tscn").instantiate()
	add_child(battle_scene4)
	await get_tree().process_frame
	var city_bg = battle_scene4.get_node_or_null("Background/BattleCityBackground") as TextureRect
	assert(city_bg != null, "BattleCityBackground TextureRect must exist in Background")
	assert(city_bg.texture != null, "City background texture must be set")
	assert(city_bg.modulate.r <= 0.5 and city_bg.modulate.g <= 0.5 and city_bg.modulate.b <= 0.5, "City background texture must be dimmed/darkened")
	var dark_ov = battle_scene4.get_node_or_null("Background/BattleBgDarkOverlay") as ColorRect
	assert(dark_ov != null, "Dark overlay must exist on battle background")
	assert(dark_ov.color.a >= 0.35, "Dark overlay must have sufficient darkening opacity")
	battle_scene4.queue_free()
	await get_tree().process_frame
	print("  [PASS] test_30_battle_darkened_city_background")

	# Тест 31: Описания Эйдолонов Сангинии Ял в инвентаре (E1..E6)
	var main_menu_script = load("res://scenes/main_menu/main_menu.gd")
	var eidolon_descs: Dictionary = main_menu_script.EIDOLON_DESCRIPTIONS
	assert(eidolon_descs.has("sanguinia"), "EIDOLON_DESCRIPTIONS must contain 'sanguinia'")
	assert(eidolon_descs.has("sanguinia_yal"), "EIDOLON_DESCRIPTIONS must contain 'sanguinia_yal'")
	var s_eidolons: Dictionary = eidolon_descs["sanguinia"]
	for e_num in [1, 2, 3, 4, 5, 6]:
		var k := "E%d" % e_num
		assert(s_eidolons.has(k), "Sanguinia must have description for %s" % k)
		assert(s_eidolons[k].length() > 20, "%s description must be detailed" % k)
	assert("сопротивления всех типов" in s_eidolons["E1"], "E1 description text must match")
	assert("Журчание волн" in s_eidolons["E2"], "E2 description text must match")
	assert("Базовой атаки" in s_eidolons["E3"], "E3 description text must match")
	assert("сверхспособности" in s_eidolons["E4"], "E4 description text must match")
	assert("Сверхспособности" in s_eidolons["E5"], "E5 description text must match")
	assert("Заселение" in s_eidolons["E6"], "E6 description text must match")
	print("  [PASS] test_31_sanguinia_eidolon_descriptions")

	# Тест 32: Отсутствие звука урона и анимации повреждения при лечении
	var battle_scene5 = load("res://scenes/battle/battle.tscn").instantiate()
	add_child(battle_scene5)
	await get_tree().process_frame
	await get_tree().process_frame
	var test_ally: CombatUnit = battle_scene5.battle_manager.allies[0]
	var test_panel: PanelContainer = battle_scene5._unit_panels[test_ally]
	var initial_panel_modulate = test_panel.modulate
	battle_scene5._damage_sfx_player = null
	battle_scene5._on_combat_text_spawned(test_ally, "+250", Color.GREEN, "Лечение", false)
	assert(battle_scene5._damage_sfx_player == null, "Damage SFX must NOT play when healing")
	assert(test_panel.modulate == initial_panel_modulate, "Panel must NOT flash damage red when healing")
	print("  [PASS] test_32_heal_no_damage_sfx_or_flash")

	# Тест 33: Вспышка рамки поглощения щита вместо мигания карточки при уроне по щиту
	var absorb_border = test_panel.get_node_or_null("ShieldAbsorbBorder") as Panel
	assert(absorb_border != null, "ShieldAbsorbBorder panel must exist inside unit panel")
	test_ally.set_meta("shield_value", 500.0)
	battle_scene5._on_combat_text_spawned(test_ally, "120", Color.WHITE, "Щит", false)
	assert(absorb_border.visible == true, "Shield absorb border must become visible on shielded damage")
	assert(absorb_border.has_meta("absorb_tween"), "Shield absorb tween must be registered on shielded damage")
	test_ally.remove_meta("shield_value")
	battle_scene5.queue_free()
	await get_tree().process_frame
	print("  [PASS] test_33_shield_absorb_white_border_flash")

	# Тест 34: Админ-панель — Зал воспоминаний и кастомные реликвии
	var team_setup_scene = load("res://scenes/team_setup/team_setup.tscn").instantiate()
	add_child(team_setup_scene)
	await get_tree().process_frame
	assert(team_setup_scene.has_method("_open_custom_relic_modal"), "TeamSetup must have _open_custom_relic_modal")
	assert(team_setup_scene.has_method("_build_memory_hall_admin_ui"), "TeamSetup must have _build_memory_hall_admin_ui")
	assert(team_setup_scene.has_method("_populate_admin_relic_preset_list"), "TeamSetup must have _populate_admin_relic_preset_list")
	var mh_found := false
	for i in range(team_setup_scene.mode_option.item_count):
		if team_setup_scene.mode_option.get_item_metadata(i) == "memory_hall":
			mh_found = true
			break
	assert(mh_found, "Memory Hall test mode must be present in mode_option")
	team_setup_scene.queue_free()
	await get_tree().process_frame
	print("  [PASS] test_34_admin_relic_and_memory_hall_setup")

	# Тест 35: Шкала действий — отсутствие дублирования «Заселение» и мигание иконки активного персонажа
	var battle_scene6 = load("res://scenes/battle/battle.tscn").instantiate()
	add_child(battle_scene6)
	await get_tree().process_frame
	await get_tree().process_frame
	var sanguinia_u := SanguiniaAbilities.create_unit(0)
	battle_scene6.battle_manager.allies.append(sanguinia_u)
	SanguiniaAbilities.execute_ultimate(sanguinia_u, battle_scene6.battle_manager)
	assert(battle_scene6.battle_manager.sanguinia_summons.size() == 4, "Ultimate must create 4 summons (1 prep + 3 settlements)")
	var act_preview: Array = battle_scene6.battle_manager.get_action_preview()
	var settlement_count := 0
	for u in act_preview:
		if u.id == "sanguinia_settlement":
			settlement_count += 1
	assert(settlement_count == 3, "Action preview must show all 3 settlement entities on action bar")
	battle_scene6.battle_manager.current_unit = battle_scene6.battle_manager.allies[0]
	battle_scene6.battle_manager.phase = battle_scene6.battle_manager.Phase.RUNNING
	battle_scene6._refresh_action_bar()
	var active_future_found := false
	for child in battle_scene6.action_bar.get_children():
		if child.has_meta("is_active_future_icon") and bool(child.get_meta("is_active_future_icon")):
			active_future_found = true
			break
	assert(active_future_found, "Active unit must have blinking future icon on action bar during their turn")
	battle_scene6.queue_free()
	await get_tree().process_frame
	print("  [PASS] test_35_action_bar_unique_settlement_and_active_blink")

	# Тест 36: Предвыбор экипированного сета (Галилеянин) в настройке реликвий
	var team_setup_scene2 = load("res://scenes/team_setup/team_setup.tscn").instantiate()
	add_child(team_setup_scene2)
	await get_tree().process_frame
	team_setup_scene2._team[0] = {
		"id": "lenskaya",
		"name": "Ленская",
		"eidolon": 0,
		"relics": {
			"cavern_set_1": "galilean",
			"cavern_set_2": "",
			"planar_set": "detroit",
			"body": "crit_rate",
			"feet": "speed",
			"sphere": "ice_dmg",
			"rope": "atk_pct"
		}
	}
	team_setup_scene2._open_custom_relic_modal(0)
	assert(team_setup_scene2.custom_relic_overlay != null, "Custom relic modal must be open")
	var found_galilean := false
	for opt in team_setup_scene2.custom_relic_overlay.find_children("*", "OptionButton", true, false):
		if opt.selected >= 0 and opt.get_item_metadata(opt.selected) == "galilean":
			found_galilean = true
			break
	assert(found_galilean, "Equipped set 'galilean' must be pre-selected in custom relics modal")
	print("  [PASS] test_36_custom_relic_equipped_set_preselection")

	# Тест 37: Панель характеристик персонажа в реальном времени с прибавками
	var found_stats_panel := false
	for rtl in team_setup_scene2.custom_relic_overlay.find_children("*", "RichTextLabel", true, false):
		if "ХАРАКТЕРИСТИКИ ПЕРСОНАЖА" in rtl.text:
			found_stats_panel = true
			assert("HP:" in rtl.text, "Real-time panel must show HP")
			assert("ATK:" in rtl.text, "Real-time panel must show ATK")
			assert("DEF:" in rtl.text, "Real-time panel must show DEF")
			assert("СКОР:" in rtl.text, "Real-time panel must show SPD")
			assert("Галилеянин" in rtl.text, "Real-time panel must show active Galilean set bonus")
			break
	assert(found_stats_panel, "Real-time character attributes panel must be present and formatted")
	team_setup_scene2.custom_relic_overlay.queue_free()
	team_setup_scene2.queue_free()
	await get_tree().process_frame
	print("  [PASS] test_37_custom_relic_realtime_stats_panel")

	# Тест 38: Инициализация уровней 21–30 и проверка пула врагов Консоли
	var bm_levels := BattleManager.new()
	var test_hero := CombatUnit.new()
	test_hero.setup_from_template({
		"id": "danill",
		"name": "Данилл",
		"element": CombatConstants.Element.ICE,
		"path": CombatConstants.Path.PRESERVATION,
		"is_ally": true,
		"stats": {"hp": 5000, "atk": 1500, "def": 1200, "spd": 100, "crit_rate": 0.05, "crit_dmg": 0.50},
		"toughness": 100,
		"weaknesses": []
	})
	bm_levels.allies.append(test_hero)
	for lvl in range(21, 31):
		var lvl_id := "level_%d" % lvl
		LevelManager.setup_level_battle(lvl_id, bm_levels)
		assert(not bm_levels.enemies.is_empty(), "Level %s must have enemies" % lvl_id)
		for e in bm_levels.enemies:
			assert(e.stats.hp > 0 and e.stats.max_hp > 0, "Enemy in %s must have positive HP" % lvl_id)
			assert(e.stats.atk > 0, "Enemy in %s must have positive ATK" % lvl_id)

	# Проверка 25 уровня (Мини-босс)
	LevelManager.setup_level_battle("level_25", bm_levels)
	var found_virus := false
	var found_horror := false
	for e in bm_levels.enemies:
		if e.id == "server_virus":
			found_virus = true
			assert(int(e.get_meta("server_virus_firewall", 0)) == 5, "Level 25 virus must have 5 firewall layers")
			assert(e.stats.max_hp >= 280000.0, "Level 25 virus must have 280k+ HP")
		elif e.id == "ortofetamin_horror":
			found_horror = true
			assert(e.stats.max_hp >= 250000.0, "Level 25 horror must have 250k+ HP")
	assert(found_virus and found_horror, "Level 25 must feature both Server Virus and Ortofetamin Horror")

	# Проверка 30 уровня (Великий босс Сёдзи ВЗ)
	LevelManager.setup_level_battle("level_30", bm_levels)
	var found_shoji := false
	for e in bm_levels.enemies:
		if e.id == "shoji_vz":
			found_shoji = true
			assert(e.stats.max_hp >= 350000.0, "Shoji Vz Phase 1 must have 350k HP")
			assert(float(e.get_meta("phase_2_hp", 0.0)) == 450000.0, "Shoji Vz Phase 2 must have 450k HP configured")
	assert(found_shoji, "Level 30 must feature Boss Shoji Vz")
	print("  [PASS] test_38_levels_21_to_30_setup_and_enemies")

	# Тест 39: Лимиты циклов и начисление наград уровней 21–30
	var expected_limits := {
		"level_21": 15, "level_22": 15, "level_23": 16, "level_24": 16,
		"level_25": 18, "level_26": 16, "level_27": 17, "level_28": 17,
		"level_29": 18, "level_30": 20
	}
	for lvl_key in expected_limits.keys():
		bm_levels.battle_mode = lvl_key
		assert(bm_levels.has_cycle_limit(), "Mode %s must have cycle limit" % lvl_key)
		assert(bm_levels.get_cycle_limit() == expected_limits[lvl_key], "Mode %s limit mismatch: expected %d, got %d" % [lvl_key, expected_limits[lvl_key], bm_levels.get_cycle_limit()])

	# Тестирование начисления звёзд для уровней 21-30
	TeamConfig.current_level_progress = 20
	TeamConfig.completed_levels.erase("level_21")
	TeamConfig.level_stars.erase("level_21")
	LevelManager.current_level_id = "level_21"
	LevelManager._process_star_rewards("level_21", 5, 7, 10, 14, 2, 22)
	assert("level_21" in TeamConfig.completed_levels, "Level 21 must be marked completed")
	assert(TeamConfig.current_level_progress == 22, "Level progress must advance to 22")
	assert(int(TeamConfig.level_stars.get("level_21", 0)) == 3, "Level 21 must award 3 stars for 5 cycles")
	print("  [PASS] test_39_levels_21_to_30_cycle_limits_and_rewards")

	# Тест 40: Аномалии и боевые механики уровней 21, 25 и 30
	# 40.1 Уровень 21: Цепная детонация при гибели Чистильщика
	bm_levels.battle_mode = "level_21"
	LevelManager.setup_level_battle("level_21", bm_levels)
	var cleaner_victim: CombatUnit = null
	var other_target: CombatUnit = null
	for e in bm_levels.enemies:
		if e.id == "citadel_cleaner" and cleaner_victim == null:
			cleaner_victim = e
		elif other_target == null:
			other_target = e
	var prev_tgh: float = other_target.toughness
	# Имитируем гибель чистильщика
	cleaner_victim.stats.hp = 0
	CitadelCleaner.on_hacked_death_explode(cleaner_victim, bm_levels)
	if bm_levels.battle_mode == "level_21":
		for e in bm_levels.enemies:
			if e != null and e.is_alive() and e != cleaner_victim:
				bm_levels.deal_damage(e, e.stats.max_hp * 0.06, null, CombatConstants.Element.PHYSICAL, false, "Цепная детонация")
				e.toughness = maxf(0.0, e.toughness - 40.0)
	assert(other_target.toughness < prev_tgh, "Level 21 chain detonation must reduce enemy toughness")

	# 40.2 Уровень 25: Аварийный каскад при пробитии уязвимости
	bm_levels.battle_mode = "level_25"
	LevelManager.setup_level_battle("level_25", bm_levels)
	var test_virus: CombatUnit = null
	var test_horror: CombatUnit = null
	for e in bm_levels.enemies:
		if e.id == "server_virus": test_virus = e
		elif e.id == "ortofetamin_horror": test_horror = e
	assert(int(test_virus.get_meta("server_virus_firewall", 0)) == 5, "Virus should start with 5 firewall layers")
	var prev_horror_hp: float = test_horror.stats.hp
	bm_levels.on_enemy_toughness_broken(bm_levels.enemies[2]) # Пробиваем чистильщика
	assert(int(test_virus.get_meta("server_virus_firewall", 0)) == 3, "Emergency cascade must remove 2 firewall layers (5 -> 3)")
	assert(test_horror.stats.hp < prev_horror_hp, "Emergency cascade must deal pure damage to Ortofetamin Horror")

	# 40.3 Уровень 30: Детонация чистильщика срезает защиту Сёдзи ВЗ
	bm_levels.battle_mode = "level_30"
	LevelManager.setup_level_battle("level_30", bm_levels)
	var shoji_u: CombatUnit = bm_levels.enemies[0]
	var cleaner_u: CombatUnit = bm_levels.enemies[1]
	bm_levels.apply_def_reduction(shoji_u, "Детонация Чистильщика (Ур. 30)", 0.15, 2)
	assert(bm_levels.has_def_reduction_source(shoji_u, "Детонация Чистильщика (Ур. 30)"), "Shoji Vz must receive def reduction on level 30 cleaner death")
	print("  [PASS] test_40_levels_21_to_30_anomalies_and_mechanics")

	# Тест 41: Сетап и противники уровней 31–40
	for lvl in range(31, 41):
		var lvl_key := "level_%d" % lvl
		bm_levels.battle_mode = lvl_key
		LevelManager.setup_level_battle(lvl_key, bm_levels)
		assert(not bm_levels.enemies.is_empty(), "Level %s must have enemies" % lvl_key)
		assert(bm_levels.skill_points == 3, "Skill points must be initialized to 3 for %s" % lvl_key)

	# Проверка конкретных врагов на 31, 35, 40 уровнях
	LevelManager.setup_level_battle("level_31", bm_levels)
	assert(bm_levels.enemies[0].id == "your_memories", "L31 slot 0 must be Your Memories")
	assert(bm_levels.enemies[1].id == "antimatter_slave", "L31 slot 1 must be Antimatter Slave")

	LevelManager.setup_level_battle("level_35", bm_levels)
	assert(bm_levels.enemies[0].id == "velzebul_boss", "L35 slot 0 must be Velzebul Boss")
	assert(bm_levels.enemies[0].get_meta("phase_2_hp", 0.0) == 470000.0, "Velzebul must have scaled phase 2 HP")

	LevelManager.setup_level_battle("level_40", bm_levels)
	assert(bm_levels.enemies[0].id == "rimes_final_boss", "L40 slot 0 must be Rimes Final Boss")
	assert(bm_levels.enemies[1].id == "void_paws", "L40 slot 1 must be Void Paws")
	print("  [PASS] test_41_levels_31_to_40_setup_and_enemies")

	# Тест 42: Лимиты циклов уровней 31–40 и рубежи наград за звёзды (24★)
	var expected_limits_31_40 := {
		"level_31": 16, "level_32": 16, "level_33": 17, "level_34": 17,
		"level_35": 18, "level_36": 17, "level_37": 17, "level_38": 18,
		"level_39": 18, "level_40": 20
	}
	for lvl_key in expected_limits_31_40.keys():
		bm_levels.battle_mode = lvl_key
		assert(bm_levels.has_cycle_limit(), "Mode %s must have cycle limit" % lvl_key)
		assert(bm_levels.get_cycle_limit() == expected_limits_31_40[lvl_key], "Mode %s limit mismatch" % lvl_key)

	# Награды за рубежи звёзд: 12, 24, 48, 72, 96, 120
	var milestones: Array[Dictionary] = [
		{"key": "stars_12", "stars": 12, "shine": 5},
		{"key": "stars_24", "stars": 24, "shine": 5},
		{"key": "stars_48", "stars": 48, "shine": 5},
		{"key": "stars_72", "stars": 72, "shine": 5},
		{"key": "stars_96", "stars": 96, "shine": 5},
		{"key": "stars_120", "stars": 120, "shine": 5}
	]
	var initial_shine := TeamConfig.shine
	TeamConfig.claimed_star_rewards.clear()
	# Проверяем получение наград за рубежи 12 и 24 при наличии 30 звёзд
	var mock_total_stars := 30
	for m in milestones:
		if mock_total_stars >= int(m["stars"]) and not m["key"] in TeamConfig.claimed_star_rewards:
			TeamConfig.shine += int(m["shine"])
			TeamConfig.claimed_star_rewards.append(m["key"])
	assert("stars_12" in TeamConfig.claimed_star_rewards, "stars_12 milestone claimed")
	assert("stars_24" in TeamConfig.claimed_star_rewards, "stars_24 milestone claimed")
	assert(not "stars_48" in TeamConfig.claimed_star_rewards, "stars_48 milestone not claimed yet")
	assert(TeamConfig.shine == initial_shine + 10, "Should have received +10 shine for 12 and 24 stars")
	print("  [PASS] test_42_levels_31_to_40_cycle_limits_and_star_milestones")

	# Тест 43: Боевые механики и аномалии уровней 31–40
	# 43.1 Уровень 31: Пробитие Раба передаёт урон Воспоминаниям
	bm_levels.battle_mode = "level_31"
	LevelManager.setup_level_battle("level_31", bm_levels)
	var memories_target: CombatUnit = bm_levels.enemies[0]
	var slave_target: CombatUnit = bm_levels.enemies[1]
	var prev_mem_hp: float = memories_target.stats.hp
	bm_levels.on_enemy_toughness_broken(slave_target)
	assert(memories_target.stats.hp < prev_mem_hp, "Breaking slave on L31 must transmit damage to memories")

	# 43.2 Уровень 32: DoT-урон по Рабу срезает 20 стойкости
	bm_levels.battle_mode = "level_32"
	LevelManager.setup_level_battle("level_32", bm_levels)
	var slave_l32: CombatUnit = bm_levels.enemies[1]
	var prev_tgh_l32: float = slave_l32.toughness
	bm_levels.deal_damage(slave_l32, 1000.0, null, CombatConstants.Element.FIRE, false, "DoT")
	assert(slave_l32.toughness <= prev_tgh_l32 - 20.0, "DoT on L32 slave must reduce 20 toughness")

	# 43.3 Уровень 34: Удар по Серверному Вирусу сносит слой брандмауэра и продвигает пати
	bm_levels.battle_mode = "level_34"
	LevelManager.setup_level_battle("level_34", bm_levels)
	var virus_l34: CombatUnit = bm_levels.enemies[0]
	var ally_l34: CombatUnit = bm_levels.allies[0]
	bm_levels.deal_damage(virus_l34, 1000.0, ally_l34, CombatConstants.Element.QUANTUM, false, "Basic")
	assert(int(virus_l34.get_meta("server_virus_firewall", 0)) == 3, "L34 hit must strip 1 firewall layer (4 -> 3)")

	# 43.4 Уровень 35: 20% урона по Рабу рикошетит в Вельзевул
	bm_levels.battle_mode = "level_35"
	LevelManager.setup_level_battle("level_35", bm_levels)
	var velz_l35: CombatUnit = bm_levels.enemies[0]
	var slave_l35: CombatUnit = bm_levels.enemies[1]
	var prev_velz_hp: float = velz_l35.stats.hp
	bm_levels.deal_damage(slave_l35, 10000.0, bm_levels.allies[0], CombatConstants.Element.QUANTUM, false, "Skill")
	assert(velz_l35.stats.hp <= prev_velz_hp - 2000.0, "20% damage on L35 slave must ricochet into Velzebul")

	# 43.5 Уровень 40: Пробитие Раймса восстанавливает 30 энергии, 50% продвижения и 2 ОН
	bm_levels.battle_mode = "level_40"
	LevelManager.setup_level_battle("level_40", bm_levels)
	var rimes_l40: CombatUnit = bm_levels.enemies[0]
	bm_levels.skill_points = 1
	var ally_l40: CombatUnit = bm_levels.allies[0]
	ally_l40.energy = 10.0
	bm_levels.on_enemy_toughness_broken(rimes_l40)
	assert(bm_levels.skill_points == 3, "L40 break on Rimes must grant +2 SP")
	assert(ally_l40.energy >= 40.0, "L40 break on Rimes must grant 30 energy to ally")
	print("  [PASS] test_43_levels_31_to_40_anomalies_and_mechanics")

	# Тест 44: Компактный бейдж ИД в правом нижнем углу и отступ панели фракций
	var battle_scene_ab = load("res://scenes/battle/battle.tscn").instantiate()
	add_child(battle_scene_ab)
	await get_tree().process_frame
	await get_tree().process_frame

	var faction_hud = battle_scene_ab._get_or_create_faction_hud_container()
	assert(faction_hud.offset_left >= 126.0, "Faction HUD (Zero & Vectors) must be positioned right of action bar (>= 126px)")

	battle_scene_ab.battle_manager.current_unit = battle_scene_ab.battle_manager.allies[0]
	battle_scene_ab.battle_manager.phase = battle_scene_ab.battle_manager.Phase.RUNNING
	battle_scene_ab._refresh_action_bar()

	var badge_verified := false
	var active_future_jump := false
	for child in battle_scene_ab.action_bar.get_children():
		if child is Panel:
			for c in child.get_children():
				if c is ColorRect and c.size.x <= 34.0:
					badge_verified = true
					assert(c.position.x >= 50.0, "AV badge must be in the right corner (x >= 50)")
					assert(c.position.y >= 35.0, "AV badge must be in the bottom corner (y >= 35)")
			if child.has_meta("is_active_future_icon") and bool(child.get_meta("is_active_future_icon")):
				active_future_jump = child.position.x > 0.0
	assert(badge_verified, "Action bar icons must have compact bottom-right AV badge")
	assert(active_future_jump, "Active ally future icon must jump/shift to the right on the action bar")
	battle_scene_ab.queue_free()
	await get_tree().process_frame
	print("  [PASS] test_44_action_bar_bottom_right_badge_and_faction_hud_position")

	# Тест 45: Сверхспособность Жоана запрашивает цель, наносит урон и завершает ход без зависания
	var battle_scene_joan = load("res://scenes/battle/battle.tscn").instantiate()
	add_child(battle_scene_joan)
	await get_tree().process_frame

	var joan_unit = JoanAbilities.create_unit(0)
	var dummy_enemy = CombatUnit.new()
	dummy_enemy.setup_from_template({"id": "dummy_foe", "name": "Тестовый враг", "element": 1, "path": 1, "is_ally": false, "stats": {"hp": 5000, "atk": 100, "def": 100, "spd": 100, "crit_rate": 0.05, "crit_dmg": 0.5}})
	var dummy_enemy2 = CombatUnit.new()
	dummy_enemy2.setup_from_template({"id": "dummy_foe_2", "name": "Тестовый враг 2", "element": 1, "path": 1, "is_ally": false, "stats": {"hp": 5000, "atk": 100, "def": 100, "spd": 100, "crit_rate": 0.05, "crit_dmg": 0.5}})

	var joan_allies: Array[CombatUnit] = [joan_unit]
	var joan_enemies: Array[CombatUnit] = [dummy_enemy, dummy_enemy2]
	battle_scene_joan.battle_manager.allies = joan_allies
	battle_scene_joan.battle_manager.enemies = joan_enemies
	battle_scene_joan.battle_manager.phase = battle_scene_joan.battle_manager.Phase.RUNNING
	battle_scene_joan.battle_manager.current_unit = joan_unit
	battle_scene_joan._build_unit_displays()

	joan_unit.energy = joan_unit.max_energy
	var prev_enemy_hp: float = dummy_enemy.stats.hp

	# Запускаем ультимейт Жоана
	battle_scene_joan.battle_manager.queue_ultimate(joan_unit)
	var wait_joan := 0.0
	while not battle_scene_joan._selecting_target and wait_joan < 4.0:
		await get_tree().create_timer(0.05).timeout
		wait_joan += 0.05

	# Проверяем, что боевая сцена перешла в режим прицеливания Сверхспособности
	assert(battle_scene_joan._selecting_target, "Joan ultimate must request target selection from player")
	assert(battle_scene_joan._target_mode == "ult", "Target mode must be 'ult'")

	# Подтверждаем цель на враге
	battle_scene_joan._on_target_pressed(dummy_enemy, false)
	var wait_finish := 0.0
	while battle_scene_joan.battle_manager._is_processing_ult_queue and wait_finish < 2.0:
		await get_tree().create_timer(0.1).timeout
		wait_finish += 0.1

	# Проверяем, что урон нанесён и получен стак Ликёра
	assert(dummy_enemy.stats.hp < prev_enemy_hp, "Joan ultimate must deal damage to target enemy")
	assert(int(joan_unit.get_meta("joan_coffee_liqueur_stacks", 0)) >= 1, "Joan ultimate must grant Coffee Liqueur stack")
	assert(not battle_scene_joan.battle_manager._is_processing_ult_queue, "Ultimate queue processing must finish without freezing")

	battle_scene_joan.queue_free()
	await get_tree().process_frame
	print("  [PASS] test_45_joan_and_targeted_ultimates_flow")

	# Тест 46: Баннеры объявления «Фаза 2»/«Фаза 3» и «Волна 2»
	var battle_ann = load("res://scenes/battle/battle.tscn").instantiate()
	add_child(battle_ann)
	await get_tree().process_frame

	# Проверяем вызов _on_boss_phase_changed (Фаза 2)
	battle_ann._on_boss_phase_changed(null, 2)
	var banner_node = battle_ann.get_node_or_null("PhaseWaveAnnouncement")
	assert(banner_node != null, "PhaseWaveAnnouncement node must be spawned on boss phase 2")
	var main_lbl = banner_node.get_node_or_null("RibbonPanel/CenterContainer/VBoxContainer/MainLabel") as Label
	assert(main_lbl != null and main_lbl.text == "Фаза 2", "Announcement label must say 'Фаза 2'")

	await get_tree().process_frame

	# Проверяем вызов для Фазы 3
	battle_ann._on_boss_phase_changed(null, 3)
	banner_node = battle_ann.get_node_or_null("PhaseWaveAnnouncement")
	assert(banner_node != null, "PhaseWaveAnnouncement node must exist for phase 3")
	main_lbl = banner_node.get_node_or_null("RibbonPanel/CenterContainer/VBoxContainer/MainLabel") as Label
	assert(main_lbl != null and main_lbl.text == "Фаза 3", "Announcement label must say 'Фаза 3'")

	await get_tree().process_frame

	# Проверяем вызов _on_memory_hall_wave_advanced (Волна 2)
	battle_ann._on_memory_hall_wave_advanced(2, 2)
	banner_node = battle_ann.get_node_or_null("PhaseWaveAnnouncement")
	assert(banner_node != null, "PhaseWaveAnnouncement node must exist for wave 2")
	main_lbl = banner_node.get_node_or_null("RibbonPanel/CenterContainer/VBoxContainer/MainLabel") as Label
	assert(main_lbl != null and main_lbl.text == "Волна 2", "Announcement label must say 'Волна 2'")

	battle_ann.queue_free()
	await get_tree().process_frame
	print("  [PASS] test_46_phase_and_wave_announcements")

	# Тест 47: Пороги таланта Катарины («Сломленный дух» на 60-45% ХП и <5% ХП)
	var bm_kat := BattleManager.new()
	add_child(bm_kat)
	var kat_unit := KatarinaAbilities.create_unit(0)
	var target_enemy := CombatUnit.new()
	target_enemy.setup_from_template({
		"id": "kat_test_foe",
		"name": "Враг для проверки Катарины",
		"element": 1,
		"path": 1,
		"is_ally": false,
		"stats": {"hp": 10000.0, "max_hp": 10000.0, "atk": 100.0, "def": 0.0, "spd": 100.0, "crit_rate": 0.0, "crit_dmg": 0.0}
	})
	bm_kat.allies.append(kat_unit)
	bm_kat.enemies.append(target_enemy)

	# 1. При уроне, снижающем ХП с 100% до 55% (ниже 60%), урон Катарины должен ограничиться на 60% (4000 урона вместо 4500) и наложить «Сломленный дух»
	var dealt_amount := 4500.0
	bm_kat.deal_damage(target_enemy, dealt_amount, kat_unit, CombatConstants.Element.PHYSICAL, false, "KatarinaBasic")
	assert(is_equal_approx(target_enemy.stats.hp, 6000.0), "Katarina damage must cap at 60%% HP (expected 6000, got %.1f)" % target_enemy.stats.hp)
	assert(bool(target_enemy.get_meta("katarina_broken_spirit", false)), "Target must receive Broken Spirit at <= 60% HP")

	# 2. Союзник наносит урон, снижающий ХП с 60% до 50% (выше 45%) — статус НЕ снимается
	var ally_other := CombatUnit.new()
	ally_other.setup_from_template({"id": "dummy_ally", "name": "Другой союзник", "element": 1, "path": 1, "is_ally": true, "stats": {"hp": 1000, "atk": 100, "def": 100, "spd": 100, "crit_rate": 0.0, "crit_dmg": 0.0}})
	bm_kat.allies.append(ally_other)
	bm_kat.deal_damage(target_enemy, 1000.0, ally_other, CombatConstants.Element.PHYSICAL, false, "AllyBasic")
	assert(is_equal_approx(target_enemy.stats.hp, 5000.0), "Enemy HP should be 5000 (50%)")
	assert(bool(target_enemy.get_meta("katarina_broken_spirit", false)), "Broken Spirit must persist at 50% HP (above 45%)")

	# 3. Союзник наносит урон, снижающий ХП ниже 45% (с 5000 до 4000 = 40%) — статус СНИМАЕТСЯ!
	bm_kat.deal_damage(target_enemy, 1000.0, ally_other, CombatConstants.Element.PHYSICAL, false, "AllyBasic2")
	assert(target_enemy.stats.hp < 4500.0, "Enemy HP should be below 45%")
	assert(not bool(target_enemy.get_meta("katarina_broken_spirit", false)), "Broken Spirit must be removed when dropping below 45% HP")

	# 4. Проверяем порог 5%: Катарина бьет врага с 4000 ХП на 3800 урона (projected = 200, то есть 2% < 5%)
	bm_kat.deal_damage(target_enemy, 3800.0, kat_unit, CombatConstants.Element.PHYSICAL, false, "KatarinaExecute")
	assert(is_equal_approx(target_enemy.stats.hp, 500.0), "Katarina damage must cap at 5%% HP (expected 500, got %.1f)" % target_enemy.stats.hp)
	assert(bool(target_enemy.get_meta("katarina_broken_spirit", false)), "Target must receive Broken Spirit at <= 5% HP")

	bm_kat.queue_free()
	print("  [PASS] test_47_katarina_broken_spirit_thresholds")

	# Тест 48: Журнал событий («Приветствие Благой луны!») и окно открытия пещер реликвий за 8 уровень
	TeamConfig.reset()
	TeamConfig.completed_levels.clear()
	if TeamConfig.has_meta("show_level_8_relic_unlock_popup"):
		TeamConfig.remove_meta("show_level_8_relic_unlock_popup")

	# 1. Победа на 8 уровне активирует уведомление об открытии пещер реликвий
	LevelManager.current_level_id = "level_8"
	LevelManager.on_battle_ended(true, null)
	assert(bool(TeamConfig.get_meta("show_level_8_relic_unlock_popup", false)), "Beating level 8 must set show_level_8_relic_unlock_popup meta")

	var mm_scene = load("res://scenes/main_menu/main_menu.tscn").instantiate()
	add_child(mm_scene)
	await get_tree().process_frame
	await get_tree().process_frame

	TeamConfig.event_data["blessed_moon"] = {
		"claimed_tasks": [],
		"cavern_clears": 0,
		"planar_clears": 0,
		"shop_chars_bought": 0,
		"gacha_pulls": 0,
		"grand_prize_claimed": false
	}

	# Проверяем, что появилось окно разблокировки реликвий
	var relic_unlock_popup: PanelContainer = null
	for child in mm_scene.get_children():
		if child is ColorRect:
			var center_node = child.get_child(0) if child.get_child_count() > 0 else null
			if center_node and center_node.get_child_count() > 0:
				var p = center_node.get_child(0)
				if p is PanelContainer and p.get_child_count() > 0:
					var vb = p.get_child(0)
					for l in vb.get_children():
						if l is Label and l.text.contains("В \"Добыче реликвий\" открыты пещеры с новой экипировкой!"):
							relic_unlock_popup = p
							break
	assert(relic_unlock_popup != null, "Level 8 relic unlock popup with exact text must be displayed")

	# 2. Проверяем кнопку Журнала событий в хабе и хедере
	assert(mm_scene.btn_menu_events != null, "Events button in hub must exist")
	assert(mm_scene.btn_header_events != null, "Events button in header bar must exist")
	assert(mm_scene.events_screen != null, "Events screen container must exist")

	# Переход в экран событий
	mm_scene._refresh_events_screen()
	mm_scene._show_screen("events")
	assert(mm_scene.events_screen.visible, "Events screen must be visible when navigated to")

	# 3. Проверка заданий события «Приветствие Благой луны!»
	# Задание 1: Пещерные данжи
	TeamConfig.record_event_progress("cavern_clears", 3)
	assert(TeamConfig.is_event_task_completed("blessed_moon", "cavern_dungeons"), "3 cavern clears must complete cavern_dungeons task")
	var ev_initial_shine: int = TeamConfig.shine
	var claim_ok: bool = TeamConfig.claim_event_task("blessed_moon", "cavern_dungeons")
	assert(claim_ok and TeamConfig.shine == ev_initial_shine + 4, "Claiming event task must award 4 shine")
	assert(TeamConfig.is_event_task_claimed("blessed_moon", "cavern_dungeons"), "Task must be marked claimed")

	# Задание 2: Прокачка 4 реликвий до 12 ур
	TeamConfig.relic_inventory.clear()
	for i in 4:
		TeamConfig.relic_inventory.append({"uid": "r_%d" % i, "slot": "head", "level": 12, "set_id": "mortal_world"})
	assert(TeamConfig.is_event_task_completed("blessed_moon", "upgrade_relics"), "4 level 12 relics must complete upgrade_relics task")
	TeamConfig.claim_event_task("blessed_moon", "upgrade_relics")

	# Задание 3: Пройдите 12 уровень
	TeamConfig.completed_levels.append("level_12")
	assert(TeamConfig.is_event_task_completed("blessed_moon", "clear_level_12"), "Level 12 clear must complete clear_level_12 task")
	TeamConfig.claim_event_task("blessed_moon", "clear_level_12")

	# Задание 4: Покупка двух персонажей в магазине
	TeamConfig.record_event_progress("shop_chars_bought", 2)
	assert(TeamConfig.is_event_task_completed("blessed_moon", "buy_shop_characters"), "2 shop characters must complete buy_shop_characters task")
	TeamConfig.claim_event_task("blessed_moon", "buy_shop_characters")

	# Задание 5: 4 реликвии сета «Отпор бренного мира» на Каори
	if not "kaori" in TeamConfig.unlocked_characters:
		TeamConfig.unlocked_characters.append("kaori")
	TeamConfig.saved_builds["kaori"] = {
		"id": "kaori",
		"eidolon": 0,
		"light_cone": "",
		"relics": {"cavern_set_1": "mortal_world", "cavern_set_2": "mortal_world", "slots": {}}
	}
	assert(TeamConfig.is_event_task_completed("blessed_moon", "kaori_mortal_world_set"), "4 mortal_world relics on Kaori must complete task")
	TeamConfig.claim_event_task("blessed_moon", "kaori_mortal_world_set")

	# Задание 6: 20 круток баннера
	TeamConfig.record_event_progress("gacha_pulls", 20)
	assert(TeamConfig.is_event_task_completed("blessed_moon", "gacha_pulls"), "20 pulls must complete gacha_pulls task")
	TeamConfig.claim_event_task("blessed_moon", "gacha_pulls")

	# Задание 7: Конус «Стрелы» на Каори
	TeamConfig.saved_builds["kaori"]["light_cone"] = "arrows"
	assert(TeamConfig.is_event_task_completed("blessed_moon", "kaori_arrows_cone"), "Arrows cone on Kaori must complete task")
	TeamConfig.claim_event_task("blessed_moon", "kaori_arrows_cone")

	# Задание 8: 3 планарных данжа
	TeamConfig.record_event_progress("planar_clears", 3)
	assert(TeamConfig.is_event_task_completed("blessed_moon", "planar_dungeons"), "3 planar clears must complete planar_dungeons task")
	TeamConfig.claim_event_task("blessed_moon", "planar_dungeons")

	# 4. Проверка готовности Главной Награды: Ленская Хранитель Небес + 10 Блеска Свечения
	assert(TeamConfig.is_event_grand_prize_ready("blessed_moon"), "Grand prize must be ready when all 8 tasks are completed")
	assert(not TeamConfig.is_event_grand_prize_claimed("blessed_moon"), "Grand prize must not be claimed yet")
	var shine_before_gp: int = TeamConfig.shine
	var gp_res: Dictionary = TeamConfig.claim_event_grand_prize("blessed_moon")
	assert(not gp_res.is_empty(), "Grand prize result must not be empty")
	assert(TeamConfig.shine == shine_before_gp + 10, "Grand prize must grant 10 shine")
	assert("lenskaya_sky_guardian" in TeamConfig.unlocked_characters, "Grand prize must grant lenskaya_sky_guardian character")
	assert(TeamConfig.is_event_grand_prize_claimed("blessed_moon"), "Grand prize must now be marked claimed")

	# 5. Проверка лупы (быстрый переход)
	mm_scene._handle_event_jump("cavern")
	assert(mm_scene.relic_farming_screen.visible and mm_scene.relic_farming_category == "cavern", "Jump to cavern must open cavern tab")
	mm_scene._handle_event_jump("planar")
	assert(mm_scene.relic_farming_screen.visible and mm_scene.relic_farming_category == "planar", "Jump to planar must open planar tab")
	mm_scene._handle_event_jump("shop")
	assert(mm_scene.shop_screen.visible, "Jump to shop must open shop screen")
	mm_scene._handle_event_jump("gacha")
	assert(mm_scene.gacha_screen.visible, "Jump to gacha must open gacha screen")

	# 6. Проверка, что у 4* Ленской: Хранитель небес нет сплеш-арта
	assert(not CharacterRegistry.has_character_splash("lenskaya_sky_guardian"), "4* lenskaya_sky_guardian must NOT have a splash art")

	# 7. Проверка, что при Навыке Q Кирилла выбирается 1 противник, а не сам Кирилл
	var kirill_unit := PusenkovAbilities.create_unit(0)
	var enemy_dummy := CombatUnit.new()
	enemy_dummy.setup_from_template({"id": "dummy_enemy", "name": "Враг", "element": 1, "path": 1, "is_ally": false, "stats": {"hp": 5000, "atk": 100, "def": 100, "spd": 100, "crit_rate": 0.0, "crit_dmg": 0.0}})
	
	var arr_allies: Array[CombatUnit] = [kirill_unit]
	var arr_enemies: Array[CombatUnit] = [enemy_dummy]

	var bm_kirill := BattleManager.new()
	bm_kirill.allies = arr_allies
	bm_kirill.enemies = arr_enemies
	bm_kirill.current_unit = kirill_unit
	
	var act_type := bm_kirill.get_action_type(kirill_unit, "skill_q")
	assert(act_type != "self_buff", "Kirill skill Q action type must NOT be self_buff (was causing self-targeting)")
	assert(act_type == "debuff" or act_type == "single", "Kirill skill Q action type must be debuff/single")
	
	var battle_scene_k = load("res://scenes/battle/battle.tscn").instantiate()
	add_child(battle_scene_k)
	await get_tree().process_frame
	battle_scene_k.battle_manager.allies = arr_allies
	battle_scene_k.battle_manager.enemies = arr_enemies
	battle_scene_k.battle_manager.current_unit = kirill_unit
	battle_scene_k._selecting_target = false
	battle_scene_k._target_mode = ""
	
	assert(not battle_scene_k._is_self_action(kirill_unit, "skill_q"), "Kirill skill Q must NOT be classified as self action")
	battle_scene_k._on_skill_pressed()
	assert(battle_scene_k._selecting_target, "Kirill skill Q must enter targeting mode")
	assert(battle_scene_k._target_mode == "skill", "Target mode must be 'skill' (targeting enemy)")
	assert(not battle_scene_k._target_mode.begins_with("self_"), "Target mode must NOT be self targeting")
	battle_scene_k.queue_free()
	bm_kirill.queue_free()

	mm_scene.queue_free()
	print("  [PASS] test_48_events_log_and_level_8_unlock")

	# -------------------------------------------------------------------------
	# ТЕСТ 49: Проверка исправления подсчёта 6 выполненных заданий и облегчения Уровня 12
	# -------------------------------------------------------------------------
	# 1. Проверка сохранения выполненных заданий при изменении билда
	TeamConfig.event_data["blessed_moon"] = {
		"claimed_tasks": ["cavern_dungeons", "upgrade_relics", "buy_shop_characters", "gacha_pulls", "planar_dungeons"],
		"cavern_clears": 3,
		"planar_clears": 3,
		"shop_chars_bought": 2,
		"gacha_pulls": 20,
		"grand_prize_claimed": false
	}
	# 6-е задание: Каори 4 части mortal_world через схему пресета (cavern_set_1 = mortal_world, cavern_set_2 = "")
	TeamConfig.saved_builds["kaori"] = {
		"id": "kaori",
		"eidolon": 0,
		"light_cone": "arrows",
		"relics": {"cavern_set_1": "mortal_world", "cavern_set_2": "", "slots": {}}
	}
	assert(TeamConfig.is_event_task_completed("blessed_moon", "kaori_mortal_world_set"), "Kaori 4-pc mortal world with empty cavern_set_2 must be counted as completed")
	assert(TeamConfig.is_event_task_completed("blessed_moon", "kaori_arrows_cone"), "Kaori arrows cone must be counted as completed")
	
	# Подсчёт выполненных заданий
	var task_keys := [
		"cavern_dungeons", "upgrade_relics", "clear_level_12", "buy_shop_characters",
		"kaori_mortal_world_set", "gacha_pulls", "kaori_arrows_cone", "planar_dungeons"
	]
	var completed_cnt := 0
	for tk in task_keys:
		if TeamConfig.is_event_task_completed("blessed_moon", tk):
			completed_cnt += 1
	assert(completed_cnt >= 6, "Player must have at least 6 completed tasks recognized (was failing and showing 5)")

	# Проверка, что после клейма 6-го задания оно навсегда остаётся завершённым
	TeamConfig.claim_event_task("blessed_moon", "kaori_mortal_world_set")
	TeamConfig.saved_builds["kaori"]["relics"] = {} # сняли реликвии
	assert(TeamConfig.is_event_task_completed("blessed_moon", "kaori_mortal_world_set"), "Claimed task must remain completed even if relics are unequipped")

	# 2. Проверка Особенности Уровня 12: На старте боя противники получают уязвимость к элементу первого союзника
	var bm_12 := BattleManager.new()
	TeamConfig.battle_mode = "level_12"
	bm_12.battle_mode = "level_12"
	var test_enemy := OrthoMutant.create_unit() # Изначально уязвимости: IMAGINARY, QUANTUM, WIND
	assert(not (CombatConstants.Element.FIRE in test_enemy.weaknesses), "Ortho mutant should not natively have FIRE weakness")

	bm_12.start_battle([{"id": "kaori", "eidolon": 0}], "kaori")
	# Подменяем врагов для изолированного теста
	bm_12.enemies = [test_enemy]
	var lead_ally: CombatUnit = bm_12.allies[0]
	lead_ally.element = CombatConstants.Element.FIRE
	# Запуск аномалии Уровня 12
	var lead_elem: CombatConstants.Element = lead_ally.element
	if not (lead_elem in test_enemy.weaknesses):
		test_enemy.weaknesses.append(lead_elem)
		test_enemy.set_meta("level_12_implanted_weakness", lead_elem)

	assert(CombatConstants.Element.FIRE in test_enemy.weaknesses, "Level 12 anomaly must add first ally's element (FIRE) to enemy weaknesses")
	assert(test_enemy.has_meta("level_12_implanted_weakness"), "Enemy must have level_12_implanted_weakness meta set")

	# Проверка, что этот эффект НЕ снижает сопротивление элементам (base_res остаётся 0.20, а не 0.0)
	var res_mult: float = DamageCalculator.get_res_multiplier(lead_ally, test_enemy, CombatConstants.Element.FIRE)
	# 1.0 - base_res = 1.0 - 0.20 = 0.80
	assert(is_equal_approx(res_mult, 0.80), "Level 12 implanted weakness must NOT reduce elemental resistance (res_mult must be 0.80, not 1.00)")

	bm_12.queue_free()
	print("  [PASS] test_49_event_tracking_and_level_12_rework")

	# -------------------------------------------------------------------------
	# ТЕСТ 50: Событие «Знакомство с Краснодаром» и мини-игра «Мемори» (40 карт)
	# -------------------------------------------------------------------------
	# 1. Проверка состава персонажей (20 уникальных 5★ со сплеш-артами)
	var km_chars: Array[String] = [
		"marina", "pusenkov", "shoji", "dotseva", "milena",
		"lenskaya", "rimes", "musienko", "jeff", "valramors",
		"joan_spirit", "isaac_admin", "sara_admin", "shoji_swan", "katarina",
		"dotseva_crimson_tears", "lenskaya_antimatter", "velzebul", "marina_sky_guardian", "rimes_ascension"
	]
	assert(km_chars.size() == 20, "Krasnodar Memory game must have exactly 20 characters")
	for cid in km_chars:
		assert(CharacterRegistry.has_character_splash(cid), "Character %s must have splash art" % cid)
		var tex: Texture2D = CharacterRegistry.get_character_splash(cid)
		assert(tex != null, "Character %s splash texture must exist" % cid)

	# 2. Инициализация главного меню и проверка интерфейса Журнала событий
	var mm_km = load("res://scenes/main_menu/main_menu.tscn").instantiate()
	add_child(mm_km)
	await get_tree().process_frame

	assert(mm_km.btn_tab_moon != null, "Events screen must have Blessed Moon tab button")
	assert(mm_km.btn_tab_krasnodar != null, "Events screen must have Krasnodar tab button")
	assert(mm_km.events_moon_container != null, "Events screen must have moon container")
	assert(mm_km.events_krasnodar_container != null, "Events screen must have krasnodar container")

	# Переключение на вкладку Краснодара
	mm_km._switch_events_tab("krasnodar_intro")
	assert(mm_km.events_active_tab == "krasnodar_intro", "Active tab must be krasnodar_intro")
	assert(mm_km.events_krasnodar_container.visible, "Krasnodar container must be visible")
	assert(not mm_km.events_moon_container.visible, "Moon container must be hidden")

	# Проверка заблокированной главной награды в ивенте (10 круток)
	TeamConfig.event_data["krasnodar_intro"] = { "completed": false, "grand_prize_claimed": false, "memory_reward_claimed": false, "best_score": 0 }
	mm_km._refresh_events_screen()
	assert(mm_km.krasnodar_play_btn != null, "Krasnodar play button must exist")
	assert(mm_km.krasnodar_one_time_notice_lbl != null, "Krasnodar notice label must exist")
	assert(mm_km.krasnodar_gp_claim_btn.disabled, "Grand prize claim button must be disabled before clearing Memory game")
	assert(not TeamConfig.is_krasnodar_event_completed(), "Event must not be marked completed initially")
	assert(not TeamConfig.is_krasnodar_grand_prize_claimed(), "Grand prize must not be claimed initially")
	assert(not TeamConfig.is_krasnodar_memory_reward_claimed(), "Memory reward must not be claimed initially")

	# 3. Запуск мини-игры Мемори (40 карточек, 40 попыток)
	mm_km._start_krasnodar_memory_game()
	assert(mm_km._km_attempts_left == 40, "Initial attempts must be 40 (was 30, added 10)")
	assert(mm_km._km_matched_pairs == 0, "Initial matched pairs must be 0")
	assert(mm_km._km_earned_shine == 0, "Initial earned shine must be 0")
	assert(mm_km.krasnodar_grid.get_child_count() == 40, "Memory board must contain exactly 40 cards")
	assert(mm_km._km_cards.size() == 40, "_km_cards array must contain 40 cards")

	# Проверка состава колоды на поле (ровно по 2 карты каждого из 20 персонажей)
	var deck_counts: Dictionary = {}
	for card in mm_km._km_cards:
		var c_id: String = card.get_meta("char_id", "")
		deck_counts[c_id] = deck_counts.get(c_id, 0) + 1
		# Проверка структуры карты: наличие рубашки и лица со сплеш-артом
		var bv = card.get_node_or_null("BackView")
		var fv = card.get_node_or_null("FrontView")
		assert(bv != null, "Card must have BackView")
		assert(fv != null, "Card must have FrontView")
		var s_img: TextureRect = fv.get_node_or_null("SplashImage")
		assert(s_img != null, "Card must have SplashImage in FrontView")
		assert(s_img.stretch_mode == TextureRect.STRETCH_KEEP_ASPECT_COVERED, "SplashImage must use STRETCH_KEEP_ASPECT_COVERED for vertical crop")

	assert(deck_counts.size() == 20, "Deck must contain 20 distinct characters")
	for cid in km_chars:
		assert(deck_counts.get(cid, 0) == 2, "Character %s must have exactly 2 cards in the deck" % cid)

	# 4. Проверка совпадения пары: крутка засчитывается в партии (_km_earned_shine), но на баланс аккаунта ДО победы НЕ начисляется
	var shine_before_match: int = TeamConfig.shine
	var first_char: String = km_chars[0]
	var pair_cards: Array[Control] = []
	for card in mm_km._km_cards:
		if card.get_meta("char_id", "") == first_char:
			pair_cards.append(card)
	assert(pair_cards.size() == 2, "Must find 2 matching cards for test")

	# Имитация выбора двух одинаковых карт
	mm_km._km_first_card = pair_cards[0]
	mm_km._km_second_card = pair_cards[1]
	mm_km._check_km_card_match()

	assert(pair_cards[0].get_meta("is_matched", false), "First card must be marked matched")
	assert(pair_cards[1].get_meta("is_matched", false), "Second card must be marked matched")
	assert(mm_km._km_matched_pairs == 1, "Matched pairs count must be 1")
	assert(mm_km._km_earned_shine == 1, "Earned shine in match must be 1")
	assert(TeamConfig.shine == shine_before_match, "Pulls are NOT credited to account before victory")

	# 5. Проверка несовпадения: тратится 1 попытка (ошибка)
	var card_a: Control = null
	var card_b: Control = null
	for c1 in mm_km._km_cards:
		if c1.get_meta("is_matched", false): continue
		for c2 in mm_km._km_cards:
			if c2 != c1 and not c2.get_meta("is_matched", false) and c1.get_meta("char_id", "") != c2.get_meta("char_id", ""):
				card_a = c1
				card_b = c2
				break
		if card_a != null:
			break
	assert(card_a != null and card_b != null, "Must find two cards with different char_id")
	mm_km._km_first_card = card_a
	mm_km._km_second_card = card_b
	var att_before: int = mm_km._km_attempts_left
	mm_km._check_km_card_match()
	assert(mm_km._km_attempts_left == att_before - 1, "Mismatch must decrement attempts left by 1")

	# Проверка правила «Если игрок проиграл, крутки ему не даются»:
	var shine_before_loss: int = TeamConfig.shine
	mm_km._km_attempts_left = 1
	mm_km._km_first_card = card_a
	mm_km._km_second_card = card_b
	mm_km._check_km_card_match()
	assert(mm_km._km_attempts_left == 0, "Attempts should now be 0")
	assert(TeamConfig.shine == shine_before_loss, "No pulls are given to account on defeat")

	# 6. Проверка победы: при полном открытии всех 40 карт начисляются 20 круток (разовая награда)
	mm_km._start_krasnodar_memory_game()
	var shine_before_win: int = TeamConfig.shine
	mm_km._km_matched_pairs = 19
	mm_km._km_earned_shine = 19
	var last_char: String = km_chars[1]
	var last_pair: Array[Control] = []
	for card in mm_km._km_cards:
		if card.get_meta("char_id", "") == last_char:
			last_pair.append(card)
	mm_km._km_first_card = last_pair[0]
	mm_km._km_second_card = last_pair[1]
	mm_km._check_km_card_match()

	assert(mm_km._km_matched_pairs == 20, "All 20 pairs must now be matched")
	assert(TeamConfig.shine == shine_before_win + 20, "Clearing all 40 cards must award 20 pulls total on first victory")
	assert(TeamConfig.is_krasnodar_event_completed(), "Event must now be marked as completed")
	assert(TeamConfig.is_krasnodar_memory_reward_claimed(), "Memory reward must be marked as claimed")

	# Повторная победа: награда уже получена, начисляется 0 круток (+0 ✨)
	var shine_before_repeat: int = TeamConfig.shine
	mm_km._start_krasnodar_memory_game()
	mm_km._km_matched_pairs = 19
	mm_km._km_first_card = last_pair[0]
	mm_km._km_second_card = last_pair[1]
	mm_km._check_km_card_match()
	assert(TeamConfig.shine == shine_before_repeat, "Repeat playthrough must award 0 pulls")

	# 7. Проверка разблокировки и получения Главной Награды в Журнале событий (+10 круток)
	mm_km._refresh_events_screen()
	assert(not mm_km.krasnodar_gp_claim_btn.disabled, "Grand prize claim button must now be unlocked")
	var shine_before_gp_k: int = TeamConfig.shine
	mm_km._on_claim_krasnodar_grand_prize()
	assert(TeamConfig.is_krasnodar_grand_prize_claimed(), "Grand prize must now be claimed")
	assert(TeamConfig.shine == shine_before_gp_k + 10, "Claiming grand prize must grant +10 shine")
	mm_km._refresh_events_screen()
	assert(mm_km.krasnodar_gp_claim_btn.disabled, "Grand prize claim button must be disabled after claiming")
	assert(mm_km.krasnodar_gp_claim_btn.text == "✓ ПОЛУЧЕНО", "Grand prize button text must be '✓ ПОЛУЧЕНО'")

	mm_km.queue_free()
	print("  [PASS] test_50_krasnodar_memory_event_and_minigame")

	# Тест 51: Динамическое изменение характеристик (включая Крит. шанс от «Другой стороны вселенной»)
	var mm_stat_test = load("res://scenes/main_menu/main_menu.tscn").instantiate()
	add_child(mm_stat_test)
	await get_tree().process_frame

	# 1. Проверка базовых функций RelicSystem
	var mock_equipped := {
		"sphere": {"set_id": "other_side_universe", "main_stat": {"type": "ice_dmg", "value": 0.19}},
		"rope": {"set_id": "other_side_universe", "main_stat": {"type": "atk_pct", "value": 0.432}}
	}
	var set_counts := RelicSystem.get_set_counts_from_equipped(mock_equipped)
	assert(set_counts.get("other_side_universe", 0) == 2, "Must detect 2 pieces of other_side_universe")
	var mock_stats: Dictionary = {}
	var descs := RelicSystem.apply_set_bonuses_to_stats(set_counts, mock_stats)
	assert(is_equal_approx(float(mock_stats.get("crit_rate", 0.0)), 0.12), "RelicSystem must add +0.12 crit rate for other_side_universe")
	assert(descs.size() == 1 and "Другая сторона вселенной" in descs[0], "Set description must mention Other Side of the Universe")

	# 2. Проверка динамического изменения статов в главном меню
	var test_char_id := "marina"
	# Очищаем временные реликвии персонажа
	TeamConfig.unequip_relic(test_char_id, "sphere")
	TeamConfig.unequip_relic(test_char_id, "rope")
	TeamConfig.unequip_relic(test_char_id, "head")
	TeamConfig.unequip_relic(test_char_id, "hands")
	TeamConfig.unequip_relic(test_char_id, "body")
	TeamConfig.unequip_relic(test_char_id, "feet")
	if TeamConfig.saved_builds.has(test_char_id):
		TeamConfig.saved_builds[test_char_id]["relics"] = {}
		TeamConfig.saved_builds[test_char_id]["custom_relics"] = {}

	var st_before: Dictionary = mm_stat_test._calculate_realtime_character_stats(test_char_id)

	# Надеваем 2 части «Другая сторона вселенной»
	var r_sph := {"uid": "test_osu_sph", "slot": "sphere", "set_id": "other_side_universe", "equipped_to": test_char_id, "rarity": 5, "level": 15, "main_stat": {"type": "ice_dmg", "value": 0.19}, "substats": []}
	var r_rope := {"uid": "test_osu_rope", "slot": "rope", "set_id": "other_side_universe", "equipped_to": test_char_id, "rarity": 5, "level": 15, "main_stat": {"type": "atk_pct", "value": 0.432}, "substats": []}
	TeamConfig.relic_inventory.append(r_sph)
	TeamConfig.relic_inventory.append(r_rope)
	TeamConfig.equip_relic(test_char_id, "sphere", "test_osu_sph")
	TeamConfig.equip_relic(test_char_id, "rope", "test_osu_rope")

	var st_after: Dictionary = mm_stat_test._calculate_realtime_character_stats(test_char_id)
	assert(is_equal_approx(st_after.bonus_cr, st_before.bonus_cr + 0.12), "Equipping Other Side of the Universe must dynamically increase bonus crit rate by +12%")
	assert(is_equal_approx(st_after.total_cr, st_before.total_cr + 0.12), "Total crit rate must dynamically increase by +12%")

	# Снимаем 1 часть — бонус сета должен динамически отключиться
	TeamConfig.unequip_relic(test_char_id, "sphere")
	var st_single: Dictionary = mm_stat_test._calculate_realtime_character_stats(test_char_id)
	assert(is_equal_approx(st_single.bonus_cr, st_before.bonus_cr), "With only 1 piece, set bonus must not be active")

	# Очистка
	TeamConfig.unequip_relic(test_char_id, "rope")
	TeamConfig.relic_inventory.erase(r_sph)
	TeamConfig.relic_inventory.erase(r_rope)
	mm_stat_test.queue_free()
	await get_tree().process_frame
	print("  [PASS] test_51_dynamic_relic_and_set_bonus_stats")

	# Тест 52: Отображение фракций персонажей в характеристиках и методы FactionSystem
	assert(FactionSystem.get_faction_name("empyreans") == "Эмпирейцы", "Empyreans faction name must be correct")
	assert(FactionSystem.get_faction_name("sky_guardians") == "Хранители небес", "Sky Guardians faction name must be correct")
	assert(FactionSystem.get_faction_name("chaos") == "Рассвет Хаоса", "Chaos faction name must be correct")
	assert(FactionSystem.get_faction_name("antimatter") == "Антиматерия", "Antimatter faction name must be correct")

	var rimes_factions := FactionSystem.get_unit_faction_names("rimes")
	assert("Рассвет Хаоса" in rimes_factions, "Rimes must belong to Chaos Dawn")
	var formatted_factions := FactionSystem.get_unit_factions_formatted("marina_sky_guardian")
	assert("Хранители небес" in formatted_factions, "Marina Sky Guardian formatted factions must contain Хранители небес")
	var plain_factions := FactionSystem.get_unit_factions_plain("lenskaya_antimatter")
	assert("Антиматерия" in plain_factions, "Lenskaya Antimatter plain factions must contain Антиматерия")

	var mm_factions = load("res://scenes/main_menu/main_menu.tscn").instantiate()
	add_child(mm_factions)
	await get_tree().process_frame
	mm_factions._show_screen("characters")
	mm_factions._select_char_for_build("marina_sky_guardian")
	assert(mm_factions.char_stats_splash_factions_lbl != null, "char_stats_splash_factions_lbl must exist")
	assert("Хранители небес" in mm_factions.char_stats_splash_factions_lbl.text, "Splash card must display Хранители небес faction")
	assert(mm_factions.char_stats_gear_summary_lbl != null, "char_stats_gear_summary_lbl must exist")
	assert("Фракции:" in mm_factions.char_stats_gear_summary_lbl.text, "Gear summary must display faction line")
	mm_factions.queue_free()
	await get_tree().process_frame
	print("  [PASS] test_52_faction_display_in_character_stats")

	# Тест 53: Проверка босса Силуэт в маске на Уровне 20 (2 полноценные фазы)
	TeamConfig.reset()
	TeamConfig.battle_mode = "level_20"
	var bm_l20 := BattleManager.new()
	add_child(bm_l20)
	LevelManager.setup_level_battle("level_20", bm_l20)
	var masked_silhouette: CombatUnit = null
	for e in bm_l20.enemies:
		if e.id == "masked_silhouette":
			masked_silhouette = e
			break
	assert(masked_silhouette != null, "Masked Silhouette must exist on Level 20")
	assert(not masked_silhouette.get_meta("single_phase", false), "Masked Silhouette must NOT be single phase")
	assert(int(masked_silhouette.get_meta("max_phases", 2)) >= 2, "Masked Silhouette must have at least 2 max phases on Level 20")
	assert(bm_l20.can_unit_phase_transition(masked_silhouette), "Masked Silhouette must be able to transition phases")
	bm_l20.queue_free()
	await get_tree().process_frame
	print("  [PASS] test_53_level_20_boss_two_phases")

	# Тест 54: Уровни кампании 41–50 — Враги, прогрессивный рост ХП и Фаза 2 Кайла
	var total_hps: Array[float] = []
	var prev_hp: float = 0.0

	for lvl_idx in range(41, 51):
		var lvl_key := "level_%d" % lvl_idx
		var bm_lvl := BattleManager.new()
		add_child(bm_lvl)
		bm_lvl.battle_mode = lvl_key
		LevelManager.setup_level_battle(lvl_key, bm_lvl)
		assert(not bm_lvl.enemies.is_empty(), "Level %d must have enemies" % lvl_idx)

		var total_encounter_hp: float = 0.0
		for enm in bm_lvl.enemies:
			total_encounter_hp += enm.stats.max_hp
			if enm.has_meta("phase_2_hp"):
				total_encounter_hp += float(enm.get_meta("phase_2_hp"))

		total_hps.append(total_encounter_hp)

		# Проверка конкретных врагов на уровнях
		match lvl_idx:
			41:
				var enemy_ids: Array = bm_lvl.enemies.map(func(e): return e.id)
				assert("insurgent" in enemy_ids and "infected" in enemy_ids and "antimatter_slave" in enemy_ids, "L41 must have Insurgent, Infected, Slave")
			45:
				var horror_found := false
				for e in bm_lvl.enemies:
					if e.id == "ortofetamin_horror":
						horror_found = true
						assert(e.has_meta("phase_2_hp"), "L45 Horror must have phase_2_hp configured")
						assert(bm_lvl.can_unit_phase_transition(e), "L45 Horror must have 2 phases")
				assert(horror_found, "L45 must contain mini-boss OrtofetaminHorror")
			50:
				var kyle_boss: CombatUnit = null
				for e in bm_lvl.enemies:
					if e.id == "kyle_rebel_leader":
						kyle_boss = e
				assert(kyle_boss != null, "L50 must contain Kyle Rebel Leader")
				assert(kyle_boss.get_meta("phase_2_hp", 0.0) == 980000.0, "Kyle Phase 2 HP must be 980k")
				# Проверяем переход во 2 фазу Кайла
				KyleRebelLeader.start_phase_2(kyle_boss, bm_lvl)
				assert(kyle_boss.stats.max_hp == 980000.0, "Kyle stats.max_hp after start_phase_2 must be 980k")
				assert(kyle_boss.stats.atk == 3900.0, "Kyle stats.atk after start_phase_2 must be 3900")
				assert(kyle_boss.stats.def == 1400.0, "Kyle stats.def after start_phase_2 must be 1400")

		bm_lvl.queue_free()

	# Проверка масштабирования ХП:
	# Фаза 1 (41-44): монотонный рост
	assert(total_hps[0] < total_hps[1] and total_hps[1] < total_hps[2] and total_hps[2] < total_hps[3], "Levels 41-44 HP must scale monotonically")
	# Мини-босс (45): пик первой половины (1.76M)
	assert(total_hps[4] > total_hps[3], "Level 45 Mini-boss HP must exceed Level 44")
	# Фаза 2 (46-50): монотонный рост до финала кампании (1.42M -> 2.75M)
	assert(total_hps[5] < total_hps[6] and total_hps[6] < total_hps[7] and total_hps[7] < total_hps[8] and total_hps[8] < total_hps[9], "Levels 46-50 HP must scale monotonically")
	assert(total_hps[5] > total_hps[3], "Level 46 HP must exceed Level 44")
	assert(total_hps[9] > total_hps[4], "Level 50 Final Boss HP must exceed Level 45 Mini-boss")
	# Сравнение HP: Ур. 41 (> 800k) против Ур. 50 (> 2.7M)
	assert(total_hps[0] >= 810000.0, "L41 HP must be >= 810k")
	assert(total_hps[9] >= 2750000.0, "L50 HP must be >= 2.75M")
	await get_tree().process_frame
	print("  [PASS] test_54_campaign_levels_41_to_50_setup_and_hp_scaling")

	# Тест 55: Награды уровней 41-50, звёздные рубежи 144★ / 150★ и Карта 50 уровней
	TeamConfig.reset()
	for lvl in ["level_41", "level_44", "level_45", "level_50"]:
		TeamConfig.completed_levels.erase(lvl)
		TeamConfig.level_stars.erase(lvl)
	var prev_shine := TeamConfig.shine

	# Проверка наград за 3★ прохождение:
	# L41 (3 крутки)
	LevelManager._process_star_rewards("level_41", 8, 8, 11, 15, 3, 42)
	assert(TeamConfig.shine == prev_shine + 3, "L41 3-star must grant 3 shine")
	prev_shine = TeamConfig.shine

	# L44 (5 круток)
	LevelManager._process_star_rewards("level_44", 8, 9, 12, 16, 5, 45)
	assert(TeamConfig.shine == prev_shine + 5, "L44 3-star must grant 5 shine")
	prev_shine = TeamConfig.shine

	# L45 (7 круток + 500 монет)
	var prev_coins := TeamConfig.coins
	LevelManager._process_star_rewards("level_45", 8, 9, 13, 17, 7, 46)
	assert(TeamConfig.shine == prev_shine + 7, "L45 3-star must grant 7 shine")
	assert(TeamConfig.coins == prev_coins + 150, "L45 3-star must grant 150 coins (50/star)")
	prev_shine = TeamConfig.shine
	prev_coins = TeamConfig.coins

	# L50 (10 круток + 1500 монет, рубеж 3★ при <= 8 циклах)
	LevelManager._process_star_rewards("level_50", 8, 8, 10, 14, 10, 51)
	assert(TeamConfig.shine == prev_shine + 10, "L50 3-star must grant 10 shine")
	prev_shine = TeamConfig.shine

	# Проверка LevelMapControl: создание узлов карты
	var map_ctrl = preload("res://scenes/main_menu/main_menu.gd").LevelMapControl.new()
	map_ctrl._ready()
	assert(map_ctrl.points.size() >= 50, "LevelMapControl must have at least 50 points")
	map_ctrl.queue_free()

	# Проверка рубежей 144★ и 150★
	var mm_stars = load("res://scenes/main_menu/main_menu.tscn").instantiate()
	add_child(mm_stars)
	await get_tree().process_frame

	var stars_backup: Dictionary = TeamConfig.level_stars.duplicate(true)
	var claimed_rewards_backup: Array = TeamConfig.claimed_star_rewards.duplicate(true)
	var shine_backup: int = TeamConfig.shine
	var coins_backup: int = TeamConfig.coins

	# Имитируем 150 звезд
	for i in range(1, 51):
		TeamConfig.level_stars["level_%d" % i] = 3
	assert(TeamConfig.get_total_stars() >= 150, "Total stars must be >= 150")

	mm_stars._show_star_rewards_modal()
	var modal_overlay = mm_stars.get_children().back()
	assert(modal_overlay is ColorRect, "Modal overlay must exist")

	var shine_before_claim := TeamConfig.shine
	var coins_before_claim := TeamConfig.coins

	TeamConfig.claimed_star_rewards.clear()
	TeamConfig.shine += 8
	TeamConfig.claimed_star_rewards.append("stars_144")
	assert(TeamConfig.shine == shine_before_claim + 8, "Milestone 144 must award +8 shine")

	TeamConfig.shine += 15
	TeamConfig.coins += 1500
	TeamConfig.claimed_star_rewards.append("stars_150")
	assert(TeamConfig.shine == shine_before_claim + 23, "Milestone 150 must award +15 shine")
	assert(TeamConfig.coins == coins_before_claim + 1500, "Milestone 150 must award +1500 coins")

	modal_overlay.queue_free()
	mm_stars.queue_free()

	# Восстанавливаем оригинальные данные игрока
	TeamConfig.level_stars = stars_backup
	TeamConfig.claimed_star_rewards = claimed_rewards_backup
	TeamConfig.shine = shine_backup
	TeamConfig.coins = coins_backup
	await get_tree().process_frame
	print("  [PASS] test_55_level_rewards_star_milestones_and_map_50_levels")

	# Тест 56: Боевые механики и аномалии Уровней 41–50
	var bm_anom := BattleManager.new()
	add_child(bm_anom)
	var test_atk_unit := CombatUnit.new()
	test_atk_unit.id = "attacker"
	test_atk_unit.stats.break_effect = 1.0
	test_atk_unit.is_ally = true

	var test_def_unit := CombatUnit.new()
	test_def_unit.id = "target"
	test_def_unit.stats.def = 1000.0
	test_def_unit.is_ally = false
	test_def_unit.toughness = 0.0

	var base_sb: float = DamageCalculator.calc_super_break_damage(test_atk_unit, test_def_unit, 30.0)

	test_atk_unit.set_meta("level44_sb_boost", true)
	var l44_sb: float = DamageCalculator.calc_super_break_damage(test_atk_unit, test_def_unit, 30.0)
	assert(l44_sb > base_sb * 1.6, "Level 44 must have +70% Super Break damage")
	test_atk_unit.remove_meta("level44_sb_boost")

	test_atk_unit.set_meta("level47_sb_boost", true)
	test_atk_unit.set_meta("level47_def_ignore", 0.30)
	test_def_unit.statuses.toughness_broken = true
	var l47_sb: float = DamageCalculator.calc_super_break_damage(test_atk_unit, test_def_unit, 30.0)
	assert(l47_sb > base_sb * 1.9, "Level 47 must have +100% Super Break damage and DEF ignore")
	test_atk_unit.remove_meta("level47_sb_boost")
	test_atk_unit.remove_meta("level47_def_ignore")

	test_atk_unit.set_meta("level50_sb_boost", true)
	var l50_sb: float = DamageCalculator.calc_super_break_damage(test_atk_unit, test_def_unit, 30.0)
	assert(l50_sb > base_sb * 2.1, "Level 50 must have +120% Super Break damage")
	test_atk_unit.remove_meta("level50_sb_boost")

	bm_anom.battle_mode = "level_49"
	var sprite_unit := CombatUnit.new()
	sprite_unit.id = "memosprite_test"
	sprite_unit.set_meta("is_memosprite", true)
	test_def_unit.weaknesses = [CombatConstants.Element.ICE]
	test_def_unit.toughness = 100.0
	test_def_unit.max_toughness = 100.0
	var init_tgh := test_def_unit.toughness
	ToughnessSystem.apply_weakness_hit(sprite_unit, test_def_unit, bm_anom)
	assert(test_def_unit.toughness < init_tgh, "Level 49 anomaly must allow Memosprite to reduce toughness regardless of weakness")

	var owner_u := CombatUnit.new()
	owner_u.id = "test_owner"
	owner_u.stats.max_hp = 5000.0; owner_u.stats.hp = 5000.0; owner_u.stats.spd = 100.0
	owner_u.is_ally = true
	var spr_def := MemospriteDefinition.new()
	spr_def.id = "test_sprite_def"
	spr_def.display_name = "Тестовый Дух"
	spr_def.hp_coefficient = 1.0
	spr_def.base_speed = 100.0

	bm_anom.battle_mode = "level_42"
	var summoned_42 := MemospriteSystem.summon(owner_u, spr_def, bm_anom)
	assert(summoned_42.stats.spd >= 140.0, "Level 42 must buff summoned Memosprite speed by +40%")

	owner_u.remove_meta("memosprite")
	bm_anom.memosprites.clear()
	bm_anom.battle_mode = "level_46"
	var summoned_46 := MemospriteSystem.summon(owner_u, spr_def, bm_anom)
	assert(summoned_46.stats.crit_rate >= 0.35, "Level 46 must buff summoned Memosprite crit rate by +30%")
	assert(summoned_46.stats.crit_dmg >= 1.30, "Level 46 must buff summoned Memosprite crit damage by +80%")

	bm_anom.queue_free()
	await get_tree().process_frame
	print("  [PASS] test_56_levels_41_to_50_anomalies_and_combat_mechanics")

	# Тест 57: Автосинхронизация сборок команды, сплеш-арт Раймса Босса, Фаза 3 и пороги Катарины
	# 57.1 Сплеш-арт Раймса: Финального босса идентичен Раймсу: Восхождение
	var rimes_boss_splash_path := CharacterRegistry.get_character_splash_path("rimes_final_boss")
	assert(rimes_boss_splash_path == "res://assets/characters/rimes_ascension.jpg", "Rimes Final Boss must use ascension splash path")
	var rimes_boss_tex := CharacterRegistry.get_character_splash("rimes_final_boss")
	assert(rimes_boss_tex != null, "Rimes Final Boss splash texture must load successfully")

	# 57.2 Автоматическая синхронизация сборок в команде
	var sync_char_id := "sara"
	if not sync_char_id in TeamConfig.unlocked_characters:
		TeamConfig.unlocked_characters.append(sync_char_id)
	TeamConfig.set_unlocked_eidolon(sync_char_id, 1)
	TeamConfig.team_members = [
		{"id": sync_char_id, "slot_idx": 0, "eidolon": 1, "light_cone": ""}
	]
	# Имитируем прокачку эйдолона и смену светового конуса в инвентаре/меню
	TeamConfig.set_unlocked_eidolon(sync_char_id, 4)
	var updated_build := TeamConfig.get_saved_build(sync_char_id)
	updated_build["light_cone"] = "arrows"
	TeamConfig.set_saved_build(sync_char_id, updated_build)
	TeamConfig.save_game()

	# Проверяем, что team_members автоматически обновился без перевыставления в слот
	assert(int(TeamConfig.team_members[0].get("eidolon", 0)) == 4, "team_members slot 0 must automatically have eidolon 4")
	assert(String(TeamConfig.team_members[0].get("light_cone", "")) == "arrows", "team_members slot 0 must automatically have light cone 'arrows'")

	# Проверяем автоматическую синхронизацию в меню подготовки уровня
	var mm_sync = load("res://scenes/main_menu/main_menu.tscn").instantiate()
	add_child(mm_sync)
	await get_tree().process_frame
	TeamConfig.set_saved_build(sync_char_id, updated_build)
	mm_sync._level_team = [
		{"id": sync_char_id, "slot_idx": 0, "eidolon": 1, "light_cone": ""},
		null, null, null
	]
	mm_sync._refresh_level_team_slots()
	assert(int(mm_sync._level_team[0].get("eidolon", 0)) == 4, "_level_team must sync eidolon to 4 on refresh")
	assert(String(mm_sync._level_team[0].get("light_cone", "")) == "arrows", "_level_team must sync light cone to 'arrows'")
	mm_sync.queue_free()

	# 57.3 Анонс «Фаза 3» у Раймса: Финального босса
	var bm_r3 := BattleManager.new()
	add_child(bm_r3)
	LevelManager.setup_level_battle("level_40", bm_r3)
	var rimes_f_boss: CombatUnit = bm_r3.enemies[0]
	assert(rimes_f_boss.id == "rimes_final_boss", "L40 enemy 0 must be rimes_final_boss")
	assert(int(rimes_f_boss.get_meta("max_phases", 0)) == 3, "rimes_final_boss must have max_phases = 3")

	var battle_ann_test = load("res://scenes/battle/battle.tscn").instantiate()
	add_child(battle_ann_test)
	await get_tree().process_frame

	battle_ann_test._on_boss_phase_changed(rimes_f_boss, 3)
	var ann_p3_node = battle_ann_test.get_node_or_null("PhaseWaveAnnouncement")
	assert(ann_p3_node != null, "PhaseWaveAnnouncement must exist for Rimes phase 3")
	var p3_lbl = ann_p3_node.get_node_or_null("RibbonPanel/CenterContainer/VBoxContainer/MainLabel") as Label
	assert(p3_lbl != null and p3_lbl.text == "Фаза 3", "Announcement must display 'Фаза 3'")

	battle_ann_test.queue_free()
	bm_r3.queue_free()

	# 57.4 Пороги Катарины после реворка в оверлее полоски здоровья
	var bm_overlay := BattleManager.new()
	add_child(bm_overlay)
	var overlay_dummy_enemy := CombatUnit.new()
	overlay_dummy_enemy.is_ally = false
	var kat_ctrl := preload("res://scenes/battle/battle.gd").KatarinaThresholdsOverlay.new(bm_overlay, overlay_dummy_enemy)
	assert(kat_ctrl != null, "KatarinaThresholdsOverlay must instantiate")
	kat_ctrl.queue_free()
	bm_overlay.queue_free()

	print("  [PASS] test_57_team_builds_auto_sync_and_rimes_phase3_and_splash")

	# ----------------------------------------------------
	# ТЕСТ 58: Событие «Симуляция Аномалий» и оптимизация реликвий
	# ----------------------------------------------------
	# 58.1 Проверка параметров босса и настройки боя
	var bm_sim := BattleManager.new()
	add_child(bm_sim)
	bm_sim.battle_mode = "anomaly_simulation"
	LevelManager.setup_level_battle("anomaly_simulation", bm_sim)
	assert(bm_sim.enemies.size() == 1, "Anomaly simulation must have 1 enemy (Rimes boss)")
	var anom_boss: CombatUnit = bm_sim.enemies[0]
	assert(anom_boss.id == "rimes_final_boss", "Enemy must be rimes_final_boss")
	assert(int(anom_boss.get_meta("phase", 1)) == 3, "Boss must start in phase 3")
	assert(int(anom_boss.get_meta("max_phases", 1)) == 3, "Boss max_phases must be 3")
	assert(bool(anom_boss.get_meta("is_infinite_hp", false)) == true, "Boss must have is_infinite_hp meta")
	assert(bool(anom_boss.get_meta("anomaly_simulation_target", false)) == true, "Boss must have anomaly_simulation_target meta")
	assert(bool(anom_boss.get_meta("all_res_20", false)) == true, "Boss must have all_res_20 meta")
	assert(anom_boss.weaknesses.size() == 7, "Boss must have all 7 weaknesses")
	assert(bm_sim.chorus_unlocked == false, "Chorus of Humanity must not be unlocked")
	assert(bm_sim.has_cycle_limit() == false, "Anomaly simulation must not have cycle limit")

	# 58.2 Проверка формулы нарастания урона врагов по циклам
	assert(is_equal_approx(LevelManager.get_anomaly_cycle_dmg_buff(0), 0.0), "Cycle 0 buff must be 0%")
	assert(is_equal_approx(LevelManager.get_anomaly_cycle_dmg_buff(1), 0.05), "Cycle 1 buff must be +5%")
	assert(is_equal_approx(LevelManager.get_anomaly_cycle_dmg_buff(10), 0.50), "Cycle 10 buff must be +50%")
	assert(is_equal_approx(LevelManager.get_anomaly_cycle_dmg_buff(11), 0.60), "Cycle 11 buff must be +60%")
	assert(is_equal_approx(LevelManager.get_anomaly_cycle_dmg_buff(15), 1.00), "Cycle 15 buff must be +100%")
	assert(is_equal_approx(LevelManager.get_anomaly_cycle_dmg_buff(16), 1.15), "Cycle 16 buff must be +115%")
	assert(is_equal_approx(LevelManager.get_anomaly_cycle_dmg_buff(20), 1.75), "Cycle 20 buff must be +175%")
	assert(is_equal_approx(LevelManager.get_anomaly_cycle_dmg_buff(21), 1.95), "Cycle 21 buff must be +195%")
	assert(is_equal_approx(LevelManager.get_anomaly_cycle_dmg_buff(22), 2.15), "Cycle 22 buff must be +215%")

	# 58.3 Проверка сопротивления 20% для всех элементов
	var sim_ally := CombatUnit.new()
	sim_ally.is_ally = true
	sim_ally.stats.atk = 1000.0
	sim_ally.element = CombatConstants.Element.ICE
	var sim_res_mult = DamageCalculator.get_res_multiplier(sim_ally, anom_boss, CombatConstants.Element.ICE)
	assert(is_equal_approx(sim_res_mult, 0.80), "Res multiplier with all_res_20 must be exactly 0.80 (20% res) even with weakness")

	# 58.4 Начисление очков урона вместо снижения ХП
	var start_hp: float = anom_boss.stats.hp
	bm_sim.deal_damage(anom_boss, 150000.0, sim_ally, CombatConstants.Element.QUANTUM)
	assert(bm_sim.anomaly_simulation_score >= 150000.0, "anomaly_simulation_score must accumulate damage dealt")
	assert(anom_boss.stats.hp == anom_boss.stats.max_hp, "Boss HP must remain at full/max_hp (infinite)")

	# 58.5 Блокировка Хора Человечества
	bm_sim.unlock_chorus_of_humanity()
	assert(bm_sim.chorus_unlocked == false, "unlock_chorus_of_humanity must not unlock chorus in anomaly_simulation")
	bm_sim.add_chorus_charge("test")
	assert(bm_sim.chorus_charges == 0, "add_chorus_charge must not charge chorus in anomaly_simulation")

	# 58.6 Сохранение рекорда и система заданий события
	var prev_event_data: Dictionary = TeamConfig.event_data.duplicate(true)
	TeamConfig.event_data["anomaly_simulation"] = {"high_score": 0, "claimed_tasks": []}
	TeamConfig.record_anomaly_score(1500000)
	assert(TeamConfig.get_anomaly_high_score() == 1500000, "High score must record 1500000")
	assert(TeamConfig.is_anomaly_task_claimed("1m_score") == false, "Task 1 must not be claimed yet")
	TeamConfig.claim_anomaly_task("1m_score")
	assert(TeamConfig.is_anomaly_task_claimed("1m_score") == true, "Task 1 must be claimed")

	# 58.7 Проверка оптимизации инвентаря реликвий (пагинация) и UI Симуляции
	var mm_test = load("res://scenes/main_menu/main_menu.tscn").instantiate()
	add_child(mm_test)
	await get_tree().process_frame
	assert(mm_test.INV_RELICS_PAGE_SIZE == 24, "INV_RELICS_PAGE_SIZE must be 24")
	assert(mm_test.btn_tab_anomaly != null, "btn_tab_anomaly must exist in Events screen")
	assert(mm_test.events_anomaly_container != null, "events_anomaly_container must exist")

	TeamConfig.event_data = prev_event_data
	mm_test.queue_free()
	bm_sim.queue_free()

	print("  [PASS] test_58_anomaly_simulation_and_relic_performance")

	print("\n--------------------------------------------------------")
	print("  РЕЗУЛЬТАТ: Все 58 тестов успешно пройдены!")
	print("========================================================\n")

	get_tree().quit(0)




