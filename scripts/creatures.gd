extends RefCounted
## Everybody who can fight: element, rarity, and the one thing each of them does differently.

const Rules = preload("res://scripts/combat_rules.gd")

const MAX_LEVEL: int = 10
## Each level above the first adds this share of damage, and this much health.
const LEVEL_DAMAGE: float = 0.08
const LEVEL_HEALTH: float = 8.0
const LEVEL_PRICE: int = 30

## "gifts" are explained in docs/guide.md.
const ALL: Dictionary = {
	"BISCUIT": {"name": "Muddy Biscuit", "affinity": Rules.Affinity.EMBER, "rarity": 0, "gifts": {"speed": 0.15}, "text": "Loves to run."},
	"MOCHI": {"name": "Sleepy Mochi", "affinity": Rules.Affinity.TIDE, "rarity": 0, "gifts": {"nap": 2.5}, "text": "Naps and heals while the others fight."},
	"KIKI": {"name": "Rainsong Kiki", "affinity": Rules.Affinity.TIDE, "rarity": 1, "gifts": {"song": 4.0}, "text": "Her heavy attack is a song. It heals the team."},
	"DUMPLING": {"name": "Uneaten Dumpling", "affinity": Rules.Affinity.GALE, "rarity": 1, "gifts": {"honk": 1.0}, "text": "Her heavy attack is a honk. It blows everybody back."},
	"AH_FOOK": {"name": "Stormwing Ah Fook", "affinity": Rules.Affinity.EMBER, "rarity": 2, "gifts": {"crow": 1.2}, "text": "His heavy attack is a crow. Everybody freezes."},
	"BASIL": {"name": "Held-Back Basil", "affinity": Rules.Affinity.BLOOM, "rarity": 0, "gifts": {"prickles": 18.0, "guard": 0.1}, "text": "Whatever hits him regrets it."},
	"PIP": {"name": "Innocent Pip", "affinity": Rules.Affinity.GALE, "rarity": 1, "gifts": {"returns": 30.0}, "text": "Gives back whatever is thrown at him."},
	"OTIS": {"name": "Overdrawn Otis", "affinity": Rules.Affinity.TIDE, "rarity": 2, "gifts": {"fee": 0.05}, "text": "Every hit costs more than the last, until he is hit."},
	"MABEL": {"name": "Dangerous Mabel", "affinity": Rules.Affinity.EMBER, "rarity": 2, "gifts": {"bite": 1.2}, "text": "Her heavy attack is a crunch. Don’t look."},
	"JUNIPER": {"name": "Last Lantern Juniper", "affinity": Rules.Affinity.BLOOM, "rarity": 3, "gifts": {"light": 1.0}, "text": "Slowly heals the whole team, all the time."},
}
## Only in the story.
const GUESTS: Dictionary = {
	"ALDRIC": {"name": "Aldric", "affinity": Rules.Affinity.GALE, "rarity": 3, "gifts": {"guard": 0.55}, "text": ""},
	"SIR_ALDRIC": {"name": "Sir Aldric (sort of)", "affinity": Rules.Affinity.GALE, "rarity": 3, "gifts": {"honk": 1.0}, "text": ""},
	"CINNABAR": {"name": "Cinnabar", "affinity": Rules.Affinity.EMBER, "rarity": 3, "gifts": {"speed": 0.8, "damage": 0.5}, "text": ""},
}


static func info(id: String) -> Dictionary:
	return ALL[id] if ALL.has(id) else GUESTS[id]


static func train_price(level: int) -> int:
	return 0 if level >= MAX_LEVEL else LEVEL_PRICE * level
