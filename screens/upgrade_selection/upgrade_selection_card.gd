class_name UpgradeSelectionCard extends Button
## One offered upgrade. Rolls through random upgrades before landing on its real one.

signal picked(upgrade: Upgrade, key: KeyData)

@export var upgrade: Upgrade
var key: KeyData

@onready var plate: ColorRect = %UpgradePlate
@onready var upgrade_name: RichTextLabel = %UpgradeName
@onready var description: RichTextLabel = %UpgradeDescription
@onready var rarity_label: RichTextLabel = %Rarity
@onready var keycap_label: RichTextLabel = %Keycap
@onready var popup_sfx: AudioStreamPlayer = %PopupSFX
@onready var legendary_popup_sfx: AudioStreamPlayer = %LegendaryPopupSFX


func _ready() -> void:
	pressed.connect(func(): picked.emit(upgrade, key))


## Called right after the card enters the tree.
func setup(new_upgrade: Upgrade, new_key: KeyData) -> void:
	upgrade = new_upgrade
	key = new_key
	disabled = true # until roll() lands
	scale = Vector2.ZERO # hidden until reveal()
	_show(UpgradeRegistry.all.pick_random(), "?")


# --- [ ANIMATION ] ---
## Grow in while rolling. Rarer cards take longer.
func reveal() -> void:
	var dur := 0.4 * (upgrade.rarity + 1)
	pivot_offset = size / 2
	create_tween().tween_property(self, "scale", Vector2.ONE, dur) \
		.set_trans(Tween.TRANS_QUART).set_ease(Tween.EASE_IN)
	await _roll(dur)

## Flick through random upgrades/letters, then land on the real ones.
func _roll(duration: float) -> void:
	var elapsed := 0.0
	while elapsed < duration:
		_show(UpgradeRegistry.all.pick_random(), char(randi_range(KEY_A, KEY_Z)))
		await get_tree().create_timer(0.05, false).timeout
		elapsed += 0.05
	_show(upgrade, key.get_key())
	disabled = false
	_play_sound()

func _play_sound() -> void:
	if upgrade.rarity == Upgrade.Rarity.LEGENDARY:
		legendary_popup_sfx.play()
	else:
		popup_sfx.pitch_scale = 1 + upgrade.rarity * 0.1
		popup_sfx.play()

func _show(u: Upgrade, letter: String) -> void:
	plate.color = u.color
	upgrade_name.text = "[wave][color=%s]%s" % [u.color.to_html(), u.display_name.to_upper()]
	description.text = u.get_description()
	rarity_label.text = u.get_rarity_text()
	keycap_label.text = letter
