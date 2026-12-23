extends battleEventClass ##지금 목표. 말이 없을 때 가운데 판에 남아 있음

@export var text:String = ""

func action()->void:
	get_tree().current_scene.interface.hud.goal = text
