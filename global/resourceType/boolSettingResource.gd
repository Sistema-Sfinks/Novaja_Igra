@abstract
extends settingResource
class_name boolSettingResource

var toggle:bool

func setValue(Rvalue:bool):
	toggle = Rvalue
	apply()

func getValue()->bool:
	return toggle
