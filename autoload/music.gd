extends Node
## Plays one song at a time and crossfades between them. Survives scene changes.

var current: AudioStreamPlayer


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS # music keeps fading while the tree is paused


## Crossfade to `stream`. Does nothing if that song is already playing.
func play(stream: AudioStream, fade := 0.2) -> void:
	if is_instance_valid(current) and current.stream == stream:
		return
	stop(fade)

	var player := AudioStreamPlayer.new()
	player.bus = "Music"
	player.stream = stream
	player.volume_db = -40.0
	add_child(player)
	player.play()
	create_tween().tween_property(player, "volume_db", 0.0, fade)
	current = player

## Fade out whatever is playing, then free it.
func stop(fade := 0.6) -> void:
	if not is_instance_valid(current):
		return
	var old := current # keep a local: a new song may be assigned to `current` right after this
	current = null
	var t := create_tween()
	t.tween_property(old, "volume_db", -40.0, fade)
	t.tween_callback(old.queue_free)
