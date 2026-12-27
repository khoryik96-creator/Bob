extends SceneTree
## Run with: godot --headless --path . --script res://tests/run_tests.gd

const Battle = preload("res://scripts/battle.gd")
const Rules = preload("res://scripts/combat_rules.gd")

var failures: int = 0


func _initialize() -> void:
	_test_combo_table()
	_test_team_bonus()
	_test_swap_combo()
	_test_same_fighter_no_combo()
	_test_defeat_and_next_room()
	if failures == 0:
		print("ALL TESTS PASSED")
	quit(mini(failures, 1))


func _check(passed: bool, what: String) -> void:
	if not passed:
		failures += 1
		printerr("FAIL: " + what)


func _battle_with_one_enemy() -> Battle:
	var battle: Battle = Battle.new()
	var enemy: Battle.Enemy = battle.enemies[0]
	enemy.position = battle.position
	enemy.health = 1000.0
	battle.enemies.clear()
	battle.enemies.append(enemy)
	return battle


func _test_combo_table() -> void:
	var seen: Dictionary = {}
	for first: int in 4:
		for second: int in 4:
			var combo: String = Rules.combo_for(first, second)
			_check(combo == Rules.combo_for(second, first), "combo order must not matter")
			_check((combo == "") == (first == second), "only different affinities combine")
			if combo != "":
				seen[combo] = true
	_check(seen.size() == 6, "six pairs, six combos")


func _test_team_bonus() -> void:
	_check(Rules.team_bonus([0, 1, 2, 3])["combo_power"] == 1.5, "four different")
	_check(Rules.team_bonus([0, 0, 1, 1])["fast_combo"] == "Steam Veil", "two and two")
	var power: Array = Rules.team_bonus([2, 2, 2, 1])["attack_power"]
	_check(power[2] > 1.0 and power[1] == 1.0, "three the same")


func _test_swap_combo() -> void:
	var battle: Battle = _battle_with_one_enemy()
	_check(battle.attack() == 1, "attack hits an enemy in range")
	_check(battle.swap(1), "swap to a living fighter")
	battle.attack_wait = 0.0
	battle.attack()
	_check(battle.last_combo == "Steam Veil", "Ember then Tide gives Steam Veil")
	_check(battle.veil_time > 0.0, "Steam Veil is active")


func _test_same_fighter_no_combo() -> void:
	var battle: Battle = _battle_with_one_enemy()
	battle.attack()
	battle.attack_wait = 0.0
	battle.attack()
	_check(battle.last_combo == "", "one affinity never combos with itself")


func _test_defeat_and_next_room() -> void:
	var battle: Battle = _battle_with_one_enemy()
	battle.damage_active(Battle.MAX_HEALTH)
	_check(battle.active == 1, "a fallen fighter hands over to the next one")
	_check(not battle.swap(0), "cannot swap to a fallen fighter")
	battle.enemies[0].health = 1.0
	battle.attack()
	_check(battle.room == 2 and not battle.enemies.is_empty(), "clearing a room starts the next")
