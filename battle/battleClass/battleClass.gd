extends Node
class_name battleClass

@onready var corridor:corridorClass = $"%corridor" ##일단 정적으로 해놓음

var factions:Dictionary[int, factionClass]
@export var playerFactionKey:int = -1

var triggers:Array[battleTriggerClass]

var cutScenes:Dictionary[StringName, cutSceneClass]

func _ready()->void:
	var cntFac:int = 0
	var childs:Array[Node] = get_children()
	for i in childs:
		if i is factionClass:
			factions[cntFac] = i
			cntFac += 1
		elif i is battleTriggerClass:
			triggers.append(i)
		elif i is cutSceneClass:
			cutScenes[i.name] = i
	if playerFactionKey == -1:
		playerFactionKey = 0
	initializeVojniks()
		
func initializeVojniks()->void:
	for i in factions.values():
		i.initializeVojniks()

func detachTriggers()->void:
	for i in triggers:
		remove_child(i)
		
func detachCutScene()->void:
	for i in cutScenes.values():
		remove_child(i)

"""
@export var vojniks:Array[vojnikClass]
@export var manager:battleManager
@export var interface:battleInterface 
@export var viewportAssembly:subViewportAssembly
@export var myCutScene:cutSceneClass
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	##pass # Replace with function body.
	##임시
	#interface._manager = manager
	#print("manager(battleClass): ", manager)
	#print("manager(대입후): ", interface._manager)
	myCutScene.visible = true
	
func init() -> void:
	interface._manager = manager
	print("manager(battleClass): ", manager)
	print("manager(대입후): ", interface._manager)
	viewportAssembly.setManager(manager)
	viewportAssembly.initialize()

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
	
func removeVojnik(Rvojnik:vojnikClass)->void:
	if (vojniks.has(Rvojnik) == true):
		vojniks.erase(Rvojnik)

func unload()->void:
	await viewportAssembly.unload()
	call_deferred("queue_free")
"""
