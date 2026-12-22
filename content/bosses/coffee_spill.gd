extends Boss
## One vowel and four consonants are soaked all day.

const ID := "spill"
const NAME := "Coffee Spill"
const RULE := "wet keys score 0"
const FIRST_WEEK := 1
const FINAL := false


func on_day_start(run: RunState) -> void:
	run.jammed.append("EAIO"[randi() % 4])
	while run.jammed.size() < 5:
		var letter: String = "BCDFGHKLMNPRSTVWY"[randi() % 17]
		if letter not in run.jammed:
			run.jammed.append(letter)
