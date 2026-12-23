extends battleEventClass ##내무군 도착. 이때부터 BTR 단추가 나옴

func action()->void:
	get_tree().current_scene.manager.support.available = true
