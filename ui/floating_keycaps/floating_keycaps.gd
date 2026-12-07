class_name FloatingKeycaps extends Control
## Menu backdrop: keycaps with random letters and finishes drifting up the screen.

const VISUAL_SCENE: PackedScene = preload("res://keyboard/keycaps/keycap_visual.tscn")
const LETTERS := "ABCDEFGHIJKLMNOPQRSTUVWXYZ"
const WRAP_MARGIN := 40.0 # a scale-2 keycap is 40px, so it's fully off-screen before it wraps

@export var amount: int = 30
@export var speed: float = 12.0 ## px per second for near keycaps; far ones move at half speed
@export_range(0.0, 1.0) var rare_chance: float = 0.1 ## chance a keycap gets a special finish
@export var far_tint: Color = Color(0.45, 0.5, 0.6) ## darkens far keycaps so they read as background

var _keys: Array[KeycapVisual] = []
var _speeds: Array[float] = []
var _finishes: Array[KeycapMaterial] = []


func _ready() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE
	_finishes = _available_finishes()
	var bounds: Vector2 = get_viewport_rect().size
	# Far half first, so tree order draws them behind the near half.
	for i in amount:
		var far: bool = i < amount / 2.0
		var key := VISUAL_SCENE.instantiate() as KeycapVisual
		key.scale = Vector2.ONE if far else Vector2(2, 2)
		key.modulate = far_tint if far else Color.WHITE
		add_child(key)
		_keys.append(key)
		_speeds.append(randf_range(0.3, 0.7) if far else randf_range(0.8, 1.3))
		_respawn(key, randf_range(0.0, bounds.y))


func _process(delta: float) -> void:
	var bottom: float = get_viewport_rect().size.y + WRAP_MARGIN
	for i in _keys.size():
		var key: KeycapVisual = _keys[i]
		key.position.y -= speed * _speeds[i] * delta
		if key.position.y < -WRAP_MARGIN:
			_respawn(key, bottom)


# --- [ SPAWNING ] ---

func _respawn(key: KeycapVisual, y: float) -> void:
	key.position = Vector2(randf_range(0.0, get_viewport_rect().size.x), y)
	key.setup(LETTERS[randi() % LETTERS.length()], _random_finish())


func _random_finish() -> KeycapMaterial:
	if _finishes.is_empty() or randf() >= rare_chance:
		return null
	return _finishes.pick_random()


## Finishes allowed to float by. Once unlocks exist, return only the ones the player has unlocked.
func _available_finishes() -> Array[KeycapMaterial]:
	return KeycapMaterial.load_all()
