class_name Scoring extends RefCounted
## How a word turns into points. The order lives here, once:
## 1. every key's value is added, 2. every key's upgrade runs, left to right, 3. every trinket's on_score runs, in desk order.
## Pure: it only changes the ctx it's given, never the run, so the same call projects a score while typing
## and scores a submitted word. Static so tests/test_scoring.gd can call it without the autoloads.


static func score_word(ctx: RunContext) -> float:
	for i in ctx.keys.size():
		var key := ctx.keys[i]
		ctx.points += key.value
		ctx.events.append(ScoreEvent.new(ScoreEvent.Type.KEY_SCORED, key.get_key(), i, key.value))

	for i in ctx.keys.size():
		var key := ctx.keys[i]
		if not key.upgrade:
			continue
		var before := ctx.points
		key.upgrade.on_played(key, ctx)
		if before > 0 and ctx.points != before:
			ctx.events.append(ScoreEvent.new(ScoreEvent.Type.UPGRADE_FIRED, key.get_key(), i, ctx.points / before))

	for trinket in ctx.trinkets:
		trinket.on_score(ctx)

	return ctx.points
