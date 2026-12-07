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
	var ctx := ScoreContext.new("C")
	Scoring.score_word([c] as Array[KeyData], ctx)
	assert(ctx.points == 1 + polish.amount)

	print("scoring OK")

func _score(word: String, upgrades: Dictionary, words_remaining := 5) -> float:
	var keys := {}
	var buffer: Array[KeyData] = []
	for c in word:
		var code: Key = OS.find_keycode_from_string(c)
		if not keys.has(code):
			keys[code] = KeyData.new(code)
			if upgrades.has(code):
				upgrades[code].apply(keys[code])
		buffer.append(keys[code])
	var ctx := ScoreContext.new(word, words_remaining)
	Scoring.score_word(buffer, ctx)
	return ctx.points
