extends Node

const campaignButtonUid:String = "uid://c2ubu1yhlxrkt"
@onready var actualField = $CanvasLayer/MarginContainer/VBoxContainer/ScrollContainer/actualField

func _ready()->void:
	Global.startFadeOut(0.5)
	
	var campaignButtonScene = preload(campaignButtonUid)
	
	##임시로 테스트용 버튼 생성
	#var testButton = campaignButtonScene.instantiate()
	#testButton.campaign = self
	##testButton.myCampaignNumber = 0
	#testButton.myFieldNumber = 0
	#testButton.myFieldName = "버튼캠페인지정자플홀"
	#actualField.add_child(testButton)
	
	
#func startStrategy(receivedNumber):
	###아직 번호 보내는 거 구현안됨. 테스트용 코드
	#Global.toStrategy()
func startField(receivedPath)->void:
	Global.toField(receivedPath)

func _on_back_button_pressed()->void:
	##Global.to_PreviousScene_() ##전투서 나오면 큰일발생
	Global.toMainMenu()
