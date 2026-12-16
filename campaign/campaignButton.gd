extends Control

@export var myFieldNumber:int = 0
@export var myFieldName:String = "캠페인버튼플레이스홀더"
@export var battlePath:String
@export var campaign:Node


#func activeStrategy():
	#campaign.startStrategy(myCampaignNumber)
func activeField()->void:
	campaign.startField(battlePath)
	
func _on_texture_button_pressed()->void:
	#activeStrategy()
	activeField()
