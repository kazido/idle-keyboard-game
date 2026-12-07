class_name Bookends extends Upgrade
## Fires when the word starts and ends with this key.

func on_played(key: KeyData, ctx: ScoreContext) -> void:
	if Words.bookends(ctx.word, key.get_key()):
		ctx.points *= multiplier
