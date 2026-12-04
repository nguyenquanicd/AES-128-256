import subprocess,sys,os,json,re,collections
name=sys.argv[1]; top=sys.argv[2]
pars=sys.argv[3:]
RTL="C:/HQuan/102_MyGithub/AES-128-256/rtl/ht_aes_gcm_acc"
g=" ".join(f"-G {a}" for a in pars)
js=os.path.abspath(f"{name}.json")
ABCD=os.environ.get("ABCD","")
script=(f"plugin -i slang; read_slang -f {RTL}/filelist.f --top {top} {g}; hierarchy -top {top}; "
        f"synth -top {top} -flatten -run :fine; techmap -map +/techmap.v -map +/choices/kogge-stone.v; synth -top {top} -flatten -run fine:; abc -g AND,NAND,OR,NOR,XOR,XNOR,ANDNOT,ORNOT,MUX "+ABCD+f"; opt_clean; write_json {js}")
td=os.path.abspath("tmp_"+name); os.makedirs(td,exist_ok=True)
env=dict(os.environ); env["TMP"]=td; env["TEMP"]=td; env["PATH"]="C:/Tools/oss-cad-suite/bin;C:/Tools/oss-cad-suite/lib;"+env["PATH"]
p=subprocess.run(["C:/Tools/oss-cad-suite/bin/yosys.exe","-p",script],capture_output=True,text=True,cwd=RTL,env=env)
open(f"{name}.log","w").write(p.stdout+p.stderr)
print(name,"rc",p.returncode,flush=True)
