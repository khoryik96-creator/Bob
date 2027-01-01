extends RefCounted
## What the player keeps between fights: crowns, charms and finished levels. No nodes, no files.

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
const MAX_LEVEL: int = 3
## Each level above the first adds this share of the charm's effect.
const LEVEL_BONUS: float = 0.5
## Crowns for a charm that can't get any better.
const SPARE_CROWNS: Array[int] = [10, 30, 100, 300]

## "stat" is one of: damage, speed, guard, crowns (shares), health (points) or healing (points a second).
const CHARMS: Dictionary = {
	"fork": {"name": "Bent Fork", "rarity": Rarity.COMMON, "stat": "damage", "amount": 0.1, "text": "Hits harder"},
	"cape": {"name": "Tea Towel Cape", "rarity": Rarity.COMMON, "stat": "speed", "amount": 0.08, "text": "Walks faster"},
	"crust": {"name": "Stale Crust", "rarity": Rarity.COMMON, "stat": "health", "amount": 15.0, "text": "More health"},
	"button": {"name": "Shirt Button", "rarity": Rarity.RARE, "stat": "crowns", "amount": 0.25, "text": "More crowns"},
	"umbrella": {"name": "Guard’s Umbrella", "rarity": Rarity.RARE, "stat": "guard", "amount": 0.12, "text": "Hurts less"},
	"ropes": {"name": "Two Equal Ropes", "rarity": Rarity.EPIC, "stat": "damage", "amount": 0.25, "text": "Hits much harder"},
	"teacup": {"name": "Bottomless Teacup", "rarity": Rarity.LEGENDARY, "stat": "healing", "amount": 1.5, "text": "Heals all the time"},
	"crown": {"name": "Somebody Else’s Crown", "rarity": Rarity.LEGENDARY, "stat": "crowns", "amount": 1.0, "text": "Double crowns"},
}

var crowns: int = 0
## Charm id to level.
var owned: Dictionary = {}
var worn: Array[String] = []
## Level id to the number of difficulties beaten.
var beaten: Dictionary = {}


func is_open(tier: int, level: String) -> bool:
	return tier <= mini(int(beaten.get(level, 0)), TIER_NAMES.size() - 1)


func finish(level: String, tier: int = 0) -> void:
	beaten[level] = maxi(int(beaten.get(level, 0)), tier + 1)


## Crowns picked up in a fight, after the difficulty and charms. Returns what was added.
func bank(coins: int, tier: int = 0) -> int:
	var earned: int = roundi(coins * TIER_CROWNS[tier] * (1.0 + stat("crowns")))
	crowns += earned
	return earned


## A random charm from a boss.
func roll(rng: RandomNumberGenerator, tier: int = 0) -> String:
	var rarity: int = rng.rand_weighted(PackedFloat32Array(DROP_ODDS[tier]))
	var found: Array = CHARMS.keys().filter(func(id: String) -> bool: return CHARMS[id]["rarity"] == rarity)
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
	return 0 if level >= MAX_LEVEL else PRICES[CHARMS[id]["rarity"]] * (level + 1)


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


func amount(id: String) -> float:
	return float(CHARMS[id]["amount"]) * (1.0 + LEVEL_BONUS * (maxi(int(owned.get(id, 1)), 1) - 1))


func stat(name: String) -> float:
	var total: float = 0.0
	for id: String in worn:
		if CHARMS[id]["stat"] == name:
			total += amount(id)
	return total


func perks() -> Dictionary:
	var all: Dictionary = {}
	for name: String in ["damage", "speed", "health", "guard", "healing"]:
		all[name] = stat(name)
	return all


func to_text() -> String:
	return JSON.stringify({"crowns": crowns, "owned": owned, "worn": worn, "beaten": beaten})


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
				beaten[str(level)] = clampi(int(data["beaten"][level]), 0, TIER_NAMES.size())
