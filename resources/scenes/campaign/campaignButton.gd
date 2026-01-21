extends Control

var myCampaignNumber:int = 0
var campaign:Node

func activeStrategy():
	campaign.startStrategy(myCampaignNumber)
	
func _on_texture_button_pressed():
	activeStrategy()
