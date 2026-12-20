extends battleTriggerClass

func check()->bool:
	#var battle:Node = getBattle()
	var battle:Node = get_tree().current_scene
	if battle.readied:
		return true
	return false

func trigger():
	##print(self, "에서 trigger() 미구현")
	event.action()
