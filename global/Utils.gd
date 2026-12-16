extends Node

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
