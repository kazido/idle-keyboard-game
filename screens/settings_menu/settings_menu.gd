class_name SettingsMenu extends VBoxContainer
## The volume settings. The pause menu and the title screen each have their own copy and listen for closed.

signal closed

@onready var music_slider: HSlider = %Music
@onready var sfx_slider: HSlider = %SFX
@onready var back_button: Button = %Back


func _ready() -> void:
	hide()
	music_slider.value_changed.connect(func(v: float) -> void: Settings.set_volume("Music", v))
	sfx_slider.value_changed.connect(func(v: float) -> void: Settings.set_volume("SFX", v))
	back_button.pressed.connect(close)

## Escape backs out of the settings only; marking it handled keeps the pause menu from also acting on it.
func _unhandled_input(event: InputEvent) -> void:
	if visible and event.is_action_pressed("ui_cancel"):
		close()
		get_viewport().set_input_as_handled()


func open() -> void:
	music_slider.set_value_no_signal(Settings.get_volume("Music"))
	sfx_slider.set_value_no_signal(Settings.get_volume("SFX"))
	show()

func close() -> void:
	Settings.save()
	hide()
	closed.emit()
