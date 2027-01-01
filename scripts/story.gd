extends RefCounted
## Plays a scene step by step, as plain data. No nodes, so tests can call it directly.

const Battle = preload("res://scripts/battle.gd")
const Cast = preload("res://scripts/cast.gd")
const StoryScript = preload("res://scripts/story_script.gd")

enum Mode { SAY, DIRECTION, CARD, CHOICE, WAIT, WALK, FIGHT, PRESS, HOLD, RELEASE, DONE }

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
const WALK_ON_SPEED: float = 420.0
const TOWN_TIME: float = 3.0
## Where the cast stands. The first name on each side is nearest to the middle.
const CAST_LEFT: float = 400.0
const CAST_RIGHT: float = 560.0
const CAST_SPACING: float = 92.0
const CAST_DEPTHS: Array[float] = [410.0, 445.0, 385.0, 430.0]
## While a button is held down, lines go on by themselves after this long.
const HELD_LINE_TIME: float = 1.3
const HELD_LETTER_TIME: float = 0.035
## How often something else is said to a player who won't let go.
const RELEASE_LINE_TIME: float = 5.0
const SHAKE_TIME: float = 0.5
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
	## On the way out. Gone once there.
	var leaving: bool = false
	## Things have no name and no face.
	var is_prop: bool = false
	## Which way to look after walking on, or 0 to keep looking ahead.
	var turn: float = 0.0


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

var sky: Color = Color(0.36, 0.44, 0.52)
var ground: Color = Color(0.33, 0.42, 0.3)
var town: String = ""
var town_time: float = 0.0
## For PRESS, HOLD and RELEASE: what else is on the screen, and how far along it is, from 0 to 1.
var prompt_line: String = ""
var progress: float = 0.0
## Not empty while the player has to keep a button down for the scene to go on.
var holding: String = ""
var is_held: bool = false
var fight_id: String = ""
## What the last fight says to a player who loses it.
var lose_line: String = ""
## Creatures that have joined so far. main.gd takes them out.
var joined: Array[String] = []
## Sounds to play. main.gd takes them out.
var sounds: Array[String] = []
var shake_time: float = 0.0
## 0 is a clear screen and 1 is a blank one.
var fade: float = 0.0
var fade_goal: float = 0.0
var fade_color: Color = Color.BLACK

var _lines: PackedStringArray = PackedStringArray()
var _wait: float = 0.0
var _barks: Array[Dictionary] = []
var _bark_queue: Array[Dictionary] = []
var _crumbling: Dictionary = {}
var _stick_was_pushed: bool = false
var _dodge_taught: bool = false
var _words: Dictionary = {}
var _heard_falls: int = 0
var _heard_tricks: int = 0
var _heard_sentences: int = 0


## "told" is what the scene may know from before: choices, and words to fill in, such as {time}.
func _init(new_steps: Array[Dictionary], told: Dictionary = {}) -> void:
	steps = new_steps
	choices["pronoun"] = int(told.get("pronoun", 0))
	_words = told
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
## Whether the next button would do something, apart from in fights and walks.
func can_press() -> bool:
	return holding == "" and mode in [Mode.SAY, Mode.DIRECTION, Mode.CARD, Mode.CHOICE, Mode.PRESS]


func press() -> void:
	match mode:
		Mode.SAY, Mode.DIRECTION:
			if is_typing():
				letters = text.length()
			elif holding == "":
				next()
		Mode.CARD, Mode.PRESS:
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
		"town":
			_enter_town(step)
		"cast":
			_set_cast(step["left"], step["right"])
		"press":
			mode = Mode.PRESS
			prompt = step["prompt"]
			prompt_line = fill_in(" ".join(step["lines"]))
			return true
		"hold", "release":
			mode = Mode.HOLD if step["op"] == "hold" else Mode.RELEASE
			prompt = step["prompt"]
			_lines = step["lines"]
			prompt_line = ""
			progress = 0.0
			_wait = float(step.get("time", 0.0))
			return true
		"holding":
			holding = step["prompt"]
		"if":
			if str(int(choices.get(step["words"][0], 0))) != step["words"][1]:
				_skip_to(["else", "end"])
		"else":
			_skip_to(["end"])
		"goto":
			for i: int in steps.size():
				if steps[i]["op"] == "label" and steps[i]["words"][0] == step["words"][0]:
					index = i
		"end", "label":
			pass
		"fight":
			mode = Mode.FIGHT
			fight_id = step["id"]
			enemy_name = step["name"]
			lose_line = ""
			for spoken: Dictionary in _barks:
				if spoken["on"] == "lose":
					lose_line = fill_in(spoken["text"])
			battle = null
			_wait = VICTORY_WAIT
			return true
		_:
			return _start_command(step["op"], step["words"])
	return false


func _skip_to(ops: Array[String]) -> void:
	while index < steps.size() - 1 and not ops.has(steps[index + 1]["op"]):
		index += 1
	index += 1


## A new place: everybody from the last one is gone.
func _enter_town(step: Dictionary) -> void:
	sky = Color.from_string(step["sky"], sky)
	ground = Color.from_string(step["ground"], ground)
	town = step["name"]
	town_time = TOWN_TIME
	actors.clear()
	waters.clear()
	camera_x = 0.0
	camera_goal = 0.0


## Says who is here. New people walk in, and the rest walk out.
func _set_cast(left: PackedStringArray, right: PackedStringArray) -> void:
	var is_empty: bool = actors.is_empty()
	for who: Actor in actors:
		if not who.is_prop and not left.has(who.id) and not right.has(who.id):
			who.leaving = true
			who.speed = WALK_ON_SPEED
			who.goal = Vector2(camera_goal + (-120.0 if who.position.x < camera_goal + 480.0 else 1080.0), who.position.y)
	for side: int in 2:
		var names: PackedStringArray = left if side == 0 else right
		for i: int in names.size():
			var at: Vector2 = Vector2(camera_goal, CAST_DEPTHS[i % CAST_DEPTHS.size()])
			at.x += CAST_LEFT - i * CAST_SPACING if side == 0 else CAST_RIGHT + i * CAST_SPACING
			var who: Actor = actor(names[i])
			if who == null:
				who = Actor.new()
				who.id = names[i]
				who.name = names[i].replace("_", " ")
				who.color = Cast.color(who.id)
				who.size = Cast.size(who.id)
				who.position = at if is_empty else Vector2(camera_goal + (-80.0 if side == 0 else 1040.0), at.y)
				actors.append(who)
			elif who.leaving or who.hidden:
				who.position = Vector2(camera_goal + (-80.0 if side == 0 else 1040.0), at.y)
			# Somebody enormous stands at the back.
			if who.size.y > 100.0:
				at.y = 320.0
				who.position.y = at.y
			who.leaving = false
			who.hidden = false
			who.goal = at
			who.speed = WALK_ON_SPEED
			who.face = 1.0 if side == 0 else -1.0
			who.turn = who.face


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
		"join":
			joined.append(words[0])
		"tune":
			sounds.append("tune")
		"sound":
			sounds.append(words[0])
		"shake":
			shake_time = float(words[0])
			sounds.append("crash")
		"fade":
			fade_goal = 0.0 if words[0] == "in" else 1.0
			if words[0] != "in":
				fade_color = Color.WHITE if words[0] == "white" else Color.BLACK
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
	_wait = 0.0


## {one/two} becomes the word that matches the "pronoun" choice.
func fill_in(line: String) -> String:
	var filled: String = line
	var start: int = filled.find("{")
	while start >= 0:
		var end: int = filled.find("}", start)
		if end < 0:
			break
		var inside: String = filled.substr(start + 1, end - start - 1)
		if _words.has(inside):
			inside = str(_words[inside])
		var words: PackedStringArray = inside.split("/")
		var word: String = words[mini(int(choices.get("pronoun", 0)), words.size() - 1)]
		filled = filled.substr(0, start) + word + filled.substr(end + 1)
		start = filled.find("{", start + word.length())
	return filled


func update(delta: float, move: Vector2 = Vector2.ZERO, run: bool = false, held: bool = false) -> void:
	is_held = held
	town_time = maxf(0.0, town_time - delta)
	shake_time = maxf(0.0, shake_time - delta)
	fade = move_toward(fade, fade_goal, delta)
	# Letting go stops the scene until the button is down again.
	if holding != "" and not held and mode in [Mode.SAY, Mode.DIRECTION]:
		return
	letters += LETTERS_PER_SECOND * delta
	for who: Actor in actors:
		_update_actor(who, delta)
	match mode:
		Mode.WAIT:
			_wait -= delta
			if _wait <= 0.0:
				next()
		Mode.SAY, Mode.DIRECTION:
			if holding != "" and not is_typing():
				_wait += delta
				if _wait >= HELD_LINE_TIME + text.length() * HELD_LETTER_TIME:
					next()
		Mode.HOLD:
			if held:
				progress += delta / _wait
				prompt_line = _line_at(progress)
				if progress >= 1.0:
					next()
		Mode.RELEASE:
			if not held:
				next()
			elif not _lines.is_empty():
				progress = minf(1.0, progress + delta / (RELEASE_LINE_TIME * _lines.size()))
				prompt_line = _line_at(progress)
		Mode.CHOICE:
			_update_choice(move)
		Mode.WALK:
			_update_walk(delta, move, run)
		Mode.FIGHT:
			_update_fight(delta)
	camera_x = move_toward(camera_x, camera_goal, CAMERA_SPEED * delta)


func _line_at(part: float) -> String:
	if _lines.is_empty():
		return ""
	return fill_in(_lines[mini(int(part * _lines.size()), _lines.size() - 1)])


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
	if who.position == who.goal:
		who.hidden = who.hidden or who.leaving
		if who.turn != 0.0:
			who.face = who.turn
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
	_shout("start")
	if battle.hits_landed > 0:
		_shout("hit")
	if battle.swaps > 0:
		_shout("swap")
	if battle.last_combo != "":
		_shout("combo")
	while _heard_falls < battle.beaten:
		_heard_falls += 1
		_shout("fall", true)
	while _heard_tricks < battle.tricks_done:
		_heard_tricks += 1
		_shout("trick", true)
	if battle.songs > 0:
		_shout("song")
	if battle.left() <= 0.5:
		_shout("half")
	if battle.left() <= 0.2:
		_shout("low")
	if battle.windups_started > 0:
		_shout("lunge")
	if battle.lesson == Battle.Lesson.DODGE:
		_dodge_taught = true
	elif (_dodge_taught or not battle.intro and battle.dodges > 0) and not battle.cleared:
		_shout("dodge")
	# Nobody can lose to the last boss. It only starts again, so this is where its line goes.
	_heard_sentences = mini(_heard_sentences, battle.sentences)
	if _heard_sentences < battle.sentences:
		_heard_sentences = battle.sentences
		for spoken: Dictionary in _barks:
			if spoken["on"] == "lose":
				bark = spoken
				bark_time = BARK_TIME
	if bark_time <= 0.0:
		bark = {}
		if not _bark_queue.is_empty():
			bark = _bark_queue.pop_front()
			bark_time = BARK_TIME
	if battle.cleared:
		_wait -= delta
		if _wait <= 0.0:
			battle = null
			_heard_falls = 0
			_heard_tricks = 0
			_heard_sentences = 0
			bark = {}
			_barks.clear()
			_bark_queue.clear()
			next()


func _shout(event: String, only_one: bool = false) -> void:
	var found: Array[Dictionary] = _barks.filter(func(spoken: Dictionary) -> bool: return spoken["on"] == event)
	for spoken: Dictionary in found.slice(0, 1) if only_one else found:
		_bark_queue.append(spoken)
		_barks.erase(spoken)
