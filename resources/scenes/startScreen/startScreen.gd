extends Node

func _ready()->void:
	$canvasLayer.startFadeOut(0.5)
	
func _on_enter_main_menu_button_pressed()->void:
	Global.toMainMenu()
	

func _on_setting_button_pressed()->void:
	Global.showSettingWindow()


func _on_exit_button_pressed()->void:
	get_tree().quit()
