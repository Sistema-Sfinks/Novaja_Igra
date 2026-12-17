extends settingBar
class_name dropdownSettingBar

@export var setting:arraySettingResource
@onready var dropdown:OptionButton = $"%dropdown"

func _ready()->void:
	super()
	dropdown.item_selected.connect(noticeSelected)

func noticeSelected(index)->void:
	setting.apply(index)

func loadSetting()->void:
	var array:Array = setting.getArray()
	for i in array:
		dropdown.add_item(str(array[i]))
	dropdown.select(setting.index)
