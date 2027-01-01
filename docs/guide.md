# Guide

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
| Map (skips a scene) | Tab | Tab | Start, once you have joined |

The first scene comes first. After that the game opens on the map.

## The map

| Level | What it is |
| --- | --- |
| The Bridge | The story. Play it again whenever you like. |
| The Street | Five gangs. |
| The Big One | A boss. Every win drops a random charm. |
| The Arena | Players fight each other. Needs two or more. |
| The Shop | Spend crowns on charms. |

- The Street and The Big One have three difficulties. Beating one opens the next, which pays more crowns and, at the boss, drops better charms.
- You keep the crowns you pick up, even if you lose or leave.
- Progress is saved on the computer, in `user://save.json`.

## Charms

- You can wear three at once. Everybody in the team gets the effect, except in the arena.
- Common, rare and epic charms are for sale. Legendary ones only come from the boss.
- A second copy makes a charm stronger, up to level 3. Spare copies turn into crowns.
- The list, prices and odds are at the top of `scripts/progress.gd`.

## The boss

- It takes turns between a charge and a slam. Only a jump or a dodge beats a slam, and nothing stops it once it starts.
- At half health it calls for help.

## The arena

- The last one standing wins the round. The first to three rounds wins.
- No charms, no swapping and no helping each other up.
- Light hits chain, and a throw ends the chain.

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
- Beaten enemies drop crowns. Big ones also drop food, which heals the active fighter.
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

## Scenes

The game opens with `story/scene1.txt`. A scene is plain text, one step per line:

| Line | What it does |
| --- | --- |
| `ANNA (softly): Hello.` | Somebody speaks, in a balloon. The part in brackets is optional. |
| `* She waves.` | A caption along the bottom. |
| `picture name \| What it shows` | Shows a still until `picture off`. Put the art in `story/pictures/name.png`. Until then, a frame says what goes there. |
| `card Title \| line \| line` | A card in the middle of the screen. |
| `choice name One \| Two` | A choice. After `choice pronoun He \| She`, `{him/her}` follows the answer. |
| `book open`, `book closed` | The picture book: words on a page, with the still above them. |
| `actor id NAME #colour 30x40 x y` | Somebody on the stage. `prop` is the same, for things. |
| `move id x y speed`, `place`, `face id left`, `hop`, `lie`, `stand`, `hide`, `show`, `drop` | Moves somebody. |
| `water x1 x2`, `camera x`, `cut x`, `wait seconds` | The stage and the camera. |
| `walk id x \| PROMPT \| what happens` | The player walks there. Holding run shows the last part, or really runs if it says `sprint`. |
| `crumble prefix id` | Props whose id starts with `prefix` fall once that actor has passed. |
| `bark hit NAME: text` | A line during the next fight, on the first `hit`, `lunge` or `dodge`. |
| `fight NAME` | A fight. The scene goes on once it is won. |

Press Tab to skip a scene.

## Test

    godot --headless --path . --script res://tests/run_tests.gd
