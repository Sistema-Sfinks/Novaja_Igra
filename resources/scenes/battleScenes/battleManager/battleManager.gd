extends Node
var floor:floorClass
var receivedFloorPath:String

func _init(Rpath:String):
	receivedFloorPath = Rpath

func _ready():
	var loadedScene = load(receivedFloorPath)
	floor = loadedScene.instantiate()
	add_child(floor)
