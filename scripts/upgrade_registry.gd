extends Node

const ALL: Array[Upgrade] = [
	preload("res://keyboard/keycaps/upgrades/defs/times_two.tres"),
	preload("res://keyboard/keycaps/upgrades/defs/three_count.tres"),
	preload("res://keyboard/keycaps/upgrades/defs/bookends.tres"),
	preload("res://keyboard/keycaps/upgrades/defs/begins_in_letter.tres"),
	preload("res://keyboard/keycaps/upgrades/defs/ends_in_letter.tres"),
	preload("res://keyboard/keycaps/upgrades/defs/solo_star.tres"),
	preload("res://keyboard/keycaps/upgrades/defs/double_down.tres"),
	preload("res://keyboard/keycaps/upgrades/defs/final_stand.tres"),
	preload("res://keyboard/keycaps/upgrades/defs/long_haul.tres"),
	preload("res://keyboard/keycaps/upgrades/defs/short_stack.tres"),
	preload("res://keyboard/keycaps/upgrades/defs/double_tap.tres"),
	preload("res://keyboard/keycaps/upgrades/defs/opener.tres"),
	preload("res://keyboard/keycaps/upgrades/defs/mirror.tres"),
	preload("res://keyboard/keycaps/upgrades/defs/center_stage.tres"),
	preload("res://keyboard/keycaps/upgrades/defs/polish.tres"),
	preload("res://keyboard/keycaps/upgrades/defs/buff.tres"),
	preload("res://keyboard/keycaps/upgrades/defs/shine.tres"),
]


## Draw `count` distinct upgrades, weighted by rarity.
func roll(count: int) -> Array[Upgrade]:
	var pool: Array[Upgrade] = ALL.duplicate()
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
	assert(result.size() == mini(count, ALL.size()))
	return result
