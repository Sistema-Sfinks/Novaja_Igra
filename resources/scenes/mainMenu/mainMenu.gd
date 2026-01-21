extends Node

@onready var settingButton = $canvasLayer/interface/marginContainer/vBoxContainer/upsideHBoxContainer/AspectRatioContainer/settingButton

func _ready():
	Global.startFadeOut(0.5)
	settingButton.myConnectedFunc = Callable(self, "showSettingWindow")	

func showSettingWindow():
	Global.showSettingWindow()
	
	
