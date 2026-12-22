class_name KeycapVisual extends Node2D
## A display-only keycap (sprite, legend, finish, upgrade) for cards, menus and backgrounds. No input, sound or KeyData.

var _letter: String = ""
var _finish: KeycapMaterial = null
var _upgrade: Upgrade = null

@onready var sprite: Sprite2D = %Sprite
@onready var label: Label = %Label
@onready var pattern: PatternIcon = %Pattern


func _ready() -> void:
	_apply()


# --- [ SETUP ] ---
## finish = null means plain plastic. Safe to call before or after the node enters the tree.
func setup(letter: String, finish: KeycapMaterial, upgrade: Upgrade = null) -> void:
	_letter = letter
	_finish = finish
	_upgrade = upgrade
	if is_node_ready():
		_apply()

func _apply() -> void:
	label.text = _letter
	sprite.material = _finish.shader_material if _finish else null
	sprite.self_modulate = body_tint(_upgrade)
	label.modulate = legend_tint(_upgrade, _finish)
	pattern.color = label.modulate
	pattern.visible = _upgrade != null
	if _upgrade:
		pattern.pattern = _upgrade.pattern

## The plastic of a cap that carries `upgrade`. The one place it's decided, so cards match the keyboard.
static func body_tint(upgrade: Upgrade) -> Color:
	if upgrade == null: return Color.WHITE
	var tint := upgrade.color.lerp(Color.WHITE, 0.15) * 1.6 # the sprite is mid grey, so this brings it back up
	return Color(tint, 1.0)

## Dark print on colored or shiny caps, light print on plain ones.
static func legend_tint(upgrade: Upgrade, finish: KeycapMaterial) -> Color:
	return Palette.INK if upgrade or finish else Palette.LEGEND
