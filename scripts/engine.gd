extends RefCounted
## Pure rules for Compile Errors: The Slant Yard (Book 16).
## Each n x n grid cell holds one diagonal brace: slash '/' or backslash '\'.
## A clue at a grid vertex is the exact number of braces entering that vertex.
## An unnumbered vertex must have degree 0 or 2, and braces may never form a loop.
## Cell state: 0 = empty, 1 = slash, 2 = backslash.

const EMPTY := 0
const SLASH := 1
const BACK := 2

const RATING_CLEAN := "TRUE BRACE"
const RATING_STEADY := "STEADY BRACE"
const RATING_LATE := "STRAINED BRACE"
const RATING_OVER := "SPLIT BRACE"


static func grid_size(level: Dictionary) -> int:
	return int(level.get("n", 0))


static func cell_count(level: Dictionary) -> int:
	var n: int = grid_size(level)
	return n * n


static func clues(level: Dictionary) -> Array:
	var out: Array = []
	var raw = level.get("clues", [])
	if typeof(raw) != TYPE_ARRAY:
		return out
	for c in raw:
		if typeof(c) == TYPE_ARRAY and c.size() == 3:
			out.append([int(c[0]), int(c[1]), int(c[2])])
	return out


static func clue_at(level: Dictionary, vr: int, vc: int) -> int:
	for c in clues(level):
		if int(c[0]) == vr and int(c[1]) == vc:
			return int(c[2])
	return -1


static func solution_cells(level: Dictionary) -> Array:
	var n: int = grid_size(level)
	var out: Array = []
	var raw = level.get("solution", [])
	if typeof(raw) == TYPE_ARRAY and raw.size() == n * n:
		for v in raw:
			out.append(int(v))
	else:
		for _i in range(n * n):
			out.append(EMPTY)
	return out


static func start_cells(level: Dictionary) -> Array:
	var out: Array = []
	for _i in range(cell_count(level)):
		out.append(EMPTY)
	return out


static func cell_state(cells: Array, idx: int) -> int:
	if idx < 0 or idx >= cells.size():
		return EMPTY
	return int(cells[idx])


static func is_slash(cells: Array, idx: int) -> bool:
	return cell_state(cells, idx) == SLASH


static func is_back(cells: Array, idx: int) -> bool:
	return cell_state(cells, idx) == BACK


static func filled_count(cells: Array) -> int:
	var total: int = 0
	for v in cells:
		if int(v) != EMPTY:
			total += 1
	return total


static func cycle_cell(_level: Dictionary, cells: Array, idx: int) -> Array:
	var out: Array = []
	for v in cells:
		out.append(int(v))
	if idx < 0 or idx >= out.size():
		return out
	var cur: int = int(out[idx])
	if cur == EMPTY:
		out[idx] = SLASH
	elif cur == SLASH:
		out[idx] = BACK
	else:
		out[idx] = EMPTY
	return out


static func set_cell(_level: Dictionary, cells: Array, idx: int, val: int) -> Array:
	var out: Array = []
	for v in cells:
		out.append(int(v))
	if idx >= 0 and idx < out.size():
		out[idx] = val
	return out


static func vertex_degree(level: Dictionary, cells: Array, vr: int, vc: int) -> int:
	var n: int = grid_size(level)
	if n <= 0 or cells.size() != n * n or vr < 0 or vr > n or vc < 0 or vc > n:
		return 0
	var total: int = 0
	if vr > 0 and vc > 0 and int(cells[(vr - 1) * n + (vc - 1)]) == BACK:
		total += 1
	if vr > 0 and vc < n and int(cells[(vr - 1) * n + vc]) == SLASH:
		total += 1
	if vr < n and vc > 0 and int(cells[vr * n + (vc - 1)]) == SLASH:
		total += 1
	if vr < n and vc < n and int(cells[vr * n + vc]) == BACK:
		total += 1
	return total


static func vertex_is_full(level: Dictionary, cells: Array, vr: int, vc: int) -> bool:
	var n: int = grid_size(level)
	if n <= 0 or cells.size() != n * n or vr < 0 or vr > n or vc < 0 or vc > n:
		return false
	if vr > 0 and vc > 0 and int(cells[(vr - 1) * n + (vc - 1)]) == EMPTY:
		return false
	if vr > 0 and vc < n and int(cells[(vr - 1) * n + vc]) == EMPTY:
		return false
	if vr < n and vc > 0 and int(cells[vr * n + (vc - 1)]) == EMPTY:
		return false
	if vr < n and vc < n and int(cells[vr * n + vc]) == EMPTY:
		return false
	return true


static func cycle_cells(level: Dictionary, cells: Array) -> Array:
	var n: int = grid_size(level)
	if n <= 0 or cells.size() != n * n:
		return []
	var vn: int = n + 1
	var total_v: int = vn * vn
	var adj: Array = []
	for _i in range(total_v):
		adj.append([])
	var placed: Array = []
	for idx in range(n * n):
		var val: int = int(cells[idx])
		if val != SLASH and val != BACK:
			continue
		var r: int = int(idx / n)
		var c: int = idx % n
		var a: int = 0
		var b: int = 0
		if val == SLASH:
			a = (r + 1) * vn + c
			b = r * vn + (c + 1)
		else:
			a = r * vn + c
			b = (r + 1) * vn + (c + 1)
		adj[a].append([b, idx])
		adj[b].append([a, idx])
		placed.append([idx, a, b])
	var out: Array = []
	for e in placed:
		var skip_idx: int = int(e[0])
		var start_v: int = int(e[1])
		var goal: int = int(e[2])
		var seen: Dictionary = {start_v: true}
		var queue: Array = [start_v]
		var head: int = 0
		var found: bool = false
		while head < queue.size():
			var v: int = int(queue[head])
			head += 1
			for edge in adj[v]:
				if int(edge[1]) == skip_idx:
					continue
				var nv: int = int(edge[0])
				if nv == goal:
					found = true
					break
				if not seen.has(nv):
					seen[nv] = true
					queue.append(nv)
			if found:
				break
		if found:
			out.append(skip_idx)
	out.sort()
	return out


static func has_cycle(level: Dictionary, cells: Array) -> bool:
	return cycle_cells(level, cells).size() > 0


static func conflict_vertices(level: Dictionary, cells: Array) -> Array:
	var n: int = grid_size(level)
	var out: Array = []
	if n <= 0 or cells.size() != n * n:
		return out
	var clue_list: Array = clues(level)
	for vr in range(n + 1):
		for vc in range(n + 1):
			var k: int = -1
			for c in clue_list:
				if int(c[0]) == vr and int(c[1]) == vc:
					k = int(c[2])
					break
			var d: int = vertex_degree(level, cells, vr, vc)
			var full: bool = vertex_is_full(level, cells, vr, vc)
			var bad: bool = false
			if k >= 0:
				if d > k:
					bad = true
				elif full and d != k:
					bad = true
			else:
				if d > 2:
					bad = true
				elif full and d == 1:
					bad = true
			if bad:
				out.append(vr * (n + 1) + vc)
	return out


static func conflict_indices(level: Dictionary, cells: Array) -> Array:
	var n: int = grid_size(level)
	if n <= 0 or cells.size() != n * n:
		return []
	var marked: Dictionary = {}
	for vid in conflict_vertices(level, cells):
		var vr: int = int(int(vid) / (n + 1))
		var vc: int = int(int(vid) % (n + 1))
		if vr > 0 and vc > 0:
			marked[(vr - 1) * n + (vc - 1)] = true
		if vr > 0 and vc < n:
			marked[(vr - 1) * n + vc] = true
		if vr < n and vc > 0:
			marked[vr * n + (vc - 1)] = true
		if vr < n and vc < n:
			marked[vr * n + vc] = true
	for idx in cycle_cells(level, cells):
		marked[int(idx)] = true
	var out: Array = marked.keys()
	out.sort()
	return out


static func is_solved(level: Dictionary, cells: Array) -> bool:
	var n: int = grid_size(level)
	if n <= 0 or cells.size() != n * n:
		return false
	for idx in range(n * n):
		var v: int = int(cells[idx])
		if v != SLASH and v != BACK:
			return false
	if cycle_cells(level, cells).size() > 0:
		return false
	var clue_list: Array = clues(level)
	for vr in range(n + 1):
		for vc in range(n + 1):
			var k: int = -1
			for c in clue_list:
				if int(c[0]) == vr and int(c[1]) == vc:
					k = int(c[2])
					break
			var d: int = vertex_degree(level, cells, vr, vc)
			if k >= 0:
				if d != k:
					return false
			else:
				if d != 0 and d != 2:
					return false
	return true


static func matches_solution(level: Dictionary, cells: Array) -> bool:
	var n: int = grid_size(level)
	if n <= 0 or cells.size() != n * n:
		return false
	var expected: Array = solution_cells(level)
	for idx in range(n * n):
		if int(cells[idx]) != int(expected[idx]):
			return false
	return true


static func find_hint_index(level: Dictionary, cells: Array) -> int:
	var n: int = grid_size(level)
	if n <= 0 or cells.size() != n * n:
		return -1
	var expected: Array = solution_cells(level)
	for idx in range(n * n):
		if int(cells[idx]) != int(expected[idx]):
			return idx
	return -1


static func taps_to_solution(level: Dictionary, cells: Array, idx: int) -> int:
	var n: int = grid_size(level)
	if n <= 0 or cells.size() != n * n or idx < 0 or idx >= n * n:
		return 0
	var target: int = int(solution_cells(level)[idx])
	var cur: int = int(cells[idx])
	return (target - cur + 3) % 3


static func can_tap(taps: int, budget: int) -> bool:
	return taps < budget


static func rating_for(taps: int, par: int, budget: int) -> String:
	if taps <= par:
		return RATING_CLEAN
	if taps <= par + 6:
		return RATING_STEADY
	if taps <= budget:
		return RATING_LATE
	return RATING_OVER


static func progress(level: Dictionary, cells: Array) -> String:
	var total: int = cell_count(level)
	return "BRACES %d/%d" % [filled_count(cells), total]


static func rating_rank(r: String) -> int:
	if r == RATING_CLEAN:
		return 3
	if r == RATING_STEADY:
		return 2
	if r == RATING_LATE:
		return 1
	return 0


static func count_solved(levels: Array, solved: Dictionary) -> int:
	var total: int = 0
	for i in range(levels.size()):
		var lv: Dictionary = levels[i]
		var key: String = str(lv.get("id", i + 1))
		if bool(solved.get(key, false)):
			total += 1
	return total


static func first_unsolved(levels: Array, solved: Dictionary) -> int:
	for i in range(levels.size()):
		var lv: Dictionary = levels[i]
		var key: String = str(lv.get("id", i + 1))
		if not bool(solved.get(key, false)):
			return i
	return 0


static func count_seen_notes(notes: Array, seen: Dictionary) -> int:
	var total: int = 0
	for nd in notes:
		var d: Dictionary = nd
		if bool(seen.get(str(d.get("id", "")), false)):
			total += 1
	return total
