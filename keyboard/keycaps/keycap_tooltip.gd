class_name KeyTooltip extends PanelContainer
## The one tooltip for every keycap and trinket. The only place effects are spelled out in a sentence. Lives on the UI layer so it draws above the keyboard.

var _fade: Tween
var _move: Tween

@onready var key_name: RichTextLabel = %Keyname
@onready var upgrade_name: RichTextLabel = %Upgrade
@onready var description: RichTextLabel = %Description
@onready var hide_timer: Timer = %HideTimer


func _ready() -> void:
	self.modulate.a = 0.0
	hide_timer.timeout.connect(_fade_to.bind(0.0))


func show_key(key: KeyData, at: Vector2) -> void:
	if key.upgrade:
		_show("%s  +%d" % [key.get_key(), key.value], key.upgrade.display_name, key.upgrade.color, key.upgrade.get_description(), at)
	else:
		_show("%s  +%d" % [key.get_key(), key.value], "", Color.WHITE, "", at)

func show_trinket(trinket: Trinket, at: Vector2) -> void:
	_show(trinket.info("NAME"), trinket.get_amount(GameState.run), Palette.RARITY[trinket.info("RARITY")], trinket.info("CAPTION"), at)

func _show(title: String, subtitle: String, color: Color, body: String, at: Vector2) -> void:
	hide_timer.stop()
	key_name.text = title
	upgrade_name.text = "[color=%s]%s" % [color.to_html(), subtitle]
	upgrade_name.visible = subtitle != ""
	description.text = body
	description.visible = body != ""
	if _move:
		_move.kill()
	at = at.clamp(Vector2(4, 4), get_viewport_rect().size - Vector2(110, 80))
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
