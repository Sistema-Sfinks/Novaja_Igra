extends HBoxContainer

@export var event:eventClass
@export var sprite:CompressedTexture2D = null

func _ready()->void:
	$"%button".event = event
	$"%sprite".texture = sprite
