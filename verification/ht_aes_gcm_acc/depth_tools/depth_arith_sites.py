import subprocess,os,json,re,collections,sys
RTL="C:/HQuan/102_MyGithub/AES-128-256/rtl/ht_aes_gcm_acc"
P="PARA_AES_ARCH=1 PARA_AES_SBOX_IMPL=1 PARA_AES_RND_SPLIT=1 PARA_AES_KEY_EXP_ITER=1 PARA_GHASH_ARCH=0 PARA_GHASH_DIGIT_W=8".split()
g=" ".join(f"-G {a}" for a in P)
js=os.path.abspath("coarse.json")
s=f"plugin -i slang; read_slang -f {RTL}/filelist.f --top m_aesgcm_acc_apb_top {g}; hierarchy -top m_aesgcm_acc_apb_top; proc; flatten; opt_expr; opt_clean; wreduce; peepopt; opt_clean; alumacc; opt_clean; write_json {js}"
env=dict(os.environ); env["PATH"]="C:/Tools/oss-cad-suite/bin;C:/Tools/oss-cad-suite/lib;"+env["PATH"]
p=subprocess.run(["C:/Tools/oss-cad-suite/bin/yosys.exe","-p",s],capture_output=True,text=True,cwd=RTL,env=env)
print("rc",p.returncode, p.stdout[-300:] if p.returncode else "")
d=json.load(open(js))
mod=d["modules"][[k for k,v in d["modules"].items() if v.get("attributes",{}).get("top")][0]]
rows=[]
for cn,c in mod["cells"].items():
    t=c["type"]
    if t in ("$alu","$macc","$lt","$le","$ge","$gt","$add","$sub","$mul","$shl","$shr","$sshr","$div","$mod","$neg"):
        pr=c["parameters"]
        wa=int(str(pr.get("A_WIDTH","0")),2); wb=int(str(pr.get("B_WIDTH","0")),2) if "B_WIDTH" in pr else 0; wy=int(str(pr.get("Y_WIDTH","0")),2)
        w=max(wa,wb,wy)
        if t=="$macc": w=wy
        if w>=8: rows.append((w,t,c.get("attributes",{}).get("src","?"),cn))
rows.sort(key=lambda x:(-x[0],x[2]))
seen=set()
for w,t,src,cn in rows:
    k=(t,src)
    if k in seen: continue
    seen.add(k)
    print(w,t,src.replace("C:/HQuan/102_MyGithub/AES-128-256/rtl/","")[:80])
print(len(rows))
