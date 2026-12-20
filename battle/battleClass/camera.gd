extends Camera3D

const maxDistance:float = 5

var targetPosition:Vector3 = Vector3.ZERO
var originalPosition:Vector3 = Vector3.ZERO
var offset:Vector3 = Vector3.ZERO

func setOriginalPosition(Rvec:Vector3)->void:
	originalPosition = Rvec
	
func adjustSweighPosition()->void:
	var mouse:Vector2 = get_viewport().get_mouse_position()
	var converted:Vector3 = Vector3(mouse.x, mouse.y, 0)
	targetPosition += basis * converted
	
func randomOffsetVector()->Vector3:
	var randval:float = Global.Random.randf_range(0, maxDistance)
	var newoffset:Vector3 = Vector3.ZERO
	
	
func _process(delta):
	targetPosition = originalPosition
	adjustSweighPosition()
	var amt:Vector3 = targetPosition - position
	position += amt / 2
	
	
