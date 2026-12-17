extends vector2iArraySettingResource
class_name resolutionSetting

const default:Vector2i = Vector2i(1280, 720)

func getDefault()->Vector2i:
	return default

func setValue(Rvalue:Vector2i)->void:
	index = array.find(Rvalue)
	if index == -1: index = 0
	apply(index)

func apply(Ridx:int = 0)->void:
	GraphicManager.setResolution(array[Ridx])
	return
	
