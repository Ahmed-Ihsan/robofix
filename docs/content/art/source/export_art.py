"""Flattens the approved SVG artwork to absolute M/L/C/Z commands, so Flutter needs no SVG package.
Usage: python3 export_art.py screens.src.html <output folder> <comparison page.html>"""
import json,math,re,sys
import xml.etree.ElementTree as ET
src=open(sys.argv[1]).read(); out=sys.argv[2]
NUM=re.compile(r"[-+]?(?:\d+\.?\d*|\.\d+)")
def toks(d):
    i=0; cmd=None; res=[]
    N={"M":2,"L":2,"H":1,"V":1,"C":6,"S":4,"A":7,"Z":0}
    while i<len(d):
        c=d[i]
        if c in " ,\n": i+=1; continue
        if c.isalpha(): cmd=c; i+=1
        if cmd.upper()=="Z": res.append((cmd,[])); cmd=None; continue
        a=[]
        for k in range(N[cmd.upper()]):
            while d[i] in " ,\n": i+=1
            if cmd.upper()=="A" and k in(3,4): a.append(float(d[i])); i+=1; continue
            m=NUM.match(d,i); a.append(float(m[0])); i=m.end()
        res.append((cmd,a))
        if cmd=="M": cmd="L"
        if cmd=="m": cmd="l"
    return res
def arc(x1,y1,rx,ry,phi,fa,fs,x2,y2):
    p=math.radians(phi); c,s=math.cos(p),math.sin(p); dx,dy=(x1-x2)/2,(y1-y2)/2
    a,b=c*dx+s*dy,-s*dx+c*dy; l=a*a/rx/rx+b*b/ry/ry
    if l>1: rx*=math.sqrt(l); ry*=math.sqrt(l)
    q=max(0,(rx*rx*ry*ry-rx*rx*b*b-ry*ry*a*a)/(rx*rx*b*b+ry*ry*a*a)); q=math.sqrt(q)*(-1 if fa==fs else 1)
    cx_,cy_=q*rx*b/ry,-q*ry*a/rx; cx,cy=c*cx_-s*cy_+(x1+x2)/2,s*cx_+c*cy_+(y1+y2)/2
    t1=math.atan2((b-cy_)/ry,(a-cx_)/rx); t2=math.atan2((-b-cy_)/ry,(-a-cx_)/rx); dt=t2-t1
    if fs and dt<0: dt+=2*math.pi
    if not fs and dt>0: dt-=2*math.pi
    n=max(1,math.ceil(abs(dt)/(math.pi/2)-1e-9)); d=dt/n; k=4/3*math.tan(d/4); r=[]
    P=lambda u,v:(cx+rx*u*c-ry*v*s,cy+rx*u*s+ry*v*c)
    for i in range(n):
        A,B=t1+i*d,t1+(i+1)*d
        r.append(["C",*P(math.cos(A)-k*math.sin(A),math.sin(A)+k*math.cos(A)),*P(math.cos(B)+k*math.sin(B),math.sin(B)-k*math.cos(B)),*P(math.cos(B),math.sin(B))])
    return r
def flat(d):
    x=y=sx=sy=0; r=[]
    for c,a in toks(d):
        rel=c.islower(); C=c.upper(); ox,oy=(x,y) if rel else (0,0)
        if C=="Z": r.append(["Z"]); x,y=sx,sy; continue
        if C=="H": x=a[0]+ox; r.append(["L",x,y]); continue
        if C=="V": y=a[0]+oy; r.append(["L",x,y]); continue
        if C=="A": nx,ny=a[5]+ox,a[6]+oy; r+=arc(x,y,a[0],a[1],a[2],a[3],a[4],nx,ny); x,y=nx,ny; continue
        p=[v+(ox if i%2==0 else oy) for i,v in enumerate(a)]
        if C=="S": l=r[-1]; p=([2*x-l[3],2*y-l[4]] if l[0]=="C" else [x,y])+p; C="C"
        r.append([C,*p]); x,y=p[-2:]
        if C=="M": sx,sy=x,y
    return r
def shape(e):
    g=lambda k,d=0: float(e.get(k,d)); t=e.tag.split("}")[-1]
    if t=="path": return flat(e.get("d"))
    if t=="circle": x,y,r=g("cx"),g("cy"),g("r"); return flat(f"M{x-r} {y}a{r} {r} 0 1 1 {2*r} 0a{r} {r} 0 1 1 {-2*r} 0z")
    if t=="rect":
        x,y,w,h=g("x"),g("y"),g("width"),g("height"); r=min(g("rx"),w/2,h/2)
        if not r: return flat(f"M{x} {y}h{w}v{h}h{-w}z")
        return flat(f"M{x+r} {y}h{w-2*r}a{r} {r} 0 0 1 {r} {r}v{h-2*r}a{r} {r} 0 0 1 {-r} {r}h{-(w-2*r)}a{r} {r} 0 0 1 {-r} {-r}v{-(h-2*r)}a{r} {r} 0 0 1 {r} {-r}z")
def mul(m,n): a,b,c,d,e,f=m; A,B,C,D,E,F=n; return (a*A+c*B,b*A+d*B,a*C+c*D,b*C+d*D,a*E+c*F+e,b*E+d*F+f)
def tf(s):
    m=(1,0,0,1,0,0)
    for n,a in re.findall(r"(\w+)\(([^)]*)\)",s or ""):
        v=[float(z) for z in NUM.findall(a)]
        if n=="translate": m=mul(m,(1,0,0,1,v[0],v[1] if len(v)>1 else 0))
        elif n=="scale": m=mul(m,(v[0],0,0,v[-1],0,0))
        elif n=="rotate": q=math.radians(v[0]); m=mul(m,(math.cos(q),math.sin(q),-math.sin(q),math.cos(q),0,0))
        else: raise SystemExit("transform "+n)
    return m
INH=("fill","stroke","stroke-width","stroke-linecap","stroke-linejoin","opacity")
def walk(e,st,m,res):
    st={**st,**{k:e.get(k) for k in INH if e.get(k)}}; m=mul(m,tf(e.get("transform")))
    t=e.tag.split("}")[-1]
    if t in("g","svg"): [walk(c,st,m,res) for c in e]; return
    k=math.sqrt(abs(m[0]*m[3]-m[1]*m[2])); cm=[]
    for c in shape(e):
        p=c[1:]; q=[]
        for i in range(0,len(p),2): q+=[round(m[0]*p[i]+m[2]*p[i+1]+m[4],2),round(m[1]*p[i]+m[3]*p[i+1]+m[5],2)]
        cm.append([c[0],*q])
    o={"path":cm}; f=st.get("fill","#000"); s=st.get("stroke","none")
    if f!="none": o["fill"]=f
    if s!="none": o.update(stroke=s,width=round(float(st.get("stroke-width",1))*k,2),cap=st.get("stroke-linecap","butt"),join=st.get("stroke-linejoin","miter"))
    if st.get("opacity"): o["opacity"]=float(st["opacity"])
    res.append(o)
def art(x,box):
    r=[]; walk(ET.fromstring(x),{},(1,0,0,1,0,0),r); return {"box":box,"shapes":r}
A={}
for n in("bolt","broken","fixed","dock"):
    A[{"bolt":"bolt_top"}.get(n,n)]=art(re.search(rf'<g id="{n}".*?\n(?= <g id|</defs>|</svg>)',src,re.S)[0].replace("</defs>",""),[-24,-24,48,48])
A["bolt_front"]=art(re.sub(r'\$\{w\}',"200",re.search(r"const bolt=.*?`(<svg.*?</svg>)`",src,re.S)[1]),[-24,0,286,236])
json.dump(A,open(out+"/pictures.json","w"),separators=(",",":"))
P=dict(re.findall(r"(\w+):'([^']+)'",re.search(r"const P=\{(.*?)\};",src,re.S)[1]))
fill={"play","stop","tidy"}
json.dump({"box":[0,0,24,24],"icons":{k:{"path":[[c[0],*[round(v,2) for v in c[1:]]] for c in flat(d)],"filled":k in fill,"width":3 if k=="grip" else 2.3} for k,d in P.items()}},open(out+"/icons.json","w"),separators=(",",":"))
# comparison page: original beside flattened
def svg(shapes,box,w=110,cur="#14204a"):
    s="".join('<path d="%s" fill="%s" %s/>'%(" ".join(c[0]+" ".join(map(str,c[1:])) for c in o["path"]),o.get("fill","none"),f'stroke="{o["stroke"]}" stroke-width="{o["width"]}" stroke-linecap="{o["cap"]}" stroke-linejoin="{o["join"]}"' if "stroke" in o else "") for o in shapes)
    return f'<svg width="{w}" viewBox="{" ".join(map(str,box))}">{s}</svg>'
h="<body style='font:12px sans-serif;background:#fff'>"
g=re.search(r"<defs>.*?</defs>",src,re.S)[0]; h+=f'<svg width=0 height=0>{g}</svg><div>'
for n in("bolt","broken","fixed","dock"): k={"bolt":"bolt_top"}.get(n,n); h+=f'<svg width=110 viewBox="-24 -24 48 48"><use href="#{n}"/></svg>'+svg(A[k]["shapes"],A[k]["box"])
h+=re.sub(r'\$\{w\}',"200",re.search(r"const bolt=.*?`(<svg.*?</svg>)`",src,re.S)[1])+svg(A["bolt_front"]["shapes"],A["bolt_front"]["box"],200)+"</div><div>"
for k,d in P.items():
    f="#14204a" if k in fill else "none"; w=3 if k=="grip" else 2.3; a=f'fill="{f}" stroke="#14204a" stroke-width="{w}" stroke-linecap="round" stroke-linejoin="round"'
    h+=f'<span style="display:inline-block;margin:6px"><svg width=40 viewBox="0 0 24 24"><path d="{d}" {a}/></svg><svg width=40 viewBox="0 0 24 24"><path d="{" ".join(c[0]+" ".join(map(str,c[1:])) for c in flat(d))}" {a}/></svg><br>{k}</span>'
open(sys.argv[3],"w").write("<!DOCTYPE html><meta charset=utf-8>"+h)
print(len(P),"icons",{k:len(v["shapes"]) for k,v in A.items()})
