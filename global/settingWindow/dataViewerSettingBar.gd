extends settingBar
class_name dataViewerSettingBar

@onready var valueLabel:Label = $"%valueLabel"

func _ready()->void:
	super()
	GraphicManager.on_setResolution.connect(loadSetting)
	GraphicManager.on_setFullscreen.connect(loadSetting)

func setValueLabel(Rthing:Variant)->void:
	valueLabel.text = type_convert(Rthing, TYPE_STRING)
	##print(Rthing, "가 Dviewerbar에서받아온거임")
	
func loadSetting()->void:
	valueLabel.text = str(DisplayServer.window_get_size())
