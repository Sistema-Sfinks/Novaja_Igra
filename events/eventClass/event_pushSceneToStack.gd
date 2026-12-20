extends eventClass

@export var subject:Node

func action()->void:
	Global.pushPageToStack(subject)
