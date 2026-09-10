extends eventClass
@export var node:Node

func action()->void:
	node.call_deferred("queue_free")
