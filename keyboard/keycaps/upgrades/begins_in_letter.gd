class_name BeginsInLetter extends Upgrade
## Fires when the word starts with this key.

func on_played(key: KeyData, ctx: RunContext) -> void:
	if Words.begins_with(ctx.word, key.get_key()):
		ctx.points *= multiplier
