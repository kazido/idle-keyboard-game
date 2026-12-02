extends Upgrade
class_name ValueUpgrade
## Permanently raises key.value; never takes the multiplier slot.

@export var amount: int = 1

func can_apply(_key: KeyData) -> bool:
	return true

func apply(key: KeyData) -> void:
	key.value += amount

func get_description() -> String:
	return description % TextHelper.value_string(amount)
