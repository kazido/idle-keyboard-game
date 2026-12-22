extends Node
## The rules of a run: what may be played, how a day ends, what comes next. The run's data lives in `run`.
## No signals and no scene changes: the game scene asks, GameState answers.

enum WordCheck { VALID, USED, INVALID }
enum DayResult { ONGOING, PASSED, FAILED }

const WORDS_PER_DAY := 5
const MIN_WORD_LENGTH := 3
const MAX_WORD_LENGTH := 14
const LIT_KEYS := 5
const SHUFFLES_PER_DAY := 3
const WEEKS_TO_WIN := 3
## What each day of a run needs, Monday to Saturday, three weeks. Tuned with dev/bot_runs.tscn.
const TARGETS: Array[int] = [
	40, 80, 90, 200, 260, 280,
	550, 800, 950, 1800, 2400, 2700,
	6000, 8000, 8500, 14000, 18000, 20000,
]
const ENDLESS_GROWTH := 1.4 # after the last target, each new day needs this much more
const PAY := 3
const BOSS_PAY := 3 # on top of PAY
const SKIP_PAY := 2 # for leaving all three keycaps
const DAILY_KEYCAPS := 3 # offered after a normal day, keep one
const SHOP_TRINKETS := 2
const SHOP_KEYCAPS := 2
const VOWELS := "AEIOU"
## How often a letter lights up, for the ones that aren't 1.0. Lights on Q and Z are mostly wasted.
const LIGHT_WEIGHTS: Dictionary[String, float] = {"EAIORSTLN": 1.4, "JXQZ": 0.4}
const SAVE_PATH := "user://overhaul_run.cfg"

var run: RunState = RunState.new()
var autosave := true ## off while bots play, so they don't write over the player's run
var _rng := RandomNumberGenerator.new() # only for weighted picks, which the global functions don't have


func _ready() -> void:
	reset_game(false) # so a scene run on its own (F6) has a run to show. Needs Defs, which loads first


# --- [ WORDS ] ---
## Can `word` be played right now?
func check_word(word: String) -> WordCheck:
	if word.length() < min_length() or word.length() > max_length() or not ValidWords.is_valid_word(word):
		return WordCheck.INVALID
	if run.words_used_today.has(word) or run.words_used_this_week.has(word):
		return WordCheck.USED
	return WordCheck.VALID

func min_length() -> int:
	return today_boss().min_length() if today_boss() else MIN_WORD_LENGTH

func max_length() -> int:
	return today_boss().max_length() if today_boss() else MAX_WORD_LENGTH

## Score `keys` as today's next word and record it. Returns the scored context: its points, and every event
## that made them, for the replay on the keys.
func play_word(keys: Array[KeyData]) -> RunContext:
	var ctx := make_context(keys)
	var points := floorf(Scoring.score_word(ctx))
	run.words_used_today[ctx.word] = points
	run.score += int(points)
	run.words_remaining -= 1
	run.last_word = ctx.word
	if points > run.best_points:
		run.best_points = points
		run.best_word = ctx.word

	# Effects run after the word is recorded, so they see the run as it now stands
	var done: Array[KeyData] = []
	for key in keys:
		if key.upgrade and key not in done and not ctx.is_jammed(key.get_key()):
			key.upgrade.on_word_played(key, ctx)
			done.append(key)
	for trinket in ctx.trinkets:
		trinket.on_word_played(ctx)
	if day_result() == DayResult.ONGOING:
		_prepare_word()
	return ctx

## What `keys` would do if submitted now. Changes nothing.
func project(keys: Array[KeyData]) -> RunContext:
	var ctx := make_context(keys)
	Scoring.score_word(ctx)
	return ctx

## A fresh context for scoring `keys`. The only place one is built, so a new field is filled here once.
func make_context(keys: Array[KeyData]) -> RunContext:
	var ctx := RunContext.new(KeyData.spell(keys))
	ctx.keys = keys
	ctx.trinkets = owned_trinkets()
	ctx.board = KeyboardModel.letters
	ctx.run = run
	return ctx


# --- [ LIGHTS ] ---
## Move the lights to other keys. False if there are no shuffles left.
func shuffle_lights() -> bool:
	if run.shuffles <= 0:
		return false
	run.shuffles -= 1
	_light_keys()
	return true

## Everything that changes before each word.
func _prepare_word() -> void:
	if today_boss():
		today_boss().before_word(run)
	_light_keys()
	for trinket in owned_trinkets():
		trinket.before_word(run)

func _light_keys() -> void:
	run.lit.clear()
	for key in KeyboardModel.letter_keys():
		if key.upgrade and key.upgrade.always_lit() and _can_light(key.get_key()):
			run.lit.append(key.get_key())
	var count := run.lit.size() + _light_count()
	if count == run.lit.size():
		return
	run.lit.append(_pick_light(VOWELS)) # always one new vowel, so there's always a word to go for
	while run.lit.size() < count:
		run.lit.append(_pick_light("".join(KeyData.LETTER_ROWS)))
	run.lit = run.lit.filter(func(letter: String) -> bool: return letter != "")

func _light_count() -> int:
	if is_first_day() or (today_boss() and not today_boss().has_lights()):
		return 0
	var count := LIT_KEYS
	for trinket in owned_trinkets():
		count += trinket.extra_lights()
	return count

## A random unlit letter out of `letters`, or "" if none can be lit.
func _pick_light(letters: String) -> String:
	var pool: Array[String] = []
	var weights: PackedFloat32Array = []
	for letter in letters:
		if letter in run.lit or not _can_light(letter):
			continue
		pool.append(letter)
		var weight := 1.0
		for group in LIGHT_WEIGHTS:
			if group.contains(letter): weight = LIGHT_WEIGHTS[group]
		weights.append(weight)
	return pool[_rng.rand_weighted(weights)] if pool else ""

func _can_light(letter: String) -> bool:
	return letter != run.missing and letter not in run.jammed


# --- [ TRINKETS AND BOSSES ] ---
func owned_trinkets() -> Array[Trinket]:
	var result: Array[Trinket] = []
	for id in run.trinkets:
		var trinket := Defs.trinket(id)
		if trinket: result.append(trinket)
	return result

## Today's boss, or null on a normal day.
func today_boss() -> Boss:
	return Defs.boss(run.boss) if run.boss else null

func is_boss_day() -> bool:
	return run.day == RunState.Day.WEDNESDAY or run.day == RunState.Day.SATURDAY

func _roll_boss() -> String:
	var final := run.week == WEEKS_TO_WIN and run.day == RunState.Day.SATURDAY
	var pool: Array[Boss] = Defs.bosses.filter(func(boss: Boss) -> bool:
		return boss.info("FINAL") == final and boss.info("FIRST_WEEK") <= run.week)
	var fresh: Array[Boss] = pool.filter(func(boss: Boss) -> bool: return boss.get_id() not in run.bosses_met)
	var picked: Boss = (fresh if fresh else pool).pick_random()
	run.bosses_met.append(picked.get_id())
	return picked.get_id()


# --- [ DAY FLOW ] ---
## The screen that follows `screen` (a Scenes path) once it's done. The run's shape lives here, so screens
## never hardcode what comes after them.
func next_screen(screen: String) -> String:
	match screen:
		Scenes.GAME:
			return Scenes.DAY_FAILED if day_result() == DayResult.FAILED else Scenes.DAY_COMPLETED
		Scenes.DAY_COMPLETED:
			if is_run_won(): return Scenes.RUN_WON
			return Scenes.SHOP if is_boss_day() else Scenes.UPGRADE_SELECTION
		Scenes.RUN_WON:
			return Scenes.SHOP
		Scenes.UPGRADE_SELECTION, Scenes.SHOP, Scenes.DAY_FAILED:
			return Scenes.GAME
	push_error("No screen follows " + screen)
	return Scenes.TITLE

func day_result() -> DayResult:
	if run.score >= run.required_score:
		return DayResult.PASSED
	if run.words_remaining <= 0:
		return DayResult.FAILED
	return DayResult.ONGOING

func is_first_day() -> bool:
	return run.week == 1 and run.day == RunState.Day.MONDAY

## The last day of the last week was passed. Playing on after this is endless mode.
func is_run_won() -> bool:
	return run.week == WEEKS_TO_WIN and run.day == RunState.Day.SATURDAY and day_result() == DayResult.PASSED

## Pays for the day that was just passed. Returns what was earned.
func pay_day() -> int:
	var pay := PAY + run.words_remaining
	if is_boss_day():
		pay += BOSS_PAY
	for trinket in owned_trinkets():
		pay += trinket.on_payday(run)
	run.money += pay
	return pay

## Advance to the next day. The caller loads the game scene, which builds itself from this.
func start_next_day() -> void:
	run.words_used_this_week.merge(run.words_used_today) # archive today's words
	if run.day == RunState.Day.SATURDAY: # Sunday is the shop
		run.day = RunState.Day.MONDAY
		run.week += 1
		run.words_used_this_week.clear()
	else:
		run.day = (run.day + 1) as RunState.Day
	_start_day()
	save_run() # the run can be resumed from the start of this day

## Back to day one with fresh keys. The caller loads the game scene.
func reset_game(delete_save := true) -> void:
	KeyboardModel.reset()
	run = RunState.new()
	_start_day()
	if delete_save:
		_delete_save() # day one has nothing to resume

func _start_day() -> void:
	run.required_score = target_for(run.week, run.day)
	run.boss = _roll_boss() if is_boss_day() else ""
	# The Tab key is introduced on the first Thursday, once lights are familiar
	run.shuffles = SHUFFLES_PER_DAY if run.week > 1 or run.day >= RunState.Day.THURSDAY else 0
	_reset_day()

## Everything a retry of the same day starts from.
func _reset_day() -> void:
	run.words_used_today.clear()
	run.words_remaining = WORDS_PER_DAY
	run.score = 0
	run.last_word = ""
	run.jammed.clear()
	run.missing = ""
	if today_boss():
		today_boss().on_day_start(run)
	_prepare_word()

func target_for(week: int, day: RunState.Day) -> int:
	var index := (week - 1) * 6 + day
	if index < TARGETS.size():
		return TARGETS[index]
	return int(snappedf(TARGETS[-1] * pow(ENDLESS_GROWTH, index - TARGETS.size() + 1), 1000.0))

func day_to_string(day: RunState.Day) -> String:
	return RunState.Day.keys()[day].capitalize()


# --- [ OFFERS ] ---
## `count` keycap upgrades to offer. Only common ones until the first boss, then one more
## rarity each week, so there's less to learn at once.
func roll_upgrades(count: int) -> Array[Upgrade]:
	var rarest := run.week if run.bosses_met else 0
	var pool := Defs.upgrades.filter(func(upgrade: Upgrade) -> bool: return upgrade.rarity <= rarest)
	var result: Array[Upgrade] = []
	result.assign(Defs.roll(pool, count))
	return result

## `count` trinkets the player doesn't own yet.
func roll_trinkets(count: int) -> Array[Trinket]:
	var pool := Defs.trinkets.filter(func(trinket: Trinket) -> bool: return trinket.get_id() not in run.trinkets)
	var result: Array[Trinket] = []
	result.assign(Defs.roll(pool, count))
	return result

## Pay `price` if there's enough money. False if not.
func spend(price: int) -> bool:
	if run.money < price:
		return false
	run.money -= price
	return true


# --- [ SAVE ] ---
## Saved at the start of every day after the first, so a run can be resumed from that day's start.
func has_saved_run() -> bool:
	return FileAccess.file_exists(SAVE_PATH)

func save_run() -> void:
	if not autosave:
		return
	var config := ConfigFile.new()
	config.set_value("run", "state", run.to_save())
	config.set_value("run", "keys", KeyboardModel.to_save())
	config.save(SAVE_PATH)

## Back to the start of the saved day. False if there's no readable save. The caller loads the game scene.
func load_run() -> bool:
	var config := ConfigFile.new()
	if config.load(SAVE_PATH) != OK or not config.has_section_key("run", "state"):
		return false
	run = RunState.new()
	run.load_save(config.get_value("run", "state"))
	KeyboardModel.load_save(config.get_value("run", "keys", {}))
	_reset_day()
	return true

func _delete_save() -> void:
	if has_saved_run():
		DirAccess.remove_absolute(SAVE_PATH)
