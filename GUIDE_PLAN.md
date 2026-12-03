# Goal: keycap buttons and a nicer pause menu

No downloaded assets and no script changes: keep the unique names and `pause_menu.gd` keeps working.

## A. Keycap texture
- [ ] Aseprite: open the modifier keycap (18×16), File → Export As, Resize 400%, save as
	  `assets/sprites/button_keycap.png` (72×64).

## B. Theme (`themes/main_theme.tres`)
Use a type variation, so the upgrade card (also a `Button`) isn't restyled.
- [ ] Add Type `KeycapButton` (+ button in the theme editor), then set its Base Type to `Button`.
- [ ] Styles → `normal`: new `StyleBoxTexture` with `button_keycap.png`.
      Texture Margins L 4, T 4, R 8, B 4. Content Margins L 24, T 4, R 28, B 8. Modulate `#d8d8d8`.
- [ ] `hover`: duplicate of normal, Modulate white. `pressed`: duplicate, Modulate `#a8a8a8`,
      Content Margins T 8, B 4 (text drops like a pressed key).
- [ ] `focus`: `StyleBoxEmpty`.
- [ ] Colors: `font_color`, `font_hover_color`, `font_pressed_color`, `font_focus_color`,
      `font_hover_pressed_color` all `#2b2b2b`. Font Size 40.
- [ ] Type `PanelContainer` → `panel`: `StyleBoxFlat`, color `#1c1c22`, border 4 on all sides `#4f4f4f`,
      anti-aliasing off.

## C. Pause menu tree (`pause_menu.tscn`)
```
PauseMenu
├ Blur                  (set Rotation back to 0)
├ Dim                   ColorRect, Full Rect, black, alpha 0.4
└ Center                CenterContainer, Full Rect
  └ Panel               PanelContainer
    └ Margin            MarginContainer, all margins 32
      └ Layout          VBoxContainer, separation 24
        ├ Title         Label "PAUSED", size 64, centered
        ├ Main          (existing) separation 12, min width 280
        └ SettingsPanel (existing) separation 16, min width 280
          ├ Sliders     GridContainer, 2 columns, h/v separation 16
          │ ├ Label "Music", Music slider
          │ └ Label "SFX",   SFX slider
          └ Back
```
- [ ] Build `Dim`, `Center`, `Panel`, `Margin`, `Layout`, `Title`; drag `Main` and `SettingsPanel` into `Layout`.
- [ ] Add `Sliders`; drag both sliders in, replace the `RichTextLabel`s with `Label`s (size 32),
      delete the two `HBoxContainer`s.
- [ ] Sliders: min size 200×0, Size Flags Horizontal Expand+Fill, Vertical Shrink Center.
- [ ] `Resume`, `Settings`, `Quit`, `Back`: Theme Type Variation `KeycapButton`, remove font size overrides.

---

# Earlier goal: clean up every scene tree so scripts can follow one style (see CLAUDE.md)

You do the tree changes in the editor. The game may not run between steps: renamed nodes break old paths.
When every box is ticked, tell Claude. It then updates all scripts in one pass (typed `@onready var`s
using `%Name`, new scripts, signal wiring) and runs the game to check.

Rule for every step: any node a script touches gets **Access as Unique Name** (right-click the node).

## 1. One shared key tooltip (biggest win)
Right now every keycap has its own Tooltip: 45 copies of a panel with 4 labels, all in world space.
One tooltip on the UI layer is cheaper, always draws on top, and isn't squashed when a key is pressed.
- [ ] `keycap_tooltip.tscn`: change the root to a `PanelContainer` (right-click root → Change Type) and
	  delete the old inner `PanelContainer` level, so the panel sizes itself to its text. Rename the root `KeyTooltip`.
- [ ] Same scene: delete the background `ColorRect`. Instead give the root a `StyleBoxFlat` in
	  Theme Overrides → Styles → Panel with the same color.
- [ ] Same scene: rename the unnamed `RichTextLabel` to what it shows. Set the root's Mouse → Filter to `Ignore`
      so the tooltip never steals the hover.
- [ ] `keycap.tscn`: delete the `Tooltip` node.
- [ ] `game_ui.tscn`: instance `keycap_tooltip.tscn` under `UI`, name it `KeyTooltip`, unique, hidden.
      It is now screen-space: set its scale back to 1 and size the text to look right on screen.

## 2. Keycap
- [ ] `keycap.tscn`: the `AnimatedSprite2D` has a single frame, so change its type to `Sprite2D`, name it `Sprite`,
      and set Texture to `keycap1.png`.
- [ ] `SFX`: lower Max Polyphony from 100 to 4. 45 keys × 100 voices reserves far more than a fast typist needs.

## 3. Keyboard
- [ ] `TestKeycaps` (hidden tracing overlay): delete it if you're done lining keys up.
- [ ] Rename `Weird Shaped` → `SpecialKeys` and move `Other/Escape` into it (then delete `Other`).
	  Rename `Control`, `Control2`, `Control3` to the keys they really are.
- [ ] The special keys' `AnimatedSprite2D`s are single-frame too: change them to `Sprite2D`.
- [ ] Optional idea: make `Enter` and `Backspace` real keycaps so they flash and click when you submit or delete.
	  That's a feature, so it's your call and not part of this pass.

## 4. Day Completed
- [ ] Rename `ColorRect2` (a TextureRect) to what it shows. Rename `SFX` → `SlamSFX`, `Button` → `ContinueButton`,
      and its `RichTextLabel` → `ButtonLabel` (unique).
- [ ] Rename the unique `MarginContainer` → `ScorePanel` and the unique `VBoxContainer` → `ScoreRows`.
      Mark `Shaker` and `SlamSFX` unique.
- [ ] `score_row.tscn`: mark `Word` and `Points` unique. (Claude adds a `setup(word, points)` script so the
      screen stops reaching into the row.)

## 5. Day Failed
- [ ] Rename `ColorRect` → `Background`, `Label` (a RichTextLabel) → `Title`, `Button` → `TryAgainButton`, and its
      `RichTextLabel` → `ButtonLabel`. Mark `Title`, `TryAgainButton` and `ButtonLabel` unique.

## 6. Upgrade Selection
- [ ] Rename `ColorRect2` (solid near-black) → `Background` and `ColorRect` (the shader) → `ShaderBackground`,
      matching Day Completed.
- [ ] `upgrade_selection_card.tscn`: rename the root `Button` → `UpgradeCard`. Name the inner `MarginContainer` and
      `ColorRect` for what they do. Mark `PopupSFX` and `LegendaryPopupSFX` unique.

## 7. Pause Menu
- [ ] Rename `ColorRect` → `Blur`. Mark `Resume`, `Settings`, `Quit`, `Music`, `SFX`, `Back`, `Main` and
      `SettingsPanel` unique.

## 8. Game UI
- [ ] Mark `AdminButtons` unique.

## 9. Transition as a scene (matches PauseMenu)
- [ ] Create `autoload/transition.tscn`: root `CanvasLayer` named `Transition`, Layer 100, Process Mode Always,
      script `transition.gd`. Child `ColorRect` named `Fade` (unique): full rect, black, Mouse Filter Ignore, Modulate alpha 0.
- [ ] Project Settings → Globals → Autoload: point `Transition` at the `.tscn` instead of the `.gd`.
