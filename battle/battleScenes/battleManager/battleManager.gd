extends Node
class_name battleManager

signal S_turnStarted(Rturn:int)

const SELECTEDTINT:Color = Color(1.0, 0.95, 0.5)
const TARGETTINT:Color = Color(1.0, 0.55, 0.5)
const MOVABLETINT:Color = Color(0.6, 0.8, 1.0)
const DONETINT:Color = Color(0.6, 0.6, 0.6)

enum phases {PLAYER, ENEMY}
var phase:phases = phases.PLAYER
var turnCount:int = 1
var pack:battleClass
var playerFaction:factionClass
var selected:vojnikClass = null
var support:supportClass = null ##BTR 지원
var grenades:Array[grenadeClass] = [] ##바닥에 있는 것. 내 차례가 끝나면 모두 터짐
var ambushes:Array[Dictionary] = [] ##아직 안 일어난 측면 기습
var ambushCount:int = 0
var lastAmbusher:vojnikClass = null
var lastVictim:layerClass = null ##기습을 당한 자리
var lessons:Array[tutorialStepClass] = [] ##다음 내 차례에 띄울 안내
var taught:Array[tutorialStepClass] = [] ##이미 띄운 것
var sureDrop:bool = false ##다음 투척병은 맞으면 반드시 떨어뜨림
var busy:bool = false ##움직이거나 쏘는 중에는 클릭을 안 받음

func begin(Rpack:battleClass)->void: ##battle.gd의 loadBattle이 부름
	pack = Rpack
	playerFaction = pack.factions[pack.playerFactionKey]
	phase = phases.PLAYER
	turnCount = 1
	if support == null:
		support = supportClass.new()
		add_child(support)
	support.setup(self)
	clearHazards()
	for i in playerFaction.vojniks:
		var gauge:coverGaugeClass = coverGaugeClass.new()
		i.add_child(gauge)
		gauge.setup(i)
	for i in getEnemyFactions():
		i.planTurn(turnCount)

func finish()->void: ##battle.gd의 unloadBattle이 부름
	selected = null
	clearHazards()
	busy = false ##쏘는 도중에 전투가 끝나면 true로 남기 때문
	pack = null

func clearHazards()->void:
	grenades.clear()
	ambushes.clear()
	ambushCount = 0
	lastAmbusher = null
	lastVictim = null
	lessons.clear()
	taught.clear()
	sureDrop = false

func addGrenade(Rgrenade:grenadeClass)->void:
	grenades.append(Rgrenade)

func hasGrenade(Rlayer:layerClass)->bool:
	return grenades.any(func(i): return i.getLayer() == Rlayer)

func getNearGrenade()->grenadeClass: ##아군이 있는 레이어에 떨어진 것
	for i in grenades:
		if playerFaction.vojniks.any(func(v): return v.getLayer() == i.getLayer()):
			return i
	return null

func explodeGrenades()->void: ##터지다가 새로 떨어진 것은 다음 차례에
	var now:Array[grenadeClass] = grenades.duplicate()
	grenades.clear()
	for i in now:
		await i.explode()
		if pack == null:
			return

func addAmbush(Rambusher:vojnikClass, Rvictims:Array[layerClass], Rblockers:Array[layerClass], Rlesson:tutorialStepClass = null)->void: ##event_ambush가 부름
	ambushes.append({"who": Rambusher, "victims": Rvictims.duplicate(), "blockers": Rblockers.duplicate(), "lesson": Rlesson})

func isHeld(Rlayer:layerClass)->bool: ##아군이 있나
	return playerFaction.vojniks.any(func(i): return i.getLayer() == Rlayer)

func getAmbushCover(Rwho:vojnikClass, Rvictim:vojnikClass)->coverClass: ##숨은 칸에서, 맞을 사람 쪽의 빈 자리
	var best:coverClass = Rwho.cover
	for i in Rwho.getLayer().covers:
		var to:Vector3 = Rvictim.global_position
		if i.slot == null and (best.slot != null or i.global_position.distance_to(to) < best.global_position.distance_to(to) - 0.5):
			best = i
	return best

func runAmbushes()->void:
	for i in ambushes.duplicate():
		var targets:Array[vojnikClass] = playerFaction.vojniks.filter(func(v): return i.victims.has(v.getLayer()))
		if targets.is_empty():
			continue
		ambushes.erase(i)
		var who:vojnikClass = i.who
		who.cover = getAmbushCover(who, targets[0])
		who.spawnTurn = turnCount
		who.faction.spawnFor(turnCount)
		if not who in who.faction.vojniks or (not i.blockers.is_empty() and i.blockers.all(isHeld)): ##자리가 없거나, 양쪽을 지키고 있어 들킴
			continue
		targets = targets.filter(who.canShoot)
		if targets.is_empty():
			continue
		var open:Array[vojnikClass] = targets.filter(func(v): return not v.isCoveredFrom(who.getLayer())) ##엄폐가 안 되는 쪽을 내준 사람부터
		var target:vojnikClass = targets.pick_random() if open.is_empty() else open.pick_random()
		lastAmbusher = who
		get_parent().interface.viewportAssembly.setCursor(target.getLayer())
		await get_parent().interface.viewportAssembly.waitStill() ##쏘는 것을 놓치지 않게
		await get_tree().create_timer(0.25).timeout
		if pack == null:
			return
		ambushCount += 1
		lastVictim = target.getLayer()
		if i.lesson != null and not taught.has(i.lesson):
			taught.append(i.lesson)
			lessons.append(i.lesson)
		if who.role == vojnikClass.roles.GUNNER:
			await who.burst(target)
		else:
			await who.shoot(target, true)
		if pack == null:
			return

func getEnemyFactions()->Array[factionClass]:
	var enemies:Array[factionClass] = []
	for i in pack.factions.values():
		if i != playerFaction:
			enemies.append(i)
	return enemies

func isLocked()->bool: ##지금 클릭을 받으면 안 되나
	return busy or phase != phases.PLAYER or pack == null

func rollTurn()->void: ##"행동 종료" 버튼이 부름
	if isLocked():
		return
	select(null)
	phase = phases.ENEMY
	await support.endTurn()
	if pack == null: ##쏘는 도중에 전투가 끝남
		return
	await explodeGrenades()
	if pack == null:
		return
	for i in playerFaction.vojniks: ##적이 움직였을 수 있으니 방향을 다시 잡고, 적 턴에는 안 바꿈
		i.adjustDirection()
	await runAmbushes()
	if pack == null:
		return
	for i in getEnemyFactions():
		await i.runTurn()
		if pack == null: ##적 턴 도중에 전투가 끝남
			return
	finishTurn()

func finishTurn()->void:
	turnCount += 1
	for i in pack.factions.values():
		i.startTurn()
		i.spawnFor(turnCount)
	support.startTurn()
	var events:battleEventManagerClass = get_parent().eventManager
	events.checkTriggers() ##이벤트로 나온 적도 예고에 끼도록 먼저 검사
	if events.run == false: ##여기서 이기거나 짐
		return
	for i in getEnemyFactions():
		i.planTurn(turnCount)
	phase = phases.PLAYER
	soundClass.play("turn")
	refreshTints()
	S_turnStarted.emit(turnCount)
	for i in lessons:
		get_parent().interface.hud.tutorial.start(i)
	lessons.clear()

func onVojnikClicked(Rvojnik:vojnikClass)->void:
	if isLocked():
		return
	if Rvojnik.faction == playerFaction:
		select(Rvojnik)
	elif selected != null and not selected.acted:
		if selected.canShoot(Rvojnik):
			orderShoot(selected, Rvojnik)
		else:
			selected.popText(selected.whyCannotShoot(Rvojnik))

func onCoverClicked(Rcover:coverClass)->void:
	if isLocked() or selected == null or selected.acted:
		return
	if selected.canMoveTo(Rcover):
		orderMove(selected, Rcover)

func orderMove(Rvojnik:vojnikClass, Rcover:coverClass)->void:
	busy = true
	Rvojnik.acted = true
	await Rvojnik.moveTo(Rcover)
	busy = false
	refreshTints()

func orderShoot(Rvojnik:vojnikClass, Rtgt:vojnikClass)->void:
	busy = true
	Rvojnik.acted = true
	await Rvojnik.shoot(Rtgt, true) ##내 사격은 항상 맞음
	busy = false
	refreshTints()

func select(Rvojnik:vojnikClass)->void:
	if isLocked():
		return
	selected = Rvojnik
	refreshTints()

func refreshTints()->void:
	var active:bool = selected != null and not selected.acted
	for f in pack.factions.values():
		for i in f.vojniks:
			var color:Color = Color.WHITE
			if f == playerFaction:
				if i == selected:
					color = SELECTEDTINT
				elif i.acted:
					color = DONETINT
			elif active and selected.canShoot(i):
				color = TARGETTINT
			i.visual.setTint(color)
	for l in pack.corridor.layers.values():
		for c in l.covers:
			c.visual.setTint(MOVABLETINT if active and selected.canMoveTo(c) else Color.WHITE)

func tempDefeatBattle()->void:
	get_parent().exitBattle()


"""
##planned to operate battle logics
var rootBattle:Node
@export var battle:battleClass
@export var floor:floorClass
var interface:battleInterface ##추후 manager가 생성 및 처리해서 등록하게 바꿀거임
@export var factions:Array[factionClass]
var playerFaction:factionClass ##battle에 정적으로 지정된 걸 받아옴 - 골라야 하는 경우는 어카지
@export var turn:factionClass
@export var turnIndex:int
@export var vojniks:Array[vojnikClass]
@export var inputManagerScene:PackedScene
var inputManager:inputManager

func initialize(RBattle:battleClass, Rfloor:floorClass, Rfactions:Array[factionClass], Rvojniks:Array[vojnikClass])->void:
	inputManager = inputManagerScene.instantiate()
	add_child(inputManager)
	
	battle = RBattle
	battle.manager = self
	interface = battle.interface
	battle.init()
	floor = Rfloor
	
	factions = Rfactions
	for i in factions:
		i.manager = self
	playerFaction = battle.playerFaction
	playerFaction.setPlayer(true)
	vojniks = Rvojniks
	
	#add_child(floor)
	
	for i in vojniks.size():
		add_child(vojniks[i])
		vojniks[i].manager = self ##ruqcla durgkfdl vojnik readyfkd
		
		vojniks[i].visual.update_cover_sorting() ##임시
		
		vojniks[i].iniialize()
		if (vojniks[i].faction == playerFaction) :
			interface.addVojnikInterface(vojniks[i])
	
	setTurn(factions[0])
	
	

func _ready()->void:
	pass

func setTurn(Rfac:factionClass)->void:
	print("turn owner:")
	print(Rfac)
	turn = Rfac
	turnIndex = factions.find(turn)
	interface.turnRolledTo(Rfac)
	##todo -> send signal to new turnowner(to start play turn)

func rollTurn()->void:
	print("turn rolled")
	turnIndex += 1
	if (turnIndex >= factions.size()):
		turnIndex = 0
	setTurn(factions[turnIndex])
	factions[turnIndex].gainTurn()
	
func order_attack(attacker:vojnikClass, victim:vojnikClass)->String:
	if attacker.useAp(2) == false: return "negative"
	
	attacker.attack(victim, 1) ##원래 할애한 행동량만큼 delta를 보내야하는데 일단 1로 함
	return "positive" ##나중에 공격 못하는 상태이상 넣을 때 코드 바꿔야함. 위에줄에 if넣어서 != "negative"
##func order_move(mover:vojnikClass, ToCover:coverClass)->String:
##func order_move(mover:vojnikClass, result:Dictionary)->String:
func order_move(mover:vojnikClass, ToCover:coverClass, dir:bool)->String:
	#if mover.useAp(1) == false: return "negative"
	if mover.ap - 1 < 0:
		return "negative"
	
	if (mover.move(ToCover, dir) == "positive"):
		mover.useAp(1) 
		return "positive"
	return "negative"
	
func removeVojnik(Rvojnik:vojnikClass)->void:
	battle.removeVojnik(Rvojnik)
	if (vojniks.has(Rvojnik) == true):
		vojniks.erase(Rvojnik)

func unloadAll()->void:
	await floor.unloadAll()
	for i in vojniks:
		if(i != null): await i.unload()
	for i in factions:
		await i.unload()
		
	await battle.unload()
	call_deferred("queue_free")

func _process(delta)->void:
	pass
	
func tempDefeatBattle():
	get_parent().exitBattle()
	
func endBattle()->void:
	battle.interface.showEndWindow()
"""
