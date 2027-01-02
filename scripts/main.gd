extends Node2D
## Input, and what happens when: scenes, fights, the map and saving. The drawing is in the *_view.gd files.

const Bakery = preload("res://scripts/bakery.gd")
const BakeryView = preload("res://scripts/bakery_view.gd")
const Battle = preload("res://scripts/battle.gd")
const BattleView = preload("res://scripts/battle_view.gd")
const FightNight = preload("res://scripts/fight_night.gd")
const Levels = preload("res://scripts/levels.gd")
const Menu = preload("res://scripts/menu.gd")
const MenuView = preload("res://scripts/menu_view.gd")
const Progress = preload("res://scripts/progress.gd")
const Rival = preload("res://scripts/rival.gd")
const Rules = preload("res://scripts/combat_rules.gd")
const Sounds = preload("res://scripts/sounds.gd")
const Story = preload("res://scripts/story.gd")
const StoryScript = preload("res://scripts/story_script.gd")
const StoryView = preload("res://scripts/story_view.gd")

const SAVE_FILE: String = "user://save.json"
## So that nobody skips the result by still hitting the attack button.
const RESULT_WAIT: float = 1.2
## Between the two halves of a boss.
const NEXT_WAIT: float = 1.5
const RESULT_WIDTH: float = 580.0
## Losing a fight in the story makes the next try this much easier, as a share of the damage taken.
const MERCY: float = 0.12
const MAX_MERCY: int = 4
## For the first win against a friend, for each difficulty.
const DUEL_PRIZES: Array[int] = [50, 100, 200]
const DUEL: String = "duel_"
const NIGHT: String = "night"

## Whose hands: the two halves of the keyboard, or a controller number from 0 up.
const KEYS_LEFT: int = -1
const KEYS_RIGHT: int = -2
const STICK_DEADZONE: float = 0.25

## The device of each player, in order.
var devices: Array[int] = [KEYS_LEFT]
## The first player is whoever presses something first.
var first_player_known: bool = false
var progress: Progress = Progress.new()
var menu: Menu = Menu.new(progress)
var in_menu: bool = false
var paused: bool = false
var level: String = ""
var tier: int = 0
## The fights of this level, and which one is on.
var fights: Array = ["intro"]
var fight_number: int = 0
var battle: Battle = _new_battle()
## The scene being played, or null.
var story: Story = null
## The visit to the bakery that is going on, or null.
var bakery: Bakery = null
## The last fight night, and who is playing in it. There are no rivals unless one is on.
var night: FightNight = null
var rivals: Array[Rival] = []
## Set once the crowns and prizes of this fight have been handed out.
var is_settled: bool = false
var result_time: float = 0.0
var result: String = ""
var mercy: int = 0
## Empty means nothing is saved, which is what the tests want.
var save_path: String = ""
var sounds: Sounds = Sounds.new()
## How many of each thing have been heard already.
var _heard: Dictionary = {}


func _ready() -> void:
	add_child(sounds)
	save_path = SAVE_FILE
	if FileAccess.file_exists(save_path):
		progress.read_text(FileAccess.get_file_as_string(save_path))
	if progress.beaten.has(Levels.FIRST):
		open_map()
		menu.find_next()
	else:
		start_level(Levels.FIRST)


func _save() -> void:
	if save_path == "":
		return
	var file: FileAccess = FileAccess.open(save_path, FileAccess.WRITE)
	if file != null:
		file.store_string(progress.to_text())


func open_map() -> void:
	if not in_menu:
		_settle()
	_stop_night(-1)
	story = null
	bakery = null
	in_menu = true
	paused = false
	menu.message = result
	if result == "" and progress.is_till_full():
		menu.message = "The till at the bakery is full."
	result = ""


## Next to whoever the player has just been fighting, or at the door.
func open_bakery(next_to: String = "") -> void:
	if not in_menu:
		_settle()
	story = null
	in_menu = false
	paused = false
	_stop_night(-1)
	bakery = Bakery.new(progress, next_to, night)
	bakery.message = result
	result = ""


## Two from the bakery fight by themselves, and everybody else watches.
func start_night() -> void:
	if not night.start():
		return
	_save()
	in_menu = false
	paused = false
	bakery = null
	story = null
	level = NIGHT
	tier = 0
	fights = [NIGHT]
	fight_number = 0
	is_settled = false
	result_time = 0.0
	_heard = {}
	var ids: Array[String] = night.fighters()
	battle = Battle.new()
	battle.prepare(Battle.Mode.ARENA)
	battle.set_team(ids, progress.levels)
	battle.join()
	battle.wins_needed = FightNight.WINS
	battle.form = night.forms()
	battle.fight = {"sky": "#7f5645", "ground": "#a87a55"}
	battle.audience = progress.workers().filter(func(id: String) -> bool: return not ids.has(id))
	rivals = [Rival.new(battle, 0, FightNight.FORMS[ids[0]]["habits"]), Rival.new(battle, 1, FightNight.FORMS[ids[1]]["habits"])]


func _stop_night(winner: int) -> void:
	if rivals.is_empty():
		return
	result = night.settle(winner)
	rivals.clear()
	_save()


## After a fight: to the map, or to the bakery if it was against a friend.
func _go_back() -> void:
	if level == NIGHT:
		open_bakery("ring")
	elif level.begins_with(DUEL):
		open_bakery(level.trim_prefix(DUEL))
	else:
		open_map()


func start_level(id: String, new_tier: int = 0) -> void:
	_stop_night(-1)
	in_menu = false
	paused = false
	bakery = null
	level = id
	tier = new_tier
	mercy = 0
	fight_number = 0
	if Levels.is_scene(id):
		start_story(FileAccess.get_file_as_string(Levels.SCENE_FILE % id))
		return
	story = null
	fights = [id] if id == "arena" or id.begins_with(DUEL) else Levels.row(id)["fights"]
	battle = _new_battle()


## Hands out crowns, and prizes for winning. Safe to call more than once.
func _settle() -> void:
	if is_settled:
		return
	is_settled = true
	if level == NIGHT:
		_stop_night(battle.champion)
		return
	var earned: int = progress.bank(battle.coins, tier)
	battle.coins = 0
	result = "You got %d crowns." % earned if earned > 0 else ""
	if battle.cleared and story == null and level != "arena" and fight_number == fights.size() - 1:
		if level.begins_with(DUEL):
			if int(progress.beaten.get(level, 0)) <= tier:
				progress.crowns += DUEL_PRIZES[tier]
				result = "You got %d crowns, and %d for a first win." % [earned, DUEL_PRIZES[tier]]
			result += "  " + str(Battle.Fights.DUELS[level.trim_prefix(DUEL)]["won"])
		progress.finish(level, tier)
		if level.begins_with("boss"):
			result += "  " + progress.gain(progress.roll(battle.rng, tier, int(level.get_slice("_", 1))))
	if battle.is_over():
		progress.fights_lost += 1
		if story != null:
			mercy = mini(mercy + 1, MAX_MERCY)
	_save()


func start_story(text: String) -> void:
	var scene: StoryScript = StoryScript.new(text)
	for problem: String in scene.problems:
		push_error("Scene %s: %s" % [level, problem])
	if scene.problems.is_empty():
		var minutes: int = int(progress.seconds / 60.0)
		story = Story.new(scene.steps, {
			"pronoun": progress.pronoun, "time": "%d:%02d HOURS" % [minutes / 60, minutes % 60], "lost": progress.fights_lost,
		})
		_start_story_fight()


## Whoever joins in a scene has joined, even if the player skipped it.
func _end_story(is_skipped: bool) -> void:
	_settle()
	for step: Dictionary in story.steps:
		if step["op"] == "join":
			progress.join(step["words"][0])
	progress.pronoun = int(story.choices["pronoun"])
	var is_new: bool = not progress.beaten.has(level)
	if is_new and not is_skipped:
		progress.crowns += Progress.SCENE_CROWNS
	progress.finish(level)
	_save()
	var next: String = Levels.next_scene(level)
	if is_new and not is_skipped and next != "":
		start_level(next)
		return
	if is_new and level == Levels.last_scene():
		result = "Cinnabar and Aldric can join the team now."
	open_map()
	if is_new:
		menu.find_next()


## A scene is on, and it isn't in the middle of a fight.
func _is_watching() -> bool:
	return story != null and story.mode != Story.Mode.FIGHT


func _update_story(delta: float) -> void:
	var move: Vector2 = Vector2.ZERO
	var run: bool = false
	var held: bool = false
	for device: int in devices:
		move += _move_input(device)
		run = run or _run_held(device)
		held = held or _button_held(device)
	story.update(delta, move.limit_length(1.0), run, held)
	for sound: String in story.sounds:
		sounds.play(sound)
	story.sounds.clear()
	for id: String in story.joined:
		progress.join(id)
	story.joined.clear()
	if story.mode == Story.Mode.DONE:
		_end_story(false)
	else:
		_start_story_fight()


## If the story has come to a fight, its battle has to be there at once.
func _start_story_fight() -> void:
	if story.mode != Story.Mode.FIGHT or story.battle != null:
		return
	_settle()
	fights = [story.fight_id]
	fight_number = 0
	mercy = 0
	battle = _new_battle()
	story.battle = battle


func _new_battle() -> Battle:
	is_settled = false
	result_time = 0.0
	_heard = {}
	var id: String = fights[fight_number]
	var fresh: Battle = Battle.new([Rules.Affinity.EMBER], true) if id == "intro" else Battle.new()
	# Charms and levels stay out of the arena, so that it's fair. Aldric's own fights in the story are no place for jokes.
	var is_his: bool = story != null and id != "intro" and Battle.Fights.info(id).has("team")
	var perks: Dictionary = {} if id == "arena" or is_his else progress.perks()
	if mercy > 0:
		perks["guard"] = float(perks.get("guard", 0.0)) + MERCY * mercy
	fresh.prepare(Battle.Mode.ARENA if id == "arena" else Battle.Mode.STREET, tier, perks)
	if id == "intro":
		fresh.set_team(["BISCUIT"], progress.levels)
	else:
		var fighters: Array[String] = progress.team_against(id.trim_prefix(DUEL)) if id.begins_with(DUEL) else progress.team
		fresh.set_team(fighters, {} if id == "arena" else progress.levels)
		if id != "arena":
			fresh.load_fight(id)
			if not is_his:
				fresh.pack = progress.snacks
	# Everybody who was playing stays in.
	for i: int in devices.size() - 1:
		fresh.join()
	return fresh


## The second half of a boss starts with the crowns and the health that were left.
func _next_fight() -> void:
	var before: Battle = battle
	fight_number += 1
	battle = _new_battle()
	battle.coins = before.coins
	for i: int in mini(battle.health.size(), before.health.size()):
		battle.health[i] = maxf(before.health[i], battle.health_of(i) * 0.5)
	# A chilli still burns.
	battle.snack_wait = before.snack_wait
	for who: int in mini(battle.players.size(), before.players.size()):
		battle.players[who].snack = before.players[who].snack
		battle.players[who].chilli_time = before.players[who].chilli_time


func _process(delta: float) -> void:
	queue_redraw()
	if in_menu:
		var push: Vector2 = Vector2.ZERO
		for device: int in devices:
			push += _move_input(device)
		menu.steer(push)
		return
	if bakery != null:
		_update_bakery(delta)
		return
	if paused:
		return
	progress.seconds += delta
	progress.work(delta)
	if story != null:
		_update_story(delta)
	if in_menu or _is_watching():
		return
	if level != NIGHT:
		for who: int in devices.size():
			battle.players[who].move = _move_input(devices[who])
	for rival: Rival in rivals:
		rival.think(delta)
	battle.update(delta)
	for who: int in devices.size():
		if level != NIGHT and _attack_held(devices[who]):
			battle.attack(who)
	_play_sounds()
	if battle.cleared and story == null and fight_number < fights.size() - 1:
		result_time += delta
		if result_time >= NEXT_WAIT:
			_next_fight()
	elif battle.is_over() or battle.cleared and story == null:
		_settle()
		result_time += delta


func _update_bakery(delta: float) -> void:
	var move: Vector2 = Vector2.ZERO
	for device: int in devices:
		move += _move_input(device)
	if bakery.night != null:
		bakery.night.steer(move)
		return
	bakery.update(delta, move.limit_length(1.0))
	for sound: String in bakery.sounds:
		sounds.play(sound)
	bakery.sounds.clear()


func _press_in_bakery() -> void:
	if bakery.night != null:
		night = bakery.night
		start_night()
		return
	var wants_out: bool = bakery.press()
	_save()
	if wants_out:
		open_map()


## Every win opens the next difficulty, and that is the one they want.
func _challenge() -> void:
	if bakery.night != null:
		return
	var id: String = bakery.challenge()
	_save()
	if id != "":
		start_level(id, mini(int(progress.beaten.get(id, 0)), Progress.TIER_NAMES.size() - 1))


## Away from the blackboard first, and then out of the bakery.
func _leave_bakery() -> void:
	if bakery.night != null:
		bakery.night = null
	else:
		open_map()


func _play_sounds() -> void:
	var counts: Dictionary = {
		"warning": battle.windups_started, "hit": battle.hits_landed, "swap": battle.swaps, "coin": battle.coins,
		"trick": battle.tricks_done, "clank": battle.beaten,
	}
	for sound: String in counts:
		if counts[sound] > int(_heard.get(sound, 0)):
			sounds.play(sound)
		_heard[sound] = counts[sound]


func _unhandled_input(event: InputEvent) -> void:
	var button: InputEventJoypadButton = event as InputEventJoypadButton
	if button != null and button.pressed:
		_press_button(button.button_index, button.device)
	var key: InputEventKey = event as InputEventKey
	if key != null and key.pressed and not key.echo:
		_press_key(key.physical_keycode)


func _press_key(code: Key) -> void:
	match code:
		KEY_ESCAPE, KEY_P:
			_pause()
			return
		KEY_R when not _is_watching() and not in_menu and bakery == null and not paused and level != NIGHT:
			_restart()
			return
		KEY_TAB:
			_leave()
			return
		KEY_ENTER, KEY_KP_ENTER:
			_join(KEYS_RIGHT if devices.has(KEYS_LEFT) else KEYS_LEFT)
			return
	if paused:
		if code in [KEY_J, KEY_SPACE, KEY_COMMA, KEY_KP_1]:
			paused = false
		return
	if in_menu:
		first_player_known = true
		if code in [KEY_J, KEY_SPACE, KEY_COMMA, KEY_KP_1]:
			_choose()
		elif code in [KEY_K, KEY_PERIOD, KEY_KP_2]:
			menu.other()
			_save()
		elif code in [KEY_L, KEY_M, KEY_KP_3, KEY_BACKSPACE]:
			menu.back()
		return
	if bakery != null:
		first_player_known = true
		if code in [KEY_J, KEY_SPACE, KEY_COMMA, KEY_KP_1]:
			_press_in_bakery()
		elif code in [KEY_K, KEY_PERIOD, KEY_KP_2]:
			_challenge()
		elif code in [KEY_L, KEY_M, KEY_KP_3, KEY_BACKSPACE]:
			_leave_bakery()
		return
	if _is_watching():
		first_player_known = true
		if code in [KEY_J, KEY_K, KEY_SPACE, KEY_COMMA, KEY_KP_1]:
			story.press()
		return
	if _is_result_read() and code in [KEY_J, KEY_SPACE, KEY_COMMA, KEY_KP_1]:
		_close_result()
		return
	if level == NIGHT:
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
		KEY_E:
			battle.eat(who)
		KEY_Q:
			battle.next_snack(who)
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
		KEY_KP_5, KEY_B:
			battle.eat(who)
		KEY_KP_4, KEY_V:
			battle.next_snack(who)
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
	if paused:
		if button == JOY_BUTTON_BACK:
			_leave()
		elif button == JOY_BUTTON_START or button == JOY_BUTTON_A:
			paused = false
		return
	if in_menu:
		match button:
			JOY_BUTTON_A, JOY_BUTTON_X:
				_choose()
			JOY_BUTTON_Y:
				menu.other()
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
	if bakery != null:
		match button:
			JOY_BUTTON_A, JOY_BUTTON_X:
				_press_in_bakery()
			JOY_BUTTON_Y:
				_challenge()
			JOY_BUTTON_B, JOY_BUTTON_BACK, JOY_BUTTON_START:
				_leave_bakery()
			JOY_BUTTON_DPAD_UP, JOY_BUTTON_DPAD_DOWN, JOY_BUTTON_DPAD_LEFT, JOY_BUTTON_DPAD_RIGHT:
				if bakery.night != null:
					var way: Dictionary = {JOY_BUTTON_DPAD_UP: Vector2.UP, JOY_BUTTON_DPAD_DOWN: Vector2.DOWN, JOY_BUTTON_DPAD_LEFT: Vector2.LEFT}
					bakery.night.steer(Vector2.ZERO)
					bakery.night.steer(way.get(button, Vector2.RIGHT))
					bakery.night.steer(Vector2.ZERO)
		return
	if _is_watching():
		if button == JOY_BUTTON_A or button == JOY_BUTTON_X:
			story.press()
		elif button == JOY_BUTTON_START:
			_pause()
		return
	if _is_result_read() and (button == JOY_BUTTON_A or button == JOY_BUTTON_X):
		_close_result()
		return
	if level == NIGHT:
		if button == JOY_BUTTON_START:
			_pause()
		return
	match button:
		JOY_BUTTON_A:
			battle.jump(who)
		JOY_BUTTON_Y:
			battle.heavy(who)
		JOY_BUTTON_B:
			battle.dodge(who)
		JOY_BUTTON_DPAD_UP:
			battle.eat(who)
		JOY_BUTTON_DPAD_LEFT, JOY_BUTTON_DPAD_RIGHT:
			battle.next_snack(who)
		JOY_BUTTON_LEFT_SHOULDER:
			battle.swap_next(-1, who)
		JOY_BUTTON_RIGHT_SHOULDER:
			battle.swap_next(1, who)
		JOY_BUTTON_BACK:
			_restart()
		JOY_BUTTON_START:
			_pause()


func _nudge_menu(move: Vector2) -> void:
	menu.steer(Vector2.ZERO)
	menu.steer(move)
	menu.steer(Vector2.ZERO)


func _choose() -> void:
	var id: String = menu.press()
	if id == "arena" and devices.size() < 2:
		menu.message = "You need a friend for this. Press Enter, or Start on a controller, to join."
	elif id == "bakery":
		open_bakery()
	elif id != "":
		start_level(id, menu.tier)
	else:
		_save()


func _is_result_read() -> bool:
	var is_won: bool = battle.cleared and fight_number == fights.size() - 1
	return result_time >= RESULT_WAIT and (is_won or battle.is_over())


## On to the map, or another try if the story can't go on without winning.
func _close_result() -> void:
	if story != null:
		_restart()
	else:
		_go_back()


func _pause() -> void:
	if bakery != null:
		_leave_bakery()
	elif not in_menu:
		paused = not paused


func _restart() -> void:
	_settle()
	if story == null:
		fight_number = 0
	battle = _new_battle()
	if story != null:
		story.battle = battle


## The first time it only pauses, so that nobody skips a scene by accident.
func _leave() -> void:
	if in_menu:
		menu.back()
	elif bakery != null:
		_leave_bakery()
	elif not paused:
		paused = true
	elif story != null:
		_end_story(true)
	else:
		_go_back()


func _join(device: int) -> void:
	first_player_known = true
	if devices.has(device) or devices.size() >= Battle.MAX_PLAYERS:
		return
	# Outside a fight there is nobody to take over yet.
	if in_menu or bakery != null or level == NIGHT or _is_watching() or battle.join():
		devices.append(device)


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


## For scenes that ask for a button to be held down.
func _button_held(device: int) -> bool:
	if _attack_held(device):
		return true
	return _down(KEY_SPACE) if device == KEYS_LEFT else device >= 0 and Input.is_joy_button_pressed(device, JOY_BUTTON_A)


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
	if bakery != null:
		BakeryView.draw(self, bakery)
		return
	if _is_watching():
		var shake: Vector2 = Vector2.ZERO
		if story.shake_time > 0.0:
			shake = Vector2(randf_range(-6, 6), randf_range(-6, 6))
		draw_set_transform(shake)
		StoryView.draw_world(self, story)
		draw_set_transform(Vector2.ZERO)
		StoryView.draw_still(self, story)
		StoryView.draw_town(self, story)
		StoryView.draw_words(self, story)
		if story.can_press():
			_text(Vector2(790, 24), "Next: J, Space or A", 13)
	else:
		BattleView.draw(self, battle, story)
		if story != null:
			StoryView.draw_words(self, story)
		# A line along the bottom goes where the controls are.
		if story == null or story.bark.is_empty() or StoryView.fighter_head(story, story.bark["who"]) != Vector2.INF:
			_text(Vector2(20, 530), _controls_text(), 16)
		if battle.players.size() < Battle.MAX_PLAYERS and not battle.is_over() and level != NIGHT:
			_text(Vector2(20, 82), "Join in: Start on a controller, or Enter", 14)
		if battle.champion >= 0:
			_draw_result("Player %d wins!" % (battle.champion + 1) if level != NIGHT else ["Red wins!", "Blue wins!"][battle.champion])
		elif battle.cleared and story == null and fight_number < fights.size() - 1:
			_text(Vector2(330, 220), "It isn’t finished yet...", 28)
		elif battle.cleared and story == null:
			_draw_result("You won!")
		elif battle.is_over():
			_draw_result("Everybody is down.")
	if paused:
		_draw_paused()


func _draw_paused() -> void:
	draw_rect(Rect2(0, 0, 960, 540), Color(0, 0, 0, 0.6))
	_text(Vector2(400, 210), "Paused", 40)
	_text(Vector2(310, 262), "Go on: J, or Start on a controller", 20)
	var leave: String = "Skip this scene" if story != null else ("Back to the bakery" if level == NIGHT or level.begins_with(DUEL) else "Back to the map")
	_text(Vector2(310, 296), leave + ": Tab, or Back on a controller", 20)


func _draw_result(title: String) -> void:
	var lines: PackedStringArray = StoryView.split_lines(story.lose_line if story != null else result, RESULT_WIDTH, 20)
	var more: float = 26.0 * (lines.size() - 1)
	draw_rect(Rect2(130, 190, 700, 150 + more), Color(0, 0, 0, 0.75))
	_text(Vector2(190, 236), title, 32)
	for i: int in lines.size():
		_text(Vector2(190, 274 + 26.0 * i), lines[i], 20)
	_text(Vector2(190, 316 + more), "Try again: J or A" if story != null else _after_text(), 18)


## What the buttons do once a fight is over.
func _after_text() -> String:
	if level == NIGHT:
		return "Back to the bakery: J or A"
	return ("Bakery" if level.begins_with(DUEL) else "Map") + ": J or A     Again: R or Back"


func _controls_text() -> String:
	if level == NIGHT:
		return "You can only watch. Pause: Esc"
	var snacks: String = "   Snack: E, next: Q" if battle.chosen_snack() != "" else ""
	if devices.has(KEYS_RIGHT):
		return "Left: WASD, J, K, Space, L, 1-4     Right: arrows, comma, full stop, slash, M, N     Restart: R   Pause: Esc"
	if story != null and story.mode == Story.Mode.FIGHT and battle.names.size() == 1:
		return "Move: WASD   Attack: J   Heavy: K   Jump: Space   Dodge: L / Shift   Restart: R   Pause: Esc"
	return "Move: WASD   Attack: J   Heavy: K   Jump: Space   Dodge: L / Shift   Swap: 1-4" + snacks + "   Restart: R   Pause: Esc"


func _text(at: Vector2, text: String, size: int = 18) -> void:
	draw_string(ThemeDB.fallback_font, at, text, HORIZONTAL_ALIGNMENT_LEFT, -1, size)
