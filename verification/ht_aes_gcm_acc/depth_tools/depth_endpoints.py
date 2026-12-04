import json,sys,collections,re
name=sys.argv[1]
d=json.load(open(f"{name}.json"))
mod=d["modules"][[k for k,v in d["modules"].items() if v.get("attributes",{}).get("top")][0]]
nets={}  # bit -> names
for n,v in mod["netnames"].items():
    for i,b in enumerate(v["bits"]):
        if isinstance(b,int): nets.setdefault(b,[]).append(f"{n}[{i}]")
drv={}  # bit -> cell
seq=[];comb={}
for cn,c in mod["cells"].items():
    t=c["type"]
    isff="DFF" in t or "DLATCH" in t
    outs=[b for p,dir_ in c["port_directions"].items() if dir_=="output" for b in c["connections"][p]]
    if isff: seq.append((cn,c))
    else:
        comb[cn]=c
        for b in outs: drv[b]=cn
dep={}
def depth(b):
    if not isinstance(b,int): return 0
    if b in dep: return dep[b]
    cn=drv.get(b)
    if cn is None: dep[b]=0; return 0
    c=comb[cn]; dep[b]=-1
    ins=[x for p,dir_ in c["port_directions"].items() if dir_=="input" for x in c["connections"][p]]
    v=1+max([depth(x) for x in ins]+[0]); dep[b]=v; return v
sys.setrecursionlimit(100000)
res=collections.defaultdict(int)
for cn,c in seq:
    for p,dir_ in c["port_directions"].items():
        if dir_!="input" or p in("C","CLK","R","S","E","EN","CLR","SET"): 
            if p not in ("D","E","R","S","EN"): continue
        for b in c["connections"][p]:
            if p=="D" or p in("E","EN","R","S"):
                x=depth(b)
                nm=nets.get(c["connections"]["Q"][0],[cn])[0] if "Q" in c["connections"] else cn
                nm=re.sub(r"\[\d+\]","",nm); nm=re.sub(r"\\","",nm)
                res[nm]=max(res[nm],x)
# primary outputs
for pn,pt in mod["ports"].items():
    if pt["direction"]=="output":
        for b in pt["bits"]: res["OUT:"+pn]=max(res["OUT:"+pn],depth(b))
items=sorted(res.items(),key=lambda x:-x[1])
print("max",items[0])
for k,v in items[:int(sys.argv[2]) if len(sys.argv)>2 else 60]: print(v,k)
