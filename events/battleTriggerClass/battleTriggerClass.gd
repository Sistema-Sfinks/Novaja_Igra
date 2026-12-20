@abstract
extends triggerClass
class_name battleTriggerClass

func getBattle()->Node:
	return get_parent().getBattle()
