# 공식 틀 압축에서 안드로이드 파일만 부분 내려받기
import io,sys,urllib.request,zipfile,os
sys.stdout.reconfigure(encoding="utf-8"); U="https://github.com/godotengine/godot/releases/download/4.7.1-stable/Godot_v4.7.1-stable_mono_export_templates.tpz"; O=sys.argv[1]
r=urllib.request.urlopen(urllib.request.Request(U,method="HEAD")); real=r.geturl(); size=int(r.headers["Content-Length"])
class R(io.RawIOBase):
    pos=0; cache=(0,b"")
    def seekable(s): return True
    def readable(s): return True
    def seek(s,o,w=0): s.pos=o if w==0 else (s.pos+o if w==1 else size+o); return s.pos
    def tell(s): return s.pos
    def read(s,n=-1):
        if n<0: n=size-s.pos
        a,d=s.cache
        if not(a<=s.pos and s.pos+n<=a+len(d)):
            k=max(n,8<<20); e=min(size,s.pos+k)-1
            for t in range(4):
                try: d=urllib.request.urlopen(urllib.request.Request(real,headers={"Range":f"bytes={s.pos}-{e}"}),timeout=60).read(); break
                except Exception as x: err=x
            else: raise err
            a=s.pos; s.cache=(a,d)
        b=d[s.pos-a:s.pos-a+n]; s.pos+=len(b); return b
    def readinto(s,b): d=s.read(len(b)); b[:len(d)]=d; return len(d)
z=zipfile.ZipFile(R())
for i in z.infolist(): print(i.filename,i.compress_size)
for n in z.namelist():
    b=os.path.basename(n)
    if b in ("android_release.apk","android_debug.apk","version.txt","icudt_godot.dat"):
        with z.open(n) as f,open(O+"/"+b,"wb") as g:
            while True:
                d=f.read(4<<20)
                if not d: break
                g.write(d)
        print("받음",b,os.path.getsize(O+"/"+b))
