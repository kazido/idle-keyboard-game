extends CanvasLayer
## Day completed: slams down one row per word used today and the pay, then moves on to the offers.
## Screen shape (same in every screen): _ready() = music, _build(), await _intro(), focus.

const SCORE_ROW_SCENE := preload("res://screens/day_completed/score_row.tscn")
const MUSIC := preload("res://assets/sounds/music/day_completed_short.wav")
const BUTTON_TEXT := "next day lol"
## How many score rows show before the list scrolls. Rows scroll up under the rule.
const VISIBLE_ROWS := 6
## Background vignette brightness: a faint tinted glow in the middle, near black at the corners.
const BG_CENTER_BRIGHTNESS := 0.1
const BG_EDGE_BRIGHTNESS := 0.03

@export_range(0.0, 1.0) var impact_point := 0.37

var _row_color: Color
var _shake_tween: Tween

@onready var shader_bg: ColorRect = %ShaderBackground
@onready var slam_sfx: AudioStreamPlayer = %SlamSFX
@onready var shaker: Control = %Shaker
@onready var score_panel: MarginContainer = %ScorePanel
@onready var score_scroll: ScrollContainer = %ScoreScroll
@onready var score_list: VBoxContainer = %ScoreList
@onready var score_number: RichTextLabel = %ScoreNumber
@onready var horizontal_rule: RichTextLabel = %HorizontalRule
@onready var title: RichTextLabel = %Title
@onready var button: Button = %ContinueButton
@onready var button_label: RichTextLabel = %ButtonLabel


func _ready() -> void:
	_build()
	Music.play(MUSIC)
	await _intro()
	await get_tree().create_timer(0.5).timeout
	await _slam_rows()
	await _slam_pay()
	await _intro_button()
	button.grab_focus() # Enter / Space press it


# --- [ SETUP ] ---
## Pick a random color theme and wire up the button.
func _build() -> void:
	title.scale = Vector2.ZERO
	score_panel.scale = Vector2.ZERO
	button.scale = Vector2.ZERO
	button_label.text = BUTTON_TEXT
	button.pressed.connect(_on_button_pressed)
	button.mouse_entered.connect(func() -> void: button_label.text = "[shake rate=10 level=5]%s[/shake]" % BUTTON_TEXT)
	button.mouse_exited.connect(func() -> void: button_label.text = BUTTON_TEXT)
	score_list.resized.connect(_fit_list_height)

	var hue: float = randf()
	_row_color = Color.from_hsv(hue, 0.3, 1.0)
	shader_bg.material.set_shader_parameter("center_color", Color.from_hsv(hue, 0.8, BG_CENTER_BRIGHTNESS))
	shader_bg.material.set_shader_parameter("edge_color", Color.from_hsv(hue, 0.8, BG_EDGE_BRIGHTNESS))
	horizontal_rule.modulate = _row_color
	title.add_theme_color_override("font_shadow_color", Color.from_hsv(hue, 0.75, 1.0, 0.6))

func _on_button_pressed() -> void:
	button.disabled = true # mashing Enter would change scenes twice
	await _outro()
	Transition.change_scene(GameState.next_screen(Scenes.DAY_COMPLETED))


# --- [ SCORE ROWS ] ---
## Add one row per word used today, smallest first, slamming each one down.
func _slam_rows() -> void:
	var words: Array = GameState.run.words_used_today.keys()
	words.sort_custom(func(a: String, b: String) -> bool: return GameState.run.words_used_today[a] < GameState.run.words_used_today[b])

	var total: float = 0.0
	for word: String in words:
		var points: float = GameState.run.words_used_today[word]
		total += points
		score_number.text = TextHelper.format_score(total)
		var row: ScoreRow = _add_row(word, TextHelper.format_score(points))

		await get_tree().process_frame # the row needs a frame to get its size
		if not is_inside_tree(): return # the scene changed and this screen was freed
		score_scroll.scroll_vertical = int(score_scroll.get_v_scroll_bar().max_value) # keep the newest row in view
		_slam(row, clampf(points / GameState.run.required_score, 0.0, 1.0))

		await get_tree().create_timer(0.3, false).timeout
		if not is_inside_tree(): return

## The pay lands last, as one more row.
func _slam_pay() -> void:
	var row := _add_row("payday", "+$%d" % GameState.pay_day())
	row.modulate = Palette.MONEY
	await get_tree().process_frame
	if not is_inside_tree(): return
	score_scroll.scroll_vertical = int(score_scroll.get_v_scroll_bar().max_value)
	_slam(row, 0.5)
	await get_tree().create_timer(0.3, false).timeout

func _add_row(word: String, points: String) -> ScoreRow:
	var row: ScoreRow = SCORE_ROW_SCENE.instantiate()
	row.setup(word, points)
	row.modulate = _row_color
	score_list.add_child(row)
	return row

## Grow the scroll area with the list until VISIBLE_ROWS rows fit, then it stays put and scrolls.
func _fit_list_height() -> void:
	if score_list.get_child_count() == 0: return
	var row_height: float = score_list.get_child(0).get_combined_minimum_size().y
	score_scroll.custom_minimum_size.y = minf(score_list.size.y, row_height * VISIBLE_ROWS)


# --- [ ANIMATION ] ---
func _intro() -> void:
	var t: Tween = create_tween()
	t.tween_property(score_panel, "scale", Vector2.ONE, 0.25) \
		.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	t.tween_property(title, "scale", Vector2.ONE, 0.35)\
		.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	await t.finished

## Separate from _intro: the button only appears once every row has landed.
func _intro_button() -> void:
	var t: Tween = create_tween()
	t.tween_property(button, "scale", Vector2.ONE, 0.25).from(Vector2.ZERO) \
		.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	await t.finished

func _outro() -> void:
	var t: Tween = create_tween()
	t.tween_property(button, "scale", Vector2.ZERO, 0.2).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
	t.tween_property(score_panel, "scale", Vector2.ZERO, 0.2).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
	t.tween_property(title, "scale", Vector2.ZERO, 0.2).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
	await t.finished

## Drop the row in from big and tilted. strength 0..1: bigger words hit harder.
func _slam(row: Control, strength: float) -> void:
	row.pivot_offset = row.size / 2
	row.scale = Vector2.ONE * lerpf(2.0, 6.0, strength)
	row.rotation_degrees = randf_range(-1.0, 1.0) * lerpf(3.0, 15.0, strength)

	var dur: float = lerpf(0.1, 0.25, strength)
	var tween: Tween = create_tween().set_parallel(true)
	tween.tween_property(row, "modulate:a", 1.0, 0.05).from(0.0)
	tween.tween_property(row, "rotation_degrees", 0.0, dur)
	tween.tween_property(row, "scale", Vector2.ONE, dur).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_callback(_impact.bind(strength)).set_delay(dur * impact_point)

func _impact(strength: float) -> void:
	slam_sfx.play()
	slam_sfx.pitch_scale = minf(slam_sfx.pitch_scale + 0.1, 2.0) # each slam rises in pitch
	if strength > 0.5:
		_shake(lerpf(4.0, 14.0, (strength - 0.5) * 2.0))

func _shake(strength: float) -> void:
	if _shake_tween: _shake_tween.kill() # a new shake replaces the old one instead of fighting it
	_shake_tween = create_tween()
	for i: int in range(6):
		_shake_tween.tween_property(shaker, "position", Vector2(randf_range(-1, 1), randf_range(-1, 1)) * strength, 0.03).set_ease(Tween.EASE_IN_OUT)
		strength *= 0.7
	_shake_tween.tween_property(shaker, "position", Vector2.ZERO, 0.03)
