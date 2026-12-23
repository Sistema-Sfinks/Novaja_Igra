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
	for i in playerFaction.vojniks:
		var gauge:coverGaugeClass = coverGaugeClass.new()
		i.add_child(gauge)
		gauge.setup(i)
	for i in getEnemyFactions():
		i.planTurn(turnCount)

func finish()->void: ##battle.gd의 unloadBattle이 부름
	selected = null
	busy = false ##쏘는 도중에 전투가 끝나면 true로 남기 때문
	pack = null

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
	support.aiming = false
	phase = phases.ENEMY
	for i in playerFaction.vojniks: ##적이 움직였을 수 있으니 방향을 다시 잡고, 적 턴에는 안 바꿈
		i.adjustDirection()
	for i in getEnemyFactions():
		await i.runTurn()
		if pack == null: ##적 턴 도중에 전투가 끝남
			return
	finishTurn()

func finishTurn()->void:
	turnCount += 1
	for i in pack.factions.values():
		i.startTurn()
	await support.startTurn() ##새로 나오는 적과 예고보다 먼저
	if pack == null:
		return
	for i in pack.factions.values():
		i.spawnFor(turnCount)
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

func onVojnikClicked(Rvojnik:vojnikClass)->void:
	if isLocked():
		return
	if Rvojnik.faction == playerFaction:
		select(Rvojnik)
	elif selected != null and not selected.acted:
		if selected.canShoot(Rvojnik):
			orderShoot(selected, Rvojnik)
		else:
			Rvojnik.popText("못 쏨")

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
