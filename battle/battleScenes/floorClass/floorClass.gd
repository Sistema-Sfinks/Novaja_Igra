extends Node
class_name floorClass
@export var floorName:String
@export var corridors:Array[corridorClass]

func unloadAll()->void:
	for i in corridors:
		i.unload()
	call_deferred("queue_free")
