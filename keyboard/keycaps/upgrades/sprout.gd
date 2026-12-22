class_name Sprout extends Upgrade
## The key gains value for good with every word that uses it.

@export var growth: int = 1


func on_word_played(key: KeyData, _ctx: RunContext) -> void:
	key.value += growth

func get_amount() -> String:
	return "+%d" % growth
