class_name KeycapVisual extends Node2D
## A display-only keycap (sprite, legend, finish) for backgrounds and previews. No input, sound or KeyData.

var _letter: String = ""
var _finish: KeycapMaterial = null

@onready var sprite: Sprite2D = %Sprite
@onready var label: Label = %Label


func _ready() -> void:
	_apply()


# --- [ SETUP ] ---

## finish = null means plain plastic. Safe to call before or after the node enters the tree.
func setup(letter: String, finish: KeycapMaterial) -> void:
	_letter = letter
	_finish = finish
	if is_node_ready():
		_apply()


func _apply() -> void:
	label.text = _letter
	sprite.material = _finish.shader_material if _finish else null
