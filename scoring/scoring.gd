class_name Scoring extends RefCounted
## How a word turns into points. The order lives here, once:
## 1. every key scores its value, left to right (lit keys twice), 2. every key's upgrade multiplies, once per key,
## 3. every trinket's on_score runs, in desk order.
## Pure: it only changes the ctx it's given, never the run, so the same call projects a score while typing
## and scores a submitted word. Static so tests/test_scoring.gd can call it without the autoloads.


static func score_word(ctx: RunContext) -> float:
	for i in ctx.keys.size():
		_score_key(ctx, ctx.keys[i], i)

	var done: Dictionary[Key, bool] = {} # once per key, so a card's "x4" is really x4 in "BOOK"
	for i in ctx.keys.size():
		var key := ctx.keys[i]
		if key.upgrade == null or done.has(key.keycode) or ctx.is_jammed(key.get_key()):
			continue
		done[key.keycode] = true
		var before := ctx.points
		key.upgrade.on_played(key, ctx)
		if before > 0 and ctx.points != before:
			ctx.record(ScoreEvent.Type.UPGRADE_FIRED, key.get_key(), i, ctx.points / before)

	for trinket in ctx.trinkets:
		var before := ctx.points
		trinket.on_score(ctx)
		if before > 0 and ctx.points != before:
			ctx.record(ScoreEvent.Type.TRINKET_FIRED, trinket.get_id(), -1, ctx.points / before)

	return ctx.points


static func _score_key(ctx: RunContext, key: KeyData, index: int) -> void:
	var letter := key.get_key()
	if ctx.is_jammed(letter):
		ctx.record(ScoreEvent.Type.KEY_JAMMED, letter, index, 0.0)
		return
	var fires := 2 if ctx.is_lit(letter) else 1
	if key.upgrade:
		fires += key.upgrade.extra_fires(key, ctx)
	for trinket in ctx.trinkets:
		fires += trinket.extra_fires(key, ctx)

	for i in fires:
		_add(ctx, key, index)
		if key.upgrade == null:
			continue
		for other in key.upgrade.also_fires(key):
			if ctx.board.has(other) and other != ctx.run.missing and not ctx.is_jammed(other):
				_add(ctx, ctx.board[other], index)

static func _add(ctx: RunContext, key: KeyData, index: int) -> void:
	ctx.points += key.value
	ctx.record(ScoreEvent.Type.KEY_SCORED, key.get_key(), index, key.value)
