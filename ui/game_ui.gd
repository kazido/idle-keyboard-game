extends CanvasLayer
## In-game HUD and the turn flow. The scene is rebuilt every day, so _ready() builds it fresh from GameState.
## A turn: type -> submit -> score -> pop the letters -> fill the bar -> check the day.

const MUSIC := preload("res://assets/sounds/music/game_loop.wav")
const MAX_WORD_LENGTH := 24
const TOOLTIP_OFFSET := Vector2(-25, -46) # from the hovered keycap's center, in keycap space

@export var keyboard: Keyboard

var _typed: Array[KeyData] = []
var _scoring := false # a word is being scored and its bar is filling: no submitting, but typing is fine
var _day_over := false # no more typing today

@onready var day_counter_label: RichTextLabel = %DayCounterLabel
@onready var words_remaining_label: Label = %WordsRemainingLabel
@onready var submitted_words: VBoxContainer = %SubmittedWords
@onready var word_display: WordDisplay = %WordDisplay
@onready var score_label: RichTextLabel = %Score
@onready var required_score_label: RichTextLabel = %RequiredScore
@onready var bar: ProgressBar = %Bar
@onready var key_tooltip: KeyTooltip = %KeyTooltip


func _ready() -> void:
	Music.play(MUSIC)
	_build()
	keyboard.letter_typed.connect(_on_letter_typed)
	keyboard.backspace_pressed.connect(_on_backspace)
	keyboard.submit_pressed.connect(_submit)
	keyboard.keycap_hovered.connect(_show_tooltip)
	keyboard.keycap_unhovered.connect(_hide_tooltip)


# --- [ HUD ] ---
func _build() -> void:
	day_counter_label.text = "[wave]WEEK %d\n%s[/wave]" % [GameState.run.week, GameState.day_to_string(GameState.run.day)]
	required_score_label.text = "Need: %d" % GameState.run.required_score
	bar.max_value = GameState.run.required_score
	bar.value = GameState.run.score
	_refresh_labels()

## Labels that change after every word
func _refresh_labels() -> void:
	score_label.text = "Score: %d" % GameState.run.score
	words_remaining_label.text = "Words Remaining: %d" % GameState.run.words_remaining
	if GameState.run.score >= GameState.run.required_score:
		score_label.modulate = Palette.SCORE_REACHED

func _add_submitted_word(word: String) -> void:
	var label := Label.new()
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.text = word
	submitted_words.add_child(label)

func _fill_bar() -> void:
	var tween := create_tween()
	tween.tween_property(bar, "value", min(GameState.run.score, bar.max_value), 0.6) \
		.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	await tween.finished

func _show_tooltip(keycap: Keycap) -> void:
	# keycap space -> screen space, so the tooltip sits by the key whatever the keyboard's transform
	key_tooltip.show_tooltip_for(keycap.data, keycap.get_global_transform_with_canvas() * TOOLTIP_OFFSET)
	
func _hide_tooltip() -> void:
	# keycap space -> screen space, so the tooltip sits by the key whatever the keyboard's transform
	key_tooltip.hide_tooltip()


# --- [ TYPING ] ---
func _on_letter_typed(key: KeyData) -> void:
	if _day_over or _typed.size() >= MAX_WORD_LENGTH:
		return
	_typed.append(key)
	_show_typed()

func _on_backspace() -> void:
	if _day_over or _typed.is_empty():
		return
	_typed.pop_back()
	_show_typed()

func _show_typed() -> void:
	word_display.show_word(_typed, GameState.check_word(KeyData.spell(_typed)))


# --- [ TURN ] ---
func _submit() -> void:
	var word := KeyData.spell(_typed)
	if _scoring or GameState.check_word(word) != GameState.WordCheck.VALID:
		return
	_scoring = true

	var scored := GameState.play_word(_typed.duplicate())
	var popping := word_display.take_letters()
	_typed.clear()
	_show_typed()
	await word_display.pop_submission(popping, scored.key_mults())
	_add_submitted_word(word)
	_refresh_labels()
	await _fill_bar()

	match GameState.day_result():
		GameState.DayResult.PASSED: _end_day("PASSED!", Palette.DAY_PASSED)
		GameState.DayResult.FAILED: _end_day("FAILED", Palette.DAY_FAILED)
		_: _scoring = false


# --- [ END OF DAY ] ---
## Show the result, then go to that day's screen. _day_over stays true: no more typing today.
func _end_day(text: String, color: Color) -> void:
	_day_over = true
	keyboard.process_mode = Node.PROCESS_MODE_DISABLED # no key flashes or clicks during the fade
	key_tooltip.hide()
	day_counter_label.text = text
	day_counter_label.modulate = color
	Transition.change_scene(GameState.next_screen(Scenes.GAME))
