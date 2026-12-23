exec(open("C:/Users/User/AppData/Local/Temp/claude/s/135139185952/scratchpad/mk/bar.py",encoding="utf-8").read())
GO=P+"assets/fonts/GOST_B_.ttf"
def save(a,n): h,w=a.shape[:2]; Image.fromarray(a.clip(0,255).astype(np.uint8)).resize((round(w/K*2),round(h/K*2)),Image.LANCZOS).save(OUT+n+".png")
save(bar,"bar")
# ---------- 배치도 판: 표시창 모듈의 네 모서리를 그대로 쓰고, 옆 틀은 실제 옆 틀을 이어 늘림
MW,MH=int(288*K),int(276*K); TL=join(left0[:,:46],left0[:,112:600],16,1); TR=join(left0[:,860:1462],left0[:,1532:],16,1); a=join(TL,TR[:,TR.shape[1]-(MW-TL.shape[1]+70):],70,1); GL=184-50; GR=184-54; body=a[130:450]; tall=a[:300]
while tall.shape[0]<MH-279+40: o=int(rng.integers(0,60)); tall=join(tall,body[o:],50,0)
m=join(tall[:MH-279+40],a[H-279:],40,0)[:MH]
bx=(GL+34,132,MW-GR-34,MH-122); ww=np.zeros((MH,MW),np.float32); ww[104:MH-96,GL+8:MW-GR-8]=1; ww[bx[1]:bx[3],bx[0]:bx[2]]=0
fl=np.stack([N.gaussian_filter(m[...,c]*ww,90)/np.maximum(N.gaussian_filter(ww,90),1e-5) for c in range(3)],-1); fl=N.gaussian_filter(fl,(160,160,0))*.35+np.array((2,14,18),np.float32)*.65
nz=np.clip(left[120:420,1080:1300]-N.gaussian_filter(left[120:420,1080:1300],(6,6,0)),-4,4); ny,nx=np.mgrid[:MH,:MW]; nzz=nz[(ny+rng.integers(0,300,(1,1)))%300,(nx*1+(ny//300)*71)%220]*.5
sm=soft(MH,MW,bx,16); m=m*(1-sm)+(fl+nzz)*sm; lamp=m.copy(); m=write(m,(24*K,14.2*K),"배치도",14*K,(214,212,210),.95,.8,1,0,"lm"); save(m,"map")
# ---------- 떠 있는 단추 받침: 실제 판의 틀 모서리로 만든 작은 판
fr0=np.concatenate([src[412:1376,1752:3655]],0)
def base(w,h):
    e=62; tl=fr0[:h//2+8,:w//2+20]; tr=fr0[:h//2+8,fr0.shape[1]-(w-w//2)-20:]; bl=fr0[fr0.shape[0]-(h-h//2)-8:,:w//2+20]; br=fr0[fr0.shape[0]-(h-h//2)-8:,fr0.shape[1]-(w-w//2)-20:]
    q=join(join(tl,tr,40,1),join(bl,br,40,1),16,0)[:h,:w]; b=(24,30,w-34,h-30); s=soft(h,w,b,2); return q*(1-s)+plate(h,w)*s
def put(dst,k,x,y): h,w=k.shape[:2]; e=soft(h,w,(6,6,w-6,h-6),3); dst[y:y+h,x:x+w]=dst[y:y+h,x:x+w]*(1-e)+k*e; return dst
def zoom(k,f): return np.asarray(Image.fromarray(k.clip(0,255).astype(np.uint8)).resize((int(k.shape[1]*f),int(k.shape[0]*f)),Image.LANCZOS)).astype(np.float32)
def widen(k,l0,l1,r0,r1,w): a=k[:,l0:l1].mean(1); b=k[:,r0:r1].mean(1); n=w-l1-(k.shape[1]-r0); t=np.linspace(0,1,n)[None,:,None]; return np.concatenate([k[:,:l1],a[:,None]*(1-t)+b[:,None]*t+N.gaussian_filter(rng.normal(0,1,(k.shape[0],n,1)),(.8,.8,0))*1.6,k[:,r0:]],1)
kF=src[528:656,1872:2050].copy(); kD=src[1148:1284,2716:2898].copy(); kA=src[1148:1286,1872:2060].copy()
yy_,xx_=np.mgrid[:kD.shape[0],:kD.shape[1]]
kD=widen(kD,40,54,128,142,kD.shape[1])                              # 점(.) 단추에서 점만 지움
ICON=["...#........................","..###.......................",".####.................##....",".####......######.....###...","######.....######......###..",".#####..############....###.",".##....#####....#####....##.",".##....####..##..####....##.",".##....####.####.####....##.",".##....###..####..###....##.",".##....####.####.####....##.",".###...####..##..####.#####.","..###..#####....#####.######","...###..############...#####","....##.................####.",".......................###..",".......................##..."]
ic=Image.fromarray(np.array([[255 if c=="#" else 0 for c in r] for r in ICON],np.uint8)).resize((28*8,17*8),Image.BICUBIC).resize((118,72),Image.LANCZOS); im_=N.gaussian_filter((np.asarray(ic).astype(np.float32)/255>.5).astype(np.float32),.9)[...,None]
kD=zoom(kD,1.12); h,w=kD.shape[:2]; y0=(h-72)//2+2; x0=(w-118)//2+2; kD[y0:y0+72,x0:x0+118]=kD[y0:y0+72,x0:x0+118]*(1-im_*.95)+np.array((38,38,40),np.float32)*im_*.95
def black(w): q=widen(src[1148:1286,1872:2060].copy(),24,34,150,160,w); t=Image.new("L",(q.shape[1],q.shape[0])); ImageDraw.Draw(t).text((q.shape[1]/2+3,q.shape[0]*.53),"Pause",font=ImageFont.truetype(GO,int(20*K)),fill=255,anchor="mm",stroke_width=1); t=N.gaussian_filter(np.asarray(t).astype(np.float32)/255,.8)[...,None]; return q*(1-t*.95)+np.array((232,226,226),np.float32)*t*.95
kF=zoom(kF,1.06); SH=int(54*K); kP=black(int(86*K))
def strip(w,keys):                                                   # 오른쪽 끝에서부터 같은 간격으로
    c=base(w,SH); x=w-int(14*K)
    for k_,gap in keys: x-=k_.shape[1]; c=put(c,k_,x,(SH-k_.shape[0])//2-2); x-=gap
    return c
stA=strip(MW,((kF,-int(3*K)),(kD,int(20*K)),(kP,0))); stB=strip(int(128*K),((kF,-int(3*K)),(kD,0))); pB=strip(int(114*K),((kP,0),)); save(stA,"stripA"); save(stB,"stripB"); save(pB,"pauseB")
# ---------- 켜진 숫자: 실물의 기울기, 틈, 번짐, 색
def digit(ch,h=44*K,w=25*K,ghost=True):
    pad=int(14*K); Wd,Hd=int(w+pad*2+h*.14),int(h+pad*2); lit={"0":"abcdef","1":"bc","2":"abged","3":"abgcd","4":"fgbc","5":"afgcd","6":"afgedc","7":"abc","8":"abcdefg","9":"abcdfg"}.get(ch,""); t=h*.105
    def seg(on):
        im=Image.new("L",(Wd,Hd)); d=ImageDraw.Draw(im); sl=lambda x,y:(pad+x+(h-y)*.14,pad+y); g=t*.75; hh=h/2
        S_={"a":[(g,0),(w-g*.4,0),(w-g*1.2,t),(g*1.3,t)],"d":[(g*.5,h),(w-g,h),(w-g*1.4,h-t),(g*1.1,h-t)],"g":[(g,hh),(g*1.5,hh-t/2),(w-g*1.5,hh-t/2),(w-g,hh),(w-g*1.5,hh+t/2),(g*1.5,hh+t/2)],
            "f":[(0,g),(t,g*1.7),(t,hh-g*1.1),(0,hh-g*.4)],"b":[(w,g*.6),(w,hh-g*.4),(w-t,hh-g*1.1),(w-t,g*1.5)],"e":[(0,hh+g*.4),(t,hh+g*1.1),(t,h-g*1.5),(0,h-g*.6)],"c":[(w,hh+g*.4),(w,h-g),(w-t,h-g*1.7),(w-t,hh+g*1.1)]}
        for k_,v_ in S_.items():
            if k_ in on: d.polygon([sl(*q_) for q_ in v_],fill=255)
        return np.asarray(im).astype(np.float32)/255
    o=np.zeros((Hd,Wd,3),np.float32)
    if ghost: o+=N.gaussian_filter(seg("abcdefg"),2.2)[...,None]*np.array((4,30,34),np.float32)
    if lit: s_=seg(lit); o+=N.gaussian_filter(s_,26)[...,None]*np.array((0,70,120),np.float32)+N.gaussian_filter(s_,9)[...,None]*np.array((0,110,170),np.float32)+N.gaussian_filter(s_,2.4)[...,None]*np.array((110,205,240),np.float32)+N.gaussian_filter(np.clip(s_*1.3-.2,0,1),3.5)[...,None]*np.array((90,60,25),np.float32)
    return o
def mesh(h,w,p=9): y,x=np.mgrid[:h,:w]; g=np.minimum(np.abs((x%p)-p/2),np.abs((y%p)-p/2)); g=1-.42*np.clip(1.6-g,0,1); return N.gaussian_filter(g.astype(np.float32),.6)[...,None]
full=bar.copy()
for x,n in ((GX[0]-32," 1"),(GX[1]-32," 2"),(GX[2]-32," 2")):
    for i,ch in enumerate(n): d=digit(ch); d=d*mesh(*d.shape[:2]); px,py=int((x+i*36)*K-14*K),int(61.5*K-14*K); full[py:py+d.shape[0],px:px+d.shape[1]]+=d
def glow(img,shape,core,halo):                                        # 표시창 안의 빛: 심, 번짐
    return img+N.gaussian_filter(shape,20)[...,None]*np.array(halo,np.float32)*.8+N.gaussian_filter(shape,7)[...,None]*np.array(halo,np.float32)+N.gaussian_filter(shape,1.6)[...,None]*np.array(core,np.float32)
def draw(fn): im=Image.new("L",(MW,MH)); fn(ImageDraw.Draw(im)); return np.asarray(im).astype(np.float32)/255
pt=[(116,72),(116,116),(116,160),(148,214),(206,160)]; pt=[(x*K,y*K) for x,y in pt]; links=((0,1),(1,2),(2,3),(3,4)); mm=m.copy(); LIT=((133,227,240),(0,70,104)); OFF=((8,40,44),(0,0,0)); RED_=((255,104,60),(96,12,0))
def cell(c,r): return lambda d:d.rounded_rectangle((c[0]-r,c[1]-r,c[0]+r,c[1]+r),radius=3,fill=255)
def ring(c,r,t): return lambda d:[d.polygon(q_,fill=255) for q_ in ([(c[0]-r+4,c[1]-r),(c[0]+r-4,c[1]-r),(c[0]+r-4-t,c[1]-r+t),(c[0]-r+4+t,c[1]-r+t)],[(c[0]-r+4,c[1]+r),(c[0]+r-4,c[1]+r),(c[0]+r-4-t,c[1]+r-t),(c[0]-r+4+t,c[1]+r-t)],[(c[0]-r,c[1]-r+4),(c[0]-r,c[1]+r-4),(c[0]-r+t,c[1]+r-4-t),(c[0]-r+t,c[1]-r+4+t)],[(c[0]+r,c[1]-r+4),(c[0]+r,c[1]+r-4),(c[0]+r-t,c[1]+r-4-t),(c[0]+r-t,c[1]-r+4+t)])]
def dashes(a,b):                                                     # 길: 이은 선이 아니라 떨어진 토막
    def f(d):
        L=np.hypot(b[0]-a[0],b[1]-a[1]); ux,uy=(b[0]-a[0])/L,(b[1]-a[1])/L; r0=13.5*K; n=max(2,int((L-2*r0)//(7.4*K))); st=(L-2*r0)/n
        for i_ in range(n):
            s0=r0+st*i_+st*.16; s1=r0+st*(i_+1)-st*.16; w_=1.5*K/2; d.polygon([(a[0]+ux*s0-uy*w_,a[1]+uy*s0+ux*w_),(a[0]+ux*s1-uy*w_,a[1]+uy*s1+ux*w_),(a[0]+ux*s1+uy*w_,a[1]+uy*s1-ux*w_),(a[0]+ux*s0+uy*w_,a[1]+uy*s0-ux*w_)],fill=255)
    return f
lay=np.zeros_like(mm); add=lambda fn,c,g=1.0:glow(lay,draw(fn),np.array(c[0])*g,c[1])
state=[(0,0,0,0),(0,0,1,0),(0,0,0,0),(1,2,0,0),(0,0,1,1)]            # (보는 곳, 아군, 적, 겨눔)
for a_,b_ in links: lay=add(dashes(pt[a_],pt[b_]),LIT,.62*rng.uniform(.9,1.06))
for c_,(cur,al,en,aim) in zip(pt,state):
    lay=add(ring(c_,10.5*K,1.7*K),LIT if cur else OFF); lay=add(cell(c_,5*K),RED_ if aim else (LIT if al else ((62,122,128),(0,18,26))),rng.uniform(.92,1.05))
    for side,n_,col in ((-1,al,0),(1,en,1)):
        dd=digit(str(n_) if n_ else " ",19*K,10.5*K,True); cy,cx=c_[1],c_[0]+side*25*K; py,px=int(cy-dd.shape[0]/2),int(cx-dd.shape[1]/2); dd=dd[...,[2,1,0]]*np.array((1.05,.42,.24),np.float32) if n_ and col else dd; lay[py:py+dd.shape[0],px:px+dd.shape[1]]+=dd[:MH-py,:MW-px]
wires=np.ones((MH,MW,1),np.float32)
for y_ in (.33,.56,.79): yy0=int(MH*y_); wires[yy0:yy0+4]=.72                                      # 가로 열선
mm=mm+lay*mesh(MH,MW)*N.gaussian_filter(wires,(1.2,0,0)); ya,yb,xa,xb=int(MH*.12),int(MH*.92),int(38*K),int(MW-38*K); mm[ya:yb,xa:xb]+=(1-wires[ya:yb,xa:xb])*np.array((14,40,44),np.float32)*.5
save(mm,"mapLit"); save(full,"barLit"); sc=Image.open(P+"docs/context/assetPlan/work/boards/sceneMid.png").convert("RGB").crop((0,88,768,432)).resize((1280,573),Image.LANCZOS); 
def on(n,xy): a=Image.open(OUT+n+".png"); a=a.resize((round(a.width*.5*1280/1152),round(a.height*.5*1280/1152)),Image.LANCZOS); scr.paste(a,(round(xy[0]*1280/1152),round(xy[1]*1280/1152)))
for v in "AB":
    scr=Image.new("RGB",(1280,720)); scr.paste(sc,(0,0)); on("barLit",(0,486)); on("mapLit",(864,372))
    if v=="A": on("stripA",(864,318))
    else: on("stripB",(1152-128,318)); on("pauseB",(10,10))
    scr.save(OUT+"screen%s.png"%v)
