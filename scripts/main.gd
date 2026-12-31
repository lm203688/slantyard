extends Control
## Compile Errors: The Slant Yard (Book 16) - a calm diagonal-brace logic puzzle.
## Screens: coach, title, manual, bay index, game (campaign or daily),
## press notes, note detail, settings. All artwork is drawn in code and all
## audio is synthesized at runtime.

const E = preload("res://scripts/engine.gd")
const LEVELS_PATH := "res://data/levels.json"
const SAVE_PATH := "user://slant_yard_save.json"
const COACH_RULE := "Tap a square to cycle /, \\, empty. Every number counts braces; unnumbered joints take 0 or 2; no loops."
const NOTE_FLOORS := [1, 12, 26, 40, 54, 68, 80, 90]
const ROMANS := ["I", "II", "III", "IV", "V", "VI"]

const BG := Color("101a17")
const BG2 := Color("16231d")
const PANEL := Color("182620")
const PANEL_HI := Color("22352c")
const LINE := Color("456052")
const INK := Color("13201b")
const INK_SOFT := Color("33453b")
const PAPER := Color("efe8d5")
const PAPER_HI := Color("f8f1df")
const PAPER_LINE := Color("b6aa8e")
const CHALK := Color("f0ead8")
const CHALK_HI := Color("fff8e8")
const MINT := Color("8fd6b4")
const CORAL := Color("f0a48c")
const BRASS := Color("d8b36a")
const BRASS_DK := Color("684d2b")
const RED_INK := Color("96313a")
const SUCCESS := Color("9be3c0")
const WARNING := Color("ffc0ac")
const TEXT := Color("f2ecdb")
const MUTED := Color("c6d3c8")
const DIM := Color("a3b6a8")
const CELL_A := Color("142a22")
const CELL_B := Color("183127")
const CELL_SET := Color("1d3a2f")

var data: Dictionary = {}
var notes: Array = []
var chapters: Array = []
var levels: Array = []
var daily: Array = []
var daily_by_key: Dictionary = {}

var font_display: Font
var font_bold: Font
var font_body: Font
var font_mono: Font

var screen := "title"
var level_index := 0
var level: Dictionary = {}
var chapter_view := 0
var is_daily := false
var daily_date := ""
var cells: Array = []
var taps_used := 0
var history: Array = []
var solved := false
var failed := false
var run_rating := ""
var stored_rating := ""
var message := ""
var message_kind := "hint"
var hint_idx := -1
var notes_page := 0
var note_detail := -1
var manual_from := "title"
var progress: Dictionary = {}
var today_override := ""
var buttons: Dictionary = {}
var cell_hits: Array = []
var tap_pulse_t := 0.0
var tap_pulse_idx := -1
var solved_pulse_t := 0.0
var reset_armed_t := 0.0
var clock_t := 0.0

var audio_player: AudioStreamPlayer
var streams: Dictionary = {}


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	_load_fonts()
	_load_levels()
	_load_save()
	_setup_audio()
	resized.connect(queue_redraw)
	set_process(true)
	if not bool(progress.get("coach_seen", false)):
		_go_coach()
	else:
		_go_title()


func _load_fonts() -> void:
	font_display = ThemeDB.fallback_font
	font_bold = ThemeDB.fallback_font
	font_body = ThemeDB.fallback_font
	font_mono = ThemeDB.fallback_font
	var a = load("res://assets/fonts/Lato-Black.ttf")
	if a is Font:
		font_display = a
	var b = load("res://assets/fonts/Lato-Bold.ttf")
	if b is Font:
		font_bold = b
	var c = load("res://assets/fonts/Lato-Regular.ttf")
	if c is Font:
		font_body = c
	var d = load("res://assets/fonts/ShareTechMono-Regular.ttf")
	if d is Font:
		font_mono = d


func _load_levels() -> void:
	var f: FileAccess = FileAccess.open(LEVELS_PATH, FileAccess.READ)
	if f == null:
		push_error("levels.json missing")
		return
	var parsed = JSON.parse_string(f.get_as_text())
	if typeof(parsed) == TYPE_DICTIONARY:
		data = parsed
		notes = data.get("notes", [])
		chapters = data.get("chapters", [])
		levels = data.get("floors", [])
		daily = data.get("daily", [])
		for d in daily:
			var dd: Dictionary = d
			daily_by_key[str(dd.get("date", ""))] = dd


func _normalize_progress() -> void:
	if typeof(progress) != TYPE_DICTIONARY:
		progress = {}
	for k in ["solved", "ratings", "daily", "seen"]:
		if typeof(progress.get(k)) != TYPE_DICTIONARY:
			progress[k] = {}
	var st = progress.get("settings")
	if typeof(st) != TYPE_DICTIONARY:
		st = {}
		progress["settings"] = st
	var std: Dictionary = st
	if typeof(std.get("sound")) != TYPE_BOOL:
		std["sound"] = true
	if typeof(progress.get("current")) != TYPE_FLOAT and typeof(progress.get("current")) != TYPE_INT:
		progress["current"] = 0
	if typeof(progress.get("coach_seen")) != TYPE_BOOL:
		progress["coach_seen"] = false


func _load_save() -> void:
	if FileAccess.file_exists(SAVE_PATH):
		var f: FileAccess = FileAccess.open(SAVE_PATH, FileAccess.READ)
		if f != null:
			var parsed = JSON.parse_string(f.get_as_text())
			if typeof(parsed) == TYPE_DICTIONARY:
				progress = parsed
	_normalize_progress()


func _write_save() -> void:
	_normalize_progress()
	var f: FileAccess = FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if f != null:
		f.store_string(JSON.stringify(progress))


func _sound_on() -> bool:
	var st: Dictionary = progress.get("settings", {})
	return bool(st.get("sound", true))


func _setup_audio() -> void:
	audio_player = AudioStreamPlayer.new()
	audio_player.name = "YardTones"
	add_child(audio_player)
	streams["click"] = _make_wav([220.0, 277.18], 0.03, 0.16, "soft")
	streams["turn"] = _make_wav([293.66, 369.99], 0.06, 0.20, "reed")
	streams["success"] = _make_wav([293.66, 369.99, 440.0, 587.33, 739.99], 0.08, 0.22, "bell")
	streams["alarm"] = _make_wav([130.81, 98.0], 0.12, 0.22, "soft")


func _make_wav(freqs: Array, step: float, vol: float, timbre: String = "soft") -> AudioStreamWAV:
	var rate := 22050
	var total := int(float(freqs.size()) * step * rate)
	var bytes: PackedByteArray = PackedByteArray()
	bytes.resize(total * 2)
	for i in range(total):
		var t: float = float(i) / float(rate)
		var idx: int = min(int(t / step), freqs.size() - 1)
		var f: float = float(freqs[idx])
		var local: float = fmod(t, step) / step
		var env: float = (1.0 - local) * 0.8 + 0.06
		var s: float = sin(TAU * f * t)
		if timbre == "bell":
			s = s * 0.70 + sin(TAU * f * 2.0 * t) * 0.20 + sin(TAU * f * 3.0 * t) * 0.08
		elif timbre == "reed":
			s = s * 0.80 + sin(TAU * f * 2.0 * t) * 0.16
		else:
			s = s * 0.86 + sin(TAU * f * 2.0 * t) * 0.09
		var v: int = int(clamp(s * vol * env, -1.0, 1.0) * 32767.0)
		bytes.encode_s16(i * 2, v)
	var wav: AudioStreamWAV = AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = rate
	wav.stereo = false
	wav.data = bytes
	return wav


func _play(kind: String) -> void:
	if not _sound_on() or audio_player == null:
		return
	var s = streams.get(kind)
	if s is AudioStreamWAV:
		audio_player.stream = s
		audio_player.play()


func _today() -> String:
	if today_override != "":
		return today_override
	var d: Dictionary = Time.get_date_dict_from_system()
	return "%04d-%02d-%02d" % [int(d["year"]), int(d["month"]), int(d["day"])]


func _today_pretty() -> String:
	return _pretty_date(daily_date if is_daily and daily_date != "" else _today())


func _pretty_date(t: String) -> String:
	if t.length() < 10:
		return t
	var months: Array = ["JAN", "FEB", "MAR", "APR", "MAY", "JUN", "JUL", "AUG", "SEP", "OCT", "NOV", "DEC"]
	var mi: int = int(t.substr(5, 2)) - 1
	if mi < 0 or mi > 11:
		mi = 0
	return "%s %s %s" % [t.substr(8, 2), months[mi], t.substr(0, 4)]


func _process(delta: float) -> void:
	clock_t += delta
	tap_pulse_t = maxf(0.0, tap_pulse_t - delta)
	solved_pulse_t = maxf(0.0, solved_pulse_t - delta)
	if reset_armed_t > 0.0:
		reset_armed_t = maxf(0.0, reset_armed_t - delta)
	queue_redraw()


func _go_coach() -> void:
	screen = "coach"
	queue_redraw()


func _go_title() -> void:
	screen = "title"
	message = ""
	queue_redraw()


func _go_manual(from_screen: String = "title") -> void:
	manual_from = from_screen
	screen = "manual"
	message = ""
	queue_redraw()


func _go_ledger(chapter: int = -1) -> void:
	if chapter >= 0:
		chapter_view = clampi(chapter, 0, chapters.size() - 1)
	else:
		var cur: int = clampi(int(level.get("chapter", level_index / 15)), 0, maxi(0, chapters.size() - 1))
		chapter_view = cur
	screen = "ledger"
	message = ""
	queue_redraw()


func _go_notes(page: int = 0) -> void:
	notes_page = clampi(page, 0, 1)
	screen = "notes"
	message = ""
	queue_redraw()


func _go_detail(idx: int) -> void:
	note_detail = idx
	screen = "detail"
	message = ""
	queue_redraw()


func _go_settings() -> void:
	screen = "settings"
	message = ""
	queue_redraw()


func _open_first() -> void:
	progress["coach_seen"] = true
	_write_save()
	var idx: int = E.first_unsolved(levels, progress["solved"])
	_start_level(idx, true)


func _set_fresh() -> void:
	cells = E.start_cells(level)
	taps_used = 0
	history = []
	solved = false
	failed = false
	run_rating = ""
	message = ""
	message_kind = "hint"
	hint_idx = -1
	tap_pulse_t = 0.0
	tap_pulse_idx = -1
	solved_pulse_t = 0.0


func _load_solved_view() -> void:
	cells = E.solution_cells(level)
	history = []
	hint_idx = -1
	var par: int = int(level.get("par", 1))
	if stored_rating == E.RATING_CLEAN:
		taps_used = par
	elif stored_rating == E.RATING_STEADY:
		taps_used = par + 2
	elif stored_rating == E.RATING_LATE:
		taps_used = par + 5
	else:
		taps_used = par
	solved = true
	failed = false
	run_rating = stored_rating
	message = ""
	tap_pulse_t = 0.0
	tap_pulse_idx = -1


func _start_level(idx: int, fresh: bool = false) -> void:
	if idx < 0 or idx >= levels.size():
		return
	level_index = idx
	level = levels[idx]
	is_daily = false
	daily_date = ""
	chapter_view = clampi(int(level.get("chapter", 0)), 0, maxi(0, chapters.size() - 1))
	_set_fresh()
	stored_rating = ""
	if not fresh:
		var key: String = str(level.get("id", "floor_%02d" % (level_index + 1)))
		if bool(progress["solved"].get(key, false)):
			stored_rating = str(progress["ratings"].get(key, ""))
			_load_solved_view()
	if not solved:
		message = "ONE BRACE PER SQUARE. MATCH EVERY JOINT."
		message_kind = "hint"
	progress["current"] = level_index
	screen = "game"
	_play("click")
	queue_redraw()


func _start_daily(fresh: bool = false) -> void:
	var wanted: String = _today()
	if daily_by_key.has(wanted):
		daily_date = wanted
	elif daily.size() > 0:
		var d0: Dictionary = daily[0]
		daily_date = str(d0.get("date", "2027-01-01"))
	else:
		return
	var src: Dictionary = daily_by_key[daily_date]
	level = src.duplicate(true)
	level["name"] = "Daily Bay"
	level["chapter"] = 0
	is_daily = true
	level_index = -1
	stored_rating = ""
	_set_fresh()
	if not fresh and str(progress["daily"].get(daily_date, "")) != "":
		stored_rating = str(progress["daily"].get(daily_date, ""))
		_load_solved_view()
	if not solved:
		message = "TODAY'S BAY. ONE BRACE PER SQUARE."
		message_kind = "hint"
	screen = "game"
	_play("click")
	queue_redraw()


func _toggle_cell(idx: int) -> void:
	if level.is_empty() or solved or failed:
		return
	var n: int = E.grid_size(level)
	if idx < 0 or idx >= n * n:
		return
	var prev_state: int = E.cell_state(cells, idx)
	cells = E.cycle_cell(level, cells, idx)
	history.append({"idx": idx, "prev": prev_state})
	taps_used += 1
	hint_idx = -1
	tap_pulse_t = 0.36
	tap_pulse_idx = idx
	var budget: int = int(level.get("budget", int(level.get("par", 1)) + 10))
	_play("turn")
	if E.is_solved(level, cells):
		_on_solved()
		return
	var r: int = int(idx / n)
	var c: int = idx % n
	var state_word := "SLASH SET"
	if int(cells[idx]) == E.BACK:
		state_word = "BACKSLASH SET"
	elif int(cells[idx]) == E.EMPTY:
		state_word = "CLEARED"
	if taps_used >= budget:
		failed = true
		message = "TAPS SPENT. UNDO A TAP OR RESTART."
		message_kind = "warn"
		_play("alarm")
	else:
		var loops: Array = E.cycle_cells(level, cells)
		var bad_v: Array = E.conflict_vertices(level, cells)
		if bad_v.size() > 0:
			var vid: int = int(bad_v[0])
			var vr: int = int(vid / (n + 1))
			var vc: int = int(vid % (n + 1))
			var kk: int = E.clue_at(level, vr, vc)
			var dd: int = E.vertex_degree(level, cells, vr, vc)
			if dd > (kk if kk >= 0 else 2):
				message = "JOINT ROW %d COL %d OVERFULL." % [vr + 1, vc + 1]
			elif kk >= 0:
				message = "JOINT ROW %d COL %d UNFILLED." % [vr + 1, vc + 1]
			else:
				message = "JOINT ROW %d COL %d LOOSE END." % [vr + 1, vc + 1]
			message_kind = "warn"
		elif loops.size() > 0:
			message = "CLOSED LOOP. UNDO A BRACE."
			message_kind = "warn"
		else:
			message = "ROW %d COL %d: %s." % [r + 1, c + 1, state_word]
			message_kind = "info"
	queue_redraw()


func _on_solved() -> void:
	solved = true
	failed = false
	hint_idx = -1
	var par: int = int(level.get("par", 1))
	var budget: int = int(level.get("budget", par + 10))
	var r: String = E.rating_for(taps_used, par, budget)
	run_rating = r
	if is_daily:
		var old_d: String = str(progress["daily"].get(daily_date, ""))
		if E.rating_rank(r) >= E.rating_rank(old_d):
			progress["daily"][daily_date] = r
			stored_rating = r
		else:
			stored_rating = old_d
	else:
		var key: String = str(level.get("id", "floor_%02d" % (level_index + 1)))
		progress["solved"][key] = true
		var old: String = str(progress["ratings"].get(key, ""))
		if E.rating_rank(r) >= E.rating_rank(old):
			progress["ratings"][key] = r
			stored_rating = r
		else:
			stored_rating = old
		var lid: String = str(level.get("note", ""))
		if lid != "":
			progress["seen"][lid] = true
	_write_save()
	message = "BAY RESTORED."
	message_kind = "success"
	solved_pulse_t = 0.9
	_play("success")
	queue_redraw()


func _undo() -> void:
	if level.is_empty() or solved:
		return
	if history.is_empty():
		message = "NOTHING TO UNDO."
		message_kind = "hint"
		_play("alarm")
		queue_redraw()
		return
	var rec: Dictionary = history.pop_back()
	var idx: int = int(rec.get("idx", -1))
	if idx >= 0 and idx < cells.size():
		cells[idx] = int(rec.get("prev", E.EMPTY))
	taps_used = maxi(0, taps_used - 1)
	failed = false
	run_rating = ""
	hint_idx = -1
	tap_pulse_t = 0.0
	tap_pulse_idx = -1
	message = "LAST TAP UNDONE.  TAPS %d." % taps_used
	message_kind = "hint"
	_play("click")
	queue_redraw()


func _restart() -> void:
	if level.is_empty() or solved:
		return
	_set_fresh()
	message = "BAY OPENING RESTORED.  TAPS 0."
	message_kind = "hint"
	_play("click")
	queue_redraw()


func _hint() -> void:
	if level.is_empty() or solved or failed:
		return
	var idx: int = E.find_hint_index(level, cells)
	if idx < 0:
		message = "EVERY BRACE IS SETTLED."
		message_kind = "hint"
	else:
		hint_idx = idx
		var n: int = E.grid_size(level)
		var target: int = int(E.solution_cells(level)[idx])
		var steps: int = E.taps_to_solution(level, cells, idx)
		var glyph: String = "/" if target == E.SLASH else "\\"
		var times: String = "ONCE" if steps == 1 else "TWICE"
		message = "ROW %d COL %d: TAP %s FOR %s." % [int(idx / n) + 1, idx % n + 1, times, glyph]
		message_kind = "hint"
	_play("click")
	queue_redraw()


func _on_button(id: String) -> void:
	if id == "coach_start" or id == "begin" or id == "manual_start":
		_open_first()
	elif id == "daily":
		_start_daily()
	elif id == "ledger" or id == "to_ledger" or id == "pages":
		_go_ledger()
	elif id == "notes":
		_go_notes(0)
	elif id == "manual":
		_go_manual("title")
	elif id == "manual_game":
		_go_manual("game")
	elif id == "manual_back":
		if manual_from == "game" and not level.is_empty():
			screen = "game"
		else:
			_go_title()
	elif id == "settings":
		_go_settings()
	elif id == "ch_prev" or id == "ledger_prev":
		chapter_view = clampi(chapter_view - 1, 0, chapters.size() - 1)
		_play("click")
	elif id == "ch_next" or id == "ledger_next":
		chapter_view = clampi(chapter_view + 1, 0, chapters.size() - 1)
		_play("click")
	elif id.begins_with("ch:"):
		chapter_view = clampi(int(id.substr(3)), 0, chapters.size() - 1)
		_play("click")
	elif id.begins_with("lvl:"):
		_start_level(int(id.substr(4)))
	elif id.begins_with("cell:"):
		_toggle_cell(int(id.substr(5)))
	elif id == "undo":
		_undo()
	elif id == "restart":
		_restart()
	elif id == "hint":
		_hint()
	elif id == "replay":
		if is_daily:
			_start_daily(true)
		else:
			_start_level(level_index, true)
	elif id == "next":
		if is_daily:
			_go_title()
		elif level_index + 1 < levels.size():
			_start_level(level_index + 1)
		else:
			_go_ledger()
	elif id == "notes_prev":
		notes_page = clampi(notes_page - 1, 0, 1)
		_play("click")
	elif id == "notes_next":
		notes_page = clampi(notes_page + 1, 0, 1)
		_play("click")
	elif id == "notes_back":
		_go_title()
	elif id.begins_with("note:"):
		var ni: int = int(id.substr(5))
		if ni >= 0 and ni < notes.size():
			var nd: Dictionary = notes[ni]
			var lid: String = str(nd.get("id", ""))
			if bool(progress["seen"].get(lid, false)):
				_go_detail(ni)
			else:
				var fl: int = int(NOTE_FLOORS[clampi(ni, 0, NOTE_FLOORS.size() - 1)])
				message = "SEALED. RESTORE BAY %02d TO OPEN." % fl
				message_kind = "warn"
				_play("alarm")
	elif id == "detail_back" or id == "detail_pages":
		_go_notes(notes_page)
	elif id == "back_title" or id == "back_settings" or id == "ledger_back":
		_go_title()
	elif id == "sound":
		progress["settings"]["sound"] = not _sound_on()
		_write_save()
		_play("click")
	elif id == "erase":
		if reset_armed_t > 0.0:
			var keep_sound: bool = _sound_on()
			progress = {"solved": {}, "ratings": {}, "daily": {}, "seen": {}, "settings": {"sound": keep_sound}, "current": 0, "coach_seen": true}
			_write_save()
			reset_armed_t = 0.0
			message = "PROGRESS ERASED."
			_play("click")
		else:
			reset_armed_t = 3.0
			message = "TAP AGAIN WITHIN 3 SECONDS TO ERASE ALL PROGRESS."
			_play("alarm")
	queue_redraw()


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		_pointer_down(event.position)
		accept_event()
	elif event is InputEventScreenTouch and event.pressed:
		_pointer_down(event.position)
		accept_event()


func _pointer_down(pos: Vector2) -> void:
	for id in buttons.keys():
		var r: Rect2 = buttons[id]
		if r.has_point(pos):
			_on_button(str(id))
			return
	for hitv in cell_hits:
		var h: Dictionary = hitv
		var hr: Rect2 = h.get("rect", Rect2())
		if hr.has_point(pos):
			_on_button("cell:%d" % int(h.get("idx", -1)))
			return


func _panel(rect: Rect2, fill: Color = PANEL, border: Color = LINE, border_w: float = 1.0) -> void:
	draw_rect(Rect2(rect.position.x + 2.0, rect.position.y + 3.0, rect.size.x, rect.size.y), Color(0, 0, 0, 0.30), true)
	draw_rect(rect, fill, true)
	draw_rect(rect, border, false, border_w)


func _button(id: String, rect: Rect2, label: String, style: String = "secondary", fsize: int = 10) -> void:
	buttons[id] = rect
	var fill: Color = PANEL_HI
	var border: Color = LINE
	var fg: Color = TEXT
	if style == "primary":
		fill = MINT
		border = CHALK_HI
		fg = INK
	elif style == "secondary":
		fill = PANEL_HI
		border = LINE
		fg = TEXT
	elif style == "ghost":
		fill = PANEL
		border = LINE
		fg = MUTED
	elif style == "danger":
		fill = BRASS_DK
		border = BRASS
		fg = CHALK_HI
	elif style == "tab":
		fill = PANEL
		border = LINE
		fg = MUTED
	draw_rect(Rect2(rect.position.x + 2.0, rect.position.y + 3.0, rect.size.x, rect.size.y), Color(0, 0, 0, 0.28), true)
	draw_rect(rect, fill, true)
	draw_rect(rect, border, false, 1.2)
	draw_string(font_mono, Vector2(rect.position.x, rect.position.y + rect.size.y * 0.5 + float(fsize) * 0.34), label, HORIZONTAL_ALIGNMENT_CENTER, rect.size.x, fsize, fg)


func _draw_bg(w: float, h: float) -> void:
	draw_rect(Rect2(0, 0, w, h), BG, true)
	var step: float = 30.0
	var x: float = 0.0
	while x <= w:
		draw_line(Vector2(x, 0), Vector2(x, h), Color(BG2, 0.85), 1.0)
		x += step
	var y: float = 0.0
	while y <= h:
		draw_line(Vector2(0, y), Vector2(w, y), Color(BG2, 0.85), 1.0)
		y += step
	draw_circle(Vector2(w * 0.5, h * 0.40), minf(w, h) * 0.52, Color(MINT, 0.035))
	# Quiet diagonal braces ghosted into the yard background.
	var ghosts := [[0.08, 0.14, 0.20, 0.06], [0.88, 0.18, 0.96, 0.06], [0.12, 0.80, 0.04, 0.72], [0.90, 0.72, 0.82, 0.62]]
	for g in ghosts:
		draw_line(Vector2(w * float(g[0]), h * float(g[1])), Vector2(w * float(g[2]), h * float(g[3])), Color(BRASS, 0.20), 1.4)


func _wrap_lines(text: String, font: Font, fsize: int, max_w: float) -> Array:
	var out: Array = []
	var words: PackedStringArray = text.split(" ")
	var line := ""
	for word in words:
		var trial: String = word if line == "" else line + " " + word
		if font.get_string_size(trial, HORIZONTAL_ALIGNMENT_LEFT, -1, fsize).x > max_w and line != "":
			out.append(line)
			line = word
		else:
			line = trial
	if line != "":
		out.append(line)
	return out


func _draw_wrapped(text: String, pos: Vector2, font: Font, fsize: int, color: Color, max_w: float, line_h: float) -> float:
	var lines: Array = _wrap_lines(text, font, fsize, max_w)
	var y: float = pos.y
	for line in lines:
		draw_string(font, Vector2(pos.x, y), str(line), HORIZONTAL_ALIGNMENT_LEFT, max_w, fsize, color)
		y += line_h
	return y - pos.y


func _draw_header(w: float, title: String, sub: String = "", fsize: int = 21) -> void:
	draw_string(font_display, Vector2(0, 38.0), title, HORIZONTAL_ALIGNMENT_CENTER, w, fsize, MINT)
	if sub != "":
		draw_string(font_mono, Vector2(0, 56.0), sub, HORIZONTAL_ALIGNMENT_CENTER, w, 8, MUTED)


func _rating_short(r: String) -> String:
	if r == E.RATING_CLEAN:
		return "T"
	if r == E.RATING_STEADY:
		return "S"
	if r == E.RATING_LATE:
		return "R"
	return ""


func _draw_brace(rect: Rect2, state: int, alpha: float = 1.0) -> void:
	if state != E.SLASH and state != E.BACK:
		return
	var inset: float = rect.size.x * 0.16
	var a: Vector2
	var b: Vector2
	if state == E.SLASH:
		a = Vector2(rect.position.x + inset, rect.position.y + rect.size.y - inset)
		b = Vector2(rect.position.x + rect.size.x - inset, rect.position.y + inset)
	else:
		a = Vector2(rect.position.x + inset, rect.position.y + inset)
		b = Vector2(rect.position.x + rect.size.x - inset, rect.position.y + rect.size.y - inset)
	var brush: float = maxf(3.2, rect.size.x * 0.095)
	draw_line(a, b, Color(INK, 0.85 * alpha), brush + 2.6, true)
	var col: Color = CHALK if state == E.SLASH else MINT
	draw_line(a, b, Color(col, alpha), brush, true)
	var tip: float = brush * 0.42
	draw_circle(a, tip, Color(col, alpha))
	draw_circle(b, tip, Color(col, alpha))


func _draw_mini_bay(x: float, y: float, s: float) -> void:
	draw_rect(Rect2(x + 2.0, y + 3.0, s, s), Color(0, 0, 0, 0.32), true)
	draw_rect(Rect2(x, y, s, s), PANEL, true)
	draw_rect(Rect2(x, y, s, s), LINE, false, 1.2)
	if levels.is_empty():
		return
	var lv: Dictionary = levels[0]
	var n: int = E.grid_size(lv)
	var sol: Array = E.solution_cells(lv)
	var pad: float = s * 0.075
	var cell: float = (s - pad * 2.0) / float(n)
	for r in range(n):
		for c in range(n):
			var rr := Rect2(x + pad + float(c) * cell, y + pad + float(r) * cell, cell, cell)
			draw_rect(rr, CELL_A if (r + c) % 2 == 0 else CELL_B, true)
			draw_rect(rr, Color(LINE, 0.28), false, 0.6)
			_draw_brace(rr, int(sol[r * n + c]))
	var cr: float = maxf(3.2, cell * 0.16)
	var cfs: int = maxi(7, int(cell * 0.30))
	for c in E.clues(lv):
		var vr: int = int(c[0])
		var vc: int = int(c[1])
		var pos := Vector2(x + pad + float(vc) * cell, y + pad + float(vr) * cell)
		draw_circle(pos, cr + 1.0, INK)
		draw_circle(pos, cr, CHALK)
		draw_string(font_bold, Vector2(pos.x - cr, pos.y + float(cfs) * 0.36), str(int(c[2])), HORIZONTAL_ALIGNMENT_CENTER, cr * 2.0, cfs, INK)


func _draw() -> void:
	buttons.clear()
	cell_hits.clear()
	var w: float = size.x
	var h: float = size.y
	if screen == "coach":
		_draw_coach(w, h)
	elif screen == "title":
		_draw_title(w, h)
	elif screen == "manual":
		_draw_manual(w, h)
	elif screen == "ledger":
		_draw_ledger(w, h)
	elif screen == "game":
		_draw_game(w, h)
	elif screen == "notes":
		_draw_notes_screen(w, h)
	elif screen == "detail":
		_draw_detail(w, h)
	elif screen == "settings":
		_draw_settings(w, h)


# ------------------------------------------------------------------ coach
func _draw_coach(w: float, h: float) -> void:
	_draw_bg(w, h)
	var oy: float = maxf(0.0, (h - 640.0) * 0.26)
	var cw: float = minf(332.0, w - 28.0)
	var cx: float = (w - cw) * 0.5
	var cy: float = 42.0 + oy
	var ch: float = 520.0
	_panel(Rect2(cx, cy, cw, ch), PANEL, MINT, 1.6)
	draw_rect(Rect2(cx + 7.0, cy + 7.0, cw - 14.0, ch - 14.0), Color(LINE, 0.9), false, 1.0)
	draw_string(font_mono, Vector2(cx, cy + 30.0), "FIRST VISIT  /  THE SLIPWAY PRESS", HORIZONTAL_ALIGNMENT_CENTER, cw, 8, MINT)
	draw_string(font_display, Vector2(cx, cy + 68.0), "BRACE THE BAYS.", HORIZONTAL_ALIGNMENT_CENTER, cw, 24, TEXT)
	draw_string(font_display, Vector2(cx, cy + 98.0), "ONE JOINT AT A TIME.", HORIZONTAL_ALIGNMENT_CENTER, cw, 21, MINT)
	var ms: float = minf(196.0, cw - 92.0)
	_draw_mini_bay(cx + (cw - ms) * 0.5, cy + 118.0, ms)
	draw_string(font_mono, Vector2(cx, cy + 336.0), "ONE DIAGONAL BRACE IN EVERY SQUARE", HORIZONTAL_ALIGNMENT_CENTER, cw, 8, MUTED)
	_draw_wrapped(COACH_RULE, Vector2(cx + 22.0, cy + 368.0), font_body, 12, TEXT, cw - 44.0, 18.0)
	draw_string(font_body, Vector2(cx, cy + 430.0), "Numbers count braces at a joint. Unnumbered joints take none or two.", HORIZONTAL_ALIGNMENT_CENTER, cw, 8, MUTED)
	draw_string(font_mono, Vector2(cx, cy + 468.0), "UNDO ANY TAP.  NO TIMER.  NO GUESSING.", HORIZONTAL_ALIGNMENT_CENTER, cw, 8, MINT)
	_button("coach_start", Rect2((w - 272.0) * 0.5, cy + ch + 12.0, 272.0, 50.0), "OPEN THE FIRST BAY", "primary", 11)


# ------------------------------------------------------------------ title
func _draw_title_emblem(cx: float, cy: float, s: float) -> void:
	draw_circle(Vector2(cx, cy), 62.0 * s, Color(MINT, 0.06))
	draw_circle(Vector2(cx, cy), 52.0 * s, Color(MINT, 0.07))
	_draw_mini_bay(cx - 56.0 * s, cy - 56.0 * s, 112.0 * s)


func _draw_title(w: float, h: float) -> void:
	_draw_bg(w, h)
	var oy: float = maxf(0.0, (h - 640.0) * 0.30)
	var solved_n: int = E.count_solved(levels, progress["solved"])
	var seen_n: int = E.count_seen_notes(notes, progress["seen"])
	draw_string(font_mono, Vector2(0, 27.0), "COMPILE ERRORS  /  VOLUME II", HORIZONTAL_ALIGNMENT_CENTER, w, 8, BRASS)
	draw_string(font_display, Vector2(0, 96.0), "SLANT", HORIZONTAL_ALIGNMENT_CENTER, w, 48, MINT)
	draw_string(font_display, Vector2(0, 142.0), "YARD", HORIZONTAL_ALIGNMENT_CENTER, w, 50, BRASS)
	draw_line(Vector2(w * 0.34, 155.0), Vector2(w * 0.66, 155.0), BRASS, 1.5)
	draw_circle(Vector2(w * 0.5, 155.0), 3.0, CHALK_HI)
	draw_string(font_mono, Vector2(0, 174.0), "A DIAGONAL BRACE LOGIC PUZZLE", HORIZONTAL_ALIGNMENT_CENTER, w, 8, MUTED)
	_draw_title_emblem(w * 0.5, 234.0 + oy, 0.86)
	var cw: float = minf(304.0, w - 40.0)
	var cx: float = (w - cw) * 0.5
	var cy: float = 300.0 + oy
	_panel(Rect2(cx, cy, cw, 48.0), PANEL, LINE, 1.0)
	draw_line(Vector2(cx + cw * 0.5, cy + 7.0), Vector2(cx + cw * 0.5, cy + 41.0), LINE, 1.0)
	draw_string(font_mono, Vector2(cx, cy + 23.0), "BAYS  %d / 90" % solved_n, HORIZONTAL_ALIGNMENT_CENTER, cw * 0.5, 10, MINT)
	draw_string(font_mono, Vector2(cx + cw * 0.5, cy + 23.0), "NOTES  %d / 8" % seen_n, HORIZONTAL_ALIGNMENT_CENTER, cw * 0.5, 10, MINT)
	draw_string(font_mono, Vector2(cx, cy + 38.0), "YARD FRAMES BRACED", HORIZONTAL_ALIGNMENT_CENTER, cw * 0.5, 6, MUTED)
	draw_string(font_mono, Vector2(cx + cw * 0.5, cy + 38.0), "PRESS NOTES OPENED", HORIZONTAL_ALIGNMENT_CENTER, cw * 0.5, 6, MUTED)
	var bx: float = (w - 276.0) * 0.5
	var by: float = 358.0 + oy
	var done_today: bool = str(progress["daily"].get(daily_date, "")) != ""
	if not done_today and daily_by_key.has(_today()):
		done_today = str(progress["daily"].get(_today(), "")) != ""
	_button("begin", Rect2(bx, by, 276.0, 50.0), "BEGIN THE YARD", "primary", 11)
	_button("daily", Rect2(bx, by + 58.0, 276.0, 48.0), "DAILY BAY" + ("  /  RESTORED" if done_today else ""), "secondary", 10)
	var hw: float = 124.0
	var gap: float = 12.0
	var rx: float = (w - (hw * 2.0 + gap)) * 0.5
	_button("ledger", Rect2(rx, by + 114.0, hw, 46.0), "BAY INDEX", "secondary", 9)
	_button("notes", Rect2(rx + hw + gap, by + 114.0, hw, 46.0), "PRESS NOTES", "secondary", 9)
	_button("manual", Rect2(rx, by + 168.0, hw, 46.0), "HOW TO PLAY", "secondary", 9)
	_button("settings", Rect2(rx + hw + gap, by + 168.0, hw, 46.0), "SETTINGS", "secondary", 9)
	draw_string(font_mono, Vector2(0, minf(h - 14.0, 598.0 + oy)), "OFFLINE  /  NO ADS  /  NO ACCOUNTS  /  NO IAP", HORIZONTAL_ALIGNMENT_CENTER, w, 7, DIM)


# ------------------------------------------------------------------ manual
func _draw_manual(w: float, h: float) -> void:
	_draw_bg(w, h)
	var oy: float = maxf(0.0, (h - 640.0) * 0.25)
	_draw_header(w, "HOW TO READ A SLANT BAY", "FIVE THINGS TO KNOW", 18)
	var cw: float = minf(328.0, w - 32.0)
	var cx: float = (w - cw) * 0.5
	var cy: float = 74.0 + oy
	var ch: float = 456.0
	draw_rect(Rect2(cx + 3.0, cy + 4.0, cw, ch), Color(0, 0, 0, 0.32), true)
	draw_rect(Rect2(cx, cy, cw, ch), PAPER, true)
	draw_rect(Rect2(cx, cy, cw, ch), PAPER_LINE, false, 1.4)
	draw_line(Vector2(cx + 34.0, cy + 10.0), Vector2(cx + 34.0, cy + ch - 10.0), Color(RED_INK, 0.65), 1.0)
	var tx: float = cx + 46.0
	var tw: float = cw - 62.0
	var y: float = cy + 26.0
	var items: Array = [
		["1  ONE BRACE PER SQUARE", "Every square holds one diagonal brace: a rising slash or a falling backslash. Tap a square to cycle slash, backslash, then empty."],
		["2  READ THE JOINTS", "A chalk number at a joint is the exact count of braces that enter it. Unnumbered joints must carry either zero or two braces, never one."],
		["3  NO CLOSED LOOPS", "Braces may meet at joints but may never close into a loop anywhere in the bay."],
		["4  MARK AND UNDO", "UNDO restores the last square and refunds one tap. HINT names one square and how many taps it needs without placing a brace."],
		["5  RATINGS AND LIMITS", "True Brace meets par, Steady is within par + 6, Strained fits the budget. At budget, taps lock until UNDO or RESTART."],
	]
	for it in items:
		var pair: Array = it
		draw_string(font_mono, Vector2(tx, y), str(pair[0]), HORIZONTAL_ALIGNMENT_LEFT, tw, 9, RED_INK)
		y += 16.0
		var used: float = _draw_wrapped(str(pair[1]), Vector2(tx, y), font_body, 10, INK, tw, 13.4)
		y += used + 10.0
	draw_string(font_mono, Vector2(tx, cy + ch - 15.0), "ONE UNIQUE BRACE PLAN PER BAY.  NO TIMER.", HORIZONTAL_ALIGNMENT_LEFT, tw, 7, INK_SOFT)
	_button("manual_back", Rect2(18.0, cy + ch + 12.0, 116.0, 46.0), "BACK", "secondary", 10)
	_button("manual_start", Rect2(w - 190.0, cy + ch + 12.0, 172.0, 46.0), "BEGIN THE YARD", "primary", 9)


# ------------------------------------------------------------------ bay index
func _draw_ledger(w: float, h: float) -> void:
	_draw_bg(w, h)
	var oy: float = maxf(0.0, (h - 640.0) * 0.28)
	var solved_n: int = E.count_solved(levels, progress["solved"])
	_draw_header(w, "BAY INDEX", "%d OF 90 BAYS BRACED  /  SIX FRAMES" % solved_n, 21)
	var gap: float = 7.0
	var tw: float = minf(104.0, (w - 24.0 - gap * 2.0) / 3.0)
	var total_w: float = tw * 3.0 + gap * 2.0
	var tx0: float = (w - total_w) * 0.5
	var ty0: float = 72.0 + oy
	for i in range(6):
		var col: int = i % 3
		var row: int = int(i / 3)
		var selected: bool = i == chapter_view
		var label: String = str(ROMANS[clampi(i, 0, ROMANS.size() - 1)])
		var st: String = "primary" if selected else "tab"
		_button("ch:%d" % i, Rect2(tx0 + float(col) * (tw + gap), ty0 + float(row) * 52.0, tw, 46.0), label, st, 11)
	var chd: Dictionary = chapters[clampi(chapter_view, 0, maxi(0, chapters.size() - 1))]
	var head_y: float = ty0 + 124.0
	draw_string(font_bold, Vector2(0, head_y), str(chd.get("title", "")), HORIZONTAL_ALIGNMENT_CENTER, w, 18, MINT)
	draw_string(font_mono, Vector2(0, head_y + 17.0), "%s  /  15 BAYS" % str(ROMANS[clampi(chapter_view, 0, ROMANS.size() - 1)]), HORIZONTAL_ALIGNMENT_CENTER, w, 8, MUTED)
	var grid_top: float = head_y + 30.0
	var gw: float = minf(100.0, (w - 24.0 - 12.0) / 3.0)
	var gh: float = 44.0
	var gx0: float = (w - (gw * 3.0 + 12.0)) * 0.5
	for slot in range(15):
		var idx: int = chapter_view * 15 + slot
		if idx >= levels.size():
			continue
		var lv: Dictionary = levels[idx]
		var key: String = str(lv.get("id", "floor_%02d" % (idx + 1)))
		var is_s: bool = bool(progress["solved"].get(key, false))
		var rating: String = str(progress["ratings"].get(key, ""))
		var style: String = "primary" if is_s else "secondary"
		var col2: int = slot % 3
		var row2: int = int(slot / 3)
		var x: float = gx0 + float(col2) * (gw + 6.0)
		var y2: float = grid_top + float(row2) * (gh + 6.0)
		_button("lvl:%d" % idx, Rect2(x, y2, gw, gh), "BAY %02d" % (slot + 1), style, 9)
		if is_s:
			var rs: String = _rating_short(rating)
			if rs != "":
				draw_circle(Vector2(x + gw - 12.0, y2 + 22.0), 7.0, INK)
				draw_string(font_mono, Vector2(x + gw - 19.0, y2 + 26.0), rs, HORIZONTAL_ALIGNMENT_CENTER, 14.0, 8, MINT)
	var by: float = maxf(grid_top + 5.0 * 50.0 + 10.0, h - 76.0 - oy)
	by = minf(by, h - 60.0)
	_button("ledger_back", Rect2((w - 328.0) * 0.5, by, 92.0, 46.0), "TITLE", "secondary", 9)
	_button("ledger_prev", Rect2((w - 328.0) * 0.5 + 98.0, by, 112.0, 46.0), "PREV", "secondary", 9)
	_button("ledger_next", Rect2((w - 328.0) * 0.5 + 216.0, by, 112.0, 46.0), "NEXT", "secondary", 9)


# ------------------------------------------------------------------ press notes
func _draw_notes_screen(w: float, h: float) -> void:
	_draw_bg(w, h)
	var oy: float = maxf(0.0, (h - 640.0) * 0.28)
	var seen_n: int = E.count_seen_notes(notes, progress["seen"])
	_draw_header(w, "PRESS NOTES", "%d OF 8 NOTES FILED  /  PAGE %d OF 2" % [seen_n, notes_page + 1], 21)
	var margin: float = 16.0
	var gap: float = 12.0
	var cw: float = (w - margin * 2.0 - gap) * 0.5
	var ch: float = 142.0
	var top: float = 80.0 + oy
	for k in range(4):
		var idx: int = notes_page * 4 + k
		if idx >= notes.size():
			continue
		var nd: Dictionary = notes[idx]
		var lid: String = str(nd.get("id", ""))
		var opened: bool = bool(progress["seen"].get(lid, false))
		var col: int = k % 2
		var row: int = int(k / 2)
		var x: float = margin + float(col) * (cw + gap)
		var y: float = top + float(row) * (ch + gap)
		var style: String = "secondary" if opened else "ghost"
		_button("note:%d" % idx, Rect2(x, y, cw, ch), "", style, 10)
		draw_rect(Rect2(x, y, cw, ch), MINT if opened else LINE, false, 1.0)
		var ecx: float = x + cw * 0.5
		var ecy: float = y + 42.0
		if opened:
			draw_circle(Vector2(ecx, ecy), 18.0, Color(MINT, 0.12))
			draw_line(Vector2(ecx - 9.0, ecy + 8.0), Vector2(ecx + 8.0, ecy - 8.0), CHALK, 3.0, true)
			draw_circle(Vector2(ecx - 9.0, ecy + 8.0), 2.4, CHALK)
			draw_circle(Vector2(ecx + 8.0, ecy - 8.0), 2.4, CHALK)
		else:
			draw_arc(Vector2(ecx, ecy + 3.0), 13.0, 0.0, TAU, 28, DIM, 1.4, true)
			draw_rect(Rect2(ecx - 9.0, ecy + 1.0, 18.0, 14.0), PANEL_HI, true)
			draw_rect(Rect2(ecx - 9.0, ecy + 1.0, 18.0, 14.0), DIM, false, 1.0)
			draw_arc(Vector2(ecx, ecy - 4.0), 6.0, PI, TAU, 16, DIM, 1.4, true)
		draw_string(font_mono, Vector2(x, y + 78.0), str(nd.get("kicker", "NOTE")), HORIZONTAL_ALIGNMENT_CENTER, cw, 7, MINT if opened else DIM)
		if opened:
			var lines: Array = _wrap_lines(str(nd.get("title", "")), font_bold, 11, cw - 18.0)
			for li in range(mini(2, lines.size())):
				draw_string(font_bold, Vector2(x, y + 98.0 + float(li) * 15.0), str(lines[li]), HORIZONTAL_ALIGNMENT_CENTER, cw, 11, TEXT)
			draw_string(font_mono, Vector2(x, y + ch - 12.0), "OPEN", HORIZONTAL_ALIGNMENT_CENTER, cw, 7, CHALK_HI)
		else:
			draw_string(font_bold, Vector2(x, y + 100.0), "SEALED", HORIZONTAL_ALIGNMENT_CENTER, cw, 12, MUTED)
			draw_string(font_mono, Vector2(x, y + ch - 12.0), "RESTORE BAY %02d" % int(NOTE_FLOORS[clampi(idx, 0, NOTE_FLOORS.size() - 1)]), HORIZONTAL_ALIGNMENT_CENTER, cw, 6, DIM)
	if message != "":
		draw_string(font_mono, Vector2(0, top + ch * 2.0 + gap + 24.0), message, HORIZONTAL_ALIGNMENT_CENTER, w, 7, MINT)
	var by: float = maxf(top + ch * 2.0 + gap + 44.0, h - 76.0 - oy)
	by = minf(by, h - 60.0)
	_button("notes_back", Rect2((w - 328.0) * 0.5, by, 92.0, 46.0), "TITLE", "secondary", 9)
	_button("notes_prev", Rect2((w - 328.0) * 0.5 + 98.0, by, 112.0, 46.0), "PREV", "secondary", 9)
	_button("notes_next", Rect2((w - 328.0) * 0.5 + 216.0, by, 112.0, 46.0), "NEXT", "secondary", 9)


func _draw_detail(w: float, h: float) -> void:
	_draw_bg(w, h)
	var nd: Dictionary = notes[clampi(note_detail, 0, notes.size() - 1)]
	var oy: float = maxf(0.0, (h - 640.0) * 0.22)
	draw_string(font_mono, Vector2(0, 24.0 + oy), str(nd.get("kicker", "NOTE")), HORIZONTAL_ALIGNMENT_CENTER, w, 8, MINT)
	draw_string(font_display, Vector2(0, 50.0 + oy), str(nd.get("title", "")), HORIZONTAL_ALIGNMENT_CENTER, w, 20, MINT)
	draw_line(Vector2(w * 0.36, 63.0 + oy), Vector2(w * 0.64, 63.0 + oy), MINT, 1.2)
	var cw: float = minf(328.0, w - 32.0)
	var cx: float = (w - cw) * 0.5
	var cy: float = 78.0 + oy
	var ch: float = 446.0
	draw_rect(Rect2(cx + 3.0, cy + 4.0, cw, ch), Color(0, 0, 0, 0.34), true)
	draw_rect(Rect2(cx, cy, cw, ch), PAPER, true)
	draw_rect(Rect2(cx, cy, cw, ch), PAPER_LINE, false, 1.4)
	draw_line(Vector2(cx + 30.0, cy + 10.0), Vector2(cx + 30.0, cy + ch - 10.0), Color(RED_INK, 0.62), 1.0)
	var tx: float = cx + 44.0
	var tw: float = cw - 62.0
	var ty: float = cy + 30.0
	var paras: PackedStringArray = str(nd.get("body", "")).split("\n\n")
	for para in paras:
		if ty > cy + ch - 24.0:
			break
		ty += _draw_wrapped(str(para), Vector2(tx, ty), font_body, 11, INK, tw, 17.0)
		ty += 10.0
	draw_string(font_mono, Vector2(tx, cy + ch - 14.0), "THE SLANT YARD  /  PRESS NOTES", HORIZONTAL_ALIGNMENT_LEFT, tw, 7, INK_SOFT)
	_button("detail_back", Rect2(18.0, cy + ch + 12.0, 126.0, 46.0), "ALL NOTES", "secondary", 9)
	_button("detail_pages", Rect2(w - 144.0, cy + ch + 12.0, 126.0, 46.0), "RETURN TO NOTES", "primary", 8)


# ------------------------------------------------------------------ settings
func _draw_settings(w: float, h: float) -> void:
	_draw_bg(w, h)
	var oy: float = maxf(0.0, (h - 640.0) * 0.30)
	_draw_header(w, "SETTINGS", "THE SLIPWAY KEEPS ITS OWN HOURS", 22)
	var cw: float = minf(316.0, w - 40.0)
	var cx: float = (w - cw) * 0.5
	var cy: float = 90.0 + oy
	_panel(Rect2(cx, cy, cw, 286.0), PANEL, LINE, 1.0)
	draw_string(font_mono, Vector2(cx + 20.0, cy + 27.0), "YARD SOUND", HORIZONTAL_ALIGNMENT_LEFT, cw - 40.0, 8, BRASS)
	draw_string(font_body, Vector2(cx + 20.0, cy + 45.0), "Soft woodblock taps and chimes, synthesized on device.", HORIZONTAL_ALIGNMENT_LEFT, cw - 40.0, 9, MUTED)
	_button("sound", Rect2(cx + 20.0, cy + 58.0, cw - 40.0, 48.0), "SOUND: " + ("ON" if _sound_on() else "OFF"), "secondary", 11)
	draw_line(Vector2(cx + 18.0, cy + 122.0), Vector2(cx + cw - 18.0, cy + 122.0), LINE, 1.0)
	draw_string(font_mono, Vector2(cx + 20.0, cy + 146.0), "PROGRESS", HORIZONTAL_ALIGNMENT_LEFT, cw - 40.0, 8, BRASS)
	draw_string(font_body, Vector2(cx + 20.0, cy + 164.0), "Bays, ratings, daily braces and notes stay on this device.", HORIZONTAL_ALIGNMENT_LEFT, cw - 40.0, 9, MUTED)
	_button("erase", Rect2(cx + 20.0, cy + 178.0, cw - 40.0, 48.0), "ERASE PROGRESS", "danger", 10)
	if reset_armed_t > 0.0:
		draw_string(font_mono, Vector2(cx, cy + 246.0), "TAP AGAIN WITHIN 3 SECONDS TO ERASE ALL PROGRESS.", HORIZONTAL_ALIGNMENT_CENTER, cw, 7, CHALK_HI)
	else:
		draw_string(font_mono, Vector2(cx, cy + 246.0), "OFFLINE  /  NO ACCOUNT  /  NO TRACKING", HORIZONTAL_ALIGNMENT_CENTER, cw, 7, MUTED)
	draw_string(font_mono, Vector2(cx, cy + 266.0), "NO ADS  /  NO IN-APP PURCHASES", HORIZONTAL_ALIGNMENT_CENTER, cw, 7, MUTED)
	_button("back_settings", Rect2((w - 170.0) * 0.5, cy + 310.0, 170.0, 46.0), "BACK TO TITLE", "primary", 9)


# ------------------------------------------------------------------ game board
func _draw_board(w: float, h: float, card_top: float, card_bottom: float, interactive: bool, dim: bool = false) -> void:
	var card_x: float = 6.0
	var card_w: float = w - 12.0
	var card_right: float = card_x + card_w
	draw_rect(Rect2(card_x + 3.0, card_top + 5.0, card_w, card_bottom - card_top), Color(0, 0, 0, 0.36), true)
	draw_rect(Rect2(card_x, card_top, card_w, card_bottom - card_top), PANEL, true)
	draw_rect(Rect2(card_x, card_top, card_w, card_bottom - card_top), BRASS, false, 1.5)
	draw_rect(Rect2(card_x + 5.0, card_top + 5.0, card_w - 10.0, card_bottom - card_top - 10.0), Color(LINE, 0.65), false, 1.0)
	var n: int = E.grid_size(level)
	var total_cells: int = n * n
	draw_string(font_mono, Vector2(card_x + 14.0, card_top + 22.0), "BRACES %02d/%02d   TAPS %02d/%02d" % [E.filled_count(cells), total_cells, taps_used, int(level.get("budget", 1))], HORIZONTAL_ALIGNMENT_LEFT, card_w * 0.78, 8, MINT)
	draw_string(font_mono, Vector2(card_right - 104.0, card_top + 22.0), "PAR %02d" % int(level.get("par", 0)), HORIZONTAL_ALIGNMENT_RIGHT, 90.0, 8, TEXT)
	draw_line(Vector2(card_x + 12.0, card_top + 30.0), Vector2(card_right - 12.0, card_top + 30.0), Color(LINE, 0.8), 1.0)

	var inner_w: float = card_w - 12.0
	var area_top: float = card_top + 40.0
	var area_bottom: float = card_bottom - 32.0
	var avail_h: float = maxf(10.0, area_bottom - area_top)
	var clue_pad: float = 18.0
	var cell_w: float = (inner_w - clue_pad) / float(n)
	var cell_h_lim: float = (avail_h - clue_pad) / float(n)
	var cell: float = minf(54.0, minf(cell_w, cell_h_lim))
	var grid_w: float = float(n) * cell
	var start_x: float = card_x + (card_w - grid_w) * 0.5
	var start_y: float = area_top + maxf(0.0, (avail_h - grid_w) * 0.45)
	var conflicts: Array = E.conflict_indices(level, cells)
	var bad_vertices: Array = E.conflict_vertices(level, cells)
	var clue_r: float = clampf(cell * 0.17, 6.4, 9.0)
	var clue_fs: int = maxi(11, int(cell * 0.30))

	# Cell tiles and touch targets.
	for r in range(n):
		for c in range(n):
			var idx: int = r * n + c
			var x: float = start_x + float(c) * cell
			var y: float = start_y + float(r) * cell
			var rect := Rect2(x, y, cell, cell)
			if interactive:
				cell_hits.append({"idx": idx, "rect": rect})
			var state: int = int(cells[idx]) if idx < cells.size() else 0
			var fill: Color = CELL_A if (r + c) % 2 == 0 else CELL_B
			if state != E.EMPTY:
				fill = CELL_SET
			if dim:
				fill = Color(fill, 0.72)
			draw_rect(rect, fill, true)
			draw_rect(rect, Color(LINE, 0.42), false, 0.8)

	# Braces.
	for r in range(n):
		for c in range(n):
			var idx2: int = r * n + c
			var rect2 := Rect2(start_x + float(c) * cell, start_y + float(r) * cell, cell, cell)
			var state2: int = int(cells[idx2]) if idx2 < cells.size() else 0
			_draw_brace(rect2, state2, 0.70 if dim else 1.0)

	# Quiet center dots keep empty squares legible without adding noise.
	for r in range(n):
		for c in range(n):
			var idxd: int = r * n + c
			if idxd < cells.size() and int(cells[idxd]) == E.EMPTY:
				draw_circle(Vector2(start_x + (float(c) + 0.5) * cell, start_y + (float(r) + 0.5) * cell), 1.4, Color(MUTED, 0.55))

	# Feedback outlines.
	for r in range(n):
		for c in range(n):
			var idx3: int = r * n + c
			var rect3 := Rect2(start_x + float(c) * cell, start_y + float(r) * cell, cell, cell)
			if conflicts.has(idx3):
				draw_rect(rect3.grow(-1.0), WARNING, false, 2.0)
			if idx3 == tap_pulse_idx and tap_pulse_t > 0.0:
				draw_rect(rect3.grow(1.0), CHALK_HI, false, 2.0)
			if idx3 == hint_idx and interactive:
				var pulse: float = 0.55 + 0.35 * sin(clock_t * 7.0)
				draw_rect(rect3.grow(1.5), Color(CHALK_HI, pulse), false, 2.5)

	# Joint clues sit on top of brace ends.
	for c in E.clues(level):
		var vr: int = int(c[0])
		var vc: int = int(c[1])
		var k: int = int(c[2])
		var pos := Vector2(start_x + float(vc) * cell, start_y + float(vr) * cell)
		draw_circle(pos, clue_r + 1.4, INK)
		draw_circle(pos, clue_r, CHALK)
		draw_string(font_bold, Vector2(pos.x - clue_r, pos.y + float(clue_fs) * 0.36), str(k), HORIZONTAL_ALIGNMENT_CENTER, clue_r * 2.0, clue_fs, INK)
	for vid in bad_vertices:
		var vri: int = int(int(vid) / (n + 1))
		var vci: int = int(int(vid) % (n + 1))
		var vpos := Vector2(start_x + float(vci) * cell, start_y + float(vri) * cell)
		draw_arc(vpos, clue_r + 2.4, 0.0, TAU, 28, WARNING, 2.2, true)

	var leg_y: float = card_bottom - 20.0
	draw_line(Vector2(card_x + 12.0, leg_y - 8.0), Vector2(card_right - 12.0, leg_y - 8.0), Color(LINE, 0.65), 1.0)
	draw_string(font_mono, Vector2(card_x + 14.0, leg_y + 4.0), "CLUE = BRACES AT JOINT  /  NO LOOPS", HORIZONTAL_ALIGNMENT_LEFT, card_w * 0.60, 6, MUTED)
	draw_string(font_mono, Vector2(card_right - 146.0, leg_y + 4.0), "TAP: / THEN \\ THEN CLEAR", HORIZONTAL_ALIGNMENT_RIGHT, 132.0, 6, MUTED)


func _draw_game(w: float, h: float) -> void:
	_draw_bg(w, h)
	var ctrl_y: float = h - 56.0
	var msg_y: float = ctrl_y - 34.0
	var card_top: float = 66.0
	var card_bottom: float = msg_y - 6.0
	if is_daily:
		_button("back_title", Rect2(12.0, 10.0, 82.0, 46.0), "TITLE", "secondary", 8)
		draw_string(font_mono, Vector2(100.0, 24.0), "DAILY BAY  /  %s" % _today_pretty(), HORIZONTAL_ALIGNMENT_LEFT, w - 112.0, 7, BRASS)
		draw_string(font_bold, Vector2(100.0, 46.0), "TODAY'S BAY", HORIZONTAL_ALIGNMENT_LEFT, w - 112.0, 18, MINT)
	else:
		_button("to_ledger", Rect2(12.0, 10.0, 82.0, 46.0), "INDEX", "secondary", 8)
		var ci: int = clampi(int(level.get("chapter", 0)), 0, ROMANS.size() - 1)
		draw_string(font_mono, Vector2(100.0, 24.0), "FRAME %s  /  BAY %02d / 90" % [str(ROMANS[ci]), level_index + 1], HORIZONTAL_ALIGNMENT_LEFT, w - 112.0, 7, BRASS)
		draw_string(font_bold, Vector2(100.0, 46.0), str(level.get("name", "Bay")), HORIZONTAL_ALIGNMENT_LEFT, w - 112.0, 17, MINT)
	var interactive: bool = not solved and not failed
	_draw_board(w, h, card_top, card_bottom, interactive, failed)
	if message != "" and not solved and not failed:
		var mcol: Color = MUTED
		if message_kind == "warn":
			mcol = WARNING
		elif message_kind == "success":
			mcol = SUCCESS
		elif message_kind == "info":
			mcol = TEXT
		draw_string(font_mono, Vector2(12.0, msg_y + 19.0), message, HORIZONTAL_ALIGNMENT_CENTER, w - 24.0, 7, mcol)
	if solved:
		buttons.clear()
		cell_hits.clear()
		var pw: float = minf(304.0, w - 32.0)
		var px: float = (w - pw) * 0.5
		var ph: float = minf(360.0, card_bottom - card_top - 20.0)
		var py: float = card_top + maxf(10.0, (card_bottom - card_top - ph) * 0.5)
		draw_rect(Rect2(px + 4.0, py + 6.0, pw, ph), Color(0, 0, 0, 0.44), true)
		draw_rect(Rect2(px, py, pw, ph), PANEL, true)
		draw_rect(Rect2(px, py, pw, ph), MINT, false, 1.8)
		draw_rect(Rect2(px + 7.0, py + 7.0, pw - 14.0, ph - 14.0), Color(LINE, 0.95), false, 1.0)
		var scx: float = w * 0.5
		var scy: float = py + 60.0
		draw_circle(Vector2(scx, scy), 31.0, Color(MINT, 0.13))
		draw_arc(Vector2(scx, scy), 32.0, 0.0, TAU, 40, MINT, 1.8, true)
		draw_line(Vector2(scx - 15.0, scy + 14.0), Vector2(scx + 14.0, scy - 14.0), CHALK, 4.4, true)
		draw_circle(Vector2(scx - 15.0, scy + 14.0), 3.2, CHALK)
		draw_circle(Vector2(scx + 14.0, scy - 14.0), 3.2, CHALK)
		draw_string(font_display, Vector2(px, py + 122.0), "BAY RESTORED", HORIZONTAL_ALIGNMENT_CENTER, pw, 24, MINT)
		draw_string(font_mono, Vector2(px, py + 145.0), "EVERY JOINT AGREES", HORIZONTAL_ALIGNMENT_CENTER, pw, 8, TEXT)
		draw_string(font_mono, Vector2(px, py + 172.0), run_rating, HORIZONTAL_ALIGNMENT_CENTER, pw, 11, SUCCESS if run_rating == E.RATING_CLEAN else BRASS)
		draw_string(font_mono, Vector2(px, py + 194.0), "TAPS %d  /  PAR %d" % [taps_used, int(level.get("par", 1))], HORIZONTAL_ALIGNMENT_CENTER, pw, 8, MUTED)
		draw_string(font_body, Vector2(px + 18.0, py + 220.0), "Every square carries one brace and no loop closes.", HORIZONTAL_ALIGNMENT_CENTER, pw - 36.0, 9, MUTED)
		var by: float = py + ph - 64.0
		if is_daily:
			_button("next", Rect2(px + 22.0, by, 116.0, 46.0), "DONE", "primary", 10)
			_button("replay", Rect2(px + pw - 138.0, by, 116.0, 46.0), "AGAIN", "secondary", 10)
		else:
			_button("next", Rect2(px + 18.0, by, 82.0, 46.0), "NEXT", "primary", 9)
			_button("replay", Rect2(px + 109.0, by, 82.0, 46.0), "AGAIN", "secondary", 8)
			_button("pages", Rect2(px + 200.0, by, 82.0, 46.0), "INDEX", "secondary", 8)
		return
	if failed:
		buttons.clear()
		cell_hits.clear()
		var fw: float = minf(300.0, w - 40.0)
		var fx: float = (w - fw) * 0.5
		var fh: float = 244.0
		var fy: float = card_top + maxf(30.0, (card_bottom - card_top - fh) * 0.5)
		draw_rect(Rect2(fx + 4.0, fy + 6.0, fw, fh), Color(0, 0, 0, 0.44), true)
		draw_rect(Rect2(fx, fy, fw, fh), PANEL, true)
		draw_rect(Rect2(fx, fy, fw, fh), BRASS, false, 1.8)
		draw_string(font_display, Vector2(fx, fy + 58.0), "TAPS SPENT", HORIZONTAL_ALIGNMENT_CENTER, fw, 26, MINT)
		draw_string(font_mono, Vector2(fx, fy + 84.0), "THE BAY WAITS FOR A CLEANER BRACE", HORIZONTAL_ALIGNMENT_CENTER, fw, 8, MUTED)
		draw_string(font_body, Vector2(fx + 24.0, fy + 122.0), "UNDO restores the last brace and refunds one tap, or RESTART clears the bay.", HORIZONTAL_ALIGNMENT_CENTER, fw - 48.0, 10, TEXT)
		_button("undo", Rect2(fx + 20.0, fy + 170.0, 120.0, 46.0), "UNDO", "primary", 10)
		_button("restart", Rect2(fx + fw - 140.0, fy + 170.0, 120.0, 46.0), "RESTART", "secondary", 10)
		return
	var bw: float = minf(102.0, (w - 36.0 - 18.0) / 3.0)
	var bgap: float = 9.0
	var bx: float = (w - (bw * 3.0 + bgap * 2.0)) * 0.5
	_button("undo", Rect2(bx, ctrl_y, bw, 46.0), "UNDO", "secondary", 10)
	_button("hint", Rect2(bx + bw + bgap, ctrl_y, bw, 46.0), "HINT", "secondary", 10)
	_button("restart", Rect2(bx + (bw + bgap) * 2.0, ctrl_y, bw, 46.0), "RESTART", "secondary", 10)
