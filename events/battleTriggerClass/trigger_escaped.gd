extends battleTriggerClass
@export var limit:int = 2 ##이만큼 놓치면 발동

func check()->bool:
	var escaped:int = 0
	for i in get_tree().current_scene.manager.getEnemyFactions():
		escaped += i.escapedCount
	return escaped >= limit
