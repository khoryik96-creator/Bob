extends Node2D
## Input and placeholder drawing: every character is a coloured square for now.

const Battle = preload("res://scripts/battle.gd")
const Rules = preload("res://scripts/combat_rules.gd")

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
	if _down(KEY_J, KEY_SPACE):
		battle.attack()
	if battle.windups_started > warnings_played:
		warnings_played = battle.windups_started
		warning.play()
	queue_redraw()


func _unhandled_input(event: InputEvent) -> void:
	var key: InputEventKey = event as InputEventKey
	if key == null or not key.pressed or key.echo:
		return
	if key.physical_keycode >= KEY_1 and key.physical_keycode <= KEY_4:
		battle.swap(key.physical_keycode - KEY_1)
	elif key.physical_keycode == KEY_K or key.physical_keycode == KEY_SHIFT:
		battle.dodge(_move_input())
	elif key.physical_keycode == KEY_R:
		battle = _new_battle(battle.intro)
	elif key.physical_keycode == KEY_ENTER:
		battle = _new_battle(not battle.intro)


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
	return Vector2(
		float(_down(KEY_D, KEY_RIGHT)) - float(_down(KEY_A, KEY_LEFT)),
		float(_down(KEY_S, KEY_DOWN)) - float(_down(KEY_W, KEY_UP))
	)


func _down(first: Key, second: Key) -> bool:
	return Input.is_physical_key_pressed(first) or Input.is_physical_key_pressed(second)


func _draw() -> void:
	draw_rect(Rect2(0, 0, 960, 540), Color(0.09, 0.09, 0.12))
	draw_rect(Battle.ARENA.grow(20), Color(0.14, 0.14, 0.18))
	for enemy: Battle.Enemy in battle.enemies:
		_draw_enemy(enemy)

	var color: Color = Rules.COLORS[battle.team[battle.active]]
	var swinging: bool = battle.swing_time > 0.0
	if swinging:
		draw_circle(battle.position, Battle.ATTACK_RANGE, Color(color, 0.15))
	draw_arc(battle.position, Battle.ATTACK_RANGE, 0.0, TAU, 48, Color(color, 0.9 if swinging else 0.35), 2.0)
	if battle.dodge_time > 0.0:
		for i: int in range(1, 4):
			_draw_player(battle.position - battle.facing * 22.0 * i, Color(color, 0.4 / i))
	if battle.hurt_time > 0.0:
		color = Color.RED
	_draw_player(battle.position, Color(color, 0.5 if battle.invulnerable_time > 0.0 else 1.0))
	_draw_popups()
	_draw_hud()


func _draw_player(at: Vector2, color: Color) -> void:
	draw_rect(Rect2(at - Vector2(16, 16), Vector2(32, 32)), color)


func _draw_popups() -> void:
	for popup: Battle.FloatingText in battle.popups:
		var age: float = 1.0 - popup.time / Battle.POPUP_TIME
		var color: Color = Color.WHITE if popup.affinity < 0 else Rules.COLORS[popup.affinity].lightened(0.3)
		var at: Vector2 = popup.position + Vector2(-10, -24 - 30.0 * age)
		draw_string(ThemeDB.fallback_font, at, popup.text, HORIZONTAL_ALIGNMENT_LEFT, -1, 20, Color(color, 1.0 - age * age))


func _draw_enemy(enemy: Battle.Enemy) -> void:
	if enemy.waiting:
		draw_rect(Rect2(enemy.position + Vector2(-14, 6), Vector2(28, 8)), Color(0.55, 0.25, 0.35, 0.6))
		return
	var body: Rect2 = Rect2(enemy.position - Vector2(14, 14), Vector2(28, 28))
	var fill: Color = Color(0.6, 0.8, 1.0) if enemy.frozen_time > 0.0 else Color(0.55, 0.25, 0.35)
	if enemy.windup_time > 0.0:
		# The warning circle closes in and the body heats up until the enemy lunges.
		var left: float = enemy.windup_time / Battle.ENEMY_WINDUP
		fill = fill.lerp(Color(1.0, 0.8, 0.2), 1.0 - left)
		draw_arc(enemy.position, 18.0 + 30.0 * left, 0.0, TAU, 32, Color(1.0, 0.8, 0.2), 3.0)
	elif enemy.lunge_time > 0.0:
		fill = Color(1.0, 0.3, 0.15)
	if enemy.flash_time > 0.0:
		fill = Color.WHITE
	draw_rect(body, fill)
	if enemy.mark_time > 0.0 and enemy.mark >= 0:
		draw_rect(body.grow(4), Rules.COLORS[enemy.mark], false, 3.0)
	var width: float = 28.0 * clampf(enemy.health / enemy.max_health, 0.0, 1.0)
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

	_text(Vector2(820, 40), "Intro" if battle.intro else "Room %d" % battle.room)
	_text(Vector2(20, 528), "Move: WASD / arrows   Attack: J / Space   Dodge: K / Shift   Swap: 1-4   Restart: R   Other fight: Enter")
	if battle.combo_message_time > 0.0:
		_text(Vector2(420, 92), battle.last_combo + "!", 28)
	if battle.lesson == Battle.Lesson.ATTACK:
		_text(Vector2(270, 130), "Get close and hold J or Space to attack", 22)
	elif battle.lesson == Battle.Lesson.DODGE:
		_text(Vector2(215, 130), "When the yellow circle closes, press K or Shift to dodge", 22)
	if battle.cleared:
		_text(Vector2(250, 130), "Cleared! Press Enter for the full team.", 26)
	if battle.is_over():
		_text(Vector2(340, 280), "Team down. Press R.", 32)


func _text(at: Vector2, text: String, size: int = 18) -> void:
	draw_string(ThemeDB.fallback_font, at, text, HORIZONTAL_ALIGNMENT_LEFT, -1, size)
