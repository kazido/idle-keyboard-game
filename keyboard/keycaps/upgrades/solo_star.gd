class_name SoloStar extends Upgrade
## Fires when this key appears exactly once.

func on_played(key: KeyData, ctx: ScoreContext) -> void:
	if Words.count(ctx.word, key.get_key()) == 1:
		ctx.points *= multiplier
