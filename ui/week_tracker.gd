class_name WeekTracker extends Control
## The desk calendar: week, day, and the week's six days with the boss days circled in red pen.

const PAGE := preload("res://assets/sprites/desk/calendar.png")
const PIXEL := 2.0
const DAY_LETTERS := "MTWTFS" # Sunday is the shop, so it isn't listed
const FIRST_X := 11.0
const PITCH := 15.0
const LETTERS_Y := 71.0


func _ready() -> void:
	custom_minimum_size = PAGE.get_size() * PIXEL

func _draw() -> void:
	var run := GameState.run
	var font := get_theme_font("normal_font", "RichTextLabel")
	var bold := get_theme_font("font", "PaperText")
	draw_texture_rect(PAGE, Rect2(Vector2.ZERO, PAGE.get_size() * PIXEL), false)
	draw_string(bold, Vector2(0, 17), "Week %d" % run.week, HORIZONTAL_ALIGNMENT_CENTER, 100, 13, Palette.PAPER)
	draw_string(bold, Vector2(0, 48), GameState.day_to_string(run.day), HORIZONTAL_ALIGNMENT_CENTER, 100, 20, Palette.INK)
	for day in DAY_LETTERS.length():
		var center := Vector2(FIRST_X + day * PITCH, LETTERS_Y - 4.0)
		var is_boss := day == RunState.Day.WEDNESDAY or day == RunState.Day.SATURDAY
		var color := Palette.INK if day == run.day else Palette.FADED_INK
		draw_string(bold if day == run.day else font, center + Vector2(-8, 4), DAY_LETTERS[day], HORIZONTAL_ALIGNMENT_CENTER, 16, 13, color)
		if is_boss:
			draw_arc(center, 7.0, 0.3, TAU + 0.1, 20, Palette.PEN, 1.5, true)
		if day < run.day:
			draw_line(center + Vector2(-5, 4), center + Vector2(5, -4), Palette.INK, 1.0, true)
