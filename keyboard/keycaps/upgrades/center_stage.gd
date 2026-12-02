extends Upgrade
class_name CenterStage


func on_played(key: KeyData, state: Dictionary):
	var word: String = state["word"]
	if word.length() % 2 == 1 and word[word.length() / 2] == key.get_key():
		state["points"] *= multiplier
