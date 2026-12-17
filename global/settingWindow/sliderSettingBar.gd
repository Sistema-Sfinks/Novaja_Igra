extends HBoxContainer
class_name sliderSettingBar

@export var propertyName:String
@export var nameLabel:Label
@export var slider:HSlider
signal Mysignal

func _ready()->void:
	nameLabel.text = propertyName
	slider.drag_ended.connect(_noticeChanged)
	
func setMin(receivedMin)->void:
	slider.min_value = receivedMin

func setMax(receivedMax)->void:
	slider.max_value = receivedMax
	
func setStep(receivedSize)->void:
	slider.step = receivedSize

func enableRounded()->void:
	slider.rounded = true;
	
func disableRounded()->void:
	slider.rounded = false;

func setValue(receivedValue)->void:
	slider.value = receivedValue
	noticeChanged(receivedValue)
	
func _noticeChanged(Rchanged:bool)->void:
	if Rchanged: noticeChanged(slider.value)
	
func noticeChanged(receivedValue)->void:
	Mysignal.emit(receivedValue)
