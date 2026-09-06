extends triggerClass

@export var triggers:Array[triggerClass]

func check()->bool:
	for i in triggers:
		if i.check() == true:
			return true
	return false

func trigger():
	##print(self, "에서 trigger() 미구현")
	event.action()
