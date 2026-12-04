import subprocess,sys,os,re
R="C:/HQuan/102_MyGithub/AES-128-256/rtl/ht_aes128_256/"
files=[R+f for f in "m_aes128_256_sbox.sv m_aes128_256_key_expand.sv m_aes128_256_key_expand_iter.sv m_aes128_256_aes_round.sv m_aes128_256_pipe_lane.sv m_aes128_256_iter_lane.sv m_aes128_256_lane_array.sv m_aes128_256_batch_core.sv m_aes128_256_batch_top.sv".split()]
top=sys.argv[1]; flow=sys.argv[2]; cp=" ".join(f"-chparam {a.split('=')[0]} {a.split('=')[1]}" for a in sys.argv[3:])
rd="; ".join(f"read_verilog -sv {f}" for f in files)
scr=os.path.abspath("abcscr.txt").replace("\\","/")
abc="abc -g AND,NAND,OR,NOR,XOR,XNOR,ANDNOT,ORNOT,MUX" + (f" -script {scr}" if flow=="d" else "")
s=f"{rd}; hierarchy -top {top} {cp}; synth -top {top} -flatten; {abc}; opt_clean; stat; ltp -noff"
env=dict(os.environ); td=os.path.abspath("tmpm"+str(os.getpid())); os.makedirs(td,exist_ok=True); env["TMP"]=td;env["TEMP"]=td
env["PATH"]="C:/Tools/oss-cad-suite/bin;C:/Tools/oss-cad-suite/lib;"+env["PATH"]
p=subprocess.run(["C:/Tools/oss-cad-suite/bin/yosys.exe","-p",s],capture_output=True,text=True,env=env)
o=p.stdout
n=sum(int(m.group(1)) for m in re.finditer(r"^\s+(\d+)\s+\$_(?!.*DFF)\w+_\s*$",o,re.M))
d=re.search(r"length=(\d+)",o)
print(top,sys.argv[2:],"cells",n,"depth",d.group(1) if d else p.stdout[-500:]+p.stderr[-500:])
