class_name KeycapTitle extends Control
## Title animation: keycaps drop in one by one to spell `word`, then `subtitle` scribbles in underneath.
## Any key or click skips to the end. Once settled, a random key presses itself now and then.

signal finished

const VISUAL_SCENE: PackedScene = preload("res://keyboard/keycaps/keycap_visual.tscn")
const KEY_SCALE := Vector2(2, 2) # whole numbers only, so the pixel art stays even
const KEY_PITCH := 40.0 # the sprite's own transparent edge already leaves a gap between caps
const BOUNCE_IMPACT := 0.36 # TRANS_BOUNCE first touches down at about 36% of its duration

@export var word: String = "KEYBOARD"
@export var drop_height: float = 120.0
@export var stagger: float = 0.12 ## seconds between keys
@export var fall_time: float = 0.45
@export var subtitle_time: float = 0.8
@export var idle_press_interval: Vector2 = Vector2(1.5, 3.5) ## random seconds between idle key presses

var _keys: Array[KeycapVisual] = []
var _tween: Tween

@onready var keys_row: Node2D = %KeysRow
@onready var subtitle: RichTextLabel = %Subtitle
@onready var clack: AudioStreamPlayer = %Clack


func _ready() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE
	_build_keys()
	_play()


func _unhandled_input(event: InputEvent) -> void:
	var skip_pressed: bool = (event is InputEventKey or event is InputEventMouseButton) and event.is_pressed()
	if skip_pressed and _tween and _tween.is_running():
		_skip()
		get_viewport().set_input_as_handled()


# --- [ INTRO ] ---

func _build_keys() -> void:
	var first_x: float = -(word.length() - 1) * KEY_PITCH / 2.0
	for i in word.length():
		var key := VISUAL_SCENE.instantiate() as KeycapVisual
		key.scale = KEY_SCALE
		key.position = Vector2(first_x + i * KEY_PITCH, -drop_height)
		key.setup(word[i], null)
		keys_row.add_child(key)
		_keys.append(key)


func _play() -> void:
	subtitle.visible_ratio = 0.0
	_tween = create_tween().set_parallel(true)
	for i in _keys.size():
		var delay: float = i * stagger
		_tween.tween_property(_keys[i], "position:y", 0.0, fall_time).set_delay(delay)\
			.set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
		_tween.tween_callback(_play_clack).set_delay(delay + fall_time * BOUNCE_IMPACT)
	var keys_done: float = (_keys.size() - 1) * stagger + fall_time
	_tween.tween_property(subtitle, "visible_ratio", 1.0, subtitle_time).set_delay(keys_done)
	_tween.chain().tween_callback(_settle)


func _skip() -> void:
	_tween.kill()
	for key in _keys:
		key.position.y = 0.0
	subtitle.visible_ratio = 1.0
	_settle()


func _settle() -> void:
	finished.emit()
	_schedule_idle_press()


func _play_clack() -> void:
	clack.pitch_scale = randf_range(0.9, 1.1)
	clack.play()


# --- [ IDLE ] ---

func _schedule_idle_press() -> void:
	var wait: float = randf_range(idle_press_interval.x, idle_press_interval.y)
	get_tree().create_timer(wait).timeout.connect(_idle_press)


func _idle_press() -> void:
	if not is_inside_tree():
		return # the timer can outlive the screen during a scene change
	var key: KeycapVisual = _keys.pick_random()
	var press := create_tween()
	press.tween_property(key, "position:y", 2.0, 0.05)
	press.tween_property(key, "position:y", 0.0, 0.12)
	_schedule_idle_press()
