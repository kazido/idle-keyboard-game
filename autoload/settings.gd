extends Node
## Player settings. Kept in memory while playing; written to disk by save().

const PATH := "user://settings.cfg"
const BUSES := ["Music", "SFX"]

var _config := ConfigFile.new()


func _ready() -> void:
	_config.load(PATH) # a missing file is fine: every value has a default
	for bus in BUSES:
		_apply_volume(bus, get_volume(bus))

func _exit_tree() -> void:
	save() # covers quitting from anywhere, e.g. closing the window mid-drag

func save() -> void:
	_config.save(PATH)


func get_volume(bus: String) -> float:
	return _config.get_value("audio", bus, 1.0)

func set_volume(bus: String, linear: float) -> void:
	_config.set_value("audio", bus, linear)
	_apply_volume(bus, linear)

func _apply_volume(bus: String, linear: float) -> void:
	AudioServer.set_bus_volume_db(AudioServer.get_bus_index(bus), linear_to_db(linear))
