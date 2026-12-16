extends eventClass
@export var events:Array[eventClass]

func action()->void:
	for i in events:
		i.action()
