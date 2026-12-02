extends Node2D
class_name Keycap

@export var target_key: Key
@export var name_overwrite: String = ""
@export var alphabetic: bool = true
@export var is_unlocked: bool = true

@onready var label: Label = $Label
@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var backlight: Sprite2D = $Backlight
@onready var sfx: AudioStreamPlayer2D = $SFX

const SOUND_DIR := "res://sounds/keyboard_sounds/"
# config.json names keys like the web does (KeyQ, Digit1, Comma); these are the symbol ones
const CODE_NAMES := {",": "Comma", ".": "Period", "/": "Slash", ";": "Semicolon", "'": "Quote",
	"[": "BracketLeft", "]": "BracketRight", "-": "Minus", "=": "Equal"}
static var _sound_defs: Dictionary = JSON.parse_string(
	FileAccess.get_file_as_string(SOUND_DIR + "config.json")).definitions

var data: KeyData
var _flash_tween: Tween
var _press_tween: Tween


func _ready() -> void:
	data = KeyboardModel.get_key(target_key)
	label.text = name_overwrite if name_overwrite else get_key()
	var def = _sound_defs.get(_sound_code())
	if def: sfx.stream = load(SOUND_DIR + def.audio_file) # unlisted keys keep the scene's default
	refresh()


func _sound_code() -> String:
	var ch := char(target_key)
	if ch in CODE_NAMES: return CODE_NAMES[ch]
	return ("Digit" if ch.is_valid_int() else "Key") + ch


func _rest_color() -> Color:
	if data.upgrade:
		return Color(data.upgrade.color) * 1.5
	return Color.TRANSPARENT


func refresh() -> void:
	backlight.modulate = _rest_color()


func flash(color: Color = Color.WHITE) -> void:
	# Kill the old tweens so fast typing doesn't make them fight
	if _flash_tween: _flash_tween.kill()
	if _press_tween: _press_tween.kill()

	# Backlight: snap to flash color, then ease back to rest
	_flash_tween = create_tween()
	_flash_tween.tween_property(backlight, "modulate", color, 0.04)
	_flash_tween.tween_method(func(t: float) -> void:
		var rest := _rest_color()
		if rest.a == 0.0:
			rest = Color(color, 0.0)
		backlight.modulate = color.lerp(rest, t),
		0.0, 1.0, 0.6).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_EXPO)

	# Key press: squash down, spring back
	_press_tween = create_tween()
	_press_tween.tween_property(self, "scale", Vector2(0.9, 0.9), 0.04)
	_press_tween.tween_property(self, "scale", Vector2.ONE, 0.25)\
		.set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BACK)


func play_sound() -> void:
	sfx.play()


## Return the letter associated with the key as a string
func get_key() -> String:
	return data.get_key()


func _unhandled_input(event: InputEvent) -> void:
	if not is_unlocked: return # Don't listen to any keys we don't own yet
	if event.is_echo(): return
	if event is InputEventKey and event.keycode == target_key and event.is_pressed():
		flash()
		play_sound()
		if alphabetic: WordInput.type_letter(data)


func _on_area_2d_mouse_entered() -> void:
	%Tooltip.show_for_keycap(self)


func _on_area_2d_mouse_exited() -> void:
	%Tooltip.hide()
