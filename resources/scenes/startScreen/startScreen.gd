extends Node

func _ready()->void:
	Global.startFadeOut(0.5)
	

func _on_setting_button_pressed()->void:
	Global.showSettingWindow()


func _on_exit_button_pressed()->void:
	get_tree().quit()
