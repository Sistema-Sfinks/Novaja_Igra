extends Node ##resource로 하려니 unloadNode에서 export가 안됨
class_name eventClass

func action():
	print(self, "에서 action() 미구현")

func delete():
	call_deferred("queue_free")
