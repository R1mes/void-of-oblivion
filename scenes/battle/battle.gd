extends Control

const LenskayaAntimatterAbilities = preload("res://scripts/characters/lenskaya_antimatter.gd")
const MemoryHallManager = preload("res://scripts/combat/memory_hall_manager.gd")
const SkinRegistry = preload("res://scripts/data/skin_registry.gd")
const DistortionBossVFXScript = preload("res://scripts/ui/distortion_boss_vfx.gd")
const BeelzebubDevourerVFXScript = preload("res://scripts/ui/beelzebub_devourer_vfx.gd")
const JeffGreedBossVFXScript = preload("res://scripts/ui/jeff_greed_boss_vfx.gd")
const JeffGreedBossScript = preload("res://scripts/enemies/jeff_greed_boss.gd")
const PureFictionManager = preload("res://scripts/combat/pure_fiction_manager.gd")
const SicirAbilities = preload("res://scripts/characters/sicir.gd")
const MikhailAbilities = preload("res://scripts/characters/mikhail.gd")
const AutoBattleControllerScript = preload("res://scripts/combat/auto_battle/auto_battle_controller.gd")
const ObsidianBattleV2 = preload("res://scripts/ui/obsidian_battle_v2.gd")
const DotsevaSkyGuardianAbilities = preload("res://scripts/characters/dotseva_sky_guardian.gd")
const SatomiAbilities = preload("res://scripts/characters/satomi.gd")
const JeffLightDevourerAbilities = preload("res://scripts/characters/jeff_light_devourer.gd")
const MusienkoLightDevourerAbilities = preload("res://scripts/characters/musienko_light_devourer.gd")
const MusienkoLDZoneVFXScript = preload("res://scripts/ui/musienko_ld_zone_vfx.gd")
const NaamaLightDevourerAbilities = preload("res://scripts/characters/naama_light_devourer.gd")
const NaamaLDLordVFXScript = preload("res://scripts/ui/naama_ld_lord_vfx.gd")
const DanilLightDevourerAbilities = preload("res://scripts/characters/danil_light_devourer.gd")
const EmpyreanDotsevaBossVFXScript = preload("res://scripts/ui/empyrean_dotseva_boss_vfx.gd")
const EmpyreanSpiritDotsevaBoss = preload("res://scripts/enemies/empyrean_spirit_dotseva.gd")
const CandyPartyManager = preload("res://scripts/combat/candy_party_manager.gd")
const CandyPartyVFXScript = preload("res://scripts/ui/candy_party_vfx.gd")
var _candy_party_vfx: Control = null

@onready var battle_manager: BattleManager = %BattleManager
@onready var allies_container: HBoxContainer = %AlliesContainer
@onready var enemies_container: HBoxContainer = %EnemiesContainer
@onready var action_bar: Control = %ActionBar
@onready var turn_label: Label = %TurnLabel
@onready var arya_label: Label = %AryaLabel
@onready var log_panel: PanelContainer = %LogPanel
@onready var btn_toggle_log: Button = %BtnToggleLog
@onready var log_list: RichTextLabel = %LogList
@onready var skill_points_panel: PanelContainer = %SkillPointsPanel
@onready var skill_points_label: Label = %SkillPointsLabel
@onready var skill_points_pips: HBoxContainer = %SkillPointsPips
@onready var action_panel: PanelContainer = %ActionPanel
@onready var btn_basic: Button = %BtnBasic
@onready var btn_enhanced_basic: Button = %BtnEnhancedBasic
@onready var btn_skill: Button = %BtnSkill
@onready var btn_skill_e: Button = %BtnSkillE
@onready var btn_ult: Button = %BtnUlt
@onready var btn_skills_help: Button = %BtnSkillsHelp
@onready var btn_speed: Button = %BtnSpeed
@onready var skills_panel: PanelContainer = %SkillsPanel
@onready var btn_close_skills: Button = %BtnCloseSkills
@onready var skills_text: RichTextLabel = %SkillsText
@onready var vbox_basic: VBoxContainer = %VBoxBasic
@onready var vbox_skill_q: VBoxContainer = %VBoxSkillQ
@onready var vbox_skill_e: VBoxContainer = %VBoxSkillE
@onready var inspect_overlay: ColorRect = %InspectOverlay
@onready var inspect_title: Label = %InspectTitle
@onready var inspect_stats: RichTextLabel = %InspectStats
@onready var inspect_effects: RichTextLabel = %InspectEffects
@onready var inspect_skills: RichTextLabel = %InspectSkills
@onready var btn_close_inspect: Button = %BtnCloseInspect
@onready var result_panel: PanelContainer = %ResultPanel
@onready var result_label: Label = %ResultLabel
@onready var btn_return: Button = %BtnReturn
@onready var support_panel: PanelContainer = %SupportPanel
@onready var btn_support_action: Button = %BtnSupportAction
@onready var chorus_dark_overlay: ColorRect = %ChorusDarkOverlay
var _chorus_glow_tween: Tween = null

const BGM_DEFAULT_PATH: String = "res://assets/audio/most_wanted.mp3"
const BGM_VELZEBUL_PATH: String = "res://assets/audio/my_heart.mp3"
const BGM_SHOJI_VZ_PATH: String = "res://assets/audio/the_final_overlord.mp3"
const BGM_RIMES_P1_PATH: String = "res://assets/audio/unbridled_growth.mp3"
const BGM_RIMES_CHORUS_PATH: String = "res://assets/audio/hopes_and_dreams.mp3"
const BGM_SILHOUETTE_P1_PATH: String = "res://assets/audio/silhoette_1_phase.mp3"
const BGM_SILHOUETTE_P2_PATH: String = "res://assets/audio/silhoette_2_phase.mp3"
const BGM_NAAMA_P1_PATH: String = "res://assets/audio/naama_phase1.mp3"
const BGM_NAAMA_P2_PATH: String = "res://assets/audio/naama_phase2.mp3"
const BGM_DISTORTION_P1_PATH: String = "res://assets/audio/distortion_boss_phase1.mp3"
const BGM_DISTORTION_P2_PATH: String = "res://assets/audio/distortion_boss_phase2.mp3"
const BGM_PURE_FICTION_PATH: String = "res://assets/audio/soaring_beyond_the_skyline.mp3"
const BGM_BEEL_DEVOURER_P1_PATH: String = "res://assets/audio/hourglass.mp3"
const BGM_BEEL_DEVOURER_P2_PATH: String = "res://assets/audio/nuit_blanche.mp3"
const BGM_JEFF_GREED_PATH: String = "res://assets/audio/jeff_boss_ost.mp3"
const BGM_EMPYREAN_DOTSEVA_PATH: String = "res://assets/audio/empyrean_dotseva_boss_ost.mp3"
const EMPYREAN_DOTSEVA_P1_LOOP_START: float = 56.13
const EMPYREAN_DOTSEVA_P2_START: float = 162.0
const BEEL_BG_P1_PATH: String = "res://assets/backgrounds/velzebul_bg1.jpg"
const BEEL_BG_P2_PATH: String = "res://assets/backgrounds/velzebul_bg2.jpg"
var _bgm_player: AudioStreamPlayer = null
var _current_bgm_path: String = ""
var _is_rimes_battle: bool = false
var _chorus_bgm_triggered: bool = false
var _is_exiting_battle: bool = false
var _rimes_glass_shatter_triggered: bool = false
var _rimes_chorus_fire_triggered: bool = false
var _rimes_void_bg: Control = null
var _is_velzebul_battle: bool = false
var _velzebul_blood_transition_triggered: bool = false
var _velzebul_blood_bg: Control = null
var _is_naama_battle: bool = false
var _naama_bg: Control = null
var _leopard_room_enemy: CombatUnit = null
var _leopard_room_target: CombatUnit = null
var _leopard_kisses_done: int = 0
var _leopard_faded_panels: Array[Control] = []
var _leopard_hud: PanelContainer = null
var _leopard_ally_hp_lbl: Label = null
var _leopard_naama_hp_lbl: Label = null
var _leopard_status_lbl: Label = null
var _btn_leopard_kiss: Button = null
var _leopard_pick_banner: PanelContainer = null
var _leopard_pick_buttons: Array[Button] = []
var _auto_battle_controller: Node = null
var _distortion_boss_vfx: Control = null
var _beelzebub_devourer_vfx: Control = null
var _jeff_greed_boss_vfx: Control = null
var _beel_p2_seq_active: bool = false
var _beel_p2_elapsed_real: float = 0.0
var _beel_p2_unfrozen: bool = false
var _beel_p2_prayer_revealed: bool = false
var _beel_p2_prayer_filled: bool = false
var _beel_p2_forced_fired: bool = false
var _beel_prayer_last_scripted: bool = false
var _prev_moon_prayer_charges: int = 0

const SFX_ULTIMATE_ACTIVATE_PATH: String = "res://assets/audio/ultimate_activate.mp3"
var _ult_sfx_player: AudioStreamPlayer = null

const SFX_DAMAGE_TAKEN_PATH: String = "res://assets/audio/undertale_damage_taken.mp3"
var _damage_sfx_player: AudioStreamPlayer = null
var _last_damage_sfx_time: int = 0

const SFX_CHARACTER_DEATH_PATH: String = "res://assets/audio/fa4811c6c7e5a78.mp3"
var _death_sfx_player: AudioStreamPlayer = null

const BATTLE_BG_PATH: String = "res://assets/battle_bg/battle_background.jpg"
var _battle_bg_texture_rect: TextureRect = null

# === Новые переменные для 3-вкладочного окна Инфо персонажа ===
var _btn_inspect_tab_info: Button
var _btn_inspect_tab_skills: Button
var _btn_inspect_tab_cone: Button
var _inspect_view_info: Control
var _inspect_view_skills: Control
var _inspect_view_cone: Control
var _current_inspect_tab: int = 0

var _inspect_elem_label: Label
var _inspect_path_label: Label
var _inspect_tag_label: Label
var _btn_inspect_header_close: Button

var _inspect_eidolon_rank_label: Label
var _inspect_eidolons_list_vbox: VBoxContainer

var _inspect_cone_card: PanelContainer
var _inspect_cone_stars_label: Label
var _inspect_cone_tier_label: Label
var _inspect_cone_name_label: Label
var _inspect_cone_path_label: Label
var _inspect_cone_carrier_label: Label
var _inspect_cone_desc_text: RichTextLabel
var _inspect_cone_empty_label: RichTextLabel
var _inspect_cone_content_vbox: VBoxContainer

# Динамически создаваемые элементы для графиков урона
var graphs_panel: PanelContainer
var graphs_text: RichTextLabel
var _graphs_open: bool = false
var btn_graphs: Button = null

var factions_panel: PanelContainer
var factions_text: RichTextLabel
var _factions_open: bool = false
var btn_factions: Button = null

var admin_panel: PanelContainer
var _admin_open: bool = false
var _admin_target_option: OptionButton
var _admin_inspect_text: RichTextLabel
var _admin_god_mode_btn: Button

# Адаптивные компактные размеры карточек участников
const ALLY_PANEL_SIZE := Vector2(210, 285)
const MEMOSPRITE_PANEL_SIZE := Vector2(145, 165)
const ENEMY_PANEL_SIZE := Vector2(200, 265)

func _get_panel_size_for_ally(is_memosprite: bool) -> Vector2:
	var memo_count := 0
	if battle_manager != null and "memosprites" in battle_manager:
		for m in battle_manager.memosprites:
			if m != null and m.is_alive():
				memo_count += 1
	if memo_count > 0:
		if is_memosprite:
			return Vector2(145, 165)
		else:
			return Vector2(175, 275)
	return MEMOSPRITE_PANEL_SIZE if is_memosprite else ALLY_PANEL_SIZE

func _get_enemy_priority_rank(unit: CombatUnit) -> int:
	if unit == null or not is_instance_valid(unit):
		return 1
	if bool(unit.get_meta("is_weekly_boss", false)) \
		or unit.id == "rimes_final_boss" \
		or "(Недельный босс)" in unit.display_name:
		return 4
	if bool(unit.get_meta("is_boss", false)) \
		or unit.id in ["void_boss", "masked_silhouette", "server_virus", "shoji_vz", "velzebul_boss", "kyle_rebel_leader", "test_boss"] \
		or unit.id.ends_with("_boss") \
		or "(Босс)" in unit.display_name \
		or "[БОСС" in unit.display_name:
		return 3
	if unit.is_elite \
		or bool(unit.get_meta("is_elite", false)) \
		or unit.id in ["void_elite", "void_armored", "ortho_mutant", "ortofetamin_horror", "your_memories", "insurgent"] \
		or "(Элита)" in unit.display_name:
		return 2
	return 1

func _get_panel_size_for_enemy(unit: CombatUnit) -> Vector2:
	if unit == null:
		return ENEMY_PANEL_SIZE
	var rank := _get_enemy_priority_rank(unit)
	if rank >= 4:
		# Недельный босс (Раймс Финальный Босс и др.)
		return Vector2(265, 340)
	elif rank == 3:
		# Обычный Босс (Сёдзи ВЗ, Вельзевул, Кайл, Серверный Вирус, Повелитель Пустоты и др.)
		return Vector2(235, 305)
	elif rank == 2:
		# Элита (Орто Мутант, Ужас ортофетамина, Бронированный рыцарь и др.)
		return Vector2(205, 270)
	else:
		# Обычные рядовые противники (Рабы Антиматерии, Солдаты, Зараженные, Чистильщики)
		return Vector2(175, 240)

var _unit_panels: Dictionary = {}
var _last_known_unit_centers: Dictionary = {}
var _dead_enemy_positions: Dictionary = {}
var _dead_enemy_replacement_panels: Dictionary = {}
var _selecting_target: bool = false
var _target_mode: String = ""
var _multi_targets: Array[CombatUnit] = []
var _skills_help_open: bool = false
var _targeting_allies: bool = false
var _is_ally_turn_active: bool = false

# Элементы мягкого золотого фона «Формы духа»
var _spirit_vfx_container: Control = null
var _spirit_vfx_active: bool = false

# Элементы свитков Зоны Доцевой • Багровые слёзы
var _doceva_vfx_container: Control = null
var _doceva_vfx_active: bool = false
var _doceva_left_group: Control = null
var _doceva_right_group: Control = null
var _doceva_left_glow: TextureRect = null
var _doceva_right_glow: TextureRect = null
var _doceva_left_scrolls: Array[TextureRect] = []
var _doceva_right_scrolls: Array[TextureRect] = []

# Элементы Зоны «Олимп» (Матвей • Хранитель небес)
var _olymp_vfx_container: Control = null
var _musienko_ld_zone_vfx: Control = null
var _empyrean_dotseva_vfx: Control = null
var _olymp_zone_vfx_active: bool = false

# Переменная для сохранения истинного владельца хода во время прерываний ультами
var _original_active_unit: CombatUnit = null

# Токен прерывания авто-хода Жоана при нажатии Ульты
var _joan_auto_turn_id: int = 0

# Виджет общего пула Векторов Консоли
var faction_hud_vbox: VBoxContainer = null
var console_hud_panel: PanelContainer = null
var console_hud_label: RichTextLabel = null
var antimatter_hud_panel: PanelContainer = null
var antimatter_hud_label: RichTextLabel = null
var moon_maiden_hud_panel: PanelContainer = null
var moon_maiden_hud_label: RichTextLabel = null
var lenskaya_ult_root: Control = null
var lenskaya_ult_panel: PanelContainer = null
var star_guide_modal_root: Control = null

# Виджет «Боевой дух» для Чистого вымысла
var pure_fiction_grit_hud: PanelContainer = null
var pf_grit_bar: ProgressBar = null
var pf_grit_val_lbl: Label = null
var pf_surge_panel: PanelContainer = null
var pf_surge_lbl: Label = null
var pf_desc_lbl: RichTextLabel = null
var pf_cacophony_lbl: Label = null
var pf_score_lbl: Label = null
var _pf_hud_collapsed: bool = false
var pf_details_container: VBoxContainer = null
var pf_compact_container: HBoxContainer = null
var pf_compact_lbl: Label = null
var btn_pf_toggle: Button = null

# Эффект огненных краев экрана во время Всплеска боевого духа
var surge_fire_vignette: Panel = null
var _surge_fire_tween: Tween = null

# Объединенное меню боя
var btn_battle_menu: Button = null
var battle_menu_modal: Control = null

var _log_expanded: bool = false
var _highlighted_unit_panel: PanelContainer = null
var _skill_tooltip_panel: PanelContainer = null
var _skill_tooltip_text: RichTextLabel = null
var _selected_target_unit: CombatUnit = null
var _target_border_style: StyleBoxFlat = null
var _card_anim_time: float = 0.0
var _highlight_start_time: float = 0.0

static func _create_opaque_panel_style() -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.06, 0.08, 0.13, 0.98)
	style.border_color = Color(0.2, 0.75, 0.95, 0.9)
	style.set_border_width_all(2)
	style.set_corner_radius_all(10)
	style.set_content_margin_all(12)
	return style

func _ready() -> void:
	battle_manager.screen_impact_requested.connect(_on_screen_impact_requested)
	btn_basic.pressed.connect(_on_basic_pressed)
	btn_enhanced_basic.pressed.connect(_on_enhanced_basic_pressed)
	btn_skill.pressed.connect(_on_skill_pressed)
	btn_skill_e.pressed.connect(_on_skill_e_pressed)
	btn_ult.pressed.connect(_on_ult_pressed)
	btn_skills_help.pressed.connect(_on_skills_help_pressed)
	btn_close_skills.pressed.connect(_on_skills_help_pressed)
	if is_instance_valid(btn_speed):
		btn_speed.pressed.connect(_on_speed_toggle_pressed)
		Engine.time_scale = 2.0 if TeamConfig.battle_speed_2x else 1.0
		_update_speed_button_visual()
	_auto_battle_controller = AutoBattleControllerScript.new()
	_auto_battle_controller.setup(self)
	btn_close_inspect.pressed.connect(_close_inspect)
	btn_return.pressed.connect(_on_return_pressed)
	btn_toggle_log.pressed.connect(_toggle_log)
	inspect_overlay.gui_input.connect(_on_inspect_overlay_input)
	battle_manager.ult_targeting_requested.connect(_on_ult_targeting_requested)
	battle_manager.ultimate_started.connect(_on_ultimate_started)
	battle_manager.ult_queue_finished.connect(_on_ult_queue_finished)
	battle_manager.set_meta("is_battle_ui_active", true)
	
	battle_manager.enemies_reshuffled.connect(_on_enemies_reshuffled)
	battle_manager.log_added.connect(_on_log)
	battle_manager.turn_started.connect(_on_turn_started)
	battle_manager.turn_ended.connect(_on_turn_ended)
	battle_manager.skill_points_changed.connect(_on_sp_changed)
	battle_manager.battle_ended.connect(_on_battle_ended)
	battle_manager.action_order_changed.connect(_refresh_action_bar)
	battle_manager.action_order_changed.connect(func():
		if _jeff_greed_boss_vfx != null and is_instance_valid(_jeff_greed_boss_vfx) and _jeff_greed_boss_vfx.visible:
			_jeff_greed_boss_vfx.sync_from_battle(battle_manager, _unit_panels)
	)
	battle_manager.unit_updated.connect(_refresh_unit_panel)
	battle_manager.arya_changed.connect(_on_arya_changed)
	battle_manager.combat_text_spawned.connect(_on_combat_text_spawned)
	battle_manager.xaeroh_changed.connect(func(_val):
		_update_antimatter_hud()
		if battle_manager.current_unit and battle_manager.current_unit.is_ally:
			_update_action_buttons(battle_manager.current_unit)
	)
	battle_manager.black_hole_absorption_changed.connect(func(_val): _update_antimatter_hud())
	battle_manager.lenskaya_am_followup_ult_requested.connect(func(u): _show_lenskaya_am_ult_modal(u, true))
	battle_manager.lenskaya_am_supernova_vfx_requested.connect(_on_lenskaya_am_supernova_vfx)
	battle_manager.lenskaya_am_keeper_q_vfx_requested.connect(_on_lenskaya_am_keeper_q_vfx)
	battle_manager.lenskaya_am_warrior_q_vfx_requested.connect(_on_lenskaya_am_warrior_q_vfx)
	battle_manager.lenskaya_am_warrior_e_slash_requested.connect(_on_lenskaya_am_warrior_e_slash)
	battle_manager.lenskaya_am_inverted_exit_requested.connect(_on_lenskaya_am_inverted_exit)
	battle_manager.navigational_signal_vfx_requested.connect(_on_navigational_signal_vfx_requested)
	btn_support_action.pressed.connect(_on_btn_support_action_pressed)
	battle_manager.chorus_charges_changed.connect(_on_chorus_charges_changed)
	battle_manager.chorus_activated.connect(_on_chorus_activated_bgm)
	battle_manager.beel_satiety_changed.connect(_on_beel_satiety_changed)
	battle_manager.beel_satiety_zero_defeat.connect(_on_beel_satiety_zero_defeat)
	battle_manager.moon_prayer_charges_changed.connect(_on_moon_prayer_charges_changed)
	battle_manager.moon_prayer_activated.connect(_on_moon_prayer_activated_ui)
	battle_manager.beel_sacrifice_requested.connect(_on_beel_sacrifice_requested)
	battle_manager.moon_maiden_hits_changed.connect(func(_val): _update_moon_maiden_hud())
	battle_manager.sara_rimes_copy_requested.connect(_on_sara_rimes_copy_requested)
	battle_manager.boss_phase_changed.connect(_on_boss_phase_changed)
	battle_manager.jeff_chorus_triggered.connect(func(): _ensure_jeff_greed_vfx().trigger_ragged_notes_flash())
	battle_manager.memory_hall_wave_advanced.connect(_on_memory_hall_wave_advanced)
	battle_manager.memory_hall_half1_cleared.connect(_on_memory_hall_half1_cleared)
	battle_manager.memory_hall_turbulence_charges_changed.connect(_on_memory_hall_turbulence_charges_changed)
	battle_manager.pure_fiction_score_changed.connect(_on_pure_fiction_score_changed)
	battle_manager.pure_fiction_grit_changed.connect(_on_pure_fiction_grit_changed)
	battle_manager.pure_fiction_half1_cleared.connect(_on_pure_fiction_half1_cleared)
	battle_manager.pure_fiction_wave_advanced.connect(_on_pure_fiction_wave_advanced)
	battle_manager.pure_fiction_enemy_respawned.connect(_on_pure_fiction_enemy_respawned)
	battle_manager.anomaly_score_changed.connect(_on_anomaly_score_changed)
	battle_manager.stellar_assimilation_wave_advanced.connect(_on_stellar_assimilation_wave_advanced)
	battle_manager.candy_party_wave_advanced.connect(_on_candy_party_wave_advanced)
	battle_manager.candy_party_state_changed.connect(_on_candy_party_state_changed)
	battle_manager.candy_party_effect_triggered.connect(_on_candy_party_effect_triggered)
	_init_bgm_player()
	_refresh_support_button()
	if is_instance_valid(enemies_container):
		enemies_container.sort_children.connect(_on_enemies_container_sort_children)

	result_panel.hide()
	action_panel.hide()
	arya_label.hide()
	skills_panel.hide()
	inspect_overlay.hide()
	btn_ult.hide() 
	
	var ab_panel := get_node_or_null("ActionBarPanel") as PanelContainer
	if ab_panel != null:
		ab_panel.add_theme_stylebox_override("panel", StyleBoxEmpty.new())

	# Стилизация панелей непрозрачным стилем
	skills_panel.add_theme_stylebox_override("panel", _create_opaque_panel_style())
	skills_panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	skills_panel.offset_left = 50.0
	skills_panel.offset_top = 50.0
	skills_panel.offset_right = -50.0
	skills_panel.offset_bottom = -50.0
	skills_panel.grow_horizontal = Control.GROW_DIRECTION_BOTH
	skills_panel.grow_vertical = Control.GROW_DIRECTION_BOTH
	skills_panel.z_index = 80
	action_panel.z_index = 15
	inspect_overlay.z_index = 100
	result_panel.z_index = 110

	skill_points_panel.add_theme_stylebox_override("panel", _create_opaque_panel_style())
	log_panel.add_theme_stylebox_override("panel", _create_opaque_panel_style())
	
	# Лог боя свернут по умолчанию
	_log_expanded = false
	log_panel.offset_top = -52.0
	log_panel.offset_right = 240.0
	log_list.hide()

	# Инициализация всплывающего тултипа способности
	_skill_tooltip_panel = PanelContainer.new()
	_skill_tooltip_panel.name = "SkillTooltipPanel"
	_skill_tooltip_panel.visible = false
	_skill_tooltip_panel.z_index = 85
	_skill_tooltip_panel.add_theme_stylebox_override("panel", _create_opaque_panel_style())
	_skill_tooltip_panel.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	_skill_tooltip_panel.offset_left = 320.0
	_skill_tooltip_panel.offset_right = -320.0
	_skill_tooltip_panel.offset_top = -240.0
	_skill_tooltip_panel.offset_bottom = -105.0
	_skill_tooltip_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_skill_tooltip_text = RichTextLabel.new()
	_skill_tooltip_text.bbcode_enabled = true
	_skill_tooltip_text.fit_content = true
	_skill_tooltip_text.scroll_active = true
	_skill_tooltip_text.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_skill_tooltip_text.add_theme_font_size_override("normal_font_size", 13)
	_skill_tooltip_panel.add_child(_skill_tooltip_text)
	add_child(_skill_tooltip_panel)

	btn_basic.mouse_entered.connect(func(): _show_skill_tooltip("basic"))
	btn_basic.mouse_exited.connect(_hide_skill_tooltip)
	btn_enhanced_basic.mouse_entered.connect(func(): _show_skill_tooltip("enhanced_basic"))
	btn_enhanced_basic.mouse_exited.connect(_hide_skill_tooltip)
	btn_skill.mouse_entered.connect(func(): _show_skill_tooltip("skill_q"))
	btn_skill.mouse_exited.connect(_hide_skill_tooltip)
	btn_skill_e.mouse_entered.connect(func(): _show_skill_tooltip("skill_e"))
	btn_skill_e.mouse_exited.connect(_hide_skill_tooltip)
	btn_ult.mouse_entered.connect(func(): _show_skill_tooltip("ult"))
	btn_ult.mouse_exited.connect(_hide_skill_tooltip)
	
	_init_damage_graphs() 
	_setup_inspect_ui()
	_init_battle_background()
	if not TeamConfig.is_admin_battle:
		TeamConfig.sync_team_members_with_saved_builds()
	battle_manager.set_meta("battle_scene", self)
	battle_manager.start_battle(TeamConfig.team_members, TeamConfig.battle_initiator_id)
	if battle_manager.battle_mode.begins_with("candy_party_"):
		_candy_party_vfx = CandyPartyVFXScript.new()
		add_child(_candy_party_vfx)
		_candy_party_vfx.setup(battle_manager.candy_party_level, CandyPartyManager.get_hud_state(battle_manager))
	if battle_manager.battle_mode.begins_with("memory_hall_"):
		TeamConfig.record_daily_quest_progress(DailyQuestManager.TASK_MEMORY, 1)
	_setup_battle_bgm()
	_build_unit_displays()
	for _be in battle_manager.enemies:
		if _be != null and _be.id == "beelzebub_devourer":
			var _bvfx := _ensure_beel_vfx()
			_bvfx.visible = true
			if int(_be.get_meta("phase", 1)) >= 2:
				_bvfx.enable_rose_gold_perimeter_mist()
			if battle_manager.beel_satiety_active:
				_bvfx.update_satiety(battle_manager.beel_satiety, 0.0, true)
			_bvfx.sync_from_boss(_be, _unit_panels.get(_be, null), battle_manager.beel_satiety_active, battle_manager.beel_satiety)
			_refresh_support_button()
			break
	_on_sp_changed(battle_manager.skill_points)
	_refresh_action_bar()
	_init_factions_panel()
	_check_star_guide_selection()
	
	var btn_give_up := Button.new()
	btn_give_up.name = "BtnGiveUp"
	btn_give_up.text = "🏳 Сдаться"
	btn_give_up.pressed.connect(_on_give_up_pressed)
	btn_skills_help.get_parent().add_child(btn_give_up)
	LevelManager.init_tutorial_ui(self)
	_init_spirit_form_vfx()
	_init_doceva_zone_vfx()
	_init_olymp_zone_vfx()
	
	_init_console_hud()
	_init_antimatter_hud()
	_init_admin_panel()
	_init_battle_menu()
	if TeamConfig.experimental_battle_ui:
		var _oa_bv2 := ObsidianBattleV2.new()
		add_child(_oa_bv2)
		_oa_bv2.setup(self, battle_manager)
	_init_surge_fire_vignette()
	if (battle_manager != null and battle_manager.battle_mode.begins_with("pure_fiction_")) or TeamConfig.battle_mode.begins_with("pure_fiction_"):
		_init_pure_fiction_grit_hud()

	var top_bar := btn_skills_help.get_parent() as Control
	if top_bar:
		top_bar.z_index = 20
		move_child(top_bar, -1)

	
func _is_ally_targeting_ult(unit: CombatUnit) -> bool:
	if unit == null:
		return false
	return unit.id in [
		"sara_admin", "danill", "milena", "isaac",
		"isaac_admin", "lenskaya_sky_guardian", "dasha", "dasha_admin",
		"dotseva", "lenskaya", "marina_sky_guardian", "dotseva_sky_guardian", "naama_light_devourer", "matvey_admin", "lenskaya_admin", "rimes_admin"
	]

func _is_self_ult(unit: CombatUnit) -> bool:
	if unit == null:
		return false
	return unit.id in [
		"isaac_admin", "lenskaya_sky_guardian", "dasha", "dotseva", "lenskaya", "mikhail", "lenskaya_admin"
	]

# Обработчик сигнала автоприцеливания при активации ульты
func _on_ult_targeting_requested(unit: CombatUnit) -> void:
	_original_active_unit = battle_manager.current_unit
	battle_manager.current_unit = unit
	_target_mode = "ult"
	_selecting_target = true
	
	var is_self_ult := _is_self_ult(unit)
	var targets_allies_ult := _is_ally_targeting_ult(unit)
	_set_target_buttons_visible(not targets_allies_ult, targets_allies_ult)
	if unit.id == "lenskaya_admin":
		for _u in _unit_panels:
			var _p: PanelContainer = _unit_panels[_u]
			var _btn: Button = _p.get_child(0).get_node_or_null("TargetButton")
			if _btn:
				_btn.visible = (_u == unit)
	if targets_allies_ult:
		if unit.id == "matvey_admin":
			_selected_target_unit = null
			for _a in battle_manager.allies:
				if _a != null and _a.is_alive() and _a != unit and _a.id != "hiki_memosprite":
					_selected_target_unit = _a
					break
		else:
			_selected_target_unit = unit
	else:
		var living_enemies := battle_manager.get_living_enemies()
		if not living_enemies.is_empty():
			var is_aoe_or_blast := unit.id in [
				"marina", "shoji", "naama", "sanguinia", "velzebul",
				"rimes_ascension", "dotseva_crimson_tears", "vika",
				"musienko", "valramors", "shoji_swan", "arseniy_admin",
				"danil_light_devourer"
			]
			if is_aoe_or_blast and living_enemies.size() > 1:
				_selected_target_unit = living_enemies[1]
			else:
				_selected_target_unit = living_enemies[0]
	_update_targeting_visuals()
	
	_set_action_buttons_disabled(true)
	if is_self_ult:
		_on_log("[Усиление Сверхспособности для %s. Нажмите ещё раз, R, Enter или Пробел для подтверждения]" % unit.display_name)
	else:
		_on_log("[Выберите %s для Сверхспособности %s (нажмите ещё раз, R, Пробел или Enter для подтверждения)]" % ["союзника" if targets_allies_ult else "противника", unit.display_name])
	
func _on_give_up_pressed() -> void:
	battle_manager.log_message("🏳 Вы сдались и покинули поле боя.")
	_return_to_previous_screen()
	
func _return_to_previous_screen() -> void:
	if _is_exiting_battle:
		return
	_is_exiting_battle = true
	_set_surge_fire_vignette_active(false)
	_stop_ultimate_sfx()
	if is_instance_valid(btn_return):
		btn_return.disabled = true
	if is_instance_valid(_bgm_player) and _bgm_player.playing:
		var tween: Tween = create_tween()
		if tween != null:
			tween.tween_property(_bgm_player, "volume_db", -60.0, 0.75)
			tween.finished.connect(_finish_return_to_previous_screen)
			return
	_finish_return_to_previous_screen()

func _finish_return_to_previous_screen() -> void:
	Engine.time_scale = 1.0
	_stop_bgm()
	_stop_ultimate_sfx()
	var target_scene := "res://scenes/team_setup/team_setup.tscn"
	if not TeamConfig.is_admin_battle and (TeamConfig.battle_mode.begins_with("level_") or TeamConfig.battle_mode == "fiction" or TeamConfig.battle_mode == "boss" or TeamConfig.battle_mode.begins_with("dungeon_") or TeamConfig.battle_mode.begins_with("planar_") or TeamConfig.battle_mode.begins_with("memory_hall_") or TeamConfig.battle_mode.begins_with("anomaly_simulation") or TeamConfig.battle_mode.begins_with("training_") or TeamConfig.battle_mode.begins_with("pure_fiction_") or TeamConfig.battle_mode.begins_with("stellar_assimilation_") or TeamConfig.battle_mode.begins_with("candy_party_")):
		target_scene = "res://scenes/main_menu/main_menu.tscn"
	get_tree().change_scene_to_file.call_deferred(target_scene)

func _on_speed_toggle_pressed() -> void:
	TeamConfig.battle_speed_2x = not TeamConfig.battle_speed_2x
	TeamConfig.save_game(false)
	Engine.time_scale = 2.0 if TeamConfig.battle_speed_2x else 1.0
	_update_speed_button_visual()

func _update_speed_button_visual() -> void:
	if not is_instance_valid(btn_speed):
		return
	if TeamConfig.battle_speed_2x:
		btn_speed.text = "2x ⏩"
		btn_speed.add_theme_color_override("font_color", Color(0.35, 0.95, 1.0))
	else:
		btn_speed.text = "1x ▶"
		btn_speed.add_theme_color_override("font_color", Color(0.85, 0.85, 0.85))

func _exit_tree() -> void:
	Engine.time_scale = 1.0
	_stop_bgm()
	_stop_ultimate_sfx()

# =============================================================================
# Фоновая музыка (BGM): динамический выбор треков и зацикливание
# =============================================================================
func _init_bgm_player() -> void:
	if _bgm_player == null:
		_bgm_player = AudioStreamPlayer.new()
		_bgm_player.name = "BGMPlayer"
		_bgm_player.bus = "Master"
		_bgm_player.volume_db = -3.0
		add_child(_bgm_player)
		_bgm_player.finished.connect(_on_bgm_finished)

func _setup_battle_bgm() -> void:
	_is_rimes_battle = false
	_chorus_bgm_triggered = false
	_rimes_glass_shatter_triggered = false
	_rimes_chorus_fire_triggered = false
	if is_instance_valid(_rimes_void_bg):
		_rimes_void_bg.queue_free()
		_rimes_void_bg = null
	_is_velzebul_battle = false
	_velzebul_blood_transition_triggered = false
	if is_instance_valid(_velzebul_blood_bg):
		_velzebul_blood_bg.queue_free()
		_velzebul_blood_bg = null
	var has_velzebul: bool = false
	var has_shoji_vz: bool = false
	var has_silhouette: bool = false
	var has_naama: bool = false
	var has_distortion: bool = false
	var has_beel_devourer: bool = false
	var has_jeff_greed: bool = false
	var has_empyrean_dotseva: bool = false
	var silhouette_phase: int = 1
	for enemy in battle_manager.enemies:
		if enemy != null:
			if enemy.id == "rimes_final_boss":
				_is_rimes_battle = true
				break
			elif enemy.id == "masked_silhouette":
				has_silhouette = true
				silhouette_phase = int(enemy.get_meta("phase", 1))
			elif enemy.id == "velzebul_boss":
				has_velzebul = true
			elif enemy.id == "shoji_vz":
				has_shoji_vz = true
			elif enemy.id == "chronomaster_boss":
				has_naama = true
			elif enemy.id == "distortion_boss":
				has_distortion = true
			elif enemy.id == "beelzebub_devourer":
				has_beel_devourer = true
			elif enemy.id == "jeff_greed_boss":
				has_jeff_greed = true
			elif enemy.id == "empyrean_spirit_dotseva":
				has_empyrean_dotseva = true

	if (battle_manager != null and battle_manager.battle_mode.begins_with("candy_party_")) or TeamConfig.battle_mode.begins_with("candy_party_"):
		_play_bgm("res://assets/audio/up_down_left_right.mp3", "Up-Up-Down-Down — Конфетная вечеринка")
		return

	if (battle_manager != null and battle_manager.battle_mode.begins_with("pure_fiction_")) or TeamConfig.battle_mode.begins_with("pure_fiction_"):
		_play_bgm(BGM_PURE_FICTION_PATH, "Soaring Beyond the Skyline — Honkai: Star Rail")
		return

	if _is_rimes_battle:
		_play_bgm(BGM_RIMES_P1_PATH, "Unbridled Growth — HOYO-MiX")
	elif has_silhouette:
		if silhouette_phase >= 2:
			_play_bgm(BGM_SILHOUETTE_P2_PATH, "Силуэт в маске — Фаза 2")
		else:
			_play_bgm(BGM_SILHOUETTE_P1_PATH, "Силуэт в маске — Фаза 1")
	elif has_velzebul:
		_is_velzebul_battle = true
		if _velzebul_blood_bg == null or not is_instance_valid(_velzebul_blood_bg):
			_velzebul_blood_bg = VelzebulBloodBackground.new(self)
			_velzebul_blood_bg.visible = false
			add_child(_velzebul_blood_bg)
			move_child(_velzebul_blood_bg, 1)
		_play_bgm(BGM_VELZEBUL_PATH, "my heart *+ — jdmfessh, nudness")
	elif has_shoji_vz:
		_play_bgm(BGM_SHOJI_VZ_PATH, "The Final Overlord")
	elif has_naama:
		_is_naama_battle = true
		if _naama_bg == null or not is_instance_valid(_naama_bg):
			_naama_bg = NaamaPassionBackground.new(self)
			add_child(_naama_bg)
			move_child(_naama_bg, 1)
		var naama_phase := 1
		for enemy in battle_manager.enemies:
			if enemy != null and enemy.id == "chronomaster_boss":
				naama_phase = int(enemy.get_meta("phase", 1))
				break
		if naama_phase >= 2:
			_play_bgm(BGM_NAAMA_P2_PATH, "Наама • Воплощение похоти — Фаза 2")
		else:
			_play_bgm(BGM_NAAMA_P1_PATH, "Наама • Воплощение похоти — Фаза 1")
	elif has_beel_devourer:
		var beel_phase := 1
		for enemy in battle_manager.enemies:
			if enemy != null and enemy.id == "beelzebub_devourer":
				beel_phase = int(enemy.get_meta("phase", 1))
				break
		if beel_phase >= 2:
			_apply_custom_battle_background(BEEL_BG_P2_PATH)
			_play_bgm(BGM_BEEL_DEVOURER_P2_PATH, "Nuit blanche — Iñigo Montoya")
		else:
			_apply_custom_battle_background(BEEL_BG_P1_PATH)
			_play_bgm(BGM_BEEL_DEVOURER_P1_PATH, "Hourglass — ENMY")
	elif has_jeff_greed:
		_play_bgm(BGM_JEFF_GREED_PATH, "Джефф • Носитель Алчности — Тема босса")
	elif has_empyrean_dotseva:
		_play_bgm(BGM_EMPYREAN_DOTSEVA_PATH, "Дух Эмпирейцев • Доцева — Фаза 1")
	elif has_distortion:
		var dist_phase := 1
		for enemy in battle_manager.enemies:
			if enemy != null and enemy.id == "distortion_boss":
				dist_phase = int(enemy.get_meta("phase", 1))
				break
		if dist_phase >= 2:
			_play_bgm(BGM_DISTORTION_P2_PATH, "Искажение — Фаза 2")
		else:
			_play_bgm(BGM_DISTORTION_P1_PATH, "Искажение — Фаза 1")
	else:
		_play_bgm(BGM_DEFAULT_PATH, "Most Wanted — Honkai: Star Rail")

func _on_boss_phase_changed(boss_unit: CombatUnit, new_phase: int) -> void:
	if (battle_manager != null and battle_manager.battle_mode.begins_with("candy_party_")) or TeamConfig.battle_mode.begins_with("candy_party_"):
		_show_phase_or_wave_announcement("Фаза %d" % new_phase, true, boss_unit)
		return
	if (battle_manager != null and battle_manager.battle_mode.begins_with("pure_fiction_")) or TeamConfig.battle_mode.begins_with("pure_fiction_"):
		_show_phase_or_wave_announcement("Фаза %d" % new_phase, true, boss_unit)
		return

	if boss_unit != null:
		if boss_unit.id == "masked_silhouette":
			if new_phase >= 2:
				_play_bgm(BGM_SILHOUETTE_P2_PATH, "Силуэт в маске — Фаза 2")
			else:
				_play_bgm(BGM_SILHOUETTE_P1_PATH, "Силуэт в маске — Фаза 1")
		elif boss_unit.id == "chronomaster_boss":
			if new_phase >= 2:
				_play_bgm(BGM_NAAMA_P2_PATH, "Наама • Воплощение похоти — Фаза 2")
			else:
				_play_bgm(BGM_NAAMA_P1_PATH, "Наама • Воплощение похоти — Фаза 1")
		elif boss_unit.id == "empyrean_spirit_dotseva":
			if new_phase >= 2:
				if _current_bgm_path != BGM_EMPYREAN_DOTSEVA_PATH:
					_play_bgm(BGM_EMPYREAN_DOTSEVA_PATH, "Дух Эмпирейцев • Доцева — Фаза 2")
				if is_instance_valid(_bgm_player) and _bgm_player.stream != null:
					_bgm_player.play(EMPYREAN_DOTSEVA_P2_START)
		elif boss_unit.id == "jeff_greed_boss":
			if _current_bgm_path != BGM_JEFF_GREED_PATH:
				_play_bgm(BGM_JEFF_GREED_PATH, "Джефф • Носитель Алчности — Тема босса")
			if new_phase >= 2:
				_ensure_jeff_greed_vfx().trigger_phase_2_spotlight()
				_ensure_jeff_greed_vfx().sync_from_battle(battle_manager, _unit_panels)
				for eu in battle_manager.enemies:
					if eu != null:
						_refresh_unit_panel(eu)
		elif boss_unit.id == "distortion_boss":
			if new_phase >= 2:
				_play_bgm(BGM_DISTORTION_P2_PATH, "Искажение — Фаза 2")
			else:
				_play_bgm(BGM_DISTORTION_P1_PATH, "Искажение — Фаза 1")
		elif boss_unit.id == "beelzebub_devourer":
			if new_phase == 2:
				_start_beel_phase2_cinematic()
				_play_bgm(BGM_BEEL_DEVOURER_P2_PATH, "Nuit blanche — Iñigo Montoya")
			elif new_phase >= 3:
				_apply_custom_battle_background(BEEL_BG_P2_PATH)
				_play_bgm(BGM_BEEL_DEVOURER_P2_PATH, "Nuit blanche — Iñigo Montoya")
				_ensure_beel_vfx().play_phase_transition(new_phase)
			else:
				_apply_custom_battle_background(BEEL_BG_P1_PATH)
				_play_bgm(BGM_BEEL_DEVOURER_P1_PATH, "Hourglass — ENMY")
		if boss_unit.get_meta("single_phase", false):
			return
		var max_p: int = int(boss_unit.get_meta("max_phases", 3 if boss_unit.id in ["rimes_final_boss", "beelzebub_devourer"] else 99))
		if max_p < new_phase:
			return
	_show_phase_or_wave_announcement("Фаза %d" % new_phase, true, boss_unit)

func _show_phase_or_wave_announcement(title_text: String, is_boss: bool = true, boss_unit: CombatUnit = null) -> void:
	var old_banner := get_node_or_null("PhaseWaveAnnouncement")
	if old_banner != null and is_instance_valid(old_banner):
		old_banner.name = "OldPhaseWaveAnnouncement"
		old_banner.queue_free()

	var announcement := Control.new()
	announcement.name = "PhaseWaveAnnouncement"
	announcement.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	announcement.mouse_filter = Control.MOUSE_FILTER_IGNORE
	announcement.z_index = 220
	add_child(announcement)

	var bg_dimmer := ColorRect.new()
	bg_dimmer.name = "Dimmer"
	bg_dimmer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg_dimmer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bg_dimmer.color = Color(0.01, 0.02, 0.04, 0.42)
	announcement.add_child(bg_dimmer)

	var ribbon := PanelContainer.new()
	ribbon.name = "RibbonPanel"
	ribbon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ribbon.custom_minimum_size = Vector2(0, 126)
	ribbon.anchor_left = 0.0
	ribbon.anchor_right = 1.0
	ribbon.anchor_top = 0.36
	ribbon.anchor_bottom = 0.36
	ribbon.offset_left = 0
	ribbon.offset_right = 0
	ribbon.offset_top = -63
	ribbon.offset_bottom = 63

	var ribbon_sb := StyleBoxFlat.new()
	if is_boss:
		ribbon_sb.bg_color = Color(0.09, 0.02, 0.04, 0.94)
		ribbon_sb.border_color = Color(1.0, 0.28, 0.28, 0.95)
		ribbon_sb.shadow_color = Color(0.85, 0.15, 0.15, 0.45)
		ribbon_sb.shadow_size = 20
	else:
		ribbon_sb.bg_color = Color(0.02, 0.06, 0.12, 0.94)
		ribbon_sb.border_color = Color(0.30, 0.78, 1.0, 0.95)
		ribbon_sb.shadow_color = Color(0.15, 0.50, 0.95, 0.45)
		ribbon_sb.shadow_size = 20

	ribbon_sb.set_border_width_all(0)
	ribbon_sb.border_width_top = 3
	ribbon_sb.border_width_bottom = 3
	ribbon.add_theme_stylebox_override("panel", ribbon_sb)
	announcement.add_child(ribbon)

	var center := CenterContainer.new()
	center.name = "CenterContainer"
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ribbon.add_child(center)

	var vbox := VBoxContainer.new()
	vbox.name = "VBoxContainer"
	vbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vbox.add_theme_constant_override("separation", 2)
	vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	center.add_child(vbox)

	var sub_label := Label.new()
	sub_label.name = "SubLabel"
	sub_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	sub_label.text = "✦ СМЕНА ФАЗЫ БОССА ✦" if is_boss else "✦ НОВАЯ ВОЛНА ВРАГОВ ✦"
	sub_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sub_label.add_theme_font_size_override("font_size", 14)
	if is_boss:
		sub_label.add_theme_color_override("font_color", Color(1.0, 0.65, 0.65, 0.95))
	else:
		sub_label.add_theme_color_override("font_color", Color(0.65, 0.90, 1.0, 0.95))
	vbox.add_child(sub_label)

	var main_label := Label.new()
	main_label.name = "MainLabel"
	main_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	main_label.text = title_text
	main_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	main_label.add_theme_font_size_override("font_size", 50)
	if is_boss:
		main_label.add_theme_color_override("font_color", Color(1.0, 0.90, 0.35))
		main_label.add_theme_color_override("font_shadow_color", Color(0.70, 0.12, 0.12, 0.85))
		main_label.add_theme_constant_override("shadow_offset_x", 0)
		main_label.add_theme_constant_override("shadow_offset_y", 3)
	else:
		main_label.add_theme_color_override("font_color", Color(0.92, 0.98, 1.0))
		main_label.add_theme_color_override("font_shadow_color", Color(0.12, 0.35, 0.75, 0.85))
		main_label.add_theme_constant_override("shadow_offset_x", 0)
		main_label.add_theme_constant_override("shadow_offset_y", 3)
	vbox.add_child(main_label)

	if is_boss and boss_unit != null:
		var name_label := Label.new()
		name_label.name = "BossNameLabel"
		name_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		name_label.text = "«%s»" % boss_unit.display_name
		name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		name_label.add_theme_font_size_override("font_size", 15)
		name_label.add_theme_color_override("font_color", Color(1.0, 0.80, 0.80, 0.95))
		vbox.add_child(name_label)

	announcement.modulate.a = 0.0
	ribbon.scale = Vector2(0.90, 0.90)
	ribbon.pivot_offset = Vector2(0, 63)

	var tween := announcement.create_tween()
	tween.set_parallel(true)
	tween.tween_property(announcement, "modulate:a", 1.0, 0.32).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tween.tween_property(ribbon, "scale", Vector2(1.0, 1.0), 0.32).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

	tween.chain().tween_interval(1.20)

	tween.chain().set_parallel(true)
	tween.tween_property(announcement, "modulate:a", 0.0, 0.40).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tween.tween_property(ribbon, "scale", Vector2(1.05, 1.05), 0.40).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)

	tween.chain().tween_callback(func():
		if is_instance_valid(announcement):
			announcement.queue_free()
	)

func _on_chorus_activated_bgm(_chosen_ally: CombatUnit) -> void:
	if not _is_rimes_battle or _chorus_bgm_triggered:
		return
	_chorus_bgm_triggered = true
	_play_bgm(BGM_RIMES_CHORUS_PATH, "Hopes And Dreams — Toby Fox (Mash-up)")

func _play_bgm(track_path: String, track_title: String) -> void:
	if ((battle_manager != null and battle_manager.battle_mode.begins_with("candy_party_")) or TeamConfig.battle_mode.begins_with("candy_party_")) and track_path != "res://assets/audio/up_down_left_right.mp3":
		return
	if _current_bgm_path == track_path and _bgm_player != null and _bgm_player.playing:
		return
	_current_bgm_path = track_path
	if _bgm_player == null:
		_init_bgm_player()

	if is_instance_valid(_bgm_player) and _bgm_player.playing:
		_bgm_player.stop()
	
	var stream: AudioStream = null
	var candidate_paths: Array[String] = []
	if track_path == BGM_SILHOUETTE_P2_PATH or track_path.contains("silhoette_2"):
		candidate_paths.append("res://assets/audio/silhoette_2_phase.mp3")
		candidate_paths.append("/Users/rimes/Downloads/silhoette 2 phase.MP3")
		candidate_paths.append("/Users/rimes/Downloads/silhoette 2 phase.mp3")
		candidate_paths.append(ProjectSettings.globalize_path("res://assets/audio/silhoette_2_phase.mp3"))
		candidate_paths.append("res://assets/audio/silhoette_2_phase.wav")
		candidate_paths.append("/Users/rimes/Downloads/silhoette 2 phase.wav")
	elif track_path == BGM_SILHOUETTE_P1_PATH or track_path.contains("silhoette_1"):
		candidate_paths.append("res://assets/audio/silhoette_1_phase.mp3")
		candidate_paths.append("/Users/rimes/Downloads/silhoette 1 phase.MP3")
		candidate_paths.append("/Users/rimes/Downloads/silhoette 1 phase.mp3")
		candidate_paths.append(ProjectSettings.globalize_path("res://assets/audio/silhoette_1_phase.mp3"))
	elif track_path == BGM_NAAMA_P2_PATH or track_path.contains("naama_phase2"):
		candidate_paths.append("res://assets/audio/naama_phase2.mp3")
		candidate_paths.append(ProjectSettings.globalize_path("res://assets/audio/naama_phase2.mp3"))
	elif track_path == BGM_NAAMA_P1_PATH or track_path.contains("naama_phase1"):
		candidate_paths.append("res://assets/audio/naama_phase1.mp3")
		candidate_paths.append(ProjectSettings.globalize_path("res://assets/audio/naama_phase1.mp3"))
	elif track_path == BGM_DISTORTION_P2_PATH or track_path.contains("distortion_boss_phase2"):
		candidate_paths.append("res://assets/audio/distortion_boss_phase2.mp3")
		candidate_paths.append(ProjectSettings.globalize_path("res://assets/audio/distortion_boss_phase2.mp3"))
	elif track_path == BGM_DISTORTION_P1_PATH or track_path.contains("distortion_boss_phase1"):
		candidate_paths.append("res://assets/audio/distortion_boss_phase1.mp3")
		candidate_paths.append(ProjectSettings.globalize_path("res://assets/audio/distortion_boss_phase1.mp3"))
	elif track_path == BGM_PURE_FICTION_PATH or track_path.contains("soaring_beyond_the_skyline"):
		candidate_paths.append("res://assets/audio/soaring_beyond_the_skyline.mp3")
		candidate_paths.append(ProjectSettings.globalize_path("res://assets/audio/soaring_beyond_the_skyline.mp3"))
	elif track_path == BGM_BEEL_DEVOURER_P1_PATH or track_path.contains("hourglass"):
		candidate_paths.append("res://assets/audio/hourglass.mp3")
		candidate_paths.append(ProjectSettings.globalize_path("res://assets/audio/hourglass.mp3"))
		candidate_paths.append("res://assets/audio/beelzebub_phase1.mp3")
		candidate_paths.append("res://assets/audio/unbridled_growth.mp3")
	elif track_path == BGM_BEEL_DEVOURER_P2_PATH or track_path.contains("nuit_blanche"):
		candidate_paths.append("res://assets/audio/nuit_blanche.mp3")
		candidate_paths.append(ProjectSettings.globalize_path("res://assets/audio/nuit_blanche.mp3"))
		candidate_paths.append("res://assets/audio/beelzebub_phase2.mp3")
		candidate_paths.append("res://assets/audio/the_final_overlord.mp3")
	elif track_path == BGM_JEFF_GREED_PATH or track_path.contains("jeff_boss_ost"):
		candidate_paths.append("res://assets/audio/jeff_boss_ost.mp3")
		candidate_paths.append(ProjectSettings.globalize_path("res://assets/audio/jeff_boss_ost.mp3"))
	else:
		candidate_paths.append(track_path)
		candidate_paths.append(ProjectSettings.globalize_path(track_path))
		
	for p in candidate_paths:
		if p.is_empty():
			continue
		if ResourceLoader.exists(p):
			var res = load(p)
			if res is AudioStream:
				stream = res
				break
		elif FileAccess.file_exists(p) and p.to_lower().ends_with(".mp3"):
			var bytes := FileAccess.get_file_as_bytes(p)
			if not bytes.is_empty():
				var mp3 := AudioStreamMP3.new()
				mp3.data = bytes
				mp3.loop = true
				stream = mp3
				break
		elif FileAccess.file_exists(p) and p.to_lower().ends_with(".wav"):
			var bytes := FileAccess.get_file_as_bytes(p)
			if not bytes.is_empty() and bytes.size() > 44:
				var wav := AudioStreamWAV.new()
				var channels: int = bytes.decode_u16(22)
				var sample_rate: int = bytes.decode_u32(24)
				var bits_per_sample: int = bytes.decode_u16(34)
				wav.format = AudioStreamWAV.FORMAT_16_BITS if bits_per_sample == 16 else AudioStreamWAV.FORMAT_8_BITS
				wav.stereo = (channels == 2)
				wav.mix_rate = sample_rate
				wav.data = bytes.slice(44)
				wav.loop_mode = AudioStreamWAV.LOOP_FORWARD
				stream = wav
				break

	if stream != null:
		if is_instance_valid(_bgm_player):
			if _bgm_player.playing:
				_bgm_player.stop()
			if stream is AudioStreamMP3:
				(stream as AudioStreamMP3).loop = true
			elif stream is AudioStreamWAV:
				(stream as AudioStreamWAV).loop_mode = AudioStreamWAV.LOOP_FORWARD
			_bgm_player.stream = stream
			_bgm_player.volume_db = -3.0
			if _bgm_player.is_inside_tree():
				_bgm_player.play(0.0)
		if track_title != "":
			battle_manager.log_message("🎵 Звучит тема битвы: %s!" % track_title)

func _on_bgm_finished() -> void:
	if _current_bgm_path != "" and is_instance_valid(_bgm_player) and _bgm_player.stream != null:
		if _current_bgm_path == BGM_EMPYREAN_DOTSEVA_PATH:
			var emp_b := EmpyreanSpiritDotsevaBoss.get_boss_unit(battle_manager) if battle_manager != null else null
			var emp_p: int = int(emp_b.get_meta("phase", 1)) if emp_b != null else 1
			_bgm_player.play(EMPYREAN_DOTSEVA_P2_START if emp_p >= 2 else EMPYREAN_DOTSEVA_P1_LOOP_START)
		else:
			_bgm_player.play()

func _stop_bgm() -> void:
	_current_bgm_path = ""
	if is_instance_valid(_bgm_player):
		_bgm_player.stop()

func _play_ultimate_sfx() -> void:
	if _ult_sfx_player == null:
		_ult_sfx_player = AudioStreamPlayer.new()
		_ult_sfx_player.name = "UltimateSFXPlayer"
		_ult_sfx_player.bus = "Master"
		add_child(_ult_sfx_player)
	var path: String = "res://assets/audio/ultimate_activate.wav"
	if not ResourceLoader.exists(path):
		path = SFX_ULTIMATE_ACTIVATE_PATH
	if not ResourceLoader.exists(path):
		path = "res://assets/audio/0928.mp3"
	if ResourceLoader.exists(path):
		var stream: AudioStream = load(path) as AudioStream
		if stream != null:
			if stream is AudioStreamMP3:
				(stream as AudioStreamMP3).loop = false
			elif stream is AudioStreamWAV:
				(stream as AudioStreamWAV).loop_mode = AudioStreamWAV.LOOP_DISABLED
			_ult_sfx_player.stream = stream
			_ult_sfx_player.volume_db = -5.0
			_ult_sfx_player.play()

func _stop_ultimate_sfx() -> void:
	if is_instance_valid(_ult_sfx_player):
		_ult_sfx_player.stop()

func _play_damage_sfx() -> void:
	if not TeamConfig.damage_sfx_enabled:
		return
	var now: int = Time.get_ticks_msec()
	# Дросселирование, чтобы при множественных тиках урона звук не оглушал (не чаще раз в 35 мс)
	if now - _last_damage_sfx_time < 35:
		return
	_last_damage_sfx_time = now

	if _damage_sfx_player == null or not is_instance_valid(_damage_sfx_player):
		_damage_sfx_player = AudioStreamPlayer.new()
		_damage_sfx_player.name = "DamageSFXPlayer"
		_damage_sfx_player.bus = "Master"
		_damage_sfx_player.max_polyphony = 4
		add_child(_damage_sfx_player)

	if not ResourceLoader.exists(SFX_DAMAGE_TAKEN_PATH):
		return

	if _damage_sfx_player.stream == null:
		var stream: AudioStream = load(SFX_DAMAGE_TAKEN_PATH) as AudioStream
		if stream != null and stream is AudioStreamMP3:
			(stream as AudioStreamMP3).loop = false
		_damage_sfx_player.stream = stream
	_damage_sfx_player.volume_db = -22.0

	if _damage_sfx_player.stream != null:
		_damage_sfx_player.play()

func _play_character_death_sfx() -> void:
	if _death_sfx_player == null or not is_instance_valid(_death_sfx_player):
		_death_sfx_player = AudioStreamPlayer.new()
		_death_sfx_player.name = "CharacterDeathSFXPlayer"
		_death_sfx_player.bus = "Master"
		add_child(_death_sfx_player)

	var path := SFX_CHARACTER_DEATH_PATH
	if not ResourceLoader.exists(path):
		path = "res://assets/audio/character_death.mp3"
	if not ResourceLoader.exists(path):
		return

	if _death_sfx_player.stream == null:
		var stream: AudioStream = load(path) as AudioStream
		if stream != null and stream is AudioStreamMP3:
			(stream as AudioStreamMP3).loop = false
		_death_sfx_player.stream = stream
		_death_sfx_player.volume_db = -8.0

	if _death_sfx_player.stream != null:
		_death_sfx_player.play()

func _on_unit_died(unit: CombatUnit) -> void:
	if unit != null and unit.is_ally and not (unit is Memosprite) and not unit.is_alive():
		if not unit.has_meta("death_sfx_played"):
			unit.set_meta("death_sfx_played", true)
			_play_character_death_sfx()

func _process(delta: float) -> void:
	_card_anim_time += delta
	_update_card_idle_dynamics(delta)
	_check_rimes_glass_shatter()
	_check_rimes_chorus_fire_transition()
	_check_velzebul_blood_transition()
	_check_silhouette_bgm_phase()
	if _current_bgm_path == BGM_BEEL_DEVOURER_P2_PATH and is_instance_valid(_bgm_player) and _bgm_player.playing and _bgm_player.stream != null:
		var nb_len: float = _bgm_player.stream.get_length()
		if nb_len > 15.0 and _bgm_player.get_playback_position() >= nb_len - 5.2:
			_bgm_player.play(0.0)
	if _current_bgm_path == BGM_EMPYREAN_DOTSEVA_PATH and is_instance_valid(_bgm_player) and _bgm_player.playing and _bgm_player.stream != null:
		var emp_b_bgm := EmpyreanSpiritDotsevaBoss.get_boss_unit(battle_manager) if battle_manager != null else null
		if emp_b_bgm != null and int(emp_b_bgm.get_meta("phase", 1)) == 1:
			if _bgm_player.get_playback_position() >= EMPYREAN_DOTSEVA_P2_START:
				_bgm_player.play(EMPYREAN_DOTSEVA_P1_LOOP_START)
	if _beel_p2_seq_active:
		_update_beel_phase2_scripted_sequence(delta)
	if _selecting_target and _selected_target_unit != null:
		var targets_to_redraw: Array[CombatUnit] = [_selected_target_unit]
		for sec in _get_affected_secondary_targets(_selected_target_unit):
			if sec != null and not targets_to_redraw.has(sec):
				targets_to_redraw.append(sec)
		for u in _multi_targets:
			if u != null and not targets_to_redraw.has(u):
				targets_to_redraw.append(u)
		for t_unit in targets_to_redraw:
			if t_unit != null and _unit_panels.has(t_unit):
				var p: PanelContainer = _unit_panels[t_unit]
				if is_instance_valid(p):
					var ret := p.get_node_or_null("TargetReticle") as Control
					if is_instance_valid(ret):
						ret.queue_redraw()

func _check_rimes_glass_shatter() -> void:
	if not _is_rimes_battle or _rimes_glass_shatter_triggered:
		return
	if is_instance_valid(_bgm_player) and _bgm_player.playing and _current_bgm_path == BGM_RIMES_P1_PATH:
		var pos: float = _bgm_player.get_playback_position()
		if pos >= 11.05:
			_trigger_rimes_glass_shatter()

func _trigger_rimes_glass_shatter() -> void:
	if _rimes_glass_shatter_triggered:
		return
	_rimes_glass_shatter_triggered = true

	# Создаем персистентный фон Пустоты под сценой боя (скрыт до момента взрыва осколков)
	if _rimes_void_bg == null or not is_instance_valid(_rimes_void_bg):
		_rimes_void_bg = RimesVoidBackground.new()
		_rimes_void_bg.visible = false
		add_child(_rimes_void_bg)
		move_child(_rimes_void_bg, 1)

	# Запускаем зрелищный эффект растрескивания стекла и разлета осколков
	var shatter_vfx := RimesGlassShatterVFX.new(self)
	add_child(shatter_vfx)

	battle_manager.log_message("⚡ [Реальность раскалывается под натиском Пустоты!]")

func _on_rimes_glass_break_moment() -> void:
	if is_instance_valid(_battle_bg_texture_rect):
		_battle_bg_texture_rect.visible = false
	var bg_overlay := get_node_or_null("Background/BattleBgDarkOverlay") as CanvasItem
	if is_instance_valid(bg_overlay):
		bg_overlay.visible = false
	if is_instance_valid(_rimes_void_bg):
		_rimes_void_bg.visible = true
		_rimes_void_bg.modulate.a = 1.0
	var bg_node := get_node_or_null("Background") as ColorRect
	if is_instance_valid(bg_node):
		bg_node.color = Color(0.008, 0.004, 0.012, 1.0)

func _check_rimes_chorus_fire_transition() -> void:
	if not _is_rimes_battle or _rimes_chorus_fire_triggered:
		return
	if not _chorus_bgm_triggered or _current_bgm_path != BGM_RIMES_CHORUS_PATH:
		return
	if is_instance_valid(_bgm_player) and _bgm_player.playing:
		var pos: float = _bgm_player.get_playback_position()
		if pos >= 21.0:
			_start_rimes_chorus_fire_transition()

func _check_silhouette_bgm_phase() -> void:
	if battle_manager == null:
		return
	if battle_manager.battle_mode.begins_with("pure_fiction_") or TeamConfig.battle_mode.begins_with("pure_fiction_"):
		return
	for enemy in battle_manager.enemies:
		if enemy != null and enemy.id == "masked_silhouette":
			var cur_p: int = int(enemy.get_meta("phase", 1))
			if cur_p >= 2 and _current_bgm_path != BGM_SILHOUETTE_P2_PATH:
				_play_bgm(BGM_SILHOUETTE_P2_PATH, "Силуэт в маске — Фаза 2")
			elif cur_p == 1 and _current_bgm_path != BGM_SILHOUETTE_P1_PATH and not _current_bgm_path.contains("silhoette_2"):
				_play_bgm(BGM_SILHOUETTE_P1_PATH, "Силуэт в маске — Фаза 1")
			break
		elif enemy != null and enemy.id == "chronomaster_boss":
			var cur_p: int = int(enemy.get_meta("phase", 1))
			if cur_p >= 2 and _current_bgm_path != BGM_NAAMA_P2_PATH:
				_play_bgm(BGM_NAAMA_P2_PATH, "Наама • Воплощение похоти — Фаза 2")
			elif cur_p == 1 and _current_bgm_path != BGM_NAAMA_P1_PATH and not _current_bgm_path.contains("naama_phase2"):
				_play_bgm(BGM_NAAMA_P1_PATH, "Наама • Воплощение похоти — Фаза 1")
			break
		elif enemy != null and enemy.id == "distortion_boss":
			var cur_p: int = int(enemy.get_meta("phase", 1))
			if cur_p >= 2 and _current_bgm_path != BGM_DISTORTION_P2_PATH:
				_play_bgm(BGM_DISTORTION_P2_PATH, "Искажение — Фаза 2")
			elif cur_p == 1 and _current_bgm_path != BGM_DISTORTION_P1_PATH and not _current_bgm_path.contains("distortion_boss_phase2"):
				_play_bgm(BGM_DISTORTION_P1_PATH, "Искажение — Фаза 1")
			break
		elif enemy != null and enemy.id == "beelzebub_devourer":
			var cur_p: int = int(enemy.get_meta("phase", 1))
			if cur_p >= 2 and _current_bgm_path != BGM_BEEL_DEVOURER_P2_PATH:
				_play_bgm(BGM_BEEL_DEVOURER_P2_PATH, "Nuit blanche — Iñigo Montoya")
			elif cur_p == 1 and _current_bgm_path != BGM_BEEL_DEVOURER_P1_PATH and not _current_bgm_path.contains("nuit_blanche"):
				_play_bgm(BGM_BEEL_DEVOURER_P1_PATH, "Hourglass — ENMY")
			break
		elif enemy != null and enemy.id == "jeff_greed_boss":
			if _current_bgm_path != BGM_JEFF_GREED_PATH:
				_play_bgm(BGM_JEFF_GREED_PATH, "Джефф • Носитель Алчности — Тема босса")
			break
		elif enemy != null and enemy.id == "empyrean_spirit_dotseva":
			if _current_bgm_path != BGM_EMPYREAN_DOTSEVA_PATH:
				var ep := int(enemy.get_meta("phase", 1))
				_play_bgm(BGM_EMPYREAN_DOTSEVA_PATH, "Дух Эмпирейцев • Доцева — Фаза %d" % ep)
				if ep >= 2 and is_instance_valid(_bgm_player) and _bgm_player.stream != null:
					_bgm_player.play(EMPYREAN_DOTSEVA_P2_START)
			break

func _start_rimes_chorus_fire_transition() -> void:
	if _rimes_chorus_fire_triggered:
		return
	_rimes_chorus_fire_triggered = true

	# Полноэкранный побелеть-розовеющий оверлей за 2 секунды с последующей вспышкой
	var white_pink_overlay := ColorRect.new()
	white_pink_overlay.name = "ChorusWhitePinkOverlay"
	white_pink_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	white_pink_overlay.color = Color(1.0, 0.88, 0.94, 1.0)
	white_pink_overlay.modulate.a = 0.0
	white_pink_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	white_pink_overlay.z_index = 240
	add_child(white_pink_overlay)

	var tw := create_tween()
	# 1. За 2 секунды экран плавно белеет-розовеет
	tw.tween_property(white_pink_overlay, "modulate:a", 0.95, 2.0).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	# 2. Вспышка и смена сфер Пустоты на горящий розово-золотой огонь
	tw.tween_callback(func():
		_on_screen_impact_requested(Color(1.0, 0.95, 0.98, 1.0), 16.0, 0.55)
		if is_instance_valid(_rimes_void_bg) and _rimes_void_bg.has_method("set_mode_rose_gold_fire"):
			_rimes_void_bg.set_mode_rose_gold_fire()
		battle_manager.log_message("🔥 [Розово-золотое пламя Человечества охватывает поле боя!]")
	)
	# 3. Мягкое рассеивание оверлея
	tw.tween_property(white_pink_overlay, "modulate:a", 0.0, 0.45).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	tw.tween_callback(white_pink_overlay.queue_free)

func _check_velzebul_blood_transition() -> void:
	if not _is_velzebul_battle or _velzebul_blood_transition_triggered:
		return
	if is_instance_valid(_bgm_player) and _bgm_player.playing and _current_bgm_path == BGM_VELZEBUL_PATH:
		var pos: float = _bgm_player.get_playback_position()
		if pos >= 22.0:
			_start_velzebul_blood_transition()

func _start_velzebul_blood_transition() -> void:
	if _velzebul_blood_transition_triggered:
		return
	_velzebul_blood_transition_triggered = true

	# Создаем полноэкранный белый оверлей для ослепительной вспышки
	var flash_overlay := ColorRect.new()
	flash_overlay.name = "VelzebulFlashOverlay"
	flash_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	flash_overlay.color = Color(1.0, 1.0, 1.0, 1.0)
	flash_overlay.modulate.a = 0.0
	flash_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	flash_overlay.z_index = 240
	add_child(flash_overlay)

	var tw := create_tween()
	# 1. Экран заливается белым будто от ослепляющей вспышки (за 0.08с)
	tw.tween_property(flash_overlay, "modulate:a", 1.0, 0.08).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	# 2. В момент максимальной белизны переключаем задний фон на кровавую бездну с горой черепов и роем мух
	tw.tween_callback(func():
		_on_screen_impact_requested(Color(0.85, 0.05, 0.12, 1.0), 16.0, 0.6)
		_activate_velzebul_blood_background()
		battle_manager.log_message("👑 [Истинная Вельзевул — Владычица Мух: Гора черепов и реки крови восстают из небытия!]")
	)
	# 3. Затем через секунду белизна проходит (пауза 0.15с + плавное рассеивание 0.85с = 1.00с)
	tw.tween_interval(0.15)
	tw.tween_property(flash_overlay, "modulate:a", 0.0, 0.85).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	tw.tween_callback(flash_overlay.queue_free)

func _activate_velzebul_blood_background() -> void:
	if is_instance_valid(_battle_bg_texture_rect):
		_battle_bg_texture_rect.visible = false
	var bg_overlay := get_node_or_null("Background/BattleBgDarkOverlay") as CanvasItem
	if is_instance_valid(bg_overlay):
		bg_overlay.visible = false
	if _velzebul_blood_bg == null or not is_instance_valid(_velzebul_blood_bg):
		_velzebul_blood_bg = VelzebulBloodBackground.new(self)
		add_child(_velzebul_blood_bg)
		move_child(_velzebul_blood_bg, 1)
	_velzebul_blood_bg.visible = true
	_velzebul_blood_bg.modulate.a = 1.0
	var bg_node := get_node_or_null("Background") as ColorRect
	if is_instance_valid(bg_node):
		bg_node.color = Color(0.003, 0.001, 0.002, 1.0)

func trigger_velzebul_blood_transition() -> void:
	_start_velzebul_blood_transition()
		
func _init_factions_panel() -> void:
	btn_factions = Button.new()
	btn_factions.name = "BtnFactions"
	btn_factions.text = "🛡 Синергии"
	btn_skills_help.get_parent().add_child(btn_factions)
	btn_factions.pressed.connect(_toggle_factions)

	factions_panel = PanelContainer.new()
	factions_panel.name = "FactionsPanel"
	factions_panel.visible = false
	factions_panel.add_theme_stylebox_override("panel", _create_opaque_panel_style())
	factions_panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	factions_panel.offset_left = 50.0
	factions_panel.offset_top = 50.0
	factions_panel.offset_right = -50.0
	factions_panel.offset_bottom = -50.0
	factions_panel.grow_horizontal = Control.GROW_DIRECTION_BOTH
	factions_panel.grow_vertical = Control.GROW_DIRECTION_BOTH
	factions_panel.z_index = 80
	skills_panel.get_parent().add_child(factions_panel)

	var vbox := VBoxContainer.new()
	vbox.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
	factions_panel.add_child(vbox)

	var header := HBoxContainer.new()
	vbox.add_child(header)

	var title := Label.new()
	title.text = "🛡 Действующие Синергии Отряда"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.add_theme_font_size_override("font_size", 16)
	header.add_child(title)

	var btn_close := Button.new()
	btn_close.text = "✕"
	btn_close.custom_minimum_size = Vector2(36, 32)
	btn_close.pressed.connect(_toggle_factions)
	header.add_child(btn_close)

	factions_text = RichTextLabel.new()
	factions_text.name = "FactionsText"
	factions_text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	factions_text.size_flags_vertical = Control.SIZE_EXPAND_FILL
	factions_text.bbcode_enabled = true
	factions_text.scroll_active = true
	vbox.add_child(factions_text)

func _toggle_factions() -> void:
	LevelManager.on_action_pressed("factions_toggle", self)
	_factions_open = not _factions_open
	factions_panel.visible = _factions_open
	if _factions_open:
		_skills_help_open = false
		_graphs_open = false
		_admin_open = false
		skills_panel.hide()
		graphs_panel.hide()
		if admin_panel: admin_panel.hide()
		_refresh_factions_panel()

func _refresh_factions_panel() -> void:
	if not _factions_open:
		return

	var active_f: Dictionary = {}
	if battle_manager.has_meta("active_factions"):
		active_f = battle_manager.get_meta("active_factions")

	var lines: PackedStringArray = []
	for f_id in FactionSystem.FACTIONS:
		var f_data: Dictionary = FactionSystem.FACTIONS[f_id]
		var count: int = active_f.get(f_id, 0)
		
		var active_tier_desc := "Нет активных синергий"
		var highest_active_tier := 0
		for tier in f_data.desc_tiers:
			if count >= tier:
				highest_active_tier = max(highest_active_tier, tier)
				
		if highest_active_tier > 0:
			active_tier_desc = "[color=green]Активен [%d ур.]: %s[/color]" % [highest_active_tier, f_data.desc_tiers[highest_active_tier]]
			lines.append("[color=gold]%s[/color] (Участников: %d/4)\n   %s\n" % [f_data.name, count, active_tier_desc])
		else:
			lines.append("[color=gray]%s (Участников: %d/4)[/color]\n   [color=gray]%s[/color]\n" % [f_data.name, count, active_tier_desc])

	factions_text.text = "\n".join(lines)
	
func _init_damage_graphs() -> void:
	btn_graphs = Button.new()
	btn_graphs.name = "BtnGraphs"
	btn_graphs.text = "📊 Урон"
	btn_skills_help.get_parent().add_child(btn_graphs)
	btn_graphs.pressed.connect(_toggle_graphs)

	graphs_panel = PanelContainer.new()
	graphs_panel.name = "GraphsPanel"
	graphs_panel.visible = false
	graphs_panel.add_theme_stylebox_override("panel", _create_opaque_panel_style())
	graphs_panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	graphs_panel.offset_left = 50.0
	graphs_panel.offset_top = 50.0
	graphs_panel.offset_right = -50.0
	graphs_panel.offset_bottom = -50.0
	graphs_panel.grow_horizontal = Control.GROW_DIRECTION_BOTH
	graphs_panel.grow_vertical = Control.GROW_DIRECTION_BOTH
	graphs_panel.z_index = 80
	skills_panel.get_parent().add_child(graphs_panel)

	var vbox := VBoxContainer.new()
	vbox.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
	graphs_panel.add_child(vbox)

	var header := HBoxContainer.new()
	vbox.add_child(header)

	var title := Label.new()
	title.text = "📊 Статистика урона отряда"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.add_theme_font_size_override("font_size", 16)
	header.add_child(title)

	var btn_close := Button.new()
	btn_close.text = "✕"
	btn_close.custom_minimum_size = Vector2(36, 32)
	btn_close.pressed.connect(_toggle_graphs)
	header.add_child(btn_close)

	graphs_text = RichTextLabel.new()
	graphs_text.name = "GraphsText"
	graphs_text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	graphs_text.size_flags_vertical = Control.SIZE_EXPAND_FILL
	graphs_text.bbcode_enabled = true
	graphs_text.scroll_active = true
	vbox.add_child(graphs_text)

func _toggle_graphs() -> void:
	_graphs_open = not _graphs_open
	graphs_panel.visible = _graphs_open
	if _graphs_open:
		_skills_help_open = false
		_factions_open = false
		_admin_open = false
		skills_panel.hide()
		factions_panel.hide()
		if admin_panel: admin_panel.hide()
		_refresh_graphs_panel()

func _refresh_graphs_panel() -> void:
	if not _graphs_open:
		return

	var tracker: Dictionary = battle_manager.damage_tracker
	var total_damage: float = 0.0
	for id in tracker:
		total_damage += float(tracker[id])

	var lines: PackedStringArray = []
	lines.append("[color=yellow]Цикл: %d (Накоплено ИД: %.1f)[/color]\n" % [
		battle_manager.get_current_cycles(),
		battle_manager.accumulated_av
	])

	for ally in battle_manager.allies:
		var dmg: float = float(tracker.get(ally.id, 0.0))
		var percent: float = (dmg / total_damage * 100.0) if total_damage > 0.0 else 0.0
		var bar_str := ""
		var bar_blocks: int = int(percent / 10.0)
		for b in 10:
			if b < bar_blocks:
				bar_str += "■"
			else:
				bar_str += "□"
		
		var weapon_text := ""
		var weapon_id: String = ally.get_meta("light_cone_id", "")
		if weapon_id != "":
			var cone: Dictionary = LightConeRegistry.get_cone(weapon_id)
			weapon_text = " [color=cyan][%s][/color]" % cone.get("name", "Конус")

		lines.append("[color=%s]%s[/color]: %d (%s) [color=gray]%s[/color]%s" % [
			_unit_color_hex(ally),
			ally.display_name,
			int(dmg),
			"%.1f%%" % percent,
			bar_str,
			weapon_text
		])

		if "memosprite_damage_tracker" in battle_manager and battle_manager.memosprite_damage_tracker.has(ally.id):
			var memo_data = battle_manager.memosprite_damage_tracker[ally.id]
			if memo_data is Dictionary:
				for s_key in memo_data:
					var s_info = memo_data[s_key]
					var s_dmg: float = 0.0
					var s_name: String = "Дух памяти"
					if s_info is Dictionary:
						s_dmg = float(s_info.get("damage", 0.0))
						s_name = String(s_info.get("name", "Дух памяти"))
					elif s_info is float or s_info is int:
						s_dmg = float(s_info)
					if s_dmg > 0.0:
						var memo_pct_of_owner: float = (s_dmg / dmg * 100.0) if dmg > 0.0 else 0.0
						lines.append("  [color=#b0c4de]↳ Дух памяти (%s): %d (%.1f%% от урона владельца)[/color]" % [
							s_name,
							int(s_dmg),
							memo_pct_of_owner
						])

	if (battle_manager.moon_maiden != null or tracker.has("moon_maiden")) and float(tracker.get("moon_maiden", 0.0)) > 0.0:
		var mm_dmg: float = float(tracker.get("moon_maiden", 0.0))
		var mm_percent: float = (mm_dmg / total_damage * 100.0) if total_damage > 0.0 else 0.0
		var mm_bar_str := ""
		var mm_bar_blocks: int = int(mm_percent / 10.0)
		for b in 10:
			if b < mm_bar_blocks:
				mm_bar_str += "■"
			else:
				mm_bar_str += "□"
		lines.append("[color=#67e8f9]🌙 Дева луны[/color]: %d (%s) [color=gray]%s[/color] [color=cyan][Благословение][/color]" % [
			int(mm_dmg),
			"%.1f%%" % mm_percent,
			mm_bar_str
		])

	graphs_text.text = "\n".join(lines)

func _unit_color_hex(unit: CombatUnit) -> String:
	return "#" + _unit_color(unit).to_html(false)

func _build_unit_displays() -> void:
	_cancel_pending_respawn_tweens()
	for child in allies_container.get_children():
		child.queue_free()
	for child in enemies_container.get_children():
		child.queue_free()
	_unit_panels.clear()

	var is_duel: bool = battle_manager.has_meta("rimes_duel_active") and bool(battle_manager.get_meta("rimes_duel_active"))

	var memo_count := 0
	if battle_manager != null and "memosprites" in battle_manager:
		for m in battle_manager.memosprites:
			if m != null and m.is_alive():
				memo_count += 1
	allies_container.add_theme_constant_override("separation", 8 if memo_count > 0 else 20)

	for ally in battle_manager.allies:
		var panel := _create_unit_panel(ally, true)
		allies_container.add_child(panel)
		if is_duel and ally.id != "rimes":
			panel.hide() # Прячем карточку союзника

		# Духи памяти всегда находятся справа от своего владельца
		if battle_manager != null and "memosprites" in battle_manager:
			for sprite in battle_manager.memosprites:
				if sprite != null and sprite.is_alive() and sprite.owner == ally:
					var sprite_panel := _create_unit_panel(sprite, true)
					allies_container.add_child(sprite_panel)
					if is_duel:
						sprite_panel.hide()

	if battle_manager != null and "memosprites" in battle_manager:
		for sprite in battle_manager.memosprites:
			if sprite != null and sprite.is_alive() and not _unit_panels.has(sprite):
				var sprite_panel := _create_unit_panel(sprite, true)
				allies_container.add_child(sprite_panel)

	var velz_unit: CombatUnit = null
	for enemy in battle_manager.enemies:
		if enemy != null and enemy.id == "velzebul_boss":
			velz_unit = enemy
			break

	if velz_unit != null:
		# ПРАВИЛО: Вельзевул во время боя ВСЕГДА находится посередине и не может быть сдвинута НИКАКИМ образом!
		var side_enemies: Array[CombatUnit] = []
		for enemy in battle_manager.enemies:
			if enemy != null and enemy != velz_unit:
				side_enemies.append(enemy)

		var total_side: int = side_enemies.size()
		if total_side == 0:
			enemies_container.add_child(_create_unit_panel(velz_unit, false))
		else:
			var left_count: int = total_side / 2
			var right_count: int = total_side - left_count
			var needs_spacer: bool = (left_count != right_count)

			if needs_spacer and left_count < right_count:
				var spacer_left := Control.new()
				spacer_left.name = "VelzebulCenteringSpacerLeft"
				spacer_left.custom_minimum_size = _get_panel_size_for_enemy(side_enemies[side_enemies.size() - 1])
				spacer_left.mouse_filter = Control.MOUSE_FILTER_IGNORE
				enemies_container.add_child(spacer_left)

			for i in range(left_count):
				enemies_container.add_child(_create_unit_panel(side_enemies[i], false))

			# Вельзевул строго по центру
			enemies_container.add_child(_create_unit_panel(velz_unit, false))

			for i in range(left_count, total_side):
				enemies_container.add_child(_create_unit_panel(side_enemies[i], false))

			if needs_spacer and left_count > right_count:
				var spacer_right := Control.new()
				spacer_right.name = "VelzebulCenteringSpacerRight"
				spacer_right.custom_minimum_size = _get_panel_size_for_enemy(side_enemies[0])
				spacer_right.mouse_filter = Control.MOUSE_FILTER_IGNORE
				enemies_container.add_child(spacer_right)
	else:
		for enemy in battle_manager.enemies:
			enemies_container.add_child(_create_unit_panel(enemy, false))

func _create_unit_panel(unit: CombatUnit, is_ally: bool) -> PanelContainer:
	var panel := PanelContainer.new()
	var is_memo: bool = unit is Memosprite
	panel.custom_minimum_size = _get_panel_size_for_ally(is_memo) if is_ally else _get_panel_size_for_enemy(unit)
	if is_memo or not is_ally:
		panel.size_flags_vertical = Control.SIZE_SHRINK_END
	panel.set_meta("unit", unit)
	panel.clip_contents = true

	if is_memo:
		var elem_col: Color = CombatConstants.get_element_color(unit.element)
		var memo_style := StyleBoxFlat.new()
		memo_style.bg_color = Color(0.04, 0.08, 0.14, 0.95)
		memo_style.border_color = elem_col
		memo_style.set_border_width_all(2)
		memo_style.set_corner_radius_all(8)
		memo_style.set_content_margin_all(5)
		panel.add_theme_stylebox_override("panel", memo_style)

	var rank: int = _get_enemy_priority_rank(unit) if not is_ally else 1
	var vbox := VBoxContainer.new()
	vbox.name = "UnitVBox"
	vbox.z_index = 1
	var vbox_sep: int = 2 if is_memo else (6 if is_ally else (6 if rank >= 3 else (4 if rank == 2 else 3)))
	vbox.add_theme_constant_override("separation", vbox_sep) 
	panel.add_child(vbox)

	var active_border := Panel.new()
	active_border.name = "ActiveTurnBorder"
	active_border.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	active_border.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var b_style := StyleBoxFlat.new()
	b_style.bg_color = Color(0, 0, 0, 0)
	b_style.border_color = Color(1.0, 1.0, 1.0, 0.45) # Небольшая не сильно яркая белая рамка
	b_style.set_border_width_all(2)
	b_style.set_corner_radius_all(8 if is_memo else 6)
	active_border.add_theme_stylebox_override("panel", b_style)
	active_border.z_index = 6
	active_border.visible = false
	active_border.modulate.a = 0.0
	panel.add_child(active_border)

	var shield_absorb_border := Panel.new()
	shield_absorb_border.name = "ShieldAbsorbBorder"
	shield_absorb_border.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	shield_absorb_border.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var sa_style := StyleBoxFlat.new()
	sa_style.bg_color = Color(0, 0, 0, 0)
	sa_style.border_color = Color(1.0, 1.0, 1.0, 0.95) # Белая рамка поглощения щитом
	sa_style.set_border_width_all(3)
	sa_style.set_corner_radius_all(8 if is_memo else 6)
	shield_absorb_border.add_theme_stylebox_override("panel", sa_style)
	shield_absorb_border.z_index = 7
	shield_absorb_border.visible = false
	shield_absorb_border.modulate.a = 0.0
	panel.add_child(shield_absorb_border)

	var splash_lookup_id: String = String(unit.get_meta("copied_ally_id", unit.id)) if unit.id == "dotseva_reflection" else unit.id
	var _is_backup_copy: bool = (unit.id == "backup_copy_memosprite")
	if _is_backup_copy and unit.has_meta("backup_copy_original_id"):
		splash_lookup_id = String(unit.get_meta("backup_copy_original_id", "rimes_admin"))
	var splash_tex: Texture2D = (load("res://assets/characters/matvey_admin_portrait.jpg") as Texture2D) if splash_lookup_id == "matvey_admin" else CharacterRegistry.get_character_splash(splash_lookup_id)
	if splash_tex != null:
		var bg_tex := TextureRect.new()
		bg_tex.name = "CharacterSplashBG"
		bg_tex.texture = splash_tex
		bg_tex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		bg_tex.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var tint_col := Color(0.35, 0.35, 0.40, 0.36) if is_ally else Color(0.38, 0.28, 0.38, 0.34)
		if unit.id == "chronomaster_boss" or unit.id == "naama_boss":
			tint_col = Color(0.96, 0.72, 0.90, 0.70)
		elif unit.id == "distortion_boss":
			tint_col = Color(0.78, 0.86, 0.98, 0.72)
		elif unit.id == "jeff_greed_boss":
			tint_col = Color(0.98, 0.88, 0.76, 0.78)
		elif unit.id == "empyrean_spirit_dotseva":
			tint_col = Color(1.0, 0.92, 0.78, 0.82)
		elif unit.id == "dotseva_reflection":
			tint_col = Color(0.72, 0.84, 1.0, 0.72)
			bg_tex.flip_h = true
		elif unit.id == "backup_copy_memosprite":
			tint_col = Color(0.42, 0.70, 1.0, 0.88)
		bg_tex.modulate = tint_col
		bg_tex.z_index = 0

		var is_kiki_unit: bool = unit.id in ["kiki_memosprite", "kiki"] or (unit is Memosprite and (unit as Memosprite).definition != null and (unit as Memosprite).definition.id == "kiki") or bool(unit.get_meta("is_kiki", false))
		var is_milena_card: bool = unit.id == "dyad" or bool(unit.get_meta("is_milena_sky_guardian", false))
		var is_katarina_card: bool = unit.id in ["katarina_sky_guardian", "katarina_sky_guardian_memosprite"] or (unit is Memosprite and (unit as Memosprite).definition != null and (unit as Memosprite).definition.id in ["katarina_sky_guardian", "katarina_sky_guardian_memosprite"]) or bool(unit.get_meta("is_katarina_sky_guardian", false))
		var is_matvey_rimes_card: bool = unit.id in ["rimes_memosprite", "rimes"] or (unit is Memosprite and (unit as Memosprite).definition != null and (unit as Memosprite).definition.id == "rimes_memosprite")
		var is_matvey_hikari_card: bool = unit.id in ["hikari_memosprite", "hikari"] or (unit is Memosprite and (unit as Memosprite).definition != null and (unit as Memosprite).definition.id == "hikari_memosprite")

		if is_kiki_unit or is_milena_card or is_katarina_card or is_matvey_rimes_card or is_matvey_hikari_card:
			var bg_clipper := Control.new()
			bg_clipper.name = "CustomSplashClipper"
			bg_clipper.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
			bg_clipper.clip_contents = true
			bg_clipper.mouse_filter = Control.MOUSE_FILTER_IGNORE
			bg_clipper.z_index = 0
			bg_tex.stretch_mode = TextureRect.STRETCH_SCALE
			var update_custom_bg := func() -> void:
				if not is_instance_valid(bg_tex) or not is_instance_valid(panel):
					return
				var card_size := panel.size if panel.size.x > 10.0 else panel.custom_minimum_size
				var tex_w: float = float(splash_tex.get_width())
				var tex_h: float = float(splash_tex.get_height())
				if tex_w <= 0.0: tex_w = 1.0
				if tex_h <= 0.0: tex_h = 1.0
				var base_scale: float = maxf(card_size.x / tex_w, card_size.y / tex_h)
				var zoom: float = 2.4
				var focus_x: float = 0.75
				var focus_y: float = 0.58
				if is_milena_card:
					zoom = 2.45
					focus_x = 0.41 # центрируем на Милене (правее кадр)
					focus_y = 0.45
				elif is_katarina_card:
					zoom = 2.45
					focus_x = 0.65 # центрируем на Катарине (левее и выше)
					focus_y = 0.26
				elif is_matvey_rimes_card:
					if SkinRegistry.get_equipped_skin_id("matvey_sky_guardian") == "matvey_glamour_guardian":
						zoom = 2.65
						focus_x = 0.29 # Раймс на скине «Хранитель гламура»
						focus_y = 0.54
					else:
						zoom = 2.45
						focus_x = 0.185 # Раймс (слева на сплеш-арте Матвея)
						focus_y = 0.40
				elif is_matvey_hikari_card:
					if SkinRegistry.get_equipped_skin_id("matvey_sky_guardian") == "matvey_glamour_guardian":
						zoom = 2.75
						focus_x = 0.785 # Хикари на скине «Хранитель гламура»
						focus_y = 0.58
					else:
						zoom = 2.55
						focus_x = 0.845 # Хикари (справа на сплеш-арте Матвея)
						focus_y = 0.35
				var final_scale: float = base_scale * zoom
				var draw_w: float = tex_w * final_scale
				var draw_h: float = tex_h * final_scale
				var target_center_x: float = card_size.x * 0.5
				var target_center_y: float = card_size.y * 0.5
				var pos_x: float = target_center_x - (focus_x * draw_w)
				var pos_y: float = target_center_y - (focus_y * draw_h)
				bg_tex.position = Vector2(pos_x, pos_y)
				bg_tex.size = Vector2(draw_w, draw_h)
			update_custom_bg.call()
			panel.resized.connect(update_custom_bg)
			bg_clipper.add_child(bg_tex)
			panel.add_child(bg_clipper)
		else:
			bg_tex.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
			bg_tex.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
			panel.add_child(bg_tex)

	var name_lbl := Label.new()
	var elem_tag := CombatConstants.get_element_short_name(unit.element)
	if is_memo:
		name_lbl.text = "%s %s [%s]" % [
			CombatConstants.ELEMENT_SYMBOLS.get(unit.element, "❄"),
			unit.display_name,
			elem_tag,
		]
		name_lbl.add_theme_font_size_override("font_size", 11)
		name_lbl.add_theme_color_override("font_color", CombatConstants.get_element_color(unit.element))
	else:
		rank = _get_enemy_priority_rank(unit)
		var rank_tag := ""
		var font_sz := 13
		if rank >= 4:
			rank_tag = " 👑✨"
			font_sz = 15
		elif rank == 3:
			rank_tag = " 👑"
			font_sz = 14
		elif rank == 2:
			rank_tag = " ★"
			font_sz = 13

		var card_display_name: String = SkinRegistry.get_display_name(unit.id, unit.display_name) if unit.is_ally else unit.display_name
		name_lbl.text = "%s %s [%s]%s" % [
			CombatConstants.ELEMENT_SYMBOLS[unit.element],
			card_display_name,
			elem_tag,
			rank_tag,
		]
		name_lbl.add_theme_font_size_override("font_size", font_sz)
		name_lbl.add_theme_color_override("font_color", CombatConstants.get_element_color(unit.element))
	name_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vbox.add_child(name_lbl)

	# Обертка для наложения рамок и ХП-баров
	var bar_wrapper := Control.new()
	bar_wrapper.name = "BarWrapper"
	var bar_h: int = 14 if is_memo else (20 if is_ally else (22 if rank >= 3 else (18 if rank == 2 else 14)))
	bar_wrapper.custom_minimum_size = Vector2(0, bar_h) 
	vbox.add_child(bar_wrapper)

	if is_ally or unit.id == "distortion_boss":
		var shield_bar := ProgressBar.new()
		shield_bar.name = "ShieldBar"
		shield_bar.show_percentage = false
		shield_bar.modulate = Color(0.55, 1.65, 1.85, 1.0) if unit.id == "distortion_boss" else Color(1.6, 1.6, 1.6, 1.0)
		
		shield_bar.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		shield_bar.offset_left = -3
		shield_bar.offset_right = 3
		shield_bar.offset_top = -3
		shield_bar.offset_bottom = 3
		bar_wrapper.add_child(shield_bar)

	var hp_bar := ProgressBar.new()
	hp_bar.name = "HPBar"
	hp_bar.max_value = unit.stats.max_hp
	hp_bar.value = unit.stats.hp
	hp_bar.show_percentage = false
	hp_bar.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bar_wrapper.add_child(hp_bar)

	if not is_ally:
		var kat_overlay := KatarinaThresholdsOverlay.new(battle_manager, unit)
		bar_wrapper.add_child(kat_overlay)
	else:
		var wither_overlay := WitherThresholdsOverlay.new(unit)
		bar_wrapper.add_child(wither_overlay)

	var hp_lbl := Label.new()
	hp_lbl.name = "HPLabel"
	hp_lbl.text = "%d / %d" % [int(unit.stats.hp), int(unit.stats.max_hp)]
	hp_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hp_lbl.add_theme_font_size_override("font_size", 10 if is_memo else (13 if is_ally or rank >= 3 else (12 if rank == 2 else 11))) 
	vbox.add_child(hp_lbl)

	if not is_ally:
		var weakness_container := HBoxContainer.new()
		weakness_container.name = "WeaknessContainer"
		weakness_container.alignment = BoxContainer.ALIGNMENT_CENTER
		weakness_container.custom_minimum_size = Vector2(0, 18 if rank >= 3 else 16)
		weakness_container.add_theme_constant_override("separation", 6)
		vbox.add_child(weakness_container)

	if not is_ally and unit.max_toughness > 0:
		var tgh_bar := ProgressBar.new()
		tgh_bar.name = "TghBar"
		var tgh_h: int = 14 if is_memo else (18 if rank >= 3 else (16 if rank == 2 else 12))
		tgh_bar.custom_minimum_size = Vector2(0, tgh_h) 
		tgh_bar.max_value = unit.max_toughness
		tgh_bar.value = unit.toughness
		tgh_bar.modulate = Color(0.6, 0.8, 1.0)
		tgh_bar.draw.connect(_draw_tgh_preview.bind(tgh_bar, unit))
		vbox.add_child(tgh_bar)

		var exo_bar := ProgressBar.new()
		exo_bar.name = "ExoTghBar"
		var exo_h: int = maxi(4, int(tgh_h / 2))
		exo_bar.custom_minimum_size = Vector2(0, exo_h)
		exo_bar.show_percentage = false
		exo_bar.max_value = maxf(1.0, float(unit.get_meta("exo_max_toughness", unit.max_toughness * 0.40)))
		exo_bar.value = float(unit.get_meta("exo_toughness", 0.0))
		exo_bar.modulate = Color(1.0, 0.36, 0.14)
		exo_bar.visible = exo_bar.value > 0.0
		exo_bar.draw.connect(_draw_exo_tgh_preview.bind(exo_bar, unit))
		vbox.add_child(exo_bar)

		var tgh_lbl := Label.new()
		tgh_lbl.name = "TghLabel"
		tgh_lbl.text = "Стойкость"
		tgh_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		tgh_lbl.add_theme_font_size_override("font_size", 12 if is_ally or rank >= 3 else 11) 
		vbox.add_child(tgh_lbl)

	var status_lbl := Label.new()
	status_lbl.name = "StatusLabel"
	status_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	status_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	status_lbl.add_theme_font_size_override("font_size", 10 if is_memo else (12 if is_ally or rank >= 3 else (11 if rank == 2 else 10))) 
	vbox.add_child(status_lbl)

	if is_ally:
		if is_memo:
			var memo_sprite := unit as Memosprite
			var has_charge: bool = memo_sprite.definition == null or memo_sprite.definition.charge_enabled
			var cur_charge: float = memo_sprite.charge_comp.charge if memo_sprite.charge_comp != null else memo_sprite.energy
			var max_charge: float = memo_sprite.charge_comp.max_charge if memo_sprite.charge_comp != null else 100.0

			var en_bar := ProgressBar.new()
			en_bar.name = "EnergyBarOnCard"
			en_bar.custom_minimum_size = Vector2(0, 10)
			en_bar.max_value = max_charge
			en_bar.value = cur_charge
			en_bar.show_percentage = false
			en_bar.modulate = CombatConstants.get_element_color(unit.element)
			en_bar.visible = has_charge
			vbox.add_child(en_bar)

			var charge_lbl := Label.new()
			charge_lbl.name = "ChargeLabelOnCard"
			if not has_charge:
				var is_katarina := (memo_sprite.definition != null and memo_sprite.definition.id == "katarina_sky_guardian") or memo_sprite.id == "katarina_sky_guardian" or memo_sprite.has_meta("is_katarina_sky_guardian")
				if is_katarina:
					var sig_turns: int = int(memo_sprite.get_meta("navigational_signal_turns", 0))
					if sig_turns <= 0 and memo_sprite.owner != null:
						sig_turns = int(memo_sprite.owner.get_meta("navigational_signal_turns", 0))
					if sig_turns > 0:
						charge_lbl.text = "🧭 Навигационный сигнал: %d х." % sig_turns
					else:
						var obs: int = int(memo_sprite.get_meta("observer_stacks", 0))
						if obs > 0:
							charge_lbl.text = "👁 Наблюдатель: %d/8" % obs
						else:
							charge_lbl.text = ""
				elif unit.has_meta("light_conduit_stacks") or (memo_sprite.definition != null and memo_sprite.definition.id == "kiki"):
					var lc: int = int(unit.get_meta("light_conduit_stacks", 0))
					charge_lbl.text = "☀️ Проводник: %d/3" % lc
				else:
					charge_lbl.text = ""
			elif memo_sprite.definition != null and memo_sprite.definition.id == "antimatter_paws":
				charge_lbl.text = "Заряд: %d/4" % int(cur_charge)
			else:
				charge_lbl.text = "Заряд: %d%%" % int(cur_charge)
			charge_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			charge_lbl.add_theme_font_size_override("font_size", 10)
			charge_lbl.add_theme_color_override("font_color", CombatConstants.get_element_color(unit.element))
			vbox.add_child(charge_lbl)
		else:
			var en_bar := ProgressBar.new()
			en_bar.name = "EnergyBarOnCard"
			en_bar.custom_minimum_size = Vector2(0, 12)
			en_bar.max_value = unit.max_energy
			en_bar.value = unit.energy
			en_bar.show_percentage = false
			en_bar.modulate = Color(0.95, 0.8, 0.25) 
			vbox.add_child(en_bar)

			var ult_btn := Button.new()
			ult_btn.name = "UltButtonOnCard"
			ult_btn.text = "★ СВЕРХСП."
			ult_btn.custom_minimum_size = Vector2(0, 36)
			ult_btn.add_theme_font_size_override("font_size", 13)
			ult_btn.pressed.connect(_on_card_ult_pressed.bind(unit))
			ult_btn.mouse_entered.connect(func(): _show_skill_tooltip_for_unit(unit, "ult"))
			ult_btn.mouse_exited.connect(_hide_skill_tooltip)
			vbox.add_child(ult_btn)

			var ally_idx := battle_manager.allies.find(unit)
			var ult_hotkey_lbl := Label.new()
			ult_hotkey_lbl.name = "UltHotkeyLabel"
			ult_hotkey_lbl.text = "[%d]" % (ally_idx + 1 if ally_idx >= 0 else 1)
			ult_hotkey_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			ult_hotkey_lbl.add_theme_font_size_override("font_size", 11)
			ult_hotkey_lbl.add_theme_color_override("font_color", Color(1.0, 0.85, 0.3, 0.9))
			vbox.add_child(ult_hotkey_lbl)

	var info_btn := Button.new()
	info_btn.name = "InfoButton"
	info_btn.text = "ℹ Инфо"
	var info_w: int = 100 if is_memo else (140 if is_ally else (160 if rank >= 3 else (140 if rank == 2 else 120)))
	var info_h: int = 22 if is_memo else (28 if is_ally else (28 if rank >= 3 else (26 if rank == 2 else 22)))
	info_btn.custom_minimum_size = Vector2(info_w, info_h) 
	info_btn.add_theme_font_size_override("font_size", 10 if is_memo else (12 if is_ally or rank >= 3 else 11))
	info_btn.pressed.connect(_open_inspect.bind(unit))
	vbox.add_child(info_btn)

	var target_btn := Button.new()
	target_btn.name = "TargetButton"
	target_btn.text = "🎯 Выбрать целью"
	var tgt_w: int = 100 if is_memo else (140 if is_ally else (160 if rank >= 3 else (140 if rank == 2 else 120)))
	var tgt_h: int = 24 if is_memo else (32 if is_ally else (32 if rank >= 3 else (28 if rank == 2 else 24)))
	target_btn.custom_minimum_size = Vector2(tgt_w, tgt_h)
	target_btn.visible = false
	target_btn.pressed.connect(_on_target_pressed.bind(unit, is_ally))
	target_btn.add_theme_font_size_override("font_size", 10 if is_memo else (13 if is_ally or rank >= 3 else 11))
	target_btn.add_theme_color_override("font_color", Color(1.0, 0.85, 0.3))
	vbox.add_child(target_btn)

	var reticle := Control.new()
	reticle.name = "TargetReticle"
	reticle.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	reticle.mouse_filter = Control.MOUSE_FILTER_IGNORE
	reticle.z_index = 5
	reticle.draw.connect(_draw_target_reticle.bind(reticle, unit))
	panel.add_child(reticle)

	if not is_ally:
		var prism_mark := KaoriPrismMarkOverlay.new(panel, unit, battle_manager, self)
		panel.add_child(prism_mark)
		panel.gui_input.connect(func(event: InputEvent):
			if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
				if _selecting_target and not _targeting_allies and not (_target_mode in ["team_heal_q", "team_support_e"]):
					if target_btn != null and is_instance_valid(target_btn) and target_btn.visible:
						_on_target_pressed(unit, false)
		)

	if is_ally and not is_memo:
		if not unit.died.is_connected(_on_unit_died):
			unit.died.connect(_on_unit_died)

	_unit_panels[unit] = panel
	_refresh_unit_panel(unit)
	return panel
	
func _refresh_unit_panel(unit: CombatUnit) -> void:
	if unit != null and unit.is_ally and not (unit is Memosprite) and not unit.is_alive():
		if not unit.has_meta("death_sfx_played"):
			unit.set_meta("death_sfx_played", true)
			_play_character_death_sfx()

	if not _unit_panels.has(unit):
		if unit is Memosprite and unit.is_alive() and battle_manager != null and (unit in battle_manager.memosprites):
			_build_unit_displays()
		return
	if unit is Memosprite and not unit.is_alive():
		_build_unit_displays()
		return
	var panel: PanelContainer = _unit_panels[unit]
	
	# Скрываем карточки напарников, если активна дуэль, и показываем обратно после её окончания
	var is_duel: bool = battle_manager.has_meta("rimes_duel_active") and bool(battle_manager.get_meta("rimes_duel_active"))
	if is_duel:
		if unit.is_ally and unit.id != "rimes":
			panel.hide()
			return
	else:
		if not panel.visible:
			panel.show()
			
	var vbox: VBoxContainer = panel.get_child(0)

	# Находим обертку
	var bar_wrapper: Control = vbox.get_node("BarWrapper")
	var hp_bar: ProgressBar = bar_wrapper.get_node("HPBar")
	hp_bar.value = unit.stats.hp
	hp_bar.max_value = unit.stats.max_hp
	
	var hp_lbl: Label = vbox.get_node("HPLabel")
	if unit.has_meta("is_infinite_hp") or unit.has_meta("anomaly_simulation_target"):
		hp_lbl.text = "∞ БЕСКОНЕЧНОЕ ХП"
		hp_bar.value = hp_bar.max_value
	else:
		hp_lbl.text = "%d / %d" % [int(unit.stats.hp), int(unit.stats.max_hp)]
		if unit.stats.hp < 0.0:
			hp_lbl.add_theme_color_override("font_color", Color(1.0, 0.22, 0.25))
			hp_bar.value = clampf(absf(unit.stats.hp), 0.0, hp_bar.max_value)
			var _neg_sb := StyleBoxFlat.new()
			_neg_sb.bg_color = Color(0.95, 0.15, 0.20, 1.0)
			_neg_sb.set_corner_radius_all(3)
			hp_bar.add_theme_stylebox_override("fill", _neg_sb)
		else:
			hp_lbl.remove_theme_color_override("font_color")
			hp_bar.remove_theme_stylebox_override("fill")
	
	if bar_wrapper.has_node("ShieldBar"):
		var shield_bar: ProgressBar = bar_wrapper.get_node("ShieldBar")
		var shield_val: float = float(unit.get_meta("shield_value", 0.0))
		if shield_val > 0.0:
			shield_bar.show()
			shield_bar.max_value = unit.stats.max_hp
			shield_bar.value = minf(shield_val, unit.stats.max_hp)
			if not (unit.has_meta("is_infinite_hp") or unit.has_meta("anomaly_simulation_target")):
				hp_lbl.text = "%d / %d (+%d)" % [int(unit.stats.hp), int(unit.stats.max_hp), int(shield_val)]
		else:
			shield_bar.hide()

	if bar_wrapper.has_node("KatarinaThresholdsOverlay"):
		var kat_overlay: Control = bar_wrapper.get_node("KatarinaThresholdsOverlay")
		var kat_alive := (battle_manager.get_katarina_unit() != null and battle_manager.get_katarina_unit().is_alive())
		kat_overlay.visible = kat_alive
		if kat_alive:
			kat_overlay.queue_redraw()

	if bar_wrapper.has_node("WitherThresholdsOverlay"):
		var w_overlay: Control = bar_wrapper.get_node("WitherThresholdsOverlay")
		w_overlay.queue_redraw()

	if vbox.has_node("WeaknessContainer"):
		var w_cont: HBoxContainer = vbox.get_node("WeaknessContainer")
		for child in w_cont.get_children():
			w_cont.remove_child(child)
			child.queue_free()
		for elem in unit.weaknesses:
			var w_lbl := Label.new()
			w_lbl.text = CombatConstants.get_element_symbol(elem)
			w_lbl.tooltip_text = CombatConstants.get_element_name(elem)
			w_lbl.add_theme_font_size_override("font_size", 14)
			var is_tgh_locked_ui := EmpyreanSpiritDotsevaBoss.is_toughness_locked(unit)
			w_lbl.add_theme_color_override("font_color", Color(0.55, 0.56, 0.60, 0.85) if is_tgh_locked_ui else CombatConstants.get_element_color(elem))
			w_lbl.set_meta("elem", elem)
			if is_tgh_locked_ui:
				var cross := Label.new()
				cross.name = "LockCross"
				cross.text = "✕"
				cross.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
				cross.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
				cross.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
				cross.mouse_filter = Control.MOUSE_FILTER_IGNORE
				cross.add_theme_font_size_override("font_size", 15)
				cross.add_theme_color_override("font_color", Color(0.78, 0.80, 0.84, 0.95))
				w_lbl.add_child(cross)
			w_cont.add_child(w_lbl)

	if vbox.has_node("TghBar"):
		var tgh_bar: ProgressBar = vbox.get_node("TghBar")
		tgh_bar.max_value = maxf(1.0, unit.max_toughness)
		tgh_bar.value = unit.toughness
		tgh_bar.modulate = Color(0.36, 0.38, 0.42, 0.95) if EmpyreanSpiritDotsevaBoss.is_toughness_locked(unit) else Color(0.6, 0.8, 1.0)
		tgh_bar.queue_redraw()
	if vbox.has_node("ExoTghBar"):
		var exo_bar: ProgressBar = vbox.get_node("ExoTghBar")
		if unit.toughness > 0.0:
			if unit.has_meta("exo_toughness"):
				unit.remove_meta("exo_toughness")
			if unit.has_meta("exo_max_toughness"):
				unit.remove_meta("exo_max_toughness")
			if unit.has_meta("exo_toughness_granted_this_break"):
				unit.remove_meta("exo_toughness_granted_this_break")
			exo_bar.value = 0.0
			exo_bar.visible = false
		else:
			var exo_cur: float = float(unit.get_meta("exo_toughness", 0.0))
			var exo_max: float = maxf(1.0, float(unit.get_meta("exo_max_toughness", unit.max_toughness * 0.40)))
			exo_bar.max_value = exo_max
			exo_bar.value = exo_cur
			exo_bar.visible = exo_cur > 0.0

	if vbox.has_node("EnergyBarOnCard"):
		var en_bar: ProgressBar = vbox.get_node("EnergyBarOnCard")
		if unit is Memosprite:
			var memo_sprite := unit as Memosprite
			var has_charge: bool = memo_sprite.definition == null or memo_sprite.definition.charge_enabled
			var cur_c: float = memo_sprite.charge_comp.charge if memo_sprite.charge_comp != null else memo_sprite.energy
			var max_c: float = memo_sprite.charge_comp.max_charge if memo_sprite.charge_comp != null else 100.0
			en_bar.visible = has_charge
			en_bar.max_value = max_c
			en_bar.value = cur_c
			if vbox.has_node("ChargeLabelOnCard"):
				var charge_lbl: Label = vbox.get_node("ChargeLabelOnCard")
				if not has_charge:
					var is_katarina := (memo_sprite.definition != null and memo_sprite.definition.id == "katarina_sky_guardian") or memo_sprite.id == "katarina_sky_guardian" or memo_sprite.has_meta("is_katarina_sky_guardian")
					if is_katarina:
						var sig_turns: int = int(memo_sprite.get_meta("navigational_signal_turns", 0))
						if sig_turns <= 0 and memo_sprite.owner != null:
							sig_turns = int(memo_sprite.owner.get_meta("navigational_signal_turns", 0))
						if sig_turns > 0:
							charge_lbl.text = "🧭 Навигационный сигнал: %d х." % sig_turns
						else:
							var obs: int = int(memo_sprite.get_meta("observer_stacks", 0))
							if obs > 0:
								charge_lbl.text = "👁 Наблюдатель: %d/8" % obs
							else:
								charge_lbl.text = ""
					elif unit.has_meta("light_conduit_stacks") or (memo_sprite.definition != null and memo_sprite.definition.id == "kiki"):
						var lc: int = int(unit.get_meta("light_conduit_stacks", 0))
						charge_lbl.text = "☀️ Проводник: %d/3" % lc
					else:
						charge_lbl.text = ""
				elif memo_sprite.definition != null and memo_sprite.definition.id == "antimatter_paws":
					charge_lbl.text = "Заряд: %d/4" % int(cur_c)
				else:
					charge_lbl.text = "Заряд: %d%%" % int(cur_c)
		else:
			en_bar.value = unit.energy
			en_bar.max_value = unit.max_energy

			if vbox.has_node("UltHotkeyLabel"):
				var ult_hotkey_lbl: Label = vbox.get_node("UltHotkeyLabel")
				var idx := battle_manager.allies.find(unit)
				if idx >= 0:
					ult_hotkey_lbl.text = "[%d]" % (idx + 1)

			var ult_btn: Button = vbox.get_node("UltButtonOnCard")
			
			var can_ult: bool = unit.energy >= unit.max_energy
			if unit.id == KaoriAbilities.ID and int(unit.get_meta("ult_recast_window", 0)) > 0:
				can_ult = true
			if unit.id == "dasha" and not unit.get_meta("circle_dance", false):
				can_ult = false 
				
			if unit.id == ArseniyAbilities.ID and unit.statuses.new_development_turns <= 0:
				can_ult = false
				
			if unit.statuses.skip_next_turn:
				can_ult = false

			if unit.id == "joan_spirit":
				var in_spirit: bool = bool(unit.get_meta("joan_spirit_form", false))
				var wishes: int = int(unit.get_meta("joan_last_wish", 0))
				var required: int = 8 if in_spirit else 12
				can_ult = wishes >= required
				en_bar.max_value = float(required)
				
				if in_spirit:
					ult_btn.text = "★ Последнее желание (%d/%d)" % [wishes, required]
				else:
					ult_btn.text = "★ ДУХ (%d/%d)" % [wishes, required]

			if unit.id == "velzebul":
				var hearts: int = int(unit.get_meta("velzebul_sinful_hearts", 0))
				if hearts < 4:
					can_ult = false
					ult_btn.text = "★ Сверхспособность (%d/4 сердец)" % hearts

			if unit.id == "satomi" and SatomiAbilities.is_in_antimatter_burst(unit):
				can_ult = false
				var sm_c: int = int(unit.get_meta("satomi_smoldering_charges", 0))
				ult_btn.text = "★ Выброс (%d/3)" % sm_c

			if unit.id == "rimes_ascension":
				var crescendo: float = float(unit.get_meta("crescendo_stacks", 0.0))
				can_ult = crescendo >= 100.0
				en_bar.max_value = 100.0
				en_bar.value = crescendo
				ult_btn.text = "★ Крещендо (%.0f%%)" % crescendo

			if int(unit.get_meta("beel_starvation_turns", 0)) > 0:
				can_ult = false
				ult_btn.disabled = true
			elif LevelManager.is_tutorial and not LevelManager.is_ult_allowed_in_tutorial(unit.id):
				ult_btn.disabled = true
			else:
				ult_btn.disabled = not can_ult or battle_manager.phase != battle_manager.Phase.RUNNING
			_update_card_ult_button_style(unit, ult_btn, can_ult)
			
	var status_lbl: Label = vbox.get_node("StatusLabel")
	var statuses: PackedStringArray = []
	if unit.statuses.new_development_turns > 0:
		statuses.append("Нов. разраб. (%d)" % unit.statuses.new_development_turns)
	if unit.statuses.has_dark_seal:
		statuses.append("Тёмн. печать")
	if unit.statuses.patch_turns > 0:
		statuses.append("Заплатка (%d)" % unit.statuses.patch_turns)
	if unit.statuses.atk_buff_turns > 0:
		statuses.append("СА+")
	if unit.statuses.suppression_stacks > 0:
		statuses.append("Подавл. x%d" % unit.statuses.suppression_stacks)
	if unit.statuses.toughness_broken:
		statuses.append("Пробой!")
	if unit.statuses.break_status != "":
		statuses.append(unit.statuses.break_status)
	if unit.statuses.entanglement_stacks > 0:
		statuses.append("Связ. x%d" % unit.statuses.entanglement_stacks)
		
	if unit.has_meta("untargetable") and unit.get_meta("untargetable"):
		statuses.append("Недосягаем")
	if unit.has_meta("priority_target") and unit.get_meta("priority_target"):
		statuses.append("Приор. Цель")
	if unit.has_meta("dead_or_alive") and unit.get_meta("dead_or_alive"):
		statuses.append("Жив/Мертв")
		
	if unit.has_meta("weakness_concentration") and unit.get_meta("weakness_concentration"):
		statuses.append("Концентр.")
	if unit.has_meta("in_fog_buff") and unit.get_meta("in_fog_buff"):
		statuses.append("В Тумане")
	if unit.has_meta("phys_res_reduced_turns") and int(unit.get_meta("phys_res_reduced_turns", 0)) > 0:
		statuses.append("Физ. Слаб.")
	if unit.has_meta("shoji_burn_turns") and int(unit.get_meta("shoji_burn_turns", 0)) > 0:
		statuses.append("Горение [Сёдзи] x%d" % int(unit.get_meta("shoji_burn_stacks", 0)))
		
	if unit.has_meta("circle_dance") and unit.get_meta("circle_dance"):
		statuses.append("Танец")
	if unit.has_meta("overload_turns") and int(unit.get_meta("overload_turns", 0)) > 0:
		statuses.append("Перегруз x%d" % int(unit.get_meta("overload_turns", 0)))
	if unit.has_meta("pirouette_stacks") and int(unit.get_meta("pirouette_stacks", 0)) > 0:
		statuses.append("Пируэт x%d" % int(unit.get_meta("pirouette_stacks", 0)))
		
	if unit.id == "dasha_admin":
		var fp := int(unit.get_meta("dasha_digital_footprint", 0))
		statuses.append("Цифровой след: %d/30" % fp)
	if unit.id == "matvey_admin":
		var dl_ma := int(unit.get_meta("deep_learning_stacks", 0))
		statuses.append("Глуб. изуч: %d/42" % dl_ma)
	if bool(unit.get_meta("server_landlord_active", false)):
		statuses.append("Арендодатель")
	if unit.id == "lenskaya_admin" and int(unit.get_meta("white_hacker_turns", 0)) > 0:
		statuses.append("Белый хакер (%d)" % int(unit.get_meta("white_hacker_turns", 0)))
	if bool(unit.get_meta("antivirus_active", false)) and int(unit.get_meta("antivirus_turns", 0)) > 0:
		statuses.append("Антивирус (%d)" % int(unit.get_meta("antivirus_turns", 0)))
	if unit.id == "rimes_admin" and float(unit.get_meta("rimes_backup_reserve", 0.0)) > 0.0:
		statuses.append("Резерв: %d" % int(float(unit.get_meta("rimes_backup_reserve", 0.0))))
	if int(unit.get_meta("rimes_block_fault_turns", 0)) > 0:
		statuses.append("Блок-сбой (%d)" % int(unit.get_meta("rimes_block_fault_turns", 0)))
		
	if unit.has_meta("danill_talent_stacks") and int(unit.get_meta("danill_talent_stacks", 0)) > 0:
		statuses.append("Защ x%d" % int(unit.get_meta("danill_talent_stacks", 0)))
	if unit.has_meta("danill_taunt_turns") and int(unit.get_meta("danill_taunt_turns", 0)) > 0:
		statuses.append("Провок")
	
	if unit.id == "isaac_admin":
		if int(unit.get_meta("isaac_hacked_turns", 0)) > 0:
			statuses.append("Взлом (%d)" % int(unit.get_meta("isaac_hacked_turns", 0)))
			
	if unit.id == "joan":
		var stacks := int(unit.get_meta("joan_coffee_liqueur_stacks", 0))
		statuses.append("Ликёр %d" % stacks)
		
	# НОВАЯ МЕХАНИКА: Визуализация Пробуждения Вики
	if unit.id == "vika" and int(unit.get_meta("vika_awakening_turns", 0)) > 0:
		statuses.append("Пробужд. (%d)" % int(unit.get_meta("vika_awakening_turns", 0)))
	# Внутри _refresh_unit_panel():
	# Вставьте этот блок прямо перед формированием текста status_lbl:
	if unit.id == "dotseva":
		var stacks := int(unit.get_meta("dotseva_calibration_stacks", 0))
		statuses.append("Калибр. %d" % stacks)
		if int(unit.get_meta("dotseva_fog_turns", 0)) > 0:
			statuses.append("Туман (%d)" % int(unit.get_meta("dotseva_fog_turns", 0)))
		if unit.has_meta("dotseva_debtor_status") and unit.get_meta("dotseva_debtor_status", false):
			statuses.append("Должник")
	if unit.id == "milena":
		var overtone := int(unit.get_meta("milena_overtone_turns", 0))
		if overtone > 0:
			statuses.append("Обертон (%d)" % overtone)
	if unit.id == "kaori_sky_guardian" or unit.id == "kiki_memosprite" or bool(unit.get_meta("is_kiki", false)):
		var lc_stacks: int = int(unit.get_meta("light_conduit_stacks", 0))
		statuses.append("Проводник %d/3" % lc_stacks)
	var gleam_turns := int(unit.get_meta("pusenkov_gleam_of_dreams_turns", 0))
	if gleam_turns == 0 and unit.has_meta("gleam_of_dreams_turns"):
		gleam_turns = int(unit.get_meta("gleam_of_dreams_turns", 0))
	if gleam_turns > 0:
		statuses.append("Проблеск мечтаний (%d)" % gleam_turns)
	var rauni_stacks: int = int(unit.get_meta("pusenkov_talent_dmg_stacks", 0))
	if rauni_stacks == 0 and unit.has_meta("rauni_talent_dmg_stacks"):
		rauni_stacks = int(unit.get_meta("rauni_talent_dmg_stacks", 0))
	if rauni_stacks > 0:
		statuses.append("Рауни: Урон +%d%%" % (rauni_stacks * 50))
	if unit.has_meta("pusenkov_e2_spd_turns") and int(unit.get_meta("pusenkov_e2_spd_turns", 0)) > 0:
		statuses.append("След Скорости (%d)" % int(unit.get_meta("pusenkov_e2_spd_turns", 0)))
	if unit.has_meta("pusenkov_gleam_atk_buff") and unit.id != "pusenkov_sky_guardian":
		statuses.append("СА+ [Проблеск]")
	if unit.has_meta("sicir_e1_atk_buff_turns") and int(unit.get_meta("sicir_e1_atk_buff_turns", 0)) > 0:
		statuses.append("СА +70% (Сицир)")
	if unit.is_ally and unit.has_meta("chosen_star_guide") and String(unit.get_meta("chosen_star_guide")) == "lenskaya_sky_guardian":
		statuses.append("Проводник: Ленская")
	elif unit.is_ally and unit.has_meta("chosen_star_guide") and String(unit.get_meta("chosen_star_guide")) == "marina_sky_guardian":
		statuses.append("Проводник: Марина")
	elif unit.is_ally and unit.has_meta("chosen_star_guide") and String(unit.get_meta("chosen_star_guide")) == "matvey_sky_guardian":
		statuses.append("Проводник: Матвей")

	if unit.has_meta("radiance_status_turns") and int(unit.get_meta("radiance_status_turns", 0)) > 0:
		var owner: CombatUnit = unit.get_meta("radiance_owner")
		if owner:
			statuses.append("Сияние: %s" % owner.display_name)
		else:
			statuses.append("Сияние")
	if unit.id == "rimes":
		var r_stacks := int(unit.get_meta("rimes_talent_stacks", 0))
		if r_stacks > 0:
			statuses.append("Талант x%d" % r_stacks)
		if unit.has_meta("rimes_isolation_target"):
			statuses.append("Изоляция")
	if unit.id == "isaac":
		var stacks := int(unit.get_meta("isaac_theory_stacks", 0))
		if stacks > 0:
			statuses.append("Теория x%d" % stacks)
	if unit.id == "musienko":
		var anni := unit.has_meta("musienko_annihilation_active")
		if anni:
			statuses.append("Аннигил.")
		var retribution := int(unit.get_meta("musienko_retribution_stacks", 0))
		if retribution > 0:
			statuses.append("Возмезд. %d" % retribution)
	if unit.id == "jeff":
		var active: bool = bool(unit.has_meta("jeff_make_noise_active")) and bool(unit.get_meta("jeff_make_noise_active"))
		if active:
			statuses.append("Пошумим!")
			
	if unit.has_meta("rimes_isolation_source"):
		statuses.append("Изолирован")
	if unit.id == "masked_silhouette": # ДОБАВЛЕНО: Вывод слоев Маски на карточку босса
		if unit.has_meta("mask_layers") and int(unit.get_meta("mask_layers", 0)) > 0:
			var layers := int(unit.get_meta("mask_layers", 0))
			statuses.append("Маска %d" % layers)
	if unit.id == "distortion_boss":
		if _distortion_boss_vfx == null or not is_instance_valid(_distortion_boss_vfx):
			_distortion_boss_vfx = DistortionBossVFXScript.new()
			add_child(_distortion_boss_vfx)
		var boss_card_panel: Control = _unit_panels.get(unit, null) as Control
		_distortion_boss_vfx.sync_from_boss(unit, boss_card_panel)
		var syn_stk := int(unit.get_meta("distortion_synthesis_stacks", 0))
		if syn_stk > 0:
			statuses.append("Синтез %d/30 (-%.0f%%)" % [syn_stk, float(syn_stk) * 2.5])
		if int(unit.get_meta("distortion_breached_turns", 0)) > 0:
			statuses.append("Разгермет. (%d)" % int(unit.get_meta("distortion_breached_turns", 0)))
	if unit.id == "distorted_mole":
		if int(unit.get_meta("mole_burrowed_turns", 0)) > 0:
			statuses.append("Под землёй (%d/3)" % int(unit.get_meta("mole_burrow_debuff_hits", 0)))
		if int(unit.get_meta("mole_disoriented_turns", 0)) > 0:
			statuses.append("Дезориент.")
	if unit.id == "haette_town_bandit":
		if bool(unit.get_meta("bandit_bravado", false)):
			statuses.append("Бравада")
		if int(unit.get_meta("bandit_panic_turns", 0)) > 0:
			statuses.append("Паника (%d)" % int(unit.get_meta("bandit_panic_turns", 0)))
	if unit.id == "light_thief":
		var lt_st: int = int(unit.get_meta("light_thief_stolen_stacks", 0))
		if lt_st > 0:
			statuses.append("Свет x%d" % lt_st)
	if unit.id == "empyrean_mannequin":
		if bool(unit.get_meta("mannequin_guard_active", false)):
			statuses.append("Протокол")
	if unit.id == "tutorial_elite":
		var tb_st: int = int(unit.get_meta("tutorial_barrier_stacks", 0))
		if tb_st > 0:
			statuses.append("Барьер %d/4" % tb_st)
		if int(unit.get_meta("tutorial_exam_passed_turns", 0)) > 0:
			statuses.append("Зачёт (%d)" % int(unit.get_meta("tutorial_exam_passed_turns", 0)))
	if unit.id == "beelzebub_devourer":
		var beel_card: Control = _unit_panels.get(unit, null) as Control
		_ensure_beel_vfx().sync_from_boss(unit, beel_card, battle_manager.beel_satiety_active, battle_manager.beel_satiety)
		var ec_st: int = int(unit.get_meta("beel_eclipse_stacks", 0))
		if ec_st > 0:
			statuses.append("Затмение x%d" % ec_st)
	if JeffGreedBossScript.is_gang_member(unit):
		_ensure_jeff_greed_vfx().sync_from_battle(battle_manager, _unit_panels)
		if JeffGreedBossScript.is_in_caress(unit):
			statuses.append("💝 Ласки")
		else:
			var req_h: int = JeffGreedBossScript.get_effective_hits_to_flip(unit)
			var cur_h: int = int(unit.get_meta("jeff_cur_hits", 0))
			statuses.append(("🔥 Возб. %d/%d" % [cur_h, req_h]) if req_h > 1 else "🔥 Возбужд.")
		if int(unit.get_meta("jeff_backstage_fun_turns", 0)) > 0:
			statuses.append("🎭 Веселье (%d)" % int(unit.get_meta("jeff_backstage_fun_turns", 0)))
	if unit.id == "wrong_survivor":
		if not unit.statuses.toughness_broken:
			statuses.append("Корка АМ")
		if int(unit.get_meta("wrong_spasm_turns", 0)) > 0:
			statuses.append("Судорога (%d)" % int(unit.get_meta("wrong_spasm_turns", 0)))
	if unit.id == "corrupted_light_devourer":
		var cg_s: int = int(unit.get_meta("corrupted_glitch_stacks", 0))
		if cg_s > 0:
			statuses.append("Глитч %d/4" % cg_s)
		if bool(unit.get_meta("corrupted_code_collapse", false)):
			statuses.append("Коллапс кода")
		if bool(unit.get_meta("corrupted_overcharge_ready", false)):
			statuses.append("⚡Заряд")
	if unit.is_ally:
		if int(unit.get_meta("jeff_burn_turns", 0)) > 0:
			statuses.append("Горение x%d (%d)" % [maxi(1, int(unit.get_meta("jeff_burn_stacks", 1))), int(unit.get_meta("jeff_burn_turns", 0))])
		if int(unit.get_meta("jeff_slow_turns", 0)) > 0:
			statuses.append("Замедл. (%d)" % int(unit.get_meta("jeff_slow_turns", 0)))
		if int(unit.get_meta("corrupted_slow_turns", 0)) > 0:
			statuses.append("Сбой СКР (%d)" % int(unit.get_meta("corrupted_slow_turns", 0)))
		if int(unit.get_meta("jeff_caress_atk_turns", 0)) > 0:
			statuses.append("💝+%d%% СА (%d)" % [20 * maxi(1, int(unit.get_meta("jeff_caress_atk_stacks", 1))), int(unit.get_meta("jeff_caress_atk_turns", 0))])
	var is_starving_ally: bool = unit.is_ally and int(unit.get_meta("beel_starvation_turns", 0)) > 0
	if is_starving_ally:
		statuses.append("Голодание (%d)" % int(unit.get_meta("beel_starvation_turns", 0)))
	var starv_ov := panel.get_node_or_null("StarvationRedOverlay") as Control
	if is_starving_ally and unit.is_alive():
		if starv_ov == null:
			starv_ov = BeelzebubDevourerVFXScript.create_starvation_card_overlay()
			panel.add_child(starv_ov)
		starv_ov.visible = true
		panel.self_modulate = Color(1.12, 0.86, 0.86, 1.0)
	else:
		if starv_ov != null and is_instance_valid(starv_ov):
			starv_ov.visible = false
		panel.self_modulate = Color(1.0, 1.0, 1.0, 1.0)
	if int(unit.get_meta("beel_curse_e_turns", 0)) > 0:
		statuses.append("Прокл. E (%d)" % int(unit.get_meta("beel_curse_e_turns", 0)))
	if int(unit.get_meta("tutorial_fail_mark_turns", 0)) > 0:
		statuses.append("Незачёт (%d)" % int(unit.get_meta("tutorial_fail_mark_turns", 0)))
			
	var naama_stacks: int = int(unit.get_meta("naama_intox_stacks", 0))
	if naama_stacks > 0:
		statuses.append("Опьянение x%d" % naama_stacks)
		
	# ИСПРАВЛЕНО: Отображение Шока Джеффа на карточке противника
	if unit.has_meta("jeff_bass_listen_turns") and int(unit.get_meta("jeff_bass_listen_turns", 0)) > 0:
		statuses.append("Бассы! (%d)" % int(unit.get_meta("jeff_bass_listen_turns", 0)))
		
	if unit.has_meta("naama_dot_vuln_turns") and int(unit.get_meta("naama_dot_vuln_turns", 0)) > 0:
		statuses.append("DoT Слаб. (%d)" % int(unit.get_meta("naama_dot_vuln_turns", 0)))
		
	if unit.has_meta("naama_kiss_turns") and int(unit.get_meta("naama_kiss_turns", 0)) > 0:
		statuses.append("Поцелуй (%d)" % int(unit.get_meta("naama_kiss_turns", 0)))

	if unit.has_meta("leopard_speed_turns") and int(unit.get_meta("leopard_speed_turns", 0)) > 0:
		var l_spd: int = int(unit.get_meta("leopard_speed_turns", 0))
		var l_bonus: int = int(float(unit.get_meta("leopard_speed_bonus", 0.0)) * 100.0)
		statuses.append("Свидание +%d%% (%d)" % [l_bonus, l_spd])
	
	if unit.id == "lenskaya":
		var manipulation: int = int(unit.get_meta("lenskaya_manipulation", 0))
		if manipulation > 0:
			statuses.append("Манипул. %d" % manipulation)
		var stinger: int = int(unit.get_meta("lenskaya_stinger_turns", 0))
		if stinger > 0:
			statuses.append("Жало (%d)" % stinger)
			
	if unit.id == "keloist":
		var stacks := int(unit.get_meta("keloist_command_stacks", 0))
		if stacks > 0:
			statuses.append("Команд. %d" % stacks)
	
	if unit.id == "sara_admin":
		if int(unit.get_meta("sara_dev_env_turns", 0)) > 0:
			statuses.append("Среда (%d)" % int(unit.get_meta("sara_dev_env_turns", 0)))
			
	if unit.id == "joan_spirit":
		var stacks := int(unit.get_meta("joan_regret", 0))
		if stacks > 0:
			statuses.append("Сожаление: %d" % stacks)
			
	if unit.has_meta("lenskaya_bounty_turns") and int(unit.get_meta("lenskaya_bounty_turns", 0)) > 0:
		statuses.append("Награда (%d)" % int(unit.get_meta("lenskaya_bounty_turns", 0)))
		
	if unit.has_meta("lenskaya_slow_turns") and int(unit.get_meta("lenskaya_slow_turns", 0)) > 0:
		statuses.append("Замедлен (%d)" % int(unit.get_meta("lenskaya_slow_turns", 0)))
		
	if unit.id == "velzebul":
		var hearts := int(unit.get_meta("velzebul_sinful_hearts", 0))
		statuses.append("Сердца %d/4" % hearts)
		if bool(unit.get_meta("velzebul_in_offering", false)):
			statuses.append("Подношение")
	if unit.has_meta("velzebul_seal_turns") and int(unit.get_meta("velzebul_seal_turns", 0)) > 0:
		statuses.append("Печать (%d)" % int(unit.get_meta("velzebul_seal_turns", 0)))
	if unit.has_meta("velzebul_ice_quantum_res_turns") and int(unit.get_meta("velzebul_ice_quantum_res_turns", 0)) > 0:
		statuses.append("Срез Рез. (%d)" % int(unit.get_meta("velzebul_ice_quantum_res_turns", 0)))

	if unit.id == "marina_sky_guardian":
		var zone_turns := int(unit.get_meta("marina_sk_elysium_zone_turns", 0))
		if zone_turns > 0:
			statuses.append("Зона: %d х." % zone_turns)
		var link_turns := int(unit.get_meta("marina_sk_link_turns", 0))
		if link_turns > 0:
			var linked_ally: CombatUnit = unit.get_meta("marina_sk_linked_ally", null)
			if linked_ally != null:
				statuses.append("Связь: %s (%d)" % [linked_ally.display_name, link_turns])
			else:
				statuses.append("Связь (%d)" % link_turns)

	if unit.has_meta("marina_sk_linked_by"):
		var marina: CombatUnit = unit.get_meta("marina_sk_linked_by", null)
		if marina != null and marina.is_alive():
			var l_turns := int(marina.get_meta("marina_sk_link_turns", 0))
			statuses.append("Связь Марины (%d)" % l_turns)
	elif unit is Memosprite and unit.owner != null and unit.owner.has_meta("marina_sk_linked_by"):
		var marina: CombatUnit = unit.owner.get_meta("marina_sk_linked_by", null)
		if marina != null and marina.is_alive():
			var l_turns := int(marina.get_meta("marina_sk_link_turns", 0))
			statuses.append("Связь Марины (%d)" % l_turns)

	if unit.id == "rimes_ascension":
		var c_stacks := float(unit.get_meta("crescendo_stacks", 0.0))
		statuses.append("Крещендо %.0f%%" % c_stacks)
		var t_stacks := int(unit.get_meta("talent_dmg_stacks", 0))
		if t_stacks > 0:
			statuses.append("Урон +%d%%" % (t_stacks * 20))
		var r_turns := int(unit.get_meta("rimes_rupture_zone_turns", 0))
		if r_turns > 0:
			statuses.append("Зона Разлома (%d)" % r_turns)

	if unit.id == "musienko_light_devourer":
		var m_zt := int(unit.get_meta("musienko_ld_zone_turns", 0))
		if m_zt > 0:
			statuses.append("🌑 Молчание Бытия: %d х." % m_zt)
		var m_ts := int(unit.get_meta("musienko_ld_talent_stacks", 0))
		if m_ts > 0 and int(unit.get_meta("musienko_ld_talent_turns", 0)) > 0:
			statuses.append("Пробитие +%d%%" % (m_ts * 3))
	if unit.id == "empyrean_spirit_dotseva":
		if int(unit.get_meta("phase", 1)) == 1 and bool(unit.get_meta("empyrean_dotseva_tgh_locked", false)):
			statuses.append("🔒 НЕ УБИВАТЬ (Бейте Отражение!)")
		var s_cnt := int(unit.get_meta("empyrean_seal_stacks", 0))
		if s_cnt > 0:
			statuses.append("✨ Небесная Печать x%d/3" % s_cnt)
		var sl_t := int(unit.get_meta("empyrean_shattered_light_turns", 0))
		if sl_t > 0:
			statuses.append("💥 Расколотый Свет (%d х.)" % sl_t)
	if unit.id == "dotseva_reflection":
		if bool(unit.get_meta("reflection_shell_active", false)):
			statuses.append("🪞 Зеркальная Оболочка")
		if int(unit.get_meta("empyrean_crack_vuln_turns", 0)) > 0:
			statuses.append("✨ Трещина Света (+25% Проб.)")

	if unit.id == "antimatter_paws" or (unit is Memosprite and (unit as Memosprite).definition != null and (unit as Memosprite).definition.id == "antimatter_paws"):
		var charges := int((unit as Memosprite).get_charge()) if unit is Memosprite and (unit as Memosprite).charge_comp != null else 1
		statuses.append("Заряды: %d/4" % charges)
		var t3_stacks := int(unit.get_meta("paws_trace3_stacks", 0))
		if t3_stacks > 0:
			statuses.append("Т3 x%d" % t3_stacks)

	if unit.has_meta("anomaly_cycle_dmg_buff"):
		var ac_buff := float(unit.get_meta("anomaly_cycle_dmg_buff", 0.0))
		if ac_buff > 0.0:
			statuses.append("🌀 Урон +%d%%" % int(ac_buff * 100.0))
		
	# Статусы Сангинии Ял
	if unit.has_meta("sanguinia_special_guest_charges"):
		var guest_charges := int(unit.get_meta("sanguinia_special_guest_charges", 0))
		statuses.append("Особый гость: %d" % guest_charges)

	if unit.id == "sanguinia":
		var waves := int(unit.get_meta("sanguinia_waves", 0))
		statuses.append("Волны: %d/47" % waves)
		if unit.has_meta("sanguinia_e4_atk_turns") and int(unit.get_meta("sanguinia_e4_atk_turns", 0)) > 0:
			statuses.append("E4 СА+ (%d)" % int(unit.get_meta("sanguinia_e4_atk_turns", 0)))
		if unit.has_meta("sanguinia_e2_dmg_turns") and int(unit.get_meta("sanguinia_e2_dmg_turns", 0)) > 0:
			statuses.append("E2 Урон+ (%d)" % int(unit.get_meta("sanguinia_e2_dmg_turns", 0)))

	if unit.has_meta("sanguinia_q_atk_turns") and int(unit.get_meta("sanguinia_q_atk_turns", 0)) > 0:
		statuses.append("СА+ [Сангиния Q] (%d)" % int(unit.get_meta("sanguinia_q_atk_turns", 0)))

	if unit.has_meta("sanguinia_prep_atk_turns") and int(unit.get_meta("sanguinia_prep_atk_turns", 0)) > 0:
		statuses.append("СА+ [Готовьтесь] (%d)" % int(unit.get_meta("sanguinia_prep_atk_turns", 0)))

	if unit.has_meta("sanguinia_tech_spd_turns") and int(unit.get_meta("sanguinia_tech_spd_turns", 0)) > 0:
		statuses.append("СКР+ [Сангиния] (%d)" % int(unit.get_meta("sanguinia_tech_spd_turns", 0)))

	if unit.has_meta("sanguinia_talent_dmg_boost"):
		statuses.append("Урон+ 100% [Сангиния]")

	# Статусы Сицир и её ослаблений
	if unit.id == "sicir":
		var z_turns := int(unit.get_meta("sicir_lead_storm_turns", 0))
		if z_turns > 0:
			statuses.append("Свинцовая буря (%d)" % z_turns)
		var debt := int(unit.get_meta("sicir_debt_stacks", 0))
		if debt > 0:
			statuses.append("Долг: %d/30" % debt)
		var col := int(unit.get_meta("sicir_collector_stacks", 0))
		if col > 0:
			statuses.append("Коллектор: %d" % col)
		if unit.has_meta("sicir_e1_atk_buff_turns") and int(unit.get_meta("sicir_e1_atk_buff_turns", 0)) > 0:
			statuses.append("Э1 СА+70%")

	if unit.has_meta("sicir_lead_storm_res_debuff") and bool(unit.get_meta("sicir_lead_storm_res_debuff", false)):
		statuses.append("Срез Рез. -20%")
	if bool(unit.get_meta("sicir_kneecapping", false)):
		statuses.append("Стрельба по коленям")
	if int(unit.get_meta("sicir_spd_debuff_turns", 0)) > 0:
		statuses.append("Замедлен (-10%)")
	if bool(unit.get_meta("sicir_talent_def_active", false)):
		statuses.append("Раскол защиты (-40%)")
	if unit.has_meta("flow_of_blood_atk_stacks") and int(unit.get_meta("flow_of_blood_atk_stacks", 0)) > 0:
		statuses.append("Течение крови x%d" % int(unit.get_meta("flow_of_blood_atk_stacks", 0)))

	# Статусы Михаила и его ослаблений
	if bool(unit.get_meta("jeff_ld_listener", false)):
		statuses.append("🎧 Слушатель")
	if unit.has_meta("mikhail_leadership_stacks") and int(unit.get_meta("mikhail_leadership_stacks", 0)) > 0:
		var l_st := int(unit.get_meta("mikhail_leadership_stacks", 0))
		if bool(unit.get_meta("mikhail_leadership_locked", false)):
			statuses.append("Лидерство: 15 (Фикс.)")
		else:
			statuses.append("Лидерство: %d/15" % l_st)
	if unit.has_meta("mikhail_zone_time_stream_turns") and int(unit.get_meta("mikhail_zone_time_stream_turns", 0)) > 0:
		statuses.append("Течение времени (%d)" % int(unit.get_meta("mikhail_zone_time_stream_turns", 0)))
	if unit.has_meta("mikhail_vision_of_end_turns") and int(unit.get_meta("mikhail_vision_of_end_turns", 0)) > 0:
		statuses.append("Видение конца (%d)" % int(unit.get_meta("mikhail_vision_of_end_turns", 0)))
	if unit.has_meta("mikhail_life_drain") and bool(unit.get_meta("mikhail_life_drain")):
		statuses.append("Вытягивание жизни (%d/6)" % int(unit.get_meta("mikhail_life_drain_hits", 0)))
	if bool(unit.get_meta("mikhail_daze", false)):
		statuses.append("Ошеломление")
	if unit.has_meta("mikhail_def_down_turns") and int(unit.get_meta("mikhail_def_down_turns", 0)) > 0:
		statuses.append("Срез Защ. -20%")

	# Статусы Матвея • Хранителя небес и его Духов Памяти
	if unit.id == "matvey_sky_guardian":
		var act_m := String(unit.get_meta("active_memosprite", "rimes"))
		statuses.append("Форма: %s" % ("Раймс" if act_m == "rimes" else "Хикари"))
		if MatveySkyGuardianAbilities.is_olymp_zone_active(battle_manager):
			var rem_av := 0
			if battle_manager != null:
				for s in battle_manager.sanguinia_summons:
					if s != null and s.id == "olymp_zone_timer":
						rem_av = int(s.action_value)
						break
			statuses.append("🏛 Олимп (%d ИД)" % rem_av)
		if bool(unit.get_meta("enhanced_skill_q_ready", false)):
			statuses.append("💥 Усил. Q")
	if unit.has_meta("rimes_trace3_dmg_red"):
		statuses.append("Раймс (Агро +20%, Защита +20%)")
	if unit.has_meta("clouds_away_dmg_buff_turns") and int(unit.get_meta("clouds_away_dmg_buff_turns", 0)) > 0:
		statuses.append("Тучи прочь (+80%)")
	if unit.has_meta("hikari_passive_spd_active") and bool(unit.get_meta("hikari_passive_spd_active")):
		statuses.append("Хикари (+14% СКР)")
	if unit.has_meta("olymp_summon_stacks") and int(unit.get_meta("olymp_summon_stacks", 0)) > 0:
		statuses.append("Призыв x%d" % int(unit.get_meta("olymp_summon_stacks", 0)))
	if unit.has_meta("scorch_burnout_active"):
		if bool(unit.get_meta("scorch_burnout_permanent", false)):
			statuses.append("🔥 Выжигание (Пост.)")
		elif int(unit.get_meta("scorch_burnout_turns", 0)) > 0:
			statuses.append("🔥 Выжигание (%d х.)" % int(unit.get_meta("scorch_burnout_turns", 0)))

	# Статусы Доцевой • Хранителя небес
	var dotseva_eb_turns := int(unit.get_meta("dotseva_empyrean_blessing_turns", 0))
	if dotseva_eb_turns > 0:
		statuses.append("✨ Благословение Эмпирейцев (%d)" % dotseva_eb_turns)
	elif unit.is_ally and battle_manager != null and DotsevaSkyGuardianAbilities.is_sky_guardian(unit):
		var d_sg := battle_manager.get_dotseva_sky_guardian_unit()
		if d_sg != null and int(d_sg.get_meta("dotseva_empyrean_blessing_turns", 0)) > 0:
			statuses.append("СА+ [Благословение]")
	var dotseva_fs_turns := int(unit.get_meta("dotseva_fallen_star_turns", 0))
	if dotseva_fs_turns > 0:
		statuses.append("🌟 Павшая звезда (%d)" % dotseva_fs_turns)
	if int(unit.get_meta("dotseva_q_dmg_buff_turns", 0)) > 0:
		statuses.append("Урон +50% [Доцева]")
	if int(unit.get_meta("dotseva_tech_dmg_buff_turns", 0)) > 0:
		statuses.append("Урон +15% [Техн. Доцевой]")

	# Статусы Наамы • Пожирательницы света
	var naama_lord_t := int(unit.get_meta("naama_ld_lord_turns", 0))
	if naama_lord_t > 0:
		statuses.append("🔥 Лорд Опустошения (%d х.)" % naama_lord_t)
	var naama_q_t := int(unit.get_meta("naama_ld_q_turns", 0))
	if naama_q_t > 0:
		statuses.append("❄ Наама Q (%d х.)" % naama_q_t)
	if int(unit.get_meta("naama_ld_e1_turns", 0)) > 0:
		statuses.append("✦ Э1 Наамы (%d х.)" % int(unit.get_meta("naama_ld_e1_turns", 0)))
	if int(unit.get_meta("naama_ld_trace3_dmg_turns", 0)) > 0:
		statuses.append("❄ Урон+30%% (%d х.)" % int(unit.get_meta("naama_ld_trace3_dmg_turns", 0)))
	if int(unit.get_meta("naama_ld_non_ld_dmg_turns", 0)) > 0:
		statuses.append("❄ Ульт Наамы +30%% (%d х.)" % int(unit.get_meta("naama_ld_non_ld_dmg_turns", 0)))
	if bool(unit.get_meta("naama_ld_libido_permanent", false)):
		statuses.append("💋 Либидо (∞)")
	elif int(unit.get_meta("naama_ld_libido_turns", 0)) > 0:
		statuses.append("💋 Либидо (%d х.)" % int(unit.get_meta("naama_ld_libido_turns", 0)))

	# Статусы Данила • Пожирателя света
	if int(unit.get_meta("danil_ld_marshal_turns", 0)) > 0:
		statuses.append("🛡️ Маршал уничтожения (%d х.)" % int(unit.get_meta("danil_ld_marshal_turns", 0)))
	if int(unit.get_meta("danil_ld_e6_debt_turns", 0)) > 0:
		statuses.append("💀 Долг Э6 (%d х.)" % int(unit.get_meta("danil_ld_e6_debt_turns", 0)))
	if int(unit.get_meta("danil_ld_talent_be_turns", 0)) > 0:
		statuses.append("🌌 ЭП+35%% (%d х.)" % int(unit.get_meta("danil_ld_talent_be_turns", 0)))
	if int(unit.get_meta("danil_ld_ult_we_turns", 0)) > 0:
		statuses.append("⚡ Эфф. пробития+10%% (%d х.)" % int(unit.get_meta("danil_ld_ult_we_turns", 0)))
	if int(unit.get_meta("danil_ld_ult_vuln_turns", 0)) > 0:
		statuses.append("💥 Пробитие+20%% (%d х.)" % int(unit.get_meta("danil_ld_ult_vuln_turns", 0)))
	if bool(unit.get_meta("new_life_active", false)):
		statuses.append("⚡ Новая жизнь (%d/2)" % int(unit.get_meta("new_life_basic_count", 0)))
	if int(unit.get_meta("sepsis_stacks", 0)) > 0:
		statuses.append("🩸 Сепсис (%d/6)" % int(unit.get_meta("sepsis_stacks", 0)))

	# Огненная аура «Лорда Опустошения» вокруг карточки усиленного союзника
	var lord_vfx := panel.get_node_or_null("NaamaLDLordVFX")
	if naama_lord_t > 0 and unit.is_alive():
		if lord_vfx == null:
			lord_vfx = NaamaLDLordVFXScript.new()
			lord_vfx.name = "NaamaLDLordVFX"
			panel.add_child(lord_vfx)
		lord_vfx.set_active(true)
	elif lord_vfx != null:
		lord_vfx.set_active(false)
		
	status_lbl.text = ", ".join(statuses) if not statuses.is_empty() else "—"

	var is_charmed: bool = bool(unit.get_meta("charmed_by_naama", false)) or unit.statuses.skip_next_turn_source == "Очарование"

	if is_charmed:
		if panel.has_node("FreezeOverlay"):
			panel.get_node("FreezeOverlay").visible = false

		var charm_bubble := panel.get_node_or_null("CharmedHeartBubbleOverlay") as CharmedHeartBubbleOverlay
		if charm_bubble == null:
			charm_bubble = CharmedHeartBubbleOverlay.new()
			panel.add_child(charm_bubble)
		charm_bubble.visible = true
	else:
		if panel.has_node("CharmedHeartBubbleOverlay"):
			panel.get_node("CharmedHeartBubbleOverlay").visible = false

		if panel.has_node("FreezeOverlay"):
			panel.get_node("FreezeOverlay").visible = unit.statuses.skip_next_turn
		else:
			if unit.statuses.skip_next_turn:
				var ice_overlay := ColorRect.new()
				ice_overlay.name = "FreezeOverlay"
				ice_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
				ice_overlay.color = Color(0.4, 0.75, 1.0, 0.35) # Полупрозрачный голубой лед
				ice_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
				panel.add_child(ice_overlay)

	if not unit.is_alive() and unit.has_meta("has_supernova_crater"):
		unit.remove_meta("has_supernova_crater")
		var decal = panel.get_node_or_null("SupernovaCraterDecal")
		if decal != null and is_instance_valid(decal):
			if decal.has_method("fade_out_and_remove"):
				decal.fade_out_and_remove()
			else:
				decal.queue_free()

	var is_transitioning_phase: bool = (not unit.is_ally) and (bool(unit.get_meta("pending_phase_transition", false)) or (battle_manager != null and battle_manager.can_unit_phase_transition(unit)))
	if not unit.is_alive() and not unit.is_ally and not is_transitioning_phase:
		if not panel.has_node("DefeatOverlay"):
			var def_overlay := ColorRect.new()
			def_overlay.name = "DefeatOverlay"
			def_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
			def_overlay.color = Color(0.04, 0.04, 0.06, 0.80)
			def_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
			var def_lbl := Label.new()
			def_lbl.text = "💀 ПОВЕРЖЕН"
			def_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			def_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
			def_lbl.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
			def_lbl.add_theme_font_size_override("font_size", 13)
			def_lbl.add_theme_color_override("font_color", Color(1.0, 0.35, 0.35, 1.0))
			def_overlay.add_child(def_lbl)
			panel.add_child(def_overlay)
		panel.modulate = Color(0.20, 0.20, 0.24, 0.70)
	else:
		var old_def := panel.get_node_or_null("DefeatOverlay")
		if old_def != null and is_instance_valid(old_def):
			old_def.queue_free()
		if not panel.has_meta("damage_tween"):
			panel.modulate = _get_unit_base_modulate(unit)
		
	if not unit.is_ally and unit.statuses.toughness_broken:
		LevelManager.on_toughness_broken(self)
	
	_update_console_hud()
	_update_antimatter_hud()
	_update_moon_maiden_hud()
	
	_check_update_spirit_form_vfx()
	_check_update_doceva_zone_vfx()
	_check_update_olymp_zone_vfx()
	
	if unit.id == "lenskaya_antimatter":
		_update_lenskaya_antimatter_card_vfx(unit, panel)

	var active_border := panel.get_node_or_null("ActiveTurnBorder") as Control
	if active_border != null:
		var is_active := (battle_manager != null and battle_manager.current_unit == unit and battle_manager.phase == battle_manager.Phase.RUNNING)
		if is_active:
			active_border.show()
			active_border.modulate.a = 1.0
		elif not panel.has_meta("resetting_visual") and panel != _highlighted_unit_panel:
			active_border.hide()
			active_border.modulate.a = 0.0

	if panel.has_node("TargetReticle"):
		panel.get_node("TargetReticle").queue_redraw()
	if vbox.has_node("TghBar"):
		vbox.get_node("TghBar").queue_redraw()
	
	if battle_manager.current_unit and battle_manager.current_unit.id == "joan_spirit" and bool(battle_manager.current_unit.get_meta("joan_spirit_form", false)):
		if not battle_manager._is_processing_ult_queue and battle_manager.ult_queue.is_empty():
			_set_action_buttons_disabled(false)
			_update_action_buttons(battle_manager.current_unit)
		
func _setup_inspect_ui() -> void:
	var panel: PanelContainer = %InspectPanel
	panel.custom_minimum_size = Vector2(960, 640)
	panel.offset_left = -480.0
	panel.offset_top = -320.0
	panel.offset_right = 480.0
	panel.offset_bottom = 320.0
	
	inspect_overlay.z_index = 100
	inspect_overlay.color = Color(0.02, 0.03, 0.05, 0.80)
	
	var panel_sb := StyleBoxFlat.new()
	panel_sb.bg_color = Color(0.08, 0.10, 0.15, 0.98)
	panel_sb.border_color = Color(0.28, 0.38, 0.58, 0.85)
	panel_sb.set_border_width_all(2)
	panel_sb.set_corner_radius_all(14)
	panel_sb.shadow_color = Color(0, 0, 0, 0.6)
	panel_sb.shadow_size = 20
	panel_sb.shadow_offset = Vector2(0, 8)
	panel.add_theme_stylebox_override("panel", panel_sb)
	
	var margin: MarginContainer = panel.get_node("InspectMargin") as MarginContainer
	margin.add_theme_constant_override("margin_left", 20)
	margin.add_theme_constant_override("margin_right", 20)
	margin.add_theme_constant_override("margin_top", 16)
	margin.add_theme_constant_override("margin_bottom", 16)
	
	var inspect_vbox: VBoxContainer = margin.get_node("InspectVBox") as VBoxContainer
	inspect_vbox.add_theme_constant_override("separation", 12)
	
	# Удаляем старые статические метки
	for child in inspect_vbox.get_children():
		if child is Label and (child.name == "InspectStatsLabel" or child.name == "InspectEffectsLabel" or child.name == "InspectSkillsLabel"):
			inspect_vbox.remove_child(child)
			child.queue_free()
			
	# Отсоединяем сохраняемые узлы от старого родителя
	for n in [inspect_title, inspect_stats, inspect_effects, inspect_skills, btn_close_inspect]:
		if n and n.get_parent():
			n.get_parent().remove_child(n)
			
	# --- 1. ШАПКА ОКНА (HEADER) ---
	var header_hbox := HBoxContainer.new()
	header_hbox.add_theme_constant_override("separation", 10)
	
	var elem_panel := PanelContainer.new()
	elem_panel.name = "ElemPanel"
	_inspect_elem_label = Label.new()
	_inspect_elem_label.add_theme_font_size_override("font_size", 13)
	elem_panel.add_child(_inspect_elem_label)
	header_hbox.add_child(elem_panel)
	
	inspect_title.add_theme_font_size_override("font_size", 22)
	inspect_title.add_theme_color_override("font_color", Color(0.96, 0.98, 1.0))
	inspect_title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	header_hbox.add_child(inspect_title)
	
	var path_panel := PanelContainer.new()
	path_panel.name = "PathPanel"
	_inspect_path_label = Label.new()
	_inspect_path_label.add_theme_font_size_override("font_size", 13)
	path_panel.add_child(_inspect_path_label)
	header_hbox.add_child(path_panel)
	
	var tag_panel := PanelContainer.new()
	tag_panel.name = "TagPanel"
	_inspect_tag_label = Label.new()
	_inspect_tag_label.add_theme_font_size_override("font_size", 13)
	tag_panel.add_child(_inspect_tag_label)
	header_hbox.add_child(tag_panel)
	
	var header_spacer := Control.new()
	header_spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header_hbox.add_child(header_spacer)
	
	_btn_inspect_header_close = Button.new()
	_btn_inspect_header_close.text = "✕"
	_btn_inspect_header_close.custom_minimum_size = Vector2(34, 34)
	_btn_inspect_header_close.add_theme_font_size_override("font_size", 16)
	var close_sb := StyleBoxFlat.new()
	close_sb.bg_color = Color(0.18, 0.22, 0.32, 0.8)
	close_sb.border_color = Color(0.35, 0.45, 0.65, 0.7)
	close_sb.set_border_width_all(1)
	close_sb.set_corner_radius_all(8)
	_btn_inspect_header_close.add_theme_stylebox_override("normal", close_sb)
	var close_sb_h := close_sb.duplicate() as StyleBoxFlat
	close_sb_h.bg_color = Color(0.70, 0.20, 0.25, 0.95)
	close_sb_h.border_color = Color(0.95, 0.40, 0.45, 1.0)
	_btn_inspect_header_close.add_theme_stylebox_override("hover", close_sb_h)
	_btn_inspect_header_close.pressed.connect(_close_inspect)
	header_hbox.add_child(_btn_inspect_header_close)
	
	inspect_vbox.add_child(header_hbox)
	
	# --- 2. ПАНЕЛЬ ВКЛАДОК (TAB BAR) ---
	var tab_bar_hbox := HBoxContainer.new()
	tab_bar_hbox.add_theme_constant_override("separation", 10)
	
	_btn_inspect_tab_info = Button.new()
	_btn_inspect_tab_info.text = "ℹ Инфо"
	_btn_inspect_tab_info.custom_minimum_size = Vector2(180, 38)
	_btn_inspect_tab_info.add_theme_font_size_override("font_size", 15)
	_btn_inspect_tab_info.pressed.connect(_switch_inspect_tab.bind(0))
	tab_bar_hbox.add_child(_btn_inspect_tab_info)
	
	_btn_inspect_tab_skills = Button.new()
	_btn_inspect_tab_skills.text = "⚔ Умения"
	_btn_inspect_tab_skills.custom_minimum_size = Vector2(180, 38)
	_btn_inspect_tab_skills.add_theme_font_size_override("font_size", 15)
	_btn_inspect_tab_skills.pressed.connect(_switch_inspect_tab.bind(1))
	tab_bar_hbox.add_child(_btn_inspect_tab_skills)
	
	_btn_inspect_tab_cone = Button.new()
	_btn_inspect_tab_cone.text = "🛡 Световой конус"
	_btn_inspect_tab_cone.custom_minimum_size = Vector2(200, 38)
	_btn_inspect_tab_cone.add_theme_font_size_override("font_size", 15)
	_btn_inspect_tab_cone.pressed.connect(_switch_inspect_tab.bind(2))
	tab_bar_hbox.add_child(_btn_inspect_tab_cone)
	
	inspect_vbox.add_child(tab_bar_hbox)
	
	# --- 3. КОНТЕЙНЕР СОДЕРЖИМОГО ВКЛАДОК ---
	var tabs_content := PanelContainer.new()
	tabs_content.size_flags_vertical = Control.SIZE_EXPAND_FILL
	tabs_content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var content_sb := StyleBoxFlat.new()
	content_sb.bg_color = Color(0.05, 0.07, 0.11, 0.5)
	content_sb.border_color = Color(0.18, 0.24, 0.35, 0.6)
	content_sb.set_border_width_all(1)
	content_sb.set_corner_radius_all(10)
	content_sb.content_margin_left = 12
	content_sb.content_margin_right = 12
	content_sb.content_margin_top = 12
	content_sb.content_margin_bottom = 12
	tabs_content.add_theme_stylebox_override("panel", content_sb)
	
	# Вкладка 1: "Инфо" (Характеристики + Эффекты)
	_inspect_view_info = HBoxContainer.new()
	_inspect_view_info.add_theme_constant_override("separation", 14)
	_inspect_view_info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_inspect_view_info.size_flags_vertical = Control.SIZE_EXPAND_FILL
	
	var stats_card := _create_inspect_card("📊 БОЕВЫЕ ХАРАКТЕРИСТИКИ", Color(0.40, 0.75, 1.0))
	inspect_stats.custom_minimum_size = Vector2(0, 0)
	inspect_stats.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	inspect_stats.size_flags_vertical = Control.SIZE_EXPAND_FILL
	inspect_stats.fit_content = true
	inspect_stats.scroll_active = false
	inspect_stats.add_theme_font_size_override("normal_font_size", 14)
	var stats_scroll := ScrollContainer.new()
	stats_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	stats_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	stats_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	stats_scroll.add_child(inspect_stats)
	stats_card.get_node("VBox").add_child(stats_scroll)
	_inspect_view_info.add_child(stats_card)
	
	var effects_card := _create_inspect_card("✨ АКТИВНЫЕ ЭФФЕКТЫ (БАФФЫ И ДЕБАФФЫ)", Color(0.75, 0.55, 1.0))
	inspect_effects.custom_minimum_size = Vector2(0, 0)
	inspect_effects.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	inspect_effects.size_flags_vertical = Control.SIZE_EXPAND_FILL
	inspect_effects.fit_content = true
	inspect_effects.scroll_active = false
	inspect_effects.add_theme_font_size_override("normal_font_size", 14)
	var effects_scroll := ScrollContainer.new()
	effects_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	effects_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	effects_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	effects_scroll.add_child(inspect_effects)
	effects_card.get_node("VBox").add_child(effects_scroll)
	_inspect_view_info.add_child(effects_card)
	
	tabs_content.add_child(_inspect_view_info)
	
	# Вкладка 2: "Умения" (Боевые навыки + Эйдолоны)
	_inspect_view_skills = HBoxContainer.new()
	_inspect_view_skills.add_theme_constant_override("separation", 14)
	_inspect_view_skills.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_inspect_view_skills.size_flags_vertical = Control.SIZE_EXPAND_FILL
	
	var skills_card := _create_inspect_card("⚔ БОЕВЫЕ УМЕНИЯ", Color(0.35, 0.80, 1.0))
	inspect_skills.custom_minimum_size = Vector2(0, 0)
	inspect_skills.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	inspect_skills.size_flags_vertical = Control.SIZE_EXPAND_FILL
	inspect_skills.fit_content = true
	inspect_skills.scroll_active = false
	inspect_skills.add_theme_font_size_override("normal_font_size", 14)
	var skills_scroll := ScrollContainer.new()
	skills_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	skills_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	skills_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	skills_scroll.add_child(inspect_skills)
	skills_card.get_node("VBox").add_child(skills_scroll)
	_inspect_view_skills.add_child(skills_card)
	
	var eidolons_card := _create_inspect_card("🌟 ЭЙДОЛОНЫ (E0–E6)", Color(1.0, 0.85, 0.35))
	_inspect_eidolon_rank_label = Label.new()
	_inspect_eidolon_rank_label.text = "Ранг: E0"
	_inspect_eidolon_rank_label.add_theme_font_size_override("font_size", 13)
	_inspect_eidolon_rank_label.add_theme_color_override("font_color", Color(1.0, 0.88, 0.35))
	var eidolons_header_row: HBoxContainer = eidolons_card.get_node("VBox/HeaderRow")
	eidolons_header_row.add_child(_inspect_eidolon_rank_label)
	
	var eidolons_scroll := ScrollContainer.new()
	eidolons_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	eidolons_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	eidolons_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_inspect_eidolons_list_vbox = VBoxContainer.new()
	_inspect_eidolons_list_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_inspect_eidolons_list_vbox.add_theme_constant_override("separation", 8)
	eidolons_scroll.add_child(_inspect_eidolons_list_vbox)
	eidolons_card.get_node("VBox").add_child(eidolons_scroll)
	_inspect_view_skills.add_child(eidolons_card)
	
	tabs_content.add_child(_inspect_view_skills)
	
	# Вкладка 3: "Световой конус"
	_inspect_view_cone = CenterContainer.new()
	_inspect_view_cone.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_inspect_view_cone.size_flags_vertical = Control.SIZE_EXPAND_FILL
	
	_inspect_cone_card = PanelContainer.new()
	_inspect_cone_card.custom_minimum_size = Vector2(760, 420)
	
	_inspect_cone_content_vbox = VBoxContainer.new()
	_inspect_cone_content_vbox.add_theme_constant_override("separation", 10)
	_inspect_cone_content_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_inspect_cone_content_vbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
	
	var cone_top_row := HBoxContainer.new()
	cone_top_row.add_theme_constant_override("separation", 10)
	_inspect_cone_stars_label = Label.new()
	_inspect_cone_stars_label.add_theme_font_size_override("font_size", 18)
	cone_top_row.add_child(_inspect_cone_stars_label)
	
	_inspect_cone_tier_label = Label.new()
	_inspect_cone_tier_label.add_theme_font_size_override("font_size", 14)
	cone_top_row.add_child(_inspect_cone_tier_label)
	
	var cone_spacer := Control.new()
	cone_spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cone_top_row.add_child(cone_spacer)
	
	var cone_path_panel := PanelContainer.new()
	cone_path_panel.name = "ConePathPanel"
	_inspect_cone_path_label = Label.new()
	_inspect_cone_path_label.add_theme_font_size_override("font_size", 13)
	cone_path_panel.add_child(_inspect_cone_path_label)
	cone_top_row.add_child(cone_path_panel)
	_inspect_cone_content_vbox.add_child(cone_top_row)
	
	_inspect_cone_name_label = Label.new()
	_inspect_cone_name_label.add_theme_font_size_override("font_size", 22)
	_inspect_cone_content_vbox.add_child(_inspect_cone_name_label)
	
	_inspect_cone_carrier_label = Label.new()
	_inspect_cone_carrier_label.add_theme_font_size_override("font_size", 13)
	_inspect_cone_content_vbox.add_child(_inspect_cone_carrier_label)
	
	_inspect_cone_content_vbox.add_child(HSeparator.new())
	
	var cone_passive_title := Label.new()
	cone_passive_title.text = "📜 ПАССИВНЫЙ НАВЫК:"
	cone_passive_title.add_theme_font_size_override("font_size", 14)
	cone_passive_title.add_theme_color_override("font_color", Color(1.0, 0.85, 0.35))
	_inspect_cone_content_vbox.add_child(cone_passive_title)
	
	var cone_desc_scroll := ScrollContainer.new()
	cone_desc_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cone_desc_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	cone_desc_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	
	_inspect_cone_desc_text = RichTextLabel.new()
	_inspect_cone_desc_text.bbcode_enabled = true
	_inspect_cone_desc_text.fit_content = true
	_inspect_cone_desc_text.scroll_active = false
	_inspect_cone_desc_text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_inspect_cone_desc_text.size_flags_vertical = Control.SIZE_EXPAND_FILL
	cone_desc_scroll.add_child(_inspect_cone_desc_text)
	_inspect_cone_content_vbox.add_child(cone_desc_scroll)
	
	_inspect_cone_card.add_child(_inspect_cone_content_vbox)
	
	_inspect_cone_empty_label = RichTextLabel.new()
	_inspect_cone_empty_label.bbcode_enabled = true
	_inspect_cone_empty_label.fit_content = true
	_inspect_cone_empty_label.scroll_active = false
	_inspect_cone_empty_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_inspect_cone_empty_label.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_inspect_cone_card.add_child(_inspect_cone_empty_label)
	
	_inspect_view_cone.add_child(_inspect_cone_card)
	tabs_content.add_child(_inspect_view_cone)
	
	inspect_vbox.add_child(tabs_content)
	
	# --- 4. ПОДВАЛ ОКНА (FOOTER) ---
	var footer_hbox := HBoxContainer.new()
	var footer_spacer := Control.new()
	footer_spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	footer_hbox.add_child(footer_spacer)
	
	btn_close_inspect.text = "✕ Закрыть"
	btn_close_inspect.custom_minimum_size = Vector2(160, 38)
	btn_close_inspect.add_theme_font_size_override("font_size", 14)
	var btn_sb := StyleBoxFlat.new()
	btn_sb.bg_color = Color(0.18, 0.22, 0.32, 0.85)
	btn_sb.border_color = Color(0.35, 0.45, 0.65, 0.75)
	btn_sb.set_border_width_all(1)
	btn_sb.set_corner_radius_all(8)
	btn_close_inspect.add_theme_stylebox_override("normal", btn_sb)
	var btn_sb_h := btn_sb.duplicate() as StyleBoxFlat
	btn_sb_h.bg_color = Color(0.25, 0.32, 0.48, 0.95)
	btn_sb_h.border_color = Color(0.50, 0.70, 1.0, 0.9)
	btn_close_inspect.add_theme_stylebox_override("hover", btn_sb_h)
	footer_hbox.add_child(btn_close_inspect)
	
	inspect_vbox.add_child(footer_hbox)
	
	_update_inspect_tab_styles()

func _create_inspect_card(title: String, title_color: Color) -> PanelContainer:
	var card := PanelContainer.new()
	card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	card.size_flags_vertical = Control.SIZE_EXPAND_FILL
	
	var card_sb := StyleBoxFlat.new()
	card_sb.bg_color = Color(0.07, 0.09, 0.14, 0.85)
	card_sb.border_color = Color(0.22, 0.30, 0.45, 0.7)
	card_sb.set_border_width_all(1)
	card_sb.set_corner_radius_all(10)
	card_sb.content_margin_left = 14
	card_sb.content_margin_right = 14
	card_sb.content_margin_top = 12
	card_sb.content_margin_bottom = 12
	card.add_theme_stylebox_override("panel", card_sb)
	
	var vbox := VBoxContainer.new()
	vbox.name = "VBox"
	vbox.add_theme_constant_override("separation", 8)
	vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
	
	var header_row := HBoxContainer.new()
	header_row.name = "HeaderRow"
	
	var title_lbl := Label.new()
	title_lbl.text = title
	title_lbl.add_theme_font_size_override("font_size", 14)
	title_lbl.add_theme_color_override("font_color", title_color)
	header_row.add_child(title_lbl)
	
	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header_row.add_child(spacer)
	
	vbox.add_child(header_row)
	vbox.add_child(HSeparator.new())
	
	card.add_child(vbox)
	return card

func _switch_inspect_tab(idx: int) -> void:
	_current_inspect_tab = idx
	if _inspect_view_info:
		_inspect_view_info.visible = (idx == 0)
	if _inspect_view_skills:
		_inspect_view_skills.visible = (idx == 1)
	if _inspect_view_cone:
		_inspect_view_cone.visible = (idx == 2)
	_update_inspect_tab_styles()

func _update_inspect_tab_styles() -> void:
	var tabs: Array[Button] = [_btn_inspect_tab_info, _btn_inspect_tab_skills, _btn_inspect_tab_cone]
	for i in range(tabs.size()):
		var b := tabs[i]
		if not b:
			continue
		var is_active := (i == _current_inspect_tab)
		var sb := StyleBoxFlat.new()
		sb.set_corner_radius_all(8)
		if is_active:
			sb.bg_color = Color(0.20, 0.32, 0.55, 0.98)
			sb.border_color = Color(0.50, 0.75, 1.0, 1.0)
			sb.set_border_width_all(2)
			b.add_theme_color_override("font_color", Color(1.0, 0.92, 0.45))
		else:
			sb.bg_color = Color(0.10, 0.12, 0.18, 0.8)
			sb.border_color = Color(0.24, 0.30, 0.42, 0.6)
			sb.set_border_width_all(1)
			b.add_theme_color_override("font_color", Color(0.65, 0.72, 0.85))
		b.add_theme_stylebox_override("normal", sb)
		
		var sb_h := sb.duplicate() as StyleBoxFlat
		if not is_active:
			sb_h.bg_color = Color(0.15, 0.19, 0.28, 0.9)
			sb_h.border_color = Color(0.35, 0.45, 0.65, 0.85)
		b.add_theme_stylebox_override("hover", sb_h)

func _open_inspect(unit: CombatUnit) -> void:
	LevelManager.on_action_pressed("inspect_open", self)
	
	# 1. Заполнение Header
	var elem_symbol: String = CombatConstants.ELEMENT_SYMBOLS.get(unit.element, "⚪")
	var elem_name: String = CombatConstants.ELEMENT_NAMES.get(unit.element, "Неизвестный")
	_inspect_elem_label.text = "%s %s" % [elem_symbol, elem_name.to_upper()]
	_style_element_pill(_inspect_elem_label, unit.element)
	
	inspect_title.text = unit.display_name
	
	var path_str: String = CharacterRegistry.get_path_name(unit.path)
	_inspect_path_label.text = "ПУТЬ: %s" % path_str.to_upper()
	_style_path_pill(_inspect_path_label)
	
	if unit is Memosprite:
		_inspect_tag_label.text = "ДУХ ПАМЯТИ"
		_style_tag_pill(_inspect_tag_label, Color(0.08, 0.25, 0.35, 0.9), Color(0.3, 0.75, 1.0, 0.85), Color(0.5, 0.9, 1.0))
	elif unit.is_ally:
		_inspect_tag_label.text = "СОЮЗНИК"
		_style_tag_pill(_inspect_tag_label, Color(0.10, 0.35, 0.20, 0.9), Color(0.25, 0.80, 0.45, 0.85), Color(0.40, 1.0, 0.60))
	else:
		var tag_name := "ПРОТИВНИК"
		var border_c := Color(0.85, 0.25, 0.30, 0.85)
		var bg_c := Color(0.35, 0.10, 0.14, 0.9)
		var txt_c := Color(1.0, 0.45, 0.50)
		if unit.is_elite:
			tag_name = "ЭЛИТНЫЙ ВРАГ"
			border_c = Color(0.75, 0.40, 0.95, 0.85)
			bg_c = Color(0.25, 0.10, 0.35, 0.9)
			txt_c = Color(0.85, 0.60, 1.0)
		elif unit.id == "void_boss":
			tag_name = "БОСС"
			border_c = Color(1.0, 0.70, 0.20, 0.9)
			bg_c = Color(0.40, 0.15, 0.08, 0.9)
			txt_c = Color(1.0, 0.80, 0.30)
		_inspect_tag_label.text = tag_name
		_style_tag_pill(_inspect_tag_label, bg_c, border_c, txt_c)

	# 2. Вкладка "Инфо"
	var raw_stats := BattleInfoProvider.get_stats_text(unit, battle_manager.allies)
	inspect_stats.text = _format_stats_bbcode(raw_stats)
	inspect_effects.text = BattleInfoProvider.get_statuses_text(unit, battle_manager.allies)
	
	# 3. Вкладка "Умения"
	var raw_skills := BattleInfoProvider.get_skills_text(unit)
	inspect_skills.text = _format_skills_bbcode(raw_skills)
	_populate_eidolons(unit)
	
	# 4. Вкладка "Световой конус"
	_populate_light_cone(unit)

	# Атмосферный сплеш-арт на заднем фоне панели инспекции
	var inspect_panel: PanelContainer = %InspectPanel
	if inspect_panel:
		inspect_panel.clip_contents = true
		var splash_bg: TextureRect = inspect_panel.get_node_or_null("InspectSplashBG") as TextureRect
		var splash_tex := CharacterRegistry.get_character_splash(unit.id)
		if splash_tex != null:
			if splash_bg == null:
				splash_bg = TextureRect.new()
				splash_bg.name = "InspectSplashBG"
				splash_bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
				splash_bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
				splash_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
				splash_bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
				inspect_panel.add_child(splash_bg)
				inspect_panel.move_child(splash_bg, 0)
			splash_bg.texture = splash_tex
			splash_bg.modulate = Color(0.35, 0.35, 0.40, 0.22)
			splash_bg.visible = true
		elif splash_bg != null:
			splash_bg.visible = false
	
	# По умолчанию всегда открываем 1-ю вкладку ("Инфо")
	_switch_inspect_tab(0)
	
	inspect_overlay.z_index = 100
	inspect_overlay.show()
	inspect_overlay.move_to_front()

func _populate_eidolons(unit: CombatUnit) -> void:
	for child in _inspect_eidolons_list_vbox.get_children():
		_inspect_eidolons_list_vbox.remove_child(child)
		child.queue_free()
		
	var main_menu_script = load("res://scenes/main_menu/main_menu.gd")
	var e_dict: Dictionary = {}
	if main_menu_script and "EIDOLON_DESCRIPTIONS" in main_menu_script:
		e_dict = main_menu_script.EIDOLON_DESCRIPTIONS.get(unit.id, {})
		
	if not unit.is_ally or e_dict.is_empty():
		_inspect_eidolon_rank_label.text = "—"
		var empty_card := PanelContainer.new()
		var empty_sb := StyleBoxFlat.new()
		empty_sb.bg_color = Color(0.08, 0.10, 0.14, 0.6)
		empty_sb.border_color = Color(0.20, 0.25, 0.35, 0.5)
		empty_sb.set_border_width_all(1)
		empty_sb.set_corner_radius_all(8)
		empty_card.add_theme_stylebox_override("panel", empty_sb)
		
		var empty_lbl := RichTextLabel.new()
		empty_lbl.bbcode_enabled = true
		empty_lbl.fit_content = true
		empty_lbl.scroll_active = false
		empty_lbl.text = "[center][color=#64748b]\n✦ Для данного персонажа или существа\nэйдолоны не предусмотрены.\n[/color][/center]"
		empty_card.add_child(empty_lbl)
		_inspect_eidolons_list_vbox.add_child(empty_card)
		return
		
	_inspect_eidolon_rank_label.text = "Текущий ранг: E%d" % unit.eidolon
	
	for i in range(1, 7):
		var e_key := "E%d" % i
		var e_desc: String = String(e_dict.get(e_key, "Описание эффекта отсутствует."))
		var is_unlocked := (unit.eidolon >= i)
		
		var item_card := PanelContainer.new()
		var item_sb := StyleBoxFlat.new()
		item_sb.set_corner_radius_all(8)
		item_sb.content_margin_left = 12
		item_sb.content_margin_right = 12
		item_sb.content_margin_top = 8
		item_sb.content_margin_bottom = 8
		
		if is_unlocked:
			item_sb.bg_color = Color(0.18, 0.14, 0.07, 0.9)
			item_sb.border_color = Color(0.90, 0.72, 0.22, 0.95)
			item_sb.set_border_width_all(2)
		else:
			item_sb.bg_color = Color(0.08, 0.09, 0.13, 0.6)
			item_sb.border_color = Color(0.20, 0.24, 0.33, 0.5)
			item_sb.set_border_width_all(1)
		item_card.add_theme_stylebox_override("panel", item_sb)
		
		var vbox := VBoxContainer.new()
		vbox.add_theme_constant_override("separation", 4)
		
		var top_row := HBoxContainer.new()
		var title_lbl := Label.new()
		title_lbl.text = "🌟 Эйдолон %d" % i if is_unlocked else "🔒 Эйдолон %d" % i
		title_lbl.add_theme_font_size_override("font_size", 14)
		title_lbl.add_theme_color_override("font_color", Color(1.0, 0.88, 0.35) if is_unlocked else Color(0.45, 0.52, 0.65))
		top_row.add_child(title_lbl)
		
		var spacer := Control.new()
		spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		top_row.add_child(spacer)
		
		var status_badge := Label.new()
		status_badge.text = "[АКТИВЕН]" if is_unlocked else "[НЕ ОТКРЫТ]"
		status_badge.add_theme_font_size_override("font_size", 12)
		status_badge.add_theme_color_override("font_color", Color(0.35, 0.95, 0.55) if is_unlocked else Color(0.40, 0.45, 0.55))
		top_row.add_child(status_badge)
		
		vbox.add_child(top_row)
		
		var desc_lbl := RichTextLabel.new()
		desc_lbl.bbcode_enabled = true
		desc_lbl.fit_content = true
		desc_lbl.scroll_active = false
		desc_lbl.add_theme_font_size_override("normal_font_size", 13)
		if is_unlocked:
			desc_lbl.text = "[color=#f1f5f9]%s[/color]" % e_desc
		else:
			desc_lbl.text = "[color=#64748b]%s[/color]" % e_desc
		vbox.add_child(desc_lbl)
		
		item_card.add_child(vbox)
		_inspect_eidolons_list_vbox.add_child(item_card)

func _populate_light_cone(unit: CombatUnit) -> void:
	var lc_id: String = String(unit.get_meta("light_cone_id", ""))
	var cone: Dictionary = LightConeRegistry.get_cone(lc_id) if not lc_id.is_empty() else {}
	
	if cone.is_empty():
		_inspect_cone_content_vbox.hide()
		_inspect_cone_empty_label.show()
		
		var card_sb := StyleBoxFlat.new()
		card_sb.bg_color = Color(0.07, 0.09, 0.14, 0.95)
		card_sb.border_color = Color(0.22, 0.28, 0.40, 0.6)
		card_sb.set_border_width_all(2)
		card_sb.set_corner_radius_all(14)
		card_sb.shadow_color = Color(0, 0, 0, 0.5)
		card_sb.shadow_size = 14
		card_sb.content_margin_left = 30
		card_sb.content_margin_right = 30
		card_sb.content_margin_top = 40
		card_sb.content_margin_bottom = 40
		_inspect_cone_card.add_theme_stylebox_override("panel", card_sb)
		
		if unit.is_ally:
			_inspect_cone_empty_label.text = "[center][font_size=32]🛡[/font_size]\n\n[font_size=18][b]Световой конус не экипирован[/b][/font_size]\n\n[color=#94a3b8]У персонажа %s в данный момент отсутствует экипированный световой конус.\nВы можете экипировать его перед началом боя в меню настройки отряда.[/color][/center]" % unit.display_name
		else:
			_inspect_cone_empty_label.text = "[center][font_size=32]⚔[/font_size]\n\n[font_size=18][b]Световой конус отсутствует[/b][/font_size]\n\n[color=#94a3b8]Противники не используют световые конусы.\nБоевая мощь и умения противника определяются его рангом.[/color][/center]"
		return
		
	_inspect_cone_empty_label.hide()
	_inspect_cone_content_vbox.show()
	
	var rarity: int = int(cone.get("rarity", 3))
	var c_name: String = String(cone.get("name", "Световой конус"))
	var c_path: int = int(cone.get("path", CombatConstants.Path.HUNT))
	var c_desc: String = String(cone.get("desc", ""))
	
	var stars_txt := ""
	for _s in range(rarity):
		stars_txt += "★"
	_inspect_cone_stars_label.text = stars_txt
	
	var card_sb := StyleBoxFlat.new()
	card_sb.set_corner_radius_all(14)
	card_sb.set_border_width_all(2)
	card_sb.shadow_color = Color(0, 0, 0, 0.5)
	card_sb.shadow_size = 16
	card_sb.content_margin_left = 22
	card_sb.content_margin_right = 22
	card_sb.content_margin_top = 20
	card_sb.content_margin_bottom = 20
	
	var tier_txt := ""
	var star_color: Color
	var border_color: Color
	var bg_color: Color
	
	match rarity:
		5:
			tier_txt = "5★ Легендарный Световой конус"
			star_color = Color(1.0, 0.85, 0.25)
			border_color = Color(0.95, 0.75, 0.25, 0.95)
			bg_color = Color(0.13, 0.10, 0.06, 0.97)
		4:
			tier_txt = "4★ Эпический Световой конус"
			star_color = Color(0.85, 0.55, 1.0)
			border_color = Color(0.75, 0.45, 0.95, 0.95)
			bg_color = Color(0.11, 0.08, 0.16, 0.97)
		_:
			tier_txt = "3★ Редкий Световой конус"
			star_color = Color(0.40, 0.75, 1.0)
			border_color = Color(0.35, 0.60, 0.95, 0.95)
			bg_color = Color(0.07, 0.10, 0.16, 0.97)
			
	card_sb.bg_color = bg_color
	card_sb.border_color = border_color
	_inspect_cone_card.add_theme_stylebox_override("panel", card_sb)
	
	_inspect_cone_stars_label.add_theme_color_override("font_color", star_color)
	_inspect_cone_tier_label.text = tier_txt
	_inspect_cone_tier_label.add_theme_color_override("font_color", star_color)
	
	_inspect_cone_name_label.text = c_name
	_inspect_cone_name_label.add_theme_color_override("font_color", Color(0.98, 0.98, 1.0))
	
	var path_name := CharacterRegistry.get_path_name(c_path)
	_inspect_cone_path_label.text = "Путь: %s" % path_name
	_style_path_pill(_inspect_cone_path_label)
	
	_inspect_cone_carrier_label.text = "Носитель: %s" % unit.display_name
	_inspect_cone_carrier_label.add_theme_color_override("font_color", Color(0.75, 0.82, 0.95))
	
	var desc_formatted := "[color=#f8fafc][font_size=15]%s[/font_size][/color]" % c_desc
	
	var extra_meta_info: PackedStringArray = []
	if unit.has_meta("lc_atk_pct_bonus"):
		extra_meta_info.append("• Дополнительный бонус СА конуса: +%.0f%%" % (float(unit.get_meta("lc_atk_pct_bonus", 0.0)) * 100.0))
	if unit.has_meta("touch_debt_stacks"):
		extra_meta_info.append("• Стаки «Долга» (Коснись - и верни её в мир): %d" % int(unit.get_meta("touch_debt_stacks", 0)))
	if unit.has_meta("katarina_lc_recorded_dmg"):
		extra_meta_info.append("• Записанный полученный урон: %d ед." % int(unit.get_meta("katarina_lc_recorded_dmg", 0)))
	if unit.has_meta("crimson_tears_atk_stacks"):
		extra_meta_info.append("• Накопленный бонус СА: +%d%%" % int(unit.get_meta("crimson_tears_atk_stacks", 0) * 3))
	
	if not extra_meta_info.is_empty():
		desc_formatted += "\n\n[color=#fbbf24][b]Текущие параметры в бою:[/b][/color]\n" + "\n".join(extra_meta_info)
		
	_inspect_cone_desc_text.text = desc_formatted

func _style_element_pill(lbl: Label, elem: CombatConstants.Element) -> void:
	var color: Color
	match elem:
		CombatConstants.Element.ICE: color = Color(0.35, 0.65, 1.0)
		CombatConstants.Element.FIRE: color = Color(1.0, 0.40, 0.30)
		CombatConstants.Element.PHYSICAL: color = Color(0.85, 0.88, 0.92)
		CombatConstants.Element.WIND: color = Color(0.35, 0.90, 0.60)
		CombatConstants.Element.LIGHTNING: color = Color(0.80, 0.45, 1.0)
		CombatConstants.Element.QUANTUM: color = Color(0.30, 0.40, 0.95)
		CombatConstants.Element.IMAGINARY: color = Color(1.0, 0.85, 0.30)
		_: color = Color(0.7, 0.7, 0.7)
		
	var parent_panel = lbl.get_parent()
	if parent_panel is PanelContainer:
		var sb := StyleBoxFlat.new()
		sb.bg_color = Color(color.r * 0.22, color.g * 0.22, color.b * 0.22, 0.9)
		sb.border_color = color
		sb.set_border_width_all(1)
		sb.set_corner_radius_all(6)
		sb.content_margin_left = 10
		sb.content_margin_right = 10
		sb.content_margin_top = 4
		sb.content_margin_bottom = 4
		parent_panel.add_theme_stylebox_override("panel", sb)
	lbl.add_theme_color_override("font_color", color)

func _style_path_pill(lbl: Label) -> void:
	var parent_panel = lbl.get_parent()
	if parent_panel is PanelContainer:
		var sb := StyleBoxFlat.new()
		sb.bg_color = Color(0.12, 0.16, 0.24, 0.9)
		sb.border_color = Color(0.30, 0.42, 0.62, 0.7)
		sb.set_border_width_all(1)
		sb.set_corner_radius_all(6)
		sb.content_margin_left = 10
		sb.content_margin_right = 10
		sb.content_margin_top = 4
		sb.content_margin_bottom = 4
		parent_panel.add_theme_stylebox_override("panel", sb)
	lbl.add_theme_color_override("font_color", Color(0.75, 0.85, 1.0))

func _style_tag_pill(lbl: Label, bg: Color, border: Color, txt: Color) -> void:
	var parent_panel = lbl.get_parent()
	if parent_panel is PanelContainer:
		var sb := StyleBoxFlat.new()
		sb.bg_color = bg
		sb.border_color = border
		sb.set_border_width_all(1)
		sb.set_corner_radius_all(6)
		sb.content_margin_left = 10
		sb.content_margin_right = 10
		sb.content_margin_top = 4
		sb.content_margin_bottom = 4
		parent_panel.add_theme_stylebox_override("panel", sb)
	lbl.add_theme_color_override("font_color", txt)

func _format_skills_bbcode(raw: String) -> String:
	if raw.is_empty():
		return "[color=#64748b]Нет данных о способностях.[/color]"
	var formatted := raw
	formatted = formatted.replace("⚔ Базовая:", "[b][color=#60a5fa]⚔ Базовая атака:[/color][/b]")
	formatted = formatted.replace("🔷 Навык Q", "\n\n[b][color=#38bdf8]🔷 Навык Q[/color][/b]")
	formatted = formatted.replace("🔹 Навык E", "\n\n[b][color=#818cf8]🔹 Навык E[/color][/b]")
	formatted = formatted.replace("✨ Сверхспособность", "\n\n[b][color=#f59e0b]✨ Сверхспособность[/color][/b]")
	formatted = formatted.replace("✨ Аря", "\n\n[b][color=#f59e0b]✨ Аря (Сверхспособность)[/color][/b]")
	formatted = formatted.replace("💡 Талант:", "\n\n[b][color=#34d399]💡 Талант:[/color][/b]")
	formatted = formatted.replace("⚡ Техника:", "\n\n[b][color=#fbbf24]⚡ Техника:[/color][/b]")
	formatted = formatted.replace("⚡ Е1:", "\n\n[b][color=#fbbf24]⚡ Эйдолон 1:[/color][/b]")
	formatted = formatted.replace("⚡ Е", "\n\n[b][color=#fbbf24]⚡ Эйдолон [/color][/b]")
	formatted = formatted.replace("⚔ [НАВЫК]", "\n\n[b][color=#38bdf8]⚔ [НАВЫК][/color][/b]")
	formatted = formatted.replace("🔷 [НАВЫК]", "\n\n[b][color=#38bdf8]🔷 [НАВЫК][/color][/b]")
	formatted = formatted.replace("✨ [НАВЫК]", "\n\n[b][color=#38bdf8]✨ [НАВЫК][/color][/b]")
	formatted = formatted.replace("💡 [ТАЛАНТ]", "\n\n[b][color=#34d399]💡 [ТАЛАНТ][/color][/b]")
	return formatted.strip_edges()

func _format_stats_bbcode(raw: String) -> String:
	if raw.is_empty():
		return "[color=#64748b]Нет данных о характеристиках.[/color]"
	var lines := raw.split("\n")
	var result: PackedStringArray = []
	for l in lines:
		var line := l.strip_edges()
		if line.begins_with("ХП:"):
			result.append("[b][color=#4ade80]ХП:[/color][/b] " + line.substr(3).strip_edges())
		elif line.begins_with("СА:"):
			result.append("[b][color=#f87171]СА:[/color][/b] " + line.substr(3).strip_edges())
		elif line.begins_with("ЗАЩ:"):
			result.append("[b][color=#60a5fa]ЗАЩ:[/color][/b] " + line.substr(4).strip_edges())
		elif line.begins_with("СКР:"):
			result.append("[b][color=#38bdf8]СКР:[/color][/b] " + line.substr(4).strip_edges())
		elif line.begins_with("Крит:"):
			result.append("[b][color=#fbbf24]Крит:[/color][/b] " + line.substr(5).strip_edges())
		elif line.begins_with("ШПЭ:"):
			result.append("[b][color=#c084fc]ШПЭ:[/color][/b] " + line.substr(4).strip_edges())
		elif line.begins_with("ЭП:"):
			result.append("[b][color=#e879f9]ЭП:[/color][/b] " + line.substr(3).strip_edges())
		elif line.begins_with("ЭН:"):
			result.append("[b][color=#facc15]ЭН:[/color][/b] " + line.substr(3).strip_edges())
		elif line.begins_with("Заряд"):
			var colon_idx := line.find(":")
			var val_part := line.substr(colon_idx + 1).strip_edges() if colon_idx != -1 else line.substr(5).strip_edges()
			result.append("[b][color=#38bdf8]Заряд:[/color][/b] " + val_part)
		elif line.begins_with("Стойкость:"):
			result.append("[b][color=#94a3b8]Стойкость:[/color][/b] " + line.substr(10).strip_edges())
		elif line.begins_with("Уязвимости:"):
			result.append("[b][color=#f43f5e]Уязвимости:[/color][/b] " + line.substr(11).strip_edges())
		else:
			result.append(line)
	return "\n".join(result)
	
func _close_inspect() -> void:
	LevelManager.on_action_pressed("inspect_close", self)
	inspect_overlay.hide()

func _on_inspect_overlay_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		var panel: PanelContainer = %InspectPanel
		if not panel.get_global_rect().has_point(event.global_position):
			_close_inspect()

func _refresh_skills_panel(unit: CombatUnit) -> void:
	skills_text.text = BattleInfoProvider.get_skills_text(unit)
	skills_panel.visible = _skills_help_open

func _on_skills_help_pressed() -> void:
	_skills_help_open = not _skills_help_open
	_graphs_open = false
	_factions_open = false
	_admin_open = false
	if graphs_panel: graphs_panel.hide()
	if factions_panel: factions_panel.hide()
	if admin_panel: admin_panel.hide()
	
	var unit := battle_manager.current_unit
	if unit and unit.is_ally:
		_refresh_skills_panel(unit)
	else:
		skills_panel.visible = _skills_help_open
		if _skills_help_open:
			skills_text.text = "Выберите ход союзника, чтобы увидеть его способности."

# === ПОЛНОСТЬЮ ЗАМЕНИТЕ ЭТОТ МЕТОД В SCENES/BATTLE/BATTLE.GD ===
# === ПОЛНОСТЬЮ ЗАМЕНИТЕ ЭТОТ МЕТОД В SCENES/BATTLE/BATTLE.GD ===
func _set_target_buttons_visible(show_enemies: bool, show_allies: bool) -> void:
	if battle_manager != null and battle_manager.battle_mode.begins_with("pure_fiction_"):
		_reconcile_enemy_panels()
	_targeting_allies = (show_allies and not show_enemies)
	var active_char: CombatUnit = battle_manager.current_unit
	
	for unit in _unit_panels:
		var panel: PanelContainer = _unit_panels[unit]
		var vbox: VBoxContainer = panel.get_child(0)
		var btn: Button = vbox.get_node("TargetButton")
		
		if unit.is_ally:
			var can_target_ally: bool = show_allies and unit.is_alive()
			if can_target_ally and _target_mode.begins_with("self_") and unit != active_char:
				can_target_ally = false
			if can_target_ally and _target_mode == "ult" and active_char != null and (active_char.id in ["isaac_admin", "lenskaya_sky_guardian"]) and unit != active_char:
				can_target_ally = false
			if can_target_ally and active_char != null and active_char.id == "marina_sky_guardian" and _target_mode == "skill":
				if unit is Memosprite or bool(unit.get_meta("is_memosprite", false)):
					can_target_ally = false
			if can_target_ally and active_char != null and active_char.id == "dotseva_sky_guardian" and _target_mode == "skill":
				if not DotsevaSkyGuardianAbilities.is_sky_guardian(unit):
					can_target_ally = false
			btn.visible = can_target_ally
			if can_target_ally:
				btn.disabled = false
				if _target_mode == "team_heal_q":
					btn.text = "💚 Исцелить отряд"
					btn.add_theme_color_override("font_color", Color(0.40, 0.95, 0.72))
				elif _target_mode == "team_support_e":
					btn.text = "✨ Поддержать отряд"
					btn.add_theme_color_override("font_color", Color(0.45, 0.90, 1.0))
				else:
					btn.text = "🎯 Выбрать целью"
					btn.add_theme_color_override("font_color", Color(1.0, 0.85, 0.3))
		else:
			var can_target_enemy: bool = show_enemies and unit.is_alive()
			
			# Ограничение выбора целей в Вечной Изоляции Раймса
			if can_target_enemy and active_char and active_char.is_ally:
				# ИСПРАВЛЕНО: Если это дуэль 1 на 1, то все союзники в Изоляции, и они МОГУТ целиться в босса!
				if not battle_manager.is_rimes_duel_active():
					if active_char.id == "rimes":
						# Если Раймс в Изоляции, он может целиться ТОЛЬКО в своего партнера
						if active_char.has_meta("rimes_isolation_target"):
							var isolated_target = active_char.get_meta("rimes_isolation_target")
							if unit != isolated_target:
								can_target_enemy = false
					else:
						# Другие союзники НЕ могут вручную целиться в изолированного врага (если врагов несколько)
						if unit.has_meta("rimes_isolation_source"):
							can_target_enemy = false

			var kat_murmur_unit: CombatUnit = null
			var kat_ref := battle_manager.get_katarina_unit()
			if kat_ref != null and bool(kat_ref.get_meta("katarina_blood_murmur", false)):
				kat_murmur_unit = kat_ref
			elif active_char != null and active_char.id == "katarina" and bool(active_char.get_meta("katarina_blood_murmur", false)):
				kat_murmur_unit = active_char

			var dyad_interactive_target: CombatUnit = null
			var dyad_ref: CombatUnit = battle_manager.get_dyad_unit() if battle_manager.has_method("get_dyad_unit") else null
			if dyad_ref != null and bool(dyad_ref.get_meta("dyad_in_interactive_ult", false)):
				dyad_interactive_target = dyad_ref.get_meta("dyad_ult_target", null)
			elif active_char != null and active_char.id == "dyad" and bool(active_char.get_meta("dyad_in_interactive_ult", false)):
				dyad_interactive_target = active_char.get_meta("dyad_ult_target", null)

			if can_target_enemy and dyad_interactive_target != null:
				if not dyad_interactive_target.is_alive():
					var living := battle_manager.get_living_enemies()
					if not living.is_empty():
						dyad_interactive_target = living[0]
						if dyad_ref: dyad_ref.set_meta("dyad_ult_target", dyad_interactive_target)
						if active_char: active_char.set_meta("dyad_ult_target", dyad_interactive_target)
				if unit != dyad_interactive_target:
					can_target_enemy = false

			if can_target_enemy and kat_murmur_unit != null:
				var locked_target: CombatUnit = kat_murmur_unit.get_meta("katarina_blood_murmur_target", null)
				if locked_target != null:
					if not locked_target.is_alive():
						var living := battle_manager.get_living_enemies()
						if not living.is_empty():
							locked_target = living[0]
							kat_murmur_unit.set_meta("katarina_blood_murmur_target", locked_target)
					if unit != locked_target:
						can_target_enemy = false
					else:
						var step: int = int(kat_murmur_unit.get_meta("katarina_blood_murmur_step", 0))
						if step == 1:
							btn.text = "🎯 Секущий удар (2/2)"
						elif step >= 2:
							btn.text = "🎯 Рвущий удар (Финал)"
			elif kat_murmur_unit == null:
				btn.text = "🎯 Выбрать целью"
							
			btn.visible = can_target_enemy
			if can_target_enemy:
				btn.disabled = false
				btn.add_theme_color_override("font_color", Color(1.0, 0.85, 0.3))

	if show_enemies or show_allies:
		var valid_targets: Array[CombatUnit] = []
		for u in _unit_panels:
			var p: PanelContainer = _unit_panels[u]
			var vbox_node: VBoxContainer = p.get_child(0)
			var b: Button = vbox_node.get_node_or_null("TargetButton")
			if b and b.visible and u.is_alive():
				valid_targets.append(u)
		if show_enemies:
			var dyad_u_check: CombatUnit = battle_manager.get_dyad_unit() if battle_manager.has_method("get_dyad_unit") else null
			var dyad_locked: CombatUnit = null
			if dyad_u_check != null and bool(dyad_u_check.get_meta("dyad_in_interactive_ult", false)):
				dyad_locked = dyad_u_check.get_meta("dyad_ult_target", null)
			elif active_char != null and active_char.id == "dyad" and bool(active_char.get_meta("dyad_in_interactive_ult", false)):
				dyad_locked = active_char.get_meta("dyad_ult_target", null)

			if dyad_locked != null and dyad_locked.is_alive():
				_selected_target_unit = dyad_locked
			elif not valid_targets.has(_selected_target_unit):
				_selected_target_unit = _pick_highest_priority_target(valid_targets)
		else:
			if not valid_targets.has(_selected_target_unit):
				if not valid_targets.is_empty():
					_selected_target_unit = valid_targets[0]
				else:
					_selected_target_unit = null
	else:
		_selected_target_unit = null

	_update_targeting_visuals()
	_update_all_card_modulates(true)

func _get_enemy_priority(unit: CombatUnit) -> int:
	if unit == null or not is_instance_valid(unit) or unit.is_ally or not unit.is_alive():
		return 0
	return _get_enemy_priority_rank(unit)

func _pick_highest_priority_target(targets: Array[CombatUnit]) -> CombatUnit:
	if targets.is_empty():
		return null
	var best_target: CombatUnit = targets[0]
	var best_priority: int = _get_enemy_priority(best_target)
	var best_hp_ratio: float = 1.0
	if best_target.stats != null and best_target.stats.max_hp > 0.0:
		best_hp_ratio = best_target.stats.hp / best_target.stats.max_hp
	
	for i in range(1, targets.size()):
		var cand: CombatUnit = targets[i]
		var cand_priority: int = _get_enemy_priority(cand)
		var cand_hp_ratio: float = 1.0
		if cand.stats != null and cand.stats.max_hp > 0.0:
			cand_hp_ratio = cand.stats.hp / cand.stats.max_hp
		
		if cand_priority > best_priority:
			best_target = cand
			best_priority = cand_priority
			best_hp_ratio = cand_hp_ratio
		elif cand_priority == best_priority:
			# При равной важности выбираем противника с наименьшим % здоровья
			if cand_hp_ratio < best_hp_ratio:
				best_target = cand
				best_priority = cand_priority
				best_hp_ratio = cand_hp_ratio
	
	return best_target
					
func _create_cycle_divider(next_cycle_num: int, remaining_av: float) -> Control:
	var divider := Panel.new()
	divider.name = "CycleDivider_%d" % next_cycle_num
	var div_w: float = 84.0
	var div_h: float = 36.0
	divider.custom_minimum_size = Vector2(div_w, div_h)
	divider.size = Vector2(div_w, div_h)
	divider.clip_contents = true

	var is_mh: bool = (battle_manager != null and battle_manager.battle_mode.begins_with("memory_hall_"))
	var turb_charges: int = battle_manager.memory_hall_turbulence_charges if is_mh else 0

	if is_mh:
		divider.tooltip_text = "Действие «Турбулентность зала» (через %d ИД): Накоплено зарядов: %d. В начале цикла нанесёт %d ударов Отскоком (по 1%% от макс. ХП всех врагов)!" % [int(remaining_av), turb_charges, turb_charges]
	else:
		divider.tooltip_text = "Конец текущего цикла / Начало цикла %d (через %d ИД)" % [next_cycle_num, int(remaining_av)]

	var sb := StyleBoxFlat.new()
	if is_mh:
		sb.bg_color = Color(0.15, 0.08, 0.22, 0.95)
		sb.border_color = Color(0.85, 0.50, 1.0, 0.95)
	else:
		sb.bg_color = Color(0.08, 0.11, 0.18, 0.95)
		sb.border_color = Color(0.95, 0.78, 0.25, 0.9)
	sb.set_border_width_all(1)
	sb.set_corner_radius_all(5)
	divider.add_theme_stylebox_override("panel", sb)

	var vbox := VBoxContainer.new()
	vbox.name = "CycleVBox"
	vbox.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	vbox.add_theme_constant_override("separation", 0)
	vbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	divider.add_child(vbox)

	var lbl_cycle := Label.new()
	lbl_cycle.name = "CycleLabel"
	if is_mh:
		lbl_cycle.text = "🌀 Турб. [%d]" % turb_charges
		lbl_cycle.add_theme_color_override("font_color", Color(0.9, 0.7, 1.0))
	else:
		lbl_cycle.text = "Цикл %d" % next_cycle_num
		lbl_cycle.add_theme_color_override("font_color", Color(1.0, 0.85, 0.35))
	lbl_cycle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl_cycle.add_theme_font_size_override("font_size", 10)
	lbl_cycle.add_theme_constant_override("outline_size", 2)
	lbl_cycle.add_theme_color_override("font_outline_color", Color(0.0, 0.0, 0.0, 0.9))
	vbox.add_child(lbl_cycle)

	var lbl_av := Label.new()
	lbl_av.name = "CycleAV"
	lbl_av.text = str(int(remaining_av))
	lbl_av.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl_av.add_theme_font_size_override("font_size", 11)
	lbl_av.add_theme_color_override("font_color", Color(1.0, 1.0, 1.0))
	lbl_av.add_theme_constant_override("outline_size", 2)
	lbl_av.add_theme_color_override("font_outline_color", Color(0.0, 0.0, 0.0, 0.95))
	vbox.add_child(lbl_av)

	return divider

func _create_surge_divider(remaining_av: float) -> Control:
	var divider := Panel.new()
	divider.name = "SurgeDivider"
	var div_w: float = 84.0
	var div_h: float = 36.0
	divider.custom_minimum_size = Vector2(div_w, div_h)
	divider.size = Vector2(div_w, div_h)
	divider.clip_contents = true
	divider.tooltip_text = "Окончание Всплеска боевого духа (через %d ИД)" % int(ceil(remaining_av))

	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.28, 0.08, 0.02, 0.95)
	sb.border_color = Color(1.0, 0.45, 0.15, 0.95)
	sb.set_border_width_all(1)
	sb.set_corner_radius_all(5)
	divider.add_theme_stylebox_override("panel", sb)

	var vbox := VBoxContainer.new()
	vbox.name = "SurgeVBox"
	vbox.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	vbox.add_theme_constant_override("separation", 0)
	vbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	divider.add_child(vbox)

	var lbl_fire := Label.new()
	lbl_fire.name = "SurgeLabel"
	lbl_fire.text = "🔥 Всплеск"
	lbl_fire.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl_fire.add_theme_font_size_override("font_size", 10)
	lbl_fire.add_theme_color_override("font_color", Color(1.0, 0.70, 0.20))
	lbl_fire.add_theme_constant_override("outline_size", 2)
	lbl_fire.add_theme_color_override("font_outline_color", Color(0.0, 0.0, 0.0, 0.9))
	vbox.add_child(lbl_fire)

	var lbl_av := Label.new()
	lbl_av.name = "SurgeAV"
	lbl_av.text = str(int(ceil(remaining_av)))
	lbl_av.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl_av.add_theme_font_size_override("font_size", 11)
	lbl_av.add_theme_color_override("font_color", Color(1.0, 0.95, 0.40))
	lbl_av.add_theme_constant_override("outline_size", 2)
	lbl_av.add_theme_color_override("font_outline_color", Color(0.0, 0.0, 0.0, 0.95))
	vbox.add_child(lbl_av)

	return divider

func _create_action_bar_icon(unit: CombatUnit, rem_av: float, is_active_future: bool, is_active_turn: bool = false) -> Panel:
	var icon := Panel.new()
	var card_w: float = 90.0 if is_active_turn else 84.0
	var card_h: float = 66.0 if is_active_turn else 54.0
	icon.custom_minimum_size = Vector2(card_w, card_h)
	icon.size = Vector2(card_w, card_h)
	icon.clip_contents = true
	icon.tooltip_text = unit.display_name

	var splash_tex: Texture2D = (load("res://assets/characters/matvey_admin_portrait.jpg") as Texture2D) if unit.id == "matvey_admin" else CharacterRegistry.get_character_splash(unit.id)
	var elem_col: Color = CombatConstants.get_element_color(unit.element)
	var icon_sb := StyleBoxFlat.new()
	icon_sb.set_corner_radius_all(6)

	if is_active_turn:
		icon_sb.set_border_width_all(2)
		icon_sb.border_color = Color(0.40, 0.95, 1.0, 1.0) if unit.is_ally else Color(1.0, 0.60, 0.25, 1.0)
	elif is_active_future:
		icon_sb.set_border_width_all(2)
		icon_sb.border_color = Color(0.35, 0.92, 1.0, 1.0) if unit.is_ally else Color(1.0, 0.50, 0.30, 1.0)
	else:
		icon_sb.set_border_width_all(1)
		icon_sb.border_color = Color(elem_col.r, elem_col.g, elem_col.b, 0.7)

	if splash_tex != null:
		icon_sb.bg_color = Color(0.04, 0.06, 0.10, 0.95)
		icon.add_theme_stylebox_override("panel", icon_sb)

		# Приближенный сплеш-арт (фокус на лицо и верхнюю часть торса)
		var splash_rect := TextureRect.new()
		splash_rect.texture = splash_tex
		splash_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		splash_rect.stretch_mode = TextureRect.STRETCH_SCALE
		splash_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
		splash_rect.modulate = Color(1.0, 1.0, 1.0, 1.0) if (is_active_turn or is_active_future) else Color(0.92, 0.92, 0.94, 1.0)

		var tex_w: float = float(splash_tex.get_width())
		var tex_h: float = float(splash_tex.get_height())
		if tex_w <= 0.0:
			tex_w = 1.0
		if tex_h <= 0.0:
			tex_h = 1.0

		var is_summon_icon: bool = unit.id in ["sanguinia_prep", "sanguinia_settlement"]
		var is_kiki_icon: bool = unit.id in ["kiki_memosprite", "kiki"] or (unit is Memosprite and (unit as Memosprite).definition != null and (unit as Memosprite).definition.id == "kiki") or bool(unit.get_meta("is_kiki", false))
		var is_kaori_icon: bool = unit.id == "kaori_sky_guardian"
		var is_milena_icon: bool = unit.id == "dyad" or bool(unit.get_meta("is_milena_sky_guardian", false))
		var is_katarina_icon: bool = unit.id in ["katarina_sky_guardian", "katarina_sky_guardian_memosprite"] or (unit is Memosprite and (unit as Memosprite).definition != null and (unit as Memosprite).definition.id in ["katarina_sky_guardian", "katarina_sky_guardian_memosprite"]) or bool(unit.get_meta("is_katarina_sky_guardian", false))
		var is_matvey_icon: bool = unit.id in ["matvey_sky_guardian", "matvey_sg"]
		var is_matvey_admin_icon: bool = unit.id == "matvey_admin"
		var is_hiki_icon: bool = unit.id == "hiki_memosprite"
		var is_matvey_rimes_icon: bool = unit.id in ["rimes_memosprite", "rimes"] and (unit is Memosprite)
		var is_matvey_hikari_icon: bool = unit.id in ["hikari_memosprite", "hikari"] and (unit is Memosprite)
		var is_sara_harbinger_icon: bool = unit.id == "sara_harbinger"
		var is_marina_sg_carefree_icon: bool = unit.id in ["marina_sky_guardian", "marina_sg"] and SkinRegistry.get_equipped_skin_id("marina_sky_guardian") == "marina_sg_carefree"

		var base_scale: float = maxf(card_w / tex_w, card_h / tex_h)
		var zoom: float = 3.4
		var focus_x: float = 0.43
		var focus_y: float = 0.24
		var target_center_x: float = card_w * 0.28
		var target_center_y: float = card_h * 0.28

		if is_summon_icon or is_matvey_admin_icon or is_hiki_icon:
			zoom = 1.05
			focus_x = 0.5
			focus_y = 0.5
			target_center_x = card_w * 0.5
			target_center_y = card_h * 0.5
		elif is_marina_sg_carefree_icon:
			zoom = 4.35
			focus_x = 0.51 # левее
			focus_y = 0.16 # выше
			target_center_x = card_w * 0.50
			target_center_y = card_h * 0.50
		elif is_kiki_icon:
			zoom = 3.1
			focus_x = 0.75
			focus_y = 0.58
			target_center_x = card_w * 0.45
			target_center_y = card_h * 0.50
		elif is_kaori_icon:
			zoom = 3.4
			focus_x = 0.47
			focus_y = 0.32
			target_center_x = card_w * 0.38
			target_center_y = card_h * 0.38
		elif is_milena_icon:
			zoom = 3.6
			focus_x = 0.44 # кадр правее и немного ниже
			focus_y = 0.44
			target_center_x = card_w * 0.50
			target_center_y = card_h * 0.50
		elif is_katarina_icon:
			zoom = 3.6
			focus_x = 0.64 # кадр левее и выше
			focus_y = 0.22
			target_center_x = card_w * 0.50
			target_center_y = card_h * 0.50
		elif is_matvey_icon:
			if SkinRegistry.get_equipped_skin_id("matvey_sky_guardian") == "matvey_glamour_guardian":
				zoom = 3.5
				focus_x = 0.485 # Матвей чуть правее, строго по центру
				focus_y = 0.175
			else:
				zoom = 3.2
				focus_x = 0.495 # Матвей чуть правее, строго по центру
				focus_y = 0.25
			target_center_x = card_w * 0.50
			target_center_y = card_h * 0.50
		elif is_matvey_rimes_icon:
			if SkinRegistry.get_equipped_skin_id("matvey_sky_guardian") == "matvey_glamour_guardian":
				zoom = 3.8
				focus_x = 0.288 # Раймс на скине «Хранитель гламура»
				focus_y = 0.46
			else:
				zoom = 3.5
				focus_x = 0.185 # Раймс слева
				focus_y = 0.33
			target_center_x = card_w * 0.50
			target_center_y = card_h * 0.50
		elif is_matvey_hikari_icon:
			if SkinRegistry.get_equipped_skin_id("matvey_sky_guardian") == "matvey_glamour_guardian":
				zoom = 3.9
				focus_x = 0.785 # Хикари на скине «Хранитель гламура»
				focus_y = 0.50
			else:
				zoom = 3.6
				focus_x = 0.855 # Хикари справа
				focus_y = 0.25
			target_center_x = card_w * 0.50
			target_center_y = card_h * 0.50
		elif is_sara_harbinger_icon:
			zoom = 4.2
			focus_x = 0.50
			focus_y = 0.19
			target_center_x = card_w * 0.50
			target_center_y = card_h * 0.55

		var final_scale: float = base_scale * zoom
		var draw_w: float = tex_w * final_scale
		var draw_h: float = tex_h * final_scale

		var pos_x: float = clampf(target_center_x - (focus_x * draw_w), card_w - draw_w, 0.0)
		var pos_y: float = clampf(target_center_y - (focus_y * draw_h), card_h - draw_h, 0.0)

		splash_rect.position = Vector2(pos_x, pos_y)
		splash_rect.size = Vector2(draw_w, draw_h)
		icon.add_child(splash_rect)

		# Компактный темный бейдж строго в правом нижнем углу иконки под цифру ИД (в стиле HSR)
		var badge_w: float = 32.0 if is_active_turn else 28.0
		var badge_h: float = 14.0
		var shade := ColorRect.new()
		shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
		shade.color = Color(0.01, 0.02, 0.04, 0.85)
		shade.position = Vector2(card_w - badge_w + 1.0, card_h - badge_h)
		shade.size = Vector2(badge_w, badge_h)
		icon.add_child(shade)

		# Оставшийся ИД до хода в правом нижнем углу (или "ХОД" для текущего действующего лица)
		var lbl_av := Label.new()
		lbl_av.text = "ХОД" if is_active_turn else str(int(rem_av))
		lbl_av.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		lbl_av.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		lbl_av.position = Vector2(card_w - badge_w + 1.0, card_h - badge_h - 8.5)
		lbl_av.size = Vector2(badge_w, 14.0)
		lbl_av.add_theme_font_size_override("font_size", 9 if is_active_turn else 10)
		lbl_av.add_theme_color_override("font_color", Color(0.35, 0.95, 1.0) if (is_active_turn and unit.is_ally) else (Color(1.0, 0.85, 0.35) if is_active_turn else Color(1.0, 1.0, 1.0)))
		lbl_av.add_theme_constant_override("outline_size", 1)
		lbl_av.add_theme_color_override("font_outline_color", Color(0.0, 0.0, 0.0, 0.95))
		lbl_av.add_theme_constant_override("line_spacing", 0)
		lbl_av.mouse_filter = Control.MOUSE_FILTER_IGNORE
		icon.add_child(lbl_av)
	else:
		icon_sb.bg_color = _unit_color(unit)
		icon.add_theme_stylebox_override("panel", icon_sb)

		var vbox := VBoxContainer.new()
		vbox.name = "UnitVBox"
		vbox.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		vbox.alignment = BoxContainer.ALIGNMENT_CENTER
		vbox.add_theme_constant_override("separation", 0)
		vbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
		icon.add_child(vbox)

		# Первая буква имени
		var lbl_name := Label.new()
		if unit.id == "moon_maiden":
			lbl_name.text = "🌙"
		elif unit.id == "olymp_zone_timer":
			lbl_name.text = "🏛"
		elif unit.id == "jeff_chorus_event":
			lbl_name.text = "🎵"
		else:
			lbl_name.text = unit.display_name.substr(0, 1)
		lbl_name.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		lbl_name.add_theme_font_size_override("font_size", 16 if is_active_turn else 15)
		vbox.add_child(lbl_name)

		# Компактный бейдж ИД в правом нижнем углу
		var badge_w: float = 32.0 if is_active_turn else 28.0
		var badge_h: float = 14.0
		var shade := ColorRect.new()
		shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
		shade.color = Color(0.01, 0.02, 0.04, 0.75)
		shade.position = Vector2(card_w - badge_w + 1.0, card_h - badge_h)
		shade.size = Vector2(badge_w, badge_h)
		icon.add_child(shade)

		var lbl_av := Label.new()
		lbl_av.text = "ХОД" if is_active_turn else str(int(rem_av))
		lbl_av.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		lbl_av.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		lbl_av.position = Vector2(card_w - badge_w + 1.0, card_h - badge_h - 8.5)
		lbl_av.size = Vector2(badge_w, 14.0)
		lbl_av.add_theme_font_size_override("font_size", 9 if is_active_turn else 10)
		lbl_av.add_theme_color_override("font_color", Color(0.35, 0.95, 1.0) if (is_active_turn and unit.is_ally) else (Color(1.0, 0.85, 0.35) if is_active_turn else Color(0.95, 0.95, 0.95)))
		lbl_av.add_theme_constant_override("outline_size", 1)
		lbl_av.add_theme_color_override("font_outline_color", Color(0.0, 0.0, 0.0, 0.95))
		lbl_av.mouse_filter = Control.MOUSE_FILTER_IGNORE
		icon.add_child(lbl_av)

	# Боковой индикатор фракции (в стиле HSR)
	var notch := Panel.new()
	notch.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var notch_sb := StyleBoxFlat.new()
	notch_sb.set_corner_radius_all(3)
	if is_active_turn:
		notch_sb.bg_color = Color(0.35, 0.95, 1.0, 1.0) if unit.is_ally else Color(1.0, 0.55, 0.25, 1.0)
		notch.position = Vector2(2, (card_h - 18) * 0.5)
		notch.size = Vector2(4, 18)
	elif is_active_future:
		notch_sb.bg_color = Color(0.25, 0.92, 1.0, 1.0) if unit.is_ally else Color(1.0, 0.45, 0.25, 1.0)
		notch.position = Vector2(2, card_h * 0.5 - 6)
		notch.size = Vector2(5, 12)
	else:
		notch_sb.bg_color = Color(0.20, 0.75, 0.90, 0.75) if unit.is_ally else Color(0.90, 0.40, 0.25, 0.75)
		notch.position = Vector2(2, 6)
		notch.size = Vector2(3, card_h - 12)
	notch.add_theme_stylebox_override("panel", notch_sb)
	icon.add_child(notch)

	if is_active_turn:
		icon.set_meta("is_active_turn_icon", true)
		icon.pivot_offset = Vector2(card_w * 0.5, card_h * 0.5)
		icon.scale = Vector2(0.92, 0.92)
		var tw_pop := icon.create_tween()
		tw_pop.tween_property(icon, "scale", Vector2.ONE, 0.18).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	elif is_active_future:
		# Во время хода союзника его следующее действие прыгает немного вправо и плавно моргает
		# Выпрыгивает быстрее (0.35s), возвращается чуть медленнее (0.75s)
		icon.set_meta("is_active_future_icon", true)
		icon.position.x = 4.0
		var tw_blink := icon.create_tween().set_loops()
		tw_blink.tween_property(icon, "modulate:a", 0.40, 0.35).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		tw_blink.tween_property(icon, "modulate:a", 1.0, 0.75).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)

		var tw_jump := icon.create_tween().set_loops()
		tw_jump.tween_property(icon, "position:x", 11.0, 0.35).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		tw_jump.tween_property(icon, "position:x", 4.0, 0.75).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)


	return icon

func _refresh_action_bar() -> void:
	if action_bar == null or not is_instance_valid(action_bar):
		return
	for child in action_bar.get_children():
		child.queue_free()

	if battle_manager == null:
		return

	var active_u: CombatUnit = battle_manager.current_unit if battle_manager.phase == battle_manager.Phase.RUNNING else null
	var order := battle_manager.get_action_preview()
	var shown_count: int = 0
	var max_shown: int = 11

	var has_cycle_lim: bool = battle_manager != null and (
		(battle_manager.has_method("has_cycle_limit") and battle_manager.has_cycle_limit()) or
		(battle_manager.has_meta("cycles_limited") and bool(battle_manager.get_meta("cycles_limited")))
	)

	var cur_cycle: int = battle_manager.get_current_cycles() if battle_manager != null else 0
	var next_cycle_num: int = cur_cycle + 1
	var next_cycle_abs_av: float = 150.0 if next_cycle_num == 1 else (150.0 + float(next_cycle_num - 1) * 100.0)
	var cur_accum_av: float = battle_manager.accumulated_av if battle_manager != null else 0.0
	var next_cycle_rem_av: float = maxf(0.0, next_cycle_abs_av - cur_accum_av)
	var cycle_divider_added: bool = false
	var first_unit_rendered: bool = false

	var has_pf_surge: bool = (battle_manager != null and battle_manager.pure_fiction_is_surge and battle_manager.pure_fiction_surge_av_remaining > 0.0)
	var pf_surge_rem_av: float = battle_manager.pure_fiction_surge_av_remaining if has_pf_surge else 0.0
	var surge_divider_added: bool = false

	# 1. Если сейчас чей-то ход, отображаем его увеличенную карточку на самом верху шкалы
	if active_u != null and is_instance_valid(active_u) and active_u.is_alive():
		var active_turn_icon := _create_action_bar_icon(active_u, 0.0, false, true)
		action_bar.add_child(active_turn_icon)
		shown_count += 1
		first_unit_rendered = true

	# 2. Отображаем очередь предстоящих действий
	for unit in order:
		if shown_count >= max_shown:
			break
		if unit == null or not is_instance_valid(unit) or not unit.is_alive():
			continue

		var rem_av: float = (0.0 if unit.has_meta("sanguinia_extra_turn_after_current") else unit.base_action_value) if unit == active_u else unit.action_value

		# Если активен Всплеск боевого духа, проверяем необходимость вставки маркера окончания всплеска
		if has_pf_surge and not surge_divider_added and pf_surge_rem_av <= rem_av and shown_count < max_shown:
			var surge_div := _create_surge_divider(pf_surge_rem_av)
			action_bar.add_child(surge_div)
			shown_count += 1
			surge_divider_added = true

		if shown_count >= max_shown:
			break

		# Если циклы ограничены, проверяем необходимость вставки разделителя следующего цикла
		if has_cycle_lim and not cycle_divider_added and next_cycle_rem_av <= rem_av and shown_count < max_shown:
			var divider := _create_cycle_divider(next_cycle_num, next_cycle_rem_av)
			action_bar.add_child(divider)
			shown_count += 1
			cycle_divider_added = true

		if shown_count >= max_shown:
			break

		var is_active_future: bool = (unit == active_u)
		var icon := _create_action_bar_icon(unit, rem_av, is_active_future, false)
		if not is_active_future and not first_unit_rendered:
			icon.modulate = Color(1.25, 1.25, 1.05)
			first_unit_rendered = true

		action_bar.add_child(icon)
		shown_count += 1

	# 3. Гарантируем, что следующее действие активного союзника отображается на шкале действий
	var active_future_found := false
	for child in action_bar.get_children():
		if child.has_meta("is_active_future_icon") and bool(child.get_meta("is_active_future_icon")):
			active_future_found = true
			break
	if not active_future_found and active_u != null and is_instance_valid(active_u) and active_u.is_alive() and active_u.is_ally:
		var rem_av_u: float = 0.0 if active_u.has_meta("sanguinia_extra_turn_after_current") else active_u.base_action_value
		var icon_act := _create_action_bar_icon(active_u, rem_av_u, true, false)
		action_bar.add_child(icon_act)
		shown_count += 1

	# 4. Если все ходы уложились до смены цикла или окончания всплеска, но на шкале есть место — показываем разделитель в конце
	if has_pf_surge and not surge_divider_added and shown_count < max_shown:
		var surge_div := _create_surge_divider(pf_surge_rem_av)
		action_bar.add_child(surge_div)
		shown_count += 1

	if has_cycle_lim and not cycle_divider_added and shown_count < max_shown:
		var divider := _create_cycle_divider(next_cycle_num, next_cycle_rem_av)
		action_bar.add_child(divider)
		shown_count += 1

func _unit_color(unit: CombatUnit) -> Color:
	if unit.id == "moon_maiden":
		return Color(1.0, 0.85, 0.4)
	if unit.id == "jeff_chorus_event":
		return Color(0.98, 0.34, 0.48)
	if unit is Memosprite:
		return Color(0.45, 0.85, 1.0)
	if unit.is_ally:
		if unit.id == "marina_sky_guardian":
			return Color(0.4, 0.85, 0.7)
		if unit.id == SaraAbilities.ID:
			return Color(0.482, 0.482, 0.482, 1.0)
		if unit.id == ArseniyAbilities.ID:
			return Color(0.5, 0.7, 1.0)
		if unit.id == PusenkovAbilities.ID:
			return Color(0.2, 0.8, 0.4)
		if unit.id == KaoriAbilities.ID:
			return Color(0.482, 0.482, 0.482, 1.0)
		if unit.id == ShojiAbilities.ID:
			return Color(0.9, 0.3, 0.3) 
		if unit.id == "dasha":
			return Color(0.573, 0.36, 0.72, 1.0)
		if unit.id == "danill":
			return Color(0.9, 0.3, 0.3) 
		# НОВАЯ МЕХАНИКА: Насыщенный Квантовый (фиолетово-синий) цвет для Вики
		if unit.id == "vika":
			return Color(0.4, 0.1, 0.9)
		if unit.id == "dotseva":
			return Color(0.95, 0.8, 0.3) # Золотой цвет Мнимого элемента для Доцевой
		if unit.id == "milena":
			return Color(0.4, 0.1, 0.9)
		if unit.id == "naama": # <--- ДОБАВИТЬ ЭТО ДЛЯ НААМЫ
			return Color(0.2, 0.8, 0.4)
		if unit.id == "lenskaya":
			return Color(0.5, 0.8, 1.0)
		if unit.id == "rimes" or unit.id == "rimes_ascension":
			return Color(0.365, 0.106, 0.627, 1.0)
		if unit.id == "isaac":
			return Color(0.2, 0.8, 0.4) # Ветряной цвет Исаака
		if unit.id == "keloist":
			return Color(1.0, 0.28, 0.2) 
		if unit.id == "musienko":
			return Color(1.0, 0.28, 0.2) 
		if unit.id == "joan":
			return Color(0.75, 0.45, 1.0)
		if unit.id == "jeff":
			return Color(0.714, 0.292, 0.767, 1.0) 
		if unit.id == "valramors":
			return Color(0.152, 0.048, 0.391, 1.0)
		if unit.id == "joan_spirit":
			return Color(0.95, 0.78, 0.22) # Сияющий золотой
		if unit.id == "isaac_admin":
			return Color(0.462, 0.581, 0.574, 1.0)
		if unit.id == "sara_admin":
			return Color(0.494, 0.433, 0.944, 1.0) 
		if unit.id == "shoji_swan":
			return Color(0.2, 0.85, 0.75, 1.0) # Бирюзово-зеленый оттенок Лебедя
		if unit.id == "matvey_sky_guardian":
			return Color(0.22, 0.74, 0.97, 1.0) # Небесный голубой
		if unit.id == "olymp_zone_timer":
			return Color(1.0, 0.88, 0.35, 1.0) # Золотистый Олимп
		return Color(0.3, 0.5, 0.9)
	if unit.id == "olymp_zone_timer":
		return Color(1.0, 0.88, 0.35, 1.0)
	if unit.is_elite:
		return Color(0.7, 0.4, 0.9)
	match unit.element:
		CombatConstants.Element.ICE: return Color(0.4, 0.7, 1.0)
		CombatConstants.Element.FIRE: return Color(1.0, 0.4, 0.3)
		_: return Color(0.6, 0.6, 0.6)

func _on_turn_started(unit: CombatUnit) -> void:
	_is_ally_turn_active = unit != null and unit.is_ally and unit.is_alive()
	_targeting_allies = false
	if battle_manager.battle_mode.begins_with("memory_hall_"):
		var remaining: int = 0
		var limit: int = 14
		var floor_name: String = ""
		match battle_manager.battle_mode:
			"memory_hall_1":
				floor_name = "Бронза"
				limit = 14
				remaining = maxi(0, 14 - battle_manager.get_current_cycles())
			"memory_hall_2":
				floor_name = "Серебро"
				limit = 14
				remaining = maxi(0, 14 - battle_manager.get_current_cycles())
			"memory_hall_3":
				floor_name = "Золото"
				limit = 14
				remaining = maxi(0, 14 - battle_manager.get_current_cycles())
			"memory_hall_4":
				floor_name = "Платина (Отряд %d/2)" % battle_manager.memory_hall_half
				limit = 28
				var spent: int = (battle_manager.memory_hall_half1_spent_cycles + battle_manager.get_current_cycles()) if battle_manager.memory_hall_half == 2 else battle_manager.get_current_cycles()
				remaining = maxi(0, 28 - spent)
		turn_label.text = "🌌 Зал: %s [Волна %d/%d] | Ост. циклов: %d/%d | Турбулентность: %d | Ход: %s" % [
			floor_name,
			battle_manager.memory_hall_wave,
			battle_manager.memory_hall_total_waves,
			remaining,
			limit,
			battle_manager.memory_hall_turbulence_charges,
			unit.display_name
		]
	elif battle_manager.is_anomaly_simulation_mode():
		var mode_tag := "Пожиратель Света" if battle_manager.battle_mode == "anomaly_simulation_beelzebub" else "Симуляция Аномалий"
		turn_label.text = "🌀 %s | Цикл: %d | Очки: %s | Ход: %s" % [
			mode_tag,
			battle_manager.get_current_cycles(),
			_format_anomaly_number(int(battle_manager.anomaly_simulation_score)),
			unit.display_name
		]
	elif battle_manager.battle_mode.begins_with("pure_fiction_"):
		var f_num := battle_manager.pure_fiction_floor
		var cur_cycles := battle_manager.get_current_cycles()
		var max_cycles := PureFictionManager.get_cycles_limit(f_num)
		turn_label.text = "📖 Чистый вымысел • Этаж %d | Отряд %d/2 | Цикл: %d/%d | Очки: %s / 40.000 | Ход: %s" % [
			f_num,
			battle_manager.pure_fiction_half,
			cur_cycles,
			max_cycles,
			_format_anomaly_number(battle_manager.pure_fiction_current_score),
			unit.display_name
		]
		_update_pure_fiction_grit_hud()
	elif battle_manager.battle_mode.begins_with("candy_party_"):
		turn_label.text = "🍬 Конфетная вечеринка • Этап %d [Волна %d/%d] | Цикл: %d/%d | Ход: %s" % [
			battle_manager.candy_party_level,
			battle_manager.candy_party_wave,
			battle_manager.candy_party_total_waves,
			battle_manager.get_current_cycles(),
			CandyPartyManager.MAX_CYCLES,
			unit.display_name
		]
	else:
		turn_label.text = "Цикл: %d | Ход: %s" % [battle_manager.get_current_cycles(), unit.display_name]
	
	if _target_mode != "ult" and _target_mode != "chorus":
		_selecting_target = false
		_target_mode = ""
		_set_target_buttons_visible(false, false)
		_multi_targets.clear()
		_selected_target_unit = null
		
	_refresh_action_bar()
	_refresh_graphs_panel()
	_refresh_support_button() 

	if battle_manager != null and battle_manager.battle_mode.begins_with("pure_fiction_"):
		_reconcile_enemy_panels()

	if unit != null and unit.id == "matvey_sky_guardian":
		_build_unit_displays()

	for u in _unit_panels:
		_refresh_unit_panel(u)

	_check_update_spirit_form_vfx()
	_check_update_doceva_zone_vfx()
	_check_update_olymp_zone_vfx()

	_highlight_active_unit(unit)

	if unit.id == "moon_maiden" or unit.id == "jeff_chorus_event" or unit.id == "sanguinia_prep" or unit.id == "sanguinia_settlement":
		action_panel.hide()
		_update_targeting_visuals()
		return

	if unit is Memosprite:
		action_panel.hide()
		if unit.id == "hiki_memosprite":
			var _h_is_ddos: bool = bool(unit.get_meta("hiki_next_ddos", false))
			_show_temporary_top_banner("💥 ДДоС-атака" if _h_is_ddos else "🖥 Завершить процесс", Color(0.2, 0.95, 1.0) if _h_is_ddos else Color(0.75, 0.85, 1.0))
			if _h_is_ddos:
				_target_mode = "hiki_ddos"
				_selecting_target = true
				_set_target_buttons_visible(true, false)
				var _hiki_enemies := battle_manager.get_living_enemies()
				if not _hiki_enemies.is_empty():
					_selected_target_unit = _hiki_enemies[0]
				_on_log("[💥 Х.И.К.И.: Выберите центральную цель для «ДДоС-атака»!]")
				_update_targeting_visuals()
				return
		if unit.has_meta("ego_ready_for_reality"):
			_target_mode = "ego_reality"
			_selecting_target = true
			_set_target_buttons_visible(true, false)
			_on_log("[❄ %s: Выберите цель для умения «Реальность»!]" % unit.display_name)
		elif unit.owner != null and unit.owner.id == "matvey_sky_guardian" and bool(unit.get_meta("special_skill_ready", false)):
			battle_manager._waiting_for_player = true
			if unit.id in ["rimes_memosprite", "rimes"] or unit.display_name == "Раймс":
				_target_mode = "rimes_special"
				_selecting_target = true
				_set_target_buttons_visible(true, false)
				var best_e: CombatUnit = null
				for e in battle_manager.get_living_enemies():
					if best_e == null or e.stats.hp > best_e.stats.hp:
						best_e = e
				_selected_target_unit = best_e
				_on_log("[🔮 %s: Выберите цель для Особого Навыка «Раньше это было моей Ультой»!]" % unit.display_name)
			else:
				_target_mode = "hikari_clouds_away"
				_selecting_target = true
				_set_target_buttons_visible(false, true)
				_selected_target_unit = unit.owner
				_on_log("[☀️ %s: Подтвердите цель (%s) для Особого Навыка «Тучи прочь»!]" % [unit.display_name, unit.owner.display_name])
		_update_targeting_visuals()
		return

	if unit.is_ally:
		action_panel.show()
		_update_action_buttons(unit)
		# ТАЛАНТ САНГИНИИ: Принудительный Навык Е союзника, продвинутого на 47 стаках
		if unit.has_meta("sanguinia_forced_skill_e") and bool(unit.get_meta("sanguinia_forced_skill_e", false)):
			_set_action_buttons_disabled(true)
			_play_sanguinia_forced_skill_vignette()
			_on_log("[🌊 Талант Сангинии: %s находится под зовом волн и принудительно применяет Навык E...]" % unit.display_name)
			
			await get_tree().create_timer(1.0).timeout
			
			# Ожидаем завершения ультимейтов, если они были запущены
			while battle_manager._is_processing_ult_queue or not battle_manager.ult_queue.is_empty():
				await get_tree().process_frame
				
			if is_instance_valid(unit) and unit.is_alive() and battle_manager.current_unit == unit:
				if SanguiniaAbilities.can_unit_execute_skill_e(unit, battle_manager):
					SanguiniaAbilities.execute_forced_skill_e(unit, battle_manager)
					battle_manager._end_turn(unit)
					return

		# ТАЛАНТ ЖОАНА: До формы духа он бьет авто-базовой по цели с максимальным ХП
		if unit.id == "joan_spirit" and not bool(unit.get_meta("joan_spirit_form", false)):
			_set_action_buttons_disabled(true)
			_on_log("[Талант: Жоан концентрируется и автоматически атакует врага с наибольшим ХП...]")
			
			_joan_auto_turn_id += 1
			var my_auto_id := _joan_auto_turn_id
			
			await get_tree().create_timer(0.6).timeout
			if my_auto_id != _joan_auto_turn_id:
				return
			
			# Ожидаем завершения выбора цели ульты и всей очереди ультимейтов, если игрок прожал ульту
			while battle_manager._is_processing_ult_queue or not battle_manager.ult_queue.is_empty() or (battle_manager.has_meta("is_selecting_ult_target") and bool(battle_manager.get_meta("is_selecting_ult_target", false))):
				await get_tree().process_frame
				if my_auto_id != _joan_auto_turn_id:
					return
			
			# Проверяем состояние после завершения всех ультимейтов
			if not is_instance_valid(unit) or not unit.is_alive() or battle_manager.current_unit != unit:
				return
			
			# Если Жоан вошел в Форму духа — разблокируем ручное управление!
			if bool(unit.get_meta("joan_spirit_form", false)):
				_on_log("[🌟 Управление Жоаном разблокировано после перехода в Форму духа!]")
				_set_action_buttons_disabled(false)
				_update_action_buttons(unit)
				return
				
			var target_enemy: CombatUnit = null
			for e in battle_manager.get_living_enemies():
				if target_enemy == null or e.stats.hp > target_enemy.stats.hp:
					target_enemy = e
			if target_enemy:
				battle_manager.player_basic_attack(target_enemy)
			return
	else:
		action_panel.hide()
		if _skills_help_open:
			skills_text.text = "Ход противника: %s" % unit.display_name

	_update_targeting_visuals()
	LevelManager.on_turn_started(unit, self)
			
func _update_action_buttons(unit: CombatUnit) -> void:
	btn_basic.visible = true
	btn_basic.disabled = false
	btn_enhanced_basic.visible = false
	btn_enhanced_basic.disabled = true
	btn_skill.disabled = false
	btn_skill_e.disabled = false

	var in_new_dev := unit.id == ArseniyAbilities.ID and ArseniyAbilities.is_new_development(unit)
	var q_free := (unit.id == ArseniyAbilities.ID and not ArseniyAbilities.skill_q_costs_sp(unit)) or unit.id == "musienko_light_devourer" or unit.id == "danil_light_devourer"

	btn_skill.disabled = not q_free and battle_manager.skill_points < 1
	btn_skill_e.disabled = battle_manager.skill_points < 2
	btn_ult.disabled = true 

	btn_enhanced_basic.visible = false
	btn_enhanced_basic.disabled = true

	# ИСПРАВЛЕНО: Кнопка Навыка Е теперь всегда видна Даше, Даниллу и Вике
	btn_skill_e.visible = (
		unit.id == MarinaAbilities.ID
		or unit.id == SaraAbilities.ID
		or unit.id == ArseniyAbilities.ID
		or unit.id == PusenkovAbilities.ID
		or unit.id == KaoriAbilities.ID
		or unit.id == ShojiAbilities.ID
		or unit.id == "dasha"
		or unit.id == "danill"
		or unit.id == "vika"
		or unit.id == "dotseva" 
		or unit.id == "milena" # ДОБАВЛЕНО
		or unit.id == "naama"
		or unit.id == "lenskaya"
		or unit.id == "rimes"
		or unit.id == "isaac"
		or unit.id == "keloist"
		or unit.id == "musienko"
		or unit.id == "joan"
		or unit.id == "jeff"
		or unit.id == "valramors"
		or unit.id == "joan_spirit"
		or unit.id == "isaac_admin"
		or unit.id == "sara_admin"
		or unit.id == "arseniy_admin"
		or unit.id == "shoji_swan"
		or unit.id == "katarina"
		or unit.id == "dotseva_crimson_tears"
		or unit.id == "lenskaya_antimatter"
		or unit.id == "velzebul"
		or unit.id == "marina_sky_guardian"
		or unit.id == "lenskaya_sky_guardian"
		or unit.id == "rimes_ascension"
		or unit.id == "sanguinia"
		or unit.id == "kaori_sky_guardian"
		or unit.id == "pusenkov_sky_guardian"
		or unit.id == "dyad"
		or unit.id == "sicir"
		or unit.id == "sara_harbinger"
		or unit.id == "satomi"
		or unit.id == "jeff_light_devourer"
		or unit.id == "musienko_light_devourer"
		or unit.id == "naama_light_devourer"
		or unit.id == "danil_light_devourer"
		or unit.id == "matvey_sky_guardian"
		or unit.id == "dotseva_sky_guardian"
	)

	match unit.id:
		"matvey_sky_guardian":
			btn_basic.visible = true
			btn_basic.disabled = false
			btn_basic.text = "⚔ Базовая (+1 ОН)"
			btn_enhanced_basic.visible = false
			
			var is_enh_q: bool = bool(unit.get_meta("enhanced_skill_q_ready", false))
			btn_skill.visible = true
			if is_enh_q:
				btn_skill.text = "💥 Усил. Навык Q (0 ОН)"
				btn_skill.disabled = false
			else:
				btn_skill.text = "💥 Навык Q (1 ОН)"
				btn_skill.disabled = battle_manager.skill_points < 1
				
			btn_skill_e.visible = true
			var active_name: String = String(unit.get_meta("active_memosprite", "rimes"))
			var other_name: String = "Хикари" if active_name == "rimes" else "Раймс"
			btn_skill_e.text = "🕊 Навык E (0 ОН) — Смена на %s" % other_name
			btn_skill_e.disabled = not bool(unit.get_meta("memosprites_summoned", false))
		"pusenkov_sky_guardian":
			btn_basic.visible = true
			btn_basic.disabled = false
			btn_basic.text = "⚡ Базовая (+1 ОН)"
			btn_enhanced_basic.visible = false
			
			btn_skill.visible = true
			btn_skill.text = "🔷 Навык Q (1 ОН) — Удар"
			btn_skill.disabled = battle_manager.skill_points < 1
			
			btn_skill_e.visible = true
			var rauni := battle_manager.get_rauni_memosprite()
			if rauni != null and rauni.is_alive():
				btn_skill_e.text = "🕊 Навык E (2 ОН) — Очистить Рауни"
			else:
				btn_skill_e.text = "🕊 Навык E (2 ОН) — Призыв Рауни"
			btn_skill_e.disabled = battle_manager.skill_points < 2
		"sicir":
			var sicir_col := int(unit.get_meta("sicir_collector_stacks", 0))
			if sicir_col >= 1:
				btn_basic.visible = false
				btn_enhanced_basic.visible = true
				btn_enhanced_basic.disabled = false
				btn_enhanced_basic.text = "⚡ Усил. атака [%d]" % sicir_col
			else:
				btn_basic.visible = true
				btn_basic.disabled = false
				btn_basic.text = "⚡ Базовая (+1 ОН)"
				btn_enhanced_basic.visible = false

			var debt := int(unit.get_meta("sicir_debt_stacks", 0))
			btn_skill.visible = true
			btn_skill.text = "⚖ Навык Q (0 ОН) [%d/4]" % debt
			btn_skill.disabled = debt < 4

			var e_cost := SicirAbilities.get_skill_e_cost(unit, battle_manager)
			btn_skill_e.visible = true
			var zone_turns := int(unit.get_meta("sicir_lead_storm_turns", 0))
			if zone_turns > 0:
				btn_skill_e.text = "🌪 Навык E (%d ОН) [%d х.]" % [e_cost, zone_turns]
			else:
				btn_skill_e.text = "🌪 Навык E (%d ОН) — Буря" % e_cost
			btn_skill_e.disabled = battle_manager.skill_points < e_cost
		"mikhail":
			btn_basic.visible = true
			btn_basic.disabled = false
			btn_basic.text = "⚔ Базовая (+1 ОН)"
			btn_enhanced_basic.visible = false

			btn_skill.visible = true
			btn_skill.text = "👁 Навык Q (1 ОН)"
			btn_skill.disabled = battle_manager.skill_points < 1

			var can_e := MikhailAbilities.can_use_skill_e(battle_manager)
			btn_skill_e.visible = true
			if can_e:
				btn_skill_e.text = "🩸 Навык E (2 ОН)"
				btn_skill_e.disabled = battle_manager.skill_points < 2
			else:
				btn_skill_e.text = "🩸 Навык E [Предвестники 2+]"
				btn_skill_e.disabled = true
		"jeff_light_devourer":
			var has_list := JeffLightDevourerAbilities.has_active_listener(battle_manager)
			var j_chg := int(float(unit.get_meta("jeff_ld_talent_charge", 0.0)))
			if has_list:
				btn_basic.visible = false
				btn_enhanced_basic.visible = true
				btn_enhanced_basic.disabled = false
				btn_enhanced_basic.text = "💥 Усил. атака (+1 ОН) [%d/350]" % j_chg
			else:
				btn_basic.visible = true
				btn_basic.disabled = false
				btn_basic.text = "⚔ Базовая (+1 ОН) [%d/350]" % j_chg
				btn_enhanced_basic.visible = false

			btn_skill.visible = true
			btn_skill.text = "🎧 Навык Q (1 ОН) — Слушатель"
			btn_skill.disabled = battle_manager.skill_points < 1

			btn_skill_e.visible = true
			btn_skill_e.text = "✨ Навык E (2 ОН) — Очистка +40% ИД"
			btn_skill_e.disabled = battle_manager.skill_points < 2
		"naama_light_devourer":
			btn_basic.text = "❄ Базовая атака (+1 ОН)"
			btn_skill.text = "🔷 Навык Q (1 ОН) — +30 Зеро, ЭП/Продв."
			btn_skill.disabled = battle_manager.skill_points < 1
			btn_skill_e.text = "💋 Навык E (2 ОН) — +20 Зеро, Либидо"
			btn_skill_e.disabled = battle_manager.skill_points < 2
		"danil_light_devourer":
			var d_zero := battle_manager.get_xaeroh()
			btn_basic.text = "⚔ Базовая атака (+1 ОН)"
			btn_skill.text = "🌌 Навык Q (30 Зеро) — 200% СА, ЗАЩ -20%"
			btn_skill.disabled = d_zero < 30
			btn_skill_e.text = "🛡️ Навык E (2 ОН) — Маршал уничтожения"
			btn_skill_e.disabled = battle_manager.skill_points < 2
		"musienko_light_devourer":
			var z_active := MusienkoLightDevourerAbilities.is_zone_active(unit)
			var z_turns := int(unit.get_meta("musienko_ld_zone_turns", 0))
			var cur_zero := battle_manager.get_xaeroh()
			if z_active:
				btn_basic.visible = false
				btn_enhanced_basic.visible = true
				btn_enhanced_basic.disabled = false
				btn_enhanced_basic.text = "🌪 Усил. атака (+10 Зеро | Зона %d х.)" % z_turns
			else:
				btn_basic.visible = true
				btn_basic.disabled = false
				btn_basic.text = "⚔ Базовая (+1 ОН)"
				btn_enhanced_basic.visible = false

			btn_skill.visible = true
			btn_skill.text = "🔷 Навык Q (30 Зеро) — АоЕ [%d]" % cur_zero
			btn_skill.disabled = cur_zero < 30

			btn_skill_e.visible = true
			btn_skill_e.text = "💥 Навык E (45 Зеро) — Взрыв [%d]" % cur_zero
			btn_skill_e.disabled = cur_zero < 45
		"satomi":
			var in_burst := SatomiAbilities.is_in_antimatter_burst(unit)
			var sm_charges := int(unit.get_meta("satomi_smoldering_charges", 0))
			var t_charges := int(unit.get_meta("satomi_talent_charges", 0))
			var hit_step := int(unit.get_meta("satomi_burst_hit_step", 0))
			if in_burst:
				btn_basic.visible = false
				btn_enhanced_basic.visible = true
				btn_enhanced_basic.disabled = false
				if hit_step == 2:
					btn_enhanced_basic.text = "🔥 Пылающая гордыня — Удар 3/3 (Все | ⚡%d)" % t_charges
				else:
					btn_enhanced_basic.text = "🔥 Пылающая гордыня — Удар %d/3 [%d/3]" % [hit_step + 1, sm_charges]
			else:
				btn_basic.visible = true
				btn_basic.disabled = false
				btn_basic.text = "⚡ Базовая (+1 ОН)"
				btn_enhanced_basic.visible = false

			btn_skill.visible = true
			btn_skill.text = "🔷 Навык Q (1 ОН)"
			btn_skill.disabled = in_burst or battle_manager.skill_points < 1

			btn_skill_e.visible = true
			var can_e_sat := SatomiAbilities.can_use_skill_e(unit)
			if in_burst:
				btn_skill_e.text = "🔹 Навык E [Выброс]"
				btn_skill_e.disabled = true
			elif not can_e_sat:
				btn_skill_e.text = "🔹 Навык E [Отключён]"
				btn_skill_e.disabled = true
			else:
				btn_skill_e.text = "🔹 Навык E (0 ОН, +100% ИД)"
				btn_skill_e.disabled = false
		"sara_harbinger":
			var b_cnt := int(unit.get_meta("sara_basic_counter", 0))
			if b_cnt >= 2:
				btn_basic.visible = false
				btn_enhanced_basic.visible = true
				btn_enhanced_basic.disabled = false
				btn_enhanced_basic.text = "⚡ Усил. атака (+1 ОН)"
			else:
				btn_basic.visible = true
				btn_basic.disabled = false
				btn_basic.text = "⚔ Базовая (+1 ОН) [%d/2]" % b_cnt
				btn_enhanced_basic.visible = false

			btn_skill.visible = true
			btn_skill.text = "🔷 Навык Q (1 ОН)"
			btn_skill.disabled = battle_manager.skill_points < 1

			btn_skill_e.visible = true
			btn_skill_e.text = "🔹 Навык E (2 ОН)"
			btn_skill_e.disabled = battle_manager.skill_points < 2
		"dyad":
			btn_basic.visible = true
			btn_basic.disabled = false
			btn_basic.text = "⚔ Базовая (+1 ОН)"
			btn_enhanced_basic.visible = false
			
			btn_skill.visible = true
			btn_skill.text = "💚 Навык Q (1 ОН) — Восстановление"
			btn_skill.disabled = battle_manager.skill_points < 1
			
			btn_skill_e.visible = true
			var katarina_sp := battle_manager.get_katarina_sky_guardian_sprite()
			if katarina_sp != null and katarina_sp.is_alive():
				btn_skill_e.text = "🕊 Навык E (2 ОН) — Продвижение и Хил Катарины"
			else:
				btn_skill_e.text = "🕊 Навык E (2 ОН) — Призыв Катарины"
			btn_skill_e.disabled = battle_manager.skill_points < 2
		"kaori_sky_guardian":
			btn_basic.visible = true
			btn_basic.disabled = false
			btn_basic.text = "⚔ Базовая (+1 ОН)"
			btn_enhanced_basic.visible = false
			
			btn_skill.visible = true
			var is_e1 := unit.eidolon >= 1
			btn_skill.text = "🔷 Навык Q (0 ОН) — Призма" if is_e1 else "🔷 Навык Q (1 ОН) — Призма"
			btn_skill.disabled = false if is_e1 else battle_manager.skill_points < 1
			
			btn_skill_e.visible = true
			var lc_stacks := int(unit.get_meta("light_conduit_stacks", 0))
			var kiki := battle_manager.get_kiki_memosprite()
			if kiki != null and kiki.is_alive():
				btn_skill_e.text = "☀️ Навык E (1 Проводник [%d]) — Лечение Кики" % lc_stacks
			else:
				btn_skill_e.text = "☀️ Навык E (1 Проводник [%d]) — Призыв Кики" % lc_stacks
			btn_skill_e.disabled = lc_stacks < 1
		"sanguinia":
			btn_basic.visible = true
			btn_basic.disabled = false
			btn_basic.text = "🔥 Базовая (+1 ОН)"
			btn_enhanced_basic.visible = false
			
			btn_skill.visible = true
			btn_skill.text = "🔷 Навык Q (1 ОН) — Продвижение"
			btn_skill.disabled = battle_manager.skill_points < 1
			
			btn_skill_e.visible = true
			btn_skill_e.text = "🍸 Навык E (2 ОН) — Особый гость"
			btn_skill_e.disabled = battle_manager.skill_points < 2
		"rimes_ascension":
			btn_basic.text = "⚔ Базовая (+1 ОН)"
			btn_basic.disabled = false
			var paws := battle_manager.get_antimatter_paws_sprite()
			var has_paws := paws != null and paws.is_alive()
			if has_paws:
				btn_skill.text = "💫 Усил. Q (0 ОН) — Слияние"
			else:
				btn_skill.text = "💫 Навык Q (0 ОН) — 90% ХП"
			btn_skill.disabled = false
			var e_cost: int = 1 if has_paws else 2
			if has_paws:
				btn_skill_e.text = "🐾 Навык E (%d ОН) — Усиление" % e_cost
			else:
				btn_skill_e.text = "🐾 Навык E (%d ОН) — Призыв Лап" % e_cost
			btn_skill_e.disabled = battle_manager.skill_points < e_cost
		"lenskaya_sky_guardian":
			var is_enhanced: bool = unit.has_meta("lenskaya_enhanced_basic_turns") and int(unit.get_meta("lenskaya_enhanced_basic_turns", 0)) > 0
			btn_basic.visible = not is_enhanced
			btn_basic.disabled = is_enhanced
			btn_basic.text = "⚔ Базовая (+1 ОН)"
			btn_enhanced_basic.visible = is_enhanced
			btn_enhanced_basic.disabled = not is_enhanced
			btn_enhanced_basic.text = "🏹 Усиленная базовая (6 уд.)"
			
			btn_skill.text = "✨ Навык Q (1 ОН)"
			btn_skill.disabled = battle_manager.skill_points < 1
			
			var e1_free := unit.eidolon >= 1 and not unit.has_meta("lenskaya_e1_used")
			var e_cost := 1 if e1_free else 2
			btn_skill_e.text = "💥 Навык E (%d ОН)" % e_cost
			btn_skill_e.disabled = battle_manager.skill_points < e_cost
		"marina_sky_guardian":
			btn_basic.text = "⚔ Базовая (+1 ОН)"
			btn_skill.text = "🔗 Навык Q (1 ОН) — Связь"
			btn_skill_e.disabled = battle_manager.skill_points < 2
			var ego := battle_manager.get_ego_memosprite()
			if ego != null and ego.is_alive():
				btn_skill_e.text = "✨ Навык E (2 ОН) — Очищение"
			else:
				btn_skill_e.text = "🕊 Навык E (2 ОН) — Призыв Эго"
		"dotseva_sky_guardian":
			btn_basic.text = "⚔ Базовая (+1 ОН)"
			btn_skill.text = "✨ Навык Q (1 ОН) — Продвижение"
			btn_skill.disabled = battle_manager.skill_points < 1
			btn_skill_e.visible = true
			btn_skill_e.text = "🕊 Навык E (2 ОН) — Благословение"
			btn_skill_e.disabled = battle_manager.skill_points < 2
		SaraAbilities.ID:
			btn_basic.text = "⚔ Базовая"
			btn_skill.text = "🔷 Навык Q (1 ОН)"
			btn_skill_e.text = "🔹 Навык E (2 ОН)"
		ArseniyAbilities.ID:
			btn_enhanced_basic.visible = false
			if in_new_dev:
				btn_basic.text = "⚔ Усил. Базовая (+1 ОН)"
				btn_skill.text = "🔷 Усил. Q (1 ОН)"
			else:
				btn_basic.text = "⚔ Базовая (60%, +1 ОН)"
				if q_free:
					btn_skill.text = "🔷 Q — 3 врага (беспл.)"
				else:
					btn_skill.text = "🔷 Q (1 ОН) — 3 врага"
			btn_skill_e.text = "🔹 E (2 ОН) — Нов. разраб."
		MarinaAbilities.ID:
			btn_basic.text = "⚔ Базовая"
			btn_skill.text = "🔷 Навык Q (1 ОН)"
			btn_skill_e.text = "🔹 Навык E (2 ОН)"
		PusenkovAbilities.ID:
			var counter: int = int(unit.get_meta("basic_counter", 0))
			if counter >= 3:
				btn_basic.text = "⚔ Усил. Базовая (310%)"
			else:
				btn_basic.text = "⚔ Базовая %d/3" % [counter + 1]
			btn_skill.text = "🔷 Навык Q (1 ОН)"
			btn_skill_e.text = "🔹 Навык E (2 ОН)"
		KaoriAbilities.ID:
			var conc: bool = unit.get_meta("weakness_concentration", false)
			
			if conc:
				btn_basic.text = "⚔ Усил. Базовая"
			else:
				btn_basic.text = "⚔ Базовая"
				
			btn_skill.text = "🔷 Навык Q (1 ОН)"
			btn_skill_e.text = "🔹 Навык E (2 ОН)"
			btn_skill_e.disabled = battle_manager.skill_points < 2
			
			var shuriken_target = null
			if unit.has_meta("e_shuriken_target"):
				shuriken_target = unit.get_meta("e_shuriken_target")
				
			if shuriken_target and shuriken_target.is_alive():
				btn_skill_e.text = "🔹 Усил. Навык E (0 ОН)"
				btn_skill_e.disabled = false 
		ShojiAbilities.ID:
			btn_basic.text = "⚔ Базовая"
			btn_skill.text = "🔷 Навык Q (1 ОН)"
			btn_skill_e.text = "🔹 Навык E (1 ОН)"
			btn_skill_e.disabled = battle_manager.skill_points < 1
		"dasha":
			var in_dance: bool = unit.get_meta("circle_dance", false)
			var in_overload: bool = int(unit.get_meta("overload_turns", 0)) > 0
			
			if in_dance:
				btn_basic.text = "⚔ Усил. Базовая"
			else:
				btn_basic.text = "⚔ Базовая"
				
			var q_cost := " (0 ОН)" if in_overload else " (1 ОН)"
			btn_skill.text = "🔷 Навык Q" + q_cost if in_dance else "🔒 Навык Q (Нужен Танец)"
			btn_skill.disabled = not in_dance or (not in_overload and battle_manager.skill_points < 1)
			
			if in_dance:
				btn_skill_e.text = "🔒 Навык E (Активен)"
				btn_skill_e.disabled = true
			else:
				btn_skill_e.text = "🔹 Навык E (2 ОН)"
				btn_skill_e.disabled = battle_manager.skill_points < 2
		"danill":
			btn_basic.text = "⚔ Базовая"
			btn_skill.text = "🔷 Навык Q (1 ОН)"
			btn_skill_e.text = "🔹 Навык E (2 ОН)"
			btn_skill_e.disabled = battle_manager.skill_points < 2
		# НОВАЯ МЕХАНИКА: Настройка подписей кнопок действий Вики
		"vika":
			btn_basic.text = "⚔ Базовая (50% СА)"
			btn_skill.text = "🔷 Навык Q (1 ОН)"
			btn_skill_e.text = "🔹 Навык E (2 ОН)"
			btn_skill_e.disabled = battle_manager.skill_points < 2
		"dotseva":
			var in_fog := int(unit.get_meta("dotseva_fog_turns", 0)) > 0
			var stacks := int(unit.get_meta("dotseva_calibration_stacks", 0))
			
			if in_fog:
				btn_basic.text = "⚔ Усил. Базовая (Калибр.)"
				btn_skill.text = "🔷 Усил. Q (1 ОН)"
				btn_skill.disabled = battle_manager.skill_points < 1
				
				if unit.eidolon >= 6:
					btn_skill_e.text = "🔹 Е6 Навык E (1 ОН)"
				else:
					btn_skill_e.text = "🔹 Усил. Навык E (1 ОН)"
				btn_skill_e.disabled = battle_manager.skill_points < 1
			else:
				btn_basic.text = "⚔ Базовая (110% СА)"
				btn_skill.text = "🔷 Навык Q (1 ОН) — Сплэш"
				btn_skill.disabled = battle_manager.skill_points < 1
				btn_skill_e.text = "🔹 Навык E (2 ОН) — Калибр."
				btn_skill_e.disabled = battle_manager.skill_points < 2
		"milena":
			btn_basic.text = "⚔ Базовая (Срез защиты)"
			btn_skill.text = "🔷 Навык Q (1 ОН) — Слияние"
			btn_skill_e.text = "🔹 Навык E (2 ОН) — Обертон"
			btn_skill_e.disabled = battle_manager.skill_points < 2
		"naama": # <--- ДОБАВИТЬ ЭТО ДЛЯ НААМЫ (включая проверку бесплатного E4)
			btn_basic.text = "⚔ Базовая (80% СА)"
			btn_skill.text = "🔷 Навык Q (1 ОН) — Сплэш"
			btn_skill_e.text = "🔹 Навык E (2 ОН) — Слабость"
			if unit.get_meta("naama_e4_free_skill", false):
				btn_skill_e.text = "🔹 Навык E (0 ОН) [БЕСПЛАТНО]"
				btn_skill_e.disabled = false
			else:
				btn_skill_e.disabled = battle_manager.skill_points < 2
		"lenskaya": # <--- ДОБАВИТЬ ЭТО ДЛЯ ЛЕНСКОЙ (смена текста в Жале и расход 1 ОН)
			var in_stinger: bool = int(unit.get_meta("lenskaya_stinger_turns", 0)) > 0
			if in_stinger:
				btn_basic.text = "⚔ Усил. Базовая (Сплэш)"
				btn_skill.text = "🔷 Усил. Навык Q (1 ОН)"
			else:
				btn_basic.text = "⚔ Базовая (110% СА)"
				btn_skill.text = "🔷 Навык Q (1 ОН) — АоЕ"
				
			btn_skill_e.text = "🔹 Навык E (1 ОН) — Взрыв"
			btn_skill.disabled = battle_manager.skill_points < 1
			btn_skill_e.disabled = battle_manager.skill_points < 1
		"rimes":
			var in_isolation := unit.has_meta("rimes_isolation_target")
			var is_enhanced_basic := in_isolation or unit.eidolon >= 4
			
			if is_enhanced_basic:
				btn_basic.text = "⚔ Усил. Базовая (270% СА)"
			else:
				btn_basic.text = "⚔ Базовая (160% СА)"
				
			if in_isolation:
				btn_skill.text = "🔷 Усил. Q (1 ОН) — Дебафф"
			else:
				btn_skill.text = "🔷 Навык Q (1 ОН) — Казнь"
				
			var other_allies_alive := false
			for ally in battle_manager.allies:
				if ally.is_alive() and ally != unit:
					other_allies_alive = true
					break
				
			btn_skill_e.text = "🔹 Навык E (2 ОН) — Изоляция"
			btn_skill.disabled = battle_manager.skill_points < 1
			btn_skill_e.disabled = battle_manager.skill_points < 2
			
			if in_isolation:
				btn_skill_e.text = "🔒 Изоляция (Активна)"
				btn_skill_e.disabled = true
			if other_allies_alive == false:
				btn_skill_e.text = "🔒 Изоляция (Недоступно)"
				btn_skill_e.disabled = true
		"isaac":
			var stacks := int(unit.get_meta("isaac_theory_stacks", 0))
			var has_enhanced_q := stacks >= 8
			
			if has_enhanced_q:
				var sp_cost_q := " (0 ОН)" if unit.eidolon >= 2 else " (1 ОН)"
				btn_basic.text = "⚔ Базовая (70% СА)"
				btn_skill.text = "🔷 Усил. Q" + sp_cost_q
				btn_skill.disabled = not (unit.eidolon >= 2 or battle_manager.skill_points >= 1)
			else:
				btn_basic.text = "⚔ Базовая (70% СА)"
				btn_skill.text = "🔷 Навык Q (1 ОН) — АоЕ"
				btn_skill.disabled = battle_manager.skill_points < 1
				
			btn_skill_e.text = "🔹 Навык E (2 ОН) — Криты"
			btn_skill_e.disabled = battle_manager.skill_points < 2
		"keloist":
			btn_basic.text = "⚔ Базовая (90% СА)"
			btn_skill.text = "🔷 Навык Q (1 ОН) — АоЕ"
			btn_skill_e.text = "🔹 Навык E (2 ОН) — Ортощит"
			btn_skill.disabled = battle_manager.skill_points < 1
			
			# Проверка наличия живых напарников для кнопки E
			var other_allies_alive := false
			for ally in battle_manager.allies:
				if ally.is_alive() and ally != unit:
					other_allies_alive = true
					break
			btn_skill_e.disabled = battle_manager.skill_points < 2 or not other_allies_alive
		"musienko":
			var in_anni := unit.has_meta("musienko_annihilation_active")
			btn_basic.text = "⚔ Усил. Базовая (ХП)" if in_anni else "⚔ Базовая (120% ХП)"
			
			if in_anni:
				btn_skill.text = "🔷 Усил. Q (1 ОН) — Срез"
				btn_skill_e.text = "🔒 Навык E (Блокирован)"
				btn_skill_e.disabled = true
			else:
				btn_skill.text = "🔷 Навык Q (1 ОН)"
				btn_skill_e.text = "🔹 Навык E (2 ОН) — Аннигил."
				btn_skill_e.disabled = battle_manager.skill_points < 2
		"joan": # ДОБАВЛЕНО: Подписи для кнопок действий Жоана
			btn_basic.text = "⚔ Базовая (100% СА)"
			btn_skill.text = "🔷 Навык Q (1 ОН) — Одиночная атака"
			btn_skill_e.text = "🔹 Навык E (2 ОН) — Ослабление"
			btn_skill_e.disabled = battle_manager.skill_points < 2
		"jeff":
			btn_basic.text = "⚔ Базовая (100% СА)"
			btn_skill.text = "🔷 Навык Q (1 ОН) — Восстановление"
			btn_skill_e.text = "🔹 Навык E (2 ОН) — Ослабление"
			btn_skill_e.disabled = battle_manager.skill_points < 2
		"valramors":
			var e6_active := unit.eidolon >= 6
			btn_basic.text = "⚔ Базовая (120% СА)"
			btn_skill.text = "🔷 Навык Q (1 ОН) — " + ("АоЕ Срез" if e6_active else "Срез защиты")
			btn_skill_e.text = "🔹 Навык E (1 ОН) — Порча"
			btn_skill_e.disabled = battle_manager.skill_points < 1
		"joan_spirit":
			var in_spirit: bool = bool(unit.get_meta("joan_spirit_form", false))
			var regrets: int = int(unit.get_meta("joan_regret", 0))
			var e_cost: int = 3 if unit.eidolon >= 1 else 4
			
			if in_spirit:
				# Базовая атака полностью исчезает
				btn_basic.visible = false
				btn_basic.disabled = true
				
				# Открыта усиленная базовая атака с надписью +2 Сожал.
				btn_enhanced_basic.visible = true
				btn_enhanced_basic.disabled = false
				btn_enhanced_basic.text = "⚔ Усил. Базовая (+2 Сожал.)"
				
				btn_skill.text = "🔷 Навык Q (0 ОН)"
				btn_skill.disabled = false
				
				btn_skill_e.text = "🔹 Навык E (%d Сожал.)" % e_cost
				btn_skill_e.disabled = regrets < e_cost
			else:
				# До формы духа базовая видна как авто-ход
				btn_basic.visible = true
				btn_basic.text = "🔒 Авто-ход (Талант)"
				btn_basic.disabled = true
				btn_enhanced_basic.visible = false
				
				btn_skill.text = "🔒 Навык Q (Нужна Форма духа)"
				btn_skill.disabled = true
				btn_skill_e.text = "🔒 Навык E (Нужна Форма духа)"
				btn_skill_e.disabled = true
		"isaac_admin":
			var in_hacked := int(unit.get_meta("isaac_hacked_turns", 0)) > 0
			var vectors: int = battle_manager.get_console_vectors()
			var e_unlocked: bool = bool(unit.get_meta("isaac_admin_e_unlocked", false)) or vectors >= 50
			
			if in_hacked:
				btn_basic.visible = false
				btn_enhanced_basic.visible = true
				btn_enhanced_basic.disabled = false
				btn_enhanced_basic.text = "⚔ Бинарная Базовая"
				btn_skill.text = "🔷 Усил. Q (1 ОН) — Бинарн."
			else:
				btn_basic.visible = true
				btn_basic.disabled = false
				btn_basic.text = "⚔ Базовая (100% СА)"
				btn_enhanced_basic.visible = false
				btn_skill.text = "🔷 Навык Q (1 ОН) — Векторы"
				
			btn_skill.disabled = battle_manager.skill_points < 1
			
			# ИСПРАВЛЕНО: Кнопка Навыка Е гарантированно видна!
			btn_skill_e.visible = true
			if e_unlocked:
				btn_skill_e.text = "🔹 Навык E (1 ОН)"
				btn_skill_e.disabled = battle_manager.skill_points < 1
			else:
				btn_skill_e.text = "🔒 Навык E (50 Векторов)"
				btn_skill_e.disabled = true
		"sara_admin":
			btn_basic.visible = true
			btn_basic.disabled = false
			btn_basic.text = "⚔ Базовая (Физ. 70% СА)"
			btn_enhanced_basic.visible = false
			
			btn_skill.text = "🔷 Навык Q (1 ОН) — Зона"
			btn_skill.disabled = battle_manager.skill_points < 1
			
			var vectors := battle_manager.get_console_vectors()
			# ИСПРАВЛЕНО: Навык Е разблокируется навсегда, ориентируясь на маркер!
			var e_unlocked: bool = bool(unit.get_meta("sara_admin_e_unlocked", false)) or vectors >= 30
			
			btn_skill_e.visible = true
			if e_unlocked:
				btn_skill_e.text = "🔹 Навык E (1 ОН) — Бинарн."
				btn_skill_e.disabled = battle_manager.skill_points < 1
			else:
				btn_skill_e.text = "🔒 Навык E (30 Векторов)"
				btn_skill_e.disabled = true
		"arseniy_admin":
			btn_basic.visible = true
			btn_basic.disabled = false
			btn_basic.text = "⚔ Базовая (Квант. 70% СА)"
			btn_enhanced_basic.visible = false
			
			btn_skill.text = "🔷 Навык Q (1 ОН) — Срез ЗАЩ"
			btn_skill.disabled = battle_manager.skill_points < 1
			
			var vectors := battle_manager.get_console_vectors()
			var e_unlocked: bool = bool(unit.get_meta("arseniy_admin_e_unlocked", false)) or vectors >= 40
			
			btn_skill_e.visible = true
			if e_unlocked:
				btn_skill_e.text = "🔹 Навык E (2 ОН) — Бинарн."
				btn_skill_e.disabled = battle_manager.skill_points < 2
			else:
				btn_skill_e.text = "🔒 Навык E (40 Векторов)"
				btn_skill_e.disabled = true
		"dasha_admin":
			btn_basic.visible = true
			btn_basic.disabled = false
			btn_basic.text = "⚔ Базовая (Защита 50%)"
			btn_enhanced_basic.visible = false
			
			btn_skill.text = "🔷 Навык Q (1 ОН) — Сброс"
			btn_skill.disabled = battle_manager.skill_points < 1
			
			var vectors := battle_manager.get_console_vectors()
			var e_unlocked: bool = bool(unit.get_meta("dasha_admin_e_unlocked", false)) or vectors >= 80
			
			btn_skill_e.visible = true
			if e_unlocked:
				btn_skill_e.text = "🔹 Навык E (2 ОН) — Щит"
				btn_skill_e.disabled = battle_manager.skill_points < 2
			else:
				btn_skill_e.text = "🔒 Навык E (80 Векторов)"
				btn_skill_e.disabled = true
		"matvey_admin":
			btn_basic.text = "⚔ Базовая (80% ХП)"
			btn_basic.disabled = false
			btn_skill.text = "🔷 Навык Q (-20% ХП)"
			btn_skill.disabled = false
			var vectors_ma := battle_manager.get_console_vectors()
			var e_unlocked_ma: bool = bool(unit.get_meta("matvey_admin_e_unlocked", false)) or vectors_ma >= 50
			btn_skill_e.visible = true
			if e_unlocked_ma:
				btn_skill_e.text = "🔹 Навык E (2 ОН) — Призыв"
				btn_skill_e.disabled = battle_manager.skill_points < 2
			else:
				btn_skill_e.text = "🔒 Навык E (50 Векторов)"
				btn_skill_e.disabled = true
		"lenskaya_admin":
			btn_basic.text = "⚔ Базовая (60% ХП)"
			btn_basic.disabled = false
			btn_skill.text = "🔷 Навык Q (-5% ХП)"
			btn_skill.disabled = false
			var vectors_la := battle_manager.get_console_vectors()
			var e_unlocked_la: bool = bool(unit.get_meta("lenskaya_admin_e_unlocked", false)) or vectors_la >= 140
			btn_skill_e.visible = true
			if e_unlocked_la:
				btn_skill_e.text = "🔹 Навык E (2 ОН) — ХП+20%"
				btn_skill_e.disabled = battle_manager.skill_points < 2
			else:
				btn_skill_e.text = "🔒 Навык E (140 Векторов)"
				btn_skill_e.disabled = true
		"rimes_admin":
			btn_basic.text = "⚔ Базовая (50% ХП)"
			btn_basic.disabled = false
			btn_skill.text = "🔷 Навык Q (-20% ХП)"
			btn_skill.disabled = false
			var vectors_ra := battle_manager.get_console_vectors()
			var e_unlocked_ra: bool = bool(unit.get_meta("rimes_admin_e_unlocked", false)) or vectors_ra >= 55
			btn_skill_e.visible = true
			if e_unlocked_ra:
				btn_skill_e.text = "🔹 Навык E (1 ОН) — Призыв"
				btn_skill_e.disabled = battle_manager.skill_points < 1
			else:
				btn_skill_e.text = "🔒 Навык E (55 Векторов)"
				btn_skill_e.disabled = true
		"shoji_swan":
			var stance: String = battle_manager.get_shoji_swan_stance()
			var is_enhanced: bool = bool(unit.get_meta("shoji_swan_enhanced_basic", false))
			var vectors: int = battle_manager.get_console_vectors()
			var e_unlocked: bool = bool(unit.get_meta("shoji_swan_e_unlocked", false)) or vectors >= 20
			var q_cd: int = int(unit.get_meta("shoji_swan_q_cooldown_turns", 0))

			if is_enhanced:
				btn_basic.visible = false
				btn_enhanced_basic.visible = true
				btn_enhanced_basic.disabled = false
				btn_enhanced_basic.text = "⚔ Усил. Базовая (125%/35%)"
			else:
				btn_basic.visible = true
				btn_basic.disabled = false
				btn_basic.text = "⚔ Базовая (95% СА)"
				btn_enhanced_basic.visible = false

			if stance == "virus":
				btn_skill.text = "🔷 Навык Q (1 ОН) — Взрыв"
				btn_skill.disabled = battle_manager.skill_points < 1
			else:
				if q_cd > 0:
					btn_skill.text = "🔒 Навык Q (Перезарядка: %d)" % q_cd
					btn_skill.disabled = true
				else:
					btn_skill.text = "🔷 Навык Q (1 ОН) — Задержка"
					btn_skill.disabled = battle_manager.skill_points < 1

			btn_skill_e.visible = true
			if e_unlocked:
				btn_skill_e.text = "🔹 Навык E (1 ОН) — Детонация"
				btn_skill_e.disabled = battle_manager.skill_points < 1
			else:
				btn_skill_e.text = "🔒 Навык E (20 Векторов)"
				btn_skill_e.disabled = true
		"katarina":
			btn_basic.visible = true
			btn_basic.disabled = false
			btn_basic.text = "⚔ Базовая (90% СА)"
			btn_enhanced_basic.visible = false
			btn_skill.text = "🔷 Навык Q (1 ОН) — Физ. Уязв."
			btn_skill.disabled = battle_manager.skill_points < 1
			var mem_turns := int(unit.get_meta("katarina_just_a_memory_turns", 0))
			if mem_turns > 0:
				btn_skill_e.text = "🔹 Воспоминание (%d)" % mem_turns
			else:
				btn_skill_e.text = "🔹 Навык E (2 ОН) — Иммунитет"
			btn_skill_e.disabled = battle_manager.skill_points < 2
		"dotseva_crimson_tears":
			btn_basic.visible = true
			btn_basic.disabled = false
			btn_basic.text = "⚔ Базовая (80% СА)"
			btn_enhanced_basic.visible = false
			var zone_active: bool = bool(unit.get_meta("doceva_tears_zone_active", false))
			if zone_active:
				btn_skill.text = "🔷 Усил. Q (0 ОН) — Взрыв"
				btn_skill.disabled = false
			else:
				btn_skill.text = "🔷 Навык Q (1 ОН) — AoE"
				btn_skill.disabled = battle_manager.skill_points < 1
			if zone_active:
				var z_turns: int = int(unit.get_meta("doceva_tears_zone_turns", 0))
				btn_skill_e.text = "🔹 Зона активна (%d)" % z_turns
			else:
				btn_skill_e.text = "🔹 Навык E (2 ОН) — Зона"
			btn_skill_e.disabled = battle_manager.skill_points < 2
		"lenskaya_antimatter":
			var stance: String = String(unit.get_meta("lenskaya_am_stance", "none"))
			var x_val: int = battle_manager.get_xaeroh()
			var in_stance: bool = stance in ["keeper", "warrior"]
			
			if in_stance:
				btn_basic.visible = false
				btn_basic.disabled = true
				btn_enhanced_basic.visible = true
				btn_enhanced_basic.disabled = false
				btn_enhanced_basic.text = "💥 Усиленная атака (120% СА)"
			else:
				btn_basic.visible = true
				btn_basic.disabled = false
				btn_basic.text = "⚔ Базовая (100% СА)"
				btn_enhanced_basic.visible = false
				btn_enhanced_basic.disabled = true
				
			btn_skill_e.visible = true
			match stance:
				"none":
					btn_skill.text = "🔷 Навык Q (1 ОН)"
					btn_skill.disabled = battle_manager.skill_points < 1
					btn_skill_e.text = "🔹 Навык E (2 ОН)"
					btn_skill_e.disabled = battle_manager.skill_points < 2
				"keeper":
					btn_skill.text = "🔷 Навык Q (30 Xaeroh)"
					btn_skill.disabled = x_val < 30
					if x_val < 30:
						btn_skill_e.text = "♻ Сброс (+25 Энерг., 100% AV)"
						btn_skill_e.disabled = false
					else:
						btn_skill_e.text = "🔹 Навык E (60 Xaeroh)"
						btn_skill_e.disabled = x_val < 60
				"warrior":
					var in_inv := bool(unit.get_meta("lenskaya_am_in_inverted", false))
					if in_inv:
						btn_skill.text = "🔷 Навык Q (В изнанке, 30 Xaeroh)"
					else:
						btn_skill.text = "🔷 Навык Q (30 Xaeroh)"
					btn_skill.disabled = x_val < 30
					if x_val < 30:
						btn_skill_e.text = "♻ Сброс (+25 Энерг., 100% AV)"
						btn_skill_e.disabled = false
					else:
						btn_skill_e.text = "🔹 Навык E (60 Xaeroh)"
						btn_skill_e.disabled = x_val < 60 or in_inv
		"velzebul":
			var in_offering: bool = bool(unit.get_meta("velzebul_in_offering", false))
			var hearts: int = int(unit.get_meta("velzebul_sinful_hearts", 0))
			var is_e_enhanced: bool = bool(unit.get_meta("velzebul_e_enhanced", false)) or hearts >= 4
			
			if in_offering:
				btn_basic.visible = false
				btn_basic.disabled = true
				btn_enhanced_basic.visible = true
				btn_enhanced_basic.disabled = false
				btn_enhanced_basic.text = "💥 Усил. Базовая (190% СА, 0 ОН)"
				
				btn_skill_e.visible = true
				btn_skill_e.text = "🔹 Подношение (%d/4 сердец)" % hearts
				btn_skill_e.disabled = true
			else:
				btn_basic.visible = true
				btn_basic.disabled = false
				btn_basic.text = "⚔ Базовая (100% СА, +1 ОН)"
				btn_enhanced_basic.visible = false
				btn_enhanced_basic.disabled = true
				
				btn_skill_e.visible = true
				if is_e_enhanced:
					btn_skill_e.text = "🔹 Усил. Навык E (1 ОН) — Печать"
					btn_skill_e.disabled = battle_manager.skill_points < 1
				else:
					btn_skill_e.text = "🔹 Навык E (2 ОН) — Подношение"
					btn_skill_e.disabled = battle_manager.skill_points < 2
					
			btn_skill.text = "🔷 Навык Q (1 ОН) — Рой (+15 Зеро)"
			btn_skill.disabled = battle_manager.skill_points < 1
		_:
			btn_basic.text = "⚔ Базовая"
			btn_skill.text = "🔷 Навык Q"
			btn_skill_e.text = "🔹 Навык E"

	vbox_basic.visible = btn_basic.visible or btn_enhanced_basic.visible
	vbox_skill_q.visible = btn_skill.visible
	vbox_skill_e.visible = btn_skill_e.visible

	if LevelManager.is_tutorial and LevelManager.current_level_id == "level_1":
		match LevelManager.tut_step:
			2:
				btn_basic.disabled = false
				btn_skill.disabled = true
				btn_skill_e.disabled = true
				btn_ult.disabled = true
			6:
				btn_basic.disabled = true
				btn_skill.disabled = false
				btn_skill_e.disabled = true
				btn_ult.disabled = true
			8:
				btn_basic.disabled = true
				btn_skill.disabled = true
				btn_skill_e.disabled = false
				btn_ult.disabled = true
			_:
				if LevelManager.tut_step < 13:
					btn_basic.disabled = true
					btn_skill.disabled = true
					btn_skill_e.disabled = true
					btn_ult.disabled = true

func _on_turn_ended(_unit: CombatUnit) -> void:
	_multi_targets.clear()
	_is_ally_turn_active = false
	_targeting_allies = false
	_set_target_buttons_visible(false, false)
	_reset_active_unit_visual(_unit)
	_hide_skill_tooltip()
	_selected_target_unit = null
	_update_targeting_visuals()
	if is_instance_valid(_unit) and _unit.has_meta("has_supernova_crater"):
		_unit.remove_meta("has_supernova_crater")
		if _unit_panels.has(_unit) and is_instance_valid(_unit_panels[_unit]):
			var p: PanelContainer = _unit_panels[_unit]
			var decal = p.get_node_or_null("SupernovaCraterDecal")
			if decal != null and is_instance_valid(decal):
				if decal.has_method("fade_out_and_remove"):
					decal.fade_out_and_remove()
				else:
					decal.queue_free()
	if battle_manager != null and battle_manager.battle_mode.begins_with("pure_fiction_"):
		_reconcile_enemy_panels()

	for u in _unit_panels:
		_refresh_unit_panel(u)
	_refresh_action_bar()
	_refresh_graphs_panel()
	_check_update_spirit_form_vfx()
	_check_update_doceva_zone_vfx()
	_check_update_olymp_zone_vfx()
	LevelManager.on_turn_ended(_unit, self)

func _on_sp_changed(points: int) -> void:
	skill_points_label.text = "ОН: %d / %d" % [points, CombatConstants.MAX_SKILL_POINTS]
	for child in skill_points_pips.get_children():
		skill_points_pips.remove_child(child)
		child.queue_free()
	for i in range(CombatConstants.MAX_SKILL_POINTS):
		var pip := Label.new()
		if i < points:
			pip.text = "◆"
			pip.add_theme_color_override("font_color", Color(0.2, 0.9, 1.0))
		else:
			pip.text = "◇"
			pip.add_theme_color_override("font_color", Color(0.35, 0.45, 0.55, 0.6))
		pip.add_theme_font_size_override("font_size", 16)
		skill_points_pips.add_child(pip)

	if battle_manager.current_unit and battle_manager.current_unit.is_ally:
		_update_action_buttons(battle_manager.current_unit)

func _on_arya_changed(active: bool, remaining: float) -> void:
	if active:
		arya_label.show()
		arya_label.text = "Аря: %.0f ИД (смерть заблокирована)" % remaining
	else:
		arya_label.hide()

func _on_log(message: String) -> void:
	log_list.append_text(message + "\n")

func _is_group_action(unit: CombatUnit, action_key: String) -> bool:
	if unit == null or battle_manager == null:
		return false
	var act_type: String = battle_manager.get_action_type(unit, action_key)
	return act_type == "group"

func _start_group_targeting(action_key: String) -> void:
	_target_mode = "group_" + action_key
	_selecting_target = true
	_set_target_buttons_visible(true, false)
	_selected_target_unit = null
	_multi_targets.clear()
	_update_targeting_visuals()
	var act_name: String = "Навыка Q" if action_key == "skill" else ("Навыка E" if action_key == "skill_e" else "Базовой атаки")
	_on_log("[Групповая атака %s заденет всех противников. Нажмите снова, Enter или Пробел для подтверждения]" % act_name)

func _confirm_group_action() -> void:
	if not _selecting_target or not _target_mode.begins_with("group_"):
		return
	var mode := _target_mode
	_selecting_target = false
	_set_target_buttons_visible(false, false)
	_target_mode = ""
	_update_targeting_visuals()
	var act_u := battle_manager.current_unit
	match mode:
		"group_skill":
			LevelManager.on_action_pressed("skill_q_target_selected", self)
			battle_manager.player_skill(null)
			LevelManager.on_action_used("skill_q", act_u, self)
		"group_skill_e":
			LevelManager.on_action_pressed("skill_e_target_selected", self)
			battle_manager.player_skill_e(null)
			LevelManager.on_action_used("skill_e", act_u, self)
		"group_basic":
			LevelManager.on_action_pressed("basic_target_selected", self)
			battle_manager.player_basic_attack(null)
			LevelManager.on_action_used("basic", act_u, self)
		"group_enhanced_basic":
			LevelManager.on_action_pressed("enhanced_basic_target_selected", self)
			battle_manager.player_enhanced_basic(null)
			LevelManager.on_action_used("enhanced_basic", act_u, self)

func _is_self_action(unit: CombatUnit, action_key: String) -> bool:
	if unit == null or battle_manager == null:
		return false
	match action_key:
		"skill", "skill_q":
			if unit.id in ["milena", "kaori", "sara_admin", "dasha_admin", "sicir"]:
				return true
			var act_type := battle_manager.get_action_type(unit, "skill_q")
			return act_type == "self_buff"
		"skill_e":
			if unit.id == "rimes":
				return false
			if unit.id == "velzebul":
				var is_enh: bool = bool(unit.get_meta("velzebul_e_enhanced", false))
				return not is_enh
			if unit.id in ["arseniy", "dasha", "danill", "vika", "milena", "musienko", "rimes_ascension", "dasha_admin", "katarina", "marina_sky_guardian", "kaori_sky_guardian", "pusenkov_sky_guardian", "dotseva_sky_guardian", "matvey_sky_guardian", "lenskaya_admin"]:
				return true
			if unit.id == "lenskaya_antimatter":
				var stance: String = String(unit.get_meta("lenskaya_am_stance", "none"))
				return stance != "none"
			var act_type := battle_manager.get_action_type(unit, "skill_e")
			return act_type == "self_buff"
	return false

func _start_self_targeting(action_key: String) -> void:
	var unit := battle_manager.current_unit
	if unit == null or not unit.is_alive():
		return
	_target_mode = "self_" + action_key
	_selecting_target = true
	_selected_target_unit = unit
	_multi_targets.clear()
	_set_target_buttons_visible(false, true)
	_update_targeting_visuals()
	var act_name: String = "Навыка Q" if action_key == "skill" else "Навыка E"
	_on_log("[Усиление %s для %s. Нажмите снова, Enter или Пробел для подтверждения]" % [act_name, unit.display_name])

func _confirm_self_action() -> void:
	if not _selecting_target or not _target_mode.begins_with("self_"):
		return
	var mode := _target_mode
	_selecting_target = false
	_set_target_buttons_visible(false, false)
	_target_mode = ""
	var target_unit := _selected_target_unit if _selected_target_unit != null else battle_manager.current_unit
	_selected_target_unit = null
	_update_targeting_visuals()
	var act_u := battle_manager.current_unit
	match mode:
		"self_skill":
			LevelManager.on_action_pressed("skill_q_target_selected", self)
			battle_manager.player_skill(target_unit)
			LevelManager.on_action_used("skill_q", act_u, self)
		"self_skill_e":
			LevelManager.on_action_pressed("skill_e_target_selected", self)
			battle_manager.player_skill_e(target_unit)
			LevelManager.on_action_used("skill_e", act_u, self)

func _on_basic_pressed() -> void:
	if _selecting_target and _target_mode == "group_basic":
		_confirm_group_action()
		return
	LevelManager.on_action_pressed("basic", self)
	var unit := battle_manager.current_unit
	if unit != null and _is_group_action(unit, "basic"):
		_start_group_targeting("basic")
		return
	_multi_targets.clear()
	_target_mode = "basic"
	_selecting_target = true
	_set_target_buttons_visible(true, false)
	var living := battle_manager.get_living_enemies()
	if _selected_target_unit == null or not _selected_target_unit.is_alive() or _selected_target_unit.is_ally:
		if not living.is_empty():
			_selected_target_unit = _pick_highest_priority_target(living)
	_update_targeting_visuals()
	_update_all_card_modulates(true)
	_on_log("[Выберите противника для базовой атаки]")

func _on_enhanced_basic_pressed() -> void:
	LevelManager.on_action_pressed("enhanced_basic", self)
	_multi_targets.clear()
	if battle_manager.current_unit.id == "joan_spirit":
		battle_manager.set_meta("joan_spirit_enhanced_basic_selected", true)
		_target_mode = "basic"
		_selecting_target = true
		_set_target_buttons_visible(true, false)
		_on_log("[Выберите врага для Усиленной базовой атаки (нанесет урон и соседям)]")
		return
	if battle_manager.current_unit.id == "isaac_admin":
		_target_mode = "enhanced_basic"
		_selecting_target = true
		_set_target_buttons_visible(true, false)
		_on_log("[Выберите противника для Усиленной Бинарной базовой атаки]")
		return
	if battle_manager.current_unit.id == "shoji_swan":
		_target_mode = "enhanced_basic"
		_selecting_target = true
		_set_target_buttons_visible(true, false)
		_on_log("[Выберите противника для Усиленной базовой атаки Сёдзи (соседи получат 40% СА)]")
		return
	if battle_manager.current_unit.id == "sicir":
		_target_mode = "enhanced_basic"
		_selecting_target = true
		_set_target_buttons_visible(true, false)
		_on_log("[Выберите противника для Усиленной базовой атаки Сицир (соседи получат урон автоматически)]")
		return
	if battle_manager.current_unit.id == "sara_harbinger":
		_target_mode = "enhanced_basic"
		_selecting_target = true
		_set_target_buttons_visible(true, false)
		_on_log("[Выберите противника для Усиленной базовой атаки Сары (235% СА цели и соседям)]")
		return
	if battle_manager.current_unit.id == "satomi":
		var s_step := int(battle_manager.current_unit.get_meta("satomi_burst_hit_step", 0))
		if s_step == 2:
			if _selecting_target and _target_mode == "group_enhanced_basic":
				_confirm_group_action()
			else:
				_start_group_targeting("enhanced_basic")
		else:
			_target_mode = "enhanced_basic"
			_selecting_target = true
			_set_target_buttons_visible(true, false)
			_on_log("[Выберите цель для «Пылающей гордыни» Сатоми — Удар %d/3]" % (s_step + 1))
		return
	if battle_manager.current_unit.id == "jeff_light_devourer":
		_target_mode = "enhanced_basic"
		_selecting_target = true
		_set_target_buttons_visible(true, false)
		_on_log("[Выберите цель для Усиленной взрывной атаки Джеффа • Пожирателя света (160%/50% СА, +30% пробития)]")
		return
	if battle_manager.current_unit.id == "musienko_light_devourer":
		_target_mode = "enhanced_basic"
		_selecting_target = true
		_set_target_buttons_visible(true, false)
		_on_log("[Выберите цель для Усиленной базовой атаки Мусиенко • Пожирателя света (150%/80% СА, +10 Зеро)]")
		return
	_target_mode = "enhanced_basic"
	_selecting_target = true
	_set_target_buttons_visible(true, false)
	_on_log("[Выберите противника для услиленной атаки]")

func _start_team_heal_targeting() -> void:
	_target_mode = "team_heal_q"
	_selecting_target = true
	_selected_target_unit = null
	_multi_targets.clear()
	_set_target_buttons_visible(false, true)
	_update_targeting_visuals()
	_update_all_card_modulates(true)
	_on_log("[Восстановление команды Навыком Q заденет всех союзников. Нажмите Q ещё раз, на любого союзника, Enter или Пробел для подтверждения]")

func _confirm_team_heal_action() -> void:
	if not _selecting_target or _target_mode != "team_heal_q":
		return
	_selecting_target = false
	_set_target_buttons_visible(false, false)
	_target_mode = ""
	_multi_targets.clear()
	_update_targeting_visuals()
	_update_all_card_modulates(true)
	var act_u := battle_manager.current_unit
	LevelManager.on_action_pressed("skill_q_target_selected", self)
	battle_manager.player_skill(null)
	LevelManager.on_action_used("skill_q", act_u, self)
func _start_team_support_e_targeting() -> void:
	_target_mode = "team_support_e"
	_selecting_target = true
	_selected_target_unit = null
	_multi_targets.clear()
	_set_target_buttons_visible(false, true)
	_update_targeting_visuals()
	_update_all_card_modulates(true)
	_on_log("[Навык E заденет всех союзников (снятие 1 ослабления + 40% ИД). Нажмите E ещё раз, на любого союзника, Enter или Пробел для подтверждения]")

func _confirm_team_support_e_action() -> void:
	if not _selecting_target or _target_mode != "team_support_e":
		return
	_selecting_target = false
	_set_target_buttons_visible(false, false)
	_target_mode = ""
	_multi_targets.clear()
	_update_targeting_visuals()
	_update_all_card_modulates(true)
	var act_u := battle_manager.current_unit
	LevelManager.on_action_pressed("skill_e_target_selected", self)
	battle_manager.player_skill_e(null)
	LevelManager.on_action_used("skill_e", act_u, self)


func _on_skill_pressed() -> void:
	if _selecting_target and _target_mode == "team_heal_q":
		_confirm_team_heal_action()
		return
	if _selecting_target and _target_mode == "ego_reality" and _selected_target_unit != null:
		_on_target_pressed(_selected_target_unit, false)
		return
	if _selecting_target and _target_mode == "self_skill":
		_confirm_self_action()
		return
	if _selecting_target and _target_mode == "group_skill":
		_confirm_group_action()
		return
	if _selecting_target and _target_mode == "skill" and _selected_target_unit != null:
		_on_target_pressed(_selected_target_unit, _selected_target_unit.is_ally)
		return
	_multi_targets.clear()
	LevelManager.on_action_pressed("skill_q", self)
	var unit := battle_manager.current_unit
	if unit == null:
		return

	if unit.id == "dyad":
		_start_team_heal_targeting()
		return

	if _is_group_action(unit, "skill_q"):
		_start_group_targeting("skill")
		return

	if _is_self_action(unit, "skill_q"):
		_start_self_targeting("skill")
		return

	if unit.id == SaraAbilities.ID:
		_target_mode = "skill"
		_selecting_target = true
		_set_target_buttons_visible(false, true)
		_on_log("[Выберите союзника для лечения]")
	elif unit.id == "jeff_light_devourer":
		_target_mode = "skill"
		_selecting_target = true
		_set_target_buttons_visible(false, true)
		_on_log("[Выберите союзника в качестве «Слушателя» для щита Навыка Q]")
	elif unit.id == ArseniyAbilities.ID and ArseniyAbilities.is_new_development(unit):
		_target_mode = "skill"
		_selecting_target = true
		_set_target_buttons_visible(false, true)
		_on_log("[Выберите союзника для услиления]")
	elif unit.id == ArseniyAbilities.ID:
		_target_mode = "skill"
		_selecting_target = true
		_set_target_buttons_visible(true, false)
		_on_log("[Выберите противника для атаки Q (соседи получат урон автоматически)]")
	elif unit.id == PusenkovAbilities.ID:
		_target_mode = "skill"
		_selecting_target = true
		_set_target_buttons_visible(true, false)
		_on_log("[Выберите противника, чтобы пометить Приоритетной Целью]")
	elif unit.id == "sicir":
		battle_manager.player_skill(null)
	elif unit.id == KaoriAbilities.ID:
		battle_manager.player_skill(null)
	elif unit.id == ShojiAbilities.ID:
		_target_mode = "skill"
		_selecting_target = true
		_set_target_buttons_visible(true, false)
		_on_log("[Выберите противника для взрыва DoT (Навык Q)]")
	elif unit.id == "dasha":
		_target_mode = "skill"
		_selecting_target = true
		_set_target_buttons_visible(true, false)
		_on_log("[Выберите противника для Навыка Q и Суперпробития]")
	elif unit.id == "danill":
		_target_mode = "skill"
		_selecting_target = true
		_set_target_buttons_visible(false, true)
		_on_log("[Выберите союзника для наложения Щита (Навык Q)]")
	# НОВАЯ МЕХАНИКА: Навык Q Вики бьет по сплэш-зоне и требует выбора цели
	elif unit.id == "vika":
		_target_mode = "skill"
		_selecting_target = true
		_set_target_buttons_visible(true, false)
		_on_log("[Выберите противника для Навыка Q]")
	elif unit.id == "dotseva":
		var in_fog: bool = int(unit.get_meta("dotseva_fog_turns", 0)) > 0
		if in_fog:
			# В тумане Усиленный Q бьет всех без необходимости выбора одной цели
			battle_manager.player_skill(null)
		else:
			_target_mode = "skill"
			_selecting_target = true
			_set_target_buttons_visible(true, false)
			_on_log("[Выберите противника для Навыка Q]")
	elif unit.id == "naama": # <--- ДОБАВИТЬ ЭТО ДЛЯ НААМЫ
		_target_mode = "skill"
		_selecting_target = true
		_set_target_buttons_visible(true, false)
		_on_log("[Выберите цель для Навыка Q Наамы]")
	elif unit.id == "lenskaya": # <--- ДОБАВИТЬ ЭТО ДЛЯ ЛЕНСКОЙ
		var in_stinger: bool = int(unit.get_meta("lenskaya_stinger_turns", 0)) > 0
		if in_stinger:
			_target_mode = "skill"
			_selecting_target = true
			_set_target_buttons_visible(true, false)
			_on_log("[Выберите цель для наложения Награды за голову Навыком Q Ленской]")
		else:
			# Обычный Q бьет всех без выбора цели
			battle_manager.player_skill(null)
	elif unit.id == "rimes_ascension":
		battle_manager.player_skill(null)
	elif unit.id == "rimes": # <--- ДОБАВИТЬ ЭТО ДЛЯ РАЙМСА!
		_target_mode = "skill"
		_selecting_target = true
		_set_target_buttons_visible(true, false)
		_on_log("[Выберите цель для Навыка Q Раймса]")
	elif unit.id == "isaac":
		var stacks := int(unit.get_meta("isaac_theory_stacks", 0))
		if stacks >= 8:
			_target_mode = "skill"
			_selecting_target = true
			_set_target_buttons_visible(false, true) # Целимся в союзников!
			_on_log("[Выберите союзника для продвижения действия Усиленным Навыком Q]")
		else:
			# Обычный Q бьет всех врагов сразу
			battle_manager.player_skill(null)
	elif unit.id == "musienko":
		_target_mode = "skill"
		_selecting_target = true
		_set_target_buttons_visible(true, false)
		_on_log("[Выберите цель для Навыка Q Мусиенко]")
	elif unit.id == "danil_light_devourer":
		_target_mode = "skill"
		_selecting_target = true
		_set_target_buttons_visible(true, false)
		_on_log("[Выберите противника для Навыка Q Данила • Пожирателя света (30 Зеро, 200% СА, ЗАЩ -20%)]")
	elif unit.id == "joan": # ДОБАВЛЕНО: Прицеливание Q Жоана
		_target_mode = "skill"
		_selecting_target = true
		_set_target_buttons_visible(true, false)
		_on_log("[Выберите противника для Навыка Q Жоана (вызовет Бонус-атаку)]")
	elif unit.id == "jeff":
		_target_mode = "skill"
		_selecting_target = true
		_set_target_buttons_visible(false, true)
		_on_log("Выбранный союзник и 2 окружающих его союзника восстановят здоровье")
	elif unit.id == "valramors":
		_target_mode = "skill"
		_selecting_target = true
		_set_target_buttons_visible(true, false)
		_on_log("[Выберите противника для Навыка Q Валраморса]")
	elif unit.id == "joan_spirit":
		battle_manager.player_skill(null) # АоЕ удар, сразу кастует без выбора цели
	elif unit.id == "isaac_admin":
		_target_mode = "skill"
		_selecting_target = true
		_set_target_buttons_visible(true, false)
		_on_log("[Выберите врага для Навыка Q Айзека]")
	elif unit.id == "sara_admin":
		battle_manager.player_skill(null) # Зона открывается сразу без выбора цели
	elif unit.id == "arseniy_admin":
		_target_mode = "skill"
		_selecting_target = true
		_set_target_buttons_visible(true, false)
		_on_log("[Выберите врага для Навыка Q (срез защиты)]")
	elif unit.id == "dasha_admin":
		battle_manager.player_skill(null)
	elif unit.id == "shoji_swan":
		var stance := battle_manager.get_shoji_swan_stance()
		if stance == "virus":
			_target_mode = "skill"
			_selecting_target = true
			_set_target_buttons_visible(true, false)
			_on_log("[Выберите врага для Навыка Q (соседи получат урон автоматически)]")
		else:
			# Режим «Танец» задерживает всех врагов сразу
			battle_manager.player_skill(null)
	elif unit.id == "katarina":
		_target_mode = "skill"
		_selecting_target = true
		_set_target_buttons_visible(true, false)
		_on_log("[Выберите врага для Навыка Q Катарины]")
	elif unit.id == "dotseva_crimson_tears":
		var zone_active: bool = bool(unit.get_meta("doceva_tears_zone_active", false))
		if zone_active:
			_target_mode = "skill"
			_selecting_target = true
			_set_target_buttons_visible(true, false)
			_on_log("[Выберите главную цель для Улучшенного Навыка Q Доцевой]")
		else:
			battle_manager.player_skill(null)
	elif unit.id == "lenskaya_antimatter":
		_target_mode = "skill"
		_selecting_target = true
		_set_target_buttons_visible(true, false)
		_on_log("[Выберите цель для Навыка Q Ленской]")
	elif unit.id == "marina_sky_guardian":
		_target_mode = "skill"
		_selecting_target = true
		_set_target_buttons_visible(false, true)
		_on_log("[Выберите союзника для связи Навыка Q]")
	elif unit.id == "dotseva_sky_guardian":
		_target_mode = "skill"
		_selecting_target = true
		_set_target_buttons_visible(false, true)
		_on_log("[Выберите Хранителя небес или его духа памяти для продвижения Навыком Q]")
	elif unit.id == "lenskaya_sky_guardian":
		_target_mode = "skill"
		_selecting_target = true
		_set_target_buttons_visible(true, false)
		_on_log("[Выберите противника для Навыка Q (наложение статуса «Враг Свечения»)]")
	elif unit.id == "sanguinia":
		_target_mode = "skill"
		_selecting_target = true
		_set_target_buttons_visible(false, true)
		_on_log("[Выберите союзника для Навыка Q (продвижение на 100% и +40% СА)]")
	elif unit.id == "kaori_sky_guardian":
		_target_mode = "skill"
		_selecting_target = true
		_set_target_buttons_visible(true, false)
		_on_log("[Выберите противника для Навыка Q (наложение статуса «Тысячегранная призма»)]")
	elif unit.id == "pusenkov_sky_guardian":
		_target_mode = "skill"
		_selecting_target = true
		_set_target_buttons_visible(true, false)
		_on_log("[Выберите противника для Навыка Q (130% СА и +15% получаемого урона на 2 хода)]")
	elif unit.id == "dyad":
		_start_team_heal_targeting()
	elif unit.id == "mikhail":
		_target_mode = "skill"
		_selecting_target = true
		_set_target_buttons_visible(true, false)
		_on_log("[Выберите противника для Навыка Q Михаила (взрывной урон и Видение конца)]")
	elif unit.id == "matvey_sky_guardian":
		_target_mode = "skill"
		_selecting_target = true
		_set_target_buttons_visible(true, false)
		_on_log("[Выберите центральную цель для Навыка Q Матвея]")
	elif unit.id == "lenskaya_admin":
		_start_team_heal_targeting()
	elif unit.id == "rimes_admin":
		_target_mode = "skill"
		_selecting_target = true
		_set_target_buttons_visible(true, false)
		var _ra_e := battle_manager.get_living_enemies()
		if not _ra_e.is_empty():
			_selected_target_unit = _ra_e[0]
		_update_targeting_visuals()
		_on_log("[Выберите противника для Навыка Q Раймса ПА (Блок-сбой)]")
	elif unit.id == "matvey_admin":
		_target_mode = "skill"
		_selecting_target = true
		_set_target_buttons_visible(true, false)
		var _ma_enemies := battle_manager.get_living_enemies()
		if not _ma_enemies.is_empty():
			_selected_target_unit = _ma_enemies[0]
		_update_targeting_visuals()
		_on_log("[Выберите противника для первого удара отскока Навыка Q Матвея (нажмите ещё раз или по цели для подтверждения)]")
	else:
		battle_manager.player_skill(null)

func _confirm_multi_skill() -> void:
	var living := battle_manager.get_living_enemies()
	var required := mini(3, living.size())
	if _multi_targets.size() < required:
		_on_log("[Нужно выбрать %d враг(ов)]" % required)
		return
	_selecting_target = false
	_set_target_buttons_visible(false, false)
	battle_manager.player_skill(null, _multi_targets)
	_multi_targets.clear()
	_target_mode = ""

func _on_skill_e_pressed() -> void:
	if _selecting_target and _target_mode == "team_support_e":
		_confirm_team_support_e_action()
		return
	if _selecting_target and _target_mode == "self_skill_e":
		_confirm_self_action()
		return
	if _selecting_target and _target_mode == "group_skill_e":
		_confirm_group_action()
		return
	if _selecting_target and _target_mode == "skill_e" and _selected_target_unit != null:
		_on_target_pressed(_selected_target_unit, _selected_target_unit.is_ally)
		return
	LevelManager.on_action_pressed("skill_e", self)
	var unit := battle_manager.current_unit
	if unit == null:
		return

	if unit.id == "jeff_light_devourer":
		_start_team_support_e_targeting()
		return

	if unit.id == "sicir":
		battle_manager.player_skill_e(null)
		return

	if _is_group_action(unit, "skill_e"):
		_start_group_targeting("skill_e")
		return

	if _is_self_action(unit, "skill_e"):
		_start_self_targeting("skill_e")
		return
	if unit.id == SaraAbilities.ID:
		_target_mode = "skill_e"
		_selecting_target = true
		_set_target_buttons_visible(false, true)
		_on_log("[Выберите союзника для поддержки]")
	elif unit.id == PusenkovAbilities.ID or unit.id == KaoriAbilities.ID or unit.id == ShojiAbilities.ID:
		_target_mode = "skill_e"
		_selecting_target = true
		_set_target_buttons_visible(true, false)
		_on_log("[Выберите противника для атаки]")
	elif unit.id == "dotseva" and int(unit.get_meta("dotseva_fog_turns", 0)) > 0:
		_target_mode = "skill_e"
		_selecting_target = true
		_set_target_buttons_visible(true, false)
		_on_log("[Выберите противника для Навыка E]")
	elif unit.id == "dotseva" and int(unit.get_meta("dotseva_fog_turns", 0)) > 0:
		_target_mode = "skill_e"
		_selecting_target = true
		_set_target_buttons_visible(true, false)
		_on_log("[Выберите противника для Навыка E]")
	elif unit.id == "lenskaya": # <--- ДОБАВИТЬ ЭТО ДЛЯ ЛЕНСКОЙ
		_target_mode = "skill_e"
		_selecting_target = true
		_set_target_buttons_visible(true, false)
		_on_log("[Выберите цель для взрыва Манипуляции Навыком Е]")
	elif unit.id == "rimes": # <--- ДОБАВИТЬ ЭТО ДЛЯ РАЙМСА!
		_target_mode = "skill_e"
		_selecting_target = true
		_set_target_buttons_visible(true, false)
		_on_log("[Выберите цель для наложения Вечной Изоляции Навыком E]")
	elif unit.id == "isaac":
		_target_mode = "skill_e"
		_selecting_target = true
		_set_target_buttons_visible(true, false) # Целимся во врагов!
		_on_log("[Выберите противника для атаки и дебаффа КУ]")
	elif unit.id == "keloist":
		_target_mode = "skill_e"
		_selecting_target = true
		_set_target_buttons_visible(false, true) # Целимся в союзников!
		_on_log("[Выберите союзника для наложения Ортощита]")
	elif unit.id == "joan": # ДОБАВЛЕНО: Прицеливание Е Жоана
		_target_mode = "skill_e"
		_selecting_target = true
		_set_target_buttons_visible(true, false)
		_on_log("[Выберите противника для Навыка E Жоана (продвинет его и наложит уязвимость)]")
	elif unit.id == "jeff": 
		_target_mode = "skill_e"
		_selecting_target = true
		_set_target_buttons_visible(true, false)
		_on_log("[Выберите противника для Навыка E Джеффа]")
	elif unit.id == "valramors":
		_target_mode = "skill_e"
		_selecting_target = true
		_set_target_buttons_visible(false, true) # Наводится только на союзников!
		_on_log("[Выберите союзника для Передачи порчи Навыком E]")
	elif unit.id == "joan_spirit":
		battle_manager.player_skill_e(null) # АоЕ удар с дополнительными отскоками
	elif unit.id == "isaac_admin":
		_target_mode = "skill_e"
		_selecting_target = true
		_set_target_buttons_visible(true, false)
		_on_log("[Выберите противника для Навыка E Айзека]")
	elif unit.id == "sara_harbinger":
		_target_mode = "skill_e"
		_selecting_target = true
		_set_target_buttons_visible(true, false)
		_on_log("[Выберите противника для Отскока Навыка E Сары (6 выстрелов)]")
	elif unit.id == "sara_admin":
		battle_manager.player_skill_e(null) # АоЕ удар по всем врагам
	elif unit.id == "arseniy_admin":
		battle_manager.player_skill_e(null) # АоЕ удар по всем врагам (Навык E)
	elif unit.id == "dasha_admin":
		battle_manager.player_skill_e(null)
	elif unit.id == "shoji_swan":
		battle_manager.player_skill_e(null) # АоЕ удар по всем врагам и подрыв DoT
	elif unit.id == "katarina":
		battle_manager.player_skill_e(null)
	elif unit.id == "dotseva_crimson_tears":
		_target_mode = "skill_e"
		_selecting_target = true
		_set_target_buttons_visible(false, true)
		_on_log("[Выберите союзника для защиты Зоны Доцевой]")
	elif unit.id == "lenskaya_antimatter":
		var stance: String = String(unit.get_meta("lenskaya_am_stance", "none"))
		if stance == "none":
			_target_mode = "skill_e"
			_selecting_target = true
			_set_target_buttons_visible(true, false)
			_on_log("[Выберите противника для Навыка E Ленской]")
		else:
			battle_manager.player_skill_e(null)
	elif unit.id == "velzebul":
		var is_enh: bool = bool(unit.get_meta("velzebul_e_enhanced", false))
		if is_enh:
			_target_mode = "skill_e"
			_selecting_target = true
			_set_target_buttons_visible(true, false)
			_on_log("[Выберите главную цель для Усиленного Навыка E (соседи получат урон)]")
		else:
			battle_manager.player_skill_e(null)
	elif unit.id == "lenskaya_sky_guardian":
		_target_mode = "skill_e"
		_selecting_target = true
		_set_target_buttons_visible(true, false)
		_on_log("[Выберите противника для Навыка E Ленской (300% СА, 30 стойкости)]")
	elif unit.id == "rimes_ascension":
		battle_manager.player_skill_e(null)
	elif unit.id == "sanguinia":
		_target_mode = "skill_e"
		_selecting_target = true
		_set_target_buttons_visible(true, false)
		_on_log("[Выберите противника для наложения статуса «Особый гость» (2 ОН)]")
	elif unit.id == "musienko_light_devourer":
		_target_mode = "skill_e"
		_selecting_target = true
		_set_target_buttons_visible(true, false)
		_on_log("[Выберите центральную цель для Навыка E Мусиенко • Пожирателя света (45 Зеро, 280%/150% СА)]")
	elif unit.id == "danil_light_devourer":
		_target_mode = "skill_e"
		_selecting_target = true
		_set_target_buttons_visible(false, true)
		_on_log("[Выберите союзника для назначения «Маршалом уничтожения» (2 ОН, 3 хода)]")
	elif unit.id == "mikhail":
		if not MikhailAbilities.can_use_skill_e(battle_manager):
			_on_log("Навык E Михаила доступен только при активации связи «Предвестники войны» [2] и выше!")
			return
		_target_mode = "skill_e"
		_selecting_target = true
		_set_target_buttons_visible(true, false)
		_on_log("[Выберите противника для Навыка E Михаила (Вытягивание жизни)]")
	elif unit.id == "matvey_sky_guardian":
		battle_manager.player_skill_e(null)
		_build_unit_displays()
		_update_action_buttons(unit)
	elif unit.id == "rimes_admin":
		var _ra_copy: CombatUnit = null
		for _sp in battle_manager.memosprites:
			if _sp != null and _sp.id == "backup_copy_memosprite" and _sp.is_alive():
				_ra_copy = _sp
				break
		_target_mode = "skill_e"
		_selecting_target = true
		_set_target_buttons_visible(false, true)
		if _ra_copy != null:
			_selected_target_unit = _ra_copy
		else:
			_selected_target_unit = null
			for _a in battle_manager.allies:
				if _a != null and _a.is_alive() and _a != unit and not (_a is Memosprite):
					_selected_target_unit = _a
					break
		_update_targeting_visuals()
		_on_log("[Навык E Раймса ПА: %s]" % (("цель зафиксирована — Резервная копия") if _ra_copy != null else "Выберите союзника для создания его Резервной копии"))
	elif unit.id == "matvey_admin":
		var _locked_ma: CombatUnit = unit
		for _sp in battle_manager.memosprites:
			if _sp != null and _sp.id == "hiki_memosprite" and _sp.is_alive():
				_locked_ma = _sp
				break
		_target_mode = "skill_e"
		_selecting_target = true
		_selected_target_unit = _locked_ma
		_set_target_buttons_visible(false, true)
		_update_targeting_visuals()
		_on_log("[Навык E: цель зафиксирована — %s. Нажмите ещё раз или по цели для подтверждения]" % _locked_ma.display_name)
	else:
		battle_manager.player_skill_e(null)

func _on_ult_pressed() -> void:
	pass

func _on_card_ult_pressed(unit: CombatUnit) -> void:
	if _selecting_target and _target_mode == "ult" and battle_manager.current_unit == unit:
		_selecting_target = false
		_set_target_buttons_visible(false, false)
		_target_mode = ""
		var tgt: CombatUnit = _selected_target_unit if _selected_target_unit != null else unit
		unit.set_meta("ult_target", tgt)
		battle_manager.set_meta("is_selecting_ult_target", false)
		LevelManager.on_action_used("ultimate", unit, self)
		if _original_active_unit:
			battle_manager.current_unit = _original_active_unit
			_is_ally_turn_active = _original_active_unit.is_ally and _original_active_unit.is_alive()
			var restored_u: CombatUnit = _original_active_unit
			_original_active_unit = null
			if restored_u is Memosprite:
				_restore_memosprite_targeting(restored_u as Memosprite)
			else:
				_target_mode = ""
				_update_action_buttons(battle_manager.current_unit)
		_update_all_card_modulates(true)
		return
	if _original_active_unit == null and battle_manager.current_unit != null:
		if not (battle_manager.current_unit.id in ["moon_maiden", "jeff_chorus_event", "sanguinia_prep", "sanguinia_settlement"]):
			_original_active_unit = battle_manager.current_unit
	if unit in battle_manager.ult_queue or battle_manager.active_ult_unit == unit:
		return
	LevelManager.on_action_pressed("ult_card", self)
	if battle_manager.phase != battle_manager.Phase.RUNNING:
		return
	if unit.statuses.skip_next_turn:
		_on_log("[%s заморожен и не может ультовать!]" % unit.display_name)
		return
	
	if unit.id == "rimes_ascension":
		var crescendo: float = float(unit.get_meta("crescendo_stacks", 0.0))
		if crescendo < 100.0:
			_on_log("[Сверхспособность Раймса заблокирована: нужно накопить 100%% Крещендо (сейчас: %.0f%%)!]" % crescendo)
			return

	if unit.id == "satomi" and not SatomiAbilities.can_use_ultimate(unit):
		_on_log("[Сверхспособность Сатоми заблокирована в состоянии «Выброс антиматерии»!]")
		return

	if unit.id == "velzebul":
		var hearts: int = int(unit.get_meta("velzebul_sinful_hearts", 0))
		if hearts < 4:
			_on_log("[Сверхспособность Вельзевул заблокирована: нужно собрать 4 Грешных сердца (%d/4)!]" % hearts)
			return

	if unit.id == "lenskaya_antimatter":
		if unit.energy < unit.max_energy:
			return
		_show_lenskaya_am_ult_modal(unit)
		return
	
	if unit.id == "joan_spirit":
		var in_spirit: bool = bool(unit.get_meta("joan_spirit_form", false))
		var wishes: int = int(unit.get_meta("joan_last_wish", 0))
		var required: int = 8 if in_spirit else 12
		if wishes < required:
			_on_log("[Сверхспособность Жоана заблокирована: недостаточно желаний (%d/%d)!]" % [wishes, required])
			return
		_joan_auto_turn_id += 1
		
	# Эффект ударной волны от кнопки Сверхспособности на 1 секунду
	_spawn_ult_button_shockwave(unit)

	# Сразу ставим ультимейт в очередь боевого менеджера:
	# СНАЧАЛА воспроизводится кат-сцена, а уже затем запрашивается выбор цели (если способность направленная).
	battle_manager.queue_ultimate(unit)
	if battle_manager != null and battle_manager.battle_mode.begins_with("pure_fiction_"):
		_reconcile_enemy_panels()

	if unit != null and unit.id == "matvey_sky_guardian":
		_build_unit_displays()

	for u in _unit_panels:
		_refresh_unit_panel(u)

func _on_ult_queue_finished() -> void:
	if _original_active_unit != null:
		battle_manager.current_unit = _original_active_unit
		_is_ally_turn_active = _original_active_unit.is_ally and _original_active_unit.is_alive()
		var restored_u: CombatUnit = _original_active_unit
		_original_active_unit = null
		if restored_u is Memosprite:
			_restore_memosprite_targeting(restored_u as Memosprite)
		else:
			_target_mode = ""
			_update_action_buttons(battle_manager.current_unit)
	else:
		var cur_u := battle_manager.current_unit
		if cur_u != null and cur_u.id in ["moon_maiden", "jeff_chorus_event", "sanguinia_prep", "sanguinia_settlement"]:
			action_panel.hide()
		elif cur_u is Memosprite:
			_restore_memosprite_targeting(cur_u as Memosprite)
		elif cur_u != null and cur_u.is_ally and battle_manager.phase == battle_manager.Phase.RUNNING:
			action_panel.show()
			_update_action_buttons(cur_u)
			_update_targeting_visuals()
	_update_all_card_modulates(true)

func _on_target_pressed(unit: CombatUnit, is_ally: bool) -> void:
	if _selecting_target:
		if not unit.is_alive():
			return
		if _target_mode == "team_heal_q":
			if is_ally:
				_confirm_team_heal_action()
			return
		if _target_mode == "team_support_e":
			if is_ally:
				_confirm_team_support_e_action()
			return
		if _target_mode.begins_with("group_"):
			if not is_ally:
				_confirm_group_action()
			return
		if _target_mode.begins_with("self_"):
			if is_ally and unit == battle_manager.current_unit:
				_confirm_self_action()
			return
		var _cur_ma := battle_manager.current_unit
		if _target_mode == "skill_e" and _cur_ma != null and _cur_ma.id == "rimes_admin":
			var _ra_ex: CombatUnit = null
			for _sp in battle_manager.memosprites:
				if _sp != null and _sp.id == "backup_copy_memosprite" and _sp.is_alive():
					_ra_ex = _sp
					break
			if _ra_ex != null:
				if unit != _ra_ex: return
			elif not is_ally or (unit is Memosprite) or unit == _cur_ma:
				return
		if _target_mode == "skill_e" and _cur_ma != null and _cur_ma.id == "matvey_admin":
			var _hiki_alive_target: CombatUnit = null
			for _sp in battle_manager.memosprites:
				if _sp != null and _sp.id == "hiki_memosprite" and _sp.is_alive():
					_hiki_alive_target = _sp
					break
			var _expected_ma: CombatUnit = _hiki_alive_target if _hiki_alive_target != null else _cur_ma
			if not is_ally or unit != _expected_ma:
				return
		_selected_target_unit = unit
		_update_targeting_visuals()
		match _target_mode:
			"ego_reality":
				if is_ally:
					return
				_selecting_target = false
				_set_target_buttons_visible(false, false)
				_target_mode = ""
				var current_u := battle_manager.current_unit
				if current_u is Memosprite:
					battle_manager.player_memosprite_reality(current_u as Memosprite, unit)
			"sara_rimes_copy":
				var _sr_u: CombatUnit = get_meta("pending_sara_rimes_unit", null) if has_meta("pending_sara_rimes_unit") else null
				if not is_ally or (unit is Memosprite) or unit == _sr_u:
					return
				_selecting_target = false
				_set_target_buttons_visible(false, false)
				_target_mode = ""
				remove_meta("pending_sara_rimes_unit")
				if _sr_u != null and _sr_u.is_alive():
					const _RimesAdminScr = preload("res://scripts/characters/rimes_admin.gd")
					_RimesAdminScr.execute_skill_e(_sr_u, unit, battle_manager)
					_build_unit_displays()
				return
			"hiki_ddos":
				if is_ally:
					return
				_selecting_target = false
				_set_target_buttons_visible(false, false)
				_target_mode = ""
				var _cur_hiki := battle_manager.current_unit
				if _cur_hiki is Memosprite:
					battle_manager.player_hiki_ddos(_cur_hiki as Memosprite, unit)
			"rimes_special":
				if is_ally:
					return
				_selecting_target = false
				_set_target_buttons_visible(false, false)
				_target_mode = ""
				var current_u := battle_manager.current_unit
				if current_u is Memosprite:
					battle_manager.player_matvey_memosprite_special(current_u as Memosprite, unit)
			"hikari_clouds_away":
				if not is_ally:
					return
				var current_u := battle_manager.current_unit
				if current_u is Memosprite and current_u.owner != null:
					if current_u.owner.eidolon < 1 and unit != current_u.owner:
						return
				_selecting_target = false
				_set_target_buttons_visible(false, false)
				_target_mode = ""
				if current_u is Memosprite:
					battle_manager.player_matvey_memosprite_special(current_u as Memosprite, unit)
			"chorus":
				if not is_ally:
					return
				_selecting_target = false
				_set_target_buttons_visible(false, false)
				_target_mode = ""
				_execute_chorus_ui(unit)
			"basic", "enhanced_basic":
				if is_ally:
						return
				_selecting_target = false
				_set_target_buttons_visible(false, false)
				
				# Оповещаем обучение про клик
				if LevelManager.is_tutorial:
					if _target_mode == "basic":
						LevelManager.on_action_pressed("basic_target_selected", self)
					else:
						LevelManager.on_action_pressed("enhanced_basic_target_selected", self)
				
				var act_u := battle_manager.current_unit
				var cur_m := _target_mode
				_target_mode = ""
				if cur_m == "basic":
					battle_manager.player_basic_attack(unit)
					LevelManager.on_action_used("basic", act_u, self)
				else:
					battle_manager.player_enhanced_basic(unit)
					LevelManager.on_action_used("enhanced_basic", act_u, self)
			# Внутри _on_target_pressed() -> match _target_mode:
			"ult":
				var ult_user := battle_manager.current_unit
				var targets_allies_ult := _is_ally_targeting_ult(ult_user)
				
				# Проверяем валидность цели с учетом союза/врага для ультимейтов
				if targets_allies_ult:
					if not is_ally:
						return
				else:
					if is_ally:
						return

				if ult_user != null and ult_user.id == "katarina":
					_handle_katarina_ult_target_press(ult_user, unit)
					return
				if ult_user != null and ult_user.id == "dyad":
					_handle_dyad_ult_target_press(ult_user, unit)
					return
				if ult_user != null and ult_user.id == "matvey_admin" and (not is_ally or unit == ult_user or unit.id == "hiki_memosprite"):
					_on_log("⚠ Нельзя выбрать себя или Х.И.К.И. для Сверхспособности Матвея.")
					return
				if ult_user != null and ult_user.id == "lenskaya_admin" and unit != ult_user:
					return
				if ult_user != null and ult_user.id == "rimes_admin" and (not is_ally or (unit is Memosprite)):
					_on_log("⚠ Сверхспособность Раймса ПА может выбирать только союзных персонажей (не духов памяти).")
					return
						
				_selecting_target = false
				_set_target_buttons_visible(false, false)
				
				if ult_user:
					ult_user.set_meta("ult_target", unit)
					battle_manager.set_meta("is_selecting_ult_target", false)
					LevelManager.on_action_used("ultimate", ult_user, self)
					if not battle_manager._is_processing_ult_queue:
						battle_manager.queue_ultimate(ult_user)
					if LevelManager.is_tutorial:
						LevelManager.on_action_pressed("ult_target_selected", self)
					
				battle_manager.set_meta("is_selecting_ult_target", false)
					
				if _original_active_unit:
					battle_manager.current_unit = _original_active_unit
					_is_ally_turn_active = _original_active_unit.is_ally and _original_active_unit.is_alive()
					var restored_u: CombatUnit = _original_active_unit
					_original_active_unit = null
					if restored_u is Memosprite:
						_restore_memosprite_targeting(restored_u as Memosprite)
					else:
						_target_mode = ""
						_update_action_buttons(battle_manager.current_unit)
				else:
					_is_ally_turn_active = false
					_target_mode = ""
				_update_all_card_modulates(true)
			"skill", "skill_e":
				var current_char_id := battle_manager.current_unit.id
				var targets_allies := (
					current_char_id == SaraAbilities.ID 
					or (current_char_id == ArseniyAbilities.ID and ArseniyAbilities.is_new_development(battle_manager.current_unit))
					or (current_char_id == "danill" and _target_mode == "skill") 
					or (current_char_id == "isaac" and _target_mode == "ult") # <--- ДОБАВИТЬ ЭТО
					or (current_char_id == "isaac" and _target_mode == "skill" and int(battle_manager.current_unit.get_meta("isaac_theory_stacks", 0)) >= 8) # <--- ДОБАВИТЬ ЭТО
					or (current_char_id == "keloist" and _target_mode == "skill_e")
					or (current_char_id == "jeff" and _target_mode == "skill")
					or (current_char_id == "jeff_light_devourer" and _target_mode == "skill")
					or (current_char_id == "danil_light_devourer" and _target_mode == "skill_e")
					or (current_char_id == "naama_light_devourer" and _target_mode == "ult")
					or (current_char_id == "valramors" and _target_mode == "skill_e")
					or (current_char_id == "dotseva_crimson_tears" and _target_mode == "skill_e")
					or (current_char_id == "marina_sky_guardian" and _target_mode == "skill")
					or (current_char_id == "dotseva_sky_guardian" and _target_mode in ["skill", "ult"])
					or (current_char_id == "sanguinia" and _target_mode == "skill")
					or (current_char_id == "matvey_admin" and _target_mode == "skill_e")
					or (current_char_id == "rimes_admin" and _target_mode == "skill_e")
					or _target_mode == "hikari_clouds_away"
				)
				
				if targets_allies:
					if not is_ally:
						return
					if current_char_id == "marina_sky_guardian" and _target_mode == "skill" and (unit is Memosprite or bool(unit.get_meta("is_memosprite", false))):
						return
					if current_char_id == "dotseva_sky_guardian" and _target_mode == "skill" and not DotsevaSkyGuardianAbilities.is_sky_guardian(unit):
						return
				else:
					if is_ally:
						return
						
				_selecting_target = false
				_set_target_buttons_visible(false, false)
				var act_u := battle_manager.current_unit
				if _target_mode == "skill":
					_target_mode = ""
					LevelManager.on_action_pressed("skill_q_target_selected", self)
					battle_manager.player_skill(unit)
					LevelManager.on_action_used("skill_q", act_u, self)
				else:
					_target_mode = ""
					LevelManager.on_action_pressed("skill_e_target_selected", self)
					battle_manager.player_skill_e(unit)
					LevelManager.on_action_used("skill_e", act_u, self)
			"skill_q_multi":
				if is_ally:
					return
				if unit in _multi_targets:
					var idx := _multi_targets.find(unit)
					if idx >= 0:
						_multi_targets.remove_at(idx)
				elif _multi_targets.size() < 3:
					_multi_targets.append(unit)
				_refresh_unit_panel(unit)
				_on_log("[Выбрано %d/3 — нажмите Q]" % _multi_targets.size())
		return

func _on_battle_ended(victory: bool) -> void:
	_set_surge_fire_vignette_active(false)
	action_panel.hide()
	skills_panel.hide()
	graphs_panel.hide()
	if is_instance_valid(support_panel):
		support_panel.hide()
	if is_instance_valid(chorus_dark_overlay):
		chorus_dark_overlay.hide()
	_close_inspect()
	_set_target_buttons_visible(false, false)
	result_panel.show()
	result_panel.move_to_front()

	if battle_manager.battle_mode.begins_with("memory_hall_"):
		TeamConfig.record_daily_quest_progress(DailyQuestManager.TASK_MEMORY, 1)
		var f_num: int = int(battle_manager.battle_mode.trim_prefix("memory_hall_"))
		if victory:
			var remaining: int = 0
			if f_num == 4:
				var total_spent := battle_manager.memory_hall_half1_spent_cycles + battle_manager.get_current_cycles()
				remaining = maxi(0, 28 - total_spent)
			else:
				remaining = maxi(0, 14 - battle_manager.get_current_cycles())
				
			var stars: int = MemoryHallManager.calculate_stars(f_num, remaining)
			var old_stars: int = int(TeamConfig.memory_hall_stars.get("floor_%d" % f_num, 0))
			if stars > old_stars:
				TeamConfig.memory_hall_stars["floor_%d" % f_num] = stars
			elif not TeamConfig.memory_hall_stars.has("floor_%d" % f_num):
				TeamConfig.memory_hall_stars["floor_%d" % f_num] = stars
				
			if f_num < 4 and TeamConfig.memory_hall_unlocked_floor < f_num + 1:
				TeamConfig.memory_hall_unlocked_floor = f_num + 1
				
			TeamConfig.save_game()
			
			var stars_str := ""
			match stars:
				3: stars_str = "★ ★ ★"
				2: stars_str = "★ ★ ☆"
				1: stars_str = "★ ☆ ☆"
				_: stars_str = "☆☆☆ (0 звёзд)"
				
			var reward_hint := "\n✨ Награды доступны для сбора в Зале воспоминаний!"
				
			result_label.text = "🎉 ПОБЕДА В ЗАЛЕ ВОСПОМИНАНИЙ!\n%s\nОсталось циклов: %d%s" % [
				stars_str,
				remaining,
				reward_hint
			]
		else:
			result_label.text = "Поражение в Зале воспоминаний\n(Лимит циклов исчерпан или все союзники пали)"
	elif battle_manager.battle_mode.begins_with("pure_fiction_"):
		var f_num := battle_manager.pure_fiction_floor
		var s1 := battle_manager.pure_fiction_score_half1
		var s2 := battle_manager.pure_fiction_score_half2
		var total_score := s1 + s2
		var stars := PureFictionManager.calculate_stars(total_score)

		var stars_str := ""
		match stars:
			3: stars_str = "★ ★ ★"
			2: stars_str = "★ ★ ☆"
			1: stars_str = "★ ☆ ☆"
			_: stars_str = "☆☆☆ (0 звёзд)"

		var status_str := "🎉 ИСПЫТАНИЕ ПРОЙДЕНО!" if stars >= 1 else "Испытание завершено"
		result_label.text = "%s\n📖 ЧИСТЫЙ ВЫМЫСЕЛ • ЭТАП %d\n%s\nОтряд 1: %s очков  |  Отряд 2: %s очков\nИТОГО: %s / 80.000\n✨ Награды доступны для сбора в меню режима!" % [
			status_str,
			f_num,
			stars_str,
			_format_anomaly_number(s1),
			_format_anomaly_number(s2),
			_format_anomaly_number(total_score)
		]
	elif battle_manager.is_anomaly_simulation_mode():
		var mode_key: String = battle_manager.get_anomaly_mode_key()
		var score_val: int = int(battle_manager.anomaly_simulation_score)
		TeamConfig.record_anomaly_score(score_val, mode_key)
		var best_score: int = TeamConfig.get_anomaly_high_score(mode_key)
		var is_new_record := (score_val >= best_score and score_val > 0)
		var mode_title := "СИМУЛЯЦИЯ АНОМАЛИЙ • ПОЖИРАТЕЛЬ СВЕТА" if mode_key == "beelzebub" else "СИМУЛЯЦИЯ АНОМАЛИЙ"
		result_label.text = "🌀 %s ЗАВЕРШЕНА!\n\nНабрано очков урона: %s\nЛичный рекорд: %s%s\n\n(Заберите награды в журнале Событий!)" % [
			mode_title,
			_format_anomaly_number(score_val),
			_format_anomaly_number(best_score),
			" (Новый рекорд! 🎉)" if is_new_record else ""
		]
	elif battle_manager.battle_mode.begins_with("stellar_assimilation_"):
		var lvl: int = int(battle_manager.battle_mode.trim_prefix("stellar_assimilation_"))
		if victory:
			var res := TeamConfig.complete_stellar_assimilation_level(lvl)
			var s_rew: int = int(res.get("shine", 1))
			var c_rew: int = int(res.get("coins", 0))
			var is_first: bool = bool(res.get("is_first_time", true))
			var rew_txt: String = "+%d ✨ Блеска Свечения, +%d 💰 Монет!" % [s_rew, c_rew] if is_first else "(Уже пройдено сегодня)"
			result_label.text = "🎉 ЗВЁЗДНАЯ АССИМИЛЯЦИЯ • УРОВЕНЬ %d ПРОЙДЕН!\n\nПолучено: %s\n(Прогресс засчитан в ежедневные задания!)" % [lvl, rew_txt]
		else:
			result_label.text = "Поражение в Звёздной ассимиляции\n(Попробуйте изменить состав отряда)"
	elif battle_manager.battle_mode.begins_with("candy_party_"):
		var cp_lvl: int = battle_manager.candy_party_level
		var spent_c: int = battle_manager.get_current_cycles()
		if victory:
			var cp_res := TeamConfig.complete_candy_party_level(cp_lvl, spent_c)
			var rating: String = String(cp_res.get("rating", "B"))
			var new_tiers: Array = cp_res.get("new_tiers", [])
			var claim_line := "🎁 Доступны награды к получению (%s) — заберите их на странице события!" % ", ".join(new_tiers) if not new_tiers.is_empty() else "(Все награды за эту оценку уже получены)"
			result_label.text = "🍬 КОНФЕТНАЯ ВЕЧЕРИНКА САРЫ • ЭТАП %d ПРОЙДЕН!\n\n🏆 Оценка: %s  (Затрачено циклов: %d / 12)\n%s" % [cp_lvl, rating, spent_c, claim_line]
		else:
			result_label.text = "🍬 Конфетная вечеринка • Этап %d: Поражение\n(Затрачено циклов: %d / 12 — попробуйте другую комбинацию отряда или Пробных героев!)" % [cp_lvl, spent_c]
	elif battle_manager.battle_mode.begins_with("training_"):
		if victory:
			result_label.text = "🎓 УРОК ОБУЧЕНИЯ ПРОЙДЕН!\n\nПолучено: +5 ✨ Блеска Свечения!"
		else:
			result_label.text = "Обучение не завершено\n(Попробуйте снова, следуя инструкциям наставника)"
		LevelManager.on_battle_ended(victory, battle_manager)
	else:
		result_label.text = "Победа!" if victory else "Поражение"
		LevelManager.on_battle_ended(victory, battle_manager)

func _on_anomaly_score_changed(new_score: float) -> void:
	if battle_manager.is_anomaly_simulation_mode() and battle_manager.current_unit != null:
		var mode_tag := "Пожиратель Света" if battle_manager.battle_mode == "anomaly_simulation_beelzebub" else "Симуляция Аномалий"
		turn_label.text = "🌀 %s | Цикл: %d | Очки: %s | Ход: %s" % [
			mode_tag,
			battle_manager.get_current_cycles(),
			_format_anomaly_number(int(new_score)),
			battle_manager.current_unit.display_name
		]

func _format_anomaly_number(val: int) -> String:
	var s := str(val)
	var res := ""
	var cnt := 0
	for i in range(s.length() - 1, -1, -1):
		res = s[i] + res
		cnt += 1
		if cnt % 3 == 0 and i > 0:
			res = "." + res
	return res

func _on_memory_hall_turbulence_charges_changed(_charges: int) -> void:
	if battle_manager and battle_manager.battle_mode.begins_with("memory_hall_") and battle_manager.current_unit:
		_on_turn_started(battle_manager.current_unit)
	_refresh_action_bar()

func _on_memory_hall_wave_advanced(wave: int, total: int) -> void:
	_build_unit_displays()
	_refresh_action_bar()
	battle_manager.log_message("🌊 Внимание: Волна %d из %d началась!" % [wave, total])
	_show_phase_or_wave_announcement("Волна %d" % wave, false)

func _on_stellar_assimilation_wave_advanced(wave: int, total: int) -> void:
	_build_unit_displays()
	_refresh_action_bar()
	battle_manager.log_message("🌊 Звёздная ассимиляция: Волна %d из %d началась!" % [wave, total])
	_show_phase_or_wave_announcement("Волна %d" % wave, false)

func _on_candy_party_wave_advanced(wave: int, total: int) -> void:
	_build_unit_displays()
	_refresh_action_bar()
	_show_phase_or_wave_announcement("Волна %d / %d" % [wave, total], false)

func _on_candy_party_state_changed(state: Dictionary) -> void:
	if _candy_party_vfx != null and is_instance_valid(_candy_party_vfx):
		_candy_party_vfx.update_state(state)

func _on_candy_party_effect_triggered(effect_id: String, payload: Dictionary) -> void:
	if _candy_party_vfx != null and is_instance_valid(_candy_party_vfx):
		_candy_party_vfx.trigger_effect(effect_id, payload)

func _on_memory_hall_half1_cleared(spent_cycles: int, remaining_cycles: int) -> void:
	if get_node_or_null("MemoryHallHalfTransition") != null:
		return
	action_panel.hide()
	skills_panel.hide()
	graphs_panel.hide()
	_close_inspect()
	_set_target_buttons_visible(false, false)

	var overlay := ColorRect.new()
	overlay.name = "MemoryHallHalfTransition"
	overlay.color = Color(0, 0, 0, 0.88)
	overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay.z_index = 120
	add_child(overlay)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay.add_child(center)

	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(560, 320)
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.08, 0.09, 0.15, 0.98)
	sb.border_color = Color(0.75, 0.45, 1.0, 1.0)
	sb.set_border_width_all(3)
	sb.set_corner_radius_all(16)
	sb.set_content_margin_all(24)
	panel.add_theme_stylebox_override("panel", sb)
	center.add_child(panel)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 18)
	vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	panel.add_child(vbox)

	var title := Label.new()
	title.text = "🎉 Победа 1-го отряда!"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 28)
	title.add_theme_color_override("font_color", Color(0.85, 0.65, 1.0))
	vbox.add_child(title)

	var desc := Label.new()
	desc.text = "Первая половина Платинового этажа успешно пройдена!\n\n⏳ Потрачено циклов 1-м отрядом: %d\n⏱ Осталось циклов для 2-го отряда: %d из 28" % [spent_cycles, remaining_cycles]
	desc.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	desc.add_theme_font_size_override("font_size", 16)
	desc.add_theme_color_override("font_color", Color(0.9, 0.92, 1.0))
	vbox.add_child(desc)

	var btn_proceed := Button.new()
	btn_proceed.text = "⚔ Перейти ко второй команде"
	btn_proceed.custom_minimum_size = Vector2(280, 52)
	btn_proceed.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	var btn_sb := StyleBoxFlat.new()
	btn_sb.bg_color = Color(0.45, 0.20, 0.70, 0.95)
	btn_sb.border_color = Color(0.9, 0.6, 1.0, 1.0)
	btn_sb.set_border_width_all(2)
	btn_sb.set_corner_radius_all(10)
	btn_proceed.add_theme_stylebox_override("normal", btn_sb)
	btn_proceed.add_theme_font_size_override("font_size", 18)
	btn_proceed.pressed.connect(func():
		btn_proceed.disabled = true
		overlay.queue_free()

		# Полный сброс аудио и визуала предыдущего боя
		_stop_bgm()
		_current_bgm_path = ""
		_chorus_bgm_triggered = false
		_is_rimes_battle = false
		_rimes_glass_shatter_triggered = false
		_rimes_chorus_fire_triggered = false
		_is_velzebul_battle = false
		_velzebul_blood_transition_triggered = false
		if is_instance_valid(_rimes_void_bg):
			_rimes_void_bg.queue_free()
			_rimes_void_bg = null
		if is_instance_valid(_velzebul_blood_bg):
			_velzebul_blood_bg.queue_free()
			_velzebul_blood_bg = null

		# Сброс интерфейса выбора целей и подсветки
		_highlighted_unit_panel = null
		_multi_targets.clear()
		_targeting_allies = false
		_is_ally_turn_active = false
		_close_inspect()
		_set_target_buttons_visible(false, false)

		# Старт совершенно нового сражения второго отряда
		battle_manager.setup_memory_hall_team2(TeamConfig.memory_hall_team_2, TeamConfig.memory_hall_initiator_2)

		# Заново инициализируем музыку боя и интерфейс с нуля
		_setup_battle_bgm()
		_build_unit_displays()
		_refresh_action_bar()
		_refresh_support_button()
		_update_antimatter_hud()
		_update_moon_maiden_hud()
		_update_console_hud()
		_update_all_card_modulates(false)
		_show_phase_or_wave_announcement("Отряд 2: В бой!", false)
	)
	vbox.add_child(btn_proceed)

var _pending_respawn_tweens: Array[Tween] = []

func _cancel_pending_respawn_tweens() -> void:
	for tw in _pending_respawn_tweens:
		if tw != null and is_instance_valid(tw) and tw.is_valid():
			tw.kill()
	_pending_respawn_tweens.clear()

func _reconcile_enemy_panels() -> void:
	if battle_manager == null or not battle_manager.battle_mode.begins_with("pure_fiction_"):
		return
	if enemies_container == null:
		enemies_container = find_child("EnemiesContainer", true, false) as HBoxContainer
	if enemies_container == null:
		return

	# 1. Снимаем ссылки на уничтоженные / невалидные панели
	var to_erase: Array[CombatUnit] = []
	for u in _unit_panels:
		if u != null and not u.is_ally:
			var p = _unit_panels.get(u, null)
			if p == null or not is_instance_valid(p) or p.get_parent() != enemies_container or not u.is_alive() or not battle_manager.enemies.has(u):
				to_erase.append(u)
	for u in to_erase:
		_unit_panels.erase(u)

	# 2. Удаляем мертвые/осиротевшие карточки из контейнера (кроме анимирующихся прямо сейчас)
	var children := enemies_container.get_children()
	for child in children:
		if child is PanelContainer:
			var panel_unit: CombatUnit = child.get_meta("unit", null) if child.has_meta("unit") else null
			if panel_unit == null or not panel_unit.is_alive() or not battle_manager.enemies.has(panel_unit):
				if not child.has_meta("is_dying"):
					if _highlighted_unit_panel == child:
						_highlighted_unit_panel = null
					enemies_container.remove_child(child)
					child.queue_free()
					if panel_unit != null:
						_unit_panels.erase(panel_unit)

	# 3. Гарантируем, что у каждого живого врага есть карточка на поле боя
	for i in range(battle_manager.enemies.size()):
		var enemy: CombatUnit = battle_manager.enemies[i]
		if enemy != null and enemy.is_alive():
			if not _unit_panels.has(enemy) or not is_instance_valid(_unit_panels.get(enemy, null)) or _unit_panels[enemy].get_parent() != enemies_container:
				var panel := _create_unit_panel(enemy, false)
				enemies_container.add_child(panel)
				if i < enemies_container.get_child_count():
					enemies_container.move_child(panel, i)
				_unit_panels[enemy] = panel
				_refresh_unit_panel(enemy)

			else:
				var existing_panel: PanelContainer = _unit_panels[enemy]
				if existing_panel != null and is_instance_valid(existing_panel) and existing_panel.get_parent() == enemies_container:
					if i < enemies_container.get_child_count() and existing_panel.get_index() != i:
						enemies_container.move_child(existing_panel, i)

func _on_enemies_reshuffled() -> void:
	if battle_manager != null and battle_manager.battle_mode.begins_with("pure_fiction_"):
		return
	_cancel_pending_respawn_tweens()
	_build_unit_displays()
	_refresh_action_bar()

func _on_pure_fiction_enemy_respawned(slot_idx: int, old_enemy: CombatUnit, new_enemy: CombatUnit) -> void:
	if old_enemy != null and _unit_panels.has(old_enemy):
		var old_panel = _unit_panels.get(old_enemy, null)
		if old_panel != null and is_instance_valid(old_panel):
			var r: Rect2 = old_panel.get_global_rect()
			if r.size.x > 0.0 and r.size.y > 0.0:
				_dead_enemy_positions[old_enemy] = r.position + r.size * 0.5
		_unit_panels.erase(old_enemy)
		if old_panel != null and is_instance_valid(old_panel):
			if _highlighted_unit_panel == old_panel:
				_highlighted_unit_panel = null
			var target_idx: int = old_panel.get_index() if is_instance_valid(old_panel) else slot_idx

			if new_enemy != null and new_enemy.is_alive() and battle_manager.enemies.has(new_enemy):
				# Заменяем карточку прямо на том же слоте
				if old_panel.get_parent() == enemies_container:
					enemies_container.remove_child(old_panel)
				old_panel.queue_free()

				var new_panel := _create_unit_panel(new_enemy, false)
				enemies_container.add_child(new_panel)
				if target_idx < enemies_container.get_child_count():
					enemies_container.move_child(new_panel, target_idx)
				_unit_panels[new_enemy] = new_panel
				_dead_enemy_replacement_panels[old_enemy] = new_panel
				var appear_tween := create_tween()
				if appear_tween != null:
					new_panel.modulate.a = 0.0
					appear_tween.tween_property(new_panel, "modulate:a", 1.0, 0.18)
				_refresh_unit_panel(new_enemy)
			else:
				# Резерв исчерпан: растворяем карточку и удаляем
				old_panel.set_meta("is_dying", true)
				old_panel.modulate = Color(0.20, 0.20, 0.24, 0.70)
				var tween := create_tween()
				if tween != null:
					_pending_respawn_tweens.append(tween)
					tween.tween_property(old_panel, "modulate:a", 0.0, 0.18)
					tween.tween_callback(func():
						_pending_respawn_tweens.erase(tween)
						if is_instance_valid(old_panel):
							if _highlighted_unit_panel == old_panel:
								_highlighted_unit_panel = null
							if old_panel.get_parent() == enemies_container:
								enemies_container.remove_child(old_panel)
							old_panel.queue_free()
						_reconcile_enemy_panels()
						_refresh_action_bar()
					)
					return

	_reconcile_enemy_panels()
	_refresh_action_bar()

func _init_pure_fiction_grit_hud() -> void:
	if pure_fiction_grit_hud != null and is_instance_valid(pure_fiction_grit_hud):
		_update_pure_fiction_grit_hud()
		return

	pure_fiction_grit_hud = PanelContainer.new()
	pure_fiction_grit_hud.name = "PureFictionGritHUD"
	pure_fiction_grit_hud.z_index = 25
	pure_fiction_grit_hud.mouse_filter = Control.MOUSE_FILTER_PASS
	pure_fiction_grit_hud.custom_minimum_size = Vector2(250, 0)

	# Позиционируем в правой части экрана полупрозрачным отдельным окном
	pure_fiction_grit_hud.anchor_left = 1.0
	pure_fiction_grit_hud.anchor_right = 1.0
	pure_fiction_grit_hud.anchor_top = 0.0
	pure_fiction_grit_hud.anchor_bottom = 0.0
	pure_fiction_grit_hud.offset_left = -270.0
	pure_fiction_grit_hud.offset_right = -16.0
	pure_fiction_grit_hud.offset_top = 80.0

	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.04, 0.06, 0.11, 0.85)
	sb.border_color = Color(1.0, 0.65, 0.20, 0.85)
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(10)
	sb.content_margin_left = 10
	sb.content_margin_right = 10
	sb.content_margin_top = 8
	sb.content_margin_bottom = 8
	pure_fiction_grit_hud.add_theme_stylebox_override("panel", sb)

	var main_vbox := VBoxContainer.new()
	main_vbox.name = "PFGritMainVBox"
	main_vbox.add_theme_constant_override("separation", 6)
	pure_fiction_grit_hud.add_child(main_vbox)

	# Заголовок с кнопкой сворачивания
	var header_hbox := HBoxContainer.new()
	header_hbox.name = "HeaderHBox"
	header_hbox.alignment = BoxContainer.ALIGNMENT_CENTER
	header_hbox.add_theme_constant_override("separation", 8)
	main_vbox.add_child(header_hbox)

	var title_lbl := Label.new()
	title_lbl.name = "TitleLabel"
	title_lbl.text = "🔥 БОЕВОЙ ДУХ"
	title_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	title_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title_lbl.add_theme_font_size_override("font_size", 14)
	title_lbl.add_theme_color_override("font_color", Color(1.0, 0.75, 0.25))
	header_hbox.add_child(title_lbl)

	btn_pf_toggle = Button.new()
	btn_pf_toggle.name = "BtnPFToggle"
	btn_pf_toggle.text = "▲"
	btn_pf_toggle.tooltip_text = "Свернуть / развернуть окно боевого духа"
	btn_pf_toggle.custom_minimum_size = Vector2(28, 24)
	btn_pf_toggle.add_theme_font_size_override("font_size", 12)
	btn_pf_toggle.pressed.connect(func():
		_pf_hud_collapsed = not _pf_hud_collapsed
		_update_pure_fiction_grit_hud()
	)
	header_hbox.add_child(btn_pf_toggle)

	# Компактный режим (когда окно свернуто)
	pf_compact_container = HBoxContainer.new()
	pf_compact_container.name = "PFCompactContainer"
	pf_compact_container.alignment = BoxContainer.ALIGNMENT_CENTER
	main_vbox.add_child(pf_compact_container)
	pf_compact_lbl = Label.new()
	pf_compact_lbl.name = "PFCompactLabel"
	pf_compact_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	pf_compact_lbl.add_theme_font_size_override("font_size", 13)
	pf_compact_lbl.add_theme_color_override("font_color", Color(1.0, 0.85, 0.40))
	pf_compact_container.add_child(pf_compact_lbl)
	pf_compact_container.hide()

	# Развернутый режим с полными характеристиками
	pf_details_container = VBoxContainer.new()
	pf_details_container.name = "PFDetailsContainer"
	pf_details_container.add_theme_constant_override("separation", 6)
	main_vbox.add_child(pf_details_container)

	pf_score_lbl = Label.new()
	pf_score_lbl.name = "ScoreLabel"
	pf_score_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	pf_score_lbl.add_theme_font_size_override("font_size", 12)
	pf_score_lbl.add_theme_color_override("font_color", Color(0.85, 0.88, 0.95))
	pf_details_container.add_child(pf_score_lbl)

	# Шкала боевого духа
	pf_grit_bar = ProgressBar.new()
	pf_grit_bar.name = "GritBar"
	pf_grit_bar.custom_minimum_size = Vector2(0, 16)
	pf_grit_bar.max_value = 100.0
	pf_grit_bar.step = 1.0
	pf_grit_bar.show_percentage = false
	var bar_bg := StyleBoxFlat.new()
	bar_bg.bg_color = Color(0.10, 0.12, 0.18, 0.95)
	bar_bg.set_corner_radius_all(5)
	var bar_fg := StyleBoxFlat.new()
	bar_fg.bg_color = Color(1.0, 0.55, 0.15, 1.0)
	bar_fg.set_corner_radius_all(5)
	pf_grit_bar.add_theme_stylebox_override("background", bar_bg)
	pf_grit_bar.add_theme_stylebox_override("fill", bar_fg)
	pf_details_container.add_child(pf_grit_bar)

	pf_grit_val_lbl = Label.new()
	pf_grit_val_lbl.name = "GritValLabel"
	pf_grit_val_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	pf_grit_val_lbl.add_theme_font_size_override("font_size", 12)
	pf_grit_val_lbl.add_theme_color_override("font_color", Color(1.0, 0.90, 0.50))
	pf_details_container.add_child(pf_grit_val_lbl)

	# Панель активного Всплеска
	pf_surge_panel = PanelContainer.new()
	pf_surge_panel.name = "SurgePanel"
	var surge_sb := StyleBoxFlat.new()
	surge_sb.bg_color = Color(0.40, 0.10, 0.05, 0.90)
	surge_sb.border_color = Color(1.0, 0.40, 0.20, 1.0)
	surge_sb.set_border_width_all(1)
	surge_sb.set_corner_radius_all(6)
	surge_sb.content_margin_top = 4
	surge_sb.content_margin_bottom = 4
	surge_sb.content_margin_left = 6
	surge_sb.content_margin_right = 6
	pf_surge_panel.add_theme_stylebox_override("panel", surge_sb)
	pf_surge_lbl = Label.new()
	pf_surge_lbl.name = "SurgeLabel"
	pf_surge_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	pf_surge_lbl.add_theme_font_size_override("font_size", 12)
	pf_surge_lbl.add_theme_color_override("font_color", Color(1.0, 0.95, 0.40))
	pf_surge_panel.add_child(pf_surge_lbl)
	pf_details_container.add_child(pf_surge_panel)
	pf_surge_panel.hide()

	# Описание правил накопления боевого духа
	pf_desc_lbl = RichTextLabel.new()
	pf_desc_lbl.name = "DescLabel"
	pf_desc_lbl.bbcode_enabled = true
	pf_desc_lbl.fit_content = true
	pf_desc_lbl.scroll_active = false
	pf_desc_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pf_desc_lbl.text = "[color=#88bbdd]Накопление духа:[/color]\n• Атака навыков (Q и E): [color=#ffe066]+5[/color] за каждого поражённого врага\n• Победа над врагом: [color=#ffe066]+5[/color]\n\n[color=#88bbdd]При 100 ед. активируется Всплеск:[/color]\n• Продвижение отряда: [color=#60d0ff]+100%[/color]\n• Входящий урон: [color=#60ff90]+50%[/color]\n• Длительность: [color=#ffd060]100 ИД[/color]\n• Фикс. урон по целям и соседям"
	pf_details_container.add_child(pf_desc_lbl)

	# Какофония
	pf_cacophony_lbl = Label.new()
	pf_cacophony_lbl.name = "CacophonyLabel"
	pf_cacophony_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	pf_cacophony_lbl.add_theme_font_size_override("font_size", 12)
	pf_cacophony_lbl.add_theme_color_override("font_color", Color(0.95, 0.85, 0.45))
	pf_details_container.add_child(pf_cacophony_lbl)

	add_child(pure_fiction_grit_hud)
	_update_pure_fiction_grit_hud()

func _update_pure_fiction_grit_hud() -> void:
	if pure_fiction_grit_hud == null or not is_instance_valid(pure_fiction_grit_hud):
		return
	if not battle_manager.battle_mode.begins_with("pure_fiction_"):
		pure_fiction_grit_hud.hide()
		return
	pure_fiction_grit_hud.show()

	var is_surge := battle_manager.pure_fiction_is_surge
	var grit_val := battle_manager.pure_fiction_grit
	var surge_av_rem := int(ceil(battle_manager.pure_fiction_surge_av_remaining))

	if btn_pf_toggle != null and is_instance_valid(btn_pf_toggle):
		btn_pf_toggle.text = "▼" if _pf_hud_collapsed else "▲"

	if _pf_hud_collapsed:
		if pf_details_container != null:
			pf_details_container.hide()
		if pf_compact_container != null:
			pf_compact_container.show()
		if pf_compact_lbl != null:
			if is_surge:
				pf_compact_lbl.text = "💥 ВСПЛЕСК (%d ИД)" % surge_av_rem
				pf_compact_lbl.add_theme_color_override("font_color", Color(1.0, 0.45, 0.20))
			else:
				pf_compact_lbl.text = "🔥 Дух: %d / 100" % grit_val
				pf_compact_lbl.add_theme_color_override("font_color", Color(1.0, 0.85, 0.40))
		pure_fiction_grit_hud.offset_left = -215.0
		pure_fiction_grit_hud.custom_minimum_size = Vector2(195, 0)
		return

	# Развернутый вид
	pure_fiction_grit_hud.offset_left = -270.0
	pure_fiction_grit_hud.custom_minimum_size = Vector2(250, 0)
	if pf_compact_container != null:
		pf_compact_container.hide()
	if pf_details_container != null:
		pf_details_container.show()

	var f_num := battle_manager.pure_fiction_floor
	var s_cur := battle_manager.pure_fiction_current_score
	if pf_score_lbl != null and is_instance_valid(pf_score_lbl):
		pf_score_lbl.text = "Этаж %d | Отряд %d/2\nОчки: %s / 40.000" % [f_num, battle_manager.pure_fiction_half, _format_anomaly_number(s_cur)]

	if pf_grit_bar != null and is_instance_valid(pf_grit_bar):
		pf_grit_bar.value = 100.0 if is_surge else float(grit_val)

	if pf_grit_val_lbl != null and is_instance_valid(pf_grit_val_lbl):
		if is_surge:
			pf_grit_val_lbl.text = "💥 ВСПЛЕСК АКТИВЕН!"
			pf_grit_val_lbl.add_theme_color_override("font_color", Color(1.0, 0.4, 0.2))
		else:
			pf_grit_val_lbl.text = "Заряд: %d / 100" % grit_val
			pf_grit_val_lbl.add_theme_color_override("font_color", Color(1.0, 0.90, 0.50))

	if pf_surge_panel != null and is_instance_valid(pf_surge_panel):
		if is_surge:
			pf_surge_panel.show()
			if pf_surge_lbl != null:
				pf_surge_lbl.text = "💥 ВСПЛЕСК БОЕВОГО ДУХА!\nОсталось ИД: %d" % surge_av_rem
		else:
			pf_surge_panel.hide()

	if pf_cacophony_lbl != null and is_instance_valid(pf_cacophony_lbl):
		var cac_id := battle_manager.pure_fiction_active_cacophony
		var cac_info: Dictionary = PureFictionManager.CACOPHONY_BUFFS.get(cac_id, {})
		var c_name: String = String(cac_info.get("name", cac_id))
		var c_icon: String = String(cac_info.get("icon", "🎵"))
		pf_cacophony_lbl.text = "Какофония: %s %s" % [c_icon, c_name]

func _init_surge_fire_vignette() -> void:
	if surge_fire_vignette != null and is_instance_valid(surge_fire_vignette):
		return
	surge_fire_vignette = Panel.new()
	surge_fire_vignette.name = "SurgeFireVignette"
	surge_fire_vignette.z_index = 18
	surge_fire_vignette.mouse_filter = Control.MOUSE_FILTER_IGNORE
	surge_fire_vignette.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var sb := StyleBoxFlat.new()
	sb.draw_center = false
	sb.border_blend = true
	sb.border_color = Color(1.0, 0.38, 0.05, 0.38)
	sb.border_width_left = 70
	sb.border_width_right = 70
	sb.border_width_top = 50
	sb.border_width_bottom = 50
	surge_fire_vignette.add_theme_stylebox_override("panel", sb)
	surge_fire_vignette.modulate.a = 0.0
	surge_fire_vignette.hide()
	add_child(surge_fire_vignette)

func _set_surge_fire_vignette_active(active: bool) -> void:
	if surge_fire_vignette == null or not is_instance_valid(surge_fire_vignette):
		_init_surge_fire_vignette()
	if _surge_fire_tween != null and _surge_fire_tween.is_valid():
		_surge_fire_tween.kill()

	if active:
		surge_fire_vignette.show()
		_surge_fire_tween = create_tween().set_loops()
		_surge_fire_tween.tween_property(surge_fire_vignette, "modulate:a", 0.95, 0.85).set_trans(Tween.TRANS_SINE)
		_surge_fire_tween.tween_property(surge_fire_vignette, "modulate:a", 0.60, 0.85).set_trans(Tween.TRANS_SINE)
	else:
		if surge_fire_vignette != null and surge_fire_vignette.visible:
			var fade := create_tween()
			fade.tween_property(surge_fire_vignette, "modulate:a", 0.0, 0.35)
			fade.tween_callback(surge_fire_vignette.hide)

func _init_battle_menu() -> void:
	var top_bar: Control = null
	if btn_skills_help != null and is_instance_valid(btn_skills_help):
		top_bar = btn_skills_help.get_parent() as Control
	else:
		top_bar = find_child("TopBar", true, false) as Control
	if top_bar == null:
		return

	# Скрываем отдельные широкие кнопки из TopBar, чтобы они не вылезали за экран
	if btn_skills_help != null and is_instance_valid(btn_skills_help):
		btn_skills_help.hide()
	var give_up_btn := top_bar.get_node_or_null("BtnGiveUp") as Button
	if give_up_btn != null:
		give_up_btn.hide()
	if btn_factions != null:
		btn_factions.hide()
	if btn_graphs != null:
		btn_graphs.hide()

	if btn_battle_menu != null and is_instance_valid(btn_battle_menu):
		return

	btn_battle_menu = Button.new()
	btn_battle_menu.name = "BtnBattleMenu"
	btn_battle_menu.text = "☰ Меню"
	btn_battle_menu.custom_minimum_size = Vector2(92, 0)
	btn_battle_menu.add_theme_font_size_override("font_size", 16)
	btn_battle_menu.pressed.connect(_toggle_battle_menu)
	top_bar.add_child(btn_battle_menu)

func _toggle_battle_menu() -> void:
	if battle_menu_modal != null and is_instance_valid(battle_menu_modal):
		if battle_menu_modal.visible:
			battle_menu_modal.hide()
		else:
			_update_battle_menu_modal_content()
			battle_menu_modal.show()
		return
	_init_battle_menu_modal()
	battle_menu_modal.show()

func _init_battle_menu_modal() -> void:
	if battle_menu_modal != null and is_instance_valid(battle_menu_modal):
		return

	battle_menu_modal = Control.new()
	battle_menu_modal.name = "BattleMenuModal"
	battle_menu_modal.z_index = 110
	battle_menu_modal.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	battle_menu_modal.mouse_filter = Control.MOUSE_FILTER_STOP

	var backdrop := ColorRect.new()
	backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	backdrop.color = Color(0.02, 0.03, 0.06, 0.82)
	backdrop.gui_input.connect(func(event: InputEvent):
		if event is InputEventMouseButton and event.pressed:
			battle_menu_modal.hide()
	)
	battle_menu_modal.add_child(backdrop)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	battle_menu_modal.add_child(center)

	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(360, 0)
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.08, 0.10, 0.16, 0.98)
	sb.border_color = Color(0.35, 0.50, 0.75, 0.9)
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(12)
	sb.set_content_margin_all(18)
	sb.shadow_color = Color(0, 0, 0, 0.6)
	sb.shadow_size = 18
	panel.add_theme_stylebox_override("panel", sb)
	center.add_child(panel)

	var vbox := VBoxContainer.new()
	vbox.name = "MenuVBox"
	vbox.add_theme_constant_override("separation", 10)
	panel.add_child(vbox)

	var title := Label.new()
	title.text = "ПАУЗА • МЕНЮ БОЯ"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 18)
	title.add_theme_color_override("font_color", Color(1.0, 0.85, 0.40))
	vbox.add_child(title)

	var sep := HSeparator.new()
	vbox.add_child(sep)

	# 1. Способности
	var btn_skills := Button.new()
	btn_skills.name = "MenuBtnSkills"
	btn_skills.text = "📖 Способности союзников"
	btn_skills.custom_minimum_size = Vector2(0, 42)
	btn_skills.pressed.connect(func():
		battle_menu_modal.hide()
		_on_skills_help_pressed()
	)
	vbox.add_child(btn_skills)

	# 2. Скорость боя
	var btn_speed_menu := Button.new()
	btn_speed_menu.name = "MenuBtnSpeed"
	btn_speed_menu.custom_minimum_size = Vector2(0, 42)
	btn_speed_menu.pressed.connect(func():
		_on_speed_toggle_pressed()
		_update_battle_menu_modal_content()
	)
	vbox.add_child(btn_speed_menu)

	# 3. Синергии фракций
	var btn_factions_menu := Button.new()
	btn_factions_menu.name = "MenuBtnFactions"
	btn_factions_menu.text = "🛡 Синергии фракций"
	btn_factions_menu.custom_minimum_size = Vector2(0, 42)
	btn_factions_menu.pressed.connect(func():
		battle_menu_modal.hide()
		_toggle_factions()
	)
	vbox.add_child(btn_factions_menu)

	# 4. Графики урона
	var btn_graphs_menu := Button.new()
	btn_graphs_menu.name = "MenuBtnGraphs"
	btn_graphs_menu.text = "📊 Графика урона"
	btn_graphs_menu.custom_minimum_size = Vector2(0, 42)
	btn_graphs_menu.pressed.connect(func():
		battle_menu_modal.hide()
		_toggle_graphs()
	)
	vbox.add_child(btn_graphs_menu)

	# 5. Админка (если активна)
	var btn_admin_menu := Button.new()
	btn_admin_menu.name = "MenuBtnAdmin"
	btn_admin_menu.text = "🛠 Панель администратора"
	btn_admin_menu.custom_minimum_size = Vector2(0, 42)
	btn_admin_menu.pressed.connect(func():
		battle_menu_modal.hide()
		_toggle_admin_panel()
	)
	vbox.add_child(btn_admin_menu)

	var sep2 := HSeparator.new()
	vbox.add_child(sep2)

	# 6. Сдаться
	var btn_give_up_menu := Button.new()
	btn_give_up_menu.name = "MenuBtnGiveUp"
	btn_give_up_menu.text = "🏳 Сдаться и выйти"
	btn_give_up_menu.custom_minimum_size = Vector2(0, 42)
	btn_give_up_menu.add_theme_color_override("font_color", Color(1.0, 0.45, 0.45))
	btn_give_up_menu.pressed.connect(func():
		battle_menu_modal.hide()
		_on_give_up_pressed()
	)
	vbox.add_child(btn_give_up_menu)

	# 7. Продолжить бой
	var btn_resume := Button.new()
	btn_resume.name = "MenuBtnResume"
	btn_resume.text = "▶ Продолжить бой"
	btn_resume.custom_minimum_size = Vector2(0, 44)
	btn_resume.add_theme_color_override("font_color", Color(0.4, 0.95, 0.5))
	btn_resume.pressed.connect(func():
		battle_menu_modal.hide()
	)
	vbox.add_child(btn_resume)

	add_child(battle_menu_modal)
	_update_battle_menu_modal_content()

func _update_battle_menu_modal_content() -> void:
	if battle_menu_modal == null or not is_instance_valid(battle_menu_modal):
		return
	var vbox := battle_menu_modal.find_child("MenuVBox", true, false)
	if vbox == null:
		return

	var btn_speed_menu := vbox.find_child("MenuBtnSpeed", true, false) as Button
	if btn_speed_menu != null:
		btn_speed_menu.text = "⏩ Скорость боя: %s" % ("2x" if TeamConfig.battle_speed_2x else "1x")

	var btn_factions_menu := vbox.find_child("MenuBtnFactions", true, false) as Button
	if btn_factions_menu != null:
		btn_factions_menu.visible = factions_panel != null

	var btn_graphs_menu := vbox.find_child("MenuBtnGraphs", true, false) as Button
	if btn_graphs_menu != null:
		btn_graphs_menu.visible = btn_graphs != null

	var btn_admin_menu := vbox.find_child("MenuBtnAdmin", true, false) as Button
	if btn_admin_menu != null:
		btn_admin_menu.visible = TeamConfig.is_admin_battle or (admin_panel != null and is_instance_valid(admin_panel))

func _on_pure_fiction_wave_advanced(wave: int, total: int) -> void:
	_cancel_pending_respawn_tweens()
	_build_unit_displays()
	_refresh_action_bar()
	_update_pure_fiction_grit_hud()
	if _selecting_target and _target_mode != "":
		_set_target_buttons_visible(not _targeting_allies, _targeting_allies)
	battle_manager.log_message("🌊 Чистый вымысел: Новая волна (%d из %d) началась!" % [wave, total])
	_show_phase_or_wave_announcement("Новая волна", false)

func _on_pure_fiction_score_changed(current_score: int, max_score: int) -> void:
	_update_pure_fiction_grit_hud()
	if battle_manager.current_unit != null:
		_refresh_turn_label_for_current_unit()

func _on_pure_fiction_grit_changed(current_grit: int, is_surge: bool) -> void:
	_set_surge_fire_vignette_active(is_surge)
	_update_pure_fiction_grit_hud()
	_refresh_action_bar()
	if battle_manager.current_unit != null:
		_refresh_turn_label_for_current_unit()

func _refresh_turn_label_for_current_unit() -> void:
	if battle_manager.current_unit == null:
		return
	var unit := battle_manager.current_unit
	if battle_manager.battle_mode.begins_with("pure_fiction_"):
		var f_num := battle_manager.pure_fiction_floor
		var cur_cycles := battle_manager.get_current_cycles()
		var max_cycles := PureFictionManager.get_cycles_limit(f_num)
		turn_label.text = "📖 Чистый вымысел • Этаж %d | Отряд %d/2 | Цикл: %d/%d | Очки: %s / 40.000 | Ход: %s" % [
			f_num,
			battle_manager.pure_fiction_half,
			cur_cycles,
			max_cycles,
			_format_anomaly_number(battle_manager.pure_fiction_current_score),
			unit.display_name
		]
		_update_pure_fiction_grit_hud()

func _on_pure_fiction_half1_cleared(score1: int) -> void:
	if get_node_or_null("PureFictionHalfTransition") != null:
		return
	action_panel.hide()
	skills_panel.hide()
	graphs_panel.hide()
	_close_inspect()
	_set_target_buttons_visible(false, false)

	var overlay := ColorRect.new()
	overlay.name = "PureFictionHalfTransition"
	overlay.color = Color(0, 0, 0, 0.88)
	overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay.z_index = 120
	add_child(overlay)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay.add_child(center)

	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(560, 320)
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.08, 0.09, 0.15, 0.98)
	sb.border_color = Color(0.40, 0.75, 1.0, 1.0)
	sb.set_border_width_all(3)
	sb.set_corner_radius_all(16)
	sb.set_content_margin_all(24)
	panel.add_theme_stylebox_override("panel", sb)
	center.add_child(panel)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 16)
	panel.add_child(vbox)

	var title := Label.new()
	title.text = "🎉 ПОЛОВИНА 1 ЗАВЕРШЕНА!"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 24)
	title.add_theme_color_override("font_color", Color(0.4, 0.85, 1.0))
	vbox.add_child(title)

	var desc := Label.new()
	desc.text = "Отряд 1 заработал %s из 40 000 очков!\n\nТеперь в бой вступает Отряд 2.\nИтоговое количество очков и звёзды суммируются." % _format_anomaly_number(score1)
	desc.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	desc.add_theme_font_size_override("font_size", 15)
	desc.add_theme_color_override("font_color", Color(0.85, 0.9, 1.0))
	vbox.add_child(desc)

	var btn_proceed := Button.new()
	btn_proceed.text = "⚔ Перейти ко второму отряду"
	btn_proceed.custom_minimum_size = Vector2(280, 52)
	btn_proceed.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	var btn_sb := StyleBoxFlat.new()
	btn_sb.bg_color = Color(0.20, 0.45, 0.75, 0.95)
	btn_sb.border_color = Color(0.6, 0.9, 1.0, 1.0)
	btn_sb.set_border_width_all(2)
	btn_sb.set_corner_radius_all(10)
	btn_proceed.add_theme_stylebox_override("normal", btn_sb)
	btn_proceed.add_theme_font_size_override("font_size", 18)
	btn_proceed.pressed.connect(func():
		btn_proceed.disabled = true
		overlay.queue_free()

		_stop_bgm()
		_current_bgm_path = ""
		_chorus_bgm_triggered = false
		_is_rimes_battle = false
		_rimes_glass_shatter_triggered = false
		_rimes_chorus_fire_triggered = false
		_is_velzebul_battle = false
		_velzebul_blood_transition_triggered = false
		if is_instance_valid(_rimes_void_bg):
			_rimes_void_bg.queue_free()
			_rimes_void_bg = null
		if is_instance_valid(_velzebul_blood_bg):
			_velzebul_blood_bg.queue_free()
			_velzebul_blood_bg = null

		_highlighted_unit_panel = null
		_multi_targets.clear()
		_targeting_allies = false
		_is_ally_turn_active = false
		_close_inspect()
		_set_target_buttons_visible(false, false)

		battle_manager.setup_pure_fiction_team2(TeamConfig.pure_fiction_team_2, TeamConfig.pure_fiction_cacophony_2, TeamConfig.pure_fiction_initiator_2)

		_setup_battle_bgm()
		_build_unit_displays()
		_refresh_action_bar()
		_refresh_support_button()
		_update_antimatter_hud()
		_update_moon_maiden_hud()
		_update_console_hud()
		_update_all_card_modulates(false)
		_show_phase_or_wave_announcement("Отряд 2: В бой!", false)
	)
	vbox.add_child(btn_proceed)

func _on_return_pressed() -> void:
	_return_to_previous_screen()

func _set_action_buttons_disabled(disabled: bool) -> void:
	btn_basic.disabled = disabled
	btn_enhanced_basic.disabled = disabled
	btn_skill.disabled = disabled
	btn_skill_e.disabled = disabled
	
func _get_unit_base_modulate(unit: CombatUnit) -> Color:
	if unit == null or not unit.is_alive():
		return Color(0.20, 0.20, 0.24, 0.70)
	if not _unit_panels.has(unit):
		return Color.WHITE
	var panel: PanelContainer = _unit_panels[unit]
	if panel != null and is_instance_valid(panel) and panel.has_meta("is_dying"):
		return Color(0.20, 0.20, 0.24, 0.70)
	
	if panel == _highlighted_unit_panel:
		return Color(1.25, 1.25, 1.25, 1.0)
	elif unit in _multi_targets:
		return Color(1.2, 1.0, 0.6, 1.0)
	
	var base_rgb := Color.WHITE
	if unit.is_elite:
		base_rgb = Color(1.1, 0.85, 1.0)
		
	var alpha: float = 1.0
	if _is_ally_turn_active:
		var current_u := battle_manager.current_unit
		if _targeting_allies:
			# Целью умения является союзник — полупрозрачными становятся враги
			if not unit.is_ally:
				alpha = 0.60
		else:
			# Обычный ход союзника / атака по врагам — полупрозрачными становятся остальные союзники (уменьшена прозрачность)
			if unit.is_ally and unit != current_u:
				alpha = 0.60
				
	if bool(unit.get_meta("lenskaya_am_in_inverted", false)):
		alpha = minf(alpha, 0.48)
		
	return Color(base_rgb.r, base_rgb.g, base_rgb.b, alpha)

func _update_all_card_modulates(animate: bool = true) -> void:
	for u in _unit_panels:
		var p: PanelContainer = _unit_panels[u]
		if not is_instance_valid(p):
			continue
		if p.has_meta("damage_tween"):
			continue
		var target_col: Color = _get_unit_base_modulate(u)
		if animate:
			var tw := create_tween()
			tw.tween_property(p, "modulate", target_col, 0.15).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
		else:
			p.modulate = target_col

func _play_damage_flash(unit: CombatUnit) -> void:
	if unit == null or not unit.is_alive():
		return
	if not _unit_panels.has(unit):
		return
	var panel: PanelContainer = _unit_panels[unit]
	if not is_instance_valid(panel) or panel.has_meta("is_dying"):
		return
	
	if panel.has_meta("damage_tween"):
		var old_tw = panel.get_meta("damage_tween")
		if old_tw != null and is_instance_valid(old_tw) and (old_tw is Tween) and (old_tw as Tween).is_valid():
			(old_tw as Tween).kill()
		panel.remove_meta("damage_tween")
	
	var base_mod: Color = _get_unit_base_modulate(unit)
	var flash_mod_1: Color = Color(1.35, 1.35, 1.35, 1.0)
	var flash_dim_1: Color = Color(0.65, 0.65, 0.65, 0.85)
	var flash_mod_2: Color = Color(1.20, 1.20, 1.20, 1.0)
	var flash_dim_2: Color = Color(0.75, 0.75, 0.75, 0.90)
	
	var tw: Tween = create_tween()
	panel.set_meta("damage_tween", tw)
	
	tw.tween_property(panel, "modulate", flash_mod_1, 0.04).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	tw.tween_property(panel, "modulate", flash_dim_1, 0.04).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	tw.tween_property(panel, "modulate", flash_mod_2, 0.04).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	tw.tween_property(panel, "modulate", flash_dim_2, 0.04).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	tw.tween_property(panel, "modulate", base_mod, 0.08).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	
	tw.finished.connect(func():
		if is_instance_valid(panel):
			panel.remove_meta("damage_tween")
			panel.modulate = _get_unit_base_modulate(unit)
	)

func _play_shield_absorb_flash(unit: CombatUnit) -> void:
	if unit == null or not unit.is_alive():
		return
	if not _unit_panels.has(unit):
		return
	var panel: PanelContainer = _unit_panels[unit]
	if not is_instance_valid(panel) or panel.has_meta("is_dying"):
		return

	var border: Panel = panel.get_node_or_null("ShieldAbsorbBorder") as Panel
	if border == null:
		border = Panel.new()
		border.name = "ShieldAbsorbBorder"
		border.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		border.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var sa_style := StyleBoxFlat.new()
		sa_style.bg_color = Color(0, 0, 0, 0)
		sa_style.border_color = Color(1.0, 1.0, 1.0, 0.95)
		sa_style.set_border_width_all(3)
		sa_style.set_corner_radius_all(6)
		border.add_theme_stylebox_override("panel", sa_style)
		border.z_index = 7
		border.visible = false
		border.modulate.a = 0.0
		panel.add_child(border)

	if border.has_meta("absorb_tween"):
		var old_tw = border.get_meta("absorb_tween")
		if old_tw != null and is_instance_valid(old_tw) and (old_tw is Tween) and (old_tw as Tween).is_valid():
			(old_tw as Tween).kill()
		border.remove_meta("absorb_tween")

	border.visible = true
	border.modulate.a = 0.0

	var tw: Tween = create_tween()
	border.set_meta("absorb_tween", tw)
	# Слегка вспыхивает белая рамка (типо щит поглотил урон), карточка не мигает
	tw.tween_property(border, "modulate:a", 0.95, 0.06).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	tw.tween_property(border, "modulate:a", 0.0, 0.22).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	tw.finished.connect(func():
		if is_instance_valid(border):
			border.remove_meta("absorb_tween")
			border.visible = false
			border.modulate.a = 0.0
	)

func _on_combat_text_spawned(unit: CombatUnit, text: String, color: Color, tag: String, is_crit: bool) -> void:
	var panel: PanelContainer = null
	var center_pos := Vector2.ZERO
	var has_pos := false

	if _unit_panels.has(unit) and is_instance_valid(_unit_panels.get(unit, null)):
		panel = _unit_panels[unit]
		var panel_rect := panel.get_global_rect()
		if panel_rect.position != Vector2.ZERO:
			center_pos = panel_rect.position + panel_rect.size * 0.5
			_last_known_unit_centers[unit] = center_pos
			has_pos = true
		elif _last_known_unit_centers.has(unit):
			center_pos = _last_known_unit_centers[unit]
			has_pos = true
		else:
			center_pos = panel_rect.position + panel_rect.size * 0.5
			has_pos = true
	elif _dead_enemy_replacement_panels.has(unit) and is_instance_valid(_dead_enemy_replacement_panels.get(unit, null)):
		panel = _dead_enemy_replacement_panels[unit]
		var panel_rect := panel.get_global_rect()
		center_pos = panel_rect.position + panel_rect.size * 0.5
		has_pos = true
	elif _dead_enemy_positions.has(unit):
		center_pos = _dead_enemy_positions[unit]
		has_pos = true

	if not has_pos:
		return
	
	var is_heal: bool = text.begins_with("+") or tag == "Лечение" or tag == "Исцеление" or tag == "Heal"
	var is_shield_hit: bool = (tag == "Щит")
	var is_damage: bool = not is_heal and not is_shield_hit and (
		(not text.begins_with("+") and not text.begins_with("-") and text.is_valid_int() and int(text) > 0) or
		(text.begins_with("-") and text.substr(1).is_valid_int() and int(text.substr(1)) > 0)
	)

	if panel != null and unit != null and is_instance_valid(unit):
		var has_shield: bool = float(unit.get_meta("shield_value", 0.0)) > 0.0
		if is_shield_hit or (is_damage and has_shield):
			# Персонаж со щитом: карточка не мигает, вспыхивает белая рамка
			_play_shield_absorb_flash(unit)
			_play_damage_sfx()
		elif is_damage:
			# Обычный урон по здоровью: стандартное мигание карточки
			_play_damage_flash(unit)
			_play_damage_sfx()
	elif is_damage:
		_play_damage_sfx()
	
	var secondary_color := Color.TRANSPARENT
	var display_tag := tag
	
	# ИСПРАВЛЕНО: Для Бинарного урона формируем бирюзовую неоновую ауру и перелив
	if tag == "Binary" or tag == "Бинарный" or tag == "BinaryGroup":
		var elem_color := color # Родной цвет стихии (серый физ.)
		var turquoise := Color(0.506, 0.945, 0.873, 1.0) # Яркий бинарный бирюзовый
		color = elem_color
		secondary_color = turquoise
		display_tag = "01 БИНАРНЫЙ"
	
	if tag == "MemospriteTalent" or tag == "MemospriteSkill":
		display_tag = ""
	
	var random_offset := Vector2(randf_range(-15.0, 15.0), randf_range(-15.0, 15.0))
	
	var fct := FloatingText.new(text, color, 25, display_tag, is_crit, secondary_color)
	fct.z_index = 100
	fct.global_position = center_pos + random_offset - fct.custom_minimum_size * 0.5
	add_child(fct)
	
class FloatingText extends Control:
	var vbox: VBoxContainer
	var label: Label
	var tag_label: Label
	var drift_duration: float = 0.85
	var elem_color: Color
	var sheen_color: Color
	var has_sheen: bool = false

	func _init(text: String, text_color: Color, font_size: int, tag: String = "", is_crit: bool = false, secondary_color: Color = Color.TRANSPARENT) -> void:
		custom_minimum_size = Vector2(250, 85)
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		elem_color = text_color
		sheen_color = secondary_color
		has_sheen = (secondary_color != Color.TRANSPARENT)
		
		vbox = VBoxContainer.new()
		vbox.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		vbox.alignment = BoxContainer.ALIGNMENT_CENTER
		vbox.add_theme_constant_override("separation", 0)
		vbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(vbox)
		
		if tag != "":
			tag_label = Label.new()
			tag_label.text = tag
			tag_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			var tag_c := secondary_color if has_sheen else text_color
			tag_label.add_theme_color_override("font_color", tag_c)
			tag_label.add_theme_font_size_override("font_size", int(font_size * 0.65))
			tag_label.add_theme_color_override("font_outline_color", Color.BLACK)
			tag_label.add_theme_constant_override("outline_size", 4)
			tag_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
			vbox.add_child(tag_label)
			
		label = Label.new()
		label.text = text
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		label.add_theme_color_override("font_color", text_color)
		label.add_theme_font_size_override("font_size", font_size)
		
		# ИСПРАВЛЕНО: Тонкая аккуратная обводка (3 px базово, 4 px при Крите)
		var outline_c := Color(0.10, 0.82, 0.74, 0.90) if has_sheen else Color.BLACK
		var base_outline_size := 1 if has_sheen else 3
		label.add_theme_color_override("font_outline_color", outline_c)
		label.add_theme_constant_override("outline_size", base_outline_size)
		label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		
		if is_crit:
			label.add_theme_font_size_override("font_size", int(font_size * 1.35))
			label.add_theme_constant_override("outline_size", base_outline_size + 1)
			
		vbox.add_child(label)

	func _ready() -> void:
		var tween := create_tween().set_parallel(true)
		
		tween.tween_property(self, "global_position:y", global_position.y - 45.0, drift_duration)\
			.set_trans(Tween.TRANS_QUAD)\
			.set_ease(Tween.EASE_OUT)
			
		scale = Vector2(0.4, 0.4)
		pivot_offset = custom_minimum_size * 0.5
		var scale_tween := create_tween()
		scale_tween.tween_property(self, "scale", Vector2(1.15, 1.15), 0.08).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		scale_tween.tween_property(self, "scale", Vector2(1.0, 1.0), 0.06)
		
		# ИСПРАВЛЕНО: Анимация цвета через tween_method с вызовом add_theme_color_override!
		if has_sheen:
			var sheen_tween := create_tween().set_loops()
			sheen_tween.tween_method(func(c: Color): label.add_theme_color_override("font_color", c), elem_color, sheen_color, 0.25).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
			sheen_tween.tween_method(func(c: Color): label.add_theme_color_override("font_color", c), sheen_color, elem_color, 0.25).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		
		var fade_tween := create_tween()
		fade_tween.tween_interval(0.40)
		fade_tween.tween_property(self, "modulate:a", 0.0, 0.45).set_trans(Tween.TRANS_LINEAR)
		
func _init_battle_background() -> void:
	var bg_node := get_node_or_null("Background") as Control
	if bg_node == null:
		return

	if not ResourceLoader.exists(BATTLE_BG_PATH):
		return

	var tex := load(BATTLE_BG_PATH) as Texture2D
	if tex == null:
		return

	_battle_bg_texture_rect = TextureRect.new()
	_battle_bg_texture_rect.name = "BattleCityBackground"
	_battle_bg_texture_rect.texture = tex
	_battle_bg_texture_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_battle_bg_texture_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	_battle_bg_texture_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_battle_bg_texture_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	# Затемняем текстуру и слегка приглушаем насыщенность, чтобы не перебивать боевой UI
	_battle_bg_texture_rect.modulate = Color(0.38, 0.35, 0.44, 1.0)
	bg_node.add_child(_battle_bg_texture_rect)

	# Дополнительный мягкий слой глубокого затемнения, чтобы фон не смешивался с UI
	var dark_overlay := ColorRect.new()
	dark_overlay.name = "BattleBgDarkOverlay"
	dark_overlay.color = Color(0.01, 0.02, 0.05, 0.50)
	dark_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dark_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bg_node.add_child(dark_overlay)

# Процедурная генерация мягкого золотого фона, солнечных лучей и блёсток
func _init_spirit_form_vfx() -> void:
	_spirit_vfx_container = Control.new()
	_spirit_vfx_container.name = "SpiritFormVFX"
	_spirit_vfx_container.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_spirit_vfx_container.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_spirit_vfx_container.modulate.a = 0.0
	_spirit_vfx_container.visible = false
	
	add_child(_spirit_vfx_container)
	if allies_container:
		move_child(_spirit_vfx_container, allies_container.get_index())
	
	# 1. Тёплая золотисто-янтарная подложка
	var bg_tint := ColorRect.new()
	bg_tint.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg_tint.color = Color(0.25, 0.18, 0.04, 0.12)
	bg_tint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_spirit_vfx_container.add_child(bg_tint)
	
	# Материал аддитивного свечения
	var add_mat := CanvasItemMaterial.new()
	add_mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	
	# 2. Мягкие пробивающиеся солнечные лучи
	var sun_rays := TextureRect.new()
	sun_rays.name = "SunRays"
	sun_rays.material = add_mat
	sun_rays.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	sun_rays.mouse_filter = Control.MOUSE_FILTER_IGNORE
	sun_rays.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	
	var grad := Gradient.new()
	grad.colors = PackedColorArray([
		Color(0.40, 0.30, 0.08, 0.35),
		Color(0.20, 0.15, 0.03, 0.10),
		Color(0.0, 0.0, 0.0, 0.0)
	])
	var grad_tex := GradientTexture2D.new()
	grad_tex.gradient = grad
	grad_tex.fill = GradientTexture2D.FILL_LINEAR
	grad_tex.fill_from = Vector2(0.5, 0.0)
	grad_tex.fill_to = Vector2(0.5, 1.0)
	sun_rays.texture = grad_tex
	_spirit_vfx_container.add_child(sun_rays)
	
	var sun_tween := create_tween().set_loops()
	sun_tween.tween_property(sun_rays, "modulate:a", 0.20, 3.5).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	sun_tween.tween_property(sun_rays, "modulate:a", 0.40, 3.5).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	
	# 3. ИСПРАВЛЕНО: Золотые блёстки падают СВЕРХУ ВНИЗ по ВСЕЙ ширине экрана
	var vp_size := get_viewport_rect().size
	if vp_size.x < 100: vp_size = Vector2(1920, 1080)
	
	var particles := CPUParticles2D.new()
	particles.name = "GoldenSparkles"
	particles.material = add_mat
	particles.position = Vector2(vp_size.x * 0.5, vp_size.y * 0.5)
	particles.amount = 40
	particles.lifetime = 5.5 # Дольше и медленнее
	particles.preprocess = 2.5
	particles.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	particles.emission_rect_extents = Vector2(maxf(vp_size.x, 1920.0) * 0.5 + 50.0, maxf(vp_size.y, 1080.0) * 0.5 + 50.0)
	
	# Движение строго сверху вниз
	particles.direction = Vector2(0, 1)
	particles.spread = 20.0
	particles.gravity = Vector2(0, 10.0)
	particles.initial_velocity_min = 18.0
	particles.initial_velocity_max = 36.0
	particles.scale_amount_min = 2.0
	particles.scale_amount_max = 4.5
	
	# ИСПРАВЛЕНО: Градиент плавного появления и медленного растворения блёсток (Fade In & Out)
	var p_grad := Gradient.new()
	p_grad.colors = PackedColorArray([
		Color(1.0, 0.90, 0.45, 0.0),   # Рождается из невидимости вверху
		Color(1.0, 0.90, 0.45, 0.65),  # Плавно загорается
		Color(1.0, 0.85, 0.40, 0.60),  # Светится во время падения
		Color(1.0, 0.75, 0.20, 0.0)    # Мягко и медленно тает внизу
	])
	p_grad.offsets = PackedFloat32Array([0.0, 0.15, 0.70, 1.0])
	particles.color_ramp = p_grad
	
	# Круглая мягкая текстура без резких пикселей
	var img := Image.create(16, 16, false, Image.FORMAT_RGBA8)
	var center := Vector2(8, 8)
	for x in 16:
		for y in 16:
			var d := center.distance_to(Vector2(x, y))
			if d <= 7.0:
				var a := clampf(1.0 - (d / 7.0), 0.0, 1.0)
				img.set_pixel(x, y, Color(1, 1, 1, a * a))
	particles.texture = ImageTexture.create_from_image(img)
	_spirit_vfx_container.add_child(particles)
	
# Плавное включение/отключение атмосферного фона
func _check_update_spirit_form_vfx() -> void:
	if _spirit_vfx_container == null:
		return
		
	var is_active := false
	var js: CombatUnit = battle_manager.get_joan_spirit_unit()
	if js and js.is_alive() and bool(js.get_meta("joan_spirit_form", false)):
		is_active = true
		
	if is_active != _spirit_vfx_active:
		_spirit_vfx_active = is_active
		var tween := create_tween()
		if is_active:
			_spirit_vfx_container.visible = true
			tween.tween_property(_spirit_vfx_container, "modulate:a", 1.0, 1.2).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
		else:
			tween.tween_property(_spirit_vfx_container, "modulate:a", 0.0, 0.8).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
			tween.tween_callback(func(): _spirit_vfx_container.visible = false)

# Вспомогательный метод безопасной загрузки текстур свитков
func _load_doceva_scroll_texture(path: String, fallback: Texture2D = null) -> Texture2D:
	var real_p := ProjectSettings.globalize_path(path)
	if FileAccess.file_exists(real_p):
		var s_img := Image.new()
		var err := s_img.load(real_p)
		if err == OK:
			return ImageTexture.create_from_image(s_img)
	if ResourceLoader.exists(path):
		return load(path)
	return fallback

# Процедурная генерация полупрозрачных размытых свитков Зоны Доцевой по углам экрана
# Каскад перекрывающихся непрерывных свитков разной длины и прозрачности в углах экрана
func _init_doceva_zone_vfx() -> void:
	_doceva_vfx_container = Control.new()
	_doceva_vfx_container.name = "DocevaZoneVFX"
	_doceva_vfx_container.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_doceva_vfx_container.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_doceva_vfx_container.modulate.a = 0.0
	_doceva_vfx_container.visible = false

	add_child(_doceva_vfx_container)
	if allies_container:
		move_child(_doceva_vfx_container, allies_container.get_index())

	# Подписка на изменение размеров контейнера / окна для строгого закрепления в углах
	_doceva_vfx_container.resized.connect(_layout_doceva_zone_scrolls)

	# Загрузка текстуры золотистого свечения фона и 5 вариантов свитков
	var tex_glow: Texture2D = _load_doceva_scroll_texture("res://scenes/battle/doceva_corner_glow.png")
	var tex_scrolls: Array[Texture2D] = []
	for i in range(1, 6):
		var t_path := "res://scenes/battle/doceva_top_scroll_%d.png" % i
		var tex := _load_doceva_scroll_texture(t_path)
		tex_scrolls.append(tex)

	var scroll_alphas: Array[float] = [0.35, 0.52, 0.68, 0.82, 0.94]

	# --- ВЕРХНИЙ ЛЕВЫЙ УГОЛ ---
	_doceva_left_group = Control.new()
	_doceva_left_group.name = "LeftScrollGroup"
	_doceva_left_group.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_doceva_vfx_container.add_child(_doceva_left_group)
	_doceva_left_scrolls.clear()

	# 0. Золотистое фоновое свечение в левом углу за свитками
	_doceva_left_glow = TextureRect.new()
	_doceva_left_glow.name = "LeftCornerGlow"
	_doceva_left_glow.texture = tex_glow
	_doceva_left_glow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_doceva_left_glow.modulate = Color(1.0, 0.90, 0.55, 0.45)
	_doceva_left_group.add_child(_doceva_left_glow)

	# 5 переплетающихся свитков, уходящих за пределы экрана
	for i in range(5):
		var s_rect := TextureRect.new()
		s_rect.name = "LeftScroll_%d" % (i + 1)
		s_rect.texture = tex_scrolls[i]
		s_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
		s_rect.modulate.a = scroll_alphas[i]
		_doceva_left_group.add_child(s_rect)
		_doceva_left_scrolls.append(s_rect)

	# --- ВЕРХНИЙ ПРАВЫЙ УГОЛ ---
	_doceva_right_group = Control.new()
	_doceva_right_group.name = "RightScrollGroup"
	_doceva_right_group.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_doceva_vfx_container.add_child(_doceva_right_group)
	_doceva_right_scrolls.clear()

	# 0. Золотистое фоновое свечение в правом углу за свитками
	_doceva_right_glow = TextureRect.new()
	_doceva_right_glow.name = "RightCornerGlow"
	_doceva_right_glow.texture = tex_glow
	_doceva_right_glow.flip_h = true
	_doceva_right_glow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_doceva_right_glow.modulate = Color(1.0, 0.90, 0.55, 0.45)
	_doceva_right_group.add_child(_doceva_right_glow)

	for i in range(5):
		var s_rect := TextureRect.new()
		s_rect.name = "RightScroll_%d" % (i + 1)
		s_rect.texture = tex_scrolls[i]
		s_rect.flip_h = true
		s_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
		s_rect.modulate.a = scroll_alphas[i]
		_doceva_right_group.add_child(s_rect)
		_doceva_right_scrolls.append(s_rect)

	# Расчет позиций строго вокруг верхних углов (прижаты ближе к углам)
	_layout_doceva_zone_scrolls()

	# Мягкое пульсирующее дыхание золотистого свечения фона
	var tw_glow := create_tween().set_loops()
	tw_glow.tween_property(_doceva_left_glow, "modulate:a", 0.60, 4.2).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tw_glow.parallel().tween_property(_doceva_right_glow, "modulate:a", 0.60, 4.2).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tw_glow.tween_property(_doceva_left_glow, "modulate:a", 0.32, 4.2).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tw_glow.parallel().tween_property(_doceva_right_glow, "modulate:a", 0.32, 4.2).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)

	# Новая плавная органическая анимация парения и покачивания (многомерное скольжение и дыхание слоёв)
	# 1. Слой 1 (внешнее полотно): волнообразный диагональный дрейф
	if _doceva_left_scrolls.size() > 0 and _doceva_right_scrolls.size() > 0:
		var tw1 := create_tween().set_loops()
		tw1.tween_property(_doceva_left_scrolls[0], "position", Vector2(1.8, -1.4), 5.8).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		tw1.parallel().tween_property(_doceva_right_scrolls[0], "position", Vector2(-1.8, -1.4), 5.8).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		tw1.tween_property(_doceva_left_scrolls[0], "position", Vector2(-1.8, 1.4), 5.8).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		tw1.parallel().tween_property(_doceva_right_scrolls[0], "position", Vector2(1.8, 1.4), 5.8).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)

	# 2. Слой 2 (промежуточное полотно): мягкое вращательное покачивание (наклон)
	if _doceva_left_scrolls.size() > 1 and _doceva_right_scrolls.size() > 1:
		var tw2 := create_tween().set_loops()
		tw2.tween_property(_doceva_left_scrolls[1], "rotation", deg_to_rad(0.9), 4.9).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		tw2.parallel().tween_property(_doceva_right_scrolls[1], "rotation", deg_to_rad(-0.9), 4.9).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		tw2.tween_property(_doceva_left_scrolls[1], "rotation", deg_to_rad(-0.9), 4.9).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		tw2.parallel().tween_property(_doceva_right_scrolls[1], "rotation", deg_to_rad(0.9), 4.9).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)

	# 3. Слой 3 (струящийся талисман): вертикальное парение
	if _doceva_left_scrolls.size() > 2 and _doceva_right_scrolls.size() > 2:
		var tw3 := create_tween().set_loops()
		tw3.tween_property(_doceva_left_scrolls[2], "position:y", -2.4, 5.3).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		tw3.parallel().tween_property(_doceva_right_scrolls[2], "position:y", -2.4, 5.3).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		tw3.tween_property(_doceva_left_scrolls[2], "position:y", 2.4, 5.3).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		tw3.parallel().tween_property(_doceva_right_scrolls[2], "position:y", 2.4, 5.3).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)

	# 4. Слой 4 (внутренний талисман): горизонтальное скольжение
	if _doceva_left_scrolls.size() > 3 and _doceva_right_scrolls.size() > 3:
		var tw4 := create_tween().set_loops()
		tw4.tween_property(_doceva_left_scrolls[3], "position:x", -2.6, 4.4).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		tw4.parallel().tween_property(_doceva_right_scrolls[3], "position:x", 2.6, 4.4).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		tw4.tween_property(_doceva_left_scrolls[3], "position:x", 2.6, 4.4).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		tw4.parallel().tween_property(_doceva_right_scrolls[3], "position:x", -2.6, 4.4).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)

	# 5. Слой 5 (компактная внутренняя дуга в самом углу): мягкое пульсирующее дыхание
	if _doceva_left_scrolls.size() > 4 and _doceva_right_scrolls.size() > 4:
		var tw5 := create_tween().set_loops()
		tw5.tween_property(_doceva_left_scrolls[4], "scale", Vector2(1.02, 1.02), 3.9).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		tw5.parallel().tween_property(_doceva_right_scrolls[4], "scale", Vector2(1.02, 1.02), 3.9).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		tw5.tween_property(_doceva_left_scrolls[4], "scale", Vector2(1.0, 1.0), 3.9).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		tw5.parallel().tween_property(_doceva_right_scrolls[4], "scale", Vector2(1.0, 1.0), 3.9).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)

	# Активация Зоны сразу с начала боя (если техника Доцевой уже развернула Зону)
	# Прозрачность контейнера установлена на уровне (modulate.a = 0.45) для мягкого виньетирования
	var doceva: CombatUnit = battle_manager.get_dotseva_crimson_tears_unit()
	if doceva and doceva.is_alive() and bool(doceva.get_meta("doceva_tears_zone_active", false)):
		_doceva_vfx_active = true
		_layout_doceva_zone_scrolls()
		_doceva_vfx_container.visible = true
		_doceva_vfx_container.modulate.a = 0.45

# Динамическая расстановка свитков вокруг ВЕРХНИХ УГЛОВ ЭКРАНА (прижаты ближе к углам)
# Каждый свиток выходит за экран (x < 0 или x > sw) и уходит за верх (y < 0) — никаких срезов на экране!
func _layout_doceva_zone_scrolls() -> void:
	if _doceva_vfx_container == null:
		return
	var sw: float = _doceva_vfx_container.size.x
	var sh: float = _doceva_vfx_container.size.y
	if sw < 100.0 or sh < 100.0:
		var vp := get_viewport_rect().size
		sw = maxf(vp.x, 1280.0)
		sh = maxf(vp.y, 720.0)

	var base_sc: float = clampf(sh / 920.0, 0.70, 1.15)
	var w_sc: float = 480.0 * base_sc

	# --- ВЕРХНИЙ ЛЕВЫЙ УГОЛ (Position: (0, 0)) ---
	if _doceva_left_group:
		_doceva_left_group.position = Vector2(0, 0)
	if is_instance_valid(_doceva_left_glow):
		_doceva_left_glow.scale = Vector2(base_sc, base_sc)
		_doceva_left_glow.position = Vector2(0, 0)
	for s_rect in _doceva_left_scrolls:
		if is_instance_valid(s_rect):
			s_rect.scale = Vector2(base_sc, base_sc)
			s_rect.pivot_offset = Vector2(0, 0)
			s_rect.position = Vector2(0, 0)

	# --- ВЕРХНИЙ ПРАВЫЙ УГОЛ (Position: (sw - w_sc, 0)) ---
	if _doceva_right_group:
		_doceva_right_group.position = Vector2(sw - w_sc, 0)
	if is_instance_valid(_doceva_right_glow):
		_doceva_right_glow.scale = Vector2(base_sc, base_sc)
		_doceva_right_glow.position = Vector2(0, 0)
	for s_rect in _doceva_right_scrolls:
		if is_instance_valid(s_rect):
			s_rect.scale = Vector2(base_sc, base_sc)
			s_rect.pivot_offset = Vector2(480.0, 0)
			s_rect.position = Vector2(0, 0)

func _check_update_doceva_zone_vfx() -> void:
	if _doceva_vfx_container == null:
		return
	var is_active := false
	var doceva: CombatUnit = battle_manager.get_dotseva_crimson_tears_unit()
	if doceva and doceva.is_alive() and bool(doceva.get_meta("doceva_tears_zone_active", false)):
		is_active = true

	if is_active != _doceva_vfx_active:
		_doceva_vfx_active = is_active
		var tween := create_tween()
		if is_active:
			_layout_doceva_zone_scrolls()
			_doceva_vfx_container.visible = true
			# Размытые нежные свитки в верхних углах с повышенной прозрачностью (modulate.a = 0.40)
			tween.tween_property(_doceva_vfx_container, "modulate:a", 0.40, 1.0).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
		else:
			tween.tween_property(_doceva_vfx_container, "modulate:a", 0.0, 0.8).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
			tween.tween_callback(func(): _doceva_vfx_container.visible = false)

func _restore_memosprite_targeting(u: Memosprite) -> void:
	action_panel.hide()
	if u.has_meta("ego_ready_for_reality"):
		_target_mode = "ego_reality"
		_selecting_target = true
		_set_target_buttons_visible(true, false)
		battle_manager._waiting_for_player = true
		_on_log("[❄ %s: Выберите цель для умения «Реальность»!]" % u.display_name)
		_update_targeting_visuals()
	elif u.id == "hiki_memosprite" and bool(u.get_meta("hiki_next_ddos", false)):
		_target_mode = "hiki_ddos"
		_selecting_target = true
		_set_target_buttons_visible(true, false)
		battle_manager._waiting_for_player = true
		var _hiki_enemies := battle_manager.get_living_enemies()
		if not _hiki_enemies.is_empty():
			_selected_target_unit = _hiki_enemies[0]
		_on_log("[💥 Х.И.К.И.: Выберите центральную цель для «ДДоС-атака»!]")
		_update_targeting_visuals()
	elif u.owner != null and u.owner.id == "matvey_sky_guardian" and bool(u.get_meta("special_skill_ready", false)):
		battle_manager._waiting_for_player = true
		if u.id in ["rimes_memosprite", "rimes"] or u.display_name == "Раймс":
			_target_mode = "rimes_special"
			_selecting_target = true
			_set_target_buttons_visible(true, false)
			var best_e: CombatUnit = null
			for e in battle_manager.get_living_enemies():
				if best_e == null or e.stats.hp > best_e.stats.hp:
					best_e = e
			_selected_target_unit = best_e
			_on_log("[🔮 %s: Выберите цель для Особого Навыка «Раньше это было моей Ультой»!]" % u.display_name)
		else:
			_target_mode = "hikari_clouds_away"
			_selecting_target = true
			_set_target_buttons_visible(false, true)
			_selected_target_unit = u.owner
			_on_log("[☀️ %s: Подтвердите цель (%s) для Особого Навыка «Тучи прочь»!]" % [u.display_name, u.owner.display_name])
		_update_targeting_visuals()
	else:
		_target_mode = ""
		_selecting_target = false
		_set_target_buttons_visible(false, false)
		battle_manager._waiting_for_player = false

# Зона «Олимп» (Матвей • Хранитель небес) - мягкое золотисто-небесное сияние и парящие частицы
func _init_olymp_zone_vfx() -> void:
	_olymp_vfx_container = Control.new()
	_olymp_vfx_container.name = "OlympZoneVFX"
	_olymp_vfx_container.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_olymp_vfx_container.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_olymp_vfx_container.modulate.a = 0.0
	_olymp_vfx_container.visible = false

	add_child(_olymp_vfx_container)
	if allies_container:
		move_child(_olymp_vfx_container, allies_container.get_index())

	var add_mat := CanvasItemMaterial.new()
	add_mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD

	# 1. Мягкий золотистый ореол по краям экрана
	var vignette := TextureRect.new()
	vignette.name = "OlympVignette"
	vignette.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	vignette.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vignette.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	vignette.stretch_mode = TextureRect.STRETCH_SCALE
	vignette.material = add_mat

	var rad_grad := Gradient.new()
	rad_grad.colors = PackedColorArray([
		Color(1.0, 0.95, 0.65, 0.0),
		Color(1.0, 0.92, 0.60, 0.04),
		Color(0.95, 0.82, 0.35, 0.16)
	])
	rad_grad.offsets = PackedFloat32Array([0.0, 0.55, 1.0])
	var rad_tex := GradientTexture2D.new()
	rad_tex.gradient = rad_grad
	rad_tex.fill = GradientTexture2D.FILL_RADIAL
	rad_tex.fill_from = Vector2(0.5, 0.5)
	rad_tex.fill_to = Vector2(1.0, 1.0)
	vignette.texture = rad_tex
	_olymp_vfx_container.add_child(vignette)

	var vig_tween := create_tween().set_loops()
	vig_tween.tween_property(vignette, "modulate:a", 0.70, 3.2).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	vig_tween.tween_property(vignette, "modulate:a", 1.0, 3.2).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)

	# 2. Нежные парящие золотые частицы Олимпа
	var vp_size := get_viewport_rect().size
	if vp_size.x < 100: vp_size = Vector2(1920, 1080)

	var particles := CPUParticles2D.new()
	particles.name = "OlympAscendingSparks"
	particles.material = add_mat
	particles.position = Vector2(vp_size.x * 0.5, vp_size.y * 0.5)
	particles.amount = 26
	particles.lifetime = 5.0
	particles.preprocess = 2.0
	particles.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	particles.emission_rect_extents = Vector2(maxf(vp_size.x, 1920.0) * 0.5 + 40.0, maxf(vp_size.y, 1080.0) * 0.5 + 40.0)

	particles.direction = Vector2(0, -1)
	particles.spread = 22.0
	particles.gravity = Vector2(0, -6.0)
	particles.initial_velocity_min = 14.0
	particles.initial_velocity_max = 28.0
	particles.scale_amount_min = 2.0
	particles.scale_amount_max = 4.0

	var p_grad := Gradient.new()
	p_grad.colors = PackedColorArray([
		Color(1.0, 0.95, 0.70, 0.0),
		Color(1.0, 0.92, 0.60, 0.50),
		Color(1.0, 0.85, 0.40, 0.45),
		Color(1.0, 0.75, 0.25, 0.0)
	])
	p_grad.offsets = PackedFloat32Array([0.0, 0.20, 0.75, 1.0])
	particles.color_ramp = p_grad

	var img := Image.create(16, 16, false, Image.FORMAT_RGBA8)
	var center := Vector2(8, 8)
	for x in 16:
		for y in 16:
			var d := center.distance_to(Vector2(x, y))
			if d <= 7.0:
				var a := clampf(1.0 - (d / 7.0), 0.0, 1.0)
				img.set_pixel(x, y, Color(1, 1, 1, a * a))
	particles.texture = ImageTexture.create_from_image(img)
	_olymp_vfx_container.add_child(particles)

func _check_update_musienko_ld_zone_vfx() -> void:
	var mus_u := battle_manager.get_musienko_light_devourer_unit() if battle_manager != null else null
	var active := MusienkoLightDevourerAbilities.is_zone_active(mus_u)
	if active and _musienko_ld_zone_vfx == null:
		_musienko_ld_zone_vfx = MusienkoLDZoneVFXScript.new()
		add_child(_musienko_ld_zone_vfx)
	if _musienko_ld_zone_vfx != null and is_instance_valid(_musienko_ld_zone_vfx):
		_musienko_ld_zone_vfx.set_zone_active(active)

	var emp_boss := EmpyreanSpiritDotsevaBoss.get_boss_unit(battle_manager) if battle_manager != null else null
	if emp_boss != null:
		if _empyrean_dotseva_vfx == null or not is_instance_valid(_empyrean_dotseva_vfx):
			_empyrean_dotseva_vfx = EmpyreanDotsevaBossVFXScript.new()
			add_child(_empyrean_dotseva_vfx)
		_empyrean_dotseva_vfx.sync_boss_state(emp_boss)
		if bool(battle_manager.get_meta("pending_empyrean_dotseva_warning", false)):
			var sg_open: bool = star_guide_modal_root != null and is_instance_valid(star_guide_modal_root)
			if not sg_open:
				battle_manager.set_meta("pending_empyrean_dotseva_warning", false)
				var refl_u := EmpyreanSpiritDotsevaBoss.get_reflection_unit(battle_manager)
				var r_name: String = refl_u.display_name if refl_u != null else "Отражение"
				_empyrean_dotseva_vfx.show_phase1_warning(r_name)

func _check_update_olymp_zone_vfx() -> void:
	_check_update_musienko_ld_zone_vfx()
	if _olymp_vfx_container == null:
		return
	var is_active := MatveySkyGuardianAbilities.is_olymp_zone_active(battle_manager)
	if is_active != _olymp_zone_vfx_active:
		_olymp_zone_vfx_active = is_active
		var tween := create_tween()
		if is_active:
			_olymp_vfx_container.visible = true
			tween.tween_property(_olymp_vfx_container, "modulate:a", 1.0, 1.0).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
		else:
			tween.tween_property(_olymp_vfx_container, "modulate:a", 0.0, 0.8).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
			tween.tween_callback(func(): _olymp_vfx_container.visible = false)

func _update_lenskaya_antimatter_card_vfx(unit: CombatUnit, panel: PanelContainer) -> void:
	if not is_instance_valid(panel):
		return
		
	var has_keeper := panel.has_node("LenskayaKeeperOrbs")
	var has_warrior := panel.has_node("LenskayaWarriorLightning")
	var has_aura := panel.has_node("KeeperSpeedAura")
	
	if not unit.is_alive():
		if has_keeper:
			panel.get_node("LenskayaKeeperOrbs").queue_free()
		if has_warrior:
			panel.get_node("LenskayaWarriorLightning").queue_free()
		if has_aura:
			panel.get_node("KeeperSpeedAura").queue_free()
		return

	# Навык E Хранитель Ничто: светящаяся фиолетовая рамка со скоростью
	var spd_buff: int = int(unit.get_meta("lenskaya_am_spd_buff_turns", 0))
	if spd_buff > 0:
		if not has_aura:
			var aura := KeeperSpeedAura.new(panel)
			panel.add_child(aura)
	else:
		if has_aura:
			panel.get_node("KeeperSpeedAura").queue_free()

	# Навык E Воин Небытия: полупрозрачность в состоянии "В изнанке"
	var in_inv := bool(unit.get_meta("lenskaya_am_in_inverted", false))
	if in_inv:
		panel.modulate.a = 0.38

	var stance: String = String(unit.get_meta("lenskaya_am_stance", "none"))
	match stance:
		"keeper":
			if has_warrior:
				panel.get_node("LenskayaWarriorLightning").queue_free()
			if not has_keeper:
				var orbs := LenskayaKeeperOrbs.new(panel)
				panel.add_child(orbs)
		"warrior":
			if has_keeper:
				panel.get_node("LenskayaKeeperOrbs").queue_free()
			if not has_warrior:
				var lightning := LenskayaWarriorLightning.new(panel)
				panel.add_child(lightning)
		_:
			if has_keeper:
				panel.get_node("LenskayaKeeperOrbs").queue_free()
			if has_warrior:
				panel.get_node("LenskayaWarriorLightning").queue_free()

# Интерактивная Сверхспособность Катарины: серия из 3 ударов (2 Секущих + 1 Рвущий)
func _handle_katarina_ult_target_press(katarina: CombatUnit, target: CombatUnit) -> void:
	var in_murmur := bool(katarina.get_meta("katarina_blood_murmur", false))
	if in_murmur:
		# Цель фиксируется: все последующие удары серии проводятся ТОЛЬКО по изначально выбранной цели
		var locked_target: CombatUnit = katarina.get_meta("katarina_blood_murmur_target", null)
		if locked_target != null and locked_target.is_alive():
			target = locked_target
		elif target == null or not target.is_alive():
			var living := battle_manager.get_living_enemies()
			if living.is_empty():
				_end_katarina_interactive_ult(katarina)
				return
			target = living[0]
			katarina.set_meta("katarina_blood_murmur_target", target)
	else:
		if target == null or not target.is_alive():
			var living := battle_manager.get_living_enemies()
			if living.is_empty():
				_end_katarina_interactive_ult(katarina)
				return
			target = living[0]

	if not in_murmur:
		# Нажатие 1: Активация и 1-й Секущий удар
		katarina.spend_energy(katarina.max_energy)

		# Однократные триггеры конусов при ультимейте
		for ally in battle_manager.allies:
			if ally.is_alive() and ally != katarina and ally.get_meta("light_cone_id", "") == "touch_waking_world":
				var energy_gain := ally.max_energy * 0.08
				battle_manager.gain_energy_with_err(ally, energy_gain)
				battle_manager.log_message("Конус «Коснись...»: %s получил %d энергии за ульт Катарины." % [ally.display_name, int(energy_gain)])

		if katarina.get_meta("light_cone_id", "") == "medical_smell":
			katarina.set_meta("medical_smell_healing_turns", 2)

		if katarina.get_meta("light_cone_id", "") == "archive":
			katarina.statuses.self_atk_buff_percent += 0.30
			katarina.set_meta("archive_buff_turns", 2)
			battle_manager.log_message("Конус Архив: СА %s повышена на 30%% на 2 хода!" % katarina.display_name)

		KatarinaAbilities.start_ultimate_sequence(katarina, target, battle_manager)

		_selecting_target = true
		_set_target_buttons_visible(true, false)
		_on_log("[Катарина: Секущий удар (1/2) нанесён! Нажмите на цель ещё раз для 2-го удара]")
		for u in _unit_panels:
			_refresh_unit_panel(u)
		_refresh_action_bar()
		return

	var step: int = int(katarina.get_meta("katarina_blood_murmur_step", 0))
	if step == 1:
		# Нажатие 2: 2-й Секущий удар
		KatarinaAbilities.execute_murmur_hit(katarina, target, battle_manager)
		_selecting_target = true
		_set_target_buttons_visible(true, false)
		_on_log("[Катарина: Секущий удар (2/2) нанесён! Нажмите на цель для финального Рвущего удара]")
		for u in _unit_panels:
			_refresh_unit_panel(u)
		_refresh_action_bar()
		return
	else:
		# Нажатие 3: Рвущий удар (финал)
		KatarinaAbilities.execute_murmur_hit(katarina, target, battle_manager)
		_on_log("[Катарина: Рвущий удар нанесён! Серия Сверхспособности завершена.]")
		_end_katarina_interactive_ult(katarina)

func _end_katarina_interactive_ult(katarina: CombatUnit) -> void:
	_selecting_target = false
	_set_target_buttons_visible(false, false)
	# Сброс текста кнопок целей для всех противников
	for u in _unit_panels:
		if not u.is_ally:
			var panel: PanelContainer = _unit_panels[u]
			var vbox: VBoxContainer = panel.get_child(0)
			var btn: Button = vbox.get_node("TargetButton")
			btn.text = "🎯 Выбрать целью"

	if katarina.get_meta("light_cone_id", "") == "history_soaked_in_blood":
		katarina.remove_meta("blood_soaked_hit_targets")
		if bool(katarina.get_meta("blood_soaked_ult_triggered", false)):
			katarina.remove_meta("blood_soaked_ult_triggered")
			katarina.set_meta("blood_soaked_recorded_dmg", 0.0)
			battle_manager.log_message("🩸 Конус «История, вымоченная в крови»: Накопленный урон очищен после Сверхспособности.")
			battle_manager.unit_updated.emit(katarina)

	battle_manager.set_meta("is_selecting_ult_target", false)
	battle_manager.evaluate_feel_my_presence(katarina)
	battle_manager.check_joan_talent_trigger()

	if _original_active_unit:
		battle_manager.current_unit = _original_active_unit
		_is_ally_turn_active = _original_active_unit.is_ally and _original_active_unit.is_alive()
		var restored_u: CombatUnit = _original_active_unit
		_original_active_unit = null
		if restored_u is Memosprite:
			_restore_memosprite_targeting(restored_u as Memosprite)
		else:
			_target_mode = ""
			_update_action_buttons(battle_manager.current_unit)
	else:
		_target_mode = ""

	if battle_manager != null and battle_manager.battle_mode.begins_with("pure_fiction_"):
		_reconcile_enemy_panels()

	for u in _unit_panels:
		_refresh_unit_panel(u)
	_refresh_action_bar()
	battle_manager._check_battle_end()

func _handle_dyad_ult_target_press(dyad: CombatUnit, target: CombatUnit) -> void:
	var in_ult := bool(dyad.get_meta("dyad_in_interactive_ult", false))
	if in_ult:
		var locked_target: CombatUnit = dyad.get_meta("dyad_ult_target", null)
		if locked_target != null and locked_target.is_alive():
			target = locked_target
		elif target == null or not target.is_alive():
			var living := battle_manager.get_living_enemies()
			if living.is_empty():
				_end_dyad_interactive_ult(dyad)
				return
			target = living[0]
			dyad.set_meta("dyad_ult_target", target)
	else:
		if target == null or not target.is_alive():
			var living := battle_manager.get_living_enemies()
			if living.is_empty():
				_end_dyad_interactive_ult(dyad)
				return
			target = living[0]

	if not in_ult:
		if dyad.energy >= dyad.max_energy:
			dyad.spend_energy(dyad.max_energy)
		dyad.set_meta("dyad_ult_target", target)
		_selected_target_unit = target
		var DyadClass = load("res://scripts/characters/dyad.gd")
		DyadClass.start_ultimate_sequence(dyad, target, battle_manager)
		var remaining := int(dyad.get_meta("dyad_ult_remaining_observer", 0))
		if remaining <= 0:
			_end_dyad_interactive_ult(dyad)
			return
		
		_target_mode = "ult"
		_selecting_target = true
		_set_target_buttons_visible(true, false)
		_selected_target_unit = target
		_update_dyad_target_button_text(target, "💖 Любовь", remaining)
		_update_targeting_visuals()
		_on_log("[Диада: Удар «Ненависть» нанесён! Нажмите на цель для удара «Любовь» (Осталось Наблюдателя: %d)]" % remaining)
		for u in _unit_panels:
			_refresh_unit_panel(u)
		_refresh_action_bar()
		return

	var DyadClass2 = load("res://scripts/characters/dyad.gd")
	var cont: bool = DyadClass2.execute_next_interactive_strike(dyad, target, battle_manager)
	if cont:
		var next_strike: String = String(dyad.get_meta("dyad_ult_next_strike", "love"))
		var rem: int = int(dyad.get_meta("dyad_ult_remaining_observer", 0))
		var strike_label := "💖 Любовь" if next_strike == "love" else "🖤 Ненависть"
		_target_mode = "ult"
		_selecting_target = true
		_set_target_buttons_visible(true, false)
		_selected_target_unit = target
		_update_dyad_target_button_text(target, strike_label, rem)
		_update_targeting_visuals()
		_on_log("[Диада: Удар нанесён! Нажмите на цель для удара «%s» (Осталось Наблюдателя: %d)]" % [strike_label, rem])
		for u in _unit_panels:
			_refresh_unit_panel(u)
		_refresh_action_bar()
	else:
		_end_dyad_interactive_ult(dyad)

func _update_dyad_target_button_text(target: CombatUnit, strike_name: String, remaining: int) -> void:
	for u in _unit_panels:
		if not u.is_ally:
			var panel: PanelContainer = _unit_panels[u]
			var vbox: VBoxContainer = panel.get_child(0)
			var btn: Button = vbox.get_node("TargetButton")
			if u == target:
				btn.text = "%s (%d)" % [strike_name, remaining]
				btn.disabled = false
				btn.visible = true
			else:
				btn.text = "🎯 Выбрать целью"
				btn.disabled = true
				btn.visible = false

func _end_dyad_interactive_ult(dyad: CombatUnit) -> void:
	_selecting_target = false
	_set_target_buttons_visible(false, false)
	for u in _unit_panels:
		if not u.is_ally:
			var panel: PanelContainer = _unit_panels[u]
			var vbox: VBoxContainer = panel.get_child(0)
			var btn: Button = vbox.get_node("TargetButton")
			btn.text = "🎯 Выбрать целью"
			btn.disabled = false
			btn.visible = false

	var DyadClass = load("res://scripts/characters/dyad.gd")
	DyadClass.attacker_cleanup_ult_state(dyad)
	battle_manager.set_meta("is_selecting_ult_target", false)

	if _original_active_unit:
		battle_manager.current_unit = _original_active_unit
		_is_ally_turn_active = _original_active_unit.is_ally and _original_active_unit.is_alive()
		var _restored_u: CombatUnit = _original_active_unit
		_original_active_unit = null
		_target_mode = ""
		_update_action_buttons(battle_manager.current_unit)
	else:
		_is_ally_turn_active = false
		_target_mode = ""
	_update_all_card_modulates(true)
	_refresh_action_bar()

# Оверлей порогов и затемнённых зон Катарины на HP-баре врагов
class KatarinaThresholdsOverlay extends Control:
	var battle_manager: BattleManager = null
	var target_unit: CombatUnit = null

	func _init(bm: BattleManager, u: CombatUnit) -> void:
		name = "KatarinaThresholdsOverlay"
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		battle_manager = bm
		target_unit = u

	func _draw() -> void:
		if battle_manager == null or target_unit == null or target_unit.is_ally:
			return
		var kat := battle_manager.get_katarina_unit()
		if kat == null or not kat.is_alive():
			return

		var w := size.x
		var h := size.y
		if w <= 0.0 or h <= 0.0:
			return

		# Затемнённые отрезки: [60%..45%], [5%..0%]
		var dark_shade := Color(0.02, 0.02, 0.05, 0.60)
		draw_rect(Rect2(0.0, 0.0, 0.05 * w, h), dark_shade)
		draw_rect(Rect2(0.45 * w, 0.0, 0.15 * w, h), dark_shade)

		# Красные пороги: 60%, 5%
		var line_col := Color(1.0, 0.22, 0.22, 0.95)
		var shadow_col := Color(0.0, 0.0, 0.0, 0.8)

		var thresholds: Array[float] = [0.60, 0.05]
		for pct: float in thresholds:
			var px: float = pct * w
			draw_line(Vector2(px - 1.0, 0.0), Vector2(px - 1.0, h), shadow_col, 1.0)
			draw_line(Vector2(px + 1.0, 0.0), Vector2(px + 1.0, h), shadow_col, 1.0)
			draw_line(Vector2(px, 0.0), Vector2(px, h), line_col, 2.0)
			draw_line(Vector2(px - 2.5, 0.0), Vector2(px + 2.5, 0.0), line_col, 2.0)
			draw_line(Vector2(px - 2.5, h), Vector2(px + 2.5, h), line_col, 2.0)

# === ЭФФЕКТЫ ЛЕНСКОЙ: ХРАНИТЕЛЬ НИЧТО, ВОИН НЕБЫТИЯ, УНИЧТОЖЕНИЕ СВЕРХНОВОЙ ===

class LenskayaKeeperOrbs extends Control:
	var _time: float = 0.0
	var _parent_panel: PanelContainer = null
	
	var _orb_in_orbit: Array[bool] = [true, true, true, true, true, true, true, true]
	var _respawn_alpha: float = 1.0
	var _is_respawning: bool = false
	
	func _init(panel: PanelContainer) -> void:
		_parent_panel = panel
		name = "LenskayaKeeperOrbs"
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		
	func _process(delta: float) -> void:
		_time += delta
		if _is_respawning:
			_respawn_alpha += delta * 1.6
			if _respawn_alpha >= 1.0:
				_respawn_alpha = 1.0
				_is_respawning = false
				for i in range(8):
					_orb_in_orbit[i] = true
		queue_redraw()

	func peel_off_orb(idx: int) -> Vector2:
		var i := idx % 8
		_orb_in_orbit[i] = false
		queue_redraw()
		return get_orb_global_pos(i)

	func start_respawn() -> void:
		_is_respawning = true
		_respawn_alpha = 0.0
		for i in range(8):
			_orb_in_orbit[i] = true
		queue_redraw()

	func get_orb_global_pos(i: int) -> Vector2:
		if not is_instance_valid(_parent_panel):
			return global_position
		var p_size: Vector2 = _parent_panel.size
		if p_size.x <= 0.0 or p_size.y <= 0.0:
			p_size = Vector2(160.0, 220.0)
		var center: Vector2 = p_size * 0.5
		var rx: float = p_size.x * 0.52 + 8.0
		var ry: float = p_size.y * 0.48 + 8.0
		var orb_count := 8
		var angle: float = _time * 0.25 + float(i) * (TAU / float(orb_count))
		var bobbing: float = sin(_time * 1.6 + float(i) * 1.2) * 6.0
		var local_pos := center + Vector2(cos(angle) * rx, sin(angle) * ry + bobbing)
		return global_position + local_pos
		
	func _draw() -> void:
		if not is_instance_valid(_parent_panel):
			return
		var p_size: Vector2 = _parent_panel.size
		if p_size.x <= 0.0 or p_size.y <= 0.0:
			p_size = Vector2(160.0, 220.0)
		var center: Vector2 = p_size * 0.5
		# Радиус орбиты ближе к Ленской (облегает карточку)
		var rx: float = p_size.x * 0.52 + 8.0
		var ry: float = p_size.y * 0.48 + 8.0
		
		var orb_count := 8
		for i in range(orb_count):
			if not _orb_in_orbit[i]:
				continue
			var angle: float = _time * 0.25 + float(i) * (TAU / float(orb_count))
			var bobbing: float = sin(_time * 1.6 + float(i) * 1.2) * 6.0
			var orb_pos: Vector2 = center + Vector2(cos(angle) * rx, sin(angle) * ry + bobbing)
			
			var pulse: float = 0.88 + 0.12 * sin(_time * 2.0 + float(i))
			var a_mult: float = _respawn_alpha
			# Полупрозрачные мистические чёрно-фиолетовые сферы
			# 1. Внешний рассеянный фиолетовый ореол
			draw_circle(orb_pos, 30.0 * pulse, Color(0.35, 0.05, 0.60, 0.08 * a_mult))
			# 2. Среднее фиолетовое сияние
			draw_circle(orb_pos, 20.0 * pulse, Color(0.55, 0.15, 0.85, 0.14 * a_mult))
			# 3. Энергетическое кольцо
			draw_arc(orb_pos, 14.0 * pulse, 0.0, TAU, 28, Color(0.75, 0.35, 1.0, 0.22 * a_mult), 1.8)
			# 4. Полупрозрачное тёмное ядро пустоты
			draw_circle(orb_pos, 9.5 * pulse, Color(0.04, 0.01, 0.09, 0.26 * a_mult))
			# 5. Тонкий мистический блик
			draw_circle(orb_pos + Vector2(-2.8, -2.8), 2.5, Color(0.95, 0.85, 1.0, 0.35 * a_mult))

class LenskayaWarriorLightning extends Control:
	var _parent_panel: PanelContainer = null
	var _timer: float = 0.0
	var _next_flash: float = 0.6
	var _active_bolts: Array[Dictionary] = []
	var _had_bolts_last_frame: bool = false
	
	func _init(panel: PanelContainer) -> void:
		_parent_panel = panel
		name = "LenskayaWarriorLightning"
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		_next_flash = randf_range(0.5, 1.0)

	func _process(delta: float) -> void:
		var need_redraw := false
		_timer += delta
		
		# Затухание молний
		var remaining: Array[Dictionary] = []
		for b in _active_bolts:
			b.alpha -= delta * 4.8
			if b.alpha > 0.0:
				remaining.append(b)
				need_redraw = true
		_active_bolts = remaining
		
		# Заряженный ритм: 1-2 резкие молнии каждые 0.35 - 0.70 сек
		if _timer >= _next_flash:
			_timer = 0.0
			_next_flash = randf_range(0.35, 0.70)
			var count := 1 if randf() < 0.40 else 2
			for c in range(count):
				_spawn_single_sharp_bolt()
			need_redraw = true
				
		var has_active := not _active_bolts.is_empty()
		if has_active or need_redraw or _had_bolts_last_frame:
			queue_redraw()
		_had_bolts_last_frame = has_active
			
	func _spawn_single_sharp_bolt() -> void:
		if not is_instance_valid(_parent_panel):
			return
		var p_size: Vector2 = _parent_panel.size
		if p_size.x <= 0.0 or p_size.y <= 0.0:
			p_size = Vector2(160.0, 220.0)
			
		var center := p_size * 0.5
		var angle := randf_range(0.0, TAU)
		var dir := Vector2(cos(angle), sin(angle)).normalized()
		var start := center + dir * randf_range(p_size.x * 0.20, p_size.x * 0.40)
		
		var pts := PackedVector2Array()
		pts.append(start)
		var cur := start
		var steps := randi_range(3, 5)
		var step_len := randf_range(20.0, 32.0)
		var branches: Array[PackedVector2Array] = []
		
		for s in range(steps):
			var angle_offset := randf_range(-0.85, 0.85)
			var step_dir := dir.rotated(angle_offset)
			cur += step_dir * step_len
			pts.append(cur)
			
			if randf() < 0.25:
				var b_pts := PackedVector2Array()
				var b_cur := cur
				b_pts.append(b_cur)
				var b_dir := step_dir.rotated(randf_range(-0.9, 0.9))
				for bs in range(2):
					b_cur += b_dir * randf_range(12.0, 18.0)
					b_pts.append(b_cur)
				branches.append(b_pts)
				
		var bolt_width: float = randf_range(1.8, 2.6)
		_active_bolts.append({
			"pts": pts,
			"branches": branches,
			"alpha": 1.0,
			"width": bolt_width
		})

	func _draw() -> void:
		for b in _active_bolts:
			var a: float = b.alpha
			var pts: PackedVector2Array = b.pts
			if pts.size() >= 2:
				var w: float = b.width
				# Нежный полупрозрачный фиолетовый ореол
				draw_polyline(pts, Color(0.65, 0.15, 0.95, a * 0.25), w + 3.0)
				# Острая фиолетовая грань
				draw_polyline(pts, Color(0.85, 0.35, 1.0, a * 0.50), w + 1.0)
				# Чёрная сердцевина
				draw_polyline(pts, Color(0.04, 0.01, 0.08, a * 0.65), maxf(1.0, w - 0.8))
				# Тонкий блик
				draw_polyline(pts, Color(0.95, 0.90, 1.0, a * 0.40), 0.8)

			var branches: Array = b.get("branches", [])
			for br in branches:
				var b_pts: PackedVector2Array = br
				if b_pts.size() >= 2:
					var bw: float = maxf(1.0, b.width * 0.5)
					draw_polyline(b_pts, Color(0.65, 0.15, 0.95, a * 0.20), bw + 2.0)
					draw_polyline(b_pts, Color(0.85, 0.35, 1.0, a * 0.40), bw)
					draw_polyline(b_pts, Color(0.04, 0.01, 0.08, a * 0.55), 0.8)

class SupernovaCraterDecal extends Control:
	var _alpha: float = 0.0
	var _target_alpha: float = 0.70
	var _fading_out: bool = false
	var _parent_panel: PanelContainer = null
	var _time: float = 0.0
	var _cracks: Array[PackedVector2Array] = []

	func _init(panel: PanelContainer) -> void:
		_parent_panel = panel
		name = "SupernovaCraterDecal"
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		show_behind_parent = true
		z_index = -1
		set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		_generate_cracks()
		var tw := create_tween()
		tw.tween_property(self, "_alpha", _target_alpha, 0.4).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)

	func _generate_cracks() -> void:
		_cracks.clear()
		var count := 10
		for i in range(count):
			var pts := PackedVector2Array()
			var base_angle: float = float(i) * (TAU / float(count)) + randf_range(-0.25, 0.25)
			var base_dir := Vector2(cos(base_angle), sin(base_angle))
			var cur := Vector2.ZERO
			pts.append(cur)
			var segs := randi_range(3, 5)
			var seg_len := randf_range(20.0, 38.0)
			for s in range(segs):
				var ang_off := randf_range(-0.35, 0.35)
				var dir := base_dir.rotated(ang_off).normalized()
				cur += dir * seg_len
				pts.append(cur)
			_cracks.append(pts)

	func fade_out_and_remove() -> void:
		if _fading_out:
			return
		_fading_out = true
		var tw := create_tween()
		tw.tween_property(self, "_alpha", 0.0, 0.8).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
		tw.tween_callback(queue_free)

	func _process(delta: float) -> void:
		_time += delta
		queue_redraw()

	func _draw() -> void:
		if _alpha <= 0.001 or not is_instance_valid(_parent_panel):
			return
		var p_size: Vector2 = _parent_panel.size
		if p_size.x <= 0.0 or p_size.y <= 0.0:
			p_size = Vector2(160.0, 220.0)
		# Располагается строго ЗА карточкой врага (в центре)
		var center := p_size * 0.5
		
		var pulse: float = 0.92 + 0.08 * sin(_time * 2.0)
		var a: float = _alpha * pulse
		
		# 1. Тёмная прожжённая воронка пустоты (эллипс позади карточки врага)
		var rx: float = p_size.x * 0.92
		var ry: float = p_size.y * 0.74
		for ring in range(6, 0, -1):
			var frac: float = float(ring) / 6.0
			var pts := PackedVector2Array()
			var ring_steps := 32
			for s in range(ring_steps + 1):
				var ang: float = float(s) * (TAU / float(ring_steps))
				pts.append(center + Vector2(cos(ang) * rx * frac, sin(ang) * ry * frac))
			draw_colored_polygon(pts, Color(0.03, 0.005, 0.07, a * 0.22 * frac))

		# 2. Внешняя фиолетовая опалина разлома
		var outer_ring := PackedVector2Array()
		for s in range(36 + 1):
			var ang: float = float(s) * (TAU / 36.0)
			outer_ring.append(center + Vector2(cos(ang) * rx, sin(ang) * ry))
		draw_polyline(outer_ring, Color(0.65, 0.18, 0.95, a * 0.45), 2.5)

		# 3. Расходящиеся во все стороны космические трещины
		for pts in _cracks:
			var world_pts := PackedVector2Array()
			for pt in pts:
				world_pts.append(center + pt)
			# Свечение трещин
			draw_polyline(world_pts, Color(0.80, 0.30, 1.0, a * 0.60), 3.2)
			# Внутренняя тёмная линия разлома
			draw_polyline(world_pts, Color(0.05, 0.0, 0.10, a * 0.85), 1.6)

# Светящаяся полупрозрачная фиолетовая рамка для Навыка E Хранителя
class KeeperSpeedAura extends Control:
	var _parent_panel: PanelContainer = null
	var _time: float = 0.0

	func _init(panel: PanelContainer) -> void:
		_parent_panel = panel
		name = "KeeperSpeedAura"
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	func _process(delta: float) -> void:
		_time += delta
		queue_redraw()

	func _draw() -> void:
		if not is_instance_valid(_parent_panel):
			return
		var p_size: Vector2 = _parent_panel.size
		if p_size.x <= 0.0 or p_size.y <= 0.0:
			return
		var pulse: float = 0.75 + 0.25 * sin(_time * 2.8)
		var rect := Rect2(Vector2.ZERO, p_size)
		# Внешний мягкий ореол
		draw_rect(rect.grow(4.0), Color(0.60, 0.15, 0.95, 0.20 * pulse), false, 4.0)
		# Средняя фиолетовая рамка
		draw_rect(rect.grow(2.0), Color(0.78, 0.35, 1.0, 0.40 * pulse), false, 2.5)
		# Внутренняя яркая линия
		draw_rect(rect, Color(0.92, 0.70, 1.0, 0.65 * pulse), false, 1.5)

# Медленно и редко пульсирующая фиолетовая рамка для кнопки ульты Ленской
class LenskayaUltBtnPulse extends Node:
	var btn: Button
	var time: float = 0.0
	var sb: StyleBoxFlat
	
	func _init(target_btn: Button) -> void:
		name = "LenskayaUltBtnPulse"
		btn = target_btn
		sb = StyleBoxFlat.new()
		sb.bg_color = Color(0.12, 0.04, 0.22, 0.95)
		sb.set_corner_radius_all(4)
		sb.set_border_width_all(2)
		sb.border_color = Color(0.70, 0.25, 0.95, 0.85)
		sb.shadow_color = Color(0.70, 0.20, 1.0, 0.35)
		sb.shadow_size = 3
		btn.add_theme_stylebox_override("normal", sb)
		btn.add_theme_stylebox_override("hover", sb)
		btn.add_theme_stylebox_override("pressed", sb)
		btn.add_theme_color_override("font_color", Color(0.92, 0.82, 1.0))
		
	func _process(delta: float) -> void:
		time += delta
		# Период ~5.2с: очень медленное и редкое дыхание
		var wave: float = (sin(time * 1.2) + 1.0) * 0.5
		var pulse: float = pow(wave, 2.5)
		var c := Color(0.55 + 0.35 * pulse, 0.15 + 0.25 * pulse, 0.85 + 0.15 * pulse, 0.65 + 0.35 * pulse)
		sb.border_color = c
		sb.shadow_color = Color(0.70, 0.20, 1.0, 0.20 + 0.30 * pulse)
		sb.shadow_size = int(2.0 + 4.0 * pulse)

# Полет и детонация сфер Навыка Q Хранителя Ничто (запуск именно тех сфер, что кружат вокруг неё)
class LenskayaKeeperProjectilesCanvas extends Control:
	var _orbs_node: LenskayaKeeperOrbs = null
	var _projectiles: Array[Dictionary] = []
	var _explosions: Array[Dictionary] = []
	var _time: float = 0.0
	var _respawn_called: bool = false
	var _rng := RandomNumberGenerator.new()

	func _init(start_pos: Vector2, target_positions: Array, orbs_ctrl: LenskayaKeeperOrbs = null) -> void:
		name = "LenskayaKeeperProjectilesCanvas"
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		z_index = 250
		_orbs_node = orbs_ctrl
		
		for i in range(target_positions.size()):
			var t_pos: Vector2 = target_positions[i]
			_projectiles.append({
				"idx": i,
				"start": start_pos,
				"ctrl": Vector2.ZERO,
				"target": t_pos,
				"progress": 0.0,
				"delay": float(i) * 0.08,
				"alive": true,
				"launched": false
			})

	func _process(delta: float) -> void:
		_time += delta
		var has_active := false
		
		for p in _projectiles:
			if not p.alive:
				continue
			if p.delay > 0.0:
				p.delay -= delta
				has_active = true
				continue
			if not p.launched:
				p.launched = true
				# Именно ТА сфера, которая кружилась вокруг Ленской, отрывается от орбиты!
				if is_instance_valid(_orbs_node):
					p.start = _orbs_node.peel_off_orb(p.idx)
				var p_st: Vector2 = p.start
				var p_tg: Vector2 = p.target
				var mid: Vector2 = (p_st + p_tg) * 0.5
				var perp: Vector2 = (p_tg - p_st).orthogonal().normalized()
				var curve_h: float = _rng.randf_range(40.0, 90.0) * (1.0 if _rng.randf() < 0.5 else -1.0)
				p.ctrl = mid + perp * curve_h
				
			p.progress += delta * 2.8
			if p.progress >= 1.0:
				p.progress = 1.0
				p.alive = false
				_create_explosion(p.target)
			else:
				has_active = true
				
		var remaining_exp: Array[Dictionary] = []
		for e in _explosions:
			e.progress += delta * 3.5
			if e.progress < 1.0:
				remaining_exp.append(e)
				has_active = true
		_explosions = remaining_exp
		
		if not has_active:
			if not _respawn_called:
				_respawn_called = true
				if is_instance_valid(_orbs_node):
					_orbs_node.start_respawn()
			queue_free()
		else:
			queue_redraw()

	func _create_explosion(pos: Vector2) -> void:
		var sparks: Array[Vector2] = []
		for i in range(8):
			var a := randf_range(0.0, TAU)
			var spd := randf_range(25.0, 55.0)
			sparks.append(Vector2(cos(a), sin(a)) * spd)
		_explosions.append({
			"pos": pos,
			"progress": 0.0,
			"sparks": sparks
		})

	func _draw() -> void:
		for p in _projectiles:
			if not p.alive or not p.launched:
				continue
			var t: float = p.progress
			var p_st: Vector2 = p.start
			var p_ct: Vector2 = p.ctrl
			var p_tg: Vector2 = p.target
			var cur_pos: Vector2 = (1.0 - t) * (1.0 - t) * p_st + 2.0 * (1.0 - t) * t * p_ct + t * t * p_tg
			
			draw_circle(cur_pos, 16.0, Color(0.40, 0.08, 0.70, 0.35))
			draw_circle(cur_pos, 10.0, Color(0.65, 0.20, 0.95, 0.65))
			draw_arc(cur_pos, 8.0, 0.0, TAU, 16, Color(0.85, 0.40, 1.0, 0.85), 1.8)
			draw_circle(cur_pos, 5.0, Color(0.05, 0.01, 0.10, 0.90))
			draw_circle(cur_pos + Vector2(-1.5, -1.5), 1.5, Color(1.0, 0.9, 1.0, 0.90))

		for e in _explosions:
			var ep: float = e.progress
			var pos: Vector2 = e.pos
			var a: float = 1.0 - ep
			draw_arc(pos, 35.0 * ep, 0.0, TAU, 24, Color(0.85, 0.35, 1.0, a * 0.9), 2.5)
			draw_circle(pos, 20.0 * (1.0 - ep * 0.5), Color(0.55, 0.12, 0.85, a * 0.5))
			draw_circle(pos, 8.0 * (1.0 - ep), Color(1.0, 0.95, 1.0, a))
			for sp in e.sparks:
				var spark_vec: Vector2 = sp
				draw_line(pos + spark_vec * (ep * 0.5), pos + spark_vec * ep, Color(0.90, 0.50, 1.0, a), 2.0)

# Разрезающий эффект Навыка Q Воина Небытия (Один большой разрез в обычном режиме, и пространственный разлом со звёздами и лучами в изнанке)
class LenskayaWarriorSlashVFXCanvas extends Control:
	var _is_from_inverted: bool = false
	var _parent_battle: Control = null
	var _time: float = 0.0
	var _duration: float = 0.55
	var _target_positions: Array = []
	var _center_pos: Vector2 = Vector2.ZERO
	var _vp_size: Vector2 = Vector2(1280, 720)
	var _stars: Array[Dictionary] = []
	var _beams: Array[Dictionary] = []
	var _lightning_pts: PackedVector2Array = []
	var _impact_triggered: bool = false
	var _rng := RandomNumberGenerator.new()

	func _init(battle_ctrl: Control, target_positions: Array, is_inverted: bool) -> void:
		name = "LenskayaWarriorSlashVFXCanvas"
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		z_index = 251
		_parent_battle = battle_ctrl
		_target_positions = target_positions
		_is_from_inverted = is_inverted
		
		var vp_size := Vector2(1280, 720)
		if is_instance_valid(battle_ctrl) and battle_ctrl.is_inside_tree():
			vp_size = battle_ctrl.get_viewport_rect().size
		_vp_size = vp_size

		if _is_from_inverted:
			_duration = 0.75
			var def_center := Vector2(vp_size.x * 0.5, vp_size.y * 0.38)
			if not target_positions.is_empty():
				var t_pos: Vector2 = target_positions[0]
				def_center = Vector2(t_pos.x, clampf(t_pos.y, vp_size.y * 0.28, vp_size.y * 0.44))
			_center_pos = def_center

			_init_stars()
			_init_beams()
			_init_center_lightning()
		else:
			_duration = 0.40

	func _init_stars() -> void:
		_stars.clear()
		for i in range(40):
			var sx := _rng.randf_range(-440.0, 440.0)
			var sy := _rng.randf_range(-90.0, 90.0)
			var r := _rng.randf_range(0.9, 2.4)
			var phase := _rng.randf_range(0.0, TAU)
			var col := Color(0.95, 0.90, 1.0) if _rng.randf() < 0.65 else Color(0.80, 0.70, 1.0)
			_stars.append({
				"x": sx,
				"y": sy,
				"r": r,
				"phase": phase,
				"col": col
			})

	func _init_beams() -> void:
		_beams.clear()
		var count := 24
		for i in range(count):
			var frac := _rng.randf_range(-0.75, 0.75)
			var is_up := _rng.randf() < 0.5
			var angle := (-PI * 0.5 if is_up else PI * 0.5) + _rng.randf_range(-0.28, 0.28)
			var length := _rng.randf_range(70.0, 160.0)
			var width := _rng.randf_range(2.0, 4.5)
			_beams.append({
				"frac": frac,
				"is_up": is_up,
				"dir": Vector2(cos(angle), sin(angle)),
				"len": length,
				"w": width
			})

	func _init_center_lightning() -> void:
		_lightning_pts.clear()
		var cur := Vector2(_rng.randf_range(-8.0, 8.0), -65.0)
		_lightning_pts.append(cur)
		var steps := 6
		for s in range(steps):
			cur += Vector2(_rng.randf_range(-20.0, 20.0), _rng.randf_range(18.0, 24.0))
			_lightning_pts.append(cur)

	func _get_rift_half_height(dx: float, W: float, max_h: float, open_factor: float) -> float:
		var u: float = dx / W
		if absf(u) >= 1.0:
			return 0.0
		var shape: float = pow(1.0 - u * u, 1.7)
		return max_h * shape * open_factor

	func _process(delta: float) -> void:
		_time += delta
		if _is_from_inverted and _time >= 0.12 and not _impact_triggered:
			_impact_triggered = true
			if is_instance_valid(_parent_battle) and _parent_battle.has_method("_on_screen_impact_requested"):
				_parent_battle._on_screen_impact_requested(Color(0.85, 0.45, 1.0, 0.85), 18.0, 0.50)

		if _time >= _duration:
			queue_free()
		else:
			queue_redraw()

	func _draw() -> void:
		var progress := clampf(_time / _duration, 0.0, 1.0)
		var fade := 1.0 - progress

		if _is_from_inverted:
			var W: float = _vp_size.x * 0.52
			var max_h: float = 100.0 # Широкий в центре (~200px высота разлома)
			var left_x: float = _center_pos.x - W
			var right_x: float = _center_pos.x + W

			var open_factor: float = 0.0
			if _time < 0.10:
				open_factor = 0.0
			elif _time < 0.28:
				open_factor = (_time - 0.10) / 0.18
			elif _time < 0.52:
				open_factor = 1.0 + 0.04 * sin((_time - 0.28) * 18.0)
			else:
				open_factor = 1.0 - (_time - 0.52) / 0.23
			open_factor = clampf(open_factor, 0.0, 1.05)

			var tilt: float = -0.04 # Очень малый наклон (почти горизонтально)

			# 1. Горизонтальный разрез (вспышка в начале)
			if _time < 0.24:
				var slash_t: float = clampf(_time / 0.10, 0.0, 1.0)
				var cur_right: float = lerpf(left_x, right_x, slash_t)
				var line_a: float = 1.0 - (_time / 0.24)
				var p1 := _center_pos + Vector2(left_x - _center_pos.x, (left_x - _center_pos.x) * tilt)
				var p2 := _center_pos + Vector2(cur_right - _center_pos.x, (cur_right - _center_pos.x) * tilt)
				draw_line(p1, p2, Color(0.70, 0.25, 0.95, line_a * 0.8), 8.0)
				draw_line(p1, p2, Color(1.0, 0.95, 1.0, line_a), 3.0)

			if open_factor > 0.01:
				var segs := 48
				var top_pts := PackedVector2Array()
				var bot_pts := PackedVector2Array()
				for s in range(segs + 1):
					var frac: float = float(s) / float(segs)
					var dx: float = lerpf(-W, W, frac)
					var hh: float = _get_rift_half_height(dx, W, max_h, open_factor)
					var base_y: float = dx * tilt
					top_pts.append(_center_pos + Vector2(dx, base_y - hh))
					bot_pts.append(_center_pos + Vector2(dx, base_y + hh))

				# СЛОЙ 1: Фиолетовые лучи (God Rays) наружу вверх и вниз
				for bm in _beams:
					var dx: float = bm.frac * W
					var hh: float = _get_rift_half_height(dx, W, max_h, open_factor)
					var base_y: float = dx * tilt
					var start_pt := _center_pos + Vector2(dx, base_y - (hh if bm.is_up else -hh))
					var beam_alpha: float = fade * 0.35 * open_factor
					var dir: Vector2 = bm.dir
					var l: float = bm.len
					var w: float = bm.w
					draw_line(start_pt, start_pt + dir * (l * open_factor), Color(0.65, 0.20, 0.95, beam_alpha), w)

				# СЛОЙ 2: Мягкое фиолетовое свечение по краям
				var glow_poly := PackedVector2Array()
				var glow_offset := 14.0 * open_factor
				for pt in top_pts:
					glow_poly.append(pt + Vector2(0.0, -glow_offset))
				for i in range(bot_pts.size() - 1, -1, -1):
					glow_poly.append(bot_pts[i] + Vector2(0.0, glow_offset))
				draw_colored_polygon(glow_poly, Color(0.55, 0.12, 0.88, fade * 0.25 * open_factor))

				# СЛОЙ 3: Чёрная пустота в центре
				var void_poly := PackedVector2Array()
				for pt in top_pts:
					void_poly.append(pt)
				for i in range(bot_pts.size() - 1, -1, -1):
					void_poly.append(bot_pts[i])
				draw_colored_polygon(void_poly, Color(0.01, 0.004, 0.02, fade * 0.98))

				# СЛОЙ 4: Звёзды внутри чёрной пустоты
				for st in _stars:
					var hh: float = _get_rift_half_height(st.x, W, max_h, open_factor)
					if absf(st.y) < hh * 0.88:
						var base_y: float = st.x * tilt
						var star_pos := _center_pos + Vector2(st.x, base_y + st.y)
						var twinkle: float = 0.5 + 0.5 * sin(_time * 9.0 + st.phase)
						var sa: float = fade * twinkle * open_factor
						var r: float = st.r
						var c: Color = st.col
						draw_circle(star_pos, r * (0.8 + 0.3 * twinkle), Color(c.r, c.g, c.b, sa))
						if r >= 1.8:
							var flare_col := Color(c.r, c.g, c.b, sa * 0.7)
							draw_line(star_pos - Vector2(3.5, 0), star_pos + Vector2(3.5, 0), flare_col, 1.0)
							draw_line(star_pos - Vector2(0, 3.5), star_pos + Vector2(0, 3.5), flare_col, 1.0)

				# СЛОЙ 5: Слегка фиолетовые светящиеся края
				draw_polyline(top_pts, Color(0.65, 0.18, 0.95, fade * 0.55), 4.5)
				draw_polyline(bot_pts, Color(0.65, 0.18, 0.95, fade * 0.55), 4.5)
				draw_polyline(top_pts, Color(0.88, 0.45, 1.0, fade * 0.85), 2.0)
				draw_polyline(bot_pts, Color(0.88, 0.45, 1.0, fade * 0.85), 2.0)

				# СЛОЙ 6: Центральный разлом / молния
				var l_poly := PackedVector2Array()
				for l_pt in _lightning_pts:
					l_poly.append(_center_pos + l_pt * (open_factor * 0.9))
				if l_poly.size() >= 2:
					draw_polyline(l_poly, Color(0.75, 0.25, 0.98, fade * 0.8), 6.0)
					draw_polyline(l_poly, Color(1.0, 0.98, 1.0, fade * 0.95), 2.2)

				draw_circle(_center_pos, 22.0 * open_factor, Color(0.70, 0.20, 0.95, fade * 0.45))
				draw_circle(_center_pos, 10.0 * open_factor, Color(1.0, 1.0, 1.0, fade * 0.8))
		else:
			# ОДИН большой разрез через все поражённые цели
			if _target_positions.is_empty():
				return
			var min_x := 99999.0
			var max_x := -99999.0
			var avg_y := 0.0
			for pos_val in _target_positions:
				var pos: Vector2 = pos_val
				min_x = minf(min_x, pos.x)
				max_x = maxf(max_x, pos.x)
				avg_y += pos.y
			avg_y /= float(_target_positions.size())
			
			var p_start := Vector2(min_x - 85.0, avg_y + 40.0)
			var p_end := Vector2(max_x + 85.0, avg_y - 40.0)
			
			var cut_prog := clampf(_time / 0.16, 0.0, 1.0)
			var cut_cur := p_start.lerp(p_end, cut_prog)
			
			# Широкое фиолетовое лезвие
			draw_line(p_start, cut_cur, Color(0.65, 0.15, 0.95, fade * 0.85), 10.0)
			# Чёрное пустотное ядро
			draw_line(p_start, cut_cur, Color(0.03, 0.01, 0.06, fade * 0.95), 4.5)
			# Бело-фиолетовая режущая кромка
			if _time < 0.22:
				var flash_a := (1.0 - _time / 0.22)
				draw_line(p_start, cut_cur, Color(1.0, 0.92, 1.0, flash_a), 2.0)
				
			# Вспышки и искры на каждой цели при пересечении
			for pos_val in _target_positions:
				var pos: Vector2 = pos_val
				if cut_cur.x >= pos.x - 30.0:
					draw_circle(pos, 16.0 * fade, Color(0.85, 0.35, 1.0, fade * 0.65))
					draw_circle(pos, 7.0 * fade, Color(1.0, 1.0, 1.0, fade * 0.85))

# Пространственный разрез по карточке Ленской (Навык E Воин Небытия)
class LenskayaCardSlash extends Control:
	var _time: float = 0.0
	var _duration: float = 0.28
	var _parent_panel: PanelContainer = null

	func _init(panel: PanelContainer) -> void:
		_parent_panel = panel
		name = "LenskayaCardSlash"
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		z_index = 50

	func _process(delta: float) -> void:
		_time += delta
		if _time >= _duration:
			queue_free()
		else:
			queue_redraw()

	func _draw() -> void:
		if not is_instance_valid(_parent_panel):
			return
		var p_size: Vector2 = _parent_panel.size
		if p_size.x <= 0 or p_size.y <= 0:
			return
		var p1 := Vector2(p_size.x * 0.15, p_size.y * 0.85)
		var p2 := Vector2(p_size.x * 0.85, p_size.y * 0.15)
		var prog := clampf(_time / 0.10, 0.0, 1.0)
		var fade := 1.0 - (_time / _duration)
		var cur := p1.lerp(p2, prog)
		
		draw_line(p1, cur, Color(0.65, 0.15, 0.95, fade * 0.9), 6.0)
		draw_line(p1, cur, Color(0.04, 0.01, 0.08, fade * 0.95), 2.5)
		draw_line(p1, cur, Color(1.0, 0.90, 1.0, fade), 1.2)

# Радиальная фиолетовая ударная вспышка-волна при выходе из изнанки
class LenskayaInvertedExitFlash extends Control:
	var _center: Vector2
	var _time: float = 0.0
	var _duration: float = 0.45
	var _particles: Array[Vector2] = []

	func _init(global_center: Vector2) -> void:
		name = "LenskayaInvertedExitFlash"
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		z_index = 250
		_center = global_center
		for i in range(16):
			var a := float(i) * (TAU / 16.0) + randf_range(-0.1, 0.1)
			var spd := randf_range(60.0, 120.0)
			_particles.append(Vector2(cos(a), sin(a)) * spd)

	func _process(delta: float) -> void:
		_time += delta
		if _time >= _duration:
			queue_free()
		else:
			queue_redraw()

	func _draw() -> void:
		var prog := clampf(_time / _duration, 0.0, 1.0)
		var a := 1.0 - prog
		
		# Первая расширяющаяся ударная волна
		draw_arc(_center, 140.0 * prog, 0.0, TAU, 36, Color(0.85, 0.35, 1.0, a * 0.9), 3.5)
		# Вторая волна
		if prog > 0.15:
			var p2 := (prog - 0.15) / 0.85
			draw_arc(_center, 120.0 * p2, 0.0, TAU, 32, Color(0.55, 0.10, 0.85, a * 0.7), 2.5)
		# Центральная вспышка
		draw_circle(_center, 40.0 * (1.0 - prog), Color(0.90, 0.60, 1.0, a * 0.8))
		draw_circle(_center, 20.0 * (1.0 - prog), Color(1.0, 1.0, 1.0, a))
		
		# Радиальные частицы во все стороны
		for pt in _particles:
			draw_line(_center + pt * (prog * 0.4), _center + pt * prog, Color(0.85, 0.40, 1.0, a * 0.85), 2.2)

class LenskayaSupernovaVFXCanvas extends Control:
	var p_start: Vector2
	var p_end: Vector2
	var phase: int = 0
	var charge_progress: float = 0.0
	var beam_progress: float = 0.0
	var fade_alpha: float = 1.0
	var time: float = 0.0
	var blackout_rect: ColorRect = null
	var parent_battle: Control = null
	var hit_sparks: Array[Vector2] = []

	func _init(start_pos: Vector2, end_pos: Vector2, blackout: ColorRect, battle_ctrl: Control) -> void:
		p_start = start_pos
		p_end = end_pos
		blackout_rect = blackout
		parent_battle = battle_ctrl
		mouse_filter = Control.MOUSE_FILTER_STOP
		set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		z_index = 255
		_generate_hit_sparks()

	func _generate_hit_sparks() -> void:
		hit_sparks.clear()
		for i in range(16):
			var angle: float = randf_range(0.0, TAU)
			var dist: float = randf_range(40.0, 110.0)
			hit_sparks.append(Vector2(cos(angle), sin(angle)) * dist)

	func start_sequence() -> void:
		var tw := create_tween()
		# 1. Зарядка энергии (накопление)
		tw.tween_property(self, "charge_progress", 1.0, 0.38).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		tw.tween_callback(func():
			phase = 1
		)
		# 2. Выстрел луча
		tw.tween_property(self, "beam_progress", 1.0, 0.12).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
		tw.tween_callback(func():
			# Яркая вспышка на весь экран с длительным послесвечением (~0.95с)
			if is_instance_valid(parent_battle) and parent_battle.has_method("_on_screen_impact_requested"):
				parent_battle._on_screen_impact_requested(Color(1.0, 0.95, 1.0, 1.0), 22.0, 0.95)
		)
		# 3. Удержание мощного луча во время вспышки
		tw.tween_interval(0.40)
		tw.tween_callback(func():
			phase = 2
		)
		# 4. Плавное затухание луча и затемнения
		tw.tween_property(self, "fade_alpha", 0.0, 0.35).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
		if is_instance_valid(blackout_rect):
			var tw_b := create_tween()
			tw_b.tween_property(blackout_rect, "color:a", 0.0, 0.35)
			tw_b.tween_callback(blackout_rect.queue_free)
			
		tw.tween_callback(queue_free)

	func _process(delta: float) -> void:
		time += delta
		queue_redraw()

	func _draw() -> void:
		if fade_alpha <= 0.0:
			return
			
		var alpha: float = fade_alpha
		
		# Фаза накопления (сфера у Ленской)
		if phase == 0 or phase == 1:
			var charge_rad: float = lerpf(6.0, 42.0, charge_progress)
			var pulse: float = 1.0 + 0.18 * sin(time * 35.0)
			var r: float = charge_rad * pulse
			
			if phase == 0:
				var strand_count := 12
				for s in range(strand_count):
					var angle: float = float(s) * (TAU / float(strand_count)) + time * 7.0
					var dist: float = lerpf(80.0, 15.0, charge_progress)
					var strand_start: Vector2 = p_start + Vector2(cos(angle), sin(angle)) * dist
					draw_line(strand_start, p_start, Color(0.75, 0.25, 1.0, (1.0 - charge_progress * 0.4) * alpha * 0.8), 2.5)

			draw_circle(p_start, r * 1.6, Color(0.30, 0.04, 0.55, 0.35 * alpha))
			draw_circle(p_start, r * 1.1, Color(0.60, 0.15, 0.90, 0.65 * alpha))
			draw_circle(p_start, r * 0.65, Color(0.06, 0.01, 0.12, 0.95 * alpha))
			draw_circle(p_start, r * 0.32, Color(0.98, 0.90, 1.0, 0.95 * alpha))

		# Фаза мощного луча и удара
		if phase >= 1:
			var cur_end: Vector2 = p_start.lerp(p_end, beam_progress)
			var beam_dir: Vector2 = (p_end - p_start).normalized()
			var beam_len: float = (cur_end - p_start).length()
			var normal: Vector2 = Vector2(-beam_dir.y, beam_dir.x)
			
			if beam_len > 2.0:
				var jitter: float = sin(time * 50.0) * 2.0
				var w_outer: float = (54.0 + jitter * 2.0) * alpha
				var w_mid: float = (28.0 + jitter * 1.2) * alpha
				var w_inner: float = (14.0 + jitter * 0.6) * alpha
				var w_core: float = (7.0 + jitter * 0.3) * alpha
				
				# 1. Внешняя корона луча
				draw_line(p_start, cur_end, Color(0.25, 0.02, 0.45, 0.60 * alpha), w_outer)
				# 2. Плазменная оболочка
				draw_line(p_start, cur_end, Color(0.65, 0.15, 0.95, 0.85 * alpha), w_mid)
				# 3. Внутренняя яркая энергия
				draw_line(p_start, cur_end, Color(0.88, 0.45, 1.0, 0.95 * alpha), w_inner)
				# 4. Ослепительное лазерное ядро
				draw_line(p_start, cur_end, Color(1.0, 0.98, 1.0, 1.0 * alpha), w_core)

				# Спиральные струи энергии вокруг луча (двойная спираль)
				var helix_steps: int = int(beam_len / 12.0)
				if helix_steps > 1:
					var h_pts1 := PackedVector2Array()
					var h_pts2 := PackedVector2Array()
					for h in range(helix_steps + 1):
						var h_frac: float = float(h) / float(helix_steps)
						var base: Vector2 = p_start.lerp(cur_end, h_frac)
						var phase_shift: float = h_frac * 18.0 - time * 25.0
						var offset1: Vector2 = normal * sin(phase_shift) * (w_mid * 0.65)
						var offset2: Vector2 = normal * sin(phase_shift + PI) * (w_mid * 0.65)
						h_pts1.append(base + offset1)
						h_pts2.append(base + offset2)
					draw_polyline(h_pts1, Color(0.85, 0.40, 1.0, 0.70 * alpha), 2.5)
					draw_polyline(h_pts2, Color(0.50, 0.10, 0.80, 0.70 * alpha), 2.5)

				# Искры вдоль ствола луча
				var spark_steps: int = int(beam_len / 35.0)
				for i in range(spark_steps):
					var frac: float = float(i + 1) / float(spark_steps + 1)
					var base_pt: Vector2 = p_start.lerp(cur_end, frac)
					var side_offset: Vector2 = normal * sin(time * 30.0 + float(i) * 3.5) * (w_mid * 0.9)
					draw_line(base_pt, base_pt + side_offset, Color(1.0, 0.85, 1.0, 0.85 * alpha), 2.0)

			# Эффект колоссального попадания по врагу
			if beam_progress >= 0.75:
				var hit_time: float = time * 25.0
				var hit_pulse: float = 1.0 + 0.25 * sin(hit_time)
				
				# Расширяющиеся ударные волны
				var shock_r1: float = fmod(hit_time * 18.0, 95.0)
				var shock_a1: float = (1.0 - shock_r1 / 95.0) * alpha * 0.7
				draw_arc(p_end, shock_r1, 0.0, TAU, 32, Color(0.85, 0.40, 1.0, shock_a1), 3.0)
				
				var shock_r2: float = fmod(hit_time * 18.0 + 45.0, 95.0)
				var shock_a2: float = (1.0 - shock_r2 / 95.0) * alpha * 0.7
				draw_arc(p_end, shock_r2, 0.0, TAU, 32, Color(0.60, 0.15, 0.95, shock_a2), 2.5)

				# Взрывные частицы/лучи попадания
				for sp in hit_sparks:
					var sp_frac: float = 0.5 + 0.5 * sin(hit_time + sp.x)
					var spark_dest: Vector2 = p_end + sp * sp_frac
					draw_line(p_end, spark_dest, Color(0.95, 0.80, 1.0, (1.0 - sp_frac * 0.5) * alpha * 0.75), 2.0)

				# Ослепляющий центр взрыва
				draw_circle(p_end, 50.0 * hit_pulse, Color(0.55, 0.10, 0.85, 0.45 * alpha))
				draw_circle(p_end, 32.0 * hit_pulse, Color(0.85, 0.40, 1.0, 0.75 * alpha))
				draw_circle(p_end, 18.0, Color(0.04, 0.0, 0.08, 0.95 * alpha))
				draw_circle(p_end, 10.0, Color(1.0, 1.0, 1.0, alpha))

# Персистентный фон Пустоты для битвы с Раймсом:
# - Фаза 1: глубокий черный с переливающимся красно-фиолетовым слабым светом сфер
# - Фаза 2 (после Хора Человечества на 0:21): плавный стилизованный розово-золотой огонь с парящими кусками огня и сферами
class RimesVoidBackground extends Control:
	enum BackgroundMode {
		RED_VIOLET_SPHERES,
		ROSE_GOLD_FIRE
	}
	
	var _mode: BackgroundMode = BackgroundMode.RED_VIOLET_SPHERES
	var _time: float = 0.0
	var _motes: Array[Dictionary] = []
	
	# Параметры огненной системы
	const PLUME_COUNT: int = 22
	var _plumes: Array[Dictionary] = []
	var _flying_flame_chunks: Array[Dictionary] = []
	var _rng := RandomNumberGenerator.new()

	func _init() -> void:
		name = "RimesVoidBackground"
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		z_index = 0
		_init_motes()
		_init_fire_system()

	func _init_motes() -> void:
		_motes.clear()
		for i in range(32):
			_motes.append({
				"pos": Vector2(_rng.randf_range(0.0, 1920.0), _rng.randf_range(0.0, 1080.0)),
				"vel": Vector2(_rng.randf_range(-12.0, 12.0), _rng.randf_range(-18.0, -35.0)),
				"radius": _rng.randf_range(1.5, 3.8),
				"base_alpha": _rng.randf_range(0.18, 0.48),
				"pulse_speed": _rng.randf_range(1.2, 2.5),
				"phase": _rng.randf_range(0.0, TAU),
				"is_crimson": (_rng.randf() > 0.45)
			})

	func _init_fire_system() -> void:
		var w: float = size.x if size.x > 0.0 else 1920.0
		
		# 1. 22 выразительных языка пламени по низу экрана (разная высота и вспышки горения)
		_plumes.clear()
		for i in range(PLUME_COUNT):
			var cx: float = float(i) * (w / float(PLUME_COUNT - 1))
			_plumes.append({
				"cx": cx,
				"base_w": _rng.randf_range(110.0, 160.0),
				"base_h": _rng.randf_range(220.0, 340.0),
				"phase": float(i) * 1.45 + _rng.randf_range(-0.4, 0.4),
				"surge_speed": _rng.randf_range(4.2, 5.8),
				"flutter_speed": _rng.randf_range(6.5, 9.5)
			})
			
		# 2. 50 летящих кусков огня / искр с горячим восходящим потоком
		_flying_flame_chunks.clear()
		for i in range(50):
			_flying_flame_chunks.append(_create_flying_chunk(true))

	func _create_flying_chunk(random_y: bool = false) -> Dictionary:
		var w: float = size.x if size.x > 0.0 else 1920.0
		var h: float = size.y if size.y > 0.0 else 1080.0
		var start_y: float = _rng.randf_range(0.0, h) if random_y else h - _rng.randf_range(40.0, 160.0)
		var base_x: float = _rng.randf_range(0.0, w)
		return {
			"x": base_x,
			"y": start_y,
			"base_x": base_x,
			"vy": _rng.randf_range(-170.0, -360.0),
			"flutter_speed": _rng.randf_range(6.0, 11.0),
			"flutter_amp": _rng.randf_range(5.0, 14.0),
			"phase": _rng.randf_range(0.0, TAU),
			"size": _rng.randf_range(3.5, 9.5),
			"rot_speed": _rng.randf_range(-2.5, 2.5),
			"is_gold": (_rng.randf() > 0.45)
		}

	func set_mode_rose_gold_fire() -> void:
		_mode = BackgroundMode.ROSE_GOLD_FIRE
		queue_redraw()

	func _process(delta: float) -> void:
		_time += delta
		var screen_w: float = size.x if size.x > 0.0 else 1920.0
		var screen_h: float = size.y if size.y > 0.0 else 1080.0

		# Всегда обновляем парящие пылинки
		for m in _motes:
			m.pos.x += m.vel.x * delta + sin(_time * 0.8 + m.phase) * 0.35
			m.pos.y += m.vel.y * delta
			if m.pos.y < -15.0:
				m.pos.y = screen_h + 10.0
				m.pos.x = _rng.randf_range(0.0, screen_w)
			if m.pos.x < -15.0:
				m.pos.x = screen_w + 10.0
			elif m.pos.x > screen_w + 15.0:
				m.pos.x = -10.0

		# В режиме огня обновляем летящие куски огня (быстрый подъем с горячим восходящим потоком)
		if _mode == BackgroundMode.ROSE_GOLD_FIRE:
			for ch in _flying_flame_chunks:
				ch.y += ch.vy * delta
				ch.x = ch.base_x + sin(_time * ch.flutter_speed + ch.phase) * ch.flutter_amp
				if ch.y < -35.0:
					var fresh: Dictionary = _create_flying_chunk(false)
					ch.x = fresh.x
					ch.y = fresh.y
					ch.base_x = fresh.base_x
					ch.vy = fresh.vy
					ch.flutter_speed = fresh.flutter_speed
					ch.flutter_amp = fresh.flutter_amp
					ch.size = fresh.size
					ch.is_gold = fresh.is_gold

		queue_redraw()

	func _draw() -> void:
		var w: float = size.x if size.x > 0.0 else 1920.0
		var h: float = size.y if size.y > 0.0 else 1080.0
		var screen_rect := Rect2(Vector2.ZERO, Vector2(w, h))

		# Базовый глубокий черный фон
		draw_rect(screen_rect, Color(0.008, 0.004, 0.012, 1.0), true)

		if _mode == BackgroundMode.RED_VIOLET_SPHERES:
			_draw_red_violet_spheres(w, h)
		else:
			_draw_rose_gold_fire(w, h)

		_draw_vignette(w, h)

	func _draw_red_violet_spheres(w: float, h: float) -> void:
		var c1 := Vector2(
			w * 0.50 + sin(_time * 0.35) * 55.0,
			h * 0.38 + cos(_time * 0.28) * 35.0
		)
		var p1: float = 0.5 + 0.5 * sin(_time * 0.7)
		var col1 := Color(0.65, 0.04, 0.25).lerp(Color(0.48, 0.06, 0.52), p1)
		_draw_soft_radial_glow(c1, 480.0 + sin(_time * 0.45) * 40.0, col1, 0.22 + p1 * 0.08)

		var c2 := Vector2(
			w * 0.28 + cos(_time * 0.4) * 45.0,
			h * 0.68 + sin(_time * 0.3) * 30.0
		)
		var p2: float = 0.5 + 0.5 * sin(_time * 0.6 + 1.8)
		var col2 := Color(0.38, 0.05, 0.58).lerp(Color(0.55, 0.08, 0.32), p2)
		_draw_soft_radial_glow(c2, 420.0 + cos(_time * 0.38) * 35.0, col2, 0.18 + p2 * 0.07)

		var c3 := Vector2(
			w * 0.74 + sin(_time * 0.42 + 2.4) * 50.0,
			h * 0.45 + cos(_time * 0.5) * 35.0
		)
		var p3: float = 0.5 + 0.5 * sin(_time * 0.75 + 3.1)
		var col3 := Color(0.58, 0.06, 0.20).lerp(Color(0.35, 0.04, 0.45), p3)
		_draw_soft_radial_glow(c3, 440.0 + sin(_time * 0.52) * 35.0, col3, 0.20 + p3 * 0.06)

		for m in _motes:
			var pulse: float = 0.7 + 0.3 * sin(_time * m.pulse_speed + m.phase)
			var a: float = m.base_alpha * pulse
			var col: Color = Color(0.92, 0.20, 0.42, a) if m.is_crimson else Color(0.72, 0.28, 0.95, a)
			draw_circle(m.pos, m.radius * 2.2, Color(col.r, col.g, col.b, a * 0.3))
			draw_circle(m.pos, m.radius, col)

	func _draw_rose_gold_fire(w: float, h: float) -> void:
		# 1. Заполняем верхний/средний фон: дышащие небесные сферы (фон больше не пустой и не слишком чёрный!)
		_draw_red_violet_spheres(w, h)
		
		# 2. Парящие и летящие искры/куски огня по всему пространству экрана
		for ch in _flying_flame_chunks:
			var frac: float = clampf(ch.y / h, 0.0, 1.0)
			var spark_flicker: float = 0.7 + 0.3 * sin(_time * 14.0 + ch.phase)
			var alpha: float = (0.40 + 0.55 * frac) * spark_flicker
			var col: Color = Color(1.0, 0.82, 0.25, alpha) if ch.is_gold else Color(1.0, 0.36, 0.56, alpha)
			var sz: float = ch.size
			var pos := Vector2(ch.x, ch.y)
			var pts := PackedVector2Array([
				pos + Vector2(0.0, -sz * 1.5),
				pos + Vector2(sz * 0.45, 0.0),
				pos + Vector2(0.0, sz * 0.55),
				pos + Vector2(-sz * 0.45, 0.0)
			])
			draw_colored_polygon(pts, col)
			draw_circle(pos, sz * 0.32, Color(1.0, 0.98, 0.92, alpha * 0.95))

		# 3. Мягкое фоновое зарево жара по всему низу экрана
		_draw_soft_radial_glow(Vector2(w * 0.50, h), 620.0, Color(1.0, 0.42, 0.26), 0.36)
		_draw_soft_radial_glow(Vector2(w * 0.20, h), 480.0, Color(0.96, 0.24, 0.54), 0.32)
		_draw_soft_radial_glow(Vector2(w * 0.80, h), 480.0, Color(1.0, 0.68, 0.20), 0.32)
		
		# 4. Кипящее огненное ложе у основания (с резкими восходящими языками пламени вместо плавного покачивания)
		var wave_pts_outer := PackedVector2Array()
		wave_pts_outer.append(Vector2(0.0, h))
		for s in range(65):
			var wx: float = float(s) * (w / 64.0)
			var lick_outer: float = pow(abs(sin(wx * 0.018 + _time * 5.2 + cos(wx * 0.009) * 1.6)), 1.8) * 58.0
			var micro_outer: float = sin(wx * 0.045 - _time * 11.0) * 8.0
			var wy: float = h - (110.0 + lick_outer + micro_outer)
			wave_pts_outer.append(Vector2(wx, wy))
		wave_pts_outer.append(Vector2(w, h))
		draw_colored_polygon(wave_pts_outer, Color(0.96, 0.20, 0.44, 0.88))

		var wave_pts_gold := PackedVector2Array()
		wave_pts_gold.append(Vector2(0.0, h))
		for s in range(65):
			var wx: float = float(s) * (w / 64.0)
			var lick_gold: float = pow(abs(sin(wx * 0.024 - _time * 5.8 + sin(wx * 0.012) * 1.4)), 1.9) * 42.0
			var micro_gold: float = cos(wx * 0.055 + _time * 13.0) * 6.0
			var wy: float = h - (72.0 + lick_gold + micro_gold)
			wave_pts_gold.append(Vector2(wx, wy))
		wave_pts_gold.append(Vector2(w, h))
		draw_colored_polygon(wave_pts_gold, Color(1.0, 0.78, 0.16, 0.94))

		var wave_pts_white := PackedVector2Array()
		wave_pts_white.append(Vector2(0.0, h))
		for s in range(65):
			var wx: float = float(s) * (w / 64.0)
			var lick_white: float = pow(abs(sin(wx * 0.030 + _time * 6.5)), 2.0) * 26.0
			var micro_white: float = sin(wx * 0.070 - _time * 15.0) * 4.0
			var wy: float = h - (38.0 + lick_white + micro_white)
			wave_pts_white.append(Vector2(wx, wy))
		wave_pts_white.append(Vector2(w, h))
		draw_colored_polygon(wave_pts_white, Color(1.0, 0.98, 0.92, 0.98))

		# 5. Стилизованные языки пламени (быстрые восходящие выбросы, сужение и дрожание)
		for pl in _plumes:
			var cx: float = pl.cx
			var phase: float = pl.phase
			var s_speed: float = pl.surge_speed
			var f_speed: float = pl.flutter_speed
			
			var surge: float = pow(maxf(0.0, sin(_time * s_speed + phase)), 2.2) * 85.0
			var micro_flicker: float = sin(_time * 12.5 + phase * 2.2) * 15.0 + sin(_time * 19.0 + phase * 3.7) * 7.0
			var h_flame: float = pl.base_h + surge + micro_flicker
			
			var surge_ratio: float = clampf(surge / 85.0, 0.0, 1.0)
			var cur_w: float = pl.base_w * (1.0 - 0.22 * surge_ratio)
			var flutter: float = sin(_time * f_speed + phase) * 8.0 + sin(_time * 14.0 + phase * 2.5) * 4.0 + sin(_time * 2.8 + phase) * 10.0
			
			_draw_stylized_flame_plume(cx, h, h_flame, flutter, cur_w, phase)

	func _draw_stylized_flame_plume(cx: float, screen_h: float, h_flame: float, flutter: float, base_w: float, phase: float) -> void:
		# 1. Внешний огненно-розовый / янтарный лепесток
		var outer_pts := _build_flame_contour(cx, screen_h, base_w, h_flame, flutter, phase)
		if outer_pts.size() >= 3:
			draw_colored_polygon(outer_pts, Color(0.98, 0.24, 0.44, 0.90))

		# 2. Среднее сияющее золотисто-янтарное пламя (70% от внешнего)
		var mid_pts := _build_flame_contour(cx, screen_h, base_w * 0.70, h_flame * 0.72, flutter * 0.75, phase + 0.5)
		if mid_pts.size() >= 3:
			draw_colored_polygon(mid_pts, Color(1.0, 0.80, 0.16, 0.95))

		# 3. Внутреннее раскалённое бело-золотое ядро (38% от внешнего)
		var core_pts := _build_flame_contour(cx, screen_h, base_w * 0.38, h_flame * 0.42, flutter * 0.45, phase + 1.0)
		if core_pts.size() >= 3:
			draw_colored_polygon(core_pts, Color(1.0, 0.98, 0.94, 0.98))

		# 4. Непрерывно отрывающиеся и взлетающие вверх капли пламени
		var drop_cycle: float = fmod(_time * 3.4 + phase * 0.35, 1.0)
		var drop_y: float = screen_h - h_flame - lerpf(8.0, 95.0, drop_cycle)
		var drop_x: float = cx + flutter * 1.25 + sin(_time * 5.5 + phase + drop_cycle * 3.5) * 8.0
		var drop_r: float = lerpf(8.0, 2.0, drop_cycle)
		var drop_alpha: float = (1.0 - drop_cycle) * 0.92
		if drop_alpha > 0.05 and drop_r > 1.5:
			var drop_pts := PackedVector2Array([
				Vector2(drop_x, drop_y - drop_r * 1.8),
				Vector2(drop_x + drop_r * 0.65, drop_y),
				Vector2(drop_x, drop_y + drop_r * 0.5),
				Vector2(drop_x - drop_r * 0.65, drop_y)
			])
			draw_colored_polygon(drop_pts, Color(1.0, 0.55, 0.20, drop_alpha))
			draw_circle(Vector2(drop_x, drop_y), drop_r * 0.40, Color(1.0, 0.96, 0.75, drop_alpha))

	func _build_flame_contour(cx: float, base_y: float, bw: float, fh: float, flutter: float, phase: float) -> PackedVector2Array:
		var pts := PackedVector2Array()
		var w2: float = bw * 0.5
		
		pts.append(Vector2(cx - w2, base_y))
		
		var u1 := 0.32
		var lick1 := sin(u1 * 7.0 - _time * 8.5 + phase) * 7.0
		pts.append(Vector2(cx - w2 * 1.12 + flutter * 0.15 + lick1, base_y - fh * u1))
		
		var u2 := 0.68
		var lick2 := sin(u2 * 7.0 - _time * 8.5 + phase) * 5.0
		pts.append(Vector2(cx - w2 * 0.38 + flutter * 0.55 + lick2, base_y - fh * u2))
		
		pts.append(Vector2(cx + flutter * 1.15, base_y - fh))
		
		var lick3 := cos(u2 * 7.0 - _time * 8.5 + phase) * 5.0
		pts.append(Vector2(cx + w2 * 0.34 + flutter * 0.58 + lick3, base_y - fh * u2))
		
		var lick4 := cos(u1 * 7.0 - _time * 8.5 + phase) * 7.0
		pts.append(Vector2(cx + w2 * 1.12 + flutter * 0.18 + lick4, base_y - fh * u1))
		
		pts.append(Vector2(cx + w2, base_y))
		return pts

	func _draw_soft_radial_glow(center: Vector2, radius: float, color: Color, max_alpha: float) -> void:
		const STEPS: int = 10
		for i in range(STEPS, 0, -1):
			var frac: float = float(i) / float(STEPS)
			var r: float = radius * frac
			var falloff: float = (1.0 - frac) * (1.0 - frac)
			var a: float = max_alpha * falloff
			draw_circle(center, r, Color(color.r, color.g, color.b, a))

	func _draw_vignette(w: float, h: float) -> void:
		var v_col := Color(0.0, 0.0, 0.0, 0.35)
		draw_rect(Rect2(0, 0, w, 60), v_col, true)
		draw_rect(Rect2(0, h - 60, w, 60), v_col, true)
		draw_rect(Rect2(0, 0, 50, h), v_col, true)
		draw_rect(Rect2(w - 50, 0, 50, h), v_col, true)

# Динамический эффект растрескивания стекла и разлетающихся осколков
class RimesGlassShatterVFX extends Control:
	var _parent_battle: Control = null
	var _time: float = 0.0
	var _shattered: bool = false
	var _epicenter: Vector2 = Vector2.ZERO
	
	var _crack_branches: Array[Array] = []
	var _cross_arcs: Array[Dictionary] = []
	var _shards: Array[Dictionary] = []
	var _rng := RandomNumberGenerator.new()
	
	const CRACK_SPREAD_DURATION: float = 0.38
	const SHATTER_DELAY: float = 1.65
	const TOTAL_DURATION: float = 2.95

	func _init(battle_ctrl: Control) -> void:
		name = "RimesGlassShatterVFX"
		_parent_battle = battle_ctrl
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		z_index = 35
		_generate_cracks_and_shards()

	func _generate_cracks_and_shards() -> void:
		var w: float = 1920.0
		var h: float = 1080.0
		if is_instance_valid(_parent_battle) and _parent_battle.size.x > 0.0:
			w = _parent_battle.size.x
			h = _parent_battle.size.y
		_epicenter = Vector2(w * 0.50, h * 0.38)
		
		var branch_count := 14
		_crack_branches.clear()
		var branch_endpoints: Array[Array] = []
		
		for b in range(branch_count):
			var base_angle: float = float(b) * (TAU / float(branch_count)) + _rng.randf_range(-0.08, 0.08)
			var branch_pts: Array[Vector2] = [_epicenter]
			var ring_pts: Array[Vector2] = [_epicenter]
			
			var max_dist: float = maxf(w, h) * 1.15
			var steps := 6
			var step_dist: float = max_dist / float(steps)
			
			for s in range(1, steps + 1):
				var cur_r := step_dist * float(s) + _rng.randf_range(-15.0, 15.0)
				var angle_jitter := base_angle + _rng.randf_range(-0.16, 0.16)
				var pt := _epicenter + Vector2(cos(angle_jitter), sin(angle_jitter)) * cur_r
				branch_pts.append(pt)
				ring_pts.append(pt)
			
			_crack_branches.append(branch_pts)
			branch_endpoints.append(ring_pts)
		
		_cross_arcs.clear()
		for ring in range(1, 6):
			for b in range(branch_count):
				var b_next := (b + 1) % branch_count
				if _rng.randf() > 0.15:
					var pt1: Vector2 = branch_endpoints[b][ring]
					var pt2: Vector2 = branch_endpoints[b_next][ring]
					var mid: Vector2 = pt1.lerp(pt2, 0.5) + Vector2(_rng.randf_range(-18.0, 18.0), _rng.randf_range(-18.0, 18.0))
					_cross_arcs.append({
						"p1": pt1,
						"mid": mid,
						"p2": pt2,
						"ring": ring
					})
		
		_shards.clear()
		for ring in range(1, 6):
			for b in range(branch_count):
				var b_next := (b + 1) % branch_count
				var p_in1: Vector2 = branch_endpoints[b][ring - 1]
				var p_in2: Vector2 = branch_endpoints[b_next][ring - 1]
				var p_out1: Vector2 = branch_endpoints[b][ring]
				var p_out2: Vector2 = branch_endpoints[b_next][ring]
				
				var poly_a := PackedVector2Array([p_in1, p_out1, p_out2])
				var poly_b := PackedVector2Array([p_in1, p_out2, p_in2])
				_create_shard(poly_a)
				_create_shard(poly_b)
				
				if ring <= 3 and _rng.randf() > 0.5:
					var m_center := (p_in1 + p_out1 + p_out2) / 3.0
					var m_poly := PackedVector2Array([
						m_center + Vector2(_rng.randf_range(-12, 12), _rng.randf_range(-12, 12)),
						m_center + Vector2(_rng.randf_range(-12, 12), _rng.randf_range(-12, 12)),
						m_center + Vector2(_rng.randf_range(-12, 12), _rng.randf_range(-12, 12))
					])
					_create_shard(m_poly, 1.4)

	func _create_shard(world_pts: PackedVector2Array, speed_mult: float = 1.0) -> void:
		if world_pts.size() < 3:
			return
		var center := Vector2.ZERO
		for pt in world_pts:
			center += pt
		center /= float(world_pts.size())
		
		var local_pts := PackedVector2Array()
		for pt in world_pts:
			local_pts.append(pt - center)
		
		var dir := (center - _epicenter).normalized()
		if dir.length_squared() < 0.001:
			dir = Vector2.RIGHT.rotated(_rng.randf_range(0.0, TAU))
		
		var dist_from_center := center.distance_to(_epicenter)
		var speed: float = _rng.randf_range(520.0, 1250.0) * speed_mult * (1.0 + (dist_from_center / 700.0) * 0.45)
		var velocity := dir * speed + Vector2(_rng.randf_range(-130.0, 130.0), _rng.randf_range(-90.0, 90.0))
		
		# Реалистичный монохромный нейтральный цвет стекла (серебристо-белый)
		var glass_col := Color(0.92, 0.95, 0.98, 0.30)
		
		var offset_angle := _rng.randf_range(0.0, TAU)
		var offset_dist := _rng.randf_range(5.0, 12.0)
		var facet_offset := Vector2(cos(offset_angle), sin(offset_angle)) * offset_dist
		
		_shards.append({
			"local_pts": local_pts,
			"pos": center,
			"facet_offset": facet_offset,
			"facet_tint": glass_col,
			"sheen_phase": _rng.randf_range(0.0, TAU),
			"velocity": velocity,
			"rot": _rng.randf_range(0.0, TAU),
			"rot_speed": _rng.randf_range(-7.5, 7.5),
			"flip_phase": _rng.randf_range(0.0, TAU),
			"flip_speed": _rng.randf_range(5.0, 14.0),
			"color": glass_col,
			"scale": _rng.randf_range(0.85, 1.15)
		})

	func _process(delta: float) -> void:
		_time += delta
		
		if not _shattered and _time >= SHATTER_DELAY:
			_shattered = true
			if is_instance_valid(_parent_battle):
				if _parent_battle.has_method("_on_rimes_glass_break_moment"):
					_parent_battle._on_rimes_glass_break_moment()
				if _parent_battle.has_method("_on_screen_impact_requested"):
					_parent_battle._on_screen_impact_requested(Color(0.98, 0.95, 1.0, 0.85), 20.0, 0.55)
		
		if _shattered:
			for sh in _shards:
				sh.pos += sh.velocity * delta
				sh.velocity *= (1.0 - 0.45 * delta)
				sh.rot += sh.rot_speed * delta
				sh.flip_phase += sh.flip_speed * delta
				sh.scale = maxf(0.0, sh.scale - delta * 0.10)
		
		if _time >= TOTAL_DURATION:
			queue_free()
		else:
			queue_redraw()

	func _draw() -> void:
		if not _shattered:
			_draw_cracking_phase()
		else:
			_draw_shattered_phase()

	func _draw_cracking_phase() -> void:
		var progress := clampf(_time / CRACK_SPREAD_DURATION, 0.0, 1.0)
		var ease_prog := 1.0 - pow(1.0 - progress, 2.5)
		var max_draw_dist: float = maxf(size.x, size.y) * 1.25 * ease_prog
		
		var jitter := Vector2.ZERO
		if _time > 1.15:
			var tension: float = (_time - 1.15) / (SHATTER_DELAY - 1.15)
			jitter = Vector2(randf_range(-1.8, 1.8), randf_range(-1.8, 1.8)) * tension
		
		# Сжатие фасет для образования пустого свободного пространства с чернотой между осколками
		var shrink_factor: float = lerpf(1.0, 0.88, ease_prog)
		
		# 1. Отрисовка смещённых монохромных осколков с черными зазорами между ними
		for sh in _shards:
			var facet_dist: float = sh.pos.distance_to(_epicenter)
			if facet_dist > max_draw_dist:
				continue
			
			var pts: PackedVector2Array = sh.local_pts
			var current_offset: Vector2 = (sh.facet_offset + jitter) * ease_prog
			var facet_center: Vector2 = sh.pos + current_offset
			
			var world_facet := PackedVector2Array()
			for pt in pts:
				world_facet.append(facet_center + pt * shrink_factor)
			
			if world_facet.size() >= 3:
				# Тело осколка (монохромное серебристо-прозрачное стекло с бликом)
				var sheen: float = 0.5 + 0.5 * sin(_time * 3.5 + sh.sheen_phase)
				var facet_col := Color(0.90, 0.93, 0.98, (0.22 + 0.14 * sheen) * ease_prog)
				draw_colored_polygon(world_facet, facet_col)
				
				# Острые сияющие грани осколков
				var edge_col := Color(1.0, 1.0, 1.0, 0.92 * ease_prog)
				for i in range(world_facet.size()):
					var next_i := (i + 1) % world_facet.size()
					draw_line(world_facet[i], world_facet[next_i], edge_col, 1.8)
				
				# Блик на вершине осколка
				draw_circle(world_facet[0], 2.2, Color(1.0, 1.0, 1.0, 0.95 * ease_prog))
		
		# 2. Свечение эпицентра раскола
		var epic_pulse: float = 0.8 + 0.2 * sin(_time * 35.0)
		draw_circle(_epicenter + jitter, 45.0 * epic_pulse, Color(0.85, 0.90, 1.0, 0.35 * ease_prog))
		draw_circle(_epicenter + jitter, 24.0 * epic_pulse, Color(1.0, 1.0, 1.0, 0.85 * ease_prog))
		draw_circle(_epicenter + jitter, 10.0, Color(1.0, 1.0, 1.0, 0.98))
		
		# 3. Основные лучи трещин (с глубокими черными разломами под ними)
		for branch in _crack_branches:
			for i in range(branch.size() - 1):
				var orig_a: Vector2 = branch[i]
				var orig_b: Vector2 = branch[i + 1]
				var p_a: Vector2 = orig_a + jitter
				var p_b: Vector2 = orig_b + jitter
				var d_a: float = orig_a.distance_to(_epicenter)
				var d_b: float = orig_b.distance_to(_epicenter)
				
				if d_a > max_draw_dist:
					break
				
				var end_pt: Vector2 = p_b
				if d_b > max_draw_dist:
					var segment_len: float = orig_a.distance_to(orig_b)
					if segment_len > 0.001:
						var seg_frac: float = (max_draw_dist - d_a) / segment_len
						end_pt = p_a.lerp(p_b, clampf(seg_frac, 0.0, 1.0))
				
				# Черный глубокий зазор разлома между осколками
				draw_line(p_a, end_pt, Color(0.005, 0.002, 0.008, 0.95 * ease_prog), 9.0 * ease_prog)
				# Острое кристаллическое ядро трещины
				draw_line(p_a, end_pt, Color(0.98, 0.99, 1.0, 0.95), 2.2)
		
		# 4. Поперечные трещины паутины с черными просветами
		for arc in _cross_arcs:
			var ring_level: int = arc.ring
			var ring_dist: float = float(ring_level) * (maxf(size.x, size.y) / 5.0) * 0.28
			if ring_dist <= max_draw_dist:
				var p1: Vector2 = arc.p1 + jitter
				var mid: Vector2 = arc.mid + jitter
				var p2: Vector2 = arc.p2 + jitter
				# Черный зазор паутины
				draw_line(p1, mid, Color(0.005, 0.002, 0.008, 0.90 * ease_prog), 6.0 * ease_prog)
				draw_line(mid, p2, Color(0.005, 0.002, 0.008, 0.90 * ease_prog), 6.0 * ease_prog)
				# Кристаллические линии
				draw_line(p1, mid, Color(0.96, 0.98, 1.0, 0.90), 1.6)
				draw_line(mid, p2, Color(0.96, 0.98, 1.0, 0.90), 1.6)

	func _draw_shattered_phase() -> void:
		var elapsed := _time - SHATTER_DELAY
		var fly_duration := TOTAL_DURATION - SHATTER_DELAY
		var alpha: float = clampf(1.0 - (elapsed / fly_duration), 0.0, 1.0)
		alpha = pow(alpha, 1.3)
		
		if alpha <= 0.0:
			return
		
		for sh in _shards:
			var pos: Vector2 = sh.pos
			var rot: float = sh.rot
			var flip_scale_x: float = cos(sh.flip_phase)
			var base_scale: float = sh.scale
			var scale_vec := Vector2(base_scale * flip_scale_x, base_scale)
			
			var pts: PackedVector2Array = sh.local_pts
			var transformed_pts := PackedVector2Array()
			var cos_r := cos(rot)
			var sin_r := sin(rot)
			
			for pt in pts:
				var scaled := Vector2(pt.x * scale_vec.x, pt.y * scale_vec.y)
				var rotated := Vector2(
					scaled.x * cos_r - scaled.y * sin_r,
					scaled.x * sin_r + scaled.y * cos_r
				)
				transformed_pts.append(pos + rotated)
			
			if transformed_pts.size() >= 3:
				var fill_col: Color = sh.color
				fill_col.a *= alpha * (0.35 + 0.65 * absf(flip_scale_x))
				draw_colored_polygon(transformed_pts, fill_col)
				
				var edge_col := Color(1.0, 1.0, 1.0, alpha * 0.95 * absf(flip_scale_x))
				for i in range(transformed_pts.size()):
					var next_i := (i + 1) % transformed_pts.size()
					draw_line(transformed_pts[i], transformed_pts[next_i], edge_col, 1.8)

# ==============================================================================
# Персистентный фон Кровавой Бездны для битвы с Вельзевулом:
# - Стекающие с верхнего края органические реки и струи вязкой крови
# - Рой летающих и жужжащих мух и мошек (хаотичное броуновское парение)
# - Внушительная гора из реалистичных черепов (PNG-текстуры с уникальными углами,
#   яркостью и масштабом), поднимающаяся от нижнего края экрана прямо к подножию
#   карточки Вельзевул (зафиксированной строго по центру).
# - Медленно падающие в небе силуэты людей, за которыми тянутся тёмно-красные следы.
# - Реалистичная ветвистая красная молния, подсвечивающая небо и силуэты на пару секунд.
# - Слабо моросящий постоянный быстрый дождь на заднем фоне (атмосферный белый шум).
# - Затемненный фон и защитная вуаль контрастности для четкой видимости карточек.
# ==============================================================================
class VelzebulBloodBackground extends Control:
	var _time: float = 0.0
	var _parent_battle: Control = null
	var _rng := RandomNumberGenerator.new()

	# Текстуры реалистичных черепов
	var _tex_skull_front: Texture2D = null
	var _tex_skull_side: Texture2D = null

	# Реки крови сверху
	const RIVER_COUNT: int = 12
	var _rivers: Array[Dictionary] = []
	var _blood_droplets: Array[Dictionary] = []
	var _blood_ripples: Array[Dictionary] = []

	# Падающие силуэты людей со следами тёмно-красной крови
	var _falling_silhouettes: Array[Dictionary] = []
	var _silhouette_spawn_timer: float = 1.5

	# Реалистичная красная молния и подсветка неба
	var _lightning_timer: float = 5.0
	var _lightning_flash_intensity: float = 0.0
	var _lightning_bolt_alpha: float = 0.0
	var _lightning_segments: Array[Dictionary] = []
	var _lightning_origin: Vector2 = Vector2.ZERO

	# Слабый постоянный моросящий дождь (белый шум)
	const DRIZZLE_COUNT: int = 180
	var _drizzle_drops: Array[Dictionary] = []

	# Рой мух / мошек
	const FLY_COUNT: int = 56
	var _flies: Array[Dictionary] = []

	# Гора черепов
	var _skulls: Array[Dictionary] = []
	var _last_apex: Vector2 = Vector2.ZERO
	var _skulls_generated: bool = false

	func _init(parent_battle: Control = null) -> void:
		name = "VelzebulBloodBackground"
		_parent_battle = parent_battle
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		z_index = 0
		_load_skull_textures()
		_init_blood_rivers()
		_init_drizzle()
		_init_fly_swarm()

	func _load_skull_textures() -> void:
		var p_front := "res://assets/vfx/velzebul_skull.png"
		var p_side := "res://assets/vfx/velzebul_skull_side.png"
		if ResourceLoader.exists(p_front):
			_tex_skull_front = load(p_front) as Texture2D
		if ResourceLoader.exists(p_side):
			_tex_skull_side = load(p_side) as Texture2D

	func _init_blood_rivers() -> void:
		_rivers.clear()
		_blood_droplets.clear()
		_blood_ripples.clear()
		var w: float = size.x if size.x > 0.0 else 1600.0
		var x_slots: Array[float] = [
			0.05, 0.12, 0.20, 0.28, 0.38, 0.47, 0.53, 0.62, 0.72, 0.80, 0.88, 0.95
		]
		for i in range(RIVER_COUNT):
			var slot_x: float = x_slots[i] * w if i < x_slots.size() else _rng.randf_range(0.0, w)
			_rivers.append({
				"base_x": slot_x + _rng.randf_range(-15.0, 15.0),
				"width": _rng.randf_range(18.0, 38.0),
				"speed": _rng.randf_range(80.0, 150.0),
				"phase": _rng.randf_range(0.0, TAU),
				"freq": _rng.randf_range(0.008, 0.018),
				"amp": _rng.randf_range(12.0, 26.0),
			})

		for i in range(32):
			_blood_droplets.append(_create_blood_droplet(true))

	func _init_drizzle() -> void:
		_drizzle_drops.clear()
		var w: float = size.x if size.x > 0.0 else 1600.0
		var h: float = size.y if size.y > 0.0 else 900.0
		for i in range(DRIZZLE_COUNT):
			_drizzle_drops.append({
				"pos": Vector2(_rng.randf_range(-40.0, w + 40.0), _rng.randf_range(-20.0, h + 20.0)),
				"speed": _rng.randf_range(850.0, 1250.0),
				"len": _rng.randf_range(11.0, 22.0),
				"slant": _rng.randf_range(-0.13, -0.07),
				"alpha": _rng.randf_range(0.12, 0.28)
			})

	func _spawn_falling_silhouette(w: float, h: float) -> void:
		var start_x: float = _rng.randf_range(w * 0.08, w * 0.92)
		var start_y: float = _rng.randf_range(-70.0, -35.0)
		_falling_silhouettes.append({
			"pos": Vector2(start_x, start_y),
			"vx": _rng.randf_range(-10.0, 10.0),
			"vy": _rng.randf_range(38.0, 68.0),
			"rot": _rng.randf_range(-0.6, 0.6),
			"rot_speed": _rng.randf_range(-0.25, 0.25),
			"scale": _rng.randf_range(0.85, 1.30),
			"pose": _rng.randi_range(0, 2),
			"trail_timer": 0.0,
			"trail": [],
			"is_active": true
		})

	func _trigger_lightning(w: float, h: float) -> void:
		_lightning_segments.clear()
		var start_x: float = _rng.randf_range(w * 0.15, w * 0.85)
		_lightning_origin = Vector2(start_x, 0.0)
		var end_x: float = clampf(start_x + _rng.randf_range(-220.0, 220.0), 60.0, w - 60.0)
		var end_y: float = _rng.randf_range(h * 0.55, h * 0.88)
		var p_end := Vector2(end_x, end_y)

		_build_lightning_segment(_lightning_origin, p_end, 72.0, 5, 3.8, 0.55)
		_lightning_flash_intensity = 1.0
		_lightning_bolt_alpha = 1.0
		_lightning_timer = _rng.randf_range(9.0, 16.0)

	func _build_lightning_segment(p1: Vector2, p2: Vector2, disp: float, depth: int, thick: float, branch_prob: float) -> void:
		if depth <= 0 or p1.distance_to(p2) < 16.0:
			_lightning_segments.append({
				"p1": p1,
				"p2": p2,
				"thick": thick
			})
			return

		var mid: Vector2 = (p1 + p2) * 0.5
		var norm: Vector2 = Vector2(-(p2.y - p1.y), p2.x - p1.x).normalized()
		mid += norm * _rng.randf_range(-disp, disp)

		_build_lightning_segment(p1, mid, disp * 0.55, depth - 1, thick * 0.92, branch_prob * 0.7)
		_build_lightning_segment(mid, p2, disp * 0.55, depth - 1, thick * 0.92, branch_prob * 0.7)

		if _rng.randf() < branch_prob and depth >= 2:
			var seg_vec: Vector2 = (p2 - p1)
			var angle_offset: float = _rng.randf_range(0.35, 0.80) * (1.0 if _rng.randf() < 0.5 else -1.0)
			var branch_dir: Vector2 = seg_vec.normalized().rotated(angle_offset)
			var branch_len: float = seg_vec.length() * _rng.randf_range(0.40, 0.68)
			var branch_end: Vector2 = mid + branch_dir * branch_len
			_build_lightning_segment(mid, branch_end, disp * 0.45, depth - 1, thick * 0.60, branch_prob * 0.3)

	func _create_blood_droplet(random_y: bool = false) -> Dictionary:
		var w: float = size.x if size.x > 0.0 else 1600.0
		var h: float = size.y if size.y > 0.0 else 900.0
		var r_idx: int = _rng.randi_range(0, _rivers.size() - 1) if not _rivers.is_empty() else 0
		var target_x: float = _rivers[r_idx].base_x if not _rivers.is_empty() else _rng.randf_range(0.0, w)
		return {
			"x": target_x + _rng.randf_range(-6.0, 6.0),
			"y": _rng.randf_range(-20.0, h) if random_y else _rng.randf_range(-40.0, -10.0),
			"vy": _rng.randf_range(190.0, 390.0),
			"radius": _rng.randf_range(2.0, 4.8),
			"length": _rng.randf_range(7.0, 18.0),
			"alpha": _rng.randf_range(0.70, 0.95)
		}

	func _init_fly_swarm() -> void:
		_flies.clear()
		var w: float = size.x if size.x > 0.0 else 1600.0
		var h: float = size.y if size.y > 0.0 else 900.0
		for i in range(FLY_COUNT):
			var angle: float = _rng.randf_range(0.0, TAU)
			var spd: float = _rng.randf_range(28.0, 58.0)
			_flies.append({
				"pos": Vector2(_rng.randf_range(50.0, w - 50.0), _rng.randf_range(80.0, h - 80.0)),
				"vel": Vector2(cos(angle), sin(angle)) * spd,
				"speed": spd,
				"heading": angle,
				"jitter_timer": _rng.randf_range(0.18, 0.45),
				"wing_phase": _rng.randf_range(0.0, TAU),
				"buzz_phase": _rng.randf_range(0.0, TAU),
				"size": _rng.randf_range(1.8, 3.2),
				"is_swarm_center": (_rng.randf() < 0.45)
			})

	func _get_velzebul_apex(w: float, h: float) -> Vector2:
		if is_instance_valid(_parent_battle):
			var cont = _parent_battle.get("enemies_container")
			if cont != null and is_instance_valid(cont):
				for child in cont.get_children():
					if child is Control and child.has_meta("unit"):
						var u: CombatUnit = child.get_meta("unit")
						if u != null and u.id == "velzebul_boss":
							var r: Rect2 = child.get_global_rect()
							if r.size.x > 10.0 and r.size.y > 10.0:
								return Vector2(r.get_center().x, r.end.y - 8.0)
		return Vector2(w * 0.5, h * 0.58)

	func _generate_skull_mountain(apex: Vector2, w: float, h: float) -> void:
		_skulls.clear()
		_last_apex = apex
		_skulls_generated = true

		var top_hw: float = 120.0
		var base_hw: float = clampf(w * 0.32, 420.0, 560.0)
		var tiers: int = 14

		for t in range(tiers):
			var frac: float = float(t) / float(tiers - 1)
			var cur_hw: float = lerpf(top_hw, base_hw, pow(frac, 1.15))
			var cur_y: float = lerpf(apex.y + 12.0, h - 16.0, frac)
			var skulls_in_tier: int = int(round(lerpf(6.0, 26.0, frac)))

			for k in range(skulls_in_tier):
				var norm_x: float = (float(k) + 0.5) / float(skulls_in_tier)
				var j_x: float = _rng.randf_range(-14.0, 14.0)
				var j_y: float = _rng.randf_range(-9.0, 9.0)
				var sx: float = apex.x + lerpf(-cur_hw, cur_hw, norm_x) + j_x
				var sy: float = cur_y + j_y

				var base_scale: float = lerpf(0.14, 0.25, frac) + _rng.randf_range(-0.02, 0.02)
				var flip_x: float = -1.0 if _rng.randf() < 0.5 else 1.0
				var scale_vec := Vector2(base_scale * flip_x, base_scale)

				var tilt: float = _rng.randf_range(-0.45, 0.45)
				var chosen_tex: Texture2D = _tex_skull_front if (_rng.randf() < 0.60 or _tex_skull_side == null) else _tex_skull_side
				if chosen_tex == null:
					chosen_tex = _tex_skull_front

				var brightness: float = lerpf(0.40, 0.95, _rng.randf())
				if frac < 0.25:
					brightness = lerpf(0.60, 1.05, _rng.randf())

				var tint_type: float = _rng.randf()
				var tint_col: Color
				if tint_type < 0.52:
					tint_col = Color(0.88, 0.85, 0.78)
				elif tint_type < 0.82:
					tint_col = Color(0.76, 0.32, 0.36)
				else:
					tint_col = Color(0.58, 0.54, 0.52)

				var mod_col := Color(tint_col.r * brightness, tint_col.g * brightness, tint_col.b * brightness, 0.96)

				_skulls.append({
					"pos": Vector2(sx, sy),
					"scale": scale_vec,
					"tilt": tilt,
					"tex": chosen_tex,
					"modulate": mod_col,
					"r": lerpf(9.0, 16.5, frac),
					"has_eye_glow": (_rng.randf() < 0.32)
				})

	func _process(delta: float) -> void:
		_time += delta
		var w: float = size.x if size.x > 0.0 else 1600.0
		var h: float = size.y if size.y > 0.0 else 900.0

		var apex := _get_velzebul_apex(w, h)
		if not _skulls_generated or _last_apex.distance_to(apex) > 4.0:
			_generate_skull_mountain(apex, w, h)

		# 1. Силуэты падающих людей и затухание следов крови
		_silhouette_spawn_timer -= delta
		if _silhouette_spawn_timer <= 0.0 and _falling_silhouettes.size() < 6:
			_silhouette_spawn_timer = _rng.randf_range(3.5, 7.5)
			_spawn_falling_silhouette(w, h)

		for i in range(_falling_silhouettes.size() - 1, -1, -1):
			var sil: Dictionary = _falling_silhouettes[i]
			if sil.is_active:
				sil.pos.y += sil.vy * delta
				sil.pos.x += sil.vx * delta
				sil.rot += sil.rot_speed * delta
				sil.trail_timer -= delta
				if sil.trail_timer <= 0.0:
					sil.trail_timer = 0.06
					sil.trail.append({
						"pos": sil.pos,
						"alpha": 1.0,
						"width": 14.0 * sil.scale
					})
				if sil.pos.y > h + 90.0:
					sil.is_active = false

			# Затухание тёмно-красных следов
			var trail: Array = sil.trail
			for j in range(trail.size() - 1, -1, -1):
				var pt: Dictionary = trail[j]
				pt.alpha -= delta * 0.075 # след медленно исчезает за ~13 секунд
				if pt.alpha <= 0.0:
					trail.remove_at(j)

			if not sil.is_active and trail.is_empty():
				_falling_silhouettes.remove_at(i)

		# 2. Реалистичная красная молния и освещение неба
		_lightning_timer -= delta
		if _lightning_timer <= 0.0:
			_trigger_lightning(w, h)

		if _lightning_flash_intensity > 0.0:
			_lightning_flash_intensity = maxf(0.0, _lightning_flash_intensity - delta * 0.52) # свечение длится ~1.9 секунды
		if _lightning_bolt_alpha > 0.0:
			_lightning_bolt_alpha = maxf(0.0, _lightning_bolt_alpha - delta * 2.3) # яркий разряд молнии

		# 3. Моросящий дождь (белый шум)
		if _drizzle_drops.is_empty():
			_init_drizzle()
		for dr in _drizzle_drops:
			dr.pos.y += dr.speed * delta
			dr.pos.x += dr.speed * dr.slant * delta
			if dr.pos.y > h + 25.0 or dr.pos.x < -40.0:
				dr.pos.y = _rng.randf_range(-30.0, -5.0)
				dr.pos.x = _rng.randf_range(0.0, w + 70.0)
				dr.speed = _rng.randf_range(850.0, 1250.0)
				dr.len = _rng.randf_range(11.0, 22.0)
				dr.alpha = _rng.randf_range(0.12, 0.28)

		# 4. Капли крови из верхних потоков
		for d in _blood_droplets:
			d.y += d.vy * delta
			if d.y > h + 15.0:
				if _blood_ripples.size() < 24 and _rng.randf() < 0.6:
					_blood_ripples.append({
						"x": d.x,
						"y": h - _rng.randf_range(2.0, 18.0),
						"radius": 1.0,
						"max_radius": _rng.randf_range(8.0, 22.0),
						"alpha": 0.85
					})
				var fresh: Dictionary = _create_blood_droplet(false)
				d.x = fresh.x
				d.y = fresh.y
				d.vy = fresh.vy
				d.radius = fresh.radius
				d.length = fresh.length
				d.alpha = fresh.alpha

		for i in range(_blood_ripples.size() - 1, -1, -1):
			var rip = _blood_ripples[i]
			rip.radius += delta * 24.0
			rip.alpha -= delta * 1.35
			if rip.alpha <= 0.0 or rip.radius >= rip.max_radius:
				_blood_ripples.remove_at(i)

		# 5. Мухи
		for f in _flies:
			f.wing_phase += delta * 45.0
			f.buzz_phase += delta * 8.0
			f.jitter_timer -= delta

			if f.jitter_timer <= 0.0:
				f.jitter_timer = _rng.randf_range(0.18, 0.45)
				var steer_target := apex if f.is_swarm_center else Vector2(w * 0.5, h * 0.5)
				var to_target: Vector2 = (steer_target - f.pos)
				var bias_angle: float = to_target.angle() if to_target.length() > 220.0 else f.heading
				f.heading = lerp_angle(f.heading, bias_angle + _rng.randf_range(-0.65, 0.65), 0.40)
				f.speed = _rng.randf_range(28.0, 58.0)
				f.vel = Vector2(cos(f.heading), sin(f.heading)) * f.speed

			var buzz := Vector2(sin(f.buzz_phase * 3.2), cos(f.buzz_phase * 2.6)) * 2.2
			f.pos += (f.vel + buzz) * delta

			if f.pos.x < -25.0: f.pos.x = w + 20.0
			elif f.pos.x > w + 25.0: f.pos.x = -20.0
			if f.pos.y < -25.0: f.pos.y = h + 20.0
			elif f.pos.y > h + 25.0: f.pos.y = -20.0

		queue_redraw()

	func _draw() -> void:
		var w: float = size.x if size.x > 0.0 else 1600.0
		var h: float = size.y if size.y > 0.0 else 900.0
		var screen_rect := Rect2(Vector2.ZERO, Vector2(w, h))

		# 1. Глубокий темный фон бездны
		draw_rect(screen_rect, Color(0.003, 0.001, 0.002, 1.0), true)

		var apex := _get_velzebul_apex(w, h)

		# 2. Зловещее багровое свечение
		_draw_soft_radial_glow(apex + Vector2(0.0, 60.0), 460.0, Color(0.42, 0.02, 0.06), 0.18 + 0.03 * sin(_time * 1.6))
		_draw_soft_radial_glow(Vector2(w * 0.20, h * 0.35), 380.0, Color(0.35, 0.015, 0.04), 0.14)
		_draw_soft_radial_glow(Vector2(w * 0.80, h * 0.35), 380.0, Color(0.35, 0.015, 0.04), 0.14)

		# 3. Вспышка неба от реалистичной молнии (подсвечивает всё небо на пару секунд)
		_draw_lightning_sky_illumination(screen_rect)

		# 4. Стекающие сверху реки крови (задний план)
		_draw_blood_rivers(w, h)

		# 5. Капли крови и всплески
		_draw_blood_droplets()

		# 6. Медленно падающие силуэты людей со следами темной крови
		_draw_falling_silhouettes()

		# 7. Реалистичная ветвистая красная молния (разряд)
		_draw_lightning_bolt()

		# 8. Слабый постоянный моросящий дождь (быстрый легкий дождик, белый шум)
		_draw_drizzle()

		# 9. Гора из реалистичных черепов
		_draw_skull_mountain(apex, w, h)

		# 10. Кровавый озерный бассейн у основания экрана
		_draw_bottom_blood_pool(w, h)

		# 11. Защитная вуаль контрастности карточек (гарантирует читаемость UI)
		_draw_card_zone_contrast_veil(w, h)

		# 12. Рой летающих и жужжащих мух и мошек (передний план)
		_draw_fly_swarm()

		# 13. Виньетка по краям экрана
		_draw_vignette(w, h)

	func _draw_soft_radial_glow(center: Vector2, radius: float, color: Color, max_alpha: float) -> void:
		var rings := 7
		for i in range(rings, 0, -1):
			var r: float = radius * (float(i) / float(rings))
			var t: float = float(i) / float(rings)
			var a: float = max_alpha * (1.0 - t * t)
			draw_circle(center, r, Color(color.r, color.g, color.b, a))

	func _draw_lightning_sky_illumination(screen_rect: Rect2) -> void:
		if _lightning_flash_intensity > 0.001:
			var flash_a: float = _lightning_flash_intensity * 0.40
			draw_rect(screen_rect, Color(0.68, 0.02, 0.07, flash_a), true)
			_draw_soft_radial_glow(_lightning_origin, 850.0, Color(0.95, 0.12, 0.18), flash_a * 0.85)

	func _draw_lightning_bolt() -> void:
		if _lightning_bolt_alpha > 0.005:
			for seg in _lightning_segments:
				var p1: Vector2 = seg.p1
				var p2: Vector2 = seg.p2
				var th: float = seg.thick
				# 1. Внешняя глубокая багровая корона
				draw_line(p1, p2, Color(0.72, 0.02, 0.08, _lightning_bolt_alpha * 0.42), th * 5.0)
				# 2. Артериальное яркое свечение
				draw_line(p1, p2, Color(0.96, 0.10, 0.18, _lightning_bolt_alpha * 0.85), th * 2.4)
				# 3. Раскаленное бело-розовое ядро
				draw_line(p1, p2, Color(1.0, 0.82, 0.86, _lightning_bolt_alpha * 0.98), maxf(1.0, th * 0.9))

	func _draw_falling_silhouettes() -> void:
		# Сначала отрисовываем тёмно-красные следы (шлейфы)
		for sil in _falling_silhouettes:
			var trail: Array = sil.trail
			if trail.size() >= 2:
				for t_idx in range(trail.size() - 1):
					var pt1: Dictionary = trail[t_idx]
					var pt2: Dictionary = trail[t_idx + 1]
					var avg_a: float = (pt1.alpha + pt2.alpha) * 0.5
					var avg_w: float = (pt1.width + pt2.width) * 0.5
					# Внешний темный кровавый шлейф
					draw_line(pt1.pos, pt2.pos, Color(0.18, 0.004, 0.012, avg_a * 0.65), avg_w * 1.5)
					# Насыщенная багровая полоса следа
					draw_line(pt1.pos, pt2.pos, Color(0.32, 0.010, 0.028, avg_a * 0.88), avg_w * 0.75)
					# Тонкое темное ядро
					draw_line(pt1.pos, pt2.pos, Color(0.48, 0.018, 0.040, avg_a * 0.60), avg_w * 0.3)

		# Затем отрисовываем активные падающие силуэты
		for sil in _falling_silhouettes:
			if sil.is_active:
				var pos: Vector2 = sil.pos
				var rot: float = sil.rot
				var sc: float = sil.scale
				var pose: int = sil.pose

				# Подсветка от молнии: при вспышке силуэт озаряется алым контуром
				var lit_col := Color(0.03, 0.008, 0.015, 0.96)
				if _lightning_flash_intensity > 0.0:
					lit_col = lit_col.lerp(Color(0.85, 0.12, 0.18, 0.98), _lightning_flash_intensity * 0.85)

				draw_set_transform(pos, rot, Vector2(sc, sc))
				_draw_humanoid_silhouette_pose(pose, lit_col)
				draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	func _draw_humanoid_silhouette_pose(pose: int, col: Color) -> void:
		# Оболочка свечения от молнии при сильной вспышке
		if _lightning_flash_intensity > 0.1:
			var halo_col := Color(0.95, 0.20, 0.25, _lightning_flash_intensity * 0.40)
			draw_circle(Vector2(0.0, -18.0 if pose != 1 else 18.0), 6.5, halo_col)

		match pose:
			0: # Беспомощное падение спиной/лицом вниз, раскинутые руки и согнутые ноги
				draw_circle(Vector2(0.0, -20.0), 4.5, col)
				var torso_poly := PackedVector2Array([
					Vector2(-3.5, -15.0), Vector2(3.5, -15.0),
					Vector2(3.0, 2.0), Vector2(-3.0, 2.0)
				])
				draw_colored_polygon(torso_poly, col)
				draw_line(Vector2(-3.5, -13.0), Vector2(-9.0, -7.0), col, 2.4)
				draw_line(Vector2(-9.0, -7.0), Vector2(-13.0, 0.0), col, 2.0)
				draw_line(Vector2(3.5, -13.0), Vector2(10.0, -8.0), col, 2.4)
				draw_line(Vector2(10.0, -8.0), Vector2(14.0, -1.0), col, 2.0)
				draw_line(Vector2(-2.5, 2.0), Vector2(-5.0, 14.0), col, 2.6)
				draw_line(Vector2(-5.0, 14.0), Vector2(-7.0, 25.0), col, 2.2)
				draw_line(Vector2(2.5, 2.0), Vector2(6.0, 13.0), col, 2.6)
				draw_line(Vector2(6.0, 13.0), Vector2(8.0, 24.0), col, 2.2)

			1: # Ныряющее падение головой вниз
				draw_circle(Vector2(0.0, 20.0), 4.5, col)
				var torso_poly := PackedVector2Array([
					Vector2(-3.5, 15.0), Vector2(3.5, 15.0),
					Vector2(3.0, -2.0), Vector2(-3.0, -2.0)
				])
				draw_colored_polygon(torso_poly, col)
				draw_line(Vector2(-3.5, 13.0), Vector2(-8.0, 4.0), col, 2.4)
				draw_line(Vector2(-8.0, 4.0), Vector2(-10.0, -6.0), col, 2.0)
				draw_line(Vector2(3.5, 13.0), Vector2(8.0, 5.0), col, 2.4)
				draw_line(Vector2(8.0, 5.0), Vector2(11.0, -5.0), col, 2.0)
				draw_line(Vector2(-2.5, -2.0), Vector2(-4.0, -14.0), col, 2.6)
				draw_line(Vector2(-4.0, -14.0), Vector2(-6.0, -25.0), col, 2.2)
				draw_line(Vector2(2.5, -2.0), Vector2(5.0, -13.0), col, 2.6)
				draw_line(Vector2(5.0, -13.0), Vector2(7.0, -24.0), col, 2.2)

			2: # Скрученное / падающее боком тело в судороге
				draw_circle(Vector2(-5.0, -17.0), 4.2, col)
				var torso_poly := PackedVector2Array([
					Vector2(-6.0, -12.0), Vector2(1.0, -14.0),
					Vector2(5.0, 1.0), Vector2(-1.0, 3.0)
				])
				draw_colored_polygon(torso_poly, col)
				draw_line(Vector2(-3.0, -11.0), Vector2(-9.0, -3.0), col, 2.4)
				draw_line(Vector2(-9.0, -3.0), Vector2(-7.0, 5.0), col, 2.0)
				draw_line(Vector2(2.0, -10.0), Vector2(8.0, -4.0), col, 2.4)
				draw_line(Vector2(8.0, -4.0), Vector2(5.0, 4.0), col, 2.0)
				draw_line(Vector2(-1.0, 3.0), Vector2(-4.0, 15.0), col, 2.6)
				draw_line(Vector2(-4.0, 15.0), Vector2(3.0, 23.0), col, 2.2)
				draw_line(Vector2(4.0, 2.0), Vector2(9.0, 12.0), col, 2.6)
				draw_line(Vector2(9.0, 12.0), Vector2(6.0, 22.0), col, 2.2)

	func _draw_drizzle() -> void:
		for dr in _drizzle_drops:
			var p1: Vector2 = dr.pos
			var p2: Vector2 = dr.pos - Vector2(dr.slant * dr.len, dr.len)
			var col := Color(0.85, 0.88, 0.94, dr.alpha)
			draw_line(p2, p1, col, 1.0)

	func _draw_blood_rivers(w: float, h: float) -> void:
		var steps: int = 36
		var step_h: float = (h + 40.0) / float(steps)

		for riv in _rivers:
			var left_outer := PackedVector2Array()
			var right_outer := PackedVector2Array()
			var left_mid := PackedVector2Array()
			var right_mid := PackedVector2Array()
			var left_core := PackedVector2Array()
			var right_core := PackedVector2Array()

			for s in range(steps + 1):
				var cur_y: float = -20.0 + float(s) * step_h
				var wave: float = sin(cur_y * riv.freq + _time * (riv.speed * 0.02) + riv.phase) * riv.amp
				var micro: float = sin(cur_y * 0.05 - _time * 4.5 + riv.phase) * 3.0
				var cx: float = riv.base_x + wave + micro

				var drip_pulse: float = pow(abs(sin(cur_y * 0.028 + _time * 2.8 + riv.phase)), 2.2) * 0.55
				var w_half: float = riv.width * 0.5 * (0.75 + drip_pulse + 0.15 * sin(cur_y * 0.06 - _time * 2.0))
				var mid_hw: float = w_half * 0.65
				var core_hw: float = w_half * 0.35

				left_outer.append(Vector2(cx - w_half, cur_y))
				right_outer.append(Vector2(cx + w_half, cur_y))
				left_mid.append(Vector2(cx - mid_hw, cur_y))
				right_mid.append(Vector2(cx + mid_hw, cur_y))
				left_core.append(Vector2(cx - core_hw, cur_y))
				right_core.append(Vector2(cx + core_hw, cur_y))

			var poly_outer := PackedVector2Array()
			poly_outer.append_array(left_outer)
			right_outer.reverse()
			poly_outer.append_array(right_outer)

			var poly_mid := PackedVector2Array()
			poly_mid.append_array(left_mid)
			right_mid.reverse()
			poly_mid.append_array(right_mid)

			var poly_core := PackedVector2Array()
			poly_core.append_array(left_core)
			right_core.reverse()
			poly_core.append_array(right_core)

			if poly_outer.size() >= 3:
				draw_colored_polygon(poly_outer, Color(0.18, 0.008, 0.020, 0.95))
			if poly_mid.size() >= 3:
				draw_colored_polygon(poly_mid, Color(0.50, 0.020, 0.055, 0.98))
			if poly_core.size() >= 3:
				draw_colored_polygon(poly_core, Color(0.74, 0.040, 0.090, 0.96))

			# Глянцевый блик по гребню потока
			for s in range(steps):
				var p1: Vector2 = left_core[s].lerp(right_core[steps - s], 0.5)
				var p2: Vector2 = left_core[s + 1].lerp(right_core[steps - 1 - s], 0.5)
				draw_line(p1, p2, Color(1.0, 0.65, 0.70, 0.60), 1.6)

	func _draw_blood_droplets() -> void:
		for d in _blood_droplets:
			var head := Vector2(d.x, d.y)
			var tail := Vector2(d.x, d.y - d.length)
			var col := Color(0.78, 0.04, 0.10, d.alpha)
			draw_circle(head, d.radius, col)
			draw_line(tail, head, Color(0.50, 0.02, 0.05, d.alpha * 0.8), d.radius * 1.4)
			draw_circle(head + Vector2(-d.radius * 0.25, -d.radius * 0.25), d.radius * 0.35, Color(1.0, 0.65, 0.70, d.alpha * 0.75))

		for rip in _blood_ripples:
			var rip_col := Color(0.85, 0.05, 0.12, rip.alpha)
			draw_arc(Vector2(rip.x, rip.y), rip.radius, 0.0, TAU, 18, rip_col, 1.6)

	func _draw_skull_mountain(apex: Vector2, w: float, h: float) -> void:
		var top_hw: float = 120.0
		var base_hw: float = clampf(w * 0.32, 420.0, 560.0)

		# 1. Фоновый темный монолит горы (базовая масса костей и запекшейся крови)
		var mound_pts := PackedVector2Array()
		mound_pts.append(Vector2(apex.x - base_hw - 40.0, h))
		for s in range(16):
			var f: float = float(s) / 15.0
			var mx: float = lerpf(apex.x - base_hw - 40.0, apex.x - top_hw, f) + sin(f * 12.0) * 12.0
			var my: float = lerpf(h, apex.y + 4.0, f)
			mound_pts.append(Vector2(mx, my))
		mound_pts.append(Vector2(apex.x - top_hw, apex.y + 4.0))
		mound_pts.append(Vector2(apex.x + top_hw, apex.y + 4.0))
		for s in range(16):
			var f: float = float(s) / 15.0
			var mx: float = lerpf(apex.x + top_hw, apex.x + base_hw + 40.0, f) + sin(f * 12.0 + 1.8) * 12.0
			var my: float = lerpf(apex.y + 4.0, h, f)
			mound_pts.append(Vector2(mx, my))
		mound_pts.append(Vector2(apex.x + base_hw + 40.0, h))

		draw_colored_polygon(mound_pts, Color(0.020, 0.005, 0.008, 0.98))

		# 2. Отрисовка каждого реалистичного черепа в насыпи
		for sk in _skulls:
			_draw_single_skull(sk)

		# 3. Багровый туман у подножия карточки
		var pulse_a: float = 0.20 + 0.06 * sin(_time * 2.2)
		draw_circle(apex + Vector2(0.0, 15.0), top_hw * 0.9, Color(0.60, 0.03, 0.08, pulse_a))

	func _draw_single_skull(sk: Dictionary) -> void:
		var tex: Texture2D = sk.get("tex", null)
		var pos: Vector2 = sk.pos
		var tilt: float = sk.tilt
		var scale_vec: Vector2 = sk.scale
		var mod_col: Color = sk.modulate

		if tex != null:
			draw_set_transform(pos, tilt, scale_vec)
			var tex_sz: Vector2 = tex.get_size()
			draw_texture(tex, -tex_sz * 0.5, mod_col)
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		else:
			var r: float = sk.r
			draw_circle(pos, r, mod_col)

		if sk.has_eye_glow:
			var glow_pulse: float = 0.55 + 0.45 * sin(_time * 4.0 + pos.x * 0.1)
			var glow_col := Color(0.95, 0.08, 0.14, 0.80 * glow_pulse)
			var eye_offset: float = absf(scale_vec.x) * 16.0
			var cos_t: float = cos(tilt)
			var sin_t: float = sin(tilt)
			var left_eye := pos + Vector2(-eye_offset * cos_t, -eye_offset * sin_t)
			var right_eye := pos + Vector2(eye_offset * cos_t, eye_offset * sin_t)
			draw_circle(left_eye, 2.0, glow_col)
			draw_circle(right_eye, 2.0, glow_col)

	func _draw_card_zone_contrast_veil(w: float, h: float) -> void:
		# Мягкое затемнение зоны карточек союзников и противников для идеальной читаемости
		var zone_y1: float = 160.0
		var zone_y2: float = 780.0
		var veil_color := Color(0.003, 0.001, 0.002, 0.45)
		draw_rect(Rect2(0, zone_y1, w, zone_y2 - zone_y1), veil_color)

	func _draw_bottom_blood_pool(w: float, h: float) -> void:
		var pool_outer := PackedVector2Array()
		pool_outer.append(Vector2(0.0, h))
		var pool_steps := 50
		for s in range(pool_steps + 1):
			var px: float = float(s) * (w / float(pool_steps))
			var wave: float = sin(px * 0.02 + _time * 2.8) * 6.0 + sin(px * 0.05 - _time * 4.5) * 2.5
			var py: float = h - (32.0 + wave)
			pool_outer.append(Vector2(px, py))
		pool_outer.append(Vector2(w, h))

		draw_colored_polygon(pool_outer, Color(0.38, 0.015, 0.045, 0.95))

		for s in range(pool_steps):
			var px1: float = float(s) * (w / float(pool_steps))
			var py1: float = h - (32.0 + sin(px1 * 0.02 + _time * 2.8) * 6.0 + sin(px1 * 0.05 - _time * 4.5) * 2.5)
			var px2: float = float(s + 1) * (w / float(pool_steps))
			var py2: float = h - (32.0 + sin(px2 * 0.02 + _time * 2.8) * 6.0 + sin(px2 * 0.05 - _time * 4.5) * 2.5)
			draw_line(Vector2(px1, py1), Vector2(px2, py2), Color(0.85, 0.22, 0.28, 0.70), 1.8)

	func _draw_fly_swarm() -> void:
		for f in _flies:
			var pos: Vector2 = f.pos
			var sz: float = f.size
			var dir: Vector2 = f.vel.normalized()
			if dir.length_squared() < 0.01:
				dir = Vector2.RIGHT
			var norm := Vector2(-dir.y, dir.x)

			# 1. Тело мухи
			var head_pos: Vector2 = pos + dir * (sz * 0.8)
			var abdomen_pos: Vector2 = pos - dir * (sz * 1.0)
			draw_circle(abdomen_pos, sz * 0.95, Color(0.04, 0.04, 0.06, 0.95))
			draw_circle(pos, sz * 0.75, Color(0.06, 0.07, 0.08, 0.98))
			draw_circle(head_pos, sz * 0.65, Color(0.03, 0.03, 0.04, 0.98))

			var left_eye: Vector2 = head_pos + norm * (sz * 0.35)
			var right_eye: Vector2 = head_pos - norm * (sz * 0.35)
			draw_circle(left_eye, sz * 0.24, Color(0.72, 0.06, 0.10, 0.85))
			draw_circle(right_eye, sz * 0.24, Color(0.72, 0.06, 0.10, 0.85))

			# 2. Пара вибрирующих крыльев
			var wing_flutter: float = sin(f.wing_phase)
			var wing_len: float = sz * 2.4
			var wing_w: float = sz * 1.1

			var left_wing_tip: Vector2 = pos + norm * (wing_len + wing_flutter * sz * 0.5) - dir * (sz * 0.5)
			var right_wing_tip: Vector2 = pos - norm * (wing_len - wing_flutter * sz * 0.5) - dir * (sz * 0.5)

			var left_pts := PackedVector2Array([
				pos + norm * (sz * 0.3),
				left_wing_tip + norm * (wing_w * 0.4),
				left_wing_tip - norm * (wing_w * 0.4),
				pos - dir * (sz * 0.4)
			])
			var right_pts := PackedVector2Array([
				pos - norm * (sz * 0.3),
				right_wing_tip + norm * (wing_w * 0.4),
				right_wing_tip + norm * (wing_w * 0.4),
				pos - dir * (sz * 0.4)
			])

			var wing_col := Color(0.78, 0.84, 0.92, 0.42 + 0.18 * absf(wing_flutter))
			draw_colored_polygon(left_pts, wing_col)
			draw_colored_polygon(right_pts, wing_col)

	func _draw_vignette(w: float, h: float) -> void:
		var edge_w: float = 120.0
		var c_dark := Color(0.003, 0.001, 0.002, 0.96)
		var c_clear := Color(0.003, 0.001, 0.002, 0.0)

		draw_rect(Rect2(0, 0, w, edge_w), c_dark.lerp(c_clear, 0.35))
		draw_rect(Rect2(0, h - edge_w, w, edge_w), c_dark.lerp(c_clear, 0.25))
		draw_rect(Rect2(0, 0, edge_w, h), c_dark.lerp(c_clear, 0.35))
		draw_rect(Rect2(w - edge_w, 0, edge_w, h), c_dark.lerp(c_clear, 0.35))

# ========================================================
# ОВЕРЛЕЙ ИССУШЕНИЯ (ШТРИХОВКА ШКАЛЫ ХП ПРИ УМЕНЬШЕНИИ МАКС. ХП)
# ========================================================
class WitherThresholdsOverlay extends Control:
	var target_unit: CombatUnit = null

	func _init(u: CombatUnit) -> void:
		name = "WitherThresholdsOverlay"
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		target_unit = u

	func _draw() -> void:
		if target_unit == null or not target_unit.is_alive():
			return
		if not target_unit.has_meta("wither_reduced_pct"):
			return
		var red_pct: float = float(target_unit.get_meta("wither_reduced_pct", 0.0))
		if red_pct <= 0.0:
			return

		var w := size.x
		var h := size.y
		if w <= 0.0 or h <= 0.0:
			return

		var start_x := (1.0 - red_pct) * w
		var width := red_pct * w

		# Серая подложка ограничения восстанавливаемого ХП
		draw_rect(Rect2(start_x, 0.0, width, h), Color(0.16, 0.16, 0.20, 0.88))

		# Диагональная серая штриховка
		var stripe_col := Color(0.65, 0.65, 0.72, 0.80)
		var stripe_step: float = 7.0
		var x: float = start_x - h
		while x < start_x + width + h:
			var p1 := Vector2(x, h)
			var p2 := Vector2(x + h, 0.0)
			var x1 := clampf(p1.x, start_x, start_x + width)
			var y1 := h - (x1 - p1.x)
			var x2 := clampf(p2.x, start_x, start_x + width)
			var y2 := h - (x2 - p1.x)
			if x1 < x2:
				draw_line(Vector2(x1, y1), Vector2(x2, y2), stripe_col, 1.2)
			x += stripe_step

		# Левая граница заблокированной зоны
		draw_line(Vector2(start_x, 0.0), Vector2(start_x, h), Color(0.85, 0.85, 0.95, 0.95), 1.5)

# ========================================================
# ФОН СТРАСТИ НААМЫ (СПЕЦЭФФЕКТЫ БИТВЫ: ПУЛЬСАЦИЯ И СЕРДЕЧКИ)
# ========================================================
class NaamaPassionBackground extends Control:
	var _time: float = 0.0
	var _parent_battle: Control = null
	var _hearts: Array[Dictionary] = []
	var _rng := RandomNumberGenerator.new()
	var _is_p2: bool = false

	func _init(parent_battle: Control = null) -> void:
		name = "NaamaPassionBackground"
		_parent_battle = parent_battle
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		z_index = 0
		_init_hearts()

	func set_phase_2() -> void:
		_is_p2 = true

	func _init_hearts() -> void:
		_hearts.clear()
		for i in range(45):
			_hearts.append({
				"pos": Vector2(_rng.randf_range(0.0, 1920.0), _rng.randf_range(0.0, 1080.0)),
				"vel": Vector2(_rng.randf_range(-18.0, 18.0), _rng.randf_range(-30.0, -65.0)),
				"size": _rng.randf_range(7.0, 20.0),
				"phase": _rng.randf_range(0.0, TAU),
				"pulse_spd": _rng.randf_range(1.6, 3.5),
				"color": Color(_rng.randf_range(0.92, 1.0), _rng.randf_range(0.25, 0.55), _rng.randf_range(0.55, 0.85))
			})

	func _process(delta: float) -> void:
		_time += delta
		var w: float = size.x if size.x > 0.0 else 1920.0
		var h: float = size.y if size.y > 0.0 else 1080.0

		for ht in _hearts:
			ht.pos += ht.vel * delta
			if ht.pos.y < -30.0:
				ht.pos.y = h + 20.0
				ht.pos.x = _rng.randf_range(0.0, w)
			if ht.pos.x < -20.0: ht.pos.x = w + 20.0
			elif ht.pos.x > w + 20.0: ht.pos.x = -20.0

		queue_redraw()

	func _draw() -> void:
		var w: float = size.x if size.x > 0.0 else 1920.0
		var h: float = size.y if size.y > 0.0 else 1080.0

		# Медленная бархатная пульсация страсти (винно-пурпурная вуаль)
		var breath: float = 0.35 + 0.12 * sin(_time * (1.8 if _is_p2 else 1.1))
		var bg_vignette := Color(0.12, 0.015, 0.09, breath)
		draw_rect(Rect2(0, 0, w, h), bg_vignette)

		# Мягкое свечение сверху и снизу
		var edge_breath: float = 0.16 + 0.07 * sin(_time * 1.5 + 1.0)
		draw_rect(Rect2(0, 0, w, 40), Color(0.95, 0.20, 0.60, edge_breath))
		draw_rect(Rect2(0, h - 40, w, 40), Color(0.95, 0.20, 0.60, edge_breath))

		# Отрисовка плавно парящих сердец
		for ht in _hearts:
			var sz: float = ht.size * (0.85 + 0.25 * sin(_time * ht.pulse_spd + ht.phase))
			var col: Color = ht.color
			col.a = 0.40 + 0.35 * sin(_time * ht.pulse_spd + ht.phase)
			_draw_heart_shape(ht.pos, sz, col)

	func _draw_heart_shape(pos: Vector2, sz: float, col: Color) -> void:
		var r: float = sz * 0.5
		var left_center := pos + Vector2(-r * 0.6, -r * 0.3)
		var right_center := pos + Vector2(r * 0.6, -r * 0.3)
		draw_circle(left_center, r * 0.65, col)
		draw_circle(right_center, r * 0.65, col)
		var pts: PackedVector2Array = [
			pos + Vector2(-r * 1.15, -r * 0.1),
			pos + Vector2(r * 1.15, -r * 0.1),
			pos + Vector2(0.0, r * 1.3)
		]
		draw_colored_polygon(pts, col)

# ========================================================
# ОВЕРЛЕЙ ОЧАРОВАНИЯ: РОЗОВОЕ СЕРДЕЧКО-ПУЗЫРЬ ВОКРУГ КАРТОЧКИ
# ========================================================
class CharmedHeartBubbleOverlay extends Control:
	var _time: float = 0.0
	var _bubble_hearts: Array[Dictionary] = []
	var _rng := RandomNumberGenerator.new()

	func _init() -> void:
		name = "CharmedHeartBubbleOverlay"
		set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		z_index = 8
		for i in range(5):
			_bubble_hearts.append({
				"pos": Vector2(_rng.randf_range(15.0, 165.0), _rng.randf_range(20.0, 220.0)),
				"speed": _rng.randf_range(16.0, 36.0),
				"size": _rng.randf_range(8.0, 14.0),
				"phase": _rng.randf_range(0.0, TAU),
				"alpha": _rng.randf_range(0.45, 0.85)
			})

	func _process(delta: float) -> void:
		if not visible:
			return
		_time += delta
		var h := size.y if size.y > 0.0 else 240.0
		var w := size.x if size.x > 0.0 else 180.0
		for bh in _bubble_hearts:
			bh.pos.y -= bh.speed * delta
			if bh.pos.y < -15.0:
				bh.pos.y = h + 10.0
				bh.pos.x = _rng.randf_range(10.0, w - 10.0)
		queue_redraw()

	func _draw() -> void:
		var w: float = size.x if size.x > 0.0 else 180.0
		var h: float = size.y if size.y > 0.0 else 240.0
		var rect := Rect2(0, 0, w, h)

		# 1. Мягкая розовая вуаль карточки (полупрозрачная, вместо синего льда)
		var pulse: float = 0.5 + 0.5 * sin(_time * 3.4)
		var bg_col := Color(1.0, 0.42, 0.72, 0.20 + 0.07 * pulse)
		draw_rect(rect, bg_col)

		# 2. Неоновая розовая граница-пузырь вокруг карточки
		var border_col := Color(1.0, 0.45, 0.82, 0.70 + 0.25 * pulse)
		var r_rect := Rect2(2, 2, w - 4, h - 4)
		draw_rect(r_rect, border_col, false, 2.5)

		# 3. Пульсирующее сердечко в пузыре (ритм биения сердца)
		var center := Vector2(w * 0.5, h * 0.45)
		var heart_sz: float = (w * 0.34) * (0.92 + 0.12 * sin(_time * 4.2))
		var heart_col := Color(1.0, 0.35, 0.68, 0.28 + 0.12 * pulse)
		_draw_heart_shape(center, heart_sz, heart_col)

		# 4. Всплывающие маленькие розовые сердечки
		for bh in _bubble_hearts:
			var sz: float = bh.size * (0.85 + 0.25 * sin(_time * 2.5 + bh.phase))
			var col := Color(1.0, 0.58, 0.85, bh.alpha * (0.6 + 0.4 * sin(_time * 2.0 + bh.phase)))
			_draw_heart_shape(bh.pos, sz, col)

	func _draw_heart_shape(pos: Vector2, sz: float, col: Color) -> void:
		var r: float = sz * 0.5
		var left_center := pos + Vector2(-r * 0.6, -r * 0.3)
		var right_center := pos + Vector2(r * 0.6, -r * 0.3)
		draw_circle(left_center, r * 0.65, col)
		draw_circle(right_center, r * 0.65, col)
		var pts: PackedVector2Array = [
			pos + Vector2(-r * 1.15, -r * 0.1),
			pos + Vector2(r * 1.15, -r * 0.1),
			pos + Vector2(0.0, r * 1.3)
		]
		draw_colored_polygon(pts, col)

# ========================================================
# МЕТКА «ТЫСЯЧЕГРАННАЯ ПРИЗМА»: РАДУЖНЫЙ КРИСТАЛЛ НАД ЦЕЛЬЮ
# ========================================================
class KaoriPrismMarkOverlay extends Control:
	var panel: PanelContainer
	var unit: CombatUnit
	var battle_manager: BattleManager
	var battle_scene: Node = null
	var _time: float = 0.0
	var _current_alpha: float = 0.0
	var _test_hover: bool = false
	var _has_test_hover: bool = false
	var _test_focus: bool = false
	var _has_test_focus: bool = false

	func _init(p_panel: PanelContainer, p_unit: CombatUnit, p_bm: BattleManager, p_battle_scene: Node = null) -> void:
		name = "KaoriPrismMarkOverlay"
		panel = p_panel
		unit = p_unit
		battle_manager = p_bm
		battle_scene = p_battle_scene
		top_level = true
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		z_index = 20
		custom_minimum_size = Vector2(40.0, 44.0)
		size = Vector2(40.0, 44.0)
		visible = false

	func is_mark_active() -> bool:
		if unit == null or not unit.is_alive() or battle_manager == null:
			return false
		var is_prism: bool = bool(unit.get_meta("kaori_prism", false))
		var cur_u := battle_manager.current_unit
		var is_kaori_or_kiki: bool = (cur_u != null and cur_u.is_alive() and (
			cur_u.id in ["kaori_sky_guardian", "kiki_memosprite", "kiki"]
			or bool(cur_u.get_meta("is_kiki", false))
			or (cur_u is Memosprite and (cur_u as Memosprite).definition != null and (cur_u as Memosprite).definition.id == "kiki")
		))
		return is_prism and is_kaori_or_kiki

	func get_current_alpha() -> float:
		return _current_alpha

	func set_hover_for_test(val: bool) -> void:
		_has_test_hover = true
		_test_hover = val

	func set_focus_for_test(val: bool) -> void:
		_has_test_focus = true
		_test_focus = val

	func _process(delta: float) -> void:
		if panel == null or not is_instance_valid(panel) or unit == null or not unit.is_alive() or battle_manager == null:
			visible = false
			return

		if not is_mark_active():
			visible = false
			_current_alpha = 0.0
			return

		visible = true
		_time += delta

		# Загорается при выборе скила и переключении целей на A/D (когда текущая цель - этот враг)
		var is_focused := false
		if _has_test_focus:
			is_focused = _test_focus
		elif _has_test_hover:
			is_focused = _test_hover
		elif battle_scene != null and "_selecting_target" in battle_scene and "_selected_target_unit" in battle_scene:
			if bool(battle_scene._selecting_target) and battle_scene._selected_target_unit == unit:
				is_focused = true

		var target_alpha: float = 0.95 if is_focused else 0.28
		_current_alpha = lerpf(_current_alpha, target_alpha, delta * 8.0)

		var bob: float = sin(_time * 2.8) * 3.5
		var p_rect := panel.get_global_rect()
		global_position = Vector2(p_rect.position.x + p_rect.size.x * 0.5 - 20.0, p_rect.position.y - 42.0 + bob)
		queue_redraw()

	func _draw() -> void:
		if _current_alpha <= 0.01:
			return

		var center := Vector2(20.0, 20.0)

		# 1. Мягкое радужное свечение-аура вокруг кристалла
		var halo_color := Color.from_hsv(fmod(_time * 0.15, 1.0), 0.45, 1.0, _current_alpha * 0.25)
		draw_circle(center, 20.0, halo_color)
		if _current_alpha > 0.5:
			var inner_halo := Color(1.0, 1.0, 1.0, (_current_alpha - 0.5) * 0.40)
			draw_circle(center, 12.0, inner_halo)

		# 2. Вершины граней кристалла (радужная призма)
		var p_top := Vector2(20.0, 2.0)
		var p_ul := Vector2(7.0, 14.0)
		var p_uc := Vector2(20.0, 16.0)
		var p_ur := Vector2(33.0, 14.0)
		var p_ll := Vector2(9.0, 26.0)
		var p_lc := Vector2(20.0, 29.0)
		var p_lr := Vector2(31.0, 26.0)
		var p_bot := Vector2(20.0, 40.0)

		var facets: Array = [
			{"pts": PackedVector2Array([p_top, p_ul, p_uc]), "offset": 0.00},
			{"pts": PackedVector2Array([p_top, p_uc, p_ur]), "offset": 0.18},
			{"pts": PackedVector2Array([p_ul, p_ll, p_lc, p_uc]), "offset": 0.36},
			{"pts": PackedVector2Array([p_uc, p_lc, p_lr, p_ur]), "offset": 0.54},
			{"pts": PackedVector2Array([p_ll, p_bot, p_lc]), "offset": 0.72},
			{"pts": PackedVector2Array([p_lc, p_bot, p_lr]), "offset": 0.90}
		]

		for f in facets:
			var hue: float = fmod(_time * 0.25 + float(f.offset), 1.0)
			var col := Color.from_hsv(hue, 0.60, 0.98, _current_alpha * 0.85)
			draw_colored_polygon(f.pts, col)

		# 3. Чёткие рёбра призмы для эффекта кристаллического блеска
		var edge_col := Color(1.0, 1.0, 1.0, _current_alpha * 0.90)
		var outer_loop: PackedVector2Array = [p_top, p_ul, p_ll, p_bot, p_lr, p_ur, p_top]
		for i in range(outer_loop.size() - 1):
			draw_line(outer_loop[i], outer_loop[i + 1], edge_col, 1.3)

		draw_line(p_top, p_uc, edge_col, 1.2)
		draw_line(p_ul, p_uc, edge_col, 1.2)
		draw_line(p_ur, p_uc, edge_col, 1.2)
		draw_line(p_uc, p_lc, edge_col, 1.2)
		draw_line(p_ll, p_lc, edge_col, 1.2)
		draw_line(p_lr, p_lc, edge_col, 1.2)
		draw_line(p_lc, p_bot, edge_col, 1.2)

		# 4. Центровой переливающийся лучистый блик
		var sp_len: float = 3.5 + 1.5 * sin(_time * 4.0)
		var gleam_col := Color(1.0, 1.0, 1.0, _current_alpha)
		draw_line(Vector2(20.0 - sp_len, 16.0), Vector2(20.0 + sp_len, 16.0), gleam_col, 1.4)
		draw_line(Vector2(20.0, 16.0 - sp_len), Vector2(20.0, 16.0 + sp_len), gleam_col, 1.4)
		draw_circle(Vector2(20.0, 16.0), 1.6, gleam_col)

		# 5. При наведении: орбитальные искорки-звёздочки
		if _current_alpha > 0.60:
			var sp_a: float = _time * 3.2
			var s1 := Vector2(20.0 + cos(sp_a) * 16.0, 20.0 + sin(sp_a) * 10.0)
			var s2 := Vector2(20.0 + cos(sp_a + PI) * 16.0, 20.0 + sin(sp_a + PI) * 10.0)
			var star_col := Color(1.0, 0.95, 0.70, _current_alpha * 0.85)
			draw_circle(s1, 1.8, star_col)
			draw_circle(s2, 1.8, star_col)

class FloatingBuffText extends Control:
	var label: Label
	var drift_distance: float = 55.0
	var drift_duration: float = 0.95

	func _init(text: String, text_color: Color, font_size: int = 14) -> void:
		custom_minimum_size = Vector2(250, 40)
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		
		label = Label.new()
		label.text = text
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		label.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		label.add_theme_color_override("font_color", text_color)
		label.add_theme_font_size_override("font_size", font_size)
		label.add_theme_color_override("font_outline_color", Color(0.02, 0.12, 0.18, 0.95))
		label.add_theme_constant_override("outline_size", 3)
		label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(label)

	func _ready() -> void:
		pivot_offset = custom_minimum_size * 0.5
		scale = Vector2(0.5, 0.5)
		modulate.a = 0.0
		
		var tw := create_tween().set_parallel(true)
		tw.tween_property(self, "scale", Vector2(1.1, 1.1), 0.12).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		tw.tween_property(self, "modulate:a", 1.0, 0.10)
		tw.tween_property(self, "global_position:y", global_position.y - drift_distance, drift_duration)\
			.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
			
		var tw_seq := create_tween()
		tw_seq.tween_interval(0.12)
		tw_seq.tween_property(self, "scale", Vector2(1.0, 1.0), 0.08)
		tw_seq.tween_interval(drift_duration - 0.40)
		tw_seq.tween_property(self, "modulate:a", 0.0, 0.28)
		tw_seq.tween_callback(queue_free)

class NavigationalSignalLighthouseVFXCanvas extends Control:
	var p_staff: Vector2
	var blackout_rect: ColorRect = null
	var parent_battle: Control = null
	
	var beacon_progress: float = 0.0
	var sweep_progress: float = 0.0
	var fade_alpha: float = 1.0
	var time: float = 0.0
	var has_spawned_buffs: bool = false

	func _init(staff_pos: Vector2, blackout: ColorRect, battle_ctrl: Control) -> void:
		p_staff = staff_pos
		blackout_rect = blackout
		parent_battle = battle_ctrl
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		z_index = 245

	func start_sequence() -> void:
		var tw := create_tween()
		
		# 1. Посох Катарины зажигается: маяк вспыхивает (0.0с -> 0.35с)
		tw.tween_property(self, "beacon_progress", 1.0, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		
		# 2. Луч маяка проходит по полю боя (0.35с -> 1.25с, длительность 0.90с)
		tw.tween_property(self, "sweep_progress", 1.0, 0.90).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		
		# В момент прохода луча через центр поля (~0.80с от старта) спавнятся индикаторы баффа над союзниками
		var tw_buffs := create_tween()
		tw_buffs.tween_interval(0.80)
		tw_buffs.tween_callback(func():
			if not has_spawned_buffs and is_instance_valid(parent_battle):
				has_spawned_buffs = true
				if parent_battle.has_method("_spawn_navigational_signal_buff_indicators"):
					parent_battle._spawn_navigational_signal_buff_indicators()
		)
		
		# 3. Удержание света маяка (0.15с)
		tw.tween_interval(0.15)
		
		# 4. Плавное затухание луча и затемнения экрана (1.40с -> 2.00с, длительность 0.60с)
		tw.tween_property(self, "fade_alpha", 0.0, 0.55).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
		
		if is_instance_valid(blackout_rect):
			var tw_b := create_tween()
			tw_b.tween_interval(1.40)
			tw_b.tween_property(blackout_rect, "color:a", 0.0, 0.55)
			tw_b.tween_callback(blackout_rect.queue_free)
			
		tw.tween_callback(queue_free)

	func _process(delta: float) -> void:
		time += delta
		queue_redraw()

	func _draw() -> void:
		if fade_alpha <= 0.001:
			return
			
		# Вспышка и ореол посоха-маяка
		if beacon_progress > 0.01:
			var pulse := 1.0 + sin(time * 12.0) * 0.08
			var core_r := 28.0 * beacon_progress * pulse
			var mid_r := 70.0 * beacon_progress * pulse
			var outer_r := 140.0 * beacon_progress * pulse
			
			draw_circle(p_staff, outer_r, Color(0.20, 0.75, 0.95, 0.18 * fade_alpha))
			draw_circle(p_staff, mid_r, Color(0.45, 0.90, 1.0, 0.40 * fade_alpha))
			draw_circle(p_staff, core_r, Color(0.95, 1.0, 1.0, 0.90 * fade_alpha))
			
			# Крестообразные лучи звезды маяка
			var star_len := 90.0 * beacon_progress * pulse
			var star_col := Color(0.85, 1.0, 0.95, 0.75 * fade_alpha)
			draw_line(p_staff - Vector2(star_len, 0), p_staff + Vector2(star_len, 0), star_col, 2.5)
			draw_line(p_staff - Vector2(0, star_len), p_staff + Vector2(0, star_len), star_col, 2.5)
			
		# Вращающиеся лучи маяка (два противоположных луча, как у реального маяка)
		if sweep_progress > 0.001 and sweep_progress < 1.0:
			var start_ang: float = -0.95
			var end_ang: float = 0.95
			var cur_ang: float = lerpf(start_ang, end_ang, sweep_progress)
			var beam_len: float = 1600.0
			var half_w: float = 0.22
			
			var angles: Array[float] = [cur_ang, cur_ang + PI]
			for ang in angles:
				var dir_center := Vector2(cos(ang), sin(ang))
				var p1 := p_staff + Vector2(cos(ang - half_w * 1.6), sin(ang - half_w * 1.6)) * beam_len
				var p2 := p_staff + Vector2(cos(ang + half_w * 1.6), sin(ang + half_w * 1.6)) * beam_len
				
				# Широкий мягкий конус света
				var wide_poly := PackedVector2Array([p_staff, p1, p2])
				draw_colored_polygon(wide_poly, Color(0.25, 0.85, 1.0, 0.22 * fade_alpha))
				
				# Яркий центральный конус
				var c1 := p_staff + Vector2(cos(ang - half_w * 0.7), sin(ang - half_w * 0.7)) * beam_len
				var c2 := p_staff + Vector2(cos(ang + half_w * 0.7), sin(ang + half_w * 0.7)) * beam_len
				var core_poly := PackedVector2Array([p_staff, c1, c2])
				draw_colored_polygon(core_poly, Color(0.70, 0.96, 1.0, 0.45 * fade_alpha))
				
				# Фокусный осевой луч
				var core_tip := p_staff + dir_center * beam_len
				draw_line(p_staff, core_tip, Color(1.0, 1.0, 1.0, 0.85 * fade_alpha), 3.5)
			
			var vp_w := get_viewport_rect().size.x
			var flare_y := p_staff.y + sin(cur_ang) * 200.0
			var flare_alpha := sin(sweep_progress * PI) * 0.40 * fade_alpha
			draw_line(Vector2(0, flare_y), Vector2(vp_w, flare_y), Color(0.65, 0.95, 1.0, flare_alpha), 2.0)

# ========================================================
# БЕСШОВНАЯ ЛЕОПАРДОВАЯ КОМНАТА НА ПОЛЕ БОЯ
# ========================================================
const EVELYNN_QUOTES: Array[String] = [
	"Люби меня!",
	"Ах~",
	"Сильнее~ Глубже~!",
	"Ещё... не останавливайся~",
	"Твоя душа так сладка~",
	"Больше страсти~!",
	"Растворись во мне~",
	"Прекрасно... просто экстаз~",
	"Ты принадлежишь мне~",
	"М-м-м... восхитительно~",
	"Отдай мне всё своё тепло~",
	"Слаще боли только наслаждение~"
]

static func _format_large_number(n: int) -> String:
	var s := str(abs(n))
	var res := ""
	var cnt := 0
	for i in range(s.length() - 1, -1, -1):
		res = s[i] + res
		cnt += 1
		if cnt % 3 == 0 and i > 0:
			res = "," + res
	return ("-" if n < 0 else "") + res

func start_leopard_room(enemy: CombatUnit, target_ally: CombatUnit = null) -> void:
	if not is_inside_tree():
		var chosen := target_ally
		if chosen == null and battle_manager != null:
			chosen = ChronomasterBoss.pick_target(battle_manager.allies, false, false, true)
		ChronomasterBoss.execute_leopard_room_simulation(enemy, chosen, battle_manager)
		return

	if battle_manager != null:
		battle_manager.set_meta("leopard_room_active", true)

	if target_ally == null:
		_prompt_leopard_room_target_selection(enemy)
	else:
		_enter_leopard_room_date(enemy, target_ally)

func _prompt_leopard_room_target_selection(enemy: CombatUnit) -> void:
	var candidates: Array[CombatUnit] = []
	if battle_manager != null:
		for a in battle_manager.allies:
			if a is CombatUnit and a.is_alive():
				candidates.append(a)
		if "memosprites" in battle_manager and battle_manager.memosprites != null:
			for m in battle_manager.memosprites:
				if m is Memosprite and m.is_alive():
					candidates.append(m)

	if candidates.is_empty():
		_finish_leopard_room()
		return
	if candidates.size() == 1:
		_enter_leopard_room_date(enemy, candidates[0])
		return

	_clean_leopard_pick_ui()

	_leopard_pick_banner = PanelContainer.new()
	_leopard_pick_banner.name = "LeopardPickBanner"
	_leopard_pick_banner.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	_leopard_pick_banner.position.y = 75
	_leopard_pick_banner.custom_minimum_size = Vector2(0, 52)
	var b_sb := StyleBoxFlat.new()
	b_sb.bg_color = Color(0.18, 0.02, 0.14, 0.95)
	b_sb.border_color = Color(1.0, 0.45, 0.78, 1.0)
	b_sb.set_border_width_all(2)
	b_sb.set_corner_radius_all(10)
	_leopard_pick_banner.add_theme_stylebox_override("panel", b_sb)

	var lbl := Label.new()
	lbl.text = "🐆💋 НААМА ПРИГЛАШАЕТ В ЛЕОПАРДОВУЮ КОМНАТУ! Выберите союзника или Духа Памяти... 💋🐆"
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	lbl.add_theme_font_size_override("font_size", 16)
	lbl.add_theme_color_override("font_color", Color(1.0, 0.75, 0.92))
	_leopard_pick_banner.add_child(lbl)
	add_child(_leopard_pick_banner)

	for c in candidates:
		if _unit_panels.has(c):
			var panel: PanelContainer = _unit_panels[c]
			var pick_btn := Button.new()
			pick_btn.name = "LeopardPickBtn"
			pick_btn.text = "💋 НА СВИДАНИЕ"
			pick_btn.custom_minimum_size = Vector2(130, 36)
			var psb := StyleBoxFlat.new()
			psb.bg_color = Color(0.90, 0.15, 0.50, 0.95)
			psb.border_color = Color(1.0, 0.8, 0.95, 1.0)
			psb.set_border_width_all(2)
			psb.set_corner_radius_all(8)
			pick_btn.add_theme_stylebox_override("normal", psb)
			pick_btn.add_theme_font_size_override("font_size", 13)
			var target_unit := c
			pick_btn.set_meta("leopard_candidate", target_unit)
			pick_btn.pressed.connect(func():
				_clean_leopard_pick_ui()
				_enter_leopard_room_date(enemy, target_unit)
			)
			panel.add_child(pick_btn)
			_leopard_pick_buttons.append(pick_btn)

func _clean_leopard_pick_ui() -> void:
	if is_instance_valid(_leopard_pick_banner):
		_leopard_pick_banner.queue_free()
		_leopard_pick_banner = null
	for b in _leopard_pick_buttons:
		if is_instance_valid(b):
			b.queue_free()
	_leopard_pick_buttons.clear()

func _enter_leopard_room_date(enemy: CombatUnit, target: CombatUnit) -> void:
	_clean_leopard_pick_ui()
	_leopard_room_enemy = enemy
	_leopard_room_target = target
	_leopard_kisses_done = 0

	# 1. Плавное растворение карточек остальных союзников и врагов
	_leopard_faded_panels.clear()
	for u in _unit_panels:
		var p: PanelContainer = _unit_panels[u]
		if is_instance_valid(p):
			if u != target and u != enemy:
				p.mouse_filter = Control.MOUSE_FILTER_IGNORE
				var tw := create_tween()
				tw.tween_property(p, "modulate:a", 0.0, 0.6).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
				_leopard_faded_panels.append(p)
			else:
				p.modulate.a = 1.0

	if is_instance_valid(action_panel):
		action_panel.hide()

	# 2. Создание компактного аккуратного HUD Леопардовой комнаты внизу экрана
	if is_instance_valid(_leopard_hud):
		_leopard_hud.queue_free()

	_leopard_hud = PanelContainer.new()
	_leopard_hud.name = "InBattleLeopardHUD"
	_leopard_hud.custom_minimum_size = Vector2(860, 160)
	_leopard_hud.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	_leopard_hud.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_leopard_hud.grow_vertical = Control.GROW_DIRECTION_BEGIN
	_leopard_hud.offset_left = -430
	_leopard_hud.offset_right = 430
	_leopard_hud.offset_top = -185
	_leopard_hud.offset_bottom = -20
	var hsb := StyleBoxFlat.new()
	hsb.bg_color = Color(0.12, 0.02, 0.10, 0.94)
	hsb.border_color = Color(0.95, 0.40, 0.75, 1.0)
	hsb.set_border_width_all(2)
	hsb.set_corner_radius_all(14)
	hsb.set_content_margin_all(14)
	_leopard_hud.add_theme_stylebox_override("panel", hsb)
	_leopard_hud.z_index = 150
	add_child(_leopard_hud)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 8)
	_leopard_hud.add_child(vbox)

	var title := Label.new()
	title.text = "🐆💋 ЛЕОПАРДОВАЯ КОМНАТА: СВИДАНИЕ С НААМОЙ 💋🐆"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 17)
	title.add_theme_color_override("font_color", Color(1.0, 0.60, 0.88))
	vbox.add_child(title)

	var stats_hbox := HBoxContainer.new()
	stats_hbox.alignment = BoxContainer.ALIGNMENT_CENTER
	stats_hbox.add_theme_constant_override("separation", 24)
	vbox.add_child(stats_hbox)

	_leopard_ally_hp_lbl = Label.new()
	_leopard_ally_hp_lbl.text = "💖 %s: %s / %s ХП  [-3,000 ХП]" % [
		target.display_name,
		_format_large_number(int(target.stats.hp)),
		_format_large_number(int(target.stats.max_hp))
	]
	_leopard_ally_hp_lbl.add_theme_font_size_override("font_size", 14)
	_leopard_ally_hp_lbl.add_theme_color_override("font_color", Color(1.0, 0.85, 0.90))
	stats_hbox.add_child(_leopard_ally_hp_lbl)

	_leopard_naama_hp_lbl = Label.new()
	var n_pct: float = (enemy.stats.hp / enemy.stats.max_hp) * 100.0 if enemy.stats.max_hp > 0.0 else 0.0
	var preview_spend: float = minf(3000.0, maxf(0.0, target.stats.hp - 1.0))
	var preview_dmg: float = ChronomasterBoss.calc_leopard_kiss_damage(preview_spend, enemy)
	_leopard_naama_hp_lbl.text = "👑 Наама: %.1f%% ХП  [Чистый урон: %s]" % [
		n_pct,
		_format_large_number(int(preview_dmg))
	]
	_leopard_naama_hp_lbl.add_theme_font_size_override("font_size", 14)
	_leopard_naama_hp_lbl.add_theme_color_override("font_color", Color(1.0, 0.70, 0.85))
	stats_hbox.add_child(_leopard_naama_hp_lbl)

	_leopard_status_lbl = Label.new()
	_leopard_status_lbl.text = "Поцелуев: 0 / 10 | Бонус скорости отряду: +0%"
	_leopard_status_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_leopard_status_lbl.add_theme_font_size_override("font_size", 13)
	_leopard_status_lbl.add_theme_color_override("font_color", Color(1.0, 0.85, 0.40))
	vbox.add_child(_leopard_status_lbl)

	var btn_hbox := HBoxContainer.new()
	btn_hbox.alignment = BoxContainer.ALIGNMENT_CENTER
	vbox.add_child(btn_hbox)

	_btn_leopard_kiss = Button.new()
	_btn_leopard_kiss.text = "💋 ПОЦЕЛУЙ (Осталось: 10) [-3,000 ХП | Урон: %s]" % _format_large_number(int(preview_dmg))
	_btn_leopard_kiss.custom_minimum_size = Vector2(460, 48)
	var ksb := StyleBoxFlat.new()
	ksb.bg_color = Color(0.85, 0.15, 0.50, 1.0)
	ksb.border_color = Color(1.0, 0.8, 0.95, 1.0)
	ksb.set_border_width_all(2)
	ksb.set_corner_radius_all(10)
	_btn_leopard_kiss.add_theme_stylebox_override("normal", ksb)
	_btn_leopard_kiss.add_theme_font_size_override("font_size", 15)
	_btn_leopard_kiss.pressed.connect(_on_leopard_kiss_pressed)
	btn_hbox.add_child(_btn_leopard_kiss)

func _on_leopard_kiss_pressed() -> void:
	if _leopard_room_target == null or _leopard_room_enemy == null:
		_finish_leopard_room()
		return
	if _leopard_kisses_done >= 10 or _leopard_room_target.stats.hp <= 1.0 or _leopard_room_enemy.stats.hp <= 0.0:
		_finish_leopard_room()
		return

	_leopard_kisses_done += 1

	# Списание ХП союзника (число ХП, не ниже 1)
	var spend: float = minf(3000.0, _leopard_room_target.stats.hp - 1.0)
	_leopard_room_target.stats.hp = maxf(1.0, _leopard_room_target.stats.hp - spend)
	_leopard_room_target.hp_changed.emit(_leopard_room_target)
	_refresh_unit_panel(_leopard_room_target)

	# Нанесение чистого урона Нааме (400% от реально потраченного ХП, не более 4% макс. ХП босса)
	var dmg: float = ChronomasterBoss.calc_leopard_kiss_damage(spend, _leopard_room_enemy)
	_leopard_room_enemy.apply_damage(dmg)
	_refresh_unit_panel(_leopard_room_enemy)

	# Обновление UI: у союзника число ХП, у Наамы проценты
	if is_instance_valid(_leopard_ally_hp_lbl):
		_leopard_ally_hp_lbl.text = "💖 %s: %s / %s ХП  [-3,000 ХП]" % [
			_leopard_room_target.display_name,
			_format_large_number(int(_leopard_room_target.stats.hp)),
			_format_large_number(int(_leopard_room_target.stats.max_hp))
		]
	if is_instance_valid(_leopard_naama_hp_lbl):
		var n_pct: float = (_leopard_room_enemy.stats.hp / _leopard_room_enemy.stats.max_hp) * 100.0 if _leopard_room_enemy.stats.max_hp > 0.0 else 0.0
		_leopard_naama_hp_lbl.text = "👑 Наама: %.1f%% ХП  [Чистый урон: %s]" % [
			n_pct,
			_format_large_number(int(dmg))
		]

	var spd_pct: int = _leopard_kisses_done * 8
	if is_instance_valid(_leopard_status_lbl):
		_leopard_status_lbl.text = "Поцелуев: %d / 10 | Бонус скорости отряду: +%d%%" % [_leopard_kisses_done, spd_pct]

	var remaining: int = 10 - _leopard_kisses_done
	var next_spend: float = minf(3000.0, maxf(0.0, _leopard_room_target.stats.hp - 1.0))
	var next_dmg: float = ChronomasterBoss.calc_leopard_kiss_damage(next_spend, _leopard_room_enemy)
	if is_instance_valid(_btn_leopard_kiss):
		_btn_leopard_kiss.text = "💋 ПОЦЕЛУЙ (Осталось: %d) [-%s ХП | Урон: %s]" % [
			remaining,
			_format_large_number(int(next_spend)),
			_format_large_number(int(next_dmg))
		]

	# Специфические красные реплики Эвелинн вокруг карточки Наамы вместо стандартных цифр урона
	var quote: String = EVELYNN_QUOTES[randi() % EVELYNN_QUOTES.size()]
	_spawn_leopard_kiss_quote(_leopard_room_enemy, quote)

	# Мягкий импульс страсти на экране
	_on_screen_impact_requested(Color(1.0, 0.3, 0.7, 0.35), 6.0, 0.22)

	if battle_manager != null:
		battle_manager.log_message("  💋 Поцелуй %d/10: %s отдаёт %d ХП и распаляет Нааму на %d чистого урона! [«%s»]" % [
			_leopard_kisses_done, _leopard_room_target.display_name, int(spend), int(dmg), quote
		])

	if _leopard_room_target.stats.hp <= 1.0 or _leopard_kisses_done >= 10 or _leopard_room_enemy.stats.hp <= 0.0:
		if is_instance_valid(_btn_leopard_kiss):
			_btn_leopard_kiss.disabled = true
		var timer := get_tree().create_timer(0.7)
		timer.timeout.connect(_finish_leopard_room)

func _spawn_leopard_kiss_quote(enemy: CombatUnit, quote: String) -> void:
	var panel: PanelContainer = _unit_panels.get(enemy, null)
	var center_pos := Vector2(960, 540)
	if panel != null and is_instance_valid(panel):
		var r := panel.get_global_rect()
		center_pos = r.position + r.size * 0.5

	var random_offset := Vector2(randf_range(-55.0, 55.0), randf_range(-35.0, 35.0))
	var fct := FloatingText.new(quote, Color(1.0, 0.15, 0.30), 28, "", false, Color(1.0, 0.65, 0.85))
	fct.z_index = 120
	fct.global_position = center_pos + random_offset - fct.custom_minimum_size * 0.5
	add_child(fct)

func _finish_leopard_room() -> void:
	if _leopard_kisses_done > 0 and battle_manager != null:
		var spd_bonus: float = float(_leopard_kisses_done) * 0.08
		for a in battle_manager.allies:
			if a is CombatUnit and a.is_alive():
				a.add_speed_modifier(spd_bonus, 0.0)
				a.set_meta("leopard_speed_turns", 3)
				a.set_meta("leopard_speed_bonus", spd_bonus)
		battle_manager.log_message("⚡🐆 Леопардовая комната закрыта: совершено %d поцелуев! Скорость всех союзников повышена на +%d%% на 3 хода!" % [
			_leopard_kisses_done, int(spd_bonus * 100.0)
		])
		battle_manager.action_order_changed.emit()
	else:
		if battle_manager != null:
			battle_manager.log_message("💔 Свидание в Леопардовой комнате завершено досрочно: отряд покидает свидание без потерь ХП.")

	# Восстановление растворенных карточек остальных союзников и врагов
	for p in _leopard_faded_panels:
		if is_instance_valid(p):
			p.mouse_filter = Control.MOUSE_FILTER_PASS
			var tw := create_tween()
			tw.tween_property(p, "modulate:a", 1.0, 0.5).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	_leopard_faded_panels.clear()

	# Удаление HUD
	if is_instance_valid(_leopard_hud):
		var tw := create_tween()
		tw.tween_property(_leopard_hud, "modulate:a", 0.0, 0.3)
		tw.tween_callback(_leopard_hud.queue_free)
		_leopard_hud = null

	_clean_leopard_pick_ui()

	if battle_manager != null:
		battle_manager.remove_meta("leopard_room_active")
		battle_manager._check_battle_end()

# Эффект удара: сотрясение экрана и бело-фиолетовая вспышка
func _on_screen_impact_requested(flash_color: Color, intensity: float, duration: float = 0.32) -> void:
	# 1. Вспышка на весь экран
	var flash := ColorRect.new()
	flash.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	flash.color = flash_color
	flash.mouse_filter = Control.MOUSE_FILTER_IGNORE
	flash.z_index = 252
	add_child(flash)
	
	var flash_tween := create_tween()
	if duration > 0.5:
		flash_tween.tween_interval(0.12)
		flash_tween.tween_property(flash, "modulate:a", 0.0, duration - 0.12).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	else:
		flash_tween.tween_property(flash, "modulate:a", 0.0, duration).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	flash_tween.tween_callback(flash.queue_free)
	
	# 2. Мягкое подрагивание экрана
	var orig_pos := Vector2.ZERO
	var shake_tween := create_tween()
	var shake_steps := 6
	for i in shake_steps:
		var decay: float = 1.0 - (float(i) / float(shake_steps))
		var offset := Vector2(
			randf_range(-intensity, intensity) * decay,
			randf_range(-intensity, intensity) * decay
		)
		shake_tween.tween_property(self, "position", orig_pos + offset, 0.035)
	shake_tween.tween_property(self, "position", orig_pos, 0.04)

# Плавное голубое свечение по краям экрана на 1 секунду при принудительном ходе от Сангинии
func _play_sanguinia_forced_skill_vignette() -> void:
	var vig := Control.new()
	vig.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	vig.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vig.z_index = 251
	
	var panel := Panel.new()
	panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0, 0, 0, 0)
	sb.border_color = Color(0.25, 0.75, 1.0, 0.75) # мягкий голубой свет
	sb.set_border_width_all(70)
	sb.border_blend = true # плавный градиент от краев внутрь
	sb.set_corner_radius_all(30)
	panel.add_theme_stylebox_override("panel", sb)
	vig.add_child(panel)
	
	vig.modulate.a = 0.0
	add_child(vig)
	
	var tw := create_tween()
	tw.tween_property(vig, "modulate:a", 1.0, 0.35).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	tw.tween_property(vig, "modulate:a", 0.0, 0.65).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	tw.tween_callback(vig.queue_free)

func _on_lenskaya_am_supernova_vfx(attacker: CombatUnit, target: CombatUnit) -> void:
	var p_start := Vector2(240, 480)
	var p_end := Vector2(860, 480)
	
	if _unit_panels.has(attacker) and is_instance_valid(_unit_panels[attacker]):
		var ap: PanelContainer = _unit_panels[attacker]
		p_start = ap.get_global_position() + ap.size * 0.5
	if _unit_panels.has(target) and is_instance_valid(_unit_panels[target]):
		var tp: PanelContainer = _unit_panels[target]
		p_end = tp.get_global_position() + tp.size * 0.5
		
		# Оставляем полупрозрачный след/трещину на земле под врагом
		target.set_meta("has_supernova_crater", true)
		var old_crater = tp.get_node_or_null("SupernovaCraterDecal")
		if old_crater != null and is_instance_valid(old_crater):
			old_crater.queue_free()
		var crater := SupernovaCraterDecal.new(tp)
		tp.add_child(crater)

	# 1. Потемнение экрана с блокировкой кликов
	var blackout := ColorRect.new()
	blackout.name = "SupernovaBlackout"
	blackout.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	blackout.color = Color(0.02, 0.0, 0.06, 0.0)
	blackout.mouse_filter = Control.MOUSE_FILTER_STOP
	blackout.z_index = 250
	add_child(blackout)
	
	var tw_blackout := create_tween()
	tw_blackout.tween_property(blackout, "color:a", 0.78, 0.22).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)

	# 2. Холст луча и сферы накопления энергии
	var canvas := LenskayaSupernovaVFXCanvas.new(p_start, p_end, blackout, self)
	add_child(canvas)
	canvas.start_sequence()

func _update_card_ult_button_style(unit: CombatUnit, ult_btn: Button, can_ult: bool) -> void:
	if not is_instance_valid(ult_btn):
		return
	var is_ult_ready: bool = can_ult and battle_manager.phase == battle_manager.Phase.RUNNING
	if not is_ult_ready:
		if ult_btn.has_node("LenskayaUltBtnPulse"):
			ult_btn.get_node("LenskayaUltBtnPulse").queue_free()
		ult_btn.remove_theme_stylebox_override("normal")
		ult_btn.remove_theme_stylebox_override("hover")
		ult_btn.remove_theme_stylebox_override("pressed")
		ult_btn.remove_theme_color_override("font_color")
		return

	if unit.id == "lenskaya_antimatter":
		if not ult_btn.has_node("LenskayaUltBtnPulse"):
			ult_btn.add_child(LenskayaUltBtnPulse.new(ult_btn))
	else:
		if ult_btn.has_node("LenskayaUltBtnPulse"):
			ult_btn.get_node("LenskayaUltBtnPulse").queue_free()
		var sb := StyleBoxFlat.new()
		sb.bg_color = Color(0.18, 0.14, 0.04, 0.95)
		sb.set_corner_radius_all(4)
		sb.set_border_width_all(2)
		sb.border_color = Color(1.0, 0.85, 0.30, 0.95)
		sb.shadow_color = Color(1.0, 0.80, 0.20, 0.35)
		sb.shadow_size = 3
		ult_btn.add_theme_stylebox_override("normal", sb)
		ult_btn.add_theme_stylebox_override("hover", sb)
		ult_btn.add_theme_stylebox_override("pressed", sb)
		ult_btn.add_theme_color_override("font_color", Color(1.0, 0.95, 0.75))

func _on_lenskaya_am_keeper_q_vfx(attacker: CombatUnit, targets: Array) -> void:
	var start_pos := Vector2(240, 480)
	var orbs_node: LenskayaKeeperOrbs = null
	if _unit_panels.has(attacker) and is_instance_valid(_unit_panels[attacker]):
		var ap: PanelContainer = _unit_panels[attacker]
		start_pos = ap.get_global_position() + ap.size * 0.5
		orbs_node = ap.get_node_or_null("LenskayaKeeperOrbs") as LenskayaKeeperOrbs
		
	var target_positions: Array[Vector2] = []
	for t in targets:
		if t is CombatUnit and _unit_panels.has(t) and is_instance_valid(_unit_panels[t]):
			var tp: PanelContainer = _unit_panels[t]
			target_positions.append(tp.get_global_position() + tp.size * 0.5)
			
	if not target_positions.is_empty():
		var canvas := LenskayaKeeperProjectilesCanvas.new(start_pos, target_positions, orbs_node)
		add_child(canvas)

func _on_lenskaya_am_warrior_q_vfx(attacker: CombatUnit, target: CombatUnit, is_from_inverted: bool) -> void:
	var target_positions: Array[Vector2] = []
	if is_from_inverted:
		if target != null and _unit_panels.has(target) and is_instance_valid(_unit_panels[target]):
			var tp: PanelContainer = _unit_panels[target]
			target_positions.append(tp.get_global_position() + tp.size * 0.5)
		var canvas := LenskayaWarriorSlashVFXCanvas.new(self, target_positions, true)
		add_child(canvas)
	else:
		var enemies: Array[CombatUnit] = battle_manager.get_living_enemies()
		var idx := enemies.find(target)
		var affected: Array[CombatUnit] = []
		if idx != -1:
			affected.append(target)
			if idx > 0:
				affected.append(enemies[idx - 1])
			if idx < enemies.size() - 1:
				affected.append(enemies[idx + 1])
		elif target != null:
			affected.append(target)
			
		for e in affected:
			if _unit_panels.has(e) and is_instance_valid(_unit_panels[e]):
				var ep: PanelContainer = _unit_panels[e]
				target_positions.append(ep.get_global_position() + ep.size * 0.5)
				
		var canvas := LenskayaWarriorSlashVFXCanvas.new(self, target_positions, false)
		add_child(canvas)

func _on_lenskaya_am_warrior_e_slash(attacker: CombatUnit) -> void:
	if _unit_panels.has(attacker) and is_instance_valid(_unit_panels[attacker]):
		var ap: PanelContainer = _unit_panels[attacker]
		var slash := LenskayaCardSlash.new(ap)
		ap.add_child(slash)
		var tw := create_tween()
		tw.tween_property(ap, "modulate:a", 0.38, 0.22).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)

func _on_lenskaya_am_inverted_exit(attacker: CombatUnit) -> void:
	var center := Vector2(240, 480)
	if _unit_panels.has(attacker) and is_instance_valid(_unit_panels[attacker]):
		var ap: PanelContainer = _unit_panels[attacker]
		center = ap.get_global_position() + ap.size * 0.5
		var tw := create_tween()
		tw.tween_property(ap, "modulate:a", 1.0, 0.25).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	
	var flash := LenskayaInvertedExitFlash.new(center)
	add_child(flash)

func _on_navigational_signal_vfx_requested(milena: CombatUnit, katarina: CombatUnit) -> void:
	var staff_pos := Vector2(280, 440)
	var kat_unit: CombatUnit = katarina if katarina != null else milena
	if kat_unit != null and _unit_panels.has(kat_unit) and is_instance_valid(_unit_panels[kat_unit]):
		var p: PanelContainer = _unit_panels[kat_unit]
		staff_pos = p.get_global_position() + p.size * 0.5
	elif milena != null and _unit_panels.has(milena) and is_instance_valid(_unit_panels[milena]):
		var p: PanelContainer = _unit_panels[milena]
		staff_pos = p.get_global_position() + p.size * 0.5

	# 1. Посох Катарины слегка затемняет весь экран (~0.50 альфа)
	var blackout := ColorRect.new()
	blackout.name = "NavigationalSignalBlackout"
	blackout.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	blackout.color = Color(0.02, 0.04, 0.08, 0.0)
	blackout.mouse_filter = Control.MOUSE_FILTER_IGNORE
	blackout.z_index = 240
	add_child(blackout)
	
	var tw_blackout := create_tween()
	tw_blackout.tween_property(blackout, "color:a", 0.50, 0.32).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)

	# 2. Анимация маяка, проходящего блика света и спавна индикаторов баффа
	var canvas := NavigationalSignalLighthouseVFXCanvas.new(staff_pos, blackout, self)
	add_child(canvas)
	canvas.start_sequence()

func _spawn_navigational_signal_buff_indicators() -> void:
	if battle_manager == null:
		return
	var targets := battle_manager.get_all_allies_and_memosprites(true)
	for ally in targets:
		if ally != null and _unit_panels.has(ally) and is_instance_valid(_unit_panels[ally]):
			var p: PanelContainer = _unit_panels[ally]
			var rect := p.get_global_rect()
			var center_pos := rect.position + rect.size * 0.5
			
			var buff_fct := FloatingBuffText.new("🧭 Навигационный сигнал", Color(0.45, 0.96, 0.85), 14)
			buff_fct.z_index = 250
			buff_fct.global_position = center_pos - buff_fct.custom_minimum_size * 0.5 + Vector2(0, -20)
			add_child(buff_fct)

# =========================================================================
# КОНТЕЙНЕР ПАНЕЛЕЙ ФРАКЦИЙ (КОНСОЛЬ И АНТИМАТЕРИЯ)
# =========================================================================

func _get_or_create_faction_hud_container() -> VBoxContainer:
	if faction_hud_vbox != null and is_instance_valid(faction_hud_vbox):
		return faction_hud_vbox
	faction_hud_vbox = VBoxContainer.new()
	faction_hud_vbox.name = "FactionHUDVBox"
	faction_hud_vbox.offset_left = 128.0
	faction_hud_vbox.offset_top = 80.0
	faction_hud_vbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	faction_hud_vbox.add_theme_constant_override("separation", 8)
	faction_hud_vbox.z_index = 15
	add_child(faction_hud_vbox)
	return faction_hud_vbox

# Инициализация стильного виджета общего пула Векторов Консоли
func _init_console_hud() -> void:
	if console_hud_panel != null and is_instance_valid(console_hud_panel):
		return
		
	var has_console_member := false
	for ally in battle_manager.allies:
		if ally.id == "isaac_admin" or ally.has_meta("faction_console_member"):
			has_console_member = true
			break
		if FactionSystem.FACTIONS.has("console") and ally.id in FactionSystem.FACTIONS["console"].members:
			has_console_member = true
			break
			
	if not has_console_member:
		return
		
	console_hud_panel = PanelContainer.new()
	console_hud_panel.name = "ConsoleHUDPanel"
	console_hud_panel.custom_minimum_size = Vector2(170, 56)
	
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.03, 0.07, 0.10, 0.88)
	style.border_color = Color(0.15, 0.95, 0.85, 0.65)
	style.set_border_width_all(2)
	style.set_corner_radius_all(6)
	style.content_margin_left = 10
	style.content_margin_right = 10
	style.content_margin_top = 6
	style.content_margin_bottom = 6
	console_hud_panel.add_theme_stylebox_override("panel", style)
	console_hud_panel.tooltip_text = "СЕТЬ КОНСОЛИ:\n• Бинарный урон увеличен на +1% за каждый Вектор.\n• Бинарный урон может быть критическим, но наносит на 50% меньше критического урона."
	
	console_hud_label = RichTextLabel.new()
	console_hud_label.bbcode_enabled = true
	console_hud_label.fit_content = true
	console_hud_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	console_hud_panel.add_child(console_hud_label)
	
	var container := _get_or_create_faction_hud_container()
	container.add_child(console_hud_panel)
	_update_console_hud()

# Обновление текста: только общее число Векторов Консоли
func _update_console_hud() -> void:
	if console_hud_panel == null or not is_instance_valid(console_hud_panel):
		_init_console_hud()
		
	if console_hud_label == null:
		return
		
	var vectors: int = battle_manager.get_console_vectors()
	console_hud_label.text = "[center][b][color=#1fe0d0]⚙ СЕТЬ КОНСОЛИ[/color][/b]\nВекторы: [b][color=white][font_size=20]%d[/font_size][/color][/b][/center]" % vectors

# =========================================================================
# ПАНЕЛЬ И РЕСУРСЫ АНТИМАТЕРИИ (XAEROH И ПОГЛОЩЕНИЕ)
# =========================================================================

func _init_antimatter_hud() -> void:
	if antimatter_hud_panel != null and is_instance_valid(antimatter_hud_panel):
		return
		
	var has_antimatter_member := false
	for ally in battle_manager.allies:
		if ally.id == "lenskaya_antimatter":
			has_antimatter_member = true
			break
		if FactionSystem.FACTIONS.has("antimatter") and ally.id in FactionSystem.FACTIONS["antimatter"].members:
			has_antimatter_member = true
			break
			
	if not has_antimatter_member:
		return
		
	antimatter_hud_panel = PanelContainer.new()
	antimatter_hud_panel.name = "AntimatterHUDPanel"
	antimatter_hud_panel.custom_minimum_size = Vector2(170, 56)
	
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.08, 0.03, 0.12, 0.90)
	style.border_color = Color(0.73, 0.33, 0.83, 0.75)
	style.set_border_width_all(2)
	style.set_corner_radius_all(6)
	style.content_margin_left = 10
	style.content_margin_right = 10
	style.content_margin_top = 6
	style.content_margin_bottom = 6
	antimatter_hud_panel.add_theme_stylebox_override("panel", style)
	
	antimatter_hud_label = RichTextLabel.new()
	antimatter_hud_label.bbcode_enabled = true
	antimatter_hud_label.fit_content = true
	antimatter_hud_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	antimatter_hud_panel.add_child(antimatter_hud_label)
	
	var container := _get_or_create_faction_hud_container()
	container.add_child(antimatter_hud_panel)
	_update_antimatter_hud()

func _update_antimatter_hud() -> void:
	if antimatter_hud_panel == null or not is_instance_valid(antimatter_hud_panel):
		_init_antimatter_hud()
		
	if antimatter_hud_label == null:
		return
		
	var x_val: int = battle_manager.get_xaeroh()
	var bh_stacks: int = battle_manager.get_black_hole_absorption()
	var am_count: int = battle_manager.get_antimatter_count()
	
	var text := "[center][b][color=#ba55d3]🌌 АНТИМАТЕРИЯ[/color][/b]\nXaeroh: [b][color=white][font_size=18]%d[/font_size][/color][/b]" % x_val
	if am_count >= 3:
		text += "\n[color=#da70d6]Поглощение: [/color][b][color=white]%d[/color][/b]" % bh_stacks
	text += "[/center]"
	antimatter_hud_label.text = text

# =========================================================================
# ПАНЕЛЬ ДЕВЫ ЛУНЫ (ХРАНИТЕЛИ НЕБЕС / ПАМЯТЬ)
# =========================================================================

func _init_moon_maiden_hud() -> void:
	if moon_maiden_hud_panel != null and is_instance_valid(moon_maiden_hud_panel):
		return
		
	var has_moon_maiden := false
	if battle_manager.moon_maiden != null:
		has_moon_maiden = true
	else:
		for ally in battle_manager.allies:
			if ally.id == "marina_sky_guardian" or ally.path == CombatConstants.Path.REMEMBRANCE:
				has_moon_maiden = true
				break
				
	if not has_moon_maiden:
		return
		
	moon_maiden_hud_panel = PanelContainer.new()
	moon_maiden_hud_panel.name = "MoonMaidenHUDPanel"
	moon_maiden_hud_panel.custom_minimum_size = Vector2(170, 56)
	
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.04, 0.08, 0.16, 0.90)
	style.border_color = Color(0.40, 0.75, 1.0, 0.75)
	style.set_border_width_all(2)
	style.set_corner_radius_all(6)
	style.content_margin_left = 10
	style.content_margin_right = 10
	style.content_margin_top = 6
	style.content_margin_bottom = 6
	moon_maiden_hud_panel.add_theme_stylebox_override("panel", style)
	
	moon_maiden_hud_label = RichTextLabel.new()
	moon_maiden_hud_label.bbcode_enabled = true
	moon_maiden_hud_label.fit_content = true
	moon_maiden_hud_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	moon_maiden_hud_panel.add_child(moon_maiden_hud_label)
	
	var container := _get_or_create_faction_hud_container()
	container.add_child(moon_maiden_hud_panel)
	_update_moon_maiden_hud()

func _update_moon_maiden_hud() -> void:
	if moon_maiden_hud_panel == null or not is_instance_valid(moon_maiden_hud_panel):
		_init_moon_maiden_hud()
		
	if moon_maiden_hud_label == null:
		return
		
	var hits: int = battle_manager.moon_maiden_hits if "moon_maiden_hits" in battle_manager else 0
	moon_maiden_hud_label.text = "[center][b][color=#67e8f9]🌙 ДЕВА ЛУНЫ[/color][/b]\nУдары: [b][color=white][font_size=20]%d[/font_size][/color][/b][/center]" % hits

func _show_lenskaya_am_ult_modal(unit: CombatUnit, forms_only: bool = false) -> void:
	if lenskaya_ult_root != null and is_instance_valid(lenskaya_ult_root):
		lenskaya_ult_root.queue_free()
		lenskaya_ult_root = null
	if lenskaya_ult_panel != null and is_instance_valid(lenskaya_ult_panel):
		lenskaya_ult_panel.queue_free()
		lenskaya_ult_panel = null
		
	# Блокирующий экран для предотвращения нажатия любых других кнопок
	lenskaya_ult_root = Control.new()
	lenskaya_ult_root.name = "LenskayaUltModalRoot"
	lenskaya_ult_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	lenskaya_ult_root.mouse_filter = Control.MOUSE_FILTER_STOP
	lenskaya_ult_root.z_index = 240
	
	var backdrop := ColorRect.new()
	backdrop.name = "ModalBackdrop"
	backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	backdrop.color = Color(0.01, 0.0, 0.03, 0.45)
	backdrop.mouse_filter = Control.MOUSE_FILTER_STOP
	lenskaya_ult_root.add_child(backdrop)
	
	lenskaya_ult_panel = PanelContainer.new()
	lenskaya_ult_panel.name = "LenskayaUltModal"
	lenskaya_ult_panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	lenskaya_ult_panel.custom_minimum_size = Vector2(380, 240)
	lenskaya_ult_panel.grow_horizontal = Control.GROW_DIRECTION_BOTH
	lenskaya_ult_panel.grow_vertical = Control.GROW_DIRECTION_BOTH
	lenskaya_ult_panel.mouse_filter = Control.MOUSE_FILTER_STOP
	
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.07, 0.04, 0.12, 0.96)
	style.border_color = Color(0.75, 0.35, 0.95, 0.9)
	style.set_border_width_all(2)
	style.set_corner_radius_all(10)
	style.content_margin_left = 16
	style.content_margin_right = 16
	style.content_margin_top = 16
	style.content_margin_bottom = 16
	lenskaya_ult_panel.add_theme_stylebox_override("panel", style)
	lenskaya_ult_root.add_child(lenskaya_ult_panel)
	
	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 10)
	lenskaya_ult_panel.add_child(vbox)
	
	var lbl_title := RichTextLabel.new()
	lbl_title.bbcode_enabled = true
	lbl_title.fit_content = true
	var title_text := "[center][b][color=#ba55d3][font_size=18]🌌 Сверхспособность Ленской[/font_size][/color][/b]\n"
	if forms_only:
		title_text += "[color=#e0d0f0][font_size=13]Э6: Выберите форму для перехода:[/font_size][/color][/center]"
	else:
		title_text += "[color=#e0d0f0][font_size=13]Выберите вариант активации:[/font_size][/color][/center]"
	lbl_title.text = title_text
	vbox.add_child(lbl_title)
	
	var close_modal = func():
		if lenskaya_ult_root != null and is_instance_valid(lenskaya_ult_root):
			lenskaya_ult_root.queue_free()
			lenskaya_ult_root = null
		lenskaya_ult_panel = null
		
	var btn_keeper := Button.new()
	btn_keeper.text = "🛡 Хранитель Ничто (+100 Xaeroh, +1 ОН)"
	btn_keeper.custom_minimum_size = Vector2(0, 36)
	btn_keeper.pressed.connect(func():
		close_modal.call()
		unit.set_meta("lenskaya_am_ult_choice", "keeper")
		if forms_only:
			LenskayaAntimatterAbilities.choose_ult_keeper(unit, battle_manager)
		else:
			battle_manager.queue_ultimate(unit)
		for u in _unit_panels:
			_refresh_unit_panel(u)
	)
	vbox.add_child(btn_keeper)
	
	var btn_warrior := Button.new()
	btn_warrior.text = "⚔ Воин небытия (+100 Xaeroh, +1 ОН)"
	btn_warrior.custom_minimum_size = Vector2(0, 36)
	btn_warrior.pressed.connect(func():
		close_modal.call()
		unit.set_meta("lenskaya_am_ult_choice", "warrior")
		if forms_only:
			LenskayaAntimatterAbilities.choose_ult_warrior(unit, battle_manager)
		else:
			battle_manager.queue_ultimate(unit)
		for u in _unit_panels:
			_refresh_unit_panel(u)
	)
	vbox.add_child(btn_warrior)
	
	if not forms_only:
		var btn_supernova := Button.new()
		var cur_x: int = battle_manager.get_xaeroh() + 100
		btn_supernova.text = "💥 Уничтожение сверхновой (%d%% СА)" % int(round(cur_x * 2.8))
		btn_supernova.custom_minimum_size = Vector2(0, 36)
		btn_supernova.pressed.connect(func():
			close_modal.call()
			unit.set_meta("lenskaya_am_ult_choice", "supernova")
			_original_active_unit = battle_manager.current_unit
			battle_manager.current_unit = unit
			_target_mode = "ult"
			_selecting_target = true
			_set_target_buttons_visible(true, false)
			_set_action_buttons_disabled(true)
			battle_manager.set_meta("is_selecting_ult_target", true)
			_on_log("[Выберите цель для «Уничтожения сверхновой»]")
		)
		vbox.add_child(btn_supernova)
		
		var btn_cancel := Button.new()
		btn_cancel.text = "✖ Отмена"
		btn_cancel.custom_minimum_size = Vector2(0, 30)
		btn_cancel.pressed.connect(func():
			close_modal.call()
		)
		vbox.add_child(btn_cancel)
		
	add_child(lenskaya_ult_root)

func _check_star_guide_selection() -> void:
	if battle_manager == null:
		return
	if battle_manager.get_radiance_count() >= 2:
		var guides: Array[CombatUnit] = []
		for ally in battle_manager.allies:
			if ally != null and ally.is_alive() and ally.id in ["marina_sky_guardian", "lenskaya_sky_guardian", "matvey_sky_guardian"]:
				guides.append(ally)
		if guides.size() == 1:
			battle_manager.set_chosen_star_guide(guides[0].id)
		elif guides.size() >= 2:
			_show_star_guide_selection_modal(guides)

func _show_star_guide_selection_modal(guides: Array[CombatUnit] = []) -> void:
	if star_guide_modal_root != null and is_instance_valid(star_guide_modal_root):
		star_guide_modal_root.queue_free()
		star_guide_modal_root = null

	star_guide_modal_root = Control.new()
	star_guide_modal_root.name = "StarGuideModalRoot"
	star_guide_modal_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	star_guide_modal_root.mouse_filter = Control.MOUSE_FILTER_STOP
	star_guide_modal_root.z_index = 250
	add_child(star_guide_modal_root)

	var backdrop := ColorRect.new()
	backdrop.name = "ModalBackdrop"
	backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	backdrop.color = Color(0.01, 0.01, 0.03, 0.65)
	backdrop.mouse_filter = Control.MOUSE_FILTER_STOP
	star_guide_modal_root.add_child(backdrop)

	var panel := PanelContainer.new()
	panel.name = "StarGuideModalPanel"
	panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	panel.custom_minimum_size = Vector2(480, 260)
	panel.grow_horizontal = Control.GROW_DIRECTION_BOTH
	panel.grow_vertical = Control.GROW_DIRECTION_BOTH
	panel.mouse_filter = Control.MOUSE_FILTER_STOP

	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.07, 0.08, 0.14, 0.98)
	style.border_color = Color(1.0, 0.85, 0.35, 0.95)
	style.set_border_width_all(2)
	style.set_corner_radius_all(12)
	style.content_margin_left = 20
	style.content_margin_right = 20
	style.content_margin_top = 18
	style.content_margin_bottom = 18
	panel.add_theme_stylebox_override("panel", style)
	star_guide_modal_root.add_child(panel)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 14)
	panel.add_child(vbox)

	var lbl_title := RichTextLabel.new()
	lbl_title.bbcode_enabled = true
	lbl_title.fit_content = true
	lbl_title.text = "[center][b][color=#ffd700][font_size=18]🌟 Фракция «Свечение»[/font_size][/color][/b]\n[color=#e8e8e8][font_size=13]В отряде 2+ участника Свечения!\nВыберите [b]Звёздного проводника[/b], благословение которого получит отряд:[/font_size][/color][/center]"
	vbox.add_child(lbl_title)

	var close_modal = func():
		if star_guide_modal_root != null and is_instance_valid(star_guide_modal_root):
			star_guide_modal_root.queue_free()
			star_guide_modal_root = null
		call_deferred("_check_update_musienko_ld_zone_vfx")

	var r_count: int = battle_manager.get_radiance_count()
	var m_mult_text := " (x1.5 при 3+: +30% урона, +45% КУ)" if r_count >= 3 else ""
	var l_mult_text := " (x1.5 при 3+: +45%)" if r_count >= 3 else ""
	var matvey_mult_text := " (x1.5 при 3+: +3%, +45% СА)" if r_count >= 3 else ""

	var guide_ids: Array[String] = []
	for g in guides:
		if g != null and not (g.id in guide_ids):
			guide_ids.append(g.id)
	if guide_ids.is_empty():
		guide_ids = ["marina_sky_guardian", "lenskaya_sky_guardian", "matvey_sky_guardian"]

	if "marina_sky_guardian" in guide_ids:
		var btn_marina := Button.new()
		btn_marina.text = "🕊 Марина • Хранитель небес\nДухи памяти: Урон +20%, Крит. урон +30%%s" % m_mult_text
		btn_marina.custom_minimum_size = Vector2(0, 52)
		btn_marina.add_theme_font_size_override("font_size", 13)
		btn_marina.pressed.connect(func():
			battle_manager.set_chosen_star_guide("marina_sky_guardian")
			close_modal.call()
			_build_unit_displays()
		)
		vbox.add_child(btn_marina)

	if "lenskaya_sky_guardian" in guide_ids:
		var btn_lenskaya := Button.new()
		btn_lenskaya.text = "🏹 Ленская • Хранитель небес\nОтряд: Урон Пробития +30%, Суперпробития +30%%s" % l_mult_text
		btn_lenskaya.custom_minimum_size = Vector2(0, 52)
		btn_lenskaya.add_theme_font_size_override("font_size", 13)
		btn_lenskaya.pressed.connect(func():
			battle_manager.set_chosen_star_guide("lenskaya_sky_guardian")
			close_modal.call()
			_build_unit_displays()
		)
		vbox.add_child(btn_lenskaya)

	if "matvey_sky_guardian" in guide_ids:
		var btn_matvey := Button.new()
		btn_matvey.text = "⚡ Матвей • Хранитель небес\nОлимп: +2% за уровень Призыва, СА духов памяти +30%%s" % matvey_mult_text
		btn_matvey.custom_minimum_size = Vector2(0, 52)
		btn_matvey.add_theme_font_size_override("font_size", 13)
		btn_matvey.pressed.connect(func():
			battle_manager.set_chosen_star_guide("matvey_sky_guardian")
			close_modal.call()
			_build_unit_displays()
		)
		vbox.add_child(btn_matvey)


# =========================================================================
# ИНСТРУМЕНТ ТЕСТИРОВАНИЯ (АДМИН-ПАНЕЛЬ В БОЮ)
# =========================================================================

func _init_admin_panel() -> void:
	if not TeamConfig.is_admin_battle:
		return
	var btn_admin := Button.new()
	btn_admin.text = "🛠 Админ"
	btn_admin.pressed.connect(_toggle_admin_panel)
	btn_skills_help.get_parent().add_child(btn_admin)

	admin_panel = PanelContainer.new()
	admin_panel.name = "AdminPanel"
	admin_panel.visible = false
	admin_panel.set_anchors_and_offsets_preset(Control.PRESET_RIGHT_WIDE)
	admin_panel.offset_left = -480.0
	admin_panel.offset_top = 80.0
	admin_panel.offset_right = -10.0
	admin_panel.offset_bottom = -70.0
	admin_panel.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	admin_panel.grow_vertical = Control.GROW_DIRECTION_BOTH

	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.06, 0.08, 0.13, 0.96)
	style.border_color = Color(0.2, 0.75, 0.95, 0.9)
	style.set_border_width_all(2)
	style.set_corner_radius_all(10)
	style.set_content_margin_all(12)
	admin_panel.add_theme_stylebox_override("panel", style)
	admin_panel.z_index = 90
	skills_panel.get_parent().add_child(admin_panel)

	var main_vbox := VBoxContainer.new()
	main_vbox.add_theme_constant_override("separation", 10)
	main_vbox.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	admin_panel.add_child(main_vbox)

	# Шапка
	var header := HBoxContainer.new()
	main_vbox.add_child(header)

	var title := Label.new()
	title.text = "🛠 Панель тестирования (Dev Tools)"
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.add_theme_font_size_override("font_size", 16)
	title.add_theme_color_override("font_color", Color(0.3, 0.85, 1.0))
	header.add_child(title)

	var close_btn := Button.new()
	close_btn.text = "✖"
	close_btn.custom_minimum_size = Vector2(32, 32)
	close_btn.pressed.connect(_toggle_admin_panel)
	header.add_child(close_btn)

	# Скролл с контролами
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	main_vbox.add_child(scroll)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 14)
	vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(vbox)

	var add_sec_hdr := func(text: String) -> void:
		var sep := HSeparator.new()
		vbox.add_child(sep)
		var lbl := Label.new()
		lbl.text = text
		lbl.add_theme_font_size_override("font_size", 14)
		lbl.add_theme_color_override("font_color", Color(1.0, 0.85, 0.35))
		vbox.add_child(lbl)

	var make_btn := func(parent: Control, txt: String, cb: Callable, col: Color = Color.WHITE) -> Button:
		var b := Button.new()
		b.text = txt
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		if col != Color.WHITE:
			b.add_theme_color_override("font_color", col)
		b.pressed.connect(cb)
		parent.add_child(b)
		return b

	# 1. ЦЕЛЬ И ИНСПЕКТОР
	add_sec_hdr.call("🎯 Выбор цели и Инспектор")
	var target_hbox := HBoxContainer.new()
	target_hbox.add_theme_constant_override("separation", 8)
	vbox.add_child(target_hbox)

	_admin_target_option = OptionButton.new()
	_admin_target_option.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_admin_target_option.item_selected.connect(func(_idx): _refresh_admin_inspector())
	target_hbox.add_child(_admin_target_option)

	var btn_refresh_inspect := Button.new()
	btn_refresh_inspect.text = "🔍 Обновить"
	btn_refresh_inspect.pressed.connect(_refresh_admin_inspector)
	target_hbox.add_child(btn_refresh_inspect)

	_admin_inspect_text = RichTextLabel.new()
	_admin_inspect_text.custom_minimum_size = Vector2(0, 160)
	_admin_inspect_text.bbcode_enabled = true
	_admin_inspect_text.text = "[color=gray]Выберите цель для просмотра подробностей.[/color]"
	vbox.add_child(_admin_inspect_text)

	# 2. БАФФЫ
	add_sec_hdr.call("✨ Баффы (применить к цели / отряду)")
	var buff_grid := GridContainer.new()
	buff_grid.columns = 2
	buff_grid.add_theme_constant_override("h_separation", 6)
	buff_grid.add_theme_constant_override("v_separation", 6)
	vbox.add_child(buff_grid)

	make_btn.call(buff_grid, "⚔ СА +50% (2х)", func():
		for t in _get_admin_selected_targets():
			t.statuses.atk_buff_percent += 0.50
			t.statuses.atk_buff_turns = maxi(t.statuses.atk_buff_turns, 2)
			t.statuses.atk_buff_source = "Админ"
			_refresh_unit_panel(t)
		battle_manager.log_message("🛠 [Админ] Наложен бафф СА +50% на 2 хода.")
		_refresh_admin_inspector()
	)

	make_btn.call(buff_grid, "💥 КУ +50% (2х)", func():
		for t in _get_admin_selected_targets():
			t.statuses.crit_dmg_buff += 0.50
			t.statuses.crit_dmg_buff_turns = maxi(t.statuses.crit_dmg_buff_turns, 2)
			t.statuses.crit_dmg_buff_source = "Админ"
			_refresh_unit_panel(t)
		battle_manager.log_message("🛠 [Админ] Наложен бафф КУ +50% на 2 хода.")
		_refresh_admin_inspector()
	)

	make_btn.call(buff_grid, "🎯 КШ +30% (2х)", func():
		for t in _get_admin_selected_targets():
			t.stats.crit_rate += 0.30
			t.set_meta("admin_cr_buff_turns", 2)
			_refresh_unit_panel(t)
		battle_manager.log_message("🛠 [Админ] Наложен бафф Крит. Шанса +30% на 2 хода.")
		_refresh_admin_inspector()
	)

	make_btn.call(buff_grid, "⚡ СКР +50 (2х)", func():
		for t in _get_admin_selected_targets():
			t.add_speed_modifier(0.0, 50.0)
			t.set_meta("admin_spd_buff_turns", 2)
			_refresh_unit_panel(t)
		battle_manager.action_order_changed.emit()
		battle_manager.log_message("🛠 [Админ] Наложен бафф Скорости +50 на 2 хода.")
		_refresh_admin_inspector()
	)

	make_btn.call(buff_grid, "🔥 Урон +50% (2х)", func():
		for t in _get_admin_selected_targets():
			t.stats.damage_bonus += 0.50
			t.set_meta("admin_dmg_buff_turns", 2)
			_refresh_unit_panel(t)
		battle_manager.log_message("🛠 [Админ] Наложен бафф наносимого урона +50% на 2 хода.")
		_refresh_admin_inspector()
	)

	make_btn.call(buff_grid, "🛡 Щит (5000)", func():
		for t in _get_admin_selected_targets():
			battle_manager.apply_shield(t, 5000.0, 3, "Админ Щит")
			_refresh_unit_panel(t)
		battle_manager.log_message("🛠 [Админ] Наложен щит 5000 на 3 хода.")
		_refresh_admin_inspector()
	)

	make_btn.call(buff_grid, "⚡ Зарядить ульту", func():
		for t in _get_admin_selected_targets():
			t.gain_energy(t.max_energy)
			_refresh_unit_panel(t)
		if battle_manager.current_unit != null:
			_update_action_buttons(battle_manager.current_unit)
		battle_manager.log_message("🛠 [Админ] Энергия цели установлена на 100%.")
		_refresh_admin_inspector()
	)

	make_btn.call(buff_grid, "🧹 Снять ВСЕ баффы", func():
		for t in _get_admin_selected_targets():
			_admin_cleanse(t, false)
			_refresh_unit_panel(t)
		battle_manager.log_message("🛠 [Админ] Все баффы сняты с выбранных целей.")
		_refresh_admin_inspector()
	, Color(1.0, 0.6, 0.6))

	# 3. ДЕБАФФЫ
	add_sec_hdr.call("💀 Дебаффы (применить к цели / врагам)")
	var debuff_grid := GridContainer.new()
	debuff_grid.columns = 2
	debuff_grid.add_theme_constant_override("h_separation", 6)
	debuff_grid.add_theme_constant_override("v_separation", 6)
	vbox.add_child(debuff_grid)

	make_btn.call(debuff_grid, "🛡 Срез ЗАЩ -40% (2х)", func():
		for t in _get_admin_selected_targets():
			battle_manager.apply_def_reduction(t, "Админ Срез", 0.40, 2)
			_refresh_unit_panel(t)
		battle_manager.log_message("🛠 [Админ] Снижение защиты -40% на 2 хода наложено.")
		_refresh_admin_inspector()
	)

	make_btn.call(debuff_grid, "🎯 Уязвимость +30% (2х)", func():
		for t in _get_admin_selected_targets():
			t.set_meta("admin_vuln_turns", 2)
			t.set_meta("admin_vuln_pct", 0.30)
			_refresh_unit_panel(t)
		battle_manager.log_message("🛠 [Админ] Уязвимость +30% на 2 хода наложена.")
		_refresh_admin_inspector()
	)

	make_btn.call(debuff_grid, "🐌 Замедление -30 (2х)", func():
		for t in _get_admin_selected_targets():
			t.add_speed_modifier(0.0, -30.0)
			t.set_meta("admin_slow_turns", 2)
			_refresh_unit_panel(t)
		battle_manager.action_order_changed.emit()
		battle_manager.log_message("🛠 [Админ] Замедление -30 Скорости на 2 хода наложено.")
		_refresh_admin_inspector()
	)

	make_btn.call(debuff_grid, "⚔ Срез СА -30% (2х)", func():
		for t in _get_admin_selected_targets():
			t.statuses.atk_buff_percent -= 0.30
			t.statuses.atk_buff_turns = maxi(t.statuses.atk_buff_turns, 2)
			t.statuses.atk_buff_source = "Админ Ослабление"
			_refresh_unit_panel(t)
		battle_manager.log_message("🛠 [Админ] Снижение СА -30% на 2 хода наложено.")
		_refresh_admin_inspector()
	)

	make_btn.call(debuff_grid, "🔥 DoT Горение (3х)", func():
		for t in _get_admin_selected_targets():
			t.set_meta("shoji_burn_turns", 3)
			t.set_meta("shoji_burn_dmg", 5000.0)
			_refresh_unit_panel(t)
		battle_manager.log_message("🛠 [Админ] Наложено Горение (5000 урона/ход, 3 хода).")
		_refresh_admin_inspector()
	)

	make_btn.call(debuff_grid, "⚡ DoT Шок (3х)", func():
		for t in _get_admin_selected_targets():
			t.set_meta("jeff_bass_listen_turns", 3)
			_refresh_unit_panel(t)
		battle_manager.log_message("🛠 [Админ] Наложен Шок Джеффа на 3 хода.")
		_refresh_admin_inspector()
	)

	make_btn.call(debuff_grid, "🍃 DoT Выветривание", func():
		for t in _get_admin_selected_targets():
			t.statuses.break_status = "Выветривание"
			t.statuses.break_status_turns = 3
			t.statuses.break_status_source = "Админ"
			_refresh_unit_panel(t)
		battle_manager.log_message("🛠 [Админ] Наложено Выветривание на 3 хода.")
		_refresh_admin_inspector()
	)

	make_btn.call(debuff_grid, "🧪 Кислотный мутаген", func():
		for t in _get_admin_selected_targets():
			t.set_meta("ortho_acid_dot_turns", 3)
			t.set_meta("ortho_acid_dot_dmg", 3000.0)
			_refresh_unit_panel(t)
		battle_manager.log_message("🛠 [Админ] Наложен Кислотный мутаген (3000 урона/ход).")
		_refresh_admin_inspector()
	)

	make_btn.call(debuff_grid, "🧹 Очистить дебаффы", func():
		for t in _get_admin_selected_targets():
			_admin_cleanse(t, true)
			_refresh_unit_panel(t)
		battle_manager.log_message("🛠 [Админ] Все дебаффы сняты с выбранных целей.")
		_refresh_admin_inspector()
	, Color(0.5, 1.0, 0.5))

	# 4. БОЕВЫЕ РЕСУРСЫ
	add_sec_hdr.call("💎 Боевые Ресурсы")

	# Очки навыков (SP)
	var sp_hbox := HBoxContainer.new()
	sp_hbox.add_theme_constant_override("separation", 6)
	vbox.add_child(sp_hbox)
	var sp_lbl := Label.new()
	sp_lbl.text = "ОН (SP): "
	sp_lbl.custom_minimum_size = Vector2(80, 0)
	sp_hbox.add_child(sp_lbl)

	make_btn.call(sp_hbox, "+1 SP", func():
		battle_manager.skill_points = mini(battle_manager.skill_points + 1, CombatConstants.MAX_SKILL_POINTS)
		battle_manager.skill_points_changed.emit(battle_manager.skill_points)
		if battle_manager.current_unit != null:
			_update_action_buttons(battle_manager.current_unit)
	)
	make_btn.call(sp_hbox, "5 SP (Макс)", func():
		battle_manager.skill_points = CombatConstants.MAX_SKILL_POINTS
		battle_manager.skill_points_changed.emit(battle_manager.skill_points)
		if battle_manager.current_unit != null:
			_update_action_buttons(battle_manager.current_unit)
	)
	make_btn.call(sp_hbox, "0 SP", func():
		battle_manager.skill_points = 0
		battle_manager.skill_points_changed.emit(battle_manager.skill_points)
		if battle_manager.current_unit != null:
			_update_action_buttons(battle_manager.current_unit)
	)

	# Векторы Консоли
	var vec_hbox := HBoxContainer.new()
	vec_hbox.add_theme_constant_override("separation", 6)
	vbox.add_child(vec_hbox)
	var vec_lbl := Label.new()
	vec_lbl.text = "Векторы: "
	vec_lbl.custom_minimum_size = Vector2(80, 0)
	vec_hbox.add_child(vec_lbl)

	make_btn.call(vec_hbox, "+10", func():
		battle_manager.add_console_vectors(10)
		_update_console_hud()
	)
	make_btn.call(vec_hbox, "+20", func():
		battle_manager.add_console_vectors(20)
		_update_console_hud()
	)
	make_btn.call(vec_hbox, "+40", func():
		battle_manager.add_console_vectors(40)
		_update_console_hud()
	)
	make_btn.call(vec_hbox, "90 (Сброс)", func():
		battle_manager.set_console_vectors(90)
		_update_console_hud()
	)
	make_btn.call(vec_hbox, "0", func():
		battle_manager.set_console_vectors(0)
		_update_console_hud()
	)

	# Xaeroh (Антиматерия)
	var x_hbox := HBoxContainer.new()
	x_hbox.add_theme_constant_override("separation", 6)
	vbox.add_child(x_hbox)
	var x_lbl := Label.new()
	x_lbl.text = "Xaeroh: "
	x_lbl.custom_minimum_size = Vector2(80, 0)
	x_hbox.add_child(x_lbl)

	make_btn.call(x_hbox, "+20", func():
		battle_manager.add_xaeroh(20)
		_update_antimatter_hud()
	)
	make_btn.call(x_hbox, "+60", func():
		battle_manager.add_xaeroh(60)
		_update_antimatter_hud()
	)
	make_btn.call(x_hbox, "+100", func():
		battle_manager.add_xaeroh(100)
		_update_antimatter_hud()
	)
	make_btn.call(x_hbox, "0 (Сброс)", func():
		battle_manager.set_xaeroh(0)
		_update_antimatter_hud()
	)
	make_btn.call(x_hbox, "+1 Поглощ.", func():
		battle_manager.add_black_hole_absorption(1)
		_update_antimatter_hud()
	)

	# Энергия отряда
	var en_hbox := HBoxContainer.new()
	en_hbox.add_theme_constant_override("separation", 6)
	vbox.add_child(en_hbox)
	var en_lbl := Label.new()
	en_lbl.text = "Энергия: "
	en_lbl.custom_minimum_size = Vector2(80, 0)
	en_hbox.add_child(en_lbl)

	make_btn.call(en_hbox, "⚡ 100% Всем", func():
		for a in battle_manager.allies:
			if a.is_alive():
				a.gain_energy(a.max_energy)
				_refresh_unit_panel(a)
		if battle_manager.current_unit != null:
			_update_action_buttons(battle_manager.current_unit)
		battle_manager.log_message("🛠 [Админ] Заряжена ульта всем союзникам!")
	)
	make_btn.call(en_hbox, "❌ 0% Всем", func():
		for a in battle_manager.allies:
			if a.is_alive():
				a.energy = 0.0
				a.energy_changed.emit(a)
				_refresh_unit_panel(a)
		if battle_manager.current_unit != null:
			_update_action_buttons(battle_manager.current_unit)
		battle_manager.log_message("🛠 [Админ] Энергия всех союзников обнулена.")
	)

	# 5. ЗДОРОВЬЕ, СТОЙКОСТЬ И РЕЖИМЫ
	add_sec_hdr.call("❤ Здоровье, Стойкость и Режимы")
	var hp_grid := GridContainer.new()
	hp_grid.columns = 2
	hp_grid.add_theme_constant_override("h_separation", 6)
	hp_grid.add_theme_constant_override("v_separation", 6)
	vbox.add_child(hp_grid)

	_admin_god_mode_btn = make_btn.call(hp_grid, "🛡 Бессмертие: ВЫКЛ", func():
		var cur: bool = bool(battle_manager.get_meta("admin_god_mode", false))
		var new_val: bool = not cur
		battle_manager.set_meta("admin_god_mode", new_val)
		if new_val:
			_admin_god_mode_btn.text = "🛡 Бессмертие: ВКЛ"
			_admin_god_mode_btn.add_theme_color_override("font_color", Color(0.4, 1.0, 0.4))
			battle_manager.log_message("🛠 [Админ] Режим бессмертия ВКЛЮЧЕН!")
		else:
			_admin_god_mode_btn.text = "🛡 Бессмертие: ВЫКЛ"
			_admin_god_mode_btn.add_theme_color_override("font_color", Color.WHITE)
			battle_manager.log_message("🛠 [Админ] Режим бессмертия ВЫКЛЮЧЕН.")
	)

	make_btn.call(hp_grid, "💖 Исцелить всех 100%", func():
		for a in battle_manager.allies:
			if a.is_alive():
				a.stats.hp = a.stats.max_hp
				a.hp_changed.emit(a)
				_refresh_unit_panel(a)
		battle_manager.log_message("🛠 [Админ] Все союзники полностью исцелены!")
		_refresh_admin_inspector()
	)

	make_btn.call(hp_grid, "🩸 Оставить 1 HP союзникам", func():
		for a in battle_manager.allies:
			if a.is_alive():
				a.stats.hp = 1.0
				a.hp_changed.emit(a)
				_refresh_unit_panel(a)
		battle_manager.log_message("🛠 [Админ] Здоровье всех союзников снижено до 1 HP!")
		_refresh_admin_inspector()
	)

	make_btn.call(hp_grid, "⚡ Пробить стойкость цели", func():
		for t in _get_admin_selected_targets():
			if not t.is_ally and t.is_alive() and t.max_toughness > 0.0:
				t.toughness = 0.0
				var attacker := battle_manager.current_unit if battle_manager.current_unit != null else (battle_manager.allies[0] if not battle_manager.allies.is_empty() else t)
				ToughnessSystem._trigger_break(attacker, t, battle_manager)
				_refresh_unit_panel(t)
		battle_manager.log_message("🛠 [Админ] Стойкость цели мгновенно пробита!")
		_refresh_admin_inspector()
	)

	make_btn.call(hp_grid, "🔄 Восстановить стойкость", func():
		for t in _get_admin_selected_targets():
			if not t.is_ally and t.is_alive():
				t.toughness = t.max_toughness
				t.statuses.clear_break_phase()
				_refresh_unit_panel(t)
		battle_manager.log_message("🛠 [Админ] Стойкость цели восстановлена.")
		_refresh_admin_inspector()
	)

	make_btn.call(hp_grid, "💥 Снять 50% HP врагам", func():
		for e in battle_manager.get_living_enemies():
			var half := e.stats.hp * 0.5
			e.apply_damage(half)
			_refresh_unit_panel(e)
		battle_manager.log_message("🛠 [Админ] Всем врагам нанесено 50% урона от текущего HP.")
		_refresh_admin_inspector()
	)

	make_btn.call(hp_grid, "💀 Убить цель", func():
		for t in _get_admin_selected_targets():
			if t.is_alive():
				t.apply_damage(t.stats.hp + 9999.0)
				_refresh_unit_panel(t)
		battle_manager.log_message("🛠 [Админ] Цель уничтожена.")
		_refresh_admin_inspector()
	, Color(1.0, 0.4, 0.4))

	make_btn.call(hp_grid, "🏆 Мгновенная победа", func():
		for e in battle_manager.get_living_enemies():
			e.apply_damage(e.stats.hp + 9999.0)
			_refresh_unit_panel(e)
		battle_manager.log_message("🛠 [Админ] Все враги уничтожены. Мгновенная победа!")
	, Color(1.0, 0.85, 0.2))

	# 6. ДЕЙСТВИЯ И ШКАЛА ХОДОВ
	add_sec_hdr.call("⏱ Действия и Шкала ходов")
	var act_grid := GridContainer.new()
	act_grid.columns = 2
	act_grid.add_theme_constant_override("h_separation", 6)
	act_grid.add_theme_constant_override("v_separation", 6)
	vbox.add_child(act_grid)

	make_btn.call(act_grid, "⏩ Продвинуть действие 100%", func():
		for t in _get_admin_selected_targets():
			t.advance_action(100.0)
		battle_manager.action_order_changed.emit()
		battle_manager.log_message("🛠 [Админ] Действие цели продвинуто на 100%!")
		_refresh_admin_inspector()
	)

	make_btn.call(act_grid, "⏪ Задержать действие 100%", func():
		for t in _get_admin_selected_targets():
			t.delay_action(100.0)
		battle_manager.action_order_changed.emit()
		battle_manager.log_message("🛠 [Админ] Действие цели задержано на 100%!")
		_refresh_admin_inspector()
	)

	make_btn.call(act_grid, "⏭ Завершить ход", func():
		battle_manager.force_end_turn()
		battle_manager.log_message("🛠 [Админ] Текущий ход принудительно завершён.")
	)

func _toggle_admin_panel() -> void:
	_admin_open = not _admin_open
	admin_panel.visible = _admin_open
	if _admin_open:
		_skills_help_open = false
		_graphs_open = false
		_factions_open = false
		skills_panel.hide()
		graphs_panel.hide()
		factions_panel.hide()
		_refresh_admin_targets()
		_refresh_admin_inspector()

func _refresh_admin_targets() -> void:
	if _admin_target_option == null:
		return
	var prev_selected_unit: CombatUnit = null
	if _admin_target_option.selected >= 0 and _admin_target_option.selected < _admin_target_option.item_count:
		var prev_meta = _admin_target_option.get_item_metadata(_admin_target_option.selected)
		if prev_meta is CombatUnit:
			prev_selected_unit = prev_meta

	_admin_target_option.clear()
	_admin_target_option.add_item("👥 Все союзники", 0)
	_admin_target_option.set_item_metadata(0, "all_allies")
	_admin_target_option.add_item("👾 Все враги", 1)
	_admin_target_option.set_item_metadata(1, "all_enemies")

	var item_idx: int = 2
	var reselect_idx: int = 0
	for a in battle_manager.allies:
		if a.is_alive():
			_admin_target_option.add_item("🛡 [Союзник] %s" % a.display_name, item_idx)
			_admin_target_option.set_item_metadata(item_idx, a)
			if a == prev_selected_unit or (prev_selected_unit == null and a == battle_manager.current_unit):
				reselect_idx = item_idx
			item_idx += 1

	for e in battle_manager.enemies:
		if e.is_alive():
			_admin_target_option.add_item("⚔ [Враг] %s" % e.display_name, item_idx)
			_admin_target_option.set_item_metadata(item_idx, e)
			if e == prev_selected_unit:
				reselect_idx = item_idx
			item_idx += 1

	_admin_target_option.select(reselect_idx)

func _get_admin_selected_targets() -> Array[CombatUnit]:
	var targets: Array[CombatUnit] = []
	if _admin_target_option == null or _admin_target_option.selected < 0:
		return targets
	var meta = _admin_target_option.get_item_metadata(_admin_target_option.selected)
	if meta is String:
		if meta == "all_allies":
			for a in battle_manager.allies:
				if a.is_alive():
					targets.append(a)
		elif meta == "all_enemies":
			for e in battle_manager.enemies:
				if e.is_alive():
					targets.append(e)
	elif meta is CombatUnit:
		if meta.is_alive():
			targets.append(meta)
	return targets

func _admin_cleanse(unit: CombatUnit, is_debuffs: bool) -> void:
	if is_debuffs:
		unit.statuses.cleanse_all()
		unit.remove_meta("def_reductions")
		unit.remove_meta("admin_vuln_turns")
		unit.remove_meta("admin_vuln_pct")
		unit.remove_meta("shoji_burn_turns")
		unit.remove_meta("shoji_burn_dmg")
		unit.remove_meta("jeff_bass_listen_turns")
		unit.remove_meta("ortho_acid_dot_turns")
		unit.remove_meta("ortho_acid_dot_dmg")
		unit.remove_meta("admin_slow_turns")
		unit.remove_meta("valramors_ult_vuln_turns")
		unit.remove_meta("joan_dont_miss_turns")
		unit.remove_meta("naama_kiss_turns")
		unit.remove_meta("naama_intox_stacks")
		unit.statuses.debuffs.clear()
	else:
		unit.statuses.atk_buff_percent = 0.0
		unit.statuses.atk_buff_flat = 0.0
		unit.statuses.atk_buff_turns = 0
		unit.statuses.self_atk_buff_percent = 0.0
		unit.statuses.self_atk_buff_turns = 0
		unit.statuses.crit_dmg_buff = 0.0
		unit.statuses.crit_dmg_buff_turns = 0
		unit.statuses.incoming_heal_bonus = 0.0
		unit.statuses.effect_resist_bonus = 0.0
		unit.set_meta("shield_value", 0.0)
		unit.set_meta("shield_turns", 0)
		unit.remove_meta("admin_cr_buff_turns")
		unit.remove_meta("admin_spd_buff_turns")
		unit.remove_meta("admin_dmg_buff_turns")

func _refresh_admin_inspector() -> void:
	if _admin_inspect_text == null:
		return
	var targets := _get_admin_selected_targets()
	if targets.is_empty():
		_admin_inspect_text.text = "[color=gray]Цель не выбрана или мертва.[/color]"
		return

	var unit: CombatUnit = targets[0]
	var text := ""
	text += "[b]%s[/b] (%s)\n" % [unit.display_name, "Союзник" if unit.is_ally else "Враг"]
	text += "ХП: [color=green]%d / %d[/color] | Щит: [color=cyan]%d[/color] | Энергия: [color=yellow]%d / %d[/color]\n" % [
		int(unit.stats.hp), int(unit.stats.max_hp),
		int(unit.get_meta("shield_value", 0.0)),
		int(unit.energy), int(unit.max_energy)
	]
	var eff_atk_admin := int(battle_manager.get_effective_atk_complete(unit))
	text += "СКР: %d | СА: %d (эфф. %d) | ЗАЩ: %d | КШ/КУ: %.1f%% / %.1f%%\n" % [
		int(unit.stats.get_effective_spd()), int(unit.stats.atk), eff_atk_admin, int(unit.stats.def),
		unit.stats.crit_rate * 100.0, unit.stats.crit_dmg * 100.0
	]
	if not unit.is_ally and unit.max_toughness > 0.0:
		text += "Стойкость: %d / %d (Пробита: %s)\n" % [
			int(unit.toughness), int(unit.max_toughness),
			"Да" if unit.statuses.toughness_broken else "Нет"
		]

	var statuses_str := BattleInfoProvider.get_statuses_text(unit, battle_manager.allies)
	if statuses_str.strip_edges() != "":
		text += "\n[b]Действующие эффекты:[/b]\n" + statuses_str

	_admin_inspect_text.text = text

func _toggle_log() -> void:
	_log_expanded = not _log_expanded
	log_list.visible = _log_expanded
	if _log_expanded:
		btn_toggle_log.text = "📜 Лог боя ▼"
		log_panel.offset_top = -480.0
		log_panel.offset_right = 480.0
	else:
		btn_toggle_log.text = "📜 Лог боя ▲"
		log_panel.offset_top = -52.0
		log_panel.offset_right = 240.0

func _show_skill_tooltip(skill_type: String) -> void:
	var unit := battle_manager.current_unit
	if unit == null or not unit.is_ally:
		return
	_show_skill_tooltip_for_unit(unit, skill_type)

func _show_skill_tooltip_for_unit(unit: CombatUnit, skill_type: String) -> void:
	if _skill_tooltip_panel == null or _skill_tooltip_text == null:
		return
	var desc := BattleInfoProvider.get_single_skill_text(unit, skill_type)
	if desc.is_empty():
		return
	_skill_tooltip_text.text = _format_skills_bbcode(desc)
	_skill_tooltip_panel.show()

func _hide_skill_tooltip() -> void:
	if _skill_tooltip_panel != null and is_instance_valid(_skill_tooltip_panel):
		_skill_tooltip_panel.hide()

func _highlight_active_unit(unit: CombatUnit) -> void:
	if _highlighted_unit_panel != null and is_instance_valid(_highlighted_unit_panel):
		var prev_unit: CombatUnit = _highlighted_unit_panel.get_meta("unit", null) if _highlighted_unit_panel.has_meta("unit") else null
		if prev_unit != unit:
			_reset_active_unit_visual()
	else:
		_highlighted_unit_panel = null

	if unit == null or not _unit_panels.has(unit):
		return

	var panel = _unit_panels.get(unit, null)
	if panel == null or not is_instance_valid(panel) or not (panel is PanelContainer):
		return

	if panel.has_meta("resetting_visual"):
		panel.remove_meta("resetting_visual")

	_highlighted_unit_panel = panel
	_highlight_start_time = _card_anim_time
	panel.z_index = 10
	panel.pivot_offset = Vector2(panel.size.x * 0.5, panel.size.y)

	# Сбрасываем смещение дрейфа, если юнит переходит в активную фазу своего хода
	if panel.has_meta("drift_offset"):
		var drift: Vector2 = panel.get_meta("drift_offset", Vector2.ZERO)
		if drift != Vector2.ZERO:
			panel.position -= drift
		panel.set_meta("drift_offset", Vector2.ZERO)
	
	var tw := create_tween().set_parallel(true)
	tw.tween_property(panel, "scale", Vector2(1.08, 1.08), 0.25).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	if not panel.has_meta("damage_tween"):
		tw.tween_property(panel, "modulate", Color(1.25, 1.25, 1.25, 1.0), 0.25).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)

	var is_memosprite_card: bool = (unit is Memosprite) or (unit != null and (unit.id in ["rauni", "rauni_memosprite"] or bool(unit.get_meta("is_rauni", false)) or bool(unit.get_meta("is_memosprite", false))))
	var lift_y: float = -20.0 if is_memosprite_card else -12.0
	panel.set_meta("turn_lift_offset", lift_y)
	tw.tween_property(panel, "position:y", panel.position.y + lift_y, 0.25).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)

	var active_border := panel.get_node_or_null("ActiveTurnBorder") as Control
	if active_border != null:
		active_border.show()
		tw.tween_property(active_border, "modulate:a", 1.0, 0.25).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)

	# Во время хода союзника карточки других союзников немного уменьшаются (~0.92)
	if unit != null and unit.is_ally and battle_manager != null:
		for ally in battle_manager.allies:
			if ally != null and ally != unit and _unit_panels.has(ally):
				var p_other = _unit_panels.get(ally, null)
				if p_other != null and is_instance_valid(p_other):
					p_other.pivot_offset = Vector2(p_other.size.x * 0.5, p_other.size.y)
					var tw_other := create_tween()
					tw_other.tween_property(p_other, "scale", Vector2(0.92, 0.92), 0.25).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)

func _reset_active_unit_visual(only_for_unit: CombatUnit = null) -> void:
	if _highlighted_unit_panel == null or not is_instance_valid(_highlighted_unit_panel):
		_highlighted_unit_panel = null
		return

	var p = _highlighted_unit_panel
	var unit: CombatUnit = p.get_meta("unit", null) if p.has_meta("unit") else null
	if only_for_unit != null and unit != null and unit != only_for_unit:
		return

	_highlighted_unit_panel = null
	if p == null or not is_instance_valid(p):
		return
	p.z_index = 0
	p.set_meta("resetting_visual", true)
	
	var target_mod := _get_unit_base_modulate(unit) if unit != null else Color.WHITE
	
	var tw := create_tween().set_parallel(true)
	tw.tween_property(p, "scale", Vector2.ONE, 0.2).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	tw.tween_property(p, "rotation", 0.0, 0.2).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	if p.has_meta("turn_lift_offset"):
		var lift_y: float = float(p.get_meta("turn_lift_offset", 0.0))
		p.remove_meta("turn_lift_offset")
		tw.tween_property(p, "position:y", p.position.y - lift_y, 0.20).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	if not p.has_meta("damage_tween"):
		tw.tween_property(p, "modulate", target_mod, 0.2).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)

	var prev_border := p.get_node_or_null("ActiveTurnBorder") as Control
	if prev_border != null:
		tw.tween_property(prev_border, "modulate:a", 0.0, 0.2).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
		tw.finished.connect(func():
			if is_instance_valid(prev_border):
				prev_border.hide()
		)

	tw.finished.connect(func():
		if is_instance_valid(p):
			p.remove_meta("resetting_visual")
			p.rotation = 0.0
	)

	# Восстанавливаем масштаб остальных союзников до стандартного (1.0)
	if battle_manager != null:
		for ally in battle_manager.allies:
			if ally != null and _unit_panels.has(ally):
				var p_ally = _unit_panels.get(ally, null)
				if p_ally != null and is_instance_valid(p_ally) and not p_ally.has_meta("resetting_visual"):
					p_ally.pivot_offset = Vector2(p_ally.size.x * 0.5, p_ally.size.y)
					var tw_res := create_tween()
					tw_res.tween_property(p_ally, "scale", Vector2.ONE, 0.2).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)

func _highlight_active_ally(unit: CombatUnit) -> void:
	if unit == null:
		return
	_highlight_active_unit(unit)

func _reset_active_ally_visual() -> void:
	_reset_active_unit_visual()

func _on_enemies_container_sort_children() -> void:
	if not is_instance_valid(enemies_container):
		return
	for child in enemies_container.get_children():
		if child is Control and child.has_meta("drift_offset"):
			child.set_meta("drift_offset", Vector2.ZERO)

func _update_card_idle_dynamics(delta: float) -> void:
	var t: float = _card_anim_time

	# --- 1. АКТИВНЫЙ СОЮЗНИК ВО ВРЕМЯ ХОДА: очень плавное покачивание (метроном) ---
	if _highlighted_unit_panel != null and is_instance_valid(_highlighted_unit_panel):
		var active_unit: CombatUnit = _highlighted_unit_panel.get_meta("unit", null)
		if active_unit != null and active_unit.is_alive() and active_unit.is_ally:
			var time_since_hl: float = maxf(0.0, t - _highlight_start_time)
			var sway_weight: float = clampf(time_since_hl / 0.30, 0.0, 1.0)
			
			_highlighted_unit_panel.pivot_offset = Vector2(
				_highlighted_unit_panel.size.x * 0.5,
				_highlighted_unit_panel.size.y
			)
			# Плавный наклон влево-вправо с точкой опоры внизу карточки (±1.25 градуса)
			var sway_rot: float = sin(t * 2.2) * deg_to_rad(1.25) * sway_weight
			_highlighted_unit_panel.rotation = sway_rot
			
			# Мягкое дыхание приподнятой карточки в такт покачиванию
			var sway_breath_y: float = 1.08 + sin(t * 2.2 + 0.5) * 0.012 * sway_weight
			var sway_breath_x: float = 1.08 - sin(t * 2.2 + 0.5) * 0.006 * sway_weight
			_highlighted_unit_panel.scale = Vector2(sway_breath_x, sway_breath_y)

	# --- 2. ВРАГИ ВНЕ ИХ ХОДА: парение по экрану, дыхание (увеличение / уменьшение) ---
	if is_instance_valid(enemies_container) and battle_manager != null:
		var enemies_count: int = battle_manager.enemies.size()
		for i in range(enemies_count):
			var enemy: CombatUnit = battle_manager.enemies[i]
			if enemy == null or not _unit_panels.has(enemy):
				continue
			var p: PanelContainer = _unit_panels[enemy]
			if not is_instance_valid(p):
				continue
			
			# Если враг повержен — аккуратно убираем дрейф и оставляем карточку на месте
			if not enemy.is_alive():
				if p.has_meta("drift_offset"):
					var old_drift: Vector2 = p.get_meta("drift_offset", Vector2.ZERO)
					p.position -= old_drift
					p.remove_meta("drift_offset")
				p.rotation = lerpf(p.rotation, 0.0, delta * 6.0)
				p.scale = p.scale.lerp(Vector2.ONE, delta * 6.0)
				continue

			# ПРАВИЛО: Вельзевул во время боя ВСЕГДА находится посередине и не может быть сдвинута НИКАКИМ образом!
			if enemy.id == "velzebul_boss":
				if p.has_meta("drift_offset"):
					var old_drift: Vector2 = p.get_meta("drift_offset", Vector2.ZERO)
					p.position -= old_drift
					p.remove_meta("drift_offset")
				p.rotation = 0.0
				continue

			# Если сейчас активен ход этого врага или он возвращается из фокуса — пропускаем
			if p == _highlighted_unit_panel or p.has_meta("resetting_visual"):
				continue

			# Индивидуальная фаза колебаний для гармоничного несинхронного парения
			var phase: float = float(i) * 1.62 + float(enemy.id.hash() % 80) * 0.04
			
			# Пивот в центре карточки для дыхания от центра
			p.pivot_offset = p.size * 0.5
			
			# Плавное увеличение и уменьшение (период ~3.6с, амплитуда ±1.6%)
			var breath_wave: float = sin(t * 1.55 + phase)
			var breath_scale_x: float = 1.0 + breath_wave * 0.014
			var breath_scale_y: float = 1.0 + breath_wave * 0.018
			p.scale = Vector2(breath_scale_x, breath_scale_y)
			
			# Легчайший наклон карточки в такт плаванию (±0.8 градуса)
			var tilt: float = sin(t * 1.15 + phase * 1.2) * deg_to_rad(0.80)
			p.rotation = tilt
			
			# Парение по экрану (дрейф по Y на ±3.5px, микро-дрейф по X на ±1.8px)
			var drift_y: float = sin(t * 1.25 + phase) * 3.2 + sin(t * 2.1 + phase * 0.7) * 0.6
			var drift_x: float = cos(t * 0.90 + phase * 1.1) * 1.8
			var new_drift := Vector2(drift_x, drift_y)
			var old_drift: Vector2 = p.get_meta("drift_offset", Vector2.ZERO)
			
			p.position = p.position - old_drift + new_drift
			p.set_meta("drift_offset", new_drift)

	# --- 3. СОЮЗНИКИ ВНЕ ИХ ХОДА: микро-дыхание жизни без сдвига позиций ---
	if battle_manager != null and is_instance_valid(allies_container):
		var active_unit: CombatUnit = _highlighted_unit_panel.get_meta("unit", null) if (_highlighted_unit_panel != null and is_instance_valid(_highlighted_unit_panel)) else null
		var has_active_ally: bool = active_unit != null and active_unit.is_alive() and active_unit.is_ally
		var allies_count: int = battle_manager.allies.size()
		for i in range(allies_count):
			var ally: CombatUnit = battle_manager.allies[i]
			if ally == null or not _unit_panels.has(ally):
				continue
			var p: PanelContainer = _unit_panels[ally]
			if not is_instance_valid(p):
				continue
			
			if p == _highlighted_unit_panel or p.has_meta("resetting_visual"):
				continue
				
			if not ally.is_alive():
				p.scale = p.scale.lerp(Vector2.ONE, delta * 6.0)
				p.rotation = 0.0
				continue

			var a_phase: float = float(i) * 1.75 + float(ally.id.hash() % 60) * 0.03
			p.pivot_offset = Vector2(p.size.x * 0.5, p.size.y)
			p.rotation = 0.0
			var ally_breath_y: float = 1.0 + sin(t * 1.4 + a_phase) * 0.007
			var target_base_scale: float = 0.92 if has_active_ally else 1.0
			var target_scale := Vector2(target_base_scale, target_base_scale * ally_breath_y)
			p.scale = p.scale.lerp(target_scale, delta * 8.0)

		# Духи памяти вне хода
		if "memosprites" in battle_manager and battle_manager.memosprites != null:
			for sprite in battle_manager.memosprites:
				if sprite != null and sprite.is_alive() and _unit_panels.has(sprite):
					var p_spr: PanelContainer = _unit_panels[sprite]
					if is_instance_valid(p_spr) and p_spr != _highlighted_unit_panel and not p_spr.has_meta("resetting_visual"):
						var m_phase: float = float(sprite.id.hash() % 70) * 0.04
						p_spr.pivot_offset = Vector2(p_spr.size.x * 0.5, p_spr.size.y)
						p_spr.rotation = 0.0
						var sprite_target_base: float = 0.92 if has_active_ally else 1.0
						var sprite_breath: float = 1.0 + sin(t * 1.6 + m_phase) * 0.009
						p_spr.scale = p_spr.scale.lerp(Vector2(sprite_target_base, sprite_target_base * sprite_breath), delta * 8.0)

func _draw_target_reticle(reticle: Control, unit: CombatUnit) -> void:
	if not _selecting_target or unit == null or not unit.is_alive():
		return
	
	if _target_mode in ["team_heal_q", "team_support_e"]:
		if not unit.is_ally:
			return
		var center := reticle.size * 0.5
		var radius_ally: float = minf(reticle.size.x, reticle.size.y) * 0.42
		var heal_mint := Color(0.35, 0.92, 0.72, 0.85)
		var heal_inner := Color(0.60, 0.98, 0.82, 0.45)
		reticle.draw_arc(center, radius_ally, 0.0, TAU, 48, heal_mint, 2.0, true)
		reticle.draw_arc(center, radius_ally - 4.0, 0.0, TAU, 36, heal_inner, 1.0, true)
		reticle.draw_circle(center, 3.0, heal_mint)
		return

	var is_group := _target_mode.begins_with("group_") and not unit.is_ally
	var is_multi: bool = (unit in _multi_targets)
	var is_primary: bool = ((unit == _selected_target_unit) or is_multi) and not is_group
	var secondaries := _get_affected_secondary_targets(_selected_target_unit)
	var is_secondary: bool = (unit in secondaries) or is_group
	
	if not is_primary and not is_secondary:
		return

	# Плавная переливающаяся голубая обводка вокруг карточки цели
	var t: float = float(Time.get_ticks_msec()) * 0.003
	var wave: float = (sin(t) + 1.0) * 0.5
	var border_alpha: float = lerpf(0.55, 0.95, wave) if is_primary else lerpf(0.40, 0.75, wave)
	var border_color := Color(0.40, 0.78, 1.0, border_alpha)
	
	if _target_border_style == null:
		_target_border_style = StyleBoxFlat.new()
		_target_border_style.draw_center = false
		_target_border_style.set_border_width_all(2)
		_target_border_style.set_corner_radius_all(8)
	
	_target_border_style.border_color = border_color
	reticle.draw_style_box(_target_border_style, Rect2(Vector2.ZERO, reticle.size))
		
	var center := reticle.size * 0.5
	if is_primary:
		var radius: float = minf(reticle.size.x, reticle.size.y) * 0.42
		var pastel_blue := Color(0.55, 0.78, 0.98, 0.85)
		var pastel_inner := Color(0.75, 0.90, 1.0, 0.45)
		reticle.draw_arc(center, radius, 0.0, TAU, 64, pastel_blue, 3.0, true)
		reticle.draw_arc(center, radius - 5.0, 0.0, TAU, 48, pastel_inner, 1.5, true)
		var tick_len: float = 8.0
		reticle.draw_line(Vector2(center.x - radius - tick_len, center.y), Vector2(center.x - radius + tick_len, center.y), pastel_blue, 2.0)
		reticle.draw_line(Vector2(center.x + radius - tick_len, center.y), Vector2(center.x + radius + tick_len, center.y), pastel_blue, 2.0)
		reticle.draw_line(Vector2(center.x, center.y - radius - tick_len), Vector2(center.x, center.y - radius + tick_len), pastel_blue, 2.0)
		reticle.draw_line(Vector2(center.x, center.y + radius - tick_len), Vector2(center.x, center.y + radius + tick_len), pastel_blue, 2.0)
		reticle.draw_circle(center, 3.5, pastel_blue)
	elif is_secondary:
		var radius_sec: float = minf(reticle.size.x, reticle.size.y) * 0.28
		var col_sec: Color = Color(0.55, 0.82, 1.0, 0.85) if unit.is_ally else Color(1.0, 0.72, 0.45, 0.80)
		var col_sec_inner: Color = Color(0.75, 0.90, 1.0, 0.45) if unit.is_ally else Color(1.0, 0.85, 0.65, 0.40)
		reticle.draw_arc(center, radius_sec, 0.0, TAU, 48, col_sec, 2.0, true)
		reticle.draw_arc(center, radius_sec - 3.5, 0.0, TAU, 36, col_sec_inner, 1.0, true)
		reticle.draw_circle(center, 2.5, col_sec)

func _draw_tgh_preview(tgh_bar: ProgressBar, unit: CombatUnit) -> void:
	if EmpyreanSpiritDotsevaBoss.is_toughness_locked(unit):
		var b_sz := tgh_bar.size
		if b_sz.x > 4.0 and b_sz.y > 2.0:
			tgh_bar.draw_rect(Rect2(Vector2.ZERO, b_sz), Color(0.18, 0.19, 0.22, 0.55))
			var stripe_col := Color(0.68, 0.70, 0.75, 0.82)
			var step_x: float = 8.0
			var x: float = -b_sz.y
			while x < b_sz.x + b_sz.y:
				var p1 := Vector2(clampf(x, 0.0, b_sz.x), b_sz.y if x >= 0.0 else b_sz.y + x)
				var p2 := Vector2(clampf(x + b_sz.y, 0.0, b_sz.x), 0.0 if (x + b_sz.y) <= b_sz.x else (x + b_sz.y - b_sz.x))
				tgh_bar.draw_line(p1, p2, stripe_col, 2.0, true)
				x += step_x
			tgh_bar.draw_rect(Rect2(Vector2.ZERO, b_sz), Color(0.55, 0.57, 0.62, 0.90), false, 1.5)
		return
	if not unit.has_meta("projected_tgh_reduction") or unit.max_toughness <= 0.0:
		return
	var reduction: float = float(unit.get_meta("projected_tgh_reduction"))
	if reduction <= 0.0 or unit.toughness <= 0.0:
		return

	var bar_size := tgh_bar.size
	var cur_ratio := clampf(unit.toughness / unit.max_toughness, 0.0, 1.0)
	var new_tgh := maxf(unit.toughness - reduction, 0.0)
	var new_ratio := clampf(new_tgh / unit.max_toughness, 0.0, 1.0)

	var start_x := new_ratio * bar_size.x
	var width := (cur_ratio - new_ratio) * bar_size.x
	if width > 0.0:
		var rect := Rect2(start_x, 0.0, width, bar_size.y)
		tgh_bar.draw_rect(rect, Color(1.0, 0.55, 0.15, 0.95))

func _draw_exo_tgh_preview(exo_bar: ProgressBar, unit: CombatUnit) -> void:
	if not unit.has_meta("projected_tgh_reduction"):
		return
	var exo_cur: float = float(unit.get_meta("exo_toughness", 0.0))
	var exo_max: float = float(unit.get_meta("exo_max_toughness", 0.0))
	if exo_cur <= 0.0 or exo_max <= 0.0 or unit.toughness > 0.0:
		return
	var reduction: float = float(unit.get_meta("projected_tgh_reduction"))
	if reduction <= 0.0:
		return
	var bar_size := exo_bar.size
	var cur_ratio := clampf(exo_cur / exo_max, 0.0, 1.0)
	var new_exo := maxf(exo_cur - reduction, 0.0)
	var new_ratio := clampf(new_exo / exo_max, 0.0, 1.0)
	var start_x := new_ratio * bar_size.x
	var width := (cur_ratio - new_ratio) * bar_size.x
	if width > 0.0:
		exo_bar.draw_rect(Rect2(start_x, 0.0, width, bar_size.y), Color(1.0, 0.85, 0.25, 0.95))

func _get_current_attacker_element() -> int:
	var active := battle_manager.current_unit
	if active == null:
		return -1
	if active.has_meta("current_attack_element"):
		return int(active.get_meta("current_attack_element"))
	if active.id == "lenskaya_antimatter":
		var stance: String = String(active.get_meta("lenskaya_am_stance", "none"))
		if stance == "keeper":
			return CombatConstants.Element.ICE
		elif stance == "warrior":
			return CombatConstants.Element.FIRE
		elif _target_mode == "ult":
			return CombatConstants.Element.QUANTUM
		elif active.eidolon >= 6:
			return CombatConstants.Element.QUANTUM
		else:
			return CombatConstants.Element.PHYSICAL
	return active.element

func _update_targeting_visuals() -> void:
	var attacker_elem := _get_current_attacker_element()
	var is_enemy_targeting := _selecting_target and not _targeting_allies and not (_target_mode in ["team_heal_q", "team_support_e"])
	var is_selecting := is_enemy_targeting and attacker_elem != -1
	var secondaries: Array[CombatUnit] = _get_affected_secondary_targets(_selected_target_unit) if is_enemy_targeting else ([] as Array[CombatUnit])
	var is_group := _target_mode.begins_with("group_") and is_enemy_targeting

	for unit in _unit_panels:
		var p: PanelContainer = _unit_panels[unit]
		var vbox: VBoxContainer = p.get_child(0)

		# 1. Обновляем прицел
		var reticle: Control = p.get_node_or_null("TargetReticle")
		if reticle:
			reticle.queue_redraw()

		# 2. Подсветка подходящих уязвимостей
		if not unit.is_ally and vbox.has_node("WeaknessContainer"):
			var w_cont: HBoxContainer = vbox.get_node("WeaknessContainer")
			for w_node in w_cont.get_children():
				if w_node is Label and w_node.has_meta("elem"):
					var w_elem: int = int(w_node.get_meta("elem"))
					if is_selecting and w_elem == attacker_elem:
						w_node.modulate = Color(1.8, 1.8, 1.8, 1.0)
						w_node.scale = Vector2(1.25, 1.25)
						w_node.pivot_offset = w_node.size * 0.5
					elif is_selecting:
						w_node.modulate = Color(0.65, 0.65, 0.65, 0.5)
						w_node.scale = Vector2.ONE
					else:
						w_node.modulate = Color.WHITE
						w_node.scale = Vector2.ONE

		# 3. Прогнозирование среза стойкости на полоске TghBar
		if not unit.is_ally and vbox.has_node("TghBar"):
			var tgh_bar: ProgressBar = vbox.get_node("TghBar")
			var will_take_tgh_dmg := false
			var mult := 1.0
			var is_tgh_locked := EmpyreanSpiritDotsevaBoss.is_toughness_locked(unit)
			var has_exo: bool = not is_tgh_locked and unit.toughness <= 0.0 and float(unit.get_meta("exo_toughness", 0.0)) > 0.0
			var cur_atk_u := battle_manager.current_unit
			var mus_ignores := cur_atk_u != null and cur_atk_u.id == "musienko_light_devourer" and (MusienkoLightDevourerAbilities.is_zone_active(cur_atk_u) or _target_mode == "skill_e")
			if not is_tgh_locked and is_selecting and unit.is_alive() and ((not unit.statuses.toughness_broken and unit.toughness > 0.0) or has_exo):
				var is_target: bool = (unit == _selected_target_unit)
				var is_sec: bool = (unit in secondaries) or is_group
				if (is_target or is_sec) and (has_exo or mus_ignores or CombatConstants.element_matches_weakness(attacker_elem, unit.weaknesses)):
					will_take_tgh_dmg = true
					if is_sec and not is_group and not (_target_mode == "ult" and cur_atk_u and cur_atk_u.id == KaoriAbilities.ID):
						mult = 0.5
					else:
						mult = 1.0

			if will_take_tgh_dmg:
				var attacker := cur_atk_u
				var eff: float = (1.0 + attacker.stats.weakness_efficiency) if attacker else 1.0
				var zone_mult: float = 1.0
				var reduction: float = ToughnessSystem.BASE_TGH_REDUCTION * eff * mult * zone_mult
				unit.set_meta("projected_tgh_reduction", reduction)
			else:
				unit.remove_meta("projected_tgh_reduction")
			tgh_bar.queue_redraw()
			if vbox.has_node("ExoTghBar"):
				vbox.get_node("ExoTghBar").queue_redraw()

func _update_targeting_reticles() -> void:
	_update_targeting_visuals()

func _get_affected_secondary_targets(primary: CombatUnit) -> Array[CombatUnit]:
	var secondaries: Array[CombatUnit] = []
	if primary == null or not primary.is_alive():
		return secondaries
	var active := battle_manager.current_unit
	if active == null:
		return secondaries
	
	if primary.is_ally:
		if active.id == "jeff" and _target_mode == "skill":
			for adj in battle_manager.get_adjacent_allies(primary):
				if adj != primary and adj.is_alive():
					secondaries.append(adj)
		elif _target_mode == "ult":
			if active.id == "sara_admin":
				for a in battle_manager.allies:
					if a != null and a.is_alive() and a != primary:
						if "console" in FactionSystem.get_unit_factions(a.id):
							secondaries.append(a)
			elif active.id in ["sara", "danill", "milena", "dasha", "dasha_admin"]:
				for a in battle_manager.allies:
					if a != null and a.is_alive() and a != primary:
						secondaries.append(a)
		return secondaries
	
	var is_blast: bool = false
	var is_aoe: bool = false
	
	match _target_mode:
		"ego_reality":
			is_blast = true
		"basic":
			if active.id == "lenskaya" and int(active.get_meta("lenskaya_stinger_turns", 0)) > 0:
				is_blast = true
			elif active.id == "dasha" and bool(active.get_meta("circle_dance", false)):
				is_blast = true
			elif active.id == "musienko" and active.has_meta("musienko_annihilation_active"):
				is_blast = true
			# Ленская ЯА: обычная базовая — одиночная атака
			# Сёдзи ЛО: обычная базовая — одиночная атака
		"enhanced_basic":
			if active.id == "lenskaya" and int(active.get_meta("lenskaya_stinger_turns", 0)) > 0:
				is_blast = true
			elif active.id == "joan_spirit":
				is_blast = true
			elif active.id == "shoji_swan":
				is_blast = true
			elif active.id == "musienko_light_devourer":
				is_blast = true
			elif active.id == "lenskaya_antimatter":
				var stance: String = String(active.get_meta("lenskaya_am_stance", "none"))
				if stance == "none":
					is_blast = true
		"skill":
			if active.id == ArseniyAbilities.ID:
				is_blast = true
			elif active.id == "naama":
				is_blast = true
			elif active.id == "lenskaya":
				var in_stinger: bool = int(active.get_meta("lenskaya_stinger_turns", 0)) > 0
				if in_stinger:
					is_blast = true
				else:
					is_aoe = true
			elif active.id == "isaac":
				is_aoe = true
			elif active.id == "keloist":
				is_aoe = true
			elif active.id == "valramors" and active.eidolon >= 6:
				is_aoe = true
			elif active.id == "isaac_admin":
				is_blast = true
			elif active.id == "shoji_swan":
				var stance: String = String(active.get_meta("shoji_swan_stance", "virus"))
				if stance == "virus":
					is_blast = true
				else:
					is_aoe = true
			elif active.id == "shoji" or active.id == ShojiAbilities.ID:
				is_blast = true
			elif active.id == "dasha":
				is_blast = true
			elif active.id == "vika":
				is_blast = true
			elif active.id == "mikhail":
				is_blast = true
			elif active.id == "dotseva":
				var in_fog: bool = int(active.get_meta("dotseva_fog_turns", 0)) > 0
				if in_fog:
					is_aoe = true
				else:
					is_blast = true
			elif active.id == "dotseva_crimson_tears":
				var zone_active: bool = bool(active.get_meta("doceva_tears_zone_active", false))
				if zone_active:
					is_blast = true
				else:
					is_aoe = true
			elif active.id == "lenskaya_antimatter":
				var stance: String = String(active.get_meta("lenskaya_am_stance", "none"))
				if stance == "none":
					is_blast = true
				elif stance == "warrior":
					var in_inv: bool = bool(active.get_meta("lenskaya_am_in_inverted", false))
					if in_inv:
						is_aoe = true
					else:
						is_blast = true
		"skill_e":
			if active.id == "lenskaya":
				is_blast = true
			elif active.id == "velzebul" and bool(active.get_meta("velzebul_e_enhanced", false)):
				is_blast = true
			elif active.id == "jeff":
				is_blast = true
			elif active.id == "isaac":
				is_blast = true
			elif active.id == "isaac_admin":
				is_blast = true
			elif active.id == "musienko_light_devourer":
				is_blast = true
		"ult":
			# Обычный Арсений — одиночная ульта!
			if active.id == "arseniy_admin":
				is_blast = true
			elif active.id in ["marina", "shoji", "naama", "sanguinia", "velzebul", "rimes_ascension", "dotseva_crimson_tears"]:
				is_aoe = true
			elif active.id == "musienko":
				is_blast = true
			elif active.id == "valramors":
				is_blast = true
			elif active.id == "shoji_swan":
				is_blast = true
			elif active.id == "vika":
				is_blast = true
			elif active.id == "katarina":
				if active.eidolon >= 2:
					is_aoe = true
				else:
					is_blast = true
			elif active.id == "lenskaya_antimatter":
				if active.eidolon >= 4:
					is_aoe = true
			elif active.id == "danil_light_devourer":
				is_aoe = true
				
	if is_aoe:
		for e in battle_manager.get_living_enemies():
			if e != primary:
				secondaries.append(e)
	elif is_blast:
		for adj in battle_manager.get_adjacent_enemies(primary):
			if adj != primary and adj.is_alive():
				secondaries.append(adj)
				
	return secondaries

func _cycle_target(dir: int) -> void:
	if not _selecting_target:
		return
	var dyad_u_check := battle_manager.get_dyad_unit() if battle_manager.has_method("get_dyad_unit") else null
	if dyad_u_check != null and bool(dyad_u_check.get_meta("dyad_in_interactive_ult", false)):
		return
	if battle_manager.current_unit != null and bool(battle_manager.current_unit.get_meta("dyad_in_interactive_ult", false)):
		return
	if _target_mode == "ult" and battle_manager.current_unit != null and battle_manager.current_unit.id == "lenskaya_admin":
		return
	if _target_mode == "skill_e" and battle_manager.current_unit != null and battle_manager.current_unit.id == "matvey_admin":
		return
	var valid_targets: Array[CombatUnit] = []
	for u in _unit_panels:
		if u.is_alive():
			var p: PanelContainer = _unit_panels[u]
			var vbox: VBoxContainer = p.get_child(0)
			var btn: Button = vbox.get_node_or_null("TargetButton")
			if btn and btn.visible:
				valid_targets.append(u)
				
	if valid_targets.is_empty():
		return

	# Сортируем цели строго слева направо по их расположению на экране
	valid_targets.sort_custom(func(a: CombatUnit, b: CombatUnit) -> bool:
		var pa: PanelContainer = _unit_panels.get(a, null)
		var pb: PanelContainer = _unit_panels.get(b, null)
		if pa != null and pb != null:
			if pa.get_parent() == pb.get_parent():
				return pa.get_index() < pb.get_index()
			return pa.global_position.x < pb.global_position.x
		return false
	)
		
	var cur_idx := valid_targets.find(_selected_target_unit)
	if cur_idx == -1:
		_selected_target_unit = valid_targets[0]
	else:
		var next_idx := (cur_idx + dir) % valid_targets.size()
		if next_idx < 0:
			next_idx += valid_targets.size()
		_selected_target_unit = valid_targets[next_idx]
		
	_update_targeting_visuals()

func _handle_ult_hotkey(ally_index: int) -> void:
	if ally_index < 0 or ally_index >= battle_manager.allies.size():
		return
	var target_ally := battle_manager.allies[ally_index]
	if target_ally == null or not target_ally.is_alive():
		return

	# Повторное нажатие горячей клавиши подтверждает ульту на выбранной цели
	if _selecting_target and _target_mode == "ult" and battle_manager.current_unit == target_ally and _selected_target_unit != null:
		_on_target_pressed(_selected_target_unit, _selected_target_unit.is_ally)
		return

	if _unit_panels.has(target_ally):
		var p: PanelContainer = _unit_panels[target_ally]
		var vbox: VBoxContainer = p.get_child(0)
		var ult_btn: Button = vbox.get_node_or_null("UltButtonOnCard")
		if ult_btn and not ult_btn.disabled:
			ult_btn.emit_signal("pressed")

func _unhandled_input(event: InputEvent) -> void:
	if not (event is InputEventKey):
		return
	var key_event := event as InputEventKey
	if not key_event.pressed or key_event.echo:
		return
		
	if inspect_overlay.visible or _admin_open:
		return
		
	match key_event.keycode:
		KEY_W:
			if _selecting_target and (_target_mode == "group_basic" or _target_mode == "group_enhanced_basic"):
				_confirm_group_action()
			elif _selecting_target and _target_mode == "ego_reality" and _selected_target_unit != null:
				_on_target_pressed(_selected_target_unit, false)
			elif _selecting_target and (_target_mode == "basic" or _target_mode == "enhanced_basic") and _selected_target_unit != null:
				_on_target_pressed(_selected_target_unit, _selected_target_unit.is_ally)
			elif btn_enhanced_basic.is_visible_in_tree() and not btn_enhanced_basic.disabled:
				btn_enhanced_basic.emit_signal("pressed")
			elif btn_basic.is_visible_in_tree() and not btn_basic.disabled:
				btn_basic.emit_signal("pressed")
		KEY_Q:
			if _selecting_target and _target_mode == "team_heal_q":
				_confirm_team_heal_action()
			elif _selecting_target and _target_mode == "ego_reality" and _selected_target_unit != null:
				_on_target_pressed(_selected_target_unit, false)
			elif _selecting_target and _target_mode == "self_skill":
				_confirm_self_action()
			elif _selecting_target and _target_mode == "group_skill":
				_confirm_group_action()
			elif _selecting_target and _target_mode == "skill" and _selected_target_unit != null:
				_on_target_pressed(_selected_target_unit, _selected_target_unit.is_ally)
			elif btn_skill.is_visible_in_tree() and not btn_skill.disabled:
				btn_skill.emit_signal("pressed")
		KEY_E:
			if _selecting_target and _target_mode == "team_support_e":
				_confirm_team_support_e_action()
			elif _selecting_target and _target_mode == "ego_reality" and _selected_target_unit != null:
				_on_target_pressed(_selected_target_unit, false)
			elif _selecting_target and _target_mode == "self_skill_e":
				_confirm_self_action()
			elif _selecting_target and _target_mode == "group_skill_e":
				_confirm_group_action()
			elif _selecting_target and _target_mode == "skill_e" and _selected_target_unit != null:
				_on_target_pressed(_selected_target_unit, _selected_target_unit.is_ally)
			elif btn_skill_e.is_visible_in_tree() and not btn_skill_e.disabled:
				btn_skill_e.emit_signal("pressed")
		KEY_R:
			if _selecting_target and _target_mode == "ult" and _selected_target_unit != null:
				_on_target_pressed(_selected_target_unit, _selected_target_unit.is_ally)
			elif btn_ult.visible and not btn_ult.disabled:
				btn_ult.emit_signal("pressed")
			elif battle_manager.current_unit and battle_manager.current_unit.is_ally:
				_handle_ult_hotkey(battle_manager.allies.find(battle_manager.current_unit))
		KEY_1:
			_handle_ult_hotkey(0)
		KEY_2:
			_handle_ult_hotkey(1)
		KEY_3:
			_handle_ult_hotkey(2)
		KEY_4:
			_handle_ult_hotkey(3)
		KEY_A, KEY_LEFT:
			_cycle_target(-1)
		KEY_D, KEY_RIGHT:
			_cycle_target(1)
		KEY_ESCAPE:
			if _selecting_target and _target_mode != "ult":
				_selecting_target = false
				_target_mode = ""
				_set_target_buttons_visible(false, false)
				_multi_targets.clear()
				_selected_target_unit = null
				_update_targeting_visuals()
				_update_all_card_modulates(true)
		KEY_SPACE, KEY_ENTER, KEY_KP_ENTER:
			if _selecting_target:
				if _target_mode == "team_heal_q":
					_confirm_team_heal_action()
				elif _target_mode == "team_support_e":
					_confirm_team_support_e_action()
				elif _target_mode == "ego_reality" and _selected_target_unit != null:
					_on_target_pressed(_selected_target_unit, false)
				elif _target_mode == "ult" and ((battle_manager.active_ult_unit != null and battle_manager.active_ult_unit.id == "dyad") or (battle_manager.current_unit != null and battle_manager.current_unit.id == "dyad")):
					var dyad_u: CombatUnit = battle_manager.active_ult_unit if (battle_manager.active_ult_unit != null and battle_manager.active_ult_unit.id == "dyad") else battle_manager.current_unit
					var tgt: CombatUnit = dyad_u.get_meta("dyad_ult_target", _selected_target_unit)
					_handle_dyad_ult_target_press(dyad_u, tgt)
				elif _target_mode.begins_with("self_"):
					_confirm_self_action()
				elif _target_mode.begins_with("group_"):
					_confirm_group_action()
				elif _selected_target_unit != null:
					_on_target_pressed(_selected_target_unit, _selected_target_unit.is_ally)

# --- ХОР ЧЕЛОВЕЧЕСТВА (UI ПОДДЕРЖКИ) ---

func _ensure_beel_vfx() -> Control:
	if _beelzebub_devourer_vfx == null or not is_instance_valid(_beelzebub_devourer_vfx):
		_beelzebub_devourer_vfx = BeelzebubDevourerVFXScript.new()
		add_child(_beelzebub_devourer_vfx)
	return _beelzebub_devourer_vfx

func _ensure_jeff_greed_vfx():
	if _jeff_greed_boss_vfx == null or not is_instance_valid(_jeff_greed_boss_vfx):
		_jeff_greed_boss_vfx = JeffGreedBossVFXScript.new()
		add_child(_jeff_greed_boss_vfx)
	return _jeff_greed_boss_vfx

func _on_beel_satiety_changed(value: float, delta_change: float, active: bool) -> void:
	if not active:
		if _beelzebub_devourer_vfx != null and is_instance_valid(_beelzebub_devourer_vfx):
			_beelzebub_devourer_vfx.update_satiety(value, delta_change, false)
			_beelzebub_devourer_vfx.visible = false
		return
	var vfx := _ensure_beel_vfx()
	vfx.visible = true
	vfx.update_satiety(value, delta_change, active)

func _on_beel_satiety_zero_defeat() -> void:
	var vfx := _ensure_beel_vfx()
	vfx.play_jaws_devour_animation()

func _apply_custom_battle_background(path: String) -> void:
	if _battle_bg_texture_rect == null or not is_instance_valid(_battle_bg_texture_rect):
		_init_battle_background()
	if _battle_bg_texture_rect == null or not is_instance_valid(_battle_bg_texture_rect):
		return
	var tex: Texture2D = null
	if ResourceLoader.exists(path):
		tex = load(path) as Texture2D
	if tex == null:
		var abs_p: String = ProjectSettings.globalize_path(path)
		if FileAccess.file_exists(abs_p):
			var img := Image.new()
			if img.load(abs_p) == OK:
				tex = ImageTexture.create_from_image(img)
	if tex != null:
		_battle_bg_texture_rect.texture = tex
		_battle_bg_texture_rect.modulate = Color(0.72, 0.68, 0.78, 1.0)
		var bg_ov := get_node_or_null("Background/BattleBgDarkOverlay") as ColorRect
		if bg_ov != null:
			bg_ov.color = Color(0.01, 0.01, 0.04, 0.32)

func _start_beel_phase2_cinematic() -> void:
	_beel_p2_seq_active = true
	_beel_p2_elapsed_real = 0.0
	_beel_p2_unfrozen = false
	_beel_p2_prayer_revealed = false
	_beel_p2_prayer_filled = false
	_beel_p2_forced_fired = false
	_prev_moon_prayer_charges = 0
	_ensure_beel_vfx().start_phase2_blackout()
	_refresh_support_button()

func _update_beel_phase2_scripted_sequence(delta: float) -> void:
	if battle_manager == null or battle_manager.phase != battle_manager.Phase.RUNNING:
		_beel_p2_seq_active = false
		return
	var real_dt: float = delta / maxf(0.1, Engine.time_scale)
	_beel_p2_elapsed_real += real_dt

	# Привязка к реальной позиции песни nuit_blanche.mp3 (независимо от 1x / 2x скорости боя!)
	var song_t: float = _beel_p2_elapsed_real
	if _current_bgm_path == BGM_BEEL_DEVOURER_P2_PATH and is_instance_valid(_bgm_player) and _bgm_player.playing:
		var pos: float = _bgm_player.get_playback_position()
		if pos > 0.05:
			song_t = pos

	# 1) Спустя 3 секунды затемнения: меняем фон на velzebul_bg2, снимаем паузу боя и медленно проявляем экран за 4 сек
	if not _beel_p2_unfrozen and song_t >= 3.0:
		_beel_p2_unfrozen = true
		_apply_custom_battle_background(BEEL_BG_P2_PATH)
		_ensure_beel_vfx().reveal_phase2_blackout(4.0)
		battle_manager.unfreeze_beel_phase2_cinematic()
		for u in _unit_panels:
			_refresh_unit_panel(u)

	# 2) В начале 2 фазы Насыщение стремительно падает до 10% к 16-й секунде и фиксируется на 10%
	if not _beel_p2_forced_fired:
		if song_t < 16.0:
			var ratio: float = clampf(song_t / 16.0, 0.0, 1.0)
			var target_sat: float = lerpf(100.0, 10.0, ratio)
			battle_manager.set_beelzebub_satiety_scripted(target_sat)
		else:
			if absf(battle_manager.beel_satiety - 10.0) > 0.05:
				battle_manager.set_beelzebub_satiety_scripted(10.0)

	# 3) На 17-й секунде появляется кнопка Молитва Девы луны и за 1 сек (17..18с) заполняется до 16/16, оставаясь заблокированной
	if song_t >= 17.0 and not _beel_p2_forced_fired:
		if not _beel_p2_prayer_revealed:
			_beel_p2_prayer_revealed = true
			battle_manager.moon_prayer_scripted_hidden = false
			battle_manager.moon_prayer_scripted_locked = true
			_refresh_support_button()
		if not _beel_p2_prayer_filled:
			var fill_ratio: float = clampf((song_t - 17.0) / 1.0, 0.0, 1.0)
			var new_ch: int = clampi(int(round(fill_ratio * 16.0)), 0, 16)
			if new_ch != battle_manager.moon_prayer_charges:
				battle_manager.moon_prayer_charges = new_ch
				battle_manager.moon_prayer_charges_changed.emit(new_ch, true)
			if new_ch >= 16:
				_beel_p2_prayer_filled = true

	# 4) На 29-й секунде песни кнопка принудительно активируется (+50% Насыщения + вспышка + золотые блёстки + розово-золотой туман до конца боя)
	if not _beel_p2_forced_fired and song_t >= 29.0:
		_beel_p2_forced_fired = true
		_beel_p2_seq_active = false
		_beel_prayer_last_scripted = true
		battle_manager.activate_moon_maiden_prayer(true)
		_ensure_beel_vfx().enable_rose_gold_perimeter_mist()
		_beel_prayer_last_scripted = false

func _on_moon_prayer_charges_changed(charges: int, _unlocked: bool) -> void:
	var just_full: bool = (charges >= 16 and _prev_moon_prayer_charges < 16)
	_prev_moon_prayer_charges = charges
	_refresh_support_button()
	if just_full and is_instance_valid(btn_support_action) and support_panel.visible:
		_ensure_beel_vfx().play_button_charge_aura(btn_support_action)

func _on_moon_prayer_activated_ui() -> void:
	_prev_moon_prayer_charges = 0
	_ensure_beel_vfx().play_moon_prayer_vfx(btn_support_action, _beel_prayer_last_scripted)
	_refresh_support_button()
	_update_moon_maiden_hud()
	for u in _unit_panels:
		_refresh_unit_panel(u)

func _on_beel_sacrifice_requested(_boss: CombatUnit, candidates: Array) -> void:
	var typed: Array[CombatUnit] = []
	for c in candidates:
		if c is CombatUnit and c.is_alive():
			typed.append(c)
	_ensure_beel_vfx().show_sacrifice_modal(typed, func(chosen: CombatUnit):
		battle_manager.resolve_beelzebub_sacrifice(chosen)
		for u in _unit_panels:
			_refresh_unit_panel(u)
	)

func _on_btn_support_action_pressed() -> void:
	if battle_manager.moon_prayer_unlocked:
		if not battle_manager.moon_prayer_scripted_locked and battle_manager.moon_prayer_charges >= 16:
			battle_manager.activate_moon_maiden_prayer(false)
		return
	if battle_manager.chorus_charges < 12:
		return
	if _selecting_target and _target_mode == "chorus":
		_selecting_target = false
		_target_mode = ""
		_set_target_buttons_visible(false, false)
		return
	_selecting_target = true
	_target_mode = "chorus"
	_set_target_buttons_visible(false, true)
	_on_log("[Хор Человечества: Выберите союзника для наполнения силой!]")

func _on_chorus_charges_changed(_charges: int, _unlocked: bool) -> void:
	_refresh_support_button()

func _refresh_support_button() -> void:
	if not is_instance_valid(support_panel) or not is_instance_valid(btn_support_action):
		return
	if battle_manager.moon_prayer_unlocked:
		if battle_manager.moon_prayer_scripted_hidden:
			support_panel.visible = false
			return
		support_panel.visible = true
		var mp_locked: bool = battle_manager.moon_prayer_scripted_locked
		var mp_ready: bool = (battle_manager.moon_prayer_charges >= 16)
		btn_support_action.disabled = (not mp_ready) or mp_locked
		if mp_ready and mp_locked:
			btn_support_action.text = "🌙 МОЛИТВА ДЕВЫ ЛУНЫ 🔒\n[ОЖИДАНИЕ...]\n(16/16)"
			if _chorus_glow_tween == null or not _chorus_glow_tween.is_valid():
				_chorus_glow_tween = create_tween().set_loops()
				_chorus_glow_tween.tween_property(btn_support_action, "modulate", Color(1.6, 1.4, 1.5, 1.0), 0.5).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
				_chorus_glow_tween.tween_property(btn_support_action, "modulate", Color(1.1, 0.95, 1.05, 1.0), 0.5).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		elif mp_ready:
			btn_support_action.text = "🌙 МОЛИТВА ДЕВЫ ЛУНЫ 🌙\n[ГОТОВО К АКТИВАЦИИ]\n(16/16)"
			if _chorus_glow_tween == null or not _chorus_glow_tween.is_valid():
				_chorus_glow_tween = create_tween().set_loops()
				_chorus_glow_tween.tween_property(btn_support_action, "modulate", Color(1.2, 2.1, 2.5, 1.0), 0.5).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
				_chorus_glow_tween.tween_property(btn_support_action, "modulate", Color(0.85, 1.4, 2.0, 1.0), 0.5).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		else:
			if _chorus_glow_tween != null and _chorus_glow_tween.is_valid():
				_chorus_glow_tween.kill()
			btn_support_action.modulate = Color(0.90, 0.96, 1.0, 0.90)
			btn_support_action.text = "Помощь:\nМолитва Девы луны\n(%d/16)" % battle_manager.moon_prayer_charges
		return
	support_panel.visible = battle_manager.chorus_unlocked
	if not battle_manager.chorus_unlocked:
		if _chorus_glow_tween != null and _chorus_glow_tween.is_valid():
			_chorus_glow_tween.kill()
		return

	var is_ready: bool = (battle_manager.chorus_charges >= 12)
	btn_support_action.disabled = not is_ready
	
	if is_ready:
		btn_support_action.text = "✨ ХОР ЧЕЛОВЕЧЕСТВА ✨\n[ГОТОВО К АКТИВАЦИИ]\n(12/12)"
		if _chorus_glow_tween == null or not _chorus_glow_tween.is_valid():
			_chorus_glow_tween = create_tween().set_loops()
			_chorus_glow_tween.tween_property(btn_support_action, "modulate", Color(2.4, 1.9, 1.2, 1.0), 0.5).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
			_chorus_glow_tween.tween_property(btn_support_action, "modulate", Color(1.5, 0.8, 1.1, 1.0), 0.5).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	else:
		if _chorus_glow_tween != null and _chorus_glow_tween.is_valid():
			_chorus_glow_tween.kill()
		btn_support_action.modulate = Color(1.0, 1.0, 1.0, 0.85)
		btn_support_action.text = "Помощь:\nХор Человечества\n(%d/12)" % battle_manager.chorus_charges

func _execute_chorus_ui(chosen_ally: CombatUnit) -> void:
	if chosen_ally == null or not chosen_ally.is_alive():
		return

	# 1. Затемнение экрана на 60%
	if is_instance_valid(chorus_dark_overlay):
		chorus_dark_overlay.show()
		chorus_dark_overlay.modulate.a = 1.0

	# 2. Розово-золотой прожектор на карточке выбранного союзника
	var ally_panel: PanelContainer = _unit_panels.get(chosen_ally, null)
	var spotlight: Panel = null
	if ally_panel != null:
		spotlight = Panel.new()
		spotlight.mouse_filter = Control.MOUSE_FILTER_IGNORE
		spotlight.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		var spot_style := StyleBoxFlat.new()
		spot_style.bg_color = Color(0.95, 0.72, 0.80, 0.40) # Розово-золотое свечение
		spot_style.border_color = Color(0.98, 0.85, 0.75, 1.0) # Розово-золотая рамка
		spot_style.set_border_width_all(4)
		spot_style.set_corner_radius_all(10)
		spotlight.add_theme_stylebox_override("panel", spot_style)
		ally_panel.add_child(spotlight)

	# 3. Плавное затухание за 1.5 секунды
	var tw := create_tween()
	tw.set_parallel(true)
	if is_instance_valid(chorus_dark_overlay):
		tw.tween_property(chorus_dark_overlay, "modulate:a", 0.0, 1.5)
	if spotlight != null:
		tw.tween_property(spotlight, "modulate:a", 0.0, 1.5)
	tw.chain().tween_callback(func():
		if is_instance_valid(chorus_dark_overlay):
			chorus_dark_overlay.hide()
		if is_instance_valid(spotlight):
			spotlight.queue_free()
	)

	# 4. Активация механики в боевом менеджере
	battle_manager.activate_chorus_of_humanity(chosen_ally)
	_refresh_support_button()
	if battle_manager != null and battle_manager.battle_mode.begins_with("pure_fiction_"):
		_reconcile_enemy_panels()

	for u in _unit_panels:
		_refresh_unit_panel(u)

func _on_ultimate_started(unit: CombatUnit) -> void:
	if unit == null or battle_manager == null:
		return
	battle_manager.set_meta("is_playing_ult_cutin", true)
	_play_ultimate_cutin(unit)

func _spawn_ult_button_shockwave(unit: CombatUnit) -> void:
	if unit == null:
		return
	var target_pos := Vector2.ZERO
	var panel: PanelContainer = _unit_panels.get(unit, null)
	if panel != null and is_instance_valid(panel):
		var ult_btn: Button = panel.find_child("UltButtonOnCard", true, false)
		if ult_btn != null and is_instance_valid(ult_btn):
			target_pos = ult_btn.global_position + ult_btn.size * 0.5
		else:
			target_pos = panel.global_position + panel.size * 0.5
	else:
		target_pos = get_viewport_rect().size * 0.5

	var shockwave := Control.new()
	shockwave.name = "UltButtonShockwave"
	shockwave.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	shockwave.mouse_filter = Control.MOUSE_FILTER_IGNORE
	shockwave.z_index = 245
	add_child(shockwave)

	var elem_col: Color = CombatConstants.get_element_color(unit.element)
	var anim_data := {
		"radius": 15.0,
		"alpha": 1.0,
		"thickness": 4.5
	}
	shockwave.draw.connect(func():
		var r: float = anim_data.radius
		var a: float = anim_data.alpha
		var th: float = anim_data.thickness
		if a <= 0.001:
			return
		var col := elem_col
		col.a = a * 0.95
		var halo_col := elem_col
		halo_col.a = a * 0.40
		var inner_col := elem_col
		inner_col.a = a * 0.20
		shockwave.draw_circle(target_pos, r * 0.55, inner_col)
		shockwave.draw_arc(target_pos, r + 4.0, 0.0, TAU, 36, halo_col, th * 2.2, true)
		shockwave.draw_arc(target_pos, r, 0.0, TAU, 48, col, th, true)
		for i in range(8):
			var angle: float = (TAU / 8.0) * float(i)
			var spark_pos := target_pos + Vector2(cos(angle), sin(angle)) * (r * 1.18)
			var sp_col := elem_col
			sp_col.a = a * 0.85
			shockwave.draw_circle(spark_pos, 3.0 * a, sp_col)
	)

	var tw := create_tween()
	tw.tween_method(func(val: float):
		if not is_instance_valid(shockwave):
			return
		anim_data.radius = lerpf(15.0, 115.0, 1.0 - pow(1.0 - val, 2.0))
		anim_data.alpha = lerpf(1.0, 0.0, val * val)
		anim_data.thickness = lerpf(4.5, 1.0, 1.0 - pow(1.0 - val, 2.0))
		shockwave.queue_redraw()
	, 0.0, 1.0, 1.0)
	tw.chain().tween_callback(func():
		if is_instance_valid(shockwave):
			shockwave.queue_free()
	)

func _play_ultimate_cutin(unit: CombatUnit) -> void:
	if unit == null:
		if battle_manager != null:
			battle_manager.remove_meta("is_playing_ult_cutin")
		return

	# Контейнер верхнего уровня для кат-сцены вылета карточки
	var cutin_root := Control.new()
	cutin_root.name = "UltimateCutInRoot"
	cutin_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	cutin_root.mouse_filter = Control.MOUSE_FILTER_STOP
	cutin_root.z_index = 250
	add_child(cutin_root)

	# 1. Полноэкранное затемнение поля боя (на 80% — глубокий полупрозрачный темный фон)
	var dimmer := ColorRect.new()
	dimmer.name = "CutinDimmer"
	dimmer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dimmer.color = Color(0.0, 0.0, 0.0, 1.0)
	dimmer.modulate.a = 0.0
	dimmer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cutin_root.add_child(dimmer)

	var splash_tex: Texture2D = CharacterRegistry.get_character_splash(unit.id)
	var is_horizontal_splash: bool = (splash_tex != null and splash_tex.get_width() > splash_tex.get_height())

	var vp_size := get_viewport_rect().size
	# Размер: если у персонажа горизонтальный сплеш-арт — показываем его на весь экран (1200x675) как полноценный арт, а не карточку
	var card_w: float = minf(vp_size.x * 0.94, 1200.0) if is_horizontal_splash else 460.0
	var card_h: float = (card_w * (9.0 / 16.0)) if is_horizontal_splash else 660.0
	var card_size := Vector2(card_w, card_h)
	var center_pos := (vp_size - card_size) * 0.5

	# Контейнер отображения ультимейта в центре экрана
	var card := PanelContainer.new()
	card.name = "CutinCard"
	card.custom_minimum_size = card_size
	card.size = card_size
	card.pivot_offset = card_size * 0.5
	card.position = center_pos
	card.clip_contents = true

	var elem_col: Color = CombatConstants.get_element_color(unit.element)
	if is_horizontal_splash:
		# Для полного сплеш-арта убираем рамки карточки — чистое изображение
		var empty_sb := StyleBoxEmpty.new()
		card.add_theme_stylebox_override("panel", empty_sb)
	else:
		var card_sb := StyleBoxFlat.new()
		card_sb.bg_color = Color(0.05, 0.07, 0.10, 0.98)
		card_sb.border_color = elem_col
		card_sb.set_border_width_all(3)
		card_sb.set_corner_radius_all(18)
		card_sb.shadow_color = Color(elem_col.r, elem_col.g, elem_col.b, 0.55)
		card_sb.shadow_size = 32
		card_sb.shadow_offset = Vector2(0, 8)
		card.add_theme_stylebox_override("panel", card_sb)

	# Сплеш-арт персонажа (при наличии)
	if splash_tex != null:
		var splash_rect := TextureRect.new()
		splash_rect.name = "CutinSplashBG"
		splash_rect.texture = splash_tex
		splash_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		splash_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		splash_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		splash_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
		splash_rect.modulate = Color(1.0, 1.0, 1.0, 1.0)
		card.add_child(splash_rect)

		if not is_horizontal_splash:
			var splash_shadow := ColorRect.new()
			splash_shadow.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
			splash_shadow.color = Color(0.01, 0.02, 0.04, 0.35)
			splash_shadow.mouse_filter = Control.MOUSE_FILTER_IGNORE
			card.add_child(splash_shadow)
	else:
		var center_symbol := Label.new()
		center_symbol.text = CombatConstants.ELEMENT_SYMBOLS.get(unit.element, "✦")
		center_symbol.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		center_symbol.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		center_symbol.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		center_symbol.add_theme_font_size_override("font_size", 140)
		center_symbol.add_theme_color_override("font_color", Color(elem_col.r, elem_col.g, elem_col.b, 0.25))
		center_symbol.mouse_filter = Control.MOUSE_FILTER_IGNORE
		card.add_child(center_symbol)

	# Контейнер интерфейса внутри карточки
	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 24)
	margin.add_theme_constant_override("margin_right", 24)
	margin.add_theme_constant_override("margin_top", 20)
	margin.add_theme_constant_override("margin_bottom", 20)
	margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	card.add_child(margin)

	var vbox := VBoxContainer.new()
	vbox.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	vbox.add_theme_constant_override("separation", 8)
	vbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	margin.add_child(vbox)

	# Верхний бейдж "⚡ СВЕРХСПОСОБНОСТЬ"
	var top_badge := PanelContainer.new()
	var top_sb := StyleBoxFlat.new()
	top_sb.bg_color = Color(0.04, 0.06, 0.10, 0.65 if is_horizontal_splash else 0.92)
	top_sb.border_color = elem_col
	top_sb.set_border_width_all(0 if is_horizontal_splash else 1)
	top_sb.set_corner_radius_all(8)
	top_sb.set_content_margin_all(8)
	top_badge.add_theme_stylebox_override("panel", top_sb)
	if is_horizontal_splash:
		top_badge.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN

	var custom_action_title: String = String(unit.get_meta("custom_cutin_action_title", ""))
	var top_lbl := Label.new()
	top_lbl.text = ("🌙 " + custom_action_title.to_upper()) if custom_action_title != "" else "⚡ СВЕРХСПОСОБНОСТЬ"
	top_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	top_lbl.add_theme_font_size_override("font_size", 16 if is_horizontal_splash else 14)
	top_lbl.add_theme_color_override("font_color", Color(1.0, 0.90, 0.40))
	top_badge.add_child(top_lbl)
	vbox.add_child(top_badge)

	# Пружинный отступ
	var spacer := Control.new()
	spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	spacer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vbox.add_child(spacer)

	# Нижняя панель персонажа
	var bot_panel := PanelContainer.new()
	var bot_sb := StyleBoxFlat.new()
	bot_sb.bg_color = Color(0.03, 0.05, 0.08, 0.70 if is_horizontal_splash else 0.94)
	bot_sb.border_color = Color(elem_col.r, elem_col.g, elem_col.b, 0.60)
	bot_sb.set_border_width_all(0 if is_horizontal_splash else 1)
	bot_sb.set_corner_radius_all(12)
	bot_sb.set_content_margin_all(14 if is_horizontal_splash else 12)
	bot_panel.add_theme_stylebox_override("panel", bot_sb)
	if is_horizontal_splash:
		bot_panel.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
		bot_panel.custom_minimum_size = Vector2(360, 0)

	var bot_vbox := VBoxContainer.new()
	bot_vbox.add_theme_constant_override("separation", 4)
	bot_panel.add_child(bot_vbox)

	var char_data := CharacterRegistry.get_character(unit.id)
	var rarity: int = char_data.get("rarity", 4)
	var stars_lbl := Label.new()
	var star_str := ""
	for s in range(rarity):
		star_str += "★"
	stars_lbl.text = star_str
	stars_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER if not is_horizontal_splash else HORIZONTAL_ALIGNMENT_LEFT
	stars_lbl.add_theme_font_size_override("font_size", 18 if is_horizontal_splash else 16)
	stars_lbl.add_theme_color_override("font_color", Color(1.0, 0.82, 0.25) if rarity >= 5 else Color(0.75, 0.55, 0.95))
	bot_vbox.add_child(stars_lbl)

	var name_lbl := Label.new()
	if unit.id == "moon_maiden":
		name_lbl.text = "🌙 Дева луны"
	else:
		name_lbl.text = "%s %s" % [CombatConstants.ELEMENT_SYMBOLS.get(unit.element, "✦"), unit.display_name]
	name_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER if not is_horizontal_splash else HORIZONTAL_ALIGNMENT_LEFT
	name_lbl.add_theme_font_size_override("font_size", 28 if is_horizontal_splash else 22)
	name_lbl.add_theme_color_override("font_color", elem_col)
	bot_vbox.add_child(name_lbl)

	var path_lbl := Label.new()
	if unit.id == "moon_maiden":
		path_lbl.text = "Память • Ветер"
	else:
		var p_name: String = CharacterRegistry.get_path_name(unit.path)
		var e_name: String = CombatConstants.get_element_name(unit.element)
		path_lbl.text = "%s • %s" % [p_name, e_name] if p_name != "" else e_name
	path_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER if not is_horizontal_splash else HORIZONTAL_ALIGNMENT_LEFT
	path_lbl.add_theme_font_size_override("font_size", 14 if is_horizontal_splash else 13)
	path_lbl.add_theme_color_override("font_color", Color(0.85, 0.88, 0.95))
	bot_vbox.add_child(path_lbl)

	vbox.add_child(bot_panel)
	cutin_root.add_child(card)

	# Запуск звукового спецэффекта в начале анимации Сверхспособности
	if unit.is_ally:
		_play_ultimate_sfx()

	# Начальное состояние: сверху экрана крупный черный силуэт (scale 1.80)
	card.scale = Vector2(1.80, 1.80)
	card.position = Vector2(center_pos.x, center_pos.y - 50.0)
	card.modulate = Color(0.04, 0.04, 0.05, 0.0)

	var tw := create_tween()

	# 1. Экран темнеет на 94% (глубокое затемнение)
	tw.tween_property(dimmer, "modulate:a", 0.94, 0.17).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)

	# ФАЗА 1 (0.64с — ускорена на 15%):
	# Сверху экрана проявляется черный силуэт, удерживается черным 0.38с,
	# а затем в течение 0.26с плавно возвращает себе цвет к концу фазы.
	# В этот момент карточка уменьшается, подготавливаясь ко второй фазе.
	tw.parallel().tween_method(func(t: float):
		if not is_instance_valid(card):
			return
		var a: float = clampf(t / 0.07, 0.0, 1.0)
		var c_prog: float = clampf((t - 0.38) / 0.26, 0.0, 1.0)
		var c: float = lerpf(0.04, 1.0, c_prog)
		card.modulate = Color(c, c, c, a)
	, 0.0, 0.64, 0.64).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.parallel().tween_property(card, "scale", Vector2(1.08, 1.08), 0.64).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	tw.parallel().tween_property(card, "position:y", center_pos.y, 0.64).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)

	# ФАЗА 2 (0.60с — сокращена еще на 0.2с и ускорена на 15%):
	# Падение плавно замедляется на 80%. Карточка цветная и плывет 0.60 секунды.
	tw.chain().tween_property(card, "scale", Vector2(0.95, 0.95), 0.60).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tw.parallel().tween_property(card, "position:y", center_pos.y + 12.0, 0.60).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tw.parallel().tween_property(card, "rotation", deg_to_rad(0.8), 0.60).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)

	# ФАЗА 3 (0.38с — ускорена на 10% под конец):
	# Карточка плавно увеличивает скорость падения на 70%. Карточка растворяется, затемнение проходит.
	tw.chain().tween_property(card, "scale", Vector2(0.68, 0.68), 0.38).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.parallel().tween_property(card, "position:y", center_pos.y + 36.0, 0.38).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.parallel().tween_property(card, "modulate:a", 0.0, 0.34).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.parallel().tween_property(dimmer, "modulate:a", 0.0, 0.27).set_delay(0.10).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)

	# Завершение кат-сцены: очистка и передача управления (на выбор цели или исполнение)
	tw.chain().tween_callback(func():
		if is_instance_valid(cutin_root):
			cutin_root.queue_free()
		if battle_manager != null:
			battle_manager.remove_meta("is_playing_ult_cutin")
	)


func _show_temporary_top_banner(text: String, color: Color = Color(0.25, 0.95, 1.0)) -> void:
	var panel := PanelContainer.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.05, 0.08, 0.14, 0.88)
	sb.border_color = color
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(8)
	sb.content_margin_left = 24
	sb.content_margin_right = 24
	sb.content_margin_top = 10
	sb.content_margin_bottom = 10
	panel.add_theme_stylebox_override("panel", sb)
	var lbl := Label.new()
	lbl.text = text
	lbl.add_theme_font_size_override("font_size", 22)
	lbl.add_theme_color_override("font_color", color)
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	panel.add_child(lbl)
	panel.set_anchors_preset(Control.PRESET_CENTER_TOP)
	panel.position = Vector2(0, 48)
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(panel)
	panel.reset_size()
	panel.position.x = (size.x - panel.size.x) * 0.5
	var tw := create_tween()
	tw.tween_interval(0.75)
	tw.tween_property(panel, "modulate:a", 0.0, 0.25)
	tw.tween_callback(panel.queue_free)


func _on_sara_rimes_copy_requested(rimes_u: CombatUnit) -> void:
	if rimes_u == null or not rimes_u.is_alive():
		return
	set_meta("pending_sara_rimes_unit", rimes_u)
	_target_mode = "sara_rimes_copy"
	_selecting_target = true
	_set_target_buttons_visible(false, true)
	for _u in _unit_panels:
		var _p: PanelContainer = _unit_panels[_u]
		var _btn: Button = _p.get_child(0).get_node_or_null("TargetButton")
		if _btn:
			_btn.visible = (_u.is_ally and _u.is_alive() and not (_u is Memosprite) and _u != rimes_u)
	_selected_target_unit = null
	for _a in battle_manager.allies:
		if _a != null and _a.is_alive() and _a != rimes_u and not (_a is Memosprite):
			_selected_target_unit = _a
			break
	_update_targeting_visuals()
	_on_log("[Выберите союзника для создания его Резервной копии]")
