extends Trinket
## Pays for short words.

const ID := "notes"
const NAME := "Post-it Pad"
const AMOUNT := "x2"
const CAPTION := "for words of 4 letters or fewer"
const ICON := preload("res://content/trinkets/icons/notes.png")
const RARITY := Upgrade.Rarity.COMMON


func on_score(ctx: RunContext) -> void:
	if ctx.word.length() <= 4:
		ctx.points *= 2.0
