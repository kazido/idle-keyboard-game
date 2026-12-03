extends CanvasLayer
## Escape opens it over any scene: pauses the tree, muffles the music, and links to the settings.

## Screens that shouldn't pause (title) turn this off while they're up.
var can_pause := true

@onready var main_panel: VBoxContainer = %Main
@onready var resume_button: Button = %Resume
@onready var settings_button: Button = %Settings
@onready var main_menu_button: Button = %MainMenu
@onready var settings_menu: SettingsMenu = %SettingsMenu
@onready var dev_panel: DevPanel = %DevPanel


func _ready() -> void:
	hide()
	resume_button.pressed.connect(close)
	main_menu_button.pressed.connect(_go_to_title)
	settings_button.pressed.connect(_open_settings)
	settings_menu.closed.connect(main_panel.show)
	dev_panel.action_done.connect(close)

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel") and (visible or can_pause):
		if visible:
			close()
		else:
			open()
		get_viewport().set_input_as_handled()


func open() -> void:
	_muffle(true)
	get_tree().paused = true
	main_panel.show()
	settings_menu.hide()
	show()

func close() -> void:
	Settings.save()
	_muffle(false)
	settings_menu.hide() # a dev shortcut can close us with it open, and it would still take Escape
	hide()
	get_tree().paused = false


func _go_to_title() -> void:
	close()
	can_pause = false # no reopening during the fade
	Transition.change_scene(Scenes.TITLE)

func _open_settings() -> void:
	main_panel.hide()
	settings_menu.open()

func _muffle(on: bool) -> void:
	var filter: AudioEffectHighPassFilter = AudioServer.get_bus_effect(AudioServer.get_bus_index("Music"), 0)
	create_tween().tween_property(filter, "cutoff_hz", 2000.0 if on else 1.0, 0.3)
