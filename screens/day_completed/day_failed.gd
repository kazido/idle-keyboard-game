extends CanvasLayer
## Day failed: Try Again starts a new run from day one.
## Screen shape (same in every screen): _ready() = music, _build(), await _intro(), focus.

const MUSIC := preload("res://assets/sounds/music/defeat_full.wav") # loop_begin in its import skips the intro on repeat
const BUTTON_TEXT := "Try Again"

@onready var title: RichTextLabel = %Title
@onready var best_word: Label = %BestWord
@onready var button: Button = %TryAgainButton
@onready var button_label: RichTextLabel = %ButtonLabel
@onready var button_scale: Vector2 = button.scale # the scene squashes it slightly


func _ready() -> void:
	Music.play(MUSIC)
	_build()
	await _intro()
	button.grab_focus() # Enter / Space press it


# --- [ SETUP ] ---
func _build() -> void:
	if GameState.run.best_word:
		best_word.text = "best word: %s  %s" % [GameState.run.best_word, TextHelper.format_score(GameState.run.best_points)]
	button_label.text = BUTTON_TEXT
	button.pressed.connect(_on_button_pressed)
	button.mouse_entered.connect(func(): button_label.text = "[shake rate=20 level=10]%s[/shake]" % BUTTON_TEXT)
	button.mouse_exited.connect(func(): button_label.text = BUTTON_TEXT)

func _on_button_pressed() -> void:
	button.disabled = true # mashing Enter would reset twice
	await _outro()
	GameState.reset_game()
	Transition.change_scene(GameState.next_screen(Scenes.DAY_FAILED))


# --- [ ANIMATION ] ---
func _intro() -> void:
	var t := create_tween()
	t.tween_property(title, "scale", Vector2.ONE, 0.35).from(Vector2.ZERO) \
		.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	t.tween_property(button, "scale", button_scale, 0.25).from(Vector2.ZERO) \
		.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	await t.finished

func _outro() -> void:
	var t := create_tween()
	t.tween_property(button, "scale", Vector2.ZERO, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
	t.tween_property(title, "scale", Vector2.ZERO, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
	await t.finished
