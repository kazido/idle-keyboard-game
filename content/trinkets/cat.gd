extends Trinket
## Sits on a different key for every word. That key scores four more times.

const ID := "cat"
const NAME := "Office Cat"
const PATTERN := "-X-"
const AMOUNT := "+4"
const CAPTION := "sits on a key"
const ICON := preload("res://content/trinkets/icons/cat.png")
const RARITY := Upgrade.Rarity.RARE


const FIRES := 4


func before_word(run: RunState) -> void:
	var free: Array[String] = []
	for letter in "EAIONRTLSUDG": # only common letters, so it is nearly always worth going for
		if letter not in run.jammed and letter != run.missing:
			free.append(letter)
	my_state(run)["key"] = free.pick_random() if free else ""

func seat(run: RunState) -> String:
	return run.trinket_state.get(ID, {}).get("key", "")

func extra_fires(key: KeyData, ctx: RunContext) -> int:
	return FIRES if key.get_key() == seat(ctx.run) else 0
