extends SceneTree
## Deterministic screenshot driver for Compile Errors: The Slant Yard (Book 16).
## Run: SY_SHOT_DIR=shots SY_SHOT_TAG=std godot --path . --resolution 360x640 --script scripts/capture_shots.gd

const E = preload("res://scripts/engine.gd")

var main: Control
var out_dir := ""
var tag := ""


func _initialize() -> void:
	out_dir = OS.get_environment("SY_SHOT_DIR")
	if out_dir == "":
		out_dir = OS.get_environment("XZ_SHOT_DIR")
	if out_dir == "":
		out_dir = "res://shots"
	tag = OS.get_environment("SY_SHOT_TAG")
	if tag == "":
		tag = OS.get_environment("XZ_SHOT_TAG")
	DirAccess.make_dir_recursive_absolute(out_dir)
	_run.call_deferred()


func _frames(n: int = 2) -> void:
	for i in range(n):
		await process_frame


func _shot(file_name: String) -> void:
	await _frames(3)
	await RenderingServer.frame_post_draw
	var img: Image = get_root().get_texture().get_image()
	var path := out_dir.path_join(file_name)
	var err := img.save_png(path)
	print("SHOT ", tag, " ", file_name, " ", img.get_width(), "x", img.get_height(), " err=", err)


func _reset_progress(sound_on: bool = false, coach_seen: bool = true) -> void:
	main.progress = {"solved": {}, "ratings": {}, "daily": {}, "seen": {},
		"settings": {"sound": sound_on}, "current": 0, "coach_seen": coach_seen}
	main._normalize_progress()


func _settle() -> void:
	main.tap_pulse_t = 0.0
	main.tap_pulse_idx = -1
	main.solved_pulse_t = 0.0
	await _frames(2)


func _partial_bay(level_idx: int, braces: int, file_name: String, conflict_cue: bool = false) -> void:
	main._start_level(level_idx, true)
	await _frames(3)
	var n: int = E.grid_size(main.level)
	var sol: Array = E.solution_cells(main.level)
	var want: int = clampi(braces, 0, n * n - 2)
	var placed: int = 0
	for i in range(n * n):
		if placed >= want:
			break
		if i % 2 == 1 and placed + 1 < want and i + 1 < n * n:
			# Leave a few open squares scattered for a natural mid-game view.
			continue
		var v: int = int(sol[i])
		main.cells[i] = v
		main.taps_used += 1 if v == E.SLASH else 2
		placed += 1
	if placed > 0 and not E.is_solved(main.level, main.cells):
		if conflict_cue:
			for i in range(n * n):
				var cur: int = int(main.cells[i])
				if cur == E.EMPTY:
					continue
				main.cells[i] = E.BACK if cur == E.SLASH else E.SLASH
				var badv: Array = E.conflict_vertices(main.level, main.cells)
				if badv.size() > 0:
					var chosen: int = -1
					for vidv in badv:
						var vri: int = int(int(vidv) / (n + 1))
						var vci: int = int(int(vidv) % (n + 1))
						var kki: int = E.clue_at(main.level, vri, vci)
						var ddi: int = E.vertex_degree(main.level, main.cells, vri, vci)
						if ddi > (kki if kki >= 0 else 2):
							chosen = int(vidv)
							break
					if chosen < 0:
						main.cells[i] = cur
						continue
					main.taps_used = 0
					for v in main.cells:
						if int(v) == E.SLASH:
							main.taps_used += 1
						elif int(v) == E.BACK:
							main.taps_used += 2
					var vr: int = int(chosen / (n + 1))
					var vc: int = int(chosen % (n + 1))
					main.message = "JOINT ROW %d COL %d OVERFULL." % [vr + 1, vc + 1]
					main.message_kind = "warn"
					break
				main.cells[i] = cur
		if not conflict_cue or main.message_kind != "warn":
			var last: int = -1
			for i in range(n * n - 1, -1, -1):
				if int(main.cells[i]) != E.EMPTY:
					last = i
					break
			if last >= 0:
				var word: String = "SLASH SET" if int(main.cells[last]) == E.SLASH else "BACKSLASH SET"
				main.message = "ROW %d COL %d: %s." % [int(last / n) + 1, last % n + 1, word]
				main.message_kind = "info"
	await _settle()
	await _shot(file_name)


func _solve_pointer() -> void:
	var n: int = E.grid_size(main.level)
	for i in range(n * n):
		var steps: int = E.taps_to_solution(main.level, main.cells, i)
		for k in range(steps):
			for hit in main.cell_hits:
				var h: Dictionary = hit
				if int(h["idx"]) == i:
					main._pointer_down((h["rect"] as Rect2).get_center())
					break


func _run() -> void:
	var scene: PackedScene = load("res://scenes/Main.tscn")
	main = scene.instantiate()
	get_root().add_child(main)
	await _frames(3)
	main.today_override = "2027-01-01"

	_reset_progress(false, true)
	for i in range(42):
		if i % 5 == 4:
			continue
		var key: String = "floor_%02d" % (i + 1)
		main.progress["solved"][key] = true
		if i % 7 == 2:
			main.progress["ratings"][key] = E.RATING_LATE
		elif i % 3 == 1:
			main.progress["ratings"][key] = E.RATING_STEADY
		else:
			main.progress["ratings"][key] = E.RATING_CLEAN
	for nid in ["n01", "n02", "n03", "n04", "n05"]:
		main.progress["seen"][nid] = true
	main.progress["daily"]["2027-01-01"] = E.RATING_CLEAN
	main._go_title()
	main.clock_t = 0.85
	await _frames(3)
	await _shot("01_title.png")

	_reset_progress(false, false)
	main._go_coach()
	main.clock_t = 0.85
	await _frames(3)
	await _shot("02_coach.png")

	_reset_progress(false, true)
	main._start_level(0, true)
	await _frames(3)
	await _shot("03_bay_01_fresh.png")

	_reset_progress(false, true)
	await _partial_bay(7, 10, "04_bay_08_mid.png", true)

	_reset_progress(false, true)
	main._start_level(7, true)
	await _frames(3)
	_solve_pointer()
	await _settle()
	await _shot("05_bay_08_solved.png")

	_reset_progress(false, true)
	await _partial_bay(15, 16, "06_bay_16_6x6.png")

	_reset_progress(false, true)
	await _partial_bay(60, 24, "07_bay_61_7x7.png")

	_reset_progress(false, true)
	await _partial_bay(89, 34, "08_bay_90_final.png")

	_reset_progress(false, true)
	for i in range(0, 76):
		if i % 4 == 3:
			continue
		var key: String = "floor_%02d" % (i + 1)
		main.progress["solved"][key] = true
		if i % 7 == 2:
			main.progress["ratings"][key] = E.RATING_LATE
		elif i % 3 == 1:
			main.progress["ratings"][key] = E.RATING_STEADY
		else:
			main.progress["ratings"][key] = E.RATING_CLEAN
	main._go_ledger(4)
	await _frames(3)
	await _shot("09_bay_index.png")

	_reset_progress(false, true)
	for nid in ["n01", "n02", "n03", "n04", "n05"]:
		main.progress["seen"][nid] = true
	main._go_notes(0)
	await _frames(3)
	await _shot("10_notes_p1.png")

	main._go_detail(4)
	await _frames(3)
	await _shot("11_note_detail.png")

	_reset_progress(false, true)
	main._go_manual("title")
	await _frames(3)
	await _shot("12_manual.png")

	_reset_progress(false, true)
	main._start_daily(true)
	await _frames(3)
	await _shot("13_daily.png")

	_reset_progress(false, true)
	main._go_settings()
	await _frames(3)
	await _shot("14_settings.png")

	print("CAPTURE DONE ", tag)
	main.queue_free()
	await _frames(1)
	quit(0)
