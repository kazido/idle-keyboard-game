extends Node
## The run's state (day, week, score, words used) and the rules that change it.
## No signals and no scene changes: the game scene asks, GameState answers.

enum Day { MONDAY, TUESDAY, WEDNESDAY, THURSDAY, FRIDAY, SATURDAY, SUNDAY }
enum WordCheck { VALID, USED, INVALID }
enum DayResult { ONGOING, PASSED, FAILED }

const WORDS_PER_DAY := 5
const START_REQUIRED_SCORE := 30
const REQUIRED_SCORE_GROWTH := 1.5 # each new day needs this much more
const MIN_WORD_LENGTH := 3
const SAVE_PATH := "user://run.cfg"

var score: int = 0
var money: int = 0
var required_score: int = START_REQUIRED_SCORE
var words_remaining: int = WORDS_PER_DAY
var current_day: Day = Day.MONDAY
var current_week: int = 1
var words_used_today: Dictionary[String, float] = {}
var words_used_this_week: Dictionary[String, float] = {}


# --- [ WORDS ] ---
## Can `word` be played right now?
func check_word(word: String) -> WordCheck:
	if word.length() < MIN_WORD_LENGTH or not ValidWords.is_valid_word(word):
		return WordCheck.INVALID
	if words_used_today.has(word) or words_used_this_week.has(word):
		return WordCheck.USED
	return WordCheck.VALID

## Score `keys` as today's next word and record it.
## Returns how much each key multiplied the score (for the pop animation).
func play_word(keys: Array[KeyData]) -> Array[float]:
	var word := KeyData.spell(keys)
	var ctx := ScoreContext.new(word, words_remaining, words_used_today, words_used_this_week)
	var key_mults := Scoring.score_word(keys, ctx)
	words_used_today[word] = ctx.points
	score += int(ctx.points)
	words_remaining -= 1
	return key_mults


# --- [ DAY FLOW ] ---
## The screen that follows `screen` (a Scenes path) once it's done. The run's shape lives here, so screens
## never hardcode what comes after them: Saturday's boss and Sunday's shop are new branches in this one place.
func next_screen(screen: String) -> String:
	match screen:
		Scenes.GAME:
			return Scenes.DAY_FAILED if day_result() == DayResult.FAILED else Scenes.DAY_COMPLETED
		Scenes.DAY_COMPLETED:
			return Scenes.UPGRADE_SELECTION
		Scenes.UPGRADE_SELECTION, Scenes.DAY_FAILED:
			return Scenes.GAME
	push_error("No screen follows " + screen)
	return Scenes.TITLE

func day_result() -> DayResult:
	if score >= required_score:
		return DayResult.PASSED
	if words_remaining <= 0:
		return DayResult.FAILED
	return DayResult.ONGOING
	
func pay_day() -> int:
	if score == required_score:
		money += 1
	money += 3 + words_remaining
	return money

## Advance to the next day. The caller loads the game scene, which builds itself from this.
func start_next_day() -> void:
	words_used_this_week.merge(words_used_today) # archive today's words
	required_score = int(required_score * REQUIRED_SCORE_GROWTH)

	if current_day == Day.SUNDAY:
		current_day = Day.MONDAY
		current_week += 1
		words_used_this_week.clear()
	else:
		current_day = (current_day + 1) as Day

	_reset_day()
	save_run() # the run can be resumed from the start of this day

## Back to day one with fresh keys. The caller loads the game scene.
func reset_game() -> void:
	KeyboardModel.reset()
	words_used_this_week.clear()
	current_day = Day.MONDAY
	current_week = 1
	money = 0
	required_score = START_REQUIRED_SCORE
	_reset_day()
	_delete_save() # day one has nothing to resume

func _reset_day() -> void:
	words_used_today.clear()
	words_remaining = WORDS_PER_DAY
	score = 0

func day_to_string(day: Day) -> String:
	return Day.keys()[day].capitalize()


# --- [ SAVE ] ---
## Saved at the start of every day after the first, so a run can be resumed from that day's start.
func has_saved_run() -> bool:
	return FileAccess.file_exists(SAVE_PATH)

func save_run() -> void:
	var config := ConfigFile.new()
	config.set_value("run", "day", current_day)
	config.set_value("run", "week", current_week)
	config.set_value("run", "required_score", required_score)
	config.set_value("run", "money", money)
	config.set_value("run", "words_used_this_week", words_used_this_week)
	config.set_value("run", "keys", KeyboardModel.to_save())
	config.save(SAVE_PATH)

## Back to the start of the saved day. False if there's no readable save. The caller loads the game scene.
func load_run() -> bool:
	var config := ConfigFile.new()
	if config.load(SAVE_PATH) != OK:
		return false
	current_day = config.get_value("run", "day", Day.MONDAY)
	current_week = config.get_value("run", "week", 1)
	required_score = config.get_value("run", "required_score", START_REQUIRED_SCORE)
	money = config.get_value("run", "money", 0) # saves from before money was saved start broke
	words_used_this_week.assign(config.get_value("run", "words_used_this_week", {}))
	KeyboardModel.load_save(config.get_value("run", "keys", {}))
	_reset_day()
	return true

func _delete_save() -> void:
	if has_saved_run():
		DirAccess.remove_absolute(SAVE_PATH)
