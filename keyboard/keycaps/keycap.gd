class_name Keycap extends Node2D
## A drawn key. Keyboard sets `data` before adding it and calls press() when it's typed.

signal hovered(keycap: Keycap)
signal unhovered

const SOUND_DIR := "res://assets/sounds/sfx/keyboard_sounds/"
# config.json names keys like the web does (KeyQ, Digit1, Comma); these are the symbol ones
const CODE_NAMES := {",": "Comma", ".": "Period", "/": "Slash", ";": "Semicolon", "'": "Quote",
	"[": "BracketLeft", "]": "BracketRight", "-": "Minus", "=": "Equal"}
const FLASH_COLOR := Color(2, 2, 2) # >1.0 so HDR glow picks it up

static var _sound_defs: Dictionary = JSON.parse_string(
	FileAccess.get_file_as_string(SOUND_DIR + "config.json")).definitions

var data: KeyData # set by Keyboard before _ready
var _flash_tween: Tween
var _press_tween: Tween

@onready var label: Label = %Label
@onready var sprite: AnimatedSprite2D = %Sprite
@onready var backlight: PointLight2D = %Backlight
@onready var sfx: AudioStreamPlayer2D = %SFX
@onready var hover_area: Area2D = %HoverArea


func _ready() -> void:
	label.text = data.get_label()
	var def = _sound_defs.get(_sound_code())
	if def: sfx.stream = load(SOUND_DIR + def.audio_file) # unlisted keys keep the scene's default
	backlight.color = _rest_color()
	_apply_material()
	data.changed.connect(_apply_material)
	hover_area.mouse_entered.connect(hovered.emit.bind(self))
	hover_area.mouse_exited.connect(unhovered.emit)
	sprite.animation_finished.connect(sprite.play.bind("default")) # back to up once the press ends


func press() -> void:
	flash()
	sprite.frame = 0 # restart the down frames even if a fast tap is still playing
	sprite.play("pressed")
	sfx.play()

func flash(color: Color = FLASH_COLOR) -> void:
	# Kill the old tweens so fast typing doesn't make them fight
	if _flash_tween: _flash_tween.kill()
	if _press_tween: _press_tween.kill()

	# Backlight: snap to flash color, then ease back to rest
	_flash_tween = create_tween()
	_flash_tween.tween_property(backlight, "color", color, 0.04)
	_flash_tween.tween_method(func(t: float) -> void:
		backlight.color = color.lerp(_rest_color(), t),
		0.0, 1.0, 0.6).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_EXPO)

	# Key press: squash down, spring back
	_press_tween = create_tween()
	_press_tween.tween_property(self, "scale", Vector2(0.9, 0.9), 0.04)
	_press_tween.tween_property(self, "scale", Vector2.ONE, 0.25)\
		.set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BACK)


func _apply_material() -> void:
	sprite.material = data.material.shader_material if data.material else null

func _rest_color() -> Color:
	if data.upgrade:
		return Color(data.upgrade.color) * 1.5
	return Color.BLACK # black light = off

func _sound_code() -> String:
	var ch := data.get_label()
	if ch in CODE_NAMES: return CODE_NAMES[ch]
	return ("Digit" if ch.is_valid_int() else "Key") + ch
