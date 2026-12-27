extends RefCounted
## The whole fight as plain data. main.gd only reads input and draws it.

const Rules = preload("res://scripts/combat_rules.gd")

const ARENA: Rect2 = Rect2(40, 100, 880, 390)
const MAX_HEALTH: float = 100.0
const MOVE_SPEED: float = 260.0
const ATTACK_RANGE: float = 90.0
const ATTACK_DAMAGE: float = 12.0
const ATTACK_COOLDOWN: float = 0.3
const SWAP_ATTACK_DELAY: float = 0.1
const ENEMY_SPEED: float = 90.0
const ENEMY_HEALTH: float = 60.0
const ENEMY_DAMAGE: float = 8.0
const ENEMY_ATTACK_COOLDOWN: float = 1.2
const ENEMY_REACH: float = 36.0
const AREA_RADIUS: float = 140.0


class Enemy:
	var position: Vector2 = Vector2.ZERO
	var health: float = 0.0
	var mark: int = -1
	var mark_time: float = 0.0
	var burn_time: float = 0.0
	var frozen_time: float = 0.0
	var attack_wait: float = 0.0


var team: Array[int] = []
var health: Array[float] = []
var enemies: Array[Enemy] = []
var active: int = 0
var position: Vector2 = Vector2(160, 295)
var room: int = 0
var attack_wait: float = 0.0
var veil_time: float = 0.0
var last_combo: String = ""
var combo_message_time: float = 0.0
var combo_cooldowns: Dictionary = {}
var bonus: Dictionary = {}
var rng: RandomNumberGenerator = RandomNumberGenerator.new()


func _init(new_team: Array = [0, 1, 2, 3]) -> void:
	team.assign(new_team)
	for i: int in team.size():
		health.append(MAX_HEALTH)
	bonus = Rules.team_bonus(team)
	spawn_room()


func spawn_room() -> void:
	room += 1
	enemies.clear()
	for i: int in mini(2 + room, 8):
		var enemy: Enemy = Enemy.new()
		enemy.health = ENEMY_HEALTH
		enemy.position = Vector2(rng.randf_range(560, 880), rng.randf_range(130, 460))
		enemies.append(enemy)


func is_over() -> bool:
	return health.max() <= 0.0


func update(delta: float, move: Vector2) -> void:
	if is_over():
		return
	position = (position + move.limit_length(1.0) * MOVE_SPEED * delta).clamp(ARENA.position, ARENA.end)
	attack_wait = maxf(0.0, attack_wait - delta)
	veil_time = maxf(0.0, veil_time - delta)
	combo_message_time = maxf(0.0, combo_message_time - delta)
	for combo: String in combo_cooldowns:
		combo_cooldowns[combo] = maxf(0.0, float(combo_cooldowns[combo]) - delta)
	for enemy: Enemy in enemies:
		_update_enemy(enemy, delta)
	_clear_defeated()


func attack() -> int:
	if is_over() or attack_wait > 0.0:
		return 0
	attack_wait = ATTACK_COOLDOWN
	var affinity: int = team[active]
	var attack_power: Array = bonus["attack_power"]
	var damage: float = ATTACK_DAMAGE * float(attack_power[affinity])
	var hits: int = 0
	for enemy: Enemy in enemies:
		if enemy.position.distance_to(position) <= ATTACK_RANGE:
			_hit(enemy, affinity, damage)
			hits += 1
	_clear_defeated()
	return hits


func swap(index: int) -> bool:
	if index < 0 or index >= team.size() or index == active or health[index] <= 0.0:
		return false
	active = index
	attack_wait = minf(attack_wait, SWAP_ATTACK_DELAY)
	return true


func damage_active(amount: float) -> void:
	health[active] = maxf(0.0, health[active] - amount)
	if health[active] > 0.0:
		return
	for i: int in team.size():
		if health[i] > 0.0:
			active = i
			return


## A hit marks the enemy. Hitting it again with another affinity sets off the combo.
func _hit(enemy: Enemy, affinity: int, damage: float) -> void:
	enemy.health -= damage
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
	match combo:
		"Firestorm":
			for enemy: Enemy in _near(target.position):
				enemy.health -= 30.0 * power
		"Steam Veil":
			veil_time = 4.0 * power
		"Wildfire":
			target.burn_time = 4.0 * power
		"Frost Gust":
			target.frozen_time = 2.0 * power
		"Spring Rain":
			for i: int in team.size():
				if health[i] > 0.0:
					health[i] = minf(MAX_HEALTH, health[i] + 15.0 * power)
		"Pollen Burst":
			for enemy: Enemy in _near(target.position):
				enemy.frozen_time = maxf(enemy.frozen_time, 1.5 * power)


func _near(center: Vector2) -> Array[Enemy]:
	var found: Array[Enemy] = []
	for enemy: Enemy in enemies:
		if enemy.position.distance_to(center) <= AREA_RADIUS:
			found.append(enemy)
	return found


func _update_enemy(enemy: Enemy, delta: float) -> void:
	enemy.mark_time = maxf(0.0, enemy.mark_time - delta)
	if enemy.burn_time > 0.0:
		enemy.burn_time -= delta
		enemy.health -= 6.0 * delta
	if enemy.frozen_time > 0.0:
		enemy.frozen_time -= delta
		return
	enemy.attack_wait = maxf(0.0, enemy.attack_wait - delta)
	if enemy.position.distance_to(position) > ENEMY_REACH:
		enemy.position = enemy.position.move_toward(position, ENEMY_SPEED * delta)
	elif enemy.attack_wait <= 0.0:
		enemy.attack_wait = ENEMY_ATTACK_COOLDOWN
		# Steam Veil makes half of the attacks miss.
		if veil_time <= 0.0 or rng.randf() >= 0.5:
			damage_active(ENEMY_DAMAGE)


func _clear_defeated() -> void:
	for i: int in range(enemies.size() - 1, -1, -1):
		if enemies[i].health <= 0.0:
			enemies.remove_at(i)
	if enemies.is_empty() and not is_over():
		spawn_room()
