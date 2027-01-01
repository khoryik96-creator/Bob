extends Node
## Placeholder sounds, made from simple tones and noise when they are first needed.

const RATE: int = 22050
## Silly, short, and always the same. Notes are in steps above middle C, with a length in seconds.
const TUNE: Array[Array] = [[7, 0.12], [7, 0.12], [7, 0.12], [12, 0.3], [7, 0.14], [12, 0.14], [16, 0.5]]

var _made: Dictionary = {}


func play(sound: String) -> void:
	if not is_inside_tree():
		return
	if not _made.has(sound):
		var player: AudioStreamPlayer = AudioStreamPlayer.new()
		player.stream = _stream(_samples(sound))
		player.max_polyphony = 4
		player.volume_db = -13.0
		add_child(player)
		_made[sound] = player
	_made[sound].play()


func _samples(sound: String) -> PackedFloat32Array:
	match sound:
		"warning":
			return _slide(220.0, 660.0, 0.45)
		"hit":
			return _noise(0.07, 0.5)
		"crash":
			return _noise(0.7, 0.9)
		"clank":
			return _mix(_slide(900.0, 700.0, 0.18), _noise(0.12, 0.3))
		"coin":
			return _slide(1300.0, 1300.0, 0.05) + _slide(1900.0, 1900.0, 0.12)
		"swap":
			return _slide(500.0, 800.0, 0.08)
		"jump":
			return _slide(260.0, 520.0, 0.1)
		"trick":
			return _slide(520.0, 520.0, 0.08) + _slide(780.0, 780.0, 0.08) + _slide(1040.0, 1040.0, 0.2)
		"fall":
			return _slide(900.0, 120.0, 1.1) + _noise(0.4, 0.6)
		"note":
			return _slide(1046.0, 1046.0, 2.2)
		"bark":
			return _slide(420.0, 240.0, 0.1) + _slide(0.0, 0.0, 0.07) + _slide(460.0, 250.0, 0.12)
		"howl":
			return _slide(300.0, 560.0, 0.9) + _slide(560.0, 520.0, 1.2) + _slide(520.0, 260.0, 1.0)
		"tune":
			var tune: PackedFloat32Array = PackedFloat32Array()
			for note: Array in TUNE:
				tune.append_array(_trumpet(262.0 * pow(2.0, note[0] / 12.0), note[1]))
			return tune
	return _slide(600.0, 600.0, 0.04)


func _slide(from: float, to: float, time: float) -> PackedFloat32Array:
	var found: PackedFloat32Array = PackedFloat32Array()
	var count: int = int(RATE * time)
	found.resize(count)
	var phase: float = 0.0
	for i: int in count:
		var part: float = float(i) / count
		phase += TAU * lerpf(from, to, part) / RATE
		found[i] = sin(phase) * _fade(part) * 0.6
	return found


## Square-ish, so that it sounds like a toy trumpet.
func _trumpet(pitch: float, time: float) -> PackedFloat32Array:
	var found: PackedFloat32Array = PackedFloat32Array()
	var count: int = int(RATE * time)
	found.resize(count)
	for i: int in count:
		var phase: float = TAU * pitch * i / RATE
		found[i] = (sin(phase) + sin(phase * 2.0) * 0.5 + sin(phase * 3.0) * 0.35) * _fade(float(i) / count) * 0.35
	return found


func _noise(time: float, loud: float) -> PackedFloat32Array:
	var found: PackedFloat32Array = PackedFloat32Array()
	var count: int = int(RATE * time)
	found.resize(count)
	var last: float = 0.0
	for i: int in count:
		last = lerpf(last, randf_range(-1.0, 1.0), 0.35)
		found[i] = last * loud * pow(1.0 - float(i) / count, 2.0)
	return found


func _mix(one: PackedFloat32Array, two: PackedFloat32Array) -> PackedFloat32Array:
	for i: int in mini(one.size(), two.size()):
		one[i] += two[i]
	return one


func _fade(part: float) -> float:
	return minf(1.0, minf(part, 1.0 - part) * 20.0)


func _stream(samples: PackedFloat32Array) -> AudioStreamWAV:
	var data: PackedByteArray = PackedByteArray()
	data.resize(samples.size() * 2)
	for i: int in samples.size():
		data.encode_s16(i * 2, int(clampf(samples[i], -1.0, 1.0) * 30000.0))
	var stream: AudioStreamWAV = AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = RATE
	stream.data = data
	return stream
