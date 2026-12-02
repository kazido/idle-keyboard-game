extends CanvasLayer
class_name UpgradeSelectionScreen

signal upgrade_selected # Emitted when an upgrade has been chosen from this screen

const CARD_SCENE := preload("res://scenes/screens/upgrade_selection/upgrade_selection_card.tscn")

var cards: Array[UpgradeSelectionCard] = [] # screen order (left to right), used by 1/2/3
var _done := false

func _ready() -> void:
	# Get music going
	Music.play(preload("res://sounds/upgrade_selection_music.wav"))
	
	process_mode = Node.PROCESS_MODE_ALWAYS # tree is paused while this shows
	var upgrades := UpgradeRegistry.roll(3)
	var keys := KeyboardModel.letter_keys()
	keys.shuffle()
	for upgrade in upgrades:
		for key in keys:
			if upgrade.can_apply(key):
				_add_card(upgrade, key)
				keys.erase(key) # no two cards on the same key
				break
	if cards.is_empty(): # nothing to offer: don't soft-lock
		_finish.call_deferred()
		return

	await _reveal_cards()
	cards[0].grab_focus() # arrows move between cards, Enter picks

func _add_card(upgrade: Upgrade, key: KeyData) -> void:
	var card: UpgradeSelectionCard = CARD_SCENE.instantiate()
	var holder := Control.new() # the HBox resets scale on its direct children; the holder takes that so the card can animate
	holder.add_child(card)
	%Upgrades.add_child(holder)
	holder.custom_minimum_size = card.size
	card.setup(upgrade, key)
	card.picked.connect(_on_card_picked)
	cards.append(card)

## Reveal in rarity order, rarest last.
func _reveal_cards() -> void:
	var roll_order := cards.duplicate()
	roll_order.sort_custom(func(a, b): return a.upgrade.rarity < b.upgrade.rarity)
	for card in roll_order:
		await card.reveal()

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		var i: int = event.keycode - KEY_1 # 1/2/3 pick directly
		if i >= 0 and i < cards.size() and not cards[i].disabled:
			cards[i].pressed.emit()

func _on_card_picked(upgrade: Upgrade, key: KeyData) -> void:
	if _done: return
	upgrade.apply(key)
	_finish()

func _finish() -> void:
	_done = true
	upgrade_selected.emit()
