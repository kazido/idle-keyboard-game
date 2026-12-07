class_name Mirror extends Upgrade
## Fires on palindromes.

func on_played(_key: KeyData, ctx: ScoreContext) -> void:
	if Words.is_palindrome(ctx.word):
		ctx.points *= multiplier
