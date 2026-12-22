"""Throwaway: runs every level in the spec exactly as written there."""
import re, sys, itertools
spec = open(sys.argv[1]).read()
D = [(0,-1),(1,0),(0,1),(-1,0)]; F = {"north":0,"east":1,"south":2,"west":3}
class Fail(Exception): pass
class Robot:
    def __init__(s, rows, facing):
        assert len({len(r) for r in rows}) == 1, "ragged map"
        s.g = rows; s.f = F[facing]; s.b = set(); s.d = None; s.n = 0
        for y,r in enumerate(rows):
            for x,c in enumerate(r):
                if c == "S": s.p = (x,y)
                if c == "B": s.b.add((x,y))
                if c == "D": s.d = (x,y)
    def _ok(s, f):
        x,y = s.p[0]+D[f][0], s.p[1]+D[f][1]
        return 0<=y<len(s.g) and 0<=x<len(s.g[0]) and s.g[y][x] != "#"
    def move(s):
        if not s._ok(s.f): raise Fail("bump")
        s.p = (s.p[0]+D[s.f][0], s.p[1]+D[s.f][1])
    def turn_left(s): s.f = (s.f-1)%4
    def turn_right(s): s.f = (s.f+1)%4
    def repair(s):
        if s.p not in s.b: raise Fail("nothing broken")
        s.b.remove(s.p)
    def on_broken(s): return s.p in s.b
    def path_ahead(s): return s._ok(s.f)
def run(code, rows, facing):
    r = Robot(rows, facing)
    try: exec(code, {"robot": r, "range": range, "__builtins__": {}})
    except Fail as e: return r, str(e)
    if r.b: return r, "repairs left"
    return r, None if r.p == r.d else "not at dock"
def count(code):
    return sum(1 for l in code.splitlines() if l.strip() and l.strip() != "else:")
table = {int(m[1]): (m[2].strip(), m[3].strip()) for m in re.finditer(r"^\| (\d+) \|[^|]*\|[^|]*\|[^|]*\|([^|]*)\|([^|]*)\|$", spec, re.M) if int(m[1])<=10}
bad = 0
for sec in re.split(r"^### Level ", spec, flags=re.M)[1:]:
    n = int(sec.split(":")[0]); sec = sec.split("\n### ")[0]
    facing = re.search(r"Bolt faces (\w+)", sec)[1]
    maps = [m.split() for m in re.findall(r"```map\n(.*?)```", sec, re.S)]
    blocks = re.findall(r"```python (\w+) ?([\d,]*)\n(.*?)```", sec, re.S)
    for kind, arg, code in blocks:
        res = [run(code, m, facing) for m in maps]
        if kind == "round":
            ok = res[0][0].p == tuple(map(int, arg.split(","))) and res[0][1] != "bump"; info = res[0][0].p
        elif kind == "solution":
            mx, tidy = table[n]; c = count(code)
            ok = all(e is None for _, e in res) and (mx == "–" or c <= int(mx)) and (tidy == "–" or c == int(tidy)); info = [e for _,e in res], f"{c} blocks, max {mx}, tidy {tidy}"
        else:
            ok = all(e for _, e in res); info = [e for _,e in res]
            sol = next(c for k,_,c in blocks if k=="solution")
            if n == 7: ok &= sorted(code.split("\n")) == sorted(sol.split("\n"))
        bad += not ok
        print("OK " if ok else "BAD", n, kind, len(maps), "room(s)", info)
# Can conditional levels be beaten without conditions? Try straight-line sequences on level 8/9 rooms.
def bypass(maps, acts, maxlen):
    for L in range(1, maxlen+1):
        for combo in itertools.product(acts, repeat=L):
            code = "\n".join(f"robot.{a}()" for a in combo)
            if all(run(code, m, "east")[1] is None for m in maps): return combo
secs = {int(s.split(":")[0]): s for s in re.split(r"^### Level ", spec, flags=re.M)[1:]}
for n, acts in ((8,["move","repair"]),(9,["move","turn_right","turn_left"])):
    maps = [m.split() for m in re.findall(r"```map\n(.*?)```", secs[n], re.S)]
    print("bypass without conditions, level", n, "->", bypass(maps, acts, 11 if n==8 else 9))
print("problems:", bad)
