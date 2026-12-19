extends Node
class_name battleClass

@onready var corridor:corridorClass = $"%corridor" ##일단 정적으로 해놓음

var factions:Dictionary[int, factionClass]
@export var playerFactionKey:int = -1

var triggers:Array[triggerClass]

func _ready()->void:
	var cntFac:int = 0
	var childs:Array[Node] = get_children()
	for i in childs:
		if i is factionClass:
			factions[cntFac] = i
			cntFac += 1
		elif i is triggerClass:
			triggers.append(i)
	if playerFactionKey == -1:
		playerFactionKey = 0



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
