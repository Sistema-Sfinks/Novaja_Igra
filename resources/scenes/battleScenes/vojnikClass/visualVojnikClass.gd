extends Node3D
class_name visualVojnikClass
@export var sprite:Sprite3D
@export var actual:vojnikClass #원래 이름이 vojnik이었는데 raycast시 모든 객체에 대한 일관성 위해 actual됨. vojnik이름으로 오류나면 확인
func _ready()->void:
	print("vojnik(visual ready): ", actual)
func init()->void:
	#actual = get_parent()
	print("vojnik(visual init): ", actual)
func redded()->void: ##원래 빨개져야하는데 임시로
	sprite.set_scale(Vector3(1.2, 1.2, 1.2))
func unredded()->void:
	sprite.set_scale(Vector3(1, 1, 1))
	
