class_name Palette
## Colors that carry meaning across the game. Change one here and every screen follows.

# Upgrade rarity, indexed by Upgrade.Rarity
const RARITY: Array[Color] = [Color("#bbbbbb"), Color("#4cd964"), Color("#4da3ff"), Color("#ffb300")]
const NO_UPGRADE := Color("#999999")

# Typed word, by GameState.WordCheck
const WORD_VALID := Color(0.216, 0.919, 0.812, 1.0)
const WORD_USED := Color(1.0, 0.294, 0.37)
const WORD_INVALID := Color.DIM_GRAY

# Upgrade text
const MULT := Color("#eb4034")
const VALUE := Color("#3b82f6")

# Day result
const SCORE_REACHED := Color.GREEN
const DAY_PASSED := Color.CHARTREUSE
const DAY_FAILED := Color.RED
