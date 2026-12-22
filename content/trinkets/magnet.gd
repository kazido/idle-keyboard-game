extends Trinket
## Rare letters score three more times.

const ID := "magnet"
const NAME := "Magnet"
const PATTERN := "»"
const AMOUNT := "+3"
const CAPTION := "rare letters repeat"
const ICON := preload("res://content/trinkets/icons/magnet.png")
const RARITY := Upgrade.Rarity.UNCOMMON


const LETTERS := "JKQVWXZ"
const FIRES := 3


func extra_fires(key: KeyData, _ctx: RunContext) -> int:
	return FIRES if LETTERS.contains(key.get_key()) else 0
