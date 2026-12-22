extends Boss
## Words can't be shorter than 6 letters.

const ID := "long"
const NAME := "Long Meeting"
const RULE := "6 letters or more"
const FIRST_WEEK := 1
const FINAL := false


func min_length() -> int:
	return 6
