# Guide

A side-on 2D brawler prototype in Godot 4.8 (GDScript). Whoever has no picture yet is a coloured square.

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
| Pause | Esc or P | Esc or P | Start, once you have joined |
| Leave (pauses first, press again to leave) | Tab | Tab | Start, then Back |

The first scene comes first, and each scene of a chapter goes on to the next. After that the game opens on the map, at the next scene you haven't seen.

## The map

Left and right change the chapter. There are ten, and each one opens when the one before is finished.

| Level | What it is |
| --- | --- |
| The scenes | The story. Play them again whenever you like. |
| The Streets | The gangs of that town, for crowns. |
| The boss | Both halves of that town's boss. Every win drops a charm. |
| The Arena | Players fight each other. Needs two or more. |
| The Shop | Spend crowns on charms. |
| The Team | Pick four creatures, and train them with crowns. |

- Streets and bosses have three difficulties, changed with K or Y. Beating one opens the next, which pays more crowns and drops better charms.
- You keep the crowns you pick up, even if you lose or leave.
- Seeing a scene for the first time pays 25 crowns. Skipping it doesn't.
- Lose a fight in the story and you try it again, a little easier each time.
- Progress is saved on the computer, in `user://save.json`.

## Creatures

Ten creatures join during the story, and Cinnabar and Aldric once it is over. Four fight at a time, in any chapter you play again. Training one costs more each level, up to level 10. Each level gives more health and damage.

Everybody has a special skill, which works while you play them, and something that helps the whole team. That works for as long as they are in the team and haven't fallen, whoever is playing. Sleep and fear don't work on big enemies.

| Creature | Element | Special skill | For the team |
| --- | --- | --- | --- |
| Muddy Biscuit | Ember | Heavy attack charges right through enemies | Fetches crowns, and food if somebody is hurt |
| Sleepy Mochi | Tide | Heavy attack heals her, if it hits | Every 6 seconds, one enemy falls asleep |
| Rainsong Kiki | Tide | Heavy attack heals the team | Every third combo is ready again at once |
| Uneaten Dumpling | Gale | Heavy attack reaches further and blows everybody back | When somebody drops below a third of their health, she honks everybody away, every 10 seconds at most |
| Stormwing Ah Fook | Ember | Heavy attack freezes, but not bosses, and big enemies only every 4 seconds | Whoever swaps in knocks over the enemies nearby, every 4 seconds at most |
| Held-Back Basil | Bloom | Hurts whoever hits him | After getting hit, the next hit does double |
| Innocent Pip | Gale | Gives back whatever is thrown at him | An enemy that misses hits the friend next to it |
| Overdrawn Otis | Tide | Every hit does more than the last, until he is hit | Ten hits in a row without getting hit pay two crowns |
| Dangerous Mabel | Ember | A much bigger heavy attack | When an enemy falls, the one next to it is too scared to move |
| Last Lantern Juniper | Bloom | Heavy attack makes half of the attacks miss for a moment | Every 12 seconds, whoever is playing holds the lantern for 4 seconds: it heals, and hits do 50% more |
| Even Worse Cinnabar | Ember | Heavy attack steals crowns | Every third hit lands on the healthiest teammate instead, but never on Cinnabar |
| Off-Duty Aldric | Gale | Heavy attack hits all around him | Once in a fight, he catches somebody who falls |

Biscuit and Cinnabar also run a little faster, and Aldric is slower but tougher. Fights that bring their own team, such as Aldric's, keep their own powers.

The numbers are in `scripts/creatures.gd`. With more players than creatures, two players share one.

## Charms

- You can wear three at once. They work for everybody in the team, but not in the arena, in the first lesson, or in the fights that Sir Aldric has in the story. Playing his bosses from the map is fine.
- Common, rare and epic charms are for sale. Legendary ones only come from bosses.
- Every boss also has one charm of its own, which nobody else drops.
- Some charms make enemies owe you crowns, which they leave behind when beaten. A small enemy never owes more than 6, a big one 10, and a boss 30.
- A second copy makes a charm stronger, up to level 3. Spare copies turn into crowns.
- The list, prices, amounts and odds are at the top of `scripts/progress.gd`.

| Charm | From | What happens | Level 1, 2, 3 |
| --- | --- | --- | --- |
| Bent Fork | Shop, 40 | Every eighth hit is a poke, and they jump | 15, 22, 30 damage |
| Tea Towel Cape | Shop, 40 | Landing from a jump knocks over everybody near, every 3 seconds at most | 10, 15, 20 damage |
| Stale Crust | Shop, 40 | Stops one hit | Every 14, 11, 8 seconds |
| Shirt Button | Shop, 120 | Two small enemies reach for it, and bump heads | Every 10, 8, 6 seconds |
| Guard's Umbrella | Shop, 120 | What falls on you lands on the nearest enemy instead | Every 6, 5, 4 seconds |
| Two Equal Ropes | Shop, 400 | Hitting one enemy also hurts the one next to it | 30, 45, 60% of the hit |
| Bottomless Teacup | Any boss | Dodging spills tea, and small enemies slip on it | 12, 18, 24 damage |
| Somebody Else's Crown | Any boss | Everybody but a boss bows when they arrive, and leaves more crowns when beaten | 2, 3, 4 crowns each |
| The Mayor's Shovel | Lower Wick | Small enemies thrown by a heavy attack land head first, and get stuck | 2, 3, 4 seconds |
| Harbour Master's Hat | Saltmere | Whoever hits you leaves more crowns when beaten | 1, 2, 3 crowns for each hit |
| Silver Spoon | Long Table | Some of them leave food | One in 6, 5, 4 |
| Half a Sandwich | Deepwell | A small enemy takes it, and goes home | Every 20, 15, 10 seconds |
| A Very Tall Hat | Saint Orrin's | Some attacks hit the hat instead | 20, 30, 40% |
| The Last Tomato | Harrowfield | Hits whoever has the most health | Every 6, 5, 4 seconds |
| Susan | Goldmere | Rolls along the street, and everybody she hits leaves another crown when beaten | Every 10, 8, 6 seconds |
| Running Scissors | Redgate | Dodging through enemies hurts them | 20, 30, 40 damage |
| A Very Small Jumper | Candlewick | Hits hurt less, and small enemies bounce off | 30, 40, 50% less |
| The Second Cup | The Capital | Standing still heals, but not for 2 seconds after a hit | 12, 18, 24 a second |

## Bosses

- Only a jump or a dodge beats a slam, and nothing stops it once it starts.
- Things land on marked spots. Move away, or jump.
- Ropes tie you up. Hit the attack button to get out faster.
- The first half of a boss is a plain fight, and it calls for help at half health. In the second half most hits do little, until you find its trick. A trick stuns it, and a stunned boss takes more damage.
- When a button appears on the screen, the heavy attack button presses it.

| Trick | How it works |
| --- | --- |
| `choose` | It drops two cages and can't choose between them. |
| `lure` | Stand next to something heavy, and leave when it throws. |
| `prompt` | Press the button while it winds up. |
| `ignored` | The same button, but it has stopped working. |
| `die` | Press the button at the last moment. Too early hurts. |
| `copy` | Swap, or do a combo. |
| `coin` | Press the button three times, then hit it while it picks up the coin. |
| `still` | Let go of everything while it reaches for you. |
| `honk` | A heavy attack pushes it back. |
| `shame` | Every hit does the same small damage, and none of them stops its attack. |
| `interrupt` | Hit it before it finishes its sentence. One hit more each time. It can't hurt you, but if it finishes, the fight starts again. Harder difficulties take more hits and give less time. |

Every fight is a few lines in `scripts/fights.gd`.

## The arena

- The last one standing wins the round. The first to three rounds wins.
- No charms, no skills, no team bonus, no swapping and no helping each other up.
- Light hits chain, and a throw ends the chain.

## Fighting

- Walk right. The screen stops when a gang turns up, and moves on once you beat them. Each gang is tougher than the last.
- Attacks hit in front of you, so line up with an enemy first.
- Three light attacks in a row end in a throw.
- A heavy attack is slow to start, and getting hit cancels it. It knocks enemies into the air, where you can keep hitting them.
- Enemies on their back can't be hit until they get up.
- Enemies wind up (yellow closing circle), then lunge straight along the street. Step aside, jump or dodge. Only two attack at once.
- Dodging makes you untouchable for a moment. You can't attack until the dash ends.
- Throws, heavy attacks and combos stop an enemy's attack. Plain hits don't.
- Throwers stay back and throw at the spot where you stand.
- Shields stop light attacks from the front. Use a heavy attack, a throw, or go round.
- Big enemies can't be thrown. Only a combo stops their attack, not a honk or a crow.
- Beaten enemies drop crowns. Big ones also drop food, which heals the active fighter. It stays there while nobody is hurt.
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

Scenes are in `story/`, as `chapter_scene.txt`. Their names and order are in `scripts/levels.gd`. A scene is plain text, one step per line:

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
| `town #sky #ground Name` | A new place. |
| `cast ANNA BOB \| CARL` | Who is there, left and right. Others walk out. The looks are in `scripts/cast.gd`. |
| `join KIKI` | A creature joins the team. |
| `press PROMPT` | Waits for a button. |
| `hold seconds PROMPT \| line \| line` | The button has to be held down. |
| `holding PROMPT`, `holding off` | In between, the scene only goes on while the button is held. |
| `release PROMPT \| line` | Waits for the button to be let go. |
| `if name 1`, `else`, `end` | Depends on a choice. The first answer is 0. |
| `label name`, `goto name` | Jumps. |
| `tune`, `sound name`, `shake seconds`, `fade black` | Effects. `fade in` takes a fade away. |
| `{time}`, `{lost}` | Hours played, and fights lost. |
| `water x1 x2`, `camera x`, `cut x`, `wait seconds` | The stage and the camera. |
| `walk id x \| PROMPT \| what happens` | The player walks there. Holding run shows the last part, or really runs if it says `sprint`. |
| `crumble prefix id` | Props whose id starts with `prefix` fall once that actor has passed. |
| `bark hit NAME: text` | A line during the next fight, on the first `start`, `hit`, `lunge`, `dodge`, `swap`, `combo`, `fall`, `half`, `low`, `trick` or `song`. Without a boss, `half` and `low` count the enemies that are left. `lose` is for losing. The line points at the cat, the boss or a fighter, and runs along the bottom for anybody else. |
| `fight id NAME` | A fight from `scripts/fights.gd`. The scene goes on once it is won. |

Press Tab twice to skip a scene.

## Pictures of characters

- They go in `art/`, as PNGs without a background, cut off right at the feet.
- `PICTURES` in `scripts/cast.gd` says who has one. Everybody else is a coloured square, in the colour and size given there.
- With `"steps": 6`, the file is one row of seven equal frames: standing, then six steps. Without it, one picture rocks from side to side while walking.
- Pictures look to the right. If one looks to the left, add `"faces": -1.0`.
- The empty knights all share one picture, in different sizes and colours. So do the Vows.
- Cinnabar wears a fake moustache in the team, but not in the story.

## Test

    godot --headless --path . --script res://tests/run_tests.gd

The tests play every scene to the end, and a bot (`tests/bot.gd`) has to win every fight.

## Make a Windows version

With the Godot export templates installed:

    mkdir -p build && godot --headless --path . --export-release Windows build/game.exe
