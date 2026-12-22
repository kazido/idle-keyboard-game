extends Node
## This run's keys (values and upgrades). Built from ROWS up front, so any scene can use them
## without the keyboard being drawn first. The Keyboard node only displays this.

## Key rows, top to bottom. Each char's unicode value is its Godot keycode.
const ROWS: Array[String] = ["1234567890-=", "QWERTYUIOP[]", "ASDFGHJKL;'", "ZXCVBNM,./"]

var letters: Dictionary[String, KeyData] = {} ## A-Z by name, for effects that reach other keys
var _keys: Dictionary[Key, KeyData] = {}


func _ready() -> void:
	reset()

func get_key(keycode: Key) -> KeyData:
	return _keys[keycode]

## The key for a letter name ("A").
func get_letter(letter: String) -> KeyData:
	return letters[letter]

## A-Z.
func letter_keys() -> Array[KeyData]:
	return letters.values()

## Each key's value and upgrade, for GameState's run save.
func to_save() -> Dictionary:
	var saved := {}
	for code in _keys: # the finish isn't saved: it follows from the value
		var key := _keys[code]
		saved[code] = {
			"value": key.value,
			"upgrade": key.upgrade.def_path if key.upgrade else "",
		}
	return saved

## Rebuild the keys from to_save()'s output.
func load_save(saved: Dictionary) -> void:
	reset()
	for code in saved:
		var key: KeyData = _keys.get(code)
		if key == null:
			continue # a key that was removed from ROWS since the save
		var data: Dictionary = saved[code]
		key.value = data.value
		if data.upgrade != "":
			(load(data.upgrade) as Upgrade).apply(key)

## Fresh keys with no upgrades. Called by GameState.reset_game().
func reset() -> void:
	_keys.clear()
	letters.clear()
	for row in ROWS:
		for i in row.length():
			var code := row.unicode_at(i) as Key
			_keys[code] = KeyData.new(code)
			if _keys[code].is_letter():
				letters[_keys[code].get_key()] = _keys[code]
