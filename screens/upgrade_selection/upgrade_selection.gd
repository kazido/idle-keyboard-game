class_name UpgradeSelectionScreen extends CanvasLayer
## Offers 3 random upgrades, each on a random key. Picking one starts the next day.
## Screen shape (same in every screen): _ready() = music, _build(), await _intro(), focus.

const CARD_SCENE := preload("res://screens/upgrade_selection/upgrade_selection_card.tscn")
const MUSIC := preload("res://assets/sounds/music/upgrade_selection_music.wav")

var cards: Array[UpgradeSelectionCard] = [] # screen order (left to right), used by 1/2/3
var _done := false # a card that finishes rolling re-enables itself, so disabling isn't enough

@onready var upgrades_row: HBoxContainer = %Upgrades


func _ready() -> void:
	Music.play(MUSIC)
	_build()
	if cards.is_empty(): # nothing to offer: don't soft-lock
		_start_next_day()
		return
	await _intro()
	cards[0].grab_focus() # arrows move between cards, Enter picks

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		var i: int = event.keycode - KEY_1 # 1/2/3 pick directly
		if i >= 0 and i < cards.size() and not cards[i].disabled:
			cards[i].pressed.emit()


# --- [ SETUP ] ---
## Roll 3 upgrades and put each on a different random key that can take it.
func _build() -> void:
	var keys := KeyboardModel.letter_keys()
	keys.shuffle()
	for upgrade: Upgrade in Defs.roll(Defs.upgrades, 3):
		for key in keys:
			if upgrade.can_apply(key):
				_add_card(upgrade, key)
				keys.erase(key) # no two cards on the same key
				break

func _add_card(upgrade: Upgrade, key: KeyData) -> void:
	var card: UpgradeSelectionCard = CARD_SCENE.instantiate()
	var holder := Control.new() # the HBox resets scale on its direct children; the holder takes that so the card can animate
	holder.add_child(card)
	upgrades_row.add_child(holder)
	holder.custom_minimum_size = card.size
	card.setup(upgrade, key)
	card.picked.connect(_on_card_picked)
	cards.append(card)


# --- [ PICKING ] ---
func _on_card_picked(upgrade: Upgrade, key: KeyData) -> void:
	if _done: return
	_done = true
	upgrade.apply(key)
	await _outro()
	_start_next_day()

func _start_next_day() -> void:
	GameState.start_next_day()
	Transition.change_scene(GameState.next_screen(Scenes.UPGRADE_SELECTION))


# --- [ ANIMATION ] ---
## Reveal in rarity order, rarest last.
func _intro() -> void:
	var roll_order := cards.duplicate()
	roll_order.sort_custom(func(a, b): return a.upgrade.rarity < b.upgrade.rarity)
	for card in roll_order:
		await card.reveal()

func _outro() -> void:
	var t := create_tween().set_parallel(true)
	for card in cards:
		t.tween_property(card, "scale", Vector2.ZERO, 0.2).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
	await t.finished
