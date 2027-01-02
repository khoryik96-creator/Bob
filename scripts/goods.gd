extends RefCounted
## What the bakery makes, who makes it out of what, and what can be bought for it. Plain data. The rules are in
## progress.gd.

## Only used to make other things.
const MATERIALS: Dictionary = {
	"wood": {"name": "Firewood"},
	"flour": {"name": "Flour"},
	"dough": {"name": "Dough"},
	"egg": {"name": "Goose Egg"},
}
## Snacks go into the inventory, and are eaten during a fight. What they do is in battle.gd.
const SNACKS: Dictionary = {
	"bun": {"name": "Warm Bun", "text": "Heals 40"},
	"cake": {"name": "Jam Cake", "text": "Heals everybody 30"},
	"chilli": {"name": "Chilli Bun", "text": "Hit harder for 10 seconds"},
	"coffee": {"name": "Strong Coffee", "text": "Somebody who fell gets up again"},
}

## Everybody does the first of their recipes that they have everything for. "spare" ones only use what is left over
## once there is enough for the player. "with" ones have to be bought first. "helps" makes everybody faster. Marta was here first.
const WORKERS: Dictionary = {
	"MARTA": {"job": "Does all the work", "recipes": [
		{"needs": {"dough": 1, "wood": 1}, "makes": "bun", "amount": 1, "minutes": 1.0, "is_baked": true},
		{"needs": {}, "makes": "flour", "amount": 1, "minutes": 1.5},
	]},
	"BISCUIT": {"job": "Fetches sticks, and sometimes crowns", "recipes": [
		{"needs": {}, "makes": "wood", "amount": 1, "minutes": 0.6},
		{"needs": {}, "makes": "crowns", "amount": 2, "minutes": 1.0},
	]},
	"MOCHI": {"job": "Sleeps on the dough until it rises", "recipes": [
		{"needs": {"flour": 1}, "makes": "dough", "amount": 1, "minutes": 1.0},
	]},
	"KIKI": {"job": "Sings until people buy something", "recipes": [
		{"needs": {"bun": 1}, "makes": "crowns", "amount": 8, "minutes": 1.5, "spare": true},
		{"needs": {"egg": 1}, "makes": "crowns", "amount": 5, "minutes": 1.5, "spare": true},
	]},
	"DUMPLING": {"job": "Doesn’t want to talk about it", "recipes": [
		{"needs": {}, "makes": "egg", "amount": 1, "minutes": 2.5},
	]},
	"AH_FOOK": {"job": "Burns the coffee on purpose", "recipes": [
		{"needs": {"wood": 1}, "makes": "coffee", "amount": 1, "minutes": 4.0},
	]},
	"BASIL": {"job": "Rolls through a field, and shakes", "recipes": [
		{"needs": {}, "makes": "flour", "amount": 2, "minutes": 2.0},
	]},
	"PIP": {"job": "Found the jam. It was already open", "recipes": [
		{"needs": {"dough": 1, "egg": 1, "wood": 1}, "makes": "cake", "amount": 1, "minutes": 2.5, "is_baked": true, "with": "book"},
		{"needs": {}, "makes": "crowns", "amount": 3, "minutes": 1.5},
	]},
	"OTIS": {"job": "Charges for the bag", "recipes": [
		{"needs": {"cake": 1}, "makes": "crowns", "amount": 18, "minutes": 1.5, "spare": true},
		{"needs": {"bun": 1}, "makes": "crowns", "amount": 10, "minutes": 1.5, "spare": true},
	]},
	"MABEL": {"job": "Bites a hole in it. Puts chillies in", "recipes": [
		{"needs": {"bun": 1}, "makes": "chilli", "amount": 1, "minutes": 2.0, "spare": true},
	]},
	"JUNIPER": {"job": "Keeps the light on. They all work nights now", "recipes": [], "helps": 0.25},
	"CINNABAR": {"job": "Sells the same bun twice", "recipes": [
		{"needs": {"bun": 1}, "makes": "crowns", "amount": 12, "minutes": 1.5, "spare": true},
	]},
	"ALDRIC": {"job": "Asks what’s missing. Goes and gets it", "recipes": [
		{"needs": {}, "makes": "missing", "amount": 1, "minutes": 1.5},
	]},
}
## Always here, and never fights.
const MARTA: String = "MARTA"

## For sale in the bakery. Each level costs the price once more, and "amounts" has what it does at each of them.
## Things with only one level unlock something.
const THINGS: Dictionary = {
	"till": {"name": "A Bigger Till", "price": 100, "amounts": [120, 250, 500], "text": "The till holds %d crowns"},
	"sign": {"name": "A New Sign", "price": 150, "amounts": [25, 50, 100], "text": "People pay %d%% more"},
	"oven": {"name": "A Better Oven", "price": 200, "amounts": [50, 100, 200], "text": "Everything is baked %d%% faster"},
	"bed": {"name": "A Softer Bed", "price": 120, "amounts": [50, 100, 200], "text": "Mochi’s dough rises %d%% faster"},
	"piano": {"name": "A Piano", "price": 120, "amounts": [50, 100, 200], "text": "Everybody who sells is %d%% faster"},
	"larder": {"name": "A Bigger Larder", "price": 80, "amounts": [8, 15, 30], "text": "Room for %d of everything they work with"},
	"pockets": {"name": "Bigger Pockets", "price": 150, "amounts": [5, 7, 9], "text": "Carry %d of every snack"},
	"statue": {"name": "A Statue of Cinnabar", "price": 500, "amounts": [20, 40, 60], "text": "Everybody works %d%% faster. It’s watching"},
	"book": {"name": "A Recipe Book", "price": 160, "amounts": [1], "text": "Pip learns to make Jam Cake"},
	"ring": {"name": "A Boxing Ring", "price": 100, "amounts": [1], "text": "Fight Night: any two of them fight, and you see to the money"},
}


static func name_of(goods: String) -> String:
	if goods == "crowns":
		return "Crowns"
	return str((MATERIALS if MATERIALS.has(goods) else SNACKS)[goods]["name"])


static func thing_text(id: String, level: int) -> String:
	var text: String = THINGS[id]["text"]
	return text % int(THINGS[id]["amounts"][level - 1]) if text.contains("%") else text


## What somebody does, such as "1 Flour → 1 Dough".
static func recipe_text(recipe: Dictionary) -> String:
	var needs: PackedStringArray = PackedStringArray()
	for goods: String in recipe["needs"]:
		needs.append("%d %s" % [recipe["needs"][goods], name_of(goods)])
	var made: String = "whatever is missing" if recipe["makes"] == "missing" else "%d %s" % [recipe["amount"], name_of(recipe["makes"])]
	return made if needs.is_empty() else " + ".join(needs) + " → " + made
