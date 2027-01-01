extends RefCounted
## The whole fight as plain data. main.gd only reads input and draws it.
## It is a side-on brawler: x is along the street, y is depth (further down is nearer), height is up.

const Rules = preload("res://scripts/combat_rules.gd")

## What the intro fight is teaching right now.
enum Lesson { NONE, ATTACK, DODGE }
enum Kind { GRUNT, BRUTE }
enum Loot { COIN, FOOD }

const VIEW_WIDTH: float = 960.0
const FLOOR_TOP: float = 300.0
const FLOOR_BOTTOM: float = 500.0
const START: Vector2 = Vector2(160, 400)
## The camera keeps the player this far from the left edge of the screen.
const CAMERA_LEAD: float = 400.0
## Faster than walking, so the camera slides to catch up after a fight.
const CAMERA_SPEED: float = 480.0
const EDGE: float = 24.0
## Enemies may stand this far off screen, so that they can walk in.
const OFFSCREEN: float = 80.0
## The screen stops at each "at" until the whole gang is beaten.
const GANGS: Array[Dictionary] = [
	{"at": 150.0, "grunts": 3, "brutes": 0},
	{"at": 850.0, "grunts": 4, "brutes": 0},
	{"at": 1550.0, "grunts": 2, "brutes": 1},
	{"at": 2250.0, "grunts": 6, "brutes": 0},
	{"at": 2950.0, "grunts": 3, "brutes": 2},
]
const STAGE_LENGTH: float = 3910.0
const GRAVITY: float = 1700.0
const JUMP_SPEED: float = 600.0
## Attacks pass underneath anybody higher than this.
const JUMP_CLEARS: float = 40.0
const MAX_HEALTH: float = 100.0
const MOVE_SPEED: float = 260.0
const ATTACK_REACH: float = 95.0
const ATTACK_BEHIND: float = 20.0
const ATTACK_DEPTH: float = 32.0
## More than a full jump, so a jump attack always reaches the ground.
const ATTACK_HEIGHT: float = 115.0
const ATTACK_DAMAGE: float = 12.0
const ATTACK_COOLDOWN: float = 0.24
## Three light attacks in a row. The third one throws the enemy.
const STRING_LENGTH: int = 3
const STRING_WINDOW: float = 0.5
const FINISHER_COOLDOWN: float = 0.45
const FINISHER_POWER: float = 1.5
const FINISHER_LIFT: float = 260.0
const HEAVY_STARTUP: float = 0.2
const HEAVY_COOLDOWN: float = 0.65
const HEAVY_POWER: float = 1.5
const HEAVY_LIFT: float = 620.0
## Hitting an enemy in the air keeps it up, but only this many times.
const JUGGLE_LIFT: float = 300.0
const JUGGLE_LIMIT: int = 5
const COMBO_LIFT: float = 320.0
const DOWN_TIME: float = 0.7
const SWAP_ATTACK_DELAY: float = 0.1
const SWAP_COOLDOWN: float = 0.8
## A swap pressed this close to the end of the cooldown still happens.
const SWAP_BUFFER: float = 0.3
const ENEMY_SPEED: float = 90.0
const ENEMY_HEALTH: float = 60.0
const ENEMY_HEALTH_PER_GANG: float = 6.0
const ENEMY_DAMAGE: float = 8.0
const ENEMY_ATTACK_COOLDOWN: float = 1.2
const ENEMY_REACH: float = 36.0
const ENEMY_DEPTH: float = 26.0
const ENEMY_LUNGE_RANGE: float = 110.0
## Only this many enemies attack at once. The rest wait for their turn.
const MAX_ATTACKERS: int = 2
const ENEMY_SPACING: Vector2 = Vector2(44, 34)
## Enemies further away than this run to catch up.
const ENEMY_RUN_RANGE: float = 260.0
const ENEMY_RUN: float = 2.6
const BRUTE_HEALTH: float = 200.0
const BRUTE_DAMAGE: float = 16.0
const BRUTE_SPEED: float = 60.0
const HURT_INVULNERABLE: float = 0.5
const PICKUP_RANGE: Vector2 = Vector2(40, 28)
const BRUTE_COINS: int = 5
const FOOD_HEAL: float = 40.0
const ENEMY_WINDUP: float = 0.45
const ENEMY_LUNGE_TIME: float = 0.2
const ENEMY_LUNGE_SPEED: float = 620.0
const ENEMY_SPAWN_WAIT: float = 0.8
const ENEMY_STAGGER_WAIT: float = 0.5
const DODGE_TIME: float = 0.18
const DODGE_SPEED: float = 780.0
const DODGE_INVULNERABLE: float = 0.25
const DODGE_COOLDOWN: float = 0.7
const HIT_KNOCKBACK: float = 120.0
const COMBO_KNOCKBACK: float = 320.0
const KNOCKBACK_FRICTION: float = 1200.0
const HIT_FREEZE: float = 0.03
const COMBO_FREEZE: float = 0.08
const FLASH_TIME: float = 0.1
const POPUP_TIME: float = 0.6
const INTRO_TOUGH_HEALTH: float = 120.0
const INTRO_STAGGER: float = 0.9
const AREA_RADIUS: float = 140.0
const FIRESTORM_DAMAGE: float = 20.0
const SPRING_RAIN_HEAL: float = 5.0


class Enemy:
	var kind: Kind = Kind.GRUNT
	var position: Vector2 = Vector2.ZERO
	var health: float = 0.0
	var max_health: float = ENEMY_HEALTH
	var mark: int = -1
	var mark_time: float = 0.0
	var burn_time: float = 0.0
	var frozen_time: float = 0.0
	var attack_wait: float = ENEMY_SPAWN_WAIT
	var windup_time: float = 0.0
	var lunge_time: float = 0.0
	var lunge_direction: float = 0.0
	var height: float = 0.0
	var rise: float = 0.0
	var juggles: int = 0
	var down_time: float = 0.0
	var knockback: Vector2 = Vector2.ZERO
	var flash_time: float = 0.0
	## Still rising from the ground: it cannot act or be hit.
	var waiting: bool = false
	## Has walked on to the screen, and can't be knocked off it again.
	var arrived: bool = false

	func is_airborne() -> bool:
		return height > 0.0 or rise > 0.0

	func can_be_hit() -> bool:
		return not waiting and down_time <= 0.0


class Pickup:
	var position: Vector2 = Vector2.ZERO
	var loot: Loot = Loot.COIN


## A short floating text, such as a damage number.
class FloatingText:
	var position: Vector2 = Vector2.ZERO
	var text: String = ""
	var affinity: int = -1
	var time: float = POPUP_TIME


var team: Array[int] = []
var health: Array[float] = []
var enemies: Array[Enemy] = []
var active: int = 0
var position: Vector2 = START
var height: float = 0.0
var rise: float = 0.0
## 1 when facing right, -1 when facing left.
var face: float = 1.0
var camera_x: float = 0.0
## How many gangs have shown up so far.
var gang: int = 0
var pickups: Array[Pickup] = []
var coins: int = 0
## How far into the three light attacks the player is.
var string_step: int = 0
var string_time: float = 0.0
var heavy_time: float = 0.0
var intro: bool = false
var cleared: bool = false
var lesson: Lesson = Lesson.NONE
var windups_started: int = 0
var attack_wait: float = 0.0
var swap_wait: float = 0.0
var queued_swap: int = -1
var veil_time: float = 0.0
var facing: Vector2 = Vector2.RIGHT
var dodge_time: float = 0.0
var dodge_wait: float = 0.0
var invulnerable_time: float = 0.0
var freeze_time: float = 0.0
var swing_time: float = 0.0
var hurt_time: float = 0.0
var popups: Array[FloatingText] = []
var last_combo: String = ""
var combo_message_time: float = 0.0
var combo_cooldowns: Dictionary = {}
var bonus: Dictionary = {}
var rng: RandomNumberGenerator = RandomNumberGenerator.new()


func _init(new_team: Array = [0, 1, 2, 3], is_intro: bool = false) -> void:
	team.assign(new_team)
	for i: int in team.size():
		health.append(MAX_HEALTH)
	bonus = Rules.team_bonus(team)
	intro = is_intro
	if intro:
		_spawn_intro()


func stage_length() -> float:
	return VIEW_WIDTH if intro else STAGE_LENGTH


## Nothing left to fight here, and more of the street ahead.
func can_go_on() -> bool:
	return enemies.is_empty() and not cleared and not is_over()


func _spawn_gang() -> void:
	var plan: Dictionary = GANGS[gang]
	gang += 1
	var grunts: int = plan["grunts"]
	var count: int = grunts + int(plan["brutes"])
	for i: int in count:
		var enemy: Enemy = Enemy.new()
		if i >= grunts:
			enemy.kind = Kind.BRUTE
		enemy.max_health = BRUTE_HEALTH if enemy.kind == Kind.BRUTE else ENEMY_HEALTH
		enemy.max_health += ENEMY_HEALTH_PER_GANG * (gang - 1)
		enemy.health = enemy.max_health
		# Every third one comes from behind.
		var from_left: bool = i % 3 == 2
		var depth: float = lerpf(FLOOR_TOP + 20.0, FLOOR_BOTTOM - 20.0, (i + 0.5) / count)
		enemy.position = Vector2(camera_x + (-OFFSCREEN if from_left else VIEW_WIDTH + OFFSCREEN), depth)
		enemies.append(enemy)


## One harmless enemy to practise attacking on, then two tougher ones that lunge.
func _spawn_intro() -> void:
	lesson = Lesson.ATTACK
	for at: Vector2 in [Vector2(420, 400), Vector2(640, 340), Vector2(640, 460)]:
		var enemy: Enemy = Enemy.new()
		enemy.position = at
		enemy.waiting = not enemies.is_empty()
		enemy.max_health = INTRO_TOUGH_HEALTH if enemy.waiting else ENEMY_HEALTH
		enemy.health = enemy.max_health
		enemies.append(enemy)


func _wake_waiting() -> void:
	lesson = Lesson.DODGE
	for i: int in enemies.size():
		enemies[i].waiting = false
		# Take turns, so one dodge never has to beat two lunges.
		enemies[i].attack_wait = ENEMY_SPAWN_WAIT + INTRO_STAGGER * i


func is_over() -> bool:
	return health.max() <= 0.0


func update(delta: float, move: Vector2) -> void:
	if is_over():
		return
	# A landed hit stops the whole fight for a moment.
	if freeze_time > 0.0:
		freeze_time -= delta
		return
	if dodge_time > 0.0:
		_move_player(facing * DODGE_SPEED * minf(delta, dodge_time))
	elif heavy_time <= 0.0:
		if move != Vector2.ZERO:
			facing = move.normalized()
		if move.x != 0.0:
			face = signf(move.x)
		_move_player(move.limit_length(1.0) * MOVE_SPEED * delta)
	if height > 0.0 or rise > 0.0:
		height = maxf(0.0, height + rise * delta)
		rise = rise - GRAVITY * delta if height > 0.0 else 0.0
	dodge_time = maxf(0.0, dodge_time - delta)
	dodge_wait = maxf(0.0, dodge_wait - delta)
	invulnerable_time = maxf(0.0, invulnerable_time - delta)
	swing_time = maxf(0.0, swing_time - delta)
	hurt_time = maxf(0.0, hurt_time - delta)
	_update_popups(delta)
	attack_wait = maxf(0.0, attack_wait - delta)
	string_time = maxf(0.0, string_time - delta)
	if heavy_time > 0.0:
		heavy_time -= delta
		if heavy_time <= 0.0:
			_strike(HEAVY_POWER, HEAVY_LIFT)
	swap_wait = maxf(0.0, swap_wait - delta)
	if swap_wait <= 0.0 and queued_swap >= 0:
		swap(queued_swap)
	veil_time = maxf(0.0, veil_time - delta)
	combo_message_time = maxf(0.0, combo_message_time - delta)
	for combo: String in combo_cooldowns:
		combo_cooldowns[combo] = maxf(0.0, float(combo_cooldowns[combo]) - delta)
	for enemy: Enemy in enemies:
		_update_enemy(enemy, delta)
	_spread_out(delta)
	_clear_defeated()
	_collect_pickups()
	_update_camera(delta)


## The screen only ever scrolls forwards, and it stops while there is a gang to beat.
func _update_camera(delta: float) -> void:
	if intro or not enemies.is_empty():
		return
	var limit: float = stage_length() - VIEW_WIDTH
	if gang < GANGS.size():
		limit = GANGS[gang]["at"]
	var goal: float = clampf(position.x - CAMERA_LEAD, camera_x, maxf(camera_x, limit))
	camera_x = move_toward(camera_x, goal, CAMERA_SPEED * delta)
	if gang < GANGS.size() and camera_x >= limit:
		_spawn_gang()


func jump() -> bool:
	if is_over() or height > 0.0 or rise > 0.0 or dodge_time > 0.0 or heavy_time > 0.0:
		return false
	rise = JUMP_SPEED
	return true


## Dash in the held direction, or the last one moved in. Nothing hits you during it.
func dodge(move: Vector2 = Vector2.ZERO) -> bool:
	if is_over() or dodge_wait > 0.0 or height > 0.0 or rise > 0.0:
		return false
	if move != Vector2.ZERO:
		facing = move.normalized()
	if facing.x != 0.0:
		face = signf(facing.x)
	heavy_time = 0.0
	dodge_time = DODGE_TIME
	dodge_wait = DODGE_COOLDOWN
	invulnerable_time = DODGE_INVULNERABLE
	if lesson == Lesson.DODGE and enemies.any(_is_attacking):
		lesson = Lesson.NONE
	return true


func _is_attacking(enemy: Enemy) -> bool:
	return enemy.windup_time > 0.0 or enemy.lunge_time > 0.0


## A light attack. Three in a row end in a throw.
func attack() -> int:
	if is_over() or attack_wait > 0.0 or dodge_time > 0.0 or heavy_time > 0.0:
		return 0
	if string_time <= 0.0:
		string_step = 0
	string_step = string_step % STRING_LENGTH + 1
	var finisher: bool = string_step == STRING_LENGTH
	attack_wait = FINISHER_COOLDOWN if finisher else ATTACK_COOLDOWN
	string_time = 0.0 if finisher else STRING_WINDOW
	return _strike(FINISHER_POWER, FINISHER_LIFT) if finisher else _strike(1.0, 0.0)


## Slow to start, but it throws enemies into the air. Getting hit first cancels it.
func heavy() -> bool:
	if is_over() or attack_wait > 0.0 or dodge_time > 0.0 or heavy_time > 0.0 or height > 0.0 or rise > 0.0:
		return false
	heavy_time = HEAVY_STARTUP
	attack_wait = HEAVY_COOLDOWN
	string_time = 0.0
	return true


func _strike(power: float, lift: float) -> int:
	swing_time = FLASH_TIME
	var affinity: int = team[active]
	var attack_power: Array = bonus["attack_power"]
	var damage: float = ATTACK_DAMAGE * power * float(attack_power[affinity])
	var hits: int = 0
	for enemy: Enemy in enemies:
		if enemy.can_be_hit() and _in_reach(enemy):
			_hit(enemy, affinity, damage, lift)
			hits += 1
	_clear_defeated()
	return hits


## In front of the player, at about the same depth and height.
func _in_reach(enemy: Enemy) -> bool:
	var ahead: float = (enemy.position.x - position.x) * face
	return (
		ahead >= -ATTACK_BEHIND and ahead <= ATTACK_REACH
		and absf(enemy.position.y - position.y) <= ATTACK_DEPTH
		and absf(enemy.height - height) <= ATTACK_HEIGHT
	)


func swap(index: int) -> bool:
	if index < 0 or index >= team.size() or index == active or health[index] <= 0.0:
		return false
	if swap_wait > 0.0:
		if swap_wait <= SWAP_BUFFER:
			queued_swap = index
		return false
	queued_swap = -1
	active = index
	swap_wait = SWAP_COOLDOWN
	if heavy_time <= 0.0:
		attack_wait = minf(attack_wait, SWAP_ATTACK_DELAY)
	return true


func damage_active(amount: float) -> void:
	health[active] = maxf(0.0, health[active] - amount)
	hurt_time = FLASH_TIME
	heavy_time = 0.0
	invulnerable_time = maxf(invulnerable_time, HURT_INVULNERABLE)
	if health[active] > 0.0:
		return
	for i: int in team.size():
		if health[i] > 0.0:
			active = i
			return


## A hit marks the enemy. Hitting it again with another affinity sets off the combo.
func _hit(enemy: Enemy, affinity: int, damage: float, lift: float) -> void:
	_damage_enemy(enemy, damage, affinity)
	freeze_time = maxf(freeze_time, HIT_FREEZE)
	# Plain hits don't stop an attack that has started, and nothing but a combo stops a brute.
	if enemy.health <= 0.0:
		_throw(enemy, maxf(lift, FINISHER_LIFT))
	elif lift > 0.0 and enemy.kind != Kind.BRUTE:
		_throw(enemy, lift)
	elif enemy.is_airborne():
		_throw(enemy, JUGGLE_LIFT)
	elif not _is_attacking(enemy):
		_knock_back(enemy, HIT_KNOCKBACK)
	var combo: String = ""
	if enemy.mark_time > 0.0:
		combo = Rules.combo_for(enemy.mark, affinity)
	if combo != "" and float(combo_cooldowns.get(combo, 0.0)) <= 0.0:
		enemy.mark = -1
		enemy.mark_time = 0.0
		var cooldown: float = Rules.COMBO_COOLDOWN
		if combo == str(bonus["fast_combo"]):
			cooldown *= 0.5
		combo_cooldowns[combo] = cooldown
		_apply_combo(combo, enemy)
	else:
		enemy.mark = affinity
		enemy.mark_time = Rules.MARK_DURATION


func _apply_combo(combo: String, target: Enemy) -> void:
	var power: float = float(bonus["combo_power"])
	last_combo = combo
	combo_message_time = 1.2
	freeze_time = maxf(freeze_time, COMBO_FREEZE)
	_stagger(target)
	match combo:
		"Firestorm":
			for enemy: Enemy in _near(target.position):
				_damage_enemy(enemy, FIRESTORM_DAMAGE * power, Rules.Affinity.EMBER)
				_stagger(enemy)
		"Steam Veil":
			veil_time = 4.0 * power
		"Wildfire":
			target.burn_time = 4.0 * power
		"Frost Gust":
			target.frozen_time = 2.0 * power
		"Spring Rain":
			for i: int in team.size():
				if health[i] > 0.0:
					health[i] = minf(MAX_HEALTH, health[i] + SPRING_RAIN_HEAL * power)
		"Pollen Burst":
			for enemy: Enemy in _near(target.position):
				enemy.frozen_time = maxf(enemy.frozen_time, 1.5 * power)
				_stagger(enemy)


func _damage_enemy(enemy: Enemy, amount: float, affinity: int) -> void:
	enemy.health -= amount
	enemy.flash_time = FLASH_TIME
	_add_popup(enemy.position - Vector2(0, enemy.height), str(roundi(amount)), affinity)


## Combos knock an enemy away and cancel the attack it was making.
func _stagger(enemy: Enemy) -> void:
	enemy.windup_time = 0.0
	enemy.lunge_time = 0.0
	enemy.attack_wait = maxf(enemy.attack_wait, ENEMY_STAGGER_WAIT)
	if enemy.kind == Kind.BRUTE:
		_knock_back(enemy, COMBO_KNOCKBACK)
	else:
		_throw(enemy, COMBO_LIFT)


## Sends an enemy up and away. It lands on its back.
func _throw(enemy: Enemy, lift: float) -> void:
	enemy.windup_time = 0.0
	enemy.lunge_time = 0.0
	_knock_back(enemy, COMBO_KNOCKBACK if lift < HEAVY_LIFT else HIT_KNOCKBACK)
	if enemy.is_airborne():
		enemy.juggles += 1
		if enemy.juggles > JUGGLE_LIMIT:
			return
	enemy.rise = maxf(enemy.rise, lift)


func _knock_back(enemy: Enemy, speed: float) -> void:
	var side: float = signf(enemy.position.x - position.x)
	enemy.knockback = Vector2((face if side == 0.0 else side) * speed, 0.0)


func _add_popup(at: Vector2, text: String, affinity: int = -1) -> void:
	var popup: FloatingText = FloatingText.new()
	# Stack numbers that would cover each other.
	for other: FloatingText in popups:
		if absf(other.position.x - at.x) < 30.0 and absf(other.position.y - at.y) < 18.0:
			at.y = other.position.y - 18.0
	popup.position = at
	popup.text = text
	popup.affinity = affinity
	popups.append(popup)


func _update_popups(delta: float) -> void:
	for i: int in range(popups.size() - 1, -1, -1):
		popups[i].time -= delta
		if popups[i].time <= 0.0:
			popups.remove_at(i)


func _move_player(offset: Vector2) -> void:
	position = (position + offset).clamp(
		Vector2(camera_x + EDGE, FLOOR_TOP), Vector2(camera_x + VIEW_WIDTH - EDGE, FLOOR_BOTTOM)
	)


func _move_enemy(enemy: Enemy, offset: Vector2) -> void:
	var margin: float = -EDGE if enemy.arrived else OFFSCREEN
	var left: float = camera_x - margin
	var right: float = camera_x + VIEW_WIDTH + margin
	enemy.position = (enemy.position + offset).clamp(Vector2(left, FLOOR_TOP), Vector2(right, FLOOR_BOTTOM))
	if enemy.position.x >= camera_x + EDGE and enemy.position.x <= camera_x + VIEW_WIDTH - EDGE:
		enemy.arrived = true


## Nudges apart enemies that stand on the same spot.
func _spread_out(delta: float) -> void:
	for i: int in enemies.size():
		for j: int in range(i + 1, enemies.size()):
			var gap: Vector2 = enemies[j].position - enemies[i].position
			if absf(gap.x) < ENEMY_SPACING.x and absf(gap.y) < ENEMY_SPACING.y:
				var push: Vector2 = Vector2(0, (1.0 if gap.y >= 0.0 else -1.0) * ENEMY_SPEED * 0.5 * delta)
				for pair: Array in [[enemies[j], push], [enemies[i], -push]]:
					var enemy: Enemy = pair[0]
					if not enemy.waiting and not _is_attacking(enemy):
						_move_enemy(enemy, pair[1])


func _near(center: Vector2) -> Array[Enemy]:
	var found: Array[Enemy] = []
	for enemy: Enemy in enemies:
		if enemy.can_be_hit() and enemy.position.distance_to(center) <= AREA_RADIUS:
			found.append(enemy)
	return found


func _update_enemy(enemy: Enemy, delta: float) -> void:
	if enemy.waiting:
		return
	enemy.mark_time = maxf(0.0, enemy.mark_time - delta)
	enemy.flash_time = maxf(0.0, enemy.flash_time - delta)
	if enemy.burn_time > 0.0:
		enemy.burn_time -= delta
		enemy.health -= 6.0 * delta
	var knocked: bool = enemy.knockback != Vector2.ZERO
	if knocked:
		_move_enemy(enemy, enemy.knockback * delta)
		enemy.knockback = enemy.knockback.move_toward(Vector2.ZERO, KNOCKBACK_FRICTION * delta)
	if enemy.is_airborne():
		enemy.height = maxf(0.0, enemy.height + enemy.rise * delta)
		enemy.rise -= GRAVITY * delta
		if enemy.height <= 0.0:
			enemy.rise = 0.0
			enemy.juggles = 0
			enemy.down_time = DOWN_TIME
		return
	if enemy.down_time > 0.0:
		enemy.down_time -= delta
		return
	if enemy.frozen_time > 0.0:
		enemy.frozen_time -= delta
		return
	enemy.attack_wait = maxf(0.0, enemy.attack_wait - delta)
	if knocked:
		return
	if enemy.lunge_time > 0.0:
		_update_lunge(enemy, delta)
	elif enemy.windup_time > 0.0:
		enemy.windup_time -= delta
		if enemy.windup_time <= 0.0:
			enemy.lunge_time = ENEMY_LUNGE_TIME
			enemy.lunge_direction = 1.0 if position.x >= enemy.position.x else -1.0
	elif _can_start_attack(enemy):
		enemy.windup_time = ENEMY_WINDUP
		windups_started += 1
	else:
		_approach(enemy, delta)


func _can_start_attack(enemy: Enemy) -> bool:
	if lesson == Lesson.ATTACK or enemy.attack_wait > 0.0:
		return false
	var gap: Vector2 = (enemy.position - position).abs()
	if gap.x > ENEMY_LUNGE_RANGE or gap.y > ENEMY_DEPTH * 0.5:
		return false
	return enemies.filter(_is_attacking).size() < MAX_ATTACKERS


## Walk up beside the player, on whichever side the enemy is already on.
func _approach(enemy: Enemy, delta: float) -> void:
	var side: float = 1.0 if enemy.position.x >= position.x else -1.0
	var goal: Vector2 = position + Vector2(side * ENEMY_LUNGE_RANGE * 0.7, 0.0)
	var speed: float = BRUTE_SPEED if enemy.kind == Kind.BRUTE else ENEMY_SPEED
	if absf(enemy.position.x - position.x) > ENEMY_RUN_RANGE:
		speed *= ENEMY_RUN
	_move_enemy(enemy, enemy.position.move_toward(goal, speed * delta) - enemy.position)


## The lunge is straight along the street, so stepping aside, jumping or dodging beats it.
func _update_lunge(enemy: Enemy, delta: float) -> void:
	_move_enemy(enemy, Vector2(enemy.lunge_direction * ENEMY_LUNGE_SPEED * minf(delta, enemy.lunge_time), 0.0))
	enemy.lunge_time -= delta
	var gap: Vector2 = (enemy.position - position).abs()
	var touching: bool = gap.x <= ENEMY_REACH and gap.y <= ENEMY_DEPTH and height <= JUMP_CLEARS
	if touching and invulnerable_time <= 0.0:
		enemy.lunge_time = 0.0
		# Steam Veil makes half of the attacks miss.
		if veil_time <= 0.0 or rng.randf() >= 0.5:
			damage_active(BRUTE_DAMAGE if enemy.kind == Kind.BRUTE else ENEMY_DAMAGE)
		else:
			_add_popup(position, "Miss")
	if enemy.lunge_time <= 0.0:
		enemy.attack_wait = ENEMY_ATTACK_COOLDOWN


## Beaten enemies finish their fall first, then leave something behind.
func _clear_defeated() -> void:
	var had_enemies: bool = not enemies.is_empty()
	for i: int in range(enemies.size() - 1, -1, -1):
		var enemy: Enemy = enemies[i]
		if enemy.health <= 0.0 and not enemy.is_airborne():
			_drop_loot(enemy)
			enemies.remove_at(i)
	if enemies.is_empty():
		if had_enemies and not is_over() and (intro or gang == GANGS.size()):
			cleared = true
			lesson = Lesson.NONE
	elif enemies.all(func(enemy: Enemy) -> bool: return enemy.waiting):
		_wake_waiting()


func _drop_loot(enemy: Enemy) -> void:
	var brute: bool = enemy.kind == Kind.BRUTE
	for i: int in BRUTE_COINS if brute else 1:
		_add_pickup(enemy.position + Vector2(rng.randf_range(-30, 30), rng.randf_range(-12, 12)), Loot.COIN)
	if brute:
		_add_pickup(enemy.position, Loot.FOOD)


func _add_pickup(at: Vector2, loot: Loot) -> void:
	var pickup: Pickup = Pickup.new()
	pickup.position = at.clamp(
		Vector2(camera_x + EDGE, FLOOR_TOP), Vector2(camera_x + VIEW_WIDTH - EDGE, FLOOR_BOTTOM)
	)
	pickup.loot = loot
	pickups.append(pickup)


func _collect_pickups() -> void:
	for i: int in range(pickups.size() - 1, -1, -1):
		var gap: Vector2 = (pickups[i].position - position).abs()
		if gap.x > PICKUP_RANGE.x or gap.y > PICKUP_RANGE.y:
			continue
		if pickups[i].loot == Loot.COIN:
			coins += 1
		else:
			health[active] = minf(MAX_HEALTH, health[active] + FOOD_HEAL)
		pickups.remove_at(i)
