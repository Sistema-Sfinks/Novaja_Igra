import sys,os
from PIL import Image,ImageEnhance
C="battle/battleScenes/vojnikClass/characters/"; os.makedirs("cutScene/people",exist_ok=True); os.makedirs("cutScene/places",exist_ok=True)
for n,o in (("sergeant","sergeant_front_idle"),("driver","driver_front_idle")):
    im=Image.open(C+o+".png").convert("RGBA"); x0,y0,x1,y1=im.getbbox(); cut=im.crop((x0-2,y0-4,x0-2+191,y0-4+264)).resize((573,792),Image.NEAREST); W=Image.new("RGBA",(575,800),(0,0,0,0)); W.paste(cut,(1,8),cut); W.save(f"cutScene/people/{n}.png")
b=Image.open("zz_bgFactory.png").convert("RGB"); ImageEnhance.Brightness(b).enhance(0.62).save("cutScene/places/factory.png")
p=sys.argv[1]+"/mkstage.py"; s=open(p,encoding="utf-8").read()
helper='''
# ==================== 컷씬. 틀은 사용자가 만든 cutSceneClass 그대로. lines: (말하는 사람, 말), 사람이 None이면 글만
CS="cutScene/"; CF=CS+"cutSceneScene/"
PEOPLE={"조장":("sergeant",False),"운전병":("driver",True)} # 그림, 오른쪽에 서나
def cutscene(path,uid,place,lines):
    s=S(uid); FULL=dict(anchors_preset=15,anchor_right="1.0",anchor_bottom="1.0",grow_horizontal=2,grow_vertical=2); n=len(lines)
    s.ext.insert(0,(CS+"cutSceneClass.gd","Script"))
    s.node(os.path.basename(path)[:-5],"Control",script=CS+"cutSceneClass.gd",paths=("textBox","leftImage","rightImage","BG","bakedCutScene"),layout_mode=3,**FULL,textBox=NP("textBoxClass"),leftImage=NP("leftImage"),rightImage=NP("rightImage"),BG=NP("BG"),bakedCutScene=ARR("lines/line%d"%(i+1) for i in range(n)))
    s.node("black","ColorRect",".",layout_mode=1,**FULL,mouse_filter=2,color="Color(0.03, 0.03, 0.03, 1)")
    pl=CS+"places/%s.png"%place; tex=dict(texture=s.e(pl)) if place and os.path.exists(pl) else {}
    s.node("BG","TextureRect",".",script=CS+"BG.gd",layout_mode=1,**FULL,mouse_filter=2,expand_mode=1,stretch_mode=6,**tex)
    for x in ("leftImage","rightImage"): s.node(x,parent=".",inst=CS+"cutSceneImageClass/cutSceneImageClass.tscn",layout_mode=1,mouse_filter=1)
    s.node("textBoxClass",parent=".",inst=CS+"textBoxClass/textBoxClass.tscn",layout_mode=1,offset_top="-150.0",mouse_filter=1)
    s.node("people","Node","."); who=[]
    for w,_ in lines:
        if w and w not in who:
            who.append(w); im=dict(image=s.e(CS+"people/%s.png"%PEOPLE[w][0])) if w in PEOPLE else {}
            s.node("person%d"%len(who),parent="people",inst=CS+"cutSceneCharracterClass/cutSceneCharacterClass.tscn",characterName=q(w),**im)
    s.node("lines","Node","."); shown=set()
    for i,(w,t) in enumerate(lines):
        show=w in PEOPLE and w not in shown; kw=dict(line=q(t)); ps=[]
        if w: ps.append("speaker"); kw["speaker"]=NP("../../people/person%d"%(who.index(w)+1))
        if show: ps.append("commands"); kw["commands"]=ARR(["show"]); shown.add(w)
        s.node("line%d"%(i+1),parent="lines",inst=CF+"cutSceneScene.tscn",paths=ps,**kw)
        if show: s.node("show",parent="lines/line%d"%(i+1),inst=CF+"cutSceneCommand.tscn",paths=("showingCharacter",),showingCharacter=NP("../../../people/person%d"%(who.index(w)+1)),side="true" if PEOPLE[w][1] else "false")
    s.save(path)
SCENES={"opening1":(U[16],"factory",[("보안실 직원","안에 여럿 있습니다. 기름을 빼내고 있어요."),("조장","곤봉이면 되겠지."),("운전병","총입니다! 무전도 안 터집니다!"),("조장","차 무전기로 지원을 불러. 여긴 내가 막는다.")]),
 "opening2":(U[17],"factory",[("운전병","권총 번호가 나왔습니다. 아프간에서 전사한 병사 것이랍니다."),("조장","죽은 사람 총이 왜 페르가나에 있나."),("운전병","붙잡힌 자가 윗선을 \\"대위\\"라고 불렀답니다."),("조장","은신처부터 간다.")]),
 "opening3":(U[18],"airfield",[("비행장 근무자","카불로 가는 수송기입니다. 어제 내렸는데, 급유 기록이 없습니다."),("조장","그래서 공장을 털었군."),("운전병","뒷문도 안 닫고 움직입니다!"),("조장","지원은 늦어. 밟아!")]),
 "ending":(U[19],"airfield",[("보고","Ил-76. 활주로 이탈, 앞바퀴 파손."),("보고","용의자 3명 제압. 주모자 포함."),("보고","압수. 군용 총기, 유조차 2대.")])}
for n,(u,pl,ls) in SCENES.items(): cutscene(CS+n+".tscn",u,pl,ls)
def play(s,trigger,name,after,**kw): # 트리거 밑에 컷씬 이벤트를 두고, 끝나면 after를 부름. 컷씬 씬도 스테이지에 붙임
    s.node("cutScene","Node",trigger,script=EV+"event_runCutScene.gd",paths=("whenEnded",),cutSceneStringName='&"%s"'%name,whenEnded=NP(after),**kw); s.node(name,parent=".",inst=CS+name+".tscn",visible="false",layout_mode=3,anchors_preset=15)
'''
a="# ==================== 임무 1\n"; assert s.count(a)==1; s=s.replace(a,helper.lstrip("\n")+a)
def r(a,c,n=1):
    global s; assert s.count(a)==n,(s.count(a),a[:90]); s=s.replace(a,c)
# 임무 1
r('s.trig("start","trigger_battleStarted.gd","events"); s.arr("start",["goal","radio","tutorial"]); s.ev("goal","start/events","event_setGoal.gd",text=q("지원이','s.trig("start","trigger_battleStarted.gd","cutScene"); play(s,"start","opening1","events"); s.arr("start/cutScene",["goal","radio","tutorial"]); s.ev("goal","start/cutScene/events","event_setGoal.gd",text=q("지원이')
r('s.ev("radio","start/events","event_radio.gd",text=q("무전이 안 터진다.','s.ev("radio","start/cutScene/events","event_radio.gd",text=q("무전이 안 터진다.')
r('s.tut("tutorial","start/events",[("조장을 누르세요"','s.tut("tutorial","start/cutScene/events",[("조장을 누르세요"')
# 임무 2
i=s.index('  s.trig("start","trigger_battleStarted.gd","events"); s.arr("start",["goal","radio"]+'); j=s.index('  s.node("grenade1","Node"'); blk=s[i:j]
blk=blk.replace('s.trig("start","trigger_battleStarted.gd","events"); s.arr("start",','s.trig("start","trigger_battleStarted.gd","cutScene"); play(s,"start","opening2","events"); s.arr("start/cutScene",').replace('"start/events"','"start/cutScene/events"'); s=s[:i]+blk+s[j:]
# 임무 3
i=s.index('    s.trig("start","trigger_battleStarted.gd","events"); s.arr("start",["goal","chase"])'); j=s.index('    s.trig("win","trigger_enemyEliminated.gd","end"); s.ev("end","win","event_endBattle.gd",stage=3'); k=s.index('\n',j); blk=s[i:j]
blk=blk.replace('s.trig("start","trigger_battleStarted.gd","events"); s.arr("start",["goal","chase"])','s.trig("start","trigger_battleStarted.gd","cutScene"); play(s,"start","opening3","events"); s.arr("start/cutScene",["goal","chase"])').replace('"start/events','"start/cutScene/events')
s=s[:i]+blk+'    s.trig("win","trigger_enemyEliminated.gd","cutScene"); play(s,"win","ending","end",endsBattle="true"); s.ev("end","win/cutScene","event_endBattle.gd",stage=3)'+s[k:]
# 대원
r('for n,who in zip((0,1,2,3,11,12),("sergeant","thugA","thugB","boss","driver","gunner")):','for n,who in zip((0,1,2,3,11,12,20),("sergeant","thugA","thugB","boss","driver","gunner","private")):')
r('"driver" if n=="patrol1" else "sergeant",l,c','{"patrol1":"driver","patrol3":"private"}.get(n,"sergeant"),l,c')
open(p,"w",encoding="utf-8",newline="\n").write(s)