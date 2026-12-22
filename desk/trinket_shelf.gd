class_name TrinketShelf extends Node2D
## The player's trinkets, standing on both sides of the keyboard. Some get up and sit on a key.

signal trinket_hovered(view: TrinketView)
signal trinket_unhovered

const VIEW := preload("res://desk/trinket_view.tscn")
const LEFT_X := -298.0
const RIGHT_X := 298.0
const TOP_Y := -8.0
const ROW_HEIGHT := 33.0
const ROWS := 6
const SEAT_OFFSET := Vector2(9, 2) # the key's lower right corner, so its letter still shows

@export var keyboard: Keyboard

var _views: Dictionary[String, TrinketView] = {}


func _ready() -> void:
	for id in GameState.run.trinkets:
		_place(id)
	show_run(GameState.run)


## A trinket was just bought.
func add(id: String) -> void:
	_place(id).drop_in()

func fire(id: String, pitch: float) -> void:
	if _views.has(id):
		_views[id].fire(pitch)

func get_view(id: String) -> TrinketView:
	return _views.get(id)

## Trinkets that sit on a key move to this word's key; the rest stay home.
func show_run(run: RunState) -> void:
	for view: TrinketView in _views.values():
		var letter := view.trinket.seat(run)
		if letter:
			view.hop_to(to_local(keyboard.get_keycap(letter).global_position) + SEAT_OFFSET)
		else:
			view.hop_to(view.home)


## Spots fill left, right, left, right, from the top.
func _place(id: String) -> TrinketView:
	var i := _views.size()
	var x := LEFT_X if i % 2 == 0 else RIGHT_X
	var view: TrinketView = VIEW.instantiate()
	view.setup(Defs.trinket(id), Vector2(x, TOP_Y + (i / 2 % ROWS) * ROW_HEIGHT))
	view.hovered.connect(trinket_hovered.emit)
	view.unhovered.connect(trinket_unhovered.emit)
	add_child(view)
	_views[id] = view
	return view
