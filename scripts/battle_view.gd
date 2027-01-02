extends RefCounted
## Drawing for a fight. Whoever has no picture yet is a coloured square.

const Art = preload("res://scripts/art.gd")
const Battle = preload("res://scripts/battle.gd")
const Cast = preload("res://scripts/cast.gd")
const Rules = preload("res://scripts/combat_rules.gd")
const Story = preload("res://scripts/story.gd")
const StoryView = preload("res://scripts/story_view.gd")

const ENEMY_COLOR: Color = Color(0.55, 0.25, 0.35)
const WARNING_COLOR: Color = Color(1.0, 0.8, 0.2)
const DANGER_COLOR: Color = Color(1.0, 0.35, 0.2)
const SKY: Color = Color(0.13, 0.15, 0.24)
const GROUND: Color = Color(0.25, 0.26, 0.28)
const PAPER: Color = Color(0.95, 0.91, 0.82)
const INK: Color = Color(0.15, 0.13, 0.16)
## Small, big, boss, thrower and shield.
const SIZES: Array[Vector2] = [Vector2(64, 90), Vector2(103, 145), Vector2(157, 220), Vector2(64, 90), Vector2(64, 90)]
const CAT_HEIGHT: float = 84.0
## On a fight night.
const CORNERS: Array[Color] = [Color(1.0, 0.45, 0.4), Color(0.45, 0.7, 1.0)]
## The same armour, but easy to tell apart.
const TINTS: Array[Color] = [Color.WHITE, Color(0.85, 0.85, 1.0), Color.WHITE, Color(1.0, 0.82, 0.62), Color(0.75, 0.9, 1.1)]


static func draw(on: Node2D, battle: Battle, story: Story) -> void:
	var shake: Vector2 = Vector2.ZERO
	if battle.freeze_time > Battle.HIT_FREEZE:
		shake = Vector2(randf_range(-4, 4), randf_range(-4, 4))
	on.draw_set_transform(shake)
	if story != null and battle.intro:
		StoryView.draw_world(on, story)
	else:
		_draw_street(on, battle)
		if story != null and StoryView.is_cat_watching(battle):
			_draw_cat(on)
		if not battle.form.is_empty():
			_draw_audience(on, battle)
			_draw_cat(on)
	on.draw_set_transform(shake - Vector2(battle.camera_x, 0))
	for thing: Battle.Thing in battle.things:
		_draw_thing(on, thing)
	if battle.puddle_time > 0.0:
		var wet: Color = Color(0.6, 0.38, 0.16, minf(0.7, battle.puddle_time))
		on.draw_rect(Rect2(battle.puddle - Battle.PUDDLE_REACH * 0.7, Battle.PUDDLE_REACH * 1.4), wet)
	for danger: Battle.Danger in battle.dangers:
		_draw_danger(on, danger)
	for pickup: Battle.Pickup in battle.pickups:
		_draw_pickup(on, pickup)
	if battle.coin != Vector2.INF:
		on.draw_rect(Rect2(battle.coin - Vector2(10, 22), Vector2(20, 20)), Color(1.0, 0.85, 0.25))
	# Whoever is further down the screen is nearer, so they go on top.
	var standing: Array = battle.enemies + battle.players
	standing.sort_custom(func(a: RefCounted, b: RefCounted) -> bool: return a.position.y < b.position.y)
	for who: RefCounted in standing:
		if who is Battle.Player:
			_draw_player(on, battle, who)
		else:
			_draw_enemy(on, battle, who)
	if battle.rope_time > 0.0:
		on.draw_line(battle.rope[0] - Vector2(0, 20), battle.rope[1] - Vector2(0, 20), Color(0.8, 0.65, 0.4), 5.0)
	if battle.susan != Vector2.INF:
		_draw_shadow(on, battle.susan, 50.0, 0.0)
		on.draw_circle(battle.susan - Vector2(0, 28), 28.0, Color(1.0, 0.85, 0.25))
		on.draw_line(battle.susan - Vector2(0, 28), battle.susan - Vector2(0, 28) + Vector2.from_angle(battle.susan.x / 28.0) * 24.0, INK, 4.0)
	_draw_popups(on, battle)
	_draw_shout(on, battle)
	on.draw_set_transform(Vector2.ZERO)
	_draw_hud(on, battle, story)


## Three flat layers that move at different speeds, so that walking feels like walking.
static func _draw_street(on: Node2D, battle: Battle) -> void:
	var sky: Color = Color.from_string(str(battle.fight.get("sky", "")), SKY)
	var ground: Color = Color.from_string(str(battle.fight.get("ground", "")), GROUND)
	on.draw_rect(Rect2(-10, -10, 980, 560), sky)
	for layer: Array in [[0.2, 260.0, 150.0, 0.25], [0.5, 170.0, 90.0, 0.55]]:
		var spacing: float = layer[1]
		var tall: float = layer[2]
		var offset: float = fmod(battle.camera_x * float(layer[0]), spacing)
		for i: int in range(-1, 8):
			var number: int = i + int(battle.camera_x * float(layer[0]) / spacing)
			var top: float = tall + 24.0 * (posmod(number, 3) - 1)
			var color: Color = sky.lerp(ground, float(layer[3])).darkened(0.08)
			on.draw_rect(Rect2(i * spacing - offset, 270.0 - top, spacing * 0.72, top), color)
	on.draw_rect(Rect2(-10, 262, 980, 290), ground)
	on.draw_rect(Rect2(-10, 262, 980, 8), ground.lightened(0.12))
	var shift: float = fmod(battle.camera_x, 120.0)
	for i: int in range(-1, 10):
		var x: float = i * 120.0 - shift
		on.draw_line(Vector2(x + 50, 270), Vector2(x - 20, 540), ground.darkened(0.14), 3.0)


## The cat watches every fight from a chair, and never helps.
static func _draw_cat(on: Node2D) -> void:
	on.draw_rect(Rect2(874, 222, 64, 62), Color(0.4, 0.27, 0.2))
	on.draw_rect(Rect2(868, 258, 76, 12), Color(0.48, 0.33, 0.24))
	Art.draw(on, "CINNABAR", Vector2(906, 262), CAT_HEIGHT, -1.0)


## Everybody from the bakery who isn't fighting. They jump whenever somebody gets hit.
static func _draw_audience(on: Node2D, battle: Battle) -> void:
	var gap: float = minf(110.0, 800.0 / maxi(1, battle.audience.size()))
	for i: int in battle.audience.size():
		var id: String = battle.audience[i]
		var size: Vector2 = Cast.zoomed(Cast.size(id)) * 0.75
		var jump: float = absf(sin(Time.get_ticks_msec() / 110.0 + i)) * 10.0 if battle.hits_landed % 3 == i % 3 and battle.freeze_time > 0.0 else 0.0
		var feet: Vector2 = Vector2(40.0 + gap * (i + 0.5) - 20.0, 276.0 - jump)
		if picture_of(id) != "":
			Art.draw(on, picture_of(id), feet, size.y, 1.0 if i * 2 < battle.audience.size() else -1.0)
		else:
			on.draw_rect(Rect2(feet - Vector2(size.x * 0.5, size.y), size), Cast.color(id).darkened(0.1))


static func _draw_shadow(on: Node2D, at: Vector2, width: float, height: float) -> void:
	var size: float = width * (1.0 - minf(height, 200.0) / 400.0)
	Art.draw_oval(on, at, Vector2(size, maxf(8.0, size * 0.2)), Color(0, 0, 0, 0.35))


static func _draw_thing(on: Node2D, thing: Battle.Thing) -> void:
	var color: Color = Color(0.5, 0.36, 0.24) if thing.wait <= 0.0 else Color(0.5, 0.36, 0.24, 0.35)
	_draw_shadow(on, thing.position, 64.0, 0.0)
	on.draw_rect(Rect2(thing.position - Vector2(30, 52), Vector2(60, 52)), color)
	_centred(on, thing.position - Vector2(0, 60), thing.name, 14, Color(1, 1, 1, 0.8))


## The marked spot fills up until something lands on it.
static func _draw_danger(on: Node2D, danger: Battle.Danger) -> void:
	var ready: float = 1.0 - danger.time / Battle.DANGER_TIME
	on.draw_rect(Rect2(danger.position - danger.reach * ready, danger.reach * 2.0 * ready), Color(DANGER_COLOR, 0.4))
	on.draw_rect(Rect2(danger.position - danger.reach, danger.reach * 2.0), DANGER_COLOR, false, 3.0)
	var falling: Vector2 = danger.position - Vector2(0, 420.0 * (1.0 - ready))
	on.draw_rect(Rect2(falling - Vector2(14, 28), Vector2(28, 28)), Color(0.75, 0.6, 0.4))


static func _draw_pickup(on: Node2D, pickup: Battle.Pickup) -> void:
	_draw_shadow(on, pickup.position, 14.0, 0.0)
	if pickup.loot == Battle.Loot.COIN:
		on.draw_rect(Rect2(pickup.position - Vector2(6, 14), Vector2(12, 12)), Color(1.0, 0.85, 0.25))
	else:
		on.draw_rect(Rect2(pickup.position - Vector2(11, 20), Vector2(22, 18)), Color(0.95, 0.55, 0.6))


static func _draw_player(on: Node2D, battle: Battle, player: Battle.Player) -> void:
	var color: Color = Rules.COLORS[battle.team[player.active]]
	var size: Vector2 = Cast.zoomed(Vector2(36, 44))
	var picture: String = ""
	if player.active < battle.names.size():
		var id: String = battle.names[player.active]
		size = Cast.zoomed(Cast.size(id).max(Vector2(26, 26)))
		color = Cast.color(id)
		picture = picture_of(id, battle.fight.has("team"))
	var ring: Color = Rules.COLORS[battle.team[player.active]]
	if not battle.form.is_empty():
		ring = CORNERS[battle.players.find(player)]
	var feet: Vector2 = player.position - Vector2(0, player.height)
	_draw_shadow(on, player.position, size.x + 4.0, player.height)
	if picture != "":
		# The colour of the affinity, and whose turn it is.
		Art.draw_oval(on, player.position, Vector2(size.x + 16.0, 20), ring, 3.0)
	if player.down:
		var flat: float = 18.0
		if picture != "":
			flat = size.x
			Art.draw(on, picture, feet, size.y, player.face, Color(0.55, 0.55, 0.6), PI * 0.5)
		else:
			on.draw_rect(Rect2(feet - Vector2(22, 18), Vector2(44, 18)), color.darkened(0.5))
		_centred(on, feet - Vector2(0, flat + 12.0), "Help!", 18, Color.WHITE)
		on.draw_rect(Rect2(feet - Vector2(22, flat + 8.0), Vector2(44.0 * player.revive_time / Battle.REVIVE_TIME, 5)), Color.WHITE)
		return
	if battle.lantern_time > 0.0:
		# Whoever holds the lantern shines.
		on.draw_circle(feet - Vector2(0, size.y * 0.5), 62.0, Color(1.0, 0.85, 0.4, 0.3))
	if player.dodge_time > 0.0:
		for i: int in range(1, 4):
			var behind: Vector2 = feet - player.facing * 22.0 * i
			if picture != "":
				Art.draw(on, picture, behind, size.y, player.face, Color(1, 1, 1, 0.4 / i), 0.2)
			else:
				_draw_body(on, behind, size, player.face, Color(color, 0.4 / i), Color(ring, 0.4 / i))
	if player.swing_time > 0.0:
		var middle: Vector2 = feet - Vector2(0, size.y * 0.45)
		var turn: float = 0.0 if player.face > 0.0 else PI
		var wide: float = PI if player.swing.x > Battle.ATTACK_BEHIND else 0.8
		on.draw_arc(middle, player.swing.y - 14.0, turn - wide, turn + wide, 32, Color(ring.lightened(0.5), 0.9), 14.0)
	var body: Color = Color.RED if player.hurt_time > 0.0 else color
	if player.heavy_time > 0.0:
		body = body.lerp(Color.WHITE, 0.6)
		feet.x -= player.face * 8.0
	var alpha: float = 0.5 if player.invulnerable_time > 0.0 else 1.0
	if picture != "":
		_draw_fighter_art(on, player, picture, feet, size.y, alpha)
	else:
		_draw_body(on, feet, size, player.face, Color(body, alpha), ring)
	if player.tied_time > 0.0:
		for i: int in 3:
			on.draw_rect(Rect2(feet - Vector2(size.x * 0.5 + 4.0, 10.0 + i * 10.0), Vector2(size.x + 8.0, 4)), Color(0.8, 0.65, 0.4))
		_centred(on, feet - Vector2(0, size.y + 24.0), "Hit J!", 18, Color.WHITE)
	elif battle.players.size() > 1:
		if battle.form.is_empty():
			_centred(on, feet - Vector2(0, size.y + 8.0), "P%d" % (battle.players.find(player) + 1), 16, Color.WHITE)
		else:
			_centred(on, feet - Vector2(0, size.y + 8.0), ["Red", "Blue"][battle.players.find(player)], 16, ring)


## Everybody fights in a cheap moustache, except in the story.
static func picture_of(id: String, is_story_team: bool = false) -> String:
	return "CINNABAR_DISGUISE" if id == "CINNABAR" and not is_story_team else Cast.picture(id)


## With one picture for everything, leaning has to say what is going on.
static func _draw_fighter_art(on: Node2D, player: Battle.Player, picture: String, feet: Vector2, tall: float, alpha: float) -> void:
	var color: Color = Color.WHITE
	var lean: float = 0.0
	var walked: float = Art.walked(player, player.position)
	if player.hurt_time > 0.0:
		color = Color(2.0, 0.5, 0.5)
		lean = -0.25
	elif player.heavy_time > 0.0:
		color = Color(1.5, 1.5, 1.5)
		lean = -0.35
	elif player.swing_time > 0.0:
		lean = 0.45
		feet.x += player.face * 10.0
	elif player.chilli_time > 0.0:
		color = Color(1.6, 1.0, 0.7)
	if player.is_airborne() and lean == 0.0:
		lean = clampf(-player.rise / Battle.JUMP_SPEED, -1.0, 1.0) * 0.25
		walked = 0.0
	Art.draw(on, picture, feet, tall, player.face, Color(color, alpha), lean, walked)


static func _draw_body(on: Node2D, feet: Vector2, size: Vector2, face: float, color: Color, ring: Color) -> void:
	var body: Rect2 = Rect2(feet - Vector2(size.x * 0.5, size.y), size)
	on.draw_rect(body, color)
	on.draw_rect(body.grow(2), Color(ring, color.a), false, 3.0)
	var eye: Vector2 = feet + Vector2(face * size.x * 0.25 - 4.0, -size.y * 0.8)
	on.draw_rect(Rect2(eye, Vector2(7, 7)), Color(0.1, 0.1, 0.12, color.a))


static func _draw_popups(on: Node2D, battle: Battle) -> void:
	for popup: Battle.FloatingText in battle.popups:
		var age: float = 1.0 - popup.time / popup.total
		var color: Color = Color.WHITE if popup.affinity < 0 else Rules.COLORS[popup.affinity].lightened(0.3)
		var at: Vector2 = popup.position + Vector2(-10, -82 - 30.0 * age)
		var size: int = 20 if popup.affinity >= 0 else 26
		at.x = clampf(at.x, battle.camera_x + 10.0, battle.camera_x + 950.0 - _width(popup.text, size))
		_say(on, at, popup.text, size, Color(color, 1.0 - age * age))


static func _draw_enemy(on: Node2D, battle: Battle, enemy: Battle.Enemy) -> void:
	var size: Vector2 = SIZES[enemy.kind]
	var fill: Color = TINTS[enemy.kind]
	var is_boss: bool = enemy.kind == Battle.Kind.BOSS
	if is_boss:
		_draw_slam(on, enemy)
		size = StoryView.boss_size(enemy)
	_draw_shadow(on, enemy.position, size.x, enemy.height)
	if enemy.waiting:
		Art.draw_oval(on, enemy.position, Vector2(44, 14), Color(ENEMY_COLOR, 0.6))
		return
	var tall: float = size.y
	var lean: float = 0.0
	if enemy.down_time > 0.0 or enemy.is_airborne():
		size = Vector2(size.y, size.x)
		# Flat on its back, or on the way there.
		lean = -PI * 0.5 if enemy.down_time > 0.0 else -PI * 0.5 * minf(1.0, enemy.height / 40.0 + 0.3)
	elif enemy.is_planted:
		size.y *= 0.5
	var feet: Vector2 = enemy.position - Vector2(0, enemy.height)
	var body: Rect2 = Rect2(feet - Vector2(size.x * 0.5, size.y), size)
	if enemy.frozen_time > 0.0 and not enemy.is_planted:
		fill = Color(0.55, 0.85, 1.5)
	elif enemy.open_time > 0.0:
		fill = Color(0.55, 0.55, 0.6)
	if enemy.windup_time > 0.0:
		# The warning circle closes in and the body heats up until the enemy attacks.
		var left: float = enemy.windup_time / battle.windup_of(enemy)
		fill = fill.lerp(Color(1.8, 1.3, 0.3), 1.0 - left)
		lean = -0.25 * (1.0 - left)
		on.draw_arc(body.get_center(), size.y * 0.6 + 30.0 * left, 0.0, TAU, 32, WARNING_COLOR, 3.0)
	elif enemy.lunge_time > 0.0:
		fill = Color(2.0, 0.6, 0.4)
		lean = 0.45
	if enemy.flash_time > 0.0:
		fill = Color(4, 4, 4)
	if enemy.mark_time > 0.0 and enemy.mark >= 0:
		# The affinity that the next combo starts with.
		Art.draw_oval(on, enemy.position, Vector2(size.x + 18.0, 22), Rules.COLORS[enemy.mark], 4.0)
	var walked: float = Art.walked(enemy, enemy.position) if lean == 0.0 else -1.0
	var id: String = enemy.plan.get("looks", "KNIGHT")
	if Cast.picture(id) == "":
		_draw_body(on, feet, size, enemy.face, Cast.color(id) * fill, Color(1, 1, 1, 0.6))
	else:
		Art.draw(on, Cast.picture(id), feet, tall, enemy.face, fill, lean, walked, enemy.is_planted and not enemy.is_airborne())
	if enemy.kind == Battle.Kind.SHIELD and not enemy.is_airborne() and enemy.down_time <= 0.0:
		var side: float = feet.x + enemy.face * (size.x * 0.5 + 4.0)
		on.draw_rect(Rect2(side - 5.0, feet.y - size.y, 10, size.y), Color(0.75, 0.78, 0.85))
	elif enemy.kind == Battle.Kind.THROWER:
		on.draw_rect(Rect2(feet - Vector2(8, size.y + 14.0), Vector2(16, 14)), Color(0.75, 0.6, 0.4))
	if enemy.open_time > 0.0:
		_centred(on, body.position + Vector2(size.x * 0.5, -22), "* * *", 24, WARNING_COLOR)
	if enemy.mark_time > 0.0 and enemy.mark >= 0:
		on.draw_rect(Rect2(body.position + Vector2(size.x * 0.5 - 6.0, -28), Vector2(12, 12)), Rules.COLORS[enemy.mark])
	if not is_boss:
		var width: float = body.size.x * clampf(enemy.health / enemy.max_health, 0.0, 1.0)
		on.draw_rect(Rect2(body.position - Vector2(0, 12), Vector2(width, 4)), Color(0.9, 0.3, 0.3))


## The ground heats up before a slam, and flashes when it lands.
static func _draw_slam(on: Node2D, enemy: Battle.Enemy) -> void:
	var area: Rect2 = Rect2(enemy.position - Battle.SLAM_RANGE, Battle.SLAM_RANGE * 2.0)
	if enemy.slam_time > 0.0:
		on.draw_rect(area, Color(1, 1, 1, 0.7 * enemy.slam_time / Battle.SLAM_TIME))
	elif enemy.slams and enemy.windup_time > 0.0:
		var ready: float = 1.0 - enemy.windup_time / Battle.SLAM_WINDUP
		on.draw_rect(Rect2(enemy.position - Battle.SLAM_RANGE * ready, area.size * ready), Color(DANGER_COLOR, 0.35))
		on.draw_rect(area, DANGER_COLOR, false, 3.0)


static func _draw_shout(on: Node2D, battle: Battle) -> void:
	var boss: Battle.Enemy = battle.boss()
	if boss == null:
		return
	if boss.slams and boss.windup_time > 0.0:
		# On top of everything, and below what it shouts.
		var middle: float = clampf(boss.position.x, battle.camera_x + 72.0, battle.camera_x + 888.0)
		on.draw_rect(Rect2(middle - 60.0, 164, 120, 38), DANGER_COLOR)
		_centred(on, Vector2(middle, 193), "JUMP!", 28, Color.WHITE)
	if battle.shout_time <= 0.0:
		return
	var wide: float = _width(battle.shout, 20) + 28.0
	var left: float = clampf(boss.position.x - wide * 0.5, battle.camera_x + 12.0, battle.camera_x + 948.0 - wide)
	var box: Rect2 = Rect2(left, 124, wide, 36)
	on.draw_rect(box, PAPER)
	_say(on, box.position + Vector2(14, 25), battle.shout, 20, INK)


static func _draw_hud(on: Node2D, battle: Battle, story: Story) -> void:
	for i: int in battle.team.size():
		_draw_fighter(on, battle, i)
	if battle.mode == Battle.Mode.ARENA:
		var wins: PackedStringArray = PackedStringArray()
		for who: int in battle.players.size():
			var name: String = "P%d" % (who + 1) if battle.form.is_empty() else battle.names[who].capitalize()
			wins.append("%s: %d" % [name, battle.players[who].wins])
		_say(on, Vector2(690, 32), "Wins   " + "   ".join(wins), 16, Color.WHITE)
	else:
		_say(on, Vector2(780, 56), "Crowns: %d" % battle.coins, 18, Color.WHITE)
		if battle.growth > 0:
			_say(on, Vector2(400, 48), "LEVEL %d" % battle.growth, 34, WARNING_COLOR)
		elif not battle.intro and not battle.fight.has("boss"):
			_say(on, Vector2(780, 32), "Gang %d of %d" % [battle.gang, battle.gangs().size()], 18, Color.WHITE)
	_say(on, Vector2(700, 82), story.enemy_name if story != null else str(battle.fight.get("name", "")), 20, Color.WHITE)
	_draw_snacks(on, battle)
	var boss: Battle.Enemy = battle.boss()
	if boss != null:
		on.draw_rect(Rect2(230, 96, 500, 16), Color(0, 0, 0, 0.5))
		on.draw_rect(Rect2(230, 96, 500.0 * clampf(boss.health / boss.max_health, 0.0, 1.0), 16), Color(0.9, 0.3, 0.3))
	if battle.can_go_on() and not battle.intro and Time.get_ticks_msec() % 800 < 500:
		_say(on, Vector2(850, 150), "GO >", 36, Color.WHITE)
	if battle.combo_message_time > 0.0:
		_centred(on, Vector2(480, 190), battle.last_combo + "!", 28, Color.WHITE)
	if battle.lesson == Battle.Lesson.ATTACK:
		_centred(on, Vector2(480, 130), "Get close and hold J to attack", 22, Color.WHITE)
	elif battle.lesson == Battle.Lesson.DODGE:
		_centred(on, Vector2(480, 130), "When the yellow circle closes, press L or Shift to dodge", 22, Color.WHITE)
	if battle.arena_wait > 0.0 and battle.champion < 0:
		_centred(on, Vector2(480, 200), "Next round...", 28, Color.WHITE)
	_draw_prompt(on, battle)


## What each player would eat next, and how many are left.
static func _draw_snacks(on: Node2D, battle: Battle) -> void:
	for who: int in battle.players.size():
		var id: String = battle.chosen_snack(who)
		if id == "":
			return
		var text: String = "%s × %d" % [Battle.Goods.SNACKS[id]["name"], int(battle.pack[id])]
		if battle.players.size() > 1:
			text = "P%d: %s" % [who + 1, text]
		_say(on, Vector2(20, 104 + who * 20), text, 16, Color(1, 1, 1, 0.5) if battle.snack_wait > 0.0 else Color(1.0, 0.85, 0.5))


static func _draw_fighter(on: Node2D, battle: Battle, i: int) -> void:
	var box: Rect2 = Rect2(20 + i * 160, 14, 150, 46)
	var color: Color = Rules.COLORS[battle.team[i]] if battle.form.is_empty() else CORNERS[i]
	var who: int = _player_using(battle, i)
	on.draw_rect(box, Color(color.darkened(0.3 if who >= 0 else 0.7), 0.85))
	if who < 0 and battle.players.size() == 1 and battle.health[i] > 0.0:
		# This bar fills up until you can swap again.
		var ready: float = 1.0 - battle.players[0].swap_wait / Battle.SWAP_COOLDOWN
		on.draw_rect(Rect2(box.position + Vector2(0, 43), Vector2(150.0 * ready, 3)), Color(1, 1, 1, 0.5))
	if who >= 0:
		on.draw_rect(box, color, false, 2.0)
		if battle.players.size() > 1:
			_say(on, box.position + Vector2(120, 20), "P%d" % (who + 1) if battle.form.is_empty() else "", 16, Color.WHITE)
	var name: String = battle.names[i].capitalize() if i < battle.names.size() else Rules.NAMES[battle.team[i]]
	_say(on, box.position + Vector2(8, 20), "%d  %s" % [i + 1, name], 17, Color.WHITE)
	var width: float = 134.0 * battle.health[i] / battle.health_of(i)
	on.draw_rect(Rect2(box.position + Vector2(8, 30), Vector2(width, 8)), color.lightened(0.2))


static func _draw_prompt(on: Node2D, battle: Battle) -> void:
	var prompt: String = battle.prompt()
	if prompt == "":
		return
	on.draw_rect(Rect2(300, 196, 360, 62), PAPER)
	_centred(on, Vector2(480, 226), prompt, 26, INK)
	var boss: Battle.Enemy = battle.boss()
	var is_button: bool = not boss.plan["trick"] in ["still", "interrupt"]
	var help: String = "K or Y" if is_button else ("Hit it!" if boss.plan["trick"] == "interrupt" else "Let go of everything")
	_centred(on, Vector2(480, 248), help, 14, Color(INK, 0.7))


static func _player_using(battle: Battle, fighter: int) -> int:
	for who: int in battle.players.size():
		if battle.players[who].active == fighter:
			return who
	return -1


static func _width(text: String, size: int) -> float:
	return ThemeDB.fallback_font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x


static func _centred(on: Node2D, at: Vector2, text: String, size: int, color: Color) -> void:
	_say(on, at - Vector2(_width(text, size) * 0.5, 0), text, size, color)


static func _say(on: Node2D, at: Vector2, text: String, size: int, color: Color) -> void:
	on.draw_string(ThemeDB.fallback_font, at, text, HORIZONTAL_ALIGNMENT_LEFT, -1, size, color)
