extends Boss
## No key lights up, except Lanterns.

const ID := "power"
const NAME := "Power Cut"
const RULE := "no lights"
const FIRST_WEEK := 2
const FINAL := false


func has_lights() -> bool:
	return false
