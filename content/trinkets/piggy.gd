extends Trinket
## A little extra every payday.

const ID := "piggy"
const NAME := "Piggy Bank"
const PATTERN := "$"
const AMOUNT := "+$2"
const CAPTION := "every day"
const ICON := preload("res://content/trinkets/icons/piggy.png")
const RARITY := Upgrade.Rarity.COMMON


const PAY := 2


func on_payday(_run: RunState) -> int:
	return PAY
