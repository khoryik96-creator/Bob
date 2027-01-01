extends RefCounted
## Placeholder drawing for the map and the shop.

const Menu = preload("res://scripts/menu.gd")
const Progress = preload("res://scripts/progress.gd")

const BACK: Color = Color(0.16, 0.14, 0.2)
const BOX: Color = Color(0.24, 0.21, 0.3)
const CHOSEN: Color = Color(0.95, 0.65, 0.3)
const GOLD: Color = Color(1.0, 0.85, 0.35)


static func draw(on: Node2D, menu: Menu, players: int) -> void:
	on.draw_rect(Rect2(0, 0, 960, 540), BACK)
	var is_map: bool = menu.page == Menu.Page.MAP
	_say(on, Vector2(40, 56), "The Map" if is_map else "The Shop", 34, Color.WHITE)
	_say(on, Vector2(720, 56), "Crowns: %d" % menu.progress.crowns, 26, GOLD)
	for i: int in menu.rows():
		if is_map:
			_draw_level(on, menu, i)
		else:
			_draw_charm(on, menu, i)
	_say(on, Vector2(40, 492), menu.message, 20, GOLD)
	var help: String = "Play: J or A    Difficulty: left and right    Players: %d (join with Enter or Start)" % players
	if not is_map:
		help = "Buy: J or A    Put on or take off: K or Y    Back: L or B    Wearing %d of %d" % [
			menu.progress.worn.size(), Progress.MAX_WORN
		]
	_say(on, Vector2(40, 524), help, 16, Color(1, 1, 1, 0.6))


static func _draw_level(on: Node2D, menu: Menu, i: int) -> void:
	var level: Dictionary = Menu.LEVELS[i]
	var box: Rect2 = Rect2(40, 84 + i * 76, 880, 66)
	var is_open: bool = menu.is_open(level)
	_draw_box(on, box, i == menu.selected)
	_say(on, box.position + Vector2(20, 30), level["name"], 24, Color.WHITE if is_open else Color(1, 1, 1, 0.35))
	_say(on, box.position + Vector2(20, 54), level["text"] if is_open else "Locked", 16, Color(1, 1, 1, 0.6 if is_open else 0.3))
	if not level["tiers"] or not is_open:
		return
	var tier: int = menu.tier if i == menu.selected else 0
	for t: int in Progress.TIER_NAMES.size():
		var color: Color = Color(1, 1, 1, 0.25)
		if menu.progress.is_open(t, level["id"]):
			color = CHOSEN if t == tier and i == menu.selected else Color(1, 1, 1, 0.7)
		_say(on, box.position + Vector2(470 + t * 135, 32), Progress.TIER_NAMES[t], 20, color)
		var beaten: bool = int(menu.progress.beaten.get(level["id"], 0)) > t
		_say(on, box.position + Vector2(470 + t * 135, 54), "Beaten" if beaten else "x%d crowns" % Progress.TIER_CROWNS[t], 14, Color(color, 0.6))


static func _draw_charm(on: Node2D, menu: Menu, i: int) -> void:
	var id: String = Progress.CHARMS.keys()[i]
	var charm: Dictionary = Progress.CHARMS[id]
	var level: int = menu.progress.owned.get(id, 0)
	var box: Rect2 = Rect2(40, 78 + i * 48, 880, 43)
	_draw_box(on, box, i == menu.selected)
	on.draw_rect(Rect2(box.position + Vector2(12, 11), Vector2(20, 20)), Progress.RARITY_COLORS[charm["rarity"]])
	_say(on, box.position + Vector2(46, 28), charm["name"], 19, Color.WHITE if level > 0 else Color(1, 1, 1, 0.6))
	_say(on, box.position + Vector2(290, 28), Progress.RARITY_NAMES[charm["rarity"]], 15, Progress.RARITY_COLORS[charm["rarity"]])
	_say(on, box.position + Vector2(385, 28), charm["text"] + ", " + _effect(menu.progress, id), 15, Color(1, 1, 1, 0.75))
	if level > 0:
		var worn: String = "  (on)" if menu.progress.worn.has(id) else ""
		_say(on, box.position + Vector2(650, 28), "Level %d%s" % [level, worn], 15, Color.WHITE)
	var cost: int = menu.progress.price(id)
	var label: String = "%d crowns" % cost if cost > 0 else ("Best" if level >= Progress.MAX_LEVEL else "Boss only")
	_say(on, box.position + Vector2(775, 28), label, 16, GOLD if cost > 0 else Color(1, 1, 1, 0.5))


static func _effect(progress: Progress, id: String) -> String:
	var amount: float = progress.amount(id)
	match Progress.CHARMS[id]["stat"]:
		"health":
			return "+%d" % roundi(amount)
		"healing":
			return "%.1f a second" % amount
		"guard":
			return "-%d%%" % roundi(amount * 100.0)
	return "+%d%%" % roundi(amount * 100.0)


static func _draw_box(on: Node2D, box: Rect2, is_selected: bool) -> void:
	on.draw_rect(box, BOX.lightened(0.12) if is_selected else BOX)
	if is_selected:
		on.draw_rect(box, CHOSEN, false, 3.0)


static func _say(on: Node2D, at: Vector2, text: String, size: int, color: Color) -> void:
	on.draw_string(ThemeDB.fallback_font, at, text, HORIZONTAL_ALIGNMENT_LEFT, -1, size, color)
