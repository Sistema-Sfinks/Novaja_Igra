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
def pic(who,pose): # 없으면 자기의 다른 자세로, 그것도 없으면 같은 편의 것으로
    other=pose.replace("idle","shot") if "idle" in pose else pose.replace("shot","idle")
    for w,p_ in ((who,pose),(who,other),("sergeant" if who in ("driver","corporal","private") else "thugA",pose)):
        if os.path.exists(CH+"%s_%s.png"%(w,p_)): return CH+"%s_%s.png"%(w,p_)
def extra(s,who): # 있을 때만 넣는 자세
    return {k:s.e(CH+"%s_%s.png"%(who,v)) for k,v in (("fallfront","front_fall"),("throwfront","front_throw"),("sideidle","side_idle"),("sideshot","side_shot")) if os.path.exists(CH+"%s_%s.png"%(who,v))}
for n,who in zip((0,1,2,3,11,12,20,23,24,34),("sergeant","thugA","thugB","boss","driver","gunner","private","capture","troop","airman")):
    s=S(U[n]); s.node(who,inst=VC+"vojnikClass.tscn",**{k:s.e(pic(who,v)) for k,v in (("idleback","back_idle"),("idlefront","front_idle"),("shotback","back_shot"),("shotfront","front_shot"))},**extra(s,who))
    for i,(k,v) in enumerate((("back","back_idle"),("front","front_idle"))): s.node(k,parent="visualizer",index=i,offset="Vector2(0, 356)",pixel_size="0.011",texture=s.e(pic(who,v)))
    s.save(CH+who+".tscn",'\n[editable path="visualizer"]\n')
# ---- 엄폐물
for n,c in enumerate(("drumA","drumB","pipe")):
    s=S(U[4+n]); s.node(c,inst=CV+"coverClass.tscn")
    for i,k in enumerate(("spriteBack","spriteFront")): s.node(k,parent="visualCoverClass",index=i,offset="Vector2(0, 244)",pixel_size="0.011",texture=s.e(CV+"factory/%s.png"%c))
    s.save(CV+"factory/"+c+".tscn",'\n[editable path="visualCoverClass"]\n')
for n,sc,u in (("jeep","jeepCoverClass.gd",U[32]),("seat","seatClass.gd",U[33])): # 순찰차 한 칸과 차 안의 자리
    s=S(u); s.node(n,inst=CV+"coverClass.tscn",script=CV+sc)
    for i,k in enumerate(("spriteBack","spriteFront")): s.node(k,parent="visualCoverClass",index=i,offset="Vector2(0, 118)",pixel_size="0.019",alpha_cut="2",render_priority="1",texture=s.e("battle/battleScenes/chase/jeep.png"))
    s.save(CV+"jeep/"+n+".tscn",'\n[editable path="visualCoverClass"]\n')
# ---- 은신처 벽. 공장 벽과 크기가 같고 그림만 다름
HW=LY+"hideout/hideoutWall.tscn"; s=S(U[13]); s.node("hideoutWall",inst=LY+"wallClass.tscn",**{k:s.e(LY+"hideout/%s.png"%v) for k,v in (("left","wall"),("right","wall"),("ground","floor"),("frame","frame"))}); s.save(HW); HWIN=LY+"hideout/window.png"
class Stage(S):
    wall=LY+"wallClass.tscn"
    def begin(s,name): s.node(name,"Node",script="battle/battleClass/battleClass.gd"); s.node("bg","ColorRect",".",anchors_preset=15,anchor_right="1.0",anchor_bottom="1.0",grow_horizontal=2,grow_vertical=2,mouse_filter=2,color="Color(0.05, 0.05, 0.045, 1)")
    def corridor(s,entrance,exit): s.node("corridor",parent=".",inst="battle/battleScenes/corridorClass/corridorClass.tscn",paths=("entrance","enemyExit"),unique_name_in_owner="true",entrance=NP(entrance),enemyExit=NP(exit))
    def layer(s,name,pos,joins,covers,yaw=0,wall={}): 
        s.node(name,parent="corridor",inst=LY+"layerClass.tscn",paths=("junctions",),transform=T(*pos,yaw),junctions=ARR("../"+j for j in joins))
        for i,(c,x,*z) in enumerate(covers): s.node("cover%d"%(i+1),parent="corridor/"+name,inst=CV+"factory/%s.tscn"%c,transform=T(x,-5.4,z[0] if z else 0))
        s.node("wall",parent="corridor/"+name,inst=s.wall,**wall)
    def side(s,name,foe,label): s.node(name,parent=".",inst="battle/battleScenes/factionClass/factionClass.tscn",paths=("hostile",),factionName=q(label),hostile=ARR(["../"+foe]))
    def man(s,name,side,who,layer,cover,**kw): s.node(name,parent=side,inst=CH+who+".tscn",paths=("cover",),cover=NP("../../corridor/%s/cover%d"%(layer,cover)),**kw)
    def trig(s,name,script,event,**kw): s.node(name,"Node",".",script=TR+script,paths=("event",),event=NP(event),**kw)
    def arr(s,trigger,names): s.node("events","Node",trigger,script=EV+"event_battleEventArray.gd",paths=("events",),events=ARR(names))
    def ev(s,name,parent,script,**kw): s.node(name,"Node",parent,script=EV+script,**kw)
    def tut(s,name,parent,steps): # steps: (글, 밝힐 곳, 대상, 할 일[, 화면을 안 막고 떠 있을 초])
        s.node(name,"Node",parent,script=EV+"event_showTutorial.gd",paths=("step",),step=NP("step1")); s.steps(parent+"/"+name,"step",steps)
    def steps(s,up,pre,steps):
        depth=up.count("/")+1
        for i,(t,sp,tg,g,*sec) in enumerate(steps):
            kw=dict(text=q(t)); p=[]
            if sec: kw["passive"]="true"; kw["seconds"]="%.1f"%sec[0]
            if sp: kw["spot"]=sp
            if tg: kw["target"]=NP("../"*(depth+1)+tg); p.append("target")
            if g: kw["goal"]=g
            if i<len(steps)-1: kw["next"]=NP("../%s%d"%(pre,i+2)); p.append("next")
            s.node("%s%d"%(pre,i+1),"Node",up,script=ST,paths=p,**kw)
NONE,VOJNIK,COVER,MAP,GAUGE,ENDKEY,CAMERA,COUNTS,THROWER,GRENADE,AMBUSHER,BTRKEY,ALLYWHO,ENDANGERED,SAFE,DROPPED,CROWD=range(17); CLICK,SELECT,SHOOT,MOVE,ENDTURN,LOOK,FLIP,CALL,STRIKE,TURN=range(10); SHOOTER,RUNNER,GUNNER,GRENADIER=range(4)
# ==================== 컷씬. 틀은 사용자가 만든 cutSceneClass 그대로. lines: (말하는 사람, 말), 사람이 None이면 글만
CS="cutScene/"; CF=CS+"cutSceneScene/"
PEOPLE={"조장":("sergeant",False),"운전병":("driver",True),"보안실 직원":("guard",True),"비행장 근무자":("clerk",True),"체포조":("capture",True),"내무군":("troop",True),"붙잡힌 자":("suspect",True)} # 그림, 오른쪽에 서나
def cutscene(path,uid,place,lines):
    s=S(uid); FULL=dict(anchors_preset=15,anchor_right="1.0",anchor_bottom="1.0",grow_horizontal=2,grow_vertical=2); n=len(lines)
    s.ext.insert(0,(CS+"cutSceneClass.gd","Script"))
    s.node(os.path.basename(path)[:-5],"Control",script=CS+"cutSceneClass.gd",paths=("textBox","leftImage","rightImage","BG","bakedCutScene"),layout_mode=3,**FULL,textBox=NP("textBoxClass"),leftImage=NP("leftImage"),rightImage=NP("rightImage"),BG=NP("BG"),bakedCutScene=ARR("lines/line%d"%(i+1) for i in range(n)))
    s.node("black","ColorRect",".",layout_mode=1,**FULL,mouse_filter=2,color="Color(0.03, 0.03, 0.03, 1)")
    pl=CS+"places/%s.png"%place; tex=dict(texture=s.e(pl)) if place and os.path.exists(pl) else {}
    s.node("BG","TextureRect",".",script=CS+"BG.gd",layout_mode=1,**FULL,mouse_filter=2,expand_mode=1,stretch_mode=6,**tex)
    for x in ("leftImage","rightImage"): s.node(x,parent=".",inst=CS+"cutSceneImageClass/cutSceneImageClass.tscn",layout_mode=1,mouse_filter=1)
    s.node("textBoxClass",parent=".",inst=CS+"textBoxClass/textBoxClass.tscn",layout_mode=1,offset_top="-168.0",mouse_filter=1)
    s.node("people","Node","."); who=[]
    for w,*_ in lines:
        if w and w not in who:
            who.append(w); im=dict(image=s.e(CS+"people/%s.png"%PEOPLE[w][0])) if w in PEOPLE else {}
            s.node("person%d"%len(who),parent="people",inst=CS+"cutSceneCharracterClass/cutSceneCharacterClass.tscn",characterName=q(w),**im)
    s.node("lines","Node","."); shown={}
    for i,(w,t,*bg) in enumerate(lines): # bg: 이 줄부터 바뀌는 배경
        show=w in PEOPLE and shown.get(PEOPLE[w][1])!=w; kw=dict(line=q(t)); ps=[]
        if w: ps.append("speaker"); kw["speaker"]=NP("../../people/person%d"%(who.index(w)+1))
        if show or bg: ps.append("commands"); kw["commands"]=ARR(["show"] if w else ["show","show2"])
        s.node("line%d"%(i+1),parent="lines",inst=CF+"cutSceneScene.tscn",paths=ps,**kw)
        if bg and not w: # 말하는 사람 없이 배경만 바뀜. 서 있던 두 사람은 물러남
            s.node("show",parent="lines/line%d"%(i+1),inst=CF+"cutSceneCommand.tscn",side="false",BG=s.e(CS+"places/%s.png"%bg[0])); s.node("show2",parent="lines/line%d"%(i+1),inst=CF+"cutSceneCommand.tscn",side="true"); shown.clear()
        elif show or bg:
            if show: shown[PEOPLE[w][1]]=w
            k2=dict(showingCharacter=NP("../../../people/person%d"%(who.index(w)+1)),side="true" if PEOPLE[w][1] else "false"); k2.update(dict(BG=s.e(CS+"places/%s.png"%bg[0])) if bg else {})
            s.node("show",parent="lines/line%d"%(i+1),inst=CF+"cutSceneCommand.tscn",paths=("showingCharacter",),**k2)
    s.save(path)
Z,D,G,C,V,K,X="조장","운전병","보안실 직원","체포조","내무군","비행장 근무자","붙잡힌 자"
SCENES={"opening1":(U[16],"gate",[(None,"1986년 여름, 밤. 페르가나 정유공장.\n23시 40분 신고 접수. 순찰경비대 2인 1조 출동."),(G,"전화한 사람이 접니다. 놈들이 안에서 기름을 빼내고 있습니다."),(Z,"몇 명입니까?"),(G,"예닐곱은 됩니다. 유조차까지 끌고 왔습니다."),(Z,"무기는?"),(G,"못 봤습니다. 인부들한테도 손은 안 댔습니다.\n가만히 있으라고만 했답니다."),(D,"지원을 부를까요?"),(Z,"기름 도둑이야. 곤봉이면 된다."),
  (Z,"밀리치야다! 손 들어!","factory"),(D,"권총입니다! 한둘이 아닙니다!"),(Z,"엄폐해! 무전은?"),(D,"비올라(무전기)가 안 터집니다. 건물 안이라서."),(Z,"차에 달린 무전기로 본부를 불러. 여긴 내가 막는다."),(D,"혼자서 말입니까?"),(Z,"뛰어!")]),
 "ending1":(U[21],"fuelYard",[(None,"내무국 체포조가 도착해 공장을 정리했다."),(C,"안쪽은 끝났다. 몇은 잡았고,\n우두머리와 나머지는 뒷담을 넘었다."),(Z,"우두머리가 있었습니까?"),(C,"손짓 하나에 전부 물러나더군. 좀도둑이 아니야."),(D,"유조차 두 대를 두고 갔습니다.\n집단농장에서 도난 신고된 그 차입니다."),(Z,"두 대면 얼마나 들어가지?"),(D,"8천 리터가 넘습니다."),(Z,"트랙터에 넣을 양은 아니군."),(D,"권총도 한 정 떨어져 있습니다. 마카로프입니다."),(Z,"총번이 살아 있어. 조회부터 넣어.")]),
 "opening2":(U[17],"interrogation",[(None,"며칠 뒤. 페르가나 내무국."),(Z,"누가 시켰나."),(X,"모릅니다. 대장이 모이라면 모이는 겁니다."),(Z,"그 대장은 누구 말을 듣지?"),(X,"전화하는 걸 한 번 들었습니다.\n대위라고 불렀습니다."),(D,"권총 총번 조회가 나왔습니다.\n아프간에서 전사한 병사 것이랍니다."),(Z,"죽은 사람 총이 왜 페르가나에 있나."),(D,"군에서는 전투 중 분실로 처리했답니다."),(Z,"동네 사람들은?"),(D,"입을 안 엽니다.\n윗사람이 다 외지인으로 바뀐 뒤로는 저한테도 그럽니다."),(Z,"상부에서도 비협조를 느끼는 모양이야.\n탐문은 그만두고 현지 갱을 치라는 명령이 내려왔어."),(D,"어디부터 칩니까?"),(Z,"구시가지. 대장이 모이라고 한 집이다."),
  (None,"페르가나 구시가지.","oldTown"),(D,"안에서 두 갈래로 갈라졌다가 다시 이어집니다."),(Z,"둘씩 나눠 들어간다. 옆을 비우지 마.")]),
 "middle1":(U[27],"hideout",[(D,"수류탄에 자동소총입니다. 저희 것보다 좋습니다."),(Z,"동네 갱이 들 물건이 아니야."),(C,"늦었군. 자동소총 두 정이다. 앞은 우리가 서지."),(Z,"잔당이 안채로 물러났습니다. 열은 넘습니다."),(C,"창가는 장갑차에 맡기고 안쪽을 친다.")]),
 "middle2":(U[28],"hideout",[(D,"뒤채에서 상자를 나르고 있습니다. 통로가 셋입니다."),(Z,"빼돌리기 전에 막아야 해."),(V,"내무군 보병입니다. 뒷길로 돌아 들어가겠습니다.\n조금만 버텨 주십시오."),(Z,"그 전에 들어간다. 상자가 나가면 끝이야.")]),
 "ending2":(U[22],"arsenal",[(None,"구시가지 은신처. 상황 종료."),(D,"상자가 전부 군용입니다.\n소총, 수류탄, 탄약까지 있습니다."),(Z,"총번은?"),(D,"지우지도 않았습니다. 군 창고에서 그대로 나온 겁니다."),(V,"우두머리가 없습니다.\n차 한 대가 공군 비행장 쪽으로 빠졌답니다."),(Z,"비행장?"),(D,"산길로 가면 따라잡습니다. 제가 아는 길입니다."),(Z,"순찰차로 먼저 간다. 본대는 뒤따라오라고 해."),(V,"저도 타겠습니다. 총이 하나는 더 있어야 합니다.")]),
 "opening3":(U[18],"mountain",[(None,"새벽. 비행장으로 가는 산길."),(D,"8천 리터 말입니다. 비행기 기름이었습니다."),(Z,"그걸로 어디까지 가지?"),(D,"국경까지 300킬로가 안 됩니다. 넘고도 남습니다."),(V,"본대를 부를 수 있습니까?"),(D,"차 무전기로는 여기서 안 닿습니다."),
  (None,"페르가나 비행장.","fence"),(K,"카불로 가는 수송기입니다. 어제 내렸는데,\n급유 기록이 없습니다."),(Z,"누가 세웠습니까?"),(K,"대위 한 사람입니다. 서류는 맞았습니다."),(D,"우리를 봤습니다! 뒷문도 안 닫고 움직입니다!","airfield"),(Z,"본대를 기다리면 늦어. 밟아!")]),
 "board":(U[31],"airfield",[(D,"뒷문까지 붙었습니다! 더는 못 버팁니다!"),(V,"엄호하겠습니다. 올라가십시오!"),(Z,"차를 떼지 마. 금방 끝낸다.")]),
 "ending":(U[19],"wreck",[(None,"수송기는 활주로를 벗어나 멈췄다."),(D,"중사님! 다친 데는 없습니까?"),(Z,"없어. 안에 있던 자는?"),(V,"신분증이 진짜입니다. 현역 대위입니다."),(Z,"어디로 가려던 거지?"),(D,"지도에 카슈가르까지 선이 그어져 있습니다. 중국입니다."),(Z,"전사자 권총은?"),(V,"분실로 처리한 서류에 서명한 사람이\n저 대위랍니다."),(Z,"그대로 적어."),
  (None,"보고:\nИл-76, 활주로 이탈. 앞바퀴 파손.\n용의자 3명 제압. 주모자 포함.\n군용 총기, 유조차 2대 압수.","black"),(None,"사건은 군 검찰로 이관되었다."),(None,"재판은 공개되지 않았다.")])}
for n,(u,pl,ls) in SCENES.items(): cutscene(CS+n+".tscn",u,pl,ls)
def play(s,trigger,name,after,add=True,**kw): # 트리거 밑에 컷씬 이벤트를 두고, 끝나면 after를 부름. 컷씬 씬도 스테이지에 붙임
    s.node("cutScene","Node",trigger,script=EV+"event_runCutScene.gd",paths=("whenEnded",),cutSceneStringName='&"%s"'%name,whenEnded=NP(after),**kw)
    if add: s.node(name,parent=".",inst=CS+name+".tscn",visible="false",layout_mode=3,anchors_preset=15)
# ==================== 임무 1
s=Stage(U[7]); s.begin("stage1"); s.corridor("cell4","cell0"); kinds=["drumA","pipe","drumB"]
C=[[("drumA",-5),("pipe",0),("drumB",5)],[("pipe",-5),("drumB",0),("drumA",5)],[("drumB",-5),("drumA",0),("pipe",5)],[("drumA",-5),("pipe",0),("drumB",5)],[("pipe",-5),("drumB",0),("drumA",5)],[("drumB",-5),("drumA",0),("pipe",5)]]
for i in range(6): s.layer("cell%d"%i,(0,0,-10*(5-i)),["cell%d"%j for j in (i-1,i+1) if 0<=j<6],C[i],wall=dict(closed="true",door="true") if i==0 else {})
s.node("backWall",parent=".",inst=LY+"wallClass.tscn",transform=T(0,0,10,180),closed="true")
s.side("factionRegular","factionRebel","Regular"); s.man("sergeant","factionRegular","sergeant","cell4",1,title=q("조장"),maxHp=5,fireRange=3)
s.side("factionRebel","factionRegular","Rebel")
for n,who,turn,role,cv in (("runner1","thugB",1,RUNNER,3),("shooter1","thugA",1,SHOOTER,1),("shooter2","thugA",2,SHOOTER,2),("runner2","boss",3,RUNNER,3),("shooter3","thugB",4,SHOOTER,1),("shooter4","thugA",4,SHOOTER,2)): s.man(n,"factionRebel",who,"cell2",cv,**dict(([("role",role)] if role else [])+([("spawnTurn",turn)] if turn!=1 else [])))
s.trig("start","trigger_battleStarted.gd","cutScene"); play(s,"start","opening1","events"); s.arr("start/cutScene",["goal","radio","tutorial"]); s.ev("goal","start/cutScene/events","event_setGoal.gd",text=q("지원이 올 때까지 버티기  {turn} / 6")); s.ev("radio","start/cutScene/events","event_radio.gd",text=q("무전 불통. 지원까지 혼자 막는다."),seconds="6.0")
s.tut("tutorial","start/cutScene/events",[("6턴 동안 방어한다",NONE,None,CLICK),
 ("엄폐도가 1 높을 때마다 피격률이 20% 낮아진다.\n화살표는 턴이 끝날 때 오르는지 내리는지를 나타낸다.",GAUGE,"factionRegular/sergeant",CLICK),
 ("조장을 선택한다",VOJNIK,"factionRegular/sergeant",SELECT),
 ("붉게 표시된 적은 사거리 안에 있다. 사격한다",VOJNIK,"factionRebel/runner1",SHOOT),
 ("병력은 한 턴에 이동이나 사격 중 하나만 한다.\n행동 종료를 눌러 턴을 넘긴다.",ENDKEY,None,ENDTURN)])
s.trig("turn2","trigger_turnPassed.gd","tutorial",turns=1); s.tut("tutorial","turn2",[("총을 겨눈 적은 턴을 넘기면 사격한다.\n조장을 선택한다.",VOJNIK,"factionRegular/sergeant",SELECT),
 ("먼저 맞은 적은 행동하지 못한다. 사격한다",VOJNIK,"factionRebel/shooter1",SHOOT)])
s.trig("turn3","trigger_turnPassed.gd","tutorial",turns=2); s.tut("tutorial","turn3",[("엄폐도는 새 엄폐물에서 2턴 동안 오르고 그 뒤 매 턴 내린다.\n사격할 때마다 1 내린다.",GAUGE,"factionRegular/sergeant",CLICK),
 ("배치도의 칸을 누르면 그 위치를 본다.\n휠을 앞으로 굴리면 커서가 가리키는 통로로 나아간다.",MAP,"corridor/cell2",LOOK),
 ("화면 아무 곳에서나 마우스 오른쪽 단추를 누르면 뒤로 돈다.\n지금 뒤로 돌아 본다.",CAMERA,None,TURN)])
s.trig("coverLow","trigger_coverLow.gd","tutorial"); s.tut("tutorial","coverLow",[("엄폐도가 낮아 피격률이 높다. 엄폐물을 옮긴다.\n조장을 선택한다.",VOJNIK,"factionRegular/sergeant",SELECT),("푸른 엄폐물로 이동한다. 엄폐도는 4부터 다시 센다",SAFE,None,MOVE)])
s.trig("winTurns","trigger_turnPassed.gd","cutScene",turns=6); play(s,"winTurns","ending1","end",endsBattle="true"); s.ev("end","winTurns/cutScene","event_endBattle.gd"); s.trig("winAll","trigger_enemyEliminated.gd","cutScene"); play(s,"winAll","ending1","end",add=False,endsBattle="true"); s.ev("end","winAll/cutScene","event_endBattle.gd")
s.trig("loseDead","trigger_friendlyEliminated.gd","end"); s.ev("end","loseDead","event_endBattle.gd",won="false",reason=q("조장이 쓰러졌습니다.")); s.trig("loseEscaped","trigger_escaped.gd","end"); s.ev("end","loseEscaped","event_endBattle.gd",won="false",reason=q("용의자 둘이 모두 달아났습니다."))
s.save("battle/battleClass/stage1.tscn")
# ==================== 갈래 시험장: 측면 공격, 자동소총, BTR
s=Stage(U[8]); s.begin("testBranch"); s.corridor("cell2","cell0")
for i in range(4): s.layer("cell%d"%i,(0,0,-10*(3-i)),[x for x in ("cell%d"%(i-1) if i else "","cell%d"%(i+1) if i<3 else "","side1" if i==1 else "") if x],C[i],wall=dict(([("closed","true")] if i==0 else [])+([("right","null")] if i==1 else [])))
s.layer("side1",(14.6,0,-20),["cell1","side2"],[("pipe",-5),("drumA",5)],-90); s.layer("side2",(24.6,0,-20),["side1"],[("drumB",-5),("pipe",5)],-90,dict(closed="true")); s.node("backWall",parent=".",inst=LY+"wallClass.tscn",transform=T(0,0,10,180),closed="true")
s.side("factionRegular","factionRebel","Regular"); s.man("vojnik1","factionRegular","sergeant","cell2",1,maxHp=5,fireRange=3); s.man("vojnik2","factionRegular","sergeant","side1",1,maxHp=5,fireRange=3)
s.side("factionRebel","factionRegular","Rebel"); s.man("target","factionRebel","thugA","cell1",2,maxHp=6); s.man("guard","factionRebel","thugB","cell0",1); s.man("gunner","factionRebel","gunner","side2",1,role=GUNNER,spawnTurn=0,maxHp=3)
s.trig("start","trigger_battleStarted.gd","events"); s.arr("start",["goal","support"]); s.ev("goal","start/events","event_setGoal.gd",text=q("측면 시험장. 갈래에서 쏘면 두 배.")); s.ev("support","start/events","event_enableSupport.gd")
s.trig("deep","trigger_turnPassed.gd","events",turns=2); s.arr("deep",["spawn","radio"]); s.node("spawn","Node","deep/events",script=EV+"event_spawnVojnik.gd",paths=("vojniks",),vojniks=ARR(["../../../factionRebel/gunner"])); s.ev("radio","deep/events","event_radio.gd",text=q("자동소총이다! 엄폐해!"))
s.trig("win","trigger_enemyEliminated.gd","end"); s.ev("end","win","event_endBattle.gd",stage=0,showWhenWon="true"); s.trig("lose","trigger_friendlyEliminated.gd","end"); s.ev("end","lose","event_endBattle.gd",won="false",reason=q("모두 쓰러졌습니다."))
s.save("battle/battleClass/testBranch.tscn")

# ==================== 임무 2. 위에서 보면 甘: 세로 통로 둘을 가로 통로 셋이 잇고, 맨 위 가로는 양쪽으로 튀어나옴
def mission2(path,FOES,limits,uid,AMB,hp=5):
  s=Stage(uid); s.wall=HW; s.begin("stage2"); s.corridor("L3","L0"); X=14.6; Z={3:0,2:-20,1:-40,0:-50}
  K=[[("drumA",-5),("pipe",0),("drumB",5)],[("pipe",-5),("drumB",0),("drumA",5)],[("drumB",-5),("drumA",0),("pipe",5)]]
  for side,sx in (("L",-1),("R",1)):
      for r_ in (3,2,1,0):
          joins=[side+str(r_+1)]*(r_<3)+[side+str(r_-1)]*(r_>0)+(["M%d"%r_] if r_>0 else [])+(["E"+side] if r_==1 else [])
          w={}; inner="right" if side=="L" else "left"; outer="left" if side=="L" else "right"
          if r_>0: w[inner]="null"
          if r_==1: w[outer]="null"
          if r_==0: w.update(closed="true",door="true")
          if r_ in (2,0): w[outer]=s.e(HWIN) # 창가. 장갑차가 쏠 수 있는 칸
          s.layer(side+str(r_),(sx*X,0,Z[r_]),joins,K[(r_+(sx>0))%3],0,w)
  for r_ in (3,2,1): s.layer("M%d"%r_,(0,0,Z[r_]),["L%d"%r_,"R%d"%r_],[("drumB",-4.8,3.6),("drumA",-4.8,-3.6)],-90) # 양 끝에. 세로 통로에서 봤을 때 기둥에 안 가리는 자리
  s.layer("EL",(-2*X,0,Z[1]),["L1"],[("drumB",-4.5),("pipe",4.5)],90,dict(closed="true")); s.layer("ER",(2*X,0,Z[1]),["R1"],[("pipe",-4.5),("drumB",4.5)],-90,dict(closed="true"))
  for sx,n in ((-1,"L"),(1,"R")):
      for z in (-10,-30): s.node("wall%s%d"%(n,-z),parent=".",inst=HW,transform=T(sx*X,0,z))
      s.node("back"+n,parent=".",inst=HW,transform=T(sx*X,0,10,180),closed="true")
  s.side("factionRegular","factionRebel","Regular")
  for n,(l,c,rng,tl) in {"sergeant":("L3",1,3,"조장"),"patrol1":("L3",3,2,"운전병"),"patrol2":("R3",1,2,"하사"),"patrol3":("R3",3,2,"대원")}.items(): s.man(n,"factionRegular",{"patrol1":"driver","patrol3":"private"}.get(n,"sergeant"),l,c,title=q(tl),maxHp=hp,fireRange=rng)
  s.side("factionRebel","factionRegular","Rebel"); s.body[-1]+="\nshootLimits = Array[int](%s)"%limits
  for n,who,l,c,turn,role,kw in FOES: s.man(n,"factionRebel",who,l,c,**dict(([("role",role)] if role else [])+([("spawnTurn",turn)] if turn!=1 else [])+list(kw.items())))
  def ambush(s,name,parent,who,victims,blockers,lesson):
      d="../"*(parent.count("/")+2); kw=dict(lesson=NP(d+"lessons/"+lesson)) if lesson else {}
      s.node(name,"Node",parent,script=EV+"event_ambush.gd",paths=("ambusher","victims","blockers")+(("lesson",) if lesson else ()),ambusher=NP(d+"factionRebel/"+who),victims=ARR(d+"corridor/"+x for x in victims),blockers=ARR(d+"corridor/"+x for x in blockers),**kw)
  s.node("lessons","Node",".")
  s.steps("lessons","flank",[("# 측면\n엄폐도는 정면 사격에만 적용된다.\n측면과 후방 사격은 반드시 맞고 피해가 2배다.",AMBUSHER,None,CLICK),("이 병력은 측면의 적을 사격할 수 있다. 선택한다",ALLYWHO,None,SELECT),("측면의 적을 사격한다",AMBUSHER,None,SHOOT)])
  s.steps("lessons","rifle",[("# 자동소총\n피해가 2다. 측면에서 맞으면 4다.\n엄폐도가 높은 곳에서 상대하고, 겨누면 먼저 사격한다.",AMBUSHER,None,CLICK)])
  s.steps("lessons","behind",[("적이 후방에 출현했다. 마우스 오른쪽 단추로 뒤로 돈다",CAMERA,None,FLIP)])
  s.trig("start","trigger_battleStarted.gd","cutScene"); play(s,"start","opening2","events"); s.arr("start/cutScene",["goal","radio"]+["ambush%d"%(i+1) for i,a in enumerate(AMB) if a[3]==0]+["tutorial"]); s.ev("goal","start/cutScene/events","event_setGoal.gd",text=q("은신처 소탕 후 안채로 전진"),paths=("destination",),destination=ARR("../../../../corridor/"+x for x in ("L0","R0"))); s.ev("radio","start/cutScene/events","event_radio.gd",text=q("두 조로 나눠 들어간다."),seconds="6.0")
  for i,(who,vic,blk,after) in enumerate(AMB): # after: 이 턴이 지나야 숨어 듦. 0이면 처음부터
    if after==0: ambush(s,"ambush%d"%(i+1),"start/cutScene/events",who,vic,blk,LESSON.get(who))
    else: s.trig("late%d"%(i+1),"trigger_turnPassed.gd","ambush",turns=after); ambush(s,"ambush","late%d"%(i+1),who,vic,blk,LESSON.get(who))
  s.tut("tutorial","start/cutScene/events",[("통로는 둘이다. 병력을 나눠 양쪽으로 전진한다.\n가려는 통로에 커서를 두고 휠을 앞으로 굴린다. 커서의 위치에 따라 가는 곳이 다르다.",MAP,"corridor/L2",CLICK,14)])
  s.node("grenade1","Node",".",script=TR+"trigger_battleAND.gd",paths=("triggers","event"),triggers=ARR(["late","near"]),event=NP("events"))
  s.node("late","Node","grenade1",script=TR+"trigger_turnPassed.gd",turns=2); s.node("near","Node","grenade1",script=TR+"trigger_layerReached.gd",paths=("layers",),layers=ARR("../../corridor/"+x for x in ("L2","R2","L1","R1")))
  s.arr("grenade1",["sure","spawn"]); s.ev("sure","grenade1/events","event_sureDrop.gd"); s.node("spawn","Node","grenade1/events",script=EV+"event_spawnNear.gd",paths=("vojnik","spots"),vojnik=NP("../../../factionRebel/grenadier"),spots=ARR("../../../corridor/"+x for x in ("L0/cover3","R0/cover1","L1/cover1","R1/cover1")))
  s.trig("throwing","trigger_enemyPlan.gd","tutorial"); s.tut("tutorial","throwing",[("# 수류탄\n팔을 든 적은 턴을 넘기면 수류탄을 던진다.\n먼저 맞히면 던지지 못한다.",THROWER,None,CLICK),("이 병력이 사격할 수 있다. 선택한다",ALLYWHO,None,SELECT),("투척 전에 사격한다",THROWER,None,SHOOT),("적이 수류탄을 떨어뜨렸다. 턴이 끝나면 폭발한다",DROPPED,None,CLICK)])
  s.trig("grenade2","trigger_turnPassed.gd","throwIn",turns=4); s.node("throwIn","Node","grenade2",script=EV+"event_throwIn.gd",paths=("doors",),doors=ARR("../../corridor/"+x for x in ("L0","R0")))
  s.trig("landed","trigger_grenadeNear.gd","tutorial"); s.tut("tutorial","landed",[("수류탄은 턴이 끝날 때 폭발한다.\n이 칸의 전원이 피해를 입는다. 피아를 가리지 않는다.",GRENADE,None,CLICK)]+[("이 병력을 선택한다",ENDANGERED,None,SELECT),("이 엄폐물로 피한다",SAFE,None,MOVE)]*3)
  s.trig("support","trigger_turnPassed.gd","events",turns=5); s.arr("support",["enable","radio","tutorial"]); s.ev("enable","support/events","event_enableSupport.gd"); s.ev("radio","support/events","event_radio.gd",text=q("내무군이 도착했다. 장갑차 지원이 가능하다."),seconds="6.0"); s.tut("tutorial","support/events",[("# 장갑차 지원\n창이 있는 칸 하나를 지정하면 턴을 넘길 때 적보다 먼저 사격한다.\n그 칸의 전원이 쓰러진다. 사격한 뒤 2턴 동안 쓸 수 없다.\n단추를 누른다.",BTRKEY,None,CALL),("배치도에서 사격할 칸을 지정한다. 아군이 있으면 함께 맞는다",CROWD,None,STRIKE)])
  s.node("win","Node",".",script=TR+"trigger_battleAND.gd",paths=("triggers","event"),triggers=ARR(["dead","reached"]),event=NP("cutScene")); s.node("dead","Node","win",script=TR+"trigger_enemyEliminated.gd"); s.node("reached","Node","win",script=TR+"trigger_layerReached.gd",paths=("layers",),layers=ARR("../../corridor/"+x for x in ("L0","R0"))); play(s,"win","middle1","end",endsBattle="true"); s.trig("cleared","trigger_enemyEliminated.gd","tutorial"); s.tut("tutorial","cleared",[("이 구역의 적을 모두 제압했다.\n깃발은 목표 지점이다. 한 명이라도 들어가면 다음 구역으로 전진한다.",MAP,"corridor/L0",CLICK)]); s.ev("end","win/cutScene","event_nextBattle.gd",path=q("res://battle/battleClass/stage2b.tscn")); s.trig("lose","trigger_alliesLeft.gd","end"); s.ev("end","lose","event_endBattle.gd",won="false",reason=q("조가 무너졌습니다."))
  s.save(path)

FOESA=[("front1","thugA","L1",2,1,SHOOTER,{}),("front2","thugB","R1",2,1,SHOOTER,{}),("ambusher","thugA","M2",1,0,SHOOTER,{}),("grenadier","thugA","L0",3,0,GRENADIER,{}),("guard","thugB","R0",2,3,SHOOTER,{}),("gunner","gunner","M1",2,0,GUNNER,dict(holds='true',maxHp=3)),("boss","boss","L0",2,5,SHOOTER,dict(maxHp=4)),("late1","thugB","L0",1,5,SHOOTER,{}),("late2","thugA","R0",3,5,SHOOTER,{}),("front3","thugB","L1",1,1,SHOOTER,{}),("front4","thugA","R1",3,1,SHOOTER,{}),("late3","thugA","L0",3,6,SHOOTER,{}),("late4","thugB","R0",1,6,SHOOTER,{})]
FOESB=[("front1","thugA","L1",2,1,SHOOTER,{}),("front2","thugB","R1",2,1,SHOOTER,{}),("ambusher","thugA","M2",1,0,SHOOTER,{}),("grenadier","thugA","L0",3,0,GRENADIER,{}),("guard","thugB","R0",2,3,SHOOTER,{}),("gunner","gunner","M1",2,0,GUNNER,dict(holds='true',maxHp=3)),("boss","boss","L0",2,5,SHOOTER,dict(maxHp=4)),("late1","thugB","L0",1,5,SHOOTER,{}),("late2","thugA","R0",3,5,SHOOTER,{}),("front3","thugB","L1",1,1,SHOOTER,{}),("front4","thugA","R1",3,1,SHOOTER,{}),("late3","thugA","L0",3,6,SHOOTER,{}),("late4","thugB","R0",1,6,SHOOTER,{}),("grenadier2","thugB","R0",3,4,GRENADIER,{}),("gunner2","thugB","EL",1,4,GUNNER,dict(maxHp=3))]
W=lambda n,w,l,c,t,ro=0,kw={}:(n,w,l,c,t,ro,kw)
LESSON={"gunner":"rifle1","ambusher":"flank1","back1":"behind1","back2":"behind1"}
AM12=[("ambusher",["L2","R2"],[],0),("gunner",["L1","R1"],["L1","R1"],0)]
BACK=[W("back1","thugB","L3",2,0),W("back2","thugA","R3",2,0)]; SIDE=[W("sideL","thugB","EL",1,0,GUNNER,dict(holds="true"))]
AMD=AM12+[("back1",["L2","L1"],["L3"],5),("back2",["R2","R1"],["R3"],6)]; AME=AMD+[("sideL",["L1"],["EL"],0)]
NB=[a for a in AME if a[0]!="back2"]; NS=[a for a in AME if a[0] not in ("back2","sideL")]; drop=lambda f,*n:[x for x in f if x[0] not in n]
V={"E":(FOESA+BACK+SIDE,[2,3,3,4,4,4],AME),"G":(drop(FOESA+BACK+SIDE,"back2"),[2,3,3,4,4,4],NB),"H":(drop(FOESA+BACK+SIDE,"back2","sideL"),[2,3,3,4,4,4],NS),"I":(drop(FOESA+BACK+SIDE,"back2","sideL","late3"),[2,2,3,3,4,4],NS)}
if len(sys.argv)>3:
  for k,(f,l,a) in V.items(): mission2("zz_s2%s.tscn"%k,f,l,U[10],a)
else: f,l,a=V["H"]; mission2("battle/battleClass/stage2.tscn",f,l,U[9],a)

# ==================== 임무 2의 뒤 두 전투. 안채(체포조)와 뒤채(내무군 증원)
def house(path,uid,name,cols,rows,cross,sides,windows,entrance,allies,foes,limits,ambushes,radio,goal,winScene,winEvent,extraEvents=(),reach=()):
  # cols: {이름: x}, rows: {번호: z} 큰 번호가 앞. cross: [(왼열,오른열,행)], sides: [(열,행,"left"|"right")]
  s=Stage(uid); s.wall=HW; s.begin(name); s.corridor(entrance,list(cols)[0]+"0"); K=[[("drumA",-5),("pipe",0),("drumB",5)],[("pipe",-5),("drumB",0),("drumA",5)],[("drumB",-5),("drumA",0),("pipe",5)]]; R=sorted(rows,reverse=True); top=R[0]
  for ci,(c,x) in enumerate(cols.items()):
    for r_ in R:
      joins=[c+str(q_) for q_ in (r_+1,r_-1) if q_ in rows]; w={}
      for a,b,q_ in cross:
        if q_==r_ and c in (a,b): joins.append("%s%s%d"%(a,b,r_)); w["right" if c==a else "left"]="null"
      for d,q_,side in sides:
        if d==c and q_==r_: joins.append("side"+c+str(r_)); w[side]="null"
      for side in ("left","right"):
        if (c+str(r_),side) in windows: w[side]=s.e(HWIN)
      if r_==0: w.update(closed="true",door="true")
      s.layer(c+str(r_),(x,0,rows[r_]),joins,K[(r_+ci)%3],0,w)
    for a,b in zip(R,R[1:]):
      if rows[a]-rows[b]>15: s.node("fill%s%d"%(c,a),parent=".",inst=HW,transform=T(x,0,(rows[a]+rows[b])/2))
    s.node("back"+c,parent=".",inst=HW,transform=T(x,0,10,180),closed="true")
  for a,b,r_ in cross: s.layer("%s%s%d"%(a,b,r_),((cols[a]+cols[b])/2,0,rows[r_]),[a+str(r_),b+str(r_)],[("drumB",-4.8,3.6),("drumA",-4.8,-3.6)],-90)
  for c,r_,side in sides:
    sx=-1 if side=="left" else 1; s.layer("side"+c+str(r_),(cols[c]+sx*14.6,0,rows[r_]),[c+str(r_)],[("drumB",-4.5),("pipe",4.5)] if sx<0 else [("pipe",-4.5),("drumB",4.5)],-90*sx,dict(closed="true"))
  s.side("factionRegular","factionRebel","Regular")
  for n,who,l,c,tl,rng,turn,role in allies: s.man(n,"factionRegular",who,l,c,title=q(tl),maxHp=7 if who in ("capture","troop") else 5,fireRange=rng,**dict(([("role",role)] if role else [])+([("spawnTurn",turn)] if turn!=1 else [])))
  s.side("factionRebel","factionRegular","Rebel"); s.body[-1]+="\nshootLimits = Array[int](%s)"%limits
  for n,who,l,c,turn,role,kw in foes: s.man(n,"factionRebel",who,l,c,**dict(([("role",role)] if role else [])+([("spawnTurn",turn)] if turn!=1 else [])+list(kw.items())))
  s.trig("start","trigger_battleStarted.gd","events"); s.arr("start",["goal","radio","support"]+["ambush%d"%(i+1) for i in range(len(ambushes))]); s.ev("goal","start/events","event_setGoal.gd",text=q(goal),**(dict(paths=("destination",),destination=ARR("../../../corridor/"+x for x in reach)) if reach else {})); s.ev("radio","start/events","event_radio.gd",text=q(radio),seconds="6.0"); s.ev("support","start/events","event_enableSupport.gd")
  for i,(who,vic,blk) in enumerate(ambushes): s.node("ambush%d"%(i+1),"Node","start/events",script=EV+"event_ambush.gd",paths=("ambusher","victims","blockers"),ambusher=NP("../../../factionRebel/"+who),victims=ARR("../../../corridor/"+x for x in vic),blockers=ARR("../../../corridor/"+x for x in blk))
  for n,turn,text in extraEvents: s.trig(n,"trigger_turnPassed.gd","radio",turns=turn); s.ev("radio",n,"event_radio.gd",text=q(text),seconds="6.0")
  if reach: s.node("win","Node",".",script=TR+"trigger_battleAND.gd",paths=("triggers","event"),triggers=ARR(["dead","reached"]),event=NP("cutScene")); s.node("dead","Node","win",script=TR+"trigger_enemyEliminated.gd"); s.node("reached","Node","win",script=TR+"trigger_layerReached.gd",paths=("layers",),layers=ARR("../../corridor/"+x for x in reach)); 
  else: s.trig("win","trigger_enemyEliminated.gd","cutScene")
  play(s,"win",winScene,"end",endsBattle="true"); s.ev("end","win/cutScene",winEvent[0],**winEvent[1]); s.trig("lose","trigger_alliesLeft.gd","end"); s.ev("end","lose","event_endBattle.gd",won="false",reason=q("조가 무너졌습니다."))
  s.save(path)
F=lambda n,w,l,c,t=1,ro=0,**kw:(n,w,l,c,t,ro,kw)
H2B=dict(name="stage2b",cols={"A":-14.6,"B":14.6},rows={4:0,3:-20,2:-40,1:-60,0:-70},cross=[("A","B",3),("A","B",1)],sides=[("A",2,"left"),("B",2,"right")],windows={("A3","left"),("B3","right"),("A1","left"),("B1","right"),("A0","left"),("B0","right")},entrance="A4",
  allies=[("sergeant","sergeant","A4",1,"조장",3,1,0),("capture1","capture","A4",3,"체포조 1",2,1,GUNNER),("patrol1","driver","B4",1,"운전병",2,1,0),("capture2","capture","B4",3,"체포조 2",2,1,GUNNER)],
  foes=[F("front1","thugA","A2",2),F("front2","thugB","B2",2),F("front3","thugB","A2",3,2),F("front4","thugA","B2",1,2),F("cross1","thugA","AB3",1,0),F("gunner1","gunner","sideA2",1,0,GUNNER,maxHp=3),F("gunner2","gunner","A0",2,4,GUNNER,maxHp=3),F("grenadier1","thugA","B0",2,3,GRENADIER),F("late1","thugB","A0",1,4),F("late2","thugA","B0",3,4),F("late3","thugB","A0",3,6),F("late4","thugA","B0",1,6),F("grenadier2","thugB","A0",2,7,GRENADIER),F("boss2","boss","B0",2,8,0,maxHp=4),F("more1","thugA","A2",1,1),F("more2","thugB","B2",3,1),F("more3","thugA","A1",2,3,maxHp=3),F("more4","thugB","B1",2,3,maxHp=3),F("more5","gunner","B0",2,6,GUNNER,maxHp=3),F("more6","thugA","A0",1,8,maxHp=3),F("more7","thugB","B0",3,8,maxHp=3),F("more8","gunner","A1",1,4,GUNNER,maxHp=3),F("more9","thugB","B1",1,5,maxHp=3),F("more10","gunner","A0",2,9,GUNNER,maxHp=3)],
  limits=[3,4,5,6,6,7,7],ambushes=[("cross1",["A3","B3"],["A3","B3"]),("gunner1",["A2"],["sideA2"])],radio="체포조가 합류했다. 창가의 칸은 장갑차가 맡는다.",reach=("A0","B0"),goal="안채 소탕 후 뒤채로 전진",winScene="middle2",winEvent=("event_nextBattle.gd",dict(path=q("res://battle/battleClass/stage2c.tscn"))))
H2C=dict(name="stage2c",cols={"A":-29.2,"B":0,"C":29.2},rows={3:0,2:-20,1:-40,0:-50},cross=[("A","B",2),("B","C",2),("A","B",1),("B","C",1)],sides=[],windows={("A3","left"),("A2","left"),("A1","left"),("A0","left"),("C3","right"),("C2","right"),("C1","right"),("C0","right")},entrance="B3",
  allies=[("sergeant","sergeant","B3",1,"조장",3,1,0),("patrol1","driver","B3",3,"운전병",2,1,0),("capture1","capture","A3",2,"체포조 1",2,1,GUNNER),("capture2","capture","C3",2,"체포조 2",2,1,GUNNER),("troop1","troop","A3",1,"내무군 1",3,4,GUNNER),("troop2","troop","C3",3,"내무군 2",3,4,GUNNER)],
  foes=[F("front1","thugA","A1",2),F("front2","thugB","B1",2),F("front3","thugA","C1",2),F("gunner1","gunner","BC2",1,0,GUNNER,maxHp=3),F("cross1","thugB","AB2",1,0),F("mid1","thugB","A1",1,3),F("mid2","thugA","C1",3,3),F("grenadier1","thugA","B0",2,3,GRENADIER),F("late1","thugB","A0",1,4),F("late2","thugA","C0",3,4),F("gunner2","gunner","B0",1,5,GUNNER,maxHp=3),F("late3","thugB","B0",3,5),F("grenadier2","thugB","C0",2,6,GRENADIER),F("late4","thugA","A0",3,6),F("late5","thugB","C0",1,7),F("gunner3","gunner","A0",2,7,GUNNER,maxHp=3),F("boss2","boss","B0",2,8,0,maxHp=5),F("more1","thugB","A1",3,1),F("more2","thugA","C1",1,1),F("more3","gunner","B1",1,3,GUNNER,maxHp=3),F("more4","thugA","A0",1,5,maxHp=3),F("more5","thugB","C0",2,5,maxHp=3),F("more6","thugA","B0",1,7,maxHp=3),F("more7","gunner","C0",3,8,GUNNER,maxHp=3),F("more8","thugB","A0",3,9,maxHp=3),F("more9","thugA","B0",3,9,maxHp=3)],
  limits=[3,4,5,6,6,7,7],ambushes=[("cross1",["A2","B2"],["A2","B2"]),("gunner1",["B2","C2"],["B2","C2"])],radio="내무군이 오기 전까지 넷으로 버틴다.",goal="뒤채의 적 전원 제압",winScene="ending2",winEvent=("event_endBattle.gd",dict(stage=2)),extraEvents=[("troops",3,"내무군 보병 도착. 양쪽 통로로 들어간다.")])
house("battle/battleClass/stage2b.tscn",U[25],**H2B); house("battle/battleClass/stage2c.tscn",U[26],**H2C)
# ==================== 임무 3. 활주로 추격, 그다음 조장 혼자 화물칸. 그림이 없으면 공장 벽과 임시 도형
CG=LY+"cargo/"; CWALL=LY+"wallClass.tscn"
if all(os.path.exists(CG+x+".png") for x in ("wall","floor","frame")):
    CWALL=CG+"cargoWall.tscn"; s=S(U[15]); s.node("cargoWall",inst=LY+"wallClass.tscn",**{k:s.e(CG+"%s.png"%v) for k,v in (("left","wall"),("right","wall"),("ground","floor"),("frame","frame"))}); s.save(CWALL)
RW=LY+"runway/runwayWall.tscn"; s=S(U[29]); s.node("runwayWall",inst=LY+"wallClass.tscn",left="null",right="null",frame="null",outdoors="true",rolling="34.0",ground=s.e(LY+"runway/floor.png")); s.save(RW)
def runway(path,uid,FOES,limits,turns):
    s=Stage(uid); s.wall=RW; s.begin("stage3"); s.corridor("r5","r0")
    s.node("sky","Sprite3D",".",script=LY+"runway/skyClass.gd",texture=s.e("battle/battleScenes/chase/road.png"))
    for i in range(-2,9):
        for sx in ((-2,-1,1,2) if 0<=i<6 else (-2,-1,0,1,2)): s.node("floor%d_%d"%(i+2,sx+2),parent=".",inst=RW,transform=T(19.2*sx,0,-10*(5-i)))
    s.node("plane","Sprite3D",".",texture=s.e("battle/battleScenes/chase/plane.png"),transform=T(0,9.5,-64),pixel_size="0.05",texture_filter=0)
    for i in range(6):
        if i<2:
            s.layer("r%d"%i,(0,0,-10*(5-i)),["r%d"%j for j in (i-1,i+1) if 0<=j<6],[]) # 도로에는 아무것도 없음. 적은 수송기 뒷문 안에만
            for k,x in enumerate((-2.4,-0.8,0.8,2.4) if i==0 else ()): s.node("cover%d"%(k+1),parent="corridor/r0",inst=CV+"jeep/seat.tscn",transform=T(x,1.4,-12.5))
        else:
            s.layer("r%d"%i,(0,0,-10*(5-i)),["r%d"%j for j in (i-1,i+1) if 0<=j<6],[])
            for ln in range(3): # 왼쪽, 가운데, 오른쪽 차선. 차 하나와 자리 셋(운전병, 조장, 내무군)
                b=ln*4+1; x=(ln-1)*5.8; s.node("cover%d"%b,parent="corridor/r%d"%i,inst=CV+"jeep/jeep.tscn",paths=("seats",),transform=T(x,-5.4,0),lane=ln,seats=ARR(["../cover%d"%(b+q_) for q_ in (1,2,3)]))
                for q_,sx in ((1,-1.2),(2,1.35),(3,0.15)): s.node("cover%d"%(b+q_),parent="corridor/r%d"%i,inst=CV+"jeep/seat.tscn",transform=T(x+sx,-5.4,0))
    s.side("factionRegular","factionRebel","Regular")
    for n,who,c,tl,rng,ro,h in (("jeep","driver",5,"지프",0,0,1),("patrol1","driver",6,"운전병",0,0,5),("sergeant","sergeant",7,"조장",6,0,6),("troop1","troop",8,"내무군",6,GUNNER,7)): s.man(n,"factionRegular",who,"r5",c,title=q(tl),maxHp=h,fireRange=rng,rides="true",drives="true" if n=="patrol1" else "false",vehicle="true" if n=="jeep" else "false",**(dict(role=ro) if ro else {}))
    s.side("factionRebel","factionRegular","Rebel"); s.body[-1]+="\nshootLimits = Array[int](%s)"%limits
    for n,who,l,c,turn,ro,kw in FOES: s.man(n,"factionRebel",who,l,c,**dict(([("role",ro)] if ro else [])+([("spawnTurn",turn)] if turn!=1 else [])+list(kw.items())))
    s.trig("start","trigger_battleStarted.gd","cutScene"); play(s,"start","opening3","events"); s.arr("start/cutScene",["goal","radio","tutorial"]); s.tut("tutorial","start/cutScene/events",[("지프를 선택해 옆 차선이나 앞 칸으로 옮긴다. 한 턴에 한 번이다.\n운전병은 행동할 수 없다. 조장과 내무군은 차에서 사격한다.",NONE,None,CLICK),("적은 지프가 달리는 차선 앞에 수류탄을 던진다.\n턴을 넘기면 차 쪽으로 굴러와 폭발한다. 그 전에 차선을 바꾼다.",NONE,None,CLICK)]); s.ev("goal","start/cutScene/events","event_setGoal.gd",text=q("이륙 전에 뒷문을 제압하고 차를 붙인다  {turn} / %d"%turns),paths=("destination",),destination=ARR(["../../../../corridor/r2"])); s.ev("radio","start/cutScene/events","event_radio.gd",text=q("수송기가 활주를 시작했다. 뒷문이 열려 있다."),seconds="6.0")
    s.node("win","Node",".",script=TR+"trigger_battleAND.gd",paths=("triggers","event"),triggers=ARR(["dead","reached"]),event=NP("cutScene")); s.node("dead","Node","win",script=TR+"trigger_enemyEliminated.gd"); s.node("reached","Node","win",script=TR+"trigger_layerReached.gd",paths=("layers",),layers=ARR(["../../corridor/r2"])); play(s,"win","board","end",endsBattle="true"); s.ev("end","win/cutScene","event_nextBattle.gd",path=q("res://battle/battleClass/stage3b.tscn"))
    s.trig("loseTime","trigger_turnPassed.gd","end",turns=turns); s.ev("end","loseTime","event_endBattle.gd",won="false",reason=q("수송기가 이륙했습니다.")); s.trig("lose","trigger_friendlyEliminated.gd","end"); s.ev("end","lose","event_endBattle.gd",won="false",reason=q("모두 쓰러졌습니다."))
    s.save(path)
def mission3(path,uid,FOES,limits,turns,hp=5):
    s=Stage(uid); s.wall=CWALL; s.begin("stage3b"); s.corridor("cell3","cell0")
    for i in range(4): s.layer("cell%d"%i,(0,0,-10*(3-i)),["cell%d"%j for j in (i-1,i+1) if 0<=j<4],C[i],wall=dict(closed="true") if i==0 else {})
    s.side("factionRegular","factionRebel","Regular"); s.man("sergeant","factionRegular","sergeant","cell3",1,title=q("조장"),maxHp=hp,fireRange=3)
    s.side("factionRebel","factionRegular","Rebel"); s.body[-1]+="\nshootLimits = Array[int](%s)"%limits
    for n,who,l,c,turn,kw in FOES: s.man(n,"factionRebel",who,l,c,**dict(([("spawnTurn",turn)] if turn!=1 else [])+list(kw.items())))
    s.trig("start","trigger_battleStarted.gd","events"); s.arr("start",["goal","radio","tutorial"]); s.ev("goal","start/events","event_setGoal.gd",text=q("이륙 전에 전원 제압  {turn} / %d"%turns)); s.ev("radio","start/events","event_radio.gd",text=q("탑승했다. 단독으로 진입한다."),seconds="6.0")
    s.tut("tutorial","start/events",[("%d턴 안에 전원을 제압한다"%turns,COUNTS,None,CLICK,7)])
    s.trig("win","trigger_enemyEliminated.gd","cutScene"); play(s,"win","ending","end",endsBattle="true"); s.ev("end","win/cutScene","event_endBattle.gd",stage=3)
    s.trig("loseDead","trigger_friendlyEliminated.gd","end"); s.ev("end","loseDead","event_endBattle.gd",won="false",reason=q("조장이 쓰러졌습니다."))
    s.trig("loseTime","trigger_turnPassed.gd","end",turns=turns); s.ev("end","loseTime","event_endBattle.gd",won="false",reason=q("비행기가 이륙했습니다."))
    s.save(path)
ONE=dict(maxHp=1)
V3={"A":([("guard1","thugB","cell2",2,1,ONE),("guard2","thugA","cell1",1,1,ONE),("boss","boss","cell0",2,2,dict(maxHp=2))],[1,2,2,2],6),
    "B":([("guard1","thugB","cell2",2,1,ONE),("guard2","thugA","cell1",1,1,ONE),("guard3","thugB","cell1",3,2,ONE),("boss","boss","cell0",2,2,dict(maxHp=2))],[1,2,2,3],6),
    "D":([("guard1","thugB","cell2",2,1,{}),("guard2","thugA","cell1",1,1,{}),("guard3","thugB","cell1",3,2,{}),("rifle1","gunner","cell0",1,3,dict(role=GUNNER)),("boss","boss","cell0",2,2,dict(maxHp=3))],[2,3,3,4,4],7),
    "E":([("guard1","thugB","cell2",2,1,{}),("guard2","thugA","cell1",1,1,ONE),("guard3","thugB","cell1",3,2,ONE),("rifle1","gunner","cell0",1,3,dict(role=GUNNER)),("boss","boss","cell0",2,2,dict(maxHp=3))],[1,2,3,3,3],7),
    "P":([("guard1","airman","cell2",2,1,dict(role=GUNNER,maxHp=1)),("guard2","thugA","cell1",1,1,ONE),("guard3","airman","cell1",3,2,dict(role=GUNNER,maxHp=1)),("boss","boss","cell0",2,3,dict(maxHp=3))],[1,2,2,2],8),
    "Q":([("guard1","airman","cell2",2,1,dict(role=GUNNER,maxHp=1)),("guard2","thugA","cell1",1,1,ONE),("guard3","airman","cell1",3,3,dict(role=GUNNER,maxHp=1)),("boss","boss","cell0",2,3,dict(maxHp=3))],[1,1,2,2],8),
    "R":([("guard1","airman","cell2",2,1,dict(role=GUNNER,maxHp=1)),("guard2","thugA","cell1",1,1,ONE),("guard3","airman","cell1",3,3,dict(role=GUNNER,maxHp=2)),("boss","boss","cell0",2,3,dict(maxHp=3))],[1,1,2,2],8),
    "S":([("guard1","airman","cell2",2,1,dict(role=GUNNER,maxHp=1)),("guard2","thugA","cell1",1,1,ONE),("guard3","airman","cell1",3,3,dict(role=GUNNER,maxHp=2)),("boss","boss","cell0",2,3,dict(maxHp=3))],[1,2,2,3],8),
    "T":([("guard1","airman","cell2",2,1,dict(role=GUNNER,maxHp=2)),("guard2","thugA","cell1",1,1,ONE),("guard3","airman","cell1",3,3,dict(role=GUNNER,maxHp=2)),("boss","boss","cell0",2,3,dict(maxHp=3))],[1,2,2,3],8),
    "F":([("guard1","thugB","cell2",2,1,{}),("guard2","thugA","cell1",1,1,ONE),("guard3","thugB","cell1",3,2,ONE),("boss","boss","cell0",2,2,dict(maxHp=3))],[1,2,2,3],8),
    "G":([("guard1","thugB","cell2",2,1,{}),("guard2","thugA","cell1",1,1,ONE),("guard3","thugB","cell1",3,3,ONE),("rifle1","gunner","cell0",1,3,dict(role=GUNNER,maxHp=1)),("boss","boss","cell0",2,4,dict(maxHp=2))],[1,2,2,2],8),
    "C":([("guard1","thugB","cell2",2,1,{}),("guard2","thugA","cell1",1,1,ONE),("boss","boss","cell0",2,2,dict(maxHp=3))],[1,2,2,3],7)}
if len(sys.argv)>3:
    for k,(f,l,t) in V3.items(): mission3("zz_s3%s.tscn"%k,U[10],f,l,t)
else: f,l,t=V3["S"]; mission3("battle/battleClass/stage3b.tscn",U[30],f,l,t); runway("battle/battleClass/stage3.tscn",U[14],[F("g1","thugA","r0",1,1,0,holds="true",fireRange=6,maxHp=2),F("g2","thugB","r0",4,1,0,holds="true",fireRange=6,maxHp=2),F("gren","thugB","r0",3,1,GRENADIER,holds="true",fireRange=6,maxHp=3,grenades=99),F("rifle1","airman","r0",2,2,GUNNER,holds="true",fireRange=6,maxHp=3),F("g3","thugB","r0",1,3,0,holds="true",fireRange=6,maxHp=2),F("gren2","thugA","r0",3,4,GRENADIER,holds="true",fireRange=6,maxHp=3,grenades=99),F("rifle2","airman","r0",4,4,GUNNER,holds="true",fireRange=6,maxHp=3),F("g5","thugA","r0",2,5,0,holds="true",fireRange=6,maxHp=2),F("gren3","thugB","r0",3,7,GRENADIER,holds="true",fireRange=6,maxHp=3,grenades=99)],[2,3,4,4,4],10)
