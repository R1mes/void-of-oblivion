class_name BattleInfoProvider
extends RefCounted

static func _src(source: String) -> String:
	if source.is_empty():
		return ""
	return " — источник: %s" % source

static func _is_antimatter_member(unit: CombatUnit) -> bool:
	if unit == null:
		return false
	return FactionSystem.FACTIONS.has("antimatter") and unit.id in FactionSystem.FACTIONS["antimatter"].members

static func _get_raw_dynamic_crit_rate(unit: CombatUnit, allies: Array = []) -> float:
	if unit == null:
		return 0.0
	var cr: float = unit.stats.crit_rate
	if unit.id == "lenskaya":
		var manipulation: int = int(unit.get_meta("lenskaya_manipulation", 0))
		var stat_stacks: int = int(clampi(manipulation, 0, 15))
		cr += float(stat_stacks) * 0.05
	elif unit.id == "lenskaya_sky_guardian":
		var eff_be := unit.get_effective_be()
		cr += minf(eff_be * 0.10, 0.30)
	elif unit.id == "rimes":
		var stacks: int = int(unit.get_meta("rimes_talent_stacks", 0))
		var max_stacks: int = 6 if unit.eidolon >= 1 else 4
		if stacks == max_stacks:
			cr += 0.35
		if unit.has_meta("rimes_isolation_target"):
			cr += 0.20

	var sara_admin_on_field: CombatUnit = null
	for ally in allies:
		if ally is CombatUnit and ally.id == "sara_admin" and ally.is_alive():
			sara_admin_on_field = ally
			break
	if sara_admin_on_field and unit.is_ally:
		var v_count: int = int(unit.get_meta("console_vectors", 0))
		if v_count >= 30:
			cr += 0.20

	var velz_on_field: CombatUnit = null
	for ally in allies:
		if ally is CombatUnit and ally.id == "velzebul" and ally.is_alive():
			velz_on_field = ally
			break
	if velz_on_field and unit.is_ally:
		var cur_z: int = int(unit.get_meta("antimatter_xaeroh", 0))
		if cur_z == 0 and velz_on_field.has_meta("antimatter_xaeroh"):
			cur_z = int(velz_on_field.get_meta("antimatter_xaeroh", 0))
		var z_tiers: int = mini(6, int(floor(float(cur_z) / 30.0)))
		if z_tiers > 0:
			cr += float(z_tiers) * 0.05

	# Связь Навыка Q Марины • Хранителя небес
	var marina_sg_on_field: CombatUnit = null
	for ally in allies:
		if ally is CombatUnit and ally.id == "marina_sky_guardian" and ally.is_alive():
			marina_sg_on_field = ally
			break
	if marina_sg_on_field != null and int(marina_sg_on_field.get_meta("marina_sk_link_turns", 0)) > 0:
		var linked_ally: CombatUnit = marina_sg_on_field.get_meta("marina_sk_linked_ally", null)
		var is_linked := false
		if unit == marina_sg_on_field or unit == linked_ally:
			is_linked = true
		elif unit is Memosprite and (unit.owner == marina_sg_on_field or unit.owner == linked_ally):
			is_linked = true
		if is_linked:
			cr += float(marina_sg_on_field.get_meta("marina_sk_link_crit_rate", 0.0))

	# Эйдолон 6 Пусенкова: в «Проблеске мечтаний» крит. шанс Пусенкова и Рауни +40%
	var is_pusenkov_or_rauni := unit.id == "pusenkov_sky_guardian" or unit.id in ["rauni", "rauni_memosprite"] or bool(unit.get_meta("is_rauni", false))
	if is_pusenkov_or_rauni:
		var p_unit: CombatUnit = null
		if unit.id == "pusenkov_sky_guardian":
			p_unit = unit
		else:
			for a in allies:
				if a is CombatUnit and a.id == "pusenkov_sky_guardian" and a.is_alive():
					p_unit = a
					break
		if p_unit != null and p_unit.eidolon >= 6 and int(p_unit.get_meta("pusenkov_gleam_of_dreams_turns", 0)) > 0:
			cr += 0.40

	# Эйдолон 2 Мусиенко • Пожирателя света: +20% от текущего ЭП в Крит. шанс
	if unit.id == "musienko_light_devourer" and unit.eidolon >= 2:
		cr += unit.get_effective_be() * 0.20

	return cr

static func _get_dynamic_crit_rate(unit: CombatUnit, allies: Array = []) -> float:
	if TeamConfig.is_test_mode_battle and unit != null and unit.is_ally:
		return 1.0
	return _get_raw_dynamic_crit_rate(unit, allies)

static func _get_dynamic_ehr(unit: CombatUnit) -> float:
	if unit == null:
		return 0.0
	var eff_ehr: float = unit.stats.effect_hit_rate
	if unit.id == "valramors":
		eff_ehr += unit.stats.crit_rate * 0.35
	return eff_ehr

# Полностью исправленный метод get_stats_text() для scripts/ui/battle_info_provider.gd:
# Полностью заменяем метод get_stats_text() в scripts/ui/battle_info_provider.gd:
# === ПОЛНОСТЬЮ ЗАМЕНИТЕ МЕТОД get_stats_text() В BATTLE_INFO_PROVIDER.GD ===
static func get_stats_text(unit: CombatUnit, allies: Array = []) -> String:
	var s := unit.stats
	var lines: PackedStringArray = []
	
	if unit is Memosprite:
		var owner_name: String = (unit as Memosprite).owner.display_name if (unit as Memosprite).owner != null else "Неизвестен"
		lines.append("[color=cyan]❄ [Дух Памяти] Владелец: %s[/color]" % owner_name)
	
	# Считываем кэшированные оригинальные (чистые) характеристики персонажа
	var base_hp := float(unit.get_meta("base_hp_original", s.max_hp))
	var base_atk := float(unit.get_meta("base_atk_original", s.atk))
	var base_def := float(unit.get_meta("base_def_original", s.def))
	var base_spd := float(unit.get_meta("base_spd_original", s.spd))
	
	# Дополнительные процентные прибавки от реликвий
	var relic_hp_pct := float(unit.get_meta("relic_hp_pct", 0.0)) * 100.0
	var relic_atk_pct := float(unit.get_meta("relic_atk_pct", 0.0)) * 100.0
	var relic_def_pct := float(unit.get_meta("relic_def_pct", 0.0)) * 100.0
	var relic_speed_flat := float(unit.get_meta("relic_speed_flat", 0.0))
	
	# ИСПРАВЛЕНО: Объявляем переменную Обертона во внешнем скоупе, чтобы избежать потери видимости компилятором
	var milena_overtone_pct: float = 0.0
	
	# ИСПРАВЛЕНО: Учет защитных масок Силуэта для Info-панели
	if unit.has_meta("silhouette_mask_def_buff"):
		relic_def_pct += float(unit.get_meta("silhouette_mask_def_buff", 0.0)) * 100.0
	if unit.has_meta("silhouette_mask_def_buff_permanent"):
		relic_def_pct += float(unit.get_meta("silhouette_mask_def_buff_permanent", 0.0)) * 100.0
		
	# ДИНАМИЧЕСКИЙ РАСЧЕТ РЕЛИКВИЙ В РЕАЛЬНОМ ВРЕМЕНИ ДЛЯ ИНФО-ПАНЕЛИ
	
	# 1. Сет Детройта: доп. +12% СА если скорость >= 120 ед.
	var detroit_dynamic_atk_pct := 0.0
	if unit.has_meta("has_set_detroit"):
		if s.get_effective_spd() >= 120.0:
			detroit_dynamic_atk_pct = 0.12
			
	# 2. Сет Лаборатории сгинувшего края: +8% СА всей пати, если скорость носителя >= 120 ед. (суммируется!)
	var lost_edge_count: int = 0
	for ally in allies:
		if ally is CombatUnit and ally.is_alive() and ally.has_meta("has_set_lost_edge"):
			if ally.stats.get_effective_spd() >= 120.0:
				lost_edge_count += 1
				
	var lost_edge_bonus: float = 0.08 * float(lost_edge_count)
				
	# Сборка модификаторов для эффективной СА
	var extra_flat_atk: float = 0.0
	if unit.id == "kaori":
		var total_be: float = unit.stats.break_effect
		if unit.get_meta("weakness_concentration", false):
			total_be += 0.20 if unit.eidolon >= 2 else 0.0
			
		var living_enemies_count: int = 0
		var has_elite: bool = false
		for ally in allies:
			if ally is CombatUnit and not ally.is_ally and ally.is_alive():
				living_enemies_count += 1
				if ally.is_elite:
					has_elite = true
		if living_enemies_count == 1 and has_elite:
			total_be += 0.40
		if total_be > 2.0:
			var excess_be_percent: float = (total_be - 2.0) * 100.0
			extra_flat_atk += excess_be_percent * 15.0

	var q_pct: float = 0.0
	var q_flat: float = 0.0
	if unit.has_meta("arseniy_q_turns") and int(unit.get_meta("arseniy_q_turns", 0)) > 0:
		q_pct = float(unit.get_meta("arseniy_q_atk_percent", 0.0))
		q_flat = float(unit.get_meta("arseniy_q_atk_flat", 0.0))
		
	var faction_pct: float = 0.0
	if unit.has_meta("faction_chaos_atk_pct"):
		faction_pct += float(unit.get_meta("faction_chaos_atk_pct", 0.0))
	if unit.has_meta("faction_empyrean_atk_pct"):
		faction_pct += float(unit.get_meta("faction_empyrean_atk_pct", 0.0))
		
	var lc_pct: float = 0.0
	if unit.has_meta("lc_atk_pct_bonus"):
		lc_pct = float(unit.get_meta("lc_atk_pct_bonus", 0.0))
		
	var milena_flat_atk: float = 0.0
	var milena_unit: CombatUnit = null
	for ally in allies:
		if ally is CombatUnit and ally.id == "milena" and ally.is_alive():
			milena_unit = ally
			break
			
	if milena_unit and milena_unit.is_alive() and unit.is_ally:
		var milena_relic_pct: float = float(milena_unit.get_meta("relic_atk_pct", 0.0))
		var milena_eff_atk: float = milena_unit.stats.atk * (1.0 + milena_relic_pct)
		milena_flat_atk += milena_eff_atk * 0.05
		
		# ИСПРАВЛЕНО: Обертон дает +30% СА от собственной базы каждого союзника
		if int(milena_unit.get_meta("milena_overtone_turns", 0)) > 0:
			milena_overtone_pct = 0.30
	
	
	var vika_flat: float = 0.0
	if unit.id == "vika" and unit.has_meta("vika_e_atk_buff"):
		vika_flat = float(unit.get_meta("vika_e_atk_buff", 0.0))
		
	var lenskaya_t3_pct: float = 0.0
	if unit.has_meta("lenskaya_trace3_atk_percent"):
		lenskaya_t3_pct = float(unit.get_meta("lenskaya_trace3_atk_percent", 0.0))
		
	var keloist_flat_atk: float = 0.0
	if unit.has_meta("keloist_flat_atk_buff"):
		keloist_flat_atk = float(unit.get_meta("keloist_flat_atk_buff", 0.0))
	
	var galilean_flat_atk: float = 0.0
	if unit.has_meta("relic_galilean_atk_pct"):
		galilean_flat_atk = unit.stats.atk * float(unit.get_meta("relic_galilean_atk_pct", 0.0))
		
	var silhouette_flat_atk: float = 0.0
	if unit.has_meta("relic_silhouette_atk_pct"):
		silhouette_flat_atk = unit.stats.atk * float(unit.get_meta("relic_silhouette_atk_pct", 0.0))
		
	var standard_pct: float = unit.statuses.self_atk_buff_percent + unit.statuses.atk_buff_percent
	var standard_flat: float = unit.statuses.atk_buff_flat
	
	# Расчет эффективной силы атаки (включая Детройт, Лабораторию и Обертон)
	var eff_atk: float = get_unit_effective_atk_static(unit, allies)

	# Вывод ХП в чистом скобочном формате
	var hp_add_text := " (+%.0f%% реликвии)" % relic_hp_pct if relic_hp_pct > 0.0 else ""
	lines.append("ХП: %d / %d (%d)%s" % [int(s.hp), int(s.max_hp), int(base_hp), hp_add_text])
	
	# Вывод Силы Атаки (СА) в чистом скобочном формате
	var atk_add_text := " (+%.0f%% реликвии)" % relic_atk_pct if relic_atk_pct > 0.0 else ""
	lines.append("СА: %d (%d)%s (эфф. %d)" % [int(s.atk), int(base_atk), atk_add_text, int(eff_atk)])
	
	var def_buff_pct: float = 0.0
	if not unit.is_ally:
		if unit.has_meta("def_reductions"):
			var reds: Dictionary = unit.get_meta("def_reductions")
			for src in reds:
				var d: Dictionary = reds[src]
				if int(d.get("turns", 0)) > 0:
					def_buff_pct -= float(d.get("percent", 0.0))
		var am_count := 0
		var cur_zero_val := 0
		for ally in allies:
			if ally is CombatUnit and ally.is_alive():
				if _is_antimatter_member(ally):
					am_count += 1
				if ally.has_meta("antimatter_xaeroh"):
					cur_zero_val = maxi(cur_zero_val, int(ally.get_meta("antimatter_xaeroh", 0)))
		if am_count >= 2 and cur_zero_val >= 20:
			var am_shred: float = minf(0.75, floor(float(cur_zero_val) / 20.0) * 0.05)
			def_buff_pct -= am_shred

	# Вывод Защиты (ЗАЩ) в чистом скобочном формате
	var def_add_text := " (+%.0f%% реликвии)" % relic_def_pct if relic_def_pct > 0.0 else ""
	var eff_def: float = base_def * (1.0 + (relic_def_pct / 100.0) + def_buff_pct)
	lines.append("ЗАЩ: %d (%d)%s (эфф. %d)" % [int(s.def), int(base_def), def_add_text, int(eff_def)])
	
	# Вывод Скорости (СКР) в чистом скобочном формате с детализацией
	var spd_add_parts: Array[String] = []
	if relic_speed_flat > 0.0:
		spd_add_parts.append("+%d реликвии" % int(relic_speed_flat))
	var spd_pct_b := float(s.get_meta("spd_pct_bonus", 0.0))
	var spd_flat_b := float(s.get_meta("spd_flat_bonus", 0.0))
	if absf(spd_pct_b) > 0.001:
		spd_add_parts.append("%+d%% баффы" % int(spd_pct_b * 100.0))
	var non_relic_spd_flat: float = spd_flat_b - relic_speed_flat
	if absf(non_relic_spd_flat) > 0.001:
		spd_add_parts.append("%+d плоск. баффы" % int(non_relic_spd_flat))
	var spd_add_text := " (%s)" % ", ".join(spd_add_parts) if not spd_add_parts.is_empty() else ""
	lines.append("СКР: %d (%d)%s" % [int(s.get_effective_spd()), int(base_spd), spd_add_text])
	
	var dynamic_crit_rate: float = _get_dynamic_crit_rate(unit, allies)
	var raw_crit_rate: float = _get_raw_dynamic_crit_rate(unit, allies)

	# --- Расчет эффективного Крит. Урона для Инфо-панели ---
	var effective_crit_dmg: float = s.get_effective_crit_dmg(unit.statuses)
	if TeamConfig.is_test_mode_battle and unit.is_ally:
		dynamic_crit_rate = 1.0
		if raw_crit_rate > 1.0:
			effective_crit_dmg += (raw_crit_rate - 1.0) * 1.5
	
	if unit.id == "rimes":
		if unit.has_meta("rimes_isolation_target"):
			effective_crit_dmg += 0.80

	# Учет Следа 3 Сары Админа (30+ Векторов -> КУ +50% для всей пати)
	var sara_admin_on_field: CombatUnit = null
	for ally in allies:
		if ally is CombatUnit and ally.id == "sara_admin" and ally.is_alive():
			sara_admin_on_field = ally
			break
			
	if sara_admin_on_field and unit.is_ally:
		var v_count: int = int(unit.get_meta("console_vectors", 0))
		if v_count >= 30:
			effective_crit_dmg += 0.50
			
	# Учет Таланта Вельзевул (за каждые 30 Зеро -> +10% КУ для всех союзников)
	var velz_on_field: CombatUnit = null
	for ally in allies:
		if ally is CombatUnit and ally.id == "velzebul" and ally.is_alive():
			velz_on_field = ally
			break
			
	if velz_on_field and unit.is_ally:
		var cur_z: int = int(unit.get_meta("antimatter_xaeroh", 0))
		if cur_z == 0 and velz_on_field.has_meta("antimatter_xaeroh"):
			cur_z = int(velz_on_field.get_meta("antimatter_xaeroh", 0))
		var z_tiers: int = mini(6, int(floor(float(cur_z) / 30.0)))
		if z_tiers > 0:
			effective_crit_dmg += float(z_tiers) * 0.10

	# Учет бонуса Крит. урона от резонанса Антиматерии [2]
	if unit.has_meta("antimatter_crit_dmg_turns") and int(unit.get_meta("antimatter_crit_dmg_turns", 0)) > 0:
		effective_crit_dmg += float(unit.get_meta("antimatter_crit_dmg_bonus", 0.0))

	# ИСПРАВЛЕНО: Сет Иркутска: При 5 стаках Подвига Крит. урон повышается на +25%
	if unit.has_meta("has_set_irkutsk"):
		var i_stacks: int = int(unit.get_meta("relic_irkutsk_feat_stacks", 0))
		if i_stacks == 5:
			effective_crit_dmg += 0.25 # Отображаем прибавку КУ на панели информации

	# Учет бонуса Крит. урона от сета Восставший Краснодар (+32% при наличии Духа Памяти или призыва)
	if unit.has_meta("has_set_risen_krasnodar") or String(unit.get_meta("planar_set", "")) == "risen_krasnodar":
		var has_memo_or_summon := bool(unit.get_meta("has_summoned_entity", false))
		for a in allies:
			if a is Memosprite and a.is_alive() and a.owner == unit:
				has_memo_or_summon = true
				break
		if has_memo_or_summon:
			effective_crit_dmg += 0.32

	# Талант Рауни: Пока Рауни на поле боя, Крит. урон Пусенкова и Рауни +40%
	var is_pusenkov_or_rauni_cd := unit.id == "pusenkov_sky_guardian" or unit.id in ["rauni", "rauni_memosprite"] or bool(unit.get_meta("is_rauni", false))
	if is_pusenkov_or_rauni_cd:
		var rauni_alive := false
		for a in allies:
			if a is CombatUnit and (a.id in ["rauni", "rauni_memosprite"] or bool(a.get_meta("is_rauni", false))) and a.is_alive():
				rauni_alive = true
				break
		if rauni_alive:
			effective_crit_dmg += 0.40
			
	var eff_ehr: float = _get_dynamic_ehr(unit)
	if unit.id == "valramors":
		# Учет Следа 3 (+80% КУ и +EHR% СА)
		var is_active := (unit.slot_index == 0) or (unit.eidolon >= 6)
		if is_active:
			effective_crit_dmg += 0.80
			relic_atk_pct += eff_ehr * 100.0
			
	# ИСПРАВЛЕНО: Сверхспособность Айзека: Крит. урон союзника повышен на 60%
	if unit.has_meta("isaac_ult_buff_turns") and int(unit.get_meta("isaac_ult_buff_turns", 0)) > 0:
		effective_crit_dmg += 0.60

	# Аномалия 24 Уровня: «Зеркальный резонанс» (+35% Крит. урона на 2 хода)
	if unit.has_meta("level24_crit_turns") and int(unit.get_meta("level24_crit_turns", 0)) > 0:
		effective_crit_dmg += 0.35

	# Аномалия 36 Уровня: «Кристаллический щит» (+30% Крит. урона на 2 хода)
	if unit.has_meta("level36_crit_turns") and int(unit.get_meta("level36_crit_turns", 0)) > 0:
		effective_crit_dmg += 0.30

	# Учет Следа 1 Марины (+20% КУ для связанных целей и их духов памяти)
	var marina_sg_unit_for_cd: CombatUnit = null
	for ally in allies:
		if ally is CombatUnit and ally.id == "marina_sky_guardian" and ally.is_alive():
			marina_sg_unit_for_cd = ally
			break
	if marina_sg_unit_for_cd != null and int(marina_sg_unit_for_cd.get_meta("marina_sk_link_turns", 0)) > 0:
		var linked_ally: CombatUnit = marina_sg_unit_for_cd.get_meta("marina_sk_linked_ally", null)
		var is_linked := false
		if unit == marina_sg_unit_for_cd or unit == linked_ally:
			is_linked = true
		elif unit is Memosprite and (unit.owner == marina_sg_unit_for_cd or unit.owner == linked_ally):
			is_linked = true
		if is_linked:
			effective_crit_dmg += 0.20

	# Учет Таланта Эго (+30% + 13% от КУ Эго) и фракции Свечение (+30%/+45% КУ) для духов памяти
	if unit is Memosprite:
		var ego_unit: Memosprite = null
		if marina_sg_unit_for_cd != null:
			var sp := MemospriteSystem.get_sprite(marina_sg_unit_for_cd, null)
			if sp != null and sp.is_alive():
				ego_unit = sp
		if ego_unit != null:
			effective_crit_dmg += ego_unit.stats.crit_dmg * 0.13 + 0.30
		var radiance_cnt := 0
		for ally in allies:
			if ally is CombatUnit and ally.is_alive():
				if FactionSystem.FACTIONS.has("radiance") and ally.id in FactionSystem.FACTIONS["radiance"].members:
					radiance_cnt += 1
				if ally.get_meta("light_cone_id", "") == "my_favorite_candy":
					radiance_cnt += 1
		if radiance_cnt >= 2:
			effective_crit_dmg += 0.45 if radiance_cnt >= 3 else 0.30

	if unit.id == "lenskaya_sky_guardian":
		var eff_be_val := unit.get_effective_be()
		effective_crit_dmg += minf(eff_be_val * 0.50, 1.50)

	if unit.id == "musienko_light_devourer" and unit.eidolon < 2:
		effective_crit_dmg = 0.0

	lines.append("Крит: %.0f%% / +%.0f%%" % [dynamic_crit_rate * 100.0, effective_crit_dmg * 100.0])
	
	lines.append("ШПЭ: %.0f%%" % [eff_ehr * 100.0])
	
	var base_be := s.break_effect
	var eff_be := unit.get_effective_be()
	lines.append("ЭП: %.0f%% (эфф. %.0f%%)" % [base_be * 100, eff_be * 100])
	
	if unit is Memosprite:
		var memo_def: MemospriteDefinition = (unit as Memosprite).definition
		if memo_def != null and not memo_def.charge_enabled:
			var lc_stacks: int = int(unit.get_meta("light_conduit_stacks", 0))
			lines.append("Проводник света: %d / 3" % lc_stacks)
		else:
			var cur_ch: int = int(unit.get_charge())
			var max_ch: int = int(unit.charge_comp.max_charge if unit.charge_comp != null else 100.0)
			lines.append("Заряд (Charge): %d / %d" % [cur_ch, max_ch])
	else:
		lines.append("ЭН: %d / %d" % [int(unit.energy), int(unit.max_energy)])
	if unit.max_toughness > 0:
		lines.append("Стойкость: %d / %d" % [int(unit.toughness), int(unit.max_toughness)])
		var weak: PackedStringArray = []
		for w in unit.weaknesses:
			weak.append(CombatConstants.ELEMENT_NAMES.get(w, "?"))
		lines.append("Уязвимости: %s" % ", ".join(weak))
		
	if not unit.is_ally:
		lines.append("\n[color=yellow]Сопротивления урону:[/color]")
		for elem in [CombatConstants.Element.PHYSICAL, CombatConstants.Element.ICE, CombatConstants.Element.FIRE, CombatConstants.Element.WIND, CombatConstants.Element.LIGHTNING, CombatConstants.Element.QUANTUM, CombatConstants.Element.IMAGINARY]:
			var is_weak: bool = elem in unit.weaknesses
			var base_res := 0.0 if is_weak else 20.0
			if unit.has_meta("all_res_20") and bool(unit.get_meta("all_res_20")):
				base_res = 20.0
			elif elem == CombatConstants.Element.ICE and unit.has_meta("ice_res_bonus"):
				base_res = float(unit.get_meta("ice_res_bonus", 0.40)) * 100.0
			elif elem == CombatConstants.Element.IMAGINARY and unit.has_meta("imaginary_res_bonus"):
				base_res = float(unit.get_meta("imaginary_res_bonus", 0.40)) * 100.0
			
			var shred := 0.0
			if elem == CombatConstants.Element.PHYSICAL and unit.has_meta("phys_res_reduced_turns") and int(unit.get_meta("phys_res_reduced_turns", 0)) > 0:
				shred = 20.0
			if elem == CombatConstants.Element.FIRE and unit.has_meta("shoji_fire_res_reduced_turns") and int(unit.get_meta("shoji_fire_res_reduced_turns", 0)) > 0:
				shred = 40.0
			if (elem == CombatConstants.Element.ICE or elem == CombatConstants.Element.QUANTUM) and unit.has_meta("velzebul_ice_quantum_res_turns") and int(unit.get_meta("velzebul_ice_quantum_res_turns", 0)) > 0:
				shred += 20.0
			if unit.has_meta("katarina_all_res_reduction") and int(unit.get_meta("katarina_vuln_turns", 0)) > 0:
				shred += float(unit.get_meta("katarina_all_res_reduction", 0.20)) * 100.0
			elif elem == CombatConstants.Element.PHYSICAL and unit.has_meta("katarina_phys_res_reduction") and int(unit.get_meta("katarina_vuln_turns", 0)) > 0:
				shred += float(unit.get_meta("katarina_phys_res_reduction", 0.20)) * 100.0
				
			var current_res := base_res - shred
			var elem_name := "Элемент"
			match elem:
				CombatConstants.Element.PHYSICAL: elem_name = "Физический"
				CombatConstants.Element.ICE: elem_name = "Лёд"
				CombatConstants.Element.FIRE: elem_name = "Огонь"
				CombatConstants.Element.WIND: elem_name = "Ветер"
				CombatConstants.Element.LIGHTNING: elem_name = "Электро"
				CombatConstants.Element.QUANTUM: elem_name = "Квант"
				CombatConstants.Element.IMAGINARY: elem_name = "Мнимый"
				
			var color_tag := "green" if is_weak else "red"
			lines.append("  • %s: [color=%s]%.0f%%[/color]%s" % [
				elem_name, 
				color_tag, 
				current_res, 
				" (уязвимость)" if is_weak else ""
			])
			
	return "\n".join(lines)
	

static func get_statuses_text(unit: CombatUnit, allies: Array = []) -> String:
	var buffs: PackedStringArray = []
	var debuffs: PackedStringArray = []
	var st := unit.statuses

	# =========================================================================
	# 1. СБОР УСИЛЕНИЙ (БАФФОВ)
	# =========================================================================
	if unit.has_meta("anomaly_cycle_dmg_buff"):
		var c_buff := float(unit.get_meta("anomaly_cycle_dmg_buff", 0.0))
		if c_buff > 0.0:
			buffs.append("• Аномальное усиление: Урон повышен на +%d%% (увеличивается с каждым циклом)." % int(c_buff * 100.0))
	if unit.has_meta("anomaly_cycle_spd_buff"):
		var s_buff := float(unit.get_meta("anomaly_cycle_spd_buff", 0.0))
		if s_buff > 0.0:
			buffs.append("• Аномальное ускорение: Скорость повышена на +%d%% (растёт с каждым циклом)." % int(s_buff * 100.0))
	if bool(unit.get_meta("anomaly_beel_summon", false)):
		debuffs.append("• Резонанс Пожирателя: при гибели наносит Вельзевул чистый урон в размере 70%% от Макс. ХП.")
	if st.new_development_turns > 0:
		buffs.append(
			"• Новая разработка (%d действ.)%s: усиленные базовая и Q, доступна сверхспособность." % [
				st.new_development_turns, _src(st.new_development_source),
			],
		)
	if st.patch_turns > 0:
		buffs.append(
			"• Заплатка (%d ход.)%s: хил в свой ход; возврат части урона." % [
				st.patch_turns, _src(st.patch_source),
			],
		)
	if st.atk_buff_turns > 0:
		if st.atk_buff_percent < 0.0:
			# ИСПРАВЛЕНО: Отрицательный бафф СА автоматически перенаправляется в дебаффы (ослабления)
			debuffs.append("• Снижение СА (%d ход.)%s: Сила атаки снижена на %.0f%%." % [st.atk_buff_turns, _src(st.atk_buff_source), -st.atk_buff_percent * 100.0])
		else:
			buffs.append(
				"• Усиление СА (%d ход.)%s: +%.0f%% + %d." % [
					st.atk_buff_turns, _src(st.atk_buff_source),
					st.atk_buff_percent * 100, int(st.atk_buff_flat),
				],
			)
	if st.self_atk_buff_turns > 0:
		buffs.append(
			"• Бафф СА (%d ход.)%s: +%.0f%% к собственной силе атаки." % [
				st.self_atk_buff_turns, _src(st.self_atk_buff_source),
				st.self_atk_buff_percent * 100,
			],
		)
	if st.crit_dmg_buff_turns > 0:
		buffs.append(
			"• Бафф крит. урона (%d ход.)%s: +%.0f%%." % [
				st.crit_dmg_buff_turns, _src(st.crit_dmg_buff_source),
				st.crit_dmg_buff * 100,
			],
		)
	if st.incoming_heal_bonus > 0:
		buffs.append(
			"• +%.0f%% к получаемому лечению%s." % [
				st.incoming_heal_bonus * 100, _src(st.incoming_heal_bonus_source),
			],
		)
	if st.effect_resist_bonus > 0:
		buffs.append(
			"• +%.0f%% к сопротивлению эффектам%s." % [
				st.effect_resist_bonus * 100, _src(st.effect_resist_bonus_source),
			],
		)

	if unit.has_meta("clouds_away_dmg_buff_turns") and int(unit.get_meta("clouds_away_dmg_buff_turns", 0)) > 0:
		var ca_t := int(unit.get_meta("clouds_away_dmg_buff_turns", 0))
		buffs.append("• Тучи прочь (%d ход.): Наносимый урон повышен на +80%% (источник: Хикари)." % ca_t)
	if unit.has_meta("rimes_trace3_dmg_red"):
		buffs.append("• След 3 (Раймс): Шанс быть атакованным противниками +20%%, получаемый урон снижен на 20%%.")
	if unit.has_meta("hikari_passive_spd_active") and bool(unit.get_meta("hikari_passive_spd_active")):
		buffs.append("• Пассивный Хикари: Скорость всех союзников и их духов памяти (если не фиксированная) повышена на +14%%.")
	if unit.id == "matvey_sky_guardian":
		var act_m := String(unit.get_meta("active_memosprite", "rimes"))
		buffs.append("• Активная форма духа памяти: «%s»." % ("Раймс" if act_m == "rimes" else "Хикари"))
		if bool(unit.get_meta("enhanced_skill_q_ready", false)):
			buffs.append("• След 1: Следующий Навык Q усилен (0 ОН, 350%% / 120%% СА).")
		var olymp_timer: CombatUnit = null
		if unit.has_meta("olymp_zone_timer_unit"):
			olymp_timer = unit.get_meta("olymp_zone_timer_unit", null) as CombatUnit
		if olymp_timer == null:
			for a in allies:
				if a != null and a.id == "olymp_zone_timer":
					olymp_timer = a
					break
		if olymp_timer != null or unit.has_meta("is_olymp_zone_active"):
			var rem_av: int = int(olymp_timer.action_value) if olymp_timer != null else 120
			buffs.append("• Зона «Олимп» (%d ИД): Враги копят уровни «Призыва» за атаки; по истечению таймера наносится чистый урон. Союзники защищены от замедления и контроля." % rem_av)
	
	if unit.has_meta("lenskaya_trace3_stacks") and int(unit.get_meta("lenskaya_trace3_stacks", 0)) > 0:
		var t3_stacks: int = int(unit.get_meta("lenskaya_trace3_stacks", 0))
		buffs.append("• След 3 Ленской x%d/2 (%d х.): СА повышена на +%d%% за бонус-атаки союзников." % [t3_stacks, int(unit.get_meta("lenskaya_trace3_turns", 0)), t3_stacks * 15])
	
	if unit.has_meta("isaac_theory_stacks") and int(unit.get_meta("isaac_theory_stacks", 0)) > 0:
		buffs.append("• Теория на практике x%d/8: накопление Сверхспособностей. На 8 стаках Q заменяется на Улучшенный Q." % int(unit.get_meta("isaac_theory_stacks", 0)))
		
	if unit.has_meta("isaac_dmg_buff_turns") and int(unit.get_meta("isaac_dmg_buff_turns", 0)) > 0:
		buffs.append("• Наставление Айзека (%d х.): наносимый урон (все типы) повышен на +50%%." % int(unit.get_meta("isaac_dmg_buff_turns", 0)))
		
	if unit.has_meta("isaac_ult_buff_turns") and int(unit.get_meta("isaac_ult_buff_turns", 0)) > 0:
		buffs.append("• Бафф Сверхспособности Айзека (%d х.): Крит. урон повышен на +60%%, скорость на +16 ед." % int(unit.get_meta("isaac_ult_buff_turns", 0)))
	
	if unit.has_meta("mask_layers") and int(unit.get_meta("mask_layers", 0)) > 0:
		buffs.append("• Тайна маски x%d/14: защита Силуэта повышена на +40%%. Получение ударов снижает уровни, но ранит союзника на 3%% макс. ХП." % int(unit.get_meta("mask_layers", 0)))
	if unit.has_meta("silhouette_mask_def_buff_permanent") and float(unit.get_meta("silhouette_mask_def_buff_permanent", 0.0)) > 0.0: # ИСПРАВЛЕНО
		buffs.append("• Сломанная маска (вечный): защита навсегда повышена на +40% (время сброса истекло).")
	
	if unit.has_meta("leopard_speed_turns") and int(unit.get_meta("leopard_speed_turns", 0)) > 0:
		var spd_turns: int = int(unit.get_meta("leopard_speed_turns", 0))
		var spd_pct: int = int(float(unit.get_meta("leopard_speed_bonus", 0.0)) * 100.0)
		buffs.append("• Страсть Наамы (%d х.): Скорость повышена на +%d%% после свидания в Леопардовой комнате." % [spd_turns, spd_pct])

	if unit.has_meta("stage_partner_turns") and int(unit.get_meta("stage_partner_turns", 0)) > 0:
		buffs.append("• Партнёр по сцене (%d х.): СА +15%%, получаемое исцеление +15%%." % int(unit.get_meta("stage_partner_turns", 0)))
		
	if unit.has_meta("blazing_sun_turns") and int(unit.get_meta("blazing_sun_turns", 0)) > 0:
		buffs.append("• Пылающее солнце (%d х.): Сила атаки повышена на +40%%." % int(unit.get_meta("blazing_sun_turns", 0)))
	if int(unit.get_meta("jeff_caress_atk_turns", 0)) > 0:
		var jc_st: int = maxi(1, int(unit.get_meta("jeff_caress_atk_stacks", 1)))
		buffs.append("• Щедрый гонорар [Ласки Джеффа] (%d/2 ур., %d х.): Сила атаки повышена на +%d%%." % [jc_st, int(unit.get_meta("jeff_caress_atk_turns", 0)), jc_st * 20])
		
	if unit.has_meta("scorching_gaze_next_e_buff"):
		buffs.append("• Палящий взор (конус): следующий Навык Е нанесёт на +30%% больше урона.")
		
	if unit.has_meta("light_conduit_stacks") or unit.id == "kaori_sky_guardian" or unit.id == "kiki_memosprite" or bool(unit.get_meta("is_kiki", false)):
		var lc := int(unit.get_meta("light_conduit_stacks", 0))
		if lc > 0:
			buffs.append("• Проводник света (%d/3): Эффект пробития Кики повышен на +%d%%. Позволяет использовать Навык E." % [lc, lc * 20])
		else:
			buffs.append("• Проводник света (0/3): 0 зарядов. Требуется 1 заряд для использования Навыка E (получается при пробитии уязвимости Кики).")

	if unit.has_meta("kiki_prism_spd_stacks") and int(unit.get_meta("kiki_prism_spd_stacks", 0)) > 0:
		var spd_s := int(unit.get_meta("kiki_prism_spd_stacks", 0))
		buffs.append("• Ускорение Кики (%d/5): Скорость повышена на +%d." % [spd_s, spd_s * 55])

	if unit.has_meta("observer_stacks") and int(unit.get_meta("observer_stacks", 0)) > 0:
		var obs: int = int(unit.get_meta("observer_stacks", 0))
		buffs.append("• Наблюдатель (%d/8): Уровни для серии ударов Сверхспособности Диады." % obs)

	if unit.has_meta("navigational_signal_turns") and int(unit.get_meta("navigational_signal_turns", 0)) > 0:
		var sig_t: int = int(unit.get_meta("navigational_signal_turns", 0))
		buffs.append("• Навигационный сигнал (%d х.): Урон духов памяти +40%%, макс. ХП команды увеличено, совместные атаки +30%%." % sig_t)

	if unit.has_meta("dyad_e4_spd_buff") and int(unit.get_meta("dyad_e4_spd_turns", 0)) > 0:
		var e4_t: int = int(unit.get_meta("dyad_e4_spd_turns", 0))
		buffs.append("• Ускорение исцеления (Диада E4, %d х.): Скорость повышена на +30%%." % e4_t)

	if unit.has_meta("pusenkov_gleam_of_dreams_turns") and int(unit.get_meta("pusenkov_gleam_of_dreams_turns", 0)) > 0:
		var g_turns := int(unit.get_meta("pusenkov_gleam_of_dreams_turns", 0))
		buffs.append("• Проблеск мечтаний (%d х.): СА всех союзников и духов повышена на 15%% СА Пусенкова + 220 ед. Любое умение даёт Рауни доп. ход!" % g_turns)

	if unit.has_meta("pusenkov_e2_spd_turns") and int(unit.get_meta("pusenkov_e2_spd_turns", 0)) > 0:
		var spd_turns := int(unit.get_meta("pusenkov_e2_spd_turns", 0))
		buffs.append("• Скорость Эйдолона 2 (%d х.): Скорость повышена на +12%% за пробитие уязвимости." % spd_turns)

	if unit.has_meta("pusenkov_talent_dmg_stacks") and int(unit.get_meta("pusenkov_talent_dmg_stacks", 0)) > 0:
		var t_stacks := int(unit.get_meta("pusenkov_talent_dmg_stacks", 0))
		var t_turns := int(unit.get_meta("pusenkov_talent_dmg_turns", 0))
		buffs.append("• Талант Рауни (%d х., %d/3): Наносимый Рауни урон повышен на +%d%%." % [t_turns, t_stacks, t_stacks * 50])

	# Фракция «Свечение» (Звёздный проводник) и «Хранители небес»
	if unit.is_ally:
		var chosen_star_guide := ""
		if unit.has_meta("chosen_star_guide"):
			chosen_star_guide = String(unit.get_meta("chosen_star_guide"))
		else:
			for a in allies:
				if a is CombatUnit and a.has_meta("chosen_star_guide"):
					chosen_star_guide = String(a.get_meta("chosen_star_guide"))
					break
		if chosen_star_guide.is_empty():
			for a in allies:
				if a is CombatUnit and a.is_alive() and (a.id == "marina_sky_guardian" or a.id == "lenskaya_sky_guardian" or a.id == "matvey_sky_guardian"):
					chosen_star_guide = a.id
					break

		var radiance_cnt := 0
		var star_guide_has_candy := false
		for a in allies:
			if a is CombatUnit and a.is_alive():
				if FactionSystem.FACTIONS.has("radiance") and a.id in FactionSystem.FACTIONS["radiance"].members:
					radiance_cnt += 1
				if a.get_meta("light_cone_id", "") == "my_favorite_candy":
					radiance_cnt += 1
					if chosen_star_guide != "" and a.id == chosen_star_guide:
						star_guide_has_candy = true

		if star_guide_has_candy:
			var is_remembrance := false
			if unit is Memosprite:
				var m_owner: CombatUnit = (unit as Memosprite).owner
				is_remembrance = m_owner != null and m_owner.path == CombatConstants.Path.REMEMBRANCE
			elif unit.path == CombatConstants.Path.REMEMBRANCE:
				is_remembrance = true
			if is_remembrance:
				buffs.append("• Моя любимая конфета (Звёздный проводник): +30% к наносимому урону (Память и Духи Памяти).")

		if radiance_cnt >= 2:
			if chosen_star_guide == "lenskaya_sky_guardian":
				var be_bonus := 45 if radiance_cnt >= 3 else 30
				buffs.append("• Звёздный проводник: Ленская • Хранитель небес (+%d%% к урону Пробития и Суперпробития команды)." % be_bonus)
			elif chosen_star_guide == "marina_sky_guardian":
				var d_bonus := 30 if radiance_cnt >= 3 else 20
				var cd_bonus := 45 if radiance_cnt >= 3 else 30
				if unit is Memosprite:
					buffs.append("• Звёздный проводник: Марина • Хранитель небес (+%d%% к наносимому урону, +%d%% к Крит. урону Духов Памяти)." % [d_bonus, cd_bonus])
				else:
					buffs.append("• Звёздный проводник: Марина • Хранитель небес (+%d%% к урону и +%d%% к КУ Духов Памяти команды)." % [d_bonus, cd_bonus])
			elif chosen_star_guide == "matvey_sky_guardian":
				var o_bonus := 3 if radiance_cnt >= 3 else 2
				var a_bonus := 45 if radiance_cnt >= 3 else 30
				if unit is Memosprite:
					buffs.append("• Звёздный проводник: Матвей • Хранитель небес (+%d%% к силе атаки Духов Памяти)." % a_bonus)
				else:
					buffs.append("• Звёздный проводник: Матвей • Хранитель небес (+%d%% за уровень Призыва в зоне «Олимп», +%d%% СА Духов Памяти команды)." % [o_bonus, a_bonus])

		var sg_cnt := 0
		for a in allies:
			if a is CombatUnit and a.is_alive() and FactionSystem.FACTIONS.has("sky_guardians") and a.id in FactionSystem.FACTIONS["sky_guardians"].members:
				sg_cnt += 1
		if sg_cnt >= 1:
			if unit is Memosprite and sg_cnt >= 2:
				buffs.append("• Хранители небес (+%d%% чистого урона Духа Памяти за участников фракции)." % (sg_cnt * 8))
			elif not (unit is Memosprite) and FactionSystem.FACTIONS.has("sky_guardians") and unit.id in FactionSystem.FACTIONS["sky_guardians"].members:
				buffs.append("• Хранители небес (+%d%% чистого урона за участников фракции)." % (sg_cnt * 5))
		
	if unit.has_meta("feel_presence_stacks") and not bool(unit.get_meta("feel_presence_completed", false)):
		buffs.append("• Истощение x%d/3 (конус): накопление уникальных дебаффов (ЗАЩ/СКР/СА)." % int(unit.get_meta("feel_presence_stacks", 0)))
		
	if bool(unit.get_meta("feel_presence_completed", false)):
		buffs.append("• Ощути моё присутствие (вечный): наносимый урон +25%, крит. шанс пати +20%.")

	if unit.has_meta("immersion_turns") and int(unit.get_meta("immersion_turns", 0)) > 0:
		buffs.append("• Погружение (%d х.): Бинарный урон союзников +25%%, ВЭ владельца +12%%." % int(unit.get_meta("immersion_turns", 0)))

	if unit.has_meta("refactoring_turns") and int(unit.get_meta("refactoring_turns", 0)) > 0:
		buffs.append("• Рефакторинг (%d х.): ВЭ владельца +15%%, Бинарный урон игнорирует 20%% защиты цели." % int(unit.get_meta("refactoring_turns", 0)))

	if bool(unit.get_meta("server_landlord_active", false)):
		var sl_inf: bool = bool(unit.get_meta("server_landlord_infinite", false))
		var sl_turns: int = int(unit.get_meta("server_landlord_turns", 0))
		var sl_dur: String = "вечно (E6)" if sl_inf else ("%d х." % sl_turns)
		var sl_heal_bonus: int = int(floorf(absf(unit.stats.hp) / 1200.0)) * 6 if unit.stats.hp < 0.0 else 0
		buffs.append("• Арендодатель Серверов (%s): ХП может уходить в минус (+%d%% входящего исцеления от минуса)." % [sl_dur, sl_heal_bonus])

	if unit.id == "matvey_admin":
		var dl_st: int = int(unit.get_meta("deep_learning_stacks", 0))
		if dl_st > 0:
			buffs.append("• Глубокое изучение (%d/42): +%.1f%% входящего исцеления команды, +%.1f%% Бинарного урона Матвея и Х.И.К.И." % [dl_st, float(dl_st) * 0.5, float(dl_st) * 1.5])
		var rec_dmg: float = float(unit.get_meta("hiki_recorded_damage", 0.0))
		if rec_dmg > 0.0:
			buffs.append("• Запись Х.И.К.И.: %d ед. накопленного урона/расхода ХП." % int(rec_dmg))
		if bool(unit.get_meta("hiki_next_ddos", false)):
			buffs.append("• ДДоС-атака ГОТОВА: следующее действие Х.И.К.И. применит ДДоС-атаку!")
		if not bool(unit.get_meta("matvey_admin_e_unlocked", false)):
			buffs.append("• 🔒 Навык E заблокирован: требуется 50 Векторов.")

	if unit.id == "hiki_memosprite":
		var h_rec: float = float(unit.get_meta("hiki_recorded_damage", 0.0))
		buffs.append("• Записанный урон (Талант Х.И.К.И.): %d ед." % int(h_rec))
		if bool(unit.get_meta("hiki_next_ddos", false)):
			buffs.append("• Следующее действие: ДДоС-атака (сбросит Векторы и запись)!")

	if int(unit.get_meta("matvey_e1_cd_turns", 0)) > 0:
		buffs.append("• E1 Матвея (%d х.): Крит. урон +80%%." % int(unit.get_meta("matvey_e1_cd_turns", 0)))

	if int(unit.get_meta("matvey_e4_spd_turns", 0)) > 0:
		buffs.append("• E4 Матвея (%d х.): Скорость +20%%." % int(unit.get_meta("matvey_e4_spd_turns", 0)))

	if unit.id == "lenskaya_admin":
		var wh_t: int = int(unit.get_meta("white_hacker_turns", 0))
		if wh_t > 0:
			buffs.append("• Белый хакер (%d х.): при потере ХП союзника тратит 2.5%% своего макс. ХП и лечит 40%% потери; вх. исцеление команды +10%%." % wh_t)
		if not bool(unit.get_meta("lenskaya_admin_e_unlocked", false)):
			buffs.append("• 🔒 Навык E заблокирован: требуется 140 Векторов.")
		if unit.get_hp_ratio() <= 0.05:
			buffs.append("• Талант Ленской ПА: входящее исцеление +20%% (ХП ≤ 5%%).")
	if bool(unit.get_meta("antivirus_active", false)) and int(unit.get_meta("antivirus_turns", 0)) > 0:
		buffs.append("• Антивирус (%d х.): сопр. эффектам +40%%, реген в начале хода." % int(unit.get_meta("antivirus_turns", 0)))
	if bool(unit.get_meta("lenskaya_e_hp_buff_active", false)) and int(unit.get_meta("lenskaya_e_hp_buff_turns", 0)) > 0:
		buffs.append("• Протокол ХП Ленской (%d х.): макс. ХП +20%%." % int(unit.get_meta("lenskaya_e_hp_buff_turns", 0)))
	if unit.id == "rimes_admin":
		var res_v: float = float(unit.get_meta("rimes_backup_reserve", 0.0))
		if res_v > 0.0:
			buffs.append("• Резерв (Талант): %d ед. (выгрузится следующим Навыком Q)." % int(res_v))
		if not bool(unit.get_meta("rimes_admin_e_unlocked", false)):
			buffs.append("• 🔒 Навык E заблокирован: требуется 55 Векторов.")
	if int(unit.get_meta("rimes_block_fault_turns", 0)) > 0:
		buffs.append("• Блок-сбой (%d х.): получаемый Бинарный урон +36%% (-15%% ЗАЩ при живой Резервной копии)." % int(unit.get_meta("rimes_block_fault_turns", 0)))
	if bool(unit.get_meta("rimes_admin_ult_hp_active", false)) and int(unit.get_meta("rimes_admin_ult_hp_turns", 0)) > 0:
		buffs.append("• Снимок системы (%d х.): макс. ХП +15%%, Бинарный урон +40%%." % int(unit.get_meta("rimes_admin_ult_hp_turns", 0)))
	if int(unit.get_meta("rimes_admin_tech_turns", 0)) > 0:
		buffs.append("• Техника Раймса ПА (%d х.): СКР +10%%, Бинарный урон +12%%." % int(unit.get_meta("rimes_admin_tech_turns", 0)))
	if int(unit.get_meta("rimes_admin_e6_binary_turns", 0)) > 0:
		buffs.append("• E6 Раймса ПА (%d х.): Бинарный урон +10%%." % int(unit.get_meta("rimes_admin_e6_binary_turns", 0)))
	if int(unit.get_meta("lenskaya_e2_buff_turns", 0)) > 0:
		buffs.append("• E2 Ленской (%d х.): пробитие всех сопр. +20%%, Бинарный урон +40%%." % int(unit.get_meta("lenskaya_e2_buff_turns", 0)))
	if int(unit.get_meta("sql_injection_turns", 0)) > 0:
		buffs.append("• SQL-инъекция (%d х.): следующая атака повысит получаемый атакованными целями Бинарный урон на +42%%." % int(unit.get_meta("sql_injection_turns", 0)))
	if int(unit.get_meta("past_me_binary_dmg_turns", 0)) > 0:
		buffs.append("• Прошлая «Я» (%d х.): наносимый Бинарный урон повышен на +35%%." % int(unit.get_meta("past_me_binary_dmg_turns", 0)))
	if unit.get_meta("light_cone_id", "") == "thus_fell_past_me" and int(unit.get_meta("past_me_emergency_cd", 0)) > 0:
		buffs.append("• Перезарядка «И так пала прошлая \"Я\"»: %d х." % int(unit.get_meta("past_me_emergency_cd", 0)))

	if unit.has_meta("bloom_defender_crit_turns") and int(unit.get_meta("bloom_defender_crit_turns", 0)) > 0:
		buffs.append("• Защитница цветущей земли (%d х.): Крит. урон повышен на +30%%." % int(unit.get_meta("bloom_defender_crit_turns", 0)))

	if unit.has_meta("level24_crit_turns") and int(unit.get_meta("level24_crit_turns", 0)) > 0:
		buffs.append("• Зеркальный резонанс (%d х.): Крит. урон повышен на +35%%." % int(unit.get_meta("level24_crit_turns", 0)))

	if unit.has_meta("level36_crit_turns") and int(unit.get_meta("level36_crit_turns", 0)) > 0:
		buffs.append("• Кристаллический щит (%d х.): Крит. урон повышен на +30%%." % int(unit.get_meta("level36_crit_turns", 0)))

	if unit.has_meta("kyle_crit_buff_turns") and int(unit.get_meta("kyle_crit_buff_turns", 0)) > 0:
		buffs.append("• Воодушевление восстания (%d х.): Крит. шанс +30%%, Крит. урон +60%%." % int(unit.get_meta("kyle_crit_buff_turns", 0)))

	if unit.has_meta("kyle_veil_active") and bool(unit.get_meta("kyle_veil_active", false)):
		var v_stacks: int = int(unit.get_meta("kyle_veil_stacks", 0))
		buffs.append("• Завеса восстания x%d: уязвимости заблокированы, получаемый урон снижен на 40%%. Атаки Духов Памяти снимают по 2 стака." % v_stacks)

	if unit.has_meta("insurgent_preparing_riot") and bool(unit.get_meta("insurgent_preparing_riot", false)):
		buffs.append("• Подготовка бунта: готовит атаку «Кровавый бунт». Пробитие уязвимости прервёт подготовку!")
	
	# Статусы Айзека • Права администратора
	if unit.id == "isaac_admin":
		var h_turns := int(unit.get_meta("isaac_hacked_turns", 0))
		if h_turns > 0:
			buffs.append("• Состояние «Взлом» (%d х.): Базовая атака и Навык Q усилены. (След 1: Бинарный урон пати +20%%)." % h_turns)
		var t2_turns := int(unit.get_meta("isaac_admin_trace2_atk_turns", 0))
		if t2_turns > 0:
			buffs.append("• След 2 (Навык E) (%d х.): Сила атаки повышена на +30%%." % t2_turns)
			
	# Конусы версии 1.1 в панели Инфо союзников
	var active_lc_id: String = unit.get_meta("light_cone_id", "")
	match active_lc_id:
		"quarantine":
			buffs.append("• Поместить в карантин (конус): Сверхспособность владельца продвигает действия всех союзников на 24%.")
		"corrupted_save":
			buffs.append("• Повреждённое сохранение (конус): СКР владельца +18%%, старт боя +10 Векторов.")
		"server_crash_moment":
			buffs.append("• Момент, когда падают сервера (конус): Бинарный урон +40%%.")
		"echoes_of_the_past":
			if unit.has_meta("echoes_spd_buff_turns") and int(unit.get_meta("echoes_spd_buff_turns", 0)) > 0:
				buffs.append("• Конус Отголоски прошлого (%d х.): Скорость повышена на +40%%." % int(unit.get_meta("echoes_spd_buff_turns", 0)))
		"save_the_world_plan":
			var plan_stacks: int = int(unit.get_meta("save_world_plan_stacks", 0))
			if plan_stacks > 0:
				var plan_turns: int = int(unit.get_meta("save_world_plan_turns", 0))
				buffs.append("• Проработка плана x%d/10 (%d х.): СА повышена на +%d%%. При 10 стаках FUA всей пати +20%%." % [plan_stacks, plan_turns, plan_stacks * 4])
		"edge_of_existence":
			var edge_stacks: int = int(unit.get_meta("edge_existence_stacks", 0))
			if edge_stacks > 0:
				buffs.append("• Рубеж Бытия x%d/6: Крит. шанс повышен на +%d%% за атаки." % [edge_stacks, edge_stacks * 3])
				
			var current_spd: float = unit.stats.get_effective_spd()
			if current_spd > 120.0:
				var excess_spd: float = current_spd - 120.0
				var speed_stacks: int = clampi(int(excess_spd / 10.0), 0, 4)
				if speed_stacks > 0:
					buffs.append("• Скорость Рубежа x%d/4: базовые/навык урон +%d%%, КУ ультимейта +%d%%." % [speed_stacks, speed_stacks * 5, speed_stacks * 15])
		"first_minutes_of_war":
			buffs.append("• Первые минуты войны (конус): Получаемый урон снижен на 20%, ульт восстанавливает 20% макс. ХП.")
		"history_soaked_in_blood":
			buffs.append("• История, вымоченная в крови (конус): СА повышена на +40%.")
			var b_stacks: int = int(unit.get_meta("blood_soaked_dmg_red_stacks", 0))
			buffs.append("• Получаемый урон уменьшен на %d%%. Источник: История, вымоченная в крови" % mini(b_stacks * 3, 30))
			var b_rec := int(float(unit.get_meta("blood_soaked_recorded_dmg", 0.0)))
			buffs.append("• Записанный урон: %d. Следующая Сверхспособность владельца нанесёт ветряной урон каждому поражённому врагу в размере 130%% от записанного значения (200%%, если на поле 1 живой противник). Этот урон не может быть критическим." % b_rec)
		"why_did_you_remember_me":
			buffs.append("• Почему ты вспомнила меня? (конус): СА повышена на +40%.")
			if bool(unit.get_meta("remember_me_in_position", false)):
				var rec_out := int(float(unit.get_meta("remember_me_recorded_outgoing", 0.0)))
				var bonus_20 := int(float(rec_out) * 0.20)
				var elem_str := String(CombatConstants.ELEMENT_NAMES.get(unit.element, "своего типа")).to_lower()
				buffs.append("• Занять позицию: накоплено %d урона. Следующая атака с нанесением урона нанесёт +20%% (%d ед.) %s урона, распределённого поровну между поражёнными целями." % [rec_out, bonus_20, elem_str])
		"behind_the_curtains":
			buffs.append("• Выход из-за кулис (конус): Крит. шанс +22%. При трате Зеро восстанавливает 20% от потраченных Зеро в виде энергии.")
			if unit.has_meta("btc_err_turns") and int(unit.get_meta("btc_err_turns", 0)) > 0:
				buffs.append("• Выход из-за кулис [Антиматерия] (%d х.): Скорость восстановления энергии +10%%." % int(unit.get_meta("btc_err_turns", 0)))
			if unit.has_meta("btc_atk_buff_turns") and int(unit.get_meta("btc_atk_buff_turns", 0)) > 0:
				buffs.append("• Выход из-за кулис (%d х.): Сила атаки +30%% (от траты Зеро)." % int(unit.get_meta("btc_atk_buff_turns", 0)))
		"i_will_become_god":
			buffs.append("• Я стану богом (конус): Базовая скорость +12. При нанесении урона накладывает статус «Поклонение» (ЗАЩ -30%, союзники восстанавливают 3 Зеро при атаке цели).")
		"farewell_before_awakening":
			buffs.append("• Прощание перед пробуждением (конус): Эффект пробития повышен на +50%. Атака восстанавливает 8 ед. энергии (1 раз за ход).")
		"last_summer":
			buffs.append("• Последнее лето (конус): Урон бонус-атак повышен на +30%. Накладывает «Закрой глаза» при FUA.")
		"alone_again":
			buffs.append("• И вновь я один (конус): Макс. HP повышено на +30%. При потере HP в свой ход даёт «Искупление» (игнор 30% защиты на 2 хода). Ульт продвигает действие на 12%.")
		"solo_dinner":
			buffs.append("• Ужин в одного (конус): При пробитии уязвимости следующее действие пробившего продвигается на 30%, а ЭП повышается на +20% на 1 ход (1 раз за ход владельца).")
		"carefree_days":
			buffs.append("• Беспечные деньки (конус): В начале боя СКР +18% на 3 хода. После Сверхспособности СА всех союзников +20% на 1 ход.")
		"unfading_star":
			buffs.append("• Неугасающая звезда (конус): ЭП +60%, старт боя +50 энергии. Режимы «День» / «Ночь».")
		"world_destroyers_gathering":
			buffs.append("• Собрание уничтожителей мира (конус): Крит. урон +24%. При пробитии уязвимости владельцем ЭП +24% на 2 хода.")
		"synthesis_of_sins":
			buffs.append("• Синтез грехов (конус): ЭП +60%. В начале хода +10 Зеро. Атаки наносят доп. ветряной урон пробития (20% / 50% по пробитым; +25% при трате Зеро).")
		"she_who_loves_love":
			var swll_active := unit.get_effective_be() >= 2.40
			buffs.append("• Та, кто любит любовь (конус): ЭП +48%%. При ЭП ≥ 240%% [%s]: ВЭ +10%%, урон Суперпробития всех союзников +14%%." % ("АКТИВНО" if swll_active else "не активно"))
		"communication_i_believed_in":
			var nl_on := bool(unit.get_meta("new_life_active", false))
			var nl_c := int(unit.get_meta("new_life_basic_count", 0))
			buffs.append("• Общение, в которое я верила (конус): ЭП +60%%, старт боя +30 ЭН. «Новая жизнь»: %s." % (("активно (%d/2 БА -> +50%% продвижения)" % nl_c) if nl_on else "ожидает Сверхспособность"))
		"doomed_recipient":
			var sep_s := int(unit.get_meta("sepsis_stacks", 0))
			var sep_cd := int(unit.get_meta("sepsis_cooldown_turns", 0))
			var cd_txt := (" (перезарядка: %d х.)" % sep_cd) if sep_cd > 0 else ""
			buffs.append("• Обречённый реципиент (конус): «Сепсис» %d/6%s (на 6 ур. снимает контроль и продвигает действие на 100%%; перезарядка 1 ход)." % [sep_s, cd_txt])
					
	if unit.has_meta("solo_dinner_be_turns") and int(unit.get_meta("solo_dinner_be_turns", 0)) > 0:
		buffs.append("• Ужин в одного (%d х.): Эффект пробития повышен на +20%%." % int(unit.get_meta("solo_dinner_be_turns", 0)))
	if unit.has_meta("wdg_be_buff_turns") and int(unit.get_meta("wdg_be_buff_turns", 0)) > 0:
		buffs.append("• Собрание уничтожителей мира (%d х.): Эффект пробития повышен на +24%%." % int(unit.get_meta("wdg_be_buff_turns", 0)))
	if float(unit.get_meta("she_who_loves_love_sb_bonus", 0.0)) > 0.0:
		buffs.append("• Та, кто любит любовь (конус союзника): Урон Суперпробития повышен на +14%.")
	if unit.has_meta("carefree_days_spd_turns") and int(unit.get_meta("carefree_days_spd_turns", 0)) > 0:
		buffs.append("• Беспечные деньки (%d х.): Скорость повышена на +18%%." % int(unit.get_meta("carefree_days_spd_turns", 0)))
	if unit.has_meta("carefree_days_team_atk_turns") and int(unit.get_meta("carefree_days_team_atk_turns", 0)) > 0:
		buffs.append("• Беспечные деньки (%d х.): Сила атаки повышена на +20%%." % int(unit.get_meta("carefree_days_team_atk_turns", 0)))
	if String(unit.get_meta("unfading_star_mode", "")) == "day":
		buffs.append("• Статус «День» (Неугасающая звезда): Скорость повышена на +14%. Сменится на «Ночь» после применения Сверхспособности.")
	elif String(unit.get_meta("unfading_star_mode", "")) == "night":
		buffs.append("• Статус «Ночь» (Неугасающая звезда): Урон пробития и суперпробития владельца и духа памяти повышен на +15% до конца боя.")
	elif unit.has_meta("owner_unit"):
		var o_unit: CombatUnit = unit.get_meta("owner_unit") as CombatUnit
		if o_unit != null and String(o_unit.get_meta("unfading_star_mode", "")) == "night":
			buffs.append("• Статус «Ночь» (Неугасающая звезда владельца): Урон пробития и суперпробития повышен на +15% до конца боя.")
	elif unit is Memosprite:
		var ms_o: CombatUnit = (unit as Memosprite).owner
		if ms_o != null and String(ms_o.get_meta("unfading_star_mode", "")) == "night":
			buffs.append("• Статус «Ночь» (Неугасающая звезда владельца): Урон пробития и суперпробития повышен на +15% до конца боя.")
					
	if unit.has_meta("crimson_tears_atk_pct") and float(unit.get_meta("crimson_tears_atk_pct", 0.0)) > 0.0:
		var ct_pct: float = float(unit.get_meta("crimson_tears_atk_pct", 0.0)) * 100.0
		buffs.append("• [color=green]Баффы Басни о Багровых Слезах (вечный)[/color]: СА повышена на +%.0f%% за побежденных врагов." % ct_pct)
		
	if unit.get_meta("light_cone_id", "") == "moment_of_happiness":
		buffs.append("• [color=green]Конус Мгновение счастья (вечный)[/color]: Базовая сила атаки повышена на +40%.")
	
	# Баффы Сары • Права администратора
	if unit.has_meta("sara_ult_res_pen_turns") and int(unit.get_meta("sara_ult_res_pen_turns", 0)) > 0:
		buffs.append("• Пробитие сопротивления Сары (%d х.): +20%% ко ВСЕМ типам сопротивления." % int(unit.get_meta("sara_ult_res_pen_turns", 0)))
	if unit.has_meta("sara_e1_spd_turns") and int(unit.get_meta("sara_e1_spd_turns", 0)) > 0:
		buffs.append("• Ускорение Сары Е1 (%d х.): Скорость повышена на +30%%." % int(unit.get_meta("sara_e1_spd_turns", 0)))
	
	if unit.has_meta("dasha_ult_binary_turns") and int(unit.get_meta("dasha_ult_binary_turns", 0)) > 0:
		buffs.append("• Протокол Даши (%d х.): Бинарный урон отряда повышен на +50%%." % int(unit.get_meta("dasha_ult_binary_turns", 0)))
		
	if unit.has_meta("dasha_e6_binary_turns") and int(unit.get_meta("dasha_e6_binary_turns", 0)) > 0:
		buffs.append("• Консоль [E6] (%d х.): Бинарный урон повышен на +30%%." % int(unit.get_meta("dasha_e6_binary_turns", 0)))
		
	# Отображение бонуса от Цифрового следа (прочность щитов)
	if unit.has_meta("dasha_digital_footprint") and int(unit.get_meta("dasha_digital_footprint", 0)) > 0:
		var fp: int = int(unit.get_meta("dasha_digital_footprint", 0))
		buffs.append("• Цифровой след x%d/30: прочность щитов повышена на +%d%%." % [fp, fp * 3])

	# Статусы Катарины
	if unit.has_meta("katarina_just_a_memory_turns") and int(unit.get_meta("katarina_just_a_memory_turns", 0)) > 0:
		buffs.append("• «Лишь воспоминание» (%d х.): Невосприимчивость к любому урону! При выходе восстановит 50 энергии." % int(unit.get_meta("katarina_just_a_memory_turns", 0)))
	if bool(unit.get_meta("katarina_prove_it_active", false)):
		buffs.append("• «Докажи» [Катарина]: Скорость +40% (сбрасывается при получении урона).")
	if unit.has_meta("katarina_q_ally_atk_buff_turns") and int(unit.get_meta("katarina_q_ally_atk_buff_turns", 0)) > 0:
		buffs.append("• «Вкус крови» [Катарина] (%d х.): Сила атаки +15%%." % int(unit.get_meta("katarina_q_ally_atk_buff_turns", 0)))

	# Статусы Доцевой • Багровые слёзы
	if bool(unit.get_meta("doceva_tears_zone_active", false)):
		var z_turns: int = int(unit.get_meta("doceva_tears_zone_turns", 0))
		buffs.append("• Защитная Зона [Доцева] (%d х.): перенаправление урона союзников на Доцеву." % z_turns)
	if unit.has_meta("doceva_tears_guarded_immune") and bool(unit.get_meta("doceva_tears_guarded_immune")):
		buffs.append("• Защита Зоны [Доцева]: Иммунитет к урону (100% урона перенаправляется в Доцеву). Крит. шанс повышен на 20%.")
	if unit.has_meta("doceva_tears_ally_damage_reduced") and bool(unit.get_meta("doceva_tears_ally_damage_reduced")):
		buffs.append("• Защита Зоны [Доцева]: Получаемый урон уменьшен на 70% (перенаправляется в Доцеву).")
	if unit.has_meta("doceva_tears_atk_buff_pct") and float(unit.get_meta("doceva_tears_atk_buff_pct", 0.0)) > 0.0:
		var pct_val: int = int(float(unit.get_meta("doceva_tears_atk_buff_pct", 0.0)) * 100.0)
		buffs.append("• «Закрой глаза» [Доцева]: СА всех союзников +%d%%." % pct_val)
	if bool(unit.get_meta("doceva_tears_e4_active", false)):
		buffs.append("• Эйдолон 4 Доцевой: Максимальное ХП +30% во время действия Зоны.")

	# Бафф Следа 1 Катарины (для союзников Небытия и самой Катарины)
	if unit.is_ally:
		var kat_ref: CombatUnit = null
		for ally in allies:
			if ally is CombatUnit and ally.is_alive() and ally.id == "katarina":
				kat_ref = ally
				break
		if kat_ref != null:
			if kat_ref.eidolon >= 6:
				buffs.append("• След 1 Катарины (E6): Крит. урон повышен на +100% (источник: Катарина).")
			elif unit.id == "katarina" or unit.path == CombatConstants.Path.NIHILITY:
				var nihility_count := 0
				for ally in allies:
					if ally is CombatUnit and ally.is_alive() and ally.path == CombatConstants.Path.NIHILITY:
						nihility_count += 1
				var cd_pct := 0
				match nihility_count:
					1: cd_pct = 10
					2: cd_pct = 30
					3: cd_pct = 70
					4: cd_pct = 80
					_: cd_pct = 80 if nihility_count > 4 else 0
				if cd_pct > 0:
					buffs.append("• След 1 Катарины: Крит. урон повышен на +%d%% за %d союзник(ов) Пути Небытия (источник: Катарина)." % [cd_pct, nihility_count])
		
	# Статусы Ленской • Хранитель небес
	if unit.has_meta("lenskaya_enhanced_basic_turns") and int(unit.get_meta("lenskaya_enhanced_basic_turns", 0)) > 0:
		buffs.append("• Усиленная базовая атака (%d х.): 6 ударов по 30%% СА (всего 180%% СА), истощение 30 стойкости." % int(unit.get_meta("lenskaya_enhanced_basic_turns", 0)))
	if unit.has_meta("lenskaya_ult_be_turns") and int(unit.get_meta("lenskaya_ult_be_turns", 0)) > 0:
		buffs.append("• Эффект пробития (%d х.): собственный ЭП +40%% (Сверхспособность Ленской)." % int(unit.get_meta("lenskaya_ult_be_turns", 0)))
	if unit.has_meta("lenskaya_trace2_be_turns") and int(unit.get_meta("lenskaya_trace2_be_turns", 0)) > 0:
		buffs.append("• Эффект пробития (%d х.): +40%% ЭП от Сверхспособности Ленской (След 2)." % int(unit.get_meta("lenskaya_trace2_be_turns", 0)))

	# =========================================================================
	# СТАТУСЫ КОНСОЛИ И САРЫ • ПРАВА АДМИНИСТРАТОРА
	# =========================================================================
	if unit.is_ally:
		# 1. Поиск Сары Админа на поле боя
		var sara_adm_ref: CombatUnit = null
		for ally in allies:
			if ally is CombatUnit and ally.id == "sara_admin" and ally.is_alive():
				sara_adm_ref = ally
				break
				
		# 2. Считывание текущего пула Векторов Консоли
		var console_vectors: int = 0
		for ally in allies:
			if ally is CombatUnit:
				if ally.has_meta("console_vectors"):
					console_vectors = maxi(console_vectors, int(ally.get_meta("console_vectors", 0)))
				if ally.has_meta("isaac_vectors"):
					console_vectors = maxi(console_vectors, int(ally.get_meta("isaac_vectors", 0)))
					
		# БАФФ 1: Повышение Бинарного урона от Векторов (+1% за каждый Вектор)
		if console_vectors > 0:
			buffs.append("• Протокол Векторов: Бинарный урон повышен на [color=cyan]+%d%%[/color] (от %d Векторов Консоли). Крит. урон Бинарных атак снижен на 50%%." % [console_vectors, console_vectors])
			
		# БАФФ 2: Зона Сары «Среда разработки» (динамический расчет от скорости Сары выше 100)
		if sara_adm_ref and int(sara_adm_ref.get_meta("sara_dev_env_turns", 0)) > 0:
			var env_turns: int = int(sara_adm_ref.get_meta("sara_dev_env_turns", 0))
			var spd_over: float = maxf(sara_adm_ref.stats.get_effective_spd() - 100.0, 0.0)
			var env_bonus: int = int(minf(spd_over, 60.0))
			buffs.append("• Среда разработки (%d х.) [Сара]: Бинарный урон повышен на [color=cyan]+%d%%[/color] (от скорости Сары выше 100)." % [env_turns, env_bonus])

		# БАФФ 3: След 3 Сары (при 30+ Векторах)
		if sara_adm_ref and console_vectors >= 30:
			buffs.append("• След 3 Сары (30+ Векторов): Крит. шанс [color=green]+20%[/color], Крит. урон [color=green]+50%[/color].")

	# Ускорение Е1 Сары
	if unit.has_meta("sara_e1_spd_turns") and int(unit.get_meta("sara_e1_spd_turns", 0)) > 0:
		buffs.append("• Ускорение Сары Е1 (%d х.): Скорость повышена на +30%%." % int(unit.get_meta("sara_e1_spd_turns", 0)))

	# Пробитие сопротивления от ультимейта Сары
	if unit.has_meta("sara_ult_res_pen_turns") and int(unit.get_meta("sara_ult_res_pen_turns", 0)) > 0:
		buffs.append("• Пробитие сопротивления Сары (%d х.): +20%% ко ВСЕМ типам сопротивления." % int(unit.get_meta("sara_ult_res_pen_turns", 0)))

	# Техника Сары
	if unit.has_meta("sara_tech_binary_turns") and int(unit.get_meta("sara_tech_binary_turns", 0)) > 0:
		buffs.append("• Техника Сары (%d х.): Бинарный урон повышен на [color=cyan]+30%%[/color]." % int(unit.get_meta("sara_tech_binary_turns", 0)))

	# Статусы Сёдзи • Лебединое озеро
	if unit.id == "shoji_swan":
		var stance: String = String(unit.get_meta("shoji_swan_stance", ""))
		if stance == "virus":
			var e2_desc: String = " (E2: Бинарный урон союзников +50%, КУ +1% за Вектор)" if unit.eidolon >= 2 else ""
			buffs.append("• Стойка «Вирус» [Слот 1] (ДД): Враги получают +40%% Бинарного урона, Навык Q наносит Бинарный взрывной урон, урон ульты +40%%%s." % e2_desc)
		elif stance == "dance":
			buffs.append("• Стойка «Танец» [Слот 2-4] (Саппорт): Скорость команды +16%%, не-Бинарный урон +25%%. Весь Бинарный урон Сёдзи становится обычным. Q задерживает врагов. След 3: даёт ДД пробитие всех сопротивлений.")
		if unit.has_meta("shoji_swan_sprawl"):
			var sprawl_val: float = float(unit.get_meta("shoji_swan_sprawl", 0.0))
			var sprawl_pct: int = int(round(sprawl_val * 100.0))
			if sprawl_pct < 0:
				buffs.append("• Разрастание: Бинарный урон Сёдзи понижен на %d%% (ослабляется на 15%% каждый ход Сёдзи)." % abs(sprawl_pct))
			elif sprawl_pct == 0:
				buffs.append("• Разрастание: Штраф снят (0%%), следующий ход повысит Бинарный урон на +10%%.")
			else:
				buffs.append("• Разрастание: Наносимый Бинарный урон повышен на +%d%% (максимум)." % sprawl_pct)
		if unit.get_meta("shoji_swan_enhanced_basic", false):
			buffs.append("• Взрывной аккорд [Сёдзи]: Следующая базовая атака усилена (125%% цели / 35%% соседям, +13 Векторов).")
		if unit.has_meta("shoji_swan_trace2_spd_turns") and int(unit.get_meta("shoji_swan_trace2_spd_turns", 0)) > 0:
			buffs.append("• След 2 Сёдзи (%d х.): Скорость повышена на +20%%." % int(unit.get_meta("shoji_swan_trace2_spd_turns", 0)))

	if unit.has_meta("shoji_swan_dance_ally_buff"):
		buffs.append("• Танец Сёдзи (постоянный): Скорость повышена на +16%%, не-Бинарный урон отряда на +25%%.")

	if unit.has_meta("shoji_swan_atk_turns") and int(unit.get_meta("shoji_swan_atk_turns", 0)) > 0:
		buffs.append("• Разрядка Векторов [Сёдзи] (%d х.): Сила атаки повышена на +50%%." % int(unit.get_meta("shoji_swan_atk_turns", 0)))
				
		
	if unit.id == "joan_spirit":
		var in_spirit: bool = unit.get_meta("joan_spirit_form", false)
		var wishes: int = int(unit.get_meta("joan_last_wish", 0))
		var regrets: int = int(unit.get_meta("joan_regret", 0))
		var gold: int = int(unit.get_meta("joan_gold_remnants", 0))
		
		if in_spirit:
			buffs.append("• Форма духа: урон по Жоану снижен на 40%, открыт весь арсенал умений.")
		if wishes > 0:
			buffs.append("• Последнее желание x%d/12: энергия для активации Сверхспособности." % wishes)
		if regrets > 0:
			buffs.append("• Сожаление x%d/7: расходуется на применение Навыка E." % regrets)
	
	# Бафф Остатков золота Жоана в панели Инфо каждого союзника
	var joan_spirit_ref: CombatUnit = null
	for ally in allies:
		if ally is CombatUnit and ally.id == "joan_spirit" and ally.is_alive():
			joan_spirit_ref = ally
			break
			
	if joan_spirit_ref and unit.is_ally:
		var gold_stacks: int = int(joan_spirit_ref.get_meta("joan_gold_remnants", 0))
		if gold_stacks > 0:
			buffs.append("• Остатки золота x%d/12 (Жоан): Сила атаки повышена на +%d%%." % [gold_stacks, gold_stacks * 4])
			
	if unit.get_meta("light_cone_id", "") == "crimson_tears":
		buffs.append("• [color=green]Конус Басня о Багровых Слезах (вечный)[/color]: Базовая сила атаки повышена на +45%.")
		
	if unit.has_meta("untargetable") and unit.get_meta("untargetable"):
		buffs.append("• Недосягаемость: враги не могут выбрать этого персонажа целью одиночных умений.")
	
	if unit.has_meta("vika_awakening_turns") and int(unit.get_meta("vika_awakening_turns", 0)) > 0:
		if unit.eidolon < 6:
			buffs.append("• Пробуждение (%d х.): наносимый Викой урон снижен на 20%%, Вика восстанавливает 30%% от своего макс. хп в начале каждого хода" % int(unit.get_meta("vika_awakening_turns", 0)))
		else:
			buffs.append("• Пробуждение (%d х.): наносимый Викой урон УВЕЛИЧЕН на 20%%, Вика восстанавливает 30%% от своего макс. хп в начале каждого хода" % int(unit.get_meta("vika_awakening_turns", 0)))
		
	if unit.has_meta("keloist_command_stacks") and int(unit.get_meta("keloist_command_stacks", 0)) > 0:
		var command: int = int(unit.get_meta("keloist_command_stacks", 0))
		buffs.append("• Командование x%d/20: Крит.шанс Келойста повышен на +%d%%, Сила атаки союзников повышена на +%d%% от СА Келойста." % [command, command * 3, command * 2])
		
	if unit.has_meta("keloist_orthoshield_turns") and int(unit.get_meta("keloist_orthoshield_turns", 0)) > 0:
		buffs.append("• Ортощит (%d х.): получаемый урон снижен на 40%%, сила атаки повышена на 20%%. Нанесение урона союзником вызывает огненную атаку Келойста." % int(unit.get_meta("keloist_orthoshield_turns", 0)))
		
	if unit.has_meta("adversary_buff_turns"):
		var adv_t: int = int(unit.get_meta("adversary_buff_turns", 0))
		if adv_t > 0:
			buffs.append("• [color=green]Конус Нападение (%d х.)[/color]: Крит. шанс повышен на 24%%." % adv_t)
			
	if unit.has_meta("weakness_concentration") and unit.get_meta("weakness_concentration"):
		buffs.append("• Концентрация на слабости: следующая базовая атака Каори станет усиленной.")
		
	if unit.has_meta("in_fog_buff") and unit.get_meta("in_fog_buff"):
		buffs.append("• В тумане (усиление): следующая атака нанесет на 100% больше Физ. урона.")
		
	if unit.has_meta("circle_dance") and unit.get_meta("circle_dance"):
		buffs.append("• Танец кругов: усилена базовая атака, открыт доступ к Навыку Q и Сверхспособности.")
	
	# === НАЙДИТЕ И ДОБАВЬТЕ ЭТОТ БЛОК В СЕКЦИЮ БАФФОВ МЕТОДА get_statuses_text() ===
	if unit.id == "valramors" or unit.element == CombatConstants.Element.QUANTUM:
		# Находим живого Валраморса в вашей пати
		var valramors_ref: CombatUnit = null
		for ally in allies:
			if ally.is_alive() and ally.id == "valramors":
				valramors_ref = ally
				break
				
		if valramors_ref:
			var q_count := 0
			for ally in allies:
				if ally.is_alive() and ally.element == CombatConstants.Element.QUANTUM:
					q_count += 1
					
			if valramors_ref.eidolon >= 2:
				var pen_val := 30.0 if q_count >= 2 else 20.0
				buffs.append("• Е2 Валраморса (%d Квант. союзн.): Сопротивление ВСЕМ типам урона у всех врагов снижено на -%.0f%%." % [q_count, pen_val])
			else:
				var pen_val := 0.0
				if q_count >= 4: pen_val = 30.0
				elif q_count >= 3: pen_val = 20.0
				elif q_count >= 2: pen_val = 10.0
				if pen_val > 0.0:
					buffs.append("• След 1 Валраморса (%d Квант. союзн.): Квантовое пробитие сопротивления всей команды повышено на +%.0f%%." % [q_count, pen_val])
					
	if unit.has_meta("overload_turns") and int(unit.get_meta("overload_turns", 0)) > 0:
		buffs.append("• Перегрузка (%d ход.): Навык Q не потребляет ОН, а бонус-атаки наносят огромный урон." % int(unit.get_meta("overload_turns", 0)))
		
	if unit.has_meta("pirouette_stacks") and int(unit.get_meta("pirouette_stacks", 0)) > 0:
		buffs.append("• Пируэт x%d/3: при накоплении 3 стаков проводит моментальную бонус-атаку." % int(unit.get_meta("pirouette_stacks", 0)))
		
	if unit.has_meta("hell_armor") and unit.get_meta("hell_armor"):
		buffs.append("• Адская броня: получаемый рыцарем урон снижен на 40%. Пробитие разрушит броню и нанесет x2 урон.")

	if unit.has_meta("server_virus_firewall") and int(unit.get_meta("server_virus_firewall", 0)) > 0:
		var fw := int(unit.get_meta("server_virus_firewall", 0))
		buffs.append("• Файрвол x%d/4: не-Бинарный урон снижен на 25%%. Разрушается каждым ударом Бинарного урона." % fw)
	
	if unit.has_meta("inevitable_fall_wrath_turns") and int(unit.get_meta("inevitable_fall_wrath_turns", 0)) > 0:
		var wrath_turns: int = int(unit.get_meta("inevitable_fall_wrath_turns", 0))
		buffs.append("• Проявление Гнева (%d х.) [color=yellow](конус)[/color]: наносимый урон повышен на +30%%, но в начале своего хода персонаж теряет 1%% от макс. ХП." % wrath_turns)
		
	if unit.has_meta("milena_be_buff"):
		var be_val: float = float(unit.get_meta("milena_be_buff", 0.0)) * 100.0
		buffs.append("• Талант Милены: Эффект пробития повышен на +%.0f%%." % be_val)

	if unit.has_meta("mnema_reverence_stacks") and int(unit.get_meta("mnema_reverence_stacks", 0)) > 0:
		var mn_stk: int = int(unit.get_meta("mnema_reverence_stacks", 0))
		buffs.append("• Почитание памяти x%d/4 [color=yellow](конус «Нити мнемы»)[/color]: наносимый урон повышен на +%d%%." % [mn_stk, mn_stk * 8])

	if unit.has_meta("burned_page_turns") and int(unit.get_meta("burned_page_turns", 0)) > 0:
		var bp_t: int = int(unit.get_meta("burned_page_turns", 0))
		buffs.append("• Сгоревшая страница (%d х.) [color=yellow](конус)[/color]: скорость повышена на +8%%, макс. HP повышено на +15%%." % bp_t)

	if unit.get_meta("light_cone_id", "") == "let_past_stay_behind":
		buffs.append("• Пусть прошлое остаётся позади [color=yellow](конус)[/color]: Крит. урон повышен на +36%%.")
	if unit.has_meta("redemption_turns") and int(unit.get_meta("redemption_turns", 0)) > 0:
		buffs.append("• Искупление (%d х.) [color=yellow](конус «И вновь я один»)[/color]: игнорирование 30%% защиты врагов." % int(unit.get_meta("redemption_turns", 0)))

	if unit.has_meta("milena_overtone_spd_active") and unit.get_meta("milena_overtone_spd_active", false):
		buffs.append("• Бафф Обертона (Милена): Скорость повышена на 15%, Сила атаки увеличена на 30%")
		
	if unit.has_meta("vika_e_atk_buff"):
		var vika_e_buff: float = float(unit.get_meta("vika_e_atk_buff", 0.0))
		var vika_e_turns: float = float(unit.get_meta("vika_e_atk_turns", 0.0))
		buffs.append("• Бафф Навыка Е (Вика): Сила атаки увеличена на %d единиц на %d хода" % [vika_e_buff, vika_e_turns])
		
	if unit.has_meta("second_chance_active") and int(unit.get_meta("second_chance_active", 0)) > 0:
		buffs.append("• Второй шанс (Милена След 3): если персонаж убьет врага на этом ходу, он исцелит 20%% макс. ХП!")
	
	if unit.has_meta("lenskaya_manipulation") and int(unit.get_meta("lenskaya_manipulation", 0)) > 0:
		var manipulation: int = int(unit.get_meta("lenskaya_manipulation", 0))
		var stat_stacks: int = int(clampi(manipulation, 0, 15))
		buffs.append("• Манипуляция x%d: Крит.шанс Ленской +%d%%, урон всех бонус-атак +%d%% (стаки свыше 15 усиливают урон Е)." % [manipulation, stat_stacks * 5, stat_stacks * 6])
	
	if unit.has_meta("valramors_corruption_transfer") and bool(unit.get_meta("valramors_corruption_transfer")):
		buffs.append("• Передача порчи: следующая атака этого союзника по противникам срежет их защиту на -40% на 3 хода.")
	if unit.has_meta("valramors_tech_ignore_turns") and int(unit.get_meta("valramors_tech_ignore_turns", 0)) > 0:
		buffs.append("• Техника Валраморса (%d х.): союзник игнорирует 15%% защиты противников." % int(unit.get_meta("valramors_tech_ignore_turns", 0)))
	
	if unit.has_meta("lenskaya_stinger_turns") and int(unit.get_meta("lenskaya_stinger_turns", 0)) > 0:
		buffs.append("• Состояние «Жало» (%d х.): базовая атака и Q Ленской усилены." % int(unit.get_meta("lenskaya_stinger_turns", 0)))
		
	if unit.has_meta("lenskaya_tech_fua_buff_turns") and int(unit.get_meta("lenskaya_tech_fua_buff_turns", 0)) > 0:
		buffs.append("• Бафф Техники Ленской (%d х.): урон бонус-атак союзников повышен на 40%%." % int(unit.get_meta("lenskaya_tech_fua_buff_turns", 0)))
	
	if unit.has_meta("musienko_annihilation_active") and unit.get_meta("musienko_annihilation_active", false):
		var spd_b := int(float(unit.get_meta("musienko_annihilation_spd_bonus", 0.0)))
		var e2_desc := " (Здоровье ограничено до 60%, бессмертие от врагов)" if unit.eidolon >= 2 else ""
		buffs.append("• Аннигиляция бытия: Навыки Q усилены, скорость повышен на +%d ед.%s." % [spd_b, e2_desc])
		
	if unit.has_meta("musienko_retribution_stacks") and int(unit.get_meta("musienko_retribution_stacks", 0)) > 0:
		buffs.append("• Кровавое возмездие x%d/6: при накоплении 6 стаков проводит АоЕ бонус-атаку и исцеляется на 30%%." % int(unit.get_meta("musienko_retribution_stacks", 0)))
		
	if unit.has_meta("musienko_e4_cd_turns") and int(unit.get_meta("musienko_e4_cd_turns", 0)) > 0:
		buffs.append("• Е4 Мусиенко (%d х.): Крит. урон повышен на +60%%." % int(unit.get_meta("musienko_e4_cd_turns", 0)))
		
	if unit.id == "dotseva":
		var cal_stacks: int = int(unit.get_meta("dotseva_calibration_stacks", 0))
		if cal_stacks > 0:
			var cal_turns: int = int(unit.get_meta("dotseva_calibration_turns", 0))
			var max_stacks: int = 30
			if unit.eidolon >= 2:
				max_stacks = 40
			buffs.append("• Калибровка x%d/%d (%d х.): наносит урон при максимуме." % [cal_stacks, max_stacks, cal_turns])
			
		var fog_turns: int = int(unit.get_meta("dotseva_fog_turns", 0))
		if fog_turns > 0:
			var e4_desc: String = ""
			if unit.eidolon >= 4:
				e4_desc = " (СА увеличена на +%d ед. от Е4)" % (cal_stacks * 35)
			buffs.append("• Состояние «Лёгкий туман» (%d х.): базовые умения Доцевой усилены%s." % [fog_turns, e4_desc])
			
	if unit.id == "milena":
		var overtone: int = int(unit.get_meta("milena_overtone_turns", 0))
		if overtone > 0:
			buffs.append("• Обертон (%d х.): СА союзников повышена на 30%% от СА Милены, скорость на 15%%. Пробитие задерживает цель на доп. 50%%." % overtone)
	
	if unit.id == "jeff":
		var active_jeff := unit.has_meta("jeff_make_noise_active") and bool(unit.get_meta("jeff_make_noise_active"))
		if active_jeff:
			buffs.append("• Статус «Пошумите!»: базовая атака любого союзника спровоцирует АоЕ-хил и Бонус-атаку Джеффа.")
		if unit.has_meta("jeff_trace3_heal_turns") and int(unit.get_meta("jeff_trace3_heal_turns", 0)) > 0:
			buffs.append("• Бафф хилла от Следа 3 (%d х.): исходящее исцеление Джеффа повышено на +20%%." % int(unit.get_meta("jeff_trace3_heal_turns", 0)))
		
	if unit.has_meta("faction_crit_bonus"):
		var cr_val: float = float(unit.get_meta("faction_crit_bonus", 0.0)) * 100.0
		buffs.append("• Синергия Обреченных: Крит. шанс повышен на +%.0f%%." % cr_val)
	
	# Синергии Консоли
	if unit.has_meta("faction_console_spd"):
		buffs.append("• Синергия Консоли [2]: скорость повышена на +10%.")
	if unit.has_meta("faction_console_full_access"):
		buffs.append("• Синергия Консоли [4]: Бинарный урон повышен на +20%.")

	# Бафф Следа 3 Сары (30+ Векторов)
	var sara_adm_ref: CombatUnit = null
	for ally in allies:
		if ally is CombatUnit and ally.id == "sara_admin" and ally.is_alive():
			sara_adm_ref = ally
			break
			
	if sara_adm_ref and unit.is_ally:
		var v_count: int = int(unit.get_meta("console_vectors", 0))
		if v_count >= 30:
			buffs.append("• След 3 Сары (30+ Векторов): Крит. шанс [color=green]+20%[/color], Крит. урон [color=green]+50%[/color].")

	if unit.has_meta("sara_ult_res_pen_turns") and int(unit.get_meta("sara_ult_res_pen_turns", 0)) > 0:
		buffs.append("• Пробитие сопротивления Сары (%d х.): +20%% ко ВСЕМ типам сопротивления." % int(unit.get_meta("sara_ult_res_pen_turns", 0)))
	if unit.has_meta("sara_e1_spd_turns") and int(unit.get_meta("sara_e1_spd_turns", 0)) > 0:
		buffs.append("• Ускорение Сары Е1 (%d х.): Скорость повышена на +30%%." % int(unit.get_meta("sara_e1_spd_turns", 0)))
	if unit.has_meta("sara_tech_binary_turns") and int(unit.get_meta("sara_tech_binary_turns", 0)) > 0:
		buffs.append("• Техника Сары (%d х.): Бинарный урон повышен на +30%%." % int(unit.get_meta("sara_tech_binary_turns", 0)))
		
	if unit.has_meta("faction_chaos_atk_hp"):
		buffs.append("• Синергия Рассвета Хаоса: СА и макс. ХП повышены на +15%.")
		
	if unit.has_meta("faction_empyrean_atk"):
		buffs.append("• Синергия Эмпирейцев: сила атаки повышена на +30%.")
		
	if unit.has_meta("faction_empyrean_crit_turns") and int(unit.get_meta("faction_empyrean_crit_turns", 0)) > 0:
		var turns: int = int(unit.get_meta("faction_empyrean_crit_turns", 0))
		buffs.append("• Синергия Эмпирейцев [4] (%d х.): Крит. шанс зафиксирован на 100%%!" % turns)
		
	if unit.has_meta("faction_academy_spd"):
		buffs.append("• Синергия Академии [2]: скорость всех союзников повышена на +8%.")
		
	if unit.has_meta("academy_dmg_bonus_turns") and int(unit.get_meta("academy_dmg_bonus_turns", 0)) > 0:
		var turns: int = int(unit.get_meta("academy_dmg_bonus_turns", 0))
		buffs.append("• Синергия Академии [3] (%d х.): наносимый урон повышен на +30%% (от лечения/щита)." % turns)
	
	# Вывод стаков новых наборов реликвий версии 1.1
	if unit.has_meta("relic_galilean_stacks") and int(unit.get_meta("relic_galilean_stacks", 0)) > 0:
		var g_stacks: int = int(unit.get_meta("relic_galilean_stacks", 0))
		buffs.append("• Сет Галилеянина x%d/8 (%d х.): СА повышена на +%d%% за тики бонус-атак." % [g_stacks, int(unit.get_meta("relic_galilean_turns", 0)), g_stacks * 4])
		
	if unit.has_meta("relic_silhouette_stacks") and int(unit.get_meta("relic_silhouette_stacks", 0)) > 0:
		var s_stacks: int = int(unit.get_meta("relic_silhouette_stacks", 0))
		buffs.append("• Сет Силуэта x%d/5: Сила атаки повышена на +%d%% за получение ударов." % [s_stacks, s_stacks * 5])
		
	if unit.has_meta("relic_sin_stacks") and int(unit.get_meta("relic_sin_stacks", 0)) > 0:
		var s_stacks: int = int(unit.get_meta("relic_sin_stacks", 0))
		buffs.append("• Сет Принявшего грех x%d/6 (%d х.): Крит. шанс повышен на +%d%% за потери здоровья." % [s_stacks, int(unit.get_meta("relic_sin_turns", 0)), s_stacks * 5])
		
	# --- РЕЖИМ «ТЕСТОВАЯ СРЕДА» ---
	if TeamConfig.is_test_mode_battle and unit.is_ally:
		var raw_cr := _get_raw_dynamic_crit_rate(unit, allies)
		if raw_cr > 1.0:
			var excess_cr := (raw_cr - 1.0) * 100.0
			var gained_cd := excess_cr * 1.5
			buffs.append("• 🧪 Тестовая среда: КШ зафиксирован на 100%% (+%.1f%% КШ конвертировано в +%.1f%% КУ)." % [excess_cr, gained_cd])
		else:
			buffs.append("• 🧪 Тестовая среда: Крит. шанс зафиксирован на 100%.")

	# --- ПЛАНАРНЫЕ РЕЛИКВИИ: ПАССИВНЫЕ ЭФФЕКТЫ ---
	var dyn_cr: float = _get_dynamic_crit_rate(unit, allies)
	var dyn_ehr: float = _get_dynamic_ehr(unit)

	# 1. Другая сторона вселенной: Крит. шанс >= 70% -> +20% урон базовой атаки и навыков
	if unit.has_meta("has_set_other_side_universe") or String(unit.get_meta("planar_set", "")) == "other_side_universe":
		if dyn_cr >= 0.70:
			buffs.append("• Другая сторона вселенной [Планарный сет]: Крит. шанс >= 70%% (сейчас %.0f%%) -> урон базовой атаки и навыков повышен на +20%%." % [dyn_cr * 100.0])

	# 2. Сияющий Детройт: Скорость >= 120 -> +12% СА
	if unit.has_meta("has_set_detroit") or String(unit.get_meta("planar_set", "")) == "detroit":
		var eff_spd: float = unit.stats.get_effective_spd()
		if eff_spd >= 120.0:
			buffs.append("• Сияющий Детройт [Планарный сет]: Скорость >= 120 (сейчас %d) -> сила атаки повышена на +12%%." % int(eff_spd))

	# 3. Краснодар - сердце апокалипсиса: Крит. шанс >= 50% -> +15% урон ульты и бонус-атак
	if unit.has_meta("has_set_krasnodar") or String(unit.get_meta("planar_set", "")) == "krasnodar":
		if dyn_cr >= 0.50:
			buffs.append("• Краснодар [Планарный сет]: Крит. шанс >= 50%% (сейчас %.0f%%) -> урон сверхспособности и бонус-атак повышен на +15%%." % [dyn_cr * 100.0])

	# 4. Лаборатория сгинувшего края: Скорость носителя >= 120 -> +8% СА всей пати
	var lost_edge_count: int = 0
	for ally in allies:
		if ally is CombatUnit and ally.is_alive():
			if (ally.has_meta("has_set_lost_edge") or String(ally.get_meta("planar_set", "")) == "lost_edge") and ally.stats.get_effective_spd() >= 120.0:
				lost_edge_count += 1
	if lost_edge_count > 0 and unit.is_ally:
		buffs.append("• Лаборатория края [Планарный сет]: Скорость носителя >= 120 -> сила атаки всех союзников повышена на +%d%%." % [lost_edge_count * 8])

	# 5. Свободный остров Япония: ШПЭ >= 50% -> +15% защиты
	if unit.has_meta("has_set_japan_island") or String(unit.get_meta("planar_set", "")) == "japan_island":
		if dyn_ehr >= 0.50:
			buffs.append("• Остров Япония [Планарный сет]: ШПЭ >= 50%% (сейчас %.0f%%) -> защита повышена на +15%%." % [dyn_ehr * 100.0])

	# 6. Погрязший в руинах Иркутск: стаки Подвига (+5% FUA за стак, при 5 стаках +25% КУ)
	if unit.has_meta("relic_irkutsk_feat_stacks") and int(unit.get_meta("relic_irkutsk_feat_stacks", 0)) > 0:
		var i_stacks: int = int(unit.get_meta("relic_irkutsk_feat_stacks", 0))
		if i_stacks >= 5:
			buffs.append("• Погрязший в руинах Иркутск [Планарный сет] (Подвиг 5/5): урон бонус-атак повышен на +25%%, крит. урон повышен на +25%%.")
		else:
			buffs.append("• Погрязший в руинах Иркутск [Планарный сет] (Подвиг %d/5): урон бонус-атак повышен на +%d%%. На 5 стаках КУ повышен на +25%%." % [i_stacks, i_stacks * 5])
		
	if unit.has_meta("relic_silhouette_spd_turns") and int(unit.get_meta("relic_silhouette_spd_turns", 0)) > 0:
		buffs.append("• Сет Силуэта (%d х.): Скорость повышена на +20 ед. за совершение Казни." % int(unit.get_meta("relic_silhouette_spd_turns", 0)))
		
	if unit.has_meta("relic_bereft_spd_turns") and int(unit.get_meta("relic_bereft_spd_turns", 0)) > 0:
		buffs.append("• Сет Исследователя отнятого будущего (%d х.): Скорость повышена на +12%%." % int(unit.get_meta("relic_bereft_spd_turns", 0)))

	# 7. Сет: След из повреждённых строк (игнорирование защиты)
	if unit.has_meta("damaged_strings_def_ignore_turns") and int(unit.get_meta("damaged_strings_def_ignore_turns", 0)) > 0:
		buffs.append("• След из повреждённых строк (%d х.): Бинарный урон игнорирует 20%% защиты противника." % int(unit.get_meta("damaged_strings_def_ignore_turns", 0)))

	# 8. Сет: Дитя умирающих звёзд (бонус урона при Зеро > 40)
	if unit.has_meta("set_dying_stars_child_4"):
		var cur_z: int = int(unit.get_meta("antimatter_xaeroh", 0))
		if cur_z == 0:
			for a in allies:
				if a is CombatUnit and a.has_meta("antimatter_xaeroh"):
					cur_z = maxi(cur_z, int(a.get_meta("antimatter_xaeroh", 0)))
		if cur_z > 40:
			buffs.append("• Дитя умирающих звёзд (4 шт.): Зеро > 40 (сейчас %d) -> наносимый урон повышен на +15%%." % cur_z)
		else:
			buffs.append("• Дитя умирающих звёзд (4 шт.): Зеро <= 40 (сейчас %d) -> требуется > 40 Зеро для бонуса урона +15%%." % cur_z)

	# 9. Сет: Сервер в глубинах реальности (бонус скорости)
	if unit.has_meta("server_depths_spd_turns") and int(unit.get_meta("server_depths_spd_turns", 0)) > 0:
		buffs.append("• Сервер в глубинах реальности (%d х.): Скорость повышена на +12%%." % int(unit.get_meta("server_depths_spd_turns", 0)))

	# 10. Сет: Потайные глубины Изнанки
	if unit.is_ally:
		if unit.has_meta("has_set_inverted_depths") or String(unit.get_meta("planar_set", "")) == "inverted_depths":
			buffs.append("• Потайные глубины Изнанки (2 шт.): Сила Атаки повышена на +12%%.")
		var inv_active := false
		if unit.slot_index != 0 and (unit.has_meta("has_set_inverted_depths") or String(unit.get_meta("planar_set", "")) == "inverted_depths"):
			var f_ally: CombatUnit = null
			for a in allies:
				if a is CombatUnit and a.slot_index == 0:
					f_ally = a
					break
			if f_ally != null and f_ally.is_alive() and FactionSystem.have_shared_faction(unit.id, f_ally.id):
				inv_active = true
		elif unit.slot_index == 0:
			for a in allies:
				if a is CombatUnit and a.is_alive() and a != unit and a.slot_index != 0:
					if (a.has_meta("has_set_inverted_depths") or String(a.get_meta("planar_set", "")) == "inverted_depths"):
						if FactionSystem.have_shared_faction(unit.id, a.id):
							inv_active = true
							break
		if inv_active:
			buffs.append("• Потайные глубины Изнанки [Планарный сет]: Синергия фракции с лидером -> наносимый урон повышен на +10%%.")

		# 11. Сет: Перебежчик тёмной стороны (4 шт.)
		if unit.has_meta("set_dark_side_defector_4"):
			var cur_be: float = unit.get_effective_be()
			if cur_be >= 1.80:
				buffs.append("• Перебежчик тёмной стороны (4 шт.): ЭП >= 180%% (сейчас %.0f%%) -> урон пробития игнорирует 10%% защиты, суперпробитие игнорирует 15%% защиты." % [cur_be * 100.0])
			elif cur_be >= 1.30:
				buffs.append("• Перебежчик тёмной стороны (4 шт.): ЭП >= 130%% (сейчас %.0f%%) -> урон пробития игнорирует 10%% защиты. При ЭП >= 180%% суперпробитие будет игнорировать 15%% защиты." % [cur_be * 100.0])
			else:
				buffs.append("• Перебежчик тёмной стороны (4 шт.): ЭП < 130%% (сейчас %.0f%%) -> требуется >= 130%% ЭП для 10%% игнорирования защиты пробитием." % [cur_be * 100.0])

		# 12. Сет: Защитница цветущей земли
		if unit.has_meta("set_bloom_defender_2"):
			var has_memo := false
			for a in allies:
				if a is Memosprite and a.is_alive() and a.owner == unit:
					has_memo = true
					break
			if has_memo:
				buffs.append("• Защитница цветущей земли (2 шт.): Дух Памяти активен -> Скорость повышена на +6%%.")
			else:
				buffs.append("• Защитница цветущей земли (2 шт.): Требуется активный Дух Памяти для бонуса Скорости +6%%.")

		# 13. Сет: Восставший Краснодар [Планарный сет]
		if unit.has_meta("has_set_risen_krasnodar") or String(unit.get_meta("planar_set", "")) == "risen_krasnodar":
			var has_memo_or_summon := bool(unit.get_meta("has_summoned_entity", false))
			for a in allies:
				if a is Memosprite and a.is_alive() and a.owner == unit:
					has_memo_or_summon = true
					break
			if has_memo_or_summon:
				buffs.append("• Восставший Краснодар [Планарный сет]: Дух Памяти/призыв на поле -> Крит. урон повышен на +32%% (суммарно +48%% КУ).")
			else:
				buffs.append("• Восставший Краснодар [Планарный сет]: Требуется Дух Памяти или призванное существо для доп. бонуса +32%% КУ (+16%% КУ базово).")

		# 14. Сет: Замурованный под руинами штаб [Планарный сет]
		if unit.has_meta("has_set_ruins_hq") or String(unit.get_meta("planar_set", "")) == "ruins_hq":
			var cur_spd: float = unit.stats.get_effective_spd()
			if cur_spd >= 145.0:
				buffs.append("• Замурованный под руинами штаб [Планарный сет]: Скорость >= 145 (сейчас %d) -> Эффект пробития повышен ещё на +20%% (суммарно +36%% ЭП)." % int(cur_spd))
			else:
				buffs.append("• Замурованный под руинами штаб [Планарный сет]: Скорость < 145 (сейчас %d) -> требуется >= 145 Скорости для +20%% ЭП (+16%% ЭП базово)." % int(cur_spd))

		# 15. Планарная сфера: бонус стихийного урона
		var check_unit: CombatUnit = unit
		if unit is Memosprite and (unit as Memosprite).owner != null:
			check_unit = (unit as Memosprite).owner
		if check_unit.has_meta("relic_dmg_bonus") and float(check_unit.get_meta("relic_dmg_bonus", 0.0)) > 0.0:
			var elem_dmg_val: float = float(check_unit.get_meta("relic_dmg_bonus", 0.0))
			var el_type: String = String(check_unit.get_meta("relic_elemental_type", ""))
			var elem_name_str := ""
			match el_type:
				"phys_dmg": elem_name_str = "физического"
				"ice_dmg": elem_name_str = "ледяного"
				"fire_dmg": elem_name_str = "огненного"
				"wind_dmg": elem_name_str = "ветряного"
				"lightning_dmg": elem_name_str = "электрического"
				"quantum_dmg": elem_name_str = "квантового"
				"imaginary_dmg": elem_name_str = "мнимого"
			if elem_name_str != "":
				if unit is Memosprite:
					buffs.append("• Планарная сфера (от владельца): Бонус %s урона +%.0f%%." % [elem_name_str, elem_dmg_val * 100.0])
				else:
					buffs.append("• Планарная сфера: Бонус %s урона +%.0f%%." % [elem_name_str, elem_dmg_val * 100.0])
		
	var lc_id: String = unit.get_meta("light_cone_id", "")
	if lc_id != "":
		if lc_id == "multiplication":
			buffs.append("   [color=green]=> Эффект активен:[/color] исходящее исцеление повышено на 25%.")
		elif lc_id == "medical_smell":
			var smell_turns: int = int(unit.get_meta("medical_smell_healing_turns", 0))
			if smell_turns > 0:
				buffs.append("   [color=green]=> Исходящее исцеление повышено на 24%%[/color] после ульты (%d ходов осталось)." % smell_turns)
				
	if unit.has_meta("archive_buff_turns"):
		var arch_t: int = int(unit.get_meta("archive_buff_turns", 0))
		if arch_t > 0:
			buffs.append("• [color=green]Конус Архив (%d х.)[/color]: СА повышена на 30%% после активации Сверхспособности." % arch_t)

	if unit.has_meta("flow_of_blood_atk_stacks"):
		var f_stks: int = int(unit.get_meta("flow_of_blood_atk_stacks", 0))
		if f_stks > 0:
			buffs.append("• [color=green]Течение крови (x%d)[/color]: СА повышена на +%d%% за Бонус-атаки." % [f_stks, f_stks * 5])
			
	for ally in allies:
		if ally != unit and ally.is_alive() and unit.is_ally:
			var ally_lc: String = ally.get_meta("light_cone_id", "")
			if ally_lc == "better_world" and ally.element == unit.element:
				buffs.append("• [color=green]Бафф: Я создам лучший мир[/color] (от %s): Наносимый урон повышен на 20%% (совпадение элементов)." % ally.display_name)
				
	if unit.has_meta("arseniy_q_turns") and int(unit.get_meta("arseniy_q_turns", 0)) > 0:
		var q_turns: int = int(unit.get_meta("arseniy_q_turns", 0))
		var q_pct: float = float(unit.get_meta("arseniy_q_atk_percent", 0.0)) * 100.0
		var q_flat: float = float(unit.get_meta("arseniy_q_atk_flat", 0.0))
		buffs.append("• [color=green]Усиление Q Арсения (%d ход.)[/color]: СА +%d%% и +%d ед. (независимый бафф)." % [q_turns, int(q_pct), int(q_flat)])

	var shield_val: float = float(unit.get_meta("shield_value", 0.0))
	if shield_val > 0.0:
		var sh_turns: int = int(unit.get_meta("shield_turns", 0))
		var sh_src: String = String(unit.get_meta("shield_source", "Код"))
		buffs.append("• Щит (%d ход.): поглощает до %d ед. урона%s." % [sh_turns, int(shield_val), _src(sh_src)])
		
	# ИСПРАВЛЕНО: Учет динамических стаков таланта Данилла в панели информации
	var def_buff_pct: float = 0.0
	if unit.has_meta("danill_talent_stacks"):
		def_buff_pct += 0.10 * float(unit.get_meta("danill_talent_stacks", 0))
	if unit.has_meta("danill_trace3_def_buff") and bool(unit.get_meta("danill_trace3_def_buff")):
		def_buff_pct += 0.30
		
	if unit.has_meta("danill_taunt_turns") and int(unit.get_meta("danill_taunt_turns", 0)) > 0:
		buffs.append("• Провокация (%d ход.): все атаки врагов направлены на Данилла." % int(unit.get_meta("danill_taunt_turns", 0)))
	
	if unit.has_meta("lc_leak_turns") and int(unit.get_meta("lc_leak_turns", 0)) > 0:
				buffs.append("• Конус Утечка (%d х.): Шанс попадания эффектов (ШПЭ) повышен на +40%%." % int(unit.get_meta("lc_leak_turns", 0)))
	
	if unit.get_meta("light_cone_id", "") == "touch_waking_world":
		var debt_stacks: int = int(unit.get_meta("mutual_debt_stacks", 0))
		buffs.append("• Статус «Общий долг» x%d/5: скорость восстановления энергии пати увеличена на %d%%." % [debt_stacks, debt_stacks * 2])
		
	if unit.has_meta("crimson_tears_spd_turns") and int(unit.get_meta("crimson_tears_spd_turns", 0)) > 0:
		buffs.append("• Скорость от Басни багровых слез (%d х.): скорость повышена на +40%%." % int(unit.get_meta("crimson_tears_spd_turns", 0)))
		
	if unit.has_meta("meta_spd_stacks") and int(unit.get_meta("meta_spd_stacks", 0)) > 0:
		buffs.append("• Бафф Идеального Метаморфоза x%d/3: скорость повышена на +%d ед. за атаки." % [int(unit.get_meta("meta_spd_stacks", 0)), int(unit.get_meta("meta_spd_stacks", 0)) * 6])
	
	if unit.id == "rimes":
		var r_stacks := int(unit.get_meta("rimes_talent_stacks", 0))
		var r_max := 6 if unit.eidolon >= 1 else 4
		if r_stacks > 0:
			# ИСПРАВЛЕНО: Изменено отображение с 8% до 6% за стак
			buffs.append("• Талант x%d/%d: Скорость +%d%%, пробитие сопр. +%d%%." % [r_stacks, r_max, r_stacks * 10, r_stacks * 6])
		if r_stacks == r_max:
			buffs.append("• Талант (МАКСИМУМ): Крит. шанс повышен на +35%.")
		if unit.has_meta("rimes_isolation_target"):
			buffs.append("• Вечная Изоляция: Крит. урон +80%, Крит. шанс +20%. Иммунитет к урону от других врагов.")
	if unit.id == "joan":
		var stacks := int(unit.get_meta("joan_coffee_liqueur_stacks", 0))
		buffs.append("• Кофейный ликёр x%d/2: тратится на проведение FUA, когда атаки союзников бьют всех врагов на поле." % stacks)

	# =========================================================================
	# СТАТУСЫ И БАФФЫ ВЕЛЬЗЕВУЛ И ЛЕНСКОЙ ЯА (АНТИМАТЕРИЯ)
	# =========================================================================
	if unit.id == "velzebul":
		if bool(unit.get_meta("velzebul_in_offering", false)):
			buffs.append("• Стойка «Подношение»: базовая атака усилена (восстанавливает 5 Зеро, 0 ОН), сбор Грешных сердец.")
		var v_hearts: int = int(unit.get_meta("velzebul_sinful_hearts", 0))
		if v_hearts > 0:
			buffs.append("• Грешные сердца x%d/4: Сверхспособность разблокируется при 4 сердцах (След 3: Скорость Вельзевул +%d%%)." % [v_hearts, v_hearts * 10])
		if bool(unit.get_meta("velzebul_e_enhanced", false)):
			buffs.append("• Усиленный Навык E (1 ОН): наносит взрывной урон и накладывает «Печать Вельзевула» на 3 хода.")
		if unit.has_meta("velzebul_e4_spd_turns") and int(unit.get_meta("velzebul_e4_spd_turns", 0)) > 0:
			buffs.append("• Эйдолон 4 Вельзевул (%d х.): Скорость повышена на +30%%." % int(unit.get_meta("velzebul_e4_spd_turns", 0)))

	# Баффы от присутствия Вельзевул для команды:
	if unit.is_ally:
		var velz_team_ref: CombatUnit = null
		for ally in allies:
			if ally is CombatUnit and ally.id == "velzebul" and ally.is_alive():
				velz_team_ref = ally
				break
		if velz_team_ref != null:
			# След 3: +10% СА за каждое сердце союзникам Антиматерии
			if _is_antimatter_member(unit):
				var h_cnt: int = int(velz_team_ref.get_meta("velzebul_sinful_hearts", 0))
				if h_cnt > 0:
					buffs.append("• След 3 Вельзевул (Грешные сердца x%d): Сила атаки повышена на +%d%%." % [h_cnt, mini(h_cnt * 10, 40)])
			# Талант: +5% КШ, +10% КУ всем союзникам за каждые 30 Зеро
			var cur_z: int = int(unit.get_meta("antimatter_xaeroh", 0))
			if cur_z == 0 and velz_team_ref.has_meta("antimatter_xaeroh"):
				cur_z = int(velz_team_ref.get_meta("antimatter_xaeroh", 0))
			var z_tiers: int = mini(6, int(floor(float(cur_z) / 30.0)))
			if z_tiers > 0:
				buffs.append("• Талант Вельзевул (%d Зеро): Крит. шанс +%d%%, Крит. урон +%d%%." % [cur_z, z_tiers * 5, z_tiers * 10])
			if velz_team_ref.eidolon >= 6 and cur_z > 30:
				buffs.append("• Эйдолон 6 Вельзевул (%d Зеро): Наносимый урон всех союзников +%d%%." % [cur_z, cur_z - 30])

	if unit.has_meta("velzebul_ult_antimatter_dmg_turns") and int(unit.get_meta("velzebul_ult_antimatter_dmg_turns", 0)) > 0:
		buffs.append("• Сверхспособность Вельзевул (%d х.): наносимый урон повышен на +40%%." % int(unit.get_meta("velzebul_ult_antimatter_dmg_turns", 0)))

	if unit.has_meta("velzebul_tech_dmg_turns") and int(unit.get_meta("velzebul_tech_dmg_turns", 0)) > 0:
		buffs.append("• Техника Вельзевул (%d х.): наносимый урон повышен на +15%%." % int(unit.get_meta("velzebul_tech_dmg_turns", 0)))

	# Марина • Хранитель небес:
	if unit.has_meta("marina_sk_link_turns") and int(unit.get_meta("marina_sk_link_turns", 0)) > 0:
		var link_t: int = int(unit.get_meta("marina_sk_link_turns", 0))
		var link_cr: float = float(unit.get_meta("marina_sk_link_crit_rate", 0.0)) * 100.0
		var linked_target: CombatUnit = unit.get_meta("marina_sk_linked_ally", null)
		var t_name: String = linked_target.display_name if linked_target else "Цель"
		buffs.append("• Связь Марины (%d х., цель: %s): Крит. шанс +%.1f%% (След 1: КУ +20%%)." % [link_t, t_name, link_cr])
	elif unit.has_meta("marina_sk_linked_by") or (unit is Memosprite and unit.owner != null and unit.owner.has_meta("marina_sk_linked_by")):
		var marina_src: CombatUnit = unit.get_meta("marina_sk_linked_by") if unit.has_meta("marina_sk_linked_by") else unit.owner.get_meta("marina_sk_linked_by")
		if marina_src != null and int(marina_src.get_meta("marina_sk_link_turns", 0)) > 0:
			var link_t: int = int(marina_src.get_meta("marina_sk_link_turns", 0))
			var link_cr: float = float(marina_src.get_meta("marina_sk_link_crit_rate", 0.0)) * 100.0
			var e4_str := ", Э4: игнорирование защиты 18%" if marina_src.eidolon >= 4 else ""
			buffs.append("• Под связью Марины (%d х.): Крит. шанс +%.1f%%, Крит. урон +20%%%s." % [link_t, link_cr, e4_str])

	if unit.has_meta("marina_sk_elysium_zone_turns") and int(unit.get_meta("marina_sk_elysium_zone_turns", 0)) > 0:
		buffs.append("• Зона «Элизиум» (%d х.): Все враги получают +30%% урона. При атаках союзников враг с наибольшим ХП получает доп. урон." % int(unit.get_meta("marina_sk_elysium_zone_turns", 0)))

	# Раймс • Восхождение:
	if unit.id == "rimes_ascension":
		var c_val := float(unit.get_meta("crescendo_stacks", 0.0))
		buffs.append("• Крещендо: %.1f%%/100%% (Сверхспособность доступна при 100%%)." % c_val)
		var t_st := int(unit.get_meta("talent_dmg_stacks", 0))
		if t_st > 0:
			var t_turns := int(unit.get_meta("talent_dmg_turns", 0))
			buffs.append("• Талант Раймса (%d х.): Наносимый урон повышен на +%d%% (стаков: %d/3)." % [t_turns, t_st * 15, t_st])
		var r_turns := int(unit.get_meta("rimes_rupture_zone_turns", 0))
		if r_turns > 0:
			buffs.append("• Зона «Разрыв» (%d х.): Все враги имеют -20%% сопротивления; при Зеро > 50 даёт КУ." % r_turns)

	if unit.id == "antimatter_paws" or (unit is Memosprite and (unit as Memosprite).definition != null and (unit as Memosprite).definition.id == "antimatter_paws"):
		var ch := int((unit as Memosprite).get_charge()) if unit is Memosprite and (unit as Memosprite).charge_comp != null else 1
		buffs.append("• Заряды Лап: %d/4 (макс. ХП +%d%%)." % [ch, (ch - 1) * 15])
		var p_t3 := int(unit.get_meta("paws_trace3_stacks", 0))
		if p_t3 > 0:
			buffs.append("• След 3 Лап: Наносимый урон +%d%% (стаков: %d/6)." % [p_t3 * 5, p_t3])

	if unit is Memosprite:
		var has_ego_talent := false
		for ally in allies:
			if ally is CombatUnit and ally.is_alive() and ally.id == "marina_sky_guardian":
				var ego_sp: Memosprite = MemospriteSystem.get_sprite(ally, null)
				if ego_sp != null and ego_sp.is_alive():
					has_ego_talent = true
					break
		if has_ego_talent:
			buffs.append("• Талант Эго: Крит. урон повышен на +30% + 13% от КУ Эго.")
		if unit.has_meta("marina_sk_e6_dmg_buff_turns"):
			buffs.append("• Эйдолон 6 Марины (1 х.): Наносимый урон духов памяти +50%.")

	# Статусы Ленской ЯА
	if unit.id == "lenskaya_antimatter":
		var am_st: String = String(unit.get_meta("lenskaya_am_stance", "none"))
		if am_st == "keeper":
			buffs.append("• Форма «Хранитель Ничто»: Навык Q совершает 7 ударов с бонусом от скорости. След 1: вход даёт +1 ОН, расход Зеро даёт +5 ЭН.")
		elif am_st == "warrior":
			buffs.append("• Форма «Воин небытия»: Навык Q бьёт по площади и казнит врагов (<10% ХП) при выходе из изнанки.")
		if bool(unit.get_meta("lenskaya_am_in_inverted", false)):
			buffs.append("• Состояние «В изнанке»: полная недосягаемость для атак противников до следующего действия.")
		if unit.has_meta("lenskaya_am_atk_buff_turns") and int(unit.get_meta("lenskaya_am_atk_buff_turns", 0)) > 0:
			buffs.append("• Выход из изнанки (%d х.): Сила атаки повышена на +40%%." % int(unit.get_meta("lenskaya_am_atk_buff_turns", 0)))
		if unit.has_meta("lenskaya_am_spd_buff_turns") and int(unit.get_meta("lenskaya_am_spd_buff_turns", 0)) > 0:
			buffs.append("• Скорость Хранителя (%d х.): Скорость повышена (30%% от скорости команды)." % int(unit.get_meta("lenskaya_am_spd_buff_turns", 0)))

	# Баффы Ленской ЯА союзникам
	if unit.has_meta("lenskaya_am_team_atk_turns") and int(unit.get_meta("lenskaya_am_team_atk_turns", 0)) > 0:
		var am_atk_f: int = int(float(unit.get_meta("lenskaya_am_team_atk_boost", 0.0)))
		buffs.append("• Благословение Хранителя (%d х.): Сила атаки повышена на +%d ед. (30%% от СА Ленской)." % [int(unit.get_meta("lenskaya_am_team_atk_turns", 0)), am_atk_f])

	if unit.has_meta("antimatter_crit_dmg_turns") and int(unit.get_meta("antimatter_crit_dmg_turns", 0)) > 0:
		var am_cd_val: int = int(float(unit.get_meta("antimatter_crit_dmg_bonus", 0.0)) * 100.0)
		buffs.append("• Резонанс Антиматерии (%d х.): Крит. урон повышен на +%d%% за расход Зеро." % [int(unit.get_meta("antimatter_crit_dmg_turns", 0)), am_cd_val])
	
	# Баффы Сангинии Ял
	if unit.id == "sanguinia":
		var waves := int(unit.get_meta("sanguinia_waves", 0))
		buffs.append("• Журчание волн (%d/47 стаков): урон бонус-атак всего отряда повышен на +%d%%. На 47 продвигает сильнейшего на 100%% с +100%% к урону." % [waves, waves * 2])
		if unit.has_meta("sanguinia_e4_atk_turns") and int(unit.get_meta("sanguinia_e4_atk_turns", 0)) > 0:
			buffs.append("• Эйдолон 4 (%d х.): Сила атаки повышена на +40%%." % int(unit.get_meta("sanguinia_e4_atk_turns", 0)))
		if unit.has_meta("sanguinia_e2_dmg_turns") and int(unit.get_meta("sanguinia_e2_dmg_turns", 0)) > 0:
			buffs.append("• Эйдолон 2 (%d х.): Наносимый урон повышен на +60%%." % int(unit.get_meta("sanguinia_e2_dmg_turns", 0)))

	if unit.has_meta("sanguinia_q_atk_turns") and int(unit.get_meta("sanguinia_q_atk_turns", 0)) > 0:
		buffs.append("• Поддержка Сангинии (Навык Q) (%d х.): Сила атаки повышена на +40%%." % int(unit.get_meta("sanguinia_q_atk_turns", 0)))

	if unit.has_meta("sanguinia_prep_atk_turns") and int(unit.get_meta("sanguinia_prep_atk_turns", 0)) > 0:
		var txt := "• «Готовьтесь...» (%d х.): Сила атаки повышена на +60%%." % int(unit.get_meta("sanguinia_prep_atk_turns", 0))
		if unit.has_meta("sanguinia_prep_ignore_def_attack"):
			txt += " Следующая атака игнорирует 20% защиты (След 2)."
		buffs.append(txt)

	if unit.has_meta("sanguinia_tech_spd_turns") and int(unit.get_meta("sanguinia_tech_spd_turns", 0)) > 0:
		buffs.append("• Техника Сангинии (%d х.): Скорость повышена на +15 ед." % int(unit.get_meta("sanguinia_tech_spd_turns", 0)))

	if unit.has_meta("sanguinia_talent_dmg_boost"):
		buffs.append("• Талант Сангинии (47 стаков): Урон следующей атаки повышен на +40%%.")
	
	# Баффы Сатоми
	if unit.id == "satomi":
		var lust_s := int(unit.get_meta("satomi_lust_stacks", 0))
		var lust_t := int(unit.get_meta("satomi_lust_turns", 0))
		if lust_s > 0 and lust_t > 0:
			buffs.append("• Жажда разрушения (%d/3, %d х.): Скорость повышена на +%d%%." % [lust_s, lust_t, lust_s * 25])
		var max_tc := 20 if unit.eidolon >= 6 else 10
		var tc := int(unit.get_meta("satomi_talent_charges", 0))
		buffs.append("• Заряды таланта Сатоми (%d/%d): 3-й удар «Пылающей гордыни» наносит +%d%% доп. урона пробития и истощает %.1f ед. стойкости." % [tc, max_tc, 100 + tc * 40, 2.0 + float(tc) * 1.5])
		if bool(unit.get_meta("satomi_antimatter_burst", false)):
			var sm := int(unit.get_meta("satomi_smoldering_charges", 0))
			var e1_txt := " E1: Игнор 15%% защиты." if unit.eidolon >= 1 else ""
			buffs.append("• Выброс антиматерии («Тлеющие воспоминания»: %d/3): Эффективность пробития +75%%, Эффект пробития +70%%. Усиленная Базовая атака «Пылающая гордыня» активна; Навыки и Ульт заблокированы.%s" % [sm, e1_txt])
		if bool(unit.get_meta("satomi_skill_e_disabled", false)):
			buffs.append("• Навык E отключён (вновь активируется после Сверхспособности — След 1).")

	if bool(unit.get_meta("satomi_e4_aura_active", false)):
		buffs.append("• Эйдолон 4 Сатоми (Выброс антиматерии): Скорость +12%, наносимый урон пробития +20%.")

	if float(unit.get_meta("light_devourers_break_bonus", 0.0)) > 0.0:
		var ld_b := int(round(float(unit.get_meta("light_devourers_break_bonus", 0.0)) * 100.0))
		buffs.append("• Фракция «Пожиратели света»: Урон пробития и Суперпробития повышен на +%d%%." % ld_b)

	# Баффы Джеффа • Пожирателя света
	if unit.id == "jeff_light_devourer":
		var j_chg := float(unit.get_meta("jeff_ld_talent_charge", 0.0))
		var sh_pct := int(floor(j_chg / 10.0))
		var perm_sh := int(round(float(unit.get_meta("jeff_ld_talent_perm_shield_boost", 0.0)) * 100.0))
		var awake_str := " [Пробуждён: щиты +%d%%, отряд +18%% Пробития/Суперпробития]" % perm_sh if bool(unit.get_meta("jeff_ld_talent_awakened", false)) else ""
		buffs.append("• Заряд таланта Джеффа (%d/350): Прочность щитов +%d%%.%s" % [int(j_chg), sh_pct, awake_str])
		if int(unit.get_meta("jeff_ld_e4_be_turns", 0)) > 0:
			buffs.append("• Эйдолон 4 Джеффа (%d х.): Эффект пробития повышен на +40%%." % int(unit.get_meta("jeff_ld_e4_be_turns", 0)))
		if unit.has_meta("jeff_ld_listener_unit"):
			var lu = unit.get_meta("jeff_ld_listener_unit")
			if lu is CombatUnit and lu.is_alive() and bool(lu.get_meta("jeff_ld_listener", false)):
				buffs.append("• След 1 Джеффа: Получает 50%% Эффекта пробития Слушателя (%s)." % lu.display_name)
	if bool(unit.get_meta("jeff_ld_listener", false)):
		buffs.append("• Слушатель (Джефф • Пожиратель света): Урон по стойкости даёт 100% заряда Таланта Джеффа; пробитие даёт Джеффу +15 ЭН и +15% урона Суперпробития.")
	if int(unit.get_meta("jeff_ld_trace2_sb_turns", 0)) > 0:
		buffs.append("• След 2 Джеффа (%d х.): Наносимый урон Суперпробития повышен на +15%%." % int(unit.get_meta("jeff_ld_trace2_sb_turns", 0)))
	if float(unit.get_meta("jeff_ld_talent_team_break_boost", 0.0)) > 0.0:
		buffs.append("• Талант Джеффа • Пожирателя света (постоянно): Урон Пробития и Суперпробития повышен на +18%.")

	# Баффы Мусиенко • Пожирателя света
	if unit.id == "musienko_light_devourer":
		var m_zt := int(unit.get_meta("musienko_ld_zone_turns", 0))
		if m_zt > 0:
			var e1_txt := " | Э1: СКР +30%, получ. урон -20%" if unit.eidolon >= 1 else ""
			var e4_txt := " | Э4: защита врагов -30%" if unit.eidolon >= 4 else ""
			buffs.append("• Зона «Молчание Бытия» (%d х.): Эфф. пробития команды +10%%, Мусиенко +20%%; ЭП +60%%; игнор уязвимостей; фин. урон пробития +10%%, Суперпробития +10%%; Базовая атака усилена%s%s." % [m_zt, e1_txt, e4_txt])
		var m_ts := int(unit.get_meta("musienko_ld_talent_stacks", 0))
		var m_tt := int(unit.get_meta("musienko_ld_talent_turns", 0))
		if m_ts > 0 and m_tt > 0:
			buffs.append("• Талант Мусиенко • Пожирателя света x%d/10 (%d х.): Урон пробития и Суперпробития повышен на +%d%%." % [m_ts, m_tt, m_ts * 3])
		var m_t3 := float(unit.get_meta("musienko_ld_trace3_atk_pct", 0.0))
		var m_t3_tgh := float(unit.get_meta("musienko_ld_trace3_tgh_pct", 0.0))
		if m_t3 > 0.0:
			buffs.append("• След 3 Мусиенко • Пожирателя света: СА +%d%%, урон по стойкости +%d%% за союзников «Пожирателей света»." % [int(round(m_t3 * 100.0)), int(round(m_t3_tgh * 100.0))])
		var m_cd_conv: float = maxf(0.0, unit.stats.get_effective_crit_dmg(unit.statuses))
		if unit.has_meta("antimatter_crit_dmg_turns") and int(unit.get_meta("antimatter_crit_dmg_turns", 0)) > 0:
			m_cd_conv += float(unit.get_meta("antimatter_crit_dmg_bonus", 0.0))
		if unit.has_meta("musienko_ld_external_cd_buff"):
			m_cd_conv += float(unit.get_meta("musienko_ld_external_cd_buff", 0.0))
		if unit.eidolon >= 2:
			buffs.append("• Талант + Э2: Крит. урон (%d%%) сохранён и дополнительно даёт +%d%% Эффекта пробития (1/3)." % [int(round(m_cd_conv * 100.0)), int(round(m_cd_conv * 100.0 / 3.0))])
			var b_cd := 100 if unit.eidolon >= 6 else 40
			buffs.append("• Э%d Мусиенко • Пожирателя света: +%d%% КШ от ЭП; Пробитие и Суперпробитие могут быть критическими (+%d%% КУ)." % [6 if unit.eidolon >= 6 else 2, int(round(unit.get_effective_be() * 20.0)), b_cd])
		else:
			buffs.append("• Конвертация Таланта: %d%% Крит. урона преобразовано в +%d%% Эффекта пробития (1/3)." % [int(round(m_cd_conv * 100.0)), int(round(m_cd_conv * 100.0 / 3.0))])
	elif float(unit.get_meta("musienko_ld_zone_we_applied", 0.0)) > 0.0:
		buffs.append("• Зона «Молчание Бытия» (Мусиенко • Пожиратель света): Эффективность пробития стойкости +10%.")
	# Баффы Наамы • Пожирательницы света
	if int(unit.get_meta("naama_ld_q_turns", 0)) > 0:
		var nq_be := int(round(float(unit.get_meta("naama_ld_q_be_val", 0.0)) * 100.0))
		buffs.append("• Навык Q Наамы • ПС (%d х.): ЭП +%d%%, Эффективность пробития стойкости +20%%." % [int(unit.get_meta("naama_ld_q_turns", 0)), nq_be])
	if int(unit.get_meta("naama_ld_lord_turns", 0)) > 0:
		var nl_be := int(round(float(unit.get_meta("naama_ld_lord_be_val", 0.0)) * 100.0))
		var nl_sb := int(round(float(unit.get_meta("naama_ld_lord_sb_mult", 0.50)) * 100.0))
		buffs.append("• 🔥 Лорд Опустошения (%d х.): ЭП +%d%%; атаки по пробитым врагам доп. наносят +%d%% урона Суперпробития." % [int(unit.get_meta("naama_ld_lord_turns", 0)), nl_be, nl_sb])
	if int(unit.get_meta("naama_ld_non_ld_dmg_turns", 0)) > 0:
		buffs.append("• Сверхспособность Наамы • ПС (%d х.): Наносимый урон +30%%." % int(unit.get_meta("naama_ld_non_ld_dmg_turns", 0)))
	if int(unit.get_meta("naama_ld_e1_turns", 0)) > 0:
		buffs.append("• Э1 Наамы • ПС (%d х.): Наносимый урон +50%%, урон пробития и Суперпробития +30%%." % int(unit.get_meta("naama_ld_e1_turns", 0)))
	if int(unit.get_meta("naama_ld_trace3_dmg_turns", 0)) > 0:
		buffs.append("• След 3 Наамы • ПС (%d х.): Наносимый урон +30%% (Пожиратель света)." % int(unit.get_meta("naama_ld_trace3_dmg_turns", 0)))
	# Баффы Данила • Пожирателя света
	if int(unit.get_meta("danil_ld_marshal_turns", 0)) > 0:
		var m_be := int(round(float(unit.get_meta("danil_ld_trace3_be_val", 0.0)) * 100.0))
		var e1_s := ", Э1: ЗАЩ +15%%" if float(unit.get_meta("danil_ld_e1_def_pct", 0.0)) > 0.0 else ""
		buffs.append("• 🛡️ Маршал уничтожения (%d х.): При пробитии стойкости Данил • ПС наносит свой квантовый урон пробития; ЭП +%d%%%s." % [int(unit.get_meta("danil_ld_marshal_turns", 0)), m_be, e1_s])
	if int(unit.get_meta("danil_ld_ult_we_turns", 0)) > 0:
		buffs.append("• Ульт Данила • ПС (%d х.): Эффективность пробития уязвимости +10%%." % int(unit.get_meta("danil_ld_ult_we_turns", 0)))
	if int(unit.get_meta("danil_ld_talent_be_turns", 0)) > 0:
		buffs.append("• Талант Данила • ПС (%d х.): Эффект пробития +35%%." % int(unit.get_meta("danil_ld_talent_be_turns", 0)))
	if int(unit.get_meta("danil_ld_tech_brk_turns", 0)) > 0:
		buffs.append("• Техника Данила • ПС (%d х.): Урон пробития и Суперпробития +25%%." % int(unit.get_meta("danil_ld_tech_brk_turns", 0)))
	if int(unit.get_meta("danil_ld_e6_debt_turns", 0)) > 0:
		buffs.append("• 💀 Э6 Данила • ПС (осталось %d х.): Пробейте любую стойкость, иначе союзник погибнет!" % int(unit.get_meta("danil_ld_e6_debt_turns", 0)))
	if int(unit.get_meta("empyrean_dotseva_be_buff_turns", 0)) > 0:
		buffs.append("• Благословение Зеркала (Доцева, %d х.): Эффект пробития повышен на +35%%." % int(unit.get_meta("empyrean_dotseva_be_buff_turns", 0)))
	if unit.id == "empyrean_spirit_dotseva":
		if int(unit.get_meta("phase", 1)) == 1 and bool(unit.get_meta("empyrean_dotseva_tgh_locked", false)):
			buffs.append("• Неприкосновенность Эмпирейцев (Фаза 1): Уязвимости ЗАБЛОКИРОВАНЫ. НЕ убивайте Доцеву — победите Отражение!")
		var seal_s := int(unit.get_meta("empyrean_seal_stacks", 0))
		if seal_s > 0:
			buffs.append("• Небесная Печать x%d/3: Получаемый обычный урон -25%% (Пробитие/Суперпробитие не снижаются). Пробитие снимает 2 ур., Псевдостойкость — все, трата 30+ Зеро — 1 ур." % seal_s)
	if unit.id == "dotseva_reflection" and bool(unit.get_meta("reflection_shell_active", false)):
		buffs.append("• Зеркальная Оболочка: Обычный получаемый урон -35%%, но получаемый урон Пробития и Суперпробития +30%%. Снимается при пробитии.")

	# Баффы Сицир
	if unit.has_meta("sicir_lead_storm_turns") and int(unit.get_meta("sicir_lead_storm_turns", 0)) > 0:
		buffs.append("• Зона «Свинцовая буря» (%d х.): Сопротивление всех противников ко всем элементам снижено на 20%%. При нанесении урона союзниками СА цели снижается на 4%% (до 5 раз)." % int(unit.get_meta("sicir_lead_storm_turns", 0)))
	if unit.has_meta("sicir_debt_stacks") and int(unit.get_meta("sicir_debt_stacks", 0)) > 0:
		buffs.append("• Долг x%d/30: накапливается при наложении ослаблений на противников (макс. 2 за одно действие). При 30 стаках снимает контроль, восстанавливает 40%% энергии и вызывает бонус-атаку." % int(unit.get_meta("sicir_debt_stacks", 0)))
	if unit.has_meta("sicir_collector_stacks") and int(unit.get_meta("sicir_collector_stacks", 0)) > 0:
		var col_c := int(unit.get_meta("sicir_collector_stacks", 0))
		var gt5_s := " (+20% урона за >5 Коллектора)" if col_c > 5 else ""
		buffs.append("• Коллектор x%d: Базовая атака усилена до взрывной (165+20*Колл.%% / 70+12*Колл.%% СА)%s." % [col_c, gt5_s])
	if unit.has_meta("sicir_e1_atk_buff_turns") and int(unit.get_meta("sicir_e1_atk_buff_turns", 0)) > 0:
		buffs.append("• Э1 Сицир (1 х.): Сила атаки повышена на +70%%.")

	# Михаил: баффы
	if unit.has_meta("mikhail_leadership_stacks") and int(unit.get_meta("mikhail_leadership_stacks", 0)) > 0:
		var l_stacks := int(unit.get_meta("mikhail_leadership_stacks", 0))
		var is_locked := bool(unit.get_meta("mikhail_leadership_locked", false))
		var lock_str := " (Зафиксировано: +30%% ШПЭ, +15%% КШ%s)" % (", 20% игнор защиты [Э6]" if bool(unit.get_meta("mikhail_e6_def_ignore", false)) else "") if is_locked else " (1 х.)"
		buffs.append("• Лидерство x%d: Сила атаки повышена на %d%%%s" % [l_stacks, l_stacks * 2, lock_str])
	if unit.has_meta("mikhail_zone_time_stream_turns") and int(unit.get_meta("mikhail_zone_time_stream_turns", 0)) > 0:
		buffs.append("• Зона «Течение времени неостановимо» (%d х.): враги при действии получают Ошеломление. Ошеломление всех врагов вызовет бонус-атаку Михаила (130%% СА)." % int(unit.get_meta("mikhail_zone_time_stream_turns", 0)))
	if unit.has_meta("mikhail_t1_ehr_turns") and int(unit.get_meta("mikhail_t1_ehr_turns", 0)) > 0:
		buffs.append("• След 1 Михаила (%d х.): Шанс попадания эффектов повышен на +60%%." % int(unit.get_meta("mikhail_t1_ehr_turns", 0)))
	if unit.has_meta("mikhail_tech_ehr_turns") and int(unit.get_meta("mikhail_tech_ehr_turns", 0)) > 0:
		buffs.append("• Техника Михаила (%d х.): Шанс попадания эффектов повышен на +30%%." % int(unit.get_meta("mikhail_tech_ehr_turns", 0)))

	# Сара • Предвестница войны: баффы
	if unit.has_meta("sara_basic_talent_stacks") and int(unit.get_meta("sara_basic_talent_stacks", 0)) > 0:
		var s_talent_st := int(unit.get_meta("sara_basic_talent_stacks", 0))
		buffs.append("• Талант Сары x%d: Урон Базовой и Усиленной атаки +%d%%." % [s_talent_st, s_talent_st * 10])
	if unit.has_meta("sara_immersion_stacks") and int(unit.get_meta("sara_immersion_stacks", 0)) > 0:
		var im_st := int(unit.get_meta("sara_immersion_stacks", 0))
		var cr_str := " (+20% КШ)" if im_st >= 30 else ""
		buffs.append("• Погружение x%d/30: Наносимый урон +%.1f%%%s." % [im_st, float(im_st) * 1.5, cr_str])

	var sicir_ref: CombatUnit = null
	if unit.id == "sicir":
		sicir_ref = unit
	else:
		for a in allies:
			if a != null and a.is_alive() and a.id == "sicir":
				sicir_ref = a
				break
	if sicir_ref != null:
		var nihility_count := 0
		for a in allies:
			if a != null and a.is_alive() and a.path == CombatConstants.Path.NIHILITY:
				nihility_count += 1
		if nihility_count == 0 and unit.path == CombatConstants.Path.NIHILITY:
			nihility_count = 1
		var is_e6 := sicir_ref.eidolon >= 6
		var cond_solo := (nihility_count < 3) or is_e6
		var cond_team := (nihility_count >= 3) or is_e6
		if unit == sicir_ref:
			if cond_solo:
				buffs.append("• След 1 (<3 Небытия в отряде): Урон Усиленной Базовой атаки повышен на +100%%, за каждый потраченный стак Коллектора наносит доп. урон 30%% СА.")
			if cond_team:
				buffs.append("• След 1 (>=3 Небытия в отряде): Окончательный урон всех персонажей Небытия повышен на +15%%, их Скорость повышена на +40%%, стоимость Навыка E снижена на 1 ОН.")
			if unit.stats.effect_hit_rate >= 0.70:
				buffs.append("• След 3 (ШПЭ >= 70%%): Сила атаки повышена на +80%% (текущий ШПЭ: %.0f%%)." % (unit.stats.effect_hit_rate * 100.0))
		elif unit.path == CombatConstants.Path.NIHILITY and cond_team:
			buffs.append("• След 1 Сицир: Окончательный урон повышен на +15%% (источник: Сицир).")

	# Баффы Доцевой • Хранителя небес
	var dotseva_eb_self_turns := int(unit.get_meta("dotseva_empyrean_blessing_turns", 0))
	if dotseva_eb_self_turns > 0:
		var e1_str := " (E1: получаемый урон -15%)" if unit.eidolon >= 1 else ""
		buffs.append("• «Благословение Эмпирейцев» (%d х.): СА всех Хранителей небес повышена на 30%% СА Доцевой + 100%s." % [dotseva_eb_self_turns, e1_str])
	elif unit.is_ally and DotsevaSkyGuardianAbilities.is_sky_guardian(unit):
		for a in allies:
			if a is CombatUnit and a.is_alive() and a.id in ["dotseva_sky_guardian", "dotseva_sg"]:
				var eb_t := int(a.get_meta("dotseva_empyrean_blessing_turns", 0))
				if eb_t > 0:
					var atk_add := int(a.stats.atk * 0.30 + 100.0)
					buffs.append("• «Благословение Эмпирейцев» [Доцева] (%d х.): СА повышена на +%d ед. (30%% СА Доцевой + 100)." % [eb_t, atk_add])
				break
	if unit.has_meta("dotseva_fallen_star_turns") and int(unit.get_meta("dotseva_fallen_star_turns", 0)) > 0:
		var extra_res := " (+30% сопр. эффектам)" if unit.has_meta("dotseva_e4_res_applied") else ""
		buffs.append("• «Вознесись, павшая звезда» (%d х.): Скорость +12%%%s, СА Хранителей небес повышена на 40%% СА Доцевой + 180." % [
			int(unit.get_meta("dotseva_fallen_star_turns", 0)), extra_res
		])
	if unit.has_meta("dotseva_q_dmg_buff_turns") and int(unit.get_meta("dotseva_q_dmg_buff_turns", 0)) > 0:
		buffs.append("• Усиление Навыка Q Доцевой: Наносимый урон +50%% (1 х.).")
	if unit.has_meta("dotseva_tech_dmg_buff_turns") and int(unit.get_meta("dotseva_tech_dmg_buff_turns", 0)) > 0:
		buffs.append("• Техника Доцевой (%d х.): Наносимый Хранителями небес урон +15%%." % int(unit.get_meta("dotseva_tech_dmg_buff_turns", 0)))

	# Баффы новых врагов (Клякса, Искажённый крот, Разбойник Хаэтте-таун, Искажение)
	if unit.id == "haette_town_bandit" and bool(unit.get_meta("bandit_bravado", false)):
		buffs.append("• Бравада: Сила атаки повышена на +25%%, Скорость повышена на +20%%, «Залп с переулка» сжигает 1 ОН (срывается при 3+ ослаблениях).")
	if unit.id == "distorted_mole" and int(unit.get_meta("mole_burrowed_turns", 0)) > 0:
		buffs.append("• Под землёй / Панцирь помех (%d х.): входящий урон снижен на -35%% (сбито %d/3 ослаблений)." % [
			int(unit.get_meta("mole_burrowed_turns", 0)), int(unit.get_meta("mole_burrow_debuff_hits", 0))
		])
	if unit.id == "distortion_boss" and int(unit.get_meta("distortion_synthesis_stacks", 0)) > 0:
		var syn_s := int(unit.get_meta("distortion_synthesis_stacks", 0))
		buffs.append("• Неправильный синтез (%d/30): входящий урон снижен на -%.1f%%. Каждое ослабление снимает 1 ур.; при 0 ур. щит лопается (20%% макс. ХП)." % [
			syn_s, float(syn_s) * 2.5
		])
	if unit.id == "blot":
		var b_dc := _count_unit_debuffs_for_info(unit)
		if b_dc < 2:
			buffs.append("• Вязкая оболочка: входящий урон снижен на -20%% (снимается при 2+ ослаблениях).")
	if unit.id == "light_thief" and int(unit.get_meta("light_thief_stolen_stacks", 0)) > 0:
		var lt_st := int(unit.get_meta("light_thief_stolen_stacks", 0))
		buffs.append("• Украденный свет (%d/3): СА +%d%%, входящий урон от обычных героев -%d%% (Духи Памяти наносят +25%% урона и снимают 1 ур.)." % [lt_st, lt_st * 10, lt_st * 12])
	if unit.id == "empyrean_mannequin" and bool(unit.get_meta("mannequin_guard_active", false)):
		buffs.append("• Эмпирейский протокол: входящий урон от обычных персонажей снижен на -30%% (Духи Памяти игнорируют стойку, наносят +30%% урона и отключают протокол).")
	if unit.id == "tutorial_elite" and int(unit.get_meta("tutorial_barrier_stacks", 0)) > 0:
		var tb_st := int(unit.get_meta("tutorial_barrier_stacks", 0))
		buffs.append("• Учебный барьер (%d/4): входящий урон снижен на -%d%%. Призывы и атаки Духов Памяти снимают по 1 ур." % [tb_st, tb_st * 10])
	if unit.id == "beelzebub_devourer":
		var ec_st := int(unit.get_meta("beel_eclipse_stacks", 0))
		if ec_st > 0:
			buffs.append("• Затмение (%d/6): Сила атаки повышена на +%d%% (раскалывается пробитием уязвимости или «Молитвой Девы луны»)." % [ec_st, ec_st * 5])
		var cur_ph := int(unit.get_meta("phase", 1))
		if cur_ph >= 2:
			buffs.append("• Голод Пожирателя (Фаза %d/3): каждое действие понижает шкалу Насыщения на 12%%, каждые 20 ИД — на 5%% (Ультимейт — на 28%%). При 0%% — мгновенное поражение." % cur_ph)
	if bool(unit.get_meta("jeff_shared_hp_member", false)):
		buffs.append("• Общая шкала HP (Банда Джеффа): все 5 участников разделяют единый запас здоровья.")
		if String(unit.get_meta("jeff_state", "excitement")) == "caress":
			buffs.append("• Состояние «Ласки» (Полезное): в свой ход усилит или восстановит ресурсы вашей команды, после чего вернётся в «Возбуждение». Повторные атаки не сбивают «Ласки».")
		else:
			var req_jf: int = maxi(1, int(unit.get_meta("jeff_hits_to_flip", 1))) + (1 if int(unit.get_meta("jeff_backstage_fun_turns", 0)) > 0 else 0)
			var cur_jf: int = int(unit.get_meta("jeff_cur_hits", 0))
			buffs.append("• Состояние «Возбуждение» (Опасное, ударов до «Ласок»: %d/%d): использует атакующие/ослабляющие умения. Атакуйте или пробейте уязвимость, чтобы перевести в «Ласки»!" % [cur_jf, req_jf])
		if int(unit.get_meta("jeff_backstage_fun_turns", 0)) > 0:
			buffs.append("• Веселье за кулисами (%d х.): наносимый урон +25%%, требуется на +1 удар больше для перевода в «Ласки»." % int(unit.get_meta("jeff_backstage_fun_turns", 0)))
		if int(unit.get_meta("jeff_group_frenzy_stacks", 0)) > 0:
			var jf_st: int = int(unit.get_meta("jeff_group_frenzy_stacks", 0))
			buffs.append("• Накал шоу (%d/4): наносимый Бандой Джеффа урон увеличен на +%d%%." % [jf_st, jf_st * 10])
	if unit.id == "wrong_survivor":
		if not unit.statuses.toughness_broken:
			buffs.append("• Корка Антиматерии: пока уязвимость не пробита, получаемый прямой урон снижен на -25%%.")
		if int(unit.get_meta("wrong_spasm_turns", 0)) > 0:
			buffs.append("• Судорога Антиматерии (%d х.): Сила атаки повышена на +15%%." % int(unit.get_meta("wrong_spasm_turns", 0)))
	if unit.id == "corrupted_light_devourer":
		var cg_i: int = int(unit.get_meta("corrupted_glitch_stacks", 0))
		if cg_i > 0:
			buffs.append("• Глитч-панцирь (%d/4): прямой урон снижен на -%d%%. Удары по стойкости снимают по 1 ур. и дают атакующему +6 ЭН." % [cg_i, cg_i * 10])
		if bool(unit.get_meta("corrupted_overcharge_ready", false)):
			buffs.append("• Заряд Короткого замыкания: на следующем ходу обрушит групповой квантовый импульс (срывается пробитием уязвимости)!")
	
	# =========================================================================
	# 2. СБОР ОСЛАБЛЕНИЙ (ДЕБАФФОВ)
	# =========================================================================
	if unit.has_meta("anomaly_heal_shield_mult"):
		var hs := float(unit.get_meta("anomaly_heal_shield_mult", 1.0))
		if hs < 1.0:
			debuffs.append("• Аномальное истощение: исцеление и прочность щитов снижены (эффективность: %.1f%%)." % (hs * 100.0))
	if st.has_dark_seal:
		debuffs.append(
			"• Тёмная печать (%d ход.)%s: при убийстве союзник +20%% ЭН." % [
				st.dark_seal_turns, _src(st.dark_seal_source),
			],
		)
	if st.suppression_stacks > 0:
		debuffs.append(
			"• Подавление x%d (%d ход.)%s: −8%% СКР/стак, +15%% урона по цели." % [
				st.suppression_stacks, st.suppression_turns, _src(st.suppression_source),
			],
		)
	if st.toughness_broken:
		debuffs.append(
			"• Пробой стойкости%s: +20%% получаемого урона." % _src(st.toughness_break_source),
		)
	if st.break_status != "":
		debuffs.append(
			"• %s (%d ход.)%s" % [st.break_status, st.break_status_turns, _src(st.break_status_source)],
		)
	if st.entanglement_stacks > 0:
		debuffs.append(
			"• Связывание x%d%s" % [st.entanglement_stacks, _src(st.entanglement_source)],
		)
	if st.skip_next_turn:
		debuffs.append(
			"• Пропуск следующего хода (заморозка)%s." % _src(st.skip_next_turn_source),
		)
	if st.imaginary_spd_debuff_turns > 0:
		debuffs.append(
			"• Оковы (%d ход.)%s: −20%% СКР." % [st.imaginary_spd_debuff_turns, _src(st.imaginary_source)],
		)
	
	if unit.has_meta("lenskaya_bounty_turns") and int(unit.get_meta("lenskaya_bounty_turns", 0)) > 0:
		debuffs.append("• Награда за голову (%d х.): при атаке союзником Ленская немедленно проведет Бонус-атаку по этой цели." % int(unit.get_meta("lenskaya_bounty_turns", 0)))
		
	if unit.has_meta("lenskaya_slow_turns") and int(unit.get_meta("lenskaya_slow_turns", 0)) > 0:
		debuffs.append("• Замедление Ленской (%d х.): скорость цели снижена на 20%%." % int(unit.get_meta("lenskaya_slow_turns", 0)))
		
	if unit.has_meta("priority_target") and unit.get_meta("priority_target"):
		debuffs.append("• Приоритетная Цель: получаемый целью крит. урон +20%, крит. шанс по ней +10%.")
	if unit.has_meta("dead_or_alive") and unit.get_meta("dead_or_alive"):
		debuffs.append("• Живым или мёртвым: получаемый целью крит. урон +20% (дополнительно +20% при E2), крит. шанс по ней +10%.")
		
	if unit.has_meta("worship_turns") and int(unit.get_meta("worship_turns", 0)) > 0:
		debuffs.append("• Поклонение (%d х.): Защита снижена на 30%%. Когда любой союзник наносит урон цели, отряд восстанавливает 3 Зеро." % int(unit.get_meta("worship_turns", 0)))
		
	if unit.has_meta("def_reductions"):
		var reductions: Dictionary = unit.get_meta("def_reductions")
		var base_def: float = float(unit.get_meta("base_def", unit.stats.def))
		for src in reductions:
			if src == "Поклонение":
				continue
			var data: Dictionary = reductions[src]
			var turns: int = int(data.get("turns", 0))
			if turns > 0:
				var pct: float = float(data.get("percent", 0.0)) * 100.0
				var flat_val: float = base_def * float(data.get("percent", 0.0))
				debuffs.append("• Снижение защиты (%d х.): ЗАЩ снижена на -%.0f%% (-%d ед.) (источник: %s)" % [turns, pct, int(flat_val), src])

	if unit.has_meta("phys_res_reduced_turns"):
		var phys_turns: int = int(unit.get_meta("phys_res_reduced_turns", 0))
		if phys_turns > 0:
			debuffs.append("• Слабость к физ. урону (%d ход.): сопротивление физ. урону снижено на 20%%." % phys_turns)
	
	# След 3 Жоана Духа решимости на враге
	if not unit.is_ally:
		var joan_ref: CombatUnit = null
		for ally in allies:
			if ally is CombatUnit and ally.id == "joan_spirit" and ally.is_alive():
				joan_ref = ally
				break
		# Используем единый статический метод из BattleManager!
		if joan_ref and not BattleManager.get_unit_active_dots(unit).is_empty():
			debuffs.append("• След 3 Жоана (DoT на цели): Получаемый Крит. урон [color=green]+50%[/color], входящий DoT урон [color=red]-90%[/color].")
			
	if unit.has_meta("isaac_crit_dmg_taken_turns") and int(unit.get_meta("isaac_crit_dmg_taken_turns", 0)) > 0:
		debuffs.append("• Слабость к критическому урону (%d х.): получаемый критический урон увеличен на +35%%." % int(unit.get_meta("isaac_crit_dmg_taken_turns", 0)))
	
	if unit.has_meta("isaac_dmg_reduce_turns") and int(unit.get_meta("isaac_dmg_reduce_turns", 0)) > 0:
		debuffs.append("• Подавление урона (%d х.): наносимый этой целью урон снижен на −20%%." % int(unit.get_meta("isaac_dmg_reduce_turns", 0)))
	
	if unit.has_meta("valramors_talent_turns") and int(unit.get_meta("valramors_talent_turns", 0)) > 0:
		var elem_id: int = int(unit.get_meta("valramors_talent_weakness", -1))
		# ИСПРАВЛЕНО: Явное указание типа String и каст из Variant
		var elem_name: String = String(CombatConstants.ELEMENT_NAMES.get(elem_id, "нет"))
		debuffs.append("• Приказ принят (%d х.): сила атаки снижена на -15%%, скорость снижена на -8%%. Наложена уязвимость к элементу: %s." % [int(unit.get_meta("valramors_talent_turns", 0)), elem_name])
	if unit.has_meta("valramors_ult_vuln_turns") and int(unit.get_meta("valramors_ult_vuln_turns", 0)) > 0:
		debuffs.append("• Печать бессмертия (%d х.): получаемый урон увеличен на +20%%." % int(unit.get_meta("valramors_ult_vuln_turns", 0)))

	if unit.has_meta("shoji_burn_turns") and int(unit.get_meta("shoji_burn_turns", 0)) > 0:
		var sh_turns: int = int(unit.get_meta("shoji_burn_turns", 0))
		debuffs.append("• Горение Сёдзи (%d х.): получает периодический огненный урон в размере 120%% от СА Сёдзи в свой ход." % sh_turns)
		
	if unit.has_meta("shoji_fire_res_reduced_turns") and int(unit.get_meta("shoji_fire_res_reduced_turns", 0)) > 0:
		var fr_turns: int = int(unit.get_meta("shoji_fire_res_reduced_turns", 0))
		debuffs.append("• Огненная уязвимость (%d ход.): сопротивление Огненному урону снижено на 40%% (Сёдзи E1)." % fr_turns)

	if unit.has_meta("shoji_swan_dance_vuln_turns") and int(unit.get_meta("shoji_swan_dance_vuln_turns", 0)) > 0:
		var vuln_pct := int(float(unit.get_meta("shoji_swan_dance_vuln_pct", 0.0)) * 100.0)
		debuffs.append("• Лебединая уязвимость (%d х.): Получаемый урон ко всем типам увеличен на +%d%%." % [int(unit.get_meta("shoji_swan_dance_vuln_turns", 0)), vuln_pct])

	if unit.has_meta("shoji_swan_tech_vuln_turns") and int(unit.get_meta("shoji_swan_tech_vuln_turns", 0)) > 0:
		debuffs.append("• Техника Сёдзи (%d х.): Получаемый урон ко всем типам увеличен на +25%%." % int(unit.get_meta("shoji_swan_tech_vuln_turns", 0)))
	
	if unit.has_meta("joan_dont_miss_turns") and int(unit.get_meta("joan_dont_miss_turns", 0)) > 0:
		var turns := int(unit.get_meta("joan_dont_miss_turns", 0))
		var pct := int(float(unit.get_meta("joan_dont_miss_vuln", 0.20)) * 100.0)
		debuffs.append("• Не промахнись (%d х.): получаемый противником урон увеличен на +%d%%." % [turns, pct])

	if unit.has_meta("joan_tech_vuln_turns") and int(unit.get_meta("joan_tech_vuln_turns", 0)) > 0:
		debuffs.append("• Слабость от техники Жоана (%d х.): получаемый урон увеличен на +20%%." % int(unit.get_meta("joan_tech_vuln_turns", 0)))
	
	if unit.has_meta("e4_phys_weakness_turns"):
		var e4_turns: int = int(unit.get_meta("e4_phys_weakness_turns", 0))
		if e4_turns > 0:
			debuffs.append("• Наложенная слабость (%d ход.): Эйдолон 4 Каори добавил Физическую уязвимость." % e4_turns)

	# Дебаффы Катарины
	if unit.has_meta("katarina_vuln_turns") and int(unit.get_meta("katarina_vuln_turns", 0)) > 0:
		var k_turns := int(unit.get_meta("katarina_vuln_turns", 0))
		if unit.has_meta("katarina_all_res_reduction"):
			debuffs.append("• Ослабление Катарины (E1) (%d х.): Наложена Физическая уязвимость, Сопротивление ко ВСЕМ типам -20%%, Скорость -30%%." % k_turns)
		else:
			debuffs.append("• Физическая уязвимость (%d х.): Наложена Физическая уязвимость, Физ. сопротивление -20%%." % k_turns)
	if unit.has_meta("katarina_q_ally_mark_turns") and int(unit.get_meta("katarina_q_ally_mark_turns", 0)) > 0:
		debuffs.append("• Метка Катарины (%d х.): Атаки союзников дают атакующему +15%% СА на 2 хода." % int(unit.get_meta("katarina_q_ally_mark_turns", 0)))
	if bool(unit.get_meta("katarina_broken_spirit", false)):
		var rec_dmg := int(float(unit.get_meta("katarina_recorded_broken_spirit_dmg", 0.0)))
		debuffs.append("• «Сломленный дух» [Катарина]: Катарина наносит 0 урона (записано: %d ед.). Получаемый бинарный урон +30%% (E6: весь урон критический, снятие высвобождает 50%% урона)." % rec_dmg)
	if unit.has_meta("katarina_e6_binary_vuln"):
		debuffs.append("• Бинарная уязвимость (E6 Катарины): Получаемый Бинарный урон +40% до конца боя.")

	# След 1 Катарины: Получаемый шанс крит. попадания повышен на +X%
	if not unit.is_ally:
		var kat_ref: CombatUnit = null
		for ally in allies:
			if ally is CombatUnit and ally.is_alive() and ally.id == "katarina":
				kat_ref = ally
				break
		if kat_ref != null:
			var debuff_cnt := _count_enemy_debuffs(unit)
			var cr_bonus: int = int(minf(float(debuff_cnt) * 4.0, 32.0))
			debuffs.append("• След 1 Катарины: Получаемый шанс крит. попадания повышен на +%d%% (источник: Катарина)." % cr_bonus)

	# Дебаффы Матвея • Хранителя небес
	if unit.has_meta("scorch_burnout_active"):
		var is_p := bool(unit.get_meta("scorch_burnout_permanent", false))
		var t_str := "постоянно" if is_p else ("%d х." % int(unit.get_meta("scorch_burnout_turns", 0)))
		debuffs.append("• Выжигание (%s): Скорость снижена на -20%%, получаемый финальный урон повышен на +15%%, при уроне духов памяти получает +12%% чистым уроном." % t_str)
	if unit.has_meta("olymp_summon_stacks") and int(unit.get_meta("olymp_summon_stacks", 0)) > 0:
		var stks := int(unit.get_meta("olymp_summon_stacks", 0))
		var pure_pct := float(stks * (stks + 9))
		debuffs.append("• Призыв x%d [Зона «Олимп»]: По истечению зоны получит чистый урон в размере %.0f%% от СА Матвея." % [stks, pure_pct])

	# Дебаффы Доцевой • Багровые слёзы
	if unit.has_meta("doceva_tears_q_vuln_turns") and int(unit.get_meta("doceva_tears_q_vuln_turns", 0)) > 0:
		debuffs.append("• Уязвимость (Q Доцевой) (%d х.): Получаемый урон +15%%." % int(unit.get_meta("doceva_tears_q_vuln_turns", 0)))
	if unit.has_meta("doceva_tears_outgoing_dmg_red_turns") and int(unit.get_meta("doceva_tears_outgoing_dmg_red_turns", 0)) > 0:
		debuffs.append("• Снижение урона (Ульта Доцевой) (%d х.): Наносимый урон снижен на -30%%." % int(unit.get_meta("doceva_tears_outgoing_dmg_red_turns", 0)))
	if unit.has_meta("doceva_tears_e2_vuln_turns") and int(unit.get_meta("doceva_tears_e2_vuln_turns", 0)) > 0:
		debuffs.append("• Уязвимость (E2 Доцевой) (%d х.): Получаемый урон +40%%." % int(unit.get_meta("doceva_tears_e2_vuln_turns", 0)))
	
	# В секции Ослаблений (дебаффов):
	if unit.has_meta("ballast_turns") and int(unit.get_meta("ballast_turns", 0)) > 0:
		debuffs.append("• Балласт (%d х.): в начале хода носителя весь отряд получает урон в размере 125 ед." % int(unit.get_meta("ballast_turns", 0)))
		
	if unit.has_meta("trojan_turns") and int(unit.get_meta("trojan_turns", 0)) > 0:
		debuffs.append("• Троян (%d х.): сила атаки снижена на -20%%, получает периодический урон в начале хода." % int(unit.get_meta("trojan_turns", 0)))
		
	if unit.has_meta("packet_delay_turns") and int(unit.get_meta("packet_delay_turns", 0)) > 0:
		debuffs.append("• Задержка пакетов (%d х.): скорость цели снижена на -15%%." % int(unit.get_meta("packet_delay_turns", 0)))
		
	if unit.has_meta("server_virus_breached_turns") and int(unit.get_meta("server_virus_breached_turns", 0)) > 0:
		debuffs.append("• Взлом файрвола (%d х.): получаемый урон увеличен на +20%%." % int(unit.get_meta("server_virus_breached_turns", 0)))
		
	if unit.has_meta("ortho_acid_dot_turns") and int(unit.get_meta("ortho_acid_dot_turns", 0)) > 0:
		debuffs.append("• Кислотный мутаген (постоянно): цель поражена мутагеном (DoT-эффект для активации Следа 3 Жоана Духа).")
		
		
	if unit.has_meta("musienko_recorded_damage") and float(unit.get_meta("musienko_recorded_damage", 0.0)) > 0.0:
		debuffs.append("• Записанный урон Мусиенко: накоплено %d урона. При выходе из Аннигиляции цель получит чистый урон." % int(float(unit.get_meta("musienko_recorded_damage", 0.0))))
	if unit.has_meta("naama_intox_stacks") and int(unit.get_meta("naama_intox_stacks", 0)) > 0:
		var stacks: int = int(unit.get_meta("naama_intox_stacks", 0))
		debuffs.append("• Опьянение x%d/20: в ход врага наносит DoT урон. На 20 стаках снижает защиту на 20%%." % stacks)
		
	if unit.has_meta("naama_dot_vuln_turns") and int(unit.get_meta("naama_dot_vuln_turns", 0)) > 0:
		debuffs.append("• Слабость к DoT (%d х.): получаемый периодический урон увеличен на 30%%." % int(unit.get_meta("naama_dot_vuln_turns", 0)))
		
	if unit.has_meta("naama_kiss_turns") and int(unit.get_meta("naama_kiss_turns", 0)) > 0:
		var state_str: String = "активен" if String(unit.get_meta("naama_kiss_state", "")) == "active" else "неактивен"
		debuffs.append("• Поцелуй Бездны (%d х.) [%s]: наносимый врагом урон снижен на 20%%, защита снижена на 15%% (След 2)." % [int(unit.get_meta("naama_kiss_turns", 0)), state_str])

	if unit.has_meta("radiance_status_turns") and int(unit.get_meta("radiance_status_turns", 0)) > 0:
		var radiance_host: CombatUnit = unit.get_meta("radiance_owner")
		var radiance_time: int = int(unit.get_meta("radiance_status_turns", 0))
		if radiance_host:
			debuffs.append("• Сияние (%d х.): враг получает периодический огненный урон в размере 70%% от силы атаки %s." % [radiance_time, radiance_host.display_name])
			
	if unit.has_meta("lenskaya_radiance_enemy_turns") and int(unit.get_meta("lenskaya_radiance_enemy_turns", 0)) > 0:
		var r_turns: int = int(unit.get_meta("lenskaya_radiance_enemy_turns", 0))
		var is_e2: bool = bool(unit.get_meta("lenskaya_radiance_enemy_e2", false))
		debuffs.append("• Враг Свечения (%d х.): истощение стойкости 150%% (1.5x), получаемый урон Пробития и Суперпробития +%d%%." % [r_turns, 45 if is_e2 else 30])

	if unit.has_meta("traces_of_memories_turns") and int(unit.get_meta("traces_of_memories_turns", 0)) > 0:
		var t_turns: int = int(unit.get_meta("traces_of_memories_turns", 0))
		debuffs.append("• По следам воспоминаний (%d х.): при атаке владельца конуса восстановит ему 10 энергии, снимется и снизит защиту цели на 10%% на 1 ход." % t_turns)

	if unit.has_meta("close_eyes_turns") and int(unit.get_meta("close_eyes_turns", 0)) > 0:
		debuffs.append("• Закрой глаза (%d х.) [color=yellow](конус «Последнее лето»)[/color]: получаемый урон бонус-атак повышен на +30%%." % int(unit.get_meta("close_eyes_turns", 0)))

	# Ослабления новых врагов (Клякса, Искажённый крот, Разбойник Хаэтте-таун, Искажение)
	if unit.has_meta("bandit_panic_turns") and int(unit.get_meta("bandit_panic_turns", 0)) > 0:
		debuffs.append("• Паника (%d х.): входящий урон +20%% (+45%% от DoT и бонус-атак), Сила атаки снижена на -15%%." % int(unit.get_meta("bandit_panic_turns", 0)))
	if unit.has_meta("mole_disoriented_turns") and int(unit.get_meta("mole_disoriented_turns", 0)) > 0:
		debuffs.append("• Дезориентация (%d х.): входящий урон повышен на +25%%." % int(unit.get_meta("mole_disoriented_turns", 0)))
	if unit.has_meta("distortion_breached_turns") and int(unit.get_meta("distortion_breached_turns", 0)) > 0:
		debuffs.append("• Разгерметизация (%d х.): входящий урон повышен на +25%% (щит «Неправильного синтеза» разрушен)." % int(unit.get_meta("distortion_breached_turns", 0)))
	if unit.has_meta("blot_stain_turns") and int(unit.get_meta("blot_stain_turns", 0)) > 0:
		debuffs.append("• Запятнание (%d х.): Сила атаки снижена на -12%% (источник: Клякса)." % int(unit.get_meta("blot_stain_turns", 0)))
	if unit.id == "blot":
		var b_dc2 := _count_unit_debuffs_for_info(unit)
		if b_dc2 >= 3:
			debuffs.append("• Разъеденная оболочка (%d ослабл.): входящий урон +25%%; при гибели снимает 2 ур. «Неправильного синтеза» с Искажения." % b_dc2)
	if unit.id == "distortion_boss":
		var d_dc := mini(8, _count_unit_debuffs_for_info(unit))
		if d_dc > 0:
			debuffs.append("• Резонанс сбоя (%d/8 ослабл.): входящий урон +%d%%, Сила атаки снижена на -%d%%." % [d_dc, d_dc * 4, d_dc * 3])
	if unit.id == "tutorial_elite" and int(unit.get_meta("tutorial_exam_passed_turns", 0)) > 0:
		debuffs.append("• Экзамен сдан (%d х.): входящий урон +35%% (+50%% от Духов Памяти), Сила атаки снижена на -15%%." % int(unit.get_meta("tutorial_exam_passed_turns", 0)))
	if int(unit.get_meta("tutorial_fail_mark_turns", 0)) > 0:
		debuffs.append("• Незачёт (%d х.): входящий урон от врагов повышен на +12%% (снимается исцелением)." % int(unit.get_meta("tutorial_fail_mark_turns", 0)))
	if int(unit.get_meta("beel_starvation_turns", 0)) > 0:
		debuffs.append("• Голодание (%d х.): в свой ход принудительно атакует союзника базовой атакой (-70%% урона, в первую очередь своего Духа Памяти). Духи Памяти невосприимчивы." % int(unit.get_meta("beel_starvation_turns", 0)))
	if int(unit.get_meta("jeff_burn_turns", 0)) > 0:
		var jb_st: int = maxi(1, int(unit.get_meta("jeff_burn_stacks", 1)))
		debuffs.append("• Горение (%d/3 ур., %d х.): в начале хода получает огненный периодический урон (%d%% СА Джеффа)." % [jb_st, int(unit.get_meta("jeff_burn_turns", 0)), jb_st * 50])
	if int(unit.get_meta("jeff_slow_turns", 0)) > 0:
		debuffs.append("• Замедление (%d х.): Скорость снижена на -20%%." % int(unit.get_meta("jeff_slow_turns", 0)))
	if int(unit.get_meta("corrupted_slow_turns", 0)) > 0:
		debuffs.append("• Искажение ритма (%d х.): Скорость снижена на -15%%." % int(unit.get_meta("corrupted_slow_turns", 0)))
	if unit.id == "wrong_survivor" and unit.statuses.toughness_broken:
		debuffs.append("• Цепной распад Хаэтте: получаемый урон Пробития и Суперпробития повышен на +35%%.")
	if unit.id == "corrupted_light_devourer" and (unit.statuses.toughness_broken or bool(unit.get_meta("corrupted_code_collapse", false))):
		debuffs.append("• Коллапс битого кода: Глитч-панцирь разрушен, получаемый урон Пробития и Суперпробития повышен на +45%%.")
	if int(unit.get_meta("beel_curse_e_turns", 0)) > 0:
		debuffs.append("• Проклятие ненасытности [НЕСНИМАЕМОЕ] (%d х.): использование Навыка E вызывает контратаку Вельзевул по всему отряду!" % int(unit.get_meta("beel_curse_e_turns", 0)))
	if unit.has_meta("close_eyes_perm_fua_vuln") and float(unit.get_meta("close_eyes_perm_fua_vuln", 0.0)) > 0.0:
		var p_vuln: float = float(unit.get_meta("close_eyes_perm_fua_vuln", 0.0)) * 100.0
		debuffs.append("• Эхо лета [color=yellow](конус «Последнее лето»)[/color]: получаемый урон бонус-атак повышен на +%.0f%% (макс 48%%)." % p_vuln)

	if unit.has_meta("lenskaya_e6_weakness_turns") and int(unit.get_meta("lenskaya_e6_weakness_turns", 0)) > 0:
		debuffs.append("• Мнимая уязвимость (%d х.): наложена Навыком E Ленской (E6)." % int(unit.get_meta("lenskaya_e6_weakness_turns", 0)))

	# Дебаффы Сицир
	if unit.has_meta("sicir_lead_storm_res_debuff") and bool(unit.get_meta("sicir_lead_storm_res_debuff", false)):
		debuffs.append("• Свинцовая буря (Зона Сицир): Сопротивление ко всем элементам снижено на 20%%.")
	if unit.has_meta("sicir_zone_atk_debuff_count"):
		var s_cnt := int(unit.get_meta("sicir_zone_atk_debuff_count", 0))
		for i in range(s_cnt):
			debuffs.append("• Снижение силы атаки #%d [Свинцовая буря]: Сила атаки снижена на 4%% (источник: Сицир)." % (i + 1))
	if bool(unit.get_meta("sicir_kneecapping", false)):
		debuffs.append("• Стрельба по коленям [Сицир]: При следующей атаке союзника Сицир проведёт бонус-атаку (45%% СА), понизит скорость на 10%% на 1 ход и снимет метку.")
	if unit.has_meta("sicir_spd_debuff_turns") and int(unit.get_meta("sicir_spd_debuff_turns", 0)) > 0:
		debuffs.append("• Замедление [Сицир] (%d х.): Скорость снижена на 10%%." % int(unit.get_meta("sicir_spd_debuff_turns", 0)))
	if bool(unit.get_meta("sicir_talent_def_active", false)):
		debuffs.append("• Раскол защиты [Сицир]: Защита снижена на 40%% на 1 ход.")

	# Михаил: дебаффы
	if unit.has_meta("mikhail_vision_of_end_turns") and int(unit.get_meta("mikhail_vision_of_end_turns", 0)) > 0:
		var e4_str := ", -10% сопр. Мнимому и Электрическому [Э4]" if bool(unit.get_meta("mikhail_e4_res_shred", false)) else ""
		debuffs.append("• Видение конца (%d х.): получаемый урон от персонажей Небытия +15%% (+25%% от Предвестников войны)%s." % [int(unit.get_meta("mikhail_vision_of_end_turns", 0)), e4_str])
	if unit.has_meta("mikhail_life_drain") and bool(unit.get_meta("mikhail_life_drain")):
		var hits := int(unit.get_meta("mikhail_life_drain_hits", 0))
		debuffs.append("• Вытягивание жизни: атакующие союзники исцеляются на 0.5%% нанесённого урона. Атак: %d/6 (на 6 атак восстановит всем 10%% СА Михаила и 3 ОН)." % hits)
	if bool(unit.get_meta("mikhail_daze", false)):
		debuffs.append("• Ошеломление [Михаил]: считается ослаблением до окончания зоны. Ошеломление всех врагов вызовет бонус-атаку Михаила.")
	if unit.has_meta("mikhail_def_down_turns") and int(unit.get_meta("mikhail_def_down_turns", 0)) > 0:
		debuffs.append("• Снижение защиты [Михаил] (%d х.): Защита снижена на 20%%." % int(unit.get_meta("mikhail_def_down_turns", 0)))

	# Сара • Предвестница войны: дебаффы
	if unit.has_meta("sara_vuln_stacks") and int(unit.get_meta("sara_vuln_stacks", 0)) > 0:
		var v_st := int(unit.get_meta("sara_vuln_stacks", 0))
		var v_turns := int(unit.get_meta("sara_vuln_turns", 0))
		debuffs.append("• Уязвимость [Сара] x%d (%d х.): Получаемый урон увеличен на +%d%%." % [v_st, v_turns, v_st * 2])
	if unit.has_meta("sara_eff_res_debuff_turns") and int(unit.get_meta("sara_eff_res_debuff_turns", 0)) > 0:
		debuffs.append("• Снижение сопр. эффектам [Сара] (%d х.): Сопротивление эффектам снижено на 30%%." % int(unit.get_meta("sara_eff_res_debuff_turns", 0)))
	if bool(unit.get_meta("sara_heart_in_mouth", false)):
		debuffs.append("• Душа в пятки: враг пропустит следующее действие без уменьшения длительности эффектов.")
	if unit.has_meta("sara_cast_aside_past_turns") and int(unit.get_meta("sara_cast_aside_past_turns", 0)) > 0:
		debuffs.append("• Отбросить прошлое (%d х.): DoT 80%% СА Сары в свой ход. Атаки Сары взрывают DoT и вызывают Бонус-атаку." % int(unit.get_meta("sara_cast_aside_past_turns", 0)))

	if unit.has_meta("kaori_prism"):
		debuffs.append("• Тысячегранная призма: получаемый урон Пробития и Суперпробития +45%. Атаки Каори и Кики наносят +30% СА и снимают 10 стойкости вне уязвимостей.")

	if unit.has_meta("kaori_sg_fire_weakness_turns") and int(unit.get_meta("kaori_sg_fire_weakness_turns", 0)) > 0:
		debuffs.append("• Огненная уязвимость (%d х.): наложена способностью Каори • Хранитель небес." % int(unit.get_meta("kaori_sg_fire_weakness_turns", 0)))

	if unit.has_meta("dotseva_debtor_status") and int(unit.get_meta("dotseva_debtor_status", 0)) > 0:
		debuffs.append("• Должник (%d х.): после смерти врага Доцева получит +2 Калибровки, соседи получат урон." % int(unit.get_meta("dotseva_debtor_status", 0)))
		
	if unit.has_meta("dotseva_e6_shared_target"):
		debuffs.append("• Связь Должника (Доцева Е6): любой получаемый урон копируется окружающим противникам!")
	
	if unit.has_meta("rimes_isolation_source"):
		debuffs.append("• Вечная Изоляция: цель может атаковать только Раймса и имеет иммунитет ко всему остальному урону.")
	
	# Ослабления Арсения Админа, Сары и Айзека на противниках
	if unit.has_meta("arseniy_binary_vuln_turns") and int(unit.get_meta("arseniy_binary_vuln_turns", 0)) > 0:
		debuffs.append("• Уязвимость к Бинарному урону (%d х.): получаемый Бинарный урон увеличен на +30%%." % int(unit.get_meta("arseniy_binary_vuln_turns", 0)))
		
	if unit.has_meta("arseniy_atk_weaken_turns") and int(unit.get_meta("arseniy_atk_weaken_turns", 0)) > 0:
		debuffs.append("• Подавление атаки (%d х.): наносимый врагом урон снижен на −30%%. (Источник: Арсений • Права администратора)" % int(unit.get_meta("arseniy_atk_weaken_turns", 0)))
	
	if unit.has_meta("arseniy_trace3_vuln_turns") and int(unit.get_meta("arseniy_trace3_vuln_turns", 0)) > 0:
		debuffs.append("• Уязвимость к урону (%d х.): получаемый врагом урон увеличен на 30%%. (Источник: Арсений • Права администратора)" % int(unit.get_meta("arseniy_trace3_vuln_turns", 0)))
	
	if unit.has_meta("sara_e2_vuln_turns") and int(unit.get_meta("sara_e2_vuln_turns", 0)) > 0:
		debuffs.append("• Уязвимость Сары Е2 (%d х.): получаемый любой урон увеличен на +30%%." % int(unit.get_meta("sara_e2_vuln_turns", 0)))
		
	if unit.has_meta("binary_vuln_turns") and int(unit.get_meta("binary_vuln_turns", 0)) > 0:
		debuffs.append("• Уязвимость к Бинарному урону (Е4 Айзек) (%d х.): получаемый Бинарный урон увеличен на +20%%." % int(unit.get_meta("binary_vuln_turns", 0)))
	if unit.has_meta("sql_injection_vuln_turns") and int(unit.get_meta("sql_injection_vuln_turns", 0)) > 0:
		debuffs.append("• SQL-инъекция (%d х.): получаемый Бинарный урон увеличен на +42%%." % int(unit.get_meta("sql_injection_vuln_turns", 0)))
		
	# В блоке дебаффов:
	if unit.has_meta("jeff_bass_listen_turns") and int(unit.get_meta("jeff_bass_listen_turns", 0)) > 0:
		var turns := int(unit.get_meta("jeff_bass_listen_turns", 0))
		debuffs.append("• Бассы! Слушай! (%d х.): наносит урон в ход врага. Любой DoT на цели лечит весь отряд на 3%% от ХП Джеффа." % turns)
	
	if unit.has_meta("admin_vuln_turns") and int(unit.get_meta("admin_vuln_turns", 0)) > 0:
		debuffs.append("• Тестовая уязвимость (%d х.): получаемый урон увеличен на +%.0f%%." % [int(unit.get_meta("admin_vuln_turns", 0)), float(unit.get_meta("admin_vuln_pct", 0.30)) * 100.0])

	if unit.has_meta("sanguinia_special_guest_charges"):
		var guest_charges := int(unit.get_meta("sanguinia_special_guest_charges", 0))
		debuffs.append("• Особый гость (%d/12 зар.)%s: получаемый урон бонус-атак повышен на 70%%; атаки союзников снижают заряды на 1. На 9, 6, 3, 0 Сангиния немедленно проводит Бонус-атаку (130%% центру, 35%% соседям). При 0 статус снимается и восстанавливается 1 Очко Навыков." % [
			guest_charges, _src("Сангиния Ял")
		])

	for deb_msg in st.debuffs:
		if deb_msg == "sanguinia_special_guest":
			continue
		debuffs.append("• %s" % deb_msg)

	# Ослабления Вельзевул и Ленской ЯА на противниках:
	if unit.has_meta("velzebul_seal_turns") and int(unit.get_meta("velzebul_seal_turns", 0)) > 0:
		debuffs.append("• Печать Вельзевула (%d х.): атаки Навыком Q Ленской восстанавливают 15 энергии и 5 Зеро; атаки Вельзевул дают +1 ОН." % int(unit.get_meta("velzebul_seal_turns", 0)))

	if unit.has_meta("velzebul_ice_quantum_res_turns") and int(unit.get_meta("velzebul_ice_quantum_res_turns", 0)) > 0:
		debuffs.append("• Ослабление Вельзевул (%d х.): сопротивление Ледяному и Квантовому урону снижено на -20%%." % int(unit.get_meta("velzebul_ice_quantum_res_turns", 0)))

	if unit.has_meta("lenskaya_am_decomp_turns") and int(unit.get_meta("lenskaya_am_decomp_turns", 0)) > 0:
		var dec_s: int = int(unit.get_meta("lenskaya_am_decomp_stacks", 1))
		debuffs.append("• Разложение x%d/3 (%d х.): получаемый квантовый урон увеличен на +%d%%." % [dec_s, int(unit.get_meta("lenskaya_am_decomp_turns", 0)), dec_s * 15])

	if unit.has_meta("ego_reality_vuln_turns") and int(unit.get_meta("ego_reality_vuln_turns", 0)) > 0:
		debuffs.append("• Реальность (%d х.): получаемый урон увеличен на +30%%, +5%% чистого урона от атак союзников." % int(unit.get_meta("ego_reality_vuln_turns", 0)))

	if unit.has_meta("kyle_suppression_turns") and int(unit.get_meta("kyle_suppression_turns", 0)) > 0:
		debuffs.append("• Подавление мятежа (%d х.): наносимый урон снижен на 30%%." % int(unit.get_meta("kyle_suppression_turns", 0)))

	if unit.has_meta("kyle_mind_fracture_turns") and int(unit.get_meta("kyle_mind_fracture_turns", 0)) > 0:
		var mf_stacks: int = int(unit.get_meta("kyle_mind_fracture_stacks", 0))
		debuffs.append("• Раскол разума x%d (%d х.): получаемый урон увеличен на +%d%%." % [mf_stacks, int(unit.get_meta("kyle_mind_fracture_turns", 0)), mf_stacks * 15])

	if unit.has_meta("insurgent_broken_spirit_turns") and int(unit.get_meta("insurgent_broken_spirit_turns", 0)) > 0:
		debuffs.append("• Сломленный дух (%d х.): Защита -20%%, получаемый урон Пробития и Суперпробития +100%%." % int(unit.get_meta("insurgent_broken_spirit_turns", 0)))

	if unit.has_meta("pusenkov_sg_q_vuln_turns") and int(unit.get_meta("pusenkov_sg_q_vuln_turns", 0)) > 0:
		debuffs.append("• Ослабление (Навык Q Пусенкова, %d х.): получаемый урон увеличен на +15%%." % int(unit.get_meta("pusenkov_sg_q_vuln_turns", 0)))

	if not unit.is_ally:
		var rimes_asc_u: CombatUnit = null
		for ally in allies:
			if ally is CombatUnit and ally.id == "rimes_ascension" and ally.is_alive():
				rimes_asc_u = ally
				break
		if rimes_asc_u != null and int(rimes_asc_u.get_meta("rimes_rupture_zone_turns", 0)) > 0:
			debuffs.append("• Зона «Разрыв» (%d х.): Сопротивление всем типам урона снижено на -20%%." % int(rimes_asc_u.get_meta("rimes_rupture_zone_turns", 0)))
		var am_alive := 0
		var max_z := 0
		for ally in allies:
			if ally is CombatUnit and ally.is_alive():
				if _is_antimatter_member(ally):
					am_alive += 1
				if ally.has_meta("antimatter_xaeroh"):
					max_z = maxi(max_z, int(ally.get_meta("antimatter_xaeroh", 0)))
		if am_alive >= 2 and max_z >= 20:
			var def_s: int = int(minf(75.0, floor(float(max_z) / 20.0) * 5.0))
			debuffs.append("• Поле Антиматерии (%d Зеро): Защита снижена на -%d%%." % [max_z, def_s])

	if unit.has_meta("server_depths_vuln_sources"):
		var s_sources: Dictionary = unit.get_meta("server_depths_vuln_sources", {})
		var s_count: int = 0
		for src_id in s_sources:
			if int(s_sources[src_id]) > 0:
				s_count += 1
		if s_count > 0:
			debuffs.append("• Сервер в глубинах реальности: получаемый Бинарный урон повышен на +%d%% (источников: %d)." % [s_count * 10, s_count])

	if unit.has_meta("hacked_bleed_stacks") and int(unit.get_meta("hacked_bleed_stacks", 0)) > 0:
		debuffs.append("• Кровотечение [Взлом] x%d/5 (%d х.): получает периодический физический урон в ход." % [int(unit.get_meta("hacked_bleed_stacks", 0)), int(unit.get_meta("hacked_bleed_turns", 0))])

	if unit.has_meta("shoji_vz_viral_burn_turns") and int(unit.get_meta("shoji_vz_viral_burn_turns", 0)) > 0:
		debuffs.append("• Вирусный ожог (%d х.): получает периодический урон." % int(unit.get_meta("shoji_vz_viral_burn_turns", 0)))

	if unit.has_meta("cleaner_def_reduction_turns") and int(unit.get_meta("cleaner_def_reduction_turns", 0)) > 0:
		debuffs.append("• Сенсорная перегрузка (%d х.): защита снижена на -20%%." % int(unit.get_meta("cleaner_def_reduction_turns", 0)))

	if bool(unit.get_meta("shoji_vz_firewall_active", false)):
		buffs.append("• Брандмауэр Цитадели: прямой урон снижен на 40% (DoT наносит полный урон).")

	if unit.has_meta("orto_horror_symbiosis_reduction") and float(unit.get_meta("orto_horror_symbiosis_reduction", 0.0)) > 0.0:
		buffs.append("• Ортофетаминовый симбиоз: входящий урон снижен на %.0f%% благодаря свите Заражённых." % (float(unit.get_meta("orto_horror_symbiosis_reduction", 0.0)) * 100.0))

	if unit.id == "velzebul_boss" and VelzebulBoss.is_antimatter_shell_active(unit):
		buffs.append("• Панцирь Антиматерии: входящий урон снижен на 25% (снимается физ. срезкой Катарины).")

	# Конфетная вечеринка Сары — статусы
	if unit.has_meta("candy_party_break_boost") and float(unit.get_meta("candy_party_break_boost", 0.0)) > 0.0:
		buffs.append("• Сладкий пролом: Урон Пробития и Суперпробития повышен на +%d%%." % int(float(unit.get_meta("candy_party_break_boost", 0.0)) * 100.0))
	if bool(unit.get_meta("candy_party_spd_buff", false)):
		buffs.append("• Вечеринка!: Скорость повышена на +100%%, атаки вызывают конфетти-отскоки (80%% × до 3 раз).")
	if int(unit.get_meta("candy_whack_mole_turns", 0)) > 0:
		debuffs.append("• Бей крота! (%d х.): каждая Бонус-атака вызывает Механическую руку (10 000 физ. урона)." % int(unit.get_meta("candy_whack_mole_turns", 0)))
	if int(unit.get_meta("candy_dot_bleed_stacks", 0)) > 0:
		debuffs.append("• Орбит. Кровотечение ур.%d (%d х.): периодический физический урон." % [int(unit.get_meta("candy_dot_bleed_stacks", 0)), int(unit.get_meta("candy_dot_bleed_turns", 0))])
	if int(unit.get_meta("candy_dot_wind_stacks", 0)) > 0:
		debuffs.append("• Орбит. Выветривание ур.%d (%d х.): периодический ветряной урон." % [int(unit.get_meta("candy_dot_wind_stacks", 0)), int(unit.get_meta("candy_dot_wind_turns", 0))])
	if int(unit.get_meta("candy_dot_burn_stacks", 0)) > 0:
		debuffs.append("• Орбит. Горение ур.%d (%d х.): периодический огненный урон." % [int(unit.get_meta("candy_dot_burn_stacks", 0)), int(unit.get_meta("candy_dot_burn_turns", 0))])
	if int(unit.get_meta("candy_dot_shock_stacks", 0)) > 0:
		debuffs.append("• Орбит. Шок ур.%d (%d х.): периодический электрический урон." % [int(unit.get_meta("candy_dot_shock_stacks", 0)), int(unit.get_meta("candy_dot_shock_turns", 0))])

	if unit.toughness <= 0.0 and float(unit.get_meta("exo_toughness", 0.0)) > 0.0:
		debuffs.append("• Псевдостойкость (Пожиратели света [3]): %.0f / %.0f (урон наносится всегда; при обнулении снова сработает урон пробития)." % [float(unit.get_meta("exo_toughness", 0.0)), float(unit.get_meta("exo_max_toughness", 0.0))])
	if int(unit.get_meta("satomi_e_break_vuln_turns", 0)) > 0:
		debuffs.append("• Навык E Сатоми (%d х.): Получаемый урон пробития и Суперпробития повышен на +40%%." % int(unit.get_meta("satomi_e_break_vuln_turns", 0)))
	if int(unit.get_meta("satomi_trace2_break_vuln_turns", 0)) > 0:
		var st2_pct := int(round(float(unit.get_meta("satomi_trace2_break_vuln_pct", 0.02)) * 100.0))
		debuffs.append("• След 2 Сатоми (%d х.): Получаемый урон пробития повышен на +%d%%." % [int(unit.get_meta("satomi_trace2_break_vuln_turns", 0)), st2_pct])
	if bool(unit.get_meta("naama_ld_libido_permanent", false)):
		debuffs.append("• 💋 Неутолимое либидо (бессрочно, Э2): Получаемый урон пробития и Суперпробития +20%, сопротивление всем типам -10%.")
	elif int(unit.get_meta("naama_ld_libido_turns", 0)) > 0:
		debuffs.append("• 💋 Неутолимое либидо (%d х.): Получаемый урон пробития и Суперпробития +20%%, сопротивление всем типам -10%%." % int(unit.get_meta("naama_ld_libido_turns", 0)))
	if int(unit.get_meta("danil_ld_ult_vuln_turns", 0)) > 0:
		debuffs.append("• 💥 Ульт Данила • ПС (%d х.): Получаемый урон пробития и Суперпробития повышен на +20%%." % int(unit.get_meta("danil_ld_ult_vuln_turns", 0)))
	if bool(unit.get_meta("musienko_ld_e4_def_shred", false)):
		debuffs.append("• Зона «Молчание Бытия» (Э4 Мусиенко • Пожирателя света): Защита понижена на 30% до окончания зоны.")
	if int(unit.get_meta("empyrean_crack_vuln_turns", 0)) > 0:
		debuffs.append("• Трещина Света (%d х.): Получаемый урон Пробития и Суперпробития повышен на +25%%." % int(unit.get_meta("empyrean_crack_vuln_turns", 0)))
	if bool(unit.get_meta("reflection_broken_vuln", false)):
		debuffs.append("• Раскол Оболочки: Получаемый урон Пробития и Суперпробития повышен на +25% до восстановления стойкости.")
	if int(unit.get_meta("empyrean_shattered_light_turns", 0)) > 0:
		debuffs.append("• Расколотый Свет (%d х.): Получаемый урон Пробития и Суперпробития +40%%; наносимый Доцевой урон снижен на 35%%." % int(unit.get_meta("empyrean_shattered_light_turns", 0)))
	if int(unit.get_meta("marco_broken_vuln_turns", 0)) > 0:
		debuffs.append("• 🪓 Раскол Берсерка (%d х.): Получаемый урон Пробития и Суперпробития повышен на +25%%." % int(unit.get_meta("marco_broken_vuln_turns", 0)))
	if int(unit.get_meta("marco_burn_turns", 0)) > 0:
		debuffs.append("• 🔥 Горение Марко (%d х.): Получает %d огненного периодического урона в начале хода." % [int(unit.get_meta("marco_burn_turns", 0)), int(float(unit.get_meta("marco_burn_dmg", 0.0)))])
	if int(unit.get_meta("marco_bleed_turns", 0)) > 0:
		debuffs.append("• 🩸 Кровотечение Марко (%d х.): Получает %d физ. периодического урона в начале хода." % [int(unit.get_meta("marco_bleed_turns", 0)), int(float(unit.get_meta("marco_bleed_dmg", 0.0)))])
	if int(unit.get_meta("marco_atk_down_turns", 0)) > 0:
		debuffs.append("• 🪓 Ослабление Марко (%d х.): Сила атаки снижена на -15%%." % int(unit.get_meta("marco_atk_down_turns", 0)))
	if int(unit.get_meta("marco_slow_turns", 0)) > 0:
		debuffs.append("• 🪓 Замедление Марко (%d х.): Скорость снижена на -18%%." % int(unit.get_meta("marco_slow_turns", 0)))
	if int(unit.get_meta("marco_vuln_turns", 0)) > 0:
		debuffs.append("• 🪓 Уязвимость Марко (%d х.): Получаемый урон повышен на +18%%." % int(unit.get_meta("marco_vuln_turns", 0)))

	# =========================================================================
	# 3. ФОРМАТИРОВАНИЕ ВЫВОДА
	# =========================================================================
	var final_lines: PackedStringArray = []
	var total_buffs: int = buffs.size()
	var total_debuffs: int = debuffs.size()
	
	final_lines.append("[color=dodgerblue]==== УСИЛЕНИЯ (БАФФЫ) [%d] ====[/color]" % total_buffs)
	if not buffs.is_empty():
		for b in buffs:
			final_lines.append(b)
	else:
		final_lines.append("• Нет активных усилений.")
			
	final_lines.append("") # Разделительный пробел между блоками
	final_lines.append("[color=crimson]==== ОСЛАБЛЕНИЯ (ДЕБАФФЫ) [%d] ====[/color]" % total_debuffs)
	if not debuffs.is_empty():
		for d in debuffs:
			final_lines.append(d)
	else:
		final_lines.append("• Нет активных ослаблений.")
		
	return "\n".join(final_lines)
	
# Статический аналог для точного вычисления боевой силы атаки в реальном времени на UI
# Статический аналог для точного вычисления боевой силы атаки в реальном времени на UI
static func get_unit_effective_atk_static(unit: CombatUnit, allies: Array, exclude_milena_talent: bool = false) -> float:
	if unit == null:
		return 0.0
	var s := unit.stats
	
	
	# Учет Следа 1 Жоана Духа (+4% СА за стак Остатков золота)
	var joan_gold_pct := 0.0
	for ally in allies:
		if ally is CombatUnit and ally.id == "joan_spirit" and ally.is_alive() and unit.is_ally:
			var gold_stacks: int = int(ally.get_meta("joan_gold_remnants", 0))
			joan_gold_pct = float(gold_stacks) * 0.04
			break
	
	var relic_atk_pct := float(unit.get_meta("relic_atk_pct", 0.0))
	if unit.id == "valramors":
		var is_active := (unit.slot_index == 0) or (unit.eidolon >= 6)
		if is_active:
			var ehr := s.effect_hit_rate + (s.crit_rate * 0.35)
			relic_atk_pct += ehr
	var lc_pct := float(unit.get_meta("lc_atk_pct_bonus", 0.0))
	
	var stage_partner_pct: float = 0.0
	if unit.has_meta("stage_partner_turns") and int(unit.get_meta("stage_partner_turns", 0)) > 0:
		stage_partner_pct = 0.15

	var blazing_sun_pct: float = 0.0
	if unit.has_meta("blazing_sun_turns") and int(unit.get_meta("blazing_sun_turns", 0)) > 0:
		blazing_sun_pct = 0.40
		
	var detroit_dynamic_atk_pct := 0.0
	if unit.has_meta("has_set_detroit"):
		if s.get_effective_spd() >= 120.0:
			detroit_dynamic_atk_pct = 0.12
			
	var lost_edge_count: int = 0
	for ally in allies:
		if ally is CombatUnit and ally.is_alive() and ally.has_meta("has_set_lost_edge"):
			if ally.stats.get_effective_spd() >= 120.0:
				lost_edge_count += 1
	var lost_edge_bonus: float = 0.08 * float(lost_edge_count)
	
	# Дебафф силы атаки Валраморса (-15% СА)
	var valramors_debuff_pct: float = 0.0
	if unit.has_meta("valramors_talent_turns") and int(unit.get_meta("valramors_talent_turns", 0)) > 0:
		valramors_debuff_pct = -0.15
		
	var q_pct: float = 0.0
	var q_flat: float = 0.0
	if unit.has_meta("arseniy_q_turns") and int(unit.get_meta("arseniy_q_turns", 0)) > 0:
		q_pct = float(unit.get_meta("arseniy_q_atk_percent", 0.0))
		q_flat = float(unit.get_meta("arseniy_q_atk_flat", 0.0))
		
	var faction_pct: float = 0.0
	if unit.has_meta("faction_chaos_atk_pct"):
		faction_pct += float(unit.get_meta("faction_chaos_atk_pct", 0.0))
	if unit.has_meta("faction_empyrean_atk_pct"):
		faction_pct += float(unit.get_meta("faction_empyrean_atk_pct", 0.0))
		
	var joan_flat_atk: float = 0.0
	
	var milena_flat_atk: float = 0.0
	var milena_overtone_pct: float = 0.0
	var milena_unit: CombatUnit = null
	for ally in allies:
		if ally is CombatUnit and ally.id == "milena" and ally.is_alive():
			milena_unit = ally
			break
	

	var isaac_trace2_pct: float = 0.0
	if unit.has_meta("isaac_admin_trace2_atk_turns") and int(unit.get_meta("isaac_admin_trace2_atk_turns", 0)) > 0:
		isaac_trace2_pct = 0.30
		
	# Внутри метода get_unit_effective_atk_static(unit, allies) в battle_info_provider.gd:
	if milena_unit and milena_unit.is_alive() and unit.is_ally:
		if unit.id != "milena":
			var milena_eff := get_unit_effective_atk_static(milena_unit, allies)
			milena_flat_atk += milena_eff * 0.05
			# ИСПРАВЛЕНО: Обертон (+30%) применяется только к другим союзникам
			if int(milena_unit.get_meta("milena_overtone_turns", 0)) > 0:
				milena_overtone_pct = 0.30
			
	var vika_flat: float = 0.0
	if unit.id == "vika" and unit.has_meta("vika_e_atk_buff"):
		vika_flat = float(unit.get_meta("vika_e_atk_buff", 0.0))
		
	var lenskaya_t3_pct: float = 0.0
	if unit.has_meta("lenskaya_trace3_atk_percent"):
		lenskaya_t3_pct = float(unit.get_meta("lenskaya_trace3_atk_percent", 0.0))
		
	var keloist_flat_atk: float = 0.0
	if unit.has_meta("keloist_flat_atk_buff"):
		keloist_flat_atk = float(unit.get_meta("keloist_flat_atk_buff", 0.0))

	var shoji_swan_atk_pct: float = 0.0
	if unit.has_meta("shoji_swan_atk_turns") and int(unit.get_meta("shoji_swan_atk_turns", 0)) > 0:
		shoji_swan_atk_pct = 0.50

	var doceva_tears_pct: float = 0.0
	if unit.has_meta("doceva_tears_atk_buff_pct"):
		doceva_tears_pct = float(unit.get_meta("doceva_tears_atk_buff_pct", 0.0))

	var katarina_q_pct: float = 0.0
	if unit.has_meta("katarina_q_ally_atk_buff_turns") and int(unit.get_meta("katarina_q_ally_atk_buff_turns", 0)) > 0:
		katarina_q_pct = 0.15
	
	var galilean_flat_atk: float = 0.0
	if unit.has_meta("relic_galilean_atk_pct"):
		galilean_flat_atk = s.atk * float(unit.get_meta("relic_galilean_atk_pct", 0.0))
		
	var silhouette_flat_atk: float = 0.0
	if unit.has_meta("relic_silhouette_atk_pct"):
		silhouette_flat_atk = s.atk * float(unit.get_meta("relic_silhouette_atk_pct", 0.0))
		
	var extra_flat_atk: float = 0.0
	if unit.id == "kaori":
		var total_be: float = unit.stats.break_effect
		if unit.get_meta("weakness_concentration", false):
			total_be += 0.20 if unit.eidolon >= 2 else 0.0
		var living_enemies_count: int = 0
		var has_elite: bool = false
		for ally in allies:
			if ally is CombatUnit and not ally.is_ally and ally.is_alive():
				living_enemies_count += 1
				if ally.is_elite:
					has_elite = true
		if living_enemies_count == 1 and has_elite:
			total_be += 0.40
		if total_be > 2.0:
			var excess_be_percent: float = (total_be - 2.0) * 100.0
			extra_flat_atk += excess_be_percent * 15.0
			
	var standard_pct: float = unit.statuses.self_atk_buff_percent + unit.statuses.atk_buff_percent
	var standard_flat: float = unit.statuses.atk_buff_flat
	
	# Бафф Силы Атаки Ленской при выходе из «В изнанке» (+40% на 3 хода)
	var lenskaya_am_self_atk_pct := 0.0
	if unit.has_meta("lenskaya_am_atk_buff_turns") and int(unit.get_meta("lenskaya_am_atk_buff_turns", 0)) > 0:
		lenskaya_am_self_atk_pct = 0.40

	# Бафф Силы Атаки команды от Навыка E «Хранитель Ничто»
	var lenskaya_am_team_flat := 0.0
	if unit.has_meta("lenskaya_am_team_atk_turns") and int(unit.get_meta("lenskaya_am_team_atk_turns", 0)) > 0:
		lenskaya_am_team_flat = float(unit.get_meta("lenskaya_am_team_atk_boost", 0.0))

	# Бафф Силы Атаки союзникам Антиматерии от Следа 3 Вельзевул (+10% за каждое сердце, макс +40%)
	var velz_t3_pct := 0.0
	for ally in allies:
		if ally is CombatUnit and ally.id == "velzebul" and ally.is_alive():
			if _is_antimatter_member(unit):
				var hearts: int = int(ally.get_meta("velzebul_sinful_hearts", 0))
				velz_t3_pct = minf(float(hearts) * 0.10, 0.40)
	# Баффы Силы Атаки от Сангинии Ял (Навык Q, «Готовьтесь...», Эйдолон 4)
	var sanguinia_atk_pct := 0.0
	if unit.has_meta("sanguinia_q_atk_turns") and int(unit.get_meta("sanguinia_q_atk_turns", 0)) > 0:
		sanguinia_atk_pct += float(unit.get_meta("sanguinia_q_atk_buff", 0.40))
	if unit.has_meta("sanguinia_prep_atk_turns") and int(unit.get_meta("sanguinia_prep_atk_turns", 0)) > 0:
		sanguinia_atk_pct += float(unit.get_meta("sanguinia_prep_atk_buff", 0.60))
	if unit.has_meta("sanguinia_e4_atk_turns") and int(unit.get_meta("sanguinia_e4_atk_turns", 0)) > 0:
		sanguinia_atk_pct += float(unit.get_meta("sanguinia_e4_atk_buff", 0.40))
	
	# Бафф Силы Атаки от состояния «Проблеск мечтаний» Пусенкова (+15% СА + 220)
	var pusenkov_gleam_flat := 0.0
	for ally in allies:
		if ally is CombatUnit and ally.id == "pusenkov_sky_guardian" and ally.is_alive() and unit.is_ally:
			if int(ally.get_meta("pusenkov_gleam_of_dreams_turns", 0)) > 0:
				pusenkov_gleam_flat = ally.stats.atk * 0.15 + 220.0
				break
	if pusenkov_gleam_flat == 0.0 and unit.has_meta("pusenkov_gleam_atk_buff"):
		pusenkov_gleam_flat = float(unit.get_meta("pusenkov_gleam_atk_buff", 0.0))

	# Баффы Силы Атаки от Доцевой • Хранителя небес («Благословение Эмпирейцев» и «Вознесись, павшая звезда»)
	var dotseva_sg_flat := 0.0
	if unit.is_ally and DotsevaSkyGuardianAbilities.is_sky_guardian(unit):
		var dotseva_sg_ref: CombatUnit = null
		if unit.id == "dotseva_sky_guardian":
			dotseva_sg_ref = unit
		else:
			for ally in allies:
				if ally is CombatUnit and ally.id == "dotseva_sky_guardian" and ally.is_alive():
					dotseva_sg_ref = ally
					break
		if dotseva_sg_ref != null and int(dotseva_sg_ref.get_meta("dotseva_empyrean_blessing_turns", 0)) > 0:
			dotseva_sg_flat += dotseva_sg_ref.stats.atk * 0.30 + 100.0
		if unit.has_meta("dotseva_fallen_star_turns") and int(unit.get_meta("dotseva_fallen_star_turns", 0)) > 0:
			if dotseva_sg_ref != null:
				dotseva_sg_flat += dotseva_sg_ref.stats.atk * 0.40 + 180.0
			elif unit.has_meta("dotseva_fallen_star_flat_atk"):
				dotseva_sg_flat += float(unit.get_meta("dotseva_fallen_star_flat_atk", 0.0))

	# Звёздный проводник Матвей • Хранитель небес: СА всех духов памяти +30% ([2]) / +45% ([3])
	var matvey_sg_memo_atk_pct := 0.0
	if unit is Memosprite:
		var chosen_sg := ""
		if unit.has_meta("chosen_star_guide"):
			chosen_sg = String(unit.get_meta("chosen_star_guide"))
		else:
			for a in allies:
				if a is CombatUnit and a.has_meta("chosen_star_guide"):
					chosen_sg = String(a.get_meta("chosen_star_guide"))
					break
		if chosen_sg.is_empty():
			for a in allies:
				if a is CombatUnit and a.is_alive() and (a.id == "marina_sky_guardian" or a.id == "lenskaya_sky_guardian" or a.id == "matvey_sky_guardian"):
					chosen_sg = a.id
					break
		if chosen_sg == "matvey_sky_guardian":
			var rad_cnt := 0
			for a in allies:
				if a is CombatUnit and a.is_alive():
					if FactionSystem.FACTIONS.has("radiance") and a.id in FactionSystem.FACTIONS["radiance"].members:
						rad_cnt += 1
					if a.get_meta("light_cone_id", "") == "my_favorite_candy":
						rad_cnt += 1
			if rad_cnt >= 2:
				matvey_sg_memo_atk_pct = 0.45 if rad_cnt >= 3 else 0.30

	var new_enemy_atk_pct := 0.0
	if int(unit.get_meta("marco_atk_down_turns", 0)) > 0:
		new_enemy_atk_pct -= float(unit.get_meta("marco_atk_down_pct", 0.15))
	if unit.id == "haette_town_bandit":
		if int(unit.get_meta("bandit_panic_turns", 0)) > 0:
			new_enemy_atk_pct -= 0.15
		elif bool(unit.get_meta("bandit_bravado", false)):
			new_enemy_atk_pct += 0.25
	elif unit.id == "distortion_boss":
		var d_cnt := mini(8, _count_unit_debuffs_for_info(unit))
		new_enemy_atk_pct -= float(d_cnt) * 0.03
	elif unit.id == "light_thief":
		new_enemy_atk_pct += float(int(unit.get_meta("light_thief_stolen_stacks", 0))) * 0.10
	elif unit.id == "tutorial_elite":
		if int(unit.get_meta("tutorial_exam_passed_turns", 0)) > 0:
			new_enemy_atk_pct -= 0.15
	elif unit.id == "beelzebub_devourer":
		new_enemy_atk_pct += float(clampi(int(unit.get_meta("beel_eclipse_stacks", 0)), 0, 6)) * 0.05
	elif unit.id == "wrong_survivor" and int(unit.get_meta("wrong_spasm_turns", 0)) > 0:
		new_enemy_atk_pct += 0.15
	if int(unit.get_meta("jeff_caress_atk_turns", 0)) > 0:
		new_enemy_atk_pct += 0.20 * float(clampi(int(unit.get_meta("jeff_caress_atk_stacks", 0)), 0, 2))
	if unit.id == "musienko_light_devourer":
		new_enemy_atk_pct += float(unit.get_meta("musienko_ld_trace3_atk_pct", 0.0))
	if unit.id == "danil_light_devourer":
		extra_flat_atk += float(unit.get_meta("danil_ld_e2_atk_flat", 0.0))

	return s.atk * (1.0 + standard_pct + q_pct + faction_pct + lc_pct + lost_edge_bonus + detroit_dynamic_atk_pct + relic_atk_pct + milena_overtone_pct + lenskaya_t3_pct + joan_gold_pct + stage_partner_pct + blazing_sun_pct + valramors_debuff_pct + isaac_trace2_pct + shoji_swan_atk_pct + doceva_tears_pct + katarina_q_pct + lenskaya_am_self_atk_pct + velz_t3_pct + sanguinia_atk_pct + matvey_sg_memo_atk_pct + new_enemy_atk_pct) + standard_flat + q_flat + extra_flat_atk + vika_flat + milena_flat_atk + keloist_flat_atk + galilean_flat_atk + silhouette_flat_atk + lenskaya_am_team_flat + pusenkov_gleam_flat + dotseva_sg_flat
	
static func get_skills_text(unit: CombatUnit) -> String:
	if unit is Memosprite:
		return _memosprite_skills(unit as Memosprite)
	match unit.id:
		MarinaAbilities.ID:
			return _marina_skills(unit.eidolon)
		SaraAbilities.ID:
			return _sara_skills(unit.eidolon)
		ArseniyAbilities.ID:
			return _arseniy_skills(unit)
		PusenkovAbilities.ID:
			return _pusenkov_skills(unit.eidolon)
		KaoriAbilities.ID:
			return _kaori_skills(unit.eidolon)
		ShojiAbilities.ID:
			return _shoji_skills(unit.eidolon)
		VoidSoldier.ID:
			return _void_soldier_skills()
		VoidElite.ID:
			return _void_elite_skills()
		"void_boss":
			return _void_boss_skills()
		"void_armored":
			return _void_armored_skills()
		"dasha":
			return _dasha_skills(unit.eidolon)
		"danill":
			return _danill_skills(unit.eidolon)
		"vika":
			return _vika_skills(unit.eidolon)
		"dotseva":
			return _dotseva_skills(unit.eidolon)
		"milena":
			return _milena_skills(unit.eidolon)
		"naama":
			return _naama_skills(unit.eidolon)
		"lenskaya":
			return _lenskaya_skills(unit.eidolon)
		"rimes":
			return _rimes_skills(unit.eidolon)
		"isaac":
			return _isaac_skills(unit.eidolon)
		"keloist":
			return _keloist_skills(unit.eidolon)
		"musienko":
			return _musienko_skills(unit.eidolon)
		"joan":
			return _joan_skills(unit.eidolon)
		"jeff":
			return _jeff_skills(unit.eidolon)
		"valramors":
			return _valramors_skills(unit.eidolon)
		"joan_spirit":
			return _joan_spirit_skills(unit.eidolon)
		"isaac_admin":
			return _isaac_admin_skills(unit.eidolon)
		"sara_admin":
			return _sara_admin_skills(unit.eidolon)
		"arseniy_admin":
			return _arseniy_admin_skills(unit.eidolon)
		"dasha_admin":
			return _dasha_admin_skills(unit.eidolon)
		"shoji_swan":
			return _shoji_swan_skills(unit.eidolon)
		"katarina":
			return _katarina_skills(unit.eidolon)
		"dotseva_crimson_tears":
			return _dotseva_crimson_tears_skills(unit.eidolon)
		"lenskaya_antimatter":
			return _lenskaya_antimatter_skills(unit.eidolon)
		"velzebul":
			return _velzebul_skills(unit.eidolon)
		"marina_sky_guardian":
			return _marina_sky_guardian_skills(unit.eidolon)
		"lenskaya_sky_guardian":
			return _lenskaya_sky_guardian_skills(unit.eidolon)
		"rimes_ascension":
			return _rimes_ascension_skills(unit.eidolon)
		"sanguinia":
			return _sanguinia_skills(unit.eidolon)
		"kaori_sky_guardian":
			return _kaori_sky_guardian_skills(unit.eidolon)
		"pusenkov_sky_guardian":
			return _pusenkov_sky_guardian_skills(unit.eidolon)
		"rauni_memosprite", "rauni":
			return _rauni_memosprite_skills()
		"dyad":
			return _dyad_skills(unit.eidolon)
		"sicir":
			return _sicir_skills(unit.eidolon)
		"mikhail":
			return _mikhail_skills(unit.eidolon)
		"sara_harbinger":
			return _sara_harbinger_skills(unit.eidolon)
		"satomi":
			return _satomi_skills(unit.eidolon)
		"jeff_light_devourer":
			return _jeff_light_devourer_skills(unit.eidolon)
		"musienko_light_devourer":
			return _musienko_light_devourer_skills(unit.eidolon)
		"naama_light_devourer":
			return _naama_light_devourer_skills(unit.eidolon)
		"danil_light_devourer":
			return _danil_light_devourer_skills(unit.eidolon)
		"empyrean_spirit_dotseva":
			return "☀ ФАЗА 1 («Испытание Зеркалом»): Призывает Отражение 1-го союзника. Уязвимости Доцевой ЗАБЛОКИРОВАНЫ. Доцева усиливает отряд (+35% ЭП, +Зеро, +ЭН, +ОН, очистка). НЕ убивайте Доцеву в 1-й фазе — это немедленное поражение! Победа над Отражением запускает Фазу 2.\n⚡ ФАЗА 2 («Суд Духа Эмпирейцев»): Уязвимости открыты (Ветер/Лёд/Электро). Щит «Сияние Эмпирейцев» + 3 «Небесные Печати» (-25% обычного урона; снимаются пробитием [-2], Псевдостойкостью [все], тратой 30+ Зеро [-1] → 12% ХП чистого урона и «Расколотый Свет» +40% урона пробития).\n⚔ Копьё Эмпирейцев (115%/75% СА) | Звёздное Рассечение (165% СА по самой здоровой цели, -25% ЗАЩ) | Приговор Затмения (145% СА АоЕ, замедление).\n👑 УЛЬТИМЕЙТ — Реквием Эмпирейцев (раз в 4 хода / после контроля): 185% СА всем союзникам, -20% ЗАЩ на 2 х. и обновление щита/печатей (-35% урона в «Расколотом Свете»)."
		"dotseva_reflection":
			return "🪞 Зеркальная Оболочка: Обычный урон -35%, урон Пробития/Суперпробития +30%. Пробитие ломает оболочку и щит (+25% уязвимости к пробитию).\n⚔ Искажённый Выпад (110% СА, -15% ЗАЩ) | Осколочный Вихрь (95%/65% СА + щит 15 000) | Зеркальный Разлом (4 удара по 55% СА).\n👑 УЛЬТИМЕЙТ — Апофеоз Отражения (раз в 4 хода / после контроля): 155% СА всем союзникам, задержка действия на 15% и щит 18 000 (урон снижен при пробитии Оболочки)."
		"dotseva_sky_guardian":
			return _dotseva_sky_guardian_skills(unit.eidolon)
		"matvey_sky_guardian":
			return _matvey_sky_guardian_skills(unit.eidolon)
		"matvey_admin":
			return "❄ [color=cyan]МАТВЕЙ • ПРАВА АДМИНИСТРАТОРА (5★+ • Память • Консоль)[/color]\n\n" + \
			"⚔ Базовая [Одиночная]: 80% макс. ХП ледяного урона.\n" + \
			"🔷 Навык Q (-20% макс. ХП всех союзников и духов, без ОН) [Отскок]: 55% макс. ХП цели + 4 бинарных отскока по 40% макс. ХП.\n" + \
			"🔹 Навык E (2 ОН, от 50 Векторов) [Призыв]: Призывает Х.И.К.И. или лечит его (40% макс. ХП + 300) и даёт +10 Векторов.\n" + \
			"✨ Ульт (200 ЭН): Лечит себя и Х.И.К.И. (20% макс. ХП + 230), назначает выбранного союзника (нельзя выбрать себя или Х.И.К.И.) «Арендодателем Серверов» на 3 х. (расходует 200% его ХП в минус). Наносит всем врагам 60% расхода Бинарным уроном и даёт +10 Векторов.\n" + \
			"💡 Талант: Лечение союзника даёт +2 Вектора. Изменение ХП союзника даёт 1 ст. «Глубокого изучения» (макс. 42: +0.5% вх. исцеления, +1.5% Бинарного урона).\n" + \
			"⚡ Техника: 130% макс. ХП Бинарным уроном всем, +40 ЭН себе, +10 ЭН союзникам."
		"lenskaya_admin":
			return "🔥 [color=orange]ЛЕНСКАЯ • ПРАВА АДМИНИСТРАТОРА (5★+ • Изобилие • Консоль)[/color]\n\n" + \
			"⚔ Базовая [Одиночная]: 60% макс. ХП огненного урона (+1 ОН).\n" + \
			"🔷 Навык Q (-5% макс. ХП всех союзников и духов, без ОН) [Восстановление]: лечит всех на 10% макс. ХП + 180; цель с мин. ХП дополнительно получает 7.5% макс. ХП + 150.\n" + \
			"🔹 Навык E (2 ОН, от 140 Векторов) [Восстановление]: снимает 1 ослабление, +20% макс. ХП на 3 х., лечит на 3% макс. ХП + 80 (до +50% от недостающего ХП).\n" + \
			"✨ Ульт (240 ЭН): лечит себя (50% макс. ХП + 800) и включает «Белого хакера» на 3 х. (долечивает 40% потери ХП союзников за 2.5% своего макс. ХП, +10% вх. исцеления команде).\n" + \
			"💡 Талант: расход ХП союзников даёт +2 ЭН фикс. (макс. +10 за действие). При ХП ≤ 5%: вх. исцеление +20%. Воскрешает 1 союзника с 60% ХП (раз в бой).\n" + \
			"⚡ Техника: «Антивирус» на 3 х. (+40% сопр. эффектам, реген 5% макс. ХП + 110 в начале хода)."
		"rimes_admin":
			return "💠 [color=gold]РАЙМС • ПРАВА АДМИНИСТРАТОРА (4★ • Память • Консоль)[/color]\n\n" + \
			"⚔ Базовая [Одиночная]: 50% макс. ХП мнимого урона, +2 Вектора, +1 ОН.\n" + \
			"🔷 Навык Q (-20% макс. ХП, без ОН) [Одиночная]: 90% макс. ХП мнимым Бинарным уроном (+100% Резерва), «Блок-сбой» (+36% Бинарного урона на 2 х.), +5 Векторов.\n" + \
			"🔹 Навык E (1 ОН, от 55 Векторов) [Призыв]: выбирает союзного персонажа и призывает «Резервную копию» (или лечит её на 35% макс. ХП и даёт +5 Векторов).\n" + \
			"✨ Ульт (140 ЭН): выбирает союзного персонажа (не духа памяти), +15% макс. ХП и +40% Бинарного урона ему и его духу на 2 х., +8 Векторов (+30% хил Резервной копии).\n" + \
			"💡 Талант: 40% урона/расхода ХП Резервной копии пишется в Резерв; следующий Навык Q наносит 100% Резерва. За каждого Хранителя небес в отряде их Бинарный урон +20% (макс. +40%).\n" + \
			"⚡ Техника: +10% СКР и +12% Бинарного урона всей команде на 2 х."
		"backup_copy_memosprite":
			return "🔷 [color=cyan]РЕЗЕРВНАЯ КОПИЯ (Дух Памяти)[/color]\n\n" + \
			"• Копирует 85% (E1: 90%) макс. ХП оригинала. СКР = 0, СА = 0, ЗАЩ = 0.\n" + \
			"• Не появляется на шкале действий, но может быть выбрана целью.\n" + \
			"• При гибели оригинала тратит 100% своего ХП и мгновенно возрождает его с 40% макс. ХП."
		"hiki_memosprite":
			return "🖥 [color=cyan]Х.И.К.И. (Дух Памяти)[/color]\n\n" + \
			"⚔ Завершить процесс: Расходует 30% своего макс. ХП и наносит 140% макс. ХП всем врагам (+40% урона, если цель на поле одна).\n" + \
			"💥 ДДоС-атака (при >=120 Векторах, немедленное действие): Сбрасывает Векторы до 0, наносит 90% записанного урона цели и 35% соседям (E2: 90% всем, +50% при <=3 врагах), затем сбрасывает запись."
			
		"masked_silhouette":
			return "🎭 [color=red]СИЛУЭТ В МАСКЕ (БОСС)[/color] — ХП: 180000 / 180000\n\n" + \
			"[color=yellow]ФАЗА 1:[/color]\n" + \
			"⚔ Базовая атака: 100% СА по одной цели. Провоцирует доп. ход.\n" + \
			"🔷 Способность 1 (Доп. Ход): 120% СА центру и 60% соседям.\n" + \
			"🔹 Способность 2 (Раз в 4 х.): 999% СА по одной цели (не опускает ниже 1 ХП).\n" + \
			"✨ Способность 3 (1 раз за матч): 40% СА по всем героям на старте.\n\n" + \
			"[color=yellow]ФАЗА 2 (после воскрешения):[/color]\n" + \
			"⚔ Базовая атака: 70% СА центру и 20% соседям. Провоцирует доп. ход.\n" + \
			"🔷 Способность 1 (Доп. Ход): 40% СА по всем союзникам.\n" + \
			"🔹 Способность 2 (Раз в 4 х.): 80% СА всем союзникам и вешает статус «Балласт» на 2 хода.\n" + \
			"✨ Способность 3 (Старт Фазы 2): вешает на себя маску на 14 уровней (защита +40%). Каждый удар по боссу снижает уровень на 1, нанося союзнику 3% Квант. ХП. Если слои счищены до 0 за 1 ход босса — его защита падает на -20% навсегда, иначе бафф +40% защиты фиксируется вечно."

		"server_virus":
			return _server_virus_skills()
		"ortho_mutant":
			return _ortho_mutant_skills()
		"infected":
			return _infected_skills()
		"ortho_spore":
			return _ortho_spore_skills()
		"citadel_cleaner":
			return _citadel_cleaner_skills()
		"ortofetamin_horror":
			return _ortofetamin_horror_skills()
		"shoji_vz":
			return _shoji_vz_skills()
		"velzebul_boss":
			return _velzebul_boss_skills()
		"rimes_final_boss":
			return _rimes_final_boss_skills()
		"your_memories":
			return _your_memories_skills()
		"void_paws":
			return _void_paws_skills()
		"antimatter_slave":
			return _antimatter_slave_skills()
		"insurgent":
			return _insurgent_skills()
		"kyle_rebel_leader":
			return _kyle_rebel_leader_skills()
		"phantom_mnemoglyph":
			return _phantom_mnemoglyph_skills()
		"echo_devourer":
			return _echo_devourer_skills()
		"crypt_keeper_wraith":
			return _crypt_keeper_wraith_skills()
		"chronomaster_boss":
			return _chronomaster_boss_skills()
		"blot":
			return _blot_skills()
		"distorted_mole":
			return _distorted_mole_skills()
		"haette_town_bandit":
			return _haette_town_bandit_skills()
		"distortion_boss":
			return _distortion_boss_skills()
		"light_thief":
			return _light_thief_skills()
		"empyrean_mannequin":
			return _empyrean_mannequin_skills()
		"tutorial_elite":
			return _tutorial_elite_skills()
		"beelzebub_devourer":
			return _beelzebub_devourer_skills()
		"jeff_greed_boss":
			return _jeff_greed_boss_skills()
		"jeff_gang_beauty":
			return _jeff_gang_beauty_skills()
		"jeff_gang_bruiser":
			return _jeff_gang_bruiser_skills()
		"jeff_gang_soloist":
			return _jeff_gang_soloist_skills()
		"jeff_chorus_event":
			return _jeff_chorus_event_skills()
		"wrong_survivor":
			return _wrong_survivor_skills()
		"empyrean_soldier":
			return _empyrean_soldier_skills()
		"marco_empyrean_berserker":
			return _marco_empyrean_berserker_skills()
		"corrupted_light_devourer":
			return _corrupted_light_devourer_skills()
		
	return "Нет данных о способностях."

static func get_single_skill_text(unit: CombatUnit, skill_type: String) -> String:
	if unit == null:
		return ""
	var full_text: String = get_skills_text(unit)
	if full_text.is_empty() or full_text == "Нет данных о способностях.":
		return ""

	var target_char := ""
	var start_idx := -1
	match skill_type:
		"basic":
			target_char = "⚔"
		"enhanced_basic":
			if unit.id == "lenskaya_sky_guardian":
				start_idx = full_text.find("🏹 [b]Усиленная базовая")
				if start_idx == -1:
					start_idx = full_text.find("Усиленная базовая")
				target_char = "🏹"
			elif "💥" in full_text:
				target_char = "💥"
			else:
				target_char = "⚔"
		"skill_q":
			target_char = "🔷"
		"skill_e":
			target_char = "🔹"
		"ult":
			target_char = "✨"
		_:
			return ""

	if start_idx == -1:
		start_idx = full_text.find(target_char)
	if start_idx == -1:
		match skill_type:
			"basic": start_idx = full_text.find("Базовая")
			"enhanced_basic": start_idx = full_text.find("Усиленная")
			"skill_q": start_idx = full_text.find("Навык Q")
			"skill_e": start_idx = full_text.find("Навык E")
			"ult": start_idx = full_text.find("Сверхспособность")
		if start_idx == -1:
			return ""

	var all_markers := ["⚔", "💥", "🔷", "🔹", "✨", "💡", "💎", "⚡", "🎯", "🌙", "🌟", "💫", "🕊", "🔗", "🌌", "🌀", "•", "👁", "🩸", "⏳", "👑", "🌪", "💚", "🐾", "🏹", "⚖"]
	var end_idx := full_text.length()
	for m in all_markers:
		if m == target_char:
			continue
		var m_idx := full_text.find(m, start_idx + 1)
		if m_idx != -1 and m_idx < end_idx:
			if skill_type == "skill_e" and m == "🔹":
				continue
			end_idx = m_idx

	var result := full_text.substr(start_idx, end_idx - start_idx).strip_edges()
	return result

static func _marina_skills(eidolon: int) -> String:
	return "⚔ Базовая: 80% СА по одной цели. +1 ОН, +20 ЭН.\n" + \
	"🔷 Навык Q (1 ОН): 110% СА по всем врагам.\n" + \
	"🔹 Навык E (2 ОН): накладывает Подавление на всех врагов на 3 хода.\n" + \
	"✨ Сверхспособность (100 ЭН): 180% СА по всем, накладывает Подавление на 3 хода.\n" + \
	"💡 Талант: Подавление понижает скорость цели на 8% и её ШПЭ на 10% за уровень. " + \
	"Союзники наносят по целям на 10% больше урона (периодический урон повышен на 15%). " + \
	"Пробитие цели под Подавлением задерживает её ход на дополнительные 50%.\n" + \
	"⚡ Е1: Подавление считается DoT-уроном (до 5 стаков) и наносит 50% СА Марины в ход врага. Эффекты таланта складываются от количества стаков."

static func _sara_skills(eidolon: int) -> String:
	var e_str := ""
	if eidolon >= 1:
		e_str = "\n   Э1: базовая восстанавливает 10% ХП."
	return "⚔ Базовая: 55% СА. +1 ОН, +20 ЭН." + e_str + "\n🔷 Навык Q (1 ОН): лечение 20%+200 ХП, «Заплатка» 2 хода.\n🔹 Навык E (2 ОН): снять 1 дебафф, +20% к лечению, ускорение 30%, Заплатка.\n✨ Аря (140 ЭН): 80 ИД — смерть заблокирована; по окончании массовый хил.\n💡 Талант: Заплатка — хил в ход и возврат урона."

static func _arseniy_skills(unit: CombatUnit) -> String:
	var in_dev := ArseniyAbilities.is_new_development(unit)
	var header := ""
	if in_dev:
		header = "🔶 «Новая разработка» активна — усиленные версии доступны!\n\n"
	
	var q_line := ""
	if in_dev:
		q_line = "🔷 Усил. Q (1 ОН): +30% СА + 150 от СА Арсения союзнику, 1 ход."
	else:
		var free_str := " (1 ОН)"
		if unit.eidolon >= 2:
			free_str = " (бесплатно, Э2)"
		q_line = "🔷 Навык Q: 100% СА по 3 врагам" + free_str + "."
		
	var basic_line := ""
	if in_dev:
		basic_line = "⚔ Усил. базовая (+1 ОН): «Тёмная печать» 2 хода, продвижение 10%."
	else:
		basic_line = "⚔ Базовая (+1 ОН): 60% СА по одной цели."
		
	return header + basic_line + "\n" + q_line + "\n🔹 Навык E (2 ОН): «Новая разработка» на 2 следующих действия.\n✨ Сверхспособность (110 ЭН): 230% СА, +1 ОН. Только в «Новой разработке».\n💡 Талант: усиление союзника / усил. базовая → +10% к своему действию."

static func _pusenkov_skills(eidolon: int) -> String:
	var e_str := ""
	if eidolon >= 3:
		e_str = " (Е3: урон +20%)"
	return "⚔ Базовая: 150% СА" + e_str + ". По «Живым или мёртвым» Кирилл тратит 1 ОН и продвигает себя на 100%.\n⚔ Усил. базовая: 280% СА (+30% от следа)" + e_str + ". Всегда Крит (крит. урон удваивается). Снимает «Живым или мёртвым» за доп. 300% СА (440% при Е6).\n🔷 Навык Q (1 ОН): Накладывает «Приоритетную Цель». Продвигает Кирилла на 80%, +20 СКР на 2 хода.\n🔹 Навык E (2 ОН): 70% СА" + e_str + ". Защита цели −40% на 1 ход, задержка цели на 65%.\n✨ Сверхспособность (160 ЭН): Кирилл Недосягаем до применения Усил. базовой. Накладывает «Приоритетную Цель» (повторно — «Живым или мёртвым»).\n💡 Талант: Каждая 4-я базовая атака усиленная. Враги с целями получают +20% (доп. +20% при Е2) крит. урона."

static func _kaori_skills(eidolon: int) -> String:
	return "⚔ Базовая: 100% СА по одной цели.
⚔ Усил. базовая: 150% СА, истощает стойкость на доп. 20% (30% при Е1). Восстанавливает 1 ОН при Е6.
🔷 Навык Q (1 ОН): Получает «В тумане» (Недосягаемость) на 2 хода. След. атака +100% Физ. урона.
🔹 Навык E (2 ОН): кидает сюрикен силой (50 * ЭП)% СА + 30% СА. При повторном выборе доступен Усиленный E (0 ОН).
🔹 Усиленный Навык E (0 ОН): наносит (100 * ЭП)% СА + 100% СА, снимает усиленное состояние.
✨ Сверхспособность (130 ЭН): наносит (100 * ЭП)% СА + 100% СА. Допускает бесплатный повтор на 2 хода.
💡 Талант: Нанесение урона делает след. базовую атаку усиленной. След 1: при собственном пробитии наносит доп. урон (150 * ЭП)% СА."

static func _shoji_skills(eidolon: int) -> String:
	return "[color=yellow]⚔ Базовая атака:[/color] Наносит 120% СА выбранному противнику (E1 снижает огненное сопр. цели на 40% на 3 хода).\n" + \
	"[color=yellow]🔷 Навык Q (1 ОН):[/color] 160% СА цели, взрывает все ДоТы (соседние цели получают 80% СА и 40% урона взрыва Горения).\n" + \
	"[color=yellow]🔹 Навык E (1 ОН):[/color] 70% СА цели и 30% СА соседям. Накладывает Горение Сёдзи (1 стак, 120% СА) на 3 хода.\n" + \
	"[color=yellow]✨ Сверхспособность (110 ЭН):[/color] 130% СА всем врагам. Взрывает все ДоТы на врагах, обновляет его Горения и вешает Горение на всех на 2 хода.\n" + \
	"[color=yellow]💡 Талант:[/color] Враги с Горением Сёдзи получают 120% СА урона за ход. За каждый дебафф DoT на цели защита цели падает на 2% (макс. 30%)."

static func _void_soldier_skills() -> String:
	return "⚔ Атака: 105% СА по случайному союзнику.\nКаждый 4-й ход: «Удар по площади» — 50% СА по всем союзникам."

static func _void_elite_skills() -> String:
	return "⚔ Атака: 110% СА по случайному союзнику.\nКаждый 2-й ход: «Волна Пустоты» — 85% СА по ВСЕМ союзникам.\nКаждый 3-й ход: «Поглощение» — лечит себя на 8% макс. ХП."

static func _void_boss_skills() -> String:
	return "⚔ Атака: 120% СА по одной цели.\nКаждые 3 хода: «Ледяное Заточение» — наносит урон и замораживает цель (пропуск хода).\nКаждые 4 хода: «Коллапс Звезд» — обрушивает АоЕ удар силой 110% СА по всем союзникам."

static func _void_armored_skills() -> String:
	return "⚔ Атака: 110% СА по одной цели.
Каждые 2 хода: «Адская броня» — получает на 40% меньше урона. Пробитие уязвимости снимет броню и нанесет x2 урон пробития."

static func _server_virus_skills() -> String:
	return "🌐 [color=red]СЕРВЕРНЫЙ ВИРУС (БОСС)[/color] — ХП: 405000\n\n" + \
	"⚔ Атака: 100% СА по одной цели.\n" + \
	"🔷 Переполнение буфера (Раз в 4 х.): 120% СА по всем героям (84% СА при 20+ Векторах). Если у отряда есть 20+ Векторов, урон снижен на 30%, босс получает 10% отраженного чистого урона и дает +5 Векторов. Иначе отряд теряет 15% энергии и получает -20% СА на 2 хода!\n" + \
	"🔹 Троянский скрипт (Раз в 4 х.): 100% СА по герою с наивысшей СА и накладывает «Троян» на 2 хода (-20% СА, тики 30% СА вируса). Наличие щита отражает 100% СА героя в босса!\n" + \
	"⚡ Задержка пакетов: 110% СА цели и 50% соседям, снижает их скорость на -15% на 2 хода.\n" + \
	"🛡 Пассивно — Файрвол: 4 слоя защиты (-25% входящего не-Бинарного урона). Каждый удар Бинарного урона сбивает 1 слой (+25% к Бинарному урону). При снятии всех слоёв отряд восстанавливает +10 Векторов, а босс получает +20% уязвимости на 2 хода. Пробитие уязвимости приносит +40 Векторов!"

static func _ortho_mutant_skills() -> String:
	return "🧬 [color=red]ОРТО МУТАНТ (ЭЛИТА)[/color] — ХП: 116000\n\n" + \
	"⚔ Разрастание биомассы: 150% СА по одной цели.\n" + \
	"☣ Выброс био-спор (Каждые 3 х.): 80% СА по всем союзникам и призывает до 2 Орто-спор.\n" + \
	"🧪 Пассивно — Кислотный мутаген: постоянно находится под воздействием мутагена (DoT-статус для Следа 3 Жоана Духа решимости на +50% КУ).\n" + \
	"💥 Слабость к AoE: Получает на 30% больше урона от AoE-атак (Эрудиция / атаки по площади).\n" + \
	"🦠 Симбиоз спор: Уничтожение каждой призванной Орто-споры сносит Орто Мутанту 30 ед. стойкости!"

static func _ortho_spore_skills() -> String:
	return "🦠 [color=orange]ОРТО-СПОРА[/color] — ХП: 27000\n\n" + \
	"⚔ Атака споры: 60% СА по одной цели.\n" + \
	"💥 При гибели: Снижает стойкость Орто Мутанта на 30 ед."

static func _infected_skills() -> String:
	return "☣ [color=orange]ЗАРАЖЁННЫЙ[/color] — ХП: 49500\n\n" + \
	"⚔ Инфекционный укус: 95% СА по одной цели. Если у цели нет щита, накладывает Выветривание на 2 хода.\n" + \
	"⚡ Пассивно — Данные вируса: При поражении восполняет +4 Вектора Консоли.\n" + \
	"💥 Нестабильный патоген: Если погибает при HP < 30%, взрывается, нанося 15% своего макс. HP соседним врагам."

static func _citadel_cleaner_skills() -> String:
	return "🤖 [color=orange]ЧИСТИЛЬЩИК ЦИТАДЕЛИ[/color] — ХП: 38000\n\n" + \
	"⚔ Протокол стерилизации: 100% СА по одной цели.\n" + \
	"🔷 Импульс фильтрации: 80% СА цели и по 40% СА соседям (50% шанс Горения на 2 хода).\n" + \
	"⚡ Сенсорная перегрузка (Пассивно): DoT или Бинарный урон снижают защиту на 20% на 2 хода и задерживают ход на 15%.\n" + \
	"💥 Взрыв ядра [Взломан]: При уничтожении взрывается, нанося 12% макс. ХП союзным врагам и накладывая Кровотечение на 2 хода (складывается до 5 раз)."

static func _ortofetamin_horror_skills() -> String:
	return "☣ [color=red]УЖАС ОРТОФЕТАМИНА (ЭЛИТНЫЙ)[/color] — ХП: 135000\n\n" + \
	"🛡 Симбиоз с Заражёнными: Получает на 25% меньше урона за каждого живого Заражённого (до -50%).\n" + \
	"🧬 Выброс мутагена: 60% СА по всему отряду и призыв до 2 Заражённых (1 раз в 3 хода).\n" + \
	"💉 Ортофетаминовый впрыск: 180% СА по бойцу с наивысшей СА (Катарина) и снижение его СА на 15% на 2 хода.\n" + \
	"💥 Химический разрыв: 120% СА цели и по 60% СА соседям."

static func _shoji_vz_skills() -> String:
	return "🖥 [color=red]СЁДЗИ ВЗ (БОСС — 2 ФАЗЫ)[/color] — ХП: 240000 / 290000\n\n" + \
	"[color=yellow]ФАЗА 1:[/color]\n" + \
	"🤖 Авторизация протокола: Призывает 2 Взломанных Чистильщиков Цитадели (1 раз в 3 хода).\n" + \
	"🛡 Брандмауэр Цитадели: Пока Чистильщики живы, прямой урон снижен на 40% (DoT-урон наносит 100%).\n" + \
	"📡 Потоковый импульс: 120% СА цели и по 60% соседям.\n" + \
	"👾 Вирусное проникновение: 180% СА цели и Вирусный ожог (DoT 80% СА) на 2 хода.\n" + \
	"🔄 Инверсия протокола: Атакует 2 случайные цели по 100% СА и задерживает их действие на 15%.\n\n" + \
	"[color=yellow]ФАЗА 2:[/color]\n" + \
	"⚡ Тотальная перезагрузка: Мгновенно восстанавливает ХП и призывает 2 Чистильщиков.\n" + \
	"🌐 Уязвимость ядра: Получаемый Бинарный и DoT урон увеличен на +5% за каждый активный DoT на боссе (макс. +30%).\n" + \
	"💥 Каскадный сбой (Сверхспособность): 150% СА по всем героям. Урон снижается на 10% за каждый стак Кровотечения на боссе (до -50% при 5 стаках!).\n" + \
	"⚡ Перегрузка терминала: 140% СА цели, 70% соседям (+40% урона по ослабленным)."

static func _velzebul_boss_skills() -> String:
	return "👑 [color=red]ВЕЛЬЗЕВУЛ (БОСС — 2 ФАЗЫ)[/color] — ХП: 320000 / 400000\n\n" + \
	"❄ Сопротивление Льду: 40% базового сопротивления Ледяному элементу.\n" + \
	"🛡 Панцирь Антиматерии: Входящий урон снижен на 25% (снимается физ. срезкой Катарины).\n" + \
	"💥 Нестабильность Антиматерии: При падении ХП ниже 80% и 50% наносит себе 7% макс. ХП чистым уроном (помогает снять Сломленный дух Катарины!).\n" + \
	"[color=yellow]ФАЗА 1:[/color]\n" + \
	"☠ Печать разложения: 200% СА по союзнику с наибольшей СА.\n" + \
	"🌌 Дыхание Бездны: 80% СА по всему отряду.\n" + \
	"🩸 Гнилостное расщепление: 115% СА цели, 55% соседям и срез защиты цели на -15% на 2 хода.\n\n" + \
	"[color=yellow]ФАЗА 2 (Истинная Владычица Мух):[/color]\n" + \
	"🌪 Рой Антиматерии: 80% СА по всему отряду.\n" + \
	"⚡ Смертоносное жало: 200% СА по одной цели.\n" + \
	"💥 Совершает серии из двух сокрушительных действий за ход!"

static func _rimes_final_boss_skills() -> String:
	return "👑 [color=red]РАЙМС • ФИНАЛЬНЫЙ БОСС (НЕДЕЛЬНЫЙ БОСС — 3 ФАЗЫ)[/color]\n\n" + \
	"🛡 Недельный босс: Иммунитет к Казни и расщеплению. 40% сопротивления мнимому урону.\n" + \
	"🌌 Тактика: Антиматерия.\n\n" + \
	"[color=yellow]ФАЗА 1 (ХП: 280 000 | СА: 2100 | ЗАЩ: 1150):[/color]\n" + \
	"⚔ Гравитационный раскол: 175% СА цели с наивысшей СА, 65% соседям (0 урона Ленской в Изнанке).\n" + \
	"❄ Ледяное расщепление энтропии: AoE 85% СА (урон снижен на 25%, если цель ускорена Вельзевул/следом).\n" + \
	"🌌 Сжатие анти-материи: AoE 100% СА + кража 10 Зеро (урон снижен на 20%, если Зеро > 0).\n\n" + \
	"[color=yellow]ФАЗА 2 (ХП: 380 000 | СА: 2200 | ЗАЩ: 1250):[/color]\n" + \
	"✨ Доступен «ХОР ЧЕЛОВЕЧЕСТВА» (Помощь на панели справа)!\n" + \
	"🕳 Сингулярность забвения: AoE 105% СА + Зона коллапса (3 стака: -20% входящего урона).\n" + \
	"🔀 Инверсия горизонтов: по 115% СА двум случайным союзникам.\n\n" + \
	"[color=yellow]ФАЗА 3 (ХП: 690 000 | СА: 2380 | ЗАЩ: 1350):[/color]\n" + \
	"🐾 Зов Бездны: призывает «Лапы Ничто» на все свободные позиции.\n" + \
	"👑 Сверхспособность «По воле дирижёра»: Подготовка 1 ход. На 2 ход босс и все живые лапы наносят массовый урон и сжигают энергию. Уничтожение ВСЕХ лап срывает атаку и срезает 30% Защиты босса на 2 хода!\n" + \
	"🌌 Пульсация сингулярности: AoE 90% СА (Зеро поглощает до 50% урона).\n\n" + \
	"[color=cyan]ПОМОЩЬ: «ХОР ЧЕЛОВЕЧЕСТВА» (Фазы 2 и 3):[/color]\n" + \
	"• 12 зарядов: +1 за ульту союзника (Каори/Катарина 1 раз за серию), +1 за пробитие босса, +1 за каждые 12 ходов отряда.\n" + \
	"• При 12 зарядах: игрок выбирает союзника -> 100% энергии (или 12 желаний Жоана). Врагам наносится 12 ударов Чистого урона (по 10% СА + 3% макс. ХП команды за удар)."

static func _your_memories_skills() -> String:
	return "💎 [color=cyan]ТВОИ ВОСПОМИНАНИЯ (ЭЛИТНЫЙ ВРАГ — МНИМЫЙ ЭЛЕМЕНТ)[/color] — ХП: 115 000\n\n" + \
	"Уязвимости: Квантовая, Ледяная, Электрическая.\n" + \
	"❄ Пассивка «Отражение на льду»: когда герой накладывает дебафф, его Ледяной урон +15% на 3 хода.\n" + \
	"⏳ Пассивка «Тяжесть прошлого»: СА снижена на 8% за каждый дебафф (до -32%). Если скорость ниже базовой (подавление Марины), Защита снижена на 20%.\n\n" + \
	"[color=yellow]Способности:[/color]\n" + \
	"⏳ Фантомный кристалл: 150% СА мнимым уроном + Оцепенение (-20% скорости на 2 хода).\n" + \
	"⏳ Эхо забвения: AoE 90% СА мнимым уроном по всему отряду.\n" + \
	"💎 Призма памяти: окружает себя щитом-призмой. Любая ледяная атака разбивает призму, откладывает ход врага на 25% и восстанавливает +1 Очко Навыков!"

static func _void_paws_skills() -> String:
	return "🐾 [color=purple]ЛАПА НИЧТО (СВИТА ФИНАЛЬНОГО БОССА)[/color] — ХП: 45 000\n\n" + \
	"Уязвимости: Квантовая, Ледяная, Физическая.\n" + \
	"🐾 Хватка Бездны: атакует случайного союзника (75% СА) и высасывает 15 энергии.\n" + \
	"🌌 Сдерживание Зеро: за каждые 20 Зеро команды потеря энергии снижается на 5 (при 60+ Зеро высасывание полностью блокируется!), а Защита лапы падает на 10% за каждые 20 Зеро."

static func _antimatter_slave_skills() -> String:
	return "👾 [color=red]РАБ АНТИМАТЕРИИ (ОБЫЧНЫЙ ВРАГ)[/color] — ХП: 30 000 | Стойкость: 90\n\n" + \
	"Уязвимости: Ветряная, Огненная.\n" + \
	"Тактика: Пробитие, Духи Памяти.\n\n" + \
	"[color=yellow]Способности:[/color]\n" + \
	"⚔ Клеймо энтропии: Наносит 100% СА выбранному союзнику.\n" + \
	"🌌 Аннигиляционный импульс: Наносит 60% СА всем союзникам.\n\n" + \
	"[color=cyan]Особенности тактики:[/color]\n" + \
	"💥 Коллапс пробития: При пробитии уязвимости взрывается, нанося другим противникам урон в размере 15% от их макс. ХП и снижая их стойкость на 30 ед.\n" + \
	"🌸 Реакция на Духа Памяти: Удары Духа Памяти снимают на 50% больше стойкости и продвигают действие владельца Духа на 10%!"

static func _insurgent_skills() -> String:
	return "⚔ [color=orange]ВОССТАВШИЙ (ЭЛИТНЫЙ ВРАГ)[/color] — ХП: 225 000 | Стойкость: 240\n\n" + \
	"Уязвимости: Мнимая, Электрическая, Квантовая.\n" + \
	"Тактика: Пробитие уязвимости.\n\n" + \
	"[color=yellow]Способности:[/color]\n" + \
	"⚔ Яростный взмах: Наносит 120% СА выбранному союзнику.\n" + \
	"⚡ Подавление мятежа: Наносит 80% СА цели и 40% СА соседям.\n" + \
	"🩸 Подготовка бунта: Переходит в режим концентрации на 1 ход. В следующий ход обрушит «Кровавый бунт» (180% СА по всем союзникам).\n\n" + \
	"[color=cyan]Особенности тактики:[/color]\n" + \
	"💥 Срыв подготовки: Пробитие уязвимости во время подготовки прерывает атаку, откладывает действие врага на 40% и накладывает статус «Сломленный дух» (Защита -20%, получаемый урон Пробития и Суперпробития +100%) на 2 хода!"

static func _kyle_rebel_leader_skills() -> String:
	return "👑 [color=red]КАЙЛ • ЛИДЕР ВОССТАНИЯ (БОСС — 2 ФАЗЫ)[/color]\n\n" + \
	"Уязвимости: Ветряная, Квантовая, Физическая.\n" + \
	"Тактика: Духи Памяти и Пробитие уязвимости.\n\n" + \
	"[color=yellow]ФАЗА 1 (ХП: 350 000 | Стойкость: 360):[/color]\n" + \
	"⚔ Меч возмездия: 130% СА одной цели.\n" + \
	"🌪 Волна восстания: 75% СА всем союзникам.\n" + \
	"🛡 Завеса восстания: Окружает себя щитом (6 стаков): блокирует уязвимости, входящий урон -40%. Атаки Духов Памяти снимают по 2 стака за удар!\n" + \
	"⚡ Казнь тиранов: 220% СА по одной цели. Если на поле есть Дух Памяти, он блокирует 70% урона без вреда для себя, а Кайл получает отдачу (теряет 40 стойкости и задерживает ход на 20%)!\n\n" + \
	"[color=yellow]ФАЗА 2 (ХП: 400 000 | Стойкость: 420):[/color]\n" + \
	"⚔ Кровавый рассвет: 160% СА цели и 80% соседям.\n" + \
	"💥 Неукротимый мятеж: 110% СА по всем союзникам, вешает «Подавление мятежа» (-30% наносимого урона на 2 хода).\n" + \
	"🔥 Воодушевление восстания: Кайл повышает свой Крит. шанс на 30% и Крит. урон на 60% на 2 хода.\n" + \
	"⚡ Казнь тиранов (Усиленная): 280% СА цели с наивысшей СА. Дух Памяти по-прежнему блокирует 70% урона, а Кайл теряет 60 стойкости и задерживает ход на 30%!\n\n" + \
	"[color=cyan]Особенности взаимодействия:[/color]\n" + \
	"🌸 Духи Памяти: Каждая атака Духа снимает 2 стака Завесы, накладывает «Раскол разума» (+15% получаемого урона кайлом, до 3 стаков), восстанавливает 5 энергии всей команде и снимает 20 доп. стойкости!\n" + \
	"🎯 Пробитие: Команды на Пробитие получают полные бонусы урона, а при пробитии стойкости Кайл теряет все защитные статусы."

static func _phantom_mnemoglyph_skills() -> String:
	return "🏃 [color=green]БЕГУН-МУТАНТ (РЯДОВОЙ)[/color]\n\n" + \
	"Уязвимости: Ветряная, Огненная, Физическая.\n\n" + \
	"[color=yellow]Способности (2 умения):[/color]\n" + \
	"🌀 Глиф искажения: Наносит 100% СА ветряного урона выбранной цели.\n" + \
	"📜💥 Резонанс пустоты: Наносит 70% СА основной цели и 35% смежным союзникам.\n\n" + \
	"[color=cyan]Особенности и Духи Памяти:[/color]\n" + \
	"🌸 Диссонанс эха: Атаки Духа Памяти снимают дополнительно 15 стойкости и продвигают владельца на 10%.\n" + \
	"💥 Коллапс эха: При пробитии стойкости (при наличии Духа) детонирует, получая 15% макс. ХП истинного урона и даруя 5 энергии отряду!"

static func _echo_devourer_skills() -> String:
	return "🌀 [color=purple]∆∑‡Í (ЭЛИТА)[/color]\n\n" + \
	"Уязвимости: Мнимая, Квантовая, Ветряная.\n\n" + \
	"[color=yellow]Способности (3 умения):[/color]\n" + \
	"🌌 Жатва отражений: Наносит 120% СА квантового урона цели и крадет 10 ед. энергии.\n" + \
	"🌀☠ Иссушение (Wither): Ограничивает максимальное восстанавливаемое ХП всех союзников на 30% (шкала закрашивается серыми диагональными полосами). Всё отнятое ХП формирует «Счётчик Иссушения». Каждая атака союзника выбивает из ∆∑‡Í 1% восстанавливаемого ХП и наносит ему 10% от счётчика истинным уроном. При полном возврате ХП счётчик лопается, нанося ∆∑‡Í 50% от счётчика чистым уроном и отключая навык на 3 хода!\n" + \
	"💥❄ Сверхспособность:\n" + \
	"  • Если счётчик Иссушения неактивен или активен <3 ходов: снижает получаемый урон на 40%, затем бьет цель на 115% СА с базовым шансом 90% Заморозить на 1 ход (расчёт через ШПЭ vs Сопротивление эффектам).\n" + \
	"  • Если счётчик активен >=3 ходов: обрушивает по 10 ударов по 15% СА на каждого союзника с базовым шансом 80% Заморозить на 1 ход!\n\n" + \
	"[color=cyan]Слабость к частым атакам:[/color]\n" + \
	"⚡ Нестабильный резонанс: Пассивно теряет 0.5% макс. ХП при любой атаке союзника (1.0% от Духов Памяти + 10 энергии владельцу)."

static func _crypt_keeper_wraith_skills() -> String:
	return "⚰ [color=white]МНЕМОГЛИФ ИЗНАНКИ (ЭЛИТА)[/color]\n\n" + \
	"Уязвимости: Физическая, Огненная, Мнимая.\n\n" + \
	"[color=yellow]Способности (4 умения):[/color]\n" + \
	"⚔ Смертный приговор: Наносит 140% СА физического урона цели с наименьшим ХП.\n" + \
	"🔇 Гробница безмолвия: Наносит 110% СА и с базовым шансом 120% накладывает «Безмолвие» на 2 хода (блокирует навыки E и Q). Расчёт через ШПЭ vs Сопротивление эффектам. Духи Памяти не имеют навыков E/Q и полностью игнорируют этот статус!\n" + \
	"🔔 Погребальный звон: 90% СА цели и 45% соседям с шансом наложить Кровотечение (30% СА на 2 хода).\n" + \
	"🛡 Кристаллический панцирь: Активирует панцирь (-30% входящего урона до раскалывания).\n\n" + \
	"[color=cyan]Контратака Духов Памяти:[/color]\n" + \
	"🌸 Ментальное расщепление: Удары Духа Памяти мгновенно раскалывают панцирь и снимают +30 доп. стойкости! Пробитие стойкости Духом погружает Мнемоглиф Изнанки в оцепенение на 100% задержки хода!"

static func _chronomaster_boss_skills() -> String:
	return "💋👑 [color=red]НААМА • ВОПЛОЩЕНИЕ ПОХОТИ (БОСС — 2 ФАЗЫ)[/color]\n\n" + \
	"Уязвимости: Квантовая, Ветряная, Мнимая.\n\n" + \
	"[color=yellow]ФАЗА 1: «Владычица Искушения» (4 умения):[/color]\n" + \
	"👁 Искушающий взор: 110% СА цели с базовым шансом 100% наложить «Очарование» (пропуск хода, входящий урон от Наамы +30%).\n" + \
	"🌹 Аромат греха: 80% СА цели и 40% соседям, снижает сопротивление эффектам на 20%.\n" + \
	"💋 Леопардовая комната: Наама и союзник с наивысшим ХП изолируются в комнате свиданий. Все остальные исчезают. Союзник отправляет поцелуи (до -3000 ХП за поцелуй, не опускаясь ниже 1), нанося Нааме 400% от реально потраченного ХП чистым уроном (не более 4% макс. ХП Наамы за удар, до 10 поцелуев). Каждый поцелуй даёт +8% скорости отряду на 3 хода!\n" + \
	"👑 Владычица страсти: AoE 75% СА всем союзникам с шансом очаровать каждого.\n\n" + \
	"[color=yellow]ФАЗА 2: «Абсолютное Воплощение Похоти» (4 умения):[/color]\n" + \
	"🗡 Абсолютное искушение: 130% СА одиночной цели (+40% бонус по очарованным).\n" + \
	"🩸 Объятия суккуба: 95% СА цели и 45% соседям с вампиризмом 50%.\n" + \
	"💋 Леопардовая комната: Повторный увод сильнейшего союзника на фатальное свидание.\n" + \
	"💥 Экстаз небытия: Ультимативный всплеск похоти на 120% СА всем целям (Духи Памяти перехватывают 40% урона).\n\n" + \
	"[color=cyan]Главная механика: Макс. ХП отряда и Духи Памяти:[/color]\n" + \
	"🛡✨ Поле страсти: Суммирует макс. ХП союзников и Духов Памяти. Если суммарное ХП >= 26 000, Наама подавлена (-30% к защите от урона). В Леопардовой комнате урон поцелуев скейлится как 400% от потраченного ХП (до 120 000 за 10 поцелуев), поэтому команды с высоким ХП могут безопасно нажать максимум поцелуев и получить до +80% скорости!"

static func _dasha_skills(eidolon: int) -> String:
	return "⚔ Базовая: 60% СА по одной цели.
⚔ Усил. базовая: 160% СА цели и 90% соседям (в Танце кругов).
🔷 Навык Q (1 ОН): 220% СА цели и соседям. Пробитым уязвимостям наносит урон Суперпробития.
🔹 Навык E (2 ОН): Переходит в «Танец кругов». Сбрасывается, если HP упадет ниже 20%. Мгновенный взмах бонус-атаки (След 2).
✨ Сверхспособность (140 ЭН): Даша теряет 30% макс. ХП и входит в «Перегрузку» на 2 хода (Навык Q бесплатен, бонус-атаки усилены).
💡 Талант: В Танце кругов пробитие дает стак «Пируэта». На 3 стаках Даша немедленно бьет бонус-атакой."

static func _danill_skills(eidolon: int) -> String:
	return "⚔ Базовая: 50% защиты Данилла по одной цели (100% при Е1).\n" + \
	"🔷 Навык Q (1 ОН): щит на союзника (40% ЗАЩ + 300) на 3 хода.\n" + \
	"🔹 Навык E (2 ОН): щит на Данилла (50% ЗАЩ + 400) на 3 хода. Входит в Провокацию на 3 хода, снижая урон пати на 30%. При разрушении щита — АоЕ бонус-атака и +1 ОН.\n" + \
	"✨ Сверхспособность (130 ЭН): Массовый щит на всех (25% ЗАЩ + 300) на 2 хода.\n" + \
	"💡 Талант: Получение урона дает до +30% защиты. Погибший союзник дает постоянные +30% защиты отряду."

static func _vika_skills(eidolon: int) -> String:
	return "[color=yellow]⚔ Базовая атака:[/color] Наносит 50% СА выбранному квантовому врагу.\n\n" + \
			"[color=yellow]🔷 Навык Q (1 ОН):[/color] Наносит 140% СА цели и 40% от макс. ХП Вики соседям.\n\n" + \
			"[color=yellow]🔹 Навык E (2 ОН):[/color] Тратит 50% текущего ХП (до 1 ед. если ХП <= 50%). СА увеличивается на 50% от потерянного ХП на 3 хода, действие продвигается на 50%.\n\n" + \
			"[color=yellow]✨ Сверхспособность (110 ЭН):[/color] Наносит 280% СА + 30% макс. ХП цели, соседи получают 50% СА + 30% макс. ХП. Входит в Пробуждение на 2 хода.\n\n" + \
			"[color=yellow]💡 Талант:[/color] Если ХП Вики опустилось до 20%, восстанавливает 100% ХП и продвигает действие. Может сработать 1 раз за бой.\n\n" + \
			"[color=cyan]Пробуждение:[/color] Лечит 30% макс. ХП в начале хода, наносимый урон снижен на 20%."

static func _dotseva_skills(eidolon: int) -> String:
	return "[color=yellow]⚔ Базовая атака:[/color] Наносит 110% СА выбранному противнику.
[color=yellow]⚔ Усиленная базовая:[/color] Наносит АоЕ урон 45% СА + (Калибровка * 40).
[color=yellow]🔷 Навык Q (1 ОН):[/color] 165% СА + 300 цели, 100% СА + 50 соседям.
[color=yellow]🔷 Усиленный Q (1 ОН):[/color] Наносит АоЕ урон в размере (Калибровка * 10)% СА + 350. Дает +1 Калибровку за каждого пораженного врага (След 3).
[color=yellow]🔹 Навык E (2 ОН):[/color] Доцева получает +5 стаков Калибровки и бьет АоЕ бонус-атакой силой 100% СА + 300.
[color=yellow]🔹 Усиленный Навык E (1 ОН):[/color] Вешает статус 'Должник' на 3 врагов. При их смерти Доцева получает +2 стака Калибровки, а соседи получат урон. (Е6 вешает Должника на всех, а навык связывает урон).
[color=yellow]✨ Сверхспособность (100 ЭН):[/color] Входит в «Легкий туман» на 2 хода, усиливая приемы.
[color=cyan]След 2:[/color] Каждый свой ход Доцева гарантированно получает +2 заряда Калибровки."

static func _milena_skills(eidolon: int) -> String:
	return "[color=yellow]⚔ Базовая атака:[/color] Наносит 100% СА, снижает защиту цели на 20% на 1 ход (Е2: задерживает на 35%, Е4: продвигает Милену на 40%).
[color=yellow]🔷 Навык Q (1 ОН):[/color] Забирает у союзников по 10% макс. энергии и возвращает им её обратно. Продлевает Обертон на 3 хода.
[color=yellow]🔹 Навык E (2 ОН):[/color] Накладывает Обертон на 3 хода (СА пати +30% от СА Милены, скорость +15%, пробитие задерживает цель на доп. 50%).
[color=yellow]✨ Сверхспособность (300 ЭН):[/color] Заливает всю ЭН Обреченным и заставляет их ультовать по цепочке.
[color=cyan]Талант:[/color] Увеличивает ЭП союзников на 40% и СА на 5% от СА Милены."

static func _naama_skills(eidolon: int) -> String:
	return "[color=yellow]⚔ Базовая атака:[/color] Наносит 80% СА (Е1: +20% урона). Накладывает 2 стака Опьянения (След 3).\n\n" + \
			"[color=yellow]🔷 Навык Q (1 ОН):[/color] Наносит 120% СА цели и 50% соседям, накладывает по 3 стака Опьянения.\n\n" + \
			"[color=yellow]🔹 Навык E (2 ОН):[/color] Все враги с Опьянением получают 40% слабость к DoT на 2 хода.\n" + \
			"Если стаков > 10: после DoT их действие откладывается на 15%.\n" + \
			"Если стаков = 20: ЗАЩ падает на 20% до сброса стаков.\n\n" + \
			"[color=yellow]✨ Сверхспособность (130 ЭН):[/color] Наносит 100% СА всем врагам и накладывает «Поцелуй бездны» (урон врага -20%, ЗАЩ -15% по Следу 2).\n" + \
			"В следующий ход врага стаки Опьянения не сбросятся.\n\n" + \
			"[color=cyan]💡 Талант:[/color] В свой ход враг под Опьянением получает Wind DoT в размере (6% СА + 40) за каждый стак и сбрасывает стаки.\n" + \
			"Если DoT срабатывает вне хода врага, он дополнительно получает 2 стака Опьянения (3 при Е2)."

static func _lenskaya_skills(eidolon: int) -> String:
	return "[color=yellow]⚔ Базовая атака:[/color] Наносит 110% СА. В «Жале» заменяется на Усиленную (160% центру, 60% соседям).\n\n" + \
			"[color=yellow]🔷 Навык Q (1 ОН):[/color] Наносит 180% СА всем и замедляет на 20% на 2 хода.\n" + \
			"В «Жале» накладывает «Награду за голову» на 1 х (3 х при Е4). Если союзник бьет эту цель, Ленская совершает FUA силой 50% СА (70% цели + 40% соседям, если союзник ударил бонус-атакой. Е1 бьет 70% по всем, Е6 бьет чистым уроном).\n\n" + \
			"[color=yellow]🔹 Навык E (1 ОН):[/color] Потребляет все стаки Манипуляции и наносит выбранному врагу (22 * Манипуляция)% СА, и (6 * Манипуляция)% СА соседям.\n\n" + \
			"[color=yellow]✨ Сверхспособность (130 ЭН):[/color] 80% СА всем врагам, вход в «Жало» на 3 хода, даёт +2 Манипуляции, След 2 делает авто-выстрел по самому толстому врагу.\n\n" + \
			"[color=cyan]💡 Талант:[/color] Любая бонус-атака даёт Ленской +1 Манипуляцию (максимум — 47). Каждый заряд до 15 даёт ей +5% крит. шанса и +3% урона FUA всей команде.\n" + \
			"[color=cyan]След 3:[/color] Бонус-атака союзника повышает его СА на 15% на 2 хода (суммируется до 2х раз)."

static func _rimes_skills(eidolon: int) -> String:
	return "[color=yellow]⚔ Базовая атака:[/color] Наносит 160% СА (заменяется на Усиленную в Изоляции или навсегда при Е4).\n" + \
			"[color=yellow]⚔ Усиленная базовая:[/color] Наносит 270% СА.\n\n" + \
			"[color=yellow]🔷 Навык Q (1 ОН):[/color] Наносит 270% СА. Если ХП цели < 20% (и она не босс/элита), то Казнится (Е6 казнит боссов).\n" + \
			"[color=yellow]🔷 Улучшенный Q (1 ОН):[/color] Наносит 350% СА, снижает СА цели на 40% на 1 ход. Активируется в Изоляции.\n\n" + \
			"[color=yellow]🔹 Навык E (2 ОН):[/color] Вход в «Вечную Изоляцию» с противником (атакуют только друг друга, иммунитет к DoT и внешнему урону).\n" + \
			"Если ХП цели падает ниже 15% — она Казнится, а Раймс получает +1 ОД.\n" + \
			"Если Раймс умирает — избегает смерти, лечится на 30%, враг лечится на 70% утерянного ХП.\n\n" + \
			"[color=yellow]✨ Сверхспособность (140 ЭН):[/color] Наносит 500% СА выбранному противнику. Восстанавливает Раймсу 30% ХП. Казнит обычных врагов при <30% ХП. Даёт +1 ОН в Изоляции.\n\n" + \
			"[color=cyan]💡 Талант:[/color] Убийство врага даёт +10% скорости и +6% пробития сопр. (макс. 4 стака, 6 при Е1). На макс. стаках даёт +35% крит. шанса и 100% энергии по Следу 3.\n" + \
			"[color=cyan]Э1:[/color] Макс. стаки увеличены до 6. В начале боя Раймс мгновенно получает 2 стака таланта.\n" + \
			"[color=cyan]Э2:[/color] Убийство врага дает доп. действие (1 раз за ход)."

static func _isaac_skills(eidolon: int) -> String:
	return "[color=yellow]⚔ Базовая атака:[/color] Наносит 70% СА выбранному противнику. След 3: продвигает действие Айзека на 20%.\n\n" + \
			"[color=yellow]🔷 Навык Q (1 ОН):[/color] Наносит 75% СА всем врагам и даёт +2 стака «Теории на практике».\n" + \
			"На 8 стаках заменяется на Улучшенный Q (0 ОН при Е2): продвигает действие союзника на 100%, увеличивает его урон на +50% на 1 ход (Е4 снимает с него все ослабления).\n\n" + \
			"[color=yellow]🔹 Навык E (2 ОН):[/color] Наносит 100% СА цели и 50% соседям, повышая получаемый ими КУ на +35%, а наносимый ими урон падает на −20% на 3 хода.\n\n" + \
			"[color=yellow]✨ Сверхспособность (120 ЭН):[/color] Повышает КУ союзника на +60% и скорость на +16 ед. на 2 хода.\n\n" + \
			"[color=cyan]💡 Талант:[/color] Использование ульты союзниками даёт Айзеку +1 стак «Теории на практике» (макс 8). На 8 стаках Q становится Улучшенным.\n" + \
			"[color=cyan]След 1:[/color] Урон Айзека +50%, пока союзник под его ультимейтом.\n" + \
			"[color=cyan]След 2:[/color] Если в пати есть Сара и на Айзеке есть «Заплатка», он восстанавливает 5 энергии в начале хода."

static func _keloist_skills(eidolon: int) -> String:
	return "[color=yellow]⚔ Базовая атака:[/color] Наносит 80% СА chosen врагу. Урон стойкости: 50% от стандарта.\n\n" + \
			"[color=yellow]🔷 Навык Q (1 ОН):[/color] Наносит 90% СА всем врагам. Если на ком-то в пати есть «Ортощит», продвигает действие Келойста на 30%.\n\n" + \
			"[color=yellow]🔹 Навык E (2 ОН):[/color] Накладывает Ортощит на 3 хода союзнику. Получаемый им урон снижен на 40%. При его атаках Келойст дополнительно наносит 20% СА (без урона стойкости, макс 1 раз за ход по каждой цели. Е6 снимает 1 дебафф при касте).\n\n" + \
			"[color=yellow]✨ Сверхспособность (120 ЭН):[/color] Наносит 160% СА всем врагам. Урон стойкости: 125% от стандарта (Е1: +10% урона по целям с <30% ХП).\n\n" + \
			"[color=cyan]💡 Талант:[/color] Удары союзников по врагам дают Келойсту стаки «Командования» (макс 20). Каждый стак даёт ему +3% крит. шанса и +2% СА союзникам от СА Келойста.\n" + \
			"[color=cyan]След 1:[/color] Союзник под Ортощитом получает +20% СА от СА Келойста.\n" + \
			"[color=cyan]След 2:[/color] Келойст восстанавливает 5 энергии за каждого побежденного врага."

static func _musienko_skills(eidolon: int) -> String:
	return "[color=yellow]⚔ Базовая атака:[/color] Наносит 80% от макс. ХП. В «Аннигиляции» заменяется на Усиленную (115% ХП центру, 60% соседям).\n\n" + \
			"[color=yellow]🔷 Навык Q (1 ОН):[/color] Наносит 180% от макс. ХП выбранной цели (+30% урона, если ХП цели < 40%).\n" + \
			"В «Аннигиляции» наносит 240% ХП и режет защиту на −25% до окончания состояния.\n\n" + \
			"[color=yellow]🔹 Навык E (2 ОН):[/color] Вход в «Аннигиляцию бытия» (скорость +80%, Навык E блокируется. Повтор приемов досрочно прекратит состояние и взорвет 30%/60% накопленного урона чистым уроном).\n\n" + \
			"[color=yellow]✨ Сверхспособность (140 ЭН):[/color] Исцеляет Мусиенко на 20% ХП, наносит 200% ХП цели и 130% соседям. Казнит центр при <10% ХП.\n\n" + \
			"[color=cyan]💡 Талант:[/color] Использование навыков тратит 15% ХП. Каждое получение урона/расход ХП дает стаки (макс 6). При 6 стаках бьет FUA силой 140% ХП по всем и лечит 30% ХП.\n" + \
			"[color=cyan]След 3:[/color] макс. ХП повышается на +10% за каждого напарника из Рассвета Хаоса в отряде."

static func _joan_skills(eidolon: int) -> String:
	return "[color=yellow]⚔ Базовая атака:[/color] Наносит 100% СА выбранной цели.
[color=yellow]🔷 Навык Q (1 ОН):[/color] Наносит 120% СА выбранному противнику и моментально провоцирует по нему Бонус-атаку Таланта (110% СА).
[color=yellow]🔹 Навык E (2 ОН):[/color] Наносит урон в размере 20% макс. ХП Жоану, продвигает выбранного врага на 100%. Накладывает дебафф «Не промахнись» на 2 хода: если враг один, урон по нему увеличен на +50%, иначе на +20.
[color=yellow]✨ Сверхспособность (100 ЭН):[/color] Наносит 200% СА выбранному противнику и дает +1 уровень «Кофейного ликёра». (След 1: дает Марине +20 энергии при касте).
[color=cyan]💡 Талант:[/color] В начале хода дает Жоану 1 стак «Кофейного ликёра» (макс 2). Когда атака союзника задевает всех живых врагов, Жоан тратит 1 стак ликёра и наносит Бонус-атаку в размере 70% СА по самому плотному противнику.
[color=cyan]След 2:[/color] Если противник один, Взрывные атаки союзников наносят ему на 10% больше урона, а Групповые атаки — на 75% больше урона."

# === НАЙДИТЕ И ОБНОВИТЕ СТРОКИ НАВЫКА Е И ТАЛАНТА В _jeff_skills() ===
static func _jeff_skills(eidolon: int) -> String:
	return "[color=yellow]⚔ Базовая атака [Одиночная атака]:[/color] Наносит 100% СА выбранной цели. (Е4: лечит Джеффа на 10% макс. ХП).
[color=yellow]🔷 Навык Q (1 ОН) [Восстановление]:[/color] Лечит выбранного союзника на 20% макс. ХП Джеффа + 200, и соседей на 10% макс. ХП Джеффа + 50.
[color=yellow]🔹 Навык E (2 ОН) [Ослабление]:[/color] С базовым шансом 85% накладывает статус «Бассы! Слушай!» (Шок) на цель и двух её соседей на 2 хода.
[color=yellow]✨ Сверхспособность (160 ЭН) [Восстановление]:[/color] Массовый хилл отряда на 15% макс. ХП Джеффа + 200, заливает союзникам +20 энергии. (След 1: ультимейт обновляет длительность всех активных DoT на врагах).
[color=cyan]💡 Талант «Пошумите!» [Одиночная атака]:[/color] В начале хода Джефф получает статус «Пошумите!». При базовой атаке союзника Джефф тратит статус и проводит Бонус-атаку силой 30% макс. ХП Джеффа, с базовым шансом 85% накладывая на цель дебафф «Бассы! Слушай!».
[color=cyan]След 2:[/color] Наложение дебаффа «Бассы! Слушай!» лечит союзника с самым низким процентом ХП на 8% макс. ХП Джеффа + 50.
[color=cyan]След 3:[/color] Проведение бонус-атаки повышает исходящее исцеление Джеффа на 20% на 1 ход."

static func _valramors_skills(eidolon: int) -> String:
	return "[color=yellow]⚔ Базовая атака [Одиночная атака]:[/color] Наносит 120% СА выбранной цели.
[color=yellow]🔷 Навык Q (1 ОН) [Одиночная / Групповая при Е6]:[/color] Наносит 190% СА цели с базовым шансом 120% на срез защиты −40% на 2 хода (при Е6 бьет всех врагов).
[color=yellow]🔹 Навык E (1 ОН) [Поддержка]:[/color] Вешает «Передачу порчи» на союзника: его следующая атака срежет защиту цели на −40% на 3 хода (при мульти-ударе вешается на самого толстого врага).
[color=yellow]✨ Сверхспособность (120 ЭН) [Взрывная атака]:[/color] Наносит 300% СА цели и 100% соседям. Казнит не-боссов с ХП < 10% после атаки. Если ХП цели > 50%, вешает уязвимость к урону +20% на 2 хода. (Е4: задерживает ход на 20%).
[color=cyan]💡 Талант «Приказ принят» [Ослабление]:[/color] Каждая атака Валраморса с базовым шансом 100% режет АТК врага на -15%, СКР на -8% и вешает уязвимость к стихии первого героя в отряде на 3 хода.
[color=cyan]След 2:[/color] ШПЭ Валраморса увеличен на +35% от его шанса крит. попадания.
[color=cyan]След 3:[/color] Если Валраморс стоит на 1 месте (или всегда при Е6), его Крит. урон повышен на +80%, а Сила атаки повышена на +(ШПЭ)%."

static func _joan_spirit_skills(eidolon: int) -> String:
	return "[color=gold]⚔ Базовая атака [Одиночная]:[/color] 80% СА, дает +1 «Последнее желание».\n" + \
	"[color=gold]⚔ Усиленная базовая [Взрывная]:[/color] 220% СА цели и 180% соседям. Дает +2 «Сожаления» (0 ОН).\n\n" + \
	"[color=yellow]🔷 Навык Q (0 ОН) [Групповая]:[/color] 120% СА всем врагам. Дает «Сожаление» за каждого пораженного врага.\n\n" + \
	"[color=yellow]🔹 Навык E (4 Сожаления, 3 при Е1) [Групповая]:[/color] 300% СА всем (40 стойкости). За каждого отсутствующего врага ниже 5 наносит доп. 100% СА случайной цели. Дает +1 «Последнее желание» (+2 при Е1).\n\n" + \
	"[color=gold]✨ Сверхспособность:[/color]\n" + \
	"• Первое применение (12 Желаний): Вход в «Форму духа» (урон по Жоану -40%, все враги получают Мнимую уязвимость, открыты усиленные навыки).\n" + \
	"• Повторные применения (8 Желаний): 380% СА всем, игнорируя сопротивление. Если враг один — разделяет его на 5 целей (ХП делится на 5 и умножается на 3). Основная цель сохраняет умения, а копии в свой ход атакуют случайного союзника на 5% СА (позволяя Жоану быстрее копить Желания)!\n\n" + \
	"[color=cyan]💡 Талант:[/color] До Формы духа бьет авто-базовой по самому толстому врагу. Атаки врагов по отряду и урон себе дают по +1 Желанию за ход. При гибели не умирает, а сбрасывает Форму духа и лечится до 10% ХП!\n" + \
	"[color=cyan]След 1:[/color] Ульты и FUA союзников дают стаки золота (+4% СА пати за стак, до +48%).\n" + \
	"[color=cyan]След 2:[/color] Повторные применения Сверхспособности наносят на +30% больше урона, если живых врагов <= 3. Если остался один живой противник, то за каждые 4 атаки по нему любыми союзниками Жоан восстанавливает 1 «Последнее желание».\n" + \
	"[color=cyan]След 3:[/color] Если на враге есть DoT, получаемый им DoT урон снижается на 90%, но получаемый Крит. урон увеличивается на +50%."

static func _isaac_admin_skills(eidolon: int) -> String:
	return "[color=cyan]🌐 БИНАРНЫЙ УРОН:[/color] Увеличивается на +1% за каждый Вектор отряда. Игнорирует общие баффы урона (до E6), но усиливается дебаффами врагов и может быть критическим (критический урон снижен на 50%).\n\n" + \
	"[color=yellow]⚔ Базовая атака [Одиночная]:[/color] 100% СА физ. урона.\n" + \
	"[color=cyan]⚔ Усиленная базовая [Взрывная]:[/color] 180% СА цели и 120% соседям Бинарным уроном. E6: Восстанавливает 20 Векторов.\n\n" + \
	"[color=yellow]🔷 Навык Q (1 ОН) [Взрывная]:[/color] 170% цели и 80% соседям. Даёт +5 Векторов.\n" + \
	"[color=cyan]🔷 Улучшенный Q (1 ОН) [Взрывная]:[/color] Бинарный урон 250% цели и 160% соседям. Если Векторов < 50 даёт +8 Векторов, если >= 50 урон +40% (E4: накладывает уязвимость к Бинарному урону 20% на 2 хода. След 3: за каждые 10 Векторов +12% СА центру).\n\n" + \
	"[color=yellow]🔹 Навык E (1 ОН) [Отскоки / Протокол]:[/color] Разблокируется после 50 Векторов. 5 ударов по 70% СА Бинарным уроном (+40% урона при >= 60 Векторах). Если вся пати из Консоли и активен Взлом — активирует совместную атаку всех членов Консоли! След 2: +30% СА на 2 хода.\n\n" + \
	"[color=gold]✨ Сверхспособность (250 ЭН):[/color] Вход в «Взлом» на 3 хода (усиливает Базовую и Q). E2: Даёт 60 Векторов.\n\n" + \
	"[color=cyan]💡 Талант:[/color] Получение Векторов заливает столько же энергии. При переваливании за 101 Вектор проводит моментальный удар 400% СА Бинарным уроном по всем (-101 Вектор). E2: Атака таланта игнорирует 20% защиты цели.\n\n" + \
	"[color=cyan]Следы:[/color]\n" + \
	"• След 1: В состоянии «Взлом» наносимый Бинарный урон всех союзников увеличивается на 20%.\n" + \
	"• След 2: Навык Е увеличивает силу атаки Айзека на 30% на 2 хода.\n" + \
	"• След 3: За каждые 10 Векторов Улучшенный Навык Q дополнительно наносит центральной цели физ. Бинарный урон 12% СА Айзека.\n\n" + \
	"[color=purple]Эйдолоны:[/color]\n" + \
	"• Е1: В начале хода любого союзника (кроме Айзека), Айзек восстанавливает 3 Вектора.\n" + \
	"• Е2: Сверхспособность даёт 60 Векторов. Атака таланта игнорирует 20% защиты цели.\n" + \
	"• Е3: Уровень Базовой атаки и Навыков +20%.\n" + \
	"• Е4: Улучшенный Навык Q накладывает уязвимость к Бинарному урону 20% на поражённых врагов на 2 хода.\n" + \
	"• Е5: Уровень Таланта и Сверхспособности +20%.\n" + \
	"• Е6: Весь урон союзников считается Бинарным (+исходный элемент) и получает усиления урона. Усиленная Базовая атака восстанавливает 20 Векторов."

static func _sara_admin_skills(eidolon: int) -> String:
	return "[color=cyan]🌐 БИНАРНЫЙ УРОН:[/color] Увеличивается на +1% за каждый Вектор отряда. Может быть критическим (критический урон снижен на 50%).\n\n" + \
	"[color=yellow]⚔ Базовая атака [Одиночная]:[/color] 70% СА физ. урона. След 1: восстанавливает 10 Векторов (Е2: увеличивает получаемый врагом урон на 30% на 2 хода).\n\n" + \
	"[color=yellow]🔷 Навык Q (1 ОН) [Поддержка]:[/color] Зона «Среда разработки» на 3 хода. Бинарный урон пати увеличивается на +1% за каждую единицу скорости Сары выше 100 (до +60%). Каждое действие Сары даёт +3 Вектора.\n\n" + \
	"[color=yellow]🔹 Навык E (1 ОН) [Групповая]:[/color] Открывается после 30 Векторов на весь бой. 80% СА всем врагам Бинарным уроном, восстанавливает 15 Векторов (Е1: даёт пати +30% скорости на 2 хода).\n\n" + \
	"[color=gold]✨ Сверхспособность (180 ЭН):[/color] Даёт +20 Векторов. Немедленно заставляет ВСЕХ членов Консоли в пати активировать Навык E с фиксированными 30 Векторами (даже если он не открыт)! Пробитие всех типов сопротивления пати +20% на 3 хода (Е2: восстанавливает 1 ОН).\n\n" + \
	"[color=cyan]💡 Талант:[/color] При 100 Векторах фиксирует пул, продвигает Консоль на 100%, собирает излишек и на следующем сдвиге шкалы вливает его обратно (кд 3 хода).\n\n" + \
	"[color=cyan]Следы:[/color]\n" + \
	"• След 1: Базовая атака восстанавливает 10 Векторов.\n" + \
	"• След 2: За каждого союзника Консоли восстанавливает в начале боя 20 энергии.\n" + \
	"• След 3: Если Векторы >= 30, КШ и КУ всех союзников повышается на 20% и 50% соответственно.\n\n" + \
	"[color=purple]Эйдолоны:[/color]\n" + \
	"• Е1: Навык Е увеличивает скорость всех союзников на 30% на 2 хода (не складывается).\n" + \
	"• Е2: Сверхспособность восстанавливает 1 ОН. Базовая атака увеличивает получаемый врагом любой урон на 30% на 2 хода.\n" + \
	"• Е3: Уровень Базовой атаки и Навыков +20%.\n" + \
	"• Е4: Наносимый Сарой Бинарный урон увеличивается на 40%.\n" + \
	"• Е5: Уровень Таланта и Сверхспособности +20%.\n" + \
	"• Е6: Когда союзник наносит Бинарный урон, Сара наносит доп. урон 30% СА, а действие всех союзников продвигается на 3%.\n\n" + \
	"[color=orange]⚡ Техника [Поддержка]:[/color] Даёт +20 Векторов и +30% Бинарного урона пати на 3 хода."

static func _arseniy_admin_skills(eidolon: int) -> String:
	return "[color=cyan]🌐 БИНАРНЫЙ УРОН:[/color] Увеличивается на +1% за каждый Вектор отряда. Может быть критическим (критический урон снижен на 50%).\n\n" + \
	"[color=yellow]⚔ Базовая атака [Одиночная]:[/color] 70% СА квантового урона.\n\n" + \
	"[color=yellow]🔷 Навык Q (1 ОН) [Одиночная]:[/color] 120% СА квантового урона. Шанс 85% снизить Защиту цели на -30% на 2 хода (Е2: базовый шанс 100% снизить квант. сопротивление цели на 12% на 2 хода).\n\n" + \
	"[color=yellow]🔹 Навык E (2 ОН) [Групповая]:[/color] Открывается после 40 Векторов. 110% СА всем врагам Бинарным квантовым уроном. Шанс 85% увеличить получаемый ими Бинарный урон на +30% на 3 хода. След 1: При активации вне очереди восстанавливает 1 ОН.\n\n" + \
	"[color=gold]✨ Сверхспособность (150 ЭН) [Взрывная]:[/color] 180% СА центру и 90% соседям (шанс 85% снизить их исходящий урон на 30%). Если в отряде есть Консоль — урон становится Бинарным, а защита целей дополнительно падает на -20%!\n\n" + \
	"[color=cyan]💡 Талант:[/color] Удары союзников по врагам со срезанной Арсением защитой дают 3 Векторов. При превышении 150 Векторов -> немедленный АоЕ удар 300% СА Бинарным уроном с обнулением всех Векторов!\n\n" + \
	"[color=cyan]Следы:[/color]\n" + \
	"• След 1: Когда Навык Е активируется вне его хода (например, ультой Сары), он восстанавливает 1 очко навыков.\n" + \
	"• След 2: Если текущее значение Векторов > 40, то получаемый всеми противниками Бинарный урон увеличивается на 20%.\n" + \
	"• След 3: Если союзник использует Сверхспособность и тратит > 200 единиц энергии, Арсений увеличивает получаемый противниками урон на 30% на 3 хода (не складывается).\n\n" + \
	"[color=purple]Эйдолоны:[/color]\n" + \
	"• Е1: Победа над противником восстанавливает 5 энергии Арсению.\n" + \
	"• Е2: Навык Q имеет базовый шанс 100% понизить квантовое сопротивление цели на 12% на 2 хода.\n" + \
	"• Е3: Уровень Базовой атаки и Навыков +20%.\n" + \
	"• Е4: При атаке противника с ослаблениями Арсений наносит дополнительный Бинарный урон 40% от своей СА.\n" + \
	"• Е5: Уровень Таланта и Сверхспособности +20%.\n" + \
	"• Е6: Если Векторы >= 60, все типы сопротивлений противников понижаются на 20% (пока Векторы >= 60).\n\n" + \
	"[color=orange]⚡ Техника [Поддержка]:[/color] В начале боя даёт +10 Векторов."

static func _dasha_admin_skills(eidolon: int) -> String:
	return "[color=cyan]🌐 БИНАРНЫЙ УРОН:[/color] Увеличивается на +1% за каждый Вектор отряда. Может быть критическим (критический урон снижен на 50%).\n\n" + \
	"[color=yellow]⚔ Базовая атака [Одиночная]:[/color] 50% ЗАЩ мнимого урона. След 3: восстанавливает 2 Цифровых следа.\n\n" + \
	"[color=yellow]🔷 Навык Q (1 ОН) [Восстановление]:[/color] Сбрасывает Цифровой след до 0. Если было ровно 30 — исцеляет пати на 20% ЗАЩ Даши (Е6: Бинарный урон отряда +30% на 2 хода).\n\n" + \
	"[color=yellow]🔹 Навык E (2 ОН) [Групповая]:[/color] Открывается после 80 Векторов. 60% ЗАЩ Бинарным уроном всем врагам (Е2: урон +20%) и накладывает щит (20% ЗАЩ + 150) на 3 хода, усиленный Талантом (+3% за каждый Цифровой след).\n\n" + \
	"[color=gold]✨ Сверхспособность (210 ЭН) [Поддержка]:[/color] Даёт +20 Векторов и обновляет длительность всех щитов Даши до 3 ходов. Если есть Консоль — Бинарный урон отряда повышается на +50% на 1 ход.\n\n" + \
	"[color=cyan]💡 Талант:[/color] Накапливает до 30 «Цифровых следов» (+3% к прочности щитов за стак). След 1: +1 след за каждые 10 Векторов команды. След 2: Удар по щиту Даши даёт +1 Вектор и +2 следа.\n\n" + \
	"[color=cyan]Следы:[/color]\n" + \
	"• След 1: За каждые 10 полученных командой Векторов Даша получает 1 Цифровой след.\n" + \
	"• След 2: Когда союзник под действием щита Даши получает урон, команда получает 1 Вектор, а Даша получает 2 Цифровых следа.\n" + \
	"• След 3: Базовая атака восстанавливает 2 Цифровых следа.\n\n" + \
	"[color=purple]Эйдолоны:[/color]\n" + \
	"• Е1: За каждые 100 ед. защиты выше 3000 Даша получает 150 силы атаки.\n" + \
	"• Е2: Наносимый Навыком Е Бинарный урон увеличивается на 20%.\n" + \
	"• Е3: Уровень Базовой атаки и Навыков +20%.\n" + \
	"• Е4: Если здоровье любого союзника опускается ниже 20%, Даша немедленно применяет Навык Е без затрат ОН (1 раз за бой).\n" + \
	"• Е5: Уровень Таланта и Сверхспособности +20%.\n" + \
	"• Е6: Если использование Навыка Q тратит 30 Цифровых следов, Даша увеличивает Бинарный урон отряда на 30% на 2 хода.\n\n" + \
	"[color=orange]⚡ Техника [Поддержка]:[/color] Даёт +10 Цифровых следов и снижает входящий урон пати на 40% на 2 хода."

static func _shoji_swan_skills(eidolon: int) -> String:
	return "[color=cyan]🌐 БИНАРНЫЙ АДАПТЕР (СЁДЗИ • ЛЕБЕДИНОЕ ОЗЕРО):[/color] Роль зависит от позиции в отряде!\n" + \
	"[color=yellow]• Слот 1 (ДД) — Стойка «Вирус»:[/color] Все враги получают +40% Бинарного урона. В начале боя получает статус «Разрастание»: изначально понижает наносимый Сёдзи Бинарный урон на 50%, но каждый её ход это значение уменьшается на 15%, пока не начинает повышать наносимый ей Бинарный урон на 10%. Навык Q наносит Бинарный урон 145% цели и 50% соседям. Сверхспособность наносит на 35% больше Бинарного урона. (E2: Бинарный урон союзников +50%, свой КУ +1% за Вектор).\n" + \
	"[color=yellow]• Слот 2–4 (Саппорт / Сап-ДД) — Стойка «Танец»:[/color] В начале боя повышает Скорость всех союзников на +16%. Не-Бинарный урон союзников повышен на +25%. Любой Бинарный урон Сёдзи конвертируется в обычный урон ветра (до E6). Навык Q задерживает действие всех врагов на (Векторы/3 + 10)%, блокирует Q на 2 хода и заряжает Усиленную базовую атаку. Сверхспособность накладывает на всех врагов уязвимость ко всем типам урона на (Векторы * 0.75)% (до 50%) [при E1: 65%] на 2 хода. След 3: пока активен Танец, передовой боец (слот 1) получает пробитие всех сопротивлений на +1% за каждые 2 ед. скорости Сёдзи выше 110 (до +25%).\n\n" + \
	"[color=yellow]⚔ Базовая атака [Одиночная]:[/color] 95% СА урона ветра. След 1: восстанавливает 3 Вектора.\n" + \
	"[color=cyan]⚔ Усиленная базовая [Взрывная]:[/color] 125% СА цели и 35% СА соседям. Восстанавливает 13 Векторов.\n\n" + \
	"[color=yellow]🔷 Навык Q (1 ОН):[/color] Зависит от стойки (Вирус: Бинарный взрыв 170%/55%; Танец: Задержка действий всех врагов, перезарядка 2 хода, усиливает след. базовую).\n\n" + \
	"[color=yellow]🔹 Навык E (1 ОН) [Групповая / Детонация]:[/color] Разблокируется при 20 Векторах на весь бой. 115% СА всем врагам Бинарным уроном. Детонирует все эффекты периодического урона (DoT) на всех противниках с силой 30%. За каждый сдетонированный ДоТ восстанавливает +1 Вектор (при E4: дополнительно +20 Векторов единоразово).\n\n" + \
	"[color=gold]✨ Сверхспособность (130 ЭН) [Групповая]:[/color] 145% СА всем врагам уроном ветра. Во «Вирусе» урон Бинарный и на 35% выше. В «Танце» накладывает уязвимость ко всем типам урона на (Векторы * 0.75)% (до 50%) [при E1: 65%] на 2 хода. След 2: даёт Сёдзи +20% скорости на 3 хода.\n\n" + \
	"[color=cyan]💡 Талант «Разрядка Консоли»:[/color] При достижении 90 Векторов сбрасывает счетчик Векторов до 0 и даёт ВСЕМ союзникам +50% Силы атаки на 2 хода.\n\n" + \
	"⚡ [b]Следы[/b]:\n" + \
	"  • След 1: Базовая атака восстанавливает 3 Вектора.\n" + \
	"  • След 2: Сверхспособность даёт Сёдзи +20% скорости на 3 хода.\n" + \
	"  • След 3: В стойке «Танец» передовой боец (слот 1) получает до +25% пробития всех сопротивлений от скорости Сёдзи.\n\n" + \
	"[color=purple]Эйдолоны:[/color] Е1: В Танце ульта накладывает 65% уязвимости, урон ульты +0.75% за Вектор. Е2: Во Вирусе Бинарный урон союзников +50%, КУ Сёдзи +1% за Вектор. Е4: Навык Е даёт +20 Векторов. Е6: Весь урон всех союзников становится Бинарным, а Бинарный урон получает стандартные баффы урона!\n\n" + \
	"🎯 [b]Техника [Атакующая][/b]: 90% СА Бинарным уроном всем врагам на старте и накладывает +25% уязвимости ко всем типам урона на 2 хода."

static func _katarina_skills(eidolon: int) -> String:
	return "⚔ [b]Катарина[/b] — Элемент: Физический, Путь: Небытие, Фракция: Эмпирейцы\n\n" + \
	"⚔ [b]Базовая атака[/b]: 90% СА выбранному противнику. (+1 ОН, +20 ЭН, стойкость 50%).\n" + \
	"🔷 [b]Навык Q (1 ОН)[/b]: 280% СА, игнорирует 30% защиты. Накладывает физ. уязвимость (-20% физ. сопр. на 2 хода; E1: -20% ко всем сопр. и -30% СКР). Атакуя его, союзники получают +15% СА на 2 хода.\n" + \
	"🔹 [b]Навык E (2 ОН)[/b]: «Лишь воспоминание» на 2 хода — полный иммунитет к урону! При выходе восстанавливает 50 ЭН.\n" + \
	"✨ [b]Сверхспособность (120 ЭН)[/b]: «Журчание крови» — серия из 3 ударов:\n" + \
	"  • 2× «Секущий удар»: 100% СА цели, 50% соседям (стойкость 0.3).\n" + \
	"  • 1× «Рвущий удар»: 40% от урона «Секущих» цели, 80% СА соседям (стойкость 0.8). +5 ЭН (E4: +1 ОН).\n" + \
	"  (E2: Ультимейт бьет всех врагов мультипликатором основной цели; если враг один, +90% урона).\n" + \
	"  (Если на цели «Сломленный дух», урон не наносится, а записывается; союзник, снявший статус, высвобождает 50% урона).\n" + \
	"🩸 [b]Талант[/b]: При падении ХП врага < 60%/5% накладывает «Сломленный дух» (активен на 60-45% ХП и < 5% ХП). Снимается при < 45%.\n" + \
	"⚡ [b]Следы[/b]:\n" + \
	"  • След 1: Союзники Небытия получают +10/30/50/60% КУ (E6: +100% всем союзникам; урон по Сломленному духу критический!). Атаки получают +4% КШ за дебафф (макс 32%).\n" + \
	"  • След 2: В «Сломленном духе» цель получает +30% Бинарного урона (E6: +40% всем врагам вечно).\n" + \
	"  • След 3: 3 действия без урона дают статус «Докажи» (+40% Скорости, сброс при уроне).\n" + \
	"🎯 [b]Техника[/b]: +20% СА на 2 хода и бесплатная активация Навыка E на старте боя." + \
	"\n\n"

static func _dotseva_crimson_tears_skills(eidolon: int) -> String:
	return "🩸 [b]Доцева • Багровые слёзы[/b] — Элемент: Ветряной, Путь: Сохранение, Фракция: Эмпирейцы\n\n" + \
	"⚔ [b]Базовая атака[/b]: 65% СА по одной цели. (+1 ОН, +20 ЭН).\n" + \
	"🔷 [b]Навык Q (1 ОН)[/b]: 90% СА всем врагам на поле. (+30 ЭН).\n" + \
	"🔷 [b]Улучшенный Q (0 ОН)[/b] (во время действия Зоны): 100% СА цели, 50% соседям. Лечит Доцеву (25% СА + 200) и союзников (7% СА + 80). Цель получает +15% урона на 2 хода. След 3: >6 дебаффов дает +1 ОН. (E6: доп. чистый урон = 50% СА отряда).\n" + \
	"🔹 [b]Навык E (2 ОН)[/b]: Зона на 3 хода. Крит. шанс выбранного союзника +20% пока активна Зона. 100% урона по выбранному союзнику и 70% по другим перенаправляются на Доцеву (+5 ЭН). (E1: +40% агро цели, экстренный хил 15% СА при ХП < 25%. E4: +30% макс. ХП союзников во время Зоны).\n" + \
	"✨ [b]Сверхспособность (100 ЭН)[/b]: 100% СА всем врагам, наносимый ими урон снижается на 30% на 2 хода. (E2: враги получают +40% урона на 2 хода).\n" + \
	"👁 [b]Талант[/b]: Дебафф от союзника дает стак «Закрой глаза» (макс 15). Каждый стак дает +3% СА всем союзникам.\n" + \
	"⚡ [b]Следы[/b]:\n" + \
	"  • След 1: Во время активации Зоны, макс. ХП Доцевой повышается на 0.6% за каждую единицу скорости союзников свыше 100 (максимум: +200% макс. ХП). Эффект не складывается и перепроверяется при повторной активации.\n" + \
	"  • След 2: Входящий урон Доцевой постоянно снижен на 30%.\n" + \
	"  • След 3: Улучшенный Q восстанавливает 1 ОН, если у цели > 6 дебаффов.\n" + \
	"  (E6: Ход союзников продвигает действие Доцевой на 15%).\n" + \
	"🎯 [b]Техника[/b]: Разворачивает защитную Зону на старте боя и восстанавливает +1 Очко навыков."

static func _lenskaya_antimatter_skills(eidolon: int) -> String:
	return "🌌 [b]Ленская • Явление антиматерии[/b] — Элемент: Квантовый, Путь: Разрушение, Фракция: Антиматерия\n\n" + \
	"⚔ [b]Базовая атака («Без формы»)[/b]: 100% СА по одной цели. (+1 ОН, +20 ЭН). (E6: конвертируется в Квантовый Бинарный урон).\n" + \
	"💥 [b]Усиленная базовая атака [Одиночная атака][/b] (в формах «Хранитель» и «Воин»): Наносит выбранному противнику квантовый урон, равный 120% СА. (+1 ОН, +20 ЭН). (E6: считается Бинарным уроном).\n" + \
	"🔷 [b]Навык Q «Без формы» (1 ОН)[/b]: 110% СА главной цели, 50% СА соседям (+30 ЭН). (E6: Квантовый Бинарный урон).\n" + \
	"🔷 [b]Навык Q «Хранитель Ничто» (30 Xaeroh)[/b]: 7 ударов квантовым уроном (1 по выбранной цели + 6 случайных отскоков по 50% СА). Каждый удар получает +1% урона за каждую единицу скорости свыше 100 (макс +175% урона). (+30 ЭН).\n" + \
	"🔷 [b]Навык Q «Воин небытия» (30 Xaeroh)[/b]: В обычном режиме: 180% СА цели, 70% СА соседям. Если в «В изнанке» — выходит из неё (+40% СА на 3 хода) и казнит врага с ХП < 10% (не босса). Наносит 400% СА цели и 120% СА остальным врагам (+30 ЭН).\n" + \
	"🔹 [b]Навык E «Без формы» (2 ОН)[/b]: 300% СА по одной цели (+30 ЭН).\n" + \
	"🔹 [b]Навык E «Хранитель Ничто» (60 Xaeroh)[/b]: Повышает свою скорость на 30% от скорости всех союзников на 2 хода. Повышает СА всей команды на 30% от СА Ленской на 3 хода (+30 ЭН).\n" + \
	"🔹 [b]Навык E «Воин небытия» (60 Xaeroh)[/b]: Входит в состояние «В изнанке» (полная недосягаемость для врагов до следующего действия). (+30 ЭН).\n" + \
	"♻ [b]Талант «Сброс» (0 ОН)[/b]: Доступен в формах при < 30 Xaeroh. Сбрасывает Xaeroh до 0, снимает форму, продвигает действие на 100% вперед и восстанавливает 25 энергии (След 2).\n" + \
	"✨ [b]Сверхспособность (130 ЭН)[/b] — выбор из 3 вариантов:\n" + \
	"  1. [b]Хранитель Ничто[/b]: Переход в форму, +100 Xaeroh, +1 Очко навыков. (E6: наносит 50% СА всем врагам).\n" + \
	"  2. [b]Воин небытия[/b]: Переход в форму, +100 Xaeroh, +1 Очко навыков. (E6: наносит 50% СА всем врагам).\n" + \
	"  3. [b]Уничтожение сверхновой[/b]: Даёт +100 Xaeroh, затем обрушивает колоссальный луч на врага: урон равен 2.8% СА за каждую единицу Xaeroh. При 100+ Xaeroh пробивает уязвимость вне зависимости от типа. (E4: 60% СА квантового Бинарного урона всем остальным врагам. E6: сохраняет 70% Xaeroh и даёт доп. ход ульты для выбора формы).\n" + \
	"⚡ [b]Следы[/b]:\n" + \
	"  • След 1: Расход Xaeroh даёт +5 энергии; вход в форму восстанавливает 1 ОН.\n" + \
	"  • След 2: Выход из форм через Талант «Сброс» восстанавливает 25 энергии.\n" + \
	"  • След 3: Если в отряде есть участники Консоли, атаки навыком Q наносят доп. чистый урон от накопленных Векторов (20% СА за каждые 20 Векторов).\n" + \
	"🎯 [b]Техника[/b]: В начале боя союзники получают +30 ед. Xaeroh, а Ленская входит в форму «Хранитель Ничто».\n" + \
	"🌌 [b]Фракция Антиматерии[/b]: Общий счетчик Xaeroh (+20 на старте). Каждые 20 Xaeroh снижают защиту врагов на 5%. Траты Xaeroh повышают КУ союзников (+6% за 10 ед. на 1 ход, не складывается). При 3 союзниках призывается Чёрная дыра (казнь врагов < 7% ХП, квантовый DoT)."

static func _count_enemy_debuffs(unit: CombatUnit) -> int:
	if unit == null:
		return 0
	var count: int = 0
	if unit.has_meta("def_reductions"):
		var reds: Dictionary = unit.get_meta("def_reductions")
		count += reds.size()
	if unit.statuses.break_status != "": count += 1
	if unit.statuses.suppression_stacks > 0: count += 1
	if unit.statuses.imaginary_spd_debuff_turns > 0: count += 1
	if unit.statuses.atk_buff_percent < 0.0: count += 1
	if unit.statuses.damage_taken_bonus > 0.0: count += 1
	count += unit.statuses.debuffs.size()
	if int(unit.get_meta("doceva_tears_q_vuln_turns", 0)) > 0: count += 1
	if int(unit.get_meta("doceva_tears_outgoing_dmg_red_turns", 0)) > 0: count += 1
	if int(unit.get_meta("doceva_tears_e2_vuln_turns", 0)) > 0: count += 1
	if int(unit.get_meta("katarina_vuln_turns", 0)) > 0: count += 1
	if int(unit.get_meta("katarina_e1_spd_debuff_turns", 0)) > 0: count += 1
	if int(unit.get_meta("sicir_zone_atk_debuff_count", 0)) > 0: count += int(unit.get_meta("sicir_zone_atk_debuff_count", 0))
	if bool(unit.get_meta("sicir_kneecapping", false)): count += 1
	if int(unit.get_meta("sicir_spd_debuff_turns", 0)) > 0: count += 1
	if bool(unit.get_meta("sicir_lead_storm_res_debuff", false)): count += 1
	if bool(unit.get_meta("sicir_talent_def_active", false)): count += 1
	if int(unit.get_meta("mikhail_vision_of_end_turns", 0)) > 0: count += 1
	if bool(unit.get_meta("mikhail_life_drain", false)): count += 1
	if bool(unit.get_meta("mikhail_daze", false)): count += 1
	if int(unit.get_meta("mikhail_def_down_turns", 0)) > 0: count += 1
	if int(unit.get_meta("katarina_q_ally_mark_turns", 0)) > 0: count += 1
	if bool(unit.get_meta("katarina_broken_spirit", false)): count += 1
	if unit.has_meta("katarina_e6_binary_vuln"): count += 1
	if int(unit.get_meta("shoji_swan_dance_vuln_turns", 0)) > 0: count += 1
	if int(unit.get_meta("shoji_swan_tech_vuln_turns", 0)) > 0: count += 1
	if int(unit.get_meta("shoji_fire_res_reduced_turns", 0)) > 0: count += 1
	if int(unit.get_meta("phys_res_reduced_turns", 0)) > 0: count += 1
	if int(unit.get_meta("quantum_res_reduced_turns", 0)) > 0: count += 1
	if int(unit.get_meta("naama_kiss_turns", 0)) > 0: count += 1
	if int(unit.get_meta("naama_dot_vuln_turns", 0)) > 0: count += 1
	if int(unit.get_meta("naama_intox_stacks", 0)) > 0: count += 1
	if int(unit.get_meta("valramors_talent_turns", 0)) > 0: count += 1
	if int(unit.get_meta("sql_injection_vuln_turns", 0)) > 0: count += 1
	if int(unit.get_meta("valramors_ult_vuln_turns", 0)) > 0: count += 1
	if int(unit.get_meta("joan_dont_miss_turns", 0)) > 0: count += 1
	if int(unit.get_meta("velzebul_seal_turns", 0)) > 0: count += 1
	if int(unit.get_meta("velzebul_ice_quantum_res_turns", 0)) > 0: count += 1
	if int(unit.get_meta("lenskaya_am_decomp_turns", 0)) > 0: count += 1
	if int(unit.get_meta("ego_reality_vuln_turns", 0)) > 0: count += 1
	if int(unit.get_meta("sara_vuln_stacks", 0)) > 0: count += int(unit.get_meta("sara_vuln_stacks", 0))
	if int(unit.get_meta("sara_eff_res_debuff_turns", 0)) > 0: count += 1
	if bool(unit.get_meta("sara_heart_in_mouth", false)): count += 1
	if int(unit.get_meta("sara_cast_aside_past_turns", 0)) > 0: count += 1
	return count

static func _musienko_light_devourer_skills(eidolon: int) -> String:
	var txt := "⚔ Базовая атака (15 ст.): 160% СА ветряного урона выбранному врагу (+1 ОН).\n"
	txt += "💥 Усил. базовая атака [в Зоне] (30 / 10 ст.): 150% СА цели и 80% СА 2 соседям, +10 Зеро (+1 ОН).\n"
	txt += "🔷 Навык Q (30 Зеро, 20 ст.): 200% СА ветряного урона всем врагам.\n"
	txt += "🔹 Навык E (45 Зеро, 30 / 10 ст.): 280% СА цели и 150% СА 2 соседям + прямой ветряной урон пробития (60% цели, 30% соседям); +50% урона по пробитым целям. Снимает 70% стойкости даже без ветряной уязвимости.\n"
	txt += "✨ Сверхспособность (180 ЭН): +50 Зеро и Зона «Молчание Бытия» на 3 хода (Эфф. пробития: команда +10%, Мусиенко +20%; ЭП +60%; игнор уязвимостей; фин. урон пробития +10%, Суперпробития +10%).\n"
	txt += "💡 Талант: +3% урона пробития на 2 х. за каждые 15 потраченных Зеро (до 10 ур.). Весь Крит. урон конвертируется в ЭП (1/3 КУ → ЭП).\n"
	txt += "🌟 Следы: 1) В Зоне Базовая атака усилена. 2) Пробитие Псевдостойкости +50% урона. 3) +20% СА и +10% урона по стойкости за каждого другого Пожирателя света."
	if eidolon >= 1:
		txt += "\n✦ Э1: В Зоне СКР +30%, получаемый урон -20%."
	if eidolon >= 2:
		txt += "\n✦ Э2: Талант больше не обнуляет Крит. урон, но продолжает давать ЭП (1/3 от КУ). КШ +20%% от текущего ЭП. Пробитие и Суперпробитие могут критовать (+%d%% КУ)." % (100 if eidolon >= 6 else 40)
	if eidolon >= 4:
		txt += "\n✦ Э4: В Зоне защита противников снижена на 30%."
	if eidolon >= 6:
		txt += "\n✦ Э6: Крит. урон пробития 100%. Пробитие врага даёт +10 Зеро. Восстановление стойкости врагом наносит ему 150% урона пробития."
	return txt

static func _naama_light_devourer_skills(eidolon: int) -> String:
	var txt := "❄ Базовая атака (15 ст.): 100% СА ледяного урона выбранному врагу (+1 ОН).\n"
	txt += "🔷 Навык Q (1 ОН, Поддержка): +20 Зеро. Всем союзникам +20% от ЭП Наамы и +20% Эфф. пробития (1 х.), продвижение Пожирателей света на 10%.\n"
	txt += "💋 Навык E (2 ОН, Ослабление): +10 Зеро. Накладывает на всех врагов «Неутолимое либидо» (%s): получаемый урон пробития и Суперпробития +20%%, сопротивление всем типам -10%%.\n" % ("бессрочно" if eidolon >= 2 else "3 х.")
	txt += "🔥 Сверхспособность (140 ЭН, Поддержка): +40 Зеро, +%d ОН. Если цель — Пожиратель света: продвижение 100%% и «Лорд Опустошения» (2 х.: +20%% от ЭП Наамы и +%d%% доп. Суперпробития по пробитым). Иначе: +30%% урона цели (2 х.).\n" % [2 if eidolon >= 1 else 1, 100 if eidolon >= 6 else 35]
	txt += "💡 Талант: При трате Зеро или пробитии стойкости/псевдостойкости союзником: +5 ЭН ему и Нааме, +3 Зеро команде. При 3+ Пожирателях света навыки и ульт Наамы доп. дают +5 Зеро и +5 ЭН союзнику с макс. энергией.\n"
	txt += "🌟 Следы: 1) Атака по «Неутолимому либидо» даёт +5 Зеро (макс. 5 за атаку); пробитие цели с этим статусом даёт +20 Зеро (1 раз за Навык E / на Э2 — за ход Наамы). 2) В начале боя +25 ЭН за каждого другого Пожирателя света. 3) При пробитии врага союзником Наама наносит 40% своего ледяного урона пробития; Пожирателю света +30% урона (2 х.)."
	if eidolon >= 1:
		txt += "\n✦ Э1: Ульт даёт +1 доп. ОН, выбранной цели +50% урона и +30% урона пробития на 3 хода."
	if eidolon >= 2:
		txt += "\n✦ Э2: «Неутолимое либидо» бессрочно; След 1 обновляется каждый ход Наамы; Навык Q даёт +30% энергии."
	if eidolon >= 4:
		txt += "\n✦ Э4: Навык E автоматически срабатывает в начале боя."
	if eidolon >= 6:
		txt += "\n✦ Э6: В начале боя 100% энергии и 100% продвижения себе и всем Пожирателям света; Суперпробитие «Лорда Опустошения» усилено до 100%."
	return txt

static func _danil_light_devourer_skills(eidolon: int) -> String:
	var txt := "⚔ Базовая атака (10 ст.): 110% СА квантового урона выбранному врагу (+1 ОН).\n"
	txt += "🌌 Навык Q (30 Зеро, 0 ОН, 25 ст.): 200% СА квантового урона выбранному врагу и срез его защиты на 20% на 1 ход.\n"
	txt += "🛡️ Навык E (2 ОН, Усиление): Назначает союзника «Маршалом уничтожения» на 3 хода (списывается в конце хода Маршала). При пробитии стойкости/Псевдостойкости Маршалом Данил также наносит свой квантовый урон пробития.\n"
	txt += "💥 Сверхспособность (145 ЭН, 20 ст.): 220% СА квантового урона всем врагам, повышает получаемый врагами урон пробития на +20% и эффективность пробития союзников на +10% на 2 хода.\n"
	txt += "💡 Талант: При трате Зеро союзником Данил восстанавливает 15% от потраченных Зеро в энергию. При восстановлении Зеро ЭП Данила повышается на +35% на 1 ход (не стакается).\n"
	txt += "🌟 Следы: 1) Пробитие стойкости/Псевдостойкости Маршалом продлевает статус на +1 ход (макс. 5). 2) Пробитие другим союзником заставляет Маршала нанести 25% своего урона пробития. 3) ЭП Маршала +15% от ЭП Данила."
	if eidolon >= 1:
		txt += "\n✦ Э1: Защита Маршала уничтожения повышается на 15%."
	if eidolon >= 2:
		txt += "\n✦ Э2: СА Данила повышается на 20% от СА Маршала уничтожения."
	if eidolon >= 4:
		txt += "\n✦ Э4: При пробитии уязвимости Маршал восстанавливает 5% от макс. ХП Данила."
	if eidolon >= 6:
		txt += "\n✦ Э6: 1 раз за бой отменяет смерть союзника «Пожирателя света» (восстанавливает 20% макс. ХП); если за 2 хода никто не пробьёт стойкость, союзник погибает."
	return txt

static func _jeff_light_devourer_skills(eidolon: int) -> String:
	var txt := "🛡 [b]Джефф • Пожиратель света[/b] (4★) — Элемент: Физический, Путь: Сохранение, Фракции: Антиматерия, Пожиратели света\n\n"
	txt += "⚔ [b]Базовая атака[/b]: 90% СА физического урона выбранному врагу.\n"
	txt += "💥 [b]Усил. Базовая атака (Взрывная, стойкость 15 / 5)[/b]: Активна, пока на поле есть «Слушатель». 160% СА по центру и 50% СА соседям; урон Пробития и Суперпробития этой атаки +15%.\n"
	txt += "🎧 [b]Навык Q (1 ОН, Защита)[/b]: Назначает союзника «Слушателем» и накладывает щит (20% СА + 250 на 3 х., суммируется до 200%).\n"
	txt += "✨ [b]Навык E (2 ОН, Поддержка)[/b]: Снимает по 1 ослаблению со всех союзников и продвигает их действия на 40%.\n"
	txt += "🛡 [b]Сверхспособность (120 ЭН)[/b]: 200% СА физ. урона всем врагам и щит всем союзникам (20% СА + 100 на 3 х., суммируется до 200%).\n"
	txt += "💡 [b]Талант (стойкость 10)[/b]: Получает 25% от урона по стойкости врагов (75% от Слушателя), макс. 350. Каждые 10 зарядов +1% прочности щитов. Первое достижение 350: сброс до 0, навсегда +18% Пробития/Суперпробития отряду и +35% прочности щитов. Последующие: бонус-атака 100% СА физ. урона всем врагам.\n"
	txt += "📜 [b]Следы[/b]:\n"
	txt += "  • След 1: Получает 20% от ЭП Слушателя.\n"
	txt += "  • След 2: В начале боя продвижение +40%. Пробитие Слушателем даёт Джеффу +15 ЭН и Слушателю +15% Суперпробития на 1 ход.\n"
	txt += "  • След 3: Пробитие Слушателем Элиты/Босса накладывает на команду щит (8% СА + 100).\n"
	txt += "🛡 [b]Техника (Поддержка)[/b]: Накладывает на всех союзников щит из Сверхспособности с 50% эффективностью на 2 хода.\n"
	if eidolon >= 1:
		txt += "\n⭐ [b]Активные Эйдолоны (E%d)[/b]:\n" % eidolon
		if eidolon >= 1: txt += "  • E1: Щиты на Слушателя усилены на +15%.\n"
		if eidolon >= 2: txt += "  • E2: Враги восстанавливают 90% стойкости вместо 100%.\n"
		if eidolon >= 4: txt += "  • E4: Ульт повышает ЭП Джеффа на +40% на 2 хода.\n"
		if eidolon >= 6: txt += "  • E6: При пробитии врага Слушателем Джефф доп. наносит ему свой физ. урон пробития. Использование Навыка Q также накладывает на остальных союзников щит в размере 40% от щита цели.\n"
	return txt

static func _satomi_skills(eidolon: int) -> String:
	var txt := "⚡ [b]Сатоми[/b] (5★+) — Элемент: Электрический, Путь: Эрудиция, Фракции: Антиматерия, Пожиратели света\n\n"
	txt += "⚔ [b]Базовая атака[/b]: 100% СА электрического урона одной цели. Получает 1 ур. «Жажды разрушения» на 1 ход (макс. 3; каждый ур. +25% СКР).\n"
	txt += "🔥 [b]Усил. Базовая атака «Пылающая гордыня»[/b] (0 ОН, 30 стойкости): 1-й и 2-й удары — 120% СА цели и 90% СА соседям; 3-й удар — 160% СА всем врагам. Без электр. уязвимости наносит 80% стойкости. Пробитие накладывает электр. пробитие.\n"
	txt += "🔷 [b]Навык Q (1 ОН, 15 стойкости)[/b]: 200% СА электрического урона всем врагам.\n"
	txt += "🔹 [b]Навык E (0 ОН, 30 стойкости)[/b]: 350% СА всем врагам, повышает получаемый ими урон пробития и Суперпробития на +40% на 3 хода, продлевает длительность всех баффов Сатоми на +1 ход. Продвигает следующее действие Сатоми на 100% и отключается.\n"
	txt += "🌌 [b]Сверхспособность (160 ЭН)[/b]: Входит в «Выброс антиматерии», немедленно получает доп. ход, 3 «Тлеющих воспоминания», +75% эффективности пробития и +70% ЭП. Усиливает базовую атаку, блокирует Навыки и Ульт. Каждая Усил. Базовая тратит 1 заряд; при 0 состояние снимается.\n"
	txt += "💡 [b]Талант[/b]: При пробитии врага получает +1 заряд (макс. %d). 3-й удар «Пылающей гордыни» тратит все заряды и доп. наносит всем врагам (100%% + 40%%×заряды) электр. урона пробития и (2 + 1.5×заряды) универсального урона стойкости.\n" % (20 if eidolon >= 6 else 10)
	txt += "📜 [b]Следы[/b]:\n"
	txt += "  • След 1: Ульт вновь активирует Навык E (доступен после выхода из «Выброса антиматерии»).\n"
	txt += "  • След 2: Пробитый враг получает +2% урона пробития (+1% за каждые 100 СА Сатоми сверх 4400, макс. +8%, итого до +10%) на 2 хода.\n"
	txt += "  • След 3: Пробитие Элиты/Босса даёт доп. +1 заряд и +10 энергии.\n"
	txt += "⚡ [b]Техника (Атакующая)[/b]: В начале боя наносит каждой цели 30 универсальной стойкости и 200% электр. урона пробития (+180% соседям), +10 энергии.\n"
	if eidolon >= 1:
		txt += "\n⭐ [b]Активные Эйдолоны (E%d)[/b]:\n" % eidolon
		if eidolon >= 1: txt += "  • E1: В «Выбросе антиматерии» игнорирует 15% защиты. Выход восстанавливает 20 энергии.\n"
		if eidolon >= 2: txt += "  • E2: Первые 2 удара «Пылающей гордыни» по основной цели: +50% урона стойкости, +30% электр. урона.\n"
		if eidolon >= 4: txt += "  • E4: В «Выбросе антиматерии» СКР всех союзников +12%, урон пробития +20%.\n"
		if eidolon >= 6: txt += "  • E6: +5 зарядов на старте, макс. зарядов +10 (до 20), после 3-го удара «Пылающей гордыни» +10 зарядов.\n"
	return txt

static func _sara_harbinger_skills(eidolon: int) -> String:
	var e1 := " (E1: при 30 Погружения союзники получают +20% КШ и отряд +60% КУ)" if eidolon >= 1 else ""
	var e2 := " (E2: След 3 даёт +20% ВЭ всегда; старт боя с 30 Погружения и 75% энергии)" if eidolon >= 2 else ""
	var e4 := " (E4: враги с «Душа в пятки» наносят на 40% меньше урона [боссы на 20%])" if eidolon >= 4 else ""
	var e6 := " (E6: «Отбросить прошлое» +60% урона, +40% урон базовых атак, любой получаемый урон критический)" if eidolon >= 6 else ""
	return "⚡ [color=#f59e0b]САРА • ПРЕДВЕСТНИЦА ВОЙНЫ[/color] • Мнимый / Небытие (5★+, Предвестники войны)\n\n" + \
	"⚔ [b]Базовая атака [Одиночная атака]:[/b] 90% СА мнимого урона. Повышает получаемый урон цели на +2% на 2 хода (до 15 стаков). (+1 ОН, +20 ЭН). При наличии «Отбросить прошлое» взрывает DoT (100% эфф.), вызывает Бонус-атаку (110% СА) и повторно взрывает DoT (50% эфф.).\n\n" + \
	"💥 [b]Усиленная базовая атака [Взрывная атака]:[/b] Каждая 3-я базовая атака (или следующая атака после Навыка E) становится усиленной. Наносит 235% СА мнимого урона цели и двум соседям. Сопротивление эффектам задетых врагов снижается на 30% на 2 хода. Восстанавливает +1 ОН (След 2) и даёт Сицир 1 «Коллектор» (След 1). Последовательно проводит бонус-атаки по задетым целям с «Отбросить прошлое».\n\n" + \
	"🔷 [b]Навык Q (1 ОН) [Групповая атака]:[/b] 110% СА мнимого урона всем противникам, продвигает их действие на 100%. Базовый шанс 100% наложить «Душа в пятки» на следующий ход (враг пропускает ход без уменьшения длительности эффектов). Боссы могут сопротивляться эффекту контроля%s.\n\n" % e4 + \
	"🔹 [b]Навык E (2 ОН) [Отскок]:[/b] Запрыгивает на крюк и делает 6 выстрелов (считаются Базовыми атаками с 85% эффективностью от изначальной = 76.5% СА за выстрел), распределяющихся случайно. Каждый выстрел накладывает уязвимость Базовой атаки (6 ослаблений). Сразу заряжает След 1 (открывая Усиленную базовую атаку на следующий ход) и даёт Сицир +6 «Долга» напрямую (в обход лимита за действие) (+30 ЭН).\n\n" + \
	"✨ [b]Сверхспособность (240 энергии) [Групповая атака]:[/b] 250% СА мнимого урона всем противникам, накладывает статус-ослабление «Отбросить прошлое» на 2 хода (DoT 80% СА в ход врага). Атаки Сары взрывают DoT цели и проводят бонус-атаки (110% СА, базовый тип)%s.\n\n" % e6 + \
	"💡 [b]Талант [Усиление]:[/b] За каждую Базовую/Усиленную атаку урон этих атак повышается на +5% (до 10 раз, +50%). Когда другой союзник накладывает Ослабление, Сара получает 1 уровень «Погружения» (макс. 30). Каждый заряд даёт +1.5% урона. При 30 уровнях Сара получает +20% Крит. шанса до конца боя%s%s.\n\n" % [e1, e2] + \
	"⚡ [b]Следы:[/b]\n" + \
	"  • След 1: Каждая 3-я Базовая атака (и атака сразу после Навыка E) становится усиленной. Использование Усиленной базовой атаки даёт Сицир 1 «Коллектор».\n" + \
	"  • След 2: Использование Усиленной Базовой атаки восстанавливает 1 Очко Навыков.\n" + \
	"  • След 3: За каждые 5 ослаблений на противниках восстановление энергии Сары повышается на +2% (макс. +20% ВЭ).\n\n" + \
	"🎯 [b]Техника (Поддержка):[/b] Повышает силу атаки всех Предвестников войны на 35% на 2 хода и восстанавливает 1 Очко Навыков на старте боя."

static func _velzebul_skills(eidolon: int) -> String:
	return "🩸 [b]Вельзевул[/b] — Элемент: Ледяной, Путь: Гармония, Фракция: Антиматерия (Базовая СКР: 113)\n\n" + \
	"⚔ [b]Базовая атака [Одиночная атака][/b]: 100% СА ледяного урона по одной цели. (+1 ОН, +20 ЭН).\n" + \
	"💥 [b]Усиленная базовая атака [Одиночная атака][/b] (в стойке «Подношение»): 190% СА ледяного урона по цели. Восстанавливает 5 Зеро, не генерирует и не тратит ОН (0 ОН). Даёт 1 Грешное сердце (макс 4). (+20 ЭН). (E1: +5 ЭН и +5 Зеро).\n" + \
	"🔷 [b]Навык Q [Групповая атака] (1 ОН)[/b]: 110% СА ледяного урона всем врагам. Генерирует 15 Зеро (+30 ЭН). (E4: Скорость +30% на 2 хода).\n" + \
	"🔹 [b]Навык E (Подношение Вельзевул) (2 ОН)[/b]: Переходит в стойку «Подношение». Базовая атака становится Усиленной до сбора 4 сердец. (+30 ЭН).\n" + \
	"🔹 [b]Усиленный Навык E (1 ОН, Взрыв)[/b] (разблокируется навсегда при сборе 4 сердец): 110% СА главной цели, 30% СА соседям. Накладывает статус «Печать Вельзевула» на 3 хода (+30 ЭН).\n" + \
	"🩸 [b]Печать Вельзевула[/b]: При нанесении урона цели Навыком Q союзник с макс. энергией > 240 (Ленская) восстанавливает 15 энергии и 5 Зеро (1 раз за действие).\n" + \
	"✨ [b]Сверхспособность (140 ЭН)[/b] (требует 4 Грешных сердца): 150% СА ледяного урона всем врагам. Союзники пути Антиматерии получают +40% к урону на 2 хода. Сопротивление всех противников льду и кванту снижается на 20% на 2 хода. (E2: продвигает действие союзников Антиматерии на 100%, остальных — на 40%).\n" + \
	"💎 [b]Талант[/b]: За каждые 30 накопленных очков Зеро всеми союзниками повышает Крит. шанс всех союзников на 5% (макс до +30%) и их Крит. урон на 10% (макс до +60%). (E6: В начале своего хода +10 Зеро; за каждую 1 ед. Зеро свыше 30 урон союзников +1%).\n" + \
	"⚡ [b]Следы[/b]:\n" + \
	"  • След 1: Атаки Вельзевул по цели со статусом «Печать Вельзевула» восстанавливают 1 ОН.\n" + \
	"  • След 2: Когда любой другой союзник Антиматерии применяет Сверхспособность, его атака временно считается совершенной при наличии 80 Зеро.\n" + \
	"  • След 3: За каждое Грешное сердце союзники Антиматерии получают +10% к Силе Атаки (макс +40%), а Вельзевул получает +10% к Скорости (макс +40%). При сборе 4 Грешных сердец макс. ХП Вельзевул повышается на 40% до конца боя.\n" + \
	"🎯 [b]Техника (Поддержка)[/b]: В начале боя продвигает действие первого союзника в отряде (или второго, если Вельзевул на первой позиции) на 100% и восстанавливает ему 30% энергии."

static func _marina_sky_guardian_skills(eidolon: int) -> String:
	var e1 := " (Э1: множитель 36% и +1 удар)" if eidolon >= 1 else ""
	var e2 := " (Э2: 20% урона атаки наносится Чистым уроном)" if eidolon >= 2 else ""
	var e4 := " (Э4: атаки под связью игнорируют 18% защиты)" if eidolon >= 4 else ""
	var e6 := " (Э6: продвигает всех духов памяти на 100% и +50% урона на 1 ход)" if eidolon >= 6 else ""
	return "🕊 [b]Марина • Хранитель небес[/b] — Элемент: Ветряной, Путь: Память, Фракции: Хранители небес, Свечение (Базовая СКР: 105)\n\n" + \
	"⚔ [b]Базовая атака [Одиночная атака][/b]: Наносит 100% СА ветряного урона выбранному противнику и восстанавливает Эго 5% его заряда. (+1 ОН, +20 ЭН).\n\n" + \
	"🔷 [b]Навык Q [Поддержка] (1 ОН)[/b]: Образует связь с выбранным союзником и его духом памяти на 3 хода. Длительность связи уменьшается на 1 в конце каждого хода Марины. Каждый раз, когда связанные цели совершают атаку, их шанс крит. попадания повышается на +1.5% (макс. +25%). След 1: +20% КУ." + e4 + " (+30 ЭН).\n\n" + \
	"🔹 [b]Навык E (2 ОН)[/b]: Призывает духа памяти «Эго». Если дух памяти уже призван, то с него снимаются все эффекты контроля и умение восстанавливает 60% от его макс. ХП. (+30 ЭН).\n\n" + \
	"✨ [b]Сверхспособность (140 ЭН)[/b]: Восстанавливает 40% заряда Эго и создает зону «Элизиум» на 2 хода. Пока активен Элизиум, получаемый противниками урон повышается на 30%. Когда союзник атакует противника, цель с самым высоким ХП среди пораженных этой атакой получает доп. ветряной урон (не считается атакой), равный 30% СА Марины, 1 доп. раз за каждого пораженного противника. Длительность зоны уменьшается на 1 в начале каждого хода Марины." + e1 + e2 + e6 + "\n\n" + \
	"💡 [b]Талант[/b]: Изначально скорость духа памяти Эго равна 130, а макс. ХП – 68% от макс. ХП Марины + 300. За каждые 10 ед. энергии, полученной союзниками, Эго восстанавливает 1% заряда. Действие любого другого союзного духа памяти, кроме Эго, восстанавливает Марине 8 ед. энергии (до 1 раза за ход Марины, сброс в начале хода Марины).\n\n" + \
	"🌙 [b]Фракция «Хранители небес»[/b]: 1 участник: +5% чистого урона за каждого участника. Призывает Деву луны (СКР 60). В свой ход продвигает действия всех союзников на 40% и наносит чистый урон (7% общей СА + 2% макс. ХП союзников за каждый накопленный удар). 2 участника: духи памяти получают +8% чистого урона за участника, Дева луны восстанавливает всем союзникам 15% макс. энергии. 4 участника: действия Хранителей продвигают Деву луны на 5% и дают +2 удара.\n\n" + \
	"🌟 [b]Фракция «Свечение»[/b]: Звёздный проводник Марина: наносимый духами памяти урон +20%, их КУ +30% ([2] активен, [3] в 1.5 раза: +30% урона, +45% КУ).\n\n" + \
	"⚡ [b]Следы[/b]:\n" + \
	"  • След 1: Крит. урон персонажей и их духов памяти в связи Навыка Q увеличивается на 20%.\n" + \
	"  • След 2: В начале боя действие Марины продвигается на 30%. Во время первого призыва Эго получает 40% заряда.\n" + \
	"  • След 3: При использовании умения «Дежавю?» Эго немедленно получает 5% заряда.\n\n" + \
	"🎯 [b]Техника (Поддержка)[/b]: В начале боя призывает Эго без траты очков навыков."

static func _memosprite_skills(sprite: Memosprite) -> String:
	if sprite.id == "ego":
		return "❄ [b]Дух Памяти «Эго»[/b] (Владелец: Марина • Хранитель небес)\n\n" + \
		"⚔ [b]Навык[/b]:\n" + \
		"  • [b]Дежавю?[/b]: Совершает 4 удара, каждый из которых наносит случайному противнику ветряной урон, равный 30% от силы атаки Эго. В конце наносит всем противникам ветряной урон, равный 90% от силы атаки Эго. След 3: +5% заряда.\n" + \
		"  • [b]Реальность (100% Заряда)[/b]: Наносит выбранному противнику 180% СА и двум окружающим его целям 70% СА. Получаемый этими целями урон увеличивается на 30% на 2 хода, а атаки союзников по ним дополнительно наносят 5% чистого урона.\n\n" + \
		"💡 [b]Талант[/b]:\n" + \
		"Повышает крит. урон всех духов памяти на 13% от крит. урона Эго + 30%.\n" + \
		"Во время своего действия Эго автоматически использует умение «Дежавю?». Если заряд достигает 100%, Эго выполняет действие немедленно и в следующем действии игрок выбирает противника для умения «Реальность»."
	elif sprite.id == "antimatter_paws" or (sprite.definition != null and sprite.definition.id == "antimatter_paws"):
		return _antimatter_paws_skills()
	elif sprite.id == "katarina_sky_guardian" or (sprite.definition != null and sprite.definition.id == "katarina_sky_guardian") or sprite.has_meta("is_katarina_sky_guardian"):
		return _katarina_sky_guardian_skills(sprite)
	elif sprite.id in ["rauni", "rauni_memosprite"] or (sprite.definition != null and sprite.definition.id in ["rauni", "rauni_memosprite"]) or sprite.has_meta("is_rauni"):
		return _rauni_memosprite_skills(sprite)
	elif sprite.id in ["rimes_memosprite", "rimes"] or (sprite.definition != null and sprite.definition.id in ["rimes_memosprite", "rimes"]) or sprite.display_name == "Раймс":
		return _rimes_memosprite_skills()
	elif sprite.id in ["hikari_memosprite", "hikari"] or (sprite.definition != null and sprite.definition.id in ["hikari_memosprite", "hikari"]) or sprite.display_name == "Хикари":
		return _hikari_memosprite_skills()
	
	var def := sprite.definition
	var text := "❄ [b]Дух Памяти «%s»[/b]\n\n" % sprite.display_name
	if def:
		text += "⚔ [b]Навык: %s[/b]\n" % def.skill_name
		if def.enhanced_skill_name != "":
			text += "🌟 [b]Усиленный навык: %s (при 100%% Заряда)[/b]\n" % def.enhanced_skill_name
		text += "💡 [b]Талант: %s[/b]\n" % def.talent_name
	return text

static func get_owner_memosprite_skills_text(char_id: String) -> String:
	match char_id:
		"marina_sky_guardian":
			return "❄ [b]Дух Памяти «Эго»[/b] (Владелец: Марина • Хранитель небес)\n\n" + \
			"⚔ [b]Навык[/b]:\n" + \
			"  • [b]Дежавю?[/b]: Совершает 4 удара, каждый наносит случайному врагу 30% СА Эго, в конце наносит всем врагам 90% СА Эго. След 3: +5% заряда.\n" + \
			"  • [b]Реальность (100% Заряда)[/b]: Наносит выбранному врагу 180% СА и двум соседним 70% СА. Получаемый целями урон +30% на 2 хода, атаки союзников по ним наносят +5% чистого урона.\n\n" + \
			"💡 [b]Талант[/b]:\n" + \
			"  • Повышает крит. урон всех духов памяти на 13% от крит. урона Эго + 30%. Автоматически применяет «Дежавю?»; при 100% заряда ходит немедленно."
		"rimes_ascension":
			return _antimatter_paws_skills()
		"matvey_sky_guardian":
			return _rimes_memosprite_skills() + "\n\n──────────────\n\n" + _hikari_memosprite_skills()
		"pusenkov_sky_guardian":
			return _rauni_memosprite_skills(null)
		"dyad":
			return _katarina_sky_guardian_skills(null)
		"kaori_sky_guardian":
			return "🔥 [b]Дух Памяти «Кики»[/b] (Владелец: Каори • Хранитель небес)\n\n" + \
			"⚔ [b]Навык[/b]:\n" + \
			"  • Атакует противников огненным уроном и взаимодействует со стаками «Проводника света» Каори.\n\n" + \
			"💡 [b]Талант[/b]:\n" + \
			"  • Усиливается от скорости Каори и духов памяти; на E6 при СКР > 160/240/320 урон +10%/30%/60%, урон пробития +5%/15%/30%, пробитие огненного сопротивления +20%."
	return ""

static func _antimatter_paws_skills() -> String:
	return "🐾 [b]Дух Памяти «Лапы антиматерии»[/b] (Владелец: Раймс • Восхождение)\n\n" + \
	"Базовая скорость: 165. Макс. ХП = 120% макс. ХП Раймса (+15% за каждый заряд выше 1). Перенаправляет смертельный урон с союзников на себя с множителем 300%. Недоступен для прямой атаки врагов.\n\n" + \
	"⚔ [b]Навык: Con brio (< 4 зарядов)[/b]:\n" + \
	"  • 30% макс. ХП Лап. 1 удар по врагу с наибольшим ХП + по 1 случайному удару за каждый накопленный заряд выше 1 по 25% макс. ХП Лап (макс. 4 удара).\n" + \
	"🌟 [b]Усиленный навык: Sforzando (4 заряда)[/b]:\n" + \
	"  • 3 удара по 22% макс. ХП Лап всем врагам + 4-й удар 35% макс. ХП Лап всем врагам. При наличии >= 60 Зеро тратит 20 Зеро и повторяет 4-й удар (35%). Сбрасывает заряды до 1.\n\n" + \
	"💡 [b]Талант (Пассивный финал)[/b]:\n" + \
	"  • При гибели или исчезновении наносит 6 ударов (E6: 9 ударов) по случайным врагам по 34% (E6: 44%) макс. ХП Раймса и восстанавливает всему отряду 6% макс. ХП Раймса + 400."

static func _rimes_memosprite_skills() -> String:
	return "🔮 [b]Дух Памяти «Раймс»[/b] (Владелец: Матвей • Хранитель небес) • Квантовый / Память\n\n" + \
	"⚔ [b]Навык: Соскучились?[/b]\n" + \
	"  • Автоматически активируется во время хода Раймса в активной форме. Наносит противнику с самым высоким текущим ХП квантовый урон в размере 320% своей СА, а двум соседним врагам — 210% своей СА.\n\n" + \
	"🌟 [b]Особый навык: «Раньше это было моей Ультой» [Одиночная] (100% Заряда)[/b]\n" + \
	"  • Активируется, если активный дух памяти – Раймс. Игрок выбирает цель. Наносит выбранному противнику 420% СА квантового урона. Если после атаки ХП цели меньше 10%, а цель – НЕ элитный противник или Босс (обычный противник), то эта цель Казнится.\n\n" + \
	"💡 [b]Талант: Талант духа памяти [Пассивный][/b]\n" + \
	"  • Невосприимчив к эффектам ослаблений и урону. На момент призыва: СА = 120% эффективной СА Матвея, СКР = 80% эффективной СКР Матвея, ХП = 80% макс. ХП Матвея + 640. След 3: в активной форме аггро +20%, получаемый урон -20%.\n" + \
	"  • В пассивной форме: при атаках команды Раймс дополнительно наносит каждой из поражённых целей квантовый урон в размере 70% от СА Матвея."

static func _hikari_memosprite_skills() -> String:
	return "☀️ [b]Дух Памяти «Хикари»[/b] (Владелец: Матвей • Хранитель небес) • Мнимый / Память\n\n" + \
	"⚔ [b]Навык: Ослепим врагов[/b]\n" + \
	"  • Автоматически активируется во время хода Хикари в активной форме. Накладывает на противника с самым высоким текущим ХП статус «Выжигание» на 1 ход и наносит ему мнимый урон в размере 150% своей СА.\n" + \
	"  • [b]Статус «Выжигание»[/b]: Скорость цели снижена на 20%, получаемый финальный урон увеличен на 15%. При получении урона от духов памяти цель дополнительно получает 12% чистого урона от урона духа.\n\n" + \
	"🌟 [b]Особый навык: «Тучи прочь!» [Усиление] (100% Заряда)[/b]\n" + \
	"  • Активируется, если активный дух памяти – Хикари. Целью автоматически и только является Матвей: Хранитель небес (игроку остаётся подтвердить; на E1 можно выбрать любого союзника). Продвигает действие Матвея на 50% и увеличивает наносимый им урон на 80% на 1 ход. След 1: усиливает следующий Навык Q Матвея.\n\n" + \
	"💡 [b]Талант: Талант духа памяти [Пассивный][/b]\n" + \
	"  • Невосприимчив к эффектам ослаблений и урону. На момент призыва: СА = 40% эффективной СА Матвея, СКР = 160% эффективной СКР Матвея, ХП = 80% макс. ХП Матвея + 640.\n" + \
	"  • В пассивной форме: увеличивает скорость всех союзников и их духов памяти (если их скорость не фиксированная) на 14%."

static func _katarina_sky_guardian_skills(sprite: Memosprite) -> String:
	var eidolon: int = 0
	if sprite != null:
		if sprite.owner != null:
			eidolon = sprite.owner.eidolon
		elif sprite.has_meta("owner_eidolon"):
			eidolon = int(sprite.get_meta("owner_eidolon", 0))
		
	var e1 := " (E1: +100% Крит. шанс Катарины, её атаки дополнительно наносят 20% макс. ХП Милены ветряного урона)" if eidolon >= 1 else ""
	var e2 := " (E2: В Навигационном сигнале макс. ХП команды +50% (суммарно +80% + 600), атаки союзников лечат команду на 8% макс. ХП Милены)" if eidolon >= 2 else ""
	var e6 := " (E6: Навык духа памяти атакует всех врагов [Групповая атака] (140% СА))" if eidolon >= 6 else ""
	var e6_pen := " (E6: Пока Катарина на поле боя, All-Type RES PEN союзников повышен на 20%)" if eidolon >= 6 else ""
	
	return "🕊 [b]Дух Памяти «Катарина • Хранитель небес»[/b] (Владелец: Милена • Хранитель небес / Диада)\n" + \
	"Элемент: Ветряной, Путь: Память, Фракция: Хранители небес\n\n" + \
	"⚔ [b]Навык духа памяти [Взрывная атака" + (" / Групповая (E6)" if eidolon >= 6 else "") + "][/b]:\n" + \
	"  • В свой ход автоматически наносит выбранной цели 140% СА и 40% СА двум окружающим целям" + (" (E6: всем врагам 140% СА)" if eidolon >= 6 else "") + ".\n" + \
	"  • Дарует 1 уровень статуса «Наблюдатель» (максимум 8 уровней).\n" + \
	"  • Приоритет выбора центрального врага:\n" + \
	"     1. Враг, которого в последний раз атаковала Милена: Хранитель небес.\n" + \
	"     2. Враг, атакованный Катариной в прошлый раз (если жив).\n" + \
	"     3. Враг с наибольшим текущим ХП." + e1 + e6 + "\n\n" + \
	"💡 [b]Талант духа памяти [Поддержка][/b]:\n" + \
	"  • Характеристики рассчитываются от начальных параметров Милены (на этапе сборки) и динамически обновляются:\n" + \
	"     — Макс. ХП = 50% от макс. ХП Милены.\n" + \
	"     — Сила атаки = 170% от СА Милены + 40% от макс. ХП Милены.\n" + \
	"     — Скорость = 90% от скорости Милены.\n" + \
	"  • Когда Милена использует Навык E, следующая атака Катарины заменяется «Навигационным сигналом».\n" + \
	"  • В следующий свой ход Катарина возносит меч и активирует состояние «Навигационный сигнал» на 3 хода, а также продвигает действия всех духов памяти на 40%. В начале каждого хода Катарины длительность уменьшается на 1 ход.\n" + \
	"  • В состоянии «Навигационный сигнал» урон всех духов памяти повышается на 40%, а макс. ХП всех союзников повышается на 30% плюс 600 ед." + e2 + "\n" + \
	"  • После использования Сверхспособности Диады в начале следующего своего хода Катарина активирует «Навигационный сигнал» без затраты хода и затем продолжает своё действие." + e6_pen

static func _lenskaya_sky_guardian_skills(eidolon: int) -> String:
	var e1 := " (E1: первое использование за бой тратит на 1 ОН меньше)" if eidolon >= 1 else ""
	var e2 := " (E2: +15% урона Суперпробития, суммарно +45%)" if eidolon >= 2 else ""
	var e4 := " (E4: восстанавливает 5 энергии)" if eidolon >= 4 else ""
	var e6 := " (E6: накладывает Мнимую уязвимость на 2 хода перед ударом)" if eidolon >= 6 else ""
	return "🏹 [b]Ленская • Хранитель небес[/b] — Элемент: Мнимый, Путь: Охота, Фракции: Хранители небес, Свечение (Базовая СКР: 108)\n\n" + \
	"⚔ [b]Базовая атака [Одиночная атака][/b]: Наносит 100% СА мнимого урона выбранному противнику и истощает 10 единиц стойкости (+1 ОН, +20 ЭН).\n\n" + \
	"🏹 [b]Усиленная базовая атака[/b]: Наносит 4 удара по 50% СА мнимого урона (суммарно 200% СА) и истощает по 10 единиц стойкости за каждый удар (суммарно 40 единиц стойкости)." + e4 + " След 3: урон Суперпробития +30% (+20 ЭН).\n\n" + \
	"🔷 [b]Навык Q [Ослабление] (1 ОН)[/b]: Накладывает на выбранного противника статус «Враг Свечения» на 3 хода и активирует усиленную базовую атаку на 3 хода. «Враг Свечения»: теряет стойкость с эффективностью 150% (в 1.5 раза быстрее) и получает на 30% больше урона от Пробития и Суперпробития" + e2 + " (+30 ЭН).\n\n" + \
	"💥 [b]Навык E [Одиночная атака] (2 ОН)[/b]: Наносит 300% СА мнимого урона выбранному противнику и истощает 30 единиц стойкости." + e1 + e6 + " (+30 ЭН).\n\n" + \
	"✨ [b]Сверхспособность (110 ЭН)[/b]: Повышает собственный Эффект Пробития на 40% на 3 хода и продвигает собственное действие на 100%. След 2: если Ленская не на первом месте в отряде, первый союзник получает +40% к Эффекту Пробития на 2 хода.\n\n" + \
	"💡 [b]Талант[/b]: Когда Ленская или другие союзники атакуют противника с пробитой уязвимостью, урон этой атаки конвертируется в 60% урона суперпробития 1 раз за действие.\n\n" + \
	"🌙 [b]Фракция «Хранители небес»[/b]: 1 участник: +5% чистого урона за каждого участника. Призывает Деву луны (СКР 60). 2 участника: духи памяти получают +8% чистого урона, Дева луны восстанавливает 15% макс. энергии. 4 участника: продвижение Девы луны на 5% и +2 удара.\n\n" + \
	"🌟 [b]Фракция «Свечение»[/b]: Звёздный проводник Ленская: урон пробития команды +30% ([2] активен, [3] в 1.5 раза: +45% урона пробития).\n\n" + \
	"⚡ [b]Следы[/b]:\n" + \
	"  • След 1: Крит. Шанс повышается на 10% от Эффекта Пробития (макс. +30%). Крит. Урон повышается на 50% от Эффекта Пробития (макс. +150%).\n" + \
	"  • След 2: При использовании Сверхспособности, если Ленская не на первом месте в отряде, союзник на первом месте получает +40% к Эффекту Пробития на 2 хода.\n" + \
	"  • След 3: Урон Суперпробития Усиленной базовой атаки повышается на 30%.\n\n" + \
	"🎯 [b]Техника (Атакующая)[/b]: В начале боя наносит всем противникам 100% СА Мнимого урона и истощает 40 единиц стойкости независимо от типов уязвимостей."

static func _rimes_ascension_skills(eidolon: int) -> String:
	var e1 := " (E1: +20% урона по врагам с ХП <= 80%, +40% при ХП <= 50%)" if eidolon >= 1 else ""
	var e2 := " (E2: +2 заряда Лап вместо 1, продвижение Лап на 50%, +30% Крещендо)" if eidolon >= 2 else ""
	var e4 := " (E4: исходящее исцеление всего отряда +30%)" if eidolon >= 4 else ""
	var e6 := " (E6: игнорирование уязвимостей, +20% квант. RES PEN, 9 ударов финала Лап по 44%)" if eidolon >= 6 else ""
	return "👑 [b]Раймс • Восхождение[/b] — Элемент: Квантовый, Путь: Память, Фракции: Антиматерия, Небожители (Базовая СКР: 102, ХП: 4500)\n\n" + \
	"⚔ [b]Базовая атака [Одиночная атака][/b]: Наносит квантовый урон, равный 85% от макс. ХП Раймса (+1 ОН, 0 ЭН).\n\n" + \
	"🔷 [b]Навык Q (0 ОН) — Слияние [Групповая атака][/b]: Без Лап наносит 75% макс. ХП Раймса всем врагам. При наличии Лап расходует 25% текущего ХП союзников (35% у Лап) и выполняет совместную атаку (40% макс. ХП Раймса + 22% макс. ХП Лап). При Зеро >= 60 тратит 10 Зеро, увеличивает урон на 20% и восстанавливает Лапам 1 заряд.\n\n" + \
	"🔹 [b]Навык E (2 ОН / След 1: 1 ОН) — Призыв Лап [Призыв / Восстановление][/b]: Призывает Духа Памяти «Лапы антиматерии». Если уже призван — восстанавливает 60% макс. ХП Лап, снимает все эффекты контроля и дает +1 заряд" + e2 + ".\n\n" + \
	"✨ [b]Сверхспособность (100% Крещендо) — Зона Разрыв[/b]: Восстанавливает 10 единиц Зеро и призывает Духа Памяти «Лапы антиматерии» (если уже призваны — восстанавливает 60% их макс. ХП и дает +1 заряд). Продвигает действие Лап на 100% и создает зону «Разрыв» на 3 хода Раймса: понижает все типы сопротивлений врагов на 20%. За каждые 10 Зеро выше 50 крит. урон Раймса и Лап увеличивается на 10% (макс +60%)." + e1 + e4 + e6 + "\n\n" + \
	"💡 [b]Талант — Симфония Антиматерии[/b]: Не накапливает обычную энергию. За каждый 1% потерянного союзниками ХП получает 0.2% Крещендо (шкала до 100%). При потере ХП союзником наносимый урон Раймса и Лап повышается на 15% на 3 хода (стакается до 3 раз, макс +45%).\n\n" + \
	"⚡ [b]Следы[/b]:\n" + \
	"  • След 1: Стоимость Навыка E снижается с 2 до 1 ОН.\n" + \
	"  • След 2: 30% получаемого союзниками исцеления конвертируется в Крещендо (не более 12% за ход от каждого союзника).\n" + \
	"  • След 3: За каждое применение/удар Лап их наносимый урон повышается на 5% до конца хода Лап (до 6 раз, макс +30%).\n\n" + \
	"🎯 [b]Техника[/b]: В начале боя наносит квантовый урон 85% макс. ХП Раймса всем врагам, восстанавливает 1 ОН, дает 30% Крещендо и продвигает действие отряда на 20%."

static func _sanguinia_skills(eidolon: int) -> String:
	var e1 := " (E1: Пробитие сопротивления всех типов +18%, для усиленного Навыком Q +12%, урон бонус-атак +15%)" if eidolon >= 1 else ""
	var e2 := " (E2: игнорирование защиты цели (15% + Журчание волн * 0.5%), при сбросе стаков +60% урона на 2 хода)" if eidolon >= 2 else ""
	var e4 := " (E4: ульта дает +40% СА на 3 хода, игнорирует себя при выборе сильнейшего союзника)" if eidolon >= 4 else ""
	var e6 := " (E6: множитель урона «Заселение» удвоен, бонус-атаки наносят чистый урон с +20% бонусом)" if eidolon >= 6 else ""
	return "🍸 [b]Сангиния Ял[/b] — Элемент: Огненный, Путь: Гармония, Фракция: Обречённые (Базовая СКР: 104, СА: 1500)\n\n" + \
	"⚔ [b]Базовая атака [Одиночная атака][/b]: Наносит 100% СА огненного урона выбранному противнику (+1 ОН, +20 ЭН).\n\n" + \
	"🔷 [b]Навык Q [Поддержка] (1 ОН)[/b]: Продвигает действие выбранного союзника на 100% и повышает его силу атаки на 40% на 3 хода (+30 ЭН).\n\n" + \
	"🔹 [b]Навык E [Ослабление] (2 ОН)[/b]: Помечает выбранного врага статусом «Особый гость» (12 зарядов). Получаемый Особым гостем урон бонус-атак повышается на 70% (пока действует этот статус). Каждая атака союзников (в том числе Бонус-атаки) уменьшает заряды на 1. При 9/6/3/0 зарядах Сангиния проводит Бонус-атаку: 130% СА цели и 35% СА двум соседним целям. При 0 зарядах статус снимается, а отряд восстанавливает 1 Очко Навыков (+30 ЭН).\n\n" + \
	"✨ [b]Сверхспособность (150 ЭН) [Усиление][/b]: Создает на шкале действий «Готовьтесь...» (AV 19) и три «Заселение!» (AV 20). В свой ход «Готовьтесь...» продвигает союзника с наивысшей СА на 100%, дает ему 40 энергии, +60% СА на 1 ход и игнорирование 20% защиты на следующую атаку (След 2). В свой ход «Заселение!» наносят групповую бонус-атаку всем врагам (40% СА Сангинии), уменьшают заряды «Особого гостя» и восстанавливают Сангинии 7 энергии (След 1)." + e4 + e6 + "\n\n" + \
	"💡 [b]Талант — «Журчание волн» [Поддержка][/b]: За каждую союзную Бонус-атаку и за Сверхспособность союзника с наибольшей СА получает 2 стака (макс 47). Каждый стак повышает урон Бонус-атак всех союзников на 2%. Когда количество уровней «Журчание волн» становится равно 47, Сангиния моментально продвигает действие персонажа с самой высокой силой атаки в отряде на 100% и повышает урон, наносимый его следующей атакой на 40%. После этого она принудительно заставляет этого союзника использовать свой Навык Е на противнике с самым высоким текущим ХП без траты очков навыков. Если союзник не может использовать свой Навык Е (например, заморожен или находится под эффектом контроля, либо Навык Е временно недоступен), то как только он снова получает возможность действовать, Сангиния принудительно заставляет его использовать свой Навык Е вне зависимости от того, чей сейчас ход. Только после успешного применения Навыка Е количество уровней «Журчание волн» сбрасывается до 0 (След 3: восстанавливает 1 Очко Навыков)." + e1 + e2 + "\n\n" + \
	"⚡ [b]Следы[/b]:\n" + \
	"  • След 1: Атаки «Заселение!» восстанавливают Сангинии 7 единиц энергии.\n" + \
	"  • След 2: Следующая атака союзника, продвинутого «Готовьтесь...», игнорирует 20% защиты цели.\n" + \
	"  • След 3: Когда Журчание волн сбрасывается до 0, Сангиния восстанавливает 1 Очко Навыков.\n\n" + \
	"🎯 [b]Техника (Поддержка)[/b]: В начале следующего боя немедленно продвигает действие на 30% и повышает скорость союзника с наибольшей СА на 15 единиц на 3 хода."

static func _kaori_sky_guardian_skills(eidolon: int) -> String:
	var e1 := " (E1: игнорирование 15% защиты, 0 SP для Навыка Q)" if eidolon >= 1 else ""
	var e2 := " (E2: победа или пробитие дает Кики 1 доп. ход (1 раз за ход))" if eidolon >= 2 else ""
	var e4 := " (E4: Кики игнорирует контроль, продвижение на 50% при попытке контроля)" if eidolon >= 4 else ""
	var e6 := " (E6: +20% огненного RES PEN, при СКР Кики > 160/240/320 урон +10%/30%/60%, урон пробития +5%/15%/30%)" if eidolon >= 6 else ""
	return "🕊 [b]Каори • Хранитель небес[/b] — Элемент: Огненный, Путь: Память, Фракции: Хранители небес, Свечение (Базовая СКР: 108, ЭП: 80%)\n\n" + \
	"⚔ [b]Базовая атака [Одиночная атака][/b]: Наносит 100% СА огненного урона выбранному противнику (+1 ОН, +20 ЭН).\n\n" + \
	"🔷 [b]Навык Q (1 ОН" + (", E1: 0 ОН" if eidolon >= 1 else "") + ") [Одиночная атака][/b]: Добавляет выбранному противнику огненную уязвимость на 2 хода. Наносит этому противнику огненный урон, равный (0.2 * ЭП + 200%) от СА Каори и накладывает статус «Тысячегранная призма» (может существовать только один противник с этим статусом). При нанесении урона цели со статусом Тысячегранная призма Каори или Кики наносит дополнительный огненный урон (30% СА) и дополнительно снижает 10 единиц стойкости вне зависимости от уязвимостей (+30 ЭН).\n\n" + \
	"☀️ [b]Навык E (1 Проводник света) [Призыв][/b]: Использует 1 заряд «Проводник света» и призывает духа памяти Кики. Если Кики уже призвана, восстанавливает ей 40% макс. ХП + 300 (+30 ЭН).\n\n" + \
	"✨ [b]Сверхспособность (180 ЭН) [Призыв / Групповая атака][/b]: Призывает духа памяти Кики и продвигает его действие на 40% (только если Кики не призвана). Если дух памяти Кики уже призван, то вместо этого проводит с Кики совместную атаку: Каори наносит всем противникам 100% СА и 10 стойкости, а Кики наносит всем противникам (0.5 * ЭП + 100)% СА и 40 стойкости. Этот удар по стойкости игнорирует типы уязвимостей противников" + e2 + ".\n\n" + \
	"💡 [b]Талант [Усиление][/b]: Скорость Кики равна 35% от скорости Каори, макс. ХП — 66% от макс. ХП Каори + 720. Когда Каори или Кики пробивают уязвимость, они восстанавливают 5 энергии и 5% макс. ХП + 120. Если любой другой союзник пробивает уязвимость при живой Кики, Кики наносит ему урон (0.2 * ЭП)% от СА Кики.\n\n" + \
	"🐾 [b]Навык Кики «Кики бежит на помощь!» [Групповая атака][/b]: Наносит цели урон (140 + 0.5 * ЭП)% СА Кики и снижает 30 стойкости. Двум соседним: 70% СА и 10 стойкости. Если ударом задет только один враг, соседние удары перенаправляются на него (дополнительно 70% + 70% СА и срез 10 + 10 стойкости). Кики автоматически использует это умение, отдавая предпочтение цели с Тысячегранной призмой.\n\n" + \
	"🐾 [b]Талант Кики [Усиление][/b]: После атаки противника с Тысячегранной призмой скорость Кики повышается на 55 (до 5 раз, макс +275). После пробития стойкости во время своего хода или совместной атаки наносит урон (0.8 * ЭП)% СА и получает 1 уровень «Проводник света» (макс 3, каждый дает +20% к ЭП Кики).\n\n" + \
	"⚡ [b]Следы[/b]:\n" + \
	"  • След 1: Получаемый целью с Тысячегранной призмой урон Пробития и Суперпробития увеличен на 45%.\n" + \
	"  • След 2: Если ЭП Кики >= 150%/300%, после атаки пробитого врага урон стойкости этой атаки преобразуется в 100%/150% Суперпробития.\n" + \
	"  • След 3: За каждые 10 единиц СА Кики выше 1800 ее ЭП повышается на 0.8%.\n\n" + \
	"🎯 [b]Техника (Атакующая)[/b]: Накладывает огненную уязвимость на 2 хода всем противникам, наносит (0.3 * ЭП)% СА огненного урона и снижает 20 стойкости." + e1 + e4 + e6

static func _dyad_skills(eidolon: int) -> String:
	var e1 := " (E1: +100% КШ, доп. ветряной урон Катарины 20% макс. ХП Милены)" if eidolon >= 1 else ""
	var e2 := " (E2: В Навигационном сигнале макс. ХП команды дополнительно +50%, атаки союзников восстанавливают 10.5% макс. ХП Милены)" if eidolon >= 2 else ""
	var e4 := " (E4: При лечении союзника его скорость повышается на 30% на 2 хода)" if eidolon >= 4 else ""
	var e6 := " (E6: Пока Катарина на поле боя, All-Type RES PEN союзников +20%, навык Катарины бьёт всех врагов)" if eidolon >= 6 else ""
	return "🕊 [b]Диада (Милена и Катарина: Хранители небес)[/b] — Элемент: Ветряной, Путь: Память, Фракция: Хранители небес (Базовая СКР: 128, Роль: Хиллер с уроном)\n\n" + \
	"⚔ [b]Базовая атака [Одиночная атака][/b]: Наносит 45% от макс. ХП Милены ветряного урона выбранному противнику (+1 ОН, +20 ЭН).\n\n" + \
	"💚 [b]Навык Q (1 ОН) [Восстановление][/b]: Восстанавливает всем союзникам HP, равное 10.5% от макс. ХП Милены плюс 210 ед. Снимает по 1 ослаблению со всех союзников (След 1) (+30 ЭН).\n\n" + \
	"🕊 [b]Навык E (2 ОН) [Призыв][/b]: Призывает духа памяти Катарина: Хранитель небес. Если Катарина уже призвана, продвигает её действие на 100% и восстанавливает 75% от её макс. ХП. Заменяет следующую атаку Катарины состоянием «Навигационный сигнал» (+30 ЭН).\n\n" + \
	"🌌 [b]Сверхспособность (170 ЭН) [Одиночная атака][/b]: Призывает Катарину (или лечит её на 45% макс. ХП + 520). Снимает 1 ослабление со всех союзников. Проводит совместную атаку по выбранному врагу: начинается с удара «Ненависть» (30% СА Катарины, 7 стойкости, не тратит стаки Наблюдателя), затем наносит чередующиеся удары «Любовь» (20% СА Милены, 4 стойкости, лечит всю команду на 6.5% макс. ХП + 95) и «Ненависть» по числу уровней «Наблюдателя». В финале совершает «Последнюю совместную атаку» (30% макс. ХП Милены + 150% СА Катарины, 20 стойкости) с активацией эффектов Сверхспособности. На следующий ход Катарина активирует «Навигационный сигнал» (не считается ходом) и продолжает действие" + e1 + ".\n\n" + \
	"💡 [b]Талант [Восстановление][/b]: Когда Дева луны совершает действие, а Милена жива, отряд восстанавливает 1 Очко навыков. В состоянии «Навигационный сигнал», если ХП союзника опускается, Милена расходует 4% макс. ХП и восстанавливает ему ХП = 5.5% макс. ХП Милены + 60 ед. Также, в состоянии «Навигационный сигнал» действие Девы луны восстанавливает Милене: Хранителю небес ХП в размере 16% от её макс. ХП, а всем остальным союзникам — 6% от макс. ХП Милены + 200. (Самоисцеление Милены +30%).\n\n" + \
	"🐾 [b]Навык духа памяти Катарины [Взрывная атака" + (" / Групповая (E6)" if eidolon >= 6 else "") + "][/b]: В свой ход автоматически наносит цели 115% СА и 35% СА двум окружающим целям (E6: всем врагам 115% СА) и получает 1 уровень статуса «Наблюдатель» (макс. 8). Приоритет цели: последний атакованный Миленой -> прошлый атакованный Катариной -> враг с наивысшим текущим ХП.\n\n" + \
	"🐾 [b]Талант духа памяти Катарины [Поддержка][/b]: ХП = 50% макс. ХП Милены, СА = 140% СА Милены + 32% макс. ХП Милены, СКР = 90% СКР Милены (считаются от характеристик на этапе сборки). В состоянии «Навигационный сигнал» урон всех духов памяти +40%, макс. ХП команды +30% + 600" + (", E2: +80% + 600" if eidolon >= 2 else "") + ".\n\n" + \
	"⚡ [b]Следы[/b]:\n" + \
	"  • След 1: Сопротивление эффектам Диады +50%. Навык и сверхспособность снимают по 1 ослаблению со всех союзников и восстанавливают Милене 6.5% от её макс. ХП + 160 (1 раз за ульту).\n" + \
	"  • След 2: В Навигационном сигнале совместные атаки союзников наносят на 30% больше урона, а исходящий хил союзников с ХП <= 50% повышен на 25%.\n" + \
	"  • След 3: При СКР Милены > 200 её макс. ХП и СА Катарины повышены на 20%. За каждый 1 SPD выше 200 исходящий хил Диады повышен на 1% (до +200%).\n\n" + \
	"🎯 [b]Техника (Поддержка)[/b]: В начале следующего боя повышает макс. ХП всех союзников на 20% на 2 хода и даёт иммунитет к ослаблениям на 2 хода." + e2 + e4 + e6

static func _sicir_skills(eidolon: int) -> String:
	var e1 := " (E1: Ульта любого союзника даёт +7 Долга; Бонус-атака Таланта повышает СА отряда на +70% на 1 ход)" if eidolon >= 1 else ""
	var e2 := " (E2: Крит в зоне с шансом ШПЭ наносит 60% доп. урона до 4 раз подряд)" if eidolon >= 2 else ""
	var e4 := " (E4: Бонус-атака Таланта восстанавливает +2 ОН)" if eidolon >= 4 else ""
	var e6 := " (E6: Оба эффекта Следа 1 работают одновременно; Стрельба по коленям срабатывает от Небытия)" if eidolon >= 6 else ""
	return "⚡ [color=#facc15]СИЦИР[/color] • Электрический / Небытие (5★+, Предвестники войны)\n\n" + \
	"⚔ [b]Базовая атака:[/b] 90% СА электрического урона по выбранному противнику (+1 ОН, +20 ЭН).\n\n" + \
	"⚡ [b]Усиленная Базовая атака:[/b] Тратит все уровни «Коллектора». Наносит (165 + 20 * Коллектор)% СА цели и (70 + 12 * Коллектор)% СА двум соседним (+1 ОН, +20 ЭН). Если на целях >= 5 ослаблений, урон +30%. Если количество уровней Коллектора больше 5, урон этой атаки повышается на 20%.\n\n" + \
	"🔷 [b]Навык Q (0 ОН):[/b] Расходует 4 «Долга» и получает 1 «Коллектор» (ход продолжается, длительность баффов не уменьшается, +5 энергии).\n\n" + \
	"🔹 [b]Навык E (2 ОН):[/b] Зона «Свинцовая буря» на 3 хода. Сопротивление всех врагов -20%. При нанесении урона союзниками снижает СА врагов на 4% (до 5 стаков)" + e2 + ".\n\n" + \
	"✨ [b]Сверхспособность (170 энергии):[/b] Даёт 2 «Коллектора», наносит 150% СА (3 удара) всем врагам, базовый шанс 90% наложить «Стрельба по коленям». Атака союзника вызывает Бонус-атаку (60% СА, -10% СКР на 1 ход)" + e6 + ".\n\n" + \
	"💡 [b]Талант:[/b] Получает +1 «Долг» за любое наложенное ослабление (максимум 2 уровня «Долга» за одно действие союзника/противника). При 30 «Долга» сбрасывает Долг, снимает контроль, восстанавливает 40% энергии и проводит Бонус-атаку (90% шанс -40% ЗАЩ на 1 ход, 200% СА всем врагам)" + e1 + e4 + ". Если во время своего хода союзник Сицир атакует хотя бы одного противника с этим эффектом понижения защиты, он восстанавливает 10 единиц энергии (макс. 10 за атаку, 1 раз за цикл Таланта).\n\n" + \
	"⚡ [b]Следы:[/b]\n" + \
	"  • След 1: Если в отряде < 3 Небытия — урон Усиленной Базовой атаки +100% и +30% СА за стак Коллектора (срез сопр. зоны отключён). Если >= 3 Небытия — итоговый урон всех союзников Небытия +15%, их Скорость +40%, а стоимость Навыка E снижается на 1 ОН.\n" + \
	"  • След 2: Сверхспособность продлевает длительность всех ослаблений на противниках на 1 ход.\n" + \
	"  • След 3: При ШПЭ >= 70% сила атаки Сицир повышается на +80%.\n\n" + \
	"🎯 [b]Техника (Атакующая):[/b] Наносит 120% СА электрического урона всем врагам, задерживает их действия на 40% и снижает стоимость следующего Навыка E на 1 ОН."

static func _mikhail_skills(eidolon: int) -> String:
	var e1 := " (E1: Базовая атака доп. наносит 20% СА случайной цели)" if eidolon >= 1 else ""
	var e2 := " (E2: +10% урона по врагам с дебаффами и +3 энергии)" if eidolon >= 2 else ""
	var e4 := " (E4: «Видение конца» снижает сопр. Мнимому и Электрическому на 10%)" if eidolon >= 4 else ""
	var e6 := " (E6: Союзники с 15 Лидерства игнорируют 20% защиты)" if eidolon >= 6 else ""
	return "👁 [color=#f59e0b]МИХАИЛ[/color] • Мнимый / Небытие (4★, Предвестники войны)\n\n" + \
	"⚔ [b]Базовая атака [Одиночная атака]:[/b] Наносит 80%% СА мнимого урона выбранному противнику (+1 ОН, +20 ЭН)%s.\n\n" % e1 + \
	"🔷 [b]Навык Q (1 ОН) [Взрывная атака]:[/b] 120%% / 60%% СА главной цели и двум окружающим целям. Базовый шанс 85%% наложить статус-ослабление «Видение конца» на 2 хода: +15%% получаемого урона от персонажей Пути Небытия, +25%% от фракции «Предвестники войны»%s (+30 ЭН).\n\n" % e4 + \
	"🔹 [b]Навык E (2 ОН) [Одиночная атака]:[/b] Доступен только при связи «Предвестники войны» [2]+. Наносит 160%% СА мнимого урона выбранному противнику, базовый шанс 85%% наложить статус «Вытягивание жизни» (макс. 1 враг). Любые союзники (включая Духов Памяти) лечатся на 0.5%% от нанесённого урона. При получении 6 атак снимает статус, исцеляет всех союзников на 10%% СА Михаила и восстанавливает 3 ОН (+30 ЭН).\n\n" + \
	"✨ [b]Сверхспособность (130 энергии) [Зона]:[/b] Создаёт Зону «Течение времени неостановимо» на 3 хода. При каждом действии противника накладывает на него «Ошеломление». Когда ВСЕ живые враги ошеломлены, Михаил немедленно проводит Бонус-атаку: наносит 130%% СА мнимого урона всем врагам, снимает «Ошеломление» и имеет базовый шанс 85%% снизить защиту всех врагов на 20%% на 1 ход.\n\n" + \
	"💡 [b]Талант [Усиление]:[/b] Когда любой союзник (включая Духов Памяти) накладывает ослабление, Михаил даёт ему 1 уровень «Лидерства» (+2%% СА) на 1 ход (макс. 15 уровней). При 15 уровнях статус блокируется навсегда: +30%% СА, +30%% ШПЭ и +15%% Крит. шанса до конца боя%s%s.\n\n" % [e2, e6] + \
	"⚡ [b]Следы:[/b]\n" + \
	"  • След 1: Если атака союзника не прошла проверку ШПЭ, его ШПЭ повышается на +60% на 1 ход (1 раз за ход).\n" + \
	"  • След 2: Эффект 6 атак «Вытягивания жизни» восстанавливает дополнительно +1 Очко Навыков (суммарно 3 ОН).\n" + \
	"  • След 3: Пробитие уязвимости врага с «Видением конца» дополнительно задерживает его действие на 20%.\n\n" + \
	"🎯 [b]Техника (Поддержка):[/b] В начале боя повышает Шанс попадания эффектов всех союзников на 30% на 1 ход." 

static func _pusenkov_sky_guardian_skills(eidolon: int) -> String:
	var e1 := " (E1: «Рауни! Вперёд!» дополнительно бьёт сильнейшую цель на 80% СА)" if eidolon >= 1 else ""
	var e2 := " (E2: +12% скорости на 2 хода при пробитии уязвимости)" if eidolon >= 2 else ""
	var e4 := " (E4: Получаемый Рауни урон в «Проблеске мечтаний» снижен на 30%)" if eidolon >= 4 else ""
	var e6 := " (E6: В «Проблеске мечтаний» Крит. шанс Пусенкова и Рауни +40%)" if eidolon >= 6 else ""
	return "⚡ [b]Пусенков • Хранитель небес[/b] — Элемент: Электрический, Путь: Память, Фракция: Хранители небес (Базовая СКР: 105, 4★ ДД Памяти)\n\n" + \
	"⚔ [b]Базовая атака [Одиночная атака][/b]: Наносит 80% СА электрического урона выбранному противнику (10 стойкости, +1 ОН, +20 ЭН).\n\n" + \
	"🔷 [b]Навык Q (1 ОН) [Одиночная атака][/b]: Наносит выбранному противнику 130% СА и повышает получаемый им урон на 15% на 2 хода (20 стойкости, +30 ЭН).\n\n" + \
	"🕊 [b]Навык E (2 ОН) [Призыв][/b]: Призывает духа памяти «Рауни». Если Рауни уже призван, с него снимаются все эффекты контроля (+30 ЭН).\n\n" + \
	"🌌 [b]Сверхспособность (130 ЭН) [Одиночная атака / Призыв][/b]: Призывает духа памяти Рауни (или восстанавливает 30% его макс. ХП + 330 и снимает контроль). Наносит выбранному противнику 190% СА (30 стойкости). Этот урон повышается на 30%, если текущее ХП цели выше 60% или её уязвимость пробита. Переходит в состояние «Проблеск мечтаний» на 3 хода. В этом состоянии сила атаки всех союзников и их духов памяти повышается на 15% СА Пусенкова + 220 ед." + e4 + e6 + ".\n\n" + \
	"💡 [b]Талант [Усиление][/b]: Изначально макс. ХП духа памяти Рауни равно 80% от макс. ХП Пусенкова. Когда Пусенков или Рауни наносят урон противникам, наносимый Рауни урон повышается на 50% на 2 хода (складывается до 3 раз, макс. +150%).\n\n" + \
	"⚡ [b]Следы[/b]:\n" + \
	"  • След 1: Если умением «Рауни! Вперёд!» дух памяти наносит урон лишь одному противнику, получаемый им этой атакой урон увеличивается на 50%.\n" + \
	"  • След 2: В начале боя действие Пусенкова • Хранителя небес продвигается на 40%.\n" + \
	"  • След 3: Получаемый противниками с пробитой уязвимостью критический урон от Пусенкова и Рауни повышается на 25%.\n\n" + \
	"🎯 [b]Техника (Атакующая)[/b]: Наносит всем противникам 50% СА электрического урона и восстанавливает 20 единиц энергии в начале боя." + e1 + e2

static func _rauni_memosprite_skills(sprite: Memosprite = null) -> String:
	var e_text := ""
	var eidolon: int = 0
	if sprite != null:
		if sprite.owner != null:
			eidolon = sprite.owner.eidolon
		elif sprite.has_meta("owner_eidolon"):
			eidolon = int(sprite.get_meta("owner_eidolon", 0))
	if eidolon >= 1:
		e_text += "\n  • [b]Эйдолон 1[/b]: «Рауни! Вперёд!» дополнительно наносит 80% СА противнику с наивысшим текущим ХП."
	if eidolon >= 4:
		e_text += "\n  • [b]Эйдолон 4[/b]: Получаемый Рауни урон в состоянии «Проблеск мечтаний» снижен на 30%."
	if eidolon >= 6:
		e_text += "\n  • [b]Эйдолон 6[/b]: В состоянии «Проблеск мечтаний» крит. шанс Пусенкова и Рауни повышен на +40%."
	if e_text != "":
		e_text = "\n\n💎 [b]Эйдолоны[/b]:" + e_text

	return "🐾 [b]Рауни (Дух Памяти Пусенкова)[/b] — Элемент: Электрический, Путь: Память\n\n" + \
	"🐾 [b]Навык духа памяти «Рауни! Вперёд!» [Групповая атака][/b]: Наносит всем противникам электрический урон, равный 80% СА Рауни (10 стойкости). Этот урон повышается на 1% за каждую единицу скорости Пусенкова выше 160 (максимум: +40% урона). Если атакован лишь один противник, получаемый им урон этой атакой увеличивается на 50% (След 1).\n\n" + \
	"🐾 [b]Талант духа памяти [Пассивный][/b]: Скорость Рауни равна 0, он игнорирует ослабления и не появляется на панели порядка действий. ХП: 80% от макс. ХП Пусенкова, СА: 100% от СА Пусенкова. Все остальные характеристики идентичны владельцу. Пока Пусенков находится в состоянии «Проблеск мечтаний», любое использование умения Пусенковым немедленно даёт Рауни 1 дополнительный ход и заставляет его автоматически использовать «Рауни! Вперёд!». Пока Рауни на поле боя, Крит. урон Пусенкова и Рауни повышен на +40%." + e_text

static func _dotseva_sky_guardian_skills(eidolon: int) -> String:
	var e1 := " (E1: Получаемый Доцевой урон -15%)" if eidolon >= 1 else ""
	var e2 := " (E2: Урон Базовой атаки +(СКР * 0.25)%)" if eidolon >= 2 else ""
	var e4 := " (E4: Сопротивление эффектам цели +30%)" if eidolon >= 4 else ""
	var e6 := " (E6: Дух Памяти цели также получает статус «Вознесись, павшая звезда»)" if eidolon >= 6 else ""
	return "🕊 [color=#f97316]ДОЦЕВА • ХРАНИТЕЛЬ НЕБЕС[/color] • Огненный / Гармония (4★, Хранители небес)\n\n" + \
	"⚔ [b]Базовая атака [Одиночная атака]:[/b] Наносит 80%% СА огненного урона выбранному противнику (+1 ОН, +20 ЭН)%s.\n\n" % e2 + \
	"🔷 [b]Навык Q (1 ОН) [Усиление]:[/b] Доцева • Хранитель небес может использовать это умение только на Хранителях небес или их духах памяти. Продвигает действие выбранного Хранителя небес или его духа памяти на 50%% и увеличивает наносимый им урон на 50%% на 1 ход (+30 ЭН). Если у союзника есть призванный дух памяти, его действие также продвигается на 50%% (След 2).\n\n" + \
	"🔹 [b]Навык E (2 ОН) [Усиление]:[/b] Входит в состояние «Благословение Эмпирейцев» на 3 хода. Длительность уменьшается на 1 в начале каждого хода Доцевой. Пока Доцева в этом состоянии, сила атаки всех Хранителей небес повышается на 30%% от СА Доцевой + 100%s (+30 ЭН).\n\n" % e1 + \
	"✨ [b]Сверхспособность (140 энергии) [Усиление]:[/b] Накладывает на выбранного союзника статус «Вознесись, павшая звезда» на 2 хода: скорость цели +12%%%s. Если цель — Хранитель небес, её СА дополнительно повышается на 40%% от СА Доцевой + 180 и восстанавливается 1 ОН%s. Талант заливает 20 энергии союзнику с наименьшей энергией.\n\n" % [e4, e6] + \
	"💡 [b]Талант [Усиление]:[/b] За каждые 10 единиц своей скорости свыше базового значения (104), Доцева увеличивает своё восстановление энергии на 2%% (макс. +16%% ВЭ). При использовании Сверхспособности Доцева восстанавливает 20 энергии союзнику с наименьшим значением энергии.\n\n" + \
	"⚡ [b]Следы:[/b]\n" + \
	"  • След 1: Пока активно «Благословение Эмпирейцев», действия любых союзников и их духов памяти продвигают следующее действие Доцевой на 5%%.\n" + \
	"  • След 2: Если у продвинутого Навыком Q союзника есть призванный дух памяти, его действие также продвигается на 50%%.\n" + \
	"  • След 3: За каждого Хранителя небес (помимо Доцевой) в команде скорость Доцевой повышается на 5%%.\n\n" + \
	"🎯 [b]Техника (Поддержка):[/b] В начале боя увеличивает наносимый всеми Хранителями небес урон на 15%% на 2 хода."


static func _matvey_sky_guardian_skills(eidolon: int) -> String:
	var e1 := " (E1: «Тучи прочь» на любого союзника; при Хикари урон пати +30%)" if eidolon >= 1 else ""
	var e2 := " (E2: Игнор 30% всех сопротивлений, высвобождение 30% записанного урона чистым уроном)" if eidolon >= 2 else ""
	var e4 := " (E4: Крит. шанс Матвея и духов +30%)" if eidolon >= 4 else ""
	var e6 := " (E6: Заряд духов x2, продвижение всех союзников на 50%, постоянное «Выжигание»)" if eidolon >= 6 else ""
	return "🛡 [color=#38bdf8]МАТВЕЙ • ХРАНИТЕЛЬ НЕБЕС[/color] • Физический / Память (5★+, Хранители небес, Свечение)\n\n" + \
	"⚔ [b]Базовая атака [Одиночная атака]:[/b] Наносит 120%% СА физического урона выбранному врагу (+1 ОН, +20 ЭН).\n\n" + \
	"💥 [b]Навык Q (1 ОН) / Усиленный Навык Q (0 ОН) [Взрывная атака]:[/b] 200%% (усил. 350%%) СА цели и 100%% (усил. 120%%) СА двум соседним врагам (+30 ЭН).\n\n" + \
	"🕊 [b]Навык E (0 ОН) [Отскок]:[/b] Меняет формы духов памяти местами (Раймс <-> Хикари). Ход Матвея продолжается!\n\n" + \
	"✨ [b]Сверхспособность (190 энергии) [Усиление]:[/b] Первое применение: призывает Раймса и Хикари (Раймс активен, Хикари пассивен). Последующие: совместная атака 390%% СА цели и 180%% соседям. С Раймсом: групповая + 110%% СА всем. С Хикари: одиночная (урон перенаправлен в центр, 750%% СА) + Зона «Олимп» на 120 AV (статус «Призыв»: 10%% + 3.5%% за каждый предыдущий уровень чистым уроном).%s%s\n\n" % [e2, e6] + \
	"💡 [b]Талант [Усиление]:[/b] Весь физический урон разделяется на 2 атаки: 50%% физ. урон Матвея и 50%% урон пассивного духа (Раймс: квантовый, игнор 20%% защиты; Хикари: мнимый, игнор 10%% сопротивления). Пассивный Раймс наносит 70%% СА квант. урона при атаках команды. Пассивный Хикари даёт +14%% скорости всем союзникам и духам (если их скорость не фиксированная).%s%s\n\n" % [e1, e4] + \
	"⚡ [b]Следы:[/b]\n" + \
	"  • След 1: Умение «Тучи прочь» усиливает следующий Навык Q Матвея.\n" + \
	"  • След 2: Не накапливает удары Девы луны, но совершает совместную атаку (40%% физ., 20%% квант., 100%% мним.).\n" + \
	"  • След 3: В Зоне «Олимп» иммунитет к замедлению и CC. При активном Раймсе аггро +20%, получаемый урон -20%.\n\n" + \
	"🎯 [b]Техника (Атакующая):[/b] Наносит 160%% СА всем врагам и восстанавливает 20%% макс. энергии (38 ед.)."


static func _blot_skills() -> String:
	return "🖤 [b]Клякса[/b] (Обычный) — Уязвимости: Электрический, Мнимый\n\n" + \
	"🛡 [b]Нестабильная клякса[/b]: При < 2 ослаблениях получает на 20% меньше урона. При 3+ ослаблениях получает на 25% больше урона, а при гибели снимает 2 уровня «Неправильного синтеза» с босса Искажения.\n\n" + \
	"⚔ [b]Чернильный выпад[/b]: Наносит 100% СА Квантового урона цели (60% шанс «Запятнания»: -12% СА на 2 хода).\n" + \
	"💥 [b]Клякса разлома[/b]: Наносит 75% СА цели и 40% СА соседям. Если нет ослаблений, продвигает своё действие на 20%."

static func _distorted_mole_skills() -> String:
	return "🦔 [b]Искажённый крот[/b] (Обычный) — Уязвимости: Электрический, Огненный\n\n" + \
	"🛡 [b]Панцирь помех[/b]: После «Подкопа искажения» уходит «Под землёй» (-35% входящего урона). 3 наложения ослаблений выталкивают его на поверхность и накладывают «Дезориентацию» (+25% входящего урона на 2 хода).\n\n" + \
	"⚔ [b]Подкоп искажения[/b]: Наносит 95% СА Физического урона и уходит «Под землёй» на 2 хода.\n" + \
	"💥 [b]Выброс породы[/b]: Наносит 85% СА цели и 45% СА соседям (+20% урона, если был под землёй)."

static func _haette_town_bandit_skills() -> String:
	return "🔫 [b]Разбойник Хаэтте-таун[/b] (Элитный) — Уязвимости: Электрический, Мнимый, Квантовый\n\n" + \
	"🔥 [b]Кодекс улицы[/b]: Входит в «Браваду» (+25% СА, +20% СКР). При 3+ ослаблениях «Бравада» срывается и Разбойник получает «Панику» (+20% входящего урона, +45% от DoT и бонус-атак, -15% своего урона на 2 хода).\n\n" + \
	"⚔ [b]Грязный приём[/b]: Наносит 125% СА Огненного урона цели (75% шанс Горения).\n" + \
	"💥 [b]Рэкет Хаэтте-тауна[/b]: Наносит 100% СА цели и 55% СА соседям; восстанавливает «Браваду», если нет «Паники» и < 3 ослаблений.\n" + \
	"🔥 [b]Залп с переулка[/b]: Наносит 115% СА всем союзникам; под «Бравадой» сжигает 1 ОН отряда."

static func _distortion_boss_skills() -> String:
	return "🌀 [b]Искажение[/b] (Босс, 2 фазы) — Уязвимости: Мнимый, Электрический, Физический\n\n" + \
	"🧬 [b]Неправильный синтез (1 раз за фазу)[/b]: Накладывает щит (18% макс. ХП), 30 уровней снижения получаемого урона по щиту (по 2.5% за уровень = до -75%) и призывает до 2 Клякс. Каждое наложение ослабления снимает 1 уровень. При 0 уровнях щит лопается, нанося Искажению чистый урон в размере 20% от макс. ХП, откладывая его действие на 25% и накладывая «Разгерметизацию» (+25% входящего урона на 2 хода).\n\n" + \
	"⚡ [b]Резонанс сбоя[/b]: За каждое активное ослабление на Искажении (до 8) оно получает +4% входящего урона и теряет 3% СА. Пока активна любая союзная зона, DoT и бонус-атаки наносят Искажению на 25% больше урона, а наложение ослаблений дополнительно истощает 5 стойкости. Перед ходом Искажения активные DoT срабатывают дополнительно (30% эфф.) и снимают 1 уровень синтеза.\n\n" + \
	"⚔ [b]Фаза 1[/b]: «Неправильный синтез», «Разлом текстуры» (130% СА + задержка 15%), «Шум пустоты» (105%/60% СА), «Коллапс реальности» (155% СА всем; +25% под синтезом).\n" + \
	"🔥 [b]Фаза 2[/b]: «Неправильный синтез II», «Сингулярный сдвиг» (155% СА + задержка 20% и -15 ЭН), «Каскад помех» (125%/75% СА), «Абсолютный коллапс реальности» (185% СА всем + сжигание 1 ОН)."


static func _count_unit_debuffs_for_info(unit: CombatUnit) -> int:
	if unit == null:
		return 0
	var cnt := 0
	var st := unit.statuses
	if st != null:
		if st.suppression_stacks > 0: cnt += 1
		if not st.break_status.is_empty() and st.break_status_turns > 0: cnt += 1
		if st.entanglement_stacks > 0: cnt += 1
		if st.imaginary_chains_turns > 0: cnt += 1
		if st.imaginary_spd_debuff_turns > 0: cnt += 1
		if st.damage_taken_bonus > 0.0: cnt += 1
		if st.has_dark_seal: cnt += 1
		if st.atk_buff_percent < 0.0: cnt += 1
	for meta_k in [
		"bandit_panic_turns", "mole_disoriented_turns", "distortion_breached_turns",
		"blot_stain_turns", "sara_vuln_turns", "sara_eff_res_debuff_turns",
		"sara_cast_aside_past_turns", "mikhail_vision_of_end_turns",
		"naama_dot_vuln_turns", "naama_kiss_turns", "radiance_status_turns",
		"lenskaya_radiance_enemy_turns", "valramors_talent_turns",
		"def_reductions", "sicir_lead_storm_res_debuff"
	]:
		if unit.has_meta(meta_k):
			var v = unit.get_meta(meta_k)
			if v is int and v > 0: cnt += 1
			elif v is float and v > 0.0: cnt += 1
			elif v is Dictionary and not v.is_empty(): cnt += 1
			elif v is bool and v: cnt += 1
	return cnt


static func _light_thief_skills() -> String:
	return """[b]Похититель света (Обычный • Квантовый)[/b]
Уязвимости: Ветряной, Квантовый 

• [b]Пассивная — Кража сияния[/b]: Накапливает до 3 ур. «Украденного света» (+10% СА и -12% входящего урона от обычных героев за ур.). Атаки Духов Памяти наносят +25% урона, снимают 1 ур. и возвращают +8 ЭН всему отряду. При гибели возвращает +10 ЭН всем союзникам и Духам Памяти (+8% Насыщения против Вельзевул).
• [b]Затмение луча[/b]: Одиночный квантовый удар (105% СА), похищает 10 ЭН и получает +1 ур. «Украденного света».
• [b]Вспышка сумерек[/b]: Взрывной удар (80%/45% СА). При 2+ ур. «Украденного света» откладывает действие цели на 15%."""

static func _empyrean_mannequin_skills() -> String:
	return """[b]Робо-манекен Эмпирейцев (Обычный • Мнимый)[/b]
Уязвимости: Физический, Ветряной 

• [b]Пассивная — Эмпирейский протокол[/b]: Входит в защитную стойку (-30% урона от обычных героев). Атаки Духов Памяти игнорируют стойку, наносят +30% урона, дополнительно истощают 15 стойкости и отключают протокол. Пробитие уязвимости даёт +1 ОН и продвигает всех Духов Памяти на 20%.
• [b]Калибровочный выпад[/b]: Одиночный мнимый удар (100% СА) и повторная активация защитного протокола.
• [b]Резонансная волна[/b]: Групповой удар (75% СА по всем союзникам и Духам Памяти). При активном протоколе получает щит 10% макс. ХП."""

static func _tutorial_elite_skills() -> String:
	return """[b]Т.У.Т.О.Р.И.А.Л. (Элитный • Мнимый)[/b]
Уязвимости: Физический, Квантовый, Мнимый 

• [b]Пассивная — Модуль экзаменации[/b]: Стартует с 4 ур. «Учебного барьера» (-10% входящего урона за ур.). Каждый призыв или атака Духа Памяти снимает 1 ур. (атака также истощает +15 стойкости). На 0 ур. активируется «Экзамен сдан» на 2 хода: +35% входящего урона (+50% от Духов Памяти), -15% СА, задержка хода на 30%, исцеление 15% ХП и +15 ЭН всей команде. При активной союзной зоне получает +20% урона и -15% СА.
• [b]Урок 1: Проверка строя[/b]: Взрывная атака (115%/60% СА), накладывает «Незачёт» (+12% входящего урона на 2 х.; снимается исцелением, Духи Памяти невосприимчивы).
• [b]Урок 2: Контрольный срез[/b]: Групповая атака (95% СА) и вытягивание 8% макс. ХП у незащищённых щитом героев.
• [b]Урок 3: Итоговая аттестация[/b]: Мощный групповой удар (135% СА); каждый живой Дух Памяти на поле снижает урон на 15% (до -45%)."""

static func _beelzebub_devourer_skills() -> String:
	return """[b]Вельзевул • Пожиратель Света (Недельный Босс • 3 Фазы • Квантовый)[/b]
Уязвимости: Ветряной, Квантовый, Физический | Базовая скорость: 140 | ХП по фазам: 1 : 1 : 2.
Музыка: Фаза 1 — Hourglass (ENMY); Фаза 2 и 3 — Nuit blanche (Iñigo Montoya).

[b]— ФАЗА 1 —[/b]
• [b]Укус Тьмы[/b]: Одиночный удар (135% СА).
• [b]Волна Затмения[/b]: Групповой удар по всем союзникам и Духам Памяти (95% СА).
• [b]Особая атака 1 — Ливень Пожирателя [Отскок][/b]: Выпускает 8 мощных снарядов. В первую очередь направляются на Духов Памяти и наносят им на 50% меньше урона.
• [b]Особая атака 2 — Голодная Мгла [Взрывная][/b]: Наносит урон цели и 2 соседям (-50% по соседям) с базовым шансом 90% наложить «Голодание» (1 х.). Союзник в «Голодании» принудительно бьёт случайного союзника (приоритет: свой Дух Памяти) базовой атакой (-70% урона, с эффектом особой базовой атаки). Духи Памяти невосприимчивы к «Голоданию».

[b]— ФАЗА 2 (Шкала «Насыщения») —[/b]
• [b]Пассивная — Шкала «Насыщения»[/b]: Каждое действие Вельзевул снижает Насыщение на 12%, каждые 20 индексов действия — на 5%. Действие Девы луны повышает Насыщение на 20%, пробитие уязвимости — на +15%, а Сверхспособность союзников НЕ пути Памяти — на +5%. При падении до 0% пасть захлопывается — мгновенное поражение!
• [b]Помощь — Молитва Девы луны (открывается со 2 фазы, 16 зарядов «Желания»)[/b]: +1 заряд за призыв Духа Памяти, действие Духа Памяти или пробитие уязвимости; +2 заряда за действие Вельзевул • Пожирателя Света. При активации: +60% Насыщения, 4 удара по всем врагам (10% общей СА + 3% общего макс. ХП всех союзников и Духов Памяти), продвижение всех Духов Памяти на 100% и остальных союзников на 40%!
• [b]Поглощение Горизонта[/b]: Групповая атака (110% СА).
• [b]Клык Бездны[/b]: Взрывная атака (155% по цели, 75% по 2 соседям).
• [b]Особая атака 1 — Голодная Мгла[/b]: Взрывная атака со статусом «Голодание».
• [b]Особая атака 2 — Жертвоприношение Чревоугодию[/b]: Игрок обязан выбрать союзника (или Духа Памяти), который мгновенно получит 666 666 огненного урона.

[b]— ФАЗА 3 (2× ХП и Помощь «Молитва Девы луны») —[/b]
• [b]Помощь — Молитва Девы луны (16 зарядов «Желания»)[/b]: +1 заряд за призыв Духа Памяти, действие Духа Памяти или пробитие уязвимости; +2 заряда за действие Вельзевул • Пожирателя Света. При активации: +60% Насыщения, 4 удара по всем врагам (10% общей СА + 3% общего макс. ХП всех союзников и Духов Памяти), продвижение всех Духов Памяти на 100% и остальных союзников на 40%!
• [b]Мрак Пожирателя[/b] (Групповая, 120% СА) и [b]Рассечение Света[/b] (Взрывная, 160%/80% СА).
• [b]Особая атака 1 — Проклятие ненасытности[/b]: Накладывает НЕСНИМАЕМОЕ ослабление на 1 х. Использование Навыка E под проклятием вызывает контратаку Вельзевул по всему отряду!
• [b]Особая атака 2 — Жертвоприношение Чревоугодию[/b]: Выбор жертвы на 666 666 огненного урона.
• [b]Сверхспособность — Пир Затмения[/b]: Колоссальный урон делится между всеми живыми союзниками и Духами Памяти, снижает Насыщение на 28%, затем следующее действие Вельзевул откладывается на 30%."""


static func _jeff_greed_boss_skills() -> String:
	return """[b]Джефф • Носитель Алчности (Босс • 2 Фазы • Огненный • Стойкость 300)[/b]
Уязвимости: Мнимый, Электрический, Физический 

• [b]Главная механика — Общая шкала HP[/b]: Джефф сражается вместе с Бандой Джеффа (Красотка, Громила и 2 Солиста). Все 5 существ разделяют единый запас HP — любой урон по любому участнику уменьшает общее здоровье всей группы!
• [b]Два состояния — «Возбуждение» и «Ласки»[/b]:
  — [b]Возбуждение (Опасное)[/b]: использует атакующие огненные умения. Получение атак (1 удар в Фазе 1, 2 удара в Фазе 2) или пробитие уязвимости переводит Джеффа в «Ласки». Повторные удары в «Ласках» НЕ переводят обратно в «Возбуждение»!
  — [b]Ласки (Полезное)[/b]: применяет поддерживающее умение и затем возвращается в «Возбуждение».
• [b]Умение 1 [Возбуждение] — Пламя ненасытной сцены[/b]: 200% СА огненного урона всем целям, восстанавливает поражённым союзникам +20 ЭН, высокий шанс наложить «Горение» (50% СА на 3 х., до 3 стаков). Во 2-й фазе усиливает урон банды (+10% за стак).
• [b]Умение 3 [Возбуждение] — Жгучий антракт[/b]: 180% СА одной цели и 150% СА соседним целям (+10 ЭН поражённым), высокий шанс наложить «Горение».
• [b]Умение 4 [Ласки] — Щедрый гонорар[/b]: Повышает СА всех ваших союзников на +20% на 2 хода (складывается до 2 раз) и восстанавливает +10 ЭН.
• [b]Умение 2 [Ласки] — Веселье за кулисами[/b]: Восстанавливает +5 ЭН отряду, переводит себя и 1 случайного участника Банды в «Возбуждение» с усилением «Веселье за кулисами» (+25% урона, +1 удар до переключения на 2 х.).
• [b]Талант — Вязкий ритм[/b]: Атаки с базовым шансом 50% накладывают «Замедление» (-20% СКР на 2 х.).
• [b]Фаза 2 — Выпускной ужин («🎵 Припев»)[/b]: На шкале действий появляется событие «Припев». Достигнув 0 ИД, оно снимает пробитие и контроль со всей Банды, переводит всех в «Возбуждение» и обрушивает групповую атаку «Рваные ноты». Каждое пробитие уязвимости любого члена Банды задерживает «Припев» на 25%!"""

static func _jeff_gang_beauty_skills() -> String:
	return """[b]Красотка (Банда Джеффа) (Мнимый • Стойкость 60)[/b]
Уязвимости: Мнимый, Электрический, Физический | Общая шкала HP с Джеффом | Порог переключения: 1 удар.

• [b]В состоянии «Ласки» — Приглашение на танец[/b]: Продвигает действия всех ваших союзников и Духов Памяти на 50%, затем переходит в «Возбуждение».
• [b]В состоянии «Возбуждение» — Ритм кулис[/b]: Продвигает действия всех участников Банды Джеффа на 50%.
• [b]Пассивная[/b]: Получение атаки в «Возбуждении» переводит в «Ласки»."""

static func _jeff_gang_bruiser_skills() -> String:
	return """[b]Громила (Банда Джеффа) (Физический • Стойкость 60)[/b]
Уязвимости: Мнимый, Электрический, Физический | Общая шкала HP с Джеффом | Порог переключения: 2 удара.

• [b]В состоянии «Ласки» — Контрабандный запас[/b]: Восстанавливает вашей команде +2 очка навыков (ОН), затем переходит в «Возбуждение».
• [b]В состоянии «Возбуждение» — Рэкет зала[/b]: Отнимает 2 очка навыков у команды игрока и наносит физический урон (115% СА) одной цели.
• [b]Пассивная[/b]: После 2 полученных атак в «Возбуждении» переходит в «Ласки» и дополнительно снижает стойкость Джеффа на 15 ед.!"""

static func _jeff_gang_soloist_skills() -> String:
	return """[b]Солист (Банда Джеффа) (Квантовый • Стойкость 60)[/b]
Уязвимости: Мнимый, Электрический, Физический | Общая шкала HP с Джеффом | Порог переключения: 1 удар.

• [b]В состоянии «Ласки» — Соло вдохновения[/b]: Восстанавливает +60 ед. энергии одному вашему союзнику, затем переходит в «Возбуждение».
• [b]В состоянии «Возбуждение» — Диссонанс купола[/b]: Наносит квантовый урон всем целям (90% СА) и уменьшает их энергию на 40 ед.
• [b]Пассивная[/b]: Получение атаки в «Возбуждении» переводит в «Ласки»."""

static func _jeff_chorus_event_skills() -> String:
	return """[b]🎵 Припев (Событие 2-й фазы Банды Джеффа • СКР 80)[/b]
• При достижении 0 ИД снимает пробитие уязвимости и эффекты контроля со всех существ Банды Джеффа, переводит всех в «Возбуждение» и выполняет групповую атаку «Рваные ноты» (огненный + квантовый урон всем целям, -25 ЭН, -1 ОН, шанс Горения и Замедления, +10% урона банды).
• [b]Контригра[/b]: Каждое пробитие уязвимости любого члена Банды Джеффа задерживает действие «Припева» на 25%!"""

static func _wrong_survivor_skills() -> String:
	return """[b]Неправильный — Выживший Хаэтте-таун, поражённый Антиматерией (Обычный • Физический • Стойкость 60)[/b]
Уязвимости: Электрический, Физический 

• [b]Пассивная — Корка Антиматерии и Цепной распад[/b]: Пока стойкость не пробита, получает на 25% меньше прямого урона. При пробитии уязвимости взрывается по соседним врагам (-15 стойкости и 8% макс. ХП чистого урона), восстанавливает атакующему +10 ЭН и получает +35% урона Пробития/Суперпробития до восстановления стойкости.
• [b]Искажённый выпад[/b]: Одиночный физический удар (125% СА) и самобафф «Судорога Антиматерии» (+15% СА на 2 х.).
• [b]Осколочный всплеск Антиматерии[/b]: Взрывная атака (110%/75% СА) и вытягивание 8 ед. энергии у главной цели."""

static func _corrupted_light_devourer_skills() -> String:
	return """[b]Ԥ0җӥ₽а̄ҭєӆb С̄вӗҭӑ¿ (Элитный • Квантовый • Стойкость 160)[/b]
Уязвимости: Мнимый, Электрический, Физический 

• [b]Пассивная — Сбоящая оболочка света[/b]: Начинает с 4 стаками «Глитч-панциря» (-10% прямого урона за ур.). Каждая атака, снижающая стойкость, сбивает 1 стак и даёт атакующему +6 ЭН.
• [b]Пробитие — Коллапс битого кода[/b]: Сжигает все стаки «Глитч-панциря», дополнительно задерживает ход на 25%, повышает получаемый урон Пробития и Суперпробития на +45% и выпускает разряд по всем остальным врагам (-15 стойкости и 8% ХП)!
• [b]Битый луч[/b]: Одиночная квантовая атака (155% СА) с шансом 70% снизить СКР цели на 15% на 2 х.
• [b]Разрыв спектра[/b]: Взрывная атака (140%/100% СА, -15 ЭН главной цели) и зарядка «Короткого замыкания».
• [b]Короткое замыкание пустоты[/b]: Мощный групповой квантовый импульс по всем союзникам (160% СА + 12% за каждый активный стак Глитч-панциря)."""

static func _empyrean_soldier_skills() -> String:
	return """[b]Солдат Эмпирейцев (Обычный • Мнимый • Стойкость 60)[/b]
Уязвимости: Ветряной, Электрический
Тактика: Пробитие (Мусиенко • Пожиратель света)

• [b]Особенность — Осколочный резонанс Эмпирейцев[/b]: При пробитии его уязвимости соседние противники получают 1/3 от полученного солдатом урона пробития.
• [b]Копьё Эмпирейцев[/b]: Одиночный удар (125% СА).
• [b]Сомкнутый строй[/b]: Взрывная атака (105% СА цели и 70% СА соседям)."""

static func _marco_empyrean_berserker_skills() -> String:
	return """[b]Марко • Берсерк Эмпирейцев (Элитный • Огненный • Стойкость 150)[/b]
Уязвимости: Ветряной, Квантовый, Электрический
Тактика: Пробитие (Мусиенко • Пожиратель света)

• [b]Особенность — Шквал проклятий Берсерка[/b]: Каждая атака Марко накладывает 2–3 разных дебаффа сразу (очищения по 1 эффекту недостаточно). Пробивайте его уязвимость, чтобы срывать цикл проклятий («Раскол Берсерка»: +25% получаемого урона Пробития и Суперпробития на 2 х.), и используйте Сопротивление эффектам.
• [b]Рваный натиск[/b]: Взрывная огненная атака (130% / 85% СА), накладывает Горение, срез ЗАЩ (-20%) и срез СА (-15%) на 2 х.
• [b]Клеймо безумия[/b]: Групповая атака (105% СА), накладывает Кровотечение, Замедление (-18%) и Уязвимость (+18% получаемого урона) на 2 х.
• [b]Ярость Эмпирейцев[/b]: Одиночный удар (175% СА + 15% за каждый дебафф Марко на цели), накладывает Горение, срез ЗАЩ (-25%) и шанс Оглушения (пропуск хода)."""
