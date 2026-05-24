extends HBoxContainer
class_name checkSettingBar

@onready var check = $check
var myConnectedFunc:Callable

func setState(isTrue:bool):
	if (isTrue): setEnable()
	else: setDisable()
func setEnable():
	check.button_pressed = true
func setDisable():
	check.button_pressed = false
	
func noticeChange(toggled):
	myConnectedFunc.call(toggled)

func _on_check_toggled(toggled_on):
	noticeChange(toggled_on)
