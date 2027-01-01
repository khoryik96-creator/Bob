extends RefCounted
## Plays a scene step by step, as plain data. No nodes, so tests can call it directly.

const Battle = preload("res://scripts/battle.gd")
const StoryScript = preload("res://scripts/story_script.gd")

enum Mode { SAY, DIRECTION, CARD, CHOICE, WAIT, WALK, FIGHT, DONE }

const LETTERS_PER_SECOND: float = 55.0
const ACTOR_SPEED: float = 170.0
const WALK_SPEED: float = 190.0
const SPRINT_SPEED: float = 430.0
## Written instead of a joke when holding run should really run.
const SPRINT: String = "sprint"
const GAG_TIME: float = 1.3
const HOP_SPEED: float = 320.0
const BARK_TIME: float = 3.0
const VICTORY_WAIT: float = 1.0
const CAMERA_LEAD: float = 400.0
const CAMERA_SPEED: float = 420.0


class Actor:
	var id: String = ""
	var name: String = ""
	var color: Color = Color.WHITE
	var size: Vector2 = Vector2(36, 44)
	var position: Vector2 = Vector2.ZERO
	var goal: Vector2 = Vector2.ZERO
	var speed: float = ACTOR_SPEED
	var face: float = 1.0
	var height: float = 0.0
	var rise: float = 0.0
	var hidden: bool = false
	var lying: bool = false
	var falling: bool = false
	## Things have no name and no face.
	var is_prop: bool = false


var steps: Array[Dictionary] = []
var index: int = -1
var mode: Mode = Mode.DONE
var actors: Array[Actor] = []
var waters: Array[Vector2] = []
var speaker: String = ""
var how: String = ""
var text: String = ""
var letters: float = 0.0
var card: PackedStringArray = PackedStringArray()
var options: PackedStringArray = PackedStringArray()
var selected: int = 0
## Which option the player took, by the name of the choice.
var choices: Dictionary = {}
var book: bool = false
## The still on the screen, by file name, or "". The note says what it should show.
var picture: String = ""
var picture_note: String = ""
var camera_x: float = 0.0
var camera_goal: float = 0.0
var walker: Actor = null
var walk_goal: float = 0.0
var prompt: String = ""
var gag: String = ""
var gag_time: float = 0.0
var enemy_name: String = ""
## The fight this scene is waiting for. main.gd runs it.
var battle: Battle = null
var bark: Dictionary = {}
var bark_time: float = 0.0

var _wait: float = 0.0
var _barks: Array[Dictionary] = []
var _bark_queue: Array[Dictionary] = []
var _crumbling: Dictionary = {}
var _stick_was_pushed: bool = false
var _dodge_taught: bool = false


func _init(new_steps: Array[Dictionary]) -> void:
	steps = new_steps
	next()


func actor(id: String) -> Actor:
	for who: Actor in actors:
		if who.id == id:
			return who
	return null


func actor_named(name: String) -> Actor:
	for who: Actor in actors:
		if who.name == name and not who.hidden:
			return who
	return null


func is_typing() -> bool:
	return mode in [Mode.SAY, Mode.DIRECTION] and int(letters) < text.length()


## The player pressed a button: finish the line first, then go on.
func press() -> void:
	match mode:
		Mode.SAY, Mode.DIRECTION:
			if is_typing():
				letters = text.length()
			else:
				next()
		Mode.CARD:
			next()
		Mode.CHOICE:
			choices[steps[index]["key"]] = selected
			next()


## Runs quick steps until one needs time or a button.
func next() -> void:
	while index < steps.size():
		index += 1
		if index >= steps.size():
			mode = Mode.DONE
		elif _start(steps[index]):
			return


## Returns true for steps that have to wait.
func _start(step: Dictionary) -> bool:
	match step["op"]:
		"say":
			mode = Mode.SAY
			speaker = step["who"]
			how = fill_in(step["how"])
			_type(step["text"])
			return true
		"direction":
			mode = Mode.DIRECTION
			speaker = ""
			how = ""
			_type(step["text"])
			return true
		"card":
			mode = Mode.CARD
			card = PackedStringArray()
			for line: String in step["lines"]:
				card.append(fill_in(line))
			return true
		"choice":
			mode = Mode.CHOICE
			options = step["options"]
			selected = 0
			_stick_was_pushed = true
			return true
		"picture":
			picture = "" if step["name"] == "off" else str(step["name"])
			picture_note = step["note"]
		"walk":
			mode = Mode.WALK
			walker = actor(step["id"])
			walk_goal = step["x"]
			prompt = step["prompt"]
			gag = fill_in(step["gag"])
			gag_time = 0.0
			return true
		"bark":
			_barks.append(step)
		"fight":
			mode = Mode.FIGHT
			enemy_name = step["name"]
			battle = null
			_wait = VICTORY_WAIT
			return true
		_:
			return _start_command(step["op"], step["words"])
	return false


func _start_command(op: String, words: PackedStringArray) -> bool:
	match op:
		"actor", "prop":
			_add_actor(words, op == "prop")
		"wait":
			mode = Mode.WAIT
			_wait = float(words[0])
			return true
		"camera":
			camera_goal = float(words[0])
		"cut":
			camera_goal = float(words[0])
			camera_x = camera_goal
		"water":
			waters.append(Vector2(float(words[0]), float(words[1])))
		"book":
			book = words[0] == "open"
		"crumble":
			_crumbling[words[0]] = words[1]
		_:
			_tell_actor(actor(words[0]), op, words)
	return false


func _tell_actor(who: Actor, op: String, words: PackedStringArray) -> void:
	match op:
		"move":
			who.goal = Vector2(float(words[1]), float(words[2]))
			who.speed = float(words[3]) if words.size() > 3 else ACTOR_SPEED
		"place":
			who.goal = Vector2(float(words[1]), float(words[2]))
			who.position = who.goal
		"face":
			who.face = -1.0 if words[1] == "left" else 1.0
		"hide":
			who.hidden = true
		"show":
			who.hidden = false
		"lie":
			who.lying = true
		"stand":
			who.lying = false
		"hop":
			who.rise = HOP_SPEED
		"drop":
			who.falling = true


## Words: id, NAME (with _ for spaces), colour, size, x, y.
func _add_actor(words: PackedStringArray, is_prop: bool) -> void:
	var who: Actor = Actor.new()
	who.id = words[0]
	who.name = words[1].replace("_", " ")
	who.color = Color.from_string(words[2], Color.MAGENTA)
	who.size = Vector2(float(words[3].get_slice("x", 0)), float(words[3].get_slice("x", 1)))
	who.position = Vector2(float(words[4]), float(words[5]))
	who.goal = who.position
	who.is_prop = is_prop
	actors.append(who)


func _type(line: String) -> void:
	text = fill_in(line)
	letters = 0.0


## {one/two} becomes the word that matches the "pronoun" choice.
func fill_in(line: String) -> String:
	var filled: String = line
	var start: int = filled.find("{")
	while start >= 0:
		var end: int = filled.find("}", start)
		if end < 0:
			break
		var words: PackedStringArray = filled.substr(start + 1, end - start - 1).split("/")
		var word: String = words[mini(int(choices.get("pronoun", 0)), words.size() - 1)]
		filled = filled.substr(0, start) + word + filled.substr(end + 1)
		start = filled.find("{", start + word.length())
	return filled


func update(delta: float, move: Vector2 = Vector2.ZERO, run: bool = false) -> void:
	letters += LETTERS_PER_SECOND * delta
	for who: Actor in actors:
		_update_actor(who, delta)
	match mode:
		Mode.WAIT:
			_wait -= delta
			if _wait <= 0.0:
				next()
		Mode.CHOICE:
			_update_choice(move)
		Mode.WALK:
			_update_walk(delta, move, run)
		Mode.FIGHT:
			_update_fight(delta)
	camera_x = move_toward(camera_x, camera_goal, CAMERA_SPEED * delta)


func _update_actor(who: Actor, delta: float) -> void:
	if who.falling:
		who.rise -= Battle.GRAVITY * 0.5 * delta
		who.height += who.rise * delta
		who.hidden = who.hidden or who.height < -400.0
		return
	if who.height > 0.0 or who.rise > 0.0:
		who.height = maxf(0.0, who.height + who.rise * delta)
		who.rise = who.rise - Battle.GRAVITY * delta if who.height > 0.0 else 0.0
	if who.goal.x != who.position.x and not who.is_prop:
		who.face = signf(who.goal.x - who.position.x)
	who.position = who.position.move_toward(who.goal, who.speed * delta)
	for prefix: String in _crumbling:
		if _crumbling[prefix] == who.id:
			_drop_behind(prefix, who)


func _drop_behind(prefix: String, who: Actor) -> void:
	for prop: Actor in actors:
		if prop.is_prop and prop.id.begins_with(prefix) and who.position.x > prop.position.x + prop.size.x * 0.5 + 10.0:
			prop.falling = true


func _update_choice(move: Vector2) -> void:
	var push: float = move.x if absf(move.x) > absf(move.y) else move.y
	var pushed: bool = absf(push) > 0.5
	if pushed and not _stick_was_pushed:
		selected = posmod(selected + int(signf(push)), options.size())
	_stick_was_pushed = pushed


## The player walks there alone. Holding run does whatever the scene says it does.
func _update_walk(delta: float, move: Vector2, run: bool) -> void:
	gag_time = maxf(0.0, gag_time - delta)
	var speed: float = WALK_SPEED
	if run and gag == SPRINT:
		speed = SPRINT_SPEED
	elif run and gag != "":
		gag_time = GAG_TIME
	if gag_time <= 0.0 and move.x != 0.0:
		var way: float = signf(walk_goal - walker.position.x)
		walker.face = signf(move.x)
		walker.position.x += clampf(move.x, -1.0, 1.0) * speed * delta
		walker.position.x = maxf(walker.position.x, camera_x + 30.0)
		if way == 0.0 or signf(walk_goal - walker.position.x) != way:
			walker.position.x = walk_goal
	walker.goal = walker.position
	camera_goal = maxf(camera_goal, walker.position.x - CAMERA_LEAD)
	if walker.position.x == walk_goal:
		next()


## Lines that somebody shouts during the fight, each of them once.
func _update_fight(delta: float) -> void:
	bark_time = maxf(0.0, bark_time - delta)
	if battle == null:
		return
	if battle.hits_landed > 0:
		_shout("hit")
	if battle.windups_started > 0:
		_shout("lunge")
	if battle.lesson == Battle.Lesson.DODGE:
		_dodge_taught = true
	elif _dodge_taught and not battle.cleared:
		_shout("dodge")
	if bark_time <= 0.0:
		bark = {}
		if not _bark_queue.is_empty():
			bark = _bark_queue.pop_front()
			bark_time = BARK_TIME
	if battle.cleared:
		_wait -= delta
		if _wait <= 0.0:
			battle = null
			bark = {}
			_barks.clear()
			_bark_queue.clear()
			next()


func _shout(event: String) -> void:
	for i: int in range(_barks.size() - 1, -1, -1):
		if _barks[i]["on"] == event:
			_bark_queue.push_front(_barks[i])
			_barks.remove_at(i)
