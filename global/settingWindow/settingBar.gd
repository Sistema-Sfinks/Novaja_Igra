@abstract
extends HBoxContainer
class_name settingBar
@onready var nameLabel:Label = $"%propertyName"

@export var propertyName:String

func _ready()->void:
	nameLabel.text = propertyName

@abstract func loadSetting()
