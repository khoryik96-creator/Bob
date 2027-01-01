extends RefCounted
## Plays a fight badly enough to be a person. Used to check that every fight can be won.

const Battle = preload("res://scripts/battle.gd")

const STEP: float = 1.0 / 60.0

var battle: Battle
var rng: RandomNumberGenerator = RandomNumberGenerator.new()
## How often it sees an attack coming.
var skill: float = 0.75
## Whether it knows about tricks.
var knows_tricks: bool = true
var seconds: float = 0.0
var _seen: Dictionary = {}


func _init(new_battle: Battle, seed_number: int = 1, new_skill: float = 0.75) -> void:
	battle = new_battle
	rng.seed = seed_number
	battle.rng.seed = seed_number
	skill = new_skill


## Returns true if it won in time.
func play(longest: float = 300.0) -> bool:
	while seconds < longest and not battle.cleared and not battle.is_over():
		_think()
		battle.update(STEP)
		seconds += STEP
	return battle.cleared


## Every attack is either noticed or not, once.
func _notices(key: String) -> bool:
	if not _seen.has(key):
		_seen[key] = rng.randf() < skill
	return _seen[key]


func _think() -> void:
	var me: Battle.Player = battle.players[0]
	me.move = Vector2.ZERO
	if me.tied_time > 0.0:
		battle.attack()
		return
	var boss: Battle.Enemy = battle.boss()
	var trick: String = boss.plan.get("trick", "") if boss != null and knows_tricks else ""
	if battle.health[me.active] < 35.0:
		for i: int in battle.team.size():
			if battle.health[i] > 50.0:
				battle.swap(i)
	for danger: Battle.Danger in battle.dangers:
		var gap: Vector2 = me.position - danger.position
		var near: bool = absf(gap.x) < danger.reach.x + 15.0 and absf(gap.y) < danger.reach.y + 15.0
		if near and danger.time < 0.55 and _notices("danger%d" % danger.get_instance_id()):
			me.move = Vector2(signf(gap.x) if gap.x != 0.0 else 1.0, 0.0)
			if me.position.x < battle.camera_x + 110.0:
				me.move.x = 1.0
			elif me.position.x > battle.camera_x + 850.0:
				me.move.x = -1.0
			if danger.time < 0.12:
				battle.jump()
			return
	for enemy: Battle.Enemy in battle.enemies:
		if enemy.windup_time <= 0.0 or enemy.windup_time > 0.22 or enemy.position.distance_to(me.position) > 240.0:
			continue
		if enemy.kind == Battle.Kind.BOSS and not enemy.move in ["slam", "charge"]:
			continue
		if _notices("%d at %d" % [enemy.get_instance_id(), int(seconds)]):
			if enemy.slams:
				if enemy.windup_time < 0.15:
					battle.jump()
			else:
				me.move = Vector2(0, 1.0 if me.position.y < 400.0 else -1.0)
				battle.dodge()
			return
	if trick == "still" and boss.windup_time > 0.0 and boss.move == "hug" and _notices("hug%d" % boss.moves_made):
		return
	if trick != "" and battle.prompt() != "" and not trick in ["still", "interrupt"]:
		if trick != "die" or boss.windup_time < 0.3:
			if rng.randf() < 0.2:
				battle.heavy()
				return
	if trick == "copy":
		battle.swap((me.active + 1) % battle.team.size())
	if trick == "lure" and boss.open_time <= 0.0:
		var best: Battle.Thing = null
		for thing: Battle.Thing in battle.things:
			if thing.wait <= 0.5 and (best == null or thing.position.distance_to(me.position) < best.position.distance_to(me.position)):
				best = thing
		if best != null:
			if best.position.distance_to(me.position) > 20.0:
				me.move = (best.position - me.position).normalized()
			return
	var target: Battle.Enemy = null
	for enemy: Battle.Enemy in battle.enemies:
		if enemy.can_be_hit() and (target == null or enemy.position.distance_to(me.position) < target.position.distance_to(me.position)):
			target = enemy
	if target == null:
		me.move = Vector2.RIGHT
		return
	var offset: Vector2 = target.position - me.position
	if absf(offset.x) > 75.0 or absf(offset.y) > 18.0:
		me.move = (offset - Vector2(signf(offset.x) * 60.0, 0.0)).normalized()
		return
	if signf(offset.x) != me.face and offset.x != 0.0:
		me.move = Vector2(signf(offset.x), 0.0)
	# People don't press the button as fast as they could.
	if rng.randf() < 0.15:
		if target.kind == Battle.Kind.SHIELD or trick == "honk" and target == boss and boss.open_time <= 0.0:
			battle.heavy()
		else:
			battle.attack()
