import sys
sys.argv=["x"]
exec(open("tower.py").read().split('if __name__=="__main__":')[0])
SB=[0]*256
# AES sbox
p=q=1
while True:
    p=p^((p<<1)&0xff)^(0x1b if p&0x80 else 0)
    q^=q<<1;q^=q<<2;q^=q<<4;q&=0xff
    if q&0x80:q^=0x09
    x=q^((q<<1|q>>7)&0xff)^((q<<2|q>>6)&0xff)^((q<<3|q>>5)&0xff)^((q<<4|q>>4)&0xff)
    SB[p]=(x^0x63)&0xff
    if p==1:break
SB[0]=0x63
key=bytes(range(16)); pt=mk(range(0x00,0x100,0x11)) if False else int("00112233445566778899aabbccddeeff",16)
w=[list(key[4*i:4*i+4]) for i in range(4)]
rc=1
for i in range(4,44):
    t=w[i-1][:]
    if i%4==0:
        t=t[1:]+t[:1]; t=[SB[b] for b in t]; t[0]^=rc; rc=xt(rc)
    w.append([a^b for a,b in zip(w[i-4],t)])
rk=[mk(sum((w[4*r+c] for c in range(4)),[])) for r in range(11)]
# reference encryption to get ct
def enc(pt):
    s=pt^rk[0]
    for r in range(1,11):
        s=mapb(s,lambda b:SB[b]); s=shift(s,SR)
        if r<10: s=mixc(s,MC)
        s^=rk[r]
    return s
ct=enc(pt); print("ct",hex(ct)); assert ct==int("69c4e0d86a7b0430d8cdb78070b4c55a",16)
# tower walk in python via the tail models (checks the models)
u=mapb(pt^rk[0],Min_f)
def core(u): # tower inversion then v: use RTL p_core semantics via S-box identity: v is tower value whose Mo gives sbox; find by brute force table
    return u
# build tower table: v=core(u) for all u via matching: Mo_f(v)^63 == SB[x] with u=Min_f(x)
core_tab={}
for x in range(256): 
    uu=Min_f(x)
    for v in range(256):
        if Mo_f(v)^0x63==SB[x]: core_tab[uu]=v;break
assert len(core_tab)==256
# dec core table: u=Min_d(y^63) where y is sbox-output..., v with Mo_d(v)==SBinv[x]
SBi=[0]*256
for i in range(256): SBi[SB[i]]=i
core_tab_d={}
for x in range(256):
    uu=Min_d(x^0x63)
    for v in range(256):
        if Mo_d(v)==SBi[x]: core_tab_d[uu]=v;break
assert len(core_tab_d)==256
def corew(u,tab): return mapb(u,lambda b:tab[b])
for r in range(1,10): u=tail_next(corew(u,core_tab),rk[r],0)
y=tail_final(corew(u,core_tab),rk[10],0); print("py tower enc",hex(y)); assert y==ct
ud=mapb(shift(ct^rk[10],ISR),lambda b:Min_d(b^0x63))
for r in range(9,0,-1): ud=tail_next(corew(ud,core_tab_d),rk[r],1)
yd=tail_final(corew(ud,core_tab_d),rk[0],1); print("py tower dec",hex(yd)); assert yd==pt
# testbench
tb=["module tb; reg [127:0] u,k; reg dec,fin; wire [127:0] nxt,y; rnd_t d(.u(u),.k(k),.dec(dec),.fin(fin),.nxt(nxt),.y(y)); integer r; initial begin"]
tb.append(f" dec=0; fin=0; u=128'h{u0:032x};" if False else f" dec=0; fin=0; u=128'h{mapb(pt^rk[0],Min_f):032x};")
for r in range(1,10): tb.append(f" k=128'h{rk[r]:032x}; #1; u=nxt;")
tb.append(f" k=128'h{rk[10]:032x}; #1; $display(\"ENC %h\", y);")
tb.append(f" dec=1; u=128'h{mapb(shift(ct^rk[10],ISR),lambda b:Min_d(b^0x63)):032x};")
for r in range(9,0,-1): tb.append(f" k=128'h{rk[r]:032x}; #1; u=nxt;")
tb.append(f" k=128'h{rk[0]:032x}; #1; $display(\"DEC %h\", y); $finish; end endmodule")
open("tb_t.sv","w").write("\n".join(tb))
print("EXPECT enc",hex(ct)[2:],"dec",hex(pt)[2:])
