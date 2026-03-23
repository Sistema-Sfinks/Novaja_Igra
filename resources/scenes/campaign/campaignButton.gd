extends Control

var myFieldNumber:int = 0
var myFieldName:String = "캠페인버튼플레이스홀더"
var campaign:Node

#func activeStrategy():
	#campaign.startStrategy(myCampaignNumber)
func activeField():
	campaign.startField(myFieldName)
	
func _on_texture_button_pressed():
	#activeStrategy()
	activeField()
