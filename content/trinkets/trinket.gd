class_name Trinket extends RefCounted
## Base for every desk trinket. A trinket is one script in content/trinkets/ that extends this,
## sets the constants below and overrides only the hooks it needs. Defs finds it by itself.
## This is only the rule: TrinketView draws it, so bots and tests can use trinkets without a scene.
##
## Two kinds of hook, so a projected score can never change the run:
## - extra_fires and on_score run inside Scoring, for real words and for projections while typing.
##   They may change ctx, never ctx.run.
## - Every other hook runs once, when its moment really happens, and may change the run (money, trinket_state...).

# Each trinket script sets these constants (not declared here: a subclass can't redeclare a parent's constant).
#   const ID := "mug"
#   const NAME := "Coffee Mug"
#   const AMOUNT := "x2"              # what it does, as big as it gets
#   const CAPTION := "for your first word of the day"  # finishes the sentence AMOUNT starts
#   const ICON := preload("res://content/trinkets/icons/mug.png")
#   const RARITY := Upgrade.Rarity.COMMON

const PRICES: Dictionary[Upgrade.Rarity, int] = {
	Upgrade.Rarity.COMMON: 8, Upgrade.Rarity.UNCOMMON: 11, Upgrade.Rarity.RARE: 15, Upgrade.Rarity.LEGENDARY: 18 }


# --- [ HOOKS ] ---
## Extra times `key` scores its value each time it's typed.
func extra_fires(_key: KeyData, _ctx: RunContext) -> int:
	return 0

## While a word is scored, after the keys and their upgrades. Change ctx.points.
func on_score(_ctx: RunContext) -> void:
	pass

## A word was submitted and scored. The place for money, counters and anything else that changes the run.
func on_word_played(_ctx: RunContext) -> void:
	pass

## A new word is about to be typed.
func before_word(_run: RunState) -> void:
	pass

## The day was passed. Returns extra pay in dollars.
func on_payday(_run: RunState) -> int:
	return 0

## More keys that light up for every word.
func extra_lights() -> int:
	return 0

## The letter it sits on right now, or "" to stay in its spot on the desk.
func seat(_run: RunState) -> String:
	return ""

## What it gives, the start of its sentence. Override if it changes during a run.
func get_amount(_run: RunState) -> String:
	return info("AMOUNT")


## The whole effect in one short sentence, for its card and tooltip.
func get_description(run: RunState) -> String:
	return "[color=#%s][b]%s[/b][/color] %s" % [Palette.MULT.to_html(false), get_amount(run), info("CAPTION")]


# --- [ STATE ] ---
## This trinket's own saved data (a counter, today's letter...). Lives in the run so it survives saves and scene changes.
func my_state(run: RunState) -> Dictionary:
	if not run.trinket_state.has(get_id()):
		run.trinket_state[get_id()] = {}
	return run.trinket_state[get_id()]


# --- [ INFO ] ---
## A constant of the trinket's own script.
func info(constant: String) -> Variant:
	return (get_script() as Script).get_script_constant_map().get(constant, "")

func get_id() -> String:
	return info("ID")

func get_price() -> int:
	return PRICES[info("RARITY") as Upgrade.Rarity]

func get_weight() -> float:
	return Upgrade.RARITY_WEIGHTS[info("RARITY") as Upgrade.Rarity]
