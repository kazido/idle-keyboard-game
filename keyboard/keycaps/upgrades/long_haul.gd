class_name LongHaul extends Upgrade
## Fires on words of 7+ letters.

func on_played(_key: KeyData, ctx: ScoreContext) -> void:
	if ctx.word.length() >= 7:
		ctx.points *= multiplier
