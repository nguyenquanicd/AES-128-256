import re,random,sys
exec(open("merged.py").read().split("MC=[[2")[0])   # maps + gmul
src_sb=src
# --- AES basics on big-endian 128-bit ints; byte j (0 = first block byte) is bits [127-8j -: 8]
def byt(x,j): return (x>>(120-8*j))&0xff
def mk(bs): 
    r=0
    for b in bs: r=(r<<8)|b
    return r
SR=[0,5,10,15,4,9,14,3,8,13,2,7,12,1,6,11]       # new[j]=old[SR[j]]
ISR=[0,13,10,7,4,1,14,11,8,5,2,15,12,9,6,3]       # new[j]=old[ISR[j]]
def shift(x,P): return mk([byt(x,P[j]) for j in range(16)])
def xt(a): 
    a<<=1
    return (a^0x11b) if a&0x100 else a
def mixc(x,M):
    out=[]
    for c in range(4):
        col=[byt(x,4*c+r) for r in range(4)]
        for r in range(4):
            y=0
            for k in range(4): y^=gmul(M[r][k],col[k])
            out.append(y)
    return mk(out)
MC=[[2,3,1,1],[1,2,3,1],[1,1,2,3],[3,1,1,2]]
IMC=[[14,11,13,9],[9,14,11,13],[13,9,14,11],[11,13,9,14]]
def mapb(x,f): return mk([f(byt(x,j)) for j in range(16)])
# --- tail models (v = S-box core output in tower basis, 16 bytes)
def tail_next(v,k,dec):
    if not dec:
        pa=shift(mapb(v,lambda b:Mo_f(b)^0x63),SR)
        x=mixc(pa,MC)^k
        return mapb(x,Min_f)
    pa=mapb(v,Mo_d)
    x=mixc(pa^k,IMC)
    xs=shift(x,ISR)
    return mapb(xs,lambda b:Min_d(b^0x63))
def tail_final(v,k,dec):
    if not dec: return shift(mapb(v,lambda b:Mo_f(b)^0x63),SR)^k
    return mapb(v,Mo_d)^k
def affine(fn,dec):
    c=fn(0,0,dec)
    A=[];B=[]
    for j in range(128):
        A.append(fn(1<<j,0,dec)^c); B.append(fn(0,1<<j,dec)^c)
    return A,B,c
def vlog_net(name,A,B,c):
    # A[j] = output pattern for input bit j of v ; build per-output-bit XOR lists
    lines=[]
    for o in range(128):
        va=[j for j in range(128) if (A[j]>>o)&1]; kb=[j for j in range(128) if (B[j]>>o)&1]
        terms=[f"v[{j}]" for j in va]+[f"k[{j}]" for j in kb]
        const=(c>>o)&1
        e=" ^ ".join(terms) if terms else "1'b0"
        if const: e=f"~({e})"
        lines.append(f"  assign {name}[{o}] = {e};")
    wa=max(sum((A[j]>>o)&1 for j in range(128)) for o in range(128)); wk=max(sum((B[j]>>o)&1 for j in range(128)) for o in range(128))
    return "\n".join(lines),wa,wk
if __name__=="__main__":
    outs=[]
    info=[]
    for nm,fn in (("next",tail_next),("fin",tail_final)):
        for dec in (0,1):
            A,B,c=affine(fn,dec)
            net,wa,wk=vlog_net(f"{nm}_{'d' if dec else 'f'}",A,B,c)
            outs.append(net); info.append((nm,dec,wa,wk))
    print("max fan-in over v / over k per output bit:",info)
    # core module (tower S-box middle) from sbox pieces
    fnsrc=open("pieces.sv").read().split("module p_in")[0]
    fn=re.search(r"module p_core\(.*?endmodule",open("pieces.sv").read(),re.S).group(0)
    comb=f"""
{fn}
module rnd_t(input wire [127:0] u, input wire [127:0] k, input wire dec, input wire fin, output wire [127:0] nxt, output wire [127:0] y);
  wire [127:0] v;
  for (genvar i=0;i<16;i++) begin: g
    p_core uc(.u(u[8*i+:8]),.v(v[8*i+:8]));
  end
  wire [127:0] next_f,next_d,fin_f,fin_d;
{chr(10).join(outs)}
  assign nxt = dec ? next_d : next_f;
  assign y   = dec ? fin_d : fin_f;
endmodule
"""
    # fix: net equations refer to v,k : inside rnd_t those names exist
    open("rnd_t.sv","w").write(comb)
    print("written rnd_t.sv",len(comb))
