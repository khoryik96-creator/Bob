extends RefCounted
## Plays one side of a fight night. Everybody has habits of their own, which are in fight_night.gd.

const Battle = preload("res://scripts/battle.gd")

var battle: Battle
var who: int
## How often they attack, and how often they fall asleep or stop to say something.
var keen: float
var pause: float
var words: String
var rng: RandomNumberGenerator = RandomNumberGenerator.new()
var _wait: float = 0.5
var _pause_time: float = 0.0


func _init(new_battle: Battle, new_who: int, habits: Dictionary, seed_number: int = 0) -> void:
	battle = new_battle
	who = new_who
	keen = float(habits.get("keen", 1.0))
	pause = float(habits.get("pause", 0.0))
	words = str(habits.get("words", ""))
	if seed_number == 0:
		rng.randomize()
	else:
		rng.seed = seed_number


func think(delta: float) -> void:
	var me: Battle.Player = battle.players[who]
	var foe: Battle.Player = battle.players[1 - who]
	me.move = Vector2.ZERO
	if me.down or foe.down or battle.cleared:
		return
	if _pause_time > 0.0:
		_pause_time -= delta
		return
	if rng.randf() < pause * delta:
		_pause_time = 1.3
		battle.remark(me.position - Vector2(0, 30), words)
		return
	_wait -= delta
	var gap: Vector2 = foe.position - me.position
	if absf(gap.x) > 80.0 or absf(gap.y) > 20.0:
		var side: float = -signf(gap.x) if gap.x != 0.0 else 1.0
		me.move = (gap + Vector2(side * 62.0, 0.0)).limit_length(1.0)
		return
	if gap.x != 0.0 and signf(gap.x) != me.face:
		me.move = Vector2(signf(gap.x) * 0.1, 0.0)
	if _wait > 0.0:
		return
	_wait = rng.randf_range(0.15, 0.5) / keen
	var roll: float = rng.randf()
	if roll < 0.14:
		battle.heavy(who)
	elif roll < 0.86:
		battle.attack(who)
	else:
		me.move = Vector2(-signf(gap.x), rng.randf_range(-0.6, 0.6))
		battle.dodge(who)
