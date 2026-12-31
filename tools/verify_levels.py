"""Independent verifier for Compile Errors: The Slant Yard (Book 16).

This script does NOT import the generator or its domain-propagation solver.
It uses an exhaustive row-by-row search over all 2^N row patterns, checking
vertex constraints as soon as every incident cell of a vertex is assigned and
rejecting any cycle in the assigned diagonal graph. The count is capped at 2.

It first cross-checks the row search against a naive full-grid brute force on
small 4x4 boards, then verifies every stored campaign and daily puzzle.
"""

import datetime
import itertools
import json
import os
import random
import sys

SLASH = 1
BACK = 2


def check_vertex(n, grid, vr, vc, clue):
    total = 0
    if vr > 0 and vc > 0 and grid[vr - 1][vc - 1] == BACK:
        total += 1
    if vr > 0 and vc < n and grid[vr - 1][vc] == SLASH:
        total += 1
    if vr < n and vc > 0 and grid[vr][vc - 1] == SLASH:
        total += 1
    if vr < n and vc < n and grid[vr][vc] == BACK:
        total += 1
    if clue is None:
        return total == 0 or total == 2
    return total == clue


def assigned_has_cycle(n, grid, rows):
    vn = n + 1
    parent = list(range(vn * vn))

    def find(a):
        while parent[a] != a:
            parent[a] = parent[parent[a]]
            a = parent[a]
        return a

    for r in range(rows):
        for c in range(n):
            val = grid[r][c]
            if val == SLASH:
                a = (r + 1) * vn + c
                b = r * vn + (c + 1)
            else:
                a = r * vn + c
                b = (r + 1) * vn + (c + 1)
            ra, rb = find(a), find(b)
            if ra == rb:
                return True
            parent[ra] = rb
    return False


def count_row_search(n, clues, limit=2):
    clue_map = {(int(r), int(c)): int(k) for r, c, k in clues}
    grid = [[0] * n for _ in range(n)]
    count = 0
    first = None

    def dfs(r):
        nonlocal count, first
        if count >= limit:
            return
        if r == n:
            for vc in range(n + 1):
                if not check_vertex(n, grid, n, vc, clue_map.get((n, vc))):
                    return
            if assigned_has_cycle(n, grid, n):
                return
            count += 1
            if first is None:
                first = [grid[rr][cc] for rr in range(n) for cc in range(n)]
            return
        for mask in range(1 << n):
            for c in range(n):
                grid[r][c] = SLASH if ((mask >> c) & 1) else BACK
            ok = True
            for vc in range(n + 1):
                if not check_vertex(n, grid, r, vc, clue_map.get((r, vc))):
                    ok = False
                    break
            if ok and not assigned_has_cycle(n, grid, r + 1):
                dfs(r + 1)
            if count >= limit:
                return

    dfs(0)
    return count, first


def count_naive_4x4(clues, limit=2):
    n = 4
    clue_map = {(int(r), int(c)): int(k) for r, c, k in clues}
    count = 0
    first = None
    for bits in range(1 << 16):
        grid = [[0] * n for _ in range(n)]
        for i in range(16):
            grid[i // n][i % n] = SLASH if ((bits >> i) & 1) else BACK
        ok = True
        for vr in range(n + 1):
            for vc in range(n + 1):
                if not check_vertex(n, grid, vr, vc, clue_map.get((vr, vc))):
                    ok = False
                    break
            if not ok:
                break
        if ok and not assigned_has_cycle(n, grid, n):
            count += 1
            if first is None:
                first = [grid[r][c] for r in range(n) for c in range(n)]
            if count >= limit:
                break
    return count, first


def selftest():
    rng = random.Random(424242)
    checked = 0
    for _ in range(20):
        # random 4x4 solution; use a random sparse subset of its vertex degrees as clues
        sol = [rng.choice((1, 2)) for _ in range(16)]
        # skip cyclic solutions
        grid = [[sol[r * 4 + c] for c in range(4)] for r in range(4)]
        if assigned_has_cycle(4, grid, 4):
            continue
        deg = {}
        for vr in range(5):
            for vc in range(5):
                k = 0
                if vr > 0 and vc > 0 and grid[vr - 1][vc - 1] == BACK:
                    k += 1
                if vr > 0 and vc < 4 and grid[vr - 1][vc] == SLASH:
                    k += 1
                if vr < 4 and vc > 0 and grid[vr][vc - 1] == SLASH:
                    k += 1
                if vr < 4 and vc < 4 and grid[vr][vc] == BACK:
                    k += 1
                deg[(vr, vc)] = k
        clues = []
        for v, k in deg.items():
            # mandatory odd/4 clues plus random optional 0/2 clues
            if k not in (0, 2) or rng.random() < 0.25:
                clues.append([v[0], v[1], k])
        if not clues:
            continue
        c1, f1 = count_naive_4x4(clues, limit=2)
        c2, f2 = count_row_search(4, clues, limit=2)
        if c1 != c2 or (c1 >= 1 and f1 != f2):
            raise AssertionError("selftest mismatch %r naive=%s row=%s" % (clues, c1, c2))
        checked += 1
    return checked


def verify_puzzle(pz):
    n = int(pz["n"])
    clues = pz["clues"]
    stored = pz["solution"]
    cnt, first = count_row_search(n, clues, limit=2)
    if cnt != 1:
        return False, "solutions=%d" % cnt
    if first != stored:
        return False, "stored solution differs from unique solution"
    # independently check the stored solution itself
    grid = [[stored[r * n + c] for c in range(n)] for r in range(n)]
    clue_map = {(int(r), int(c)): int(k) for r, c, k in clues}
    for vr in range(n + 1):
        for vc in range(n + 1):
            if not check_vertex(n, grid, vr, vc, clue_map.get((vr, vc))):
                return False, "stored solution violates vertex %d,%d" % (vr, vc)
    if assigned_has_cycle(n, grid, n):
        return False, "stored solution contains a loop"
    return True, "ok"


def main():
    root = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
    path = os.path.join(root, "data", "levels.json")
    data = json.load(open(path, encoding="ascii"))
    checked = selftest()
    print("SELFTEST OK: row search matches naive 4x4 brute force on %d boards" % checked, flush=True)
    bad = 0
    campaign = data["floors"]
    for i, pz in enumerate(campaign):
        ok, msg = verify_puzzle(pz)
        if not ok:
            bad += 1
            print("FLOOR FAIL", pz.get("id"), msg, flush=True)
        if (i + 1) % 15 == 0:
            print("floors checked", i + 1, "of", len(campaign), "bad", bad, flush=True)
    daily = data["daily"]
    for i, pz in enumerate(daily):
        ok, msg = verify_puzzle(pz)
        if not ok:
            bad += 1
            print("DAILY FAIL", pz.get("id"), msg, flush=True)
        if (i + 1) % 60 == 0:
            print("daily checked", i + 1, "of", len(daily), "bad", bad, flush=True)
    # structural checks
    assert len(campaign) == 90
    assert len(daily) == 366
    start = datetime.date(2027, 1, 1)
    for i, pz in enumerate(daily):
        expect = (start + datetime.timedelta(days=i)).isoformat()
        if pz["date"] != expect or pz["day"] != i + 1:
            print("DAILY DATE FAIL", pz.get("id"), expect, flush=True)
            bad += 1
    if bad:
        print("VERIFY FAIL: bad=%d" % bad)
        sys.exit(1)
    print("VERIFY OK: campaign 90/90, daily 366/366, total 456, all unique")


if __name__ == "__main__":
    main()
