extends Upgrade
class_name DoubleTap


func on_played(key: KeyData, state: Dictionary):
	if state["word"].contains(key.get_key() + key.get_key()):
		state["points"] *= multiplier
