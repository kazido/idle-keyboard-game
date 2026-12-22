extends Trinket
## Lights up two more keys for every word.

const ID := "lamp"
const NAME := "Desk Lamp"
const PATTERN := "!"
const AMOUNT := "+2"
const CAPTION := "more lit keys"
const ICON := preload("res://content/trinkets/icons/lamp.png")
const RARITY := Upgrade.Rarity.UNCOMMON


const LIGHTS := 2


func extra_lights() -> int:
	return LIGHTS
