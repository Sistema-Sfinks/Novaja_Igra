# 병력, 엄폐물, 스테이지 씬을 만든다. 씬의 글자 형식은 고도가 저장하는 것과 같다
import os,re,sys
R=sys.argv[1]+"/"; U=[l.strip() for l in open(sys.argv[2],encoding="utf-8")]; os.chdir(R)
def uidOf(p):
    if p.endswith(".tscn"): m=re.search(r'uid="(uid://\w+)"',open(p,encoding="utf-8").readline()); return m and m.group(1)
    q=p+(".uid" if p.endswith(".gd") else ".import")
    if not os.path.exists(q): return None
    m=re.search(r'uid://\w+',open(q,encoding="utf-8").read()); return m and m.group(0)
class S:
    def __init__(s,uid): s.uid=uid; s.ext=[]; s.body=[]
    def e(s,p):
        ids=[x[0] for x in s.ext]
        if p not in ids: s.ext.append((p,"PackedScene" if p.endswith(".tscn") else "Script" if p.endswith(".gd") else "Texture2D")); ids.append(p)
        return 'ExtResource("%d")'%(ids.index(p)+1)
    def node(s,name,typ=None,parent=None,inst=None,script=None,paths=(),index=None,**kw):
        h='[node name="%s"'%name+(' type="%s"'%typ if typ else '')+(' parent="%s"'%parent if parent is not None else '')+(' index="%d"'%index if index is not None else '')
        if paths: h+=' node_paths=PackedStringArray(%s)'%", ".join('"%s"'%x for x in paths)
        if inst: h+=' instance=%s'%s.e(inst)
        h+=']'; L=[h]
        if script: L.append('script = '+s.e(script))
        L+=['%s = %s'%(k,v) for k,v in kw.items()]; s.body.append("\n".join(L))
    def save(s,p,tail=""):
        o='[gd_scene format=3 uid="%s"]\n\n'%s.uid
        for i,(q,t) in enumerate(s.ext):
            u=uidOf(q); o+='[ext_resource type="%s"%s path="res://%s" id="%d"]\n'%(t,' uid="%s"'%u if u else "",q,i+1)
        open(p,"w",encoding="utf-8",newline="\n").write(o+"\n"+"\n\n".join(s.body)+"\n"+tail); print(p)
q=lambda t:'"%s"'%t.replace('"','\\"'); T=lambda x,y,z,yaw=0:{0:"Transform3D(1, 0, 0, 0, 1, 0, 0, 0, 1, %g, %g, %g)",-90:"Transform3D(0, 0, -1, 0, 1, 0, 1, 0, 0, %g, %g, %g)",90:"Transform3D(0, 0, 1, 0, 1, 0, -1, 0, 0, %g, %g, %g)",180:"Transform3D(-1, 0, 0, 0, 1, 0, 0, 0, -1, %g, %g, %g)"}[yaw]%(x,y,z)
NP=lambda p:'NodePath("%s")'%p; ARR=lambda ps:"["+", ".join(NP(p) for p in ps)+"]"
VC="battle/battleScenes/vojnikClass/"; CH=VC+"characters/"; CV="battle/battleScenes/coverClass/"; LY="battle/battleScenes/layerClass/"; EV="events/battleEventClass/"; TR="events/battleTriggerClass/"; ST="battle/battleScenes/tutorial/tutorialStepClass.gd"
# ---- 사람. 아직 없는 자세는 갱 A 것으로 때움
def pic(who,pose): p=CH+"%s_%s.png"%(who,pose); return p if os.path.exists(p) else CH+"thugA_%s.png"%pose
for n,who in enumerate(("sergeant","thugA","thugB","boss")):
    s=S(U[n]); s.node(who,inst=VC+"vojnikClass.tscn",**{k:s.e(pic(who,v)) for k,v in (("idleback","back_idle"),("idlefront","front_idle"),("shotback","back_shot"),("shotfront","front_shot"))})
    for i,(k,v) in enumerate((("back","back_idle"),("front","front_idle"))): s.node(k,parent="visualizer",index=i,offset="Vector2(0, 356)",pixel_size="0.011",texture=s.e(pic(who,v)))
    s.save(CH+who+".tscn",'\n[editable path="visualizer"]\n')
# ---- 엄폐물
for n,c in enumerate(("drumA","drumB","pipe")):
    s=S(U[4+n]); s.node(c,inst=CV+"coverClass.tscn")
    for i,k in enumerate(("spriteBack","spriteFront")): s.node(k,parent="visualCoverClass",index=i,offset="Vector2(0, 244)",pixel_size="0.011",texture=s.e(CV+"factory/%s.png"%c))
    s.save(CV+"factory/"+c+".tscn",'\n[editable path="visualCoverClass"]\n')
class Stage(S):
    def begin(s,name): s.node(name,"Node",script="battle/battleClass/battleClass.gd"); s.node("bg","ColorRect",".",anchors_preset=15,anchor_right="1.0",anchor_bottom="1.0",grow_horizontal=2,grow_vertical=2,mouse_filter=2,color="Color(0.05, 0.05, 0.045, 1)")
    def corridor(s,entrance,exit): s.node("corridor",parent=".",inst="battle/battleScenes/corridorClass/corridorClass.tscn",paths=("entrance","enemyExit"),unique_name_in_owner="true",entrance=NP(entrance),enemyExit=NP(exit))
    def layer(s,name,pos,joins,covers,yaw=0,wall={}): 
        s.node(name,parent="corridor",inst=LY+"layerClass.tscn",paths=("junctions",),transform=T(*pos,yaw),junctions=ARR("../"+j for j in joins))
        for i,(c,x) in enumerate(covers): s.node("cover%d"%(i+1),parent="corridor/"+name,inst=CV+"factory/%s.tscn"%c,transform=T(x,-5.4,0))
        s.node("wall",parent="corridor/"+name,inst=LY+"wallClass.tscn",**wall)
    def side(s,name,foe,label): s.node(name,parent=".",inst="battle/battleScenes/factionClass/factionClass.tscn",paths=("hostile",),factionName=q(label),hostile=ARR(["../"+foe]))
    def man(s,name,side,who,layer,cover,**kw): s.node(name,parent=side,inst=CH+who+".tscn",paths=("cover",),cover=NP("../../corridor/%s/cover%d"%(layer,cover)),**kw)
    def trig(s,name,script,event,**kw): s.node(name,"Node",".",script=TR+script,paths=("event",),event=NP(event),**kw)
    def arr(s,trigger,names): s.node("events","Node",trigger,script=EV+"event_battleEventArray.gd",paths=("events",),events=ARR(names))
    def ev(s,name,parent,script,**kw): s.node(name,"Node",parent,script=EV+script,**kw)
    def tut(s,name,parent,steps): # steps: (글, 밝힐 곳, 대상, 조건)
        s.node(name,"Node",parent,script=EV+"event_showTutorial.gd",paths=("step",),step=NP("step1")); up=parent+"/"+name; depth=up.count("/")+1
        for i,(t,sp,tg,g,*sec) in enumerate(steps): # 다섯째 값이 있으면 화면을 안 막고 그만큼(초) 떠 있음
            kw=dict(text=q(t)); p=[]
            if sec: kw['passive']='true'; kw['seconds']='%.1f'%sec[0]
            if sp: kw["spot"]=sp
            if tg: kw["target"]=NP("../"*(depth+1)+tg); p.append("target")
            if g: kw["goal"]=g
            if i<len(steps)-1: kw["next"]=NP("../step%d"%(i+2)); p.append("next")
            s.node("step%d"%(i+1),"Node",up,script=ST,paths=p,**kw)
NONE,VOJNIK,COVER,MAP,GAUGE,ENDKEY,CAMERA,COUNTS,THROWER,GRENADE,AMBUSHER,BTRKEY=range(12); CLICK,SELECT,SHOOT,MOVE,ENDTURN,LOOK=range(6); SHOOTER,RUNNER,GUNNER,GRENADIER=range(4)
# ==================== 임무 1
s=Stage(U[7]); s.begin("stage1"); s.corridor("cell4","cell0"); kinds=["drumA","pipe","drumB"]
C=[[("drumA",-5),("pipe",0),("drumB",5)],[("pipe",-5),("drumB",0),("drumA",5)],[("drumB",-5),("drumA",0),("pipe",5)],[("drumA",-5),("pipe",0),("drumB",5)],[("pipe",-5),("drumB",0),("drumA",5)],[("drumB",-5),("drumA",0),("pipe",5)]]
for i in range(6): s.layer("cell%d"%i,(0,0,-10*(5-i)),["cell%d"%j for j in (i-1,i+1) if 0<=j<6],C[i],wall=dict(closed="true",door="true") if i==0 else {})
s.node("backWall",parent=".",inst=LY+"wallClass.tscn",transform=T(0,0,10,180),closed="true")
s.side("factionRegular","factionRebel","Regular"); s.man("sergeant","factionRegular","sergeant","cell4",1,maxHp=5,fireRange=3)
s.side("factionRebel","factionRegular","Rebel")
for n,who,turn,role,cv in (("runner1","thugB",1,RUNNER,3),("shooter1","thugA",1,SHOOTER,1),("shooter2","thugA",2,SHOOTER,2),("runner2","boss",3,RUNNER,3),("shooter3","thugB",4,SHOOTER,1),("shooter4","thugA",4,SHOOTER,2)): s.man(n,"factionRebel",who,"cell2",cv,**dict(([("role",role)] if role else [])+([("spawnTurn",turn)] if turn!=1 else [])))
s.trig("start","trigger_battleStarted.gd","events"); s.arr("start",["goal","radio","tutorial"]); s.ev("goal","start/events","event_setGoal.gd",text=q("지원이 올 때까지 여섯 차례 버티기")); s.ev("radio","start/events","event_radio.gd",text=q("무전이 안 터진다. 혼자 막아야 한다."),seconds="6.0")
s.tut("tutorial","start/events",[("조장을 누르세요",VOJNIK,"factionRegular/sergeant",SELECT),("등 돌린 적이 달아납니다. 쏘세요!",VOJNIK,"factionRebel/runner1",SHOOT),("차례 넘기기",ENDKEY,None,ENDTURN)])
s.trig("turn2","trigger_turnPassed.gd","tutorial",turns=1); s.tut("tutorial","turn2",[("겨눈 적은 곧 쏩니다. 먼저 쏘세요!",VOJNIK,"factionRebel/shooter1",SHOOT,9)])
s.trig("turn3","trigger_turnPassed.gd","tutorial",turns=2); s.tut("tutorial","turn3",[("흰 칸이 많을수록 덜 맞습니다",GAUGE,"factionRegular/sergeant",CLICK,6)])
s.trig("turn4","trigger_turnPassed.gd","tutorial",turns=3); s.tut("tutorial","turn4",[("눌러서 둘러보세요",MAP,"corridor/cell2",LOOK,7)])
s.trig("coverLow","trigger_coverLow.gd","tutorial"); s.tut("tutorial","coverLow",[("엄폐가 무너집니다. 옮기세요!",GAUGE,"factionRegular/sergeant",MOVE,9)])
s.trig("winTurns","trigger_turnPassed.gd","end",turns=6); s.ev("end","winTurns","event_endBattle.gd"); s.trig("winAll","trigger_enemyEliminated.gd","end"); s.ev("end","winAll","event_endBattle.gd")
s.trig("loseDead","trigger_friendlyEliminated.gd","end"); s.ev("end","loseDead","event_endBattle.gd",won="false",reason=q("조장이 쓰러졌습니다.")); s.trig("loseEscaped","trigger_escaped.gd","end"); s.ev("end","loseEscaped","event_endBattle.gd",won="false",reason=q("용의자 둘이 모두 달아났습니다."))
s.save("battle/battleClass/stage1.tscn")
# ==================== 갈래 시험장: 측면 공격, 자동소총, BTR
s=Stage(U[8]); s.begin("testBranch"); s.corridor("cell2","cell0")
for i in range(4): s.layer("cell%d"%i,(0,0,-10*(3-i)),[x for x in ("cell%d"%(i-1) if i else "","cell%d"%(i+1) if i<3 else "","side1" if i==1 else "") if x],C[i],wall=dict(([("closed","true")] if i==0 else [])+([("right","null")] if i==1 else [])))
s.layer("side1",(14.6,0,-20),["cell1","side2"],[("pipe",-5),("drumA",5)],-90); s.layer("side2",(24.6,0,-20),["side1"],[("drumB",-5),("pipe",5)],-90,dict(closed="true")); s.node("backWall",parent=".",inst=LY+"wallClass.tscn",transform=T(0,0,10,180),closed="true")
s.side("factionRegular","factionRebel","Regular"); s.man("vojnik1","factionRegular","sergeant","cell2",1,maxHp=5,fireRange=3); s.man("vojnik2","factionRegular","sergeant","side1",1,maxHp=5,fireRange=3)
s.side("factionRebel","factionRegular","Rebel"); s.man("target","factionRebel","thugA","cell1",2,maxHp=6); s.man("guard","factionRebel","thugB","cell0",1); s.man("gunner","factionRebel","boss","side2",1,role=GUNNER,spawnTurn=0,maxHp=3)
s.trig("start","trigger_battleStarted.gd","events"); s.arr("start",["goal","support"]); s.ev("goal","start/events","event_setGoal.gd",text=q("측면 시험장. 갈래에서 쏘면 두 배.")); s.ev("support","start/events","event_enableSupport.gd")
s.trig("deep","trigger_turnPassed.gd","events",turns=2); s.arr("deep",["spawn","radio"]); s.node("spawn","Node","deep/events",script=EV+"event_spawnVojnik.gd",paths=("vojniks",),vojniks=ARR(["../../../factionRebel/gunner"])); s.ev("radio","deep/events","event_radio.gd",text=q("자동소총이다! 엄폐해!"))
s.trig("win","trigger_enemyEliminated.gd","end"); s.ev("end","win","event_endBattle.gd",stage=0,showWhenWon="true"); s.trig("lose","trigger_friendlyEliminated.gd","end"); s.ev("end","lose","event_endBattle.gd",won="false",reason=q("모두 쓰러졌습니다."))
s.save("battle/battleClass/testBranch.tscn")

# ==================== 임무 2. 위에서 보면 甘: 세로 통로 둘을 가로 통로 셋이 잇고, 맨 위 가로는 양쪽으로 튀어나옴
def mission2(path,FOES,limits,uid,AMB,hp=5):
  s=Stage(uid); s.begin("stage2"); s.corridor("L3","L0"); X=14.6; Z={3:0,2:-20,1:-40,0:-50}
  K=[[("drumA",-5),("pipe",0),("drumB",5)],[("pipe",-5),("drumB",0),("drumA",5)],[("drumB",-5),("drumA",0),("pipe",5)]]
  for side,sx in (("L",-1),("R",1)):
      for r_ in (3,2,1,0):
          joins=[side+str(r_+1)]*(r_<3)+[side+str(r_-1)]*(r_>0)+(["M%d"%r_] if r_>0 else [])+(["E"+side] if r_==1 else [])
          w={}; inner="right" if side=="L" else "left"; outer="left" if side=="L" else "right"
          if r_>0: w[inner]="null"
          if r_==1: w[outer]="null"
          if r_==0: w.update(closed="true",door="true")
          s.layer(side+str(r_),(sx*X,0,Z[r_]),joins,K[(r_+(sx>0))%3],0,w)
  for r_ in (3,2,1): s.layer("M%d"%r_,(0,0,Z[r_]),["L%d"%r_,"R%d"%r_],[("pipe",-4.5),("drumA",4.5)],-90)
  s.layer("EL",(-2*X,0,Z[1]),["L1"],[("drumB",-4.5),("pipe",4.5)],90,dict(closed="true")); s.layer("ER",(2*X,0,Z[1]),["R1"],[("pipe",-4.5),("drumB",4.5)],-90,dict(closed="true"))
  for sx,n in ((-1,"L"),(1,"R")):
      for z in (-10,-30): s.node("wall%s%d"%(n,-z),parent=".",inst=LY+"wallClass.tscn",transform=T(sx*X,0,z))
      s.node("back"+n,parent=".",inst=LY+"wallClass.tscn",transform=T(sx*X,0,10,180),closed="true")
  s.side("factionRegular","factionRebel","Regular")
  for n,(l,c,rng) in {"sergeant":("L3",1,3),"patrol1":("L3",3,2),"patrol2":("R3",1,2),"patrol3":("R3",3,2)}.items(): s.man(n,"factionRegular","sergeant",l,c,maxHp=hp,fireRange=rng)
  s.side("factionRebel","factionRegular","Rebel"); s.body[-1]+="\nshootLimits = Array[int](%s)"%limits
  for n,who,l,c,turn,role,kw in FOES: s.man(n,"factionRebel",who,l,c,**dict(([("role",role)] if role else [])+([("spawnTurn",turn)] if turn!=1 else [])+list(kw.items())))
  def ambush(s,name,parent,who,victims,blockers): 
      d="../"*(parent.count("/")+2); s.node(name,"Node",parent,script=EV+"event_ambush.gd",paths=("ambusher","victims","blockers"),ambusher=NP(d+"factionRebel/"+who),victims=ARR(d+"corridor/"+x for x in victims),blockers=ARR(d+"corridor/"+x for x in blockers))
  s.trig("start","trigger_battleStarted.gd","events"); s.arr("start",["goal","radio"]+["ambush%d"%(i+1) for i,a in enumerate(AMB) if a[3]==0]+["tutorial"]); s.ev("goal","start/events","event_setGoal.gd",text=q("은신처 제압")); s.ev("radio","start/events","event_radio.gd",text=q("두 조로 나눠 들어간다."),seconds="6.0")
  for i,(who,vic,blk,after) in enumerate(AMB): # after: 이 턴이 지나야 숨어 듦. 0이면 처음부터
    if after==0: ambush(s,"ambush%d"%(i+1),"start/events",who,vic,blk)
    else: s.trig("late%d"%(i+1),"trigger_turnPassed.gd","ambush",turns=after); ambush(s,"ambush","late%d"%(i+1),who,vic,blk)
  s.tut("tutorial","start/events",[("양쪽 통로로 나눠 올라가세요",MAP,"corridor/L2",CLICK,7)])
  s.trig("ambushed","trigger_ambushed.gd","tutorial"); s.tut("tutorial","ambushed",[("측면을 맞으면 피해 두 배!",AMBUSHER,None,CLICK),("양쪽을 함께 지키면 기습을 막습니다",MAP,"corridor/M1",CLICK)])
  s.trig("throwing","trigger_enemyPlan.gd","tutorial"); s.tut("tutorial","throwing",[("수류탄! 던지기 전에 쏘세요",THROWER,None,CLICK)])
  s.trig("landed","trigger_grenadeNear.gd","tutorial"); s.tut("tutorial","landed",[("곧 터집니다! 다른 칸으로 피하세요",GRENADE,None,CLICK)])
  s.trig("support","trigger_turnPassed.gd","events",turns=5); s.arr("support",["enable","radio","tutorial"]); s.ev("enable","support/events","event_enableSupport.gd"); s.ev("radio","support/events","event_radio.gd",text=q("내무군이다. BTR이 도착했다!"),seconds="6.0"); s.tut("tutorial","support/events",[("BTR로 한 칸을 쓸어버리세요",BTRKEY,None,CLICK,8)])
  s.trig("win","trigger_enemyEliminated.gd","end"); s.ev("end","win","event_endBattle.gd",stage=2); s.trig("lose","trigger_alliesLeft.gd","end"); s.ev("end","lose","event_endBattle.gd",won="false",reason=q("조가 무너졌습니다."))
  s.save(path)

FOESA=[("front1","thugA","L1",2,1,SHOOTER,{}),("front2","thugB","R1",2,1,SHOOTER,{}),("ambusher","thugA","M2",1,0,SHOOTER,{}),("grenadier","thugA","L0",3,3,GRENADIER,{}),("guard","thugB","R0",2,3,SHOOTER,{}),("gunner","thugA","M1",2,0,GUNNER,dict(holds='true',maxHp=3)),("boss","boss","ER",1,5,SHOOTER,dict(maxHp=4)),("late1","thugB","L0",1,5,SHOOTER,{}),("late2","thugA","R0",3,5,SHOOTER,{}),("front3","thugB","L1",1,1,SHOOTER,{}),("front4","thugA","R1",3,1,SHOOTER,{}),("late3","thugA","L0",3,6,SHOOTER,{}),("late4","thugB","R0",1,6,SHOOTER,{})]
FOESB=[("front1","thugA","L1",2,1,SHOOTER,{}),("front2","thugB","R1",2,1,SHOOTER,{}),("ambusher","thugA","M2",1,0,SHOOTER,{}),("grenadier","thugA","L0",3,3,GRENADIER,{}),("guard","thugB","R0",2,3,SHOOTER,{}),("gunner","thugA","M1",2,0,GUNNER,dict(holds='true',maxHp=3)),("boss","boss","ER",1,5,SHOOTER,dict(maxHp=4)),("late1","thugB","L0",1,5,SHOOTER,{}),("late2","thugA","R0",3,5,SHOOTER,{}),("front3","thugB","L1",1,1,SHOOTER,{}),("front4","thugA","R1",3,1,SHOOTER,{}),("late3","thugA","L0",3,6,SHOOTER,{}),("late4","thugB","R0",1,6,SHOOTER,{}),("grenadier2","thugB","R0",3,4,GRENADIER,{}),("gunner2","thugB","EL",1,4,GUNNER,dict(maxHp=3))]
W=lambda n,w,l,c,t,ro=0,kw={}:(n,w,l,c,t,ro,kw)
AM12=[("ambusher",["L2","R2"],[],0),("gunner",["L1","R1"],["L1","R1"],0)]
BACK=[W("back1","thugB","L3",2,0),W("back2","thugA","R3",2,0)]; SIDE=[W("sideL","thugB","EL",1,0,GUNNER,dict(holds="true"))]
AMD=AM12+[("back1",["L2","L1"],["L3"],4),("back2",["R2","R1"],["R3"],5)]; AME=AMD+[("sideL",["L1"],["EL"],0)]
V={"D":(FOESA+BACK,[2,3,3,4,4,4],AMD),"E":(FOESA+BACK+SIDE,[2,3,3,4,4,4],AME),"F":(FOESB[:-1]+BACK+SIDE,[3,4,5,5,5,5],AME)}
if len(sys.argv)>3:
  for k,(f,l,a) in V.items(): mission2("zz_s2%s.tscn"%k,f,l,U[10],a)
else: f,l,a=V["E"]; mission2("battle/battleClass/stage2.tscn",f,l,U[9],a)
