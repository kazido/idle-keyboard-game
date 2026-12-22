class_name WeekTracker extends Control
## The whole run on a wall calendar: a row per week, a square per day, boss days in red, today marked.

const SQUARE := 9.0
const PITCH := 12.0
const DAYS := 6 # Sunday is the shop, so it has no square


func _ready() -> void:
	custom_minimum_size = Vector2(DAYS, GameState.WEEKS_TO_WIN) * PITCH

func _draw() -> void:
	var run := GameState.run
	var first_week := maxi(run.week - GameState.WEEKS_TO_WIN, 0) # endless mode shows the latest weeks
	var today := (run.week - 1 - first_week) * DAYS + run.day
	for i in GameState.WEEKS_TO_WIN * DAYS:
		var day := i % DAYS
		var square := Rect2(Vector2(day, floorf(i / float(DAYS))) * PITCH, Vector2.ONE * SQUARE)
		var is_boss := day == RunState.Day.WEDNESDAY or day == RunState.Day.SATURDAY
		var color := Palette.BOSS if is_boss else Palette.PAPER
		if i < today:
			draw_rect(square, color.darkened(0.65))
			draw_line(square.position + Vector2(2, 2), square.end - Vector2(2, 2), color, 1.0)
		elif i == today:
			draw_rect(square.grow(2), Color.WHITE)
			draw_rect(square, color)
		else:
			draw_rect(square, color.darkened(0.25))
