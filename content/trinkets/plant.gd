extends Trinket
## Multiplies every word by a little more each day.

const ID := "plant"
const NAME := "Desk Plant"
const PATTERN := "^"
const AMOUNT := "x1.1"
const CAPTION := "grows every day"
const ICON := preload("res://content/trinkets/icons/plant.png")
const RARITY := Upgrade.Rarity.UNCOMMON


const GROWTH := 0.1


func on_score(ctx: RunContext) -> void:
	ctx.points *= _size(ctx.run)

func on_payday(run: RunState) -> int:
	my_state(run)["days"] = _days(run) + 1
	return 0

func get_amount(run: RunState) -> String:
	return "x" + TextHelper.format_number(_size(run))

func _size(run: RunState) -> float:
	return 1.0 + GROWTH * (_days(run) + 1)

## Reads without creating the state, because on_score may not change the run.
func _days(run: RunState) -> int:
	return run.trinket_state.get(ID, {}).get("days", 0)
