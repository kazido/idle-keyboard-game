extends Boss
## The last boss: more keys are soaked before every word.

const ID := "flood"
const NAME := "The Flood"
const RULE := "it keeps spreading"
const FIRST_WEEK := 1
const FINAL := true


const START := 3
const SPREAD := 3


func before_word(run: RunState) -> void:
	var dry: Array[String] = []
	for row in KeyData.LETTER_ROWS:
		for letter in row:
			if letter not in run.jammed:
				dry.append(letter)
	dry.shuffle()
	for letter in dry.slice(0, START if run.jammed.is_empty() else SPREAD):
		run.jammed.append(letter)
