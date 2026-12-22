class_name Boss extends RefCounted
## Base for every boss day. A boss is one script in content/bosses/ that extends this, sets the constants
## below and overrides only what it changes. Its rule should be something you can see on the keyboard.

# Each boss script sets these constants.
#   const ID := "spill"
#   const NAME := "Coffee Spill"
#   const RULE := "wet keys score 0"  # four words or so, shown once as the day starts
#   const FIRST_WEEK := 1
#   const FINAL := false              # true = only the last boss of a run


## The day begins, before the first word is lit.
func on_day_start(_run: RunState) -> void:
	pass

## A new word is about to be typed, before the lights are picked.
func before_word(_run: RunState) -> void:
	pass

func has_lights() -> bool:
	return true

func min_length() -> int:
	return GameState.MIN_WORD_LENGTH

func max_length() -> int:
	return GameState.MAX_WORD_LENGTH


# --- [ INFO ] ---
## A constant of the boss's own script.
func info(constant: String) -> Variant:
	return (get_script() as Script).get_script_constant_map().get(constant, "")

func get_id() -> String:
	return info("ID")
