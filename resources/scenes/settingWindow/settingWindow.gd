extends Control

@onready var actualContainer = $settingMarginContainer/actualSettingVBoxContainer
@onready var resolutionBar = $settingMarginContainer/actualSettingVBoxContainer/resolutionDropdownSettingBar
@onready var fullscreenBar = $settingMarginContainer/actualSettingVBoxContainer/fullscreenSettingBar
@onready var volumeBar = $settingMarginContainer/actualSettingVBoxContainer/volumeSliderSettingBar

var resolution:Vector2i = Vector2i(1152, 648)
var fullscreen:bool = false
var volume:float = 2

func _ready():
	Global.settingWindow = self
	hideSelf()
	resolutionBar.myConnectedFunc = Callable(GraphicManager, "setResolution")
	GraphicManager.on_addResolution.append(Callable(resolutionBar, "reloadItems"))
	volumeBar.myConnectedFunc = Callable(self, "setVolume")
	fullscreenBar.myConnectedFunc = Callable(GraphicManager, "setFullscreen")
	loadSettingList()
	
func setVolume(value):
	AudioServer.set_bus_volume_linear(0, value)
	volume = value
	Global.volume = volume

func loadSettingList():
	if (!Global.setingInitialized):
		var organizationFile = FileAccess.open(Global.settingOrganizationPath, FileAccess.READ)
		var organizationText = organizationFile.get_as_text()
		organizationFile.close()
		var organizationJson:JSON = JSON.new()
		if (organizationJson.parse(organizationText) == OK):
			volume = organizationJson.data.volume.value ##초기설정
			volumeBar.setMax(30)
			volumeBar.setValue(volume)
			
			resolution.x = organizationJson.data.resolution.dropdownArray[organizationJson.data.resolution.value][0]
			resolution.y = organizationJson.data.resolution.dropdownArray[organizationJson.data.resolution.value][1]
			GraphicManager.setResolution(resolution)
			for i in range(0, organizationJson.data.resolution.dropdownArray.size(), 1):
				var newVector2i:Vector2i
				newVector2i.x = organizationJson.data.resolution.dropdownArray[i][0]
				newVector2i.y = organizationJson.data.resolution.dropdownArray[i][1]
				GraphicManager.addResolution(newVector2i)
			resolutionBar.dropdown.selected = organizationJson.data.resolution.value
			
			fullscreen = organizationJson.data.fullscreen.value
			fullscreenBar.setState(fullscreen)
			
		else :
			print("error during parsing organization JSON")
		
		var fileFile = FileAccess.open(Global.settingFilePath, FileAccess.READ_WRITE) ##이것들도 예외처리 코드 짜놔야함
		var fileText = fileFile.get_as_text()
		var fileJson:JSON = JSON.new()
		
		Global.setingInitialized = true
	else:
		##Global에서 volume, resolution 불러옴
		volume = Global.volume
		resolution = Global.resolution
	
func showSelf():
	visible = true
func hideSelf():
	visible = false


func _on_back_button_pressed():
	hideSelf()
