@abstract
extends Node
class_name triggerClass

@export var event:eventClass

@abstract func check()->bool

func trigger():
	##print(self, "에서 trigger() 미구현")
	event.action()

func do()->bool:
	if check(): 
		#await trigger()
		trigger()
		delete()
		return true
	return false
func delete():
	if event != null:
		#await event.delete()
		event.delete()
	call_deferred("queue_free")
