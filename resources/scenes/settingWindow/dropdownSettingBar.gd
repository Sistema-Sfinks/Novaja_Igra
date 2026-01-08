extends HBoxContainer
@onready var dropdown = $dropdown

func addItem(receivedVector:Vector2i):
	dropdown.add_item(str(receivedVector.x) + "x" + str(receivedVector.y))
	
func stringToVector2i(receivedString) -> Vector2i:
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

func noticeChange(index):
	var newVector = stringToVector2i(dropdown.get_item_text(index))
	Global.settingWindow.setResolution(newVector)

func _on_dropdown_item_selected(index):
	noticeChange(index)
