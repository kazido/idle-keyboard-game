class_name WordDisplay extends HBoxContainer
## Shows the word being typed, colored by whether it can be played, and pops it on submit.

# The letters of the word being typed. Submitted letters leave this list (see take_letters) so new typing can start while they pop.
var _letters: Array[LetterDisplay] = []


func show_word(keys: Array[KeyData], check: GameState.WordCheck) -> void:
	var color: Color
	match check:
		GameState.WordCheck.INVALID: color = Palette.WORD_INVALID
		GameState.WordCheck.USED: color = Palette.WORD_USED
		GameState.WordCheck.VALID: color = Palette.WORD_VALID

	# Add the new letters
	while _letters.size() < keys.size():
		var label := LetterDisplay.new()
		label.set_letter(keys[_letters.size()], color)
		add_child(label)
		_letters.append(label)

	# Remove the deleted letters
	while _letters.size() > keys.size():
		_letters.pop_back().queue_free()

	for letter in _letters:
		letter.set_color(color)


## Detaches the typed letters so the display is free for the next word. Pass them to pop_submission().
func take_letters() -> Array[LetterDisplay]:
	var taken := _letters.duplicate()
	_letters.clear()
	return taken


## Pop each letter, bigger for keys whose upgrade fired, then free them.
func pop_submission(letters: Array[LetterDisplay], key_mults: Array[float]) -> void:
	var last: Tween
	for i in letters.size():
		var mult: float = key_mults[i] if i < key_mults.size() else 1.0
		last = letters[i].jump(mult, i * 0.05)
	if last: await last.finished
	await get_tree().create_timer(0.2, false).timeout
	for letter in letters:
		letter.queue_free()
