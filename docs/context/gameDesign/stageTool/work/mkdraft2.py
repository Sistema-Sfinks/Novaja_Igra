import subprocess,os,re,sys
N=sys.argv[1]; DEV=N+"/dev2"; O="C:/Users/User/AppData/Local/Temp/claude/s/135139185952/scratchpad/mkdraft.py"; OUT="C:/Users/User/Documents/GodotProjects/Novaja_Igra/docs/context/gameDesign/draft2"
def raw(*a): return subprocess.run(["git","-C",DEV,"-c","core.quotepath=false","-c","core.safecrlf=false",*a],capture_output=True).stdout
def g(*a): return raw(*a).decode("utf-8").replace("\r\n","\n")
s=open(O,encoding="utf-8").read(); exec(s[s.index("def active(t)"):s.index("def blocks(")]+s[s.index("def parse(t)"):s.index("texts={}")]); exec(open(N+"/draft2text.py",encoding="utf-8").read())
steps=["1_wall","2_hitMark","3_tutorial","4_result","5_branch","6_support","7_chase","8_sound"]; c={k:g("log","--format=%H","--grep=^%s$"%k,"-1").strip() for k in steps}; prev=g("log","--format=%H","--grep=^base$","-1").strip(); D=("battle","events","global","assets")
os.makedirs(OUT+"/patches",exist_ok=True); open(OUT+"/.gdignore","w").close()
for k in steps:
    cur=c[k]; open(OUT+"/patches/"+k+".patch","wb").write(raw("diff","--binary","--full-index",prev,cur,"--",*D))
    fs=[f for f in g("diff","--name-only",prev,cur,"--",*D).split("\n") if f]; code=[f for f in fs if f.endswith((".gd",".gdshader",".tscn"))]; pics=sorted({os.path.dirname(f)+"/"+os.path.basename(f) for f in fs if f.endswith((".png",".wav"))})
    md=T[k].strip()+"\n\n## 코드\n> `patches/%s.patch`에 이 단계에서 바뀌는 것이 그림까지 모두 들어 있다. `code/%s/`에는 이 단계까지 끝난 스크립트가 있다. 새 함수는 옛 코드를 묶은 `\"\"\"`보다 **위에** 넣어야 켜진다.\n"%(k,k)
    if pics: md+="\n**같이 들어가는 파일:** "+", ".join("`%s`"%os.path.basename(p) for p in pics)+" (`"+"`, `".join(sorted({os.path.dirname(p)+"/" for p in pics}))+"`)\n"
    for f in code:
        full=g("show",cur+":"+f); old=g("show",prev+":"+f); dst=OUT+"/code/"+k+"/"+f; os.makedirs(os.path.dirname(dst),exist_ok=True); open(dst,"w",encoding="utf-8",newline="\n").write(full)
        md+="\n### [%s](code/%s/%s)\n"%(os.path.basename(f),k,f)
        if not old:
            n=full.count("\n"); body=active(full) if f.endswith(".gd") else full
            md+="**새 파일** (%d줄). 위치는 `%s`\n"%(n,f)+("```gdscript\n%s```\n"%body if n<=80 else "길어서 위 링크로 본다.\n")
        else: md+="\n".join(byfunc(old,full))
    open(OUT+"/"+k+".md","w",encoding="utf-8",newline="\n").write(md); prev=cur; print(k,len(code),"코드",len(pics),"그림·소리")
open(OUT+"/README.md","w",encoding="utf-8",newline="\n").write(T["README"].strip()+"\n")
