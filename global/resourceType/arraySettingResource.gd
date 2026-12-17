@abstract
extends settingResource
class_name arraySettingResource

var index:int

@abstract func getArray()
	
func getIndex()->int:
	return index

@abstract func apply(Ridx:int = 0)
