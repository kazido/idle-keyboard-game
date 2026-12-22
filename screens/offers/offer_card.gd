class_name OfferCard extends Button
## One thing on offer, on a paper card: a keycap upgrade or a trinket, one short sentence, its rarity and price.
## Keycaps roll through random ones before landing on the real one.

signal picked(card: OfferCard)

const SOLD_ALPHA := 0.25
const PICKED_LIFT := 8.0 # down, towards the keyboard it's going on

var upgrade: Upgrade = null ## set if this card is a keycap
var trinket: Trinket = null ## set if this card is a trinket
var price := 0 ## 0 = free

@onready var title: Label = %Title
@onready var keycap: KeycapVisual = %Keycap
@onready var picture: Sprite2D = %Picture
@onready var description: RichTextLabel = %Description
@onready var rarity_label: Label = %Rarity
@onready var price_label: Label = %Price
@onready var popup_sfx: AudioStreamPlayer = %PopupSFX
@onready var legendary_popup_sfx: AudioStreamPlayer = %LegendaryPopupSFX


func _ready() -> void:
	pressed.connect(picked.emit.bind(self))
	scale = Vector2.ZERO # hidden until reveal()
	disabled = true


# --- [ SETUP ] ---
## Call once, after the card enters the tree.
func setup_upgrade(new_upgrade: Upgrade, new_price: int = 0) -> void:
	upgrade = new_upgrade
	_show_upgrade(upgrade)
	_show_price(new_price)

func setup_trinket(new_trinket: Trinket, new_price: int = 0) -> void:
	trinket = new_trinket
	keycap.hide()
	picture.texture = trinket.info("ICON")
	title.text = trinket.info("NAME")
	description.text = trinket.get_description(GameState.run)
	_show_rarity(_rarity())
	_show_price(new_price)

## Gray out the price if the player can't pay it.
func refresh_price() -> void:
	price_label.modulate = Color.WHITE if GameState.run.money >= price else Color(1, 1, 1, 0.4)

## Lift the card that's being placed off the desk.
func set_picked(is_picked: bool) -> void:
	create_tween().tween_property(self, "position:y", PICKED_LIFT if is_picked else 0.0, 0.12) \
		.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func mark_sold() -> void:
	disabled = true
	focus_mode = FOCUS_NONE
	modulate.a = SOLD_ALPHA

func _show_upgrade(shown: Upgrade) -> void:
	picture.hide()
	keycap.setup("", null, shown)
	title.text = shown.display_name
	description.text = shown.get_description()
	_show_rarity(shown.rarity)

func _show_rarity(rarity: Upgrade.Rarity) -> void:
	rarity_label.text = (Upgrade.Rarity.keys()[rarity] as String).to_lower()
	rarity_label.add_theme_color_override("font_color", Palette.RARITY_INK[rarity])

func _show_price(new_price: int) -> void:
	price = new_price
	price_label.text = "$%d" % price if price > 0 else ""
	refresh_price()

func _rarity() -> Upgrade.Rarity:
	return upgrade.rarity if upgrade else trinket.info("RARITY")


# --- [ ANIMATION ] ---
## Grow in. Rarer cards take longer, and keycaps roll on the way.
func reveal() -> void:
	var dur := 0.2 * (_rarity() + 1)
	pivot_offset = size / 2
	create_tween().tween_property(self, "scale", Vector2.ONE, dur) \
		.set_trans(Tween.TRANS_QUART).set_ease(Tween.EASE_IN)
	var elapsed := 0.0
	while elapsed < dur:
		if upgrade: _show_upgrade(Defs.upgrades.pick_random())
		await get_tree().create_timer(0.05, false).timeout
		elapsed += 0.05
	if upgrade: _show_upgrade(upgrade)
	disabled = false
	_play_sound()

func _play_sound() -> void:
	if _rarity() == Upgrade.Rarity.LEGENDARY:
		legendary_popup_sfx.play()
	else:
		popup_sfx.pitch_scale = 1 + _rarity() * 0.1
		popup_sfx.play()
