# Bob

A fast 2D action prototype in Godot 4.8 (GDScript). Characters are coloured squares for now.

## Play

1. Install [Godot 4.8](https://godotengine.org/download/) (the standard build, not .NET).
2. In Godot, choose **Import**, pick `project.godot`, then press **F5**.

| Action | Keys |
| --- | --- |
| Move | WASD or arrows |
| Attack (hold) | J or Space |
| Dodge | K or Shift |
| Swap fighter | 1 to 4 |
| Restart | R |
| Switch between the intro and the full team | Enter |

The game opens on a short intro fight: one fighter, three enemies, and hints for attacking and dodging.

## Fighting

- Dodging makes you untouchable for a moment. You can't attack until the dash ends.
- Enemies wind up (yellow closing circle), then lunge in a straight line. Move or dodge aside.
- After a swap, you wait 0.8 seconds before the next one. Each combo recharges in 6 seconds.
- Enemies get tougher with every room.
- Plain hits don't stop an attack once it has started. Combos do, and they knock enemies back.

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

## Licence

Copyright (c) 2026 khoryik96-creator. All rights reserved. This project is not open source. See [LICENSE](LICENSE).
