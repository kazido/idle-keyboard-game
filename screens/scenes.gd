class_name Scenes
## Every full-screen scene, for Transition.change_scene(). Paths, not preloads: these scenes
## reference each other, so preloading would be cyclic.

const GAME := "res://main.tscn"
const DAY_COMPLETED := "res://screens/day_completed/day_completed.tscn"
const DAY_FAILED := "res://screens/day_completed/day_failed.tscn"
const UPGRADE_SELECTION := "res://screens/upgrade_selection/upgrade_selection.tscn"
