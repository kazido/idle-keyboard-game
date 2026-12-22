# Keyboard Warrior (Godot 4.8, GDScript)

## Script style (every .gd file)

**Node references**
- Every node a script uses is a typed `@onready var` at the top: `@onready var bar: ProgressBar = %Bar`.
  No `$` or `%` inside functions.
- Reference nodes by unique name (`%Name`); mark them "Access as Unique Name" in the editor. No `$A/B/C` paths.
- Nodes outside the script's own scene are `@export` vars set in the Inspector, never `$"../X"`.
- Scenes instanced from code have their own script with `setup(...)`; the parent never calls `get_node` on them.

**Signals**
- Connect in code (in `_ready()`), not in the editor's Node tab, so every connection is visible in the script.

**Section order** (Godot style guide)
1. `class_name X extends Y` on one line (or just `extends Y`), then a `##` doc comment saying what the script is for
2. signals, enums, constants
3. `@export` vars, public vars, private `_vars`
4. `@onready` vars
5. `_ready()` and other built-in callbacks
6. own functions, grouped under `# --- [ SECTION ] ---` headers

**Other**
- Type everything: vars, params, returns, typed arrays/dictionaries.
- Colors that mean something live in `Palette`; scene paths in `Scenes`; scene changes go through `Transition.change_scene()`.
- Comments explain *why*, not what.

## Architecture
- Autoloads hold run-wide state and services only (`GameState`, `KeyboardModel`, `Defs`, `Music`,
  `Transition`, `Settings`, `PauseMenu`, `ValidWords`, `Keybinds`). Anything that lives for one screen belongs in that scene.
- Each full screen is its own scene. Overlays are only for things shown over what's playing (pause menu, settings).
- `GameState` has no signals and doesn't change scenes: scenes ask it questions and drive the flow.
- Run data lives in `GameState.run` (a `RunState`: every `@export` field is saved automatically); `GameState` holds only the rules.
- The look is a wooden desk: objects are pixel art drawn at 2x (`assets/sprites/desk/`), writing is BrysonHand, ink on
  paper or white with a dark outline on wood. Only keycaps use the pixel font. Buttons are `HandwrittenButton`.
- A keycap shows one big letter and one small thing: its value, or its upgrade's `PatternIcon` picture. Cards add one
  short sentence (three lines at most). An effect that needs more is probably too complicated.
- Nothing is thrown away by surprise: check `Upgrade.can_apply()` and `replaces()` before putting a keycap on a key.
- `Scoring.score_word(ctx)` is pure: it changes only the `RunContext`, never the run, so it scores and projects alike.
  It records a `ScoreEvent` for everything that happens; `game_ui.gd` replays those events on the keys and never
  works out points itself. Trinket `on_score` hooks follow the same rule; money and counters go in `on_word_played`.
- New trinkets and bosses: drop a script in `content/trinkets/` or `content/bosses/` (constants + hooks, see the base class).
  `Trinket` and `Boss` are rules only; `TrinketView` and `Keyboard` draw them.
- After changing rules: run `tests/test_rules.tscn` (F6). After changing numbers: run `dev/bot_runs.tscn` and check
  `GameState.TARGETS` still fits.
- New upgrades: drop a `.tres` in `keyboard/keycaps/upgrades/defs/`; `Defs` finds it. A new kind of content is one line in `Defs._ready()`.
