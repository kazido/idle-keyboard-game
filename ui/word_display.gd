class_name WordDisplay extends HBoxContainer
## Shows the word being typed, colored by whether it can be played, with marks for what each key will do.

# The letters of the word being typed. Submitted letters leave this list (see take_letters) so new typing can start while they score.
var _letters: Array[LetterDisplay] = []


func show_word(keys: Array[KeyData], check: GameState.WordCheck) -> void:
	# Add the new letters
	while _letters.size() < keys.size():
		var label := LetterDisplay.new()
		add_child(label)
		_letters.append(label)
	# Remove the deleted letters
	while _letters.size() > keys.size():
		_letters.pop_back().queue_free()

	var color: Color = {
		GameState.WordCheck.INVALID: Palette.WORD_INVALID,
		GameState.WordCheck.USED: Palette.WORD_USED,
		GameState.WordCheck.VALID: Palette.WORD_VALID,
	}[check]
	for i in keys.size():
		_letters[i].set_letter(keys[i].get_key(), color)

## Mark each letter with how often its key scores and what its upgrade multiplies by, read from `ctx`'s events.
func show_marks(ctx: RunContext) -> void:
	for i in _letters.size():
		var fires := 0
		var mult := ""
		for event in ctx.events:
			if event.index != i: continue
			if event.type == ScoreEvent.Type.KEY_SCORED: fires += 1
			if event.type == ScoreEvent.Type.UPGRADE_FIRED: mult = "x" + TextHelper.format_number(event.amount)
		var color := ctx.keys[i].upgrade.color if mult else Palette.LIT
		_letters[i].set_marks(fires if fires > 1 else 0, mult, color)


## Detaches the typed letters so the display is free for the next word. The caller frees them.
func take_letters() -> Array[LetterDisplay]:
	var taken := _letters.duplicate()
	_letters.clear()
	return taken
