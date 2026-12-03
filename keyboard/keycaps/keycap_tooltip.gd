class_name KeyTooltip extends PanelContainer
## The one tooltip for every keycap. Lives on the UI layer so it draws above the keyboard.

var _fade: Tween
var _move: Tween

@onready var key_name: RichTextLabel = %Keyname
@onready var upgrade_name: RichTextLabel = %Upgrade
@onready var description: RichTextLabel = %Description
@onready var hide_timer: Timer = %HideTimer


func _ready() -> void:
	self.modulate.a = 0.0
	hide_timer.timeout.connect(_fade_to.bind(0.0))


func show_tooltip_for(key: KeyData, at: Vector2) -> void:
	hide_timer.stop()
	
	key_name.text = "%s - %d points" % [key.get_key(), key.value]
	if key.upgrade:
		upgrade_name.text = "[color=%s]%s" % [key.upgrade.color.to_html(), key.upgrade.display_name]
		description.text = key.upgrade.get_description()
	else:
		upgrade_name.text = "[color=%s]No Upgrade" % Palette.NO_UPGRADE.to_html()
		description.text = ""
	
	if _move:
		_move.kill()
	if modulate.a == 0.0:
		position = at
	else:
		_move = create_tween()
		_move.tween_property(self, "position", at, 0.1).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	
	# The labels work out their new size on the next layout pass, so shrink after that, not now
	_fade_to(1.0)
	reset_size.call_deferred()
	
	
func hide_tooltip() -> void:
	hide_timer.start()
	
func _fade_to(alpha: float) -> void:
	# Two tweens on one property fight each other, so drop the old one
	if _fade:
		_fade.kill()
	_fade =create_tween()
	_fade.tween_property(self, "modulate:a", alpha, 0.1)
