class_name LetterDisplay extends Label
## One letter of the typed word in WordDisplay, with marks for what its key is about to do.

const STYLE := preload("res://ui/letter_display.tres") # font, outline, shadow
const DOT := 4.0
const MULT_FONT_SIZE := 14

var _dots := 0 # times the key will score
var _dot_color := Color.WHITE
var _mult := "" # what its upgrade will multiply by


func _draw() -> void:
	var width := _dots * (DOT + 1.0) - 1.0
	for i in _dots:
		draw_rect(Rect2((size.x - width) / 2.0 + i * (DOT + 1.0), size.y - 1.0, DOT, DOT), _dot_color)
	if _mult:
		var font := get_theme_font("font", "PopNumber")
		var at := Vector2(-20.0, 2.0)
		draw_string_outline(font, at, _mult, HORIZONTAL_ALIGNMENT_CENTER, size.x + 40.0, MULT_FONT_SIZE, 5, Color.BLACK)
		draw_string(font, at, _mult, HORIZONTAL_ALIGNMENT_CENTER, size.x + 40.0, MULT_FONT_SIZE, _dot_color)


func set_letter(letter: String, color: Color) -> void:
	text = letter
	label_settings = STYLE.duplicate() # own copy, so set_color() only touches this letter
	set_color(color)

func set_color(color: Color) -> void:
	label_settings.font_color = color

## One dot under the letter per time its key will score, and the multiplier its upgrade will add above it.
func set_marks(dots: int, mult: String, color: Color) -> void:
	_dots = dots
	_mult = mult
	_dot_color = color
	queue_redraw()

## Hop when it scores. Bigger hits hop higher and flash brighter.
func jump(strength: float) -> void:
	pivot_offset = size / 2
	var tween := create_tween()
	tween.tween_property(self, "scale", Vector2.ONE * (1.15 + 0.2 * strength), 0.05)
	tween.parallel().tween_property(self, "modulate", Color.WHITE * (1.0 + strength), 0.05)
	tween.tween_property(self, "scale", Vector2.ONE, 0.2).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.parallel().tween_property(self, "modulate", Color.WHITE, 0.2)
