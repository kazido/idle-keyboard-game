class_name KeyData extends RefCounted

var keycode: Key
var value: int = 1
var upgrade: Upgrade = null

func _init(p_keycode: Key, p_value: int = 1) -> void:
	keycode = p_keycode
	value = p_value

func get_key() -> String:
	return OS.get_keycode_string(keycode)
