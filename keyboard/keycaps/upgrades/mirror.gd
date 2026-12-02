extends Upgrade
class_name Mirror


func on_played(_key: KeyData, state: Dictionary):
	if state["word"] == state["word"].reverse():
		state["points"] *= multiplier
