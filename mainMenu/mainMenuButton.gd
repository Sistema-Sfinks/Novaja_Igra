extends HBoxContainer

@export var event:eventClass
@export var mysprite:TextureRect
@export var mybutton:Button

func _ready()->void:
	mybutton.event = event
