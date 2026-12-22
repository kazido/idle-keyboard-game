class_name WordCards extends Control
## The day's words on a notepad: how many are left, and what the played ones scored.

const PAGE := preload("res://assets/sprites/desk/notepad.png")
const PIXEL := 2.0
const FIRST_LINE := 46.0
const LINE_HEIGHT := 18.0 # the ruled lines on the page
const LEFT := 10.0
const WIDTH := 104.0
const FONT_SIZE := 13

var _written: Array[Dictionary] = [] # {word, points}
var _total := GameState.WORDS_PER_DAY


func _draw() -> void:
	var font := get_theme_font("font", "PaperText")
	draw_texture_rect(PAGE, Rect2(Vector2.ZERO, PAGE.get_size() * PIXEL), false)
	var left := _total - _written.size()
	var heading := "%d word%s left" % [left, "" if left == 1 else "s"]
	draw_string(font, Vector2(LEFT, 25), heading, HORIZONTAL_ALIGNMENT_CENTER, WIDTH, 16, Palette.PEN if left == 1 else Palette.INK)
	for i in _total:
		var at := Vector2(LEFT, FIRST_LINE + i * LINE_HEIGHT)
		if i >= _written.size():
			draw_string(font, at, "%d." % (i + 1), HORIZONTAL_ALIGNMENT_LEFT, -1, FONT_SIZE, Palette.FADED_INK)
			continue
		var points := TextHelper.format_score(_written[i].points)
		var points_width := font.get_string_size(points, HORIZONTAL_ALIGNMENT_LEFT, -1, FONT_SIZE).x
		draw_string(font, at + Vector2(WIDTH - points_width, 0), points, HORIZONTAL_ALIGNMENT_LEFT, -1, FONT_SIZE, Palette.PEN)
		draw_string(font, at, _written[i].word, HORIZONTAL_ALIGNMENT_LEFT, WIDTH - points_width - 6, FONT_SIZE, Palette.INK)


func setup(words_left: int, played: Dictionary[String, float]) -> void:
	_total = words_left + played.size()
	for word in played:
		_written.append({"word": word, "points": played[word]})
	queue_redraw()

func write(word: String, points: float) -> void:
	_written.append({"word": word, "points": points})
	queue_redraw()
