class_name Mirror extends Upgrade
## Fires on palindromes.

func on_played(_key: KeyData, ctx: ScoreContext) -> void:
	if ctx.word == ctx.word.reverse():
		ctx.points *= multiplier
