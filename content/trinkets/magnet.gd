extends Trinket
## Rare letters score three more times.

const ID := "magnet"
const NAME := "Magnet"
const AMOUNT := "+3"
const CAPTION := "extra scores for J K Q V W X Z"
const ICON := preload("res://content/trinkets/icons/magnet.png")
const RARITY := Upgrade.Rarity.UNCOMMON


const LETTERS := "JKQVWXZ"
const FIRES := 3


func extra_fires(key: KeyData, _ctx: RunContext) -> int:
	return FIRES if LETTERS.contains(key.get_key()) else 0
