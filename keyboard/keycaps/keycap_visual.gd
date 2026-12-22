class_name KeycapVisual extends Node2D
## A display-only keycap (sprite, legend, finish, upgrade) for cards, menus and backgrounds. No input, sound or KeyData.

const FINISH_TINT := Color(0.72, 0.72, 0.72) # the finishes shine; this keeps them from washing out the print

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
	sprite.self_modulate = body_tint(_upgrade, _finish)
	label.modulate = legend_tint(_finish)
	pattern.color = label.modulate
	pattern.visible = _upgrade != null
	if _upgrade:
		pattern.pattern = _upgrade.pattern

## The plastic of a cap that carries `upgrade`. The one place it's decided, so cards match the keyboard.
static func body_tint(upgrade: Upgrade, finish: KeycapMaterial) -> Color:
	if upgrade == null: return FINISH_TINT if finish else Color.WHITE
	# Dyed plastic, not neon: every cap ends up about as bright as a plain one, so white print reads on all of them
	var dye := Color.from_hsv(upgrade.color.h, minf(upgrade.color.s, 0.55), 1.0)
	if finish: return Color(dye * FINISH_TINT, 1.0)
	return Color(dye * (1.0 / maxf(dye.get_luminance(), 0.55)), 1.0)

## Dark print on the bright finishes, light print on everything else.
static func legend_tint(finish: KeycapMaterial) -> Color:
	return Palette.FINISH_LEGEND if finish else Palette.LEGEND
