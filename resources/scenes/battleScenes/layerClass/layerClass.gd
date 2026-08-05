extends Node3D
class_name layerClass
@export var corridor:corridorClass
@export var layerName:String
@export var layerNum:int
##@export 
##var layerPos:float
@export var covers:Array[coverClass]
@export var vojniks:Array[vojnikClass]
@export var junction:layerClass
##@export var coordinate:Vector2 실제xyz로 대체하기로 함

func _ready():
	pass
	#layerPos = position[corridor.orient]
	##adjustCovers()
	
##### 일단 그냥 battleclass에서 일일히 위치 조정하기
func adjustCovers():
	if (covers.size() <= 0): return
	#var gap = 1920 / covers.size()
	var gap:float = 20 / (covers.size() + 3)
	for i in covers.size(): ##미완성. 복도의 방향도 고려해야함
		covers[i].setPosition(gap * (i * 2 + 1) - 10, 0, 0)
####

func Layer_someoneMoves(mover:vojnikClass, delta:float, fromLayer:layerClass):
	for i in vojniks.size():
		vojniks[i].counterAttack(mover, delta, fromLayer)
		
func unload():
	for i in covers:
		covers[i].unload()
	call_deferred("queue_free")
