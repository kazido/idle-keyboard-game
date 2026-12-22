class_name ValueUpgrade extends Upgrade
## Permanently raises key.value; never takes the multiplier slot.

@export var amount: int = 1


## Value stacks, so it can go anywhere any number of times.
func can_apply(_key: KeyData) -> bool:
	return true

func replaces(_key: KeyData) -> bool:
	return false

func apply(key: KeyData) -> void:
	key.value += amount

func get_description() -> String:
	return description % TextHelper.value_string(amount)

func get_amount() -> String:
	return "+%d" % amount
