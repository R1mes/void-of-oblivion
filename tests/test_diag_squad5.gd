extends Node

const BattleManager = preload("res://scripts/combat/battle_manager.gd")
const KaoriSkyGuardianAbilities = preload("res://scripts/characters/kaori_sky_guardian.gd")
const MarinaSkyGuardianAbilities = preload("res://scripts/characters/marina_sky_guardian.gd")
const PusenkovSkyGuardianAbilities = preload("res://scripts/characters/pusenkov_sky_guardian.gd")
const LenskayaSkyGuardianAbilities = preload("res://scripts/characters/lenskaya_sky_guardian.gd")

func _ready() -> void:
	Engine.time_scale = 100.0
	TeamConfig.reset()
	TeamConfig.is_test_mode_battle = true
	TeamConfig.battle_mode = "test_env"
	TeamConfig.test_submode = "boss"
	TeamConfig.test_boss_hp = 10000000.0
	TeamConfig.enemy_members = [{"id": "test_boss", "hp": 10000000.0, "def": 1200.0}]

	var team := [
		{"id": "kaori_sky_guardian", "eidolon": 0},
		{"id": "lenskaya_sky_guardian", "eidolon": 0},
		{"id": "marina_sky_guardian", "eidolon": 0},
		{"id": "pusenkov_sky_guardian", "eidolon": 0}
	]

	var bm := BattleManager.new()
	add_child(bm)
	bm.turn_started.connect(func(unit: CombatUnit):
		print("TURN_STARTED: ", unit.id, " is_ally=", unit.is_ally, " waiting_for_player=", bm._waiting_for_player)
	)

	seed(133742)
	bm.start_battle(team, team[0].id)

	var turns := 0
	for step in range(100):
		await get_tree().process_frame
		if bm.can_player_act():
			var u := bm.current_unit
			if u != null:
				turns += 1
				print("Turn %d: acting with %s (SP: %d)" % [turns, u.id, bm.skill_points])
				bm.player_basic_attack(bm.enemies[0])
				if turns >= 20:
					break

	print("Finished diag with turns=", turns)
	get_tree().quit(0)
