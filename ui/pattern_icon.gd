class_name PatternIcon extends Control
## Draws when an effect works as a tiny picture, so a card or a keycap doesn't need a sentence.
## `X` is this key and `-` is any other letter, so "X--" is "first letter" and "-XX-" is "double letter".
## `I` and `i` are the day's words: "Iiiii" is the first of five. The other glyphs are listed below.

## Rows of `#`, top to bottom. Shapes shorter than 5 rows are centered.
const GLYPHS: Dictionary[String, Array] = {
	"X": ["##", "##", "##"],
	"-": ["..", "..", "##"],
	"I": ["##", "##", "##", "##", "##"],
	"i": [".", "#", "#", "#", "."],
	"1": ["##", "##"], # as many dots as there are of the letter
	"2": ["##.##", "##.##"],
	"3": ["##.##.##", "##.##.##"],
	"4": ["#.#", "#.#", "###", "..#", "..#"],
	"7": ["###", "..#", ".#.", ".#.", ".#."],
	"+": ["...", ".#.", "###", ".#.", "..."],
	"<": [".#", "#.", ".#"],
	">": ["#.", ".#", "#."],
	"|": ["#", "#", "#", "#", "#"],
	"*": ["#.#.#", ".###.", "#####", ".###.", "#.#.#"],
	"»": ["#..#..", ".#..#.", "..#..#", ".#..#.", "#..#.."],
	"^": ["..#..", ".###.", "#.#.#", "..#..", "..#.."],
	"!": [".###.", "#####", "#####", ".###.", ".###."], # a light bulb,
	"$": [".###.", "##.##", "##.##", "##.##", ".###."], # a coin,
}
const HEIGHT := 5
const DIM: Array[String] = ["-", "i"] # drawn fainter: they're context, not the point

@export var pattern: String = "":
	set(value):
		pattern = value
		_resize()
@export var color: Color = Color.WHITE:
	set(value):
		color = value
		queue_redraw()
@export var pixel: float = 1.0: ## size of one glyph pixel
	set(value):
		pixel = value
		_resize()


func _ready() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE
	_resize()

func _draw() -> void:
	var x := roundf((size.x / pixel - _width()) / 2.0)
	for glyph in pattern:
		var rows: Array = GLYPHS[glyph]
		var top := floorf((HEIGHT - rows.size()) / 2.0)
		var tint := Color(color, color.a * 0.55) if glyph in DIM else color
		for y in rows.size():
			var row: String = rows[y]
			for i in row.length():
				if row[i] == "#":
					draw_rect(Rect2((x + i) * pixel, (top + y) * pixel, pixel, pixel), tint)
		x += rows[0].length() + 1


func _width() -> float:
	var width := 0.0
	for glyph in pattern:
		width += GLYPHS[glyph][0].length() + 1
	return maxf(width - 1, 0.0)

func _resize() -> void:
	custom_minimum_size = Vector2(_width(), HEIGHT) * pixel
	queue_redraw()
