# Backlog

## Now: core loop (logic first, placeholder UI)
- [ ] Money in GameState (earned per day, spent in shop)
- [ ] Trinkets: data (.tres defs + registry, like upgrades) and their effects
- [ ] End-of-day: 3 keys rolled (keep/sell) + mini shop (trinkets, prices)

## Art direction prototype
- [ ] Test scene: top-down desk sprite + monitor sprite showing words
  - monitor = SubViewport (native px size) with Label + pixel font -> ViewportTexture on monitor sprite -> CRT shader
  - project: low base resolution, stretch mode `viewport`, nearest filter
- [ ] One 3/4 pixel keycap: body sprite (top + front), legend as label, material via shader/tint
- [ ] Roll screen in new style: 3 keycaps tossed on a table, inspect, keep/sell
- [ ] If it works: keyboard built from keycap sprites, then desk/mousepad

## Polish (wait until art is decided)
- [ ] Side-list words slam in scaled by score / letters fly into the submitted list
- [ ] Retune existing slam (day_completed `_slam`) and letter pop (`LetterDisplay.pop`) if they feel weak
- [ ] Highlight letters matching their rule before submit

## Screens / UI
- [ ] Day X transition scene; later the desk phone shows the same day/time
- [ ] Lighting indicator on the UI
- [ ] Notebook on the side, keybind to toggle (add to Keybinds)
- [ ] Game over: best-words recap + run's words floating up in background (GameState records every scored word)
