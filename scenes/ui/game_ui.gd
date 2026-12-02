extends CanvasLayer

var day_failed_screen = preload("res://scenes/screens/day_completed/day_failed.tscn")
var day_completed_screen = preload("res://scenes/screens/day_completed/day_completed.tscn")
var upgrade_selection_screen = preload("res://scenes/screens/upgrade_selection/upgrade_selection.tscn")

# Keep track of active overlay instances so we can delete them on reset
var active_screen_overlay: Node = null


func _ready():
	# Get da music going
	Music.play(preload("res://sounds/game_loop.wav"))
	
	# Prepare UI when added to scene
	init_ui()
	
	# Listen for updates from GameState
	%WordDisplay.word_animated.connect(_on_word_submitted)
	GameState.day_completed.connect(_on_day_completed)
	GameState.day_failed.connect(_on_day_failed)
	GameState.day_started.connect(init_ui)
	
## Setup the UI for the current day
func init_ui():
	# Absolute guard: if child nodes aren't ready yet, wait until they are!
	if not is_inside_tree():
		await ready
		
	# Clean up any lingering victory/defeat popup overlay windows
	if is_instance_valid(active_screen_overlay):
		active_screen_overlay.queue_free()
		active_screen_overlay = null
	
	for child in %WordDisplay.get_children():
		child.queue_free()
	
	%Score.text = "Score: " + str(GameState.score)
	%Score.modulate = Color.WHITE
	%RequiredScore.text = "Need: " + str(GameState.required_score)
	%WordsRemainingLabel.text = "Words Remaining: " + str(GameState.words_remaining)
	
	%DayCounterLabel.text = "[wave]WEEK " + str(GameState.current_week)
	%DayCounterLabel.text += "\n" + GameState.day_to_string(GameState.current_day) + "[/wave]"
	%DayCounterLabel.modulate = Color.WHITE
	
	%Bar.max_value = GameState.required_score
	%Bar.value = GameState.score
	
	for child in %SubmittedWords.get_children():
		child.queue_free()
		
func _swap_overlay(scene: PackedScene) -> Node:
	await Transition.fade_out()
	if is_instance_valid(active_screen_overlay):
		active_screen_overlay.queue_free()
	active_screen_overlay = scene.instantiate() if scene else null
	if active_screen_overlay:
		add_child(active_screen_overlay)
	Transition.fade_in()
	return active_screen_overlay
	

# Update UI after a word is submitted
func _on_word_submitted(word: String) -> void:
	var label = Label.new()
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.text = word
	%SubmittedWords.add_child(label)
	
	%Score.text = "Score: " + str(GameState.score)
	var tween := create_tween()
	tween.tween_property(%Bar, "value", min(GameState.score, %Bar.max_value), 0.6).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	%WordsRemainingLabel.text = "Words Remaining: " + str(GameState.words_remaining)

	# Change the color of the score if it's enough
	if GameState.score >= GameState.required_score:
		%Score.modulate = Color.GREEN
	
	await tween.finished
	GameState.check_day_end()

	
## Pause scene and show day completed screen.
func _on_day_completed():
	_end_day("PASSED!", Color.CHARTREUSE)
	var screen = await _swap_overlay(day_completed_screen)
	screen.continue_pressed.connect(_show_upgrade_selection)
	screen.display_completed_day()
	
## Pause scene and show day failed screen.
func _on_day_failed():
	_end_day("FAILED", Color.RED)
	var screen = await _swap_overlay(day_failed_screen)
	screen.play_again_pressed.connect(_on_play_again)
	
func _end_day(text: String, color: Color) -> void:
	get_tree().paused = true
	%DayCounterLabel.text = text
	%DayCounterLabel.modulate = color
	
func _on_play_again() -> void:
	await _swap_overlay(null)
	get_tree().paused = false
	GameState.reset_game()

func _show_upgrade_selection() -> void:
	var screen = await _swap_overlay(upgrade_selection_screen)
	screen.upgrade_selected.connect(_on_upgrade_selected)

func _on_upgrade_selected() -> void:
	await _swap_overlay(null)
	Music.play(preload("res://sounds/game_loop.wav"))
	get_tree().paused = false
	GameState.load_next_day()
	
		
# ADMIN BUTTONS.	
func _on_complete_day_pressed() -> void:
	GameState.day_completed.emit()

func _on_next_day_pressed() -> void:
	GameState.load_next_day()

func _on_lose_day_pressed() -> void:
	GameState.day_failed.emit()
