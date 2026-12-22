"""Throwaway check of the step rule: frames, outcomes, eager hidden work.

The real engine and execution_test.dart are right if they disagree with this
model. It still shows an empty block and the next block's check as one step.
"""
import itertools
class Frame:
    def __init__(s,node): s.node=node; s.stage=0; s.received=None
class BodyFrame:
    def __init__(s,nodes): s.nodes=nodes; s.i=0
def mv(f): 
    if f.stage==0: f.stage=1; return ("perform","move")
    return ("done",)
def act(name):
    def r(f):
        if f.stage==0: f.stage=1; return ("perform",name)
        return ("done",)
    return r
def ask(name):
    def r(f):
        if f.stage==0: f.stage=1; return ("ask",name)
        return ("done",f.received)
    return r
def rep(f):
    if f.stage<f.node["n"]: f.stage+=1; return ("body","body")
    return ("done",)
def iff(f):
    if f.stage==0: f.stage=1; return ("eval","condition")
    if f.stage==1:
        f.stage=2
        if f.received: return ("body","then")
        if "else" in f.node["bodies"]: return ("body","else")
    return ("done",)
def whl(f):
    if f.stage==0: f.stage=1; return ("eval","condition")
    f.stage=0; return ("body","body") if f.received else ("done",)
def jump(f):
    if f.stage==0: f.stage=1; return ("ask","clear")
    if f.stage==1:
        f.stage=2
        if f.received: return ("perform","move")
    return ("done",)
EX={"jump":jump,"move":act("move"),"right":act("right"),"repair":act("repair"),"repeat":rep,"if":iff,"while":whl,"broken":ask("broken"),"clear":ask("clear")}
class Exec:
    def __init__(s,prog,w,limit=2000): s.w=w; s.stack=[BodyFrame(prog)]; s.status="ready"; s.count=0; s.limit=limit; s.pending=None
    def _next(s):
        """Advance hidden work until the next visible thing; returns it without doing it."""
        while True:
            if not s.stack: return ("finish",)
            top=s.stack[-1]
            if isinstance(top,BodyFrame):
                if top.i<len(top.nodes): return ("start",top.nodes[top.i])
                s.stack.pop(); continue
            s.count+=1
            if s.count>s.limit: return ("limit",top.node["id"])
            o=EX[top.node["type"]](top)
            if o[0]=="body": s.stack.append(BodyFrame(top.node["bodies"][o[1]])); continue
            if o[0]=="done":
                s.stack.pop(); continue
            return (o[0],top)+o[1:]
    def _value(s,node):
        f=Frame(node)
        while True:
            s.count+=1; o=EX[node["type"]](f)
            if o[0]=="ask": f.received=s.w.query(o[1])
            else: return o[1]
    def step(s):
        if s.status in("finished","failed"): return []
        s.status="running"; ev=[]; started=False
        v=s.pending or s._next(); s.pending=None
        while True:
            k=v[0]
            if k=="finish": s.status="finished"; ev.append("finished"); return ev
            if k=="limit": s.status="failed"; ev.append(("failed","too_many_steps",v[1])); return ev
            if k=="start":
                if started: s.pending=v; return ev
                top=s.stack[-1]; top.i+=1; s.stack.append(Frame(v[1])); ev.append(("start",v[1]["id"])); started=True; v=s._next(); continue
            if k=="perform":
                r=s.w.perform(v[2])
                if r: s.status="failed"; ev.append(("failed",r,v[1].node["id"])); return ev
                ev.append(("world",v[2]))
            if k=="ask":          # a statement asks the world directly: hidden, no event
                v[1].received=s.w.query(v[2]); v=s._next(); continue
            if k=="eval":
                f=v[1]; f.received=s._value(f.node["inputs"][v[2]]); ev.append(("cond",f.node["id"],f.received))
            v=s._next()          # look ahead
            if v[0] in("finish","limit"): continue
            s.pending=v; return ev
class W:
    def __init__(s,row): s.r=row; s.x=0; s.b={i for i,c in enumerate(row) if c=="B"}
    def perform(s,c):
        if c=="move":
            if s.x+1>=len(s.r): return "bumped"
            s.x+=1
        if c=="repair":
            if s.x not in s.b: return "nothing_to_repair"
            s.b.remove(s.x)
    def query(s,q): return s.x in s.b if q=="broken" else s.x+1<len(s.r)
_id=itertools.count(1)
def N(t,**k): return dict(id=f"n{next(_id)}",type=t,**k)
def run(p,w,limit=2000):
    e=Exec(p,w,limit); steps=[]
    while e.status not in("finished","failed"): steps.append(e.step())
    return steps,e
s,e=run([N("move"),N("move")],W("S.D")); print("L1",s)
r=N("repeat",n=6,bodies={"body":[N("move"),N("if",inputs={"condition":N("broken")},bodies={"then":[N("repair")]})]})
for row in("SB.B..D","S.B.BBD"):
    w=W(row); s,e=run([r],w); print("L8",row,"steps",len(s),"count",e.count,"end",w.x,w.b,"first4",s[:4],"last",s[-1])
s,e=run([N("while",inputs={"condition":N("clear")},bodies={"body":[N("move")]})],W("S..")); print("while",s)
s,e=run([N("while",inputs={"condition":N("clear")},bodies={"body":[]})],W("S..")); print("endless",len(s),e.count,s[-1])
s,e=run([N("repeat",n=9,bodies={"body":[]})],W("S.D")); print("empty repeat",s,e.count)
s,e=run([N("move"),N("repair"),N("repair")],W("SB")); print("twice",s)
s,e=run([],W("SD")); print("empty",s)

s,e=run([N("jump"),N("jump")],W("S.")); print("statement asks",s,e.w.x)
