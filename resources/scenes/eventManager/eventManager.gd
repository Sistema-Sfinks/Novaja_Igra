extends Node
class_name eventManager

@export var triggers:Array[triggerClass]
@export var physicsTriggers:Array[triggerClass]

func _physics_process(delta):
	for i in physicsTriggers:
		if await i.do():
			physicsTriggers.erase(i)
		
func _process(delta):
	for i in triggers:
		if await i.do():
			triggers.erase(i)
