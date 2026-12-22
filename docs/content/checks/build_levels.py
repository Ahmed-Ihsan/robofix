"""Builds the ten level files from the maps and programs in the specification, then replays them.
Run from the project folder: python3 docs/content/checks/build_levels.py"""
import json,re,pathlib,itertools
ROOT=pathlib.Path(__file__).resolve().parents[2]; OUT=ROOT/"content/levels"
spec=(ROOT/"superpowers/specs/2026-12-22-robofix-design.md").read_text()
def parse(code,prefix="n",blank_count=False):
    ids=itertools.count(1); nid=lambda:f"{prefix}{next(ids)}"
    lines=[(len(l)-len(l.lstrip()),l.strip()) for l in code.splitlines() if l.strip()]
    def cond(t):
        t=t.removeprefix("robot.").removesuffix("()")
        if t=="on_broken": return {"id":nid(),"type":"robot.on_broken"}
        return {"id":nid(),"type":"robot.path_clear","fields":{"direction":t.removeprefix("path_")}}
    def block(i,ind):
        out=[]
        while i<len(lines) and lines[i][0]==ind and lines[i][1]!="else:":
            t=lines[i][1]; i+=1
            if t=="pass": continue
            if t.startswith("for"):
                n={"id":nid(),"type":"core.repeat"}
                c=re.search(r"range\((\d|\?)\)",t)[1]
                if c!="?": n["fields"]={"count":int(c)}
                b,i=block(i,ind+4); n["bodies"]={"body":b}
            elif t.startswith("if"):
                n={"id":nid(),"type":"core.if"}; n["inputs"]={"condition":cond(t[3:-1])}
                b,i=block(i,ind+4); n["bodies"]={"then":b}
                if i<len(lines) and lines[i]==(ind,"else:"):
                    n["type"]="core.if_else"; b,i=block(i+1,ind+4); n["bodies"]["else"]=b
            else:
                a=t.removeprefix("robot.").removesuffix("()"); n={"id":nid(),"type":"robot."+a.split("_")[0]}
                if a.startswith("turn"): n["fields"]={"direction":a.split("_")[1]}
            out.append(n)
        return out,i
    return {"schemaVersion":1,"body":block(0,0)[0],"definitions":[]}
M,T,R,L,I,E="robot.move","robot.turn","robot.repair","core.repeat","core.if","core.if_else"
B="robot.on_broken"; A={"type":"robot.path_clear","allow":{"direction":["ahead"]}}
META={1:("sequence",[M]),2:("actions",[M,R]),3:("turning",[M,T,R]),4:("debugging",[M,T,R]),5:("repeat",[M,L]),6:("repeat",None),7:("patterns",[]),8:("if",[M,R,L,I,B]),9:("if_else",[M,T,L,E,A]),10:("combining",[M,T,R,L,I,E,B,A])}
ex=lambda c:{"kind":"example","program":parse(c,"h")}
SHOW={1:ex("robot.move()"),2:ex("robot.move()\nrobot.move()\nrobot.repair()"),3:ex("robot.move()\nrobot.turn_right()\nrobot.move()"),
4:{"kind":"highlight","node":"n4"},5:ex("for step in range(?):\n    robot.move()"),6:{"kind":"robot_at"},
7:{"kind":"place","moves":[{"node":"n4","parent":"n1","body":"body","index":0},{"node":"n5","parent":"n1","body":"body","index":1}]},
8:ex("for step in range(?):\n    robot.move()\n    if robot.on_broken():\n        pass"),
9:ex("for step in range(?):\n    if robot.path_ahead():\n        robot.move()\n    else:\n        pass"),
10:ex("for step in range(?):\n    if robot.path_ahead():\n        robot.move()\n    else:\n        robot.turn_right()")}
HINT_AT=[((2,1),"south"),((1,1),"south"),((1,1),"east")]
table={int(m[1]):(m[2].strip(),m[3].strip(),m[4].strip()) for m in re.finditer(r"^\| (\d+) \|[^|]*\|[^|]*\|([^|]*)\|([^|]*)\|([^|]*)\|$",spec,re.M)}
for sec in re.split(r"^### Level ",spec,flags=re.M)[1:]:
    n=int(sec.split(":")[0]); sec=sec.split("\n### ")[0]; facing=re.search(r"Bolt faces (\w+)",sec)[1]; concept,pal=META[n]; task,mx,tidy=table[n]
    d={"schemaVersion":1,"id":f"w1_l{n:02}","task":task.lower(),"concept":concept,"textKey":f"w1_l{n:02}","rooms":[{"map":m.split(),"facing":facing} for m in re.findall(r"```map\n(.*?)```",sec,re.S)]}
    code={k:c for k,_,c in re.findall(r"```python (\w+) ?([\d,]*)\n(.*?)```",sec,re.S)}
    if n==6: d["rounds"]=[{"program":parse(c),"answer":[int(v) for v in a.split(",")],"hintAt":{"tile":list(t),"facing":f}} for (a,c),(t,f) in zip(re.findall(r"```python round ([\d,]+)\n(.*?)```",sec,re.S),HINT_AT)]
    else:
        d.update(goals=["all_repaired","at_dock"],palette=pal)
        if mx!="–": d["maxBlocks"]=int(mx)
        if tidy!="–": d["tidyBlocks"]=int(tidy)
        d["starter"]=parse(code.get("starter","")); d["solution"]=parse(code["solution"])
    d["hints"]=[{},{},{"show":SHOW[n]}]
    (OUT/f"w1_l{n:02}.json").write_text(json.dumps(d,ensure_ascii=False,indent=2)+"\n")
# ---- replay the written files ----
D=[(0,-1),(1,0),(0,1),(-1,0)]; F=["north","east","south","west"]
class Bad(Exception): pass
def play(p,room):
    g=room["map"]; f=F.index(room["facing"]); br=set(); dock=None
    for y,r in enumerate(g):
        for x,c in enumerate(r):
            if c=="S": pos=(x,y)
            if c=="B": br.add((x,y))
            if c=="D": dock=(x,y)
    free=lambda k:(lambda x,y:0<=y<len(g) and 0<=x<len(g[0]) and g[y][x]!="#")(pos[0]+D[k][0],pos[1]+D[k][1])
    def go(ns):
        nonlocal pos,f
        for q in ns:
            t=q["type"]; fl=q.get("fields",{})
            if t==M:
                if not free(f): raise Bad("bumped")
                pos=(pos[0]+D[f][0],pos[1]+D[f][1])
            elif t==T: f=(f+(1 if fl["direction"]=="right" else 3))%4
            elif t==R:
                if pos not in br: raise Bad("nothing_to_repair")
                br.remove(pos)
            elif t==L: [go(q["bodies"]["body"]) for _ in range(fl["count"])]
            else:
                c=q["inputs"]["condition"]; ok=pos in br if c["type"]==B else free((f+{"ahead":0,"left":3,"right":1}[c["fields"]["direction"]])%4)
                go(q["bodies"]["then"] if ok else q["bodies"].get("else",[]))
    try: go(p["body"])
    except Bad as e: return str(e),pos,F[f]
    return ("repairs_left" if br else "ok" if pos==dock else "not_at_dock"),pos,F[f]
def nodes(ns):
    for q in ns:
        yield q
        yield from q.get("inputs",{}).values()
        for b in q.get("bodies",{}).values(): yield from nodes(b)
def depth(ns): return max((1+max((depth(b) for b in q.get("bodies",{}).values()),default=0) for q in ns),default=0)
for p in sorted(OUT.glob("*.json")):
    d=json.loads(p.read_text())
    if d["task"]=="predict":
        for r in d["rounds"]:
            assert play(r["program"],d["rooms"][0])[1]==tuple(r["answer"])
            q=json.loads(json.dumps(r["program"])); q["body"]=q["body"][:1]; q["body"][0]["fields"]["count"]=1; _,pos,f=play(q,d["rooms"][0])
            assert (list(pos),f)==(r["hintAt"]["tile"],r["hintAt"]["facing"]); print(d["id"],"round ok",r["answer"],"hint",pos,f)
        continue
    s=[play(d["solution"],r)[0] for r in d["rooms"]]; st=[play(d["starter"],r)[0] for r in d["rooms"]]
    assert set(s)=={"ok"} and "ok" not in st,(d["id"],s,st)
    al={(e if isinstance(e,str) else e["type"]) for e in d["palette"]}|{q["type"] for q in nodes(d["starter"]["body"])}
    assert all(q["type"] in al for q in nodes(d["solution"]["body"])); ids=[q["id"] for q in nodes(d["solution"]["body"])]; assert len(ids)==len(set(ids))
    print(d["id"],"solution",s,"starter",st,"depth",depth(d["solution"]["body"]))
