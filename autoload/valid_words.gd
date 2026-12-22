extends Node
## The dictionary of playable words, loaded once at startup.

const WORD_LIST := "res://data/words_alpha.txt"

var _words: Dictionary[String, bool] = {}


func _ready() -> void:
	var file := FileAccess.open(WORD_LIST, FileAccess.READ)
	if file == null:
		push_error("Could not open word list: " + WORD_LIST)
		return
	# One read + split is much faster than get_line() per word. The list is already lowercase.
	for word in file.get_as_text().split("\n", false):
		_words[word.strip_edges()] = true # strip_edges handles CRLF if git converts the file


func is_valid_word(word: String) -> bool:
	return _words.has(word.to_lower())

## Every playable word, lowercase.
func all() -> Array[String]:
	return _words.keys()
