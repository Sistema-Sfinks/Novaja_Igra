extends Node

const campaignButtonUid:String = "uid://c2ubu1yhlxrkt"
@onready var actualField = $CanvasLayer/MarginContainer/VBoxContainer/ScrollContainer/actualField
@export var tmpbtn1:Control
@export var tmpbtn2:Control
@export var tmpbtn3:Control

func _ready()->void:
	#Global.startFadeOut(0.5) #global에서 loadscnen이나 popscene할때 차피 하게돼있음
	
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
	
func startField(receivedPath:String)->void:
	#Global.toField(receivedPath)
	var battleScene = ResourceLoader.load(receivedPath)
	var battleInstance:battleClass = battleScene.instantiate()
	await Global.loadScene(ResourceLoader.load("uid://rm7usrkkpdm6"))
	Global.currentScene.loadBattle(battleInstance)
	
func _enter_tree():
	chkProgress()
	
func chkProgress():
	if Global.stg1:
		tmpbtn2.visible = true
	else:
		tmpbtn2.visible = false
	if Global.stg2:
		tmpbtn3.visible = true
	else:
		tmpbtn3.visible = false
