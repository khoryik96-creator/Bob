# Notes for Claude Code

- Godot 4.8, typed GDScript. No C#.
- This repository is public. Scenes the game plays go in `story/`. Keep other design documents out, and keep `README.md` empty apart from its title, so that the front page doesn't say what this is.
- `docs/guide.md` has the controls, the rules and the scene format. Keep it up to date.
- Game rules live in scripts without nodes: `battle.gd`, `combat_rules.gd`, `story.gd`, `story_script.gd`, `menu.gd`, `bakery.gd`, `fight_night.gd`, `rival.gd` and `progress.gd`. The data is in `fights.gd`, `creatures.gd`, `goods.gd`, `levels.gd` and `cast.gd`. `main.gd` handles input and flow, the `*_view.gd` files and `art.gd` only draw, and `sounds.gd` makes placeholder sounds.
- Spoken lines in `story/` are approved. Don't reword them without being asked.
- Add a check to `tests/run_tests.gd` for each rule you add or change.
- Run tests: `godot --headless --path . --script res://tests/run_tests.gd`. CI runs them on every push.
- Characters get their pictures bit by bit, in `art/`. `cast.gd` says who has one, and everybody else is a coloured square. `art.gd` draws them.
