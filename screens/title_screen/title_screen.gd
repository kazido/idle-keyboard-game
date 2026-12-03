extends CanvasLayer
## First screen: start a new run, resume a saved one, change settings or quit.

@onready var menu: VBoxContainer = %Menu
@onready var start_button: Button = %StartGame
@onready var resume_button: Button = %ResumeGame
@onready var settings_button: Button = %Settings
@onready var quit_button: Button = %Quit
@onready var settings_menu: SettingsMenu = %SettingsMenu


func _ready() -> void:
	Music.play(preload("res://assets/sounds/music/menu_theme.tres")) # intro plays once, then auto-advances to the loop
	PauseMenu.can_pause = false
	resume_button.visible = GameState.has_saved_run() # only saved from day 2 on
	start_button.pressed.connect(_start_game)
	resume_button.pressed.connect(_resume_game)
	settings_button.pressed.connect(_open_settings)
	settings_menu.closed.connect(menu.show)
	quit_button.pressed.connect(get_tree().quit) # Settings saves itself on exit

func _exit_tree() -> void:
	PauseMenu.can_pause = true # every other screen can pause


func _start_game() -> void:
	GameState.reset_game()
	Transition.change_scene(Scenes.GAME)

## Back to the start of the saved day, so a stuck player can retry it.
func _resume_game() -> void:
	if not GameState.load_run(): # unreadable save: start fresh rather than load a broken run
		GameState.reset_game()
	Transition.change_scene(Scenes.GAME)

func _open_settings() -> void:
	menu.hide()
	settings_menu.open()
