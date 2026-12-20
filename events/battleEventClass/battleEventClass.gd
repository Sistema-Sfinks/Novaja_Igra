@abstract
extends eventClass
class_name battleEventClass

func getBattle()->Node:
	return get_parent().getBattle()
