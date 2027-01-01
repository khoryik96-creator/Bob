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
	_test_fallen_fighter()
	_test_attack_reach()
	_test_attack_string()
	_test_heavy()
	_test_juggle()
	_test_knocked_down()
	_test_brute_shrugs_off_heavy()
	_test_jump()
	_test_jump_beats_lunge()
	_test_hurt_invulnerable()
	_test_gang_locks_screen()
	_test_gangs_walk_in()
	_test_enemies_stay_on_screen()
	_test_far_enemies_run()
	_test_stage_clears()
	_test_attackers_take_turns()
	_test_enemies_spread_out()
	_test_pickups()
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
	_test_gangs_get_tougher()
	if failures == 0:
		print("ALL TESTS PASSED")
	quit(mini(failures, 1))


func _check(passed: bool, what: String) -> void:
	if not passed:
		failures += 1
		printerr("FAIL: " + what)


func _battle_with_one_enemy() -> Battle:
	var battle: Battle = Battle.new()
	_add_enemy(battle, Vector2.ZERO)
	return battle


func _add_enemy(battle: Battle, offset: Vector2, kind: Battle.Kind = Battle.Kind.GRUNT) -> Battle.Enemy:
	var enemy: Battle.Enemy = Battle.Enemy.new()
	enemy.kind = kind
	enemy.position = battle.position + offset
	enemy.health = 1000.0
	battle.enemies.append(enemy)
	return enemy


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


func _test_fallen_fighter() -> void:
	var battle: Battle = _battle_with_one_enemy()
	battle.damage_active(Battle.MAX_HEALTH)
	_check(battle.active == 1, "a fallen fighter hands over to the next one")
	_check(not battle.swap(0), "cannot swap to a fallen fighter")


func _test_attack_reach() -> void:
	for spot: Array in [
		[Vector2(80, 0), 1, "in front"],
		[Vector2(-80, 0), 0, "behind"],
		[Vector2(150, 0), 0, "too far"],
		[Vector2(60, 60), 0, "at another depth"],
	]:
		var battle: Battle = Battle.new()
		_add_enemy(battle, spot[0])
		_check(battle.attack() == spot[1], "attack reach: " + str(spot[2]))
	var turned: Battle = Battle.new()
	_add_enemy(turned, Vector2(-80, 0))
	turned.update(1.0 / 60.0, Vector2.LEFT)
	_check(turned.attack() == 1, "turning round points the attack the other way")


func _test_attack_string() -> void:
	var battle: Battle = _battle_with_one_enemy()
	for hit: int in 3:
		_check(not battle.enemies[0].is_airborne(), "the first two hits leave the enemy standing")
		battle.attack_wait = 0.0
		battle.attack()
	_check(battle.enemies[0].is_airborne(), "the third hit throws the enemy")
	var slow: Battle = _battle_with_one_enemy()
	slow.enemies[0].attack_wait = 99.0
	for hit: int in 3:
		slow.attack()
		_run(slow, Battle.STRING_WINDOW + 0.1)
	_check(slow.string_step == 1, "waiting too long starts the three hits again")


func _test_heavy() -> void:
	var battle: Battle = _battle_with_one_enemy()
	battle.enemies[0].attack_wait = 99.0
	_check(battle.heavy() and battle.enemies[0].health == 1000.0, "a heavy hit is slow to start")
	_check(battle.attack() == 0, "no light attack during a heavy one")
	_run(battle, Battle.HEAVY_STARTUP + 0.1)
	_check(battle.enemies[0].health < 1000.0 and battle.enemies[0].is_airborne(), "then it throws the enemy up")
	var hurt: Battle = _battle_with_one_enemy()
	hurt.enemies[0].attack_wait = 99.0
	hurt.heavy()
	hurt.damage_active(1.0)
	_run(hurt, Battle.HEAVY_STARTUP + 0.1)
	_check(hurt.enemies[0].health == 1000.0, "getting hit cancels a heavy attack")


func _test_juggle() -> void:
	var battle: Battle = _battle_with_one_enemy()
	var enemy: Battle.Enemy = battle.enemies[0]
	enemy.height = 40.0
	enemy.rise = -100.0
	battle.attack()
	_check(enemy.rise > 0.0, "hitting a falling enemy keeps it up")
	enemy.juggles = Battle.JUGGLE_LIMIT
	enemy.rise = -100.0
	battle.attack_wait = 0.0
	battle.attack()
	_check(enemy.rise < 0.0, "but not for ever")


func _test_knocked_down() -> void:
	var battle: Battle = _battle_with_one_enemy()
	var enemy: Battle.Enemy = battle.enemies[0]
	enemy.height = 1.0
	enemy.rise = -100.0
	battle.update(1.0 / 60.0, Vector2.ZERO)
	_check(enemy.down_time > 0.0 and battle.attack() == 0, "an enemy on its back cannot be hit")
	_run(battle, Battle.DOWN_TIME + 0.1)
	_check(enemy.can_be_hit(), "then it gets up")


func _test_brute_shrugs_off_heavy() -> void:
	var battle: Battle = Battle.new()
	var brute: Battle.Enemy = _add_enemy(battle, Vector2(60, 0), Battle.Kind.BRUTE)
	brute.windup_time = 0.4
	battle.heavy()
	_run(battle, Battle.HEAVY_STARTUP + 0.05)
	_check(brute.health < 1000.0 and not brute.is_airborne(), "a heavy hit hurts a brute but does not throw it")
	_check(brute.windup_time > 0.0, "and does not stop its attack")
	battle.swap(1)
	battle.attack_wait = 0.0
	battle.attack()
	_check(brute.windup_time == 0.0, "a combo does")


func _test_jump() -> void:
	var battle: Battle = _battle_with_one_enemy()
	battle.enemies[0].attack_wait = 99.0
	_check(battle.jump() and not battle.jump(), "no second jump in the air")
	_run(battle, 0.3)
	_check(battle.height > Battle.JUMP_CLEARS, "jumping leaves the ground")
	_check(not battle.dodge() and not battle.heavy(), "no dodge or heavy attack in the air")
	_check(battle.attack() == 1, "a light attack works in the air")
	_run(battle, 0.8)
	_check(battle.height == 0.0 and battle.jump(), "landing makes the next jump possible")


func _test_jump_beats_lunge() -> void:
	var battle: Battle = _battle_with_attacker()
	_run(battle, Battle.ENEMY_WINDUP - 0.15)
	battle.jump()
	_run(battle, 0.4)
	_check(battle.health[0] == Battle.MAX_HEALTH, "a timed jump clears the lunge")


func _test_hurt_invulnerable() -> void:
	var battle: Battle = _battle_with_one_enemy()
	battle.damage_active(1.0)
	_check(battle.invulnerable_time > 0.0, "a moment of safety after getting hit")


func _walk_to_gang(battle: Battle) -> void:
	for i: int in 1200:
		if not battle.enemies.is_empty():
			return
		battle.update(1.0 / 60.0, Vector2.RIGHT)
	_check(false, "walking right leads to the next gang")


func _beat_gang(battle: Battle) -> void:
	for enemy: Battle.Enemy in battle.enemies:
		enemy.health = 0.0
	battle.update(1.0 / 60.0, Vector2.ZERO)


func _test_gang_locks_screen() -> void:
	var battle: Battle = Battle.new()
	_check(battle.can_go_on(), "the stage starts with a walk")
	_walk_to_gang(battle)
	var locked: float = battle.camera_x
	_check(locked == Battle.GANGS[0]["at"] and not battle.can_go_on(), "a gang stops the screen")
	for enemy: Battle.Enemy in battle.enemies:
		enemy.attack_wait = 99.0
	_run(battle, 3.0, Vector2.RIGHT)
	_check(battle.camera_x == locked, "the screen stays put during the fight")
	_check(battle.position.x <= locked + Battle.VIEW_WIDTH, "the player cannot leave either")
	_beat_gang(battle)
	_check(battle.can_go_on(), "beating the gang opens the way")
	_walk_to_gang(battle)
	_check(battle.gang == 2 and battle.camera_x > locked, "the next gang is further along")
	_beat_gang(battle)
	battle.position.x = battle.camera_x + Battle.VIEW_WIDTH
	var last: float = battle.camera_x
	battle.update(1.0 / 60.0, Vector2.RIGHT)
	_check(battle.camera_x - last < 10.0, "the screen slides after a fight, it never jumps")
	_run(battle, 1.0)
	last = battle.camera_x
	_run(battle, 1.5, Vector2.LEFT)
	_check(battle.camera_x >= last, "the screen never scrolls back")


func _test_gangs_walk_in() -> void:
	var battle: Battle = Battle.new()
	_walk_to_gang(battle)
	for enemy: Battle.Enemy in battle.enemies:
		var x: float = enemy.position.x - battle.camera_x
		_check(x < 0.0 or x > Battle.VIEW_WIDTH, "a gang starts off screen")
	_run(battle, 2.0)
	for enemy: Battle.Enemy in battle.enemies:
		var x: float = enemy.position.x - battle.camera_x
		_check(x > 0.0 and x < Battle.VIEW_WIDTH, "and walks in")


func _test_enemies_stay_on_screen() -> void:
	var battle: Battle = Battle.new()
	var enemy: Battle.Enemy = _add_enemy(battle, Vector2(-60, 0))
	battle.update(1.0 / 60.0, Vector2.LEFT)
	battle.heavy()
	enemy.knockback = Vector2(-2000, 0)
	_run(battle, 0.5)
	_check(enemy.position.x >= battle.camera_x + Battle.EDGE, "an enemy cannot be knocked off the screen")


func _test_far_enemies_run() -> void:
	var battle: Battle = Battle.new()
	var near: Battle.Enemy = _add_enemy(battle, Vector2(200, 0))
	var far: Battle.Enemy = _add_enemy(battle, Vector2(600, 0))
	battle.update(0.1, Vector2.ZERO)
	_check(battle.position.x + 600 - far.position.x > 2.0 * (battle.position.x + 200 - near.position.x), "enemies far away run")


func _test_stage_clears() -> void:
	var battle: Battle = Battle.new()
	for i: int in Battle.GANGS.size():
		_check(not battle.cleared, "the stage is not over yet")
		_walk_to_gang(battle)
		_beat_gang(battle)
	_check(battle.cleared and battle.gang == Battle.GANGS.size(), "beating the last gang clears the stage")
	_run(battle, 1.0, Vector2.RIGHT)
	_check(battle.enemies.is_empty(), "nobody else turns up")


func _test_attackers_take_turns() -> void:
	var battle: Battle = Battle.new()
	for i: int in 5:
		_add_enemy(battle, Vector2(60 if i % 2 == 0 else -60, 0)).attack_wait = 0.0
	battle.update(1.0 / 60.0, Vector2.ZERO)
	var attacking: int = 0
	for enemy: Battle.Enemy in battle.enemies:
		attacking += int(enemy.windup_time > 0.0)
	_check(attacking == Battle.MAX_ATTACKERS, "only two enemies attack at once")


func _test_enemies_spread_out() -> void:
	var battle: Battle = Battle.new()
	for i: int in 2:
		_add_enemy(battle, Vector2(300, 0)).attack_wait = 99.0
	_run(battle, 1.0)
	_check(absf(battle.enemies[0].position.y - battle.enemies[1].position.y) > 10.0, "enemies do not stand on one spot")


func _test_pickups() -> void:
	var battle: Battle = Battle.new()
	_add_enemy(battle, Vector2(200, 0)).health = 0.0
	_add_enemy(battle, Vector2(500, 0)).attack_wait = 99.0
	battle.update(1.0 / 60.0, Vector2.ZERO)
	_check(battle.pickups.size() == 1 and battle.coins == 0, "a beaten enemy drops a coin")
	battle.position = battle.pickups[0].position
	battle.update(1.0 / 60.0, Vector2.ZERO)
	_check(battle.coins == 1 and battle.pickups.is_empty(), "walking over it picks it up")
	battle.health[0] = 50.0
	_add_enemy(battle, Vector2.ZERO, Battle.Kind.BRUTE).health = 0.0
	_run(battle, 0.1)
	_check(battle.health[0] == 50.0 + Battle.FOOD_HEAL, "a brute drops food, which heals")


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
	battle.enemies[0].position = battle.position + Vector2(600, 0)
	var start: Vector2 = battle.position
	_check(battle.dodge(Vector2.RIGHT), "dodge starts")
	_check(not battle.dodge(), "dodge has a cooldown")
	_check(battle.attack() == 0 and battle.attack_wait == 0.0, "no attack during the dash")
	_run(battle, 0.3)
	var expected: float = Battle.DODGE_SPEED * Battle.DODGE_TIME
	_check(absf(battle.position.x - start.x - expected) < 1.0, "dodge covers its full distance")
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
	var thrown: Battle = _battle_with_attacker()
	_run(thrown, 0.1)
	thrown.heavy()
	_run(thrown, 0.6)
	_check(thrown.health[0] == Battle.MAX_HEALTH, "a heavy hit stops a small enemy too")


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
	# It has to land before it counts as beaten.
	_run(battle, 0.6)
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
	_check(battle.cleared and battle.enemies.is_empty(), "the intro ends and nobody else turns up")


func _test_swap_cooldown() -> void:
	var battle: Battle = _battle_with_one_enemy()
	battle.enemies[0].position = battle.position + Vector2(600, 0)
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


func _test_gangs_get_tougher() -> void:
	var battle: Battle = Battle.new()
	_walk_to_gang(battle)
	var first: float = battle.enemies[0].max_health
	_beat_gang(battle)
	_walk_to_gang(battle)
	_check(battle.enemies[0].max_health > first, "every gang is tougher than the last")
