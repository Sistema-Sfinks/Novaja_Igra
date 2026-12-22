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
	checkTriggers()

func checkTriggers()->void: ##매 프레임, 그리고 턴이 바뀔 때 battleManager가 한 번 더
	if run == false:
		return
	for i in triggers.duplicate(): ##도는 중에 빠지면 다음 것을 건너뛰므로 복사본으로
		if i.do():
			triggers.erase(i)
		if run == false: ##전투가 끝났으면 나머지는 안 봄
			return
			
