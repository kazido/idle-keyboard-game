extends Node
## Every piece of content the game defines (upgrades, keycap materials...), loaded once at startup.
## A new kind of content is one folder and one line in _ready(); adding to a kind is dropping a file in its folder.

const UPGRADES_DIR := "res://keyboard/keycaps/upgrades/defs/"
const MATERIALS_DIR := "res://keyboard/keycaps/materials/defs/"

var upgrades: Array[Upgrade] = []
var materials: Array[KeycapMaterial] = []


func _ready() -> void:
	upgrades.assign(_load_dir(UPGRADES_DIR, Upgrade))
	materials.assign(_load_dir(MATERIALS_DIR, KeycapMaterial))
	assert(not upgrades.is_empty(), "No upgrades found in " + UPGRADES_DIR)


# --- [ ROLLING ] ---
## Draw up to `count` distinct items from `pool`, weighted by each item's get_weight() (1.0 if it has none).
## Untyped so every kind can share it: `for upgrade in Defs.roll(Defs.upgrades, 3)`.
func roll(pool: Array, count: int) -> Array:
	var left: Array = pool.duplicate()
	var result: Array = []
	while result.size() < count and not left.is_empty():
		var total := 0.0
		for item: Variant in left:
			total += _weight_of(item)
		var r := randf() * total
		for item: Variant in left:
			r -= _weight_of(item)
			if r <= 0.0:
				result.append(item)
				left.erase(item)
				break
	assert(result.size() == mini(count, pool.size()))
	return result

func _weight_of(item: Variant) -> float:
	if item is Object and (item as Object).has_method("get_weight"):
		return item.get_weight()
	return 1.0


# --- [ LOADING ] ---
## Every resource in `dir` that is a `type`. Others are skipped with a warning, so a stray file can't crash the game.
func _load_dir(dir: String, type: Script) -> Array:
	var result: Array = []
	# list_directory (not DirAccess) also works in exported builds, where files are remapped
	for file in ResourceLoader.list_directory(dir):
		var res := load(dir + file)
		if is_instance_of(res, type):
			result.append(res)
		else:
			push_warning("Not a %s, skipped: %s" % [type.get_global_name(), dir + file])
	return result
