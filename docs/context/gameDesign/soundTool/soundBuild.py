# 받은 녹음을 게임용 wav로. 44.1kHz 모노 16비트
import sys,numpy as np,scipy.io.wavfile as W,scipy.signal as S,glob,os,warnings
warnings.filterwarnings("ignore"); N,O=sys.argv[1]+"/",sys.argv[2]+"/"; R=44100; rng=np.random.default_rng(7); os.makedirs(O,exist_ok=True)
def rd(p):
    r,x=W.read(p); x=x.astype(np.float64)/(2**31 if x.dtype==np.int32 else 2**15); x=x.mean(1) if x.ndim>1 else x
    return x if r==R else S.resample_poly(x,R//300,r//300)
def filt(x,f,k,o=2): return S.sosfilt(S.butter(o,f,k,fs=R,output="sos"),x)
def cut(x,s,d,fade=.12): i=int((s-.004)*R); y=x[i:i+int(d*R)].copy(); n=int(fade*R); y[-n:]*=np.linspace(1,0,n)**2; return y
def slow(x,k): return np.interp(np.arange(0,len(x)-1,k),np.arange(len(x)),x)
def mix(d,*p):
    o=np.zeros(int(d*R))
    for t,x,g in p: i=int(t*R); n=min(len(x),len(o)-i); o[i:i+n]+=x[:n]*g
    return o
def room(x,d=.5,g=.16): # 실내의 짧은 울림
    t=np.arange(int(d*R))/R; h=filt(rng.normal(0,1,len(t)),(250,4500),"band")*np.exp(-t*11); h/=np.sqrt((h**2).sum()); y=np.concatenate([x,np.zeros(len(t))]); w=S.fftconvolve(x,h)[:len(y)]; return y[:len(w)]+w*g
def squash(x,k=2.2): x=x/np.abs(x).max(); return np.tanh(x*k)/np.tanh(k)
def out(n,x,peak): x=x/np.abs(x).max()*peak; f=int(.03*R); x[-f:]*=np.linspace(1,0,f); W.write(O+n+".wav",R,(x*32767).astype(np.int16)); print("%-10s %.2f초 최대 %.2f 평균 %.3f"%(n,len(x)/R,np.abs(x).max(),np.sqrt((x**2).mean())))
p1,p2,r1,r2=(rd(N+"dlSounds/"+n+".wav") for n in ("pistol_1","pistol_2","rifle_1","rifle_2")); k=lambda n: rd(N+"dlWav/"+n+".wav")
for i,(x,s) in enumerate(((p1,.438),(p1,4.806),(p2,.334),(p2,4.408))): out("shot_%d"%(i+1),room(squash(cut(x,s,.62))),.8)
for i,(x,s) in enumerate(((r2,.338),(r2,4.4),(r1,.268))): out("rifle_%d"%(i+1),room(squash(cut(x,s,.42))),.8)
for i,s in enumerate((.338,4.4)): c=slow(cut(r2,s,.5),.62); out("cannon_%d"%(i+1),room(squash(c+filt(c,180,"low")*1.6,2.6)),.92)
b=slow(cut(p1,.438,.9,.3),.34); t=np.arange(int(2.0*R))/R; rum=filt(rng.normal(0,1,len(t)),240,"low")*np.exp(-t*2.6); rum/=np.abs(rum).max(); grit=filt(rng.normal(0,1,len(t)),(900,6000),"band")*np.exp(-t*4.5)*np.clip(t*30,0,1); grit/=np.abs(grit).max()
out("blast",squash(mix(2.1,(0,b/np.abs(b).max(),1),(0,cut(r1,.268,.3),.8),(.01,rum,.75),(.03,grit,.16)),2.4),.97)
for i in range(3): out("hit_%d"%(i+1),k("impact_punch_heavy_00%d"%i),.6); out("miss_%d"%(i+1),filt(k("impact_metal_medium_00%d"%i),350,"high"),.32)
F=[k("footstep_concrete_00%d"%i) for i in range(5)]
for i in range(2): out("step_%d"%(i+1),mix(.55,(0,F[i],1),(.13,F[i+2],.8),(.27,F[(i+3)%5],.95)),.34)
for i in range(2): out("fall_%d"%(i+1),mix(.75,(.02,k("impact_soft_heavy_00%d"%i),.6),(.2,k("impact_soft_heavy_00%d"%(i+1)),1),(.27,k("impact_punch_heavy_00%d"%i),.35)),.55)
m=k("impact_metal_medium_001"); out("land",mix(.75,(0,slow(m,1.5),1),(.2,slow(m,1.7),.5),(.33,slow(m,1.85),.28),(.42,slow(m,1.9),.16)),.45)
for i,n in enumerate(("switch_001","switch_002")): out("key_%d"%(i+1),rd(N+"dlSounds/"+n+".wav")[:int(.2*R)],.34)
out("turn",slow(rd(N+"dlSounds/switch_003.wav")[:int(.3*R)],.8),.4)
