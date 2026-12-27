# Bob

A fast 2D action prototype in Godot 4.8 (GDScript). Characters are coloured squares for now.

## Play

1. Install [Godot 4.8](https://godotengine.org/download/) (the standard build, not .NET).
2. In Godot, choose **Import**, pick `project.godot`, then press **F5**.

| Action | Keys |
| --- | --- |
| Move | WASD or arrows |
| Attack (hold) | J or Space |
| Swap fighter | 1 to 4 |
| Restart | R |

## Combos

Hit an enemy, swap, and hit it again within 3 seconds.

| Pair | Combo |
| --- | --- |
| Ember + Tide | Steam Veil |
| Ember + Bloom | Wildfire |
| Ember + Gale | Firestorm |
| Tide + Bloom | Spring Rain |
| Tide + Gale | Frost Gust |
| Bloom + Gale | Pollen Burst |

## Test

    godot --headless --path . --script res://tests/run_tests.gd
