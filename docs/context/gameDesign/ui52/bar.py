import numpy as np
from PIL import Image,ImageDraw,ImageFont
from scipy import ndimage as N
P="C:/Users/User/Documents/GodotProjects/Novaja_Igra/"; OUT="C:/Users/User/AppData/Local/Temp/claude/s/135139185952/scratchpad/mk/"
KO=P+"assets/fonts/KCC-KP-CheonRiMa-Normal-KP-2011KPS.ttf"
src=np.asarray(Image.open(P+"docs/context/gameDesign/refs/mk52.jpg").convert("RGB")).astype(np.float32); rng=np.random.default_rng(52)
K=3086/864                                                       # 화면 1칸(1152 기준) = 원본 3.57픽셀. 줄이는 것은 맨 끝에 한 번
# ---------- 금속 판
X0,X1,YA,YB=1800,3630,440,1352; sub=src[YA:YB,X0:X1]; L=sub.mean(2); sat=sub.max(2)-sub.min(2)
ok=N.binary_erosion((L<70)&(L>26)&(sat<30),iterations=5); lowp=np.stack([N.gaussian_filter(np.where(ok,sub[...,c],0),25)/np.maximum(N.gaussian_filter(ok.astype(np.float32),25),1e-3) for c in range(3)],-1)
yy,xx=np.nonzero(ok); pick=rng.choice(len(yy),40000,replace=False); u=xx[pick]/(X1-X0); v=yy[pick]/(YB-YA); B=lambda u,v:np.stack([np.ones_like(u),u,v,u*v,u*u,v*v],-1)
C=np.linalg.lstsq(B(u,v),sub[yy[pick],xx[pick]],rcond=None)[0]; hi=np.clip(sub-lowp,-16,16)
runs=[]                                                          # 단추도 글씨도 없는 가로 토막들
for r in range(0,YB-YA-5):
    o=ok[r:r+5].all(0); d=np.diff(np.r_[0,o.astype(int),0]); a,b=np.nonzero(d==1)[0],np.nonzero(d==-1)[0]; runs+=[(r,s,e) for s,e in zip(a,b) if e-s>90]
print("깨끗한 토막",len(runs),"가장 긴 것",max(e-s for _,s,e in runs))
def plate(h,w):
    uu,vv=np.meshgrid(np.linspace(0,1,w),np.linspace(0,1,h)); g=np.zeros((h+5,w,3),np.float32); y=0
    while y<h:
        n=int(rng.integers(2,6)); x=0
        while x<w:
            r,s,e=runs[rng.integers(len(runs))]; t=hi[YA*0+r:r+n,s:e]; t=t[:,::-1] if rng.random()<.5 else t; m=min(e-s,w-x); t=t[:,:m].copy(); f=min(24,m)
            if x>0: k=np.linspace(0,1,f)[None,:,None]; t[:,:f]=t[:,:f]*k+last[:n,:f]*(1-k) if last.shape[1]>=f else t[:,:f]
            g[y:y+n,x:x+m]=t; last=np.pad(t[:,-24:],((0,6),(0,0),(0,0)),mode="edge")[:, ::-1]; x+=m
        y+=n
    return (B(uu,vv)@C).astype(np.float32)+g[:h]
def join(a,b,n,axis):
    a=np.moveaxis(a,axis,0); b=np.moveaxis(b,axis,0); t=(0.5-0.5*np.cos(np.linspace(0,np.pi,n))).reshape(-1,1,1).astype(np.float32); return np.moveaxis(np.concatenate([a[:-n],a[-n:]*(1-t)+b[:n]*t,b[n:]]),0,axis)
def soft(h,w,box,f): m=np.zeros((h,w),np.float32); x0,y0,x1,y1=box; m[y0:y1,x0:x1]=1; return N.gaussian_filter(m,f)[...,None]
# ---------- 몸체
Y0,H=412,579; W=3086; left=src[Y0:Y0+H,176:1752].copy(); rw=W-left.shape[1]
fr=join(src[412:712,1752:3655],src[1078:1376,1752:3655],19,0); nL=760; fr=join(fr[:,:nL],fr[:,fr.shape[1]-(rw-nL+60):],60,1)
box=(26,40,rw-(3655-3621)-8,H-(1376-1352)-4); fr=fr*(1-soft(H,rw,box,2.5))+plate(H,rw)*soft(H,rw,box,2.5)
# ---------- 표시창: 켜진 글자와 꺼진 숫자 자국, 비친 자국을 통째로 지움
g=left; gx0,gy0,gx1,gy1=330,150,1330,430; bad=np.zeros(g.shape[:2],bool); bad[gy0:gy1,gx0:gx1]=True; area=np.zeros_like(bad); area[96:492,182:1408]=True
w=(area&~bad).astype(np.float32); fill=np.stack([N.gaussian_filter(g[...,c]*w,55)/np.maximum(N.gaussian_filter(w,55),1e-4) for c in range(3)],-1)
gr=g[110:148,360:1300]; gr=np.clip(gr-N.gaussian_filter(gr,(6,6,0)),-5,5); tile=np.concatenate([gr[:,rng.integers(0,40):][:, :900] if i%2 else gr[::-1,rng.integers(0,40):][:, :900] for i in range(9)],0)
gn=np.zeros_like(g); gn[gy0-20:gy0-20+tile.shape[0],gx0-10:gx0-10+900]=tile[:min(tile.shape[0],H-gy0+20)]; sm=soft(H,g.shape[1],(gx0,gy0,gx1,gy1),14); left=g*(1-sm)+(fill+gn*.6)*sm
left0=left.copy()
left=join(left[:74],left[50:],14,0); left=join(left[:300],left[296:],14,0)   # 이름표 자리만큼 윗틀을 늘리고, 비운 유리 가운데서 그만큼 뺌
bar=np.concatenate([left,fr],1)
# ---------- 행동 종료: СХ 단추의 양 끝은 그대로, 가운데만 이어서 넓힘
k=src[1138:1290,3340:3545].copy(); a=k[:,44:57].mean(1); b=k[:,161:172].mean(1); FW=int(168*K/1.42); mid=FW-(57-29)-(181-161); t=np.linspace(0,1,mid)[None,:,None]
grain=src[560:700,1910:1940]; m=a[:,None]*(1-t)+b[:,None]*t+N.gaussian_filter(rng.normal(0,1,(k.shape[0],mid,1)),(.8,.8,0))*2.2; key=np.concatenate([k[:,:57],m,k[:,161:]],1)
f=N.gaussian_filter(rng.normal(0,1,(key.shape[0],key.shape[1])),(9,26)); f/=np.abs(f).max(); key=np.asarray(Image.fromarray(key.clip(0,255).astype(np.uint8)).resize((int(key.shape[1]*1.42),int(key.shape[0]*1.42)),Image.LANCZOS)).astype(np.float32)
def write(img,xy,s,size,col,op=1,blur=1.1,bold=2,worn=0,anchor="mm"):   # 인쇄된 글씨: 가장자리가 살짝 번지고 닳음
    m=Image.new("L",(img.shape[1],img.shape[0])); ImageDraw.Draw(m).text(xy,s,font=ImageFont.truetype(KO,int(size)),fill=255,anchor=anchor,stroke_width=bold); m=N.gaussian_filter(np.asarray(m).astype(np.float32)/255,blur)
    if worn: q=N.gaussian_filter(rng.normal(0,1,m.shape),(5,7)); q=q/q.std(); cy,cx=np.mgrid[:m.shape[0],:m.shape[1]]; hand=np.exp(-(((cx-xy[0]*1.12)/(size*2.2))**2+((cy-xy[1]*1.1)/(size*.8))**2)); m=m*np.clip(1-worn*hand*np.clip(q+.6,0,1.6),0,1)
    return img*(1-m[...,None]*op)+np.array(col,np.float32)*m[...,None]*op
key=write(key,(key.shape[1]/2+4,key.shape[0]*.52),"행동 종료",23*K,(250,238,226),.97,.9,2,.16)
kx=int((845-14)*K)-key.shape[1]+18; ky=int(148*K)-key.shape[0]+14; h,w=key.shape[:2]; em=soft(h,w,(8,8,w-8,h-8),4); bar[ky:ky+h,kx:kx+w]=bar[ky:ky+h,kx:kx+w]*(1-em)+key*em; keyMid=ky+h*.52
nm=src[296:405,300:1580]; nm=np.asarray(Image.fromarray(nm.clip(0,255).astype(np.uint8)).resize((int(nm.shape[1]*.5),int(nm.shape[0]*.5)),Image.LANCZOS)).astype(np.float32); nh,nw=nm.shape[:2]   # 실제 명판
mk=Image.new("L",(nw*4,nh*4)); ImageDraw.Draw(mk).rounded_rectangle((12,12,nw*4-13,nh*4-13),radius=64,fill=255); mk=np.asarray(mk.resize((nw,nh),Image.LANCZOS)).astype(np.float32)[...,None]/255; nx_=int(474*K); ny_=int(27*K); bar[ny_:ny_+nh,nx_:nx_+nw]=bar[ny_:ny_+nh,nx_:nx_+nw]*(1-mk)+nm*mk
sc=src[712:760,2030:2095]-N.gaussian_filter(src[712:760,2030:2095],(12,12,0)); q=np.clip(sc,0,120)*(sc>14); bar[int(96*K):int(96*K)+48,int(560*K):int(560*K)+65]+=q    # 실제 긁힌 자국 하나
# ---------- 이름표: 실물 스위치 글씨처럼 흰 인쇄
GX=(107,221,335)                                                  # 유리를 여섯으로 나눈 1, 3, 5번째 금. 이름표와 숫자가 같은 축
for x,s in zip(GX,("차례","아군","적")): bar=write(bar,(x*K,14.6*K),s,14*K,(214,212,210),.95,.8,1)
np.save(OUT+"bar.npy",bar); Image.fromarray(bar.clip(0,255).astype(np.uint8)).resize((1728,324),Image.LANCZOS).save(OUT+"bar.png")
