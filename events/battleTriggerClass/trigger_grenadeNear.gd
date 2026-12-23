extends battleTriggerClass ##아군이 있는 레이어에 수류탄이 떨어져 있으면 발동

func check()->bool:
	var manager:battleManager = get_tree().current_scene.manager
	return not manager.isLocked() and manager.getNearGrenade() != null
