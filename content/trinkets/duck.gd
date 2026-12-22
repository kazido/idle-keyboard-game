extends Trinket
## Loves double letters: BOOK, HAPPY.

const ID := "duck"
const NAME := "Rubber Duck"
const PATTERN := "-XX-"
const AMOUNT := "x2"
const CAPTION := "any double letter"
const ICON := preload("res://content/trinkets/icons/duck.png")
const RARITY := Upgrade.Rarity.COMMON


func on_score(ctx: RunContext) -> void:
	for i in range(1, ctx.word.length()):
		if ctx.word[i] == ctx.word[i - 1]:
			ctx.points *= 2.0
			return
