extends Node
var floor:floorClass
var receivedFloorPath:String
var vojniks:Array[vojnikClass]

func _init(Rpath:String, Rvojniks:Array[vojnikClass]):
	receivedFloorPath = Rpath
	vojniks = Rvojniks

func _ready():
	var loadedScene = load(receivedFloorPath)
	floor = loadedScene.instantiate()
	add_child(floor)
	
	for i in vojniks.size() - 1:
		add_child(vojniks[i])
	
