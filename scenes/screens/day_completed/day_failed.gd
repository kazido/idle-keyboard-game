extends CanvasLayer

signal play_again_pressed # game_ui resets the game

@onready var button = $Button
@onready var label = $Button/RichTextLabel

func _ready() -> void:
	button.grab_focus() # Enter / Space press it
	label.text = "Try Again"
	button.mouse_entered.connect(func(): label.text = "[shake rate=20 level=10]Try Again[/shake]")
	button.mouse_exited.connect(func(): label.text = "Try Again")
	
	Music.play(preload("res://sounds/defeat_intro.wav"))
	await Music.current.finished
	Music.play(preload("res://sounds/defeat_loop.wav"), 0.0) # no fade, so the loop starts right as the intro ends
	
func _on_button_pressed() -> void:
	button.disabled = true # mashing Enter would reset twice
	var t := create_tween()
	t.tween_property(button, "scale", Vector2.ZERO, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
	t.tween_property($Label, "scale", Vector2.ZERO, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
	await t.finished
	play_again_pressed.emit()
