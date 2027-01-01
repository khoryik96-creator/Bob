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
const MAX_PLAYERS: int = 4
## Later players start this far from the first one.
const JOIN_OFFSETS: Array[Vector2] = [Vector2.ZERO, Vector2(-50, 45), Vector2(-50, -45), Vector2(-95, 0)]
## The camera keeps the player this far from the left edge of the screen.
const CAMERA_LEAD: float = 400.0
## Faster than walking, so the camera slides to catch up after a fight.
const CAMERA_SPEED: float = 480.0
const EDGE: float = 24.0
## Enemies may stand this far off screen, so that they can walk in.
const OFFSCREEN: float = 260.0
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
## Only this many enemies attack at once, plus one for each extra player. The rest wait for their turn.
const MAX_ATTACKERS: int = 2
## Each extra player brings this many more small enemies, as a share of the gang.
const GANG_PER_PLAYER: float = 0.5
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
## Stand next to a fallen friend for this long to get them up again.
const REVIVE_TIME: float = 2.0
const REVIVE_RANGE: Vector2 = Vector2(50, 32)
const REVIVE_HEALTH: float = 40.0
const REVIVE_INVULNERABLE: float = 1.0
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


## Somebody holding a controller. Each player controls one fighter of the team at a time.
class Player:
	var active: int = 0
	var position: Vector2 = START
	## Where the player is pushing the stick. Set it before every update.
	var move: Vector2 = Vector2.ZERO
	var height: float = 0.0
	var rise: float = 0.0
	## 1 when facing right, -1 when facing left.
	var face: float = 1.0
	var facing: Vector2 = Vector2.RIGHT
	var attack_wait: float = 0.0
	var swap_wait: float = 0.0
	var queued_swap: int = -1
	## How far into the three light attacks the player is.
	var string_step: int = 0
	var string_time: float = 0.0
	var heavy_time: float = 0.0
	var dodge_time: float = 0.0
	var dodge_wait: float = 0.0
	var invulnerable_time: float = 0.0
	var swing_time: float = 0.0
	var hurt_time: float = 0.0
	## Out of fighters, and waiting for a friend to help.
	var down: bool = false
	var revive_time: float = 0.0

	func is_airborne() -> bool:
		return height > 0.0 or rise > 0.0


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
var players: Array[Player] = []
var camera_x: float = 0.0
## How many gangs have shown up so far.
var gang: int = 0
var pickups: Array[Pickup] = []
var coins: int = 0
var intro: bool = false
var cleared: bool = false
var lesson: Lesson = Lesson.NONE
var windups_started: int = 0
var hits_landed: int = 0
var veil_time: float = 0.0
var freeze_time: float = 0.0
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
	players.append(Player.new())
	if intro:
		_spawn_intro()


func stage_length() -> float:
	return VIEW_WIDTH if intro else STAGE_LENGTH


## Adds a player, who takes over a free fighter. Returns false if there is no room.
func join() -> bool:
	if is_over() or players.size() >= MAX_PLAYERS:
		return false
	var index: int = _free_fighter()
	if index < 0:
		if team.size() >= Rules.NAMES.size():
			return false
		# The intro has only one fighter, so a new player brings another.
		index = team.size()
		team.append(index)
		health.append(MAX_HEALTH)
		bonus = Rules.team_bonus(team)
	var player: Player = Player.new()
	player.active = index
	player.position = players[0].position + JOIN_OFFSETS[players.size()]
	player.invulnerable_time = REVIVE_INVULNERABLE
	players.append(player)
	_move_player(player, Vector2.ZERO)
	return true


## A living fighter that nobody is using, or -1.
func _free_fighter() -> int:
	for i: int in team.size():
		if _is_free(i):
			return i
	return -1


func _is_free(index: int) -> bool:
	return health[index] > 0.0 and not players.any(func(player: Player) -> bool: return player.active == index)


func _can_act(player: Player) -> bool:
	return not player.down and not is_over()


## Nothing left to fight here, and more of the street ahead.
func can_go_on() -> bool:
	return enemies.is_empty() and not cleared and not is_over()


func _spawn_gang() -> void:
	var plan: Dictionary = GANGS[gang]
	gang += 1
	var grunts: int = ceili(int(plan["grunts"]) * (1.0 + GANG_PER_PLAYER * (players.size() - 1)))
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
		# Some start further back, so that they don't walk in as one straight line.
		var back: float = lerpf(50.0, OFFSCREEN, float(i * 2 % count) / count)
		enemy.position = Vector2(camera_x + (-back if from_left else VIEW_WIDTH + back), depth)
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


func update(delta: float) -> void:
	if is_over():
		return
	# A landed hit stops the whole fight for a moment.
	if freeze_time > 0.0:
		freeze_time -= delta
		return
	for player: Player in players:
		_update_player(player, delta)
	_update_popups(delta)
	veil_time = maxf(0.0, veil_time - delta)
	combo_message_time = maxf(0.0, combo_message_time - delta)
	for combo: String in combo_cooldowns:
		combo_cooldowns[combo] = maxf(0.0, float(combo_cooldowns[combo]) - delta)
	for enemy: Enemy in enemies:
		_update_enemy(enemy, delta)
	_spread_out(delta)
	_clear_defeated()
	_collect_pickups()
	_update_revives(delta)
	_update_camera(delta)


func _update_player(player: Player, delta: float) -> void:
	if player.is_airborne():
		player.height = maxf(0.0, player.height + player.rise * delta)
		player.rise = player.rise - GRAVITY * delta if player.height > 0.0 else 0.0
	player.hurt_time = maxf(0.0, player.hurt_time - delta)
	if player.down:
		return
	if player.dodge_time > 0.0:
		_move_player(player, player.facing * DODGE_SPEED * minf(delta, player.dodge_time))
	elif player.heavy_time <= 0.0:
		if player.move != Vector2.ZERO:
			player.facing = player.move.normalized()
		if player.move.x != 0.0:
			player.face = signf(player.move.x)
		_move_player(player, player.move.limit_length(1.0) * MOVE_SPEED * delta)
	player.dodge_time = maxf(0.0, player.dodge_time - delta)
	player.dodge_wait = maxf(0.0, player.dodge_wait - delta)
	player.invulnerable_time = maxf(0.0, player.invulnerable_time - delta)
	player.swing_time = maxf(0.0, player.swing_time - delta)
	player.attack_wait = maxf(0.0, player.attack_wait - delta)
	player.string_time = maxf(0.0, player.string_time - delta)
	if player.heavy_time > 0.0:
		player.heavy_time -= delta
		if player.heavy_time <= 0.0:
			_strike(player, HEAVY_POWER, HEAVY_LIFT)
	player.swap_wait = maxf(0.0, player.swap_wait - delta)
	if player.swap_wait <= 0.0 and player.queued_swap >= 0:
		var index: int = player.queued_swap
		player.queued_swap = -1
		_swap(player, index)


func _update_revives(delta: float) -> void:
	for fallen: Player in players:
		if not fallen.down:
			continue
		if not players.any(_is_helping.bind(fallen)):
			fallen.revive_time = 0.0
			continue
		fallen.revive_time += delta
		if fallen.revive_time >= REVIVE_TIME:
			fallen.down = false
			fallen.revive_time = 0.0
			fallen.invulnerable_time = REVIVE_INVULNERABLE
			health[fallen.active] = REVIVE_HEALTH


func _is_helping(player: Player, fallen: Player) -> bool:
	var gap: Vector2 = (player.position - fallen.position).abs()
	return not player.down and not player.is_airborne() and gap.x <= REVIVE_RANGE.x and gap.y <= REVIVE_RANGE.y


## The screen only ever scrolls forwards, and it stops while there is a gang to beat.
## It follows the middle of the group, and its edge pulls along anybody who lags behind.
func _update_camera(delta: float) -> void:
	if intro or not enemies.is_empty():
		return
	var limit: float = stage_length() - VIEW_WIDTH
	if gang < GANGS.size():
		limit = GANGS[gang]["at"]
	var first: float = -INF
	var last: float = INF
	for player: Player in players:
		if not player.down:
			first = maxf(first, player.position.x)
			last = minf(last, player.position.x)
	var goal: float = clampf((first + last) * 0.5 - CAMERA_LEAD, camera_x, maxf(camera_x, limit))
	camera_x = move_toward(camera_x, goal, CAMERA_SPEED * delta)
	for player: Player in players:
		_move_player(player, Vector2.ZERO)
	if gang < GANGS.size() and camera_x >= limit:
		_spawn_gang()


## The buttons. "who" is the number of the player pressing them, starting at 0.
func jump(who: int = 0) -> bool:
	var player: Player = players[who]
	if not _can_act(player) or player.is_airborne() or player.dodge_time > 0.0 or player.heavy_time > 0.0:
		return false
	player.rise = JUMP_SPEED
	return true


## Dash in the direction held, or the last one moved in. Nothing hits you during it.
func dodge(who: int = 0) -> bool:
	var player: Player = players[who]
	if not _can_act(player) or player.dodge_wait > 0.0 or player.is_airborne():
		return false
	if player.move != Vector2.ZERO:
		player.facing = player.move.normalized()
	if player.facing.x != 0.0:
		player.face = signf(player.facing.x)
	player.heavy_time = 0.0
	player.dodge_time = DODGE_TIME
	player.dodge_wait = DODGE_COOLDOWN
	player.invulnerable_time = maxf(player.invulnerable_time, DODGE_INVULNERABLE)
	if lesson == Lesson.DODGE and enemies.any(_is_attacking):
		lesson = Lesson.NONE
	return true


func _is_attacking(enemy: Enemy) -> bool:
	return enemy.windup_time > 0.0 or enemy.lunge_time > 0.0


## A light attack. Three in a row end in a throw.
func attack(who: int = 0) -> int:
	var player: Player = players[who]
	if not _can_act(player) or player.attack_wait > 0.0 or player.dodge_time > 0.0 or player.heavy_time > 0.0:
		return 0
	if player.string_time <= 0.0:
		player.string_step = 0
	player.string_step = player.string_step % STRING_LENGTH + 1
	var finisher: bool = player.string_step == STRING_LENGTH
	player.attack_wait = FINISHER_COOLDOWN if finisher else ATTACK_COOLDOWN
	player.string_time = 0.0 if finisher else STRING_WINDOW
	return _strike(player, FINISHER_POWER, FINISHER_LIFT) if finisher else _strike(player, 1.0, 0.0)


## Slow to start, but it throws enemies into the air. Getting hit first cancels it.
func heavy(who: int = 0) -> bool:
	var player: Player = players[who]
	if not _can_act(player) or player.is_airborne():
		return false
	if player.attack_wait > 0.0 or player.dodge_time > 0.0 or player.heavy_time > 0.0:
		return false
	player.heavy_time = HEAVY_STARTUP
	player.attack_wait = HEAVY_COOLDOWN
	player.string_time = 0.0
	return true


func _strike(player: Player, power: float, lift: float) -> int:
	player.swing_time = FLASH_TIME
	var affinity: int = team[player.active]
	var attack_power: Array = bonus["attack_power"]
	var damage: float = ATTACK_DAMAGE * power * float(attack_power[affinity])
	var hits: int = 0
	for enemy: Enemy in enemies:
		if enemy.can_be_hit() and _in_reach(player, enemy):
			_hit(enemy, player, damage, lift)
			hits += 1
	_clear_defeated()
	return hits


## In front of the player, at about the same depth and height.
func _in_reach(player: Player, enemy: Enemy) -> bool:
	var ahead: float = (enemy.position.x - player.position.x) * player.face
	return (
		ahead >= -ATTACK_BEHIND and ahead <= ATTACK_REACH
		and absf(enemy.position.y - player.position.y) <= ATTACK_DEPTH
		and absf(enemy.height - player.height) <= ATTACK_HEIGHT
	)


## Only to a living fighter that no other player is using.
func swap(index: int, who: int = 0) -> bool:
	return _swap(players[who], index)


## The next free fighter along, for controllers.
func swap_next(step: int, who: int = 0) -> bool:
	for i: int in range(1, team.size()):
		var index: int = posmod(players[who].active + step * i, team.size())
		if _is_free(index):
			return _swap(players[who], index)
	return false


func _swap(player: Player, index: int) -> bool:
	if not _can_act(player) or index < 0 or index >= team.size() or not _is_free(index):
		return false
	if player.swap_wait > 0.0:
		if player.swap_wait <= SWAP_BUFFER:
			player.queued_swap = index
		return false
	player.queued_swap = -1
	player.active = index
	player.swap_wait = SWAP_COOLDOWN
	if player.heavy_time <= 0.0:
		player.attack_wait = minf(player.attack_wait, SWAP_ATTACK_DELAY)
	return true


func damage_player(player: Player, amount: float) -> void:
	health[player.active] = maxf(0.0, health[player.active] - amount)
	player.hurt_time = FLASH_TIME
	player.heavy_time = 0.0
	player.invulnerable_time = maxf(player.invulnerable_time, HURT_INVULNERABLE)
	if health[player.active] > 0.0:
		return
	var next: int = _free_fighter()
	if next >= 0:
		player.active = next
	else:
		player.down = true
		player.dodge_time = 0.0


## A hit marks the enemy. Hitting it again with another affinity sets off the combo,
## and it doesn't matter which player does it.
func _hit(enemy: Enemy, by: Player, damage: float, lift: float) -> void:
	var affinity: int = team[by.active]
	hits_landed += 1
	_damage_enemy(enemy, damage, affinity)
	freeze_time = maxf(freeze_time, HIT_FREEZE)
	# Plain hits don't stop an attack that has started, and nothing but a combo stops a brute.
	if enemy.health <= 0.0:
		_throw(enemy, by, maxf(lift, FINISHER_LIFT))
	elif lift > 0.0 and enemy.kind != Kind.BRUTE:
		_throw(enemy, by, lift)
	elif enemy.is_airborne():
		_throw(enemy, by, JUGGLE_LIFT)
	elif not _is_attacking(enemy):
		_knock_back(enemy, by, HIT_KNOCKBACK)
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
		_apply_combo(combo, enemy, by)
	else:
		enemy.mark = affinity
		enemy.mark_time = Rules.MARK_DURATION


func _apply_combo(combo: String, target: Enemy, by: Player) -> void:
	var power: float = float(bonus["combo_power"])
	last_combo = combo
	combo_message_time = 1.2
	freeze_time = maxf(freeze_time, COMBO_FREEZE)
	_stagger(target, by)
	match combo:
		"Firestorm":
			for enemy: Enemy in _near(target.position):
				_damage_enemy(enemy, FIRESTORM_DAMAGE * power, Rules.Affinity.EMBER)
				_stagger(enemy, by)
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
				_stagger(enemy, by)


func _damage_enemy(enemy: Enemy, amount: float, affinity: int) -> void:
	enemy.health -= amount
	enemy.flash_time = FLASH_TIME
	_add_popup(enemy.position - Vector2(0, enemy.height), str(roundi(amount)), affinity)


## Combos knock an enemy away and cancel the attack it was making.
func _stagger(enemy: Enemy, by: Player) -> void:
	enemy.windup_time = 0.0
	enemy.lunge_time = 0.0
	enemy.attack_wait = maxf(enemy.attack_wait, ENEMY_STAGGER_WAIT)
	if enemy.kind == Kind.BRUTE:
		_knock_back(enemy, by, COMBO_KNOCKBACK)
	else:
		_throw(enemy, by, COMBO_LIFT)


## Sends an enemy up and away. It lands on its back.
func _throw(enemy: Enemy, by: Player, lift: float) -> void:
	enemy.windup_time = 0.0
	enemy.lunge_time = 0.0
	_knock_back(enemy, by, COMBO_KNOCKBACK if lift < HEAVY_LIFT else HIT_KNOCKBACK)
	if enemy.is_airborne():
		enemy.juggles += 1
		if enemy.juggles > JUGGLE_LIMIT:
			return
	enemy.rise = maxf(enemy.rise, lift)


func _knock_back(enemy: Enemy, by: Player, speed: float) -> void:
	var side: float = signf(enemy.position.x - by.position.x)
	enemy.knockback = Vector2((by.face if side == 0.0 else side) * speed, 0.0)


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


func _move_player(player: Player, offset: Vector2) -> void:
	player.position = (player.position + offset).clamp(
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
	var target: Player = _nearest_player(enemy)
	if target == null:
		return
	if enemy.lunge_time > 0.0:
		_update_lunge(enemy, delta)
	elif enemy.windup_time > 0.0:
		enemy.windup_time -= delta
		if enemy.windup_time <= 0.0:
			enemy.lunge_time = ENEMY_LUNGE_TIME
			enemy.lunge_direction = 1.0 if target.position.x >= enemy.position.x else -1.0
	elif _can_start_attack(enemy, target):
		enemy.windup_time = ENEMY_WINDUP
		windups_started += 1
	else:
		_approach(enemy, target, delta)


func _nearest_player(enemy: Enemy) -> Player:
	var nearest: Player = null
	for player: Player in players:
		if player.down:
			continue
		if nearest == null or (
			enemy.position.distance_squared_to(player.position) < enemy.position.distance_squared_to(nearest.position)
		):
			nearest = player
	return nearest


func _can_start_attack(enemy: Enemy, target: Player) -> bool:
	if lesson == Lesson.ATTACK or enemy.attack_wait > 0.0:
		return false
	var gap: Vector2 = (enemy.position - target.position).abs()
	if gap.x > ENEMY_LUNGE_RANGE or gap.y > ENEMY_DEPTH * 0.5:
		return false
	return enemies.filter(_is_attacking).size() < MAX_ATTACKERS + players.size() - 1


## Walk up beside the player, on whichever side the enemy is already on.
func _approach(enemy: Enemy, target: Player, delta: float) -> void:
	var side: float = 1.0 if enemy.position.x >= target.position.x else -1.0
	var goal: Vector2 = target.position + Vector2(side * ENEMY_LUNGE_RANGE * 0.7, 0.0)
	var speed: float = BRUTE_SPEED if enemy.kind == Kind.BRUTE else ENEMY_SPEED
	if absf(enemy.position.x - target.position.x) > ENEMY_RUN_RANGE:
		speed *= ENEMY_RUN
	_move_enemy(enemy, enemy.position.move_toward(goal, speed * delta) - enemy.position)


## The lunge is straight along the street, so stepping aside, jumping or dodging beats it.
func _update_lunge(enemy: Enemy, delta: float) -> void:
	_move_enemy(enemy, Vector2(enemy.lunge_direction * ENEMY_LUNGE_SPEED * minf(delta, enemy.lunge_time), 0.0))
	enemy.lunge_time -= delta
	for player: Player in players:
		if enemy.lunge_time <= 0.0 or not _touches(enemy, player) or player.invulnerable_time > 0.0:
			continue
		enemy.lunge_time = 0.0
		# Steam Veil makes half of the attacks miss.
		if veil_time <= 0.0 or rng.randf() >= 0.5:
			damage_player(player, BRUTE_DAMAGE if enemy.kind == Kind.BRUTE else ENEMY_DAMAGE)
		else:
			_add_popup(player.position, "Miss")
	if enemy.lunge_time <= 0.0:
		enemy.attack_wait = ENEMY_ATTACK_COOLDOWN


func _touches(enemy: Enemy, player: Player) -> bool:
	var gap: Vector2 = (enemy.position - player.position).abs()
	return not player.down and gap.x <= ENEMY_REACH and gap.y <= ENEMY_DEPTH and player.height <= JUMP_CLEARS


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
	for player: Player in players:
		if player.down:
			continue
		for i: int in range(pickups.size() - 1, -1, -1):
			var gap: Vector2 = (pickups[i].position - player.position).abs()
			if gap.x > PICKUP_RANGE.x or gap.y > PICKUP_RANGE.y:
				continue
			if pickups[i].loot == Loot.COIN:
				coins += 1
			else:
				health[player.active] = minf(MAX_HEALTH, health[player.active] + FOOD_HEAL)
			pickups.remove_at(i)
