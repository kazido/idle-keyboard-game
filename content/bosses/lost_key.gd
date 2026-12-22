extends Boss
## A common letter can't be typed.

const ID := "lost"
const NAME := "Lost Key"
const RULE := "one key fell off"
const FIRST_WEEK := 1
const FINAL := false


func on_day_start(run: RunState) -> void:
	run.missing = "EAIOSTRN"[randi() % 8]
