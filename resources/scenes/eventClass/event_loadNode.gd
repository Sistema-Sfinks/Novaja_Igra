extends eventClass
@export var scene:PackedScene
@export var targetParent:Node = null

func action()->void:
	if targetParent == null:
		Global.root.add_child(scene.instantiate())
	else:
		targetParent.add_child(scene.instantiate())
