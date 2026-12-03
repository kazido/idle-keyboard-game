class_name ScoreRow extends MarginContainer
## One "WORD .... points" line on the day completed screen. Call setup() before adding it to the tree.

var _word: String
var _points: int

@onready var word_label: RichTextLabel = %Word
@onready var points_label: RichTextLabel = %Points


func _ready() -> void:
	word_label.text = _word
	points_label.text = str(_points)


func setup(word: String, points: float) -> void:
	_word = word
	_points = int(points)
