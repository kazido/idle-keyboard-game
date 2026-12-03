class_name EndsInLetter extends Upgrade
## Fires when the word ends with this key.

func on_played(key: KeyData, ctx: ScoreContext) -> void:
	if ctx.word.ends_with(key.get_key()):
		ctx.points *= multiplier
