extends Node
class_name triggerClass

@export var event:eventClass

func check()->bool:
	print(self, "에서 check() 미구현")
	return false

func trigger():
	##print(self, "에서 trigger() 미구현")
	event.action()

func do()->bool:
	if check(): 
		await trigger()
		delete()
		return true
	return false
func delete():
	if event != null:
		await event.delete()
	call_deferred("queue_free")
