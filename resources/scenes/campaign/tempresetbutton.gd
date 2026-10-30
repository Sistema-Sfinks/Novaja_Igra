extends Button
@export var campaign:Node



func _on_pressed():
	Global.stg1 = false
	Global.stg2 = false
	Global.stg3 = false
	campaign.chkProgress()
