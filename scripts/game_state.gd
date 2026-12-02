extends Node

signal day_completed
signal day_failed
signal day_started
signal word_scored(buffer: Array[KeyData], key_mults: Array[float]) # after scoring; WordDisplay animates then calls check_day_end()

enum Day { MONDAY, TUESDAY, WEDNESDAY, THURSDAY, FRIDAY, SATURDAY, SUNDAY }

func day_to_string(day: Day) -> String:
	return Day.keys()[day].capitalize()

var score: int = 0
var required_score: int = 30
var words_remaining: int = 5
var current_day: Day = Day.MONDAY
var current_week: int = 1
var words_used_today: Dictionary = {}
var words_used_this_week: Dictionary = {}

func _ready() -> void:
	WordInput.word_submitted.connect(_on_word_submitted)
	
		
func _on_word_submitted(buffer: Array):
	var word = WordInput.get_word_string()
		
	# Update the points
	var state: Dictionary = {
		"points" = 0,
		"word" = word,
		"words_remaining" = words_remaining,
		"words_used_today" = words_used_today,
		"words_used_this_week" = words_used_this_week,
	}
	var key_mults := score_word(buffer, state)

	words_used_today.set(word, state["points"])
	
	add_score(state["points"])
	
	# Decrease our remaining word count for the day
	words_remaining -= 1
	
	word_scored.emit(buffer, key_mults)

## Sum key values into state["points"], then let each key's upgrade multiply it.
## Returns how much each key multiplied the score (for the pop animation).
## Static so tests/test_scoring.gd can call it without the autoloads.
static func score_word(buffer: Array, state: Dictionary) -> Array[float]:
	for key in buffer:
		state["points"] += key.value

	var key_mults: Array[float] = []
	for key in buffer:
		var before: float = state["points"]
		if key.upgrade:
			key.upgrade.on_played(key, state)
		key_mults.append(state["points"] / before if before > 0 else 1.0)
	return key_mults

## Check win conditions. Called by WordDisplay once the submit animation finishes.
func check_day_end() -> void:
	if score >= required_score:
		day_completed.emit()
	elif words_remaining <= 0:
		day_failed.emit()

func add_score(points: int):
	score += points
	
## Reset the game back to its original state
func reset_game():
	KeyboardModel.reset()
	words_used_this_week.clear()
	current_day= Day.MONDAY
	current_week = 1
	required_score = 30
	reset_day()
	get_tree().reload_current_scene() # keycaps must re-fetch fresh KeyData after KeyboardModel.reset()
	
## Reset the day only
func reset_day():
	words_used_today.clear()
	words_remaining = 5
	score = 0
	
	day_started.emit()
	
## Start the next day
func load_next_day():
	# Archive the words used today
	words_used_this_week.merge(words_used_today)
	words_used_today.clear()
	
	words_remaining = 5
	score = 0
	required_score = int(required_score * 1.5)
	
	# Safely progress the days and weeks
	if current_day == Day.SUNDAY:
		current_day = Day.MONDAY
		current_week += 1
		words_used_this_week.clear()
	else:
		current_day = (current_day + 1) as Day

	get_tree().reload_current_scene()
		
	day_started.emit()
	
