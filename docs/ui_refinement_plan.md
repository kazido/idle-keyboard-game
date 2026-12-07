# UI Refinement Plan: The Desk

Direction (decided): one persistent **top-down pixel-art desk**. The whole run happens on it.
Shop rules/economy: SHOP_DESIGN.md. Art canvas/steps: SHOP_ART.md.

## Style rule
- **Objects = pixel art, top-down.** Keyboard, keycaps, trinkets, mug, catalog, coins.
- **Anything written = handwritten.** Notes, calendar, receipts, prices, menus. (Theme default is BrysonHand;
  keycap legends use `KeycapLegend` pixel font.)
- Colors that mean something live in `Palette`. Limited art palette (16-32 colors), one light direction.
- Nothing pops in: objects slide/drop onto the desk with tweens.

## No HUD: info lives on desk objects
| Info | Object |
|---|---|
| Week / day | Desk calendar, page tears off at day end |
| Score vs need | Notepad tally / pencil progress line |
| Words remaining | Shrinking stack of index cards (or tally marks) |
| Money | Coin jar / wallet |
| Trinkets | 4 physical spots on the desk |

## Architecture
- `Desk` scene stays loaded for the run; phases are child scenes that slide objects on/off:
  - **Typing:** keyboard slides in.
  - **Payday:** receipt prints/slides in with the breakdown (replaces Day Complete screen).
  - **Keycap offer:** keycaps tossed onto the toss spot; close-up view to pick (SHOP_ART.md).
  - **Shop:** catalog slides in.
- A small phase controller in `Desk` drives the flow; `GameState` still has no signals.
- Title, Game Over and Win stay separate scenes (they're outside a run). Title could be the desk with
  the lights off / a notebook cover.
- **Update CLAUDE.md** "each full screen is its own scene" rule: in-run phases are scenes inside `Desk`.

## Shop: mail-order catalog
- Catalog slides onto the desk; trinkets drawn on its pages, prices hand-scrawled.
- **Buy:** click item -> pen circles it (tween) -> trinket drops onto a free desk spot.
- **Reroll:** flip to next page / "new issue"; price written on the cover, rises each reroll.
- **Sell:** drag a trinket into a "return to sender" envelope (half price).
- Closing the catalog = "start next day".

## Steps
- [ ] Resolution: viewport 1280x720, art at 2x (640x360 canvas). Check every existing screen still fits.
- [ ] Thumbnail the desk (flat blocks): keyboard, calendar, notepad, card stack, coin jar, 4 trinket spots,
      toss spot, catalog rest position.
- [ ] Build `Desk` scene with placeholder blocks in those positions + phase controller.
- [ ] Move typing into the Typing phase; replace HUD labels with the desk objects (placeholder art OK).
- [ ] Payday receipt phase (port Day Complete's score rows onto a receipt).
- [ ] Keycap offer phase on the toss spot (port upgrade selection cards).
- [ ] Shop catalog phase: buy / reroll / sell, placeholder art.
- [ ] Update CLAUDE.md architecture rule.
- [ ] Title / Game Over pass in the same style.
- [ ] Final art pass (SHOP_ART.md steps).

## Perf check
- [ ] Debugger > Monitors on the desk: FPS, frame time, draw calls. Optimize only if FPS drops.
