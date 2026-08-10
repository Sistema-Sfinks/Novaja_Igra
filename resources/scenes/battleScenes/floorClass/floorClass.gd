extends Node
class_name floorClass
@export var floorName:String
@export var corridors:Array[corridorClass]
##@export var vojniks:Array[vojnikClass]

func unloadAll()->void:
	for i in corridors:
		corridors[i].unload()
	call_deferred("queue_free")
