extends battleTriggerClass ##적 가운데 누가 이 자세를 처음 보이면 발동. 수류탄을 던지려는 자세 등

@export var plan:vojnikClass.plans = vojnikClass.plans.THROW

func check()->bool:
	var manager:battleManager = get_tree().current_scene.manager
	return not manager.isLocked() and manager.getEnemyFactions().any(func(f): return f.vojniks.any(func(i): return i.plan == plan))
