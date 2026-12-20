extends battleEventClass

@export var cutSceneStringName:StringName

func action()->void:
	get_tree().current_scene.interface.playCutScene(cutSceneStringName)
