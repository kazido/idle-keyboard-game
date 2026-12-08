class_name ScoreEvent extends RefCounted
## One thing that happened while a word was scored. Scoring records them on the RunContext,
## so trinkets can react to what happened ("+$1 per retrigger of S") without the scoring code knowing about them.

## Add a type when a new kind of thing can happen while scoring (a retrigger, a trinket firing...).
enum Type {
	KEY_SCORED,    ## a key's value was added; amount = its value
	UPGRADE_FIRED, ## a key's upgrade changed the points; amount = what it multiplied them by
}

var type: Type
var key: String ## the key's name as KeyData.get_key() gives it ("A")
var index: int ## the key's position in the word, from 0
var amount: float


func _init(p_type: Type, p_key: String = "", p_index: int = -1, p_amount: float = 0.0) -> void:
	type = p_type
	key = p_key
	index = p_index
	amount = p_amount
