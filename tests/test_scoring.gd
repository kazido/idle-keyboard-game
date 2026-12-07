@tool
extends EditorScript
## Scoring self-check. Open in the script editor, then File > Run (Ctrl+Shift+X).
## Prints "scoring OK" or stops at the first failing assert.

func _run() -> void:
	# No upgrades: 1 point per letter
	assert(_score("CAT", {}) == 3)

	# TimesTwo on A fires once per A: AREA = 4 * 2 * 2
	var times_two: Upgrade = preload("res://keyboard/keycaps/upgrades/defs/times_two.tres")
	assert(_score("AREA", {KEY_A: times_two}) == 4 * times_two.multiplier ** 2)

	# Condition misses: EndsInLetter on T does nothing for "TEA"
	var ends_in: Upgrade = preload("res://keyboard/keycaps/upgrades/defs/ends_in_letter.tres")
	assert(_score("TEA", {KEY_T: ends_in}) == 3)
	assert(_score("CAT", {KEY_T: ends_in}) == 3 * ends_in.multiplier)

	# FinalStand only on the last word of the day
	var final_stand: Upgrade = preload("res://keyboard/keycaps/upgrades/defs/final_stand.tres")
	assert(_score("DOG", {KEY_D: final_stand}, 2) == 3)
	assert(_score("DOG", {KEY_D: final_stand}, 1) == 3 * final_stand.multiplier)

	# Upgrades that use the shared Words checks. An upgrade fires once per copy of its key in the word.
	var double_tap: Upgrade = preload("res://keyboard/keycaps/upgrades/defs/double_tap.tres")
	assert(_score("BOOK", {KEY_O: double_tap}) == 4 * double_tap.multiplier ** 2)
	assert(_score("BOX", {KEY_O: double_tap}) == 3)
	var bookends: Upgrade = preload("res://keyboard/keycaps/upgrades/defs/bookends.tres")
	assert(_score("SAYS", {KEY_S: bookends}) == 4 * bookends.multiplier ** 2)
	assert(_score("SAY", {KEY_S: bookends}) == 3)
	var mirror: Upgrade = preload("res://keyboard/keycaps/upgrades/defs/mirror.tres")
	assert(_score("LEVEL", {KEY_V: mirror}) == 5 * mirror.multiplier)
	assert(_score("LEVER", {KEY_V: mirror}) == 5)
	var three_count: Upgrade = preload("res://keyboard/keycaps/upgrades/defs/three_count.tres")
	assert(_score("EERIE", {KEY_E: three_count}) == 5 * three_count.multiplier ** 3)
	assert(_score("EASE", {KEY_E: three_count}) == 4)

	# Value upgrades raise key.value and leave the multiplier slot empty
	var polish: ValueUpgrade = preload("res://keyboard/keycaps/upgrades/defs/polish.tres")
	var c := KeyData.new(KEY_C)
	polish.apply(c)
	assert(c.value == 1 + polish.amount and c.upgrade == null)
	var ctx := RunContext.new("C")
	ctx.keys = [c] as Array[KeyData]
	assert(Scoring.score_word(ctx) == 1 + polish.amount)

	# Events: one KEY_SCORED per letter, one UPGRADE_FIRED per upgrade that changed the points
	var area := _context("AREA", {KEY_A: times_two})
	Scoring.score_word(area)
	assert(area.count(ScoreEvent.Type.KEY_SCORED) == 4)
	assert(area.count(ScoreEvent.Type.UPGRADE_FIRED, "A") == 2)
	assert(area.count(ScoreEvent.Type.UPGRADE_FIRED, "R") == 0)
	var expected_mults: Array[float] = [times_two.multiplier, 1.0, 1.0, times_two.multiplier]
	assert(area.key_mults() == expected_mults)

	# Trinkets' on_score runs after the keys, and scoring never touches the run
	var trinket := DoubleTrinket.new()
	var with_trinket := _context("CAT", {})
	with_trinket.trinkets = [trinket] as Array[Trinket]
	assert(Scoring.score_word(with_trinket) == 6)
	assert(with_trinket.run.score == 0 and with_trinket.run.words_used_today.is_empty())
	trinket.free()

	# RunState round-trips through its save dictionary, and unknown or missing fields are harmless
	var run := RunState.new()
	run.day = RunState.Day.FRIDAY
	run.money = 7
	run.words_used_this_week["CAT"] = 3.0
	run.trinket_state["bobblehead"] = {"letter": "S"}
	var loaded := RunState.new()
	var saved := run.to_save()
	saved["field_from_the_future"] = 1
	loaded.load_save(saved)
	assert(loaded.day == RunState.Day.FRIDAY and loaded.money == 7)
	assert(loaded.words_used_this_week["CAT"] == 3.0 and loaded.trinket_state["bobblehead"].letter == "S")

	print("scoring OK")

func _score(word: String, upgrades: Dictionary, words_remaining := 5) -> float:
	return Scoring.score_word(_context(word, upgrades, words_remaining))

func _context(word: String, upgrades: Dictionary, words_remaining := 5) -> RunContext:
	var keys := {}
	var buffer: Array[KeyData] = []
	for c in word:
		var code: Key = OS.find_keycode_from_string(c)
		if not keys.has(code):
			keys[code] = KeyData.new(code)
			if upgrades.has(code):
				upgrades[code].apply(keys[code])
		buffer.append(keys[code])
	var ctx := RunContext.new(word)
	ctx.keys = buffer
	ctx.run.words_remaining = words_remaining
	return ctx


class DoubleTrinket extends Trinket:
	func on_score(ctx: RunContext) -> void:
		ctx.points *= 2
