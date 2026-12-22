class_name ScoreRow extends MarginContainer
## One "WORD .... points" line (or the "payday .... $5" one) on the day completed screen. Call setup() before adding it to the tree.

var _word: String
var _points: String

@onready var word_label: RichTextLabel = %Word
@onready var points_label: RichTextLabel = %Points


func _ready() -> void:
	word_label.text = _word
	points_label.text = _points


func setup(word: String, points: String) -> void:
	_word = word
	_points = points
