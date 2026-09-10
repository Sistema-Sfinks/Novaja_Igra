extends Control

@export var event:eventClass
@export var mybutton:Button

func _ready()->void:
	mybutton.event = event
