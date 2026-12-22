class_name ShopScreen extends OfferScreen
## The shop after each boss: trinkets for the desk and keycaps for the board. Buy as much as you can pay for.

const MUSIC := preload("res://assets/sounds/music/upgrade_selection_music.wav")
const FIRST_REROLL := 2

var _reroll_price := FIRST_REROLL

@onready var reroll_button: Button = %Reroll


func _ready() -> void:
	super()
	Music.play(MUSIC)
	leave_button.text = "next day"
	reroll_button.pressed.connect(_reroll)
	keyboard.shuffle_pressed.connect(_reroll) # Tab means "new ones" here too
	_stock()


func screen_path() -> String:
	return Scenes.SHOP

func _on_taken(_card: OfferCard) -> void:
	pass # the shop stays open


# --- [ STOCK ] ---
func _stock() -> void:
	reroll_button.text = "new stock\n$%d" % _reroll_price
	for trinket in GameState.roll_trinkets(GameState.SHOP_TRINKETS):
		add_card().setup_trinket(trinket, trinket.get_price())
	for upgrade in GameState.roll_upgrades(GameState.SHOP_KEYCAPS):
		add_card().setup_upgrade(upgrade, upgrade.get_price())
	await reveal_cards()
	focus_first()

func _reroll() -> void:
	if _done:
		return
	if not GameState.spend(_reroll_price):
		_shake(money_label)
		return
	_reroll_price += 1
	clear_cards()
	_refresh_money()
	_stock()
