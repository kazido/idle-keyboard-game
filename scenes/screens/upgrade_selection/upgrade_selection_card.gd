extends Button
class_name UpgradeSelectionCard

signal picked(upgrade: Upgrade, key: KeyData) # Emitted when this upgrade is chosen

@export var upgrade: Upgrade
var key: KeyData

func _ready() -> void:
	setup(upgrade, KeyData.new(Key.KEY_A))

func setup(new_upgrade: Upgrade, new_key: KeyData) -> void:
	upgrade = new_upgrade
	key = new_key
	disabled = true # until roll() lands
	scale = Vector2.ZERO # hidden until reveal()
	_show(UpgradeRegistry.ALL.pick_random(), "?")

## Grow in while rolling. Rarer cards take longer.
func reveal() -> void:
	var dur := 0.4 * (upgrade.rarity + 1)
	pivot_offset = size / 2
	create_tween().tween_property(self, "scale", Vector2.ONE, dur) \
		.set_trans(Tween.TRANS_QUART).set_ease(Tween.EASE_IN)
	await roll(dur)

## Flick through random upgrades/letters, then land on the real ones.
func roll(duration: float) -> void:
	var elapsed := 0.0
	while elapsed < duration:
		_show(UpgradeRegistry.ALL.pick_random(), char(randi_range(KEY_A, KEY_Z)))
		await get_tree().create_timer(0.05).timeout
		elapsed += 0.05
	_show(upgrade, key.get_key())
	disabled = false
	play_sound()
	
	
func play_sound():
	if upgrade.rarity == Upgrade.Rarity.LEGENDARY:
		$LegendaryPopupSFX.play()
	else:
		$PopupSFX.pitch_scale = 1 + upgrade.rarity * 0.1
		$PopupSFX.play()
	

func _show(u: Upgrade, letter: String) -> void:
	%UpgradePlate.color = u.color
	%UpgradeName.text = "[wave][color=%s]%s" % [u.color.to_html(), u.display_name.to_upper()]
	%UpgradeDescription.text = u.get_description()
	%Rarity.text = u.get_rarity_text()
	%Keycap.text = letter


func _on_pressed() -> void:
	picked.emit(upgrade, key)
