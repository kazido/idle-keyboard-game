extends CanvasLayer
## In-game HUD and the turn flow. The scene is rebuilt every day, so _ready() builds it fresh from GameState.
## A turn: type -> submit -> replay the scoring on the keys -> fill the bar -> check the day.

const MUSIC := preload("res://assets/sounds/music/game_loop.wav")
const TOOLTIP_OFFSET := Vector2(24, -70) # from the hovered thing's center, in screen space
const FLOAT_OFFSET := Vector2(0, -16) # numbers pop from just above a key

# Replay speed. Every hit is a little quicker than the last, so long words speed up instead of dragging.
const FIRST_HIT := 0.13
const FASTEST_HIT := 0.035
const HIT_SPEEDUP := 0.9
const MULT_HOLD := 0.24
const PITCH_STEP := 0.05
const MAX_PITCH := 2.2

@export var keyboard: Keyboard
@export var shelf: TrinketShelf

var _typed: Array[KeyData] = []
var _scoring := false # a word is being scored and its bar is filling: no submitting, but typing is fine
var _day_over := false # no more typing today
var _shown_score := 0.0 # what the score label says while it counts up

@onready var boss_note: TextureRect = %BossNote
@onready var boss_rule: Label = %BossRule
@onready var boss_label: Label = %BossLabel
@onready var money_label: Label = %MoneyLabel
@onready var word_cards: WordCards = %WordCards
@onready var word_display: WordDisplay = %WordDisplay
@onready var length_guide: PatternIcon = %LengthGuide
@onready var total_label: Label = %Total
@onready var projected_label: Label = %Projected
@onready var key_help: Label = %KeyHelp
@onready var hint_label: Label = %Hint
@onready var score_label: RichTextLabel = %Score
@onready var required_score_label: RichTextLabel = %RequiredScore
@onready var ghost_bar: ProgressBar = %GhostBar
@onready var bar: ProgressBar = %Bar
@onready var key_tooltip: KeyTooltip = %KeyTooltip
@onready var slam_sfx: AudioStreamPlayer = %SlamSFX


func _ready() -> void:
	Music.play(MUSIC)
	_build()
	keyboard.letter_typed.connect(_on_letter_typed)
	keyboard.backspace_pressed.connect(_on_backspace)
	keyboard.submit_pressed.connect(_submit)
	keyboard.shuffle_pressed.connect(_shuffle)
	keyboard.keycap_hovered.connect(_show_key_tooltip)
	keyboard.keycap_unhovered.connect(key_tooltip.hide_tooltip)
	shelf.trinket_hovered.connect(_show_trinket_tooltip)
	shelf.trinket_unhovered.connect(key_tooltip.hide_tooltip)
	if GameState.today_boss():
		_announce_boss()


# --- [ HUD ] ---
func _build() -> void:
	var run := GameState.run
	money_label.text = "$%d" % run.money
	required_score_label.text = "Need: " + TextHelper.format_score(run.required_score)
	score_label.text = "Score: 0"
	for progress: ProgressBar in [bar, ghost_bar]:
		progress.max_value = run.required_score
		progress.value = 0
	word_cards.setup(run.words_remaining, run.words_used_today)
	total_label.text = ""
	var boss := GameState.today_boss()
	boss_note.visible = boss != null
	if boss:
		boss_label.text = boss.info("NAME")
		boss_rule.text = boss.info("RULE")
	_refresh_board()
	_show_typed()

## What changes before every word: the lights, the jams, and who sits where.
func _refresh_board() -> void:
	keyboard.show_run(GameState.run)
	var shuffles := GameState.run.shuffles
	keyboard.show_tab(shuffles > 0)
	key_help.text = "Tab moves the lights (%d left)" % shuffles if shuffles > 0 else ""
	shelf.show_run(GameState.run)

## The boss's name and rule slide in, wait, and leave. The name stays in the corner.
func _announce_boss() -> void:
	var boss := GameState.today_boss()
	hint_label.text = ""
	total_label.modulate = Palette.BOSS
	total_label.text = boss.info("NAME").to_upper()
	total_label.pivot_offset = total_label.size / 2
	var t := create_tween()
	t.tween_property(total_label, "scale", Vector2.ONE, 0.35).from(Vector2.ONE * 3.0) \
		.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	t.tween_callback(slam_sfx.play)
	t.tween_property(hint_label, "text", boss.info("RULE"), 0.0)
	t.tween_interval(1.8)
	t.tween_property(total_label, "modulate:a", 0.0, 0.3)

func _show_key_tooltip(keycap: Keycap) -> void:
	if not keycap.data.is_letter():
		return
	key_tooltip.show_key(keycap.data, _on_screen(keycap) + TOOLTIP_OFFSET)

func _show_trinket_tooltip(view: TrinketView) -> void:
	key_tooltip.show_trinket(view.trinket, _on_screen(view) + TOOLTIP_OFFSET)

func _on_screen(node: Node2D) -> Vector2:
	return node.get_global_transform_with_canvas().origin

## The first week teaches one thing at a time, in a few words, only while nothing is typed.
func _hint() -> String:
	var run := GameState.run
	if GameState.today_boss():
		return GameState.today_boss().info("RULE")
	if run.week > 1 or not run.words_used_today.is_empty():
		return ""
	match run.day:
		RunState.Day.MONDAY: return "type a word, then press Enter"
		RunState.Day.TUESDAY: return "glowing keys score twice"
	return ""


# --- [ TYPING ] ---
func _on_letter_typed(key: KeyData) -> void:
	if _day_over or _typed.size() >= GameState.max_length():
		return
	_typed.append(key)
	_show_typed()

func _on_backspace() -> void:
	if _day_over or _typed.is_empty():
		return
	_typed.pop_back()
	_show_typed()

func _shuffle() -> void:
	if _day_over or _scoring or not GameState.shuffle_lights():
		return
	_refresh_board()
	_show_typed()

## The typed word, with everything it would do: marks on the letters and a ghost on the bar.
func _show_typed() -> void:
	var check := GameState.check_word(KeyData.spell(_typed))
	word_display.show_word(_typed, check)
	keyboard.show_can_submit(check == GameState.WordCheck.VALID and not _scoring)
	hint_label.text = _hint() if _typed.is_empty() and not _scoring else ""
	_show_length_guide()

	var points := 0.0
	if check == GameState.WordCheck.VALID and not _scoring: # while scoring, the lights on screen aren't this word's yet
		var ctx := GameState.project(_typed)
		points = ctx.points
		word_display.show_marks(ctx)
	projected_label.text = "scores " + TextHelper.format_score(points) if points > 0 else _why_not(check)
	ghost_bar.value = minf(_shown_score + points, ghost_bar.max_value)
	var wins := points > 0 and _shown_score + points >= GameState.run.required_score
	required_score_label.modulate = Palette.SCORE_REACHED if wins else Color.WHITE

## What's stopping the typed word. An unfinished word is only wrong once Enter is pressed.
func _why_not(check: GameState.WordCheck, submitted := false) -> String:
	if check == GameState.WordCheck.USED:
		return "already used this week"
	if not submitted:
		return ""
	if _typed.size() < GameState.min_length():
		return "needs %d letters" % GameState.min_length()
	return "not in the word list"

## Bosses that limit the length show the slots to fill.
func _show_length_guide() -> void:
	var slots := 0
	if GameState.min_length() > GameState.MIN_WORD_LENGTH: slots = GameState.min_length()
	if GameState.max_length() < GameState.MAX_WORD_LENGTH: slots = GameState.max_length()
	length_guide.pattern = "X".repeat(mini(_typed.size(), slots)) + "-".repeat(maxi(slots - _typed.size(), 0))
	length_guide.color = Palette.WORD_VALID if _typed.size() >= GameState.min_length() else Palette.BOSS


# --- [ TURN ] ---
func _submit() -> void:
	var word := KeyData.spell(_typed)
	if _day_over or _scoring or word == "":
		return
	if GameState.check_word(word) != GameState.WordCheck.VALID:
		projected_label.text = _why_not(GameState.check_word(word), true)
		return
	_scoring = true

	var scored := GameState.play_word(_typed.duplicate())
	var letters := word_display.take_letters()
	_typed.clear()
	_show_typed()
	await _replay(scored, letters)
	word_cards.write(word, floorf(scored.points))
	money_label.text = "$%d" % GameState.run.money
	await _fill_bar(scored.points)
	for letter in letters:
		letter.queue_free()

	match GameState.day_result():
		GameState.DayResult.PASSED: _end_day("PASSED!", Palette.DAY_PASSED)
		GameState.DayResult.FAILED: _end_day("FAILED", Palette.DAY_FAILED)
		_:
			_scoring = false
			_refresh_board()
			_show_typed()

## Play the word's events back one by one: each key goes down again and throws off its points.
func _replay(ctx: RunContext, letters: Array[LetterDisplay]) -> void:
	var wait := FIRST_HIT
	var pitch := 0.9
	total_label.modulate = Color.WHITE
	total_label.scale = Vector2.ONE
	for event in ctx.events:
		match event.type:
			ScoreEvent.Type.KEY_JAMMED:
				_pop_from_key(event.key, "0", Palette.JAMMED.lightened(0.4), 16)
				wait = maxf(wait * HIT_SPEEDUP, FASTEST_HIT)
			ScoreEvent.Type.KEY_SCORED:
				var lit := ctx.keys[event.index].get_key() != event.key or _is_repeat(ctx, event)
				keyboard.get_keycap(event.key).fire(pitch, Palette.LIT if lit else Color.WHITE)
				_pop_from_key(event.key, "+%d" % event.amount, Palette.LIT if lit else Palette.POINTS, 18)
				letters[event.index].jump(0.4)
				wait = maxf(wait * HIT_SPEEDUP, FASTEST_HIT)
			ScoreEvent.Type.UPGRADE_FIRED:
				var color := ctx.keys[event.index].upgrade.color
				keyboard.get_keycap(event.key).fire(pitch, color, 1.4)
				_pop_from_key(event.key, "x" + TextHelper.format_number(event.amount), color, 30)
				letters[event.index].jump(1.2)
				wait = MULT_HOLD
			ScoreEvent.Type.TRINKET_FIRED:
				shelf.fire(event.key, pitch)
				FloatText.pop(self, "x" + TextHelper.format_number(event.amount),
					_on_screen(shelf.get_view(event.key)) + FLOAT_OFFSET, Palette.MONEY, 30)
				wait = MULT_HOLD
		_show_total(event.total, wait == MULT_HOLD)
		pitch = minf(pitch + PITCH_STEP, MAX_PITCH)
		await get_tree().create_timer(wait, false).timeout

## True for every time after the first that the same letter of the word scores.
func _is_repeat(ctx: RunContext, event: ScoreEvent) -> bool:
	for other in ctx.events:
		if other.index == event.index:
			return other != event
	return false

func _pop_from_key(letter: String, text: String, color: Color, size: int) -> void:
	FloatText.pop(self, text, _on_screen(keyboard.get_keycap(letter)) + FLOAT_OFFSET, color, size)

func _show_total(points: float, big: bool) -> void:
	total_label.text = TextHelper.format_score(points)
	total_label.pivot_offset = total_label.size / 2
	create_tween().tween_property(total_label, "scale", Vector2.ONE, 0.15).from(Vector2.ONE * (1.6 if big else 1.15))

## The total slams into the bar and the score counts up.
func _fill_bar(points: float) -> void:
	slam_sfx.play()
	var t := create_tween().set_parallel(true)
	t.tween_property(bar, "value", minf(GameState.run.score, bar.max_value), 0.4) \
		.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	t.tween_method(_count_score, _shown_score, _shown_score + floorf(points), 0.4)
	t.tween_property(total_label, "scale", Vector2.ZERO, 0.2).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
	await t.finished
	total_label.text = ""
	total_label.scale = Vector2.ONE

func _count_score(value: float) -> void:
	_shown_score = value
	score_label.text = "Score: " + TextHelper.format_score(value)
	if value >= GameState.run.required_score:
		score_label.modulate = Palette.SCORE_REACHED


# --- [ END OF DAY ] ---
## Show the result, then go to that day's screen. _day_over stays true: no more typing today.
func _end_day(text: String, color: Color) -> void:
	_day_over = true
	keyboard.process_mode = Node.PROCESS_MODE_DISABLED # no key flashes or clicks during the fade
	key_tooltip.hide()
	total_label.text = text
	total_label.modulate = color
	Transition.change_scene(GameState.next_screen(Scenes.GAME))
