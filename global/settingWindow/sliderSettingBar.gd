extends settingBar
class_name sliderSettingBar

@onready var slider:HSlider = $"%slider"

@export var setting:floatSettingResource
@export var minValue:float = 0
@export var maxValue:float = 30

func _ready()->void:
	super()
	nameLabel.text = propertyName
	setMin(minValue)
	setMax(maxValue)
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
	setting.setValue(receivedValue)

func loadSetting()->void:
	slider.value = setting.getValue()
