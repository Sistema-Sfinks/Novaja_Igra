extends Node

func _ready():
	$canvasLayer.startFadeOut(0.5)
	
func _on_enter_main_menu_button_pressed():
	Global.replaceScene(Global.mainMenuUid)
	

func _on_setting_button_pressed():
	pass 
	$canvasLayer/settingWindow.showSelf()


func _on_exit_button_pressed():
	get_tree().quit()
