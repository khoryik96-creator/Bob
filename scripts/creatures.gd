extends RefCounted
## Everybody who can fight: element, rarity, a special skill, and something that helps the whole team.

const Rules = preload("res://scripts/combat_rules.gd")

const MAX_LEVEL: int = 10
## Each level above the first adds this share of damage, and this much health.
const LEVEL_DAMAGE: float = 0.08
const LEVEL_HEALTH: float = 8.0
const LEVEL_PRICE: int = 30

## "gifts" are what somebody does while playing. "party" helps the whole team, for as long as they are standing.
## Both are explained in docs/guide.md.
const ALL: Dictionary = {
	"BISCUIT": {
		"name": "Muddy Biscuit", "affinity": Rules.Affinity.EMBER, "rarity": 0, "gifts": {"charge": 110.0}, "party": {"speed": 0.12},
		"text": "His heavy attack is a run-up, right through them.", "party_text": "Everybody runs faster.",
	},
	"MOCHI": {
		"name": "Sleepy Mochi", "affinity": Rules.Affinity.TIDE, "rarity": 0, "gifts": {"rest": 6.0}, "party": {"nap": 1.5},
		"text": "Her heavy attack is a nap on top of them. It heals her.", "party_text": "Everybody who is waiting heals.",
	},
	"KIKI": {
		"name": "Rainsong Kiki", "affinity": Rules.Affinity.TIDE, "rarity": 1, "gifts": {"song": 4.0}, "party": {"tempo": 0.25},
		"text": "Her heavy attack is a song. It heals the team.", "party_text": "Combos are ready again sooner.",
	},
	"DUMPLING": {
		"name": "Uneaten Dumpling", "affinity": Rules.Affinity.GALE, "rarity": 1, "gifts": {"honk": 1.0}, "party": {"warning": 0.2},
		"text": "Her heavy attack is a honk. It blows everybody back.", "party_text": "Enemies take longer to attack.",
	},
	"AH_FOOK": {
		"name": "Stormwing Ah Fook", "affinity": Rules.Affinity.EMBER, "rarity": 2, "gifts": {"crow": 1.2}, "party": {"awake": 0.5},
		"text": "His heavy attack is a crow. Everybody freezes.", "party_text": "Everybody swaps twice as often.",
	},
	"BASIL": {
		"name": "Held-Back Basil", "affinity": Rules.Affinity.BLOOM, "rarity": 0, "gifts": {"prickles": 18.0}, "party": {"guard": 0.1},
		"text": "Whatever hits him regrets it.", "party_text": "Everybody takes less damage.",
	},
	"PIP": {
		"name": "Innocent Pip", "affinity": Rules.Affinity.GALE, "rarity": 1, "gifts": {"returns": 30.0}, "party": {"catching": 0.4},
		"text": "Gives back whatever is thrown at him.", "party_text": "Thrown things hurt everybody less.",
	},
	"OTIS": {
		"name": "Overdrawn Otis", "affinity": Rules.Affinity.TIDE, "rarity": 2, "gifts": {"fee": 0.05}, "party": {"crowns": 0.2},
		"text": "Every hit costs more than the last, until he is hit.", "party_text": "The team earns more crowns.",
	},
	"MABEL": {
		"name": "Dangerous Mabel", "affinity": Rules.Affinity.EMBER, "rarity": 2, "gifts": {"bite": 1.2}, "party": {"damage": 0.1},
		"text": "Her heavy attack is a crunch. Don’t look.", "party_text": "Everybody hits harder.",
	},
	"JUNIPER": {
		"name": "Last Lantern Juniper", "affinity": Rules.Affinity.BLOOM, "rarity": 3, "gifts": {"flash": 1.5}, "party": {"light": 1.0},
		"text": "Her heavy attack is a flash. Half their attacks miss.", "party_text": "Everybody slowly heals, all the time.",
	},
	"CINNABAR": {
		"name": "Even Worse Cinnabar", "affinity": Rules.Affinity.EMBER, "rarity": 3, "gifts": {"steals": 2.0, "speed": 0.1}, "party": {"blame": 3.0},
		"text": "Every heavy attack steals crowns.", "party_text": "Every third hit is somebody else’s problem.",
	},
	"ALDRIC": {
		"name": "Off-Duty Aldric", "affinity": Rules.Affinity.GALE, "rarity": 3, "gifts": {"leap": 110.0, "guard": 0.2, "speed": -0.1}, "party": {"catch": 30.0},
		"text": "His heavy attack is a leap. It hits all around him.", "party_text": "Once in every fight, he catches somebody who falls.",
	},
}
## They can join the team once the story is over.
const AFTER_THE_END: Array[String] = ["CINNABAR", "ALDRIC"]
## Only in the story.
const GUESTS: Dictionary = {
	"SIR_ALDRIC": {"name": "Sir Aldric (sort of)", "affinity": Rules.Affinity.GALE, "rarity": 3, "gifts": {"honk": 1.0}},
}


static func info(id: String) -> Dictionary:
	return ALL[id] if ALL.has(id) else GUESTS[id]


static func train_price(level: int) -> int:
	return 0 if level >= MAX_LEVEL else LEVEL_PRICE * level
