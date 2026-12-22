extends Trinket
## Multiplies for every lit letter in the word.

const ID := "disco"
const NAME := "Disco Ball"
const PATTERN := "-!-"
const AMOUNT := "x1.2"
const CAPTION := "per lit letter"
const ICON := preload("res://content/trinkets/icons/disco.png")
const RARITY := Upgrade.Rarity.RARE


const PER_LIT := 1.2


func on_score(ctx: RunContext) -> void:
	for key in ctx.keys:
		if ctx.is_lit(key.get_key()) and not ctx.is_jammed(key.get_key()):
			ctx.points *= PER_LIT
