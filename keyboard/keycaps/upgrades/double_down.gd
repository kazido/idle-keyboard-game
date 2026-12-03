class_name DoubleDown extends Upgrade
## Fires when this key appears exactly twice.

func on_played(key: KeyData, ctx: ScoreContext) -> void:
	var word: String = ctx.word
	if word.count(key.get_key()) == 2:
		ctx.points *= multiplier
