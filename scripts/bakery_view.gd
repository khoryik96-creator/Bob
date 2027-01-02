extends RefCounted
## Drawing for the bakery: the room, everybody in it, and what can be done there.

const Art = preload("res://scripts/art.gd")
const Bakery = preload("res://scripts/bakery.gd")
const BattleView = preload("res://scripts/battle_view.gd")
const Cast = preload("res://scripts/cast.gd")
const Creatures = preload("res://scripts/creatures.gd")
const FightNight = preload("res://scripts/fight_night.gd")
const Goods = preload("res://scripts/goods.gd")
const Progress = preload("res://scripts/progress.gd")
const StoryView = preload("res://scripts/story_view.gd")

const WALL: Color = Color(0.5, 0.34, 0.27)
const PANEL: Color = Color(0.4, 0.26, 0.21)
const FLOOR: Color = Color(0.66, 0.48, 0.33)
const WOOD: Color = Color(0.36, 0.23, 0.17)
const PAPER: Color = Color(0.95, 0.91, 0.82)
const INK: Color = Color(0.15, 0.13, 0.16)
const GOLD: Color = Color(1.0, 0.85, 0.35)
const BREAD: Color = Color(0.9, 0.66, 0.36)
const NIGHT: Color = Color(0.2, 0.24, 0.4)
const SHADE: Color = Color(0.06, 0.04, 0.07, 0.75)


static func draw(on: Node2D, bakery: Bakery) -> void:
	on.draw_set_transform(Vector2(-bakery.camera_x, 0))
	_draw_room(on, bakery.progress)
	# Whoever is further down the screen is nearer, so they go on top.
	var ids: Array = Bakery.SPOTS.keys()
	ids.append("")
	var place: Callable = func(id: String) -> float: return bakery.position.y if id == "" else Bakery.SPOTS[id].y
	ids.sort_custom(func(a: String, b: String) -> bool: return place.call(a) < place.call(b))
	for id: String in ids:
		if id == "":
			_draw_shadow(on, bakery.position, 76.0)
			Art.draw(on, "CINNABAR", bakery.position, Cast.zoomed(Cast.size("CINNABAR")).y, bakery.face, Color.WHITE, 0.0, Art.walked(bakery, bakery.position))
		elif Goods.WORKERS.has(id):
			_draw_worker(on, bakery, id)
		else:
			_draw_thing(on, bakery.progress, id)
	on.draw_set_transform(Vector2.ZERO)
	_draw_top(on, bakery)
	if bakery.night != null:
		_draw_night(on, bakery.night)
	elif bakery.is_talking():
		_draw_line(on, bakery)
	else:
		_draw_choice(on, bakery)


static func _draw_room(on: Node2D, progress: Progress) -> void:
	on.draw_rect(Rect2(0, 0, Bakery.WIDTH, 300), WALL)
	on.draw_rect(Rect2(0, 210, Bakery.WIDTH, 90), PANEL)
	on.draw_rect(Rect2(0, 204, Bakery.WIDTH, 8), WOOD)
	on.draw_rect(Rect2(0, 300, Bakery.WIDTH, 240), FLOOR)
	for i: int in 9:
		on.draw_line(Vector2(0, 300 + i * 30), Vector2(Bakery.WIDTH, 300 + i * 30), FLOOR.darkened(0.12), 2.0)
	for i: int in 10:
		var x: float = 190.0 + i * 300.0
		if i != 1 and i != 3:
			on.draw_rect(Rect2(x - 46, 86, 92, 92), WOOD)
			on.draw_rect(Rect2(x - 40, 92, 80, 80), NIGHT)
			on.draw_rect(Rect2(x - 3, 92, 6, 80), WOOD)
			on.draw_circle(Vector2(x + 20, 112), 3.0, Color(1, 1, 0.9, 0.8))
	on.draw_rect(Rect2(22, 150, 92, 150), WOOD)
	on.draw_rect(Rect2(30, 158, 76, 142), Color(0.55, 0.3, 0.2))
	on.draw_rect(Rect2(90, 226, 8, 8), GOLD)
	# Bread, on shelves.
	for shelf: int in 2:
		on.draw_rect(Rect2(400, 118 + shelf * 44, 200, 6), WOOD)
		for i: int in 7:
			Art.draw_oval(on, Vector2(418 + i * 27, 110 + shelf * 44), Vector2(24, 15), BREAD.darkened(0.08 * (i % 3)))
	# The sign that Cinnabar wrote on, and the new one.
	var title: String = "CINNABAR’S. PLEASE PAY TWICE." if progress.things.has("sign") else "MARTA’S BAKERY. MINE."
	on.draw_rect(Rect2(364, 66, 272, 36), PAPER if progress.things.has("sign") else WOOD)
	_centred(on, Vector2(500, 90), title, 16, INK if progress.things.has("sign") else PAPER)


static func _draw_shadow(on: Node2D, at: Vector2, wide: float) -> void:
	Art.draw_oval(on, at, Vector2(wide, maxf(8.0, wide * 0.2)), Color(0, 0, 0, 0.3))


static func _draw_worker(on: Node2D, bakery: Bakery, id: String) -> void:
	var at: Vector2 = Bakery.SPOTS[id]
	var size: Vector2 = Cast.zoomed(Cast.size(id))
	var is_here: bool = bakery.progress.workers().has(id)
	# Everybody looks at whoever comes in.
	var face: float = 1.0 if bakery.position.x >= at.x else -1.0
	if id == "ALDRIC" and not is_here:
		_draw_empty_chair(on, at)
		return
	_draw_shadow(on, at, size.x)
	var picture: String = BattleView.picture_of(id)
	if picture != "":
		var breath: float = sin(Time.get_ticks_msec() / 500.0 + at.x) * 1.5
		Art.draw(on, picture, at, size.y + breath, face, Color.WHITE if is_here else SHADE)
	else:
		var body: Rect2 = Rect2(at - Vector2(size.x * 0.5, size.y), size)
		on.draw_rect(body, Cast.color(id) if is_here else SHADE)
		if is_here:
			on.draw_rect(Rect2(at + Vector2(face * size.x * 0.25 - 4.0, -size.y * 0.8), Vector2(8, 8)), INK)
	if not is_here:
		_centred(on, at - Vector2(0, size.y * 0.35), "?", 30, Color(1, 1, 1, 0.7))
		return
	_centred(on, at + Vector2(0, 20), name_of(id), 13, Color(1, 1, 1, 0.85))
	_draw_work(on, bakery.progress, id, at - Vector2(0, size.y + 12.0))
	var wins: int = int(bakery.progress.beaten.get("duel_" + id, 0))
	for i: int in wins:
		on.draw_rect(Rect2(at + Vector2(i * 10 - wins * 5, 24), Vector2(6, 6)), GOLD)


static func name_of(id: String) -> String:
	return "Marta" if id == Goods.MARTA else str(Creatures.info(id)["name"])


## A bar that fills up, or what they are waiting for.
static func _draw_work(on: Node2D, progress: Progress, id: String, at: Vector2) -> void:
	if Goods.WORKERS[id]["recipes"].is_empty():
		return
	if progress.jobs.has(id) and float(progress.jobs[id]["done"]) < 1.0:
		on.draw_rect(Rect2(at - Vector2(22, 4), Vector2(44, 6)), Color(0, 0, 0, 0.4))
		on.draw_rect(Rect2(at - Vector2(22, 4), Vector2(44.0 * float(progress.jobs[id]["done"]), 6)), Color(0.55, 0.85, 0.45))
	else:
		_centred(on, at, progress.status_of(id), 12, Color(1.0, 0.8, 0.6, 0.9))


static func _draw_empty_chair(on: Node2D, at: Vector2) -> void:
	_draw_shadow(on, at, 60.0)
	on.draw_rect(Rect2(at + Vector2(-24, -78), Vector2(8, 78)), WOOD)
	on.draw_rect(Rect2(at + Vector2(-24, -34), Vector2(48, 9)), WOOD)
	on.draw_rect(Rect2(at + Vector2(16, -34), Vector2(8, 34)), WOOD)
	on.draw_rect(Rect2(at + Vector2(-6, -48), Vector2(18, 13)), Color.WHITE)
	# Still warm.
	var drift: float = fmod(Time.get_ticks_msec() / 40.0, 24.0)
	on.draw_circle(at + Vector2(3, -54 - drift), 3.0 + drift * 0.1, Color(1, 1, 1, 0.5 - drift / 48.0))


static func _draw_thing(on: Node2D, progress: Progress, id: String) -> void:
	var at: Vector2 = Bakery.SPOTS[id]
	match id:
		"door":
			return
		"counter":
			_draw_counter(on, progress, at)
			return
	if not progress.things.has(id):
		# A chalk outline, and a price.
		on.draw_rect(Rect2(at - Vector2(30, 62), Vector2(60, 62)), Color(1, 1, 1, 0.3), false, 2.0)
		on.draw_rect(Rect2(at - Vector2(28, 44), Vector2(56, 24)), PAPER)
		_centred(on, at - Vector2(0, 27), str(Goods.THINGS[id]["price"]), 16, INK)
		return
	if id != "ring":
		_draw_shadow(on, at, 70.0)
	match id:
		"oven":
			on.draw_rect(Rect2(at - Vector2(40, 92), Vector2(80, 92)), Color(0.45, 0.42, 0.45))
			on.draw_rect(Rect2(at - Vector2(28, 52), Vector2(56, 34)), Color(1.0, 0.5 + 0.1 * sin(Time.get_ticks_msec() / 200.0), 0.15))
		"piano":
			on.draw_rect(Rect2(at - Vector2(42, 74), Vector2(84, 74)), Color(0.2, 0.14, 0.14))
			for i: int in 9:
				on.draw_rect(Rect2(at + Vector2(-38 + i * 8.6, -42), Vector2(7, 14)), PAPER)
		"statue":
			on.draw_rect(Rect2(at - Vector2(32, 24), Vector2(64, 24)), Color(0.6, 0.6, 0.62))
			Art.draw(on, "SILVER_CINNABAR", at - Vector2(0, 24), 100.0, -1.0, Color(1.3, 1.1, 0.6))
		"till":
			on.draw_rect(Rect2(at - Vector2(30, 50), Vector2(60, 50)), Color(0.7, 0.55, 0.25))
			on.draw_rect(Rect2(at - Vector2(22, 42), Vector2(44, 14)), PAPER)
		"sign":
			on.draw_rect(Rect2(at - Vector2(4, 70), Vector2(8, 70)), WOOD)
			on.draw_rect(Rect2(at - Vector2(34, 84), Vector2(68, 34)), PAPER)
			_centred(on, at - Vector2(0, 62), "OPEN", 15, INK)
		"bed":
			on.draw_rect(Rect2(at - Vector2(46, 30), Vector2(92, 30)), WOOD)
			on.draw_rect(Rect2(at - Vector2(42, 44), Vector2(84, 20)), Color(0.75, 0.82, 0.95))
			on.draw_rect(Rect2(at - Vector2(40, 52), Vector2(28, 16)), Color.WHITE)
		"larder":
			on.draw_rect(Rect2(at - Vector2(36, 96), Vector2(72, 96)), WOOD)
			for i: int in 3:
				on.draw_rect(Rect2(at - Vector2(30, 90 - i * 30), Vector2(60, 24)), WOOD.lightened(0.12))
				Art.draw_oval(on, at - Vector2(12, 73 - i * 30), Vector2(18, 14), PAPER.darkened(0.1 * i))
		"book":
			on.draw_rect(Rect2(at - Vector2(5, 48), Vector2(10, 48)), WOOD)
			on.draw_rect(Rect2(at - Vector2(26, 62), Vector2(52, 18)), Color(0.6, 0.25, 0.25))
			on.draw_rect(Rect2(at - Vector2(22, 66), Vector2(44, 14)), PAPER)
		"ring":
			on.draw_rect(Rect2(at - Vector2(74, 26), Vector2(148, 26)), Color(0.3, 0.32, 0.45))
			on.draw_rect(Rect2(at - Vector2(74, 40), Vector2(148, 16)), Color(0.85, 0.85, 0.8))
			for i: int in 2:
				on.draw_rect(Rect2(at + Vector2(-74 + i * 142, -92), Vector2(6, 56)), [Color(0.85, 0.3, 0.25), Color(0.3, 0.5, 0.9)][i])
			for i: int in 3:
				on.draw_line(at + Vector2(-70, -84 + i * 14), at + Vector2(70, -84 + i * 14), PAPER, 2.0)
		"pockets":
			on.draw_rect(Rect2(at - Vector2(28, 66), Vector2(56, 66)), Color(0.45, 0.5, 0.4))
			on.draw_rect(Rect2(at - Vector2(20, 34), Vector2(40, 24)), Color(0.36, 0.4, 0.32))


## Crowns pile up on the left, and snacks on the right.
static func _draw_counter(on: Node2D, progress: Progress, at: Vector2) -> void:
	on.draw_rect(Rect2(at - Vector2(66, 54), Vector2(132, 54)), WOOD)
	on.draw_rect(Rect2(at - Vector2(72, 62), Vector2(144, 10)), WOOD.lightened(0.15))
	var full: float = float(progress.has("crowns")) / progress.room_for("crowns")
	for i: int in ceili(full * 12.0):
		on.draw_rect(Rect2(at + Vector2(-60 + (i % 4) * 13, -70 - int(i / 4.0) * 7), Vector2(11, 6)), GOLD)
	var i: int = 0
	for id: String in Goods.SNACKS:
		if progress.has(id) > 0:
			_draw_snack(on, at + Vector2(4 + i * 20, -62), id)
		i += 1


static func _draw_snack(on: Node2D, at: Vector2, id: String) -> void:
	if id == "coffee":
		on.draw_rect(Rect2(at - Vector2(7, 14), Vector2(14, 14)), Color.WHITE)
		on.draw_rect(Rect2(at - Vector2(5, 14), Vector2(10, 4)), WOOD)
	else:
		Art.draw_oval(on, at - Vector2(0, 7), Vector2(19, 14), {"bun": BREAD, "cake": Color(0.95, 0.55, 0.65)}.get(id, Color(0.85, 0.3, 0.2)))


static func _draw_top(on: Node2D, bakery: Bakery) -> void:
	var progress: Progress = bakery.progress
	on.draw_rect(Rect2(0, 0, 960, 46), Color(0, 0, 0, 0.45))
	_say(on, Vector2(20, 32), "The Bakery", 24, Color.WHITE)
	var x: float = 210.0
	for id: String in Goods.SNACKS:
		_draw_snack(on, Vector2(x, 32), id)
		_say(on, Vector2(x + 16, 30), "%d / %d" % [int(progress.snacks.get(id, 0)), progress.pocket_size()], 16, Color.WHITE)
		x += 78.0
	_say(on, Vector2(760, 31), "Crowns: %d" % progress.crowns, 22, GOLD)
	var larder: PackedStringArray = PackedStringArray()
	for id: String in Goods.MATERIALS:
		larder.append("%s %d / %d" % [Goods.name_of(id), progress.has(id), progress.room_for(id)])
	_say(on, Vector2(560, 64), "   ".join(larder), 13, Color(1, 1, 1, 0.75))


static func _draw_line(on: Node2D, bakery: Bakery) -> void:
	var line: String = bakery.line()
	var who: String = line.get_slice(":", 0)
	var head: Vector2 = bakery.position - Vector2(bakery.camera_x, Cast.zoomed(Cast.size("CINNABAR")).y)
	if who != "CINNABAR":
		head = Bakery.SPOTS[bakery.partner] - Vector2(bakery.camera_x, Cast.zoomed(Cast.size(bakery.partner)).y)
	StoryView.draw_speech(on, head, StoryView.BUBBLE_WIDTH, who, "", line.trim_prefix(who + ": "), 999)


## What is here, and which buttons do something.
static func _draw_choice(on: Node2D, bakery: Bakery) -> void:
	var id: String = bakery.near()
	var progress: Progress = bakery.progress
	var title: String = ""
	var text: String = ""
	var help: String = ""
	if Goods.WORKERS.has(id):
		if progress.workers().has(id):
			title = name_of(id) + ". " + str(Goods.WORKERS[id]["job"])
			text = progress.status_of(id)
			if not Goods.WORKERS[id]["recipes"].is_empty():
				text = Goods.recipe_text(progress.recipe_of(id)) + ". " + text
			if progress.team.has(id):
				text += ". Half days, because of the team"
			help = "Talk: J or A"
			if progress.creatures.has(id):
				var tier: int = mini(int(progress.beaten.get("duel_" + id, 0)), Progress.TIER_NAMES.size() - 1)
				help += "     Challenge (%s): K or Y" % Progress.TIER_NAMES[tier]
		else:
			title = "Nobody yet"
			text = Bakery.MISSING[id]
	elif Goods.THINGS.has(id):
		var level: int = int(progress.things.get(id, 0))
		var cost: int = progress.thing_price(id)
		title = Goods.THINGS[id]["name"] + (", level %d" % level if level > 0 and Goods.THINGS[id]["amounts"].size() > 1 else "")
		text = Goods.thing_text(id, maxi(1, level))
		if level == 0:
			help = "Buy for %d crowns: J or A" % cost
		else:
			help = {"ring": "Fight Night: J or A", "piano": "Play: J or A"}.get(id, "")
			if cost > 0:
				help += "     Make it better for %d crowns: K or Y" % cost
	elif id == Bakery.COUNTER:
		title = "The Counter"
		text = "%d of %d crowns" % [progress.has("crowns"), progress.room_for("crowns")]
		for snack: String in Goods.SNACKS:
			if progress.has(snack) > 0:
				text += ", %d × %s" % [progress.has(snack), Goods.SNACKS[snack]["name"]]
		help = "Collect: J or A"
	elif id == Bakery.DOOR:
		title = "The Door"
		help = "Go out: J or A"
	if bakery.message != "":
		text = bakery.message
	if title == "" and text == "":
		_centred(on, Vector2(480, 526), "Walk: WASD or stick     Leave: L or B", 15, Color(1, 1, 1, 0.75))
		return
	var lines: PackedStringArray = StoryView.split_lines(text, 670.0, 16)
	var top: float = 534.0 - lines.size() * 22.0 - (46.0 if title != "" else 16.0)
	on.draw_rect(Rect2(130, top, 700, 534.0 - top), PAPER)
	if title != "":
		_centred(on, Vector2(480, top + 20), title, 17, Color(0.55, 0.3, 0.25))
		_centred(on, Vector2(480, 528), help, 14, Color(INK, 0.65))
	for i: int in lines.size():
		_centred(on, Vector2(480, top + (42.0 if title != "" else 23.0) + i * 22.0), lines[i], 16, INK)


## The blackboard: who fights, and what happens to the money.
static func _draw_night(on: Node2D, night: FightNight) -> void:
	on.draw_rect(Rect2(0, 0, 960, 540), Color(0, 0, 0, 0.5))
	on.draw_rect(Rect2(150, 60, 660, 420), WOOD)
	on.draw_rect(Rect2(160, 70, 640, 400), Color(0.13, 0.2, 0.18))
	_centred(on, Vector2(480, 108), "FIGHT NIGHT", 30, PAPER)
	var ids: Array[String] = night.fighters()
	for side: int in 2:
		var picture: String = BattleView.picture_of(ids[side])
		var feet: Vector2 = Vector2(82 + side * 796, 330)
		var size: Vector2 = Cast.zoomed(Cast.size(ids[side])) * 1.3
		if picture != "":
			Art.draw(on, picture, feet, size.y, 1.0 - side * 2.0)
		else:
			on.draw_rect(Rect2(feet - Vector2(size.x * 0.5, size.y), size), Cast.color(ids[side]))
	var is_bookmaker: bool = night.role == FightNight.Role.BOOKMAKER
	var rows: Array = []
	for side: int in 2:
		rows.append([["Red", "Blue"][side], "%s, level %d" % [name_of(ids[side]), night.progress.level_of(ids[side])], "pays %.1f for 1" % night.odds(side)])
	rows.append(["You", ["Bet on red", "Bet on blue", "Take everybody’s bets"][night.role], ""])
	rows.append(["Stake", "-" if is_bookmaker else "%d crowns" % FightNight.STAKES[night.stake], ""])
	rows.append(["A Chilli Bun", ["For nobody", "For red. Nobody saw that", "For blue. Nobody saw that"][night.bribe], "you have %d" % int(night.progress.snacks.get("chilli", 0))])
	rows.append(["", "Ring the bell", ""])
	for i: int in rows.size():
		var y: float = 156.0 + i * 38.0
		var is_chosen: bool = i == night.row
		if is_chosen:
			on.draw_rect(Rect2(172, y - 24, 616, 34), Color(1, 1, 1, 0.12))
		_say(on, Vector2(186, y), rows[i][0], 17, [Color(1.0, 0.5, 0.45), Color(0.55, 0.75, 1.0)][i] if i < 2 else Color(1, 1, 1, 0.6))
		_centred(on, Vector2(470, y), "<  %s  >" % rows[i][1] if is_chosen and i < 5 else rows[i][1], 19, PAPER)
		_say(on, Vector2(668, y), rows[i][2], 14, GOLD)
	var notes: PackedStringArray = PackedStringArray()
	if is_bookmaker:
		notes.append("The others have bet %d crowns on red, and %d on blue." % [night.crowd_on(0), night.crowd_on(1)])
		notes.append("You keep what’s left: %d if red wins, %d if blue does." % [night.takings(0), night.takings(1)])
	else:
		notes.append("If %s wins, you get %d crowns." % [["red", "blue"][night.role], roundi(FightNight.STAKES[night.stake] * night.odds(night.role))])
		notes.append("If not, it was for a good cause. Yours isn’t one.")
	if night.message != "":
		notes = PackedStringArray([night.message, ""])
	_centred(on, Vector2(480, 396), notes[0], 16, GOLD)
	_centred(on, Vector2(480, 420), notes[1], 16, Color(1, 1, 1, 0.75))
	_centred(on, Vector2(480, 456), "Choose: arrows or stick     Start: J or A     Back: L or B", 14, Color(1, 1, 1, 0.55))


static func _centred(on: Node2D, at: Vector2, text: String, size: int, color: Color) -> void:
	_say(on, at - Vector2(ThemeDB.fallback_font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x * 0.5, 0), text, size, color)


static func _say(on: Node2D, at: Vector2, text: String, size: int, color: Color) -> void:
	on.draw_string(ThemeDB.fallback_font, at, text, HORIZONTAL_ALIGNMENT_LEFT, -1, size, color)
