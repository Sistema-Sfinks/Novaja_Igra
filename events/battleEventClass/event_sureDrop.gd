extends battleEventClass ##다음에 맞는 투척병은 수류탄을 반드시 떨어뜨림. 처음 한 번 보여 주려고

func action()->void:
	get_tree().current_scene.manager.sureDrop = true
