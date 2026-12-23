extends Control

func _ready()->void:
	mouse_filter = Control.MOUSE_FILTER_STOP ##멈춘 동안 창 밖의 전장이 눌리지 않게
	var holder:Label = $MarginContainer/VBoxContainer/Label2 ##"Placeholder" 자리에 도움말을 넣음
	holder.text = ""
	var page:helpPageClass = helpPageClass.new()
	holder.add_child(page)
	page.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	page.offset_left = 28
	page.offset_right = -20
	page.offset_top = 4


func _on_button_pressed():
	visible = false
