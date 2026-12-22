class_name FloatText extends Label
## A number that pops out of something, rises and fades. Call FloatText.pop().


## `at` is the middle of the text, in `parent`'s space. `size_px` is the font size: bigger news, bigger text.
static func pop(parent: Node, text_: String, at: Vector2, color: Color, size_px: int = 20, hold: float = 0.15) -> void:
	var label := FloatText.new()
	label.text = text_
	label.theme_type_variation = &"PopNumber"
	label.add_theme_font_size_override("font_size", size_px)
	label.modulate = color
	label.z_index = 20
	parent.add_child(label)
	label._rise(at, hold)


func _rise(at: Vector2, hold: float) -> void:
	var box := get_minimum_size()
	pivot_offset = box / 2
	position = at - box / 2
	scale = Vector2.ONE * 0.4
	var t := create_tween()
	t.tween_property(self, "scale", Vector2.ONE, 0.12).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	t.parallel().tween_property(self, "position:y", position.y - 10, 0.12).set_ease(Tween.EASE_OUT)
	t.tween_interval(hold)
	t.tween_property(self, "position:y", position.y - 24, 0.25)
	t.parallel().tween_property(self, "modulate:a", 0.0, 0.25)
	t.tween_callback(queue_free)
