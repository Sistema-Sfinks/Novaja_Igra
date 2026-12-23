import numpy as np,sys
from PIL import Image,ImageDraw
from scipy import ndimage as nd
from skimage import measure
D="C:/Users/User/Documents/GodotProjects/Novaja_Igra/docs/context/gameDesign/"; OUT="C:/Users/User/AppData/Local/Temp/claude/s/258258087637/scratchpad/mm/"
G=nd.gaussian_filter; rng=np.random.default_rng(31); Q=4                         # 4배 크게 그려서 한 번 줄임
bg=np.asarray(Image.open(D+"ui52/map.png").convert("RGB")).astype(np.float32); H,W=bg.shape[:2]
L={1:(5,0,0),2:(0,-10,0),3:(0,-20,0),4:(0,-30,0),5:(19.3,-10.5,-42)}; LINK=((1,2),(2,3),(3,4),(1,5)); COVER={1:(-6,6),2:(0,),3:(-5,-1),4:(5,),5:(5,)}
def world(l,x,back=0): cx,cz,a=L[l]; a=np.radians(a); return cx+x*np.cos(a)+back*np.sin(-a)*-1*0, cz-x*np.sin(a)
S=9.3; ox,oy=176,424                                                            # 1칸(월드)=8.7픽셀, 앞(-z)이 위
P=lambda x,z:(ox+x*S,oy+z*S)
class Beam:                                                                     # 빔: 지나간 시간만큼 밝다. 끝과 꺾인 곳에서 머문다
    def __init__(s): s.a=np.zeros((H*Q,W*Q),np.float32)
    def line(s,pts,k=1.0,closed=False):
        p=np.array(pts,float)+rng.normal(0,.22,2); p=np.vstack([p,p[:1]]) if closed else p; k*=rng.uniform(.9,1.08)
        for a,b in zip(p[:-1],p[1:]):
            n=max(3,int(np.hypot(*(b-a))*Q*1.6)); t=(np.arange(n)+.5)/n; d=np.minimum(t,1-t)*np.hypot(*(b-a)); w=k*(1+.9*np.exp(-d/1.3))*(1+.07*np.sin(t*rng.uniform(4,9)+rng.uniform(0,6)))/1.6
            q=(a+(b-a)*t[:,None])*Q; bow=np.sin(np.pi*t)*rng.normal(0,.16)*Q; nx,ny=-(b-a)[1],(b-a)[0]; ln=np.hypot(nx,ny)+1e-6; q[:,0]+=bow*nx/ln; q[:,1]+=bow*ny/ln; np.add.at(s.a,(np.clip(q[:,1].astype(int),0,H*Q-1),np.clip(q[:,0].astype(int),0,W*Q-1)),w)
    def arc(s,c,r,a0=0,a1=360,k=1.0): t=np.radians(np.linspace(a0,a1,max(10,int(r*3)))); s.line_smooth(np.stack([c[0]+r*np.cos(t),c[1]+r*np.sin(t)],-1),k)
    def line_smooth(s,p,k=1.0):
        seg=np.hypot(*np.diff(p,axis=0).T); u=np.r_[0,np.cumsum(seg)]; n=int(u[-1]*Q*1.6); v=np.linspace(0,u[-1],n); x=np.interp(v,u,p[:,0])*Q; y=np.interp(v,u,p[:,1])*Q; np.add.at(s.a,(np.clip(y.astype(int),0,H*Q-1),np.clip(x.astype(int),0,W*Q-1)),k/1.6)
    def out(s): return np.asarray(Image.fromarray(G(s.a,1.15*Q)).resize((W,H),Image.BOX))*5.6*Q
def walls():                                                                    # 회랑의 벽: 길을 굵게 겹쳐 놓고 바깥선만
    m=Image.new("L",(W*Q,H*Q)); d=ImageDraw.Draw(m); hw=9.4*S*Q
    def quad(a,b): a,b=np.array(a),np.array(b); u=(b-a)/np.hypot(*(b-a)); n=np.array((-u[1],u[0]))*hw; d.polygon([tuple(q) for q in (a+n,b+n,b-n,a-n)],fill=255)
    pt=lambda l,dx=0,dz=0:np.array(P(L[l][0]+dx,L[l][1]+dz))*Q
    u5=np.array((-.669,-.743))*-1; f=np.array((.669,-.743))                 # 5번 레이어의 앞쪽
    quad(np.array(P(0,-4))*Q,np.array(P(0,-35.8))*Q); quad(np.array(P(5,5.2))*Q,np.array(P(5,-5))*Q); quad(np.array(P(5,-1.5))*Q,np.array(P(19.3+f[0]*5.2,-10.5+f[1]*5.2))*Q) if 0 else None
    c5=np.array((19.3,-10.5)); ax=np.array((.743,.669)); st=np.array((8.6,-3.6)); d.polygon([tuple(np.array(P(*q))*Q) for q in (c5+f*5.4-ax*9.4,c5+f*5.4+ax*9.4,c5-f*13+ax*9.4,c5-f*13-ax*9.4)],fill=255)
    c=measure.find_contours(np.asarray(m).astype(float),128); c=max(c,key=len)[:,::-1]/Q; return measure.approximate_polygon(c,1.1)
def scene(red):
    g,r=Beam(),Beam(); foe=r if red else g
    w=walls(); lo=max(w[:,1]); 
    for a,b in zip(w[:-1],w[1:]):
        if abs(a[1]-lo)<2 and abs(b[1]-lo)<2: continue                          # 들어온 쪽 끝은 열어 둠
        g.line([a,b],.42)
    occ={(1,-6),(1,6),(3,-1),(5,5)}
    for l,xs in COVER.items():                                                  # 엄폐물: 짧은 막대. 빈 곳은 흐리게
        for x in xs: a=P(*world(l,x-1.9)); b=P(*world(l,x+1.9)); g.line([a,b],1.0 if (l,x) in occ else .6)
    def ally(l,x,sel=False): cx,cy=P(*world(l,x)); cy+=15; g.arc((cx,cy),7.2,k=1.2); g.line([(cx,cy-7.2),(cx,cy-14)],1.2); sel and g.arc((cx,cy),12,k=.95)
    def enemy(l,x,dirv,aim=False):
        cx,cy=P(*world(l,x)); u=np.array(dirv,float); u/=np.hypot(*u); n=np.array((-u[1],u[0])); c=np.array((cx,cy))-u*17
        foe.line([c+u*10,c-u*7+n*9.6,c-u*7-n*9.6],1.25,True)
        if aim: [foe.line([c+np.array((sx*20,sy*11)),c+np.array((sx*20,sy*20)),c+np.array((sx*11,sy*20))],1.0) for sx in (-1,1) for sy in (-1,1)]; [foe.line([c+u*k_,c+u*(k_+9)],.95) for k_ in (30,45,60)]
    ally(1,-6,True); ally(1,6); enemy(3,-1,(0,1)); enemy(5,5,(-.743,.669),True)
    cx,cy=P(5,5.6); g.line([(cx-7,cy+3),(cx,cy-7),(cx+7,cy+3)],1.1)              # 보는 곳: 꺾쇠와 시야 선
    for sx in (-1,1): g.line([(cx+sx*9,cy-10),(cx+sx*26,cy-43)],.34)
    return g.out(),r.out()
def light(b,core,rim,halo): k=G(b,2.0); f=G(b,9); return 1-np.exp(-(b[...,None]*np.array(core)+k[...,None]*np.array(rim)+f[...,None]*np.array(halo)))
def render(red):
    g,r=scene(red); grain=1+G(rng.normal(0,1,(H,W)),.7)*.16; yy,xx=np.mgrid[:H,:W]; gl=np.zeros((H,W),np.float32); gl[62:500,48:512]=1; gl=G(gl,4)
    base=bg.copy(); lum=base.mean(2); neutral=np.stack([lum*.80,lum*1.12,lum*.86],-1)*1.05; vig=1-.35*(((xx-280)/235)**2+((yy-281)/225)**2).clip(0,1.6); neutral=neutral*(.72+.4*vig[...,None])+np.array((3,8,5)); base=base*(1-gl[...,None])+neutral*gl[...,None]
    Lg=light(g*grain,(.42,1.5,.62),(.03,.36,.10),(0,.075,.022)); Lr=light(r*grain,(1.7,.55,.38),(.40,.05,.03),(.08,.004,0)); L=1-(1-Lg)*(1-Lr); return np.clip(base+(255-base)*L*gl[...,None],0,255).astype(np.uint8)
for n,red in (("green",False),("two",True)): Image.fromarray(render(red)).save(OUT+f"crt_{n}.png")

P_="C:/Users/User/Documents/GodotProjects/Novaja_Igra/"; sc=Image.open(P_+"docs/context/assetPlan/work/boards/sceneMid.png").convert("RGB").crop((0,88,768,432)).resize((1280,573),Image.LANCZOS)
for n in ("two","green"):
    scr=Image.new("RGB",(1280,720)); scr.paste(sc,(0,0))
    for f,xy in ((OUT+"bar_new.png",(0,486)),(OUT+f"crt_{n}.png",(864,372)),(D+"ui52/stripB.png",(1152-128,318)),(D+"ui52/pauseB.png",(10,10))): a=Image.open(f).convert("RGB"); a=a.resize((round(a.width*.5*1280/1152),round(a.height*.5*1280/1152)),Image.LANCZOS); scr.paste(a,(round(xy[0]*1280/1152),round(xy[1]*1280/1152)))
    scr.save(OUT+f"screenC_{n}.png")
