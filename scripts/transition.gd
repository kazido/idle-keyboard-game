extends CanvasLayer

var rect: ColorRect

func _ready() -> void:
	layer = 100
	process_mode = Node.PROCESS_MODE_ALWAYS
	
	rect = ColorRect.new()
	rect.color = Color.BLACK
	rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rect.modulate.a = 0.0
	add_child(rect)
	
func fade_out(dur := 0.3) -> void:
	var t = create_tween()
	t.tween_property(rect, "modulate:a", 1.0, dur).from(0.0)
	await t.finished

func fade_in(dur := 0.3) -> void:
	var t = create_tween()
	t.tween_property(rect, "modulate:a", 0.0, dur).from(1.0)
	await t.finished
