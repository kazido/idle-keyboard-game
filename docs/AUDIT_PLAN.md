# Keyboard Warrior — working notes

User writes the code; Claude shows small fixes, guides big ones, does chores (e.g. new upgrades) itself.

## Done
- Audit fixes 1–4 (game over reset, letter-only upgrade offers, blank submitted words, dead keycap handler).
- Submit pop animation scaled by key multiplier; win/lose check after animation; Silkscreen font.
- Day summary -> upgrade screen order, Enter to continue, card roll + 1/2/3/arrow picking, rarity tiers, multiplier fix.
- 6 new upgrades (Long Haul, Short Stack, Double Tap, Opener, Mirror, Center Stage) — all COMMON, user sets tiers.

- Folder reorg: git folder case fixed; upgrade screen -> scenes/screens/upgrade_selection/; word_display/letter_display -> scenes/ui/; keydata -> keyboard/; game_ui script extracted to scenes/ui/game_ui.gd; unused files deleted; shaders snake_case.

## Pending — user implementing (guides given in chat)
- Upgrade screen: `layer = 10`; don't fade the black bg; cards grow from scale 0 (pivot = size/2 after one frame, staggered TRANS_BACK).
- Scene transitions (no jump cuts): autoload `SceneTransition` CanvasLayer (layer 100, process_mode ALWAYS) with a full-screen ColorRect/shader wipe. `func cover(cb: Callable)`: animate in, `await cb.call()`, animate out. Wrap game_ui's overlay swaps (day completed -> upgrades -> next day, game over) and GameState's `reload_current_scene()` calls. Guide plan next after the slam.
- Day summary rows slam by points (GUIDE_PLAN.md): `t = clamp(log(points)/log(200), 0, 1)`, lerp scale/rotation/duration; shake when t > 0.5.
- Visuals: WorldEnvironment Background Mode = Canvas + glow threshold ~1; keycap canvas_item shader; full-screen post-process ColorRect (screen texture, scanlines, vignette, chromatic aberration).

## Open questions / known issues
- Upgrades fire once per occurrence of the letter (Times Two on E in "eerie" = x8). Intended? Matters most for word-level upgrades.
- Final Stand description missing "is" ("if this is in the last word").
- Letters typed during the submit animation get wiped.
