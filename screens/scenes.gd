class_name Scenes
## Every full-screen scene, for Transition.change_scene(). Paths, not preloads: these scenes
## reference each other, so preloading would be cyclic.

const TITLE := "res://screens/title_screen/title_screen.tscn"
const GAME := "res://main.tscn"
const DAY_COMPLETED := "res://screens/day_completed/day_completed.tscn"
const DAY_FAILED := "res://screens/day_completed/day_failed.tscn"
const UPGRADE_SELECTION := "res://screens/upgrade_selection/upgrade_selection.tscn"
const SHOP := "res://screens/shop/shop.tscn"
const RUN_WON := "res://screens/run_won/run_won.tscn"
