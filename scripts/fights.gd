extends RefCounted
## Every fight in the story, as data. battle.gd plays them.
##
## "gangs": one word for each gang. g is a small knight, b a big one, t throws things, s carries a shield.
## "boss": comes alone. Its keys:
##   moves   what it does, in turn: slam, charge, throw, drop, hug or speak
##   say     what it shouts before each move
##   guard   the share of damage that gets through while it isn't stunned
##   trick   how to stun it. battle.gd explains each one
##   tie     throws ropes, which hold you until you struggle free
##   things  heavy things or chairs to lure it with
##   help    small knights it calls at half health
##   looks   somebody from cast.gd, instead of a giant knight, and "zoom" is how big
##   coins   what it leaves behind, if it isn't the usual amount

const ALL: Dictionary = {
	"lower_wick": {"gangs": "ggg gggg gggb", "sky": "#6f8fae", "ground": "#8a7a56"},
	"free1": {"sky": "#2a2f4f", "ground": "#4a4a50", "boss": {
		"health": 620.0, "moves": ["throw", "slam"], "say": ["BARRELS. FREE.", "FREE.", "BEES. FREE.", "FREE.", "TROUSERS. FREE.", "FREE."], "help": 2,
	}},
	"free2": {"sky": "#2a2f4f", "ground": "#4a4a50", "boss": {
		"health": 700.0, "moves": ["drop"], "say": ["CAPTIVE.", "SO I CAN FREE YOU.", "IF I CHOOSE ONE..."], "trick": "choose", "guard": 0.4, "help": 0,
	}},
	"saltmere": {"gangs": "ggg ggt gggg ggtb", "sky": "#8fa9b8", "ground": "#6f8a8a"},
	"together1": {"sky": "#8f95a8", "ground": "#6f8a8a", "boss": {
		"health": 800.0, "moves": ["throw", "throw", "slam"], "say": ["HOLD HANDS.", "NO PUSHING.", "DOES ANYBODY NEED TO GO?"], "tie": true, "help": 2,
	}},
	"together2": {"sky": "#8f95a8", "ground": "#6f8a8a", "boss": {
		"health": 900.0, "moves": ["throw"], "say": ["YOU, TOO.", "NOBODY LEFT BEHIND.", "ALL OF US."], "tie": true, "trick": "lure", "guard": 0.3,
		"things": ["Anchor", "Stove", "Bandstand", "Rock"], "help": 0,
	}},
	"long_table": {"gangs": "ggs gggt ggss gtbb", "sky": "#6a4a3a", "ground": "#7a5a42"},
	"seat1": {"sky": "#6a4a3a", "ground": "#7a5a42", "boss": {
		"health": 950.0, "stays": true, "moves": ["slam", "throw"], "help": 2,
		"say": ["HE’LL BE HERE ANY MINUTE.", "HIS HORSE IS PROBABLY TIRED.", "HE NEVER SAID WHICH YEAR."],
	}},
	"seat2": {"sky": "#6a4a3a", "ground": "#7a5a42", "boss": {
		"health": 1000.0, "stays": true, "moves": ["throw"], "trick": "lure", "guard": 0.25, "help": 0,
		"say": ["THAT SEAT’S FOR HIS COAT.", "THAT SEAT’S FOR HIS HORSE.", "HE’S NOT USUALLY THIS LATE."],
		"things": ["Chair", "Chair", "Chair", "Chair"],
	}},
	"deepwell": {"gangs": "gggg ggtt gbsg ggggb", "sky": "#8a8f96", "ground": "#6a5f55"},
	"help1": {"sky": "#2a2a33", "ground": "#3f3a3a", "boss": {
		"health": 1100.0, "moves": ["throw", "throw", "charge"], "help": 2,
		"say": ["PLEASE HOLD.", "YOUR RESCUE IS IMPORTANT TO US.", "YOU ARE NOW FOURTH IN THE QUEUE."],
	}},
	"help2": {"sky": "#2a2a33", "ground": "#3f3a3a", "boss": {
		"health": 1100.0, "moves": ["throw"], "trick": "prompt", "prompt": "PLEASE HOLD", "guard": 0.3, "help": 0,
		"say": ["I’LL WAIT RIGHT HERE!", "WHEN IS IT MY TURN?", "AM I NEARLY AT THE FRONT?"],
	}},
	"saint_orrins": {"gangs": "ggss ggtt gggbg ssbt", "sky": "#7f95b8", "ground": "#7a6a55"},
	"mirror1": {"sky": "#7f95b8", "ground": "#7a6a55", "boss": {
		"health": 1200.0, "moves": ["charge", "slam"], "say": ["WOOF.", "HONK.", "RIBBIT."], "trick": "copy", "guard": 0.4, "help": 2,
	}},
	"mirror2": {"sky": "#7f95b8", "ground": "#7a6a55", "boss": {
		"health": 1100.0, "looks": "SILVER_CINNABAR", "moves": ["throw"], "trick": "die", "prompt": "DIE", "guard": 0.35, "help": 0,
		"say": ["(it faints)", "(it limps)", "(it coughs up a rose)"],
	}},
	"harrowfield": {"gangs": "gggt sstt ggbb gggsst", "sky": "#3f4450", "ground": "#4a4a50"},
	"blame1": {"sky": "#6a5048", "ground": "#7a5f48", "boss": {
		"health": 1300.0, "moves": ["throw"], "trick": "prompt", "prompt": "BLAME", "guard": 0.35, "help": 2,
		"say": ["WHO DID THIS?", "WAS IT YOU?", "WE’LL FIND OUT."],
	}},
	"blame2": {"sky": "#6a5048", "ground": "#7a5f48", "boss": {
		"health": 1000.0, "moves": ["throw", "slam", "throw", "charge"], "trick": "ignored", "prompt": "BLAME", "help": 0,
		"say": ["IT WAS THE CAT."],
	}},
	"goldmere": {"gangs": "ggtt ggssb gggggg ttbb", "sky": "#c9b98a", "ground": "#a59a7f"},
	"coins": {"sky": "#c9b98a", "ground": "#a59a7f", "boss": {
		"health": 1300.0, "moves": ["charge", "slam"], "trick": "coin", "prompt": "DROP A COIN", "guard": 0.1, "help": 2,
		"say": ["EVERY COIN.", "EVERY COIN WILL REACH THE POOR."],
	}},
	"redgate": {"gangs": "ggsstt gbbg gggttss bb", "sky": "#3a3540", "ground": "#4a4248"},
	"hug1": {"sky": "#b08a80", "ground": "#9a6a5f", "boss": {
		"health": 1300.0, "moves": ["slam", "throw", "charge"], "say": ["SAFE NOW.", "NO RUNNING.", "DANGER."], "tie": true, "help": 2,
	}},
	"hug2": {"sky": "#b08a80", "ground": "#9a6a5f", "boss": {
		"health": 1000.0, "moves": ["hug"], "say": ["NO RUNNING.", "SIT.", "SAFE."], "trick": "still", "prompt": "SIT STILL", "guard": 0.1, "help": 0,
	}},
	"aldric": {"gangs": "ggg gggg ggsb ggggg gggbb ssssgg bbbb", "team": ["ALDRIC"], "gifts": {"guard": 0.55}, "grows": true, "sky": "#5a4048", "ground": "#6a4a44"},
	"aldric_giant": {"team": ["ALDRIC"], "gifts": {"guard": 0.55}, "level": 99, "sky": "#5a4048", "ground": "#6a4a44", "boss": {
		"health": 3600.0, "moves": ["slam", "throw", "charge"], "say": ["I’M THE HERO THEY WANTED.", "STOP AND THINK.", "WHAT DO YOU PROMISE?"], "help": 0,
	}},
	"candlewick": {"gangs": "gggtt ssbg gggggb ttssbb", "sky": "#26304a", "ground": "#8f9cb0"},
	"chase": {"team": ["SIR_ALDRIC"], "sky": "#26304a", "ground": "#8f9cb0", "boss": {
		"health": 1000.0, "moves": ["throw", "charge"], "say": ["HE’S BACK!", "COME HERE!", "WE MISSED YOU!"], "tie": true, "trick": "honk", "guard": 0.25, "help": 0,
	}},
	"good_name": {"sky": "#c9a86a", "ground": "#a5804f", "boss": {
		"health": 1000.0, "moves": ["slam", "charge"], "say": ["YOU HAVE MY WORD ON HIM."], "trick": "shame", "guard": 0.0, "help": 0,
	}},
	"truth": {"team": ["CINNABAR"], "gifts": {"speed": 0.8, "damage": 0.5}, "sky": "#8fa0b8", "ground": "#a5804f", "boss": {
		"health": 1000.0, "moves": ["speak"], "trick": "interrupt", "prompt": "DON’T LET IT FINISH", "guard": 0.0, "stays": true, "help": 0,
		"say": ["THE CAT DIDN’T—", "IT WASN’T THE CAT WHO—", "THE GRANARY WAS—", "THAT NIGHT, CINNABAR WAS ONLY A—", "CINNABAR IS ACTUALLY VERY—"],
	}},
}


## A friendly fight against somebody from the bakery. The last line is for whoever wins it.
const DUELS: Dictionary = {
	"BISCUIT": {"health": 450.0, "moves": ["charge"], "say": ["WOOF!", "WOOF WOOF!"], "won": "Biscuit brings you a stick. He thinks it’s a game."},
	"MOCHI": {"health": 600.0, "moves": ["slam"], "say": ["(YAWNS)", "(FALLS OVER)"], "won": "Mochi slept through most of it."},
	"KIKI": {"health": 500.0, "moves": ["throw", "throw", "slam"], "say": ["LAAAA!", "SECOND VERSE!", "AND THE BIG FINISH!"], "won": "Kiki takes a bow. Nobody asked her to."},
	"DUMPLING": {"health": 650.0, "moves": ["slam", "charge"], "say": ["HONK.", "HONK!"], "won": "Dumpling lets go of your leg."},
	"AH_FOOK": {"health": 550.0, "moves": ["charge", "charge", "throw"], "say": ["GOOD MORNING!", "WAKE UP!", "COFFEE!"], "won": "Ah Fook says you’re finally awake."},
	"BASIL": {"health": 600.0, "moves": ["throw", "charge"], "say": ["SORRY!", "I’M SO SORRY!"], "won": "Basil apologises for hurting you. Then he apologises for losing."},
	"PIP": {"health": 550.0, "moves": ["throw", "charge"], "say": ["IT WASN’T ME!", "THAT WASN’T ME EITHER!"], "won": "Pip says somebody else lost."},
	"OTIS": {"health": 650.0, "moves": ["throw"], "say": ["THAT’S ONE CROWN.", "THAT’S TWO.", "THAT’S FOUR."], "won": "Otis sends you a bill for the fight."},
	"MABEL": {"health": 900.0, "moves": ["charge", "charge", "slam"], "say": ["..."], "won": "Mabel looks at you. You say sorry."},
	"JUNIPER": {"health": 850.0, "moves": ["throw", "slam"], "say": ["COULD YOU HOLD THIS?", "AND THIS?"], "won": "Juniper breathes on you. Everything stops hurting."},
	"CINNABAR": {"health": 950.0, "moves": ["throw", "charge", "slam"], "say": ["I’M NOT CINNABAR.", "NEVER MET THE CAT.", "LOVELY CAT, THOUGH."], "won": "The moustache falls off. Everybody looks away politely."},
	"ALDRIC": {"health": 1100.0, "moves": ["slam", "charge"], "say": ["MIND YOUR HEAD!", "ARE YOU ALL RIGHT?", "WELL DONE!"], "won": "Aldric claps. He means it."},
}
const DUEL_COINS: int = 8


## Any fight, by its id. Fights against friends are called "duel_" and their name.
static func info(id: String) -> Dictionary:
	if not id.begins_with("duel_"):
		return ALL[id]
	var who: String = id.trim_prefix("duel_")
	var boss: Dictionary = DUELS[who].duplicate()
	boss.merge({"looks": "CINNABAR_DISGUISE" if who == "CINNABAR" else who, "zoom": 2.0, "help": 0, "coins": DUEL_COINS})
	return {"sky": "#6a4a3a", "ground": "#8a6a4a", "name": who.replace("_", " "), "boss": boss}


## The gangs as battle.gd wants them, 700 apart.
static func gangs(id: String) -> Array[Dictionary]:
	var found: Array[Dictionary] = []
	for word: String in str(info(id).get("gangs", "")).split(" ", false):
		found.append({
			"at": 150.0 + 700.0 * found.size(), "grunts": word.count("g"), "brutes": word.count("b"),
			"throwers": word.count("t"), "shields": word.count("s"),
		})
	if info(id).has("boss"):
		found.append({"at": 150.0, "grunts": 0, "brutes": 0, "bosses": 1})
	return found
