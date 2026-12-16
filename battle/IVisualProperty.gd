extends IBattleProperty
class_name IVisualProperty

@export var frontALib:AnimationLibrary
@export var backALib:AnimationLibrary
@export var visualNode:visualizer

func setup()->void:
	visualNode.setup(frontALib, backALib)
	visualNode.play("idle")
	
	
