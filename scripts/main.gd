extends Node2D
## Input and placeholder drawing: every character is a coloured square for now.

const Battle = preload("res://scripts/battle.gd")
const Rules = preload("res://scripts/combat_rules.gd")

const STICK_DEADZONE: float = 0.25
const ENEMY_COLOR: Color = Color(0.55, 0.25, 0.35)
const WARNING_COLOR: Color = Color(1.0, 0.8, 0.2)

var battle: Battle = _new_battle(true)
var warning: AudioStreamPlayer = AudioStreamPlayer.new()
var warnings_played: int = 0


func _ready() -> void:
	warning.stream = _warning_sound()
	warning.max_polyphony = 4
	warning.volume_db = -14.0
	add_child(warning)


func _new_battle(is_intro: bool) -> Battle:
	warnings_played = 0
	return Battle.new([Rules.Affinity.EMBER], true) if is_intro else Battle.new()


func _process(delta: float) -> void:
	battle.update(delta, _move_input())
	if Input.is_physical_key_pressed(KEY_J) or Input.is_joy_button_pressed(0, JOY_BUTTON_X):
		battle.attack()
	if battle.windups_started > warnings_played:
		warnings_played = battle.windups_started
		warning.play()
	queue_redraw()


func _unhandled_input(event: InputEvent) -> void:
	var button: InputEventJoypadButton = event as InputEventJoypadButton
	if button != null and button.pressed:
		_press_button(button.button_index)
	var key: InputEventKey = event as InputEventKey
	if key != null and key.pressed and not key.echo:
		_press_key(key.physical_keycode)


func _press_key(code: Key) -> void:
	if code >= KEY_1 and code <= KEY_4:
		battle.swap(code - KEY_1)
		return
	match code:
		KEY_SPACE:
			battle.jump()
		KEY_K:
			battle.heavy()
		KEY_L, KEY_SHIFT:
			battle.dodge(_move_input())
		KEY_R:
			battle = _new_battle(battle.intro)
		KEY_ENTER:
			battle = _new_battle(not battle.intro)


func _press_button(button: JoyButton) -> void:
	match button:
		JOY_BUTTON_A:
			battle.jump()
		JOY_BUTTON_Y:
			battle.heavy()
		JOY_BUTTON_B:
			battle.dodge(_move_input())
		JOY_BUTTON_LEFT_SHOULDER:
			_swap_by(-1)
		JOY_BUTTON_RIGHT_SHOULDER:
			_swap_by(1)
		JOY_BUTTON_BACK:
			battle = _new_battle(battle.intro)
		JOY_BUTTON_START:
			battle = _new_battle(not battle.intro)


## The next fighter along who is still standing.
func _swap_by(step: int) -> void:
	for i: int in range(1, battle.team.size()):
		var index: int = posmod(battle.active + step * i, battle.team.size())
		if battle.health[index] > 0.0:
			battle.swap(index)
			return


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


func _move_input() -> Vector2:
	var stick: Vector2 = Vector2(Input.get_joy_axis(0, JOY_AXIS_LEFT_X), Input.get_joy_axis(0, JOY_AXIS_LEFT_Y))
	if stick.length() > STICK_DEADZONE:
		return stick.limit_length(1.0)
	return Vector2(
		float(_down(KEY_D, KEY_RIGHT)) - float(_down(KEY_A, KEY_LEFT)),
		float(_down(KEY_S, KEY_DOWN)) - float(_down(KEY_W, KEY_UP))
	)


func _down(first: Key, second: Key) -> bool:
	return Input.is_physical_key_pressed(first) or Input.is_physical_key_pressed(second)


func _draw() -> void:
	var shake: Vector2 = Vector2.ZERO
	if battle.freeze_time > Battle.HIT_FREEZE:
		shake = Vector2(randf_range(-4, 4), randf_range(-4, 4))
	draw_set_transform(shake)
	_draw_street()
	draw_set_transform(shake - Vector2(battle.camera_x, 0))
	for pickup: Battle.Pickup in battle.pickups:
		_draw_pickup(pickup)
	# Whoever is further down the screen is nearer, so they go on top.
	var player_drawn: bool = false
	var by_depth: Array[Battle.Enemy] = battle.enemies.duplicate()
	by_depth.sort_custom(func(a: Battle.Enemy, b: Battle.Enemy) -> bool: return a.position.y < b.position.y)
	for enemy: Battle.Enemy in by_depth:
		if not player_drawn and enemy.position.y > battle.position.y:
			_draw_active_fighter()
			player_drawn = true
		_draw_enemy(enemy)
	if not player_drawn:
		_draw_active_fighter()
	_draw_popups()
	draw_set_transform(Vector2.ZERO)
	_draw_hud()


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


func _draw_active_fighter() -> void:
	var color: Color = Rules.COLORS[battle.team[battle.active]]
	var feet: Vector2 = battle.position - Vector2(0, battle.height)
	_draw_shadow(battle.position, 40.0, battle.height)
	if battle.dodge_time > 0.0:
		for i: int in range(1, 4):
			_draw_player(feet - battle.facing * 22.0 * i, Color(color, 0.4 / i))
	if battle.swing_time > 0.0:
		var middle: Vector2 = feet - Vector2(0, 22)
		var turn: float = 0.0 if battle.face > 0.0 else PI
		draw_arc(middle, Battle.ATTACK_REACH - 14.0, turn - 0.8, turn + 0.8, 16, Color(color.lightened(0.5), 0.9), 14.0)
	var body: Color = Color.RED if battle.hurt_time > 0.0 else color
	if battle.heavy_time > 0.0:
		body = body.lerp(Color.WHITE, 0.6)
		feet.x -= battle.face * 8.0
	_draw_player(feet, Color(body, 0.5 if battle.invulnerable_time > 0.0 else 1.0))


func _draw_player(feet: Vector2, color: Color) -> void:
	draw_rect(Rect2(feet - Vector2(18, 44), Vector2(36, 44)), color)
	draw_rect(Rect2(feet + Vector2(battle.face * 9.0 - 4.0, -36), Vector2(8, 8)), Color(0.1, 0.1, 0.12, color.a))


func _draw_popups() -> void:
	for popup: Battle.FloatingText in battle.popups:
		var age: float = 1.0 - popup.time / Battle.POPUP_TIME
		var color: Color = Color.WHITE if popup.affinity < 0 else Rules.COLORS[popup.affinity].lightened(0.3)
		var at: Vector2 = popup.position + Vector2(-10, -56 - 30.0 * age)
		draw_string(ThemeDB.fallback_font, at, popup.text, HORIZONTAL_ALIGNMENT_LEFT, -1, 20, Color(color, 1.0 - age * age))


func _draw_enemy(enemy: Battle.Enemy) -> void:
	var size: Vector2 = Vector2(60, 72) if enemy.kind == Battle.Kind.BRUTE else Vector2(32, 40)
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
		var left: float = enemy.windup_time / Battle.ENEMY_WINDUP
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


func _draw_hud() -> void:
	for i: int in battle.team.size():
		var box: Rect2 = Rect2(20 + i * 160, 14, 150, 46)
		var affinity: int = battle.team[i]
		draw_rect(box, Color(Rules.COLORS[affinity], 0.3 if i == battle.active else 0.1))
		if i != battle.active and battle.health[i] > 0.0:
			# This bar fills up until you can swap again.
			var ready: float = 1.0 - battle.swap_wait / Battle.SWAP_COOLDOWN
			draw_rect(Rect2(box.position + Vector2(0, 43), Vector2(150.0 * ready, 3)), Color(1, 1, 1, 0.5))
		if i == battle.active:
			draw_rect(box, Rules.COLORS[affinity], false, 2.0)
		_text(box.position + Vector2(8, 20), "%d  %s" % [i + 1, Rules.NAMES[affinity]])
		var width: float = 134.0 * battle.health[i] / Battle.MAX_HEALTH
		draw_rect(Rect2(box.position + Vector2(8, 30), Vector2(width, 8)), Rules.COLORS[affinity])

	_text(Vector2(820, 32), "Intro" if battle.intro else "Gang %d of %d" % [battle.gang, Battle.GANGS.size()])
	_text(Vector2(820, 56), "Coins: %d" % battle.coins)
	_text(Vector2(20, 530), "Move: WASD   Attack: J   Heavy: K   Jump: Space   Dodge: L / Shift   Swap: 1-4   Restart: R   Other stage: Enter", 16)
	if battle.can_go_on() and not battle.intro and Time.get_ticks_msec() % 800 < 500:
		_text(Vector2(850, 200), "GO >", 36)
	if battle.combo_message_time > 0.0:
		_text(Vector2(420, 92), battle.last_combo + "!", 28)
	if battle.lesson == Battle.Lesson.ATTACK:
		_text(Vector2(270, 130), "Get close and hold J to attack", 22)
	elif battle.lesson == Battle.Lesson.DODGE:
		_text(Vector2(215, 130), "When the yellow circle closes, press L or Shift to dodge", 22)
	if battle.cleared:
		_text(Vector2(250, 130), "Cleared! Press Enter for the full team." if battle.intro else "Stage clear! You got %d coins." % battle.coins, 26)
	if battle.is_over():
		_text(Vector2(340, 280), "Team down. Press R.", 32)


func _text(at: Vector2, text: String, size: int = 18) -> void:
	draw_string(ThemeDB.fallback_font, at, text, HORIZONTAL_ALIGNMENT_LEFT, -1, size)
