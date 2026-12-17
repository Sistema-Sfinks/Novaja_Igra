@abstract
extends Node ##resource로 하려니 unloadNode에서 export가 안됨
class_name eventClass

@abstract func action()

func delete()->void:
	call_deferred("queue_free")
