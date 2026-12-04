import json,sys,re,collections
name,target=sys.argv[1],sys.argv[2]
d=json.load(open(f"{name}.json"))
mod=d["modules"][[k for k,v in d["modules"].items() if v.get("attributes",{}).get("top")][0]]
nets={}
for n,v in mod["netnames"].items():
    for i,b in enumerate(v["bits"]):
        if isinstance(b,int): nets.setdefault(b,[]).append(f"{n}[{i}]")
def nm(b):
    l=[x for x in nets.get(b,[]) if not x.startswith("$")]
    return (l or nets.get(b,["?"]))[0]
drv={};comb={};seq=[]
for cn,c in mod["cells"].items():
    t=c["type"]
    outs=[b for p,dd in c["port_directions"].items() if dd=="output" for b in c["connections"][p]]
    if "DFF" in t: seq.append((cn,c))
    else:
        comb[cn]=c
        for b in outs: drv[b]=cn
sys.setrecursionlimit(100000)
dep={};back={}
def depth(b):
    if not isinstance(b,int): return 0
    if b in dep: return dep[b]
    cn=drv.get(b)
    if cn is None: dep[b]=0; return 0
    c=comb[cn]; dep[b]=-1
    ins=[x for p,dd in c["port_directions"].items() if dd=="input" for x in c["connections"][p]]
    best=None;bv=-1
    for x in ins:
        v=depth(x)
        if v>bv: bv=v;best=x
    dep[b]=1+bv; back[b]=(cn,best); return dep[b]
# find FF whose Q net name matches target
cands=[]
for cn,c in seq:
    q=c["connections"]["Q"][0]
    if target in " ".join(nets.get(q,[])) :
        cands.append((max(depth(b) for p in("D","E") if p in c["connections"] for b in c["connections"][p]),cn,c))
cands.sort(key=lambda x:-x[0])
v,cn,c=cands[0]
print("endpoint",cn,"depth",v)
# choose worst input
b=max([b for p in("D","E") if p in c["connections"] for b in c["connections"][p]],key=depth)
chain=[]
while b in back:
    cn2,x=back[b]
    chain.append((comb[cn2]["type"],nm(b)))
    b=x
print("start:",nm(b))
for t,n in reversed(chain): print(" ",t,n)
