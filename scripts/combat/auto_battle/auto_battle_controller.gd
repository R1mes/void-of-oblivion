# scripts/combat/auto_battle/auto_battle_controller.gd
class_name AutoBattleController
extends Node

const AutoBattleAIScript = preload("res://scripts/combat/auto_battle/auto_battle_ai.gd")

const FAST_POLL_SEC: float = 0.12
const THINK_DELAY_1X_SEC: float = 1.20

var _battle: Control = null
var _btn_auto: Button = null
var _timer: Timer = null
var _busy: bool = false

# Таймер «размышления» на скорости 1x (1.2 сек над каждым ходом/ультой персонажа)
var _think_unit: CombatUnit = null
var _think_elapsed: float = 0.0

# Сторожевой счётчик (Watchdog) против любых зависаний
var _watchdog_unit: CombatUnit = null
var _watchdog_attempts: int = 0

func setup(battle_ui: Control) -> void:
	_battle = battle_ui
	name = "AutoBattleController"
	_battle.add_child(self)
	_create_top_bar_button()

	_timer = Timer.new()
	_timer.name = "AutoBattleTimer"
	_timer.wait_time = FAST_POLL_SEC
	_timer.one_shot = false
	_timer.ignore_time_scale = true
	_timer.autostart = true
	_timer.timeout.connect(_on_tick)
	add_child(_timer)

func _create_top_bar_button() -> void:
	if _battle == null or not is_instance_valid(_battle.btn_speed):
		return
	var parent_box: Node = _battle.btn_speed.get_parent()
	if parent_box == null:
		return

	_btn_auto = Button.new()
	_btn_auto.name = "BtnAutoBattle"
	_btn_auto.custom_minimum_size = Vector2(118, _battle.btn_speed.custom_minimum_size.y)
	_btn_auto.size_flags_vertical = _battle.btn_speed.size_flags_vertical
	_btn_auto.focus_mode = Control.FOCUS_NONE
	_btn_auto.tooltip_text = "Умный Автобой: соблюдает ротации всех персонажей и духов памяти, адаптирует саппортов и нажимает особые кнопки боя."
	_btn_auto.pressed.connect(_on_toggle_pressed)
	parent_box.add_child(_btn_auto)
	var spd_idx: int = _battle.btn_speed.get_index()
	parent_box.move_child(_btn_auto, spd_idx + 1)
	_update_button_visual()

func _on_toggle_pressed() -> void:
	TeamConfig.battle_auto_enabled = not TeamConfig.battle_auto_enabled
	_think_unit = null
	_think_elapsed = 0.0
	_watchdog_unit = null
	_watchdog_attempts = 0
	_update_button_visual()
	if _battle != null and _battle.has_method("_on_log"):
		_battle._on_log("🤖 Умный Автобой: %s" % ("ВКЛЮЧЁН" if TeamConfig.battle_auto_enabled else "ВЫКЛЮЧЕН"))

func _update_button_visual() -> void:
	if not is_instance_valid(_btn_auto):
		return
	var sb := StyleBoxFlat.new()
	sb.set_corner_radius_all(6)
	sb.set_border_width_all(1)
	sb.content_margin_left = 10
	sb.content_margin_right = 10
	sb.content_margin_top = 4
	sb.content_margin_bottom = 4
	if TeamConfig.battle_auto_enabled:
		_btn_auto.text = "🤖 Авто: ВКЛ"
		_btn_auto.add_theme_color_override("font_color", Color(0.35, 1.0, 0.78))
		sb.bg_color = Color(0.08, 0.28, 0.24, 0.92)
		sb.border_color = Color(0.30, 0.95, 0.75, 0.95)
	else:
		_btn_auto.text = "🤖 Авто: ВЫКЛ"
		_btn_auto.add_theme_color_override("font_color", Color(0.85, 0.85, 0.85))
		sb.bg_color = Color(0.14, 0.14, 0.18, 0.85)
		sb.border_color = Color(0.40, 0.42, 0.50, 0.70)
	_btn_auto.add_theme_stylebox_override("normal", sb)
	_btn_auto.add_theme_stylebox_override("hover", sb)

func _on_tick() -> void:
	if _busy or not TeamConfig.battle_auto_enabled:
		return
	if _battle == null or not is_instance_valid(_battle):
		return
	var bm: BattleManager = _battle.battle_manager
	if bm == null or bm.phase != BattleManager.Phase.RUNNING:
		return

	_busy = true
	_process_auto_step(bm)
	_busy = false

func _is_ready_after_think_delay(actor: CombatUnit) -> bool:
	# На 2x скорости — действуем мгновенно без задержек!
	if TeamConfig.battle_speed_2x:
		_think_unit = actor
		_think_elapsed = 0.0
		return true
	# На 1x скорости — думаем 1.2 секунды перед действием персонажа
	if _think_unit != actor:
		_think_unit = actor
		_think_elapsed = 0.0
		return false
	_think_elapsed += FAST_POLL_SEC
	if _think_elapsed < THINK_DELAY_1X_SEC:
		return false
	_think_elapsed = 0.0
	return true

func _process_auto_step(bm: BattleManager) -> void:
	# ==========================================================================
	# БЛОК А. МГНОВЕННЫЕ ОСОБЫЕ КНОПКИ, МОДАЛКИ И ДУХИ ПАМЯТИ (БЕЗ ЗАДЕРЖЕК!)
	# ==========================================================================

	# 1. Леопардовая комната Наамы — выбор союзника на свидание
	if is_instance_valid(_battle._leopard_pick_banner) and not _battle._leopard_pick_buttons.is_empty():
		var candidates: Array[CombatUnit] = []
		var btn_by_unit: Dictionary = {}
		for btn in _battle._leopard_pick_buttons:
			if is_instance_valid(btn) and btn.has_meta("leopard_candidate"):
				var cand = btn.get_meta("leopard_candidate")
				if cand is CombatUnit and cand.is_alive():
					candidates.append(cand)
					btn_by_unit[cand] = btn
		var chosen := AutoBattleAIScript.pick_leopard_date_candidate(candidates)
		if chosen != null and btn_by_unit.has(chosen):
			(btn_by_unit[chosen] as Button).pressed.emit()
		elif is_instance_valid(_battle._leopard_pick_buttons[0]):
			_battle._leopard_pick_buttons[0].pressed.emit()
		return

	# 2. Леопардовая комната Наамы — кнопка «💋 ПОЦЕЛУЙ»
	if is_instance_valid(_battle._btn_leopard_kiss) and _battle._btn_leopard_kiss.visible and not _battle._btn_leopard_kiss.disabled:
		_battle._on_leopard_kiss_pressed()
		return

	# 3. Модальное окно Сверхспособности Ленской • Явление антиматерии
	if _battle.lenskaya_ult_root != null and is_instance_valid(_battle.lenskaya_ult_root):
		_handle_lenskaya_am_modal(bm)
		return

	# 4. Интерактивные многоударные Сверхспособности Диады и Катарины
	for ally in bm.allies:
		if ally == null or not ally.is_alive():
			continue
		if ally.id == "dyad" and bool(ally.get_meta("dyad_in_interactive_ult", false)):
			var locked: CombatUnit = ally.get_meta("dyad_ult_target", null)
			if locked == null or not locked.is_alive():
				locked = AutoBattleAIScript.pick_best_enemy(ally, bm, "default")
			if locked != null:
				_battle._handle_dyad_ult_target_press(ally, locked)
			return
		if ally.id == "katarina" and bool(ally.get_meta("katarina_blood_murmur", false)):
			var k_tgt := AutoBattleAIScript.pick_best_enemy(ally, bm, "blast_center")
			if k_tgt != null:
				_battle._handle_katarina_ult_target_press(ally, k_tgt)
			return

	# 5. Активный выбор цели для запущенной Сверхспособности (МГНОВЕННО, чтобы не блокировать очередь!)
	if bm.has_meta("is_selecting_ult_target") and bool(bm.get_meta("is_selecting_ult_target", false)):
		var ult_user: CombatUnit = bm.current_unit
		var tgt := AutoBattleAIScript.pick_ultimate_target(ult_user, bm)
		if tgt != null:
			_battle._selecting_target = true
			_battle._target_mode = "ult"
			_battle._on_target_pressed(tgt, tgt.is_ally)
		else:
			bm.set_meta("is_selecting_ult_target", false)
			_battle._selecting_target = false
			_battle._target_mode = ""
		return

	# 6. ДЕЙСТВИЯ ДУХОВ ПАМЯТИ, ТРЕБУЮЩИЕ ВЫБОРА ЦЕЛИ (БЕЗ ЗАДЕРЖЕК!)
	if bm.current_unit is Memosprite and bm._waiting_for_player:
		var sprite := bm.current_unit as Memosprite
		_battle._selecting_target = false
		_battle._target_mode = ""
		_battle._set_target_buttons_visible(false, false)

		if bool(sprite.get_meta("ego_ready_for_reality", false)):
			var ego_tgt := AutoBattleAIScript.pick_ego_reality_target(sprite, bm)
			if ego_tgt != null:
				bm.player_memosprite_reality(sprite, ego_tgt)
			else:
				bm._waiting_for_player = false
				bm._end_turn(sprite)
			return

		if bool(sprite.get_meta("special_skill_ready", false)):
			var is_rimes_sp := sprite.id in ["rimes_memosprite", "rimes"] or sprite.display_name == "Раймс"
			var sp_tgt: CombatUnit = AutoBattleAIScript.pick_rimes_special_target(sprite, bm) if is_rimes_sp else AutoBattleAIScript.pick_hikari_clouds_away_target(sprite, bm)
			if sp_tgt != null:
				bm.player_matvey_memosprite_special(sprite, sp_tgt)
			else:
				bm._waiting_for_player = false
				bm._end_turn(sprite)
			return

		# Защитная разблокировка: если любой другой дух памяти оказался в _waiting_for_player
		bm._waiting_for_player = false
		MemospriteSystem.process_turn(sprite, bm)
		return

	# Не вмешиваемся во время проигрывания очереди ультимейтов или авто-хода Рауни
	if bm._is_processing_ult_queue or not bm.ult_queue.is_empty():
		return
	if bm.has_meta("is_rauni_acting") and bool(bm.get_meta("is_rauni_acting")):
		return

	# 7. ОСОБАЯ КНОПКА: Хор Человечества (12/12 зарядов)
	if AutoBattleAIScript.should_activate_chorus(bm):
		if _battle._selecting_target:
			_battle._selecting_target = false
			_battle._target_mode = ""
			_battle._set_target_buttons_visible(false, false)
		var chorus_ally := AutoBattleAIScript.pick_chorus_target(bm)
		if chorus_ally != null:
			_battle._execute_chorus_ui(chorus_ally)
			return

	# 8. ГОТОВЫЕ СВЕРХСПОСОБНОСТИ СОЮЗНИКОВ
	for ally in bm.allies:
		if AutoBattleAIScript.should_cast_ultimate(ally, bm):
			if _battle._selecting_target:
				_battle._selecting_target = false
				_battle._target_mode = ""
				_battle._set_target_buttons_visible(false, false)
			if not _is_ready_after_think_delay(ally):
				return
			_battle._on_card_ult_pressed(ally)
			return

	# ==========================================================================
	# БЛОК Б. ХОД АКТИВНОГО ПЕРСОНАЖА (С ЗАДЕРЖКОЙ 1.2с НА 1x / БЕЗ ЗАДЕРЖКИ НА 2x)
	# ==========================================================================
	if not bm._waiting_for_player:
		_watchdog_unit = null
		_watchdog_attempts = 0
		return

	var unit: CombatUnit = bm.current_unit
	if unit == null or not unit.is_alive() or not unit.is_ally or (unit is Memosprite):
		return

	# Не перебиваем принудительный Навык E от Таланта Сангинии или авто-ход Жоана до формы духа
	if bool(unit.get_meta("sanguinia_forced_skill_e", false)):
		return
	if unit.id == "joan_spirit" and not bool(unit.get_meta("joan_spirit_form", false)):
		return

	# Задержка размышления 1.2 сек на скорости 1x (на 2x — сразу!)
	if not _is_ready_after_think_delay(unit):
		return

	# Сбрасываем любой незавершённый ручной выбор цели
	if _battle._selecting_target:
		_battle._selecting_target = false
		_battle._target_mode = ""
		_battle._set_target_buttons_visible(false, false)

	# Гарантируем актуальное состояние кнопок действий
	_battle._update_action_buttons(unit)

	if _watchdog_unit != unit:
		_watchdog_unit = unit
		_watchdog_attempts = 0

	var decision := AutoBattleAIScript.decide_turn_action(unit, bm)
	var act: String = String(decision.get("action", "basic"))
	if act == "wait_auto":
		return

	# Вспомогательное переключение формы Матвея (0 ОН, не завершает ход)
	if bool(decision.get("pre_skill_e", false)) and _watchdog_attempts == 0:
		if is_instance_valid(_battle.btn_skill_e) and not _battle.btn_skill_e.disabled:
			bm.player_skill_e(null)
			_battle._build_unit_displays()
			_battle._update_action_buttons(unit)
			# Следующее основное действие Матвея тоже пройдёт штатно
			return

	var is_free_action := bool(decision.get("free_action", false))
	var target: CombatUnit = decision.get("target", null)

	# Если Watchdog заметил, что предыдущая попытка не сработала — принудительно выбираем гарантированную атаку!
	if _watchdog_attempts >= 2:
		_execute_guaranteed_fallback(unit, bm)
		return

	# Валидация доступности выбранной кнопки перед вызовом
	if act in ["skill", "skill_multi"] and is_instance_valid(_battle.btn_skill) and _battle.btn_skill.disabled:
		act = _pick_enabled_basic_kind()
		target = AutoBattleAIScript.pick_best_enemy(unit, bm, "default")
		is_free_action = false
	elif act == "skill_e" and is_instance_valid(_battle.btn_skill_e) and _battle.btn_skill_e.disabled:
		act = _pick_enabled_basic_kind()
		target = AutoBattleAIScript.pick_best_enemy(unit, bm, "default")
		is_free_action = false
	elif act == "basic" and is_instance_valid(_battle.btn_basic) and (not _battle.btn_basic.visible or _battle.btn_basic.disabled):
		act = _pick_enabled_basic_kind()

	if not is_free_action:
		_watchdog_attempts += 1

	_execute_unit_action(unit, act, target, decision, bm)

	# Если это было обычное завершающее ход действие и ход завершился — сбрасываем счётчик
	if not bm._waiting_for_player or bm.current_unit != unit:
		_watchdog_unit = null
		_watchdog_attempts = 0
		_think_unit = null
		_think_elapsed = 0.0

func _pick_enabled_basic_kind() -> String:
	if _battle != null and is_instance_valid(_battle.btn_enhanced_basic) and _battle.btn_enhanced_basic.visible and not _battle.btn_enhanced_basic.disabled:
		if _battle.battle_manager != null and _battle.battle_manager.current_unit != null and _battle.battle_manager.current_unit.id == "joan_spirit":
			return "joan_enhanced_basic"
		return "enhanced_basic"
	return "basic"

func _execute_unit_action(unit: CombatUnit, act: String, target: CombatUnit, decision: Dictionary, bm: BattleManager) -> void:
	if target == null and act in ["basic", "enhanced_basic", "joan_enhanced_basic"]:
		target = AutoBattleAIScript.pick_best_enemy(unit, bm, "default")

	match act:
		"joan_enhanced_basic":
			bm.set_meta("joan_spirit_enhanced_basic_selected", true)
			bm.player_basic_attack(target)
			LevelManager.on_action_used("basic", unit, _battle)
		"enhanced_basic":
			bm.player_enhanced_basic(target)
			LevelManager.on_action_used("enhanced_basic", unit, _battle)
		"skill_multi":
			var targets: Array[CombatUnit] = decision.get("targets", [])
			if targets.is_empty():
				bm.player_basic_attack(AutoBattleAIScript.pick_best_enemy(unit, bm, "default"))
				LevelManager.on_action_used("basic", unit, _battle)
			else:
				bm.player_skill(targets[0], targets.slice(1))
				LevelManager.on_action_used("skill_q", unit, _battle)
		"skill":
			bm.player_skill(target)
			LevelManager.on_action_used("skill_q", unit, _battle)
		"skill_e":
			bm.player_skill_e(target)
			LevelManager.on_action_used("skill_e", unit, _battle)
		_:
			bm.player_basic_attack(target)
			LevelManager.on_action_used("basic", unit, _battle)

func _execute_guaranteed_fallback(unit: CombatUnit, bm: BattleManager) -> void:
	_watchdog_attempts += 1
	var fallback_enemy := AutoBattleAIScript.pick_best_enemy(unit, bm, "default")
	var kind := _pick_enabled_basic_kind()
	if fallback_enemy != null:
		_execute_unit_action(unit, kind, fallback_enemy, {}, bm)
	# Абсолютный предохранитель: если даже после 4 попыток ход не завершился — принудительно передаём ход дальше
	if bm._waiting_for_player and bm.current_unit == unit and _watchdog_attempts >= 4:
		bm._waiting_for_player = false
		_watchdog_unit = null
		_watchdog_attempts = 0
		bm._end_turn(unit)

func _handle_lenskaya_am_modal(bm: BattleManager) -> void:
	var lenskaya: CombatUnit = null
	for a in bm.allies:
		if a != null and a.is_alive() and a.id == "lenskaya_antimatter":
			lenskaya = a
			break
	if lenskaya == null or _battle.lenskaya_ult_panel == null or not is_instance_valid(_battle.lenskaya_ult_panel):
		return

	var buttons: Array[Button] = []
	_collect_buttons(_battle.lenskaya_ult_panel, buttons)
	if buttons.is_empty():
		return

	var forms_only := buttons.size() <= 2
	var choice := AutoBattleAIScript.pick_lenskaya_am_ult_choice(lenskaya, bm, forms_only)
	var keyword := "Сверхновая" if choice == "supernova" else ("Хранитель" if choice == "keeper" else "Воитель")
	for btn in buttons:
		if btn.text.contains(keyword) and not btn.disabled:
			btn.pressed.emit()
			return
	for btn in buttons:
		if not btn.disabled:
			btn.pressed.emit()
			return

func _collect_buttons(node: Node, out: Array[Button]) -> void:
	for child in node.get_children():
		if child is Button:
			out.append(child)
		else:
			_collect_buttons(child, out)
