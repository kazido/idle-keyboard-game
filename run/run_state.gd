class_name RunState extends Resource
## Everything about the current run, as plain data. GameState owns one and holds the rules that change it.
## Every @export field is saved with the run and copied by duplicate(true), so a new field needs no save code.

enum Day { MONDAY, TUESDAY, WEDNESDAY, THURSDAY, FRIDAY, SATURDAY, SUNDAY }

@export var day: Day = Day.MONDAY
@export var week: int = 1
@export var money: int = 0
@export var required_score: int = 0
@export var score: int = 0 ## today's
@export var words_remaining: int = 0 ## today's
@export var words_used_today: Dictionary[String, float] = {}
@export var words_used_this_week: Dictionary[String, float] = {}
@export var trinkets: Array[String] = [] ## owned trinket IDs, in the order they were bought (= scoring order)
@export var trinket_state: Dictionary[String, Dictionary] = {} ## each trinket's own saved data, by trinket ID

# The board, for the word about to be typed
@export var lit: Array[String] = [] ## letters that score twice
@export var jammed: Array[String] = [] ## letters that score nothing
@export var missing: String = "" ## a letter that can't be typed today
@export var shuffles: int = 0 ## times the lights can still be moved today
@export var last_word: String = "" ## today's previous word

@export var boss: String = "" ## today's boss ID, empty on a normal day
@export var bosses_met: Array[String] = []
@export var best_word: String = ""
@export var best_points: float = 0.0


# --- [ SAVE ] ---
## Every @export field by name. ConfigFile stores this as plain values, so a save can't carry code the way a .tres can.
func to_save() -> Dictionary:
	var saved := {}
	for property in get_property_list():
		if property.usage & PROPERTY_USAGE_SCRIPT_VARIABLE and property.usage & PROPERTY_USAGE_STORAGE:
			saved[property.name] = get(property.name)
	return saved

## Fields missing from `saved` keep their defaults, so saves from before a field existed still load.
func load_save(saved: Dictionary) -> void:
	for field: String in saved:
		if field in self:
			set(field, saved[field])
