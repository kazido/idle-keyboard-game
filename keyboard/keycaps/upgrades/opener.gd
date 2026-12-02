extends Upgrade
class_name Opener


func on_played(_key: KeyData, state: Dictionary):
	if state["words_used_today"].is_empty():
		state["points"] *= multiplier
