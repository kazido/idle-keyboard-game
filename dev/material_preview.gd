extends Node2D
## Dev tool: every keycap material side by side, for tuning their .tres files. Open the scene and press F6.
## `--capture <dir>` after `--` on the command line saves a few frames there and quits.

const KEYCAP := preload("res://keyboard/keycaps/keycap.tscn")
const LETTERS := "KEYBOARD"
const PITCH := 18.0 # same spacing as Keyboard, so effects that flow across keys look like in game
const ROW_HEIGHT := 26.0

@onready var keys_root: Node2D = %Keys


func _ready() -> void:
	var finishes: Array = [null]
	finishes.append_array(KeycapMaterial.load_all())
	for r in finishes.size():
		var row_y := r * ROW_HEIGHT
		_add_row_name("Plastic" if finishes[r] == null else finishes[r].display_name, row_y)
		for i in LETTERS.length():
			var key := KeyData.new(LETTERS.unicode_at(i) as Key)
			key.material = finishes[r]
			var keycap: Keycap = KEYCAP.instantiate()
			keycap.data = key
			keycap.position = Vector2(i * PITCH, row_y)
			keys_root.add_child(keycap)

	var args := OS.get_cmdline_user_args()
	var i := args.find("--capture")
	if i != -1 and i + 1 < args.size():
		_capture(args[i + 1])


func _add_row_name(text: String, y: float) -> void:
	var label := Label.new()
	label.text = text
	label.scale = Vector2(0.25, 0.25) # same trick as the keycap label: big font, scaled down, stays crisp
	label.add_theme_font_size_override("font_size", 32)
	label.position = Vector2(-60, y - 6)
	keys_root.add_child(label)

func _capture(dir: String) -> void:
	for n in 4:
		await get_tree().create_timer(0.6).timeout
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png(dir.path_join("preview_%d.png" % n))
	get_tree().quit()
