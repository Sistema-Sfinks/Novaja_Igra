extends Node

#@onready var actualField = $CanvasLayer/MarginContainer/VBoxContainer/ScrollContainer/actualField
##임시 버튼
@export var tmpbtn1:Control
@export var tmpbtn2:Control
@export var tmpbtn3:Control

#func _ready()->void:
	#Global.startFadeOut(0.5) #global에서 loadscnen이나 popscene할때 차피 하게돼있음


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
	for i in tmpbtn1.get_parent().get_children(): ##"시험" 단추는 편집기에서 실행할 때만. exe에서는 안 보임
		if i.name.begins_with("test"):
			i.visible = OS.has_feature("editor")
