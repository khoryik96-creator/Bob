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
		"name": "Muddy Biscuit", "affinity": Rules.Affinity.EMBER, "rarity": 0, "gifts": {"charge": 110.0, "speed": 0.1}, "party": {"fetch": 1.0},
		"text": "His heavy attack is a run-up, right through them.", "party_text": "He fetches. Crowns and food come to you.",
	},
	"MOCHI": {
		"name": "Sleepy Mochi", "affinity": Rules.Affinity.TIDE, "rarity": 0, "gifts": {"rest": 6.0}, "party": {"yawn": 6.0},
		"text": "Her heavy attack is a nap on top of them. It heals her.", "party_text": "Yawning is catching. Enemies keep falling asleep.",
	},
	"KIKI": {
		"name": "Rainsong Kiki", "affinity": Rules.Affinity.TIDE, "rarity": 1, "gifts": {"song": 4.0}, "party": {"encore": 3.0},
		"text": "Her heavy attack is a song. It heals the team.", "party_text": "Encore! Every third combo is ready again at once.",
	},
	"DUMPLING": {
		"name": "Uneaten Dumpling", "affinity": Rules.Affinity.GALE, "rarity": 1, "gifts": {"honk": 1.0}, "party": {"alarm": 10.0},
		"text": "Her heavy attack is a honk. It blows everybody back.", "party_text": "If somebody’s in trouble, she honks them all away.",
	},
	"AH_FOOK": {
		"name": "Stormwing Ah Fook", "affinity": Rules.Affinity.EMBER, "rarity": 2, "gifts": {"crow": 1.2}, "party": {"morning": 4.0},
		"text": "His heavy attack is a crow. Everybody freezes.", "party_text": "Good morning! Swap in, and they fall over.",
	},
	"BASIL": {
		"name": "Held-Back Basil", "affinity": Rules.Affinity.BLOOM, "rarity": 0, "gifts": {"prickles": 18.0}, "party": {"lesson": 1.0},
		"text": "Whatever hits him regrets it.", "party_text": "Learn from mistakes. Get hit, then hit double.",
	},
	"PIP": {
		"name": "Innocent Pip", "affinity": Rules.Affinity.GALE, "rarity": 1, "gifts": {"returns": 30.0}, "party": {"scapegoat": 20.0},
		"text": "Gives back whatever is thrown at him.", "party_text": "Whoever misses hits a friend. It wasn’t Pip.",
	},
	"OTIS": {
		"name": "Overdrawn Otis", "affinity": Rules.Affinity.TIDE, "rarity": 2, "gifts": {"fee": 0.05}, "party": {"interest": 2.0},
		"text": "Every hit costs more than the last, until he is hit.", "party_text": "Ten hits in a row, and you’re owed two crowns.",
	},
	"MABEL": {
		"name": "Dangerous Mabel", "affinity": Rules.Affinity.EMBER, "rarity": 2, "gifts": {"bite": 1.2}, "party": {"fear": 1.3},
		"text": "Her heavy attack is a crunch. Don’t look.", "party_text": "When one falls, the next is too scared to move.",
	},
	"JUNIPER": {
		"name": "Last Lantern Juniper", "affinity": Rules.Affinity.BLOOM, "rarity": 3, "gifts": {"flash": 1.5}, "party": {"lantern": 12.0},
		"text": "Her heavy attack is a flash. Half their attacks miss.", "party_text": "“Could you hold this?” It heals, and hits harder.",
	},
	"CINNABAR": {
		"name": "Even Worse Cinnabar", "affinity": Rules.Affinity.EMBER, "rarity": 3, "gifts": {"steals": 2.0, "speed": 0.1}, "party": {"blame": 3.0},
		"text": "Every heavy attack steals crowns.", "party_text": "Every third hit is somebody else’s problem.",
	},
	"ALDRIC": {
		"name": "Off-Duty Aldric", "affinity": Rules.Affinity.GALE, "rarity": 3, "gifts": {"leap": 110.0, "guard": 0.2, "speed": -0.1}, "party": {"catch": 30.0},
		"text": "His heavy attack is a leap. It hits all around him.", "party_text": "Once in a fight, he catches whoever falls.",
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
