class_name ShortStack extends Upgrade
## Fires on 3-letter words.

func on_played(_key: KeyData, ctx: RunContext) -> void:
	if ctx.word.length() == 3:
		ctx.points *= multiplier
