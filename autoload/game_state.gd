extends Node
## The rules of a run: what may be played, how a day ends, what comes next. The run's data lives in `run`.
## No signals and no scene changes: the game scene asks, GameState answers.

enum WordCheck { VALID, USED, INVALID }
enum DayResult { ONGOING, PASSED, FAILED }

const WORDS_PER_DAY := 5
const START_REQUIRED_SCORE := 30
const REQUIRED_SCORE_GROWTH := 1.5 # each new day needs this much more
const MIN_WORD_LENGTH := 3
const SAVE_PATH := "user://run.cfg"

var run: RunState = _new_run()


# --- [ WORDS ] ---
## Can `word` be played right now?
func check_word(word: String) -> WordCheck:
	if word.length() < MIN_WORD_LENGTH or not ValidWords.is_valid_word(word):
		return WordCheck.INVALID
	if run.words_used_today.has(word) or run.words_used_this_week.has(word):
		return WordCheck.USED
	return WordCheck.VALID

## Score `keys` as today's next word and record it.
## Returns the scored context: its points, and events such as how much each key multiplied the score (for the pop animation).
func play_word(keys: Array[KeyData], trinkets: Array[Trinket] = []) -> RunContext:
	var ctx := make_context(keys, trinkets)
	var points := Scoring.score_word(ctx)
	run.words_used_today[ctx.word] = points
	run.score += int(points)
	run.words_remaining -= 1
	for trinket in trinkets:
		trinket.on_word_played(ctx) # after the word is recorded, so effects see the run as it now stands
	return ctx

## What `keys` would score if submitted now. Changes nothing.
func project(keys: Array[KeyData], trinkets: Array[Trinket] = []) -> float:
	return Scoring.score_word(make_context(keys, trinkets))

## A fresh context for scoring `keys`. The only place one is built, so a new field is filled here once.
func make_context(keys: Array[KeyData], trinkets: Array[Trinket] = []) -> RunContext:
	var ctx := RunContext.new(KeyData.spell(keys))
	ctx.keys = keys
	ctx.trinkets = trinkets
	ctx.run = run
	return ctx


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
	if run.score >= run.required_score:
		return DayResult.PASSED
	if run.words_remaining <= 0:
		return DayResult.FAILED
	return DayResult.ONGOING
	
func pay_day() -> int:
	if run.score == run.required_score:
		run.money += 1
	run.money += 3 + run.words_remaining
	return run.money

## Advance to the next day. The caller loads the game scene, which builds itself from this.
func start_next_day() -> void:
	run.words_used_this_week.merge(run.words_used_today) # archive today's words
	run.required_score = int(run.required_score * REQUIRED_SCORE_GROWTH)

	if run.day == RunState.Day.SUNDAY:
		run.day = RunState.Day.MONDAY
		run.week += 1
		run.words_used_this_week.clear()
	else:
		run.day = (run.day + 1) as RunState.Day

	_reset_day()
	save_run() # the run can be resumed from the start of this day

## Back to day one with fresh keys. The caller loads the game scene.
func reset_game() -> void:
	KeyboardModel.reset()
	run = _new_run()
	_delete_save() # day one has nothing to resume

func _new_run() -> RunState:
	var fresh := RunState.new()
	fresh.required_score = START_REQUIRED_SCORE
	fresh.words_remaining = WORDS_PER_DAY
	return fresh

func _reset_day() -> void:
	run.words_used_today.clear()
	run.words_remaining = WORDS_PER_DAY
	run.score = 0

func day_to_string(day: RunState.Day) -> String:
	return RunState.Day.keys()[day].capitalize()


# --- [ SAVE ] ---
## Saved at the start of every day after the first, so a run can be resumed from that day's start.
func has_saved_run() -> bool:
	return FileAccess.file_exists(SAVE_PATH)

func save_run() -> void:
	var config := ConfigFile.new()
	config.set_value("run", "state", run.to_save())
	config.set_value("run", "keys", KeyboardModel.to_save())
	config.save(SAVE_PATH)

## Back to the start of the saved day. False if there's no readable save. The caller loads the game scene.
func load_run() -> bool:
	var config := ConfigFile.new()
	if config.load(SAVE_PATH) != OK or not config.has_section_key("run", "state"): # older saves had no "state"
		return false
	run = _new_run()
	run.load_save(config.get_value("run", "state"))
	KeyboardModel.load_save(config.get_value("run", "keys", {}))
	_reset_day()
	return true

func _delete_save() -> void:
	if has_saved_run():
		DirAccess.remove_absolute(SAVE_PATH)
