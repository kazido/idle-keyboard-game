class_name Scoring extends RefCounted
## How a word turns into points. The order lives here, once:
## 1. every key's value is added, 2. every key's upgrade runs, left to right.
## Static so tests/test_scoring.gd can call it without the autoloads.


## Score `keys` into ctx.points. Returns how much each key multiplied the score (for the pop animation).
static func score_word(keys: Array[KeyData], ctx: ScoreContext) -> Array[float]:
	for key in keys:
		ctx.points += key.value

	var key_mults: Array[float] = []
	for key in keys:
		var before := ctx.points
		if key.upgrade:
			key.upgrade.on_played(key, ctx)
		key_mults.append(ctx.points / before if before > 0 else 1.0)
	return key_mults
