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
@export var vojnik:vojnikClass


func unload():
	call_deferred("queue_free")

var on_vojnikEntered:Array[Callable]
func vojnikEntered(Rvojnik:vojnikClass):
	for i in on_vojnikEntered.size():
		on_vojnikEntered[i].call()

func setPosition(Rx:float, Ry:float, Rz:float):
	var temp:Vector3 = Vector3(Rx, Ry, Rz)
	set_position(temp)
