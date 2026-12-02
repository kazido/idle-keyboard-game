extends Upgrade
class_name ShortStack


func on_played(_key: KeyData, state: Dictionary):
	if state["word"].length() == 3:
		state["points"] *= multiplier
