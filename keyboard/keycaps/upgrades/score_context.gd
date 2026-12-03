class_name ScoreContext extends RefCounted
## What an upgrade sees while a word is scored. Upgrades change `points`; the rest is read-only info.

var points: float = 0.0
var word: String
var words_remaining: int
var words_used_today: Dictionary
var words_used_this_week: Dictionary


func _init(p_word: String = "", p_words_remaining: int = 0,
		p_used_today: Dictionary = {}, p_used_this_week: Dictionary = {}) -> void:
	word = p_word
	words_remaining = p_words_remaining
	words_used_today = p_used_today
	words_used_this_week = p_used_this_week
