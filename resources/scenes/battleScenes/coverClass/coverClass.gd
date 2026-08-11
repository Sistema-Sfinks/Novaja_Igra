extends Node3D
class_name coverClass
@export var coverName:String
@export var protectionFactor:distribution = distribution.new({
	"head":0.2,
	"thorax":0.5,
	"stomach":0.5,
	"armR":0.2,
	"armL":0.2,
	"legR":0.6,
	"legL":0.6
})
@export var layer:layerClass
@export var vojnikBack:vojnikClass ##플레이어 시점에서 뒤쪽
@export var vojnikFront:vojnikClass ##그 반대


func unload()->void:
	call_deferred("queue_free")

var on_vojnikEntered:Array[Callable]
func vojnikEntered(Rvojnik:vojnikClass)->void:
	vojnik = Rvojnik
	if (layer.vojniks.has(Rvojnik) == false) :
		layer.vojniks.append(Rvojnik)
	for i in on_vojnikEntered.size():
		on_vojnikEntered[i].call()
var on_vojnikExited:Array[Callable]
func vojnikExited()->void:
	print("vojnik exited")
	for i in on_vojnikExited.size():
		on_vojnikExited[i].call()
	if (vojnik.layer != layer):
		layer.vojniks.erase(vojnik)
	vojnik = null
	
var on_vojnikDied:Array[Callable]
func vojnikDied()->void:
	print("layer's vojnik died")
	for i in on_vojnikDied.size():
		on_vojnikDied[i].call()
	
	layer.vojniks.erase(vojnik)
	vojnik = null
	

func setPosition(Rx:float, Ry:float, Rz:float)->void:
	var temp:Vector3 = Vector3(Rx, Ry, Rz)
	set_position(temp)
