extends battleEventClass ##가운데 판에 한 줄. 무전이나 외침

@export var text:String = ""
@export var seconds:float = 5 ##0이면 다음 말이 올 때까지

func action()->void:
	get_tree().current_scene.interface.hud.say(text, seconds)
