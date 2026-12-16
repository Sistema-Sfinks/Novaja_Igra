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
	
func freeSelf(): ##called when myvojnik dies
	
	call_deferred("queue_free")

func updateAP():
	apLabel.text = "AP:" + str(MyVojnik.ap)+ "/"+str(MyVojnik.maxAp)

#func _process(delta)->void:
	
