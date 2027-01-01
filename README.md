# Bob

A side-on 2D brawler prototype in Godot 4.8 (GDScript). Characters are coloured squares for now.

## Play

1. Install [Godot 4.8](https://godotengine.org/download/) (the standard build, not .NET).
2. In Godot, choose **Import**, pick `project.godot`, then press **F5**.

| Action | Keys | Controller |
| --- | --- | --- |
| Move | WASD or arrows | Left stick |
| Light attack (hold) | J | X |
| Heavy attack | K | Y |
| Jump | Space | A |
| Dodge | L or Shift | B |
| Swap fighter | 1 to 4 | Shoulder buttons |
| Restart | R | Back |
| Switch between the intro and the full stage | Enter | Start |

The game opens on a short intro fight: one fighter, three enemies, and hints for attacking and dodging.

## Fighting

- Walk right. The screen stops when a gang turns up, and moves on once you beat them. A stage has five gangs, and each one is tougher.
- Attacks hit in front of you, so line up with an enemy first.
- Three light attacks in a row end in a throw.
- A heavy attack is slow to start, and getting hit cancels it. It knocks enemies into the air, where you can keep hitting them.
- Enemies on their back can't be hit until they get up.
- Enemies wind up (yellow closing circle), then lunge straight along the street. Step aside, jump or dodge. Only two attack at once.
- Dodging makes you untouchable for a moment. You can't attack until the dash ends.
- Throws, heavy attacks and combos stop an enemy's attack. Plain hits don't.
- Big enemies can't be thrown. Only a combo stops their attack.
- Beaten enemies drop coins. Big ones also drop food, which heals the active fighter.
- After a swap, you wait 0.8 seconds before the next one. Each combo recharges in 6 seconds.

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
