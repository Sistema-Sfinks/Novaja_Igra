# 라포르트(보고서) 시안. 반 장짜리 종이에 타자기로 친 것처럼. 사용: python raport.py <저장할 png> [접수 도장 날짜]
import sys, numpy as np
from PIL import Image, ImageDraw, ImageFont, ImageFilter
from scipy import ndimage as ND
rng=np.random.default_rng(7); W,H=1000,700; F="C:/Windows/Fonts/"
def noise(s,seed): return ND.gaussian_filter(np.random.default_rng(seed).normal(size=(H,W)),s)
def unit(a): return (a-a.mean())/a.std()
# 종이: 섬유, 얼룩, 가장자리 바램, 접힌 자국
fiber=unit(ND.gaussian_filter(np.random.default_rng(1).normal(size=(H,W)),(0.6,2.2)))*2.4+unit(ND.gaussian_filter(np.random.default_rng(2).normal(size=(H,W)),(2.6,0.7)))*1.6
cloud=unit(noise(60,3))*3.2+unit(noise(14,4))*1.7; y,x=np.mgrid[0:H,0:W]; edge=np.minimum.reduce([x,y,W-1-x,H-1-y]).astype(float); fade=np.exp(-edge/38)*20+np.exp(-edge/7)*12
fold=-9*np.exp(-((y-352-3*np.sin(x/170))/1.6)**2)+5*np.exp(-((y-356-3*np.sin(x/170))/2.6)**2)
base=np.array([214,203,176.])[None,None]+(fiber+cloud+fold-fade)[...,None]*np.array([1,1,1.12])
ink=np.zeros((H,W))
def typed(text,x0,y0,size=30,font="batang.ttc",step=None,center=False,sp=0,cyr="courbd.ttf"):
    fk=ImageFont.truetype(F+font,size); fc=ImageFont.truetype(F+cyr,int(size*1.04)); adv=[]
    for c in text: adv.append((fk if ord(c)>0x1100 else fc).getlength(c)*(0.97 if ord(c)>0x1100 else 0.94)+sp)
    if center: x0=x0-sum(adv)/2
    for c,a in zip(text,adv):
        if c!=" ":
            f=fk if ord(c)>0x1100 else fc; im=Image.new("L",(size*3,size*3),0); d=ImageDraw.Draw(im); d.text((size,size*2),c,font=f,fill=255,anchor="ls",stroke_width=1 if ord(c)>0x1100 else 0)
            im=im.rotate(rng.normal(0,0.7),Image.BICUBIC,center=(size,size*2)); g=np.asarray(im).astype(float)/255*rng.uniform(0.72,1.0); g*=np.clip(1+unit(ND.gaussian_filter(rng.normal(size=g.shape),2.2))*0.16,0.4,1.15)
            px,py=int(round(x0-size+rng.normal(0,0.3))),int(round(y0-size*2+rng.normal(0,0.45))); h,w=g.shape; Y0,Y1,X0,X1=max(py,0),min(py+h,H),max(px,0),min(px+w,W); ink[Y0:Y1,X0:X1]=np.maximum(ink[Y0:Y1,X0:X1],g[Y0-py:Y1-py,X0-px:X1-px])
        x0+=a
typed("Начальнику УВД исполкома",560,74,21); typed("Ферганского облсовета",560,104,21); typed("페르가나 주 내무국장 앞",560,140,23)
typed("РАПОРТ",500,212,44,center=True,sp=11); typed("보고",500,250,24,center=True,sp=8)
typed("Докладываю следующее. 다음과 같이 보고합니다.",92,312,25)
L=[("1.","Ил-76","활주로 이탈, 앞바퀴 파손"),("2.","용의자","3명 제압 (주모자 포함)"),("3.","압수","군용 총기, 유조차 2대")]
for i,(n,k,v) in enumerate(L): Y=378+i*52; typed(n,120,Y,30); typed(k,168,Y,30); typed(v,330,Y,30)
typed("순찰경비대 (ППС) 조장",92,592,24); typed("сержант милиции  중사",92,626,24)
out=base*(1-ink[...,None]*0.86)+np.array([34,32,40.])[None,None]*ink[...,None]*0.86
def blend(mask,color,k): global out; m=(mask*k)[...,None]; out=out*(1-m)+out*np.array(color)[None,None]/255*m
# 접수 도장: 보라색 잉크, 고르게 안 찍힘
S=Image.new("L",(W,H),0); d=ImageDraw.Draw(S); X,Y=70,48; d.rectangle((X,Y,X+318,Y+112),outline=255,width=4); d.line((X,Y+40,X+318,Y+40),fill=255,width=2); f1=ImageFont.truetype(F+"arialbd.ttf",18); f2=ImageFont.truetype(F+"courbd.ttf",27)
d.text((X+159,Y+21),"УВД Ферганского облисполкома",font=f1,fill=255,anchor="mm"); d.text((X+16,Y+60),"Вх. №",font=f1,fill=255,anchor="lm"); d.text((X+86,Y+60),"1147",font=f2,fill=255,anchor="lm"); d.text((X+16,Y+90),"14 ИЮЛ 1986",font=f2,fill=255,anchor="lm")
s=np.asarray(S.rotate(2.3,Image.BICUBIC,center=(X+159,Y+56)).filter(ImageFilter.GaussianBlur(0.8))).astype(float)/255; s*=np.clip(0.85+unit(noise(9,11))*0.22+unit(noise(1.6,12))*0.2,0,1); blend(s,(92,62,150),0.86)
# 서명: 파란 볼펜, 빠르게 한 번에
from scipy.interpolate import splprep,splev
P=np.array([(560,612),(575,560),(592,548),(586,604),(566,634),(604,590),(628,582),(622,612),(646,588),(664,584),(660,612),(690,586),(706,592),(720,610),(770,584),(842,574)],float)
tck,_=splprep(P.T,s=30); u=np.linspace(0,1,6000); sx,sy=splev(u,tck); B=Image.new("L",(W*3,H*3),0); d=ImageDraw.Draw(B); wd=2.1+0.9*np.sin(u*19)
for a,b,w in zip(sx,sy,wd): d.ellipse((a*3-w*1.5,b*3-w*1.5,a*3+w*1.5,b*3+w*1.5),fill=255)
blend(np.asarray(B.resize((W,H),Image.LANCZOS)).astype(float)/255,(38,52,140),0.88)
d=ImageDraw.Draw(L0:=Image.new("L",(W,H),0)); d.line((548,634,860,634),fill=150,width=1); blend(np.asarray(L0)/255.,(60,56,60),0.8)
# 철 구멍 둘
hole=np.zeros((H,W),bool)
for cy in (270,430): hole|=(x-34)**2+(y-cy)**2<11**2
ring=ND.binary_dilation(hole,iterations=2)&~hole; out[ring]*=0.78
alpha=np.where(hole,0,255).astype(np.uint8); rag=unit(ND.gaussian_filter1d(rng.normal(size=W),3))*0.8
out=ND.gaussian_filter(out,(0.35,0.35,0)); im=Image.fromarray(np.dstack([np.clip(out,0,255).astype(np.uint8),alpha]),"RGBA"); im.save(sys.argv[1])
