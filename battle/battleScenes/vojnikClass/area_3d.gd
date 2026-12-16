extends Area3D

##@export var asdf:visualVojnikClass ##아래거 원래 임시로 쓰던 이름
@export var visual:Node3D
@export var collisionShape:CollisionShape3D

func enable()->void:
	collisionShape.set_deferred("disabled", false)
func disable()->void:
	collisionShape.set_deferred("disabled", true)
