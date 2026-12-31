"""Deterministic generator for Compile Errors: The Slant Yard (Book 16).

Each puzzle is an n x n grid of cells. Every cell receives one diagonal brace:
SLASH '/' (bottom-left to top-right) or BACK '\\' (top-left to bottom-right).
A clue at a grid vertex gives the exact number of incident braces. Vertices
without a clue must have degree 0 or 2. Closed loops are forbidden.

Generation is deterministic: floor and daily puzzles use seeded RNGs, a
simulated-annealing search finds an acyclic planted solution with a low count
of odd/multi-degree vertices (the mandatory clue set), and optional 0/2 clues
are added until the requested clue count is reached. The generator's own
constraint solver asserts every stored puzzle has exactly one solution; the
separate tools/verify_levels.py re-checks every puzzle with an independent
row-by-row exhaustive search.
"""

import datetime
import json
import math
import os
import random
import sys
import time

SLASH = 1
BACK = 2

CAMPAIGN_SEED = 20270117
DAILY_SEED = 20270118
DAILY_START = datetime.date(2027, 1, 1)
DAILY_COUNT = 366

CHAPTER_TITLES = [
    "First Braces",
    "The Sawpit",
    "Cross Ties",
    "The Long Shave",
    "The Keel Line",
    "Launch Tide",
]

NOTE_FLOORS = [1, 12, 26, 40, 54, 68, 80, 90]

NOTES = [
    {
        "id": "n01",
        "kicker": "FIRST BRACES / 01",
        "title": "The Damp Draft",
        "unlock_page": 0,
        "body": (
            "The packet boat sets me down at Pellhaven Slipway an hour before the last bell. "
            "The tide is out, the yard is silver with mist, and every shed smells of wet cedar. "
            "Foreman Maren Tull meets me at the gate with a lantern and a folded plan.\n\n"
            "A storm tore the tarpaulin off the drafting loft and soaked the launch frames. "
            "Each frame is a square bay, and each bay carries one diagonal brace, either a rising "
            "slash or a falling backslash. Chalk numbers at the joints count how many braces meet "
            "there. A joint with no number takes either none or two braces, never a loose end, "
            "and the braces may never close into a loop.\n\n"
            "Maren hands me the first dry sheet. 'Restore the braces before the dawn launch,' she "
            "says. 'The carpenters will cut to whatever you draw. Take your time.'"
        ),
    },
    {
        "id": "n02",
        "kicker": "FIRST BRACES / 02",
        "title": "The Chalk Joint",
        "unlock_page": 1,
        "body": (
            "The first frames are small enough to hold in one glance, and that is exactly how "
            "they trick me. I fill a square with the brace I like, not the brace the joint asks "
            "for. Three cells later a chalk number sits overfull and I have to undo the lot.\n\n"
            "Maren watches from the door without laughing. She says the old shipwrights painted "
            "the joints first and the bays after. A numbered joint with a one must release one "
            "brace. A joint with a two can be a quiet bend in the timber. A three gathers three.\n\n"
            "By the twelfth bay I stop guessing and begin reading the corners. The smallest "
            "numbers at the edge of the frame tell me where a brace must arrive before the "
            "middle of the grid even matters."
        ),
    },
    {
        "id": "n03",
        "kicker": "CROSS TIES / 03",
        "title": "The Sawpit Ledger",
        "unlock_page": 2,
        "body": (
            "At dawn the pit crew arrives and the yard fills with the ring of wedges. I work in "
            "the loft above the sawpit, where the whole floor breathes when the great saw moves.\n\n"
            "I count a pair of braces meeting at an unnumbered joint and mark it in the ledger. "
            "Maren nods. 'Two is a knot,' she says. 'Zero is a knot tied by absence. One or three "
            "with no chalk would let the timber rack loose. Four with no chalk would cross the "
            "grain and split the joint.' Four is allowed only where a chalk four sits.\n\n"
            "It is the first rule I stop forgetting. After that the larger frames open before me "
            "like drawings of doors."
        ),
    },
    {
        "id": "n04",
        "kicker": "CROSS TIES / 04",
        "title": "The Long Shave",
        "unlock_page": 3,
        "body": (
            "The apprentice from the slip crew brings me tea and asks why I cross out braces "
            "instead of drawing them. I tell her a wrong brace is not wrong until it closes a "
            "loop. A dozen lines can look perfectly honest at every joint and still chase one "
            "another around the frame for ever.\n\n"
            "She says the yard calls that a rumour, not a brace. A rumour turns back on itself. "
            "A brace has to end somewhere or carry on to the edge.\n\n"
            "I undo three more lines and find the true path. The page is all corrections and "
            "still it is the cleanest work I have done in weeks."
        ),
    },
    {
        "id": "n05",
        "kicker": "THE KEEL LINE / 05",
        "title": "The Spent Chalk",
        "unlock_page": 4,
        "body": (
            "By noon the smallest frames are behind me and the six-wide grids begin. The chalk "
            "counts grow sparser, and there are minutes when the whole yard seems to wait on a "
            "single joint at row three, column two.\n\n"
            "Maren says the crews used to sail by frames like these: quiet at the start, then "
            "all one idea. I learn to test a brace and watch which joints complain. One overfull "
            "number is enough to send me back. One unfinished joint at the end is enough to keep "
            "me there.\n\n"
            "The chalk on my fingers has worn to a pale film. I draw the next frame."
        ),
    },
    {
        "id": "n06",
        "kicker": "THE KEEL LINE / 06",
        "title": "The Keel Line",
        "unlock_page": 5,
        "body": (
            "The keel timber lies on the stocks now, long as a lane and still smelling of the "
            "forest. The launch crew has begun to grease the ways. Every frame I restore will be "
            "cut and fitted today, so there is no room left for a brace I could not defend.\n\n"
            "I work in silence. Lines meet, turn at twos, stop at ones and threes, and wherever "
            "a loop tries to close I feel it like a held breath. Undo. Turn. Begin again.\n\n"
            "At the far end of the loft Maren lifts one of the finished plans to the window. The "
            "light comes through the thin paper and every brace stands out clean."
        ),
    },
    {
        "id": "n07",
        "kicker": "LAUNCH TIDE / 07",
        "title": "The Edge of the Yard",
        "unlock_page": 6,
        "body": (
            "The seven-wide frames are the pride of the yard and the hardest to read. Clues hide "
            "at the rim where the braces must stop, and the middle looks empty enough to invent "
            "anything inside it.\n\n"
            "I find the old habit returning: read the edge first, trust the quiet joints, and let "
            "the centre settle itself. A two at the boundary is a brace passing through. A one "
            "is a brace ending. A three is a brace arriving to meet two others.\n\n"
            "Even the larger frames are finished before the tide turns. I stack them on the "
            "launch table with the earlier pages, each corner weighted under a smooth grey stone."
        ),
    },
    {
        "id": "n08",
        "kicker": "LAUNCH TIDE / 08",
        "title": "Before Launch",
        "unlock_page": 7,
        "body": (
            "The last frame is dry. I carry it down to the stocks as the sky turns from slate to "
            "milk. The crews are waiting by the keel with their tool rolls and their caps in hand.\n\n"
            "Maren checks every joint on the plan against the stack of cut braces, one corner at "
            "a time. When she reaches the last page she presses her thumb on the final chalk "
            "number and looks back at me.\n\n"
            "'No loops,' she says. 'No loose ends. Good work.' The launch bell begins to ring. "
            "The first sledges bite into the wedges and the frame shifts forward toward the water."
        ),
    },
]


# ---------------------------------------------------------------------------
# Core geometry and rules model
# ---------------------------------------------------------------------------

def vertices_table(n):
    """Return per-vertex incident cells: list of (cell_index, orientation_that_enters_vertex)."""
    vn = n + 1
    verts = [[] for _ in range(vn * vn)]
    for vr in range(vn):
        for vc in range(vn):
            inc = []
            if vr > 0 and vc > 0:
                inc.append(((vr - 1) * n + (vc - 1), BACK))
            if vr > 0 and vc < n:
                inc.append(((vr - 1) * n + vc, SLASH))
            if vr < n and vc > 0:
                inc.append((vr * n + (vc - 1), SLASH))
            if vr < n and vc < n:
                inc.append((vr * n + vc, BACK))
            verts[vr * vn + vc] = inc
    return verts


def edge_ends(n, idx, val):
    r, c = divmod(idx, n)
    vn = n + 1
    if val == SLASH:
        return (r + 1) * vn + c, r * vn + (c + 1)
    return r * vn + c, (r + 1) * vn + (c + 1)


def has_cycle_full(n, sol):
    parent = list(range((n + 1) * (n + 1)))

    def find(a):
        while parent[a] != a:
            parent[a] = parent[parent[a]]
            a = parent[a]
        return a

    for idx, val in enumerate(sol):
        a, b = edge_ends(n, idx, val)
        ra, rb = find(a), find(b)
        if ra == rb:
            return True
        parent[ra] = rb
    return False


def degrees(n, sol, verts):
    out = [0] * len(verts)
    for vid, inc in enumerate(verts):
        k = 0
        for idx, lv in inc:
            if sol[idx] == lv:
                k += 1
        out[vid] = k
    return out


def mandatory_vertices(deg):
    return [v for v, d in enumerate(deg) if d not in (0, 2)]


def make_clue_masks(n, clues):
    vn = n + 1
    masks = [0b101] * (vn * vn)  # unnumbered vertices: degree 0 or 2
    for (vr, vc, k) in clues:
        masks[vr * vn + vc] = 1 << k
    return masks


def propagate(n, verts, masks, dom):
    changed = True
    while changed:
        changed = False
        for vid, inc in enumerate(verts):
            allowed = masks[vid]
            forced = 0
            unknown = []
            for idx, lv in inc:
                d = dom[idx]
                lb = 1 if lv == SLASH else 2
                if d == lb:
                    forced += 1
                elif d == 3:
                    unknown.append((idx, lv))
                elif d == 0:
                    return False
            u = len(unknown)
            can_line = 0
            can_off = 0
            any_ok = False
            for mask in range(1 << u):
                total = forced + bin(mask).count("1")
                if (allowed >> total) & 1:
                    any_ok = True
                    for j in range(u):
                        if (mask >> j) & 1:
                            can_line |= 1 << j
                        else:
                            can_off |= 1 << j
            if not any_ok:
                return False
            for j, (idx, lv) in enumerate(unknown):
                lb = 1 if lv == SLASH else 2
                if not ((can_line >> j) & 1):
                    nd = dom[idx] & (3 ^ lb)
                elif not ((can_off >> j) & 1):
                    nd = dom[idx] & lb
                else:
                    continue
                if nd != dom[idx]:
                    if nd == 0:
                        return False
                    dom[idx] = nd
                    changed = True
    return True


def partial_cycle(n, dom):
    parent = list(range((n + 1) * (n + 1)))

    def find(a):
        while parent[a] != a:
            parent[a] = parent[parent[a]]
            a = parent[a]
        return a

    for idx, d in enumerate(dom):
        if d == 3:
            continue
        a, b = edge_ends(n, idx, d)
        ra, rb = find(a), find(b)
        if ra == rb:
            return True
        parent[ra] = rb
    return False


def count_solutions(n, clues, verts=None, limit=2):
    """Generator-side solver: domain propagation plus DFS. Returns (count capped, first)."""
    if verts is None:
        verts = vertices_table(n)
    masks = make_clue_masks(n, clues)
    dom = [3] * (n * n)
    if not propagate(n, verts, masks, dom):
        return 0, None
    if partial_cycle(n, dom):
        return 0, None
    count = 0
    first = None

    def dfs(cur):
        nonlocal count, first
        if count >= limit:
            return
        pick = -1
        for i, d in enumerate(cur):
            if d == 3:
                pick = i
                break
        if pick < 0:
            sol = list(cur)
            if not has_cycle_full(n, sol):
                if first is None:
                    first = sol
                count += 1
            return
        for bit in (1, 2):
            nd = list(cur)
            nd[pick] = bit
            if propagate(n, verts, masks, nd) and not partial_cycle(n, nd):
                dfs(nd)
            if count >= limit:
                return

    dfs(dom)
    return count, first


# ---------------------------------------------------------------------------
# Plated-solution search
# ---------------------------------------------------------------------------

def anneal_solution(n, rng, target, restarts=4, steps=5000):
    """Find an acyclic planted solution whose mandatory clue count is <= target."""
    verts = vertices_table(n)
    best = None
    restart = 0
    while restart < restarts or best is None or best[0] > target:
        restart += 1
        if restart > 12:
            break
        while True:
            sol = [rng.choice((1, 2)) for _ in range(n * n)]
            if not has_cycle_full(n, sol):
                break
        deg = degrees(n, sol, verts)
        odd = len(mandatory_vertices(deg))
        bal = abs(sol.count(SLASH) - len(sol) // 2)
        temp0 = 1.6
        for it in range(steps):
            idx = rng.randrange(n * n)
            sol[idx] = 3 - sol[idx]
            if has_cycle_full(n, sol):
                sol[idx] = 3 - sol[idx]
                continue
            deg2 = degrees(n, sol, verts)
            odd2 = len(mandatory_vertices(deg2))
            bal2 = abs(sol.count(SLASH) - len(sol) // 2)
            score = odd + 0.04 * bal
            score2 = odd2 + 0.04 * bal2
            t = temp0 * (1.0 - it / steps) + 0.05
            if score2 <= score or rng.random() < math.exp((score - score2) / t):
                odd, bal = odd2, bal2
            else:
                sol[idx] = 3 - sol[idx]
        if best is None or odd < best[0]:
            best = (odd, list(sol))
        if best[0] <= target:
            break
    if best is None:
        raise RuntimeError("anneal failed to find a solution")
    return best[1], best[0]


def make_puzzle(n, rng, target_clues, max_target_clues=None):
    if max_target_clues is None:
        max_target_clues = n * n
    target = min(target_clues, max_target_clues)
    sol, mand = anneal_solution(n, rng, target)
    verts = vertices_table(n)
    deg = degrees(n, sol, verts)
    mandatory = mandatory_vertices(deg)
    chosen = {}
    for v in mandatory:
        chosen[v] = deg[v]
    if len(chosen) < target:
        candidates = [v for v in range(len(verts)) if v not in chosen and deg[v] in (0, 2)]
        rng.shuffle(candidates)
        for v in candidates:
            if len(chosen) >= target:
                break
            chosen[v] = deg[v]
    vn = n + 1
    clues = [[v // vn, v % vn, chosen[v]] for v in sorted(chosen)]
    # Generator self-check: exactly one completion matching the planted solution.
    cnt, first = count_solutions(n, clues, verts)
    if cnt != 1 or first != sol:
        # Try to top up with extra clues if ambiguous.
        extra = [v for v in range(len(verts)) if v not in chosen]
        rng.shuffle(extra)
        while cnt != 1 and extra:
            v = extra.pop()
            chosen[v] = deg[v]
            clues = [[x // vn, x % vn, chosen[x]] for x in sorted(chosen)]
            cnt, first = count_solutions(n, clues, verts)
        if cnt != 1 or first != sol:
            raise RuntimeError("generated puzzle is not unique")
    par = sum(1 for v in sol if v == SLASH) + 2 * sum(1 for v in sol if v == BACK)
    return {
        "n": n,
        "clues": clues,
        "par": par,
        "budget": par + 10,
        "solution": sol,
    }


def floor_tier(idx):
    if idx <= 15:
        return 5
    if idx <= 45:
        return 6
    return 7


def floor_target(idx):
    if idx <= 15:
        return 12 - (idx - 1) // 5
    if idx <= 45:
        return 17 - (idx - 16) // 5
    return 20 - (idx - 46) // 7


def daily_tier(day):
    if day % 3 == 1:
        return 5
    if day % 3 == 2:
        return 6
    return 7


def daily_target(n):
    if n == 5:
        return 11
    if n == 6:
        return 15
    return 17


def build_notes():
    out = []
    for i, nd in enumerate(NOTES):
        rec = dict(nd)
        rec["floor"] = NOTE_FLOORS[i]
        out.append(rec)
    return out


def generate():
    t0 = time.time()
    floors = []
    for idx in range(1, 91):
        n = floor_tier(idx)
        target = floor_target(idx)
        rng = random.Random(CAMPAIGN_SEED + idx * 7919)
        pz = make_puzzle(n, rng, target)
        rec = {
            "id": "floor_%02d" % idx,
            "n": n,
            "index": idx,
            "chapter": (idx - 1) // 15,
            "no": (idx - 1) % 15 + 1,
            "name": "Bay %02d" % idx,
        }
        if idx in NOTE_FLOORS:
            rec["note"] = "n%02d" % (NOTE_FLOORS.index(idx) + 1)
        rec.update(pz)
        floors.append(rec)
        if idx % 10 == 0:
            print("floors", idx, "of 90", round(time.time() - t0, 1), "s", flush=True)

    daily = []
    for day in range(1, DAILY_COUNT + 1):
        date = DAILY_START + datetime.timedelta(days=day - 1)
        n = daily_tier(day)
        target = daily_target(n)
        rng = random.Random(DAILY_SEED + day * 104729)
        pz = make_puzzle(n, rng, target)
        rec = {
            "id": "daily_%s" % date.isoformat(),
            "date": date.isoformat(),
            "day": day,
            "n": n,
        }
        rec.update(pz)
        daily.append(rec)
        if day % 50 == 0:
            print("daily", day, "of 366", round(time.time() - t0, 1), "s", flush=True)

    meta = {
        "title": "Compile Errors: The Slant Yard",
        "series": "Compile Errors: Volume II",
        "book": 16,
        "campaign_count": 90,
        "daily_count": 366,
        "daily_start": "2027-01-01",
        "daily_end": "2028-01-01",
        "chapter_titles": CHAPTER_TITLES,
        "tiers": [
            {"floors": "1-15", "n": 5},
            {"floors": "16-45", "n": 6},
            {"floors": "46-90", "n": 7},
        ],
    }
    data = {
        "meta": meta,
        "chapters": [{"index": i, "title": t} for i, t in enumerate(CHAPTER_TITLES)],
        "notes": build_notes(),
        "floors": floors,
        "daily": daily,
    }
    return data


def main():
    root = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
    data = generate()
    out = os.path.join(root, "data", "levels.json")
    os.makedirs(os.path.dirname(out), exist_ok=True)
    with open(out, "w", encoding="ascii") as f:
        json.dump(data, f, ensure_ascii=True, separators=(",", ":"))
    # Summary stats
    from collections import Counter

    fc = Counter(f["n"] for f in data["floors"])
    dc = Counter(d["n"] for d in data["daily"])
    cl = Counter(len(f["clues"]) for f in data["floors"])
    cd = Counter(len(d["clues"]) for d in data["daily"])
    print("WROTE", out)
    print("floors tiers", dict(sorted(fc.items())), "daily tiers", dict(sorted(dc.items())))
    print("floor clues", dict(sorted(cl.items())))
    print("daily clues", dict(sorted(cd.items())))


if __name__ == "__main__":
    main()
