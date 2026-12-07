class_name KeyData extends RefCounted
## One key's game data for this run: what it scores and which upgrade it carries.

## Something the keycap draws changed (its material), so it should redraw.
signal changed

var keycode: Key
var value: int = 1
var upgrade: Upgrade = null
var material: KeycapMaterial = null: # null = plain plastic
	set(value):
		material = value
		changed.emit()

func _init(p_keycode: Key, p_value: int = 1) -> void:
	keycode = p_keycode
	value = p_value

## Name used in words and upgrade checks ("A", "Comma").
func get_key() -> String:
	if keycode == KEY_SPACE: return " "
	return OS.get_keycode_string(keycode)

## The character printed on the keycap ("A", ",").
func get_label() -> String:
	return char(keycode)

func is_letter() -> bool:
	return keycode >= KEY_A and keycode <= KEY_Z

## Keys that add a character to the word (letters and space).
func is_typeable() -> bool:
	return is_letter() or keycode == KEY_SPACE

## The word these keys spell.
static func spell(keys: Array[KeyData]) -> String:
	var word := ""
	for key in keys:
		word += key.get_key()
	return word
