extends boolSettingResource
class_name fullscreenSetting

const default:bool = false

func getDefault()->bool:
	return default

func apply()->void:
	GraphicManager.setFullscreen(toggle)
	return
	
