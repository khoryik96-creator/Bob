# Bob

A side-on 2D brawler prototype in Godot 4.8 (GDScript). Characters are coloured squares for now.

## Play

1. Install [Godot 4.8](https://godotengine.org/download/) (the standard build, not .NET).
2. In Godot, choose **Import**, pick `project.godot`, then press **F5**.

| Action | Keyboard | Second player on the keyboard | Controller |
| --- | --- | --- | --- |
| Move | WASD (or arrows when playing alone) | Arrows | Left stick |
| Light attack (hold) | J | Comma or numpad 1 | X |
| Heavy attack | K | Full stop or numpad 2 | Y |
| Jump | Space | Slash or numpad 0 | A |
| Dodge | L or Shift | M or numpad 3 | B |
| Swap fighter | 1 to 4 | N or numpad + | Shoulder buttons |
| Join in | Enter | Enter | Start |
| Restart | R | R | Back |
| Switch between the intro and the full stage | Tab | Tab | Start, once you have joined |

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

## Playing together

- Up to four players share one screen. Player one is whoever presses something first, and the others can join at any time.
- Each player controls one of the four fighters. You can only swap to a fighter that nobody is using.
- Combos work between players: one marks the enemy, another sets it off.
- If your fighter falls, you take over a spare one. With none left, you're down until a friend stands next to you for 2 seconds.
- More players means bigger gangs, and more enemies attacking at once.

## Combos

Hit an enemy, then hit it again with a different fighter within 3 seconds.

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
