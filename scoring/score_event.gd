class_name ScoreEvent extends RefCounted
## One thing that happened while a word was scored. Scoring records them on the RunContext, in order,
## so trinkets can react to them and the game screen can replay them on the keys.

## Add a type when a new kind of thing can happen while scoring.
enum Type {
	KEY_SCORED,    ## a key's value was added; amount = its value
	KEY_JAMMED,    ## a jammed key was typed and gave nothing
	UPGRADE_FIRED, ## a key's upgrade changed the points; amount = what it multiplied them by
	TRINKET_FIRED, ## a trinket changed the points; key = its ID, amount = what it multiplied them by
}

var type: Type
var key: String ## the key's name as KeyData.get_key() gives it ("A"), or a trinket's ID
var index: int ## the position in the word of the letter that caused it, from 0. -1 for trinkets
var amount: float
var total: float ## the word's points right after this


func _init(p_type: Type, p_key: String = "", p_index: int = -1, p_amount: float = 0.0, p_total: float = 0.0) -> void:
	type = p_type
	key = p_key
	index = p_index
	amount = p_amount
	total = p_total
