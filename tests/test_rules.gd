extends SceneTree
## Headless rule test for Compile Errors: The Slant Yard (Book 16, M0 core).
## Run: godot --headless --path . --quit-after 180000 --script tests/test_rules.gd

const E = preload("res://scripts/engine.gd")

var fails: int = 0
var checks: int = 0


func _ck(cond: bool, msg: String) -> void:
	checks += 1
	if not cond:
		fails += 1
		if fails <= 80:
			print("FAIL ", msg)


func _init() -> void:
	var raw: String = FileAccess.get_file_as_string("res://data/levels.json")
	var parsed = JSON.parse_string(raw)
	_ck(typeof(parsed) == TYPE_DICTIONARY, "levels.json parses")
	if typeof(parsed) != TYPE_DICTIONARY:
		_finish()
		return
	var data: Dictionary = parsed
	var floors: Array = data.get("floors", [])
	var daily: Array = data.get("daily", [])
	var notes: Array = data.get("notes", [])
	var meta: Dictionary = data.get("meta", {})
	_ck(floors.size() == 90, "90 campaign puzzles")
	_ck(daily.size() == 366, "366 daily puzzles")
	_ck(int(meta.get("book", 0)) == 16, "Book 16 metadata")
	_ck(str(meta.get("title", "")) == "Compile Errors: The Slant Yard", "title metadata")
	var chapter_titles: Array = meta.get("chapter_titles", [])
	_ck(chapter_titles.size() == 6, "6 chapter titles")
	_ck(str(meta.get("daily_start", "")) == "2027-01-01", "daily start")
	_ck(str(meta.get("daily_end", "")) == "2028-01-01", "daily end")
	_ck(notes.size() == 8, "8 press notes")
	for i in range(notes.size()):
		var nd: Dictionary = notes[i]
		_ck(str(nd.get("id", "")) == "n%02d" % (i + 1), "note id %d" % (i + 1))
		_ck(int(nd.get("unlock_page", -1)) == i, "note unlock page %d" % (i + 1))
		_ck(str(nd.get("title", "")) != "", "note title %d" % (i + 1))
		_ck(str(nd.get("body", "")).length() > 200, "note body %d" % (i + 1))

	for i in range(floors.size()):
		var lv: Dictionary = floors[i]
		_ck(int(lv.get("index", -1)) == i + 1, "campaign index %d" % (i + 1))
		_ck(int(lv.get("chapter", -1)) == int(i / 15), "campaign chapter %d" % (i + 1))
		_ck(int(lv.get("no", -1)) == (i % 15) + 1, "campaign no %d" % (i + 1))
		var expect_n: int = 5
		if i + 1 > 15:
			expect_n = 6
		if i + 1 > 45:
			expect_n = 7
		_ck(E.grid_size(lv) == expect_n, "campaign tier %d" % (i + 1))
		_verify_level(lv, "campaign %d" % (i + 1))
		if i in [0, 15, 45, 89]:
			_verify_hint_progress(lv, "campaign %d" % (i + 1))

	var seen_dates: Dictionary = {}
	for i in range(daily.size()):
		var d: Dictionary = daily[i]
		var date_key: String = str(d.get("date", ""))
		_ck(not seen_dates.has(date_key), "unique daily date %s" % date_key)
		seen_dates[date_key] = true
		_ck(int(d.get("day", -1)) == i + 1, "daily day %d" % (i + 1))
		_verify_level(d, "daily %d %s" % [i + 1, date_key])
	for idx in [0, 182, 365]:
		_verify_hint_progress(daily[idx], "daily index %d" % idx)
	_ck(seen_dates.has("2027-01-01"), "daily includes start date")
	_ck(seen_dates.has("2027-12-31"), "daily includes year end")
	_ck(seen_dates.has("2028-01-01"), "daily includes 366th date")

	_verify_core_rules(floors[0])
	_verify_ratings()
	_verify_bookkeeping(floors, notes)
	_finish()


func _finish() -> void:
	print("RULE CHECKS: %d assertions, %d failures" % [checks, fails])
	if fails == 0:
		print("RULE TEST PASS")
		quit(0)
	else:
		print("RULE TEST FAIL")
		quit(1)


func _verify_level(lv: Dictionary, label: String) -> void:
	var n: int = E.grid_size(lv)
	_ck(n >= 5 and n <= 7, label + " grid size")
	_ck(E.cell_count(lv) == n * n, label + " cell count")
	var clue_list: Array = E.clues(lv)
	_ck(clue_list.size() >= 8 and clue_list.size() <= (n + 1) * (n + 1), label + " clue count range")
	var seen_v: Dictionary = {}
	for c in clue_list:
		var vr: int = int(c[0])
		var vc: int = int(c[1])
		var k: int = int(c[2])
		_ck(vr >= 0 and vr <= n and vc >= 0 and vc <= n, label + " clue coord range")
		_ck(k >= 0 and k <= 4, label + " clue value range")
		_ck(not seen_v.has(vr * (n + 1) + vc), label + " clue vertex unique")
		seen_v[vr * (n + 1) + vc] = true
		_ck(E.clue_at(lv, vr, vc) == k, label + " clue_at reads back")

	var sol: Array = E.solution_cells(lv)
	_ck(sol.size() == n * n, label + " solution size")
	var slash_n: int = 0
	var back_n: int = 0
	for v in sol:
		_ck(int(v) == E.SLASH or int(v) == E.BACK, label + " solution orientation")
		if int(v) == E.SLASH:
			slash_n += 1
		elif int(v) == E.BACK:
			back_n += 1
	_ck(int(lv.get("par", -1)) == slash_n + 2 * back_n, label + " par is minimum taps")
	_ck(int(lv.get("budget", -1)) == int(lv.get("par", 0)) + 10, label + " budget is par + 10")
	_ck(E.filled_count(sol) == n * n, label + " solution has every cell filled")
	_ck(E.is_solved(lv, sol), label + " stored solution solves")
	_ck(E.matches_solution(lv, sol), label + " matches_solution at answer")
	_ck(E.conflict_indices(lv, sol).size() == 0, label + " no conflicts at answer")
	_ck(E.cycle_cells(lv, sol).size() == 0, label + " no loops at answer")
	_ck(E.has_cycle(lv, sol) == false, label + " has_cycle false at answer")
	_ck(E.find_hint_index(lv, sol) == -1, label + " no hint at answer")

	for vr in range(n + 1):
		for vc in range(n + 1):
			_ck(E.vertex_is_full(lv, sol, vr, vc), label + " answer fills vertex %d,%d" % [vr, vc])
			var k: int = E.clue_at(lv, vr, vc)
			var deg: int = E.vertex_degree(lv, sol, vr, vc)
			if k >= 0:
				_ck(deg == k, label + " clue %d,%d satisfied" % [vr, vc])
			else:
				_ck(deg == 0 or deg == 2, label + " unnumbered %d,%d is 0 or 2" % [vr, vc])

	var start: Array = E.start_cells(lv)
	_ck(start.size() == n * n, label + " start vector size")
	_ck(E.filled_count(start) == 0, label + " start is empty")
	_ck(not E.is_solved(lv, start), label + " opening not solved")
	_ck(not E.matches_solution(lv, start), label + " opening differs from answer")
	_ck(E.conflict_indices(lv, start).size() == 0, label + " empty board has no conflicts")
	_ck(E.find_hint_index(lv, start) == 0, label + " first hint is cell 0")
	var expect_steps: int = 1
	if int(sol[0]) == E.BACK:
		expect_steps = 2
	_ck(E.taps_to_solution(lv, start, 0) == expect_steps, label + " hint tap count from empty")
	_ck(E.progress(lv, start) == "BRACES 0/%d" % (n * n), label + " empty progress text")

	var c0: Array = E.cycle_cell(lv, start, 0)
	_ck(int(c0[0]) == E.SLASH, label + " cycle empty to slash")
	var c1: Array = E.cycle_cell(lv, c0, 0)
	_ck(int(c1[0]) == E.BACK, label + " cycle slash to back")
	var c2: Array = E.cycle_cell(lv, c1, 0)
	_ck(int(c2[0]) == E.EMPTY, label + " cycle back to empty")
	_ck(int(start[0]) == E.EMPTY, label + " cycle does not mutate input")
	_ck(E.progress(lv, c1) == "BRACES 1/%d" % (n * n), label + " filled progress text")
	_ck(E.cycle_cell(lv, start, -1) == start, label + " cycle out of range is safe")

	var flipped: Array = sol.duplicate()
	flipped[0] = 3 - int(flipped[0])
	_ck(not E.is_solved(lv, flipped), label + " one flipped brace breaks solve")
	_ck(not E.matches_solution(lv, flipped), label + " one flipped brace differs")
	_ck(E.find_hint_index(lv, flipped) == 0, label + " hint finds flipped first cell")
	var flipped_back: int = 1
	if int(sol[0]) == E.SLASH:
		flipped_back = 2
	_ck(E.taps_to_solution(lv, flipped, 0) == flipped_back, label + " flipped brace tap count")


func _verify_hint_progress(lv: Dictionary, label: String) -> void:
	var n: int = E.grid_size(lv)
	var cells: Array = E.start_cells(lv)
	var taps: int = 0
	var guard: int = 0
	while true:
		var idx: int = E.find_hint_index(lv, cells)
		if idx < 0:
			break
		var steps: int = E.taps_to_solution(lv, cells, idx)
		_ck(steps >= 1 and steps <= 2, label + " hint steps at %d" % idx)
		for _i in range(steps):
			_ck(not E.is_solved(lv, cells), label + " not solved mid hint")
			cells = E.cycle_cell(lv, cells, idx)
		taps += steps
		guard += 1
		if guard > n * n + 5:
			break
	_ck(guard == n * n, label + " visits every cell once")
	_ck(E.is_solved(lv, cells), label + " hint walk solves")
	_ck(E.matches_solution(lv, cells), label + " hint walk matches stored answer")
	_ck(taps == int(lv.get("par", -1)), label + " hint walk taps equals par")
	_ck(E.conflict_indices(lv, cells).size() == 0, label + " hint walk ends conflict free")
	_ck(E.find_hint_index(lv, cells) == -1, label + " hint walk ends with no hint")


func _verify_core_rules(lv0: Dictionary) -> void:
	# A 2x2 diamond loop: all vertex degrees are legal, but a closed loop is forbidden.
	var loop_sol: Array = [E.SLASH, E.BACK, E.BACK, E.SLASH]
	var loop_level: Dictionary = {"n": 2, "clues": [], "solution": loop_sol}
	_ck(E.grid_size(loop_level) == 2 and E.cell_count(loop_level) == 4, "2x2 loop level geometry")
	_ck(E.has_cycle(loop_level, loop_sol), "2x2 diamond recognized as loop")
	_ck(E.cycle_cells(loop_level, loop_sol) == [0, 1, 2, 3], "all four loop cells flagged")
	_ck(not E.is_solved(loop_level, loop_sol), "loop is not a solve even with valid degrees")
	for vr in range(3):
		for vc in range(3):
			var d: int = E.vertex_degree(loop_level, loop_sol, vr, vc)
			_ck(d == 0 or d == 2, "loop vertex %d,%d has 0 or 2" % [vr, vc])
	_ck(E.conflict_indices(loop_level, loop_sol) == [0, 1, 2, 3], "loop cells appear as conflicts")
	var almost: Array = loop_sol.duplicate()
	almost[3] = E.EMPTY
	_ck(not E.has_cycle(loop_level, almost), "opening the loop removes the cycle")
	_ck(E.cycle_cells(loop_level, almost).size() == 0, "no cycle after opening one cell")

	# Overfull numbered vertex.
	var over_level: Dictionary = {"n": 2, "clues": [[1, 1, 0]]}
	var over_cells: Array = [E.BACK, E.EMPTY, E.EMPTY, E.EMPTY]
	_ck(E.clue_at(over_level, 1, 1) == 0, "over test clue reads 0")
	_ck(E.clue_at(over_level, 1, 0) == -1, "missing clue reads -1")
	_ck(E.vertex_degree(over_level, over_cells, 1, 1) == 1, "back from cell 0 enters centre")
	_ck(not E.vertex_is_full(over_level, over_cells, 1, 1), "centre vertex not full yet")
	_ck(E.conflict_vertices(over_level, over_cells).has(1 * 3 + 1), "overfull clue is a conflict vertex")
	_ck(E.conflict_indices(over_level, over_cells).has(0), "overfull conflict marks cell 0")
	_ck(not E.is_solved(over_level, over_cells), "overfull board not solved")

	# Unnumbered vertex with three braces is already impossible.
	var three_level: Dictionary = {"n": 2, "clues": []}
	var three_cells: Array = [E.BACK, E.SLASH, E.SLASH, E.EMPTY]
	_ck(E.vertex_degree(three_level, three_cells, 1, 1) == 3, "three braces enter centre")
	_ck(E.conflict_vertices(three_level, three_cells).has(1 * 3 + 1), "unnumbered degree 3 conflicts")

	# Full unnumbered vertex of degree 1 conflicts.
	var one_cells: Array = [E.SLASH, E.SLASH, E.EMPTY, E.EMPTY]
	_ck(E.vertex_is_full(three_level, one_cells, 0, 1), "top edge vertex is full")
	_ck(E.vertex_degree(three_level, one_cells, 0, 1) == 1, "top edge vertex has one brace")
	_ck(E.conflict_vertices(three_level, one_cells).has(0 * 3 + 1), "full degree 1 conflicts")
	_ck(not E.is_solved(three_level, one_cells), "partial board not solved")

	# Clue deficit conflicts only when the vertex is complete.
	var def_level: Dictionary = {"n": 2, "clues": [[0, 0, 1]]}
	var def_start: Array = E.start_cells(def_level)
	_ck(E.vertex_degree(def_level, def_start, 0, 0) == 0, "corner starts with degree 0")
	_ck(not E.vertex_is_full(def_level, def_start, 0, 0), "corner starts not full")
	_ck(E.conflict_indices(def_level, def_start).size() == 0, "unfilled clue is not a conflict")
	var def_bad: Array = [E.SLASH, E.EMPTY, E.EMPTY, E.EMPTY]
	_ck(E.vertex_is_full(def_level, def_bad, 0, 0), "corner becomes full")
	_ck(E.vertex_degree(def_level, def_bad, 0, 0) == 0, "slash misses top-left corner")
	_ck(E.conflict_vertices(def_level, def_bad).has(0), "full clue deficit conflicts")

	# set_cell copying semantics and invalid indices.
	var base: Array = E.start_cells(lv0)
	var put: Array = E.set_cell(lv0, base, 0, E.BACK)
	_ck(int(put[0]) == E.BACK and int(base[0]) == E.EMPTY, "set_cell returns a copy")
	_ck(E.set_cell(lv0, base, -5, E.BACK) == base, "set_cell ignores negative index")
	_ck(E.cell_state(base, 9999) == E.EMPTY, "cell_state out of range is empty")
	_ck(E.vertex_degree(lv0, base, -1, 0) == 0, "vertex_degree out of range is 0")
	_ck(E.vertex_is_full(lv0, base, 99, 0) == false, "vertex_is_full out of range is false")
	_ck(E.find_hint_index(lv0, []) == -1, "hint on wrong size is -1")
	_ck(E.is_solved(lv0, []) == false, "is_solved on wrong size is false")
	_ck(E.matches_solution(lv0, []) == false, "matches_solution on wrong size is false")
	_ck(E.taps_to_solution(lv0, base, 999) == 0, "tap count out of range is 0")


func _verify_ratings() -> void:
	var par: int = 10
	var budget: int = 20
	_ck(E.rating_for(10, par, budget) == E.RATING_CLEAN, "rating clean at par")
	_ck(E.rating_for(11, par, budget) == E.RATING_STEADY, "rating steady at par + 1")
	_ck(E.rating_for(16, par, budget) == E.RATING_STEADY, "rating steady at par + 6")
	_ck(E.rating_for(17, par, budget) == E.RATING_LATE, "rating strained at par + 7")
	_ck(E.rating_for(20, par, budget) == E.RATING_LATE, "rating strained at budget")
	_ck(E.rating_for(21, par, budget) == E.RATING_OVER, "rating split over budget")
	_ck(E.rating_for(0, par, budget) == E.RATING_CLEAN, "rating clean below par")
	_ck(E.can_tap(19, 20), "can tap below budget")
	_ck(not E.can_tap(20, 20), "cannot tap at budget")
	_ck(not E.can_tap(21, 20), "cannot tap over budget")
	_ck(E.rating_rank(E.RATING_CLEAN) == 3, "clean rank 3")
	_ck(E.rating_rank(E.RATING_STEADY) == 2, "steady rank 2")
	_ck(E.rating_rank(E.RATING_LATE) == 1, "strained rank 1")
	_ck(E.rating_rank(E.RATING_OVER) == 0, "split rank 0")


func _verify_bookkeeping(floors: Array, notes: Array) -> void:
	var solved: Dictionary = {"floor_01": true, "floor_03": true}
	_ck(E.count_solved(floors, solved) == 2, "count_solved two")
	_ck(E.first_unsolved(floors, solved) == 1, "first_unsolved is floor_02")
	_ck(E.count_solved(floors, {}) == 0, "count_solved empty")
	_ck(E.first_unsolved(floors, {}) == 0, "first_unsolved empty is index 0")
	var seen_notes: Dictionary = {"n01": true, "n05": true, "n08": true}
	_ck(E.count_seen_notes(notes, seen_notes) == 3, "count_seen_notes three")
	_ck(E.count_seen_notes(notes, {}) == 0, "count_seen_notes empty")
