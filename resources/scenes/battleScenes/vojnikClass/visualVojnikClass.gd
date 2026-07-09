extends Node3D
@export var sprite:Sprite3D
func redded(): ##원래 빨개져야하는데 임시로
	sprite.set_scale(Vector3(1.2, 1.2, 1.2))
func unredded():
	sprite.set_scale(Vector3(1, 1, 1))
	
