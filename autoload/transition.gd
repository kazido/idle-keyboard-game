extends CanvasLayer
## Black fade over everything, and scene changes that use it.

var _changing := false
var _queued := "" # a change_scene() that came in mid-swap (e.g. a screen leaving in its own _ready) runs after

@onready var fade: ColorRect = %Fade


## Fade to black, swap to the scene at `path` (see Scenes), fade back in.
func change_scene(path: String) -> void:
	if _changing:
		_queued = path
		return
	_changing = true
	await fade_out()
	get_tree().change_scene_to_file(path)
	await get_tree().scene_changed
	await fade_in()
	_changing = false
	if _queued:
		var next := _queued
		_queued = ""
		change_scene(next)

func fade_out(dur := 0.3) -> void:
	var t = create_tween()
	t.tween_property(fade, "modulate:a", 1.0, dur).from(0.0)
	await t.finished

func fade_in(dur := 0.3) -> void:
	var t = create_tween()
	t.tween_property(fade, "modulate:a", 0.0, dur).from(1.0)
	await t.finished
