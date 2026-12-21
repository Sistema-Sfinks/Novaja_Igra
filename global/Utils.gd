extends Node

func getZXDegree(From:Node3D,To:Node3D, fromOffset:Vector3 = Vector3.ZERO)->float:
	var front:Vector3 = -From.basis.z
	var orientV:Vector3 = To.position - (From.position - fromOffset)
	front.y = 0
	orientV.y = 0
	
	if front.is_zero_approx() or orientV.is_zero_approx():
		return 0.0
		
	var angleRad = front.signed_angle_to(orientV, Vector3.UP)
	return rad_to_deg(angleRad)


'''
func expNormalizeV2(v: Vector2, k: float = 1.0) -> Vector2:
	var l := v.length()
	return Vector2.ZERO if is_zero_approx(l) else v * ((1.0 - exp(-k * l)) / l)
func expNormalizeSquareV2(v: Vector2, k: float = 1.0) -> Vector2:
	var l := v.length_squared()
	return Vector2.ZERO if is_zero_approx(l) else v * ((1.0 - exp(-k * l)) / l)

func expNormalizeV3(v: Vector3, k: float = 1.0) -> Vector3:
	var l := v.length()
	return Vector3.ZERO if is_zero_approx(l) else v * ((1.0 - exp(-k * l)) / l)
func expNormalizeSquareV3(v: Vector3, k: float = 1.0) -> Vector3:
	var l := v.length_squared()
	return Vector3.ZERO if is_zero_approx(l) else v * ((1.0 - exp(-k * l)) / l)
'''


"""
func stringToVector2i(receivedString:String)->Vector2i:
	var newVector = Vector2i(0, 0)
	var encounteredX:bool = false
	for i in range(0, receivedString.length(), 1):
		if (receivedString[i] == 'x'):
			encounteredX = true
		else :
			if (!encounteredX):
				newVector.x *= 10
			else:
				newVector.y *= 10
			if (!encounteredX):
				newVector.x += int(receivedString[i])
			else:
				newVector.y += int(receivedString[i])
	return newVector

func vector2iToString(RVector2i)->String:
	return (str(RVector2i.x) + "x" + str(RVector2i.y))
"""
