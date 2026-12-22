extends Node
class_name battleEventManagerClass

var run:bool = false

func turnOn()->void:
	run = true
func turnOff()->void:
	run = false

func getBattle()->Node:
	return get_parent()

var triggers:Array[battleTriggerClass]

func clearTrigger()->void:
	for i in triggers:
		remove_child(i)
	triggers.clear()
	
func attachTriggers(Ra:Array[battleTriggerClass])->void:
	for i in Ra:
		triggers.append(i)
		add_child(i)

func addTriggers(Ra:Array[battleTriggerClass])->void:
	triggers.append_array(Ra)

func appendTrigger(Rtrigger:battleTriggerClass)->void:
	triggers.append(Rtrigger)
func eraseTrigger(Rtrigger:battleTriggerClass)->void:
	triggers.erase(Rtrigger)
		
func _process(delta):
	if run:
		for i in triggers:
			if i.do():
				triggers.erase(i)
			if run == false: ##전투가 끝났으면 나머지는 안 봄
				return
			
