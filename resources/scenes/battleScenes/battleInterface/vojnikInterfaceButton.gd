extends Control
class_name vojnikInterfaceButton
var interface:battleInterface
var MyVojnik:vojnikClass

func setInterface(Rinterface)->void:
	interface = Rinterface

func setVojnik(Rvojnik:vojnikClass)->void:
	MyVojnik = Rvojnik

func _on_button_down()->void:
	
	interface.selected(MyVojnik)
	print("pressed")
