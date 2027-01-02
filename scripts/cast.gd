extends RefCounted
## Everybody in the story: colour and size. Anybody who isn't listed gets a colour of their own.

const PEOPLE: Dictionary = {
	"CINNABAR": ["#ffb02e", 36, 44], "BISCUIT": ["#8a5a3c", 29, 33], "MOCHI": ["#e9e2d0", 38, 32],
	"KIKI": ["#63c06b", 22, 22], "DUMPLING": ["#f4f4f0", 44, 52], "AH_FOOK": ["#c8452f", 24, 34],
	"BASIL": ["#8f7a55", 26, 20], "PIP": ["#3a4a66", 24, 28], "OTIS": ["#7b5f4a", 30, 30],
	"MABEL": ["#ffffff", 22, 24], "JUNIPER": ["#b98a58", 50, 66],
	"ALDRIC": ["#e8ecf5", 40, 56], "YOUNG_ALDRIC": ["#f5f8ff", 36, 52], "CORVIN": ["#26242e", 36, 54],
	"GREAT_VOW": ["#aeb8d0", 150, 220], "LAST_VOW": ["#dfe6ff", 170, 240], "THE_VOWS": ["#cfd6e6", 60, 80],
	"ALL_THE_VOWS": ["#cfd6e6", 125, 175], "VOW": ["#cfd6e6", 34, 46], "SILVER_CINNABAR": ["#d9dde6", 36, 44], "CINNABAR_DISGUISE": ["#ffb02e", 36, 44],
	"MAYOR": ["#5f7f8f", 40, 50], "NIB": ["#d98f5f", 24, 32], "MARTA": ["#c96f8a", 34, 46], "TOBIN": ["#9a8f7a", 30, 42],
	"MRS_PIKE": ["#7a5f9a", 38, 50], "CLERK": ["#7c9a92", 34, 46], "WINNIE": ["#b06f4f", 32, 48],
	"AMBROSE": ["#e0d6c0", 22, 52], "MAG": ["#8a6f4f", 38, 48], "PELL": ["#4f5f4f", 34, 50],
	"DOT": ["#a5683f", 24, 32], "LOFTUS": ["#3f4f6f", 36, 70], "PERCIVAL": ["#c8d0e0", 26, 36],
	"HESTER": ["#8f8fa5", 30, 42], "CRUMB": ["#f0f0f0", 44, 50], "JAILER": ["#5a5a5a", 38, 50],
	"STERLING": ["#2f4f3f", 36, 54], "OLD_LADY": ["#b58fb5", 28, 40], "FUSS": ["#d9a0a0", 60, 54],
	"OLD_WOMAN": ["#a0a5c0", 28, 40], "SOLDIER": ["#9a4f4f", 34, 50], "TALLOW": ["#d0b58f", 28, 40],
	"NELL": ["#cf7f9f", 22, 30], "WALTER": ["#7f9f7f", 32, 48], "HERALD": ["#c0504f", 34, 50],
	"GOOSE": ["#f4f4f0", 44, 52], "HEDGEHOG": ["#8f7a55", 26, 20], "MAGPIE": ["#3a4a66", 24, 28],
	"OTTER": ["#7b5f4a", 30, 30], "RABBIT": ["#ffffff", 22, 24], "DEER": ["#b98a58", 50, 66],
}

## Everybody is drawn this much bigger than it says above. Only giants are big enough already.
const ZOOM: float = 2.0
const GIANT: float = 100.0
## Who has a picture, in art/. The first frame is for standing, and the steps come after it.
const PICTURES: Dictionary = {
	"BISCUIT": {"file": "biscuit", "steps": 6},
	"CINNABAR": {"file": "cinnabar"},
	"CINNABAR_DISGUISE": {"file": "cinnabar_disguise"},
	"MOCHI": {"file": "mochi"},
	"SILVER_CINNABAR": {"file": "silver_cinnabar"},
	"KNIGHT": {"file": "knight", "faces": -1.0},
}
## Other names for the same picture.
const SAME_AS: Dictionary = {
	"PUPPY": "BISCUIT", "VOW": "KNIGHT", "THE_VOWS": "KNIGHT", "ALL_THE_VOWS": "KNIGHT", "GREAT_VOW": "KNIGHT", "LAST_VOW": "KNIGHT",
}


## The picture for this name, or "" for a coloured square.
static func picture(name: String) -> String:
	var id: String = name.replace(" ", "_")
	id = SAME_AS.get(id, id)
	return id if PICTURES.has(id) else ""


static func zoomed(size_before: Vector2) -> Vector2:
	return size_before * (1.0 if size_before.y >= GIANT else ZOOM)


static func color(id: String) -> Color:
	if PEOPLE.has(id):
		return Color.from_string(PEOPLE[id][0], Color.MAGENTA)
	return Color.from_hsv(float(absi(hash(id)) % 100) / 100.0, 0.35, 0.7)


static func size(id: String) -> Vector2:
	return Vector2(PEOPLE[id][1], PEOPLE[id][2]) if PEOPLE.has(id) else Vector2(34, 46)
