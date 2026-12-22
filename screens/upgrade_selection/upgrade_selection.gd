class_name UpgradeSelectionScreen extends OfferScreen
## After a normal day: keep one of 3 random keycaps and put it on any letter, or leave them all for a little money.

const MUSIC := preload("res://assets/sounds/music/upgrade_selection_music.wav")


func _ready() -> void:
	super()
	Music.play(MUSIC)
	leave_button.text = "skip for $%d" % GameState.SKIP_PAY
	for upgrade in GameState.roll_upgrades(GameState.DAILY_KEYCAPS):
		add_card().setup_upgrade(upgrade)
	await reveal_cards()
	focus_first()


func screen_path() -> String:
	return Scenes.UPGRADE_SELECTION

func leave() -> void:
	if not _done:
		GameState.run.money += GameState.SKIP_PAY
	super()

## One keycap is all you get: show it on the board for a moment, then move on.
func _on_taken(_card: OfferCard) -> void:
	_done = true
	leave_button.disabled = true
	await get_tree().create_timer(0.7, false).timeout
	GameState.start_next_day()
	Transition.change_scene(GameState.next_screen(screen_path()))
