extends Node
##planned to operate battle logics
@export var battle:battleClass
@export var floor:floorClass
@export var factions:Array[factionClass]
@export var turn:factionClass
@export var turnIndex:int
@export var vojniks:Array[vojnikClass]

func initialize(RBattle:battleClass, Rfloor:floorClass, Rfactions:Array[factionClass], Rvojniks:Array[vojnikClass]):
	battle = RBattle
	floor = Rfloor
	
	factions = Rfactions
	vojniks = Rvojniks
	
	add_child(floor)
	
	for i in vojniks.size() - 1:
		add_child(vojniks[i])
	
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
	
func unloadAll():
	floor.unload()
	for i in vojniks:
		if(vojniks[i] != null): vojniks[i].unload()
	for i in factions:
		factions[i].unload()
	call_deferred("queue_free")

func _process(delta):
	pass
	
