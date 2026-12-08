class_name Trinket extends Node2D
## Base for every desk trinket. A trinket is one script in content/trinkets/ that extends this,
## sets the constants below and overrides only the hooks it needs.
##
## Two kinds of hook, so a projected score can never change the run:
## - on_score runs inside Scoring, for real words and for projections while typing. It may change ctx, never ctx.run.
## - Every other hook runs once, when its moment really happens, and may change the run (money, trinket_state...).

# Each trinket script sets these constants (not declared here: a subclass can't redeclare a parent's constant).
# The loader and the shop read them off the script without making an instance.
#   const ID := "bobblehead"
#   const NAME := "Bobblehead"
#   const DESC := "Bobbles harder the closer a word gets to quota."
#   const ICON := preload("res://content/trinkets/bobblehead.png")
#   const PRICE := 4
#   const RARITY := Upgrade.Rarity.COMMON
#   const SCENE = null # or preload a custom .tscn


# --- [ HOOKS ] ---
## While a word is scored, after the keys and their upgrades. Change ctx.points; add events if others may care.
func on_score(_ctx: RunContext) -> void:
	pass

## A valid word is typed but not submitted. `points` is what it would score.
func on_preview(_points: float, _ctx: RunContext) -> void:
	pass

## A word was submitted and scored. The place for money, counters and anything else that changes the run.
func on_word_played(_ctx: RunContext) -> void:
	pass

func on_day_start(_run: RunState) -> void:
	pass

func on_day_end(_run: RunState) -> void:
	pass


# --- [ STATE ] ---
## This trinket's own saved data (a counter, today's letter...). Lives in the run so it survives saves and scene changes.
func my_state(run: RunState) -> Dictionary:
	if not run.trinket_state.has(get_id()):
		run.trinket_state[get_id()] = {}
	return run.trinket_state[get_id()]

## The ID constant of the trinket's own script.
func get_id() -> String:
	return get_script().get_script_constant_map().get("ID", "")
