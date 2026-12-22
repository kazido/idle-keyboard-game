class_name Keycap extends Node2D
## A drawn key: its legend, its value, its upgrade's picture, and whether it's lit or jammed.
## Keyboard sets `data` before adding it and calls press() when it's typed.

signal hovered(keycap: Keycap)
signal unhovered

const SOUND_DIR := "res://assets/sounds/sfx/keyboard_sounds/"
# config.json names keys like the web does (KeyQ, Digit1, Comma); these are the symbol ones
const CODE_NAMES := {",": "Comma", ".": "Period", "/": "Slash", ";": "Semicolon", "'": "Quote",
	"[": "BracketLeft", "]": "BracketRight", "-": "Minus", "=": "Equal"}
const PLAIN_TINT := Color(0.62, 0.62, 0.62) # keys that can't be typed sit back
const REST_VOLUME := 10.0

static var _sound_defs: Dictionary = JSON.parse_string(
	FileAccess.get_file_as_string(SOUND_DIR + "config.json")).definitions

var data: KeyData # set by Keyboard before _ready
var _lit := false
var _jammed := false
var _flash_tween: Tween
var _press_tween: Tween

@onready var body: Node2D = %Body
@onready var label: Label = %Label
@onready var value_label: Label = %Value
@onready var pattern: PatternIcon = %Pattern
@onready var sprite: AnimatedSprite2D = %Sprite
@onready var ring: Line2D = %Ring
@onready var glow: Sprite2D = %Glow
@onready var sfx: AudioStreamPlayer2D = %SFX
@onready var hover_area: Area2D = %HoverArea


func _ready() -> void:
	label.text = data.get_label()
	var def: Variant = _sound_defs.get(_sound_code())
	if def: sfx.stream = load(SOUND_DIR + def.audio_file) # unlisted keys keep the scene's default
	_redraw()
	data.changed.connect(_redraw)
	hover_area.mouse_entered.connect(hovered.emit.bind(self))
	hover_area.mouse_exited.connect(unhovered.emit)
	sprite.animation_finished.connect(sprite.play.bind("default")) # back to up once the press ends


# --- [ STATE ] ---
func set_state(lit: bool, jammed: bool, missing: bool) -> void:
	if lit and not _lit: # a light coming on is worth a look
		_bounce(1.15)
	_lit = lit
	_jammed = jammed
	body.visible = not missing
	_redraw()

func _redraw() -> void:
	sprite.material = data.material.shader_material if data.material and not _jammed else null
	sprite.self_modulate = _body_color()
	label.modulate = _legend_color()
	value_label.visible = data.is_letter()
	value_label.text = str(0 if _jammed else data.value)
	value_label.modulate = _legend_color()
	pattern.visible = data.upgrade != null and not _jammed
	if data.upgrade:
		pattern.pattern = data.upgrade.pattern
	pattern.color = _legend_color()
	ring.visible = _lit
	glow.modulate = _rest_glow()

func _body_color() -> Color:
	if _jammed: return Palette.JAMMED
	if not data.is_letter(): return PLAIN_TINT
	return KeycapVisual.body_tint(data.upgrade)

func _legend_color() -> Color:
	if _jammed or not data.is_letter(): return Color(Palette.LEGEND, 0.35)
	return KeycapVisual.legend_tint(data.upgrade, data.material)

func _rest_glow() -> Color:
	return Palette.LIT if _lit else Color(Palette.LIT, 0.0)


# --- [ ANIMATION ] ---
## The player typed it.
func press() -> void:
	_play_down(1.0)
	_bounce(0.9)

## It scores. Each hit in a word is pitched a little higher than the last.
func fire(pitch: float, color: Color, strength: float = 1.12) -> void:
	_play_down(pitch)
	_bounce(strength)
	if _flash_tween: _flash_tween.kill()
	glow.modulate = Color(color.r * 2.0, color.g * 2.0, color.b * 2.0, 1.0)
	_flash_tween = create_tween()
	_flash_tween.tween_property(glow, "modulate", _rest_glow(), 0.45).set_ease(Tween.EASE_OUT)

## A new upgrade lands on it.
func stamp(color: Color) -> void:
	fire(0.7, color, 1.7)

func _play_down(pitch: float) -> void:
	sprite.frame = 0 # restart the down frames even if a fast tap is still playing
	sprite.play("pressed")
	sfx.pitch_scale = pitch
	sfx.volume_db = REST_VOLUME
	sfx.play()

func _bounce(from: float) -> void:
	if _press_tween: _press_tween.kill() # or fast typing makes them fight
	_press_tween = create_tween()
	_press_tween.tween_property(body, "scale", Vector2.ONE * from, 0.04)
	_press_tween.tween_property(body, "scale", Vector2.ONE, 0.25)\
		.set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BACK)

func _sound_code() -> String:
	var ch := data.get_label()
	if ch in CODE_NAMES: return CODE_NAMES[ch]
	return ("Digit" if ch.is_valid_int() else "Key") + ch
