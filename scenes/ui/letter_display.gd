extends Label
class_name LetterDisplay

const FONT := preload("res://fonts/Silkscreen-Bold.ttf")

func set_letter(key: KeyData, color: Color) -> void:
	text = key.get_key()
	add_theme_font_override("font", FONT)
	add_theme_font_size_override("font_size", 40)
	add_theme_color_override("font_color", color)
	add_theme_constant_override("outline_size", 8)
	add_theme_color_override("font_outline_color", Color(0.07, 0.07, 0.07))
	add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.8))
	add_theme_constant_override("shadow_offset_x", 3)
	add_theme_constant_override("shadow_offset_y", 4)

## Pop up and settle. Bigger mult = bigger pop (x1 small, x2 medium, x8+ big).
func pop(mult: float, delay: float) -> Tween:
	var t: float = clampf(log(maxf(mult, 1.0)) / log(2.0), 0.0, 4.0)
	var rest_y := position.y
	pivot_offset = size / 2
	var tween := create_tween().set_parallel(true)
	tween.tween_property(self, "position:y", rest_y - (8 + 8 * t), 0.08).set_delay(delay)\
		.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tween.tween_property(self, "scale", Vector2.ONE * (1.15 + 0.15 * t), 0.08).set_delay(delay)
	if t > 0: # upgraded key fired: flash bright (hdr_2d is on)
		tween.tween_property(self, "modulate", Color(1.5 + t * 0.5, 1.5 + t * 0.5, 1.5 + t * 0.5), 0.08).set_delay(delay)
	tween.chain().tween_property(self, "position:y", rest_y, 0.25 + 0.05 * t)\
		.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_property(self, "scale", Vector2.ONE, 0.25 + 0.05 * t)\
		.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_property(self, "modulate", Color.WHITE, 0.3)
	return tween
