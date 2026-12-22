extends Trinket
## Doubles the first word of the day.

const ID := "mug"
const NAME := "Coffee Mug"
const PATTERN := "Iiiii"
const AMOUNT := "x2"
const CAPTION := "first word"
const ICON := preload("res://content/trinkets/icons/mug.png")
const RARITY := Upgrade.Rarity.COMMON


func on_score(ctx: RunContext) -> void:
	if ctx.is_first_word():
		ctx.points *= 2.0
