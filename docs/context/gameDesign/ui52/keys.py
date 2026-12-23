import sys
D="C:/Users/User/Documents/GodotProjects/Novaja_Igra/docs/context/gameDesign/"; O2="C:/Users/User/AppData/Local/Temp/claude/s/258258087637/scratchpad/mm/"
exec(open(D+"ui52/bar.py",encoding="utf-8").read().replace("C:/Users/User/AppData/Local/Temp/claude/s/135139185952/scratchpad/mk/",O2))
r_=open(D+"ui52/rest.py",encoding="utf-8").read(); i=r_.index("GO=P+"); a=r_.index("# ---------- 떠 있는 단추 받침"); b=r_.index("kF=src[528:656"); exec(r_[i:r_.index("def save(")]+r_[a:b])
def save2(a,n): h,w=a.shape[:2]; Image.fromarray(a.clip(0,255).astype(np.uint8)).resize((round(w/K*2),round(h/K*2)),Image.LANCZOS).save(O2+n+".png")
cc=lambda x0,y0,x1,y1:src[int(380+y0*1.6406):int(380+y1*1.6406),int(1700+x0*1.6406):int(1700+x1*1.6406)].copy()
COLX={0:(494,600),1:(622,728),2:(751,857)}; ROWY={0:(86,170),1:(214,298),2:(341,425),3:(468,552)}
POS={"7":(0,0),"8":(1,0),"9":(2,0),"4":(0,1),"5":(1,1),"6":(2,1),"1":(0,2),"2":(1,2),"3":(2,2),"0":(0,3)}
WH={n:cc(COLX[c][0],ROWY[r][0],COLX[c][1],ROWY[r][1]) for n,(c,r) in POS.items()}; kh=min(k.shape[0] for k in WH.values()); kw=min(k.shape[1] for k in WH.values()); WH={n:k[:kh,:kw] for n,k in WH.items()}
def blank(k,l0,l1,r0,r1): return widen(k,l0,l1,r0,r1,k.shape[1])
fit=lambda k:np.asarray(Image.fromarray(k.clip(0,255).astype(np.uint8)).resize((kw,kh),Image.LANCZOS)).astype(np.float32)
RED=fit(blank(src[1140:1290,3345:3545].copy(),44,56,152,164)); BLK=fit(blank(src[1148:1286,1872:2050].copy(),24,34,142,152))
def ink(n):                                                          # 흰 단추에서 숫자 인쇄만 뽑음
    k=WH[n]; g=k.mean(2); m=np.clip((190-g)/110,0,1); box=np.zeros_like(m); box[int(kh*.27):int(kh*.74),int(kw*.2):int(kw*.8)]=1; return N.gaussian_filter(m*box,.6)[...,None]
def redkey(n): m=ink(n); return RED*(1-m)+np.array((250,236,226),np.float32)*m
def pressed(k):                                                      # 눌려 들어감: 아래로 내려가고 윗틈 그림자가 넓어짐
    o=k*.86; o=np.roll(o,5,0); o[:12]=k[:12]*.5; return o
MW,MH=int(288*K),int(276*K)
def panel(nodes,links,cur,face=(0,-1),f=1.0):
    p=base(MW,MH); h,w=p.shape[:2]; xs=[n[0] for n in nodes.values()]; ys=[n[1] for n in nodes.values()]; sx=min(96*K,(MW-120*K)/max(1,max(xs)-min(xs))); sy=min(62*K,(MH-88*K)/max(1,max(ys)-min(ys))); cx=MW/2-(max(xs)+min(xs))/2*sx; cy=(MH+20*K)/2-(max(ys)+min(ys))/2*sy
    at=lambda n:(cx+nodes[n][0]*sx,cy+nodes[n][1]*sy); im=Image.new("L",(w*2,h*2)); d=ImageDraw.Draw(im)
    for a_,b_ in links: d.line([tuple(np.array(at(a_))*2),tuple(np.array(at(b_))*2)],fill=255,width=int(2.6*K*2))
    m=N.gaussian_filter(np.asarray(im.resize((w,h),Image.LANCZOS)).astype(np.float32)/255,.8); wear=N.gaussian_filter(rng.normal(0,1,(h,w)),(1.2,5)); wear=np.clip(.93+wear*.9,.55,1); m=(m*wear*.92)[...,None]; p=p*(1-m)+np.array((181,169,72),np.float32)*(.92+.05*N.gaussian_filter(rng.normal(0,1,(h,w)),1)[...,None])*m   # 실물 인쇄의 노란색
    p=write(p,(20*K,19*K),"배치도",14*K,(214,212,210),.95,.8,1,0,"lm")
    for n,(gx,gy,al,en) in nodes.items():
        k=redkey(str(en)) if en else (WH[str(al)] if al else BLK); k=zoom(k,f) if f!=1 else k; x,y=at(n); 
        if n==cur:                                                   # 보는 곳: 눌려 있고, 둘레에 흰 인쇄 테 대신 불 들어온 테
            k=pressed(k); hh,ww=k.shape[0]/2+4.5*K,k.shape[1]/2+4.5*K; im=Image.new("L",(w,h)); d=ImageDraw.Draw(im); d.rounded_rectangle((x-ww,y-hh,x+ww,y+hh),radius=int(5*K),outline=255,width=int(2.4*K)); fx,fy=face; tx,ty=x+fx*(ww+9*K),y+fy*(hh+9*K); px,py=-fy,fx; d.polygon([(tx+fx*5*K,ty+fy*5*K),(tx+px*6*K-fx*4*K,ty+py*6*K-fy*4*K),(tx-px*6*K-fx*4*K,ty-py*6*K-fy*4*K)],fill=255); g=np.asarray(im).astype(np.float32)/255; clear=N.gaussian_filter((N.maximum_filter(g,int(5*K))>.5).astype(np.float32),2)[...,None]*0; p=p*(1-N.gaussian_filter(g,1)[...,None])+np.array((250,246,226),np.float32)*N.gaussian_filter(g,1)[...,None]
        p=put(p,k,int(x-k.shape[1]/2),int(y-k.shape[0]/2))
    return p
test=dict(L4=(0,0,0,0),L3=(0,1,0,1),L2=(0,2,0,0),L1=(0,3,2,0),L5=(1.35,2,0,1)); tl=(("L4","L3"),("L3","L2"),("L2","L1"),("L1","L5"))
m1=dict(a=(0,0,0,0),b=(0,1,0,0),c=(0,2,0,3),d=(0,3,0,0),e=(0,4,1,0),f=(0,5,0,0)); ml=(("a","b"),("b","c"),("c","d"),("d","e"),("e","f"))
save2(panel(test,tl,"L1"),"keysTest"); save2(panel(m1,ml,"e",f=.86),"keysM1")
P_=P; sc=Image.open(P_+"docs/context/assetPlan/work/boards/sceneMid.png").convert("RGB").crop((0,88,768,432)).resize((1280,573),Image.LANCZOS); scr=Image.new("RGB",(1280,720)); scr.paste(sc,(0,0))
for f_,xy in ((D+"ui52/bar_new.png",(0,486)),(O2+"keysTest.png",(864,372)),(D+"ui52/stripB.png",(1152-128,318)),(D+"ui52/pauseB.png",(10,10))): a=Image.open(f_).convert("RGB"); a=a.resize((round(a.width*.5*1280/1152),round(a.height*.5*1280/1152)),Image.LANCZOS); scr.paste(a,(round(xy[0]*1280/1152),round(xy[1]*1280/1152)))
scr.save(O2+"screenK.png"); a=Image.open(O2+"keysTest.png"); b=Image.open(O2+"keysM1.png"); Z=Image.new("RGB",(a.width*2+12,a.height),(200,200,200)); Z.paste(a,(0,0)); Z.paste(b,(a.width+12,0)); Z.save(O2+"keysTwo.png")
