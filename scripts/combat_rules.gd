extends RefCounted
## Affinities, swap combos and team bonuses. No nodes, so tests can call it directly.

enum Affinity { EMBER, TIDE, BLOOM, GALE }

const COMBO_COOLDOWN: float = 6.0
const MARK_DURATION: float = 3.0

const NAMES: Array[String] = ["Ember", "Tide", "Bloom", "Gale"]
const COLORS: Array[Color] = [
	Color(0.95, 0.45, 0.2),
	Color(0.25, 0.6, 0.95),
	Color(0.4, 0.8, 0.35),
	Color(0.75, 0.9, 0.9),
]

## Key is (lower affinity * 10 + higher affinity).
const COMBOS: Dictionary = {
	1: "Steam Veil",
	2: "Wildfire",
	3: "Firestorm",
	12: "Spring Rain",
	13: "Frost Gust",
	23: "Pollen Burst",
}


static func combo_for(first: int, second: int) -> String:
	if first < 0 or second < 0 or first == second:
		return ""
	return str(COMBOS[mini(first, second) * 10 + maxi(first, second)])


## Four different: stronger combos. Two and two: that pair recharges faster.
## Three or four the same: that affinity hits harder.
static func team_bonus(team: Array) -> Dictionary:
	var counts: Array[int] = [0, 0, 0, 0]
	for affinity: int in team:
		counts[affinity] += 1

	var attack_power: Array[float] = [1.0, 1.0, 1.0, 1.0]
	var pairs: Array[int] = []
	for affinity: int in counts.size():
		if counts[affinity] >= 3:
			attack_power[affinity] = 1.6
		elif counts[affinity] == 2:
			pairs.append(affinity)

	var combo_power: float = 1.0
	if team.size() == 4 and counts.count(1) == 4:
		combo_power = 1.5

	var fast_combo: String = ""
	if pairs.size() == 2:
		fast_combo = combo_for(pairs[0], pairs[1])

	return {"combo_power": combo_power, "fast_combo": fast_combo, "attack_power": attack_power}
