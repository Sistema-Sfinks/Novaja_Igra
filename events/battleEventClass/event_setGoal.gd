extends battleEventClass ##지금 목표. 말이 없을 때 가운데 판에 남아 있음

@export var text:String = ""
@export var destination:Array[layerClass] ##나아갈 칸. 배치도에 깃발. 비워도 됨

func action()->void:
	get_tree().current_scene.interface.hud.goal = text
	get_tree().current_scene.manager.destination = destination
