extends Camera3D

var originalPosition:Vector3 = Vector3(0, 0, 0)
const offset:Vector3 = Vector3()
const maxDistance:float = 5

func setPosition(Rvec:Vector3)->void:
	originalPosition = Rvec
	
func _process(delta):
	
