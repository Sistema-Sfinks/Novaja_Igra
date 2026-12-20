extends battleEventClass
@export var events:Array[battleEventClass]

func action()->void:
	for i in events:
		i.action()
