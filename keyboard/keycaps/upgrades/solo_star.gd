class_name SoloStar extends Upgrade
## Fires when this key appears exactly once.

func on_played(key: KeyData, ctx: ScoreContext) -> void:
	var word: String = ctx.word
	if word.count(key.get_key()) == 1:
		ctx.points *= multiplier
