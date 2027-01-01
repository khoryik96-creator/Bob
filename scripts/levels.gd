extends RefCounted
## What is on the map: every chapter, its scenes in order, and the fights that can be played again.

const CHAPTERS: Array[Dictionary] = [
	{"name": "Lower Wick", "scenes": ["The Bridge", "The Offering", "Free From What?"], "street": "lower_wick", "boss": ["free1", "free2"]},
	{"name": "Saltmere", "scenes": ["Twice a Day", "Everything the Water Touches", "You Missed One"], "street": "saltmere", "boss": ["together1", "together2"]},
	{"name": "Long Table", "scenes": ["Nobody Eats", "Right Outside", "Somebody Sits Down", "Too Late"], "street": "long_table", "boss": ["seat1", "seat2"]},
	{"name": "Deepwell", "scenes": ["How Deep Is It?", "Near the Edge", "Please Hold"], "street": "deepwell", "boss": ["help1", "help2"]},
	{"name": "Saint Orrin’s", "scenes": ["The War of Saint Orrin’s", "Moths", "The Better Death"], "street": "saint_orrins", "boss": ["mirror1", "mirror2"]},
	{"name": "Harrowfield", "scenes": ["Tomato Day", "Not That One", "Who Did This"], "street": "harrowfield", "boss": ["blame1", "blame2"]},
	{"name": "Goldmere", "scenes": ["The Vault’s Empty", "The Other Bank", "Goodbye, Susan"], "street": "goldmere", "boss": ["coins"]},
	{"name": "Redgate", "scenes": ["Perfectly Safe", "The Question", "Sit", "The One He Kept", "One Minute"], "street": "redgate", "boss": ["hug1", "hug2"]},
	{"name": "Candlewick", "scenes": ["Firewood", "Sir Aldric Returns", "The Hug", "One Crown Each"], "street": "candlewick", "boss": ["chase"]},
	{"name": "The Capital", "scenes": ["Under Arrest", "Louder", "The Bill", "The Truth About You", "Long Live Cinnabar"], "street": "", "boss": ["truth"]},
]
const BOSS_NAMES: Array[String] = [
	"Free From What?", "All Together Now", "This Seat Is Saved", "Please Hold", "The Silver Cinnabar",
	"Who Did This?", "Every Coin", "Too Tight", "He’s Back", "The Last Vow",
]
const SCENE_FILE: String = "res://story/%s.txt"
const FIRST: String = "1_1"


static func scene_id(chapter: int, number: int) -> String:
	return "%d_%d" % [chapter + 1, number + 1]


## The rows on the map for one chapter. "needs" has to be finished first.
static func rows(chapter: int) -> Array[Dictionary]:
	var found: Array[Dictionary] = []
	var info: Dictionary = CHAPTERS[chapter]
	var before: String = ""
	if chapter > 0:
		before = scene_id(chapter - 1, CHAPTERS[chapter - 1]["scenes"].size() - 1)
	for i: int in info["scenes"].size():
		var id: String = scene_id(chapter, i)
		found.append({"id": id, "name": info["scenes"][i], "text": "Scene %d" % (i + 1), "needs": before, "tiers": false, "fights": []})
		before = id
	if info["street"] != "":
		found.append({
			"id": "street_%d" % (chapter + 1), "name": "The Streets", "text": "Farm crowns",
			"needs": before, "tiers": true, "fights": [info["street"]],
		})
	found.append({
		"id": "boss_%d" % (chapter + 1), "name": BOSS_NAMES[chapter], "text": "Boss. Always drops a charm",
		"needs": before, "tiers": true, "fights": info["boss"],
	})
	return found


static func row(id: String) -> Dictionary:
	for chapter: int in CHAPTERS.size():
		for found: Dictionary in rows(chapter):
			if found["id"] == id:
				return found
	return {}


static func last_scene() -> String:
	return scene_id(CHAPTERS.size() - 1, CHAPTERS[-1]["scenes"].size() - 1)


static func is_scene(id: String) -> bool:
	return id.get_slice("_", 0).is_valid_int()


## The scene after this one in the same chapter, or "".
static func next_scene(id: String) -> String:
	var chapter: int = int(id.get_slice("_", 0)) - 1
	var number: int = int(id.get_slice("_", 1))
	return scene_id(chapter, number) if number < CHAPTERS[chapter]["scenes"].size() else ""
