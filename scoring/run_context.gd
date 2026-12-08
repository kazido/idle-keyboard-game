class_name RunContext extends RefCounted
## One word being scored (for real, or projected while typing), handed to every upgrade and trinket hook.
## Scoring hooks may change anything here but never `run`; effect hooks (on_word_played) read this and change `run`.
## Built by GameState.make_context(), the only place that fills one.

var word: String
var keys: Array[KeyData] = []
var points: float = 0.0
var events: Array[ScoreEvent] = []
var trinkets: Array[Trinket] = [] ## in desk order; their on_score hooks run during scoring
var run: RunState = RunState.new() ## the live run: read it while scoring, change it only in effect hooks


func _init(p_word: String = "") -> void:
	word = p_word


# --- [ EVENTS ] ---
## How many events of `type` happened, optionally only on `key`.
func count(type: ScoreEvent.Type, key: String = "") -> int:
	return events.filter(func(e: ScoreEvent) -> bool:
		return e.type == type and (key == "" or e.key == key)).size()

## How much each key's upgrade multiplied the points (1.0 if it didn't fire), in word order, for the pop animation.
func key_mults() -> Array[float]:
	var mults: Array[float] = []
	mults.resize(keys.size())
	mults.fill(1.0)
	for e in events:
		if e.type == ScoreEvent.Type.UPGRADE_FIRED:
			mults[e.index] *= e.amount
	return mults
