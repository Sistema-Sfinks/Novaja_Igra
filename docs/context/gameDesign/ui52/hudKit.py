# 조작판 사진에서 안내창, 명판, 턴 표시, 수치 칸, 단추를 잘라 만든다. 새로 그리는 것은 글씨뿐
# 사용: python hudKit.py <hud 폴더(원본 bar.png 등)> <엄폐물 폴더> <글꼴> <저장 폴더>
import sys, numpy as np
from PIL import Image, ImageDraw, ImageFont, ImageFilter
from scipy import ndimage as ND
HUD,CV,FONT,OUT=[a.rstrip("/")+("" if a.endswith(".ttf") else "/") for a in sys.argv[1:5]]; rng=np.random.default_rng(5)
load=lambda n:np.asarray(Image.open(HUD+n+".png").convert("RGB")).astype(float)
def save(a,n,alpha=None):
    im=Image.fromarray(np.clip(a,0,255).round().astype(np.uint8),"RGB")
    if alpha is not None: im=im.convert("RGBA"); im.putalpha(Image.fromarray(np.clip(alpha*255,0,255).astype(np.uint8)))
    im.save(OUT+n+".png"); return im
def mask(h,w,box,soft):
    m=np.zeros((h,w)); x0,y0,x1,y1=box; m[y0:y1,x0:x1]=1; return ND.gaussian_filter(m,soft)[...,None] if soft else m[...,None]
def write(a,x,y,text,size,color=(216,216,210),font=None,anchor="mm",wide=1.0,k=0.93): # 판에 찍은 인쇄: 조금 번지고 고르지 않음
    f=ImageFont.truetype(font or FONT,int(size)); l=Image.new("L",(int(a.shape[1]/wide),a.shape[0]),0); ImageDraw.Draw(l).text((x/wide,y),text,font=f,fill=255,anchor=anchor); l=l.resize((a.shape[1],a.shape[0]),Image.LANCZOS).filter(ImageFilter.GaussianBlur(0.75))
    m=np.asarray(l).astype(float)/255*k*np.clip(1+ND.gaussian_filter(rng.normal(size=a.shape[:2]),1.1)*0.5,0.7,1.1); m=np.clip(m,0,1)[...,None]; return a*(1-m)+np.array(color,float)*m
bar,pause,end,glass=load("bar"),load("pauseKey"),load("endKey"),load("map")
# 1. 조작판에서 창과 상표를 지우고 새 이름을 바로 찍음
def heal(a,box,src): # box를 src 자리의 결로 메움. 밝기는 둘레에 맞춤
    x0,y0,x1,y1=box; h,w=y1-y0,x1-x0; sx,sy,sw,sh=src; t=a[sy:sy+sh,sx:sx+sw]; g=t-ND.gaussian_filter(t,(9,9,0)); g=np.concatenate([g,g[:,::-1]]*(w//sw+1),1)[:,:w]; g=np.concatenate([g,g[::-1]]*(h//sh+1),0)[:h]
    L=a[y0:y1,x0-10:x0-2].mean(1); R=a[y0:y1,x1+2:x1+10].mean(1); L,R=[ND.gaussian_filter1d(v,12,axis=0) for v in (L,R)]; u=np.linspace(0,1,w)[None,:,None]; base=L[:,None]*(1-u)+R[:,None]*u
    m=np.zeros(a.shape[:2]); m[y0+4:y1-4,x0+4:x1-4]=1; m=ND.gaussian_filter(m,3)[y0:y1,x0:x1][...,None]; a[y0:y1,x0:x1]=a[y0:y1,x0:x1]*(1-m)+(base+g)*m
clean=bar.copy(); src=(1335,62,350,112); heal(clean,(936,18,1318,62),src); heal(clean,(938,120,1216,306),src)
AR="C:/Windows/Fonts/arialbd.ttf"; clean=write(clean,1124,41,"ЭЛЕКТРОНИКА",21,(206,206,202),AR,wide=1.42,k=.86); clean=write(clean,1424,41,"КОМАНДНЫЙ ПУЛЬТ",21,(206,206,202),AR,wide=1.42,k=.86); save(clean,"bar")
# 2. 오른쪽 위의 턴과 적. Pause와 같은 테에 유리창 둘
plate=clean[62:174,1335:1685]; win=bar[161:300,950:1203]; one=np.concatenate([win[:,:126],win[:,-19:]],1); H=108; W=440
rim=np.concatenate([pause[:,:34],np.repeat(pause[:,96:98].mean(1,keepdims=True),W-68,1),pause[:,-34:]],1); inner=np.tile(plate,(1,2,1))[4:4+H,:W]
m=mask(H,W,(15,21,W-15,H-13),1.2); panel=rim*(1-m)+inner*m; edge=ND.gaussian_filter(mask(H,W,(15,21,W-15,H-13),0)[...,0],3)[...,None]; panel*=np.where(m>.5,.55+.45*np.clip((edge-.5)*2.2,0,1),1)
sc=70/one.shape[0]; gw=int(one.shape[1]*sc); g=np.asarray(Image.fromarray(one.clip(0,255).astype(np.uint8)).resize((gw,70),Image.LANCZOS)).astype(float); spots=[]
for x,t in ((26,"턴"),(230,"적")):
    x0=x+66; mm=mask(H,W,(x0+1,24,x0+gw-1,92),1.0); full=np.zeros((H,W,3)); full[23:93,x0:x0+gw]=g; panel=panel*(1-mm)+full*mm; panel=write(panel,x+32,58,t,38); spots.append((x0+(1007-950)*sc,x0+(1045-950)*sc,23+(231-161)*sc))
save(panel,"turnPanel"); print("턴 숫자 자리(2배)",[tuple(round(v,1) for v in s) for s in spots],"숫자 배율",round(sc*.56,3))
# 3. 창(유리)과 명판(금속). 늘려 쓰는 9조각이라 화면 크기로 저장
w9=glass.copy(); strip=w9[:44,300:420]; w9[8:44,40:150]=np.tile(strip,(1,1,1))[8:44,:110]; w9=np.asarray(Image.fromarray(w9.clip(0,255).astype(np.uint8)).resize((288,276),Image.LANCZOS)).astype(float)
gl=mask(276,288,(27,30,261,250),2.0); w9=w9*(1-gl*.45)+np.array([15,17,20.])*gl*.45; save(w9,"window9")
T=228; tag=pause.copy(); mt=mask(108,T,(14,20,T-14,96),1.0); tag=tag*(1-mt)+np.tile(plate,(1,1,1))[2:110,:T]*mt; tag=np.asarray(Image.fromarray(tag.clip(0,255).astype(np.uint8)).resize((114,54),Image.LANCZOS)).astype(float); save(tag,"tag9")
# 4. 수치 칸. 체력은 빨간 단추, 엄폐는 드럼통
red=np.concatenate([end[18:110,22:84],end[18:110,304:366]],1); rm=mask(red.shape[0],red.shape[1],(6,6,red.shape[1]-6,red.shape[0]-5),2.2)[...,0]
def pip(a,al,size,n,dark=False,tint=None):
    v=a.copy()
    if dark: v=(v.mean(2,keepdims=True)*.7+v*.3)*.24+8
    if tint is not None: v=v.mean(2,keepdims=True)*np.array(tint)
    im=Image.fromarray(np.dstack([v.clip(0,255),al*255*(.82 if dark else 1)]).astype(np.uint8),"RGBA").resize(size,Image.LANCZOS); im.save(OUT+n+".png")
pip(red*1.05,rm,(40,24),"hpOn"); pip(red,rm,(40,24),"hpOff",True)
d=np.asarray(Image.open(CV+"drumA.png").convert("RGBA")).astype(float); lab,_=ND.label(d[...,3]>128); print("드럼통 그림",d.shape,"덩어리",[tuple((s[1].start,s[0].start,s[1].stop,s[0].stop)) for s in ND.find_objects(lab)][:4]); 
for n,box,dark in (("coverOn",(190,189,377,496),False),("coverLow",(379,195,578,502),False),("coverOff",(190,189,377,496),True)): c=d[box[1]:box[3],box[0]:box[2]]; pip(c[...,:3]*(1 if dark else 1.25),c[...,3]/255,(26,42),n,dark)
cam,sup=load("cameraKey"),load("supportKey")
def cap(a,box,n): c=a[box[1]:box[3],box[0]:box[2]]; pip(c,mask(c.shape[0],c.shape[1],(2,2,c.shape[1]-2,c.shape[0]-2),1.2)[...,0],(32,22),n)
yel=np.concatenate([cam[24:86,134:158],cam[24:86,198:222]],1); blu=np.concatenate([sup[22:86,38:54],sup[22:86,146:162]],1); Image.fromarray(yel.astype(np.uint8)); cap(yel,(0,0,yel.shape[1],yel.shape[0]),"legendSelected"); cap(blu,(0,0,blu.shape[1],blu.shape[0]),"legendMove"); cap(red,(0,0,red.shape[1],red.shape[0]),"legendShoot")
# 5. Pause 창의 단추. 검은 단추를 늘려 글씨를 찍음
key=pause[18:92,34:196].copy(); face=key[8:62,14:148]; key[8:62,14:148]=ND.gaussian_filter1d(np.repeat(np.concatenate([face[:,:6],face[:,-6:]],1).mean(1,keepdims=True),134,1),2,axis=0)+rng.normal(size=(54,134,1))*1.2
def wide(k,w): return np.concatenate([k[:,:40],np.repeat(k[:,78:80].mean(1,keepdims=True),w-80,1)+rng.normal(size=(k.shape[0],w-80,1))*1.1,k[:,-40:]],1)
for n,t in (("menuResume","계속하기"),("menuRetry","재시작"),("menuHelp","도움말"),("menuSetting","설정"),("menuExit","전투 나가기"),("menuBack","돌아가기")):
    k=wide(key,420); a=write(k,210,37,t,34); save(a,n); dn=np.roll(k,3,0)*.82; save(write(dn,210,40,t,34),n+"Down")
