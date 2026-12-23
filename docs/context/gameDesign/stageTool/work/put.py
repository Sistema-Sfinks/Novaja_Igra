# 게임에 넣기. 기준 커밋과 게임 파일이 같을 때만. 사용: put.py <기준 커밋>
import sys,subprocess,os,shutil
sys.stdout.reconfigure(encoding="utf-8")
N=os.path.dirname(os.path.abspath(__file__)).replace("\\","/"); D=N+"/dev2"; G="C:/Users/User/Documents/GodotProjects/Novaja_Igra"; base=sys.argv[1]
run=lambda *a: subprocess.run(["git","-C",D,"-c","core.quotepath=false",*a],capture_output=True).stdout
L=[l.split("\t") for l in run("diff","--name-status","--no-renames",base,"HEAD").decode("utf-8").splitlines()]; L=[(s,f) for s,f in L if not os.path.basename(f).startswith("zz_")]
norm=lambda b,f: b if f.endswith((".png",".wav",".ogg",".mp3")) else b.replace(b"\r\n",b"\n")
bad=[]
for st,f in L:
    g=G+"/"+f; now=open(g,"rb").read() if os.path.exists(g) else None; old=None if st=="A" else run("show",f"{base}:{f}")
    if (now is None)!=(old is None) or (now is not None and norm(now,f)!=norm(old,f)): bad.append((st,f))
print("목록",len(L),"충돌",len(bad),bad[:12],"지울 것",[f for s,f in L if s=="D"])
if not bad:
    for st,f in L:
        if st!="D": os.makedirs(os.path.dirname(G+"/"+f),exist_ok=True); shutil.copyfile(D+"/"+f,G+"/"+f)
    print("넣음"); print("\n".join(s+" "+f for s,f in L if not f.endswith(".import")))
