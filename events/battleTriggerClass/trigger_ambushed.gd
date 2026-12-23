extends battleTriggerClass ##기습을 이만큼 당한 뒤 내 차례가 되면 발동

@export var count:int = 1

func check()->bool:
	var manager:battleManager = get_tree().current_scene.manager
	return manager.ambushCount >= count and not manager.isLocked()
