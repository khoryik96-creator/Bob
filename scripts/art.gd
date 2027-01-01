extends RefCounted
## Draws everybody who has a picture. The rest are still coloured squares. Who has one is in cast.gd.

const Cast = preload("res://scripts/cast.gd")

const FILE: String = "res://art/%s.png"
## How many frames somebody still counts as walking after the last step.
const STEP_FRAMES: int = 8

static var _loaded: Dictionary = {}
## Where everybody was last seen, when they last moved, and how far they have come.
static var _seen: Dictionary = {}


## Reads the file itself, so that nobody has to import it first. The exported game only has the imported one.
## Null if there is no such file.
static func texture(path: String) -> Texture2D:
	if not _loaded.has(path):
		_loaded[path] = null
		if FileAccess.file_exists(path):
			var image: Image = Image.load_from_file(ProjectSettings.globalize_path(path))
			if image != null:
				image.fix_alpha_edges()
				image.generate_mipmaps()
				_loaded[path] = ImageTexture.create_from_image(image)
		elif ResourceLoader.exists(path):
			_loaded[path] = load(path)
	return _loaded[path]


## How far they have walked, in any direction, or -1 while they stand still.
static func walked(who: RefCounted, at: Vector2) -> float:
	var id: int = who.get_instance_id()
	var now: int = Engine.get_process_frames()
	if _seen.size() > 300:
		_seen.clear()
	var last: Array = _seen.get(id, [at, -STEP_FRAMES, 0.0])
	if last[0] != at:
		last = [at, now, float(last[2]) + at.distance_to(last[0])]
	_seen[id] = last
	return float(last[2]) if now - int(last[1]) < STEP_FRAMES else -1.0


## Stands at "feet". A positive lean is forwards, and half a turn is upside down.
## "distance" is how far they have walked, or less than 0 while standing still.
static func draw(
	on: Node2D, id: String, feet: Vector2, height: float, face: float,
	color: Color = Color.WHITE, lean: float = 0.0, distance: float = -1.0, is_buried: bool = false
) -> void:
	var info: Dictionary = Cast.PICTURES[id]
	var picture: Texture2D = texture(FILE % info["file"])
	if picture == null:
		return
	var steps: int = int(info.get("steps", 0))
	var frame: int = 0
	if distance >= 0.0 and steps > 0:
		frame = 1 + int(distance / 16.0) % steps
	elif distance >= 0.0:
		# Only one picture: rocking from side to side will have to do.
		lean += sin(distance * 0.09) * 0.09
		feet.y -= absf(sin(distance * 0.09)) * height * 0.04
	var wide: float = height * picture.get_width() / (steps + 1) / picture.get_height()
	# Head first in the ground, only the legs stick out.
	var top: float = 0.55 if is_buried else 0.0
	var half: Vector2 = Vector2(wide, height * (1.0 - top)) * 0.5
	var turn: float = (PI if is_buried else 0.0) + lean * face
	var corners: PackedVector2Array = PackedVector2Array()
	var lowest: float = -INF
	for corner: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]:
		corners.append((corner * half).rotated(turn))
		lowest = maxf(lowest, corners[-1].y)
	# However far they lean, something touches the ground.
	for i: int in 4:
		corners[i] += feet - Vector2(0, lowest)
	var left: float = float(frame) / (steps + 1)
	var right: float = float(frame + 1) / (steps + 1)
	if face * float(info.get("faces", 1.0)) < 0.0:
		var other: float = left
		left = right
		right = other
	var parts: PackedVector2Array = [Vector2(left, top), Vector2(right, top), Vector2(right, 1), Vector2(left, 1)]
	on.draw_colored_polygon(corners, color, parts, picture)


static func draw_oval(on: Node2D, at: Vector2, size: Vector2, color: Color, line: float = 0.0) -> void:
	var points: PackedVector2Array = PackedVector2Array()
	for i: int in 25 if line > 0.0 else 24:
		points.append(at + Vector2.from_angle(TAU * i / 24.0) * size * 0.5)
	if line > 0.0:
		on.draw_polyline(points, color, line)
	else:
		on.draw_colored_polygon(points, color)
