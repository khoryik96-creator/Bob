extends RefCounted
## The whole fight as plain data. main.gd only reads input and draws it.
## It is a side-on brawler: x is along the street, y is depth (further down is nearer), height is up.

const Creatures = preload("res://scripts/creatures.gd")
const Fights = preload("res://scripts/fights.gd")
const Goods = preload("res://scripts/goods.gd")
const Rules = preload("res://scripts/combat_rules.gd")

## What the intro fight is teaching right now.
enum Lesson { NONE, ATTACK, DODGE }
enum Kind { GRUNT, BRUTE, BOSS, THROWER, SHIELD }
enum Mode { STREET, BOSS, ARENA }
enum Loot { COIN, FOOD }

const VIEW_WIDTH: float = 960.0
const FLOOR_TOP: float = 300.0
const FLOOR_BOTTOM: float = 500.0
const START: Vector2 = Vector2(160, 400)
const MAX_PLAYERS: int = 4
## Later players start this far from the first one.
const JOIN_OFFSETS: Array[Vector2] = [Vector2.ZERO, Vector2(-50, 45), Vector2(-50, -45), Vector2(-95, 0)]
## The camera keeps the player this far from the left edge of the screen.
const CAMERA_LEAD: float = 400.0
## Faster than walking, so the camera slides to catch up after a fight.
const CAMERA_SPEED: float = 480.0
const EDGE: float = 24.0
## Enemies may stand this far off screen, so that they can walk in.
const OFFSCREEN: float = 260.0
## The screen stops at each "at" until the whole gang is beaten.
const GANGS: Array[Dictionary] = [
	{"at": 150.0, "grunts": 3, "brutes": 0},
	{"at": 850.0, "grunts": 4, "brutes": 0},
	{"at": 1550.0, "grunts": 2, "brutes": 1},
	{"at": 2250.0, "grunts": 6, "brutes": 0},
	{"at": 2950.0, "grunts": 3, "brutes": 2},
]
const BOSS_GANGS: Array[Dictionary] = [
	{"at": 150.0, "grunts": 2, "brutes": 0},
	{"at": 850.0, "grunts": 0, "brutes": 0, "bosses": 1},
]
## For each difficulty: how much tougher enemies are, and how much harder they hit.
const TIER_HEALTH: Array[float] = [1.0, 1.8, 3.0]
const TIER_DAMAGE: Array[float] = [1.0, 1.6, 2.4]
const BOSS_HEALTH: float = 1100.0
## Extra boss health for each extra player, as a share.
const BOSS_PER_PLAYER: float = 0.6
const BOSS_SPEED: float = 75.0
const BOSS_DAMAGE: float = 18.0
const BOSS_COINS: int = 20
const BOSS_RANGE: float = 190.0
const BOSS_LUNGE_TIME: float = 0.4
const BOSS_REACH: Vector2 = Vector2(75, 45)
## Every second attack is a slam, which hits everybody near who isn't in the air.
const SLAM_WINDUP: float = 0.8
const SLAM_RANGE: Vector2 = Vector2(210, 90)
const SLAM_TIME: float = 0.25
const BOSS_PLAN: Dictionary = {"health": BOSS_HEALTH, "moves": ["slam", "charge"], "help": 3}
## The wind-up of every move that isn't a slam or a charge.
const BOSS_WINDUP: float = 1.1
## How long the last boss takes to finish a sentence, for each difficulty.
const SPEAK_TIME: Array[float] = [4.5, 4.0, 3.7]
## Hits that stop its first sentence. Harder difficulties take one more each.
const NERVE: int = 3
## A stunned boss takes this much more damage.
const OPEN_POWER: float = 1.5
const OPEN_TIME: float = 3.0
## A trick that works costs the boss this share of its health.
const TRICK_SHARE: float = 0.1
const TRICK_WAIT: float = 2.0
const SHAME_SHARE: float = 0.08
const SHAME_WAIT: float = 0.35
## Playing dead only works this close to the blow.
const DIE_WINDOW: float = 0.4
const DIE_EARLY_DAMAGE: float = 6.0
## Standing still for this long counts as sitting.
const STILL_TIME: float = 0.35
const COIN_SPEED: float = 420.0
const THING_RANGE: Vector2 = Vector2(85, 60)
const THING_WAIT: float = 5.0
const THING_SPOTS: Array[Vector2] = [Vector2(200, 350), Vector2(400, 470), Vector2(600, 340), Vector2(800, 460)]
## Something falls on a marked spot after this long.
const DANGER_TIME: float = 0.75
const DANGER_REACH: Vector2 = Vector2(58, 34)
const THROWER_RANGE: Vector2 = Vector2(380, 200)
const THROWER_DAMAGE: float = 9.0
const THROWER_DISTANCE: float = 260.0
const SHIELD_HEALTH: float = 75.0
const TIED_TIME: float = 2.5
## Each press of the attack button gets you this much closer to being free.
const STRUGGLE: float = 0.35
const SHOUT_TIME: float = 2.2
const HONK_REACH: float = 90.0
const CROW_WAIT: float = 4.0
## For what the team does by itself. How often and how much is in creatures.gd.
const SLEEP_TIME: float = 2.5
const LANTERN_TIME: float = 4.0
const LANTERN_HEAL: float = 4.0
const LANTERN_POWER: float = 1.5
const MORNING_RANGE: Vector2 = Vector2(120, 60)
const MORNING_DAMAGE: float = 6.0
const ALARM_HEALTH: float = 0.35
const ALARM_RANGE: float = 300.0
const FEAR_RANGE: float = 320.0
const STREAK_PAYS: int = 10
const FETCH_SPEED: float = 520.0
## For charms. How much and how often is in progress.gd.
const POKE_HITS: int = 8
const LANDING_WAIT: float = 3.0
const BONK_DAMAGE: float = 15.0
const BONK_RANGE: float = 320.0
const UMBRELLA_DAMAGE: float = 25.0
const ROPE_RANGE: float = 260.0
const PUDDLE_TIME: float = 4.0
const PUDDLE_REACH: Vector2 = Vector2(60, 34)
const BOW_TIME: float = 1.5
const TOMATO_DAMAGE: float = 30.0
const SUSAN_SPEED: float = 560.0
const SUSAN_DAMAGE: float = 20.0
const SUSAN_REACH: Vector2 = Vector2(36, 44)
const CUT_REACH: Vector2 = Vector2(48, 32)
const BOUNCE_RANGE: float = 150.0
const REST_AFTER: float = 0.6
## Nobody can drink tea for this long after a hit.
const REST_HURT_WAIT: float = 2.0
## Snacks. Nobody eats two at once.
const SNACK_WAIT: float = 4.0
const BUN_HEAL: float = 40.0
const CAKE_HEAL: float = 30.0
const CHILLI_TIME: float = 10.0
const CHILLI_POWER: float = 1.5
const COFFEE_HEALTH: float = 0.5
## How often each kind of enemy can be robbed.
const POCKETS: Array[int] = [1, 3, 8, 1, 1]
## The most that each kind can owe, so that nobody gets rich from one enemy.
const MAX_OWED: Array[int] = [6, 10, 30, 6, 6]
const HONK_KNOCKBACK: float = 620.0
const MAX_FEE: int = 12
const LEVEL_SPEED: float = 0.006
const LEVEL_POWER: float = 0.03
const ARENA_SPOTS: Array[Vector2] = [Vector2(250, 400), Vector2(710, 400), Vector2(480, 320), Vector2(480, 480)]
const ARENA_WINS: int = 3
const ARENA_POWER: float = 0.8
const ARENA_LIGHT_SAFETY: float = 0.1
const ARENA_THROW_SAFETY: float = 0.9
const ARENA_STUN: float = 0.22
const ARENA_PAUSE: float = 2.0
const GRAVITY: float = 1700.0
const JUMP_SPEED: float = 600.0
## Attacks pass underneath anybody higher than this.
const JUMP_CLEARS: float = 40.0
const MAX_HEALTH: float = 100.0
const MOVE_SPEED: float = 260.0
const ATTACK_REACH: float = 95.0
const ATTACK_BEHIND: float = 20.0
const ATTACK_DEPTH: float = 32.0
## More than a full jump, so a jump attack always reaches the ground.
const ATTACK_HEIGHT: float = 115.0
const ATTACK_DAMAGE: float = 12.0
const ATTACK_COOLDOWN: float = 0.24
## Three light attacks in a row. The third one throws the enemy.
const STRING_LENGTH: int = 3
const STRING_WINDOW: float = 0.5
const FINISHER_COOLDOWN: float = 0.45
const FINISHER_POWER: float = 1.5
const FINISHER_LIFT: float = 260.0
const HEAVY_STARTUP: float = 0.2
const HEAVY_COOLDOWN: float = 0.65
const HEAVY_POWER: float = 1.5
const HEAVY_LIFT: float = 620.0
## Hitting an enemy in the air keeps it up, but only this many times.
const JUGGLE_LIFT: float = 300.0
const JUGGLE_LIMIT: int = 5
const COMBO_LIFT: float = 320.0
const DOWN_TIME: float = 0.7
const SWAP_ATTACK_DELAY: float = 0.1
const SWAP_COOLDOWN: float = 0.8
## A swap pressed this close to the end of the cooldown still happens.
const SWAP_BUFFER: float = 0.3
const ENEMY_SPEED: float = 90.0
const ENEMY_HEALTH: float = 60.0
const ENEMY_HEALTH_PER_GANG: float = 6.0
const ENEMY_DAMAGE: float = 8.0
const ENEMY_ATTACK_COOLDOWN: float = 1.2
const ENEMY_REACH: float = 36.0
const ENEMY_DEPTH: float = 26.0
const ENEMY_LUNGE_RANGE: float = 110.0
## Only this many enemies attack at once, plus one for each extra player. The rest wait for their turn.
const MAX_ATTACKERS: int = 2
## Each extra player brings this many more small enemies, as a share of the gang.
const GANG_PER_PLAYER: float = 0.5
const ENEMY_SPACING: Vector2 = Vector2(44, 34)
## Enemies further away than this run to catch up.
const ENEMY_RUN_RANGE: float = 260.0
const ENEMY_RUN: float = 2.6
const BRUTE_HEALTH: float = 200.0
const BRUTE_DAMAGE: float = 16.0
const BRUTE_SPEED: float = 60.0
const HURT_INVULNERABLE: float = 0.5
const PICKUP_RANGE: Vector2 = Vector2(40, 28)
const BRUTE_COINS: int = 5
const FOOD_HEAL: float = 40.0
## Stand next to a fallen friend for this long to get them up again.
const REVIVE_TIME: float = 2.0
const REVIVE_RANGE: Vector2 = Vector2(50, 32)
const REVIVE_HEALTH: float = 40.0
const REVIVE_INVULNERABLE: float = 1.0
const ENEMY_WINDUP: float = 0.45
const ENEMY_LUNGE_TIME: float = 0.2
const ENEMY_LUNGE_SPEED: float = 620.0
const ENEMY_SPAWN_WAIT: float = 0.8
const ENEMY_STAGGER_WAIT: float = 0.5
const DODGE_TIME: float = 0.18
const DODGE_SPEED: float = 780.0
const DODGE_INVULNERABLE: float = 0.25
const DODGE_COOLDOWN: float = 0.7
const HIT_KNOCKBACK: float = 120.0
const COMBO_KNOCKBACK: float = 320.0
const KNOCKBACK_FRICTION: float = 1200.0
const HIT_FREEZE: float = 0.03
const COMBO_FREEZE: float = 0.08
const FLASH_TIME: float = 0.1
const POPUP_TIME: float = 0.6
const REMARK_TIME: float = 1.2
const REMARK_RANGE: float = 240.0
const INTRO_TOUGH_HEALTH: float = 120.0
const INTRO_STAGGER: float = 0.9
const AREA_RADIUS: float = 140.0
const FIRESTORM_DAMAGE: float = 20.0
const SPRING_RAIN_HEAL: float = 5.0


class Enemy:
	var kind: Kind = Kind.GRUNT
	var position: Vector2 = Vector2.ZERO
	var health: float = 0.0
	var max_health: float = ENEMY_HEALTH
	var mark: int = -1
	var mark_time: float = 0.0
	var burn_time: float = 0.0
	var frozen_time: float = 0.0
	var attack_wait: float = ENEMY_SPAWN_WAIT
	var windup_time: float = 0.0
	var lunge_time: float = 0.0
	var lunge_direction: float = 0.0
	var height: float = 0.0
	var rise: float = 0.0
	var juggles: int = 0
	var down_time: float = 0.0
	var knockback: Vector2 = Vector2.ZERO
	var flash_time: float = 0.0
	## Still rising from the ground: it cannot act or be hit.
	var waiting: bool = false
	## Only for bosses: the next attack is a slam, one just landed, and help has been called.
	var slams: bool = false
	var slam_time: float = 0.0
	var called_help: bool = false
	## Which way it is looking. Shields only work in front.
	var face: float = -1.0
	## For bosses: how this one fights. See fights.gd.
	var plan: Dictionary = {}
	var move: String = ""
	var moves_made: int = 0
	## Stunned, and easy to hurt.
	var open_time: float = 0.0
	var trick_wait: float = 0.0
	## Hits since it started to speak, and how many it takes to shut it up.
	var heard: int = 0
	## Until a crow can freeze it again.
	var crow_wait: float = 0.0
	## How often Cinnabar has been in its pockets.
	var stolen: int = 0
	var nerve: int = NERVE
	## Head first in the ground, or about to be.
	var is_planted: bool = false
	var has_bowed: bool = false
	## Crowns that it leaves behind on top of the usual ones, once it is beaten.
	var owes: int = 0
	## Has walked on to the screen, and can't be knocked off it again.
	var arrived: bool = false

	func is_airborne() -> bool:
		return height > 0.0 or rise > 0.0

	func can_be_hit() -> bool:
		return not waiting and down_time <= 0.0


## Somebody holding a controller. Each player controls one fighter of the team at a time.
class Player:
	var active: int = 0
	var position: Vector2 = START
	## Where the player is pushing the stick. Set it before every update.
	var move: Vector2 = Vector2.ZERO
	var height: float = 0.0
	var rise: float = 0.0
	## 1 when facing right, -1 when facing left.
	var face: float = 1.0
	var facing: Vector2 = Vector2.RIGHT
	var attack_wait: float = 0.0
	var swap_wait: float = 0.0
	var queued_swap: int = -1
	## How far into the three light attacks the player is.
	var string_step: int = 0
	var string_time: float = 0.0
	var heavy_time: float = 0.0
	var dodge_time: float = 0.0
	var dodge_wait: float = 0.0
	var invulnerable_time: float = 0.0
	## The next hit does more, because of the last mistake.
	var has_learned: bool = false
	var swing_time: float = 0.0
	## How far the last swing reached, behind and in front.
	var swing: Vector2 = Vector2(ATTACK_BEHIND, ATTACK_REACH)
	var hurt_time: float = 0.0
	## Out of fighters, and waiting for a friend to help.
	var down: bool = false
	## Only in the arena.
	var knockback: float = 0.0
	var stun_time: float = 0.0
	var wins: int = 0
	var revive_time: float = 0.0
	## Caught in a rope.
	var tied_time: float = 0.0
	## Since the last time this player moved or attacked.
	var still_time: float = 0.0
	## Hits in a row without being hit, for creatures who charge a fee.
	var streak: int = 0
	## Whom the scissors have met during this dodge.
	var cut: Array[Enemy] = []
	var tea_wait: float = 0.0
	## Which snack is next, and how long the last chilli still burns.
	var snack: String = ""
	var chilli_time: float = 0.0

	func is_airborne() -> bool:
		return height > 0.0 or rise > 0.0


## Something is about to land here. Get away, or jump.
class Danger:
	var position: Vector2 = Vector2.ZERO
	var reach: Vector2 = DANGER_REACH
	var time: float = DANGER_TIME
	var damage: float = 0.0
	var ties: bool = false
	var source: Enemy = null


## Something heavy that a boss can be lured into grabbing.
class Thing:
	var position: Vector2 = Vector2.ZERO
	var name: String = ""
	## Until it can be used again.
	var wait: float = 0.0


class Pickup:
	var position: Vector2 = Vector2.ZERO
	var loot: Loot = Loot.COIN


## A short floating text, such as a damage number.
class FloatingText:
	var position: Vector2 = Vector2.ZERO
	var text: String = ""
	var affinity: int = -1
	var time: float = POPUP_TIME
	## How long it stays altogether.
	var total: float = POPUP_TIME


var team: Array[int] = []
## Who the fighters are, if it matters. Same order as the team.
var names: Array[String] = []
## Their levels, by name.
var levels: Dictionary = {}
var fight: Dictionary = {}
var dangers: Array[Danger] = []
var things: Array[Thing] = []
## A coin on the floor, that a greedy boss can't leave alone.
var coin: Vector2 = Vector2.INF
var coins_asked: int = 0
## What the boss is shouting.
var shout: String = ""
var shout_time: float = 0.0
## For the story, which has something to say about all of these.
var tricks_done: int = 0
## Songs that healed the team, and sentences that a boss got to finish.
var songs: int = 0
## Hits on the team, which Cinnabar counts. And whether Aldric has caught somebody yet.
var hits_taken: int = 0
var has_caught: bool = false
var combos_done: int = 0
## Seconds until the team can do these again.
var alarm_wait: float = 0.0
var morning_wait: float = 0.0
## Seconds since the last yawn and the last lantern, and how long somebody still holds it.
var yawn_wait: float = 0.0
var lantern_wait: float = 0.0
var lantern_time: float = 0.0
var sentences: int = 0
var beaten: int = 0
var swaps: int = 0
var dodges: int = 0
## Only for somebody who gets better and better during one fight. 0 means it isn't used.
var growth: int = 0
var health: Array[float] = []
var enemies: Array[Enemy] = []
var players: Array[Player] = []
var camera_x: float = 0.0
## How many gangs have shown up so far.
var gang: int = 0
var pickups: Array[Pickup] = []
var coins: int = 0
var intro: bool = false
var mode: Mode = Mode.STREET
var tier: int = 0
## What the charms do. See progress.gd. "guard" isn't a charm, but help after losing in the story.
var perks: Dictionary = {}
## The inventory: how many there are of each snack. It belongs to the player, so eating one takes it away for good.
var pack: Dictionary = {}
var snack_wait: float = 0.0
## Seconds until each charm can do it again.
var charm_waits: Dictionary = {}
var pokes: int = 0
## Who was just hurt through the rope, for drawing it.
var rope: Array[Vector2] = [Vector2.ZERO, Vector2.ZERO]
var rope_time: float = 0.0
## Spilled tea, and who has already slipped on it.
var puddle: Vector2 = Vector2.INF
var puddle_time: float = 0.0
var slipped: Array[Enemy] = []
## Where Susan is, if she is here, and whom she has met.
var susan: Vector2 = Vector2.INF
var met_susan: Array[Enemy] = []
var arena_wait: float = 0.0
## For fight nights: how somebody differs from the others in the arena, by name, how many rounds it takes, and who watches.
var form: Dictionary = {}
var wins_needed: int = ARENA_WINS
var audience: Array[String] = []
## The player who won the whole arena match, or -1.
var champion: int = -1
var cleared: bool = false
var lesson: Lesson = Lesson.NONE
var windups_started: int = 0
var hits_landed: int = 0
var veil_time: float = 0.0
var freeze_time: float = 0.0
var popups: Array[FloatingText] = []
var last_combo: String = ""
var combo_message_time: float = 0.0
var combo_cooldowns: Dictionary = {}
var bonus: Dictionary = {}
var rng: RandomNumberGenerator = RandomNumberGenerator.new()
var _gangs: Array[Dictionary] = []


func _init(new_team: Array = [0, 1, 2, 3], is_intro: bool = false) -> void:
	team.assign(new_team)
	for i: int in team.size():
		health.append(MAX_HEALTH)
	bonus = Rules.team_bonus(team)
	intro = is_intro
	players.append(Player.new())
	if intro:
		_spawn_intro()


func stage_length() -> float:
	if intro or mode == Mode.ARENA:
		return VIEW_WIDTH
	return float(gangs()[-1]["at"]) + VIEW_WIDTH


func gangs() -> Array[Dictionary]:
	if not _gangs.is_empty():
		return _gangs
	return BOSS_GANGS if mode == Mode.BOSS else GANGS


## Call this right after creating the fight, before anybody joins.
func prepare(new_mode: Mode, new_tier: int = 0, new_perks: Dictionary = {}) -> void:
	mode = new_mode
	tier = new_tier
	perks = new_perks
	if mode == Mode.ARENA:
		players[0].position = ARENA_SPOTS[0]


## One of the fights in fights.gd. Call it after prepare(), and before anybody joins.
func load_fight(id: String) -> void:
	fight = Fights.info(id)
	_gangs = Fights.gangs(id)
	growth = int(fight.get("level", 1 if fight.has("grows") else 0))
	if fight.has("team"):
		var guests: Array[String] = []
		guests.assign(fight["team"])
		set_team(guests)


func set_team(ids: Array[String], new_levels: Dictionary = {}) -> void:
	names = ids.duplicate()
	levels = new_levels
	team.clear()
	health.clear()
	for id: String in names:
		team.append(int(Creatures.info(id)["affinity"]))
		health.append(0.0)
	for i: int in team.size():
		health[i] = health_of(i)
	bonus = Rules.team_bonus(team)


## Every fighter has their own full health, because of their level.
func health_of(index: int) -> float:
	return MAX_HEALTH + Creatures.LEVEL_HEALTH * (_level(index) - 1)


func _level(index: int) -> int:
	return int(levels.get(names[index], 1)) if index < names.size() else 1


## What this fighter does that the others don't. Nothing, in the arena.
func _gift(index: int, name: String) -> float:
	if index >= names.size() or mode == Mode.ARENA:
		return 0.0
	# Some fights in the story make one fighter much stronger.
	var gifts: Dictionary = fight.get("gifts", Creatures.info(names[index])["gifts"])
	return float(gifts.get(name, 0.0))


## What somebody in the team does for everybody, as long as they are still standing.
## Not in the arena, and not in fights that bring their own team.
func party(name: String) -> float:
	var best: float = 0.0
	if mode == Mode.ARENA or fight.has("team"):
		return best
	for i: int in names.size():
		if health[i] > 0.0:
			best = maxf(best, float(Creatures.info(names[i])["party"].get(name, 0.0)))
	return best


## What a charm does, or 0. Not in the arena, and not while learning.
func charm(name: String) -> float:
	return 0.0 if mode == Mode.ARENA or intro else float(perks.get(name, 0.0))


## Uses a charm, if it has been long enough since the last time.
func _use_charm(name: String, wait: float) -> bool:
	if charm(name) <= 0.0 or float(charm_waits.get(name, 0.0)) > 0.0:
		return false
	charm_waits[name] = wait
	return true


## Adds a player, who takes over a free fighter. Returns false if there is no room.
func join() -> bool:
	if is_over() or players.size() >= MAX_PLAYERS:
		return false
	var index: int = _free_fighter()
	if index < 0:
		if team.size() >= MAX_PLAYERS:
			return false
		# The intro has only one fighter, so a new player brings another.
		index = team.size()
		if names.is_empty():
			team.append(index)
		else:
			# A small team: two players can be the same creature.
			names.append(names[players.size() % names.size()])
			team.append(int(Creatures.info(names[index])["affinity"]))
		health.append(health_of(index))
		bonus = Rules.team_bonus(team)
	var player: Player = Player.new()
	player.active = index
	player.position = players[0].position + JOIN_OFFSETS[players.size()]
	player.invulnerable_time = REVIVE_INVULNERABLE
	players.append(player)
	if mode == Mode.ARENA:
		player.position = ARENA_SPOTS[players.size() - 1]
		player.face = -1.0 if player.position.x > VIEW_WIDTH * 0.5 else 1.0
	_move_player(player, Vector2.ZERO)
	return true


## A living fighter that nobody is using, or -1.
func _free_fighter() -> int:
	for i: int in team.size():
		if _is_free(i):
			return i
	return -1


func _is_free(index: int) -> bool:
	return health[index] > 0.0 and not players.any(func(player: Player) -> bool: return player.active == index)


func _can_act(player: Player) -> bool:
	return not player.down and player.stun_time <= 0.0 and not is_over()


## Nothing left to fight here, and more of the street ahead.
func can_go_on() -> bool:
	return enemies.is_empty() and not cleared and not is_over() and mode != Mode.ARENA


func _spawn_gang() -> void:
	var plan: Dictionary = gangs()[gang]
	gang += 1
	var kinds: Array[Kind] = []
	for i: int in ceili(int(plan["grunts"]) * (1.0 + GANG_PER_PLAYER * (players.size() - 1))):
		kinds.append(Kind.GRUNT)
	for i: int in int(plan["brutes"]):
		kinds.append(Kind.BRUTE)
	for i: int in int(plan.get("shields", 0)):
		kinds.append(Kind.SHIELD)
	for i: int in int(plan.get("throwers", 0)):
		kinds.append(Kind.THROWER)
	for i: int in int(plan.get("bosses", 0)):
		kinds.append(Kind.BOSS)
		_add_things()
	_walk_in(kinds)


func _add_things() -> void:
	var wanted: Array = fight.get("boss", {}).get("things", [])
	for i: int in wanted.size():
		var thing: Thing = Thing.new()
		thing.name = wanted[i]
		thing.position = THING_SPOTS[i] + Vector2(camera_x, 0)
		things.append(thing)


func _walk_in(kinds: Array[Kind]) -> void:
	var count: int = kinds.size()
	for i: int in count:
		var enemy: Enemy = Enemy.new()
		enemy.kind = kinds[i]
		match enemy.kind:
			Kind.BRUTE:
				enemy.max_health = BRUTE_HEALTH
			Kind.SHIELD:
				enemy.max_health = SHIELD_HEALTH
			Kind.BOSS:
				enemy.plan = fight.get("boss", BOSS_PLAN)
				enemy.nerve = NERVE + tier
				enemy.max_health = float(enemy.plan["health"]) * (1.0 + BOSS_PER_PLAYER * (players.size() - 1))
		enemy.max_health += ENEMY_HEALTH_PER_GANG * (gang - 1)
		enemy.max_health *= TIER_HEALTH[tier]
		enemy.health = enemy.max_health
		# Every third one comes from behind.
		var from_left: bool = i % 3 == 2
		var depth: float = lerpf(FLOOR_TOP + 20.0, FLOOR_BOTTOM - 20.0, (i + 0.5) / count)
		# Some start further back, so that they don't walk in as one straight line.
		var back: float = lerpf(50.0, OFFSCREEN, float(i * 2 % count) / count)
		enemy.position = Vector2(camera_x + (-back if from_left else VIEW_WIDTH + back), depth)
		enemies.append(enemy)


func boss() -> Enemy:
	for enemy: Enemy in enemies:
		if enemy.kind == Kind.BOSS:
			return enemy
	return null


## One harmless enemy to practise attacking on, then two tougher ones that lunge.
func _spawn_intro() -> void:
	lesson = Lesson.ATTACK
	for at: Vector2 in [Vector2(420, 400), Vector2(640, 340), Vector2(640, 460)]:
		var enemy: Enemy = Enemy.new()
		enemy.position = at
		enemy.waiting = not enemies.is_empty()
		enemy.max_health = INTRO_TOUGH_HEALTH if enemy.waiting else ENEMY_HEALTH
		enemy.health = enemy.max_health
		enemies.append(enemy)


func _wake_waiting() -> void:
	lesson = Lesson.DODGE
	for i: int in enemies.size():
		enemies[i].waiting = false
		# Take turns, so one dodge never has to beat two lunges.
		enemies[i].attack_wait = ENEMY_SPAWN_WAIT + INTRO_STAGGER * i


## Lost. An arena match has a winner instead.
func is_over() -> bool:
	return mode != Mode.ARENA and not cleared and health.max() <= 0.0


func update(delta: float) -> void:
	if is_over():
		return
	# A landed hit stops the whole fight for a moment.
	if freeze_time > 0.0:
		freeze_time -= delta
		return
	for player: Player in players:
		_update_player(player, delta)
	_update_popups(delta)
	veil_time = maxf(0.0, veil_time - delta)
	snack_wait = maxf(0.0, snack_wait - delta)
	combo_message_time = maxf(0.0, combo_message_time - delta)
	for combo: String in combo_cooldowns:
		combo_cooldowns[combo] = maxf(0.0, float(combo_cooldowns[combo]) - delta)
	shout_time = maxf(0.0, shout_time - delta)
	for enemy: Enemy in enemies:
		_update_enemy(enemy, delta)
	_update_dangers(delta)
	_spread_out(delta)
	_clear_defeated()
	_collect_pickups()
	if mode == Mode.ARENA:
		_update_arena(delta)
		return
	_update_party(delta)
	_update_charms(delta)
	_update_revives(delta)
	_update_camera(delta)


## The last player standing wins the round. The first to enough rounds wins the match.
func _update_arena(delta: float) -> void:
	if cleared or players.size() < 2:
		return
	if arena_wait > 0.0:
		arena_wait -= delta
		if arena_wait <= 0.0:
			_new_round()
		return
	var standing: Array[Player] = players.filter(func(player: Player) -> bool: return not player.down)
	if standing.size() > 1:
		return
	arena_wait = ARENA_PAUSE
	if standing.size() == 1:
		standing[0].wins += 1
		if standing[0].wins >= wins_needed:
			champion = players.find(standing[0])
			cleared = true


func _new_round() -> void:
	for i: int in health.size():
		health[i] = health_of(i)
	for i: int in players.size():
		var fresh: Player = Player.new()
		fresh.active = players[i].active
		fresh.wins = players[i].wins
		fresh.position = ARENA_SPOTS[i]
		fresh.face = -1.0 if fresh.position.x > VIEW_WIDTH * 0.5 else 1.0
		players[i] = fresh


func _update_player(player: Player, delta: float) -> void:
	if player.is_airborne():
		player.height = maxf(0.0, player.height + player.rise * delta)
		player.rise = player.rise - GRAVITY * delta if player.height > 0.0 else 0.0
		if not player.is_airborne() and not player.down:
			_land_like_a_hero(player)
	player.hurt_time = maxf(0.0, player.hurt_time - delta)
	player.chilli_time = maxf(0.0, player.chilli_time - delta)
	player.stun_time = maxf(0.0, player.stun_time - delta)
	if player.knockback != 0.0:
		_move_player(player, Vector2(player.knockback * delta, 0.0))
		player.knockback = move_toward(player.knockback, 0.0, KNOCKBACK_FRICTION * delta)
	if player.down:
		return
	player.still_time = 0.0 if player.move != Vector2.ZERO else player.still_time + delta
	_have_tea(player, delta)
	if player.tied_time > 0.0:
		player.tied_time -= delta
	elif player.dodge_time > 0.0:
		_move_player(player, player.facing * DODGE_SPEED * minf(delta, player.dodge_time))
		_run_with_scissors(player)
	elif player.heavy_time <= 0.0 and player.stun_time <= 0.0:
		if player.move != Vector2.ZERO:
			player.facing = player.move.normalized()
		if player.move.x != 0.0:
			player.face = signf(player.move.x)
		_move_player(player, player.move.limit_length(1.0) * MOVE_SPEED * (1.0 + _more(player.active, "speed")) * delta)
	player.dodge_time = maxf(0.0, player.dodge_time - delta)
	player.dodge_wait = maxf(0.0, player.dodge_wait - delta)
	player.invulnerable_time = maxf(0.0, player.invulnerable_time - delta)
	player.swing_time = maxf(0.0, player.swing_time - delta)
	player.attack_wait = maxf(0.0, player.attack_wait - delta)
	player.string_time = maxf(0.0, player.string_time - delta)
	if player.heavy_time > 0.0:
		player.heavy_time -= delta
		if player.heavy_time <= 0.0:
			_strike(player, HEAVY_POWER, HEAVY_LIFT)
	player.swap_wait = maxf(0.0, player.swap_wait - delta)
	if player.swap_wait <= 0.0 and player.queued_swap >= 0:
		var index: int = player.queued_swap
		player.queued_swap = -1
		_swap(player, index)


func _heal(index: int, amount: float) -> void:
	if health[index] > 0.0 and amount > 0.0:
		health[index] = maxf(health[index], minf(health_of(index), health[index] + amount))


## The fighter's own gift, help after losing, and how good they have become, together.
func _more(index: int, name: String) -> float:
	var more: float = float(perks.get(name, 0.0)) + _gift(index, name)
	if index < names.size():
		more += float(form.get(names[index], {}).get(name, 0.0))
	if name == "damage":
		more += Creatures.LEVEL_DAMAGE * (_level(index) - 1) + LEVEL_POWER * growth
	elif name == "speed":
		more += LEVEL_SPEED * growth
	return more


## What the team does by itself, every now and then. Nothing happens between gangs.
func _update_party(delta: float) -> void:
	alarm_wait = maxf(0.0, alarm_wait - delta)
	morning_wait = maxf(0.0, morning_wait - delta)
	lantern_time = maxf(0.0, lantern_time - delta)
	if lantern_time > 0.0:
		for player: Player in players:
			_heal(player.active, LANTERN_HEAL * delta)
	if party("fetch") > 0.0:
		for pickup: Pickup in pickups:
			_fetch(pickup, delta)
	var awake: Array[Enemy] = enemies.filter(_can_be_scared)
	if party("yawn") > 0.0 and not awake.is_empty():
		yawn_wait += delta
		if yawn_wait >= party("yawn"):
			yawn_wait = 0.0
			_stop_still(awake[rng.randi_range(0, awake.size() - 1)], SLEEP_TIME, "Zzz")
	if party("lantern") > 0.0 and not enemies.is_empty():
		lantern_wait += delta
		if lantern_wait >= party("lantern"):
			lantern_wait = 0.0
			lantern_time = LANTERN_TIME
			remark(players[0].position - Vector2(0, 60), "Hold this for a minute")


## Biscuit brings it to whoever is nearest. Food only goes to somebody who is hurt.
func _fetch(pickup: Pickup, delta: float) -> void:
	var nearest: Player = null
	for player: Player in players:
		if player.down or pickup.loot == Loot.FOOD and health[player.active] >= health_of(player.active):
			continue
		if nearest == null or pickup.position.distance_to(player.position) < pickup.position.distance_to(nearest.position):
			nearest = player
	if nearest != null:
		pickup.position = pickup.position.move_toward(nearest.position, FETCH_SPEED * delta)


## Small, on the screen, still standing, and not frozen yet.
func _can_be_scared(enemy: Enemy) -> bool:
	return not _is_big(enemy) and enemy.health > 0.0 and enemy.arrived and not enemy.waiting and enemy.can_be_hit() and enemy.frozen_time <= 0.0


func _stop_still(enemy: Enemy, time: float, text: String) -> void:
	enemy.frozen_time = time
	enemy.windup_time = 0.0
	enemy.lunge_time = 0.0
	remark(enemy.position - Vector2(0, 30), text)


## Ah Fook says it. Whoever swaps in knocks over the small ones and hurts the rest.
func _say_good_morning(player: Player) -> void:
	var near: Array[Enemy] = _around(player)
	if party("morning") <= 0.0 or morning_wait > 0.0 or near.is_empty():
		return
	morning_wait = party("morning")
	remark(player.position - Vector2(0, 60), "Good morning!")
	_knock_over(near, player, MORNING_DAMAGE)


## Dumpling honks when somebody is nearly down.
func _raise_alarm(player: Player) -> void:
	if party("alarm") <= 0.0 or alarm_wait > 0.0 or health[player.active] > health_of(player.active) * ALARM_HEALTH:
		return
	alarm_wait = party("alarm")
	remark(player.position - Vector2(0, 60), "HONK!")
	for enemy: Enemy in enemies:
		if not _is_big(enemy) and enemy.position.distance_to(player.position) < ALARM_RANGE:
			enemy.windup_time = 0.0
			enemy.lunge_time = 0.0
			_knock_back(enemy, player, HONK_KNOCKBACK)


## With Pip around, an enemy that misses hits whoever stands next to it.
func _hit_a_friend(enemy: Enemy) -> void:
	if party("scapegoat") <= 0.0 or _is_big(enemy):
		return
	for other: Enemy in enemies:
		var gap: Vector2 = (enemy.position - other.position).abs()
		if other != enemy and other.can_be_hit() and not other.waiting and gap.x <= ENEMY_REACH * 1.5 and gap.y <= ENEMY_DEPTH * 1.5:
			_damage_enemy(other, party("scapegoat"), -1)
			remark(other.position - Vector2(0, 60), "It wasn’t Pip")
			return


## Mabel doesn't even have to do anything.
func _scare_the_next(fallen: Enemy) -> void:
	if party("fear") <= 0.0:
		return
	var next: Enemy = null
	for enemy: Enemy in enemies.filter(_can_be_scared):
		var far: float = enemy.position.distance_to(fallen.position)
		if far < FEAR_RANGE and (next == null or far < next.position.distance_to(fallen.position)):
			next = enemy
	if next != null:
		_stop_still(next, party("fear"), "Eek!")


## Everything that charms do by themselves.
func _update_charms(delta: float) -> void:
	for name: String in charm_waits:
		charm_waits[name] = maxf(0.0, float(charm_waits[name]) - delta)
	rope_time = maxf(0.0, rope_time - delta)
	_update_puddle(delta)
	_update_susan(delta)
	for enemy: Enemy in enemies:
		if charm("tax") > 0.0 and enemy.arrived and not enemy.has_bowed and enemy.kind != Kind.BOSS:
			enemy.has_bowed = true
			_owe(enemy, int(charm("tax")))
			_stop_still(enemy, BOW_TIME, "Your Majesty!")
	var small: Array[Enemy] = enemies.filter(_can_be_scared)
	if not small.is_empty() and _use_charm("lunch", charm("lunch")):
		var hungry: Enemy = small[rng.randi_range(0, small.size() - 1)]
		hungry.health = 0.0
		remark(hungry.position, "Ooh, lunch! Bye!")
	_bump_heads()
	_throw_tomato()


## The two small ones that are closest to each other reach for the same button.
func _bump_heads() -> void:
	var small: Array[Enemy] = enemies.filter(_can_be_scared)
	var pair: Array[Enemy] = []
	var gap: float = BONK_RANGE
	for i: int in small.size() if charm("bonk") > 0.0 else 0:
		for j: int in range(i + 1, small.size()):
			if small[i].position.distance_to(small[j].position) < gap:
				gap = small[i].position.distance_to(small[j].position)
				pair = [small[i], small[j]]
	if pair.is_empty() or not _use_charm("bonk", charm("bonk")):
		return
	var middle: Vector2 = (pair[0].position + pair[1].position) * 0.5
	remark(middle - Vector2(0, 50), "Ooh, a crown! Bonk.")
	for enemy: Enemy in pair:
		_fling(enemy, 0.0, 0.0, FINISHER_LIFT)
		# Just fast enough to meet in the middle.
		enemy.knockback = enemy.position.direction_to(middle) * sqrt(2.0 * KNOCKBACK_FRICTION * enemy.position.distance_to(middle))
		_damage_enemy(enemy, BONK_DAMAGE, -1)


func _throw_tomato() -> void:
	var biggest: Enemy = null
	for enemy: Enemy in enemies:
		if _is_here(enemy) and (biggest == null or enemy.health > biggest.health):
			biggest = enemy
	if biggest == null or not _use_charm("tomato", charm("tomato")):
		return
	_damage_enemy(biggest, TOMATO_DAMAGE, -1)
	remark(biggest.position - Vector2(0, 30), "SPLAT")
	if not _is_big(biggest):
		biggest.windup_time = 0.0
		biggest.lunge_time = 0.0


## She rolls along the street from the left, wherever the nearest enemy is standing.
func _update_susan(delta: float) -> void:
	if susan == Vector2.INF:
		var first: Enemy = _nearest_enemy(players[0].position)
		if first == null or not _use_charm("susan", charm("susan")):
			return
		susan = Vector2(camera_x, first.position.y)
		met_susan.clear()
		remark(susan + Vector2(20, 0), "Susan!")
	susan.x += SUSAN_SPEED * delta
	for enemy: Enemy in enemies:
		var gap: Vector2 = (enemy.position - susan).abs()
		if met_susan.has(enemy) or not _is_here(enemy) or gap.x > SUSAN_REACH.x or gap.y > SUSAN_REACH.y:
			continue
		met_susan.append(enemy)
		_owe(enemy, 1)
		_damage_enemy(enemy, SUSAN_DAMAGE, -1)
		if not _is_big(enemy):
			_fling(enemy, 1.0, COMBO_KNOCKBACK, FINISHER_LIFT)
	if susan.x > camera_x + VIEW_WIDTH + EDGE:
		susan = Vector2.INF


## Everybody slips on it once.
func _update_puddle(delta: float) -> void:
	puddle_time = maxf(0.0, puddle_time - delta)
	if puddle_time <= 0.0:
		return
	for enemy: Enemy in enemies:
		var gap: Vector2 = (enemy.position - puddle).abs()
		if slipped.has(enemy) or not _is_here(enemy) or enemy.is_airborne() or gap.x > PUDDLE_REACH.x or gap.y > PUDDLE_REACH.y:
			continue
		slipped.append(enemy)
		_damage_enemy(enemy, charm("spill"), -1)
		remark(enemy.position - Vector2(0, 30), "Whoops")
		if not _is_big(enemy):
			_fling(enemy, -enemy.face, HIT_KNOCKBACK, FINISHER_LIFT)


func _have_tea(player: Player, delta: float) -> void:
	player.tea_wait = maxf(0.0, player.tea_wait - delta)
	if charm("rest") <= 0.0 or player.still_time < REST_AFTER or player.tied_time > 0.0 or player.tea_wait > 0.0:
		return
	if player.still_time - delta < REST_AFTER and health[player.active] < health_of(player.active):
		remark(player.position - Vector2(0, 30), "Take your time")
	_heal(player.active, charm("rest") * delta)


func _run_with_scissors(player: Player) -> void:
	if charm("cut") <= 0.0:
		return
	for enemy: Enemy in enemies:
		var gap: Vector2 = (enemy.position - player.position).abs()
		if player.cut.has(enemy) or not _is_here(enemy) or gap.x > CUT_REACH.x or gap.y > CUT_REACH.y:
			continue
		if player.cut.is_empty():
			remark(player.position - Vector2(0, 50), "I’M ALIVE")
		player.cut.append(enemy)
		_damage_enemy(enemy, charm("cut"), team[player.active])


func _land_like_a_hero(player: Player) -> void:
	var near: Array[Enemy] = _around(player)
	if near.is_empty() or not _use_charm("landing", LANDING_WAIT):
		return
	remark(player.position - Vector2(0, 60), "Ta-da!")
	_knock_over(near, player, charm("landing"))


## Still standing, and close to the player, on both sides.
func _around(player: Player) -> Array[Enemy]:
	return enemies.filter(func(enemy: Enemy) -> bool:
		var gap: Vector2 = (enemy.position - player.position).abs()
		return enemy.health > 0.0 and not enemy.waiting and enemy.can_be_hit() and gap.x <= MORNING_RANGE.x and gap.y <= MORNING_RANGE.y)


## Small ones fall over, and big ones are only hurt.
func _knock_over(near: Array[Enemy], player: Player, damage: float) -> void:
	for enemy: Enemy in near:
		_damage_enemy(enemy, damage, team[player.active])
		if not _is_big(enemy):
			_throw(enemy, player, FINISHER_LIFT)


func _owe(enemy: Enemy, crowns: int) -> void:
	enemy.owes = mini(enemy.owes + crowns, MAX_OWED[enemy.kind])


## Still standing, and where everybody can see it.
func _is_here(enemy: Enemy) -> bool:
	return enemy.arrived and enemy.health > 0.0 and not enemy.waiting and enemy.can_be_hit()


func _nearest_enemy(at: Vector2, other_than: Enemy = null, furthest: float = INF) -> Enemy:
	var nearest: Enemy = null
	for enemy: Enemy in enemies:
		var far: float = enemy.position.distance_to(at)
		if enemy != other_than and _is_here(enemy) and far < furthest:
			nearest = enemy
			furthest = far
	return nearest


## What charms do with a light or heavy attack that got through.
func _hit_with_charms(enemy: Enemy, player: Player, damage: float, is_heavy: bool) -> void:
	pokes += 1
	if charm("poke") > 0.0 and pokes % POKE_HITS == 0:
		_damage_enemy(enemy, charm("poke"), team[player.active])
		remark(enemy.position - Vector2(0, 30), "Ow! My bottom!")
		if not _is_big(enemy):
			_throw(enemy, player, JUGGLE_LIFT)
	var other: Enemy = _nearest_enemy(enemy.position, enemy, ROPE_RANGE) if charm("tied") > 0.0 else null
	if other != null:
		_damage_enemy(other, damage * charm("tied"), team[player.active])
		rope = [enemy.position, other.position]
		rope_time = FLASH_TIME * 2.0
	if is_heavy and charm("plant") > 0.0 and not _is_big(enemy) and enemy.is_airborne():
		enemy.is_planted = true


## Returns true if a charm stops the hit before it hurts anybody.
func _saved_by_a_charm(player: Player) -> bool:
	if charm("decoy") > 0.0 and rng.randf() < charm("decoy"):
		remark(player.position - Vector2(0, 40), "They hit the hat")
	elif _use_charm("crust", charm("crust")):
		remark(player.position - Vector2(0, 40), "Crunch")
	else:
		return false
	player.invulnerable_time = maxf(player.invulnerable_time, HURT_INVULNERABLE)
	return true


func _update_dangers(delta: float) -> void:
	for thing: Thing in things:
		thing.wait = maxf(0.0, thing.wait - delta)
	for i: int in range(dangers.size() - 1, -1, -1):
		dangers[i].time -= delta
		if dangers[i].time <= 0.0:
			var danger: Danger = dangers[i]
			dangers.remove_at(i)
			_land(danger)


func _add_danger(source: Enemy, at: Vector2, damage: float) -> void:
	var danger: Danger = Danger.new()
	danger.source = source
	danger.position = at.clamp(Vector2(camera_x + EDGE, FLOOR_TOP), Vector2(camera_x + VIEW_WIDTH - EDGE, FLOOR_BOTTOM))
	danger.damage = damage * TIER_DAMAGE[tier]
	danger.ties = bool(source.plan.get("tie", false))
	if source.kind == Kind.BOSS:
		danger.reach = DANGER_REACH * 1.4
	dangers.append(danger)


func _land(danger: Danger) -> void:
	for player: Player in players:
		var gap: Vector2 = (danger.position - player.position).abs()
		if gap.x > danger.reach.x or gap.y > danger.reach.y or player.down:
			continue
		if player.height > JUMP_CLEARS or player.invulnerable_time > 0.0:
			continue
		var returned: float = _gift(player.active, "returns")
		if returned > 0.0 and enemies.has(danger.source):
			_add_popup(player.position, "Returned")
			_damage_enemy(danger.source, returned, team[player.active])
			player.invulnerable_time = HURT_INVULNERABLE
			continue
		if _use_charm("umbrella", charm("umbrella")):
			remark(player.position - Vector2(0, 40), "Not on me")
			player.invulnerable_time = HURT_INVULNERABLE
			var unlucky: Enemy = _nearest_enemy(player.position)
			if unlucky != null:
				_damage_enemy(unlucky, UMBRELLA_DAMAGE, -1)
			continue
		if damage_player(player, danger.damage, danger.source) and danger.ties and not player.down:
			player.tied_time = TIED_TIME
			player.heavy_time = 0.0
	if enemies.has(danger.source) and danger.source.plan.get("trick", "") == "lure":
		for thing: Thing in things:
			var gap: Vector2 = (danger.position - thing.position).abs()
			if thing.wait <= 0.0 and gap.x <= THING_RANGE.x and gap.y <= THING_RANGE.y:
				thing.wait = THING_WAIT
				_trick(danger.source, thing.name + "!")
				return


## The trick worked: the boss is hurt, and stunned for a while.
func _trick(enemy: Enemy, text: String, share: float = TRICK_SHARE, stun: float = OPEN_TIME) -> void:
	_chip(enemy, text, share)
	enemy.windup_time = 0.0
	enemy.lunge_time = 0.0
	enemy.open_time = stun
	enemy.trick_wait = TRICK_WAIT


## Takes health off without stopping the attack.
func _chip(enemy: Enemy, text: String, share: float) -> void:
	tricks_done += 1
	enemy.health -= enemy.max_health * share
	enemy.flash_time = FLASH_TIME
	freeze_time = maxf(freeze_time, COMBO_FREEZE)
	_add_popup(enemy.position - Vector2(0, 120), text)


func _update_revives(delta: float) -> void:
	for fallen: Player in players:
		if not fallen.down:
			continue
		if not players.any(_is_helping.bind(fallen)):
			fallen.revive_time = 0.0
			continue
		fallen.revive_time += delta
		if fallen.revive_time >= REVIVE_TIME:
			fallen.down = false
			fallen.revive_time = 0.0
			fallen.invulnerable_time = REVIVE_INVULNERABLE
			health[fallen.active] = REVIVE_HEALTH


func _is_helping(player: Player, fallen: Player) -> bool:
	var gap: Vector2 = (player.position - fallen.position).abs()
	return not player.down and not player.is_airborne() and gap.x <= REVIVE_RANGE.x and gap.y <= REVIVE_RANGE.y


## The screen only ever scrolls forwards, and it stops while there is a gang to beat.
## It follows the middle of the group, and its edge pulls along anybody who lags behind.
func _update_camera(delta: float) -> void:
	if intro or not enemies.is_empty():
		return
	var limit: float = stage_length() - VIEW_WIDTH
	if gang < gangs().size():
		limit = gangs()[gang]["at"]
	var first: float = -INF
	var last: float = INF
	for player: Player in players:
		if not player.down:
			first = maxf(first, player.position.x)
			last = minf(last, player.position.x)
	var goal: float = clampf((first + last) * 0.5 - CAMERA_LEAD, camera_x, maxf(camera_x, limit))
	camera_x = move_toward(camera_x, goal, CAMERA_SPEED * delta)
	for player: Player in players:
		_move_player(player, Vector2.ZERO)
	if gang < gangs().size() and camera_x >= limit:
		_spawn_gang()


## The buttons. "who" is the number of the player pressing them, starting at 0.
func jump(who: int = 0) -> bool:
	var player: Player = players[who]
	if not _can_act(player) or player.is_airborne() or player.dodge_time > 0.0 or player.heavy_time > 0.0:
		return false
	if player.tied_time > 0.0:
		return false
	player.still_time = 0.0
	player.rise = JUMP_SPEED
	return true


## Dash in the direction held, or the last one moved in. Nothing hits you during it.
func dodge(who: int = 0) -> bool:
	var player: Player = players[who]
	if not _can_act(player) or player.dodge_wait > 0.0 or player.is_airborne() or player.tied_time > 0.0:
		return false
	if player.move != Vector2.ZERO:
		player.facing = player.move.normalized()
	if player.facing.x != 0.0:
		player.face = signf(player.facing.x)
	player.heavy_time = 0.0
	player.dodge_time = DODGE_TIME
	player.dodge_wait = DODGE_COOLDOWN
	player.invulnerable_time = maxf(player.invulnerable_time, DODGE_INVULNERABLE)
	player.still_time = 0.0
	player.cut.clear()
	dodges += 1
	if _use_charm("spill", PUDDLE_TIME):
		puddle = player.position
		puddle_time = PUDDLE_TIME
		slipped.clear()
	if lesson == Lesson.DODGE and enemies.any(_is_attacking):
		lesson = Lesson.NONE
	return true


func _is_attacking(enemy: Enemy) -> bool:
	return enemy.windup_time > 0.0 or enemy.lunge_time > 0.0


## A light attack. Three in a row end in a throw.
func attack(who: int = 0) -> int:
	var player: Player = players[who]
	if not _can_act(player) or player.attack_wait > 0.0 or player.dodge_time > 0.0 or player.heavy_time > 0.0:
		return 0
	player.still_time = 0.0
	if player.tied_time > 0.0:
		player.tied_time -= STRUGGLE
		player.attack_wait = ATTACK_COOLDOWN * 0.5
		return 0
	if player.string_time <= 0.0:
		player.string_step = 0
	player.string_step = player.string_step % STRING_LENGTH + 1
	var finisher: bool = player.string_step == STRING_LENGTH
	player.attack_wait = FINISHER_COOLDOWN if finisher else ATTACK_COOLDOWN
	player.string_time = 0.0 if finisher else STRING_WINDOW
	return _strike(player, FINISHER_POWER, FINISHER_LIFT) if finisher else _strike(player, 1.0, 0.0)


## Slow to start, but it throws enemies into the air. Getting hit first cancels it.
func heavy(who: int = 0) -> bool:
	var player: Player = players[who]
	if not _can_act(player):
		return false
	if _use_prompt(player):
		return true
	if player.is_airborne() or player.tied_time > 0.0:
		return false
	if player.attack_wait > 0.0 or player.dodge_time > 0.0 or player.heavy_time > 0.0:
		return false
	player.heavy_time = HEAVY_STARTUP
	player.attack_wait = HEAVY_COOLDOWN
	player.string_time = 0.0
	player.still_time = 0.0
	return true


## What the heavy button does right now, apart from a heavy attack. Empty for nothing.
func prompt() -> String:
	var big: Enemy = boss()
	if big == null or big.health <= 0.0 or big.open_time > 0.0 or not big.plan.has("prompt"):
		return ""
	match big.plan["trick"]:
		"coin":
			if coin != Vector2.INF or big.trick_wait > 0.0:
				return ""
			return "SHAKE STERLING" if coins_asked >= 3 else str(big.plan["prompt"])
		"still", "interrupt":
			return str(big.plan["prompt"]) if big.windup_time > 0.0 else ""
	return str(big.plan["prompt"]) if big.windup_time > 0.0 and big.move == "throw" and big.trick_wait <= 0.0 else ""


func _use_prompt(player: Player) -> bool:
	var big: Enemy = boss()
	if prompt() == "" or big.plan["trick"] in ["still", "interrupt"]:
		return false
	match big.plan["trick"]:
		"prompt":
			_trick(big, "Clang!")
		"ignored":
			big.trick_wait = TRICK_WAIT
			tricks_done += 1
			_add_popup(player.position, "Nobody even looks")
		"die":
			if big.windup_time <= DIE_WINDOW:
				player.invulnerable_time = maxf(player.invulnerable_time, 1.0)
				_trick(big, "Bread!")
			else:
				big.trick_wait = TRICK_WAIT
				_add_popup(player.position, "Too early")
				damage_player(player, DIE_EARLY_DAMAGE)
		"coin":
			coins_asked += 1
			tricks_done += 1
			big.trick_wait = 0.6
			if coins_asked >= 3:
				var far: float = 130.0 if big.position.x > camera_x + VIEW_WIDTH * 0.5 else VIEW_WIDTH - 130.0
				coin = Vector2(camera_x + far, 400.0)
	return true


func _strike(player: Player, power: float, lift: float) -> int:
	player.swing_time = FLASH_TIME
	var affinity: int = team[player.active]
	# Friends share the team's bonus, but rivals have to be equal.
	var bonus_power: float = 1.0 if mode == Mode.ARENA else float(bonus["attack_power"][affinity])
	var damage: float = ATTACK_DAMAGE * power * bonus_power * (1.0 + _more(player.active, "damage"))
	damage *= 1.0 + _gift(player.active, "fee") * mini(player.streak, MAX_FEE)
	if lantern_time > 0.0:
		damage *= LANTERN_POWER
	if player.chilli_time > 0.0:
		damage *= CHILLI_POWER
	if player.has_learned:
		damage *= 1.0 + party("lesson")
	var is_heavy: bool = lift >= HEAVY_LIFT
	if is_heavy:
		damage *= 1.0 + _gift(player.active, "bite")
		_sing(player)
	var further: float = 0.0
	var behind: float = ATTACK_BEHIND
	if is_heavy:
		var leap: float = _gift(player.active, "leap")
		further = maxf(HONK_REACH * _gift(player.active, "honk"), _gift(player.active, "charge"))
		behind = maxf(behind, leap)
		further = maxf(further, leap - ATTACK_REACH)
	player.swing = Vector2(behind, ATTACK_REACH + further)
	var hits: int = 0
	var has_landed: bool = false
	if mode == Mode.ARENA:
		for rival: Player in players:
			var can_be_hit: bool = not rival.down and rival.invulnerable_time <= 0.0
			if rival != player and can_be_hit and _in_reach(player, rival.position, rival.height):
				_hit_rival(player, rival, damage * ARENA_POWER, lift)
				hits += 1
	for enemy: Enemy in enemies:
		if not enemy.can_be_hit() or not _in_reach(player, enemy.position, enemy.height, further, behind):
			continue
		hits += 1
		if _is_blocked(enemy, player, lift):
			_add_popup(enemy.position, "Clank")
			continue
		has_landed = true
		player.streak += 1
		if party("interest") > 0.0 and player.streak % STREAK_PAYS == 0:
			coins += int(party("interest"))
			_add_popup(player.position - Vector2(0, 60), "+%d crowns" % int(party("interest")))
		_hit(enemy, player, damage, lift)
		if is_heavy:
			_hit_heavily(enemy, player)
		_hit_with_charms(enemy, player, damage, is_heavy)
	if has_landed:
		player.has_learned = false
	if is_heavy and hits > 0:
		_heal(player.active, _gift(player.active, "rest"))
		if _gift(player.active, "flash") > 0.0:
			veil_time = maxf(veil_time, _gift(player.active, "flash"))
	if is_heavy and _gift(player.active, "charge") > 0.0:
		player.facing = Vector2(player.face, 0.0)
		player.dodge_time = DODGE_TIME
		player.cut.clear()
	_clear_defeated()
	return hits


func _sing(player: Player) -> void:
	var song: float = _gift(player.active, "song")
	if song <= 0.0:
		return
	songs += 1
	for i: int in team.size():
		_heal(i, song)


func _hit_heavily(enemy: Enemy, player: Player) -> void:
	# Nothing but a combo stops a big one that is already attacking, and it can't be kept frozen.
	var is_busy: bool = _is_big(enemy) and _is_attacking(enemy)
	if _gift(player.active, "crow") > 0.0 and enemy.kind != Kind.BOSS and not is_busy and enemy.crow_wait <= 0.0:
		enemy.frozen_time = maxf(enemy.frozen_time, _gift(player.active, "crow"))
		enemy.crow_wait = CROW_WAIT if _is_big(enemy) else 0.0
	var loot: int = int(_gift(player.active, "steals"))
	if loot > 0 and enemy.stolen < POCKETS[enemy.kind]:
		enemy.stolen += 1
		coins += loot
		_add_popup(enemy.position - Vector2(0, 70), "+%d crowns" % loot)
	if _gift(player.active, "honk") <= 0.0:
		return
	if enemy.plan.get("trick", "") == "honk" and enemy.trick_wait <= 0.0:
		_trick(enemy, "HONK!", TRICK_SHARE, 1.5)
		is_busy = false
	if not is_busy:
		_knock_back(enemy, player, HONK_KNOCKBACK)


## Only a throw or a heavy attack gets past a shield, or a hit from behind.
func _is_blocked(enemy: Enemy, player: Player, lift: float) -> bool:
	if enemy.kind != Kind.SHIELD or lift > 0.0 or enemy.is_airborne() or enemy.frozen_time > 0.0:
		return false
	return not _is_attacking(enemy) and signf(player.position.x - enemy.position.x) == enemy.face


## In front of the player, at about the same depth and height.
func _in_reach(player: Player, at: Vector2, at_height: float, further: float = 0.0, behind: float = ATTACK_BEHIND) -> bool:
	var ahead: float = (at.x - player.position.x) * player.face
	return (
		ahead >= -behind and ahead <= ATTACK_REACH + further
		and absf(at.y - player.position.y) <= ATTACK_DEPTH
		and absf(at_height - player.height) <= ATTACK_HEIGHT
	)


## Light hits leave almost no safety, so they chain. A throw ends the chain.
func _hit_rival(player: Player, rival: Player, damage: float, lift: float) -> void:
	rival.invulnerable_time = 0.0
	damage_player(rival, damage)
	rival.invulnerable_time = ARENA_THROW_SAFETY if lift > 0.0 else ARENA_LIGHT_SAFETY
	rival.stun_time = ARENA_STUN
	rival.knockback = player.face * (COMBO_KNOCKBACK if lift > 0.0 else HIT_KNOCKBACK)
	rival.rise = maxf(rival.rise, lift)
	freeze_time = maxf(freeze_time, HIT_FREEZE)
	hits_landed += 1
	_add_popup(rival.position - Vector2(0, rival.height), str(roundi(damage)), team[player.active])


## The snack this player would eat next, or "" if the inventory is empty. Once there are none left of one kind, it is
## the next kind's turn.
func chosen_snack(who: int = 0) -> String:
	var all: Array = Goods.SNACKS.keys()
	var first: int = maxi(0, all.find(players[who].snack))
	for i: int in all.size():
		var id: String = all[(first + i) % all.size()]
		if int(pack.get(id, 0)) > 0:
			return id
	return ""


func next_snack(who: int = 0) -> void:
	var all: Array = Goods.SNACKS.keys()
	players[who].snack = all[(all.find(chosen_snack(who)) + 1) % all.size()]
	players[who].snack = chosen_snack(who)


## Nothing is wasted on somebody who doesn't need it.
func eat(who: int = 0) -> bool:
	var player: Player = players[who]
	var id: String = chosen_snack(who)
	if id == "" or snack_wait > 0.0 or cleared or not _can_act(player):
		return false
	match id:
		"bun":
			if health[player.active] >= health_of(player.active):
				remark(player.position - Vector2(0, 30), "Not hungry")
				return false
			_heal(player.active, BUN_HEAL)
		"cake":
			if range(team.size()).all(func(i: int) -> bool: return health[i] <= 0.0 or health[i] >= health_of(i)):
				remark(player.position - Vector2(0, 30), "Nobody’s hungry")
				return false
			for i: int in team.size():
				_heal(i, CAKE_HEAL)
		"chilli":
			if player.chilli_time > 0.0:
				return false
			player.chilli_time = CHILLI_TIME
		"coffee":
			if not _wake_somebody():
				remark(player.position - Vector2(0, 30), "Everybody’s awake")
				return false
	pack[id] = int(pack[id]) - 1
	player.snack = id
	snack_wait = SNACK_WAIT
	remark(player.position - Vector2(0, 30), str(Goods.SNACKS[id]["name"]) + "!")
	return true


## A friend on the floor comes first, and then a fighter who fell.
func _wake_somebody() -> bool:
	for player: Player in players:
		if player.down:
			player.down = false
			player.revive_time = 0.0
			player.invulnerable_time = REVIVE_INVULNERABLE
			health[player.active] = health_of(player.active) * COFFEE_HEALTH
			return true
	for i: int in team.size():
		if health[i] <= 0.0:
			health[i] = health_of(i) * COFFEE_HEALTH
			return true
	return false


## Only to a living fighter that no other player is using.
func swap(index: int, who: int = 0) -> bool:
	return _swap(players[who], index)


## The next free fighter along, for controllers.
func swap_next(step: int, who: int = 0) -> bool:
	for i: int in range(1, team.size()):
		var index: int = posmod(players[who].active + step * i, team.size())
		if _is_free(index):
			return _swap(players[who], index)
	return false


func _swap(player: Player, index: int) -> bool:
	if mode == Mode.ARENA or not _can_act(player) or index < 0 or index >= team.size() or not _is_free(index):
		return false
	if player.swap_wait > 0.0:
		if player.swap_wait <= SWAP_BUFFER:
			player.queued_swap = index
		return false
	player.queued_swap = -1
	player.active = index
	player.swap_wait = SWAP_COOLDOWN
	swaps += 1
	_confuse()
	_say_good_morning(player)
	if player.heavy_time <= 0.0:
		player.attack_wait = minf(player.attack_wait, SWAP_ATTACK_DELAY)
	return true


## A boss that copies people doesn't know who to be after a swap or a combo.
func _confuse() -> void:
	var big: Enemy = boss()
	if big != null and big.plan.get("trick", "") == "copy" and big.open_time <= 0.0 and big.trick_wait <= 0.0:
		_trick(big, "Who am I?", TRICK_SHARE * 0.6)
		big.trick_wait = TRICK_WAIT + OPEN_TIME


## Returns false if it landed on somebody else, or on a charm.
func damage_player(player: Player, amount: float, source: Enemy = null) -> bool:
	# Without a source, the player did it to themselves.
	if source != null and _saved_by_a_charm(player):
		return false
	amount *= 1.0 - charm("bounce")
	if _blames_somebody(player, amount):
		return false
	health[player.active] = maxf(0.0, health[player.active] - amount * maxf(0.2, 1.0 - _more(player.active, "guard")))
	player.streak = 0
	if source != null and enemies.has(source):
		if charm("fine") > 0.0:
			_owe(source, int(charm("fine")))
			remark(player.position - Vector2(0, 80), "You’ll pay for that")
		if charm("bounce") > 0.0 and not _is_big(source) and source.position.distance_to(player.position) < BOUNCE_RANGE:
			_throw(source, player, FINISHER_LIFT)
			remark(source.position - Vector2(0, 30), "Boing")
	var prickles: float = _gift(player.active, "prickles")
	if prickles > 0.0 and source != null and enemies.has(source):
		_damage_enemy(source, prickles, team[player.active])
	player.hurt_time = FLASH_TIME
	player.tea_wait = REST_HURT_WAIT
	player.heavy_time = 0.0
	player.invulnerable_time = maxf(player.invulnerable_time, HURT_INVULNERABLE)
	if health[player.active] > 0.0:
		_raise_alarm(player)
		if party("lesson") > 0.0 and not player.has_learned:
			player.has_learned = true
			remark(player.position - Vector2(0, 60), "Never again")
		return true
	var caught: float = party("catch")
	if caught > 0.0 and not has_caught:
		has_caught = true
		health[player.active] = caught
		player.invulnerable_time = REVIVE_INVULNERABLE
		remark(player.position - Vector2(0, 40), "Aldric’s got you")
		return true
	var next: int = -1 if mode == Mode.ARENA else _free_fighter()
	if next >= 0:
		player.active = next
	else:
		player.down = true
		player.dodge_time = 0.0
	return true


## With Cinnabar in the team, every third hit lands on whoever looks healthiest. Nobody falls from it.
func _blames_somebody(player: Player, amount: float) -> bool:
	var every: int = int(party("blame"))
	if every <= 0:
		return false
	hits_taken += 1
	if hits_taken % every != 0:
		return false
	var who: int = -1
	for i: int in names.size():
		if _is_free(i) and names[i] != "CINNABAR" and (who < 0 or health[i] > health[who]):
			who = i
	if who < 0:
		return false
	health[who] = maxf(minf(1.0, health[who]), health[who] - amount * maxf(0.2, 1.0 - _more(who, "guard")))
	player.invulnerable_time = maxf(player.invulnerable_time, HURT_INVULNERABLE)
	remark(player.position - Vector2(0, 40), names[who].capitalize() + " did it")
	return true


## A hit marks the enemy. Hitting it again with another affinity sets off the combo,
## and it doesn't matter which player does it.
func _hit(enemy: Enemy, by: Player, damage: float, lift: float) -> void:
	var affinity: int = team[by.active]
	hits_landed += 1
	var trick: String = enemy.plan.get("trick", "")
	if trick == "shame" and enemy.trick_wait <= 0.0:
		_chip(enemy, "CRACK", SHAME_SHARE)
		enemy.trick_wait = SHAME_WAIT
	elif trick == "interrupt" and enemy.windup_time > 0.0:
		_interrupt(enemy)
	_damage_enemy(enemy, damage, affinity)
	freeze_time = maxf(freeze_time, HIT_FREEZE)
	# Plain hits don't stop an attack that has started, and nothing but a combo stops a brute.
	if enemy.health <= 0.0:
		_throw(enemy, by, maxf(lift, FINISHER_LIFT))
	elif lift > 0.0 and not _is_big(enemy):
		_throw(enemy, by, lift)
	elif enemy.is_airborne():
		_throw(enemy, by, JUGGLE_LIFT)
	elif not _is_attacking(enemy) and enemy.kind != Kind.BOSS:
		_knock_back(enemy, by, HIT_KNOCKBACK)
	var combo: String = ""
	if enemy.mark_time > 0.0:
		combo = Rules.combo_for(enemy.mark, affinity)
	if combo != "" and float(combo_cooldowns.get(combo, 0.0)) <= 0.0:
		enemy.mark = -1
		enemy.mark_time = 0.0
		var cooldown: float = Rules.COMBO_COOLDOWN
		if combo == str(bonus["fast_combo"]):
			cooldown *= 0.5
		combos_done += 1
		var encore: int = int(party("encore"))
		if encore > 0 and combos_done % encore == 0:
			cooldown = 0.0
			remark(by.position - Vector2(0, 60), "Encore!")
		combo_cooldowns[combo] = cooldown
		_apply_combo(combo, enemy, by)
	else:
		enemy.mark = affinity
		enemy.mark_time = Rules.MARK_DURATION


func _is_big(enemy: Enemy) -> bool:
	return enemy.kind == Kind.BRUTE or enemy.kind == Kind.BOSS


## It never gets to the end of the sentence, and has to start a new one further away.
func _interrupt(enemy: Enemy) -> void:
	enemy.heard += 1
	if enemy.heard < enemy.nerve:
		return
	enemy.heard = 0
	enemy.nerve += 1
	_trick(enemy, "HONK!", 0.2, 0.0)
	enemy.attack_wait = 0.6
	enemy.position.x = camera_x + (120.0 if enemy.position.x > camera_x + VIEW_WIDTH * 0.5 else VIEW_WIDTH - 120.0)


func _apply_combo(combo: String, target: Enemy, by: Player) -> void:
	var power: float = float(bonus["combo_power"])
	last_combo = combo
	combo_message_time = 1.2
	freeze_time = maxf(freeze_time, COMBO_FREEZE)
	_stagger(target, by)
	_confuse()
	match combo:
		"Firestorm":
			for enemy: Enemy in _near(target.position):
				_damage_enemy(enemy, FIRESTORM_DAMAGE * power, Rules.Affinity.EMBER)
				_stagger(enemy, by)
		"Steam Veil":
			veil_time = 4.0 * power
		"Wildfire":
			target.burn_time = 4.0 * power
		"Frost Gust":
			target.frozen_time = 2.0 * power
		"Spring Rain":
			for i: int in team.size():
				_heal(i, SPRING_RAIN_HEAL * power)
		"Pollen Burst":
			for enemy: Enemy in _near(target.position):
				enemy.frozen_time = maxf(enemy.frozen_time, 1.5 * power)
				_stagger(enemy, by)


func _damage_enemy(enemy: Enemy, amount: float, affinity: int) -> void:
	if enemy.kind == Kind.BOSS:
		amount *= OPEN_POWER if enemy.open_time > 0.0 else float(enemy.plan.get("guard", 1.0))
		if amount <= 0.0:
			return
	enemy.health -= amount
	enemy.flash_time = FLASH_TIME
	_add_popup(enemy.position - Vector2(0, enemy.height), str(roundi(amount)), affinity)


## Combos knock an enemy away and cancel the attack it was making.
func _stagger(enemy: Enemy, by: Player) -> void:
	# Nothing stops a boss, except in the middle of a charge.
	if enemy.kind == Kind.BOSS and enemy.move != "charge" and enemy.windup_time > 0.0:
		return
	enemy.windup_time = 0.0
	enemy.lunge_time = 0.0
	enemy.attack_wait = maxf(enemy.attack_wait, ENEMY_STAGGER_WAIT)
	if _is_big(enemy):
		_knock_back(enemy, by, COMBO_KNOCKBACK)
	else:
		_throw(enemy, by, COMBO_LIFT)


## Sends an enemy up and away. It lands on its back.
func _throw(enemy: Enemy, by: Player, lift: float) -> void:
	var side: float = signf(enemy.position.x - by.position.x)
	_fling(enemy, by.face if side == 0.0 else side, COMBO_KNOCKBACK if lift < HEAVY_LIFT else HIT_KNOCKBACK, lift)


func _fling(enemy: Enemy, side: float, speed: float, lift: float) -> void:
	enemy.windup_time = 0.0
	enemy.lunge_time = 0.0
	enemy.knockback = Vector2(side * speed, 0.0)
	# Out of the ground again.
	if not enemy.is_airborne():
		enemy.is_planted = false
	if enemy.is_airborne():
		enemy.juggles += 1
		if enemy.juggles > JUGGLE_LIMIT:
			return
	enemy.rise = maxf(enemy.rise, lift)


func _knock_back(enemy: Enemy, by: Player, speed: float) -> void:
	var side: float = signf(enemy.position.x - by.position.x)
	enemy.knockback = Vector2((by.face if side == 0.0 else side) * speed, 0.0)


func _add_popup(at: Vector2, text: String, affinity: int = -1) -> FloatingText:
	var popup: FloatingText = FloatingText.new()
	# Stack numbers that would cover each other.
	for other: FloatingText in popups:
		if absf(other.position.x - at.x) < 30.0 and absf(other.position.y - at.y) < 18.0:
			at.y = other.position.y - 18.0
	popup.position = at
	popup.text = text
	popup.affinity = affinity
	popups.append(popup)
	return popup


## For jokes, which take longer to read. If a few of them say the same thing, one says it for everybody.
func remark(at: Vector2, text: String) -> void:
	for other: FloatingText in popups:
		var far: float = absf(other.position.x - at.x)
		if other.total < REMARK_TIME or far > REMARK_RANGE:
			continue
		if other.text == text:
			return
		if absf(other.position.y - at.y) < 26.0:
			at.y = other.position.y - 26.0
	var popup: FloatingText = _add_popup(at, text)
	popup.total = REMARK_TIME
	popup.time = REMARK_TIME


func _update_popups(delta: float) -> void:
	for i: int in range(popups.size() - 1, -1, -1):
		popups[i].time -= delta
		if popups[i].time <= 0.0:
			popups.remove_at(i)


func _move_player(player: Player, offset: Vector2) -> void:
	player.position = (player.position + offset).clamp(
		Vector2(camera_x + EDGE, FLOOR_TOP), Vector2(camera_x + VIEW_WIDTH - EDGE, FLOOR_BOTTOM)
	)


func _move_enemy(enemy: Enemy, offset: Vector2) -> void:
	var margin: float = -EDGE if enemy.arrived else OFFSCREEN
	var left: float = camera_x - margin
	var right: float = camera_x + VIEW_WIDTH + margin
	enemy.position = (enemy.position + offset).clamp(Vector2(left, FLOOR_TOP), Vector2(right, FLOOR_BOTTOM))
	if enemy.position.x >= camera_x + EDGE and enemy.position.x <= camera_x + VIEW_WIDTH - EDGE:
		enemy.arrived = true


## Nudges apart enemies that stand on the same spot.
func _spread_out(delta: float) -> void:
	for i: int in enemies.size():
		for j: int in range(i + 1, enemies.size()):
			var gap: Vector2 = enemies[j].position - enemies[i].position
			if absf(gap.x) < ENEMY_SPACING.x and absf(gap.y) < ENEMY_SPACING.y:
				var push: Vector2 = Vector2(0, (1.0 if gap.y >= 0.0 else -1.0) * ENEMY_SPEED * 0.5 * delta)
				for pair: Array in [[enemies[j], push], [enemies[i], -push]]:
					var enemy: Enemy = pair[0]
					if not enemy.waiting and not _is_attacking(enemy):
						_move_enemy(enemy, pair[1])


func _near(center: Vector2) -> Array[Enemy]:
	var found: Array[Enemy] = []
	for enemy: Enemy in enemies:
		if enemy.can_be_hit() and enemy.position.distance_to(center) <= AREA_RADIUS:
			found.append(enemy)
	return found


func _update_enemy(enemy: Enemy, delta: float) -> void:
	if enemy.waiting:
		return
	enemy.mark_time = maxf(0.0, enemy.mark_time - delta)
	enemy.crow_wait = maxf(0.0, enemy.crow_wait - delta)
	enemy.flash_time = maxf(0.0, enemy.flash_time - delta)
	enemy.slam_time = maxf(0.0, enemy.slam_time - delta)
	if enemy.burn_time > 0.0:
		enemy.burn_time -= delta
		enemy.health -= 6.0 * delta
	var knocked: bool = enemy.knockback != Vector2.ZERO
	if knocked:
		_move_enemy(enemy, enemy.knockback * delta)
		enemy.knockback = enemy.knockback.move_toward(Vector2.ZERO, KNOCKBACK_FRICTION * delta)
	if enemy.is_airborne():
		enemy.height = maxf(0.0, enemy.height + enemy.rise * delta)
		enemy.rise -= GRAVITY * delta
		if enemy.height <= 0.0:
			enemy.rise = 0.0
			enemy.juggles = 0
			if enemy.is_planted and enemy.health > 0.0:
				enemy.frozen_time = maxf(enemy.frozen_time, charm("plant"))
				remark(enemy.position, "Planted")
			else:
				enemy.down_time = DOWN_TIME
		return
	if enemy.down_time > 0.0:
		enemy.down_time -= delta
		return
	if enemy.frozen_time > 0.0:
		enemy.frozen_time -= delta
		return
	enemy.is_planted = false
	if enemy.kind == Kind.BOSS:
		enemy.trick_wait = maxf(0.0, enemy.trick_wait - delta)
		if enemy.open_time > 0.0:
			enemy.open_time -= delta
			return
		if coin != Vector2.INF:
			_fetch_coin(enemy, delta)
			return
	enemy.attack_wait = maxf(0.0, enemy.attack_wait - delta)
	if knocked:
		return
	var target: Player = _nearest_player(enemy)
	if target == null:
		return
	if not _is_attacking(enemy) and target.position.x != enemy.position.x:
		enemy.face = signf(target.position.x - enemy.position.x)
	if enemy.lunge_time > 0.0:
		_update_lunge(enemy, delta)
	elif enemy.windup_time > 0.0:
		enemy.windup_time -= delta
		if enemy.windup_time <= 0.0:
			if enemy.slams:
				_slam(enemy)
				return
			if enemy.kind == Kind.THROWER:
				_add_danger(enemy, target.position, THROWER_DAMAGE)
				enemy.attack_wait = ENEMY_ATTACK_COOLDOWN * 1.6
				return
			if enemy.kind == Kind.BOSS and enemy.move != "charge":
				_finish_move(enemy, target)
				return
			enemy.lunge_time = BOSS_LUNGE_TIME if enemy.kind == Kind.BOSS else ENEMY_LUNGE_TIME
			enemy.lunge_direction = 1.0 if target.position.x >= enemy.position.x else -1.0
	elif _can_start_attack(enemy, target):
		if enemy.kind == Kind.BOSS:
			_choose_move(enemy)
		enemy.windup_time = windup_of(enemy)
		windups_started += 1
	else:
		_approach(enemy, target, delta)


func windup_of(enemy: Enemy) -> float:
	if enemy.slams:
		return SLAM_WINDUP
	if enemy.kind != Kind.BOSS or enemy.move == "charge":
		return ENEMY_WINDUP
	return SPEAK_TIME[tier] if enemy.move == "speak" else BOSS_WINDUP


func _next_move(enemy: Enemy) -> String:
	var moves: Array = enemy.plan.get("moves", BOSS_PLAN["moves"])
	return moves[enemy.moves_made % moves.size()]


func _choose_move(enemy: Enemy) -> void:
	enemy.move = _next_move(enemy)
	enemy.slams = enemy.move == "slam"
	enemy.heard = 0
	var lines: Array = enemy.plan.get("say", [])
	if not lines.is_empty():
		shout = lines[enemy.moves_made % lines.size()]
		shout_time = SPEAK_TIME[tier] if enemy.move == "speak" else SHOUT_TIME
	enemy.moves_made += 1


func _finish_move(enemy: Enemy, target: Player) -> void:
	enemy.attack_wait = ENEMY_ATTACK_COOLDOWN
	match enemy.move:
		"throw":
			for player: Player in players:
				if not player.down:
					_add_danger(enemy, player.position, BOSS_DAMAGE)
		"drop":
			# One here and one there. Then it can't decide who to let out first.
			var far: float = -260.0 if target.position.x > camera_x + VIEW_WIDTH * 0.5 else 260.0
			_add_danger(enemy, target.position, BOSS_DAMAGE)
			_add_danger(enemy, Vector2(target.position.x + far, 400.0), BOSS_DAMAGE)
			_trick(enemy, "...", 0.05, OPEN_TIME)
		"hug":
			var restless: Array[Player] = players.filter(func(player: Player) -> bool:
				return not player.down and player.still_time < STILL_TIME)
			for player: Player in restless:
				if player.invulnerable_time <= 0.0:
					damage_player(player, BOSS_DAMAGE * TIER_DAMAGE[tier], enemy)
			if restless.is_empty():
				_trick(enemy, "SAFE.", TRICK_SHARE * 1.5, 2.0)
		"speak":
			# It got to the end, so the whole fight starts again.
			sentences += 1
			enemy.health = enemy.max_health
			enemy.nerve = NERVE + tier
			enemy.moves_made = 0
			_add_popup(enemy.position - Vector2(0, 120), "It starts again")


func _fetch_coin(enemy: Enemy, delta: float) -> void:
	enemy.windup_time = 0.0
	enemy.lunge_time = 0.0
	_move_enemy(enemy, enemy.position.move_toward(coin, COIN_SPEED * delta) - enemy.position)
	if enemy.position.distance_to(coin) < 20.0:
		coin = Vector2.INF
		enemy.open_time = OPEN_TIME
		enemy.trick_wait = TRICK_WAIT
		_add_popup(enemy.position - Vector2(0, 120), "A coin!")


## Hits everybody close by who has their feet on the ground.
func _slam(enemy: Enemy) -> void:
	enemy.slam_time = SLAM_TIME
	enemy.attack_wait = ENEMY_ATTACK_COOLDOWN
	freeze_time = maxf(freeze_time, COMBO_FREEZE)
	for player: Player in players:
		var gap: Vector2 = (enemy.position - player.position).abs()
		var near: bool = gap.x <= SLAM_RANGE.x and gap.y <= SLAM_RANGE.y
		if near and not player.down and player.height <= JUMP_CLEARS and player.invulnerable_time <= 0.0:
			damage_player(player, BOSS_DAMAGE * TIER_DAMAGE[tier], enemy)


func _nearest_player(enemy: Enemy) -> Player:
	var nearest: Player = null
	for player: Player in players:
		if player.down:
			continue
		if nearest == null or (
			enemy.position.distance_squared_to(player.position) < enemy.position.distance_squared_to(nearest.position)
		):
			nearest = player
	return nearest


func _can_start_attack(enemy: Enemy, target: Player) -> bool:
	if lesson == Lesson.ATTACK or enemy.attack_wait > 0.0:
		return false
	var gap: Vector2 = (enemy.position - target.position).abs()
	if enemy.kind == Kind.THROWER:
		return enemy.arrived and gap.x <= THROWER_RANGE.x and gap.y <= THROWER_RANGE.y
	if enemy.kind == Kind.BOSS and enemy.arrived and not _next_move(enemy) in ["slam", "charge"]:
		return true
	if enemy.kind == Kind.BOSS and bool(enemy.plan.get("stays", false)):
		return enemy.arrived
	if gap.x > (BOSS_RANGE if enemy.kind == Kind.BOSS else ENEMY_LUNGE_RANGE) or gap.y > ENEMY_DEPTH * 0.5:
		return false
	return enemies.filter(_is_attacking).size() < MAX_ATTACKERS + players.size() - 1


## Walk up beside the player, on whichever side the enemy is already on.
func _approach(enemy: Enemy, target: Player, delta: float) -> void:
	var side: float = 1.0 if enemy.position.x >= target.position.x else -1.0
	var goal: Vector2 = target.position + Vector2(side * ENEMY_LUNGE_RANGE * 0.7, 0.0)
	if enemy.kind == Kind.THROWER:
		goal = target.position + Vector2(side * THROWER_DISTANCE, 0.0)
	var speed: float = [ENEMY_SPEED, BRUTE_SPEED, BOSS_SPEED, ENEMY_SPEED, ENEMY_SPEED][enemy.kind]
	if bool(enemy.plan.get("stays", false)):
		# It only walks on, and then stays where it is.
		if enemy.position.x <= camera_x + VIEW_WIDTH - 150.0:
			return
		goal = Vector2(camera_x + VIEW_WIDTH - 160.0, 400.0)
	# Nobody waits outside the screen, where they can't be reached.
	goal.x = clampf(goal.x, camera_x + EDGE + 10.0, camera_x + VIEW_WIDTH - EDGE - 10.0)
	if absf(enemy.position.x - target.position.x) > ENEMY_RUN_RANGE:
		speed *= ENEMY_RUN
	_move_enemy(enemy, enemy.position.move_toward(goal, speed * delta) - enemy.position)


## The lunge is straight along the street, so stepping aside, jumping or dodging beats it.
func _update_lunge(enemy: Enemy, delta: float) -> void:
	_move_enemy(enemy, Vector2(enemy.lunge_direction * ENEMY_LUNGE_SPEED * minf(delta, enemy.lunge_time), 0.0))
	enemy.lunge_time -= delta
	var has_hit: bool = false
	for player: Player in players:
		if enemy.lunge_time <= 0.0 or not _touches(enemy, player) or player.invulnerable_time > 0.0:
			continue
		enemy.lunge_time = 0.0
		# Steam Veil makes half of the attacks miss.
		if veil_time <= 0.0 or rng.randf() >= 0.5:
			damage_player(player, [ENEMY_DAMAGE, BRUTE_DAMAGE, BOSS_DAMAGE, ENEMY_DAMAGE, ENEMY_DAMAGE][enemy.kind] * TIER_DAMAGE[tier], enemy)
			has_hit = true
		else:
			_add_popup(player.position, "Miss")
	if enemy.lunge_time <= 0.0:
		enemy.attack_wait = ENEMY_ATTACK_COOLDOWN
		if not has_hit:
			_hit_a_friend(enemy)


func _touches(enemy: Enemy, player: Player) -> bool:
	var gap: Vector2 = (enemy.position - player.position).abs()
	var reach: Vector2 = BOSS_REACH if enemy.kind == Kind.BOSS else Vector2(ENEMY_REACH, ENEMY_DEPTH)
	return not player.down and gap.x <= reach.x and gap.y <= reach.y and player.height <= JUMP_CLEARS


## Beaten enemies finish their fall first, then leave something behind.
func _clear_defeated() -> void:
	var had_enemies: bool = not enemies.is_empty()
	var big: Enemy = boss()
	if big != null and not big.called_help and big.health > 0.0 and big.health <= big.max_health * 0.5:
		big.called_help = true
		var friends: Array[Kind] = []
		for i: int in int(big.plan.get("help", BOSS_PLAN["help"])):
			friends.append(Kind.GRUNT)
		_walk_in(friends)
	for i: int in range(enemies.size() - 1, -1, -1):
		var enemy: Enemy = enemies[i]
		if enemy.health <= 0.0 and not enemy.is_airborne():
			_drop_loot(enemy)
			enemies.remove_at(i)
			_scare_the_next(enemy)
			beaten += 1
			if charm("soup") > 0.0 and rng.randf() < 1.0 / charm("soup"):
				_add_pickup(enemy.position, Loot.FOOD)
				remark(enemy.position, "Soup!")
			_grow()
	if enemies.is_empty():
		if had_enemies and not is_over() and (intro or gang == gangs().size()):
			cleared = true
			lesson = Lesson.NONE
			_take_everything_left()
	elif enemies.all(func(enemy: Enemy) -> bool: return enemy.waiting):
		_wake_waiting()


## Somebody who stops thinking gets better with every one that falls.
func _grow() -> void:
	if not fight.has("grows"):
		return
	growth = clampi(1 + 98 * beaten / maxi(1, _gang_total()), 1, 99)


func _gang_total() -> int:
	var total: int = 0
	for plan: Dictionary in gangs():
		total += int(plan["grunts"]) + int(plan["brutes"]) + int(plan["shields"]) + int(plan["throwers"])
	return total


## How much of the fight is left, from 1 to 0. If there is a boss, nobody else counts.
func left() -> float:
	var big: Enemy = boss()
	if big != null:
		return big.health / big.max_health
	if intro or fight.has("boss"):
		return 1.0
	return maxf(0.0, 1.0 - float(beaten) / maxi(1, _gang_total()))


## Winning ends the level, so nobody has to run around for the last coins first.
func _take_everything_left() -> void:
	for pickup: Pickup in pickups:
		if pickup.loot == Loot.COIN:
			coins += 1
	pickups.clear()
	dangers.clear()


func _drop_loot(enemy: Enemy) -> void:
	for i: int in int([1, BRUTE_COINS, enemy.plan.get("coins", BOSS_COINS), 2, 2][enemy.kind]) + enemy.owes:
		_add_pickup(enemy.position + Vector2(rng.randf_range(-30, 30), rng.randf_range(-12, 12)), Loot.COIN)
	if _is_big(enemy):
		_add_pickup(enemy.position, Loot.FOOD)


func _add_pickup(at: Vector2, loot: Loot) -> void:
	var pickup: Pickup = Pickup.new()
	pickup.position = at.clamp(
		Vector2(camera_x + EDGE, FLOOR_TOP), Vector2(camera_x + VIEW_WIDTH - EDGE, FLOOR_BOTTOM)
	)
	pickup.loot = loot
	pickups.append(pickup)


func _collect_pickups() -> void:
	for player: Player in players:
		if player.down:
			continue
		for i: int in range(pickups.size() - 1, -1, -1):
			var gap: Vector2 = (pickups[i].position - player.position).abs()
			if gap.x > PICKUP_RANGE.x or gap.y > PICKUP_RANGE.y:
				continue
			# Nobody eats it unless they need it.
			if pickups[i].loot == Loot.FOOD and health[player.active] >= health_of(player.active):
				continue
			if pickups[i].loot == Loot.COIN:
				coins += 1
			else:
				_heal(player.active, FOOD_HEAL)
			pickups.remove_at(i)
