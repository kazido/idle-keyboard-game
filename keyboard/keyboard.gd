class_name Keyboard extends Node2D
## Draws KeyboardModel's keys and is the one place typing input is read.
## Emits what was typed and hovered; the screen it's in decides what it means.

signal letter_typed(key: KeyData)
signal digit_typed(digit: int)
signal backspace_pressed
signal submit_pressed
signal shuffle_pressed
signal keycap_hovered(keycap: Keycap)
signal keycap_unhovered

const KEYCAP := preload("res://keyboard/keycaps/keycap.tscn")
const PITCH := 18.0 # distance between key centers
## Center of the first key in each KeyData.LETTER_ROWS row
const ROW_ORIGINS: Array[Vector2] = [Vector2(-81, -18), Vector2(-76.5, 0), Vector2(-67.5, 18)]
const READY_TINT := Color(1.0, 1.0, 1.0)
const ENTER_TINT := Color(0.85, 1.5, 0.8) # the sprite is mid grey, so this reads as a soft green
const BLOCKED_TINT := Color(1.0, 1.0, 1.0, 0.3)
const IDLE_TINT := Color(0.62, 0.62, 0.62)

var _keycaps: Dictionary[Key, Keycap] = {}

@onready var keycaps_root: Node2D = %Keycaps
@onready var enter_sprite: Sprite2D = %EnterSprite
@onready var backspace_sprite: Sprite2D = %BackspaceSprite
@onready var tab_sprite: Sprite2D = %TabSprite


func _ready() -> void:
	for r in KeyData.LETTER_ROWS.size():
		var row := KeyData.LETTER_ROWS[r]
		for i in row.length():
			var keycap: Keycap = KEYCAP.instantiate()
			keycap.data = KeyboardModel.get_key(row.unicode_at(i) as Key)
			keycap.position = ROW_ORIGINS[r] + Vector2(i * PITCH, 0)
			keycaps_root.add_child(keycap)
			keycap.hovered.connect(keycap_hovered.emit)
			keycap.unhovered.connect(keycap_unhovered.emit)
			_keycaps[keycap.data.keycode] = keycap
	show_tab(false)
	show_can_submit(false)

## Tab comes through here because focus navigation would swallow it before _unhandled_input.
func _input(event: InputEvent) -> void:
	if event.is_action_pressed("shuffle"):
		_nudge(tab_sprite)
		shuffle_pressed.emit()
		get_viewport().set_input_as_handled()

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("backspace", true): # true: holding it keeps deleting
		_nudge(backspace_sprite)
		backspace_pressed.emit()
	elif event.is_action_pressed("submit"):
		_nudge(enter_sprite)
		submit_pressed.emit()
	elif event is InputEventKey and event.pressed and not event.echo and event.keycode >= KEY_0 and event.keycode <= KEY_9:
		digit_typed.emit(event.keycode - KEY_0)
	elif event is InputEventKey and event.pressed and not event.echo and _keycaps.has(event.keycode):
		var keycap: Keycap = _keycaps[event.keycode]
		if keycap.data.get_key() == GameState.run.missing:
			return # there's no key there to press
		keycap.press()
		letter_typed.emit(keycap.data)
	else:
		return
	get_viewport().set_input_as_handled()


# --- [ KEYS ] ---
func get_keycap(letter: String) -> Keycap:
	return _keycaps[letter.unicode_at(0) as Key]

## Show which keys are lit, jammed and missing for the next word.
func show_run(run: RunState) -> void:
	for keycap: Keycap in _keycaps.values():
		var letter := keycap.data.get_key()
		keycap.set_state(letter in run.lit, letter in run.jammed, letter == run.missing)

## The Tab key is only there when it does something.
func show_tab(can_use: bool) -> void:
	tab_sprite.visible = can_use

## While a keycap is being placed: fade the keys it can't go on. Null shows them all again.
func show_targets(upgrade: Upgrade) -> void:
	for keycap: Keycap in _keycaps.values():
		keycap.modulate = Color.WHITE if upgrade == null or upgrade.can_apply(keycap.data) else BLOCKED_TINT

## The Enter key lights up when the typed word can be played.
func show_can_submit(can: bool) -> void:
	enter_sprite.self_modulate = ENTER_TINT if can else IDLE_TINT


# --- [ ANIMATION ] ---
func _nudge(sprite: Sprite2D) -> void:
	var t := create_tween()
	t.tween_property(sprite, "scale", Vector2.ONE * 0.9, 0.04)
	t.tween_property(sprite, "scale", Vector2.ONE, 0.2).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
