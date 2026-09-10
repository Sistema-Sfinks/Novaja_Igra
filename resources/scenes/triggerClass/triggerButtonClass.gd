extends Button
class_name triggerButtonClass

@export var event:eventClass

func _ready()->void:
	pressed.connect(trigger)
func trigger()->void:
	event.action()
