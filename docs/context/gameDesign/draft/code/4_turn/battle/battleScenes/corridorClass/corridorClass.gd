extends Node
class_name corridorClass

var layers:Dictionary[int, layerClass]
@export var entrance:layerClass
@export var enemyExit:layerClass ##적이 도망치는 뒷문. 비우면 아무도 안 도망침

func _ready()->void:
	var childs:Array[Node] = get_children()
	var Lcnt:int = 0
	for i in childs:
		layers[Lcnt] = i
		Lcnt += 1
	


"""
func someoneMoves(mover:vojnikClass, delta:float, fromLayer:layerClass)->void:
	for i in layers.size():
		layers[i].Layer_someoneMoves(mover, delta, fromLayer)

func unload()->void:
	for i in layers:
		i.unload()
	call_deferred("queue_free")
"""
