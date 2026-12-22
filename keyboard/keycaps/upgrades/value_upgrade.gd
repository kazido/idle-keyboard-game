class_name ValueUpgrade extends Upgrade
## Permanently raises key.value; never takes the multiplier slot.

@export var amount: int = 1


func apply(key: KeyData) -> void:
	key.value += amount

func get_description() -> String:
	return description % TextHelper.value_string(amount)

func get_amount() -> String:
	return "+%d" % amount
