extends battleTriggerClass ##아군이 이만큼 이하로 남으면 발동. 조가 무너져 실패

@export var count:int = 1

func check()->bool:
	return get_tree().current_scene.manager.playerFaction.vojniks.size() <= count
