extends RefCounted
## Fight Night: any two from the bakery fight, and Cinnabar sees to the money. Crowns can only be won in the game.
## The fight itself is battle.gd in the arena, played by rival.gd.

const Creatures = preload("res://scripts/creatures.gd")
const Progress = preload("res://scripts/progress.gd")

enum Role { RED, BLUE, BOOKMAKER }
enum Row { RED, BLUE, ROLE, STAKE, BRIBE, START }

const STAKES: Array[int] = [10, 25, 50, 100]
## The bookmaker keeps this share, on average.
const CUT: float = 0.1
const WINS: int = 2
## How much more somebody with a chilli bun inside them can do.
const BRIBE: float = 0.35
## Never more than a favourite is worth, or betting on one would be free money.
const LOWEST_ODDS: float = 1.0
## Everybody else in the bakery bets, and so do a few customers.
const CROWD: int = 20
const CROWD_EACH: int = 5
## "rating" says who usually wins. It was measured, by letting them all fight each other.
const FORMS: Dictionary = {
	"BISCUIT": {"form": {"speed": 0.15}, "habits": {"keen": 1.1, "pause": 0.12, "words": "(wags tail)"}, "rating": -0.5},
	"MOCHI": {"form": {"damage": 0.45, "speed": -0.2}, "habits": {"keen": 0.9, "pause": 0.3, "words": "Zzz"}, "rating": -0.5},
	"KIKI": {"form": {"damage": -0.1, "speed": 0.1}, "habits": {"keen": 1.15, "pause": 0.15, "words": "LAAAA!"}, "rating": -1.5},
	"DUMPLING": {"form": {"damage": 0.2, "guard": 0.1, "speed": -0.1}, "habits": {"keen": 1.0, "pause": 0.1, "words": "HONK"}, "rating": 0.8},
	"AH_FOOK": {"form": {"damage": 0.05}, "habits": {"keen": 1.4, "pause": 0.1, "words": "GOOD MORNING!"}, "rating": 0.5},
	"BASIL": {"form": {"guard": 0.25, "damage": -0.1}, "habits": {"keen": 0.9, "pause": 0.2, "words": "Sorry!"}, "rating": -1.5},
	"PIP": {"form": {"speed": 0.15}, "habits": {"keen": 1.0, "pause": 0.05, "words": "It wasn’t me"}, "rating": -0.9},
	"OTIS": {"form": {"damage": 0.1}, "habits": {"keen": 1.05, "pause": 0.1, "words": "One crown, please"}, "rating": -0.5},
	"MABEL": {"form": {"damage": 0.65, "speed": -0.1}, "habits": {"keen": 0.95, "pause": 0.02, "words": "..."}, "rating": 1.9},
	"JUNIPER": {"form": {"guard": 0.2, "damage": 0.1}, "habits": {"keen": 0.95, "pause": 0.08, "words": "Just a minute"}, "rating": 0.4},
	"CINNABAR": {"form": {"damage": 0.25, "speed": 0.1}, "habits": {"keen": 1.1, "pause": 0.05, "words": "I’m not Cinnabar"}, "rating": 0.4},
	"ALDRIC": {"form": {"damage": 0.3, "guard": 0.25, "speed": -0.1}, "habits": {"keen": 1.0, "pause": 0.1, "words": "Are you all right?"}, "rating": 1.2},
}
## What training is worth. The first levels do the most.
const LEVEL_RATING: float = 1.1
const LEVEL_CURVE: float = 0.75

var progress: Progress
var red: int = 0
var blue: int = 1
var role: Role = Role.RED
var stake: int = 0
## 0 for nobody, 1 for red and 2 for blue.
var bribe: int = 0
var row: Row = Row.RED
var message: String = ""
var is_on: bool = false
var _stick_was_pushed: bool = true


func _init(new_progress: Progress) -> void:
	progress = new_progress


func fighters() -> Array[String]:
	return [progress.creatures[red], progress.creatures[blue]]


func strength(id: String) -> float:
	return float(FORMS[id]["rating"]) + LEVEL_RATING * pow(progress.level_of(id) - 1, LEVEL_CURVE)


## How likely this side is to win, before anybody has eaten anything.
func chance(side: int) -> float:
	var ids: Array[String] = fighters()
	return 1.0 / (1.0 + exp(strength(ids[1 - side]) - strength(ids[side])))


## What one crown on this side turns into if it wins.
func odds(side: int) -> float:
	return maxf(LOWEST_ODDS, snappedf((1.0 - CUT) / chance(side), 0.1))


## What the others have put on this side. They like a favourite a little too much.
func crowd_on(side: int) -> int:
	var pool: float = CROWD + CROWD_EACH * maxi(0, progress.creatures.size() - 2)
	var likes: Array[float] = [pow(chance(0), 1.3), pow(chance(1), 1.3)]
	return roundi(pool * likes[side] / (likes[0] + likes[1]))


## What the bookmaker earns or loses if this side wins.
func takings(side: int) -> int:
	return crowd_on(0) + crowd_on(1) - roundi(crowd_on(side) * odds(side))


func steer(move: Vector2) -> void:
	var pushed: bool = move.length() > 0.5
	if pushed and not _stick_was_pushed:
		message = ""
		if absf(move.y) >= absf(move.x):
			row = posmod(row + int(signf(move.y)), Row.size()) as Row
			if row == Row.STAKE and role == Role.BOOKMAKER:
				row = posmod(row + int(signf(move.y)), Row.size()) as Row
		else:
			_change(int(signf(move.x)))
	_stick_was_pushed = pushed


func _change(step: int) -> void:
	var count: int = progress.creatures.size()
	match row:
		Row.RED:
			red = posmod(red + step, count)
			if red == blue:
				red = posmod(red + step, count)
		Row.BLUE:
			blue = posmod(blue + step, count)
			if blue == red:
				blue = posmod(blue + step, count)
		Row.ROLE:
			role = posmod(role + step, Role.size()) as Role
		Row.STAKE:
			stake = posmod(stake + step, STAKES.size())
		Row.BRIBE:
			bribe = posmod(bribe + step, 3)


## Takes the money, and the chilli bun. Returns false if there isn't any.
func start() -> bool:
	if role != Role.BOOKMAKER and progress.crowns < STAKES[stake]:
		message = "You haven’t got that much."
		return false
	if bribe > 0 and int(progress.snacks.get("chilli", 0)) < 1:
		message = "You need a Chilli Bun in your pocket for that."
		return false
	if role != Role.BOOKMAKER:
		progress.crowns -= STAKES[stake]
	if bribe > 0:
		progress.snacks["chilli"] = int(progress.snacks["chilli"]) - 1
	is_on = true
	return true


## For battle.gd: what everybody is like tonight.
func forms() -> Dictionary:
	var found: Dictionary = {}
	var ids: Array[String] = fighters()
	for side: int in 2:
		found[ids[side]] = (FORMS[ids[side]]["form"] as Dictionary).duplicate()
		if bribe == side + 1:
			found[ids[side]]["damage"] = float(found[ids[side]].get("damage", 0.0)) + BRIBE
	return found


## Pays, and says what happened. A side less than 0 means that Cinnabar left before the end.
func settle(winner: int) -> String:
	if not is_on:
		return ""
	is_on = false
	if winner < 0:
		if role != Role.BOOKMAKER:
			return "You left early. So did the money."
		# They assume the worst.
		progress.crowns -= clampi(-mini(takings(0), takings(1)), 0, progress.crowns)
		return "You left early. Everybody wants their money back."
	var name: String = str(Creatures.info(fighters()[winner])["name"])
	if role == Role.BOOKMAKER:
		var earned: int = maxi(takings(winner), -progress.crowns)
		progress.crowns += earned
		if earned >= 0:
			return "%s wins. So do you: %d crowns." % [name, earned]
		return "%s wins. Everybody knew that. You lose %d crowns." % [name, -earned]
	if winner != role:
		return "%s wins. You don’t." % name
	var won: int = roundi(STAKES[stake] * odds(winner))
	progress.crowns += won
	return "%s wins, and you get %d crowns." % [name, won]
