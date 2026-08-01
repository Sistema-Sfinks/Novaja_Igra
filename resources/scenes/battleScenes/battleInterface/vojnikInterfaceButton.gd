extends Control
class_name vojnikInterfaceButton
var interface:battleInterface
var MyVojnik:vojnikClass

func setInterface(Rinterface):
	interface = Rinterface

func setVojnik(Rvojnik:vojnikClass):
	MyVojnik = Rvojnik

func _on_button_down():
	
	interface.selected(MyVojnik)
	print("pressed")
