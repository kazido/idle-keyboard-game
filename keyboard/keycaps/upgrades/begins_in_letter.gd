class_name BeginsInLetter extends Upgrade
## Fires when the word starts with this key.

func on_played(key: KeyData, ctx: ScoreContext) -> void:
	if ctx.word.begins_with(key.get_key()):
		ctx.points *= multiplier
