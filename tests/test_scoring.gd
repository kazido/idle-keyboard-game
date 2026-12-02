@tool
extends EditorScript
## Scoring self-check. Open in the script editor, then File > Run (Ctrl+Shift+X).
## Prints "scoring OK" or stops at the first failing assert.

const GameStateScript := preload("res://scripts/game_state.gd")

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

	# Value upgrades raise key.value and leave the multiplier slot empty
	var polish: ValueUpgrade = preload("res://keyboard/keycaps/upgrades/defs/polish.tres")
	var c := KeyData.new(KEY_C)
	polish.apply(c)
	assert(c.value == 1 + polish.amount and c.upgrade == null)
	var st := {"points": 0}
	GameStateScript.score_word([c], st)
	assert(st["points"] == 1 + polish.amount)

	print("scoring OK")

func _score(word: String, upgrades: Dictionary, words_remaining := 5) -> float:
	var keys := {}
	var buffer: Array[KeyData] = []
	for c in word:
		var code: Key = OS.find_keycode_from_string(c)
		if not keys.has(code):
			keys[code] = KeyData.new(code)
			keys[code].upgrade = upgrades.get(code)
		buffer.append(keys[code])
	var state := {
		"points": 0, "word": word, "words_remaining": words_remaining,
		"words_used_today": {}, "words_used_this_week": {},
	}
	GameStateScript.score_word(buffer, state)
	return state["points"]
