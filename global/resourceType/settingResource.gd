@abstract
extends Resource
class_name settingResource

@export var settingName:String

@abstract func apply()

@abstract func setValue(Rvalue)

@abstract func getDefault()
