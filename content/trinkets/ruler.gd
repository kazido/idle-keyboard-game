extends Trinket
## Pays for long words.

const ID := "ruler"
const NAME := "Ruler"
const PATTERN := "7+"
const AMOUNT := "x1.5"
const CAPTION := "7 letters or more"
const ICON := preload("res://content/trinkets/icons/ruler.png")
const RARITY := Upgrade.Rarity.COMMON


func on_score(ctx: RunContext) -> void:
	if ctx.word.length() >= 7:
		ctx.points *= 1.5
