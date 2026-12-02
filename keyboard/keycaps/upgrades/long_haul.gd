extends Upgrade
class_name LongHaul


func on_played(_key: KeyData, state: Dictionary):
	if state["word"].length() >= 7:
		state["points"] *= multiplier
