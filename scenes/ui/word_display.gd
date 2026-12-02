extends HBoxContainer
class_name WordDisplay


signal word_animated(word: String)

func _ready() -> void:
	# Listen for updates from WordManager
	WordInput.word_changed.connect(_update_buffer)
	GameState.word_scored.connect(_submit_buffer)

## Called whenever the word input changes
func _update_buffer(keys: Array[KeyData], state: WordInput.WordState) -> void:
	var color: Color
	
	match state:
		WordInput.WordState.INVALID:
			color = Color.DIM_GRAY
		WordInput.WordState.USED:
			color = Color(1.0, 0.294, 0.37, 1.0)
		WordInput.WordState.VALID:
			color = Color(0.296, 0.95, 0.0, 1.0)
			
	var letters = get_children()
	
	while letters.size() < keys.size():
		var key: KeyData = keys[letters.size()]
		
		var label := LetterDisplay.new()
		label.set_letter(key, color)
		
		add_child(label)
		#label.bounce() # TODO: Fix the label slamming into place
		letters.append(label)
		
	# Remove the deleted letters
	while letters.size() > keys.size():
		letters[-1].queue_free()
		letters.pop_back()
		
	# Update the color of existing letters
	for letter in letters:
		letter.add_theme_color_override("font_color", color)
		
## Called whenever the word is submitted
func _submit_buffer(_keys: Array[KeyData], key_mults: Array[float]) -> void:
	var word := WordInput.get_word_string() # read before clear_buffer() empties it
	await animate_submission(key_mults)
	
	WordInput.clear_buffer()
		
	word_animated.emit(word)


func animate_submission(key_mults: Array[float]) -> void:
	var letters = get_children()
	var last: Tween
	for i in letters.size():
		var mult: float = key_mults[i] if i < key_mults.size() else 1.0
		last = letters[i].pop(mult, i * 0.05)
	if last: await last.finished
	await get_tree().create_timer(0.2).timeout
