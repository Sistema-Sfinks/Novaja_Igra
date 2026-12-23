import numpy as np
from PIL import Image,ImageDraw
from scipy import ndimage as nd
D="C:/Users/User/Documents/GodotProjects/Novaja_Igra/docs/context/gameDesign/"; OUT="C:/Users/User/AppData/Local/Temp/claude/s/258258087637/scratchpad/mm/"
S=np.asarray(Image.open(D+"refs/mk52.jpg").convert("RGB")).astype(np.float32)
def cut(x): return S[640:760,x:x+64]
def align(a,b): return max(((a[8:-8,8:-8]*np.roll(np.roll(b,i,0),j,1)[8:-8,8:-8]).sum(),i,j) for i in range(-6,7) for j in range(-6,7))[1:]
E=cut(664); O=cut(853)
core=lambda a: np.clip((a[...,0]-70)/110,0,1)      # 붉은 값은 하얗게 탄 심에서만 높다 -> 번짐과 심이 갈린다
mE,mO=core(E),core(O)
if __name__=="__main__":
    W=Image.new("RGB",(1200,1130)); 
    for i,a in enumerate((E,O)): W.paste(Image.fromarray(a.astype(np.uint8)).resize((580,1087),Image.LANCZOS),(i*600,0))
    d=ImageDraw.Draw(W); k=580/64
    for i in range(2):
        for x in range(0,64,8): d.line((i*600+x*k,0,i*600+x*k,1087),fill=(90,40,40)); d.text((i*600+x*k+2,2),str(x),fill=(255,200,0))
        for y in range(0,120,10): d.line((i*600,y*k,i*600+580,y*k),fill=(90,40,40)); d.text((i*600+2,y*k+2),str(y),fill=(255,200,0))
    W.save(OUT+"seg.png")
