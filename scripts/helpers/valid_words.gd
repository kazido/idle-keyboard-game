extends Node

var valid_words: Dictionary = {}

func _ready():
	load_word_list()

func load_word_list():
	var file = FileAccess.open("res://scripts/helpers/words_alpha.txt", FileAccess.READ)
	if file == null:
		push_error("Could not open word list!")
		return
	# One read + split is much faster than get_line() per word. The list is already lowercase.
	for word in file.get_as_text().split("\n", false):
		valid_words[word.strip_edges()] = true # strip_edges handles CRLF if git converts the file

func is_valid_word(word: String) -> bool:
	return valid_words.has(word.to_lower())
