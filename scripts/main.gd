extends Node2D
## Input and placeholder drawing: every character is a coloured square for now.

const Battle = preload("res://scripts/battle.gd")
const Rules = preload("res://scripts/combat_rules.gd")
const Menu = preload("res://scripts/menu.gd")
const MenuView = preload("res://scripts/menu_view.gd")
const Progress = preload("res://scripts/progress.gd")
const Story = preload("res://scripts/story.gd")
const StoryScript = preload("res://scripts/story_script.gd")
const StoryView = preload("res://scripts/story_view.gd")

const FIRST_SCENE: String = "res://story/scene1.txt"
const SAVE_FILE: String = "user://save.json"
## So that nobody skips the result by still hitting the attack button.
const RESULT_WAIT: float = 1.2

## Whose hands: the two halves of the keyboard, or a controller number from 0 up.
const KEYS_LEFT: int = -1
const KEYS_RIGHT: int = -2
const STICK_DEADZONE: float = 0.25
const ENEMY_COLOR: Color = Color(0.55, 0.25, 0.35)
const WARNING_COLOR: Color = Color(1.0, 0.8, 0.2)

var battle: Battle = _new_battle(true)
## The scene being played, or null.
var story: Story = null
var progress: Progress = Progress.new()
var menu: Menu = Menu.new(progress)
var in_menu: bool = false
var level: String = "intro"
var tier: int = 0
## Set once the crowns and prizes of this fight have been handed out.
var is_settled: bool = false
var result_time: float = 0.0
var result: String = ""
## Empty means nothing is saved, which is what the tests want.
var save_path: String = ""
## The device of each player, in order.
var devices: Array[int] = [KEYS_LEFT]
## The first player is whoever presses something first.
var first_player_known: bool = false
var warning: AudioStreamPlayer = AudioStreamPlayer.new()
var warnings_played: int = 0


func _ready() -> void:
	warning.stream = _warning_sound()
	warning.max_polyphony = 4
	warning.volume_db = -14.0
	add_child(warning)
	save_path = SAVE_FILE
	if FileAccess.file_exists(save_path):
		progress.read_text(FileAccess.get_file_as_string(save_path))
	if progress.beaten.has("scene1"):
		open_map()
	else:
		start_level("scene1")


func _save() -> void:
	if save_path == "":
		return
	var file: FileAccess = FileAccess.open(save_path, FileAccess.WRITE)
	if file != null:
		file.store_string(progress.to_text())


func open_map() -> void:
	if not in_menu:
		_settle()
	story = null
	in_menu = true
	menu.message = result
	result = ""


func start_level(id: String, new_tier: int = 0) -> void:
	in_menu = false
	level = id
	tier = new_tier
	if id == "scene1":
		start_story(FileAccess.get_file_as_string(FIRST_SCENE))
	else:
		battle = _new_battle(false)


## Hands out crowns, and prizes for winning. Safe to call more than once.
func _settle() -> void:
	if is_settled:
		return
	is_settled = true
	var earned: int = progress.bank(battle.coins, tier)
	battle.coins = 0
	result = "You got %d crowns." % earned if earned > 0 else ""
	if battle.cleared and story == null and level != "intro" and level != "arena":
		progress.finish(level, tier)
		if level == "boss":
			result += "  " + progress.gain(progress.roll(battle.rng, tier))
	_save()


func start_story(text: String) -> void:
	var scene: StoryScript = StoryScript.new(text)
	for problem: String in scene.problems:
		push_error("Scene: " + problem)
	if scene.problems.is_empty():
		story = Story.new(scene.steps)


func _end_story() -> void:
	progress.finish("scene1")
	open_map()


## A scene is on, and it isn't in the middle of a fight.
func _is_watching() -> bool:
	return story != null and story.mode != Story.Mode.FIGHT


func _update_story(delta: float) -> void:
	var move: Vector2 = Vector2.ZERO
	var run: bool = false
	for device: int in devices:
		move += _move_input(device)
		run = run or _run_held(device)
	story.update(delta, move.limit_length(1.0), run)
	if story.mode == Story.Mode.DONE:
		_end_story()
	elif story.mode == Story.Mode.FIGHT and story.battle == null:
		battle = _new_battle(true)
		story.battle = battle


func _new_battle(is_intro: bool) -> Battle:
	warnings_played = 0
	is_settled = false
	result_time = 0.0
	var fresh: Battle = Battle.new([Rules.Affinity.EMBER], true) if is_intro else Battle.new()
	if not is_intro:
		var modes: Dictionary = {"boss": Battle.Mode.BOSS, "arena": Battle.Mode.ARENA}
		# Charms stay out of the arena, so that it's fair.
		fresh.prepare(modes.get(level, Battle.Mode.STREET), tier, {} if level == "arena" else progress.perks())
	# Everybody who was playing stays in.
	for i: int in devices.size() - 1:
		fresh.join()
	return fresh


func _process(delta: float) -> void:
	if in_menu:
		var push: Vector2 = Vector2.ZERO
		for device: int in devices:
			push += _move_input(device)
		menu.steer(push)
		queue_redraw()
		return
	if story != null:
		_update_story(delta)
	queue_redraw()
	if _is_watching():
		return
	for who: int in devices.size():
		battle.players[who].move = _move_input(devices[who])
	battle.update(delta)
	for who: int in devices.size():
		if _attack_held(devices[who]):
			battle.attack(who)
	if battle.windups_started > warnings_played:
		warnings_played = battle.windups_started
		warning.play()
	if story == null and (battle.cleared or battle.is_over()):
		_settle()
		result_time += delta


func _unhandled_input(event: InputEvent) -> void:
	var button: InputEventJoypadButton = event as InputEventJoypadButton
	if button != null and button.pressed:
		_press_button(button.button_index, button.device)
	var key: InputEventKey = event as InputEventKey
	if key != null and key.pressed and not key.echo:
		_press_key(key.physical_keycode)


func _press_key(code: Key) -> void:
	match code:
		KEY_R when not _is_watching():
			_restart()
			return
		KEY_TAB:
			_leave()
			return
		KEY_ENTER, KEY_KP_ENTER:
			_join(KEYS_RIGHT if devices.has(KEYS_LEFT) else KEYS_LEFT)
			return
	if in_menu:
		first_player_known = true
		if code in [KEY_J, KEY_SPACE, KEY_COMMA, KEY_KP_1]:
			_choose()
		elif code in [KEY_K, KEY_PERIOD, KEY_KP_2]:
			menu.wear()
			_save()
		elif code in [KEY_L, KEY_M, KEY_KP_3, KEY_BACKSPACE]:
			menu.back()
		return
	if _is_watching():
		first_player_known = true
		if code in [KEY_J, KEY_K, KEY_SPACE, KEY_COMMA, KEY_KP_1]:
			story.press()
		return
	if _is_result_read() and code in [KEY_J, KEY_SPACE, KEY_COMMA, KEY_KP_1]:
		open_map()
		return
	var left: int = devices.find(KEYS_LEFT)
	if left >= 0:
		first_player_known = true
		_press_left_key(code, left)
	var right: int = devices.find(KEYS_RIGHT)
	if right >= 0:
		_press_right_key(code, right)


func _press_left_key(code: Key, who: int) -> void:
	if code >= KEY_1 and code <= KEY_4:
		battle.swap(code - KEY_1, who)
		return
	match code:
		KEY_SPACE:
			battle.jump(who)
		KEY_K:
			battle.heavy(who)
		KEY_L, KEY_SHIFT:
			battle.dodge(who)


func _press_right_key(code: Key, who: int) -> void:
	match code:
		KEY_KP_0, KEY_SLASH:
			battle.jump(who)
		KEY_KP_2, KEY_PERIOD:
			battle.heavy(who)
		KEY_KP_3, KEY_M:
			battle.dodge(who)
		KEY_KP_ADD, KEY_N:
			battle.swap_next(1, who)


func _press_button(button: JoyButton, pad: int) -> void:
	if not first_player_known:
		first_player_known = true
		devices[0] = pad
	var who: int = devices.find(pad)
	if who < 0:
		if button == JOY_BUTTON_START:
			_join(pad)
		return
	if in_menu:
		match button:
			JOY_BUTTON_A, JOY_BUTTON_X:
				_choose()
			JOY_BUTTON_Y:
				menu.wear()
				_save()
			JOY_BUTTON_B:
				menu.back()
			JOY_BUTTON_DPAD_UP:
				_nudge_menu(Vector2.UP)
			JOY_BUTTON_DPAD_DOWN:
				_nudge_menu(Vector2.DOWN)
			JOY_BUTTON_DPAD_LEFT:
				_nudge_menu(Vector2.LEFT)
			JOY_BUTTON_DPAD_RIGHT:
				_nudge_menu(Vector2.RIGHT)
		return
	if _is_watching():
		if button == JOY_BUTTON_A or button == JOY_BUTTON_X:
			story.press()
		elif button == JOY_BUTTON_START:
			_leave()
		return
	if _is_result_read() and (button == JOY_BUTTON_A or button == JOY_BUTTON_X):
		open_map()
		return
	match button:
		JOY_BUTTON_A:
			battle.jump(who)
		JOY_BUTTON_Y:
			battle.heavy(who)
		JOY_BUTTON_B:
			battle.dodge(who)
		JOY_BUTTON_LEFT_SHOULDER:
			battle.swap_next(-1, who)
		JOY_BUTTON_RIGHT_SHOULDER:
			battle.swap_next(1, who)
		JOY_BUTTON_BACK:
			_restart()
		JOY_BUTTON_START:
			_leave()


func _nudge_menu(move: Vector2) -> void:
	menu.steer(Vector2.ZERO)
	menu.steer(move)
	menu.steer(Vector2.ZERO)


func _choose() -> void:
	var id: String = menu.press()
	if id == "arena" and devices.size() < 2:
		menu.message = "You need a friend for this. Press Enter, or Start on a controller, to join."
	elif id != "":
		start_level(id, menu.tier)
	else:
		_save()


func _is_result_read() -> bool:
	return story == null and result_time >= RESULT_WAIT


func _restart() -> void:
	_settle()
	battle = _new_battle(battle.intro)
	if story != null:
		story.battle = battle


## Back to the map. Also skips a scene, and keeps any crowns picked up so far.
func _leave() -> void:
	if in_menu:
		menu.back()
	elif story != null:
		_end_story()
	else:
		open_map()


func _join(device: int) -> void:
	first_player_known = true
	if devices.has(device) or devices.size() >= Battle.MAX_PLAYERS:
		return
	# Outside a fight there is nobody to take over yet.
	if in_menu or _is_watching() or battle.join():
		devices.append(device)


## Placeholder: a tone that rises for as long as the wind-up lasts, so you can dodge by ear.
func _warning_sound() -> AudioStreamWAV:
	var rate: int = 22050
	var count: int = int(rate * Battle.ENEMY_WINDUP)
	var data: PackedByteArray = PackedByteArray()
	data.resize(count * 2)
	var phase: float = 0.0
	for i: int in count:
		var progress: float = float(i) / count
		phase += TAU * lerpf(220.0, 660.0, progress) / rate
		var fade: float = minf(1.0, minf(progress, 1.0 - progress) * 20.0)
		data.encode_s16(i * 2, int(sin(phase) * fade * 20000.0))
	var sound: AudioStreamWAV = AudioStreamWAV.new()
	sound.format = AudioStreamWAV.FORMAT_16_BITS
	sound.mix_rate = rate
	sound.data = data
	return sound


func _move_input(device: int) -> Vector2:
	if device >= 0:
		var stick: Vector2 = Vector2(Input.get_joy_axis(device, JOY_AXIS_LEFT_X), Input.get_joy_axis(device, JOY_AXIS_LEFT_Y))
		return stick.limit_length(1.0) if stick.length() > STICK_DEADZONE else Vector2.ZERO
	var arrows: Vector2 = _keys(KEY_RIGHT, KEY_LEFT, KEY_DOWN, KEY_UP)
	if device == KEYS_RIGHT:
		return arrows
	var letters: Vector2 = _keys(KEY_D, KEY_A, KEY_S, KEY_W)
	# The arrows belong to the second player on the keyboard, if there is one.
	return letters if devices.has(KEYS_RIGHT) or letters != Vector2.ZERO else arrows


func _keys(right: Key, left: Key, down: Key, up: Key) -> Vector2:
	return Vector2(float(_down(right)) - float(_down(left)), float(_down(down)) - float(_down(up)))


func _attack_held(device: int) -> bool:
	if device == KEYS_LEFT:
		return _down(KEY_J)
	if device == KEYS_RIGHT:
		return _down(KEY_COMMA) or _down(KEY_KP_1)
	return Input.is_joy_button_pressed(device, JOY_BUTTON_X)


func _run_held(device: int) -> bool:
	if device == KEYS_LEFT:
		return _down(KEY_SHIFT) or _down(KEY_L)
	if device == KEYS_RIGHT:
		return _down(KEY_M) or _down(KEY_KP_3)
	return Input.is_joy_button_pressed(device, JOY_BUTTON_B)


func _down(key: Key) -> bool:
	return Input.is_physical_key_pressed(key)


func _draw() -> void:
	if in_menu:
		MenuView.draw(self, menu, devices.size())
		return
	if _is_watching():
		StoryView.draw_world(self, story)
		StoryView.draw_words(self, story)
		_text(Vector2(700, 24), "Next: J, Space or A    Skip: Tab", 14)
		return
	var shake: Vector2 = Vector2.ZERO
	if battle.freeze_time > Battle.HIT_FREEZE:
		shake = Vector2(randf_range(-4, 4), randf_range(-4, 4))
	draw_set_transform(shake)
	if story != null:
		StoryView.draw_world(self, story)
	else:
		_draw_street()
	draw_set_transform(shake - Vector2(battle.camera_x, 0))
	for pickup: Battle.Pickup in battle.pickups:
		_draw_pickup(pickup)
	# Whoever is further down the screen is nearer, so they go on top.
	var standing: Array = battle.enemies + battle.players
	standing.sort_custom(func(a: RefCounted, b: RefCounted) -> bool: return a.position.y < b.position.y)
	for who: RefCounted in standing:
		if who is Battle.Player:
			_draw_player(who)
		else:
			_draw_enemy(who)
	_draw_popups()
	draw_set_transform(Vector2.ZERO)
	_draw_hud()
	if story != null:
		_text(Vector2(700, 82), story.enemy_name, 20)
		StoryView.draw_words(self, story)


## Three flat layers that move at different speeds, so that walking feels like walking.
func _draw_street() -> void:
	draw_rect(Rect2(-10, -10, 980, 560), Color(0.13, 0.15, 0.24))
	for layer: Array in [[0.2, 260.0, 150.0, Color(0.17, 0.2, 0.3)], [0.5, 170.0, 90.0, Color(0.2, 0.22, 0.3)]]:
		var spacing: float = layer[1]
		var tall: float = layer[2]
		var offset: float = fmod(battle.camera_x * float(layer[0]), spacing)
		for i: int in range(-1, 8):
			var number: int = i + int(battle.camera_x * float(layer[0]) / spacing)
			var top: float = tall + 24.0 * (posmod(number, 3) - 1)
			draw_rect(Rect2(i * spacing - offset, 270.0 - top, spacing * 0.72, top), layer[3])
	draw_rect(Rect2(-10, 262, 980, 290), Color(0.25, 0.26, 0.28))
	draw_rect(Rect2(-10, 262, 980, 8), Color(0.33, 0.34, 0.37))
	var shift: float = fmod(battle.camera_x, 120.0)
	for i: int in range(-1, 10):
		var x: float = i * 120.0 - shift
		draw_line(Vector2(x + 50, 270), Vector2(x - 20, 540), Color(0.21, 0.22, 0.24), 3.0)


func _draw_shadow(at: Vector2, width: float, height: float) -> void:
	var size: float = width * (1.0 - minf(height, 200.0) / 400.0)
	draw_rect(Rect2(at - Vector2(size * 0.5, 4), Vector2(size, 8)), Color(0, 0, 0, 0.35))


func _draw_pickup(pickup: Battle.Pickup) -> void:
	_draw_shadow(pickup.position, 14.0, 0.0)
	if pickup.loot == Battle.Loot.COIN:
		draw_rect(Rect2(pickup.position - Vector2(6, 14), Vector2(12, 12)), Color(1.0, 0.85, 0.25))
	else:
		draw_rect(Rect2(pickup.position - Vector2(11, 20), Vector2(22, 18)), Color(0.95, 0.55, 0.6))


func _draw_player(player: Battle.Player) -> void:
	var color: Color = Rules.COLORS[battle.team[player.active]]
	var feet: Vector2 = player.position - Vector2(0, player.height)
	_draw_shadow(player.position, 40.0, player.height)
	if player.down:
		draw_rect(Rect2(feet - Vector2(22, 18), Vector2(44, 18)), color.darkened(0.5))
		draw_string(ThemeDB.fallback_font, feet - Vector2(50, 30), "Help!", HORIZONTAL_ALIGNMENT_CENTER, 100, 18)
		draw_rect(Rect2(feet - Vector2(22, 26), Vector2(44.0 * player.revive_time / Battle.REVIVE_TIME, 5)), Color.WHITE)
		return
	if player.dodge_time > 0.0:
		for i: int in range(1, 4):
			_draw_body(feet - player.facing * 22.0 * i, player.face, Color(color, 0.4 / i))
	if player.swing_time > 0.0:
		var middle: Vector2 = feet - Vector2(0, 22)
		var turn: float = 0.0 if player.face > 0.0 else PI
		draw_arc(middle, Battle.ATTACK_REACH - 14.0, turn - 0.8, turn + 0.8, 16, Color(color.lightened(0.5), 0.9), 14.0)
	var body: Color = Color.RED if player.hurt_time > 0.0 else color
	if player.heavy_time > 0.0:
		body = body.lerp(Color.WHITE, 0.6)
		feet.x -= player.face * 8.0
	_draw_body(feet, player.face, Color(body, 0.5 if player.invulnerable_time > 0.0 else 1.0))
	if battle.players.size() > 1:
		var label: String = "P%d" % (battle.players.find(player) + 1)
		draw_string(ThemeDB.fallback_font, feet - Vector2(30, 50), label, HORIZONTAL_ALIGNMENT_CENTER, 60, 16)


func _draw_body(feet: Vector2, face: float, color: Color) -> void:
	draw_rect(Rect2(feet - Vector2(18, 44), Vector2(36, 44)), color)
	draw_rect(Rect2(feet + Vector2(face * 9.0 - 4.0, -36), Vector2(8, 8)), Color(0.1, 0.1, 0.12, color.a))


func _draw_popups() -> void:
	for popup: Battle.FloatingText in battle.popups:
		var age: float = 1.0 - popup.time / Battle.POPUP_TIME
		var color: Color = Color.WHITE if popup.affinity < 0 else Rules.COLORS[popup.affinity].lightened(0.3)
		var at: Vector2 = popup.position + Vector2(-10, -56 - 30.0 * age)
		draw_string(ThemeDB.fallback_font, at, popup.text, HORIZONTAL_ALIGNMENT_LEFT, -1, 20, Color(color, 1.0 - age * age))


func _draw_enemy(enemy: Battle.Enemy) -> void:
	var size: Vector2 = [Vector2(32, 40), Vector2(60, 72), Vector2(110, 150)][enemy.kind]
	if enemy.kind == Battle.Kind.BOSS:
		_draw_slam(enemy)
	_draw_shadow(enemy.position, size.x, enemy.height)
	if enemy.waiting:
		draw_rect(Rect2(enemy.position - Vector2(16, 8), Vector2(32, 8)), Color(ENEMY_COLOR, 0.6))
		return
	if enemy.down_time > 0.0 or enemy.is_airborne():
		size = Vector2(size.y, size.x * 0.7)
	var feet: Vector2 = enemy.position - Vector2(0, enemy.height)
	var body: Rect2 = Rect2(feet - Vector2(size.x * 0.5, size.y), size)
	var fill: Color = Color(0.6, 0.8, 1.0) if enemy.frozen_time > 0.0 else ENEMY_COLOR
	if enemy.windup_time > 0.0:
		# The warning circle closes in and the body heats up until the enemy lunges.
		var left: float = enemy.windup_time / battle.windup_of(enemy)
		fill = fill.lerp(WARNING_COLOR, 1.0 - left)
		draw_arc(body.get_center(), size.y * 0.6 + 30.0 * left, 0.0, TAU, 32, WARNING_COLOR, 3.0)
	elif enemy.lunge_time > 0.0:
		fill = Color(1.0, 0.3, 0.15)
	if enemy.flash_time > 0.0:
		fill = Color.WHITE
	draw_rect(body, fill)
	if enemy.mark_time > 0.0 and enemy.mark >= 0:
		draw_rect(body.grow(4), Rules.COLORS[enemy.mark], false, 3.0)
	var width: float = body.size.x * clampf(enemy.health / enemy.max_health, 0.0, 1.0)
	draw_rect(Rect2(body.position - Vector2(0, 12), Vector2(width, 4)), Color(0.9, 0.3, 0.3))


## The ground heats up before a slam, and flashes when it lands.
func _draw_slam(enemy: Battle.Enemy) -> void:
	var area: Rect2 = Rect2(enemy.position - Battle.SLAM_RANGE, Battle.SLAM_RANGE * 2.0)
	if enemy.slam_time > 0.0:
		draw_rect(area, Color(1, 1, 1, 0.7 * enemy.slam_time / Battle.SLAM_TIME))
	elif enemy.slams and enemy.windup_time > 0.0:
		var ready: float = 1.0 - enemy.windup_time / Battle.SLAM_WINDUP
		draw_rect(Rect2(enemy.position - Battle.SLAM_RANGE * ready, area.size * ready), Color(1.0, 0.35, 0.2, 0.35))
		draw_rect(area, Color(1.0, 0.35, 0.2, 0.9), false, 3.0)
		_text(enemy.position + Vector2(-38, -170), "JUMP!", 28)


func _draw_hud() -> void:
	for i: int in battle.team.size():
		var box: Rect2 = Rect2(20 + i * 160, 14, 150, 46)
		var affinity: int = battle.team[i]
		var who: int = _player_using(i)
		draw_rect(box, Color(Rules.COLORS[affinity], 0.3 if who >= 0 else 0.1))
		if who < 0 and battle.players.size() == 1 and battle.health[i] > 0.0:
			# This bar fills up until you can swap again.
			var ready: float = 1.0 - battle.players[0].swap_wait / Battle.SWAP_COOLDOWN
			draw_rect(Rect2(box.position + Vector2(0, 43), Vector2(150.0 * ready, 3)), Color(1, 1, 1, 0.5))
		if who >= 0:
			draw_rect(box, Rules.COLORS[affinity], false, 2.0)
			if battle.players.size() > 1:
				_text(box.position + Vector2(116, 20), "P%d" % (who + 1))
		_text(box.position + Vector2(8, 20), "%d  %s" % [i + 1, Rules.NAMES[affinity]])
		var width: float = 134.0 * battle.health[i] / battle.max_health
		draw_rect(Rect2(box.position + Vector2(8, 30), Vector2(width, 8)), Rules.COLORS[affinity])

	if battle.mode == Battle.Mode.ARENA:
		var wins: PackedStringArray = PackedStringArray()
		for who: int in battle.players.size():
			wins.append("P%d: %d" % [who + 1, battle.players[who].wins])
		_text(Vector2(690, 32), "Wins   " + "   ".join(wins), 16)
	else:
		_text(Vector2(780, 32), "Practice" if battle.intro else "Gang %d of %d" % [battle.gang, battle.gangs().size()])
		_text(Vector2(780, 56), "Crowns: %d" % battle.coins)
	var boss: Battle.Enemy = battle.boss()
	if boss != null:
		draw_rect(Rect2(230, 92, 500, 16), Color(0, 0, 0, 0.5))
		draw_rect(Rect2(230, 92, 500.0 * maxf(0.0, boss.health / boss.max_health), 16), Color(0.9, 0.3, 0.3))
	_text(Vector2(20, 530), _controls_text(), 16)
	if battle.players.size() < Battle.MAX_PLAYERS and not battle.is_over():
		_text(Vector2(20, 82), "Join in: Start on a controller, or Enter", 14)
	if battle.can_go_on() and not battle.intro and Time.get_ticks_msec() % 800 < 500:
		_text(Vector2(850, 200), "GO >", 36)
	if battle.combo_message_time > 0.0:
		_text(Vector2(420, 92), battle.last_combo + "!", 28)
	if battle.lesson == Battle.Lesson.ATTACK:
		_text(Vector2(270, 130), "Get close and hold J to attack", 22)
	elif battle.lesson == Battle.Lesson.DODGE:
		_text(Vector2(215, 130), "When the yellow circle closes, press L or Shift to dodge", 22)
	if battle.champion >= 0:
		_draw_result("Player %d wins!" % (battle.champion + 1))
	elif battle.arena_wait > 0.0:
		_text(Vector2(400, 200), "Next round...", 28)
	elif battle.cleared and story == null:
		_draw_result("You won!")
	elif battle.is_over():
		_draw_result("Everybody is down.")


func _draw_result(title: String) -> void:
	draw_rect(Rect2(160, 190, 640, 150), Color(0, 0, 0, 0.75))
	_text(Vector2(190, 236), title, 32)
	_text(Vector2(190, 274), result, 20)
	_text(Vector2(190, 316), "Map: J or A     Again: R or Back", 18)


func _player_using(fighter: int) -> int:
	for who: int in battle.players.size():
		if battle.players[who].active == fighter:
			return who
	return -1


func _controls_text() -> String:
	if devices.has(KEYS_RIGHT):
		return "Left: WASD, J, K, Space, L, 1-4     Right: arrows, comma, full stop, slash, M, N     Restart: R   Map: Tab"
	return "Move: WASD   Attack: J   Heavy: K   Jump: Space   Dodge: L / Shift   Swap: 1-4   Restart: R   Map: Tab"


func _text(at: Vector2, text: String, size: int = 18) -> void:
	draw_string(ThemeDB.fallback_font, at, text, HORIZONTAL_ALIGNMENT_LEFT, -1, size)
