class_name TrinketView extends Node2D
## One trinket on the desk. TrinketShelf calls setup() and tells it where to sit.

signal hovered(view: TrinketView)
signal unhovered

const HOME_SIZE := 2.0
const SEAT_SIZE := 1.0 # small enough on a key to leave its letter readable

var trinket: Trinket
var home := Vector2.ZERO ## its spot on the desk

var _size := HOME_SIZE

@onready var sprite: Sprite2D = %Sprite
@onready var hover_area: Area2D = %HoverArea
@onready var sfx: AudioStreamPlayer = %SFX


func _ready() -> void:
	sprite.texture = trinket.info("ICON")
	hover_area.mouse_entered.connect(hovered.emit.bind(self))
	hover_area.mouse_exited.connect(unhovered.emit)


## Call before adding it to the tree.
func setup(p_trinket: Trinket, p_home: Vector2) -> void:
	trinket = p_trinket
	home = p_home
	position = p_home

## It did something: hop and ring.
func fire(pitch: float) -> void:
	sfx.pitch_scale = pitch
	sfx.play()
	var t := create_tween()
	t.tween_property(sprite, "scale", Vector2(1.35, 1.5) * _size, 0.06)
	t.parallel().tween_property(sprite, "rotation", randf_range(-0.25, 0.25), 0.06)
	t.tween_property(sprite, "scale", Vector2.ONE * _size, 0.3).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
	t.parallel().tween_property(sprite, "rotation", 0.0, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func drop_in() -> void:
	sprite.position.y = -60
	create_tween().tween_property(sprite, "position:y", 0.0, 0.35).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)

## Jump over to `at` (shelf space).
func hop_to(at: Vector2) -> void:
	_size = HOME_SIZE if at == home else SEAT_SIZE
	if position.is_equal_approx(at):
		return
	var t := create_tween()
	t.tween_property(self, "position", at, 0.25).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN_OUT)
	t.parallel().tween_property(sprite, "position:y", -14.0, 0.12)
	t.parallel().tween_property(sprite, "scale", Vector2.ONE * _size, 0.25)
	t.tween_property(sprite, "position:y", 0.0, 0.1)
