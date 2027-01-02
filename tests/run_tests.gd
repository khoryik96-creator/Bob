extends SceneTree
## Run with: godot --headless --path . --script res://tests/run_tests.gd

const Art = preload("res://scripts/art.gd")
const Bakery = preload("res://scripts/bakery.gd")
const BakeryView = preload("res://scripts/bakery_view.gd")
const Battle = preload("res://scripts/battle.gd")
const BattleView = preload("res://scripts/battle_view.gd")
const Bot = preload("res://tests/bot.gd")
const Rules = preload("res://scripts/combat_rules.gd")
const Cast = preload("res://scripts/cast.gd")
const Creatures = preload("res://scripts/creatures.gd")
const FightNight = preload("res://scripts/fight_night.gd")
const Goods = preload("res://scripts/goods.gd")
const Main = preload("res://scripts/main.gd")
const Menu = preload("res://scripts/menu.gd")
const MenuView = preload("res://scripts/menu_view.gd")
const Progress = preload("res://scripts/progress.gd")
const Rival = preload("res://scripts/rival.gd")
const Story = preload("res://scripts/story.gd")
const StoryScript = preload("res://scripts/story_script.gd")
const StoryView = preload("res://scripts/story_view.gd")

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
	_test_join()
	_test_join_intro()
	_test_shared_combo()
	_test_fighters_are_not_shared()
	_test_revive()
	_test_everybody_down()
	_test_more_players_more_enemies()
	_test_enemies_pick_nearest()
	_test_camera_follows_group()
	_test_who_is_playing()
	_test_scene_problems()
	_test_speech()
	_test_choice()
	_test_actors_move()
	_test_walk()
	_test_crumble()
	_test_pictures()
	_test_scene_fight()
	_test_scene_in_game()
	_test_first_scene()
	_test_crowns()
	_test_drops()
	_test_charms()
	_test_save()
	_test_old_save()
	_test_menu()
	_test_shop_page()
	_test_team_page()
	_test_hitting_charms()
	_test_moving_charms()
	_test_safe_charms()
	_test_charms_by_themselves()
	_test_where_charms_work()
	_test_character_art()
	_test_work()
	_test_chain()
	_test_upgrades()
	_test_fight_night()
	_test_crooked_night()
	_test_inventory()
	_test_bakery_people()
	_test_bakery_visit()
	_test_snacks()
	_test_duels()
	_test_tiers()
	_test_boss_slam()
	_test_boss_calls_help()
	_test_arena_hits()
	_test_arena_rounds()
	_test_farming()
	_test_story_pays_once()
	_test_arena_needs_a_friend()
	_test_scenes_follow_each_other()
	_test_boss_in_two_halves()
	_test_losing_in_the_story()
	_test_losing_on_the_map()
	_test_arena_is_fair()
	_test_cast()
	_test_prompts()
	_test_holding()
	_test_branches()
	_test_every_level_exists()
	_test_every_scene_plays()
	_test_small_teams()
	_test_gifts()
	_test_more_skills()
	_test_big_ones_keep_going()
	_test_party()
	_test_rope_for_somebody_else()
	_test_two_players_into_a_fight()
	_test_fetch()
	_test_yawn()
	_test_encore()
	_test_alarm()
	_test_good_morning()
	_test_lesson()
	_test_scapegoat()
	_test_interest()
	_test_fear()
	_test_lantern()
	_test_blame()
	_test_catch()
	_test_story_fights_keep_their_powers()
	_test_after_the_end()
	_test_levels_and_health()
	_test_shield()
	_test_thrower()
	_test_ropes()
	_test_lure()
	_test_choose()
	_test_prompt_trick()
	_test_ignored_trick()
	_test_die()
	_test_copy()
	_test_coin()
	_test_still()
	_test_honk()
	_test_shame()
	_test_interrupt()
	_test_line_after_a_sentence()
	_test_lines_in_gangs()
	_test_who_says_it()
	_test_next_hint()
	_test_growth()
	_test_boss_charms()
	_test_nobody_hides()
	_test_every_fight_can_be_won()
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
	enemy.position = battle.players[0].position + offset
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
	battle.players[0].attack_wait = 0.0
	battle.attack()
	_check(battle.last_combo == "Steam Veil", "Ember then Tide gives Steam Veil")
	_check(battle.veil_time > 0.0, "Steam Veil is active")


func _test_same_fighter_no_combo() -> void:
	var battle: Battle = _battle_with_one_enemy()
	battle.attack()
	battle.players[0].attack_wait = 0.0
	battle.attack()
	_check(battle.last_combo == "", "one affinity never combos with itself")


func _test_fallen_fighter() -> void:
	var battle: Battle = _battle_with_one_enemy()
	battle.damage_player(battle.players[0], Battle.MAX_HEALTH)
	_check(battle.players[0].active == 1, "a fallen fighter hands over to the next one")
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
	_step(turned, 1.0 / 60.0, Vector2.LEFT)
	_check(turned.attack() == 1, "turning round points the attack the other way")


func _test_attack_string() -> void:
	var battle: Battle = _battle_with_one_enemy()
	for hit: int in 3:
		_check(not battle.enemies[0].is_airborne(), "the first two hits leave the enemy standing")
		battle.players[0].attack_wait = 0.0
		battle.attack()
	_check(battle.enemies[0].is_airborne(), "the third hit throws the enemy")
	var slow: Battle = _battle_with_one_enemy()
	slow.enemies[0].attack_wait = 99.0
	for hit: int in 3:
		slow.attack()
		_run(slow, Battle.STRING_WINDOW + 0.1)
	_check(slow.players[0].string_step == 1, "waiting too long starts the three hits again")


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
	hurt.damage_player(hurt.players[0], 1.0)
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
	battle.players[0].attack_wait = 0.0
	battle.attack()
	_check(enemy.rise < 0.0, "but not for ever")


func _test_knocked_down() -> void:
	var battle: Battle = _battle_with_one_enemy()
	var enemy: Battle.Enemy = battle.enemies[0]
	enemy.height = 1.0
	enemy.rise = -100.0
	_step(battle, 1.0 / 60.0, Vector2.ZERO)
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
	battle.players[0].attack_wait = 0.0
	battle.attack()
	_check(brute.windup_time == 0.0, "a combo does")


func _test_jump() -> void:
	var battle: Battle = _battle_with_one_enemy()
	battle.enemies[0].attack_wait = 99.0
	_check(battle.jump() and not battle.jump(), "no second jump in the air")
	_run(battle, 0.3)
	_check(battle.players[0].height > Battle.JUMP_CLEARS, "jumping leaves the ground")
	_check(not battle.dodge() and not battle.heavy(), "no dodge or heavy attack in the air")
	_check(battle.attack() == 1, "a light attack works in the air")
	_run(battle, 0.8)
	_check(battle.players[0].height == 0.0 and battle.jump(), "landing makes the next jump possible")


func _test_jump_beats_lunge() -> void:
	var battle: Battle = _battle_with_attacker()
	_run(battle, Battle.ENEMY_WINDUP - 0.15)
	battle.jump()
	_run(battle, 0.4)
	_check(battle.health[0] == Battle.MAX_HEALTH, "a timed jump clears the lunge")


func _test_hurt_invulnerable() -> void:
	var battle: Battle = _battle_with_one_enemy()
	battle.damage_player(battle.players[0], 1.0)
	_check(battle.players[0].invulnerable_time > 0.0, "a moment of safety after getting hit")


func _walk_to_gang(battle: Battle) -> void:
	for i: int in 1200:
		if not battle.enemies.is_empty():
			return
		_step(battle, 1.0 / 60.0, Vector2.RIGHT)
	_check(false, "walking right leads to the next gang")


func _beat_gang(battle: Battle) -> void:
	for enemy: Battle.Enemy in battle.enemies:
		enemy.health = 0.0
	_step(battle, 1.0 / 60.0, Vector2.ZERO)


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
	_check(battle.players[0].position.x <= locked + Battle.VIEW_WIDTH, "the player cannot leave either")
	_beat_gang(battle)
	_check(battle.can_go_on(), "beating the gang opens the way")
	_walk_to_gang(battle)
	_check(battle.gang == 2 and battle.camera_x > locked, "the next gang is further along")
	_beat_gang(battle)
	battle.players[0].position.x = battle.camera_x + Battle.VIEW_WIDTH
	var last: float = battle.camera_x
	_step(battle, 1.0 / 60.0, Vector2.RIGHT)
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
	_check(battle.enemies[0].position.x != battle.enemies[1].position.x, "and not in one straight line")
	_run(battle, 2.0)
	for enemy: Battle.Enemy in battle.enemies:
		var x: float = enemy.position.x - battle.camera_x
		_check(x > 0.0 and x < Battle.VIEW_WIDTH, "and walks in")


func _test_enemies_stay_on_screen() -> void:
	var battle: Battle = Battle.new()
	var enemy: Battle.Enemy = _add_enemy(battle, Vector2(-60, 0))
	_step(battle, 1.0 / 60.0, Vector2.LEFT)
	battle.heavy()
	enemy.knockback = Vector2(-2000, 0)
	_run(battle, 0.5)
	_check(enemy.position.x >= battle.camera_x + Battle.EDGE, "an enemy cannot be knocked off the screen")


func _test_far_enemies_run() -> void:
	var battle: Battle = Battle.new()
	var near: Battle.Enemy = _add_enemy(battle, Vector2(200, 0))
	var far: Battle.Enemy = _add_enemy(battle, Vector2(600, 0))
	_step(battle, 0.1, Vector2.ZERO)
	_check(battle.players[0].position.x + 600 - far.position.x > 2.0 * (battle.players[0].position.x + 200 - near.position.x), "enemies far away run")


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
	_step(battle, 1.0 / 60.0, Vector2.ZERO)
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
	_step(battle, 1.0 / 60.0, Vector2.ZERO)
	_check(battle.pickups.size() == 1 and battle.coins == 0, "a beaten enemy drops a coin")
	battle.players[0].position = battle.pickups[0].position
	_step(battle, 1.0 / 60.0, Vector2.ZERO)
	_check(battle.coins == 1 and battle.pickups.is_empty(), "walking over it picks it up")
	battle.health[0] = 50.0
	_add_enemy(battle, Vector2.ZERO, Battle.Kind.BRUTE).health = 0.0
	_run(battle, 0.1)
	_check(battle.health[0] == 50.0 + Battle.FOOD_HEAL, "a brute drops food, which heals")


## One enemy beside the player, ready to attack.
func _battle_with_attacker() -> Battle:
	var battle: Battle = _battle_with_one_enemy()
	battle.enemies[0].position = battle.players[0].position + Vector2(60, 0)
	battle.enemies[0].attack_wait = 0.0
	return battle


func _step(battle: Battle, delta: float, move: Vector2) -> void:
	battle.players[0].move = move
	battle.update(delta)


func _dodge(battle: Battle, move: Vector2) -> bool:
	battle.players[0].move = move
	return battle.dodge()


func _run(battle: Battle, seconds: float, move: Vector2 = Vector2.ZERO) -> void:
	for i: int in roundi(seconds * 60.0):
		_step(battle, 1.0 / 60.0, move)


func _run_until_lunge(battle: Battle) -> void:
	for i: int in 60:
		if battle.enemies[0].lunge_time > 0.0:
			return
		_step(battle, 1.0 / 60.0, Vector2.ZERO)
	_check(false, "a nearby enemy lunges within a second")


func _test_dodge() -> void:
	var battle: Battle = _battle_with_one_enemy()
	battle.enemies[0].position = battle.players[0].position + Vector2(600, 0)
	var start: Vector2 = battle.players[0].position
	_check(_dodge(battle, Vector2.RIGHT), "dodge starts")
	_check(not battle.dodge(), "dodge has a cooldown")
	_check(battle.attack() == 0 and battle.players[0].attack_wait == 0.0, "no attack during the dash")
	_run(battle, 0.3)
	var expected: float = Battle.DODGE_SPEED * Battle.DODGE_TIME
	_check(absf(battle.players[0].position.x - start.x - expected) < 1.0, "dodge covers its full distance")
	_check(battle.players[0].invulnerable_time == 0.0, "invulnerability ends")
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
	_dodge(battle, Vector2.RIGHT)
	_run(battle, 0.4)
	_check(battle.health[0] == Battle.MAX_HEALTH, "a timed dodge avoids the lunge")


func _test_sidestep_beats_lunge() -> void:
	var battle: Battle = _battle_with_attacker()
	_run_until_lunge(battle)
	battle.players[0].position += Vector2(0, 60)
	_run(battle, 0.3)
	_check(battle.health[0] == Battle.MAX_HEALTH, "the lunge does not follow the player")


func _test_only_combos_interrupt() -> void:
	var battle: Battle = _battle_with_attacker()
	_run(battle, 0.1)
	battle.attack()
	_check(battle.enemies[0].windup_time > 0.0, "a plain hit does not stop a wind-up")
	battle.swap(1)
	battle.players[0].attack_wait = 0.0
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
	battle.players[0].attack_wait = 0.0
	battle.attack()
	_run(battle, 0.3)
	_check(battle.enemies[0].position.x - start > plain * 3.0, "a combo pushes much further")


func _test_hit_freeze() -> void:
	var battle: Battle = _battle_with_one_enemy()
	battle.attack()
	var start: Vector2 = battle.players[0].position
	_step(battle, 1.0 / 60.0, Vector2.RIGHT)
	_check(battle.players[0].position == start, "a landed hit freezes the fight")
	_run(battle, 0.1, Vector2.RIGHT)
	_check(battle.players[0].position.x > start.x, "the freeze ends")


func _test_popups() -> void:
	var battle: Battle = _battle_with_one_enemy()
	battle.attack()
	_check(battle.popups.size() == 1 and battle.popups[0].text == "12", "a hit shows its damage")
	battle.players[0].attack_wait = 0.0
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
	battle.players[0].position = battle.enemies[0].position
	battle.attack()
	# It has to land before it counts as beaten.
	_run(battle, 0.6)
	return battle


func _test_intro_attack_lesson() -> void:
	var battle: Battle = _intro()
	_check(battle.team.size() == 1 and battle.enemies.size() == 3, "intro is one fighter against three enemies")
	_check(battle.lesson == Battle.Lesson.ATTACK, "attacking is taught first")
	battle.players[0].position = battle.enemies[1].position
	_check(battle.attack() == 0, "an enemy still rising cannot be hit")
	battle.players[0].position = battle.enemies[0].position + Vector2(50, 0)
	_run(battle, 4.0)
	_check(battle.health[0] == Battle.MAX_HEALTH, "nothing attacks during the first lesson")


func _test_intro_dodge_lesson() -> void:
	var battle: Battle = _intro_second_wave()
	_check(battle.enemies.size() == 2 and not battle.enemies[0].waiting, "the other two wake up")
	_check(battle.lesson == Battle.Lesson.DODGE, "dodging is taught second")
	battle.dodge()
	_check(battle.lesson == Battle.Lesson.DODGE, "a dodge with nothing to avoid does not count")
	battle.players[0].dodge_wait = 0.0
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
	battle.enemies[0].position = battle.players[0].position + Vector2(600, 0)
	battle.swap(1)
	_check(not battle.swap(2), "swapping has a cooldown")
	_run(battle, Battle.SWAP_COOLDOWN + 0.1)
	_check(battle.players[0].active == 1, "a swap pressed far too early is ignored")
	battle.swap(2)
	_run(battle, Battle.SWAP_COOLDOWN - Battle.SWAP_BUFFER + 0.1)
	battle.swap(3)
	_check(battle.players[0].active == 2, "a slightly early swap waits")
	_run(battle, Battle.SWAP_BUFFER)
	_check(battle.players[0].active == 3, "a slightly early swap then happens")


func _test_combo_cooldown() -> void:
	var battle: Battle = _battle_with_one_enemy()
	for fighter: int in [0, 1, 0, 1]:
		battle.last_combo = ""
		battle.players[0].swap_wait = 0.0
		battle.swap(fighter)
		battle.players[0].attack_wait = 0.0
		battle.attack()
	_check(battle.last_combo == "", "the same combo cannot repeat until it recharges")


func _test_gangs_get_tougher() -> void:
	var battle: Battle = Battle.new()
	_walk_to_gang(battle)
	var first: float = battle.enemies[0].max_health
	_beat_gang(battle)
	_walk_to_gang(battle)
	_check(battle.enemies[0].max_health > first, "every gang is tougher than the last")


func _battle_with_players(count: int) -> Battle:
	var battle: Battle = Battle.new()
	for i: int in count - 1:
		battle.join()
	return battle


func _test_join() -> void:
	var battle: Battle = _battle_with_players(4)
	var fighters: Dictionary = {}
	for player: Battle.Player in battle.players:
		fighters[player.active] = true
	_check(battle.players.size() == 4 and fighters.size() == 4, "four players, each with their own fighter")
	_check(not battle.join(), "no room for a fifth")
	battle.jump(2)
	_check(battle.players[2].rise > 0.0 and battle.players[0].rise == 0.0, "buttons only move their own player")


func _test_join_intro() -> void:
	var battle: Battle = _intro()
	_check(battle.join() and battle.team.size() == 2, "joining the intro brings another fighter")
	_check(battle.health.size() == 2 and battle.players[1].active == 1, "and the new player gets it")


func _test_shared_combo() -> void:
	var battle: Battle = _battle_with_players(2)
	_add_enemy(battle, Vector2(40, 0))
	battle.players[1].position = battle.players[0].position
	battle.attack(0)
	battle.attack(1)
	_check(battle.last_combo == "Steam Veil", "two players make a combo together")


func _test_fighters_are_not_shared() -> void:
	var battle: Battle = _battle_with_players(2)
	_check(not battle.swap(1, 0), "cannot swap to a friend's fighter")
	_check(battle.swap_next(1, 0) and battle.players[0].active == 2, "the next free fighter skips it")
	_check(not _battle_with_players(4).swap_next(1, 0), "four players have nobody to swap to")


func _test_revive() -> void:
	var battle: Battle = _battle_with_players(4)
	var fallen: Battle.Player = battle.players[1]
	battle.damage_player(fallen, Battle.MAX_HEALTH)
	_check(fallen.down and not battle.is_over(), "out of fighters, but the others play on")
	_check(battle.attack(1) == 0 and not battle.jump(1), "a fallen player cannot act")
	for player: Battle.Player in battle.players:
		player.position = Vector2(500, 320)
	fallen.position = Vector2(200, 400)
	_run(battle, Battle.REVIVE_TIME + 0.5)
	_check(fallen.down, "nobody near means no help")
	battle.players[0].position = fallen.position + Vector2(30, 0)
	_run(battle, Battle.REVIVE_TIME - 0.5)
	_check(fallen.down and fallen.revive_time > 0.0, "helping takes a while")
	_run(battle, 0.6)
	_check(not fallen.down and battle.health[fallen.active] == Battle.REVIVE_HEALTH, "a friend gets them up again")


func _test_everybody_down() -> void:
	var battle: Battle = _battle_with_players(2)
	battle.damage_player(battle.players[0], Battle.MAX_HEALTH)
	_check(not battle.players[0].down and battle.players[0].active == 2, "a spare fighter steps in first")
	for i: int in 3:
		for player: Battle.Player in battle.players:
			if not player.down:
				battle.damage_player(player, Battle.MAX_HEALTH)
	_check(battle.is_over(), "the fight is lost when everybody is down")


func _test_more_players_more_enemies() -> void:
	var alone: Battle = Battle.new()
	var group: Battle = _battle_with_players(3)
	_walk_to_gang(alone)
	_walk_to_gang(group)
	_check(group.enemies.size() == alone.enemies.size() * 2, "three players meet twice as many enemies")


func _test_enemies_pick_nearest() -> void:
	var battle: Battle = _battle_with_players(2)
	battle.players[0].position = Vector2(100, 400)
	battle.players[1].position = Vector2(800, 400)
	var enemy: Battle.Enemy = _add_enemy(battle, Vector2(500, 0))
	battle.update(0.1)
	_check(enemy.position.x > 600.0, "an enemy goes for the nearest player")
	battle.players[1].down = true
	var start: float = enemy.position.x
	battle.update(0.1)
	_check(enemy.position.x < start, "and leaves fallen players alone")


func _test_camera_follows_group() -> void:
	var battle: Battle = _battle_with_players(4)
	# Only the first player walks. The others get pulled along, so nobody can block the way.
	_walk_to_gang(battle)
	_check(battle.camera_x == Battle.GANGS[0]["at"], "one player can lead the group on")
	for player: Battle.Player in battle.players:
		_check(player.position.x >= battle.camera_x + Battle.EDGE, "everybody stays on the screen")


func _pad_press(main: Main, pad: int, button: JoyButton) -> void:
	var event: InputEventJoypadButton = InputEventJoypadButton.new()
	event.device = pad
	event.button_index = button
	event.pressed = true
	main._unhandled_input(event)


func _key_press(main: Main, key: Key) -> void:
	var event: InputEventKey = InputEventKey.new()
	event.physical_keycode = key
	event.pressed = true
	main._unhandled_input(event)


func _test_who_is_playing() -> void:
	var main: Main = Main.new()
	_pad_press(main, 0, JOY_BUTTON_A)
	_check(main.devices == [0] and main.battle.players[0].rise > 0.0, "a controller pressed first is player one")
	_pad_press(main, 1, JOY_BUTTON_A)
	_check(main.devices == [0], "other buttons do not join")
	_pad_press(main, 1, JOY_BUTTON_START)
	_key_press(main, KEY_ENTER)
	_key_press(main, KEY_ENTER)
	_check(main.devices == [0, 1, Main.KEYS_LEFT, Main.KEYS_RIGHT], "Start and Enter join")
	_key_press(main, KEY_SLASH)
	_check(main.battle.players[3].rise > 0.0 and main.battle.players[2].rise == 0.0, "two players can share a keyboard")
	_key_press(main, KEY_TAB)
	_check(main.paused and not main.in_menu, "Tab pauses first, so nobody leaves by accident")
	_key_press(main, KEY_TAB)
	_check(main.in_menu, "a second Tab goes to the map")
	main.start_level("street_1")
	_check(not main.battle.intro and main.battle.players.size() == 4, "everybody stays in for the next level")
	main.sounds.free()
	main.free()


func _story(text: String) -> Story:
	var scene: StoryScript = StoryScript.new(text)
	_check(scene.problems.is_empty(), "the scene is written correctly: " + ", ".join(scene.problems))
	return Story.new(scene.steps)


func _watch(story: Story, seconds: float, move: Vector2 = Vector2.ZERO, run: bool = false) -> void:
	for i: int in roundi(seconds * 60.0):
		story.update(1.0 / 60.0, move, run)


const ONE_ACTOR: String = "actor a ANNA #ffffff 30x40 100 400\n"


func _test_scene_problems() -> void:
	for line: String in ["dance a", "move a 1", "move nobody 1 2", "bark sneeze ANNA: Hi.", "bark hit Hi", "walk a 5 | only a prompt"]:
		_check(StoryScript.new(ONE_ACTOR + line).problems.size() == 1, "a mistake is reported: " + line)
	_check(StoryScript.new("# a comment\n\n" + ONE_ACTOR).problems.is_empty(), "comments and empty lines are fine")


func _test_speech() -> void:
	var story: Story = _story(ONE_ACTOR + "ANNA (softly): Hello there.\n* She waves.")
	_check(story.mode == Story.Mode.SAY and story.speaker == "ANNA" and story.how == "softly", "somebody speaks")
	_check(story.is_typing(), "words appear letter by letter")
	story.press()
	_check(story.mode == Story.Mode.SAY and not story.is_typing(), "the first press finishes the line")
	story.press()
	_check(story.mode == Story.Mode.DIRECTION and story.text == "She waves.", "the second one goes on")
	_watch(story, 2.0)
	_check(story.mode == Story.Mode.DIRECTION, "a line waits for the player")
	story.press()
	_check(story.mode == Story.Mode.DONE, "the scene ends")


func _test_choice() -> void:
	var story: Story = _story("choice pronoun He | She\nANNA: I saw {him/her}. {HE/SHE} ran.")
	_check(story.mode == Story.Mode.CHOICE and story.options.size() == 2, "the player gets a choice")
	_watch(story, 0.1)
	_watch(story, 0.5, Vector2.DOWN)
	_check(story.selected == 1, "holding the stick moves one step")
	story.press()
	_check(story.text == "I saw her. SHE ran.", "the choice changes the words")


func _test_actors_move() -> void:
	var story: Story = _story(ONE_ACTOR + "move a 50 400 100\nhop a\nwait 1\nhide a\nANNA: Hi.")
	_watch(story, 0.1)
	_check(story.actor("a").face == -1.0 and story.actor("a").height > 0.0, "an actor turns, and hops")
	_watch(story, 1.0)
	_check(story.actor("a").position.x == 50.0 and story.actor("a").height == 0.0, "and arrives")
	_check(story.mode == Story.Mode.SAY and story.actor_named("ANNA") == null, "then the scene goes on")


func _test_walk() -> void:
	var story: Story = _story(ONE_ACTOR + "walk a 300 | HOLD TO RUN | She sneezes.\nANNA: Done.")
	_watch(story, 0.5)
	_check(story.walker.position.x == 100.0, "the player has to walk")
	_watch(story, 0.1, Vector2.RIGHT, true)
	_check(story.walker.position.x == 100.0 and story.gag_time > 0.0, "holding run is a joke")
	_watch(story, 4.0, Vector2.RIGHT)
	_check(story.mode == Story.Mode.SAY and story.actor("a").position.x == 300.0, "arriving goes on")
	var fast: Story = _story(ONE_ACTOR + "walk a 900 | HOLD TO RUN | sprint")
	_watch(fast, 0.5, Vector2.RIGHT, true)
	_check(fast.walker.position.x > 100.0 + Story.WALK_SPEED * 0.6, "unless the scene says it really runs")


func _test_crumble() -> void:
	var story: Story = _story(ONE_ACTOR + "prop p1 - #000000 40x20 200 420\nprop p2 - #000000 40x20 400 420\ncrumble p a\nwalk a 300")
	_watch(story, 2.0, Vector2.RIGHT)
	_check(story.actor("p1").falling and not story.actor("p2").falling, "only what is behind the actor falls")


func _test_pictures() -> void:
	var story: Story = _story("picture sunny | A field.\nANNA: Hi.\npicture off\nANNA: Bye.")
	_check(story.picture == "sunny" and story.picture_note == "A field.", "a still stays up while people talk")
	_check(Art.texture(StoryView.PICTURES % "there_is_no_such_picture") == null, "missing art is not an error")
	story.press()
	story.press()
	_check(story.picture == "", "then it goes away")


func _test_scene_fight() -> void:
	var story: Story = _story("bark hit ANNA: One.\nbark lunge ANNA: Two.\nbark lunge ANNA: Three.\nfight intro GANG\nANNA: Over.")
	_check(story.mode == Story.Mode.FIGHT and story.battle == null, "the scene asks for a fight")
	var battle: Battle = _intro()
	story.battle = battle
	_watch(story, 0.1)
	_check(story.bark.is_empty(), "nobody shouts before something happens")
	battle.hits_landed = 1
	_watch(story, 0.1)
	_check(story.bark["text"] == "One.", "the first hit gets a line")
	battle.windups_started = 1
	_watch(story, Story.BARK_TIME)
	_check(story.bark["text"] == "Two.", "the next lines wait their turn, in order")
	battle.cleared = true
	_watch(story, Story.VICTORY_WAIT + 0.1)
	_check(story.mode == Story.Mode.SAY and story.text == "Over.", "winning goes on with the scene")


func _test_scene_in_game() -> void:
	var main: Main = Main.new()
	main.start_story("ANNA: Hi.\nfight intro GANG")
	_key_press(main, KEY_J)
	_key_press(main, KEY_J)
	_check(main.story.mode == Story.Mode.FIGHT, "buttons move the scene along")
	main._process(1.0 / 60.0)
	_check(main.battle.intro and main.story.battle == main.battle, "the game starts the fight")
	_key_press(main, KEY_R)
	_check(main.story.battle == main.battle, "restarting a fight stays in the scene")
	_key_press(main, KEY_ESCAPE)
	_check(main.paused, "Esc pauses")
	_key_press(main, KEY_J)
	_check(not main.paused and main.story.mode == Story.Mode.FIGHT, "and J goes on")
	main.level = "1_1"
	_key_press(main, KEY_TAB)
	_key_press(main, KEY_TAB)
	_check(main.story == null and main.in_menu and main.progress.beaten.has("1_1"), "Tab twice skips the scene")
	main.sounds.free()
	main.free()


func _test_first_scene() -> void:
	var scene: StoryScript = StoryScript.new(FileAccess.get_file_as_string(Main.Levels.SCENE_FILE % Main.Levels.FIRST))
	_check(scene.problems.is_empty() and not scene.steps.is_empty(), "the first scene is written correctly: " + ", ".join(scene.problems))


func _test_crowns() -> void:
	var progress: Progress = Progress.new()
	_check(progress.bank(10) == 10 and progress.bank(10, 2) == 40 and progress.crowns == 50, "harder fights pay more")


func _test_drops() -> void:
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 1
	var progress: Progress = Progress.new()
	var counts: Array[Array] = [[0, 0, 0, 0], [0, 0, 0, 0], [0, 0, 0, 0]]
	for tier: int in 3:
		for i: int in 2000:
			counts[tier][Progress.CHARMS[progress.roll(rng, tier)]["rarity"]] += 1
	_check(counts[0][0] > counts[0][1] and counts[0][1] > counts[0][2] and counts[0][2] > counts[0][3], "better charms are rarer")
	_check(counts[0][3] > 0 and counts[2][3] > counts[0][3] * 3, "harder bosses drop better charms")


func _test_charms() -> void:
	var progress: Progress = Progress.new()
	_check(not progress.buy("fork"), "no crowns, no charm")
	progress.crowns = 1000
	_check(progress.buy("fork") and progress.crowns == 960 and progress.worn == ["fork"], "buying puts the first charms on")
	var first: float = progress.perks()["poke"]
	_check(progress.price("fork") == 80, "the next level costs more")
	progress.gain("fork")
	_check(progress.perks()["poke"] > first and progress.worn.size() == 1, "a second copy makes it stronger")
	progress.gain("fork")
	var before: int = progress.crowns
	progress.gain("fork")
	_check(progress.owned["fork"] == 3 and progress.crowns > before, "spare copies turn into crowns")
	_check(progress.price("fork") == 0 and not progress.buy("fork"), "the best level is not for sale")
	_check(not progress.buy("crown"), "legendary charms only come from bosses")
	for id: String in ["cape", "crust", "button"]:
		progress.gain(id)
	_check(progress.worn.size() == 3 and not progress.wear("button"), "only three at once")
	_check(progress.wear("fork") and not progress.perks().has("poke") and progress.wear("button"), "one comes off, another goes on")


func _test_save() -> void:
	var progress: Progress = Progress.new()
	progress.crowns = 77
	progress.gain("cape")
	progress.finish("street_1", 1)
	var copy: Progress = Progress.new()
	copy.read_text(progress.to_text())
	_check(copy.to_text() == progress.to_text() and copy.owned["cape"] == 1, "a save comes back the same")
	for broken: String in ["", "[]", "nonsense", '{"crowns":"x","owned":{"dragon":9,"fork":99},"worn":["cape"],"beaten":3}']:
		var fresh: Progress = Progress.new()
		fresh.read_text(broken)
		_check(fresh.crowns == 0 and fresh.worn.is_empty() and int(fresh.owned.get("fork", 0)) <= 3, "a damaged save does no harm")


func _push(menu: Menu, move: Vector2) -> void:
	menu.steer(Vector2.ZERO)
	menu.steer(move)


func _test_old_save() -> void:
	var progress: Progress = Progress.new()
	progress.read_text('{"beaten": {"scene1": 1, "street": 3, "boss": 2}}')
	_check(progress.beaten == {"1_1": 1, "street_1": 3, "boss_1": 2}, "older saves keep their levels")


func _test_menu() -> void:
	var menu: Menu = Menu.new(Progress.new())
	_check(menu.press() == "1_1", "the story is open from the start")
	_push(menu, Vector2.DOWN)
	menu.steer(Vector2.DOWN)
	_check(menu.selected == 1, "holding the stick moves one row")
	_check(menu.press() == "" and menu.message != "", "the next scene is locked")
	menu.progress.finish("1_1")
	_check(menu.press() == "1_2", "finishing one opens the next")
	menu.selected = 3
	_check(menu.press() == "", "the streets wait for the end of the chapter")
	menu.progress.finish("1_3")
	_check(menu.press() == "street_1", "and then they open")
	menu.other()
	_check(menu.tier == 0 and menu.message != "", "harder ones are locked at first")
	menu.progress.finish("street_1")
	menu.other()
	_check(menu.tier == 1, "beating a level opens the next difficulty")
	_push(menu, Vector2.DOWN)
	_check(menu.tier == 0 and menu.press() == "boss_1", "and the boss can be fought again")
	_push(menu, Vector2.RIGHT)
	_check(menu.chapter == 1 and menu.press() == "2_1", "the next chapter opens after the last scene")
	_push(menu, Vector2.LEFT)
	_push(menu, Vector2.LEFT)
	_check(menu.chapter == 9 and menu.press() == "", "the last chapter is still locked")
	menu.progress.finish("1_2")
	menu.find_next()
	_check(menu.chapter == 1 and menu.selected == 0, "the map opens on the next scene")


func _menu_on(place: String) -> Menu:
	var menu: Menu = Menu.new(Progress.new())
	menu.progress.finish("1_1")
	menu.progress.crowns = 50
	_select(menu, place)
	return menu


func _select(menu: Menu, place: String) -> void:
	for i: int in menu.levels().size():
		if menu.levels()[i]["id"] == place:
			menu.selected = i


func _test_shop_page() -> void:
	var menu: Menu = _menu_on("shop")
	_check(menu.press() == "" and menu.page == Menu.Page.SHOP, "the shop opens")
	menu.press()
	_check(menu.progress.owned.has(menu.charm()) and menu.progress.crowns == 10, "pressing buys")
	menu.other()
	_check(menu.progress.worn.is_empty(), "and the other button takes it off")
	menu.back()
	_check(menu.page == Menu.Page.MAP and menu.levels()[menu.selected]["id"] == "shop", "back goes to the map")


func _test_team_page() -> void:
	var menu: Menu = _menu_on("team")
	for id: String in ["MOCHI", "KIKI", "DUMPLING", "AH_FOOK"]:
		menu.progress.join(id)
	_check(menu.progress.team.size() == 4 and menu.progress.creatures.size() == 5, "the fifth creature waits outside the team")
	menu.press()
	menu.selected = 4
	menu.press()
	_check(not menu.progress.team.has("AH_FOOK") and menu.message != "", "a full team has no room")
	menu.selected = 0
	menu.press()
	menu.selected = 4
	menu.press()
	_check(menu.progress.team == ["MOCHI", "KIKI", "DUMPLING", "AH_FOOK"], "one goes out, another comes in")
	menu.other()
	_check(menu.progress.level_of("AH_FOOK") == 2 and menu.progress.crowns == 20, "crowns train a creature")
	menu.other()
	_check(menu.progress.level_of("AH_FOOK") == 2, "but not without enough crowns")
	var alone: Progress = Progress.new()
	_check(not alone.pick("BISCUIT"), "somebody has to fight")
	alone.levels["BISCUIT"] = 10
	alone.crowns = 9999
	_check(not alone.train("BISCUIT"), "there is a best level")


## Fights with one charm on. Nobody in the team does anything by themselves.
func _wearing(does: String, amount: float) -> Battle:
	var battle: Battle = _fight("lower_wick", ["KIKI"])
	battle.perks = {does: amount}
	battle.players[0].position.x += 300.0
	return battle


func _small(battle: Battle, offset: Vector2) -> Battle.Enemy:
	var enemy: Battle.Enemy = _add_enemy(battle, offset)
	enemy.arrived = true
	return enemy


func _has_popup(battle: Battle, text: String) -> bool:
	return battle.popups.any(func(popup: Battle.FloatingText) -> bool: return popup.text == text)


func _test_hitting_charms() -> void:
	var fork: Battle = _wearing("poke", 15.0)
	var poked: Battle.Enemy = _small(fork, Vector2(60, 0))
	for i: int in 7:
		fork._strike(fork.players[0], 1.0, 0.0)
	_check(not poked.is_airborne() and not _has_popup(fork, "Ow! My bottom!"), "seven hits are only hits")
	var before: float = poked.health
	fork._strike(fork.players[0], 1.0, 0.0)
	_check(poked.rise > 0.0 and before - poked.health > 15.0, "the eighth is a poke")
	var ropes: Battle = _wearing("tied", 0.5)
	var first: Battle.Enemy = _small(ropes, Vector2(60, 0))
	var second: Battle.Enemy = _small(ropes, Vector2(200, 0))
	ropes._strike(ropes.players[0], 1.0, 0.0)
	_check(second.health < 1000.0 and is_equal_approx(1000.0 - second.health, (1000.0 - first.health) * 0.5), "the other one feels half of it")
	_check(ropes.rope_time > 0.0, "and the rope shows")
	var shovel: Battle = _wearing("plant", 2.0)
	var planted: Battle.Enemy = _small(shovel, Vector2(60, 0))
	shovel._strike(shovel.players[0], 1.0, Battle.HEAVY_LIFT)
	_run(shovel, 1.0)
	_check(planted.is_planted and planted.frozen_time > 1.0 and planted.can_be_hit(), "a heavy attack plants it")
	_run(shovel, 2.5)
	_check(not planted.is_planted, "until it gets out")
	planted.position = shovel.players[0].position + Vector2(60, 0)
	shovel._strike(shovel.players[0], 1.0, Battle.HEAVY_LIFT)
	_run(shovel, 1.0)
	planted.position = shovel.players[0].position + Vector2(60, 0)
	shovel._strike(shovel.players[0], 1.0, Battle.FINISHER_LIFT)
	_check(planted.is_airborne() and not planted.is_planted, "a light throw pulls it out, and doesn't plant it again")
	planted.position.x += 400.0
	var big: Battle.Enemy = _add_enemy(shovel, Vector2(60, 0), Battle.Kind.BRUTE)
	shovel._strike(shovel.players[0], 1.0, Battle.HEAVY_LIFT)
	_check(not big.is_planted, "big ones don't fit")


func _test_moving_charms() -> void:
	var cape: Battle = _wearing("landing", 10.0)
	var near: Battle.Enemy = _small(cape, Vector2(-60, 0))
	var far: Battle.Enemy = _small(cape, Vector2(300, 0))
	near.attack_wait = 9.0
	cape.jump()
	_run(cape, 0.9)
	_check(near.health == 990.0 and far.health == 1000.0 and _has_popup(cape, "Ta-da!"), "a landing knocks over everybody near")
	cape._land_like_a_hero(cape.players[0])
	_check(near.health == 990.0, "but not all the time")
	cape.charm_waits.clear()
	near.health = 0.0
	cape._land_like_a_hero(cape.players[0])
	_check(float(cape.charm_waits.get("landing", 0.0)) == 0.0, "and not for somebody who is beaten already")
	var scissors: Battle = _wearing("cut", 20.0)
	var cut: Battle.Enemy = _small(scissors, Vector2(70, 0))
	scissors.players[0].move = Vector2.RIGHT
	scissors.dodge()
	_run(scissors, 0.2, Vector2.RIGHT)
	_check(cut.health == 980.0, "a dodge cuts everybody once")
	var teacup: Battle = _wearing("spill", 12.0)
	var slips: Battle.Enemy = _small(teacup, Vector2(40, 0))
	slips.attack_wait = 9.0
	var steady: Battle.Enemy = _add_enemy(teacup, Vector2(40, 10), Battle.Kind.BRUTE)
	steady.arrived = true
	steady.attack_wait = 9.0
	teacup.players[0].move = Vector2.LEFT
	teacup.dodge()
	_run(teacup, 0.1, Vector2.LEFT)
	_check(slips.is_airborne() and slips.health == 988.0, "they slip on spilled tea")
	_check(steady.health == 988.0 and not steady.is_airborne(), "big ones only stumble")
	_run(teacup, 2.5)
	_check(slips.health == 988.0, "only once")
	var cup: Battle = _wearing("rest", 12.0)
	cup.health[0] = 50.0
	_run(cup, 1.0, Vector2.UP)
	_check(cup.health[0] == 50.0, "no tea while walking")
	_run(cup, 1.6)
	_check(absf(cup.health[0] - 62.0) < 0.5, "standing still heals")
	cup.damage_player(cup.players[0], 10.0)
	_run(cup, 1.9)
	_check(cup.health[0] < 53.0, "but not right after a hit")
	_run(cup, 1.0)
	_check(cup.health[0] > 60.0, "only later")


func _test_safe_charms() -> void:
	var crust: Battle = _wearing("crust", 14.0)
	var enemy: Battle.Enemy = _small(crust, Vector2(60, 0))
	_check(not crust.damage_player(crust.players[0], 10.0, enemy) and crust.health[0] == 100.0, "the crust stops a hit")
	_check(crust.damage_player(crust.players[0], 10.0, enemy) and crust.health[0] == 90.0, "but not the next one")
	_run(crust, 0.1)
	crust.charm_waits["crust"] = 0.0
	crust.damage_player(crust.players[0], 10.0, enemy)
	_check(crust.health[0] == 90.0, "until it's ready again")
	var hat: Battle = _wearing("decoy", 0.3)
	var aiming: Battle.Enemy = _small(hat, Vector2(60, 0))
	hat.rng.seed = 5
	var missed: int = 0
	for i: int in 400:
		hat.health[0] = 100.0
		missed += int(not hat.damage_player(hat.players[0], 1.0, aiming))
	_check(missed > 80 and missed < 160, "some of them hit the hat")
	var jumper: Battle = _wearing("bounce", 0.3)
	var bouncing: Battle.Enemy = _small(jumper, Vector2(60, 0))
	jumper.damage_player(jumper.players[0], 10.0, bouncing)
	_check(is_equal_approx(jumper.health[0], 93.0) and bouncing.rise > 0.0, "whoever hits the jumper bounces off")
	var fine: Battle = _wearing("fine", 3.0)
	fine.damage_player(fine.players[0], 10.0, _small(fine, Vector2(60, 0)))
	_check(fine.coins == 0 and fine.enemies[0].owes == 3, "hitting you isn't free, but nobody pays just for that")
	fine.damage_player(fine.players[0], 10.0)
	_check(fine.enemies[0].owes == 3, "and nobody pays for your own mistakes")
	for i: int in 20:
		fine.health[0] = 100.0
		fine.damage_player(fine.players[0], 1.0, fine.enemies[0])
	_check(fine.enemies[0].owes == Battle.MAX_OWED[0], "nobody owes more than they can carry")
	fine.enemies[0].owes = 3
	fine.enemies[0].health = 0.0
	fine._clear_defeated()
	_check(fine.coins + fine.pickups.size() == 4, "it pays when it is beaten")
	var umbrella: Battle = _wearing("umbrella", 6.0)
	var thrower: Battle.Enemy = _small(umbrella, Vector2(300, 0))
	var unlucky: Battle.Enemy = _small(umbrella, Vector2(100, 0))
	for i: int in 2:
		umbrella.players[0].invulnerable_time = 0.0
		umbrella._add_danger(thrower, umbrella.players[0].position, 10.0)
		umbrella._land(umbrella.dangers[-1])
		_check(umbrella.health[0] == [100.0, 90.0][i], "the umbrella stops what falls, and then it has to open again")
	_check(unlucky.health == 975.0 and thrower.health == 1000.0, "it lands on whoever is nearest")
	umbrella.set_team(["PIP"])
	umbrella.charm_waits.clear()
	umbrella.players[0].invulnerable_time = 0.0
	umbrella._add_danger(thrower, umbrella.players[0].position, 10.0)
	umbrella._land(umbrella.dangers[-1])
	_check(thrower.health < 1000.0 and not umbrella.charm_waits.has("umbrella"), "Pip doesn't need an umbrella")


func _test_charms_by_themselves() -> void:
	var button: Battle = _wearing("bonk", 10.0)
	var one: Battle.Enemy = _small(button, Vector2(200, 0))
	_run(button, 0.1)
	_check(one.health == 1000.0, "it takes two to bump heads")
	var two: Battle.Enemy = _small(button, Vector2(350, 0))
	button.update(0.01)
	_check(one.health == 985.0 and two.health == 985.0 and one.knockback.x > 0.0 and two.knockback.x < 0.0, "bonk")
	_run(button, 0.5)
	_check(absf(one.position.x - two.position.x) < 60.0, "in the middle")
	var deep: Battle = _wearing("bonk", 10.0)
	var back: Battle.Enemy = _small(deep, Vector2(200, -80))
	var front: Battle.Enemy = _small(deep, Vector2(200, 80))
	_run(deep, 0.5)
	_check(back.position.distance_to(front.position) < 60.0, "also from the back and the front of the street")
	_check(one.health == 985.0, "not all the time")
	var crown: Battle = _wearing("tax", 2.0)
	var bowing: Battle.Enemy = _small(crown, Vector2(200, 0))
	_add_enemy(crown, Vector2(200, 0), Battle.Kind.BOSS).arrived = true
	_run(crown, 0.5)
	_check(bowing.frozen_time > 0.0 and bowing.owes == 2 and crown.boss().owes == 0 and crown.coins == 0, "everybody bows once and pays later, except a boss")
	var lunch: Battle = _wearing("lunch", 20.0)
	for i: int in 3:
		_small(lunch, Vector2(200 + 60 * i, 0))
	_run(lunch, 0.5)
	_check(lunch.enemies.size() == 2 and lunch.beaten == 1, "one of them goes home")
	var tomato: Battle = _wearing("tomato", 6.0)
	var small: Battle.Enemy = _small(tomato, Vector2(100, 0))
	small.health = 500.0
	var biggest: Battle.Enemy = _small(tomato, Vector2(300, 0))
	tomato.update(0.01)
	_check(biggest.health == 970.0 and small.health == 500.0, "the tomato finds whoever is biggest")
	var susan: Battle = _wearing("susan", 10.0)
	var rolled: Battle.Enemy = _small(susan, Vector2(100, 0))
	var aside: Battle.Enemy = _small(susan, Vector2(200, 90))
	aside.frozen_time = 9.0
	_run(susan, 2.5)
	_check(rolled.health == 980.0 and aside.health == 1000.0 and rolled.owes == 1 and aside.owes == 0, "Susan rolls over everybody in her way")
	_check(susan.susan == Vector2.INF, "and leaves")
	var spoon: Battle = _wearing("soup", 6.0)
	spoon.rng.seed = 4
	_small(spoon, Vector2(300, 0))
	for i: int in 300:
		_small(spoon, Vector2(300, 0)).health = 0.0
	spoon._clear_defeated()
	var bowls: int = spoon.pickups.filter(func(pickup: Battle.Pickup) -> bool: return pickup.loot == Battle.Loot.FOOD).size()
	_check(bowls > 30 and bowls < 75, "about one in six brings soup, from the first one on")


func _test_where_charms_work() -> void:
	var does: Array = Progress.CHARMS.values().map(func(charm: Dictionary) -> String: return charm["does"])
	var source: String = FileAccess.get_file_as_string("res://scripts/battle.gd")
	for id: String in Progress.CHARMS:
		var charm: Dictionary = Progress.CHARMS[id]
		_check(does.count(charm["does"]) == 1 and source.contains('charm("%s")' % charm["does"]), "every charm does something of its own: " + id)
		_check(charm["amounts"].size() == Progress.MAX_LEVEL, "at every level: " + id)
		var progress: Progress = Progress.new()
		for level: int in Progress.MAX_LEVEL:
			progress.gain(id)
			for text: String in [charm["text"], MenuView.effect(progress, id)]:
				_check(text.length() > 5 and not text.contains("%d") and StoryView.split_lines(text, 300.0, 13).size() == 1, "it fits in the shop: " + text)
	var main: Main = Main.new()
	main.progress.gain("fork")
	for id: String in ["chase", "aldric", "aldric_giant", "truth", "saltmere"]:
		main.mercy = 0
		main.start_level("9_1")
		main.start_story("fight %s SOMEBODY\nANNA: Done." % id)
		main._process(1.0 / 60.0)
		_check(main.battle.fight == Battle.Fights.ALL[id] and main.battle.charm("poke") == (15.0 if id == "saltmere" else 0.0), "no jokes in his own fights in the story: " + id)
	main.start_level("boss_9")
	_check(main.battle.fight.has("team") and main.battle.charm("poke") == 15.0, "but they work from the map")
	main.sounds.free()
	main.free()
	var arena: Battle = Battle.new()
	arena.prepare(Battle.Mode.ARENA, 0, {"tax": 1.0})
	_check(arena.charm("tax") == 0.0, "and none in the arena")
	var intro: Battle = Battle.new([Rules.Affinity.EMBER], true)
	intro.perks = {"tax": 1.0}
	_check(intro.charm("tax") == 0.0, "or while learning")
	var words: Battle = _wearing("tax", 1.0)
	words.remark(Vector2.ZERO, "Ta-da!")
	words._add_popup(Vector2(200, 0), "12")
	_check(words.popups[0].time > words.popups[1].time, "jokes stay longer than numbers")
	words.remark(Vector2(100, 0), "Ta-da!")
	_check(words.popups.size() == 2, "nobody says the same thing at the same time")
	words.remark(Vector2(100, 0), "Boing")
	_check(words.popups[2].position.y < words.popups[0].position.y, "and different things don't cover each other")
	for i: int in 2:
		words._add_popup(Vector2(100, 0), "+2 crowns")
	_check(words.popups.size() == 5, "but crowns are always counted")


func _test_character_art() -> void:
	for id: String in Cast.PICTURES:
		var info: Dictionary = Cast.PICTURES[id]
		var picture: Texture2D = Art.texture(Art.FILE % info["file"])
		_check(picture != null, "there is a picture of " + id)
		if picture == null:
			continue
		var frames: int = int(info.get("steps", 0)) + 1
		_check(picture.get_width() % frames == 0, "every step is as wide as the others: " + id)
		if Cast.PEOPLE.has(id):
			var size: Vector2 = Cast.size(id)
			var shape: float = float(picture.get_width()) / frames / picture.get_height()
			_check(absf(shape - size.x / size.y) < 0.08, "the picture has the shape that the game expects: " + id)
	for name: String in Cast.SAME_AS:
		_check(Cast.picture(name) == Cast.SAME_AS[name], "a name can borrow a picture: " + name)
	_check(Cast.picture("GREAT VOW") == "KNIGHT" and Cast.picture("MRS PIKE") == "", "and the rest have none yet")
	_check(BattleView.picture_of("CINNABAR") == "CINNABAR_DISGUISE", "the cat fights in disguise")
	_check(BattleView.picture_of("CINNABAR", true) == "CINNABAR" and Cast.picture("CINNABAR") == "CINNABAR", "but not in the story")
	_check(Cast.zoomed(Vector2(30, 40)).y == 40.0 * Cast.ZOOM and Cast.zoomed(Vector2(150, 220)).y == 220.0, "giants don't grow any more")
	var who: Battle.Player = Battle.Player.new()
	_check(Art.walked(who, Vector2(50, 50)) < 0.0, "whoever doesn't move isn't walking")
	_check(Art.walked(who, Vector2(40, 50)) == 10.0 and Art.walked(who, Vector2(30, 50)) == 20.0, "walking to the left is walking, too")
	_check(is_equal_approx(Art.walked(who, Vector2(33, 46)), 25.0), "and so is every diagonal")
	_check(Cast.zoomed(Cast.size("ALL_THE_VOWS")).y > Cast.zoomed(Cast.size("THE_VOWS")).y, "all of them are bigger than some of them")


## Somebody who isn't in the team, and Marta, who is always there.
func _shop(ids: Array) -> Progress:
	var progress: Progress = Progress.new()
	for id: String in ids:
		progress.join(id)
	progress.team.assign([])
	return progress


func _test_work() -> void:
	var progress: Progress = _shop([])
	progress.work(60.0)
	_check(progress.has("wood") == 1 and progress.has("flour") == 0, "sticks take a minute, and flour a little longer")
	progress.work(30.0)
	_check(progress.has("flour") == 1, "Marta does all the work")
	progress.work(600.0)
	_check(progress.has("bun") == 0 and progress.has("flour") == 5 and progress.has("wood") == 5, "nobody makes dough, so there is no bread, and the larder is full")
	_check(progress.status_of("MARTA").begins_with("Waiting for Dough"), "and she says so")
	_check(progress.has("crowns") > 0, "once there are enough sticks, Biscuit brings crowns")
	progress.join("MOCHI")
	progress.team.assign([])
	_check(progress.status_of("MOCHI") == "Ready to start", "with flour, Mochi can sleep on something")
	progress.work(60.0)
	_check(progress.has("dough") == 1 and progress.has("flour") == 4, "one flour becomes one dough")
	progress.work(95.0)
	_check(progress.has("bun") == 1, "and with dough and wood, Marta bakes")
	var team: Progress = _shop([])
	team.team.assign(["BISCUIT"])
	team.work(18.0)
	_check(team.has("wood") == 0 and absf(float(team.jobs["BISCUIT"]["done"]) - 0.25) < 0.01, "whoever is in the team works half as much")
	var lesson: Progress = _shop([])
	lesson.levels["BISCUIT"] = 6
	lesson.work(25.0)
	_check(lesson.has("wood") == 1, "training makes them faster")


func _test_chain() -> void:
	var shop: Progress = _shop(["OTIS", "MABEL"])
	shop.stock = {"bun": 3}
	shop.work(5.0)
	_check(shop.has("bun") == 3 and shop.status_of("OTIS") == "Waiting for a spare Jam Cake", "the first three buns are for the player")
	shop.stock = {"bun": 4}
	shop.work(5.0)
	_check(shop.has("bun") == 3 and shop.jobs.has("MABEL") and not shop.jobs.has("OTIS"), "one is left over, and Mabel comes first")
	shop.stock = {"bun": 4}
	shop.work(5.0)
	_check(shop.jobs.has("OTIS"), "the next one is for Otis")
	shop.stock = {"wood": 9}
	shop.jobs.erase("BISCUIT")
	shop.work(90.0)
	_check(shop.has("crowns") == 10 + 2, "who sells it")
	shop.stock = {"bun": 4, "crowns": 60}
	shop.jobs.clear()
	shop.work(5.0)
	_check(shop.jobs.has("MABEL") and not shop.jobs.has("OTIS"), "nobody sells anything while the till is full")
	shop.work(120.0)
	_check(shop.has("chilli") == 1, "and Mabel puts chillies in")
	var pip: Progress = _shop(["PIP"])
	pip.stock = {"dough": 1, "egg": 1, "wood": 2}
	pip.work(90.0)
	_check(pip.has("crowns") == 3 and pip.has("egg") == 1, "without a recipe, Pip only finds crowns")
	pip.things["book"] = 1
	pip.stock = {"dough": 2, "egg": 1, "wood": 2}
	pip.work(5.0)
	_check(pip.jobs["PIP"]["recipe"] == 0 and pip.has("egg") == 0, "the recipe book unlocks the cake")
	var aldric: Progress = _shop(["ALDRIC"])
	aldric.stock = {"wood": 3, "flour": 3, "dough": 0, "egg": 3}
	aldric.work(90.0)
	_check(aldric.has("dough") == 1, "Aldric gets whatever is missing")
	var light: Progress = _shop(["JUNIPER"])
	_check(is_equal_approx(light.work_speed("BISCUIT", light.recipe_of("BISCUIT")), 1.25), "with a light on, everybody is faster")
	_check(light.status_of("JUNIPER") == "Everybody is 25% faster", "and it says so")
	# Everybody together, for half an hour.
	var all: Progress = _shop(Creatures.ALL.keys())
	all.things["book"] = 1
	for i: int in 30:
		all.work(60.0)
		all.collect()
	_check(all.crowns > 60 and all.snacks.size() == Goods.SNACKS.size(), "together they make everything: %d crowns" % all.crowns)
	for id: String in Goods.WORKERS:
		for recipe: Dictionary in Goods.WORKERS[id]["recipes"]:
			for goods: String in recipe["needs"]:
				var is_made: bool = Goods.WORKERS.values().any(func(other: Dictionary) -> bool:
					return other["recipes"].any(func(one: Dictionary) -> bool: return one["makes"] == goods))
				_check(is_made, "somebody makes what %s needs: %s" % [id, goods])
			_check(not recipe.has("with") or Goods.THINGS.has(recipe["with"]), "and what it takes is for sale")


func _test_upgrades() -> void:
	var shop: Progress = _shop(["MOCHI", "KIKI"])
	var bake: Dictionary = Goods.WORKERS["MARTA"]["recipes"][0]
	var speed: Callable = func(id: String, recipe: Dictionary) -> float: return shop.work_speed(id, recipe)
	var before: Array[float] = [speed.call("MARTA", bake), speed.call("MOCHI", Goods.WORKERS["MOCHI"]["recipes"][0]), speed.call("KIKI", Goods.WORKERS["KIKI"]["recipes"][0])]
	shop.things = {"oven": 1, "bed": 2, "piano": 3}
	_check(is_equal_approx(speed.call("MARTA", bake), before[0] * 1.5), "a better oven bakes faster")
	_check(is_equal_approx(speed.call("MOCHI", Goods.WORKERS["MOCHI"]["recipes"][0]), before[1] * 2.0), "a softer bed makes dough faster")
	_check(is_equal_approx(speed.call("KIKI", Goods.WORKERS["KIKI"]["recipes"][0]), before[2] * 3.0), "and a piano sells faster")
	_check(is_equal_approx(speed.call("MARTA", Goods.WORKERS["MARTA"]["recipes"][1]), 1.0), "but only what it is for")
	shop.things = {"statue": 1}
	_check(is_equal_approx(speed.call("BISCUIT", Goods.WORKERS["BISCUIT"]["recipes"][0]), 1.2), "everybody works faster while it is watching")
	shop.things = {"sign": 3, "till": 1, "larder": 2, "pockets": 3}
	shop.stock = {"bun": 10}
	shop.work(5.0)
	shop.work(90.0)
	_check(shop.has("crowns") >= 16, "a new sign means higher prices")
	_check(shop.room_for("crowns") == 120 and shop.room_for("wood") == 15 and shop.pocket_size() == 9, "and there is more room")
	shop.things.clear()
	shop.crowns = 1000
	_check(shop.buy_thing("oven") and shop.buy_thing("oven") and shop.crowns == 400, "the next level costs more")
	_check(not shop.buy_thing("oven") and shop.things["oven"] == 2, "nothing is free")
	shop.crowns = 9999
	shop.buy_thing("oven")
	_check(shop.thing_price("oven") == 0 and not shop.buy_thing("oven"), "three levels, and then it is done")
	_check(shop.buy_thing("ring") and not shop.buy_thing("ring"), "some things only come once")
	for id: String in Goods.THINGS:
		for level: int in Goods.THINGS[id]["amounts"].size():
			_check(not Goods.thing_text(id, level + 1).contains("%d"), "everything says what it does: " + id)


func _test_inventory() -> void:
	var progress: Progress = Progress.new()
	progress.stock = {"crowns": 12, "bun": 2, "wood": 3}
	_check(progress.collect().size() == 2 and progress.crowns == 12 and progress.snacks == {"bun": 2}, "crowns and snacks go to the player")
	_check(progress.has("crowns") == 0 and progress.has("wood") == 3, "the rest stays")
	progress.stock["bun"] = 3
	progress.collect()
	_check(progress.snacks["bun"] == 3 and progress.has("bun") == 2 and progress.is_shelf_waiting(), "the pockets hold three")
	progress.things["pockets"] = 1
	progress.collect()
	_check(progress.snacks["bun"] == 5, "bigger pockets hold more")
	progress.jobs = {"MARTA": {"recipe": 1, "done": 0.5}}
	var copy: Progress = Progress.new()
	copy.read_text(progress.to_text())
	_check(copy.snacks == progress.snacks and copy.things == progress.things and copy.stock == progress.stock and copy.jobs == progress.jobs, "the bakery is saved")
	var odd: Progress = Progress.new()
	odd.read_text('{"stock": {"crowns": 9999, "gold": 5, "bun": "x", "wood": -4}, "snacks": {"bun": 99, "pie": 1}, "things": {"pool": 1, "oven": 50}, "jobs": {"MABEL": {"recipe": 0, "done": 0.5}, "MARTA": {"recipe": 7, "done": 0.1}, "BISCUIT": 3}}')
	_check(odd.stock == {"crowns": 60, "wood": 0} and odd.snacks == {"bun": 3} and odd.things == {"oven": 3} and odd.jobs.is_empty(), "a damaged save can't fill the till")


func _test_bakery_people() -> void:
	for id: String in Creatures.ALL:
		_check(Goods.WORKERS.has(id) and Bakery.SPOTS.has(id) and Battle.Fights.DUELS.has(id) and FightNight.FORMS.has(id), "everybody has a job, a place and two fights: " + id)
		_check(id == "BISCUIT" or Bakery.MISSING.has(id), "and is missed: " + id)
	for id: String in Goods.WORKERS:
		_check(Bakery.TALKS[id].size() >= 2, "everybody has something to say: " + id)
		for talk: Array in Bakery.TALKS[id]:
			for line: String in talk:
				var who: String = line.get_slice(":", 0).replace(" ", "_")
				_check(who in ["CINNABAR", id] or who == "NOT_CINNABAR" and id == "CINNABAR", "only the two of them talk: " + line)
		var title: String = "%s. %s" % [BakeryView.name_of(id), Goods.WORKERS[id]["job"]]
		_check(StoryView.split_lines(title, 680.0, 17).size() == 1, "it fits in one line: " + title)
	for id: String in Goods.THINGS:
		_check(Bakery.SPOTS.has(id), "there is room for it: " + id)
	for id: String in Bakery.SPOTS:
		var visit: Bakery = Bakery.new(Progress.new())
		visit.position = Bakery.SPOTS[id]
		visit.update(0.001, Vector2(0.01, 0))
		_check(visit.near() == id, "nothing stands in the way of " + id)


func _test_bakery_visit() -> void:
	var main: Main = Main.new()
	main.progress.finish("1_1")
	main.open_map()
	_select(main.menu, "bakery")
	_key_press(main, KEY_J)
	_check(main.bakery != null and not main.in_menu, "the bakery opens from the map")
	var visit: Bakery = main.bakery
	var start: float = visit.position.x
	visit.update(0.5, Vector2.RIGHT)
	_check(visit.position.x > start and visit.near() == "BISCUIT", "Cinnabar can walk around")
	_key_press(main, KEY_J)
	_check(visit.line().begins_with("BISCUIT:"), "people talk")
	visit.update(0.5, Vector2.RIGHT)
	_check(visit.near() == "BISCUIT", "nobody walks off in the middle")
	_check(visit.challenge() == "", "or starts a fight")
	for i: int in 3:
		_key_press(main, KEY_J)
	_check(not visit.is_talking(), "until they are done")
	var first: String = Bakery.TALKS["BISCUIT"][0][0]
	_key_press(main, KEY_J)
	_check(visit.line() != first, "the next time they say something else")
	visit.stop_talking()
	_key_press(main, KEY_K)
	_check(main.bakery == visit and visit.message != "", "there is no fight without somebody on your side")
	visit.position = Bakery.SPOTS["MABEL"]
	_key_press(main, KEY_J)
	_check(visit.message == Bakery.MISSING["MABEL"] and visit.challenge() == "", "whoever hasn't joined isn't there yet")
	visit.position = Bakery.SPOTS["piano"]
	_key_press(main, KEY_J)
	_check(main.progress.things.is_empty(), "no crowns, no piano")
	main.progress.crowns = 410
	_key_press(main, KEY_J)
	_check(main.progress.things == {"piano": 1} and main.progress.crowns == 290, "things are for sale")
	visit.sounds.clear()
	_key_press(main, KEY_J)
	_check(visit.sounds == ["tune"] and main.progress.things["piano"] == 1, "and then they do something")
	_key_press(main, KEY_K)
	_check(main.progress.things["piano"] == 2 and main.progress.crowns == 50, "the other button makes them better")
	visit.position = Bakery.SPOTS["counter"]
	main.progress.stock = {"crowns": 5}
	_key_press(main, KEY_J)
	_check(main.progress.crowns == 55, "the counter has the crowns")
	_key_press(main, KEY_R)
	_check(main.bakery == visit, "there is nothing to restart")
	visit.position = Bakery.SPOTS["door"]
	_key_press(main, KEY_J)
	_check(main.bakery == null and main.in_menu, "the door leads back to the map")
	main.progress.stock = {"crowns": 60}
	main.open_map()
	_check(main.menu.message != "", "the map says so when the till is full")
	main.start_level("street_1")
	main.progress.stock.clear()
	main.progress.jobs.clear()
	main._process(1.0)
	_check(main.progress.jobs.has("BISCUIT"), "they work while you are out")
	main.sounds.free()
	main.free()


func _test_snacks() -> void:
	var battle: Battle = _fight("lower_wick", ["KIKI", "BASIL"])
	battle.pack = {"bun": 1, "chilli": 2, "coffee": 1}
	_check(battle.chosen_snack() == "bun" and not battle.eat() and battle.pack["bun"] == 1, "nobody eats if they aren't hungry")
	battle.health[0] = 20.0
	_check(battle.eat() and battle.health[0] == 20.0 + Battle.BUN_HEAL and battle.pack["bun"] == 0, "a bun heals, and is gone")
	_check(battle.chosen_snack() == "chilli" and not battle.eat(), "one thing at a time")
	battle.snack_wait = 0.0
	var enemy: Battle.Enemy = _add_enemy(battle, Vector2(60, 0))
	battle._strike(battle.players[0], 1.0, 0.0)
	var plain: float = 1000.0 - enemy.health
	_check(battle.eat(), "a chilli burns")
	battle._strike(battle.players[0], 1.0, 0.0)
	_check(is_equal_approx(1000.0 - enemy.health, plain * (1.0 + Battle.CHILLI_POWER)), "and hits harder")
	battle.snack_wait = 0.0
	_check(not battle.eat() and battle.pack["chilli"] == 1, "two at once would be a waste")
	battle.next_snack()
	_check(battle.chosen_snack() == "coffee" and not battle.eat(), "nobody needs coffee while everybody is awake")
	battle.next_snack()
	_check(battle.chosen_snack() == "chilli", "every press goes to one that is there")
	battle.next_snack()
	battle.health[1] = 0.0
	_check(battle.eat() and battle.health[1] == 50.0, "coffee gets somebody up again")
	_check(battle.chosen_snack() == "chilli", "an empty one is skipped")
	battle.pack = {"bun": 1, "cake": 1}
	battle.snack_wait = 0.0
	battle.health.assign([100.0, 30.0])
	battle.next_snack()
	_check(battle.chosen_snack() == "cake" and battle.eat() and battle.health[1] == 30.0 + Battle.CAKE_HEAL, "a cake is for everybody")
	battle.pack["cake"] = 1
	battle.snack_wait = 0.0
	battle.health.fill(100.0)
	_check(not battle.eat() and battle.pack["cake"] == 1, "if anybody is hungry")
	var two: Battle = _fight("lower_wick", ["KIKI", "BASIL"])
	two.join()
	two.players[1].down = true
	two.health[1] = 0.0
	two.pack = {"coffee": 1}
	_check(not two.eat(1) and two.eat(0) and not two.players[1].down, "a friend can bring it")
	var main: Main = Main.new()
	main.progress.snacks = {"bun": 2}
	main.start_level("street_1")
	main.battle.health[0] = 10.0
	_key_press(main, KEY_E)
	_check(main.progress.snacks["bun"] == 1, "it comes out of the inventory")
	main.start_level("arena")
	_check(main.battle.chosen_snack() == "", "no snacks in the arena")
	main.start_level("9_1")
	main.start_story("fight aldric SOMEBODY\nANNA: Done.")
	main._process(1.0 / 60.0)
	_check(main.battle.chosen_snack() == "", "or in his own fights in the story")
	main.sounds.free()
	main.free()


func _night(ids: Array) -> FightNight:
	var progress: Progress = Progress.new()
	for id: String in ids:
		progress.join(id)
	progress.crowns = 100
	var night: FightNight = FightNight.new(progress)
	night.red = progress.creatures.find(ids[0])
	night.blue = progress.creatures.find(ids[1])
	return night


## How often red wins, out of this many.
func _count_wins(night: FightNight, count: int) -> int:
	var ids: Array[String] = night.fighters()
	var wins: int = 0
	for i: int in count:
		var battle: Battle = Battle.new()
		battle.prepare(Battle.Mode.ARENA)
		battle.set_team(ids, night.progress.levels)
		battle.join()
		battle.wins_needed = FightNight.WINS
		battle.form = night.forms()
		battle.rng.seed = i + 1
		var rivals: Array[Rival] = [
			Rival.new(battle, 0, FightNight.FORMS[ids[0]]["habits"], i * 7 + 1), Rival.new(battle, 1, FightNight.FORMS[ids[1]]["habits"], i * 11 + 2),
		]
		for step: int in 60 * 120:
			for rival: Rival in rivals:
				rival.think(1.0 / 60.0)
			battle.update(1.0 / 60.0)
			if battle.champion >= 0:
				break
		_check(battle.champion >= 0, "every fight ends")
		wins += int(battle.champion == 0)
	return wins


## What taking bets on this fight earns in the long run.
func _average(night: FightNight) -> float:
	return night.chance(0) * night.takings(0) + night.chance(1) * night.takings(1)


func _test_fight_night() -> void:
	var night: FightNight = _night(["MABEL", "KIKI"])
	_check(night.chance(0) > 0.9 and night.odds(0) == FightNight.LOWEST_ODDS and night.odds(1) > 5.0, "nobody gets rich by betting on Mabel")
	_check(_count_wins(night, 10) >= 8, "because she wins")
	night.progress.levels["KIKI"] = 8
	_check(night.chance(0) < 0.5, "unless somebody has been training")
	night.progress.levels.clear()
	night.role = FightNight.Role.BLUE
	night.stake = 1
	_check(night.start() and night.progress.crowns == 75, "the stake is gone at once")
	_check(night.settle(0).contains("Mabel") and night.progress.crowns == 75, "and stays gone")
	night.start()
	night.settle(1)
	_check(night.progress.crowns == 50 + roundi(25 * night.odds(1)), "but an outsider pays well")
	night.progress.crowns = 5
	_check(not night.start() and night.message != "" and night.progress.crowns == 5, "nobody lends Cinnabar money")
	night.role = FightNight.Role.BOOKMAKER
	_check(night.start(), "taking bets is free")
	_check(night.crowd_on(0) > night.crowd_on(1) and night.takings(1) > night.takings(0), "everybody likes the favourite")
	night.settle(1)
	_check(night.progress.crowns == 5 + night.takings(1) and night.takings(1) > 0, "the bookmaker likes the outsider")
	var close: FightNight = _night(["JUNIPER", "AH_FOOK"])
	_check(_average(close) > _average(night) and _average(night) >= 0.0, "a good fight pays better than an unfair one")
	for one: int in 12:
		for other: int in 12:
			var any: FightNight = _night(Creatures.ALL.keys())
			any.red = one
			any.blue = other
			any.progress.levels[any.fighters()[0]] = 1 + one % 10
			for side: int in 2:
				_check(one == other or any.chance(side) * any.odds(side) < 1.0, "nobody gets rich by betting: %s" % [any.fighters()])
	night.start()
	night.settle(-1)
	_check(night.settle(0) == "", "nobody gets paid twice")
	night.row = FightNight.Row.BLUE
	for i: int in 5:
		night.steer(Vector2.ZERO)
		night.steer(Vector2.RIGHT)
		_check(night.red != night.blue, "nobody fights themselves")


func _test_crooked_night() -> void:
	var night: FightNight = _night(["OTIS", "BISCUIT"])
	night.bribe = 1
	_check(not night.start() and night.progress.crowns == 100, "it takes a chilli bun")
	night.progress.snacks = {"chilli": 1}
	var fair: float = night.odds(0)
	_check(night.start() and night.progress.snacks["chilli"] == 0 and night.odds(0) == fair, "nobody notices anything")
	_check(_count_wins(night, 12) >= 8, "but it helps")
	var main: Main = Main.new()
	main.progress.finish("1_1")
	main.progress.join("MOCHI")
	main.progress.things["ring"] = 1
	main.progress.crowns = 30
	main.open_bakery("ring")
	_key_press(main, KEY_J)
	_check(main.bakery.night != null, "the ring has a blackboard")
	_key_press(main, KEY_L)
	_check(main.bakery != null and main.bakery.night == null, "back only leaves the blackboard")
	_key_press(main, KEY_J)
	_key_press(main, KEY_ENTER)
	_key_press(main, KEY_J)
	_check(main.rivals.size() == 2 and main.battle.mode == Battle.Mode.ARENA and main.battle.names == ["BISCUIT", "MOCHI"], "then two of them fight")
	_check(main.progress.crowns == 20 and main.battle.audience == ["MARTA"], "and everybody else watches")
	_key_press(main, KEY_K)
	_key_press(main, KEY_R)
	_check(main.battle.players[0].heavy_time == 0.0 and main.rivals.size() == 2, "nobody else can join in")
	main.battle.champion = 0
	main.battle.cleared = true
	_run_main(main, Main.RESULT_WAIT + 0.2)
	_check(main._after_text().contains("bakery"), "the screen says where it goes on")
	_check(main.rivals.is_empty() and main.progress.crowns == 20 + roundi(10 * main.night.odds(0)), "the winner pays")
	_key_press(main, KEY_J)
	_check(main.bakery != null and main.bakery.near() == "ring" and main.bakery.message.contains("Biscuit"), "and it is back to the ring")
	_key_press(main, KEY_J)
	_key_press(main, KEY_J)
	var left: int = main.progress.crowns
	_key_press(main, KEY_TAB)
	_key_press(main, KEY_TAB)
	_check(main.bakery != null and main.progress.crowns == left and main.rivals.is_empty(), "leaving early costs the stake")
	main.start_level("street_1")
	_check(main.battle.players.size() == 2 and main.battle.form.is_empty(), "the next fight is a normal one")
	main.devices.append(0)
	main.open_bakery("ring")
	_key_press(main, KEY_J)
	_key_press(main, KEY_J)
	main.battle.champion = 1
	main.battle.cleared = true
	_run_main(main, Main.RESULT_WAIT + 0.2)
	_check(main.battle.players.size() == 2 and main._is_result_read(), "three people can watch to the end")
	main.progress.snacks = {"bun": 1, "chilli": 1}
	main.start_level("boss_1")
	_key_press(main, KEY_Q)
	_key_press(main, KEY_E)
	main._next_fight()
	_check(main.battle.players[0].chilli_time > 9.0 and main.battle.snack_wait > 0.0, "a chilli burns on into the second half")
	main.sounds.free()
	main.free()


func _test_duels() -> void:
	var main: Main = Main.new()
	main.progress.finish("1_1")
	main.progress.join("MOCHI")
	main.open_bakery("MOCHI")
	_check(main.bakery.near() == "MOCHI", "a visit can start next to somebody")
	_key_press(main, KEY_K)
	_check(main.level == "duel_MOCHI" and main.battle.names == ["BISCUIT"], "nobody fights on both sides")
	_walk_to_gang(main.battle)
	_check(main.battle.boss().plan["looks"] == "MOCHI" and main.battle.enemies.size() == 1, "it is one friend, alone")
	main.battle.boss().health = 0.0
	_run_main(main, Main.RESULT_WAIT + 0.5)
	_check(main.progress.beaten["duel_MOCHI"] == 1 and main.progress.crowns == Battle.Fights.DUEL_COINS + Main.DUEL_PRIZES[0], "the first win pays a prize")
	_key_press(main, KEY_J)
	_check(main.bakery != null and main.bakery.near() == "MOCHI" and main.bakery.message.contains("Mochi"), "then it is back to the bakery")
	_key_press(main, KEY_K)
	_check(main.tier == 1, "the next time they try harder")
	main.open_map()
	main.progress.beaten["duel_MOCHI"] = 3
	main.progress.crowns = 0
	main.open_bakery("MOCHI")
	_key_press(main, KEY_K)
	_walk_to_gang(main.battle)
	main.battle.boss().health = 0.0
	_run_main(main, Main.RESULT_WAIT + 0.5)
	_check(main.tier == 2 and main.progress.crowns == Battle.Fights.DUEL_COINS * 4, "but the prize only comes once")
	main.progress.team.assign(["MOCHI"])
	_check(main.progress.team_against("MOCHI") == ["BISCUIT"], "somebody else helps if that leaves nobody")
	main.sounds.free()
	main.free()


func _test_tiers() -> void:
	var easy: Battle = Battle.new()
	var hard: Battle = Battle.new()
	hard.prepare(Battle.Mode.STREET, 2)
	_walk_to_gang(easy)
	_walk_to_gang(hard)
	_check(hard.enemies[0].health == easy.enemies[0].health * 3.0, "harder levels have tougher enemies")


func _battle_with_boss() -> Battle:
	var battle: Battle = Battle.new()
	battle.prepare(Battle.Mode.BOSS)
	var boss: Battle.Enemy = _add_enemy(battle, Vector2(120, 0), Battle.Kind.BOSS)
	boss.max_health = 1000.0
	boss.attack_wait = 0.0
	return battle


func _test_boss_slam() -> void:
	var still: Battle = _battle_with_boss()
	_run(still, Battle.SLAM_WINDUP - 0.1)
	_check(still.health[0] == Battle.MAX_HEALTH and still.boss().slams, "a slam gives plenty of warning")
	_run(still, 0.3)
	_check(still.health[0] == Battle.MAX_HEALTH - Battle.BOSS_DAMAGE, "then it hits whoever stands near")
	var jumper: Battle = _battle_with_boss()
	_run(jumper, Battle.SLAM_WINDUP - 0.2)
	jumper.jump()
	_run(jumper, 0.4)
	_check(jumper.health[0] == Battle.MAX_HEALTH, "jumping beats it")
	var stubborn: Battle = _battle_with_boss()
	_run(stubborn, 0.2)
	stubborn.boss().position = stubborn.players[0].position + Vector2(60, 0)
	stubborn.attack()
	stubborn.swap(1)
	stubborn.players[0].attack_wait = 0.0
	stubborn.attack()
	_check(stubborn.last_combo != "" and stubborn.boss().windup_time > 0.0, "not even a combo stops a slam")
	_run(jumper, 2.5)
	_check(not jumper.boss().slams, "the next attack is a charge")


func _test_boss_calls_help() -> void:
	var battle: Battle = _battle_with_boss()
	battle.boss().health = 400.0
	battle.update(1.0 / 60.0)
	_check(battle.enemies.size() == 4, "a boss calls for help at half health")
	battle.update(1.0 / 60.0)
	_check(battle.enemies.size() == 4, "but only once")
	var full: Battle = Battle.new()
	full.prepare(Battle.Mode.BOSS)
	_walk_to_gang(full)
	_beat_gang(full)
	_walk_to_gang(full)
	_check(full.boss() != null and full.gang == full.gangs().size(), "the boss comes last")
	_beat_gang(full)
	_check(full.cleared and full.coins >= Battle.BOSS_COINS and full.pickups.is_empty(), "winning picks up everything that is left")


func _arena(count: int) -> Battle:
	var battle: Battle = Battle.new()
	battle.prepare(Battle.Mode.ARENA)
	for i: int in count - 1:
		battle.join()
	return battle


func _test_arena_hits() -> void:
	var battle: Battle = _arena(2)
	_run(battle, Battle.REVIVE_INVULNERABLE + 0.1)
	battle.players[1].position = battle.players[0].position + Vector2(60, 0)
	_check(battle.attack(0) == 1 and battle.health[1] < Battle.MAX_HEALTH, "players can hit each other")
	_check(not battle.jump(1), "a hit stuns for a moment")
	_check(not battle.swap(2, 0), "no swapping in the arena")
	_run(battle, 0.15)
	battle.players[0].string_step = 2
	battle.players[0].string_time = 0.5
	battle.players[0].attack_wait = 0.0
	battle.players[1].position = battle.players[0].position + Vector2(60, 0)
	battle.attack(0)
	_check(battle.players[1].rise > 0.0 and battle.players[1].invulnerable_time > 0.5, "a throw ends the chain")
	var friends: Battle = _battle_with_players(2)
	friends.players[1].invulnerable_time = 0.0
	friends.players[1].position = friends.players[0].position + Vector2(60, 0)
	_check(friends.attack(0) == 0, "friends cannot hurt each other anywhere else")


func _test_arena_rounds() -> void:
	var battle: Battle = _arena(3)
	battle.damage_player(battle.players[2], 999.0)
	_run(battle, 0.1)
	_check(battle.players[2].down and battle.arena_wait == 0.0, "the round goes on while two are standing")
	battle.damage_player(battle.players[1], 999.0)
	_run(battle, 0.1)
	_check(battle.players[0].wins == 1 and not battle.cleared, "the last one standing wins the round")
	_run(battle, Battle.ARENA_PAUSE)
	_check(not battle.players[1].down and battle.health[1] == Battle.MAX_HEALTH, "everybody is back for the next round")
	for i: int in 2:
		battle.damage_player(battle.players[1], 999.0)
		battle.damage_player(battle.players[2], 999.0)
		_run(battle, Battle.ARENA_PAUSE + 0.1)
	_check(battle.champion == 0 and battle.cleared, "three rounds win the match")


func _test_farming() -> void:
	var main: Main = Main.new()
	main.progress.finish("1_1")
	main.start_level("boss_7")
	main.battle.coins = 12
	main.battle.cleared = true
	main._process(1.0 / 60.0)
	main._process(1.0 / 60.0)
	_check(main.progress.crowns == 12 and main.progress.owned.size() == 1, "a boss pays once, and drops a charm")
	_key_press(main, KEY_J)
	_check(not main.in_menu, "the result stays up for a moment")
	main.result_time = Main.RESULT_WAIT
	_key_press(main, KEY_J)
	_check(main.in_menu and main.progress.crowns == 12, "then back to the map")
	main.start_level("boss_7", 1)
	_check(main.battle.tier == 1 and main.battle.perks == main.progress.perks(), "it can be played again, with charms on")
	main.battle.coins = 5
	_key_press(main, KEY_TAB)
	_key_press(main, KEY_TAB)
	_check(main.progress.crowns > 12 and not main.progress.is_open(2, "boss_7"), "leaving early keeps the crowns, but is not a win")
	main.sounds.free()
	main.free()


func _test_story_pays_once() -> void:
	var main: Main = Main.new()
	main.start_level("1_2")
	main.start_story("fight intro GANG\nANNA: Done.\njoin MOCHI")
	main._process(1.0 / 60.0)
	main.battle.coins = 3
	_key_press(main, KEY_TAB)
	_key_press(main, KEY_TAB)
	_check(main.progress.crowns == 3, "crowns from a fight in the story count")
	_check(main.progress.creatures.has("MOCHI"), "whoever joins in a skipped scene still joins")
	main.start_level("1_2")
	_key_press(main, KEY_TAB)
	_key_press(main, KEY_TAB)
	_check(main.progress.crowns == 3 and main.progress.owned.is_empty(), "skipping it again pays nothing")
	main.sounds.free()
	main.free()


func _test_scenes_follow_each_other() -> void:
	var main: Main = Main.new()
	main.start_level("1_1")
	main.start_story("choice pronoun He | She\nANNA: Done.")
	main.story.selected = 1
	_key_press(main, KEY_J)
	_key_press(main, KEY_J)
	_key_press(main, KEY_J)
	main._process(1.0 / 60.0)
	_check(main.level == "1_2" and main.story != null, "the next scene starts by itself")
	_check(main.progress.crowns == Progress.SCENE_CROWNS, "a new scene pays once")
	_check(main.progress.pronoun == 1 and main.story.choices["pronoun"] == 1, "every scene remembers he or she")
	main.sounds.free()
	main.free()


func _test_boss_in_two_halves() -> void:
	var main: Main = Main.new()
	main.start_level("boss_1")
	main.battle.coins = 7
	main.battle.health[0] = 10.0
	main.battle.cleared = true
	_run_main(main, (Main.RESULT_WAIT + Main.NEXT_WAIT) * 0.5)
	_key_press(main, KEY_J)
	_check(not main.in_menu and main.fight_number == 0, "a button between the halves doesn't end the fight")
	_run_main(main, 0.3)
	_check(main.fight_number == 1 and not main.battle.cleared, "the second half starts by itself")
	_check(main.battle.coins == 7 and main.battle.health[0] == 50.0, "crowns stay, and health gets a little better")
	_check(not main.progress.beaten.has("boss_1"), "half a boss is not a win")
	main.battle.cleared = true
	_run_main(main, 0.1)
	_check(main.progress.beaten.has("boss_1") and main.progress.owned.size() == 1, "the whole boss is")
	main.sounds.free()
	main.free()


func _run_main(main: Main, seconds: float) -> void:
	for i: int in roundi(seconds * 60.0):
		main._process(1.0 / 60.0)


func _test_losing_in_the_story() -> void:
	var main: Main = Main.new()
	main.start_level("1_2")
	main.start_story("bark lose ANNA: Oh dear.\nfight lower_wick GANG\nANNA: Done.")
	main._process(1.0 / 60.0)
	_check(main.story.lose_line == "Oh dear.", "losing has a line of its own")
	main.battle.damage_player(main.battle.players[0], 999.0)
	_run_main(main, Main.RESULT_WAIT + 0.1)
	_check(main.progress.fights_lost == 1, "lost fights are counted")
	_key_press(main, KEY_J)
	_check(main.story != null and not main.battle.is_over() and main.story.battle == main.battle, "then the player tries again")
	_check(main.battle.perks["guard"] > 0.0, "and it is a little easier")
	main.sounds.free()
	main.free()


func _test_losing_on_the_map() -> void:
	var main: Main = Main.new()
	main.start_level("boss_1", 2)
	main.battle.damage_player(main.battle.players[0], 999.0)
	_run_main(main, 0.1)
	main._restart()
	_check(main.progress.fights_lost == 1 and main.mercy == 0, "only the story gets easier after losing")
	main.sounds.free()
	main.free()


func _test_arena_is_fair() -> void:
	var lost: Array[float] = []
	for attacker: int in 2:
		var battle: Battle = Battle.new()
		battle.prepare(Battle.Mode.ARENA)
		battle.set_team(["MOCHI", "BISCUIT", "AH_FOOK", "MABEL"])
		battle.join()
		battle.players[0].position = Vector2(400, 400)
		battle.players[1].position = Vector2(450, 400)
		battle.players[0].face = 1.0
		battle.players[1].face = -1.0
		battle.players[1].invulnerable_time = 0.0
		battle._strike(battle.players[attacker], 1.0, 0.0)
		var rival: int = battle.players[1 - attacker].active
		lost.append(battle.health_of(rival) - battle.health[rival])
	_check(lost[0] > 0.0 and is_equal_approx(lost[0], lost[1]), "everybody hits equally hard in the arena")


## Without a boss, the gangs that are left count.
func _test_lines_in_gangs() -> void:
	var story: Story = Story.new(StoryScript.new("bark low ANNA: Not today.\nbark song ANNA: Lovely.\nfight saltmere GANG\nANNA: Done.").steps)
	story.battle = _fight("saltmere", ["KIKI"])
	story.battle.beaten = story.battle._gang_total() / 2
	story.update(0.1, Vector2.ZERO, false, false)
	_check(story.bark.is_empty() and story.battle.left() <= 0.5, "half a gang is not enough")
	story.battle.beaten = story.battle._gang_total() - 1
	story.update(0.1, Vector2.ZERO, false, false)
	_check(story.bark.get("text") == "Not today.", "a gang can be nearly beaten, too")
	story.battle.heavy()
	_run(story.battle, Battle.HEAVY_STARTUP + 0.1)
	story.update(0.1, Vector2.ZERO, false, false)
	story.update(Story.BARK_TIME, Vector2.ZERO, false, false)
	_check(story.battle.songs == 1 and story.bark.get("text") == "Lovely.", "somebody can talk about a song")


## Whether this line could ever be heard in its fight.
func _can_happen(event: String, fight_id: String) -> bool:
	var fight: Dictionary = Battle.Fights.ALL.get(fight_id, {})
	var is_own_team: bool = fight_id != "intro" and not fight.has("team")
	match event:
		"trick":
			return fight.get("boss", {}).has("trick")
		"swap", "combo", "song":
			return is_own_team
		"half", "low":
			return fight_id != "intro"
	return true


func _test_who_says_it() -> void:
	var story: Story = Story.new(StoryScript.new("fight together1 GREAT VOW\nANNA: Done.").steps)
	story.battle = _boss_fight("together1")
	_check(StoryView.fighter_head(story, "CINNABAR") == StoryView.CAT_HEAD, "the cat talks from its chair")
	var boss: Vector2 = StoryView.fighter_head(story, "GREAT VOW")
	_check(boss.x == story.battle.boss().position.x - story.battle.camera_x, "the boss talks from where it stands")
	var dog: Vector2 = StoryView.fighter_head(story, "BISCUIT")
	_check(dog.x == story.battle.players[0].position.x - story.battle.camera_x, "so does a fighter")
	_check(StoryView.fighter_head(story, "MRS PIKE") == Vector2.INF, "anybody else talks along the bottom")
	story.battle = _boss_fight("chase", ["SIR_ALDRIC"])
	_check(not StoryView.is_cat_watching(story.battle) and StoryView.fighter_head(story, "CINNABAR").x < 800.0, "the cat is inside the armour")


func _test_next_hint() -> void:
	var story: Story = Story.new(StoryScript.new("ANNA: Hello.\nwait 2\nANNA: Done.").steps)
	_check(story.can_press(), "a line waits for a button")
	story.press()
	story.press()
	_check(story.mode == Story.Mode.WAIT and not story.can_press(), "a silence doesn't")


func _test_arena_needs_a_friend() -> void:
	var main: Main = Main.new()
	main.progress.finish("1_1")
	main.open_map()
	_select(main.menu, "arena")
	_key_press(main, KEY_J)
	_check(main.in_menu and main.menu.message != "", "nobody can fight alone in the arena")
	_key_press(main, KEY_ENTER)
	_key_press(main, KEY_J)
	_check(main.battle.mode == Battle.Mode.ARENA and main.battle.players.size() == 2, "joining works on the map")
	main.sounds.free()
	main.free()


func _test_cast() -> void:
	var story: Story = _story("town #112233 #445566 A Town\ncast ANNA BOB | CARL\nANNA: Hi.\ncast ANNA | DORA\nANNA: Bye.")
	_check(story.town == "A Town" and story.actors.size() == 3, "a town has people in it")
	_check(story.actor("ANNA").position.x > story.actor("BOB").position.x, "the first name stands nearest to the middle")
	_check(story.actor("CARL").face == -1.0 and story.actor("ANNA").face == 1.0, "they look at each other")
	story.press()
	story.press()
	_check(story.actor("DORA").position.x > 960.0, "somebody new walks in")
	_watch(story, 3.0)
	_check(story.actor("DORA").position.x == Story.CAST_RIGHT and story.actor("CARL").hidden, "and the others walk out")
	_check(StoryScript.new("cast ANNA").problems.size() == 1, "a cast needs two sides")


func _test_prompts() -> void:
	var story: Story = _story("press SIT\nhold 2 HOLD | One. | Two.\nANNA: Done.")
	_check(story.mode == Story.Mode.PRESS and story.prompt == "SIT", "a prompt waits for a button")
	story.press()
	_watch(story, 3.0)
	_check(story.mode == Story.Mode.HOLD and story.progress == 0.0, "holding needs a held button")
	_hold(story, 1.5)
	_check(story.prompt_line == "Two.", "things happen while it is held")
	_hold(story, 1.0)
	_check(story.mode == Story.Mode.SAY, "then the scene goes on")


func _hold(story: Story, seconds: float) -> void:
	for i: int in roundi(seconds * 60.0):
		story.update(1.0 / 60.0, Vector2.ZERO, false, true)


func _test_holding() -> void:
	var story: Story = _story("holding HOLD\nANNA: One.\nANNA: Two.\nrelease LET GO | Still here.\nholding off\nANNA: Three.")
	_watch(story, 5.0)
	story.press()
	story.press()
	_check(story.text == "One.", "the scene stands still until the button is down")
	_hold(story, 2.0)
	_check(story.text == "Two.", "and goes on by itself while it is held")
	_hold(story, 9.0)
	_check(story.mode == Story.Mode.RELEASE and story.prompt_line == "Still here.", "the player can hold on as long as they like")
	_watch(story, 0.1)
	_check(story.mode == Story.Mode.SAY and story.text == "Three.", "letting go ends it")


func _test_branches() -> void:
	var text: String = "label again\nchoice pick A | B\nif pick 0\nANNA: No.\ngoto again\nelse\nANNA: Yes.\nend\nANNA: Done."
	var story: Story = _story(text)
	story.press()
	_check(story.text == "No.", "the first answer")
	story.press()
	story.press()
	_check(story.mode == Story.Mode.CHOICE, "asks again")
	story.selected = 1
	story.press()
	_check(story.text == "Yes.", "the second answer")
	story.press()
	story.press()
	_check(story.text == "Done.", "both go on")
	for line: String in ["if a 1", "end", "else", "goto nowhere"]:
		_check(StoryScript.new(line).problems.size() == 1, "a broken jump is reported: " + line)


func _test_every_level_exists() -> void:
	for chapter: int in Main.Levels.CHAPTERS.size():
		for row: Dictionary in Main.Levels.rows(chapter):
			if Main.Levels.is_scene(row["id"]):
				_check(FileAccess.file_exists(Main.Levels.SCENE_FILE % row["id"]), "the scene is there: " + row["id"])
			for id: String in row["fights"]:
				_check(Battle.Fights.ALL.has(id), "the fight is there: " + id)


## Plays every scene from the first line to the last. Fights are won at once.
func _test_every_scene_plays() -> void:
	var joined: Array[String] = ["BISCUIT"]
	var pictures: Dictionary = {}
	for chapter: int in Main.Levels.CHAPTERS.size():
		for row: Dictionary in Main.Levels.rows(chapter):
			if not Main.Levels.is_scene(row["id"]):
				continue
			var scene: StoryScript = StoryScript.new(FileAccess.get_file_as_string(Main.Levels.SCENE_FILE % row["id"]))
			_check(scene.problems.is_empty() and scene.steps.size() > 20, "the scene is written correctly: %s %s" % [row["id"], scene.problems])
			var events: Array[String] = []
			for step: Dictionary in scene.steps:
				if step["op"] == "bark":
					events.append(step["on"])
				elif step["op"] == "fight":
					_check(step["id"] == "intro" or Battle.Fights.ALL.has(step["id"]), "the fight is there: " + step["id"])
					for event: String in events:
						_check(_can_happen(event, step["id"]), "the line can be heard: %s in %s" % [event, step["id"]])
					events.clear()
				elif step["op"] == "picture" and step["name"] != "off":
					_check(not pictures.has(step["name"]), "no two pictures share a name: " + step["name"])
					pictures[step["name"]] = true
			var story: Story = Story.new(scene.steps, {"time": "1 HOUR", "lost": 0})
			_check(_play(story), "the scene can be finished: %s, stuck at step %d" % [row["id"], story.index])
			_check(story.picture == "" and not story.book and story.holding == "", "everything is put away: " + row["id"])
			joined.append_array(story.joined)
	_check(joined.size() == 10 and joined.all(func(id: String) -> bool: return Battle.Creatures.ALL.has(id)), "ten creatures join")


func _play(story: Story) -> bool:
	for i: int in 20000:
		match story.mode:
			Story.Mode.DONE:
				return true
			Story.Mode.CHOICE:
				story.selected = story.options.size() - 1
				story.press()
			Story.Mode.FIGHT:
				story.battle = _intro()
				story.battle.cleared = true
			_:
				story.press()
		if story.text.contains("{") or story.text.contains("*"):
			return false
		var way: float = 0.0
		if story.mode == Story.Mode.WALK:
			way = signf(story.walk_goal - story.walker.position.x)
		story.update(0.1, Vector2(way, 0), false, story.mode != Story.Mode.RELEASE)
	return false


func _fight(id: String, ids: Array[String] = ["BISCUIT", "MOCHI"]) -> Battle:
	var battle: Battle = Battle.new()
	battle.prepare(Battle.Mode.STREET)
	battle.set_team(ids)
	battle.load_fight(id)
	return battle


## The boss of this fight, on the screen and about to attack.
func _boss_fight(id: String, ids: Array[String] = ["BISCUIT", "MOCHI"]) -> Battle:
	var battle: Battle = _fight(id, ids)
	_walk_to_gang(battle)
	var boss: Battle.Enemy = battle.boss()
	boss.position = battle.players[0].position + Vector2(150, 0)
	boss.arrived = true
	boss.attack_wait = 0.0
	return battle


func _test_small_teams() -> void:
	var battle: Battle = _fight("lower_wick", ["BISCUIT"])
	_check(battle.join() and battle.names == ["BISCUIT", "BISCUIT"], "two players can share one creature")
	_check(battle.join() and battle.join() and battle.team.size() == 4, "up to four of them")
	_check(not battle.join(), "and no more")


func _test_gifts() -> void:
	var song: Battle = _fight("lower_wick", ["KIKI", "BISCUIT"])
	song.health[1] = 50.0
	song.heavy()
	_run(song, 0.3)
	_check(song.health[1] == 54.0, "Kiki's song heals the team")
	var honk: Battle = _fight("lower_wick", ["DUMPLING"])
	var far: Battle.Enemy = _add_enemy(honk, Vector2(160, 0))
	honk.attack()
	_check(far.health == 1000.0, "too far for a light attack")
	_run(honk, 0.3)
	honk.heavy()
	var before: float = far.position.x
	_run(honk, 0.45)
	_check(far.health < 1000.0 and far.position.x > before, "a honk reaches further, and pushes")
	var crow: Battle = _fight("lower_wick", ["AH_FOOK"])
	_add_enemy(crow, Vector2(60, 0))
	crow.heavy()
	_run(crow, 0.25)
	_check(crow.enemies[0].frozen_time > 0.0, "a crow freezes")
	var basil: Battle = _fight("lower_wick", ["BASIL"])
	_add_enemy(basil, Vector2(60, 0))
	basil.damage_player(basil.players[0], 5.0, basil.enemies[0])
	_check(basil.enemies[0].health < 1000.0, "hitting Basil hurts")
	var otis: Battle = _fight("lower_wick", ["OTIS"])
	_add_enemy(otis, Vector2(60, 0))
	otis.attack()
	var first: float = 1000.0 - otis.enemies[0].health
	_run(otis, 0.3)
	otis.enemies[0].position = otis.players[0].position + Vector2(60, 0)
	otis.attack()
	_check(1000.0 - otis.enemies[0].health > first * 2.0, "every hit from Otis costs more")
	otis.damage_player(otis.players[0], 5.0)
	_check(otis.players[0].streak == 0, "until he is hit")
	var mabel: Battle = _fight("lower_wick", ["MABEL"])
	_add_enemy(mabel, Vector2(60, 0))
	mabel.heavy()
	_run(mabel, 0.25)
	_check(1000.0 - mabel.enemies[0].health > Battle.ATTACK_DAMAGE * Battle.HEAVY_POWER * 2.0, "crunch")


## A fight with one enemy at this distance, after a heavy attack.
func _after_heavy(ids: Array[String], distance: float) -> Battle:
	var battle: Battle = _fight("lower_wick", ids)
	battle.health[0] = 50.0
	battle.players[0].position.x += 300.0
	_add_enemy(battle, Vector2(distance, 0))
	battle.heavy()
	_run(battle, Battle.HEAVY_STARTUP + 0.02)
	return battle


func _test_more_skills() -> void:
	var dog: Battle = _after_heavy(["BISCUIT"], 170.0)
	var from: float = dog.players[0].position.x
	_run(dog, 0.3)
	_check(dog.enemies[0].health < 1000.0 and dog.players[0].position.x > from + 90.0, "Biscuit charges through them")
	_check(_after_heavy(["MOCHI"], 60.0).health[0] >= 56.0, "Mochi heals when she lands on somebody")
	_check(_after_heavy(["MOCHI"], 400.0).health[0] < 51.0, "but not on the floor")
	_check(_after_heavy(["JUNIPER"], 60.0).veil_time > 0.0, "Juniper's flash makes attacks miss")
	_check(_after_heavy(["ALDRIC"], -100.0).enemies[0].health < 1000.0, "Aldric hits behind him, too")
	_check(_after_heavy(["MABEL"], -100.0).enemies[0].health == 1000.0, "nobody else does")
	var cat: Battle = _after_heavy(["CINNABAR"], 60.0)
	_check(cat.coins == 2, "Cinnabar steals crowns")
	cat.players[0].attack_wait = 0.0
	cat._hit_heavily(cat.enemies[0], cat.players[0])
	_check(cat.coins == 2, "until the pockets are empty")


func _test_party() -> void:
	for id: String in Battle.Creatures.ALL:
		var info: Dictionary = Battle.Creatures.ALL[id]
		_check(info["gifts"].size() > 0 and info["party"].size() == 1, "a skill, and something for the team: " + id)
		for text: String in [info["text"], "Team: " + info["party_text"]]:
			_check(StoryView.split_lines(text, 364.0, 13).size() == 1 and text.length() > 10, "it fits on the team page: " + text)
	var battle: Battle = _fight("lower_wick", ["KIKI", "BISCUIT"])
	_check(battle.party("fetch") > 0.0, "it works while somebody else is playing")
	battle.health[1] = 0.0
	_check(battle.party("fetch") == 0.0, "until its owner falls")
	var arena: Battle = Battle.new()
	arena.prepare(Battle.Mode.ARENA)
	arena.set_team(["MABEL", "BISCUIT"])
	_check(arena.party("fear") == 0.0 and arena._more(1, "speed") == 0.0, "none of it counts in the arena")


## Somebody else is playing, so that only the team's part shows.
func _with(id: String) -> Battle:
	var battle: Battle = _fight("lower_wick", ["KIKI" if id != "KIKI" else "OTIS", id])
	battle.players[0].position.x += 300.0
	return battle


## Somebody big is about to attack.
func _big_one(id: String) -> Battle:
	var battle: Battle = _fight("lower_wick", [id])
	battle.players[0].position.x += 300.0
	var enemy: Battle.Enemy = _add_enemy(battle, Vector2(60, 0), Battle.Kind.BRUTE)
	enemy.windup_time = 0.4
	return battle


func _test_big_ones_keep_going() -> void:
	var honk: Battle = _big_one("DUMPLING")
	honk._hit_heavily(honk.enemies[0], honk.players[0])
	_check(honk.enemies[0].knockback == Vector2.ZERO and honk.enemies[0].windup_time > 0.0, "a honk doesn't stop a big one that is attacking")
	honk.enemies[0].windup_time = 0.0
	honk._hit_heavily(honk.enemies[0], honk.players[0])
	_check(honk.enemies[0].knockback.x > 0.0, "but it pushes one that isn't")
	var crow: Battle = _big_one("AH_FOOK")
	crow._hit_heavily(crow.enemies[0], crow.players[0])
	_check(crow.enemies[0].frozen_time == 0.0, "neither does a crow")
	crow.enemies[0].windup_time = 0.0
	crow._hit_heavily(crow.enemies[0], crow.players[0])
	_check(crow.enemies[0].frozen_time > 1.0, "which freezes one that isn't")
	crow.enemies[0].frozen_time = 0.1
	crow._hit_heavily(crow.enemies[0], crow.players[0])
	_check(crow.enemies[0].frozen_time == 0.1, "but can't keep it frozen")


func _test_rope_for_somebody_else() -> void:
	var battle: Battle = _fight("lower_wick", ["KIKI", "CINNABAR", "BASIL"])
	var enemy: Battle.Enemy = _add_enemy(battle, Vector2(300, 0))
	battle._add_danger(enemy, battle.players[0].position, 10.0)
	battle.dangers[0].ties = true
	battle.hits_taken = 2
	battle._land(battle.dangers[0])
	_check(battle.health[2] < 100.0 and battle.players[0].tied_time == 0.0, "a rope that hits somebody else doesn't tie you")
	battle.players[0].invulnerable_time = 0.0
	battle._land(battle.dangers[0])
	_check(battle.players[0].tied_time > 0.0, "the next one does")


## 5_2 has no fight, and 5_3 starts with one.
func _test_two_players_into_a_fight() -> void:
	var main: Main = Main.new()
	main.start_level("5_2")
	_key_press(main, KEY_ENTER)
	main._end_story(false)
	_check(main.level == "5_3" and main.story.battle == main.battle, "the fight is there at once")
	_check(main.devices.size() == 2 and main.battle.players.size() == 2, "with everybody in it")
	main._process(1.0 / 60.0)
	main.sounds.free()
	main.free()


func _test_fetch() -> void:
	var battle: Battle = _with("BISCUIT")
	battle._add_pickup(battle.players[0].position + Vector2(250, 0), Battle.Loot.COIN)
	battle._add_pickup(battle.players[0].position + Vector2(250, 0), Battle.Loot.FOOD)
	_run(battle, 1.0)
	_check(battle.coins == 1 and battle.pickups.size() == 1, "Biscuit brings crowns, and leaves food while nobody is hurt")
	battle.health[0] = 20.0
	_run(battle, 1.0)
	_check(battle.pickups.is_empty() and battle.health[0] > 20.0, "then he brings that, too")
	var two: Battle = _with("BISCUIT")
	two.join()
	two.players[1].position = two.players[0].position + Vector2(200, 0)
	two.health[1] = 20.0
	two._add_pickup(two.players[0].position - Vector2(60, 0), Battle.Loot.FOOD)
	_run(two, 1.0)
	_check(two.pickups.is_empty() and two.health[1] > 20.0, "past somebody who doesn't need it")


func _test_yawn() -> void:
	var battle: Battle = _with("MOCHI")
	var enemy: Battle.Enemy = _add_enemy(battle, Vector2(300, 0))
	enemy.arrived = true
	battle.yawn_wait = battle.party("yawn")
	battle.update(0.01)
	_check(enemy.frozen_time > 2.0, "a yawn puts an enemy to sleep")


func _test_encore() -> void:
	var battle: Battle = _with("KIKI")
	var left: Array[float] = []
	for i: int in 3:
		var enemy: Battle.Enemy = _add_enemy(battle, Vector2(60, 0))
		enemy.mark = [Rules.Affinity.EMBER, Rules.Affinity.BLOOM, Rules.Affinity.GALE][i]
		enemy.mark_time = 3.0
		battle._hit(enemy, battle.players[0], 1.0, 0.0)
		left.append(battle.combo_cooldowns[battle.last_combo])
	_check(left[0] > 0.0 and left[1] > 0.0 and left[2] == 0.0, "every third combo is ready again at once")


func _test_alarm() -> void:
	var battle: Battle = _with("DUMPLING")
	var enemy: Battle.Enemy = _add_enemy(battle, Vector2(60, 0))
	enemy.windup_time = 0.3
	battle.damage_player(battle.players[0], 20.0)
	_check(enemy.knockback == Vector2.ZERO, "nobody is in trouble yet")
	battle.damage_player(battle.players[0], 50.0)
	_check(enemy.knockback.x > 0.0 and enemy.windup_time == 0.0, "Dumpling honks them away")


func _test_good_morning() -> void:
	var battle: Battle = _with("AH_FOOK")
	var enemy: Battle.Enemy = _add_enemy(battle, Vector2(60, 0))
	battle.swap(1)
	_check(enemy.is_airborne() or enemy.rise > 0.0, "whoever swaps in knocks them over")
	_check(battle.morning_wait > 0.0, "but not every time")


func _test_lesson() -> void:
	var battle: Battle = _with("BASIL")
	var enemy: Battle.Enemy = _add_enemy(battle, Vector2(60, 0))
	battle._strike(battle.players[0], 1.0, 0.0)
	var plain: float = 1000.0 - enemy.health
	battle.damage_player(battle.players[0], 5.0)
	battle._strike(battle.players[0], 1.0, 0.0)
	_check(is_equal_approx(1000.0 - enemy.health, plain * 3.0), "the hit after a mistake does double")
	battle._strike(battle.players[0], 1.0, 0.0)
	_check(is_equal_approx(1000.0 - enemy.health, plain * 4.0), "only the next one")
	var shield: Battle = _with("BASIL")
	var guard: Battle.Enemy = _add_enemy(shield, Vector2(60, 0), Battle.Kind.SHIELD)
	guard.face = -1.0
	shield.players[0].has_learned = true
	shield._strike(shield.players[0], 1.0, 0.0)
	_check(guard.health == 1000.0 and shield.players[0].has_learned, "a clank doesn't count")


func _test_scapegoat() -> void:
	var battle: Battle = _with("PIP")
	var enemy: Battle.Enemy = _add_enemy(battle, Vector2(300, 0))
	var friend: Battle.Enemy = _add_enemy(battle, Vector2(330, 0))
	enemy.lunge_time = 0.01
	enemy.lunge_direction = 1.0
	battle._update_lunge(enemy, 0.02)
	_check(friend.health == 980.0 and enemy.health == 1000.0, "whoever misses hits a friend")
	enemy.position = battle.players[0].position + Vector2(20, 0)
	friend.position = enemy.position + Vector2(20, 0)
	enemy.lunge_time = 0.1
	battle._update_lunge(enemy, 0.02)
	_check(friend.health == 980.0 and battle.health[0] < 100.0, "but not if it hits you")


func _test_interest() -> void:
	var battle: Battle = _with("OTIS")
	_add_enemy(battle, Vector2(60, 0))
	battle.players[0].streak = 8
	battle._strike(battle.players[0], 1.0, 0.0)
	_check(battle.coins == 0, "nine hits pay nothing")
	battle._strike(battle.players[0], 1.0, 0.0)
	_check(battle.coins == 2, "ten in a row do")


func _test_fear() -> void:
	var battle: Battle = _with("MABEL")
	var enemy: Battle.Enemy = _add_enemy(battle, Vector2(60, 0))
	var next: Battle.Enemy = _add_enemy(battle, Vector2(200, 0))
	next.arrived = true
	enemy.health = 0.0
	battle._clear_defeated()
	_check(next.frozen_time > 1.0, "the next one is too scared to move")
	next.frozen_time = 0.0
	var falling: Battle.Enemy = _add_enemy(battle, Vector2(80, 0))
	falling.arrived = true
	falling.health = 0.0
	falling.height = 50.0
	battle._scare_the_next(enemy)
	_check(next.frozen_time > 1.0 and falling.frozen_time == 0.0, "and not somebody who is falling already")


func _test_lantern() -> void:
	var battle: Battle = _with("JUNIPER")
	var enemy: Battle.Enemy = _add_enemy(battle, Vector2(60, 0))
	battle._strike(battle.players[0], 1.0, 0.0)
	var plain: float = 1000.0 - enemy.health
	battle.health[0] = 50.0
	battle.lantern_wait = battle.party("lantern")
	battle.freeze_time = 0.0
	battle.update(0.5)
	_check(battle.lantern_time > 0.0, "Juniper hands over the lantern")
	battle.update(0.5)
	_check(battle.health[0] > 51.5, "which heals")
	enemy.position = battle.players[0].position + Vector2(60, 0)
	var before: float = enemy.health
	battle._strike(battle.players[0], 1.0, 0.0)
	_check(is_equal_approx(before - enemy.health, plain * Battle.LANTERN_POWER), "and hits harder")


func _test_blame() -> void:
	var battle: Battle = _fight("lower_wick", ["CINNABAR", "KIKI", "OTIS"])
	battle.health[1] = 40.0
	for i: int in 3:
		battle.damage_player(battle.players[0], 10.0)
	_check(battle.health == [80.0, 40.0, 90.0], "every third hit lands on whoever looks healthiest")
	battle.health = [100.0, 4.0, 3.0]
	battle.hits_taken = 2
	battle.damage_player(battle.players[0], 50.0)
	_check(battle.health == [100.0, 1.0, 3.0], "but nobody falls from it")
	var dog: Battle = _fight("lower_wick", ["BISCUIT", "CINNABAR"])
	for i: int in 3:
		dog.damage_player(dog.players[0], 10.0)
	_check(dog.health == [70.0, 100.0], "and it never lands on Cinnabar")


func _test_catch() -> void:
	var battle: Battle = _fight("lower_wick", ["BISCUIT", "ALDRIC"])
	battle.damage_player(battle.players[0], 999.0)
	_check(battle.health[0] == 30.0 and battle.players[0].active == 0, "Aldric catches whoever falls")
	battle.damage_player(battle.players[0], 999.0)
	_check(battle.health[0] == 0.0 and battle.players[0].active == 1, "once in a fight")
	var alone: Battle = _fight("lower_wick", ["ALDRIC", "BISCUIT"])
	alone.damage_player(alone.players[0], 999.0)
	_check(alone.health[0] == 0.0, "but nobody catches Aldric")


func _test_story_fights_keep_their_powers() -> void:
	_check(is_equal_approx(_fight("aldric")._gift(0, "guard"), 0.55) and _fight("aldric")._gift(0, "leap") == 0.0, "Aldric is as strong as ever in his own fight")
	_check(is_equal_approx(_fight("truth")._gift(0, "speed"), 0.8) and _fight("truth").party("blame") == 0.0, "so is Cinnabar")


func _test_after_the_end() -> void:
	var progress: Progress = Progress.new()
	progress.finish("10_4")
	_check(not progress.creatures.has("CINNABAR"), "the story isn't over yet")
	progress.finish(Main.Levels.last_scene())
	_check(progress.creatures == ["BISCUIT", "CINNABAR", "ALDRIC"], "two more can join after the end")
	var older: Progress = Progress.new()
	older.read_text('{"beaten": {"10_5": 1}, "creatures": ["BISCUIT"], "team": ["BISCUIT"]}')
	_check(older.creatures.has("ALDRIC") and older.team == ["BISCUIT"], "also with a save from before")
	var main: Main = Main.new()
	main.start_level(Main.Levels.last_scene())
	main._end_story(false)
	_check(main.in_menu and main.menu.message.contains("Aldric") and main.progress.creatures.has("CINNABAR"), "and the map says so")
	main.sounds.free()
	main.free()


func _test_levels_and_health() -> void:
	var battle: Battle = Battle.new()
	battle.prepare(Battle.Mode.STREET)
	battle.set_team(["BISCUIT", "MOCHI"], {"MOCHI": 3})
	_check(battle.health == [100.0, 116.0], "trained creatures have more health")
	battle.players[0].active = 1
	_add_enemy(battle, Vector2(60, 0))
	battle.attack()
	_check(1000.0 - battle.enemies[0].health > Battle.ATTACK_DAMAGE * 1.15, "and hit harder")


func _test_shield() -> void:
	var battle: Battle = _fight("lower_wick")
	var enemy: Battle.Enemy = _add_enemy(battle, Vector2(60, 0), Battle.Kind.SHIELD)
	enemy.attack_wait = 99.0
	battle.attack()
	_check(enemy.health == 1000.0, "a shield stops light attacks")
	enemy.face = 1.0
	_run(battle, 0.0)
	battle.players[0].attack_wait = 0.0
	battle.attack()
	_check(enemy.health < 1000.0, "but not from behind")
	enemy.face = -1.0
	enemy.health = 1000.0
	battle.players[0].attack_wait = 0.0
	battle.attack()
	_check(enemy.health < 1000.0 and enemy.is_airborne(), "and the third one throws it anyway")


func _test_thrower() -> void:
	var battle: Battle = _fight("lower_wick")
	var enemy: Battle.Enemy = _add_enemy(battle, Vector2(300, 0), Battle.Kind.THROWER)
	enemy.arrived = true
	enemy.attack_wait = 0.0
	_run(battle, Battle.ENEMY_WINDUP + 0.1)
	_check(battle.dangers.size() == 1 and battle.dangers[0].position == battle.players[0].position, "it throws from far away, at a marked spot")
	_run(battle, Battle.DANGER_TIME)
	_check(battle.health[0] == 100.0 - Battle.THROWER_DAMAGE, "which hurts whoever stays")
	battle._add_danger(enemy, battle.players[0].position, 9.0)
	_run(battle, Battle.DANGER_TIME + 0.1, Vector2.RIGHT)
	_check(battle.health[0] == 100.0 - Battle.THROWER_DAMAGE, "and misses whoever moves")
	var pip: Battle = _fight("lower_wick", ["PIP"])
	var thief: Battle.Enemy = _add_enemy(pip, Vector2(300, 0), Battle.Kind.THROWER)
	pip._add_danger(thief, pip.players[0].position, 9.0)
	_run(pip, Battle.DANGER_TIME + 0.1)
	_check(pip.health[0] == 100.0 and thief.health < 1000.0, "Pip gives it back")


func _test_ropes() -> void:
	var battle: Battle = _boss_fight("together1")
	battle._add_danger(battle.boss(), battle.players[0].position, 5.0)
	battle.boss().attack_wait = 99.0
	_run(battle, Battle.DANGER_TIME + 0.1)
	_check(battle.players[0].tied_time > 1.5 and not battle.jump(), "a rope ties you up")
	for i: int in 6:
		_run(battle, 0.13)
		battle.attack()
	_check(battle.players[0].tied_time <= 0.0, "struggling gets you out faster")


func _test_lure() -> void:
	var battle: Battle = _boss_fight("together2")
	var boss: Battle.Enemy = battle.boss()
	_check(battle.things.size() == 4, "there are heavy things about")
	_add_popupless_hit(battle)
	_check(boss.health > boss.max_health * 0.99, "it shrugs off most hits")
	battle._add_danger(boss, battle.things[0].position, 5.0)
	_run(battle, Battle.DANGER_TIME + 0.1)
	_check(boss.open_time > 0.0 and battle.tricks_done == 1, "it grabs the anchor instead, and is stuck")
	var before: float = boss.health
	_add_popupless_hit(battle)
	_check(before - boss.health >= Battle.ATTACK_DAMAGE * Battle.OPEN_POWER - 0.1, "and now it is easy to hurt")


func _add_popupless_hit(battle: Battle) -> void:
	battle.boss().position = battle.players[0].position + Vector2(70, 0)
	battle.players[0].attack_wait = 0.0
	battle.players[0].string_time = 0.0
	battle.attack()


func _test_choose() -> void:
	var battle: Battle = _boss_fight("free2")
	_run(battle, Battle.BOSS_WINDUP + 0.2)
	_check(battle.dangers.size() == 2 and battle.boss().open_time > 0.0, "two cages, and it can't choose between them")


func _test_prompt_trick() -> void:
	var battle: Battle = _boss_fight("help2")
	_check(battle.prompt() == "", "nothing to press yet")
	_run(battle, 0.3)
	_check(battle.prompt() == "PLEASE HOLD" and battle.heavy(), "the hammer is up")
	_check(battle.boss().open_time > 0.0 and battle.boss().health < battle.boss().max_health, "it hits its own head")
	_check(battle.players[0].heavy_time == 0.0 and battle.prompt() == "", "instead of a heavy attack")


func _test_ignored_trick() -> void:
	var battle: Battle = _boss_fight("blame2")
	_run(battle, 0.3)
	_check(battle.prompt() == "BLAME" and battle.heavy(), "the prompt is still there")
	_check(battle.boss().open_time == 0.0 and battle.boss().health == battle.boss().max_health, "but it doesn't work any more")


func _test_die() -> void:
	var early: Battle = _boss_fight("mirror2")
	_run(early, 0.2)
	early.heavy()
	_check(early.health[0] < 100.0 and early.boss().open_time == 0.0, "nobody has even hit you yet")
	var good: Battle = _boss_fight("mirror2")
	_run(good, Battle.BOSS_WINDUP - 0.2)
	good.heavy()
	_check(good.health[0] == 100.0 and good.boss().open_time > 0.0, "a good death, at the last moment")


func _test_copy() -> void:
	var battle: Battle = _boss_fight("mirror1")
	battle.swap(1)
	_check(battle.boss().open_time > 0.0, "a swap confuses somebody who copies you")
	battle.boss().open_time = 0.0
	_run(battle, 1.0)
	battle.swap(0)
	_check(battle.boss().open_time <= 0.0, "but not every time")


func _test_coin() -> void:
	var battle: Battle = _boss_fight("coins")
	for i: int in 2:
		_check(battle.prompt() == "DROP A COIN" and battle.heavy() and battle.coin == Vector2.INF, "Cinnabar won't drop a coin")
		battle.boss().trick_wait = 0.0
	battle.heavy()
	_check(battle.coin != Vector2.INF, "not until the third time")
	_run(battle, 2.5)
	_check(battle.coin == Vector2.INF and battle.boss().open_time > 0.0, "the boss has to go and pick it up")
	battle.boss().open_time = 0.0
	battle.boss().trick_wait = 0.0
	_check(battle.prompt() == "SHAKE STERLING", "and then there is a better idea")


func _test_still() -> void:
	var still: Battle = _boss_fight("hug2")
	_run(still, Battle.BOSS_WINDUP + 0.1)
	_check(still.health[0] == 100.0 and still.boss().open_time > 0.0, "nobody moved, so there is nobody to save")
	var restless: Battle = _boss_fight("hug2")
	_run(restless, Battle.BOSS_WINDUP + 0.1, Vector2.UP)
	_check(restless.health[0] < 100.0 and restless.boss().open_time == 0.0, "whoever moves gets a hug")
	var busy: Battle = _boss_fight("hug2")
	_run(busy, Battle.BOSS_WINDUP - 0.1)
	busy.heavy()
	_run(busy, 0.2)
	var basil: Battle = _boss_fight("hug2", ["BASIL"])
	_run(basil, Battle.BOSS_WINDUP + 0.1, Vector2.UP)
	_check(basil.health[0] < 100.0 and basil.boss().health < 1000.0, "nobody hugs Basil for free")
	_check(busy.health[0] < 100.0 and busy.boss().open_time == 0.0, "a heavy attack isn't sitting still")


func _test_honk() -> void:
	var battle: Battle = _boss_fight("chase")
	_check(battle.names == ["SIR_ALDRIC"], "everybody is inside one suit of armour")
	battle.boss().position = battle.players[0].position + Vector2(80, 0)
	battle.heavy()
	_run(battle, 0.25)
	_check(battle.boss().open_time > 0.0, "HONK")


func _test_shame() -> void:
	var battle: Battle = _boss_fight("good_name")
	_add_popupless_hit(battle)
	_check(battle.boss().health == 1000.0 - 80.0, "every hit only cracks a statue")
	_run(battle, 0.1)
	_add_popupless_hit(battle)
	_check(battle.boss().health == 1000.0 - 80.0, "however fast they come")
	battle.boss().trick_wait = 0.0
	battle.boss().windup_time = 0.5
	_add_popupless_hit(battle)
	_check(battle.boss().health == 1000.0 - 160.0 and battle.boss().windup_time == 0.5, "but hits don't stop its attack")


func _test_interrupt() -> void:
	var battle: Battle = _boss_fight("truth")
	_run(battle, 0.3)
	_check(battle.boss().windup_time > 0.0 and battle.shout == "THE CAT DIDN’T—", "it starts to speak")
	for i: int in 3:
		_add_popupless_hit(battle)
	_check(battle.boss().health < 1000.0 and battle.boss().windup_time == 0.0, "three hits shut it up")
	battle.boss().attack_wait = 0.0
	_run(battle, 0.5)
	_run(battle, Battle.SPEAK_TIME[0])
	_check(battle.boss().health == 1000.0 and battle.sentences == 1, "if it finishes, that didn't happen, and it starts again")
	var hard: Battle = Battle.new()
	hard.prepare(Battle.Mode.STREET, 2)
	hard.set_team(["MOCHI"])
	hard.load_fight("truth")
	_walk_to_gang(hard)
	_check(hard.boss().nerve == Battle.NERVE + 2, "harder difficulties take more hits")
	hard.boss().move = "speak"
	_check(hard.windup_of(hard.boss()) < Battle.SPEAK_TIME[0], "and give less time")


func _test_line_after_a_sentence() -> void:
	var story: Story = Story.new(StoryScript.new("bark lose CINNABAR: That didn’t happen.\nfight truth LAST VOW\nANNA: Done.").steps)
	story.battle = _boss_fight("truth")
	story.update(0.1, Vector2.ZERO, false, false)
	_check(story.bark.is_empty(), "nothing has gone wrong yet")
	story.battle.sentences = 1
	story.update(0.1, Vector2.ZERO, false, false)
	_check(story.bark.get("text") == "That didn’t happen.", "the line for losing comes when the last boss finishes a sentence")


func _test_growth() -> void:
	var battle: Battle = _fight("aldric")
	_check(battle.names == ["ALDRIC"] and battle.growth == 1, "Aldric starts at level 1")
	_walk_to_gang(battle)
	_beat_gang(battle)
	_check(battle.growth > 5, "and gets better with every one that falls")
	for i: int in battle.gangs().size() - 1:
		_walk_to_gang(battle)
		_beat_gang(battle)
	_check(battle.growth == 99 and battle.cleared, "up to 99")


func _test_boss_charms() -> void:
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 3
	var progress: Progress = Progress.new()
	for chapter: int in range(1, 11):
		var own: int = 0
		for i: int in 200:
			var found: String = progress.roll(rng, 2, chapter)
			var from: int = Progress.CHARMS[found].get("chapter", 0)
			_check(from == 0 or from == chapter, "bosses don't swap charms")
			own += int(from == chapter)
		_check(own > 40, "every boss has a charm of its own")
	_check(progress.price("susan") == 0, "which the shop never sells")


func _test_nobody_hides() -> void:
	var battle: Battle = _fight("lower_wick")
	var enemy: Battle.Enemy = _add_enemy(battle, Vector2(0, 0), Battle.Kind.THROWER)
	battle.players[0].position.x = battle.camera_x + Battle.EDGE
	enemy.position.x = battle.camera_x - 200.0
	_run(battle, 5.0)
	_check(enemy.arrived, "a thrower never stays outside the screen")


## With the creatures that have joined by then, and no charms.
func _test_every_fight_can_be_won() -> void:
	var team: Array[String] = ["BISCUIT"]
	for chapter: int in Main.Levels.CHAPTERS.size():
		for number: int in Main.Levels.CHAPTERS[chapter]["scenes"].size():
			var file: String = Main.Levels.SCENE_FILE % Main.Levels.scene_id(chapter, number)
			for step: Dictionary in StoryScript.new(FileAccess.get_file_as_string(file)).steps:
				if step["op"] == "join":
					team.append(step["words"][0])
				elif step["op"] == "fight" and step["id"] != "intro":
					var four: Array[String] = []
					four.assign(team.slice(-Progress.MAX_TEAM))
					var wins: int = 0
					for i: int in 2:
						wins += int(Bot.new(_fight(step["id"], four), i, 0.8).play(200.0))
					_check(wins > 0, "the fight can be won: " + step["id"])
