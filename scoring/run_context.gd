class_name RunContext extends RefCounted
## One word being scored (for real, or projected while typing), handed to every upgrade and trinket hook.
## Scoring hooks may change anything here but never `run`; effect hooks (on_word_played) read this and change `run`.
## Built by GameState.make_context(), the only place that fills one.

var word: String
var keys: Array[KeyData] = []
var points: float = 0.0
var events: Array[ScoreEvent] = []
var trinkets: Array[Trinket] = [] ## in desk order; their on_score hooks run during scoring
var board: Dictionary[String, KeyData] = {} ## every letter's key, for effects that reach other keys
var run: RunState = RunState.new() ## the live run: read it while scoring, change it only in effect hooks


func _init(p_word: String = "") -> void:
	word = p_word


# --- [ BOARD ] ---
func is_lit(letter: String) -> bool:
	return letter in run.lit

func is_jammed(letter: String) -> bool:
	return letter in run.jammed

func is_first_word() -> bool:
	return run.words_used_today.is_empty()

func is_last_word() -> bool:
	return run.words_remaining == 1


# --- [ EVENTS ] ---
func record(type: ScoreEvent.Type, key: String, index: int, amount: float) -> void:
	events.append(ScoreEvent.new(type, key, index, amount, points))

## How many events of `type` happened, optionally only on `key`.
func count(type: ScoreEvent.Type, key: String = "") -> int:
	return events.filter(func(e: ScoreEvent) -> bool:
		return e.type == type and (key == "" or e.key == key)).size()
