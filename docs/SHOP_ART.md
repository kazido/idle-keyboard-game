# Shop scene: top-down desk art

## Canvas
- 640x360, 1 art pixel = 1 canvas pixel (2x = 720p, 3x = 1080p).
- Matches existing art (keycaps 16x16, keyboard 271x105).
- Game viewport is still 1152x648 (1.8x, uneven pixels): move to 1280x720 and show art at 2x.

## Scene
1. Desk view: classic desk, top-down, with a clear "toss spot" (about 200x120).
2. Close-up: its own 640x360 drawing of that spot (don't scale up the desk art).
   Keycaps land here, pick one. Pick-keycaps about 48x48.

## Art steps
- [ ] Thumbnail: flat blocks only, placing keyboard, toss spot, trinket slots (4), shop area
- [ ] Palette (limited, ~16-32 colors) and one light direction
- [ ] Desk surface
- [ ] Props, each on its own layer (anything clickable or animated exports separately)
- [ ] Close-up background
- [ ] Close-up keycaps

Rules and economy: SHOP_DESIGN.md.
