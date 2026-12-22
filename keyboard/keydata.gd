class_name KeyData extends RefCounted
## One key's game data for this run: what it scores and which upgrade it carries.

## Something the keycap draws changed (value, upgrade or finish), so it should redraw.
signal changed

## Letter rows as they sit on the board, for effects that reach the keys beside this one.
const LETTER_ROWS: Array[String] = ["QWERTYUIOP", "ASDFGHJKL", "ZXCVBNM"]
## What a fresh key scores: rarer letters are worth more. Printed on the cap, so it never needs explaining.
const LETTER_VALUES: Dictionary[int, String] = {
	1: "EAIONRTLSU", 2: "DG", 3: "BCMP", 4: "FHVWY", 5: "K", 8: "JXQZ",
}
## A key's finish shows how much value has been added to it. Best first.
const FINISHES: Dictionary[int, KeycapMaterial] = {
	15: preload("res://keyboard/keycaps/materials/defs/gold.tres"),
	8: preload("res://keyboard/keycaps/materials/defs/chromatic.tres"),
	3: preload("res://keyboard/keycaps/materials/defs/shiny.tres"),
}

var keycode: Key
var value: int = 1:
	set(new_value):
		value = new_value
		material = _finish()
var upgrade: Upgrade = null:
	set(new_upgrade):
		upgrade = new_upgrade
		changed.emit()
var material: KeycapMaterial = null: # null = plain plastic
	set(new_material):
		material = new_material
		changed.emit()


func _init(p_keycode: Key, p_value: int = -1) -> void:
	keycode = p_keycode
	value = p_value if p_value >= 0 else base_value()


# --- [ IDENTITY ] ---
## Name used in words and upgrade checks ("A", "Comma").
func get_key() -> String:
	return OS.get_keycode_string(keycode)

## The character printed on the keycap ("A", ",").
func get_label() -> String:
	return char(keycode)

func is_letter() -> bool:
	return keycode >= KEY_A and keycode <= KEY_Z

## The letters directly left and right of this key.
func beside() -> Array[String]:
	var result: Array[String] = []
	for row in LETTER_ROWS:
		var i := row.find(get_label())
		if i > 0: result.append(row[i - 1])
		if i >= 0 and i < row.length() - 1: result.append(row[i + 1])
	return result

## The word these keys spell.
static func spell(keys: Array[KeyData]) -> String:
	var word := ""
	for key in keys:
		word += key.get_key()
	return word


# --- [ VALUE ] ---
func base_value() -> int:
	for points in LETTER_VALUES:
		if LETTER_VALUES[points].contains(get_label()):
			return points
	return 1

func _finish() -> KeycapMaterial:
	for needed in FINISHES:
		if value - base_value() >= needed:
			return FINISHES[needed]
	return null
