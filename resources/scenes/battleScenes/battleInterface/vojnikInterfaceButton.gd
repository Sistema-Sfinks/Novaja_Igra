extends Control
class_name vojnikInterfaceButton
var interface:battleInterface
var MyVojnik:vojnikClass
@export var nameLabel:Label
@export var apLabel:Label

func setInterface(Rinterface)->void:
	interface = Rinterface

func setVojnik(Rvojnik:vojnikClass)->void:
	MyVojnik = Rvojnik
	nameLabel.text = MyVojnik.name

func _on_button_down()->void:
	
	interface.selected(MyVojnik)
	print("pressed")


func _process(delta)->void: ##행동력 갱신시에만 하게해야하는데 일단 임시로 계속돌림
	apLabel.text = "AP:" + str(MyVojnik.ap)+ "/"+str(MyVojnik.maxAp)
