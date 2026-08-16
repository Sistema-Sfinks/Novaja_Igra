extends Node3D
class_name visualCoverClass
@export var spriteBack:Sprite3D ##아군 기준 플레이어가 보통 바라보게되는 방향
@export var spriteFront:Sprite3D ##그 반대
@export var actual:coverClass
@export var area:Area3D

func _ready()->void:
	deactivateArea()

func activateArea()->void:
	area.enable()
func deactivateArea()->void:
	area.disable()

func blued()->void: ##원래 파래져야하는데 임시로
	spriteBack.set_scale(Vector3(1.2, 1.2, 1.2))
	spriteFront.set_scale(Vector3(1.2, 1.2, 1.2))
	
func unblued()->void:
	spriteBack.set_scale(Vector3(1, 1, 1))
	spriteFront.set_scale(Vector3(1, 1, 1))
