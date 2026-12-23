extends battleTriggerClass ##아군 누구든 엄폐도가 이만큼 이하로 떨어지면 발동. "자리를 옮겨라" 안내에 씀

@export var cells:int = 2

func check()->bool:
	return get_tree().current_scene.manager.playerFaction.vojniks.any(func(i): return i.coverGauge <= cells)
