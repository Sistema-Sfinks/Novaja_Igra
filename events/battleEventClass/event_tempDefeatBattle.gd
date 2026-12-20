extends battleEventClass

func action()->void:
	get_tree().current_scene.manager.tempDefeatBattle()
