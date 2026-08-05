extends Node

class_name battleManager
##planned to operate battle logics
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

func initialize(RBattle:battleClass, Rfloor:floorClass, Rfactions:Array[factionClass], Rvojniks:Array[vojnikClass]):
	inputManager = inputManagerScene.instantiate()
	add_child(inputManager)
	
	battle = RBattle
	battle.manager = self
	battle.init()
	floor = Rfloor
	
	factions = Rfactions
	playerFaction = battle.playerFaction
	vojniks = Rvojniks
	
	#add_child(floor)
	interface = battle.interface
	
	for i in vojniks.size():
		add_child(vojniks[i])
		if (vojniks[i].faction == playerFaction) :
			interface.addVojnikInterface(vojniks[i])
	
	setTurn(factions[0])
	
	

func _ready():
	pass

func setTurn(Rfac:factionClass):
	turn = Rfac
	turnIndex = factions.find(turn)
	##todo -> send signal to new turnowner(to start play turn)

func rollTurn():
	turnIndex += 1
	if (turnIndex >= factions.size()):
		turnIndex = 0
	setTurn(factions[turnIndex])
	
func order_attack(attacker:vojnikClass, victim:vojnikClass):
	attacker.attack(victim, 1) ##원래 할애한 행동량만큼 delta를 보내야하는데 일단 1로 함
	
func unloadAll():
	await floor.unload()
	for i in vojniks:
		if(vojniks[i] != null): await vojniks[i].unload()
	for i in factions:
		await factions[i].unload()
	call_deferred("queue_free")

func _process(delta):
	pass
	
