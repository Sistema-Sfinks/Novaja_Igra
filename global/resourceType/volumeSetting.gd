extends floatSettingResource
class_name volumeSetting

const default:float = 2

func getDefault()->bool:
	return default

func apply()->void:
	AudioManager.setVolume(value)
	return
	
