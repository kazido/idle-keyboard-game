class_name Opener extends Upgrade
## Fires on the first word of the day.

func on_played(_key: KeyData, ctx: RunContext) -> void:
	if ctx.run.words_used_today.is_empty():
		ctx.points *= multiplier
