extends battleTriggerClass

@export var triggers:Array[battleTriggerClass]

func check()->bool:
	for i in triggers:
		if i.check() == false:
			return false
	return true

func trigger():
	##print(self, "에서 trigger() 미구현")
	event.action()
