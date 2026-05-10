extends Node
class_name layerClass
@export var layerName:String
@export var layerNum:int
@export var covers:Array[coverClass]
@export var vojniks:Array[vojnikClass]
func Layer_someoneMoves(mover:vojnikClass, fromLayer:layerClass):
	for j in vojniks.size() - 1:
		##vojniks[i].
		pass##피아, 사거리 확인하고 확률에 따라 공격하는 코드 넣기
