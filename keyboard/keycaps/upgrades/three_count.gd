class_name ThreeCount extends Upgrade
## Fires when this key appears exactly three times.

func on_played(key: KeyData, ctx: ScoreContext) -> void:
	var word: String = ctx.word
	if word.count(key.get_key()) == 3:
		ctx.points *= multiplier
