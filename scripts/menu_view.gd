extends RefCounted
## Placeholder drawing for the map, the shop and the team page.

const Art = preload("res://scripts/art.gd")
const BattleView = preload("res://scripts/battle_view.gd")
const Creatures = preload("res://scripts/creatures.gd")
const Cast = preload("res://scripts/cast.gd")
const Levels = preload("res://scripts/levels.gd")
const Menu = preload("res://scripts/menu.gd")
const Progress = preload("res://scripts/progress.gd")
const Rules = preload("res://scripts/combat_rules.gd")

const BACK: Color = Color(0.16, 0.14, 0.2)
const BOX: Color = Color(0.24, 0.21, 0.3)
const CHOSEN: Color = Color(0.95, 0.65, 0.3)
const GOLD: Color = Color(1.0, 0.85, 0.35)
const ROW: float = 39.0
const SHOWN: int = 10


static func draw(on: Node2D, menu: Menu, players: int) -> void:
	on.draw_rect(Rect2(0, 0, 960, 540), BACK)
	var title: String = ["", "The Shop", "The Team"][menu.page]
	if menu.page == Menu.Page.MAP:
		title = "<  %d. %s  >" % [menu.chapter + 1, Levels.CHAPTERS[menu.chapter]["name"]]
	_say(on, Vector2(40, 48), title, 30, Color.WHITE)
	_say(on, Vector2(740, 48), "Crowns: %d" % menu.progress.crowns, 24, GOLD)
	# Long lists scroll.
	var first: int = clampi(menu.selected - SHOWN + 2, 0, maxi(0, menu.rows() - SHOWN))
	for i: int in range(first, mini(menu.rows(), first + SHOWN)):
		var box: Rect2 = Rect2(40, 70 + (i - first) * ROW, 880, ROW - 4.0)
		on.draw_rect(box, BOX.lightened(0.12) if i == menu.selected else BOX)
		if i == menu.selected:
			on.draw_rect(box, CHOSEN, false, 3.0)
		match menu.page:
			Menu.Page.MAP:
				_draw_level(on, menu, i, box)
			Menu.Page.SHOP:
				_draw_charm(on, menu, i, box)
			Menu.Page.TEAM:
				_draw_creature(on, menu, i, box)
	_say(on, Vector2(40, 492), menu.message, 20, GOLD)
	var help: String = "Play: J or A    Chapter: left and right    Difficulty: K or Y    Players: %d (join: Enter or Start)" % players
	if menu.page == Menu.Page.SHOP:
		help = "Buy: J or A    Put on or take off: K or Y    Back: L or B    Wearing %d of %d" % [
			menu.progress.worn.size(), Progress.MAX_WORN
		]
	elif menu.page == Menu.Page.TEAM:
		help = "In or out: J or A    Train: K or Y    Back: L or B    Team: %d of %d" % [
			menu.progress.team.size(), Progress.MAX_TEAM
		]
	_say(on, Vector2(40, 522), help, 16, Color(1, 1, 1, 0.6))


static func _draw_level(on: Node2D, menu: Menu, i: int, box: Rect2) -> void:
	var level: Dictionary = menu.levels()[i]
	var is_open: bool = menu.is_open(level)
	var is_done: bool = menu.progress.beaten.has(level["id"])
	_say(on, box.position + Vector2(18, 25), level["name"] if is_open else "?", 20, Color.WHITE if is_open else Color(1, 1, 1, 0.35))
	var text: String = level["text"] if is_open else "Locked"
	if is_done and not level["tiers"]:
		text += "  (seen)"
	_say(on, box.position + Vector2(320, 24), text, 15, Color(1, 1, 1, 0.55 if is_open else 0.3))
	if not level["tiers"] or not is_open:
		return
	var tier: int = menu.tier if i == menu.selected else 0
	for t: int in Progress.TIER_NAMES.size():
		var color: Color = Color(1, 1, 1, 0.25)
		if menu.progress.is_open(t, level["id"]):
			color = CHOSEN if t == tier and i == menu.selected else Color(1, 1, 1, 0.7)
		var beaten: bool = int(menu.progress.beaten.get(level["id"], 0)) > t
		_say(on, box.position + Vector2(560 + t * 108, 24), Progress.TIER_NAMES[t] + ("*" if beaten else ""), 17, color)


static func _draw_charm(on: Node2D, menu: Menu, i: int, box: Rect2) -> void:
	var id: String = Progress.CHARMS.keys()[i]
	var charm: Dictionary = Progress.CHARMS[id]
	var level: int = menu.progress.owned.get(id, 0)
	on.draw_rect(Rect2(box.position + Vector2(12, 8), Vector2(18, 18)), Progress.RARITY_COLORS[charm["rarity"]])
	_say(on, box.position + Vector2(42, 24), charm["name"], 18, Color.WHITE if level > 0 else Color(1, 1, 1, 0.6))
	_say(on, box.position + Vector2(258, 24), Progress.RARITY_NAMES[charm["rarity"]], 15, Progress.RARITY_COLORS[charm["rarity"]])
	_say(on, box.position + Vector2(342, 15), charm["text"], 13, Color(1, 1, 1, 0.8))
	_say(on, box.position + Vector2(342, 31), effect(menu.progress, id), 13, Color(GOLD, 0.8))
	if level > 0:
		var worn: String = "  (on)" if menu.progress.worn.has(id) else ""
		_say(on, box.position + Vector2(645, 24), "Level %d%s" % [level, worn], 15, Color.WHITE)
	var cost: int = menu.progress.price(id)
	var label: String = "%d crowns" % cost if cost > 0 else ("Best" if level >= Progress.MAX_LEVEL else "Boss only")
	if charm.has("chapter"):
		label = Levels.CHAPTERS[charm["chapter"] - 1]["name"]
	_say(on, box.position + Vector2(765, 24), label, 15, GOLD if cost > 0 else Color(1, 1, 1, 0.5))


static func _draw_creature(on: Node2D, menu: Menu, i: int, box: Rect2) -> void:
	var id: String = menu.progress.creatures[i]
	var info: Dictionary = Creatures.info(id)
	var in_team: bool = menu.progress.team.has(id)
	var picture: String = BattleView.picture_of(id)
	if picture != "":
		Art.draw(on, picture, box.position + Vector2(21, 33), 31.0, 1.0)
	else:
		on.draw_rect(Rect2(box.position + Vector2(12, 8), Vector2(18, 18)), Cast.color(id))
	_say(on, box.position + Vector2(42, 24), info["name"], 18, Color.WHITE if in_team else Color(1, 1, 1, 0.55))
	_say(on, box.position + Vector2(245, 24), Rules.NAMES[info["affinity"]], 15, Rules.COLORS[info["affinity"]].lightened(0.2))
	_say(on, box.position + Vector2(310, 15), info["text"], 13, Color(1, 1, 1, 0.8))
	_say(on, box.position + Vector2(310, 31), "Team: " + info["party_text"], 13, Color(GOLD, 0.8))
	_say(on, box.position + Vector2(680, 24), "Level %d" % menu.progress.level_of(id), 15, Color.WHITE)
	var cost: int = menu.progress.train_price(id)
	_say(on, box.position + Vector2(752, 24), "%d" % cost if cost > 0 else "Best", 15, GOLD)
	if in_team:
		_say(on, box.position + Vector2(800, 24), "In team", 15, CHOSEN)


## A share is written as a percentage.
static func effect(progress: Progress, id: String) -> String:
	var amount: float = progress.amount(id)
	return Progress.CHARMS[id]["effect"] % roundi(amount * 100.0 if amount < 1.0 else amount)


static func _say(on: Node2D, at: Vector2, text: String, size: int, color: Color) -> void:
	on.draw_string(ThemeDB.fallback_font, at, text, HORIZONTAL_ALIGNMENT_LEFT, -1, size, color)
