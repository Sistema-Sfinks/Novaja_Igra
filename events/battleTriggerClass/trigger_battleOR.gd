extends battleTriggerClass

@export var triggers:Array[battleTriggerClass]

func check()->bool:
	for i in triggers:
		if i.check() == true:
			return true
	return false

func trigger():
	event.action()
