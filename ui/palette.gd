class_name Palette
## Colors that carry meaning across the game. Change one here and every screen follows.

# Upgrade rarity, indexed by Upgrade.Rarity
const RARITY: Array[Color] = [Color("#bbbbbb"), Color("#4cd964"), Color("#4da3ff"), Color("#ffb300")]
const NO_UPGRADE := Color("#999999")

# Typed word, by GameState.WordCheck
const WORD_VALID := Color(0.622, 0.883, 0.56, 1.0)
const WORD_USED := Color(1.0, 0.294, 0.37)
const WORD_INVALID := Color(0.72, 0.68, 0.62)

# Upgrade text
const MULT := Color("#d8483a")
const VALUE := Color("#3b82f6")

# Day result
const SCORE_REACHED := Color.GREEN
const DAY_PASSED := Color.CHARTREUSE
const DAY_FAILED := Color.RED

# Keys, by what they do for the next word
const LIT := Color(1.0, 0.72, 0.28)
const LEGEND := Color(0.93, 0.92, 0.88)
const FINISH_LEGEND := Color(0.1, 0.08, 0.1) # on shiny, chromatic and gold caps
const JAMMED := Color(0.42, 0.22, 0.1)
const POINTS := Color(1.0, 1.0, 1.0)

# HUD
const MONEY := Color(0.95, 0.8, 0.42)
const BOSS := Color(1.0, 0.35, 0.3)
const PAPER := Color(0.89, 0.83, 0.71)
const INK := Color(0.2, 0.14, 0.12)
const PEN := Color(0.66, 0.2, 0.16) # what matters on paper: boss days, points, prices
const FADED_INK := Color(0.2, 0.14, 0.12, 0.45)
const RARITY_INK: Array[Color] = [Color("#7a6a58"), Color("#3f7a3a"), Color("#2f5f9e"), Color("#b06a10")] # RARITY, for paper
