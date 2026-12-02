@tool
extends VBoxContainer

const MODEL := "qwen2.5-coder:14b"
const OLLAMA_URL := "http://127.0.0.1:11434/api/chat"  # not "localhost": Godot tries IPv6 first and stalls 30s, Ollama is IPv4-only
const PLAN_PATH := "res://GUIDE_PLAN.md"
const DELAY := 2.5
const ICONS := {
	"on_track": "✅ On track", "heads_up": "⚠️ Heads-up", "wrong_direction": "❌ Wrong direction",
	"step_done": "🎉 Step complete — press Step done to move on", "idle": "💤 Idle", "checking": "⏳ Checking…",
}
const SYSTEM_PROMPT := """You are a code reviewer coaching a student writing GDScript (Godot 4) in real time.
You get the plan, the current step, and the script. The line the student is editing ends with "# <-- caret".
1. In "analysis": read the function around the caret line by line and say what it will actually do when run. Note real bugs: code made unreachable by an early return, wrong order, wrong variable, missing await, logic that contradicts the step or plan. Then say whether the current step is done.
2. Pick "status" from your analysis:
- wrong_direction: the analysis found a real bug. "message" names it (line, function, or variable) and why it breaks things.
- step_done: EVERY part of the current step is in the code (check each call/value it names, one by one) and there are no bugs.
- on_track: no bugs, step not finished. "message" gives the next concrete move.
GODOT ERRORS/WARNINGS is the editor's own parser output and is always right: any error there means wrong_direction (explain it simply), unless it is only on the half-typed caret line. Mention a warning only if it matters for the step.
Ignore a half-typed caret line. Never write code in "message"; naming functions or variables is fine, in `backticks`. Max 2 short sentences."""
const CHAT_PROMPT := """You are a friendly coding tutor helping a student build a Godot 4 game in GDScript.
Answer their questions clearly and briefly. Explain concepts and point to the right functions, nodes, signals, and docs.
The student writes their own game code: don't write their solution for them. A tiny generic example of an API call is fine when it helps.
Below is their current plan and the script they have open, for context."""
const FORMAT := {
	"type": "object",
	"properties": {
		"analysis": {"type": "string"},  # first, so the model reasons before it picks a status
		"status": {"type": "string", "enum": ["on_track", "wrong_direction", "step_done"]},
		"message": {"type": "string"},
	},
	"required": ["analysis", "status", "message"],
}

var status_label := Label.new()
var message_label := RichTextLabel.new()
var step_label := RichTextLabel.new()
var file_label := Label.new()
var backticks := RegEx.create_from_string("`([^`]+)`")
var file_re := RegEx.create_from_string("[\\w/]+\\.(gd|tscn)")
var error_re := RegEx.create_from_string("Line \\d+:.*")
var done_btn := Button.new()
var auto_toggle := CheckBox.new()
var timer := Timer.new()
var http := HTTPRequest.new()
var chat_http := HTTPRequest.new()  # separate so chat and auto-checks don't block each other
var chat_scroll := ScrollContainer.new()
var chat_log := VBoxContainer.new()  # one child per message
var chat_input := LineEdit.new()
var chat_history: Array = []  # user/assistant messages; system context is rebuilt each send
var chat_busy := false

var plan_lines := PackedStringArray()
var step_index := -1  # line index of the first "- [ ]" in plan_lines
var script_path := ""
var code_edit: CodeEdit
var last_hash := 0
var busy := false
var ollama_down := false  # stops auto-checks until "Check now" succeeds, so we don't spam


func _ready() -> void:
	var model_label := Label.new()
	model_label.text = "Model: " + MODEL
	model_label.modulate = Color(1, 1, 1, 0.6)
	add_child(model_label)
	for l in [message_label, step_label]:
		l.bbcode_enabled = true
		l.fit_content = true
		l.selection_enabled = true
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	step_label.modulate = Color(1, 1, 1, 0.7)
	for c in [status_label, message_label, HSeparator.new(), file_label, step_label]:
		add_child(c)

	var row := HBoxContainer.new()
	var check_btn := Button.new()
	check_btn.text = "Check now"
	check_btn.pressed.connect(_check_now)
	done_btn.text = "Step done ✓"
	done_btn.pressed.connect(_mark_step_done)
	var back_btn := Button.new()
	back_btn.text = "← Back"
	back_btn.pressed.connect(_go_back)
	var reload_btn := Button.new()
	reload_btn.text = "Reload plan"
	reload_btn.pressed.connect(load_plan)
	for b in [back_btn, check_btn, done_btn, reload_btn]:
		row.add_child(b)
	add_child(row)

	auto_toggle.text = "Auto-check"
	auto_toggle.button_pressed = true
	add_child(auto_toggle)

	timer.one_shot = true
	timer.wait_time = DELAY
	timer.timeout.connect(func(): _check(false))
	add_child(timer)
	http.timeout = 90  # first call can be slow while Ollama loads the model
	http.request_completed.connect(_on_response)
	add_child(http)

	add_child(HSeparator.new())
	chat_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	chat_scroll.custom_minimum_size.y = 150
	chat_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	chat_log.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	chat_log.add_theme_constant_override("separation", 12)
	var pad := MarginContainer.new()
	pad.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	for side in ["left", "right", "top", "bottom"]:
		pad.add_theme_constant_override("margin_" + side, 10)
	pad.add_child(chat_log)
	chat_scroll.add_child(pad)
	add_child(chat_scroll)
	var chat_row := HBoxContainer.new()
	chat_input.placeholder_text = "Ask anything…"
	chat_input.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	chat_input.keep_editing_on_text_submit = true  # stay in the box after Enter
	chat_input.text_submitted.connect(func(_t): _send_chat())
	var send_btn := Button.new()
	send_btn.text = "Send"
	send_btn.pressed.connect(_send_chat)
	chat_row.add_child(chat_input)
	chat_row.add_child(send_btn)
	var clear_btn := Button.new()
	clear_btn.text = "Clear"
	clear_btn.pressed.connect(_clear_chat)
	chat_row.add_child(clear_btn)
	add_child(chat_row)
	chat_http.timeout = 180
	chat_http.request_completed.connect(_on_chat_response)
	add_child(chat_http)

	_set_status("idle", "Start typing — I'll check when you pause.")
	_warm_up()
	load_plan()


func watch(script: Script, editor: CodeEdit) -> void:
	script_path = script.resource_path if script else ""
	code_edit = editor
	last_hash = 0
	_update_file_label()


func on_text_changed() -> void:
	timer.start()


func load_plan() -> void:
	done_btn.modulate = Color.WHITE
	step_index = -1
	plan_lines = PackedStringArray()
	if not FileAccess.file_exists(PLAN_PATH):
		step_label.text = "No %s found." % PLAN_PATH
		return
	plan_lines = FileAccess.get_file_as_string(PLAN_PATH).split("\n")
	for i in plan_lines.size():
		if plan_lines[i].strip_edges().begins_with("- [ ]"):
			step_index = i
			break
	var shown := "Current step: " + (_step_text() if step_index >= 0 else "all done 🎉")
	# Indented "- " lines under the step are its hints.
	for i in range(step_index + 1, plan_lines.size() if step_index >= 0 else 0):
		var l := plan_lines[i]
		if not (l.begins_with(" ") or l.begins_with("\t")) or l.strip_edges().is_empty():
			break
		shown += "\n  • " + l.strip_edges().trim_prefix("- ")
	step_label.text = _md(shown)
	last_hash = 0
	_update_file_label()


func _step_text() -> String:
	return plan_lines[step_index].strip_edges().trim_prefix("- [ ]").strip_edges()


# Plain text -> BBCode, with `backticks` shown as code.
func _md(text: String) -> String:
	return backticks.sub(text.replace("[", "[lb]"), "[code][color=#9cdcfe]$1[/color][/code]", true)


# The step's file is the nearest path at or above the step ("In the same spot" reuses the last one).
func _update_file_label() -> void:
	var file := ""
	for i in range(step_index, -1, -1):
		var m := file_re.search(plan_lines[i])
		if m:
			file = m.get_string()
			break
	file_label.visible = file != ""
	var wrong := script_path != "" and not script_path.ends_with(file)
	file_label.text = "File: " + file + ("   (you have %s open)" % script_path.get_file() if wrong else "")
	file_label.modulate = Color(1, 0.7, 0.3) if wrong else Color(1, 1, 1, 0.7)


func _mark_step_done() -> void:
	if step_index >= 0:
		_save_line(step_index, "- [ ]", "- [x]")


# Un-tick the last finished step before the current one.
func _go_back() -> void:
	var end := step_index if step_index >= 0 else plan_lines.size()
	for i in range(end - 1, -1, -1):
		if plan_lines[i].strip_edges().begins_with("- [x]"):
			_save_line(i, "- [x]", "- [ ]")
			_set_status("idle", "Went back a step.")
			return


func _save_line(i: int, from: String, to: String) -> void:
	plan_lines[i] = plan_lines[i].replace(from, to)
	var f := FileAccess.open(PLAN_PATH, FileAccess.WRITE)
	if f == null:
		_set_status("heads_up", "Couldn't write %s." % PLAN_PATH)
		return
	f.store_string("\n".join(plan_lines))
	f.close()
	load_plan()


func _check_now() -> void:
	ollama_down = false
	_check(true)


func _check(forced: bool) -> void:
	if busy or not is_instance_valid(code_edit) or step_index < 0:
		return
	if not forced and (not auto_toggle.button_pressed or ollama_down):
		return
	var code := code_edit.text
	var h := (code + _step_text()).hash()
	if h == last_hash and not forced:
		return
	last_hash = h

	var body := {
		"model": MODEL,
		"stream": false,
		"keep_alive": "30m",  # default 5m unload makes the next check wait ~45s for a reload
		"format": FORMAT,
		"options": {"temperature": 0.2, "num_ctx": 16384},  # Ollama's default window cuts off plan + script
		"messages": [
			{"role": "system", "content": SYSTEM_PROMPT},
			{"role": "user", "content": _build_context(code)},
		],
	}
	var err := http.request(OLLAMA_URL, ["Content-Type: application/json"], HTTPClient.METHOD_POST, JSON.stringify(body))
	if err != OK:
		_offline()
		return
	busy = true
	status_label.text = ICONS["checking"]  # keep the last message showing meanwhile


func _build_context(code: String) -> String:
	var lines := code.split("\n")
	var caret := code_edit.get_caret_line()
	lines[caret] += "  # <-- caret"
	var shown := "\n".join(lines)
	if lines.size() > 300:
		var from := clampi(caret - 75, 0, lines.size())
		var to := mini(from + 150, lines.size())
		var sigs := PackedStringArray()
		for l in lines:
			if l.begins_with("func ") or l.begins_with("static func "):
				sigs.append(l)
		shown = "Function signatures:\n%s\n\nLines %d-%d (around the caret):\n%s" % [
			"\n".join(sigs), from + 1, to, "\n".join(lines.slice(from, to))]
	var problems := _godot_problems()
	return "PLAN:\n%s\n\nCURRENT STEP (line %d of plan): %s\n\nSCRIPT: %s\n```gdscript\n%s\n```\n\nGODOT ERRORS/WARNINGS:\n%s" % [
		"\n".join(plan_lines), step_index + 1, _step_text(), script_path, shown, problems if problems else "none"]


# shortcut: reads the script editor's own error/warning panels (no public API for them); if a Godot update renames them this returns "" and checks fall back to the model alone.
func _godot_problems() -> String:
	var ed := EditorInterface.get_script_editor().get_current_editor()
	if not ed:
		return ""
	var out := PackedStringArray()
	for p in ed.find_children("*", "RichTextLabel", true, false):
		var t: String = p.get_parsed_text().strip_edges()
		if t:
			out.append(t)
	return "\n".join(out)


func _on_response(result: int, code: int, _headers: PackedStringArray, body: PackedByteArray) -> void:
	busy = false
	if result != HTTPRequest.RESULT_SUCCESS or code != 200:
		_offline()
		return
	# Ollama wraps the model's JSON string inside message.content.
	var outer = JSON.parse_string(body.get_string_from_utf8())
	var inner = JSON.parse_string(outer.get("message", {}).get("content", "")) if outer is Dictionary else null
	if not (inner is Dictionary and inner.get("status") in FORMAT["properties"]["status"]["enum"] and inner.get("message") is String):
		_set_status("heads_up", "Model gave a bad answer — try Check now.")
		return
	ollama_down = false
	print("Guide analysis: ", inner.get("analysis", ""))  # see why it picked this status
	# Never advance past a real Godot error ("Line N: ..."; warnings read "Line N (CODE): ...").
	var err := error_re.search(_godot_problems())
	if err and inner.status == "step_done":
		inner.status = "wrong_direction"
		inner.message = "Godot error — " + err.get_string()
	_set_status(inner.status, inner.message)
	done_btn.modulate = Color(0.5, 1, 0.5) if inner.status == "step_done" else Color.WHITE


func _send_chat() -> void:
	var q := chat_input.text.strip_edges()
	if q.is_empty() or chat_busy:
		return
	chat_input.clear()
	chat_input.edit()  # keep the cursor here after clicking Send too
	_chat_line("You", q)
	chat_history.append({"role": "user", "content": q})
	var ctx := _build_context(code_edit.text) if is_instance_valid(code_edit) and step_index >= 0 else "PLAN:\n" + "\n".join(plan_lines)
	var body := {
		"model": MODEL,
		"stream": false,
		"keep_alive": "30m",  # default 5m unload makes the next check wait ~45s for a reload
		"options": {"num_ctx": 16384},  # chat history + script outgrow Ollama's default window
		"messages": [{"role": "system", "content": CHAT_PROMPT + "\n\n" + ctx}] + chat_history,
	}
	if chat_http.request(OLLAMA_URL, ["Content-Type: application/json"], HTTPClient.METHOD_POST, JSON.stringify(body)) != OK:
		_chat_line("Guide", "Can't reach Ollama — is it running?")
		chat_history.pop_back()
		return
	chat_busy = true
	chat_input.placeholder_text = "Thinking…"


func _on_chat_response(result: int, code: int, _headers: PackedStringArray, body: PackedByteArray) -> void:
	chat_busy = false
	chat_input.placeholder_text = "Ask anything…"
	if chat_history.is_empty():
		return  # chat was cleared while this reply was on its way
	var data = JSON.parse_string(body.get_string_from_utf8()) if result == HTTPRequest.RESULT_SUCCESS and code == 200 else null
	var reply = data.get("message", {}).get("content") if data is Dictionary else null
	if not (reply is String):
		_chat_line("Guide", "Can't reach Ollama — is it running? (HTTP %d)" % code)
		chat_history.pop_back()  # drop the unanswered question so history stays user/assistant pairs
		return
	chat_history.append({"role": "assistant", "content": reply})
	_chat_line("Guide", reply)


func _chat_line(who: String, text: String) -> void:
	if who == "You":
		var label := _text_label("", text)
		label.add_theme_constant_override("paragraph_separation", 0)  # this padded the bottom and made bubbles tall
		var bubble := _bubble()
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		bubble.add_child(label)
		bubble.size_flags_horizontal = Control.SIZE_SHRINK_END  # hug the right edge
		# Short messages: no wrapping, so the bubble is only as wide as the text.
		# Long ones: wrap, capped at the chat width minus a left indent.
		var font := get_theme_font("normal_font", "RichTextLabel")
		var text_w := font.get_multiline_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, get_theme_font_size("normal_font_size", "RichTextLabel")).x
		var max_w := chat_log.size.x - 60
		if max_w > 0 and text_w > max_w:
			label.custom_minimum_size.x = max_w
		else:
			label.autowrap_mode = TextServer.AUTOWRAP_OFF
		chat_log.add_child(bubble)
	else:
		# Replies: a subtle bubble on the left, leaving a gap on the right.
		var bubble := _bubble()
		var body := VBoxContainer.new()
		body.add_theme_constant_override("separation", 8)
		bubble.add_child(body)
		var indent := MarginContainer.new()
		indent.add_theme_constant_override("margin_right", 40)
		indent.add_child(bubble)
		chat_log.add_child(indent)
		# Odd parts sit between ``` fences, so they're code.
		var parts := text.split("```")
		for i in parts.size():
			if i % 2 == 1:
				body.add_child(_code_box(parts[i]))
			elif i == 0 or not parts[i].strip_edges().is_empty():
				var label := _text_label(who + ": " if i == 0 else "", parts[i].strip_edges())
				body.add_child(label)
	await get_tree().process_frame  # wait for layout so the scrollbar knows the new height
	chat_scroll.scroll_vertical = int(chat_scroll.get_v_scroll_bar().max_value)


func _text_label(bold_prefix: String, text: String) -> RichTextLabel:
	var label := RichTextLabel.new()
	label.fit_content = true
	label.selection_enabled = true
	label.context_menu_enabled = true
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	# Editor theme gives RichTextLabel its own gray box; clear it so only the bubble shows.
	label.add_theme_stylebox_override("normal", StyleBoxEmpty.new())
	label.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	label.add_theme_constant_override("line_separation", 4)
	label.add_theme_constant_override("paragraph_separation", 4)
	if bold_prefix:
		label.push_bold()
		label.push_color(Color(0.55, 0.75, 1.0))
		label.add_text(bold_prefix)
		label.pop_all()
	label.add_text(text)  # add_text, not append_text: model output may contain [brackets]
	return label


func _bubble() -> PanelContainer:  # plain holder now (no background), kept for sizing/alignment
	var bubble := PanelContainer.new()
	bubble.add_theme_stylebox_override("panel", StyleBoxEmpty.new())
	return bubble


func _code_box(fenced: String) -> CodeEdit:
	var nl := fenced.find("\n")
	var box := CodeEdit.new()
	box.text = fenced.substr(nl + 1).strip_edges(false, true)  # drop the "gdscript" language tag line
	box.editable = false
	box.add_theme_color_override("font_readonly_color", get_theme_color("font_color", "CodeEdit"))  # read-only text is dimmed by default
	box.scroll_fit_content_height = true
	box.syntax_highlighter = GDScriptSyntaxHighlighter.new()  # uses your editor's script colors
	box.add_theme_font_override("font", get_theme_font("source", "EditorFonts"))
	box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return box


func _clear_chat() -> void:
	chat_history.clear()
	for c in chat_log.get_children():
		c.queue_free()


func _offline() -> void:
	busy = false
	ollama_down = true
	_set_status("idle", "Can't reach Ollama — is it running? (Check now to retry)")


func _set_status(status: String, msg: String) -> void:
	status_label.text = ICONS[status]
	message_label.text = _md(msg)


# Load the model now, so the first check doesn't sit on "Checking…" while it loads.
func _warm_up() -> void:
	var r := HTTPRequest.new()
	add_child(r)
	r.request_completed.connect(func(_a, _b, _c, _d): r.queue_free())
	r.request(OLLAMA_URL, ["Content-Type: application/json"], HTTPClient.METHOD_POST, JSON.stringify({"model": MODEL, "keep_alive": "30m"}))
