extends Trinket
## Triples the last word of the day.

const ID := "clock"
const NAME := "Alarm Clock"
const PATTERN := "iiiiI"
const AMOUNT := "x3"
const CAPTION := "last word"
const ICON := preload("res://content/trinkets/icons/clock.png")
const RARITY := Upgrade.Rarity.UNCOMMON


func on_score(ctx: RunContext) -> void:
	if ctx.is_last_word():
		ctx.points *= 3.0
