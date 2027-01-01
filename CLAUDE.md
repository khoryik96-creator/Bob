# Notes for Claude Code

- Godot 4.8, typed GDScript. No C#.
- This repository is public. Scenes the game plays go in `story/`. Keep other design documents out, and keep `README.md` empty apart from its title, so that the front page doesn't say what this is.
- `docs/guide.md` has the controls, the rules and the scene format. Keep it up to date.
- Game logic lives in `scripts/battle.gd`, `scripts/combat_rules.gd`, `scripts/story.gd` and `scripts/story_script.gd` without nodes; `scripts/main.gd` and `scripts/story_view.gd` only handle input and drawing.
- Add a check to `tests/run_tests.gd` for each rule you add or change.
- Run tests: `godot --headless --path . --script res://tests/run_tests.gd`. CI runs them on every push.
- Placeholder art (coloured squares) is deliberate until the combat feels fun.
