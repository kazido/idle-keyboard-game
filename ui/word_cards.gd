class_name WordCards extends Control
## The day's words as a stack of paper cards: blank ones are words left, written ones are words played.

const CARD := Vector2(112, 20)
const GAP := 4.0
const FONT_SIZE := 13

var _written: Array[Dictionary] = [] # {word, points}
var _total := GameState.WORDS_PER_DAY


func _draw() -> void:
	var font := get_theme_font("normal_font", "RichTextLabel")
	for i in _total:
		var at := Vector2(0, i * (CARD.y + GAP))
		var written := i < _written.size()
		var paper := Palette.PAPER if i <= _written.size() else Palette.PAPER.darkened(0.2)
		draw_rect(Rect2(at + Vector2(2, 2), CARD), Color(0, 0, 0, 0.4))
		draw_rect(Rect2(at, CARD), paper)
		if not written:
			continue
		var points := TextHelper.format_score(_written[i].points)
		var points_width := font.get_string_size(points, HORIZONTAL_ALIGNMENT_LEFT, -1, FONT_SIZE).x
		draw_string(font, at + Vector2(CARD.x - points_width - 5, 15), points, HORIZONTAL_ALIGNMENT_LEFT, -1, FONT_SIZE, Palette.BOSS.darkened(0.3))
		draw_string(font, at + Vector2(6, 15), _written[i].word, HORIZONTAL_ALIGNMENT_LEFT, CARD.x - points_width - 14, FONT_SIZE, Palette.INK)


func setup(words_left: int, played: Dictionary[String, float]) -> void:
	_total = words_left + played.size()
	for word in played:
		_written.append({"word": word, "points": played[word]})
	queue_redraw()

func write(word: String, points: float) -> void:
	_written.append({"word": word, "points": points})
	queue_redraw()
