extends Resource
class_name Upgrade

enum Rarity { COMMON, UNCOMMON, RARE, LEGENDARY }
const RARITY_WEIGHTS := { Rarity.COMMON: 10.0, Rarity.UNCOMMON: 5.0, Rarity.RARE: 2.0, Rarity.LEGENDARY: 1.0 }
const RARITY_COLORS := { Rarity.COMMON: Color("#bbbbbb"), Rarity.UNCOMMON: Color("#4cd964"), Rarity.RARE: Color("#4da3ff"), Rarity.LEGENDARY: Color("#ffb300") }

@export var display_name: String
@export_multiline var description: String		# use %s where the multiplier goes
@export var color: Color = Color.WHITE
@export var multiplier: float = 2.0
@export var rarity: Rarity = Rarity.COMMON		# drives offer odds via RARITY_WEIGHTS

func get_weight() -> float:
	return RARITY_WEIGHTS[rarity]

func get_rarity_text() -> String:
	return "[color=%s]%s" % [RARITY_COLORS[rarity].to_html(), Rarity.keys()[rarity]]

func get_description() -> String:
	return description % TextHelper.mult_string(multiplier)
	
func on_played(_key: KeyData, _state: Dictionary) -> void:
	pass # Overridden

func can_apply(key: KeyData) -> bool: # multipliers need the key's empty slot
	return key.upgrade == null

func apply(key: KeyData) -> void:
	key.upgrade = self
