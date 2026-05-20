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

func unload():
	call_deferred("queue_free")
