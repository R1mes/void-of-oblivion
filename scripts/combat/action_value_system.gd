class_name ActionValueSystem
extends RefCounted

static func get_next_actor(units: Array) -> Dictionary:
	var living: Array[CombatUnit] = []
	for u in units:
		if u is CombatUnit and u.is_alive():
			living.append(u)
	if living.is_empty():
		return {"unit": null, "tick": 0.0}

	var min_av := INF
	for unit in living:
		min_av = minf(min_av, unit.action_value)

	for unit in living:
		unit.action_value -= min_av

	var next_unit: CombatUnit = null
	var lowest := INF
	for unit in living:
		if unit.action_value < lowest:
			lowest = unit.action_value
			next_unit = unit
	return {"unit": next_unit, "tick": min_av}

static func preview_turn_order(units: Array, count: int = 8) -> Array:
	var living: Array[CombatUnit] = []
	for u in units:
		if u is CombatUnit and u.is_alive():
			if not living.has(u):
				living.append(u)

	living.sort_custom(func(a: CombatUnit, b: CombatUnit) -> bool:
		if absf(a.action_value - b.action_value) < 0.001:
			if a.is_ally != b.is_ally:
				return a.is_ally
		return a.action_value < b.action_value
	)

	return living.slice(0, count)
