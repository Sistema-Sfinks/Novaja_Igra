exec(open("C:/Users/User/AppData/Local/Temp/claude/s/258258087637/scratchpad/mm/seg.py",encoding="utf-8").read().split("if __name__")[0])
rng=np.random.default_rng(7); G=nd.gaussian_filter
# 1. 실물 조각: 0에서 여섯 획, E에서 가운데 획
POLY=dict(a=[(13,16),(40,16),(37.5,30),(13,30)],b=[(40.2,20),(51,20),(49,54),(31,54),(37.4,30)],f=[(11,30),(29,30),(27,54),(9,54)],e=[(7,56),(25,56),(22.5,76),(6,76)],c=[(31.5,56),(47,56),(45,93),(31.6,93),(30.8,82),(28,70)],d=[(5,76),(22,76),(31,79.5),(31.3,93),(5,93)],g=[(16.5,53.5),(20.5,50),(41,48),(41,62),(23,62),(22.4,58)])
def poly(p): im=Image.new("L",(64*8,120*8)); ImageDraw.Draw(im).polygon([(x*8,y*8) for x,y in p],fill=255); return np.asarray(im.resize((64,120),Image.BOX)).astype(np.float32)/255
SEG={k:(mE if k=="g" else mO)*poly(p) for k,p in POLY.items()}
NUM={"0":"abcdef","1":"bc","2":"abged","3":"abgcd","4":"fgbc","5":"afgcd","6":"afgedc","7":"abc","8":"abcdefg","9":"abcdfg"}
glyph=lambda s:np.clip(sum(SEG[k] for k in s),0,1) if s else np.zeros((120,64),np.float32)
# 2. 빛: 노출로 바꿔서(하얗게 타는 것까지) 사진의 Error에 맞춰 번짐의 양을 잰다
expo=lambda I:-np.log(1-np.clip(I,0,250)/256.); tone=lambda L:255*(1-np.exp(-L))
ph=S[560:800,600:1010]; cm=np.clip((ph[...,0]-70)/110,0,1); cm[:60]=0; cm[180:]=0
kern=lambda c:[G(c,1.7),G(c,5),G(c,(26,4)),G(c,(9,16)),G(c,(4,45))]          # 좁은 테, 가까운 번짐, 위아래로 길게, 넓게, 옆으로 길게
Kf=kern(cm); y=expo(ph); ok=(G(cm,1.2)<.12); A=np.stack([np.ones(ok.sum())]+[k[ok] for k in Kf],-1)
from scipy.optimize import nnls
W=np.stack([nnls(A,y[...,c][ok])[0] for c in range(3)],-1); CORE=np.array((2.7,5,6),np.float32)
print("잰 번짐의 양 (빨강 초록 파랑)\n",W[1:].round(2))
def light(c,amp=1.0): Ks=kern(c); return amp*(c[...,None]*CORE+sum(k[...,None]*w for k,w in zip(Ks,W[1:])))
# 3. 유리의 잔결: 번짐 속의 가로줄까지 사진에서
fit=np.maximum((A@W).reshape(-1,3),1e-3); T=np.ones(ph.shape,np.float32); T[ok]=np.clip(y[ok]/fit,.45,1.9); T=T/np.maximum(G(T,(9,9,0)),.2); rowsT=[r for r in range(62,178)]
def streak(h,w):
    o=np.ones((h,w,1),np.float32); yy=0
    while yy<h:
        n=int(rng.integers(3,9)); r=int(rng.integers(5,ph.shape[0]-n-5)); x=0
        while x<w: L=int(rng.integers(120,300)); s=int(rng.integers(0,ph.shape[1]-L)); t=T[r:r+n,s:s+L].mean(-1,keepdims=True); m=min(L,w-x); mm_=min(n,h-yy); o[yy:yy+mm_,x:x+m]=t[:mm_,:m]; x+=m
        yy+=n
    return np.clip(G(o,(.5,1.2,0)),.55,1.6)
if __name__=="__main__":
    K=3086/864; bg=np.asarray(Image.open(D+"ui52/map.png").convert("RGB")).astype(np.float32); h2,w2=bg.shape[:2]; MH,MW=int(h2/2*K),int(w2/2*K)
    def paint(state,pt,links,red):
        full=np.zeros((MH,MW),np.float32); half=full.copy(); offm=full.copy(); foe=full.copy()
        def stamp(dst,g,cx,cy,f=1.0):
            im=Image.fromarray((g*255).astype(np.uint8)); im=im.resize((int(64*f),int(120*f)),Image.LANCZOS) if f!=1 else im; a=np.asarray(im).astype(np.float32)/255; hh,ww=a.shape; y0=int(cy-55*f); x0=int(cx-28*f); dst[y0:y0+hh,x0:x0+ww]=np.maximum(dst[y0:y0+hh,x0:x0+ww],a)
        def bar(dst,p,q,g0,g1):                                                     # 길: 실물의 긴 획(b)을 그 방향으로 눕힘
            L=np.hypot(q[0]-p[0],q[1]-p[1]); n=max(1,round((L-g0-g1)/105)); im0=Image.fromarray((np.stack([np.roll(SEG["f"][29+i,10:30],int(round(i*.16))) for i in range(24)])*255).astype(np.uint8)); ang=-np.degrees(np.arctan2(q[1]-p[1],q[0]-p[0]))+90
            for i in range(n):
                t=(g0+(L-g0-g1)*(i+.5)/n)/L; ln=(L-g0-g1)/n*.9; im=im0.resize((20,int(ln)),Image.LANCZOS).rotate(ang,expand=True,resample=Image.BICUBIC); a=np.asarray(im).astype(np.float32)/255; cx,cy=p[0]+(q[0]-p[0])*t,p[1]+(q[1]-p[1])*t; y0,x0=int(cy-a.shape[0]/2),int(cx-a.shape[1]/2); dst[y0:y0+a.shape[0],x0:x0+a.shape[1]]=np.maximum(dst[y0:y0+a.shape[0],x0:x0+a.shape[1]],a)
        yy,xx=np.mgrid[:MH,:MW]; dot=lambda c,r:np.clip(r+.5-np.hypot((xx-c[0])*1.12+(yy-c[1])*.12,yy-c[1]),0,1).astype(np.float32)   # 실물의 점: 살짝 기운 동그라미
        for a_,b_ in links: bar(half,pt[a_],pt[b_],78 if state[a_][0] else 32,78 if state[b_][0] else 32)
        for c,(cur,al,en,aim) in zip(pt,state):
            tgt=foe if (aim and red) else (full if (al or aim) else half); tgt[:]=np.maximum(tgt,dot(c,15))
            if cur: stamp(full,glyph("fe"),c[0]-16,c[1]+2,1.22); stamp(full,glyph("bc"),c[0]+16,c[1]+2,1.22); stamp(full,glyph("a"),c[0],c[1]-14,1.22)                  # 보는 곳: 위(앞)만 막힌 틀
            for sx,n_,e in ((-1,al,0),(1,en,1)):
                x=c[0]+sx*(112 if cur else 74); stamp(offm,glyph("abcdefg"),x,c[1]+2,1.22)
                if n_: stamp(foe if (e and red) else full,glyph(NUM[str(n_)]),x,c[1]+2,1.22)
        L=light(full)+light(half,.16)+offm[...,None]*np.array((.006,.055,.075),np.float32); halo=L-(full+half*.16)[...,None]*CORE; tx=streak(MH,MW); L=L-halo+halo*tx
        if red: f=foe[...,None]; L=L+f*np.array((3.2,.42,.16),np.float32)+G(foe,5)[...,None]*np.array((.8,.03,.01),np.float32)+G(foe,(26,5))[...,None]*np.array((.7,.02,0),np.float32)*tx
        glassM=np.zeros((MH,MW),np.float32); glassM[int(.115*MH):int(.90*MH),int(.095*MW):int(.885*MW)]=1; glassM=G(glassM,5)[...,None]; L=L*glassM
        small=lambda a:np.stack([np.asarray(Image.fromarray(a[...,c]).resize((w2,h2),Image.LANCZOS)) for c in range(a.shape[-1])],-1)
        Lb=expo(bg); gm=small(glassM); Lb=Lb*(1+gm*(small(tx)-1)*1.1); return np.clip(tone(np.maximum(Lb+np.maximum(small(L),0),0)),0,255)
    def digits(vals):
        bg=np.asarray(Image.open(D+"ui52/bar.png").convert("RGB")).astype(np.float32); h2,w2=bg.shape[:2]; w2=880; full=np.zeros((int(h2/2*K),int(w2/2*K)),np.float32); offm=full.copy(); f=1.95
        def st(dst,g,cx,cy): a=np.asarray(Image.fromarray((g*255).astype(np.uint8)).resize((int(64*f),int(120*f)),Image.LANCZOS)).astype(np.float32)/255; y0=int(cy-55*f); x0=int(cx-28*f); dst[y0:y0+a.shape[0],x0:x0+a.shape[1]]=np.maximum(dst[y0:y0+a.shape[0],x0:x0+a.shape[1]],a)
        for gx,v in zip((107,221,335),vals):
            for j,ch in enumerate("%2d"%v): x=(gx-18+36*j)*K; st(offm,glyph("abcdefg"),x,84*K); st(full,glyph(NUM.get(ch,"")),x,84*K)
        tx=streak(*full.shape); L=light(full); co=full[...,None]*CORE; L=co+(L-co)*tx+offm[...,None]*np.array((.006,.055,.075),np.float32); g=np.zeros_like(full); g[int(33*K):int(138*K),int(27*K):int(389*K)]=1; g=G(g,5)[...,None]; L=L*g
        small=lambda a:np.stack([np.asarray(Image.fromarray(a[...,c]).resize((w2,h2),Image.LANCZOS)) for c in range(a.shape[-1])],-1); Lb=expo(bg[:,:w2])*(1+small(g)*(small(tx)-1)*1.1); bg[:,:w2]=np.clip(tone(np.maximum(Lb+np.maximum(small(L),0),0)),0,255); return bg
    pt=[(.33,.20),(.33,.40),(.33,.60),(.52,.785),(.72,.56)]; pt=[(x*MW,y*MH) for x,y in pt]; st=[(0,0,0,0),(0,0,1,0),(0,0,0,0),(1,2,0,0),(0,0,1,1)]; links=((0,1),(1,2),(2,3),(3,4))
    for n,r in (("one",False),("red",True)): Image.fromarray(paint(st,pt,links,r).astype(np.uint8)).save(OUT+f"map_{n}.png")
    a=Image.open(OUT+"map_one.png"); b=Image.open(OUT+"map_red.png"); o=Image.open(D+"ui52/mapLit.png"); Z=Image.new("RGB",(576*3+20,552),(200,200,200)); [Z.paste(i,(k*586,0)) for k,i in enumerate((o,a,b))]; Z.save(OUT+"three.png")

    Image.fromarray(digits((1,2,2)).astype(np.uint8)).save(OUT+"bar_new.png")
    P="C:/Users/User/Documents/GodotProjects/Novaja_Igra/"; sc=Image.open(P+"docs/context/assetPlan/work/boards/sceneMid.png").convert("RGB").crop((0,88,768,432)).resize((1280,573),Image.LANCZOS)
    for n in ("one","red"):
        scr=Image.new("RGB",(1280,720)); scr.paste(sc,(0,0))
        for f,xy in ((OUT+"bar_new.png",(0,486)),(OUT+f"map_{n}.png",(864,372)),(D+"ui52/stripB.png",(1152-128,318)),(D+"ui52/pauseB.png",(10,10))): a=Image.open(f).convert("RGB"); a=a.resize((round(a.width*.5*1280/1152),round(a.height*.5*1280/1152)),Image.LANCZOS); scr.paste(a,(round(xy[0]*1280/1152),round(xy[1]*1280/1152)))
        scr.save(OUT+f"screenB_{n}.png")
