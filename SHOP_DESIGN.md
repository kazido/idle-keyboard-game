# Design: money, trinkets, end-of-day shop (DRAFT, needs decisions)

## Loop
Day ends (passed) -> payday -> roll 3 keycaps (keep/sell) -> shop -> Day X -> next day.

## Money (proposal)
- Payday = base pay + bonus per unused word + small bonus for overflow score (score above required).
  - Unused-word bonus rewards efficient days; overflow bonus rewards big words.
- Money is spent on: shop items, rerolls (cost rises each reroll within a visit), maybe keycap slots.

## Rolled keycaps (proposal)
- 3 keycaps rolled, each = a letter + an upgrade (and later a material).
- Keep: swaps onto that letter's key (replaces its current upgrade). Sell: gives money.
- Open: can you keep more than one? Can you see the key it would replace before deciding?

## Trinkets (proposal)
- Run-wide passive items held in a few slots (e.g. 4), shown on the desk (fits the desk-objects art direction).
- Data like upgrades: `.tres` defs in a trinkets folder, a `TrinketRegistry` finds them.
- Hooks, same pattern as `BaseUpgrade.on_played(key, ctx)`:
  - `on_word_scored(ctx)`: after all keys score (e.g. +x1.5 for words with no repeated letters)
  - `on_payday(pay) -> int`: change money earned
  - `on_day_start()`: e.g. +1 word per day
- Buy price + sell value (half price). Rarity changes how often it shows up in the shop.

## Shop (proposal)
- 2-3 trinkets for sale + reroll button. Placeholder UI until the art is decided.

## Open questions
1. Are trinkets passive only, or also one-time items you use?
2. Is money also the score target, or separate? (Proposal: separate.)
3. Does a failed day end the run, or cost money/lives?
4. What is "lighting" (on the backlog), and does it tie into trinkets/the economy?
5. Do the rolled keycaps cost money to keep, or are they free with selling as the trade-off?
6. Is there a run end goal (survive N weeks)?
