# 게임에 넣을 UI 조각. 화면 1칸(1152x648 기준) = 그림 2픽셀
import re
M="C:/Users/User/AppData/Local/Temp/claude/s/258258087637/scratchpad/mm/"; HUD="C:/Users/User/AppData/Local/Temp/claude/s/258258087637/scratchpad/hud/"
b_=open("C:/Users/User/Documents/GodotProjects/Novaja_Igra/docs/context/gameDesign/ui52/bar.py",encoding="utf-8").read().replace("C:/Users/User/AppData/Local/Temp/claude/s/135139185952/scratchpad/mk/",M)
b_=b_.replace("h,w=key.shape[:2]; em=soft(h,w,(8,8,w-8,h-8),4); bar[ky:ky+h,kx:kx+w]=","h,w=key.shape[:2]; em=soft(h,w,(8,8,w-8,h-8),4); KEYBOX=(kx,ky,w,h); bar[ky:ky+h,kx:kx+w]=",1); assert "KEYBOX=" in b_; exec(b_)
MW,MH=int(288*K),int(276*K)
r_=open(P+"docs/context/gameDesign/ui52/rest.py",encoding="utf-8").read(); i0=r_.index("GO=P+"); i1=r_.index("# ---------- 떠 있는 단추 받침"); i2=r_.index("save(stA"); exec(r_[i0:r_.index("def save(")]+r_[i1:i2].replace('save(stA,"stripA")',''))
def png(a,n): Image.fromarray(a.clip(0,255).astype(np.uint8)).save(HUD+n+".png")
def shrink(a,w,h): return np.asarray(Image.fromarray(a.clip(0,255).astype(np.uint8)).resize((w,h),Image.LANCZOS)).astype(np.float32)
def push(k,d=8,dark=.86):                                            # 눌림: 겉면이 내려가고 윗틈이 어두워짐
    g=k.mean(2).mean(1); y0=int(np.argmax(np.diff(N.gaussian_filter1d(g,1.5))[:k.shape[0]//2])); y1=k.shape[0]-int(k.shape[0]*.09); o=k.copy(); o[y0+d:y1]=k[y0:y1-d]*dark; o[y0:y0+d]=k[max(0,y0-4)][None]*.75; return o
# 아래 바와 행동 종료
full2=shrink(bar,1728,324); kx,ky,kw,kh=KEYBOX; bx=[round(kx/K*2)-4,round(ky/K*2)-4,round((kx+kw)/K*2)+4,round((ky+kh)/K*2)+4]; dn=bar.copy(); em=soft(kh,kw,(8,8,kw-8,kh-8),4); pk=push(key,9); dn[ky:ky+kh,kx:kx+kw]=dn[ky:ky+kh,kx:kx+kw]*(1-em)+pk*em; dn2=shrink(dn,1728,324)
png(full2[bx[1]:bx[3],bx[0]:bx[2]],"endKey"); png(dn2[bx[1]:bx[3],bx[0]:bx[2]],"endKeyDown"); print("행동 종료 자리(그림 픽셀)",bx)
# 카메라, Pause
def both(w,keys,n):
    up=strip(w,keys); st=rng.bit_generator.state; dw=up.copy(); x=w-int(14*K)
    for j,(k_,gap) in enumerate(keys):
        x-=k_.shape[1]; pz=push(k_,8) if n!="cameraKey" or j==1 else k_; dw=put(dw,pz,x,(SH-k_.shape[0])//2-2); x-=gap
    ww,hh=round(w/K)*2,round(SH/K)*2; png(shrink(up,ww,hh),n); png(shrink(dw,ww,hh),n+"Down"); print(n,ww,hh)
both(int(128*K),((kF,-int(3*K)),(kD,0)),"cameraKey"); both(int(114*K),((kP,0),),"pauseKey")
# 켜진 숫자: 유리에 더해지는 빛만
m_=open(M+"map2.py",encoding="utf-8").read(); K_=K; S_=src; exec(m_[:m_.index('if __name__=="__main__":')]); src=S_; K=K_; f=1.95; cw,ch=int(60*K),int(100*K)
def cell(s,off=False):
    a=np.zeros((ch,cw),np.float32); g=np.asarray(Image.fromarray((glyph(s)*255).astype(np.uint8)).resize((int(64*f),int(120*f)),Image.LANCZOS)).astype(np.float32)/255; y0=int(ch/2-55*f); x0=int(cw/2-28*f); a[y0:y0+g.shape[0],x0:x0+g.shape[1]]=g; return a
base_d=full2[70:270,180:300].mean((0,1)); Lb=expo(base_d[None,None]); sheet=np.zeros((200,1200,3),np.float32); sm=lambda a:np.stack([np.asarray(Image.fromarray(a[...,c].astype(np.float32)).resize((120,200),Image.LANCZOS)) for c in range(3)],-1)
yy,xx=np.mgrid[:200,:120]; edge=np.clip(np.minimum.reduce([xx,119-xx,yy,199-yy])/12.,0,1)[...,None]
for i in range(10): a=cell(NUM[str(i)]); L=light(a); co=a[...,None]*CORE; L=co+(L-co)*streak(ch,cw); sheet[:,i*120:(i+1)*120]=(tone(Lb+np.maximum(sm(L),0))-tone(Lb))*edge
png(sheet,"digits"); ghost=(tone(Lb+sm(cell("abcdefg")[...,None]*np.array((.006,.055,.075),np.float32)))-tone(Lb))
for gx in (107,221,335):
    for j in (0,1): x=round((gx-18+36*j)*2)-60; y=round(84*2)-100; full2[y:y+200,x:x+120]+=ghost
png(full2,"bar")
# 배치도 유리 두 가지
s_=open(M+"su27.py",encoding="utf-8").read(); exec(s_[:s_.index('if __name__=="__main__":')]); z=np.zeros((H,W),np.float32)
a=render2(z).astype(np.float32); png(a,"map")
def nav():                                                           # Су-27 항법 화면의 유리: 잰 밝기, 비스듬한 비침, 닦은 자국
    yy,xx=np.mgrid[:H,:W]; gl=np.zeros((H,W),np.float32); gl[62:500,48:512]=1; gl=G(gl,3.5)[...,None]; u=(xx-48)/464.; v=(yy-62)/438.; t=.42+.34*v-.30*np.exp(-((u-.04)/.10)**2)*(1-v)-.25*np.clip((u-.86)/.14,0,1)
    beam=np.exp(-(((u*.75-v*.42)-.24)/.17)**2)*.36+np.exp(-(((u*.75-v*.42)-.02)/.05)**2)*.10; wipe=G(rng.normal(0,1,(H,W)),(.8,40)); wipe/=wipe.std(); sw=G(rng.normal(0,1,(H,W)),(12,46)); sw/=np.abs(sw).max(); t=np.clip(t*.62+beam+wipe*.022+sw*.13,0,1)[...,None]
    c=np.where(t<.5,np.array((40,43,56))*(1-t*2)+np.array((64,66,83))*t*2,np.array((64,66,83))*(2-t*2)+np.array((96,104,125))*(t*2-1)); lum=bg.mean(2); tex=np.clip(lum/np.maximum(G(lum,14),1),.75,1.35)[...,None]; edge_=np.clip(np.minimum.reduce([u,1-u,v,1-v])/.05,0,1)[...,None]
    sc=G((rng.random((H,W))>.99999).astype(np.float32),(.5,2.2)); return bg*(1-gl)+(c*(.55+.45*edge_)*(.75+.25*tex)+sc[...,None]*170)*gl
png(nav(),"mapNav")
for f_ in ("bar","map","mapNav","endKey","endKeyDown","cameraKey","cameraKeyDown","pauseKey","pauseKeyDown","digits"): print(f_,Image.open(HUD+f_+".png").size)
