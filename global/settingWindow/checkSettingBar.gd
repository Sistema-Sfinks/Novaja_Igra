extends settingBar
class_name checkSettingBar
@onready var check:CheckBox = $"%check"

@export var setting:boolSettingResource

func _ready()->void:
	super()
	check.toggled.connect(noticeChanged)

func setState(isTrue:bool):
	check.button_pressed = isTrue
	
func noticeChanged(toggled)->void:
	setting.setValue(toggled)
	
func loadSetting()->void:
	check.button_pressed = setting.getValue()
