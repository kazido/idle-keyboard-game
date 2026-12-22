extends Boss
## Words can't be longer than 6 letters.

const ID := "short"
const NAME := "Short Cable"
const RULE := "6 letters at most"
const FIRST_WEEK := 1
const FINAL := false


func max_length() -> int:
	return 6
