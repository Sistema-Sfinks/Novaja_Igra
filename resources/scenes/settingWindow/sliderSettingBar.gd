extends HBoxContainer
class_name sliderSettingBar

@onready var slider = $slider
var myConnectedFunc:Callable

func setMin(receivedMin):
	slider.min_value = receivedMin

func setMax(receivedMax):
	slider.max_value = receivedMax
	
func setStep(receivedSize):
	slider.step = receivedSize

func enableRounded():
	slider.rounded = true;
	
func disableRounded():
	slider.rounded = false;

func setValue(receivedValue):
	slider.value = receivedValue
	myConnectedFunc.call(receivedValue)

func _on_slider_drag_ended(value_changed):
	setValue(slider.value)
