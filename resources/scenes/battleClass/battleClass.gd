extends Node
class_name battleClass
@export var floor:floorClass
@export var factions:Array[factionClass]
@export var playerFaction:factionClass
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
