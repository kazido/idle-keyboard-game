extends Node2D
class_name Keyboard

const KEYCAP := preload("res://keyboard/keycaps/keycap.tscn")
const PITCH := 18.0 # distance between key centers

# [x of first key, y of row, keys]. Each char's unicode value is its Godot keycode.
const ROWS := [
	[-104.5, -37.5, "1234567890-="],
	[-98.5, -19.5, "QWERTYUIOP[]"],
	[-89.5, -1.5, "ASDFGHJKL;'"],
	[-82.5, 16.5, "ZXCVBNM,./"],
]


func _ready() -> void:
	for row in ROWS:
		var keys: String = row[2]
		for i in keys.length():
			var key: Keycap = KEYCAP.instantiate()
			key.target_key = keys.unicode_at(i) as Key
			key.name_overwrite = keys[i]
			key.alphabetic = key.target_key >= KEY_A and key.target_key <= KEY_Z
			key.position = Vector2(row[0] + i * PITCH, row[1])
			$Keycaps.add_child(key)
