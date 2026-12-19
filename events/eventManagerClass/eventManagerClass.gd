extends Node
class_name eventManagerClass

var triggers:Array[triggerClass]
#@export var physicsTriggers:Array[triggerClass]

func addTriggers(Ra:Array[triggerClass])->void:
	triggers.append_array(Ra)

func appendTrigger(Rtrigger:triggerClass)->void:
	triggers.append(Rtrigger)
func eraseTrigger(Rtrigger:triggerClass)->void:
	triggers.erase(Rtrigger)
	
#func appendPhysicsTrigger(Rtrigger:triggerClass)->void:
	#physicsTriggers.append(Rtrigger)
#func erasePhysicsTrigger(Rtrigger:triggerClass)->void:
	#physicsTriggers.erase(Rtrigger)

#func _physics_process(delta):
	#for i in physicsTriggers:
		#if await i.do():
			#physicsTriggers.erase(i)
		
func _process(delta):
	for i in triggers:
		if await i.do():
			triggers.erase(i)
			
