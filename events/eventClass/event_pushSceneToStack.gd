extends eventClass

@export var subject:Node

func action()->void:
	Global.pushSceneToStack(subject)
