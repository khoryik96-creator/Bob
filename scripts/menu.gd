extends RefCounted
## The map, the shop and the team page, as plain data.

const Creatures = preload("res://scripts/creatures.gd")
const Levels = preload("res://scripts/levels.gd")
const Progress = preload("res://scripts/progress.gd")

enum Page { MAP, SHOP, TEAM }

## Under the levels of every chapter.
const PLACES: Array[Dictionary] = [
	{"id": "bakery", "name": "The Bakery", "text": "Visit everybody who works for you", "needs": Levels.FIRST, "tiers": false, "fights": []},
	{"id": "arena", "name": "The Arena", "text": "Fight your friends", "needs": Levels.FIRST, "tiers": false, "fights": []},
	{"id": "shop", "name": "The Shop", "text": "Spend your crowns on charms", "needs": Levels.FIRST, "tiers": false, "fights": []},
	{"id": "team", "name": "The Team", "text": "Pick four, and train them", "needs": Levels.FIRST, "tiers": false, "fights": []},
]

var progress: Progress
var page: Page = Page.MAP
var chapter: int = 0
var selected: int = 0
var tier: int = 0
var message: String = ""
var _stick_was_pushed: bool = true


func _init(new_progress: Progress) -> void:
	progress = new_progress


func levels() -> Array[Dictionary]:
	return Levels.rows(chapter) + PLACES


func rows() -> int:
	match page:
		Page.SHOP:
			return Progress.CHARMS.size()
		Page.TEAM:
			return progress.creatures.size()
	return levels().size()


func is_open(level: Dictionary) -> bool:
	return level["needs"] == "" or progress.beaten.has(level["needs"])


func charm() -> String:
	return Progress.CHARMS.keys()[selected]


func creature() -> String:
	return progress.creatures[selected]


## Goes to the first scene that hasn't been seen yet.
func find_next() -> void:
	page = Page.MAP
	tier = 0
	for i: int in Levels.CHAPTERS.size():
		var found: Array[Dictionary] = Levels.rows(i)
		for row: int in found.size():
			if Levels.is_scene(found[row]["id"]) and not progress.beaten.has(found[row]["id"]):
				chapter = i
				selected = row
				return


## One push of the stick or an arrow key moves one step.
func steer(move: Vector2) -> void:
	var pushed: bool = move.length() > 0.5
	if pushed and not _stick_was_pushed:
		message = ""
		if absf(move.y) >= absf(move.x):
			selected = posmod(selected + int(signf(move.y)), rows())
			tier = 0
		elif page == Page.MAP:
			chapter = posmod(chapter + int(signf(move.x)), Levels.CHAPTERS.size())
			selected = 0
			tier = 0
	_stick_was_pushed = pushed


## Returns the id of the level to start, or "".
func press() -> String:
	match page:
		Page.SHOP:
			_buy()
			return ""
		Page.TEAM:
			_pick()
			return ""
	var level: Dictionary = levels()[selected]
	if not is_open(level):
		message = "Not yet. Finish the story up to here first."
		return ""
	if level["id"] == "shop" or level["id"] == "team":
		page = Page.SHOP if level["id"] == "shop" else Page.TEAM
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


func _pick() -> void:
	var name: String = Creatures.info(creature())["name"]
	if progress.pick(creature()):
		message = "%s is in the team." % name if progress.team.has(creature()) else "%s is having a rest." % name
	elif progress.team.has(creature()):
		message = "Somebody has to fight."
	else:
		message = "The team is full. Give somebody a rest first."


## The other button: the difficulty on the map, wearing in the shop, and training on the team page.
func other() -> void:
	match page:
		Page.MAP:
			_change_tier()
		Page.SHOP:
			wear()
		Page.TEAM:
			_train()


func _change_tier() -> void:
	var level: Dictionary = levels()[selected]
	if not level["tiers"] or not is_open(level):
		return
	var wanted: int = (tier + 1) % Progress.TIER_NAMES.size()
	if progress.is_open(wanted, level["id"]):
		tier = wanted
		message = ""
	else:
		message = "Beat %s first." % Progress.TIER_NAMES[tier]
		tier = 0


func _train() -> void:
	var name: String = Creatures.info(creature())["name"]
	var cost: int = progress.train_price(creature())
	if progress.train(creature()):
		message = "%s is level %d now." % [name, progress.level_of(creature())]
	elif cost == 0:
		message = "%s can’t get any better." % name
	else:
		message = "You need %d more crowns." % (cost - progress.crowns)


## In the shop: put a charm on, or take it off.
func wear() -> void:
	if not progress.owned.has(charm()):
		message = "You don’t own that yet."
	elif not progress.wear(charm()):
		message = "You can only wear %d. Take one off first." % Progress.MAX_WORN
	else:
		message = "On." if progress.worn.has(charm()) else "Off."


func back() -> void:
	if page != Page.MAP:
		var place: String = "shop" if page == Page.SHOP else "team"
		page = Page.MAP
		for i: int in levels().size():
			if levels()[i]["id"] == place:
				selected = i
		message = ""
