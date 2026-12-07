class_name DoubleTap extends Upgrade
## Fires when this key appears twice in a row.

func on_played(key: KeyData, ctx: ScoreContext) -> void:
	if Words.has_double(ctx.word, key.get_key()):
		ctx.points *= multiplier
