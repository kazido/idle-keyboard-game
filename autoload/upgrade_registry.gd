extends Node
## Every upgrade in DEFS_DIR. Adding an upgrade = dropping its .tres in that folder.

const DEFS_DIR := "res://keyboard/keycaps/upgrades/defs/"

var all: Array[Upgrade] = []


func _ready() -> void:
	# list_directory (not DirAccess) also works in exported builds, where files are remapped
	for file in ResourceLoader.list_directory(DEFS_DIR):
		var upgrade := load(DEFS_DIR + file) as Upgrade
		if upgrade:
			all.append(upgrade)
		else:
			push_warning("Not an Upgrade, skipped: " + DEFS_DIR + file)
	assert(not all.is_empty(), "No upgrades found in " + DEFS_DIR)


## Draw `count` distinct upgrades, weighted by rarity.
func roll(count: int) -> Array[Upgrade]:
	var pool: Array[Upgrade] = all.duplicate()
	var result: Array[Upgrade] = []
	while result.size() < count and not pool.is_empty():
		var total := 0.0
		for u in pool: total += u.get_weight()
		var r := randf() * total
		for u in pool:
			r -= u.get_weight()
			if r <= 0.0:
				result.append(u)
				pool.erase(u)
				break
	assert(result.size() == mini(count, all.size()))
	return result
