extends HBoxContainer
class_name dataViewerSettingBar

@export var propertyName:String
@export var nameLabel:Label
@export var valueLabel:Label

func _ready()->void:
	nameLabel.text = propertyName

func setValueLabel(Rthing:Variant)->void:
	valueLabel.text = type_convert(Rthing, TYPE_STRING)
	##print(Rthing, "가 Dviewerbar에서받아온거임")
