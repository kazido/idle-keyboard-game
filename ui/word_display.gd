class_name WordDisplay extends HBoxContainer
## Shows the word being typed, colored by whether it can be played, and pops it on submit.


func show_word(keys: Array[KeyData], check: GameState.WordCheck) -> void:
	var color: Color
	match check:
		GameState.WordCheck.INVALID: color = Palette.WORD_INVALID
		GameState.WordCheck.USED: color = Palette.WORD_USED
		GameState.WordCheck.VALID: color = Palette.WORD_VALID

	var letters := get_children()

	# Add the new letters
	while letters.size() < keys.size():
		var label := LetterDisplay.new()
		label.set_letter(keys[letters.size()], color)
		add_child(label)
		letters.append(label)

	# Remove the deleted letters
	while letters.size() > keys.size():
		letters.pop_back().queue_free()

	for letter in letters:
		letter.set_color(color)


## Pop each letter, bigger for keys whose upgrade fired. Finishes when the last letter settles.
func animate_submission(key_mults: Array[float]) -> void:
	var letters := get_children()
	var last: Tween
	for i in letters.size():
		var mult: float = key_mults[i] if i < key_mults.size() else 1.0
		last = letters[i].jump(mult, i * 0.05)
	if last: await last.finished
	await get_tree().create_timer(0.2, false).timeout
