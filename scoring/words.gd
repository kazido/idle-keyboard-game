class_name Words extends RefCounted
## Word checks shared by upgrades and trinkets, so each rule is written once.
## `letter` is a key name as KeyData.get_key() gives it ("A", "Comma").


static func begins_with(word: String, letter: String) -> bool:
	return word.begins_with(letter)

static func ends_with(word: String, letter: String) -> bool:
	return word.ends_with(letter)

## Starts and ends with `letter`.
static func bookends(word: String, letter: String) -> bool:
	return word.begins_with(letter) and word.ends_with(letter)

static func count(word: String, letter: String) -> int:
	return word.count(letter)

## `letter` twice in a row, as in "BOOK".
static func has_double(word: String, letter: String) -> bool:
	return word.contains(letter + letter)

static func is_palindrome(word: String) -> bool:
	return word == word.reverse()
