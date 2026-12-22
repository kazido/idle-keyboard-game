extends Node2D
## The last boss is beaten: a look at the finished keyboard, then play on or start over.

const MUSIC := preload("res://assets/sounds/music/day_completed.wav")
const WAVE_DELAY := 0.05 # between keys as the light runs across the board

@onready var keyboard: Keyboard = %Keyboard
@onready var title: RichTextLabel = %Title
@onready var best_word: Label = %BestWord
@onready var keep_going_button: Button = %KeepGoing
@onready var new_run_button: Button = %NewRun


func _ready() -> void:
	Music.play(MUSIC)
	_build()
	await _intro()
	keep_going_button.grab_focus() # Enter / Space press it
	_wave()


# --- [ SETUP ] ---
func _build() -> void:
	best_word.text = "best word: %s  %s" % [GameState.run.best_word, TextHelper.format_score(GameState.run.best_points)]
	keep_going_button.pressed.connect(_leave.bind(false))
	new_run_button.pressed.connect(_leave.bind(true))

func _leave(new_run: bool) -> void:
	keep_going_button.disabled = true
	new_run_button.disabled = true
	if new_run:
		GameState.reset_game()
		Transition.change_scene(Scenes.GAME)
	else:
		Transition.change_scene(GameState.next_screen(Scenes.RUN_WON))


# --- [ ANIMATION ] ---
func _intro() -> void:
	var t := create_tween()
	t.tween_property(title, "scale", Vector2.ONE, 0.4).from(Vector2.ZERO) \
		.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	await t.finished

## Every key goes down in turn, each in its own color.
func _wave() -> void:
	for row in KeyData.LETTER_ROWS:
		for letter in row:
			var keycap := keyboard.get_keycap(letter)
			keycap.fire(randf_range(0.9, 1.2), keycap.data.upgrade.color if keycap.data.upgrade else Color.WHITE, 1.3)
			await get_tree().create_timer(WAVE_DELAY, false).timeout
