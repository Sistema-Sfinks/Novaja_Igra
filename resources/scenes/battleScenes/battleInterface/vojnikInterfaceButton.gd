extends Control
class_name vojnikInterfaceButton
@export var interface:battleInterface
@export var MyVojnik:vojnikClass

func _on_button_down():
	interface.selected(MyVojnik)
	print("pressed")
