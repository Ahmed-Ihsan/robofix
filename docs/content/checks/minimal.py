"""Throwaway: exhaustively search for programs shorter than the tidy number."""
import re,sys,runpy,functools
sys.argv=[sys.argv[0],sys.argv[1]]
g=runpy.run_path(sys.argv[0].replace("minimal","check_levels"),run_name="x"); Robot,Fail,spec=g["Robot"],g["Fail"],g["spec"]
PAL={1:"m",2:"mr",3:"mtr",4:"mtr",5:"mR",8:"mrRi",9:"mtRe",10:"mtrRie"}
CON={8:["on_broken"],9:["path_ahead"],10:["on_broken","path_ahead"]}
def progs(n):
    acts=[("move",)]+([("turn_left",),("turn_right",)] if "t" in PAL[n] else [])+([("repair",)] if "r" in PAL[n] else [])
    @functools.lru_cache(None)
    def seq(k):
        if k==0: return [()]
        out=[]
        for f in range(1,k+1):
            for s in one(f):
                for rest in seq(k-f): out.append((s,)+rest)
        return out
    @functools.lru_cache(None)
    def one(k):
        if k==1: return list(acts)
        o=[]
        if "R" in PAL[n]: o+=[("rep",c,b) for c in range(2,10) for b in seq(k-1)]
        if "i" in PAL[n]: o+=[("if",c,b,()) for c in CON[n] for b in seq(k-1)]
        if "e" in PAL[n]: o+=[("if",c,a,b) for c in CON[n] for i in range(k) for a in seq(i) for b in seq(k-1-i)]
        return o
    return seq
def ex(p,r):
    for s in p:
        if s[0]=="rep":
            for _ in range(s[1]): ex(s[2],r)
        elif s[0]=="if": ex(s[2] if getattr(r,s[1])() else s[3],r)
        else: getattr(r,s[0])()
def ok(p,maps,f):
    for m in maps:
        r=Robot(m,f)
        try: ex(p,r)
        except Fail: return False
        if r.b or r.p!=r.d: return False
    return True
for sec in re.split(r"^### Level ",spec,flags=re.M)[1:]:
    n=int(sec.split(":")[0])
    if n not in PAL: continue
    sec=sec.split("\n### ")[0]; f=re.search(r"Bolt faces (\w+)",sec)[1]
    maps=[m.split() for m in re.findall(r"```map\n(.*?)```",sec,re.S)]; tidy=int(g["table"][n][1]); s=progs(n); tot=0; best=None
    for k in range(1,tidy):
        for p in s(k):
            tot+=1
            if ok(p,maps,f): best=(k,p); break
        if best: break
    print("level",n,"tidy",tidy,"checked",tot,"shorter:",best)
