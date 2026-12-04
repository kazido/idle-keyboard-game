# Design: money, trinkets, end-of-day shop

## Loop
Day ends (passed) -> payday -> keycap offer (pick 1, buy others) -> shop -> Day X -> next day.
Failed day = run over. Run = 3 weeks.

## Money (decided)
- Lives in `GameState` (`money: int`), reset in `reset_game()`, saved in `save_run()`/`load_run()`.
- Payday = base pay + bonus per unused word + small bonus (+1) for hitting the quota exactly.
  No bonus for overflow score.
- Separate from score.
- Spent on: shop trinkets, extra keycaps from the offer, rerolls (cost rises each reroll within a visit).

## Keycap offer (decided: pick 1 free, buy the others)
- 3 keycaps offered. Take one free; the other two can be bought.
- Keep = replaces that key's current upgrade. Show the key it would replace before deciding.
- Problem: upgrades on rare letters (e.g. "x3 on X") feel bad.
- Proposal: a keycap is an upgrade (style); on keep, pick its letter from 3 offered letters,
  weighted toward common letters. Choice without every run looking the same.
  Alternative: scale upgrade strength by letter rarity (X gets a bigger effect than E).

## Trinkets (decided: passive only)
- Run-wide passives in a few slots (e.g. 4), shown on the desk.
- `.tres` defs in a trinkets folder, a `TrinketRegistry` finds them.
- Hooks, same pattern as `BaseUpgrade.on_played(key, ctx)`:
  - `on_word_scored(ctx)`, `on_payday(pay) -> int`, `on_day_start()`
- Buy price + sell value (half price). Rarity changes shop frequency.

## Week shape (proposal)
- 3 weeks to win.
- Wednesday = hump day: a boss-style modifier (e.g. no vowel E, max 5-letter words) with a bigger reward.
- Saturday speed round feels like too much: open question below.

## Shop
- 2-3 trinkets for sale + reroll button. Placeholder UI until the art is decided.

## Open questions
1. Week length: keep 7 days, or Mon-Fri only (weekend = shop/rest)? Is Saturday's speed round kept?
2. Hump day reward: extra money, a free trinket, or a rare keycap?
3. Keycap letters: pick-from-3-letters, or rarity-scaled strength?
4. What is "lighting" (backlog), and does it tie into the economy?
