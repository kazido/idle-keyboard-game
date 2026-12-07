class_name Keyboard extends Node2D
## Draws KeyboardModel's keys and is the one place typing input is read.
## Emits what was typed and hovered; the game UI decides what it means.

signal letter_typed(key: KeyData)
signal backspace_pressed
signal submit_pressed
signal keycap_hovered(keycap: Keycap)
signal keycap_unhovered

const KEYCAP := preload("res://keyboard/keycaps/keycap.tscn")
const PITCH := 18.0 # distance between key centers
## Center of the first key in each KeyboardModel.ROWS row
const ROW_ORIGINS: Array[Vector2] = [Vector2(-104.5, -37.5), Vector2(-98.5, -19.5), Vector2(-89.5, -1.5), Vector2(-82.5, 16.5)]

var _keycaps: Dictionary[Key, Keycap] = {}

@onready var keycaps_root: Node2D = %Keycaps


func _ready() -> void:
	for r in KeyboardModel.ROWS.size():
		var row := KeyboardModel.ROWS[r]
		for i in row.length():
			var keycap: Keycap = KEYCAP.instantiate()
			keycap.data = KeyboardModel.get_key(row.unicode_at(i) as Key)
			keycap.position = ROW_ORIGINS[r] + Vector2(i * PITCH, 0)
			keycaps_root.add_child(keycap)
			keycap.hovered.connect(keycap_hovered.emit)
			keycap.unhovered.connect(keycap_unhovered.emit)
			_keycaps[keycap.data.keycode] = keycap

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("backspace", true): # true: holding it keeps deleting
		backspace_pressed.emit()
	elif event.is_action_pressed("submit"):
		submit_pressed.emit()
	elif event is InputEventKey and event.pressed and not event.echo and _keycaps.has(event.keycode):
		var keycap: Keycap = _keycaps[event.keycode]
		keycap.press()
		if keycap.data.is_typeable():
			letter_typed.emit(keycap.data)
	else:
		return
	get_viewport().set_input_as_handled()
