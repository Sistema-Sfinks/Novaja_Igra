extends battleTriggerClass
@export var turns:int = 6 ##이만큼 버티면 발동

func check()->bool:
	return get_tree().current_scene.manager.turnCount > turns
