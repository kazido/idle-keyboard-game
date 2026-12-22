extends Boss
## The letters of the previous word score nothing.

const ID := "sticky"
const NAME := "Sticky Keys"
const RULE := "used keys get stuck"
const FIRST_WEEK := 2
const FINAL := false


func before_word(run: RunState) -> void:
	run.jammed.clear()
	for letter in run.last_word:
		if letter not in run.jammed:
			run.jammed.append(letter)
