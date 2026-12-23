src_=open("C:/Users/User/AppData/Local/Temp/claude/s/258258087637/scratchpad/mm/crt.py",encoding="utf-8").read(); exec(src_[:src_.index("def walls()")].replace("s.a,1.15*Q","s.a,.98*Q"))
DIG={"0":[[(1,0),(5,0),(6,1),(6,9),(5,10),(1,10),(0,9),(0,1),(1,0)]],"1":[[(1.2,2),(3.4,0),(3.4,10)]],"2":[[(0,1.2),(1,0),(5,0),(6,1),(6,4),(0,10),(6,10)]],"3":[[(0,0),(6,0),(2.8,4),(5,4),(6,5.2),(6,9),(5,10),(1,10),(0,9)]],"4":[[(4.4,10),(4.4,0),(0,6.6),(6,6.6)]],"5":[[(6,0),(.6,0),(.3,4.2),(4.8,4.2),(6,5.4),(6,8.8),(5,10),(1,10),(0,9)]],"6":[[(5.4,0),(3.4,0),(0,5),(0,9),(1,10),(5,10),(6,9),(6,5.4),(5,4.4),(.6,4.4)]]}
class HB(Beam):
    def poly(s,c,r,n=8,k=1.0,rot=22.5): t=np.radians(np.arange(n)*360/n+rot); s.line([(c[0]+r*np.cos(q),c[1]+r*np.sin(q)) for q in t],k,True)
    def num(s,c,ch,sz=1.5,k=1.0): [s.line([(c[0]+(x-3)*sz,c[1]+(y-5)*sz) for x,y in p],k) for p in DIG[ch]]
    def disc(s,c,r,hole=None):
        yy,xx=np.mgrid[:H*Q,:W*Q]; m=(np.hypot(xx-c[0]*Q,yy-c[1]*Q)<r*Q); s.a+=m*.055*(1+.12*((yy//5)%2))
def draw(nodes,links,cur,face,sy,sx,oy,ox,R=21):
    g=HB(); at=lambda n:np.array((ox+nodes[n][0]*sx,oy+nodes[n][1]*sy),float); rad=lambda n:R if (nodes[n][2] or nodes[n][3]) else R*.52
    for a,b in links: p,q=at(a),at(b); u=(q-p)/np.hypot(*(q-p)); ga=rad(a)+(22 if a==cur and np.dot(u,face)>.7 else 1); gb=rad(b)+(22 if b==cur and np.dot(-u,face)>.7 else 1); g.line([p+u*ga,q-u*gb],.66)
    dark=np.ones((H,W),np.float32)
    for n,(x,y,al,en) in nodes.items():
        c=at(n)
        if en: g.poly(c,R*1.22,4,.98,0); g.num(c,str(en),1.75,1.05)              # 적: 마름모
        elif al:
            if n!=cur: g.poly(c,R,8,.95); g.num(c,str(al),1.75,1.05)              # 아군: 팔각 고리
        else: g.poly(c,R*.52,8,.62) if n!=cur else None
        if n==cur:                                                               # 보는 곳: 속을 채우고, 보는 쪽으로 작대기
            r0=rad(n); g.disc(c,r0*.97); f=np.array(face,float); n_=np.array((-f[1],f[0])); g.line([c+f*(r0+18),c+f*(r0+6)+n_*7.5,c+f*(r0+6)-n_*7.5],1.0,True)
            if al: im=Image.new("L",(W*Q,H*Q)); d=ImageDraw.Draw(im); [d.line([((c[0]+(x_-3)*1.8)*Q,(c[1]+(y_-5)*1.8)*Q) for x_,y_ in p_],fill=255,width=int(3.0*Q),joint="curve") for p_ in DIG[str(al)]]; dark-=np.asarray(im.resize((W,H),Image.BOX)).astype(np.float32)/255*.96
    return g.out()*G(dark,.4)
GLASS=np.array(__import__("json").loads(open(OUT+"glass.json").read())) if False else None
def render2(b,line=(108,200,128),lo=(24,25,31),hi=(62,65,78)):
    yy,xx=np.mgrid[:H,:W]; gl=np.zeros((H,W),np.float32); gl[62:500,48:512]=1; gl=G(gl,3.5)[...,None]; base=bg.copy(); lum=base.mean(2); tex=np.clip(lum/np.maximum(G(lum,14),1),.6,1.6)
    v=np.clip(1-((yy-90)/470.),0,1)*.75+np.clip(1-np.abs(xx-330)/330.,0,1)*.25; smud=G(rng.normal(0,1,(H,W)),(26,60)); smud/=np.abs(smud).max(); wipe=G(rng.normal(0,1,(H,W)),(.9,34)); wipe/=wipe.std(); v=np.clip(v*.8+smud*.16+wipe*.018,0,1)[...,None]
    glass=(np.array(lo)*(1-v)+np.array(hi)*v)*(.65+.35*tex[...,None]); base=base*(1-gl)+glass*gl
    grain=1+G(rng.normal(0,1,(H,W)),.7)*.13; b=b*grain; a=1-np.exp(-b*1.15); f=1-np.exp(-G(b,4)*.16); L=np.array(line); out=base*(1-a[...,None]*gl)+np.minimum(L*(1+.28*np.clip(b-1.1,0,1)[...,None]),255)*a[...,None]*gl+L*.30*f[...,None]*gl*(1-a[...,None]); return np.clip(out,0,255).astype(np.uint8)
if __name__=="__main__":
    test=dict(L4=(0,0,0,0),L3=(0,1,0,1),L2=(0,2,0,0),L1=(0,3,2,0),L5=(1.35,2,0,1)); tl=(("L4","L3"),("L3","L2"),("L2","L1"),("L1","L5")); m1={k:(0,i,0,0) for i,k in enumerate("abcdef")}; m1["c"]=(0,2,0,3); m1["e"]=(0,4,1,0); ml=tuple(zip("abcde","bcdef"))
    Image.fromarray(render2(draw(test,tl,"L1",(0,-1),108,140,118,200))).save(OUT+"suTest.png"); Image.fromarray(render2(draw(m1,ml,"e",(0,-1),70,1,106,280,R=19))).save(OUT+"suM1.png")
    P_="C:/Users/User/Documents/GodotProjects/Novaja_Igra/"; sc=Image.open(P_+"docs/context/assetPlan/work/boards/sceneMid.png").convert("RGB").crop((0,88,768,432)).resize((1280,573),Image.LANCZOS)
    for n,o in (("suTest","screenS"),("keysTest","screenK")):
        scr=Image.new("RGB",(1280,720)); scr.paste(sc,(0,0))
        for f,xy in ((OUT+"bar_new.png",(0,486)),(OUT+n+".png",(864,372)),(D+"ui52/stripB.png",(1152-128,318)),(D+"ui52/pauseB.png",(10,10))): a=Image.open(f).convert("RGB"); a=a.resize((round(a.width*.5*1280/1152),round(a.height*.5*1280/1152)),Image.LANCZOS); scr.paste(a,(round(xy[0]*1280/1152),round(xy[1]*1280/1152)))
        scr.save(OUT+o+".png")
    from PIL import ImageFont; f=ImageFont.truetype("C:/Windows/Fonts/malgunbd.ttf",26); Z=Image.new("RGB",(W*2+12,H*2+90),(245,245,245)); d=ImageDraw.Draw(Z)
    for i,(t,a,b) in enumerate((("1. 단추 그래프 (왼쪽 testBattle, 오른쪽 임무 1)","keysTest","keysM1"),("2. Су-27 계기판 그래프","suTest","suM1"))): y=i*(H+45); d.text((8,y+4),t,font=f,fill=(0,0,0)); Z.paste(Image.open(OUT+a+".png"),(0,y+42)); Z.paste(Image.open(OUT+b+".png").resize((W,H)),(W+12,y+42))
    Z.save(OUT+"graphTwo.png")
