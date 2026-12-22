@abstract class_name OfferScreen extends Node2D
## Base for the screens that offer things at the desk: the keycap pick after a day and the shop.
## Handles the cards, and putting a keycap on by pressing the key it should go on.
## 1-4 pick a card, letters place a keycap, Backspace changes your mind.
## Placing never throws an upgrade away by surprise: swapping one out takes a second press.

const CARD_SCENE := preload("res://screens/offers/offer_card.tscn")
const TOOLTIP_OFFSET := Vector2(24, -70)

var cards: Array[OfferCard] = [] # left to right, used by 1-4
var _placing: OfferCard = null # the keycap waiting for a key
var _swap_key: KeyData = null # pressed once already: its upgrade goes if it's pressed again
var _shaking := false
var _done := false # leaving: no more picking

@onready var keyboard: Keyboard = %Keyboard
@onready var shelf: TrinketShelf = %TrinketShelf
@onready var card_row: HBoxContainer = %Cards
@onready var hint_label: Label = %Hint
@onready var money_label: Label = %Money
@onready var leave_button: Button = %Leave
@onready var key_tooltip: KeyTooltip = %KeyTooltip


func _ready() -> void:
	keyboard.letter_typed.connect(_on_letter_typed)
	keyboard.digit_typed.connect(_on_digit_typed)
	keyboard.backspace_pressed.connect(_stop_placing)
	keyboard.keycap_hovered.connect(func(keycap: Keycap) -> void:
		if keycap.data.is_letter(): key_tooltip.show_key(keycap.data, _on_screen(keycap) + TOOLTIP_OFFSET))
	keyboard.keycap_unhovered.connect(key_tooltip.hide_tooltip)
	shelf.trinket_hovered.connect(func(view: TrinketView) -> void:
		key_tooltip.show_trinket(view.trinket, _on_screen(view) + TOOLTIP_OFFSET))
	shelf.trinket_unhovered.connect(key_tooltip.hide_tooltip)
	leave_button.pressed.connect(leave)
	hint_label.text = ""
	_refresh_money()


# --- [ FOR EACH SCREEN ] ---
## The Scenes path of this screen, for GameState.next_screen().
@abstract func screen_path() -> String

## A keycap was put on a key, or a trinket was bought. The card is already marked as sold.
@abstract func _on_taken(card: OfferCard) -> void


# --- [ CARDS ] ---
func add_card() -> OfferCard:
	var card: OfferCard = CARD_SCENE.instantiate()
	var holder := Control.new() # the HBox resets scale on its direct children; the holder takes that so the card can animate
	holder.add_child(card)
	card_row.add_child(holder)
	holder.custom_minimum_size = card.size
	card.picked.connect(_on_card_picked)
	cards.append(card)
	return card

func clear_cards() -> void:
	_stop_placing()
	cards.clear()
	for holder in card_row.get_children():
		holder.queue_free()

## Reveal in rarity order, rarest last.
func reveal_cards() -> void:
	var order := cards.duplicate()
	order.sort_custom(func(a: OfferCard, b: OfferCard) -> bool: return a._rarity() < b._rarity())
	for card: OfferCard in order:
		if is_instance_valid(card): # a reroll can clear them halfway through
			await card.reveal()

func _on_card_picked(card: OfferCard) -> void:
	if _done or card == _placing:
		return
	_stop_placing()
	if GameState.run.money < card.price:
		_shake(money_label)
		return
	if card.upgrade:
		_start_placing(card)
	elif GameState.spend(card.price):
		var id := card.trinket.get_id()
		GameState.run.trinkets.append(id)
		shelf.add(id)
		shelf.fire(id, 1.0)
		_take(card)

func _on_digit_typed(digit: int) -> void:
	if digit >= 1 and digit <= cards.size() and not cards[digit - 1].disabled:
		cards[digit - 1].pressed.emit()

## So arrows and Enter work without the mouse.
func focus_first() -> void:
	for card in cards:
		if not card.disabled:
			card.grab_focus()
			return

func _take(card: OfferCard) -> void:
	card.mark_sold()
	_refresh_money()
	_on_taken(card)


# --- [ PLACING A KEYCAP ] ---
func _start_placing(card: OfferCard) -> void:
	_placing = card
	card.set_picked(true)
	keyboard.show_targets(card.upgrade)
	_say("press the key to put %s on" % card.upgrade.display_name)

func _stop_placing() -> void:
	if _placing:
		_placing.set_picked(false)
	_placing = null
	_swap_key = null
	keyboard.show_targets(null)
	hint_label.text = ""

func _on_letter_typed(key: KeyData) -> void:
	if _placing == null or _done:
		return
	var card := _placing
	if not card.upgrade.can_apply(key):
		_swap_key = null
		_say("%s already has %s" % [key.get_key(), card.upgrade.display_name], Palette.WORD_USED)
		_shake(hint_label)
		return
	if card.upgrade.replaces(key) and key != _swap_key:
		_swap_key = key
		_say("%s loses %s! press %s again to swap" % [key.get_key(), key.upgrade.display_name, key.get_key()], Palette.MONEY)
		return
	_stop_placing()
	GameState.spend(card.price)
	card.upgrade.apply(key)
	keyboard.get_keycap(key.get_key()).stamp(card.upgrade.color)
	var amount := card.upgrade.get_amount()
	if amount:
		FloatText.pop(hint_label.get_parent(), amount, _on_screen(keyboard.get_keycap(key.get_key())), card.upgrade.color, 32, 0.4)
	_take(card)


func _say(text: String, color: Color = Color.WHITE) -> void:
	hint_label.text = text
	hint_label.modulate = color


# --- [ LEAVING ] ---
func leave() -> void:
	if _done:
		return
	_done = true
	leave_button.disabled = true
	GameState.start_next_day()
	Transition.change_scene(GameState.next_screen(screen_path()))


# --- [ HELPERS ] ---
func _refresh_money() -> void:
	money_label.text = "$%d" % GameState.run.money
	for card in cards:
		card.refresh_price()

func _on_screen(node: Node2D) -> Vector2:
	return node.get_global_transform_with_canvas().origin

func _shake(control: Control) -> void:
	if _shaking: return # a second shake would start from a shifted spot
	_shaking = true
	var rest := control.position.x
	var t := create_tween()
	for offset: float in [6.0, -6.0, 4.0, -4.0, 0.0]:
		t.tween_property(control, "position:x", rest + offset, 0.04)
	t.tween_callback(func() -> void: _shaking = false)
