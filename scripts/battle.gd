extends RefCounted
## The whole fight as plain data. main.gd only reads input and draws it.

const Rules = preload("res://scripts/combat_rules.gd")

## What the intro fight is teaching right now.
enum Lesson { NONE, ATTACK, DODGE }

const ARENA: Rect2 = Rect2(40, 100, 880, 390)
const MAX_HEALTH: float = 100.0
const MOVE_SPEED: float = 260.0
const ATTACK_RANGE: float = 90.0
const ATTACK_DAMAGE: float = 12.0
const ATTACK_COOLDOWN: float = 0.3
const SWAP_ATTACK_DELAY: float = 0.1
const SWAP_COOLDOWN: float = 0.8
## A swap pressed this close to the end of the cooldown still happens.
const SWAP_BUFFER: float = 0.3
const ENEMY_SPEED: float = 90.0
const ENEMY_HEALTH: float = 60.0
const ENEMY_HEALTH_PER_ROOM: float = 6.0
const ENEMY_DAMAGE: float = 8.0
const ENEMY_ATTACK_COOLDOWN: float = 1.2
const ENEMY_REACH: float = 36.0
const ENEMY_LUNGE_RANGE: float = 80.0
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
	var lunge_direction: Vector2 = Vector2.ZERO
	var knockback: Vector2 = Vector2.ZERO
	var flash_time: float = 0.0
	## Still rising from the ground: it cannot act or be hit.
	var waiting: bool = false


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
var position: Vector2 = Vector2(160, 295)
var room: int = 0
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
	else:
		spawn_room()


func spawn_room() -> void:
	room += 1
	enemies.clear()
	for i: int in mini(2 + room, 8):
		var enemy: Enemy = Enemy.new()
		enemy.max_health = ENEMY_HEALTH + ENEMY_HEALTH_PER_ROOM * (room - 1)
		enemy.health = enemy.max_health
		enemy.position = Vector2(rng.randf_range(560, 880), rng.randf_range(130, 460))
		enemies.append(enemy)


## One harmless enemy to practise attacking on, then two tougher ones that lunge.
func _spawn_intro() -> void:
	room = 1
	lesson = Lesson.ATTACK
	for at: Vector2 in [Vector2(420, 295), Vector2(620, 220), Vector2(620, 370)]:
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
	else:
		if move != Vector2.ZERO:
			facing = move.normalized()
		_move_player(move.limit_length(1.0) * MOVE_SPEED * delta)
	dodge_time = maxf(0.0, dodge_time - delta)
	dodge_wait = maxf(0.0, dodge_wait - delta)
	invulnerable_time = maxf(0.0, invulnerable_time - delta)
	swing_time = maxf(0.0, swing_time - delta)
	hurt_time = maxf(0.0, hurt_time - delta)
	_update_popups(delta)
	attack_wait = maxf(0.0, attack_wait - delta)
	swap_wait = maxf(0.0, swap_wait - delta)
	if swap_wait <= 0.0 and queued_swap >= 0:
		swap(queued_swap)
	veil_time = maxf(0.0, veil_time - delta)
	combo_message_time = maxf(0.0, combo_message_time - delta)
	for combo: String in combo_cooldowns:
		combo_cooldowns[combo] = maxf(0.0, float(combo_cooldowns[combo]) - delta)
	for enemy: Enemy in enemies:
		_update_enemy(enemy, delta)
	_clear_defeated()


## Dash in the held direction, or the last one moved in. Nothing hits you during it.
func dodge(move: Vector2 = Vector2.ZERO) -> bool:
	if is_over() or dodge_wait > 0.0:
		return false
	if move != Vector2.ZERO:
		facing = move.normalized()
	dodge_time = DODGE_TIME
	dodge_wait = DODGE_COOLDOWN
	invulnerable_time = DODGE_INVULNERABLE
	if lesson == Lesson.DODGE and enemies.any(_is_attacking):
		lesson = Lesson.NONE
	return true


func _is_attacking(enemy: Enemy) -> bool:
	return enemy.windup_time > 0.0 or enemy.lunge_time > 0.0


func attack() -> int:
	if is_over() or attack_wait > 0.0 or dodge_time > 0.0:
		return 0
	attack_wait = ATTACK_COOLDOWN
	swing_time = FLASH_TIME
	var affinity: int = team[active]
	var attack_power: Array = bonus["attack_power"]
	var damage: float = ATTACK_DAMAGE * float(attack_power[affinity])
	var hits: int = 0
	for enemy: Enemy in enemies:
		if not enemy.waiting and enemy.position.distance_to(position) <= ATTACK_RANGE:
			_hit(enemy, affinity, damage)
			hits += 1
	_clear_defeated()
	return hits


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
	attack_wait = minf(attack_wait, SWAP_ATTACK_DELAY)
	return true


func damage_active(amount: float) -> void:
	health[active] = maxf(0.0, health[active] - amount)
	hurt_time = FLASH_TIME
	if health[active] > 0.0:
		return
	for i: int in team.size():
		if health[i] > 0.0:
			active = i
			return


## A hit marks the enemy. Hitting it again with another affinity sets off the combo.
func _hit(enemy: Enemy, affinity: int, damage: float) -> void:
	_damage_enemy(enemy, damage, affinity)
	freeze_time = maxf(freeze_time, HIT_FREEZE)
	# An enemy that has started its attack shrugs off plain hits. Only combos stop it.
	if not _is_attacking(enemy):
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
	_add_popup(enemy.position, str(roundi(amount)), affinity)


## Combos knock an enemy away and cancel the attack it was making.
func _stagger(enemy: Enemy) -> void:
	enemy.windup_time = 0.0
	enemy.lunge_time = 0.0
	enemy.attack_wait = maxf(enemy.attack_wait, ENEMY_STAGGER_WAIT)
	_knock_back(enemy, COMBO_KNOCKBACK)


func _knock_back(enemy: Enemy, speed: float) -> void:
	var direction: Vector2 = position.direction_to(enemy.position)
	enemy.knockback = (facing if direction == Vector2.ZERO else direction) * speed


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
	position = (position + offset).clamp(ARENA.position, ARENA.end)


func _near(center: Vector2) -> Array[Enemy]:
	var found: Array[Enemy] = []
	for enemy: Enemy in enemies:
		if not enemy.waiting and enemy.position.distance_to(center) <= AREA_RADIUS:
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
		enemy.position = (enemy.position + enemy.knockback * delta).clamp(ARENA.position, ARENA.end)
		enemy.knockback = enemy.knockback.move_toward(Vector2.ZERO, KNOCKBACK_FRICTION * delta)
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
			enemy.lunge_direction = enemy.position.direction_to(position)
	elif lesson != Lesson.ATTACK and enemy.attack_wait <= 0.0 and enemy.position.distance_to(position) <= ENEMY_LUNGE_RANGE:
		enemy.windup_time = ENEMY_WINDUP
		windups_started += 1
	elif enemy.position.distance_to(position) > ENEMY_REACH:
		enemy.position = enemy.position.move_toward(position, ENEMY_SPEED * delta)


## The lunge keeps the direction it started with, so stepping or dodging aside beats it.
func _update_lunge(enemy: Enemy, delta: float) -> void:
	var step: Vector2 = enemy.lunge_direction * ENEMY_LUNGE_SPEED * minf(delta, enemy.lunge_time)
	enemy.position = (enemy.position + step).clamp(ARENA.position, ARENA.end)
	enemy.lunge_time -= delta
	if invulnerable_time <= 0.0 and enemy.position.distance_to(position) <= ENEMY_REACH:
		enemy.lunge_time = 0.0
		# Steam Veil makes half of the attacks miss.
		if veil_time <= 0.0 or rng.randf() >= 0.5:
			damage_active(ENEMY_DAMAGE)
		else:
			_add_popup(position, "Miss")
	if enemy.lunge_time <= 0.0:
		enemy.attack_wait = ENEMY_ATTACK_COOLDOWN


func _clear_defeated() -> void:
	for i: int in range(enemies.size() - 1, -1, -1):
		if enemies[i].health <= 0.0:
			enemies.remove_at(i)
	if enemies.is_empty():
		if intro:
			cleared = true
			lesson = Lesson.NONE
		elif not is_over():
			spawn_room()
	elif enemies.all(func(enemy: Enemy) -> bool: return enemy.waiting):
		_wake_waiting()
