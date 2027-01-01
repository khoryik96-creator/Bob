extends RefCounted
## The map and the shop, as plain data.

const Progress = preload("res://scripts/progress.gd")

enum Page { MAP, SHOP }

## "needs" is the level that has to be finished first.
const LEVELS: Array[Dictionary] = [
	{"id": "scene1", "name": "The Bridge", "text": "The story", "needs": "", "tiers": false},
	{"id": "street", "name": "The Street", "text": "Five gangs", "needs": "scene1", "tiers": true},
	{"id": "boss", "name": "The Big One", "text": "A boss. Always drops a charm", "needs": "street", "tiers": true},
	{"id": "arena", "name": "The Arena", "text": "Fight your friends. First to three", "needs": "scene1", "tiers": false},
	{"id": "shop", "name": "The Shop", "text": "Spend your crowns", "needs": "scene1", "tiers": false},
]

var progress: Progress
var page: Page = Page.MAP
var selected: int = 0
var tier: int = 0
var message: String = ""
var _stick_was_pushed: bool = true


func _init(new_progress: Progress) -> void:
	progress = new_progress


func rows() -> int:
	return LEVELS.size() if page == Page.MAP else Progress.CHARMS.size()


func is_open(level: Dictionary) -> bool:
	return level["needs"] == "" or progress.beaten.has(level["needs"])


func charm() -> String:
	return Progress.CHARMS.keys()[selected]


## One push of the stick or an arrow key moves one step.
func steer(move: Vector2) -> void:
	var pushed: bool = move.length() > 0.5
	if pushed and not _stick_was_pushed:
		if absf(move.y) >= absf(move.x):
			selected = posmod(selected + int(signf(move.y)), rows())
			tier = 0
			message = ""
		elif page == Page.MAP and LEVELS[selected]["tiers"]:
			_change_tier(int(signf(move.x)))
	_stick_was_pushed = pushed


func _change_tier(step: int) -> void:
	var wanted: int = clampi(tier + step, 0, Progress.TIER_NAMES.size() - 1)
	if progress.is_open(wanted, LEVELS[selected]["id"]):
		tier = wanted
		message = ""
	else:
		message = "Beat %s first." % Progress.TIER_NAMES[tier]


## Returns the id of the level to start, or "".
func press() -> String:
	if page == Page.SHOP:
		_buy()
		return ""
	var level: Dictionary = LEVELS[selected]
	if not is_open(level):
		message = "Not yet. Finish the one before it first."
		return ""
	if level["id"] == "shop":
		page = Page.SHOP
		selected = 0
		message = ""
		return ""
	return level["id"]


func _buy() -> void:
	var id: String = charm()
	var cost: int = progress.price(id)
	if progress.buy(id):
		message = "Sold! %s, level %d." % [Progress.CHARMS[id]["name"], progress.owned[id]]
	elif int(progress.owned.get(id, 0)) >= Progress.MAX_LEVEL:
		message = "It can’t get any better."
	elif cost == 0:
		message = "Not for sale. Ask a boss."
	else:
		message = "You need %d more crowns." % (cost - progress.crowns)


## In the shop: put a charm on, or take it off.
func wear() -> void:
	if page != Page.SHOP:
		return
	if not progress.owned.has(charm()):
		message = "You don’t own that yet."
	elif not progress.wear(charm()):
		message = "You can only wear %d. Take one off first." % Progress.MAX_WORN
	else:
		message = "On." if progress.worn.has(charm()) else "Off."


func back() -> void:
	if page == Page.SHOP:
		page = Page.MAP
		selected = LEVELS.size() - 1
		message = ""
