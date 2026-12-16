extends eventClass
@export var scene:PackedScene

func action()->void:
	Global.loadScene(scene)
