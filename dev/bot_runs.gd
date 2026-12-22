extends Node
## Bots that play whole runs through the real rules, to set GameState.TARGETS and spot broken upgrades.
## Run it headless: godot --headless res://dev/bot_runs.tscn -- <mode> <words> <runs>
## - mode "scores": plays every word of every day whatever the target, and prints what the bot scores each day.
## - mode "play": plays by the rules, and prints how far runs get.
## - words: how many random words the bot thinks of before picking its best one (15 = weak, 50 = decent, 200 = strong).

const LONGEST_WORD := 9 # people rarely think of longer ones
const LETTERS_TO_TRY := "ESARTINOLD"
const JUDGE_WORDS := 60 # words used to judge where an upgrade is best

var _vocabulary: PackedStringArray = []
var _mode := "play"
var _words := 50
var _runs := 20


func _ready() -> void:
	GameState.autosave = false
	var args := OS.get_cmdline_user_args()
	if args.size() > 0: _mode = args[0]
	if args.size() > 1: _words = int(args[1])
	if args.size() > 2: _runs = int(args[2])
	for word in ValidWords.all():
		if word.length() <= LONGEST_WORD:
			_vocabulary.append(word.to_upper())
	if _mode == "scores":
		_print_scores()
	else:
		_print_play()
	get_tree().quit()


# --- [ REPORTS ] ---
func _print_scores() -> void:
	var by_day: Array[Array] = []
	for i in GameState.TARGETS.size():
		by_day.append([])
	for r in _runs:
		GameState.reset_game(false)
		for i in GameState.TARGETS.size():
			GameState.run.required_score = 1 << 60
			while GameState.run.words_remaining > 0 and _play_best_word():
				pass
			by_day[i].append(GameState.run.score)
			GameState.run.words_remaining = 1 # about what a decent day leaves over
			_after_day()
	for i in by_day.size():
		by_day[i].sort()
		var scores: Array = by_day[i]
		print("day %2d  p10 %7d  p25 %7d  p50 %7d  p75 %7d" % [i + 1, scores[int(scores.size() * 0.1)],
			scores[scores.size() / 4], scores[scores.size() / 2], scores[scores.size() * 3 / 4]])

func _print_play() -> void:
	var lost_on: Dictionary[int, int] = {}
	var lost_to: Dictionary[String, int] = {}
	var wins := 0
	var trinkets := 0
	var words_left := 0
	var days := 0
	for r in _runs:
		GameState.reset_game(false)
		for i in GameState.TARGETS.size():
			while GameState.day_result() == GameState.DayResult.ONGOING and _play_best_word():
				pass
			if GameState.day_result() != GameState.DayResult.PASSED:
				lost_on[i + 1] = lost_on.get(i + 1, 0) + 1
				lost_to[GameState.run.boss] = lost_to.get(GameState.run.boss, 0) + 1
				break
			words_left += GameState.run.words_remaining
			days += 1
			if GameState.is_run_won():
				wins += 1
				trinkets += GameState.run.trinkets.size()
				break
			_after_day()
	lost_on.sort()
	print("words %d: won %d of %d, words to spare %.1f, trinkets in a win %.1f, lost on day %s, to %s" % [_words, wins, _runs,
		float(words_left) / maxi(days, 1), float(trinkets) / maxi(wins, 1), lost_on, lost_to])


# --- [ PLAYING ] ---
## False if the bot can't think of a word that's allowed.
func _play_best_word() -> bool:
	var best := _best_of(_words)
	while best.is_empty() and GameState.run.shuffles > 0:
		GameState.shuffle_lights()
		best = _best_of(_words)
	if best.is_empty():
		best = _best_of(2000)
		if best.is_empty(): return false
	GameState.play_word(best)
	return true

func _best_of(count: int) -> Array[KeyData]:
	var best: Array[KeyData] = []
	var best_points := -1.0
	for i in count:
		var word := _vocabulary[randi() % _vocabulary.size()]
		if GameState.run.missing and word.contains(GameState.run.missing): continue
		if GameState.check_word(word) != GameState.WordCheck.VALID: continue
		var keys := _keys_for(word)
		var points := GameState.project(keys).points
		if points > best_points:
			best_points = points
			best = keys
	return best

func _keys_for(word: String) -> Array[KeyData]:
	var keys: Array[KeyData] = []
	for letter in word:
		keys.append(KeyboardModel.get_letter(letter))
	return keys


# --- [ BUILDING ] ---
func _after_day() -> void:
	GameState.pay_day()
	if GameState.is_boss_day():
		_shop()
	else:
		_place_best(GameState.roll_upgrades(GameState.DAILY_KEYCAPS))
	GameState.start_next_day()

## Buys trinkets first, then keycaps with what's left.
func _shop() -> void:
	for trinket in GameState.roll_trinkets(GameState.SHOP_TRINKETS):
		if GameState.spend(trinket.get_price()):
			GameState.run.trinkets.append(trinket.get_id())
	for upgrade in GameState.roll_upgrades(GameState.SHOP_KEYCAPS):
		if GameState.spend(upgrade.get_price()):
			_place_best([upgrade])

## Try each upgrade on the common letters and keep the best combination, judged on random words.
func _place_best(offers: Array[Upgrade]) -> void:
	var sample: Array[Array] = []
	for i in JUDGE_WORDS:
		sample.append(_keys_for(_vocabulary[randi() % _vocabulary.size()]))
	var best_upgrade: Upgrade = null
	var best_key: KeyData = null
	var best_score := -1.0
	for upgrade in offers:
		for letter in LETTERS_TO_TRY:
			var key := KeyboardModel.get_letter(letter)
			if not upgrade.can_apply(key): continue # like the player, who can't waste a keycap
			var old_value := key.value
			var old_upgrade := key.upgrade
			upgrade.apply(key)
			if upgrade is Sprout: key.value += 6 # judge it by what it grows into
			var score := _judge(sample)
			key.value = old_value
			key.upgrade = old_upgrade
			if score > best_score:
				best_score = score
				best_upgrade = upgrade
				best_key = key
	best_upgrade.apply(best_key)

## The average of the best sixth of `sample`: a player picks words that suit the board.
func _judge(sample: Array[Array]) -> float:
	var points: Array[float] = []
	for keys: Array[KeyData] in sample:
		points.append(GameState.project(keys).points)
	points.sort()
	var total := 0.0
	for i in range(points.size() * 5 / 6, points.size()):
		total += points[i]
	return total
