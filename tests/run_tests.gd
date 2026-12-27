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
	_test_dodge()
	_test_enemy_warns_before_hitting()
	_test_dodge_beats_lunge()
	_test_sidestep_beats_lunge()
	_test_only_combos_interrupt()
	_test_knockback()
	_test_hit_freeze()
	_test_popups()
	_test_intro_attack_lesson()
	_test_intro_dodge_lesson()
	_test_intro_clears()
	_test_swap_cooldown()
	_test_combo_cooldown()
	_test_rooms_get_tougher()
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


## One enemy beside the player, ready to attack.
func _battle_with_attacker() -> Battle:
	var battle: Battle = _battle_with_one_enemy()
	battle.enemies[0].position = battle.position + Vector2(60, 0)
	battle.enemies[0].attack_wait = 0.0
	return battle


func _run(battle: Battle, seconds: float, move: Vector2 = Vector2.ZERO) -> void:
	for i: int in roundi(seconds * 60.0):
		battle.update(1.0 / 60.0, move)


func _run_until_lunge(battle: Battle) -> void:
	for i: int in 60:
		if battle.enemies[0].lunge_time > 0.0:
			return
		battle.update(1.0 / 60.0, Vector2.ZERO)
	_check(false, "a nearby enemy lunges within a second")


func _test_dodge() -> void:
	var battle: Battle = _battle_with_one_enemy()
	battle.enemies[0].position = Battle.ARENA.end
	var start: Vector2 = battle.position
	_check(battle.dodge(Vector2.DOWN), "dodge starts")
	_check(not battle.dodge(), "dodge has a cooldown")
	_check(battle.attack() == 0 and battle.attack_wait == 0.0, "no attack during the dash")
	_run(battle, 0.3)
	var expected: float = Battle.DODGE_SPEED * Battle.DODGE_TIME
	_check(absf(battle.position.y - start.y - expected) < 1.0, "dodge covers its full distance")
	_check(battle.invulnerable_time == 0.0, "invulnerability ends")
	_run(battle, Battle.DODGE_COOLDOWN)
	_check(battle.dodge(), "dodge comes back")


func _test_enemy_warns_before_hitting() -> void:
	var battle: Battle = _battle_with_attacker()
	_run(battle, Battle.ENEMY_WINDUP - 0.1)
	_check(battle.enemies[0].windup_time > 0.0, "enemy winds up first")
	_check(battle.health[0] == Battle.MAX_HEALTH, "no damage during the wind-up")
	_run(battle, 0.4)
	_check(battle.health[0] == Battle.MAX_HEALTH - Battle.ENEMY_DAMAGE, "standing still gets hit once")


func _test_dodge_beats_lunge() -> void:
	var battle: Battle = _battle_with_attacker()
	_run_until_lunge(battle)
	# Straight through the enemy, so only invulnerability can save the player.
	battle.dodge(Vector2.RIGHT)
	_run(battle, 0.4)
	_check(battle.health[0] == Battle.MAX_HEALTH, "a timed dodge avoids the lunge")


func _test_sidestep_beats_lunge() -> void:
	var battle: Battle = _battle_with_attacker()
	_run_until_lunge(battle)
	battle.position += Vector2(0, 60)
	_run(battle, 0.3)
	_check(battle.health[0] == Battle.MAX_HEALTH, "the lunge does not follow the player")


func _test_only_combos_interrupt() -> void:
	var battle: Battle = _battle_with_attacker()
	_run(battle, 0.1)
	battle.attack()
	_check(battle.enemies[0].windup_time > 0.0, "a plain hit does not stop a wind-up")
	battle.swap(1)
	battle.attack_wait = 0.0
	battle.attack()
	_check(battle.enemies[0].windup_time == 0.0, "a combo stops a wind-up")
	_run(battle, 0.4)
	_check(battle.health[1] == Battle.MAX_HEALTH, "the stopped attack never lands")


func _test_knockback() -> void:
	var battle: Battle = _battle_with_attacker()
	battle.enemies[0].attack_wait = 5.0
	var start: float = battle.enemies[0].position.x
	battle.attack()
	_run(battle, 0.12)
	var plain: float = battle.enemies[0].position.x - start
	_check(plain > 0.0, "a hit pushes the enemy away")
	start = battle.enemies[0].position.x
	battle.swap(1)
	battle.attack_wait = 0.0
	battle.attack()
	_run(battle, 0.3)
	_check(battle.enemies[0].position.x - start > plain * 3.0, "a combo pushes much further")


func _test_hit_freeze() -> void:
	var battle: Battle = _battle_with_one_enemy()
	battle.attack()
	var start: Vector2 = battle.position
	battle.update(1.0 / 60.0, Vector2.RIGHT)
	_check(battle.position == start, "a landed hit freezes the fight")
	_run(battle, 0.1, Vector2.RIGHT)
	_check(battle.position.x > start.x, "the freeze ends")


func _test_popups() -> void:
	var battle: Battle = _battle_with_one_enemy()
	battle.attack()
	_check(battle.popups.size() == 1 and battle.popups[0].text == "12", "a hit shows its damage")
	battle.attack_wait = 0.0
	battle.attack()
	_check(absf(battle.popups[1].position.y - battle.popups[0].position.y) >= 18.0, "numbers do not overlap")
	_run(battle, Battle.POPUP_TIME + 0.1)
	_check(battle.popups.is_empty(), "damage numbers disappear")


func _intro() -> Battle:
	return Battle.new([Rules.Affinity.EMBER], true)


## Defeats the first intro enemy, which wakes the other two.
func _intro_second_wave() -> Battle:
	var battle: Battle = _intro()
	battle.enemies[0].health = 1.0
	battle.position = battle.enemies[0].position
	battle.attack()
	return battle


func _test_intro_attack_lesson() -> void:
	var battle: Battle = _intro()
	_check(battle.team.size() == 1 and battle.enemies.size() == 3, "intro is one fighter against three enemies")
	_check(battle.lesson == Battle.Lesson.ATTACK, "attacking is taught first")
	battle.position = battle.enemies[1].position
	_check(battle.attack() == 0, "an enemy still rising cannot be hit")
	battle.position = battle.enemies[0].position + Vector2(50, 0)
	_run(battle, 4.0)
	_check(battle.health[0] == Battle.MAX_HEALTH, "nothing attacks during the first lesson")


func _test_intro_dodge_lesson() -> void:
	var battle: Battle = _intro_second_wave()
	_check(battle.enemies.size() == 2 and not battle.enemies[0].waiting, "the other two wake up")
	_check(battle.lesson == Battle.Lesson.DODGE, "dodging is taught second")
	battle.dodge()
	_check(battle.lesson == Battle.Lesson.DODGE, "a dodge with nothing to avoid does not count")
	battle.dodge_wait = 0.0
	battle.enemies[0].windup_time = 0.1
	battle.dodge()
	_check(battle.lesson == Battle.Lesson.NONE, "dodging an attack finishes the lesson")


func _test_intro_clears() -> void:
	var battle: Battle = _intro_second_wave()
	for enemy: Battle.Enemy in battle.enemies:
		enemy.health = 0.0
	_run(battle, 0.2)
	_check(battle.cleared and battle.enemies.is_empty(), "the intro ends instead of starting a new room")


func _test_swap_cooldown() -> void:
	var battle: Battle = _battle_with_one_enemy()
	battle.enemies[0].position = Battle.ARENA.end
	battle.swap(1)
	_check(not battle.swap(2), "swapping has a cooldown")
	_run(battle, Battle.SWAP_COOLDOWN + 0.1)
	_check(battle.active == 1, "a swap pressed far too early is ignored")
	battle.swap(2)
	_run(battle, Battle.SWAP_COOLDOWN - Battle.SWAP_BUFFER + 0.1)
	battle.swap(3)
	_check(battle.active == 2, "a slightly early swap waits")
	_run(battle, Battle.SWAP_BUFFER)
	_check(battle.active == 3, "a slightly early swap then happens")


func _test_combo_cooldown() -> void:
	var battle: Battle = _battle_with_one_enemy()
	for fighter: int in [0, 1, 0, 1]:
		battle.last_combo = ""
		battle.swap_wait = 0.0
		battle.swap(fighter)
		battle.attack_wait = 0.0
		battle.attack()
	_check(battle.last_combo == "", "the same combo cannot repeat until it recharges")


func _test_rooms_get_tougher() -> void:
	var battle: Battle = Battle.new()
	var first: float = battle.enemies[0].health
	battle.spawn_room()
	_check(battle.enemies[0].health > first, "enemies get tougher every room")
