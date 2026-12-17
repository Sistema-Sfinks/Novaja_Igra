extends Control
var bars:Array[settingBar]

func _ready():
	hideSelf()
	var childs:Array[Node] = $"%settingMarginContainer".get_children()
	for i in childs:
		if i is settingBar:
			bars.append(i)
	

func loadSetting():
	
	AudioManager.volume = organizationJson.data.volume.value ##초기설정
	volumeBar.setMax(30)
	volumeBar.setValue(AudioManager.volume)
	
	
	
	fullscreen = organizationJson.data.fullscreen.value
	fullscreenBar.setState(fullscreen)
	

func showSelf():
	loadSetting()
	visible = true
func hideSelf():
	visible = false

@export var actualContainer:VBoxContainer
@export var resolutionBar:dropdownSettingBar
@export var resolutionViewerBar:dataViewerSettingBar
@export var fullscreenBar:checkSettingBar
@export var volumeBar:sliderSettingBar

var fullscreen:bool = false
