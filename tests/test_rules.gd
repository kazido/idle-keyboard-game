extends Node
## Self-check of the scoring and run rules. Open tests/test_rules.tscn and press F6, or run it headless:
## godot --headless res://tests/test_rules.tscn
## Prints "rules OK", or an error for every check that failed.

const UPGRADES := "res://keyboard/keycaps/upgrades/defs/%s.tres"

var _failed := 0


func _ready() -> void:
	GameState.autosave = false
	_test_values()
	_test_upgrades()
	_test_lights_and_jams()
	_test_trinkets()
	_test_placing()
	_test_projection()
	_test_bosses()
	_test_run_flow()
	_test_save()
	if _failed == 0:
		print("rules OK")
	GameState.reset_game(false)
	get_tree().quit(1 if _failed else 0)


# --- [ SCORING ] ---
func _test_values() -> void:
	_fresh()
	_check(_score("CAT") == 5, "C is 3, A and T are 1")
	_check(_score("QUIZ") == 18, "rare letters are worth more")

func _test_upgrades() -> void:
	_fresh({"A": "times_two"})
	_check(_score("AREA") == 8, "a multiplier counts once per word, however often its key is used")
	_fresh({"T": "ends_in_letter"})
	_check(_score("TEA") == 3, "Ends With misses at the start")
	_check(_score("CAT") == 10, "Ends With hits at the end")
	_fresh({"O": "double_tap"})
	_check(_score("TOO") == 12 and _score("TOT") == 3, "Double Tap needs a double letter")
	_fresh({"S": "bookends"})
	_check(_score("SEAS") == 20 and _score("SEA") == 3, "Bookends needs both ends")
	_fresh({"E": "mirror"})
	_check(_score("TENET") == 50 and _score("TENTS") == 5, "Mirror needs a palindrome")
	_fresh({"E": "final_stand", "A": "opener"})
	GameState.run.words_used_today["OTHER"] = 1.0
	GameState.run.words_remaining = 1
	_check(_score("TEN") == 12 and _score("TAN") == 3, "Final Stand and Opener follow the day")
	_fresh({"E": "echo_key"})
	_check(_score("TEN") == 5, "Echo scores its key 3 times")
	_fresh({"S": "spark"})
	_check(_score("SET") == 3 + 1 + 2, "Spark also scores A and D")
	GameState.run.missing = "D"
	_check(_score("SET") == 3 + 1, "Spark skips a key that fell off")
	_fresh({"E": "polish"})
	_check(_score("TEN") == 6 and KeyboardModel.get_letter("E").upgrade == null, "Polish adds value and keeps the slot free")
	_fresh({"E": "sprout", "T": "coin_slot"})
	_play("TEE")
	_check(KeyboardModel.get_letter("E").value == 2 and GameState.run.money == 1, "Sprout and Coin Slot work once per word")

func _test_lights_and_jams() -> void:
	_fresh({"T": "ends_in_letter"})
	GameState.run.lit = ["C"]
	_check(_score("CAT") == 16, "lit keys score twice, before multipliers")
	GameState.run.jammed = ["T"]
	_check(_score("CAT") == 7, "jammed keys give no value and no upgrade")
	_fresh({"E": "lantern"})
	GameState.run.boss = "power"
	GameState._prepare_word()
	_check(GameState.run.lit == (["E"] as Array[String]), "a Lantern shines through a power cut")

func _test_trinkets() -> void:
	_fresh()
	GameState.run.trinkets = ["mug", "duck"]
	_check(_score("TOO") == 12, "Coffee Mug and Rubber Duck stack")
	_check(_score("TON") == 6, "Rubber Duck needs a double letter")
	GameState.run.trinkets = ["magnet"]
	_check(_score("JOT") == 34, "Magnet repeats rare letters")
	GameState.run.trinkets = ["domino"]
	_check(_score("TEA") == 3, "Domino needs a previous word")
	_play("CAT")
	GameState.run.lit.clear()
	_check(_score("TEA") == 6, "Domino chains")
	for trinket in Defs.trinkets:
		for constant: String in ["NAME", "AMOUNT", "CAPTION"]:
			_check(trinket.info(constant) != "", "%s has no %s" % [trinket.get_id(), constant])
	for upgrade in Defs.upgrades:
		for glyph in upgrade.pattern:
			_check(PatternIcon.GLYPHS.has(glyph), "%s uses the unknown glyph %s" % [upgrade.display_name, glyph])

func _test_placing() -> void:
	_fresh({"E": "echo_key"})
	var echo: Upgrade = load(UPGRADES % "echo_key")
	var lantern: Upgrade = load(UPGRADES % "lantern")
	var polish: Upgrade = load(UPGRADES % "polish")
	var key := KeyboardModel.get_letter("E")
	_check(not echo.can_apply(key), "the same upgrade can't go on a key twice")
	_check(lantern.can_apply(key) and lantern.replaces(key), "a different upgrade replaces the old one")
	_check(echo.can_apply(KeyboardModel.get_letter("A")) and not echo.replaces(KeyboardModel.get_letter("A")), "an empty key takes anything")
	_check(polish.can_apply(key) and not polish.replaces(key), "value stacks and replaces nothing")

func _test_projection() -> void:
	_fresh({"E": "sprout"})
	GameState.run.trinkets.assign(Defs.trinkets.map(func(trinket: Trinket) -> String: return trinket.get_id()))
	var before := var_to_str(GameState.run.to_save())
	var projected := _score("LETTERS")
	_check(var_to_str(GameState.run.to_save()) == before, "projecting a word changes nothing")
	_check(_play("LETTERS").points == projected, "a word scores what was projected")


# --- [ RUN ] ---
func _test_bosses() -> void:
	for boss in Defs.bosses:
		_fresh()
		GameState.run.week = 2
		GameState.run.boss = boss.get_id()
		GameState._reset_day()
		_play("CARTED" if boss.min_length() > 3 else "CAT")
		_check(GameState.run.lit.all(func(letter: String) -> bool:
			return letter not in GameState.run.jammed and letter != GameState.run.missing), "%s lights a dead key" % boss.get_id())
	_fresh()
	GameState.run.boss = "short"
	_check(GameState.check_word("LETTERS") == GameState.WordCheck.INVALID, "Short Cable stops long words")

func _test_run_flow() -> void:
	_fresh()
	_check(GameState.check_word("CAT") == GameState.WordCheck.VALID, "CAT can be played")
	_play("CAT")
	_check(GameState.check_word("CAT") == GameState.WordCheck.USED, "a word works once a week")
	_check(GameState.run.lit.is_empty(), "no lights on the first day")
	var shops := 0
	for i in GameState.TARGETS.size():
		_check(GameState.run.required_score == GameState.TARGETS[i], "day %d has its own target" % (i + 1))
		_check((GameState.run.boss != "") == (i % 3 == 2), "every third day has a boss")
		GameState.run.score = GameState.run.required_score
		_check(GameState.is_run_won() == (i == 17), "the run is won on day 18 only")
		if GameState.next_screen(Scenes.DAY_COMPLETED) == Scenes.SHOP: shops += 1
		GameState.start_next_day()
	_check(shops == 5, "five shops before the win")
	_check(GameState.run.week == 4 and GameState.run.required_score > GameState.TARGETS[-1], "endless mode keeps growing")

func _test_save() -> void:
	_fresh({"E": "sprout", "O": "shine"})
	GameState.run.day = RunState.Day.FRIDAY
	GameState.run.trinkets = ["plant"]
	GameState.run.trinket_state["plant"] = {"days": 3}
	var saved := GameState.run.to_save()
	saved["field_from_the_future"] = 1
	var loaded := RunState.new()
	loaded.load_save(saved)
	_check(loaded.day == RunState.Day.FRIDAY and loaded.trinket_state["plant"].days == 3, "a run survives saving")
	KeyboardModel.load_save(KeyboardModel.to_save())
	_check(KeyboardModel.get_letter("E").upgrade is Sprout, "upgrades survive saving")
	_check(KeyboardModel.get_letter("O").value == 9 and KeyboardModel.get_letter("O").material != null, "values and finishes survive saving")


# --- [ HELPERS ] ---
## A new run on a plain Monday, with `upgrades` (letter -> .tres name) already on the keys.
func _fresh(upgrades: Dictionary = {}) -> void:
	GameState.reset_game(false)
	for letter: String in upgrades:
		(load(UPGRADES % upgrades[letter]) as Upgrade).apply(KeyboardModel.get_letter(letter))

func _keys(word: String) -> Array[KeyData]:
	var keys: Array[KeyData] = []
	for letter in word:
		keys.append(KeyboardModel.get_letter(letter))
	return keys

func _score(word: String) -> float:
	return GameState.project(_keys(word)).points

func _play(word: String) -> RunContext:
	return GameState.play_word(_keys(word))

func _check(passed: bool, what: String) -> void:
	if not passed:
		_failed += 1
		push_error("FAILED: " + what)
