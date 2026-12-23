# 카드가 들어갈 조작판: 큰 유리는 비우고, 같은 표시창을 줄여 금속판에 하나 더. 차례와 적 수가 거기로 감
import sys; M=sys.argv[1]+"/mm/"; HUD=sys.argv[1]+"/hud/"; SC=.56; WX,WY=474,80      # 작은 창의 크기와 자리(화면 칸, 바 기준)
b=open(M+"export.py",encoding="utf-8").read(); e=b.index("# 배치도 유리 두 가지"); b=b[:e]
import re
b=b.replace('b_=b_.replace("h,w=key.shape','b_=b_.replace("ny_=int(27*K)","ny_=int(12*K)",1); i_=b_.index("for x,s in zip(GX"); j_=b_.index("\\n",i_); b_=b_[:i_]+WINDOW+b_[j_:]\nb_=b_.replace("h,w=key.shape',1)
WINDOW='''
SC,WX,WY=%g,%g,%g; u=lambda v:int(v*K); pc=left[u(20):u(149),u(39):u(397)]; pc=join(pc[:,:u(125)],pc[:,u(239):],u(14),1); pw,ph=int(pc.shape[1]*SC),int(pc.shape[0]*SC)
pc=np.asarray(Image.fromarray(pc.clip(0,255).astype(np.uint8)).resize((pw,ph),Image.LANCZOS)).astype(np.float32); ms=soft(ph,pw,(5,5,pw-5,ph-5),2.2); x_,y_=u(WX),u(WY); bar[y_:y_+ph,x_:x_+pw]=bar[y_:y_+ph,x_:x_+pw]*(1-ms)+pc*ms
sh=N.gaussian_filter(ms[...,0],1.2)[...,None]
PAIRS=[WX+(107-39)*SC,WX+(335-39-(239-125+14))*SC]; PY=WY+(84-20)*SC
for x,s in zip(PAIRS,("차례","적")): bar=write(bar,(x*K,(WY-7.5)*K),s,13*K,(181,169,72),.95,.8,1)
'''%(SC,WX,WY)
# 꺼진 숫자 자국은 작은 창에만
a=b.index("for gx in (107,221,335):"); z=b.index("png(full2,\"bar\")"); b=b[:a]+'''gh=np.asarray([np.asarray(Image.fromarray(ghost[...,c].astype(np.float32)).resize((int(120*SC),int(200*SC)),Image.LANCZOS)) for c in range(3)]).transpose(1,2,0)
for gx in PAIRS:
    for j in (0,1): x=round((gx+(-18+36*j)*SC)*2)-gh.shape[1]//2; y=round(PY*2)-gh.shape[0]//2; full2[y:y+gh.shape[0],x:x+gh.shape[1]]+=gh
'''+b[z:].replace('png(full2,"bar")','png(full2,"barCards")')
exec(b); print("숫자 자리",[round(p,1) for p in PAIRS],"y",round(PY,1),"크기",SC)
