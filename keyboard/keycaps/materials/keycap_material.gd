class_name KeycapMaterial extends Resource
## A keycap finish (shiny, chromatic, gold...). Each one is a .tres in DEFS_DIR holding its shader preset.

const DEFS_DIR := "res://keyboard/keycaps/materials/defs/"

@export var display_name: String
@export var shader_material: ShaderMaterial


## Every finish in DEFS_DIR, for the shop and dev tools.
static func load_all() -> Array[KeycapMaterial]:
	var result: Array[KeycapMaterial] = []
	# list_directory (not DirAccess) also works in exported builds, where files are remapped
	for file in ResourceLoader.list_directory(DEFS_DIR):
		var finish := load(DEFS_DIR + file) as KeycapMaterial
		if finish:
			result.append(finish)
	return result
