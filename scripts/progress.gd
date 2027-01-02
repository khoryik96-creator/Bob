extends RefCounted
## What the player keeps between fights: crowns, charms and finished levels. No nodes, no files.

const Creatures = preload("res://scripts/creatures.gd")
const Goods = preload("res://scripts/goods.gd")
const Levels = preload("res://scripts/levels.gd")

enum Rarity { COMMON, RARE, EPIC, LEGENDARY }

const RARITY_NAMES: Array[String] = ["Common", "Rare", "Epic", "Legendary"]
const RARITY_COLORS: Array[Color] = [
	Color(0.75, 0.78, 0.82), Color(0.4, 0.65, 1.0), Color(0.8, 0.5, 1.0), Color(1.0, 0.75, 0.25),
]
## How often each rarity turns up, for each difficulty.
const DROP_ODDS: Array[Array] = [[70.0, 24.0, 5.0, 1.0], [50.0, 35.0, 12.0, 3.0], [30.0, 40.0, 22.0, 8.0]]
## Zero means the shop never sells it. Those only come from bosses.
const PRICES: Array[int] = [40, 120, 400, 0]
const TIER_NAMES: Array[String] = ["Greedy", "Greedier", "Greediest"]
const TIER_CROWNS: Array[int] = [1, 2, 4]
const MAX_WORN: int = 3
const MAX_TEAM: int = 4
## For seeing a scene for the first time.
const SCENE_CROWNS: int = 25
## What levels were called in older saves.
const OLD_LEVELS: Dictionary = {"scene1": "1_1", "street": "street_1", "boss": "boss_1"}
## How often a boss drops its own charm instead, for each difficulty.
const OWN_ODDS: Array[float] = [0.15, 0.25, 0.4]
const MAX_LEVEL: int = 3
## The bakery: what the till and the pockets hold, and how much faster each level makes somebody work.
const SMALL_TILL: int = 60
const SMALL_POCKETS: int = 3
const WORK_BONUS: float = 0.1
## How many of each material fit, and how many snacks the shelf holds on top of what fits into the pockets.
const SMALL_LARDER: int = 5
const SHELF: int = 3
## Nobody sells the last few eggs.
const KEPT: int = 2
const WORK_STEP: float = 5.0
## Crowns for a charm that can't get any better.
const SPARE_CROWNS: Array[int] = [10, 30, 100, 300]

## What each of them does is in battle.gd, under the name in "does". There is one amount for each level.
const CHARMS: Dictionary = {
	"fork": {
		"name": "Bent Fork", "rarity": Rarity.COMMON, "does": "poke", "amounts": [15.0, 22.0, 30.0],
		"text": "Every eighth hit is a poke in the bottom.", "effect": "They jump, and it hurts: %d damage",
	},
	"cape": {
		"name": "Tea Towel Cape", "rarity": Rarity.COMMON, "does": "landing", "amounts": [10.0, 15.0, 20.0],
		"text": "You land like a hero. The others just land.", "effect": "Jump, and they fall over: %d damage",
	},
	"crust": {
		"name": "Stale Crust", "rarity": Rarity.COMMON, "does": "crust", "amounts": [14.0, 11.0, 8.0],
		"text": "Too hard to eat. Too hard to break.", "effect": "Stops one hit every %d seconds",
	},
	"button": {
		"name": "Shirt Button", "rarity": Rarity.RARE, "does": "bonk", "amounts": [10.0, 8.0, 6.0],
		"text": "Two of them think it’s a crown. Bonk.", "effect": "They bump heads every %d seconds",
	},
	"umbrella": {
		"name": "Guard’s Umbrella", "rarity": Rarity.RARE, "does": "umbrella", "amounts": [6.0, 5.0, 4.0],
		"text": "If it falls on you, it lands on somebody else.", "effect": "Opens again after %d seconds",
	},
	"ropes": {
		"name": "Two Equal Ropes", "rarity": Rarity.EPIC, "does": "tied", "amounts": [0.3, 0.45, 0.6],
		"text": "They’re tied together. Hit one, hurt two.", "effect": "The other one feels %d%% of it",
	},
	"teacup": {
		"name": "Bottomless Teacup", "rarity": Rarity.LEGENDARY, "does": "spill", "amounts": [12.0, 18.0, 24.0],
		"text": "It’s never empty, so it spills. They slip.", "effect": "Dodge to spill some: %d damage",
	},
	"crown": {
		"name": "Somebody Else’s Crown", "rarity": Rarity.LEGENDARY, "does": "tax", "amounts": [2.0, 3.0, 4.0],
		"text": "Everybody bows first. Then come the taxes.", "effect": "Extra crowns when one falls: %d",
	},
	# One for each chapter. Only that boss has it.
	"shovel": {
		"name": "The Mayor’s Shovel", "rarity": Rarity.EPIC, "does": "plant", "amounts": [2.0, 3.0, 4.0], "chapter": 1,
		"text": "Heavy attacks plant them. Head first.", "effect": "They’re stuck for %d seconds",
	},
	"hat": {
		"name": "Harbour Master’s Hat", "rarity": Rarity.EPIC, "does": "fine", "amounts": [1.0, 2.0, 3.0], "chapter": 2,
		"text": "Hitting you isn’t free.", "effect": "Crowns they owe you for each hit: %d",
	},
	"spoon": {
		"name": "Silver Spoon", "rarity": Rarity.EPIC, "does": "soup", "amounts": [6.0, 5.0, 4.0], "chapter": 3,
		"text": "They all bring soup. Nobody knows why.", "effect": "One in %d leaves food behind",
	},
	"sandwich": {
		"name": "Half a Sandwich", "rarity": Rarity.EPIC, "does": "lunch", "amounts": [20.0, 15.0, 10.0], "chapter": 4,
		"text": "Somebody takes it, and goes home.", "effect": "One of them leaves every %d seconds",
	},
	"tall_hat": {
		"name": "A Very Tall Hat", "rarity": Rarity.EPIC, "does": "decoy", "amounts": [0.2, 0.3, 0.4], "chapter": 5,
		"text": "They’re aiming for the hat.", "effect": "%d%% of their attacks miss you",
	},
	"tomato": {
		"name": "The Last Tomato", "rarity": Rarity.EPIC, "does": "tomato", "amounts": [6.0, 5.0, 4.0], "chapter": 6,
		"text": "It’s never the last one.", "effect": "Hits whoever is biggest every %d seconds",
	},
	"susan": {
		"name": "Susan", "rarity": Rarity.LEGENDARY, "does": "susan", "amounts": [10.0, 8.0, 6.0], "chapter": 7,
		"text": "She came back. She brought friends.", "effect": "Rolls right through them every %d seconds",
	},
	"scissors": {
		"name": "Running Scissors", "rarity": Rarity.LEGENDARY, "does": "cut", "amounts": [20.0, 30.0, 40.0], "chapter": 8,
		"text": "I’M ALIVE", "effect": "Dodge through them: %d damage",
	},
	"jumper": {
		"name": "A Very Small Jumper", "rarity": Rarity.LEGENDARY, "does": "bounce", "amounts": [0.3, 0.4, 0.5], "chapter": 9,
		"text": "So soft that they bounce off you.", "effect": "Hits hurt %d%% less",
	},
	"tea": {
		"name": "The Second Cup", "rarity": Rarity.LEGENDARY, "does": "rest", "amounts": [12.0, 18.0, 24.0], "chapter": 10,
		"text": "Still warm. Take your time.", "effect": "Standing still heals %d a second",
	},
}

var crowns: int = 0
## Charm id to level.
var owned: Dictionary = {}
var worn: Array[String] = []
## Level id to the number of difficulties beaten.
var beaten: Dictionary = {}
## Everybody who has joined, and who is in the team.
var creatures: Array[String] = ["BISCUIT"]
var team: Array[String] = ["BISCUIT"]
## Creature to level.
var levels: Dictionary = {}
## 0 for he, and 1 for she.
var pronoun: int = 0
## Everything in the bakery that nobody has collected or used yet, and what everybody is doing right now.
var stock: Dictionary = {}
var jobs: Dictionary = {}
## Snacks in the inventory, and things bought for the bakery, with their level.
var snacks: Dictionary = {}
var things: Dictionary = {}
var seconds: float = 0.0
var fights_lost: int = 0


func is_open(tier: int, level: String) -> bool:
	return tier <= mini(int(beaten.get(level, 0)), TIER_NAMES.size() - 1)


func finish(level: String, tier: int = 0) -> void:
	beaten[level] = maxi(int(beaten.get(level, 0)), tier + 1)
	_join_after_the_end()


func _join_after_the_end() -> void:
	if beaten.has(Levels.last_scene()):
		for id: String in Creatures.AFTER_THE_END:
			join(id)


## Crowns picked up in a fight, after the difficulty. Returns what was added.
func bank(coins: int, tier: int = 0) -> int:
	var earned: int = coins * TIER_CROWNS[tier]
	crowns += earned
	return earned


func join(id: String) -> void:
	if creatures.has(id):
		return
	creatures.append(id)
	if team.size() < MAX_TEAM:
		team.append(id)


## Puts a creature in the team, or takes it out.
func pick(id: String) -> bool:
	if team.has(id):
		if team.size() == 1:
			return false
		team.erase(id)
		return true
	if team.size() >= MAX_TEAM:
		return false
	team.append(id)
	return true


func level_of(id: String) -> int:
	return int(levels.get(id, 1))


func train_price(id: String) -> int:
	return Creatures.train_price(level_of(id))


func train(id: String) -> bool:
	var cost: int = train_price(id)
	if cost <= 0 or crowns < cost:
		return false
	crowns -= cost
	levels[id] = level_of(id) + 1
	return true


## A random charm from a boss. Each chapter's boss has one of its own.
func roll(rng: RandomNumberGenerator, tier: int = 0, chapter: int = 0) -> String:
	if chapter > 0 and rng.randf() < OWN_ODDS[tier]:
		for id: String in CHARMS:
			if CHARMS[id].get("chapter", 0) == chapter:
				return id
	var rarity: int = rng.rand_weighted(PackedFloat32Array(DROP_ODDS[tier]))
	var found: Array = CHARMS.keys().filter(func(id: String) -> bool: return CHARMS[id]["rarity"] == rarity and not CHARMS[id].has("chapter"))
	return found[rng.randi_range(0, found.size() - 1)]


## Gives a charm. A second copy makes it stronger, and spare ones turn into crowns.
func gain(id: String) -> String:
	var name: String = CHARMS[id]["name"]
	var level: int = owned.get(id, 0)
	if level >= MAX_LEVEL:
		var spare: int = SPARE_CROWNS[CHARMS[id]["rarity"]]
		crowns += spare
		return "%s is already at its best. Sold for %d crowns." % [name, spare]
	owned[id] = level + 1
	if level > 0:
		return "%s is now level %d!" % [name, level + 1]
	if worn.size() < MAX_WORN:
		worn.append(id)
	return "New charm: %s!" % name


## What the next level costs, or 0 if it isn't for sale.
func price(id: String) -> int:
	var level: int = owned.get(id, 0)
	return 0 if level >= MAX_LEVEL or CHARMS[id].has("chapter") else PRICES[CHARMS[id]["rarity"]] * (level + 1)


func buy(id: String) -> bool:
	var cost: int = price(id)
	if cost <= 0 or crowns < cost:
		return false
	crowns -= cost
	gain(id)
	return true


## Puts a charm on, or takes it off.
func wear(id: String) -> bool:
	if worn.has(id):
		worn.erase(id)
		return true
	if not owned.has(id) or worn.size() >= MAX_WORN:
		return false
	worn.append(id)
	return true


## At the level it has now, or at the first one if it isn't owned.
func amount(id: String) -> float:
	return CHARMS[id]["amounts"][clampi(int(owned.get(id, 1)), 1, MAX_LEVEL) - 1]


## What the charms that are on do, and how much of it.
func perks() -> Dictionary:
	var all: Dictionary = {}
	for id: String in worn:
		all[CHARMS[id]["does"]] = amount(id)
	return all


## How much of it the bakery can keep.
func room_for(goods: String) -> int:
	if goods == "crowns":
		return thing("till", SMALL_TILL)
	if Goods.MATERIALS.has(goods):
		return thing("larder", SMALL_LARDER)
	return pocket_size() + SHELF


## How many of each snack fit into the inventory. The bakery keeps as many for the player before it sells any.
func pocket_size() -> int:
	return thing("pockets", SMALL_POCKETS)


## What something from the bakery does at the level it has, or the other number if nobody has bought it.
func thing(id: String, without: int = 0) -> int:
	return int(Goods.THINGS[id]["amounts"][int(things[id]) - 1]) if things.has(id) else without


## What the next level costs, or 0 if there is none.
func thing_price(id: String) -> int:
	var level: int = int(things.get(id, 0))
	return 0 if level >= Goods.THINGS[id]["amounts"].size() else int(Goods.THINGS[id]["price"]) * (level + 1)


func has(goods: String) -> int:
	return int(stock.get(goods, 0))


func workers() -> Array[String]:
	var found: Array[String] = [Goods.MARTA]
	found.append_array(creatures)
	return found


## Everybody works while the player is out, and waits for whoever makes what they need.
func work(delta: float) -> void:
	while delta > 0.0:
		# Whoever makes something comes first, and whoever sells it gets what is left.
		for is_selling: bool in [false, true]:
			for id: String in workers():
				var recipes: Array = Goods.WORKERS[id]["recipes"]
				if not recipes.is_empty() and (recipes[0]["makes"] == "crowns") == is_selling:
					_work(id, minf(delta, WORK_STEP))
		delta -= WORK_STEP


func _work(id: String, seconds: float) -> void:
	var recipes: Array = Goods.WORKERS[id]["recipes"]
	if not jobs.has(id):
		var next: int = _next_recipe(id)
		if next < 0:
			return
		for goods: String in recipes[next]["needs"]:
			stock[goods] = has(goods) - int(recipes[next]["needs"][goods])
		jobs[id] = {"recipe": next, "done": 0.0}
	var recipe: Dictionary = recipes[int(jobs[id]["recipe"])]
	jobs[id]["done"] = minf(1.0, float(jobs[id]["done"]) + seconds * work_speed(id, recipe) / (60.0 * float(recipe["minutes"])))
	if float(jobs[id]["done"]) < 1.0:
		return
	var goods: String = _scarcest() if recipe["makes"] == "missing" else str(recipe["makes"])
	# No room: they stand there and hold it.
	if has(goods) >= room_for(goods):
		return
	var amount: int = int(recipe["amount"])
	if goods == "crowns" and not recipe["needs"].is_empty():
		amount = roundi(amount * (1.0 + thing("sign") / 100.0))
	stock[goods] = mini(has(goods) + amount, room_for(goods))
	jobs.erase(id)


## Those in the team only have half as much time for it.
func work_speed(id: String, recipe: Dictionary) -> float:
	var speed: float = 1.0 + WORK_BONUS * (level_of(id) - 1)
	if team.has(id):
		speed *= 0.5
	for other: String in creatures:
		speed *= 1.0 + float(Goods.WORKERS[other].get("helps", 0.0))
	var more: int = 0
	if recipe.get("is_baked", false):
		more = thing("oven")
	elif id == "MOCHI":
		more = thing("bed")
	elif recipe["makes"] == "crowns" and not recipe["needs"].is_empty():
		more = thing("piano")
	return speed * (1.0 + more / 100.0) * (1.0 + thing("statue") / 100.0)


## The first one that they have everything for, or -1.
func _next_recipe(id: String) -> int:
	var recipes: Array = Goods.WORKERS[id]["recipes"]
	for i: int in recipes.size():
		var goods: String = recipes[i]["makes"]
		if goods != "missing" and has(goods) >= room_for(goods) or recipes[i].has("with") and not things.has(recipes[i]["with"]):
			continue
		if _first_missing(recipes[i]) == "":
			return i
	return -1


func _first_missing(recipe: Dictionary) -> String:
	for goods: String in recipe["needs"]:
		var kept: int = 0
		if recipe.get("spare", false):
			kept = pocket_size() if Goods.SNACKS.has(goods) else KEPT
		if has(goods) - kept < int(recipe["needs"][goods]):
			return goods
	return ""


## What Aldric gets.
func _scarcest() -> String:
	var found: String = "wood"
	for goods: String in Goods.MATERIALS:
		if has(goods) < has(found):
			found = goods
	return found


## What this one is making, or would like to.
func recipe_of(id: String) -> Dictionary:
	var recipes: Array = Goods.WORKERS[id]["recipes"]
	if jobs.has(id):
		return recipes[int(jobs[id]["recipe"])]
	var next: int = _next_recipe(id)
	if next >= 0:
		return recipes[next]
	return recipes[0] if not recipes[0].has("with") or things.has(recipes[0]["with"]) else recipes[-1]


## For the bakery: what this one is doing, in a few words.
func status_of(id: String) -> String:
	var recipes: Array = Goods.WORKERS[id]["recipes"]
	if recipes.is_empty():
		return "Everybody is %d%% faster" % roundi(float(Goods.WORKERS[id].get("helps", 0.0)) * 100.0)
	if jobs.has(id):
		var done: int = int(float(jobs[id]["done"]) * 100.0)
		return "No room for it" if done >= 100 else "%d%% done" % done
	var next: int = _next_recipe(id)
	if next >= 0:
		return "Ready to start"
	var recipe: Dictionary = recipe_of(id)
	var missing: String = _first_missing(recipe)
	if missing == "":
		return "No room for more"
	return "Waiting for a spare " + Goods.name_of(missing) if recipe.get("spare", false) else "Waiting for " + Goods.name_of(missing)


func is_till_full() -> bool:
	return has("crowns") >= room_for("crowns")


## There is something on the shelf, whether it fits or not.
func is_shelf_waiting() -> bool:
	return Goods.SNACKS.keys().any(func(id: String) -> bool: return has(id) > 0)


## Takes what is ready and fits. Returns a few words for each.
func collect() -> PackedStringArray:
	var got: PackedStringArray = PackedStringArray()
	if has("crowns") > 0:
		got.append("%d crowns" % has("crowns"))
		crowns += has("crowns")
		stock["crowns"] = 0
	for id: String in Goods.SNACKS:
		var some: int = mini(has(id), pocket_size() - int(snacks.get(id, 0)))
		if some > 0:
			stock[id] = has(id) - some
			snacks[id] = int(snacks.get(id, 0)) + some
			got.append("%d × %s" % [some, Goods.SNACKS[id]["name"]])
	return got


func buy_thing(id: String) -> bool:
	var cost: int = thing_price(id)
	if cost <= 0 or crowns < cost:
		return false
	crowns -= cost
	things[id] = int(things.get(id, 0)) + 1
	return true


## Nobody fights on both sides. If that leaves nobody, somebody else from the bakery helps.
func team_against(id: String) -> Array[String]:
	var others: Array[String] = team.filter(func(one: String) -> bool: return one != id)
	if others.is_empty():
		for one: String in creatures:
			if one != id:
				return [one]
	return others


func to_text() -> String:
	return JSON.stringify({
		"crowns": crowns, "owned": owned, "worn": worn, "beaten": beaten, "creatures": creatures, "team": team,
		"levels": levels, "pronoun": pronoun, "seconds": seconds, "fights_lost": fights_lost,
		"stock": stock, "jobs": jobs, "snacks": snacks, "things": things,
	})


## Anything odd in a damaged save is left out.
func read_text(text: String) -> void:
	var json: JSON = JSON.new()
	if json.parse(text) != OK or not json.data is Dictionary:
		return
	var data: Dictionary = json.data
	if data.get("crowns") is float:
		crowns = maxi(0, int(data["crowns"]))
	if data.get("owned") is Dictionary:
		for id: Variant in data["owned"]:
			if CHARMS.has(id) and data["owned"][id] is float:
				owned[id] = clampi(int(data["owned"][id]), 1, MAX_LEVEL)
	if data.get("worn") is Array:
		for id: Variant in data["worn"]:
			if owned.has(id) and not worn.has(id) and worn.size() < MAX_WORN:
				worn.append(str(id))
	if data.get("beaten") is Dictionary:
		for level: Variant in data["beaten"]:
			if data["beaten"][level] is float:
				var id: String = OLD_LEVELS.get(str(level), str(level))
				beaten[id] = clampi(int(data["beaten"][level]), int(beaten.get(id, 0)), TIER_NAMES.size())
	if data.get("creatures") is Array:
		for id: Variant in data["creatures"]:
			if Creatures.ALL.has(id) and not creatures.has(id):
				creatures.append(str(id))
	_join_after_the_end()
	if data.get("team") is Array:
		var saved: Array = data["team"].filter(func(id: Variant) -> bool: return creatures.has(id))
		if not saved.is_empty():
			team.assign(saved.slice(0, MAX_TEAM))
	if data.get("levels") is Dictionary:
		for id: Variant in data["levels"]:
			if creatures.has(id) and data["levels"][id] is float:
				levels[id] = clampi(int(data["levels"][id]), 1, Creatures.MAX_LEVEL)
	if data.get("things") is Dictionary:
		for id: Variant in data["things"]:
			if Goods.THINGS.has(id) and data["things"][id] is float:
				things[id] = clampi(int(data["things"][id]), 1, Goods.THINGS[id]["amounts"].size())
	if data.get("stock") is Dictionary:
		for goods: Variant in data["stock"]:
			if (goods == "crowns" or Goods.MATERIALS.has(goods) or Goods.SNACKS.has(goods)) and data["stock"][goods] is float:
				stock[goods] = clampi(int(data["stock"][goods]), 0, room_for(goods))
	if data.get("jobs") is Dictionary:
		for id: Variant in data["jobs"]:
			var job: Variant = data["jobs"][id]
			if workers().has(id) and job is Dictionary and job.get("recipe") is float and job.get("done") is float:
				if int(job["recipe"]) >= 0 and int(job["recipe"]) < Goods.WORKERS[id]["recipes"].size():
					jobs[id] = {"recipe": int(job["recipe"]), "done": clampf(job["done"], 0.0, 1.0)}
	if data.get("snacks") is Dictionary:
		for id: Variant in data["snacks"]:
			if Goods.SNACKS.has(id) and data["snacks"][id] is float:
				snacks[id] = clampi(int(data["snacks"][id]), 0, pocket_size())
	if data.get("pronoun") is float:
		pronoun = clampi(int(data["pronoun"]), 0, 1)
	if data.get("seconds") is float:
		seconds = maxf(0.0, data["seconds"])
	if data.get("fights_lost") is float:
		fights_lost = maxi(0, int(data["fights_lost"]))
