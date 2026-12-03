class_name Upgrade extends Resource
## Base for every key upgrade. Subclasses override on_played(); stats live in the .tres files in defs/.

enum Rarity { COMMON, UNCOMMON, RARE, LEGENDARY }
const RARITY_WEIGHTS := { Rarity.COMMON: 10.0, Rarity.UNCOMMON: 5.0, Rarity.RARE: 2.0, Rarity.LEGENDARY: 1.0 }

@export var display_name: String
@export_multiline var description: String		# use %s where the multiplier goes
@export var color: Color = Color.WHITE
@export var multiplier: float = 1.0
@export var rarity: Rarity = Rarity.COMMON		# drives offer odds via RARITY_WEIGHTS

## The .tres a key's copy came from, so a saved run can rebuild it
var def_path: String

func get_weight() -> float:
	return RARITY_WEIGHTS[rarity]

func get_rarity_text() -> String:
	return "[color=%s]%s" % [Palette.RARITY[rarity].to_html(), Rarity.keys()[rarity]]

func get_description() -> String:
	return description % TextHelper.mult_string(multiplier)
	
func on_played(_key: KeyData, _ctx: ScoreContext) -> void:
	pass # Overridden

func can_apply(key: KeyData) -> bool: # multipliers need the key's empty slot
	return key.upgrade == null

func apply(key: KeyData) -> void:
	var copy: Upgrade = duplicate() # own copy: the .tres is shared, and an upgrade may keep per-key state later
	copy.def_path = resource_path
	key.upgrade = copy
