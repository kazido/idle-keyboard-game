extends Node

var _keys: Dictionary = {}  # Key -> KeyData

func get_key(keycode: Key) -> KeyData:
	if not _keys.has(keycode):
		_keys[keycode] = KeyData.new(keycode)
	return _keys[keycode]

func letter_keys() -> Array[KeyData]:  # A-Z; the upgrade offer filters with Upgrade.can_apply
	var result: Array[KeyData] = []
	for k: KeyData in _keys.values():
		if k.keycode >= KEY_A and k.keycode <= KEY_Z:
			result.append(k)
	return result

func reset() -> void:  # call from GameState.reset_game()
	_keys.clear()