class_name DevPanel extends VBoxContainer
## Debug-build-only shortcuts, shown in the pause menu. Keeps test code out of the game scenes.

## A shortcut ran; the pause menu closes so its result can be seen.
signal action_done

const MATERIAL_PREVIEW := "res://dev/material_preview.tscn"

@onready var next_day_button: Button = %NextDay
@onready var complete_day_button: Button = %CompleteDay
@onready var lose_day_button: Button = %LoseDay
@onready var materials_row: HBoxContainer = %MaterialsRow
@onready var random_materials_button: Button = %RandomMaterials
@onready var clear_materials_button: Button = %ClearMaterials
@onready var material_preview_button: Button = %MaterialPreview


func _ready() -> void:
	visible = OS.is_debug_build()
	if not visible:
		return
	next_day_button.pressed.connect(_run.bind(_next_day))
	complete_day_button.pressed.connect(_run.bind(_end_day.bind(Scenes.DAY_COMPLETED)))
	lose_day_button.pressed.connect(_run.bind(_end_day.bind(Scenes.DAY_FAILED)))
	random_materials_button.pressed.connect(_run.bind(_random_materials))
	clear_materials_button.pressed.connect(_run.bind(_set_all_materials.bind(null)))
	material_preview_button.pressed.connect(_run.bind(Transition.change_scene.bind(MATERIAL_PREVIEW)))
	for finish in KeycapMaterial.load_all():
		var button := Button.new()
		button.text = "All " + finish.display_name
		button.pressed.connect(_run.bind(_set_all_materials.bind(finish)))
		materials_row.add_child(button)


func _run(action: Callable) -> void:
	action.call()
	action_done.emit()


# --- [ DAYS ] ---
func _next_day() -> void:
	GameState.start_next_day()
	Transition.change_scene(Scenes.GAME)

## Fake a day's worth of words so the end-of-day screens have something to show.
func _end_day(scene: String) -> void:
	var words: Dictionary[String, float] = {"CAT": 12.0, "QUIZ": 48.0, "KEYBOARD": 96.0, "JAZZY": 150.0, "ZEPHYR": 320.0}
	GameState.words_used_today.merge(words)
	Transition.change_scene(scene)


# --- [ MATERIALS ] ---
func _set_all_materials(finish: KeycapMaterial) -> void:
	for key in KeyboardModel.letter_keys():
		key.material = finish

## Each letter gets a random finish, or stays plain plastic.
func _random_materials() -> void:
	var finishes: Array = KeycapMaterial.load_all()
	finishes.append(null)
	for key in KeyboardModel.letter_keys():
		key.material = finishes.pick_random()
