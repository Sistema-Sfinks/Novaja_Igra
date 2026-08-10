extends Node

@onready var settingButton = $canvasLayer/interface/marginContainer/vBoxContainer/upsideHBoxContainer/AspectRatioContainer/settingButton
@onready var campaignButton = $canvasLayer/interface/marginContainer/vBoxContainer/downsideHBoxContainer/gridContaner/campaignButton
@onready var deckButton = $canvasLayer/interface/marginContainer/vBoxContainer/downsideHBoxContainer/gridContaner/deckButton
@onready var statisticsButton = $canvasLayer/interface/marginContainer/vBoxContainer/downsideHBoxContainer/gridContaner/statisticsButton

func _ready()->void:
	Global.startFadeOut(0.5)
	settingButton.myConnectedFunc = Callable(self, "showSettingWindow")
	campaignButton.myConnectedFunc = Callable(Global, "toCampaign")
	deckButton.myConnectedFunc = Callable(Global, "toDeckOrganizationScene")
	statisticsButton.myConnectedFunc = Callable(Global, "toStatistics")

func showSettingWindow()->void:
	Global.showSettingWindow()
	
