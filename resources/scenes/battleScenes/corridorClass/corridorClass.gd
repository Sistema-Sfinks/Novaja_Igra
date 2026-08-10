extends Node
class_name corridorClass
##var vojniks:Array[vojnikClass] someonemoves에서 쓸 vojnik배열은 각 레이어에
@export var layers:Array[layerClass]
@export var orient:Vector3 ##0이x1이y2가z<-아님 int시절흔적. 지금은 60분법벡터3임
func someoneMoves(mover:vojnikClass, delta:float, fromLayer:layerClass)->void:
	for i in layers.size():
		layers[i].Layer_someoneMoves(mover, delta, fromLayer)

func unload()->void:
	for i in layers:
		layers[i].unload()
	call_deferred("queue_free")
