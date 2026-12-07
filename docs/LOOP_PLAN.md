# Core Loop Changes (draft)

Current loop (`autoload/game_state.gd`): 5 words/day, any dictionary word, key values summed then keycap
upgrades modify, target grows ×1.5 per day forever, payday money has no sink yet.

Problems: any-word play collapses into "longest word using my upgraded keys" (solvable, word-finder cheese);
typing speed is irrelevant; exponential target has no structure; no shop = no roguelike decisions.

## 1. Shop (do first)
Money needs a sink before the loop can be judged. See `docs/SHOP_DESIGN.md`.

## 2. Constrain each day's words
Pick one to prototype, keep the others as boss/modifier ideas:
- **Letter pool**: day deals N letters (Scrabble-style); words must be built from them.
- **Broken keys**: some keycaps locked for the day.
- **Daily prompt**: "must contain R", "max one vowel", etc.
Goal: each word is a puzzle with the hand you're dealt, not a dictionary lookup.

## 3. Week = ante (Balatro blind structure)
- Mon–Fri: normal targets. Sat: harder. Sun: **boss** with a rule twist ("E is dead", "exactly 4 letters").
- Target scales per week (ante), not compounding every day. Tune by playtest.
- Boss pool as `.tres` defs, same pattern as upgrades.

## 4. Typing skill as a bonus, never a gate
- Track time/accuracy per word in `ScoreContext`.
- Small base speed bonus, plus upgrades that build around it ("+mult if typed under 2s", "×2 if no backspace").
- Slow typists must still be able to win through builds.

## 5. Player agency
- 1 reroll/discard per day (new letter pool, or skip a prompt). Upgrades can add more.

## Localization notes
- Word list swap covers Latin-alphabet languages.
- Check: AZERTY/QWERTZ if any upgrade uses key position; accented letters (keycap or fold to base letter);
  letter-specific upgrades rebalance per language. CJK (IME input) not supported.
- UI strings need translation (use Godot's `tr()` from the start).

## Order
Shop → word constraint prototype → week/boss structure → speed bonus → reroll. Playtest after each.
