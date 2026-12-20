extends battleEventClass

func action()->void:
	#getBattle().exitBattle()
	get_tree().current_scene.exitBattle()
