extends Node3D
class_name layerClass
@export var corridor:corridorClass
@export var layerName:String
@export var layerNum:int
##@export 
var layerPos:float
@export var covers:Array[coverClass]
@export var vojniks:Array[vojnikClass]
@export var junction:layerClass
##@export var coordinate:Vector2 실제xyz로 대체하기로 함

func _ready():
	layerPos = position[corridor.orient]

func Layer_someoneMoves(mover:vojnikClass, delta:float, fromLayer:layerClass):
	for i in vojniks.size() - 1:
		vojniks[i].counterAttack(mover, delta, fromLayer)

func unload():
	for i in covers:
		covers[i].unload()
	call_deferred("queue_free")
