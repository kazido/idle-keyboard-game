# The overhaul

Same desk, same hands, new loop. Inspired by Overtype, minus the reading.

## Loop
- 3 weeks, Monday to Saturday: 18 days, each with its own target and 5 words.
- Wednesday and Saturday are boss days. A shop follows each boss. The other days end with a pick of 1 of 3 keycaps.
- Beat the week 3 Saturday boss to win, then keep going in endless mode if you like.
- A word can be played once a week.

## Scoring
1. Every key adds its value, left to right. The value is printed on the cap; rarer letters are worth more. **Lit keys score twice.**
2. Every key's upgrade multiplies, once per key.
3. Every trinket multiplies.

5 random keys light up before each word. Tab moves the lights, 3 times a day.

## Building the keyboard
- Pick a keycap, then press the key it should go on. A key holds one upgrade: swapping it out takes a second press, and
  the same upgrade can't go on a key twice (value like Polish stacks).
- All 17 original upgrades are still here, with new numbers. New: Echo, Spark, Sprout, Lantern, Coin Slot.
- Value added to a key shows as its finish: +3 shiny, +8 chromatic, +15 gold.
- Spark scores the keys on both sides, so where things sit on the board matters.

## How it avoids the reading
- Each effect is a tiny picture on the keycap: `▮▁▁` first letter, `▁▁▮` last letter, `▁▮▮▁` double letter.
- While you type, dots under a letter show how often its key will score, a multiplier shows above it if its upgrade
  will fire, and a ghost on the bar shows how far the word gets you. The target turns green if the word wins the day.
- On submit the keys replay the word one by one and throw off their numbers.
- One new thing at a time: Monday words, Tuesday lights, Wednesday a boss and the first shop, Thursday Tab.
  Rarer keycaps join later.
- Cards explain themselves in one short sentence. Everything on screen is a labelled desk object: calendar, notepad,
  coins, and a sticky note with the boss's rule.

## How it differs from Balatro-likes
One growing number instead of points x mult, no hands to level, no joker slots. The keyboard itself is the board:
bosses break it (wet keys, a key that fell off, stuck keys) and trinkets touch it (the cat sits on a key).

## Left out of Overtype on purpose
Word patterns with levels, switches, macros, packs, skipping days, difficulty levels.
Switches can still come back as the post-win unlock.

## Balance
`dev/bot_runs.tscn` plays whole runs through the real rules. Bots pick the best of N random words:
N=15 never won in 30 runs, N=40 won 7 of 40, N=120 won 2 of 9. They're weaker than a person at short words and never
use Tab, so treat this as a rough guide until real people play it.
