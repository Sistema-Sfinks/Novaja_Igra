extends HBoxContainer
class_name checkSettingBar

@export var propertyName:String
@export var nameLabel:Label
@export var check:CheckBox
signal Mysignal

func _ready()->void:
	nameLabel.text = propertyName
	check.toggled.connect(noticeChanged)

func setState(isTrue:bool):
	if (isTrue): setEnable()
	else: setDisable()
func setEnable():
	check.button_pressed = true
func setDisable():
	check.button_pressed = false
	
func noticeChanged(toggled):
	Mysignal.emit(toggled)
