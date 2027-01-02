extends RefCounted
## Drawing for a scene: the people in it, speech bubbles and cards.

const Art = preload("res://scripts/art.gd")
const Battle = preload("res://scripts/battle.gd")
const Cast = preload("res://scripts/cast.gd")
const Story = preload("res://scripts/story.gd")

## Put "name.png" here and it replaces the placeholder for "picture name".
const PICTURES: String = "res://story/pictures/%s.png"
const PAPER: Color = Color(0.95, 0.91, 0.82)
const INK: Color = Color(0.15, 0.13, 0.16)
const SIZE: int = 20
const LINE: float = 26.0
const BUBBLE_WIDTH: float = 380.0
## Wider and lower during a fight, so that bubbles hide less of it.
const BARK_WIDTH: float = 470.0
## The top of the cat's head, on the chair where it watches the fights.
const CAT_HEAD: Vector2 = Vector2(906, 178)


static func draw_world(on: Node2D, story: Story) -> void:
	on.draw_rect(Rect2(-10, -10, 980, 560), story.sky)
	for i: int in range(-1, 8):
		var spacing: float = 190.0
		var shift: float = fmod(story.camera_x * 0.3, spacing)
		var number: int = i + int(story.camera_x * 0.3 / spacing)
		var tall: float = 90.0 + 30.0 * (posmod(number, 3) - 1)
		on.draw_rect(Rect2(i * spacing - shift, 270.0 - tall, spacing * 0.9, tall), story.sky.lerp(story.ground, 0.45).darkened(0.12))
	on.draw_rect(Rect2(-10, 262, 980, 290), story.ground)
	for water: Vector2 in story.waters:
		on.draw_rect(Rect2(water.x - story.camera_x, 262, water.y - water.x, 290), Color(0.2, 0.36, 0.5))
	var by_depth: Array[Story.Actor] = story.actors.duplicate()
	by_depth.sort_custom(func(a: Story.Actor, b: Story.Actor) -> bool:
		return a.position.y < b.position.y if a.is_prop == b.is_prop else a.is_prop)
	for who: Story.Actor in by_depth:
		if not who.hidden:
			_draw_actor(on, who, story.camera_x)


static func _draw_actor(on: Node2D, who: Story.Actor, camera_x: float) -> void:
	var full: Vector2 = who.size if who.is_prop else Cast.zoomed(who.size)
	var size: Vector2 = Vector2(full.y, full.x * 0.7) if who.lying else full
	var ground: Vector2 = who.position - Vector2(camera_x, 0)
	var feet: Vector2 = ground - Vector2(0, who.height)
	if not who.is_prop:
		Art.draw_oval(on, ground, Vector2(size.x, 10), Color(0, 0, 0, 0.3))
	var picture: String = "" if who.is_prop else Cast.picture(who.name)
	if picture != "":
		var walked: float = Art.walked(who, who.position)
		Art.draw(on, picture, feet, full.y, who.face, Color.WHITE, PI * 0.5 if who.lying else 0.0, walked)
		_centred(on, feet + Vector2(0, 20), who.name, 13, Color(1, 1, 1, 0.8))
		return
	on.draw_rect(Rect2(feet - Vector2(size.x * 0.5, size.y), size), who.color)
	if who.is_prop:
		return
	if not who.lying:
		var eye: Vector2 = feet + Vector2(who.face * size.x * 0.25 - 4.0, -size.y * 0.8)
		on.draw_rect(Rect2(eye, Vector2(8, 8)), INK)
	_centred(on, feet + Vector2(0, 20), who.name, 13, Color(1, 1, 1, 0.8))


## A still that fills the space without being stretched. Until the art exists, a frame says what goes there.
static func _draw_picture(on: Node2D, story: Story, space: Rect2) -> void:
	var texture: Texture2D = Art.texture(PICTURES % story.picture)
	if texture != null:
		var size: Vector2 = texture.get_size()
		var part: Vector2 = space.size / maxf(space.size.x / size.x, space.size.y / size.y)
		on.draw_texture_rect_region(texture, space, Rect2((size - part) * 0.5, part))
		return
	on.draw_rect(space, Color(0.24, 0.27, 0.36))
	on.draw_rect(space.grow(-12), Color(1, 1, 1, 0.25), false, 2.0)
	var lines: PackedStringArray = split_lines(story.picture_note, space.size.x - 160.0, 22)
	var middle: Vector2 = space.get_center()
	_centred(on, middle - Vector2(0, lines.size() * 15.0 + 20.0), "PICTURE: " + story.picture, 15, Color(1, 0.8, 0.4))
	for i: int in lines.size():
		_centred(on, middle + Vector2(0, (i - lines.size() * 0.5) * 30.0 + 22.0), lines[i], 22, Color.WHITE)


## Under the fade and the words.
static func draw_still(on: Node2D, story: Story) -> void:
	if story.picture != "" and not story.book:
		_draw_picture(on, story, Rect2(0, 0, 960, 540))


static func draw_words(on: Node2D, story: Story) -> void:
	match story.mode:
		Story.Mode.SAY:
			if story.book:
				_draw_page(on, story)
			else:
				var head: Vector2 = actor_head(story, story.speaker) if story.picture == "" else Vector2.INF
				draw_speech(on, head, BUBBLE_WIDTH, story.speaker, story.how, story.text, int(story.letters))
		Story.Mode.DIRECTION:
			if story.book:
				_draw_page(on, story)
			else:
				_draw_caption(on, story.text, int(story.letters))
		Story.Mode.CARD:
			_draw_card(on, story.card, -1)
		Story.Mode.CHOICE:
			_draw_card(on, story.options, story.selected)
		Story.Mode.WALK:
			_draw_walk(on, story)
		Story.Mode.PRESS, Story.Mode.HOLD, Story.Mode.RELEASE:
			_draw_prompt(on, story)
		Story.Mode.FIGHT:
			if not story.bark.is_empty():
				_draw_bark(on, story)


static func draw_town(on: Node2D, story: Story) -> void:
	if story.town_time > 0.0 and story.picture == "" and not story.book:
		_centred(on, Vector2(480, 110), story.town, 40, Color(1, 1, 1, minf(1.0, story.town_time)))
	if story.holding != "" and not story.is_held:
		_centred(on, Vector2(480, 130), story.holding + "  (J or A)", 32, Color.WHITE)
	if story.fade > 0.0:
		on.draw_rect(Rect2(0, 0, 960, 540), Color(story.fade_color, story.fade))


static func _draw_prompt(on: Node2D, story: Story) -> void:
	var middle: Rect2 = Rect2(280, 84, 400, 64)
	on.draw_rect(middle, PAPER)
	_centred(on, middle.get_center() + Vector2(0, 4), story.prompt, 30, INK)
	var button: String = "Press J or A"
	if story.mode == Story.Mode.HOLD:
		button = "Hold J or A"
		on.draw_rect(Rect2(280, 148, 400.0 * story.progress, 8), Color(0.95, 0.65, 0.3))
	elif story.mode == Story.Mode.RELEASE:
		button = "Let go of the button"
	_centred(on, middle.get_center() + Vector2(0, 24), button, 13, Color(INK, 0.6))
	if story.prompt_line != "":
		_draw_caption(on, story.prompt_line, 999)


static func _draw_walk(on: Node2D, story: Story) -> void:
	if story.gag_time > 0.0:
		_draw_caption(on, story.gag, 999)
	elif story.prompt != "":
		_centred(on, Vector2(480, 130), story.prompt + "  (Shift or B)", 26, Color.WHITE)
	var arrow: String = ">" if story.walk_goal > story.walker.position.x else "<"
	_centred(on, Vector2(480, 170), "Walk " + arrow, 20, Color(1, 1, 1, 0.7))


static func _draw_page(on: Node2D, story: Story) -> void:
	on.draw_rect(Rect2(0, 0, 960, 540), Color(0.3, 0.2, 0.16))
	on.draw_rect(Rect2(90, 50, 780, 440), PAPER)
	var size: int = 26 if story.picture == "" else 21
	var lines: PackedStringArray = split_lines(story.text, 680.0, size)
	var at: Vector2 = Vector2(140, 270 - lines.size() * 17.0)
	if story.picture != "":
		_draw_picture(on, story, Rect2(120, 75, 720, 290))
		at.y = 402
	_draw_lines(on, at, lines, int(story.letters), size, size * 1.4, INK if story.speaker != "" else Color(0.5, 0.42, 0.4))


## The top of somebody's head on the screen, or INF if they can't be seen.
static func actor_head(story: Story, who: String) -> Vector2:
	var actor: Story.Actor = story.actor_named(who)
	if actor == null:
		return Vector2.INF
	return _on_screen(actor.position - Vector2(story.camera_x, Cast.zoomed(actor.size).y + actor.height))


## The same during a fight, where only the fighters, the boss and the cat are drawn.
static func fighter_head(story: Story, who: String) -> Vector2:
	var battle: Battle = story.battle
	if battle == null:
		return Vector2.INF
	if battle.intro:
		return actor_head(story, who)
	var boss: Battle.Enemy = battle.boss()
	if boss != null and who == story.enemy_name:
		return _on_screen(boss.position - Vector2(battle.camera_x, boss_size(boss).y + boss.height))
	if who == "CINNABAR" and is_cat_watching(battle):
		return CAT_HEAD
	for player: Battle.Player in battle.players:
		var id: String = battle.names[player.active] if player.active < battle.names.size() else ""
		if id == who or id == "SIR_ALDRIC" and who == "CINNABAR":
			return _on_screen(player.position - Vector2(battle.camera_x, Cast.zoomed(Cast.size(id)).y + 6.0 + player.height))
	return Vector2.INF


## A giant suit of armour, or whoever it pretends to be.
static func boss_size(boss: Battle.Enemy) -> Vector2:
	return Cast.size(boss.plan["looks"]) * float(boss.plan.get("zoom", 3.0)) if boss.plan.has("looks") else Vector2(157, 220)


## Unless it is fighting, or sitting inside the armour.
static func is_cat_watching(battle: Battle) -> bool:
	return not battle.names.has("CINNABAR") and not battle.names.has("SIR_ALDRIC")


static func _on_screen(head: Vector2) -> Vector2:
	return head if head.x > 0.0 and head.x < 960.0 else Vector2.INF


static func _draw_bark(on: Node2D, story: Story) -> void:
	var who: String = story.bark["who"]
	var how: String = story.fill_in(story.bark["how"])
	var text: String = story.fill_in(story.bark["text"])
	var head: Vector2 = fighter_head(story, who)
	if head == Vector2.INF:
		_draw_caption(on, who + (" (%s)" % how if how != "" else "") + ": " + text, 999)
	else:
		draw_speech(on, head, BARK_WIDTH, who, how, text, 999)


## A bubble over the head of whoever is talking, or along the bottom if that is INF.
static func draw_speech(on: Node2D, head: Vector2, width: float, who: String, how: String, text: String, letters: int) -> void:
	var lines: PackedStringArray = split_lines(text, width, SIZE)
	var wide: float = 120.0
	for line: String in lines:
		wide = maxf(wide, _width(line, SIZE))
	var title: String = who + ("  (%s)" % how if how != "" else "")
	wide = maxf(wide, _width(title, 15))
	var box: Vector2 = Vector2(wide + 32.0, lines.size() * LINE + 40.0)
	var at: Vector2 = Vector2(480 - box.x * 0.5, 520 - box.y)
	if head != Vector2.INF:
		at = Vector2(clampf(head.x - box.x * 0.5, 12, 948 - box.x), maxf(70.0, head.y - box.y - 24.0))
		var tip: PackedVector2Array = [head - Vector2(0, 8), Vector2(head.x - 9, at.y + box.y - 1), Vector2(head.x + 9, at.y + box.y - 1)]
		on.draw_colored_polygon(tip, PAPER)
	on.draw_rect(Rect2(at, box), PAPER)
	_say(on, at + Vector2(16, 22), title, 15, Color(0.55, 0.3, 0.25))
	_draw_lines(on, at + Vector2(16, 48), lines, letters, SIZE, LINE, INK)


static func _draw_caption(on: Node2D, text: String, letters: int) -> void:
	var lines: PackedStringArray = split_lines(text, 860.0, 18)
	var tall: float = lines.size() * 24.0 + 18.0
	on.draw_rect(Rect2(0, 540 - tall, 960, tall), Color(0, 0, 0, 0.72))
	_draw_lines(on, Vector2(50, 540 - tall + 25), lines, letters, 18, 24.0, Color(0.85, 0.87, 0.92))


## The first line is the title. With a selection, every line is an option instead.
static func _draw_card(on: Node2D, lines: PackedStringArray, selected: int) -> void:
	var rows: PackedStringArray = PackedStringArray()
	for i: int in lines.size():
		rows.append_array(split_lines(lines[i], 500.0, 30 if i == 0 and selected < 0 else 22))
	var tall: float = rows.size() * 42.0 + 44.0
	var top: float = 250.0 - tall * 0.5
	on.draw_rect(Rect2(0, 0, 960, 540), Color(0, 0, 0, 0.45))
	on.draw_rect(Rect2(200, top, 560, tall), PAPER)
	for i: int in rows.size():
		var y: float = top + 54.0 + i * 42.0
		if i == selected:
			on.draw_rect(Rect2(260, y - 30, 440, 40), Color(0.95, 0.7, 0.35))
		_centred(on, Vector2(480, y), rows[i], 30 if i == 0 and selected < 0 else 22, INK)


static func split_lines(text: String, width: float, size: int) -> PackedStringArray:
	var lines: PackedStringArray = PackedStringArray()
	var line: String = ""
	for word: String in text.split(" "):
		var longer: String = word if line == "" else line + " " + word
		if line != "" and _width(longer, size) > width:
			lines.append(line)
			line = word
		else:
			line = longer
	lines.append(line)
	return lines


static func _draw_lines(
	on: Node2D, at: Vector2, lines: PackedStringArray, letters: int, size: int, step: float, color: Color
) -> void:
	for i: int in lines.size():
		if letters <= 0:
			return
		_say(on, at + Vector2(0, i * step), lines[i].left(letters), size, color)
		letters -= lines[i].length() + 1


static func _width(text: String, size: int) -> float:
	return ThemeDB.fallback_font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x


static func _centred(on: Node2D, at: Vector2, text: String, size: int, color: Color) -> void:
	_say(on, at - Vector2(_width(text, size) * 0.5, 0), text, size, color)


static func _say(on: Node2D, at: Vector2, text: String, size: int, color: Color) -> void:
	on.draw_string(ThemeDB.fallback_font, at, text, HORIZONTAL_ALIGNMENT_LEFT, -1, size, color)
