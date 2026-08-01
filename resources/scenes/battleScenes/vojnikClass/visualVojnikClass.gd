extends Node3D
class_name visualVojnikClass
@export var sprite:Sprite3D
@export var vojnik:vojnikClass
func _ready():
	print("vojnik(visual ready): ", vojnik)
func init():
	vojnik = get_parent()
	print("vojnik(visual init): ", vojnik)
func redded(): ##원래 빨개져야하는데 임시로
	sprite.set_scale(Vector3(1.2, 1.2, 1.2))
func unredded():
	sprite.set_scale(Vector3(1, 1, 1))
	
