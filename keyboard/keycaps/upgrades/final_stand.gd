class_name FinalStand extends Upgrade
## Fires on the last word of the day.

func on_played(_key: KeyData, ctx: RunContext) -> void:
	if ctx.run.words_remaining == 1:
		ctx.points *= multiplier
