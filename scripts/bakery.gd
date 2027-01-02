extends RefCounted
## A visit to Cinnabar's bakery, where everybody who has joined works. It only knows where people stand and what they
## say. What they make is in goods.gd and progress.gd.

const Creatures = preload("res://scripts/creatures.gd")
const FightNight = preload("res://scripts/fight_night.gd")
const Goods = preload("res://scripts/goods.gd")
const Progress = preload("res://scripts/progress.gd")

const WIDTH: float = 3060.0
const FLOOR_TOP: float = 325.0
const FLOOR_BOTTOM: float = 445.0
const SPEED: float = 300.0
const REACH: Vector2 = Vector2(68, 60)
const COUNTER: String = "counter"
const DOOR: String = "door"
## Where everybody works, and where everything goes.
const SPOTS: Dictionary = {
	"door": Vector2(70, 370), "BISCUIT": Vector2(215, 430), "till": Vector2(330, 345), "counter": Vector2(455, 360),
	"OTIS": Vector2(590, 400), "sign": Vector2(710, 340), "MARTA": Vector2(825, 400), "oven": Vector2(945, 340),
	"DUMPLING": Vector2(1060, 435), "MOCHI": Vector2(1190, 395), "bed": Vector2(1310, 340), "AH_FOOK": Vector2(1420, 430),
	"larder": Vector2(1530, 340), "KIKI": Vector2(1640, 400), "piano": Vector2(1755, 345), "ring": Vector2(1900, 380),
	"BASIL": Vector2(2045, 435), "PIP": Vector2(2160, 385), "book": Vector2(2275, 340), "MABEL": Vector2(2385, 430),
	"pockets": Vector2(2495, 340), "JUNIPER": Vector2(2610, 435), "statue": Vector2(2725, 340), "CINNABAR": Vector2(2835, 385),
	"ALDRIC": Vector2(2970, 430),
}
## What is there until they join.
const MISSING: Dictionary = {
	"MOCHI": "A warm place to sleep. Somebody in Lower Wick would like it.",
	"KIKI": "A very small stage. Somebody in Saltmere would like it.",
	"DUMPLING": "An oven with nobody next to it. Somebody in Long Table would rather keep it that way.",
	"AH_FOOK": "A coffee pot. Somebody in Deepwell has been up since four.",
	"BASIL": "A rolling pin with no holes in it. Somebody in Saint Orrin’s could help.",
	"PIP": "Nothing has been stolen here. Somebody in Harrowfield didn’t do it.",
	"OTIS": "An empty till. Somebody in Goldmere would charge you for looking.",
	"MABEL": "A very strong cage. It’s open. It came from Redgate.",
	"JUNIPER": "A dark corner. Somebody in Candlewick has a light.",
	"CINNABAR": "A coat hook. There’s a false moustache on it.",
	"ALDRIC": "An empty chair, and a cup of tea. It’s still warm.",
}
## Small conversations, one line for each press. They take turns.
const TALKS: Dictionary = {
	"MARTA": [
		["MARTA: What am I getting paid?", "CINNABAR: What did you pay yourself before?", "MARTA: Nothing. It was mine.", "CINNABAR: I’ll match it."],
		["MARTA: I do all the work, and you take all the money!", "CINNABAR: See? You’re learning the business."],
	],
	"BISCUIT": [
		["BISCUIT: (has brought you a shoe)", "CINNABAR: That’s somebody’s shoe.", "BISCUIT: (has brought you the other one)"],
		["BISCUIT: (is sitting up very straight)", "CINNABAR: You can move, you know.", "BISCUIT: (moves one inch closer)"],
	],
	"MOCHI": [
		["MOCHI: Zzz.", "CINNABAR: You’re lying on the bread.", "MOCHI: (turns over, so that it’s done on both sides)"],
		["CINNABAR: What time did you start work?", "MOCHI: Zzz.", "CINNABAR: That’s what I put on the form."],
	],
	"KIKI": [
		["KIKI: They keep asking for the next verse!", "CINNABAR: They’re asking for the bill. Keep singing."],
		["KIKI: I held a note this morning. For fun!", "CINNABAR: How long for?", "KIKI: I breathed in the middle!"],
	],
	"DUMPLING": [
		["CINNABAR: Where do the eggs come from?", "DUMPLING: Honk.", "CINNABAR: I’m only asking.", "DUMPLING: HONK."],
		["CINNABAR: A customer says you bit him.", "DUMPLING: Honk.", "CINNABAR: Twice? I’ll put it on his bill."],
	],
	"AH_FOOK": [
		["AH FOOK: GOOD MORNING!", "CINNABAR: It’s nine in the evening.", "AH FOOK: I’M EARLY!"],
		["AH FOOK: My coffee gets everybody up!", "CINNABAR: Mochi’s still asleep.", "AH FOOK: That was her FIFTH CUP!"],
	],
	"BASIL": [
		["BASIL: I hugged the dough.", "CINNABAR: And?", "BASIL: Now there are holes in it.", "CINNABAR: We’ll charge extra for the holes."],
		["BASIL: I made a mistake today.", "CINNABAR: What did you learn?", "BASIL: Not to tell you.", "CINNABAR: Full marks."],
	],
	"PIP": [
		["CINNABAR: There’s something wrong with the till.", "PIP: It wasn’t me!", "CINNABAR: There’s forty crowns too many in it.", "PIP: ...It wasn’t me."],
		["PIP: Somebody’s eaten all the jam!", "CINNABAR: That was me.", "PIP: (has never been so happy)"],
	],
	"OTIS": [
		["OTIS: Talking to me costs one crown.", "CINNABAR: I own this place.", "OTIS: Two crowns.", "CINNABAR: ...I’m so proud of you."],
		["CINNABAR: How much for the pebble?", "OTIS: It isn’t for sale.", "CINNABAR: Good. It never is."],
	],
	"MABEL": [
		["MABEL: ...", "CINNABAR: Take the day off.", "MABEL: ...", "CINNABAR: Take the week off."],
		["CINNABAR: What happened to the man from the council?", "MABEL: (swallows)"],
	],
	"JUNIPER": [
		["JUNIPER: Could you hold this for a minute?", "CINNABAR: I know how long your minutes are."],
		["CINNABAR: I sold your lantern.", "JUNIPER: I know. My neck feels wonderful.", "CINNABAR: I sold it twice."],
	],
	"CINNABAR": [
		["NOT CINNABAR: Good evening. I’m not Cinnabar.", "CINNABAR: Of course not. Cinnabar’s much better looking.", "NOT CINNABAR: ...Thank you."],
		["CINNABAR: There’s a million crowns on your head.", "NOT CINNABAR: There’s a million crowns on YOUR head.", "CINNABAR: I’ll turn you in if you turn me in."],
	],
	"ALDRIC": [
		["ALDRIC: Does anybody need anything?", "CINNABAR: No. Sit down.", "ALDRIC: ...Nobody?", "CINNABAR: Your tea’s getting cold."],
		["ALDRIC: I said I’d mend that shelf.", "CINNABAR: When?", "ALDRIC: It’s done.", "CINNABAR: ...It’s a good shelf."],
	],
}

var progress: Progress
var position: Vector2 = Vector2(130, 420)
var face: float = 1.0
var camera_x: float = 0.0
## About the last thing that happened. Gone as soon as Cinnabar walks away.
var message: String = ""
var sounds: Array[String] = []
## The conversation that is going on, if there is one, and with whom.
var partner: String = ""
var _lines: Array = []
var _line: int = 0
var _heard: Dictionary = {}
## The blackboard next to the ring, while somebody is reading it. The bets stay there for the next visit.
var night: FightNight = null
var _last_night: FightNight = null


func _init(new_progress: Progress, next_to: String = "", last_night: FightNight = null) -> void:
	progress = new_progress
	_last_night = last_night
	if SPOTS.has(next_to):
		position = (SPOTS[next_to] + Vector2(-60, 0)).clamp(Vector2(30, FLOOR_TOP), Vector2(WIDTH - 30.0, FLOOR_BOTTOM))
	_follow()


func is_talking() -> bool:
	return not _lines.is_empty()


## "NAME: text", or "" if nobody is talking.
func line() -> String:
	return _lines[_line] if is_talking() else ""


func update(delta: float, move: Vector2) -> void:
	if is_talking() or move == Vector2.ZERO:
		return
	message = ""
	if move.x != 0.0:
		face = signf(move.x)
	position = (position + move.limit_length(1.0) * SPEED * delta).clamp(Vector2(30, FLOOR_TOP), Vector2(WIDTH - 30.0, FLOOR_BOTTOM))
	_follow()


func _follow() -> void:
	camera_x = clampf(position.x - 480.0, 0.0, WIDTH - 960.0)


## Whoever or whatever is close enough to talk to, or "".
func near() -> String:
	var found: String = ""
	for id: String in SPOTS:
		var gap: Vector2 = (SPOTS[id] - position).abs()
		if gap.x > REACH.x or gap.y > REACH.y:
			continue
		if found == "" or position.distance_to(SPOTS[id]) < position.distance_to(SPOTS[found]):
			found = id
	return found


## The first button. Returns true to leave.
func press() -> bool:
	if is_talking():
		_line += 1
		if _line >= _lines.size():
			stop_talking()
		return false
	var id: String = near()
	if id == DOOR:
		return true
	if id == COUNTER:
		_collect()
	elif Goods.THINGS.has(id):
		_use(id)
	elif Goods.WORKERS.has(id):
		if progress.workers().has(id):
			_talk(id)
		else:
			message = MISSING[id]
	return false


func stop_talking() -> void:
	_lines = []
	_line = 0
	partner = ""


func _talk(id: String) -> void:
	var talk: int = int(_heard.get(id, 0))
	_heard[id] = talk + 1
	_lines = TALKS[id][talk % TALKS[id].size()]
	_line = 0
	partner = id
	message = ""
	face = 1.0 if SPOTS[id].x >= position.x else -1.0


func _collect() -> void:
	var got: PackedStringArray = progress.collect()
	if not got.is_empty():
		sounds.append("coin")
		message = "You got " + ", ".join(got) + "."
	elif progress.is_shelf_waiting():
		message = "Your pockets are full. Eat something."
	else:
		message = "Nothing yet. They work while you’re out."


## The first press buys the first level. After that, it uses whatever can be used.
func _use(id: String) -> void:
	if not progress.things.has(id):
		upgrade()
	elif id == "ring":
		_open_ring()
	elif id == "piano":
		sounds.append("tune")
		message = "It knows one tune."
	else:
		message = Goods.thing_text(id, int(progress.things[id])) + "."


func _open_ring() -> void:
	if progress.creatures.size() < 2:
		message = "It takes two to fight."
		return
	night = _last_night if _last_night != null else FightNight.new(progress)
	_last_night = night
	night.message = ""


func upgrade() -> void:
	var id: String = near()
	var cost: int = progress.thing_price(id)
	if cost == 0:
		message = "It can’t get any better."
	elif progress.buy_thing(id):
		sounds.append("coin")
		message = "Sold! " + Goods.thing_text(id, int(progress.things[id])) + "."
	else:
		message = "You need %d more crowns." % (cost - progress.crowns)


## The other button: the next level of a thing, or a fight. Returns the level to start, or "".
func challenge() -> String:
	var id: String = near()
	if not is_talking() and Goods.THINGS.has(id):
		upgrade()
		return ""
	if is_talking() or not Goods.WORKERS.has(id) or not progress.creatures.has(id):
		return ""
	if progress.team_against(id).is_empty():
		message = "There’s nobody else to fight on your side yet."
		return ""
	return "duel_" + id
