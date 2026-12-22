extends Trinket
## Pays for chaining words: CAT, TREE, EGG.

const ID := "domino"
const NAME := "Domino"
const AMOUNT := "x2"
const CAPTION := "if it starts where your last word ended"
const ICON := preload("res://content/trinkets/icons/domino.png")
const RARITY := Upgrade.Rarity.UNCOMMON


func on_score(ctx: RunContext) -> void:
	if ctx.run.last_word.right(1) == ctx.word.left(1): # both empty strings never match a real word
		ctx.points *= 2.0
