import re,math
src=open("C:/HQuan/102_MyGithub/AES-128-256/rtl/ht_aes128_256/m_aes128_256_sbox.sv").read()
def getmap(name):
    m=re.search(r"function automatic logic \[7:0\] "+name+r"\(.*?endfunction",src,re.S).group(0)
    rows={}
    for mm in re.finditer(r"w_mat\[(\d)\] = ([^;]+);",m):
        rows[int(mm.group(1))]=[int(x) for x in re.findall(r"i_value\[(\d)\]",mm.group(2))]
    def f(x):
        y=0
        for r,idx in rows.items():
            b=0
            for i in idx: b^=(x>>i)&1
            y|=b<<r
        return y
    return f
Min_f=getmap("f_map_in_fwd");Min_d=getmap("f_map_in_dec");Mo_f=getmap("f_map_out_fwd");Mo_d=getmap("f_map_out_dec")
def xt(a): 
    a<<=1
    return (a^0x11b)&0xff if a&0x100 else a
def mul(a,b):
    r=0
    while b:
        if b&1:r^=a
        a=xt(a) if a&0x80 or True else a
        b>>=1
    return r
def gmul(a,b):
    r=0
    for i in range(8):
        if (b>>i)&1: r^=a
        a=((a<<1)^0x11b) if a&0x80 else a<<1
        a&=0xff
    return r
MC=[[2,3,1,1],[1,2,3,1],[1,1,2,3],[3,1,1,2]]
IMC=[[14,11,13,9],[9,14,11,13],[13,9,14,11],[11,13,9,14]]
def colmap(M,f_in,f_out):
    # input: 4 bytes in tower basis v (column), output: 4 bytes after f_out -> M -> f_in, per output bit supports over 32 bits
    sup=[[0]*32 for _ in range(32)]
    def run(bits):
        v=[(bits>>(8*i))&0xff for i in range(4)]
        a=[f_out(x) for x in v]
        o=[]
        for r in range(4):
            y=0
            for c in range(4): y^=gmul(M[r][c],a[c])
            o.append(f_in(y))
        return sum(o[i]<<(8*i) for i in range(4))
    for j in range(32):
        out=run(1<<j)
        for k in range(32):
            if (out>>k)&1: sup[k][j]=1
    return [sum(r) for r in sup]
ident=lambda x:x
for name,M,fin,fo in [("enc merged (outmap, MC, next inmap)",MC,Min_f,Mo_f),("dec merged (outmap, IMC, next inmap)",IMC,Min_d,Mo_d),("enc without next in-map (outmap, MC)",MC,ident,Mo_f),("dec without next in-map (outmap, IMC)",IMC,ident,Mo_d)]:
    w=colmap(M,fin,fo); mx=max(w)
    print(f"{name}: max fan-in {mx}, min {min(w)}, xor depth {math.ceil(math.log2(mx))}")
