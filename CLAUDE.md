# Notes for Claude Code

- Godot 4.8, typed GDScript. No C#.
- This repository is public. Keep story scripts and design documents out of it.
- Game logic lives in `scripts/battle.gd` and `scripts/combat_rules.gd` without nodes; `scripts/main.gd` only handles input and drawing.
- Add a check to `tests/run_tests.gd` for each rule you add or change.
- Run tests: `godot --headless --path . --script res://tests/run_tests.gd`. CI runs them on every push.
- Placeholder art (coloured squares) is deliberate until the combat feels fun.
