extends Node
class_name layerClass
@export var layerName:String
@export var layerNum:int
@export var layerPos:float
@export var covers:Array[coverClass]
@export var vojniks:Array[vojnikClass]
@export var junction:layerClass
func Layer_someoneMoves(mover:vojnikClass, delta:float, fromLayer:layerClass):
	for i in vojniks.size() - 1:
		vojniks[i].counterAttack(mover, delta, fromLayer)
