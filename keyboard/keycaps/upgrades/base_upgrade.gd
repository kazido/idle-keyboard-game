class_name Upgrade extends Resource
## Base for every key upgrade. Subclasses override the hooks they need; stats live in the .tres files in defs/.

enum Rarity { COMMON, UNCOMMON, RARE, LEGENDARY }
const RARITY_WEIGHTS: Dictionary[Rarity, float] = {
	Rarity.COMMON: 10.0, Rarity.UNCOMMON: 6.0, Rarity.RARE: 4.0, Rarity.LEGENDARY: 2.0 }
const RARITY_PRICES: Dictionary[Rarity, int] = {
	Rarity.COMMON: 3, Rarity.UNCOMMON: 4, Rarity.RARE: 6, Rarity.LEGENDARY: 8 }

@export var display_name: String
@export var pattern: String ## the picture of when it works, drawn on the keycap (see PatternIcon)
@export_multiline var description: String ## one short sentence for cards and tooltips. %s = the multiplier
@export var color: Color = Color.WHITE
@export var multiplier: float = 1.0
@export var rarity: Rarity = Rarity.COMMON ## drives offer odds and the week it first shows up

## The .tres a key's copy came from, so a saved run can rebuild it
var def_path: String


# --- [ TEXT ] ---
func get_weight() -> float:
	return RARITY_WEIGHTS[rarity]

func get_price() -> int:
	return RARITY_PRICES[rarity]

func get_description() -> String:
	return description % TextHelper.mult_string(multiplier) if description.contains("%s") else description

## The big number on a card ("x3"). Empty for upgrades whose picture says it all.
func get_amount() -> String:
	return "x" + TextHelper.format_number(multiplier) if multiplier != 1.0 else ""


# --- [ HOOKS ] ---
## Extra times this key scores its value each time it's typed.
func extra_fires(_key: KeyData, _ctx: RunContext) -> int:
	return 0

## Other letters that score along with this key.
func also_fires(_key: KeyData) -> Array[String]:
	return []

## Runs once per word that uses the key, after every value is added. Change ctx.points here.
func on_played(_key: KeyData, _ctx: RunContext) -> void:
	pass

## Runs once per word that uses the key, only when it's really submitted. The place for money and growth.
func on_word_played(_key: KeyData, _ctx: RunContext) -> void:
	pass

## True if the key is lit for every word.
func always_lit() -> bool:
	return false

## False if `key` already carries this same upgrade: putting it on again would waste it.
func can_apply(key: KeyData) -> bool:
	return key.upgrade == null or key.upgrade.def_path != resource_path

## True if putting this on `key` throws away the upgrade that's there.
func replaces(key: KeyData) -> bool:
	return key.upgrade != null

## Put this on `key`, replacing whatever upgrade it carried.
func apply(key: KeyData) -> void:
	var copy: Upgrade = duplicate() # own copy: the .tres is shared, and an upgrade may keep per-key state later
	copy.def_path = resource_path
	key.upgrade = copy
