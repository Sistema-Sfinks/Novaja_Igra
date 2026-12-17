@abstract
extends settingResource
class_name floatSettingResource

var value:float

func setValue(Rvalue:float):
	value = Rvalue
	apply()

func getValue()->float:
	return value
