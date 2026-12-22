class_name CoinSlot extends Upgrade
## Pays out for every word that uses the key.

@export var pay: int = 1


func on_word_played(_key: KeyData, ctx: RunContext) -> void:
	ctx.run.money += pay

func get_amount() -> String:
	return "$%d" % pay
