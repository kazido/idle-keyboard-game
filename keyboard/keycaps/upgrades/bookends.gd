class_name Bookends extends Upgrade
## Fires when the word starts and ends with this key.

func on_played(key: KeyData, ctx: ScoreContext) -> void:
	var word: String = ctx.word
	if word.ends_with(key.get_key()) and word.begins_with(key.get_key()):
		ctx.points *= multiplier
